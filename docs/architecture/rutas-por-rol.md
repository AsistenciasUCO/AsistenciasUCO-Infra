# Matriz de Rutas y Permisos por Rol (Access Catalog)

> **Documento autogenerado.** No editar manualmente.
> **Fuente SSOT:** `access-catalog.json` (Security Baseline)
> **Generador:** `scripts/docs/generar-rutas-por-rol.ps1` (F-ADM-020)

Este documento detalla todas las rutas expuestas por la API REST de Asistencias UCO,
sus métodos HTTP permitidos, roles con acceso y políticas de propiedad o ámbito (*ownership*).

## Resumen General

- **Total de Endpoints Protegidos:** 222
- **Total de Endpoints Exentos (Públicos / Webhook):** 6
- **Roles Definidos:** ADMINISTRADOR, DECANO, COORDINADOR, DOCENTE, ESTUDIANTE

## Perfiles Funcionales

| Perfil | Roles Asociados | Descripción |
| :--- | :--- | :--- |
| **Administración institucional** | `ADMINISTRADOR` | Gestión institucional: facultades, decanos, parámetros, períodos, auditoría y cierre masivo. |
| **Decanatura** | `DECANO` | Consulta y gestión de la facultad: coordinadores, programas, estructura, estudiantes, cronograma y plan de estudio. |
| **Coordinación de programa** | `COORDINADOR` | Gestión académica del programa: planes, semestres, grupos, docentes, sesiones y asistencias. |
| **Docencia** | `DOCENTE` | Grupos y horarios propios, sesiones (UTC v1/v2), registro de asistencia y atención de reclamos. |
| **Estudiantes** | `ESTUDIANTE` | Materias, sesiones y asistencias propias, solicitudes de revisión y soportes. |

## Catálogo de Rutas por Rol

### Rol: ADMINISTRADOR (81)

| Método | Ruta | Tipo de Acceso | Ámbito / Ownership |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/admin/areas` | ROLES | — |
| `GET` | `/api/v1/admin/areas/paginadas` | ROLES | PAG-SERVIDOR lote 3: catalogo de areas de solo consulta paginado en la BD (usp_consultar_areas_paginado valida perfil AD, DE o CD). |
| `GET` | `/api/v1/admin/asignaturas` | ROLES | HU143: asignaturas de la institucion del administrador; el ambito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/admin/auditoria` | ROLES | HU172: rastro de auditoria de la institucion; solo lectura, rango maximo de 90 dias; el procedimiento almacenado exige el perfil ADMINISTRADOR. |
| `GET` | `/api/v1/admin/categorias-justificacion` | ROLES | Catalogo definido por el sistema, solo lectura para el ADMINISTRADOR; no se administra desde la plataforma. |
| `POST` | `/api/v1/admin/cierre-masivo` | ROLES | — |
| `GET` | `/api/v1/admin/cierre-masivo/historial` | ROLES | — |
| `GET` | `/api/v1/admin/cierre-masivo/historial/paginado` | ROLES | PAG-SERVIDOR lote 4: historial de cierres masivos paginado en la BD (usp_consultar_historial_cierres_masivos_paginado valida perfil AD). |
| `GET` | `/api/v1/admin/comparativa-facultades` | ROLES | — |
| `GET` | `/api/v1/admin/comparativa-facultades/paginada` | ROLES | PAG-SERVIDOR lote 5: pagina de la comparativa de facultades, cortada en el servidor sobre la comparativa cacheada. |
| `GET` | `/api/v1/admin/decanos` | ROLES | — |
| `POST` | `/api/v1/admin/decanos` | ROLES | — |
| `PUT` | `/api/v1/admin/decanos/{id}/identidad` | ROLES | HU159: el administrador corrige documento, nombres y apellidos del decano (motivo obligatorio, auditado); la jerarquia la fuerza el SP. |
| `PATCH` | `/api/v1/admin/decanos/{id}/toggle` | ROLES | — |
| `GET` | `/api/v1/admin/decanos/paginados` | ROLES | PAG-SERVIDOR lote 3: directorio de decanos paginado y filtrado en la BD (usp_consultar_decanos_paginado valida perfil AD). |
| `GET` | `/api/v1/admin/docentes` | ROLES | HU136: docentes con vinculo activo en las facultades de la institucion del administrador (el ambito lo fuerza el procedimiento almacenado); solo consulta. |
| `GET` | `/api/v1/admin/estados` | ROLES | HU155: estados de solicitudes y del estudiante en el grupo; catalogos base de solo consulta (regla de John 2026-11-04). |
| `GET` | `/api/v1/admin/estudiantes` | ROLES | HU157: estudiantes de la institucion del administrador; el ambito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/admin/estudiantes/{estudianteId}/historial` | ROLES | HU157: estudiantes de la institucion del administrador; el ambito lo fuerza el procedimiento almacenado. |
| `PUT` | `/api/v1/admin/estudiantes/{idEstudiante}/identidad` | ROLES | CULM-001 D.4 (HU156, OBS-6): el administrador corrige la identidad del estudiante de un programa de su institucion (motivo obligatorio, auditado); la jerarquia la fuerza usp_corregir_identidad_usuario. |
| `POST` | `/api/v1/admin/estudiantes/admision` | ROLES | CULM-001 D.4 (HU156): el administrador admite estudiantes en un programa de su institucion sin matricularlos; usp_admitir_estudiante valida RBAC, ambito, unicidad, correo institucional y clave inicial. |
| `GET` | `/api/v1/admin/facultades` | ROLES | — |
| `POST` | `/api/v1/admin/facultades` | ROLES | — |
| `PUT` | `/api/v1/admin/facultades/{id}` | ROLES | — |
| `PATCH` | `/api/v1/admin/facultades/{id}/estado` | ROLES | — |
| `GET` | `/api/v1/admin/facultades/indicadores` | ROLES | E2E P3 F5: indicadores de la cabecera de Facultades (total, activas, inactivas, con decano) calculados en la BD (usp_consultar_indicadores_facultades valida perfil AD). |
| `GET` | `/api/v1/admin/facultades/paginadas` | ROLES | PAG-SERVIDOR lote 3: facultades paginadas y filtradas en la BD (usp_consultar_facultades_resumen_paginado valida perfil AD). |
| `GET` | `/api/v1/admin/festivos` | ROLES | CULM-001 B.1: catalogo nacional de dias festivos de solo consulta; el procedimiento almacenado exige el perfil ADMINISTRADOR. |
| `POST` | `/api/v1/admin/festivos/{anio}/recarga` | ROLES | CULM-001 B.1: recarga nacional de festivos; la aplicacion a sesiones se limita a los grupos de la institucion del administrador (SP). |
| `GET` | `/api/v1/admin/festivos/{anio}/sesiones-con-asistencia` | ROLES | CULM-001 B.1: solo grupos de la institucion del administrador (SP). |
| `GET` | `/api/v1/admin/indicadores` | ROLES | — |
| `GET` | `/api/v1/admin/instituciones` | ROLES | — |
| `GET` | `/api/v1/admin/motivos-cancelacion-sesion` | ROLES | Catalogo definido por el sistema, solo lectura para el ADMINISTRADOR; no se administra desde la plataforma. |
| `GET` | `/api/v1/admin/notificaciones/cola` | ROLES | NOTIF-002B/TD-069: gestion de correos institucionales; el SP exige el perfil ADMINISTRADOR y el cuerpo no expone direcciones de destinatarios. |
| `POST` | `/api/v1/admin/notificaciones/cola/{id}/reintentar` | ROLES | NOTIF-002B/TD-069: gestion de correos institucionales; el SP exige el perfil ADMINISTRADOR y el cuerpo no expone direcciones de destinatarios. |
| `GET` | `/api/v1/admin/notificaciones/estado-canal` | ROLES | NOTIF-002B/TD-069: gestion de correos institucionales; el SP exige el perfil ADMINISTRADOR y el cuerpo no expone direcciones de destinatarios. |
| `GET` | `/api/v1/admin/notificaciones/plantillas` | ROLES | NOTIF-002B/TD-069: gestion de correos institucionales; el SP exige el perfil ADMINISTRADOR y el cuerpo no expone direcciones de destinatarios. |
| `POST` | `/api/v1/admin/notificaciones/plantillas/{tipo}/versiones` | ROLES | NOTIF-002B/TD-069: gestion de correos institucionales; el SP exige el perfil ADMINISTRADOR y el cuerpo no expone direcciones de destinatarios. |
| `PATCH` | `/api/v1/admin/notificaciones/plantillas/{tipo}/versiones/{version}/activar` | ROLES | NOTIF-002B/TD-069: gestion de correos institucionales; el SP exige el perfil ADMINISTRADOR y el cuerpo no expone direcciones de destinatarios. |
| `POST` | `/api/v1/admin/notificaciones/plantillas/{tipo}/vista-previa` | ROLES | NOTIF-002B/TD-069: gestion de correos institucionales; el SP exige el perfil ADMINISTRADOR y el cuerpo no expone direcciones de destinatarios. |
| `POST` | `/api/v1/admin/notificaciones/prueba` | ROLES | NOTIF-002B/TD-069: gestion de correos institucionales; el SP exige el perfil ADMINISTRADOR y el cuerpo no expone direcciones de destinatarios. |
| `GET` | `/api/v1/admin/parametros` | ROLES | — |
| `PUT` | `/api/v1/admin/parametros/{id}` | ROLES | — |
| `GET` | `/api/v1/admin/parametros/{id}/cambios` | ROLES | — |
| `GET` | `/api/v1/admin/periodos-academicos` | ROLES | CULM-001 D.9-a: periodos de la institucion del administrador; el perfil y la institucion los fuerza usp_consultar_periodos_academicos_paginado. |
| `POST` | `/api/v1/admin/periodos-academicos` | ROLES | — |
| `DELETE` | `/api/v1/admin/periodos-academicos/{id}` | ROLES | — |
| `PUT` | `/api/v1/admin/periodos-academicos/{id}` | ROLES | — |
| `GET` | `/api/v1/admin/periodos-academicos/{idPeriodo}/recesos` | ROLES | DEC-081: dias de receso del periodo de la institucion del administrador; el ambito lo fuerza usp_consultar_recesos_periodo. |
| `POST` | `/api/v1/admin/periodos-academicos/{idPeriodo}/recesos` | ROLES | DEC-081: usp_crear_receso_academico exige ADMINISTRADOR de la institucion del periodo. |
| `DELETE` | `/api/v1/admin/periodos-academicos/{idPeriodo}/recesos/{idReceso}` | ROLES | DEC-081: usp_retirar_receso_academico exige ADMINISTRADOR de la institucion del periodo. |
| `GET` | `/api/v1/admin/programas` | ROLES | CULM-001 D.4: programas activos de la institucion del administrador (usp_consultar_programas_institucion_paginado, paginado). |
| `GET` | `/api/v1/admin/tendencia-ausentismo` | ROLES | — |
| `GET` | `/api/v1/admin/tipos-programa` | ROLES | — |
| `GET` | `/api/v1/archivos/{fileId}` | AUTHENTICATED | Propietario del soporte: un no propietario recibe 404 (resuelto en Application). |
| `POST` | `/api/v1/asistencias/consultas/grupo` | ROLES | Docente titular del grupo de la sesion; el estudiante solo sus propias asistencias/revisiones. |
| `GET` | `/api/v1/auth/me` | AUTHENTICATED | — |
| `GET` | `/api/v1/categorias-justificacion` | AUTHENTICATED | HU005/HU016: catalogo base de solo consulta (motivos para justificar una inasistencia); sin datos personales. |
| `GET` | `/api/v1/configuracion/identidad` | AUTHENTICATED | HU159: indica si la correccion del documento esta habilitada (parametro IDENTIDAD.PERMITIR_CORREGIR_DOCUMENTO); sin datos personales. |
| `GET` | `/api/v1/configuracion/registro-estudiante` | ROLES | Configuracion publica del registro manual (dominio institucional vigente); sin datos personales. DEC-073: ADMINISTRADOR y DECANO la leen para validar el correo del personal que dan de alta. |
| `GET` | `/api/v1/coordinador/periodos-academicos` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/periodos-academicos/paginados` | ROLES | PAG-SERVIDOR lote 4: periodos paginados y filtrados en la BD (usp_consultar_periodos_academicos_consulta_paginado valida perfil AD, DE o CD). |
| `GET` | `/api/v1/estudiantes` | ROLES | Ambito en el SP usp_consultar_directorio_estudiantes_paginado (ADMINISTRADOR institucion, COORDINADOR programas, DOCENTE grupos propios). |
| `GET` | `/api/v1/estudiantes/{estudianteId}` | ROLES | Ambito en el SP usp_consultar_directorio_estudiantes_paginado (ADMINISTRADOR institucion, COORDINADOR programas, DOCENTE grupos propios). |
| `GET` | `/api/v1/grupos` | ROLES | DOCENTE solo grupos propios, COORDINADOR solo de su programa (Application + SP). |
| `GET` | `/api/v1/grupos/{grupoId}/asistencias` | ROLES | CULM-001 A.2-2: ambito en el SP (DOCENTE titular, COORDINADOR del programa del grupo, ADMINISTRADOR de la institucion); grupo ajeno o inexistente 403. |
| `GET` | `/api/v1/grupos/{grupoId}/estudiantes` | ROLES | CULM-001 A.2-2: ambito en el SP (DOCENTE titular, COORDINADOR del programa del grupo, ADMINISTRADOR de la institucion); grupo ajeno o inexistente 403. |
| `GET` | `/api/v1/grupos/{grupoId}/reportes/asistencia-excel` | ROLES | DOCENTE solo grupos propios, COORDINADOR solo de su programa (Application + SP). |
| `POST` | `/api/v1/identidad/cuentas/acceso/consultas` | ROLES | Alcance en Application (AccesoCuentaService): administrador cualquiera; decano coordinadores, docentes y estudiantes de su facultad; coordinador docentes y estudiantes de su programa. Nunca asigna DECANO ni ADMINISTRADOR. |
| `POST` | `/api/v1/identidad/cuentas/acceso/reconciliaciones` | ROLES | Alcance en Application (AccesoCuentaService): administrador cualquiera; decano coordinadores, docentes y estudiantes de su facultad; coordinador docentes y estudiantes de su programa. Nunca asigna DECANO ni ADMINISTRADOR. |
| `POST` | `/api/v1/identidad/cuentas/activacion/reenvios` | ROLES | IDENT-002: alcance en Application (InstitutionalScopePort.canGestionarCuenta: administrador cualquiera; decano coordinadores, docentes y estudiantes de su facultad; coordinador docentes y estudiantes de su programa) y en el SP (perfil, cuenta sin activar ACT_002, espera VCE_003). |
| `GET` | `/api/v1/jornadas-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/modalidades-programa` | AUTHENTICATED | — |
| `POST` | `/api/v1/realtime/emit` | ROLES | Diagnostico: emite un tipo del catalogo con audiencia de la politica y payload JSON validados (CULM-001 D.9-c, F-TRX-016). |
| `GET` | `/api/v1/realtime/status` | ROLES | Diagnostico del canal; solo ADMINISTRADOR (CULM-001 D.9-c, F-TRX-016). |
| `GET` | `/api/v1/realtime/stream` | AUTHENTICATED | Ambito al suscribirse (SP): docente titular, estudiante con matricula activa, coordinador o decano con ambito sobre el grupo, administrador de la institucion; entrega por tipo segun RealtimeAudienciaPolicy. |
| `GET` | `/api/v1/realtime/stream/usuario` | AUTHENTICATED | Canal del propio usuario autenticado (REDIS-001, TD-084): eventos donde es destinatario y solicitudes de sesion de grupos con titularidad o ambito (SP de audiencia por grupo); sin parametros de otro usuario. |
| `GET` | `/api/v1/sesiones/{sesionId}` | AUTHENTICATED | Docente titular, estudiante matriculado, coordinador del programa o decano de la facultad del grupo de la sesion (Application, InstitutionalScopePort); cualquier otro solicitante recibe 403. |
| `GET` | `/api/v1/tipos-identificacion` | AUTHENTICATED | — |
| `GET` | `/api/v1/tipos-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/usuarios/perfil` | AUTHENTICATED | Solo el perfil del usuario autenticado; el procedimiento almacenado lee el ejecutor. |

### Rol: DECANO (52)

| Método | Ruta | Tipo de Acceso | Ámbito / Ownership |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/admin/areas` | ROLES | — |
| `GET` | `/api/v1/admin/areas/paginadas` | ROLES | PAG-SERVIDOR lote 3: catalogo de areas de solo consulta paginado en la BD (usp_consultar_areas_paginado valida perfil AD, DE o CD). |
| `GET` | `/api/v1/archivos/{fileId}` | AUTHENTICATED | Propietario del soporte: un no propietario recibe 404 (resuelto en Application). |
| `GET` | `/api/v1/auth/me` | AUTHENTICATED | — |
| `GET` | `/api/v1/categorias-justificacion` | AUTHENTICATED | HU005/HU016: catalogo base de solo consulta (motivos para justificar una inasistencia); sin datos personales. |
| `GET` | `/api/v1/configuracion/identidad` | AUTHENTICATED | HU159: indica si la correccion del documento esta habilitada (parametro IDENTIDAD.PERMITIR_CORREGIR_DOCUMENTO); sin datos personales. |
| `GET` | `/api/v1/configuracion/registro-estudiante` | ROLES | Configuracion publica del registro manual (dominio institucional vigente); sin datos personales. DEC-073: ADMINISTRADOR y DECANO la leen para validar el correo del personal que dan de alta. |
| `GET` | `/api/v1/coordinador/asignaturas` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/periodos-academicos` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/periodos-academicos/{idPeriodo}/recesos` | ROLES | DEC-081: solo consulta; el ambito institucional lo fuerza usp_consultar_recesos_periodo (SEC_001, PER_001). |
| `GET` | `/api/v1/coordinador/periodos-academicos/paginados` | ROLES | PAG-SERVIDOR lote 4: periodos paginados y filtrados en la BD (usp_consultar_periodos_academicos_consulta_paginado valida perfil AD, DE o CD). |
| `GET` | `/api/v1/coordinador/planes-estudio` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/planes-estudio/{planId}/asignaturas` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/decano/aforo-grupos` | ROLES | Alcance de la facultad del decano autenticado; el ámbito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/decano/asignaturas` | ROLES | HU143: el decano busca en su facultad y el administrador en su institucion; el ambito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/decano/comparativa-programas` | ROLES | Alcance de la facultad del decano autenticado; el ámbito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/decano/comparativa-programas/paginada` | ROLES | PAG-SERVIDOR lote 5: pagina de la comparativa de programas; mismo ambito de facultad que la comparativa completa (lo fuerza el SP). |
| `GET` | `/api/v1/decano/consolidado-asistencia` | ROLES | HU061: grupos de la facultad del decano (administrador: su institucion); el ambito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/decano/consolidado-asistencia/opciones` | ROLES | CIERRE-W2A: asignaturas y docentes con grupos de la facultad del decano (administrador: su institucion); el ambito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/decano/coordinadores` | ROLES | Alcance de la facultad del decano autenticado. |
| `POST` | `/api/v1/decano/coordinadores` | ROLES | Alcance de la facultad del decano autenticado. |
| `PUT` | `/api/v1/decano/coordinadores/{id}` | ROLES | Alcance de la facultad del decano autenticado. |
| `PATCH` | `/api/v1/decano/coordinadores/{id}/estado` | ROLES | Alcance de la facultad del decano autenticado. |
| `GET` | `/api/v1/decano/docentes` | ROLES | HU128: docentes de la facultad del decano autenticado; el procedimiento almacenado exige el perfil DECANO. |
| `GET` | `/api/v1/decano/estructura` | ROLES | Alcance de la facultad del decano autenticado. |
| `GET` | `/api/v1/decano/estudiantes` | ROLES | Alcance de la facultad del decano autenticado. |
| `GET` | `/api/v1/decano/estudiantes/{estudianteId}` | ROLES | Alcance de la facultad del decano autenticado. |
| `GET` | `/api/v1/decano/estudiantes/{estudianteId}/historial` | ROLES | HU157: matriculas de la facultad del decano (o de la institucion del administrador); el ambito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/decano/grupos` | ROLES | Alcance de la facultad del decano autenticado. |
| `GET` | `/api/v1/decano/grupos/{grupoId}` | ROLES | CULM-001 D.9-a: grupo de la facultad del decano; inexistente o ajeno es 403 (usp_consultar_grupo_facultad_detalle). |
| `GET` | `/api/v1/decano/indicadores` | ROLES | Alcance de la facultad del decano autenticado; el ámbito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/decano/planes-estudio/{planId}/asignaturas` | ROLES | Alcance de la facultad del decano autenticado. |
| `GET` | `/api/v1/decano/programas` | ROLES | Alcance de la facultad del decano autenticado. |
| `POST` | `/api/v1/decano/programas` | ROLES | Alcance de la facultad del decano autenticado. |
| `PUT` | `/api/v1/decano/programas/{id}` | ROLES | Alcance de la facultad del decano autenticado. |
| `PATCH` | `/api/v1/decano/programas/{id}/estado` | ROLES | Alcance de la facultad del decano autenticado. |
| `GET` | `/api/v1/decano/programas-creditos` | ROLES | HU112: programas de la facultad del decano autenticado; el procedimiento almacenado exige el perfil DECANO. |
| `GET` | `/api/v1/decano/revisiones-cancelacion` | ROLES | Consulta de todas las revisiones de los grupos de su facultad; no resuelve (SP, DEC-065). |
| `PATCH` | `/api/v1/decano/revisiones-cancelacion/{revisionId}` | ROLES | No resuelve: la decision final es del coordinador del programa; la DB responde RCN_016 (403) (DEC-065). |
| `GET` | `/api/v1/decano/sesiones` | ROLES | Alcance de la facultad del decano autenticado. |
| `GET` | `/api/v1/grupos/{grupoId}/programas` | ROLES | CULM-001 B2NM: titular del grupo o coordinador/decano con ambito sobre algun programa del grupo; lo fuerza usp_consultar_programas_grupo. |
| `POST` | `/api/v1/identidad/cuentas/acceso/consultas` | ROLES | Alcance en Application (AccesoCuentaService): administrador cualquiera; decano coordinadores, docentes y estudiantes de su facultad; coordinador docentes y estudiantes de su programa. Nunca asigna DECANO ni ADMINISTRADOR. |
| `POST` | `/api/v1/identidad/cuentas/acceso/reconciliaciones` | ROLES | Alcance en Application (AccesoCuentaService): administrador cualquiera; decano coordinadores, docentes y estudiantes de su facultad; coordinador docentes y estudiantes de su programa. Nunca asigna DECANO ni ADMINISTRADOR. |
| `POST` | `/api/v1/identidad/cuentas/activacion/reenvios` | ROLES | IDENT-002: alcance en Application (InstitutionalScopePort.canGestionarCuenta: administrador cualquiera; decano coordinadores, docentes y estudiantes de su facultad; coordinador docentes y estudiantes de su programa) y en el SP (perfil, cuenta sin activar ACT_002, espera VCE_003). |
| `GET` | `/api/v1/jornadas-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/modalidades-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/realtime/stream` | AUTHENTICATED | Ambito al suscribirse (SP): docente titular, estudiante con matricula activa, coordinador o decano con ambito sobre el grupo, administrador de la institucion; entrega por tipo segun RealtimeAudienciaPolicy. |
| `GET` | `/api/v1/realtime/stream/usuario` | AUTHENTICATED | Canal del propio usuario autenticado (REDIS-001, TD-084): eventos donde es destinatario y solicitudes de sesion de grupos con titularidad o ambito (SP de audiencia por grupo); sin parametros de otro usuario. |
| `GET` | `/api/v1/sesiones/{sesionId}` | AUTHENTICATED | Docente titular, estudiante matriculado, coordinador del programa o decano de la facultad del grupo de la sesion (Application, InstitutionalScopePort); cualquier otro solicitante recibe 403. |
| `GET` | `/api/v1/tipos-identificacion` | AUTHENTICATED | — |
| `GET` | `/api/v1/tipos-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/usuarios/perfil` | AUTHENTICATED | Solo el perfil del usuario autenticado; el procedimiento almacenado lee el ejecutor. |

### Rol: COORDINADOR (76)

| Método | Ruta | Tipo de Acceso | Ámbito / Ownership |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/admin/areas` | ROLES | — |
| `GET` | `/api/v1/admin/areas/paginadas` | ROLES | PAG-SERVIDOR lote 3: catalogo de areas de solo consulta paginado en la BD (usp_consultar_areas_paginado valida perfil AD, DE o CD). |
| `GET` | `/api/v1/archivos/{fileId}` | AUTHENTICATED | Propietario del soporte: un no propietario recibe 404 (resuelto en Application). |
| `POST` | `/api/v1/asistencias/consultas/grupo` | ROLES | Docente titular del grupo de la sesion; el estudiante solo sus propias asistencias/revisiones. |
| `GET` | `/api/v1/auth/me` | AUTHENTICATED | — |
| `GET` | `/api/v1/categorias-justificacion` | AUTHENTICATED | HU005/HU016: catalogo base de solo consulta (motivos para justificar una inasistencia); sin datos personales. |
| `GET` | `/api/v1/configuracion/identidad` | AUTHENTICATED | HU159: indica si la correccion del documento esta habilitada (parametro IDENTIDAD.PERMITIR_CORREGIR_DOCUMENTO); sin datos personales. |
| `GET` | `/api/v1/configuracion/registro-estudiante` | ROLES | Configuracion publica del registro manual (dominio institucional vigente); sin datos personales. DEC-073: ADMINISTRADOR y DECANO la leen para validar el correo del personal que dan de alta. |
| `GET` | `/api/v1/coordinador/alertas-tempranas` | ROLES | Alcance del programa del coordinador autenticado; el ámbito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/coordinador/asignaturas` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `PATCH` | `/api/v1/coordinador/asignaturas/{id}/estado` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/caracteres-asignatura` | ROLES | Catalogo de solo consulta sin ambito. |
| `GET` | `/api/v1/coordinador/componentes-formacion` | ROLES | HU147: catalogo de componentes de formacion (BAS, INS, ESP); solo lectura. |
| `GET` | `/api/v1/coordinador/consolidado-asistencia` | ROLES | HU061: grupos del programa del coordinador (administrador: su institucion); el ambito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/coordinador/consolidado-asistencia/opciones` | ROLES | CIERRE-W2A: asignaturas y docentes con grupos del programa del coordinador (administrador: su institucion); el ambito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/coordinador/docentes` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `POST` | `/api/v1/coordinador/docentes` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `PUT` | `/api/v1/coordinador/docentes/{idDocente}` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `PATCH` | `/api/v1/coordinador/docentes/{idDocente}/estado` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/docentes/{idDocente}/ficha` | ROLES | Alcance del programa del coordinador autenticado; el ámbito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/coordinador/docentes/candidatos` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/docentes/resumen` | ROLES | Alcance del programa del coordinador autenticado; el ámbito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/coordinador/estudiantes` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/estudiantes/{idEstudiante}/bitacora` | ROLES | Alcance del programa del coordinador autenticado; el ámbito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/coordinador/estudiantes/{idEstudiante}/ficha` | ROLES | Alcance del programa del coordinador autenticado; el ámbito lo fuerza el procedimiento almacenado. |
| `PUT` | `/api/v1/coordinador/estudiantes/{idEstudiante}/identidad` | ROLES | HU159: solo el COORDINADOR de un programa del estudiante (EstudiantePrograma) corrige documento, nombres y apellidos; el SP rechaza otro perfil o un estudiante fuera del programa. |
| `PUT` | `/api/v1/coordinador/estudiantes/{idEstudiante}/programas/{idPrograma}/semestre` | ROLES | Migracion 63 de la BD: solo el COORDINADOR del programa registra el semestre actual del estudiante (EstudiantePrograma); usp_actualizar_semestre_estudiante_programa fuerza la titularidad (SEC_002), el vinculo (EST_008) y el rango del catalogo de semestres (EST_009). |
| `GET` | `/api/v1/coordinador/grupos` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/grupos/{grupoId}/estudiantes` | ROLES | PAG-SERVIDOR lote 2: inscritos paginados del grupo del programa del coordinador (Application canCoordinadorAccessGrupo + SP usp_consultar_estudiantes_grupo_ambito_paginado: solo estudiantes de sus programas, SEC_002 -> 403). |
| `GET` | `/api/v1/coordinador/grupos/{grupoId}/sesiones` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `POST` | `/api/v1/coordinador/grupos/previsualizacion-horario` | ROLES | SES-GEN-01: solo lectura (BUSINESS_COMMAND). Ambito del coordinador sobre los programas de la asignatura o del grupo, forzado por usp_previsualizar_horario_grupo; no escribe estado de negocio. |
| `GET` | `/api/v1/coordinador/indicadores` | ROLES | Alcance del programa del coordinador autenticado; el ámbito lo fuerza el procedimiento almacenado. |
| `GET` | `/api/v1/coordinador/periodos-academicos` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/periodos-academicos/{idPeriodo}/recesos` | ROLES | DEC-081: solo consulta; el ambito institucional lo fuerza usp_consultar_recesos_periodo (SEC_001, PER_001). |
| `GET` | `/api/v1/coordinador/periodos-academicos/paginados` | ROLES | PAG-SERVIDOR lote 4: periodos paginados y filtrados en la BD (usp_consultar_periodos_academicos_consulta_paginado valida perfil AD, DE o CD). |
| `GET` | `/api/v1/coordinador/planes-estudio` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `POST` | `/api/v1/coordinador/planes-estudio` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `PUT` | `/api/v1/coordinador/planes-estudio/{id}` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `POST` | `/api/v1/coordinador/planes-estudio/{id}/asignaturas` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `POST` | `/api/v1/coordinador/planes-estudio/{id}/semestres` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `DELETE` | `/api/v1/coordinador/planes-estudio/{id}/semestres/{numero}` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `PATCH` | `/api/v1/coordinador/planes-estudio/{id}/toggle-estado` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/planes-estudio/{planId}/asignaturas` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `DELETE` | `/api/v1/coordinador/planes-estudio/{planId}/asignaturas/{asigId}` | ROLES | CULM-001 B2NM: el plan debe ser de un programa del coordinador; lo fuerza usp_desvincular_asignatura_plan. |
| `PUT` | `/api/v1/coordinador/planes-estudio/{planId}/asignaturas/{asigId}` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `GET` | `/api/v1/coordinador/planes-estudio/{planId}/asignaturas-asociables` | ROLES | CULM-001 B2NM: el plan debe ser de un programa del coordinador; lo fuerza el procedimiento almacenado. |
| `POST` | `/api/v1/coordinador/planes-estudio/{planId}/asignaturas-asociadas` | ROLES | CULM-001 B2NM: el plan debe ser de un programa del coordinador; lo fuerza usp_asociar_asignatura_plan. |
| `GET` | `/api/v1/coordinador/revisiones-cancelacion` | ROLES | Solo estudiantes con EstudiantePrograma en un programa del coordinador y del grupo (SP, DEC-020). |
| `PATCH` | `/api/v1/coordinador/revisiones-cancelacion/{revisionId}` | ROLES | Resolutor competente del programa del estudiante (SP; ajena = 404; no resuelve su propia propuesta). |
| `POST` | `/api/v1/coordinador/sesiones/{sesionId}/aprobacion` | ROLES | DEC-065 (2): coordinador de al menos uno de los programas del grupo de la sesion (SP; fuera de ambito = 403 SEC_002; sin solicitud = 409 SES_025; ya resuelta = 409 SES_024). |
| `GET` | `/api/v1/coordinador/sesiones/{sesionId}/asistencias` | ROLES | Alcance del programa del coordinador autenticado (InstitutionalScopePort / titularidad en SP). |
| `POST` | `/api/v1/coordinador/sesiones/{sesionId}/cancelacion` | ROLES | DEC-064: coordinador de al menos uno de los programas del grupo de la sesion y sesion creada manualmente por el docente (SP; fuera de ambito = 403 SEC_002; no manual = 409 SES_018). |
| `POST` | `/api/v1/coordinador/sesiones/{sesionId}/rechazo` | ROLES | DEC-065 (2): coordinador de al menos uno de los programas del grupo de la sesion (SP; fuera de ambito = 403 SEC_002; motivo fuera del catalogo = 400 SES_019; sin solicitud = 409 SES_025; ya resuelta = 409 SES_024). |
| `GET` | `/api/v1/coordinador/sesiones/motivos-cancelacion` | ROLES | DEC-064: catalogo de motivos de cancelacion de sesiones manuales; solo lectura, sin datos personales. |
| `GET` | `/api/v1/coordinador/sesiones/solicitudes` | ROLES | DEC-065 (2): solicitudes de sesion extraordinaria de los programas adscritos al coordinador autenticado; el ambito lo fuerza usp_consultar_solicitudes_sesion_coordinador_paginado. |
| `GET` | `/api/v1/estudiantes` | ROLES | Ambito en el SP usp_consultar_directorio_estudiantes_paginado (ADMINISTRADOR institucion, COORDINADOR programas, DOCENTE grupos propios). |
| `GET` | `/api/v1/estudiantes/{estudianteId}` | ROLES | Ambito en el SP usp_consultar_directorio_estudiantes_paginado (ADMINISTRADOR institucion, COORDINADOR programas, DOCENTE grupos propios). |
| `GET` | `/api/v1/grupos` | ROLES | DOCENTE solo grupos propios, COORDINADOR solo de su programa (Application + SP). |
| `POST` | `/api/v1/grupos` | ROLES | DEC-065 (4): solo el COORDINADOR crea grupos y solo de los programas de su coordinacion (Application + usp_crear_grupo, que exige el perfil COORDINADOR); DOCENTE y ADMINISTRADOR reciben 403. |
| `GET` | `/api/v1/grupos/{grupoId}/asistencias` | ROLES | CULM-001 A.2-2: ambito en el SP (DOCENTE titular, COORDINADOR del programa del grupo, ADMINISTRADOR de la institucion); grupo ajeno o inexistente 403. |
| `GET` | `/api/v1/grupos/{grupoId}/estudiantes` | ROLES | CULM-001 A.2-2: ambito en el SP (DOCENTE titular, COORDINADOR del programa del grupo, ADMINISTRADOR de la institucion); grupo ajeno o inexistente 403. |
| `POST` | `/api/v1/grupos/{grupoId}/estudiantes/{estudianteId}/reenviar-verificacion` | ROLES | Docente titular del grupo o coordinador de su programa (usp_consultar_reenvio_verificacion_correo); un estudiante ajeno recibe 404. |
| `GET` | `/api/v1/grupos/{grupoId}/programas` | ROLES | CULM-001 B2NM: titular del grupo o coordinador/decano con ambito sobre algun programa del grupo; lo fuerza usp_consultar_programas_grupo. |
| `GET` | `/api/v1/grupos/{grupoId}/reportes/asistencia-excel` | ROLES | DOCENTE solo grupos propios, COORDINADOR solo de su programa (Application + SP). |
| `PUT` | `/api/v1/grupos/{id}` | ROLES | SES-GEN-01 (DR-05): solo el COORDINADOR edita grupos y solo de los programas de su coordinacion (usp_actualizar_grupo exige el perfil COORDINADOR y el ambito sobre los programas de la asignatura); ADMINISTRADOR y DOCENTE reciben 403. |
| `POST` | `/api/v1/identidad/cuentas/acceso/consultas` | ROLES | Alcance en Application (AccesoCuentaService): administrador cualquiera; decano coordinadores, docentes y estudiantes de su facultad; coordinador docentes y estudiantes de su programa. Nunca asigna DECANO ni ADMINISTRADOR. |
| `POST` | `/api/v1/identidad/cuentas/acceso/reconciliaciones` | ROLES | Alcance en Application (AccesoCuentaService): administrador cualquiera; decano coordinadores, docentes y estudiantes de su facultad; coordinador docentes y estudiantes de su programa. Nunca asigna DECANO ni ADMINISTRADOR. |
| `POST` | `/api/v1/identidad/cuentas/activacion/reenvios` | ROLES | IDENT-002: alcance en Application (InstitutionalScopePort.canGestionarCuenta: administrador cualquiera; decano coordinadores, docentes y estudiantes de su facultad; coordinador docentes y estudiantes de su programa) y en el SP (perfil, cuenta sin activar ACT_002, espera VCE_003). |
| `GET` | `/api/v1/jornadas-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/modalidades-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/realtime/stream` | AUTHENTICATED | Ambito al suscribirse (SP): docente titular, estudiante con matricula activa, coordinador o decano con ambito sobre el grupo, administrador de la institucion; entrega por tipo segun RealtimeAudienciaPolicy. |
| `GET` | `/api/v1/realtime/stream/usuario` | AUTHENTICATED | Canal del propio usuario autenticado (REDIS-001, TD-084): eventos donde es destinatario y solicitudes de sesion de grupos con titularidad o ambito (SP de audiencia por grupo); sin parametros de otro usuario. |
| `GET` | `/api/v1/sesiones/{sesionId}` | AUTHENTICATED | Docente titular, estudiante matriculado, coordinador del programa o decano de la facultad del grupo de la sesion (Application, InstitutionalScopePort); cualquier otro solicitante recibe 403. |
| `GET` | `/api/v1/tipos-identificacion` | AUTHENTICATED | — |
| `GET` | `/api/v1/tipos-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/usuarios/perfil` | AUTHENTICATED | Solo el perfil del usuario autenticado; el procedimiento almacenado lee el ejecutor. |

### Rol: DOCENTE (70)

| Método | Ruta | Tipo de Acceso | Ámbito / Ownership |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/archivos/{fileId}` | AUTHENTICATED | Propietario del soporte: un no propietario recibe 404 (resuelto en Application). |
| `POST` | `/api/v1/asistencias/consultas/grupo` | ROLES | Docente titular del grupo de la sesion; el estudiante solo sus propias asistencias/revisiones. |
| `POST` | `/api/v1/asistencias/lote` | ROLES | Docente titular del grupo de la sesion; el estudiante solo sus propias asistencias/revisiones. |
| `GET` | `/api/v1/auth/me` | AUTHENTICATED | — |
| `GET` | `/api/v1/categorias-justificacion` | AUTHENTICATED | HU005/HU016: catalogo base de solo consulta (motivos para justificar una inasistencia); sin datos personales. |
| `GET` | `/api/v1/configuracion/identidad` | AUTHENTICATED | HU159: indica si la correccion del documento esta habilitada (parametro IDENTIDAD.PERMITIR_CORREGIR_DOCUMENTO); sin datos personales. |
| `GET` | `/api/v1/configuracion/reclamos` | ROLES | CULM-001 D.2 (HU015): configuración institucional del formulario de reclamos (tope de soportes, tamaño y tipos de archivo, límite de subidas, días del plazo); sin datos personales, el procedimiento almacenado valida el rol. |
| `GET` | `/api/v1/configuracion/registro-estudiante` | ROLES | Configuracion publica del registro manual (dominio institucional vigente); sin datos personales. DEC-073: ADMINISTRADOR y DECANO la leen para validar el correo del personal que dan de alta. |
| `GET` | `/api/v1/docente/asignaturas` | ROLES | Titularidad del docente autenticado (Usuario->Docente del token): solo sus grupos, sesiones y reclamos; la DB y Application validan el grupo. |
| `GET` | `/api/v1/docente/grupos` | ROLES | PAG-SERVIDOR lote 1: pagina de los grupos del docente titular (Application findDocenteIdByUsuario + SP usp_consultar_grupos_docente_paginado, que filtra por titularidad). |
| `GET` | `/api/v1/docente/grupos/{grupoId}/estudiantes` | ROLES | CIERRE-W1A: padron paginado del grupo del docente titular (Application canDocenteAccessGrupo + SP usp_consultar_estudiantes_grupo_ambito_paginado, SEC_002 -> 403). |
| `POST` | `/api/v1/docente/grupos/{grupoId}/estudiantes/{estudianteId}/retiro` | ROLES | Titularidad del docente autenticado (Usuario->Docente del token): solo sus grupos, sesiones y reclamos; la DB y Application validan el grupo. |
| `GET` | `/api/v1/docente/grupos/{grupoId}/matriz-asistencia` | ROLES | CIERRE-W3M: matriz estudiantes x sesiones del grupo del docente titular, paginada por estudiante (Application canDocenteAccessGrupo + SP usp_consultar_matriz_asistencia_grupo_docente_paginado, SEC_002 -> 403). |
| `GET` | `/api/v1/docente/grupos/{grupoId}/resumen-asistencia` | ROLES | CULM-001 B.2: docente titular del grupo (Application + SP). |
| `GET` | `/api/v1/docente/grupos/{grupoId}/resumen-sesiones` | ROLES | CIERRE-W3M: resumen de sesiones del grupo del docente titular (Application canDocenteAccessGrupo + SP usp_consultar_resumen_sesiones_grupo_docente, SEC_002 -> 403). |
| `GET` | `/api/v1/docente/horarios` | ROLES | Titularidad del docente autenticado (Usuario->Docente del token): solo sus grupos, sesiones y reclamos; la DB y Application validan el grupo. |
| `GET` | `/api/v1/docente/reclamos` | ROLES | Titularidad del docente autenticado (Usuario->Docente del token): solo sus grupos, sesiones y reclamos; la DB y Application validan el grupo. |
| `GET` | `/api/v1/docente/reclamos/{id}` | ROLES | Titularidad del docente autenticado (Usuario->Docente del token): solo sus grupos, sesiones y reclamos; la DB y Application validan el grupo. |
| `PATCH` | `/api/v1/docente/reclamos/{id}` | ROLES | Titularidad del docente autenticado (Usuario->Docente del token): solo sus grupos, sesiones y reclamos; la DB y Application validan el grupo. |
| `GET` | `/api/v1/docente/resumen-grupos` | ROLES | CIERRE-W3I: totales de los grupos habilitados donde el docente autenticado es titular (SP usp_consultar_resumen_grupos_docente valida perfil DOCENTE y acota por titularidad). |
| `GET` | `/api/v1/docente/revisiones-cancelacion` | ROLES | Solo grupos donde es titular (SP usp_consultar_revisiones_cancelacion_docente_paginado; grupo ajeno = SEC_002; DEC-065). |
| `PATCH` | `/api/v1/docente/revisiones-cancelacion/{revisionId}` | ROLES | Docente titular del grupo de la revision (SP; ajena = 404). |
| `PATCH` | `/api/v1/docente/sesiones/{sesionId}/cancelar` | ROLES | Titularidad del docente autenticado (Usuario->Docente del token): solo sus grupos, sesiones y reclamos; la DB y Application validan el grupo. |
| `GET` | `/api/v1/docente/sesiones/calendario` | ROLES | ATA D7: calendario de sesiones de los grupos donde el docente autenticado es titular; el rol y el rango (CAL_001) los fuerza usp_consultar_sesiones_calendario_docente. |
| `GET` | `/api/v1/docente/sesiones/solicitudes` | ROLES | ATA D6: solicitudes de sesion extraordinaria de los grupos donde el docente autenticado es titular; el rol y la titularidad los fuerza usp_consultar_solicitudes_sesion_docente_paginado. |
| `GET` | `/api/v1/estudiantes` | ROLES | Ambito en el SP usp_consultar_directorio_estudiantes_paginado (ADMINISTRADOR institucion, COORDINADOR programas, DOCENTE grupos propios). |
| `GET` | `/api/v1/estudiantes/{estudianteId}` | ROLES | Ambito en el SP usp_consultar_directorio_estudiantes_paginado (ADMINISTRADOR institucion, COORDINADOR programas, DOCENTE grupos propios). |
| `GET` | `/api/v1/grupos/{grupoId}/asistencias` | ROLES | CULM-001 A.2-2: ambito en el SP (DOCENTE titular, COORDINADOR del programa del grupo, ADMINISTRADOR de la institucion); grupo ajeno o inexistente 403. |
| `GET` | `/api/v1/grupos/{grupoId}/estudiantes` | ROLES | CULM-001 A.2-2: ambito en el SP (DOCENTE titular, COORDINADOR del programa del grupo, ADMINISTRADOR de la institucion); grupo ajeno o inexistente 403. |
| `POST` | `/api/v1/grupos/{grupoId}/estudiantes` | ROLES | Solo el DOCENTE titular del grupo (SP: perfil DOCENTE y titularidad GRUPO, SEC_002). F-COO-004: el coordinador no matricula. |
| `POST` | `/api/v1/grupos/{grupoId}/estudiantes/{estudianteId}/reenviar-verificacion` | ROLES | Docente titular del grupo o coordinador de su programa (usp_consultar_reenvio_verificacion_correo); un estudiante ajeno recibe 404. |
| `GET` | `/api/v1/grupos/{grupoId}/estudiantes/busqueda` | ROLES | DEC-027: solo el docente titular del grupo; documento exacto y datos mínimos (usp_buscar_estudiante_por_documento_grupo). |
| `DELETE` | `/api/v1/grupos/{grupoId}/matricula-qr` | ROLES | Docente titular del grupo (Application + SP: RBAC DOCENTE y titularidad); el token solo viaja en la respuesta y en el SSE del titular. |
| `POST` | `/api/v1/grupos/{grupoId}/matricula-qr` | ROLES | Docente titular del grupo (Application + SP: RBAC DOCENTE y titularidad); el token solo viaja en la respuesta y en el SSE del titular. |
| `POST` | `/api/v1/grupos/{grupoId}/matricula-qr/rotacion` | ROLES | Docente titular del grupo (Application + SP: RBAC DOCENTE y titularidad); el token solo viaja en la respuesta y en el SSE del titular. |
| `GET` | `/api/v1/grupos/{grupoId}/programas` | ROLES | CULM-001 B2NM: titular del grupo o coordinador/decano con ambito sobre algun programa del grupo; lo fuerza usp_consultar_programas_grupo. |
| `GET` | `/api/v1/grupos/{grupoId}/reportes/asistencia-excel` | ROLES | DOCENTE solo grupos propios, COORDINADOR solo de su programa (Application + SP). |
| `GET` | `/api/v1/jornadas-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/modalidades-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/realtime/stream` | AUTHENTICATED | Ambito al suscribirse (SP): docente titular, estudiante con matricula activa, coordinador o decano con ambito sobre el grupo, administrador de la institucion; entrega por tipo segun RealtimeAudienciaPolicy. |
| `GET` | `/api/v1/realtime/stream/usuario` | AUTHENTICATED | Canal del propio usuario autenticado (REDIS-001, TD-084): eventos donde es destinatario y solicitudes de sesion de grupos con titularidad o ambito (SP de audiencia por grupo); sin parametros de otro usuario. |
| `POST` | `/api/v1/sesiones` | ROLES | — |
| `GET` | `/api/v1/sesiones/{sesionId}` | AUTHENTICATED | Docente titular, estudiante matriculado, coordinador del programa o decano de la facultad del grupo de la sesion (Application, InstitutionalScopePort); cualquier otro solicitante recibe 403. |
| `PATCH` | `/api/v1/sesiones/{sesionId}` | ROLES | Docente titular del grupo/sesion: validado en Application (InstitutionalScopePort). |
| `PUT` | `/api/v1/sesiones/{sesionId}` | ROLES | Docente titular del grupo/sesion: validado en Application (InstitutionalScopePort). |
| `GET` | `/api/v1/sesiones/{sesionId}/registros/paginados` | ROLES | PAG-SERVIDOR lote 6: docente titular de la sesion (Application + SP: RBAC DOCENTE y titularidad). |
| `GET` | `/api/v1/sesiones/{sesionId}/tomas` | ROLES | CULM-001 B.2: docente titular de la sesion (Application + SP: RBAC DOCENTE y titularidad). |
| `POST` | `/api/v1/sesiones/{sesionId}/tomas` | ROLES | CULM-001 B.2: docente titular de la sesion (Application + SP: RBAC DOCENTE y titularidad). |
| `GET` | `/api/v1/sesiones/{sesionId}/tomas/resumen` | ROLES | Puntos de control: docente titular de la sesion (Application + SP: RBAC DOCENTE y titularidad). |
| `GET` | `/api/v1/sesiones/{sesionId}/tomas/resumen/paginado` | ROLES | PAG-SERVIDOR lote 6: docente titular de la sesion (Application + SP: RBAC DOCENTE y titularidad). |
| `POST` | `/api/v1/sesiones/cierres` | ROLES | Docente titular del grupo/sesion: validado en Application (InstitutionalScopePort). |
| `POST` | `/api/v1/sesiones/consultas` | ROLES | Docente titular del grupo/sesion: validado en Application (InstitutionalScopePort). |
| `GET` | `/api/v1/sesiones/grupo/{grupoId}` | ROLES | Docente titular del grupo/sesion: validado en Application (InstitutionalScopePort). |
| `POST` | `/api/v1/sesiones/grupo/{grupoId}/generacion` | ROLES | Docente titular del grupo/sesion: validado en Application (InstitutionalScopePort). |
| `GET` | `/api/v1/tipos-identificacion` | AUTHENTICATED | — |
| `GET` | `/api/v1/tipos-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/tomas/{tomaId}/asistencias` | ROLES | CULM-001 B.2: docente titular de la sesion de la toma (Application + SP). |
| `POST` | `/api/v1/tomas/{tomaId}/asistencias` | ROLES | CULM-001 B.2: docente titular de la sesion de la toma (Application + SP). |
| `GET` | `/api/v1/tomas/{tomaId}/asistencias/filtradas` | ROLES | PAG-SERVIDOR lote 6: docente titular de la sesion de la toma (Application + SP). |
| `POST` | `/api/v1/tomas/{tomaId}/asistencias/masivas` | ROLES | PAG-SERVIDOR lote 6: docente titular de la sesion de la toma; ventana de la sesion en el SP. |
| `POST` | `/api/v1/tomas/{tomaId}/cierre` | ROLES | CULM-001 B.2: docente titular de la sesion de la toma (Application + SP). |
| `GET` | `/api/v1/tomas/{tomaId}/faltantes` | ROLES | CULM-001 B.2: docente titular de la sesion de la toma (Application + SP). |
| `DELETE` | `/api/v1/tomas/{tomaId}/qr` | ROLES | CULM-001 B.2: docente titular de la sesion de la toma (Application + SP). |
| `POST` | `/api/v1/tomas/{tomaId}/qr` | ROLES | CULM-001 B.2: docente titular de la sesion de la toma; el token solo viaja en la respuesta y en el SSE del titular. |
| `POST` | `/api/v1/tomas/{tomaId}/qr/rotacion` | ROLES | CULM-001 B.2: docente titular de la sesion de la toma; el token solo viaja en la respuesta y en el SSE del titular. |
| `GET` | `/api/v1/usuarios/perfil` | AUTHENTICATED | Solo el perfil del usuario autenticado; el procedimiento almacenado lee el ejecutor. |
| `POST` | `/api/v2/sesiones` | ROLES | — |
| `GET` | `/api/v2/sesiones/{sesionId}` | ROLES | Docente titular del grupo/sesion: validado en Application (InstitutionalScopePort) y en usp_*_sesion_v2. |
| `PATCH` | `/api/v2/sesiones/{sesionId}` | ROLES | Docente titular del grupo/sesion: validado en Application (InstitutionalScopePort) y en usp_*_sesion_v2. |
| `GET` | `/api/v2/sesiones/grupo/{grupoId}` | ROLES | Docente titular del grupo/sesion: validado en Application (InstitutionalScopePort) y en usp_*_sesion_v2. |

### Rol: ESTUDIANTE (29)

| Método | Ruta | Tipo de Acceso | Ámbito / Ownership |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/archivos/{fileId}` | AUTHENTICATED | Propietario del soporte: un no propietario recibe 404 (resuelto en Application). |
| `POST` | `/api/v1/archivos/subir` | ROLES | Propietario del soporte: un no propietario recibe 404 (resuelto en Application). |
| `POST` | `/api/v1/asistencias/revisiones` | ROLES | Docente titular del grupo de la sesion; el estudiante solo sus propias asistencias/revisiones. |
| `GET` | `/api/v1/auth/me` | AUTHENTICATED | — |
| `GET` | `/api/v1/categorias-justificacion` | AUTHENTICATED | HU005/HU016: catalogo base de solo consulta (motivos para justificar una inasistencia); sin datos personales. |
| `GET` | `/api/v1/configuracion/identidad` | AUTHENTICATED | HU159: indica si la correccion del documento esta habilitada (parametro IDENTIDAD.PERMITIR_CORREGIR_DOCUMENTO); sin datos personales. |
| `GET` | `/api/v1/configuracion/reclamos` | ROLES | CULM-001 D.2 (HU015): configuración institucional del formulario de reclamos (tope de soportes, tamaño y tipos de archivo, límite de subidas, días del plazo); sin datos personales, el procedimiento almacenado valida el rol. |
| `GET` | `/api/v1/estudiante/alertas` | ROLES | Solo las alertas de las matriculas del estudiante autenticado (SP). |
| `POST` | `/api/v1/estudiante/asistencia-qr` | ROLES | CULM-001 B.2: solo el estudiante autenticado; exige red del campus, interruptor y limites por IP (solo intentos rechazados), por token y por estudiante; matricula activa en el grupo de la toma (SP). |
| `GET` | `/api/v1/estudiante/faltas-reclamables` | ROLES | ATA D10: tomas en falta reclamables del estudiante autenticado (sesiones avisadas, sin reclamo, plazo vigente, matricula inscrita); el rol y la pagina los fuerza usp_consultar_faltas_reclamables_estudiante. |
| `GET` | `/api/v1/estudiante/horarios` | ROLES | Solo datos del estudiante autenticado (Usuario->Estudiante del token). |
| `GET` | `/api/v1/estudiante/materias` | ROLES | Solo datos del estudiante autenticado (Usuario->Estudiante del token). |
| `GET` | `/api/v1/estudiante/materias/{materiaId}/sesiones` | ROLES | Solo la matricula inscrita del estudiante autenticado: el SP usp_consultar_sesiones_materia_estudiante resuelve el ambito, pagina (pagina y tamano opcionales) y entrega la fecha limite de justificacion (CULM-001 D.1). |
| `GET` | `/api/v1/estudiante/materias/paginadas` | ROLES | PAG-SERVIDOR lote 1: pagina de las materias del estudiante autenticado (Application findEstudianteIdByUsuario + SP usp_consultar_materias_estudiante_paginado, perfil ES). |
| `GET` | `/api/v1/estudiante/materias/resumen` | ROLES | Solo datos del estudiante autenticado: el SP usp_consultar_resumen_materias_estudiante valida el perfil y calcula los indicadores sobre las mismas matriculas inscritas del listado (CIERRE-W2B). |
| `POST` | `/api/v1/estudiante/matricula-qr/validar` | ROLES | Solo el estudiante autenticado: devuelve los datos minimos del curso y los programas comunes entre sus programas (EstudiantePrograma) y los del grupo (usp_validar_token_matricula_publico con @idUsuarioEjecutor); no escribe. |
| `POST` | `/api/v1/estudiante/matricular-grupo` | ROLES | Solo datos del estudiante autenticado (Usuario->Estudiante del token). |
| `GET` | `/api/v1/estudiante/plan-estudio` | ROLES | HU018: solo los planes activos de los programas del estudiante autenticado (EstudiantePrograma); el ámbito lo fuerza usp_consultar_plan_estudio_estudiante. |
| `GET` | `/api/v1/estudiante/reclamos` | ROLES | Solo datos del estudiante autenticado (Usuario->Estudiante del token). |
| `DELETE` | `/api/v1/estudiante/reclamos/{id}` | ROLES | CULM-001 A.2-7: solo el reclamo propio y pendiente del estudiante autenticado (usp_retirar_solicitud_revision_asistencia: REV_006 404, REV_007 409). |
| `GET` | `/api/v1/estudiante/sesiones/calendario` | ROLES | ATA D7: calendario de sesiones de los grupos con matricula inscrita del estudiante autenticado; el rol y el rango (CAL_001) los fuerza usp_consultar_sesiones_calendario_estudiante. |
| `GET` | `/api/v1/jornadas-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/modalidades-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/realtime/stream` | AUTHENTICATED | Ambito al suscribirse (SP): docente titular, estudiante con matricula activa, coordinador o decano con ambito sobre el grupo, administrador de la institucion; entrega por tipo segun RealtimeAudienciaPolicy. |
| `GET` | `/api/v1/realtime/stream/usuario` | AUTHENTICATED | Canal del propio usuario autenticado (REDIS-001, TD-084): eventos donde es destinatario y solicitudes de sesion de grupos con titularidad o ambito (SP de audiencia por grupo); sin parametros de otro usuario. |
| `GET` | `/api/v1/sesiones/{sesionId}` | AUTHENTICATED | Docente titular, estudiante matriculado, coordinador del programa o decano de la facultad del grupo de la sesion (Application, InstitutionalScopePort); cualquier otro solicitante recibe 403. |
| `GET` | `/api/v1/tipos-identificacion` | AUTHENTICATED | — |
| `GET` | `/api/v1/tipos-programa` | AUTHENTICATED | — |
| `GET` | `/api/v1/usuarios/perfil` | AUTHENTICATED | Solo el perfil del usuario autenticado; el procedimiento almacenado lee el ejecutor. |

## Endpoints Exentos del PEP (Públicos / Integración)

| Método | Ruta | Motivo / Justificación |
| :--- | :--- | :--- |
| `POST` | `/api/v1/internal/azure-events` | Webhook de Azure Event Grid: autenticado por AzureEventGridAuthFilter (aeg-sas-token), fuera del PEP. |
| `POST` | `/api/v1/public/matricula-qr/registro` | HU176B: alta publica y matricula por QR/PIN; la credencial es el token/PIN rotativo. Exige red del campus, interruptor, correo institucional y limite de intentos por IP. No devuelve token de sesion. |
| `POST` | `/api/v1/public/matricula-qr/validar` | HU176B: validacion publica de la matricula por QR/PIN; la credencial es el token/PIN rotativo (SHA-256 en BD, vigencia por parametros). Exige red del campus, interruptor y limite de intentos por IP (MatriculaQrRateLimitFilter); responde solo los datos minimos del curso y un error generico MQR_001 para cualquier token invalido. |
| `GET` | `/api/v1/public/mensajes-interfaz/{codigo}` | INT-003 (MessageUcoLab 0.3.0, paso 12): textos de la interfaz para la SPA, tambien antes del login. Solo lectura; responde unicamente codigos UI### del catalogo de mensajes (cualquier otro codigo responde 404 GEN_001, igual que uno inexistente) y tiene limite de peticiones por IP (MensajesInterfazRateLimitFilter). Sin datos personales. |
| `POST` | `/api/v1/public/verificar-correo` | IDENT-001: verificacion publica del correo; la credencial es el token de un solo uso del enlace (SHA-256 en BD, vigencia por parametro) y la ruta tiene limite de intentos por IP (VerificacionCorreoRateLimitFilter). Los errores no llevan datos personales; solo la activacion exitosa con un token valido devuelve correoAcceso (H-55), el correo con el que inicia sesion su titular. |
| `POST` | `/api/v1/public/verificar-correo/estado` | H-27: consulta si el enlace de verificacion o activacion sigue vigente sin consumir el token; misma credencial (token de un solo uso) y mismo limite de intentos por IP que la verificacion. Un token invalido, vencido, usado o mal formado responde igual; sin datos personales. |

