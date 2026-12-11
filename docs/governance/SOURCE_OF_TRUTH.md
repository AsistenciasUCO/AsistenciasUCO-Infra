---
status: active
type: normative
scope: transversal-all-layers
owner: architecture-and-devops-team
last-reviewed: 2026-12-10
---

# 🏛️ Autoridad y Fuentes de Verdad (Single Source of Truth - SSOT)

Este documento establece la jerarquía de autoridad, precedencia documental y demarcación de límites entre las cuatro capas del **Sistema de Gestión de Asistencia UCO** (`GestioAsistenciaDB`, `GestioAsistenciaBackend`, `GestioAsistenciaFrontend` e `AsistenciasUCO-Infra`).

---

## 1. Precedencia Formal de Autoridad

Dentro de cualquier decisión técnica o implementación, la precedencia es estrictamente la siguiente:

1. **Contratos Aprobados WORM y Architecture Decision Records (ADRs) vigentes:**
   - Contratos inmutables formalizados en `AsistenciasUCO-Infra/docs/contracts/` con su correspondiente firma `.sha256`.
2. **Constitución Técnica y Documentación Normativa Activa (`type: normative`, `status: active`):**
   - [`CONSTITUTION.md`](CONSTITUTION.md) (Ley suprema del ecosistema).
   - Reglas de diseño y calidad (`API_DESIGN_RULES.md`, `DEFINITION_OF_READY.md`, `DEFINITION_OF_DONE.md`).
3. **Código y Tests Existentes para Describir el AS-IS:**
   - Evidencia observable y reproducible de comportamiento actual (nunca suposiciones ni código comentado).
4. **Work Item Activo:**
   - Delimita el alcance, pruebas RED y evidencia de una tarea específica en ejecución. Un work item no puede cambiar unilateralmente las normas del sistema.
5. **Runbooks Operativos:**
   - Describen cómo operar, verificar y desplegar, pero nunca inventan comportamiento funcional.
6. **Documentación Histórica o de Archivo:**
   - Provee trazabilidad histórica, pero carece de autoridad vigente ante contradicciones.

---

## 2. Matriz de Ámbitos Independientes

| Ámbito | Fuente de Autoridad Canónica | Límite y Restricción Inviolable |
| :--- | :--- | :--- |
| **DOMAIN & BUSINESS RULES** | Casos de uso e invariantes de negocio en `application/features/**/usecase/domain` y reglas institucionales UCO (20% inasistencia, asistencia potestad del docente). | No copiar reglas de librerías externas o repositorios ajenos sin adaptación. |
| **HTTP CONTRACT** | [OpenAPI Canónico](../contracts/openapi/openapi-golden-path.yaml) congelado bajo WORM. | Ni el frontend ni SQL Server pueden renombrar campos JSON, alterar códigos HTTP o inventar paginación no contratada. |
| **PERSISTENCE CONTRACT** | Esquema DDL, Stored Procedures (`usp_*`) y Vistas (`uv_*`, `uv_auth_*`) de `GestioAsistenciaDB`. | El backend no administra el esquema en runtime. Lee por vistas `uv_*` (JPA) o SP; toda escritura va por SP; el ámbito lo resuelven el SP o las vistas `uv_auth_*`. Prohibido SQL inline y leer tablas directamente. |
| **SECURITY CONTRACT** | Security Baseline (realm `security-baseline`, PDP/PEP; catálogo de accesos `access-catalog.json`), RBAC y `InstitutionalScopePort`. El Keycloak propio (`asistencias-uco-realm.json`) es solo contingencia (`legacy`). | Prohibido inventar roles o claims por comodidad del frontend. El claim `idUsuario` es mandatorio en tokens. |
| **REALTIME CONTRACT** | [Estándar de Eventos SSE](../contracts/events/REALTIME_EVENT_CONTRACT.md) y stream `/api/v1/realtime/stream`. | La base de datos y la API conservan el estado; SSE no es almacén de datos ni admite simulación por polling. |
| **INFRASTRUCTURE & ENVIRONMENT** | Orquestadores Docker, Compose maestro, Least Privilege y `.env.example` en `AsistenciasUCO-Infra`. | Los secretos residen en Key Vault / variables de entorno locales; nunca se versionan contraseñas en Git. |
| **DYNAMIC CONFIG & MESSAGES** | Catálogos del proveedor activo (tabla de proveedores abajo). | Textos en enums de Java o TypeScript son únicamente *fallbacks* ante desconexión temporal. |

**Proveedores de catálogo** (selector `APP_ADAPTERS_MESSAGE_CATALOG_PROVIDER` y `APP_ADAPTERS_PARAMETER_CATALOG_PROVIDER`):

| Catálogo | Proveedor | Formato de clave | Predeterminado |
| :--- | :--- | :--- | :--- |
| Mensajes | `azure` | `messages:user:<CODIGO>` (label `es`) y `messages:technical:<CODIGO>` | Sí (`application.yml`) |
| Mensajes | `messageucolab` | `MSG_<SUFIJO>` (solo letras y dígitos, máximo 10 tras el prefijo; sin etiqueta de idioma) | No |
| Mensajes y parámetros | `sqlserver` | Tablas del catálogo en BD | Perfiles `dev` y `local`, y el laboratorio sin MessageUcoLab ni Catálogo |
| Parámetros | `azure_appconfig` | `<grupo>:<clave>` | Sí (`application.yml`) |
| Parámetros | `catalogoparametros` | `GRUPO.CLAVE` (p. ej. `RED.PROXIES_CONFIABLES`) | No |

Los parámetros de asistencia (tolerancia, máximo de tomas, etc.) viven en el Catálogo de Parámetros; la vista de respaldo en la BD es de solo lectura.

---

## 3. Repositorios Dueños de Contratos Externos

Cuando un módulo requiere consumir un contrato de otro componente, la evidencia versionada del módulo custodio prevalece de forma absoluta:

* **Persistencia:** Stored procedures y vistas liberadas en `GestioAsistenciaDB`.
* **API REST:** Especificación OpenAPI aprobada y congelada.
* **Frontend:** Su código y componentes solo evidencian lo que consumen; el cliente no redefine el contrato del backend.
* **Infraestructura:** Provee el entorno de ejecución, seguridad de red y orquestación; no muta las reglas de negocio.

---

## 4. Protocolo de Bloqueo y Resolución de Conflictos

Si durante una fase de desarrollo o auditoría se detecta una incongruencia entre fuentes autoritativas, el agente o desarrollador debe **detener inmediatamente la implementación dependiente** y aplicar el protocolo:

1. **`CONTRACT_CONFLICT`:** Dos contratos o fuentes normativas se contradicen formalmente. Se registra el ID, ambas fuentes y el ámbito en el work item.
2. **`TEST_CONTRACT_CONFLICT`:** Un test contradice el contrato aprobado. Se devuelve a revisión. **El implementador jamás altera el test RED para forzar su paso.**
3. **`BLOCKED_BY_MISSING_EVIDENCE`:** Falta una fuente necesaria o un ambiente indispensable.

La resolución de bloqueos contractuales exige:
1. Dictamen formal del rol de contratos y arquitectura.
2. Modificación consensuada del contrato y actualización de su firma `.sha256`.
3. Verificación de paridad con `AsistenciasUCO-Infra/scripts/quality/verify-contracts.ps1`.

**Regla de mantenimiento:** al cambiar una regla, se actualiza primero su fuente única (este documento, la Constitución o el contrato) y después las skills y guías que la citan; cada documento enlaza la fuente, no la copia. `infra.ps1 verify` falla si reaparecen términos retirados (ver `scripts/quality/check-terminos-retirados.ps1`).

---

## 5. Directorio y Referencia de Agentes y Skills Operativos

Para consultar el inventario completo de agentes por capa (fases TDD 01 a 06 en Backend) y habilidades operativas (*skills*) de cada capa (Raíz, Base de Datos y Backend), consulta:
👉 [`AGENTS_AND_SKILLS_INDEX.md`](AGENTS_AND_SKILLS_INDEX.md)
