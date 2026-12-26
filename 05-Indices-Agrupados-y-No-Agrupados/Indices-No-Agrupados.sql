-- Indices no agrupados (NONCLUSTERED): estructuras aparte que apuntan a la clave agrupada
-- (o al RID si es heap). Aceleran busquedas y joins, pero añaden costo en INSERT/UPDATE/DELETE.

USE TiendaDemo;
GO

-- Elimina el indice si ya existe antes de recrearlo.
IF EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_Productos_Nombre_InclPrecioStock'
      AND object_id = OBJECT_ID(N'dbo.Productos')
)
BEGIN
    DROP INDEX IX_Productos_Nombre_InclPrecioStock ON dbo.Productos;
END
GO

-- Indice cubriente (covering index): filtra por Nombre y evita Key Lookup con INCLUDE.
CREATE NONCLUSTERED INDEX IX_Productos_Nombre_InclPrecioStock
ON dbo.Productos (Nombre)
INCLUDE (Precio, Stock)
WHERE Activo = 1; -- Indice filtrado: mas pequeno si solo consultas activos.
GO

-- Consulta alineada con el indice filtrado y cubriente.
SELECT Nombre, Precio, Stock
FROM dbo.Productos
WHERE Activo = 1
  AND Nombre LIKE N'Te%';
GO