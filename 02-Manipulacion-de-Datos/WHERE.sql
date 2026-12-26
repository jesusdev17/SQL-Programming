-- WHERE: filtra filas segun condiciones logicas antes de devolver resultados.

USE TiendaDemo;
GO

-- Igualdad exacta sobre una columna.
SELECT ProductoId, Nombre, Precio, Stock
FROM dbo.Productos
WHERE Activo = 1;
GO

-- Comparacion numerica y combinacion con AND.
SELECT ProductoId, Nombre, Precio, Stock
FROM dbo.Productos
WHERE Precio >= 30.00 AND Stock > 5;
GO

-- Rango inclusivo (BETWEEN) y lista de valores (IN).
SELECT ProductoId, Nombre, Precio
FROM dbo.Productos
WHERE Precio BETWEEN 20.00 AND 100.00
  AND ProductoId IN (1, 2, 3);
GO