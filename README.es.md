# Tetris (BPS, MSX2) - desensamblado comentado del cartucho

*(Also [in English](README.md).)*

El desensamblado comentado del **Tetris** de Bullet-Proof Software (BPS, 1988) para MSX2: un cartucho de 128 KB
(MegaROM ASCII de 8 KB).

- `src/tetris_*.asm`: los 15 modulos de la ROM (el arranque, el programa que se copia a la RAM, el motor de musica y
  las paginas de datos), comentados, que reensamblan a sus bytes y rehacen la ROM entera byte a byte (`make verify`).
  22.816 bytes de codigo y 108.256 de datos, ninguno sin identificar; el 40,4 % de las instrucciones comentadas,
  ninguna rutina por debajo del 10 %.
- Las 7 canciones en sus dos arreglos (MSX-MUSIC y PSG) identicas a openMSX, partidas en GIF, todos los dibujos de la
  ROM con quien los usa, la prueba de sonido escondida y la demostracion que se graba con la ultima partida.

- El disquete v2, desmontado y rehecho byte a byte (`src/disco/`): seis fotos de SCREEN 8 para los finales de
  ronda, otro titulo y otro mapa, la proteccion del sector 41 en marcha, y lo que cambian los otros dos disquetes.

La web: **https://antxiko.github.io/TetrisBPS-disassembly/es/**

## Volver a montarlo

La ROM no se distribuye. Ponla en `tetris.rom` (sha256 `9b450715...`) y ejecuta `make`. El disquete (no se distribuye
tampoco): `tetris_v2.dsk` (sha256 `c270bb00...`) y `make disco-listado disco-verify`. El detalle, en
[POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de Bullet-Proof Software y de los titulares de Tetris. La licencia de `LICENSE` cubre solo las
herramientas, los comentarios, el analisis y la documentacion de este repositorio. Ver [AVISO-LEGAL](AVISO-LEGAL.md).
