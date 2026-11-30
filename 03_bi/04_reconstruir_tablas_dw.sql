-- Reconstruccion propuesta a partir de inventarios reales. No es un backup exacto.
-- Ejecutar solo en base nueva mediante INSTALAR_DW_EF.bat. Identidades, defaults y precision datetime2 inferidos.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
CREATE TABLE dbo.DimFecha(
  [FechaKey] int NOT NULL,
  [Fecha] date NOT NULL,
  [Anio] smallint NOT NULL,
  [Trimestre] tinyint NOT NULL,
  [Mes] tinyint NOT NULL,
  [NombreMes] nvarchar(20) NOT NULL,
  [Dia] tinyint NOT NULL,
  [NombreDia] nvarchar(20) NOT NULL,
  CONSTRAINT PK_DimFecha PRIMARY KEY ([FechaKey]),
  CONSTRAINT UQ_DimFecha UNIQUE ([Fecha])
);
CREATE TABLE dbo.DimCliente(
  [ClienteKey] int IDENTITY(1,1) NOT NULL,
  [ClienteIDOrigen] int NOT NULL,
  [NombreCliente] nvarchar(120) NOT NULL,
  CONSTRAINT PK_DimCliente PRIMARY KEY ([ClienteKey]),
  CONSTRAINT UQ_DimCliente UNIQUE ([ClienteIDOrigen])
);
CREATE TABLE dbo.DimCampana(
  [CampanaKey] int IDENTITY(1,1) NOT NULL,
  [CampanaIDOrigen] int NOT NULL,
  [CodigoCampana] varchar(12) NOT NULL,
  [NombreCampana] nvarchar(120) NOT NULL,
  [FechaInicio] date NOT NULL,
  [FechaFin] date NOT NULL,
  CONSTRAINT PK_DimCampana PRIMARY KEY ([CampanaKey]),
  CONSTRAINT UQ_DimCampana UNIQUE ([CampanaIDOrigen]),
  CONSTRAINT CK_DimCampana_1 CHECK (FechaFin>=FechaInicio)
);
CREATE TABLE dbo.DimAudio(
  [AudioKey] int IDENTITY(1,1) NOT NULL,
  [CodigoAudio] varchar(12) NOT NULL,
  [Titulo] nvarchar(140) NOT NULL,
  [Artista] nvarchar(100) NOT NULL,
  [Genero] nvarchar(50) NOT NULL,
  [Tipo] varchar(10) NOT NULL,
  [DuracionSeg] int NOT NULL,
  [Formato] varchar(8) NOT NULL,
  CONSTRAINT PK_DimAudio PRIMARY KEY ([AudioKey]),
  CONSTRAINT UQ_DimAudio UNIQUE ([CodigoAudio]),
  CONSTRAINT CK_DimAudio_1 CHECK (DuracionSeg>0)
);
CREATE TABLE dbo.FactEmision(
  [EmisionKey] bigint IDENTITY(1,1) NOT NULL,
  [ProgramacionIDOrigen] int NOT NULL,
  [FechaKey] int NOT NULL,
  [ClienteKey] int NOT NULL,
  [CampanaKey] int NOT NULL,
  [AudioKey] int NOT NULL,
  [FechaHoraProgramada] datetime2 NOT NULL,
  [FechaHoraReal] datetime2 NULL,
  [Prioridad] tinyint NOT NULL,
  [Estado] varchar(12) NOT NULL,
  [Programados] int NOT NULL,
  [Emitidos] int NOT NULL,
  [Omitidos] int NOT NULL,
  [DuracionSeg] int NOT NULL,
  [AtrasoSeg] int NULL,
  CONSTRAINT PK_FactEmision PRIMARY KEY ([EmisionKey]),
  CONSTRAINT UQ_FactEmision UNIQUE ([ProgramacionIDOrigen]),
  CONSTRAINT CK_FactEmision_1 CHECK (Programados=1),
  CONSTRAINT CK_FactEmision_2 CHECK (Emitidos IN (0,1)),
  CONSTRAINT CK_FactEmision_3 CHECK (Omitidos IN (0,1)),
  CONSTRAINT CK_FactEmision_4 CHECK (Emitidos+Omitidos<=Programados),
  CONSTRAINT CK_FactEmision_5 CHECK (DuracionSeg>0),
  CONSTRAINT CK_FactEmision_6 CHECK (Prioridad BETWEEN 1 AND 99),
  CONSTRAINT FK_Fact_Fecha FOREIGN KEY (FechaKey) REFERENCES dbo.DimFecha(FechaKey),
  CONSTRAINT FK_Fact_Cliente FOREIGN KEY (ClienteKey) REFERENCES dbo.DimCliente(ClienteKey),
  CONSTRAINT FK_Fact_Campana FOREIGN KEY (CampanaKey) REFERENCES dbo.DimCampana(CampanaKey),
  CONSTRAINT FK_Fact_Audio FOREIGN KEY (AudioKey) REFERENCES dbo.DimAudio(AudioKey)
);
CREATE TABLE dbo.BitacoraETL(
  [LogID] bigint IDENTITY(1,1) NOT NULL,
  [EjecucionID] uniqueidentifier NOT NULL,
  [Proceso] nvarchar(100) NOT NULL,
  [TablaDestino] nvarchar(100) NOT NULL,
  [FechaInicio] datetime2 NOT NULL,
  [FechaFin] datetime2 NOT NULL,
  [DuracionMs] bigint NOT NULL,
  [RegistrosExtraidos] int NOT NULL,
  [RegistrosCargados] int NOT NULL,
  [RegistrosRechazados] int NOT NULL,
  [Estado] varchar(15) NOT NULL,
  [Mensaje] nvarchar(4000) NULL,
  [UsuarioSQL] nvarchar(128) NOT NULL DEFAULT ORIGINAL_LOGIN(),
  CONSTRAINT PK_BitacoraETL PRIMARY KEY ([LogID]),
  CONSTRAINT CK_BitacoraETL_1 CHECK (Estado IN ('ERROR','EXITOSO')),
  CONSTRAINT CK_BitacoraETL_2 CHECK (DuracionMs>=0),
  CONSTRAINT CK_BitacoraETL_3 CHECK (RegistrosExtraidos>=0),
  CONSTRAINT CK_BitacoraETL_4 CHECK (RegistrosCargados>=0),
  CONSTRAINT CK_BitacoraETL_5 CHECK (RegistrosRechazados>=0),
  CONSTRAINT CK_BitacoraETL_6 CHECK (FechaFin>=FechaInicio)
);
CREATE TABLE dbo.DiccionarioKPI(
  [CodigoKPI] varchar(10) NOT NULL,
  [Nombre] nvarchar(100) NOT NULL,
  [Definicion] nvarchar(300) NOT NULL,
  [Formula] nvarchar(300) NOT NULL,
  [Unidad] nvarchar(30) NOT NULL,
  [Fuente] nvarchar(150) NOT NULL,
  [Responsable] nvarchar(100) NOT NULL,
  [Frecuencia] nvarchar(100) NOT NULL,
  [ReglaCalidad] nvarchar(300) NOT NULL,
  [Clasificacion] nvarchar(50) NOT NULL,
  CONSTRAINT PK_DiccionarioKPI PRIMARY KEY ([CodigoKPI])
);
COMMIT;
GO
