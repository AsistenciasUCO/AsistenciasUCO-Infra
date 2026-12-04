-- ==============================================================================
-- 🏛️ ASISTENCIAS UCO - SCRIPT DE HARDENING DE MÍNIMO PRIVILEGIO (SQL SERVER)
-- ==============================================================================
-- Propósito: Implementar el principio de mínimo privilegio (Least Privilege)
--            creando el usuario de aplicación 'app_asistencias_user'.
--
-- Reglas de Seguridad Institucionales UCO:
--  1. La aplicación Spring Boot NUNCA debe conectarse como 'sa' en producción.
--  2. La aplicación solo ejecuta los Procedimientos Almacenados públicos que lista rol_asistencias_runtime.
--  3. La aplicación solo lee datos a través de las vistas de consulta uv_* (SELECT).
--  4. Sin permisos de manipulación directa de tablas (INSERT/UPDATE/DELETE) ni DDL.
-- ==============================================================================

USE [master];
GO

SET XACT_ABORT ON;
GO

-- 1. Crear Base de Datos si no existe con la intercalación institucional
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'gestionasistenciadb')
BEGIN
    CREATE DATABASE [gestionasistenciadb]
    COLLATE Modern_Spanish_CI_AS;
    PRINT 'Base de datos [gestionasistenciadb] creada con collation Modern_Spanish_CI_AS.';
END
GO

-- 2. Crear (o sincronizar) el Login a nivel de Servidor
-- La contraseña NO está en este archivo: llega como variable de sqlcmd $(APP_DB_PASSWORD_TSQL), que deploy-schema.ps1
-- toma de APP_DB_PASSWORD (.env de Infra, generado por init-env) con las comillas simples ya duplicadas, y pasa por el
-- entorno del proceso (no por la línea de comandos). __SIN_CLAVE__ = no hay APP_DB_PASSWORD: no se crea ni se toca el
-- login y solo se aplican el rol y los permisos. Si el login ya existe se le asigna la contraseña actual, para que coincida con el .env.
IF N'$(APP_DB_PASSWORD_TSQL)' = N'__SIN_CLAVE__'
BEGIN
    PRINT 'APP_DB_PASSWORD no definida: se omite el login [app_asistencias_user] (solo rol y permisos).';
END
ELSE IF NOT EXISTS (SELECT name FROM sys.server_principals WHERE name = N'app_asistencias_user')
BEGIN
    CREATE LOGIN [app_asistencias_user]
    WITH PASSWORD = N'$(APP_DB_PASSWORD_TSQL)',
         DEFAULT_DATABASE = [gestionasistenciadb],
         CHECK_EXPIRATION = OFF,
         CHECK_POLICY = ON;
    PRINT 'Login a nivel de servidor [app_asistencias_user] creado exitosamente.';
END
ELSE
BEGIN
    ALTER LOGIN [app_asistencias_user] WITH PASSWORD = N'$(APP_DB_PASSWORD_TSQL)';
    PRINT 'Login a nivel de servidor [app_asistencias_user] ya existe: contraseña sincronizada con APP_DB_PASSWORD.';
END
GO

-- 3. Configurar permisos dentro de la base de datos institucional
USE [gestionasistenciadb];
GO

-- Crear Usuario de Base de Datos mapeado al Login (si el login existe)
IF EXISTS (SELECT name FROM sys.server_principals WHERE name = N'app_asistencias_user')
   AND NOT EXISTS (SELECT name FROM sys.database_principals WHERE name = N'app_asistencias_user')
BEGIN
    CREATE USER [app_asistencias_user] FOR LOGIN [app_asistencias_user];
    PRINT 'Usuario de base de datos [app_asistencias_user] creado.';
END
GO

-- 4. TD-099 (2026-12-04): el usuario de aplicacion queda SOLO en rol_asistencias_runtime, el rol curado del repositorio de
-- BD (schema/security/rol_asistencias_runtime*.sql: EXEC de los SP publicos y SELECT de las vistas uv_*, con DENY de los
-- nucleos internos). El rol amplio anterior db_app_executor (GRANT EXECUTE y GRANT SELECT sobre toda la base) se retira.
-- El mismo mapeo lo repite schema/security/zzz_usuario_aplicacion_runtime.sql en cada despliegue del esquema.
IF DATABASE_PRINCIPAL_ID(N'rol_asistencias_runtime') IS NULL
BEGIN
    PRINT 'AVISO: rol_asistencias_runtime no existe todavia (despliegue primero el esquema del repositorio de BD).';
END
ELSE IF DATABASE_PRINCIPAL_ID(N'app_asistencias_user') IS NOT NULL
   AND IS_ROLEMEMBER(N'rol_asistencias_runtime', N'app_asistencias_user') = 0
BEGIN
    ALTER ROLE [rol_asistencias_runtime] ADD MEMBER [app_asistencias_user];
    PRINT 'Usuario [app_asistencias_user] agregado a rol_asistencias_runtime.';
END
GO

IF DATABASE_PRINCIPAL_ID(N'db_app_executor') IS NOT NULL
BEGIN
    IF DATABASE_PRINCIPAL_ID(N'app_asistencias_user') IS NOT NULL AND IS_ROLEMEMBER(N'db_app_executor', N'app_asistencias_user') = 1
        ALTER ROLE [db_app_executor] DROP MEMBER [app_asistencias_user];
    IF NOT EXISTS (SELECT 1 FROM sys.database_role_members m
                   WHERE m.role_principal_id = DATABASE_PRINCIPAL_ID(N'db_app_executor'))
    BEGIN
        DROP ROLE [db_app_executor];
        PRINT 'Rol amplio [db_app_executor] retirado (TD-099).';
    END
END
GO

PRINT '==============================================================================';
PRINT 'Hardening de mínimo privilegio completado: [app_asistencias_user] configurado.';
PRINT 'Permisos: los de rol_asistencias_runtime (EXEC de SP publicos y SELECT de vistas uv_*); sin DML directo ni DDL.';
PRINT '==============================================================================';
GO
