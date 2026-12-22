<#
.SYNOPSIS
    CLI Helper Maestro de Infraestructura y Hardening - Asistencias UCO.

.DESCRIPTION
    Punto de entrada unico y fachada operativa para el ecosistema de Asistencias UCO.
    Permite orquestar contenedores, desplegar base de datos, gestionar identidades Keycloak,
    validar contratos WORM y ejecutar pre-flight checks de seguridad.

.PARAMETER Command
    Comando a ejecutar. Si se omite o es 'help', muestra el panel interactivo.

.EXAMPLE
    .\infra.ps1
    .\infra.ps1 all
    .\infra.ps1 apps
    .\infra.ps1 backend
    .\infra.ps1 frontend
    .\infra.ps1 up
    .\infra.ps1 down
    .\infra.ps1 status
    .\infra.ps1 db-deploy
    .\infra.ps1 db-seed
    .\infra.ps1 db-test
    .\infra.ps1 db-reset-qa -Mode Base -StopBackend -Yes
    .\infra.ps1 kc-token -Role Docente
    .\infra.ps1 kc-diagnose
    .\infra.ps1 verify
    .\infra.ps1 sync-hus
#>

[CmdletBinding(PositionalBinding = $false)]
param(
    [Parameter(Position = 0)]
    [string]$Command = "help",

    # Sin ValidateSet: cada comando valida sus valores. all/up: core|storage|observability|proxy|azure|security|legacy|cache|full
    # (start-dev.ps1); init-env: local|docker|ci (init-env.ps1).
    [Parameter(Mandatory = $false)]
    [string]$Profile,

    [Parameter(Mandatory = $false)]
    [switch]$SkipSeed,

    [Parameter(Mandatory = $false)]
    [switch]$ContainersOnly,

    [Parameter(Mandatory = $false)]
    [switch]$SkipBackend,

    [Parameter(Mandatory = $false)]
    [switch]$SkipFrontend,

    [Parameter(Mandatory = $false)]
    [string]$Role,

    [Parameter(Mandatory = $false)]
    [string]$Username,

    [Parameter(Mandatory = $false)]
    [string]$Password,

    [Parameter(Mandatory = $false)]
    [string]$Mode,

    [Parameter(Mandatory = $false)]
    [string]$ClientId,

    [Parameter(Mandatory = $false)]
    [switch]$Fix,

    [Parameter(Mandatory = $false)]
    [switch]$SkipPolicyTest,

    [Parameter(Mandatory = $false)]
    [switch]$Volumes,

    [Parameter(Mandatory = $false)]
    [switch]$Force,

    [Parameter(Mandatory = $false)]
    [switch]$CheckOnly,

    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$RemainingArgs
)

$ErrorActionPreference = 'Stop'

$infraRoot = $PSScriptRoot
$repoRoot  = (Resolve-Path (Join-Path $infraRoot "..")).Path

function Show-Help {
    Write-Host "==============================================================================" -ForegroundColor Cyan
    Write-Host " ASISTENCIAS UCO - INFRAESTRUCTURA & HARDENING CLI (v2.1)" -ForegroundColor Cyan
    Write-Host " Single Source of Truth (SSOT) para DevOps, DevSecOps y Gobernanza Local" -ForegroundColor Gray
    Write-Host "==============================================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "USO:" -ForegroundColor Yellow
    Write-Host "  .\infra.ps1 <comando> [opciones...]" -ForegroundColor White
    Write-Host ""
    Write-Host "1. ORQUESTACION Y ENTORNO LOCAL:" -ForegroundColor Yellow
    Write-Host "  all | dev        Arranca TODO: Contenedores + Despliegue BD + Backend + Frontend." -ForegroundColor White
    Write-Host "                   Opciones: -Profile core|storage|observability|cache|full, -SkipSeed, -ContainersOnly" -ForegroundColor Gray
    Write-Host "  init-env         Construye y sincroniza atómicamente todos los .env y env.js del ecosistema." -ForegroundColor White
    Write-Host "                   Opciones: -Profile local|docker|ci, -Mode own|baseline, -Force, -CheckOnly" -ForegroundColor Gray
    Write-Host "  apps             Inicia Backend (Spring Boot) y Frontend (Angular) juntos en consolas." -ForegroundColor White
    Write-Host "  backend          Inicia unicamente la API Backend (Spring Boot en puerto 8080)." -ForegroundColor White
    Write-Host "  frontend         Inicia unicamente la SPA Frontend (Angular en puerto 4200)." -ForegroundColor White
    Write-Host "  restart          Reinicia Backend y Frontend liberando puertos y arrancando en modo rapido." -ForegroundColor White
    Write-Host "  restart-backend  Reinicia solo la API Backend en modo agil (-Dmaven.test.skip=true)." -ForegroundColor White
    Write-Host "  restart-frontend Reinicia solo la SPA Frontend (Angular en puerto 4200)." -ForegroundColor White
    Write-Host "  reload-backend   Compila en caliente (DevTools) en ~2s sin reiniciar Tomcat ni tumbar puerto 8080." -ForegroundColor White
    Write-Host "  up | start       Alias de 'all' (o solo contenedores pasando -ContainersOnly)." -ForegroundColor White
    Write-Host "  down | stop      Detiene limpiamente contenedores y libera puertos 8080/4200." -ForegroundColor White
    Write-Host "                   Opciones: -Volumes (elimina volumenes locales)" -ForegroundColor Gray
    Write-Host "  status           Diagnostico en vivo de puertos TCP 127.0.0.1 y contenedores Docker." -ForegroundColor White
    Write-Host ""
    Write-Host "2. BASE DE DATOS (SQL Server 2022+):" -ForegroundColor Yellow
    Write-Host "  db-deploy        Compila el esquema DDL relacional (tablas, funciones, vistas, SPs)." -ForegroundColor White
    Write-Host "                   Sobre una BD con datos, aplicar ANTES las migraciones (GestioAsistenciaDB\scripts\migrar.ps1);" -ForegroundColor White
    Write-Host "                   en el laboratorio use 'datos-prueba cargar', que ya respeta ese orden (TD-081)." -ForegroundColor White
    Write-Host "  db-seed          Semilla limpia del flujo anterior (11 usuarios canonicos); vigente: datos-prueba cargar." -ForegroundColor White
    Write-Host "  reload-db        Compila esquema DDL y restablece la semilla limpia en un solo paso." -ForegroundColor White
    Write-Host "  db-test          Ejecuta la suite transaccional de pruebas de BD (test_suite.sql)." -ForegroundColor White
    Write-Host "  db-reset-qa      Estado base de pruebas ampliado: -Mode Base|Snapshot|Restore (-Backup, -StopBackend, -Yes)." -ForegroundColor White
    Write-Host "  datos-prueba cargar -Yes       Base desde cero con datos variados (73 usuarios), Seguridad y verificacion por rol." -ForegroundColor White
    Write-Host "  datos-prueba seguridad|verificar  Solo cuentas y perfiles de Seguridad | solo la verificacion por rol." -ForegroundColor White
    Write-Host ""
    Write-Host "3. IDENTIDAD Y KEYCLOAK (OIDC / OAuth2):" -ForegroundColor Yellow
    Write-Host "  kc-token         Obtiene un JWT Bearer valido para un rol especifico." -ForegroundColor White
    Write-Host "                   Opciones: -Role Estudiante|Docente|Coordinador|Decano|Administrador" -ForegroundColor Gray
    Write-Host "  kc-diagnose      Audita el endpoint OIDC y la firma de tokens de Keycloak." -ForegroundColor White
    Write-Host "  kc-bootstrap     Reconcilia realm, roles y clientes OAuth2 en Keycloak." -ForegroundColor White
    Write-Host "  kc-seed          Siembra los 11 usuarios del Keycloak propio (flujo anterior; solo contingencia)." -ForegroundColor White
    Write-Host ""
    Write-Host "4. ALMACENAMIENTO DE OBJETOS (MINIO & CLAMAV):" -ForegroundColor Yellow
    Write-Host "  storage-up       Levanta los servicios de almacenamiento (MinIO S3 API y ClamAV)." -ForegroundColor White
    Write-Host "  storage-down     Detiene los contenedores de almacenamiento (MinIO y ClamAV)." -ForegroundColor White
    Write-Host "  storage-test     Valida la salud de MinIO S3 (port 9000) y politicas de menor privilegio." -ForegroundColor White
    Write-Host ""
    Write-Host "5. PLATAFORMA DE SEGURIDAD (PDP / PEP / SURREALDB / OPA):" -ForegroundColor Yellow
    Write-Host "  security-up      Levanta el stack de seguridad (PDP, PEP, SurrealDB, Redis, OPA)." -ForegroundColor White
    Write-Host "  security-down    Detiene los contenedores de la plataforma de seguridad." -ForegroundColor White
    Write-Host "  security-ui      Lanza la consola web de administración Security UI (Vue 3 / Vite)." -ForegroundColor White
    Write-Host "  security-switch  Alterna el switch de seguridad entre Keycloak propio y Security Baseline." -ForegroundColor White
    Write-Host "                   Opciones: -Mode own | baseline" -ForegroundColor Gray
    Write-Host "  security-status  Consulta el estado activo del switch de seguridad en Backend y Frontend." -ForegroundColor White
    Write-Host ""
    Write-Host "5a. CONTENEDORES POR SECCIONES Y ESCENARIOS (stack/secciones.json):" -ForegroundColor Yellow
    Write-Host "  stack list                     Secciones (asis-*, ext-*) y escenarios de prueba." -ForegroundColor White
    Write-Host "  stack up <escenario|seccion>   Levanta solo lo necesario (basico, mensajes, parametros, completo, ...)." -ForegroundColor White
    Write-Host "  stack plan <...> | status | down [secciones] | build [backend|frontend|notificaciones]" -ForegroundColor White
    Write-Host ""
    Write-Host "5b. CATALOGO DE MENSAJES (MESSAGEUCOLAB - EQUIPO DE MENSAJERIA):" -ForegroundColor Yellow
    Write-Host "  messages-up      Levanta MessageUcoLab (Docker + secretos por Doppler)." -ForegroundColor White
    Write-Host "  messages-up-light Modo ligero: sin Ollama/traduccion ni observabilidad (poca RAM)." -ForegroundColor White
    Write-Host "  messages-down    Detiene MessageUcoLab (conserva volumenes; nunca down -v)." -ForegroundColor White
    Write-Host "  messages-status  Contenedores y salud de MessageUcoLab (http://localhost:8000)." -ForegroundColor White
    Write-Host "  messages-ui      Levanta MessageUcoLab y lanza su pantalla (puerto 5174)." -ForegroundColor White
    Write-Host "  messages-switch  Elige el catalogo de mensajes del Backend: BD (predeterminado), Azure o MessageUcoLab." -ForegroundColor White
    Write-Host "                   Opciones: -Mode azure | messageucolab | status [-ClientId <svc-...>]" -ForegroundColor Gray
    Write-Host ""
    Write-Host "6. CALIDAD, GOBERNANZA Y SEGURIDAD (DEVSECOPS):" -ForegroundColor Yellow
    Write-Host "  verify           Pre-Flight Check integral: Secretos + Contratos WORM + Rutas por Rol + Terminos retirados en la documentacion." -ForegroundColor White
    Write-Host "  check-secrets    Escanea el repositorio en busca de credenciales o secretos expuestos." -ForegroundColor White
    Write-Host "  verify-contracts Valida firmas SHA-256 de contratos WORM y paridad cross-repo." -ForegroundColor White
    Write-Host "  sync-hus         Sincroniza y cataloga Work Items hacia docs/work-items/INDEX.md." -ForegroundColor White
    Write-Host "  test-backend     Ejecuta el gate de pruebas del Backend (ArchUnit, unitarios)." -ForegroundColor White
    Write-Host "  test-e2e         Ejecuta la suite E2E de las HUs (scripts/tests/test_all_hus.ps1, PKCE contra Security Baseline)." -ForegroundColor White
    Write-Host ""
    Write-Host "==============================================================================" -ForegroundColor DarkGray
    Write-Host " PILARES DEL HARDENING INSTITUCIONAL UCO:" -ForegroundColor Cyan
    Write-Host "  * BD Least-Privilege : Backend conecta como app_asistencias_user (EXEC en SPs, SELECT en Vistas; DENY tablas)." -ForegroundColor Gray
    Write-Host "  * Red Aislada        : Binds forzados exclusivamente a 127.0.0.1 (sin exposicion a redes publicas)." -ForegroundColor Gray
    Write-Host "  * MinIO S3 Stateless : Almacenamiento S3 en loopback (127.0.0.1:9000); MINIO_BROWSER=off; acceso directo Angular PROHIBIDO; escaneo ClamAV obligatorio." -ForegroundColor Gray
    Write-Host "  * Contratos WORM     : Contratos inmutables con hashes SHA-256 adyacentes (cero contract drift)." -ForegroundColor Gray
    Write-Host "  * Higiene Secretos   : Prohibido quemar credenciales; usar .env local y Azure Key Vault / App Config." -ForegroundColor Gray
    Write-Host "  * Reactividad SSE    : Comunicacion en tiempo real via SSE (/api/v1/realtime/stream); PROHIBIDO polling." -ForegroundColor Gray
    Write-Host "==============================================================================" -ForegroundColor DarkGray
    Write-Host ""
}

function Invoke-TargetScript {
    param([string]$ScriptPath)
    if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
        & $ScriptPath @RemainingArgs
    } else {
        & $ScriptPath
    }
    exit $LASTEXITCODE
}

# Cargar MSSQL_SA_PASSWORD si falta (OBS-16 / F-TRX-011). Orden: AsistenciasUCO-Infra/.env, stack/.env (el del laboratorio
# por secciones) y GestioAsistenciaDB/.env. No hay valor por defecto: si no esta en ninguno, cada script muestra su propio
# error (un valor inventado le ganaria a la clave real, porque los scripts leen primero el entorno).
function Get-ValorEnv {
    param([string]$Ruta, [string[]]$Claves)
    if (-not (Test-Path -LiteralPath $Ruta)) { return $null }
    foreach ($linea in (Get-Content -LiteralPath $Ruta)) {
        $l = $linea.Trim()
        if ($l -and -not $l.StartsWith("#") -and $l.Contains("=")) {
            $p = $l.Split("=", 2)
            $v = $p[1].Trim()
            if ($p[0].Trim() -in $Claves -and $v -and $v -notmatch '^CHANGE_ME') { return $v }
        }
    }
    return $null
}

if (-not $env:MSSQL_SA_PASSWORD) {
    $saCandidatos = @(
        @{ Ruta = (Join-Path $infraRoot ".env"); Claves = @("MSSQL_SA_PASSWORD") },
        @{ Ruta = (Join-Path (Join-Path $infraRoot "stack") ".env"); Claves = @("MSSQL_SA_PASSWORD") },
        @{ Ruta = (Join-Path (Join-Path $repoRoot "GestioAsistenciaDB") ".env"); Claves = @("MSSQL_SA_PASSWORD", "SA_PASSWORD", "SQL_CONTAINER_PASSWORD") },
        @{ Ruta = "C:\Proyectos\GestionAsistencia\GestioAsistenciaDB\.env"; Claves = @("MSSQL_SA_PASSWORD", "SA_PASSWORD", "SQL_CONTAINER_PASSWORD") }
    )
    foreach ($cand in $saCandidatos) {
        $valor = Get-ValorEnv -Ruta $cand.Ruta -Claves $cand.Claves
        if ($valor) { $env:MSSQL_SA_PASSWORD = $valor; break }
    }
}

# Enrutamiento de subcomandos
switch ($Command.ToLowerInvariant()) {
    { $_ -in "help", "-help", "--help", "-h", "/?" } {
        Show-Help
        exit 0
    }

    { $_ -in "all", "dev", "start-all", "iniciar-todo", "up", "start" } {
        $startDev = Join-Path $infraRoot "scripts\orchestration\start-dev.ps1"
        $splat = @{}
        if ($PSBoundParameters.ContainsKey('Profile') -and -not [string]::IsNullOrWhiteSpace($Profile)) { $splat['Profile'] = $Profile }
        if ($PSBoundParameters.ContainsKey('SkipSeed')) { $splat['SkipSeed'] = $SkipSeed }
        if ($PSBoundParameters.ContainsKey('ContainersOnly')) { $splat['ContainersOnly'] = $ContainersOnly }
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $startDev @splat @RemainingArgs
        } else {
            & $startDev @splat
        }
        exit $LASTEXITCODE
    }

    { $_ -in "down", "stop" } {
        $stopDev = Join-Path $infraRoot "scripts\orchestration\stop-dev.ps1"
        # stop-dev.ps1 no recibe -Profile: detiene todos los perfiles (--profile full).
        $splat = @{}
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $stopDev @splat @RemainingArgs
        } else {
            & $stopDev @splat
        }
        exit $LASTEXITCODE
    }

    "status" {
        Invoke-TargetScript (Join-Path $infraRoot "scripts\orchestration\status-dev.ps1")
    }

    "apps" {
        $startApps = Join-Path $infraRoot "scripts\orchestration\start-apps.ps1"
        $splat = @{}
        if ($PSBoundParameters.ContainsKey('SkipBackend')) { $splat['SkipBackend'] = $SkipBackend }
        if ($PSBoundParameters.ContainsKey('SkipFrontend')) { $splat['SkipFrontend'] = $SkipFrontend }
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $startApps @splat @RemainingArgs
        } else {
            & $startApps @splat
        }
        exit $LASTEXITCODE
    }

    "backend" {
        $startApps = Join-Path $infraRoot "scripts\orchestration\start-apps.ps1"
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $startApps -SkipFrontend @RemainingArgs
        } else {
            & $startApps -SkipFrontend
        }
        exit $LASTEXITCODE
    }

    "frontend" {
        $startApps = Join-Path $infraRoot "scripts\orchestration\start-apps.ps1"
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $startApps -SkipBackend @RemainingArgs
        } else {
            & $startApps -SkipBackend
        }
        exit $LASTEXITCODE
    }

    { $_ -in "init-env", "setup-env", "build-env", "config-env" } {
        $initScript = Join-Path $infraRoot "scripts\orchestration\init-env.ps1"
        $splat = @{}
        if ($PSBoundParameters.ContainsKey('Profile') -and -not [string]::IsNullOrWhiteSpace($Profile)) { $splat['Profile'] = $Profile }
        if ($PSBoundParameters.ContainsKey('Mode') -and -not [string]::IsNullOrWhiteSpace($Mode)) { $splat['SecurityMode'] = $Mode }
        if ($PSBoundParameters.ContainsKey('Force') -and $Force) { $splat['Force'] = $true }
        if ($PSBoundParameters.ContainsKey('CheckOnly') -and $CheckOnly) { $splat['CheckOnly'] = $true }
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $initScript @splat @RemainingArgs
        } else {
            & $initScript @splat
        }
        exit $LASTEXITCODE
    }

    { $_ -in "restart", "reiniciar", "restart-apps", "reboot" } {
        $startApps = Join-Path $infraRoot "scripts\orchestration\start-apps.ps1"
        & $startApps -Restart -Fast
        exit $LASTEXITCODE
    }

    { $_ -in "restart-backend", "reiniciar-backend", "rb" } {
        $startApps = Join-Path $infraRoot "scripts\orchestration\start-apps.ps1"
        & $startApps -Restart -SkipFrontend -Fast
        exit $LASTEXITCODE
    }

    { $_ -in "restart-frontend", "reiniciar-frontend", "rf" } {
        $startApps = Join-Path $infraRoot "scripts\orchestration\start-apps.ps1"
        & $startApps -Restart -SkipBackend
        exit $LASTEXITCODE
    }

    { $_ -in "reload-backend", "recargar-backend", "recompile", "reload" } {
        Write-Host "[INFO] Recompilando clases en caliente para Spring Boot DevTools..." -ForegroundColor Cyan
        Set-Location (Join-Path $repoRoot "GestioAsistenciaBackend")
        .\mvnw.cmd compile "-Dmaven.test.skip=true"
        Write-Host "[OK] Clases recompiladas. DevTools reiniciará el contexto en ~2 segundos." -ForegroundColor Green
        exit $LASTEXITCODE
    }

    { $_ -in "reload-db", "reseed-db", "reiniciar-bd" } {
        Write-Host "[INFO] Desplegando esquema relacional..." -ForegroundColor Cyan
        & (Join-Path $infraRoot "components\sqlserver\scripts\deploy-schema.ps1")
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[INFO] Restableciendo semilla canónica de datos limpios..." -ForegroundColor Cyan
            & (Join-Path $infraRoot "components\sqlserver\scripts\seed-clean-data.ps1")
        }
        exit $LASTEXITCODE
    }

    "db-deploy" {
        # TD-081: sobre una BD con datos, las migraciones (scripts/migrar.ps1 del repo de BD) van antes del despliegue del esquema;
        # algunas recrean SP con el texto de su epoca y, en otro orden, pisarian objetos mas nuevos.
        Invoke-TargetScript (Join-Path $infraRoot "components\sqlserver\scripts\deploy-schema.ps1")
    }

    "db-seed" {
        Invoke-TargetScript (Join-Path $infraRoot "components\sqlserver\scripts\seed-clean-data.ps1")
    }

    "db-test" {
        Invoke-TargetScript (Join-Path $infraRoot "components\sqlserver\scripts\test-summary.ps1")
    }

    "db-reset-qa" {
        # -Mode y -Password son parametros de infra.ps1; el resto (-Backup, -Database, -StopBackend, -Yes...) llega en RemainingArgs.
        $resetScript = Join-Path $infraRoot "scripts\database\reset-datos-prueba.ps1"
        $resetArgs = @{}
        if ($Mode) { $resetArgs['Mode'] = $Mode }
        if ($Password) { $resetArgs['Password'] = $Password }
        $pending = @($RemainingArgs)
        for ($i = 0; $i -lt $pending.Count; $i++) {
            if ($pending[$i] -match '^-(\w+)$') {
                $name = $Matches[1]
                if (($i + 1) -lt $pending.Count -and $pending[$i + 1] -notmatch '^-\w+$') { $resetArgs[$name] = $pending[$i + 1]; $i++ }
                else { $resetArgs[$name] = $true }
            }
        }
        & $resetScript @resetArgs
        exit $LASTEXITCODE
    }

    "datos-prueba" {
        # Datos de prueba variados (GestioAsistenciaDB/scripts/datos-prueba). Ej.: .\infra.ps1 datos-prueba cargar -Yes
        $datosScript = Join-Path $infraRoot "scripts\database\cargar-datos-variados.ps1"
        $datosArgs = @{}
        if ($Password) { $datosArgs['Password'] = $Password }
        $pending = @($RemainingArgs)
        for ($i = 0; $i -lt $pending.Count; $i++) {
            if ($pending[$i] -match '^-(\w+)$') {
                $name = $Matches[1]
                if (($i + 1) -lt $pending.Count -and $pending[$i + 1] -notmatch '^-\w+$') { $datosArgs[$name] = $pending[$i + 1]; $i++ }
                else { $datosArgs[$name] = $true }
            }
            elseif (-not $datosArgs.ContainsKey('Accion')) { $datosArgs['Accion'] = $pending[$i] }
        }
        & $datosScript @datosArgs
        exit $LASTEXITCODE
    }

    "kc-token" {
        $getToken = Join-Path $infraRoot "components\keycloak\scripts\get-token.ps1"
        $splat = @{}
        $resolvedUser = $Username
        if ([string]::IsNullOrWhiteSpace($resolvedUser) -and -not [string]::IsNullOrWhiteSpace($Role)) {
            $roleLower = $Role.ToLowerInvariant()
            switch -Wildcard ($roleLower) {
                "*docente*"   { $resolvedUser = "docente.prueba" }
                "*admin*"     { $resolvedUser = "admin.prueba" }
                "*estudiant*" { $resolvedUser = "estudiante.prueba" }
                "*coord*"     { $resolvedUser = "coordinador.prueba" }
                "*decan*"     { $resolvedUser = "decano.prueba" }
                default       { $resolvedUser = "$roleLower.prueba" }
            }
        }
        if (-not [string]::IsNullOrWhiteSpace($resolvedUser)) {
            $splat['Username'] = $resolvedUser
        }
        if ($PSBoundParameters.ContainsKey('Password') -and -not [string]::IsNullOrWhiteSpace($Password)) {
            $splat['Password'] = $Password
        }
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $getToken @splat @RemainingArgs
        } else {
            & $getToken @splat
        }
        exit $LASTEXITCODE
    }

    "kc-diagnose" {
        $diag = Join-Path $infraRoot "components\keycloak\scripts\diagnose-token.ps1"
        $splat = @{}
        if ($PSBoundParameters.ContainsKey('Fix')) { $splat['Fix'] = $Fix }
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $diag @splat @RemainingArgs
        } else {
            & $diag @splat
        }
        exit $LASTEXITCODE
    }

    "kc-bootstrap" {
        Invoke-TargetScript (Join-Path $infraRoot "components\keycloak\scripts\bootstrap.ps1")
    }

    "kc-seed" {
        Invoke-TargetScript (Join-Path $infraRoot "components\keycloak\scripts\seed-users.ps1")
    }

    { $_ -in "storage-up", "storage-start", "minio-up" } {
        $startDev = Join-Path $infraRoot "scripts\orchestration\start-dev.ps1"
        & $startDev -Profile storage -ContainersOnly
        exit $LASTEXITCODE
    }

    { $_ -in "storage-down", "storage-stop", "minio-down" } {
        $stopDev = Join-Path $infraRoot "scripts\orchestration\stop-dev.ps1"
        & $stopDev -Profile storage
        exit $LASTEXITCODE
    }

    { $_ -in "storage-test", "minio-test", "test-storage" } {
        $storageTest = Join-Path $infraRoot "scripts\orchestration\test-storage.ps1"
        $splat = @{}
        if ($PSBoundParameters.ContainsKey('SkipPolicyTest')) { $splat['SkipPolicyTest'] = $SkipPolicyTest }
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $storageTest @splat @RemainingArgs
        } else {
            & $storageTest @splat
        }
        exit $LASTEXITCODE
    }

    { $_ -in "security-up", "security-start" } {
        $secScript = Join-Path $infraRoot "components\security\start-security.ps1"
        & $secScript
        exit $LASTEXITCODE
    }

    { $_ -in "security-down", "security-stop" } {
        $secScript = Join-Path $infraRoot "components\security\start-security.ps1"
        & $secScript -Down
        exit $LASTEXITCODE
    }

    "security-ui" {
        $secScript = Join-Path $infraRoot "components\security\start-security.ps1"
        & $secScript -WithUi
        exit $LASTEXITCODE
    }

    "security-switch" {
        $switchScript = Join-Path $infraRoot "scripts\orchestration\switch-security-mode.ps1"
        $targetMode = if ($PSBoundParameters.ContainsKey('Mode')) { $Mode } else { 'status' }
        & $switchScript -Mode $targetMode
        exit $LASTEXITCODE
    }

    "security-status" {
        $switchScript = Join-Path $infraRoot "scripts\orchestration\switch-security-mode.ps1"
        & $switchScript -Mode status
        exit $LASTEXITCODE
    }

    "messages-up" {
        & (Join-Path $infraRoot "components\messages\start-messages.ps1")
        exit $LASTEXITCODE
    }

    "messages-up-light" {
        & (Join-Path $infraRoot "components\messages\start-messages.ps1") -Light
        exit $LASTEXITCODE
    }

    "messages-down" {
        & (Join-Path $infraRoot "components\messages\start-messages.ps1") -Down
        exit $LASTEXITCODE
    }

    "messages-status" {
        & (Join-Path $infraRoot "components\messages\start-messages.ps1") -Status
        exit $LASTEXITCODE
    }

    "stack" {
        # Secciones y escenarios de contenedores (stack/secciones.json). Ej.: .\infra.ps1 stack up basico
        $stackScript = Join-Path $infraRoot "scripts\orchestration\stack.ps1"
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) { & $stackScript @RemainingArgs } else { & $stackScript }
        exit $LASTEXITCODE
    }

    "messages-ui" {
        & (Join-Path $infraRoot "components\messages\start-messages.ps1") -WithUi
        exit $LASTEXITCODE
    }

    "messages-switch" {
        $switchScript = Join-Path $infraRoot "scripts\orchestration\switch-message-catalog.ps1"
        $targetMode = if ($PSBoundParameters.ContainsKey('Mode')) { $Mode } else { 'status' }
        $msgSplat = @{ Mode = $targetMode }
        if ($PSBoundParameters.ContainsKey('ClientId')) { $msgSplat['ClientId'] = $ClientId }
        if ($RemainingArgs -and $RemainingArgs.Length -gt 0) {
            & $switchScript @msgSplat @RemainingArgs
        } else {
            & $switchScript @msgSplat
        }
        exit $LASTEXITCODE
    }

    "verify" {
        Write-Host "==============================================================================" -ForegroundColor Cyan
        Write-Host " PRE-FLIGHT CHECK: VERIFICACION INTEGRAL DE HARDENING Y CONTRATOS" -ForegroundColor Cyan
        Write-Host "==============================================================================" -ForegroundColor Cyan

        Write-Host "`n[1/4] Auditoria de Higiene y Secretos..." -ForegroundColor Yellow
        $secScript = Join-Path $infraRoot "scripts\security\check-secrets.ps1"
        & $secScript -InfraOnly
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Fallo en la verificacion de secretos."
            exit 1
        }

        Write-Host "`n[2/4] Verificacion de Contratos WORM y Paridad Cross-Repo..." -ForegroundColor Yellow
        $contrScript = Join-Path $infraRoot "scripts\quality\verify-contracts.ps1"
        & $contrScript
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Fallo en la verificacion de contratos WORM."
            exit 1
        }

        Write-Host "`n[3/4] Verificacion de Rutas por Rol (Access Catalog F-ADM-020)..." -ForegroundColor Yellow
        $rutasScript = Join-Path $infraRoot "scripts\docs\generar-rutas-por-rol.ps1"
        & $rutasScript -Check
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Fallo en la verificacion de rutas por rol."
            exit 1
        }

        Write-Host "`n[4/4] Verificacion de Terminos Retirados en la Documentacion (*.md y skills)..." -ForegroundColor Yellow
        $terminosScript = Join-Path $infraRoot "scripts\quality\check-terminos-retirados.ps1"
        & $terminosScript
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Fallo en la verificacion de terminos retirados."
            exit 1
        }

        Write-Host ""
        Write-Host "==============================================================================" -ForegroundColor Green
        Write-Host " [PASS] PRE-FLIGHT CHECK EXITOSO - Ecosistema conforme a estandares UCO!     " -ForegroundColor Green
        Write-Host "==============================================================================" -ForegroundColor Green
        exit 0
    }

    "check-secrets" {
        Invoke-TargetScript (Join-Path $infraRoot "scripts\security\check-secrets.ps1")
    }

    "verify-contracts" {
        Invoke-TargetScript (Join-Path $infraRoot "scripts\quality\verify-contracts.ps1")
    }

    "sync-hus" {
        Invoke-TargetScript (Join-Path $infraRoot "scripts\quality\sync-work-items.ps1")
    }

    "test-backend" {
        Invoke-TargetScript (Join-Path $infraRoot "scripts\quality\test-backend.ps1")
    }

    "test-e2e" {
        Invoke-TargetScript (Join-Path $infraRoot "scripts\tests\test_all_hus.ps1")
    }

    default {
        Write-Error "Comando desconocido: '$Command'. Ejecuta '.\infra.ps1 help' para ver los comandos validos."
        exit 1
    }
}
