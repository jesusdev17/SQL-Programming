-- DML: inserta, consulta, actualiza y elimina filas dentro de las tablas.
--DML (Data Manipulation Language): 
--Trabaja con los datos almacenados dentro de las tablas (leer, insertar, cambiar o borrar filas). 
--Ejemplos: SELECT, INSERT, UPDATE, DELETE.


USE TiendaDemo;
GO

-- Inserta varias filas en una sola sentencia.
INSERT INTO dbo.Productos (Nombre, Precio, Stock)
VALUES
    (N'Teclado', 45.00, 15),
    (N'Mouse', 25.00, 30),
    (N'Monitor', 220.00, 8);
GO

-- Lee las columnas seleccionadas de todas las filas.
SELECT ProductoId, Nombre, Precio, Stock, Activo
FROM dbo.Productos;
GO

-- Modifica valores solo en las filas que cumplen el filtro WHERE.
UPDATE dbo.Productos
SET Stock = Stock + 5
WHERE Nombre = N'Teclado';
GO

-- Borra una fila especifica (sin WHERE borraria toda la tabla).
DELETE FROM dbo.Productos
WHERE Nombre = N'Mouse';
GO

-- Verifica el estado final tras INSERT, UPDATE y DELETE.
SELECT ProductoId, Nombre, Precio, Stock, Activo
FROM dbo.Productos;
GO