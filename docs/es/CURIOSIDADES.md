# Curiosidades

## Un juego escrito en C

El programa (ROM 0x0100-0x5FFF, en la RAM 0x8000-0xDEFF) tiene debajo una **biblioteca de compilador de C** (DCAC-DE88): `strlen`, `strcat`, `strcpy`, comparar con y sin signo, multiplicar, dividir, enteros de 32 bits, `rand` y un `switch` con la tabla pegada detrás del `call` (DE69). Las funciones guardan sus argumentos y variables locales en sitios fijos de la RAM, junto a su código, y se llaman con los argumentos en HL, DE, BC y la pila. La parte de la máquina (VDP, teclado, ranuras, música) está en ensamblador, en 0x8000-0x9400.

Se nota en detalles como estos:

- **Multiplica constantes al ejecutarse**: `ld de,2 / ld hl,8 / call c_mul32` para calcular 16 (por ejemplo en 942C). El compilador no las resolvía al compilar.
- **Funciones vacías y saltos que nadie ejecuta**: varias funciones son un `ret` solo (8F27, 9337...) y hay `jp` detrás de otro `jp` (B344, B367).
- **Código que nadie llama**: poner SCREEN 8 (8304), variantes de órdenes del VDP (LMMM, 85B4-85CC), restos de una protección de disquete (8B07, abajo).

## Los records de fábrica

| puesto | nombre | ronda | fase | puntos |
|---|---|---|---|---|
| 1 | HASEGAWA | 1 | 9 | 100.000 |
| 2 | RICHARD | 1 | 8 | 90.000 |
| 3 | EVGENI | 1 | 7 | 80.000 |
| 4 | TATYANA | 1 | 6 | 70.000 |
| 5 | BORIS | 1 | 5 | 60.000 |
| 6 | GREGOR | 1 | 4 | 50.000 |
| 7 | VLADIMIR | 1 | 3 | 40.000 |
| 8 | SVETLANA | 1 | 2 | 30.000 |
| 9 | STEPAN | 1 | 1 | 20.000 |
| 10 | MIKHAIL | 1 | 0 | 10.000 |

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
