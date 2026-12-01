# Diagnóstico de activación de cuentas (E2E 2026-11-30 / 2026-12-01)

Diagnóstico de solo lectura. No se modificó código, BD, Keycloak ni PDP. Las consultas a Keycloak y al PDP fueron GET (más el login de servicio del script de laboratorio). No se imprimieron secretos.

## Resumen

| # | Falla | Causa raíz | Capa |
|---|-------|-----------|------|
| 1 | Docente creado por el coordinador entra a Keycloak pero la SPA muestra 403 | Al dar de alta, el perfil de acceso del PDP no se puede asignar porque la persona aún no existe en el PDP (se registra en su primer login). Nada reconcilia después del primer login ni al activar. El usuario queda con client role en Keycloak pero sin perfil ni rol en el PDP, y el PDP responde DENY NO_APPLICABLE_POLICY. | Backend (diseño de reconciliación). Los datos sembrados lo ocultan. |
| 2 | Estudiante del QR público: Keycloak exige "Update password" tras verificar el correo | Defecto. El alta por QR envía la clave que eligió el estudiante como `passwordInicial`, y el adaptador de Keycloak la fija siempre con `temporary=true`. La verificación de correo ve que ya hay una credencial y no la vuelve a fijar como definitiva. | Backend |

## Falla 1: docente sin permiso (403)

### Flujo en código
1. `VincularDocenteProgramaUseCaseImpl.aprovisionarIdentidad` (líneas 128-149) llama a `identityProviderPort.crearCuenta(... passwordInicial=null ...).conVerificacionCorreo()` y luego avisa la activación.
2. El `IdentityProviderPort` está decorado por `ProfileSyncingIdentityProvider`. `crearCuenta` (líneas 51-55) crea la cuenta en Keycloak (usuario deshabilitado, client role `DOCENTE`) y llama a `sincronizar(...)` (líneas 131-136), que invoca `accessProfiles.sincronizar(correo, rol)`.
3. `SecurityBaselinePdpProfileClient.operar` (líneas 101-107) busca a la persona en el PDP por correo. Si no existe devuelve `PENDIENTE_PERSONA_NO_REGISTRADA`, con el detalle "La persona aun no existe en el PDP (se registra en su primer acceso)". El decorador solo registra el desfase y no reintenta.
4. La activación (`VerificarCorreoUseCaseImpl.execute`, líneas 55-67) solo fija la clave (`establecerContrasena`), habilita la cuenta y marca el correo verificado. No toca el PDP.
5. En el primer login la SPA abre la sesión BFF y el PDP crea la identidad de la persona. En ese momento no existe ninguna asignación de perfil, y no hay código que la cree: `accessProfiles.sincronizar` solo se invoca desde `AccesoCuentaService` (líneas 71-82, acción manual de administración) y desde `ProfileSyncingIdentityProvider`.

### Siembra, por contraste
`provision_asistencias.py`, `provision_dataset_users` (líneas 666-757) hace lo contrario. Primero abre una sesión BFF por usuario (línea 731, `L.bff_session`, que aprovisiona la identidad en el PDP). Después asigna el perfil de cada rol (líneas 753-757). Por eso los usuarios sembrados entran bien. `provision_users` hace lo mismo (líneas 610 y 634-636).

### Evidencia (solo lectura)
- Keycloak, `e2e.docente.alta@uco.edu.co`: `enabled=true`, `emailVerified=true`, `requiredActions=[]`, atributo `idUsuario` presente, client role `DOCENTE` en `asistencias-api`, credencial `password`. El rol llega al JWT. El usuario está bien en Keycloak.
- Keycloak, `maria.rostagno@uco.edu.co` (sembrada): estado idéntico, mismo rol `DOCENTE`. No hay diferencia en Keycloak.
- PDP: el docente nuevo existe como persona, porque se registró en su primer login. Asignaciones del perfil `Docencia`: 0. Asignaciones del rol directo `DOCENTE`: 0.
- PDP: `maria.rostagno` tiene 1 asignación del perfil `Docencia` y 1 del rol directo.
- `ext-seguridad-pep` y `ext-seguridad-pdp`, 2026-12-01T05:08:11Z: PEP con `http.response.status_code=403`, `decisionId=27ca7a28-...`. El PDP registró para ese mismo `decisionId` `decision=DENY`, `reason=NO_APPLICABLE_POLICY`, `action=GET`. Es un 403 del PEP/PDP, no del backend. El log no incluye la ruta, y es la única denegación de la ventana 05:00Z-05:10Z.
- Limitación: el contenedor `asis-app-backend` se reinició a las 05:14:35Z y sus logs anteriores se perdieron. No se pudo ver la línea de desfase `SINCRONIZAR_PERFIL` del alta (23:43 local del 30/11). La causa se infiere del código y del estado del PDP, que es consistente. No hay otro mecanismo que pueda dejar al usuario sin asignación.

### Causa raíz
El backend intenta asignar el perfil en el PDP en el momento del alta, cuando la persona aún no existe allí. El resultado queda como desfase pendiente y nada lo reconcilia cuando la persona aparece (primer login). El mismo defecto afecta a cualquier usuario creado por la aplicación, sea docente, coordinador, decano o estudiante. Solo los sembrados funcionan, porque el script fuerza la sesión BFF antes de asignar el perfil.

### Propuesta de corrección (Backend)
Elegir una de estas opciones, por orden de preferencia:
1. Reconciliar en el primer acceso. Al resolver la identidad autenticada, o en un endpoint de "perfil propio" que el PEP permita sin perfil, llamar a `accessProfiles.sincronizar(correo, rol)` si no hay asignación. Es idempotente, y los roles se leen de Keycloak con `rolesDeCuenta`. Hay que verificar que ese endpoint no caiga bajo la misma denegación.
2. Crear la persona en el PDP desde el backend, si la API de administración del PDP lo permite, y asignar el perfil en el alta.
3. Reconciliador programado que lea los desfases `SINCRONIZAR_PERFIL` pendientes y reintente el PDP. No usar timers en el cliente.
Además: registrar el desfase en un lugar consultable (hoy solo un contador y un log) y agregar una prueba E2E "alta, activación, login, 200 en una ruta del rol".

### Remedio inmediato en el laboratorio (no aplicado)
Ejecutar la sincronización manual de acceso que ya existe (`AccesoCuentaService.consultar`/`sincronizar`) para ese correo, o `provision_asistencias.py` para ese usuario. Después reintentar el login.

## Falla 2: estudiante del QR con "Update password"

### Flujo en código
- `RegistrarEstudiantePorTokenUseCaseImpl.provisionarIdentidad` (líneas 85-105) llama a `crearCuenta(new CrearCuentaIdentidadDTO(..., comando.password(), ESTUDIANTE).conVerificacionCorreo())` (líneas 91-96). La clave que escribió el estudiante en el formulario público viaja como `passwordInicial`. `exigirDatos` (líneas 122-128) la exige.
- `KeycloakIdentityProviderAdapter.crearCuenta` (líneas 121-124) hace `establecerPassword(adminToken, id, dto.passwordInicial(), true)`. El último argumento es `temporal=true`, que `PUT /users/{id}/reset-password` traduce en la acción requerida `UPDATE_PASSWORD`. El comentario IDENT-002 solo contempla el caso `passwordInicial == null`.
- Al verificar el correo, `VerificarCorreoUseCaseImpl.execute` (líneas 61-65) solo fija la clave definitiva (`establecerContrasena`, con `temporal=false`, líneas 599-604) si la cuenta no tiene credencial. Aquí la cuenta ya tiene la credencial temporal, así que ese paso se omite. `confirmarCorreoCuenta` (líneas 245-253) solo envía `enabled` y `emailVerified`.

### Evidencia (solo lectura)
Keycloak, `e2e.matricula1@uco.edu.co`: `enabled=true`, `emailVerified=true`, `requiredActions=['UPDATE_PASSWORD']`, rol `ESTUDIANTE`, credencial `password`. El resultado es coherente con la lectura del código.

### Causa raíz
Defecto. No es una decisión de diseño: la clave fue elegida por el titular, así que no es temporal, y el flujo de docentes, coordinadores y decanos (sin clave inicial) sí la deja definitiva. El `true` fijo del adaptador era para claves generadas por el sistema, caso que ya no existe. El único llamador con `passwordInicial` no nulo es el alta pública por QR.

### Propuesta de corrección (Backend)
1. Cambiar en `KeycloakIdentityProviderAdapter` línea 123 `temporal` a `false`, porque `passwordInicial` es una clave que eligió el titular. Con esto no se genera `UPDATE_PASSWORD`.
2. Complemento defensivo: que `confirmarCorreoCuenta` envíe `requiredActions=[]` al activar. Cuidado: un PUT de usuario en Keycloak reemplaza campos. Hay que enviar la representación completa o confirmar que el PUT parcial se comporta como hoy.
3. Prueba unitaria del adaptador que verifique `temporary=false` para `passwordInicial`, y prueba E2E de "QR, verificar correo, login sin Update password".
4. Datos ya afectados: quitar `UPDATE_PASSWORD` a las cuentas QR existentes (p. ej. `e2e.matricula1`). Se puede hacer a mano en Keycloak o con una corrección de datos de prueba.

## Observación común
En la falla 2, una vez corregida la clave, la persona caerá en la falla 1: el estudiante del QR tampoco recibe el perfil del PDP, porque el flujo es el mismo (`crearCuenta` más `ProfileSyncingIdentityProvider`). Hay que probar ambos roles después de corregir.

## Archivos relevantes
- `GestioAsistenciaBackend/src/main/java/co/edu/uco/asistenciasuco/infrastructure/adapter/secondary/identity/keycloak/KeycloakIdentityProviderAdapter.java`
- `GestioAsistenciaBackend/src/main/java/co/edu/uco/asistenciasuco/infrastructure/adapter/secondary/identity/profilesync/ProfileSyncingIdentityProvider.java`
- `GestioAsistenciaBackend/src/main/java/co/edu/uco/asistenciasuco/infrastructure/adapter/secondary/securitybaseline/SecurityBaselinePdpProfileClient.java`
- `GestioAsistenciaBackend/src/main/java/co/edu/uco/asistenciasuco/application/features/usuario/verificarcorreo/usecase/impl/VerificarCorreoUseCaseImpl.java`
- `GestioAsistenciaBackend/src/main/java/co/edu/uco/asistenciasuco/application/features/matriculaqr/usecase/impl/RegistrarEstudiantePorTokenUseCaseImpl.java`
- `GestioAsistenciaBackend/src/main/java/co/edu/uco/asistenciasuco/application/features/coordinador/vinculardocenteprograma/usecase/impl/VincularDocenteProgramaUseCaseImpl.java`
- `GestioAsistenciaBackend/infra/security-baseline/scripts/provision_asistencias.py`
