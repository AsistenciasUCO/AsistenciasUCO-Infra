"""Pruebas del catalogo completo (python -m unittest test_build_catalogo_completo)."""
import importlib.util
import os
import re
import tempfile
import unittest
import zipfile

AQUI = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location("bcc", os.path.join(AQUI, "build-catalogo-completo.py"))
bcc = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(bcc)
PLANTILLA = bcc.DEFAULTS["template"]
VERSIONADO = os.path.join(bcc.DEFAULTS["salida"], "catalogo-textos.psv")


def fila(canonico="ACT_001", remoto="ACT001", categoria="Confirmación", origen="BACKEND", contenido="Texto de prueba."):
    return (origen, canonico, remoto, "Funcional", categoria, f"{canonico} - titulo", contenido)


class ValidarTest(unittest.TestCase):
    def test_catalogo_minimo_valido(self):
        self.assertEqual(bcc.validar([fila()]), [])

    def test_act_001_debe_ser_confirmacion(self):
        errores = bcc.validar([fila(categoria="Error")])
        self.assertTrue(any("ACT_001" in e and "Confirmación" in e for e in errores), errores)

    def test_act_001_no_puede_faltar(self):
        self.assertTrue(any("falta" in e for e in bcc.validar([fila("UI_X", "UI001", "Información", "UI")])))

    def test_codigo_remoto_repetido_entre_origenes(self):
        errores = bcc.validar([fila(), fila("UI_X", "ACT001", "Información", "UI")])
        self.assertTrue(any("repetido" in e for e in errores), errores)

    def test_codigo_remoto_invalido_y_contenido_corto(self):
        errores = bcc.validar([fila(), fila("X_1", "X_1", contenido="Fin")])
        self.assertTrue(any("1 a 10" in e for e in errores) and any("contenido" in e for e in errores), errores)


class PartirTest(unittest.TestCase):
    def test_parte_en_bloques_de_500_sin_perder_filas(self):
        partes = bcc.partir(list(range(782)), 500)
        self.assertEqual([len(p) for p in partes], [500, 282])


class EscribirTest(unittest.TestCase):
    def test_la_plantilla_conserva_solo_encabezados_y_las_partes_traen_sus_filas(self):
        filas = [fila()] + [fila(f"UI_{i}", f"UI{i:03d}", "Información", "UI") for i in range(1, 4)]
        with tempfile.TemporaryDirectory() as tmp:
            bcc.escribir(bcc.partir(filas, 3), PLANTILLA, tmp, "00000000-0000-0000-0000-000000000001")
            for n, esperadas in ((1, 3), (2, 1)):
                z = zipfile.ZipFile(os.path.join(tmp, f"catalogo-textos-parte{n}.xlsx"))
                hoja = z.read("xl/worksheets/sheet1.xml").decode()
                self.assertEqual(len(re.findall(r"<row ", hoja)), esperadas + 1)
                self.assertIn("00000000-0000-0000-0000-000000000001", z.read("xl/sharedStrings.xml").decode())


class VersionadoTest(unittest.TestCase):
    def test_el_catalogo_versionado_respeta_las_reglas(self):
        filas = [tuple(l.rstrip("\n").split("|")[:7]) for l in open(VERSIONADO, encoding="utf-8") if not l.startswith("#")]
        self.assertEqual(bcc.validar(filas), [])
        partes = [l.rstrip("\n").rsplit("|", 1)[1] for l in open(VERSIONADO, encoding="utf-8") if not l.startswith("#")]
        for parte in set(partes):
            self.assertLessEqual(partes.count(parte), bcc.MAX_FILAS)
            self.assertTrue(os.path.exists(os.path.join(bcc.DEFAULTS["salida"], f"catalogo-textos-parte{parte}.xlsx")))


if __name__ == "__main__":
    unittest.main()
