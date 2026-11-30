@echo off
setlocal
cd /d "%~dp0"
set "SERVIDOR=localhost"
set /p "SERVIDOR=Instancia SQL local: "
where sqlcmd >nul 2>&1 || (echo Falta sqlcmd & exit /b 1)
choice /c SN /m "Preparar audio SOLO en LAB nueva con DW instalado"
if errorlevel 2 exit /b 1
sqlcmd -S "%SERVIDOR%" -E -C -b -d RadioCelendinAutoRadio_EF_LAB -Q "IF (SELECT COUNT(*) FROM dbo.SpotProgramado) <> 960 OR (SELECT COUNT(*) FROM RadioCelendinAutoRadio_EF_DW.dbo.FactEmision) <> 960 THROW 52010, 'No es instalacion inicial', 1;"
if errorlevel 1 exit /b 1
if not exist "C:\AutoRadio\audios" mkdir "C:\AutoRadio\audios"
if not exist "C:\AutoRadio\audios" exit /b 1
for %%F in (anuncio_prueba.wav apertura_prueba.wav musica_prueba.wav musica_prueba_2.wav musica_prueba_3.wav) do (
 if not exist "Aplicacion_Windows\Ejemplos\audio\%%F" exit /b 1
 if exist "C:\AutoRadio\audios\%%F" (
  fc /b "Aplicacion_Windows\Ejemplos\audio\%%F" "C:\AutoRadio\audios\%%F" >nul
  if errorlevel 1 (echo Archivo existente diferente: %%F & exit /b 1)
 ) else (
  copy /b "Aplicacion_Windows\Ejemplos\audio\%%F" "C:\AutoRadio\audios\%%F" >nul
  if errorlevel 1 exit /b 1
 )
)
sqlcmd -S "%SERVIDOR%" -E -C -b -f 65001 -d RadioCelendinAutoRadio_EF_LAB -i "SQL\08_preparar_audio_nuevo.sql"
if errorlevel 1 exit /b 1
echo Revisar bloque programado y seleccionar lista de demostracion en AutoRadio.
exit /b 0
