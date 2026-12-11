"""Siembra en el Catalogo de Parametros los parametros de asistencia que la BD ya no gobierna (H-35, 2026-12-03) y los que el
backend exige del Catalogo desde los paquetes E2E (F-5, 2026-12-10: PERIODO, TOMA_ASISTENCIA, REGISTRO, VERIFICACION_CORREO y TIEMPO;
ver EXTRAS). Los secretos (p. ej. VERIFICACION_CORREO_CLAVE_ENLACE) no se siembran: van al baul de secretos.

Desde la migracion 94 de BD, los dias limite de justificacion, los umbrales de alerta, el margen de retardo y la tolerancia
(grupo ASISTENCIA) se leen del Catalogo de Parametros; la vista de respaldo de la BD queda en solo lectura. En un Catalogo
nuevo esos parametros no existen y hay que crearlos igual que en el laboratorio: parametro activo, asociacion al ambiente en
estado Activo y metadato alfanumerico con el valor (cadena JSON, p. ej. "15").

El valor de cada parametro sale de GestioAsistenciaDB/schema/seed/03_parametro.sql (fuente unica). Idempotente: lo que ya
existe con el mismo valor no se toca; un valor distinto se actualiza solo con --actualizar (el Catalogo es la fuente de verdad
y un cambio hecho por un administrador no debe pisarse sin pedirlo).

Credenciales: la sesion web de lab-pdp-admin sale de %USERPROFILE%\\.asistencias-security-lab\\lab.env (via lab_pdp.py del
Backend); nunca se imprimen claves ni tokens. Solo laboratorio local.

Trampa conocida (REPORTES_EXTERNOS, Catalogo de Parametros): tras crear asociaciones, la consulta M2M no las devuelve hasta
borrar en Redis la clave catalogo-parametros:parametros:v1:*:aplicacion:*:ambiente:*. Con --limpiar-cache el script la borra
en el contenedor ext-parametros-redis cuando hubo cambios.

Uso: python -X utf8 -I sembrar_parametros_asistencia_catalogo.py --backend-repo <ruta> --db-repo <ruta>
         [--ambiente Desarrollo] [--funcionalidad "Parametros de negocio"] [--simular] [--actualizar] [--limpiar-cache]
Codigos de salida: 0 todo sembrado (o ya estaba), 1 error, 2 el Catalogo no esta disponible.
"""
import argparse
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request

APLICACION = "AsistenciasUCO"
BASE = "http://localhost:8081/catalogo-parametros/api/v1"
GRUPO = "ASISTENCIA"
CLAVES = ("DIAS_LIMITE_JUSTIFICACION", "UMBRAL_ALERTA_ADVERTENCIA", "UMBRAL_ALERTA_PERDIDA", "MARGEN_RETARDO_MINUTOS", "AVISO_CIERRE_MINUTOS",
          "TOLERANCIA_MINUTOS")
# ASISTENCIA.AVISO_CIERRE_MINUTOS lo agrega a CLAVES la rama fix/e2e-p3-alcance-realtime (Infra #93); no se repite aqui para no chocar.
# DEUDA-001 / TD-CULM001-D-04: depuracion de soportes en borrador. La semilla 89 de la BD los trae como
# ('ARCHIVO', clave, valor, tipo, ...) en schema/seed/89_deuda001_p1_soportes_depuracion.sql. Si ese archivo no existe (BD sin P1)
# se usan estos valores por defecto, que son los de la decision del responsable (7 dias, estado ORPHAN).
GRUPO_ARCHIVO = "ARCHIVO"
CLAVES_ARCHIVO = {"DIAS_DEPURACION_BORRADOR": "7", "ESTADO_HUERFANO": "ORPHAN"}
SEMILLA_ARCHIVO = "89_deuda001_p1_soportes_depuracion.sql"
# F-5 (2026-12-10): parametros que el backend lee del Catalogo con getRequiredParameter y que traen los paquetes E2E P1 (PERIODO),
# P2 (TOMA_ASISTENCIA, TIEMPO.ZONA_HORARIA_IANA: sin el, GET /coordinador/grupos/{id}/sesiones responde 500), P4 (VERIFICACION_CORREO) y
# el registro por QR (REGISTRO). El valor sale de la fila ('GRUPO', 'CLAVE', 'valor', ...) de cualquier semilla de
# GestioAsistenciaDB/schema/seed; si la BD aun no trae esa semilla (rama sin mezclar) se usa el valor por defecto de esta tabla, que es
# el que ya tiene dbo.CatalogoParametro en el laboratorio migrado.
# Los secretos NO van al Catalogo ni a este script: la clave de firma de los enlaces de verificacion de correo
# (VERIFICACION_CORREO_CLAVE_ENLACE, app.verificacion-correo.clave-enlace del Backend) se guarda en el baul de secretos
# (Azure Key Vault) y llega al Backend como variable de entorno.
EXTRAS = {
    "PERIODO.ANIO_MINIMO": "2000",
    "PERIODO.ANIO_MAXIMO": "2100",
    "TOMA_ASISTENCIA.SEGUNDOS_MINIMOS_ENTRE_TOMAS": "5",
    "REGISTRO.DOMINIO_CORREO_ESTUDIANTE": "@uco.edu.co",
    "VERIFICACION_CORREO.TTL_HORAS": "24",
    "VERIFICACION_CORREO.REENVIO_ESPERA_MINUTOS": "5",
    "VERIFICACION_CORREO.TIPO_AVISO_VERIFICACION": "VERIFICACION_CORREO",
    "VERIFICACION_CORREO.TIPO_AVISO_ACTIVACION": "ACTIVACION_CUENTA",
    "TIEMPO.ZONA_HORARIA_IANA": "America/Bogota",
    "TIEMPO.ZONA_HORARIA_SQLSERVER": "SA Pacific Standard Time",
    "TIEMPO.ALMACENAMIENTO_INSTANTES": "UTC",
}
# Parametro ya sembrado del que se copian funcionalidad, tipo de parametro y tipo de metadato si no se encuentran por nombre.
REFERENCIA = "RED.CIDRS_CAMPUS"
REDIS = "ext-parametros-redis"
PATRON_CACHE = "catalogo-parametros:parametros:v1:*:aplicacion:*:ambiente:*"


def valores_semilla(db_repo):
    """{ 'ASISTENCIA.CLAVE': valor } desde las filas ('ASISTENCIA', 'CLAVE', 'valor', ...) de 03_parametro.sql."""
    ruta = os.path.join(db_repo, "schema", "seed", "03_parametro.sql")
    with open(ruta, encoding="utf-8-sig") as f:
        texto = f.read()
    filas = re.findall(r"\(\s*'" + GRUPO + r"'\s*,\s*'([A-Z_]+)'\s*,\s*N?'([^']*)'", texto)
    valores = {f"{GRUPO}.{c}": v for c, v in filas if c in CLAVES}
    faltan = [c for c in CLAVES if f"{GRUPO}.{c}" not in valores]
    if faltan:
        raise ValueError(f"03_parametro.sql no trae {', '.join(faltan)}")
    valores.update(valores_archivo(db_repo))
    valores.update(valores_extras(db_repo))
    return valores


def valores_archivo(db_repo):
    """{ 'ARCHIVO.CLAVE': valor } de la semilla 89 (o los valores por defecto si el archivo no esta)."""
    por_defecto = {f"{GRUPO_ARCHIVO}.{c}": v for c, v in CLAVES_ARCHIVO.items()}
    ruta = os.path.join(db_repo, "schema", "seed", SEMILLA_ARCHIVO)
    if not os.path.isfile(ruta):
        return por_defecto
    with open(ruta, encoding="utf-8-sig") as f:
        texto = f.read()
    filas = re.findall(r"\(\s*'" + GRUPO_ARCHIVO + r"'\s*,\s*'([A-Z_]+)'\s*,\s*N?'([^']*)'", texto)
    valores = {f"{GRUPO_ARCHIVO}.{c}": v for c, v in filas if c in CLAVES_ARCHIVO}
    por_defecto.update(valores)
    return por_defecto


def valores_extras(db_repo):
    """{ 'GRUPO.CLAVE': valor } de EXTRAS: el valor de las semillas de la BD si alguna lo trae; si no, el valor por defecto."""
    valores = dict(EXTRAS)
    carpeta = os.path.join(db_repo, "schema", "seed")
    textos = []
    archivos = sorted(os.listdir(carpeta)) if os.path.isdir(carpeta) else []
    for nombre in archivos:
        if nombre.endswith(".sql"):
            with open(os.path.join(carpeta, nombre), encoding="utf-8-sig") as f:
                textos.append(f.read())
    texto = "\n".join(textos)
    for nombre in EXTRAS:
        grupo, clave = nombre.split(".", 1)
        fila = re.search(r"\(\s*'" + grupo + r"'\s*,\s*'" + clave + r"'\s*,\s*N?'([^']*)'", texto)
        if fila:
            valores[nombre] = fila.group(1)
    return valores


def catalogo_disponible():
    try:
        with urllib.request.urlopen("http://localhost:8081/actuator/health", timeout=8) as r:
            return r.status == 200
    except (urllib.error.URLError, OSError):
        return False


def por_nombre(lista, nombre, campo="nombre"):
    return next((x for x in lista if (x.get(campo) or "").strip().lower() == nombre.strip().lower()), None)


def limpiar_cache():
    claves = subprocess.run(["docker", "exec", REDIS, "redis-cli", "--scan", "--pattern", PATRON_CACHE],
                            capture_output=True, text=True, check=False)
    if claves.returncode != 0:
        print(f"  ?? no se pudo leer la cache de {REDIS}; borre a mano las claves {PATRON_CACHE}.")
        return
    lista = [c for c in claves.stdout.split() if c]
    for clave in lista:
        subprocess.run(["docker", "exec", REDIS, "redis-cli", "DEL", clave], capture_output=True, check=False)
    print(f"  cache: {len(lista)} clave(s) de consulta M2M borrada(s) en {REDIS}.")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--backend-repo", required=True)
    ap.add_argument("--db-repo", required=True)
    ap.add_argument("--ambiente", default="Desarrollo")
    ap.add_argument("--funcionalidad", default="Parametros de negocio")
    ap.add_argument("--simular", action="store_true")
    ap.add_argument("--actualizar", action="store_true", help="actualiza los metadatos cuyo valor difiere de la semilla")
    ap.add_argument("--limpiar-cache", action="store_true")
    a = ap.parse_args()

    deseados = valores_semilla(a.db_repo)
    if not catalogo_disponible():
        print("catalogo-parametros: el Catalogo (localhost:8081) no responde; levante el escenario 'parametros' y repita.")
        return 2

    sys.path.insert(0, os.path.join(a.backend_repo, "infra", "security-baseline", "scripts"))
    import lab_pdp as L

    env = L.read_env()
    opener, jar, st, _, _ = L.bff_session(env, "lab-pdp-admin", "LAB_USER_LAB_PDP_ADMIN_PASSWORD")
    if st != 200:
        print(f"catalogo-parametros: no se pudo abrir la sesion de lab-pdp-admin (HTTP {st}).")
        return 1

    def llamar(metodo, ruta, cuerpo=None):
        s, _, raw = L.http(opener, metodo, BASE + ruta, cuerpo, headers=L.xsrf_headers(jar))
        try:
            return s, json.loads(raw or b"{}")
        except ValueError:
            return s, {}

    s, b = llamar("GET", "/aplicaciones")
    app = next((x for x in b.get("aplicaciones", []) if x.get("nombre") == APLICACION), None)
    if s != 200 or not app:
        print(f"catalogo-parametros: la aplicacion {APLICACION} no existe en el Catalogo (HTTP {s}).")
        return 1
    admin = f"/aplicaciones/{app['id']}/administracion"

    def leer():
        st_, b_ = llamar("GET", admin)
        if st_ != 200:
            raise RuntimeError(f"no se pudo leer la administracion de {APLICACION} (HTTP {st_})")
        return b_["catalogo"]

    cat = leer()
    amb = por_nombre(cat["ambientes"], a.ambiente)
    if not amb:
        print(f"catalogo-parametros: el ambiente {a.ambiente} no existe.")
        return 1
    ref = por_nombre(cat["parametros"], REFERENCIA)
    ref_meta = next((m for m in cat["metadatos"] if ref and m["idParametro"] == ref["id"] and m["idAmbiente"] == amb["id"]), None)
    funcionalidad = por_nombre(cat.get("funcionalidades", []), a.funcionalidad)
    id_funcionalidad = funcionalidad["id"] if funcionalidad else (ref or {}).get("idFuncionalidad")
    id_tipo_parametro = (ref or {}).get("idTipoParametro")
    tipo_alfa = next((t for t in cat.get("tiposMetadato", []) if "alfanum" in (t.get("tipo") or t.get("nombre") or "").lower()), None)
    id_tipo_metadato = tipo_alfa["id"] if tipo_alfa else (ref_meta or {}).get("idTipoMetadato")
    estado_activo = next((e for e in cat.get("estadosMetadatoAmbiente", [])
                          if (e.get("nombre") or e.get("estado") or "").strip().lower() == "activo"), None)
    if not (id_funcionalidad and id_tipo_parametro and id_tipo_metadato and estado_activo):
        print("catalogo-parametros: faltan funcionalidad, tipo de parametro, tipo de metadato o estado Activo en el Catalogo;"
              f" revise --funcionalidad o que exista {REFERENCIA}.")
        return 1

    cambios = errores = 0
    for nombre, valor in sorted(deseados.items()):
        p = por_nombre(cat["parametros"], nombre)
        if p is None:
            if a.simular:
                print(f"  -> {nombre}: se crearia el parametro, su asociacion a {a.ambiente} y el metadato {valor!r} (simulacion).")
                cambios += 1
                continue
            s, r = llamar("POST", "/parametros", {"nombre": nombre, "activo": True, "idFuncionalidad": id_funcionalidad,
                                                          "idTipoParametro": id_tipo_parametro})
            if s not in (200, 201):
                print(f"  XX {nombre}: crear parametro HTTP {s}")
                errores += 1
                continue
            cambios += 1
            cat = leer()
            p = por_nombre(cat["parametros"], nombre)
            print(f"  OK {nombre}: parametro creado")
        asociado = any(m["idParametro"] == p["id"] and m["idAmbiente"] == amb["id"] for m in cat["metadatosAmbiente"])
        if not asociado:
            if a.simular:
                print(f"  -> {nombre}: se asociaria a {a.ambiente} (simulacion).")
                cambios += 1
            else:
                s, r = llamar("POST", "/metadatos-ambiente", {"idParametro": p["id"], "idAmbiente": amb["id"],
                                                                      "idEstadoMetadatoAmbiente": estado_activo["id"]})
                ok = s in (200, 201)
                print(f"  {'OK' if ok else 'XX'} {nombre}: asociacion a {a.ambiente} HTTP {s}")
                cambios += 1 if ok else 0
                errores += 0 if ok else 1
        meta = next((m for m in cat["metadatos"] if m["idParametro"] == p["id"] and m["idAmbiente"] == amb["id"]), None)
        if meta is None:
            if a.simular:
                print(f"  -> {nombre}: se crearia el metadato {valor!r} (simulacion).")
                cambios += 1
                continue
            s, r = llamar("POST", "/metadatos", {"idParametro": p["id"], "idTipoMetadato": id_tipo_metadato,
                                                         "idAmbiente": amb["id"], "valor": valor})
            ok = s in (200, 201)
            print(f"  {'OK' if ok else 'XX'} {nombre}: metadato {valor!r} HTTP {s}")
            cambios += 1 if ok else 0
            errores += 0 if ok else 1
        elif str(meta["valor"]) == valor:
            print(f"  == {nombre}: ya sembrado con {valor!r}.")
        elif not a.actualizar:
            print(f"  != {nombre}: el Catalogo tiene {meta['valor']!r} y la semilla {valor!r}; no se toca (use --actualizar).")
        elif a.simular:
            print(f"  -> {nombre}: se actualizaria a {valor!r} (simulacion).")
            cambios += 1
        else:
            s, r = llamar("PUT", f"/metadatos/{meta['id']}", {"idParametro": p["id"], "idTipoMetadato": meta["idTipoMetadato"],
                                                                      "idAmbiente": amb["id"], "valor": valor})
            ok = s == 200
            print(f"  {'OK' if ok else 'XX'} {nombre}: metadato actualizado a {valor!r} HTTP {s}")
            cambios += 1 if ok else 0
            errores += 0 if ok else 1

    if cambios and a.limpiar_cache and not a.simular:
        limpiar_cache()
    elif cambios and not a.simular:
        print(f"  aviso: si la consulta M2M no muestra los parametros, borre en {REDIS} las claves {PATRON_CACHE} (--limpiar-cache).")
    print(f"catalogo-parametros: {len(deseados)} parametro(s) {GRUPO}/{GRUPO_ARCHIVO}/PERIODO/TOMA_ASISTENCIA/REGISTRO/VERIFICACION_CORREO/TIEMPO, {cambios} cambio(s){' simulados' if a.simular else ''},"
          f" {errores} con error.")
    return 1 if errores else 0


if __name__ == "__main__":
    sys.exit(main())
