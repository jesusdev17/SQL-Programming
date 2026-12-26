-- Roles: agrupan permisos por funcion para no asignarlos usuario por usuario.
-- En SQL Server existen roles de servidor (a nivel instancia) y roles de base de datos.

USE TiendaDemo;
GO

-- 1. Crear roles de base de datos personalizados (principio de minimo privilegio).
IF DATABASE_PRINCIPAL_ID(N'rol_lectura_tienda') IS NULL
    CREATE ROLE rol_lectura_tienda;
GO

IF DATABASE_PRINCIPAL_ID(N'rol_operador_tienda') IS NULL
    CREATE ROLE rol_operador_tienda;
GO

-- 2. Crear un usuario de BD sin login (ideal para pruebas o cuentas de servicio aisladas).
IF DATABASE_PRINCIPAL_ID(N'usr_reportes_demo') IS NULL
    CREATE USER usr_reportes_demo WITHOUT LOGIN;
GO

-- 3. Asignar el usuario al rol de lectura.
ALTER ROLE rol_lectura_tienda ADD MEMBER usr_reportes_demo;
GO

-- 4. Consultar roles y miembros actuales en TiendaDemo.
SELECT
    r.name AS Rol,
    m.name AS Miembro,
    m.type_desc AS TipoMiembro
FROM sys.database_role_members AS drm
INNER JOIN sys.database_principals AS r
    ON drm.role_principal_id = r.principal_id
INNER JOIN sys.database_principals AS m
    ON drm.member_principal_id = m.principal_id
WHERE r.name IN (N'rol_lectura_tienda', N'rol_operador_tienda')
ORDER BY r.name, m.name;
GO