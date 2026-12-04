"""Lo que tiene que seguir siendo verdad del desensamblado: la ROM, los listados, las tablas del juego y el motor."""
import hashlib
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
import canciones as K  # noqa: E402

SHA = "9b450715a901ffb1e4d50087e08bc0b824a4a34621285188fdd03c32f573eced"
ROM = open(os.path.join(RAIZ, "tetris.rom"), "rb").read()
PROG = ROM[0x100:0x6000]


def w(a):
    return PROG[a - 0x8000] | PROG[a - 0x8000 + 1] << 8


def py(*args):
    return subprocess.run([sys.executable] + list(args), cwd=RAIZ, capture_output=True, text=True)


class Rom(unittest.TestCase):
    def test_sha(self):
        self.assertEqual(hashlib.sha256(ROM).hexdigest(), SHA)

    def test_modulos_cubren_la_rom(self):
        tramos = sorted((C.MODULOS[m][0], C.MODULOS[m][1]) for m in C.ORDEN)
        pos = 0
        for a, n in tramos:
            self.assertEqual(a, pos)
            pos = a + n
        self.assertEqual(pos, len(ROM))

    def test_reensamblada(self):
        ruta = os.path.join(RAIZ, "work", "reensamblada.rom")
        self.assertTrue(os.path.exists(ruta), "falta make verify")
        self.assertEqual(hashlib.sha256(open(ruta, "rb").read()).hexdigest(), SHA)

    def test_ni_un_byte_sin_explicar(self):
        r = py("tools/presupuesto.py")
        self.assertIn("TOTAL sin explicar: 0 bytes", r.stdout)

    def test_densidad_y_flojas(self):
        for m in C.CODIGO:
            r = py("tools/densidad.py", "src/tetris_%s.asm" % m)
            pct = float(re.search(r"([\d.]+) %\s*$", r.stdout.strip()).group(1))
            self.assertGreaterEqual(pct, 40.0, m)
            mm = re.search(r"(\d+) rutinas por debajo del 10 %", r.stdout)
            self.assertEqual(int(mm.group(1)) if mm else 0, 0, m)

    def test_nombres_unicos(self):
        r = py("tools/anota.py")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)


class Juego(unittest.TestCase):
    def test_piezas(self):
        ptr = [w(0xB912 + 2 * i) for i in range(28)]
        for i, p in enumerate(ptr):
            g = PROG[p - 0x8000:p - 0x8000 + 16]
            self.assertEqual(sum(1 for x in g if x), 4, "pieza %d giro %d" % (i // 4, i % 4))
        self.assertEqual(len(set(ptr[0:4])), 1)            # O: un solo dibujo
        self.assertEqual(len(set(ptr[4:16])), 6)           # I, S, Z: dos cada una
        self.assertEqual(len(set(ptr[16:28])), 12)         # L, J, T: cuatro
        self.assertEqual(len(set(ptr)), 19)

    def test_tablas_por_nivel_y_ronda(self):
        self.assertEqual([w(0xB7A6 + 2 * i) for i in range(6)], [0, 3, 6, 8, 10, 12])
        self.assertEqual([w(0xB7BA + 2 * i) for i in range(10)], [1000, 900, 800, 700, 600, 500, 400, 300, 200, 150])
        self.assertEqual([w(0xB7CE + 2 * i) for i in range(10)], [25] * 10)

    def test_puntos(self):
        t = PROG[0xA64E - 0x8000:0xA6B2 - 0x8000].decode("latin1")
        for x in ("SINGLE    40", "DOUBLE   100", "TRIPLE   300", "TETRIS  1200", "DROPS"):
            self.assertIn(x, t)

    def test_records_por_defecto(self):
        nombres = [PROG[w(0xB57E + 2 * i) - 0x8000:][:9].decode() for i in range(10)]
        self.assertEqual(nombres[0], "HASEGAWA ")
        self.assertEqual(nombres[-1], "MIKHAIL  ")
        puntos = []
        for r in range(10):
            cif = [w(0xB5FC + 2 * (11 * r + k)) for k in range(11)]
            puntos.append(int("".join(map(str, cif))))
        self.assertEqual(puntos, [100000 - 10000 * i for i in range(10)])

    def test_guiones_de_demostracion(self):
        g0 = PROG[0xB94A - 0x8000:0xBB3E - 0x8000].split(b"\0")[0].decode()
        g1 = PROG[0xBB3E - 0x8000:0xBD32 - 0x8000].split(b"\0")[0].decode()
        self.assertTrue(g0.startswith("00N") and g0.endswith("X"))
        self.assertTrue(g1.startswith("50"))
        cab = g1[2:g1.index("N")]
        self.assertEqual(len(cab), 12 * 10)               # nivel 5: 12 filas de basura de 10 casillas
        self.assertTrue(set(g0[3:-1]) <= set("0123456789LRTDS+"))

    def test_creditos(self):
        t = PROG.decode("latin1")
        for x in ("TOMOKAZU.HASEGAWA", "BOB.RUTHERFORD", "GOBLIN SOUND", "HANS.JANSSEN", "ALEXEY PAZHITNOV"):
            self.assertIn(x, t)


class Musica(unittest.TestCase):
    def test_canciones_y_sin_orden_ff(self):
        for n in range(7):
            b, orig, L, pistas = K.lee(ROM, n)
            self.assertEqual(L.ff, [], "cancion %d" % n)
            self.assertEqual(len(pistas["PSG"]), 3)
            self.assertGreaterEqual(len(pistas["FM"]), 8)

    def test_firmas_opll(self):
        p3 = ROM[0x6000:0x8000]
        self.assertIn(b"APRLOPLL", p3)
        self.assertIn(b"PAC2OPLL", p3)


class Emulador(unittest.TestCase):
    def test_arranca_hasta_la_presentacion(self):
        from tetris_run import Tetris
        g = Tetris()
        g.arranca()
        g.cuadros(300)
        self.assertTrue(g.ram_en_0)                         # la RAM con el motor en la pagina 0
        self.assertEqual(g.vdp.r[0], 0x0A)                  # SCREEN 7
        self.assertIn(("r0", 0x1003), g.ejecutado)          # el motor corre cada cuadro


if __name__ == "__main__":
    unittest.main()
