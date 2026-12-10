# 📜 Constitución del Proyecto: Sistema de Gestión de Asistencia UCO
> **Documento:** `CONSTITUTION.md`  
> **Metodología:** Spec-Driven Development (SDD) / Contract-First / GitHub Spec Kit  
> **Ámbito:** Ecosistema `GestionAsistencia` (cuatro repositorios: Base de Datos, Backend API, Frontend Web, Infraestructura Centralizada)  
> **Estado:** RATIFICADA Y CONGELADA (SSOT)  
> **Versión:** 2.2.0  
> **Fecha de Entrada en Vigor:** Septiembre 2026  
> **Enmienda 2026-12-10 (limpieza documental DOC-LIMPIEZA-2026-12):** se alinea el texto con el código vigente (tupla de SP, `*_interno`, `rol_asistencias_runtime`, `InstitutionalScopePort`, solo JPA, Security Baseline, plantilla de transacción, paginación, Swagger, gate de cobertura). Los números de versión, conteos y rutas cambian en sus fuentes (`pom.xml`, `package.json`, `HU-CATALOG.md`, `TECHNICAL_DEBT.md`); no se copian aquí.  

---

## Preámbulo

Nosotros, como equipo de ingeniería y agentes de desarrollo de software para la **Universidad Católica de Oriente (UCO)**, establecemos esta **Constitución Técnica** como la ley suprema, innegociable e inviolable que gobierna el diseño, especificación (`spec.md`), contratos formalizados, planificación (`plan.md`), pruebas TDD (`test.md`) e implementación de código en el **Sistema de Gestión de Asistencia UCO**.

Ninguna especificación funcional, solicitud de usuario, atajo de desarrollo o código generado por Inteligencia Artificial podrá contravenir los principios, restricciones y contratos estipulados en esta Constitución.

---

## Artículo I — Principios Arquitectónicos Fundamentales

### Sección 1.01: Clean Architecture (Arquitectura Limpia)
1. **Aislamiento del Negocio:** La lógica nuclear del negocio, entidades de dominio y casos de uso residen aislados e independientes de frameworks web (Spring, Angular), interfaces de usuario, SDKs cloud y motores de persistencia.
2. **Sustituibilidad Técnica:** Cualquier cambio de base de datos (SQL Server, JPA, JDBC), servicio de mensajería (SSE, Event Grid) o proveedor de identidad (Security Baseline) debe realizarse sin alterar la lógica nuclear de la aplicación.

### Sección 1.02: Patrón de Puertos y Adaptadores (Arquitectura Hexagonal)
1. **Programación contra Puertos:** Todo módulo e integración se diseña contra contratos e interfaces públicas (**Puertos Primarios y Secundarios**). Ningún equipo espera a que otros componentes transversales finalicen su implementación; se programa y prueba contra el puerto definido.
2. **Desacoplamiento de Adaptadores:** Cada integración concreta (`SqlServerAdapter`, `KeycloakAdapter`, `SseRealtimeAdapter`, `AzureAppConfigAdapter`) se encapsula en la capa de infraestructura implementando su puerto correspondiente.

### Sección 1.03: Enfoque API First / Contract First y Especificación OpenAPI
1. **Definición Previa del Contrato:** Los módulos transversales y endpoints deben definir de antemano sus contratos e interfaces públicas antes de iniciar la codificación interna.
2. **Especificación OpenAPI 3.0:**
   - El contrato formal del camino dorado vive en `AsistenciasUCO-Infra/docs/contracts/openapi/openapi-golden-path.yaml` (con su `.sha256`); el resto de rutas se gobierna por `infra/security-baseline/access-catalog.json` y las pruebas de contrato del backend.
   - El backend no incluye springdoc ni publica `/v3/api-docs`. Solo existe un visor opcional del contrato en `/swagger-ui`, activo únicamente con `asistencias.swagger-ui.enabled=true` (perfiles `dev`/`local`).
   - OpenAPI actúa como la especificación del contrato entre Backend y Frontend, asegurando tipado estricto y validación determinística.
3. **Contratos Canónicos Inmutables:**
   - **Mutaciones en BD (Backend ↔ SQL Server):** Toda operación transaccional (`INSERT`, `UPDATE`, `DELETE`, `MERGE`) devuelve obligatoriamente la tupla unificada del contrato WORM `DB_BASELINE_CONTRACT.md`:
     `{ idCorrelacion, mensajeUsuarioResultado, mensajeTecnicoResultado, estadoResultado }`. Los rechazos de negocio también pueden llegar como `THROW 51000` con `DBCODE=<código>` en el mensaje técnico.
   - **Mutaciones y Consultas Simples (Backend ↔ Frontend):** Se encapsulan en `ApiDataResponse<T>` con firma `{ exitoso, datos }`; los errores salen como `ApiErrorResponse` (`timestamp`, `status`, `error`, `code`, `message`, `path`, `correlationId`, `details[]`). Los textos para el usuario viajan en `message` (error) o en los envoltorios con mensaje (`ApiDataMensajeResponse`, `ApiMessageResponse`).
   - **Consultas de Listados Paginados (Full-Stack):** Se encapsulan en `ApiPageResponse<T>` conteniendo `{ exitoso, elementos, numeroPagina, tamanoPagina, totalElementos, totalPaginas }`. El estándar de entrada es `pagina` y `tamano`; las rutas que aún usan `page/size` o `numeroPagina/tamanoPagina` están listadas como deuda en `docs/baseline/TECHNICAL_DEBT.md`.

### Sección 1.04: Reactividad Nativa en Tiempo Real (Real-Time)
1. El sistema es nativamente reactivo. La sincronización en tiempo real se gobierna exclusivamente mediante **Server-Sent Events (SSE)** en `/api/v1/realtime/stream` y **Angular Signals** en el cliente.
2. > [!CAUTION]
   > ### 🛑 PROHIBICIÓN ESTRICTA DE POLLING (Sondeo Periódico)
   > Queda formalmente prohibido sondear la red desde el cliente (llamadas HTTP recurrentes cada 3 o 5 segundos mediante `setInterval`, `timer` u otros temporizadores) para simular tiempo real. La información es empujada por el servidor (SSE) o gobernada por cambios de estado reactivos en Signals. Los relojes locales que no hacen llamadas de red (p. ej. re-evaluar una ventana de toma o un contador en pantalla) están permitidos.

### Sección 1.05: Principio de Única Fuente de Verdad (Single Source of Truth - SSOT)
1. **Cero Duplicación de Autoridad:** Cada dato, catálogo, regla de negocio y especificación debe residir en un único lugar canónico con autoridad absoluta dentro del sistema.
2. **SSOT en Base de Datos:** SQL Server es la única fuente de verdad para el estado de las entidades, folios de negocio (`SES-01`, `DEC-01`), secuencias y catálogos relacionales institucionales.
3. **SSOT en Parámetros y Mensajes (Azure App Configuration):** Los mensajes al usuario y parámetros dinámicos se gestionan centralizadamente según el proveedor activo: con `messageucolab`, `MSG_<SUFIJO>` (solo letras y dígitos, sin etiqueta de idioma); con `azure` (predeterminado de mensajes), `messages:user:<CODIGO>` (label `es`) y `messages:technical:<CODIGO>`. Los parámetros se leen como `GRUPO.CLAVE` con `catalogoparametros` o `<grupo>:<clave>` con `azure_appconfig` (predeterminado de parámetros). Tabla de proveedores y valores por perfil: `docs/governance/SOURCE_OF_TRUTH.md`. Los textos en enums Java o frontend son estrictamente *fallbacks* de contingencia.
4. **SSOT en Secretos (Azure Key Vault):** Los secretos sensibles se administran en Azure Key Vault. Queda prohibido quemar secretos en código, documentación o repositorios.
5. **SSOT en Documentación y Gobernanza:** [`AsistenciasUCO-Infra/docs/governance/CONSTITUTION.md`](file:///c:/Proyectos/GestionAsistencia/AsistenciasUCO-Infra/docs/governance/CONSTITUTION.md) es la única fuente de verdad de las normas de diseño y desarrollo. Queda prohibida la duplicación de constituciones divergentes.
6. **SSOT en Contratos (WORM con Hashes SHA-256):** Los contratos formalizados (`openapi-golden-path.yaml`, `BACKEND_GOLDEN_PATH_CONTRACT.md`, `DB_BASELINE_CONTRACT.md`) son inmutables bajo principio WORM (*Write Once, Read Many*), acompañados de su firma criptográfica `.sha256` adyacente validada en los Quality Gates.

---

## Artículo II — Núcleo de Base de Datos y Transaccionalidad (SQL Server)

### Sección 2.01: Paradigma Smart/Thick Database
1. SQL Server 2022+ (Nivel de compatibilidad 160) es el custodio de las reglas de integridad referencial, catálogos del sistema y cálculos transaccionales críticos (pérdidas de asignatura por inasistencia al 20%, control de cupos).

### Sección 2.02: Blindaje Transaccional Obligatorio
1. Todo Stored Procedure que mute datos (`INSERT`, `UPDATE`, `DELETE`, `MERGE`) debe iniciar obligatoriamente con:
   ```sql
   SET XACT_ABORT ON;
   SET NOCOUNT ON;
   ```
2. Las mutaciones deben estar protegidas dentro de un bloque explícito `BEGIN TRANSACTION ... COMMIT TRANSACTION` y capturadas en `BEGIN TRY ... BEGIN CATCH`. **Plantilla oficial con dos variantes** (la usan los SP vigentes, p. ej. `usp_abrir_toma_asistencia`):
   - **Transacción propia** (`@@TRANCOUNT = 0` al entrar): `BEGIN TRANSACTION` y, en el `CATCH`, `IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;`.
   - **Savepoint** (el SP es invocado dentro de una transacción externa): `SAVE TRANSACTION <nombre>` y, en el `CATCH`, `ROLLBACK TRANSACTION <nombre>` solo si `XACT_STATE() = 1`; si la transacción externa quedó condenada (`XACT_STATE() = -1`) se relanza con `THROW`.
   - `SET XACT_ABORT ON` rige también con savepoint. Excepciones reales documentadas (sin `XACT_ABORT ON`): `usp_crear_decano`, `usp_crear_coordinador`, `usp_registrar_o_actualizar_plan_estudio` y `usp_reservar_notificaciones_salientes`.
3. Ninguna transacción puede quedar abierta o huérfana en el motor (`@@TRANCOUNT = 0` al terminar el SP que la abrió).

### Sección 2.03: Concurrencia, Aislamiento y Magic Values
1. Se prohíbe el cálculo ingenuo de secuencias (`COUNT(*) + 1`, `MAX() + 1`) sin bloqueos de concurrencia explícitos (`WITH (UPDLOCK, HOLDLOCK)`) o secuencias formales.
2. Se prohíbe la comparación contra GUIDs vacíos (`'00000000-0000-0000-0000-000000000000'`). Se debe evaluar rigurosamente `@parametro IS NULL`. Excepción documentada: el valor por defecto parametrizado de la correlación (`GUID_DEFECTO_CORRELACION`) que los SP aplican cuando el backend no envía `idCorrelacion`.
3. `ISNULL`, `COALESCE` e `IIF` están prohibidos en la BD en todo caso, también en agregaciones (decisión del equipo 2026-12-10, tema 10B); las skills de BD detallan la alternativa. El código existente se está migrando en un paquete aparte.

### Sección 2.04: Modularidad y Procedimientos Atómicos
1. **Patrón Orquestador Público vs. Procedimientos Internos:**
   - El Stored Procedure público (`usp_<accion>_<entidad>`) actúa como fachada para la API: valida parámetros de entrada, administra la transacción global y devuelve la tupla estándar `{ idCorrelacion, mensajeUsuarioResultado, mensajeTecnicoResultado, estadoResultado }`.
   - Las operaciones complejas o atómicas (cálculos de inasistencia, validación de cruces de horario, verificación de cupos, inserciones de bitácora) deben modularizarse en funciones (`ufn_*`) o procedimientos internos atómicos con sufijo `_interno` (`usp_<accion>_<entidad>_interno`, sin `GRANT` al rol de la aplicación), garantizando pruebas aisladas y alta cohesión.
2. **Prohibición de Procedimientos Monolíticos:** Queda prohibido agrupar en un único procedimiento monolítico ("Dios") múltiples lógicas heterogéneas sin descomposición modular.

### Sección 2.05: Cero Datos Quemados (No Hardcoding)
1. Queda estrictamente prohibido quemar GUIDs, identificadores de programas/facultades o cadenas literales de catálogos en el código T-SQL.
2. Todo estado ('REGISTRADA', 'JUSTIFICADA', 'CANCELADA') debe obtenerse de las tablas de catálogo (`Estado*`, `Catalogo*`, `CategoriaJustificacion`, etc.) o recibirse como parámetro tipado.

### Sección 2.06: Estándar de Consultas Paginadas y Filtradas
1. **Paginación Mandatoria:** Todo procedimiento almacenado de consulta sobre entidades con volumen de datos medio o alto (asistencias, sesiones de clase, reclamos/justificaciones, matrículas, auditoría) debe recibir parámetros `@numeroPagina` y `@tamanoPagina` (con sus valores por defecto definidos por cada SP; los SP de consulta paginada llevan el sufijo `_paginado`). El máximo de tamaño de página es el parámetro `PAGINACION/TAMANO_MAXIMO` (100); fuera de rango el backend responde `VALIDATION_ERROR` (el código interno `PAG_001` no es público).
2. **Implementación T-SQL Canónica:** La paginación en SQL Server debe realizarse mediante:
   ```sql
   OFFSET (@numeroPagina - 1) * @tamanoPagina ROWS
   FETCH NEXT @tamanoPagina ROWS ONLY;
   ```
   Acompañada de la función de ventana `COUNT(*) OVER() AS totalRegistros`; el backend lo mapea a `totalElementos` de `ApiPageResponse` y calcula `totalPaginas`.
3. **Filtrado Eficiente:** Las consultas deben incluir cláusulas de filtro opcionales indexadas con el patrón `(@filtro IS NULL OR columna = @filtro)`.
4. **Prohibición de Consultas Masivas:** Se prohíbe terminantemente ejecutar consultas sin límite de registros (`SELECT *` sin paginación) sobre tablas transaccionales en producción.

### Sección 2.07: Hardening y Principio de Mínimo Privilegio en Base de Datos
1. Las aplicaciones y microservicios nunca se conectan con el usuario administrador `sa`.
2. El usuario de aplicación (`app_asistencias_user`) pertenece al rol `rol_asistencias_runtime` (definido en `GestioAsistenciaDB/schema/security/rol_asistencias_runtime.sql`) con permisos concedidos **por objeto**, nunca a nivel de esquema:
   - `GRANT EXECUTE` sobre cada procedimiento público (`usp_*`); los `*_interno` quedan sin `GRANT` o con `DENY EXECUTE`.
   - `GRANT SELECT` sobre vistas de consulta (`uv_*`, `uv_auth_*`).
   - Excepción documentada: `GRANT SELECT, INSERT ON dbo.AuditoriaEvento`.
3. No hay DML directo sobre tablas de dominio (toda escritura pasa por SP) ni permisos DDL. El detalle está en `docs/hardening/SECURITY_AND_HARDENING.md` (TD-099, cerrada).

---

## Artículo III — Capa de Servicios Backend (Spring Boot)

### Sección 3.01: Separación de Responsabilidades e Inversión de Dependencias
1. La capa `application/` define casos de uso (`interactors`), puertos primarios y puertos secundarios. Nunca importa paquetes de `infrastructure/`.
2. **Estándar de Persistencia:**
   - La tecnología estándar para acceso a datos en adaptadores secundarios es **Spring Data JPA**. La migración desde Spring JDBC terminó (TD-094): `src/main` no contiene adaptadores JDBC y no deben reintroducirse; los adaptadores `*RepositorySqlServerAdapter` están prohibidos por ArchUnit.
   - Las entidades JPA (`@Entity`) son modelos exclusivos de persistencia en `infrastructure/` y jamás deben usarse como entidades de dominio ni importarse en `application/`.
   - **Lectura y escritura:** el backend puede leer vistas `uv_*` de solo lectura directamente por JPA (consistente con el `GRANT SELECT` de 2.07), además de invocar procedimientos de consulta; toda escritura se hace siempre mediante procedimientos almacenados. (Enmienda 2026-11-16.)
3. Los controladores `@RestController`:
   - Se limitan a validar el request HTTP (`Validator`), llamar al `PrimaryPort` correspondiente y mapear la respuesta hacia `ResponseEntity<ApiDataResponse<T>>`.
   - > [!CAUTION]
     > ### 🛑 PROHIBICIÓN DE SQL EN CONTROLADORES Y CAPA DE APLICACIÓN
     > Se prohíbe terminantemente inyectar `JdbcTemplate`, `EntityManager` o interfaces de repositorios (`JpaRepository`), así como ejecutar sentencias SQL (`SELECT`, `INSERT`, `EXEC`, etc.) dentro de `@RestController` o en `application/`. Toda interacción con base de datos pertenece exclusivamente a la capa secundaria (`infrastructure/adapter/secondary/repository` o `infrastructure/adapter/secondary/persistence`).

### Sección 3.02: Seguridad Basada en Ámbitos (Scope Security)
1. Es obligatorio el uso del puerto `InstitutionalScopePort` para validar que el usuario autenticado (extraído del token JWT emitido por el proveedor de identidad vigente, Security Baseline) posea jurisdicción estricta sobre la entidad consultada o modificada (restringiendo a programa, facultad, grupo o asignación académica).

### Sección 3.03: Manejo de Excepciones Semánticas
1. Queda prohibido silenciar errores con bloques `catch` vacíos o retornar objetos vacíos ante fallos de persistencia.
2. Se deben lanzar excepciones tipadas: `ResourceNotFoundException` (404), `ConflictException` (409), `ValidationException` (400) y `ForbiddenException` (403), además de las demás excepciones tipadas de `application/exception` (`BusinessException`, `TooManyRequestsException`, `FeatureUnavailableException`).

### Sección 3.04: Modelos UI-Ready y Contratos Preparados
1. Los endpoints deben entregar DTOs completamente preparados para el consumo de la interfaz de usuario (`UI-Ready DTOs`), incluyendo nombres completos formateados, descripciones legibles de catálogos y métricas calculadas.
2. Queda prohibido obligar al frontend a implementar mappers pesados o complejos en el cliente para transformar entidades crudas del backend.

### Sección 3.05: Almacenamiento de Objetos Stateless (MinIO) y Escaneo Antivirus (ClamAV)
1. **Arquitectura Stateless y Serverless-Ready:** El backend Spring Boot no almacena archivos en el sistema de archivos local ni en campos BLOB/VARBINARY de SQL Server. La persistencia de soportes (médicos, laborales, justificaciones) se delega a un almacenamiento compatible con Amazon S3 (MinIO en desarrollo local).
2. **Prohibición de Acceso Directo desde el Frontend:** Queda terminantemente prohibido (`FRONTEND_DIRECT_STORAGE_ACCESS: FORBIDDEN`) entregar endpoints directos de MinIO o presigned URLs de subida/descarga al cliente Angular. Toda carga y descarga de soportes se procesa, valida, autentica y autoriza exclusivamente a través del backend Spring Boot.
3. **Escaneo Antivirus Obligatorio (ClamAV):** Ningún archivo de soporte puede persistirse en el almacenamiento S3 sin ser analizado previamente por el demonio ClamAV (`clamd` puerto 3310 vía `INSTREAM`). Si el archivo contiene malware o se detecta anomalía, la solicitud debe ser rechazada inmediatamente antes de interactuar con el bucket.
4. **Principio de Menor Privilegio (Least-Privilege Policy):**
   - El backend opera exclusivamente con credenciales técnicas de aplicación (`MINIO_ACCESS_KEY` / `MINIO_SECRET_KEY`). Queda terminantemente prohibido el uso de credenciales de administración `MINIO_ROOT_USER` / `MINIO_ROOT_PASSWORD` en runtime.
   - La política IAM (`asistencias-backend`) restringe las operaciones estrictamente a `s3:GetObject`, `s3:PutObject` y `s3:DeleteObject` sobre `arn:aws:s3:::asistencias-soportes/soportes/*`, y `s3:GetBucketLocation` sobre `arn:aws:s3:::asistencias-soportes`.
   - Queda prohibido crear o eliminar buckets en tiempo de ejecución, modificar políticas o acceder a prefijos fuera de `soportes/*`.
5. **Hardening de Red y Superficie de Ataque:**
   - La interfaz web de administración de MinIO debe permanecer deshabilitada (`MINIO_BROWSER: "off"`).
   - Los binds de MinIO API (puerto 9000) y ClamAV (puerto 3310) quedan restringidos exclusivamente a la interfaz loopback `127.0.0.1` (`DEV_ONLY`), sin exposición a redes externas ni públicas.

---

## Artículo IV — Capa de Cliente Frontend (Angular)

### Sección 4.01: Standalone Components y Reactividad por Signals
1. El 100% de los componentes deben ser Standalone (`standalone: true`).
2. **Obligatoriedad de `ChangeDetectionStrategy.OnPush`:** Todos los componentes en el frontend deben declarar explícitamente `changeDetection: ChangeDetectionStrategy.OnPush` en su decorador `@Component`.
3. **Signals `input()` y `output()` Modernos:** Queda formalmente prohibido el uso de decoradores tradicionales `@Input()` y `@Output()`. Todo componente debe utilizar exclusivamente `input<T>()`, `output<T>()` y `model<T>()`.
4. El estado se administra a través de Angular Signals (`signal`, `computed`, `effect`), erradicando variables mutables huérfanas y suscripciones manuales descontroladas.

### Sección 4.02: Tipado Fuerte y Desacoplamiento de Mocks
1. Queda prohibido el uso del tipo `any` en modelos, interfaces y contratos de respuesta.
2. Los servicios del frontend deben consumir directamente los endpoints reales del backend; los mocks en memoria quedan restringidos a pruebas unitarias aisladas.

### Sección 4.03: Prohibición de Generación de Identidades en Cliente
1. El frontend jamás generará códigos de negocio, folios o identificadores secuenciales (`DEC-001`, `SES-01`). Las identidades son asignadas por la base de datos o el backend.

### Sección 4.04: Seguridad de Sesión y Comunicación HTTP
1. **Cero Almacenamiento de Tokens en Cliente (`localStorage` / `sessionStorage`):** Queda formalmente prohibido almacenar tokens JWT en `localStorage` o `sessionStorage` debido a riesgos de vulnerabilidad XSS. El access token vive solo en memoria (Authorization Code + PKCE, modo `baseline`). El refresh en `sessionStorage` del modo `legacy` (Keycloak propio de contingencia) no cumple esta regla y no se usa fuera del laboratorio.
2. **Credenciales y Protección CSRF:** Cuando la sesión se gobierne por cookies, las llamadas HTTP mutables (`POST`, `PUT`, `DELETE`) deben incluir la cabecera anti-CSRF (`X-XSRF-TOKEN`) y el cliente HTTP debe incorporar soporte para cookies de sesión (`withCredentials: true`).
3. **Manejo Uniforme de 401 y 403:** El interceptor de errores debe redirigir a `/login` ante `401 Unauthorized` y a `/forbidden` ante `403 Forbidden`.

> **Enmienda 2026-11-16 (decisión del responsable):** la implementación vigente es el access token Bearer solo en memoria con Authorization Code + PKCE (modo `baseline` de Security Baseline), que cumple 4.04.1 ("almacenamiento protegido en memoria"). El punto 4.04.2 (`X-XSRF-TOKEN` y `withCredentials: true`) aplica únicamente cuando la sesión se gobierne por cookies; la migración a cookies `HttpOnly` o a un BFF se difiere a producción (TD-110 de `docs/baseline/TECHNICAL_DEBT.md`).

---

## Artículo V — Observabilidad, Trazabilidad y Métricas

### Sección 5.01: Estándar Global OpenTelemetry
1. OpenTelemetry es el estándar universal de instrumentación del sistema para la captura de trazas OTLP, logs distribuidos y métricas de salud.

### Sección 5.02: Trazabilidad y Logs Distribuidos
1. Cada petición debe inicializar y propagar un identificador de correlación mediante `CorrelationIdContext.get()` a través del header `X-Correlation-Id`, logs estructurados (`Logstash JSONL`) y parámetros de Stored Procedures en SQL Server.
2. Se prohíbe el uso de cadenas de correlación simuladas o quemadas (`'corr-manual'`, `'trace-manual'`).

### Sección 5.03: Métricas del Servicio
1. Los endpoints de métricas de Spring Boot Actuator (`/actuator/prometheus`) y los de los componentes de identidad deben mantenerse activos y compatibles con Prometheus y tableros de Grafana para auditoría en tiempo real.

---

## Artículo VI — Calidad, Pruebas y Cero Regresiones

### Sección 6.01: Pirámide de Pruebas Obligatoria
Toda nueva funcionalidad o Historia de Usuario (HU) debe ser validada en sus 4 niveles antes de considerarse terminada:
1. **Capa 1 (Base de Datos):** Verificación con `test_summary.ps1` (debe terminar en `DB GATE PASS`) sobre una BD desplegada desde cero con `deploy_schema`; `test_suite.sql` ejecutado solo sobre un respaldo no basta (cero transacciones abiertas, salidas unificadas correctas).
2. **Capa 2 (Backend):** Pruebas unitarias (`mvnw test`), pruebas de arquitectura con **ArchUnit** (aislamiento estricto de controladores) y pruebas de integración (`mvnw verify -Pintegration`). La **meta** es cobertura exhaustiva (hacia el 100 % de ramas y líneas) en lógica nuclear de casos de uso y adaptadores; el **gate** que bloquea el build es JaCoCo con `LINE >= 80%` y `BRANCH >= 70%`. Meta y gate no son lo mismo.
3. **Capa 3 (Frontend):** Pruebas unitarias CI (`npm run test:ci`) con meta hacia el 100% de caminos en specs, Quality Gate de cobertura en tiempo real (`npm run coverage:realtime:check` con LINE >= 90% y BRANCH >= 80%) y compilación de producción con cero advertencias (`npm run verify`).
4. **Capa 4 (E2E / HUs):** Verificación automatizada con `AsistenciasUCO-Infra/scripts/tests/test_all_hus.ps1` (o `.\infra.ps1 test-e2e`) autenticando los 5 roles con Authorization Code + PKCE contra Security Baseline.

### Sección 6.02: Principio de Cero Regresiones (Non-Regression)
1. No se permite eliminar ni renombrar columnas de tablas activas ni alterar firmas de Stored Procedures existentes sin retrocompatibilidad (parámetros nuevos deben tener `= NULL`).

### Sección 6.03: Integridad de Pruebas y Prohibición de Modificaciones por Conveniencia
1. **Inviolabilidad de las Pruebas:** Queda estrictamente prohibido alterar, relajar o "acomodar" pruebas automatizadas por mera conveniencia para forzar que pasen ante un fallo.
2. **Búsqueda del Error Real:** Ante un fallo en una prueba, el deber del equipo o agente es investigar y corregir la causa raíz real en la implementación del software (Base de Datos, Backend o Frontend).
3. **Criterio Estricto de Corrección del Test:** Solo es legítimo modificar una prueba si se demuestra objetivamente que la prueba misma contiene un defecto de implementación, una aserción errada o si el contrato formal fue modificado válidamente. Queda vetado eliminar assertions, falsear mocks o silenciar validaciones con el único propósito de que la suite resulte verde.

### Sección 6.04: Contratos Inmutables WORM y Hashes SHA-256
1. Los contratos consolidados en `AsistenciasUCO-Infra/docs/contracts/` son inmutables bajo la regla WORM (*Write Once, Read Many*).
2. Cada contrato formal cuenta con su respectivo archivo `.sha256` verificado automáticamente en los Quality Gates mediante `verify-contracts.ps1`. Toda alteración de contrato exige un work item de alineación, consenso formal entre repositorios y regeneración controlada del hash.

---

## Artículo VII — Convenciones de Commits y Control de Versiones

### Sección 7.01: Estándar Conventional Commits 1.0.0
1. Todos los commits en los repositorios deben utilizar la estructura canónica:
   ```text
   <tipo>(<alcance>): <descripción concisa en imperativo y minúsculas (máx. 72 caracteres)>

   [cuerpo explicativo: ¿Qué cambió? ¿Por qué fue necesario? ¿Cómo se implementó?]

   [pie: Refs: HUxxx / Closes: HUxxx]
   ```
2. **Tipos admitidos:** `feat`, `fix`, `refactor`, `test`, `perf`, `docs`, `ci`, `chore`.
3. **Alcances estandarizados:** `db/sp`, `db/tables`, `db/views`, `backend/ports`, `backend/usecase`, `backend/adapter`, `frontend/realtime`, `frontend/auth`, `frontend/docente`, `frontend/estudiante`, `frontend/ui`, `infra/docker`, `infra/scripts`, `deps`, `auth`.
4. **Atomicidad:** Quedan prohibidos los commits masivos que junten cambios heterogéneos en un solo commit genérico.

---

## Artículo VIII — Ciclo de Vida y Entregables del Proyecto

### Sección 8.01: Hitos y Cronograma Institucional
1. **Línea Base Técnica:** Cumplimiento continuo e integral de los pilares de esta Constitución.
2. **Hito del 50%:** Avance demostrable con producto funcional y casos de negocio reales implementados sobre el catálogo de Historias de Usuario.
3. **Entrega Final (Noviembre):** Cierre y validación de la totalidad del sistema integrado y operativo para los 5 roles institucionales.

### Sección 8.02: Dinámica de Acompañamiento Técnico
1. Toda sesión de asesoría y revisión técnica debe fundamentarse en **incrementos de producto funcionando y avances tangibles**, priorizando demostraciones sobre discusiones teóricas.

---

## Ratificación

Esta Constitución entra en vigor de forma inmediata como la **Única Fuente de Verdad Técnica (SSOT)** para todos los módulos y repositorios del ecosistema Asistencias UCO.
