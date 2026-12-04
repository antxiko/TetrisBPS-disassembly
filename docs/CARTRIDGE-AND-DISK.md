# Cartridge and disk

BPS's *Tetris* also came out on disk for the MSX2. The **v2** disk (the dump *Tetris v2 (1988)(BPS)(JP).dsk*, sha256 `c270bb00...`) is taken apart here, rebuilt byte by byte like the ROM, and compared with the cartridge. The other two dumps are described by how they differ (below).

It is the same program in C. Of the cartridge's 283 named routines, 227 are on the disk with the same instructions (39 identical and 188 at other addresses), 4 turn up in more than one place and 52 change: the ones that read the pictures and the music, the title, the selection, the end of a round and the start-up.

## The six end-of-round photos

The cartridge has **one** picture for the end of every round. The function that shows it (prog:9689) passes the drawing routine a number, `0x50 + round * 14`, which the cartridge ignores (prog:9170 always reads the same picture). On the disk that number is a **block**: each round has its own photo, 14 blocks of 4 KB from block `0x50 + round * 14`, in **SCREEN 8** (256 colours, one byte per dot).

| Round | The photo | On the disk |
|---|---|---|
| 0 | [![Round 0](imagenes/ronda_0_tele.png)](imagenes/ronda_0.png) | blocks 80-93 |
| 1 | [![Round 1](imagenes/ronda_1_tele.png)](imagenes/ronda_1.png) | blocks 94-107 |
| 2 | [![Round 2](imagenes/ronda_2_tele.png)](imagenes/ronda_2.png) | blocks 108-121 |
| 3 | [![Round 3](imagenes/ronda_3_tele.png)](imagenes/ronda_3.png) | blocks 122-135 |
| 4 | [![Round 4](imagenes/ronda_4_tele.png)](imagenes/ronda_4.png) | blocks 136-149 |
| 5 | [![Round 5](imagenes/ronda_5_tele.png)](imagenes/ronda_5.png) | blocks 150-163 |

*Drawn from the disk bytes; click for the real size (256 &times; 212). In openMSX, with the disk booted, the VRAM after loading each one equals those 54,272 bytes: 0 bytes different in all six (`tools/omsx_rondas.tcl`).*

The screen is switched off while reading and comes back with the whole photo; RE.B plays (RE.A after the last round), and the game moves on when the music reaches a point or a key is pressed (after the last round, only with a key).

## Other screens

The **game screen** is the same: the 54,272 bytes the disk leaves in VRAM are the cartridge's. The **title** and the **selection** are different drawings: on the cartridge they are at half resolution (each ROM byte gives two equal dots) and on the disk 512 dots wide, with other lettering ("BPS Presents" in script and "TM"; the map with MOSCOW and more towns).

[![The disk title](imagenes/disco_presentacion_tele.png)](imagenes/disco_presentacion.png)

*The disk title (blocks 22-27, in pairs count / byte).*

[![The disk selection](imagenes/disco_eleccion_tele.png)](imagenes/disco_eleccion.png)

*The disk selection (blocks 8-21, uncompressed). The cartridge's is in [The graphics](THE-GRAPHICS.html).*

At start-up the disk shows this BPS screen (block 50) and paints "TM" over it with two letters (cargador:0171); the cartridge paints the BPS logo from a 1-bit drawing.

[![The disk BPS screen](imagenes/disco_bps_tele.png)](imagenes/disco_bps.png)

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
| arranque (sector 0) | 32 | 65.6 % |
| cargador (block 1) | 1404 | 42.4 % |
| prog (blocks 55-60) | 8601 | 41.3 % |
| music (blocks 164-165) | 2108 | 41.0 % |

`make disco-verify` rebuilds the whole disk byte by byte; `make disco-sanity` checks that the 1440 sectors are explained. The cartridge notes pass by themselves to the identical routines (`tools/disco_rom.py`, `tools/notas_disco.py`).
