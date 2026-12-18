# Catálogo completo de textos para MessageUcoLab

Todos los textos que usa Asistencias UCO, listos para la pestaña **Importar** del microfront de catálogo de MessageUcoLab
(`minifront-mensajes`; en Asistencias está en `/app/admin/mensajes` con un administrador):

| Archivo | Qué es |
| --- | --- |
| `catalogo-textos-parte1.xlsx` | Filas 1–500 del catálogo, sobre la plantilla de importación (`MESSAGEUCOLAB_IMPORT_V2`) |
| `catalogo-textos-parte2.xlsx` | Filas 501–781 |
| `catalogo-textos.psv` | Las 781 filas en texto: `origen\|canonico\|codigo remoto\|tipo\|categoria\|titulo\|contenido\|parte` |

La importación admite **como máximo 500 filas por archivo**. Por eso el catálogo va en dos partes que se importan en orden;
juntas cubren el catálogo completo.

## Qué contiene (generado el 2026-12-17)

* **589 mensajes del backend** (`origen = BACKEND`): los `MERGE` hacia `CatalogoMensajeUsuario` de
  `GestioAsistenciaDB/schema/seed` en `develop` (591), menos dos: `RPT_ASISTENCIA_FIN`, que la importación rechaza porque
  su contenido «Fin» tiene menos de 5 caracteres (el backend lo resuelve con el respaldo de BD), y
  `ERR_DESCRIPCION_SESION_LONGITUD_INVALIDA`, que el backend retiró en TD-034 y el seed 63 todavía siembra
  (`RETIRED_CODES` de `build-message-catalog.py`). Los códigos remotos
  (`VAL001`, `ERR067`, `SUC003`…) son los que usa el backend.
* **192 textos de interfaz** (`origen = UI`, `UI001…UI192`): `GestioAsistenciaFrontend/docs/messages/mensajes-ui-messageucolab.psv`
  en `develop`.
* Todas las filas van con la funcionalidad **«Mensajes institucionales»** y el estado **«Activo»**.
  `ACT_001` (*Se envió de nuevo el enlace de activación…*) va con la categoría **«Confirmación»**: el generador se detiene si
  la fuente la cambia.

## Cómo lo importa quien levanta el proyecto

Requisitos: MessageUcoLab arriba (`.\AsistenciasUCO-Infra\infra.ps1 stack up mensajes` o
[`MESSAGE_CATALOG_SWITCH_GUIDE.md`](../../../docs/hardening/MESSAGE_CATALOG_SWITCH_GUIDE.md) §7) y la aplicación
**«Asistencias UCO»** creada con la funcionalidad **«Mensajes institucionales»** (la importación no crea funcionalidades).

1. **Ajustar los archivos a su aplicación.** Cada plantilla lleva oculto el id de la aplicación y MessageUcoLab rechaza la de
   otra (*«La plantilla corresponde a otra aplicación»*). Los archivos versionados llevan el id de «Asistencias UCO» del
   laboratorio (`c05f384e-…`). Si su aplicación es otra, en la pestaña **Importar** pulse **Descargar plantilla** y
   regenere las partes sobre ella, desde la raíz del workspace:

   ```powershell
   python AsistenciasUCO-Infra\components\messages\build-catalogo-completo.py `
     --template "$HOME\Downloads\plantilla-mensajes.xlsx" --salida catalogo-mi-app
   ```

   (Con los tres repos en `develop`, los valores por defecto ya apuntan a los seeds de BD, al fixture del backend y al
   `.psv` del frontend. También sirve `--application-id <id de su aplicación>` sin descargar la plantilla.)
2. En la pestaña **Importar** (en Asistencias: `/app/admin/mensajes`, o la pantalla propia de MessageUcoLab): **Elegir
   archivo** → `catalogo-textos-parte1.xlsx`, marque los ambientes (por ejemplo *Develop*), **Validar archivo** y luego
   **Importar**.
3. Repita el paso 2 con `catalogo-textos-parte2.xlsx`.
4. Si la validación marca códigos que **ya existen**, es normal en un catálogo cargado antes: la importación solo crea
   mensajes nuevos y no actualiza los existentes. Para cargar solo lo que falta, use
   `build-ui-messages-xlsx.py --solo …` o `build-message-catalog.py --solo …` (guía §7 y §7.1), o descargue el
   archivo de errores de la importación para ver cuáles se rechazaron.

## Cómo se regenera

Cuando cambian los seeds de mensajes o `mensajes-ui.ts` del frontend (después de `npm run sync:mensajes-ui-catalogo`):

```powershell
python AsistenciasUCO-Infra\components\messages\build-catalogo-completo.py          # reescribe esta carpeta
python AsistenciasUCO-Infra\components\messages\build-catalogo-completo.py --check  # solo compara el .psv
cd AsistenciasUCO-Infra\components\messages; python -m unittest test_build_catalogo_completo
```

El generador se detiene si un código remoto se repite entre backend e interfaz, si un código no cabe en 10 caracteres, si
un tipo o categoría no existe en la plantilla, si un título o contenido sale de los límites de MessageUcoLab 0.3.0
(título 5–1000, contenido 5–2000) o si `ACT_001` no queda como «Confirmación».

> Nota de la generación del 2026-12-17: el fixture del backend
> (`src/test/resources/messageucolab/catalogo-mensajes-usuario.psv`) estaba atrasado frente a los seeds de BD. Se regeneró
> en la rama local `fix/catalogo-mensajes-fixture-alias` del Backend (590 mensajes, 145 alias, sin alias nuevos). Queda como
> deuda de BD quitar `ERR_DESCRIPCION_SESION_LONGITUD_INVALIDA` del seed 63.
