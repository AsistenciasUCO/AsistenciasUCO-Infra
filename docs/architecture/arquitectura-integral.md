# Arquitectura Integral del Sistema: GestionAsistencia UCO
> **Versión:** 2.1.0 (revisión 2026-12-10) | **Ámbito:** ecosistema de cuatro repositorios (BD, Backend, Frontend e Infra)  
> **Constitución Suprema:** [`CONSTITUTION.md`](../governance/CONSTITUTION.md)  
> Versiones de tecnologías: `pom.xml` (Backend) y `package.json` (Frontend); no se copian aquí.

---

## Índice
* [1. Visión General y Paradigma Arquitectónico](#1-visión-general-y-paradigma-arquitectónico)
  * [Alcance y Límites del Sistema (Qué Hace y Qué No Hace)](#alcance-y-límites-del-sistema-qué-hace-y-qué-no-hace)
* [2. Topología por Capas y Estructura Modular](#2-topología-por-capas-y-estructura-modular)
  * [Frontend (Angular 18/19)](#frontend-angular-1819)
  * [Backend (Spring Boot)](#backend-spring-boot)
  * [Base de Datos (SQL Server 2022+)](#base-de-datos-sql-server-2022)
* [3. Contratos de Comunicación y Enfoque API-First](#3-contratos-de-comunicación-y-enfoque-api-first)
  * [Estrategia Híbrida de Diseño de APIs (Business Actions over CRUD)](#estrategia-híbrida-de-diseño-de-apis-business-actions-over-crud)
  * [Tupla Canónica en SQL Server](#tupla-canónica-en-sql-server)
  * [Contratos REST de Salida](#contratos-rest-de-salida)
  * [Paginación Estandarizada](#paginación-estandarizada)
* [4. Servicios Externos: Secretos, Parámetros y Mensajes](#4-servicios-externos-secretos-parámetros-y-mensajes)
* [5. Arquitectura del Frontend (Signals & OnPush)](#5-arquitectura-del-frontend-signals--onpush)
* [6. Flujo de Autenticación y Seguridad JWT](#6-flujo-de-autenticación-y-seguridad-jwt)
* [7. Integridad Innegociable de Pruebas](#7-integridad-innegociable-de-pruebas)
* [8. Estándar Universal de Zona Horaria (Timezone Policy)](#8-estándar-universal-de-zona-horaria-timezone-policy)
* [9. Arquitectura Cloud-Native y Principios 12-Factor App](#9-arquitectura-cloud-native-y-principios-12-factor-app)
* [10. Cobertura de Calidad (>= 80%) e Infraestructura como Código (IaC)](#10-cobertura-de-calidad--80-e-infraestructura-como-código-iac)
* [Documentos Relacionados](#documentos-relacionados)

---

## 1. Visión General y Paradigma Arquitectónico

El sistema combina **Database-Centric Architecture (Thick/Smart Database)** en SQL Server 2022+, **Arquitectura Hexagonal (Puertos y Adaptadores)** en Backend y una SPA reactiva gobernada por **Angular Signals** y **Tailwind CSS v4** en Frontend:

```text
┌─────────────────────────────────────────────────────────────────────────────┐
│ 1. FRONTEND: Angular 18/19 (Standalone Components, Signals & OnPush)       │
│    • Cliente reactivo, delgado y desacoplado de la persistencia.            │
│    • Consumo Server-Sent Events (SSE) en tiempo real (/realtime/stream).    │
│    • Cero Polling: PROHIBIDO setInterval o sondeos periódicos.             │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       │ HTTP / REST / SSE (Bearer JWT)
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 2. BACKEND: Spring Boot (Arquitectura Hexagonal Delgada)                    │
│    • API Gateway, Orquestación de casos de uso y seguridad OAuth2.          │
│    • Desacoplamiento total: Application no importa infraestructura ni DB.   │
│    • Adaptadores de persistencia Spring Data JPA ejecutan SP y leen vistas. │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       │ T-SQL (EXEC usp_* / SELECT uv_*)
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 3. BASE DE DATOS: SQL Server 2022+ (Motor de Reglas y Núcleo ACID)          │
│    • Stored Procedures transaccionales obligatorios: SET XACT_ABORT ON;.    │
│    • Reglas de negocio institucionales, cupos, cálculo de inasistencia (20%).│
│    • Salida uniforme: idCorrelacion, mensaje*Resultado, estadoResultado.    │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Alcance y Límites del Sistema (Qué Hace y Qué No Hace)

Para evitar la dispersión de responsabilidades y delimitar el contexto acotado (Bounded Context) de la solución:

| Dimensión | ✅ Qué SÍ Hace el Sistema | ❌ Qué NO Hace el Sistema (Fuera de Alcance) |
| :--- | :--- | :--- |
| **Asistencia & Ausentismo** | • Registro en vivo por el docente titular.<br>• Auto-registro de estudiante con QR dinámico / PIN temporal.<br>• Cálculo automático de pérdida por inasistencia (**regla institucional del 20%**).<br>• Alertas tempranas al 10% y 15% de faltas. | • No gestiona control de acceso físico a edificios ni torniquetes biométricos del campus. |
| **Infraestructura y Espacios** | • Asocia la sesión al grupo pedagógico y horario temporal. | • 🛑 **NO gestiona salones físicos, aulas ni infraestructura:** No administra reservas de espacios, disponibilidad de aulas, inventario de recursos físicos (videoproyectores, silletería, laboratorios) ni traslados físicos de salón (responsabilidad de la Dirección de Planta Física). |
| **Gestión Académica** | • Matrícula técnica de estudiantes a grupos (`EstudianteGrupo`).<br>• Validación de titularidad docente y jurisdicción de coordinadores. | • **NO es un LMS (Moodle):** No gestiona calificaciones numéricas, parciales, rúbricas ni tareas.<br>• No emite títulos oficiales ni actas de grado. |
| **Justificaciones & Reclamos** | • Radicación digital con soporte documental adjunto.<br>• Flujo de resolución: revisión docente ➔ dictamen coordinador ➔ ajuste reactivo de la inasistencia. | • No sustituye trámites médicos externos ante EPS o secretarías de salud. |
| **Financiera & Nómina** | • Cero impacto financiero. | • **NO gestiona pagos ni facturación:** No procesa cobros de matrícula ni créditos.<br>• **NO gestiona nómina docente:** No liquida sueldos ni horas trabajadas. |

---

## 2. Topología por Capas y Estructura Modular

### Frontend (`GestioAsistenciaFrontend/`)
* **Tecnología:** Angular 18/19, TypeScript 5.5+, Tailwind CSS v4, Lucide Icons.
* **Paradigma:** Role-Based Feature Slices, Standalone Components, `ChangeDetectionStrategy.OnPush` y Signals (`input()`, `output()`, `computed()`). Prohibido `@Input()`/`@Output()`.

### Backend (`GestioAsistenciaBackend/`)
* **Tecnología:** Java y Spring Boot (versiones en `pom.xml`), Apache Maven.
* **Paradigma:** **Arquitectura Hexagonal (Puertos y Adaptadores) como materialización táctica de Clean Architecture**:
  - **Clean Architecture (Principio Rector):** Define la regla de dependencia hacia el núcleo. La lógica de aplicación y los casos de uso (`application`) no dependen de agentes externos, frameworks (Spring Web), persistencia (Spring Data JPA, Hibernate) ni proveedores de identidad (Security Baseline).
  - **Arquitectura Hexagonal (Estructura Táctica):** Materializa la separación mediante contratos públicos:
    - **Hexágono Interno (Núcleo):** Puertos primarios (`primaryports`) como interfaces de entrada, puertos secundarios (`secondaryports`) como interfaces de salida y casos de uso (`usecase`) como interactors orquestadores.
    - **Hexágono Externo (Infraestructura):** Adaptadores primarios (`adapter/primary/controller`) que exponen la API REST, y adaptadores secundarios (`adapter/secondary/repository` o `adapter/secondary/persistence`, `realtime`) que implementan los puertos de persistencia y mensajería.
  - **Estándar de Persistencia:** **Spring Data JPA** (`*JpaRepository`). La migración desde Spring JDBC terminó (TD-094); `src/main` no contiene adaptadores JDBC y no deben reintroducirse (ArchUnit prohíbe los wrappers `*RepositorySqlServerAdapter`). Lectura por vistas `uv_*` o SP de consulta; escritura solo por SP.
* **Organización Hexagonal de Paquetes:**
  ```text
  co.edu.uco.asistenciasuco/
  ├── application/             # Hexágono Interno / Lógica de Aplicación (Clean)
  │   ├── primaryports/        # Puertos Primarios (Entradas invocadas por controladores)
  │   ├── secondaryports/      # Puertos Secundarios (Salidas implementadas por adaptadores)
  │   └── usecase/             # Interactors y orquestación pura (Sin JPA ni Spring Web)
  ├── infrastructure/          # Hexágono Externo / Adaptadores e Infraestructura
  │   ├── adapter/primary/     # Adaptadores Primarios: Controladores REST (@RestController)
  │   ├── adapter/secondary/   # Adaptadores Secundarios: Persistencia Spring Data JPA (*JpaRepository)
  │   ├── config/              # Seguridad JWT (Security Baseline), CORS, OpenTelemetry
  │   └── observability/       # CorrelationIdContext, trazabilidad distribuida W3C
  └── crosscutting/            # Aspectos transversales, excepciones de negocio y validación
  ```

* **Flujo Canónico Obligatorio (Verificado con ArchUnit):**
  ```text
  [HTTP Request]
        │
        ▼
  @RestController (Adaptador Primario)
        │ Valida DTO y delega; el ámbito lo resuelve InstitutionalScopePort. PROHIBIDO inyectar repositorios/JPA.
        ▼
  PrimaryPort (Puerto de Entrada - Interfaz)
        │
        ▼
  UseCaseImpl (Interactor de Aplicación)
        │ Orquesta la operación sin conocer la base de datos subyacente.
        ▼
  SecondaryPort (Puerto de Salida - Interfaz)
        │
        ▼
  *JpaRepository (Adaptador Secundario)
        │ Implementa con Spring Data JPA: invoca SP (escritura) o lee vistas uv_* (lectura) en SQL Server.
        ▼
  [SQL Server 2022+]
  ```

### Base de Datos (`GestioAsistenciaDB/`)
* **Tecnología:** SQL Server 2022+ (Nivel 160).
* **Estructura Modular:** `/schema/tables`, `/schema/stored-procedures`, `/schema/functions`, `/schema/views`, `/schema/types`.
* **Despliegue y Pruebas:** [`deploy_schema.ps1`](../../../GestioAsistenciaDB/deploy_schema.ps1) y suite transaccional [`test_suite.sql`](../../../GestioAsistenciaDB/test_suite.sql).

---

## 3. Contratos de Comunicación y Enfoque API-First

### Estrategia Híbrida de Diseño de APIs (Business Actions over CRUD)

Alineado con las mejores prácticas de la industria en sistemas transaccionales reales, el sistema adopta una **estrategia híbrida** que prioriza las intenciones y acciones del negocio sobre mutaciones CRUD genéricas:

```text
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                      ESTRATEGIA HÍBRIDA DE APIS (BUSINESS-DRIVEN)                       │
├──────────────────────────┬──────────────────────────┬───────────────────────────────────┤
│ Tipo de Operación        │ Método HTTP / Patrón     │ Ejemplo Institucional             │
├──────────────────────────┼──────────────────────────┼───────────────────────────────────┤
│ Recursos Estándar        │ GET / POST               │ GET /api/v1/grupos/{id}           │
│ Acciones de Negocio      │ POST /{recurso}/{id}/{acc} POST /api/v1/sesiones/{id}/cerrar   │
│ Actualizaciones Parciales│ PATCH                    │ PATCH /api/v1/usuarios/{id}       │
│ Operaciones en Lote      │ POST /{recurso}/batch-*  │ POST /api/v1/asistencias/batch    │
│ Eliminación Lógica       │ POST /.../inactivar      │ POST /api/v1/grupos/{id}/inactivar│
└──────────────────────────┴──────────────────────────┴───────────────────────────────────┘
```

1. **Acciones de Negocio (`POST` con Verbos de Dominio):**
   - Las operaciones con reglas de negocio complejas (auditoría, cambio de estado, validación de titularidad, emisión de alertas) se modelan como acciones semánticas explícitas:
     - `POST /api/v1/sesiones/{id}/abrir` (en lugar de `PUT /sesiones/{id}`)
     - `POST /api/v1/sesiones/{id}/cerrar`
     - `POST /api/v1/reclamos/{id}/aprobar`
     - `POST /api/v1/reclamos/{id}/rechazar`
2. **Soft Delete Obligatorio (Prohibición de `DELETE` Físico):**
   - **Queda estrictamente prohibido el borrado destructivo físico de registros** en base de datos (`DELETE FROM`). 
   - Toda eliminación es una **inactivación lógica** (`estado = 'INACTIVO'`, `vigente = 0`, `fechaInactivacion = UTC`) para preservar la trazabilidad de auditoría requerida para acreditación institucional.
3. **PATCH sobre PUT para Modificaciones Parciales:**
   - Prohibido el uso de `PUT` que requiera enviar el objeto completo (evitando la sobreescritura o borrado accidental de atributos omitidos). Las actualizaciones parciales se realizan mediante `PATCH`.
4. **Operaciones por Lotes (Batch Operations con TVP):**
   - Procesos masivos (como la toma de asistencia a 40 estudiantes o matrícula en bloque) se envían vía `POST` con el lote como JSON que el SP procesa con `OPENJSON` (no se usan TVP) en una única transacción atómica.

### Tupla Canónica en SQL Server
Toda operación transaccional (`INSERT`, `UPDATE`, `SOFT DELETE`) retorna determinísticamente:
```sql
SELECT
    @idCorrelacion           AS idCorrelacion,
    @mensajeUsuarioResultado AS mensajeUsuarioResultado,
    @mensajeTecnicoResultado AS mensajeTecnicoResultado,
    @estadoResultado         AS estadoResultado;
```
* `idCorrelacion` (`UNIQUEIDENTIFIER`): identificador de correlación de la solicitud (trazabilidad distribuida).
* `mensajeUsuarioResultado` (`NVARCHAR`): Mensaje amigable seguro para la interfaz.
* `mensajeTecnicoResultado` (`NVARCHAR`): Detalle técnico interno (`ERROR_MESSAGE()`) para auditoría; nunca expuesto al usuario.
* `estadoResultado` (`BIT`): `1` en éxito, `0` en error o rechazo de validación.
* Los rechazos de negocio también pueden llegar como `THROW 51000` con `DBCODE=<código>` en el mensaje técnico (contrato `DB_BASELINE_CONTRACT.md`).

### Contratos REST de Salida
* **Operación Simple (`ApiDataResponse<T>`):**
  ```json
  {
    "exitoso": true,
    "datos": {
      "idAsistencia": "d3b07384-d113-4f36-980b-226e4e0b5c1e",
      "fechaRegistro": "2026-09-18T08:30:00Z"
    }
  }
  ```

* **Consulta Paginada (`ApiPageResponse<T>`):**
  ```json
  {
    "exitoso": true,
    "elementos": [ ... ],
    "numeroPagina": 1,
    "tamanoPagina": 20,
    "totalElementos": 85,
    "totalPaginas": 5
  }
  ```

### Paginación Estandarizada
Consultas sobre entidades masivas reciben `@numeroPagina` y `@tamanoPagina`:
```sql
OFFSET (@numeroPagina - 1) * @tamanoPagina ROWS
FETCH NEXT @tamanoPagina ROWS ONLY;
```
Los parámetros de entrada de la API son `pagina` y `tamano` (máximo `PAGINACION/TAMANO_MAXIMO`). Acompañada de `COUNT(*) OVER() AS totalRegistros` (el backend lo mapea a `totalElementos`) y guardas de filtro `(@filtro IS NULL OR columna = @filtro)`.

---

## 4. Servicios Externos: Secretos, Parámetros y Mensajes

```text
               ┌───────────────────────────────┐
               │    CAPA DE APLICACIÓN         │
               │   (Puertos Secundarios)       │
               └───────┬───────────────┬───────┘
                       │               │
        ┌──────────────┴────┐    ┌─────┴────────────────┐
        ▼                   ▼    ▼                      ▼
  SecretVaultPort   ParameterCatalogPort      MessageCatalogPort
        │                   │                           │
        ▼                   ▼                           ▼
 ┌──────────────┐   ┌───────────────────────────────────────────┐
 │ Azure Key    │   │         Azure App Configuration           │
 │    Vault     │   │   (Almacén: 'appcs-asist-dev-29183')      │
 │  (Secretos)  │   │  • Parámetros: 'GRUPO.CLAVE'              │
 └──────────────┘   │  • Mensajes:   'MSG_<CODIGO>'             │
                    └───────────────────────────────────────────┘
```

* **Secretos (`SecretVaultPort`):** Credenciales seguras administradas en Azure Key Vault (`kv-asist-dev-21245`) con fallback a variables de entorno.
* **Parámetros (`ParameterCatalogPort`):** Claves dinámicas de negocio. El nombre depende del proveedor activo (`app.adapters.parameter-catalog.provider`): con `catalogoparametros` la clave es `GRUPO.CLAVE` (separador `.`, p. ej. `RED.PROXIES_CONFIABLES`); con `azure_appconfig` (predeterminado) el adaptador construye `<grupo>:<clave>`. Caché en memoria `ConcurrentHashMap` (Azure usa Caffeine).
* **Mensajes (`MessageCatalogPort`):** Con `messageucolab` el código remoto es `MSG_<SUFIJO>`: se eliminan los caracteres no alfanuméricos, se pasa a mayúsculas y el sufijo admite hasta 10 caracteres (p. ej. `VAL_001` se consulta como `MSG_VAL001`); no hay etiqueta de idioma. Con `azure` (predeterminado) la clave es `messages:user:<CODIGO>` (label `es`) y `messages:technical:<CODIGO>` (sin label). Enums Java son estrictamente fallbacks.

---

## 5. Arquitectura del Frontend (Signals & OnPush)

```text
src/app/
├── core/         # Singleton: Auth (OIDC + PKCE), Realtime SSE, Guards, Interceptores
├── shared/       # Sistema de diseño UCO, componentes dumb, pipes puros y modelos
├── layouts/      # DashboardLayout y PublicLayout
└── features/     # Módulos aislados por rol: admin, dean, coordinator, teacher, student
```

* **Componentes Dumb:** Declaran `changeDetection: ChangeDetectionStrategy.OnPush`, reciben datos vía `input<T>()` y emiten vía `output<T>()`. Cero peticiones HTTP directas.
* **Manejo de Estado:** Signals (`signal`, `computed`, `asReadonly()`) locales en servicios de feature; sin librerías globales pesadas (cero NgRx).
* **Rol Estricto de Presentación (Separación de Preocupaciones):** La SPA no traduce ni clasifica errores forenses; los mensajes informativos y de error son gestionados centralizadamente por el Backend (`message` en `ApiErrorResponse` y los envoltorios con mensaje). El Frontend consume directamente estos mensajes y solo usa textos locales vía `mensajeUi('CODIGO')`.
* **Seguridad Web:** access token Bearer solo en memoria (Authorization Code + PKCE); prohibido guardar tokens en `localStorage` o `sessionStorage`; sanitización estricta (prohibido `bypassSecurityTrustHtml`). Las cookies `HttpOnly` con CSRF son trabajo futuro (TD-110).

---

## 6. Flujo de Autenticación y Seguridad JWT

```text
[ CLIENTE ANGULAR ]                  [ BACKEND API ]                     [ IdP / DB ]
        │                                   │                                    │
        │ 1. Authorization Code + PKCE contra el IdP (Security Baseline)         │
        │ ─────────────────────────────────────────────────────────────────────> │
        │ 2. Retorna access token JWT (solo en memoria)                          │
        │ <───────────────────────────────────────────────────────────────────── │
        │                                                                        │
        │ 5. GET /recurso (Header Authorization: Bearer <token>)                 │
        │ ────────────────────────────────> │ 6. Valida firma y claim sub/roles │
        │                                   │ 7. Invoca SP con Scope/Rol         │
        │                                   │ ─────────────────────────────────> │
```

---

## 7. Integridad Innegociable de Pruebas

> [!CAUTION]
> ### 🛑 REGLA FUNDAMENTAL DE CALIDAD
> **Queda estrictamente prohibido alterar, rebajar o relajar los tests automatizados para forzarlos a pasar cuando fallan.**
> - Ante un fallo, se debe investigar y corregir la causa raíz real en el software (Base de Datos, Backend o Frontend).
> - **Solo se permite modificar un test si:** contiene un defecto técnico manifiesto o responde a un cambio contractual formal aprobado.
> - Prohibido alterar mocks, suprimir aserciones o desactivar validaciones.

---

## 8. Estándar Universal de Zona Horaria (Timezone Policy)

Para prevenir inconsistencias horarias entre servidores, clientes web y auditorías:

```text
┌───────────────────────────┐      ISO-8601 (UTC-0)       ┌───────────────────────────┐
│     SQL Server 2022+      │ ◄─────────────────────────► │  Backend (Spring Boot 4)  │
│  SYSUTCDATETIME() / UTC   │                             │ Instant / OffsetDateTime  │
└───────────────────────────┘                             └─────────────┬─────────────┘
                                                                        │ ISO-8601 (UTC)
                                                                        ▼
                                                          ┌───────────────────────────┐
                                                          │     Frontend Angular      │
                                                          │   Transformación a Local  │
                                                          │   ('America/Bogota' UTC-5)│
                                                          └───────────────────────────┘
```

1. **Persistencia y Backend (UTC-0 Estricto):**
   - Base de Datos almacena marcas temporales (`fechaCreacion`, `fechaModificacion`, `fechaSesion`) en **UTC** mediante tipos `DATETIME2` o `DATETIMEOFFSET` empleando `SYSUTCDATETIME()`.
   - Backend serializa todas las fechas en formato ISO-8601 con sufijo `Z` (ej. `2026-09-18T13:30:00Z`).
2. **Presentación en Frontend (Hora Institucional `America/Bogota`):**
   - Decisión del equipo del 2026-12-10: las fechas y horas de sesiones, festivos, plazos y correos se interpretan y se muestran **siempre en `America/Bogota`** (UTC-5), nunca en la zona horaria del navegador. La BD y la API siguen en UTC.
   - El cliente Angular convierte de UTC a `America/Bogota` al renderizar, con la zona indicada de forma explícita (por ejemplo `{{ fecha | date:'shortTime':'America/Bogota' }}` o `Intl.DateTimeFormat` con `timeZone: 'America/Bogota'`); no debe depender de la zona del equipo del usuario. El código del frontend se está ajustando a esta regla en un paquete aparte; la regla ya está vigente.

---

## 9. Arquitectura Cloud-Native y Principios 12-Factor App

El ecosistema adopta los principios rectores de aplicaciones nativas en la nube:

1. **Servicios 100% Stateless (Sin Estado de Sesión en Servidor):**
   - El backend Spring Boot no almacena sesiones HTTP en memoria (`SessionCreationPolicy.STATELESS`).
   - La identidad y permisos viajan en cada solicitud mediante el token JWT firmado por el proveedor de identidad (Security Baseline).
   - Cualquier réplica o contenedor puede atender cualquier petición sin necesidad de balanceo con afinidad (*sticky sessions*), permitiendo escalabilidad elástica inmediata.
2. **Configuración y Secretos Externa (Factor III):**
   - Separación estricta entre código y configuración. Variables inyectadas por entorno, Azure App Configuration y Azure Key Vault.
3. **Logs como Streams de Eventos (Factor XI):**
   - Los servicios escriben sus logs estructurados en JSON (formato `Logstash JSONL`) por `stdout` por defecto. De forma opcional también los escriben en un archivo definido por `ASISTENCIAS_UCO_LOG_FILE`; los perfiles `local` y `dev` lo activan para que Alloy recolecte ese archivo. La exportación de logs por OTLP está desactivada (OTLP queda para métricas y trazas).
4. **Paridad Desarrollo/Producción (Factor X):**
   - Uso idéntico de contenedores Docker para SQL Server en ambientes locales y productivos.

---

## 10. Cobertura de Calidad (>= 80%) e Infraestructura como Código (IaC)

1. **Quality Gate de Pruebas Unitarias y Cobertura:**
   - Cobertura mínima obligatoria en pruebas de interactores y validadores del Backend: **>= 80%**.
   - Cobertura estricta en el subsistema de tiempo real Frontend: **LINE >= 90%** y **BRANCH >= 80%** (`npm run coverage:realtime:check`).
   - Pruebas E2E automatizadas para los 5 roles jerárquicos ejecutadas vía `scripts/general/tests/test_all_hus.ps1`.
2. **Infraestructura como Código (IaC):**
   - Aprovisionamiento declarativo y versionado de contenedores mediante `docker-compose.yml`.
   - Compilación e inicialización determinística del esquema relacional y datos limpios con scripts de automatización idempotentes (`deploy_schema.ps1` del repo de BD y `infra.ps1 stack up` / `datos-prueba cargar`).

---

## Documentos Relacionados
* [Documentación técnica navegable](../sitio/index.html) - Mapa general de navegación (servir con un servidor estático).
* [Puertos y versiones del laboratorio](../../stack/README.md) - Tabla única de componentes.
* [Arquitectura SSE Real-Time](./realtime-sse-architecture.md) - Especificación del canal push reactivo.
* [Guía Operativa y Reglas de Construcción (`AGENTS.md`)](file:///c:/Proyectos/GestionAsistencia/AGENTS.md) - Restricciones técnicas y pirámide de pruebas (raíz del workspace).
* [Guía de Seguridad](../hardening/GUIA_SEGURIDAD.md) - Security Baseline, contingencia `legacy` y usuarios de prueba (lista en `USUARIOS.md` del repo de BD).
