# 🤖 AGENTS_AND_SKILLS_INDEX.md — Catálogo Canónico de Agentes y Habilidades (Skills)

> **Ecosistema:** Sistema de Gestión de Asistencia UCO  
> **Ámbito:** Transversal (`GestionAsistencia`, `GestioAsistenciaDB`, `GestioAsistenciaBackend`, `GestioAsistenciaFrontend`, `AsistenciasUCO-Infra`)  
> **Tipo:** Normativo / Catálogo Operativo (`type: normative`, `status: active`)  
> **Propietario:** Equipo de Arquitectura y DevOps  
> **Última Revisión:** 2026-12-10  

---

## 1. Propósito y Principio de Distribución

Este documento constituye la **fuente única de verdad (SSOT)** que cataloga e indexa la totalidad de agentes especializados y habilidades (*skills*) disponibles en el ecosistema.

### 🏛️ Principio de Co-localización (Scope-Driven Placement)
Por razones de autodescubrimiento técnico en herramientas de IA (Antigravity, Gemini CLI, Claude Code) y principio de mínima exposición:
1. **Las habilidades NO deben moverse a una carpeta central de infraestructura.** Moverlas rompería las rutas relativas de invocación y el contexto nativo de cada capa.
2. **Infraestructura (`AsistenciasUCO-Infra`) actúa como registro maestro y referenciador:** Mantiene este índice actualizado con el propósito, ubicación física y ámbito de responsabilidad de cada activo.

---

## 2. Mapa Rápido de Ubicaciones

```text
c:\Proyectos\GestionAsistencia/
├── .agents/skills/                       # Skills transversales y globales de orquestación
├── GestioAsistenciaDB/
│   └── .agents/skills/                   # Skills especializadas en SQL Server 2022+
├── GestioAsistenciaBackend/
│   └── .claude/
│       ├── agents/                       # Agentes por fase del ciclo TDD (01 a 06)
│       └── skills/                       # Skills modulares de Spring Boot y Cloud
├── GestioAsistenciaFrontend/             # Consumidor de interfaces y contratos UI
└── AsistenciasUCO-Infra/
    └── docs/governance/
        └── AGENTS_AND_SKILLS_INDEX.md    # [ESTE CATÁLOGO MAESTRO]
```

---

## 3. Catálogo de Habilidades Transversales (Workspace Raíz)

Ubicación física: [`/.agents/skills/`](file:///c:/Proyectos/GestionAsistencia/.agents/skills/)

| Skill | Ámbito / Propósito | Archivo Principal |
| :--- | :--- | :--- |
| **`implementar-historia-usuario`** | Metodología y procedimiento estricto para implementar historias de usuario (catálogo vigente en `docs/user-stories/HU-CATALOG.md`) a través de las tres capas (DB, Backend, Frontend) garantizando no-regresión. | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/.agents/skills/implementar-historia-usuario/SKILL.md) |
| **`run-quality-gate`** | Ejecuta la suite integral de Quality Gates (ArchUnit, JUnit 5 en Backend; Vitest, Coverage y Build en Frontend). | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/.agents/skills/run-quality-gate/SKILL.md) |
| **`validate-contract-conformance`**| Valida estricta conformidad entre contratos WORM (OpenAPI, DDL y Eventos SSE) y el código de implementación, previniendo drift antes de pruebas/merges. | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/.agents/skills/validate-contract-conformance/SKILL.md) |
| **`analizar-estado-proyecto`** | Auditoría técnica continua: antipatrones, hardcoding, fugas de lógica, desincronización de esquemas y deuda técnica. | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/.agents/skills/analizar-estado-proyecto/SKILL.md) |
| **`auditar-frontend-ux-arquitectura`** | Auditoría profunda de UX/UI y arquitectura Frontend (Angular, Signals, Standalone, OnPush, SSE, Tailwind). | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/.agents/skills/auditar-frontend-ux-arquitectura/SKILL.md) |
| **`deploy-and-verify-db-schema`** | Compila el esquema DDL relacional en SQL Server (Docker) y ejecuta la suite transaccional verificando cero transacciones huérfanas. | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/.agents/skills/deploy-and-verify-db-schema/SKILL.md) |

---

## 4. Catálogo de Habilidades de Base de Datos (`GestioAsistenciaDB`)

Ubicación física: [`/GestioAsistenciaDB/.agents/skills/`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaDB/.agents/skills/)

| Skill | Ámbito / Propósito | Archivo Principal |
| :--- | :--- | :--- |
| **`procedimientos-externos-condiciones`** | Reglas estructurales y de contrato para procedimientos almacenados públicos u orquestadores (`usp_*`). | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaDB/.agents/skills/procedimientos-externos-condiciones/SKILL.md) |
| **`procedimientos-internos-condiciones`** | Reglas estructurales atómicas para procedimientos almacenados internos (`usp_*_interno`). | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaDB/.agents/skills/procedimientos-internos-condiciones/SKILL.md) |
| **`vista-consulta-con-validaciones`** | Estándar y especificación para vistas con control de rol y aislamiento de dominio (`uv_auth_*` para el ámbito). | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaDB/.agents/skills/vista-consulta-con-validaciones/SKILL.md) |
| **`consulta-a-bd`** | Estándar de lecturas a BD: vistas `uv_*` (JPA) o SP de consulta; escritura solo por SP; prohíbe lecturas directas a tablas físicas. | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaDB/.agents/skills/consulta-a-bd/SKILL.md) |
| **`consistencia-tablas`** | Salvaguarda estructural e integridad de esquema físico para tablas de dominio. | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaDB/.agents/skills/consistencia-tablas/SKILL.md) |
| **`modelo-jerarquico-rbac`** | Estándar canónico del modelo jerárquico de custodia, delimitación de dominios y matriz RBAC en SQL Server. | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaDB/.agents/skills/modelo-jerarquico-rbac/SKILL.md) |
| **`cobertura-pruebas-objetos-bd`** | Estándar de cobertura de pruebas unitarias T-SQL (Happy Path, Edge Cases, Errores y Roles) para todo objeto modificado. | [`SKILL.md`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaDB/.agents/skills/cobertura-pruebas-objetos-bd/SKILL.md) |

---

## 5. Catálogo de Agentes y Habilidades de Backend (`GestioAsistenciaBackend`)

### 5.1 Agentes del Ciclo TDD (fases PLAN a CLOSURE)
Ubicación física: [`/GestioAsistenciaBackend/.claude/agents/`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaBackend/.claude/agents/)

| Agente / Rol | Fase | Responsabilidad Primaria |
| :--- | :---: | :--- |
| **`01-planificador.md`** | 01 | Análisis de requerimiento, definición de alcance, verificación de DoR (`Definition of Ready`) y creación del plan en el work-item. |
| **`02-contratos.md`** | 02 | Formalización y congelamiento de contratos OpenAPI, SP o eventos SSE antes de codificar. |
| **`03-tester-red.md`** | 03 | Redacción de pruebas que fallan (TDD RED) a partir de los contratos definidos. Pruebas inviolables por el implementador. |
| **`04-implementador.md`** | 04 | Implementación del código de producción bajo Clean Architecture para poner las pruebas en verde (GREEN). |
| **`05-auditor.md`** | 05 | Auditoría independiente de calidad, reglas de arquitectura, cobertura JaCoCo y detección de regresiones. |
| **`06-cierre.md`** | 06 | Verificación de DoD (`Definition of Done`), actualización de línea base y registro formal de cierre del work-item. |

### 5.2 Skills Técnicos Especializados
Ubicación física: [`/GestioAsistenciaBackend/.claude/skills/`](file:///c:/Proyectos/GestionAsistencia/GestioAsistenciaBackend/.claude/skills/)

| Skill | Ámbito Técnico |
| :--- | :--- |
| **`uco-arquitectura`** | Capas Clean Architecture, puertos primarios/secundarios, interactors e inyección de dependencias. |
| **`uco-baseline`** | Gestión de la línea base, Golden Path, matriz de deuda técnica y reglas de cierre. |
| **`uco-contratos`** | Manejo de contratos HTTP OpenAPI, esquemas `ApiDataResponse<T>`, `ApiPageResponse<T>`, `ApiErrorResponse` y catálogos de error. |
| **`uco-persistencia`** | Persistencia Spring Data JPA (`*JpaRepository`; sin JDBC) y mapeo de tuplas de stored procedures. |
| **`uco-testing`** | Estrategia de pruebas RED, JaCoCo (Line ≥80%, Branch ≥70%), ArchUnit y pruebas de integración controladas. |
| **`uco-seguridad`** | Autenticación OAuth2/OIDC con Security Baseline (PKCE; Keycloak propio solo contingencia), validación de JWT, roles institucionales y `InstitutionalScopePort`. |
| **`uco-observabilidad`** | Trazas OpenTelemetry (OTLP), `CorrelationIdContext`, logs estructurados JSONL y métricas Prometheus. |
| **`uco-realtime`** | Transmisión de eventos de servidor (SSE) en `/api/v1/realtime/stream` y reactividad sin polling. |
| **`uco-catalogos`** | Consumo y fallback de catálogos dinámicos (`MessageCatalogPort` y `ParameterCatalogPort`). |
| **`uco-azure`** | Integración con Azure App Configuration, Azure Key Vault y Event Grid. |
| **`uco-files`** | Carga de adjuntos, integración con ClamAV daemon y almacenamiento compatible con MinIO/S3. |
| **`uco-quality-gate`** | Reglas de calidad para Pull Requests, SonarCloud y mitigación de vulnerabilidades CodeQL. |
| **`uco-backend-pagination-utc`** | Convenciones de paginación (`pagina`/`tamano`, `ApiPageResponse`) y manejo uniforme de fechas en UTC. |

---

## 6. Guía de Selección para Agentes y Desarrolladores

Cuando abordes una tarea en el proyecto, identifica el dominio y carga las herramientas correspondientes:

```mermaid
flowchart TD
    Inicio([Inicio de Tarea]) --> Tipo{¿Tipo de Tarea?}
    
    Tipo -->|Historia de Usuario E2E| HU[Skill: implementar-historia-usuario]
    Tipo -->|Persistencia / SQL Server| DB[Skills en GestioAsistenciaDB/.agents/skills/]
    Tipo -->|Backend Spring Boot| BE[Agentes 01-06 y Skills uco-* en Backend]
    Tipo -->|Calidad / Verificación| QG[Skill: run-quality-gate / validate-contract-conformance]
    Tipo -->|Infraestructura / Docker| INF[CLI infra.ps1 en AsistenciasUCO-Infra]
    
    HU --> Ejecucion[Ejecución guiada por contratos WORM]
    DB --> Ejecucion
    BE --> Ejecucion
    QG --> Ejecucion
    INF --> Ejecucion
```
