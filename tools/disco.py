#!/usr/bin/env python3
"""Los modulos de codigo del disquete: los corta del .dsk, los traza desde los bytes que se ejecutan de verdad
(work/cob_disco.json, tools/disco_run.py) mas las entradas de src/disco/<modulo>.entries, y deja lo mismo que
tools/bancos.py para que tools/mkasm.py haga el listado: work/disco/<modulo>.{bin,trace.json,blocks}.

Uso:  disco.py trazar           corta y traza todos
      disco.py org <modulo>     el org (para el Makefile)
      disco.py nombres          los modulos
      disco.py monta <salida>   rehace el .dsk: los modulos ensamblados (work/disco/<m>.out.bin) y lo demas del
                                original
"""
import json
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import disco_modulos as DM  # noqa: E402
import z80trace as Z  # noqa: E402

SECTOR = 512
DSK = os.path.join(RAIZ, "tetris_v2.dsk")
WORK = os.path.join(RAIZ, "work", "disco")


def dsk():
    return open(DSK, "rb").read()


def lee_entradas(m):
    """Las entradas a mano (src/disco/<m>.entries) y las rutinas del cartucho emparejadas en este modulo
    (work/disco/pares.json, tools/disco_rom.py)."""
    ents, nocode = [], []
    ruta = os.path.join(RAIZ, "src", "disco", "%s.entries" % m)
    if os.path.exists(ruta):
        for ln in open(ruta, encoding="utf-8"):
            ln = ln.split("#")[0].strip()
            if not ln:
                continue
            p = ln.split()
            if p[0] == "!datos":
                nocode.append((int(p[1], 0), int(p[2], 0)))
            else:
                ents.append(int(p[0], 0))
    pares = os.path.join(WORK, "pares.json")
    if os.path.exists(pares):
        pj = json.load(open(pares))
        # las tablas del switch de C: detras de cada `call c_switch` van las palabras de los casos hasta un 0000 (la
        # llamada no vuelve: c_switch salta al caso); son datos, y cada caso es una entrada
        sw = pj.get("prog:c_switch", {})
        if sw.get("disco") == m and sw.get("dd") is not None:
            sec, n, org = DM.MODULOS[m][:3]
            dat = dsk()[sec * SECTOR:(sec + n) * SECTOR]
            pat = bytes([0xCD, sw["dd"] & 0xFF, sw["dd"] >> 8])
            x = dat.find(pat)
            while x >= 0:
                t = x + 3
                while t + 1 < len(dat):
                    w = dat[t] | dat[t + 1] << 8
                    t += 2
                    if w == 0:
                        break
                    ents.append(w)
                nocode.append((org + x + 3, org + t))
                ents.append(org + t)                  # el caso por defecto: detras del 0000
                x = dat.find(pat, x + 1)
        for v in pj.values():
            if v.get("disco") == m and v.get("dd") is not None:
                ents.append(v["dd"])
            for c in v.get("copias", []):
                cm, cd = c.split(":")
                if cm == m:
                    ents.append(int(cd, 16))
    return ents, nocode


def ejecutados(m):
    """Las direcciones (en el org del modulo) de los bytes del modulo que se ejecutan en la cobertura."""
    cob = json.load(open(os.path.join(RAIZ, "work", "cob_disco.json")))
    sec, n, org = DM.MODULOS[m][:3]
    ini, fin = sec * SECTOR, (sec + n) * SECTOR
    return sorted(org + o - ini for o in cob["codigo"] if ini <= o < fin)


def trazar(m, d):
    sec, n, org = DM.MODULOS[m][:3]
    datos = d[sec * SECTOR:(sec + n) * SECTOR]
    os.makedirs(WORK, exist_ok=True)
    open(os.path.join(WORK, m + ".bin"), "wb").write(datos)
    ents, nocode = lee_entradas(m)
    t0 = Z.Tracer(datos, org, nocode=nocode)
    ej = set(ejecutados(m))
    t0.trace(sorted(set(ents) | ej))
    # se traza desde los comienzos de tramo (los ejecutados a los que no se cae desde la instruccion de antes): asi
    # las etiquetas salen donde se llega saltando, y el trazador anade los destinos que ve
    caen = {a + t0.ilen(a) for a in ej if a in t0.starts and t0.byte(a) not in (0xC3, 0xC9, 0x18, 0xE9)}
    t = Z.Tracer(datos, org, nocode=nocode)
    t.trace(sorted(set(ents) | {a for a in ej if a not in caen}))
    bl = t.blocks()
    pre = os.path.join(WORK, m)
    Z.write_z80dasm_blocks(bl, pre + ".blocks")
    r = t.report()
    json.dump(dict(report=r, entries=sorted(t.entries), blind=[[hex(a), k] for a, k in t.blind], params=[],
                   externos=[], copias=[], blocks=[[k, a, b] for k, a, b in bl]),
              open(pre + ".trace.json", "w"), indent=1)
    return r


def monta(salida):
    d = bytearray(dsk())
    for m, v in DM.MODULOS.items():
        sec, n = v[:2]
        out = os.path.join(WORK, m + ".out.bin")
        b = open(out, "rb").read()
        assert len(b) == n * SECTOR, (m, len(b))
        d[sec * SECTOR:(sec + n) * SECTOR] = b
    open(salida, "wb").write(bytes(d))


def main(argv):
    if len(argv) > 1 and argv[1] == "trazar":
        d = dsk()
        for m in DM.MODULOS:
            r = trazar(m, d)
            print("%-14s org %#06x  codigo %5d (%5.1f %%)  ciegos %d" % (m, DM.MODULOS[m][2], r["code_bytes"],
                                                                     r["coverage"] * 100, r["blind_jumps"]))
    elif len(argv) > 2 and argv[1] == "org":
        print("%#06x" % DM.MODULOS[argv[2]][2])
    elif len(argv) > 1 and argv[1] == "nombres":
        print(" ".join(DM.MODULOS))
    elif len(argv) > 2 and argv[1] == "monta":
        monta(argv[2])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv)
