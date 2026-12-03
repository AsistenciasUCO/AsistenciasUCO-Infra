# Decisiones de producto para las correcciones (2026-12-01, responsable del proyecto)

- **H-03:** el 403 de las cuentas nuevas lo resuelve el equipo de Seguridad: su componente asignará el rol al crear la cuenta. Asistencias no lo corrige.
- **H-05:** se mantiene DEC-077. Cualquier coordinador de un programa que incluya la asignatura compartida puede crear grupos de ella. Se cierra como comportamiento esperado.
- **H-24 y H-59:** "estudiante registrado" es todo estudiante vinculado a un programa, tenga o no grupos. Los listados y las tarjetas usan ese mismo universo.
- **H-40 y H-41:** el alta pública responde con un mensaje neutro, idéntico exista o no la cuenta; el aviso real llega por correo. El PIN de matrícula se bloquea tras 5 intentos fallidos en 15 minutos. Los dos valores son parámetros.
- **H-10:** `ASISTENCIA_QR/TOLERANCIA_SEGUNDOS` baja de 60 a 10 segundos.
- **Valores por defecto del orquestador (ajustables por parámetro):** la duración máxima de una sesión extraordinaria es de 6 h (H-21). Reprogramar una sesión avisa a los estudiantes solo si cambian la fecha o la hora (H-23).

## Decisiones del 2026-12-03 (hallazgos por confirmar)

- **H-17:** un alumno con la cancelación por inasistencia ya aprobada no cuenta como "En pérdida"; esa cifra son solo los casos por resolver. Los indicadores y la comparativa del decano muestran aparte una cifra de "Cancelados por inasistencia".
- **H-18:** "Mis Materias" del estudiante muestra también, en el período vigente, las materias canceladas por inasistencia (CI) y las retiradas, con etiqueta de estado y en solo lectura. No se agrega histórico de períodos anteriores.
- **H-19:** tras el rechazo del coordinador, el docente puede volver a proponer la cancelación solo cuando el porcentaje de inasistencia del alumno supera el que tenía al rechazarse la propuesta anterior.
- **H-35:** los parámetros de negocio de asistencia que hoy viven en SQL (días límite de justificación, umbrales de alerta, margen de retardo, tolerancia) se migran al Catálogo de Parámetros y se editan allí; la vista de respaldo del administrador queda en solo lectura.
