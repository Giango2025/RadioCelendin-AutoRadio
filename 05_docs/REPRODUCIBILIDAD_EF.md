# Control de reproducibilidad EF — 30/11/2026

## Instalación ya probada en laboratorio
La ejecución previa en Windows incluyó OLTP, seguridad, DW, Power BI, MongoDB, Spark y AutoRadio 2.1. Los resultados de esa instalación no acreditan automáticamente los nuevos instaladores. No reinstalar la laptop preparada para sustentación.

## Reconstrucción propuesta publicada después de las pruebas
- `INICIAR_EF.bat`: menú central.
- `INSTALAR_DW_EF.bat`: únicamente para DW nuevo, desde OLTP sintético inicial antes de preparar audio.
- `03_bi/04_reconstruir_tablas_dw.sql`: siete tablas, 63 columnas, claves y restricciones recuperadas del inventario. Identidades, defaults y escala temporal inferidos.
- `03_bi/DW_Procedimientos_Vistas.sql`: seis procedimientos y cinco vistas exportados del laboratorio.
- `03_bi/06_gobernanza_dw.sql`: diccionario de nueve indicadores y permisos BI propuestos; no son exportaciones literales de los originales.
- `04_bigdata/05_cargar_mongodb_lab.py`: validación por defecto, carga con --aplicar únicamente en localhost y base nueva. Esquema e índices propuestos; no restauración BSON.

## Comprobación realizada sobre archivos remotos
Se leyeron los CSV y JSON publicados y se contrastaron sus claves y conteos mediante análisis independiente: 180 audios válidos, 12 campañas, 12 clientes, 960 emisiones y 960 claves únicas de bloque/audio, 768 emitidas y 192 omitidas; 29 696 segundos emitidos; cero inconsistencias en las comprobaciones de referencia, estado, indicadores y atraso nulo efectuadas. Esta comprobación no ejecuta Python, SQL Server, MongoDB ni el instalador de Windows.

## Criterios para declarar instalación integral aprobada
1. En otra instancia Windows vacía, instalar OLTP y comprobar ocho pruebas del mismo lote sin fallos.
2. Instalar DW antes de modificar audios. Comprobar 960/768/192, nueve KPI, vistas y bitácora. Comparar tiempo emitido 29696 s y atraso promedio 36.98 s. Probar permisos con EXECUTE AS USER y REVERT; comprobar que tablas base y escrituras quedan denegadas.
3. Validar los CSV con el nuevo script Python y cargar MongoDB nuevo. Comprobar cinco colecciones, 960 emisiones, índices y agregaciones; conservar salidas reales.
4. Preparar WAV, compilar aplicación, seleccionar lista de prueba, verificar audio, historial y publicidad. Reconfigurar instancia en ajustes si es necesario.
5. Abrir PBIX y notebook y comprobar resultados; no sustituir salidas históricas sin conservarlas.
6. Comprobar que ambos instaladores rechazan una segunda ejecución sobre bases existentes. No eliminar bases parcialmente instaladas de forma automática.

## Privacidad y alcance
No publicar respaldos con datos personales, usuarios locales, credenciales, identificadores universitarios ni música comercial. Los documentos EP históricos pueden incluir identificadores: revisar acceso y contenido antes de difundir. Una eliminación del archivo actual no borra el historial Git; no reescribirlo sin autorización. El informe EF y la declaración IA se entregan por canal académico, previa revisión de privacidad.

Estado: reconstrucciones publicadas y revisión estática parcial realizada; ejecución integral en motores y Windows pendiente. No se certifica ausencia de errores.

## Pruebas adicionales ejecutadas el 30/11/2026

- [SQL Server frente a Spark](../04_bigdata/benchmark_equivalente_20261130T164709161346Z.csv): cinco repeticiones por motor y muestra; 100, 500 y 960 filas, equivalencia OK. Medianas SQL/Spark en segundos: 0.002456/0.566118, 0.004579/0.380938 y 0.006369/0.293927. SQL incluye transferencia ODBC y Spark datos precargados; no mide ingesta ni escalabilidad distribuida.
- [Cursor frente a conjuntos](../01_automatizacion/comparacion_cursor_conjunto_20261130.csv): diez repeticiones por alternativa, 967 filas del lote 1, equivalencia OK en las 20 mediciones. Medianas 62002.5 y 4002 microsegundos respectivamente. Se evaluó conversión y normalización aisladas en tablas temporales, no el ETL completo.
- Entorno confirmado: instancia predeterminada localhost, Python 3.11.9, PyODBC 5.5.0, ODBC 18, Spark 3.5.3 y Java 17. La instancia SQLEXPRESS no contiene las bases del proyecto. Las bases LAB, DW y RESTORE aparecen ONLINE; esto no sustituye una nueva prueba de restauración.
- La instalación limpia integral sigue pendiente. No reinstalar el entorno de demostración.
