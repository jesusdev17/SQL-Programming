-- Indices agrupados (CLUSTERED): ordenan fisicamente las filas de la tabla segun la clave.
-- Solo puede existir UNO por tabla (suele coincidir con la PRIMARY KEY).

USE TiendaDemo;
GO

-- Tabla de ejemplo sin clave primaria inicial para practicar el indice agrupado.
IF OBJECT_ID(N'dbo.AuditoriaDemo', N'U') IS NOT NULL
    DROP TABLE dbo.AuditoriaDemo;
GO

CREATE TABLE dbo.AuditoriaDemo (
    AuditoriaId INT NOT NULL,
    FechaEvento DATETIME2(0) NOT NULL,
    Detalle NVARCHAR(120) NOT NULL
);
GO

-- Crea el indice agrupado (ordena el almacenamiento por AuditoriaId).
CREATE CLUSTERED INDEX IX_AuditoriaDemo_AuditoriaId
ON dbo.AuditoriaDemo (AuditoriaId);
GO

-- Inspecciona tipo, columnas y estado de fragmentacion del indice.
SELECT
    i.name AS NombreIndice,
    i.type_desc AS TipoIndice,
    ips.avg_fragmentation_in_percent AS FragmentacionPct,
    ips.page_count AS Paginas
FROM sys.indexes AS i
CROSS APPLY sys.dm_db_index_physical_stats(
    DB_ID(), OBJECT_ID(N'dbo.AuditoriaDemo'), i.index_id, NULL, 'LIMITED'
) AS ips
WHERE i.object_id = OBJECT_ID(N'dbo.AuditoriaDemo');
GO