# La música

La música es de **Goblin Sound** y el motor lleva su firma: "ODA-Q (C) Copyright 1988 Goblin Sound All Rights Reserved." (p03:1006). El programa copia la página 3 de la ROM a la RAM de la página 0 (0x1000) y lo llama cada cuadro desde la interrupción.

## Dos arreglos de cada canción

Al empezar, el motor busca un **MSX-MUSIC** en las ranuras: "APRLOPLL" (el que va dentro del ordenador) o "PAC2OPLL" (el FM-PAC, al que enciende escribiendo en su 0x7FF6). **Cada canción trae dos arreglos**: uno de 8 a 10 pistas para el FM (9 canales del OPLL, por los puertos 0x7C/0x7D) y otro de 3 pistas para el PSG; el motor toca el que toca (`cancion`, 1479).

## Las canciones

| n.º | nombre | suena en | vuelta | escuchar |
|---|---|---|---|---|
| 1 | TITLE | la presentaci&oacute;n (D4B1) | 67.2 s | [FM](../musica/fm_1.mp3) - [PSG](../musica/psg_1.mp3) |
| 2 | TECHNOTRIS | la partida, si se elige (y la pantalla de elecci&oacute;n, A9B9) | 55.0 s | [FM](../musica/fm_2.mp3) - [PSG](../musica/psg_2.mp3) |
| 3 | KARINKA | la partida, si se elige | 48.0 s | [FM](../musica/fm_3.mp3) - [PSG](../musica/psg_3.mp3) |
| 4 | TROIKA | la partida, si se elige | 54.6 s | [FM](../musica/fm_4.mp3) - [PSG](../musica/psg_4.mp3) |
| 5 | RE.A | el final de la &uacute;ltima ronda (96D0) | 31.4 s | [FM](../musica/fm_5.mp3) - [PSG](../musica/psg_5.mp3) |
| 6 | RE.B | el final de las otras rondas (96D9) | 32.0 s | [FM](../musica/fm_6.mp3) - [PSG](../musica/psg_6.mp3) |
| 7 | HIGH SCORE | la prueba de sonido (el caso por defecto de 8E89) | 32.1 s | [FM](../musica/fm_7.mp3) - [PSG](../musica/psg_7.mp3) |

Los nombres son los de la prueba de sonido escondida (ver [Secretos](SECRETOS.html)). La vuelta sale de la partitura (unidades × 256 / tempo, a 60 cuadros por segundo). Los MP3 son una pasada entera, grabados en openMSX: el FM en una Panasonic FS-A1GT (con MSX-MUSIC) y el PSG en un Sony HB-F900 (sin él).

## Cotejado con openMSX

Cada canción, en sus dos versiones, se toca con el motor del cartucho en nuestro emulador y en openMSX, y se compara **el estado de todos los registros del PSG y del OPLL en cada cuadro**: 16 grabaciones, **0 cuadros distintos** (`tools/musica.py`, de 3.698 a 4.299 cuadros cada una, siempre más de una vuelta).

## El motor

- **12 canales**: 9 de FM y 3 de PSG (las fichas de 166A). Con el FM, los canales 6 a 8 pueden ser la batería del OPLL (modo ritmo).
- **La partitura** (`partitura`, 16B7): bytes por debajo de 0xC0 son notas (con su duración en los bits altos), 0xC0-0xD7 silencios, 0xD8-0xEF notas largas y 0xF0-0xFE órdenes: llamar, saltar, volver, condiciones (una con el registro R: al azar), tempo, volumen, instrumento, transporte, envolventes, ruido.
- **El tempo** suma una fracción por cuadro (143F, 1441), así que una vuelta no dura un número entero de cuadros.
- **Órdenes al motor** (`entrada_orden`, 0x1000): 0-15 por la tabla de 1264 (iniciar, parar, fundidos, la tabla de canciones, el estado); 0x10 en adelante, una canción; 0x80 en adelante, un efecto. El juego usa seis efectos: girar, mover, dejar caer, línea... (`sonido`, 958E).
