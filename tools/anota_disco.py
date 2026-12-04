#!/usr/bin/env python3
"""Lo automatico de tools/anota.py, sobre los listados del disquete:

- RUTINAS: cada `call`/`jp` a una rutina con nombre (las L de src/disco/<m>.notes de cualquier modulo del disco)
  lleva su nombre y la primera frase de lo que hace.
- VARIABLES: las de tools/variables.py, con su direccion del disco (work/disco/traduccion.json), y las que no
  tienen nombre, con su dueno (la funcion con nombre que las usa).
- MODISMOS del compilador de C y, en el motor de musica, la ficha del canal (los de tools/anota.py).

Escribe src/disco/<m>.auto (no se toca a mano). tools/compone_disco.py lo junta detras de lo demas, solo donde
no hay ya un comentario.

Uso: anota_disco.py
"""
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import anota as A  # noqa: E402
import disco_modulos as DM  # noqa: E402
from variables import VARIABLES  # noqa: E402

RE_LIN = re.compile(r"^\t(\S.*?)\t+;([0-9a-f]{4})")
D = os.path.join(RAIZ, "src", "disco")


def lineas(m):
    out = []
    for ln in open(os.path.join(D, "tetris_%s.asm" % m), encoding="utf-8"):
        r = RE_LIN.match(ln)
        if r and not r.group(1).startswith("def"):
            out.append((int(r.group(2), 16), r.group(1).strip(), None))
    return out


def notas(m):
    ruta = os.path.join(D, m + ".notes")
    return [ln.rstrip("\n") for ln in open(ruta, encoding="utf-8")] if os.path.exists(ruta) else []


def main():
    tr = {int(k, 16): int(v, 16) for k, v in
          json.load(open(os.path.join(RAIZ, "work", "disco", "traduccion.json"))).items()}
    nom = {}
    for m in DM.MODULOS:
        for ln in notas(m):
            p = ln.split(None, 3)
            if len(p) >= 3 and p[0] == "L":
                desc = p[3] if len(p) > 3 else ""
                desc = desc.replace("(copia de la de prog: sus direcciones son las de prog) ", "")
                desc = desc.replace("(cartucho) ", "")
                nom.setdefault(int(p[1], 0), (m, p[2], re.split(r"[:;]", desc)[0].strip()[:80]))
    variables = {tr[v]: t for v, t in VARIABLES.items() if v in tr}
    A.VARIABLES.clear()
    A.VARIABLES.update(variables)
    # los duenos de las variables sin nombre, en el programa del disco
    # solo dentro del tramo de una rutina emparejada con el cartucho (de su principio a su final): el codigo nuevo
    # del disco no se le atribuye a la rutina de delante
    pares = json.load(open(os.path.join(RAIZ, "work", "disco", "pares.json")))
    tramos = sorted((v["dd"], v["dd"] + v["fin"] - v["a"], k.split(":", 1)[1]) for k, v in pares.items()
                    if v.get("disco") == "prog" and v.get("dd") is not None)
    quien, arg = {}, {}
    k = 0
    for ad, ins, _c in lineas("prog"):
        while k < len(tramos) and tramos[k][1] <= ad:
            k += 1
        if k < len(tramos) and tramos[k][0] <= ad < tramos[k][1]:
            actual, desde = tramos[k][2], ad - tramos[k][0]
        else:
            actual, desde = None, 999
        desde = 1 if desde == 0 else desde
        for mr in re.finditer(r"\(0?([0-9a-f]{4})h\)", ins):
            v = int(mr.group(1), 16)
            if not (0x6000 <= v < 0xF000) or v in variables or actual is None:
                continue
            quien.setdefault(v, set()).add(actual)
            if desde <= 36 and re.match(r"ld \(0?[0-9a-f]{4}h\),(hl|de|bc)$", ins):
                arg.setdefault(v, actual)
    A.DUENOS.clear()
    for v, fs in quien.items():
        A.DUENOS[v] = ("argumento de %s" % arg[v]) if v in arg else "variable de %s" % ", ".join(sorted(fs)[:3])
    porn = {n: a for a, (_m, n, _d) in nom.items()}
    for m in DM.MODULOS:
        hechos = set()
        propias = []
        for ext in (".mano", ".rom"):
            r = os.path.join(D, m + ext)
            if os.path.exists(r):
                propias += [x.rstrip() for x in open(r, encoding="utf-8")]
        for ln in propias:
            p = ln.split(None, 2)
            if len(p) >= 2 and p[0] == "C":
                try:
                    hechos.add(int(p[1], 0))
                except ValueError:
                    pass
        lin = lineas(m)
        out = {}
        for i, (ad, ins, _c) in enumerate(lin):
            if ad in hechos:
                continue
            txt = None
            mm = re.match(r"(call|jp)\s+(?:(?:n?z|n?c|p[oe]?|m),)?(\w+)$", ins)
            if mm:
                t = mm.group(2)
                dst = None
                if re.match(r"^L_[0-9A-F]{4}$", t):
                    dst = int(t[2:], 16)
                elif re.match(r"^0?[0-9a-f]{4}h$", t):
                    dst = int(t.rstrip("h"), 16)
                elif t in porn:
                    dst = porn[t]
                if dst is not None and dst in nom:
                    _mm, n, d = nom[dst]
                    txt = n + (": " + d if d else "")
            if txt is None and m == "musica":
                mi = A.RE_IX.search(ins)
                if mi and int(mi.group(1), 16) in A.CANAL:
                    txt = "canal +0x%02X %s" % (int(mi.group(1), 16), A.CANAL[int(mi.group(1), 16)])
                mb = A.RE_BIT.match(ins)
                if mb and txt is None:
                    tabla = A.BITS_C if mb.group(3) == "c" else A.BITS_B
                    q = {"bit": "?", "set": ": si", "res": ": no"}[mb.group(1)]
                    txt = "%s%s" % (tabla[int(mb.group(2))], q)
            if txt is None:
                for mr in A.RE_DIR.finditer(ins):
                    v = int(mr.group(1), 16)
                    if A.var(v):
                        txt = "0x%04X %s" % (v, A.var(v))
                        break
            if txt:
                out[ad] = txt
        A.modismos(lin, hechos, out)
        if m == "musica":
            viejos = A.MODISMOS
            A.MODISMOS = A.MODISMOS_P03
            A.modismos(lin, hechos, out)
            A.MODISMOS = viejos
        open(os.path.join(D, m + ".auto"), "w", encoding="utf-8", newline="\n").write(
            "# Automaticos (tools/anota_disco.py): NO se toca a mano.\n" +
            "\n".join("C 0x%04X %s" % (a, t) for a, t in sorted(out.items())) + "\n")
        print("%-9s %4d comentarios automaticos" % (m, len(out)))


if __name__ == "__main__":
    main()
