-- Ejecutar exclusivamente mediante sqlcmd -b desde raiz.
-- Requiere DW inicial y copia previa de los WAV.
USE RadioCelendinAutoRadio_EF_LAB;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF (SELECT COUNT(*) FROM dbo.SpotProgramado) <> 960
    THROW 52010,'La agenda ya fue modificada; no se prepara de nuevo',1;
IF (SELECT COUNT(*) FROM RadioCelendinAutoRadio_EF_DW.dbo.FactEmision) <> 960
    THROW 52011,'Primero instalar y verificar DW original',1;
IF (SELECT COUNT(*) FROM dbo.Campana WHERE codigo IN ('C01','C02')
    AND CAST(DATEADD(MINUTE,3,SYSDATETIME()) AS date) BETWEEN fecha_inicio AND fecha_fin) <> 2
    THROW 52012,'Las campanas sinteticas no estan vigentes para el reloj actual',1;
GO
:r SQL\05_extension_aplicacion.sql
GO
:r SQL\06_preparar_demo_audio_local.sql
GO
COMMIT;
GO
