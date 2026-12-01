# Resultados Fase 1 - Rol DECANO (2026-11-30)

Cuentas usadas: `uco-decano` (Ingeniería), `paula.zuluaga` (Ciencias de la Salud, único escritor), `luz.cardona` (Económicas), `hernan.valencia` (Sociales), `andres.ospina` (sin facultad). Ningún dato de Fase 2 fue tocado. Escritura realizada: ninguna (R-DEC-16 se quedó en el formulario de alta y se canceló).

Scripts: `C:\Proyectos\GestionAsistencia\docs\pruebas-e2e-2026-11-30\harness\decano\` (d1 a d13). Capturas: `C:\Proyectos\GestionAsistencia\docs\pruebas-e2e-2026-11-30\evidencia\decano\`.

## Tabla de casos

| ID | Resultado | Nota |
| :--- | :--- | :--- |
| R-DEC-01 | OK | Cifras del servidor: 4 coordinadores, 10 docentes, 23 grupos, asistencia 96,38 %, período 2026-2. Ver H-4 (fila "Sin Programa Asignado"). |
| R-DEC-02 | OK | Perfil de Jorge Iván Restrepo Gil, Facultad de Ingeniería, solo lectura. |
| R-DEC-03 | OK | 3 programas y 4 planes; malla por semestres en plan 2024. El plan 2018 (inactivo) figura con 0 asignaturas. |
| R-DEC-04 | OK | 4 coordinadores (Natalia Gómez, Carlos Jaramillo, Diana Londoño, Mauricio Quintero). Búsqueda por documento y nombre correcta; filtro "Solo Inactivos" sin resultados. Paginación no aplica (4 registros). |
| R-DEC-05 | OK | 8 áreas de conocimiento en solo lectura (en la primera pasada aparecía "0" por carga; tras esperar, 8 resultados). |
| R-DEC-06 | FALLA | Cifras coherentes con la comparativa (ausentismo 3,62 %, 20 alumnos, 2 en riesgo, 1 en pérdida). Fallan estado de error/carga y el caso Kevin. Ver H-1 y H-2. |
| R-DEC-07 | OK | Comparativa de los 3 programas de Ingeniería únicamente; sumas de horas y de alumnos cuadran con los indicadores. |
| R-DEC-08 | OK | "Gestión de la Calidad G1" al 100 % (3/3). Aforos coherentes con matrículas. |
| R-DEC-09 | OK | Opciones completas de la facultad; cambio a período 2026-1 filtra grupos de ese período; sin NaN. |
| R-DEC-10 | OK | Cronograma carga 836 sesiones de la facultad. No verifiqué a fondo las marcas de extraordinaria y cancelada. |
| R-DEC-11 | OK | Búsqueda "Londoño" da solo Kevin; "Zapata" da Carlos y Emilio Bedoya; "Camila" da 0 en Ingeniería (correcto). Filtro de docentes por programa no probado. |
| R-DEC-12 | OK | 14 asignaturas de la facultad con planes y áreas; compartidas listadas. |
| R-DEC-13 | OK | Lista de 26 grupos; detalle de "Bases de Datos G1" carga sin 403 y sin botones de edición de asistencia. Ver H-5 (caption de cupo). |
| R-DEC-14 | OK | 3 períodos (2026-1 cerrado, 2026-2 activo, 2027-1 planeación) en solo lectura, sin botones de crear/editar. |
| R-DEC-15 | OK | Bandeja con 3 registros (Santiago, Kevin, Brayan) y filtros por estado. Solo lectura. No hay vista de detalle aparte: la fila muestra el detalle completo. |
| R-DEC-16 | N-A (BLOQUEADO) | Validaciones verificadas: nombre obligatorio, tipo obligatorio y coordinador obligatorio. El alta queda bloqueada porque la facultad de Salud no tiene coordinadores disponibles ("No hay coordinadores disponibles"). Se reasigna a F-06. Estado vacío correcto. |
| R-DEC-17 | OK | `andres.ospina` llega a `/app/decano/sin-facultad` con aviso "Aún no tiene una facultad asignada"; `/app/decano/mi-facultad/programas` por URL redirige allí; sin errores. |
| R-DEC-18 | OK | `hernan.valencia` ve solo 5 estudiantes de Psicología; "Zapata" da 0; grupo de Ingeniería responde "No tiene permisos para realizar esta operacion"; `esteban.rendon` aparece Inactivo. |
| R-DEC-19 | OK | `luz.cardona` ve Administración, Contaduría y Gerencia de Proyectos (3 programas, 4 coordinadores incl. "Sin Programa"); ningún dato de otras facultades. |
| R-DEC-20 | OK | No hay control de edición de asistencia en grupo detalle, cronograma ni directorio. `/app/asistencia`, `/app/docente/grupos`, `/app/admin/personas/decanos` y `/app/coordinador/asistencia` llevan a `/app/acceso-denegado` (403). |
| R-DEC-21 | OK | Cerrar sesión lleva a `/login`; Atrás y rutas protegidas piden login; localStorage y sessionStorage vacíos. |

Totales: **OK 19 / FALLA 1 / N-A 1** (21 casos).

## Hallazgos

**H-1. Sin estado de error ni reintento en Seguimiento > Indicadores (y carga sin indicador)**
- Severidad: Media.
- Pasos: abrir `/app/decano/seguimiento/indicadores` con `uco-decano` y responder HTTP 500 a `GET /api/v1/decano/indicadores` (simulado con interceptor de Playwright; el backend no falló realmente).
- Esperado: estado de error en la sección con mensaje del backend y botón "Reintentar"; mientras carga, indicador visible.
- Obtenido: aparece solo un toast ("Error de prueba", el mensaje de backend que se simuló), el panel queda en blanco y no hay botón de reintento. Durante la espera de respuesta lenta (8 s) el panel también queda en blanco, sin spinner ni texto de carga.
- Capturas: `C:\Proyectos\GestionAsistencia\docs\pruebas-e2e-2026-11-30\evidencia\decano\3948951-R-DEC-06-error-500.png` y `...\evidencia\decano\3900845-R-DEC-06-red-lenta-cargando.png`.
- Consola/red: `[http 500] GET http://localhost:8080/api/v1/decano/indicadores` y `Failed to load resource ... 500` (provocados a propósito).
- Capa probable: Frontend (componente de indicadores del decano sin estado de error ni reintento).

**H-2. Alumno con cancelación aprobada fuera de "En pérdida" del decano**
- Severidad: Media (requiere confirmar la regla; si la regla excluye a alumnos ya cancelados, pasa a N-A de criterio).
- Pasos: comparar `/app/decano/revisiones-cancelacion` con `/app/decano/seguimiento/comparativa` y los indicadores.
- Esperado (plan): Kevin Londoño (TDS, Cálculo Diferencial G3) se refleja en pérdida.
- Obtenido: la bandeja muestra a Kevin con pérdida de 25,71 % (límite 20 %) y cancelación aprobada, pero en la comparativa TDS muestra "EN PÉRDIDA 0" y el indicador general muestra "EN PÉRDIDA 1" (solo Santiago, de Sistemas).
- Capturas: `...\evidencia\decano\3898067-R-DEC-15-detalle-kevin.png`, `...\evidencia\decano\3955336-R-DEC-03-malla-2024.png` (contexto).
- Capa probable: Backend (SP `usp_consultar_kpis_decano` / comparativa por programa: excluye alumnos con matrícula cancelada). Confirmar criterio con producto.

**H-3. Alta de programa bloqueada en facultades sin coordinadores (informativo)**
- Severidad: Baja (dependencia de datos, no un defecto de pantalla).
- Pasos: `paula.zuluaga` > Mi facultad > Programas > Gestión de programas > "+ Nuevo programa".
- Obtenido: el selector de coordinador dice "No hay coordinadores disponibles" y el alta no se puede completar; el decano no puede crear un coordinador desde ese formulario. Validaciones de nombre, tipo y coordinador correctas.
- Capa probable: datos / flujo de negocio (depende de F-06).

**H-4. Fila "Sin Programa Asignado" en la tabla de programas del Dashboard**
- Severidad: Baja.
- Pasos: `uco-decano` > Panel Principal, tabla "Programas académicos de la facultad".
- Obtenido: aparece "Sin Programa Asignado" con su coordinadora, con 0 docentes y 0 grupos y el botón "Administrar Coordinación", igual que un programa real. Mismo caso con `luz.cardona`.
- Capa probable: Frontend (filtrar el pseudo-programa de la tabla).

**H-5. Etiqueta ambigua del cupo en el detalle del grupo**
- Severidad: Baja.
- Pasos: `uco-decano` > Directorio > Grupos > "Ver sesiones" en Bases de Datos G1.
- Obtenido: la tarjeta muestra "Aforo Ocupado 4 / 30" y debajo "Cupo Ofertado Facultad"; la etiqueta queda debajo del número y se lee como si describiera al de arriba.
- Captura: `...\evidencia\decano\3635565-R-DEC-13-detalle.png`.
- Capa probable: Frontend (texto/posición de la etiqueta).

## Observaciones sin falla
- R-DEC-15: no hay vista de detalle separada; el plan pedía "abrir detalle". La fila muestra todo el detalle.
- R-DEC-20: la comprobación de "sin control de edición" se hizo en las pantallas de grupo, cronograma y directorio; no se revisó cada subpantalla de Seguimiento.
- Sin errores de consola fuera de los provocados por la simulación de H-1 y los 403 esperados de R-DEC-18/20.
