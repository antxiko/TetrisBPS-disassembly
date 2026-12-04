#!/usr/bin/env python3
"""Traza los modulos de codigo del cartucho (tools/cartucho.py) y escribe lo que necesita el listado.

Los modulos de codigo son el arranque (en 0x4000) y el programa que este copia a la RAM (en 0x8000). Un salto del
arranque al programa (`jp 8000`) siembra el programa. Las paginas de datos no se trazan: van enteras como datos.

Uso:  trazar.py            escribe work/<mod>.{bin,blocks,trace.json} de todos los modulos
      trazar.py externos   los destinos fuera de todo modulo (BIOS, RAM de trabajo)
      trazar.py nombres    los modulos en orden
      trazar.py org <mod>  el org de un modulo
      trazar.py monta <rom>  junta los modulos reensamblados
"""
import json
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
import z80trace as Z  # noqa: E402


def rom():
    with open(os.path.join(RAIZ, "tetris.rom"), "rb") as f:
        return f.read()


def bytes_de(d, m):
    a, n, _ = C.MODULOS[m]
    return d[a:a + n]


def lee_entradas(ruta):
    ents, saltos, ajenos = [], {}, set()
    if not os.path.exists(ruta):
        return ents, saltos, ajenos
    for ln in open(ruta, encoding="utf-8"):
        ln = ln.split("#")[0].strip()
        if not ln:
            continue
        p = ln.split()
        if p[0].lower() == "!skip":
            saltos[int(p[1], 0)] = int(p[2], 0)
        elif p[0].lower() == "!ajeno":
            ajenos.add(int(p[1], 0))
        else:
            ents.append(int(p[0], 0))
    return ents, saltos, ajenos


def lee_nocode(ruta):
    out = []
    if os.path.exists(ruta):
        for ln in open(ruta, encoding="utf-8"):
            ln = ln.split("#")[0].strip()
            if ln:
                a, b = ln.split()[:2]
                out.append((int(a, 0), int(b, 0)))
    return out


def dueno(dst):
    for m in C.CODIGO:
        _, n, o = C.MODULOS[m]
        if o <= dst < o + n:
            return m
    return None


def traza(d, m, extra, datos=()):
    org = C.MODULOS[m][2]
    ents, saltos, ajenos = lee_entradas(os.path.join(RAIZ, "src", "%s.entries" % m))
    nocode = lee_nocode(os.path.join(RAIZ, "src", "%s.nocode" % m)) + list(datos)
    t = Z.Tracer(bytes_de(d, m), org, nocode=nocode, saltos=saltos, ajenos=ajenos,
                 inline=C.DESPACHA.get(m, set()))
    t.trace(ents + sorted(extra))
    return t


def todo():
    d = rom()
    extra = {m: set() for m in C.CODIGO}
    datos = {m: set() for m in C.CODIGO}
    for m, pc, a, n, paso, desp in C.TABLAS:
        datos[m].add((a, a + paso * n))
        for i in range(n):
            o = C.MODULOS[m][0] + a - C.MODULOS[m][2] + paso * i + desp
            w = d[o] | d[o + 1] << 8
            if w:
                extra[dueno(w)].add(w)
    while True:
        ts = {m: traza(d, m, extra[m], datos[m]) for m in C.CODIGO}
        nuevas = 0
        for m in C.CODIGO:
            for pc, dst in ts[m].externos:
                dm = dueno(dst)
                if dm and dm != m and dst not in extra[dm]:
                    extra[dm].add(dst)
                    nuevas += 1
        if not nuevas:
            return d, ts, extra, datos


def main(argv):
    if len(argv) > 1 and argv[1] == "nombres":
        print(" ".join(C.ORDEN))
        return
    if len(argv) > 2 and argv[1] == "org":
        print("%#06x" % C.MODULOS[argv[2]][2])
        return
    if len(argv) > 2 and argv[1] == "monta":
        # la ROM rehecha con los modulos reensamblados (work/<mod>.out.bin), en el orden de la ROM
        partes = sorted(C.ORDEN, key=lambda m: C.MODULOS[m][0])
        with open(argv[2], "wb") as f:
            for m in partes:
                f.write(open(os.path.join(RAIZ, "work", m + ".out.bin"), "rb").read())
        return
    d, ts, extra, datos = todo()
    if len(argv) > 1 and argv[1] == "externos":
        for m in C.CODIGO:
            for pc, dst in sorted(ts[m].externos):
                if dueno(dst) is None:
                    print("%s:%04X -> %04X" % (m, pc, dst))
        return
    for m in C.ORDEN:
        pre = os.path.join(RAIZ, "work", m)
        with open(pre + ".bin", "wb") as f:
            f.write(bytes_de(d, m))
        if m not in ts:
            with open(pre + ".trace.json", "w") as f:
                json.dump(dict(report=dict(code_bytes=0, coverage=0.0, blind_jumps=0), entries=[], blind=[],
                               params=[], externos=[],
                               blocks=[["d", C.MODULOS[m][2], C.MODULOS[m][2] + C.MODULOS[m][1]]]), f, indent=1)
            continue
        t = ts[m]
        bl = t.blocks()
        Z.write_z80dasm_blocks(bl, pre + ".blocks")
        r = t.report()
        with open(pre + ".trace.json", "w") as f:
            json.dump(dict(report=r, entries=sorted(t.entries), blind=[[hex(a), k] for a, k in t.blind],
                           params=[[a, b2] for a, b2 in t.params], externos=[[a, b2] for a, b2 in t.externos],
                           blocks=[[k, a, b2] for k, a, b2 in bl]), f, indent=1)
        print("%-9s org %#06x  codigo %5d (%5.1f %%)  ciegos %d  entradas de fuera %d" % (
            m, C.MODULOS[m][2], r["code_bytes"], r["coverage"] * 100, r["blind_jumps"], len(extra[m])))


if __name__ == "__main__":
    main(sys.argv)
