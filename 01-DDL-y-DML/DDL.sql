-- DDL: crea/modifica la estructura de la BD y sus tablas (no los datos).
--DDL (Data Definition Language): 
--Define y modifica la estructura de la base de datos (bases, tablas, columnas, claves, restricciones).
--Ejemplos: CREATE, ALTER, DROP, TRUNCATE


-- Crea la BD solo si aun no existe para evitar errores al reejecutar.
IF DB_ID(N'TiendaDemo') IS NULL
BEGIN
    CREATE DATABASE TiendaDemo;
END
GO

-- Cambia el contexto de ejecucion a la base recien creada/existente.
USE TiendaDemo;
GO

-- Elimina la tabla si ya existe para empezar limpio en modo practica.
IF OBJECT_ID(N'dbo.Productos', N'U') IS NOT NULL
    DROP TABLE dbo.Productos;
GO

-- Crea la tabla con PK (identidad), CHECK (regla de valor) y DEFAULT.
CREATE TABLE dbo.Productos (
    ProductoId INT IDENTITY(1,1) CONSTRAINT PK_Productos PRIMARY KEY,
    Nombre NVARCHAR(80) NOT NULL,
    Precio DECIMAL(10,2) NOT NULL CONSTRAINT CK_Productos_Precio CHECK (Precio >= 0),
    Stock INT NOT NULL CONSTRAINT DF_Productos_Stock DEFAULT (0)
);
GO

-- Agrega una columna nueva sin recrear la tabla.
ALTER TABLE dbo.Productos
ADD Activo BIT NOT NULL CONSTRAINT DF_Productos_Activo DEFAULT (1);
GO

-- Muestra columnas, tipos, indices y restricciones de la tabla.
EXEC sp_help 'dbo.Productos';
GO