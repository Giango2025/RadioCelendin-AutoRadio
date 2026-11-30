SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'RadioCelendinAutoRadio_EF_LAB' THROW 51000, 'Base incorrecta', 1;

SELECT fila_id, bloque_ref, fecha_hora, codigo_campana, codigo_audio, prioridad, estado, emision_real
INTO #Origen FROM dbo.StgAgenda WHERE lote_id=1;
IF (SELECT COUNT(*) FROM #Origen) <> 967 THROW 51001, 'El lote no tiene 967 filas', 1;

-- Comparacion aislada de conversion y normalizacion; no sustituye la validacion integral del ETL.
CREATE TABLE #Cursor(fila_id int NOT NULL, fecha datetime2(0) NULL, prioridad_num int NULL, estado_normalizado nvarchar(30) NULL);
CREATE TABLE #Conjunto(fila_id int NOT NULL, fecha datetime2(0) NULL, prioridad_num int NULL, estado_normalizado nvarchar(30) NULL);
CREATE TABLE #Mediciones(repeticion int, metodo varchar(20), microsegundos bigint, filas int);
DECLARE @r int=0,@turno int,@metodo int,@inicio datetime2(7),@id int,@fecha nvarchar(30),@prioridad nvarchar(20),@estado nvarchar(30),@us bigint;
WHILE @r<=10
BEGIN
 SET @turno=0;
 WHILE @turno<2
 BEGIN
  SET @metodo=(@r+@turno)%2;
  TRUNCATE TABLE #Cursor;
  TRUNCATE TABLE #Conjunto;
  SET @inicio=SYSUTCDATETIME();
  IF @metodo=0
  BEGIN
   DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT fila_id,fecha_hora,prioridad,estado FROM #Origen;
   OPEN c;
   FETCH NEXT FROM c INTO @id,@fecha,@prioridad,@estado;
   WHILE @@FETCH_STATUS=0
   BEGIN
    INSERT #Cursor VALUES(@id,TRY_CONVERT(datetime2(0),@fecha),TRY_CONVERT(int,@prioridad),UPPER(LTRIM(RTRIM(@estado))));
    FETCH NEXT FROM c INTO @id,@fecha,@prioridad,@estado;
   END;
   CLOSE c;
   DEALLOCATE c;
  END
  ELSE
   INSERT #Conjunto SELECT fila_id,TRY_CONVERT(datetime2(0),fecha_hora),TRY_CONVERT(int,prioridad),UPPER(LTRIM(RTRIM(estado))) FROM #Origen;
  SET @us=DATEDIFF_BIG(microsecond,@inicio,SYSUTCDATETIME());
  IF @metodo=0
  BEGIN
   IF (SELECT COUNT(*) FROM #Cursor)<>967 THROW 51002,'Conteo cursor incorrecto',1;
   IF EXISTS(SELECT * FROM #Cursor EXCEPT SELECT fila_id,TRY_CONVERT(datetime2(0),fecha_hora),TRY_CONVERT(int,prioridad),UPPER(LTRIM(RTRIM(estado))) FROM #Origen)
   OR EXISTS(SELECT fila_id,TRY_CONVERT(datetime2(0),fecha_hora),TRY_CONVERT(int,prioridad),UPPER(LTRIM(RTRIM(estado))) FROM #Origen EXCEPT SELECT * FROM #Cursor)
    THROW 51003,'Diferencia cursor',1;
  END
  ELSE
  BEGIN
   IF (SELECT COUNT(*) FROM #Conjunto)<>967 THROW 51004,'Conteo conjunto incorrecto',1;
   IF EXISTS(SELECT * FROM #Conjunto EXCEPT SELECT fila_id,TRY_CONVERT(datetime2(0),fecha_hora),TRY_CONVERT(int,prioridad),UPPER(LTRIM(RTRIM(estado))) FROM #Origen)
   OR EXISTS(SELECT fila_id,TRY_CONVERT(datetime2(0),fecha_hora),TRY_CONVERT(int,prioridad),UPPER(LTRIM(RTRIM(estado))) FROM #Origen EXCEPT SELECT * FROM #Conjunto)
    THROW 51005,'Diferencia conjunto',1;
  END;
  IF @r>0 INSERT #Mediciones VALUES(@r,CASE WHEN @metodo=0 THEN 'CURSOR' ELSE 'CONJUNTO' END,@us,967);
  SET @turno+=1;
 END;
 SET @r+=1;
END;
SELECT repeticion,metodo,microsegundos,filas,'OK' AS equivalencia FROM #Mediciones ORDER BY repeticion,metodo;
SELECT DISTINCT metodo, PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY microsegundos) OVER(PARTITION BY metodo) AS mediana_us FROM #Mediciones;
