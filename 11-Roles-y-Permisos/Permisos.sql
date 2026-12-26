-- Permisos: GRANT concede, DENY bloquea (tiene prioridad sobre GRANT) y REVOKE quita.

USE TiendaDemo;
GO

-- 1. Permisos de lectura a nivel de esquema para el rol de consulta.
GRANT SELECT ON SCHEMA::dbo TO rol_lectura_tienda;
GO

-- 2. Permisos operativos puntuales (sin dar acceso irrestricto a borrar todo).
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.Pedidos TO rol_operador_tienda;
GRANT SELECT, UPDATE ON OBJECT::dbo.Productos TO rol_operador_tienda;
GRANT EXECUTE ON OBJECT::dbo.usp_RegistrarPedido TO rol_operador_tienda;
GO

-- 3. Bloqueo explicito: impide leer historial sensible aunque exista un GRANT mas amplio.
DENY SELECT ON OBJECT::dbo.HistorialPrecios TO rol_lectura_tienda;
GO

-- 4. Revocar un permiso concreto (elimina el GRANT/DENY previo, no lo fuerza a negar).
REVOKE INSERT ON OBJECT::dbo.Pedidos FROM rol_operador_tienda;
GO

-- 5. Probar permisos efectivos de un usuario sin cambiar de sesion.
EXECUTE AS USER = N'usr_reportes_demo';
    SELECT SUSER_SNAME() AS LoginActual, USER_NAME() AS UsuarioBD;
    SELECT TOP (3) ProductoId, Nombre FROM dbo.Productos; -- Debe funcionar
REVERT;
GO