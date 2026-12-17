# Pruebas locales de la versión final

Guía para que cualquier integrante deje su laboratorio listo para probar todos los roles con los mismos datos.
Todo se ejecuta desde la raíz del workspace con `.\AsistenciasUCO-Infra\infra.ps1`.

## 1. Levantar lo necesario

```powershell
.\AsistenciasUCO-Infra\infra.ps1 stack up basico      # BD + Seguridad + Backend y Frontend en contenedores
.\AsistenciasUCO-Infra\infra.ps1 stack status
```

Use `mensajes`, `parametros`, `soportes` u `observabilidad` según lo que vaya a probar (ver [stack/README.md](../../stack/README.md)).
Con `mensajes` y un MessageUcoLab recién creado, cargue todos los textos del sistema con los dos Excel de
[`components/messages/catalogo-completo/`](../../components/messages/catalogo-completo/README.md) (pestaña **Importar**).
La Seguridad del equipo debe estar aprovisionada una vez (`provision_asistencias.py keycloak` y `pdp`, ver
`GestioAsistenciaBackend/infra/security-baseline`).

### Servicio de Notificaciones (`ext-notificaciones`)

Todo escenario con la app levanta también el Servicio de Notificaciones UCO (componente propio). Primera vez:
`.\AsistenciasUCO-Infra\infra.ps1 stack build notificaciones`. Luego `stack up` genera sus secretos (en `stack/.env`), crea
`notificacionesdb` y deja el servicio en `http://localhost:18090` (`GET /actuator/health` abierto; el resto exige la cabecera
`X-Api-Key`, cuyo valor es `NOTIFICACIONES_API_KEY` de `stack/.env`; no la pegue en chats ni en commits). Canal `smtp` con el
modo de pruebas (todo se redirige al buzón de prueba). El Backend ya no envía por SMTP: guarda en su outbox y entrega
por HTTP a este servicio con `NOTIFICACIONES_SERVICE_URL`, `NOTIFICACIONES_API_KEY` y una `idempotencyKey`.

**Clave del enlace de verificacion de correo (`VERIFICACION_CORREO_CLAVE_ENLACE`).** El Backend deriva el token del enlace de verificacion con un HMAC de esta clave y del id del aviso, de modo que un reintento tras reiniciar produce el mismo enlace (TD-126). La clave debe tener al menos 32 caracteres, es un secreto: va al baul de secretos de cada ambiente (Azure Key Vault `SecretVaultPort`) y nunca a commits, chats ni imagenes. En el laboratorio basta una clave generada localmente en el `.env` del Backend. Sin ella el Backend avisa en el arranque y usa un token aleatorio en memoria: un reinicio entre dos intentos de entrega invalida el enlace ya enviado. Opcional, TD-124: `NOTIFICACIONES_AUTH_MODE=oauth2` (con `NOTIFICACIONES_TOKEN_URI`, `NOTIFICACIONES_CLIENT_ID`, `NOTIFICACIONES_CLIENT_SECRET`) en el Backend y `NOTIFICACIONES_AUTH_MODO=oauth2` (con `NOTIFICACIONES_AUTH_ISSUER_URI`) en el servicio; por defecto sigue `X-Api-Key`.

```powershell
$k = @{ 'X-Api-Key' = ((Get-Content .\AsistenciasUCO-Infra\stack\.env | Where-Object { $_ -like 'NOTIFICACIONES_API_KEY=*' }) -split '=', 2)[1] }
Invoke-RestMethod http://localhost:18090/api/v1/plantillas -Headers $k | Select-Object tipo, versionActiva   # 22 tipos
```

## 2. Cargar los datos de prueba variados

```powershell
.\AsistenciasUCO-Infra\infra.ps1 datos-prueba cargar -Yes
```

Respalda la base actual en `/var/opt/mssql/backup`, la recrea desde el esquema de `develop`, carga el conjunto de
`GestioAsistenciaDB/scripts/datos-prueba`, da de alta los usuarios en Keycloak y el PDP y verifica cada rol (unos 10
minutos). Requiere Python 3 de Windows, que se resuelve en este orden: `-Python <ruta>`, la variable de entorno
`ASISTENCIAS_PYTHON` (ruta a `python.exe`), el lanzador `py`, `python`/`python3` y `%LOCALAPPDATA%\Programs\Python`. Cada
candidato se prueba con `python -c "import sys"` (15 s máximo); el alias de la Microsoft Store (`WindowsApps`) y el Python
de MSYS se descartan. Si no hay ninguno, falla de inmediato, antes de tocar la base, pidiendo definir `ASISTENCIAS_PYTHON`
(`$env:ASISTENCIAS_PYTHON = 'C:\Users\<usuario>\AppData\Local\Programs\Python\Python312\python.exe'`).

Catálogo de Parámetros (INT-004): con el escenario `parametros` el Catálogo es la fuente de verdad y el Backend reconcilia
`dbo.CatalogoParametro` contra él al arrancar y por evento; un `UPDATE` de los datos de prueba que no esté en el Catálogo se
revertiría solo (así pasó con `RED.CIDRS_CAMPUS`: el QR/PIN daba 403 `AQR_002` desde Docker). Por eso `datos-prueba cargar`
termina con `datos-prueba catalogo` (se omite si `ext-parametros-app` no está arriba): lee los `UPDATE dbo.CatalogoParametro`
de `01_estructura.sql` y, si el valor del Catálogo (AsistenciasUCO / Desarrollo) es otro, lo cambia por la API
administrativa con la sesión de `lab-pdp-admin`; el evento hace que el Backend lo aplique a la BD en segundos. Idempotente.
Prueba del Catálogo: `scripts/tests/test_catalogo_parametros.ps1` (M2M y eventos; cambia y restaura un parámetro entero).

Concesiones del PDP: `stack up` (con Seguridad y la app) y `datos-prueba cargar|seguridad` ejecutan
`provision_asistencias.py verify` y, si hay líneas `FALTA`, `pdp` (aditivo, nunca `pdp --prune`), de modo que un endpoint
nuevo ya no responde 403. `prune-resources --apply` (recursos huérfanos sin concesiones) lo puede correr cualquier integrante del equipo (decisión 2026-12-10, tema 25B). Se omite con `-SinPdp`. Guía de la demo final: [DEMO_DOCKER](DEMO_DOCKER.md).

| Paso suelto | Comando |
| :--- | :--- |
| Solo cuentas y perfiles de Seguridad | `infra.ps1 datos-prueba seguridad` |
| Solo la verificación por rol (lectura) | `infra.ps1 datos-prueba verificar` |
| Empujar al Catálogo de Parámetros lo que los datos de prueba fijan solo en la BD (`RED.CIDRS_CAMPUS`) | `infra.ps1 datos-prueba catalogo` |
| Guardar el estado actual antes de probar | `infra.ps1 db-reset-qa -Mode Snapshot` |
| Volver a ese estado | `infra.ps1 db-reset-qa -Mode Restore -Backup <archivo.bak> -Yes` (detener antes el backend) |

Los usuarios, con su rol, programa y grupos, están en
[USUARIOS.md](../../../GestioAsistenciaDB/scripts/datos-prueba/USUARIOS.md). Todos usan la contraseña común de
laboratorio (`docs/CREDENCIALES_PRUEBAS_LOCAL.md` del workspace; solo laboratorio local) y entran por correo en `http://localhost:4200`.

## 3. Casos preparados

| Funcionalidad | Con quién | Qué hay listo |
| :--- | :--- | :--- |
| Cambio de decano | Administrador, Facultades | Andrés Ospina es decano sin facultad; Paula Zuluaga dirige una facultad sin programas (se puede desactivar) |
| Cambio de coordinador | Decano de Ingeniería o de Económicas, Programas | Mauricio Quintero y Claudia Montoya están libres en su facultad; Esteban Rendón está inactivo (debe rechazarse) |
| Cambio de docente de un grupo | Coordinador, Grupos | Julián Hoyos está vinculado a Sistemas y Tec. Software sin grupos; Liliana Mejía tiene el vínculo inactivo (debe rechazarse) |
| Reasignación de una propuesta | Cambiar la coordinadora de Sistemas | La propuesta de cancelación de Santiago (Bases de Datos) pasa al nuevo coordinador |
| Decisión del docente | Alejandro Cárdenas | Revisión de Brayan (Ética, 26,7 %) pendiente |
| Reclamos | María Rostagno, Hugo Serna, Sebastián Toro | 3 pendientes; también hay uno aceptado, uno rechazado y uno retirado |
| Solicitudes de sesión | Coordinadora de Sistemas y de Tec. Software | 2 sesiones extraordinarias pendientes |
| Alertas | Estudiantes Santiago, Kevin, Brayan (pérdida) y Mateo, Laura, Camila, Valeria (riesgo) | Alertas activas |
| Cierre masivo | Administrador, período 2026-1 | Terminó sin cerrar; Alejandro Pineda supera el 20 % y quedaría cancelado por inasistencia |
| Visibilidad por rol | Cualquiera | Grupos compartidos entre programas y facultades (Cátedra, Ética, Cálculo, Costos) |
| Doble rol | Diana Londoño | Coordinadora de Tec. Software y docente de Pruebas de Software |

Los correos que genere la aplicación van al buzón de prueba (`SMTP_NOTIFICATION_TEST_MODE_ENABLED=true` en el servicio de Notificaciones, no en el Backend).

## 4. Suites automáticas

```powershell
.\AsistenciasUCO-Infra\infra.ps1 datos-prueba verificar      # visibilidad por rol sobre estos datos
.\AsistenciasUCO-Infra\scripts\tests\test_all_hus.ps1         # HU de los 5 roles
.\AsistenciasUCO-Infra\infra.ps1 verify                       # secretos, contratos, rutas por rol y términos retirados antes de un commit
```

Guion de pruebas manuales por rol para la demostración (qué cambió en el cierre y qué sigue abierto): [GUION-PRUEBAS-MANUALES](../work-items/CIERRE-001-cierre-proyecto/GUION-PRUEBAS-MANUALES.md).

## Advertencias operativas de base de datos

- **Orden: migraciones antes de `deploy_schema` (TD-081).** Algunas migraciones vuelven a crear SP con el texto de su época; con otro orden pisan objetos de C.1. La migración 24 requiere `:r $(MIGDIR)`.
- **`migrar.ps1 -Modo Aplicar` con el registro vacío re-ejecuta todo.** Si `dbo.MigracionAplicada` está vacía, todas las migraciones desde la 05 (`-VersionMinima` por defecto) figuran PENDIENTE y se vuelven a ejecutar. Por eso se corre siempre antes `GestioAsistenciaDB/scripts/migrar.ps1 -Modo Estado` (es el modo por defecto y solo lee). Para una base vieja sin registro, `-Modo Detectar` y `-Modo Baseline -SoloDetectadas` registran lo ya aplicado sin ejecutarlo; una migración `PARCIAL` la decide una persona.

## Límites conocidos

- Red del campus: con el backend en contenedor, las peticiones llegan desde la red de Docker (p. ej. `192.168.80.1`).
  Los datos de prueba dejan `RED/CIDRS_CAMPUS` con loopback y los rangos privados `172.16.0.0/12` y `192.168.0.0/16`
  para que el registro por QR/PIN funcione en el laboratorio (también desde un celular en la misma red). Con la sección
  `ext-parametros` el valor sale del Catálogo de Parámetros.
- 2026-1 terminó sin cierre masivo: mientras no se cierre, el horario del estudiante y la lista de grupos del
  coordinador muestran también esos grupos (hallazgo abierto: no filtran por período vigente).

- El historial de asistencia se registra hasta el momento de la carga; las cifras exactas cambian según el día.
- Los scripts siembran el período 2026-2 (1 de agosto a 15 de diciembre de 2026): después de esa fecha el generador
  de sesiones rechaza el período y hay que mover las fechas en `generar_datos_prueba.py`.

## Catálogo de Parámetros (escenario `parametros`)

* `.\AsistenciasUCO-Infra\infra.ps1 stack up parametros` levanta el Catálogo de Parámetros (versión en `stack/README.md`), su microfrontend (`http://localhost:4201`) y su Pulsar propio
  (`http://localhost:8082/admin/v2/brokers/health`). No necesita ClamAV ni observabilidad; con MessageUcoLab apagado el kit lleva `PULSAR_ENABLED=false`.
* El Backend lee los parámetros por M2M con la identidad `asistencias-uco → Catálogo` (variables `CATALOGO_PARAMETROS_M2M_*` del `.env` del Backend)
  y recibe los cambios por `pulsar://pulsar-parametros:6650`. Preparación única en Seguridad y en el Catálogo: [INT-004](../work-items/INT-004-parametros-m2m-eventos/ESTADO.md) §7.
* Si la consulta M2M devuelve `parametros: []`, revise que los metadatos del Catálogo apunten al ambiente Desarrollo
  (`00000000-0000-0000-0000-000000000011`) y que la identidad esté asociada a él (TD-127).
* Catálogo nuevo o recreado: los parámetros del grupo `ASISTENCIA` (días límite de justificación, umbrales de alerta, margen de
  retardo y tolerancia; la BD ya no los gobierna desde la migración 94) se siembran con
  `python -X utf8 -I AsistenciasUCO-Infra\scripts\database\sembrar_parametros_asistencia_catalogo.py --backend-repo GestioAsistenciaBackend --db-repo GestioAsistenciaDB --limpiar-cache`.
  Toma los valores de `GestioAsistenciaDB/schema/seed/03_parametro.sql`, es idempotente, `--simular` solo muestra lo que haría y un valor
  distinto en el Catálogo no se pisa sin `--actualizar`.
* El mismo script siembra también `ARCHIVO.*` y los parámetros que el backend exige del Catálogo desde los paquetes E2E (F-5):
  `PERIODO.ANIO_MINIMO`/`ANIO_MAXIMO`, `TOMA_ASISTENCIA.SEGUNDOS_MINIMOS_ENTRE_TOMAS`, `REGISTRO.DOMINIO_CORREO_ESTUDIANTE`,
  `VERIFICACION_CORREO.*` (TTL, espera de reenvío y tipos de aviso) y `TIEMPO.*` (sin `TIEMPO.ZONA_HORARIA_IANA`,
  `GET /coordinador/grupos/{id}/sesiones` responde 500). Los valores salen de las semillas de la BD o, si la BD aún no las trae,
  de la tabla `EXTRAS` del script. `ASISTENCIA.AVISO_CIERRE_MINUTOS` lo agrega la rama de P3 (Infra #93).
* Los secretos no van al Catálogo ni al script: la clave de firma de los enlaces de verificación de correo
  (`VERIFICACION_CORREO_CLAVE_ENLACE`) va en el baúl de secretos (Key Vault) y llega al Backend como variable de entorno.

## Auto-registro de Keycloak desactivado (laboratorio)

El realm `security-baseline` del componente de Seguridad llega con `registrationAllowed=true`, lo que muestra el enlace "Register" en el login y permite crear cuentas fuera del flujo de la app. `infra.ps1 stack up` (seccion `ext-seguridad`) ejecuta `scripts/security/Disable-KeycloakSelfRegistration.ps1`, idempotente, que lo pone en `false` por el Admin REST con las credenciales de `lab.env`. Manual: `powershell -File AsistenciasUCO-Infra\scripts\security\Disable-KeycloakSelfRegistration.ps1`.

Recomendacion para el equipo de Seguridad: que el realm importado de Security Baseline traiga `registrationAllowed=false` (hoy el realm propio de contingencia, `components/keycloak/realm-import/asistencias-uco-realm.json`, ya lo tiene asi) o que `provision_asistencias.py` lo fije; mientras tanto el script de Infra lo corrige en cada `stack up`.
