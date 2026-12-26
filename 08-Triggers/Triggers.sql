-- Triggers: bloques T-SQL que se ejecutan automaticamente ante INSERT, UPDATE o DELETE.
-- Importante: deben manejar multiples filas (nunca asumir que inserted/deleted tiene 1 sola fila).

USE TiendaDemo;
GO

-- Tabla de auditoria para guardar cambios de precio.
IF OBJECT_ID(N'dbo.HistorialPrecios', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.HistorialPrecios (
        HistorialId INT IDENTITY(1,1) CONSTRAINT PK_HistorialPrecios PRIMARY KEY,
        ProductoId INT NOT NULL,
        PrecioAnterior DECIMAL(10,2) NOT NULL,
        PrecioNuevo DECIMAL(10,2) NOT NULL,
        FechaCambio DATETIME2(0) NOT NULL CONSTRAINT DF_HistorialPrecios_Fecha DEFAULT (SYSDATETIME()),
        UsuarioBD SYSNAME NOT NULL CONSTRAINT DF_HistorialPrecios_Usuario DEFAULT (ORIGINAL_LOGIN())
    );
END
GO

-- Trigger AFTER UPDATE: registra solo las filas cuyo precio realmente cambio.
CREATE OR ALTER TRIGGER dbo.trg_Productos_AuditarPrecio
ON dbo.Productos
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Evita trabajo innecesario si el UPDATE no toco la columna Precio.
    IF NOT UPDATE(Precio)
        RETURN;

    -- Une deleted (valor anterior) con inserted (valor nuevo) para soportar updates masivos.
    INSERT INTO dbo.HistorialPrecios (ProductoId, PrecioAnterior, PrecioNuevo)
    SELECT
        i.ProductoId,
        d.Precio,
        i.Precio
    FROM inserted AS i
    INNER JOIN deleted AS d
        ON i.ProductoId = d.ProductoId
    WHERE i.Precio <> d.Precio;
END;
GO

-- Prueba: actualiza el precio y revisa la tabla de auditoria.
UPDATE dbo.Productos
SET Precio = Precio + 5.00
WHERE Nombre = N'Teclado';
GO

SELECT HistorialId, ProductoId, PrecioAnterior, PrecioNuevo, FechaCambio, UsuarioBD
FROM dbo.HistorialPrecios
ORDER BY HistorialId DESC;
GO