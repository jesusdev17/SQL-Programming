-- INNER JOIN: combina filas de dos tablas solo cuando existe coincidencia en la clave.

USE TiendaDemo;
GO

-- Tabla auxiliar para practicar relaciones sin depender de ejecuciones previas.
IF OBJECT_ID(N'dbo.Pedidos', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Pedidos (
        PedidoId INT IDENTITY(1,1) CONSTRAINT PK_Pedidos PRIMARY KEY,
        ProductoId INT NOT NULL CONSTRAINT FK_Pedidos_Productos
            REFERENCES dbo.Productos(ProductoId),
        Cantidad INT NOT NULL CONSTRAINT CK_Pedidos_Cantidad CHECK (Cantidad > 0)
    );
END
GO

-- Inserta un pedido de prueba si aun no hay filas.
IF NOT EXISTS (SELECT 1 FROM dbo.Pedidos)
BEGIN
    INSERT INTO dbo.Pedidos (ProductoId, Cantidad)
    VALUES (1, 2);
END
GO

-- Devuelve solo productos que tienen al menos un pedido relacionado.
SELECT
    p.PedidoId,
    pr.Nombre AS Producto,
    p.Cantidad,
    pr.Precio,
    (p.Cantidad * pr.Precio) AS Subtotal
FROM dbo.Pedidos AS p
INNER JOIN dbo.Productos AS pr
    ON p.ProductoId = pr.ProductoId;
GO