-- Solo lectura. Nuevo verificador; pendiente de ejecución.
USE RadioCelendinAutoRadio_EF_DW;
GO
SELECT COUNT(*) AS Filas, SUM(Programados) AS Programados, SUM(Emitidos) AS Emitidos, SUM(Programados)-SUM(Emitidos) AS Omitidos FROM dbo.FactEmision;
-- Referencia del laboratorio: 960, 960, 768, 192.
SELECT * FROM dbo.vw_KPI_General;
SELECT COUNT(*) AS FilasProtegidas FROM dbo.vw_BI_Emisiones_Protegida;
SELECT COUNT(*) AS Indicadores FROM dbo.DiccionarioKPI;
SELECT name,type_desc FROM sys.objects WHERE is_ms_shipped=0 AND type IN ('U','P','V') ORDER BY type,name;
SELECT * FROM dbo.BitacoraETL ORDER BY LogID DESC;
GO
