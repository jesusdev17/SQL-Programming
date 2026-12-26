-- Consultas avanzadas: agrupaciones, CTEs, subconsultas y funciones de ventana.

USE TiendaDemo;
GO

-- GROUP BY + HAVING: resume pedidos por producto y filtra grupos con facturacion minima.
SELECT
    pr.ProductoId,
    pr.Nombre AS Producto,
    COUNT(p.PedidoId) AS TotalPedidos,
    SUM(p.Cantidad) AS UnidadesVendidas,
    CAST(SUM(p.Cantidad * pr.Precio) AS DECIMAL(12,2)) AS IngresoTotal
FROM dbo.Productos AS pr
LEFT JOIN dbo.Pedidos AS p
    ON pr.ProductoId = p.ProductoId
GROUP BY pr.ProductoId, pr.Nombre
HAVING COALESCE(SUM(p.Cantidad * pr.Precio), 0) >= 0;
GO

-- CTE + funcion de ventana: ranking de productos por precio sin colapsar filas.
WITH RankingPrecios AS (
    SELECT
        ProductoId,
        Nombre,
        Precio,
        Stock,
        DENSE_RANK() OVER (ORDER BY Precio DESC) AS RankingPrecio,
        CAST(AVG(Precio) OVER () AS DECIMAL(10,2)) AS PrecioPromedioGlobal
    FROM dbo.Productos
    WHERE Activo = 1
)
SELECT
    ProductoId,
    Nombre,
    Precio,
    PrecioPromedioGlobal,
    RankingPrecio
FROM RankingPrecios
ORDER BY RankingPrecio, Nombre;
GO

-- Subconsulta correlacionada: productos que superan el precio promedio del catalogo.
SELECT
    pr.ProductoId,
    pr.Nombre,
    pr.Precio
FROM dbo.Productos AS pr
WHERE pr.Precio > (
    SELECT AVG(Precio)
    FROM dbo.Productos
    WHERE Activo = 1
);
GO