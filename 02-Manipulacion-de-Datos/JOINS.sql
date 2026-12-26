-- JOINS: combina filas de tablas segun coincidencias, ausencia de ellas o producto cartesiano.

USE TiendaDemo;
GO

-- LEFT JOIN: devuelve todos los productos, tengan o no pedidos (NULL si no hay match).
SELECT
    pr.ProductoId,
    pr.Nombre AS Producto,
    p.PedidoId,
    p.Cantidad
FROM dbo.Productos AS pr
LEFT JOIN dbo.Pedidos AS p
    ON pr.ProductoId = p.ProductoId;
GO

-- LEFT ANTI JOIN (patron comun): productos que NUNCA se han pedido.
SELECT
    pr.ProductoId,
    pr.Nombre AS Producto
FROM dbo.Productos AS pr
LEFT JOIN dbo.Pedidos AS p
    ON pr.ProductoId = p.ProductoId
WHERE p.PedidoId IS NULL;
GO

-- RIGHT JOIN: devuelve todos los pedidos, aunque falte coincidencia en Productos.
SELECT
    p.PedidoId,
    p.Cantidad,
    pr.ProductoId,
    pr.Nombre AS Producto
FROM dbo.Productos AS pr
RIGHT JOIN dbo.Pedidos AS p
    ON pr.ProductoId = p.ProductoId;
GO

-- FULL OUTER JOIN: une coincidencias y no-coincidencias de ambos lados.
SELECT
    COALESCE(pr.ProductoId, p.ProductoId) AS ProductoId,
    pr.Nombre AS Producto,
    p.PedidoId,
    p.Cantidad
FROM dbo.Productos AS pr
FULL OUTER JOIN dbo.Pedidos AS p
    ON pr.ProductoId = p.ProductoId;
GO

-- CROSS JOIN: producto cartesiano (cada fila de A con cada fila de B; no lleva ON).
DECLARE @Canales TABLE (Canal NVARCHAR(20) NOT NULL);
INSERT INTO @Canales (Canal) VALUES (N'Web'), (N'Tienda');

SELECT
    pr.Nombre AS Producto,
    c.Canal
FROM dbo.Productos AS pr
CROSS JOIN @Canales AS c
ORDER BY pr.Nombre, c.Canal;
GO

-- SELF JOIN: une una tabla consigo misma (ej. pares de productos con distinto ID).
SELECT
    a.Nombre AS ProductoA,
    b.Nombre AS ProductoB,
    a.Precio AS PrecioA,
    b.Precio AS PrecioB
FROM dbo.Productos AS a
INNER JOIN dbo.Productos AS b
    ON a.ProductoId < b.ProductoId;
GO