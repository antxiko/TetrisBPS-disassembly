# Los gráficos

Todos los dibujos de la ROM, sacados de sus bytes con los mismos pasos que el programa (`tools/imagenes.py`: cada decodificador es la rutina del programa pasada a Python). Las cuatro pantallas son de **SCREEN 7** (512 × 212 puntos, 16 colores); comparadas con la VRAM que deja su rutina corriendo en nuestro emulador, **0 bytes distintos** en las cuatro. El juego no usa sprites (R#8 = 0x2A: apagados).

| dibujo | ROM | formato | quién lo usa |
|---|---|---|---|
| [pantalla_presentacion.png](../imagenes/pantalla_presentacion.png) | p07:0000-p08:166C | RLE de 4 bits (nibble bajo el color, alto cuántas) | imagen_titulo 90A7 / 90C6; paleta D907 |
| [pantalla_eleccion.png](../imagenes/pantalla_eleccion.png) | p08:168F-p0C:008E | sin comprimir: cada byte da dos | imagen_eleccion 9037 / 907D; paleta D8E7 |
| [pantalla_partida.png](../imagenes/pantalla_partida.png) | p0C:008F-p0E:1507 | RLE con el color de la tanda anterior | imagen_partida 90E9 / 911C; paleta 9B9F |
| [pantalla_final_ronda.png](../imagenes/pantalla_final_ronda.png) | p0E:1510-p0F:1BE3 | RLE de 4 bits | imagen_final_ronda 9170 / 90C6; paleta 9BDF |
| [letrero.png](../imagenes/letrero.png) | p06:0000-01DC | 1 bit, en tandas de bits (7 de cuenta y 1 de valor) | descomprime 80DB, dibujo1bit_a_vram 812B (al arrancar) |
| [bloques_x3.png](../imagenes/bloques_x3.png) | p06:0204-03B3 | 9 bloques de 16 x 8, 3 planos | bloques_a_vram 929F, pinta_bloque 9290 (cada casilla del pozo) |
| [letras_tele.png](../imagenes/letras_tele.png) | p06:03B4-07B3 | 64 letras de 16 x 8, 1 bit | fuente_a_vram2 92D1, letra_pinta 91DF, pinta_letra 809A |

## Las pantallas

[![La presentación](../imagenes/pantalla_presentacion_tele.png)](../imagenes/pantalla_presentacion.png)

[![La elección](../imagenes/pantalla_eleccion_tele.png)](../imagenes/pantalla_eleccion.png)

[![La partida](../imagenes/pantalla_partida_tele.png)](../imagenes/pantalla_partida.png)

[![El final de ronda](../imagenes/pantalla_final_ronda_tele.png)](../imagenes/pantalla_final_ronda.png)

*A doble alto, como en la tele; pulsa para verlas a tamaño real.*

## El letrero del arranque

![El letrero de BPS](../imagenes/letrero.png)

*El logotipo de BPS en 1 bit (384 × 80), que se pinta al encender.*

## Los bloques y las letras

![Los nueve bloques](../imagenes/bloques_x3.png)

*Los 9 bloques: el 0 y los de los colores 1-7 de las piezas (y el 8). Ampliados 3 veces.*

![Las 64 letras](../imagenes/letras_tele.png)

*Las 64 letras, de 0x20 a 0x5F. El programa las guarda en las filas 0xDC y 0xE4 de la VRAM, debajo de la pantalla, y las copia y colorea con órdenes del VDP.*

## Lo que el programa no lee

- p08:166D-168E: 34 bytes entre dos imágenes, con forma de paleta de 16 colores.
- p0E:1508-150F y p0F:1BE4-1C14: bytes con forma de RLE detrás de dos imágenes.
