@echo off
setlocal
cd /d "%~dp0"
set "SERVIDOR=localhost"
set /p "SERVIDOR=Instancia SQL [localhost]: "
where sqlcmd >nul 2>&1 || (echo Falta SQLCMD & exit /b 1)
sqlcmd -S "%SERVIDOR%" -E -C -b -d master -Q "SELECT @@VERSION AS Version; SELECT name FROM sys.databases WHERE name IN ('RadioCelendinAutoRadio_EF_LAB','RadioCelendinAutoRadio_EF_DW');"
if errorlevel 1 exit /b 1
sqlcmd -S "%SERVIDOR%" -E -C -b -d RadioCelendinAutoRadio_EF_DW -i "03_bi\05_validar_dw_real.sql"
if errorlevel 1 exit /b 1
where py >nul 2>&1 && py -0p
where java >nul 2>&1 && java -version
where dotnet >nul 2>&1 && dotnet --list-sdks
where mongosh >nul 2>&1 && mongosh --version
pause
