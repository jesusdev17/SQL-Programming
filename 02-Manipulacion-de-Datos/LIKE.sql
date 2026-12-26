-- LIKE: busca patrones de texto con comodines (% = 0 o mas caracteres, _ = 1 caracter).

USE TiendaDemo;
GO

-- Empieza con 'Te' (ej. Teclado).
SELECT ProductoId, Nombre
FROM dbo.Productos
WHERE Nombre LIKE N'Te%';
GO

-- Contiene 'on' en cualquier posicion (ej. Monitor).
SELECT ProductoId, Nombre
FROM dbo.Productos
WHERE Nombre LIKE N'%on%';
GO

-- Exactamente 5 letras (ej. Mouse).
SELECT ProductoId, Nombre
FROM dbo.Productos
WHERE Nombre LIKE N'_____';
GO