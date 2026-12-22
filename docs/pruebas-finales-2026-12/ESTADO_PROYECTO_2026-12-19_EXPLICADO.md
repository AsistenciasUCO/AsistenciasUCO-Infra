# Asistencias UCO: estado del proyecto al 20 de diciembre de 2026

Versión explicativa del backlog del proyecto, escrita para quien no conoce el proyecto. Cuenta qué está hecho, qué falta y
qué quedó por fuera al 20 de diciembre; las pruebas descritas son las del 15 al 19 de diciembre. Cada código se explica la
primera vez que aparece y se resume en el glosario del final. La fuente técnica es
[BACKLOG_ESTADO_PROYECTO_2026-12-15.md](BACKLOG_ESTADO_PROYECTO_2026-12-15.md), en esta misma carpeta. El backlog
vigente, desde el 21 de diciembre, es [BACKLOG_PRODUCTO_2026-12-21.md](BACKLOG_PRODUCTO_2026-12-21.md).

## 1. En pocas palabras

- **El sistema funciona de punta a punta.** Se probaron los cinco roles (administrador, decano, coordinador, docente y
  estudiante), la toma de asistencia por código QR y por PIN, y los correos que envía el sistema.
- **No hay errores críticos abiertos.** El único que había (los datos de prueba se quedaban sin semestre vigente) se
  corrigió el 18 de diciembre.
- **Todo lo corregido en las pruebas finales ya está integrado** en la versión principal de los cuatro repositorios, y sus
  verificaciones automáticas están en verde. Esto incluye los cuatro detalles de texto y menú aprobados el 20 de diciembre
  (sección 4).
- **El laboratorio corre la versión más reciente** (20 de diciembre): base de datos y pantallas al día.
- **Lo que falta es menor** (pruebas por repetir o confirmar, un texto del guion, mantenimiento; sección 5), y lo que
  **quedó por fuera** está decidido o **depende de otros equipos** (secciones 6 y 7).

## 2. Qué es Asistencias UCO

Asistencias UCO es la aplicación web de control de asistencia de la Universidad Católica de Oriente. El docente abre la toma
de asistencia de su clase y proyecta un código QR o un PIN de seis dígitos; el estudiante lo escanea o lo escribe y queda
registrado. El sistema calcula el porcentaje de inasistencia, avisa por correo cuando alguien se acerca al límite y permite
al estudiante reclamar o justificar una falta con soportes. Coordinadores y decanos ven los indicadores de sus programas y
facultades, y el administrador gestiona personas, facultades y configuración.

El proyecto se divide en cuatro repositorios de código, cada uno con su propia verificación automática:

| Parte | Qué contiene |
| --- | --- |
| Base de datos (BD) | Tablas, procedimientos almacenados y datos de prueba en SQL Server |
| Backend | El servidor (Java y Spring Boot) que aplica las reglas del negocio y expone la API |
| Frontend | La aplicación web (Angular) que usan las personas |
| Infra | Scripts para montar el laboratorio, contratos entre las partes, pruebas de punta a punta y documentación |

Además usa tres componentes que hacen **otros equipos** del curso: **Seguridad** (inicio de sesión y permisos), el
**Catálogo de Parámetros** (valores configurables, como el porcentaje máximo de faltas) y **MessageUcoLab** (catálogo de
los textos y mensajes que muestra la aplicación). Asistencias los usa, pero no los modifica.

## 3. Cómo se comprobó

Todo se probó en el **laboratorio**: una copia completa del sistema que corre en un computador con Docker, con datos de
prueba (personas de todos los roles, varios programas y un semestre en curso). Las comprobaciones fueron cuatro:

| Comprobación | Qué es | Resultado |
| --- | --- | --- |
| Recorrido manual | Entrar con un usuario de cada rol y usar cada pantalla de su menú | Todas las pantallas responden; los defectos que aparecieron ya están corregidos (sección 4) |
| Suite de historias de usuario | Un script (`test_all_hus.ps1`) que recorre por la API cada **historia de usuario** (HU: cada funcionalidad acordada con el cliente, numerada HU001, HU002…) | **91 aprobadas, 0 fallidas y 1 omitida** el 19 de diciembre (19:50 a 19:53, hora de Colombia), con registro en `RESULTADO_TEST_ALL_HUS_2026-12-19.log` (archivo local del laboratorio, no publicado). La omitida es el cierre masivo del semestre (HU174), que se salta a propósito porque cierra el período de verdad y no se puede deshacer |
| Verificación automática (CI) | Cada vez que se integra código, GitHub compila y corre las pruebas de cada repositorio | En verde en los cuatro repositorios |
| Verificación integral | Un comando (`infra.ps1 verify`) que revisa que no haya contraseñas en el código, que los contratos entre las partes no hayan cambiado sin aviso y que la documentación de permisos esté al día | 4 de 4 controles aprobados |

### Correos comprobados el 19 de diciembre

El sistema envía correos automáticos (avisos de faltas, reclamos, activación de cuenta…). En el laboratorio salen en
**modo de pruebas**: todos llegan a un buzón de pruebas y no a las personas reales. El 19 de diciembre se provocaron en un
flujo real los avisos de clases canceladas por festivo: se reabrió una clase de Programación I (grupo 02) del 25 de
diciembre y el administrador recargó los festivos del año, lo que la volvió a cancelar y avisó a su docente y a sus dos
estudiantes. El servicio de correos registró los tres como entregados al buzón de pruebas:

| Correo | Asunto | Hora de envío (Colombia) |
| --- | --- | --- |
| Clases canceladas por festivo, al docente | «Clases canceladas por día festivo» | 19-dic, 19:54:34 |
| Clases canceladas por festivo, a cada estudiante (2 correos) | «Clases canceladas por día festivo» | 19-dic, 19:55:06 |

Falta confirmar su llegada en el buzón de pruebas, que se revisa aparte.

### Sobre los fallos de la verificación automática del 18 de diciembre

Ese día GitHub avisó de varias verificaciones en rojo. Se revisaron una por una y **ninguna era un error del código**:

- **Maven Central saturado.** El repositorio público de librerías de Java respondió «demasiadas solicitudes» (error 429)
  al descargar una librería, y la compilación no pudo empezar.
- **Orden de integración.** Una prueba compara lo que el backend espera de la base de datos con lo que la base de datos
  tiene. Durante unos minutos un cambio estaba integrado en una parte y todavía no en la otra.
- **Credencial vencida.** La clave con la que el frontend se conecta a SonarCloud (el servicio que mide la calidad del
  código) había vencido. Las pruebas de pantalla sí habían pasado.

Al repetirlas, todas salieron en verde.

## 4. Lo que se encontró y corrigió en las pruebas finales

Los hallazgos de esta ronda se numeraron **N-01, N-02…** («N» de *nuevo*, para distinguirlos de rondas anteriores, que
usaban «H-»). Todos están corregidos o decididos:

| Código | Qué pasaba | Por qué importaba | Estado |
| --- | --- | --- | --- |
| N-01 | El semestre 2026-2 de los datos de prueba terminaba el 15 de diciembre | Desde el 16 no había semestre vigente: no se podía tomar asistencia ni hacer la demostración | **Corregido**: el semestre va hasta el 30 de diciembre |
| N-02 | Cuando Gmail rechazaba un correo por un problema del remitente (cuota diaria agotada o autenticación), el sistema lo daba por perdido | El 11 de diciembre 359 avisos se quedaron sin enviar | **Corregido**: esos rechazos se reintentan; solo es definitivo el rechazo de un destinatario que no existe |
| N-03 | Una plantilla de correo cargada a mano tenía las tildes dañadas («registrÃ³») | Los correos de activación de cuenta se veían mal | **Corregido** en el laboratorio (era un dato, no código) |
| N-04 | El panel del docente contaba un grupo de un semestre anterior que nunca se cerró | Los totales del panel no cuadraban | **Corregido**: el panel solo cuenta el semestre vigente |
| N-05 y N-06 | Dos defectos en los scripts de prueba del laboratorio | Daban falsos fallos o podían dejar el laboratorio a medio configurar | **Corregidos** |
| N-07 | La columna «Horario» de los grupos, en la pantalla del decano, salía vacía | El decano no veía cuándo se dictaba cada grupo | **Corregido** |
| N-08 | Los nombres de decanos y coordinadores registrados desde la aplicación quedan en MAYÚSCULAS | Solo estético | **Decidido**: se deja así; queda como observación |
| N-09 a N-12 | Cuatro defectos de pantalla: una fila que perdía datos al desactivar un decano, un formulario que mostraba a la persona elegida antes, avisos de éxito que no aparecían y un porcentaje de faltas que no cuadraba con su texto | Confundían al usuario; en el segundo caso se podía registrar a la persona equivocada | **Corregidos** |
| N-13 | En «Decisiones pendientes» del docente no aparecía el documento del estudiante | El docente no podía identificar con certeza al estudiante | **Corregido** |

También se corrigieron cuatro detalles de usabilidad: desactivar un decano ahora pide confirmación, las tablas caben en
pantallas de 1024 píxeles, la hora de la próxima clase ya no muestra segundos y «Tomar asistencia» abre la sesión con un
solo clic.

### Detalles aprobados y corregidos el 20 de diciembre

- El aviso del docente dice «Tienes 1 reclamo de asistencia pendiente» cuando es uno (antes, «1 reclamos»).
- El nombre de la universidad sale con tilde, «Universidad Católica de Oriente», en los selectores.
- El estudiante tiene en su menú un acceso directo a «Registrar Asistencia».
- El botón «Guardar Facultad» ya era accesible para lectores de pantalla; se dejó una prueba automática que lo vigila.

Se integraron con sus verificaciones automáticas en verde y ya están en el laboratorio: la base de datos recibió el cambio
del nombre (con un respaldo previo) y se desplegó la nueva versión de las pantallas.

## 5. Lo que falta

Ninguno de estos puntos impide la demostración.

1. **Aprobar la publicación del backlog.** Este documento y el backlog técnico se publicaron en el repositorio de Infra
   para revisarlos desde GitHub; falta que el equipo dé el visto bueno para integrarlos.
2. **Fecha de la presentación.** El semestre de prueba termina el **30 de diciembre**. Si la presentación es después, hay
   que extenderlo otra vez, con el mismo arreglo de N-01.
3. **Prueba de humo antes de la presentación.** Repetir la suite de historias de usuario sobre el laboratorio actualizado
   para dejar registro.
4. **Ver la alerta de riesgo en el laboratorio.** El aviso de riesgo por inasistencia (cuando un estudiante se acerca al
   límite de faltas) está conectado y probado en el código, pero en el laboratorio no ha salido: las alertas de prueba se
   cargaron directamente en la base de datos, sin pasar por el servidor que envía el correo, y los estudiantes de prueba
   pasan del 20 % de faltas de una vez, así que reciben el aviso de pérdida. Falta provocarlo con un caso creado desde la
   aplicación.
5. **Confirmar dos cosas en el laboratorio:** que los correos de festivo del 19 de diciembre llegaron al buzón de pruebas,
   y por qué la pantalla de activación de cuenta mostró el código «VCE_006» en lugar de su texto («Su correo fue
   verificado. Ya puede iniciar sesión.»), probablemente porque el catálogo de mensajes no estaba encendido.
6. **Actualizar el guion de pruebas manuales.** El paso CIE-ADM-01 (los códigos CIE-ADM, CIE-DOC, CIE-TRA… son los pasos
   del guion de cierre: ADM de administrador, DOC de docente, TRA de pruebas transversales) debe aclarar que el indicador
   de decanos incluye a los que no tienen facultad asignada.
7. **Limpieza de datos**: la base de datos todavía crea un mensaje de error que el servidor ya no usa (retirado en la deuda
   técnica TD-034). No tiene efecto visible.
8. **Mantenimiento**: borrar las ramas de trabajo de los detalles del 20 de diciembre, ya integradas, y renovar la clave de
   SonarCloud del frontend, que vence alrededor del 18 de marzo de 2027.

## 6. Lo que quedó por fuera

Cosas que se decidió no hacer ahora o que le tocan a otro equipo. Tampoco impiden la demostración.

- **Nombres en MAYÚSCULAS (N-08).** Los decanos y coordinadores registrados desde la aplicación quedan en mayúsculas. Es
  solo estético y se decidió dejarlo así.
- **Aviso al coordinador por una clase creada a mano.** Ya no aplica: desde la decisión DEC-065 la clase extra que pide el
  docente es una solicitud que el coordinador aprueba o rechaza, y esa solicitud tiene su propio aviso. La plantilla vieja
  queda sin uso.
- **Tres textos viejos en el laboratorio.** Tres mensajes de error conservan una redacción anterior en la base de datos del
  laboratorio; no se reescribieron para no tocar una base con datos. Una instalación nueva los trae bien.
- **Cierre masivo del semestre en las pruebas automáticas.** Se omite a propósito porque cierra el período de verdad y no
  se puede deshacer.
- **La página se recarga cada pocos minutos** al renovar la sesión. Es un comportamiento conocido; se menciona en la
  presentación o se ajusta en Seguridad.
- **Cuentas nuevas sin rol (H-03).** Una cuenta recién creada entra a Seguridad pero la aplicación responde «acceso
  denegado» (403) hasta que alguien le asigna un rol. Lo arregla el equipo de Seguridad; mientras tanto el rol se asigna
  a mano, como se hizo el 19 de diciembre con la cuenta de decano de prueba, que ya entra.
- **Lo de otros equipos** (sección 7).

## 7. Lo que depende de otros equipos

Asistencias registra los problemas que encuentra en los componentes de otros equipos como **deuda técnica**, con un
código **TD-xxx** (*technical debt*) en [docs/baseline/TECHNICAL_DEBT.md](../baseline/TECHNICAL_DEBT.md), en este mismo repositorio. La deuda técnica es lo
que funciona, pero conviene mejorar: no impide usar el sistema hoy, pero puede causar problemas más adelante o en
producción. **Ninguna de estas deudas bloquea la demostración.** Asistencias no modifica los componentes de otros equipos:
los rodea en su lado y reporta el problema.

### 7.1 Seguridad (Security Baseline)

Componente del equipo de Seguridad que maneja el inicio de sesión (con Keycloak) y decide qué puede hacer cada usuario
(con un servicio de permisos llamado PDP).

| Código | Qué es | Por qué importa | Quién lo tiene |
| --- | --- | --- | --- |
| TD-086 | La versión 0.1.13 del componente fija un puerto interno de Keycloak. En el laboratorio, Asistencias agregó un contenedor auxiliar que reenvía ese puerto | Funciona, pero cada versión nueva de Seguridad puede romper ese arreglo | Equipo de Seguridad: que el puerto sea configurable |
| TD-124 | El backend y el servicio de correos de Asistencias se identifican entre sí con una clave compartida | Basta para la demostración, pero en producción conviene que cada servicio tenga su propia identidad, se pueda rotar y revocar | Equipo de Seguridad: ofrecer identidades de servicio con el estándar OAuth2. Después, Asistencias adapta su lado |
| TD-129 | Al crear una identidad de servicio, el componente puede responder error por tiempo agotado aunque sí la haya creado a medias | Queda un registro huérfano y el secreto se pierde; hay que limpiarlo a mano | Equipo de Seguridad: que la creación sea idempotente o se deshaga si falla |
| H-03 | Error ya identificado: las cuentas nuevas entran sin rol en el servicio de permisos y reciben «acceso denegado» (error 403) hasta que alguien les asigna uno | En la demostración, a una cuenta recién creada hay que asignarle el rol a mano | Equipo de Seguridad: ya se habló con ellos y quedaron de arreglarlo. Asistencias no lo parcha en su lado |

Además, en el laboratorio el inicio de sesión **no pide el código de verificación por correo**, porque esa opción está
apagada en la configuración de Seguridad. Ese flujo lo habilita y lo prueba el equipo de Seguridad.

### 7.2 Catálogo de Parámetros

Componente que guarda los valores configurables del sistema (por ejemplo, cuántas faltas puede tener un estudiante) para
cambiarlos sin tocar el código.

| Código | Qué es | Por qué importa | Quién lo tiene |
| --- | --- | --- | --- |
| TD-088 | La versión 0.1.7 llegó con la plantilla de recursos vacía, sin los tipos de parámetro de base y sin validar algunas referencias | Asistencias tuvo que registrar a mano lo que faltaba. Su adaptador lo absorbe, así que el impacto es bajo | Equipo de Parámetros |
| TD-091 | La pantalla de administración del Catálogo se refresca sola cada minuto aunque ya recibe avisos de cambios, y su API acepta un solo origen web | Consumo innecesario y, en un despliegue real, dificulta administrar los parámetros desde otra aplicación | Equipo de Parámetros |
| TD-127 | Al actualizar a la versión 0.1.17, los datos creados con la versión anterior quedaron apuntando a identificadores que ya no existen | La configuración parece intacta pero las consultas salen vacías. En el laboratorio se corrigió a mano | Equipo de Parámetros: migración de datos o nota de actualización |
| TD-128 | Al arrancar el Catálogo se levantan también sus herramientas de monitoreo, aunque no se necesiten | Consume memoria del laboratorio. Asistencias lo evita en su configuración | Equipo de Parámetros |

### 7.3 MessageUcoLab (catálogo de mensajes)

Componente que guarda los textos que muestra la aplicación (mensajes de error, confirmaciones, etiquetas) para cambiarlos
sin tocar el código. Asistencias ya tiene preparados sus 781 textos para cargarlos en él.

| Código | Qué es | Por qué importa | Quién lo tiene |
| --- | --- | --- | --- |
| TD-056 | MessageUcoLab limita el código de cada mensaje a 10 caracteres, y varios códigos de Asistencias son más largos | Asistencias usa códigos cortos equivalentes (alias), por ejemplo `ERR067` en lugar de `ERR_NUMERO_IDENTIFICACION_INVALIDO` | Equipo de MessageUcoLab (ampliar el límite) o una decisión conjunta sobre los alias |
| TD-089 | El gateway de MessageUcoLab (la puerta de entrada de sus peticiones) se degrada tras unas cuatro horas y deja de aceptar conexiones | Mensajes y parámetros dejan de responder sin un error claro; reiniciarlo lo resuelve | Equipo de MessageUcoLab: revisar su consumo y agregar un chequeo de salud |
| TD-092 | La pantalla de administración de mensajes y el backend pueden quedar apuntando a dos aplicaciones distintas dentro de MessageUcoLab | El administrador podría editar textos que la aplicación no lee | Compartido: una sola aplicación «Asistencias UCO» por ambiente y que la pantalla use los mismos identificadores que el backend |

## 8. Glosario

| Término | Significado |
| --- | --- |
| HU (HU001…HU180) | Historia de usuario: una funcionalidad acordada con el cliente, escrita desde el punto de vista de quien la usa |
| N-xx | Hallazgo de las pruebas finales de diciembre (N-01 a N-13) |
| H-xx | Hallazgo de rondas de prueba anteriores (por ejemplo H-03) |
| TD-xxx | Deuda técnica: algo que funciona pero conviene mejorar. Tiene responsable, impacto y estado |
| CIE-ADM, CIE-DOC, CIE-TRA… | Pasos del guion de pruebas manuales de cierre, por rol (administrador, docente…) o transversales |
| Laboratorio | Copia completa del sistema en un computador con Docker, con datos de prueba |
| CI | Integración continua: las verificaciones que GitHub corre solo cada vez que se integra código |
| PR | Solicitud de cambio (*pull request*): la propuesta de integrar un cambio, que otra persona revisa y aprueba |
| `develop` | La versión principal e integrada de cada repositorio |
| Dependabot | Robot de GitHub que propone actualizar las librerías del proyecto |
| Período / semestre vigente | El semestre académico en curso según las fechas de los datos; sin uno vigente no se puede tomar asistencia |
| Keycloak / PDP | Piezas del componente de Seguridad: Keycloak maneja el inicio de sesión y el PDP decide los permisos |
