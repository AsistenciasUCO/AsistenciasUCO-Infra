# ⚡ HARDENING QUICK GUIDE — Guía Rápida de Operación y Orientación
> **Ecosistema:** Sistema de Gestión de Asistencia UCO  
> **Destinatarios:** Desarrolladores Full-Stack, Ingenieros DevOps, Agentes de IA autónomos.  
> **Objetivo:** Cheat Sheet operativa directa al grano para entender y aplicar el modelo de *hardening* en menos de 2 minutos.  
> **Versión:** 2.2.0 (revisión documental 2026-12-10)

---

## 🧭 1. Resumen Ejecutivo: ¿Qué está Permitido y qué está Bloqueado?

| Capa / Dimensión | 🟢 PERMITIDO / OBLIGATORIO | 🛑 ESTRICTAMENTE PROHIBIDO |
| :--- | :--- | :--- |
| **Base de Datos** | • Conexión de App como `app_asistencias_user` (rol `rol_asistencias_runtime`)<br>• Invocar Stored Procedures transaccionales (`EXEC usp_*`)<br>• Consultar Vistas optimizadas (`SELECT FROM uv_*`)<br>• Transacciones con `SET XACT_ABORT ON;` | • Escritura directa en tablas (`INSERT`, `UPDATE`, `DELETE`)<br>• Procedimientos Dios monolíticos<br>• Datos quemados (GUIDs o estados hardcodeados)<br>• Sentencias SQL inline desde controladores REST |
| **Red & Puertos** | • Bind exclusivo a interfaces loopback `127.0.0.1`<br>• Conexión directa desde IDE al host en modo dev<br>• Laboratorio por secciones (`infra.ps1 stack up <escenario>`) | • Bind abierto `0.0.0.0` expuesto en redes Wi-Fi públicas<br>• Levantar todos los servicios innecesarios saturando la RAM host |
| **Contratos WORM** | • Contratos inmutables versionados con `.sha256`<br>• Paridad absoluta (cero drift) entre repositorios<br>• Respuestas encapsuladas en `ApiDataResponse` / `ApiPageResponse` | • Modificar contratos sin recalcular hashes ni conciliar pares<br>• Contract drift entre Backend, DB y Frontend |
| **Seguridad & Secretos**| • Configuración vía `.env` local (ignorado en git)<br>• Gestión de secretos vía Azure Key Vault / App Configuration<br>• Claims estándar JWT (`idUsuario`, `sub`, `roles`)<br>• Access token solo en memoria (PKCE) | • Commits con contraseñas, tokens JWT o connection strings<br>• Uso de credenciales `sa` en entornos de ejecución de aplicación |
| **Reactividad** | • Server-Sent Events (SSE) en `/api/v1/realtime/stream`<br>• Reactividad en cliente gobernada por Angular Signals | • Sondeo periódico de la red (HTTP recurrente con `setInterval` o timers cada 3 o 5s); los relojes locales sin red están permitidos |
| **Almacenamiento (MinIO & ClamAV)** | • S3 API en loopback `127.0.0.1:9000`<br>• Backend como único intermediario de carga/descarga<br>• Política de menor privilegio en `asistencias-soportes/soportes/*`<br>• Credenciales técnicas (`MINIO_ACCESS_KEY` / `MINIO_SECRET_KEY`)<br>• Escaneo antivirus obligatorio (ClamAV daemon `127.0.0.1:3310` vía `INSTREAM`)<br>• Backend stateless (sin archivos locales ni BLOBs en BD) | • Habilitar consola web (`MINIO_BROWSER=off` obligatorio)<br>• Acceso directo o presigned URLs a Angular (`FORBIDDEN`)<br>• Guardar archivos en disco local de backend o BLOBs SQL<br>• Uso de credenciales root en la aplicación<br>• Creación/eliminación de buckets en tiempo de ejecución<br>• Acceso anónimo a objetos |

---

## 🛠️ 2. Flujos de Trabajo Cotidianos (Cheat Sheet)

### 2.1 "¿Qué comando ejecuto al iniciar mi jornada o tras clonar el repo?"
```powershell
# Levantar el laboratorio por secciones (BD + Seguridad del equipo + backend y frontend en contenedores)
.\AsistenciasUCO-Infra\infra.ps1 stack up basico
.\AsistenciasUCO-Infra\infra.ps1 datos-prueba cargar -Yes     # BD desde cero con datos variados (lista en USUARIOS.md)

# Verificar que los puertos y contenedores estén activos
.\AsistenciasUCO-Infra\infra.ps1 stack status
```
Puertos y versiones: tabla única en [`stack/README.md`](../../stack/README.md). Guía completa: [`PRUEBAS_LOCALES.md`](../runbooks/PRUEBAS_LOCALES.md).

### 2.2 "¿Qué comando corro si agregué o modifiqué un Stored Procedure o Vista en DB?"
```powershell
# BD nueva (sin datos): desplegar el esquema completo en el contenedor de SQL Server
.\AsistenciasUCO-Infra\infra.ps1 db-deploy

# BD con datos: primero las migraciones (repo de BD), después deploy_schema
#   migrar.ps1 -Modo Estado  ->  -Modo Detectar  ->  -Modo Baseline -SoloDetectadas  ->  -Modo Aplicar
# En el laboratorio, 'datos-prueba cargar -Yes' ya respeta ese orden (TD-081).

# Gate de pruebas de BD (debe terminar en DB GATE PASS; ejecutar test_suite.sql solo sobre un respaldo no basta)
.\AsistenciasUCO-Infra\infra.ps1 db-test
```
> [!IMPORTANT]
> Antes de modificar la BD, lee las skills de BD (`GestioAsistenciaDB/.agents/skills/` y su `excepciones-skills-bd.md`). Si el objeto forma parte del manifiesto congelado de Base de Datos (`DB_DEVELOP_FREEZE_ADDENDUM.md`), verifica que su firma SHA-256 no genere conflicto corriendo `.\AsistenciasUCO-Infra\infra.ps1 verify-contracts`.

### 2.3 "¿Qué hago si el Backend me arroja error `The EXECUTE/SELECT permission was denied on object...`?"
1. **Causa:** El backend conecta bajo el usuario de mínimo privilegio `app_asistencias_user`, miembro de `rol_asistencias_runtime`.
2. **Solución:** Si creaste una nueva tabla, recuerda que la aplicación **NUNCA** debe acceder a tablas físicas. Debe existir un Stored Procedure orquestador (`usp_*`) o una Vista autorizada (`uv_*`).
3. Los permisos se conceden **por objeto**: un SP o vista nuevo necesita su `GRANT EXECUTE` / `GRANT SELECT` en `GestioAsistenciaDB/schema/security/rol_asistencias_runtime.sql` (inventario de SP públicos). Después vuelve a desplegar el esquema:
   ```powershell
   .\AsistenciasUCO-Infra\infra.ps1 db-deploy
   ```
   Un 403 (no un error de SQL) en un endpoint nuevo es del PDP, no de la BD: ver `PRUEBAS_LOCALES.md` (`provision_asistencias.py verify`).

### 2.4 "¿Cómo obtengo un JWT Bearer válido para probar endpoints?"
El IAM vigente es Security Baseline (Authorization Code + PKCE). El token se obtiene con el script de pruebas:
```powershell
. .\AsistenciasUCO-Infra\scripts\tests\Get-SpaToken.ps1     # define Get-SpaToken -Username -Password -Issuer -ClientId -RedirectUri
$t = Get-SpaToken -Username uco-docente -Password $env:E2E_PASSWORD -Issuer http://keycloak.localhost:19090/realms/security-baseline -ClientId asistencias-uco-spa -RedirectUri http://localhost:4200/
```
El token se usa en el header `Authorization: Bearer <TOKEN>` (el access token dura 5 minutos). El backend no publica Swagger por defecto; el contrato está en `openapi-golden-path.yaml` y `access-catalog.json`.
Los comandos `infra.ps1 kc-token`, `kc-diagnose`, `kc-bootstrap` y `kc-seed` son del Keycloak propio de contingencia (modo `legacy`, `:8081`).

### 2.5 "¿Cómo valido mi rama antes de hacer un commit o Pull Request (Pre-Flight Check)?"
```powershell
# Ejecuta en secuencia escaneo de secretos + paridad de contratos WORM + rutas por rol + términos retirados en la documentación
.\AsistenciasUCO-Infra\infra.ps1 verify
```
Si el resultado es `[PASS]`, tu rama está certificada para commit.

### 2.6 "¿Cómo inicio y valido el almacenamiento de objetos (MinIO & ClamAV)?"
```powershell
# Iniciar servicios de almacenamiento (MinIO S3 API + ClamAV daemon)
.\AsistenciasUCO-Infra\infra.ps1 storage-up

# Validar salud y politicas de menor privilegio S3
.\AsistenciasUCO-Infra\infra.ps1 storage-test

# Detener contenedores de almacenamiento
.\AsistenciasUCO-Infra\infra.ps1 storage-down
```
> [!IMPORTANT]
> Recuerda que `FRONTEND_DIRECT_STORAGE_ACCESS: FORBIDDEN`: el Frontend Angular **nunca** accede a MinIO ni recibe presigned URLs; el Backend Spring Boot media todas las operaciones de carga/descarga y ClamAV escanea los archivos en memoria antes de la persistencia S3.

### 2.7 "¿Cómo reinicio la BD al estado base de pruebas ampliado (o vuelvo a una foto)?"
```powershell
# Foto del estado actual (no detiene nada; deja /var/opt/mssql/backup/gestionasistenciadb_QA_<fecha>.bak)
.\AsistenciasUCO-Infra\infra.ps1 db-reset-qa -Mode Snapshot

# Estado base: respaldo canonico CULM001 + migrar.ps1 (Baseline -SoloDetectadas -ReaplicarParciales y Aplicar, hasta la ultima
# migracion de develop) + deploy_schema + fixture datos_prueba_ampliados.sql + su prueba. Requiere el repo de BD con migrar.ps1 -SoloDetectadas.
.\AsistenciasUCO-Infra\infra.ps1 db-reset-qa -Mode Base -StopBackend -Yes

# Volver a una foto
.\AsistenciasUCO-Infra\infra.ps1 db-reset-qa -Mode Restore -Backup gestionasistenciadb_QA_20261109-101500.bak -StopBackend -Yes
```
- **Destructivo:** `Base` y `Restore` reemplazan la base; exigen `-Yes` y el **backend detenido** (puerto 8080). Con `-StopBackend` el script detiene el `java.exe` que escucha en 8080; si es otro proceso, aborta. Reinicie el backend al terminar.
- La clave de SQL Server se lee de `GestioAsistenciaDB/.env` (`SQL_CONTAINER_PASSWORD`); `-Password` es opcional. Para ensayar sin tocar la base en uso: `-Database gestionasistenciadb_qa` (se crea o reemplaza esa base).
- `-DbRepo <ruta>` apunta a otro checkout de `GestioAsistenciaDB`; `-Backup` en modo `Base` cambia el respaldo de partida; `-SkipFixture` deja solo la base canonica migrada.
- El fixture (`test/fixtures/datos_prueba_ampliados.sql`) y su prueba (`test/test_datos_prueba_ampliados.sql`) están **fuera del gate de CI** (el gate de BD corre sobre un despliegue limpio). Los usuarios QA (`qa.*@uco.edu.co`) viven solo en la BD: para ingresar hay que crearlos en el realm de Seguridad (ver `PRUEBAS_LOCALES.md`; el 403 de una cuenta nueva sin rol en el PDP lo resuelve el equipo de Seguridad).

---

## 🌳 3. Árbol Rápido de Solución de Problemas (Troubleshooting)

```
                              ¿QUÉ ERROR ESTÁS EXPERIMENTANDO?
                                              │
         ┌────────────────────────────────────┼────────────────────────────────────┐
         ▼                                    ▼                                    ▼
[Colisión Puerto 1433]               [Fallo Hash SHA-256]                [Token sin idUsuario]
         │                                    │                                    │
¿SQL Server de Windows activo        ¿Modificaste un contrato            ¿Keycloak fue iniciado
o contenedor previo colgado?         (OpenAPI, DB, Eventos)?             con realm desactualizado?
         │                                    │                                    │
  [Solución]:                          [Solución]:                          [Solución]:
  1. Detén el servicio local           1. Si el cambio no fue pactado:      1. Diagnostica claims:
     de Windows SQL Server.               revierte la modificación.            .\infra.ps1 kc-diagnose
  2. O mata el PID en conflicto:       2. Si fue un cambio acordado:        2. Reconcilia realm & users:
     Stop-Process -Id <PID> -Force        actualiza el archivo .sha256         .\infra.ps1 kc-bootstrap
  3. Ejecuta:                             y replica en los repos pares         .\infra.ps1 kc-seed
     .\infra.ps1 down                     con:
     .\infra.ps1 up                       .\infra.ps1 verify-contracts
```

### 3.1 Detalle: Colisión en Puerto 1433
* **Síntoma:** Docker compose arroja `Bind for 127.0.0.1:1433 failed: port is already allocated` o advertencia de `start-dev.ps1`.
* **Diagnóstico:** Corre `.\AsistenciasUCO-Infra\infra.ps1 status` para ver el PID que ocupa el puerto.
* **Acción:**
  ```powershell
  # Si es un contenedor docker huérfano:
  docker stop sql_server_asistencias; docker rm sql_server_asistencias
  # Si es una instancia MSSQLSERVER de Windows local:
  Stop-Service MSSQLSERVER -Force
  ```

### 3.2 Detalle: Falla de Integridad WORM (`verify-contracts.ps1`)
* **Síntoma:** El verificador reporta `[FALLO INTEGRIDAD]` o `[PARIDAD FALLIDA]`.
* **Diagnóstico:** Un archivo de contrato en `GestioAsistenciaBackend` o `GestioAsistenciaDB` difiere del canónico en `AsistenciasUCO-Infra/docs/contracts/`.
* **Acción:** Asegura que ambas copias sean idénticas bit a bit. Ejecuta `.\AsistenciasUCO-Infra\infra.ps1 verify-contracts` para validar la reconciliación.

### 3.3 Detalle: Token Rechazado por Backend (401 Unauthorized / Claim Missing)
* **Síntoma:** El Backend rechaza el token con `Token no contiene claim 'idUsuario'`.
* **Diagnóstico:** Con Security Baseline (vigente), revisa el estado del laboratorio con `.\AsistenciasUCO-Infra\infra.ps1 stack status` y la guía [`GUIA_SEGURIDAD.md`](GUIA_SEGURIDAD.md). Un 401 por token vencido es normal: el access token dura 5 minutos.
* **Acción (Keycloak propio de contingencia, modo `legacy`):** `.\AsistenciasUCO-Infra\infra.ps1 kc-diagnose`, luego `kc-bootstrap` y `kc-seed` para que el client scope `asistencias-claims` mapee los atributos del usuario institucional.

### 3.4 Detalle: Error de Acceso en MinIO o Puerto 9000 Ocupado
* **Síntoma:** Backend arroja `AccessDenied` al subir soporte o fallo de bind en puerto 9000.
* **Diagnóstico:** Corre `.\AsistenciasUCO-Infra\infra.ps1 storage-test`. Si reporta `AccessDenied`, la política `asistencias-backend` o las credenciales técnicas no coinciden.
* **Acción:**
  1. Verifica que el backend use `MINIO_ACCESS_KEY` y `MINIO_SECRET_KEY`, nunca las credenciales root.
  2. Si el contenedor de MinIO está caído o en conflicto, reinícialo:
     ```powershell
     .\AsistenciasUCO-Infra\infra.ps1 storage-down
     .\AsistenciasUCO-Infra\infra.ps1 storage-up
     ```
  3. Ejecuta `.\AsistenciasUCO-Infra\infra.ps1 storage-test` para verificar que la suite de permisos S3 retorne `PASS` en `MINIO_APP_PUT_GET_DELETE_TARGET_BUCKET` y `DENIED` en las demás operaciones.

---

## 📌 4. Mapeo Rápido de Comandos CLI `infra.ps1`

| Acción Requerida | Comando Directo |
| :--- | :--- |
| **Menú y Ayuda Interactiva** | `.\AsistenciasUCO-Infra\infra.ps1 help` |
| **Levantar el laboratorio (vigente)** | `.\AsistenciasUCO-Infra\infra.ps1 stack up basico` (ver `stack/README.md`) |
| **Iniciar Backend y Frontend Juntos** | `.\AsistenciasUCO-Infra\infra.ps1 apps` |
| **Iniciar Solo Backend en el host (anterior; puerto en `stack/README.md`)** | `.\AsistenciasUCO-Infra\infra.ps1 backend` |
| **Iniciar Solo Frontend en el host (anterior)** | `.\AsistenciasUCO-Infra\infra.ps1 frontend` |
| **Iniciar Solo Contenedores (Core)** | `.\AsistenciasUCO-Infra\infra.ps1 up -ContainersOnly` |
| **Iniciar Almacenamiento (MinIO + ClamAV)** | `.\AsistenciasUCO-Infra\infra.ps1 storage-up` |
| **Detener Almacenamiento** | `.\AsistenciasUCO-Infra\infra.ps1 storage-down` |
| **Validar Políticas S3 y Salud Storage** | `.\AsistenciasUCO-Infra\infra.ps1 storage-test` |
| **Observabilidad (OTel/Grafana)** | `.\AsistenciasUCO-Infra\infra.ps1 stack up observabilidad` |
| **Detener Todo y Liberar Puertos** | `.\AsistenciasUCO-Infra\infra.ps1 down` |
| **Ver Estado de Puertos y Servicios** | `.\AsistenciasUCO-Infra\infra.ps1 status` |
| **Desplegar Esquema SQL Server** | `.\AsistenciasUCO-Infra\infra.ps1 db-deploy` |
| **Cargar datos de prueba variados (BD desde cero)** | `.\AsistenciasUCO-Infra\infra.ps1 datos-prueba cargar -Yes` (`db-seed` es de la semilla mínima anterior) |
| **Gate de pruebas de BD** | `.\AsistenciasUCO-Infra\infra.ps1 db-test` |
| **Estado Base de Pruebas Ampliado / Foto / Restaurar** | `.\AsistenciasUCO-Infra\infra.ps1 db-reset-qa -Mode Base\|Snapshot\|Restore` (ver 2.7) |
| **Obtener JWT (Keycloak propio, contingencia)** | `.\AsistenciasUCO-Infra\infra.ps1 kc-token -Role Docente` (Security Baseline: ver 2.4) |
| **Auditar Keycloak propio (contingencia)** | `.\AsistenciasUCO-Infra\infra.ps1 kc-diagnose` |
| **Pre-Flight Check (Secretos + Contratos + Rutas + Términos retirados)** | `.\AsistenciasUCO-Infra\infra.ps1 verify` |
| **Escanear Secretos Expuestos** | `.\AsistenciasUCO-Infra\infra.ps1 check-secrets` |
| **Auditar Paridad Contratos WORM** | `.\AsistenciasUCO-Infra\infra.ps1 verify-contracts` |
| **Sincronizar Work Items HUs** | `.\AsistenciasUCO-Infra\infra.ps1 sync-hus` |
| **Suite E2E de HU (PKCE, Security Baseline)** | `.\AsistenciasUCO-Infra\infra.ps1 test-e2e` |
