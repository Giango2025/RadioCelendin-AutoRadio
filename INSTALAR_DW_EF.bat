@echo off
setlocal
cd /d "%~dp0"
set "SERVIDOR=localhost"
set /p "SERVIDOR=Instancia SQL local: "
where sqlcmd >nul 2>&1 || (echo Falta sqlcmd & exit /b 1)
choice /c SN /m "Crear DW nuevo desde OLTP sintetico original, antes de preparar audio"
if errorlevel 2 exit /b 1
sqlcmd -S "%SERVIDOR%" -E -C -b -d RadioCelendinAutoRadio_EF_LAB -Q "IF (SELECT COUNT(*) FROM dbo.SpotProgramado) <> 960 OR (SELECT COUNT(*) FROM dbo.SpotProgramado WHERE estado='EMITIDA') <> 768 OR (SELECT COUNT(*) FROM dbo.SpotProgramado WHERE estado='OMITIDA') <> 192 OR (SELECT COUNT(*) FROM dbo.Audio) <> 180 THROW 51000, 'Origen no corresponde a la base sintetica inicial', 1;"
if errorlevel 1 goto fallo
sqlcmd -S "%SERVIDOR%" -E -C -b -d master -Q "IF DB_ID(N'RadioCelendinAutoRadio_EF_DW') IS NOT NULL THROW 51000, 'DW existente: no se modifica', 1;"
if errorlevel 1 goto fallo
sqlcmd -S "%SERVIDOR%" -E -C -b -d master -Q "CREATE DATABASE RadioCelendinAutoRadio_EF_DW;"
if errorlevel 1 goto fallo
for %%F in (04_reconstruir_tablas_dw.sql DW_Procedimientos_Vistas.sql 06_gobernanza_dw.sql) do (
 sqlcmd -S "%SERVIDOR%" -E -C -b -f 65001 -d RadioCelendinAutoRadio_EF_DW -i "03_bi\%%F"
 if errorlevel 1 goto fallo
)
sqlcmd -S "%SERVIDOR%" -E -C -b -d RadioCelendinAutoRadio_EF_DW -Q "EXEC dbo.usp_ETL_Maestro; IF (SELECT COUNT(*) FROM dbo.FactEmision) <> 960 OR (SELECT SUM(Emitidos) FROM dbo.FactEmision) <> 768 OR (SELECT SUM(Omitidos) FROM dbo.FactEmision) <> 192 THROW 51000, 'Conteos DW no coinciden', 1;"
if errorlevel 1 goto fallo
sqlcmd -S "%SERVIDOR%" -E -C -b -d RadioCelendinAutoRadio_EF_DW -i "03_bi\05_validar_dw_real.sql"
if errorlevel 1 goto fallo
echo Validacion de conteos finalizada.
exit /b 0
:fallo
echo Instalacion detenida. No se elimina ninguna base. Revisar mensajes y objetos antes de reintentar.
exit /b 1
