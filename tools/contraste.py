#!/usr/bin/env python3
"""Contrastes del repaso con el cartucho ejecutado (tools/tetris_run.py): lo que se afirma leyendo el codigo,
comprobado corriendolo. Las teclas van al PPI como en el MSX (fila 8 bit 0 el espacio; un bit a 0 es pulsado).

Uso:  contraste.py sonido    con el espacio pulsado al encender, la presentacion abre la prueba de sonido (AAE2);
                             sin el, no
      contraste.py demo      se juega una partida en el nivel 0 (espacio en todo: elegir y dejar caer) hasta
                             perder; el guion de la demostracion del nivel 0 (B94A) pasa a ser esa partida, y la
                             demostracion siguiente la juega
      contraste.py cobertura [salida]   la partida de `demo` y mas cuadros; guarda los pc ejecutados
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from tetris_run import Tetris  # noqa: E402


def pulsa(g, fila, bit, si):
    if si:
        g.maq.teclado[fila] &= ~(1 << bit) & 0xFF
    else:
        g.maq.teclado[fila] |= 1 << bit


def ram(g, a, n):
    return bytes(g.mem[a:a + n]) if a >= 0x4000 else bytes(g.ram0[a:a + n])


def guion(g, a=0xB94A):
    return ram(g, a, 500).split(b"\0")[0].decode("latin1")


def sonido():
    out = {}
    for con in (False, True):
        g = Tetris()
        g.arranca()
        pulsa(g, 8, 0, con)
        g.cuadros(5)                     # prog:801D lee el teclado en la puesta en marcha
        pulsa(g, 8, 0, False)
        g.cuadros(1500)
        vistos = {p for _b, p in g.ejecutado}
        out[con] = (g.mem[0xD3FA], 0xAAE2 in vistos)
        print("espacio al encender: %-5s  D3FA = %d  prueba de sonido (AAE2) ejecutada: %s" % (con, *out[con]))
    return out


def juega(g, tope=60000):
    """Desde la presentacion: espacio a golpes (cada 8 cuadros) hasta que la partida acaba (main vuelve a la
    presentacion: estado D2AC = 0 tras haber sido 1)."""
    visto_jugar = False
    for k in range(tope):
        pulsa(g, 8, 0, (k // 8) % 2 == 0)
        g.cuadros(1)
        estado = g.mem[0xD2AC] | g.mem[0xD2AD] << 8
        if estado == 1:
            visto_jugar = True
        if visto_jugar and g.mem[0xD2AC] == 0 and g.mem[0xD2AD] == 0:
            pulsa(g, 8, 0, False)
            return k
    raise RuntimeError("la partida no acaba en %d cuadros" % tope)


def demo():
    g = Tetris()
    g.arranca()
    g.cuadros(600)
    antes = guion(g)
    k = juega(g)
    despues = guion(g)
    print("cuadros jugando: %d" % k)
    print("guion del nivel 0 antes  (%3d): %s..." % (len(antes), antes[:60]))
    print("guion del nivel 0 despues(%3d): %s..." % (len(despues), despues[:60]))
    # juega() vuelve en la presentacion (la tabla de records ya ha tenido su tecla); sin tocar nada llega la
    # demostracion (CE5A con el guion del nivel jugado, el 0): se mira que lee la cadena nueva
    lee = set()
    for _ in range(15000):
        g.cuadros(1)
        p = g.mem[0xD326] | g.mem[0xD327] << 8
        if 0xB94A <= p < 0xBB3E:
            lee.add(p)
    print("la demostracion lee el guion del nivel 0: %d posiciones (de 0x%04X a 0x%04X)" % (
        len(lee), min(lee) if lee else 0, max(lee) if lee else 0))
    return antes, despues, lee, g


def cobertura(salida=None):
    antes, despues, lee, g = demo()
    g.cuadros(3000)
    ej = sorted({(str(b), p) for b, p in g.ejecutado})
    if salida:
        json.dump(dict(ejecutado=ej), open(salida, "w"))
    print("instrucciones distintas ejecutadas: %d" % len(ej))
    return g


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "sonido":
        sonido()
    elif len(sys.argv) > 1 and sys.argv[1] == "demo":
        demo()
    elif len(sys.argv) > 1 and sys.argv[1] == "cobertura":
        cobertura(sys.argv[2] if len(sys.argv) > 2 else None)
    else:
        sys.exit(__doc__)
