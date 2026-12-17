"""Genera el catalogo COMPLETO de textos de Asistencias UCO para la pestana "Importar" de MessageUcoLab.

Une en un solo catalogo los dos origenes de textos del sistema:
  * mensajes del backend: todos los MERGE hacia CatalogoMensajeUsuario de GestioAsistenciaDB/schema/seed (misma logica y
    codigos remotos que build-message-catalog.py; con --previo se conservan los codigos ya importados);
  * textos de interfaz UI###: GestioAsistenciaFrontend/docs/messages/mensajes-ui-messageucolab.psv (misma fuente que
    build-ui-messages-xlsx.py).

La importacion de MessageUcoLab admite como maximo 500 filas por archivo (hoja Instrucciones de la plantilla y validaciones
hasta la fila 501), asi que el catalogo se parte en catalogo-textos-parte1.xlsx, parte2.xlsx... de --max-filas filas, que se
importan en orden. Ademas se escribe catalogo-textos.psv: la lista legible de todas las filas, con su parte.

Uso (desde la raiz del workspace, con los tres repos en develop):
  python AsistenciasUCO-Infra/components/messages/build-catalogo-completo.py \
      [--seed GestioAsistenciaDB/schema/seed] [--previo <catalogo-mensajes-usuario.psv del Backend>] \
      [--ui-psv GestioAsistenciaFrontend/docs/messages/mensajes-ui-messageucolab.psv] \
      [--template <plantilla descargada de su aplicacion>] [--salida <carpeta>] [--application-id <uuid>] [--check]

Sin --template usa la plantilla versionada (aplicacion "Asistencias UCO" del laboratorio). Con --check no escribe nada:
compara catalogo-textos.psv de --salida con lo que se generaria y termina con error si hay desfase.
"""
import argparse
import glob
import importlib.util
import os
import re
import sys
import tempfile

AQUI = os.path.dirname(os.path.abspath(__file__))
WORKSPACE = os.path.normpath(os.path.join(AQUI, "..", "..", ".."))
_spec = importlib.util.spec_from_file_location("bmc", os.path.join(AQUI, "build-message-catalog.py"))
bmc = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(bmc)

FUNCIONALIDAD = "Mensajes institucionales"
MAX_FILAS = 500  # filas de datos por archivo de importacion (plantilla de MessageUcoLab)
TIPOS = {"Funcional", "Técnico"}
CATEGORIAS = {"Información", "Confirmación", "Advertencia", "Depuración", "Error"}
TITULO_MIN, TITULO_MAX = 5, 1000      # MessageUcoLab 0.3.0
CONTENIDO_MIN, CONTENIDO_MAX = 5, 2000  # MessageUcoLab 0.3.0
# Categorias exigidas por el negocio: el generador se detiene si la fuente las cambia.
CATEGORIA_OBLIGATORIA = {"ACT_001": "Confirmación"}
CODIGO_RE = re.compile(r"[A-Za-z0-9]{1,10}")
SEP = "|"
ENCABEZADO = ("# origen|canonico|codigo remoto|tipo|categoria|titulo|contenido|parte -- generado por "
              "AsistenciasUCO-Infra/components/messages/build-catalogo-completo.py. No editar a mano.\n")
DEFAULTS = {
    "seed": os.path.join(WORKSPACE, "GestioAsistenciaDB", "schema", "seed"),
    "previo": os.path.join(WORKSPACE, "GestioAsistenciaBackend", "src", "test", "resources", "messageucolab",
                           "catalogo-mensajes-usuario.psv"),
    "ui_psv": os.path.join(WORKSPACE, "GestioAsistenciaFrontend", "docs", "messages", "mensajes-ui-messageucolab.psv"),
    "template": os.path.join(AQUI, "plantilla", "plantilla-mensajes-asistencias-uco-lab.xlsx"),
    "salida": os.path.join(AQUI, "catalogo-completo"),
}


def filas_backend(seed, previo):
    """(origen, canonico, remoto, tipo, categoria, titulo, contenido) de los seeds, sin los excluidos por longitud."""
    rows = bmc.read_seed(seed)
    if not rows:
        sys.exit(f"Sin mensajes de usuario en {seed}")
    remoto = bmc.remote_codes(rows, bmc.read_previous(previo if previo and os.path.exists(previo) else None))
    out = []
    for code, tipo_seed, _severidad, contenido in rows:
        if code in bmc.REMOTE_EXPORT_EXCLUDED:
            continue
        tipo, categoria = bmc.TYPE_MAP[tipo_seed]
        out.append(("BACKEND", code, remoto[code], tipo, categoria, bmc.title_for(code, contenido), contenido))
    return out


def filas_ui(ui_psv):
    out = []
    for line in open(ui_psv, encoding="utf-8"):
        if line.startswith("#") or not line.strip():
            continue
        canonico, remoto, tipo, categoria, titulo, contenido = line.rstrip("\n").split(SEP, 5)
        out.append(("UI", canonico, remoto, tipo, categoria, titulo, contenido))
    if not out:
        sys.exit(f"Sin textos de interfaz en {ui_psv}")
    return out


def validar(filas):
    errores, remotos, canonicos = [], {}, {}
    for origen, canonico, remoto, tipo, categoria, titulo, contenido in filas:
        if not CODIGO_RE.fullmatch(remoto):
            errores.append(f"{canonico}: codigo remoto '{remoto}' no es de 1 a 10 letras o numeros")
        if remoto in remotos:
            errores.append(f"{canonico}: codigo remoto {remoto} repetido (ya lo usa {remotos[remoto]})")
        remotos[remoto] = canonico
        if canonico in canonicos:
            errores.append(f"{canonico}: canonico repetido en {canonicos[canonico]} y {origen}")
        canonicos[canonico] = origen
        if tipo not in TIPOS:
            errores.append(f"{canonico}: tipo '{tipo}' no existe en la plantilla")
        if categoria not in CATEGORIAS:
            errores.append(f"{canonico}: categoria '{categoria}' no existe en la plantilla")
        if not TITULO_MIN <= len(titulo) <= TITULO_MAX:
            errores.append(f"{canonico}: titulo de {len(titulo)} caracteres")
        if not CONTENIDO_MIN <= len(contenido) <= CONTENIDO_MAX:
            errores.append(f"{canonico}: contenido de {len(contenido)} caracteres")
        if SEP in contenido or "\n" in contenido or SEP in titulo:
            errores.append(f"{canonico}: '|' o salto de linea en titulo o contenido")
    for canonico, categoria in CATEGORIA_OBLIGATORIA.items():
        fila = next((f for f in filas if f[1] == canonico), None)
        if fila is None:
            errores.append(f"{canonico}: falta en el catalogo")
        elif fila[4] != categoria:
            errores.append(f"{canonico}: categoria '{fila[4]}', debe ser '{categoria}'")
    return errores


def partir(filas, max_filas):
    return [filas[i:i + max_filas] for i in range(0, len(filas), max_filas)]


def psv(partes):
    lineas = [SEP.join((*fila, str(n))) for n, parte in enumerate(partes, start=1) for fila in parte]
    return ENCABEZADO + "\n".join(lineas) + "\n"


def escribir(partes, template, salida, application_id):
    os.makedirs(salida, exist_ok=True)
    for viejo in glob.glob(os.path.join(salida, "catalogo-textos-parte*.xlsx")):
        os.remove(viejo)
    for n, parte in enumerate(partes, start=1):
        registros = [(f[2], FUNCIONALIDAD, f[3], f[4], "Activo", f[5], f[6]) for f in parte]
        bmc.write_xlsx(template, os.path.join(salida, f"catalogo-textos-parte{n}.xlsx"), registros, application_id)
    with open(os.path.join(salida, "catalogo-textos.psv"), "w", encoding="utf-8", newline="\n") as f:
        f.write(psv(partes))


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("--seed", default=DEFAULTS["seed"])
    p.add_argument("--previo", default=DEFAULTS["previo"], help="fixture .psv del Backend: conserva codigos remotos")
    p.add_argument("--ui-psv", default=DEFAULTS["ui_psv"])
    p.add_argument("--template", default=DEFAULTS["template"])
    p.add_argument("--salida", default=DEFAULTS["salida"])
    p.add_argument("--application-id", help="reemplaza el id de aplicacion de la plantilla")
    p.add_argument("--max-filas", type=int, default=MAX_FILAS)
    p.add_argument("--check", action="store_true", help="solo compara catalogo-textos.psv de --salida")
    a = p.parse_args(argv)

    filas = filas_backend(a.seed, a.previo) + filas_ui(a.ui_psv)
    errores = validar(filas)
    if errores:
        sys.exit("Catalogo invalido:\n  " + "\n  ".join(errores))
    partes = partir(filas, a.max_filas)
    if a.check:
        actual_path = os.path.join(a.salida, "catalogo-textos.psv")
        actual = open(actual_path, encoding="utf-8").read() if os.path.exists(actual_path) else ""
        if actual != psv(partes):
            sys.exit(f"DESFASE: {actual_path} no coincide con las fuentes. Regenere sin --check.")
        print(f"OK: {actual_path} coincide con las fuentes ({len(filas)} textos)")
        return
    escribir(partes, a.template, a.salida, a.application_id)
    backend = sum(1 for f in filas if f[0] == "BACKEND")
    print(f"textos={len(filas)} (backend={backend}, ui={len(filas) - backend}) "
          f"excluidos={sorted(bmc.REMOTE_EXPORT_EXCLUDED)} partes={[len(x) for x in partes]} -> {a.salida}")


if __name__ == "__main__":
    main()
