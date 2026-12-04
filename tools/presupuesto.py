#!/usr/bin/env python3
"""Ni un byte sin explicar: cada byte de cada banco es codigo (del trazado) o esta dentro de un rango de datos con
nombre y descripcion (directiva D de src/bN.notes). Lista lo que no.

Uso:  presupuesto.py           resumen por banco y los huecos; sale con 1 si hay alguno
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cartucho as C  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def rangos_d(b):
    out = []
    ruta = os.path.join(RAIZ, "src", "%s.notes" % b)
    for ln in open(ruta, encoding="utf-8"):
        p = ln.split(None, 4)
        if len(p) >= 4 and p[0] == "D":
            out.append((int(p[1], 0), int(p[2], 0), p[3]))
    return out


def huecos(b):
    with open(os.path.join(RAIZ, "work", "%s.trace.json" % b)) as f:
        t = json.load(f)
    ds = rangos_d(b)
    out = []
    for k, a, z in t["blocks"]:
        if k != "d":
            continue
        i = a
        while i < z:
            if any(x <= i < y for x, y, _ in ds):
                i += 1
                continue
            j = i
            while j < z and not any(x <= j < y for x, y, _ in ds):
                j += 1
            out.append((i, j))
            i = j
    return out


def main():
    total = 0
    for b in C.ORDEN:
        if not os.path.exists(os.path.join(RAIZ, "src", "%s.notes" % b)):
            open(os.path.join(RAIZ, "src", "%s.notes" % b), "a").close()
        hs = huecos(b)
        n = sum(z - a for a, z in hs)
        total += n
        print("%s: %d bytes de datos sin explicar en %d tramos" % (b, n, len(hs)))
        for a, z in hs[:40]:
            print("    %04X-%04X %d" % (a, z - 1, z - a))
    print("TOTAL sin explicar: %d bytes" % total)
    return 1 if total else 0


if __name__ == "__main__":
    sys.exit(main())
