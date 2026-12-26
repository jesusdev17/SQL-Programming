-- RESTORE: reconstruye una BD a partir de los archivos .bak generados con BACKUP.
-- NORECOVERY deja la BD esperando mas backups (ej. diferencial).
-- RECOVERY la deja en linea y lista para usar.

USE master;
GO

-- Inspecciona que respaldos contiene el archivo antes de restaurar.
RESTORE HEADERONLY
FROM DISK = N'C:\Backups\TiendaDemo_Full.bak';
GO

-- Cierra conexiones activas para poder sobrescribir la BD en modo practica.
IF DB_ID(N'TiendaDemo') IS NOT NULL
BEGIN
    ALTER DATABASE TiendaDemo
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
END
GO

-- 1. Restaura el backup completo dejandolo en espera de restaurar el diferencial.
RESTORE DATABASE TiendaDemo
FROM DISK = N'C:\Backups\TiendaDemo_Full.bak'
WITH
    REPLACE,       -- Permite sobrescribir la BD existente.
    NORECOVERY,    -- Mantiene la BD en estado RESTORING para aplicar el diferencial.
    STATS = 10;
GO

-- 2. Aplica el diferencial y deja la BD operativa (RECOVERY).
RESTORE DATABASE TiendaDemo
FROM DISK = N'C:\Backups\TiendaDemo_Diff.bak'
WITH
    RECOVERY,      -- Finaliza la restauracion y pone la BD en linea.
    STATS = 10;
GO

-- Devuelve la BD al modo normal multiusuario.
ALTER DATABASE TiendaDemo
SET MULTI_USER;
GO