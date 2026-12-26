-- Procedimientos almacenados avanzados: transacciones, TRY...CATCH,
-- parametros OUTPUT, validaciones y control de errores con THROW.

USE TiendaDemo;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RegistrarPedido
    @ProductoId INT,
    @Cantidad INT,
    @PedidoId INT OUTPUT,
    @StockRestante INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    -- Si ocurre un error grave, revierte automaticamente la transaccion.
    SET XACT_ABORT ON;

    -- Validacion de entrada antes de abrir la transaccion.
    IF @Cantidad IS NULL OR @Cantidad <= 0
    BEGIN
        THROW 50001, 'La cantidad debe ser mayor a cero.', 1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Bloquea la fila con UPDLOCK/ROWLOCK para evitar ventas simultaneas del mismo stock.
        SELECT @StockRestante = Stock
        FROM dbo.Productos WITH (UPDLOCK, ROWLOCK)
        WHERE ProductoId = @ProductoId
          AND Activo = 1;

        IF @StockRestante IS NULL
        BEGIN
            THROW 50002, 'El producto no existe o esta inactivo.', 1;
        END;

        IF @StockRestante < @Cantidad
        BEGIN
            THROW 50003, 'Stock insuficiente para registrar el pedido.', 1;
        END;

        -- Descuenta el inventario.
        UPDATE dbo.Productos
        SET Stock = Stock - @Cantidad
        WHERE ProductoId = @ProductoId;

        -- Registra el pedido y captura el ID generado.
        INSERT INTO dbo.Pedidos (ProductoId, Cantidad)
        VALUES (@ProductoId, @Cantidad);

        SET @PedidoId = CAST(SCOPE_IDENTITY() AS INT);
        SET @StockRestante = @StockRestante - @Cantidad;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        -- Solo revierte si hay una transaccion activa.
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        -- Relanza el error original al cliente (preserva numero y mensaje).
        THROW;
    END CATCH;
END;
GO

-- Prueba de ejecucion capturando los parametros OUTPUT.
DECLARE @NuevoPedidoId INT;
DECLARE @StockActual INT;

EXEC dbo.usp_RegistrarPedido
    @ProductoId = 1,
    @Cantidad = 2,
    @PedidoId = @NuevoPedidoId OUTPUT,
    @StockRestante = @StockActual OUTPUT;

SELECT
    @NuevoPedidoId AS PedidoIdGenerado,
    @StockActual AS StockRestante;
GO