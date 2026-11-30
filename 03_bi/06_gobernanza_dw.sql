-- Propuesta de diccionario y rol BI para DW nuevo, no exportacion literal.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
INSERT dbo.DiccionarioKPI(CodigoKPI,Nombre,Definicion,Formula,Unidad,Fuente,Responsable,Frecuencia,ReglaCalidad,Clasificacion) VALUES
('K01',N'Total programados',N'Total programados del periodo filtrado',N'SUM(Programados)',N'spots',N'dbo.FactEmision',N'Responsable BI',N'Por actualizacion ETL',N'Cada fila representa un spot',N'Interno - sintetico'),
('K02',N'Total emitidos',N'Total emitidos del periodo filtrado',N'SUM(Emitidos)',N'spots',N'dbo.FactEmision',N'Responsable BI',N'Por actualizacion ETL',N'Emitidos entre 0 y 1',N'Interno - sintetico'),
('K03',N'Total omitidos',N'Total omitidos del periodo filtrado',N'SUM(Omitidos)',N'spots',N'dbo.FactEmision',N'Responsable BI',N'Por actualizacion ETL',N'Omitidos entre 0 y 1',N'Interno - sintetico'),
('K04',N'Cumplimiento',N'Cumplimiento del periodo filtrado',N'100*SUM(Emitidos)/NULLIF(SUM(Programados),0)',N'%',N'dbo.FactEmision',N'Responsable BI',N'Por actualizacion ETL',N'Denominador no nulo',N'Interno - sintetico'),
('K05',N'Omision',N'Omision del periodo filtrado',N'100*SUM(Omitidos)/NULLIF(SUM(Programados),0)',N'%',N'dbo.FactEmision',N'Responsable BI',N'Por actualizacion ETL',N'Denominador no nulo',N'Interno - sintetico'),
('K06',N'Atraso promedio',N'Atraso promedio del periodo filtrado',N'AVG(CAST(AtrasoSeg AS decimal(18,4)))',N's',N'dbo.FactEmision',N'Responsable BI',N'Por actualizacion ETL',N'Excluir valores NULL',N'Interno - sintetico'),
('K07',N'Tiempo emitido',N'Tiempo emitido del periodo filtrado',N'SUM(Emitidos*DuracionSeg)',N's',N'dbo.FactEmision',N'Responsable BI',N'Por actualizacion ETL',N'Duracion positiva',N'Interno - sintetico'),
('K08',N'Total campanas',N'Total campanas del periodo filtrado',N'COUNT(DISTINCT CampanaKey)',N'campanas',N'dbo.FactEmision',N'Responsable BI',N'Por actualizacion ETL',N'Claves validas',N'Interno - sintetico'),
('K09',N'Total clientes',N'Total clientes del periodo filtrado',N'COUNT(DISTINCT ClienteKey)',N'clientes',N'dbo.FactEmision',N'Responsable BI',N'Por actualizacion ETL',N'Claves validas',N'Interno - sintetico');
CREATE ROLE rol_BI_Consulta;
CREATE USER usr_BI_Consulta WITHOUT LOGIN;
ALTER ROLE rol_BI_Consulta ADD MEMBER usr_BI_Consulta;
GRANT SELECT ON dbo.vw_BI_Emisiones_Protegida TO rol_BI_Consulta;
GRANT SELECT ON dbo.DiccionarioKPI TO rol_BI_Consulta;
DENY INSERT, UPDATE, DELETE, EXECUTE TO rol_BI_Consulta;
DENY SELECT ON dbo.FactEmision TO rol_BI_Consulta;
DENY SELECT ON dbo.DimFecha TO rol_BI_Consulta;
DENY SELECT ON dbo.DimCliente TO rol_BI_Consulta;
DENY SELECT ON dbo.DimCampana TO rol_BI_Consulta;
DENY SELECT ON dbo.DimAudio TO rol_BI_Consulta;
DENY SELECT ON dbo.BitacoraETL TO rol_BI_Consulta;
COMMIT;
GO
