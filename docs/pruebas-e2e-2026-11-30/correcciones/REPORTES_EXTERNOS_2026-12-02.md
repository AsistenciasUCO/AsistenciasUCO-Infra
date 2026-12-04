# Reportes a equipos externos — 2026-12-02

Fuente: `docs/pruebas-e2e-2026-11-30/HALLAZGOS.md` (secciones de detalle H-03, H-64, H-67, H-73 y H-74). Las rutas de evidencia son relativas a `docs/pruebas-e2e-2026-11-30/`. Los usuarios de prueba se citan solo por su nombre de usuario; no se incluyen contraseñas ni correos.

Índice:
1. Seguridad: H-03, H-73, H-74
2. Catálogo de Parámetros: H-64, H-36 y una observación nueva (caché de la consulta M2M)
3. MessageUcoLab: H-67, H-37, H-38

---

## 1. Equipo de Seguridad (Security Baseline)

### H-03 — Docente recién activado recibe 403 al iniciar sesión

- **Severidad:** Alta (flujo de matrícula y alta de cuentas).
- **Estado:** Abierto. Decisión del 2026-12-01: el equipo de Seguridad asignará el rol desde la creación de la cuenta. Asistencias no lo corrige en su lado; mientras tanto el administrador asigna el rol a mano desde la consola de Seguridad.
- **Afecta a:** cualquier cuenta que crea la aplicación (docente, coordinador, decano, estudiante) y no tiene perfil ni rol en el PDP al iniciar sesión.

**Pasos**
1. Entrar como coordinador (usuario `lina.agudelo`) y vincular un docente nuevo (caso F-06).
2. Abrir el enlace de activación, definir la contraseña y entrar con el usuario `e2e.docente.alta`.

**Esperado:** ingreso a la ruta de docente (200) con su programa asignado.

**Obtenido:** "La sesión fue autenticada, pero no tiene permiso para acceder (403)". El PEP responde 403 y el PDP registra `DENY` con `NO_APPLICABLE_POLICY` (2026-12-01T05:08:11Z). En el PDP la persona existe, creada en su primer inicio de sesión, con 0 asignaciones de `Docencia` y 0 del rol directo. Keycloak está correcto: cuenta habilitada, correo verificado, sin acciones requeridas y con el rol de cliente `DOCENTE`.

**Evidencia:** `evidencia/activacion/1731297-activacion-3-login-fallo.png`

**Notas técnicas**
- Causa en Asistencias: al dar de alta, la cuenta se crea con sincronización de perfil hacia el PDP. Como la persona todavía no existe en el PDP, la operación devuelve `PENDIENTE_PERSONA_NO_REGISTRADA`; el desfase se registra sin reintento y no se vuelve a intentar al verificar el correo ni al iniciar sesión.
- Contexto del PDP 0.1.14: `/api/v1/users` solo permite GET y PUT de tenant, así que no se pueden crear personas por adelantado. `SECURITY_BASELINE_PDP_PROFILE_SYNC_ENABLED` está en `false` en el laboratorio.
- Propuesta de Asistencias, para evaluar en conjunto: que la cuenta quede con rol asignado en el momento de su creación en el componente de Seguridad, o reconciliar el perfil en el primer acceso (idempotente, con roles tomados de Keycloak).
- Limitación: el backend se reinició durante la prueba y se perdió el log del alta.

---

### H-73 — La CSP bloquea Google Fonts en el widget de Mensajes

- **Severidad:** Baja.
- **Rol / caso:** Administrador, R-ADM-24.

**Pasos**
1. Entrar como administrador.
2. Abrir Administración > Mensajes.

**Esperado:** la consola del navegador no muestra violaciones de la política de contenido (CSP).

**Obtenido:** la consola muestra "Loading the stylesheet 'https://fonts.googleapis.com/css2?...' violates ... style-src 'self' 'unsafe-inline' http://localhost:5175". La hoja de estilos de Google Fonts queda bloqueada.

**Evidencia:** `evidencia/admin/4475560-R-ADM-24-mensajes.png`

**Sugerencia a evaluar por Seguridad:** permitir `fonts.googleapis.com` en `style-src` y `fonts.gstatic.com` en `font-src` para este widget, o servir la fuente desde el propio frontend.

---

### H-74 — Mensajes de Keycloak en inglés y sin pista para cuentas sin verificar

- **Severidad:** Baja.
- **Rol / caso:** Coordinador (R-COO-24) y Estudiante (F-05).

**Pasos**
1. Intentar entrar con la cuenta inactiva `esteban.rendon`.
2. Intentar entrar con una cuenta de alta pública que todavía no verificó su correo.

**Esperado:** mensaje en español. Para la cuenta sin verificar, indicar que falta verificar el correo.

**Obtenido:** "Account is disabled, contact your administrator." en ambos casos, en inglés, sin indicar que la cuenta debe verificarse.

**Evidencia:**
- `evidencia/coordinador/5150060-login-esteban.rendon.png`
- `evidencia/fase2/0285993-f05-login-sin-verificar.png`

**Nota:** el texto de Keycloak sale del componente de Seguridad; Asistencias no lo puede traducir desde el backend.

---

## 2. Equipo del Catálogo de Parámetros

### H-64 — La cabecera dice "Producción" mientras se editan valores del ambiente Desarrollo

- **Severidad:** Baja.
- **Rol / caso:** Administrador, F3-05.

**Pasos**
1. Abrir Administración > Configuración > Parámetros (`/app/admin/configuracion/parametros`).
2. Revisar la cabecera y la pestaña Metadatos.

**Esperado:** la cabecera indica el ambiente que realmente se edita, y todos los parámetros tienen su metadato.

**Obtenido:** la cabecera muestra "Producción" mientras los valores que se editan son del ambiente Desarrollo, lo que confunde sobre qué ambiente se está cambiando.

**Observación adicional (del plan de correcciones):** el parámetro `RED.PROXIES_CONFIABLES` aparece sin metadato.

**Evidencia:** `evidencia/fase3-parametros/2895087-tab-Metadatos.png` (HALLAZGOS.md la cita con un error de tipeo como `2395087`; es la única captura de esa pestaña).

### H-36 — Se guardan valores no numéricos y rangos absurdos sin validar

- **Severidad:** Media.
- **Rol / caso:** Administrador, F3-07.

**Pasos**
1. Abrir Catálogo > Metadatos > `MATRICULA_QR.LIMITE_IP_POR_MINUTO`.
2. Guardar sucesivamente "abc", "-5" y "0".

**Esperado:** rechazo por tipo y rango (numérico positivo), con un mensaje que lo explique.

**Obtenido:** se guarda cualquier texto. El valor se restauró a 20 después de la prueba.

**Evidencia:** `evidencia/fase3-parametros/` (capturas f07b-abc, f07b-m5 y f07b-0).

**Nota:** Asistencias agrega una defensa en su lado (si el valor no es válido usa el valor por defecto y deja una advertencia en el log), pero la validación por tipo y rango corresponde a la herramienta del catálogo, según el metadato de cada parámetro.

### Observación nueva (2026-12-03) — La consulta M2M no muestra los parámetros recién asociados a un ambiente

- **Severidad:** Media (un parámetro nuevo no llega a la aplicación hasta que vence o se borra la caché).
- **Rol / caso:** Administrador, al migrar al Catálogo los parámetros de asistencia (H-35).

**Pasos**
1. Crear en el Catálogo varios parámetros nuevos de la aplicación AsistenciasUCO (pestaña Parámetros).
2. Asociarlos al ambiente Desarrollo en estado Activo (Metadatos por ambiente) y darles valor (Metadatos).
3. Consultar `GET /catalogo-parametros/api/v1/parametros/consulta/m2m` con la identidad M2M de la aplicación.

**Esperado:** la consulta devuelve todos los parámetros nuevos con su valor.

**Obtenido:** de 5 parámetros nuevos solo apareció 1 (21 parámetros en vez de 25). Los 5 tenían asociación Activa y metadato. La lista en caché `catalogo-parametros:parametros:v1:<versión>:aplicacion:<id>:ambiente:<id>` (Redis) no se invalida al crear la asociación de ambiente o el metadato; al borrar esa clave la consulta devolvió los 25. El backend de Asistencias registró para esos eventos "El Catálogo de Parámetros ya no devuelve el parámetro del evento".

**Evidencia:** registros del backend (`asis-app-backend`, 2026-12-04 04:22 UTC) y del Catálogo (`ext-parametros-app`, claves `[CACHE-*]`).

---

## 3. Equipo de MessageUcoLab

### H-67 — La búsqueda no acepta el código canónico y el aviso de "sin resultados" engaña

- **Severidad:** Baja.
- **Rol / caso:** Administrador, F3-01.

**Pasos**
1. Abrir Administración > Mensajes.
2. Buscar `MQR_001`.
3. Buscar `ZZZNOEXISTE`.

**Esperado:** el paso 2 encuentra el mensaje que la aplicación usa con el código `MQR_001`. El paso 3 muestra un aviso de búsqueda sin resultados.

**Obtenido:** el paso 2 devuelve 0 filas. El aviso del paso 3 es engañoso porque sugiere que el código no existe cuando en realidad la búsqueda no entiende el formato. No hay filtro por tipo usuario/técnico ni etiqueta de idioma.

**Evidencia:**
- `evidencia/fase3-mensajes/4106038-f01-busqueda-MQR001.png`
- `evidencia/fase3-mensajes/4111765-f01-sin-resultados.png`

**Notas**
- Asistencias consulta el código como `MSG_` seguido solo de letras y dígitos en mayúsculas, con un máximo de 10 caracteres tras el prefijo. Por eso `MQR_001` se busca como `MSG_MQR001`. La búsqueda debería aceptar el código canónico y normalizarlo de la misma forma.
- Observación relacionada (H3M-04, `resultados/fase3-mensajes.md`): al dar de alta un código, la herramienta convierte los espacios en `_` (por ejemplo `E2E F303A` queda como `MSG_E2E_F303A`). Ese código no coincide con la consulta de Asistencias, que elimina los caracteres no alfanuméricos. Conviene que ambos equipos acuerden un formato único (letras y dígitos, sin `_`).
- La herramienta no muestra si un valor es editable; eso también debería considerarse en el alcance del reporte.

---

### H-37 — Se guardan HTML y marcadores sin cerrar sin sanear ni advertir

- **Severidad:** Media.
- **Rol / caso:** Administrador, F3-03.

**Pasos**
1. Abrir Administración > Mensajes > Crear mensaje.
2. Guardar un texto con etiquetas HTML y otro con un marcador sin cerrar (por ejemplo `{0`).

**Esperado:** que la herramienta sanee el HTML o advierta, y que exija marcadores balanceados.

**Obtenido:** ambos se aceptan y se guardan. La aplicación de Asistencias interpola los mensajes como texto, pero otro cliente que muestre `mensajeUsuario` como HTML quedaría expuesto, y un marcador roto llega tal cual al usuario.

**Evidencia:**
- `evidencia/fase3-mensajes/4322482-f03-html.png`
- `evidencia/fase3-mensajes/4325967-f03-marcador.png`

---

### H-38 — Eliminar un mensaje es irreversible, con un solo confirm nativo y sin historial

- **Severidad:** Media.
- **Rol / caso:** Administrador, F3-03.

**Pasos**
1. Abrir Administración > Mensajes.
2. Eliminar una fila.

**Esperado:** una confirmación explícita que muestre el código del mensaje, y la posibilidad de restaurarlo o al menos un rastro de la baja.

**Obtenido:** basta un `confirm` genérico del navegador. Durante la prueba, una confirmación automática eliminó además las primeras filas (`MSG_ACCAPP010`, `MSG_ACCAPP011` y `MSG_ACCAPP012`), que hubo que recrear a mano.

**Evidencia:** sin captura específica; detalle en `resultados/fase3-mensajes.md`.