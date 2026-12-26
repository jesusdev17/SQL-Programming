-- MERGE: sincroniza una tabla destino con una fuente en una sola sentencia
-- (UPDATE si coincide, INSERT si es nuevo y accion opcional si ya no existe en la fuente).

USE TiendaDemo;
GO

-- Tabla temporal de origen (simula un lote nuevo de catalogo/precios).
DECLARE @CatalogoEntrante TABLE (
    Nombre NVARCHAR(80) NOT NULL,
    Precio DECIMAL(10,2) NOT NULL,
    Stock INT NOT NULL
);

INSERT INTO @CatalogoEntrante (Nombre, Precio, Stock)
VALUES
    (N'Teclado', 55.00, 20),  -- Existe: se actualiza
    (N'Monitor', 215.00, 10), -- Existe: se actualiza
    (N'Webcam', 90.00, 12);   -- Nuevo: se inserta
GO

-- Sincronizacion de dbo.Productos contra la fuente entrante.
-- Nota: en SQL Server, toda sentencia MERGE debe terminar obligatoriamente con punto y coma (;).
DECLARE @CatalogoEntrante TABLE (
    Nombre NVARCHAR(80) NOT NULL,
    Precio DECIMAL(10,2) NOT NULL,
    Stock INT NOT NULL
);

INSERT INTO @CatalogoEntrante (Nombre, Precio, Stock)
VALUES
    (N'Teclado', 55.00, 20),
    (N'Monitor', 215.00, 10),
    (N'Webcam', 90.00, 12);

MERGE INTO dbo.Productos AS Destino
USING @CatalogoEntrante AS Origen
    ON Destino.Nombre = Origen.Nombre

-- 1. Si coincide y cambio precio o stock, actualiza.
WHEN MATCHED AND (Destino.Precio <> Origen.Precio OR Destino.Stock <> Origen.Stock) THEN
    UPDATE SET
        Destino.Precio = Origen.Precio,
        Destino.Stock = Origen.Stock,
        Destino.Activo = 1

-- 2. Si viene en el origen pero no existe en el destino, inserta.
WHEN NOT MATCHED BY TARGET THEN
    INSERT (Nombre, Precio, Stock, Activo)
    VALUES (Origen.Nombre, Origen.Precio, Origen.Stock, 1)

-- 3. Opcional: si existe en destino pero no llego en el origen, desactiva (en vez de DELETE).
WHEN NOT MATCHED BY SOURCE AND Destino.Activo = 1 THEN
    UPDATE SET Destino.Activo = 0

-- Muestra exactamente que accion se ejecuto sobre cada fila.
OUTPUT
    $action AS Accion,
    inserted.ProductoId,
    inserted.Nombre,
    deleted.Precio AS PrecioAnterior,
    inserted.Precio AS PrecioNuevo,
    inserted.Stock,
    inserted.Activo;
GO