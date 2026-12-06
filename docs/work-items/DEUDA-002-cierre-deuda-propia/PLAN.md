---
status: done
type: work-item
scope: cross-repo
owner: fullstack-team
last-reviewed: 2026-12-05
---

# DEUDA-002 — Cierre de la deuda técnica propia restante

Sigue a [DEUDA-001](../DEUDA-001-deuda-tecnica-pre-pruebas/PLAN.md). Alcance: las cuatro deudas propias que quedaron abiertas al cerrar
DEUDA-001 (TD-070, TD-073, TD-130 y TD-131). Las de otros equipos (grupo F) y las de producción (grupo G) siguen fuera.

## 1. Decisiones del responsable (2026-12-05)

| Tema | Decisión |
| :--- | :--- |
| Alcance | Solo TD-070, TD-073, TD-130 y TD-131 |
| TD-070 | Autorizado un fixture SQL con `sa` en el laboratorio (prefijo `CULM1-E2E`, grupo propio, estudiante con inasistencias hasta el 20 %), limpiado al final |
| TD-073 | Si la API del PDP permite borrar recursos: opción `prune-resources` en `provision_asistencias.py`. Si no: se cierra de nuestro lado y se escala a Seguridad (grupo F). Se repara `verify-decisions` |
| TD-130 | Reintento por BD: marca "archivo borrado" en el soporte huérfano, SP que lista los huérfanos pendientes y la tarea programada los reintenta |
| TD-131 | El tipo HTTP y el texto de cada código se infieren de lo que hace cada SP y se documentan en `DECISIONES.md` para revisión en el PR |
| Mezcla | Claude mezcla a `develop` tras CI en verde y pruebas locales, en orden BD → Backend → Frontend → Infra |

## 2. Paquetes

| Paquete | Repositorio y rama | Contenido | Depende de |
| :--- | :--- | :--- | :--- |
| A — TD-131 | Backend `fix/deuda-002-td131-be` | Prueba de paridad códigos BD ↔ clasificador (congelada); clasificación de los códigos faltantes; alineación con el Catálogo de Mensajes (CORR_001, KPI_002, FES_003, FES_009, AQR_006) | — |
| B — TD-070 | Infra `docs/deuda-002` | Fixture `CULM1-E2E` al 20 % y casos de escritura en `test_all_hus.ps1` (decisión del docente, resolución del coordinador, `RCN_016` del decano, motor de alertas, SSE) | — |
| C — TD-130 | BD `fix/deuda-002-td130-bd` y Backend `fix/deuda-002-td130-be` | Migración 105 y SP de huérfanos pendientes de borrado (BD); la tarea de depuración reintenta y marca (Backend) | BD antes que Backend |
| D — TD-073 | Backend `fix/deuda-002-td073-pdp` (scripts de `infra/security-baseline`) | `prune-resources` si la API lo permite; `verify-decisions` reparado | — |

Números asignados por adelantado: migración BD **105**, semilla **91**.

## 3. Método

Igual que DEUDA-001: fase RED con pruebas congeladas en `TESTS_FROZEN.sha256`, implementación GREEN sin tocar las pruebas
congeladas (cambios solo con autorización del orquestador anotada en `DECISIONES.md`), gate local (BD en contenedor desechable,
`mvnw clean verify` y `-Pintegration`), revisión independiente antes del PR y CI en verde antes de mezclar.

## 4. Resultado (2026-12-05)

| Paquete | Resultado |
| :--- | :--- |
| A — TD-131 | Cerrada. BD PR 189 (migración 106, catálogo alineado; gate 1362/1362) y Backend PR 202 (inventario de 290 códigos y prueba de paridad; 6651 pruebas). Los 45 códigos sin clasificar son de éxito o informativos |
| B — TD-070 | Cerrada. Fixture `scripts/tests/fixtures/culm1_e2e_alertas_limpieza.sql` y ocho casos nuevos en `test_all_hus.ps1` (84 → 92). Dos corridas seguidas: 91 aprobadas, 0 fallidas, 1 omitida. Una corrida previa tuvo un 404 aislado en HU050: TD-132 |
| C — TD-130 | Cerrada. BD PR 190 (migración 105, semilla 91; gate 1369/1369) y Backend PR 203 (reintento en la tarea de depuración; 6180 pruebas, 378 IT) |
| D — TD-073 | Cerrada. Backend PR 201: `prune-resources` borró los 56 recursos por la API del PDP; `verify-decisions` 1267 decisiones, `clean=true`. No hizo falta escalar a Seguridad |

Orden de mezcla aplicado: BD 190 → BD 189 → Backend 201, 203, 202 → Infra. La 106 se rebasó sobre la 105 (marcadores y manifiesto CULM-001 D regenerados).
