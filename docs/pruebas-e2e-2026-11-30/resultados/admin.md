# Resultados E2E Fase 1 - ADMINISTRADOR (`uco-administrador`)

Fecha: 2026-11-30. Navegador: Chrome del sistema (Playwright, headless). Scripts: `harness/admin/*.mjs`. Evidencia: `evidencia/admin/` (capturas `<epoca>-<ID>*.png`) y `evidencia/admin/bitacora.log`.

Resumen: **OK 18 - FALLA 3 - N-A 5** (26 casos).

## Tabla de casos

| ID | Resultado | Nota |
| :--- | :--- | :--- |
| R-ADM-01 | OK | Tarjetas cargan tras el estado "Cargando...": 4 facultades, 4 decanos, 7 programas, 96,42 %. Ver H-5 (Baja): "4 de 4 registrados" con 5 decanos listados. |
| R-ADM-02 | OK | Perfil de Gabriel Esteban Velez Uribe, CC 1017445500, solo lectura (durante la carga muestra un instante "Usuario Institucional"/"Consultando..."). |
| R-ADM-03 | OK | 4 facultades (Salud 0 programas, Sociales 1, Economicas 3, Ingenieria 3); "Ver Programas" lista programas (no baja hasta el plan); filtros por estado y buscador presentes. |
| R-ADM-04 | N-A | El formulario "Nueva Facultad" exige decano titular (campo obligatorio); no se puede crear "sin decano" sin consumir a Andres Ospina (reservado F-06). Validaciones probadas sin guardar: nombre vacio rechazado con mensaje, maxlength corta a 50 (silencioso, hay leyenda 3-50). HTML no probado hasta guardar. Ver H-6. |
| R-ADM-05 | N-A | Depende de R-ADM-04 (no existe la facultad E2E). Menu "Mas" ofrece Editar / Cambiar decano(a) / Desactivar facultad; no se ejecuto sobre las 4 reales. |
| R-ADM-06 | OK | "Registrar decano > Buscar en el directorio": busqueda por servidor (Enter), total real (15), paginacion, "sin resultados"; sin contrasena (activacion por enlace). No se vinculo a nadie. |
| R-ADM-07 | OK | 5 decanos con su facultad; Andres Ospina "Sin Facultad Asignada". |
| R-ADM-08 | FALLA | Ficha e historial por grupo OK (Santiago: 17 matriculas, 1 en perdida). Pero: Miguel Rojas no aparece (41 listados vs "42 registrados" en Indicadores) y no se marca "correo sin verificar" (Jeronimo, Lorena). Ver H-1, H-2. |
| R-ADM-09 | OK | Corregir identidad de marcela.duque: cambio de segundo apellido persiste y se revierte; documento duplicado rechazado ("ya esta registrado para este tipo de identificacion"); nombre vacio o sin motivo deshabilitan Guardar; caracteres no permitidos rechazados con mensaje del backend. Auditado (`CORREGIR_IDENTIDAD_ESTUDIANTE`). |
| R-ADM-10 | FALLA | Filtros por facultad/programa/estado/vinculo OK (15 con vinculo activo, 16 con todos, Liliana solo con "Sin vinculo activo"). La busqueda es sensible a tildes: "julian" -> 0, "Julián" -> 1. Ver H-3. |
| R-ADM-11 | OK | 22 asignaturas, compartidas muestran varios planes, areas/componentes visibles (solo consulta). Misma sensibilidad a tildes (H-3). |
| R-ADM-12 | OK | Instituciones: solo una fila, sin botones de crear/editar/alternar. |
| R-ADM-13 | OK | `MATRICULA_QR.DURACION_MAXIMA_MINUTOS` 60->45->60 (restaurado). Negativo, 0 y 999999: "El valor esta fuera del rango permitido"; decimal: "no tiene el tipo requerido"; vacio o motivo <10: Guardar deshabilitado. Historial y auditoria correctos. Catalogo de Parametros apagado: se usa la vista de respaldo (esperado, 502 en consola). |
| R-ADM-14 | N-A | Catalogos "solo consulta" por diseno (HU153/154 reducidas a consulta, decision 2026-11-04); no hay alta/edicion/inactivacion. Se verificaron los 6 catalogos. |
| R-ADM-15 | N-A | Estados (y `/app/admin/estados` -> catalogos?catalogo=estados-reclamo) son solo consulta; no hay modificacion. |
| R-ADM-16 | N-A | Festivos: solo consulta (2026: 19, 2027 cargados, fuente CALENDARIOS_NACIONALES) y "Recargar ano"; no existe alta/baja manual. No se pulso "Recargar ano". |
| R-ADM-17 | OK | Plantillas (22), cola (183 entregadas, 0 pendientes) y servicio "Operativo" cargan sin secretos SMTP; no se envio ningun correo de prueba. |
| R-ADM-18 | OK | 8 areas, solo consulta. |
| R-ADM-19 | FALLA | Crear "2027-2 E2E" (fin calculada 16 semanas), solape con 2027-1 y nombre duplicado rechazados (409 con mensaje claro de cruce), editar fechas OK, eliminar el vacio OK. Eliminar 2026-2 se rechaza pero con mensaje generico "La operacion genera un conflicto con el estado actual." Ver H-4. (Fecha fin anterior a inicio no es posible: se calcula sola.) |
| R-ADM-20 | OK | 3 recesos de 3 dias agregados y retirados; duplicado rechazado ("Ya hay un receso academico registrado para esa fecha"); fuera del periodo: Agregar deshabilitado con "La fecha debe estar dentro del periodo". |
| R-ADM-21 | OK | Auditoria lista todas las escrituras (usuario, hora, peticion, correlacion, resultado); rango >90 dias o desde>hasta rechazado con mensaje. Ver H-8 (Baja). |
| R-ADM-22 | OK | Sin periodo el boton esta deshabilitado; con periodo abre confirmacion irreversible; Cancelar no ejecuta nada; historial "Aun no hay cierres masivos". Ver H-7 (Baja). |
| R-ADM-23 | OK | KPI coherentes, sin NaN; Salud "Sin datos"; tendencia semanal/mensual presente. |
| R-ADM-24 | OK | Seguridad UCO carga el componente (resumen 164 asignaciones, 263 recursos); Mensajes muestra aviso "Error HTTP 502 ... Reintentar" (MessageUcoLab apagado); las entradas de menu permanecen. Ver H-9 (Baja). |
| R-ADM-25 | OK | `/app/docente/grupos`, `/app/coordinador/asistencia`, `/app/decano/mi-facultad`(+/programas), `/app/estudiante/alertas`, `/app/asistencia`, `/app/coordinador/planes-estudio` -> `/app/acceso-denegado`; ruta inexistente -> 404. |
| R-ADM-26 | OK | Cerrar sesion -> /login; Atras y reabrir ruta protegida siguen en /login; `localStorage`/`sessionStorage` vacios (sin tokens). |

## Datos de Fase 1 creados/modificados por este agente
- Periodo "2027-2 E2E" (con 3 recesos): creado y eliminado (estado final: 2026-1, 2026-2, 2027-1 intactos).
- Parametro `MATRICULA_QR.DURACION_MAXIMA_MINUTOS`: 60 -> 45 -> 60 (restaurado; 2 filas en su historial).
- `marcela.duque`: segundo apellido cambiado y revertido ("Arango").
- No se creo la "Facultad E2E Admin" (ver R-ADM-04). No se ejecuto cierre masivo.

## Hallazgos

### H-1 (Media) Estudiante sin grupos no aparece en Personas > Estudiantes (R-ADM-08)
- Pasos: admin -> `/app/admin/personas/estudiantes` -> buscar "Miguel" y "Rojas" (tambien listado completo a 50 por pagina: 41 correos).
- Esperado: 42 estudiantes (el plan y Indicadores dicen "41 de 42 registrados"); `miguel.rojas` (sin grupos) debe poder buscarse/corregirse por el administrador.
- Obtenido: 41 estudiantes; `miguel.rojas` no figura (0 resultados).
- Captura: `evidencia/admin/*-R-ADM-08.png`. Sin errores 5xx. Capa probable: BD/Backend (vista/SP del listado filtra por matricula).

### H-2 (Media) No se distingue "correo sin verificar" y la busqueda no cubre correo (R-ADM-08)
- Pasos: buscar "Jeronimo" y "Taborda"; abrir "Ver ficha"; buscar `santiago.restrepo@uco.edu.co`.
- Esperado: `jeronimo.castano` y `lorena.taborda` marcados "correo sin verificar" (plan); busqueda por correo.
- Obtenido: ni lista ni ficha muestran estado de verificacion; buscar por correo da 0 (el placeholder dice solo "nombre o documento").
- Captura: `evidencia/admin/*-R-ADM-08-jeronimo.png`. Capa probable: Backend/Frontend (DTO sin campo de verificacion).

### H-3 (Media) Busquedas sensibles a tildes (R-ADM-10, R-ADM-11, R-ADM-08)
- Pasos: Docentes buscar "julian" (0) vs "Julián" (1); Asignaturas "Etica" (0) vs "Ética" (1), "calculo" (0) vs "Cálculo" (1); Estudiantes "castano" (0) vs "Castaño" (1), "jeronimo" (0).
- Esperado: busqueda insensible a tildes (los usuarios escriben sin acento).
- Obtenido: 0 resultados sin tilde; reproducido en tres listados y varias veces.
- Capa probable: BD (collation/LIKE con `_CS_AS`/`_AS`) o Backend.

### H-4 (Media) Mensaje generico al eliminar un periodo con grupos (R-ADM-19)
- Pasos: Configuracion > Periodos -> Eliminar 2026-2 -> confirmar (repetido 3 veces).
- Esperado: rechazo con mensaje de la regla ("tiene grupos o sesiones").
- Obtenido: alerta "La operacion genera un conflicto con el estado actual." (sin tilde, no explica la causa); la auditoria registra `CONFLICT` generico en lugar de codigo de negocio. El periodo no se elimina (correcto).
- Captura: `evidencia/admin/*-R-ADM-19-elim-2026-2.png`. HTTP 409 `DELETE /api/v1/admin/periodos-academicos/{id}`. Capa probable: Backend/BD (falta codigo de negocio en el SP) y catalogo de mensajes.

### H-5 (Baja) Cifras de universo inconsistentes en tarjetas (R-ADM-01 / R-ADM-23)
- Dashboard "Decanos en ejercicio 4 de 4 registrados" cuando Personas > Decanos lista 5 (Andres Ospina sin facultad); Indicadores "Docentes con grupo activo 14 de 14 registrados" cuando hay 15 docentes con vinculo activo (16 en total).
- Capa probable: Backend (denominador).

### H-6 (Baja) Plan vs producto: la facultad exige decano (R-ADM-04/05)
- El formulario "Nueva Facultad" marca decano como obligatorio ("toda facultad institucional debe contar con un decano titular"). Para crear una facultad "sin decano" solo sirve "Registrar decano > Sin facultad por ahora" (F-06). Se sugiere ajustar el plan (mover 04/05 a F-06). Ademas el nombre se corta en 50 caracteres sin aviso (solo la leyenda 3-50).

### H-7 (Baja) Cierre masivo preselecciona el periodo 2026-1 (R-ADM-22)
- La lista de periodos abre con "Periodo 2026-1" ya elegido (cerrado, objetivo de F-13); la accion es irreversible aunque pide confirmacion. Sugerido: opcion vacia inicial.

### H-8 (Baja) Auditoria: filtro por accion exacto y sin filtro por usuario (R-ADM-21)
- "PARAMETRO"/"FACULTAD" parciales dan 0; solo coincide el nombre completo (`ACTUALIZAR_PARAMETRO`). El plan pide filtro por usuario: no existe (hay accion, correlacion, resultado, tipo).

### H-9 (Baja) CSP bloquea Google Fonts en el widget de Mensajes (R-ADM-24)
- Consola: "Loading the stylesheet 'https://fonts.googleapis.com/css2?...' violates the following Content Security Policy directive: style-src 'self' 'unsafe-inline' http://localhost:5175". Solo estetico; el widget funciona (aviso 502 esperado con MessageUcoLab apagado).

## Observaciones sin hallazgo
- Errores HTTP 5xx del producto: ninguno. Los 502 de consola corresponden a Catalogo de Parametros y MessageUcoLab apagados (esperado); los 400/409 son rechazos de validacion provocados.
- Plan: el total de estudiantes y los "42" dependen de H-1; Catalogos/Estados/Festivos/Instituciones/Areas son solo consulta por decision de producto (R-ADM-14/15/16 deberian reescribirse como "verificar ausencia de controles").
