# Resultados E2E: activación y verificación de cuentas (2026-11-30)

Entorno: laboratorio local (SPA http://localhost:4200, Keycloak keycloak.localhost:19090). Rol de evidencia: `activacion`.
Scripts: `harness/activacion/01..05-*.mjs`. Capturas en `evidencia/activacion/`.

## Tabla de casos

| Caso | Resultado | Observación | Captura |
|---|---|---|---|
| 1a. Abrir enlace de activación docente (primera vez) | OK | Muestra formulario "Activación de cuenta" con dos campos de contraseña y botón "Activar cuenta". La URL pierde el `#token` tras cargar. | `1670129-activacion-1-pantalla-inicial.png` |
| 1b. Completar activación con `la clave de laboratorio` | OK | Mensaje: "Su correo fue verificado. Ya puede iniciar sesión." con enlace "Ir a iniciar sesión". | `1685202-activacion-2-resultado.png` |
| 1c. Login docente `e2e.docente.alta@uco.edu.co` | FALLA | Keycloak acepta las credenciales, pero la SPA vuelve a /login con: "La sesión fue autenticada, pero no tiene permiso para acceder (403)". No llega a la ruta de docente. No se verificó programa Psicología. | `1731297-activacion-3-login-fallo.png` |
| 1d. Login docente con username `e2e.docente.alta` | FALLA (N-A de fondo) | Keycloak: "Invalid username or password". La página no muestra username, así que es un intento de adivinanza; no se probaron más variantes. | `1785789-activacion-4-login-username.png` |
| 2a. Login previo estudiante `e2e.matricula1@uco.edu.co` (antes de verificar) | OK (comportamiento esperado) | Keycloak: "Account is disabled, contact your administrator." | `1841936-activacion-5-prelogin-matricula.png` |
| 2b. Verificar correo estudiante | OK | Mensaje: "Su correo fue verificado. Ya puede iniciar sesión." | `1845652-activacion-6-verificar-correo.png` |
| 2c. Login posterior del estudiante | FALLA | Keycloak no deja entrar y muestra pantalla "Update password: You need to change your password to activate your account". No se llegó a ver la materia Programación I G2. No se cambió la contraseña (no estaba autorizado definir una clave nueva). | `1891264-activacion-7-estudiante-login-fallo.png` |
| 3a. Reabrir enlace de activación (token usado) | FALLA | Muestra de nuevo el formulario de activación en vez de un mensaje de enlace ya usado. No se envió el formulario (el enlace es de un solo uso). | `1906670-activacion-8-activar-cuenta-2da.png` |
| 3b. Reabrir enlace de verificación (token usado) | OK | "El enlace de verificación no es válido o ya venció. Solicite a quien registró su cuenta que le reenvíe el enlace." Sin error técnico visible. | `1910325-activacion-8-verificar-correo-2da.png` |
| 4a. Token fuera de la barra de direcciones | OK | Tras procesar, la URL final es `/activar-cuenta` y `/verificar-correo` sin `#token`. En el login de Keycloak la URL contiene `tab_id` y `client_data`, sin token de activación. | - |
| 4b. Errores de consola | Observación | Activación: ninguno. Verificación (2.ª vez): "Failed to load resource ... 400", esperado por el token inválido. Pre-login y post-login: 403 en la consola de la SPA (ver 1c). Sin errores `pageerror`. | - |

Traza de URLs finales:
- `http://localhost:4200/activar-cuenta` (sin token)
- `http://localhost:4200/verificar-correo` (sin token)
- `http://localhost:4200/login` tras el 403 del docente

## Hallazgos

1. **Severidad Alta: docente recién activado recibe 403 al iniciar sesión.** Keycloak autentica `e2e.docente.alta@uco.edu.co` con la clave del alta, pero el backend/PDP no le concede acceso. Probable causa: falta provisionar el rol/ámbito del docente (Psicología) en el laboratorio (revisar `provision_asistencias.py verify` y PDP, según la memoria del proyecto). No se verificó el rol ni el programa.
2. **Severidad Alta: estudiante verificado por QR no puede entrar.** Tras verificar el correo, Keycloak exige "Update password" (required action) para activar la cuenta. El flujo de verificación no deja la cuenta lista, y el estudiante no llega a Programación I G2. Hay que decidir si la clave de alta debe fijarse en el registro por QR o si el paso de cambio de clave es parte del flujo previsto.
3. **Severidad Media: enlace de activación ya usado muestra el formulario.** Al reabrir `#token` de activación se vuelve a ver "Defina la contraseña" en lugar de un mensaje de enlace ya usado o inválido. Se debería mostrar el mismo mensaje que en verificación. No se probó qué pasa si se envía (el enlace es de un solo uso y no se volvió a usar).
4. **Severidad Baja: verificación de enlace usado genera un 400 en consola.** Es el comportamiento esperado de la API, pero el mensaje en la UI está bien; sólo ruido en consola.
5. **Severidad Baja: intento de login del docente por username.** La página de activación no muestra el username, así que el usuario de prueba tuvo que adivinarse. Conviene mostrar el usuario de acceso en la página de confirmación.

Pendiente: confirmar en el laboratorio la provisión del docente (hallazgo 1) y la regla de clave para el estudiante por QR (hallazgo 2) antes de repetir la prueba.
