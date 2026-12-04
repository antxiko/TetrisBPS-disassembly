# Por dentro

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
| la música | `tools/musica.py` y `tools/lanza_musicas.ps1`: estado de los registros del PSG y del OPLL en cada cuadro, nuestro emulador contra openMSX | 16 grabaciones, 0 cuadros distintos |
| las pantallas | `tools/imagenes.py coteja`: la imagen decodificada contra la VRAM que deja su rutina | 0 bytes distintos en las cuatro |
| el ritmo de los GIF | `tools/lanza_ritmo.ps1`: la VRAM 600 cuadros después de empezar la demostración, contra openMSX | 0 bytes distintos |
| la prueba de sonido y la demostración | `tools/contraste.py`, `tools/lanza_contraste.ps1` | ver [Secretos](SECRETOS.html) |

## Las herramientas

- `tools/trazar.py` y `tools/cartucho.py`: el trazado de los módulos con código.
- `tools/tetris_run.py`: el cartucho ejecutado (Z80, mapper ASCII8, el puerto 0xA8 y la RAM de la página 0, SCREEN 7).
- `tools/anota.py`: los comentarios automáticos (rutinas, variables, modismos del compilador, ficha de los canales del motor).
- `tools/canciones.py`, `tools/musica.py`: las canciones leídas como el motor, tocadas y cotejadas.
- `tools/imagenes.py`, `tools/gif_juego.py`: los dibujos y los GIF.
