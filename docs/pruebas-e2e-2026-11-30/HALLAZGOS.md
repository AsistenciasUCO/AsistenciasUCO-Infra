# Hallazgos de las pruebas E2E — 2026-11-30

Laboratorio: escenario `soportes` + `asis-cache` (Seguridad baseline, BD con 73 usuarios de prueba, MinIO, ClamAV, Redis,
Notificaciones en modo prueba hacia la bandeja Gmail de pruebas). Imágenes: Backend `db4936e0`, Frontend `51dec06`.
Respaldo previo: `/var/opt/mssql/backup/gestionasistenciadb_pre_e2e_20261130.bak`.

Severidad: **Bloqueante** (impide la demo o un flujo principal) · **Alta** (función principal incorrecta) ·
**Media** (función secundaria o error con salida alternativa) · **Baja** (texto, estética, usabilidad).

Este documento consolida Fase 1 (cinco roles), Fase 2 (flujos cruzados F-01 a F-14), activación de cuentas, infraestructura del laboratorio y Fase 3 (Parámetros y Mensajes), deduplicados. Las capturas se citan con ruta relativa a `evidencia\`; donde el
resultado original solo daba un comodín (`*`) se conserva tal cual.

## Resumen

| Severidad | Cantidad |
|---|---|
| Bloqueante | 0 |
| Alta | 9 |
| Media | 34 |
| Baja | 35 |
| **Total** | **78** |

| Capa probable (primera mencionada) | Cantidad |
|---|---|
| Frontend | 37 |
| Backend | 25 |
| Por decidir (negocio) | 6 |
| Componente externo (Catálogo/Mensajes) | 5 |
| BD | 3 |
| Infra | 1 |
| Datos de prueba | 1 |

Por estado (actualizado el 2026-12-04, tras mezclar a develop BD johnjduque/gestion-asistencia-db#181 y #182, Backend alejovh12/AsistenciasUCO#196, Frontend shesho22/AsistenciasUCO-Frontend#182 e Infra AsistenciasUCO/AsistenciasUCO-Infra#82):

| Estado | Alta | Media | Baja | Total | Hallazgos |
|---|---|---|---|---|---|
| Corregido | 6 | 29 | 29 | **64** | Todos los que dependen de Asistencias; 63 verificados en laboratorio y H-66 (documentación) mezclado en Infra. H-11 y H-29 se cerraron el 2026-12-04; H-17, H-18, H-19 y H-35 se mezclaron el 2026-12-03 |
| Externo | 1 | 3 | 4 | **8** | H-03, H-73, H-74 (Seguridad); H-36, H-64 (Catálogo de Parámetros); H-37, H-38, H-67 (MessageUcoLab). Reportes en `correcciones/REPORTES_EXTERNOS_2026-12-02.md`, pendientes de envío |
| No reproducible | 1 | 2 | 0 | **3** | H-07, H-34, H-42 |
| Por diseño | 1 | 0 | 0 | **1** | H-05 (DEC-077) |
| No es defecto | 0 | 0 | 2 | **2** | H-48, H-71 |
| **Total** | **9** | **34** | **35** | **78** | |

Las capas combinadas (p. ej. "Backend / Frontend") se cuentan por la primera mencionada; la ficha de cada hallazgo da el detalle. Notificaciones no tiene hallazgos propios: el único de correos (H-23) se cuenta como Backend porque el resultado no permite separar la causa. Las capas "Backend / integración" y "Componente externo" se cuentan por la primera mencionada.

No hay hallazgos Bloqueantes en la lista final: el único bloqueo observado (H3P-01, nadie podía iniciar sesión) fue el síntoma del alias duplicado de Redis y quedó como H-09 (Alta, corregible y con contención conocida: reiniciar el PDP). Aun así, H-03 y H-04 impiden que una cuenta creada por la aplicación pueda entrar, lo que afecta cualquier demo que cree usuarios en vivo. Quedan fuera de la lista los comportamientos correctos verificados (aislamiento por rol, 403, cierre de sesión sin tokens en storage, SSE sin polling ni token en la URL, regla del 20 % sin cancelación automática y decano solo consulta).

### Los 5 más importantes para la demo

Estado al 2026-12-03: H-09, H-04 y H-02 están corregidos y verificados; H-07 no se reprodujo en develop (H-08, su acta, está corregido); H-03 queda en manos del equipo de Seguridad. La lista conserva la priorización original de la campaña.

1. **H-09** — Alias `redis` duplicado en `asis-red`: puede cortar el login (503) al cambiar de escenario y resta validez a las pruebas de tiempo real de las Fases 1-2, que deben revalidarse.
2. **H-03** — Un docente (o coordinador, decano) creado por la aplicación se activa pero recibe 403: el perfil del PDP nunca se reconcilia.
3. **H-04** — El estudiante del alta pública por QR no puede entrar (UPDATE_PASSWORD por clave temporal). Al corregirlo caerá en H-03.
4. **H-07** — Cierre masivo mudo ante errores (más el acta incoherente H-08): es una acción irreversible y parece no hacer nada.
5. **H-02** — Solicitudes extraordinarias vencidas se aceptan, se aprueban y se notifican a los estudiantes como nueva sesión en una fecha pasada.

También importantes: H-01 (revisiones de cancelación no aparecen en vivo), H-05 (grupos de asignatura compartida), H-24 (conteos y estudiantes sin grupo), H-06 (cambios de catálogos sin auditoría), H-10 (PIN rotado vigente ~80 s) y H-16 (etiqueta de horas frente al porcentaje).

## Tabla de hallazgos

| ID | Severidad | Rol | Caso | Capa probable | Resumen | Evidencia | Estado |
|---|---|---|---|---|---|---|---|
| H-01 | Alta | Coordinador, Docente | F-04, F-08 | Frontend (o Backend si el evento no se emite) | **Las revisiones de cancelación no se actualizan en tiempo real.** Contador y lista de revisiones del coordinador no cambian sin recargar tras la propuesta del docente (ni el docente ve el cierre). | `evidencia/fase2/*-f04-sandra.png` | Corregido (verificado en laboratorio) |
| H-02 | Alta | Docente, Coordinador, Decano, Estudiante | R-DOC-08, R-COO-20, F-01 | Backend | **Se aceptan, aprueban y notifican solicitudes de sesión extraordinaria con fecha pasada.** El sistema acepta solicitudes con fecha pasada, permite aprobarlas y envía correos de "Nueva sesión" a los estudiantes para una fecha ya transcurrida. | `evidencia/docente/4856445-planilla-tras-solicitudes.png` | Corregido (verificado en laboratorio) |
| H-03 | Alta | Docente, Coordinador (cuentas creadas por la aplicación) | ACT-1c, F-06 | Componente externo (Seguridad: asignar el rol en el PDP al crear la cuenta) | **Docente recién activado recibe 403 al iniciar sesión (perfil del PDP no reconciliado).** Keycloak autentica a `e2e.docente.alta@uco.edu.co` pero la SPA vuelve a /login con 403: la persona no tiene perfil ni rol en el PDP. | `evidencia/activacion/1731297-activacion-3-login-fallo.png` | Externo (Seguridad; reporte redactado en `correcciones/REPORTES_EXTERNOS_2026-12-02.md`, pendiente de envío) |
| H-04 | Alta | Estudiante (público) | ACT-2c, F-05 | Backend | **Estudiante del alta pública por QR no puede entrar: Keycloak exige "Update password" tras verificar el correo.** La clave que elige el estudiante se fija en Keycloak como temporal (`UPDATE_PASSWORD`) y la verificación del correo no la vuelve definitiva. | `evidencia/activacion/1891264-activacion-7-estudiante-login-fallo.png` | Corregido (verificado en laboratorio) |
| H-05 | Alta | Coordinador | R-COO-06 | Backend / BD (validación de responsable) y Frontend (selector) | **El coordinador de un programa puede crear grupos de una asignatura compartida que gestiona otro programa.** `lina.agudelo` (Psicología) creó un grupo de "Ética y Humanismo" (compartida, responsable Sistemas) con respuesta 201. | `evidencia/coordinador/3821625-grupo-compartida.png` | Por diseño (DEC-077) |
| H-06 | Alta | Administrador | F3-12 (parámetros y mensajes), F3-04 | Backend / integración | **Los cambios en el Catálogo de Parámetros, en Mensajes y en las plantillas de correo no quedan en la auditoría de la aplicación.** La auditoría de la aplicación (HU172) no registra ediciones de parámetros, mensajes ni plantillas hechas desde los componentes externos, ni los PUT rechazados. | `evidencia/fase3-mensajes/4709253-f12-auditoria.png` | Corregido (verificado en laboratorio) |
| H-07 | Alta | Administrador | F-13 | Frontend | **La pantalla de Cierre masivo no muestra el mensaje de error del backend.** Ante 409 (`RCN_012` pérdidas pendientes, `PER_009` período ya cerrado) el diálogo se cierra y no se muestra ningún mensaje. | `evidencia/fase2/9980172-f13-intento1.png` | No reproducible (develop 2026-12-01) |
| H-08 | Alta | Administrador | F-13 | Backend / BD (SP de cierre) y/o resumen | **Acta del cierre masivo incoherente: 0 materias consolidadas y 0 reprobados.** Tras aprobar una cancelación por pérdida (26,47 %), el cierre reporta 18 aprobados al 100 % y 0 reprobados. | `evidencia/fase2/0102460-f13-alejandro.png` (texto de la tabla del historial) | Corregido (verificado en laboratorio) |
| H-09 | Alta | Todos (infraestructura del laboratorio) | HI-01, H3P-01, F-08 | Infra | **Alias de red `redis` duplicado en `asis-red`: el PDP y el Backend pueden usar el Redis equivocado.** `asis-cache-redis` declara el alias `redis`, igual que el Redis de Seguridad; el DNS de Docker puede devolver cualquiera de los dos. | Sin captura (ver `resultados/infra.md`) | Corregido (verificado en laboratorio) |
| H-10 | Media | Docente, Estudiante | F-02 | Backend (tolerancia de la ventana de rotación) | **El PIN de asistencia rotado sigue vigente más de 60 s.** Un PIN mostrado a las 22:57:48 y rotado a las 22:58:48 se aceptó ~80 s después. | `evidencia/fase2/7552293-f02-mateo-pin-viejo.png` | Corregido (verificado en laboratorio) |
| H-11 | Media | Docente | F-02 | Frontend | **"Proyectar QR" cierra y abre tomas sin confirmación.** Con una toma QR abierta, "Proyectar QR" cierra la toma y crea otra sin el diálogo de "Nueva toma". | `evidencia/fase2/7018701-f02-nueva-toma.png` (referencia del diálogo de Nueva toma) | Corregido (verificado en laboratorio el 2026-12-04) |
| H-12 | Media | Estudiante | R-EST-17, F-02 | Frontend | **El formulario QR/PIN no muestra el mensaje del backend ante token o PIN inválido.** `/app/asistencia/qr` muestra el formulario de PIN y dispara `POST /estudiante/asistencia-qr` con 404 sin que el usuario vea el motivo. | `evidencia/estudiante/3930652-R-EST-17-qr.png` | Corregido (verificado en laboratorio) |
| H-13 | Media | Estudiante | R-EST-11 | Frontend (o contrato de la respuesta) | **El folio del reclamo no es visible para el estudiante.** La lista "Mis Reclamos" no muestra el folio `REC-XXXXXXXX` que sí ve el docente. | `evidencia/estudiante/3739999-tomas.arango-reclamos-lista.png` | Corregido (verificado en laboratorio) |
| H-14 | Media | Estudiante | R-EST-12 | Backend (plantilla/respuesta) o Frontend | **Reclamo rechazado sin aviso de decisión definitiva ni de apelación externa.** La respuesta de rechazo no indica que la decisión es definitiva dentro de la plataforma ni que la apelación es externa (regla 1.3.5, HU146). | `evidencia/estudiante/3746326-sofia.ramirez-reclamos-lista.png` | Corregido (verificado en laboratorio) |
| H-15 | Media | Estudiante | F-03 | Frontend | **Un adjunto rechazado se descarta en silencio y el reclamo se radica sin soporte.** Tras rechazar el archivo en el cliente, "Radicar Reclamo" sigue habilitado y el reclamo se envía "Sin soportes". | `evidencia/fase2/1110642-f03-eicar.png` | Corregido (verificado en laboratorio 2026-12-03) |
| H-16 | Media | Estudiante, Docente, Coordinador | R-EST-02, R-EST-04, R-DOC-04, F-04 | Backend (base del denominador) o Frontend (etiqueta) | **Etiqueta de horas y porcentaje de inasistencia inconsistentes entre pantallas.** La etiqueta "de X h dictadas" usa un denominador distinto al del porcentaje (horas programadas), y algunas alertas muestran dos cifras distintas para el mismo caso. | `evidencia/estudiante/3705921-santiago.restrepo-dashboard.png` | Corregido (verificado en laboratorio 2026-12-03) |
| H-17 | Media | Decano | R-DEC-06, R-DEC-15 | Backend (KPI/comparativa del decano) — confirmar criterio | **El alumno con cancelación aprobada no figura como "En pérdida" en el decano.** Kevin Londoño (cancelación aprobada, 25,71 %) aparece en la bandeja pero la comparativa de TDS muestra "EN PÉRDIDA 0". | `evidencia/decano/3898067-R-DEC-15-detalle-kevin.png` | Corregido (mezclado el 2026-12-03 en BD #183, Backend #197 y Frontend #183; verificado en laboratorio) |
| H-18 | Media | Estudiante | R-EST-19 | Backend (filtro por estado de matrícula) o expectativa del plan | **Materias en CI o retiradas no aparecen en Mis Materias del estudiante.** El estudiante no ve la materia cancelada por inasistencia (CI), la retirada ni el período 2026-1 pendiente. | `evidencia/estudiante/3832370-R-EST-19-kevin-materias.png` | Corregido (mezclado el 2026-12-03 en BD #183, Backend #197 y Frontend #183; verificado en laboratorio) |
| H-19 | Media | Docente, Coordinador | F-04 | Por decidir (negocio) | **Tras el rechazo del coordinador el docente no puede volver a proponer la cancelación.** El caso queda cerrado y el hub muestra "No hay decisiones pendientes" para Brayan (22,22 %). | `evidencia/fase2/7930109-f04-rechazada.png` | Corregido (mezclado el 2026-12-03 en BD #183, Backend #197 y Frontend #183; verificado en laboratorio) |
| H-20 | Media | Docente | R-DOC-18 | Frontend | **La decisión de inasistencia abre con "Mantener matrícula activa" preseleccionada.** El modal "Decisión de Inasistencia" tiene el radio `MANTENER` marcado de entrada. | `evidencia/docente/4774904-cardenas-modal.png` | Corregido (verificado en laboratorio) (con respuesta simulada) |
| H-21 | Media | Docente | R-DOC-08 | Backend (y formulario del frontend, que solo valida fin > inicio) | **Una sesión extraordinaria de 17 horas se acepta.** No hay tope de duración al solicitar una sesión extraordinaria. | `evidencia/docente/3944809-nsesion-duracion_excesiva.png` | Corregido (verificado en laboratorio) |
| H-22 | Media | Docente | R-DOC-08 | Backend (DTO de resumen) / Frontend | **Los contadores del hub y la planilla incluyen solicitudes no aprobadas.** Las solicitudes con fecha pasada cuentan como "ejecutadas" sin haberse dictado. | `evidencia/docente/4880013-planilla-42.png` | Corregido (verificado en laboratorio) |
| H-23 | Media | Docente, Estudiante | F-10 | Backend / Notificaciones | **Reprogramar una sesión no envía correo a los estudiantes (cancelar sí).** La reprogramación de la sesión del 09/12/2026 no generó ningún correo, mientras la cancelación del 14/12 sí generó "Clase cancelada". | Gmail de pruebas (sin captura en carpeta); hora de la acción 2026-11-30T22:44:31 (ver `resultados/fase2-correos.md`) | Corregido (verificado en laboratorio) |
| H-24 | Media | Administrador, Coordinador | R-ADM-08, R-COO-01, R-COO-13, F-07 | BD / Backend (vista o SP del padrón filtra por matrícula) | **Un estudiante sin grupos no aparece en los listados y los conteos no coinciden (Miguel Rojas).** `miguel.rojas` (sin grupos) no aparece en Personas > Estudiantes del administrador ni en el padrón del coordinador, y las tarjetas se contradicen (41/42 y 6/5). | `evidencia/admin/*-R-ADM-08.png` | Corregido (verificado en laboratorio) |
| H-25 | Media | Docente | R-DOC-07 | Frontend (cálculo del contador) o Backend (total) | **El padrón sigue contando al retirado en los cupos.** Tras retirar a un estudiante, la lista de grupos baja a 2/3 pero el padrón mantiene "3 de 3 Cupos" y "Matrícula 3". | `evidencia/docente/4364038-retiro-ok.png` | Corregido (verificado en laboratorio 2026-12-03) |
| H-26 | Media | Docente | R-DOC-17 | Backend | **Un documento numérico mayor a 2.147.483.647 devuelve error genérico en la matrícula manual.** La búsqueda por documento convierte a entero de 32 bits y falla con 400 genérico para documentos largos (PEP/CE). | Sin captura (resultado de consola/red; ver `resultados/docente.md`) | Corregido (verificado en laboratorio) |
| H-27 | Media | Docente, Coordinador, Decano (cuentas nuevas) | ACT-3a | Frontend / Backend | **Un enlace de activación ya usado vuelve a mostrar el formulario.** Reabrir el `#token` de activación muestra "Defina la contraseña" en lugar de un mensaje de enlace usado o inválido, como sí ocurre en la verificación. | `evidencia/activacion/1906670-activacion-8-activar-cuenta-2da.png` | Corregido (verificado en laboratorio) |
| H-28 | Media | Administrador, Docente | R-ADM-08, R-ADM-10, R-ADM-11, R-DOC-05 | BD (collation/LIKE) o Backend | **Las búsquedas distinguen tildes.** Buscar sin tilde devuelve 0 resultados aunque el registro exista; con tilde sí. | `evidencia/admin/*-R-ADM-10-liliana.png`; resto de casos en `resultados/docente.md` y `resultados/admin.md` | Corregido (verificado en laboratorio) |
| H-29 | Media | Administrador, Coordinador | R-ADM-19, R-COO-04, R-COO-16, R-COO-17 | Backend (catálogo de mensajes / traducción de DBCODE) | **Mensaje genérico y sin tilde en los conflictos 409.** Varios rechazos de negocio muestran "La operacion genera un conflicto con el estado actual." en lugar de la causa. | `evidencia/admin/*-R-ADM-19-elim-2026-2.png` | Corregido (5 de 5 casos verificados el 2026-12-04) |
| H-30 | Media | Administrador | R-ADM-08 | Backend / Frontend (DTO sin campo de verificación) | **No se distingue "correo sin verificar" y la búsqueda no cubre el correo.** Ni la lista ni la ficha de estudiante indican si el correo está verificado, y el buscador solo acepta nombre o documento. | `evidencia/admin/3757173-R-ADM-08-jeronimo.png` | Corregido (verificado en laboratorio) |
| H-31 | Media | Coordinador | R-COO-14 | Backend / BD (y Frontend) | **El plan de estudio acepta años sin rango razonable (1800, 20271).** Solo se rechazan vacío, 0 y negativos. | `evidencia/coordinador/3911408-plan-1800.png` | Corregido (verificado en laboratorio) |
| H-32 | Media | Coordinador, Docente | R-COO-03, R-COO-05 | Frontend (y Backend si no filtra por período) | **La pestaña Grupos del coordinador no tiene búsqueda ni selector de período y mezcla períodos.** La lista mezcla 2026-1 y 2026-2 sin columna período; el mismo grupo parece repetido. | `evidencia/coordinador/3854910-lista-p2.png` | Corregido (verificado en laboratorio 2026-12-03) |
| H-33 | Media | Coordinador | R-COO-05 | Frontend / Backend | **El filtro "Carácter" no se aplica a "Grupos del período".** Solo filtra el catálogo curricular, no la tabla de grupos. | `evidencia/coordinador/5258124-materias-catalogo.png` | Corregido (verificado en laboratorio 2026-12-03) |
| H-34 | Media | Coordinador | R-COO-04 | BD / Backend (generación de sesiones) | **Un grupo nuevo parece generar sesiones del día ya transcurridas y baja el cumplimiento.** Tras crear dos grupos a las ~22:00, "Vencidas sin registro" pasó de 0 a 3 y "Cumplimiento" de 100 % a 98,78 %. | `evidencia/coordinador/3697466-grupo-calculo.png` | No reproducible (causa distinta) |
| H-35 | Media | Administrador | F3-06, F3-07, F3-08 | Frontend / Backend (ParametroEdicionCapacidad) y decisión de producto | **La "vista de respaldo" de parámetros invita a editar, pero el backend rechaza toda escritura (409 PRM_010).** Con el Catálogo caído la UI habilita Guardar con valores fuera de rango y el rechazo llega como 409 genérico; además los parámetros de negocio de asistencia no son editables por ninguna vía. | `evidencia/fase3-parametros/3626091-f06-guardar-7.png` | Corregido (mezclado el 2026-12-03 en BD #183, Backend #197 y Frontend #183; verificado en laboratorio) |
| H-36 | Media | Administrador | F3-07 | Componente externo (Catálogo de Parámetros) / Backend | **El Catálogo de Parámetros guarda texto no numérico y rangos absurdos sin validar.** `MATRICULA_QR.LIMITE_IP_POR_MINUTO` aceptó "abc", "-5" y "0" y el backend no reportó error. | `evidencia/fase3-parametros/` (f07b-abc | Externo (Catálogo de Parámetros; reporte redactado en `correcciones/REPORTES_EXTERNOS_2026-12-02.md`, pendiente de envío). Defensa en el backend: valor por defecto ante valores inválidos (PR alejovh12/AsistenciasUCO#196) |
| H-37 | Media | Administrador | F3-03 | Componente externo (MessageUcoLab) / Backend | **MessageUcoLab guarda HTML y marcadores sin cerrar sin sanear ni advertir.** Un mensaje con `<b>..</b><script>alert(1)</script>` o `{nombre E2E prueba` se acepta y se guarda tal cual. | `evidencia/fase3-mensajes/4322482-f03-html.png` | Externo (MessageUcoLab; reporte redactado en `correcciones/REPORTES_EXTERNOS_2026-12-02.md`, pendiente de envío) |
| H-38 | Media | Administrador | F3-03 | Componente externo (MessageUcoLab) | **Eliminar un mensaje es irreversible con un solo confirm nativo y sin historial.** Los botones de eliminar son un control de 1 clic con `confirm` del navegador y la baja no deja historial; provocó el incidente de la prueba (ver datos modificados). | Sin captura específica (ver `resultados/fase3-mensajes.md`) | Externo (MessageUcoLab; reporte redactado en `correcciones/REPORTES_EXTERNOS_2026-12-02.md`, pendiente de envío) |
| H-39 | Media | Docente, Coordinador, Estudiante | F-01, F-03, F-08, F-10, F-11 | Frontend (no escucha el evento) o Backend (evento faltante) | **Listas y estados que no reaccionan a los eventos SSE.** Los contadores del menú cambian en 3-5 s pero varias listas y estados solo se actualizan al recargar. | `evidencia/fase2/5846710-f01-docente.png` | Corregido (verificado en laboratorio 2026-12-03) |
| H-40 | Media | Estudiante (público) | F-05 | Backend | **El registro público revela si un documento o correo ya existe.** El formulario de alta por QR permite enumerar cuentas sin autenticar. | `evidencia/fase2/6338991-f05-dup-doc.png` | Corregido (verificado en laboratorio) |
| H-41 | Media | Estudiante | F-05 | Backend | **No hay límite de intentos de PIN de matrícula.** Seis PIN inexistentes seguidos dan siempre el mismo rechazo, sin bloqueo ni espera, con un PIN de 6 dígitos. | `evidencia/fase2/6423904-f05-pin-ya-cuenta.png` (contexto) | Corregido (verificado en laboratorio) |
| H-42 | Media | Estudiante | F-03 | Backend / Infra (ClamAV) | **EICAR incrustado en un PDF se acepta como "analizado correctamente" (no concluyente).** Un PDF con la cadena EICAR en el cuerpo se acepta y queda como soporte descargable. | `evidencia/fase2/1189091-f03-eicar-pdf.png` | No reproducible |
| H-43 | Media | Decano | R-DEC-06 | Frontend | **Seguimiento > Indicadores del decano no tiene estado de error, reintento ni indicador de carga.** Con un 500 simulado solo aparece un toast y el panel queda en blanco; con respuesta lenta tampoco hay indicador. | `evidencia/decano/3948951-R-DEC-06-error-500.png` | Corregido (verificado en laboratorio) |
| H-44 | Baja | Docente | R-DOC-14, F-02 | Frontend | **Etiquetas inconsistentes en la toma de asistencia.** Se alternan "Presente/Falta/Excusa", "Asistencia Normal/Sin Justa Causa/Excusa" con botón "Ausente" y AN/SJC/EX en la planilla; además la toma manual dice "N estudiante(s) por validar: no lograron registrarse con el QR o el PIN". | `evidencia/docente/4604577-gca-hoy.png` | Corregido (verificado en laboratorio; PR shesho22/AsistenciasUCO-Frontend#179) |
| H-45 | Baja | Estudiante | R-EST-17 | Frontend | **El campo PIN acepta letras.** El campo conserva "abc123" sin restricción; no se demostró un rechazo visible. | Sin captura específica (ver `resultados/estudiante.md`) | Corregido (verificado en laboratorio) |
| H-46 | Baja | Docente | R-DOC-09, F-10 | Frontend | **El menú de una sesión ofrece acciones que no aplican.** Una sesión cancelada ofrece "Tomar asistencia" y "Proyectar QR / PIN"; una ya ejecutada ofrece "Cancelar sesión" (el backend la rechaza bien). | Sin captura específica (ver `resultados/docente.md`) | Corregido (verificado en laboratorio) |
| H-47 | Baja | Estudiante | R-EST-14, F-03 | Por decidir (negocio) | **El plazo de reclamo mostrado es de 6 días y el plan dice 5.** La sesión 03/08 vence el 09/08; el plan habla de 5 días. | Sin captura específica | Corregido (verificado en laboratorio 2026-12-03) |
| H-48 | Baja | Docente, Estudiante, Coordinador | F-04 | Por decidir (negocio) | **Al rechazar la propuesta de cancelación solo se notifica al docente.** El estudiante (Brayan) nunca supo de la propuesta, por lo que el rechazo no le llega. | Gmail de pruebas; hora 2026-11-30T23:05:30 (ver `resultados/fase2-correos.md`) | No es defecto (decisión 2026-12-02: no se avisa al estudiante) |
| H-49 | Baja | Docente | F-04 | Frontend / catálogo de mensajes | **El texto de confirmación de la propuesta menciona al decano como decisor.** "...enviará la solicitud al coordinador o decano para que evalúe y decida..." contradice la decisión del 2026-11-18 (decano solo consulta). | `evidencia/fase2/7775908-f04-confirm.png` | Corregido (verificado en laboratorio) |
| H-50 | Baja | Docente | F-13 | Frontend | **Aviso "grupo no habilitado para matrícula" al abrir decisiones de un grupo cerrado.** Al abrir las decisiones de Fundamentos de Administración (2026-1) aparece un aviso sin relación con la acción. | Sin captura específica | Corregido (verificado en laboratorio) |
| H-51 | Baja | Docente | F-10 | Frontend | **Reprogramar el horario de una sesión no muestra confirmación.** El cambio se aplica sin mensaje de éxito. | `evidencia/fase2/6688560-f10-mateo.png` (contexto) | Corregido (verificado en laboratorio) |
| H-52 | Baja | Estudiante | F-05 | Por decidir (negocio) | **Las matrículas por PIN no generan correo.** Las matrículas por PIN (carlos.zapata, tomas.arango, laura.cardona) no enviaron confirmación. | Gmail de pruebas (ver `resultados/fase2-correos.md`) | Corregido (verificado en laboratorio 2026-12-03) |
| H-53 | Baja | Administrador | F-06, F-07 | Frontend / Backend | **Códigos crudos en avisos y nombre en mayúsculas.** "La cuenta de acceso quedó en estado PENDIENTE_VERIFICACION." y el decano nuevo se lista como "PRUEBA DECANO ALTAPRUEBA". | `evidencia/fase2/8216627-f06-decano-form.png` | Corregido (verificado en laboratorio) |
| H-54 | Baja | Estudiante (público) | R-EST-18 | Backend (mensaje de validación) y Frontend (prefijo) | **Mensaje técnico y doble punto ante token inválido de matrícula QR.** "Error en datos del formulario: Campo 'token': El código de matricula no es válido.." | `evidencia/estudiante/3908898-R-EST-18-qr-token-invalido.png` | Corregido (verificado en laboratorio) |
| H-55 | Baja | Docente, Coordinador, Decano (cuentas nuevas) | ACT-1d | Frontend | **La página de activación no muestra el usuario de acceso.** Tras activar, el usuario de acceso hubo que adivinarlo; el intento por username falló en Keycloak ("Invalid username or password"). | `evidencia/activacion/1685202-activacion-2-resultado.png` | Corregido (verificado en laboratorio 2026-12-03) |
| H-56 | Baja | Docente | R-DOC-05 | Frontend / Backend | **"Docente titular" vacío en Info y alumnos.** El campo aparece sin valor. | `evidencia/docente/3596176-info.png` | Corregido (verificado en laboratorio) |
| H-57 | Baja | Coordinador | R-COO-15 | Frontend | **Inactivar un plan de estudio no pide confirmación.** Un clic inactiva el plan; otras acciones equivalentes sí tienen diálogo. | `evidencia/coordinador/4635084-plan-2024-dialogo.png` | Corregido (verificado en laboratorio) |
| H-58 | Baja | Coordinador | R-COO-26 | Frontend | **Un plan de otro programa queda en "Cargando…" en vez de acceso denegado.** La API responde 403/404 pero la UI queda indefinidamente en "Cargando información del plan de estudio…". | `evidencia/coordinador/5546536-plan-ajeno-editar.png` | Corregido (verificado en laboratorio; PR shesho22/AsistenciasUCO-Frontend#179) |
| H-59 | Baja | Administrador | R-ADM-01, R-ADM-23 | Backend (denominador) | **Cifras de universo inconsistentes en las tarjetas del administrador.** "Decanos en ejercicio 4 de 4" con 5 decanos listados; "Docentes con grupo activo 14 de 14" con 15 docentes con vínculo activo (16 en total). | `evidencia/admin/3522769-R-ADM-01.png` | Corregido (verificado en laboratorio) |
| H-60 | Baja | Administrador | R-ADM-04, R-ADM-05 | Frontend / plan de pruebas | **La facultad exige decano y el nombre se corta en 50 caracteres sin aviso.** El formulario "Nueva Facultad" marca decano como obligatorio; el plan esperaba crearla sin decano. | `evidencia/admin/3775637-R-ADM-04-form.png` | Corregido (verificado en laboratorio) |
| H-61 | Baja | Coordinador | R-COO-23 | Frontend | **El menú del coordinador sin programa muestra todos los ítems aunque redirigen.** Con `mauricio.quintero` y `claudia.montoya` toda ruta lleva a `/app/coordinador/sin-programa`. | Sin captura específica | Corregido (verificado en laboratorio) |
| H-62 | Baja | Administrador | R-ADM-21, F-12 | Backend / Frontend | **Auditoría: filtro de acción exacto, sin filtro por usuario y sin algunas entradas.** "PARAMETRO" o "FACULTAD" parciales dan 0; solo coincide el nombre completo (`ACTUALIZAR_PARAMETRO`); no hay filtro por usuario (sí acción, correlación, resultado y tipo). No hay entradas de ajuste de horario de sesión, registro de coordinador ni matrículas por PIN/alta pública. | `evidencia/admin/4326760-R-ADM-21.png` | Corregido (verificado en laboratorio) |
| H-63 | Baja | Decano | R-DEC-16 | Datos de prueba / Por decidir (negocio) | **Alta de programa del decano bloqueada si la facultad no tiene coordinadores disponibles.** "No hay coordinadores disponibles" en la facultad de Salud; el decano no puede crear un coordinador desde ese formulario. | Sin captura específica (ver `resultados/decano.md`) | Corregido (verificado en laboratorio 2026-12-03) |
| H-64 | Baja | Administrador | F3-05 | Componente externo (Catálogo de Parámetros) | **La cabecera del Catálogo dice "Producción" mientras se editan valores del ambiente Desarrollo.** "Ambiente autorizado: Producción" frente a los valores que lee el backend (Desarrollo); además `RED.PROXIES_CONFIABLES` no tiene metadato (21 parámetros, 20 valores). | `evidencia/fase3-parametros/2395087-tab-Metadatos.png` | Externo (Catálogo de Parámetros; reporte redactado en `correcciones/REPORTES_EXTERNOS_2026-12-02.md`, pendiente de envío) |
| H-65 | Baja | Estudiante (público) | F3-11 | Backend | **Un parámetro deshabilitado se informa como 404 RESOURCE_NOT_FOUND.** Con `MATRICULA_QR.HABILITADA=false` la validación de matrícula responde 404 "La matrícula por código no está disponible en este momento.". | `evidencia/fase3-parametros/` (f11-editado | Corregido (verificado en laboratorio) |
| H-66 | Baja | Administrador | F3-03, F3-05 | Por decidir (negocio) / documentación | **El plan y la documentación no coinciden con lo que ofrecen el Catálogo y MessageUcoLab.** El plan habla de `asistencias:<modulo>:<parametro>`, editable/no editable, códigos `messages:user:<CODIGO>` y etiqueta `es`; las herramientas usan `GRUPO.CLAVE`, no muestran editabilidad, y aceptan códigos sin `_` (el espacio se convierte en `_`). | `evidencia/fase3-mensajes/4312000-f03-valido.png` | Corregido (2026-12-03: documentación alineada con el proveedor activo; PR AsistenciasUCO/AsistenciasUCO-Infra#82) |
| H-67 | Baja | Administrador | F3-01 | Componente externo (MessageUcoLab) | **Mensajes: la búsqueda no acepta el código canónico y el texto de "sin resultados" engaña.** Buscar `MQR_001` o `TOM_004` da 0 filas (solo `MQR001`/`MSG_MQR001`), y sin resultados dice "Esta aplicación aún no tiene mensajes en este ambiente". | `evidencia/fase3-mensajes/4106038-f01-busqueda-MQR001.png` | Externo (MessageUcoLab; reporte redactado en `correcciones/REPORTES_EXTERNOS_2026-12-02.md`, pendiente de envío) |
| H-68 | Baja | Administrador | F3-09 | Frontend / proxy | **Con MessageUcoLab caído el aviso es el texto crudo en inglés del gateway.** "An invalid response was received from the upstream server", a diferencia de Parámetros, que da un mensaje institucional en español. | `evidencia/fase3-mensajes/4617589-f09-caido-admin.png` | Corregido (verificado en laboratorio) |
| H-69 | Baja | Administrador | F3-04 | Frontend | **Tras activar una versión anterior de la plantilla, el editor sigue mostrando el texto de la versión cargada.** El editor conserva el texto con `[E2E-F3-04]` hasta recargar; la lista y el historial sí indican la versión activa correcta. | `evidencia/fase3-mensajes/4571408-f04-restaurado.png` | Corregido (verificado en laboratorio) |
| H-70 | Baja | Administrador | R-ADM-22 | Frontend | **El Cierre masivo abre con el período 2026-1 preseleccionado.** La acción es irreversible; el período por defecto es el cerrado, objetivo de F-13. | `evidencia/admin/4416538-R-ADM-22-sin-periodo.png` | Corregido (verificado en laboratorio) |
| H-71 | Baja | Estudiante, Docente | F-08 | Frontend | **El stream SSE se solicita dos veces al cargar una pantalla.** `/realtime/stream/usuario` se pide dos veces. | Sin captura (observación de red) | No es defecto (dos canales SSE distintos) |
| H-72 | Baja | Estudiante | F-02, F-03 | Frontend | **Dos 401 en consola tras ~13 minutos de sesión abierta.** El token en memoria expira y se registran 401 antes de renovar o cerrar. | Sin captura (consola) | Corregido (verificado en laboratorio) |
| H-73 | Baja | Administrador | R-ADM-24 | Frontend / Seguridad (CSP) | **La CSP bloquea Google Fonts en el widget de Mensajes.** Solo estético; el widget funciona (el aviso 502 es esperado con MessageUcoLab apagado). | `evidencia/admin/4475560-R-ADM-24-mensajes.png` | Externo (Seguridad; reporte redactado en `correcciones/REPORTES_EXTERNOS_2026-12-02.md`, pendiente de envío) |
| H-74 | Baja | Coordinador, Estudiante | R-COO-24, F-05 | Por decidir (negocio) — tema del componente de Seguridad | **Mensajes de Keycloak en inglés.** "Account is disabled, contact your administrator." para cuentas inactivas y para las que no verificaron el correo, sin pista de verificar. | `evidencia/coordinador/5150060-login-esteban.rendon.png` | Externo (Seguridad; reporte redactado en `correcciones/REPORTES_EXTERNOS_2026-12-02.md`, pendiente de envío) |
| H-75 | Baja | Coordinador | R-COO-14, R-COO-17 | Frontend / catálogos | **Textos sin pulir en formularios y tablas del coordinador.** Componentes de formación en minúsculas y sin tilde ("basicas", "especificas", "institucionales"), área "Ingenieria de Software", código de plan "INP-2024" y columna "Créditos" del dashboard sin etiqueta de unidad (repite el total de la malla). | Sin captura específica | Corregido (verificado en laboratorio; migración 86; PR johnjduque/gestion-asistencia-db#179) |
| H-76 | Baja | Docente, Administrador, Decano | R-DOC-01, R-DOC-03, R-ADM-02, R-DEC-05 | Frontend | **Cifras en cero o datos provisionales durante la carga.** Dashboard y listas muestran "0", "—", "Sin datos" o "Usuario Institucional" unos 2,5 s antes de las cifras reales. | Sin captura específica | Corregido (verificado en laboratorio; PR shesho22/AsistenciasUCO-Frontend#180) |
| H-77 | Baja | Decano | R-DEC-01 | Frontend | **Fila "Sin Programa Asignado" en la tabla de programas del decano.** Aparece como un programa real, con coordinadora, 0 docentes, 0 grupos y botón "Administrar Coordinación". | Sin captura específica | Corregido (verificado en laboratorio) |
| H-78 | Baja | Decano | R-DEC-13 | Frontend | **Etiqueta ambigua del cupo en el detalle del grupo.** "Aforo Ocupado 4 / 30" y debajo "Cupo Ofertado Facultad" se lee como si describiera al número superior. | `evidencia/decano/3635565-R-DEC-13-detalle.png` | Corregido (verificado en laboratorio) |

## Detalle

**Severidad Alta**

### H-01 — Las revisiones de cancelación no se actualizan en tiempo real

> **Verificación en laboratorio 2026-12-01:** Docente propone por API con la lista del coordinador abierta: el menú pasó a "Revisiones de Cancelación 1" y la lista a "1 registro" unos 3 s después, sin recargar.

> **Corrección 2026-12-01:** Corregido en el Frontend (PR shesho22/AsistenciasUCO-Frontend#176, sin verificar de punta a punta en el laboratorio). El backend ya publicaba los eventos al canal del usuario; el contador del menú, la lista del coordinador/decano y las decisiones del docente ahora los escuchan.

- **Severidad / flujo:** Alta · Alertas y cancelación por 20 %
- **Rol:** Coordinador, Docente · **Caso:** F-04, F-08 · **Capa probable:** Frontend (o Backend si el evento no se emite) · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `sandra.ocampo` con `/app/coordinador/revisiones-cancelacion` abierta; `alejandro.cardenas` propone la cancelación de Brayan; esperar 15 s.
- **Esperado:** Contador del menú y lista cambian sin recargar (< 15 s), como los demás contadores.
- **Obtenido:** Tras 15 s la lista dice "0 registros" y el menú no muestra contador. Al recargar aparece "Revisiones de Cancelación 1" y el caso. En sentido inverso, el docente solo deja de ver "Decidir" tras recargar.
- **Evidencia:** `evidencia/fase2/*-f04-sandra.png`
- **Notas / origen:** Origen: fase2 H2-03. No se pudo distinguir si falta la suscripción en el cliente o la emisión del evento. Relacionado con H-39 (otras listas que tampoco reaccionan). Ver H-09: pruebas de tiempo real de las Fases 1-2 a revalidar tras corregir el alias de Redis.

### H-02 — Se aceptan, aprueban y notifican solicitudes de sesión extraordinaria con fecha pasada

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Alta · Sesiones extraordinarias
- **Rol:** Docente, Coordinador, Decano, Estudiante · **Caso:** R-DOC-08, R-COO-20, F-01 · **Capa probable:** Backend · **Estado:** Abierto
- **Pasos:** (1) `adriana.vargas` > Estadística General G1 > Nueva Sesión con fecha 2026-11-21 y 2026-01-10 (10:00-12:00). (2) `uco-coordinador` aprueba la solicitud sembrada "Taller de refuerzo de ciclos" (sábado 21-nov 08:00-10:00).
- **Esperado:** Rechazo con mensaje y sin solicitud (A-4: vencida). Una solicitud vencida no debería poder aprobarse ni notificarse.
- **Obtenido:** Ambas solicitudes del docente quedan "pendiente de aprobación" (aviso verde). La aprobación de la vencida del 21-nov responde "La solicitud de sesión extraordinaria fue aprobada.", crea la sesión #40 (sin asistencia, dentro del denominador) y, según Gmail (verificado por el orquestador), envió "Solicitud aprobada" al docente y "Nueva sesión de clase: Programación I (21/11/2026)" a los estudiantes. La solicitud "E2E pasada" del 10-ene-2026 aparece en el cronograma del decano de Ingeniería. Las fechas vencidas sembradas (20/21-nov) permanecían "Pendiente de aprobación" en la bandeja del coordinador.
- **Evidencia:** `evidencia/docente/4856445-planilla-tras-solicitudes.png`, `evidencia/docente/4880013-planilla-42.png`, `evidencia/fase2/6013773-f01-aprobar-vencida.png`, `evidencia/fase2/6056269-f01-decano-crono.png`
- **Notas / origen:** Origen: fase2 H2-05 (subido de Media a Alta por el correo a estudiantes, verificado en Gmail), docente H-2, coordinador R-COO-20. El docente tampoco puede retirar las solicitudes pendientes creadas (ver datos modificados).

### H-03 — Docente recién activado recibe 403 al iniciar sesión (perfil del PDP no reconciliado)

> **Decisión 2026-12-01:** lo resuelve el equipo de Seguridad: su componente asignará el rol desde la creación de la cuenta. No se corrige en Asistencias. Mientras tanto, el administrador asigna el rol a mano desde la consola de Seguridad del microfrontend. Contexto técnico: el PDP 0.1.14 no permite crear personas por adelantado (`/api/v1/users` solo tiene GET y PUT de tenant), y `SECURITY_BASELINE_PDP_PROFILE_SYNC_ENABLED` sigue en `false` (ver `PDP_ADMIN_API_AUTHORIZATION_FINDING.md`).

- **Severidad / flujo:** Alta · Matrícula y alta
- **Rol:** Docente, Coordinador (cuentas creadas por la aplicación) · **Caso:** ACT-1c, F-06 · **Capa probable:** Backend (diseño de reconciliación con el PDP) · **Estado:** Abierto
- **Pasos:** Coordinador `lina.agudelo` vincula un docente nuevo (F-06); abrir el enlace de activación, definir contraseña y entrar con `e2e.docente.alta@uco.edu.co`.
- **Esperado:** Ingreso a la ruta de docente (200) con el programa de Psicología.
- **Obtenido:** "La sesión fue autenticada, pero no tiene permiso para acceder (403)". Keycloak está bien (`enabled`, `emailVerified`, sin acciones requeridas, client role `DOCENTE`, credencial `password`, igual que `maria.rostagno`). El PEP respondió 403 con `decisionId=27ca7a28-...` y el PDP registró `DENY`, `NO_APPLICABLE_POLICY` (2026-12-01T05:08:11Z). En el PDP la persona existe (se registró en su primer login) con 0 asignaciones de `Docencia` y 0 del rol directo; `maria.rostagno` tiene 1 y 1.
- **Evidencia:** `evidencia/activacion/1731297-activacion-3-login-fallo.png`
- **Notas / origen:** Origen: activacion hallazgo 1 y diagnostico-activacion falla 1. Causa raíz: en el alta, `VincularDocenteProgramaUseCaseImpl.aprovisionarIdentidad` (líneas 128-149) crea la cuenta con `ProfileSyncingIdentityProvider.crearCuenta` (líneas 51-55, `sincronizar` 131-136), que llama a `SecurityBaselinePdpProfileClient.operar` (líneas 101-107); como la persona aún no existe en el PDP devuelve `PENDIENTE_PERSONA_NO_REGISTRADA` y el decorador solo registra el desfase, sin reintento. `VerificarCorreoUseCaseImpl.execute` (líneas 55-67) no toca el PDP, y `accessProfiles.sincronizar` solo se invoca desde `AccesoCuentaService` (líneas 71-82, acción manual). El script de siembra sí abre sesión BFF antes de asignar perfil (`provision_dataset_users`, líneas 666-757, 731 y 753-757), por eso los usuarios sembrados entran. Afecta a cualquier usuario creado por la aplicación (docente, coordinador, decano, estudiante). Corrección propuesta: reconciliar en el primer acceso (idempotente, roles desde Keycloak), o crear la persona en el PDP en el alta, o reconciliador programado de los desfases `SINCRONIZAR_PERFIL` (sin timers en el cliente); registrar el desfase en un lugar consultable y añadir prueba E2E alta-activación-login. Limitación: el backend se reinició a las 05:14:35Z y se perdió el log del alta. Remedio inmediato en el laboratorio (no aplicado): sincronización manual de acceso para ese correo.

### H-04 — Estudiante del alta pública por QR no puede entrar: Keycloak exige "Update password" tras verificar el correo

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Alta · Matrícula y alta
- **Rol:** Estudiante (público) · **Caso:** ACT-2c, F-05 · **Capa probable:** Backend · **Estado:** Abierto
- **Pasos:** Alta pública por `/matricula/qr` (`e2e.matricula1@uco.edu.co`), abrir el enlace de verificación del correo e intentar iniciar sesión.
- **Esperado:** Entrada a la SPA y a Programación I G2 con la clave que eligió.
- **Obtenido:** Keycloak muestra "Update password: You need to change your password to activate your account". En Keycloak la cuenta tiene `enabled=true`, `emailVerified=true`, `requiredActions=['UPDATE_PASSWORD']`, rol `ESTUDIANTE`. No se llegó a ver la materia ni se cambió la clave.
- **Evidencia:** `evidencia/activacion/1891264-activacion-7-estudiante-login-fallo.png`, `evidencia/activacion/1845652-activacion-6-verificar-correo.png`
- **Notas / origen:** Origen: activacion hallazgo 2 y diagnostico-activacion falla 2. Causa raíz (defecto, no diseño): `RegistrarEstudiantePorTokenUseCaseImpl.provisionarIdentidad` (líneas 85-105, `crearCuenta` en 91-96) envía la clave elegida como `passwordInicial`; `KeycloakIdentityProviderAdapter.crearCuenta` (líneas 121-124) hace `establecerPassword(adminToken, id, dto.passwordInicial(), true)` con `temporal=true` fijo, pensado para claves generadas por el sistema; `VerificarCorreoUseCaseImpl.execute` (líneas 61-65, `establecerContrasena` 599-604) solo fija la clave definitiva si no hay credencial y `confirmarCorreoCuenta` (245-253) solo envía `enabled`/`emailVerified`. El único llamador con `passwordInicial` no nulo es el alta pública por QR. Corrección propuesta: `temporal=false` en la línea 123 del adaptador; complemento defensivo `requiredActions=[]` al confirmar el correo (cuidado: un PUT de usuario reemplaza campos); prueba unitaria del adaptador y E2E "QR, verificar, login"; quitar `UPDATE_PASSWORD` a las cuentas QR ya creadas. IMPORTANTE: al corregir este hallazgo el estudiante caerá en H-03 (mismo flujo `crearCuenta` + `ProfileSyncingIdentityProvider`, sin perfil en el PDP); probar ambos roles tras corregir.

### H-05 — El coordinador de un programa puede crear grupos de una asignatura compartida que gestiona otro programa

> **Decisión 2026-12-01:** se mantiene DEC-077; cualquier coordinador de un programa que incluya la asignatura compartida puede crear grupos. Comportamiento esperado.

- **Severidad / flujo:** Alta · Administración y estructura académica
- **Rol:** Coordinador · **Caso:** R-COO-06 · **Capa probable:** Backend / BD (validación de responsable) y Frontend (selector) · **Estado:** Abierto
- **Pasos:** `lina.agudelo` > Programa > Grupos > Nuevo grupo > asignatura "INS-102 - Ética y Humanismo", código 77, nombre "Ética E2E prueba compartido", docente `fernando.rios`, sábado 08:00-10:00 > Guardar.
- **Esperado:** Rechazo o asignatura no ofertada: los grupos de asignaturas compartidas los gestiona solo el coordinador del programa responsable (Sistemas), DEC-077.
- **Obtenido:** `POST /grupos` responde 201; el grupo queda con responsable "Psicología" y botón "Editar". El selector de asignatura ofrece las 5 compartidas. Los grupos existentes sí muestran "Lo gestiona Ingeniería de Sistemas".
- **Evidencia:** `evidencia/coordinador/3821625-grupo-compartida.png`, `evidencia/coordinador/3854910-lista-p2.png`
- **Notas / origen:** Origen: coordinador H-02. Residuo: grupo sin forma de eliminarlo desde la UI.

### H-06 — Los cambios en el Catálogo de Parámetros, en Mensajes y en las plantillas de correo no quedan en la auditoría de la aplicación

> **Verificación en laboratorio 2026-12-02:** con la imagen de develop. Plantillas (escenario básico): crear y activar la v4 de `FALTA_ASISTENCIA_SESION_ESTUDIANTE` deja `CREAR_VERSION_PLANTILLA` y `ACTIVAR_VERSION_PLANTILLA` con usuario y hora (se reactivó la v1). Parámetros (escenario `parametros`, `test_catalogo_parametros.ps1` en verde): `ASISTENCIA_QR.LIMITE_IP_POR_MINUTO` 20→21→20 deja `SINCRONIZAR_PARAMETRO_EXTERNO` SUCCESS con valor anterior y nuevo, y el valor -5 rechazado queda como FAILURE `RECHAZADO`. Mensajes (escenario `mensajes`, harness `f02.mjs`): editar y restaurar `MSG_MQR001` deja dos `SINCRONIZAR_MENSAJE_EXTERNO` con el texto nuevo. Límites: los cambios externos figuran con actor SYSTEM (el aviso del componente no trae el usuario que editó), los mensajes no guardan el texto anterior, y en la pantalla hay que quitar el filtro "solo asistencia" (por defecto la consulta muestra solo acciones de asistencia).
> **Corrección 2026-12-01:** Corregido (sin verificar en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`. Nota: requiere levantar Parámetros y Mensajes; ediciones de plantillas ya se auditaban en el código (revisar en el próximo despliegue).

- **Severidad / flujo:** Alta · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-12 (parámetros y mensajes), F3-04 · **Capa probable:** Backend / integración · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Como `uco-administrador`: editar `MATRICULA_QR.HABILITADA` y `MATRICULA_QR.LIMITE_IP_POR_MINUTO` en el Catálogo, editar/crear/eliminar mensajes en MessageUcoLab, crear y activar la v2 de la plantilla `FALTA_ASISTENCIA_SESION_ESTUDIANTE`; abrir `/app/admin/sistema/auditoria`.
- **Esperado:** Entradas con usuario, hora, valor anterior y valor nuevo de cada cambio (HU172).
- **Obtenido:** Parámetros: 22 eventos en 3 h sin ninguna entrada de los 5+ cambios ni de los `PUT /admin/parametros` rechazados; el historial de cambios del backend (`/{id}/cambios`) está vacío. Mensajes y plantillas: 11 eventos en 90 min (último 05:04 UTC) sin ninguna de las ediciones, altas y bajas (05:49-05:58 UTC) ni de la creación y activación de la v2. No hay constancia dentro de la plataforma de usuario, valor anterior ni nuevo; solo la tendría el componente externo, si la mantiene.
- **Evidencia:** `evidencia/fase3-mensajes/4709253-f12-auditoria.png`
- **Notas / origen:** Origen: fase3-parametros H3P-07 y fase3-mensajes H3M-06 (fusionados). Capa probable: el backend de la app o la integración, que no registra la operación antes o después de delegar; las plantillas viven en el servicio Notificaciones (editor en `/app/admin/configuracion/correo`). Relacionado con H-62 (cobertura de la auditoría de acciones de la aplicación).

### H-07 — La pantalla de Cierre masivo no muestra el mensaje de error del backend

> **Revisión 2026-12-01:** No reproducible con develop: el 409 del cierre repetido se muestra en un toast (evidencia/revalidacion/p31-h07-cierre-repetido.png). Sin cambio de código.

- **Severidad / flujo:** Alta · Cierre de período
- **Rol:** Administrador · **Caso:** F-13 · **Capa probable:** Frontend · **Estado:** Abierto
- **Pasos:** `uco-administrador` > Cierre masivo > Período 2026-1 > Ejecutar cierre definitivo > confirmar, con una pérdida sin revisión; repetir con el período ya cerrado.
- **Esperado:** Mensaje visible del backend: "Hay casos de pérdida por inasistencia pendientes; resuélvelos antes del cierre." / "El período académico ya fue cerrado el 30/11/2026; el cierre masivo no se puede repetir."
- **Obtenido:** El backend responde 409 con el mensaje correcto en `POST /api/v1/admin/cierre-masivo`, pero la pantalla queda igual: sin toast, alerta ni texto (esperado 9 s). Consola: solo "409".
- **Evidencia:** `evidencia/fase2/9980172-f13-intento1.png`, `evidencia/fase2/0115207-f13-reejecucion.png`
- **Notas / origen:** Origen: fase2 H2-01. Es un flujo irreversible, por eso se sube a Alta.

### H-08 — Acta del cierre masivo incoherente: 0 materias consolidadas y 0 reprobados

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Alta · Cierre de período
- **Rol:** Administrador · **Caso:** F-13 · **Capa probable:** Backend / BD (SP de cierre) y/o resumen · **Estado:** Abierto
- **Pasos:** Aprobar la cancelación de Alejandro Pineda (Fundamentos de Administración, 2026-1) y ejecutar el cierre de 2026-1.
- **Esperado:** Acta con materias consolidadas > 0 y al menos 1 reprobado por fallas (matrícula a `CI`).
- **Obtenido:** "ESTUDIANTES PROCESADOS 18, MATERIAS CONSOLIDADAS 0, APROBADOS 18 (100.0 %), REPROBADOS 0 (0.0 %), COMPLETADO" (id fe33354b-da25-40c2-a744-5eba9d63b4f6). No se pudo verificar el efecto en el estudiante porque su pantalla solo lista 2026-2.
- **Evidencia:** `evidencia/fase2/0102460-f13-alejandro.png` (texto de la tabla del historial)
- **Notas / origen:** Origen: fase2 H2-02. El período 2026-1 quedó cerrado de forma irreversible, no se puede re-probar.

### H-09 — Alias de red `redis` duplicado en `asis-red`: el PDP y el Backend pueden usar el Redis equivocado

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`. Nota: Compose también vuelve alias el nombre del servicio; se renombró a asis-cache-redis.

- **Severidad / flujo:** Alta · Tiempo real (SSE)
- **Rol:** Todos (infraestructura del laboratorio) · **Caso:** HI-01, H3P-01, F-08 · **Capa probable:** Infra · **Estado:** Abierto
- **Pasos:** Levantar el escenario con `asis-cache` y pasar a `parametros` (apaga `asis-cache`); intentar iniciar sesión.
- **Esperado:** Un único Redis por nombre; el PDP y el Backend usan cada uno el suyo y el cambio de escenario no corta el login.
- **Obtenido:** El PDP siguió con la IP vieja (192.168.80.8, reasignada a `ext-parametros-pulsar`): `Cannot reconnect to redis/192.168.80.8:6379` en bucle, ReadTimeout del PDP, PEP "Enforcement no disponible", `GET /api/v1/auth/me` 503 y nadie podía iniciar sesión (síntoma H3P-01, Bloqueante en la prueba de parámetros). Contención aplicada por el orquestador: `docker restart ext-seguridad-pdp`.
- **Evidencia:** Sin captura (ver `resultados/infra.md`)
- **Notas / origen:** Origen: infra HI-01 y fase3-parametros H3P-01 (no se duplica: H3P-01 es el síntoma de este hallazgo). `AsistenciasUCO-Infra/stack/asis-cache.compose.yml:32` declara `aliases: [redis]`; el PDP busca su Redis de sesión por `redis` (`ext-seguridad-redis`) y el Backend usa `REDIS_HOST=redis` (`stack.ps1:310`). Corrección propuesta: alias único `asis-cache-redis`, `REDIS_HOST=asis-cache-redis` en `stack.ps1:310` y `stack/README.md:75`, y reiniciar el PDP en `stack up` cuando cambie `asis-cache`. VALIDEZ: resta validez a las pruebas de tiempo real (Redis Pub/Sub) de las Fases 1 y 2, porque el Backend pudo publicar en el Redis de Seguridad; los hallazgos de SSE (H-01, H-39, H-71) y las verificaciones de SSE que pasaron deben revalidarse tras la corrección.

**Severidad Media**

### H-10 — El PIN de asistencia rotado sigue vigente más de 60 s

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Media · Toma de asistencia
- **Rol:** Docente, Estudiante · **Caso:** F-02 · **Capa probable:** Backend (tolerancia de la ventana de rotación) · **Estado:** Abierto
- **Pasos:** Docente proyecta PIN 678563 (22:57:48), rota a las 22:58:48; Mateo lo usa ~22:59:10.
- **Esperado:** Rechazo (TTL de 60 s).
- **Obtenido:** "¡Listo! Tu asistencia quedó registrada."
- **Evidencia:** `evidencia/fase2/7552293-f02-mateo-pin-viejo.png`
- **Notas / origen:** Origen: fase2 H2-06. Ver H-09: pruebas de tiempo real de las Fases 1-2 a revalidar tras corregir el alias de Redis.

### H-11 — "Proyectar QR" cierra y abre tomas sin confirmación

> **Verificación 2026-12-04:** Sesión extraordinaria aprobada en Ética y Humanismo G2 (00:05–01:00) con una toma QR abierta (toma 1). "Proyectar QR" de la cabecera volvió a proyectar esa misma toma: en la BD siguió habiendo una sola toma y abierta, sin crear otra ni cerrar la existente. Observación aparte: la ventana de proyección del QR no tiene botón para cerrarla ni responde a Escape o a un clic fuera; solo ofrece "Ampliar" y "Más" (Regenerar código, Cerrar toma), así que para volver a la lista sin cerrar la toma hay que recargar la página. Los datos de la prueba se revirtieron restaurando el respaldo previo.

> **Verificación final 2026-12-03:** No verificable hoy: a las 04:30 hora local no hay ninguna toma abierta en el laboratorio (las clases empiezan a las 07:00) y abrir una exige una sesión en curso. Queda cubierto por las pruebas unitarias del frontend (`npm run verify`, 4078 pruebas en verde).

> **Verificación 2026-12-02:** A las 22:55 locales ninguna sesión tiene la ventana de toma abierta (cierre 21:00 UTC de la sesión de hoy), el ítem "Proyectar QR" del menú Más está deshabilitado y no se pudo abrir una toma QR. El PR dice reutilizar la toma abierta; sin comprobar en vivo. Evidencia: `evidencia/medias-2026-12-02/*-H-11-menu-mas.png`.

- **Severidad / flujo:** Media · Toma de asistencia
- **Rol:** Docente · **Caso:** F-02 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio el 2026-12-04)
- **Pasos:** Con una toma QR abierta pulsar "Proyectar QR" (cabecera) > "Código QR".
- **Esperado:** Reutilizar el QR abierto o pedir la confirmación que sí pide "Nueva toma" ("Se cerrará la toma 1: quien no tenga marca quedará con falta...").
- **Obtenido:** Cierra la toma abierta y crea otra (Toma 3 y Toma 4 por esa vía), sin confirmación ni reutilización.
- **Evidencia:** `evidencia/fase2/7018701-f02-nueva-toma.png` (referencia del diálogo de Nueva toma)
- **Notas / origen:** Origen: fase2 H2-09.

### H-12 — El formulario QR/PIN no muestra el mensaje del backend ante token o PIN inválido

> **Verificación 2026-12-02:** `/app/asistencia/qr` con un PIN inexistente muestra "El código QR o el PIN no es válido o ya venció. Pide el PIN vigente al docente." (AQR_001, 404 del backend). Cambio entregado antes (#179), no listado en esta tanda. Evidencia: `evidencia/medias-2026-12-02/*-H-12-pin-invalido.png`.

- **Severidad / flujo:** Media · Toma de asistencia
- **Rol:** Estudiante · **Caso:** R-EST-17, F-02 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `uco-estudiante` abre `/app/asistencia/qr` sin toma abierta.
- **Esperado:** Aviso del backend (rechazo de negocio: token/PIN sin toma activa) o pantalla de escaneo sin error silencioso.
- **Obtenido:** Se muestra el formulario "PIN de 6 dígitos que proyecta tu docente"; consola y red registran `404 POST http://localhost:8080/api/v1/estudiante/asistencia-qr` y no hay mensaje al usuario.
- **Evidencia:** `evidencia/estudiante/3930652-R-EST-17-qr.png`
- **Notas / origen:** Origen: estudiante H-04. Ajuste del orquestador: la ruta existe en el backend; el 404 es un rechazo de negocio. En Fase 2 el flujo por PIN sí mostró mensajes ("No estás matriculado en el grupo de esta clase.", "Tu asistencia ya estaba registrada."; PIN inexistente rechazado con mensaje claro), por eso queda por confirmar si el defecto es solo de la ruta `/qr` sin token. Ver también H-45.

### H-13 — El folio del reclamo no es visible para el estudiante

> **Verificación 2026-12-02:** `tomas.arango` ve el folio REC-10423BD9 en Mis Reclamos. Evidencia: `evidencia/medias-2026-12-02/*-H-13-tomas-reclamos.png`.

- **Severidad / flujo:** Media · Reclamos
- **Rol:** Estudiante · **Caso:** R-EST-11 · **Capa probable:** Frontend (o contrato de la respuesta) · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `tomas.arango` > Mis Reclamos.
- **Esperado:** Folio `REC-XXXXXXXX` visible, igual al del docente.
- **Obtenido:** La fila muestra materia, sesión, estado "Aprobada" y justificación, sin folio ni acción de detalle.
- **Evidencia:** `evidencia/estudiante/3739999-tomas.arango-reclamos-lista.png`
- **Notas / origen:** Origen: estudiante H-02.

### H-14 — Reclamo rechazado sin aviso de decisión definitiva ni de apelación externa

> **Verificación 2026-12-02:** `sofia.ramirez`: el reclamo rechazado trae "Decisión definitiva. La apelación se hace por el conducto regular de la universidad, fuera de aquí." Evidencia: `evidencia/medias-2026-12-02/*-H-14-sofia-reclamos.png`.

- **Severidad / flujo:** Media · Reclamos
- **Rol:** Estudiante · **Caso:** R-EST-12 · **Capa probable:** Backend (plantilla/respuesta) o Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `sofia.ramirez` > Mis Reclamos > estado Rechazada.
- **Esperado:** Texto institucional de decisión definitiva y apelación por conducto regular externo.
- **Obtenido:** Solo "El motivo no corresponde a una justa causa según el reglamento."
- **Evidencia:** `evidencia/estudiante/3746326-sofia.ramirez-reclamos-lista.png`
- **Notas / origen:** Origen: estudiante H-03. En Gmail no se verificó el texto del correo de rechazo respecto de este aviso (la matriz F-14 llegó como se esperaba).

### H-15 — Un adjunto rechazado se descarta en silencio y el reclamo se radica sin soporte

> **Verificación final 2026-12-03:** `gabriela.hoyos`, Fundamentos de Administración, sesión 35, "Reclamar esta toma": un adjunto `falso.pdf` con contenido de texto plano da "El contenido del archivo no coincide con su extensión declarada." y "Radicar Reclamo" queda deshabilitado (`disabled`, `aria-disabled`); no se radicó nada. El archivo se simuló con un `File` sintético sobre el input. Evidencia: `evidencia/final-2026-12-03/H-15-adjunto-rechazado-radicar-deshabilitado.jpg`, `evidencia/final-2026-12-03/H-15-notas.txt`.

> **Verificación 2026-12-02:** `mateo.giraldo`, categoría Calamidad Doméstica, archivo de texto con extensión .pdf: aparecen el aviso "El contenido del archivo no coincide con su extensión declarada." y el botón "Radicar Reclamo" sigue habilitado; no se radicó. Evidencia: `evidencia/medias-2026-12-02/*-H-15-adjunto-rechazado.png`.

- **Severidad / flujo:** Media · Reclamos
- **Rol:** Estudiante · **Caso:** F-03 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** Mateo adjunta `eicar.pdf` (cadena EICAR pura) en un reclamo de categoría Calamidad.
- **Esperado:** No permitir enviar o avisar que se enviará sin soporte (la categoría pide soporte según el catálogo).
- **Obtenido:** Tres avisos "El contenido del archivo no coincide con su extensión declarada."; el botón queda habilitado y el reclamo REC-4B7A3CB7 se radica "Sin soportes".
- **Evidencia:** `evidencia/fase2/1110642-f03-eicar.png`, `evidencia/fase2/1157809-f03-mateoreclamos.png`
- **Notas / origen:** Origen: fase2 H2-07. Los casos .exe, archivo > 5 MB y 0 bytes no se ejecutaron (ver N-A).

### H-16 — Etiqueta de horas y porcentaje de inasistencia inconsistentes entre pantallas

> **Verificación final 2026-12-03:** Alertas vigentes por API de cada estudiante: Camila "Llevas 16.22 % ..." (columna `porcentajeActual` 16,22, antes 15,79), Mateo "Llevas 19.48 % ..." (19,48) y Brayan "Alcanzaste 22.22 % ... (límite 20.00 %)" (22,22), sin "Si llegas al 20 %" estando ya en pérdida. Una alerta SUPERADA de Mateo, sembrada por el generador de datos de prueba, conserva su texto antiguo (15,58 %); no la genera el SP. No se revisó la vista del coordinador. Evidencia: `evidencia/final-2026-12-03/H-16-alertas-estudiante.txt`.

> **Verificación 2026-12-02:** Estudiante: Arquitectura "2 h de falta de 70 h programadas" con 2,86 %; Constitución 2/36 con 5,56 %; Desarrollo Web 2/74 con 2,7 %. API del docente: `horasPeriodo` en todos los grupos y la planilla de Arquitectura muestra "4 h / 70 h · 5,71 %" y "2 h / 70 h · 2,86 %". No hay hoy decisiones pendientes de cancelación, por lo que no se pudo revisar el texto de las alertas de Brayan ni la vista del coordinador. Evidencia: `evidencia/medias-2026-12-02/*-H-16-est-uco-estudiante-*.png`, `evidencia/medias-2026-12-02/*-H-16-docente-sabana.png`.

- **Severidad / flujo:** Media · Alertas y cancelación por 20 %
- **Rol:** Estudiante, Docente, Coordinador · **Caso:** R-EST-02, R-EST-04, R-DOC-04, F-04 · **Capa probable:** Backend (base del denominador) o Frontend (etiqueta) · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** Estudiante: Mis Materias > Arquitectura de Software > Ver Detalle (`uco-estudiante`) y Bases de Datos (`santiago.restrepo`). Docente: planilla de IOP y Estadística G1. Revisar la alerta de Brayan y las de Mateo/Camila/Valeria.
- **Esperado:** Porcentaje y etiqueta con la misma base (regla 1.3.6: horas de todas las sesiones del período, sin canceladas), y la misma cifra en columna y texto.
- **Obtenido:** Arquitectura: "2 h de falta de 62 h dictadas" con 2,86 % (= 2/70). Bases de Datos: "20 h de falta de 68 h dictadas" con 26,32 % (= 20/76). Constitución: 2/32 con 5,56 % (= 2/36). Docente: Laura "12 h / 66 h" con 16,22 % (12/74) y Antonia "4 h / 62 h" con 5,71 % (4/70). Alerta de Brayan: columna 22,22 % frente a "Llevas 21,05 %..." y "Si llegas al 20 %" estando ya en pérdida; Mateo/Camila/Valeria: 16,22 % frente a 15,79 %.
- **Evidencia:** `evidencia/estudiante/3705921-santiago.restrepo-dashboard.png`, `evidencia/estudiante/3842339-R-EST-04-santiago-bd.png`, `evidencia/estudiante/3598484-R-EST-02-detalle-arq.png`, `evidencia/docente/3830253-iop-planilla.png`
- **Notas / origen:** Origen: estudiante H-01 (Media), docente H-8 (Baja), fase2 H2-16 (porcentajes). Se deja Media por la contradicción visible en alertas de pérdida; si solo fuera la etiqueta sería Baja. La regla vigente es el denominador de programadas: lo que falla es la etiqueta.

### H-17 — El alumno con cancelación aprobada no figura como "En pérdida" en el decano

> **Verificación 2026-12-03 (imágenes de los PR, migración 94 aplicada):** el decano de Ingeniería ve "En pérdida: 0" y aparte "Cancelados por inasistencia: 2"; la comparativa trae la columna nueva (Sistemas 1, Desarrollo de Software 1). PR: BD johnjduque/gestion-asistencia-db#183, Backend alejovh12/AsistenciasUCO#197 y Frontend shesho22/AsistenciasUCO-Frontend#183.

> **Verificación 2026-12-02:** Sin cambio: "Por confirmar (negocio)"; ningún PR de la tanda lo toca y no se reprodujo.

- **Severidad / flujo:** Media · Alertas y cancelación por 20 %
- **Rol:** Decano · **Caso:** R-DEC-06, R-DEC-15 · **Capa probable:** Backend (KPI/comparativa del decano) — confirmar criterio · **Estado:** Corregido (mezclado el 2026-12-03 en BD #183, Backend #197 y Frontend #183; verificado en laboratorio)
- **Pasos:** `uco-decano`: comparar `/app/decano/revisiones-cancelacion` con `/app/decano/seguimiento/comparativa` y los indicadores.
- **Esperado:** Kevin reflejado en pérdida (plan). Si la regla excluye a los ya cancelados, documentarlo.
- **Obtenido:** La bandeja lo muestra con 25,71 % (límite 20 %) y cancelación aprobada; la comparativa TDS dice "EN PÉRDIDA 0" y el indicador general "EN PÉRDIDA 1" (solo Santiago, de Sistemas).
- **Evidencia:** `evidencia/decano/3898067-R-DEC-15-detalle-kevin.png`, `evidencia/decano/3955336-R-DEC-03-malla-2024.png`
- **Notas / origen:** Origen: decano H-2. Depende de si los alumnos con matrícula cancelada cuentan como "en pérdida".

### H-18 — Materias en CI o retiradas no aparecen en Mis Materias del estudiante

> **Verificación 2026-12-03:** Kevin ve en Mis Materias "Cálculo Diferencial · Cancelado por inasistencia · Solo lectura", sin "Ver detalle"; el contador sigue en 4 materias inscritas. Detalle menor: en esa fila docente y horario salen "No informado". PR: BD johnjduque/gestion-asistencia-db#183, Backend alejovh12/AsistenciasUCO#197 y Frontend shesho22/AsistenciasUCO-Frontend#183.

> **Verificación 2026-12-02:** Sin cambio: "Por confirmar (negocio)"; ningún PR de la tanda lo toca y no se reprodujo.

- **Severidad / flujo:** Media · Alertas y cancelación por 20 %
- **Rol:** Estudiante · **Caso:** R-EST-19 · **Capa probable:** Backend (filtro por estado de matrícula) o expectativa del plan · **Estado:** Corregido (mezclado el 2026-12-03 en BD #183, Backend #197 y Frontend #183; verificado en laboratorio)
- **Pasos:** Entrar con `kevin.londono`, `isabella.montoya` y `alejandro.pineda`; ver Mis Materias y el dashboard.
- **Esperado:** Plan: Kevin ve Cálculo Diferencial G3 cancelada (CI); Isabella ve Álgebra Lineal retirada; Alejandro ve 2026-1 en CI.
- **Obtenido:** Kevin: 4 materias, sin Cálculo. Isabella: 4 materias, sin Álgebra. Alejandro: solo "Semestre 2026-II". No hay estado CI ni retiro visible. Tras el cierre de 2026-1 (F-13) no se pudo ver el efecto porque la pantalla solo lista 2026-2.
- **Evidencia:** `evidencia/estudiante/3832370-R-EST-19-kevin-materias.png`, `evidencia/estudiante/3790431-isabella.montoya-borde.png`, `evidencia/estudiante/3796837-alejandro.pineda-borde.png`
- **Notas / origen:** Origen: estudiante H-07. Puede ser diseño: decidir si el estudiante debe ver sus materias canceladas/retiradas y el histórico.

### H-19 — Tras el rechazo del coordinador el docente no puede volver a proponer la cancelación

> **Verificación 2026-12-03:** flujo real en Ética y Humanismo G2: sesión extraordinaria aprobada por el coordinador, toma con Brayan ausente; al vencer la sesión su inasistencia pasó de 22,22 % (la del rechazo) a 22,58 % y el motor de alertas reabrió la revisión (PENDIENTE_DOCENTE). El aviso `REVISION_CANCELACION_PENDIENTE` se entregó al servicio de notificaciones y el panel del docente pasó a "Revisiones pendientes: 1" en tiempo real. PR: BD johnjduque/gestion-asistencia-db#183, Backend alejovh12/AsistenciasUCO#197 y Frontend shesho22/AsistenciasUCO-Frontend#183.

> **Verificación 2026-12-02:** Sin cambio: "Por confirmar (negocio)"; ningún PR de la tanda lo toca y no se reprodujo.

- **Severidad / flujo:** Media · Alertas y cancelación por 20 %
- **Rol:** Docente, Coordinador · **Caso:** F-04 · **Capa probable:** Por decidir (negocio) · **Estado:** Corregido (mezclado el 2026-12-03 en BD #183, Backend #197 y Frontend #183; verificado en laboratorio)
- **Pasos:** `sandra.ocampo` rechaza la propuesta de `alejandro.cardenas` sobre Brayan (motivo obligatorio); el docente vuelve al hub.
- **Esperado:** El plan esperaba poder proponer de nuevo.
- **Obtenido:** El docente ya no puede proponer; el caso queda cerrado.
- **Evidencia:** `evidencia/fase2/7930109-f04-rechazada.png`, `evidencia/fase2/8043265-f04-hub-etica.png`
- **Notas / origen:** Origen: fase2 H2-10. Confirmar si el cierre del caso es la regla vigente (DEC-065).

### H-20 — La decisión de inasistencia abre con "Mantener matrícula activa" preseleccionada

> **Verificación 2026-12-02:** No hay revisiones en PENDIENTE_DOCENTE en la BD, por lo que se simuló la lista de `/docente/revisiones-cancelacion` en el navegador (un caso "e2e.med", sin crear datos). El modal "Decisión de Inasistencia" abre con ambos radios sin marcar y "Continuar" deshabilitado. Evidencia: `evidencia/medias-2026-12-02/*-H-20-modal-decision.png`.

- **Severidad / flujo:** Media · Alertas y cancelación por 20 %
- **Rol:** Docente · **Caso:** R-DOC-18 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio) (con respuesta simulada)
- **Pasos:** `alejandro.cardenas` > Mis Grupos > "Decidir →" > Decidir en Brayan Stiven Muñoz Arias.
- **Esperado:** Ninguna acción preseleccionada.
- **Obtenido:** Radio `MANTENER` con `checked=true` (2 ejecuciones); "Continuar" sigue deshabilitado hasta escribir motivo, lo que atenúa el riesgo.
- **Evidencia:** `evidencia/docente/4774904-cardenas-modal.png`, `evidencia/docente/4792639-decision-preseleccion-ok.png`
- **Notas / origen:** Origen: docente H-4. No se confirmó ninguna decisión.

### H-21 — Una sesión extraordinaria de 17 horas se acepta

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Media · Sesiones extraordinarias
- **Rol:** Docente · **Caso:** R-DOC-08 · **Capa probable:** Backend (y formulario del frontend, que solo valida fin > inicio) · **Estado:** Abierto
- **Pasos:** `adriana.vargas` > Estadística General G1 > + Nueva Sesión > título "E2E larga", 2026-12-03, 06:00-23:00 > Crear Sesión.
- **Esperado:** Rechazo por duración excesiva (plan).
- **Obtenido:** Aviso "La sesión extraordinaria quedó registrada como solicitud pendiente de aprobación del coordinador del programa."; aparece la sesión #40 "Pendiente de aprobación" de 17 h.
- **Evidencia:** `evidencia/docente/3944809-nsesion-duracion_excesiva.png`, `evidencia/docente/4010538-solicitudes-tras.png`
- **Notas / origen:** Origen: docente H-1. Las solicitudes creadas no se pueden retirar desde la UI ni se ven en la lista de pendientes del docente tras recargar.

### H-22 — Los contadores del hub y la planilla incluyen solicitudes no aprobadas

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Media · Sesiones extraordinarias
- **Rol:** Docente · **Caso:** R-DOC-08 · **Capa probable:** Backend (DTO de resumen) / Frontend · **Estado:** Abierto
- **Pasos:** Tras crear las solicitudes de H-21 y H-02, revisar hub y planilla de Estadística G1.
- **Esperado:** Contadores sin solicitudes pendientes.
- **Obtenido:** Pasa de "39 programadas · 31 ejecutadas · 4 canceladas" a "42 programadas · 33 ejecutadas · 4 canceladas"; la planilla tiene 42 columnas (3 marcadas "PENDIENTE DE APROBACIÓN"). El % de inasistencia no cambia (Antonia 5,71 % antes y después): la regla del 20 % se respeta, el defecto es de conteo mostrado.
- **Evidencia:** `evidencia/docente/4880013-planilla-42.png`
- **Notas / origen:** Origen: docente H-3. Relacionado con el denominador en fase2 H2-05 (la sesión #40 aprobada queda dentro del denominador).

### H-23 — Reprogramar una sesión no envía correo a los estudiantes (cancelar sí)

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Media · Sesiones extraordinarias
- **Rol:** Docente, Estudiante · **Caso:** F-10 · **Capa probable:** Backend / Notificaciones · **Estado:** Abierto
- **Pasos:** `maria.rostagno` > Programación I G1 > ajustar horario de la sesión 2026-12-09 de 11:00-13:00 a 08:00-10:00; luego cancelar la del 2026-12-14 con motivo.
- **Esperado:** Aviso de cambio de sesión a los estudiantes (isabella.montoya, mateo.giraldo) en la reprogramación.
- **Obtenido:** Verificado por el orquestador en Gmail: llegó "Clase cancelada" (la UI dijo "Estudiantes notificados: 2.") pero ningún correo por el ajuste de horario del 09/12.
- **Evidencia:** Gmail de pruebas (sin captura en carpeta); hora de la acción 2026-11-30T22:44:31 (ver `resultados/fase2-correos.md`)
- **Notas / origen:** Origen: fase2-correos F-10 y verificación del orquestador. Relacionado con H-51 (tampoco hay confirmación en pantalla ni auditoría).

### H-24 — Un estudiante sin grupos no aparece en los listados y los conteos no coinciden (Miguel Rojas)

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Media · Matrícula y alta
- **Rol:** Administrador, Coordinador · **Caso:** R-ADM-08, R-COO-01, R-COO-13, F-07 · **Capa probable:** BD / Backend (vista o SP del padrón filtra por matrícula) · **Estado:** Abierto
- **Pasos:** Admin: `/app/admin/personas/estudiantes`, buscar "Miguel"/"Rojas" y listar a 50 por página. Coordinador: Panel Principal vs `/app/coordinador/estudiantes` e Indicadores. Admin: admitir un estudiante nuevo (F-07) y buscarlo.
- **Esperado:** Una sola cifra por universo; `miguel.rojas` visible y corregible por el administrador; el estudiante admitido visible aunque aún no tenga grupo.
- **Obtenido:** Admin: 41 listados frente a "42 registrados" en Indicadores. Coordinador (Psicología): dashboard 6 (`estudiantesRegistrados: 6`) frente a padrón 5 (Total/Activos 5, `totalEstudiantes: 5`). F-07: el estudiante admitido (`e2e.est.alta`) no aparece en el listado ni en la búsqueda del admin hasta tener grupo, por lo que no se pudo corregir su identidad ni verlo en coordinador/decano.
- **Evidencia:** `evidencia/admin/*-R-ADM-08.png`, `evidencia/coordinador/5316364-ficha-martin.png`
- **Notas / origen:** Origen: admin H-1, coordinador H-01, fase2 H2-14 (parte F-07). Sin errores 5xx. La capa se infiere de que el listado excluye a quien no tiene matrícula.

### H-25 — El padrón sigue contando al retirado en los cupos

> **Verificación final 2026-12-03:** `adriana.vargas`, Gestión de la Calidad G1, Padrón y retiros: "3 de 3 Cupos" con 4 filas; Emilio José Bedoya figura como "Retirado" y no cuenta; sin "4 de 3". Evidencia: `evidencia/final-2026-12-03/H-25-padron-calidad-g1-retirado.jpg`, `evidencia/final-2026-12-03/H-25-padron-calidad-g1.txt`.

> **Verificación 2026-12-02:** `adriana.vargas`, Gestión de la Calidad G1, Más > Padrón y retiros: "4 de 3 Cupos" y pestaña Matrícula 4; Emilio José Bedoya sigue contando como "Inactivo" (no "Retirado"). Evidencia: `evidencia/medias-2026-12-02/*-H-25-padron-calidad.png`.

- **Severidad / flujo:** Media · Matrícula y alta
- **Rol:** Docente · **Caso:** R-DOC-07 · **Capa probable:** Frontend (cálculo del contador) o Backend (total) · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** `adriana.vargas` > Gestión de la Calidad G1 > Matrícula > retirar a Emilio José Bedoya con motivo > recargar el padrón.
- **Esperado:** El cupo se libera en todas las vistas.
- **Obtenido:** Lista de grupos 2/3 y cabecera "2 alumnos matriculados", pero el padrón conserva "3 de 3 Cupos" y pestaña "Matrícula 3"; la fila queda "Inactivo" (no "Retirado"). El retiro de F-11 (Isabella) sí liberó el cupo.
- **Evidencia:** `evidencia/docente/4364038-retiro-ok.png`, `evidencia/docente/4374349-retiro-planilla.png`
- **Notas / origen:** Origen: docente H-5.

### H-26 — Un documento numérico mayor a 2.147.483.647 devuelve error genérico en la matrícula manual

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`. Nota: cubre también documentos de 20+ dígitos (corregido tras la revalidación).

- **Severidad / flujo:** Media · Matrícula y alta
- **Rol:** Docente · **Caso:** R-DOC-17 · **Capa probable:** Backend · **Estado:** Abierto
- **Pasos:** Estadística G1 > Más > Matricular estudiante > CC > documento `2147483648` (o `3000000000`, `9999999999`) > Buscar.
- **Esperado:** "No encontrado" y ofrecer el alta.
- **Obtenido:** HTTP 400 `INVALID_REQUEST` "No fue posible interpretar la solicitud. Revise el formato y el tipo de los campos enviados." en `GET /grupos/{id}/estudiantes/busqueda?...&documento=2147483648`; con `2147483647` responde 200.
- **Evidencia:** Sin captura (resultado de consola/red; ver `resultados/docente.md`)
- **Notas / origen:** Origen: docente H-7.

### H-27 — Un enlace de activación ya usado vuelve a mostrar el formulario

> **Verificación 2026-12-02:** Con el enlace ya usado de `e2e.docente.alta` y con un token inexistente, `/activar-cuenta` muestra "Este enlace ya se usó o venció. Pide a quien registró tu cuenta que te lo reenvíe."; `POST /public/verificar-correo/estado` responde `vigente=false`. No se probó el caso de un enlace vigente (consumiría una cuenta). Evidencia: `evidencia/medias-2026-12-02/*-H-27-activacion-*.png`.

- **Severidad / flujo:** Media · Matrícula y alta
- **Rol:** Docente, Coordinador, Decano (cuentas nuevas) · **Caso:** ACT-3a · **Capa probable:** Frontend / Backend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Abrir de nuevo el enlace de activación ya usado de `e2e.docente.alta`.
- **Esperado:** Mensaje de enlace ya usado o vencido.
- **Obtenido:** Se muestra de nuevo el formulario "Activación de cuenta". No se envió el formulario (enlace de un solo uso). En la verificación de enlace usado sí sale el mensaje correcto, con un 400 en consola que es esperado.
- **Evidencia:** `evidencia/activacion/1906670-activacion-8-activar-cuenta-2da.png`, `evidencia/activacion/1910325-activacion-8-verificar-correo-2da.png`
- **Notas / origen:** Origen: activacion hallazgo 3 (y 4, ruido de consola esperado).

### H-28 — Las búsquedas distinguen tildes

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Administrador, Docente · **Caso:** R-ADM-08, R-ADM-10, R-ADM-11, R-DOC-05 · **Capa probable:** BD (collation/LIKE) o Backend · **Estado:** Abierto
- **Pasos:** Admin: Docentes "julian" (0) frente a "Julián" (1); Asignaturas "Etica" (0) frente a "Ética" (1) y "calculo" frente a "Cálculo"; Estudiantes "castano" (0) frente a "Castaño" (1). Docente: padrón y planilla de Estadística G1, "ramirez", "sofia", "velez".
- **Esperado:** Búsqueda insensible a tildes (los usuarios escriben sin acento; HU052 predictivo).
- **Obtenido:** 0 resultados sin tilde en tres listados del admin y en el padrón y la planilla del docente; mayúsculas/minúsculas sí se ignoran.
- **Evidencia:** `evidencia/admin/*-R-ADM-10-liliana.png`; resto de casos en `resultados/docente.md` y `resultados/admin.md`
- **Notas / origen:** Origen: admin H-3, docente H-6. Reproducido varias veces. Los resultados no indican cuál capa lo causa; el filtro del servidor es lo más probable.

### H-29 — Mensaje genérico y sin tilde en los conflictos 409

> **Verificación 2026-12-04:** Se completan los dos casos que faltaban. Eliminar el período 2026-2 (36 grupos) da 409 "El período académico tiene grupos o sesiones asociados y no se puede eliminar."; quitar el último semestre de un plan con una asignatura (se agregó una de forma temporal) da 409 "El semestre tiene asignaturas asociadas. Reubíquelas o elimínelas primero."; quitar un semestre que no es el último da "Solo se puede quitar el último semestre del plan de estudios.". Los cinco casos tienen mensaje propio y con tildes. Observación aparte: el del año de plan repetido dice "…registrado con este inp." porque `usp_registrar_o_actualizar_plan_estudio` pasa el texto fijo `inp` al mensaje GEN_003, mientras la interfaz lo llama "INP del plan (año de vigencia)". Los datos de la prueba se revirtieron restaurando el respaldo previo.

> **Verificación final 2026-12-03:** Se suma el código de asignatura repetido: `POST /coordinador/planes-estudio/{id}/asignaturas` con `SIS-101` da 409 "Ya existe una asignatura con ese código. Usa "Asociar asignatura existente" para agregarla a este plan." (mensaje propio y con tilde). Siguen sin probar eliminar un período con grupos y quitar un semestre con asignaturas, para no borrar datos. Evidencia: `evidencia/final-2026-12-03/H-29-conflictos-409.txt`.

> **Verificación 2026-12-02:** Se suma el año de plan repetido: 409 "Ya existe un plan de estudio registrado con este inp." (mensaje propio, el código sigue siendo CONFLICT). Siguen sin probar eliminar un período con grupos, código de asignatura repetido y quitar un semestre con asignaturas. Ningún PR de esta tanda cambia los mensajes 409.

> **Corrección 2026-12-01:** Parcial (1 de 5 casos verificados). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`. Nota: código de grupo repetido verificado; los otros 4 casos no se probaron para no borrar ni crear datos.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Administrador, Coordinador · **Caso:** R-ADM-19, R-COO-04, R-COO-16, R-COO-17 · **Capa probable:** Backend (catálogo de mensajes / traducción de DBCODE) · **Estado:** Corregido (5 de 5 casos verificados el 2026-12-04)
- **Pasos:** Eliminar el período 2026-2 (con grupos); duplicar código de grupo (Psicometría 2); año de plan 2024 repetido; código de asignatura PSI-301/E2E-001 repetido; quitar un semestre con asignaturas.
- **Esperado:** Mensaje específico de negocio ("tiene grupos o sesiones", "el código ya existe", "el semestre tiene asignaturas") con ortografía correcta.
- **Obtenido:** HTTP 409 con el mensaje genérico en los cinco casos. La auditoría registra `CONFLICT` genérico en vez de un código de negocio (`DELETE /api/v1/admin/periodos-academicos/{id}`).
- **Evidencia:** `evidencia/admin/*-R-ADM-19-elim-2026-2.png`, `evidencia/coordinador/3755330-grupo-codigo-duplicado.png`, `evidencia/coordinador/4491332-quitar-sem-con-asig.png`
- **Notas / origen:** Origen: admin H-4, coordinador H-06. En otros casos el backend sí devuelve mensajes claros (cruce de períodos, inactivar asignatura con grupos), por lo que falta el código de negocio en esos SP concretos.

### H-30 — No se distingue "correo sin verificar" y la búsqueda no cubre el correo

> **Verificación 2026-12-02:** Admin > Estudiantes: Jerónimo Castaño y Lorena Taborda muestran "Correo sin verificar" (API `correoConfirmado=false`; santiago.restrepo `true`); el buscador dice "Buscar por nombre, documento o correo..." y `santiago.restrepo@uco.edu.co` devuelve 1 resultado. No se logró abrir la ficha en la prueba, por lo que la marca en la ficha no está comprobada. Evidencia: `evidencia/medias-2026-12-02/*-H-30-*.png`.

> **Corrección 2026-12-01:** Parcial (búsqueda por correo; falta marca de verificación). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Administrador · **Caso:** R-ADM-08 · **Capa probable:** Backend / Frontend (DTO sin campo de verificación) · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Buscar "Jeronimo" y "Taborda" > Ver ficha; buscar `santiago.restrepo@uco.edu.co`.
- **Esperado:** `jeronimo.castano` y `lorena.taborda` marcados "correo sin verificar" (plan) y búsqueda por correo.
- **Obtenido:** Sin marca de verificación en lista ni ficha; la búsqueda por correo da 0 (el placeholder dice solo "nombre o documento").
- **Evidencia:** `evidencia/admin/3757173-R-ADM-08-jeronimo.png`
- **Notas / origen:** Origen: admin H-2.

### H-31 — El plan de estudio acepta años sin rango razonable (1800, 20271)

> **Verificación 2026-12-02:** Plan de estudio como `uco-coordinador`: INP 1800 y 1989 se rechazan con PLA_007 ("... entre 1990 y 2031"); 2200, 20400, 20274 y 202710 también; 0 y -5 con VALIDATION_ERROR. 20271 se acepta porque ahora se interpreta como año 2027, periodo 1 (formato YYYYP válido). Esa prueba creó un plan INP 20271 en Ingeniería de Sistemas (ver Datos de la verificación). Evidencia: `evidencia/medias-2026-12-02/*-H-31-inp-*.png`.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Coordinador · **Caso:** R-COO-14 · **Capa probable:** Backend / BD (y Frontend) · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Planes de Estudio > Nuevo Plan > INP 1800 y 20271 > Registrar Plan.
- **Esperado:** Rechazo de años fuera de un rango razonable.
- **Obtenido:** "Plan de estudio registrado." (POST 200) para ambos.
- **Evidencia:** `evidencia/coordinador/3911408-plan-1800.png`, `evidencia/coordinador/3925363-plan-20271.png`
- **Notas / origen:** Origen: coordinador H-03. Residuo: planes INP-1800 e INP-20271 (inactivos).

### H-32 — La pestaña Grupos del coordinador no tiene búsqueda ni selector de período y mezcla períodos

> **Verificación final 2026-12-03:** `coordinador.sistemas`, Programa > Grupos: columna "Período", selector (Todos / 2026-1 / 2026-2 en curso / 2027-1) y búsqueda. Período 2026-1 deja 2 grupos; buscar "programacion" con todos los períodos da 3. "Mis Grupos" del docente (`adriana.vargas`) muestra la columna Período (2026-2). Evidencia: `evidencia/final-2026-12-03/H-32-coordinador-grupos-busqueda-y-periodo.jpg`, `evidencia/final-2026-12-03/H-32-mis-grupos-columna-periodo.jpg`, `evidencia/final-2026-12-03/H-32-H-33-notas.txt`.

> **Verificación 2026-12-02:** Programa > Grupos de `lina.agudelo`: solo paginación; no hay búsqueda, selector de período ni columna período. La pestaña Materias sí tiene búsqueda, pero sobre el catálogo. Ningún PR lo toca. Evidencia: `evidencia/medias-2026-12-02/*-H-32-33-coord-Grupos.png`.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Coordinador, Docente · **Caso:** R-COO-03, R-COO-05 · **Capa probable:** Frontend (y Backend si no filtra por período) · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** Coordinador: Programa > Grupos y Programa > Materias. Docente: "Mis Grupos".
- **Esperado:** Búsqueda por nombre/código/asignatura, cambio de período y columna período.
- **Obtenido:** Solo paginación; "Psicología del Desarrollo Grupo 01" aparece dos veces (2/30 y 3/30, uno de 2026-1). La pestaña Materias titula "Grupos activos en el período 12/13" y calcula ocupación 116/328 con grupos de 2026-1. En "Mis Grupos" del docente se repiten filas (Fundamentos de Programación G1 dos veces con el mismo grupo; Programación I G1 como dos grupos de períodos distintos) sin columna de período.
- **Evidencia:** `evidencia/coordinador/3854910-lista-p2.png`
- **Notas / origen:** Origen: coordinador H-04, fase2 H2-16 (Mis Grupos). Relacionado con H-33.

### H-33 — El filtro "Carácter" no se aplica a "Grupos del período"

> **Verificación final 2026-12-03:** Programa > Materias (2026-2): con carácter Obligatoria "Grupos del período (18)"; con Optativa quedan 0 grupos y 0 en el catálogo, es decir, el filtro ya se aplica a los grupos y no solo al catálogo. Ingeniería de Sistemas no tiene optativas en los datos de prueba, por lo que no se vio un caso con resultados mixtos. Evidencia: `evidencia/final-2026-12-03/H-32-H-33-notas.txt`.

> **Verificación 2026-12-02:** Con el filtro Optativa el catálogo pasa a 1 asignatura y "Grupos del período" sigue en 14 grupos. Evidencia: `evidencia/medias-2026-12-02/*-H-33-filtro-optativa.png`.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Coordinador · **Caso:** R-COO-05 · **Capa probable:** Frontend / Backend · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** Programa > Materias > filtro "Optativa".
- **Esperado:** Solo grupos de asignaturas optativas (Constitución Política).
- **Obtenido:** El catálogo pasa a 1 asignatura, pero la tabla de grupos sigue con Cátedra, Estadística, Ética, etc. (14 grupos).
- **Evidencia:** `evidencia/coordinador/5258124-materias-catalogo.png`
- **Notas / origen:** Origen: coordinador H-05. Según el plan, el filtrado debe venir del servidor (el frontend es presentación pura).

### H-34 — Un grupo nuevo parece generar sesiones del día ya transcurridas y baja el cumplimiento

> **Corrección 2026-12-01:** No reproducible (causa distinta). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`. Nota: crear un grupo usa usp_precargar_sesiones_grupo, que ya descarta lo pasado; la baja del cumplimiento no se reprodujo.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Coordinador · **Caso:** R-COO-04 · **Capa probable:** BD / Backend (generación de sesiones) · **Estado:** Abierto
- **Pasos:** Crear "Psicometría G2" (lunes 08:00-10:00) a las ~22:00 del lunes 30-nov.
- **Esperado:** Sesiones desde el próximo horario futuro.
- **Obtenido:** El formulario decía "Se programan 2 (4 h)" desde 2026-11-30, y los KPI de Psicología empeoraron como se indica. Hipótesis del agente: la sesión de hoy 08:00-10:00 quedó vencida sin registro.
- **Evidencia:** `evidencia/coordinador/3697466-grupo-calculo.png`, `evidencia/coordinador/3702608-grupo-guardado.png`
- **Notas / origen:** Origen: coordinador H-11 ("probable"). No se verificó el desglose por grupo ni se confirmó en Fase 2: la causa es una hipótesis.

### H-35 — La "vista de respaldo" de parámetros invita a editar, pero el backend rechaza toda escritura (409 PRM_010)

> **Verificación 2026-12-03:** con el proveedor `sqlserver` los parámetros siguen editables; con `catalogoparametros` la API los marca `esEditable=false`. En el Catálogo del laboratorio se crearon `ASISTENCIA.TOLERANCIA_MINUTOS` (15), `MARGEN_RETARDO_MINUTOS` (0), `DIAS_LIMITE_JUSTIFICACION` (5), `UMBRAL_ALERTA_ADVERTENCIA` (15) y `UMBRAL_ALERTA_PERDIDA` (20): parámetro (funcionalidad "Parametros de negocio"), asociación al ambiente Desarrollo (Activo) y metadato alfanumérico con el valor entre comillas. La consulta M2M los devuelve y un cambio de prueba (5 → 6 → 5 en `DIAS_LIMITE_JUSTIFICACION`) llegó a SQL como `APLICADO`. Para verlos en la consulta M2M hubo que borrar en Redis la lista en caché de parámetros por aplicación y ambiente (defecto del Catálogo, ver `correcciones/REPORTES_EXTERNOS_2026-12-02.md`). Estos registros viven solo en el Catálogo de este laboratorio: en otro entorno hay que crearlos igual. PR: BD johnjduque/gestion-asistencia-db#183, Backend alejovh12/AsistenciasUCO#197 y Frontend shesho22/AsistenciasUCO-Frontend#183.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-06, F3-07, F3-08 · **Capa probable:** Frontend / Backend (ParametroEdicionCapacidad) y decisión de producto · **Estado:** Corregido (mezclado el 2026-12-03 en BD #183, Backend #197 y Frontend #183; verificado en laboratorio)
- **Pasos:** Escenario `parametros`: con el Catálogo caído abrir `/app/admin/configuracion/parametros`, Editar `DIAS_LIMITE_JUSTIFICACION` (valor 0 o 7) y Guardar; repetir por API `PUT /admin/parametros` con umbrales y margen de retardo.
- **Esperado:** Validación del rango antes de habilitar Guardar y edición posible de los parámetros de negocio (HU168).
- **Obtenido:** Guardar queda habilitado (0 para mínimo 1) y el backend responde 409 `PRM_010` "La edición de parámetros no está disponible con el catálogo de configuración activo"; mismo 409 por API con el Catálogo arriba. `ASISTENCIA/DIAS_LIMITE_JUSTIFICACION`, `UMBRAL_ALERTA_*`, `MARGEN_RETARDO_MINUTOS` y `TOLERANCIA_MINUTOS` viven en SQL y no están en el Catálogo, por lo que F3-06/07/08 no son ejecutables. El valor y la fecha límite SQL no cambian (5 días → 2026-12-07T05:00Z para un fin 2026-12-01T10:00Z).
- **Evidencia:** `evidencia/fase3-parametros/3626091-f06-guardar-7.png`
- **Notas / origen:** Origen: H3P-02. Decisión pendiente: migrar esos parámetros al Catálogo o permitir la edición SQL.

### H-36 — El Catálogo de Parámetros guarda texto no numérico y rangos absurdos sin validar

> **Verificación 2026-12-02:** El Catálogo de Parámetros no está arriba en este laboratorio y ningún PR de la tanda lo toca.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-07 · **Capa probable:** Componente externo (Catálogo de Parámetros) / Backend · **Estado:** Abierto (sin cambio; no verificado: componente externo no levantado)
- **Pasos:** Catálogo > Metadatos > `MATRICULA_QR.LIMITE_IP_POR_MINUTO`: guardar "abc", "-5", "0".
- **Esperado:** Rechazo por tipo y rango (numérico positivo).
- **Obtenido:** Se guarda cualquier texto; la sonda pública siguió en 404 `MQR_001` sin 500; con límite 2 y 4 sondas no hubo 429 (efecto no verificable). Valor restaurado a 20.
- **Evidencia:** `evidencia/fase3-parametros/` (f07b-abc, f07b-m5, f07b-0)
- **Notas / origen:** Origen: H3P-04. Riesgo: configuración inútil sin aviso.

### H-37 — MessageUcoLab guarda HTML y marcadores sin cerrar sin sanear ni advertir

> **Verificación 2026-12-02:** MessageUcoLab no está arriba en este laboratorio y ningún PR de la tanda lo toca.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-03 · **Capa probable:** Componente externo (MessageUcoLab) / Backend · **Estado:** Abierto (sin cambio; no verificado: componente externo no levantado)
- **Pasos:** Mensajes > Crear mensaje con esos contenidos.
- **Esperado:** Sanear o advertir; marcadores balanceados.
- **Obtenido:** Se aceptan y guardan. El front de la app interpola como texto (no se probó la salida en la app); riesgo si un cliente renderiza `mensajeUsuario` como HTML o un marcador roto llega al usuario.
- **Evidencia:** `evidencia/fase3-mensajes/4322482-f03-html.png`, `evidencia/fase3-mensajes/4325967-f03-marcador.png`
- **Notas / origen:** Origen: H3M-03.

### H-38 — Eliminar un mensaje es irreversible con un solo confirm nativo y sin historial

> **Verificación 2026-12-02:** MessageUcoLab no está arriba en este laboratorio y ningún PR de la tanda lo toca.

- **Severidad / flujo:** Media · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-03 · **Capa probable:** Componente externo (MessageUcoLab) · **Estado:** Abierto (sin cambio; no verificado: componente externo no levantado)
- **Pasos:** Mensajes > Eliminar una fila.
- **Esperado:** Confirmación explícita con el código y posibilidad de restaurar o rastro de la baja.
- **Obtenido:** Un selector de confirmación genérico del probador pulsó además el eliminar de las primeras filas y borró `MSG_ACCAPP010`, `MSG_ACCAPP011` y `MSG_ACCAPP012`; se recrearon desde la UI.
- **Evidencia:** Sin captura específica (ver `resultados/fase3-mensajes.md`)
- **Notas / origen:** Origen: H3M-08.

### H-39 — Listas y estados que no reaccionan a los eventos SSE

> **Verificación final 2026-12-03:** Dos roles, sin recargar (acciones del otro rol por API): la bandeja del docente pasa de 0 a 1 pendiente al radicar y vuelve a 0 ("Retirado por el estudiante") al retirar; el reclamo del estudiante pasa a "Rechazada" con la respuesta al resolverlo; el horario de la estudiante muestra "Cancelada" con el motivo al cancelar la sesión del 7/12; "Materias inscritas" baja de 6 a 5 al retirar la matrícula. Cada cambio aparece en menos de 5 s. No se revisó la lista de solicitudes de sesión del coordinador. Evidencia: `evidencia/final-2026-12-03/H-39-*.jpg`, `evidencia/final-2026-12-03/H-39-notas.txt`.

> **Verificación 2026-12-02:** Ningún PR de la tanda trata los eventos SSE de estas listas y la prueba exige dos sesiones con cambios de datos; no se ejecutó.

- **Severidad / flujo:** Media · Tiempo real (SSE)
- **Rol:** Docente, Coordinador, Estudiante · **Caso:** F-01, F-03, F-08, F-10, F-11 · **Capa probable:** Frontend (no escucha el evento) o Backend (evento faltante) · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** Con dos sesiones abiertas, ejecutar la acción de un rol y observar el otro 12-15 s sin recargar.
- **Esperado:** Reflejo sin recargar (CONSTITUTION: reactividad por SSE, sin polling).
- **Obtenido:** No cambian sin recargar: lista de solicitudes de sesión (coordinador con 4 pendientes y "Mostrando 1 a 2 de 2"; docente con la aprobada aún "pendiente"), estado del reclamo del estudiante tras la resolución (Mariana, Mateo), bandeja de reclamos del docente tras radicar/retirar (Mateo, Isabella; el menú "Justificaciones" no tiene contador), horarios del estudiante tras cancelar una sesión (Mateo) y "Mis Materias" tras el retiro (Isabella). Sí funcionan: SSE sin token en la URL, 0 peticiones en 45 s de reposo, reconexión tras cortar la red 12 s, contadores de solicitudes y alertas, "Presentes" del docente (5,5 s) y toma/alertas del estudiante.
- **Evidencia:** `evidencia/fase2/5846710-f01-docente.png`, `evidencia/fase2/5846813-f01-coord.png`, `evidencia/fase2/7620583-f03-mariana-despues.png`, `evidencia/fase2/6688560-f10-mateo.png`, `evidencia/fase2/1496785-f11-isabella.png`
- **Notas / origen:** Origen: fase2 H2-04. Las revisiones de cancelación se reportan aparte con mayor severidad (H-01). No ejecutado: evento de grupo ajeno no llega a otro docente. Ver H-09: pruebas de tiempo real de las Fases 1-2 a revalidar tras corregir el alias de Redis.

### H-40 — El registro público revela si un documento o correo ya existe

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`. Nota: el SP faltaba en la migración 82; se agregó y se revalidó: respuesta idéntica y aviso REGISTRO_CUENTA_EXISTENTE al titular.

- **Severidad / flujo:** Media · Seguridad
- **Rol:** Estudiante (público) · **Caso:** F-05 · **Capa probable:** Backend · **Estado:** Abierto
- **Pasos:** `/matricula/qr` con documento 1036100182 o correo `isabella.montoya@uco.edu.co`.
- **Esperado:** Mensaje que no confirme la existencia de la cuenta.
- **Obtenido:** "Ya tienes una cuenta registrada. Inicia sesión para completar tu matrícula."
- **Evidencia:** `evidencia/fase2/6338991-f05-dup-doc.png`
- **Notas / origen:** Origen: fase2 H2-12. Es un equilibrio con la usabilidad; se deja Media por ser un endpoint sin autenticación.

### H-41 — No hay límite de intentos de PIN de matrícula

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Media · Seguridad
- **Rol:** Estudiante · **Caso:** F-05 · **Capa probable:** Backend · **Estado:** Abierto
- **Pasos:** Un estudiante autenticado prueba 6 PIN inexistentes en `/matricula/pin`.
- **Esperado:** Bloqueo o espera progresiva tras varios intentos fallidos.
- **Obtenido:** Siempre "El código de matrícula no es válido o ya no está disponible."
- **Evidencia:** `evidencia/fase2/6423904-f05-pin-ya-cuenta.png` (contexto)
- **Notas / origen:** Origen: fase2 H2-13.

### H-42 — EICAR incrustado en un PDF se acepta como "analizado correctamente" (no concluyente)

- **Severidad / flujo:** Media · Seguridad
- **Rol:** Estudiante · **Caso:** F-03 · **Capa probable:** Backend / Infra (ClamAV) · **Estado:** No reproducible
- **Pasos:** Adjuntar un PDF con cabecera `%PDF-1.4`, la cadena EICAR en el cuerpo y `%%EOF` en un reclamo.
- **Esperado:** Ser marcado como malware por ClamAV o rechazado.
- **Obtenido:** "Archivo \"soporte.pdf\" cargado y analizado correctamente."; reclamo REC-58C5068E radicado con ese soporte descargable por el docente.
- **Evidencia:** `evidencia/fase2/1189091-f03-eicar-pdf.png`, `evidencia/fase2/1194194-f03-eicar-pdf-res.png`
- **Notas / origen:** Origen: fase2 H2-08. Un antivirus puede no marcar EICAR incrustado; el archivo EICAR íntegro por la API no se pudo probar desde la UI (el cliente exige PDF/PNG/JPEG). Se recomienda probar ClamAV directo contra el endpoint. Pendiente: .exe, > 5 MB y 0 bytes.

### H-43 — Seguimiento > Indicadores del decano no tiene estado de error, reintento ni indicador de carga

> **Verificación 2026-12-02:** `uco-decano` > Seguimiento > Indicadores: con 8 s de retraso muestra "Cargando indicadores..."; con 500 simulado muestra "Servicio no disponible" con botón "Reintentar", y al reintentar con respuesta real carga los indicadores. Evidencia: `evidencia/medias-2026-12-02/*-H-43-*.png`.

- **Severidad / flujo:** Media · Textos y UX
- **Rol:** Decano · **Caso:** R-DEC-06 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `uco-decano` > `/app/decano/seguimiento/indicadores` con `GET /api/v1/decano/indicadores` respondiendo 500 (interceptor de Playwright; el backend no falló) y con retraso de 8 s.
- **Esperado:** Estado de error con mensaje del backend y botón "Reintentar"; indicador de carga visible.
- **Obtenido:** Toast "Error de prueba" (el mensaje simulado), panel en blanco, sin botón de reintento; durante la espera de 8 s, sin spinner ni texto.
- **Evidencia:** `evidencia/decano/3948951-R-DEC-06-error-500.png`, `evidencia/decano/3900845-R-DEC-06-red-lenta-cargando.png`
- **Notas / origen:** Origen: decano H-1. El 500 fue provocado, no un fallo real.

**Severidad Baja**

### H-44 — Etiquetas inconsistentes en la toma de asistencia

> **Corrección 2026-12-01 (PR shesho22/AsistenciasUCO-Frontend#179, mezclado a develop como 2c3785f; verificada con ng serve contra el laboratorio):** toda la pantalla usa Presente / Falta / Excusa / Sin registro (lista de la sesión, filtros, móvil, cabecera de la toma «Presentes: 3 · Faltas: 1 · Excusas: 0», selector de modo, cierre, «Todos con falta» y aviso de rotación).

> **Verificación en laboratorio 2026-12-01:** La lista de la sesión usa "Asistencia Normal / Sin Justa Causa / Excusa", pero el panel de la toma manual sigue con "Presente / Falta / Excusa" y el resumen "presentes / ausentes / excusas"; el diálogo de modo dice "Marcas presentes, ausentes y excusas".

- **Severidad / flujo:** Baja · Toma de asistencia
- **Rol:** Docente · **Caso:** R-DOC-14, F-02 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio; PR shesho22/AsistenciasUCO-Frontend#179)
- **Pasos:** Revisar tomas abiertas/cerradas y sesiones sin toma; abrir una toma manual con alumnos sin marca.
- **Esperado:** Vocabulario único y texto de QR/PIN solo en tomas QR/PIN.
- **Obtenido:** Etiquetas mezcladas y el texto de QR en una toma manual.
- **Evidencia:** `evidencia/docente/4604577-gca-hoy.png`
- **Notas / origen:** Origen: docente H-11, fase2 H2-16.

### H-45 — El campo PIN acepta letras

> **Verificación en laboratorio 2026-12-01:** Al escribir "abc123" en el PIN el campo queda en "123" (inputmode numeric, máximo 6).

- **Severidad / flujo:** Baja · Toma de asistencia
- **Rol:** Estudiante · **Caso:** R-EST-17 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `/app/asistencia/pin`, escribir "abc123".
- **Esperado:** El campo solo admite 6 dígitos.
- **Obtenido:** Conserva "abc123"; no se envió.
- **Evidencia:** Sin captura específica (ver `resultados/estudiante.md`)
- **Notas / origen:** Origen: estudiante H-05.

### H-46 — El menú de una sesión ofrece acciones que no aplican

> **Verificación en laboratorio 2026-12-01:** Sesión cancelada: solo "Ver detalles". Sesión con asistencia: sin "Cancelar sesión". Sesión futura: sí la ofrece.

- **Severidad / flujo:** Baja · Toma de asistencia
- **Rol:** Docente · **Caso:** R-DOC-09, F-10 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Sesión #5 (cancelada por festivo) > Acciones; sesión #2 (ejecutada) > Acciones.
- **Esperado:** Solo las acciones aplicables al estado de la sesión.
- **Obtenido:** Se ofrecen acciones que no aplican; no se ejecutó ninguna en la cancelada. En la ejecutada el backend responde "La sesión ya terminó y tiene asistencia registrada; no se puede cancelar. Las correcciones se hacen por reclamo.".
- **Evidencia:** Sin captura específica (ver `resultados/docente.md`)
- **Notas / origen:** Origen: docente H-10, fase2 H2-16. Observación sin verificar: `/app/asistencia` de un docente sin grupos (`julian.hoyos`) muestra "+ Nueva Sesión" y "Más" sin grupo seleccionado (no se pulsaron).

### H-47 — El plazo de reclamo mostrado es de 6 días y el plan dice 5

> **Verificación final 2026-12-03:** El vencimiento es la fecha de la sesión (hora local) más 5 días, hasta las 23:59: sesión del 04/08 vence el 09/08 23:59; del 30/11, "Justificable hasta 2026-12-05 23:59"; del 01/12, 06/12 23:59 (`fechaLimiteReclamoUtc` 2026-12-07T04:59:59.9Z). Antes la sesión del 03/08 vencía el 09/08. Evidencia: `evidencia/final-2026-12-03/H-47-plazo-sesion-mas-5-dias.jpg`, `evidencia/final-2026-12-03/H-47-faltas-reclamables-api.txt`.

- **Severidad / flujo:** Baja · Reclamos
- **Rol:** Estudiante · **Caso:** R-EST-14, F-03 · **Capa probable:** Por decidir (negocio) · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** Revisar una falta con "Plazo vencido" en Faltas por reclamar. En F-03 el aviso de la sesión del 30/11 daba plazo hasta 06/12/2026 00:00.
- **Esperado:** Confirmar si el plazo cuenta desde la sesión o desde el aviso de falta.
- **Obtenido:** 6 días naturales desde la sesión; el plan dice 5.
- **Evidencia:** Sin captura específica
- **Notas / origen:** Origen: estudiante (observación de R-EST-14), fase2 F-03.

### H-48 — Al rechazar la propuesta de cancelación solo se notifica al docente

- **Severidad / flujo:** Baja · Alertas y cancelación por 20 %
- **Rol:** Docente, Estudiante, Coordinador · **Caso:** F-04 · **Capa probable:** Por decidir (negocio) · **Estado:** No es defecto (decisión 2026-12-02: no se avisa al estudiante)
- **Pasos:** `sandra.ocampo` rechaza la propuesta de cancelación de Brayan.
- **Esperado:** Según la regla: o se notifica al estudiante o se confirma que no corresponde (nunca supo de la propuesta).
- **Obtenido:** Verificado por el orquestador en Gmail: el rechazo solo se notificó al docente (la bitácora esperaba aviso también al estudiante).
- **Evidencia:** Gmail de pruebas; hora 2026-11-30T23:05:30 (ver `resultados/fase2-correos.md`)
- **Notas / origen:** Origen: verificación del orquestador, fase2-correos F-04.

### H-49 — El texto de confirmación de la propuesta menciona al decano como decisor

> **Verificación en laboratorio 2026-12-01:** El diálogo dice "enviará la solicitud al coordinador para que evalúe y decida".

- **Severidad / flujo:** Baja · Alertas y cancelación por 20 %
- **Rol:** Docente · **Caso:** F-04 · **Capa probable:** Frontend / catálogo de mensajes · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Docente propone la cancelación de un estudiante en pérdida.
- **Esperado:** Texto coherente con la regla vigente: decide el coordinador.
- **Obtenido:** Texto con "coordinador o decano"; la bandeja del decano sí dice "La decisión final la toma el coordinador". El decano no tiene botones de decidir (cumple la regla).
- **Evidencia:** `evidencia/fase2/7775908-f04-confirm.png`
- **Notas / origen:** Origen: fase2 H2-11. Escalamiento al decano N-A (ver N-A).

### H-50 — Aviso "grupo no habilitado para matrícula" al abrir decisiones de un grupo cerrado

> **Verificación en laboratorio 2026-12-01:** En Fundamentos de Administración 2026-1 (beatriz.arango) padrón, decisiones y justificaciones abren sin el aviso de matrícula.

- **Severidad / flujo:** Baja · Alertas y cancelación por 20 %
- **Rol:** Docente · **Caso:** F-13 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Abrir las decisiones de inasistencia de un grupo de un período cerrado.
- **Esperado:** Sin aviso de matrícula en esa pantalla.
- **Obtenido:** "El grupo seleccionado no se encuentra habilitado para matrícula."
- **Evidencia:** Sin captura específica
- **Notas / origen:** Origen: fase2 H2-16.

### H-51 — Reprogramar el horario de una sesión no muestra confirmación

> **Verificación en laboratorio 2026-12-01:** Ajustar horario muestra "Sesión actualizada." y la fila cambia al nuevo horario.

- **Severidad / flujo:** Baja · Sesiones extraordinarias
- **Rol:** Docente · **Caso:** F-10 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `maria.rostagno` > ajustar horario de la sesión 2026-12-09 (11-13 a 08-10).
- **Esperado:** Aviso de confirmación (como en cancelar: "Sesión cancelada. Estudiantes notificados: 2.").
- **Obtenido:** Sin mensaje de confirmación.
- **Evidencia:** `evidencia/fase2/6688560-f10-mateo.png` (contexto)
- **Notas / origen:** Origen: fase2 H2-15. Relacionado con H-23 y H-62.

### H-52 — Las matrículas por PIN no generan correo

> **Verificación final 2026-12-03:** `ana.gomez` se matricula con el PIN de Programación I G1 (`POST /estudiante/matricular-grupo` 201): en 5 s la cola de Notificaciones tiene `MATRICULA_CONFIRMADA_ESTUDIANTE` ENTREGADA (1 intento) con el curso, el docente y el período 2026-2. Repetir el PIN da 409 MQR_004 y sigue habiendo un solo correo. La consulta nueva sobre `uv_grupo`, `uv_periodo_academico`, `uv_usuario` y `uv_docente_identidad` corre bien contra SQL Server real. Evidencia: `evidencia/final-2026-12-03/H-52-cola-notificaciones.txt`.

- **Severidad / flujo:** Baja · Matrícula y alta
- **Rol:** Estudiante · **Caso:** F-05 · **Capa probable:** Por decidir (negocio) · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** Matricular por PIN en Programación I G2 y Gestión de la Calidad G1.
- **Esperado:** Definir si debe haber correo de matrícula confirmada.
- **Obtenido:** Verificado por el orquestador en Gmail: ninguno llegó.
- **Evidencia:** Gmail de pruebas (ver `resultados/fase2-correos.md`)
- **Notas / origen:** Origen: verificación del orquestador. El alta pública por QR y el alta manual sí envían verificación/activación.

### H-53 — Códigos crudos en avisos y nombre en mayúsculas

> **Verificación en laboratorio 2026-12-01:** Admitir estudiante: "La cuenta de acceso quedó en estado Pendiente de verificación.". El nombre en mayúsculas del decano de prueba es el dato tal como se guardó ("PRUEBA DECANO" en la BD), no un fallo de presentación.

- **Severidad / flujo:** Baja · Matrícula y alta
- **Rol:** Administrador · **Caso:** F-06, F-07 · **Capa probable:** Frontend / Backend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Admitir un estudiante nuevo (F-07) y crear un decano nuevo (F-06).
- **Esperado:** Texto institucional sin códigos y capitalización normal.
- **Obtenido:** Estado en código crudo y nombre en mayúsculas.
- **Evidencia:** `evidencia/fase2/8216627-f06-decano-form.png`
- **Notas / origen:** Origen: fase2 H2-14 (la parte "no aparece en el listado" se agrupó en H-24).

### H-54 — Mensaje técnico y doble punto ante token inválido de matrícula QR

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`. Nota: falta revisar cómo lo pinta el Frontend.

- **Severidad / flujo:** Baja · Matrícula y alta
- **Rol:** Estudiante (público) · **Caso:** R-EST-18 · **Capa probable:** Backend (mensaje de validación) y Frontend (prefijo) · **Estado:** Abierto
- **Pasos:** `/matricula/qr?t=zzz` sin sesión.
- **Esperado:** Mensaje institucional sin nombres de campo técnicos ni signos duplicados (el token sí se quita de la URL).
- **Obtenido:** Mensaje con prefijo técnico y doble punto; consola 404 y 400. El PIN inexistente en `/matricula/pin` sí da un mensaje claro.
- **Evidencia:** `evidencia/estudiante/3908898-R-EST-18-qr-token-invalido.png`
- **Notas / origen:** Origen: estudiante H-06.

### H-55 — La página de activación no muestra el usuario de acceso

> **Verificación final 2026-12-03:** Se creó la cuenta `e2e.fin.coord` (alta del decano, H-63), se tomó el enlace del correo de activación de la cola de Notificaciones y al activarla la página dice "Inicia sesión con tu correo e2e.fin.coord@uco.edu.co.". El inicio de sesión de la cuenta nueva no se probó (H-03, externo). Evidencia: `evidencia/final-2026-12-03/H-55-activacion-muestra-correo-de-acceso.jpg`.

- **Severidad / flujo:** Baja · Matrícula y alta
- **Rol:** Docente, Coordinador, Decano (cuentas nuevas) · **Caso:** ACT-1d · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** Activar la cuenta e intentar entrar con `e2e.docente.alta`.
- **Esperado:** Mostrar en la confirmación con qué usuario se inicia sesión (el correo).
- **Obtenido:** Solo "Su correo fue verificado. Ya puede iniciar sesión."
- **Evidencia:** `evidencia/activacion/1685202-activacion-2-resultado.png`, `evidencia/activacion/1785789-activacion-4-login-username.png`
- **Notas / origen:** Origen: activacion hallazgo 5.

### H-56 — "Docente titular" vacío en Info y alumnos

> **Verificación en laboratorio 2026-12-01:** "Docente titular: María Elena Rostagno Valencia" en Info y alumnos.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Docente · **Caso:** R-DOC-05 · **Capa probable:** Frontend / Backend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `adriana.vargas` > Estadística G1 > Más > Info y alumnos.
- **Esperado:** Nombre del docente titular.
- **Obtenido:** "DOCENTE TITULAR:" sin valor.
- **Evidencia:** `evidencia/docente/3596176-info.png`
- **Notas / origen:** Origen: docente H-9.

### H-57 — Inactivar un plan de estudio no pide confirmación

> **Verificación en laboratorio 2026-12-01:** "Inactivar plan" abre un diálogo de confirmación.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Coordinador · **Caso:** R-COO-15 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Planes de Estudio > Más acciones > Inactivar plan.
- **Esperado:** Diálogo de confirmación con aviso de impacto (como inactivar asignatura o desactivar docente).
- **Obtenido:** El plan se inactiva de inmediato. El menú de Plan 2024 no se ejecutó para no afectar datos reales.
- **Evidencia:** `evidencia/coordinador/4635084-plan-2024-dialogo.png`
- **Notas / origen:** Origen: coordinador H-07.

### H-58 — Un plan de otro programa queda en "Cargando…" en vez de acceso denegado

> **Corrección 2026-12-01 (PR shesho22/AsistenciasUCO-Frontend#179, mezclado a develop como 2c3785f; verificada con ng serve contra el laboratorio):** un 404 se clasifica como «No encontrado» y muestra el mensaje del backend («El recurso solicitado no existe.»), sin invitar a reintentar.

> **Verificación en laboratorio 2026-12-01:** Ya no queda en "Cargando…": muestra un error y "Volver a Planes de Estudio". Pero el texto es "El servidor no pudo procesar la consulta. Inténtalo de nuevo en unos minutos." aunque el backend respondió 404 "El recurso solicitado no existe.".

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Coordinador · **Caso:** R-COO-26 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio; PR shesho22/AsistenciasUCO-Frontend#179)
- **Pasos:** `lina.agudelo` abre `/app/coordinador/planes-estudio/7503cce7-a760-5af8-a2f6-c98638761371/editar` (y `/malla`), plan de Sistemas.
- **Esperado:** Acceso denegado o mensaje de no encontrado.
- **Obtenido:** Pantalla en "Cargando…" sin mensaje; consola con 404 de recurso. No se filtran datos.
- **Evidencia:** `evidencia/coordinador/5546536-plan-ajeno-editar.png`
- **Notas / origen:** Origen: coordinador H-08.

### H-59 — Cifras de universo inconsistentes en las tarjetas del administrador

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Administrador · **Caso:** R-ADM-01, R-ADM-23 · **Capa probable:** Backend (denominador) · **Estado:** Abierto
- **Pasos:** Dashboard e Indicadores del administrador frente a Personas > Decanos / Docentes.
- **Esperado:** Denominadores coherentes con los listados.
- **Obtenido:** Cifras que no cuadran con los listados.
- **Evidencia:** `evidencia/admin/3522769-R-ADM-01.png`
- **Notas / origen:** Origen: admin H-5.

### H-60 — La facultad exige decano y el nombre se corta en 50 caracteres sin aviso

> **Verificación en laboratorio 2026-12-01:** El formulario avisa "El nombre no puede superar los 50 caracteres (tiene 72)." y explica que el decano es requisito normativo.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Administrador · **Caso:** R-ADM-04, R-ADM-05 · **Capa probable:** Frontend / plan de pruebas · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Admin > Nueva Facultad; probar nombre largo.
- **Esperado:** Plan alineado con el producto (mover 04/05 a F-06) y aviso al exceder 50 caracteres.
- **Obtenido:** "Toda facultad institucional debe contar con un decano titular"; el maxlength corta en 50 en silencio (hay leyenda 3-50). La facultad "sin decano" solo se logra con "Registrar decano > Sin facultad por ahora". En F-06 el alta con decano nuevo funcionó.
- **Evidencia:** `evidencia/admin/3775637-R-ADM-04-form.png`, `evidencia/admin/3805423-R-ADM-04-sin-decano.png`
- **Notas / origen:** Origen: admin H-6.

### H-61 — El menú del coordinador sin programa muestra todos los ítems aunque redirigen

> **Verificación en laboratorio 2026-12-01:** mauricio.quintero solo ve "Panel Principal" y su perfil, con el aviso de programa sin asignar.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Coordinador · **Caso:** R-COO-23 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Entrar con ambas cuentas.
- **Esperado:** Menú reducido o sin ítems de coordinación.
- **Obtenido:** Menú completo; el aviso "Aún no tiene un programa asignado" sí aparece.
- **Evidencia:** Sin captura específica
- **Notas / origen:** Origen: coordinador H-10.

### H-62 — Auditoría: filtro de acción exacto, sin filtro por usuario y sin algunas entradas

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Administrador · **Caso:** R-ADM-21, F-12 · **Capa probable:** Backend / Frontend · **Estado:** Abierto
- **Pasos:** Auditoría > filtrar por acción parcial; revisar el rastro tras F-05, F-06 y F-10.
- **Esperado:** Filtro parcial, filtro por usuario (plan) y cobertura de esas acciones.
- **Obtenido:** Resultados 0 en parciales; faltan las entradas indicadas. El resto del rastro es correcto y sin contraseñas ni tokens.
- **Evidencia:** `evidencia/admin/4326760-R-ADM-21.png`, `evidencia/admin/4370591-R-ADM-21-rango.png`
- **Notas / origen:** Origen: admin H-8, fase2 H2-15 (parte de auditoría) y F-12. Se eligió Baja, la menor, ante la duda de si las entradas faltantes son obligatorias para la acreditación.

### H-63 — Alta de programa del decano bloqueada si la facultad no tiene coordinadores disponibles

> **Verificación final 2026-12-03:** `paula.zuluaga` (Ciencias de la Salud, sin coordinadores libres): "+ Nuevo programa" muestra "Tu facultad no tiene coordinadores libres. Registra aquí al coordinador del nuevo programa." con los datos del coordinador; con datos `e2e.fin` el aviso fue "Coordinador y programa registrados." y el programa "e2e.fin Programa Final" quedó listado. Evidencia: `evidencia/final-2026-12-03/H-63-decano-nuevo-programa-con-coordinador.jpg`, `evidencia/final-2026-12-03/H-63-decano-programa-y-coordinador-registrados.jpg`.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Decano · **Caso:** R-DEC-16 · **Capa probable:** Datos de prueba / Por decidir (negocio) · **Estado:** Corregido (verificado en laboratorio 2026-12-03)
- **Pasos:** `paula.zuluaga` > Mi facultad > Programas > Gestión de programas > "+ Nuevo programa".
- **Esperado:** Alta de programa posible o aviso del camino alterno.
- **Obtenido:** Selector vacío; validaciones de nombre, tipo y coordinador correctas. En F-06 el decano `andres.ospina` sí creó coordinador nuevo y "Programa E2E Alta" en un solo formulario.
- **Evidencia:** Sin captura específica (ver `resultados/decano.md`)
- **Notas / origen:** Origen: decano H-3. Informativo: depende de los datos.

### H-64 — La cabecera del Catálogo dice "Producción" mientras se editan valores del ambiente Desarrollo

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-05 · **Capa probable:** Componente externo (Catálogo de Parámetros) · **Estado:** Externo (Catálogo de Parámetros; por reportar)
- **Pasos:** `/app/admin/configuracion/parametros` > cabecera y pestaña Metadatos.
- **Esperado:** Ambiente coherente con lo que se edita y metadato para todos los parámetros.
- **Obtenido:** Confunde sobre qué ambiente se está cambiando.
- **Evidencia:** `evidencia/fase3-parametros/2395087-tab-Metadatos.png`
- **Notas / origen:** Origen: H3P-03.

### H-65 — Un parámetro deshabilitado se informa como 404 RESOURCE_NOT_FOUND

> **Corrección 2026-12-01:** Corregido (verificado en laboratorio). Rama `integracion/e2e-correcciones-2026-12-01` (BD y Backend) o `fix/alias-redis-cache-unico` (Infra); detalle en `resultados/revalidacion.md`.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Estudiante (público) · **Caso:** F3-11 · **Capa probable:** Backend · **Estado:** Abierto
- **Pasos:** Editar `MATRICULA_QR.HABILITADA` a false y llamar `/public/matricula-qr/validar`.
- **Esperado:** 403/503 con código propio.
- **Obtenido:** 404 `RESOURCE_NOT_FOUND`. El cambio sí se aplicó sin reiniciar (~6 s) y al restaurar volvió de inmediato a `MQR_001`.
- **Evidencia:** `evidencia/fase3-parametros/` (f11-editado, f11-restaurado)
- **Notas / origen:** Origen: H3P-05. Con el componente caído la consola registra el 502 del proxy (esperado).

### H-66 — El plan y la documentación no coinciden con lo que ofrecen el Catálogo y MessageUcoLab

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-03, F3-05 · **Capa probable:** Por decidir (negocio) / documentación · **Estado:** Por corregir (decisión 2026-12-02: alinear la documentación)
- **Pasos:** Comparar el plan con el Catálogo y con Mensajes > Crear mensaje.
- **Esperado:** Documentación alineada con la herramienta real.
- **Obtenido:** `E2E F303A` → `MSG_E2E_F303A`; un código con `_` se rechaza ("letras, números o espacios (sin MSG_)") aunque los de la app usan `_` (`MQR_001` → `MSG_MQR001`).
- **Evidencia:** `evidencia/fase3-mensajes/4312000-f03-valido.png`
- **Notas / origen:** Origen: H3P-06 y H3M-04 (fusionados).

### H-67 — Mensajes: la búsqueda no acepta el código canónico y el texto de "sin resultados" engaña

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-01 · **Capa probable:** Componente externo (MessageUcoLab) · **Estado:** Externo (MessageUcoLab; por reportar)
- **Pasos:** Mensajes > buscar `MQR_001` y `ZZZNOEXISTE`.
- **Esperado:** Encontrar el código que muestra la app y un aviso de búsqueda sin resultados.
- **Obtenido:** 0 filas con el código canónico; aviso engañoso.
- **Evidencia:** `evidencia/fase3-mensajes/4106038-f01-busqueda-MQR001.png`, `evidencia/fase3-mensajes/4111765-f01-sin-resultados.png`
- **Notas / origen:** Origen: H3M-01 y H3M-02 (fusionados). No existen filtro usuario/técnico ni etiqueta `es`.

### H-68 — Con MessageUcoLab caído el aviso es el texto crudo en inglés del gateway

> **Verificación en laboratorio 2026-12-01:** Con MessageUcoLab apagado (escenario básico), /app/admin/mensajes muestra "Administración de mensajes no disponible" y "El componente de mensajes no respondió." con "Reintentar", en español.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-09 · **Capa probable:** Frontend / proxy · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Detener `ext-mensajes-app` y abrir `/app/admin/mensajes`.
- **Esperado:** Mensaje institucional en español.
- **Obtenido:** Tarjeta de error con Reintentar y texto en inglés; el menú se mantiene y el único 5xx es el 502 del proxy.
- **Evidencia:** `evidencia/fase3-mensajes/4617589-f09-caido-admin.png`
- **Notas / origen:** Origen: H3M-05.

### H-69 — Tras activar una versión anterior de la plantilla, el editor sigue mostrando el texto de la versión cargada

> **Verificación en laboratorio 2026-12-01:** Se guardó una v3 de FALTA_ASISTENCIA_SESION_ESTUDIANTE con "[H-69]" en el asunto y se activó la v1 desde el historial: el editor mostró al instante el asunto de la v1 y "Versión activa: v1". La v1 queda activa (estado original); la v3 queda en el historial.

- **Severidad / flujo:** Baja · Administración y estructura académica
- **Rol:** Administrador · **Caso:** F3-04 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `/app/admin/configuracion/correo` > plantilla `FALTA_ASISTENCIA_SESION_ESTUDIANTE` > Activar la v1 desde el historial.
- **Esperado:** El editor se actualiza con la versión activada.
- **Obtenido:** Muestra el texto anterior hasta recargar.
- **Evidencia:** `evidencia/fase3-mensajes/4571408-f04-restaurado.png`
- **Notas / origen:** Origen: H3M-07. Las versiones no se pueden eliminar desde la UI.

### H-70 — El Cierre masivo abre con el período 2026-1 preseleccionado

> **Verificación en laboratorio 2026-12-01:** Cierre masivo abre con "Seleccione un período".

- **Severidad / flujo:** Baja · Cierre de período
- **Rol:** Administrador · **Caso:** R-ADM-22 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Admin > Cierre masivo.
- **Esperado:** Opción vacía inicial.
- **Obtenido:** "Periodo 2026-1" ya elegido; la confirmación existe y Cancelar no ejecuta.
- **Evidencia:** `evidencia/admin/4416538-R-ADM-22-sin-periodo.png`, `evidencia/admin/4418685-R-ADM-22-dialogo.png`
- **Notas / origen:** Origen: admin H-7.

### H-71 — El stream SSE se solicita dos veces al cargar una pantalla

- **Severidad / flujo:** Baja · Tiempo real (SSE)
- **Rol:** Estudiante, Docente · **Caso:** F-08 · **Capa probable:** Frontend · **Estado:** No es defecto (dos canales SSE distintos)
- **Pasos:** Cargar cualquier pantalla con sesión abierta y mirar la red.
- **Esperado:** Una sola conexión SSE.
- **Obtenido:** Dos solicitudes.
- **Evidencia:** Sin captura (observación de red)
- **Notas / origen:** Origen: fase2 H2-16. Ver H-09: pruebas de tiempo real de las Fases 1-2 a revalidar tras corregir el alias de Redis.

### H-72 — Dos 401 en consola tras ~13 minutos de sesión abierta

> **Verificación en laboratorio 2026-12-01:** Sesión de estudiante (mateo.giraldo) abierta 6,5 min con un access token de 5 min. Al navegar a Mis Materias con el token vencido la app renovó la sesión con una redirección a Keycloak (sin pedir clave) y volvió a la página pedida; ni la consola ni la red registraron 401. No se probó la ventana completa de ~13 min.

- **Severidad / flujo:** Baja · Seguridad
- **Rol:** Estudiante · **Caso:** F-02, F-03 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** Mantener una sesión de estudiante abierta ~13 minutos.
- **Esperado:** Renovación silenciosa o cierre limpio de sesión.
- **Obtenido:** Dos 401 en consola; sin mayor impacto observado.
- **Evidencia:** Sin captura (consola)
- **Notas / origen:** Origen: fase2 H2-16. No se verificó si hubo renovación posterior.

### H-73 — La CSP bloquea Google Fonts en el widget de Mensajes

- **Severidad / flujo:** Baja · Seguridad
- **Rol:** Administrador · **Caso:** R-ADM-24 · **Capa probable:** Frontend / Seguridad (CSP) · **Estado:** Externo (Seguridad; por reportar)
- **Pasos:** Admin > Mensajes.
- **Esperado:** Sin violaciones de CSP en consola.
- **Obtenido:** "Loading the stylesheet 'https://fonts.googleapis.com/css2?...' violates ... style-src 'self' 'unsafe-inline' http://localhost:5175".
- **Evidencia:** `evidencia/admin/4475560-R-ADM-24-mensajes.png`
- **Notas / origen:** Origen: admin H-9.

### H-74 — Mensajes de Keycloak en inglés

- **Severidad / flujo:** Baja · Textos y UX
- **Rol:** Coordinador, Estudiante · **Caso:** R-COO-24, F-05 · **Capa probable:** Por decidir (negocio) — tema del componente de Seguridad · **Estado:** Externo (Seguridad; por reportar)
- **Pasos:** Entrar con `esteban.rendon` (inactivo) o con una cuenta de alta pública sin verificar.
- **Esperado:** Texto en español y, para cuentas sin verificar, indicar que falta verificar el correo.
- **Obtenido:** Mensaje en inglés.
- **Evidencia:** `evidencia/coordinador/5150060-login-esteban.rendon.png`, `evidencia/fase2/0285993-f05-login-sin-verificar.png`
- **Notas / origen:** Origen: coordinador H-09 (parte), fase2 H2-16. Es un componente de Seguridad, fuera del alcance directo del backend de Asistencias.

### H-75 — Textos sin pulir en formularios y tablas del coordinador

> **Corrección 2026-12-01 (rama BD `fix/e2e-h75-catalogo`, migración 86, aplicada en el laboratorio):** Componente queda Básicas / Específicas / Institucionales / Electivas y el área ISW «Ingeniería de Software»; la resolución por nombre ignora tildes, así que los nombres viejos siguen resolviendo. Verificado en el formulario de asignatura del coordinador.

> **Verificación en laboratorio 2026-12-01:** El dashboard y la lista de planes del coordinador ya dicen "Créditos totales". Los componentes "basicas / especificas / institucionales / electivas" y el área "Ingenieria de Software" vienen así de las tablas Componente y Area de la BD; el Frontend los muestra tal cual. Falta corregir los datos del catálogo (BD).

- **Severidad / flujo:** Baja · Textos y UX
- **Rol:** Coordinador · **Caso:** R-COO-14, R-COO-17 · **Capa probable:** Frontend / catálogos · **Estado:** Corregido (verificado en laboratorio; migración 86; PR johnjduque/gestion-asistencia-db#179)
- **Pasos:** Formulario de asignatura y dashboard del coordinador.
- **Esperado:** Textos con tilde y capitalización correctos.
- **Obtenido:** Lo descrito.
- **Evidencia:** Sin captura específica
- **Notas / origen:** Origen: coordinador H-09 (parte).

### H-76 — Cifras en cero o datos provisionales durante la carga

> **Corrección 2026-12-01 (rama Frontend `fix/e2e-h76-carga-frontend`, verificada con ng serve contra el laboratorio):** el panel del docente muestra «Cargando…» o «—» en Revisiones, Reclamos y Próxima clase hasta que llega cada respuesta (también Próxima clase del estudiante), y Correo muestra «Cargando…» en vez de «(0)» / «0 tipos».

> **Verificación en laboratorio 2026-12-01:** Decano (Áreas y panel) y perfil del administrador: sin cifras inventadas ("Cargando…" y luego el dato). Docente: "Asignaturas a cargo", "Alumnos" y "Grupos habilitados" muestran "—" al cargar, pero en el primer pintado aún aparecen "Revisiones pendientes: Sin datos", "Próxima clase: Sin clases" y "Reclamos pendientes: 0 · Bandeja al día" antes de la respuesta. Correo del administrador: "Plantillas (0)" y "0 tipos" mientras carga.

- **Severidad / flujo:** Baja · Textos y UX
- **Rol:** Docente, Administrador, Decano · **Caso:** R-DOC-01, R-DOC-03, R-ADM-02, R-DEC-05 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio; PR shesho22/AsistenciasUCO-Frontend#180)
- **Pasos:** Entrar a Dashboard y Mis Grupos del docente, Perfil del admin y Áreas del decano.
- **Esperado:** Estado de carga explícito, no un 0 inventado.
- **Obtenido:** Docente: "0 asignaturas", "—" alumnos, tabla vacía; admin: "Usuario Institucional"/"Consultando..."; decano: "0" áreas en la primera pasada (luego 8).
- **Evidencia:** Sin captura específica
- **Notas / origen:** Origen: docente H-12, observaciones de admin R-ADM-02 y decano R-DEC-05.

### H-77 — Fila "Sin Programa Asignado" en la tabla de programas del decano

> **Verificación en laboratorio 2026-12-01:** La tabla de programas del decano de Ingeniería ya no muestra la fila "Sin Programa Asignado".

- **Severidad / flujo:** Baja · Textos y UX
- **Rol:** Decano · **Caso:** R-DEC-01 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `uco-decano` (y `luz.cardona`) > Panel Principal.
- **Esperado:** Pseudo-programa filtrado de la tabla o tratado como grupo aparte.
- **Obtenido:** Fila presentada como un programa más.
- **Evidencia:** Sin captura específica
- **Notas / origen:** Origen: decano H-4.

### H-78 — Etiqueta ambigua del cupo en el detalle del grupo

> **Verificación en laboratorio 2026-12-01:** La etiqueta dice "Matriculados / cupo máximo 4 / 30".

- **Severidad / flujo:** Baja · Textos y UX
- **Rol:** Decano · **Caso:** R-DEC-13 · **Capa probable:** Frontend · **Estado:** Corregido (verificado en laboratorio)
- **Pasos:** `uco-decano` > Directorio > Grupos > "Ver sesiones" en Bases de Datos G1.
- **Esperado:** Etiqueta claramente asociada a su número.
- **Obtenido:** Etiqueta debajo del número.
- **Evidencia:** `evidencia/decano/3635565-R-DEC-13-detalle.png`
- **Notas / origen:** Origen: decano H-5.

## Correos verificados (Fase 2, matriz F-14)

El orquestador contrastó la bitácora de `resultados/fase2-correos.md` con la bandeja Gmail de pruebas.

- El resto de la matriz llegó como se esperaba: solicitud de sesión extraordinaria al coordinador, decisión (aprobada o rechazada) al docente, "Clase cancelada" a los estudiantes, aviso de falta por sesión al cerrar la clase (con tomas, plazo y enlace), decisiones de reclamo, solicitud de revisión recibida por el docente, resolución de cancelación aprobada y activación/verificación de las cuentas nuevas.
- El receso del 10/12 envía un correo individual por persona (~38): es correcto, no es hallazgo.
- Desvíos registrados: reprogramar una sesión no envía correo (H-23); la aprobación de la solicitud vencida del 21/11 notificó "Solicitud aprobada" al docente y "Nueva sesión de clase: Programación I (21/11/2026)" a los estudiantes (H-02); el rechazo de la propuesta de cancelación de Brayan solo notifica al docente (H-48); las matrículas por PIN no generan correo (H-52).
- Pendiente de comprobar en Gmail: el texto de los correos de rechazo de reclamo respecto de la definitividad de la decisión (H-14).

## Fase 3 y activación (origen de los hallazgos)

Los hallazgos de activación de cuentas (`resultados/activacion.md`, `resultados/diagnostico-activacion.md`), de infraestructura (`resultados/infra.md`) y de Fase 3 (`resultados/fase3-parametros.md`, `resultados/fase3-mensajes.md`) están integrados en la tabla general: H-03, H-04, H-27, H-55, H-09, H-06, H-35, H-36, H-37, H-38, H-64, H-65, H-66, H-67, H-68, H-69, H-66, H-06.
- Fusiones: H3P-07 y H3M-06 → H-06; H3P-06 y H3M-04 → H-66; H3M-01 y H3M-02 → H-67; H3P-01 no se duplica, es el síntoma de H-09.
- Resultados OK de Fase 3: carga embebida de ambos componentes con la sesión del administrador, propagación de un parámetro (~6 s) y de un mensaje (1,7-8 s) sin reiniciar el backend, caída y recuperación de cada componente (aviso con Reintentar, menú y flujos del docente intactos), y acceso denegado a docente y estudiante (403 en pantalla y en API).

<!-- FASE3 -->


## Datos de prueba que quedaron modificados

Consolidado de los agentes de Fase 1 y Fase 2 (más lo verificado por el orquestador).

**Administrador (Fase 1)**
- Periodo "2027-2 E2E" (con 3 recesos): creado y eliminado; 2026-1, 2026-2 y 2027-1 intactos.
- Parámetro `MATRICULA_QR.DURACION_MAXIMA_MINUTOS`: 60 → 45 → 60 (restaurado; deja 2 filas de historial).
- `marcela.duque`: segundo apellido cambiado y revertido ("Arango"). En Fase 1 no se creó "Facultad E2E Admin" ni se ejecutó cierre masivo.

**Coordinador (Fase 1, cuenta `lina.agudelo`)**
- Grupos "Psicometría G2" y "Ética E2E prueba compartido" (docente `fernando.rios`, 2026-2); el segundo no se puede eliminar desde la UI.
- Planes INP-2027 (activo, con asignatura E2E-001 y semestres), INP-1800 e INP-20271 (inactivos).

**Docente (Fase 1)**
- Tres solicitudes de sesión pendientes de `adriana.vargas` en Estadística General G1: "E2E larga" (3-dic 06:00-23:00), "E2E pasada" (21-nov 10-12) y "E2E pasada" (10-ene-2026 10-12). El docente no las puede retirar; las resuelve Carlos Mario Jaramillo y solo deben rechazarse.
- Emilio José Bedoya retirado de Gestión de la Calidad G1. Ventana de matrícula QR de Estadística G1 cerrada.
- Decano y estudiante: sin escrituras (R-DEC-16 se canceló en el formulario).

**Fase 2**
- Sesión extraordinaria #41 "E2E F01 hoy" (Programación I G1, con asistencia 2/2 y 4 tomas) y sesión #40 "Taller de refuerzo de ciclos" (21-nov, aprobada vencida). Rechazadas: la de mañana (12-01 12:00-13:00) y la sembrada de Cálculo Diferencial G3.
- Programación I G1: sesión reprogramada al 2026-12-09 (08:00-10:00) y cancelada la del 2026-12-14. Receso 2026-12-10 en 2026-2 (11 clases canceladas; irreversible: no se puede retirar).
- Isabella Montoya retirada de Programación I G1. Reclamos: Mateo (toma 3 aprobada, toma 2 rechazada), Isabella (retirado), Mariana (aprobado), Juan José (rechazado), REC-4B7A3CB7 (sin soporte) y REC-58C5068E (PDF con EICAR incrustado).
- Cancelaciones aprobadas: Santiago Restrepo y Alejandro Pineda; Brayan con propuesta rechazada (hub sin decisiones pendientes).
- Matrículas: `carlos.zapata` (`uco-estudiante`) y `tomas.arango` por PIN en Programación I G2 y Gestión de la Calidad G1 (cupo lleno); `laura.cardona` por PIN en Gestión de la Calidad G1; `jeronimo.castano` por PIN en Programación I G2; `e2e.matricula1` (QR público, sin verificar), `e2e.manual1` (manual en Fundamentos de Programación G1), `e2e.est.alta`, `e2e.docente.alta`, decano `e2e.decano.alta` y coordinador `e2e.coord.alta` (Programa E2E Alta, Facultad E2E Alta con decano `andres.ospina`). `esteban.rendon` reactivado.
- Período 2026-1 CERRADO (irreversible); 2026-2 sin cerrar. No se usó `reloj-sesion.ps1`.

**Activación de cuentas**
- `e2e.docente.alta` (activada con `la clave de laboratorio`; entra a Keycloak pero recibe 403, ver H-03) y `e2e.matricula1` (correo verificado; queda con `UPDATE_PASSWORD` pendiente, ver H-04). Los enlaces de ambos quedaron usados.

**Fase 3 (Catálogo de Parámetros y Mensajes)**
- Parámetros: `MATRICULA_QR.HABILITADA` (true) y `MATRICULA_QR.LIMITE_IP_POR_MINUTO` (20) editados y restaurados; los otros 18 metadatos sin diferencias; los parámetros SQL (5, 15, 20, 0) intactos porque todos los PUT fueron rechazados. `ext-parametros-app` y `ext-mensajes-app` quedaron arriba.
- Mensajes (MessageUcoLab, SurrealDB local): `MSG_MQR001` editado y restaurado. Por error del probador se pisó `MSG_ACCAPP001` (restaurado) y se borraron `MSG_ACCAPP010`, `MSG_ACCAPP011` y `MSG_ACCAPP012`, que se recrearon desde la UI con el contenido exacto de `MensajeUsuarioErrorCode.java` (Funcional, Error, Activo, ambiente Develop; total 617). Los títulos se reconstruyeron con la regla de recorte ("ACC_APP_010 - El plan de estudio no pertenece al…", "ACC_APP_011 - No fue posible resolver la facultad…", "ACC_APP_012 - El usuario autenticado no puede…") y la fecha de creación cambió; revisar si importan. Los códigos `MSG_E2E_F303A`, `C` y `D` se crearon y eliminaron.
- Plantilla `FALTA_ASISTENCIA_SESION_ESTUDIANTE`: v1 activa de nuevo; queda la v2 histórica con el sufijo `[E2E-F3-04]` (las versiones no se pueden eliminar desde la UI). No se envió ningún correo.
- Infra: `docker restart ext-seguridad-pdp` aplicado por el orquestador como contención de H-09.

## Casos no ejecutados (N-A)

| Caso | Motivo |
|---|---|
| R-ADM-04, R-ADM-05 | La facultad exige decano titular; crear "sin decano" consumiría a Andrés Ospina (reservado para F-06). Se cubrió en F-06. |
| R-ADM-14, R-ADM-15, R-ADM-16 | Catálogos, Estados y Festivos son solo consulta por decisión de producto (HU153/154 reducidas a consulta); se verificó la ausencia de controles. No se pulsó "Recargar año". |
| R-DOC-06 | HU044 (aforo) ya no la opera el docente (DEC-022 §7); el plan está desactualizado. |
| R-DOC-13, R-DOC-15 | Sin toma abierta en la ventana a las ~22:00; la rama dentro de ventana se cubrió en F-02. |
| R-DEC-16 | Bloqueado por falta de coordinadores en Salud; reasignado a F-06. |
| R-EST-15 | Sin falta con plazo vigente en los datos sembrados para abrir el formulario de reclamo (tipos y tamaños de adjunto se cubrieron parcialmente en F-03). |
| R-EST-14 (parcial) | Vacío y categoría sin elegir no se ejecutaron (sin formulario disponible). |
| F-02 | Red fuera del campus no simulable; tope TOM_004 (4 de 20 tomas); planilla en vivo por estudiante para coordinador/decano (solo hay consolidado por grupo/sesión, sin controles de edición). |
| F-03 | Adjuntos .exe, > 5 MB y 0 bytes no se ejecutaron (el script cayó antes). |
| F-04 | Escalamiento al decano (A-3: la regla vigente es decano solo consulta), nueva alerta real (no se llegó al umbral) y `RCN_006`. |
| F-05 | Rechazo por red fuera del campus (no simulable). |
| F-06 | Activación por enlace de decano/coordinador/docente nuevos (pendiente del orquestador: Fase 3 y activación); asignar `mauricio.quintero`; vincular docente existente. |
| F-07 | Corregir identidad y ver al estudiante admitido en coordinador/decano (no aparece sin grupo, ver H-24); negativos (documento/correo repetido, programa inexistente) por fallo de selección del programa en el script. |
| F-08 | El evento de un grupo ajeno no llega a otro docente (no observable por UI). |
| F-09 | Quitar el receso: el sistema lo impide por regla ("Un día que ya canceló clases no se puede retirar"); el docente no tenía pantalla abierta en esa semana. |
| F-11 | Notificación de baja a estudiante/docente/coordinador: la bitácora la dejaba pendiente de Gmail y no hay resultado registrado. |
| ACT-1d | Intento de login del docente por username: la página no muestra el usuario; se probó una sola variante (ver H-55). |
| F3-06, F3-07 (umbrales), F3-08 | `DIAS_LIMITE_JUSTIFICACION`, `UMBRAL_ALERTA_*` y `MARGEN_RETARDO_MINUTOS` no están en el Catálogo y toda escritura da 409 `PRM_010` (ver H-35); F3-08 además sin sesión en ventana. Se adaptó a `MATRICULA_QR.LIMITE_IP_POR_MINUTO`. |
| F3-04 (envío) | Disparar el correo exige una sesión real con falta; solo se verificó la edición, vista previa y versionado de la plantilla. No se envió correo. |
| F-13 | Efecto del cierre en la vista del estudiante (solo lista 2026-2); cierre de 2026-2 no ejecutado. |


## Mapa de IDs: anterior → nuevo

La numeración se rehízo al integrar activación, infraestructura y Fase 3 para mantener el orden por severidad. IDs de la primera entrega (solo Fases 1-2):

| ID anterior | ID nuevo | Hallazgo |
|---|---|---|
| H-01 | H-01 | Las revisiones de cancelación no se actualizan en tiempo real |
| H-02 | H-02 | Se aceptan, aprueban y notifican solicitudes de sesión extraordinaria con fecha pasada |
| H-03 | H-05 | El coordinador de un programa puede crear grupos de una asignatura compartida que gestiona otro programa |
| H-04 | H-07 | La pantalla de Cierre masivo no muestra el mensaje de error del backend |
| H-05 | H-08 | Acta del cierre masivo incoherente: 0 materias consolidadas y 0 reprobados |
| H-06 | H-10 | El PIN de asistencia rotado sigue vigente más de 60 s |
| H-07 | H-11 | "Proyectar QR" cierra y abre tomas sin confirmación |
| H-08 | H-12 | El formulario QR/PIN no muestra el mensaje del backend ante token o PIN inválido |
| H-09 | H-13 | El folio del reclamo no es visible para el estudiante |
| H-10 | H-14 | Reclamo rechazado sin aviso de decisión definitiva ni de apelación externa |
| H-11 | H-15 | Un adjunto rechazado se descarta en silencio y el reclamo se radica sin soporte |
| H-12 | H-16 | Etiqueta de horas y porcentaje de inasistencia inconsistentes entre pantallas |
| H-13 | H-17 | El alumno con cancelación aprobada no figura como "En pérdida" en el decano |
| H-14 | H-18 | Materias en CI o retiradas no aparecen en Mis Materias del estudiante |
| H-15 | H-19 | Tras el rechazo del coordinador el docente no puede volver a proponer la cancelación |
| H-16 | H-20 | La decisión de inasistencia abre con "Mantener matrícula activa" preseleccionada |
| H-17 | H-21 | Una sesión extraordinaria de 17 horas se acepta |
| H-18 | H-22 | Los contadores del hub y la planilla incluyen solicitudes no aprobadas |
| H-19 | H-23 | Reprogramar una sesión no envía correo a los estudiantes (cancelar sí) |
| H-20 | H-24 | Un estudiante sin grupos no aparece en los listados y los conteos no coinciden (Miguel Rojas) |
| H-21 | H-25 | El padrón sigue contando al retirado en los cupos |
| H-22 | H-26 | Un documento numérico mayor a 2.147.483.647 devuelve error genérico en la matrícula manual |
| H-23 | H-28 | Las búsquedas distinguen tildes |
| H-24 | H-29 | Mensaje genérico y sin tilde en los conflictos 409 |
| H-25 | H-30 | No se distingue "correo sin verificar" y la búsqueda no cubre el correo |
| H-26 | H-31 | El plan de estudio acepta años sin rango razonable (1800, 20271) |
| H-27 | H-32 | La pestaña Grupos del coordinador no tiene búsqueda ni selector de período y mezcla períodos |
| H-28 | H-33 | El filtro "Carácter" no se aplica a "Grupos del período" |
| H-29 | H-34 | Un grupo nuevo parece generar sesiones del día ya transcurridas y baja el cumplimiento |
| H-30 | H-39 | Listas y estados que no reaccionan a los eventos SSE |
| H-31 | H-40 | El registro público revela si un documento o correo ya existe |
| H-32 | H-41 | No hay límite de intentos de PIN de matrícula |
| H-33 | H-42 | EICAR incrustado en un PDF se acepta como "analizado correctamente" (no concluyente) |
| H-34 | H-43 | Seguimiento > Indicadores del decano no tiene estado de error, reintento ni indicador de carga |
| H-35 | H-44 | Etiquetas inconsistentes en la toma de asistencia |
| H-36 | H-45 | El campo PIN acepta letras |
| H-37 | H-46 | El menú de una sesión ofrece acciones que no aplican |
| H-38 | H-47 | El plazo de reclamo mostrado es de 6 días y el plan dice 5 |
| H-39 | H-48 | Al rechazar la propuesta de cancelación solo se notifica al docente |
| H-40 | H-49 | El texto de confirmación de la propuesta menciona al decano como decisor |
| H-41 | H-50 | Aviso "grupo no habilitado para matrícula" al abrir decisiones de un grupo cerrado |
| H-42 | H-51 | Reprogramar el horario de una sesión no muestra confirmación |
| H-43 | H-52 | Las matrículas por PIN no generan correo |
| H-44 | H-53 | Códigos crudos en avisos y nombre en mayúsculas |
| H-45 | H-54 | Mensaje técnico y doble punto ante token inválido de matrícula QR |
| H-46 | H-56 | "Docente titular" vacío en Info y alumnos |
| H-47 | H-57 | Inactivar un plan de estudio no pide confirmación |
| H-48 | H-58 | Un plan de otro programa queda en "Cargando…" en vez de acceso denegado |
| H-49 | H-59 | Cifras de universo inconsistentes en las tarjetas del administrador |
| H-50 | H-60 | La facultad exige decano y el nombre se corta en 50 caracteres sin aviso |
| H-51 | H-61 | El menú del coordinador sin programa muestra todos los ítems aunque redirigen |
| H-52 | H-62 | Auditoría: filtro de acción exacto, sin filtro por usuario y sin algunas entradas |
| H-53 | H-63 | Alta de programa del decano bloqueada si la facultad no tiene coordinadores disponibles |
| H-54 | H-70 | El Cierre masivo abre con el período 2026-1 preseleccionado |
| H-55 | H-71 | El stream SSE se solicita dos veces al cargar una pantalla |
| H-56 | H-72 | Dos 401 en consola tras ~13 minutos de sesión abierta |
| H-57 | H-73 | La CSP bloquea Google Fonts en el widget de Mensajes |
| H-58 | H-74 | Mensajes de Keycloak en inglés |
| H-59 | H-75 | Textos sin pulir en formularios y tablas del coordinador |
| H-60 | H-76 | Cifras en cero o datos provisionales durante la carga |
| H-61 | H-77 | Fila "Sin Programa Asignado" en la tabla de programas del decano |
| H-62 | H-78 | Etiqueta ambigua del cupo en el detalle del grupo |
## Verificación de hallazgos de prioridad media (2026-12-02)

Laboratorio con develop (BD 5f8f945, Backend ea98c218, Frontend ac67375). Migraciones 87 y 88 aplicadas a mano en `gestionasistenciadb` (la 85 y la 86 ya estaban; `MigracionAplicada` sigue vacía). Evidencia en `evidencia/medias-2026-12-02/`.

Datos de la verificación:
- Plan de estudio INP 20271 creado para el programa de `uco-coordinador` (Ingeniería de Sistemas) al probar H-31 (el INP no admite el prefijo `e2e.med`).
- No se crearon reclamos, tomas ni sesiones; el adjunto de H-15 se rechazó sin radicar y la decisión de H-20 se simuló en el navegador.
