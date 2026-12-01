# Hallazgos de infraestructura del laboratorio (orquestador, 2026-12-01)

## HI-01 — Alta — Alias de red `redis` duplicado en `asis-red` (Infra)

- `AsistenciasUCO-Infra/stack/asis-cache.compose.yml:32` declara `aliases: [redis]` para `asis-cache-redis` en `asis-red`.
- El PDP de Seguridad (`ext-seguridad-pdp`, también en `asis-red`) busca su Redis de sesión por el nombre `redis`
  (`ext-seguridad-redis`). Con la caché arriba, el DNS de Docker puede devolver cualquiera de los dos:
  el PDP pudo usar el Redis de la app y el Backend (`REDIS_HOST=redis`, `stack.ps1:310`) el de Seguridad.
- Síntoma observado: al pasar al escenario `parametros` (apaga `asis-cache`), el PDP siguió con la IP vieja
  (192.168.80.8, reasignada a `ext-parametros-pulsar`), `Cannot reconnect to redis/192.168.80.8:6379` en bucle,
  ReadTimeout del PDP, PEP "Enforcement no disponible", `GET /api/v1/auth/me` 503 y nadie puede iniciar sesión.
- Contención aplicada: `docker restart ext-seguridad-pdp`.
- Corrección propuesta: alias único `asis-cache-redis` (quitar `redis`), `REDIS_HOST=asis-cache-redis` en
  `stack.ps1:310` y en `stack/README.md:75`; reiniciar el PDP en `stack up` cuando cambie `asis-cache`.
- Afecta la validez de las pruebas de tiempo real (Redis Pub/Sub) de las Fases 1–2: el Backend pudo publicar en el
  Redis de Seguridad. Revalidar SSE tras la corrección.
