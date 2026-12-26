-- Procedimientos almacenados: bloques T-SQL guardados en el servidor, reutilizables y con parametros.

USE TiendaDemo;
GO

-- Crea o reemplaza el SP para consultar productos activos por precio minimo.
CREATE OR ALTER PROCEDURE dbo.usp_ProductosPorPrecioMinimo
    @PrecioMinimo DECIMAL(10,2) = 0.00
AS
BEGIN
    -- Evita mensajes "(N filas afectadas)" que ensucian salidas en clientes o scripts.
    SET NOCOUNT ON;

    SELECT ProductoId, Nombre, Precio, Stock
    FROM dbo.Productos
    WHERE Activo = 1
      AND Precio >= @PrecioMinimo
    ORDER BY Precio ASC;
END;
GO

-- Ejecucion usando el valor por defecto del parametro.
EXEC dbo.usp_ProductosPorPrecioMinimo;
GO

-- Ejecucion pasando un parametro explicito.
EXEC dbo.usp_ProductosPorPrecioMinimo @PrecioMinimo = 50.00;
GO