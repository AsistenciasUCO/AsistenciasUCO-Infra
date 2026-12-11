# HU176B e2e por HTTP contra el backend del laboratorio (localhost). Sin contrasenas literales: E2E_PASSWORD en el entorno.
# Uso: $env:E2E_PASSWORD='<clave comun de laboratorio>'; .\hu176b_e2e.ps1 [-Fase 1|2]
#  Fase 1: docente abre ventana, estudiante nuevo valida y se registra (201). Escribe el estado en $Estado (sin secretos).
#  Fase 2: (tras asignar rol ESTUDIANTE en PDP/Keycloak) token del estudiante nuevo y consulta de sus materias.
param(
    [int]$Fase = 1,
    [string]$Base = 'http://localhost:8080/api/v1',
    [string]$Docente = 'uco-docente',
    [string]$NombreGrupo = 'Programaci',
    [long]$Cedula = 1099000176,
    [string]$Estado = (Join-Path $env:TEMP 'hu176b_estado.json')
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Get-SpaToken.ps1')
if (-not $env:E2E_PASSWORD) { throw 'Defina E2E_PASSWORD' }

function Tok($u, $p) { $t = Get-SpaToken -Username $u -Password $p; if ($t -is [string]) { $t } else { $t.access_token } }
function Call($m, $url, $h, $body) {
    try {
        $args2 = @{ Method = $m; Uri = $url; Headers = $h; UseBasicParsing = $true; ContentType = 'application/json; charset=utf-8' }
        if ($null -ne $body) { $args2.Body = [Text.Encoding]::UTF8.GetBytes(($body | ConvertTo-Json -Depth 6)) }
        $r = Invoke-WebRequest @args2
        $j = $r.Content | ConvertFrom-Json -ErrorAction SilentlyContinue; return @{ Status = [int]$r.StatusCode; Json = $j; Data = $(if ($j.data) { $j.data } else { $j.datos }) }
    } catch [System.Net.WebException] {
        $resp = $_.Exception.Response; $txt = ''
        if ($resp) { $txt = (New-Object IO.StreamReader($resp.GetResponseStream())).ReadToEnd() }
        return @{ Status = [int]$resp.StatusCode; Json = $null; Raw = $txt }
    }
}

if ($Fase -eq 1) {
    $hd = @{ Authorization = 'Bearer ' + (Tok $Docente $env:E2E_PASSWORD) }
    $asig = Call GET "$Base/docente/asignaturas" $hd $null
    Write-Host "GET docente/asignaturas -> $($asig.Status)"
    $sel = @($asig.Json.datos) | Where-Object { $_.nombreAsignatura -like "*$NombreGrupo*" -and $_.nombrePeriodoAcademico -eq '2026-2' -and $_.nombreGrupo -like 'Grupo 02*' } | Select-Object -First 1
    if (-not $sel) { throw 'No se hallo el grupo' }
    $grupo = @{ id = $sel.idGrupo; n = "$($sel.nombreAsignatura) $($sel.nombreGrupo) $($sel.nombrePeriodoAcademico)" }
    Write-Host "Grupo: $($grupo.n) id=$($grupo.id)"
    $ab = Call POST "$Base/grupos/$($grupo.id)/matricula-qr" $hd $null
    Write-Host "POST abrir ventana -> $($ab.Status)"
    if ($ab.Status -ne 201) { Write-Host $ab.Raw; throw 'No abrio' }
    $pin = $ab.Data.pin
    $v = Call POST "$Base/public/matricula-qr/validar" @{} @{ pin = $pin }
    Write-Host "POST publico validar (PIN) -> $($v.Status); curso=$($v.Data.nombreAsignatura) cupo=$($v.Data.cupoDisponible)"
    if ($v.Status -ne 200) { Write-Host $v.Raw; throw 'validar fallo' }
    $tipo = ($v.Data.tiposIdentificacion | Select-Object -First 1)
    $tipoId = if ($tipo.id) { $tipo.id } elseif ($tipo.idTipoIdentificacion) { $tipo.idTipoIdentificacion } else { $tipo.uuid }
    $prog = ($v.Data.programasElegibles | Select-Object -First 1).idPrograma
    $correo = "hu176b.e2e.$Cedula@uco.edu.co"
    $reg = @{ pin = $pin; idTipoIdentificacion = $tipoId; numeroIdentificacion = "$Cedula"; primerNombre = 'Prueba'; primerApellido = 'Ficticia'
        segundoApellido = 'Hu176b'; correo = $correo; password = $env:E2E_PASSWORD; idPrograma = $prog }
    $rg = Call POST "$Base/public/matricula-qr/registro" @{} $reg
    Write-Host "POST publico registro -> $($rg.Status); usuario=$($rg.Data.usuario) idGrupo=$($rg.Data.idGrupo)"
    if ($rg.Status -ne 201) { Write-Host $rg.Raw }
    @{ grupoId = $grupo.id; correo = $correo; usuario = "$($rg.Data.usuario)"; cedula = $Cedula } | ConvertTo-Json | Set-Content $Estado -Encoding UTF8
    $ce = Call DELETE "$Base/grupos/$($grupo.id)/matricula-qr" $hd $null
    Write-Host "DELETE cerrar ventana -> $($ce.Status)"
}
else {
    $e = Get-Content $Estado -Raw | ConvertFrom-Json
    $tk = Tok $e.usuario $env:E2E_PASSWORD
    $he = @{ Authorization = "Bearer $tk" }
    $m = Call GET "$Base/estudiante/materias" $he $null
    Write-Host "GET estudiante/materias (usuario nuevo) -> $($m.Status)"
    $json = $m.Json | ConvertTo-Json -Depth 6
    $ve = $json -match [regex]::Escape($e.grupoId)
    Write-Host "Respuesta incluye el grupo $($e.grupoId): $ve"
    if (-not $ve) { $json | Select-Object -First 30 }
}
