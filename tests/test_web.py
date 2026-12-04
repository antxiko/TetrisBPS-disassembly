"""Lo que tiene que cumplir la web (docs/): las cifras de la portada son las del listado, las dos lenguas tienen las
mismas paginas, todo lo que enlazan existe, no se nombra otro juego de la serie (la Konami Game Collection solo en
Curiosidades, donde la firma comun ES el contenido) y estan todas las musicas, los GIF y los dibujos."""
import glob
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(RAIZ, "docs")
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import contenido_web as C  # noqa: E402

OTROS_JUEGOS = (
    "Tennis", "Pitfall", "Temptations", "Stardust", "Ale Hop", "Colt 36", "Antarctic", "Athletic Land",
    "Monkey Academy", "F-1 Spirit", "Pippols", "Time Pilot", "Frogger", "Super Cobra", "Billiards", "Mahjong",
    "Hyper Rally", "Nemesis", "Demonia", "Cabbage", "Hole in One", "Casio World Open", "3D Golf", "Konami's Baseball",
    "Yie Ar Kung-Fu", "King's Valley", "Sky Jaguar", "Mopi Ranger", "War in Middle Earth", "Ping Pong", "Road Fighter",
    "Hyper Sports", "Hyper Olympic", "Goonies", "Knightmare", "Twin Bee", "Circus Charlie", "Comic Bakery",
    "Magical Tree", "King Kong", "Vampire Killer", "Q*bert", "Quarth", "Metal Gear", "Space Manbow", "Salamander",
    "Parodius", "Usas", "Galious", "Goemon", "Hinotori", "Shalom", "Rastan", "Dunk Shot", "Pennant", "Game Master",
    "Synthesizer", "Gryzor", "Majutsushi", "Pooyan", "Malaya", "Bosconian", "Alcazar", "Higemaru", "Golvellius",
    "Snatcher", "Lupin", "Elevator Action", "Pony Canyon", "Quinpl", "Nyancle", "Mutan Zone", "Nuclear Bowls",
)
KGC_PERMITIDO = ("CURIOSITIES.md", "CURIOSIDADES.md", "CARTRIDGE-AND-DISK.md", "CARTUCHO-Y-DISCO.md")
MODULOS_CODIGO = ("arranque", "prog", "p03")


def lee(ruta):
    return open(ruta, encoding="utf-8").read()


def paginas():
    return glob.glob(os.path.join(DOCS, "*.md")) + glob.glob(os.path.join(DOCS, "es", "*.md"))


class TestWeb(unittest.TestCase):
    def test_las_cifras_de_la_portada_son_las_del_listado(self):
        n = c = etiquetas = codigo = 0
        for m in MODULOS_CODIGO:
            for ln in open(os.path.join(RAIZ, "src", "tetris_%s.asm" % m), encoding="utf-8"):
                if re.match(r"^[A-Za-z_][A-Za-z_0-9]*:", ln):
                    etiquetas += 1
                r = re.match(r"^\t[a-z].*;([0-9a-f]{4})(.*)$", ln)
                if r and not ln.startswith("\tdef"):
                    n += 1
                    c += ";" in r.group(2)
            t = json.load(open(os.path.join(RAIZ, "work", "%s.trace.json" % m)))
            codigo += sum(b - a for k, a, b in t["blocks"] if k == "c")
        self.assertEqual(etiquetas, C.RUTINAS)
        self.assertEqual(codigo, C.CODIGO)
        self.assertEqual(C.CODIGO + C.DATOS, 131072)
        self.assertAlmostEqual(100.0 * c / n, 100.0 * C.COMENTARIOS / C.INSTRUCCIONES, delta=0.5)

    def test_las_dos_lenguas_tienen_las_mismas_paginas(self):
        en = sorted(os.path.basename(p) for p in glob.glob(os.path.join(DOCS, "*.md")))
        es = sorted(os.path.basename(p) for p in glob.glob(os.path.join(DOCS, "es", "*.md")))
        self.assertEqual(len(en), len(es))
        self.assertEqual(len(en), sum(len(b) for b in C.PAGINAS))

    def test_lo_enlazado_existe(self):
        for p in paginas():
            base = os.path.dirname(p)
            for m in re.finditer(r"\]\(([^)#]+)\)", lee(p)):
                u = m.group(1)
                if u.startswith("http") or u.endswith(".html"):
                    continue
                self.assertTrue(os.path.exists(os.path.normpath(os.path.join(base, u))), "%s -> %s" % (p, u))

    def test_no_se_nombra_otro_juego_de_la_serie(self):
        for p in paginas() + [os.path.join(RAIZ, f) for f in ("README.md", "README.es.md", "LICENSE",
                                                              "AVISO-LEGAL.md", "LEGAL-NOTICE.md")]:
            t = lee(p)
            for j in OTROS_JUEGOS:
                self.assertNotIn(j, t, "%s nombra a %s" % (p, j))
            if os.path.basename(p) not in KGC_PERMITIDO:
                self.assertNotIn("Konami", t, p)
            else:
                self.assertIn("HPR-0006", t, p)

    def test_las_musicas_estan(self):
        for n in range(1, 8):
            for clase in ("fm", "psg"):
                self.assertTrue(os.path.exists(os.path.join(DOCS, "musica", "%s_%d.mp3" % (clase, n))))

    def test_los_gif(self):
        for g in ("presentacion", "demostracion", "demostracion_nivel5"):
            self.assertTrue(os.path.exists(os.path.join(DOCS, "imagenes", g + ".gif")), g)

    def test_todos_los_dibujos_en_la_pagina(self):
        nombres = ["pantalla_presentacion", "pantalla_eleccion", "pantalla_partida", "pantalla_final_ronda",
                   "letrero", "bloques_x3", "letras_tele"]
        for p in (os.path.join(DOCS, "THE-GRAPHICS.md"), os.path.join(DOCS, "es", "LOS-GRAFICOS.md")):
            t = lee(p)
            for nom in nombres:
                self.assertIn("imagenes/%s" % nom, t, nom)

    def test_la_pagina_del_disco(self):
        for p in (os.path.join(DOCS, "CARTRIDGE-AND-DISK.md"), os.path.join(DOCS, "es", "CARTUCHO-Y-DISCO.md")):
            t = lee(p)
            for r in range(6):
                self.assertIn("imagenes/ronda_%d" % r, t)
            for nom in ("disco_presentacion", "disco_eleccion", "disco_bps"):
                self.assertIn("imagenes/%s" % nom, t)


if __name__ == "__main__":
    unittest.main()
