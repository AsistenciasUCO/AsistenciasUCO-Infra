# Resultados Fase 1 — Rol DOCENTE (2026-11-30, ~21:50-22:20 hora Colombia)

Cuentas usadas: `adriana.vargas` (escritura), `uco-docente`/`maria.rostagno`, `alejandro.cardenas`, `felipe.castano` (solo para obtener un id de grupo ajeno), `julian.hoyos`, `fernando.rios`, `liliana.mejia`.
Scripts: `harness/docente/*.mjs`. Evidencia: `evidencia/docente/` (prefijo numerico = marca de tiempo).
Totales: **18 OK / 3 FALLA / 3 N-A** (24 casos).

## Tabla de casos

| ID | Resultado | Nota |
| :-- | :-- | :-- |
| R-DOC-01 | OK | Dashboard: 3 asignaturas, 20 alumnos (14+3+3), semestre 2026-II. Durante la carga (~2,5 s) muestra "0"/"—"/"Sin datos" antes de las cifras (ver H-12). |
| R-DOC-02 | OK | Perfil de Adriana Lucía Vargas Botero, 4 vínculos activos (Admin., Contaduría, Industrial, Psicología). |
| R-DOC-03 | OK | Solo EST-201 G1 (14/35), IND-302 G1 (3/3 lleno), IND-301 G1 (3/30). La lista no tiene buscador, solo filtro de nivel. |
| R-DOC-04 | OK | Planilla paginada; Laura Cardona 16,22 % "En riesgo/Riesgo" (12 h sobre 74 h; denominador = todas las sesiones no canceladas). Cifra mostrada "12 h / 66 h" no cuadra con el % (H-8). |
| R-DOC-05 | OK | Padrón con buscador nombre/documento y paginación 15/30/50; no hay filtro por estado. Búsqueda sensible a tildes (H-6). |
| R-DOC-06 | N-A | HU044 ya no la opera el docente (DEC-022 §7: aforo solo coordinador/administrador). Verificado: "Info y alumnos" y el hub no tienen control de aforo ni observaciones. El plan está desactualizado. |
| R-DOC-07 | FALLA (Media) | Retiro de `emilio.bedoya` en Gestión de la Calidad G1 OK (motivo vacío rechazado "El motivo del retiro es obligatorio.", aviso "fue retirado del grupo", queda Inactivo, marcas conservadas, lista de grupos pasa a 2/3). Pero el padrón sigue mostrando "3 de 3 Cupos" y pestaña "Matrícula 3" tras recargar (H-5). |
| R-DOC-08 | FALLA (Media) | Fin<=inicio y título vacío bloqueados con mensaje; cruce rechazado ("La sesión se cruza con otra sesión del grupo o del docente en ese horario."). Fecha pasada y duración de 17 h se ACEPTAN y crean solicitudes pendientes (H-1, H-2). |
| R-DOC-09 | OK | Detalles, Ajustar horario y Cancelar sesión (motivo obligatorio, mín. 10 caracteres, confirmar deshabilitado) abren sin confirmar. |
| R-DOC-10 | OK | Navegación semana anterior/hoy/siguiente con fechas lun-dom; festivos "Cancelada · Día festivo: Independencia de Cartagena" (16-nov) e "Inmaculada Concepción" (8-dic). |
| R-DOC-11 | OK | `uco-docente`: 1 solicitud pendiente (Programación I G1, sáb 21-nov, la resuelve Natalia Gómez), contador del menú = 1; no aparece la de Cálculo G3. |
| R-DOC-12 | OK | REC-1FAEBAE3 (Mariana, Programación I G2). Búsqueda por nombre/asignatura/justificación OK; "Zapata" y "Fundamentos" vacío; filtro de estado OK; expediente abierto sin resolver. No hay filtro por grupo en la bandeja. |
| R-DOC-13 | N-A | Hoy (lun 30-nov) las sesiones EST-1 (11-13) y GCA-1 (16-18) ya cerraron (hora local ~22:00). Rama fuera de ventana verificada: "La ventana de asistencia de la sesión está cerrada.", Guardar/Nueva toma/Presente-Falta-Excusa deshabilitados. La rama en ventana queda para Fase 2. |
| R-DOC-14 | OK | GCA sesión #35 (30-nov 16-18): "La sesión ya finalizó; la asistencia solo puede modificarse mediante un reclamo", alumnos "Sin registrar", controles deshabilitados, 0 de 20 tomas. |
| R-DOC-15 | N-A | No hay toma abierta en la ventana (misma razón que R-DOC-13). |
| R-DOC-16 | OK | Abrir "QR / PIN de matrícula" abre la ventana (1 h); el PIN rota a ~60 s sin peticiones API (0 durante 70 s); "Cerrar matrícula" confirma; el PIN viejo en `/matricula/pin` responde "El código de matrícula no es válido o ya no está disponible. Solicítale al docente uno nuevo." |
| R-DOC-17 | OK | Botón de consulta deshabilitado sin datos; documento ya matriculado: "Ya está matriculado en este grupo" con Vincular deshabilitado; alta nueva: campos obligatorios, correo no válido y dominio no @uco.edu.co rechazados con mensaje; no se creó ningún alta. Defecto relacionado en H-7. |
| R-DOC-18 | FALLA (Media) | `alejandro.cardenas`, Ética y Humanismo G2, Brayan 21,05 %: el modal abre con "Mantener matrícula activa" ya seleccionada (H-4). No se confirmó la decisión. |
| R-DOC-19 | OK | `adriana.vargas` con id del grupo Bases de Datos G1 (felipe.castano) en `/app/asistencia?courseId=` y `/app/docente/grupos?grupo=`: cae a sus propios grupos, sin datos ajenos; reclamos: buscar "Mariana" vacío. |
| R-DOC-20 | OK | Cancelaciones por festivo con motivo visibles en Horarios y en la lista de sesiones; sin receso cargado (esperado hasta F-09). |
| R-DOC-21 | OK | `julian.hoyos` sin grupos: estados vacíos correctos. `fernando.rios`: ya tiene 2 grupos (Ética E2E prueba compartido, Psicometría G2), sin errores. Sin 5xx. |
| R-DOC-22 | OK | `liliana.mejia` (vínculo inactivo): ingresa, 0 grupos, estados vacíos, sin 5xx. |
| R-DOC-23 | OK | `/app/coordinador/*`, `/app/admin/*`, `/app/decano/*`, `/app/estudiante/*`, `/app/asistencia/qr` y `/pin` llevan a `/app/acceso-denegado` (403); ruta inexistente muestra 404. |
| R-DOC-24 | OK | Cerrar sesión lleva a `/login`; Atrás no recupera la sesión; `localStorage`/`sessionStorage` vacíos; ruta protegida redirige a login. |

## Datos creados que afectan a otras fases (importante)

Por los hallazgos H-1 y H-2 quedaron **3 solicitudes de sesión pendientes** de `adriana.vargas` en Estadística General G1, que ni el docente puede retirar ni se ven en su lista de pendientes tras recargar: "E2E larga" (jue 3-dic 06:00-23:00), "E2E pasada" (sáb 21-nov 10-12) y "E2E pasada" (sáb 10-ene-2026 10-12). Las resuelve Carlos Mario Jaramillo (coordinador de Industrial) y no deben tocarse en Fase 2 salvo para rechazarlas. Además, Emilio José Bedoya quedó retirado de Gestión de la Calidad G1 (previsto por el plan). La ventana de matrícula QR de Estadística G1 quedó cerrada.

## Hallazgos

### H-1 Sesión extraordinaria de duración excesiva se acepta (Media) — R-DOC-08
- Pasos: `adriana.vargas` > Estadística General G1 > "+ Nueva Sesión" > título "E2E larga", fecha 2026-12-03 (jueves sin clases), 06:00-23:00 > Crear Sesión.
- Esperado: rechazo por duración excesiva (plan). Obtenido: aviso "La sesión extraordinaria quedó registrada como solicitud pendiente de aprobación del coordinador del programa." y aparece la sesión #40 "Pendiente de aprobación" de 17 h.
- Evidencia: `evidencia/docente/3944809-nsesion-duracion_excesiva.png`, `4010538-solicitudes-tras.png`. Capa: Backend (y formulario del frontend, que solo valida fin > inicio).

### H-2 Sesión extraordinaria en fecha pasada se acepta (Media) — R-DOC-08
- Pasos: mismo formulario, fecha 2026-11-21 y luego 2026-01-10, 10:00-12:00.
- Esperado: rechazo con mensaje y sin solicitud. Obtenido: ambas quedan registradas como solicitud pendiente (mismo aviso verde). (El caso del 20-nov devolvió el aviso de cruce porque choca con Investigación de Operaciones del mismo docente; por eso se repitió con el 21-nov y el 10-ene.) Puede ser intencional (A-4, solicitudes vencidas), pero el plan espera rechazo. Capa: Backend.
- Evidencia: `4856445-planilla-tras-solicitudes.png`, `4880013-planilla-42.png`.

### H-3 Contadores del hub y la planilla incluyen solicitudes no aprobadas (Media) — R-DOC-08
- Tras H-1/H-2 el hub y la planilla de Estadística G1 pasan de "39 programadas · 31 ejecutadas · 4 canceladas" a "42 programadas · 33 ejecutadas · 4 canceladas": las dos solicitudes con fecha pasada cuentan como "ejecutadas" sin haberse dictado, y la planilla tiene 42 columnas (3 marcadas "PENDIENTE DE APROBACIÓN"). El % de inasistencia NO cambia (Antonia 5,71 % antes y después), así que la regla del 20 % se respeta; el defecto es de conteo mostrado. Capa: Backend (DTO de resumen) / Frontend.
- Evidencia: `4880013-planilla-42.png`.

### H-4 Decisión de inasistencia con "Mantener" preseleccionado (Media) — R-DOC-18
- Pasos: `alejandro.cardenas` > Mis Grupos > "Decidir →" > Decidir en Brayan Stiven Muñoz Arias > observar el modal "Decisión de Inasistencia".
- Esperado: ninguna acción preseleccionada. Obtenido: radio `MANTENER` con `checked=true` (confirmado en 2 ejecuciones); "Continuar" sigue deshabilitado hasta escribir motivo, lo que atenúa el riesgo.
- Evidencia: `4774904-cardenas-modal.png`, `4792639-decision-preseleccion-ok.png`. Capa: Frontend.

### H-5 Padrón sigue contando al retirado en cupos tras el retiro (Media) — R-DOC-07
- Pasos: Gestión de la Calidad G1 > Matrícula > Retirar a Emilio José Bedoya con motivo > recargar el padrón.
- Esperado: el cupo se libera. Obtenido: la lista de grupos muestra 2/3 y la cabecera "2 alumnos matriculados", pero el padrón mantiene "3 de 3 Cupos" y la pestaña "Matrícula 3"; la fila queda como "Inactivo" (no "Retirado").
- Evidencia: `4364038-retiro-ok.png`, `4374349-retiro-planilla.png`. Capa: Frontend (cálculo del contador del padrón) o Backend (total).

### H-6 Búsqueda del padrón y de la planilla sensible a tildes (Media) — R-DOC-05
- Pasos: Estadística G1 > Matrícula (o Planilla) > buscar "ramirez", "sofia", "velez" o "SOFIA".
- Esperado: coincidir con "Ramírez", "Sofía", "Vélez" (buscador predictivo HU052). Obtenido: 0 resultados; con tilde ("Ramírez", "Sofía", "Vélez") sí encuentra. Mayúsculas/minúsculas no importan. Capa: Backend o Frontend (normalización de búsqueda).

### H-7 Documento numérico mayor a 2.147.483.647 devuelve error genérico en la búsqueda de matrícula manual (Media) — R-DOC-17
- Pasos: Estadística G1 > Más > Matricular estudiante > CC > documento `2147483648` (o `3000000000`, `9999999999`) > Buscar.
- Esperado: "no encontrado" y ofrecer el alta. Obtenido: HTTP 400 `INVALID_REQUEST` "No fue posible interpretar la solicitud. Revise el formato y el tipo de los campos enviados." (`GET /grupos/{id}/estudiantes/busqueda?...&documento=2147483648`); con `2147483647` responde 200. Sugiere conversión a entero de 32 bits. Afecta a documentos largos (p. ej. PEP/CE). Capa: Backend.

### H-8 Fracción de horas no cuadra con el porcentaje (Baja) — R-DOC-04
- Planilla IOP: Laura Cardona "12 h / 66 h" y "16,22 %" (12/74 h; 66 h son las horas ejecutadas). La regla es correcta (denominador de todas las sesiones no canceladas) pero la fracción visible confunde. En Estadística G1: "4 h / 62 h" con 5,71 % (4/70). Evidencia: `3830253-iop-planilla.png`. Capa: Frontend/Backend (etiqueta).

### H-9 "Docente titular" vacío en Info y alumnos (Baja) — R-DOC-05
- En "Más > Info y alumnos" de Estadística G1 el campo "DOCENTE TITULAR:" aparece sin valor. Evidencia: `3596176-info.png`. Capa: Frontend/Backend.

### H-10 Menú de una sesión cancelada ofrece acciones de toma (Baja) — R-DOC-09
- Sesión #5 (cancelada por festivo) > Acciones: "Tomar asistencia", "Proyectar QR / PIN", "Ver detalles", "Ajustar horario" (solo falta "Cancelar sesión"). No se ejecutó ninguna acción. Capa: Frontend.

### H-11 Etiquetas inconsistentes en la toma (Baja) — R-DOC-14
- En tomas abiertas/cerradas se usa "Presente/Falta/Excusa" y, en sesiones sin toma, "Asistencia Normal/Sin Justa Causa/Excusa" con botón "Ausente"; la planilla usa AN/SJC/EX. Evidencia: `4604577-gca-hoy.png`. Capa: Frontend.

### H-12 Cifras en cero durante la carga (Baja) — R-DOC-01/03
- Dashboard y Mis Grupos muestran "0 asignaturas", "—" alumnos, "Sin datos" y tabla vacía ~2,5 s tras entrar, y luego cambian a 3/20. El plan pide estado de carga y no un 0 inventado. Capa: Frontend.

### Observaciones sin severidad
- `/app/asistencia` de un docente sin grupos (`julian.hoyos`) muestra "+ Nueva Sesión" y "Más" sin grupo seleccionado (no se probó pulsarlos).
- Errores de consola/HTTP del recorrido: únicamente los HTTP 400 de H-7 y los provocados por validaciones; sin 5xx.
- No ejecutado (reservado): resolver reclamos, decidir cancelaciones (Brayan quedó sin decidir), crear sesiones válidas, matricular.
