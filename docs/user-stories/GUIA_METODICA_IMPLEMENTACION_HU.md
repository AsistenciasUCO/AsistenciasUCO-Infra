# 📘 Guía Metodológica Maestra: Implementación de Historias de Usuario
> **Ecosistema:** Sistema de Gestión de Asistencia UCO  
> **Ámbito:** Base de Datos (SQL Server), Backend (Spring Boot) y Frontend (Angular / Signals); versiones en `pom.xml` y `package.json`  
> **Versión:** 2.2.0 (revisión 2026-12-10) — Conforme a `CONSTITUTION.md` y `AGENTS.md`

---

## 🧭 1. Principios Rectores Inviolables

Todo agente de IA, desarrollador o equipo técnico debe someter su trabajo a estas 5 leyes fundamentales:

1. **Spec-Driven Development (SDD) & Contract-First:** Ninguna línea de código se escribe sin un contrato formal previo (OpenAPI, firma de SP T-SQL, DTOs de salida y eventos SSE) debidamente validado y congelado con su hash SHA-256.
2. **Clean Architecture & Puertos y Adaptadores:** El núcleo de negocio (Domain y Application) es agnóstico a frameworks, bases de datos y librerías externas. Los controladores HTTP consumen `PrimaryPorts`; la persistencia y servicios externos implementan `SecondaryPorts`.
3. **Inviolabilidad de las Pruebas (Zero Test Tampering):** **ESTRICTAMENTE PROHIBIDO** relajar, modificar o comentar tests para hacerlos pasar. El implementador corrige el código de producción, nunca las aserciones de prueba.
4. **Reactividad Nativa y Prohibición Estricta de Polling:** Se prohíbe simular reactividad con `setInterval` o peticiones HTTP periódicas. La reactividad se implementa mediante **Server-Sent Events (SSE)** en el backend y **Angular Signals** (`signal`, `computed`, `effect`) en el frontend.
5. **Pre-Flight Check Obligatorio:** Antes de cerrar cualquier tarea, es mandatorio ejecutar:
   ```powershell
   .\AsistenciasUCO-Infra\infra.ps1 verify
   ```
   *(Verifica escaneo de secretos y paridad estricta de contratos WORM con cero drift).*

---

## 🔄 2. El Ciclo de Vida TDD en 6 Fases Obligatorias

Toda Historia de Usuario sigue de forma secuencial e irreversible estas 6 etapas:

```text
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│ 01. PLAN     │ ──> │ 02. CONTRACT │ ──> │ 03. TEST RED │
└──────────────┘     └──────────────┘     └──────────────┘
                                                 │
                                                 ▼
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│ 06. CLOSURE  │ <── │ 05. AUDIT    │ <── │ 04. IMPL     │
└──────────────┘     └──────────────┘     │   (GREEN)    │
                                          └──────────────┘
```

### Fase 01: Planificación y Definition of Ready (DoR)
- **Actividades:**
  1. Extraer del catálogo (`docs/user-stories/HU-CATALOG.md`) el rol de negocio, ruta del frontend y alcance.
  2. Verificar dependencias de dominio previas (ej. ¿Existe la Facultad antes de registrar el Decano?).
  3. Formular la clase de cambio, riesgos de concurrencia y estrategia de rollback.
  4. Si faltan datos de negocio, declarar `NOT_READY` y solicitar aclaración antes de tocar código.

### Fase 02: Congelamiento de Contratos
- **Actividades:**
  1. **Base de Datos:** Definir firma del Stored Procedure público (`usp_*`) con parámetros de entrada, salida y tipos SQL exactos.
  2. **Backend API:** Definir la ruta REST, método HTTP, DTOs de solicitud (`*Request`), DTOs de respuesta (`ApiDataResponse<T>` / `ApiPageResponse<T>`) y códigos de error en OpenAPI.
  3. **Eventos Realtime:** Si la HU notifica cambios en vivo, documentar el tipo de evento en el estándar SSE.
  4. Congelar y asegurar que no altere contratos WORM congelados preexistentes.

### Fase 03: Pruebas en Rojo (Test RED)
- **Actividades:**
  1. **SQL Server:** Redactar los escenarios de prueba en `test_suite.sql` o archivo específico en `test/` (el gate es `test_summary.ps1`, `DB GATE PASS`) (Happy Path, Datos Nulos, Clave Duplicada, Permisos). Al ejecutarse, deben fallar por ausencia del SP.
  2. **Backend:** Escribir tests unitarios con JUnit 5 y Mockito para el Interactor / Use Case y el Controller. Deben fallar en rojo.
  3. **Frontend:** Escribir pruebas en Vitest (API `vi.fn`, `vi.spyOn`) para el componente y servicio (`*.spec.ts`).

### Fase 04: Implementación en Verde (Implement GREEN)
- **Actividades en orden ascendente estricto:**
  1. **Capa DB:** Crear o modificar tablas (si aplica con script idempotente) y redactar el Stored Procedure en `schema/stored-procedures/`. Antes de tocar la BD, leer las skills de BD (`GestioAsistenciaDB/.agents/skills/`). Ejecutar `.\AsistenciasUCO-Infra\infra.ps1 db-deploy` y verificar el gate de BD (`infra.ps1 db-test`) en verde.
  2. **Capa Backend:** Implementar DTOs, Mappers, Primary Port, Use Case, Secondary Port, adaptador de persistencia JPA (`*JpaRepository`), Controller REST y provisioning de la cuenta en el proveedor de identidad (`IdentityProviderPort`) si la entidad crea un usuario institucional. Ejecutar `.\mvnw.cmd test`.
  3. **Capa Frontend:** Implementar la interfaz en Angular con Standalone Components, Signals, formularios reactivos con validación instantánea y los tokens UCO del sistema de diseño. Ejecutar `npm run test:ci` y `npm run build`.

### Fase 05: Auditoría y Quality Gates (Audit)
- **Actividades:**
  1. Verificar cumplimiento de Clean Architecture (ArchUnit tests pasando al 100%).
  2. Comprobar que no hay fuga de secretos en logs ni archivos temporales.
  3. Verificar que no exista código quemado (hardcoding) de GUIDs, textos fijos o estados.
  4. Revisar que los logs estructurados incluyan `correlationId`, `traceId` y `service`.

### Fase 06: Cierre y Actualización de Línea Base (Closure)
- **Actividades:**
  1. Actualizar el estado de la HU en `docs/user-stories/HU-CATALOG.md` a `[CERTIFICADA]` (o `[DESCARTADA]` / `[PENDIENTE]` según corresponda).
  1b. Si el trabajo cambió una regla, actualizar su fuente única y las skills que la citan (ver `SOURCE_OF_TRUTH.md`).
  2. Ejecutar el Pre-Flight Check de infraestructura: `.\AsistenciasUCO-Infra\infra.ps1 verify`.
  3. Registrar deudas técnicas resueltas o pendientes.

---

## 🛠️ 3. Reglas Técnicas de Construcción por Capa

### 3.1 Base de Datos (SQL Server 2022+)
- **Transaccionalidad Atómica:** Obligatorio `SET XACT_ABORT ON;`, `SET NOCOUNT ON;`, y manejo explícito de transacciones con la plantilla oficial de dos variantes (transacción propia o savepoint) descrita en `CONSTITUTION.md` 2.02. Resumen:
  ```sql
  BEGIN TRY
      IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @transaccionPropia = 1; END
      ELSE BEGIN SAVE TRANSACTION sp_<nombre>; SET @savepointCreado = 1; END
      -- Validaciones y mutaciones
      -- COMMIT solo si la transacción es propia
  END TRY
  BEGIN CATCH
      -- propia: IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
      -- savepoint: ROLLBACK TRANSACTION sp_<nombre> si XACT_STATE() = 1; THROW si quedó condenada (-1)
  END CATCH
  ```
- **Modularidad:** El SP público (`usp_<accion>_<entidad>`) es el orquestador transaccional. Cálculos complejos o validaciones atómicas se delegan a funciones (`ufn_*`) o SPs internos (`usp_*_interno`). **Prohibidos SPs monolíticos**.
- **Cero Datos Quemados (No Hardcoding):** Resolver siempre los estados contra las tablas de catálogo (`Estado*`, `Catalogo*`, etc.) o recibirlos como parámetro tipado.
- **Parámetros Nullable:** Evaluar siempre `@parametro IS NULL`, jamás comparar contra cadenas de ceros `'00000000-0000-0000-0000-000000000000'`.
- **Salida Estándar:** Todo SP de mutación retorna la tupla (`idCorrelacion`, `mensajeUsuarioResultado`, `mensajeTecnicoResultado`, `estadoResultado`); los rechazos de negocio pueden llegar como `THROW 51000` con `DBCODE=`.

### 3.2 Backend (Spring Boot)
- **Estructura de Paquetes Hexagonal:**
  ```text
  co.edu.uco.asistenciasuco.
  ├── application/
  │   ├── features/<modulo>/<feature>/
  │   │   ├── primaryports/interactor/     # Interactor público
  │   │   ├── primaryports/dto/            # DTOs de entrada y salida del puerto
  │   │   ├── usecase/                     # Lógica de aplicación
  │   │   └── usecase/domain/              # Entidades y reglas de dominio
  │   └── secondaryports/
  │       ├── repository/                  # Interfaces de persistencia
  │       └── identity/                    # Interfaces de IAM (IdentityProviderPort)
  └── infrastructure/
      ├── adapter/primary/controller/      # Controladores REST (@RestController)
      └── adapter/secondary/repository/    # Adaptadores de persistencia JPA (*JpaRepository)
  ```
- **Aprovisionamiento IAM (Security Baseline):** Si la entidad representa un usuario (Decano, Coordinador, Docente, Estudiante), invocar obligatoriamente `identityProviderPort.crearCuenta(...)` tras la confirmación en DB para emitir credenciales y asignar el rol de cliente correspondiente (`DECANO`, `COORDINADOR`, `DOCENTE`, `ESTUDIANTE`).
- **Mapeo de Errores Tipados:** Usar las excepciones de negocio existentes (`ConflictException`, `ResourceNotFoundException`, `ValidationException`, `ForbiddenException`) para que `GlobalExceptionHandler` genere el código HTTP y mensaje catalogado correspondiente.

### 3.3 Frontend (Angular / Signals / Tailwind)
- **Reactividad con Signals:**
  - El estado local y global se maneja con `signal<T>()`, `computed()` y `effect()`.
  - Configurar obligatoriamente `changeDetection: ChangeDetectionStrategy.OnPush` en todos los componentes.
  - Prohibido sondear la red con `setInterval` o timers de refresco recurrente; los relojes locales sin llamadas de red están permitidos.
- **Formularios y UX:**
  - Validación instantánea al escribir con retroalimentación visual clara.
  - Consumo tipado estricto de `ApiDataResponse<T>` y `ApiPageResponse<T>`. Cero uso de `any`.
  - Diseños basados en Bento Grids y Maestro-Detalle utilizando los tokens UCO del sistema de diseño.

---

## 📋 4. Checklist Rápido de Verificación para el Agente

Antes de dar por finalizada la implementación de una HU, marca cada casilla:
- [ ] ¿El SP en SQL Server tiene control transaccional atómico y rollback seguro?
- [ ] ¿El gate de BD (`test_summary.ps1`) termina en `DB GATE PASS`?
- [ ] ¿El Backend implementa la separación limpia de puertos y adaptadores?
- [ ] ¿Si registra un usuario, se sincronizó su identidad y rol en el proveedor de identidad (Security Baseline)?
- [ ] ¿Se ejecutan los tests de Backend con `.\mvnw.cmd test` sin errores?
- [ ] ¿El Frontend compila limpiamente (`npm run build`) con cero advertencias críticas?
- [ ] ¿Las pruebas de Frontend pasan con `npm run test:ci`?
- [ ] ¿Se ejecutó `.\AsistenciasUCO-Infra\infra.ps1 verify` con resultado `[PASS]`?
- [ ] ¿Se actualizó el estado en `docs/user-stories/HU-CATALOG.md`?
- [ ] ¿Se leyeron las skills de BD antes de modificar la BD y se actualizó la fuente única de cada regla cambiada?

---

## 🧠 5. Lecciones Aprendidas y Antipatrones Evitados (Best Practices Clave)

A partir de la experiencia en la implementación integral de HUs jerárquicas (caso canónico `HU116: Alta de Facultad` y `HU117-B: Aprovisionamiento de Decano`), todo agente y desarrollador debe interiorizar las siguientes directrices operativas:

### 5.1 Precedencia Relacional y Prevención de Candados Circulares (Foreign Keys NOT NULL)
- **Análisis de Dependencias en DoR:** Antes de redactar contratos o código, verificar el esquema relacional físico (`dbo.<Entidad>`). Si la tabla de destino posee una Foreign Key obligatoria (`NOT NULL`, ej. `Facultad.decano NOT NULL`), la entidad de referencia (`Decano`) **DEBE ser aprovisionada antes** en la hoja de ruta (`HOJA_DE_RUTA_JERARQUIA_ROLES.md`).
- **Prohibición Estricta de UUIDs Vacíos ("00000000-0000-0000-0000-000000000000"):** Jamás recurrir a UUIDs falsos o valores por defecto para eludir una FK. La regla constitucional exige evaluar `IS NULL` y forzar que el identificador sea provisto explícitamente desde una entidad real preexistente.

### 5.2 Desacoplamiento de Contratos: DTOs de Backend vs. Modelos de Frontend
- **Paridad de Propiedades:** Los contratos del backend (`*DTO`) pueden exponer nombres compactos o canónicos (ej: `nombreCompleto`, `numeroIdentificacion`, `estaActivoDecano`). No asumir que coinciden ciegamente con interfaces mock del frontend (`nombres`, `apellidos`, `correo`).
- **Normalización en Servicios del Cliente:** En el Frontend, los métodos de consulta (`*Service`) deben mapear y normalizar las respuestas del API hacia el modelo de UI (`DecanoItem`), extrayendo nombres/apellidos si vienen consolidados y tolerando campos opcionales sin generar cadenas vacías ni antipatrones visuales (como ` ()`).
- **Plantillas con Fallbacks Seguros:** Toda interpolación en vistas HTML debe contemplar alternativas elegantes:
  ```html
  {{ dec.nombreCompleto || (dec.nombres + ' ' + dec.apellidos).trim() }} (CC {{ dec.numeroIdentificacion }})
  ```

### 5.3 Deduplicación Determinista en Catálogos del Cliente
- **Vistas con Joins Múltiples:** Las vistas relacionales (`uv_*`) a menudo enlazan entidades principales con tablas de asignación (ej. `uv_decano` cruzando `Decano` con `Facultad`). Si una autoridad tiene múltiples facultades asignadas o registros históricos, la consulta devolverá múltiples filas para el mismo sujeto.
- **Deduplicación por `id`:** Todo selector o dropdown que consuma catálogos institucionales debe procesar la lista usando un `Map<string, T>` por `item.id` antes de emitir la señal (`signal<T[]>`), garantizando que cada profesional o entidad aparezca una sola vez en pantalla.

### 5.4 Registro Explícito de Dependencias en Clean Architecture (Spring Boot)
- **POJOs Puros sin Inyección Mágica:** Los casos de uso (`*UseCaseImpl`) e interactors (`*Interactor`) son clases puras de Java en la capa de aplicación y no deben llevar anotaciones `@Service` ni `@Component`.
- **Wiring Centralizado:** Cada nuevo caso de uso debe ser cableado explícitamente como `@Bean` en su clase de configuración de infraestructura (`*WiringConfiguration.java`). De omitirse, el contenedor de inversión de control fallará al arrancar el API.

### 5.5 Higiene de Procesos Locales y Puertos de Red
- **Detección Preventiva de Conflictos:** Antes de iniciar scripts de orquestación local (`infra.ps1 stack up`), comprobar el estado de los puertos críticos (tabla única en `stack/README.md`) para evitar excepciones `EADDRINUSE` o procesos huérfanos que impidan desplegar nuevas versiones de los artefactos.

