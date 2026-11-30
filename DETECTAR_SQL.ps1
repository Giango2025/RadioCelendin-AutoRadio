$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Data
$root = $PSScriptRoot
$runner = Join-Path $root 'Herramientas\Ejecutar_SQLServer.ps1'
if (!(Test-Path -LiteralPath $runner)) { throw 'Coloque estos archivos en la raiz de AutoRadioEF.' }
function Probe([string]$server) {
    $c = New-Object System.Data.SqlClient.SqlConnection
    try {
        $b = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
        $b['Data Source'] = $server; $b['Initial Catalog'] = 'master'; $b['Integrated Security'] = $true
        $b['Connect Timeout'] = 4; $b['TrustServerCertificate'] = $true
        $c.ConnectionString = $b.ToString(); $c.Open()
        $cmd = $c.CreateCommand(); $cmd.CommandTimeout = 5
        $cmd.CommandText = "SELECT CONVERT(nvarchar(128),SERVERPROPERTY('ServerName')), DB_ID('RadioCelendinAutoRadio_EF_LAB'), HAS_PERMS_BY_NAME(NULL,NULL,'CREATE ANY DATABASE')"
        $r = $cmd.ExecuteReader(); [void]$r.Read()
        $result = [pscustomobject]@{Host=$server; Identity=[string]$r[0]; Exists=(!$r.IsDBNull(1)); CanCreate=($r[2] -eq 1)}
        $r.Close(); return $result
    } catch { Write-Host "No disponible: $server - $($_.Exception.Message)" -ForegroundColor Yellow }
    finally { $c.Dispose() }
}
$candidates = @('localhost')
Get-Service -Name 'MSSQL$*' -ErrorAction SilentlyContinue | ForEach-Object { $candidates += ('localhost\' + $_.Name.Substring(6)) }
foreach ($path in @('HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Microsoft SQL Server\Instance Names\SQL')) {
    if (Test-Path $path) { (Get-Item $path).GetValueNames() | ForEach-Object { if ($_ -ne 'MSSQLSERVER') { $candidates += "localhost\$_" } } }
}
if (Get-Command SqlLocalDB.exe -ErrorAction SilentlyContinue) {
    & SqlLocalDB.exe info 2>$null | ForEach-Object { if ($_ -and $_.Trim()) { $candidates += ('(localdb)\' + $_.Trim()) } }
}
Write-Host 'Buscando instancias SQL Server locales (solo consultas de lectura)...'
$found = @(); foreach ($s in ($candidates | Select-Object -Unique)) { $v = Probe $s; if ($null -ne $v) { $found += $v } }
for ($i=0; $i -lt $found.Count; $i++) { $v=$found[$i]; Write-Host ("[{0}] {1} | {2} | LAB existente: {3} | Permiso crear: {4}" -f ($i+1),$v.Host,$v.Identity,$v.Exists,$v.CanCreate) }
Write-Host '[M] Otro servidor (nombre, instancia o tcp:host,puerto)'
Write-Host '[Q] Cancelar'
if ($found.Count -eq 1) { $choice = Read-Host 'Enter para usar la instancia detectada, M para otra o Q para salir'; if (!$choice) { $choice='1' } } else { $choice = Read-Host 'Seleccione una opcion' }
if ($choice -eq 'Q') { exit 0 }
if ($choice -eq 'M') { $s=Read-Host 'Servidor SQL'; if (!$s.Trim()) { throw 'Servidor vacio.' }; $selected=Probe $s; if (!$selected) { throw 'No se pudo conectar al servidor indicado.' } }
elseif ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $found.Count) { $selected=$found[[int]$choice-1] }
else { throw 'Opcion invalida. Ejecute nuevamente.' }
Write-Host "Destino: $($selected.Host) / $($selected.Identity)"
if ($selected.Exists) { throw 'La base LAB ya existe. No se modificara. Revise su estado en SSMS antes de repetir pruebas.' }
if (!$selected.CanCreate) { throw 'No se detecto permiso CREATE ANY DATABASE. Solicite acceso al administrador.' }
if ((Read-Host 'Confirma que es un servidor de PRUEBAS y autoriza crear la base LAB? [S/N]') -ne 'S') { Write-Host 'Cancelado.'; exit 0 }
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -Servidor $selected.Host
exit $LASTEXITCODE
