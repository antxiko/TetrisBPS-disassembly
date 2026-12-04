"""Lo que la maquinaria (tools/trazar.py) necesita saber de ESTE cartucho. Todo medido en los bytes de la ROM.

MegaROM de 128 KB con mapper ASCII de 8 KB (la base de juegos de openMSX lo da asi para este sha1): 16 paginas de
8 KB; la que se ve en 0x4000 la elige una escritura en 0x6000, la de 0x6000 una en 0x6800 (0x7000 y 0x7800 no se
usan: en 0x8000-0xFFFF hay RAM).
  - El arranque (p00:4010) pone la RAM en la pagina 2 del Z80 (ENASLT, 0x8000) y copia la ROM 0x0100-0x5FFF a
    0x8000-0xDEFF (tres tandas: paginas 0, 1 y 2 vistas en 0x6000). Luego `jp 8000`: el programa entero corre en
    la RAM.
  - Las paginas 3-15 son datos (graficos, musica, textos) que el programa ve en 0x4000/0x6000 y copia o
    descomprime.
Modulos: "arranque" (ROM 0x0000-0x00FF, en 0x4000), "prog" (ROM 0x0100-0x5FFF, en 0x8000), "p03" (el motor de
musica, en 0x1000) y una pagina de datos por cada pagina 4-15 ("p04".."p15", en 0x4000).
"""
TAM = 0x2000

# Modulos: nombre -> (desplazamiento en la ROM, bytes, org)
MODULOS = {
    "arranque": (0x0000, 0x0100, 0x4000),
    "prog": (0x0100, 0x5F00, 0x8000),
}
for _p in range(3, 16):
    MODULOS["p%02d" % _p] = (_p * TAM, TAM, 0x4000)
# La pagina 3 entera la copia prog:81B9 a 0x1000-0x2FFF (RAM en la pagina 0 del Z80): el motor de musica de Goblin
# Sound (entradas 0x1000 y 0x1003) y sus datos. Se traza en 0x1000.
MODULOS["p03"] = (3 * TAM, TAM, 0x1000)
ORDEN = ["arranque", "prog"] + ["p%02d" % p for p in range(3, 16)]
CODIGO = ["arranque", "prog", "p03"]

# Tablas de saltos: (modulo, pc del salto, tabla, entradas, bytes por entrada, desplazamiento de la palabra).
TABLAS = [
    # prog:9594 `call DE69` (el switch del compilador de C): detras van las palabras de los casos hasta un 0000, y
    # despues el caso por defecto. L = el caso.
    ("prog", 0x9594, 0x9597, 7, 2, 0),
    # p03:1144 la orden al motor (A < 16) elige una de las 16 fichas de 4 bytes de p03:1264: la primera palabra es
    # la rutina que corre al momento (1157 `jp (hl)`), la segunda la que corre en cola (11A0).
    ("p03", 0x1157, 0x1264, 16, 4, 0),
    ("p03", 0x11A0, 0x1264, 16, 4, 2),
    # p03:1795 los comandos 0x70-0x7F de la partitura: 16C5 + 2*A = p03:17A5, 16 palabras; `push de / ret`.
    ("p03", 0x17A4, 0x17A5, 16, 2, 0),
]

# Rutinas que llevan una tabla de palabras pegada detras del call y no vuelven alli: modulo -> {destino}.
DESPACHA = {"prog": {0xDE69}}
