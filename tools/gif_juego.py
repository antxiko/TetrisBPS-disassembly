#!/usr/bin/env python3
"""GIF del cartucho corriendo en nuestro emulador (tools/tetris_run.py) al ritmo del MSX: los cuadros por ciclos
del Z80 (262 lineas de 228 ciclos, 60 Hz) para que las esperas ocupadas del programa (prog:C866, 93BB) duren lo
que duran en la maquina. Una foto cada 2 cuadros (30 por segundo).

Uso:  gif_juego.py demo <salida.gif> [cuadros]      la demostracion del arranque (el guion 0 de la ROM)
      gif_juego.py demo1 <salida.gif> [cuadros]     la del guion 1 (nivel 5), forzada (HL = BB3E en CE5A)
      gif_juego.py presentacion <salida.gif> [cuadros]
      gif_juego.py marca <cuadros>                  en que cuadro empieza cada cosa (para cotejar con openMSX)
"""
import os
import sys
from PIL import Image  # noqa: E402

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from tetris_run import Tetris  # noqa: E402

PASO = 2


def maquina():
    g = Tetris()
    g.apunta = False
    g.ciclos_reales = True
    g.vdp.tiempos = True                 # las ordenes del VDP tardan (S#2 CE puesto mientras)
    g.arranca()
    return g


def hasta(g, pc, tope=40000):
    """Cuadros hasta que el programa pasa por pc (mirado en cada instruccion, con un gancho en paso)."""
    visto = {"si": False}
    paso0 = g.paso

    def paso():
        if g.pc == pc:
            visto["si"] = True
        paso0()
    g.paso = paso
    n = 0
    while not visto["si"] and n < tope:
        g.cuadros(1)
        n += 1
    g.paso = paso0
    return g.cuadro


def graba(g, salida, cuadros):
    fotos = []
    for k in range(cuadros):
        g.cuadros(1)
        if k % PASO == 0:
            # a doble alto, como en la tele: en SCREEN 7 un punto es la mitad de ancho que de alto
            fotos.append(g.foto7().resize((512, 424), Image.NEAREST).convert("P", palette=0, colors=256))
    fotos[0].save(salida, save_all=True, append_images=fotos[1:], duration=1000 * PASO // 60, loop=0,
                  optimize=False)
    print(salida, len(fotos), "fotos")


def main(argv):
    if argv[1] == "marca":
        g = maquina()
        for nombre, pc in (("presentacion", 0xD3FD), ("titulo", 0xD4C0), ("demostracion", 0xCE5A)):
            print(nombre, hasta(g, pc, int(argv[2])))
        return
    g = maquina()
    n = int(argv[3]) if len(argv) > 3 else 1800
    if argv[1] == "demo":
        hasta(g, 0xCE5A)
    elif argv[1] == "demo1":
        # el guion 1 (nivel 5, con basura) lo elige el azar (prog:BDAD); aqui se fuerza: HL = BB3E al entrar en CE5A
        paso0 = g.paso

        def paso():
            if g.pc == 0xCE5A:
                g.h, g.l = 0xBB, 0x3E
            paso0()
        g.paso = paso
        hasta(g, 0xCE5A)
    else:
        hasta(g, 0xD4C0)
    graba(g, argv[2], n)


if __name__ == "__main__":
    main(sys.argv)
