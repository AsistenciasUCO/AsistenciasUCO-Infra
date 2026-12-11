-- TD-070 (DEUDA-002 B): limpieza del fixture CULM1-E2E de alertas de inasistencia. Se ejecuta como sa en el laboratorio desde
-- scripts/tests/test_all_hus.ps1 (caso CLEANUP-E2E-Alertas). Solo toca los grupos cuyo nombre coincide con __PATRON__ ('CULM1-E2E-Alertas%' o 'CULM1-E2E-Grupo%')
-- (creados por la propia suite por la API) y lo que cuelga de ellos por clave foranea; no modifica ningun dato sin ese prefijo.
-- Borra en orden de dependencia dentro de una transaccion. Con @simular = 1 revierte al final (prueba de la limpieza).
SET XACT_ABORT ON;
DECLARE @simular BIT = __SIMULAR__;
BEGIN TRANSACTION;
DECLARE @g TABLE (id UNIQUEIDENTIFIER PRIMARY KEY);
INSERT INTO @g SELECT id FROM dbo.Grupo WHERE nombre LIKE N'__PATRON__';
DECLARE @eg TABLE (id UNIQUEIDENTIFIER PRIMARY KEY);
INSERT INTO @eg SELECT id FROM dbo.EstudianteGrupo WHERE grupo IN (SELECT id FROM @g);
DECLARE @s TABLE (id UNIQUEIDENTIFIER PRIMARY KEY);
INSERT INTO @s SELECT id FROM dbo.Sesion WHERE grupo IN (SELECT id FROM @g);
DECLARE @t TABLE (id UNIQUEIDENTIFIER PRIMARY KEY);
INSERT INTO @t SELECT id FROM dbo.TomaAsistencia WHERE sesion IN (SELECT id FROM @s);
DECLARE @a TABLE (id UNIQUEIDENTIFIER PRIMARY KEY);
INSERT INTO @a SELECT id FROM dbo.Asistencia WHERE sesion IN (SELECT id FROM @s) OR estudianteGrupo IN (SELECT id FROM @eg);
DECLARE @sr TABLE (id UNIQUEIDENTIFIER PRIMARY KEY);
INSERT INTO @sr SELECT id FROM dbo.SolicitudRevisionAsistencia WHERE asistencia IN (SELECT id FROM @a) OR toma IN (SELECT id FROM @t);
DECLARE @rv TABLE (id UNIQUEIDENTIFIER PRIMARY KEY);
INSERT INTO @rv SELECT id FROM dbo.RevisionCancelacion WHERE estudianteGrupo IN (SELECT id FROM @eg);

DELETE FROM dbo.ArchivoSoporte WHERE solicitudRevisionAsistencia IN (SELECT id FROM @sr);
DELETE FROM dbo.SolicitudRevisionAsistencia WHERE id IN (SELECT id FROM @sr);
DELETE FROM dbo.TokenAsistenciaToma WHERE toma IN (SELECT id FROM @t);
DELETE FROM dbo.DetalleAsistencia WHERE asistencia IN (SELECT id FROM @a) OR toma IN (SELECT id FROM @t);
DELETE FROM dbo.Asistencia WHERE id IN (SELECT id FROM @a);
DELETE FROM dbo.TomaAsistencia WHERE id IN (SELECT id FROM @t);
DELETE FROM dbo.RevisionCancelacionHistorial WHERE revision IN (SELECT id FROM @rv);
DELETE FROM dbo.RevisionCancelacion WHERE id IN (SELECT id FROM @rv);
DELETE FROM dbo.AlertaInasistencia WHERE estudianteGrupo IN (SELECT id FROM @eg);
DELETE FROM dbo.AvisoFaltaSesion WHERE sesion IN (SELECT id FROM @s);
DELETE FROM dbo.AvisoSesionSinToma WHERE sesion IN (SELECT id FROM @s);
DELETE FROM dbo.SesionCancelacion WHERE sesion IN (SELECT id FROM @s);
DELETE FROM dbo.SesionHorarioLocal WHERE sesion IN (SELECT id FROM @s);
DELETE FROM dbo.SesionProcedenciaClasificacion WHERE sesion IN (SELECT id FROM @s);
DELETE FROM dbo.SesionSolicitud WHERE sesion IN (SELECT id FROM @s);
DELETE FROM dbo.Sesion WHERE id IN (SELECT id FROM @s);
DELETE FROM dbo.EvaluacionAlertaGrupo WHERE grupo IN (SELECT id FROM @g);
DELETE FROM dbo.TokenMatriculaGrupo WHERE grupo IN (SELECT id FROM @g);
DELETE FROM dbo.Horario WHERE grupo IN (SELECT id FROM @g);
DELETE FROM dbo.EstudianteGrupo WHERE id IN (SELECT id FROM @eg);
DELETE FROM dbo.Grupo WHERE id IN (SELECT id FROM @g);

SELECT CONCAT(N'grupos=', (SELECT COUNT(*) FROM @g), N' sesiones=', (SELECT COUNT(*) FROM @s), N' revisiones=', (SELECT COUNT(*) FROM @rv),
              N' restantes=', (SELECT COUNT(*) FROM dbo.Grupo WHERE nombre LIKE N'__PATRON__'));
IF @simular = 1 ROLLBACK TRANSACTION ELSE COMMIT TRANSACTION;
