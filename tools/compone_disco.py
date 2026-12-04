#!/usr/bin/env python3
"""Las notas de cada modulo del disco, por orden de mando:

1. src/disco/<m>.mano: lo escrito a mano.
2. Las C a mano de la otra copia de la misma rutina: la biblioteca esta dos veces (en el cargador y en el programa;
   work/disco/pares.json dice donde, por la rutina del cartucho de la que son copia). Pasan a la misma distancia
   del principio de la rutina.
3. src/disco/<m>.rom: las del cartucho (tools/notas_disco.py).
4. src/disco/<m>.auto: las automaticas (tools/anota_disco.py).
En cada paso, solo donde no hay ya una nota de esa clase en esa direccion. Escribe src/disco/<m>.notes.
"""
import json
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import disco_modulos as DM  # noqa: E402

D = os.path.join(RAIZ, "src", "disco")


def lineas(ruta):
    if not os.path.exists(ruta):
        return []
    return [ln.rstrip("\n") for ln in open(ruta, encoding="utf-8") if ln.strip() and not ln.startswith("#")]


def clave(ln):
    p = ln.split(None, 2)
    if len(p) >= 2 and p[0] in ("L", "C", "D", "F"):
        try:
            return p[0], int(p[1], 16)
        except ValueError:
            return None
    return None


def copias():
    """[(modulo A, inicio A, modulo B, inicio B, largo)]: las parejas de copias de una misma rutina."""
    ruta = os.path.join(RAIZ, "work", "disco", "pares.json")
    if not os.path.exists(ruta):
        return []
    out = []
    for v in json.load(open(ruta)).values():
        if v.get("dd") is None:
            continue
        for c in v.get("copias", []):
            cm, cd = c.split(":")
            out.append((v["disco"], v["dd"], cm, int(cd, 16), v["fin"] - v["a"]))
    return out


def main():
    mano = {m: lineas(os.path.join(D, m + ".mano")) for m in DM.MODULOS}
    cruzadas = {m: [] for m in DM.MODULOS}
    for ma, a, mb, b, n in copias():
        for (m1, x1, m2, x2) in ((ma, a, mb, b), (mb, b, ma, a)):
            for ln in mano[m1]:
                k = clave(ln)
                if k and k[0] == "C" and x1 <= k[1] < x1 + n:
                    texto = ln.split(None, 2)[2] if len(ln.split(None, 2)) > 2 else ""
                    cruzadas[m2].append("C 0x%04X %s" % (x2 + k[1] - x1, texto))
    for m in DM.MODULOS:
        out = list(mano[m])
        for extra in (cruzadas[m], lineas(os.path.join(D, m + ".rom")), lineas(os.path.join(D, m + ".auto"))):
            ya = {clave(ln) for ln in out} - {None}
            out += [ln for ln in extra if clave(ln) not in ya]
        open(os.path.join(D, m + ".notes"), "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
        print("%-9s %4d a mano + %4d de la otra copia + %4d del cartucho y automaticos" % (
            m, len(mano[m]), len(cruzadas[m]), len(out) - len(mano[m]) - len(cruzadas[m])))


if __name__ == "__main__":
    main()
