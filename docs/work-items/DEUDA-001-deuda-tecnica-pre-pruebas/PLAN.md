---
status: done
type: work-item
scope: fullstack-database-backend-frontend-infra
owner: fullstack-team
last-reviewed: 2026-12-05
---

# DEUDA-001 — Deuda técnica propia antes del período de pruebas

Fase SDD: **01 PLAN**. Este documento es el brief maestro de la ola: lo leen el orquestador y cada subagente antes de tocar
código. Ningún paquete empieza su fase 04 (implementación) sin haber cerrado y congelado su fase 03 (pruebas en rojo).

## 1. Contexto

- El 2026-12-04 se cerró en `develop` todo lo pendiente del equipo antes del período de pruebas
  ([TECHNICAL_DEBT](../../baseline/TECHNICAL_DEBT.md), sección "Cierre pre-pruebas"). Quedaron 66 deudas abiertas: 13 de
  producción y 53 aplazadas a después de las pruebas.
- El mismo día el responsable decidió abordar ya la deuda propia: grupos **A** (estabilidad de pruebas y CI), **B** (limpieza
  del frontend), **C** (funcionalidad menor), **D** (operación del laboratorio) y **E** (contratos congelados), más **HU176B**.
- Fuera de esta ola: deudas de otros equipos (Seguridad, Catálogo de Parámetros, MessageUcoLab, Azure: TD-054, 056, 086, 088,
  089, 091, 092, 127, 128, 129, TD-CULM001-D-01) y requisitos de producción (TD-003, 011, 014, 018, 020, 023, 027, 063, 108,
  110, 124).

### 1.1 Línea base medida antes de la ola (2026-12-05)

| Capa | Comando | Resultado |
| :--- | :--- | :--- |
| Contratos | `infra.ps1 verify` | PASS: secretos limpios, 21 comprobaciones WORM y de paridad, `rutas-por-rol.md` sincronizado |
| BD | gate local en contenedor temporal (deploy desde cero, `migrar.ps1` Baseline/Estado, fixture LB-004D, `test_summary.ps1`) | 1320/1320, 0 fallos, 0 errores SQL, `@@TRANCOUNT=0`; 96 migraciones sin deriva |
| Backend | `mvnw clean verify` (sin `-Pintegration`) | 5547 pruebas, 0 fallos, 0 errores, 5 omitidas; JaCoCo LINE 96,0 % y BRANCH 87,4 % (gate 80/70 cumplido) |
| Frontend | `npm run verify` (Node 26.14) | 4101/4101; Statements 95,5 %, Branches 85,0 %, Lines 96,4 %; realtime LINE 96,2 % y BRANCH 87,7 %; checks de mensajes, HU, OpenAPI y build de producción en verde |
| E2E | `scripts/tests/test_all_hus.ps1 -RequiereSoportes` (laboratorio con ClamAV) | 81/82 PASS, 0 FAIL, 1 SKIP (HU170/171/174: el cierre masivo solo corre con `E2E_PERMITIR_CIERRE_MASIVO=1`) |
| Cobertura de HU | `HU-CATALOG.md` | 144 de 146 HU en alcance certificadas (98,6 %); faltan HU176B (entra en esta ola) y HU177 (Seguridad) |

Todo paquete compara su resultado final contra esta línea base: la cantidad de pruebas solo puede subir y los fallos deben
seguir en cero.

## 2. Decisiones del responsable

| Fecha | Tema | Decisión |
| :--- | :--- | :--- |
| 2026-12-04 | Alcance | Grupos A, B, C, D y E; F y G fuera |
| 2026-12-04 | TD-078 | `details[]` conserva las claves en inglés `{field, code, message}`. Se cierra por decisión, sin cambiar el Golden Path |
| 2026-12-04 | TD-079 | Cada toma cuenta por sus horas; no hay equivalencia "2 tomas = 1 toma". Se retira el bloque diferido y se cierra |
| 2026-12-04 | TD-076 | Solo se aclara: "horas dictadas por grupo" en el contrato y en la pantalla. El cálculo no cambia |
| 2026-12-04 | TD-CULM001-D-04 | Los soportes en `DRAFT` se depuran a los **7 días**; el plazo es un parámetro del Catálogo |
| 2026-12-05 | Pruebas primero | En cada paquete las pruebas se escriben y congelan antes de implementar (sección 4) |
| 2026-12-05 | Aislamiento | Cada paquete trabaja en su propio worktree (sección 5) |
| 2026-12-05 | Mezcla | Claude deja los PR en verde; el responsable los mezcla al terminar cada ola, en orden BD → Backend → Frontend → Infra |
| 2026-12-05 | HU176B | Entra en la ola: se verifica nuestra parte de punta a punta y se certifica condicionada a Seguridad (ver 6.7) |
| 2026-12-05 | Node | El equipo pasa a Node 26.14 LTS; la CI del frontend usa 22.23.4. Para reproducir la CI se usa `C:\jtmp\node22\node-v22.23.4-win-x64` |

| 2026-12-05 | TD-083 | **Toast emergente**, no campana: en cualquier pantalla, un aviso breve con enlace cuando llega por SSE un evento relevante para el usuario (reclamo resuelto, sesión cancelada, alerta 15 %/20 %, retiro de matrícula). Sin historial ni tabla nueva. La campana nunca fue requisito de HU (HU026C y HU042 ya están certificadas) |

### 2.1 Verificación previa contra `develop` (2026-12-05)

Antes de asignar trabajo se revisó cada deuda en el código vigente para no rehacer lo resuelto.

| TD | Estado en `develop` | Evidencia | Acción |
| :--- | :--- | :--- | :--- |
| TD-079 | Resuelta | `test_culm001_b2_horas.sql:336`: "La equivalencia 2 tomas = 1 toma ... ya no aplica" | Cerrar en el registro (P5) |
| TD-068 | Resuelta | La CI de BD despliega desde cero y exige `migrar.ps1` Detectar/Baseline/Estado sin pendientes ni deriva; además existe `test/test_culm001_b2nm_deploy_limpio.ps1` | Cerrar por evidencia (P5) |
| TD-071 | Resuelta | `freeze-manifest.ps1 -Mode GeneratePostFreeze` escribe `DB_UTC_D06_POST_FREEZE_MANIFEST.sha256` y `-Mode Verify` lo valida | Cerrar por evidencia (P5) |
| TD-074 | Resuelta | `infra.ps1 verify` (2026-12-05): `usp_generar_sesiones_grupo` y `usp_registrar_asistencias_sesion` OK en el manifiesto de congelamiento | Cerrar por evidencia (P5) |
| TD-085 | Vigente | `usp_generar_sesiones_grupo.sql:308` y `usp_precargar_sesiones_grupo_interno.sql:182` generan el código con `NEWID()` de 6 hex, sin reintento | P1 (ambos SP) |
| TD-066 | Vigente | `test_culm001_c_migraciones.sql:55-57` solo usa `LIKE`; `Get-NormalizedHashNoUsado` de `test_culm001_c.ps1` no se usa | P1 |
| TD-067 | Vigente | `test_culm001_c.ps1` (52 líneas) solo prueba la migración 19; no hay sesiones concurrentes para C-DB-46/C-DB-50 | P1 |
| TD-080 | Vigente, se reduce | `test_contract_closure.sql:301,332,369` excluye los tres SP. `usp_validar_carga_masiva_usuarios` no tiene llamadores en el backend (carga masiva retirada, DEC-074): se elimina con su migración en vez de reescribirse. Los dos de parámetros sí se usan y se reescriben | P1 |
| TD-046 | Vigente | `DB_BASELINE_CONTRACT.md` no menciona `uv_estudiante_identidad` ni `uv_usuario` | P1 |
| TD-CULM001-A-01 | Vigente | `usp_retirar_estudiante_grupo.sql:42` resuelve el estado con `codigo = 'I'` | P1 |
| TD-111 | Por confirmar | El gate del 2026-12-05 pasó; los fallos se vieron con el laboratorio cargado. El tester debe reproducirlos (repetición bajo carga) antes de cambiar nada | P1 |
| TD-115 | Vigente | 85 llamadas pasan `@codigoPerfilRequerido = 'DOCENTE'` u otro nombre; `uv_periodo_academico.sql:20-22` con estados literales | P2 |
| TD-007 | Vigente | `DbFailureClassifier` conserva 14 reglas heurísticas `contains(message, ...)` | P2 → P3 |
| TD-125 | Vigente | La prueba usa `Thread.sleep(10)` y `times(n)` sobre el refresco asíncrono | P3 |
| TD-105 | Vigente | 55 llamadas `assume*` en `src/test` | P3 |
| TD-069 | Vigente | No existe `CierreMasivoRcn012IT` | P3 |
| TD-034 | Vigente | `SesionErrorCode.java:13`, `application.yml:405` (ERR037) y el catálogo de prueba | P3 |
| TD-CULM001-A-03 | Vigente | `SES_017` no aparece en `BACKEND_GOLDEN_PATH_CONTRACT.md` | P3 |
| TD-CULM001-D-04 | Vigente | No hay depuración de soportes `DRAFT` en el backend | P1 → P3 |
| TD-083 | Vigente (alcance: toast) | Las pantallas se recargan por SSE (`recargar-por-eventos.ts`), pero no hay aviso global | P4b |
| TD-114 | Vigente | `getDeanCourses` y `getEstudiantesDirectorio` sin llamadores fuera de su servicio; dos `getStudentsByGroup` | P4a |
| TD-113 | Vigente | Literales en `overview-student/teacher` ("Semestre 2026-II") y en la planilla y la lista del docente | P4a |
| TD-119 | Vigente | `|| 'CC'` en `dean-management.service.ts:81`, `admin-facultades` (375, 393), `dean-coordinadores:175` y `datos-persona-seleccionada.ts:35` | P4a |
| TD-CULM001-A-02 | Vigente | `MENSAJE_MATRICULA_DUPLICADA_DOCENTE` en `attendance-control.component.ts:77,1314` | P4a |
| TD-076 | Vigente | Solo un comentario en el modelo ("por estudiante"); falta el rótulo | P4a |
| TD-070 | Vigente | `test_all_hus.ps1` no prueba la revisión de cancelación ni las alertas del estudiante | P5 |
| TD-072, TD-073 | Vigente, creció | `provision_asistencias.py verify` (2026-12-05): FALTA 0, **SOBRA 141** (antes 128), **HUÉRFANO 56** (antes 48) | P5 |
| TD-122 | Vigente | La E2E del 2026-12-05 creó más datos `CULM1-E2E-*` | P5, al final |
| TD-078 | — | Decisión del 2026-12-04 | Cerrar (P5) |
| TD-082 | Resuelta | Desde CIERRE-W3M `usp_consultar_matriz_asistencia_grupo_docente_paginado` entrega por celda `codigoEstado = PARCIAL` (de `esParcial` en `uv_asistencia_sesion_horas`), `MatrizAsistenciaGrupoDTO` lo documenta y `teacher-grupo-sabana.component.ts:212` lo pinta | Cerrar por evidencia (P5) |

### 2.2 Contratos nuevos de esta ola (fase 02)

**TD-CULM001-D-04: depuración de soportes en borrador (BD en P1, backend en P3)**

- Parámetros (seed 89, tabla de parámetros de la BD; en P5 también en el Catálogo):
  `ARCHIVO/ESTADO_HUERFANO = ORPHAN` (STRING) y `ARCHIVO/DIAS_DEPURACION_BORRADOR = 7` (INT, rango 1–365 si la tabla de rangos
  aplica). Sin literales `'DRAFT'` ni `'ORPHAN'` en los SP (se leen `ARCHIVO/ESTADO_BORRADOR` y `ARCHIVO/ESTADO_HUERFANO`).
- `dbo.usp_consultar_soportes_borrador_vencidos(@idCorrelacion UNIQUEIDENTIFIER, @fechaReferenciaUtc DATETIME2(7) = NULL,
  @maximoRegistros INT = 100)`: `READ_QUERY_RESULTSET` de sistema (lo llama la tarea programada, sin RBAC de usuario).
  Columnas: `idArchivoSoporte`, `usuarioPropietario`, `fechaRegistroUtc`. Vencido = estado borrador, sin
  `solicitudRevisionAsistencia` y `fechaRegistroUtc <= referencia − DIAS días` (`referencia` = `@fechaReferenciaUtc` o
  `SYSUTCDATETIME()`). Orden `fechaRegistroUtc, id`. `@maximoRegistros` fuera de 1..1000: `THROW 51000` con `DBCODE=GEN_002`.
- `dbo.usp_marcar_soporte_huerfano(@idArchivoSoporte UNIQUEIDENTIFIER, @idCorrelacion UNIQUEIDENTIFIER,
  @fechaReferenciaUtc DATETIME2(7) = NULL)`: comando con la tupla canónica de 4 columnas. Con `UPDLOCK, HOLDLOCK` revalida que
  siga vencido y lo pasa a huérfano (`estado`, `fechaCambioEstadoUtc`). Ya huérfano: éxito sin cambios (idempotente).
  Inexistente: `estadoResultado = 0` con el código de "soporte inexistente" que ya exista en `ARC_*` (o `ARC_006` nuevo).
  Adjuntado o aún no vencido: `estadoResultado = 0` con `ARC_007` nuevo ("soporte no elegible para depuración"), sin cambios.
- Backend (P3): tarea programada del servidor que pide los vencidos, borra `soportes/<id>` en MinIO y luego marca la fila.
  Si el borrado falla, no marca (se reintenta en la siguiente corrida); si el objeto ya no existe, marca igual.

**TD-113: rótulo del período en los tableros (P4a)**

El resumen de los tableros del estudiante y del docente no trae el nombre del período. Para no abrir BD y backend en esta ola,
"Semestre 2026-II" se reemplaza por un texto del catálogo (`MENSAJES_UI`) "Periodo académico vigente". Mostrar el nombre real
exige agregar `nombrePeriodo` a esos resúmenes: queda como mejora si el responsable la pide.

## 3. Inventario: deuda → paquete → prueba que la demuestra

"RED" es la prueba que debe fallar contra `develop` antes de implementar (o la evidencia que se exige cuando la deuda es la
prueba misma). "Cierre" indica si se resuelve con código, con evidencia o por decisión.

### 3.1 Grupo A — estabilidad de pruebas y CI

| TD | Paquete | RED / criterio de aceptación | Cierre |
| :--- | :--- | :--- | :--- |
| TD-085 | P1 | Prueba T-SQL que fija la propiedad del contrato: el código de sesión es único **por construcción** dentro del grupo (derivado de `numero` o con reintento acotado ante colisión). Falla hoy porque la v1 usa `NEWID()` sin reintento. Además: generar 730 sesiones en 20 grupos sin `2601` ni `3915` | Código (supersesión autorizada de la v1 en manifiesto post-freeze; `test_golden_path_immutability.sql` y contrato B1 §2.7.6 actualizados) |
| TD-111 | P1 | `CULM001_D3_13` y `LB004D_W2_ATTACH_STATE_UTC` con instante fijo del fixture; la prueba se repite 20 veces seguidas sin fallo. Prohibido relajar la aserción o agregar tolerancia sin justificarla en el contrato de la prueba | Código de prueba |
| TD-066 | P1 | La prueba de la migración 19 compara el hash SHA-256 del SP restaurado contra el texto de origen | Código de prueba |
| TD-067 | P1 | Arnés `test/test_cdb50_cdb46_concurrencia.ps1` con al menos dos sesiones SQL concurrentes (patrón de `test_lb004d_concurrency.ps1`), integrado a `test_summary.ps1` | Código de prueba |
| TD-068 | P1 | Prueba automatizada de despliegue desde cero que reproduce el orden del gate y verifica `migrar.ps1 Estado` sin pendientes ni deriva | Código de prueba |
| TD-079 | P1 | Retirar el bloque diferido de `test_culm001_b2_horas` y dejar escrita la regla "cada toma cuenta por sus horas" | Decisión (2026-12-04) |
| TD-125 | P3 | `CatalogoParametrosHttpParameterCatalogAdapterTest.fallo_sincrono_al_lanzar_el_refresco` con ejecutor síncrono o sincronización explícita; 50 repeticiones seguidas sin fallo. La aserción de invocaciones no cambia | Código de prueba |
| TD-105 | P3 | Cero `assume*` que omitan en silencio en `src/test` (hoy 55 llamadas en 18 clases): cada una pasa a fixture propio o a fallo explícito. Una prueba de arquitectura nueva impide reintroducirlas | Código de prueba |
| TD-069 | P3 | Crear `CierreMasivoRcn012IT` (bloqueo `RCN_012` del cierre masivo, HU174) contra BD canónica; si falla, se corrige el código de producción | Código |
| TD-070 | P5 | `test_all_hus.ps1` cubre los escenarios del paquete C de CULM-001 (alertas, revisión de cancelación); lo que falte se agrega como casos nuevos | Código de prueba |

### 3.2 Grupo B — limpieza del frontend

| TD | Paquete | RED / criterio de aceptación | Cierre |
| :--- | :--- | :--- | :--- |
| TD-114 | P4a | Spec que falla si existen `CourseService.getDeanCourses` o `CoordinatorManagementService.getEstudiantesDirectorio`, y que exige un único `getStudentsByGroup` | Código |
| TD-113 | P4a | `check:mensajes-ui` (o un spec nuevo) falla con los literales "Ningún estudiante del grupo coincide con la búsqueda." y "Semestre 2026-II"; el rótulo del período sale del servidor | Código |
| TD-119 | P4a | Specs que fallan con `|| 'CC'` y con la preselección del primer tipo de identificación; los totales de `dean-programas`, `admin-decanos` y `admin-facultades` usan lo que entrega el servidor cuando ya existe. La ventana de toma y el marcado masivo se quedan en el cliente (el backend revalida): se documenta como decisión | Código + decisión parcial |
| TD-034 | P3 | `SesionErrorCode` sin `ERR_DESCRIPCION_SESION_LONGITUD_INVALIDA`; búsqueda en backend, frontend y catálogo sin referencias | Código |
| TD-CULM001-A-02 | P4a | Spec: el 409 `ERR_MATRICULA_DUPLICADA` muestra el `message` del backend; sin `MENSAJE_MATRICULA_DUPLICADA_DOCENTE` local | Código |

### 3.3 Grupo C — funcionalidad menor

| TD | Paquete | RED / criterio de aceptación | Cierre |
| :--- | :--- | :--- | :--- |
| TD-076 | P4a (+ nota de contrato en P3) | Spec del rótulo "Horas dictadas por grupo" en el consolidado; la descripción del campo en el contrato del backend lo aclara | Decisión + rótulo |
| TD-082 | — | Resuelta en `develop` (ver 2.1) | Evidencia |
| TD-CULM001-D-04 | P1 → P3 (+ P5) | BD: SP que lista soportes `DRAFT` vencidos y los marca expirados (prueba con soportes de 6, 7 y 8 días). Backend: tarea programada que borra el objeto en MinIO y marca la fila; si MinIO falla, la fila no se marca. Parámetro `ARCHIVO.DIAS_DEPURACION_BORRADOR = 7` (siembra en P5) | Código vertical |
| TD-083 | P4b (P3 solo si falta un evento) | Frontend: spec de un servicio global que, ante `RECLAMO_ASISTENCIA_RESUELTO`, `SESION_CANCELADA`, `ALERTA_RIESGO_INASISTENCIA`, `ALERTA_PERDIDA_INASISTENCIA` y `ESTUDIANTE_RETIRADO` del usuario, muestra un toast con texto del catálogo y enlace a la pantalla del evento; sin duplicar el aviso si la pantalla ya está abierta; sin `setInterval`. Backend: solo si la verificación encuentra un evento que no llega al dueño | Código (toast, decisión del 2026-12-05) |

### 3.4 Grupo D — operación del laboratorio (P5)

| TD | RED / criterio | Cierre |
| :--- | :--- | :--- |
| TD-072, TD-073 | `provision_asistencias.py pdp --prune` en el laboratorio; luego `verify` con `clean=true` y `verify-decisions` sin diferencias. Medir antes y después | Operación (autorizada por el responsable al elegir el grupo D) |
| TD-122 | `infra.ps1 datos-prueba cargar -Yes` con todo mezclado y `verificar_datos_prueba.py` 28/28 | Operación, al final de la ola |

### 3.5 Grupo E — contratos congelados

| TD | Paquete | RED / criterio de aceptación | Cierre |
| :--- | :--- | :--- | :--- |
| TD-074 | P1 | Verificación previa: `infra.ps1 verify` ya da OK para ambos SP (2026-12-05). Si `verify-contracts.ps1` del repo de BD también da OK, se cierra por evidencia | Evidencia o regeneración formal |
| TD-071 | P1 | `freeze-manifest.ps1` tiene un modo que regenera `DB_UTC_D06_POST_FREEZE_MANIFEST.sha256`; prueba de `-Mode Verify` sobre ese manifiesto | Código o evidencia |
| TD-080 | P1 | `sp_describe_first_result_set` funciona en `usp_consultar_cambios_parametro_paginado`, `usp_consultar_parametros_paginado` y `usp_validar_carga_masiva_usuarios`; salen de las excepciones de `PUBLIC_CANONICAL_RESULTSET` (la prueba falla hoy al quitar la excepción) | Código |
| TD-046 | P1 | `DB_BASELINE_CONTRACT.md` documenta `uv_estudiante_identidad` y `uv_usuario`; nuevo `.sha256`; copias idénticas en backend e Infra (`infra.ps1 verify` en verde) | Contrato |
| TD-CULM001-A-01 | P1 | Prueba: con `MATRICULA/ESTADO_RETIRADA` distinto de `'I'`, el retiro usa el valor del parámetro (falla hoy por el literal) | Código |
| TD-CULM001-A-03 | P3 | `SES_017` en la tabla §G de `BACKEND_GOLDEN_PATH_CONTRACT.md`; nuevo hash y paridad con Infra | Contrato |
| TD-007 | P2 → P3 | BD: prueba que recorre los SP y exige `DBCODE=<código>` en todo rechazo de negocio. Backend: prueba que recorre todos los códigos que emite la BD y exige una clasificación distinta de `ERR_DB_UNCLASSIFIED`; después se retira el respaldo heurístico por texto de `DbFailureClassifier` | Código |
| TD-115 | P2 | Prueba T-SQL que busca en `sys.sql_modules` llamadas a `usp_validar_permiso_rbac_usuario_interno` con nombres de perfil (`'DOCENTE'`, etc.) y exige cero; `uv_periodo_academico` sin estados literales | Código |
| TD-078 | P5 | — | Decisión (2026-12-04) |

### 3.6 HU176B (P5, con apoyo de P4b si aparece un defecto de interfaz)

E2E de punta a punta: el docente abre la ventana, el estudiante valida y se registra (201), se le asigna el rol a mano en el
PDP (procedimiento H-03), entra y ve el grupo. Si todo pasa, la HU queda `[CERTIFICADA]` con la nota "asignación automática del
rol a cargo de Seguridad". Lo que falle del lado de Asistencias se corrige en P4b.

## 4. Método: pruebas primero y congeladas

Regla de `AGENTS.md` §4: las pruebas no se acomodan para que pasen. Para hacerla verificable, cada paquete sigue estos pasos:

1. **Fase 03 (RED), subagente "tester":** escribe solo las pruebas de la sección 3 en su worktree y las corre contra el
   código actual. Entrega: un commit `test(<scope>): ...` y `RED.md` en la carpeta del paquete con cada prueba, el comando y
   la salida que demuestra el fallo (o, para las deudas que son la prueba misma, la evidencia de inestabilidad).
2. **Revisión de las pruebas (orquestador):** comprueba que cada prueba mide el criterio de la sección 3 y no una versión
   más débil. Si aprueba, genera `TESTS_FROZEN.sha256` con el hash de cada archivo de prueba y lo commitea
   (`test(<scope>): congelar pruebas de <paquete>`).
3. **Fase 04 (GREEN), subagente "implementador":** cambia código de producción, migraciones y documentación. **No puede
   modificar ningún archivo listado en `TESTS_FROZEN.sha256`.** Si cree que una prueba está mal, se detiene y lo reporta;
   solo el orquestador puede corregirla, con una nota en `DECISIONES.md` del paquete que diga qué estaba mal y por qué.
4. **Fase 05 (AUDIT), orquestador:** verifica los hashes (`Get-FileHash` contra `TESTS_FROZEN.sha256`), revisa el diff y
   corre las compuertas completas una sola vez.
5. **Fase 06 (CLOSURE):** PR por repositorio, CI en verde, `VALIDATION.md` con resultados y actualización de
   `TECHNICAL_DEBT.md` (en P5).

Las pruebas de integración y E2E que necesiten datos crean su propio fixture; no se agregan `assume*` nuevos (TD-105).

## 5. Worktrees y aislamiento

| Paquete | Repositorios | Worktree | Rama |
| :--- | :--- | :--- | :--- |
| P1 | BD | `C:\Proyectos\GestionAsistencia-wt-deuda-p1-db` | `fix/deuda-001-p1-bd-estabilidad` |
| P2 | BD | `C:\Proyectos\GestionAsistencia-wt-deuda-p2-db` | `fix/deuda-001-p2-bd-codigos-rbac` |
| P3 | Backend | `C:\Proyectos\GestionAsistencia-wt-deuda-p3-be` | `fix/deuda-001-p3-backend` |
| P4a | Frontend | `C:\Proyectos\GestionAsistencia-wt-deuda-p4a-fe` | `fix/deuda-001-p4a-frontend-limpieza` |
| P4b | Frontend | `C:\Proyectos\GestionAsistencia-wt-deuda-p4b-fe` | `fix/deuda-001-p4b-frontend-campana` |
| P5 y plan | Infra | `C:\Proyectos\GestionAsistencia-wt-deuda-infra` | `docs/deuda-001-plan` |

- Base de cada worktree: `develop` del remoto vigente (BD y Backend: `repo-antiguo`; Frontend e Infra: `origin`).
- Los checkouts principales (`C:\Proyectos\GestionAsistencia\<repo>`) los usa el laboratorio: **ningún subagente trabaja en
  ellos**, ni cambia su rama, ni hace commit en ellos.
- Frontend: `node_modules` por junction al del checkout principal; antes de borrar el worktree, quitar la junction con
  `rmdir` (nunca borrado recursivo a través de ella).
- Contenedores desechables con sufijo del paquete (`sql_gate_p1`, `sql_it_p3`, ...) y `--tmpfs`. **Prohibido** montar volúmenes
  del laboratorio (`asis-datos-mssql`, `asistencias-minio-data`) o tocar `sql_server_asistencias`.
- Gate de BD de uno en uno: candado `C:\jtmp\gate-bd.lock`; antes del gate se pausa el laboratorio y al final se reanuda.
- Números reservados por adelantado: P1 migraciones **97–99** y seed **89**; P2 migraciones **100–104** y seed **90**. Un
  paquete que necesite más lo pide al orquestador.
- Archivos de registro que chocan entre paquetes (`test_suite.sql`, `test_summary.ps1`, manifiestos, `migrar-marcadores.json`,
  matrices HU, simulador del frontend): cada paquete trae `develop` y repite las compuertas antes del PR.

## 6. Paquetes

### 6.1 P1 — BD: estabilidad de la suite, contratos y base de C
TD-085, TD-111 (si el tester la reproduce), TD-066, TD-067, TD-080, TD-046, TD-CULM001-A-01; SP de TD-CULM001-D-04 (contrato 2.2).
TD-068, TD-071, TD-074 y TD-079 ya están resueltas en `develop` (sección 2.1) y solo se cierran en el
registro en P5. Todo SP o vista que cambie va con `CREATE OR ALTER` en su migración (el laboratorio y producción se
actualizan por migraciones). Sin BOM dentro de los scripts de migración. `migrar-marcadores.json` se edita a mano,
conservando una línea por marcador. Si cambia un archivo con hash: `freeze-manifest.ps1 -Mode UpdateCulm001D -Paths ...`.

### 6.2 P2 — BD: códigos estables y RBAC por código (después de mezclar P1)
TD-007 (lado BD) y TD-115. Migración con `CREATE OR ALTER` de cada objeto tocado (unos 91 archivos llaman a
`usp_validar_permiso_rbac_usuario_interno`). Sonar: sin bloques copiados entre SP (duplicación < 3 %).

### 6.3 P3 — Backend (después de mezclar P1; TD-007 al final, tras P2)
TD-125, TD-105, TD-069, TD-034, TD-CULM001-A-03, nota de TD-076 en el contrato, D-04 (tarea programada y puerto de
almacenamiento), TD-083 (solo si falta un evento SSE) y TD-007 (clasificador por código).

### 6.4 P4a — Frontend: limpieza (en paralelo con P1)
TD-114, TD-113, TD-119, TD-CULM001-A-02 y rótulo de TD-076.

### 6.5 P4b — Frontend: toast de eventos (después de mezclar P3)
TD-083 (toast global por SSE); defectos de interfaz de HU176B si aparecen.

### 6.6 P5 — Infra y laboratorio (al final)
TD-070, TD-072/073, TD-122, cierre por evidencia de TD-068, TD-071, TD-074, TD-079 y TD-082, siembra de `ARCHIVO.DIAS_DEPURACION_BORRADOR` en
`scripts/database/sembrar_parametros_asistencia_catalogo.py`, cierre de TD-078 y TD-079, HU176B, `TECHNICAL_DEBT.md`,
`INDEX.md`, `HU-CATALOG.md` y copias de contratos con su `.sha256`.

### 6.7 Orden, paralelismo y mezcla

| Ola | Paquetes (máximo dos a la vez) | Mezcla por el responsable |
| :--- | :--- | :--- |
| 1 | P1 ∥ P4a | BD (P1) → Frontend (P4a) |
| 2 | P2 ∥ P3 (P3 deja TD-007 para el final y trae `develop` tras mezclar P2) | BD (P2) → Backend (P3) |
| 3 | P4b | Frontend (P4b) |
| 4 | P5 | Infra |

## 7. Subagentes

| Rol | Modelo | Qué hace |
| :--- | :--- | :--- |
| Orquestador | sesión principal | Plan, worktrees, revisión y congelamiento de pruebas, auditoría, PR, actualización de este plan |
| Tester (fase 03) | Sonnet, esfuerzo medio | Solo pruebas y `RED.md` |
| Implementador (fase 04) | Sonnet, esfuerzo medio | Código de producción; no toca pruebas congeladas |
| Revisor independiente | Fable | Revisión del diff de cada paquete antes del PR, sin el razonamiento del implementador |
| Documentación mecánica | Haiku, esfuerzo bajo | Matrices HU, `TECHNICAL_DEBT.md`, índices |

Cada brief incluye: la sección del paquete de este plan, los criterios de la sección 3, las rutas exactas, los números
reservados, la lista de trampas de la sección 8 y la orden de entregar una respuesta corta con hallazgos y comandos corridos.

## 8. Trampas de CI que todo brief repite

- Backend: `mvnw clean verify -Pintegration` en local contra una BD desechable con el esquema de la rama de BD (de noche en
  Bogotá, `TIEMPO/ZONA_HORARIA_*` en Asia/Bangkok). `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=C:\jtmp` (y
  `-Djdk.net.hosts.file=C:\jtmp\hosts` si existe).
- `SqlStoredProcedureContractIT` fija los parámetros de cada SP; `*JpaParityIT` compara contra la referencia JDBC de prueba;
  `@MockitoBean(extraInterfaces = …)` para puertos nuevos; `JpaRepositoryBeanUniquenessTest` cuenta repositorios.
- Matrices HU: backend `python -X utf8 -I scripts/testing/matriz_hu_pruebas.py --write`; frontend `npm run sync:matriz-hu`.
- SonarCloud: duplicación < 3 % en código nuevo, también en SQL (usar `usp_validar_*_interno`).
- ArchUnit: el dominio no depende de puertos de salida; los casos de uso no dependen de `primaryports.dto`.
- Rutas nuevas: `access-catalog.json`, `HTTP_AS_IS_MATRIX.md`, `rutas-por-rol.md` y PDP del laboratorio
  (`provision_asistencias.py verify` y luego `pdp`). Sin cambiar firmas del Golden Path.
- Frontend: toda petición de carga atendida por el simulador; `lint:tokens` sin colores literales; `ng build` y E2E de
  Playwright (Chrome del sistema) antes del PR; nada de `setInterval`.
- BD: gate desde PowerShell con `C:\Windows\System32` primero en el PATH; CodeQL del backend puede fallar por 429 de Maven
  Central: `gh run rerun --failed`.

## 9. Lo que esta ola no cierra (para revisar antes de declarar el proyecto al 100 %)

1. **Período de pruebas con usuarios**: la certificación final depende de sus resultados.
2. **HU177** (recuperar contraseña) y la **asignación automática del rol** (HU176B, H-03): dependen de Seguridad.
3. **Deudas de otros equipos** (grupo F) y **requisitos de producción** (grupo G): siguen abiertas y documentadas en
   `REQUISITOS_PRODUCCION.md`.
4. **Alertas abiertas de SonarCloud, Dependabot y code scanning**: medir al cierre de la ola.
5. **Documentación navegable** (`docs/sitio`) y `HU-CATALOG.md`: actualizar con lo de esta ola.
6. **Entregable de la demostración**: imágenes Docker construidas desde `develop` final y guion de demostración.

## 10. Avance (2026-12-05)

| Ola / paquete | Estado |
| :--- | :--- |
| Ola 1: P1 (BD) y P4a (Frontend) | **Mezclada** el 2026-12-05: BD PR 187 (TD-085, 066, 067, 080, 046, A-01; SP de D-04; TD-111 no reproducible) y Frontend PR 186 (TD-114, 113, 119, A-02, rótulo de TD-076) |
| Ola 2: P2 (BD), P3 + P3b (Backend) y P4b (Frontend) | **Mezclada** el 2026-12-05 por Claude con autorización del responsable, en orden BD -> Backend -> Frontend: BD PR 188 (TD-007 lado BD, TD-115), Backend PR 200 (TD-007 clasificador por código y errores nativos, TD-125, 105, 069, 034, A-03, nota de TD-076, D-04, TD-083 lado backend) y Frontend PR 187 (toast de TD-083). Revisión independiente (Fable) del backend: 1 hallazgo medio (orden marcar -> borrar en la depuración) y 3 bajos, corregidos antes del PR |
| P5 (Infra y laboratorio) | Hecho el 2026-12-05: contratos alineados (Golden Path `61e7b197…`, manifiesto de BD), `infra.ps1 verify` en verde, laboratorio recargado desde develop (TD-122), `pdp --prune` (TD-072), suite E2E 83/84 PASS, 0 FAIL, 1 SKIP. Detalle en [P5_PREPARACION.md](P5_PREPARACION.md) §5 |

Pruebas finales de la ola 2 (contra la BD de la PR 188 desplegada desde cero, zona horaria Asia/Bangkok): backend 6157 unitarias y 376 IT, 0 fallos; CI en verde en las tres PR.

### 10.1 Pendiente al cierre de la ola

- **HU176B:** nuestro lado probado por HTTP (ventana 201, validar 200, registro 201, matrícula activa, correo de verificación enviado). Falta, con acceso al buzón del modo de pruebas, abrir el enlace, asignar el rol en el PDP (H-03) y correr `scripts/tests/hu176b_e2e.ps1 -Fase 2`; se certifica cuando pase.
- **TD-070:** casos de escritura de revisión de cancelación (fixture al 20 %).
- **TD-073:** 56 recursos del PDP sin concesiones; falta la operación de borrado (Seguridad o ampliación del script); `verify-decisions` falla al pedir tokens.
- **Nuevas:** TD-130 (objeto huérfano en MinIO si falla el borrado tras marcar) y TD-131 (32 códigos `DBCODE` sin clasificar).

