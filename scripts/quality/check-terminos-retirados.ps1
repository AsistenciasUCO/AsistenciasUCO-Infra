<#
.SYNOPSIS
    Falla si reaparecen terminos retirados en la documentacion (*.md) y en las skills del repositorio de Infra.

.DESCRIPTION
    Decision 32A de la limpieza documental 2026-12-10 (DOC-LIMPIEZA-2026-12). Busca, linea por linea, terminos que
    describen el modelo anterior del sistema y que ya no son verdad (tupla de SP idResultado, SP usp_internal_*, rol
    db_app_executor, UserScopeService, Swagger publicado, rutas con el nombre mal escrito del workspace, "11 usuarios").

    Alcance: todos los *.md del repositorio (incluidas las skills de .agents/ y .claude/) menos:
      - docs/archive/        documentos historicos (llevan el aviso "Historico (fecha). Vigente: ...");
      - docs/work-items/     bitacora de trabajo cerrada;
      - docs/contracts/      contratos congelados con .sha256 (WORM): se corrigen aparte con un addendum nuevo;
      - cualquier carpeta "informes" y node_modules / .git.
    Una linea que contenga el marcador <!-- historico --> se omite (para citar un termino retirado en un registro
    historico, por ejemplo el libro de deuda tecnica).

    JdbcTemplate NO esta en la lista: aparece legitimamente en textos que dicen que esta prohibido y no se puede
    distinguir de forma fiable por patron. La regla "sin JDBC" la hace cumplir ArchUnit en el Backend.

.PARAMETER Root
    Raiz del repositorio a revisar. Por defecto, la raiz de AsistenciasUCO-Infra.

.EXAMPLE
    .\check-terminos-retirados.ps1
    .\check-terminos-retirados.ps1 -Root C:\Proyectos\GestionAsistencia\AsistenciasUCO-Infra
#>

[CmdletBinding()]
param(
    [string]$Root = ""
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

if ([string]::IsNullOrWhiteSpace($Root)) {
    $Root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
}
$Root = (Resolve-Path -LiteralPath $Root).Path.TrimEnd('\', '/')

# Termino -> motivo (mensaje corto con la verdad vigente).
$terminos = [ordered]@{
    'idResultado'                  = 'la tupla de los SP es idCorrelacion, mensajeUsuarioResultado, mensajeTecnicoResultado, estadoResultado'
    'usp_internal_'                = 'los SP internos se llaman usp_<accion>_<entidad>_interno'
    'db_app_executor'              = 'el rol de la aplicacion es rol_asistencias_runtime (permisos por objeto)'
    'UserScopeService'             = 'el ambito lo resuelve InstitutionalScopePort'
    'swagger-ui\.html'             = 'el backend no publica Swagger por defecto (solo /swagger-ui con asistencias.swagger-ui.enabled=true)'
    'Proyectos[/\\]GestioAsistencia[/\\]' = 'la ruta del workspace es Proyectos/GestionAsistencia/ (con n)'
    '11 usuarios'                  = 'los usuarios de prueba son los de datos-prueba (lista en USUARIOS.md del repo de BD)'
}

$excluidos = @('docs/archive/', 'docs/work-items/', 'docs/contracts/', '/informes/', '/node_modules/', '/.git/')
$marcadorHistorico = '<!-- historico -->'

$archivos = Get-ChildItem -LiteralPath $Root -Recurse -File -Filter '*.md' -Force -ErrorAction SilentlyContinue
$hallazgos = New-Object System.Collections.Generic.List[object]
$revisados = 0

foreach ($archivo in $archivos) {
    $rel = $archivo.FullName.Substring($Root.Length).TrimStart('\', '/').Replace('\', '/')
    $relBarra = '/' + $rel
    $omitir = $false
    foreach ($ex in $excluidos) {
        if ($relBarra.Contains('/' + $ex.TrimStart('/')) -or $relBarra.Contains($ex)) { $omitir = $true; break }
    }
    if ($omitir) { continue }
    $revisados++

    $lineas = [System.IO.File]::ReadAllLines($archivo.FullName, [System.Text.Encoding]::UTF8)
    for ($i = 0; $i -lt $lineas.Length; $i++) {
        $linea = $lineas[$i]
        if ($linea.Contains($marcadorHistorico)) { continue }
        foreach ($rx in $terminos.Keys) {
            if ([regex]::IsMatch($linea, $rx)) {
                $hallazgos.Add([pscustomobject]@{ Archivo = $rel; Linea = $i + 1; Termino = $rx; Motivo = $terminos[$rx] })
            }
        }
    }
}

if ($hallazgos.Count -gt 0) {
    Write-Host "[FALLO] Terminos retirados en la documentacion ($($hallazgos.Count) hallazgos en $revisados archivos .md revisados):" -ForegroundColor Red
    foreach ($h in $hallazgos) {
        Write-Host ("  {0}:{1}  '{2}'  ->  {3}" -f $h.Archivo, $h.Linea, $h.Termino, $h.Motivo) -ForegroundColor Red
    }
    Write-Host "Corrija el texto con la verdad vigente (ver docs/governance/SOURCE_OF_TRUTH.md), muevalo a docs/archive con el aviso de historico, o marque la linea con $marcadorHistorico si cita el termino a proposito." -ForegroundColor Yellow
    exit 1
}

Write-Host "[PASS] Sin terminos retirados en $revisados archivos .md (excluye docs/archive, docs/work-items, docs/contracts e informes)." -ForegroundColor Green
exit 0
