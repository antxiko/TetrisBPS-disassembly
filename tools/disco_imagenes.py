#!/usr/bin/env python3
"""Las imagenes del disquete (v2), sacadas de sus bytes con los pasos del programa, a work/imagenes:

  ronda_<r>.png         las seis fotos del final de ronda (bloques 0x50 + r * 14, prog:63CB imagen_cruda): SCREEN 8,
                        256 x 212, un byte por punto (GGGRRRBB); _tele.png al doble, como se ven
  disco_presentacion    la presentacion (bloques 22-27, parejas cuantas/byte, prog:B7B9) con la paleta A631
  disco_eleccion        la eleccion (bloques 8-21 sin comprimir, prog:B6E6) con la paleta A611
  disco_bps             la pantalla de BPS del arranque (bloque 50, parejas, cargador:025B) con la paleta del
                        cargador (02BC); 200 lineas
Las de SCREEN 7 (512 x 212, dos puntos por byte) llevan su _tele.png a doble alto.

Uso: disco_imagenes.py [carpeta]
"""
import os
import sys

from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DSK = os.path.join(RAIZ, "tetris_v2.dsk")


def dsk():
    return open(DSK, "rb").read()


def bloques(d, b, n):
    return d[b * 4096:(b + n) * 4096]


def parejas(src):
    """(cuantas, byte) hasta una cuenta 0: prog:B7E2 y cargador:0276."""
    out = bytearray()
    i = 0
    while src[i] != 0:
        out += bytes([src[i + 1]]) * src[i]
        i += 2
    return bytes(out)


def paleta(datos):
    """16 colores de 2 bytes (0RRR0BBB, 00000GGG) a RGB."""
    return [(((datos[2 * i] >> 4) & 7) * 255 // 7, (datos[2 * i + 1] & 7) * 255 // 7, (datos[2 * i] & 7) * 255 // 7)
            for i in range(16)]


def screen7(v, pal, lineas):
    im = Image.new("RGB", (512, lineas))
    px = im.load()
    for y in range(lineas):
        for x in range(256):
            b = v[y * 256 + x]
            px[2 * x, y] = pal[b >> 4]
            px[2 * x + 1, y] = pal[b & 15]
    return im


def screen8(v):
    im = Image.new("RGB", (256, 212))
    px = im.load()
    az = (0, 2, 4, 7)
    for y in range(212):
        for x in range(256):
            b = v[y * 256 + x]
            px[x, y] = (((b >> 2) & 7) * 255 // 7, ((b >> 5) & 7) * 255 // 7, az[b & 3] * 255 // 7)
    return im


def guarda(im, carpeta, nombre, tele):
    im.save(os.path.join(carpeta, nombre + ".png"))
    im.resize(tele, Image.NEAREST).save(os.path.join(carpeta, nombre + "_tele.png"))


def main(argv):
    carpeta = argv[1] if len(argv) > 1 else os.path.join(RAIZ, "work", "imagenes")
    os.makedirs(carpeta, exist_ok=True)
    d = dsk()
    prog = bloques(d, 55, 6)                       # el programa: 0x6000-0xBFFF
    carg = bloques(d, 1, 1)                        # el cargador: 0x0100-0x10FF
    for r in range(6):
        guarda(screen8(bloques(d, 0x50 + 14 * r, 14)), carpeta, "ronda_%d" % r, (512, 424))
    pal = paleta(prog[0xA631 - 0x6000:])
    guarda(screen7(parejas(bloques(d, 22, 6)), pal, 212), carpeta, "disco_presentacion", (512, 424))
    pal = paleta(prog[0xA611 - 0x6000:])
    guarda(screen7(bloques(d, 8, 14), pal, 212), carpeta, "disco_eleccion", (512, 424))
    pal = paleta(carg[0x02BC - 0x0100:])
    guarda(screen7(parejas(bloques(d, 50, 1)), pal, 200), carpeta, "disco_bps", (512, 400))
    print("imagenes del disco en", carpeta)


if __name__ == "__main__":
    main(sys.argv)
