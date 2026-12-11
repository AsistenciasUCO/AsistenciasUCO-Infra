---
status: active
type: normative
scope: transversal-all-layers
owner: architecture-and-devops-team
last-reviewed: 2026-12-10
---

# ✅ Definition of Done (DoD) — Criterios de Finalización Transversal

Este documento establece la lista taxativa de requisitos que deben certificarse objetivamente antes de que un work item, Historia de Usuario (HU) o entregable pueda declararse formalmente **DONE** (Completado) en el **Sistema de Gestión de Asistencia UCO**.

---

## 1. Matriz Transversal de Evidencias de Cierre

La mera compilación exitosa del código **no es suficiente** para cerrar una tarea. Se exige evidencia documental de los siguientes controles:

| Dimensión | Evidencia Requerida para Declarar DONE | Verificación Técnica |
| :--- | :--- | :--- |
| **1. Contratos y Alcance** | Cumplimiento del 100% de criterios de aceptación; paridad comprobada con contratos WORM (`verify-contracts.ps1`). | Inspección de diffs y hashes SHA-256. |
| **2. Ciclo TDD (RED $\to$ GREEN)** | Pruebas RED creadas primero y derivadas del contrato. Fallo RED confirmado. Solución GREEN implementada sin relajar pruebas. | Logs de ejecución de pruebas antes y después de implementar. |
| **3. Compilación y Build** | Compilación sin errores ni advertencias bloqueantes en todas las capas intervenidas. | `mvn verify` (Java) y `npm run verify` (Angular). |
| **4. Arquitectura Limpia** | Domain y Application independientes de frameworks y providers. Controladores REST desacoplados de persistencia. | Reglas automáticas de **ArchUnit**. |
| **5. Cobertura de Pruebas** | Backend: JaCoCo `LINE >= 80%` y `BRANCH >= 70%`. Frontend: Realtime `LINE >= 90%` y `BRANCH >= 80%`. | Reportes JaCoCo y cobertura de Vitest (LCOV). |
| **6. Persistencia y Transaccionalidad** | Cero transacciones huérfanas (`@@TRANCOUNT = 0`). Gate de BD (`test_summary.ps1`, `DB GATE PASS`) sobre una BD desplegada desde cero. Usuario `app_asistencias_user` en `rol_asistencias_runtime` (permisos por objeto) sin permisos DDL ni DML directo. Skills de BD leídas antes de modificar la BD. | `infra.ps1 db-test` y `schema/security/rol_asistencias_runtime.sql`. |
| **7. Seguridad y DevSecOps** | Validación de roles institucionales (5 perfiles en Security Baseline) y jurisdicción contextual (`InstitutionalScopePort`). Cero secretos nuevos en código o repositorios. | Escáner `AsistenciasUCO-Infra/scripts/security/check-secrets.ps1`. |
| **8. Observabilidad** | Propagación de `X-Correlation-Id`, trazas OTLP y logs estructurados JSONL sin datos sensibles expuestos. | Filtros OpenTelemetry y Actuator. |
| **9. Documentación y Trazabilidad** | Documentos actualizados en `docs/`; actualización de ledger de deuda técnica si aplica; registro formal de cierre (`CLOSURE.md`). **Al cambiar una regla, se actualiza la fuente única y las skills que la citan** (ver `SOURCE_OF_TRUTH.md`); no se copian reglas, versiones ni conteos en prosa. | Verificación de documentación y enlaces rotos; `infra.ps1 verify` (incluye el chequeo de términos retirados). |

---

## 2. Inviolabilidad de las Pruebas y Criterio Antifraude

> [!CAUTION]
> ### 🛑 REGLA SUPREMA: EL IMPLEMENTADOR NO ALTERA LOS TESTS
> Queda terminantemente prohibido modificar, relajar, comentar o desactivar pruebas unitarias o de integración para forzar un resultado verde.
> 
> Si un test falla:
> 1. El desarrollador o agente debe corregir el código productivo.
> 2. Si se demuestra fehacientemente que el test contradice el contrato formal, se declara `TEST_CONTRACT_CONFLICT` y se devuelve formalmente al rol de testing tras dictamen del auditor.

---

## 3. Cierre de Tareas Documentales vs. Tareas de Código

* **Tareas Documentales (`DOCUMENTATION_ONLY`):**
  - No requieren ejecución de pruebas de persistencia en vivo.
  - Exigen: verificación de coherencia técnica, validación de enlaces relativos, ausencia absoluta de secretos quemados (`check-secrets.ps1`) y confirmación de que no se modificó código fuera de las rutas autorizadas.
* **Regla de skills de BD:** antes de modificar la BD (tablas, SP, vistas, migraciones) se leen las skills de `GestioAsistenciaDB/.agents/skills/` y su `excepciones-skills-bd.md`; el work item deja constancia.
* **Tareas de Código e Infraestructura (`BEHAVIOR_CHANGE`, `REFACTOR`, `INFRASTRUCTURE`):**
  - Exigen la aprobación del 100% de las dimensiones de la tabla superior.
  - La presencia de cualquier prueba omitida o simulada (`NOT_RUN`) impide cerrar el ítem como DONE.
