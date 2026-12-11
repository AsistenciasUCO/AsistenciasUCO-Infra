# Addendum TD-006: número de identificación como texto en el Golden Path (2026-12-11)

## Cambio
- `numeroIdentificacion` pasa de `integer` (int32) a `string` en el parámetro de consulta de `GET /api/v1/estudiantes` y en `components.schemas.EstudianteIdentidad`. Versión del contrato: 1.9.0 a 2.0.0.
- Regla: entre 4 y 20 caracteres, solo letras A-Z y dígitos, sin espacios; el valor se normaliza (recortar y pasar a mayúsculas) y se guarda así. La unicidad `(tipo, número)` es sobre el valor normalizado.

## Por qué
- Decisión de Sergio (2026-12-11): admitir pasaportes con letras y cédulas con ceros a la izquierda, que un entero no puede representar.
- Es un cambio de tipo en una respuesta y en un parámetro, así que es incompatible para clientes con tipos estrictos: se publica como versión mayor (2.0.0). El frontend y el backend del paquete E lo llevan juntos con la BD (migraciones 140 a 142).

## Alcance y compatibilidad
- Las rutas de escritura que reciben `numeroIdentificacion` (altas de decano, coordinador y docente, matrícula manual y por QR, corrección de identidad) no están en este contrato; su cuerpo también pasa a texto y se gobierna por `access-catalog.json` y las pruebas de contrato del backend.
- Los códigos de error son los existentes (`ERR_NUMERO_IDENTIFICACION_REQUERIDO` e `ERR_NUMERO_IDENTIFICACION_INVALIDO`); solo cambia el texto del segundo.
- Copias con el mismo contenido y hash: Infra, `GestioAsistenciaBackend/docs/contracts/openapi/` y `GestioAsistenciaFrontend/docs/contracts/external/backend/`. `infra.ps1 verify` comprueba la paridad.
