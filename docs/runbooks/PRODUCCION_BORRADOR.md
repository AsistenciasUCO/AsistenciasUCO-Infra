---
status: draft
type: runbook
scope: production-draft
owner: devops-team
last-reviewed: 2026-12-10
---

# Borrador de runbook de producción (TD-108)

> **Estado: BORRADOR, no verificado en un entorno real.** La entrega vigente es una demostración con imágenes Docker ([DEMO_DOCKER](DEMO_DOCKER.md)). Este documento reúne, a partir de lo que ya existe en los repositorios, qué cambia al pasar del laboratorio a un servidor de la universidad. La lista de comprobación previa es [REQUISITOS_PRODUCCION](REQUISITOS_PRODUCCION.md); este borrador la complementa con el procedimiento. TD-108 sigue **ABIERTA**: se cierra cuando la universidad defina el entorno y alguien ejecute y corrija este procedimiento.
>
> **Convención.** Cada afirmación lleva su fuente. Lo que se marca **[NO VERIFICADO]** se infiere o depende de decisiones de la universidad y no se ha probado. Nada de aquí se ha ejecutado contra servidores reales.

## 1. Qué cambia frente al laboratorio

| Tema | Laboratorio / demo | Producción (propuesta) | Fuente |
| :--- | :--- | :--- | :--- |
| Identidad | Seguridad 0.1.13 del equipo (Keycloak, PDP, PEP, OPA) con Keycloak en `start-dev` en el compose de Infra | Keycloak en modo `start` detrás de TLS, según lo confirme el equipo de Seguridad **[NO VERIFICADO]** | `docker-compose.yml` línea 114 (`start-dev`); REQUISITOS_PRODUCCION 2 |
| PEP | `SECURITY_BASELINE_PEP_ENVIRONMENT=dev` (valor por defecto) | `prod` (el contrato 0.1.7 admite `dev`, `lab` o `prod`) | `application.yml` líneas 587-591 |
| Transporte | HTTP | HTTPS en SPA, API e IdP | REQUISITOS_PRODUCCION 1 |
| Secretos | `.env` locales y variables de entorno | Azure Key Vault vía `SecretVaultPort` | `application.yml` (`app.adapters.vault`, `app.secrets.runtime-from-vault`) |
| Perfiles Spring | `dev` y `local` (Swagger de laboratorio, log a archivo, bóveda `local_env`) | Sin perfil `dev` ni `local` | `application-dev.yml`, `application-local.yml` |
| Sesión del front | `baseline` (PKCE, token en memoria) | Igual; `legacy` y `USE_MOCKS` prohibidos | REQUISITOS_PRODUCCION 2; `40-env-js.sh` |
| Tiempo real | `local-sse`, una JVM | `local-sse` con una réplica, o `redis-sse` con varias | `application.yml` líneas 298-305 |
| Notificaciones | `ext-notificaciones` en contenedor del lab | Servicio propio con SMTP real y su base `notificacionesdb` | `application.yml` (`notificaciones`, `outbox-notification`) |
| Base de datos | Recreada con `datos-prueba cargar`, cuentas semilla | Solo migraciones, sin cuentas semilla, usuario de mínimo privilegio | REQUISITOS_PRODUCCION 3 |

## 2. Identidad (Keycloak y Security Baseline)

1. El Keycloak que arranca el compose de Infra usa `start-dev`. Para producción, `start` con hostname, TLS y base propia; la configuración exacta la define el equipo de Seguridad **[NO VERIFICADO]** (no hay compose de producción de Keycloak en estos repositorios).
2. En el backend: `SECURITY_BASELINE_PEP_ENVIRONMENT=prod`, `SECURITY_BASELINE_ISSUER_URI` y `SECURITY_BASELINE_PEP_URL` con las direcciones reales (`application.yml` líneas 558 y 588). Los secretos del PDP y de identidad (`SECURITY_BASELINE_PDP_ADMIN_CLIENT_SECRET`, etc.) salen de Key Vault, no de `.env`.
3. En el frontend: `SECURITY_PROVIDER=baseline` y `USE_MOCKS=false`. El entrypoint ya se niega a arrancar con `USE_MOCKS=true` sin `ALLOW_MOCKS=true` (`40-env-js.sh` líneas 7-10); no definir `ALLOW_MOCKS`.
4. Aprovisionamiento de permisos: ejecutar `provision_asistencias.py verify` y, si falta algo, `pdp`; depurar sobrantes con `pdp --prune` solo con autorización (TD-072, TD-073). Por la decisión 25B (2026-12-10) `prune-resources --apply` está abierto al equipo; confirmar con Seguridad antes de usarlo en producción **[NO VERIFICADO]**.
5. Sin sesión por cookie `HttpOnly`/BFF: diferida (TD-110).

## 3. TLS, cabeceras y CORS

- **TLS:** terminación en un proxy inverso de la universidad delante de SPA, API e IdP. El repositorio no define ese proxy para producción **[NO VERIFICADO]**; el Traefik de `docker-compose.replicas.yml` es solo de prueba de carga con 2 réplicas.
- **HSTS:** `ENABLE_HSTS=true` en el contenedor del frontend, solo con TLS activo (`40-env-js.sh` líneas 83-85).
- **CSP:** la genera el entrypoint a partir de `API_URL`, `KEYCLOAK_URL`, `SECURITY_BASELINE_URL` y `SECURITY_BASELINE_ISSUER_URL`; orígenes adicionales con `CSP_EXTRA_CONNECT_SRC` y `CSP_EXTRA_SCRIPT_SRC` (líneas 50-79). En producción esas URL deben ser `https://`.
- **CORS:** `APP_SECURITY_CORS_ALLOWED_ORIGINS` (por defecto solo `http://localhost:4200` y `http://127.0.0.1:4200`; `application.yml` línea 643). Definir exactamente el origen HTTPS de la SPA, sin comodines.
- **SSE por proxy:** el nginx del frontend ya desactiva `proxy_buffering` en dos `location` (líneas 81 y 96 de `default.conf.template`); si hay otro proxy delante, debe hacer lo mismo para `/api/v1/realtime/stream` **[NO VERIFICADO]**.
- **Caché:** `index.html` con `no-cache` y assets con hash inmutables ya están resueltos (TD-109 cerrada).
- **Gestión del backend:** `MANAGEMENT_SERVER_PORT` (8090) solo en red interna; no usar `MANAGEMENT_SERVER_ADDRESS=0.0.0.0` (TD-022).

## 4. Secretos en Key Vault

- El proveedor de bóveda por defecto es `azure_keyvault` (`APP_ADAPTERS_VAULT_PROVIDER`, `application.yml` línea 281) con `AZURE_KEYVAULT_ENDPOINT`; los perfiles `dev` y `local` lo cambian a variables de entorno, por eso no deben usarse.
- Con `app.secrets.runtime-from-vault.enabled=true` (por defecto) los secretos de ejecución (BD, Keycloak, PDP/PEP, MinIO, notificaciones) se leen del Key Vault al arrancar; un secreto ausente cae a su variable de entorno (`application.yml` líneas 632-637). En producción conviene que ninguno caiga a variable de entorno **[NO VERIFICADO: no hay prueba de que el arranque falle si falta alguno]**.
- Inventario de secretos: `GestioAsistenciaBackend/docs/security/SECRETS_INVENTORY.md`.
- Las credenciales de laboratorio de `AGENTS.md` no se usan en producción. Rotación con procedimiento y responsable (TD-099, TD-101). La certificación contra un Key Vault real sigue pendiente (TD-027, TD-092).

## 5. Perfiles de Spring y configuración

- Ejecutar el backend **sin** `SPRING_PROFILES_ACTIVE=dev` ni `local`. El `Dockerfile` no fija perfil; el perfil lo decide el entorno. Ojo: `init-env.ps1` de Infra escribe `SPRING_PROFILES_ACTIVE=dev` en el `.env` del laboratorio (línea 345) y `stack.ps1` usa `local` por defecto (línea 204); ese valor no debe copiarse a producción.
- Los logs van solo a stdout en JSON (logstash); el archivo JSONL solo se activa con `ASISTENCIAS_UCO_LOG_FILE` (`application.yml` líneas 176-178). Dejarlo vacío en contenedores.
- La imagen corre como usuario `10001`, expone 8080 y trae `HEALTHCHECK` (`Dockerfile` líneas 50-56).
- Zona horaria: la regla del proyecto es mostrar siempre `America/Bogota` y guardar en UTC. No se encontró `TZ` fijada en el `Dockerfile` del backend ni en `asis-app.compose.yml` **[NO VERIFICADO: confirmar que la hora mostrada es Bogotá en el servidor real]**.
- Proveedores de catálogos (`APP_ADAPTERS_PARAMETER_CATALOG_PROVIDER`, `APP_ADAPTERS_MESSAGE_CATALOG_PROVIDER`, `MESSAGEUCOLAB_FALLBACK`): definirlos a propósito (REQUISITOS_PRODUCCION 4).

## 6. Base de datos y migraciones

Orden, siempre con respaldo previo:

1. **Respaldo** completo de la base (`BACKUP DATABASE ... WITH CHECKSUM`) y copia fuera del servidor **[NO VERIFICADO: no existe script de respaldo de producción; el flujo `datos-prueba cargar` hace respaldo previo solo en el laboratorio]**.
2. `.\scripts\migrar.ps1` (`-Modo Estado`, solo lectura) para ver `APLICADA / BASELINE / PENDIENTE / DERIVA`. Con `DERIVA` (archivo cambiado tras aplicarse) la tarea se detiene: no seguir.
3. `.\scripts\migrar.ps1 -Modo Aplicar` aplica las pendientes en orden y registra cada una en `dbo.MigracionAplicada`. **Nunca** `-Modo Aplicar` sin haber visto antes `-Modo Estado`: con `MigracionAplicada` vacía re-ejecuta todo desde la versión 5. En una base sin registro usar primero `-Modo Detectar` y `-Modo Baseline -SoloDetectadas`. Fuente: cabecera de `GestioAsistenciaDB/scripts/migrar.ps1`.
4. `deploy_schema.ps1` solo después de las migraciones (TD-081) y sin sembrar cuentas (TD-101).
5. Usuario SQL de mínimo privilegio y un solo rol de aplicación (TD-099); índices únicos de correo y documento (TD-093); vistas sin `password` (TD-100).

Reversión de BD: los `*_down.sql` **no** los aplica `migrar.ps1`; se ejecutan a mano y se borra la fila de `MigracionAplicada` (cabecera del script). El camino seguro es restaurar el respaldo del paso 1.

## 7. Despliegue y rollback por versión de imagen

Hoy las imágenes se construyen localmente como `asistencias-backend:develop` y `asistencias-frontend:develop` (`stack/asis-app.compose.yml` líneas 38 y 64). No hay registro de imágenes ni versionado de releases en estos repositorios **[NO VERIFICADO]**. Propuesta:

1. Etiquetar cada release con una versión inmutable (por ejemplo `asistencias-backend:1.0.0`) y publicarla en un registro de la universidad; nunca desplegar `:develop` ni `:latest`.
2. Orden de despliegue: respaldo, migraciones (sección 6), backend, frontend. El esquema nuevo debe ser compatible hacia atrás con la versión de backend anterior para poder volver atrás sin tocar la BD **[NO VERIFICADO: no hay política de compatibilidad entre migraciones y versiones del backend]**.
3. Verificación posterior: `GET /actuator/health` en el puerto de gestión, sesión PKCE de un usuario real y `test_all_hus.ps1` contra el entorno de prueba antes del cambio (REQUISITOS_PRODUCCION 6).
4. **Rollback:** volver a la etiqueta anterior de backend y frontend (cambiar la etiqueta y recrear los contenedores). Si hubo migración no reversible, restaurar el respaldo de la sección 6; hasta la fecha no se ha ensayado **[NO VERIFICADO]**.
5. Los secretos y la configuración viajan por entorno, no dentro de la imagen; el frontend se parametriza al arrancar con `40-env-js.sh` (genera `assets/env.js`), así que no hay que reconstruirlo por entorno.

## 8. Tiempo real (SSE)

- `local-sse` (por defecto) es en memoria de **una** JVM: eventos efímeros, sin replay; el estado se recupera por API. Con una sola réplica es suficiente.
- Con varias réplicas, `APP_ADAPTERS_REALTIME_PROVIDER=redis-sse` (relevo por Redis Pub/Sub, canal `APP_ADAPTERS_REALTIME_REDIS_CANAL`) y `spring.data.redis.*`; Redis no tiene persistencia y su caída degrada al SSE local sin tumbar el backend (`application.yml` líneas 56-57, 141, 298-305). Guía: `GestioAsistenciaBackend/docs/architecture/cache-y-tiempo-real.md`.
- Límite por usuario: `APP_ADAPTERS_REALTIME_MAX_CONEXIONES_POR_USUARIO` (10 por defecto; el siguiente recibe 429 `RTM_001`, TD-104).
- El balanceador debe permitir conexiones largas sin buffering **[NO VERIFICADO]**. La prueba de dos réplicas existe solo como balanceador de prueba (`docker-compose.replicas.yml`).
- Contrato de eventos: `docs/contracts/events/REALTIME_EVENT_CONTRACT.md`. Los eventos son de mejor esfuerzo y no garantizan entrega a desconectados.

## 9. Notificaciones (outbox)

- El backend escribe la outbox y entrega por HTTP al servicio propio `notificaciones-uco` con `idempotencyKey`. Variables: `NOTIFICACIONES_SERVICE_URL`, `NOTIFICACIONES_API_KEY` (secreto, Key Vault), `NOTIFICACIONES_APLICACION`, `NOTIFICACIONES_IDIOMA` (`application.yml` líneas 95-106).
- Sin `NOTIFICACIONES_SERVICE_URL` el remitente de la outbox cae a `log` y los correos **no se envían** (línea 620). Verificar que la URL esté definida y `APP_ADAPTERS_NOTIFICATION_PROVIDER` sea `outbox` o `composite` y no `log` (línea 325).
- Reintentos por defecto: 5 intentos, backoff de 30 s a 15 min, retención 30 días, lote de 50 (líneas 620-630). Si hay varias réplicas del backend, el arrendamiento (`lease`) y `instance-id` evitan el doble envío **[NO VERIFICADO bajo carga]**.
- El servicio de notificaciones necesita su propia base `notificacionesdb` (Flyway), SMTP real y su secreto de API; su despliegue en servidor no está documentado aquí **[NO VERIFICADO]** (ver `GestioAsistenciaBackend/servicios/notificaciones`).

## 10. Observabilidad

- Trazas OTLP por HTTP al colector: `MANAGEMENT_OPENTELEMETRY_TRACING_EXPORT_OTLP_ENDPOINT` (por defecto `http://localhost:4318/v1/traces`; debe apuntar al colector real) y `MANAGEMENT_TRACING_SAMPLING_PROBABILITY` (0,1 por defecto) (`application.yml` líneas 150-170).
- Métricas por `/actuator/prometheus` en el puerto de gestión; la exportación de métricas y logs por OTLP está desactivada (`enabled: false`).
- Logs en stdout con `correlationId`, `traceId`, `spanId`. El stack Grafana/Prometheus/Loki/Tempo/Alloy de `asis-obs` es de laboratorio; la pila de producción la decide la universidad **[NO VERIFICADO]**.

## 11. Pendientes para cerrar TD-108

- [ ] La universidad define servidores, dominios, proxy/TLS, registro de imágenes y Keycloak de producción.
- [ ] Ensayar el procedimiento completo (respaldo, migración, despliegue, rollback) en un entorno de preproducción y corregir este documento con lo observado.
- [ ] Comprobar cada marca **[NO VERIFICADO]**.
- [ ] Mover lo confirmado a un runbook definitivo y cerrar TD-108.
