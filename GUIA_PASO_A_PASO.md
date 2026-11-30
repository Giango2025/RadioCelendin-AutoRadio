# Guía EF — AutoRadio 2.1

## 1. Entorno
Windows x64. Entorno de referencia: SQL Server 17.0 RTM, instancia `localhost`, autenticación Windows; .NET SDK 8.0.424, Python 3.11, Java Temurin 17.0.21+2, PySpark 3.5.3, ODBC Driver 18 y pyodbc 5.5.0. SSMS, Power BI Desktop, MongoDB Compass y mongosh: comprobar versiones instaladas; no se fija una versión no registrada. SQL Server 2019+ es el objetivo declarado del modelo OLTP, no una certificación de toda la solución en versiones anteriores.

## 2. Descargar y verificar
Desde CMD: `git clone -b ef-final https://github.com/Giango2025/RadioCelendin-AutoRadio.git` y `cd RadioCelendin-AutoRadio`. Abrir `INICIAR_EF.bat` como menú central. Ejecutar `VERIFICAR_EF.bat` si existe una instalación. En SSMS comprobar `SELECT @@SERVERNAME, @@VERSION;`. Instancia predeterminada: localhost; Express puede usar `localhost\SQLEXPRESS`. No confundir SSMS con el motor. Verificar servicio y permisos. El certificado de confianza se permite solo en laboratorio local.

## 3. Instalación OLTP nueva
Solo en instancia de pruebas sin base `RadioCelendinAutoRadio_EF_LAB`. Desde PowerShell en raíz: `powershell -NoProfile -ExecutionPolicy Bypass -File Herramientas/Ejecutar_SQLServer.ps1 -Servidor localhost`. Cambiar servidor si corresponde. El lanzador cancela si la base existe. Alternativa SSMS: ejecutar SQL/01_CREAR_BASE.sql, 02_CREAR_OBJETOS.sql, 03_CARGAR_DATOS.sql una sola vez, 04_PRUEBAS_SQLSERVER.sql y 05_CONSULTAS_CAPTURAS.sql. Revisar ocho resultados APROBADO del mismo lote, auditoría y rollback. Las pruebas pueden escribir registros de evidencia: no ejecutarlas sobre producción. Los lanzadores antiguos de EP se conservan como referencia.

## 4. Aplicación
**Instalación nueva: antes de preparar audio, ejecutar la opción 7 (DW) y terminar sus comprobaciones.** La preparación de audio modifica duraciones y añade spots de demostración; no debe alimentar el DW de referencia.
En SSMS ejecutar SQL/05_extension_aplicacion.sql sobre LAB nueva. Copiar los cinco WAV de Aplicacion_Windows/Ejemplos/audio a C:\AutoRadio\audios (crear carpeta). Revisar y ejecutar SQL/06_preparar_demo_audio_local.sql inmediatamente antes de la demo; crea programación relativa al reloj local. Desde CMD entrar a Aplicacion_Windows\AutoRadio.App y ejecutar `dotnet build AutoRadio.App.csproj -c Release`. Abrir `bin\Release\net8.0-windows\win-x64\AutoRadio.exe`. Configuración de referencia: servidor localhost, LAB, seguridad integrada. Revisar AppSettings.cs y ajustes locales en %LOCALAPPDATA%\AutoRadio\ajustes.json si se cambia de instancia. Seleccionar lista Demostración musical, volumen audible y activar PLAY AUTO. Los WAV de prueba son los únicos archivos garantizados en el paquete; rutas de catálogo sintético no implican archivos reales. Revisar historial y spots con SQL/07_consultas_verificacion.sql.

## 5. Python y ETL
Desde raíz CMD: `py -3.11 -m venv .venv_spark`, `.venv_spark\Scripts\activate.bat`, `python -m pip install -r requirements.txt`. Ejecutar `python 03_bi/etl_local_validar.py` sobre una copia de trabajo; revisar bitácora y rechazos. El generador 00_datos/generar_datos.py puede regenerar CSV: conservar originales antes de usarlo. No confundir ETL local con carga SQL del DW.

## 6. DW y Power BI
Base existente: RadioCelendinAutoRadio_EF_DW. Ejecutar 03_bi/05_validar_dw_real.sql o VERIFICAR_EF.bat. Referencia: 960 programados, 768 emitidos, 192 omitidos. Abrir PBIX de 03_bi; revisar origen SQL en configuración de orígenes, autenticación Windows, modo Import y actualizar solo si el DW está disponible. Si cambia instancia, editar origen. Para una instalación nueva, opción 7 o `INSTALAR_DW_EF.bat` antes de preparar audio. Crea las siete tablas reconstruidas, importa los seis procedimientos y cinco vistas exportados, crea el diccionario propuesto y el rol de BI, ejecuta ETL y verifica conteos. Rechaza DW existente. Si falla, detenerse; no borrar ni recrear automáticamente una base parcial. Identidades, precisión temporal, textos del diccionario y permisos son reconstruidos, no exportación exacta. No ejecutar version_preliminar sobre DW definitivo. Pendiente de prueba en SQL Server.

## 7. MongoDB
Iniciar servicio local; conexión mongodb://localhost:27017. `mongosh "mongodb://localhost:27017" --file 04_bigdata/04_validar_mongodb_lab.js` verifica la base existente RadioCelendinAutoRadio_EF_NoSQL. El CRUD 01_mongodb_crud.js trabaja sobre autoradio_demo y elimina documentos EF_DEMO previos: usar exclusivamente una base de prueba. No equivale a reconstruir las cinco colecciones del laboratorio. Con el entorno Python activo, `python 04_bigdata/05_cargar_mongodb_lab.py` (opción 8) valida los CSV sin conexión; `python 04_bigdata/05_cargar_mongodb_lab.py --aplicar` (opción 9) crea cinco colecciones e índices en una base nueva. No modifica la base existente; esquema reconstruido, no restauración BSON exacta. Requiere pymongo y MongoDB local.

## 8. Spark
Verificar `java -version`, activar entorno Python 3.11 y desde raíz ejecutar `python -m notebook`. Abrir 04_bigdata/03_spark_autoradio.ipynb; ejecutar desde carpeta 04_bigdata para resolver ../03_bi/dashboard_datos.csv. Para benchmark SQL, usar `python 04_bigdata/02_benchmark_sqlserver.py localhost` o pasar la instancia local correspondiente. Requiere ODBC 18. Conservar CSV original de tiempos; nuevas ejecuciones varían. Comparación exploratoria, no equivalencia experimental estricta.

## 9. Diagnóstico
Error 53: instancia o servicio. 18456: permisos Windows. 262: permiso CREATE DATABASE. 2714: objetos existentes, detenerse. Error de certificado: verificar confianza local, no desactivar seguridad en producción. Error de audio: comprobar ruta, lista activa y volumen. Spark: usar Python 3.11 y Java 17, no Python 3.15. Los automatizadores nuevos requieren prueba en Windows; no se presentan como ejecutados.

## 10. Demostración existente
No reinstalar ni recargar. Abrir AutoRadio, SSMS, PBIX, Compass y notebook con resultados guardados. Usar verificadores de solo lectura. Conservar capturas reales y no publicar cuentas, credenciales o música comercial.

## 11. Seguridad y restauración
Revisar `02_seguridad/01_roles.sql`, `02_respaldo_y_restauracion.sql` y `03_indice_benchmark.sql` únicamente en laboratorio. El script de respaldo original usa WITH INIT en una ruta fija: **no ejecutarlo si existe un respaldo que se deba conservar**. Usar una ruta nueva, revisar permisos del servicio y nombres lógicos de FILELISTONLY, y restaurar con otro nombre sin WITH REPLACE. La restauración histórica de laboratorio y el nombre del ejemplo publicado pueden diferir. No ejecutar pruebas de índices sobre producción.
