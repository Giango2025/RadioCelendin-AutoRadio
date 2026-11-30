-- Preparacion musical de demostracion; no modifica audios ni emisiones historicas.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'RadioCelendinAutoRadio_EF_LAB' THROW 51000,'Base incorrecta',1;
IF OBJECT_ID('dbo.ListaReproduccion','U') IS NULL OR OBJECT_ID('dbo.ListaDetalle','U') IS NULL
    THROW 51001,'Ejecute primero la reparacion de tablas de aplicacion',1;
DECLARE @demo TABLE(codigo varchar(12) PRIMARY KEY,titulo nvarchar(140),artista nvarchar(100),ruta nvarchar(255),orden int);
INSERT @demo VALUES
('DEMO-M01',N'Demo musical 1',N'Sintetico 1',N'C:\AutoRadio\audios\musica_prueba.wav',1),
('DEMO-M02',N'Demo musical 2',N'Sintetico 2',N'C:\AutoRadio\audios\musica_prueba_2.wav',2),
('DEMO-M03',N'Demo musical 3',N'Sintetico 3',N'C:\AutoRadio\audios\musica_prueba_3.wav',3);
BEGIN TRY
 BEGIN TRANSACTION;
 IF EXISTS(SELECT 1 FROM dbo.Audio a JOIN @demo d ON a.codigo=d.codigo WHERE a.titulo<>d.titulo OR a.artista<>d.artista OR a.ruta<>d.ruta OR a.tipo<>'MUSICA' OR a.formato<>'WAV' OR a.duracion_seg<>9)
    THROW 51002,'Codigo demo ocupado por datos distintos',1;
 INSERT dbo.Audio(codigo,titulo,artista,genero,tipo,formato,duracion_seg,ruta)
 SELECT d.codigo,d.titulo,d.artista,N'Prueba', 'MUSICA','WAV',9,d.ruta FROM @demo d
 WHERE NOT EXISTS(SELECT 1 FROM dbo.Audio a WHERE a.codigo=d.codigo);
 IF NOT EXISTS(SELECT 1 FROM dbo.ListaReproduccion WHERE nombre=N'EF - Demo musical aislada')
    INSERT dbo.ListaReproduccion(nombre) VALUES(N'EF - Demo musical aislada');
 DECLARE @lista int=(SELECT lista_id FROM dbo.ListaReproduccion WHERE nombre=N'EF - Demo musical aislada');
 IF EXISTS(SELECT 1 FROM dbo.ListaDetalle x WHERE x.lista_id=@lista AND NOT EXISTS(SELECT 1 FROM @demo d WHERE d.codigo=x.codigo_audio AND d.orden=x.orden))
    THROW 51003,'Lista demo contiene elementos distintos',1;
 INSERT dbo.ListaDetalle(lista_id,codigo_audio,orden)
 SELECT @lista,d.codigo,d.orden FROM @demo d WHERE NOT EXISTS(SELECT 1 FROM dbo.ListaDetalle x WHERE x.lista_id=@lista AND x.codigo_audio=d.codigo);
 COMMIT;
 SELECT @lista AS lista_id,d.orden,a.codigo,a.titulo,a.duracion_seg,a.ruta FROM dbo.ListaDetalle d JOIN dbo.Audio a ON a.codigo=d.codigo_audio WHERE d.lista_id=@lista ORDER BY d.orden;
 SELECT estado,COUNT(*) AS total FROM dbo.SpotProgramado GROUP BY estado;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
