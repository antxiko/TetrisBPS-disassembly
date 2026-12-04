#!/usr/bin/env python3
"""El listado de un banco, compacto, para leerlo: `direccion instruccion ; comentario`, sin los bytes.
Herramienta de mano.

Uso:  ver.py <modulo> <desde> <hasta> [n]   (hex; n instrucciones por linea, 1 por defecto)
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LINEA = re.compile(r"^\t(\S.*?)\t+;([0-9a-f]{4})(?:\s+;\s*(.*))?$")


def lineas(b):
    out = []
    for ln in open(os.path.join(RAIZ, "src", "tetris_%s.asm" % b), encoding="utf-8"):
        ln = ln.rstrip("\n")
        m = LINEA.match(ln)
        if m:
            out.append((int(m.group(2), 16), re.sub(r"\s+", " ", m.group(1)), m.group(3) or ""))
        elif re.match(r"^[A-Za-z_]\w*:", ln):
            out.append((None, ln, ""))
    return out


def main(b, a, z, n="1"):
    a, z, n = int(a, 16), int(z, 16), int(n)
    dentro = False
    fila = []
    for ad, ins, c in lineas(b):
        if ad is not None:
            dentro = a <= ad < z
        if not dentro:
            continue
        if ad is None:
            if fila:
                print(" | ".join(fila))
                fila = []
            print(ins)
            continue
        t = "%04X %s%s" % (ad, ins, ("  ; " + c[:60]) if c else "")
        if n == 1:
            print(t)
            continue
        fila.append(t)
        if len(fila) == n or ins.startswith(("ret", "jp ", "jr ")) and "," not in ins:
            print(" | ".join(fila))
            fila = []
    if fila:
        print(" | ".join(fila))


if __name__ == "__main__":
    main(*sys.argv[1:5])
