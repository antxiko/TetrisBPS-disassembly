#!/usr/bin/env python3
"""Las canciones del cartucho leidas como las lee el motor (p03): cada bloque de 4 KB que prog:8E89 copia a 0x3000,
su tabla (0x3000: arreglo de FM, 0x3002: arreglo de PSG), las pistas de cada arreglo (canal y direccion, hasta 0xFF)
y cada pista byte a byte siguiendo llamadas (F0), saltos (F1) y condiciones (F4), con las envolventes que pone
(FA tono, FB volumen). Lo que no se toca en ninguna lectura no es de la cancion.

Las longitudes de cada orden salen de su rutina en p03 (partitura 16B7, tabla 17A5; envolventes 2389 y 2631).

Uso:  canciones.py            por cancion: pistas, bytes usados y su tramo en la ROM; ordenes que aparecen
      canciones.py ordenes    y cuantas veces sale cada orden
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = 0x3000

# prog:8E89: la cancion n (9422) -> (pagina en 0x4000, direccion, pagina en 0x6000 o None)
COPIAS = {0: (5, 0x53E0, None), 1: (5, 0x49F0, 6), 2: (3, 0x5B20, 4), 3: (4, 0x5340, None), 4: (4, 0x4830, None),
          5: (4, 0x5AF0, 5), 6: (5, 0x4230, None)}
NOMBRES = {0: "HIGH SCORE (la 7: el caso por defecto)", 1: "TITLE", 2: "TECHNOTRIS", 3: "KARINKA", 4: "TROIKA", 5: "RE.A", 6: "RE.B"}

# longitud de cada orden de la partitura (F0-FE); F0/F1/F4 se siguen aparte
LARGO = {0xF0: 3, 0xF1: 3, 0xF2: 1, 0xF3: 3, 0xF4: 4, 0xF5: 1, 0xF6: 3, 0xF7: 2, 0xF8: 2, 0xF9: 2, 0xFA: 3,
         0xFB: 3, 0xFC: 1, 0xFD: 1, 0xFE: 1}


def rom():
    return open(os.path.join(RAIZ, "tetris.rom"), "rb").read()


def bloque(d, n):
    """Los 4 KB que quedan en 0x3000 y, para cada byte, de que byte de la ROM vienen."""
    p4, a, p6 = COPIAS[n]
    out, orig = bytearray(), []
    for k in range(0x1000):
        x = a + k
        if x < 0x6000:
            o = p4 * 0x2000 + x - 0x4000
        else:
            o = (p6 if p6 is not None else -1) * 0x2000 + x - 0x6000
        if o < 0:
            out.append(0)
            orig.append(None)
        else:
            out.append(d[o])
            orig.append(o)
    return bytes(out), orig


class Lector:
    def __init__(self, b):
        self.b = b
        self.usado = set()
        self.ordenes = {}
        self.envs_t, self.envs_v = set(), set()
        self.ff = []

    def byte(self, a):
        self.usado.add(a)
        return self.b[a - BASE]

    def pista(self, a, visto=None):
        visto = visto if visto is not None else set()
        pila = [a]
        while pila:
            a = pila.pop()
            while BASE <= a < BASE + 0x1000 and a not in visto:
                visto.add(a)
                c = self.byte(a)
                if c < 0xC0 or 0xD8 <= c < 0xF0:
                    self.byte(a + 1)
                    a += 2
                    continue
                if c < 0xD8:
                    a += 1
                    continue
                self.ordenes[c] = self.ordenes.get(c, 0) + 1
                if c == 0xFF:
                    self.ff.append(a)
                    break
                n = LARGO[c]
                for k in range(1, n):
                    self.byte(a + k)
                w = self.b[a + 1 - BASE] | self.b[a + 2 - BASE] << 8 if n >= 3 else None
                if c == 0xF0:
                    pila.append(w)
                elif c == 0xF1:
                    pila.append(w)
                    break
                elif c == 0xF2:
                    break
                elif c == 0xF4:
                    off = self.b[a + 3 - BASE]
                    pila.append(a + 4 + (off - 256 if off > 127 else off))
                elif c == 0xFA and w:
                    self.env(w, tono=True)
                elif c == 0xFB and w:
                    self.env(w, tono=False)
                a += n

    def env(self, a, tono):
        (self.envs_t if tono else self.envs_v).add(a)
        visto = set()
        while BASE <= a < BASE + 0x1000 and a not in visto:
            visto.add(a)
            c = self.byte(a)
            if 0xE0 <= c < 0xF0:
                n = 2 if tono else 1
            elif c == 0:
                return
            elif c < 0xE0:
                n = 2
            elif c == 0xFF:
                return
            elif c == 0xFE:
                self.byte(a + 1)
                off = self.b[a + 1 - BASE]
                a = a + 2 + (off - 256 if off > 127 else off)
                continue
            elif c == 0xFD:
                n = 3
                off = self.b[a + 2 - BASE]
                for k in (1, 2):
                    self.byte(a + k)
                self.env_salto = a + 3 + (off - 256 if off > 127 else off)
            elif tono and c == 0xFC:
                n = 3
            elif not tono and c == 0xF0:
                n = 3
            elif not tono and c == 0xF1:
                n = 1
            elif not tono and c == 0xF2:
                n = 5 if self.b[a + 2 - BASE] & 0x40 else 3
            else:
                n = 1
            for k in range(1, n):
                self.byte(a + k)
            a += n


def lee(d, n):
    b, orig = bloque(d, n)
    L = Lector(b)
    pistas = {}
    for k, nom in ((0, "FM"), (2, "PSG")):
        for j in range(2):
            L.byte(BASE + k + j)
        lst = b[k] | b[k + 1] << 8
        a = lst
        pistas[nom] = []
        while True:
            c = L.byte(a)
            if c == 0xFF:
                break
            p = L.byte(a + 1) | L.byte(a + 2) << 8
            pistas[nom].append((c, p))
            L.pista(p)
            a += 3
    return b, orig, L, pistas


def duracion(b, a, tempo=0xCC):
    """Lo que dura una pista desde a, en unidades del motor (la duracion de cada nota o silencio: 1719 nota
    (byte >> 2) + 1, 16FD nota larga 2 * (byte - 0xD8) + bit 0 del siguiente + 1, 16EA silencio byte - 0xBF, F5
    silencio 0x30), siguiendo llamadas (F0) hasta el salto (F1) o el fin (F2 sin vuelta). Vuelve (unidades hasta el
    salto, destino del salto o None, unidades desde el destino hasta el salto, tempo puesto con F6 o None)."""
    total, marcas, pila, tempo6 = 0, {}, [], None
    while True:
        marcas.setdefault(a, total)
        c = b[a - BASE]
        if c < 0xC0:
            total += (c >> 2) + 1
            a += 2
        elif c < 0xD8:
            total += c - 0xBF
            a += 1
        elif c < 0xF0:
            total += 2 * (c - 0xD8) + (b[a + 1 - BASE] & 1) + 1
            a += 2
        elif c == 0xF0:
            pila.append(a + 3)
            a = b[a + 1 - BASE] | b[a + 2 - BASE] << 8
        elif c == 0xF1:
            dst = b[a + 1 - BASE] | b[a + 2 - BASE] << 8
            return total, dst, total - marcas.get(dst, 0), tempo6
        elif c == 0xF2:
            if not pila:
                return total, None, 0, tempo6
            a = pila.pop()
        elif c == 0xF5:
            total += 0x30
            a += 1
        elif c == 0xF6:
            tempo6 = b[a + 1 - BASE] | b[a + 2 - BASE] << 8
            a += 3
        else:
            a += LARGO[c]


def tramos(orig, usado):
    roms = sorted(orig[a - BASE] for a in usado if orig[a - BASE] is not None)
    out = []
    for o in roms:
        if out and o == out[-1][1]:
            out[-1][1] = o + 1
        else:
            out.append([o, o + 1])
    return out


def main(argv):
    d = rom()
    for n in sorted(COPIAS):
        b, orig, L, pistas = lee(d, n)
        tr = tramos(orig, L.usado)
        hasta = max(L.usado)
        print("cancion %d (%s): FM %d pistas, PSG %d pistas; %d bytes usados, 0x3000-0x%04X; ROM %s; FF %s" % (
            n, NOMBRES[n], len(pistas["FM"]), len(pistas["PSG"]), len(L.usado), hasta,
            " ".join("%05X-%05X" % (a, z - 1) for a, z in tr), L.ff))
        for nom in ("FM", "PSG"):
            c, p = pistas[nom][0]
            tot, dst, vuelta, t6 = duracion(b, p)
            t = t6 or 0xCC
            print("    %s pista 0 (canal %d): %d unidades; vuelta %s: %d unidades = %.1f cuadros (tempo 0x%X)" % (
                nom, c, tot, "%04X" % dst if dst else "no (acaba)", vuelta, vuelta * 256 / t, t))
        if len(argv) > 1 and argv[1] == "ordenes":
            print("   ", {hex(k): v for k, v in sorted(L.ordenes.items())})


if __name__ == "__main__":
    main(sys.argv)
