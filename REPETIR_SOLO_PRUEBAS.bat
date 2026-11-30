@echo off
rem El diagnostico EF evita mutar prioridades y registros de evidencia.
call "%~dp0VERIFICAR_EF.bat"
exit /b %ERRORLEVEL%
