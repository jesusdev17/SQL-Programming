-- Reindexacion: corrige fragmentacion interna y espacios libres en indices
-- (REORGANIZE es liviano y en linea; REBUILD reconstruye el indice desde cero).

USE TiendaDemo;
GO

-- 1. Diagnostico: revisa fragmentacion y tamano de indices de usuario.
SELECT
    OBJECT_SCHEMA_NAME(ips.object_id) AS Esquema,
    OBJECT_NAME(ips.object_id) AS Tabla,
    i.name AS Indice,
    i.type_desc AS TipoIndice,
    CAST(ips.avg_fragmentation_in_percent AS DECIMAL(5,2)) AS FragmentacionPct,
    ips.page_count AS Paginas
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') AS ips
INNER JOIN sys.indexes AS i
    ON ips.object_id = i.object_id
   AND ips.index_id = i.index_id
WHERE ips.database_id = DB_ID()
  AND OBJECT_SCHEMA_NAME(ips.object_id) = N'dbo'
  AND i.name IS NOT NULL
  AND ips.page_count >= 100 -- Evita reindexar tablas diminutas sin ganancia real.
ORDER BY ips.avg_fragmentation_in_percent DESC;
GO

-- 2. Reorganizar un indice (fragmentacion moderada, p. ej. 5% a 30%, en linea).
ALTER INDEX IX_Productos_Nombre_InclPrecioStock
ON dbo.Productos
REORGANIZE;
GO

-- 3. Reconstruir un indice (fragmentacion alta, p. ej. > 30%).
ALTER INDEX IX_Productos_Nombre_InclPrecioStock
ON dbo.Productos
REBUILD WITH (
    ONLINE = OFF,       -- Usar ON si tu edicion/indice lo soporta para no bloquear lecturas.
    FILLFACTOR = 90,    -- Reserva 10% de espacio libre para reducir futuras divisiones de pagina.
    SORT_IN_TEMPDB = ON
);
GO

-- 4. Reconstruir TODOS los indices de una tabla.
ALTER INDEX ALL
ON dbo.Productos
REBUILD;
GO

-- 5. Actualizar estadisticas tras cambios grandes de datos (ayuda al optimizador).
UPDATE STATISTICS dbo.Productos WITH FULLSCAN;
GO