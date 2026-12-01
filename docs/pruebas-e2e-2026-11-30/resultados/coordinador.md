# Resultados Fase 1 — Rol COORDINADOR DE PROGRAMA

Fecha: 2026-11-30. Ejecutor: subagente E2E (Playwright + Chrome del sistema). Scripts en `harness/coordinador/`. Evidencia en `evidencia/coordinador/` (prefijo numérico = marca de tiempo).
Cuentas usadas: `lina.agudelo` (escritura), `uco-coordinador` (Sistemas, solo lectura; `coordinador.sistemas` no es un usuario de login válido, el login es `uco-coordinador`), `sandra.ocampo`, `diana.londono`, `carlos.jaramillo`, `juan.henao`, `ricardo.betancur`, `mauricio.quintero`, `claudia.montoya`, `esteban.rendon`.

**Total: 20 OK, 6 FALLA, 0 N-A (26 casos).**

## Tabla de casos

| ID | Resultado | Nota |
| :-- | :-- | :-- |
| R-COO-01 | FALLA | Dashboard "Estudiantes registrados" = 6; Estudiantes del Programa e Indicadores = 5 (ver H-01). |
| R-COO-02 | OK | Perfil de Lina María Agudelo Franco, CC 1036100049, Psicología, vínculo "Coordina" activo. |
| R-COO-03 | FALLA | La pestaña Grupos no tiene búsqueda ni selector de período; mezcla 2026-1 y 2026-2 sin columna período (ver H-04). |
| R-COO-04 | OK | "Psicometría G2" (fernando.rios, 2026-2, lun 08-10) creado; cruce con grupo del docente, franja propia y hora fin <= inicio rechazados; código duplicado rechazado (mensaje genérico, H-06). No existe campo de cupo: caso de cupo 0/negativo N-A dentro del caso. |
| R-COO-05 | FALLA | El filtro por carácter (Optativa) no filtra la pestaña "Grupos del período"; solo el catálogo curricular (ver H-05). Las 6 asignaturas de Psicología son correctas. |
| R-COO-06 | FALLA | El coordinador de Psicología pudo crear un grupo de "Ética y Humanismo" (POST 201) que queda con responsable Psicología; los grupos existentes sí muestran "Lo gestiona Ingeniería de Sistemas" (ver H-02). |
| R-COO-07 | OK | Los 6 docentes de Psicología con ficha e historial de grupos; ningún docente de otro programa. |
| R-COO-08 | OK | "Editar datos" abre el formulario y se cancela sin guardar; "Desactivar" muestra diálogo con aviso (grupos actuales no cambian); cancelado, sin escritura. |
| R-COO-09 | OK | Períodos 2026-1/2026-2/2027-1 solo consulta ("Los períodos los administra la institución"); sin crear/editar/eliminar (A-5: el coordinador no edita períodos). |
| R-COO-10 | OK | Consolidado por cohorte/materia/docente, fila expandible, ficha y bitácora de Valeria (15,79 %, 6 faltas, RIESGO). Porcentaje por horas del período. |
| R-COO-11 | OK | Ninguna pantalla (Asistencia, Indicadores, ficha, bitácora) ofrece controles de editar/registrar asistencia. `PUT /coordinador/asistencia` responde 404. |
| R-COO-12 | OK | Semáforo: Valeria ÁMBAR/RIESGO, 0 pérdidas; permanencia 100 %. Nivel viene del servidor. |
| R-COO-13 | FALLA | Total 5 (API `estaActivo=false` = 0); `miguel.rojas` (sin grupos) no aparece, aunque el KPI del dashboard cuenta 6 (ver H-01). Ficha de martin.franco OK. |
| R-COO-14 | FALLA | Plan 2027 creado/editado (año 2028 y vuelta a 2027), vacío y <=0 bloqueados con mensaje; pero se aceptan años 1800 y 20271 (ver H-03). No hay campos de nombre/créditos en el formulario (solo INP). |
| R-COO-15 | OK | Inactivar/activar plan E2E persiste y se refleja ("INACTIVO"/"VIGENTE"); no hay diálogo de confirmación (H-07). |
| R-COO-16 | OK | +Semestre/-Semestre OK; quitar semestre con asignaturas rechazado (mensaje genérico, H-06); tope de 10 semestres rechazado con mensaje claro. |
| R-COO-17 | OK | "Asignatura E2E" (E2E-001, 3 créditos, 4 h) creada; créditos negativos y horas 0 rechazados; código duplicado (E2E-001 y PSI-301) rechazado (genérico, H-06); edición a 4 créditos/6 h persiste y se refleja en la malla. |
| R-COO-18 | OK | Inactivar/activar "Asignatura E2E" OK; inactivar "Psicometría" rechazado: "No puedes inactivar la asignatura: tiene grupos en el período vigente o en períodos futuros." |
| R-COO-19 | OK | El coordinador solo ve recesos ("Ver receso", sin editor); 2026-2 no tiene días de receso. |
| R-COO-20 | OK | `uco-coordinador`: las 2 solicitudes sembradas pendientes (Programación I G1, Cálculo Diferencial G3), contador del menú = 2; no se aprobó ni rechazó. Fechas 20/21-nov ya vencidas y aún "Pendiente de aprobación" (A-4). |
| R-COO-21 | OK | Sistemas: Santiago propuesta pendiente (26,32 %); Contaduría: Brayan "Pendiente de decisión del docente" (visible al quitar "Solo pendientes"); TDS: Kevin "Cancelación aprobada / Resuelta". Cada coordinador solo ve los suyos. Sin resolver nada. |
| R-COO-22 | OK | Jaramillo (Industrial: Tomás, Emilio, Laura, Jerónimo, Sara, Antonia), Henao (Administración) y Betancur (4 estudiantes, Gerencia de Proyectos) solo ven su programa; Camila Villa aparece en Henao y en Ocampo; Laura Cardona solo en Jaramillo. |
| R-COO-23 | OK | `mauricio.quintero` y `claudia.montoya`: aviso "Aún no tiene un programa asignado" y toda URL de coordinador redirige a `/app/coordinador/sin-programa`; sin errores 5xx (el menú sigue mostrando todos los ítems, H-10). |
| R-COO-24 | OK | `esteban.rendon`: Keycloak responde "Account is disabled, contact your administrator." (en inglés, H-09); no entra. |
| R-COO-25 | OK | `diana.londono`: menú de coordinación + docente; dashboard de TDS; Mis Grupos solo "Pruebas de Software G1"; consolidado de coordinación aparte; sin escritura. |
| R-COO-26 | OK | `/app/admin/...`, `/app/decano/...`, `/app/docente/grupos`, `/app/asistencia` → `/app/acceso-denegado`. Plan de Sistemas por URL: API 403/404 sin datos; la UI queda en "Cargando información del plan de estudio…" sin mensaje (H-08). |

## Hallazgos

**H-01 (Media) — Conteo de estudiantes incoherente entre pantallas (R-COO-01, R-COO-13)**
- Pasos: `lina.agudelo` → Panel Principal; comparar "Estudiantes registrados" con `/app/coordinador/estudiantes` e `/app/coordinador/indicadores`.
- Esperado: misma cifra (6 si `miguel.rojas`, sin grupos, pertenece al programa) y `miguel.rojas` visible en el padrón sin grupos.
- Obtenido: dashboard = 6 (`GET /coordinador/indicadores` → `estudiantesRegistrados: 6`); padrón = 5, Total/Activos 5, Inactivos 0 y indicadores `totalEstudiantes: 5`. Miguel Rojas no aparece en ninguna lista del coordinador.
- Captura: `evidencia/coordinador/` (Estudiantes del Programa, ver `5316364-ficha-martin.png`). Consola/HTTP: sin errores.
- Capa probable: BD (SP/vista de padrón filtra por matrícula/grupo) o Backend.

**H-02 (Alta) — Coordinador crea grupos de una asignatura compartida (R-COO-06; DEC-077)**
- Pasos: `lina.agudelo` → Programa > Grupos > Nuevo grupo → Asignatura "INS-102 - Ética y Humanismo", código 77, nombre "Ética E2E prueba compartido", docente fernando.rios, sábado 08:00-10:00 → Guardar.
- Esperado: rechazo o asignatura no ofertada; los grupos de asignaturas compartidas los gestiona solo el coordinador del programa responsable (Sistemas).
- Obtenido: `POST /grupos` 201; el grupo queda con responsable "Psicología" y botón "Editar". El selector de asignatura ofrece las 5 compartidas.
- Captura: `3821625-grupo-compartida.png`, `3854910-lista-p2.png`. Consola/HTTP: ninguno.
- Capa probable: Backend/BD (validación de responsable de asignatura compartida al crear grupo) y Frontend (selector).
- Residuo en datos: grupo "Ética E2E prueba compartido" (docente fernando.rios) sin forma de eliminarlo desde la UI.

**H-03 (Media) — Plan de estudio sin validación de rango del INP/año (R-COO-14)**
- Pasos: Planes de Estudio > Nuevo Plan > INP 1800 y 20271 > Registrar Plan.
- Esperado: rechazo de años fuera de un rango razonable.
- Obtenido: "Plan de estudio registrado." (POST 200) para 1800 y 20271; solo se rechazan vacío, 0 y negativos.
- Captura: `3911408-plan-1800.png`, `3925363-plan-20271.png`.
- Capa probable: Backend/BD (y Frontend).
- Residuo: planes INP-1800 e INP-20271 (dejados INACTIVOS); plan E2E INP-2027 activo con asignatura E2E-001 y semestres.

**H-04 (Media) — Pestaña Grupos sin búsqueda ni selector de período; períodos mezclados (R-COO-03)**
- Pasos: Programa > Grupos.
- Esperado: búsqueda por nombre/código/asignatura y cambio de período 2026-1/2026-2.
- Obtenido: solo paginación; la lista mezcla períodos sin columna período, por lo que "Psicología del Desarrollo Grupo 01" aparece dos veces (2/30 y 3/30, uno de 2026-1). La pestaña Materias titula "Grupos activos en el período 12/13" y calcula ocupación 116/328 con grupos de 2026-1.
- Captura: `3854910-lista-p2.png`. Capa probable: Frontend (y Backend si no filtra por período).

**H-05 (Media) — Filtro "Carácter" no se aplica a "Grupos del período" (R-COO-05)**
- Pasos: Programa > Materias > filtro "Optativa".
- Esperado: solo grupos de asignaturas optativas (Constitución Política).
- Obtenido: el catálogo curricular pasa a 1 asignatura, pero la tabla de grupos sigue mostrando Cátedra, Estadística, Ética, etc. (14 grupos).
- Captura: `5258124-materias-catalogo.png`. Capa probable: Frontend/Backend.

**H-06 (Media) — Mensaje genérico y sin tildes en conflictos 409**
- Pasos: duplicar código de grupo (Psicometría 2), año de plan 2024, código de asignatura PSI-301/E2E-001, o quitar un semestre con asignaturas.
- Esperado: mensaje específico de negocio ("el código ya existe", "el semestre tiene asignaturas") con ortografía correcta.
- Obtenido: "La operacion genera un conflicto con el estado actual." (HTTP 409) en los cuatro casos.
- Captura: `3755330-grupo-codigo-duplicado.png`, `4491332-quitar-sem-con-asig.png`. Capa probable: Backend (catálogo de mensajes / traducción de DBCODE).

**H-07 (Baja) — Inactivar plan de estudio sin confirmación (R-COO-15)**
- Pasos: Planes de Estudio > Más acciones > Inactivar plan.
- Esperado: diálogo de confirmación con aviso de impacto (otros diálogos de la app sí lo tienen: inactivar asignatura, desactivar docente).
- Obtenido: el plan se inactiva de inmediato con un clic. El menú de Plan 2024 no se ejecutó para no afectar datos reales.
- Captura: `4635084-plan-2024-dialogo.png`. Capa probable: Frontend.

**H-08 (Baja) — Plan de otro programa queda en "Cargando…" (R-COO-26)**
- Pasos: `lina.agudelo` → `/app/coordinador/planes-estudio/7503cce7-a760-5af8-a2f6-c98638761371/editar` (y `/malla`) (plan de Sistemas).
- Esperado: acceso denegado o mensaje de no encontrado.
- Obtenido: la API responde 403/404 (correcto, sin datos) pero la UI queda indefinidamente en "Cargando información del plan de estudio…". Consola: error 404 de recurso.
- Captura: `5546536-plan-ajeno-editar.png`. Capa probable: Frontend.

**H-09 (Baja) — Textos sin pulir**
- Inactivo `esteban.rendon`: Keycloak muestra "Account is disabled, contact your administrator." en inglés (`5150060-login-esteban.rendon.png`).
- Componentes de formación en minúsculas y sin tilde ("basicas", "especificas", "institucionales") y área "Ingenieria de Software" en el formulario de asignatura.
- El código de plan se muestra como "INP-2024" y la columna "Créditos" del dashboard repite el total de la malla sin etiqueta de unidad.

**H-10 (Baja) — Menú de coordinador sin programa (R-COO-23)**
- Con `mauricio.quintero`/`claudia.montoya` el menú muestra todos los ítems de coordinación aunque todos redirigen a `/app/coordinador/sin-programa`.
- Capa probable: Frontend.

**H-11 (Media, probable) — Un grupo nuevo genera sesiones del día ya transcurridas (R-COO-04)**
- Pasos: crear "Psicometría G2" (lun 08:00-10:00) a las ~22:00 del lunes 30-nov.
- Esperado: sesiones desde el próximo horario futuro.
- Obtenido: el KPI "Vencidas sin registro" de Psicología pasó de 0 a 3 y "Cumplimiento" de 100 % a 98,78 % tras crear los dos grupos (el cálculo previo del formulario decía "Se programan 2 (4 h)" y "se programan desde 2026-11-30"). Hipótesis: la sesión de hoy 08:00-10:00 quedó como vencida sin registro. No verificado el desglose por grupo.
- Capa probable: BD/Backend (generación de sesiones). Confirmar en Fase 2 con sesiones de F-01.

## Observaciones sin hallazgo
- `carlos.jaramillo` muestra 3 solicitudes de sesión pendientes (el plan sembraba 2 para Sistemas); probablemente creadas por otra campaña/agente, no investigado.
- `ricardo.betancur`: una carga completa de página redirigió una vez a `/login` en una corrida; no se reprodujo en 2 reintentos (flaco, no reportado como falla).
- A-3/A-5: el coordinador no puede editar períodos ni recesos (solo "Ver receso"). El decano no se probó aquí.
- Datos creados en Fase 1 (cuenta Lina): grupos "Psicometría G2" y "Ética E2E prueba compartido" (docente fernando.rios, 2026-2), planes INP-2027 (activo, con E2E-001 y semestres), INP-1800 e INP-20271 (inactivos); `fernando.rios` ya tiene 2 grupos para los casos R-DOC-21.
