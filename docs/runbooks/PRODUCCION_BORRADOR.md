---
status: draft
type: runbook
scope: production-draft
owner: devops-team
last-reviewed: 2026-12-10
---

# Runbook de producción (TD-108)

> **Estado (2026-12-10): el código y la configuración de producción están hechos y probados en local; falta ejecutar las tareas de despliegue de la sección 12 en el entorno real.** La entrega vigente es una demostración con imágenes Docker ([DEMO_DOCKER](DEMO_DOCKER.md)). Este documento reúne qué cambia al pasar del laboratorio a un servidor de la universidad. La lista de comprobación previa es [REQUISITOS_PRODUCCION](REQUISITOS_PRODUCCION.md).
>
> **Qué quedó resuelto en código (Backend, paquete B):** el perfil `prod` (`application-prod.yml`) fija lo que no se negocia en producción, y `ProduccionConfiguracionEnvironmentPostProcessor` hace **fallar el arranque** con la lista de propiedades faltantes o inseguras (sin imprimir valores). Está probado con un contexto Spring real (`ProduccionPerfilArranqueTest`) y con pruebas unitarias de cada regla (`ProduccionConfiguracionValidatorTest`).
>
> **Qué queda como tarea de despliegue (sección 12):** lo que solo se comprueba con Azure real, con varias réplicas, con el Keycloak de Seguridad en producción o con el servidor de la universidad. Cada una trae pasos concretos y una comprobación verificable; no son deuda del código.
>
> **Convención.** Cada afirmación lleva su fuente. Lo marcado **[DESP-nn]** remite a una tarea de despliegue de la sección 12.

## 1. Qué cambia frente al laboratorio

| Tema | Laboratorio / demo | Producción (propuesta) | Fuente |
| :--- | :--- | :--- | :--- |
| Identidad | Seguridad del equipo (Keycloak, PDP, PEP, OPA) con Keycloak en `start-dev` en su compose local (`Complementos/Seguridad/security-baseline-local/compose.yaml`); el Keycloak propio del compose de Infra también es `start-dev` y es solo de contingencia | Keycloak del equipo de Seguridad en modo `start` detrás de TLS (sección 2) **[DESP-04]**; el Keycloak propio no se despliega | `docker-compose.yml` (`start-dev`); REQUISITOS_PRODUCCION 2 |
| PEP | `SECURITY_BASELINE_PEP_ENVIRONMENT=dev` (valor por defecto) | `prod`, fijado por el perfil `prod` (el contrato 0.1.7 admite `dev`, `lab` o `prod`) | `application-prod.yml` |
| Transporte | HTTP | HTTPS en SPA, API e IdP | REQUISITOS_PRODUCCION 1 |
| Secretos | `.env` locales y variables de entorno | Azure Key Vault vía `SecretVaultPort` | `application.yml` (`app.adapters.vault`, `app.secrets.runtime-from-vault`) |
| Perfiles Spring | `dev` y `local` (Swagger de laboratorio, log a archivo, bóveda `local_env`) | `SPRING_PROFILES_ACTIVE=prod`; combinarlo con `dev` o `local` impide el arranque | `application-prod.yml`, `ProduccionConfiguracionValidator` |
| Sesión del front | `baseline` (PKCE, token en memoria) | Igual; `legacy` y `USE_MOCKS` prohibidos | REQUISITOS_PRODUCCION 2; `40-env-js.sh` |
| Tiempo real | `local-sse`, una JVM | `local-sse` con una réplica, o `redis-sse` con varias **[DESP-01]**; `POST /realtime/emit` apagado | `application.yml`, `application-prod.yml` |
| Notificaciones | `ext-notificaciones` en contenedor del lab | Servicio propio con SMTP real y su base `notificacionesdb` | `application.yml` (`notificaciones`, `outbox-notification`) |
| Base de datos | Recreada con `datos-prueba cargar`, cuentas semilla | Solo migraciones, sin cuentas semilla, usuario de mínimo privilegio | REQUISITOS_PRODUCCION 3 |

## 2. Identidad (Keycloak y Security Baseline)

1. **Qué se despliega.** La identidad vigente es la Security Baseline del equipo de Seguridad (Keycloak, PDP, PEP, OPA). Su compose del repositorio (`Complementos/Seguridad/security-baseline-local/compose.yaml`) es de laboratorio: arranca Keycloak con `start-dev`. El Keycloak propio de Infra (`docker-compose.yml`, `components/keycloak/docker-compose.yml`, perfil `legacy`) también usa `start-dev` y es solo contingencia: **no se despliega en producción** (el perfil `prod` rechaza `APP_ADAPTERS_SECURITY_PROVIDER=legacy`).
2. **Keycloak de producción, sin `start-dev`.** El despliegue lo define Seguridad (es su componente); la universidad debe exigir, y verificar con **[DESP-04]**, al menos:
   - Comando `start --optimized` (tras `build` con la base elegida), nunca `start-dev`.
   - Base de datos propia (PostgreSQL) con `KC_DB`, `KC_DB_URL`, `KC_DB_USERNAME`, `KC_DB_PASSWORD` desde Key Vault.
   - Hostname público fijo y HTTPS: `KC_HOSTNAME=https://<idp>`, `KC_HOSTNAME_STRICT=true`; con terminación TLS en un proxy, `KC_PROXY_HEADERS=xforwarded` y `KC_HTTP_ENABLED=true` solo en la red interna del proxy; sin proxy, `KC_HTTPS_CERTIFICATE_FILE` y `KC_HTTPS_CERTIFICATE_KEY_FILE` con `KC_HTTP_ENABLED=false`.
   - Cuenta de administración inicial rotada (`KC_BOOTSTRAP_ADMIN_*` solo en el primer arranque) y sin importar el realm de laboratorio con usuarios semilla.
   - Salud y métricas en un puerto interno (`KC_HEALTH_ENABLED=true`, `KC_METRICS_ENABLED=true`).
3. En el backend (lo valida el perfil `prod`): `SECURITY_BASELINE_ISSUER_URI` en **https**, `SECURITY_BASELINE_PEP_ENVIRONMENT=prod` (lo fija el perfil), `SECURITY_BASELINE_PEP_URL` con la dirección real del PEP. Los secretos del PDP y de identidad (`SECURITY_BASELINE_IDENTITY_ADMIN_CLIENT_SECRET`, `SECURITY_BASELINE_PEP_APPLICATION_CREDENTIAL`, `SECURITY_BASELINE_PDP_ADMIN_CLIENT_SECRET` si la sincronización de perfiles está activa) salen de Key Vault, no de `.env`.
4. En el frontend: `SECURITY_PROVIDER=baseline` y `USE_MOCKS=false`. El entrypoint ya se niega a arrancar con `USE_MOCKS=true` sin `ALLOW_MOCKS=true` (`40-env-js.sh`); no definir `ALLOW_MOCKS`.
5. Aprovisionamiento de permisos: ejecutar `provision_asistencias.py verify` y, si falta algo, `pdp`; depurar sobrantes con `pdp --prune` solo con autorización (TD-072, TD-073). Por la decisión 25B (2026-12-10) `prune-resources --apply` está abierto al equipo; confirmar con Seguridad antes de usarlo en producción **[DESP-04]**.
6. Confianza del correo (TD-014, cerrada): toda cuenta nueva nace deshabilitada y con el correo sin verificar hasta que el usuario confirma el enlace; no hay ruta de alta que la cree ya verificada (Backend, `docs/security/keycloak-identity-provider.md` §3.2).
7. Sin sesión por cookie `HttpOnly`/BFF: diferida (TD-110).

## 3. TLS, cabeceras y CORS

- **TLS:** terminación en un proxy inverso de la universidad delante de SPA, API e IdP. El repositorio no define ese proxy para producción **[DESP-03]**; el Traefik de `docker-compose.replicas.yml` es solo de prueba de carga con 2 réplicas.
- **Cabeceras reenviadas:** el perfil `prod` fija `server.forward-headers-strategy=framework`: el backend toma `X-Forwarded-Proto`, `X-Forwarded-Host` y `X-Forwarded-Port` para saber que la petición llegó por HTTPS (HSTS, enlaces absolutos). El backend solo debe ser alcanzable desde el proxy, y el proxy debe **descartar** esas cabeceras si vienen de fuera y poner las suyas. La IP del cliente para la validación de la red del campus sale de `RED/PROXIES_CONFIABLES` (parámetro, vacío por defecto = `remoteAddr`): debe listar las direcciones del proxy, o la marcación por QR verá siempre la IP del proxy.
- **Cookies:** el backend no usa sesión de servidor (JWT Bearer); aun así el perfil `prod` deja las cookies de sesión `Secure`, `HttpOnly` y `SameSite=Strict`.
- **HSTS:** `ENABLE_HSTS=true` en el contenedor del frontend, solo con TLS activo (`40-env-js.sh` líneas 83-85).
- **CSP:** la genera el entrypoint a partir de `API_URL`, `KEYCLOAK_URL`, `SECURITY_BASELINE_URL` y `SECURITY_BASELINE_ISSUER_URL`; orígenes adicionales con `CSP_EXTRA_CONNECT_SRC` y `CSP_EXTRA_SCRIPT_SRC` (líneas 50-79). En producción esas URL deben ser `https://`.
- **CORS:** `APP_SECURITY_CORS_ALLOWED_ORIGINS` (por defecto solo `http://localhost:4200` y `http://127.0.0.1:4200`). Definir exactamente el origen HTTPS de la SPA; con el perfil `prod` el arranque falla si falta, si hay comodines, si algún origen no es `https://` o si apunta a localhost.
- **SSE por proxy:** el nginx del frontend ya desactiva `proxy_buffering` en dos `location` (líneas 81 y 96 de `default.conf.template`); si hay otro proxy delante, debe hacer lo mismo para `/api/v1/realtime/stream` y `/api/v1/realtime/stream/usuario`, con tiempo de lectura mayor a 25 s (el latido SSE es cada 25 s) **[DESP-03]**.
- **Caché:** `index.html` con `no-cache` y assets con hash inmutables ya están resueltos (TD-109 cerrada).
- **Gestión del backend:** `MANAGEMENT_SERVER_PORT` (8090) solo en red interna; el perfil `prod` rechaza `MANAGEMENT_SERVER_ADDRESS=0.0.0.0` o `::` y `management.endpoints.web.exposure.include=*` (TD-022). Solo se exponen `health` y `prometheus`; `show-details=never`.

## 4. Secretos en Key Vault

- El proveedor de bóveda por defecto es `azure_keyvault` (`APP_ADAPTERS_VAULT_PROVIDER`, `application.yml` línea 281) con `AZURE_KEYVAULT_ENDPOINT`; los perfiles `dev` y `local` lo cambian a variables de entorno, por eso no deben usarse.
- Con `app.secrets.runtime-from-vault.enabled=true` (por defecto) los secretos de ejecución (BD, Keycloak, PDP/PEP, MinIO, notificaciones) se leen del Key Vault al arrancar; un secreto ausente cae a su variable de entorno (`application.yml` líneas 632-637). Con el perfil `prod` el arranque **falla** si falta cualquiera de los obligatorios (BD, credencial del PEP, secreto de provisionamiento de identidad, MinIO, URL y clave del Servicio de Notificaciones, `VERIFICACION_CORREO_CLAVE_ENLACE` de al menos 32 caracteres), con el nombre de la propiedad y de la variable; la regla corre después de cargar el baúl, así que un secreto que llega de Key Vault cuenta como presente. Que en el servidor real ninguno caiga a variable de entorno se comprueba en **[DESP-02]**.
- Inventario de secretos: `GestioAsistenciaBackend/docs/security/SECRETS_INVENTORY.md`. Incluye `VERIFICACION_CORREO_CLAVE_ENLACE` (TD-126): aleatoria, mínimo 32 caracteres, entregada por el orquestador; es obligatoria con el perfil `prod`.
- Las credenciales de laboratorio de `AGENTS.md` no se usan en producción. Rotación con procedimiento y responsable (TD-099, TD-101). La certificación contra un Key Vault real es la tarea **[DESP-02]** (TD-027, TD-092).

## 5. Perfiles de Spring y configuración

- Ejecutar el backend con **`SPRING_PROFILES_ACTIVE=prod`** (solo ese). El perfil (`application-prod.yml`) fija: `server.forward-headers-strategy=framework`, Swagger UI apagado, `POST /realtime/emit` apagado, HSTS activo, ambiente del PEP `prod`, proveedores `baseline` y `azure_keyvault`, notificaciones por `outbox`, cookies seguras, `show-details=never` y logs JSON solo por stdout. El `Dockerfile` no fija perfil; lo decide el entorno. Ojo: `init-env.ps1` de Infra escribe `SPRING_PROFILES_ACTIVE=dev` en el `.env` del laboratorio y `stack.ps1` usa `local` por defecto; ese valor no debe copiarse a producción.
- **Qué impide arrancar** (`ProduccionConfiguracionValidator`; cada mensaje nombra la propiedad y la variable, nunca el valor): perfil `dev` o `local` activo; seguridad o identidad distinta de `baseline`; bóveda distinta de `azure_keyvault` o sin `AZURE_KEYVAULT_ENDPOINT`; HSTS o Swagger mal configurados; ambiente del PEP distinto de `prod`; notificaciones en `log`; proveedor de parámetros o de mensajes sin declarar, o `azure` sin `AZURE_APPCONFIG_ENDPOINT`; falta cualquiera de los secretos obligatorios (sección 4); emisor OIDC o URL pública del frontend que no sean `https`; CORS vacío, con comodín, `http` o localhost; `MANAGEMENT_SERVER_ADDRESS` en todas las interfaces. Son **advertencias** (no detienen): BD con `trustServerCertificate=true` o `encrypt=false`, y `POST /realtime/emit` habilitado.
- Los logs van solo a stdout en JSON (logstash); el archivo JSONL solo se activa con `ASISTENCIAS_UCO_LOG_FILE`. Dejarlo vacío en contenedores.
- La imagen corre como usuario `10001`, expone 8080 y trae `HEALTHCHECK` (`Dockerfile`).
- Zona horaria: las pantallas usan la zona del navegador del usuario (APP-04) y la BD y la API viajan en UTC, de modo que el servidor no necesita una zona local; el recálculo de sesiones futuras usa la zona IANA guardada por sesión (UTC-ZONA-001). Comprobación en **[DESP-05]**.
- Proveedores de catálogos (`APP_ADAPTERS_PARAMETER_CATALOG_PROVIDER`, `APP_ADAPTERS_MESSAGE_CATALOG_PROVIDER`, `MESSAGEUCOLAB_FALLBACK`): definirlos a propósito (REQUISITOS_PRODUCCION 4); **recomendado: `sqlserver`** en los tres. Con `sqlserver` o `azure_appconfig` los textos y parámetros vienen de la BD o de Azure; con `catalogoparametros` y `messageucolab`, de los componentes de otros equipos.
- **BD al día por eventos (PB-02, opcional):** con `sqlserver`, `APP_ADAPTERS_PARAMETER_CATALOG_SYNC_ENABLED=true` y `APP_ADAPTERS_MESSAGE_CATALOG_SYNC_ENABLED=true` hacen que los eventos de cada catálogo actualicen la BD (apagados por defecto, se encienden por separado). Exigen la identidad y el broker de ese catálogo, y vigilar la alerta `EventosCatalogoDesconectados`. Con parámetros encendido, la edición desde Asistencias responde 409 `PRM_010`.
- **API de contingencia de parámetros (TD-090, decisión 2026-12-10):** `GET/PUT /api/v1/admin/parametros` y su historial se **conservan** como API de contingencia: el frontend los usa en la vista de respaldo (`parametros-respaldo`) cuando el micro frontend del Catálogo de Parámetros no carga. El `PUT` solo tiene efecto con `app.adapters.parameter-catalog.provider=sqlserver`; con cualquier otro proveedor responde 409 `PRM_010` (así no hay dos verdades; esto también cierra TD-CULM001-D-01: el parámetro editado no necesita propagarse a Azure porque con Azure no se puede editar aquí). Retirarlos exige quitar la vista de respaldo del frontend y tocar `access-catalog.json` y `HTTP_AS_IS_MATRIX.md`; no se hace mientras esa vista exista.

## 6. Base de datos y migraciones

Orden, siempre con respaldo previo:

1. **Respaldo** completo de la base (`BACKUP DATABASE gestionasistenciadb TO DISK = '<ruta>' WITH CHECKSUM, COMPRESSION, INIT;`, y `RESTORE VERIFYONLY ... WITH CHECKSUM` sobre el archivo) y copia fuera del servidor. No existe script de respaldo de producción; el flujo `datos-prueba cargar` hace respaldo previo solo en el laboratorio **[DESP-06]**.
2. `.\scripts\migrar.ps1` (`-Modo Estado`, solo lectura) para ver `APLICADA / BASELINE / PENDIENTE / DERIVA`. Con `DERIVA` (archivo cambiado tras aplicarse) la tarea se detiene: no seguir.
3. `.\scripts\migrar.ps1 -Modo Aplicar` aplica las pendientes en orden y registra cada una en `dbo.MigracionAplicada`. **Nunca** `-Modo Aplicar` sin haber visto antes `-Modo Estado`: con `MigracionAplicada` vacía re-ejecuta todo desde la versión 5. En una base sin registro usar primero `-Modo Detectar` y `-Modo Baseline -SoloDetectadas`. Fuente: cabecera de `GestioAsistenciaDB/scripts/migrar.ps1`.
4. `deploy_schema.ps1` solo después de las migraciones (TD-081) y sin sembrar cuentas (TD-101).
5. Usuario SQL de mínimo privilegio y un solo rol de aplicación (TD-099); índices únicos de correo y documento (TD-093); vistas sin `password` (TD-100).

### Reversión de la BD (rollback)

Cada `NN_nombre_up.sql` tiene su `NN_nombre_down.sql` (las 115 migraciones del repositorio están emparejadas, comprobado el 2026-12-10). `migrar.ps1` **no** aplica los `down`; se ejecutan a mano, **de la más nueva a la más antigua** y solo las que se quieren deshacer:

1. Confirmar con `.\scripts\migrar.ps1 -Modo Estado` qué migraciones se aplicaron en el despliegue (las `APLICADA` más recientes).
2. Detener el backend (o dejarlo en la versión anterior ya compatible, sección 7) para que no escriba mientras se revierte.
3. Por cada migración, de la mayor versión a la menor: ejecutar el `down` con `sqlcmd -S <servidor> -d gestionasistenciadb -U <admin> -b -i migrations\NN_nombre_down.sql` (`:on error exit` detiene al primer error) y borrar su registro: `DELETE FROM dbo.MigracionAplicada WHERE version = NN AND nombre = '<nombre>';`.
4. Volver a correr `-Modo Estado`: la migración revertida debe aparecer `PENDIENTE` y las anteriores `APLICADA`, sin `DERIVA`.
5. Un `down` restaura estructura y definiciones de procedimientos, no los datos que la migración `up` haya transformado o descartado. Si el despliegue movió datos, el camino seguro es **restaurar el respaldo** del paso 1 de la sección 6 (`RESTORE DATABASE ... WITH CHECKSUM`, base en modo `SINGLE_USER` durante la restauración). El ensayo de ambos caminos es **[DESP-06]**.

## 7. Despliegue y rollback por versión de imagen

Hoy las imágenes se construyen localmente como `asistencias-backend:develop` y `asistencias-frontend:develop` (`stack/asis-app.compose.yml`). No hay registro de imágenes ni versionado de releases en estos repositorios **[DESP-07]**. Procedimiento:

1. Etiquetar cada release con una versión inmutable (por ejemplo `asistencias-backend:1.0.0`), publicarla en un registro de la universidad y desplegar **siempre por etiqueta**; nunca `:develop` ni `:latest`. Registrar en el acta del despliegue la etiqueta anterior (es la de rollback).
2. **Orden de despliegue:** respaldo (sección 6, paso 1) → migraciones (`-Modo Estado` y luego `-Modo Aplicar`) → backend → frontend.
3. **Regla de compatibilidad hacia atrás** (para poder volver de imagen sin tocar la BD): cada migración debe dejar el esquema utilizable por la versión anterior del backend (añadir antes de quitar; no renombrar ni borrar columnas, vistas o procedimientos en el mismo release que deja de usarlos; retirarlos en el release siguiente). Si un release rompe esa regla, su rollback exige restaurar el respaldo y se anota en el acta.
4. **Verificación posterior:** `GET /actuator/health` en el puerto de gestión (`UP`; el componente `realtime` informa `UP`), una sesión PKCE de un usuario real y `test_all_hus.ps1` contra el entorno de pruebas antes del cambio (REQUISITOS_PRODUCCION 6).
5. **Rollback de imágenes:** cambiar la etiqueta de backend y frontend a la anterior y recrear los contenedores (`docker compose up -d` con las etiquetas previas, o el equivalente del orquestador); el frontend no necesita reconstruirse por ambiente (`40-env-js.sh` genera `assets/env.js` al arrancar). Verificar de nuevo el punto 4. Si el release incluía migraciones, aplicar antes la reversión de la sección 6 (o restaurar el respaldo) **solo si** rompían la regla del punto 3. El primer ensayo es **[DESP-06]**.
6. Los secretos y la configuración viajan por entorno, no dentro de la imagen.

## 8. Tiempo real (SSE)

- `local-sse` (por defecto) es en memoria de **una** JVM: eventos efímeros, sin replay; el estado se recupera por API. Con una sola réplica es suficiente y no requiere nada más.
- Con varias réplicas, `APP_ADAPTERS_REALTIME_PROVIDER=redis-sse` (relevo por Redis Pub/Sub, canal `APP_ADAPTERS_REALTIME_REDIS_CANAL`) y `spring.data.redis.*`; Redis no tiene persistencia y su caída degrada al SSE local sin tumbar el backend. La afinidad de sesión **no** sirve para esto: el evento nace en la réplica que atiende el comando, que puede no ser la del cliente SSE (ADR-007). Código listo (REDIS-001, TD-003, TD-063); la comprobación con réplicas reales es **[DESP-01]**. Guía: `GestioAsistenciaBackend/docs/architecture/cache-y-tiempo-real.md`.
- Límite por usuario: `APP_ADAPTERS_REALTIME_MAX_CONEXIONES_POR_USUARIO` (10 por defecto; el siguiente recibe 429 `RTM_001`, TD-104).
- **Diagnóstico (TD-018, TD-050):** métricas `realtime_connections_opened_total`, `realtime_connections_closed_total{motivo}`, `realtime_connections_rejected_total`, `realtime_event_delivery_latency_seconds` (histograma) y el componente `realtime` de `/actuator/health` (`UP` o `DEGRADED`, fuera de `readiness`). Detalle y consultas en `GestioAsistenciaBackend/docs/observability/README.md`. `POST /realtime/emit` queda apagado con el perfil `prod`.
- El balanceador debe permitir conexiones largas sin buffering **[DESP-03]**.
- Contrato de eventos: `docs/contracts/events/REALTIME_EVENT_CONTRACT.md`. Los eventos son de mejor esfuerzo y no garantizan entrega a desconectados; el cliente recupera el estado por HTTP al reconectar (TD-011 no extiende la durabilidad a SSE por decisión de ADR-007).

## 9. Notificaciones (outbox)

- El backend escribe la outbox y entrega por HTTP al servicio propio `notificaciones-uco` con `idempotencyKey`. Variables: `NOTIFICACIONES_SERVICE_URL`, `NOTIFICACIONES_API_KEY` (secreto, Key Vault), `NOTIFICACIONES_APLICACION`, `NOTIFICACIONES_IDIOMA` (`application.yml` líneas 95-106).
- Sin `NOTIFICACIONES_SERVICE_URL` el remitente de la outbox cae a `log` y los correos **no se envían** (línea 620). Verificar que la URL esté definida y `APP_ADAPTERS_NOTIFICATION_PROVIDER` sea `outbox` o `composite` y no `log` (línea 325).
- **Entrega durable (TD-011, cerrada):** la outbox reserva con `lease`, reintenta con backoff (5 intentos, 30 s a 15 min por defecto), marca como entregada, deja en `FALLIDA_DEFINITIVA` lo irrecuperable y recupera las reservas vencidas tras una caída o reinicio (pruebas de integración `NotificacionOutboxIT` IT02, IT03, IT05 con dos despachadores sin duplicados e IT06). Con varias réplicas, el arrendamiento (`lease`) y `instance-id` evitan el doble envío (IT05); la comprobación bajo carga en el servidor real es **[DESP-01]**.
- **Qué vigilar:** `notification_outbox_backlog{estado}` y `notification_outbox_oldest_age_seconds` (alerta sugerida: antigüedad mayor a 900 s durante 10 min, o cualquier `FALLIDA_DEFINITIVA`); detalle en `GestioAsistenciaBackend/docs/observability/README.md`.
- El servicio de notificaciones necesita su propia base `notificacionesdb` (Flyway), SMTP real y su secreto de API; su despliegue en el servidor de la universidad (base, SMTP real, secreto) es **[DESP-08]** (ver `GestioAsistenciaBackend/servicios/notificaciones`).

## 10. Observabilidad

- Trazas OTLP por HTTP al colector: `MANAGEMENT_OPENTELEMETRY_TRACING_EXPORT_OTLP_ENDPOINT` (por defecto `http://localhost:4318/v1/traces`; debe apuntar al colector real) y `MANAGEMENT_TRACING_SAMPLING_PROBABILITY` (0,1 por defecto, el valor recomendado en producción).
- Métricas por `/actuator/prometheus` en el puerto de gestión; la exportación de métricas y logs por OTLP está desactivada (`enabled: false`).
- Logs en stdout con `correlationId`, `traceId`, `spanId`. El stack Grafana/Prometheus/Loki/Tempo/Alloy de `asis-obs` es de laboratorio; la pila de producción la decide la universidad **[DESP-09]**.

## 11. Qué ya está probado en local

| Qué | Dónde se prueba |
| :--- | :--- |
| El perfil `prod` arranca solo con la configuración completa y falla, nombrando propiedades, si falta un secreto o un origen CORS es local | `ProduccionPerfilArranqueTest` (contexto Spring real con `application.yml` y `application-prod.yml`) |
| Cada regla del validador (proveedores, secretos, clave de enlace de 32 caracteres, https, CORS, gestión) | `ProduccionConfiguracionValidatorTest` |
| `POST /realtime/emit` apagado por propiedad (404) | `RealtimeEventsControllerTest` |
| Métricas de conexiones y latencia de entrega SSE; indicador `realtime` | `MetricasDiagnosticoRealtimeTest`, `RealtimeHealthIndicatorTest` |
| Entrega durable del outbox (reintentos, entregada, recuperación tras caída) y métricas de pendientes | `NotificacionOutboxIT`, `NotificacionOutboxBacklogMetricsTest` |

## 12. Tareas de despliegue (lista de verificación)

Cada tarea la ejecuta quien despliega, en el entorno real, y deja como evidencia sanitizada la salida del comando de comprobación. Una tarea completa no deja deuda de código; si falla, se abre una deuda con lo observado.

| Id | Tarea | Deudas | Pasos | Comprobación verificable |
| :--- | :--- | :--- | :--- | :--- |
| **DESP-01** | Varias réplicas del backend | TD-003, TD-063 (y la parte de carga de TD-011) | 1) Redis accesible solo desde la red del backend, sin persistencia. 2) En cada réplica: `APP_ADAPTERS_REALTIME_PROVIDER=redis-sse`, `APP_ADAPTERS_CACHE_PROVIDER=redis`, `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD`, `OUTBOX_NOTIFICATION_INSTANCE_ID` distinto por réplica (o vacío). 3) Balanceador sin buffering para `/api/v1/realtime/stream*` y lectura de más de 25 s. | a) Con un token válido, abrir `GET /api/v1/realtime/stream/usuario` directamente en la réplica A y disparar en la réplica B una acción que publique ese evento (por ejemplo solicitar una sesión manual): el evento llega a A en menos de 2 s y `realtime_relay_published_total` de B sube. b) Con 2 réplicas y 100 notificaciones en la outbox (`notification_outbox_backlog{estado="PENDIENTE"}`), ninguna se entrega dos veces (cada `idempotencyKey` figura una sola vez en la cola del Servicio de Notificaciones). c) Detener Redis: la API sigue respondiendo y `/actuator/health` muestra `realtime` en `DEGRADED` tras el siguiente evento; al volver Redis, vuelve a `UP` al reiniciar la réplica. |
| **DESP-02** | Evidencia de Azure (Key Vault, App Configuration, Event Grid) | TD-027, TD-054 | 1) Identidad administrada de cada réplica con rol de solo lectura de secretos sobre el baúl; sin client secret de Azure en variables. 2) `AZURE_KEYVAULT_ENDPOINT` y, si el proveedor de parámetros o mensajes es Azure, `AZURE_APPCONFIG_ENDPOINT`. 3) Cargar los secretos con los nombres de `SECRETS_INVENTORY.md` y las claves de parámetros y mensajes (`scripts/azure/`). 4) Si se usa Event Grid, registrar el webhook con `AZURE_EVENTGRID_WEBHOOK_TOKEN`. | a) En el arranque, el log `Secretos de ejecucion: N de M propiedades resueltas desde el baul` lista cada propiedad resuelta; ninguna de las obligatorias debe faltar de esa lista (el perfil `prod` ya no arranca sin ellas). b) Cambiar un parámetro en App Configuration y comprobar que el comportamiento cambia sin reiniciar (TTL de la caché) y que `ParameterCatalogPort` lo devuelve; repetir con un mensaje. c) TD-054: el procesamiento de eventos de Azure (`ProcesarEventoAzureUseCaseImpl`) publica eventos de catálogo que el SSE académico **no** entrega (solo entrega los que traen `payload.grupo`); comprobar que un cambio de catálogo no genera ningún evento visible a los clientes y registrar la decisión como de invalidación interna. d) Guardar la salida sanitizada (sin valores) como evidencia MV-003. |
| **DESP-03** | Proxy inverso y TLS | TD-108 | Terminar TLS para SPA, API e IdP; reenviar `X-Forwarded-*` descartando las de fuera; sin buffering en SSE; `RED/PROXIES_CONFIABLES` con las direcciones del proxy; `ENABLE_HSTS=true` en el frontend. | `curl -sI https://<api>/api/v1/realtime/status` incluye `Strict-Transport-Security`; una petición con `X-Forwarded-Proto: http` desde fuera del proxy no cambia el esquema visto; `curl -N` al stream recibe `: conectado` y un latido `: heartbeat` cada 25 s sin cortes. |
| **DESP-04** | Keycloak y Seguridad en producción | TD-108 | Seguridad entrega su despliegue con las condiciones de la sección 2; ejecutar `provision_asistencias.py verify` y `verify-decisions`. | `curl -s https://<idp>/realms/<realm>/.well-known/openid-configuration` responde con `issuer` en `https` y el backend en perfil `prod` arranca (`SECURITY_BASELINE_ISSUER_URI`); el contenedor de Keycloak no corre `start-dev` (`docker inspect` o la definición del orquestador); `verify` termina sin faltantes. |
| **DESP-05** | Zona horaria y reloj | TD-108 | Servidor con hora sincronizada (NTP). | `date -u` del servidor coincide con la hora real; crear una sesión desde un navegador de otra zona y comprobar que se muestra en la zona del navegador y se guarda en UTC. |
| **DESP-06** | Respaldo, restauración y rollback | TD-108 | Ensayar en preproducción las secciones 6 y 7: respaldo, migraciones, despliegue, reversión con `down`, restauración y vuelta de etiqueta de imagen. | `RESTORE VERIFYONLY` sin errores; tras restaurar, `migrar.ps1 -Modo Estado` sin `DERIVA`; `test_all_hus.ps1` pasa después de cada paso; el tiempo de cada paso queda anotado. |
| **DESP-07** | Registro de imágenes y versionado | TD-108 | Publicar `asistencias-backend`, `asistencias-frontend` y `notificaciones-uco` con etiquetas inmutables. | El despliegue referencia solo etiquetas con versión; `docker image ls` en el servidor no muestra `:develop` ni `:latest`. |
| **DESP-08** | Servicio de Notificaciones en el servidor | TD-108, TD-011 | Su base `notificacionesdb`, SMTP real y secreto de API (`NOTIFICACIONES_API_KEY`) entregado por Key Vault; `NOTIFICACIONES_SERVICE_URL`, `NOTIFICACIONES_PLATFORM_URL` (https) y `APP_ADAPTERS_NOTIFICATION_PROVIDER=outbox` o `composite`. | Un alta de estudiante con correo real llega a la bandeja; `notification_outbox_oldest_age_seconds` vuelve a 0 y `notification_dispatch_total{outcome="delivered"}` sube. |
| **DESP-09** | Observabilidad de producción | TD-108, TD-018, TD-050 | Colector OTLP real (`MANAGEMENT_OPENTELEMETRY_TRACING_EXPORT_OTLP_ENDPOINT`), scrape de `/actuator/prometheus` desde la red interna y alertas. | Existe la serie `realtime_event_delivery_latency_seconds_bucket`; alertas creadas para `notification_outbox_oldest_age_seconds > 900`, `FALLIDA_DEFINITIVA > 0`, `realtime` `DEGRADED` y `http_server_requests` 5xx. |

## 13. Pendientes para cerrar TD-108

- [x] Perfil `prod`, validación de arranque y pruebas (Backend, `application-prod.yml`).
- [x] Procedimiento de Keycloak, TLS, rollback de BD (con `down`) y de imágenes escrito (secciones 2, 3, 6 y 7).
- [ ] La universidad define servidores, dominios, proxy/TLS, registro de imágenes y Keycloak de producción (DESP-03, DESP-04, DESP-07).
- [ ] Ejecutar las tareas DESP-01 a DESP-09 y corregir este documento con lo observado.
