# Control de aceptación — fase 1

## Verificado en Python
- 186 filas de catálogo, 180 aceptadas, 6 rechazadas.
- 967 filas de agenda, 960 aceptadas, 7 rechazadas.
- 480 bloques y 12 campañas ficticias.
- 768 emisiones simuladas, 192 omisiones simuladas, 80% de cumplimiento simulado.
- Generación SQL y CSV desde la misma fuente de prueba. El modo base reproduce los archivos EP; el modo nuevo cambia estados y tiempos con semilla, no crea aún un catálogo independiente.

## Pendiente de verificación
| Bloque | Evidencia requerida |
|---|---|
| Automatización | 8/8 pruebas SQL, auditoría, rollback, savepoint, comparación de alternativas |
| Seguridad | Tres roles probados, backup y restore, política y normativa |
| Rendimiento | Métricas y planes antes/después |
| BI | DW, ETL, reconciliación, dashboard PBIX y OLAP |
| Big Data | CRUD MongoDB, integración, RDD/DataFrame/SparkSQL, benchmark comparable |
| Aplicación | Compilación, audio y pruebas funcionales |
| Datos abiertos | Fuentes oficiales regionales verificadas |
| Documentación | Informe único, citas APA7, declaración oficial IA validada, anexos |
| Sustentación | Presentación, cuatro guiones y práctica individual |

El paquete conserva código existente como punto de partida; no certifica ejecución SQL ni sustituye la entrega final. Los resultados de Python son sobre datos sintéticos, no mediciones de Radio Celendín. No se ha modificado GitHub.
