#!/usr/bin/env python3
"""Anota lo que ya esta identificado, en todas las instrucciones donde aparece:

- RUTINAS: cada `call`/`jp` a una rutina con nombre (directiva L de src/<mod>.mano de cualquier modulo) lleva su
  nombre y la primera frase de lo que hace.
- VARIABLES: cada direccion de tools/variables.py que aparece como operando (las globales del programa en C).
- MODISMOS del compilador de C: `ld hl,(a) / ld de,n / call c_lt`... dichos como la comparacion que son.

Lo escrito a mano va en src/<mod>.mano; --escribe compone src/<mod>.notes = src/<mod>.mano + una seccion con los
automaticos. Donde ya hay un comentario a mano (una C en el .mano) no pone nada.

Uso:  anota.py            cuenta los que pondria en cada modulo
      anota.py --escribe  y los escribe
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
import trazar as T  # noqa: E402
import ver  # noqa: E402
from variables import VARIABLES  # noqa: E402

INI = "# --- AUTO (tools/anota.py): no tocar a mano, se reescribe ---"
RE_DIR = re.compile(r"\b0?([0-9a-f]{4})h\b")
RE_NUM = re.compile(r"^ld (hl|de|bc),0?([0-9a-f]{1,4})h$")

# Las comparaciones de la biblioteca de C: rutina -> como se dice "HL ? DE".
COMPARA = {"c_eq": "==", "c_ne": "!=", "c_ugt": ">", "c_uge": ">=", "c_ult": "<", "c_ule": "<="}


# Secuencias que el compilador de C repite siempre igual: [(regex de la instruccion, comentario o None)].
_FILA = lambda tabla, que: [
    (r"add hl,hl", "fila * 2"), (r"ld e,l", None), (r"ld d,h", None), (r"add hl,hl", "* 4"), (r"add hl,hl", "* 8"),
    (r"add hl,de", "fila * 10: 10 casillas por fila"), (r"ld de,(0%sh|DATA_\w+)" % tabla, que), (r"add hl,de", "la fila")]
MODISMOS = [
    [(r"add hl,hl", "pieza * 4"), (r"add hl,hl", None), (r"add hl,de", "+ giro: una de las 28 entradas"),
     (r"add hl,hl", "palabras"), (r"ld de,(0b912h|DATA_\w+)", "la tabla de dibujos de las piezas (7 x 4 giros)"),
     (r"add hl,de", None), (r"ld [ce],\(hl\)", "el dibujo de 4 x 4 de esa pieza con ese giro"), (r"inc hl", None),
     (r"ld [bd],\(hl\)", None)],
    _FILA("d098", "el pozo (D098)"), _FILA("d188", "la copia del pozo (D188)"), _FILA("d08e", "el pozo una fila mas arriba"),
    _FILA("d0a2", "el pozo desde la fila 1"),
    [(r"ld a,e", "HL = DE - HL"), (r"sub l", None), (r"ld l,a", None), (r"ld a,d", None), (r"sbc a,h", None),
     (r"ld h,a", None)],
    [(r"ld a,l", "HL = 0?"), (r"or h", None), (r"jp n?z,\w+", None)],
    [(r"ld a,l", "HL = 0?"), (r"or h", None), (r"ret n?z", None)],
    [(r"ld a,l", "HL = 1?"), (r"dec a", None), (r"or h", None), (r"jp n?z,\w+", None)],
    [(r"ld a,c", "BC = 0?"), (r"or b", None), (r"jp n?z,\w+", None)],
    [(r"inc h", "HL negativo?"), (r"dec h", None), (r"jp [pm],\w+", None)],
    [(r"ld l,c", "HL = BC"), (r"ld h,b", None)],
    [(r"ld c,l", "BC = HL"), (r"ld b,h", None)],
    [(r"ld e,l", "DE = HL"), (r"ld d,h", None)],
    [(r"ld l,e", "HL = DE"), (r"ld h,d", None)],
    [(r"ld a,\(hl\)", "HL = la palabra de (HL)"), (r"inc hl", None), (r"ld h,\(hl\)", None), (r"ld l,a", None)],
    [(r"ld e,\(hl\)", "DE = la palabra de (HL)"), (r"inc hl", None), (r"ld d,\(hl\)", None)],
    [(r"ld hl,0000h", "la pila: donde estan las variables locales"), (r"add hl,sp", None)],
]
RE_SUBN = re.compile(r"^ld a,l$")


def modismos(lin, hechos, out):
    i = 0
    while i < len(lin):
        for pat in MODISMOS:
            if i + len(pat) > len(lin):
                continue
            if all(re.fullmatch(rx, lin[i + k][1]) for k, (rx, _) in enumerate(pat)):
                for k, (_, com) in enumerate(pat):
                    ad = lin[i + k][0]
                    if com and ad not in hechos and ad not in out:
                        out[ad] = com
                i += len(pat) - 1
                break
        else:
            # ld a,l / sub n / or h / jp z: HL = n?
            if i + 3 < len(lin) and lin[i][1] == "ld a,l":
                m = re.fullmatch(r"sub 0?([0-9a-f]{1,2})h", lin[i + 1][1])
                if m and lin[i + 2][1] == "or h" and re.match(r"jp n?z,", lin[i + 3][1]):
                    if lin[i][0] not in hechos and lin[i][0] not in out:
                        out[lin[i][0]] = "HL = %d?" % int(m.group(1), 16)
            # call x / pop bc (o pop de): quita el argumento de la pila
            if i + 1 < len(lin) and lin[i][1].startswith("call ") and re.fullmatch(r"pop (bc|de)", lin[i + 1][1]):
                a = lin[i + 1][0]
                if a not in hechos and a not in out:
                    out[a] = "quita de la pila el argumento que se le paso"
        i += 1


# La ficha de un canal del motor de musica (p03, IX): campo -> que es.
CANAL = {
    0x00: "estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)",
    0x01: "marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)", 0x02: "numero de canal (0-8 FM, 9-11 PSG)",
    0x03: "partitura (bajo)", 0x04: "partitura (alto)", 0x05: "pulsos de la nota", 0x06: "pulsos hasta soltarla",
    0x07: "instrumento", 0x08: "volumen", 0x09: "transporte", 0x0A: "octava", 0x0B: "nota",
    0x0C: "vuelta de la llamada (bajo)", 0x0D: "vuelta de la llamada (alto)", 0x0E: "instrumento del efecto",
    0x0F: "tabla de notas (bajo)", 0x10: "tabla de notas (alto)", 0x11: "env. de tono (bajo)", 0x12: "env. de tono (alto)",
    0x13: "paso de la env. de tono (bajo)", 0x14: "paso de la env. de tono (alto)", 0x15: "cuenta de la env. de tono",
    0x16: "repeticiones de la env. de tono", 0x17: "salto del tono (bajo)", 0x18: "salto del tono (alto)",
    0x19: "desplazamiento del tono (bajo)", 0x1A: "desplazamiento del tono (alto)", 0x1B: "env. de volumen (bajo)",
    0x1C: "env. de volumen (alto)", 0x1D: "paso de la env. de volumen (bajo)", 0x1E: "paso de la env. de volumen (alto)",
    0x1F: "cuenta de la env. de volumen", 0x20: "repeticiones de la env. de volumen", 0x21: "salto del volumen (bajo)",
    0x22: "salto del volumen (alto)", 0x23: "volumen fino", 0x24: "volumen de la envolvente", 0x25: "salto de volumen al soltar (bajo)",
    0x26: "salto de volumen al soltar (alto)", 0x27: "ruido (bajo)", 0x28: "ruido (registro 6)", 0x29: "salto del ruido (bajo)",
    0x2A: "salto del ruido (alto)",
}
# Los bits del estado (C, ficha +0) y de las marcas (B, ficha +1) del canal mientras se trabaja con el.
BITS_C = {5: "canal en marcha", 6: "sin nota (silencio)", 4: "nota sonando", 3: "envolvente de tono puesta",
          2: "nota ligada", 1: "tabla de notas", 0: "envolvente de tono en curso"}
BITS_B = {7: "nota nueva por mandar", 6: "soltar la nota", 5: "instrumento por mandar", 4: "volumen por mandar",
          3: "tono por mandar", 2: "envolvente de volumen en curso", 1: "envolvente del PSG / bateria", 0: "ruido"}
MODISMOS_P03 = [
    [(r"ld e,\(hl\)", "la ficha del canal siguiente"), (r"inc hl", None), (r"ld d,\(hl\)", None), (r"inc hl", None),
     (r"push de", "IX = la ficha"), (r"pop ix", None)],
    [(r"add a,a", "HL = tabla + 2 * A"), (r"add a,0?[0-9a-f]+h", None), (r"ld l,a", None), (r"adc a,0?[0-9a-f]+h", None),
     (r"sub l", None), (r"ld h,a", None)],
    [(r"add a,0?[0-9a-f]+h", "HL = tabla + A (sin tocar DE)"), (r"ld l,a", None), (r"adc a,0?[0-9a-f]+h", None),
     (r"sub l", None), (r"ld h,a", None)],
    [(r"ld c,\(ix\+000h\)", "C = el estado del canal"), (r"ld b,\(ix\+001h\)", "B = sus marcas")],
    [(r"ld \(ix\+000h\),c", "guarda el estado"), (r"ld \(ix\+001h\),b", "y las marcas")],
    [(r"ld e,a", "DE = A con su signo"), (r"rla", None), (r"sbc a,a", None), (r"ld d,a", None)],
]
RE_BIT = re.compile(r"^(bit|set|res) ([0-7]),([bc])$")
RE_IX = re.compile(r"\(ix\+0?([0-9a-f]+)h\)")


def notas(m):
    mano = os.path.join(RAIZ, "src", "%s.mano" % m)
    lineas = open(mano, encoding="utf-8").read().splitlines() if os.path.exists(mano) else []
    return os.path.join(RAIZ, "src", "%s.notes" % m), lineas


def nombres():
    """{direccion: (modulo, nombre, primera frase)} de todas las L a mano de los modulos de codigo."""
    out = {}
    for m in C.CODIGO:
        for ln in notas(m)[1]:
            p = ln.split(None, 3)
            if len(p) >= 3 and p[0] == "L":
                desc = p[3] if len(p) > 3 else ""
                out[int(p[1], 0)] = (m, p[2], re.split(r"[:;]", desc)[0].strip()[:80])
    return out


DUENOS = {}


def duenos(m, nom):
    """{variable: texto} para las globales sin nombre en VARIABLES: de que funcion (la L con nombre que la contiene)
    son, y si se guardan al entrar (los argumentos: `ld (x),hl` / `ld (x),de` en sus primeras instrucciones)."""
    func = {a: n for a, (_m, n, _d) in nom.items()}
    actual, desde, quien, arg = None, 0, {}, {}
    for ad, ins, _c in ver.lineas(m):
        if ad is None:
            continue
        if ad in func:
            actual, desde = func[ad], 0
        desde += 1
        for mr in re.finditer(r"\(0?([0-9a-f]{4})h\)", ins):
            v = int(mr.group(1), 16)
            if v < 0x8000 or v in VARIABLES or actual is None:
                continue
            quien.setdefault(v, set()).add(actual)
            if desde <= 12 and re.match(r"ld \(0?[0-9a-f]{4}h\),(hl|de|bc)$", ins):
                arg.setdefault(v, actual)
    out = {}
    for v, fs in quien.items():
        if v in arg:
            out[v] = "argumento de %s" % arg[v]
        elif len(fs) == 1:
            out[v] = "variable de %s" % next(iter(fs))
        else:
            out[v] = "variable de %s" % ", ".join(sorted(fs)[:3])
    return out


def var(v):
    return VARIABLES.get(v) or DUENOS.get(v)


def propuestas(m, nom):
    ruta, lineas = notas(m)
    hechos = set()
    for ln in lineas:
        p = ln.split(None, 2)
        if len(p) >= 2 and p[0] == "C":
            hechos.add(int(p[1], 0))
    porn = {n: a for a, (_m, n, _d) in nom.items()}
    lin = [x for x in ver.lineas(m) if x[0] is not None]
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
                if n in COMPARA and i >= 2:
                    # ld hl,(x) / ld de,n / call c_xx  ->  "x OP n"
                    a1 = RE_DIR.search(lin[i - 2][1]) if lin[i - 2][1].startswith("ld hl,(") else None
                    b1 = RE_NUM.match(lin[i - 1][1])
                    if a1 and b1 and b1.group(1) == "de":
                        izq = var(int(a1.group(1), 16)) or "0x%s" % a1.group(1).upper()
                        txt = "%s %s %d ?" % (izq, COMPARA[n], int(b1.group(2), 16))
                if txt is None:
                    txt = n + (": " + d if d else "")
        if txt is None and m == "p03":
            mi = RE_IX.search(ins)
            if mi and int(mi.group(1), 16) in CANAL:
                txt = "canal +0x%02X %s" % (int(mi.group(1), 16), CANAL[int(mi.group(1), 16)])
            mb = RE_BIT.match(ins)
            if mb and txt is None:
                tabla = BITS_C if mb.group(3) == "c" else BITS_B
                q = {"bit": "?", "set": ": si", "res": ": no"}[mb.group(1)]
                txt = "%s%s" % (tabla[int(mb.group(2))], q)
            mm2 = re.match(r"call (fm_escribe|psg_escribe|L_164A|L_1659)$", ins)
            if mm2 and txt is None:
                txt = ("FM" if "fm" in mm2.group(1) or "164A" in mm2.group(1) else "PSG") + ": registro E = D"
        if txt is None:
            for mr in RE_DIR.finditer(ins):
                v = int(mr.group(1), 16)
                if var(v):
                    txt = "0x%04X %s" % (v, var(v))
                    break
        if txt:
            out[ad] = txt
    modismos(lin, hechos, out)
    if m == "p03":
        global MODISMOS
        viejos = MODISMOS
        MODISMOS = MODISMOS_P03
        modismos(lin, hechos, out)
        MODISMOS = viejos
    return ruta, lineas, out


def main(argv):
    nom = nombres()
    vistos = {}
    for a, (_m, n, _d) in nom.items():
        if n in vistos:
            sys.exit("nombre repetido: %s en 0x%04X y 0x%04X" % (n, vistos[n], a))
        vistos[n] = a
    DUENOS.update(duenos("prog", nom))
    for m in C.CODIGO:
        ruta, lineas, out = propuestas(m, nom)
        print("%s: %d comentarios automaticos" % (m, len(out)))
        if "--escribe" in argv:
            with open(ruta, "w", encoding="utf-8", newline="\n") as f:
                f.write("\n".join(lineas + [INI] + ["C %#06x %s" % (a, t) for a, t in sorted(out.items())]) + "\n")


if __name__ == "__main__":
    main(sys.argv)
