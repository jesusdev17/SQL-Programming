-- Vistas: consultas guardadas como tabla virtual para simplificar lecturas y reutilizar JOINs.

USE TiendaDemo;
GO

-- Crea o reemplaza una vista con el detalle de pedidos y subtotales.
CREATE OR ALTER VIEW dbo.vw_DetallePedidos
AS
SELECT
    p.PedidoId,
    pr.ProductoId,
    pr.Nombre AS Producto,
    p.Cantidad,
    pr.Precio,
    CAST(p.Cantidad * pr.Precio AS DECIMAL(12,2)) AS Subtotal
FROM dbo.Pedidos AS p
INNER JOIN dbo.Productos AS pr
    ON p.ProductoId = pr.ProductoId;
GO

-- Se consulta como si fuera una tabla, pero sin ORDER BY fijo en la definicion.
SELECT PedidoId, Producto, Cantidad, Precio, Subtotal
FROM dbo.vw_DetallePedidos
ORDER BY Subtotal DESC;
GO