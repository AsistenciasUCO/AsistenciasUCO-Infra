# Reglas comunes para los paquetes de corrección (E2E 2026-11-30)

Lee primero `C:\Proyectos\GestionAsistencia\AGENTS.md` (reglas inviolables de BD, Backend y pruebas). Responde en español.

## Dónde trabajar
- Crea worktrees propios desde `develop` (ya actualizado con `repo-antiguo/develop`), con rama `fix/e2e-<paquete>-<tema>`:
  - `git -C C:\Proyectos\GestionAsistencia\GestioAsistenciaDB worktree add C:\Proyectos\GestionAsistencia-wt-<paquete>-db -b <rama> develop`
  - `git -C C:\Proyectos\GestionAsistencia\GestioAsistenciaBackend worktree add C:\Proyectos\GestionAsistencia-wt-<paquete>-be -b <rama> develop`
- No toques los checkouts principales de `C:\Proyectos\GestionAsistencia\` (otra tarea tiene cambios sin commit ahí).
- **No hagas commit ni push.** Deja los cambios en el worktree; el orquestador revisa el diff.
- No toques el laboratorio: ni `sql_server_asistencias`, ni `asis-app-*`, ni `ext-*`, ni sus volúmenes.

## Método (TDD estricto)
1. Confirma la causa raíz leyendo el código (el triage puede estar equivocado; si lo está, dilo).
2. Prueba RED primero (T-SQL en la suite de BD y/o JUnit en el Backend), luego el código, luego GREEN.
3. Prohibido relajar o borrar pruebas existentes para que pasen. Una prueba vieja solo cambia si contradice una regla
   vigente; justifícalo en el informe.
4. Mensajes al usuario: catálogo de mensajes (código nuevo en un **seed numerado propio del paquete**, no editar
   `04_mensaje.sql`; enum `*ErrorCode` como fallback). Valores de negocio: parámetro en seed propio, leído con
   `ufn_obtener_parametro_int` en BD o `ParameterCatalogPort` en Backend. Nada quemado.
5. SP: `SET XACT_ABORT ON`, transacción explícita, validaciones en `usp_*_interno`/`ufn_*`; no copiar preámbulos
   (Sonar bloquea duplicación > 3 % también en SQL).

## Compuertas antes de entregar
- Backend: `.\mvnw.cmd -B test` con `$env:JAVA_TOOL_OPTIONS='-Djdk.net.unixdomain.tmpdir=C:\jtmp'`. Si cambias SP que usa el
  Backend: `SqlStoredProcedureContractIT` (parámetros de SP), `*JpaParityIT`, y `.\mvnw.cmd clean verify -Pintegration`
  contra una BD desechable con el esquema de tu rama de BD.
- BD: el gate real es en un **contenedor desechable** (`docker run -d --name sql_gate_<paquete> --tmpfs /var/opt/mssql/data
  -e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD=TuPasswordSeguro123 -e MSSQL_MEMORY_LIMIT_MB=2048 mcr.microsoft.com/mssql/server:2022-latest`,
  puerto propio), luego `deploy_schema.ps1` → `test/prepare_lb004d_fixture.ps1` → `test_summary.ps1 -ContainerName -Password`
  → `test/cleanup_lb004d_fixture.ps1` → `docker rm -f`. Tarda ~25 min. **Solo un gate de BD a la vez en la máquina:**
  antes de arrancarlo crea `C:\jtmp\gate-bd.lock` con tu nombre de paquete (si existe, espera a que desaparezca, revisando
  cada 2 min) y bórralo al terminar, también si falla.
- Si cambias un archivo con hash de `freeze-manifest`, actualízalo (`freeze-manifest.ps1 -Mode UpdateCulm001D -Paths <archivo>`).
- Matriz HU del backend si añades pruebas con `Refs HU`: `python -X utf8 -I scripts/testing/matriz_hu_pruebas.py --write`.

## Informe final (máximo ~40 líneas)
Por hallazgo: causa confirmada, archivos cambiados, pruebas RED→GREEN añadidas, resultado de cada compuerta (con cifras),
lo que no pudiste hacer o verificar y cualquier decisión que tomaste. Rutas de los worktrees y nombres de rama.
