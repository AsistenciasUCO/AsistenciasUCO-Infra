# Addendum A1: tipo de cancelación COORDINADOR en el Golden Path (2026-12-10)

## Cambio
- `components.schemas.CancelacionSesion.properties.tipo.enum` pasa de `[DOCENTE, FESTIVO, RECESO]` a `[DOCENTE, FESTIVO, RECESO, COORDINADOR]`. Versión del contrato: 1.8.0 a 1.9.0.
- `COORDINADOR` es la cancelación manual que ejecuta el coordinador (`usp_cancelar_sesion_coordinador`) o la que nace del rechazo de una solicitud de sesión (`usp_rechazar_solicitud_sesion`).

## Por qué
- Decisión N5 del paquete A1 «Reglas»: la cancelación del coordinador se guardaba como `DOCENTE` y la auditoría y los reportes no distinguían quién cancelaba. La migración 130 agrega el tipo `COORDINADOR` al catálogo `TipoCancelacionSesion` y rehace como `COORDINADOR` las cancelaciones históricas cuyo ejecutor no era el docente titular.
- Reemplaza la nota del addendum P3 («`COORDINADOR` no es un tipo de cancelación»), que describía el catálogo de ese momento.

## Alcance y compatibilidad
- Cambio aditivo en una enumeración de respuesta. Los clientes que traten un `tipo` desconocido como cancelación genérica siguen funcionando; el frontend ya muestra el motivo sin depender del tipo.
- Copias con el mismo contenido y hash (`3c85f7c2…b0f9`): Infra, `GestioAsistenciaBackend/docs/contracts/openapi/` y `GestioAsistenciaFrontend/docs/contracts/external/backend/`. `infra.ps1 verify` comprueba la paridad.
