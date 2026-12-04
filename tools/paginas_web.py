#!/usr/bin/env python3
"""Las paginas de la web (docs/*.md en ingles, docs/es/*.md en castellano) y sus ficheros, desde lo medido:
tools/imagenes.py (work/imagenes), gif_juego.py (work/gif), musica.py (work/mp3, work/musica/coteja*.log),
canciones.py (las vueltas), las tablas de la ROM.

Uso:  paginas_web.py ficheros      copia las imagenes, los GIF y los MP3 a docs/
      paginas_web.py paginas       escribe las paginas .md
"""
import os
import re
import shutil
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
DOCS = os.path.join(RAIZ, "docs")
IMG = os.path.join(DOCS, "imagenes")
MUS = os.path.join(DOCS, "musica")
W = os.path.join(RAIZ, "work")
ROM = open(os.path.join(RAIZ, "tetris.rom"), "rb").read()
PROG = ROM[0x100:0x6000]

GIFS = ["presentacion", "demostracion", "demostracion_nivel5"]
# la orden de musica (0x9422) -> (nombre en la prueba de sonido, donde suena)
CANCIONES = [
    (1, "TITLE", "la presentaci&oacute;n (D4B1)", "the title screen (D4B1)"),
    (2, "TECHNOTRIS", "la partida, si se elige (y la pantalla de elecci&oacute;n, A9B9)",
     "the game, if chosen (and the selection screen, A9B9)"),
    (3, "KARINKA", "la partida, si se elige", "the game, if chosen"),
    (4, "TROIKA", "la partida, si se elige", "the game, if chosen"),
    (5, "RE.A", "el final de la &uacute;ltima ronda (96D0)", "the end of the last round (96D0)"),
    (6, "RE.B", "el final de las otras rondas (96D9)", "the end of the other rounds (96D9)"),
    (7, "HIGH SCORE", "la prueba de sonido (el caso por defecto de 8E89)",
     "the sound test (the default case of 8E89)"),
]


def w(a):
    return PROG[a - 0x8000] | PROG[a - 0x8000 + 1] << 8


def ficheros():
    from PIL import Image
    os.makedirs(IMG, exist_ok=True)
    os.makedirs(MUS, exist_ok=True)
    for f in os.listdir(os.path.join(W, "imagenes")):
        if f.endswith(".png"):
            shutil.copy(os.path.join(W, "imagenes", f), os.path.join(IMG, f))
    # el logotipo de la portada: lo alto de la pantalla de la presentacion (el rotulo que pinta el cartucho),
    # sacado de la ROM, a doble alto como se ve en la tele
    im = Image.open(os.path.join(W, "imagenes", "pantalla_presentacion.png")).crop((0, 0, 512, 76))
    im.resize((512, 152), Image.NEAREST).save(os.path.join(IMG, "logotipo.png"))
    for g in GIFS:
        r = os.path.join(W, "gif", g + ".gif")
        if os.path.exists(r):
            shutil.copy(r, os.path.join(IMG, g + ".gif"))
    for f in os.listdir(os.path.join(W, "mp3")):
        shutil.copy(os.path.join(W, "mp3", f), os.path.join(MUS, f))


def escribe(ruta, texto):
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        f.write(texto.strip() + "\n")
    print("  " + ruta)


def dos(nombre_en, nombre_es, en, es):
    escribe(os.path.join(DOCS, nombre_en), en)
    escribe(os.path.join(DOCS, "es", nombre_es), es)


def img(nombre, alt, es):
    pre = "../" if es else ""
    return "![%s](%simagenes/%s)" % (alt, pre, nombre)


def grande(nombre, alt, es):
    """La version que se ve (doble alto, como en la tele) enlazada a la real 1:1."""
    pre = "../" if es else ""
    tele = nombre.replace(".png", "_tele.png")
    return "[![%s](%simagenes/%s)](%simagenes/%s)" % (alt, pre, tele, pre, nombre)


# ------------------------------------------------------------------------------------------------ medidas
def esperas():
    return [w(0xB7BA + 2 * i) for i in range(10)]


def basura():
    return [w(0xB7A6 + 2 * i) for i in range(6)]


def cotejos():
    n = d = 0
    for f in ("coteja.log", "coteja_title.log"):
        for ln in open(os.path.join(W, "musica", f), encoding="utf-8"):
            m = re.search(r"comparados (\d+), distintos (\d+)", ln)
            if m:
                n += 1
                d += int(m.group(2))
    return n, d


def vueltas():
    import canciones as K
    out = {}
    for n in range(1, 8):
        b, orig, L, pistas = K.lee(ROM, 0 if n == 7 else n)
        for clase, nom in (("fm", "FM"), ("psg", "PSG")):
            tempo, tot, vuelta = 0xCC, 0, 0
            for c, p in pistas[nom]:
                t, dst, v, t6 = K.duracion(b, p)
                if t6:
                    tempo = t6
                if t > tot:
                    tot, vuelta = t, v
            out[(n, clase)] = (tot, vuelta, tempo, len(pistas[nom]))
    return out


def cuadros(espera):
    return -(-espera // 9)


# ------------------------------------------------------------------------------------------------ paginas
def el_juego():
    esp = esperas()
    bas = basura()
    fila_es = " | ".join("%d" % e for e in esp)
    fila_cu = " | ".join("%d" % cuadros(e) for e in esp)
    es = f"""# El juego

*Tetris* de **Bullet-Proof Software** (BPS) para MSX2, de 1988, en un cartucho de 128 KB. El de siempre: piezas de cuatro cuadros que caen en un pozo de 10 de ancho; las filas completas desaparecen. Esta versión lo organiza en **seis rondas de diez fases**, cada fase pide **25 líneas** y se juega con **3 vidas**.

{grande("pantalla_presentacion.png", "La pantalla de la presentación", True)}

*La presentación, sacada de la ROM (páginas 7 y 8) con los pasos del propio programa. Pulsa para verla a tamaño real (512 x 212, los puntos de SCREEN 7).*

{img("presentacion.gif", "La presentación con los créditos pasando", True)}

*La presentación corriendo en nuestro emulador, al ritmo del MSX: la música TITLE y los créditos pasando en la ventana.*

## Cómo se juega

Las teclas las lee `direccion_pulsada` (89BA) y `direccion_nueva` (898D). Cada movimiento pide **soltar y volver a pulsar**: `direccion_nueva` da 0 si la tecla es la misma que en el cuadro anterior, así que mantenerla no repite.

| tecla | mando | hace |
|---|---|---|
| cursor arriba o 5 del teclado numérico | palanca abajo | girar (siempre en el mismo sentido) |
| cursor izquierda o 4 numérico | palanca izquierda | mover a la izquierda |
| cursor derecha o 6 numérico | palanca derecha | mover a la derecha |
| espacio | botón | dejar caer hasta abajo |
| cursor abajo u 8 numérico | palanca arriba | enseñar u ocultar la siguiente pieza |
| ESC | | pausa (PAUSE) hasta que se pulse algo |

En el mando, arriba y abajo van al revés que en el teclado: la tabla `mando_a_tecla` (8A7C) da 5 a la palanca hacia arriba y 4 hacia abajo, y `direccion_nueva` cambia luego el 4 por el 1 (girar).

## La pantalla de elección

{grande("pantalla_eleccion.png", "La pantalla de elección", True)}

Antes de jugar se elige la **ronda** (0-5) y la **fase** (0-9) con dos recuadros que se mueven, y luego la música de la partida: SILENCE, TECHNOTRIS, KARINKA o TROIKA, que suena al elegirla (`eleccion`, A700). La función devuelve ronda × 10 + fase.

## Rondas y fases

- **La ronda** decide las **filas de basura** con que empieza cada fase (tabla B7A6): {", ".join(str(x) for x in bas)} filas para las rondas 0 a 5. Cada fila lleva de 3 a 7 cuadros al azar, de colores al azar (`pozo_nuevo`, CC9F).
- **La fase** decide **la velocidad** (tabla B7BA): la pieza baja una fila cuando el reloj del juego (9333, que la interrupción sube 9 cada cuadro) llega a la espera de la fase.

| fase | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|---|
| espera (B7BA) | {fila_es} |
| cuadros por fila (espera / 9, hacia arriba) | {fila_cu} |

- **Cada fase** pide **25 líneas** (tabla B7CE, 25 en las diez). Al hacerlas sale el resumen y la fase siguiente; tras la fase 9, el final de la ronda y la ronda siguiente, hasta la 5, que se repite.
- **Una vida se pierde** cuando una pieza se posa sin caber del todo en el pozo (la fila de salida, Y < 4: C257). El pozo se llena de color y se vacía (`llena_pozo`, CA74), las vidas parpadean y la fase vuelve a empezar con basura nueva. Sin vidas, **GAME OVER** y la tabla de records.

{grande("pantalla_partida.png", "La pantalla de la partida", True)}

*La pantalla de la partida (páginas 0x0C a 0x0E). Los marcadores, el pozo y las piezas los pinta el programa encima.*

## Los puntos

Los puntos se dan **al acabar cada fase**, en el resumen STAGE SCORE (`resumen_ronda`, A0BB), y se suman también si la fase se pierde:

| jugada | puntos |
|---|---|
| SINGLE (1 línea) | 40 |
| DOUBLE (2) | 100 |
| TRIPLE (3) | 300 |
| TETRIS (4) | 1.200 |
| DROPS | 1 por cada fila que baja una pieza dejada caer con el espacio |

La puntuación se guarda en **10 cifras decimales**, una por palabra (940A), y se suma cifra a cifra con su acarreo (`puntos_suma`, A4DA).

## El final de cada ronda

{grande("pantalla_final_ronda.png", "El final de ronda: la catedral de San Basilio", True)}

Al pasar la fase 9 sale **la catedral de San Basilio** de Moscú (páginas 0x0E y 0x0F, `final_ronda`, 9689) con la canción RE.B; tras la última ronda, con RE.A, y espera a que acabe la canción o se pulse algo.

## La demostración

Sin tocar nada, tras la presentación y los créditos el juego se juega solo:

{img("demostracion.gif", "La demostración del arranque: el guion de la ronda 0", True)}

*La primera demostración después de encender: el guion de la ronda 0 que trae la ROM (B94A), jugado por el propio juego en nuestro emulador.*

{img("demostracion_nivel5.gif", "La demostración de la ronda 5, con 12 filas de basura", True)}

*El otro guion de la ROM (BB3E): ronda 5, con sus 12 filas de basura. El juego elige entre los dos al azar (BDAD); aquí se ha forzado este para grabarlo.*

Esos guiones no son fijos: **cada partida que se juega los reescribe** (ver [Secretos](SECRETOS.html)).
"""
    en = f"""# The game

*Tetris* by **Bullet-Proof Software** (BPS) for the MSX2, from 1988, on a 128 KB cartridge. The usual game: four-square pieces fall into a well 10 squares wide; full rows disappear. This version arranges it into **six rounds of ten stages**, each stage asks for **25 lines** and you play with **3 lives**.

{grande("pantalla_presentacion.png", "The title screen", False)}

*The title screen, drawn from the ROM (pages 7 and 8) with the program's own steps. Click for the real size (512 x 212, the dots of SCREEN 7).*

{img("presentacion.gif", "The title screen with the credits scrolling", False)}

*The title screen running in our emulator, at the MSX's pace: the TITLE song and the credits scrolling in the window.*

## How it is played

The keys are read by `direccion_pulsada` (89BA) and `direccion_nueva` (898D). Every move needs **releasing and pressing again**: `direccion_nueva` gives 0 if the key is the same as in the previous frame, so holding it does not repeat.

| key | joystick | does |
|---|---|---|
| cursor up or keypad 5 | stick down | rotate (always the same way) |
| cursor left or keypad 4 | stick left | move left |
| cursor right or keypad 6 | stick right | move right |
| space | button | drop all the way down |
| cursor down or keypad 8 | stick up | show or hide the next piece |
| ESC | | pause (PAUSE) until something is pressed |

On the joystick, up and down are the other way round from the keyboard: the `mando_a_tecla` table (8A7C) gives 5 to the stick pushed up and 4 to the stick pushed down, and `direccion_nueva` then turns 4 into 1 (rotate).

## The selection screen

{grande("pantalla_eleccion.png", "The selection screen", False)}

Before playing you choose the **round** (0-5) and the **stage** (0-9) with two moving boxes, and then the music for the game: SILENCE, TECHNOTRIS, KARINKA or TROIKA, which plays as you choose it (`eleccion`, A700). The function returns round × 10 + stage.

## Rounds and stages

- **The round** sets the **garbage rows** each stage starts with (table B7A6): {", ".join(str(x) for x in bas)} rows for rounds 0 to 5. Each row has 3 to 7 random squares, in random colours (`pozo_nuevo`, CC9F).
- **The stage** sets **the speed** (table B7BA): the piece drops one row when the game clock (9333, which the interrupt raises by 9 every frame) reaches the stage's wait.

| stage | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|---|
| wait (B7BA) | {fila_es} |
| frames per row (wait / 9, rounded up) | {fila_cu} |

- **Every stage** asks for **25 lines** (table B7CE, 25 in all ten). Then come the summary and the next stage; after stage 9, the end of the round and the next round, up to 5, which repeats.
- **A life is lost** when a piece lands without fitting wholly in the well (the entry row, Y < 4: C257). The well fills with colour and empties (`llena_pozo`, CA74), the lives blink and the stage starts again with new garbage. With no lives left, **GAME OVER** and the high score table.

{grande("pantalla_partida.png", "The game screen", False)}

*The game screen (pages 0x0C to 0x0E). The counters, the well and the pieces are drawn on top by the program.*

## Scoring

Points are given **at the end of each stage**, in the STAGE SCORE summary (`resumen_ronda`, A0BB), and they are added even if the stage is lost:

| move | points |
|---|---|
| SINGLE (1 line) | 40 |
| DOUBLE (2) | 100 |
| TRIPLE (3) | 300 |
| TETRIS (4) | 1,200 |
| DROPS | 1 for every row a piece falls when dropped with space |

The score is kept as **10 decimal digits**, one per word (940A), and added digit by digit with its carry (`puntos_suma`, A4DA).

## The end of each round

{grande("pantalla_final_ronda.png", "The end of a round: Saint Basil's Cathedral", False)}

After stage 9 comes **Saint Basil's Cathedral** in Moscow (pages 0x0E and 0x0F, `final_ronda`, 9689) with the RE.B song; after the last round, with RE.A, and it waits for the song to end or for a key.

## The demo

Left alone, after the title screen and the credits the game plays itself:

{img("demostracion.gif", "The first demo: the round 0 script", False)}

*The first demo after power-on: the round 0 script the ROM brings (B94A), played by the game itself in our emulator.*

{img("demostracion_nivel5.gif", "The round 5 demo, with 12 garbage rows", False)}

*The ROM's other script (BB3E): round 5, with its 12 garbage rows. The game picks one of the two at random (BDAD); here this one was forced to record it.*

Those scripts are not fixed: **every game you play rewrites them** (see [Secrets](SECRETS.html)).
"""
    dos("THE-GAME.md", "EL-JUEGO.md", en, es)


def las_piezas():
    es = f"""# Las piezas

{grande("piezas.png", "Las siete piezas con sus cuatro giros", True)}

*Las siete piezas con sus giros, de la tabla B912 (28 punteros: pieza × 4 + giro) a los dibujos de 4 × 4 de B7E2, cada cuadro con el bloque de su color (página 6). En este orden: O, I, S, Z, L, J, T.*

## Los giros

Cada pieza tiene **cuatro entradas** en la tabla, pero no cuatro dibujos: la O repite el mismo los cuatro, la I, la S y la Z alternan dos, y la L, la J y la T tienen cuatro. **19 dibujos** en total. Girar es pasar a la entrada siguiente (`girar`, C65E: giro + 1, y de 3 a 0), así que **solo se gira en un sentido**. Si la pieza girada no cabe (`cabe`, C70E), no gira: no hay empujones contra las paredes.

## La siguiente pieza

Cuando sale una pieza, la siguiente se elige con **`rand(7)`** y su giro con **`rand(4)`** (BF1E): las piezas aparecen ya giradas al azar. `rand` (DDE1) es la de la biblioteca del compilador de C con un detalle: mezcla en la semilla el **registro R** del Z80, que cambia con cada instrucción ejecutada, así que la secuencia depende de cuánto ha tardado todo lo anterior.

Las piezas salen en la columna 3 y la fila 4 del pozo (BF12).

## El pozo

El pozo son **24 filas de 10 casillas** (D098). Se juega de la fila 4 a la 0x17 (20 filas): las cuatro de arriba son la salida. Cada casilla guarda 0 (vacía) o el color, 1-7: el de la pieza + 1 al fijarla (`fija`, C7CB).

`lineas` (C8AC) busca las filas completas, las hace **parpadear** (colores 7 y 1, dos veces, con el efecto de sonido 4), baja lo de encima y devuelve cuántas eran: 1, 2, 3 o 4.

## La basura

Al empezar una fase, `pozo_nuevo` (CC9F) pone abajo las filas de basura de la ronda: en cada una, de derecha a izquierda, **rand(5) + 3** casillas llenas repartidas a cara o cruz, cada una de **rand(7) + 1** colores. Tras una fase superada, en lugar de basura nueva se repone lo que quedó en el pozo al acabar la anterior (`pozo_guarda`, CE0C, lo copia en D188).

## Las caídas

- Cada fila que baja sola (C1FC: `bajar`) suma una al guion de la demostración (`+`).
- El espacio **deja caer** la pieza hasta abajo (`dejar_caer`, C4EB): las filas bajadas se suman a la Y y a los **DROPS** del resumen.
"""
    en = f"""# The pieces

{grande("piezas.png", "The seven pieces with their four turns", False)}

*The seven pieces with their turns, from table B912 (28 pointers: piece × 4 + turn) to the 4 × 4 drawings at B7E2, each square with the block of its colour (page 6). In this order: O, I, S, Z, L, J, T.*

## The turns

Each piece has **four entries** in the table, but not four drawings: the O repeats the same one four times, the I, S and Z alternate two, and the L, J and T have four. **19 drawings** in all. Rotating means moving to the next entry (`girar`, C65E: turn + 1, and from 3 to 0), so **you can only rotate one way**. If the rotated piece does not fit (`cabe`, C70E), it does not rotate: there are no wall kicks.

## The next piece

When a piece comes out, the next one is chosen with **`rand(7)`** and its turn with **`rand(4)`** (BF1E): pieces appear already rotated at random. `rand` (DDE1) is the C compiler library's, with a twist: it mixes the Z80's **R register** into the seed, which changes with every instruction executed, so the sequence depends on how long everything before took.

Pieces come out at column 3, row 4 of the well (BF12).

## The well

The well is **24 rows of 10 squares** (D098). Play goes from row 4 to row 0x17 (20 rows): the top four are the entry. Each square holds 0 (empty) or the colour, 1-7: the piece's number + 1 when it is fixed (`fija`, C7CB).

`lineas` (C8AC) looks for full rows, makes them **blink** (colours 7 and 1, twice, with sound effect 4), drops what is above and returns how many there were: 1, 2, 3 or 4.

## The garbage

At the start of a stage, `pozo_nuevo` (CC9F) puts the round's garbage rows at the bottom: in each, from right to left, **rand(5) + 3** full squares spread on a coin toss, each in one of **rand(7) + 1** colours. After a stage is cleared, instead of new garbage it puts back what was left in the well at the end of the previous one (`pozo_guarda`, CE0C, copies it to D188).

## Falling

- Every row a piece falls on its own (C1FC: `bajar`) adds one to the demo script (`+`).
- Space **drops** the piece all the way down (`dejar_caer`, C4EB): the rows dropped are added to Y and to the summary's **DROPS**.
"""
    dos("THE-PIECES.md", "LAS-PIEZAS.md", en, es)


def la_musica():
    v = vueltas()
    n, d = cotejos()

    def filas(idioma):
        out = []
        for k, nom, es_, en_ in CANCIONES:
            fm, psg = v[(k, "fm")], v[(k, "psg")]
            seg = lambda x: "%.1f" % (x[1] * 256 / x[2] / 60)
            donde = es_ if idioma == "es" else en_
            pre = "../" if idioma == "es" else ""
            out.append("| %d | %s | %s | %s s | [FM](%smusica/fm_%d.mp3) - [PSG](%smusica/psg_%d.mp3) |" % (
                k, nom, donde, seg(psg), pre, k, pre, k))
        return "\n".join(out)
    es = f"""# La música

La música es de **Goblin Sound** y el motor lleva su firma: "ODA-Q (C) Copyright 1988 Goblin Sound All Rights Reserved." (p03:1006). El programa copia la página 3 de la ROM a la RAM de la página 0 (0x1000) y lo llama cada cuadro desde la interrupción.

## Dos arreglos de cada canción

Al empezar, el motor busca un **MSX-MUSIC** en las ranuras: "APRLOPLL" (el que va dentro del ordenador) o "PAC2OPLL" (el FM-PAC, al que enciende escribiendo en su 0x7FF6). **Cada canción trae dos arreglos**: uno de 8 a 10 pistas para el FM (9 canales del OPLL, por los puertos 0x7C/0x7D) y otro de 3 pistas para el PSG; el motor toca el que toca (`cancion`, 1479).

## Las canciones

| n.º | nombre | suena en | vuelta | escuchar |
|---|---|---|---|---|
{filas("es")}

Los nombres son los de la prueba de sonido escondida (ver [Secretos](SECRETOS.html)). La vuelta sale de la partitura (unidades × 256 / tempo, a 60 cuadros por segundo). Los MP3 son una pasada entera, grabados en openMSX: el FM en una Panasonic FS-A1GT (con MSX-MUSIC) y el PSG en un Sony HB-F900 (sin él).

## Cotejado con openMSX

Cada canción, en sus dos versiones, se toca con el motor del cartucho en nuestro emulador y en openMSX, y se compara **el estado de todos los registros del PSG y del OPLL en cada cuadro**: {n} grabaciones, **{d} cuadros distintos** (`tools/musica.py`, de 3.698 a 4.299 cuadros cada una, siempre más de una vuelta).

## El motor

- **12 canales**: 9 de FM y 3 de PSG (las fichas de 166A). Con el FM, los canales 6 a 8 pueden ser la batería del OPLL (modo ritmo).
- **La partitura** (`partitura`, 16B7): bytes por debajo de 0xC0 son notas (con su duración en los bits altos), 0xC0-0xD7 silencios, 0xD8-0xEF notas largas y 0xF0-0xFE órdenes: llamar, saltar, volver, condiciones (una con el registro R: al azar), tempo, volumen, instrumento, transporte, envolventes, ruido.
- **El tempo** suma una fracción por cuadro (143F, 1441), así que una vuelta no dura un número entero de cuadros.
- **Órdenes al motor** (`entrada_orden`, 0x1000): 0-15 por la tabla de 1264 (iniciar, parar, fundidos, la tabla de canciones, el estado); 0x10 en adelante, una canción; 0x80 en adelante, un efecto. El juego usa seis efectos: girar, mover, dejar caer, línea... (`sonido`, 958E).
"""
    en = f"""# The music

The music is by **Goblin Sound** and the engine carries its signature: "ODA-Q (C) Copyright 1988 Goblin Sound All Rights Reserved." (p03:1006). The program copies page 3 of the ROM to the page 0 RAM (0x1000) and calls it every frame from the interrupt.

## Two arrangements of every song

At start-up the engine looks for an **MSX-MUSIC** in the slots: "APRLOPLL" (the one built into the computer) or "PAC2OPLL" (the FM-PAC, which it switches on by writing to its 0x7FF6). **Every song comes with two arrangements**: one of 8 to 10 tracks for the FM (the OPLL's 9 channels, through ports 0x7C/0x7D) and one of 3 tracks for the PSG; the engine plays the right one (`cancion`, 1479).

## The songs

| no. | name | plays in | loop | listen |
|---|---|---|---|---|
{filas("en")}

The names are those of the hidden sound test (see [Secrets](SECRETS.html)). The loop comes from the score (units × 256 / tempo, at 60 frames a second). The MP3s are one whole pass, recorded in openMSX: the FM on a Panasonic FS-A1GT (with MSX-MUSIC) and the PSG on a Sony HB-F900 (without it).

## Checked against openMSX

Every song, in both versions, is played by the cartridge's engine in our emulator and in openMSX, and **the state of every PSG and OPLL register in every frame** is compared: {n} recordings, **{d} different frames** (`tools/musica.py`, from 3,698 to 4,299 frames each, always more than one loop).

## The engine

- **12 channels**: 9 FM and 3 PSG (the records at 166A). With FM, channels 6 to 8 can be the OPLL's drums (rhythm mode).
- **The score** (`partitura`, 16B7): bytes below 0xC0 are notes (with their length in the high bits), 0xC0-0xD7 rests, 0xD8-0xEF long notes and 0xF0-0xFE commands: call, jump, return, conditions (one with the R register: random), tempo, volume, instrument, transpose, envelopes, noise.
- **The tempo** adds a fraction every frame (143F, 1441), so a loop does not last a whole number of frames.
- **Orders to the engine** (`entrada_orden`, 0x1000): 0-15 through the table at 1264 (start, stop, fades, the song table, the state); 0x10 onwards, a song; 0x80 onwards, an effect. The game uses six effects: rotate, move, drop, line... (`sonido`, 958E).
"""
    dos("THE-MUSIC.md", "LA-MUSICA.md", en, es)


def cadena(a):
    s = PROG[a - 0x8000:a - 0x8000 + 80].split(b"\0")[0]
    return s.decode("latin1")


def los_textos():
    derechos = [cadena(w(0xD929 + 2 * i)) for i in range(19)]
    creditos = []
    a = 0xDB34
    while a < 0xDC8C:
        s = cadena(a)
        if s.strip():
            creditos.append(s)
        a += len(s) + 1
    resumen = [cadena(x) for x in (0xA63D, 0xA64E, 0xA662, 0xA676, 0xA68A, 0xA69E, 0xA6B2, 0xA6C6)]

    def bloque(lineas):
        return "\n".join("    " + x.rstrip() for x in lineas)
    comun = {
        "derechos": bloque(derechos), "creditos": bloque(creditos), "resumen": bloque(resumen),
    }
    es = f"""# Los textos

Todos los textos del cartucho están en inglés y en ASCII, en el programa que se copia a la RAM.

## Los derechos (D929, la primera vez que se enciende)

{comun["derechos"]}

## Los créditos (DB11, pasan en la ventana de la presentación)

{comun["creditos"]}

## El resumen de la fase (A63D)

{comun["resumen"]}

## Lo demás

| texto | dónde |
|---|---|
| GAME  OVER | 9FCB: las letras salen una a una (`game_over`, 942C) |
| PAUSE | 9FE2: la ventana de la pausa |
| HIGH SCORE / RANK NAME R S SCORE / GAME OVER | B720: la tabla de records |
| ABCDEFGHIJKLMNOPQRSTUVWXYZ.!#$ | B759: las letras para escribir el nombre (9 como mucho) |
| SILENCE, TECHNOTRIS, KARINKA, TROIKA | AC9B: la música de la partida |
| TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B, HIGH SCORE | ACF9: la prueba de sonido |
| HASEGAWA, RICHARD, EVGENI, TATYANA, BORIS, GREGOR, VLADIMIR, SVETLANA, STEPAN, MIKHAIL | B592: los records de fábrica |
| demo .str | BD32: un nombre de fichero que nadie lee (ver [Curiosidades](CURIOSIDADES.html)) |
| HPR-0006 | 8BAF: la firma de una protección de disquete que nadie llama |
| ODA-Q (C) Copyright 1988  Goblin Sound  All Rights Reserved. | p03:1006: la firma del motor de música |
| APRLOPLL, PAC2OPLL | p03:10DE: lo que el motor busca para encontrar el MSX-MUSIC |
"""
    en = f"""# The texts

Every text in the cartridge is in English and ASCII, in the program that is copied to RAM.

## The copyright (D929, the first time it is switched on)

{comun["derechos"]}

## The credits (DB11, scrolling in the title screen's window)

{comun["creditos"]}

## The stage summary (A63D)

{comun["resumen"]}

## The rest

| text | where |
|---|---|
| GAME  OVER | 9FCB: the letters come out one by one (`game_over`, 942C) |
| PAUSE | 9FE2: the pause window |
| HIGH SCORE / RANK NAME R S SCORE / GAME OVER | B720: the high score table |
| ABCDEFGHIJKLMNOPQRSTUVWXYZ.!#$ | B759: the letters to write your name (9 at most) |
| SILENCE, TECHNOTRIS, KARINKA, TROIKA | AC9B: the music for the game |
| TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B, HIGH SCORE | ACF9: the sound test |
| HASEGAWA, RICHARD, EVGENI, TATYANA, BORIS, GREGOR, VLADIMIR, SVETLANA, STEPAN, MIKHAIL | B592: the factory high scores |
| demo .str | BD32: a file name nobody reads (see [Curiosities](CURIOSITIES.html)) |
| HPR-0006 | 8BAF: the signature of a disk protection nobody calls |
| ODA-Q (C) Copyright 1988  Goblin Sound  All Rights Reserved. | p03:1006: the music engine's signature |
| APRLOPLL, PAC2OPLL | p03:10DE: what the engine looks for to find the MSX-MUSIC |
"""
    dos("THE-TEXTS.md", "LOS-TEXTOS.md", en, es)


GRAFICOS = [
    # (fichero, ROM, formato es, formato en, quien)
    ("pantalla_presentacion.png", "p07:0000-p08:166C", "RLE de 4 bits (nibble bajo el color, alto cuántas)",
     "4-bit RLE (low nibble the colour, high how many)", "imagen_titulo 90A7 / 90C6; paleta D907"),
    ("pantalla_eleccion.png", "p08:168F-p0C:008E", "sin comprimir: cada byte da dos", "uncompressed: each byte gives two",
     "imagen_eleccion 9037 / 907D; paleta D8E7"),
    ("pantalla_partida.png", "p0C:008F-p0E:1507", "RLE con el color de la tanda anterior",
     "RLE with the previous run's colour", "imagen_partida 90E9 / 911C; paleta 9B9F"),
    ("pantalla_final_ronda.png", "p0E:1510-p0F:1BE3", "RLE de 4 bits", "4-bit RLE",
     "imagen_final_ronda 9170 / 90C6; paleta 9BDF"),
    ("letrero.png", "p06:0000-01DC", "1 bit, en tandas de bits (7 de cuenta y 1 de valor)",
     "1 bit, in runs of bits (7 of count, 1 of value)", "descomprime 80DB, dibujo1bit_a_vram 812B (al arrancar)"),
    ("bloques_x3.png", "p06:0204-03B3", "9 bloques de 16 x 8, 3 planos", "9 blocks of 16 x 8, 3 planes",
     "bloques_a_vram 929F, pinta_bloque 9290 (cada casilla del pozo)"),
    ("letras_tele.png", "p06:03B4-07B3", "64 letras de 16 x 8, 1 bit", "64 letters of 16 x 8, 1 bit",
     "fuente_a_vram2 92D1, letra_pinta 91DF, pinta_letra 809A"),
]


def los_graficos():
    def tabla(es):
        out = []
        for f, rom, fes, fen, quien in GRAFICOS:
            pre = "../" if es else ""
            out.append("| [%s](%simagenes/%s) | %s | %s | %s |" % (f, pre, f, rom, fes if es else fen, quien))
        return "\n".join(out)
    es = f"""# Los gráficos

Todos los dibujos de la ROM, sacados de sus bytes con los mismos pasos que el programa (`tools/imagenes.py`: cada decodificador es la rutina del programa pasada a Python). Las cuatro pantallas son de **SCREEN 7** (512 × 212 puntos, 16 colores); comparadas con la VRAM que deja su rutina corriendo en nuestro emulador, **0 bytes distintos** en las cuatro. El juego no usa sprites (R#8 = 0x2A: apagados).

| dibujo | ROM | formato | quién lo usa |
|---|---|---|---|
{tabla(True)}

## Las pantallas

{grande("pantalla_presentacion.png", "La presentación", True)}

{grande("pantalla_eleccion.png", "La elección", True)}

{grande("pantalla_partida.png", "La partida", True)}

{grande("pantalla_final_ronda.png", "El final de ronda", True)}

*A doble alto, como en la tele; pulsa para verlas a tamaño real.*

## El letrero del arranque

{img("letrero.png", "El letrero de BPS", True)}

*El logotipo de BPS en 1 bit (384 × 80), que se pinta al encender.*

## Los bloques y las letras

{img("bloques_x3.png", "Los nueve bloques", True)}

*Los 9 bloques: el 0 y los de los colores 1-7 de las piezas (y el 8). Ampliados 3 veces.*

{img("letras_tele.png", "Las 64 letras", True)}

*Las 64 letras, de 0x20 a 0x5F. El programa las guarda en las filas 0xDC y 0xE4 de la VRAM, debajo de la pantalla, y las copia y colorea con órdenes del VDP.*

## Lo que el programa no lee

- p08:166D-168E: 34 bytes entre dos imágenes, con forma de paleta de 16 colores.
- p0E:1508-150F y p0F:1BE4-1C14: bytes con forma de RLE detrás de dos imágenes.
"""
    en = f"""# The graphics

Every picture in the ROM, drawn from its bytes with the program's own steps (`tools/imagenes.py`: each decoder is the program's routine moved to Python). The four screens are **SCREEN 7** (512 × 212 dots, 16 colours); compared with the VRAM left by their routine running in our emulator, **0 different bytes** in all four. The game uses no sprites (R#8 = 0x2A: off).

| picture | ROM | format | who uses it |
|---|---|---|---|
{tabla(False)}

## The screens

{grande("pantalla_presentacion.png", "The title screen", False)}

{grande("pantalla_eleccion.png", "The selection screen", False)}

{grande("pantalla_partida.png", "The game screen", False)}

{grande("pantalla_final_ronda.png", "The end of a round", False)}

*At double height, as on the TV; click for the real size.*

## The start-up sign

{img("letrero.png", "The BPS sign", False)}

*The BPS logo in 1 bit (384 × 80), painted at power-on.*

## The blocks and the letters

{img("bloques_x3.png", "The nine blocks", False)}

*The 9 blocks: 0 and those for the pieces' colours 1-7 (and 8). Enlarged 3 times.*

{img("letras_tele.png", "The 64 letters", False)}

*The 64 letters, 0x20 to 0x5F. The program keeps them in VRAM rows 0xDC and 0xE4, below the screen, and copies and colours them with VDP commands.*

## What the program does not read

- p08:166D-168E: 34 bytes between two pictures, shaped like a 16-colour palette.
- p0E:1508-150F and p0F:1BE4-1C14: RLE-shaped bytes after two pictures.
"""
    dos("THE-GRAPHICS.md", "LOS-GRAFICOS.md", en, es)


def secretos():
    es = """# Secretos

## La prueba de sonido

**Mantén pulsado el espacio (o cualquier tecla de juego) al encender, hasta que arranque el cartucho.** La puesta en marcha mira el teclado (`tecla_alguna` en 801D) y lo apunta en D3FA; la presentación, si lo encuentra, abre antes una ventana con las **7 canciones**: TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B y HIGH SCORE (`prueba_sonido`, AAE2). Arriba y abajo cambian de canción y el espacio sale.

Comprobado en nuestro emulador y en openMSX (`tools/contraste.py sonido`, `tools/lanza_contraste.ps1 -modo sonido`): con el espacio mantenido, el programa pasa por AAE2; sin él, no. En openMSX hay que mantenerlo **durante el arranque del MSX2**, no unos segundos: el programa lo lee cuando ya ha arrancado.

## La demostración es tu última partida

Los dos guiones de la demostración (B94A para la ronda 0, BB3E para las demás) no son de solo lectura: al empezar cada fase, `guion_empieza` (CB2E) **reescribe** el de la ronda que se juega con la ronda, la fase y las filas de basura, y `guion_anade` (CC1C) le va añadiendo cada jugada: la cifra de cada pieza y su giro, L y R al mover, T al girar, D al dejar caer, + por cada fila que baja sola, S al posarse y X al acabar. La demostración siguiente juega lo grabado.

Comprobado en los dos emuladores, jugando a golpes de espacio hasta perder:

- nuestro emulador: el guion de la ronda 0 pasa de 471 caracteres ("00N50LLD41TTT...") a "00N20D12D02D23D11D30D31D11D10D43X", y la demostración siguiente lo lee entero;
- openMSX: "game over; guion de la ronda 0: 00N61D60D33D51D42D53D42D21D13D30D42X" y la demostración siguiente arranca con esa misma cadena.

Cada guion tiene 500 bytes; lo que no cabe ya no se graba. Como es RAM, al apagar vuelven los de la ROM.

## Las teclas

- **El teclado numérico** juega como los cursores: 4 y 6 mueven, 5 gira, 8 enseña la siguiente pieza.
- **En los menús** (la elección y el nombre de los records, `direccion_pulsada_b` 8ADF) el **2** numérico hace de **arriba** (8A9D), no el 8.
- **ESC** pone la pausa.
"""
    en = """# Secrets

## The sound test

**Hold space (or any game key) down while switching on, until the cartridge starts.** Start-up reads the keyboard (`tecla_alguna` at 801D) and notes it in D3FA; if it finds a key, the title screen first opens a window with the **7 songs**: TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B and HIGH SCORE (`prueba_sonido`, AAE2). Up and down change song and space leaves.

Checked in our emulator and in openMSX (`tools/contraste.py sonido`, `tools/lanza_contraste.ps1 -modo sonido`): with space held, the program goes through AAE2; without it, it does not. In openMSX it has to be held **while the MSX2 boots**, not just a few seconds: the program reads it once it has started.

## The demo is your last game

The two demo scripts (B94A for round 0, BB3E for the others) are not read-only: at the start of each stage, `guion_empieza` (CB2E) **rewrites** the one for the round being played with the round, the stage and the garbage rows, and `guion_anade` (CC1C) appends every move to it: each piece's digit and its turn, L and R when moving, T when rotating, D when dropping, + for every row it falls on its own, S when it lands and X at the end. The next demo plays what was recorded.

Checked in both emulators, playing by hitting space until losing:

- our emulator: the round 0 script goes from 471 characters ("00N50LLD41TTT...") to "00N20D12D02D23D11D30D31D11D10D43X", and the next demo reads it whole;
- openMSX: "game over; round 0 script: 00N61D60D33D51D42D53D42D21D13D30D42X" and the next demo starts with that same string.

Each script has 500 bytes; whatever does not fit is no longer recorded. Since it is RAM, switching off brings back the ROM's.

## The keys

- **The numeric keypad** plays like the cursors: 4 and 6 move, 5 rotates, 8 shows the next piece.
- **In the menus** (the selection and the high score name, `direccion_pulsada_b` 8ADF) keypad **2** works as **up** (8A9D), not 8.
- **ESC** pauses.
"""
    dos("SECRETS.md", "SECRETOS.md", en, es)


def curiosidades():
    es = """# Curiosidades

## Un juego escrito en C

El programa (ROM 0x0100-0x5FFF, en la RAM 0x8000-0xDEFF) tiene debajo una **biblioteca de compilador de C** (DCAC-DE88): `strlen`, `strcat`, `strcpy`, comparar con y sin signo, multiplicar, dividir, enteros de 32 bits, `rand` y un `switch` con la tabla pegada detrás del `call` (DE69). Las funciones guardan sus argumentos y variables locales en sitios fijos de la RAM, junto a su código, y se llaman con los argumentos en HL, DE, BC y la pila. La parte de la máquina (VDP, teclado, ranuras, música) está en ensamblador, en 0x8000-0x9400.

Se nota en detalles como estos:

- **Multiplica constantes al ejecutarse**: `ld de,2 / ld hl,8 / call c_mul32` para calcular 16 (por ejemplo en 942C). El compilador no las resolvía al compilar.
- **Funciones vacías y saltos que nadie ejecuta**: varias funciones son un `ret` solo (8F27, 9337...) y hay `jp` detrás de otro `jp` (B344, B367).
- **Código que nadie llama**: poner SCREEN 8 (8304), variantes de órdenes del VDP (LMMM, 85B4-85CC), restos de una protección de disquete (8B07, abajo).

## Los records de fábrica

{tabla}

**HASEGAWA** encabeza la tabla con 100.000 puntos: Tomokazu Hasegawa es uno de los dos programadores de los créditos. Los demás, salvo RICHARD, son nombres rusos, como el juego.

## Un fallo dormido en el motor de música

La tabla de órdenes de la partitura (17A5) tiene 16 entradas, de 0xF0 a 0xFF, y la de 0xFF apunta a **18D8, en medio de una instrucción** (`ld (ix+6),a` empieza en 18D6). Si una partitura la usara, el Z80 ejecutaría `ld b,0xDD / ld a,(hl) / dec b...`. **Ninguna de las 7 canciones la usa** (`tools/canciones.py` recorre todas sus pistas: ningún 0xFF), así que nunca pasa.

## HIGH SCORE va más deprisa en FM

La canción HIGH SCORE pone el tempo 0xCD en una pista de su arreglo de FM; el de PSG no pone ninguno y se queda en el de partida, 0xCC. La versión FM da su vuelta en 1.918 cuadros y la de PSG en 1.928.

## "demo .str"

Detrás de los dos guiones de la demostración queda el texto "demo .str" (BD32), que nadie lee: el nombre del fichero del que saldrían los guiones en el ordenador donde se hizo el juego.

## Una protección de disquete que nadie llama

En 8B07-8BAE hay una comprobación de disquete original. Lee el sector 41 con la BDOS (función 0x2F) y cambia mientras tanto el gancho de errores del disco (DISKVE, F323) por una rutina suya. Esa rutina solo acepta un error de datos (4) o de sector no encontrado (8). Entonces busca en lo leído un tramo de 512 bytes cuya suma sea 0xE9 y mira si lleva "HPR-0006" 0xF0 bytes más allá. Si no lo encuentra, el programa se queda colgado (8B43: `jp 8B43`).

En el cartucho no la llama nadie: en toda la ROM, las únicas referencias a la rutina (8B07, 8B14) y a su marca (8DB7, 8DB8) están dentro de ella.

**Es la protección de los disquetes de la Konami Game Collection**, instrucción por instrucción: el mismo orden, el mismo cambio de DISKVE, los mismos errores 4 y 8, la misma búsqueda de 0xE5 entre 0xD000 y 0xFFFF, la misma suma de 512 bytes y la misma firma "HPR-0006" a 0xF0. Cambian solo las constantes:

| | Tetris (8B07) | Konami Game Collection 1 (CD97) |
|---|---|---|
| Sector que lee | 41 | 14 |
| Suma del tramo bueno | 0xE9 | 0x0A |
| Dónde lo lee | 8BB7 | 8000 |
| La marca, al empezar | 0 | 0xC3 (el byte bajo de su rutina de errores) |

La última fila es la única diferencia de lógica. En la colección, un sector que se lee sin error deja la marca distinta de cero y pasa. Aquí empieza a cero, así que **solo pasa un disquete cuyo sector 41 dé error al leerlo y lleve la firma**. Uno con el sector 41 sano se tomaría por copia.

En el disquete la rutina s&iacute; se usa, y dos veces, con la marca empezando como en la colecci&oacute;n: ver [Cartucho y disquete](CARTUCHO-Y-DISCO.html), donde est&aacute; tambi&eacute;n c&oacute;mo es ese sector 41.
"""
    en = """# Curiosities

## A game written in C

The program (ROM 0x0100-0x5FFF, in RAM 0x8000-0xDEFF) has a **C compiler library** underneath (DCAC-DE88): `strlen`, `strcat`, `strcpy`, signed and unsigned comparisons, multiply, divide, 32-bit integers, `rand` and a `switch` with its table stuck after the `call` (DE69). Functions keep their arguments and local variables at fixed places in RAM, next to their code, and are called with the arguments in HL, DE, BC and the stack. The machine part (VDP, keyboard, slots, music) is in assembly, at 0x8000-0x9400.

It shows in details like these:

- **It multiplies constants at run time**: `ld de,2 / ld hl,8 / call c_mul32` to work out 16 (for instance at 942C). The compiler did not fold them.
- **Empty functions and jumps nobody runs**: several functions are a bare `ret` (8F27, 9337...) and there are `jp`s after another `jp` (B344, B367).
- **Code nobody calls**: setting SCREEN 8 (8304), variants of VDP commands (LMMM, 85B4-85CC), the remains of a disk protection (8B07, below).

## The factory high scores

{tabla}

**HASEGAWA** heads the table with 100,000 points: Tomokazu Hasegawa is one of the two programmers in the credits. The others, except RICHARD, are Russian names, like the game.

## A sleeping bug in the music engine

The score's command table (17A5) has 16 entries, 0xF0 to 0xFF, and the one for 0xFF points to **18D8, in the middle of an instruction** (`ld (ix+6),a` starts at 18D6). If a score used it, the Z80 would run `ld b,0xDD / ld a,(hl) / dec b...`. **None of the 7 songs uses it** (`tools/canciones.py` walks every track: no 0xFF), so it never happens.

## HIGH SCORE runs faster on FM

The HIGH SCORE song sets tempo 0xCD in one track of its FM arrangement; the PSG one sets none and keeps the starting 0xCC. The FM version loops in 1,918 frames and the PSG one in 1,928.

## "demo .str"

After the two demo scripts sits the text "demo .str" (BD32), which nobody reads: the name of the file the scripts would have come from on the computer where the game was made.

## A disk protection nobody calls

At 8B07-8BAE there is an original-disk check. It reads sector 41 through the BDOS (function 0x2F) and meanwhile swaps the disk error hook (DISKVE, F323) for a routine of its own. That routine only accepts a data error (4) or a sector-not-found error (8). Then it looks in what was read for a 512-byte stretch whose sum is 0xE9 and checks for "HPR-0006" 0xF0 bytes further on. If it does not find it, the program hangs (8B43: `jp 8B43`).

In the cartridge nobody calls it: in the whole ROM, the only references to the routine (8B07, 8B14) and to its flag (8DB7, 8DB8) are inside it.

**It is the protection of the Konami Game Collection disks**, instruction for instruction: the same order, the same DISKVE swap, the same errors 4 and 8, the same search for 0xE5 between 0xD000 and 0xFFFF, the same 512-byte sum and the same "HPR-0006" signature at 0xF0. Only the constants change:

| | Tetris (8B07) | Konami Game Collection 1 (CD97) |
|---|---|---|
| Sector it reads | 41 | 14 |
| Sum of the good stretch | 0xE9 | 0x0A |
| Where it reads it | 8BB7 | 8000 |
| The flag, at the start | 0 | 0xC3 (the low byte of its error routine) |

The last row is the only difference in logic. In the collection, a sector that reads without error leaves the flag non-zero and passes. Here it starts at zero, so **only a disk whose sector 41 gives an error when read and carries the signature passes**. One with a sound sector 41 would be taken for a copy.

On the disk the routine is used, twice, with the flag starting as in the collection: see [Cartridge and disk](CARTRIDGE-AND-DISK.html), which also shows what that sector 41 looks like.
"""
    filas = []
    for r in range(10):
        nom = PROG[w(0xB57E + 2 * r) - 0x8000:][:9].decode().strip()
        pts = int("".join(str(w(0xB5FC + 2 * (11 * r + k))) for k in range(11)))
        filas.append((r + 1, nom, w(0xB6DA + 2 * r), w(0xB6F0 + 2 * r), pts))
    t_es = "| puesto | nombre | ronda | fase | puntos |\n|---|---|---|---|---|\n" + "\n".join(
        "| %d | %s | %d | %d | %s |" % (a, b, c, d, f"{e:,}".replace(",", ".")) for a, b, c, d, e in filas)
    t_en = "| rank | name | round | stage | score |\n|---|---|---|---|---|\n" + "\n".join(
        "| %d | %s | %d | %d | %s |" % (a, b, c, d, f"{e:,}") for a, b, c, d, e in filas)
    dos("CURIOSITIES.md", "CURIOSIDADES.md", en.replace("{tabla}", t_en), es.replace("{tabla}", t_es))


def por_dentro():
    n, d = cotejos()
    es = f"""# Por dentro

## La ROM

MegaROM de **128 KB** con mapper **ASCII de 8 KB**: 16 páginas; la que se ve en 0x4000 la elige una escritura en 0x6000 y la de 0x6000, una en 0x6800.

| ROM | página | qué es | listado |
|---|---|---|---|
| 0x00000-0x000FF | 0 | cabecera y arranque | `src/tetris_arranque.asm` (en 0x4000) |
| 0x00100-0x05FFF | 0-2 | el programa, que se copia a la RAM | `src/tetris_prog.asm` (en 0x8000) |
| 0x06000-0x07FFF | 3 | el motor de música, que se copia a la RAM de la página 0 | `src/tetris_p03.asm` (en 0x1000) |
| 0x08000-0x0BFFF | 4-5 | las canciones (bloques de 4 KB) | `src/tetris_p04.asm`, `p05` |
| 0x0C000-0x0DFFF | 6 | el letrero, los bloques y las letras | `src/tetris_p06.asm` |
| 0x0E000-0x1FFFF | 7-15 | las cuatro pantallas | `src/tetris_p07.asm` ... `p15` |

## El disquete

El disquete v2 (`tetris_v2.dsk`, que tampoco se distribuye) tiene sus propios listados en `src/disco/`: el sector de arranque (`tetris_arranque.asm`, en 0xC000), el cargador (`tetris_cargador.asm`, bloque 1 en 0x0100), el programa (`tetris_prog.asm`, bloques 55-60 en 0x6000) y el motor de m&uacute;sica (`tetris_musica.asm`, bloques 164-165 en 0x4000). `make disco-listado` los rehace, `make disco-verify` rehace el disquete entero byte a byte y `make disco-sanity` comprueba que sus 1440 sectores est&aacute;n explicados (`tools/disco_mapa.py`). Lo que cambia frente al cartucho est&aacute; en [Cartucho y disquete](CARTUCHO-Y-DISCO.html).

## El arranque

El INIT del cartucho (4010) busca la ranura de la RAM (la de la página 3), la pone en la página 2 con ENASLT y copia la ROM 0x0100-0x5FFF a 0x8000-0xDEFF en tres tandas, viendo las páginas 0, 1 y 2 en 0x6000. Luego salta a 0x8000: **todo el programa corre en la RAM** y el cartucho solo se usa para leer datos.

## El motor en la página 0

La puesta en marcha copia la página 3 (el motor de música) a **0x1000 en la RAM de la página 0**, donde normalmente está la BIOS. Para que funcione:

- `pagina0_ram` (88EB) y `pagina0_bios` (88F6) cambian la ranura de la página 0 escribiendo directamente en el puerto 0xA8;
- con la RAM ahí, el Z80 salta a 0x0038 de la RAM en cada interrupción: el programa pone allí `jp 8324`, su propia interrupción;
- como el motor llama a la BIOS (WRTPSG, RDPSG, GICINI, RDSLT, WRSLT), `musica_inicia` (8DC0) escribe en esas direcciones de la RAM unos `jp` a sus propias versiones (8E47-8E77).

La interrupción (8324) corre una **cadena de hasta cuatro rutinas** (8951): la 0 es el motor (0x1003), la 2 el reloj del juego (931C).

## Rehacer la ROM

    make            # el listado de cada módulo, reensamblarlo y comprobar la ROM entera
    make test

Cada uno de los 15 módulos reensambla a sus bytes y juntos dan la ROM: sha256 `9b450715a901ffb1e4d50087e08bc0b824a4a34621285188fdd03c32f573eced`. **Ni un byte sin explicar** (`tools/presupuesto.py`): el código, del trazado; cada byte de datos, en un rango con nombre y descripción.

## Los cotejos

| qué | cómo | resultado |
|---|---|---|
| la ROM | `make verify` | igual byte a byte |
| la música | `tools/musica.py` y `tools/lanza_musicas.ps1`: estado de los registros del PSG y del OPLL en cada cuadro, nuestro emulador contra openMSX | {n} grabaciones, {d} cuadros distintos |
| las pantallas | `tools/imagenes.py coteja`: la imagen decodificada contra la VRAM que deja su rutina | 0 bytes distintos en las cuatro |
| el ritmo de los GIF | `tools/lanza_ritmo.ps1`: la VRAM 600 cuadros después de empezar la demostración, contra openMSX | 0 bytes distintos |
| la prueba de sonido y la demostración | `tools/contraste.py`, `tools/lanza_contraste.ps1` | ver [Secretos](SECRETOS.html) |

## Las herramientas

- `tools/trazar.py` y `tools/cartucho.py`: el trazado de los módulos con código.
- `tools/tetris_run.py`: el cartucho ejecutado (Z80, mapper ASCII8, el puerto 0xA8 y la RAM de la página 0, SCREEN 7).
- `tools/anota.py`: los comentarios automáticos (rutinas, variables, modismos del compilador, ficha de los canales del motor).
- `tools/canciones.py`, `tools/musica.py`: las canciones leídas como el motor, tocadas y cotejadas.
- `tools/imagenes.py`, `tools/gif_juego.py`: los dibujos y los GIF.
"""
    en = f"""# Under the hood

## The ROM

**128 KB** MegaROM with an **ASCII 8 KB** mapper: 16 pages; the one seen at 0x4000 is chosen by a write to 0x6000 and the one at 0x6000 by a write to 0x6800.

| ROM | page | what | listing |
|---|---|---|---|
| 0x00000-0x000FF | 0 | header and start-up | `src/tetris_arranque.asm` (at 0x4000) |
| 0x00100-0x05FFF | 0-2 | the program, copied to RAM | `src/tetris_prog.asm` (at 0x8000) |
| 0x06000-0x07FFF | 3 | the music engine, copied to page 0 RAM | `src/tetris_p03.asm` (at 0x1000) |
| 0x08000-0x0BFFF | 4-5 | the songs (4 KB blocks) | `src/tetris_p04.asm`, `p05` |
| 0x0C000-0x0DFFF | 6 | the sign, the blocks and the letters | `src/tetris_p06.asm` |
| 0x0E000-0x1FFFF | 7-15 | the four screens | `src/tetris_p07.asm` ... `p15` |

## The disk

The v2 disk (`tetris_v2.dsk`, which is not distributed either) has its own listings in `src/disco/`: the boot sector (`tetris_arranque.asm`, at 0xC000), the loader (`tetris_cargador.asm`, block 1 at 0x0100), the program (`tetris_prog.asm`, blocks 55-60 at 0x6000) and the music engine (`tetris_musica.asm`, blocks 164-165 at 0x4000). `make disco-listado` rebuilds them, `make disco-verify` rebuilds the whole disk byte by byte and `make disco-sanity` checks that its 1440 sectors are explained (`tools/disco_mapa.py`). What changes from the cartridge is in [Cartridge and disk](CARTRIDGE-AND-DISK.html).

## Start-up

The cartridge INIT (4010) finds the RAM slot (page 3's), puts it in page 2 with ENASLT and copies ROM 0x0100-0x5FFF to 0x8000-0xDEFF in three goes, seeing pages 0, 1 and 2 at 0x6000. Then it jumps to 0x8000: **the whole program runs in RAM** and the cartridge is only used to read data.

## The engine in page 0

Start-up copies page 3 (the music engine) to **0x1000 in page 0 RAM**, where the BIOS normally is. To make that work:

- `pagina0_ram` (88EB) and `pagina0_bios` (88F6) switch page 0's slot by writing straight to port 0xA8;
- with RAM there, the Z80 jumps to RAM 0x0038 on every interrupt: the program puts `jp 8324` there, its own interrupt;
- since the engine calls the BIOS (WRTPSG, RDPSG, GICINI, RDSLT, WRSLT), `musica_inicia` (8DC0) writes `jp`s to its own versions (8E47-8E77) at those RAM addresses.

The interrupt (8324) runs a **chain of up to four routines** (8951): number 0 is the engine (0x1003), number 2 the game clock (931C).

## Rebuilding the ROM

    make            # each module's listing, reassembling it and checking the whole ROM
    make test

Each of the 15 modules reassembles to its bytes and together they give the ROM: sha256 `9b450715a901ffb1e4d50087e08bc0b824a4a34621285188fdd03c32f573eced`. **Not one byte unexplained** (`tools/presupuesto.py`): code, from the trace; every data byte, in a range with a name and a description.

## The checks

| what | how | result |
|---|---|---|
| the ROM | `make verify` | identical byte by byte |
| the music | `tools/musica.py` and `tools/lanza_musicas.ps1`: state of the PSG and OPLL registers every frame, our emulator against openMSX | {n} recordings, {d} different frames |
| the screens | `tools/imagenes.py coteja`: the decoded picture against the VRAM left by its routine | 0 different bytes in all four |
| the GIFs' pace | `tools/lanza_ritmo.ps1`: VRAM 600 frames into the demo, against openMSX | 0 different bytes |
| the sound test and the demo | `tools/contraste.py`, `tools/lanza_contraste.ps1` | see [Secrets](SECRETS.html) |

## The tools

- `tools/trazar.py` and `tools/cartucho.py`: tracing the modules with code.
- `tools/tetris_run.py`: the cartridge run (Z80, ASCII8 mapper, port 0xA8 and page 0 RAM, SCREEN 7).
- `tools/anota.py`: the automatic comments (routines, variables, compiler idioms, the engine's channel record).
- `tools/canciones.py`, `tools/musica.py`: the songs read as the engine reads them, played and checked.
- `tools/imagenes.py`, `tools/gif_juego.py`: the pictures and the GIFs.
"""
    dos("UNDER-THE-HOOD.md", "POR-DENTRO.md", en, es)


def medidas_disco():
    """Lo medido del disquete: rutinas del cartucho en el disco (work/disco/pares.json), la densidad de sus
    listados y el mapa (tools/disco_mapa.py)."""
    import json
    from collections import Counter
    import disco_mapa
    pares = json.load(open(os.path.join(W, "disco", "pares.json")))
    c = Counter(v["veredicto"].split(" ")[0] for v in pares.values())
    dens = {}
    for m in ("arranque", "cargador", "prog", "musica"):
        n = k = 0
        for ln in open(os.path.join(RAIZ, "src", "disco", "tetris_%s.asm" % m), encoding="utf-8"):
            r = re.match(r"^\t[a-z].*;([0-9a-f]{4})(.*)$", ln)
            if r and not ln.startswith("\tdef"):
                n += 1
                k += ";" in r.group(2)
        dens[m] = (n, 100.0 * k / n)
    return dict(total=len(pares), igual=c["IGUAL"], movida=c["MOVIDA"], no=c["NO"], dudosa=c["DUDOSA"],
                dens=dens, sectores=sum(n for _, n, _, _ in disco_mapa.todos()))


def cartucho_y_disco():
    md = medidas_disco()
    d = md["dens"]
    coma = lambda x: ("%.1f" % x).replace(".", ",")
    fotos_es = "\n".join("| %d | %s | bloques %d-%d |" % (r, grande("ronda_%d.png" % r, "Ronda %d" % r, True),
                                                         0x50 + 14 * r, 0x50 + 14 * r + 13) for r in range(6))
    fotos_en = "\n".join("| %d | %s | blocks %d-%d |" % (r, grande("ronda_%d.png" % r, "Round %d" % r, False),
                                                        0x50 + 14 * r, 0x50 + 14 * r + 13) for r in range(6))
    es = f"""# Cartucho y disquete

*Tetris* de BPS sali&oacute; tambi&eacute;n en disquete para MSX2. Aqu&iacute; est&aacute; desmontado el disquete **v2** (el volcado *Tetris v2 (1988)(BPS)(JP).dsk*, sha256 `c270bb00...`), rehecho byte a byte como la ROM, y comparado con el cartucho. De los otros dos volcados que hay se cuenta en qu&eacute; se diferencian (abajo).

El programa es el mismo programa en C. De las {md['total']} rutinas con nombre del cartucho, {md['igual'] + md['movida']} est&aacute;n en el disco con las mismas instrucciones ({md['igual']} id&eacute;nticas y {md['movida']} con otras direcciones), {md['dudosa']} salen en m&aacute;s de un sitio y {md['no']} cambian: las que leen las im&aacute;genes y la m&uacute;sica, la presentaci&oacute;n, la elecci&oacute;n, el final de ronda y la puesta en marcha.

## Las seis fotos del final de ronda

El cartucho tiene **una** imagen para el final de cada ronda. La funci&oacute;n que la pone (prog:9689) le pasa a la que la pinta un n&uacute;mero, `0x50 + ronda * 14`, que en el cartucho no se usa (prog:9170 lee siempre la misma imagen). En el disco ese n&uacute;mero es un **bloque**: cada ronda tiene su foto, 14 bloques de 4 KB desde el bloque `0x50 + ronda * 14`, en **SCREEN 8** (256 colores, un byte por punto).

| Ronda | La foto | En el disco |
|---|---|---|
{fotos_es}

*Sacadas de los bytes del disco; pulsa para verlas a tama&ntilde;o real (256 &times; 212). En openMSX, con el disquete arrancado, la VRAM tras cargar cada una es igual a esos 54.272 bytes: 0 bytes distintos en las seis (`tools/omsx_rondas.tcl`).*

La pantalla se apaga mientras se lee y se enciende con la foto entera; suena RE.B (RE.A tras la &uacute;ltima ronda), y sigue al llegar la m&uacute;sica a un punto o con una tecla (tras la &uacute;ltima ronda, solo con una tecla).

## Otras pantallas

La **pantalla de la partida** es la misma: los 54.272 bytes que deja en la VRAM el disco son los del cartucho. La **presentaci&oacute;n** y la **elecci&oacute;n** son dibujos distintos: en el cartucho van a la mitad de resoluci&oacute;n (cada byte de la ROM da dos puntos iguales) y en el disco a 512 puntos de ancho, con otro rotulado (&laquo;BPS Presents&raquo; caligr&aacute;fico y &laquo;TM&raquo;; el mapa con MOSCOW y m&aacute;s ciudades).

{grande("disco_presentacion.png", "La presentacion del disco", True)}

*La presentaci&oacute;n del disco (bloques 22-27, en parejas cuantas veces / qu&eacute; byte).*

{grande("disco_eleccion.png", "La eleccion del disco", True)}

*La elecci&oacute;n del disco (bloques 8-21, sin comprimir). La del cartucho est&aacute; en [Los gr&aacute;ficos](LOS-GRAFICOS.html).*

Al arrancar, el disco ense&ntilde;a esta pantalla de BPS (bloque 50) y le pinta encima &laquo;TM&raquo; con dos letras (cargador:0171); el cartucho pinta el letrero de BPS desde un dibujo de 1 bit.

{grande("disco_bps.png", "La pantalla de BPS del disco", True)}

*Sin el &laquo;TM&raquo;: comparada con lo que deja nuestro emulador del disco, solo cambian los 119 puntos de esas dos letras.*

Los **cr&eacute;ditos** dicen lo mismo en las dos versiones, pero el cartucho los pasa de 7 en 7 l&iacute;neas por una ventana y el disco los ense&ntilde;a por p&aacute;ginas (1, 1, 2, 1, 1, 2 y 3 l&iacute;neas) que aparecen y se apagan en cuatro tonos: negro, marr&oacute;n, naranja y amarillo (prog:A18B-A480).

## La m&uacute;sica

Es la misma. El motor del disco (bloques 164-165, en 0x4000) es el del cartucho 0x3000 m&aacute;s arriba: de sus 6.944 bytes, los 420 que cambian son todos direcciones. Las siete canciones (bloques 166-172, una por bloque) son las del cartucho salvo el byte alto de sus punteros. El programa le da al motor las mismas &oacute;rdenes. Lo que cambia es de d&oacute;nde sale cada canci&oacute;n: la del t&iacute;tulo se lee del disco, las tres de la partida est&aacute;n siempre en la RAM (0x1000-0x3FFF) y la prueba de sonido las guarda las siete en la VRAM.

## La protecci&oacute;n

El sector 41 del disco es un sector largo: tras 100 bytes 0xE5 lleva el relleno de la pista, la cabecera entera del sector siguiente (`A1 A1 A1 FE 02 00 07 02`) y su marca de datos con **HPR-0006** detr&aacute;s, en +0xF0; el sector 42 empieza por la firma. El disco lo lee dos veces: al arrancar (cargador:0B68) y **cada vez que se entra en la elecci&oacute;n** (prog:7418). Si la lectura da error de datos o de sector, la rutina de errores busca un tramo de 512 bytes que sume 0xE9 con la firma en +0xF0; si no la encuentra, el programa se cuelga. La marca empieza con el byte bajo de la rutina de errores, as&iacute; que una lectura sin error pasa.

El cartucho conserva la misma rutina (prog:8B07), sin nadie que la llame y con la marca empezando en 0. Es la protecci&oacute;n de los disquetes de la Konami Game Collection (ver [Curiosidades](CURIOSIDADES.html)).

## Leer el disco

El disco no tiene ficheros: todo se lee por bloques de 4 KB (8 sectores) con la BDOS. Antes de cada lectura el programa escribe dos marcas al final del b&uacute;fer (`0xCFFC = 0x675F`, `0xCFFE = 0xF136`); si despu&eacute;s siguen all&iacute;, la lectura no ha tra&iacute;do nada, as&iacute; que espera una tecla y lo vuelve a intentar (prog:B75F). Hay tambi&eacute;n una rutina que **escribe** un bloque (BDOS 0x30, prog:B630 y su copia en cargador:09A6) que nadie llama. Son las &uacute;nicas escrituras del programa, as&iacute; que **los r&eacute;cords no se guardan en el disco**: como en el cartucho, se pierden al apagar.

## Lo que hay en el disco y no se lee

Los 1440 sectores est&aacute;n explicados en `tools/disco_mapa.py`. Sin leer quedan: una franja del horizonte sin comprimir (bloques 28-35), la parte baja de la pantalla de la partida sin comprimir (43-49), el letrero de BPS sin comprimir (51-54), un tramado (61-66), HIGH SCORE otra vez con otra cabecera (173) y relleno (0x40 y 0xE5). Al final del bloque 1 quedan restos de otro programa, con los textos &laquo;Not file name&raquo;, &laquo;File not found&raquo; y &laquo;Program Ok.&raquo;.

## Los otros dos disquetes

- **(JP)(en)**: igual que el v2 salvo los sectores 376-399, que son la parte baja de la pantalla de la partida que nadie lee. Se juega igual.
- **(JP)**: el mismo programa, con otras direcciones, salvo cuatro cosas:
  - **el mando**: lee el mando sin preparar antes el registro 7 del PSG y escribe 0xCC u 0x83 en el registro 15; el v2 y el cartucho preparan el registro 7 (psg_puerto) y escriben 0xCF u 0x8F;
  - **la comprobaci&oacute;n de la elecci&oacute;n**, desactivada: la marca empieza en 0 y, donde el v2 se cuelga, vuelve como si el disco fuera bueno (la del arranque s&iacute; est&aacute;);
  - **TECHNOTRIS**: un byte, el instrumento de la pista del canal A del PSG en el arreglo de MSX-MUSIC (0x0C en vez de 0x0A). Tocada por el motor con ese byte, nuestro emulador y openMSX dan 0 cuadros distintos; frente a la del v2 cambia el volumen de ese canal en 2.331 cuadros, y el arreglo de PSG no cambia nada;
  - en los restos del final del bloque 1, &laquo;Disk full !&raquo;.

Como el cartucho tiene el mando y la m&uacute;sica del v2, todo apunta a que sale del v2; es una suposici&oacute;n, no algo medido.

## Rutina a rutina

| Listado | Instrucciones | Comentadas |
|---|---|---|
| arranque (sector 0) | {d['arranque'][0]} | {coma(d['arranque'][1])} % |
| cargador (bloque 1) | {d['cargador'][0]} | {coma(d['cargador'][1])} % |
| prog (bloques 55-60) | {d['prog'][0]} | {coma(d['prog'][1])} % |
| m&uacute;sica (bloques 164-165) | {d['musica'][0]} | {coma(d['musica'][1])} % |

`make disco-verify` rehace el disquete entero byte a byte; `make disco-sanity` comprueba que los {md['sectores']} sectores est&aacute;n explicados. Las notas del cartucho pasan solas a las rutinas iguales (`tools/disco_rom.py`, `tools/notas_disco.py`).
"""
    en = f"""# Cartridge and disk

BPS's *Tetris* also came out on disk for the MSX2. The **v2** disk (the dump *Tetris v2 (1988)(BPS)(JP).dsk*, sha256 `c270bb00...`) is taken apart here, rebuilt byte by byte like the ROM, and compared with the cartridge. The other two dumps are described by how they differ (below).

It is the same program in C. Of the cartridge's {md['total']} named routines, {md['igual'] + md['movida']} are on the disk with the same instructions ({md['igual']} identical and {md['movida']} at other addresses), {md['dudosa']} turn up in more than one place and {md['no']} change: the ones that read the pictures and the music, the title, the selection, the end of a round and the start-up.

## The six end-of-round photos

The cartridge has **one** picture for the end of every round. The function that shows it (prog:9689) passes the drawing routine a number, `0x50 + round * 14`, which the cartridge ignores (prog:9170 always reads the same picture). On the disk that number is a **block**: each round has its own photo, 14 blocks of 4 KB from block `0x50 + round * 14`, in **SCREEN 8** (256 colours, one byte per dot).

| Round | The photo | On the disk |
|---|---|---|
{fotos_en}

*Drawn from the disk bytes; click for the real size (256 &times; 212). In openMSX, with the disk booted, the VRAM after loading each one equals those 54,272 bytes: 0 bytes different in all six (`tools/omsx_rondas.tcl`).*

The screen is switched off while reading and comes back with the whole photo; RE.B plays (RE.A after the last round), and the game moves on when the music reaches a point or a key is pressed (after the last round, only with a key).

## Other screens

The **game screen** is the same: the 54,272 bytes the disk leaves in VRAM are the cartridge's. The **title** and the **selection** are different drawings: on the cartridge they are at half resolution (each ROM byte gives two equal dots) and on the disk 512 dots wide, with other lettering ("BPS Presents" in script and "TM"; the map with MOSCOW and more towns).

{grande("disco_presentacion.png", "The disk title", False)}

*The disk title (blocks 22-27, in pairs count / byte).*

{grande("disco_eleccion.png", "The disk selection", False)}

*The disk selection (blocks 8-21, uncompressed). The cartridge's is in [The graphics](THE-GRAPHICS.html).*

At start-up the disk shows this BPS screen (block 50) and paints "TM" over it with two letters (cargador:0171); the cartridge paints the BPS logo from a 1-bit drawing.

{grande("disco_bps.png", "The disk BPS screen", False)}

*Without the "TM": compared with what our disk emulator leaves, only the 119 dots of those two letters change.*

The **credits** say the same in both versions, but the cartridge scrolls them 7 lines at a time through a window, and the disk shows them in pages (1, 1, 2, 1, 1, 2 and 3 lines) that fade in and out in four shades: black, brown, orange and yellow (prog:A18B-A480).

## The music

It is the same. The disk's engine (blocks 164-165, at 0x4000) is the cartridge's 0x3000 higher: of its 6,944 bytes, the 420 that change are all addresses. The seven songs (blocks 166-172, one per block) are the cartridge's except for the high byte of their pointers. The program gives the engine the same commands. What changes is where each song comes from: the title song is read from disk, the three game songs stay in RAM (0x1000-0x3FFF) and the sound test keeps all seven in VRAM.

## The protection

Sector 41 of the disk is a long sector: after 100 bytes of 0xE5 it holds the track gap, the whole header of the next sector (`A1 A1 A1 FE 02 00 07 02`) and its data mark with **HPR-0006** after it, at +0xF0; sector 42 starts with the signature. The disk reads it twice: at start-up (cargador:0B68) and **every time the selection screen is entered** (prog:7418). If the read gives a data or sector error, the error routine looks for a 512-byte stretch summing to 0xE9 with the signature at +0xF0; if it is not there, the program hangs. The flag starts as the low byte of the error routine, so a read without error passes.

The cartridge keeps the same routine (prog:8B07), with nobody calling it and the flag starting at 0. It is the protection of the Konami Game Collection disks (see [Curiosities](CURIOSITIES.html)).

## Reading the disk

The disk has no files: everything is read in 4 KB blocks (8 sectors) through the BDOS. Before each read the program writes two marks at the end of the buffer (`0xCFFC = 0x675F`, `0xCFFE = 0xF136`); if they are still there afterwards, the read brought nothing, so it waits for a key and tries again (prog:B75F). There is also a routine that **writes** a block (BDOS 0x30, prog:B630 and its copy at cargador:09A6) that nobody calls. They are the program's only writes, so **the high scores are not saved to disk**: as on the cartridge, they are lost when switching off.

## What is on the disk and never read

All 1440 sectors are explained in `tools/disco_mapa.py`. Never read: an uncompressed strip of the skyline (blocks 28-35), the lower part of the game screen uncompressed (43-49), the uncompressed BPS logo (51-54), a dither pattern (61-66), HIGH SCORE again with another header (173) and filler (0x40 and 0xE5). At the end of block 1 there are leftovers of another program, with the texts "Not file name", "File not found" and "Program Ok.".

## The other two disks

- **(JP)(en)**: the same as v2 except sectors 376-399, the lower part of the game screen that nobody reads. It plays the same.
- **(JP)**: the same program, at other addresses, except for four things:
  - **the joystick**: it reads the joystick without first setting PSG register 7 and writes 0xCC or 0x83 to register 15; v2 and the cartridge set register 7 (psg_puerto) and write 0xCF or 0x8F;
  - **the selection check**, switched off: the flag starts at 0 and, where v2 hangs, it returns as if the disk were good (the start-up one is there);
  - **TECHNOTRIS**: one byte, the instrument of the PSG channel A track in the MSX-MUSIC arrangement (0x0C instead of 0x0A). Played by the engine with that byte, our emulator and openMSX give 0 different frames; against v2's the volume of that channel changes in 2,331 frames, and the PSG arrangement does not change at all;
  - in the leftovers at the end of block 1, "Disk full !".

Since the cartridge has v2's joystick and music, everything points to it coming from v2; that is an assumption, not something measured.

## Routine by routine

| Listing | Instructions | Commented |
|---|---|---|
| arranque (sector 0) | {d['arranque'][0]} | {d['arranque'][1]:.1f} % |
| cargador (block 1) | {d['cargador'][0]} | {d['cargador'][1]:.1f} % |
| prog (blocks 55-60) | {d['prog'][0]} | {d['prog'][1]:.1f} % |
| music (blocks 164-165) | {d['musica'][0]} | {d['musica'][1]:.1f} % |

`make disco-verify` rebuilds the whole disk byte by byte; `make disco-sanity` checks that the {md['sectores']} sectors are explained. The cartridge notes pass by themselves to the identical routines (`tools/disco_rom.py`, `tools/notas_disco.py`).
"""
    dos("CARTRIDGE-AND-DISK.md", "CARTUCHO-Y-DISCO.md", en, es)


def paginas():
    cartucho_y_disco()
    el_juego()
    las_piezas()
    la_musica()
    los_textos()
    los_graficos()
    secretos()
    curiosidades()
    por_dentro()


if __name__ == "__main__":
    a = sys.argv[1:]
    if a == ["ficheros"]:
        ficheros()
    elif a == ["paginas"]:
        paginas()
    else:
        sys.exit(__doc__)
