# Revalidacion de hallazgos corregidos (2026-12-01, laboratorio local, version integrada)

Metodo: sesiones reales por la SPA (arnes Playwright) y llamadas a la API con el token de cada rol; scripts en `harness/revalidacion/`; evidencia en `evidencia/revalidacion/` (capturas y `redis-monitor-asis.txt` / `redis-monitor-seg.txt`). Correos comprobados en `notificacionesdb.Notificacion` y en la outbox `gestionasistenciadb.NotificacionSaliente`.

| ID | Esperado | Observado | Veredicto | Evidencia |
|---|---|---|---|---|
| H-09 | Eventos SSE por el Redis propio; el de Seguridad sin el canal | `PUBLISH asistencias-uco:realtime:v1` en `asis-cache-redis` (TOMA_ABIERTA, ASISTENCIA_QR_ROTADO, ASISTENCIA_QR_REGISTRADA, MATRICULA_QR_ROTADO); `ext-seguridad-redis` sin el canal. La sesion del docente recibio por `/realtime/stream?grupoId=` ASISTENCIA_QR_ROTADO y TOMA_CERRADA en ~130 ms. Las dos sesiones de estudiante conectadas (stream/usuario y stream?grupoId) no recibieron esos tipos (parecen de ambito docente); no se probo un evento dirigido a estudiante | Corregido (la parte "estudiante ve el cambio" no demostrada) | redis-monitor-asis.txt, redis-monitor-seg.txt |
| H-02 | Inicio pasado rechazado; aprobar vencida rechazado sin avisos | Crear con inicio 2026-11-20 y 2026-01-10: 400 SES_029 "debe empezar en una fecha y hora futuras". Pendientes vencidas SES-41/SES-42 (Industrial): aprobar como `carlos.jaramillo` = 409 SES_031 "La solicitud venció...". Sin filas nuevas en la outbox | Corregido | harness/revalidacion/p2.mjs, p4.mjs |
| H-21 | Duracion > 6 h rechazada | 17 h: 400 SES_030 "no puede durar mas de 6 horas" | Corregido | p2.mjs |
| H-22 | Contadores sin pendientes | `resumen-sesiones` Estadistica G1 = 39 programadas / 31 ejecutadas / 4 canceladas con 3 solicitudes pendientes existentes (valores previos a la prueba). La planilla sigue listando las pendientes, marcadas `pendienteAprobacion` | Corregido (contadores) | p5.mjs |
| H-23 | SESION_REPROGRAMADA al cambiar fecha/hora; solo nombre no avisa | Renombrar: 0 avisos. Mover +30 min: 1 SESION_REPROGRAMADA en outbox y en notificacionesdb (mateo.giraldo, unico estudiante activo del grupo, ENTREGADA). Restaurar la hora genero un 2.o aviso | Corregido | p6.mjs, p7.mjs |
| H-08 | Acta del cierre de 2026-1 con reprobados coherentes | Historial: procesados 18, aprobados 17, reprobados 1, COMPLETADO. Materias afectadas sigue en 0 (acta vieja) | Corregido (materias afectadas = 0 en el acta vieja) | p26.mjs |
| H-29 | Mensaje especifico y con tildes en conflictos 409 | Codigo de grupo repetido (UI de `lina.agudelo`): "Ya existe un grupo con ese codigo para la asignatura en el periodo academico." (con tildes). Los otros 4 casos NO se probaron: borrar el periodo 2026-2 fue bloqueado por el clasificador de permisos (destructivo si el defecto persistiera); plan/asignatura duplicados creaban datos si fallaban | Parcial (1 de 5) | evidencia/revalidacion/*h29* |
| H-26 | Documento de 11+ digitos = "no existe" | 2147483648, 9999999999, 12345678901: 200 con `datos:null`. 20 digitos aun da 400 INVALID_REQUEST generico | Corregido (borde de 20 digitos sigue generico) | p9.mjs |
| H-54 | Token QR invalido sin "Campo 'token'" | `/matricula/qr?t=zzz`: "El codigo de matricula no es valido o ya no esta disponible. Solicitale al docente uno nuevo." (MQR_001), sin prefijo tecnico ni doble punto | Corregido | evidencia/revalidacion/*h54* |
| H-65 | MATRICULA_QR.HABILITADA=false = 403 con mensaje propio | Con PIN valido: 403 MQR_009 "La matricula por codigo esta deshabilitada por la institucion." Parametro restaurado a true | Corregido | p15.mjs |
| H-40 | Alta publica con documento/correo existente = respuesta identica a un alta nueva + aviso REGISTRO_CUENTA_EXISTENTE | Alta nueva 201. Documento existente y correo existente: 409 MQR_005 "Ya tienes una cuenta registrada. Inicia sesion..." y ningun aviso REGISTRO_CUENTA_EXISTENTE en outbox ni notificacionesdb | Sigue | p15.mjs |
| H-41 | 429 al 6.o PIN invalido | Intentos 1-5: 404 MQR_001; 6.o y 7.o: 429 MQR_010 "Superaste el numero de intentos... Intentalo de nuevo en 15 minutos." | Corregido | p17.mjs |
| H-10 | PIN rotado aceptado dentro de la tolerancia y rechazado despues | Rotacion y PIN viejo a +3,3 s: 201 aceptado; PIN viejo a +15,1 s: 404 AQR_001; PIN nuevo: 201. TOLERANCIA_SEGUNDOS=10 | Corregido | p18.mjs |
| H-04 | La cuenta de alta por QR no queda con UPDATE_PASSWORD | Alta `reval.qr1@uco.edu.co` (documento 1099000111), enlace tomado de notificacionesdb, verificacion 200. Keycloak: enabled, emailVerified, requiredActions [], credencial `password` no temporal. No se probo el login (403 posterior = H-03, Seguridad) | Corregido | p16.mjs, kc.py |
| H-24 | miguel.rojas listado; cifras = listados | Admin: 46 listados = 46 "estudiantesRegistrados"; miguel.rojas y e2e.est.alta (sin grupo) aparecen. Coordinador Psicologia: dashboard 6 = padron 6 (incluye miguel.rojas) | Corregido | p22.mjs, p24.mjs |
| H-59 | Tarjetas del admin = listados | docentes 16 = 16 registrados; decanos 6 = 6; estudiantes 46 = 46 (totalEstudiantes 44 es "con matricula activa", rotulado aparte) | Corregido | p23.mjs |
| H-28 | Busqueda sin tildes | Admin: julian/Julian 1=1, etica/Etica 1=1, calculo/Calculo 1=1, castano/Castano 2=2, velez/Velez 1=1. Coordinador (Psicologia) "castano" = 1. Padron y planilla del docente: no se pudo ubicar el buscador en el hub; no probado | Corregido en admin y coordinador; docente No verificado | p22.mjs, p24.mjs |
| H-30 | Busqueda por correo; marca de correo sin verificar | Buscar `santiago.restrepo@uco.edu.co`: 1 resultado. El DTO del listado no trae campo de verificacion (no se reviso la ficha ni la UI) | Parcial (busqueda corregida; marca no verificada) | p22.mjs |
| H-62 | Filtro parcial/usuario; entradas de reprogramar y PIN | accion=PARAMETRO 52, sesion 27, MATRICULA 29; filtro por `idUsuarioActor` 15. Quedan ACTUALIZAR_SESION (reprogramar), REGISTRAR_ESTUDIANTE_QR_PUBLICO, VALIDAR_MATRICULA_QR_ESTUDIANTE. No se ejecuto la matricula autenticada final por PIN (`matricular-grupo`) | Corregido (matricular-grupo no ejercido) | p25.mjs |
| H-06 | Requiere levantar Parametros/Mensajes | No se levanto | No verificable | - |

## Observaciones nuevas
- `/api/v1/estudiantes/busqueda` (`documento`) sigue tipado como entero en el controlador; con 20 digitos responde el mensaje generico.
- Con 11 digitos el registro publico (`numeroIdentificacion` max 2147483647) tendria que rechazarse con mensaje propio; no se probo.
- La lista de parametros no incluye los de intentos/bloqueo de PIN (H-41): el limite funciona pero no se pudo editar desde el admin.
- Las sesiones de estudiante no recibieron eventos de toma por SSE en esta prueba (ver H-09).

## Datos creados / estado final
- Alta publica `reval.qr1@uco.edu.co` (doc 1099000111) matriculada en Programacion I G2, correo verificado.
- Toma QR de la Sesion 35 de Programacion I G2: asistencia de samuel.ochoa y mariana.echeverri; toma cerrada; ventana de matricula QR del grupo cerrada.
- `mateo.giraldo` bloqueado 15 min para PIN de matricula (H-41).
- Sesion 37 de Programacion I G1 reprogramada y devuelta a su horario y nombre originales (2 avisos SESION_REPROGRAMADA a mateo.giraldo).
- Parametros restaurados: MATRICULA_QR.HABILITADA = true; el resto sin cambios.
