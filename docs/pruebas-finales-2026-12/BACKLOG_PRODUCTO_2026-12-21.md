# Backlog del producto Asistencias UCO (al 2026-12-21)

Este documento reemplaza como backlog a [BACKLOG_ESTADO_PROYECTO_2026-12-15.md](BACKLOG_ESTADO_PROYECTO_2026-12-15.md),
que queda como registro de las pruebas finales. Solo lista trabajo sobre el producto. Lo operativo (mezclas, ramas,
tokens, fechas) está aparte, en la sección 5.

## 1. Criterio: qué va y qué no va en un backlog

**Va:**

- Lo que hace falta para mejorar el producto, en una sola lista ordenada. La Guía de Scrum lo define como «an emergent,
  ordered list of what is needed to improve the product» y como la única fuente del trabajo del equipo
  ([Scrum Guide 2020](https://scrumguides.org/scrum-guide.html)).
- El objetivo del producto (Product Goal). Los demás ítems dicen qué falta para cumplirlo (misma fuente).
- Funcionalidades, defectos, tareas técnicas, investigación y deuda técnica. Atlassian los nombra de forma explícita y
  recomienda llevar la deuda en el mismo backlog que lo nuevo, para ordenar todo con un solo criterio
  ([Atlassian, product backlog](https://www.atlassian.com/agile/scrum/backlogs);
  [Atlassian, deuda técnica](https://www.atlassian.com/blog/jira/3-steps-taming-technical-debt)).
- Cada ítem con descripción, orden y tamaño. Lo ordena el Product Owner y lo dimensionan quienes lo hacen (Scrum Guide).

**No va:**

- El plan del día a día. Las tareas para terminar un ítem van en el Sprint Backlog, que es «a plan by and for the
  Developers» (Scrum Guide; [Atlassian, product vs. sprint backlog](https://www.atlassian.com/agile/project-management/sprint-backlog-product-backlog)).
- Lo ya terminado: si cumple la definición de hecho, pasa a ser parte del incremento y sale del backlog (Scrum Guide).
- Recordatorios operativos: mezclar un PR, borrar ramas, renovar un token, fechas de eventos. No mejoran el producto. La
  Guía de Scrum no los trata como ítems de backlog (esta conclusión es nuestra, no una cita).
- Lo que le corresponde a otro equipo: se registra como dependencia, no como trabajo nuestro.

## 2. Objetivo del producto y estado general

**Objetivo del producto:** que la universidad pueda usar Asistencias UCO en un semestre real. Hoy funciona en el
laboratorio con Docker; falta el ambiente de producción.

| Tema | Estado al 2026-12-21 | Fuente |
| --- | --- | --- |
| Historias de usuario | 175 en el catálogo: 145 certificadas de punta a punta, 29 descartadas por decisión y 1 pendiente (HU177, recuperar contraseña, que presta el componente de Seguridad). Ninguna propia por construir. | `docs/user-stories/HU-CATALOG.md` |
| Pruebas | Suite E2E de HU: 91 PASS, 0 FAIL y 1 SKIP el 19-dic (el SKIP es el cierre masivo, omitido a propósito). Pruebas finales de los cinco roles sin errores críticos abiertos. | Registro de pruebas finales |
| CI de `develop` | En verde en los cuatro repositorios. | GitHub |
| Deuda técnica propia | Cerrada en código. Quedan TD-003, TD-027 y TD-063 como tareas del despliegue real y TD-023 como configuración de los repositorios. | `docs/baseline/TECHNICAL_DEBT.md` |
| Producción | No desplegado. La lista de requisitos y el procedimiento están en borrador; el ambiente lo pone la universidad. | `docs/runbooks/REQUISITOS_PRODUCCION.md`, `PRODUCCION_BORRADOR.md` |
| Otros equipos | Seguridad, Catálogo de Parámetros y MessageUcoLab tienen pendientes propios (sección 4). | `docs/baseline/TECHNICAL_DEBT.md` |

## 3. Backlog ordenado

Orden: primero lo que el usuario ve y lo que no depende de nadie más; después lo que prepara producción; al final la
limpieza. Tamaño: S (horas), M (un día), L (varios días). «Nuestro» quiere decir que lo puede hacer el equipo de
Asistencias sin otro equipo.

| # | Ítem | Tipo | Por qué | Tamaño | Dueño |
| --- | --- | --- | --- | --- | --- |
| B-01 | **La activación de cuenta muestra el código `VCE_006` en vez de su texto** («Su correo fue verificado. Ya puede iniciar sesión.»). Confirmar si pasa solo con el catálogo de mensajes apagado y, si es así, que la pantalla use el texto propio que trae la respuesta. | Defecto | Todo usuario nuevo pasa por esa pantalla. El texto está en nuestra semilla (`27_mensajes_ident001.sql`). | S–M | Nuestro |
| B-02 | **Comprobar en un flujo real los avisos que solo están probados en código:** `ALERTA_RIESGO_INASISTENCIA` (estudiante entre el umbral de advertencia y el 20 %) y la llegada al buzón de los correos de festivo. | Verificación | Hoy se sabe que el código los envía; falta verlos llegar en el laboratorio. | M | Nuestro |
| B-03 | **Renovar la sesión sin recargar la página.** Hoy la SPA recarga cada ~5 min y se pierden filtros y pestañas (F-03/H-72). Primero una investigación corta: qué se puede hacer del lado del frontend y qué requiere alargar el token en Seguridad. | Mejora (investigación primero) | Afecta a quien use la aplicación más de unos minutos seguidos. | S (investigación) + M | Compartido con Seguridad |
| B-04 | **Versionar las entregas:** etiqueta de versión común en los cuatro repositorios y publicación de las imágenes del backend y el frontend en un registro (DESP-07). | Técnico | Hoy las imágenes se construyen en local y no hay versiones; producción necesita saber qué despliega y a qué volver. | M | Nuestro (falta elegir el registro) |
| B-05 | **Respaldo y restauración de la BD de producción:** script y ensayo en el laboratorio de los dos caminos de vuelta atrás (DESP-06). | Técnico | No hay script de respaldo de producción; solo el del laboratorio. | M | Nuestro |
| B-06 | **Prueba automática del cierre masivo del semestre (HU174)** en un ambiente desechable. | Calidad | Es la única HU que la suite E2E omite, porque cierra el período de verdad. | M | Nuestro |
| B-07 | **Exigir los checks de CI en las ramas protegidas** (TD-023): `Backend Integration Gate` y rama al día en el backend; confirmar PR y rama al día en BD. | Técnico | Sin la regla, un PR se puede mezclar con la CI en rojo. | S | Administradores de cada repositorio |
| B-08 | **Salida a producción** (épica): proxy TLS y dominios (DESP-03), Keycloak en modo `start` (DESP-04), Key Vault y App Configuration reales (DESP-02, TD-027), varias réplicas con `redis-sse` (DESP-01, TD-003, TD-063), monitoreo del tiempo real (DESP-09), zona horaria (DESP-05). | Épica | Es lo que falta para cumplir el objetivo. Va después de B-04 y B-05 porque las necesita, y está bloqueada hasta que exista el ambiente. | L | Universidad y Seguridad, con nosotros |
| B-09 | **Poner al día la documentación que quedó atrás del código:** `REQUISITOS_PRODUCCION.md` marca como pendientes `USE_MOCKS` y la caché de nginx, que ya están resueltos; el guion CIE-ADM-01 debe decir que el indicador de decanos incluye a los que no tienen facultad (H-59). | Documentación | Quien prepare producción o repita las pruebas se guía por esos textos. | S | Nuestro |
| B-10 | **Retirar la plantilla `SESION_MANUAL_CREADA_COORDINADOR`** y su código en el backend y el servicio de Notificaciones. Ya no tiene flujo desde DEC-065. | Deuda | Código y plantilla sin uso. | S–M | Nuestro |
| B-11 | **Quitar de la semilla 63 el mensaje `ERR_DESCRIPCION_SESION_LONGITUD_INVALIDA`**, que el backend retiró en TD-034. | Deuda | Dato sin uso. | S | Nuestro |
| B-12 | **Sesión por cookie `HttpOnly` (BFF)**, solo si la universidad lo exige (TD-110, cerrada por decisión). | Condicional | Cambia tres contratos congelados; no se hace sin ese requisito. | L | Nuestro, con Seguridad |

Las evoluciones de [LINEA_BASE](../baseline/LINEA_BASE.md) (Redis, RabbitMQ, CQRS y otras) son ideas sin comprometer:
entran a este backlog solo si el Product Owner las ordena.

## 4. Lo que no es nuestro o ya se decidió

| Tema | Situación |
| --- | --- |
| HU177, recuperar contraseña | La presta el componente de Seguridad (decisión de John, 2026-11-11). |
| H-03: cuentas nuevas sin rol en el PDP (403) | Lo corrige Seguridad; mientras tanto el rol se asigna a mano. |
| Código de verificación por correo al iniciar sesión | Apagado en el laboratorio; lo habilita y prueba Seguridad. |
| Deuda de otros equipos | Seguridad: TD-086, TD-124, TD-129. Catálogo de Parámetros: TD-088, TD-091, TD-127, TD-128. MessageUcoLab: TD-056, TD-089, TD-092. |
| N-08: nombres en MAYÚSCULAS al registrar decanos y coordinadores | Decisión de Sergio (17-dic): se deja como está. |

## 5. Fuera del backlog: trabajo operativo

No mejora el producto, pero hay que hacerlo. Lo tomamos cuando toque, sin ordenarlo en el backlog.

| Tarea | Detalle |
| --- | --- |
| Mezclar el PR #109 de Infra | Este documento. CI en verde y sin conflictos al 21-dic. |
| PR de Dependabot del frontend | #219 (acciones de GitHub) con la CI en verde; #222 (17 dependencias npm) con `build-test-verify` en rojo, falta ver por qué. |
| Período de prueba 2026-2 | Termina el 30-dic. Si la presentación es después, extenderlo con el mismo arreglo de N-01. |
| Prueba de humo antes de presentar | Repetir `test_all_hus.ps1` sobre el laboratorio y guardar el registro. |
| Ramas remotas ya mezcladas | BD `fix/cosmeticos-institucion-con-tilde` y Frontend `fix/cosmeticos-estudiante-reclamos-a11y`. |
| Token de SonarCloud del frontend | Vence alrededor del 2027-03-18. |
| Tres textos viejos en la BD del laboratorio | `ARC_003`, `ERR_CORRELACION_REQUERIDA` y `MQR_008` (migraciones 62 y 70). Una BD nueva los trae bien. |

## 6. Lo que nos toca y podemos dejar listo ya

Todo esto es del equipo de Asistencias y no toca Seguridad, el Catálogo de Parámetros ni MessageUcoLab. Nada se empieza
hasta que Sergio elija.

| Opción | Qué implica | Tamaño |
| --- | --- | --- |
| Mezclar el PR #109 de Infra (sección 5) | Publicar el commit de este backlog en la rama del PR, esperar la CI y mezclar. Solo documentos. | S |
| Simular un festivo para ver los correos (B-02) | Laboratorio arriba en el escenario `soportes`. Mover una clase futura a una fecha festiva (como el 19-dic, con el 25-dic), volver a cargar los festivos y revisar el buzón de pruebas. Toca datos del laboratorio, no código. Hace falta acceso al buzón y que el período siga vigente (hasta el 30-dic). | S |
| Provocar la alerta de riesgo (B-02) | Un estudiante con faltas entre el umbral de advertencia y el 20 %, registradas por el docente desde la aplicación, no por SQL. Puede exigir abrir sesiones con la ventana de toma abierta; si no se puede con los datos actuales, se ajusta el dato de prueba. | M |
| Pantalla de activación con `VCE_006` (B-01) | Reproducir con el catálogo de mensajes apagado y encendido; si el fallo es nuestro, corregir frontend o backend con su prueba, PR y CI. | S–M |
| Deuda y limpieza (B-10, B-11) | B-11: un cambio en la semilla 63 y su prueba en la BD. B-10: retirar la plantilla y el tipo de aviso en el backend y en Notificaciones, con migración de la plantilla. Un PR por capa. | S + S–M |
| Documentación atrasada (B-09) | Corregir `REQUISITOS_PRODUCCION.md` y el guion CIE-ADM-01. Debe pasar `infra.ps1 verify`. | S |
| Prueba del cierre masivo (B-06) | Script que levanta un contenedor desechable, ejecuta el cierre y comprueba actas y estados. No toca el laboratorio. | M |
| Respaldo de la BD (B-05) | Script de respaldo y restauración, más el ensayo de vuelta atrás en el laboratorio con respaldo previo. | M |
| Versionado de entregas (B-04) | Elegir el registro de imágenes (por ejemplo GitHub Container Registry), un flujo de publicación por etiqueta y la etiqueta `v1.0.0` en los cuatro repositorios. | M |
| PR de Dependabot #219 y #222 (sección 5) | #219 está en verde. #222 requiere ver qué dependencia rompe `build-test-verify` antes de mezclar. | S |
