# Control de aceptación - AutoRadio EF

## Resultados verificados

- Catálogo: 186 registros, 180 aceptados y 6 rechazados.

- Agenda publicitaria: 967 registros, 960 aceptados y 7 rechazados.

- 480 bloques publicitarios y 12 campañas sintéticas.

- 768 emisiones y 192 omisiones.

- Cumplimiento publicitario: 80 %.

- Retraso promedio: 36.98 segundos.

- Automatización SQL Server y pruebas funcionales ejecutadas.

- Roles, permisos, respaldo, restauración e índices evaluados.

- Data Warehouse con una tabla de hechos y cuatro dimensiones.

- ETL con bitácora y registro de rechazos.

- Dashboard Power BI con nueve indicadores.

- Operaciones OLAP mediante filtros y niveles temporales.

- MongoDB y procesamiento analítico con Apache Spark.

- Benchmark SQL Server y Spark ejecutado.

- AutoRadio 2.1 con reproducción automática, listas musicales, controles multimedia y programación publicitaria.

## Protección de datos

Los datasets utilizados son sintéticos. Los resultados corresponden a pruebas de laboratorio y no representan estadísticas comerciales reales de Radio Celendín.

## Limitaciones

- La comparación de rendimiento es exploratoria.

- Se añadieron reconstrucciones propuestas del DW y MongoDB. Están pendientes de validación en los motores; no constituyen restauraciones exactas de la instalación original.

- Los scripts preliminares se conservan únicamente como referencia histórica.

- La configuración de confianza del certificado SQL corresponde al entorno local de laboratorio.

- La rama ef-final fue integrada en main mediante PR #1, commit a7e6dd1; la rama principal es la referencia de entrega. La documentación académica definitiva sigue pendiente.


## Cierre de reproducibilidad

Ver [REPRODUCIBILIDAD_EF.md](REPRODUCIBILIDAD_EF.md). La evidencia histórica se conserva separada de los scripts incorporados después de las pruebas del laboratorio.

## Pruebas adicionales ejecutadas el 30/11/2026

- [SQL Server frente a Spark](../04_bigdata/benchmark_equivalente_20261130T164709161346Z.csv): cinco repeticiones por motor y muestra; 100, 500 y 960 filas, equivalencia OK. Medianas SQL/Spark en segundos: 0.002456/0.566118, 0.004579/0.380938 y 0.006369/0.293927. SQL incluye transferencia ODBC y Spark datos precargados; no mide ingesta ni escalabilidad distribuida.
- [Cursor frente a conjuntos](../01_automatizacion/comparacion_cursor_conjunto_20261130.csv): diez repeticiones por alternativa, 967 filas del lote 1, equivalencia OK en las 20 mediciones. Medianas 62002.5 y 4002 microsegundos respectivamente. Se evaluó conversión y normalización aisladas en tablas temporales, no el ETL completo.
- Entorno confirmado: instancia predeterminada localhost, Python 3.11.9, PyODBC 5.5.0, ODBC 18, Spark 3.5.3 y Java 17. La instancia SQLEXPRESS no contiene las bases del proyecto. Las bases LAB, DW y RESTORE aparecen ONLINE; esto no sustituye una nueva prueba de restauración.
- La instalación limpia integral sigue pendiente. No reinstalar el entorno de demostración.


Validación adicional del DW (30/11/2026, instalación existente): consulta de solo lectura a dbo.FactEmision confirmó 960 filas, SUM(Emitidos)=768 y 192 omisiones calculadas por diferencia. No acredita instalación limpia ni revalida todos los KPI.
