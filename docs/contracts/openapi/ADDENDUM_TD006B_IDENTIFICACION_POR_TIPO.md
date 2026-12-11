# Addendum TD-006B: número de identificación validado según su tipo (2026-12-11)

## Cambio
- Versión del contrato: 2.0.0 a 2.1.0. Solo cambian descripciones; ninguna operación ni schema del golden path cambia.
- Además de la regla general de TD-006 (4 a 20 caracteres, solo A-Z y 0-9, sin espacios, en mayúsculas), la base de datos valida `numeroIdentificacion` con la regla de su tipo de documento, guardada en el catálogo `TipoIdentificacion` (`admiteLetras`, `longitudMinima`, `longitudMaxima`; migración 146 de la BD):

| Tipo | Admite letras | Mín | Máx |
|---|---|---|---|
| CC | no | 6 | 10 |
| TI | no | 6 | 11 |
| CE | no | 6 | 10 |
| PEP | no | 6 | 15 |
| PA | sí | 5 | 20 |

## Por qué
- Decisión de Sergio (2026-12-11): una cédula no lleva letras; los pasaportes de estudiantes extranjeros o de intercambio sí.

## Alcance y compatibilidad
- Rutas de escritura (fuera de este contrato; las gobiernan `access-catalog.json` y las pruebas de contrato del backend): altas de decano, coordinador y docente, admisión y matrícula manual de estudiante, matrícula por QR y corrección de documento. No se añade un campo nuevo: cada cuerpo ya trae el tipo de documento por su id (`tipoIdentificacionId` o `idTipoIdentificacion`). Si una ruta lo deja vacío, la BD usa `IDENTIDAD/TIPO_IDENTIFICACION_DEFECTO` (CC).
- El backend conserva la validación general (`@Pattern` de 4 a 20 alfanuméricos); la regla por tipo es de la BD, que rechaza con el código existente `ERR_NUMERO_IDENTIFICACION_INVALIDO` (texto ajustado para mencionar el tipo de documento).
- La regla aplica a personas nuevas y a correcciones de documento; los datos existentes no se modifican. La búsqueda por documento sigue con la regla general.
- `GET /api/v1/tipos-identificacion` (fuera del golden path) agrega `admiteLetras`, `longitudMinima` y `longitudMaxima` (aditivo) para que el cliente ayude a escribir el número; el mensaje que se muestra al rechazar viene del backend.
- Copias con el mismo contenido y hash: Infra, `GestioAsistenciaBackend/docs/contracts/openapi/` y `GestioAsistenciaFrontend/docs/contracts/external/backend/`.
