# Plan de pruebas E2E manuales asistidas — Sistema de Gestión de Asistencia UCO

> Fecha de planificación: 2026-11-30 (lunes). Entorno: laboratorio local, SPA `http://localhost:4200`, login por Keycloak (Security Baseline), clave común de laboratorio (`AGENTS.md` §7, no se escribe aquí).
> Datos: conjunto "variado" de `GestioAsistenciaDB/scripts/datos-prueba` (73 usuarios, cargado el 2026-11-15). Catálogo: `HU-CATALOG.md` (175 HU: 144 certificadas, 29 descartadas, 1 en Fase 3 de frontend, 1 pendiente).
> Este documento es autosuficiente: los agentes no necesitan releer las fuentes.

---

## 1. Resumen y convenciones

### 1.1 Fases y ejecutores

| Fase | Quién | Cómo | Objetivo |
| :--- | :--- | :--- | :--- |
| 1 | 5 subagentes en PARALELO (ADMIN, DECANO, COORDINADOR, DOCENTE, ESTUDIANTE), un Chrome aislado cada uno | Cada uno recorre todas las pantallas de su rol, casos negativos y casos borde. Escribe solo en los recursos de la sección 2 | Cobertura por pantalla y por rol |
| 2 | Orquestador, en SECUENCIA (F-01 a F-14) | Varias sesiones/roles por flujo; revisa la bandeja Gmail de pruebas (todo el correo se redirige a una sola cuenta) | Flujos que cruzan roles, tiempo real, correos |
| 3 | Orquestador/administrador con componentes externos levantados aparte | Mensajes (MessageUcoLab, `/app/admin/mensajes`) y Parámetros (Catálogo, `/app/admin/configuracion/parametros`) | Administración de mensajes y parámetros |

### 1.2 IDs, severidad y evidencia

- **ID de caso:** Fase 1 `R-<ROL>-NN` (ROL = ADM, DEC, COO, DOC, EST); Fase 2 `F-NN`; Fase 3 `F3-NN`.
- **Severidad del hallazgo:** **Bloqueante** (impide un flujo central, fuga de datos entre ámbitos, edición de asistencia por quien no es docente titular, pérdida de datos, 5xx), **Alta** (regla de negocio incumplida, mensaje/cifra incorrecta que afecta una decisión, correo que no llega), **Media** (validación faltante, UX que confunde, texto sin pulir), **Baja** (estético, ortografía).
- **Evidencia por caso:** una captura al terminar (nombre `<ID>-ok.png` o `<ID>-fallo.png`), URL final, texto de mensajes de error literal, consola/red solo si hay fallo (HTTP >= 400 inesperado, error de consola). En casos con correo: asunto, destinatario real simulado, hora. Guardar en `docs/pruebas-e2e-2026-11-30/evidencia/<rol|fase2|fase3>/`. Bitácora en `bitacora.log` del rol (helper `harness/lab.mjs`: `login`, `captura`, `registrar`).
- **Resultado por caso:** OK / FALLA(severidad) / BLOQUEADO / N-A, con una línea de causa.
- **Reglas de ejecución:** (a) no usar `networkidle` (el SSE deja la red abierta); (b) prohibido editar tests o datos por SQL durante la campaña; (c) los casos "Escribe: sí" se ejecutan solo con los usuarios y recursos asignados en la sección 2; (d) si un caso falla, anotar y continuar; (e) no recargar la página para verificar tiempo real; (f) las rutas siempre bajo `/app/...`; (g) todo texto mostrado debe venir del backend/catálogo (sin códigos tipo `UI_...`, `TOM_004` ni "undefined"/"NaN" visibles).
- **Login:** por correo (o `uco-administrador`, `uco-decano`, `uco-coordinador`, `uco-docente`, `uco-estudiante`). Cada cuenta tiene un solo agente; no compartir sesión entre agentes.

### 1.3 Reglas de negocio que se verifican de forma transversal

1. La asistencia la registra y modifica **solo el docente titular**; coordinador y decano son 100 % lectura/auditoría (no debe existir ningún control de edición de asistencia para ellos; la API responde 403).
2. Alcance: docente = sus grupos; coordinador = grupos/materias/docentes/estudiantes de su programa; decano = su facultad; ruta o id ajeno = 403 o lista vacía, nunca datos ajenos. Un grupo de asignatura compartida lo gestiona solo el coordinador del programa responsable (DEC-077).
3. Matrícula solo por QR/PIN del docente (HU176B, ruta pública `/matricula/qr`, `/matricula/pin`) o manual por el docente (HU050). No hay sincronización externa ni oferta de grupos para el estudiante (HU008 descartada).
4. Auto-registro por QR/PIN (`/app/asistencia/qr`, `/app/asistencia/pin`) exige red Wi-Fi/segmento del campus y el QR/PIN rota (TTL 60 s) sin polling.
5. Resolución de excusas del docente es definitiva en la plataforma; el rechazo se apela fuera del sistema.
6. Regla del 20 %: denominador = horas de TODAS las sesiones del período (excluye canceladas y solicitudes no aprobadas); riesgo >= 15 %, pérdida >= 20 %. Alerta al estudiante; decisión del docente (mantener / proponer cancelación) → resolución del coordinador del programa (excluido quien propuso) → si no hay coordinador competente, escala al decano; el cierre masivo del período aplica la cancelación (`CI`). (La decisión DEC-065 indica que el coordinador cierra; el decano ve la bandeja `/app/decano/revisiones-cancelacion` por escalamiento y auditoría: ver ambigüedad A-3.)
7. Toma de asistencia: varias tomas por sesión, "Nueva toma" cierra la anterior (quien no tiene marca queda con falta), editable hasta el fin de la sesión; al cerrar la ventana quedan cerradas y solo cambia por reclamo.
8. Tiempo real por SSE; prohibido el polling: los contadores del menú y listas cambian sin recargar.
9. Mensajes (`mensajeUsuario`) vienen del backend; el frontend no traduce ni parsea errores.

### 1.4 Mapa de menús por rol (rutas reales)

| Rol | Menú (ruta) |
| :--- | :--- |
| Todos | Panel Principal `/app/dashboard`; Perfil `/app/perfil` |
| Administrador | Personas `/app/admin/personas/{estudiantes,docentes,decanos,asignaturas}`; Organigrama `/app/admin/estructura/{facultades,instituciones}`; Configuración `/app/admin/configuracion/{parametros,catalogos,estados,festivos,correo,areas,periodos}`; Auditoría `/app/admin/sistema/auditoria`; Cierre masivo `/app/admin/sistema/cierre-masivo`; Indicadores `/app/admin/indicadores`; Seguridad UCO `/app/admin/seguridad` y Mensajes `/app/admin/mensajes` (componentes externos); rutas sueltas `/app/admin/periodos`, `/app/admin/estados` |
| Decano | Mi Facultad `/app/decano/mi-facultad/{programas,coordinadores,areas}`; Seguimiento `/app/decano/seguimiento/{indicadores,comparativa,aforo,consolidado,cronograma}`; Directorio `/app/decano/directorio/{docentes,estudiantes,asignaturas,grupos}`; Períodos `/app/decano/periodos`; Revisiones de Cancelación `/app/decano/revisiones-cancelacion`; detalle `/app/decano/grupos/:grupoId`, `/app/decano/programas/:planId`; sin ámbito `/app/decano/sin-facultad` |
| Coordinador | Asistencia `/app/coordinador/asistencia`; Indicadores `/app/coordinador/indicadores`; Solicitudes de sesión `/app/coordinador/solicitudes-sesion`; Programa `/app/coordinador/programa/{grupos,materias,docentes,periodos}`; Planes de Estudio `/app/coordinador/planes-estudio` (+`/nuevo`, `/:planId/editar`, `/:planId/malla`, `/:planId/asignaturas/nueva`, `/:planId/asignaturas/:asignaturaId/editar`); Estudiantes del Programa `/app/coordinador/estudiantes`; Revisiones de Cancelación `/app/coordinador/revisiones-cancelacion`; sin ámbito `/app/coordinador/sin-programa` |
| Docente | Mis Grupos `/app/docente/grupos` (hub por grupo: Planilla, Sesiones, Matrícula/Padrón, Decisiones); Tomar Asistencia `/app/asistencia`; Solicitudes de sesión `/app/docente/solicitudes-sesion`; Justificaciones `/app/docente/reclamos`; Mis Horarios `/app/docente/horarios` |
| Estudiante | Mis Materias `/app/estudiante/mis-materias/{materias,horarios,plan}`; Mis Reclamos `/app/estudiante/reclamos`; Mis Alertas `/app/estudiante/alertas`; auto-registro `/app/asistencia/qr`, `/app/asistencia/pin`; públicas `/matricula/qr?t=…`, `/matricula/pin`, `/verificar-correo`, `/activar-cuenta` |
| Comunes | `/app/acceso-denegado` (403), página 404 |

---

## 2. Mapa de datos (aislamiento de Fase 1)

### 2.1 Escritura en Fase 1 (un agente por recurso)

| Rol | Cuenta(s) con escritura | Recursos que puede crear/modificar/borrar | Cuentas de solo lectura / negativas |
| :--- | :--- | :--- | :--- |
| ADMIN | `uco-administrador` | Facultad nueva "Facultad E2E Admin" (sin decano; crear/editar/inactivar), tipos de documento/catálogos y estados de prueba, 1 festivo de 2027, 1 parámetro editable NO del grupo ASISTENCIA/ALERTA (restaurar), período nuevo "2027-2 E2E" (crear/editar/receso/eliminar; NO tocar 2026-1, 2026-2 ni 2027-1), corrección de identidad de `marcela.duque` (HU159) | Todo lo demás solo se consulta. NO ejecutar cierre masivo (reservado F-13); NO crear personas con identidad/correo (F-06, F-07) |
| DECANO | `paula.zuluaga` (Facultad de Ciencias de la Salud, sin programas) | "Programa E2E Salud" (crear, modificar modalidad/jornada, alternar estado) | `decano.ingenieria` (`uco-decano`), `luz.cardona`, `hernan.valencia`: solo lectura; `andres.ospina` (sin facultad): negativo. NO crear coordinadores (F-06) |
| COORDINADOR | `lina.agudelo` (Psicología) | "Plan E2E 2027" (crear/editar/activar/inactivar), semestres y asignatura nueva "Asignatura E2E" en ese plan, edición de créditos/horas, grupo nuevo "Psicometría G2" (docente `fernando.rios`, período 2026-2) con horario sin cruces | `coordinador.sistemas` (`uco-coordinador`), `carlos.jaramillo`, `juan.henao`, `sandra.ocampo`, `ricardo.betancur`, `diana.londono` (doble rol): solo lectura; `mauricio.quintero`, `claudia.montoya` (sin programa) y `esteban.rendon` (inactivo): negativos. Reservados F-04/F-05: solicitudes de sesión y revisiones |
| DOCENTE | `adriana.vargas` (Estadística General G1, Investigación de Operaciones G1, Gestión de la Calidad G1) | Aforo/observaciones (HU044) de esos grupos; retiro de `emilio.bedoya` en Gestión de la Calidad G1 (HU051); apertura/cierre de ventana de matrícula QR de un grupo suyo (sin matricular a nadie); toma de asistencia si hoy hay sesión en ventana (EST-1 lun 11-13, GCA-1 lun 16-18) | `uco-docente`/`maria.rostagno` (grupos Desarrollo Web G1, Programación I G1/G2, Arquitectura de Software G1), `julian.hoyos` y `fernando.rios` (sin grupos; este último recibe el grupo nuevo del coordinador), `liliana.mejia` (vínculo inactivo), `alejandro.cardenas`, `felipe.castano`, otros: solo lectura. NO resolver reclamos ni decidir cancelaciones (F-03/F-04); NO crear sesiones (genera solicitud: F-01) |
| ESTUDIANTE | Ninguna escritura (solo lectura y validaciones que se rechazan) | — | `uco-estudiante` (`carlos.zapata`), `santiago.restrepo` (pérdida, revisión pendiente), `mateo.giraldo` (riesgo CAL-1), `laura.cardona` (riesgo IOP-1), `valeria.agudelo` (riesgo Psic. del Desarrollo), `camila.villa` (riesgo, dos programas), `tomas.arango` (reclamo aprobado), `sofia.ramirez` (reclamo rechazado), `juliana.arbelaez` (reclamo retirado), `kevin.londono` (cancelado por inasistencia), `isabella.montoya` (retirada de Álgebra Lineal), `alejandro.pineda` (2026-1 en CI al cierre), `miguel.rojas` (sin grupos), `jeronimo.castano` (correo sin verificar), `carlos.zapata`/`sara.henao`/`daniela.rios` (excusas) |

### 2.2 Reservado para Fase 2 (NO tocar en Fase 1)

| Reserva | Recurso | Usado en |
| :--- | :--- | :--- |
| Docente `maria.rostagno` (uco-docente) + grupo Programación I G1/G2 y estudiantes `samuel.ochoa`, `mariana.echeverri` (reclamo pendiente en PRG-2) | Solicitud de sesión extraordinaria, toma manual y por QR/PIN, aviso de falta, reclamo con adjunto | F-01, F-02, F-03, F-10, F-11 |
| Reclamos pendientes sembrados: Mariana (Programación I, docente María Rostagno), Juan José (Fund. de Programación, `sebastian.toro`), Luisa (Contabilidad Financiera, `hugo.serna`) | Resolución del docente | F-03 |
| Revisiones de cancelación: Santiago (Bases de Datos, propuesta por `felipe.castano`, pendiente de `coordinador.sistemas`), Brayan (Ética y Humanismo G2, pendiente del docente `alejandro.cardenas`, coordinadora `sandra.ocampo`), Kevin (Cálculo G3, ya aprobada por `diana.londono`) | Decisión docente → coordinador (→ decano) | F-04 |
| Solicitudes de sesión sembradas: Programación I G1 (`maria.rostagno`) y Cálculo Diferencial G3 (`gloria.marin`), pendientes de `coordinador.sistemas` (las fechas 20/21-nov pueden estar vencidas, ver A-4) | Aprobar/rechazar | F-01 |
| Matrícula por QR/PIN y manual | Grupo "Programación I G2" (`maria.rostagno`) y "Fundamentos de Programación G1" (`sebastian.toro`, cupo 25) | F-05 |
| Alta de identidades (decano, coordinador, docente, estudiante) | Facultad "E2E Alta" y programa "E2E Alta", personas `e2e.*@` con correo del buzón de pruebas | F-06, F-07 |
| `andres.ospina` (decano sin facultad), `mauricio.quintero` (coordinador sin programa), `esteban.rendon` (coordinador inactivo) | Asignación/reasignación e inactivación | F-06 |
| Período 2026-1 (grupos H-*, `alejandro.pineda` supera 20 %) | Cierre masivo | F-13 (último) |
| Receso académico (día futuro de 2026-2) | HU179/HU180 | F-09 |

### 2.3 Lecturas que pueden solaparse en Fase 1
Cualquier rol puede consultar cualquier dato dentro de su ámbito. Los agentes de lectura no deben pulsar acciones de escritura sobre recursos reservados (botones "Decidir", "Aprobar", "Resolver", "Guardar", "Cierre masivo") aunque estén visibles; si el caso exige verlos, abrir y cancelar el diálogo.

---

## 3. Fase 1 — Pruebas por rol

Formato de caso: **ID | HU | Usuario | Ruta | Pasos | Esperado | Escribe**.

### 3.1 ADMINISTRADOR (`uco-administrador`) — 26 casos

| ID | HU | Ruta | Pasos | Esperado | Escribe |
| :--- | :--- | :--- | :--- | :--- | :--- |
| R-ADM-01 | HU133, 137, 138, 139 | `/app/dashboard` | Entrar · leer tarjetas (facultades activas, decanos en ejercicio, KPI global) · comparar con Organigrama | Estado de carga y luego cifras; "Facultades activas" cuenta también las sin decano (4 + la de E2E si ya existe); nunca 0 inventado | no |
| R-ADM-02 | HU006 | `/app/perfil` | Abrir perfil · revisar nombre, correo, documento, rol | Datos del administrador (Gabriel Esteban Vélez Uribe, admin.institucional@uco.edu.co); sin campos de otros usuarios | no |
| R-ADM-03 | HU107, 109, 119 | `/app/admin/estructura/facultades` | Listar · abrir organigrama/árbol Facultad→Programa→Plan · buscar | 4 facultades (Ingeniería, Ciencias Económicas y Administrativas, Ciencias Sociales, Ciencias de la Salud); la de Salud sin programas; Sociales con Psicología | no |
| R-ADM-04 | HU116 | Facultades > Nueva | Crear "Facultad E2E Admin" sin decano · intentar guardar con nombre vacío, con HTML (`<b>x</b>`) y con >50 caracteres | Alta sin decano OK; vacío rechazado con mensaje; HTML saneado/rechazado; no se trunca en silencio | sí |
| R-ADM-05 | HU110, 111 | Facultades | Editar nombre/atributos de la facultad E2E · alternar activo/inactivo · volver a activar | Cambios persisten tras recargar; estado visible; no afecta a las 4 reales | sí |
| R-ADM-06 | HU117, 117-B | Personas > Decanos | Abrir "nombrar decano existente" · buscar por nombre parcial y paginar · NO confirmar (cancelar) | Búsqueda por servidor con total real; sin lista simulada; no pide contraseña (activación por enlace) | no |
| R-ADM-07 | HU137, 128 | `/app/admin/personas/decanos` | Listar 5 decanos · ver facultad de cada uno | Jorge Restrepo (Ingeniería), Luz Cardona, Hernán Valencia, Paula Zuluaga y Andrés Ospina "Sin facultad (reemplazo)" | no |
| R-ADM-08 | HU135, 158, 157 | Personas > Estudiantes | Listar (42) · buscar por nombre, correo y documento · paginar · abrir ficha de `santiago.restrepo` | Total correcto, filtro por servidor, ficha con historial por grupo y porcentaje; `jeronimo.castano` y `lorena.taborda` marcados "correo sin verificar" | no |
| R-ADM-09 | HU159 | Estudiantes | Corregir identidad de `marcela.duque` (cambiar segundo apellido y revertir) · intentar documento duplicado de otro estudiante · campo obligatorio vacío | Cambio persiste y se audita; duplicado y vacío rechazados con mensaje del backend | sí |
| R-ADM-10 | HU136 | Personas > Docentes | Listar docentes · buscar `julian.hoyos` y `liliana.mejia` · filtrar por programa | Por defecto solo vínculos activos (Liliana, vínculo inactivo, no aparece salvo filtro); 16 docentes/15 vínculos activos coherentes; docente con varios programas se cuenta una vez | no |
| R-ADM-11 | HU143, 147 | Personas > Asignaturas | Buscar "Ética", "Cálculo" · ver programas por asignatura · componentes de formación | 22 asignaturas; las 9 compartidas muestran varios programas; componentes consultables (alta/edición de componentes descartada) | no |
| R-ADM-12 | HU163 | Estructura > Instituciones | Listar instituciones | Solo consulta (alta/edición/alternar descartadas): no hay botones de crear/editar | no |
| R-ADM-13 | HU168 | Configuración > Parámetros | Listar por grupo · editar un parámetro editable de otro grupo distinto de ASISTENCIA/ALERTA con valor válido · valor inválido (texto en numérico, negativo) · restaurar el original | Válido persiste y se audita; inválido rechazado con mensaje; parámetros no editables sin acción; no cambiar `MARGEN_RETARDO_MINUTOS` ni umbrales de alerta | sí |
| R-ADM-14 | HU153, 154 | Configuración > Catálogos | Ver tipos de documento y tipos de programa · crear un tipo de prueba · duplicado · editar · inactivar | Alta OK; duplicado rechazado; el tipo inactivo no se ofrece en formularios | sí |
| R-ADM-15 | HU155 | Configuración > Estados (y `/app/admin/estados`) | Listar estados del sistema por dominio · intentar editar un estado en uso | Consulta correcta; modificar uno en uso se rechaza con mensaje | sí (solo el de prueba, si existe) |
| R-ADM-16 | — | Configuración > Festivos | Ver festivos 2026-2027 · crear festivo de prueba en fecha de 2027 · duplicado en la misma fecha · eliminarlo | Festivos nacionales cargados; alta/baja OK; duplicado rechazado; no afecta sesiones 2026-2 | sí |
| R-ADM-17 | — | Configuración > Correo y notificaciones | Abrir · ver estado de salida de correo, cola, plantillas | Pantalla carga sin error; no mostrar secretos SMTP en claro; sin envío real | no |
| R-ADM-18 | HU150 | Configuración > Áreas | Listar áreas de conocimiento (8) | Solo consulta (crear/modificar descartadas) | no |
| R-ADM-19 | HU096, 097, 098, 142 | Configuración > Períodos (y `/app/admin/periodos`) | Ver 2026-1, 2026-2, 2027-1 con estado · crear "2027-2 E2E" · fecha fin anterior a inicio · solape con otro período · editar fechas · eliminar el de prueba · intentar eliminar 2026-2 (tiene grupos) | Estados planeación/activo/cerrado coherentes con las fechas; validaciones con mensaje; eliminar con grupos rechazado; eliminar el vacío OK | sí |
| R-ADM-20 | HU179, 180 | Períodos > Receso del período "2027-2 E2E" | Agregar receso de 3 días · receso fuera del período · receso duplicado/solapado · quitar | Receso válido se guarda; fuera de rango y solapado rechazados | sí |
| R-ADM-21 | HU172 | `/app/admin/sistema/auditoria` | Filtrar por fecha (máx. 90 días), usuario y acción · ver las mutaciones de R-ADM-04/05/09/13/14/16/19 | Cada escritura anterior aparece con usuario, hora y correlación; rango >90 días rechazado con mensaje | no |
| R-ADM-22 | HU174 | `/app/admin/sistema/cierre-masivo` | Ver historial · intentar ejecutar SIN elegir período · abrir el diálogo con un período y CANCELAR | Sin período: mensaje de período requerido y nada se cierra; el historial se lista; no se ejecuta ninguno | no |
| R-ADM-23 | HU133–139 | `/app/admin/indicadores` | Revisar KPI, tendencias, comparativa por facultad, ratio de sesiones con asistencia | Cifras coherentes con los datos (Alejandro Pineda y Santiago superan 20 %); sin NaN; estado vacío correcto | no |
| R-ADM-24 | — | `/app/admin/seguridad` | Abrir Seguridad UCO | Carga el componente externo o muestra aviso claro de no disponible; la entrada de menú no desaparece tras hacer clic | no |
| R-ADM-25 | — (rutas ajenas) | `/app/docente/grupos`, `/app/coordinador/asistencia`, `/app/decano/mi-facultad`, `/app/estudiante/alertas`, `/app/asistencia` | Escribir cada URL | Todas llevan a `/app/acceso-denegado` con el aviso de permisos; ninguna pantalla ajena se carga | no |
| R-ADM-26 | — | Sesión | Cerrar sesión · botón Atrás · reabrir `/app/admin/personas/estudiantes` | Sesión terminada (token solo en memoria); la ruta protegida redirige a login; no hay tokens en `localStorage`/`sessionStorage` | no |

### 3.2 DECANO

Cuentas: `paula.zuluaga` (escribe, facultad de Ciencias de la Salud, sin programas), `decano.ingenieria`/`uco-decano` (Ingeniería: Sistemas, Industrial, TDS), `luz.cardona` (Económicas y Administrativas), `hernan.valencia` (Sociales: Psicología, coordinador inactivo `esteban.rendon`), `andres.ospina` (sin facultad). — 21 casos.

| ID | HU | Usuario / ruta | Pasos | Esperado | Escribe |
| :--- | :--- | :--- | :--- | :--- | :--- |
| R-DEC-01 | HU102, 106, 133 | `uco-decano` `/app/dashboard` | Revisar tarjetas (grupos en curso, docentes de facultad, coordinadores asignados) | Cifras del servidor; docentes contados una vez aunque tengan varios programas; período vigente 2026-2 visible | no |
| R-DEC-02 | HU006 | `/app/perfil` | Ver perfil de Jorge Iván Restrepo Gil y su facultad | Datos propios; facultad Ingeniería | no |
| R-DEC-03 | HU107, 108, 112, 119 | `uco-decano` Mi facultad > Programas | Ver programas y planes, créditos, asignaturas por plan · abrir `/app/decano/programas/:planId` (malla) | 3 programas; malla por semestres; totales solo cuando todos los planes cargaron | no |
| R-DEC-04 | HU123, 124 | Mi facultad > Coordinadores | Buscar por nombre, documento, correo y programa · filtrar por estado y "sin programa" · paginar | Natalia Gómez (Sistemas), Carlos Jaramillo (Industrial), Diana Londoño (TDS), Mauricio Quintero (sin programa); ninguno de otras facultades | no |
| R-DEC-05 | HU150 | Mi facultad > Áreas | Listar áreas | Consulta de solo lectura | no |
| R-DEC-06 | HU102, 106 | Seguimiento > Indicadores | Revisar ausentismo por programa y retención · simular red lenta | Carga/estado de error con reintento; solo afirma "sin datos" tras respuesta vacía; Santiago (Sistemas) y Kevin (TDS) se reflejan en pérdida | no |
| R-DEC-07 | HU103, 139 | Seguimiento > Comparativa | Comparar inasistencia entre los 3 programas | Gráfica/tabla con datos de los 3 programas de Ingeniería únicamente | no |
| R-DEC-08 | HU144 | Seguimiento > Aforo | Revisar tasa de aforo por grupo | "Gestión de la Calidad G1" (cupo lleno) aparece al 100 %; "Fundamentos de Programación G1" y otros coherentes con matrículas | no |
| R-DEC-09 | HU133, 134, 138 | Seguimiento > Consolidado | Filtrar por período, asignatura y docente (opciones completas del ámbito) · cambiar a 2026-1 | Opciones completas de la facultad; porcentaje por fila coherente (horas del período); sin NaN | no |
| R-DEC-10 | HU145 | Seguimiento > Cronograma | Ver sesiones ejecutadas vs programadas, extraordinarias y canceladas | Solo grupos de la facultad; extraordinarias marcadas; canceladas por festivo/receso con motivo | no |
| R-DEC-11 | HU104, 105, 128 | Directorio > Estudiantes y Docentes | Buscar transversal ("Londoño", "Zapata") · filtrar docentes por programa · paginar | Solo estudiantes/docentes de la facultad; `camila.villa` (dos programas) aparece por Administración solo en Económicas | no |
| R-DEC-12 | HU143 | Directorio > Asignaturas | Buscar en la facultad | Asignaturas de los 3 programas; las compartidas (Cátedra, Ética, Constitución, Cálculo, Álgebra, Desarrollo Web) listadas | no |
| R-DEC-13 | HU144 | Directorio > Grupos y `/app/decano/grupos/:grupoId` | Listar grupos del período vigente, buscar, paginar · abrir el detalle de "Bases de Datos G1" | Lista de la facultad; detalle sin error 403 por rutas del docente; solo lectura (sin botones de editar asistencia) | no |
| R-DEC-14 | HU142 | `/app/decano/periodos` | Ver períodos 2026-1, 2026-2, 2027-1 | Solo consulta; sin crear/editar/eliminar (es del administrador) | no |
| R-DEC-15 | HU066 (decano) | `/app/decano/revisiones-cancelacion` | Abrir bandeja · ver filtros por estado · abrir detalle de la de Santiago y de Kevin | Muestra las escaladas a este decano o resueltas por él; el detalle y los porcentajes son de solo lectura; sin escalamiento sembrado puede estar vacía (ver A-3) | no |
| R-DEC-16 | HU076, 077, 078 | `paula.zuluaga` Mi facultad > Programas | Estado vacío inicial · crear "Programa E2E Salud" · nombre vacío/duplicado · modificar modalidad y jornada · inactivar y reactivar | Estado vacío correcto; alta OK; validaciones con mensaje; cambios persisten. Si el alta exige coordinador, marcar BLOQUEADO y reasignar el caso a F-06 | sí |
| R-DEC-17 | HU178 | `andres.ospina` | Entrar y recorrer menú · abrir `/app/decano/mi-facultad/programas` por URL | Llega a `/app/decano/sin-facultad` con aviso "aún sin facultad"; sin datos ni errores; rutas con ámbito de facultad redirigen/deniegan | no |
| R-DEC-18 | — (alcance) | `hernan.valencia` | Abrir directorio de estudiantes y de grupos · buscar "Zapata" (Ingeniería) · pedir `/app/decano/grupos/<id de Bases de Datos G1>` (copiar el id desde `uco-decano`) | Sociales ve solo Psicología (Valeria, Martín, Juliana, Simón, Alejandra, Miguel…); el grupo ajeno responde 403/vacío; coordinador inactivo `esteban.rendon` aparece como Inactivo | no |
| R-DEC-19 | — | `luz.cardona` | Recorrer todo el menú | Administración, Contaduría y Gerencia de Proyectos; ningún dato de Ingeniería/Sociales | no |
| R-DEC-20 | regla | Cualquier decano | Buscar control para editar o registrar asistencia en cualquier pantalla · pedir por URL `/app/asistencia`, `/app/docente/grupos`, `/app/admin/personas/decanos`, `/app/coordinador/asistencia` | No existe control de edición de asistencia; rutas de otros roles → acceso denegado | no |
| R-DEC-21 | — | Sesión | Cerrar sesión · Atrás | Sesión terminada; ruta protegida pide login | no |

### 3.3 COORDINADOR

Cuentas: `lina.agudelo` (Psicología; escribe), `coordinador.sistemas`/`uco-coordinador` (Natalia Gómez, Sistemas), `carlos.jaramillo` (Industrial), `diana.londono` (TDS y docente de Pruebas de Software), `juan.henao`, `sandra.ocampo`, `ricardo.betancur`, `mauricio.quintero` y `claudia.montoya` (sin programa), `esteban.rendon` (inactivo). — 26 casos.

| ID | HU | Usuario / ruta | Pasos | Esperado | Escribe |
| :--- | :--- | :--- | :--- | :--- | :--- |
| R-COO-01 | HU072 | `lina.agudelo` `/app/dashboard` | Revisar tarjetas (estudiantes registrados, planta docente, grupos en curso, estudiantes en riesgo) · comparar con Estudiantes del Programa | Cifras de Psicología coherentes entre pantallas; nunca 0 falso | no |
| R-COO-02 | HU006 | `/app/perfil` | Ver perfil | Datos de Lina María Agudelo Franco, programa Psicología | no |
| R-COO-03 | HU064 | Programa > Grupos | Buscar por nombre/código/asignatura · cambiar período a 2026-1 y 2026-2 · paginar | Solo grupos de Psicología (Psicología del Desarrollo G1, Psicometría G1; los compartidos aparecen como visibles pero no gestionables, ver R-COO-06) con horario semanal | no |
| R-COO-04 | HU076B, 034, 173 | Programa > Grupos > Nuevo grupo | Crear "Psicometría G2" con `fernando.rios`, período 2026-2, horario libre · repetir con horario que se cruza con otro grupo del mismo docente · código duplicado · cupo 0 o negativo | Alta OK y genera sesiones desde hoy (DEC-076); cruce y duplicado muestran el mensaje del backend y no crean; cupo inválido rechazado | sí |
| R-COO-05 | HU071, 073, 086 | Programa > Materias | Buscar y filtrar por carácter (OBL/OPT), área y componente · ver créditos e intensidad | Solo asignaturas de Psicología (Ética, Cátedra, Constitución (optativa), Estadística, Psicología del Desarrollo, Psicometría); filtros resueltos por el servidor | no |
| R-COO-06 | DEC-077 | Programa > Grupos (grupo compartido) | Intentar editar/crear grupo de "Ética y Humanismo" o "Cátedra Institucional" · ver solicitudes de sesión de esos grupos | Sin gestión: el coordinador responsable es el del primer programa de la asignatura (Sistemas); mensaje de rechazo o acciones ausentes | no |
| R-COO-07 | HU062, 063, 089, 094, 095 | Programa > Docentes | Listar docentes de Psicología · buscar por cédula/nombre · ver ficha con historial de grupos | Camilo Bedoya, Adriana Vargas, Óscar Patiño, Teresa Gallego, Alejandro Cárdenas, Fernando Ríos; ningún docente de otro programa | no |
| R-COO-08 | HU092, 093 | Programa > Docentes | Abrir edición de datos profesionales de `fernando.rios` (cancelar sin guardar) · ver inactivar/reactivar vínculo (cancelar) | Formulario carga datos; no se guarda; no se permite inactivar un vínculo con grupos activos sin aviso | no |
| R-COO-09 | HU096–098, 142 | Programa > Períodos | Ver estado de cada período · intentar crear/editar/eliminar período | Solo consulta o rechazo (crear/modificar/eliminar es del administrador, ver A-5) | no |
| R-COO-10 | HU060, 061, 067 | `/app/coordinador/asistencia` | Consolidado por cohorte, materia y docente · filtros completos · bitácora de un estudiante | Datos de Psicología; porcentajes sobre horas del período; Valeria (Psicología del Desarrollo) en riesgo | no |
| R-COO-11 | regla | Asistencia (todas las pantallas del coordinador) | Buscar cualquier control de editar/crear asistencia | No existe; solo consulta y auditoría | no |
| R-COO-12 | HU066, 070, 013 | `/app/coordinador/indicadores` | Semáforo de alerta temprana (>15 %), permanencia Regular/Riesgo/Pérdida | Valeria en riesgo; sin pérdidas en Psicología; nivel viene del servidor | no |
| R-COO-13 | HU068, 069, 157 | `/app/coordinador/estudiantes` | Total, búsqueda, filtros · ficha de `martin.franco` | Total del programa; ficha con contacto y faltas; `miguel.rojas` aparece sin grupos | no |
| R-COO-14 | HU079, 080 | Planes de Estudio > Nuevo plan | Crear "Plan E2E 2027" · nombre vacío · créditos negativos · editar (`/:planId/editar`) | Alta OK; validaciones con mensaje; edición persiste | sí |
| R-COO-15 | HU081 | Planes de Estudio | Alternar activo/inactivo del plan E2E | Cambia y persiste; no se permite inactivar el único plan vigente en uso sin aviso | sí |
| R-COO-16 | HU075, 082, 083, 084 | `/:planId/malla` del plan E2E | Añadir semestre · quitar semestre vacío · intentar quitar uno con asignaturas · ver distribución | Alta/baja OK; con asignaturas rechazado con mensaje; el máximo de semestres es 10 | sí |
| R-COO-17 | HU085, 087 | `/:planId/asignaturas/nueva` y `/:asignaturaId/editar` | Crear "Asignatura E2E" (créditos 3, horas) · código duplicado · editar créditos y horas | Alta OK; duplicado rechazado; edición persiste y se refleja en la malla | sí |
| R-COO-18 | HU074 | Malla/asignatura del plan E2E | Inactivar y reactivar "Asignatura E2E" · intentar inactivar "Psicometría" (tiene grupo) | Con grupos en el período se rechaza con mensaje de la regla; sin grupos OK | sí |
| R-COO-19 | HU179, 180 | Programa > Períodos o plan > Períodos (editor de recesos) | Revisar si el coordinador puede ver recesos; abrir editor sin guardar | Se documenta quién puede editar recesos (ver A-5); visualizar días con clases canceladas por receso | no |
| R-COO-20 | HU176/D6 | `/app/coordinador/solicitudes-sesion` (`coordinador.sistemas`, solo lectura) | Ver lista y contador del menú · filtrar pendientes/todas · abrir detalle · NO aprobar/rechazar | Las 2 solicitudes sembradas (Programación I G1, Cálculo Diferencial G3) en pendientes (si no están vencidas); contador del menú igual al total pendiente | no |
| R-COO-21 | HU026C | `/app/coordinador/revisiones-cancelacion` (`coordinador.sistemas`, `sandra.ocampo`, `diana.londono`) | Ver bandeja, estados y nivel de permanencia · abrir detalle sin resolver | Sistemas: Santiago propuesta pendiente; Contaduría: Brayan en espera del docente; TDS: Kevin aprobada; cada uno solo ve los de sus estudiantes | no |
| R-COO-22 | — (alcance) | `carlos.jaramillo`, `juan.henao`, `ricardo.betancur` | Recorrer Estudiantes, Docentes y Grupos de cada uno · comprobar que `laura.cardona` (Industrial) solo la ve Jaramillo | Cada coordinador ve solo su programa; Camila Villa (Administración + Contaduría) aparece en ambos | no |
| R-COO-23 | HU178 | `mauricio.quintero`, `claudia.montoya` | Entrar · recorrer menú · abrir `/app/coordinador/estudiantes` y `/app/coordinador/planes-estudio` por URL | `/app/coordinador/sin-programa` con aviso; 0 estudiantes; sin errores 500 | no |
| R-COO-24 | — | `esteban.rendon` (inactivo) | Intentar iniciar sesión | Acceso rechazado o sin permisos con mensaje claro; no ve datos | no |
| R-COO-25 | doble rol | `diana.londono` | Revisar menú y dashboard · alternar entre vistas de coordinación (TDS) y de docente (Pruebas de Software G1) | Ve ambos ámbitos sin mezclar; no ve grupos de otros docentes como docente; sin escritura | no |
| R-COO-26 | — (rutas ajenas) | `lina.agudelo` | Pedir `/app/admin/personas/estudiantes`, `/app/decano/mi-facultad`, `/app/docente/grupos`, `/app/asistencia`, `/app/coordinador/planes-estudio/<planId de Sistemas>/editar` | Las de otros roles → acceso denegado; el plan de otro programa → 403/404 sin datos | no |

### 3.4 DOCENTE

Cuentas: `adriana.vargas` (escribe), `uco-docente`/`maria.rostagno`, `alejandro.cardenas`, `felipe.castano`, `julian.hoyos` (sin grupos), `liliana.mejia` (vínculo inactivo), `fernando.rios`. — 24 casos.

| ID | HU | Usuario / ruta | Pasos | Esperado | Escribe |
| :--- | :--- | :--- | :--- | :--- | :--- |
| R-DOC-01 | HU031 | `adriana.vargas` `/app/dashboard` | Revisar tarjetas (asignaturas a cargo, alumnos matriculados) | 3 grupos; alumnos = suma de matriculados activos; período del servidor | no |
| R-DOC-02 | HU006 | `/app/perfil` | Ver perfil de Adriana Lucía Vargas Botero | Datos propios; vínculos Industrial/Administración/Contaduría/Psicología | no |
| R-DOC-03 | HU031, 043 | `/app/docente/grupos` | Listar grupos · buscar | Solo Estadística General G1, Investigación de Operaciones G1 y Gestión de la Calidad G1 (cupo lleno) | no |
| R-DOC-04 | HU029, 032, 040, 041 | Hub de "Investigación de Operaciones G1" > Planilla | Buscar, paginar · ver semáforo y tasa acumulada · localizar a `laura.cardona` | Planilla paginada por servidor; Laura en riesgo (~19 %) resaltada; denominador = horas del período | no |
| R-DOC-05 | HU052, 032 | Hub > Matrícula/Padrón | Filtrar por nombre/documento/estado · paginar | Padrón con estados de matrícula (activos y retirados) y total del filtro | no |
| R-DOC-06 | HU044 | Hub de "Estadística General G1" > aforo/observaciones | Cambiar observaciones y aforo a un valor mayor · aforo menor que los matriculados · aforo vacío/negativo | Mayor OK y persiste; menor, vacío o negativo rechazado con mensaje | sí |
| R-DOC-07 | HU051 | Hub de "Gestión de la Calidad G1" > Padrón y retiros | Retirar a `emilio.bedoya` con motivo · intentar con motivo vacío · volver a verlo en la planilla | Retiro OK con confirmación; motivo vacío rechazado; aparece como retirado con sus marcas reales; el cupo se libera (el grupo deja de estar "lleno") | sí |
| R-DOC-08 | HU045, 034, 173 | Hub > Sesiones > nueva sesión (SOLO validar, no confirmar) | Hora fin <= inicio · fecha pasada · cruce con otra sesión del grupo · duración excesiva | Cada caso muestra el mensaje del backend/validación; no se crea ninguna solicitud | no |
| R-DOC-09 | HU046, 047, 049 | Hub > Sesiones | Abrir diálogos de reprogramar, cancelar y modificar horario/aula de una sesión futura (cancelar sin confirmar) | Diálogos piden motivo (cancelar); no se confirman en Fase 1 (F-10) | no |
| R-DOC-10 | HU048, 021 | `/app/docente/horarios` | Navegar semana anterior/hoy/siguiente · verificar fechas | Semana lunes–domingo con fechas; extraordinaria etiquetada; canceladas tachadas con motivo/festivo (p. ej. festivos nacionales de noviembre/diciembre) | no |
| R-DOC-11 | D6 | `/app/docente/solicitudes-sesion` (`uco-docente`) | Filtro pendientes/todas · paginación · contador del menú | Solo solicitudes de grupos de María Rostagno (Programación I G1); la de Cálculo G3 no aparece (es de Gloria Marín) | no |
| R-DOC-12 | HU035, 036, 039 | `/app/docente/reclamos` (`uco-docente`) | Buscar por nombre/asignatura/justificación · filtrar por grupo · abrir expediente de Mariana · NO resolver | Folio `REC-XXXXXXXX`; búsqueda sobre todos los reclamos; grupo ajeno devuelve vacío | no |
| R-DOC-13 | HU056, 027, 175 | `/app/asistencia` (`adriana.vargas`) | Elegir grupo y sesión del día · si hay sesión en ventana (lunes: EST-1 11-13, GCA-1 16-18): registrar presente/falta, "Todos presentes", guardar, corregir una marca · si no hay: comprobar mensaje | En ventana: se guarda y la planilla lo refleja; fuera de ventana, mensaje de sesión no abierta/cerrada sin permitir registrar | sí (condicional) |
| R-DOC-14 | HU027 | `/app/asistencia` (`adriana.vargas`) | Abrir la última sesión vencida de "Gestión de la Calidad G1" (sin toma sembrada) | No se puede tomar fuera de ventana (SES_008 en forma de mensaje de usuario); la sesión figura sin registro en cumplimiento | no |
| R-DOC-15 | HU033, D4/D8 | `/app/asistencia` | En toma abierta pulsar un estado igual al guardado · ver aviso de edición | "Ya registrada, sin cambios por guardar", Guardar deshabilitado; aviso "puedes corregir hasta las {hora}" | sí (condicional) |
| R-DOC-16 | HU175 | Hub > Matrícula > QR | Abrir ventana de matrícula QR en "Estadística General G1" · observar rotación del QR/PIN ~60 s · cerrar ventana | Se proyecta QR+PIN, rota sin recargar ni polling; al cerrar, token inválido | sí |
| R-DOC-17 | HU050 | Hub > Matrícula manual (SOLO validar) | Abrir formulario · enviar vacío, correo inválido, documento duplicado · NO confirmar un alta válida | Validaciones con mensaje; sin alta (queda para F-05) | no |
| R-DOC-18 | HU037 (alcance) | `alejandro.cardenas` Hub de "Ética y Humanismo G2" | Abrir "Decisiones pendientes" y el modal de Brayan · cerrar sin decidir | Muestra solo acciones del backend (mantener/proponer), ninguna preseleccionada; no se confirma | no |
| R-DOC-19 | alcance | `adriana.vargas` | Pedir por URL el hub de Bases de Datos G1 (`felipe.castano`) con `?grupo=<id>` y reclamos de otro docente | 403/lista vacía; no se listan estudiantes ajenos | no |
| R-DOC-20 | HU180 | `/app/docente/horarios` y hub | Buscar sesiones canceladas por receso/festivo | Se muestran con motivo; (sin receso cargado hasta F-09) | no |
| R-DOC-21 | HU178-like | `julian.hoyos` y `fernando.rios` | Recorrer Mis Grupos, Horarios, Solicitudes, Reclamos, Tomar Asistencia | Estados vacíos correctos sin errores; (Fernando puede ya tener "Psicometría G2" si R-COO-04 corrió: aceptar ambas situaciones) | no |
| R-DOC-22 | — | `liliana.mejia` | Iniciar sesión y recorrer menú | Cuenta con vínculo inactivo: acceso según regla (sin grupos/ámbito); sin errores 500 | no |
| R-DOC-23 | regla | `adriana.vargas` | Buscar edición de notas/estudiantes de otro grupo · rutas `/app/coordinador/...`, `/app/admin/...`, `/app/decano/...`, `/app/estudiante/alertas`, `/app/asistencia/qr` | Acceso denegado en todas | no |
| R-DOC-24 | — | Sesión | Cerrar sesión · Atrás | Sesión terminada | no |

### 3.5 ESTUDIANTE

Cuentas (todas solo lectura): `uco-estudiante`/`carlos.zapata`, `santiago.restrepo`, `mateo.giraldo`, `laura.cardona`, `valeria.agudelo`, `camila.villa`, `tomas.arango`, `sofia.ramirez`, `juliana.arbelaez`, `kevin.londono`, `isabella.montoya`, `alejandro.pineda`, `miguel.rojas`, `jeronimo.castano`, `sara.henao`, `daniela.rios`. — 22 casos.

| ID | HU | Usuario / ruta | Pasos | Esperado | Escribe |
| :--- | :--- | :--- | :--- | :--- | :--- |
| R-EST-01 | HU006 | `uco-estudiante` `/app/perfil` | Ver ficha | Datos de Carlos Andrés Zapata Gómez, Ingeniería de Sistemas | no |
| R-EST-02 | HU007, 001, 009 | `/app/estudiante/mis-materias/materias` | Ver 5 materias (Bases de Datos, Arquitectura de Software, Desarrollo Web, Constitución Política, Ética y Humanismo) · buscar/filtrar · abrir detalle con sesiones paginadas | Coincide con el dashboard; sesiones ordenadas sin repetir entre páginas; barra de inasistencia del servidor | no |
| R-EST-03 | HU002, 024 | Detalle de materia | Ver registros históricos y estados (SJC, EX, AN, etc.) | Estados de catálogo con nombre; sin códigos crudos | no |
| R-EST-04 | HU004, 013, 070 | `santiago.restrepo` dashboard y detalle de Bases de Datos | Ver estado de permanencia | Pérdida (> 20 %): barra y mensaje de pérdida; porcentajes del servidor (no calculados en cliente) | no |
| R-EST-05 | HU013, 066 | `mateo.giraldo` | Ver alerta de riesgo en Cálculo Diferencial | Riesgo 15-20 %; alerta visual | no |
| R-EST-06 | HU026C | `/app/estudiante/alertas` (`santiago.restrepo`, `mateo.giraldo`) | Abrir alertas y contador del menú | Santiago: alerta de pérdida (y de riesgo previa si vigente); Mateo: riesgo; contador del menú = vigentes + faltas reclamables; no se ve el estado de la revisión de cancelación | no |
| R-EST-07 | D10 | `/app/estudiante/alertas` (`carlos.zapata`) | Sección "Faltas por reclamar" | Vacía o con tarjetas por sesión con "Reclamar esta toma" solo si el aviso de falta ya se generó (las faltas sembradas son de hace > 24 h: se espera vacía hasta F-03) | no |
| R-EST-08 | HU017, 021 | Mis Materias > Horarios | Navegar semanas (anterior/hoy/siguiente) | Semana con fechas, extraordinarias etiquetadas, canceladas tachadas con motivo/festivo | no |
| R-EST-09 | HU018, 019 | Mis Materias > Plan | Ver estructura por semestres, créditos | Plan de Ingeniería de Sistemas (9 semestres); créditos suman | no |
| R-EST-10 | HU008 | Mis Materias | Buscar pestaña "Oferta de grupos" y `/app/estudiante/mis-materias/oferta` | No existe; la URL redirige a Materias | no |
| R-EST-11 | HU010, 012 | `/app/estudiante/reclamos` (`tomas.arango`) | Ver historial · abrir reclamo aprobado de Cálculo Diferencial | Estado Aprobada con respuesta del docente, folio `REC-XXXXXXXX` igual al del docente | no |
| R-EST-12 | HU012, 146 | `sofia.ramirez` | Ver reclamo rechazado | Estado Rechazada con respuesta; texto indica que la decisión es definitiva y que la apelación es externa | no |
| R-EST-13 | HU012 | `juliana.arbelaez` | Ver reclamo retirado | Estado Retirada; no hay acción de reabrir | no |
| R-EST-14 | HU010, 026B | `uco-estudiante` (SOLO validar; se rechaza) | Abrir nuevo reclamo sobre una falta antigua/ya vencida · justificación vacía · categoría sin elegir | Plazo perentorio (5 días) vencido rechazado con mensaje; vacío rechazado; no se crea nada | no |
| R-EST-15 | HU011, 014, 015 | `uco-estudiante` (SOLO validar; se rechaza) | En el formulario de reclamo adjuntar .exe, archivo > tamaño máximo, 0 bytes | Tipo/tamaño no permitido rechazado con mensaje; adjunto válido y EICAR se prueban en F-03 | no |
| R-EST-16 | HU005, 016 | Mis Reclamos | Ver causales normativas y reglamento | Causales de catálogo; texto legible | no |
| R-EST-17 | HU176 | `/app/asistencia/pin` y `/app/asistencia/qr` | Abrir sin sesión con toma abierta · PIN de 6 dígitos inexistente · PIN con letras | Mensaje del servidor de código no válido o toma no activa; PIN con letras rechazado visiblemente; QR pide cámara/permiso sin romper | no |
| R-EST-18 | HU176B | Públicas `/matricula/pin` y `/matricula/qr?t=zzz` (sesión cerrada) | Ingresar PIN inexistente y token inválido | Rechazo con mensaje; el token se borra de la URL; sin enumeración de grupos | no |
| R-EST-19 | casos borde | `kevin.londono`, `isabella.montoya`, `alejandro.pineda`, `miguel.rojas`, `jeronimo.castano` | Entrar con cada uno | Kevin: Cálculo G3 cancelada por inasistencia (CI); Isabella: Álgebra Lineal retirada; Alejandro: 2026-1 en CI/pendiente de cierre y 2026-2 aparte; Miguel: estados vacíos sin errores; Jeronimo: login OK con aviso de correo sin verificar (si aplica) | no |
| R-EST-20 | HU003 (descartada), alcance | Cualquiera | Buscar lista de compañeros del grupo | No existe | no |
| R-EST-21 | — (rutas ajenas) | `uco-estudiante` | Pedir `/app/docente/grupos`, `/app/coordinador/estudiantes`, `/app/decano/directorio/grupos`, `/app/admin/personas/estudiantes`, `/app/asistencia` | Todas a `/app/acceso-denegado` con aviso | no |
| R-EST-22 | — | Sesión | Cerrar sesión · Atrás · comprobar que el token no está en `localStorage`/`sessionStorage` | Sesión terminada; ruta protegida pide login | no |

**Totales Fase 1:** ADMIN 26, DECANO 21, COORDINADOR 26, DOCENTE 24, ESTUDIANTE 22 = **119 casos**.

---

## 4. Fase 2 — Flujos cruzados (orquestador, en SECUENCIA)

Requisitos previos: Fase 1 terminada; dos navegadores/ventanas aisladas A y B para tiempo real; acceso al buzón Gmail de pruebas. Cada paso de correo: anotar asunto, plantilla y hora; comparar con la columna "Correo esperado". Los asuntos son los del catálogo de plantillas; confirmar el literal en el catálogo y anotar diferencias como Media.

Orden: F-01 → F-02 → F-03 → F-04 → F-05 → F-06 → F-07 → F-08 → F-09 → F-10 → F-11 → F-12 → F-13 → F-14. (F-01 crea la sesión que usa F-02; F-13 cierra el período y va al final.)

### F-01 Solicitud de sesión extraordinaria docente → coordinador (HU045, HU030, D6, DEC-065)
- Docente `maria.rostagno` (A) crea sesión extraordinaria de "Programación I G1": inicio dentro de ~10–15 min y duración 2 h, mismo día; luego otra para mañana. Validar antes: cruce con horario regular y con otra sesión.
- Coordinador `coordinador.sistemas` (B): el contador "Solicitudes de sesión" sube SIN recargar; abre la bandeja; **aprueba la de hoy** y **rechaza la de mañana** (con motivo).
- Revisar también las 2 solicitudes sembradas: aprobar o rechazar según vigencia; si están vencidas, anotar el comportamiento (A-4).
- Esperado: docente ve el contador bajar y el estado cambiar sin recargar (`SESION_SOLICITUD_RECHAZADA`/`SESION_MANUAL_CREADA`); la aprobada aparece en horarios del docente y de los estudiantes del grupo (etiqueta "Extraordinaria") y en el cronograma de coordinador/decano; la rechazada no cuenta en el denominador del 20 %.
- Negativos: coordinador `lina.agudelo` no ve ni puede resolver esa solicitud (otro programa); el docente no puede aprobar su propia solicitud.
- Correos: coordinador, solicitud de sesión pendiente (si existe plantilla); docente, decisión (aprobada/rechazada); estudiantes del grupo, nueva sesión solo si se aprobó.

### F-02 Toma de asistencia manual y por QR/PIN con auto-registro (HU027–029, 033, 056, 175, 176, D4, D9)
Requiere la sesión aprobada de F-01 en ventana (alternativa: sesión regular en ventana o `scratch/reloj-sesion.ps1`).
- Docente (A) abre la sesión: toma 1 **manual**: marcar a un estudiante presente, otro falta, "Todos presentes", corregir y guardar; el aviso de edición indica la hora de cierre.
- Estudiante `samuel.ochoa` (B, matriculado en el grupo): `/app/asistencia/pin` con el PIN proyectado y `/app/asistencia/qr` con el QR. Casos: QR vencido (esperar >60 s), PIN de otra toma, estudiante no matriculado en el grupo, estudiante ya marcado (idempotente), red fuera del campus (si el laboratorio permite simular IP fuera del rango; si no, anotar N-A y ver A-6).
- Docente pulsa "Nueva toma" con la toma 1 abierta: diálogo de confirmación; se cierra la toma 1 y quien no tiene marca queda con falta; se abre la toma 2 (modo QR). Máximo de tomas: TOM_004 si se alcanza el tope.
- Edición posterior: corregir una marca de la toma 1 cerrada dentro de la ventana (permitido); intentar tras el fin de la sesión (rechazado, solo por reclamo).
- Coordinador `coordinador.sistemas` y decano `uco-decano`: ver la planilla del grupo en vivo (solo lectura); sin controles de edición; pedir `PUT` por consola no es necesario (verificar UI).
- Esperado: la pantalla del estudiante y la del coordinador se actualizan por SSE sin recargar (`ASISTENCIAS_TOMA_ACTUALIZADAS`, `TOMA_ABIERTA`, `TOMA_CERRADA`); la tasa acumulada y los semáforos cambian coherentemente.
- Correos: ninguno por la toma en sí; el aviso de falta llega al cerrar la sesión (F-03).

### F-03 Aviso de falta, reclamo con adjunto y resolución del docente (HU010–015, 026B, 035–039, 042, 146, D1, D10)
1. Al terminar la ventana de la sesión de F-02: el scheduler cierra las tomas abiertas, marca falta a quien no tiene registro y envía **un correo por estudiante con falta**. Correo esperado: "Registro de inasistencia: {asignatura} ({fecha})" con la lista de tomas en falta (o "falta general"), fecha límite de reclamo y enlace a la materia. Estudiantes sin falta y sesiones canceladas no reciben aviso. Verificar que no se repite en una segunda pasada.
2. Estudiante con falta (A): el contador de "Mis alertas" sube sin recargar (`FALTA_SESION_AVISADA`); en "Faltas por reclamar" aparece la tarjeta; "Reclamar esta toma" lleva al detalle de la materia.
3. Radicar reclamo con categoría y justificación válidas y 2 soportes (PDF + imagen). Probar también: archivo EICAR de prueba (debe rechazarse por antivirus ClamAV), .exe, archivo grande, segundo reclamo de la misma toma (rechazado). La toma sale de "Faltas por reclamar". Correo esperado: radicación a docente (solicitud de revisión recibida).
4. Docente `maria.rostagno` (B): `/app/docente/reclamos` ve el reclamo (contador/lista por SSE); abre el expediente, descarga y visualiza el soporte (HU039); **aprueba** → la toma pasa a excusa, el porcentaje baja; estudiante ve estado y respuesta sin recargar; correo esperado al estudiante con la decisión (aprobada).
5. Segundo reclamo (otra toma o estudiante) → **rechazo** con respuesta: estudiante ve rechazo definitivo y la nota de apelación externa; correo al estudiante (rechazada) y, por HU146, aviso de controversia según regla (coordinador/decano solo informativo, sin reabrir). El docente no puede cambiar la decisión.
6. Reclamos sembrados (Mariana con `maria.rostagno`, Juan José con `sebastian.toro`, Luisa con `hugo.serna`): resolver uno aprobado y uno rechazado; el tercero queda pendiente; verificar en cada estudiante.
7. Retiro de reclamo por el estudiante (pendiente → retirada) y que desaparece de la bandeja del docente.
- Esperado general: reclamo fuera de plazo rechazado; estudiante solo ve los suyos; el docente solo los de sus grupos; coordinador/decano no pueden resolver.

### F-04 Regla del 20 %: alerta, decisión del docente, resolución del coordinador, escalamiento y decano (HU026C, 066, 070, DEC-039/041/043/065)
1. Alertas: confirmar que `mateo.giraldo`, `laura.cardona`, `camila.villa` y `valeria.agudelo` tienen alerta de riesgo (>=15 %) y correo de riesgo al estudiante (si el motor lo envió; los de datos sembrados no generan correo: A-7). Generar una nueva alerta real: con una falta adicional en la toma de F-02 a un estudiante cercano al 15 % y verificar alerta y correo "ALERTA de riesgo" al estudiante.
2. Pérdida de Brayan (`brayan.munoz`, Ética y Humanismo G2): `alejandro.cardenas` (A) ve la decisión pendiente en el hub; **propone cancelación** con motivo (10–500 caracteres; probar 9 y 501). Correo esperado: plantilla de revisión de cancelación pendiente al coordinador `sandra.ocampo` (programa del estudiante, Contaduría).
3. Coordinadora `sandra.ocampo` (B): contador de revisiones sube sin recargar; abre la revisión; **rechaza** una vez (con motivo): el docente vuelve a poder proponer; el docente propone otra vez; ella **aprueba** → matrícula en `CI` (cancelada por inasistencia), estudiante pierde la materia en su vista y recibe correo de cancelación/pérdida; el aviso a docente. Verificar que ni coordinador ni decano pueden editar asistencias para "arreglar" el porcentaje.
4. Santiago (Bases de Datos, propuesta pendiente de `coordinador.sistemas`): resolver **mantener/rechazar** y comprobar el estado; verificar que `felipe.castano` (quien propuso) no puede resolver su propia propuesta (excluido) y que `coordinador.sistemas` sí.
5. Escalamiento al decano: crear un caso donde el único coordinador competente sea quien propone (diana.londono es coordinadora de TDS y docente de Pruebas de Software G1: elevar a ≥ 20 % a un estudiante de ese grupo con tomas en falta y que ella proponga) → la revisión queda escalada al decano `uco-decano`: bandeja `/app/decano/revisiones-cancelacion`, resolución por el decano, correo al decano. Si no es viable acumular el 20 % en el tiempo disponible, marcar N-A y ver A-3.
6. Decano `uco-decano` y coordinadores de otros programas: verificar solo lectura y ámbito; la bandeja del decano muestra también lo escalado/resuelto.
7. Kevin (`kevin.londono`): ya cancelado; verificar que sigue sin poder reclamar y que figura en coordinador, decano y administrador (indicadores).
- Esperado: transiciones válidas únicamente (`TransicionRevisionCancelacion`); `RCN_006` si el porcentaje actual ya no alcanza el umbral; auditoría de cada paso en `/app/admin/sistema/auditoria`.

### F-05 Matrícula por QR/PIN y manual (HU050, 175, 176B, HU178)
- Docente `maria.rostagno` abre ventana de matrícula de "Programación I G2": proyecta QR y PIN (rota ~60 s).
- Persona sin cuenta (navegador B, sin sesión) abre `/matricula/qr?t=<token>` (el token se borra de la URL): completa datos y programa → se crea usuario, se matricula y llega correo de activación/verificación (`/activar-cuenta`, `/verificar-correo`); activar con enlace y definir contraseña; login y ver el grupo en "Mis Materias".
- Estudiante existente (`jeronimo.castano`, sin verificar) usa `/matricula/pin` en un grupo que no cursa → se matricula; ya matriculado → rechazo; PIN rotado/expirado → rechazo.
- Grupo con cupo lleno ("Gestión de la Calidad G1" tras R-DOC-07 tiene 1 cupo: llenar de nuevo y probar el siguiente intento → rechazo por cupo); grupo compartido: el programa lo elige el estudiante (DEC-078), no el docente.
- Red fuera del campus (si se puede simular): rechazo de la matrícula pública (A-6). Límite de intentos: tras N intentos fallidos, bloqueo con mensaje.
- Matrícula manual: docente `sebastian.toro` registra a un estudiante nuevo en "Fundamentos de Programación G1" (documento, nombres, correo del buzón): sin contraseña, llega correo de activación; duplicado de documento y de correo rechazados; estudiante existente reutilizado.
- Cerrar la ventana de matrícula: el token anterior deja de funcionar.
- Correos: activación de cuenta (con enlace `/activar-cuenta`), verificación de correo, matrícula confirmada (si existe plantilla).

### F-06 Altas de decano, coordinador y docente por el administrador/decano/coordinador, con identidad y correo (HU116, 117, 117-B, 120–124, 091–093, HU178)
1. Admin crea "Facultad E2E Alta" + decano nuevo en un solo formulario (nombres, documento, correo del buzón): se crea la identidad en Keycloak, llega correo de activación; el decano activa y entra: ve su facultad vacía (estado vacío correcto).
2. Decano nuevo registra "Programa E2E Alta" + coordinador nuevo (un formulario); llega correo de activación; el coordinador activa, entra y ve su programa vacío.
3. Coordinador nuevo vincula a un docente nuevo (HU091) y a uno existente (`julian.hoyos`) al programa; correo de activación al nuevo; el existente no pide contraseña.
4. Admin reasigna decano: `andres.ospina` pasa a la facultad "E2E Alta" (HU117): su sesión pasa de `/app/decano/sin-facultad` a Mi Facultad (con recarga permitida del perfil); el decano anterior queda sin facultad.
5. Admin asigna `mauricio.quintero` (coordinador sin programa) al programa "E2E Alta" o a uno sin coordinador; verificar `/app/coordinador/sin-programa` → ya con programa.
6. Inactivar coordinador (HU122): sesión nueva no entra o entra sin ámbito; reactivar; `esteban.rendon` (inactivo) reactivar y verificar que sigue "sin programa".
7. Inactivar y reactivar vínculo de docente (HU093): con grupos activos, aviso/rechazo.
- Negativos: correo duplicado, documento duplicado, correo mal formado, nombre con HTML; el decano no puede crear coordinadores fuera de su facultad; el coordinador no puede vincular docentes a otro programa.
- Correos: 1 por cada alta (activación), reenvío si se pide; sin contraseñas en claro en ningún correo.

### F-07 Alta de estudiante por el administrador y corrección de identidad (HU156, 158, 159)
- Admin crea estudiante nuevo (programa y correo del buzón): llega correo de activación; el estudiante activa y entra (sin grupos).
- Admin corrige identidad del recién creado (nombre, documento) → se audita; el cambio se refleja en coordinador del programa (solo lectura) y decano.
- Intentar crear con documento/correo repetido, tipo de documento inactivo, programa inexistente.

### F-08 Tiempo real entre dos sesiones (REALTIME_EVENT_CONTRACT, sin polling)
Usar ventanas A y B y NO recargar. Verificar y registrar latencia aproximada:
1. Docente crea solicitud de sesión → contador y lista del coordinador (`SESION_SOLICITUD_CREADA`).
2. Coordinador aprueba/rechaza → contador y lista del docente (`SESION_MANUAL_CREADA`, `SESION_SOLICITUD_RECHAZADA`).
3. Docente toma asistencia → pantalla del estudiante y del coordinador (`ASISTENCIAS_TOMA_ACTUALIZADAS`, `TOMA_ABIERTA`, `TOMA_CERRADA`).
4. Cierre de sesión con falta → contador de alertas y tarjeta de faltas del estudiante (`FALTA_SESION_AVISADA`).
5. Estudiante radica reclamo → bandeja del docente; docente resuelve → estado del estudiante.
6. Propuesta de cancelación → contador de revisiones del coordinador.
7. Cortar la red del navegador B 10 s y reanudar: reconexión del SSE con recarga única de datos (sin cargas duplicadas); sin `setInterval`/peticiones periódicas en la pestaña Red.
8. Seguridad: el stream no lleva el token en la URL; evento de un grupo ajeno no llega a un docente de otro grupo.

### F-09 Receso académico (HU179, HU180)
- Admin (o coordinador, según A-5) define un receso de un día futuro de 2026-2 (p. ej. 2026-12-10) para la institución: las sesiones de ese día pasan a canceladas por receso; no suman al denominador del 20 %; docente, estudiante y coordinador las ven tachadas con motivo; correo/notificación a estudiantes si existe plantilla.
- Quitar el receso: las sesiones vuelven (o se documenta que no se regeneran). Receso fuera del período o solapado: rechazado.

### F-10 Cancelación y reprogramación de sesiones por el docente (HU046, 047, 049)
- Docente `maria.rostagno` reprograma una sesión futura de Programación I G1 y cancela otra con motivo: un solo correo agrupado a todos los estudiantes del grupo + evento realtime; sin aval del coordinador; ya cancelada no se puede tomar asistencia; aparece cancelada en horarios del estudiante, del coordinador y del decano; no cuenta en el 20 %.
- Negativos: cancelar una sesión ya ejecutada; reprogramar con cruce.

### F-11 Retiro/baja de estudiante y reporte (HU051)
- Docente retira a un estudiante de "Programación I G1" con motivo → notificación (baja/deserción) a quien corresponda; el estudiante ya no ve el grupo activo; el padrón, la planilla y los reportes del coordinador/decano lo reflejan como retirado (conserva marcas); el cupo se libera.

### F-12 Auditoría cruzada (HU172)
- Admin revisa `/app/admin/sistema/auditoria`: deben figurar, con usuario y hora, las altas, aprobaciones, decisiones, retiros, recesos y correcciones de F-01 a F-11; filtrar por usuario y por acción; ningún dato sensible (contraseñas, tokens) en el rastro; fuera de rango 90 días rechazado.

### F-13 Cierre masivo del período 2026-1 (HU174) — EJECUTAR AL FINAL
- Admin en `/app/admin/sistema/cierre-masivo`: intentar cerrar 2026-1 con una pérdida sin revisión (`alejandro.pineda`, Fundamentos de Administración H-FAD): esperado bloqueo `RCN_012` con mensaje claro; resolver las revisiones pendientes siguiendo F-04 (docente `beatriz.arango` propone, `juan.henao` aprueba); ejecutar el cierre: matrículas a `CI` por inasistencia, acta de faltas, aparece en "Historial de Cierres Masivos".
- Verificar efecto en estudiante (Alejandro ve 2026-1 cerrado), coordinador (Administración), decano (Económicas), indicadores y auditoría. No cerrar 2026-2.
- Re-ejecutar el mismo período: rechazado (ya cerrado).

### F-14 Matriz de correos esperados (consolidada)

| Evento | Destinatario | Tipo/asunto esperado | Flujo |
| :--- | :--- | :--- | :--- |
| Solicitud de sesión creada | Coordinador | Solicitud de sesión extraordinaria pendiente | F-01 |
| Decisión de sesión extraordinaria | Docente; estudiantes si se aprueba | Decisión / nueva sesión programada | F-01 |
| Inasistencia al cerrar la sesión | Cada estudiante con falta (1 por sesión) | "Registro de inasistencia: {asignatura} ({fecha})" | F-02, F-03 |
| Reclamo radicado | Docente titular | Solicitud de revisión recibida | F-03 |
| Reclamo resuelto | Estudiante | Decisión (aprobada / rechazada) | F-03 |
| Controversia tras rechazo | Según HU146 | Aviso informativo (trámite externo) | F-03 |
| Alerta de riesgo (>=15 %) | Estudiante | Alerta de riesgo de pérdida | F-04 |
| Alerta de pérdida (>=20 %) | Estudiante; docente | Alerta de pérdida; revisión de cancelación pendiente | F-04 |
| Propuesta de cancelación | Coordinador competente (o decano si escala) | Revisión de cancelación pendiente | F-04 |
| Resolución de cancelación | Estudiante y docente | Cancelación aprobada/rechazada | F-04 |
| Activación de cuenta | Decano, coordinador, docente, estudiante nuevos | Activación con enlace `/activar-cuenta` | F-05, F-06, F-07 |
| Verificación de correo | Quien lo requiera | Enlace `/verificar-correo` | F-05 |
| Cancelación/reprogramación de sesión | Todo el grupo (un solo correo) | Aviso de cambio de sesión | F-10 |
| Retiro de estudiante | Según regla | Baja/deserción | F-11 |

Para cada correo: llegó (sí/no), tiempo, asunto, cuerpo sin marcadores `{...}` sin reemplazar, hora en `America/Bogota`, enlaces apuntan a `localhost:4200/app/...` correctos, no incluye datos de otros estudiantes ni contraseñas.

---

## 5. Fase 3 — Administrador con Mensajes y Parámetros externos

Prerrequisito: levantar aparte MessageUcoLab (Mensajes) y el Catálogo de Parámetros (secciones `mensajes` y `parametros` del stack). Usuario: `uco-administrador`. Antes y después de cada cambio, restaurar el valor original.

| ID | HU | Ruta | Pasos | Esperado | Escribe |
| :--- | :--- | :--- | :--- | :--- | :--- |
| F3-01 | HU169 | `/app/admin/mensajes` | Abrir el micro frontend de Mensajes · buscar un código (`TOM_004`) · filtrar por usuario/técnico y etiqueta `es` | Carga embebida con la sesión del administrador; lista y búsqueda funcionan | no |
| F3-02 | HU169 | Mensajes | Editar el texto de usuario de un código inocuo · guardar · provocar el error en la app con otro rol (p. ej. abrir una 5.ª toma duplicada o PIN inválido) | El texto nuevo se ve en la app sin redeploy (vía `MessageCatalogPort`); luego restaurar | sí |
| F3-03 | HU169 | Mensajes | Crear código nuevo (`messages:user:<CODIGO>`, etiqueta `es`) · duplicado · texto vacío o con HTML/marcadores sin cerrar | Alta OK; duplicado y vacío rechazados; HTML saneado | sí |
| F3-04 | HU169 | Mensajes | Plantilla de correo: editar un marcador de `FALTA_ASISTENCIA_SESION_ESTUDIANTE` y disparar el correo (F-03) | El correo refleja el cambio; marcadores válidos reemplazados; restaurar | sí |
| F3-05 | HU168 | `/app/admin/configuracion/parametros` | Abrir Parámetros con el Catálogo levantado · listar por grupo y módulo | Muestra `asistencias:<modulo>:<parametro>` con valor vigente y editable/no editable | no |
| F3-06 | HU168 | Parámetros | Cambiar `ASISTENCIA/DIAS_LIMITE_JUSTIFICACION` y comprobar el efecto en el plazo de reclamo y en la fecha límite del correo de falta | Efecto inmediato o tras refresco documentado; restaurar | sí |
| F3-07 | HU168 | Parámetros | Cambiar umbral de riesgo/pérdida a un valor inválido (≥ pérdida, negativo, texto) y a uno válido | Inválido rechazado con mensaje; válido recalcula alertas en el siguiente ciclo; restaurar | sí |
| F3-08 | HU168 | Parámetros | Cambiar `MARGEN_RETARDO_MINUTOS` (por defecto 0) y verificar el cierre de la ventana de sesión | La ventana cierra con el margen nuevo; restaurar a 0 | sí |
| F3-09 | — | Mensajes/Parámetros | Detener el componente externo y abrir la pantalla; reiniciarlo | Mensaje de no disponible sin 500; la app sigue funcionando con los textos de contingencia; al volver, recarga correcta; la entrada de menú no desaparece | no |
| F3-10 | — (seguridad) | Ambas | Con `uco-docente` y `uco-estudiante` abrir `/app/admin/mensajes` y `/app/admin/configuracion/parametros`; intentar llamar la API de edición | Acceso denegado; sin datos | no |
| F3-11 | INT-003/004 | Parámetros/Mensajes | Cambiar un parámetro y un mensaje en el componente externo y verificar propagación (evento M2M/Pulsar) a la aplicación sin reiniciar el backend | La app toma el valor nuevo; si no, registrar el retraso | sí |
| F3-12 | HU172 | Auditoría | Verificar que los cambios F3-02..F3-08 quedan auditados | Entradas con usuario administrador, valor anterior y nuevo si aplica | no |

**Total Fase 3:** 12 casos.

---

## 6. HU no cubiertas o no implementadas

### 6.1 Descartadas (29) — no se planifican
HU003, HU008, HU020, HU025, HU026 (estudiante: compañeros, oferta de grupos, sede/aula, prerrequisitos, solicitud de matrícula por QR); HU053, HU054, HU055 (postulaciones de ingreso); HU090 (tipo de vinculación del docente); HU113, HU114, HU115 (registro calificado, suspensión de oferta, coherencia de ofertas); HU118 (bloqueo temporal de facultad); HU125, HU126, HU127, HU129 (docentes interdepartamentales, reasignación, contratos, horas contratadas); HU140, HU141 (censo por sedes y escalafón); HU148, HU149 (crear/actualizar componentes de formación); HU151, HU152 (crear/modificar áreas); HU160 (modificar estado institucional del estudiante); HU161, HU162, HU164 (alta, edición y alternancia de instituciones); HU170, HU171 (sincronización batch Keycloak y carga masiva CSV).
Se verifica solo que su funcionalidad **no exista** (R-EST-10, R-EST-20, R-ADM-12, R-ADM-18, R-ADM-11).

### 6.2 No implementadas / en ajuste
- **HU177** Recuperar contraseña (PENDIENTE): depende del servicio de seguridad de terceros. En el login solo se verifica si hay enlace "¿Olvidaste tu contraseña?" y que lleva a Keycloak sin error; se anota como observación, no como falla.
- **HU176B** Matrícula autónoma por QR (el catálogo la lista como "Fase 3 (frontend)", pero la ruta pública existe): se prueba en R-EST-18 y F-05 y se informa si la interfaz está incompleta (el catálogo y la realidad difieren: A-8).

### 6.3 Cobertura por pantalla sin caso propio
- `/app/estudiante/mis-materias/plan` y horarios: R-EST-08/09. Cierre de sesión: un caso por rol. Notificaciones por correo: solo Fase 2 y F3.
- HU022–023, 057–059 (consumo de catálogos): se verifican de forma transversal en los selectores de formularios (tipo de documento, tipo de programa, estados de grupo y sesión).
- HU038 (aviso al interesado de la decisión) y HU042: F-03 pasos 4–5. HU043 (políticas y aforo): R-DOC-03/R-DEC-08.

---

## 7. Ambigüedades y riesgos conocidos

- **A-1 Datos con fecha de carga:** el historial se cargó el 2026-11-15 y el plazo perentorio de 5 días hace que los reclamos y faltas sembrados ya estén vencidos para radicar; "Faltas por reclamar" parte vacía hasta que F-02/F-03 generen una sesión nueva (el aviso solo cubre sesiones terminadas hace menos de 24 h).
- **A-2 Sesión en ventana:** tomar asistencia es posible desde 15 min antes del inicio (`ASISTENCIA/TOLERANCIA_MINUTOS` = 15, V2B-097; no es 0) hasta la hora de fin más `MARGEN_RETARDO_MINUTOS` (0 por defecto). Hoy (lunes) hay sesiones regulares de `adriana.vargas` (11-13 y 16-18); para F-02 se usa la extraordinaria de F-01 o `scratch/reloj-sesion.ps1`.
- **A-3 Escalamiento al decano:** DEC-065 deja la decisión final en el coordinador y al decano en solo lectura/auditoría, mientras el contrato C-09 y la bandeja `/app/decano/revisiones-cancelacion` prevén escalar al decano si no hay coordinador competente. El plan prueba ambos y reporta cuál rige.
- **A-4 Solicitudes de sesión sembradas** (20/21-nov) pueden estar vencidas el 30-nov; su comportamiento al aprobarlas es parte del caso.
- **A-5 Quién edita períodos y recesos:** HU096–098 dicen "solo Administrador", pero el frontend del coordinador contiene formulario de período y editor de recesos. Se verifica en R-COO-09/19 y F-09 y se reporta la regla real.
- **A-6 Red del campus:** simular una IP fuera del segmento institucional puede no ser posible en el laboratorio; si no, los casos de rechazo por red quedan N-A.
- **A-7 Correos de datos sembrados:** los SP del seed no generan correo; las alertas/revisiones sembradas no tienen correo asociado. Solo las acciones hechas por la aplicación lo generan.
- **A-8 Documentos desactualizados:** el resumen del catálogo habla de 144 certificadas, 29 descartadas, 1 en Fase 3 y 1 pendiente; si la interfaz difiere (HU176B), registrar Media.
- **A-9 Formulario de programa del decano:** si crear un programa exige coordinador, R-DEC-16 se traslada a F-06.

## 8. Decisiones del orquestador (2026-11-30)

- **Regla del 20 % (resuelve la ambigüedad de escalamiento):** decisión del responsable del 2026-11-18. No hay cancelación
  automática; revisa el docente (cancela o justifica) y escala al coordinador si rechaza o vence el plazo; **el decano solo
  consulta**. No se abre revisión con reclamos pendientes. Una acción de decidir disponible para el decano es hallazgo.
- **Correo por sesión:** un correo por sesión al terminar la clase con las tomas en falta, enlace y plazo de reclamo.
- **Tomas:** durante la sesión se editan todas; al terminar se cierran solas marcando falta y solo cambian por reclamo.
- **Frontend:** presentación pura; filtrar, ordenar o paginar en el cliente es hallazgo.
- **Períodos y recesos:** se verifica en la UI quién puede editarlos; si el coordinador puede y la HU dice solo administrador,
  se reporta como hallazgo Media para decisión del responsable.
