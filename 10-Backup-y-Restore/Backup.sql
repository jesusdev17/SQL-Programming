-- BACKUP: genera copias de seguridad de la BD para recuperar datos ante fallos o errores.
-- Asegurate de que la carpeta de destino exista y el servicio de SQL Server tenga permisos.

USE master;
GO

-- 1. Backup COMPLETO (base obligatoria para restauraciones posteriores).
BACKUP DATABASE TiendaDemo
TO DISK = N'C:\Backups\TiendaDemo_Full.bak'
WITH
    FORMAT,        -- Sobrescribe el archivo si ya existia en esa ruta.
    INIT,          -- Inicia un conjunto de respaldo limpio.
    COMPRESSION,   -- Reduce el tamano del archivo (no disponible en Express antiguo).
    CHECKSUM,      -- Calcula sumas de comprobacion para detectar corrupcion.
    STATS = 10;    -- Muestra progreso cada 10%.
GO

-- 2. Backup DIFERENCIAL (solo guarda cambios desde el ultimo backup completo).
BACKUP DATABASE TiendaDemo
TO DISK = N'C:\Backups\TiendaDemo_Diff.bak'
WITH
    DIFFERENTIAL,
    INIT,
    CHECKSUM,
    STATS = 10;
GO

-- 3. Verifica que el archivo de respaldo sea legible antes de depender de el.
RESTORE VERIFYONLY
FROM DISK = N'C:\Backups\TiendaDemo_Full.bak'
WITH CHECKSUM;
GO