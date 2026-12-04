#!/usr/bin/env python3
"""Anade las notas de un fichero (por defecto work/lote.txt) al final de src/bN.mano, sin tocar lo que hay.
Avisa de las direcciones que ya tenian una L o una C (no las duplica: gana la nueva y se quita la vieja).

Uso:  mete.py <banco> [fichero]
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def clave(ln):
    p = ln.split(None, 2)
    if len(p) >= 2 and p[0] in ("L", "C", "B"):
        try:
            return (p[0], int(p[1], 0))
        except ValueError:
            return None
    return None


def main(b, fich=None):
    fich = fich or os.path.join(RAIZ, "work", "lote.txt")
    ruta = os.path.join(RAIZ, "src", "b%s.mano" % b)
    viejas = open(ruta, encoding="utf-8").read().splitlines() if os.path.exists(ruta) else []
    nuevas = [ln for ln in open(fich, encoding="utf-8").read().splitlines() if ln.strip()]
    claves = {clave(ln) for ln in nuevas} - {None}
    quedan = [ln for ln in viejas if clave(ln) not in claves]
    print("b%s: %d nuevas, %d viejas sustituidas" % (b, len(nuevas), len(viejas) - len(quedan)))
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(quedan + nuevas) + "\n")


if __name__ == "__main__":
    main(*sys.argv[1:3])
