# Fase 2 — Bitácora de correos esperados (hora local Colombia, UTC-5)

Todas las notificaciones se redirigen en modo prueba a la bandeja Gmail única con asunto `[PRUEBA para <destinatario>] ...`. La hora es la del momento de la acción en la UI (+/- 3 s). "Pendiente orquestador" = el flujo continúa con el enlace del correo (no se pudo seguir por UI).

Pendientes orquestador (enlaces): activación de e2e.decano.alta@uco.edu.co, e2e.coord.alta@uco.edu.co, e2e.docente.alta@uco.edu.co, e2e.est.alta@uco.edu.co, e2e.manual1@uco.edu.co; verificación de e2e.matricula1@uco.edu.co (alta pública por QR; no puede iniciar sesión hasta verificar).
Acciones SIN correo esperado claro (verificar si llega alguno): matrículas por PIN (carlos.zapata, tomas.arango), reprogramación de sesión del 2026-12-09 (F-10), receso 2026-12-10 (F-09: el diálogo del sistema dice que avisa por correo a estudiantes y docentes).

| Flujo | Acción | Hora (ISO local) | Destinatario original esperado | Tipo/asunto esperado |
| :-- | :-- | :-- | :-- | :-- |
| F-01 | Docente maria.rostagno crea solicitud sesión extraordinaria hoy 22:50-23:55 (Programación I G1) | 2026-11-30T22:30:39 | Coordinador natalia/uco-coordinador | Solicitud de sesión extraordinaria pendiente |
| F-01 | Docente crea 2ª solicitud (mañana 12-01 12:00-13:00) | 2026-11-30T22:30:43 | Coordinador uco-coordinador | Solicitud de sesión extraordinaria pendiente |
| F-01 | Coordinador aprueba sesión extraordinaria hoy 22:50-23:55 | 2026-11-30T22:31:50 | Docente maria.rostagno; estudiantes del grupo Programación I G1 | Decisión aprobada / nueva sesión programada |
| F-01 | Coordinador rechaza sesión extraordinaria mañana con motivo | 2026-11-30T22:33:15 | Docente maria.rostagno | Decisión rechazada (SESION_SOLICITUD_RECHAZADA); estudiantes NO reciben aviso |
| F-01 | Coordinador rechaza solicitud sembrada vencida Cálculo Diferencial G3 | 2026-11-30T22:33:37 | Docente gloria.marin | Decisión rechazada |
| F-09 | Admin agrega receso 2026-12-10 al período 2026-2 | 2026-11-30T22:35:19 | Estudiantes/docentes con sesiones ese día (si existe plantilla) | Aviso de receso/cancelación de sesión (puede no existir) |
| F-05 | Alta pública por QR de e2e.matricula1@uco.edu.co en Programación I G2 | 2026-11-30T22:39:57 | e2e.matricula1@uco.edu.co | Verificación de correo / activación de cuenta (enlace /verificar-correo o /activar-cuenta) y/o matrícula confirmada |
| F-05 | Jeronimo.castano se matricula por PIN en Programación I G2 (correo sin verificar) | 2026-11-30T22:42:08 | jeronimo.castano | Matrícula confirmada (si existe plantilla) |
| F-05 | uco-estudiante(carlos.zapata) se matricula por PIN en Programación I G2 | 2026-11-30T22:42:43 | carlos.zapata | Matrícula confirmada (si existe plantilla) |
| F-10 | Docente reprograma sesión 2026-12-09 de 11-13 a 08-10 (Programación I G1) | 2026-11-30T22:44:31 | Estudiantes isabella.montoya, mateo.giraldo (1 solo correo agrupado) | Aviso de cambio de sesión |
| F-10 | Docente cancela sesión 2026-12-14 (Programación I G1) con motivo | 2026-11-30T22:44:36 | Estudiantes isabella.montoya, mateo.giraldo (1 solo correo agrupado) | Aviso de cambio de sesión (cancelación) |
| F-03 | Docente maria.rostagno aprueba reclamo REC-1FAEBAE3 (Mariana Echeverri, Programación I G2) | 2026-11-30T23:00:08 | mariana.echeverri | Decisión de reclamo (aprobada) |
| F-03 | Docente sebastian.toro rechaza reclamo de estudiante (Fundamentos de Programación, Juan José) | 2026-11-30T23:00:43 | estudiante del reclamo (Juan José) | Decisión de reclamo (rechazada) / posible aviso HU146 |
| F-04 | Docente alejandro.cardenas propone cancelación de matrícula de Brayan (Ética y Humanismo G2) | 2026-11-30T23:03:44 | Coordinadora sandra.ocampo (Contaduría) | Revisión de cancelación pendiente |
| F-04 | Coordinadora sandra.ocampo rechaza la cancelación de Brayan | 2026-11-30T23:05:30 | Estudiante brayan.munoz y docente alejandro.cardenas | Resolución de cancelación (rechazada, matrícula se mantiene) |
| F-04 | coordinador (uco-coordinador) aprueba cancelación de Santiago Restrepo en Bases de Datos (propuesta felipe.castano) | 2026-11-30T23:08:38 | Estudiante santiago.restrepo y docente felipe.castano | Resolución de cancelación (aprobada) / pérdida de la asignatura |
| F-06 | Admin crea Facultad E2E Alta + decano nuevo E2E Decano Alta | 2026-11-30T23:15:06 | e2e.decano.alta@uco.edu.co | Activación de cuenta con enlace /activar-cuenta (pendiente orquestador: abrir enlace) |
| F-06 | Decano andres.ospina crea Programa E2E Alta + coordinador nuevo | 2026-11-30T23:21:57 | e2e.coord.alta@uco.edu.co | Activación de cuenta con enlace /activar-cuenta (pendiente orquestador) |
| F-07 | Admin admite estudiante nuevo e2e.est.alta@uco.edu.co (Ingeniería de Sistemas) | 2026-11-30T23:23:40 | e2e.est.alta@uco.edu.co | Activación de cuenta con enlace /activar-cuenta (pendiente orquestador) |
| F-05 | Laura Cardona se matricula por PIN en Gestión de la Calidad G1 | 2026-11-30T23:26:58 | laura.cardona | Matrícula confirmada (si existe plantilla) |
| F-05 | Docente sebastian.toro registra y matricula manualmente a e2e.manual1@uco.edu.co en Fundamentos de Programación G1 | 2026-11-30T23:29:22 | e2e.manual1@uco.edu.co | Activación de cuenta con enlace /activar-cuenta (pendiente orquestador) |
| F-13 | Docente beatriz.arango propone cancelación de Alejandro Pineda (Fundamentos de Administración, 2026-1) | 2026-11-30T23:40:46 | Coordinador juan.henao (Administración) | Revisión de cancelación pendiente |
| F-13 | Coordinador juan.henao aprueba cancelación de Alejandro Pineda (CI) | 2026-11-30T23:40:58 | Estudiante alejandro.pineda y docente beatriz.arango | Resolución de cancelación (aprobada) |
| F-06 | Coordinador lina.agudelo registra y vincula docente nuevo e2e.docente.alta@uco.edu.co (Psicología) | 2026-11-30T23:43:49 | e2e.docente.alta@uco.edu.co | Activación de cuenta con enlace /activar-cuenta (pendiente orquestador) |
| F-03 | Cierre automático de la sesión #41 (Programación I G1, 22:50-23:55): aviso de falta (tomas 2 y 3) | 2026-11-30T23:55:00 (aprox., SSE visto 23:54:55) | isabella.montoya y mateo.giraldo (1 correo cada uno) | "Registro de inasistencia: Programación I (30/11/2026)" con tomas 2 y 3, plazo hasta 06/12/2026 00:00 y enlace a la materia |
| F-03 | Docente maria.rostagno aprueba reclamo toma 3 de Mateo Giraldo (Estuvo presente) | 2026-12-01T00:00:57 | mateo.giraldo | Decisión de reclamo (aprobada) |
| F-03 | Docente maria.rostagno rechaza reclamo toma 2 de Mateo Giraldo | 2026-12-01T00:01:18 | mateo.giraldo | Decisión de reclamo (rechazada) / aviso HU146 (controversia) |
| F-03 | Isabella Montoya radica reclamo (Programación I G1, sesión 41) con PDF | 2026-12-01T00:02:06 | Docente maria.rostagno | Solicitud de revisión recibida |
| F-11 | Docente maria.rostagno retira a Isabella Montoya de Programación I G1 con motivo | 2026-12-01T00:04:40 | Según regla (estudiante / coordinador Sistemas / decano) | Baja / retiro de estudiante |
| F-03 | Mateo Giraldo radica reclamo toma 2 (sin soportes) y luego toma 3 (con soporte.pdf) | 2026-11-30T23:58 (aprox.) | Docente maria.rostagno (2 correos) | Solicitud de revisión recibida |
| F-11 | Retiro de Isabella Montoya de Programación I G1 (recordar: el diálogo dice que avisa a estudiante, docente y coordinador del programa) | 2026-12-01T00:04:40 | isabella.montoya, maria.rostagno, coordinador de Ing. de Sistemas (uco-coordinador) | Baja / retiro de estudiante |
| F-13 | Cierre masivo del período 2026-1 (acta) | 2026-11-30T23:41:23 | Si existe plantilla: estudiantes del período / admin | Acta de cierre / pérdida por inasistencia |
