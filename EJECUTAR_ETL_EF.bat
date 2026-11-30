@echo off
setlocal
cd /d "%~dp0"
set "PY=%~dp0.venv_spark\Scripts\python.exe"
if not exist "%PY%" (echo Primero configure Python en INICIAR_EF.bat & exit /b 1)
set "DEST=%TEMP%\AutoRadio_ETL_%RANDOM%_%RANDOM%"
if exist "%DEST%" exit /b 1
mkdir "%DEST%\00_datos" || exit /b 1
mkdir "%DEST%\03_bi" || exit /b 1
for %%F in (catalogo_audio.csv programacion_publicitaria.csv clientes_campanas.json) do (
 copy "00_datos\%%F" "%DEST%\00_datos\%%F" >nul
 if errorlevel 1 exit /b 1
)
copy "03_bi\etl_local_validar.py" "%DEST%\03_bi\" >nul || exit /b 1
"%PY%" "%DEST%\03_bi\etl_local_validar.py"
if errorlevel 1 exit /b 1
echo Resultados de esta ejecucion: %DEST%\03_bi
exit /b 0
