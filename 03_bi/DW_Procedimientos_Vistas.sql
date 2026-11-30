
CREATE   PROCEDURE dbo.usp_ETL_DimAudio
    @EjecucionID UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @EjecucionID IS NULL
        SET @EjecucionID = NEWID();

    DECLARE @Inicio DATETIME2 = SYSDATETIME();
    DECLARE @Fin DATETIME2;
    DECLARE @Extraidos INT = 0;
    DECLARE @Cargados INT = 0;
    DECLARE @Rechazados INT = 0;
    DECLARE @Error NVARCHAR(4000);

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. EXTRACCION Y TRANSFORMACION

        SELECT
            LTRIM(RTRIM(codigo)) AS CodigoAudio,
            LTRIM(RTRIM(titulo)) AS Titulo,
            LTRIM(RTRIM(artista)) AS Artista,
            LTRIM(RTRIM(genero)) AS Genero,
            UPPER(LTRIM(RTRIM(tipo))) AS Tipo,
            duracion_seg AS DuracionSeg,
            UPPER(LTRIM(RTRIM(formato))) AS Formato
        INTO #AudiosOrigen
        FROM RadioCelendinAutoRadio_EF_LAB.dbo.Audio;

        SET @Extraidos = @@ROWCOUNT;

        -- 2. VALIDACION DE CALIDAD

        SELECT @Rechazados = COUNT(*)
        FROM #AudiosOrigen
        WHERE CodigoAudio IS NULL
           OR CodigoAudio = ''
           OR Titulo IS NULL
           OR Titulo = ''
           OR Artista IS NULL
           OR Genero IS NULL
           OR Tipo IS NULL
           OR Tipo NOT IN ('MUSICA', 'ANUNCIO', 'CUNA')
           OR DuracionSeg IS NULL
           OR DuracionSeg <= 0
           OR Formato IS NULL
           OR Formato = '';

        -- 3. CARGA SIN DUPLICADOS

        INSERT INTO dbo.DimAudio
        (
            CodigoAudio,
            Titulo,
            Artista,
            Genero,
            Tipo,
            DuracionSeg,
            Formato
        )
        SELECT
            a.CodigoAudio,
            a.Titulo,
            a.Artista,
            a.Genero,
            a.Tipo,
            a.DuracionSeg,
            a.Formato
        FROM #AudiosOrigen a
        WHERE a.CodigoAudio IS NOT NULL
          AND a.CodigoAudio <> ''
          AND a.Titulo IS NOT NULL
          AND a.Titulo <> ''
          AND a.Artista IS NOT NULL
          AND a.Genero IS NOT NULL
          AND a.Tipo IN ('MUSICA', 'ANUNCIO', 'CUNA')
          AND a.DuracionSeg > 0
          AND a.Formato IS NOT NULL
          AND a.Formato <> ''
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.DimAudio d
              WHERE d.CodigoAudio = a.CodigoAudio
          );

        SET @Cargados = @@ROWCOUNT;
        SET @Fin = SYSDATETIME();

        -- 4. REGISTRO EN BITACORA

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Extraccion, transformacion y carga de audios',
            'DimAudio',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            @Cargados,
            @Rechazados,
            'EXITOSO',
            CONCAT(
                'Audios cargados: ', @Cargados,
                '. Rechazados: ', @Rechazados,
                '. Existentes: ',
                @Extraidos - @Cargados - @Rechazados
            )
        );

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        SET @Error = ERROR_MESSAGE();

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Fin = SYSDATETIME();

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Carga de audios',
            'DimAudio',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            0,
            @Rechazados,
            'ERROR',
            @Error
        );

        THROW;

    END CATCH;
END;

GO

CREATE   PROCEDURE dbo.usp_ETL_DimCampana
    @EjecucionID UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @EjecucionID IS NULL
        SET @EjecucionID = NEWID();

    DECLARE @Inicio DATETIME2 = SYSDATETIME();
    DECLARE @Fin DATETIME2;
    DECLARE @Extraidos INT = 0;
    DECLARE @Cargados INT = 0;
    DECLARE @Rechazados INT = 0;
    DECLARE @Error NVARCHAR(4000);

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. EXTRACCION Y TRANSFORMACION

        SELECT
            campana_id AS CampanaIDOrigen,
            LTRIM(RTRIM(codigo)) AS CodigoCampana,
            LTRIM(RTRIM(nombre)) AS NombreCampana,
            fecha_inicio AS FechaInicio,
            fecha_fin AS FechaFin
        INTO #CampanasOrigen
        FROM RadioCelendinAutoRadio_EF_LAB.dbo.Campana;

        SET @Extraidos = @@ROWCOUNT;

        -- 2. VALIDACION DE CALIDAD

        SELECT @Rechazados = COUNT(*)
        FROM #CampanasOrigen
        WHERE CampanaIDOrigen IS NULL
           OR CodigoCampana IS NULL
           OR CodigoCampana = ''
           OR NombreCampana IS NULL
           OR NombreCampana = ''
           OR FechaInicio IS NULL
           OR FechaFin IS NULL
           OR FechaFin < FechaInicio;

        -- 3. CARGA SIN DUPLICADOS

        INSERT INTO dbo.DimCampana
        (
            CampanaIDOrigen,
            CodigoCampana,
            NombreCampana,
            FechaInicio,
            FechaFin
        )
        SELECT
            c.CampanaIDOrigen,
            c.CodigoCampana,
            c.NombreCampana,
            c.FechaInicio,
            c.FechaFin
        FROM #CampanasOrigen c
        WHERE c.CampanaIDOrigen IS NOT NULL
          AND c.CodigoCampana IS NOT NULL
          AND c.CodigoCampana <> ''
          AND c.NombreCampana IS NOT NULL
          AND c.NombreCampana <> ''
          AND c.FechaInicio IS NOT NULL
          AND c.FechaFin IS NOT NULL
          AND c.FechaFin >= c.FechaInicio
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.DimCampana d
              WHERE d.CampanaIDOrigen =
                    c.CampanaIDOrigen
          );

        SET @Cargados = @@ROWCOUNT;
        SET @Fin = SYSDATETIME();

        -- 4. REGISTRO EN BITACORA

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Extraccion, transformacion y carga de campanas',
            'DimCampana',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            @Cargados,
            @Rechazados,
            'EXITOSO',
            CONCAT(
                'Campanas cargadas: ', @Cargados,
                '. Rechazadas: ', @Rechazados,
                '. Existentes: ',
                @Extraidos - @Cargados - @Rechazados
            )
        );

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        SET @Error = ERROR_MESSAGE();

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Fin = SYSDATETIME();

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Carga de campanas',
            'DimCampana',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            0,
            @Rechazados,
            'ERROR',
            @Error
        );

        THROW;

    END CATCH;
END;

GO

CREATE   PROCEDURE dbo.usp_ETL_DimCliente
    @EjecucionID UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @EjecucionID IS NULL
        SET @EjecucionID = NEWID();

    DECLARE @Inicio DATETIME2 = SYSDATETIME();
    DECLARE @Fin DATETIME2;
    DECLARE @Extraidos INT = 0;
    DECLARE @Cargados INT = 0;
    DECLARE @Rechazados INT = 0;
    DECLARE @Error NVARCHAR(4000);

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. EXTRACCION Y TRANSFORMACION

        SELECT
            cliente_id AS ClienteIDOrigen,
            LTRIM(RTRIM(nombre)) AS NombreCliente
        INTO #ClientesOrigen
        FROM RadioCelendinAutoRadio_EF_LAB.dbo.Cliente;

        SET @Extraidos = @@ROWCOUNT;

        -- 2. VALIDACION

        SELECT @Rechazados = COUNT(*)
        FROM #ClientesOrigen
        WHERE ClienteIDOrigen IS NULL
           OR NombreCliente IS NULL
           OR NombreCliente = '';

        -- 3. CARGA SIN DUPLICADOS

        INSERT INTO dbo.DimCliente
        (
            ClienteIDOrigen,
            NombreCliente
        )
        SELECT
            c.ClienteIDOrigen,
            c.NombreCliente
        FROM #ClientesOrigen c
        WHERE c.ClienteIDOrigen IS NOT NULL
          AND c.NombreCliente IS NOT NULL
          AND c.NombreCliente <> ''
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.DimCliente d
              WHERE d.ClienteIDOrigen =
                    c.ClienteIDOrigen
          );

        SET @Cargados = @@ROWCOUNT;
        SET @Fin = SYSDATETIME();

        -- 4. REGISTRO EN BITACORA

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Extraccion, transformacion y carga de clientes',
            'DimCliente',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            @Cargados,
            @Rechazados,
            'EXITOSO',
            CONCAT(
                'Clientes cargados: ', @Cargados,
                '. Rechazados: ', @Rechazados,
                '. Existentes: ',
                @Extraidos - @Cargados - @Rechazados
            )
        );

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        SET @Error = ERROR_MESSAGE();

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Fin = SYSDATETIME();

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Carga de clientes',
            'DimCliente',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            0,
            @Rechazados,
            'ERROR',
            @Error
        );

        THROW;

    END CATCH;
END;

GO

CREATE   PROCEDURE dbo.usp_ETL_DimFecha
    @EjecucionID UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET LANGUAGE Spanish;

    IF @EjecucionID IS NULL
        SET @EjecucionID = NEWID();

    DECLARE @Inicio DATETIME2 = SYSDATETIME();
    DECLARE @Fin DATETIME2;
    DECLARE @Extraidos INT = 0;
    DECLARE @Cargados INT = 0;
    DECLARE @Rechazados INT = 0;
    DECLARE @FechasUnicas INT = 0;
    DECLARE @Error NVARCHAR(4000);

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. EXTRACCION

        SELECT
            CAST(fecha_hora AS DATE) AS Fecha
        INTO #FechasOrigen
        FROM RadioCelendinAutoRadio_EF_LAB.dbo.Bloque;

        SET @Extraidos = @@ROWCOUNT;

        -- 2. VALIDACION

        SELECT @Rechazados = COUNT(*)
        FROM #FechasOrigen
        WHERE Fecha IS NULL;

        SELECT @FechasUnicas = COUNT(DISTINCT Fecha)
        FROM #FechasOrigen;

        -- 3. TRANSFORMACION

        ;WITH FechasTransformadas AS
        (
            SELECT DISTINCT
                CONVERT(
                    INT,
                    CONVERT(CHAR(8), Fecha, 112)
                ) AS FechaKey,

                Fecha,
                YEAR(Fecha) AS Anio,
                DATEPART(QUARTER, Fecha) AS Trimestre,
                MONTH(Fecha) AS Mes,

                UPPER(LEFT(DATENAME(MONTH, Fecha), 1))
                + SUBSTRING(
                    DATENAME(MONTH, Fecha), 2, 30
                ) AS NombreMes,

                DAY(Fecha) AS Dia,

                UPPER(LEFT(DATENAME(WEEKDAY, Fecha), 1))
                + SUBSTRING(
                    DATENAME(WEEKDAY, Fecha), 2, 30
                ) AS NombreDia

            FROM #FechasOrigen
            WHERE Fecha IS NOT NULL
        )

        -- 4. CARGA SIN DUPLICADOS

        INSERT INTO dbo.DimFecha
        (
            FechaKey,
            Fecha,
            Anio,
            Trimestre,
            Mes,
            NombreMes,
            Dia,
            NombreDia
        )
        SELECT
            f.FechaKey,
            f.Fecha,
            f.Anio,
            f.Trimestre,
            f.Mes,
            f.NombreMes,
            f.Dia,
            f.NombreDia
        FROM FechasTransformadas f
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dbo.DimFecha d
            WHERE d.FechaKey = f.FechaKey
        );

        SET @Cargados = @@ROWCOUNT;
        SET @Fin = SYSDATETIME();

        -- 5. BITACORA DE EJECUCION

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Extraccion, transformacion y carga de fechas',
            'DimFecha',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            @Cargados,
            @Rechazados,
            'EXITOSO',
            CONCAT(
                'Fechas unicas: ', @FechasUnicas,
                '. Nuevas: ', @Cargados,
                '. Existentes: ',
                @FechasUnicas - @Cargados,
                '. Repeticiones agrupadas: ',
                @Extraidos - @Rechazados - @FechasUnicas
            )
        );

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        SET @Error = ERROR_MESSAGE();

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Fin = SYSDATETIME();

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Carga de fechas',
            'DimFecha',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            0,
            @Rechazados,
            'ERROR',
            @Error
        );

        THROW;

    END CATCH;
END;

GO

CREATE   PROCEDURE dbo.usp_ETL_FactEmision
    @EjecucionID UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @EjecucionID IS NULL
        SET @EjecucionID = NEWID();

    DECLARE @Inicio DATETIME2 = SYSDATETIME();
    DECLARE @Fin DATETIME2;
    DECLARE @Extraidos INT = 0;
    DECLARE @Cargados INT = 0;
    DECLARE @Rechazados INT = 0;
    DECLARE @Error NVARCHAR(4000);

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 1. EXTRACCION Y TRANSFORMACION

        SELECT
            s.programacion_id AS ProgramacionIDOrigen,
            df.FechaKey,
            dc.ClienteKey,
            dca.CampanaKey,
            da.AudioKey,
            b.fecha_hora AS FechaHoraProgramada,
            s.emision_real AS FechaHoraReal,
            s.prioridad AS Prioridad,
            s.estado AS Estado,
            1 AS Programados,

            CASE
                WHEN s.estado = 'EMITIDA' THEN 1
                ELSE 0
            END AS Emitidos,

            CASE
                WHEN s.estado = 'OMITIDA' THEN 1
                ELSE 0
            END AS Omitidos,

            da.DuracionSeg,

            CASE
                WHEN s.estado = 'EMITIDA'
                 AND s.emision_real IS NOT NULL
                THEN DATEDIFF(
                    SECOND,
                    b.fecha_hora,
                    s.emision_real
                )
                ELSE NULL
            END AS AtrasoSeg

        INTO #EmisionOrigen

        FROM RadioCelendinAutoRadio_EF_LAB.dbo.SpotProgramado s

        LEFT JOIN RadioCelendinAutoRadio_EF_LAB.dbo.Bloque b
            ON s.bloque_id = b.bloque_id

        LEFT JOIN RadioCelendinAutoRadio_EF_LAB.dbo.Campana c
            ON s.campana_id = c.campana_id

        LEFT JOIN dbo.DimFecha df
            ON df.Fecha = CAST(b.fecha_hora AS DATE)

        LEFT JOIN dbo.DimCliente dc
            ON dc.ClienteIDOrigen = c.cliente_id

        LEFT JOIN dbo.DimCampana dca
            ON dca.CampanaIDOrigen = s.campana_id

        LEFT JOIN dbo.DimAudio da
            ON da.CodigoAudio = LTRIM(RTRIM(s.codigo_audio));

        SET @Extraidos = @@ROWCOUNT;

        -- 2. VALIDACION DE CALIDAD

        SELECT *,
            CASE
                WHEN FechaKey IS NULL
                  OR ClienteKey IS NULL
                  OR CampanaKey IS NULL
                  OR AudioKey IS NULL
                  OR FechaHoraProgramada IS NULL
                  OR DuracionSeg IS NULL
                  OR DuracionSeg <= 0
                  OR Prioridad IS NULL
                  OR Prioridad NOT BETWEEN 1 AND 99
                  OR Estado IS NULL
                  OR Estado NOT IN ('EMITIDA', 'OMITIDA')
                  OR (Estado = 'EMITIDA'
                      AND FechaHoraReal IS NULL)
                  OR (Estado = 'OMITIDA'
                      AND FechaHoraReal IS NOT NULL)
                THEN 0
                ELSE 1
            END AS EsValido
        INTO #EmisionValidada
        FROM #EmisionOrigen;

        SELECT @Rechazados = COUNT(*)
        FROM #EmisionValidada
        WHERE EsValido = 0;

        -- 3. CARGA SIN DUPLICADOS

        INSERT INTO dbo.FactEmision
        (
            ProgramacionIDOrigen,
            FechaKey,
            ClienteKey,
            CampanaKey,
            AudioKey,
            FechaHoraProgramada,
            FechaHoraReal,
            Prioridad,
            Estado,
            Programados,
            Emitidos,
            Omitidos,
            DuracionSeg,
            AtrasoSeg
        )
        SELECT
            e.ProgramacionIDOrigen,
            e.FechaKey,
            e.ClienteKey,
            e.CampanaKey,
            e.AudioKey,
            e.FechaHoraProgramada,
            e.FechaHoraReal,
            e.Prioridad,
            e.Estado,
            e.Programados,
            e.Emitidos,
            e.Omitidos,
            e.DuracionSeg,
            e.AtrasoSeg

        FROM #EmisionValidada e

        WHERE e.EsValido = 1
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.FactEmision f
              WHERE f.ProgramacionIDOrigen =
                    e.ProgramacionIDOrigen
          );

        SET @Cargados = @@ROWCOUNT;
        SET @Fin = SYSDATETIME();

        -- 4. REGISTRO EN BITACORA

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Extraccion, transformacion y carga de emisiones',
            'FactEmision',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            @Cargados,
            @Rechazados,
            'EXITOSO',
            CONCAT(
                'Emisiones cargadas: ', @Cargados,
                '. Rechazadas: ', @Rechazados,
                '. Existentes: ',
                @Extraidos - @Cargados - @Rechazados
            )
        );

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        SET @Error = ERROR_MESSAGE();

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Fin = SYSDATETIME();

        INSERT INTO dbo.BitacoraETL
        (
            EjecucionID,
            Proceso,
            TablaDestino,
            FechaInicio,
            FechaFin,
            DuracionMs,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            Estado,
            Mensaje
        )
        VALUES
        (
            @EjecucionID,
            'Carga de emisiones',
            'FactEmision',
            @Inicio,
            @Fin,
            DATEDIFF_BIG(MILLISECOND, @Inicio, @Fin),
            @Extraidos,
            0,
            @Rechazados,
            'ERROR',
            @Error
        );

        THROW;

    END CATCH;
END;

GO

CREATE   PROCEDURE dbo.usp_ETL_Maestro
    @EjecucionID UNIQUEIDENTIFIER = NULL
AS
BEGIN

    SET NOCOUNT ON;

    IF @EjecucionID IS NULL
        SET @EjecucionID = NEWID();

    DECLARE @Inicio DATETIME2 = SYSDATETIME();
    DECLARE @Fin DATETIME2;
    DECLARE @ProcesoActual NVARCHAR(100);
    DECLARE @Error NVARCHAR(4000);

    BEGIN TRY

        -- 1. CARGAR DIMENSION FECHA

        SET @ProcesoActual = 'DimFecha';

        EXEC dbo.usp_ETL_DimFecha
            @EjecucionID = @EjecucionID;

        -- 2. CARGAR DIMENSION CLIENTE

        SET @ProcesoActual = 'DimCliente';

        EXEC dbo.usp_ETL_DimCliente
            @EjecucionID = @EjecucionID;

        -- 3. CARGAR DIMENSION CAMPANA

        SET @ProcesoActual = 'DimCampana';

        EXEC dbo.usp_ETL_DimCampana
            @EjecucionID = @EjecucionID;

        -- 4. CARGAR DIMENSION AUDIO

        SET @ProcesoActual = 'DimAudio';

        EXEC dbo.usp_ETL_DimAudio
            @EjecucionID = @EjecucionID;

        -- 5. CARGAR TABLA DE HECHOS

        SET @ProcesoActual = 'FactEmision';

        EXEC dbo.usp_ETL_FactEmision
            @EjecucionID = @EjecucionID;

        -- 6. RESULTADO GENERAL

        SET @Fin = SYSDATETIME();

        SELECT
            @EjecucionID AS EjecucionID,
            @Inicio AS FechaInicio,
            @Fin AS FechaFin,
            DATEDIFF_BIG(
                MILLISECOND,
                @Inicio,
                @Fin
            ) AS DuracionTotalMs,
            'EXITOSO' AS EstadoGeneral;

        -- 7. DETALLE DE LOS PROCESOS

        SELECT
            LogID,
            Proceso,
            TablaDestino,
            RegistrosExtraidos,
            RegistrosCargados,
            RegistrosRechazados,
            DuracionMs,
            Estado,
            Mensaje
        FROM dbo.BitacoraETL
        WHERE EjecucionID = @EjecucionID
        ORDER BY LogID;

    END TRY

    BEGIN CATCH

        SET @Fin = SYSDATETIME();
        SET @Error = ERROR_MESSAGE();

        SELECT
            @EjecucionID AS EjecucionID,
            @ProcesoActual AS ProcesoConError,
            @Inicio AS FechaInicio,
            @Fin AS FechaFin,
            DATEDIFF_BIG(
                MILLISECOND,
                @Inicio,
                @Fin
            ) AS DuracionTotalMs,
            'ERROR' AS EstadoGeneral,
            @Error AS MensajeError;

        THROW;

    END CATCH;

END;

GO

-- ============================================
-- PASO 20.7.4
-- VISTA ANALITICA PROTEGIDA PARA POWER BI
-- RADIO CELENDIN AUTORADIO
-- ============================================

CREATE   VIEW dbo.vw_BI_Emisiones_Protegida
AS

SELECT

    d.FechaKey,
    d.Fecha,
    d.Anio,
    d.Mes,
    d.Dia,

    f.ClienteKey,

    CONCAT('CLIENTE-', f.ClienteKey)
        AS ClienteProtegido,

    f.CampanaKey,

    CONCAT('CAMPANA-', f.CampanaKey)
        AS CampanaProtegida,

    f.AudioKey,

    a.Tipo AS TipoAudio,

    f.Estado,
    f.Programados,
    f.Emitidos,
    f.Omitidos,
    f.DuracionSeg,
    f.AtrasoSeg,

    CASE
        WHEN f.Emitidos = 1
        THEN f.DuracionSeg
        ELSE 0
    END AS TiempoEmitidoSeg

FROM dbo.FactEmision AS f

INNER JOIN dbo.DimFecha AS d
    ON f.FechaKey = d.FechaKey

INNER JOIN dbo.DimCliente AS cl
    ON f.ClienteKey = cl.ClienteKey

INNER JOIN dbo.DimCampana AS c
    ON f.CampanaKey = c.CampanaKey

INNER JOIN dbo.DimAudio AS a
    ON f.AudioKey = a.AudioKey;


GO

-- ============================================
-- PASO 20.7.3.B
-- VISTA DE INDICADORES POR CAMPANA
-- RADIO CELENDIN AUTORADIO
-- ============================================

CREATE   VIEW dbo.vw_KPI_Campana
AS

SELECT

    c.CampanaKey,

    SUM(f.Programados) AS TotalProgramados,

    SUM(f.Emitidos) AS TotalEmitidos,

    SUM(f.Omitidos) AS TotalOmitidos,

    CAST(
        100.0 * SUM(f.Emitidos) /
        NULLIF(SUM(f.Programados), 0)
        AS DECIMAL(10,2)
    ) AS CumplimientoPct,

    CAST(
        100.0 * SUM(f.Omitidos) /
        NULLIF(SUM(f.Programados), 0)
        AS DECIMAL(10,2)
    ) AS OmisionPct,

    CAST(
        AVG(
            CASE
                WHEN f.Emitidos = 1
                THEN CAST(f.AtrasoSeg AS DECIMAL(18,2))
            END
        )
        AS DECIMAL(10,2)
    ) AS AtrasoPromedioSeg,

    SUM(
        CASE
            WHEN f.Emitidos = 1
            THEN f.DuracionSeg
            ELSE 0
        END
    ) AS TiempoEmitidoSeg

FROM dbo.FactEmision AS f

INNER JOIN dbo.DimCampana AS c
    ON f.CampanaKey = c.CampanaKey

GROUP BY c.CampanaKey;


GO

-- ============================================
-- PASO 20.7.3.D
-- VISTA DE INDICADORES POR CLIENTE
-- RADIO CELENDIN AUTORADIO
-- ============================================

CREATE   VIEW dbo.vw_KPI_Cliente
AS

SELECT

    c.ClienteKey,

    COUNT(DISTINCT f.CampanaKey)
        AS TotalCampanas,

    SUM(f.Programados) AS TotalProgramados,

    SUM(f.Emitidos) AS TotalEmitidos,

    SUM(f.Omitidos) AS TotalOmitidos,

    CAST(
        100.0 * SUM(f.Emitidos) /
        NULLIF(SUM(f.Programados), 0)
        AS DECIMAL(10,2)
    ) AS CumplimientoPct,

    CAST(
        100.0 * SUM(f.Omitidos) /
        NULLIF(SUM(f.Programados), 0)
        AS DECIMAL(10,2)
    ) AS OmisionPct,

    CAST(
        AVG(
            CASE
                WHEN f.Emitidos = 1
                THEN CAST(f.AtrasoSeg AS DECIMAL(18,2))
            END
        )
        AS DECIMAL(10,2)
    ) AS AtrasoPromedioSeg,

    SUM(
        CASE
            WHEN f.Emitidos = 1
            THEN f.DuracionSeg
            ELSE 0
        END
    ) AS TiempoEmitidoSeg

FROM dbo.FactEmision AS f

INNER JOIN dbo.DimCliente AS c
    ON f.ClienteKey = c.ClienteKey

GROUP BY c.ClienteKey;


GO

-- ============================================
-- PASO 20.7.3.C
-- VISTA DE INDICADORES POR FECHA
-- RADIO CELENDIN AUTORADIO
-- ============================================

CREATE   VIEW dbo.vw_KPI_Fecha
AS

SELECT

    d.FechaKey,
    d.Fecha,
    d.Anio,
    d.Mes,
    d.Dia,

    SUM(f.Programados) AS TotalProgramados,

    SUM(f.Emitidos) AS TotalEmitidos,

    SUM(f.Omitidos) AS TotalOmitidos,

    CAST(
        100.0 * SUM(f.Emitidos) /
        NULLIF(SUM(f.Programados), 0)
        AS DECIMAL(10,2)
    ) AS CumplimientoPct,

    CAST(
        100.0 * SUM(f.Omitidos) /
        NULLIF(SUM(f.Programados), 0)
        AS DECIMAL(10,2)
    ) AS OmisionPct,

    CAST(
        AVG(
            CASE
                WHEN f.Emitidos = 1
                THEN CAST(f.AtrasoSeg AS DECIMAL(18,2))
            END
        )
        AS DECIMAL(10,2)
    ) AS AtrasoPromedioSeg,

    SUM(
        CASE
            WHEN f.Emitidos = 1
            THEN f.DuracionSeg
            ELSE 0
        END
    ) AS TiempoEmitidoSeg,

    COUNT(DISTINCT f.CampanaKey)
        AS TotalCampanas,

    COUNT(DISTINCT f.ClienteKey)
        AS TotalClientes

FROM dbo.FactEmision AS f

INNER JOIN dbo.DimFecha AS d
    ON f.FechaKey = d.FechaKey

GROUP BY
    d.FechaKey,
    d.Fecha,
    d.Anio,
    d.Mes,
    d.Dia;


GO

-- ============================================
-- PASO 20.7.3.A
-- VISTA DE INDICADORES GENERALES
-- RADIO CELENDIN AUTORADIO
-- ============================================

CREATE   VIEW dbo.vw_KPI_General
AS

SELECT

    SUM(Programados) AS TotalProgramados,

    SUM(Emitidos) AS TotalEmitidos,

    SUM(Omitidos) AS TotalOmitidos,

    CAST(
        100.0 * SUM(Emitidos) /
        NULLIF(SUM(Programados), 0)
        AS DECIMAL(10,2)
    ) AS CumplimientoPct,

    CAST(
        100.0 * SUM(Omitidos) /
        NULLIF(SUM(Programados), 0)
        AS DECIMAL(10,2)
    ) AS OmisionPct,

    CAST(
        AVG(
            CASE
                WHEN Emitidos = 1
                THEN CAST(AtrasoSeg AS DECIMAL(18,2))
            END
        )
        AS DECIMAL(10,2)
    ) AS AtrasoPromedioSeg,

    SUM(
        CASE
            WHEN Emitidos = 1
            THEN DuracionSeg
            ELSE 0
        END
    ) AS TiempoEmitidoSeg,

    COUNT(DISTINCT CampanaKey)
        AS TotalCampanas,

    COUNT(DISTINCT ClienteKey)
        AS TotalClientes

FROM dbo.FactEmision;


GO
