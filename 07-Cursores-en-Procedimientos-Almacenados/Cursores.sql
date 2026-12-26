-- Cursores: recorren un conjunto de resultados fila por fila dentro de T-SQL.
-- Usarlos solo cuando una operacion no se puede resolver facilmente basada en conjuntos (UPDATE/JOIN).

USE TiendaDemo;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RevisarStockConCursor
    @StockCritico INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ProductoId INT;
    DECLARE @Nombre NVARCHAR(80);
    DECLARE @Stock INT;

    -- LOCAL + FAST_FORWARD: mas ligero y de solo avance/solo lectura.
    DECLARE cur_Productos CURSOR LOCAL FAST_FORWARD FOR
        SELECT ProductoId, Nombre, Stock
        FROM dbo.Productos
        WHERE Activo = 1
        ORDER BY Stock ASC;

    OPEN cur_Productos;

    -- Primera lectura antes del bucle.
    FETCH NEXT FROM cur_Productos INTO @ProductoId, @Nombre, @Stock;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @Stock <= @StockCritico
        BEGIN
            PRINT CONCAT('ALERTA STOCK BAJO -> ID ', @ProductoId, ' | ', @Nombre, ' (Stock: ', @Stock, ')');
        END
        ELSE
        BEGIN
            PRINT CONCAT('OK -> ID ', @ProductoId, ' | ', @Nombre, ' (Stock: ', @Stock, ')');
        END;

        -- Siguiente fila.
        FETCH NEXT FROM cur_Productos INTO @ProductoId, @Nombre, @Stock;
    END;

    -- Siempre cerrar y liberar memoria del cursor.
    CLOSE cur_Productos;
    DEALLOCATE cur_Productos;
END;
GO

-- Prueba de ejecucion.
EXEC dbo.usp_RevisarStockConCursor @StockCritico = 10;
GO