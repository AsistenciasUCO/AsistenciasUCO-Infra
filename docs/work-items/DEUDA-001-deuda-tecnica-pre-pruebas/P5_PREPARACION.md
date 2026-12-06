---
status: done
type: work-item
scope: infra
owner: fullstack-team
last-reviewed: 2026-12-05
---

# DEUDA-001 P5 — Preparación (Infra)

Trabajo de documentación y scripts hecho sin operar el laboratorio. Lo que requiere el laboratorio (TD-072/073, TD-122, HU176B y
la corrida de `test_all_hus.ps1`) queda para el cierre de la ola.

## 1. TD-070: cobertura de `test_all_hus.ps1` del grupo C de CULM-001

Escenarios del paquete C según DEC-039 y el catálogo de acceso (alertas por umbral, revisión de cancelación, bandejas por rol).

| Escenario | Estado en `scripts/tests/test_all_hus.ps1` |
| :--- | :--- |
| Alerta temprana del estudiante (umbrales 15 %/20 %) | Parcial: `HU013` solo calcula un texto en el cliente a partir de `/estudiante/materias`. **Cubierto ahora** con `GET /estudiante/alertas` en el caso nuevo `HU026C,HU013-Alertas` (200 y forma de la respuesta) |
| Bandeja de revisiones de cancelación del docente (`GET /docente/revisiones-cancelacion`) | Faltaba. **Cubierto ahora** (`HU026C,HU013-Alertas`) |
| Bandeja del coordinador (`GET /coordinador/revisiones-cancelacion`) | Faltaba. **Cubierto ahora** (mismo caso) |
| Bandeja del decano, solo lectura (`GET /decano/revisiones-cancelacion`) | Faltaba. **Cubierto ahora** (mismo caso) |
| Ámbito por rol: rutas cruzadas rechazadas con 403 | Faltaba. **Cubierto ahora** con `HU026C-Ambito` (estudiante en las dos bandejas, docente en `/estudiante/alertas`) |
| Decisión del docente (`PATCH /docente/revisiones-cancelacion/{id}`: mantener o proponer) | **Falta**: exige una matrícula que cruce el 20 % y datos propios. Hoy se prueba en BD (`test_culm001_c*.sql`) y en las pruebas del backend |
| Resolución del coordinador (`PATCH /coordinador/revisiones-cancelacion/{id}`: aprobar o rechazar) y paso a `CI` | **Falta**, mismo motivo |
| `PATCH` del decano responde `RCN_016` (403) | **Falta**: necesita una revisión existente |
| Motor de alertas tras registrar asistencia (`usp_evaluar_alertas_inasistencia_grupo`) | **Falta** en HTTP: se prueba en BD y en el backend; en E2E requiere sembrar inasistencias hasta el umbral |
| SSE `ALERTA_RIESGO_INASISTENCIA` / `ALERTA_PERDIDA_INASISTENCIA` | **Falta**: el script no abre `/realtime/stream`; lo cubren las pruebas del frontend (realtime) y `scripts/realtime-smoke.mjs` |

Los tres casos de decisión y el motor requieren un fixture de datos (un estudiante con matrícula al 20 %) que el script no crea y que
no se puede armar solo con las cuentas de prueba sin escribir con `sa` en la BD del laboratorio. Se dejan fuera de esta
preparación y TD-070 sigue abierta: cuando el responsable autorice un fixture `CULM1-E2E-*` para el 20 %, se añaden como
casos nuevos.

Cambio al script: dos casos de solo lectura antes de la sección 5 (`HU026C,HU013-Alertas` y `HU026C-Ambito`). Sintaxis validada
con el analizador de PowerShell (0 errores); no se ejecutó (el laboratorio no se opera en esta preparación). Su efecto en el
conteo de la línea base: de 82 a 84 casos.

## 2. Siembra del Catálogo (TD-CULM001-D-04)

`scripts/database/sembrar_parametros_asistencia_catalogo.py` ahora siembra también el grupo `ARCHIVO`:

- `ARCHIVO.DIAS_DEPURACION_BORRADOR = 7` (INT; en el Catálogo viaja como cadena JSON, igual que los demás).
- `ARCHIVO.ESTADO_HUERFANO = ORPHAN` (STRING).

Los valores salen de `GestioAsistenciaDB/schema/seed/89_deuda001_p1_soportes_depuracion.sql` (fuente única, igual que
`03_parametro.sql` para `ASISTENCIA`) y, si ese archivo no existe, de valores por defecto del script con la decisión del
responsable. El backend (P3) lee el plazo en la BD (`ARCHIVO/DIAS_DEPURACION_BORRADOR`), por lo que la siembra en el Catálogo
mantiene la paridad con la BD y no cambia el comportamiento hasta que el proveedor de parámetros sea el Catálogo. Validado con
`python -X utf8 -I -m py_compile` y con una llamada local a la función de lectura de la semilla; no se ejecutó contra ningún
Catálogo.

## 3. Contratos

- `docs/contracts/openapi/BACKEND_GOLDEN_PATH_CONTRACT.md` copiado de la rama de P3 con su `.sha256`
  (`e11315aadabe7de8d77e718f9befe04dc06c0f5db252c2ea3d5356f5b62a2c63`, formato `hash  archivo`). Cambios: nota de
  `horasDictadas` (TD-076) y `SES_017` en la tabla §G (TD-CULM001-A-03).
- `scripts/quality/verify-contracts.ps1 -Mode Verify` se corrió con una raíz temporal de enlaces a este worktree, a la rama de P3 y
  al worktree de P2 de BD: el Golden Path de Infra coincide con el del backend (paridad cero drift) y el OpenAPI, el baseline de BD
  y los de Realtime y Notificaciones siguen en OK.
- **Hallazgo:** el verificador compara el manifiesto base de BD (copia de Infra) contra los archivos de BD y no entiende las
  líneas `SUPERSEDES`. Tras mezclar BD PR 187 la copia de Infra quedaba obsoleta en dos líneas; se alinearon:
  `DB_BASELINE_CONTRACT.md` -> `384daa6a...` y `usp_generar_sesiones_grupo.sql` -> `24a8e448...` (precedente del addendum de
  CULM-001). Sin esa alineación `infra.ps1 verify` fallaba con `DB_OBJ_MISMATCH` en cuanto el checkout de BD pasara a `develop`.
- **Pendiente para P2:** el worktree de P2 cambia además `usp_registrar_asistencias_sesion.sql` (RBAC por código); al mezclar P2 hay que
  alinear esa línea del manifiesto de Infra y repetir `infra.ps1 verify`.
- Copia del backend del baseline de BD (`docs/contracts/external/db/`): llega con P3 (el verificador ya la daba en paridad con el
  baseline nuevo de Infra).

## 4. TECHNICAL_DEBT.md

Borrador de cierres de lo mezclado a develop el 2026-12-05 (BD PR 187 y Frontend PR 186) y de las decisiones del 2026-12-04:

| Cierre | TD |
| :--- | :--- |
| Con código (BD) | TD-085, TD-066, TD-067, TD-080, TD-046, TD-CULM001-A-01 |
| Con código (Frontend) | TD-114, TD-113, TD-119, TD-CULM001-A-02, TD-076 (rótulo; la nota de contrato llega con P3) |
| No reproducible | TD-111 (40/40 secuencial y bajo carga; sin cambios de prueba) |
| Por evidencia | TD-068, TD-071, TD-074, TD-082 |
| Por decisión | TD-078, TD-079 |

Siguen abiertas: TD-007, TD-115, TD-125, TD-105, TD-069, TD-034, TD-CULM001-A-03, TD-CULM001-D-04, TD-083, TD-070, TD-072/073, TD-122.
Salvedades honestas anotadas en cada entrada: TD-067 prueba dos sesiones del mismo coordinador (la semilla trae un solo
resolutor); TD-080 deja los dos SP de consulta con excepción de 4 columnas por ser `READ_QUERY_RESULTSET`; TD-113 usa un rótulo
genérico para el período.

## 5. Ejecución en el laboratorio (2026-12-05, tras mezclar la ola 2)

| Paso | Resultado |
| :--- | :--- |
| Checkouts del laboratorio | Avance rápido a develop: BD `2a56c05` (PR 188), Backend `2630c3f5` (PR 200), Frontend `945ca85` (PR 187) |
| `infra.ps1 verify` (rama de esta ola) | PASS: secretos limpios, 21 comprobaciones WORM y de paridad, rutas por rol sincronizadas |
| `stack build` y `stack up basico -Conservar` | Imágenes reconstruidas; `seguridad=baseline`; backend y frontend healthy |
| TD-122 | Respaldos previos en el volumen; `datos-prueba cargar -Yes`: 73 cuentas, 0 errores, 13 obsoletas desactivadas; verificador 26 líneas OK, 0 diferencias |
| TD-072 / TD-073 | `verify`: 0 FALTA, 141 SOBRA -> `pdp --prune` -> 0 FALTA, 0 SOBRA, `clean=true`; quedan 56 recursos sin concesiones (no hay opción para borrarlos); `verify-decisions` falla al pedir tokens |
| `test_all_hus.ps1 -RequiereSoportes` | 84 casos: 83 PASS, 0 FAIL, 1 SKIP (HU170/171/174, cierre masivo por regla); los dos casos nuevos de HU026C pasan |
| HU176B | Ventana 201, validar 200, registro 201 (correo `@uco.edu.co` obligatorio), cerrar 200; la cuenta nace deshabilitada hasta verificar el correo, que llega al buzón del modo de pruebas. Script: `scripts/tests/hu176b_e2e.ps1` (fase 2 pendiente) |

La siembra del Catálogo de Parámetros (`ARCHIVO.*`) no se ejecutó: el escenario básico no levanta el Catálogo y el backend del laboratorio lee el plazo en la BD. Se corre al levantar el escenario `parametros`.
