# Cartucho y disquete

*Tetris* de BPS sali&oacute; tambi&eacute;n en disquete para MSX2. Aqu&iacute; est&aacute; desmontado el disquete **v2** (el volcado *Tetris v2 (1988)(BPS)(JP).dsk*, sha256 `c270bb00...`), rehecho byte a byte como la ROM, y comparado con el cartucho. De los otros dos volcados que hay se cuenta en qu&eacute; se diferencian (abajo).

El programa es el mismo programa en C. De las 283 rutinas con nombre del cartucho, 227 est&aacute;n en el disco con las mismas instrucciones (39 id&eacute;nticas y 188 con otras direcciones), 4 salen en m&aacute;s de un sitio y 52 cambian: las que leen las im&aacute;genes y la m&uacute;sica, la presentaci&oacute;n, la elecci&oacute;n, el final de ronda y la puesta en marcha.

## Las seis fotos del final de ronda

El cartucho tiene **una** imagen para el final de cada ronda. La funci&oacute;n que la pone (prog:9689) le pasa a la que la pinta un n&uacute;mero, `0x50 + ronda * 14`, que en el cartucho no se usa (prog:9170 lee siempre la misma imagen). En el disco ese n&uacute;mero es un **bloque**: cada ronda tiene su foto, 14 bloques de 4 KB desde el bloque `0x50 + ronda * 14`, en **SCREEN 8** (256 colores, un byte por punto).

| Ronda | La foto | En el disco |
|---|---|---|
| 0 | [![Ronda 0](../imagenes/ronda_0_tele.png)](../imagenes/ronda_0.png) | bloques 80-93 |
| 1 | [![Ronda 1](../imagenes/ronda_1_tele.png)](../imagenes/ronda_1.png) | bloques 94-107 |
| 2 | [![Ronda 2](../imagenes/ronda_2_tele.png)](../imagenes/ronda_2.png) | bloques 108-121 |
| 3 | [![Ronda 3](../imagenes/ronda_3_tele.png)](../imagenes/ronda_3.png) | bloques 122-135 |
| 4 | [![Ronda 4](../imagenes/ronda_4_tele.png)](../imagenes/ronda_4.png) | bloques 136-149 |
| 5 | [![Ronda 5](../imagenes/ronda_5_tele.png)](../imagenes/ronda_5.png) | bloques 150-163 |

*Sacadas de los bytes del disco; pulsa para verlas a tama&ntilde;o real (256 &times; 212). En openMSX, con el disquete arrancado, la VRAM tras cargar cada una es igual a esos 54.272 bytes: 0 bytes distintos en las seis (`tools/omsx_rondas.tcl`).*

La pantalla se apaga mientras se lee y se enciende con la foto entera; suena RE.B (RE.A tras la &uacute;ltima ronda), y sigue al llegar la m&uacute;sica a un punto o con una tecla (tras la &uacute;ltima ronda, solo con una tecla).

## Otras pantallas

La **pantalla de la partida** es la misma: los 54.272 bytes que deja en la VRAM el disco son los del cartucho. La **presentaci&oacute;n** y la **elecci&oacute;n** son dibujos distintos: en el cartucho van a la mitad de resoluci&oacute;n (cada byte de la ROM da dos puntos iguales) y en el disco a 512 puntos de ancho, con otro rotulado (&laquo;BPS Presents&raquo; caligr&aacute;fico y &laquo;TM&raquo;; el mapa con MOSCOW y m&aacute;s ciudades).

[![La presentacion del disco](../imagenes/disco_presentacion_tele.png)](../imagenes/disco_presentacion.png)

*La presentaci&oacute;n del disco (bloques 22-27, en parejas cuantas veces / qu&eacute; byte).*

[![La eleccion del disco](../imagenes/disco_eleccion_tele.png)](../imagenes/disco_eleccion.png)

*La elecci&oacute;n del disco (bloques 8-21, sin comprimir). La del cartucho est&aacute; en [Los gr&aacute;ficos](LOS-GRAFICOS.html).*

Al arrancar, el disco ense&ntilde;a esta pantalla de BPS (bloque 50) y le pinta encima &laquo;TM&raquo; con dos letras (cargador:0171); el cartucho pinta el letrero de BPS desde un dibujo de 1 bit.

[![La pantalla de BPS del disco](../imagenes/disco_bps_tele.png)](../imagenes/disco_bps.png)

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
| arranque (sector 0) | 32 | 65,6 % |
| cargador (bloque 1) | 1404 | 42,4 % |
| prog (bloques 55-60) | 8601 | 41,3 % |
| m&uacute;sica (bloques 164-165) | 2108 | 41,0 % |

`make disco-verify` rehace el disquete entero byte a byte; `make disco-sanity` comprueba que los 1440 sectores est&aacute;n explicados. Las notas del cartucho pasan solas a las rutinas iguales (`tools/disco_rom.py`, `tools/notas_disco.py`).
