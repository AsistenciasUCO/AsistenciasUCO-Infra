# Fase 3 - Parametros (Catalogo de Parametros 0.1.17 + microfrontend 0.1.16) - resultado

Fecha: 2026-12-01. Escenario `parametros`. Usuarios: `uco-administrador`, `uco-docente`, `uco-estudiante`. Scripts: `harness/fase3-parametros/` (l, sondeo, f11, f07b, f678/f678b, f06ui/f06ui2, f09, f10, f12, fin).
Nota previa: el primer intento quedo BLOQUEADO por el PDP de Seguridad (alias `redis` duplicado en asis-red); el orquestador reinicio `ext-seguridad-pdp` y lo registra como hallazgo de infraestructura (resuelto por el orquestador, ver hallazgo de infra). Tras eso el login funciona.

Contexto descubierto: la pantalla `/app/admin/configuracion/parametros` embebe el microfrontend del Catalogo (pestanas Modulos, Funcionalidades, Parametros, Metadatos, Metadatos por ambiente; 1 modulo, 1 funcionalidad, 21 parametros, 20 metadatos en ambiente Desarrollo). El Catalogo contiene solo los parametros que el backend lee del catalogo externo (ASISTENCIA_QR.*, MATRICULA_QR.*, RED.*, ARCHIVOS.*, RECLAMO.*, MATRICULA.*, IDENTIDAD.*, REGISTRO.*). Los parametros ASISTENCIA/DIAS_LIMITE_JUSTIFICACION, UMBRAL_ALERTA_*, MARGEN_RETARDO_MINUTOS y TOLERANCIA_MINUTOS viven en SQL y NO estan en el Catalogo.

| Caso | Resultado | Observacion | Captura |
| :--- | :--- | :--- | :--- |
| F3-05 | OK (con observaciones H3P-03, H3P-06) | Carga embebida con la sesion del administrador; lista 21 parametros y 20 metadatos con valor; edicion/eliminacion disponibles. Banner transitorio "Reconectando eventos" y luego "Cambios en tiempo real conectados". Los nombres son `GRUPO.CLAVE` y no `asistencias:<modulo>:<parametro>`; no hay marca editable/no editable | evidencia/fase3-parametros/2395087-tab-Metadatos.png (y tab-Parmetros) |
| F3-06 | N-A en el Catalogo / FALLA(H3P-02) en la vista de respaldo | DIAS_LIMITE_JUSTIFICACION no esta en el Catalogo. Con el Catalogo caido la UI muestra "vista de respaldo" con Editar; el boton Guardar se habilita (valor 0 y 7) pero el backend responde 409 PRM_010 "La edicion de parametros no esta disponible con el catalogo de configuracion activo". Mismo 409 por API con el Catalogo arriba. El valor y la fecha limite SQL no cambian (5 dias -> 2026-12-07T05:00Z para fin 2026-12-01T10:00Z) | evidencia/fase3-parametros/3626091-f06-guardar-7.png |
| F3-07 | N-A (umbrales) + OK parcial (valor invalido en el Catalogo: FALLA H3P-04) | UMBRAL_ALERTA_* igual que F3-06: toda escritura -> 409 PRM_010 (incluye adv=25, 20, -1, "xx", perdida=10). Adaptado al Catalogo: MATRICULA_QR.LIMITE_IP_POR_MINUTO acepto "abc", "-5", "0" sin validar; el backend no devolvio 500 (sonda sigue 404 MQR_001). Con limite 2 y 4 sondas no hubo 429 (efecto no verificable). Restaurado a 20 | evidencia/fase3-parametros/ (f07b-abc, f07b-m5, f07b-0) |
| F3-08 | N-A | MARGEN_RETARDO_MINUTOS no esta en el Catalogo; PUT -> 409 PRM_010 (-1, 121, 10, 0). Ademas no hay sesion en ventana para observar el cierre | n/d |
| F3-09 | OK (con H3P-05) | Con `ext-parametros-app` detenido: la pantalla muestra aviso "No se pudo cargar la administracion de parametros. El Catalogo de Parametros no esta disponible por ahora; avisa al administrador tecnico." con boton Reintentar y vista de respaldo; el menu Configuracion se mantiene; solo el proxy responde 502 (sin 500 de la app). Docente: dashboard, Mis Grupos y Tomar Asistencia cargan sin errores; la sonda publica de matricula QR sigue respondiendo con el valor vigente. Tras `docker start` health UP en ~31 s; al recargar la pantalla muestra de nuevo las pestanas del Catalogo | evidencia/fase3-parametros/3280832-f09-caido-admin.png, 3291712-f09-caido-docente.png, 3317616-f09-recuperado.png |
| F3-10 | OK | `uco-docente` y `uco-estudiante`: ambas rutas -> /app/acceso-denegado ("No tienes acceso a esta seccion"); API del Catalogo (GET y PUT) 403 ACCESS_DENIED; backend GET/PUT /admin/parametros 403 FORBIDDEN; sin datos | evidencia/fase3-parametros/ (f10-*) |
| F3-11 | OK (parametro); mensajes N-A | MATRICULA_QR.HABILITADA true->false editado por UI: en la primera sonda (~6 s, incluye guardado) /public/matricula-qr/validar pasa de 404 MQR_001 a 404 RESOURCE_NOT_FOUND "La matricula por codigo no esta disponible en este momento." sin reiniciar el backend; al restaurar vuelve a MQR_001 de inmediato. Mensajes: MessageUcoLab no esta levantado en este escenario | evidencia/fase3-parametros/ (f11-editado, f11-restaurado) |
| F3-12 | FALLA (H3P-07) | La auditoria de la app (`/admin/auditoria`, 22 eventos en 3 h) no contiene ninguna entrada de los 5+ cambios hechos en el Catalogo ni de los PUT /admin/parametros rechazados. El historial de cambios del backend (/{id}/cambios) esta vacio. No hay constancia de usuario, valor anterior ni nuevo dentro de la plataforma | n/d |

## Hallazgos

- **H3P-01 (Bloqueante, infra) - resuelto por el orquestador, ver hallazgo de infra**: PDP sin Redis por alias `redis` duplicado; el login devolvia 503.
- **H3P-02 (Media, front/back)**: con el Catalogo caido, la "vista de respaldo" invita a editar ("Consulta y edicion directa de los parametros") pero el backend rechaza toda escritura con PRM_010. Boton Guardar habilitado con valor fuera de rango (0 para minimo 1) y el rechazo llega como 409 generico, no como validacion. Ademas los parametros de negocio de asistencia (plazo de reclamo, umbrales 15/20 %, margen de retardo) no se pueden cambiar en el escenario `parametros` por ninguna via: el requisito HU168 / F3-06..08 no es ejecutable. (Capa: backend ParametroEdicionCapacidad + decision de producto; deberian migrarse al Catalogo o permitir la edicion SQL.)
- **H3P-03 (Baja, front/catalogo)**: la cabecera dice "Ambiente autorizado: Produccion" mientras los valores que lee el backend y que se editan estan en el ambiente Desarrollo; confunde sobre que ambiente se esta cambiando. Parametro RED.PROXIES_CONFIABLES sin metadato (21 parametros, 20 valores).
- **H3P-04 (Media, catalogo/backend)**: el Catalogo guarda cualquier texto para parametros numericos (abc, -5, 0 en LIMITE_IP_POR_MINUTO) sin validar tipo ni rango; el backend no reporta error y el efecto no es observable. Riesgo de configuracion inutil sin aviso.
- **H3P-05 (Baja, backend)**: parametro deshabilitado se informa como 404 RESOURCE_NOT_FOUND (matricula por codigo "no esta disponible"); semanticamente deberia ser 403/503. Con el componente caido la consola del navegador registra 502 del proxy (esperado).
- **H3P-06 (Baja, doc)**: el plan describe nombres `asistencias:<modulo>:<parametro>` y editable/no editable; el Catalogo real usa `GRUPO.CLAVE` y no muestra editabilidad.
- **H3P-07 (Alta, trazabilidad)**: los cambios de parametros hechos en el Catalogo no quedan auditados en la plataforma (HU172) ni hay historial de cambios; la auditoria solo tendria constancia si el Catalogo la mantiene internamente (no visible desde la app).

## Valores restaurados

| Parametro | Original | Final |
| :--- | :--- | :--- |
| MATRICULA_QR.HABILITADA (Catalogo, Desarrollo) | true | true |
| MATRICULA_QR.LIMITE_IP_POR_MINUTO (Catalogo, Desarrollo) | 20 | 20 |
| Los otros 18 metadatos del Catalogo | sin tocar | comparados con la lectura inicial: 0 diferencias |
| ASISTENCIA/DIAS_LIMITE_JUSTIFICACION, UMBRAL_ALERTA_ADVERTENCIA, UMBRAL_ALERTA_PERDIDA, MARGEN_RETARDO_MINUTOS (SQL) | 5, 15, 20, 0 | 5, 15, 20, 0 (todos los PUT fueron rechazados) |

`ext-parametros-app` quedo arriba (health UP). Nada sin restaurar.
