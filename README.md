# Radio Celendín AutoRadio 2.1 — EF

Proyecto académico de Base de Datos Avanzadas y Big Data (CIIN1021P), UPN 2026-2. Rama de entrega: `ef-final`.

Prototipo de automatización radial con SQL Server, C# Windows Forms, Power BI, MongoDB y Apache Spark. Los datos de clientes, campañas y programación son sintéticos; no representan operaciones comerciales reales ni una instalación en producción.

## Estructura

| Ruta | Contenido |
|---|---|
| `00_datos/` | Catálogo, agenda, clientes y generador Python |
| `01_automatizacion/`, `SQL/` | Automatización, objetos SQL y pruebas |
| `02_seguridad/` | Roles, respaldo, restauración e índices |
| `03_bi/` | ETL, registros, dashboard PBIX y exportación de objetos del DW definitivo |
| `04_bigdata/` | CRUD MongoDB, notebook Spark y benchmark SQL |
| `05_docs/` | Control de aceptación EF e histórico |
| `Aplicacion_Windows/` | Código fuente AutoRadio 2.1 y audios de prueba |
| `Documentacion/` | Entregables históricos EP, no informe definitivo EF |

## Resultados de laboratorio

- Catálogo: 186 registros, 180 aceptados y 6 rechazados.
- Agenda: 967 registros, 960 aceptados y 7 rechazados.
- DW: 960 emisiones programadas, 768 emitidas, 192 omitidas, 80 % de cumplimiento y 36.98 s de atraso promedio.
- Dashboard: nueve indicadores, filtros y análisis temporal.
- AutoRadio 2.1: reproducción automática y programación publicitaria probadas en Windows.
- Spark: DataFrame, Spark SQL y RDD; benchmark exploratorio con SQL Server.

## Ejecución y requisitos

Windows, SQL Server, SSMS, .NET 8 SDK, Power BI Desktop, MongoDB/mongosh, Python 3.11 y Java 17 para Spark 3.5.3. Instalar dependencias Python en un entorno virtual. Los nombres de bases del laboratorio son `RadioCelendinAutoRadio_EF_LAB` y `RadioCelendinAutoRadio_EF_DW`.

1. Revisar `SQL/01_CREAR_BASE.sql` a `SQL/05_CONSULTAS_CAPTURAS.sql` y ajustar la instancia/base de pruebas antes de ejecutar. No repetir cargas sobre bases existentes sin revisar sus efectos.
2. Para la aplicación, revisar `SQL/05_extension_aplicacion.sql`, copiar los WAV de ejemplo a `C:\AutoRadio\audios` y revisar `SQL/06_preparar_demo_audio_local.sql`. Compilar `Aplicacion_Windows/AutoRadio.App/AutoRadio.App.csproj` con `dotnet build -c Release` desde su carpeta.
3. Para BI, abrir `03_bi/RadioCelendin_AutoRadio_EF_Dashboard.pbix`. El DW definitivo ya fue implementado en laboratorio; sus exportaciones de estructura, restricciones, índices y módulos están en `03_bi/`. Se añadió `INSTALAR_DW_EF.bat`, una reconstrucción propuesta del DW nuevo basada en los inventarios reales; requiere validación en SQL Server.
4. Para Big Data, abrir el notebook desde `04_bigdata/` y revisar `02_benchmark_sqlserver.py`. El CRUD publicado es un ejemplo separado de la base MongoDB utilizada en laboratorio.

## Limitaciones y privacidad

Consultar [control EF](05_docs/CONTROL_EF_FINAL.md). Los scripts de `03_bi/version_preliminar/` y los complementos históricos no deben confundirse con la implementación definitiva. La comparación de rendimiento es exploratoria, no una conclusión universal. La confianza del certificado SQL es una configuración local de laboratorio. No publicar credenciales, datos reales de clientes, identificadores universitarios ni música comercial. Revisar documentos históricos antes de compartir el repositorio. El informe académico EF definitivo se incorpora por separado.

## Inicio rápido EF

- [Guía paso a paso EF](GUIA_PASO_A_PASO.md): versiones, localhost, instancia Express, instalación, audio, ETL, BI, MongoDB y Spark.
- `INICIAR_EF.bat`: menú principal.
- `VERIFICAR_EF.bat`: diagnóstico de instalación existente, solo lectura SQL.
- `Herramientas/Ejecutar_SQLServer.ps1`: instalación OLTP nueva con protección de base existente.
- Los automatizadores modificados requieren validación en Windows. Las reconstrucciones propuestas están disponibles en el menú, pero todavía no cuentan con una prueba integral en los motores de bases de datos.

### Orden recomendado para una instalación nueva

1. Abrir `INICIAR_EF.bat` en Windows, revisar la guía y elegir 2 para OLTP nueva.
2. Elegir 7 para DW nuevo **antes** de preparar audio o generar bloques adicionales.
3. Elegir 3 para Python; 8 valida los CSV y 9 carga MongoDB nuevo (localhost).
4. Compilar (opción 4) y preparar audio (opción A) inmediatamente antes de abrir AutoRadio. Opción E ejecuta el ETL en una copia temporal sin sobrescribir evidencia.
5. Abrir PBIX y notebook. Opciones 1 y 6 verifican bases existentes sin modificar datos.

No ejecutar los instaladores nuevos en la PC de demostración ya configurada. No se han probado en Windows; no se garantiza equivalencia exacta con las bases originales. Revisar [estado de reproducibilidad](05_docs/REPRODUCIBILIDAD_EF.md).

## Benchmark equivalente EF

Ejecutar `python 04_bigdata/06_benchmark_equivalente.py --server localhost` (ajustar instancia). Compara agregaciones sobre las mismas muestras del DW y registra medianas y resultados en un CSV nuevo. SQL incluye transferencia ODBC; Spark usa datos precargados. Pendiente de ejecución en laboratorio; no hay nuevos tiempos verificados. El informe con identificadores universitarios se entrega por aula virtual.
