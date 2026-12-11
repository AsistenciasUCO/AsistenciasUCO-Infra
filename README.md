# 🏛️ AsistenciasUCO-Infra — 4ª Capa: Gobernanza, Infraestructura y Flujo de Desarrollo

> **Ecosistema:** Sistema de Gestión de Asistencia UCO  
> **Ámbito:** Ecosistema `GestionAsistencia` (cuatro repositorios: Base de Datos, Backend API, Frontend Web e Infraestructura)  
> **Rol:** Cuarta Capa Transversal — Única Fuente de Verdad (SSOT) para Gobernanza, Hardening, Contratos WORM, Orquestación de Contenedores y Automatización DevSecOps.  
> **Versión:** 2.0.0  
> **Última revisión documental:** 2026-12-10 (versiones y conteos: ver las fuentes citadas en cada sección)  

---

## 1. Visión y Arquitectura de la 4ª Capa

El ecosistema Asistencias UCO está diseñado en 3 capas de ejecución desacopladas gobernadas y soportadas por 1 capa transversal de infraestructura y ley técnica:

```text
┌─────────────────────────────────────────────────────────────────────────────┐
│                       4. AsistenciasUCO-Infra                               │
│     (Gobernanza SSOT, Contratos WORM, Hardening, Contenedores & Scripts)    │
│  • Constitución Técnica Única (CONSTITUTION.md)                             │
│  • Contratos Inmutables SHA-256 (OpenAPI 3.0, T-SQL SPs/Vistas, Eventos SSE)│
│  • Orquestador Docker Compose modular por Perfiles (core, full)             │
│  • Hardening Least Privilege (app_asistencias_user, 127.0.0.1, Security Headers)│
│  • Suite de Automatización PowerShell (Orquestación, Cloud Sync, Calidad)   │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       │ Rige, despliega y monitorea:
        ┌──────────────────────────────┼──────────────────────────────┐
        ▼                              ▼                              ▼
┌──────────────────┐          ┌──────────────────┐          ┌──────────────────┐
│ 1. Base de Datos │          │    2. Backend    │          │   3. Frontend    │
│  (SQL Server)    │          │  (Spring Boot)   │          │    (Angular)     │
│  • Smart Database│          │  • Clean Arch    │          │  • Standalone    │
│  • Transaccional │          │  • Puertos & Adp │          │  • Signals       │
│  • Vistas/SPs    │          │  • REST & OTel   │          │  • Tailwind CSS  │
└──────────────────┘          └──────────────────┘          └──────────────────┘
```

---

## 2. Estructura de Directorios

```text
AsistenciasUCO-Infra/
├── .env.example               # SSOT Canónico de variables de entorno y límites
├── .gitignore                 # Blindaje contra fugas de .env, certificados y .bak
├── docker-compose.yml         # Orquestador Docker maestro gobernado por perfiles
│
├── components/                # Definiciones modulares de contenedores e inicialización
│   ├── sqlserver/             # SQL Server 2022 (Collation Modern_Spanish_CI_AS, RAM 2GB)
│   │   ├── init/              # 01-hardening-least-privilege.sql (rol de mínimo privilegio; el vigente es rol_asistencias_runtime en el repo de BD)
│   │   └── scripts/           # deploy-schema.ps1, seed-clean-data.ps1, test-summary.ps1
│   ├── keycloak/              # Keycloak propio 26.7.1 + PostgreSQL 17 (solo contingencia; el IAM por defecto es Security Baseline)
│   │   ├── realm-import/      # asistencias-uco-realm.json (Roles, clients, idUsuario)
│   │   └── scripts/           # bootstrap.ps1, seed-users.ps1, get-token.ps1, etc.
│   ├── observability/         # OTel Collector Contrib + Prometheus v3 + Grafana
│   │   ├── otel-collector/    # config.yaml (OTLP gRPC/HTTP pipelines)
│   │   ├── prometheus/        # prometheus.yml (Scrape de OTel, Actuator, Keycloak)
│   │   └── grafana/           # Provisioning automático de Prometheus datasource
│   └── proxy/                 # Traefik v3 Reverse Proxy
│       ├── traefik.yml        # Configuración estática y dashboard
│       └── dynamic/           # middlewares.yml (HSTS, CSP, X-Frame-Options DENY)
│
├── scripts/                   # Suite de automatización centralizada
│   ├── orchestration/         # start-dev.ps1, stop-dev.ps1, status-dev.ps1, start-apps.ps1, load-env.ps1
│   ├── cloud-sync/            # sync-appconfig.ps1, export-catalogs.ps1
│   ├── security/              # check-secrets.ps1 (Escaneo estático DevSecOps)
│   ├── tests/                 # test_all_hus.ps1 (suite E2E vigente, PKCE contra Security Baseline), Get-SpaToken.ps1
│   └── quality/               # verify-contracts.ps1, check-terminos-retirados.ps1, test-backend.ps1
│
├── docs/                      # Biblioteca de conocimiento, contratos y gobernanza
│   ├── governance/            # CONSTITUTION.md, SOURCE_OF_TRUTH.md, API_DESIGN_RULES.md, DoR, DoD
│   ├── contracts/             # Contratos públicos inmutables WORM y firmas .sha256
│   │   ├── openapi/           # openapi-golden-path.yaml, BACKEND_GOLDEN_PATH_CONTRACT.md
│   │   ├── db/                # DB_BASELINE_CONTRACT.md, DB_DEVELOP_FREEZE_ADDENDUM.md
│   │   └── events/            # REALTIME_EVENT_CONTRACT.md (SSE Events)
│   ├── baseline/              # LINEA_BASE.md, TECHNICAL_DEBT.md (registro único y vigente de deuda técnica)
│   ├── hardening/             # SECURITY_AND_HARDENING.md
│   ├── runbooks/              # PRUEBAS_LOCALES.md (vigente), DEMO_DOCKER.md, REQUISITOS_PRODUCCION.md, PRODUCCION_BORRADOR.md
│   ├── archive/               # Documentos históricos (ver el aviso al inicio de cada uno)
│   └── user-stories/          # Catálogo maestro de Historias de Usuario (HU-CATALOG.md)
└── README.md                  # Este documento
```

---

## 3. Perfiles de Contenedores Docker (Ahorro de RAM)

Para evitar saturar la memoria RAM en el equipo de desarrollo, el orquestador maestro gestiona los servicios mediante **perfiles (`profiles`)**:

| Perfil | Servicios Incluidos | RAM Máxima | Caso de Uso |
| :--- | :--- | :---: | :--- |
| **`core`** *(Default del compose)* | SQL Server 2022 + Keycloak propio 26 (contingencia) + Postgres DB | ~3.5 GB | Desarrollo diario de Backend y Frontend. |
| **`observability`** | OpenTelemetry Collector + Prometheus + Grafana | ~1.0 GB | Monitoreo de trazas OTLP, logs JSONL y métricas. |
| **`azure`** | Azurite (Emulación de Storage Blobs/Queues) | ~512 MB | Pruebas de almacenamiento offline. |
| **`proxy`** | Traefik v3 con Hardened Headers | ~128 MB | Terminación de cabeceras de seguridad y proxy. |
| **`cache`** | Redis 7.4 (REDIS-001), sin persistencia, tope 128 MB | ~160 MB | Caché de consultas y tiempo real entre réplicas del Backend. |
| **`full`** | Todos los 8 contenedores simultáneos | ~5.2 GB | Pruebas de integración total antes de release. |

**Dos réplicas del backend (VAL-oleada3, REA-06 / F12-08).** `docker-compose.replicas.yml` es un proyecto Compose aparte
(`asistencias-uco-replicas`, no toca los perfiles de arriba ni necesita `.env`): un Traefik de prueba en `127.0.0.1:8088`
que reparte round-robin entre las réplicas del host (8080 y 8082; el 8082 choca con la administración de Pulsar de la sección `ext-parametros`, no usar ambos a la vez) con health check por réplica en su puerto de gestión
(`components/proxy/replicas/`). Las réplicas se arrancan desde el backend con `.\scripts\load\start-replicas.ps1 -Replicas 2`
y la carga con `.\scripts\load\run-load-test.ps1`. Con Redis arriba (perfil `cache` o sección `asis-cache`) y las réplicas arrancadas con
`APP_ADAPTERS_CACHE_PROVIDER=redis` y `APP_ADAPTERS_REALTIME_PROVIDER=redis-sse`, ambas comparten la caché, el límite del QR y
los eventos SSE (un evento publicado en una réplica llega a los clientes conectados a la otra). Resultados y guía: [work item](docs/work-items/VAL-oleada3-carga/PLAN.md).

```powershell
docker compose -f docker-compose.replicas.yml up -d    # http://127.0.0.1:8088
docker compose -f docker-compose.replicas.yml down     # sin -v: no tiene volúmenes
```

---

## 4. Comandos Rápidos del Flujo de Desarrollo

> **Flujo vigente:** el laboratorio se levanta por secciones con `.\AsistenciasUCO-Infra\infra.ps1 stack up <escenario>` y luego `.\AsistenciasUCO-Infra\infra.ps1 datos-prueba cargar -Yes` (BD, Seguridad del equipo con Security Baseline, backend y frontend en contenedores; 73 usuarios de prueba, lista en `USUARIOS.md`). Las guías son [PRUEBAS_LOCALES.md](docs/runbooks/PRUEBAS_LOCALES.md) y [stack/README.md](stack/README.md) (tabla única de puertos y versiones). El Keycloak propio (`:8081`, realm `asistencias-uco`, modo `legacy`) queda como sección de contingencia (`asis-contingencia`, solo emergencias). Los comandos de `scripts\orchestration` de abajo corresponden al perfil `core` anterior y se conservan solo por compatibilidad.

Todos los comandos se ejecutan desde PowerShell:

```powershell
# 1. Iniciar entorno de desarrollo local (Perfil core por defecto: BD + IAM + Apps)
cd AsistenciasUCO-Infra\scripts\orchestration
.\start-dev.ps1

# 2. Levantar solo los contenedores de BD e IAM (sin lanzar Backend ni Frontend en host)
.\start-dev.ps1 -ContainersOnly

# 3. Levantar con suite completa de observabilidad
.\start-dev.ps1 -Profile observability

# 4. Diagnosticar estado de contenedores, puertos y endpoints HTTP
.\status-dev.ps1

# 5. Detener limpiamente aplicaciones (8080, 4200) y apagar contenedores
.\stop-dev.ps1

# 6. Detener aplicaciones pero mantener contenedores activos en background
.\stop-dev.ps1 -KeepContainers
```

---

> **Nota sobre `scripts/orchestration/init-env.ps1`:** por defecto genera el `.env` con `-SecurityMode own` y `APP_ADAPTERS_IDENTITY_PROVIDER=keycloak` / `APP_ADAPTERS_SECURITY_PROVIDER=keycloak` (flujo anterior, Keycloak propio). El proveedor vigente es `baseline` (Security Baseline); el backend lo usa por defecto cuando esas variables no están definidas. El laboratorio se levanta con `infra.ps1 stack up`, que ya fija `baseline`. Si genera el `.env` a mano, use `-SecurityMode baseline` y revise esas dos variables.

## 5. Quality Gates y Seguridad DevSecOps

```powershell
# Verificar integridad criptográfica de contratos WORM (OpenAPI, DB, SSE)
cd AsistenciasUCO-Infra\scripts
.\quality\verify-contracts.ps1

# Escanear código buscando credenciales quemadas o archivos .env expuestos
.\security\check-secrets.ps1

# Ejecutar suite de pruebas de Backend
.\quality\test-backend.ps1 -Profile Unit
.\quality\test-backend.ps1 -Profile Integration

# Ejecutar la suite E2E de Historias de Usuario (PKCE contra Security Baseline; requiere el laboratorio arriba)
.\tests\test_all_hus.ps1          # o: .\infra.ps1 test-e2e

# Buscar términos retirados en la documentación (también corre dentro de .\infra.ps1 verify)
.\quality\check-terminos-retirados.ps1
```

---

## 6. Enlaces a la Documentación Normativa

* **Constitución Técnica Suprema:** [`docs/governance/CONSTITUTION.md`](docs/governance/CONSTITUTION.md)
* **Fuentes de Verdad (SSOT):** [`docs/governance/SOURCE_OF_TRUTH.md`](docs/governance/SOURCE_OF_TRUTH.md)
* **Reglas de Diseño de API:** [`docs/governance/API_DESIGN_RULES.md`](docs/governance/API_DESIGN_RULES.md)
* **Definition of Ready (DoR):** [`docs/governance/DEFINITION_OF_READY.md`](docs/governance/DEFINITION_OF_READY.md)
* **Definition of Done (DoD):** [`docs/governance/DEFINITION_OF_DONE.md`](docs/governance/DEFINITION_OF_DONE.md)
* **Guía de Hardening y Mínimo Privilegio:** [`docs/hardening/SECURITY_AND_HARDENING.md`](docs/hardening/SECURITY_AND_HARDENING.md)
* **Pruebas locales (guía vigente):** [`docs/runbooks/PRUEBAS_LOCALES.md`](docs/runbooks/PRUEBAS_LOCALES.md)
* **Requisitos para un despliegue real:** [`docs/runbooks/REQUISITOS_PRODUCCION.md`](docs/runbooks/REQUISITOS_PRODUCCION.md)
* **Borrador de runbook de producción (TD-108, no verificado):** [`docs/runbooks/PRODUCCION_BORRADOR.md`](docs/runbooks/PRODUCCION_BORRADOR.md)
* **Guía de seguridad (Security Baseline, contingencia `legacy`):** [`docs/hardening/GUIA_SEGURIDAD.md`](docs/hardening/GUIA_SEGURIDAD.md)
* **Documentos históricos:** [`docs/archive/`](docs/archive/) (puesta en marcha anterior, migración, inventario de la Fase 0, guías de seguridad previas)
* **Catálogo de Deuda Técnica:** [`docs/baseline/TECHNICAL_DEBT.md`](docs/baseline/TECHNICAL_DEBT.md)
