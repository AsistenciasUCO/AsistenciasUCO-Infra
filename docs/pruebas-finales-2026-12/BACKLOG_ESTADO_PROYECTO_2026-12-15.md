# Registro de las pruebas finales de Asistencias UCO (15 al 20-dic de 2026)

> **Ya no es el backlog.** Desde el 2026-12-21 el backlog del producto está en
> [BACKLOG_PRODUCTO_2026-12-21.md](BACKLOG_PRODUCTO_2026-12-21.md). Este archivo queda como registro de las pruebas
> finales y de su seguimiento; sus listas de pendientes (0.2, 0.4, 0.5 y 7) no se mantienen.

> **Sobre esta copia.** El backlog se lleva en la carpeta de trabajo que reúne los cuatro repositorios; esta es su copia
> publicada en Infra para revisarla desde GitHub (actualizada el 2026-12-20). Los números de PR de cada capa son de su
> propio repositorio, y las rutas como `GestioAsistenciaDB/...` son carpetas locales de esos repositorios:
>
> | Capa (carpeta local) | Repositorio de los PR |
> | --- | --- |
> | BD (`GestioAsistenciaDB`) | [johnjduque/gestion-asistencia-db](https://github.com/johnjduque/gestion-asistencia-db) |
> | Backend (`GestioAsistenciaBackend`) | [alejovh12/AsistenciasUCO](https://github.com/alejovh12/AsistenciasUCO) |
> | Frontend (`GestioAsistenciaFrontend`) | [shesho22/AsistenciasUCO-Frontend](https://github.com/shesho22/AsistenciasUCO-Frontend) |
> | Infra (`AsistenciasUCO-Infra`) | [AsistenciasUCO/AsistenciasUCO-Infra](https://github.com/AsistenciasUCO/AsistenciasUCO-Infra) (este repositorio) |
>
> La deuda técnica (TD-xxx) está en [docs/baseline/TECHNICAL_DEBT.md](../baseline/TECHNICAL_DEBT.md). Los usuarios del
> laboratorio se nombran por su rol.


## 0. Estado general al 2026-12-20

Esta sección es el estado vigente del proyecto: qué está hecho, qué falta y qué quedó por fuera. Las secciones siguientes
son el registro de cómo se llegó aquí (20-dic, 18-dic y pruebas finales del 15-dic) y no se reescriben. Versión explicada
para quien no conoce el proyecto: [ESTADO_PROYECTO_2026-12-19_EXPLICADO.md](ESTADO_PROYECTO_2026-12-19_EXPLICADO.md).

**Versiones al 20-dic** (`develop` de cada repositorio; el laboratorio corre estas mismas):

| Capa | `develop` | En el laboratorio |
| --- | --- | --- |
| BD | `5f0b4ce` (incluye la migración 150) | Migración 150 aplicada; registro de migraciones 143 registradas, 0 pendientes |
| Backend | `a759240` | Imagen `asistencias-backend:develop` (`a759240a`) |
| Frontend | `02766d4` | Imagen `asistencias-frontend:02766d4`, desplegada el 20-dic |
| Infra | `87456e5` | Esta publicación del backlog va en el PR #109, sin mezclar |

### 0.1 Hecho

- **Pruebas finales de punta a punta (15 al 19-dic):** los cinco roles, la toma de asistencia por QR y por PIN y los
  correos del sistema funcionan. Los hallazgos N-01 a N-13 están corregidos y mezclados, o decididos (N-08). Sin errores
  críticos abiertos.
- **Suite E2E de HU:** 91 PASS · 0 FAIL · 1 SKIP el 19-dic, con registro (el SKIP es el cierre masivo, omitido por diseño).
- **CI de `develop` en verde** en los cuatro repositorios.
- **Correos:** los de festivo (`FESTIVO_CLASES_CANCELADAS_DOCENTE` y `_ESTUDIANTE`) comprobados con flujo real el 19-dic.
  `ALERTA_RIESGO_INASISTENCIA` está conectada en el backend (HU013 y HU026C; prueba `AlertaInasistenciaUseCasesTest`).
- **Cuenta de decano de prueba:** activada el 19-dic; entra con el rol DECANO asignado a mano (ver H-03 en 0.3).
- **Cosméticos (20-dic), mezclados con CI en verde:**
  - BD #210 (`5f0b4ce`): la institución semilla se llama «Universidad Católica de Oriente» (semilla 11 y migración 150).
  - Frontend #221 (`02766d4`): «Tienes 1 reclamo de asistencia pendiente» en singular y entrada «Registrar Asistencia» en
    el menú del estudiante. «Guardar Facultad» ya tenía nombre accesible; queda una E2E que lo vigila.
- **Laboratorio al día (20-dic):** respaldo de la BD antes de migrar, migración 150 aplicada (registro de migraciones
  reconstruido sin re-ejecutar nada: las 142 anteriores registradas como línea base) y frontend `02766d4` desplegado.
- **Backlog publicado en Infra:** PR #109 con este documento y su versión explicada.

### 0.2 Falta

1. **Mezclar el PR #109 de Infra** (este documento) cuando el equipo dé el visto bueno.
2. **Fecha de la presentación:** el período 2026-2 termina el **30-dic**. Si la presentación es después, extenderlo con
   el mismo arreglo de N-01.
3. **Prueba de humo antes de la presentación:** repetir `test_all_hus.ps1` sobre el laboratorio actual (BD con la
   migración 150 y frontend `02766d4`) para dejar registro.
4. **Alerta de riesgo:** verla salir en un flujo real del laboratorio (un estudiante que quede entre el umbral de
   advertencia y el 20 %, creado por la aplicación y no por SQL).
5. **Correos de festivo:** confirmar su llegada en el buzón de pruebas.
6. **Pantalla de activación:** mostró el código `VCE_006` en lugar de su texto; confirmar si es el catálogo de mensajes
   apagado o un texto faltante.
7. **Guion de pruebas manuales:** CIE-ADM-01 debe decir que el indicador de decanos incluye a los que no tienen facultad
   (H-59).
8. **Deuda de BD:** el seed 63 todavía siembra `ERR_DESCRIPCION_SESION_LONGITUD_INVALIDA`, retirada del backend en TD-034.
9. **Ramas ya mezcladas:** borrar las remotas `fix/cosmeticos-institucion-con-tilde` (BD) y
   `fix/cosmeticos-estudiante-reclamos-a11y` (Frontend); las hace Sergio a mano.
10. **Mantenimiento:** el token de SonarCloud del frontend vence alrededor del 2027-03-18.

### 0.3 Lo que quedó por fuera

Decidido no hacerlo ahora, o le corresponde a otro equipo. Nada de esto impide la demostración.

| Tema | Por qué quedó por fuera |
| --- | --- |
| N-08: nombres de decanos y coordinadores en MAYÚSCULAS | Decisión de Sergio (17-dic): queda solo como reporte. |
| `SESION_MANUAL_CREADA_COORDINADOR` | Descartada por DEC-065: la sesión extra del docente es una solicitud que aprueba el coordinador y tiene su propio aviso. La plantilla y su código se dejan sin uso; retirarlos sería un cambio aparte. |
| Textos viejos de las migraciones 62 y 70 en el laboratorio | Tres mensajes (`ARC_003`, `ERR_CORRELACION_REQUERIDA`, `MQR_008`) siguen con la redacción anterior en la BD del laboratorio; no se reaplicaron esas migraciones para no tocar una base con datos. Una BD nueva los trae bien. |
| Cierre masivo del semestre (HU170, HU171, HU174) en la suite E2E | Se omite a propósito: cierra el período de verdad y no se puede deshacer. |
| Recarga de la página cada ~5 min por la renovación del token | Diseño conocido (F-03/H-72); se menciona en la presentación o se alarga el token en Seguridad. |
| H-03: cuentas nuevas sin rol en el servicio de permisos (403) | Lo arregla el equipo de Seguridad; Asistencias no lo parcha. Mientras tanto, el rol se asigna a mano. |
| Código de verificación por correo al iniciar sesión | Apagado en el laboratorio; lo habilita y prueba el equipo de Seguridad. |
| Deuda técnica de otros equipos | Seguridad: TD-086, TD-124, TD-129. Catálogo de Parámetros: TD-088, TD-091, TD-127, TD-128. MessageUcoLab: TD-056, TD-089, TD-092 (ver §6). |

## 0.4 Registro del 2026-12-20

Registro de lo revisado y hecho el 2026-12-20 (el estado vigente es el de 0.1 a 0.3). La tabla es la revisión de la
mañana, antes de mezclar los cosméticos.

| Tema | Estado al 20-dic (mañana) |
| --- | --- |
| Versiones | Sin cambios desde el 18-dic: los 4 repos en `develop`, BD `7ef27c3`, Backend `a759240`, Frontend `643c5cd`, Infra `87456e5`. |
| Suite E2E de HU | **91 PASS · 0 FAIL · 1 SKIP** el 19-dic (19:50–19:53, hora de Colombia), con registro en `RESULTADO_TEST_ALL_HUS_2026-12-19.log` (archivo local del laboratorio, no publicado). |
| Frontend #218 (Dependabot) | **Mezclado** el 2026-12-19. |
| Correos de festivo | `FESTIVO_CLASES_CANCELADAS_DOCENTE` y `_ESTUDIANTE` comprobados con flujo real el 19-dic (reabrir una clase del 25-dic y recargar festivos: 3 correos entregados al buzón de pruebas). Falta mirar su llegada en el buzón. |
| `ALERTA_RIESGO_INASISTENCIA` | **Conectada, no es defecto.** `TipoAlertaInasistencia` nivel ADVERTENCIA usa esa plantilla y `AvisoAlertasInasistenciaService` la envía; la piden HU013 y HU026C y la cubre `AlertaInasistenciaUseCasesTest`. En el laboratorio no salió porque las alertas de prueba se cargaron por SQL (sin backend) y los estudiantes de prueba pasan del 20 % de una vez (sale la de pérdida). Corrige lo anotado el 19-dic («ningún flujo la envía»). |
| `SESION_MANUAL_CREADA_COORDINADOR` | **Descartada por DEC-065** (2026-11-09): la sesión extraordinaria del docente pasa a solicitud con aval del coordinador, que ya tiene su aviso `SESION_SOLICITUD_CREADA_COORDINADOR`. Coordinador y administrador no pueden crear sesiones (403), así que esta plantilla no tiene flujo. Se deja la plantilla y el código como están; retirarlos sería un cambio aparte (servicio de Notificaciones y backend), no hace falta para la demo. |
| H-03 y decano de prueba | La cuenta de decano de prueba se activó el 19-dic (correo reenviado a las 20:06). Entraba con 403 por H-03 (cuenta nueva sin rol en el PDP); se le asignó el rol DECANO a mano desde «Seguridad UCO» y **ya entra** (panel sin facultad asignada). H-03 **sigue abierto en Seguridad**: se habló con su equipo y quedaron de arreglarlo; Asistencias no lo parcha. La pantalla de activación mostró `VCE_006` en lugar de su texto (probable catálogo de mensajes apagado): falta confirmarlo. |

**Pendientes anotados durante el 20-dic** (la lista vigente es 0.2)

1. El período 2026-2 termina el **30-dic**: si la presentación es después, extenderlo otra vez (mismo arreglo de N-01).
2. Ver en un flujo real del laboratorio la alerta de riesgo (un estudiante que quede entre el umbral de advertencia y el 20 %, creado por la app y no por SQL).
3. Confirmar en el buzón de pruebas la llegada de los 3 correos de festivo del 19-dic.
4. Confirmar por qué la activación mostró `VCE_006` (catálogo de mensajes apagado o falta el texto).
5. Guion: CIE-ADM-01 sigue sin mencionar los decanos sin facultad (H-59).
6. **[20-dic: hechos y mezclados en `develop`: BD #210 (`5f0b4ce`) y Frontend #221 (`02766d4`), CI en verde; ramas conservadas]** Cosméticos:
    - «Tienes N reclamos»: con 1 dice «Tienes 1 reclamo de asistencia pendiente». Frontend.
    - Institución con tilde: «Universidad Católica de Oriente» en la semilla 11 y migración 150 (up/down) para las BD con datos (el laboratorio la toma con `scripts\migrar.ps1 -Modo Estado` y luego `-Modo Aplicar`). Prueba `COSM_20DIC_01`. BD.
    - Menú del estudiante: entrada «Registrar Asistencia» a `/app/asistencia/pin` (la pantalla que ya abría el QR). Frontend.
    - «Guardar Facultad»: **no se reproduce**; el botón ya tiene nombre accesible (Chromium lo encuentra por rol y nombre). Se deja la E2E `e2e/nombres-accesibles.spec.ts` como guarda; sin cambio de código.
    - Ramas: BD `fix/cosmeticos-institucion-con-tilde` (`0358970`); Frontend `fix/cosmeticos-estudiante-reclamos-a11y` (`6f10ca4`, rebasada el 20-dic sobre `develop` e724fc2). Ninguno vive en los catálogos de mensajes o parámetros ni en Seguridad.
    - Pruebas: BD `DB GATE PASS` (1483/0, contenedor desechable, migración 150 bajada y subida); Frontend `npm run verify` OK (4798 pruebas, build de producción, matriz de HU) y Playwright 24/24.
    - Frontend #221: la primera CI falló solo por la compuerta de Sonar (21,9 % de líneas duplicadas en código nuevo, límite 3 %, por la entrada nueva del menú); se declaró como constante (`1cefed8`) y la segunda CI salió en verde.
    - **Laboratorio (20-dic, hecho):** respaldo `/var/opt/mssql/backup/gestionasistenciadb_pre_mig150_20261220.bak` en `sql_server_asistencias`. El registro de migraciones estaba vacío y `Baseline -SoloDetectadas` se niega por las parciales 62 y 70 (3 textos viejos de `CatalogoMensajeUsuario`: `ARC_003`, `ERR_CORRELACION_REQUERIDA`, `MQR_008`). Por decisión de Sergio: `Baseline -HastaVersion 149` (142 registradas sin ejecutar), Estado con la 150 como única pendiente y `Aplicar` (solo la 150). Queda 143/0/0 y la institución con tilde. Frontend del laboratorio con la imagen `asistencias-frontend:02766d4` (solo se recreó ese contenedor).
    - Ramas locales borradas; las remotas las borra Sergio a mano. Los 3 textos viejos de la 62 y la 70 siguen en el laboratorio (no se reaplicaron).
7. Deuda de BD: el seed 63 todavía siembra `ERR_DESCRIPCION_SESION_LONGITUD_INVALIDA`, retirada del backend en TD-034.
8. El token de Sonar del Frontend vence alrededor del 2027-03-18.
9. Lo de otros equipos (§6) sigue igual, con H-03 en Seguridad.

Cobertura de correos al 20-dic: de los 4 tipos sin flujo real del 15-dic, los 2 de festivo ya se comprobaron, la alerta
de riesgo está conectada pero sin verse en el laboratorio y `SESION_MANUAL_CREADA_COORDINADOR` queda descartada (27 tipos
vigentes de 28 plantillas).

## 0.5 Registro del 2026-12-18

Cada dato de esta sección se comprobó el 2026-12-18 contra GitHub y los repositorios. Lo que no tiene registro verificable
se marca como tal. Las secciones 1 a 7 conservan el estado del 15-dic con anotaciones **[18-dic]** donde cambió.

| Tema | Estado al 18-dic |
| --- | --- |
| Versiones | Los 4 repos en `develop`, local igual al remoto: BD `7ef27c3`, Backend `a759240`, Frontend `643c5cd`, Infra `87456e5`. CI de `develop` en verde en los cuatro. |
| Laboratorio | Corre esas mismas versiones (imágenes backend `a759240a`, frontend `643c5cd`). El período 2026-2 va hasta el **2026-12-30** en la BD del laboratorio. |
| `infra.ps1 verify` | **4/4 PASS** (secretos, contratos WORM, rutas por rol y términos retirados). El DRIFT de rutas por rol del 15-dic quedó resuelto con Infra #105. |
| Suite E2E de HU (`test_all_hus.ps1`) | **91 PASS · 0 FAIL · 1 SKIP** sobre esas imágenes (el SKIP es el cierre masivo HU170/171/174, omitido por diseño). **Reportado** por la sesión del 18-dic: el script solo imprime en consola y no deja registro en el repo. Se repite en la prueba de humo previa a la presentación. |
| Catálogo de textos (MessageUcoLab) | En `develop`: Infra #108 (781 textos en dos Excel de importación, `components/messages/catalogo-completo/`) y Backend #228 (fixture de mensajes al día con los seeds, 590 mensajes y 145 alias). |
| Fallos de CI del 18-dic | **De entorno, no de código.** Maven Central respondió 429 al bajar `org.webjars:swagger-ui` (Quality Gate de #227 y ArchUnit del Deep Scan en `a759240` y #228). `SqlStoredProcedureContractIT` falló por el orden de mezcla BD/backend (`@soloPeriodoVigente` de N-04 en #226 y #227). El token de Sonar del Frontend estaba vencido (403); los E2E sí pasaron. En el reintento todos salieron en verde. |

**PR revisados al 18-dic**

| PR | Estado |
| --- | --- |
| Infra #105, #106, #107 y #108 | Mezclados (rutas por rol, reclamo de HU010, N-05/N-06 y catálogo de textos). |
| Backend #226, #227, #228 y #229; BD #209; Frontend #217 | Mezclados (N-07, N-13, N-04, N-01, N-02 y N-09 a N-12; ver la tabla siguiente). |
| Frontend #216 (Dependabot, `@types/node` 22→26) | **Cerrado**: el proyecto corre en Node 22. |
| Frontend #218 (Dependabot ignora versiones mayores de `@types/node`) | **Abierto, pendiente del visto bueno de Sergio.** La rama ya está publicada; la CI estaba en curso al escribir esto. |
| AsistenciasUCO/AsistenciasUCO-Frontend #1 y AsistenciasUCO/AsistenciasUCO-DB #2 | Abiertos en los repos viejos de la organización (octubre, CI en rojo). Los decide su responsable; no afectan `develop`. |

**Hallazgos resueltos o decididos desde el 15-dic**

| Id | Estado | Dónde |
| --- | --- | --- |
| N-01 | **Resuelto**: el período 2026-2 termina el 2026-12-30 en la semilla y en el generador de datos. La CI de BD volvió a verde. | BD #209 |
| N-02 / N-02b | **Mezclado** | Backend #227 |
| N-04 | **Resuelto** con filtro por período vigente en el inicio del docente (no hace falta el cierre masivo de 2026-1). | Backend #226 (`d8d1ffb1`), BD #209, Frontend #217 |
| N-05 / N-06 | **Mezclado** | Infra #107 |
| N-07 | **Mezclado** | Backend #226, Frontend #217 |
| N-08 | **Decidido (Sergio, 17-dic)**: queda solo como reporte; las altas siguen en MAYÚSCULAS. | Sin cambio |
| N-09 a N-12 y los 4 detalles UX del 16-dic | **Mezclado** | Frontend #217 |
| N-13 | **Mezclado** (migración 147) | BD #209, Backend #226 |

**Sigue pendiente**

1. Visto bueno y mezcla del Frontend #218 (Dependabot). **[20-dic: mezclado el 19-dic]**
2. Repetir `test_all_hus.ps1` en la prueba de humo, para dejar registro del 91/0/1. **[20-dic: hecho el 19-dic, con log]**
3. El período 2026-2 termina el **30-dic**: si la presentación es después, hay que extenderlo otra vez (mismo arreglo de N-01).
4. Activación de la cuenta de decano de prueba con el enlace del buzón de pruebas (CIE-TRA): sin evidencia de que se haya hecho. **[20-dic: hecho el 19-dic; entra tras asignarle el rol a mano por H-03]**
5. Cobertura de correos: los 4 tipos sin flujo real comprobado (§4) siguen sin comprobar. **[20-dic: ver §0]**
6. Guion: CIE-ADM-01 sigue sin mencionar los decanos sin facultad (H-59).
7. Cosméticos abiertos: «Tienes N reclamos» sin singular, la institución sin tilde («Universidad Catolica de Oriente», viene de la semilla), el estudiante sin acceso directo a «Registrar asistencia» y el nombre accesible de «Guardar Facultad» (sin volver a verificar).
8. Deuda de BD: el seed 63 todavía siembra `ERR_DESCRIPCION_SESION_LONGITUD_INVALIDA`, retirada del backend en TD-034. El generador del catálogo la omite.
9. El token de Sonar del Frontend vence alrededor del 2027-03-18.
10. Lo de otros equipos (§6) sigue igual.

---

Laboratorio local (Docker, localhost), escenario `soportes` (backend + frontend en contenedores, Seguridad, PDP, ClamAV, MinIO,
servicio de Notificaciones con Gmail en modo de pruebas). Base de comparación: `RESULTADOS_PRUEBAS_2026-12-13.md` (informe local, no publicado).

## 1. Resumen ejecutivo

| Tema | Estado |
| --- | --- |
| Versiones probadas | `develop` de los 4 repos; backend con el PR #225 ya mezclado (d5392ef3; la imagen del laboratorio es su misma cabeza 2c23b51d) |
| Flujos funcionales por rol | Funcionan: administrador, decano, coordinador, docente y estudiante, también recorridos a mano en la interfaz web (§5.1) |
| Defectos de pantalla hallados en el recorrido | Corregidos en ramas locales sin publicar: N-09 a N-12, N-07, N-13, N-04 (pantalla) y 4 detalles UX (2026-12-16). Pendientes: N-08 (decisión) y el conteo de N-04 (dato del laboratorio). **[18-dic] Todo mezclado en `develop`; N-04 resuelto con filtro por período vigente; N-08 decidido (solo reporte).** |
| Toma de asistencia por QR y por PIN | Funciona (positivo y negativo) |
| Correos del sistema | 28/28 plantillas enviadas y entregadas por el canal; 24 de 28 tipos con flujo real comprobado |
| Suite E2E de HU (`test_all_hus.ps1 -RequiereSoportes`) | 76 PASS · 2 FAIL · 14 SKIP (el 13-dic: 91 · 0 · 1); los 2 FAIL son del script de prueba, no de la app. **[18-dic] 91 · 0 · 1 reportado (ver §0).** |
| Playwright `e2e-lab` (5 roles con PKCE real) | 6/6 |
| Error crítico abierto | **N-01: el período 2026-2 de los datos de prueba termina hoy (15-dic)** — desde mañana la demo no tiene período vigente. **[18-dic] Resuelto: 2026-2 va hasta el 30-dic (BD #209).** |

## 2. Errores críticos

| Id | Hallazgo | Impacto | Estado / propuesta |
| --- | --- | --- | --- |
| **N-01** | Los datos de prueba fijan el período 2026-2 del 2026-08-01 al **2026-12-15** y el 2027-1 empieza el 2027-02-01 (`GestioAsistenciaDB/scripts/datos-prueba/generar_datos_prueba.py`, `PERIODOS`). Hoy solo quedan 6 sesiones futuras. | Desde el 16-dic los tableros quedan sin período vigente y no hay sesiones donde tomar asistencia: la demo no se puede hacer. Ya hoy causa 13 de los 14 SKIP de la suite E2E (`SIN-MARGEN-PERIODO`) y la falla de `verificar_datos_prueba` (2 solicitudes de sesión esperadas, 1 creada: la segunda caía después del cierre, SES_035). | **Requiere decisión** (fecha de la presentación). Propuesta: extender el fin de 2026-2 (p. ej. al 2027-01-29) en el generador y recargar con `infra.ps1 datos-prueba cargar -Yes`. Es solo dato de laboratorio, no código. |

No se encontró ningún error crítico de la aplicación.

## 3. Corregido en esta jornada

| Id | Capa | Hallazgo | Corrección | Dónde |
| --- | --- | --- | --- | --- |
| N-02 | Backend (Notificaciones) | Todo rechazo SMTP 5xx se trataba como permanente, también los del **remitente** (535/530 5.7.x de autenticación y 550 5.4.5 de cuota diaria de Gmail). El 2026-12-11 entre 09:58 y 16:00 UTC, **359 avisos** quedaron `FALLIDA_DEFINITIVA` sin reintento. | Esos rechazos pasan a ser transitorios (se reintentan); el rechazo del destinatario (550 5.1.1) sigue siendo definitivo. Pruebas nuevas. Servicio: 155 pruebas, 0 fallas, cobertura cumplida. | Rama `fix/notificaciones-smtp-fallo-remitente` (commit 61628e29), **sin publicar** |
| N-02b | Backend (Notificaciones) | Dos pruebas de integración esperaban 27 plantillas; desde la migración V8 son 28 (la CI las omite sin Docker, por eso no se veía). | Esperado 27 → 28. | Misma rama (commit 74d12a4b) |
| N-03 | Datos del laboratorio | La versión 2 activa de la plantilla `ACTIVACION_CUENTA` (creada el 2026-12-10 por API) tenía el cuerpo con doble codificación («registrÃ³»); era igual a la v1. | Reactivada la v1 desde la pantalla del administrador (Configuración › Correo › historial). La ruta de la app conserva las tildes: el defecto vino de quien la cargó por API. | Laboratorio (sin código) |
| N-05 | Infra (script E2E) | `TD070-SSE-Evento` daba FAIL tras esperar 30 s aunque su fixture se hubiera omitido por falta de margen del período. | Si el motor no corrió, cierra el canal y se marca SKIP. | Rama Infra `fix/e2e-sse-omitir-sin-fixture` (dcf947e), sin publicar |
| N-06 | Infra (script de datos) | `datos-prueba cargar -Yes` borraba la base y **después** fallaba si faltaba `ASISTENCIAS_DATASET_PASSWORD`, dejando Seguridad sin aprovisionar. | La comprobación pasa al inicio, antes de tocar la base. | Misma rama Infra (6d9aa59) |
| N-09 | Frontend (admin) | Personas › Decanos: tras **Desactivar/Reactivar**, la fila perdía el correo y el tipo de documento (quedaba «—») hasta recargar: el PATCH responde el decano incompleto y la pantalla reemplazaba la fila entera. | De la respuesta solo se toma el estado. Prueba nueva. | Rama Frontend `fix/admin-decanos-fila-tras-estado` (a86a01d), sin publicar |
| N-10 | Frontend (admin) | Registrar decano › «Buscar en el directorio»: al elegir una persona con el formulario ya abierto, los campos mostraban **la persona elegida antes** (o quedaban vacíos la primera vez). La precarga ocurre en la respuesta HTTP y, con OnPush, no se repintaba. Se podía registrar a la persona equivocada. | Se marca la vista tras precargar. Prueba nueva que reproduce el caso (falla sin el arreglo). | Misma rama Frontend (a86a01d) |
| N-11 | Frontend (docente, coordinador) | Al proponer una cancelación (docente) o resolverla (coordinador) **no salía ningún aviso de éxito**: el backend envía `mensajeUsuario` dentro de `datos` y el front lo buscaba en la raíz. Se perdía también el aviso «la propuesta se envió a la decanatura» (RCN_015). Las pruebas existentes simulaban la forma equivocada. | Se lee `datos.mensajeUsuario` (con respaldo a la raíz). Pruebas nuevas con la forma real. | Misma rama Frontend (2aff77e) |
| N-12 | Frontend (estudiante) | Tablero del estudiante: «2,63 % de inasistencia» junto a «2 h de falta de **74 h**» (2/74 = 2,70 %). El porcentaje usa las horas programadas (76 h, regla de denominador del 2026-11-18) y la etiqueta las dictadas; «Mis materias» y el detalle ya estaban corregidos (H-16), el tablero no. | Misma base que «Mis materias»: «de 76 h programadas». Prueba nueva. | Misma rama Frontend (12b51a4) |

## 4. Documentado para revisar después (propio)

| Id | Severidad | Hallazgo | Nota |
| --- | --- | --- | --- |
| N-04 | Media | El panel de una docente de prueba lista en «Asignaturas a cargo – Período académico vigente» un grupo de 2026-1 (Programación I G01) que nunca se cerró, mientras «Alumnos matriculados» cuenta solo 2026-2: la suma de la lista (16) no cuadra con el total (12). Falla CIE-DOC-01. En la interfaz se ve además como **dos filas/opciones idénticas** «SIS-101 · Grupo 01 - Programación I» en el panel y en el selector de «Tomar asistencia», sin el período (la API sí trae `nombrePeriodoAcademico`; «Mis grupos» sí muestra la columna Período y cuenta 5). | Relacionado con el límite conocido «no filtran por período vigente» de PRUEBAS_LOCALES. Para la demo: cierre masivo de 2026-1 (CIE-ADM-11, destructivo; respaldar antes). **Pantalla corregida el 2026-12-16** (período visible en el panel y en el selector; ver §5.1). **Sigue abierto**: el KPI y la lista cuentan el grupo de 2026-1 sin cerrar; se resuelve con el cierre masivo de 2026-1 o con un filtro por período vigente en el backend (decisión pendiente). |
| HU010 (E2E) | Baja (script) | La suite radica el reclamo de HU010 sin indicar la toma; la API responde `REV_030` (correcto). | Ya corregido en Infra **#105/#106** (el #106 lo resuelve), sin mezclar. |
| Cobertura de correos | Baja | 4 tipos sin flujo real comprobado hoy: `ALERTA_RIESGO_INASISTENCIA` (nunca enviado en el historial del laboratorio), `FESTIVO_CLASES_CANCELADAS_DOCENTE/_ESTUDIANTE` y `SESION_MANUAL_CREADA_COORDINADOR`. Las alertas de hoy las creó la carga de datos directo en SQL (sin backend, sin correo). | El código los emite y la prueba de canal los entrega. Comprobarlos con período vigente (depende de N-01). **[20-dic]** Festivo: comprobados el 19-dic. Alerta de riesgo: conectada (HU013/HU026C), falta verla en el laboratorio. `SESION_MANUAL_CREADA_COORDINADOR`: descartada por DEC-065. |
| Guion | Doc | CIE-ADM-01 describe el KPI de decanos sin incluir los decanos sin facultad (decisión H-59 ya aplicada en `usp_consultar_kpis_institucion`). | Actualizar el texto del guion. |
| Cosmético | Baja | «Hoy a las 16:00:00» muestra segundos; la institución aparece como «Universidad Catolica de Oriente» (sin tilde) en un selector; el menú del estudiante no tiene acceso directo a «Registrar asistencia» (`/app/asistencia/pin`). | Los segundos quedaron **corregidos el 2026-12-16** (misma utilidad de la próxima clase). Lo demás sigue abierto. |
| Rutas por rol | Doc | `infra.ps1 verify` reporta DRIFT en rutas por rol. | Lo corrige Infra **#105**, sin mezclar. |
| N-07 | Media | Decano › Directorio › Grupos: la columna **HORARIO** sale siempre vacía; `GET /api/v1/decano/grupos` no devuelve horario (la pantalla lee `schedule`). **Corregido el 2026-12-16** sin cambio de BD (ya existía `uv_horario`): backend + frontend. Ver §5.1. |
| N-08 | Decisión | Los nombres que se escriben al registrar decanos o coordinadores quedan **en MAYÚSCULAS** («DECANA EXTRANJERA»), mientras los sembrados están en mayúscula inicial. Es deliberado desde agosto (`UsuarioRegistroDomain.normalizarNombre`, `toUpperCase`). | **Decidido 2026-12-17 (Sergio): queda solo como reporte.** No se cambia en este lote: las altas siguen en MAYÚSCULAS (`usp_sincronizar_usuario_interno`), la edición guarda tal cual y la carga de datos sigue en mayúscula inicial. |
| N-13 | Baja | Docente › grupo › «Decisiones pendientes»: la columna DOCUMENTO de un estudiante de prueba sale «—». **Corregido el 2026-12-16**: BD (migración 147) + backend; el frontend ya leía el campo. Ver §5.1. |
| Renovación del token | Observación | Cada ~5 min la SPA hace una redirección silenciosa a Keycloak y **recarga la página** (diseño F-03/H-72; solo se aplaza con marcas sin guardar). Durante una demo larga se pierde el filtro o la pestaña abierta. | Conocido; mencionarlo en la presentación o alargar el token de acceso del realm (Seguridad). |
| UX menores | Baja | Desactivar un decano no pide confirmación; tablas de Decanos y Justificaciones se cortan a 1024 px (columna derecha con desplazamiento horizontal); el botón «Guardar Facultad» no tiene nombre accesible; «Jueves 09:00:00» con segundos en la próxima clase del docente; «Tienes 1 reclamos». | **Corregidos el 2026-12-16**: confirmación al desactivar decano, tablas a 1024 px, hora sin segundos y «Tomar asistencia» en un clic (§5.1). Siguen abiertos: nombre accesible de «Guardar Facultad» y «Tienes 1 reclamos». |

## 5. Lo que se probó y funcionó

- **Inicio de sesión**: por usuario y por correo, redirección por rol, cierre de sesión (cierra todas las pestañas: sesión SSO compartida, CIE-TRA-06).
- **Administrador**: crear decano sin facultad y sin campo de contraseña (CIE-ADM-04) → correo `ACTIVACION_CUENTA` entregado; administración de plantillas de correo (historial, activar versión, vista previa); prueba de canal de los 28 tipos.
- **Docente**: abrir toma en modo QR (QR + PIN de 6 dígitos con rotación de 60 s y vencimiento al fin de la sesión).
- **Estudiante — QR**: abrir el enlace del QR registra la asistencia («¡Listo! Tu asistencia quedó registrada»; en BD `registradoPorEstudiante = 1`).
- **Estudiante — PIN**: PIN vigente registra la asistencia; PIN vencido → «El código QR o el PIN no es válido o ya venció»; PIN incompleto → «Ingresa los 6 dígitos del PIN.»; se descartan letras.
- **Coordinador**: panel, aprobar solicitud de sesión (correos `SESION_SOLICITUD_APROBADA_DOCENTE` y `SESION_MANUAL_CREADA_ESTUDIANTE`), resolver revisión de cancelación (`CANCELACION_APROBADA`, `CANCELACION_RESUELTA_DECANO`, `RETIRO_ESTUDIANTE_GRUPO`), asistencia del programa, indicadores, estudiantes, programa.
- **Decano**: panel, seguimiento (indicadores), períodos, revisiones de cancelación (consulta), directorio.
- **Correos reales de hoy**: todos `ENTREGADA` (88 en el día, 0 fallidos), redirigidos al buzón de pruebas.
- **Suites automáticas**: E2E de HU (76 PASS), Playwright e2e-lab 6/6, Notificaciones `verify` 155/0.

### 5.1 Recorrido por la interfaz web (por rol, con clics reales)

Se entró con cada usuario por Keycloak y se recorrió cada pantalla de su menú (y rutas forzadas por URL) revisando
respuestas de la API ≥ 400, avisos y textos sospechosos. **Ninguna pantalla dio error de API.**

| Rol / usuario | Qué se hizo en la interfaz | Resultado |
| --- | --- | --- |
| Administrador (1 usuario de prueba) | Todas las secciones; CIE-ADM-01 (KPI 4 facultades), 03 (facultad sin decano → validación), 06 (búsqueda en el directorio por servidor, 3 de 16), 07 (precarga sin campo de contraseña), 09 (cierre masivo sin período: botón deshabilitado), 12/13/14 (409 DEC_020, DEC_021, identidad cruzada; alta de decana con CE), desactivar/reactivar decano, auditoría (registra cada acción con su código), Seguridad (consola embebida) | OK; defectos N-09 y N-10 **corregidos**; desactivar decano ahora pide confirmación y la tabla de Decanos cabe a 1024 px (2026-12-16); N-08 sin tocar (decisión de Sergio). Parámetros y Mensajes muestran «no disponible» (componentes externos apagados en este escenario). |
| Decano (1 usuario de prueba) | Panel, programas, seguimiento, directorio (estudiantes, asignaturas, grupos), perfil; CIE-DEC-05/07/11/12/13 | OK; N-07 (horario vacío en directorio de grupos) **corregido el 2026-12-16** (ver abajo); UI_DEAN_COORDINADORES_004 (campo de contraseña) **ya resuelto**. |
| Coordinador (4 usuarios de prueba) | Aprobar solicitud de sesión y cancelación; **rechazar** una propuesta (un estudiante de un grupo compartido de Contaduría → le llegó a la coordinadora correcta); grupo duplicado → 409 claro; grupos compartidos en solo lectura; coordinador sin programa → todas sus rutas llevan a «sin programa»; doble rol coordinadora+docente → menú combinado, 13 pantallas sin error | OK; N-11 (sin aviso de éxito) **corregido**. |
| Docente (3 usuarios de prueba) | Panel, grupos, planilla (denominador 76 h = 38 sesiones no canceladas × 2 h), reclamos (rechazar exige observación; aprobar «Ausencia justificada» → correo entregado), decisión por inasistencia con confirmación, grupo ajeno por URL (se ignora, sin fuga), ventana cerrada antes de la clase (marcas y Guardar deshabilitados), **toma en vivo**: QR con PIN rotando cada 60 s, marcas manuales y Guardar | OK; **corregidos el 2026-12-16**: N-13 (documento en «Decisiones pendientes»), N-04 en pantalla (período visible; el conteo sigue abierto), «Tomar asistencia →» abre la sesión en un clic, hora de la próxima clase sin segundos y tabla de Justificaciones a 1024 px. |
| Estudiante (2 usuarios de prueba) | Panel, mis materias, alertas, reclamos, perfil; matrícula con PIN (letras filtradas; 999999 → 404 con mensaje claro); **registrar asistencia con el PIN** proyectado → «¡Listo! Tu asistencia quedó registrada» y el docente la ve como «Presente · QR / PIN»; ruta de otro rol → pantalla 403 sin cerrar la sesión | OK; N-12 **corregido**. |
| Transversal | Volver atrás tras cerrar sesión → login sin datos; cerrar sesión cierra la sesión SSO; correos de las acciones hechas en la interfaz (reclamo, propuesta, rechazo, resolución) → todos `ENTREGADA` | OK. Observación: cerrar sesión en el navegador invalidó también un token del mismo usuario obtenido aparte (401): la salida cierra todas sus sesiones (tema de Seguridad, no defecto). |

#### Correcciones del 2026-12-16 (ramas locales, sin push, PR ni merge)

| Id | Qué se corrigió | Prueba que fallaba antes | Rama y commit |
| --- | --- | --- | --- |
| N-07 | `GET /api/v1/decano/grupos` (y el detalle del grupo) devuelve `franjas` desde `uv_horario`; la columna HORARIO y el detalle muestran «Lun 08:00–10:00…». No hizo falta BD. | Backend: `AsignaturaPlanEstudioJpaRepositoryTest` (N07_*), `AsignaturaPlanConsultasInteractorTest`. Frontend: `course.service.spec`, `dean-grupo-detalle.component.spec` | Backend `fix/pruebas-finales-n07-n13` (c34ecb63); Frontend `fix/pruebas-finales-detalles-ui` (ced31b3) |
| N-13 | Los 3 SP paginados de revisiones de cancelación (coordinador, decano, docente) devuelven `numeroIdentificacionEstudiante` (de `uv_estudiante_identidad`); el backend lo publica. | BD: `test_culm001_c_revisiones` (THROW 58290–58292). Backend: `RevisionCancelacionJpaRepositoryTest`, `RevisionCancelacionControllersTest` | BD `fix/revisiones-documento-estudiante` (f104b51, migración 147); Backend misma rama (d3cb4c3e) |
| N-04 (pantalla) | El panel y el selector de «Tomar asistencia» muestran el período («… · 2026-1»), así las dos filas ya no son idénticas. | `overview-teacher`, `attendance-control` specs | Frontend (dbad6b4) |
| UX | «Tomar asistencia →» del panel abre la sesión directamente (antes pedía un segundo clic). | `attendance-control` (accion=tomar) | Frontend (dbad6b4) |
| UX | Próxima clase sin segundos («Jueves 09:00»). | `proxima-clase.util.spec` | Frontend (dee88ba) |
| UX | Desactivar un decano pide confirmación (reactivar no). Mensaje `UI_ADMIN_DECANOS_016` en el catálogo. | `admin-decanos.component.spec` | Frontend (c0de7d9, 927f2ad) |
| UX | Tablas de Decanos y Justificaciones caben a 1024 px (acciones en dos líneas; radicado bajo el estado). | E2E nueva `e2e/tablas-1024.spec.ts` (desbordaba 45 y 306 px) | Frontend (465b646) |

Frontend parte de `fix/admin-decanos-fila-tras-estado` (N-09 a N-12), así que `fix/pruebas-finales-detalles-ui` contiene ambas.

Verificación final: Backend `mvnw test` 6940 pruebas, 0 fallas; `clean package` OK. Frontend `npm run verify` OK
(4795 pruebas, chequeos y build de producción; se resincronizó la matriz de HU), lint OK, Playwright 23/23. BD: `DB GATE PASS`
(1480/0) en un contenedor desechable **con el fin del período semilla 2026-2 extendido al 2027-01-29 solo en ese contenedor**:
sin eso la suite aborta en `test_group_capacity_decoupling` (crea una sesión a 2 días de hoy, fuera del período que terminó el
15-dic). Ese fallo **también ocurre en `develop` desde hoy** y pondrá roja la CI de BD: es el mismo problema de N-01, pero en la
semilla `schema/seed/13_academico_asignaturas.sql`.

## 6. Corresponde a otros equipos

| Equipo | Pendientes | Nota de hoy |
| --- | --- | --- |
| Seguridad (Security Baseline) | TD-086, TD-124, TD-129; H-03 (cuentas nuevas sin rol en el PDP: error ya identificado; se habló con Seguridad y quedaron de arreglarlo). **[20-dic]** Sigue abierto; el decano de prueba ya entra con el rol asignado a mano | En el laboratorio el realm tiene el **MFA desactivado**: el inicio de sesión **no pide código por correo**. El flujo «código al correo» no se pudo probar aquí; lo habilita Seguridad. |
| Catálogo de Parámetros | TD-088, TD-091, TD-127, TD-128 | Sin novedades. |
| MessageUcoLab | TD-056, TD-089, TD-092 | Sin novedades (el envío real de correos lo hace el servicio propio de Notificaciones). |

## 7. Pendiente de cerrar

Estado al 18-dic y al 20-dic entre corchetes; la lista vigente de pendientes está en §0.2.

1. **N-01** **[18-dic: resuelto, BD #209; período 2026-2 hasta el 30-dic y CI de BD en verde]**: decidir la extensión del período y recargar los datos. Desde el 16-dic también afecta la **CI de BD**: la semilla `schema/seed/13_academico_asignaturas.sql` fija el fin de 2026-2 el 2026-12-15 y `test_group_capacity_decoupling` falla (ver §5.1).
2. **[18-dic: hecho, Backend #227, Infra #107 y Frontend #217 mezclados]** Publicar las ramas y abrir sus PR (sin mezclar): backend `fix/notificaciones-smtp-fallo-remitente`, Infra `fix/e2e-sse-omitir-sin-fixture` y Frontend `fix/admin-decanos-fila-tras-estado` (N-09 a N-12, 3 commits; pruebas unitarias en verde, falta `npm run verify` completo y desplegar la imagen en el laboratorio para verlo en pantalla).
3. **[18-dic: sigue pendiente, sin evidencia] [20-dic: hecho el 19-dic; rol DECANO asignado a mano por H-03]** Con el enlace de activación del buzón de pruebas: terminar la activación de la cuenta de decano de prueba (definir contraseña → iniciar sesión) y la verificación de correo (CIE-TRA). En el recorrido se desactivó y se volvió a activar: está **Activo**.
4. **[18-dic: hecho, Infra #105 y #106 mezclados]** Mezclar Infra #105 y #106 (los mezcla el responsable).
5. **[18-dic: 91 · 0 · 1 reportado; se repite en la prueba de humo para dejar registro]** Volver a correr `test_all_hus.ps1 -RequiereSoportes` después de N-01: se espera volver a 91 PASS.
6. **[18-dic: hecho, BD #209, Backend #226 y Frontend #217 mezclados]** Publicar y abrir PR (sin mezclar, con autorización de Sergio) de las ramas del 2026-12-16: BD `fix/revisiones-documento-estudiante`, Backend `fix/pruebas-finales-n07-n13`, Frontend `fix/pruebas-finales-detalles-ui` (incluye N-09 a N-12). Orden: BD → Backend → Frontend.
7. **[18-dic: resuelto con filtro por período vigente, Backend #226]** N-04: decidir entre cierre masivo de 2026-1 o filtro por período vigente para el conteo del panel del docente.
