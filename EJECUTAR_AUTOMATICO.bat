@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0DETECTAR_SQL.ps1"
set "RC=%ERRORLEVEL%"
echo.
echo Codigo de salida: %RC%
pause
exit /b %RC%
