# 📝 Desglose de Tareas de Implementación: [Nombre de la Funcionalidad]

> **Documento:** `docs/specs/_template/tasks.md`  
> **Especificación:** [`spec.md`](spec.md) | **Plan Técnico:** [`plan.md`](plan.md)  
> **Estado:** `[PENDIENTE]` | `[EN PROGRESO]` | `[COMPLETADA]`

---

## Índice de Contenidos
1. [Flujo de Ejecución por Capas y Etapas](#flujo-de-ejecucin-por-capas-y-etapas-dependencias-secuenciales)
2. [Capa 1: Capa de Base de Datos (GestioAsistenciaDB)](#capa-1-capa-de-base-de-datos-gestioasistenciadb)
3. [Capa 2: Capa de Backend (GestioAsistenciaBackend)](#capa-2-capa-de-backend-gestioasistenciabackend)
4. [Capa 3: Capa de Frontend (GestioAsistenciaFrontend)](#capa-3-capa-de-frontend-gestioasistenciafrontend)
5. [Etapa 4: Pruebas y Quality Gates](#etapa-4-pruebas-y-quality-gates-anti-malas-prcticas)
6. [Etapa 5: Trazabilidad, Catálogo y Cierre](#etapa-5-trazabilidad-catlogo-y-cierre)
7. [Documentos Relacionados](#documentos-relacionados)

---

## Flujo de Ejecución por Capas y Etapas (Dependencias Secuenciales)

```text
Capa 1: Base de Datos ──► Capa 2: Backend ──► Capa 3: Frontend ──► Etapa 4: Pruebas ──► Etapa 5: Cierre
```

---

## Capa 1: Capa de Base de Datos (`GestioAsistenciaDB`)
*Prerrequisito: Revisar esquema DDL y restricciones en `GestioAsistenciaDB/schema/`.*

- [ ] **T-1.01 [DDL]:** Verificar o crear tablas y llaves foráneas requeridas en `schema/tables/`.
- [ ] **T-1.02 [SP y Modularidad]:** Crear o actualizar el Stored Procedure `usp_[accion]_[entidad].sql` en `schema/stored-procedures/`:
  - [ ] Cabecera con `SET XACT_ABORT ON;` y `SET NOCOUNT ON;`.
  - [ ] Control transaccional explícito `BEGIN TRANSACTION ... COMMIT TRANSACTION`.
  - [ ] Captura en `BEGIN CATCH` con la plantilla oficial (transacción propia: `IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;`; savepoint: `ROLLBACK TRANSACTION <nombre>` con `XACT_STATE() = 1`; ver `CONSTITUTION.md` 2.02).
  - [ ] **Modularidad:** Si existen cálculos complejos o verificaciones atómicas, delegar en `ufn_*` o en SP `usp_*_interno` (cero SPs monolíticos "Dios"). Leer antes las skills de BD.
  - [ ] **Cero Hardcoding:** Resolver estados contra las tablas de catálogo (`Estado*`, `Catalogo*`) y evaluar `@parametro IS NULL` (cero GUIDs quemados).
  - [ ] **Paginación y Filtros (si aplica):** SP `_paginado` con `@numeroPagina`, `@tamanoPagina` (máximo `PAGINACION/TAMANO_MAXIMO`), `OFFSET ... ROWS FETCH NEXT ... ROWS ONLY` y `COUNT(*) OVER() AS totalRegistros`.
  - [ ] Retornar la tupla estándar: `{ idCorrelacion, mensajeUsuarioResultado, mensajeTecnicoResultado, estadoResultado }` (rechazos de negocio: `THROW 51000` con `DBCODE=`).
- [ ] **T-1.03 [Deploy DB]:** Compilar esquema ejecutando `deploy_schema.ps1`.
- [ ] **T-1.04 [Unit Test DB]:** Probar con el gate de BD (`infra.ps1 db-test`, `DB GATE PASS`) confirmando `estadoResultado = 1` en el camino feliz y `@@TRANCOUNT = 0`.

---

## Capa 2: Capa de Backend (`GestioAsistenciaBackend`)
*Prerrequisito: Capa 1 completada exitosamente.*

- [ ] **T-2.01 [DTOs UI-Ready]:** Crear DTOs de solicitud (`Request`) y respuesta (`Response`) preparados para la vista (validaciones `@NotNull`, `@NotBlank`, o `ApiPageResponse<T>` para listados).
- [ ] **T-2.02 [Puerto Secundario]:** Definir la interfaz `[Entidad]RepositoryPort` en `application/secondaryports/`.
- [ ] **T-2.03 [Adaptador Secundario]:** Implementar `[Entidad]JpaRepository` (adaptador de persistencia Spring Data JPA) en `infrastructure/adapter/secondary/repository/`:
  - [ ] Invocar el Stored Procedure (escritura) o leer la vista `uv_*` (lectura); nunca tablas.
  - [ ] Mapear el resultado y lanzar excepciones tipadas (`ResourceNotFoundException`, `ConflictException`, `ValidationException`).
  - [ ] Propagar `CorrelationIdContext.get()` en la llamada al SP.
- [ ] **T-2.04 [Puerto Primario]:** Definir la interfaz `[Accion]InputPort` en `application/primaryports/`.
- [ ] **T-2.05 [Interactor / UseCase]:** Implementar `[Accion]UseCaseImpl` orquestando la llamada al puerto secundario.
- [ ] **T-2.06 [Controlador REST y OpenAPI]:** Crear o actualizar `@RestController` en `infrastructure/adapter/primary/controller/`:
  - [ ] **Regla Inviolable:** Prohibido inyectar `EntityManager`, repositorios o ejecutar SQL en el controlador (respetar flujo Controller -> PrimaryPort -> UseCase -> SecondaryPort -> `*JpaRepository`).
  - [ ] Validar el ámbito del usuario autenticado con `InstitutionalScopePort` (en el caso de uso) y registrar la ruta en `access-catalog.json`.
  - [ ] Reflejar la ruta en el contrato OpenAPI (`openapi-golden-path.yaml`) si pertenece al camino dorado; el backend no publica Swagger por defecto.
  - [ ] Retornar `ResponseEntity<ApiDataResponse<T>>` o `ResponseEntity<ApiPageResponse<T>>`.
- [ ] **T-2.07 [Evento Real-Time]:** Disparar evento reactivo vía `RealtimePublisherPort` (`ReactorRealtimeAdapter`) tras persistir con éxito.
- [ ] **T-2.08 [Compilación Backend]:** Compilar backend con `.\mvnw.cmd compile -DskipTests` (verificar `BUILD SUCCESS`).

---

## Capa 3: Capa de Frontend (`GestioAsistenciaFrontend`)
*Prerrequisito: Capa 2 completada exitosamente.*

- [ ] **T-3.01 [Modelos]:** Definir interfaces TypeScript tipadas en `[modulo].models.ts` (cero uso de `any`, coincidiendo con los DTOs UI-Ready / paginados).
- [ ] **T-3.02 [Servicio API y Seguridad]:** Implementar llamadas HTTP en `[modulo].service.ts` consumiendo `${environment.apiUrl}`:
  - [ ] **Regla de Seguridad:** Cero almacenamiento de JWT en `localStorage` o `sessionStorage` (token Bearer solo en memoria, PKCE).
  - [ ] Manejar 401 y 403 con el interceptor; `withCredentials` y `X-XSRF-TOKEN` solo aplican si la sesión se gobierna por cookies (TD-110).
- [ ] **T-3.03 [Suscripción SSE]:** Integrar escucha reactiva del evento SSE vía `RealtimeService` sin sondear la red (`setInterval` con HTTP recurrente está prohibido).
- [ ] **T-3.04 [Componente UI Moderno]:** Desarrollar o actualizar vista Standalone en `src/app/features/[rol]/`:
  - [ ] Declarar obligatoriamente `changeDetection: ChangeDetectionStrategy.OnPush`.
  - [ ] Utilizar Signals `input<T>()`, `output<T>()` y `model<T>()` (PROHIBIDO `@Input()` y `@Output()`).
  - [ ] En tablas/listados: usar `app-tabla-datos` con paginación de servidor (`pagina`/`tamano`).
  - [ ] Cero uso de `bypassSecurityTrustHtml` (usar componentes tipados para iconos SVG).
  - [ ] Administrar estado local con Angular Signals (`signal`, `computed`).
  - [ ] Implementar el diseño institucional con los tokens UCO del sistema de diseño (Tailwind CSS).
  - [ ] Mostrar estados de carga (`loading`), estados vacíos y feedback visual con Toasts; los textos locales solo vía `mensajeUi('CODIGO')`.
- [ ] **T-3.05 [Compilación Frontend]:** Compilar frontend con `npm run build` (verificar **0 errores** de compilación).

---

## Etapa 4: Pruebas y Quality Gates Anti-Malas Prácticas
*Prerrequisito: Capas 1, 2 y 3 completadas.*

- [ ] **T-4.01 [Checklist Anti-Malas Prácticas]:**
  - [ ] Base de Datos: SP con `SET XACT_ABORT ON;`, transaccionalidad atómica, sin SPs monolíticos y cero datos quemados.
  - [ ] Backend: Controlador desacoplado de la persistencia, DTOs UI-Ready y validación de `InstitutionalScopePort`.
  - [ ] Frontend: Componentes con `OnPush`, señales `input()`/`output()`, cero `localStorage` para tokens y cero `bypassSecurityTrustHtml`.
- [ ] **T-4.02 [Tests Backend]:** Ejecutar pruebas unitarias y de arquitectura: `.\mvnw.cmd test`.
- [ ] **T-4.03 [Tests Frontend]:** Ejecutar suite Vitest CI: `npm run test:ci`.
- [ ] **T-4.04 [Quality Gate Real-Time]:** Verificar umbral de cobertura realtime: `npm run coverage:realtime:check`.
- [ ] **T-4.05 [Prueba E2E HU]:** Ejecutar suite E2E de Historias de Usuario: `.\AsistenciasUCO-Infra\scripts\tests\test_all_hus.ps1` (o `.\infra.ps1 test-e2e`).

---

## Etapa 5: Trazabilidad, Catálogo y Cierre
*Prerrequisito: Etapa 4 aprobada con 100% de éxito.*

- [ ] **T-5.01 [Commits Atómicos]:** Realizar commits independientes por capa siguiendo **Conventional Commits**:
  - `feat(db/sp): ... Refs: HUXXX`
  - `feat(backend/adapter): ... Refs: HUXXX`
  - `feat(frontend/[rol]): ... Refs: HUXXX`
- [ ] **T-5.02 [Actualizar Catálogo]:** Actualizar el estado de la HU (`[CERTIFICADA]`, `[DESCARTADA]` o `[PENDIENTE]`) en [HU-CATALOG.md](../../user-stories/HU-CATALOG.md).
- [ ] **T-5.03 [Actualizar Spec]:** Cambiar estado de `spec.md`, `plan.md` y `tasks.md` a `[COMPLETADA]`.

---

## Documentos Relacionados
- [Especificación Funcional (spec.md)](spec.md)
- [Plan Técnico de Arquitectura (plan.md)](plan.md)
- [Catálogo Maestro de Historias de Usuario](../../user-stories/HU-CATALOG.md)
- [Arquitectura Integral](../../architecture/arquitectura-integral.md)
