# Guía de Seguridad: Security Baseline y Keycloak propio de contingencia

> **Ámbito:** Infraestructura transversal, Backend Spring Boot y Frontend Angular  
> **Ecosistema:** Sistema de Gestión de Asistencia UCO  
> **Última revisión:** 2026-12-10  
> **Reemplaza a:** `SECURITY_SWITCH_GUIDE.md`, `SECURITY_BASELINE_INTEGRATION.md` y `SECURITY_BASELINE_UPGRADE_GUIDE.md` (en [`../archive/`](../archive/)).  
> **Versiones y puertos:** tabla única en [`stack/README.md`](../../stack/README.md). Este documento no los copia.

---

## 1. Qué está vigente

| Modo | Selector | Estado | Uso |
| :--- | :--- | :--- | :--- |
| **Security Baseline** | `APP_ADAPTERS_SECURITY_PROVIDER=baseline` (frontend: `SECURITY_PROVIDER='baseline'`) | **Vigente** (predeterminado) | Authorization Code + PKCE contra el realm `security-baseline`; el backend valida el JWT y consulta al PEP/PDP. Lo entrega el equipo de Seguridad (sección `ext-seguridad` del laboratorio). |
| **Keycloak propio** | `legacy` (backend y frontend) | **Solo contingencia** | Realm `asistencias-uco` (sección `asis-contingencia`). El modo `legacy` guarda un refresh token en `sessionStorage`: no cumple la regla de tokens solo en memoria, está prohibido fuera del laboratorio (`docs/runbooks/REQUISITOS_PRODUCCION.md`). |

Reglas de producto que no cambian con el modo:

* El access token vive solo en memoria; nunca en `localStorage` ni `sessionStorage` (Constitución 4.04). Cookies `HttpOnly` y CSRF son trabajo futuro (TD-110).
* El access token dura 5 minutos (se renueva por PKCE) y la sesión SSO 30 minutos; un 401 por token vencido es normal en el laboratorio.
* Un 403 en una ruta o cuenta nueva suele ser del PDP, no del backend: el perfil de una cuenta nueva lo asigna el equipo de Seguridad (H-03); en pruebas se asigna el rol a mano. Para rutas nuevas: `provision_asistencias.py verify` y luego `pdp` (aditivo; nunca `--prune`, ver `PRUEBAS_LOCALES.md`).
* La autorización fina la decide el PDP con el catálogo `infra/security-baseline/access-catalog.json` del backend; el ámbito institucional lo resuelve `InstitutionalScopePort`.

## 2. Arquitectura

```text
Frontend (Angular)  ──Bearer JWT──►  Backend (Spring Boot)
   │  PKCE                              │ filtro PEP (fail-closed: 503 si el PEP no responde)
   ▼                                    ▼
Keycloak (realm security-baseline)   PEP ──► PDP (OPA, SurrealDB, Redis)
```

* El backend consulta la decisión al PEP tras validar el JWT; si el PEP no responde, falla cerrado (503).
* La consola de administración de Seguridad (microfrontend) se monta en `/app/seguridad` de la SPA; en el laboratorio la sirve el contenedor `ext-seguridad-consola` (solo lectura del `dist` del componente).
* Orígenes permitidos del PDP, secretos y versión de las imágenes salen de `lab.env` (`%USERPROFILE%\.asistencias-security-lab\lab.env`, fuera de Git).

## 3. Operación en el laboratorio

```powershell
.\AsistenciasUCO-Infra\infra.ps1 stack up basico              # BD + Seguridad + Notificaciones + backend y frontend
.\AsistenciasUCO-Infra\infra.ps1 datos-prueba cargar -Yes     # usuarios de prueba (lista en USUARIOS.md del repo de BD)
.\AsistenciasUCO-Infra\infra.ps1 stack status
```

* **Orden de arranque:** el compose de seguridad usa una subred fija; levante la Seguridad antes que otros stacks para evitar `Pool overlaps with other one on this address space` (si ocurre: `infra.ps1 messages-down`, luego `stack up`).
* **Aprovisionamiento de Asistencias en el PDP** (idempotente, una vez por laboratorio): `GestioAsistenciaBackend/infra/security-baseline/scripts/provision_asistencias.py` con `keycloak`, `pdp`, `users`, `verify` y `verify-decisions`. Use el Python de Windows (el `python` de MSYS no ve `USERPROFILE`). `stack up` y `datos-prueba` ya lo ejecutan de forma aditiva; `--prune` solo lo corre el dueño del PDP (DEC-071).
* **Auto-registro:** el realm entregado trae `registrationAllowed=true`; `stack up` lo desactiva (ver `PRUEBAS_LOCALES.md`).
* **Usuarios y credenciales de laboratorio:** `docs/CREDENCIALES_PRUEBAS_LOCAL.md` del workspace (solo laboratorio local; no se copian aquí).
* **Equipos con espacio en la ruta de `TEMP`:** la JVM necesita `-Djdk.net.unixdomain.tmpdir=C:\jtmp` (`JAVA_TOOL_OPTIONS`); sin eso falla con `Invalid argument: connect`.
* **Versión de Security Baseline:** la define `SECURITY_VERSION` en `lab.env` y la descripción de `ext-seguridad` en `stack/secciones.json`. Cambiar de versión se prueba primero con `provision_asistencias.py verify-decisions` (0 fallos) y el E2E por rol.

## 4. Contingencia: Keycloak propio (`legacy`)

Solo si el componente de Seguridad del equipo no está disponible.

```powershell
.\AsistenciasUCO-Infra\infra.ps1 stack up contingencia        # BD + Keycloak propio + app (backend en proveedor legacy)
.\AsistenciasUCO-Infra\infra.ps1 security-status              # estado del switch en backend y frontend
.\AsistenciasUCO-Infra\infra.ps1 security-switch -Mode own|baseline   # alterna .env y env.js (own = legacy)
.\AsistenciasUCO-Infra\infra.ps1 kc-diagnose | kc-bootstrap | kc-seed | kc-token -Role Docente
```

* El Keycloak propio usa el puerto `8081` y **no convive** con el Catálogo de Parámetros (`ext-parametros`), que usa el mismo puerto.
* Los usuarios que siembra `kc-seed` son los de la semilla mínima anterior (`db-seed`); para pruebas completas use `datos-prueba cargar` con Security Baseline.
* Los comandos `kc-*` y `security-switch` existen solo para esta contingencia.

## 5. Código que sostiene el switch

* Backend: `SecurityPepEnforcementFilter` y `SecurityConfig` (`GestioAsistenciaBackend/src/main/java/co/edu/uco/asistenciasuco/infrastructure/config/security/`); con `legacy` el filtro PEP se omite.
* Frontend: `public/assets/env.js` (editable en caliente) y `src/environments/environment.ts`; `auth.service.ts` mantiene el scope OIDC `openid email profile` compatible con ambos modos.

## 6. Hallazgos abiertos para el equipo de Seguridad (conservados del histórico)

* **S-02:** secretos literales y un secreto por defecto del cliente técnico del PEP en el material entregado originalmente.
* **S-04:** subred fija en el compose de laboratorio; sugerible no fijarla o documentar el rango.
* **S-05:** `provision_asistencias.py pdp` exige el usuario `lab-pdp-admin` con rol `ADMIN` en `asistencias-backend`; ningún script del repo lo crea.
* **S-06:** hay dos roles `ADMIN` (uno por aplicación) con el mismo nombre en el desplegable de asignación.
* **S-07:** la aplicación anterior `asistencias-backend` sigue en el PDP junto a `asistencias-uco`; su retiro no está decidido (relacionado con TD-073).

Historia de la integración (versiones 0.1.6 a 0.1.9, migración de volúmenes, evidencia de verificación por rol): [`SECURITY_BASELINE_INTEGRATION.md`](../archive/SECURITY_BASELINE_INTEGRATION.md), [`SECURITY_BASELINE_UPGRADE_GUIDE.md`](../archive/SECURITY_BASELINE_UPGRADE_GUIDE.md) y [`SECURITY_SWITCH_GUIDE.md`](../archive/SECURITY_SWITCH_GUIDE.md).
