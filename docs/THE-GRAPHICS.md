# The graphics

Every picture in the ROM, drawn from its bytes with the program's own steps (`tools/imagenes.py`: each decoder is the program's routine moved to Python). The four screens are **SCREEN 7** (512 × 212 dots, 16 colours); compared with the VRAM left by their routine running in our emulator, **0 different bytes** in all four. The game uses no sprites (R#8 = 0x2A: off).

| picture | ROM | format | who uses it |
|---|---|---|---|
| [pantalla_presentacion.png](imagenes/pantalla_presentacion.png) | p07:0000-p08:166C | 4-bit RLE (low nibble the colour, high how many) | imagen_titulo 90A7 / 90C6; paleta D907 |
| [pantalla_eleccion.png](imagenes/pantalla_eleccion.png) | p08:168F-p0C:008E | uncompressed: each byte gives two | imagen_eleccion 9037 / 907D; paleta D8E7 |
| [pantalla_partida.png](imagenes/pantalla_partida.png) | p0C:008F-p0E:1507 | RLE with the previous run's colour | imagen_partida 90E9 / 911C; paleta 9B9F |
| [pantalla_final_ronda.png](imagenes/pantalla_final_ronda.png) | p0E:1510-p0F:1BE3 | 4-bit RLE | imagen_final_ronda 9170 / 90C6; paleta 9BDF |
| [letrero.png](imagenes/letrero.png) | p06:0000-01DC | 1 bit, in runs of bits (7 of count, 1 of value) | descomprime 80DB, dibujo1bit_a_vram 812B (al arrancar) |
| [bloques_x3.png](imagenes/bloques_x3.png) | p06:0204-03B3 | 9 blocks of 16 x 8, 3 planes | bloques_a_vram 929F, pinta_bloque 9290 (cada casilla del pozo) |
| [letras_tele.png](imagenes/letras_tele.png) | p06:03B4-07B3 | 64 letters of 16 x 8, 1 bit | fuente_a_vram2 92D1, letra_pinta 91DF, pinta_letra 809A |

## The screens

[![The title screen](imagenes/pantalla_presentacion_tele.png)](imagenes/pantalla_presentacion.png)

[![The selection screen](imagenes/pantalla_eleccion_tele.png)](imagenes/pantalla_eleccion.png)

[![The game screen](imagenes/pantalla_partida_tele.png)](imagenes/pantalla_partida.png)

[![The end of a round](imagenes/pantalla_final_ronda_tele.png)](imagenes/pantalla_final_ronda.png)

*At double height, as on the TV; click for the real size.*

## The start-up sign

![The BPS sign](imagenes/letrero.png)

*The BPS logo in 1 bit (384 × 80), painted at power-on.*

## The blocks and the letters

![The nine blocks](imagenes/bloques_x3.png)

*The 9 blocks: 0 and those for the pieces' colours 1-7 (and 8). Enlarged 3 times.*

![The 64 letters](imagenes/letras_tele.png)

*The 64 letters, 0x20 to 0x5F. The program keeps them in VRAM rows 0xDC and 0xE4, below the screen, and copies and colours them with VDP commands.*

## What the program does not read

- p08:166D-168E: 34 bytes between two pictures, shaped like a 16-colour palette.
- p0E:1508-150F and p0F:1BE4-1C14: RLE-shaped bytes after two pictures.
