---
status: active
type: runbook
scope: production-readiness
owner: devops-team
last-reviewed: 2026-12-10
---

# Requisitos para un despliegue real en producción

> **Alcance (2026-11-16).** La entrega actual es una demostración con imágenes Docker. El despliegue en servidores de la universidad es futuro. Esta es una lista de comprobación de lo que la universidad debe resolver antes de ese despliegue. Desde el 2026-12-10 el Backend trae el perfil `prod`, que hace fallar el arranque si falta algo de lo marcado «(perfil `prod`)»; lo que solo se comprueba en el entorno real es una tarea de despliegue (`DESP-nn`) en el [runbook](PRODUCCION_BORRADOR.md#12-tareas-de-despliegue-lista-de-verificación). Cada punto remite a su deuda en [TECHNICAL_DEBT.md](../baseline/TECHNICAL_DEBT.md). El procedimiento en borrador está en [PRODUCCION_BORRADOR](PRODUCCION_BORRADOR.md).

## 1. Red y transporte

- [ ] **TLS y dominios.** Terminación TLS para la SPA, la API y el IdP; hoy todo va por HTTP en el laboratorio. El backend exige `https` en el emisor OIDC, en los orígenes CORS y en la URL pública del frontend (perfil `prod`); el proxy es DESP-03 (TD-108).
- [ ] **HSTS.** Activar `ENABLE_HSTS=true` en el contenedor del frontend solo detrás de TLS (`docker-entrypoint.d/40-env-js.sh`) (TD-108).
- [ ] **Puerto de gestión del backend.** `/actuator/health` y `/actuator/prometheus` salen por `MANAGEMENT_SERVER_PORT` (8090) en `127.0.0.1`; no publicarlo fuera de la máquina o la red interna y no usar `MANAGEMENT_SERVER_ADDRESS=0.0.0.0` (perfil `prod`: el arranque falla; TD-022, cerrada con esta condición).
- [ ] **Caché de nginx.** `no-cache` para `index.html` y caché larga e inmutable para los assets con hash; hoy solo `assets/env.js` tiene `Cache-Control` (TD-109).

## 2. Identidad y sesión

- [ ] **Keycloak en modo `start`, no `start-dev`.** Los composes de laboratorio usan `start-dev` (Infra y `Complementos/Seguridad`); las condiciones que debe cumplir el Keycloak real están en el runbook (sección 2) y se comprueban en DESP-04 (TD-108).
- [x] **`SECURITY_BASELINE_PEP_ENVIRONMENT=prod`.** Lo fija el perfil `prod` y el arranque lo exige (TD-108).
- [ ] **`SECURITY_PROVIDER=legacy` prohibido** (frontend; en el backend el perfil `prod` ya lo rechaza): el modo `legacy` guarda un refresh token en `sessionStorage`; solo `baseline` (Authorization Code + PKCE, access token en memoria) (TD-110, TD-106).
- [ ] **`USE_MOCKS` prohibido.** La imagen de entrega no debe arrancar con `USE_MOCKS=true`; hoy el entrypoint no lo impide (TD-102).
- [ ] **`environment.production` verdadero** en el build de producción del frontend (TD-103).
- [ ] **Sesión por cookie `HttpOnly` / BFF**, si la universidad lo exige: exige cliente confidencial y revisar tres contratos congelados que fijan Bearer (TD-110).
- [ ] **Depurar permisos sobrantes del PDP** con `provision_asistencias.py pdp --prune` (lo ejecuta el dueño del componente, DEC-071) y recursos huérfanos con `prune-resources --apply` (cualquier integrante del equipo puede correrlo, decisión 2026-12-10, tema 25B), seguido de `verify` y `verify-decisions` (TD-072, TD-073).

## 3. Base de datos

- [ ] **Usuario SQL de mínimo privilegio y un solo rol.** El generador de entorno ya conecta el backend como `app_asistencias_user` dentro de `rol_asistencias_runtime` (TD-099, cerrada); en producción, usar un login propio por ambiente y rotar su clave.
- [ ] **Sin cuentas semilla.** `deploy_schema.ps1` siembra cuentas con credenciales fijas; no sembrarlas en producción (TD-101).
- [ ] **Vistas sin la columna `password`** y sin `SELECT` general sobre `uv_%` para el rol de aplicación (TD-100).
- [ ] **Orden de despliegue:** migraciones antes de `deploy_schema`, y `migrar.ps1 -Modo Estado` antes de cualquier `-Modo Aplicar` (TD-081; véase [PRUEBAS_LOCALES](PRUEBAS_LOCALES.md)).
- [ ] **Índices únicos** de correo, tipo y número de documento, y de `usuario` en las tablas de rol, antes de abrir altas masivas (TD-093).
- [ ] **Copias de seguridad y rollback.** Procedimiento escrito en el runbook (secciones 6 y 7: respaldo, reversión con `down`, restauración y vuelta de etiqueta de imagen); falta ensayarlo en preproducción (DESP-06, TD-108).

## 4. Backend y configuración

- [x] **Perfiles `dev` y `local` de Spring prohibidos** junto a `prod` (`SPRING_PROFILES_ACTIVE=prod`; el arranque falla si están activos) (TD-108).
- [ ] **Secretos en Key Vault** (`SecretVaultPort`) sin valores por defecto ni `.env` con credenciales; el perfil `prod` exige los obligatorios, incluida `VERIFICACION_CORREO_CLAVE_ENLACE` de 32 caracteres o más (TD-126). Que ninguno caiga a variable de entorno se comprueba en DESP-02 (TD-027).
- [ ] **Azure App Configuration y Key Vault reales** certificados con evidencia sanitizada; en el laboratorio no se usan (DESP-02; TD-027, TD-054, TD-092).
- [ ] **`MESSAGEUCOLAB_FALLBACK`** definido a propósito (`sqlserver` o `azure`; con `none` el usuario ve códigos como `VCE_006`) y una sola aplicación "Asistencias UCO" por ambiente en MessageUcoLab (TD-092).
- [ ] **Rotación de credenciales** de SQL, MinIO, identidades de servicio y secretos del PDP, con procedimiento y responsable (TD-099, TD-101).
- [ ] **Gates remotos de CI** (ruleset y checks requeridos) con evidencia (TD-023).

## 5. Tiempo real y escala

- [ ] **Límites del SSE:** máximo de conexiones por usuario y revalidación del ámbito tras suscribir (TD-104).
- [ ] **Varias réplicas:** el proveedor por defecto es `local-sse` (en memoria de una JVM). Con varias réplicas se activa `redis-sse` (REDIS-001: relevo por Redis Pub/Sub, ADR-007); el código está listo y la comprobación con réplicas reales es DESP-01 (TD-003, TD-063). La entrega de correos ya es durable (outbox con reintentos y recuperación, TD-011); los eventos SSE siguen siendo de mejor esfuerzo por decisión (ADR-007).
- [ ] **Diagnóstico del tiempo real:** métricas de conexiones y latencia de entrega y componente `realtime` en `/actuator/health`, con alertas (DESP-09; TD-018, TD-050). `POST /realtime/emit` queda apagado con el perfil `prod`.

## 6. Verificación previa al despliegue

- [ ] `infra.ps1 verify` (secretos y contratos) y `scripts/tests/test_all_hus.ps1` contra el stack real en modo `baseline`.
- [ ] Un conjunto de E2E de interfaz contra el backend real, no contra el simulador (TD-106).
