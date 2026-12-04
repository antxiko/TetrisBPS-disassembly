# El juego

*Tetris* de **Bullet-Proof Software** (BPS) para MSX2, de 1988, en un cartucho de 128 KB. El de siempre: piezas de cuatro cuadros que caen en un pozo de 10 de ancho; las filas completas desaparecen. Esta versión lo organiza en **seis rondas de diez fases**, cada fase pide **25 líneas** y se juega con **3 vidas**.

[![La pantalla de la presentación](../imagenes/pantalla_presentacion_tele.png)](../imagenes/pantalla_presentacion.png)

*La presentación, sacada de la ROM (páginas 7 y 8) con los pasos del propio programa. Pulsa para verla a tamaño real (512 x 212, los puntos de SCREEN 7).*

![La presentación con los créditos pasando](../imagenes/presentacion.gif)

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

[![La pantalla de elección](../imagenes/pantalla_eleccion_tele.png)](../imagenes/pantalla_eleccion.png)

Antes de jugar se elige la **ronda** (0-5) y la **fase** (0-9) con dos recuadros que se mueven, y luego la música de la partida: SILENCE, TECHNOTRIS, KARINKA o TROIKA, que suena al elegirla (`eleccion`, A700). La función devuelve ronda × 10 + fase.

## Rondas y fases

- **La ronda** decide las **filas de basura** con que empieza cada fase (tabla B7A6): 0, 3, 6, 8, 10, 12 filas para las rondas 0 a 5. Cada fila lleva de 3 a 7 cuadros al azar, de colores al azar (`pozo_nuevo`, CC9F).
- **La fase** decide **la velocidad** (tabla B7BA): la pieza baja una fila cuando el reloj del juego (9333, que la interrupción sube 9 cada cuadro) llega a la espera de la fase.

| fase | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|---|
| espera (B7BA) | 1000 | 900 | 800 | 700 | 600 | 500 | 400 | 300 | 200 | 150 |
| cuadros por fila (espera / 9, hacia arriba) | 112 | 100 | 89 | 78 | 67 | 56 | 45 | 34 | 23 | 17 |

- **Cada fase** pide **25 líneas** (tabla B7CE, 25 en las diez). Al hacerlas sale el resumen y la fase siguiente; tras la fase 9, el final de la ronda y la ronda siguiente, hasta la 5, que se repite.
- **Una vida se pierde** cuando una pieza se posa sin caber del todo en el pozo (la fila de salida, Y < 4: C257). El pozo se llena de color y se vacía (`llena_pozo`, CA74), las vidas parpadean y la fase vuelve a empezar con basura nueva. Sin vidas, **GAME OVER** y la tabla de records.

[![La pantalla de la partida](../imagenes/pantalla_partida_tele.png)](../imagenes/pantalla_partida.png)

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

[![El final de ronda: la catedral de San Basilio](../imagenes/pantalla_final_ronda_tele.png)](../imagenes/pantalla_final_ronda.png)

Al pasar la fase 9 sale **la catedral de San Basilio** de Moscú (páginas 0x0E y 0x0F, `final_ronda`, 9689) con la canción RE.B; tras la última ronda, con RE.A, y espera a que acabe la canción o se pulse algo.

## La demostración

Sin tocar nada, tras la presentación y los créditos el juego se juega solo:

![La demostración del arranque: el guion de la ronda 0](../imagenes/demostracion.gif)

*La primera demostración después de encender: el guion de la ronda 0 que trae la ROM (B94A), jugado por el propio juego en nuestro emulador.*

![La demostración de la ronda 5, con 12 filas de basura](../imagenes/demostracion_nivel5.gif)

*El otro guion de la ROM (BB3E): ronda 5, con sus 12 filas de basura. El juego elige entre los dos al azar (BDAD); aquí se ha forzado este para grabarlo.*

Esos guiones no son fijos: **cada partida que se juega los reescribe** (ver [Secretos](SECRETOS.html)).
