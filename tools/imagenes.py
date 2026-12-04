#!/usr/bin/env python3
"""Los dibujos del cartucho, sacados de la ROM con los mismos pasos que el programa (cada decodificador es la rutina
del programa pasada a Python, instruccion a instruccion donde se parchea a si misma):

- pantallas de SCREEN 7 (512 x 212, 16 colores, 2 puntos por byte):
    presentacion  p07-p08, RLE de 4 bits (prog:90A7 / 90C6), paleta D907
    eleccion      p08-p0C, cada byte da dos (prog:9037 / 907D), paleta D8E7
    partida       p0C-p0E, RLE con el color de la tanda anterior (prog:90E9 / 911C), paleta 9B9F
    final_ronda   p0E-p0F, RLE de 4 bits (prog:9170 / 90C6), paleta 9BDF
- letrero        p06:0000, 1 bit comprimido (prog:80DB), 384 x 80, como lo pinta prog:812B (colores 1 y 1)
- bloques        p06:0204, los 9 cuadros de 8 x 8 de las piezas (prog:929F, 3 planos -> colores 1, 2, 4)
- letras         p06:03B4, 64 letras de 8 x 8 (prog:92D1)
- piezas         las 7 piezas con sus 4 giros (prog:B912), con su bloque

Uso:  imagenes.py [carpeta]       escribe los PNG (1:1 y, las pantallas, tambien a doble alto como se ven)
      imagenes.py coteja          cada pantalla decodificada contra la VRAM que deja su rutina en nuestro emulador
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
ROM = open(os.path.join(RAIZ, "tetris.rom"), "rb").read()
PROG = ROM[0x100:0x6000]


def pag(n, desde, cuantos, n2=None):
    """cuantos bytes desde la direccion `desde` (0x4000-0x7FFF) con la pagina n en 0x4000 y n2 en 0x6000."""
    out = bytearray()
    for k in range(cuantos):
        a = desde + k
        if a < 0x6000:
            out.append(ROM[n * 0x2000 + a - 0x4000])
        else:
            out.append(ROM[(n2 if n2 is not None else n) * 0x2000 + a - 0x6000])
    return bytes(out)


def paleta(a):
    """16 colores de la RAM del programa (0RRR0BBB, 00000GGG) a RGB de 8 bits."""
    out = []
    for i in range(16):
        rb, g = PROG[a - 0x8000 + 2 * i], PROG[a - 0x8000 + 2 * i + 1]
        r, b, g = (rb >> 4) & 7, rb & 7, g & 7
        out.append(tuple((x * 255 + 3) // 7 for x in (r, g, b)))
    return out


# ---------------------------------------------------------------- decodificadores
def crudo(datos):
    """prog:907D: cada byte da dos: el nibble alto doble y el nibble bajo doble."""
    out = bytearray()
    for b in datos:
        hi, lo = b & 0xF0, b & 0x0F
        out.append(hi | hi >> 4)
        out.append(lo << 4 | lo)
    return bytes(out)


def rle(datos):
    """prog:90C6: nibble bajo = color (en los dos puntos del byte), nibble alto = cuantas veces (0 = 16)."""
    out = bytearray()
    for b in datos:
        c = b & 0x0F
        n = b >> 4 or 16
        out += bytes([c << 4 | c]) * n
    return bytes(out)


def rle2(datos):
    """prog:911C, paso a paso. Cada byte: nibble bajo = color, alto = cuantas (0 = 16). El byte que sale lleva en su
    nibble alto el color de la tanda anterior (9161, parcheado desde 9137) y en el bajo el de la tanda en curso."""
    out = bytearray()
    m9137 = m9161 = 0
    i = 0
    de = len(datos)

    def lee():
        nonlocal i
        b = datos[i]
        i += 1
        c = b & 0x0F
        sw = ((b << 4) | (b >> 4)) & 0xFF
        return c, sw & 0xF0, (sw & 0x0F) or 16

    # 911C
    c, m9137, b = lee()
    estado = "9136"
    while True:
        if estado == "9136":
            m9161 = m9137
            b = (b - 1) & 0xFF
            if b != 0:
                estado = "9160"
                continue
            de -= 1
            if de <= 0:
                return bytes(out)
            c, m9137, b = lee()
            estado = "9160"
            continue
        # 9160
        out.append(m9161 | c)
        b = (b - 1) & 0xFF
        if b != 0:
            estado = "9136"
            continue
        de -= 1
        if de <= 0:
            return bytes(out)
        c, m9137, b = lee()
        estado = "9136"


def bits(datos):
    """prog:80DB: cada byte, 7 bits de cuenta y 1 de valor; los bits se juntan en bytes (el primero arriba)."""
    out = bytearray()
    acc, mask = 0, 0x80
    for b in datos:
        if b == 0:
            break
        v, n = b & 1, b >> 1
        for _ in range(n):
            if v:
                acc |= mask
            mask >>= 1
            if mask == 0:
                out.append(acc)
                acc, mask = 0, 0x80
    return bytes(out)


PANTALLAS = {
    "presentacion": (lambda: rle(pag(7, 0x4000, 0x366D, 8)), 0xD907),
    "eleccion": (lambda: crudo(pag(8, 0x568F, 0x2971, 9) + pag(0x0A, 0x4000, 0x4000, 0x0B) + pag(0x0C, 0x4000, 0x8F)),
                 0xD8E7),
    "partida": (lambda: rle2(pag(0x0C, 0x408F, 0x3F71, 0x0D)) + rle2(pag(0x0E, 0x4000, 0x1508)), 0x9B9F),
    "final_ronda": (lambda: rle(pag(0x0E, 0x5510, 0x26D4, 0x0F)), 0x9BDF),
}


def pantalla(nombre):
    f, pal = PANTALLAS[nombre]
    return f(), paleta(pal)


def png_pantalla(vram, pal, ruta, alto=212):
    from PIL import Image
    im = Image.new("RGB", (512, alto))
    px = im.load()
    for y in range(alto):
        for xb in range(256):
            k = y * 256 + xb
            v = vram[k] if k < len(vram) else 0
            px[2 * xb, y] = pal[v >> 4]
            px[2 * xb + 1, y] = pal[v & 15]
    im.save(ruta)
    im.resize((512, alto * 2), Image.NEAREST).save(ruta.replace(".png", "_tele.png"))
    return im


def escribe(carpeta):
    from PIL import Image
    os.makedirs(carpeta, exist_ok=True)
    for n in PANTALLAS:
        v, pal = pantalla(n)
        png_pantalla(v, pal, os.path.join(carpeta, "pantalla_%s.png" % n))
    pal = paleta(0x81D8)
    # el letrero: 0x50 filas de 0x30 bytes (384 puntos), tinta 1 sobre fondo 1 (prog:8116 pide el color 0x11):
    # aqui, para verlo, tinta blanca sobre negro
    let = bits(pag(6, 0x4000, 0x1DD))
    im = Image.new("RGB", (384, 80))
    for y in range(80):
        for xb in range(48):
            b = let[y * 48 + xb]
            for k in range(8):
                im.putpixel((xb * 8 + k, y), (255, 255, 255) if b & (0x80 >> k) else (0, 0, 0))
    # a doble alto, como en la tele (cada bit es un punto de SCREEN 7)
    im.resize((384, 160), Image.NEAREST).save(os.path.join(carpeta, "letrero.png"))
    # los bloques (prog:929F/87D0): 3 planos de 16 bytes, 2 bytes por fila: 16 x 8 puntos de SCREEN 7; el plano 1
    # pone el color 1, el 2 el 2 y el 3 el 4 (colores de la paleta de la partida, 9B9F)
    pal_p = paleta(0x9B9F)
    blq = [bloque(n) for n in range(9)]
    im = Image.new("RGB", (9 * 20, 12), (60, 60, 60))
    for n in range(9):
        for y in range(8):
            for x in range(16):
                im.putpixel((n * 20 + 2 + x, 2 + y), pal_p[blq[n][y][x]])
    im.save(os.path.join(carpeta, "bloques.png"))
    im.resize((im.width * 3, im.height * 6), Image.NEAREST).save(os.path.join(carpeta, "bloques_x3.png"))
    # las letras (prog:92D1/92F1): 16 bytes cada una, 2 por fila: 16 x 8 puntos
    let = pag(6, 0x43B4, 64 * 16)
    im = Image.new("RGB", (32 * 18, 2 * 10), (0, 0, 0))
    for n in range(64):
        b = let[n * 16:(n + 1) * 16]
        for y in range(8):
            for x in range(16):
                if (b[y * 2 + x // 8] >> (7 - x % 8)) & 1:
                    im.putpixel(((n % 32) * 18 + 1 + x, (n // 32) * 10 + 1 + y), (255, 255, 255))
    im.save(os.path.join(carpeta, "letras.png"))
    im.resize((im.width, im.height * 2), Image.NEAREST).save(os.path.join(carpeta, "letras_tele.png"))
    # las piezas: las 7 con sus 4 giros (prog:B912), cada cuadro con el bloque de su color (pieza + 1, prog:C7CB)
    nombres = "OISZLJT"
    im = Image.new("RGB", (4 * 70 + 10, 7 * 38 + 6), (0, 0, 0))
    for k in range(7):
        for r in range(4):
            dib = PROG[w(0xB912 + 2 * (4 * k + r)) - 0x8000:][:16]
            for cy in range(4):
                for cx in range(4):
                    if dib[cy * 4 + cx]:
                        for y in range(8):
                            for x in range(16):
                                im.putpixel((8 + r * 70 + cx * 16 + x, 4 + k * 38 + cy * 8 + y), pal_p[blq[k + 1][y][x]])
    im.save(os.path.join(carpeta, "piezas.png"))
    im.resize((im.width, im.height * 2), Image.NEAREST).save(os.path.join(carpeta, "piezas_tele.png"))


def w(a):
    return PROG[a - 0x8000] | PROG[a - 0x8000 + 1] << 8


def bloque(n):
    """El bloque n como 8 filas de 16 colores (0-7)."""
    b = pag(6, 0x4204 + n * 0x30, 0x30)
    out = []
    for y in range(8):
        fila = []
        for x in range(16):
            c = 0
            for p in range(3):
                if (b[p * 16 + y * 2 + x // 8] >> (7 - x % 8)) & 1:
                    c |= (1, 2, 4)[p]
            fila.append(c)
        out.append(fila)
    return out


def coteja():
    """Cada pantalla, decodificada aqui, contra la VRAM que deja su rutina corriendo en nuestro emulador."""
    sys.path.insert(0, AQUI)
    from tetris_run import Tetris
    rutinas = {"presentacion": 0x90A7, "eleccion": 0x9037, "partida": 0x90E9, "final_ronda": 0x9170}
    for nombre, pc in rutinas.items():
        g = Tetris()
        g.apunta = False
        g.arranca()
        g.cuadros(200)                                   # el programa ya en la RAM
        g.rutina(pc)
        v, _ = pantalla(nombre)
        vram = bytes(g.vdp.vram[0:len(v)])
        distintos = sum(1 for a, b in zip(v, vram) if a != b)
        print("%-13s %6d bytes, distintos de la VRAM del emulador: %d" % (nombre, len(v), distintos))


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "coteja":
        coteja()
    else:
        escribe(sys.argv[1] if len(sys.argv) > 1 else os.path.join(RAIZ, "work", "imagenes"))
