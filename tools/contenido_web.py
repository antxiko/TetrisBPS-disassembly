#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de ningun juego: lo leen de aqui.

Las cifras estan medidas sobre los modulos del cartucho: CODIGO son los bloques de codigo de los trazados de los
tres modulos con codigo (work/<m>.trace.json: arranque, prog, p03) y DATOS el resto de los 131.072 bytes; RUTINAS
las etiquetas de los listados de esos tres; INSTRUCCIONES y COMENTARIOS los de tools/densidad.py.
tests/test_web.py las vuelve a medir.
"""

NOMBRE = "Tetris"
EMPRESA = "BPS"
ANIO = 1988
REPOSITORIO = "https://github.com/antxiko/TetrisBPS-disassembly"

CODIGO = 22816
DATOS = 108256
RUTINAS = 1086
INSTRUCCIONES = 11064
COMENTARIOS = 4466


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


CIFRAS_EXTRA = {
    "es": [("14", "versiones de las 7 canciones (FM y PSG) con 0 cuadros distintos de openMSX"),
           ("16", "p&aacute;ginas de 8 KB que rehacen la ROM byte a byte")],
    "en": [("14", "versions of the 7 songs (FM and PSG) with 0 frames different from openMSX"),
           ("16", "8 KB pages that rebuild the ROM byte by byte")],
}

PIE_LEGAL = {
    "es": "<em>Tetris</em> para MSX2 lo public&oacute; Bullet-Proof Software (BPS) en 1988, en un cartucho de 128 KB "
          "(Tetris (c) 1987 Academysoft-Elorg, licencia de Andromeda Software, Mirrorsoft y Sphere). Todos los "
          "derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio "
          "y documentaci&oacute;n, y la imagen del cartucho no se distribuye.",
    "en": "<em>Tetris</em> for the MSX2 was published by Bullet-Proof Software (BPS) in 1988, on a 128 KB cartridge "
          "(Tetris (c) 1987 Academysoft-Elorg, licensed through Andromeda Software, Mirrorsoft and Sphere). All "
          "rights in the game remain with their holders. This is preservation, study and documentation work, and "
          "the cartridge image is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Tetris (BPS, MSX2) - desensamblado comentado del cartucho",
        claim="El Tetris de Bullet-Proof Software para MSX2: seis rondas de diez fases de 25 l&iacute;neas, con "
              "filas de basura y la catedral de San Basilio al acabar cada ronda. Un programa escrito en C que se "
              "copia entero a la RAM, y un motor de m&uacute;sica de Goblin Sound con dos arreglos de cada "
              "canci&oacute;n, uno para MSX-MUSIC y otro para el PSG. La ROM entera desmontada y rehecha byte a "
              "byte, las 7 canciones en las dos versiones id&eacute;nticas a openMSX, partidas en GIF, todos los "
              "dibujos sacados de la ROM, una prueba de sonido escondida y una demostraci&oacute;n que se graba "
              "con la &uacute;ltima partida. Y el disquete, desmontado y rehecho tambi&eacute;n: seis fotos para "
              "los finales de ronda, otro t&iacute;tulo, otro mapa y la protecci&oacute;n en marcha.",
        ficha=["Bullet-Proof Software - <b>(c) 1988 BULLET-PROOF SOFTWARE</b>",
               "Cartucho de <b>128 KB</b> (MegaROM ASCII de 8 KB)", "<b>MSX2</b> (con MSX-MUSIC si la hay)",
               "Volcado <b>9b450715...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas del juego.</b> Las im&aacute;genes salen de los bytes de la ROM "
              "con los mismos pasos que el programa, y los GIF son el cartucho <b>ejecutado por un emulador "
              "propio</b> (<code>tools/tetris_run.py</code>), cotejado con openMSX (ver Por dentro).",
    ),
    "en": dict(
        titulo="Tetris (BPS, MSX2) - commented disassembly of the cartridge",
        claim="Bullet-Proof Software's Tetris for the MSX2: six rounds of ten stages of 25 lines, with garbage rows "
              "and Saint Basil's Cathedral at the end of each round. A program written in C that copies itself "
              "whole into RAM, and a Goblin Sound music engine with two arrangements of every song, one for "
              "MSX-MUSIC and one for the PSG. The whole ROM taken apart and rebuilt byte by byte, the 7 songs in "
              "both versions identical to openMSX, games in GIF, every picture drawn from the ROM, a hidden sound "
              "test and a demo that records your last game. And the disk, taken apart and rebuilt too: six photos for the "
              "ends of the rounds, another title, another map and the protection at work.",
        ficha=["Bullet-Proof Software - <b>(c) 1988 BULLET-PROOF SOFTWARE</b>",
               "<b>128 KB</b> cartridge (ASCII 8 KB MegaROM)", "<b>MSX2</b> (with MSX-MUSIC if present)",
               "Dump <b>9b450715...</b>"],
        aviso="<b>There are no screenshots of the game here.</b> The pictures come from the ROM bytes, decoded "
              "with the program's own steps, and the GIFs are the cartridge <b>run by our own emulator</b> "
              "(<code>tools/tetris_run.py</code>), checked against openMSX (see Under the hood).",
    ),
}

# Los tres bloques: el juego | curiosidades | por dentro.
# (en, es, titulo en, titulo es, que hay en, que hay es)
PAGINAS = [
    [("THE-GAME.html", "EL-JUEGO.html", "The game", "El juego",
      "how it is played, rounds and stages, speeds, scoring, and games in GIF",
      "c&oacute;mo se juega, rondas y fases, velocidades, puntos y partidas en GIF"),
     ("THE-PIECES.html", "LAS-PIEZAS.html", "The pieces", "Las piezas",
      "the seven pieces and their turns, how the next one is chosen, the well and the garbage",
      "las siete piezas y sus giros, c&oacute;mo se elige la siguiente, el pozo y la basura"),
     ("THE-MUSIC.html", "LA-MUSICA.html", "The music", "La m&uacute;sica",
      "the 7 songs in MSX-MUSIC and in PSG, identical to openMSX",
      "las 7 canciones en MSX-MUSIC y en PSG, id&eacute;nticas a openMSX"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "every text in the cartridge", "todos los textos del cartucho"),
     ("THE-GRAPHICS.html", "LOS-GRAFICOS.html", "The graphics", "Los gr&aacute;ficos",
      "every picture in the ROM with who uses it", "todos los dibujos de la ROM con qui&eacute;n los usa"),
     ("CARTRIDGE-AND-DISK.html", "CARTUCHO-Y-DISCO.html", "Cartridge and disk", "Cartucho y disquete",
      "the disk version: six photos for the ends of the rounds, other title and map, the protection in use, the "
      "other two disks",
      "la versi&oacute;n en disquete: seis fotos para los finales de ronda, otro t&iacute;tulo y otro mapa, la "
      "protecci&oacute;n en marcha, los otros dos disquetes")],
    [("SECRETS.html", "SECRETOS.html", "Secrets", "Secretos",
      "the hidden sound test, the demo that records your game, the keys",
      "la prueba de sonido escondida, la demostraci&oacute;n que graba tu partida, las teclas"),
     ("CURIOSITIES.html", "CURIOSIDADES.html", "Curiosities", "Curiosidades",
      "a game written in C, a sleeping bug in the music engine, the factory records, leftovers",
      "un juego escrito en C, un fallo dormido en el motor de m&uacute;sica, los records de f&aacute;brica, "
      "restos")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "the ROM map, the program in RAM, the engine in page 0, rebuilding the ROM, the checks, the tools",
      "el mapa de la ROM, el programa en la RAM, el motor en la p&aacute;gina 0, rehacer la ROM, los cotejos, "
      "las herramientas")],
]

VIEJAS = {}

LOGOTIPO = "logotipo.png"
