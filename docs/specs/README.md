# Índice Maestro de Especificaciones Técnicas (Specs) — GestionAsistencia UCO
> **Metodología:** Spec-Driven Development (SDD) & Clean Architecture  
> **Constitución Suprema:** [`CONSTITUTION.md`](../governance/CONSTITUTION.md)

---

## Índice
* [1. Flujo de Trabajo Tripartito (SDD)](#1-flujo-de-trabajo-tripartito-sdd)
* [2. Catálogo de Especificaciones del Sistema](#2-catálogo-de-especificaciones-del-sistema)
* [3. Estructura Canónica de Cada Especificación](#3-estructura-canónica-de-cada-especificación)
* [4. Protocolo de Derivación e Implementación](#4-protocolo-de-derivación-e-implementación)
* [Documentos Relacionados](#documentos-relacionados)

---

## 1. Flujo de Trabajo Tripartito (SDD)

Cada funcionalidad se descompone en tres artefactos complementarios con fronteras de responsabilidad estrictas:

```text
┌────────────────────────────────┐
│           spec.md              │  ¿QUÉ debe hacer el sistema?
│  (Lenguaje Ubicuo, Reglas de   │  • Invariantes institucionales UCO.
│   Negocio y Criterios Gherkin) │  • Criterios de aceptación BDD (Dado / Cuando / Entonces).
└───────────────┬────────────────┘  • Contratos funcionales observables.
                │
                │ Derivación Técnica
                ▼
┌────────────────────────────────┐
│           plan.md              │  ¿CÓMO se construye técnicamente?
│  (Arquitectura por Capas y     │  • Puertos y Adaptadores (Clean Architecture).
│   Diseño Detallado de Código)  │  • Stored Procedures transaccionales en SQL Server.
└───────────────┬────────────────┘  • Componentes Standalone y Signals en Angular.
                │
                │ Desglose Accionable
                ▼
┌────────────────────────────────┐
│           tasks.md             │  ¿En qué ORDEN se ejecuta?
│  (Checklist Atómico de Fases   │  • Tareas secuenciales: DB ➔ Backend ➔ Frontend.
│   y Quality Gates de Pruebas)  │  • Verificación en 4 capas con 0 errores de build.
└────────────────────────────────┘
```

---

## 2. Catálogo de Especificaciones del Sistema

| ID / Directorio | Historia | Título | Rol Actor | Estado | Documentos |
| :--- | :--- | :--- | :--- | :---: | :--- |
| **`_template`** | N/A | Plantilla Oficial Canónica | Todos | `PLANTILLA` | [spec](_template/spec.md) · [plan](_template/plan.md) · [tasks](_template/tasks.md) |

---

## 3. Estructura Canónica de Cada Especificación

Toda especificación reside en una carpeta normalizada `[NUM_3_DIGITOS]-[nombre-kebab-case]` con sus 3 artefactos:

```text
docs/specs/
├── README.md                                          # Este índice maestro
├── _template/                                         # Plantilla desacoplada
│   ├── spec.md                                        # Requerimientos funcionales
│   ├── plan.md                                        # Diseño técnico por capas
│   └── tasks.md                                       # Checklist de tareas
└── (las especificaciones nuevas se crean aquí; los ejemplos anteriores 001 y 002 están en docs/archive/specs/)
```

---

## 4. Protocolo de Derivación e Implementación

1. **Crear `spec.md`:** Duplicar la plantilla `_template/` con el correlativo correspondiente. Redactar el negocio con Lenguaje Ubicuo y criterios Gherkin.
2. **Generar `plan.md`:** Derivar la arquitectura técnica:
   * **SQL Server:** SP con `SET XACT_ABORT ON;` y salida uniforme (`idCorrelacion`, `mensajeUsuarioResultado`, `mensajeTecnicoResultado`, `estadoResultado`).
   * **Backend:** Flujo canónico `Controller` ➔ `PrimaryPort` ➔ `UseCaseImpl` ➔ `SecondaryPort` ➔ `*JpaRepository`.
   * **Frontend:** Standalone Component con `ChangeDetectionStrategy.OnPush` y Signals nativas.
3. **Generar `tasks.md`:** Crear checklist de ejecución (Capa 1: DB, Capa 2: Backend, Capa 3: Frontend, Etapa 4: Pruebas, Etapa 5: Cierre).
4. **Ejecutar y Validar:** Marcar tareas `[x]` garantizando 0 errores en `mvnw test` y `npm run build`.

---
**Documentos Relacionados:**
* [Catálogo de Historias de Usuario](../user-stories/HU-CATALOG.md) - Requerimientos funcionales y estado de cada HU.
* [Guía Operativa y Reglas de Construcción (`AGENTS.md`)](file:///c:/Proyectos/GestionAsistencia/AGENTS.md) - Estándares de desarrollo y pruebas (raíz del workspace).
