#!/usr/bin/env python3
"""Cartucho contra disquete, rutina a rutina: el programa en C y el motor de musica son los mismos, en otras
direcciones. Cada rutina con nombre del cartucho (las L de src/<m>.mano, de su etiqueta a la siguiente, solo lo que
el trazado del cartucho da por codigo) se busca en los modulos de codigo del disco (tools/disco_modulos.py):

- IGUAL: los mismos bytes.
- MOVIDA: las mismas instrucciones (mismo largo y mismo codigo); los operandos de 16 bits o son iguales o son,
  los dos, direcciones del programa (las del cartucho en su RAM y las del disco en la suya).
- NO ESTA: ninguna de las dos cosas, o mas de un sitio posible.

De las parejas sale la TRADUCCION de direcciones del cartucho al disco: cada operando distinto vota su pareja; la
mas votada gana, y si dos direcciones del cartucho dan la misma del disco, ninguna se usa (dudosa).

Escribe work/disco/pares.json (rutina -> modulo del disco, direccion, veredicto) y work/disco/traduccion.json.

Uso: disco_rom.py [resumen | lista]
"""
import json
import os
import re
import sys
from collections import Counter, defaultdict

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import disco_modulos as DM  # noqa: E402
import z80trace as Z  # noqa: E402

WORK = os.path.join(RAIZ, "work")
DSK = os.path.join(RAIZ, "tetris_v2.dsk")
ROM_MODS = {"prog": 0x8000, "p03": 0x1000, "arranque": 0x4000}
PREFERIDO = {"prog": "prog", "p03": "musica", "arranque": "cargador"}


def dir_rom(w):
    """Una direccion del programa del cartucho: su RAM de 0x8000 (el programa y sus variables) o la pagina 0
    (motor de musica y canciones)."""
    return 0x1000 <= w < 0x4000 or 0x8000 <= w < 0xF000


def dir_disco(w):
    """Una direccion del programa del disco: de 0x0100 a 0xEFFF (todo es RAM; el sistema empieza en 0xF000)."""
    return 0x0100 <= w < 0xF000


def operando(datos, org, a, n):
    b = datos[a - org:a - org + n]
    if n == 3 and b[0] not in (0xDD, 0xFD, 0xED, 0xCB):
        return 1
    if n == 4 and b[0] in (0xDD, 0xFD, 0xED) and b[1] in (0x21, 0x22, 0x2A, 0x43, 0x4B, 0x53, 0x5B, 0x63, 0x6B,
                                                           0x73, 0x7B):
        return 2
    return None


def rom_modulo(m):
    org = ROM_MODS[m]
    datos = open(os.path.join(WORK, m + ".bin"), "rb").read()
    t = json.load(open(os.path.join(WORK, m + ".trace.json")))
    tr = Z.Tracer(datos, org)
    ins = {}
    for k, a, b in t["blocks"]:
        if k != "c":
            continue
        x = a
        while x < b:
            n = tr.ilen(x)
            ins[x] = n
            x += n
    return datos, org, ins


def rutinas_rom(m, ins):
    labs = []
    for ln in open(os.path.join(RAIZ, "src", m + ".mano"), encoding="utf-8"):
        p = ln.split(None, 3)
        if len(p) >= 3 and p[0] == "L":
            labs.append((int(p[1], 16), p[2]))
    # las etiquetas automaticas del listado (L_XXXX y las de los .notes) tambien cortan
    for ln in open(os.path.join(RAIZ, "src", m + ".notes"), encoding="utf-8"):
        p = ln.split(None, 3)
        if len(p) >= 3 and p[0] == "L":
            labs.append((int(p[1], 16), p[2]))
    labs = sorted(set(labs))
    out = []
    for i, (a, nom) in enumerate(labs):
        if a not in ins:
            continue
        fin = labs[i + 1][0] if i + 1 < len(labs) else max(ins) + ins[max(ins)]
        x, lst = a, []
        while x < fin and x in ins:
            lst.append(x)
            x += ins[x]
        if lst:
            out.append((a, nom, lst))
    return out


def disco_modulo(m, d):
    sec, n, org = DM.MODULOS[m][:3]
    datos = d[sec * 512:(sec + n) * 512]
    return datos, org, Z.Tracer(datos, org)


def casa(rdat, rorg, lst, rins, ddat, dorg, dtr, p):
    """La rutina del cartucho (instrucciones lst) contra el disco a partir de p. Devuelve (veredicto, parejas de
    operandos) o None."""
    y = p
    pares = []
    igual = True
    for x in lst:
        n = rins[x]
        if y - dorg + n > len(ddat):
            return None
        if dtr.ilen(y) != n:
            return None
        rb = rdat[x - rorg:x - rorg + n]
        db = ddat[y - dorg:y - dorg + n]
        if rb != db:
            igual = False
            k = operando(rdat, rorg, x, n)
            if k is None or rb[:k] != db[:k]:
                return None
            w1, w2 = rb[-2] | rb[-1] << 8, db[-2] | db[-1] << 8
            if not (dir_rom(w1) and dir_disco(w2)):
                return None
            pares.append((w1, w2))
        elif operando(rdat, rorg, x, n) is not None:
            w = rb[-2] | rb[-1] << 8
            if dir_rom(w):
                pares.append((w, w))
        y += n
    return ("IGUAL" if igual else "MOVIDA"), pares


def empareja():
    d = open(DSK, "rb").read()
    dis = {m: disco_modulo(m, d) for m in DM.MODULOS if m != "arranque"}
    pares = {}
    votos = defaultdict(Counter)
    pendientes, copias_de, rins_de = [], {}, {}
    for rm in ROM_MODS:
        rdat, rorg, rins = rom_modulo(rm)
        rins_de[rm] = rins
        for a, nom, lst in rutinas_rom(rm, rins):
            if len(lst) < 3 and sum(rins[x] for x in lst) < 6:
                continue                      # demasiado corta para fiarse de un sitio
            primero = rdat[a - rorg]
            hallados = []
            for dm, (ddat, dorg, dtr) in dis.items():
                for i in range(len(ddat)):
                    if ddat[i] != primero:
                        continue
                    r = casa(rdat, rorg, lst, rins, ddat, dorg, dtr, dorg + i)
                    if r:
                        hallados.append((dm, dorg + i, r))
            prefe = PREFERIDO[rm]
            propios = [h for h in hallados if h[0] == prefe]
            copias = [h for h in hallados if h[0] != prefe]
            if len(propios) > 1:
                pendientes.append((rm, a, nom, lst, propios, copias))
                continue
            if len(propios) == 1 or len(hallados) == 1:
                dm, dd, (ver, ps) = (propios or hallados)[0]
                if propios and copias:
                    for cm, cd, _ in copias:
                        copias_de.setdefault("%s:%s" % (rm, nom), []).append("%s:%04X" % (cm, cd))
                pares["%s:%s" % (rm, nom)] = dict(rom=rm, a=a, fin=lst[-1] + rins[lst[-1]], disco=dm, dd=dd,
                                                  veredicto=ver)
                for w1, w2 in ps:
                    votos[w1][w2] += 1
                votos[a][dd] += 5             # la rutina misma
            else:
                pares["%s:%s" % (rm, nom)] = dict(rom=rm, a=a, fin=lst[-1] + rins[lst[-1]], disco=None, dd=None,
                                                  veredicto="NO ESTA" if not hallados else
                                                  "DUDOSA (%d sitios)" % len(hallados))
    # las que salen en mas de un sitio de su modulo: el que cae entre las vecinas ya emparejadas (por orden)
    for rm, a, nom, lst, propios, copias in pendientes:
        ya = sorted((v["a"], v["dd"]) for v in pares.values() if v["rom"] == rm and v["dd"] is not None)
        antes = max((dd for x, dd in ya if x < a), default=-1)
        despues = min((dd for x, dd in ya if x > a), default=0x10000)
        entre = [h for h in propios if antes < h[1] < despues]
        k = "%s:%s" % (rm, nom)
        if len(entre) == 1:
            dm, dd, (ver, ps) = entre[0]
            pares[k] = dict(rom=rm, a=a, fin=lst[-1] + rins_de[rm][lst[-1]], disco=dm, dd=dd, veredicto=ver,
                            por_orden=True)
            for w1, w2 in ps:
                votos[w1][w2] += 1
            votos[a][dd] += 5
        else:
            pares[k] = dict(rom=rm, a=a, fin=lst[-1] + rins_de[rm][lst[-1]], disco=None, dd=None,
                            veredicto="DUDOSA (%d sitios)" % len(propios))
    # gemelas: rutinas seguidas que comparten los mismos sitios, tantas como sitios: una a una, en orden
    pend = sorted((v["a"], k) for k, v in pares.items() if v["veredicto"].startswith("DUDOSA"))
    sitios = {}
    for rm, a, nom, lst, propios, copias in pendientes:
        sitios["%s:%s" % (rm, nom)] = (rm, lst, sorted(h[1] for h in propios), {h[1]: h for h in propios})
    grupos = defaultdict(list)
    for a, k in pend:
        if k in sitios:
            grupos[tuple(sitios[k][2])].append((a, k))
    for ss, ks in grupos.items():
        if len(ks) != len(ss):
            continue
        for (a, k), dd in zip(sorted(ks), ss):
            rm, lst, _, h = sitios[k]
            dm, _, (ver, ps) = h[dd]
            pares[k] = dict(rom=rm, a=a, fin=lst[-1] + rins_de[rm][lst[-1]], disco=dm, dd=dd, veredicto=ver,
                            por_orden=True)
            for w1, w2 in ps:
                votos[w1][w2] += 1
            votos[a][dd] += 5
    for k, v in copias_de.items():
        pares[k]["copias"] = v
    tr = {w: c.most_common(1)[0][0] for w, c in votos.items()}
    destino = Counter(tr.values())
    tr = {w: v for w, v in tr.items() if destino[v] == 1}
    os.makedirs(os.path.join(WORK, "disco"), exist_ok=True)
    json.dump(pares, open(os.path.join(WORK, "disco", "pares.json"), "w"), indent=1)
    json.dump({"%04X" % k: "%04X" % v for k, v in sorted(tr.items())},
              open(os.path.join(WORK, "disco", "traduccion.json"), "w"), indent=1)
    return pares, tr


def main(argv):
    pares, tr = empareja()
    c = Counter(v["veredicto"].split(" ")[0] for v in pares.values())
    porm = Counter((v["rom"], v["veredicto"].split(" ")[0]) for v in pares.values())
    print("rutinas:", len(pares), dict(c), "traducciones:", len(tr))
    for k in sorted(porm):
        print("  %-9s %-8s %d" % (k[0], k[1], porm[k]))
    if len(argv) > 1 and argv[1] == "lista":
        for k, v in sorted(pares.items(), key=lambda kv: (kv[1]["rom"], kv[1]["a"])):
            print("%-40s %04X  %-10s %s" % (k, v["a"], v["veredicto"],
                                           "" if v["dd"] is None else "%s:%04X" % (v["disco"], v["dd"])))


if __name__ == "__main__":
    main(sys.argv)
