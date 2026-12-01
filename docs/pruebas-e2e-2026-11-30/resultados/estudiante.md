# Resultados Fase 1 — rol ESTUDIANTE (R-EST-01 a R-EST-22)

Fecha: 2026-11-30. Entorno: laboratorio local (SPA http://localhost:4200, API http://localhost:8080). Sin escrituras: cuentas de lectura; durante las sesiones de lectura se bloquearon en el contexto todas las peticiones no GET a `/api/**` (ninguna se disparó). Capturas en `evidencia/estudiante/` (prefijo = marca de tiempo).

Conteo: **OK 16 · FALLA 5 · N-A 1** (22 casos).

## Tabla de casos

| ID | Resultado | Nota |
| :--- | :--- | :--- |
| R-EST-01 | OK | Perfil de Carlos Andrés Zapata Gómez, Ingeniería de Sistemas, solo lectura. |
| R-EST-02 | OK | 6 materias con sesiones paginadas (39 sesiones). El plan lista 5; la lista real incluye Programación I. Denominador: ver H-01. |
| R-EST-03 | OK | Estados con nombre (Presente, Ausente, Cancelada con motivo festivo); sin códigos crudos. |
| R-EST-04 | OK | Santiago: "Pérdida" 26.32 % y mensaje de pérdida. Cifra con etiqueta inconsistente (H-01). |
| R-EST-05 | OK | Mateo: 15.79 % "En riesgo", alerta "Advertencia" en Cálculo Diferencial. |
| R-EST-06 | OK | Santiago: 2 alertas de pérdida; Mateo: 1 de riesgo. El contador del menú no se verificó. |
| R-EST-07 | OK | Carlos: sin alertas; no aparece sección "Faltas por reclamar" con tarjetas (esperado vacío). |
| R-EST-08 | OK | Horarios por semana con fechas, extraordinarias y canceladas con motivo. |
| R-EST-09 | OK | Plan Ingeniería de Sistemas: 9 semestres, 27 créditos (suma verificada). |
| R-EST-10 | OK | `/app/estudiante/mis-materias/oferta` redirige a `/materias`; no hay pestaña de oferta. |
| R-EST-11 | FALLA (Media) | Reclamo aprobado de Tomas visible con estado y respuesta, pero el folio `REC-…` no aparece en la pantalla del estudiante (H-02). |
| R-EST-12 | FALLA (Media) | Reclamo rechazado de Sofia muestra la respuesta, sin aviso de que la decisión es definitiva ni de que la apelación es externa (H-03). |
| R-EST-13 | OK | Reclamo de Juliana en estado "Retirada", sin acción de reabrir. |
| R-EST-14 | OK | Parcial: las faltas sembradas muestran "Plazo vencido" y no ofrecen botón de reclamar, así que el formulario no se abre. Vacío y categoría sin elegir no se ejecutaron (sin formulario disponible). Nada se envió. |
| R-EST-15 | N-A | No hay falta con plazo vigente para abrir el formulario de reclamo; tipos y tamaños de adjunto no probados sin enviar. |
| R-EST-16 | OK | Diálogo "Ver motivos" con las 6 causales de catálogo legibles. |
| R-EST-17 | FALLA (Media) | `/app/asistencia/qr` muestra el formulario de PIN (no el flujo de cámara) y dispara `POST /api/v1/estudiante/asistencia-qr` con 404 (H-04). PIN inexistente (654321) rechazado con mensaje claro; campo PIN acepta letras (H-05, Baja). |
| R-EST-18 | FALLA (Baja) | PIN inexistente en `/matricula/pin` rechazado con mensaje claro. Token `zzz` en `/matricula/qr` se quita de la URL, pero el mensaje técnico "Error en datos del formulario: Campo 'token': …" tiene doble punto (H-06). |
| R-EST-19 | FALLA (Media) | Kevin: Cálculo Diferencial G3 (CI) no aparece ni como cancelada. Isabella: Álgebra Lineal (retirada) no aparece. Alejandro: solo se ve 2026-II, no el 2026-1 en CI (H-07). Miguel (sin materias) y Jerónimo (login OK) sin errores. |
| R-EST-20 | OK | No hay lista de compañeros ni búsqueda de compañeros. |
| R-EST-21 | OK | `/app/docente/grupos`, `/app/coordinador/estudiantes`, `/app/decano/directorio/grupos`, `/app/admin/personas/estudiantes`, `/app/asistencia` llevan a `/app/acceso-denegado` (403). |
| R-EST-22 | OK | Tras cerrar sesión: URL `/login`, Atrás vuelve a `/login`, ruta protegida redirige a login; `localStorage` y `sessionStorage` vacíos. |

## Observaciones (no son fallas)

- R-EST-14: el plazo mostrado es de 6 días naturales desde la sesión (sesión 03/08 → vence 09/08). El plan dice 5 días. Verificar cuál es la regla vigente (posiblemente se cuenta desde el aviso de falta, no desde la sesión).
- R-EST-02: el plan espera 5 materias para Carlos; la pantalla muestra 6 (incluye Programación I). Probablemente la expectativa del plan está desactualizada.
- Consola/red: sin errores en las sesiones de lectura, salvo el 404 de R-EST-17 (QR) y los 404/400 de R-EST-18 (token inválido). No hubo errores HTTP 5xx.

## Hallazgos

### H-01. Etiqueta de horas inconsistente con el porcentaje de inasistencia
- **Severidad:** Media
- **Pasos:** Entrar como `uco-estudiante`, ver Mis Materias > Arquitectura de Software (Ver Detalle). Repetir con `santiago.restrepo` en Bases de Datos.
- **Esperado:** el porcentaje y la etiqueta de horas usan la misma base (regla 1.3.6: denominador = horas de todas las sesiones del período, excluyendo canceladas), y la etiqueta describe ese denominador.
- **Obtenido:** Arquitectura: "2 h de falta de 62 h dictadas" con 2.86 % (= 2/70, el total programado). Bases de Datos (Santiago): "20 h de falta de 68 h dictadas" con 26.32 % (= 20/76, programado). Constitución: "2 h de falta de 32 h dictadas" con 5.56 % (= 2/36). La etiqueta dice "dictadas" pero el cálculo usa "programadas".
- **Capturas:** `evidencia/estudiante/3705921-santiago.restrepo-dashboard.png`, `evidencia/estudiante/3842339-R-EST-04-santiago-bd.png`, `evidencia/estudiante/3598484-R-EST-02-detalle-arq.png`
- **Errores:** ninguno.
- **Capa probable:** backend (base del denominador) o texto del frontend. Hay que decidir cuál es la regla correcta: si el denominador son las programadas, la etiqueta es la que falla.

### H-02. Folio del reclamo no visible para el estudiante
- **Severidad:** Media
- **Pasos:** `tomas.arango` > Mis Reclamos.
- **Esperado:** folio `REC-XXXXXXXX` visible, igual al que ve el docente.
- **Obtenido:** la fila muestra materia, sesión, estado "Aprobada" y justificación, sin folio ni acción de detalle.
- **Captura:** `evidencia/estudiante/3739999-tomas.arango-reclamos-lista.png`
- **Capa probable:** frontend (lista de reclamos) o contrato de la respuesta (el folio no llega).

### H-03. Reclamo rechazado sin aviso de decisión definitiva y apelación externa
- **Severidad:** Media
- **Pasos:** `sofia.ramirez` > Mis Reclamos > estado Rechazada.
- **Esperado:** la respuesta indica que la decisión es definitiva dentro de la plataforma y que la apelación es externa (regla 1.3.5, HU146).
- **Obtenido:** solo "El motivo no corresponde a una justa causa según el reglamento." No hay texto sobre definitividad ni apelación externa en la pantalla.
- **Captura:** `evidencia/estudiante/3746326-sofia.ramirez-reclamos-lista.png`
- **Capa probable:** backend (texto/plantilla de la respuesta) o frontend (no muestra la nota institucional).

### H-04. Ruta de auto-registro QR muestra formulario de PIN y produce 404
- **Severidad:** Media
- **Pasos:** Entrar como `uco-estudiante` y abrir `/app/asistencia/qr` (sin toma abierta).
- **Esperado:** pantalla de escaneo QR (pide cámara/permiso sin romper), o aviso de que no hay toma activa.
- **Obtenido:** se muestra el formulario "PIN de 6 dígitos que proyecta tu docente". En consola aparece `Failed to load resource: 404` y la red registra `404 POST http://localhost:8080/api/v1/estudiante/asistencia-qr`. El usuario no ve mensaje de por qué falla.
- **Captura:** `evidencia/estudiante/3930652-R-EST-17-qr.png`
- **Errores:** `[console] 404`, `404 POST /api/v1/estudiante/asistencia-qr`.
- **Capa probable:** frontend (ruta/componente QR) y, a verificar, el endpoint que responde 404 sin toma activa.

### H-05. Campo PIN acepta letras
- **Severidad:** Baja
- **Pasos:** `/app/asistencia/pin`, escribir "abc123".
- **Esperado:** el campo solo admite 6 dígitos (R-EST-17: "PIN con letras rechazado visiblemente").
- **Obtenido:** el campo conserva "abc123" sin restricción. No se envió. El rechazo visible con letras no quedó demostrado.
- **Capa probable:** frontend (validación de formato del PIN).

### H-06. Mensaje técnico al token inválido de matrícula QR
- **Severidad:** Baja
- **Pasos:** `/matricula/qr?t=zzz` sin sesión.
- **Esperado:** mensaje institucional sin nombres de campo técnicos ni signos duplicados; el token se borra de la URL (cumple).
- **Obtenido:** "Error en datos del formulario: Campo 'token': El código de matricula no es válido.." Hay doble punto y prefijo técnico. Consola: 404 y 400.
- **Captura:** `evidencia/estudiante/3908898-R-EST-18-qr-token-invalido.png`
- **Errores:** `[console] 404`, `[console] 400`.
- **Capa probable:** backend (mensaje de validación de formulario) y frontend (prefijo genérico).

### H-07. Materias en CI o retiradas no visibles en Mis Materias
- **Severidad:** Media
- **Pasos:** entrar con `kevin.londono`, `isabella.montoya` y `alejandro.pineda`; ver Mis Materias y el dashboard.
- **Esperado (plan R-EST-19):** Kevin: Cálculo Diferencial G3 cancelada por inasistencia (CI). Isabella: Álgebra Lineal retirada. Alejandro: 2026-1 en CI/pendiente de cierre, visible.
- **Obtenido:** Kevin: 4 materias y Cálculo no aparece. Isabella: 4 materias y Álgebra no aparece. Alejandro: solo "Semestre 2026-II", sin 2026-1. No hay estado CI ni retiro visible.
- **Capturas:** `evidencia/estudiante/3832370-R-EST-19-kevin-materias.png`, `evidencia/estudiante/3790431-isabella.montoya-borde.png`, `evidencia/estudiante/3796837-alejandro.pineda-borde.png`
- **Capa probable:** backend (filtro de materias matriculadas por estado) o expectativa del plan que hay que confirmar. Puede ser diseño y no falla.
