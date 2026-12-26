-- UDF (User-Defined Functions): funciones guardadas que devuelven un escalar o una tabla.

USE TiendaDemo;
GO

-- Funcion escalar: calcula el total con IGV/impuesto (no usar en filtros pesados si afecta el plan).
CREATE OR ALTER FUNCTION dbo.fn_CalcularTotalConImpuesto
(
    @Subtotal DECIMAL(12,2),
    @Tasa DECIMAL(5,4) = 0.18
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN CAST(COALESCE(@Subtotal, 0) * (1 + @Tasa) AS DECIMAL(12,2));
END;
GO

-- Funcion de tabla en linea (iTVF): preferida frente a multi-sentencia para joins y filtros.
CREATE OR ALTER FUNCTION dbo.fn_ResumenPedidosPorProducto
(
    @SoloActivos BIT = 1
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        pr.ProductoId,
        pr.Nombre AS Producto,
        COUNT(p.PedidoId) AS Pedidos,
        CAST(COALESCE(SUM(p.Cantidad * pr.Precio), 0) AS DECIMAL(12,2)) AS Subtotal
    FROM dbo.Productos AS pr
    LEFT JOIN dbo.Pedidos AS p
        ON pr.ProductoId = p.ProductoId
    WHERE @SoloActivos = 0 OR pr.Activo = 1
    GROUP BY pr.ProductoId, pr.Nombre
);
GO

-- Uso de funcion escalar.
SELECT dbo.fn_CalcularTotalConImpuesto(100.00, DEFAULT) AS TotalConImpuesto;
GO

-- Uso de funcion de tabla + escalar en una consulta.
SELECT
    r.ProductoId,
    r.Producto,
    r.Pedidos,
    r.Subtotal,
    dbo.fn_CalcularTotalConImpuesto(r.Subtotal, 0.18) AS TotalEstimado
FROM dbo.fn_ResumenPedidosPorProducto(1) AS r
ORDER BY r.Subtotal DESC;
GO