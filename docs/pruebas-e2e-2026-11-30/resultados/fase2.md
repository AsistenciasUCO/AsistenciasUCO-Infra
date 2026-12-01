# Resultados Fase 2 — Flujos cruzados entre roles (2026-11-30 22:28 a 2026-12-01 00:10, hora Colombia)

Ejecutor: subagente E2E (Playwright + Chrome del sistema, varias sesiones aisladas a la vez). Scripts: `harness/fase2/*.mjs`. Evidencia: `evidencia/fase2/` (prefijo numérico = marca de tiempo). Bitácora de correos: `resultados/fase2-correos.md`.
No se modificó código, contenedores ni BD (no se usó `reloj-sesion.ps1`: la sesión extraordinaria de F-01 se creó, aprobó y se usó en ventana real, 22:50-23:55).

## Resumen

| ID | Resultado | Nota |
| :-- | :-- | :-- |
| F-01 | OK (con hallazgos H2-04, H2-05) | Dos solicitudes (hoy 22:50-23:55 y mañana 12:00-13:00) creadas por `uco-docente`; contador del coordinador subió sin recargar en 3,4 s; aprobada la de hoy y rechazada la de mañana (motivo de catálogo obligatorio). La aprobada aparece "Extraordinaria" en horarios del docente y de los estudiantes del grupo. Negativos OK: `lina.agudelo` (Psicología) ve "No hay solicitudes pendientes"; el docente no tiene botones de aprobar. Cruce con horario regular rechazado ("La sesión se cruza con otra sesión del grupo o del docente en ese horario."). Sembradas: la vencida del 21-nov SE APROBÓ y la de Cálculo G3 se rechazó. La lista (no el contador) no se refresca por SSE. |
| F-02 | PARCIAL | Toma 1 manual (Todos presentes, corregir a Falta, guardar), "Nueva toma" con confirmación ("Se cerrará la toma 1: quien no tenga marca quedará con falta..."), toma QR/PIN, PIN de no matriculado rechazado ("No estás matriculado en el grupo de esta clase."), marca idempotente ("Tu asistencia ya estaba registrada."), docente ve "Presentes: 1" sin recargar en 5,5 s, edición de toma cerrada dentro de ventana OK (aviso "hasta las 23:55"), tras el fin: "La sesión terminó: las tomas quedaron cerradas. Las correcciones se hacen por justificación". Falló: PIN rotado se aceptó ~80 s después (H2-06); "Proyectar QR" cierra y abre tomas sin confirmar (H2-09). N-A: red fuera del campus (no simulable, la UI solo avisa "Solo funciona con la red Wi-Fi del campus UCO"), tope TOM_004 (4 de 20 tomas), planilla en vivo por estudiante para coordinador/decano (solo existe consolidado por grupo/sesión, sin controles de edición). |
| F-03 | PARCIAL | Aviso de falta al cerrar la sesión (23:54:55): contador "Mis Alertas" y tarjeta "Faltas por reclamar" aparecen SIN recargar en Mateo (3) e Isabella (2), con plazo hasta 06/12/2026 00:00. Reclamos con PDF y PNG OK, soporte descargable por el docente; aprobar/rechazar OK; docente no puede cambiar la decisión; estudiante no puede reclamar dos veces la misma toma (desaparece de "por reclamar"); retiro de reclamo OK. Sembrados: Mariana aprobada, Juan José rechazado, Luisa pendiente (sin tocar). Estado del reclamo NO se refleja en el estudiante sin recargar (H2-04). EICAR: archivo EICAR puro con extensión .pdf rechazado en el cliente ("El contenido del archivo no coincide con su extensión declarada") pero el reclamo se radicó igual SIN soporte (H2-07); EICAR incrustado en un PDF válido se aceptó ("cargado y analizado correctamente", H2-08, no concluyente). No ejecutados: .exe, archivo >5 MB, 0 bytes (el script cayó antes). Correos: pendiente orquestador. |
| F-04 | PARCIAL | Alertas de riesgo vigentes para mateo, laura, camila y valeria. Propuesta de cancelación de Brayan (`alejandro.cardenas`): 9 y 501 caracteres rechazados por el backend ("El motivo no tiene la longitud permitida." + código de referencia); válida OK; `sandra.ocampo` rechazó (motivo obligatorio): el caso queda cerrado y el docente ya no puede proponer de nuevo (el plan esperaba que sí, H2-10). Aprobación comprobada con Santiago (propuesta de `felipe.castano`, resuelta por `uco-coordinador`): la revisión sale de pendientes; `felipe.castano` no entra a la bandeja de coordinación (acceso denegado). Bandeja del decano: solo consulta (sin botones). El contador/lista de revisiones del coordinador NO sube sin recargar (H2-03). N-A: escalamiento al decano (A-3: regla vigente = decano solo consulta; el texto de confirmación aún dice "coordinador o decano", H2-11), nueva alerta real (no se llegó al umbral), `RCN_006`. |
| F-05 | PARCIAL | Alta pública por QR (`/matricula/qr`, token borrado de la URL, contraseña propia) crea cuenta y matrícula: "Verifica tu correo..."; sin verificar no se puede entrar ("Account is disabled" en inglés). Duplicado de documento/correo: "Ya tienes una cuenta registrada..." (H2-12). PIN con cuenta existente: `carlos.zapata` se matriculó; repetir: "Ya estás matriculado en este grupo."; `jeronimo.castano` rechazado "El estudiante no pertenece a ningún programa de este grupo" (grupo de Sistemas). Cupo lleno: no se abre la ventana (ERR_CUPO_SUPERADO). Cerrar la ventana invalida el PIN. Manual por `sebastian.toro`: alta nueva OK ("registrado(a) exitosamente"), correo repetido con otro documento rechazado ("El correo y el documento no corresponden al mismo usuario."). Sin bloqueo tras 6 PIN erróneos (H2-13). N-A: red fuera del campus. Pendiente orquestador: correos de activación/verificación. |
| F-06 | PARCIAL | Admin: "Facultad E2E Alta" + decano nuevo en un formulario (duplicados de documento/correo rechazados con mensaje; nombre con dígitos o HTML deja el botón deshabilitado). Admin cambia el decano a `andres.ospina`: tras navegar ve "Facultad E2E Alta" (el menú no cambió solo). El decano crea coordinador nuevo + "Programa E2E Alta" (un formulario). Desactivar ese coordinador con programa: "No se puede desactivar al coordinador mientras tenga un programa activo a cargo..." (correcto). `esteban.rendon` reactivado y entra a `/app/coordinador/sin-programa`. `lina.agudelo` vinculó un docente nuevo (documento repetido rechazado con "Ya existe una persona..."); la inactivación de vínculo con grupos advierte "Sus grupos actuales ... no cambian" (no se ejecutó). N-A: activación por enlace de decano/coordinador/docente nuevos (pendiente orquestador, por eso no se probó al nuevo coordinador vinculando docentes), asignar `mauricio.quintero` (no aparece en el directorio de otro decano y el admin no tiene pantalla de coordinadores), vincular docente existente. |
| F-07 | PARCIAL | Admisión de estudiante nuevo OK ("Estudiante admitido. La cuenta de acceso quedó en estado PENDIENTE_VERIFICACION", H2-14). No aparece en el listado ni en la búsqueda del admin hasta tener grupo, por lo que no se pudo corregir su identidad ni verlo en coordinador/decano (N-A). Los negativos (documento/correo repetido, programa inexistente) no se verificaron: el script dejó el botón deshabilitado por un fallo de mi selección del programa. |
| F-08 | PARCIAL | OK: SSE sin token en la URL; 0 peticiones API en 45 s de reposo (sin polling); tras cortar la red 12 s reconecta el SSE y recarga datos una sola vez; contadores del menú de solicitudes y de "Mis Alertas" cambian en 3-5 s; "Presentes" del docente 5,5 s. FALLA: lista de solicitudes (docente y coordinador), bandeja de reclamos del docente, estado del reclamo del estudiante, horarios del estudiante (cancelación), materias del estudiante (retiro), contador y lista de revisiones del coordinador: no cambian sin recargar (H2-03, H2-04). N-A: evento de grupo ajeno no llega a otro docente (no hay forma de observarlo por UI). |
| F-09 | OK | Admin agregó receso 2026-12-10 a 2026-2: "Aplicado: 11 clases canceladas"; docente y estudiante ven "Cancelada · Receso académico: Receso E2E F-09" (con otros tantos festivos "Día festivo"). Duplicado rechazado ("Ya hay un receso académico registrado para esa fecha en este período."). Quitar el receso no es posible por regla del sistema ("Un día que ya canceló clases no se puede retirar"): queda documentado. El coordinador solo ve recesos (Fase 1). El docente no vio el cambio sin recargar (sin recargar en 10 s, N/A por no haber pantalla abierta en esa semana). |
| F-10 | OK | `maria.rostagno`: ajustar horario con cruce rechazado (mensaje del backend), reprogramación 12-09 11-13 a 08-10 OK (sin mensaje de confirmación, H2-15), cancelación 12-14 con motivo: "Sesión cancelada. Estudiantes notificados: 2."; cancelar una sesión ya ejecutada (#2) rechazado: "La sesión ya terminó y tiene asistencia registrada; no se puede cancelar. Las correcciones se hacen por reclamo." (el menú sí ofrece la acción). Sin aval del coordinador. El estudiante no vio la cancelación sin recargar (H2-04). |
| F-11 | OK | `maria.rostagno` retiró a Isabella Montoya de Programación I G1 con motivo: "fue retirado del grupo", padrón "Inactivo" (conserva marcas), cupo liberado; Isabella ya no ve el grupo tras recargar (no en vivo, H2-04). La bandeja del docente conserva el reclamo como "Retirada por el estudiante". Notificación a estudiante/docente/coordinador: pendiente orquestador. |
| F-12 | PARCIAL | Auditoría (`/app/admin/sistema/auditoria`, usuario, hora, acción, correlación, resultado, "Ver metadatos"): figuran CREAR_SESION, APROBAR/RECHAZAR_SOLICITUD_SESION, ABRIR_TOMA_ASISTENCIA, ABRIR_QR_TOMA, REGISTRAR_ASISTENCIA_POR_TOKEN, REGISTRAR_ASISTENCIAS_TOMA, RESOLVER_SOLICITUD_REVISION_ASISTENCIA, DECIDIR/RESOLVER_REVISION_CANCELACION, CANCELAR_SESION, CREAR_RECESO_ACADEMICO, CREAR_DECANO, ACTUALIZAR_FACULTAD, ADMITIR_ESTUDIANTE, RETIRO_ESTUDIANTE_GRUPO, ABRIR/CERRAR_VENTANA_MATRICULA_QR, y los fallos (ERR_*). Sin contraseñas ni tokens en el rastro. No encontré entradas de: ajustar horario de sesión, registro de coordinador, matrículas por PIN/alta pública (H2-16). Rango >90 días no re-probado (Fase 1). |
| F-13 | PARCIAL | Con una pérdida sin revisión: `POST /admin/cierre-masivo` 409 `RCN_012` "Hay casos de pérdida por inasistencia pendientes; resuélvelos antes del cierre." pero la pantalla no muestra ningún mensaje (H2-01). `beatriz.arango` propuso y `juan.henao` aprobó la cancelación de Alejandro Pineda; el cierre de 2026-1 se ejecutó (historial: 18 estudiantes, 0 materias consolidadas, 18 aprobados, 0 reprobados, COMPLETADO; incoherente, H2-02). Re-ejecución: 409 `PER_009` "El período académico ya fue cerrado el 30/11/2026; el cierre masivo no se puede repetir." tampoco se ve en pantalla. No se cerró 2026-2. N-A: ver el efecto en la vista del estudiante (la lista de materias solo muestra 2026-2). |
| F-14 | Ver `fase2-correos.md` | 40 entradas con hora, destinatario original y asunto/tipo esperado. El orquestador debe contrastarlas con Gmail. |

## Datos de prueba creados en Fase 2 (para limpieza o consideración)
- Sesión extraordinaria #41 "E2E F01 hoy" (Programación I G1) y sesión #40 "Taller de refuerzo de ciclos" (21-nov, aprobada vencida) con asistencia 2/2 en #41 (4 tomas).
- Reprogramada 2026-12-09 (08:00-10:00) y cancelada 2026-12-14 en Programación I G1; receso 2026-12-10 (11 clases canceladas, irreversible).
- Isabella Montoya retirada de Programación I G1; reclamos de Mateo (toma 3 aprobada, toma 2 rechazada), de Isabella (retirado), de Mariana (aprobado) y Juan José (rechazado); Santiago y Alejandro Pineda con cancelación aprobada; Brayan con propuesta rechazada.
- `carlos.zapata` (uco-estudiante) y `tomas.arango` matriculados por PIN en Programación I G2 y Gestión de la Calidad G1 (cupo lleno); `e2e.matricula1` (QR), `e2e.manual1` (manual en Fundamentos de Programación G1), `e2e.est.alta`, `e2e.docente.alta`, decano `e2e.decano.alta` (sin facultad) y coordinador `e2e.coord.alta` (Programa E2E Alta, Facultad E2E Alta con decano `andres.ospina`); `esteban.rendon` reactivado.
- Período 2026-1 CERRADO (irreversible); 2026-2 sin cerrar.

## Hallazgos

### H2-01 La pantalla de Cierre masivo no muestra el mensaje de error del backend (Alta) — F-13
- Pasos: `uco-administrador` > Cierre masivo > Período 2026-1 > Ejecutar cierre definitivo > confirmar, con una pérdida sin revisión (y de nuevo con el período ya cerrado).
- Esperado: mensaje del backend visible (`RCN_012`: "Hay casos de pérdida por inasistencia pendientes; resuélvelos antes del cierre."; `PER_009`: "El período académico ya fue cerrado el 30/11/2026...").
- Obtenido: el diálogo se cierra y la pantalla queda igual; no hay toast, alerta ni texto (esperado 9 s). Respuesta 409 con el mensaje correcto en `POST /api/v1/admin/cierre-masivo`.
- Captura: `evidencia/fase2/9980172-f13-intento1.png`. Consola: solo "409". Capa: Frontend.

### H2-02 Acta del cierre masivo incoherente: 0 materias consolidadas y 0 reprobados (Alta) — F-13
- Pasos: tras aprobar la cancelación por pérdida (26,47 %) de Alejandro Pineda en Fundamentos de Administración (2026-1), ejecutar el cierre de 2026-1.
- Esperado: acta con materias consolidadas > 0 y al menos 1 reprobado por fallas (matrícula a `CI`).
- Obtenido: "ESTUDIANTES PROCESADOS 18, MATERIAS CONSOLIDADAS 0, APROBADOS 18 (100.0 %), REPROBADOS 0 (0.0 %), COMPLETADO" (id fe33354b-da25-40c2-a744-5eba9d63b4f6). No se pudo verificar el efecto en el estudiante porque su pantalla solo lista 2026-2.
- Captura: no (texto de la tabla del historial). Capa: Backend/BD (SP de cierre) y/o resumen.

### H2-03 Revisiones de cancelación no se actualizan en tiempo real (Alta) — F-04/F-08.6
- Pasos: `sandra.ocampo` con `/app/coordinador/revisiones-cancelacion` abierta; `alejandro.cardenas` propone la cancelación de Brayan.
- Esperado: contador del menú y lista cambian sin recargar (<15 s).
- Obtenido: tras 15 s lista "0 registros" y menú sin contador; tras recargar aparece "Revisiones de Cancelación 1" y el caso. Igual en el sentido inverso (docente tras el rechazo ya no ve "Decidir" solo al recargar).
- Captura: `evidencia/fase2/*-f04-sandra.png`. Capa: Frontend (suscripción al evento) o Backend (evento no emitido).

### H2-04 Listas y estados que no reaccionan al SSE (Media) — F-01, F-03, F-08, F-10, F-11
- Contador del menú sí cambia, la lista no: solicitudes de sesión (bandeja del coordinador con 4 pendientes y "Mostrando 1 a 2 de 2"; lista del docente con la aprobada aún "pendiente").
- Sin cambio en 12-15 s: reclamo del estudiante tras la resolución del docente (Mariana, Mateo), bandeja del docente tras radicar/retirar un reclamo (Mateo, Isabella; el menú "Justificaciones" no tiene contador), horarios del estudiante tras cancelar una sesión (Mateo), "Mis Materias" tras el retiro (Isabella). Todo aparece al recargar.
- Esperado: reflejo sin recargar (CONSTITUTION: reactividad SSE, sin polling). Capa: Frontend (no escucha el evento) o Backend (evento faltante).

### H2-05 Se puede aprobar una solicitud de sesión vencida y se cuentan solicitudes sin aprobar (Media) — F-01
- Pasos: aprobar "Taller de refuerzo de ciclos" (sábado 21-nov, 08:00-10:00, ya pasada).
- Obtenido: "La solicitud de sesión extraordinaria fue aprobada." y queda la sesión #40 en el grupo (sin asistencia, dentro del denominador). Además la solicitud pendiente "E2E pasada" del 10-ene-2026 aparece en el cronograma del decano de Ingeniería (`/app/decano/seguimiento/cronograma`) y la sesión de hoy figura aprobada sin pasar por el cronograma de coordinador (no se verificó). Esperado (A-4): rechazo por vencida. Capa: Backend.

### H2-06 El PIN de asistencia rotado sigue vigente más de 60 s (Media) — F-02
- Pasos: PIN 678563 mostrado a las 22:57:48, rotado a 22:58:48; Mateo lo usó a las ~22:59:10 (~80 s de antigüedad).
- Obtenido: "¡Listo! Tu asistencia quedó registrada." Esperado: rechazado (TTL 60 s). Capa: Backend (tolerancia de ventana de rotación).

### H2-07 Un archivo adjunto rechazado se descarta en silencio y el reclamo se radica sin soporte (Media) — F-03
- Pasos: adjuntar `eicar.pdf` (cadena EICAR pura): aviso "El contenido del archivo no coincide con su extensión declarada." ×3, "Radicar Reclamo" queda habilitado; al pulsarlo el reclamo REC-4B7A3CB7 se radica "Sin soportes".
- Esperado: no permitir enviar o avisar que se enviará sin soporte (la categoría Calamidad pide soporte según el catálogo "Soporte obligatorio"/lista). Capa: Frontend.

### H2-08 EICAR incrustado en un PDF se acepta como "analizado correctamente" (Media, no concluyente) — F-03
- Pasos: PDF con cabecera `%PDF-1.4`, la cadena EICAR en el cuerpo y `%%EOF`.
- Obtenido: "Archivo "soporte.pdf" cargado y analizado correctamente.", reclamo REC-58C5068E radicado con ese soporte descargable. Un antivirus puede no marcar EICAR incrustado; la prueba válida (archivo EICAR íntegro por la API) no es posible desde la UI porque el cliente exige tipo PDF/PNG/JPEG. Recomendación: probar ClamAV directo contra el endpoint. Capa: Backend/Infra.

### H2-09 "Proyectar QR" abre tomas sin confirmación (Media) — F-02
- Pasos: con una toma QR abierta pulsar "Proyectar QR" (cabecera) > "Código QR".
- Obtenido: cierra la toma abierta y crea otra (Toma 3 y Toma 4 por esa vía) sin el diálogo de confirmación de "Nueva toma" y sin reutilizar el QR abierto. Capa: Frontend.

### H2-10 Tras el rechazo del coordinador el docente no puede volver a proponer (Media, decisión de negocio) — F-04
- El plan esperaba que sí; el hub muestra "No hay decisiones pendientes" para Brayan (22,22 %). Confirmar si el cierre del caso es la regla vigente (DEC-065).

### H2-11 Texto de confirmación de propuesta menciona al decano como decisor (Baja) — F-04
- "...enviará la solicitud al coordinador o decano para que evalúe y decida..." contradice la decisión del 2026-11-18 (decano solo consulta). La bandeja del decano sí dice "La decisión final la toma el coordinador". Capa: Frontend (texto) / catálogo de mensajes.

### H2-12 El registro público revela si un documento o correo ya existe (Media) — F-05
- `/matricula/qr` con documento 1036100182 o correo `isabella.montoya@uco.edu.co`: "Ya tienes una cuenta registrada. Inicia sesión para completar tu matrícula." Permite enumerar cuentas sin autenticar. Capa: Backend.

### H2-13 No hay límite de intentos de PIN de matrícula (Media) — F-05
- 6 PIN inexistentes seguidos con un estudiante autenticado: siempre "El código de matrícula no es válido o ya no está disponible." sin bloqueo ni espera (PIN de 6 dígitos). Capa: Backend.

### H2-14 Mensajes con códigos crudos y nombre en mayúsculas (Baja) — F-07/F-06
- "La cuenta de acceso quedó en estado PENDIENTE_VERIFICACION." (código crudo en el aviso del admin) y no aparece en el listado ni en la búsqueda hasta que el estudiante tenga grupo (no se puede corregir su identidad). El decano nuevo se lista como "PRUEBA DECANO ALTAPRUEBA" (el resto en capitalización normal). Capa: Frontend/Backend.

### H2-15 Cambios sin confirmación visible o sin auditoría (Baja/Media) — F-10/F-12
- Reprogramar el horario de una sesión no muestra confirmación; en la auditoría no encontré entrada de ajuste de horario, de registro de coordinador ni de matrícula por PIN/alta pública.

### H2-16 Incoherencias de presentación (Baja)
- Toma manual muestra "N estudiante(s) por validar: no lograron registrarse con el QR o el PIN" (texto de QR en toma manual).
- Alerta de Brayan: columna "22.22 %" frente al texto "Llevas 21.05 %..." y "Si llegas al 20 %" estando ya en pérdida; Mateo/Camila/Valeria: 16.22 % vs 15.79 %.
- "Mis Grupos" del docente repite filas (Fundamentos de Programación G1 dos veces con el mismo grupo; Programación I G1 como dos grupos de períodos distintos) sin columna de período.
- Menú de "Acciones" de una sesión ya ejecutada ofrece "Cancelar sesión" (el backend lo rechaza correctamente).
- Al abrir las decisiones de un grupo cerrado (Fundamentos de Administración 2026-1) aparece el aviso "El grupo seleccionado no se encuentra habilitado para matrícula." sin relación con la acción.
- Cuenta sin verificar: Keycloak muestra "Account is disabled, contact your administrator." en inglés, sin pista de verificar el correo.
- Dos 401 en consola de estudiantes tras ~13 minutos de sesión abierta (token expirado en memoria).
- El SSE `/realtime/stream/usuario` se pide dos veces al cargar una pantalla.
