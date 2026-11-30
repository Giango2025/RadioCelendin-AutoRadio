-- Demo publicitaria: agrega registros identificables, no actualiza hechos historicos.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'RadioCelendinAutoRadio_EF_LAB' THROW 51000,'Base incorrecta',1;
DECLARE @ref varchar(12)='DEMO-PUB01', @hora datetime2(0)=DATEADD(MINUTE,2,SYSDATETIME());
DECLARE @demo TABLE(codigo varchar(12) PRIMARY KEY,titulo nvarchar(140),tipo varchar(10),duracion int,ruta nvarchar(255));
INSERT @demo VALUES
('DEMO-C01',N'Demo apertura','CUNA',4,N'C:\AutoRadio\audios\apertura_prueba.wav'),
('DEMO-P01',N'Demo anuncio 1','ANUNCIO',5,N'C:\AutoRadio\audios\anuncio_prueba.wav'),
('DEMO-P02',N'Demo anuncio 2','ANUNCIO',5,N'C:\AutoRadio\audios\anuncio_prueba.wav');
BEGIN TRY
 BEGIN TRANSACTION;
 IF EXISTS(SELECT 1 FROM dbo.Bloque WHERE referencia=@ref) THROW 51001,'Bloque demo ya existe; no se duplica',1;
 IF EXISTS(SELECT 1 FROM dbo.SpotProgramado WHERE estado='PENDIENTE') THROW 51002,'Existen anuncios pendientes; revisar antes de continuar',1;
 IF (SELECT COUNT(*) FROM dbo.Campana WHERE codigo IN ('C01','C02') AND CONVERT(date,@hora) BETWEEN fecha_inicio AND fecha_fin)<>2
 THROW 51003,'Campanas no vigentes',1;
 IF EXISTS(SELECT 1 FROM dbo.Audio a JOIN @demo d ON a.codigo=d.codigo WHERE a.titulo<>d.titulo OR a.tipo<>d.tipo OR a.duracion_seg<>d.duracion OR a.ruta<>d.ruta OR a.formato<>'WAV')
 THROW 51004,'Codigo demo ocupado por datos distintos',1;
 INSERT dbo.Audio(codigo,titulo,artista,genero,tipo,formato,duracion_seg,ruta)
 SELECT d.codigo,d.titulo,N'Sintetico EF',N'Prueba',d.tipo,'WAV',d.duracion,d.ruta FROM @demo d
 WHERE NOT EXISTS(SELECT 1 FROM dbo.Audio a WHERE a.codigo=d.codigo);
 INSERT dbo.Bloque(referencia,fecha_hora,codigo_cuna) VALUES(@ref,@hora,'DEMO-C01');
 EXEC dbo.usp_ProgramarSpot @BloqueRef=@ref,@CampanaCodigo='C01',@AudioCodigo='DEMO-P01',@Prioridad=1;
 EXEC dbo.usp_ProgramarSpot @BloqueRef=@ref,@CampanaCodigo='C02',@AudioCodigo='DEMO-P02',@Prioridad=2;
 COMMIT;
 SELECT b.referencia,b.fecha_hora,s.prioridad,s.codigo_audio,s.estado FROM dbo.Bloque b JOIN dbo.SpotProgramado s ON s.bloque_id=b.bloque_id WHERE b.referencia=@ref ORDER BY s.prioridad;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
