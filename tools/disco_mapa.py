#!/usr/bin/env python3
"""El mapa del disquete (v2): los 1440 sectores, cada tramo con lo que es y quien lo lee. Los modulos de codigo
(tools/disco_modulos.py) tienen su listado; lo demas se explica aqui. El disco va por BLOQUES de 4 KB (8 sectores):
el bloque n son los sectores 8n a 8n+7.

Medido: las lecturas de tools/disco_run.py en las pasadas de tools/disco_cobertura.py (work/cob_disco.json) y las
llamadas del programa con su numero de bloque (prog:7421, 63CB, A1E2, 65C7, 6024, 6030, BAA3-BABB, 7803, BA37;
cargador:0161, 0168, 018C-01CB).

Uso: disco_mapa.py            el mapa y la comprobacion: cada sector explicado una vez (sale con 1 si no)
     disco_mapa.py sha        el sha256 del disco
"""
import hashlib
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import disco_modulos as DM  # noqa: E402

SHA = "c270bb000650e7460c39c6fe1a0fdf1ae9c0762841c4efcd7306f4cd5a1bb077"
DSK = os.path.join(RAIZ, "tetris_v2.dsk")

# (primer sector, sectores, nombre, que es)
MAPA = [
    (1, 6, "restos_fat", "Donde un disco con ficheros lleva las dos FAT: aqui no hay FAT (el disco no tiene ficheros). "
     "Bytes 0x11, 0x71 y 0x70 con forma de puntos de SCREEN 7: lo que habia en la memoria al grabar. Nadie los lee"),
    (7, 1, "directorio", "El primer sector del directorio: ceros (ningun fichero). Nadie lo lee"),
    (16, 24, "vacio_2_4", "Bloques 2-4: sin grabar (0xE5, el relleno del formateo)"),
    (40, 1, "vacio_40", "Sin grabar (0xE5)"),
    (41, 1, "sector41", "EL SECTOR DE LA PROTECCION (pista 2, cara 0, sector 6): 100 bytes 0xE5 y luego el relleno de "
     "la pista (00, 4E...), una cabecera de sector entera (A1 A1 A1 FE 02 00 07 02: la del sector siguiente) y su "
     "marca de datos (A1 A1 A1 FB) con \"HPR-0006\" detras, en +0xF0. Un sector largo que se mete en el siguiente: "
     "suma 0xE9 y la firma en su sitio, lo que busca la rutina de errores (cargador:0BA7, prog:ACD2)"),
    (42, 1, "sector42", "El sector siguiente (pista 2, cara 0, sector 7): \"HPR-0006\" y 0xE5. Es el que la "
     "cabecera de dentro del sector 41 anuncia"),
    (43, 21, "vacio_43_63", "El resto del bloque 5 y los bloques 6-7: sin grabar (0xE5)"),
    (64, 112, "imagen_eleccion", "Bloques 8-21: la pantalla de eleccion sin comprimir, SCREEN 7 (512 x 212, dos puntos "
     "por byte): 13 bloques de 16 lineas y uno de 4 (prog:7421 imagen_cruda con HL = 8); detras, lo que sobra del "
     "ultimo bloque"),
    (176, 48, "imagen_presentacion", "Bloques 22-27: la presentacion en parejas (cuantas veces, que byte) hasta una "
     "cuenta 0 (prog:A1E2, imagen_rle_disco con 6 bloques): 21812 bytes que dan las 212 lineas; detras, restos"),
    (224, 64, "franja_sin_leer", "Bloques 28-35: unas 128 lineas sin comprimir con el horizonte de cupulas, que nadie "
     "lee (ningun numero de bloque del programa ni del cargador las pide)"),
    (288, 56, "imagen_partida", "Bloques 36-42: la pantalla de la partida en parejas (prog:65C7, 7 bloques): 27892 "
     "bytes que dan las 212 lineas; detras, restos"),
    (344, 56, "partida_cruda_sin_leer", "Bloques 43-49: la parte baja de la pantalla de la partida (marcadores y "
     "horizonte) sin comprimir, que nadie lee. Los sectores 376-399 (bloques 47-49) son lo unico en que el volcado "
     "\"(JP)(en)\" se diferencia de este"),
    (400, 8, "pantalla_bps", "Bloque 50: la pantalla de BPS del arranque en parejas (cargador:015E): 2140 bytes que "
     "dan 200 lineas; detras, restos"),
    (408, 32, "letrero_crudo", "Bloques 51-54: el letrero de BPS (las letras grandes que el cartucho pinta de su "
     "dibujo de 1 bit) en SCREEN 7 sin comprimir, con ceros delante; nadie lo lee"),
    (488, 48, "tramado_sin_leer", "Bloques 61-66: puntos de dos colores alternos (un tramado) con una tira de letras "
     "arriba; nadie los lee"),
    (536, 8, "bloques_letras", "Bloque 67: los bloques de las piezas (+0x004, 432 bytes) y las letras (+0x1B4, 1024 "
     "bytes), los mismos bytes que la pagina 6 del cartucho; el cargador lo lee en 0x4000 (0168) y el programa lo usa de alli "
     "(bloques_a_vram, fuente_a_vram2)"),
    (544, 96, "relleno_68_79", "Bloques 68-79: bytes 0x40, sin usar"),
    (640, 672, "fotos_rondas", "Bloques 80-163: LAS SEIS FOTOS DEL FINAL DE RONDA en SCREEN 8 (256 x 212, un byte por "
     "punto GGGRRRBB), 14 bloques cada una desde el bloque 0x50 + ronda * 14 (prog:63CB, imagen_cruda): 54272 bytes "
     "de imagen y 3072 de lineas que no se ven"),
    (1328, 56, "canciones", "Bloques 166-172: las siete canciones (TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B, "
     "HIGH SCORE), una por bloque, para el motor en 0x4000 (prog:BA37 bloque 0xA5 + cancion; BAA3-BABB las tres de la "
     "partida en 0x1000-0x3FFF; 7803 las siete a la VRAM para la prueba de sonido)"),
    (1384, 8, "cancion_173", "Bloque 173: HIGH SCORE otra vez, con otros dos punteros de entrada en la cabecera; "
     "no se lee en ninguna pasada (las canciones van de la 1 a la 7: bloques 166-172) ni lo pide ningun numero del programa"),
    (1392, 48, "relleno_174_179", "Bloques 174-179: bytes 0x40, sin usar"),
]


def todos():
    out = [(v[0], v[1], m, v[3]) for m, v in DM.MODULOS.items()]
    out += MAPA
    return sorted(out)


def comprueba():
    t = todos()
    fallos = []
    s = 0
    for ini, n, nom, _ in t:
        if ini != s:
            fallos.append("hueco o solape en el sector %d (%s empieza en %d)" % (s, nom, ini))
        s = ini + n
    if s != 1440:
        fallos.append("acaba en el sector %d, no en 1440" % s)
    return fallos


def main(argv):
    d = open(DSK, "rb").read()
    if len(argv) > 1 and argv[1] == "sha":
        print(hashlib.sha256(d).hexdigest())
        return
    for ini, n, nom, que in todos():
        print("%4d-%4d (%3d)  %-24s %s" % (ini, ini + n - 1, n, nom, que[:90]))
    f = comprueba()
    for x in f:
        print("FALLO:", x)
    print("== sectores explicados: %d de 1440, %s" % (sum(n for _, n, _, _ in todos()), "sin huecos" if not f else
                                                         "CON FALLOS"))
    sys.exit(1 if f else 0)


if __name__ == "__main__":
    main(sys.argv)
