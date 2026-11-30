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

## Reproducción desde copia limpia de main — 30/11/2026

Pruebas realizadas por el estudiante sobre el commit 022b9b0, en una segunda carpeta del mismo equipo Windows, sin reinstalar las bases de datos:

- Clonación exitosa; `git fsck --full` comprobó 372 objetos, sin errores visibles. Árbol de trabajo limpio antes de compilar.
- `py -3.11 -m pip check`: sin conflictos detectados en el entorno Python global utilizado en esa comprobación.
- `py -3.11 04_bigdata/05_cargar_mongodb_lab.py`: 180 audios, 12 campañas, 12 clientes, 960 emisiones, un registro de auditoría preparado; no escribió en MongoDB.
- Compilación Release exitosa del proyecto AutoRadio.App con SDK .NET 10.0.402, destino net8.0-windows win-x64, 170 s. No acredita arranque ni reproducción de audio desde la nueva copia.
- `EJECUTAR_ETL_EF.bat`: tras crear .venv_spark con Python 3.11 e instalar pandas 2.2.3, ejecutó el ETL local en carpeta temporal. Audios 186/180/6, agenda 967/960/7 (entrada/aceptados/rechazados), 480 bloques, 12 campañas, 768 emitidos, 192 omitidos, cumplimiento 80 %, atraso medio 36.98 s, 13 causas de rechazo con un registro cada una; duración 0.2494 s. Resultados reportados por consola, no equivalen a ejecutar el ETL SQL ni a una restauración BSON.

Pendiente: instalación de motores y bases nuevas en entorno aislado, carga MongoDB real independiente, prueba de audio y ejecución de la aplicación reconstruida. No se declara reproducibilidad integral.

## Validación adicional de MongoDB existente — 30/11/2026

Servicio MongoDB activo y conexión local mediante PyMongo confirmada (ping ok: 1.0). La base RadioCelendinAutoRadio_EF_NoSQL contiene cinco colecciones: audios 12, auditoria 3, campanas 12, clientes 12 y emisiones 960 (999 documentos en total).

Consultas de agregación de solo lectura sobre el esquema real (campos sensibles a mayúsculas: Estado, Programados, Emitidos, Omitidos, TiempoEmitidoSeg, AtrasoSeg) devolvieron 768 EMITIDA y 192 OMITIDA; sumas 960 programados, 768 emitidos, 192 omitidos y 29696 segundos emitidos; promedio AtrasoSeg 36.98046875 s. Coinciden los indicadores agregados con las referencias del laboratorio (80 % de cumplimiento y 36.98 s redondeados).

El esquema real protegido y los conteos de audios/auditoría difieren de la reconstrucción propuesta desde CSV (180 audios y un registro de auditoría preparado). No se considera una restauración exacta ni se atribuye a los documentos de audio un significado no verificado. No se modificó MongoDB. La prueba de carga independiente en una base nueva sigue pendiente. mongosh no fue localizado en PATH; PyMongo permitió realizar la comprobación sin instalarlo.

## Validación funcional de AutoRadio desde copia clonada — 30/11/2026

En la copia compilada desde main se detectó al abrir AutoRadio la ausencia de ListaReproduccion, ListaDetalle e HistorialMusical en la base LAB existente. Se publicó SQL/09_reparar_tablas_aplicacion.sql y se comprobó posteriormente la apertura sin ese error. Los WAV del repositorio se copiaron a C:\AutoRadio\audios; el estudiante confirmó reproducción audible manual. La copia temporal A0001.wav fue una prueba de audio, no una correspondencia exacta con la duración histórica del catálogo.

SQL/10_demo_musical_aislada.sql creó una lista de prueba con DEMO-M01, DEMO-M02 y DEMO-M03; los tres WAV duran 9 segundos según wave de Python. El historial SQL registró una reproducción AUTO para cada código. SQL/11_demo_publicitaria.sql creó DEMO-PUB01 con dos anuncios de prueba; DEMO-P01 quedó EMITIDA a las 15:16:52 y DEMO-P02 a las 15:16:58 del 30/11/2026 (hora local). La consulta de auditoría mostró dos INSERT con estado PENDIENTE y dos UPDATE de PENDIENTE a EMITIDA. La consulta excluyendo códigos DEMO-% devolvió 768 EMITIDA y 192 OMITIDA. El total operativo incluye dos anuncios nuevos; no deben incorporarse al DW histórico sin separar el alcance de demostración.

Evidencia: salidas de consola y capturas aportadas por el estudiante; no se publican capturas con identificadores locales. La prueba acredita apertura, audio manual confirmado por el operador, historial AUTO, emisión de dos anuncios y auditoría en la base existente reparada. No acredita instalación integral desde cero, todos los controles multimedia ni retorno musical continuo tras la publicidad. La instalación independiente de bases nuevas sigue pendiente.

## Reconstrucción independiente confirmada — 30/11/2026

En el mismo equipo Windows, la instancia localhost\\SQLEXPRESS estaba inicialmente sin bases de usuario. El primer intento del instalador PowerShell falló por la palabra clave DataSource; se corrigió en a5e4d5f. El segundo intento conectó a SQLEXPRESS y ejecutó los cuatro scripts OLTP (13, 8, 3 y 3 lotes), finalizando sin errores entre 15:54:49 y 15:54:54, hora local. El CSV de pruebas mostró 8/8 APROBADO en una sola ejecución: carga/calidad, objetos, cuña/prioridades, función duración (73 s), auditoría COMMIT, vigencia ROLLBACK, SAVEPOINT/COMMIT parcial y TRY/CATCH. Conteos 186/180/6, 967/960/7 y 480 bloques. Se exportaron 13 filas de causas de rechazo, 30 de auditoría y siete objetos SQL.

El instalador DW creó una base nueva en SQLEXPRESS: ETL maestro EXITOSO, 453 ms, cinco etapas exitosas. DimFecha 480 extraídos/16 cargados (464 repeticiones agrupadas), DimCliente 12/12, DimCampana 12/12, DimAudio 180/180, FactEmision 960/960; cero rechazados en cada etapa. Duraciones respectivas 26, 14, 23, 40 y 85 ms. Se verificaron 960 filas protegidas, nueve KPI y 18 objetos enumerados. Resultados: 960 programados, 768 emitidos, 192 omitidos, 80 % cumplimiento, 20 % omisión, 36.98 s atraso, 29696 s emitidos, 12 campañas y 12 clientes.

MongoDB: con PyMongo 4.20.2 y el instalador actualizado en 4aaa488, se creó la base nueva RadioCelendinAutoRadio_EF_NoSQL_Verificacion en el servicio local existente. Conteos: 180 audios, 12 campañas, 12 clientes, 960 emisiones y una auditoría (1165 documentos); índices de código, cliente, bloque/audio, fecha/campaña y estado confirmados. Agregación real: 960/768/192, 29696 s y atraso 36.98046875 s. Coincidencia de indicadores con DW. No es restauración BSON ni instalación de un motor nuevo.

Fuente: salidas de consola y CSV comunicados por el estudiante. Se omiten usuarios locales. Estos resultados actualizan los estados pendientes de reconstrucción OLTP, DW y MongoDB de secciones anteriores. Quedan por comprobar permisos efectivos BI, rechazo de reinstalaciones, aplicación sobre nueva base y demás criterios de cierre no cubiertos. No se afirma instalación desde cero del sistema operativo ni de los motores.

## Permisos efectivos BI en DW reconstruido — 30/11/2026

En SQLEXPRESS, EXECUTE AS USER='usr_BI_Consulta' permitió consultar 960 filas de dbo.vw_BI_Emisiones_Protegida. HAS_PERMS_BY_NAME sobre dbo.FactEmision devolvió 0 para SELECT, INSERT, UPDATE y DELETE. REVERT completado sin errores según salida de consola del estudiante. Se comprueba acceso autorizado a la vista y ausencia de permisos efectivos directos sobre la tabla de hechos; no se ejecutaron escrituras ni se afirma una auditoría exhaustiva de seguridad. Actualiza el pendiente de permisos BI de la sección anterior.

## Protección contra reinstalaciones — 30/11/2026

SQL Server y MongoDB rechazaron la segunda carga sobre bases existentes. El primer rechazo SQL intentó exportar evidencias desde master; se corrigió en b59788c. La repetición a las 16:03:30–16:03:31 hora local devolvió código 2 y mensaje PROTECCION sin error secundario. Consulta posterior en SQLEXPRESS confirmó 180 audios, 768 EMITIDA y 192 OMITIDA. MongoDB rechazó la carga en la base de verificación con mensaje Base existente: no se modifica. Pendiente probar rechazo del instalador DW y aplicación contra la instancia nueva.

## AutoRadio sobre OLTP reconstruido en SQLEXPRESS — 30/11/2026

Se ejecutaron SQL/09_reparar_tablas_aplicacion.sql y SQL/10_demo_musical_aislada.sql en la instancia independiente. Se configuró la aplicación compilada para SQLEXPRESS y se observó reproducción musical automática. Una consulta directa en esa instancia confirmó DEMO-M01, DEMO-M02 y DEMO-M03 con una reproducción AUTO cada uno. SQL/11_demo_publicitaria.sql creó DEMO-PUB01 con dos anuncios pendientes programados a las 16:18:25. A las 16:18:55 ambos seguían pendientes. Tras detener, actualizar biblioteca y horarios y activar de nuevo PLAY AUTO, una captura mostró el primer anuncio en reproducción. La consulta final confirmó DEMO-P01 EMITIDA a las 16:19:56 y DEMO-P02 EMITIDA a las 16:20:01. Los tres registros musicales seguían presentes. Fuente: consola y capturas del estudiante. Se acredita emisión de un bloque pendiente y registro musical en la instancia reconstruida; no se acredita puntualidad exacta, reanudación posterior de música ni causa raíz del retraso. Los registros DEMO no forman parte del DW histórico.

## Protección del origen DW e integridad posterior — 30/11/2026

La segunda ejecución de INSTALAR_DW_EF.bat contra localhost\\SQLEXPRESS se detuvo con error 51000: Origen no corresponde a la base sintetica inicial, después de añadir los datos DEMO al OLTP. La consulta posterior al DW confirmó 960 filas, 768 emitidos, 192 omitidos y nueve indicadores. Se verifica el rechazo del origen alterado y la conservación de los conteos; no se alcanzó la comprobación específica DB_ID del DW existente porque el control de origen precede a ese control. No se eliminaron bases según la salida del instalador.

## Notebook Spark ejecutado en entorno virtual independiente — 30/11/2026

En la copia clonada, Python 3.11 con PySpark 3.5.3, Java Temurin 17.0.21.1 y nbconvert 7.17.2 permitió ejecutar el notebook 03_spark_autoradio.ipynb y generar una copia validada separada. La inspección con nbformat confirmó seis celdas de código, seis ejecutadas y cero salidas de tipo error. Se cargaron 960 filas. DataFrame y Spark SQL devolvieron 80 programados y 64 emitidos por cada una de las 12 campañas; RDD coincidió en 64 emitidos por campaña. Media de atraso 36.98046875 s y desviación estándar 21.639053588297166 s. Benchmark exploratorio local: 100 filas 0.435599 s, 500 filas 0.249180 s, 960 filas 0.251179 s, 12 grupos en cada caso. No sustituye el benchmark equivalente de cinco repeticiones ni acredita escalabilidad distribuida. Se observaron advertencias de Hadoop, metadatos de celdas, transporte local del kernel y cierre de proceso; no hubo errores de tipo error en las celdas. Fuente: salida de consola aportada por el estudiante; el notebook generado permanece local, no se ha recibido ni publicado. Pendiente comprobar Power BI y restaurar ajustes de AutoRadio.

## Apertura de Power BI desde copia clonada — 30/11/2026

El estudiante abrió 03_bi/RadioCelendin_AutoRadio_EF_Dashboard.pbix desde la carpeta de verificación. La captura muestra nueve KPI coincidentes: 960 programados, 768 emitidos, 192 omitidos, 80 % cumplimiento, 20 % omisión, 12 clientes, 12 campañas, 36.98 s atraso y 29696 s emitidos. Se observan gráficos por estado, fecha y campaña, segmentadores y las tablas DiccionarioKPI y vista protegida en el panel de datos. Se acredita apertura y visualización de resultados almacenados; no se acredita actualización de datos desde SQLEXPRESS en esta prueba. Pendiente restaurar configuración original de AutoRadio. Las limitaciones de puntualidad publicitaria, retorno musical, comprobación específica de DW existente y alcance local de las pruebas se mantienen explícitas.
