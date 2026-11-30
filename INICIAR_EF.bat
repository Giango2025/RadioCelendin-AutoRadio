@echo off
setlocal
cd /d "%~dp0"
:menu
cls
echo AUTORADIO 2.1 - LABORATORIO EF
echo 1. Diagnosticar instalacion existente
echo 2. Instalar OLTP nueva (solo laboratorio)
echo 3. Preparar entorno Python 3.11
echo 4. Compilar AutoRadio
echo 5. Abrir guia EF
echo 6. Validar MongoDB existente
echo 7. Instalar DW nuevo desde OLTP inicial
echo 8. Validar datos para reconstruccion MongoDB
echo 9. Crear MongoDB nuevo (solo laboratorio)
echo A. Preparar audio en instalacion nueva
echo E. Ejecutar ETL en copia de trabajo
echo 0. Salir
choice /c 123456789AE0 /n /m "Seleccione: "
if errorlevel 12 exit /b 0
if errorlevel 11 goto etl
if errorlevel 10 goto audio
if errorlevel 9 goto mongocargar
if errorlevel 8 goto mongodatos
if errorlevel 7 goto dw
if errorlevel 6 goto mongo
if errorlevel 5 goto guia
if errorlevel 4 goto compilar
if errorlevel 3 goto python
if errorlevel 2 goto sql
if errorlevel 1 goto verificar
:verificar
call VERIFICAR_EF.bat
goto resultado
:sql
set "SERVIDOR=localhost"
set /p "SERVIDOR=Instancia local SQL: "
choice /c SN /m "Confirma instalacion en instancia de pruebas sin base EF existente"
if errorlevel 2 goto menu
powershell -NoProfile -ExecutionPolicy Bypass -File "Herramientas\Ejecutar_SQLServer.ps1" -Servidor "%SERVIDOR%"
goto resultado
:python
py -3.11 -m venv .venv_spark
if errorlevel 1 goto resultado
.venv_spark\Scripts\python.exe -m pip install -r requirements.txt
goto resultado
:compilar
 dotnet build "Aplicacion_Windows\AutoRadio.App\AutoRadio.App.csproj" -c Release
goto resultado
:guia
start "" "%~dp0GUIA_PASO_A_PASO.md"
goto menu
:mongo
mongosh "mongodb://localhost:27017" --file "04_bigdata\04_validar_mongodb_lab.js"
goto resultado
:dw
call INSTALAR_DW_EF.bat
goto resultado
:mongodatos
.venv_spark\Scripts\python.exe 04_bigdata\05_cargar_mongodb_lab.py
goto resultado
:mongocargar
choice /c SN /m "Crear base MongoDB local nueva"
if errorlevel 2 goto menu
.venv_spark\Scripts\python.exe 04_bigdata\05_cargar_mongodb_lab.py --aplicar
goto resultado
:audio
call PREPARAR_AUDIO_EF.bat
goto resultado
:etl
call EJECUTAR_ETL_EF.bat
goto resultado
:resultado
 echo Codigo de salida: %ERRORLEVEL%
pause
goto menu
