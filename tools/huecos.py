#!/usr/bin/env python3
"""Los huecos sin trazar de un modulo y cuanto parecen codigo: llamadas a rutinas conocidas (entradas trazadas)
y `ret` dentro. Herramienta de mano para buscar codigo que el trazado no alcanza.

Uso:  huecos.py <modulo> [minimo]
"""
import json
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402


def main(m, minimo=8):
    minimo = int(minimo)
    j = json.load(open(os.path.join(RAIZ, "work", "%s.trace.json" % m)))
    org = C.MODULOS[m][2]
    d = open(os.path.join(RAIZ, "work", "%s.bin" % m), "rb").read()
    conocidas = set(j["entries"])
    for k, a, z in j["blocks"]:
        if k != "d" or z - a < minimo:
            continue
        calls = [a + i for i in range(z - a - 2) if d[a - org + i] in (0xCD, 0xC3)
                 and (d[a - org + i + 1] | d[a - org + i + 2] << 8) in conocidas]
        rets = sum(1 for i in range(a - org, z - org) if d[i] == 0xC9)
        print("%04X-%04X %5d  llamadas %3d  ret %3d  %s" % (a, z, z - a, len(calls), rets,
                                                          " ".join("%04X" % c for c in calls[:6])))


if __name__ == "__main__":
    main(*sys.argv[1:3])
