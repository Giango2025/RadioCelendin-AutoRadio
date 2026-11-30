SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'RadioCelendinAutoRadio_EF_LAB'
    THROW 51000, 'Base incorrecta. Cancelado.', 1;
IF OBJECT_ID('dbo.Audio','U') IS NULL
    THROW 51001, 'Falta tabla Audio. Cancelado.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID('dbo.ListaReproduccion','U') IS NULL
        CREATE TABLE dbo.ListaReproduccion (
            lista_id INT IDENTITY PRIMARY KEY,
            nombre NVARCHAR(120) NOT NULL UNIQUE,
            creada_en DATETIME2 NOT NULL DEFAULT SYSDATETIME()
        );
    IF OBJECT_ID('dbo.ListaDetalle','U') IS NULL
        CREATE TABLE dbo.ListaDetalle (
            lista_id INT NOT NULL REFERENCES dbo.ListaReproduccion(lista_id),
            codigo_audio VARCHAR(12) NOT NULL REFERENCES dbo.Audio(codigo),
            orden INT NOT NULL CHECK (orden > 0),
            CONSTRAINT PK_ListaDetalle PRIMARY KEY(lista_id,codigo_audio),
            CONSTRAINT UQ_ListaDetalle_Orden UNIQUE(lista_id,orden)
        );
    IF OBJECT_ID('dbo.HistorialMusical','U') IS NULL
        CREATE TABLE dbo.HistorialMusical (
            reproduccion_id BIGINT IDENTITY PRIMARY KEY,
            codigo_audio VARCHAR(12) NOT NULL REFERENCES dbo.Audio(codigo),
            artista NVARCHAR(100) NOT NULL,
            inicio DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
            modo VARCHAR(8) NOT NULL CHECK (modo IN ('AUTO','MANUAL'))
        );
    COMMIT TRANSACTION;
    SELECT name FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo') AND name IN ('ListaReproduccion','ListaDetalle','HistorialMusical') ORDER BY name;
    PRINT 'Tablas de extension presentes. No se modificaron registros existentes.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
