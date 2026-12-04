#!/usr/bin/env python3
"""Las notas del cartucho pasadas a los listados del disquete, donde el codigo es el mismo.

1. tools/disco_rom.py dice donde esta cada rutina del cartucho en el disco (IGUAL o MOVIDA: las mismas
   instrucciones, del mismo largo, con otras direcciones) y la traduccion de direcciones medida
   (work/disco/pares.json, work/disco/traduccion.json).
2. Las L, C y B de src/<m>.notes del cartucho que caen dentro de una rutina emparejada pasan a su sitio del disco
   (la misma distancia desde el principio de la rutina). Las D y F (datos) pasan si su principio tiene traduccion y
   el trazado del disco da ese tramo por datos.
3. En el texto, cada direccion de 4 cifras con traduccion medida se cambia por la del disco; las que no la tienen
   se quedan y la nota lleva delante "(cartucho)" para que se vea que ese numero es del cartucho.

Escribe src/disco/<modulo>.rom (no se toca a mano: lo rehace este programa). El listado usa
src/disco/<modulo>.notes = lo propio del disco (a mano) + el .rom.

Uso: notas_disco.py
"""
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import disco_modulos as DM  # noqa: E402

WORK = os.path.join(RAIZ, "work", "disco")
RE_HEX = re.compile(r"\b(0x)?([0-9A-Fa-f]{4})\b")
DE_ROM = {"prog": "prog", "p03": "musica", "arranque": "cargador"}
ROM_ORG = {"prog": 0x8000, "p03": 0x1000}


def traduce(texto, tr, prefijo_mod):
    faltan = []

    def f(m):
        v = int(m.group(2), 16)
        if v in tr:
            return (m.group(1) or "") + "%04X" % tr[v]
        if (0x8000 <= v < 0xF000 and prefijo_mod == "prog") or (0x1000 <= v < 0x4000 and prefijo_mod == "p03"):
            faltan.append(v)
        return m.group(0)
    out = RE_HEX.sub(f, texto)
    return out, faltan


def bloques_disco(m):
    t = json.load(open(os.path.join(WORK, m + ".trace.json")))
    return [(k, a, b) for k, a, b in t["blocks"]]


def es_datos(bl, a, b):
    return any(k != "c" and x <= a and b <= y for k, x, y in bl)


def esqueleto(datos, org, a, n):
    """Los bytes de la instruccion con su operando de 16 bits tapado si es una direccion del programa."""
    import disco_rom as R
    b = datos[a - org:a - org + n]
    k = R.operando(datos, org, a, n)
    if k is not None:
        w = b[-2] | b[-1] << 8
        if 0x0100 <= w < 0xF000:
            return bytes(b[:-2]) + b"??"
    return bytes(b)


def instrucciones_disco(m):
    import z80trace as Z
    datos = open(os.path.join(WORK, m + ".bin"), "rb").read()
    org = DM.MODULOS[m][2]
    t = Z.Tracer(datos, org)
    out = []
    for k, a, b in bloques_disco(m):
        if k != "c":
            continue
        x = a
        while x < b:
            n = t.ilen(x)
            out.append((x, n))
            x += n
    return datos, org, out


def cambiadas(pares, tr, salida, usados):
    """Las rutinas del cartucho que no estan iguales en el disco (NO ESTA): se buscan en el hueco que dejan sus
    vecinas emparejadas (la de antes y la de despues, por orden) y se alinean instruccion a instruccion
    (difflib, con los operandos de direccion tapados). Las notas C y B pasan solo a las instrucciones alineadas, en
    tramos de 3 o mas iguales; la L, si la primera instruccion esta alineada, con "(cambiada en el disco)" delante."""
    import difflib
    import disco_rom as R
    hechas = 0
    for rm in ("prog", "p03"):
        dm = DE_ROM[rm]
        rdat, rorg, rins = R.rom_modulo(rm)
        ddat, dorg, dins = instrucciones_disco(dm)
        empar = sorted((v["a"], v["fin"], v["dd"]) for v in pares.values()
                       if v["rom"] == rm and v["dd"] is not None and v["disco"] == dm)
        notas = {}
        for ln in open(os.path.join(RAIZ, "src", rm + ".notes"), encoding="utf-8"):
            p = ln.rstrip("\n").split(None, 2)
            if len(p) >= 2 and p[0] in ("L", "C", "B"):
                try:
                    notas.setdefault(int(p[1], 16), []).append(ln.rstrip("\n"))
                except ValueError:
                    pass
        for k, v in pares.items():
            if v["rom"] != rm or v["dd"] is not None:
                continue
            a, fin = v["a"], v["fin"]
            antes = [e for e in empar if e[1] <= a]
            despues = [e for e in empar if e[0] >= fin]
            if not antes or not despues:
                continue
            ini_d = antes[-1][2] + (antes[-1][1] - antes[-1][0])
            fin_d = despues[0][2]
            if not (0 < fin_d - ini_d < 3 * (fin - a) + 256):
                continue
            rl = [(x, rins[x]) for x in sorted(rins) if a <= x < fin]
            dl = [(x, n) for x, n in dins if ini_d <= x < fin_d]
            if not rl or not dl:
                continue
            rs = [esqueleto(rdat, rorg, x, n) for x, n in rl]
            ds = [esqueleto(ddat, dorg, x, n) for x, n in dl]
            sm = difflib.SequenceMatcher(None, rs, ds, autojunk=False)
            mapa = {}
            for i, j, n in sm.get_matching_blocks():
                if n >= 3:
                    for t in range(n):
                        x, nx = rl[i + t]
                        y, ny = dl[j + t]
                        # con una direccion tapada, la pareja vale solo si la traduccion medida la confirma (un
                        # `call` alineado con otro `call` puede ir a otra rutina)
                        k = R.operando(rdat, rorg, x, nx)
                        if k is not None:
                            w1 = rdat[x - rorg + nx - 2] | rdat[x - rorg + nx - 1] << 8
                            w2 = ddat[y - dorg + ny - 2] | ddat[y - dorg + ny - 1] << 8
                            if w1 != w2 and 0x0100 <= w1 < 0xF000 and tr.get(w1) != w2:
                                continue
                        mapa[x] = y
            if not mapa:
                continue
            hechas += 1
            for x, nueva in mapa.items():
                for ln in notas.get(x, []):
                    p = ln.split(None, 2)
                    resto = p[2] if len(p) > 2 else ""
                    if p[0] == "L":
                        nom, _, txt = resto.partition(" ")
                        txt, faltan = traduce(txt, tr, rm)
                        resto = nom + " (cambiada en el disco) " + (("(cartucho) " if faltan else "") + txt).strip()
                    else:
                        resto, faltan = traduce(resto, tr, rm)
                        if faltan:
                            resto = "(cartucho) " + resto
                    clave = (p[0], nueva)
                    if p[0] in ("L", "C") and clave in usados[dm]:
                        continue
                    usados[dm].add(clave)
                    salida[dm].append("%s 0x%04X %s" % (p[0], nueva, resto))
    print("rutinas cambiadas alineadas:", hechas)


def main():
    pares = json.load(open(os.path.join(WORK, "pares.json")))
    tr = {int(k, 16): int(v, 16) for k, v in json.load(open(os.path.join(WORK, "traduccion.json"))).items()}
    salida = {m: [] for m in DM.MODULOS}
    usados = {m: set() for m in DM.MODULOS}
    bl = {m: bloques_disco(m) for m in DM.MODULOS}
    rom_bin = {rm: open(os.path.join(RAIZ, "work", rm + ".bin"), "rb").read() for rm in ROM_ORG}
    disco_bin = {m: open(os.path.join(WORK, m + ".bin"), "rb").read() for m in DM.MODULOS}
    por_contenido = {}
    for rm in ("prog", "p03"):
        def pon(p, ln, a, x, dm, dd):
            nueva = dd + (a - x)
            resto = ln.split(None, 2)[2] if len(ln.split(None, 2)) > 2 else ""
            if p[0] == "L":
                nom, _, txt = resto.partition(" ")
                txt, faltan = traduce(txt, tr, rm)
                copia = "(copia de la de prog: sus direcciones son las de prog) " if dm != DE_ROM[rm] else ""
                resto = nom + " " + (copia + ("(cartucho) " if faltan else "") + txt).strip()
            else:
                resto, faltan = traduce(resto, tr, rm)
                if faltan:
                    resto = "(cartucho) " + resto
            clave = (p[0], nueva)
            if p[0] in ("L", "C") and clave in usados[dm]:
                return
            usados[dm].add(clave)
            salida[dm].append("%s 0x%04X %s" % (p[0], nueva, resto))
        rut = sorted((v["a"], v["fin"], v["disco"], v["dd"]) for v in pares.values()
                     if v["rom"] == rm and v["dd"] is not None)
        # las copias de la misma rutina en otro modulo (la biblioteca del cargador): las mismas notas
        rut += sorted((v["a"], v["fin"], c.split(":")[0], int(c.split(":")[1], 16)) for v in pares.values()
                      if v["rom"] == rm for c in v.get("copias", []))
        for ln in open(os.path.join(RAIZ, "src", rm + ".notes"), encoding="utf-8"):
            ln = ln.rstrip("\n")
            p = ln.split(None, 2)
            if len(p) < 2 or p[0] not in ("L", "C", "B", "D", "F"):
                continue
            try:
                a = int(p[1], 16)
            except ValueError:
                continue
            if p[0] in ("L", "C", "B"):
                for x, fin, dm, dd in [(x, fin, dm, dd) for x, fin, dm, dd in rut if x <= a < fin]:
                    pon(p, ln, a, x, dm, dd)
                continue
            if p[0] in ("D", "F"):
                q = ln.split(None, 4)
                if a in tr:
                    nueva = tr[a]
                elif p[0] == "D":
                    # sin traduccion medida: se busca el contenido de la tabla en el modulo del disco; vale si esta
                    # entero y en un solo sitio
                    fin = int(q[2], 16)
                    trozo = rom_bin[rm][a - ROM_ORG[rm]:fin - ROM_ORG[rm]]
                    dm0 = DE_ROM[rm]
                    dbin = disco_bin[dm0]
                    if rm == "p03":
                        # el motor de musica del disco es el del cartucho 0x3000 mas arriba (medido: sus rutinas
                        # emparejadas estan todas a esa distancia); las tablas llevan punteros, asi que se acepta
                        # con el 80 % de los bytes iguales
                        o = a + 0x3000 - DM.MODULOS[dm0][2]
                        otro = dbin[o:o + len(trozo)]
                        if len(otro) == len(trozo) and sum(x == y for x, y in zip(trozo, otro)) >= 0.8 * len(trozo):
                            nueva = a + 0x3000
                            por_contenido[(rm, a)] = nueva
                            dm = dm0
                            nfin = nueva + (fin - a)
                            if es_datos(bl[dm], nueva, nfin):
                                txt, faltan = traduce(q[4] if len(q) > 4 else "", tr, rm)
                                salida[dm].append("D 0x%04X 0x%04X %s %s%s" % (
                                    nueva, nfin, q[3], "(cartucho) " if faltan else "", txt))
                        continue
                    if len(trozo) < 4 or len(set(trozo)) < 2 or dbin.count(trozo) != 1:
                        continue
                    nueva = DM.MODULOS[dm0][2] + dbin.find(trozo)
                    por_contenido[(rm, a)] = nueva
                else:
                    base = [(x, n) for (r2, x), n in por_contenido.items() if r2 == rm and x <= a]
                    if not base:
                        continue
                    x, n = max(base)
                    nueva = n + (a - x)
                dm = next((m for m, v in DM.MODULOS.items()
                           if v[2] <= nueva < v[2] + v[1] * 512), None)
                if dm is None:
                    continue
                if p[0] == "D":
                    fin = int(q[2], 16)
                    nfin = nueva + (fin - a)
                    if not es_datos(bl[dm], nueva, nfin):
                        continue
                    txt, faltan = traduce(q[4] if len(q) > 4 else "", tr, rm)
                    salida[dm].append("D 0x%04X 0x%04X %s %s%s" % (nueva, nfin, q[3],
                                                                  "(cartucho) " if faltan else "", txt))
                else:
                    if not es_datos(bl[dm], nueva, nueva + 1):
                        continue
                    salida[dm].append("F 0x%04X %s" % (nueva, ln.split(None, 2)[2]))
    cambiadas(pares, tr, salida, usados)
    # "SIN LLAMAR" es del cartucho: en el disco se mira otra vez (call, jp o palabra con la direccion en el modulo)
    for m, lineas in salida.items():
        dat = disco_bin[m]
        org = DM.MODULOS[m][2]
        for i, ln in enumerate(lineas):
            if not ln.startswith("L ") or "SIN LLAMAR" not in ln:
                continue
            a = int(ln.split()[1], 16)
            w = bytes([a & 0xFF, a >> 8])
            refs = []
            x = dat.find(w)
            while x >= 0:
                if x >= 1 and x + org - 1 != a:
                    refs.append(org + x - 1)
                x = dat.find(w, x + 1)
            if refs:
                lineas[i] = ln.replace("(SIN LLAMAR)", "(en el cartucho SIN LLAMAR; en el disco la nombra %s)" %
                                       ", ".join("%04X" % r for r in refs[:3])).replace(
                    "SIN LLAMAR en el cartucho", "sin llamar en el cartucho; en el disco la nombra %s" %
                    ", ".join("%04X" % r for r in refs[:3]))
    os.makedirs(os.path.join(RAIZ, "src", "disco"), exist_ok=True)
    for m, lineas in salida.items():
        open(os.path.join(RAIZ, "src", "disco", m + ".rom"), "w", encoding="utf-8", newline="\n").write(
            "# Notas del cartucho pasadas al disco (tools/notas_disco.py): NO se toca a mano.\n" +
            "\n".join(lineas) + "\n")
        print("%-9s %5d notas del cartucho" % (m, len(lineas)))


if __name__ == "__main__":
    main()
