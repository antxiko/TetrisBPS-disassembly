# Under the hood

## The ROM

**128 KB** MegaROM with an **ASCII 8 KB** mapper: 16 pages; the one seen at 0x4000 is chosen by a write to 0x6000 and the one at 0x6000 by a write to 0x6800.

| ROM | page | what | listing |
|---|---|---|---|
| 0x00000-0x000FF | 0 | header and start-up | `src/tetris_arranque.asm` (at 0x4000) |
| 0x00100-0x05FFF | 0-2 | the program, copied to RAM | `src/tetris_prog.asm` (at 0x8000) |
| 0x06000-0x07FFF | 3 | the music engine, copied to page 0 RAM | `src/tetris_p03.asm` (at 0x1000) |
| 0x08000-0x0BFFF | 4-5 | the songs (4 KB blocks) | `src/tetris_p04.asm`, `p05` |
| 0x0C000-0x0DFFF | 6 | the sign, the blocks and the letters | `src/tetris_p06.asm` |
| 0x0E000-0x1FFFF | 7-15 | the four screens | `src/tetris_p07.asm` ... `p15` |

## The disk

The v2 disk (`tetris_v2.dsk`, which is not distributed either) has its own listings in `src/disco/`: the boot sector (`tetris_arranque.asm`, at 0xC000), the loader (`tetris_cargador.asm`, block 1 at 0x0100), the program (`tetris_prog.asm`, blocks 55-60 at 0x6000) and the music engine (`tetris_musica.asm`, blocks 164-165 at 0x4000). `make disco-listado` rebuilds them, `make disco-verify` rebuilds the whole disk byte by byte and `make disco-sanity` checks that its 1440 sectors are explained (`tools/disco_mapa.py`). What changes from the cartridge is in [Cartridge and disk](CARTRIDGE-AND-DISK.html).

## Start-up

The cartridge INIT (4010) finds the RAM slot (page 3's), puts it in page 2 with ENASLT and copies ROM 0x0100-0x5FFF to 0x8000-0xDEFF in three goes, seeing pages 0, 1 and 2 at 0x6000. Then it jumps to 0x8000: **the whole program runs in RAM** and the cartridge is only used to read data.

## The engine in page 0

Start-up copies page 3 (the music engine) to **0x1000 in page 0 RAM**, where the BIOS normally is. To make that work:

- `pagina0_ram` (88EB) and `pagina0_bios` (88F6) switch page 0's slot by writing straight to port 0xA8;
- with RAM there, the Z80 jumps to RAM 0x0038 on every interrupt: the program puts `jp 8324` there, its own interrupt;
- since the engine calls the BIOS (WRTPSG, RDPSG, GICINI, RDSLT, WRSLT), `musica_inicia` (8DC0) writes `jp`s to its own versions (8E47-8E77) at those RAM addresses.

The interrupt (8324) runs a **chain of up to four routines** (8951): number 0 is the engine (0x1003), number 2 the game clock (931C).

## Rebuilding the ROM

    make            # each module's listing, reassembling it and checking the whole ROM
    make test

Each of the 15 modules reassembles to its bytes and together they give the ROM: sha256 `9b450715a901ffb1e4d50087e08bc0b824a4a34621285188fdd03c32f573eced`. **Not one byte unexplained** (`tools/presupuesto.py`): code, from the trace; every data byte, in a range with a name and a description.

## The checks

| what | how | result |
|---|---|---|
| the ROM | `make verify` | identical byte by byte |
| the music | `tools/musica.py` and `tools/lanza_musicas.ps1`: state of the PSG and OPLL registers every frame, our emulator against openMSX | 16 recordings, 0 different frames |
| the screens | `tools/imagenes.py coteja`: the decoded picture against the VRAM left by its routine | 0 different bytes in all four |
| the GIFs' pace | `tools/lanza_ritmo.ps1`: VRAM 600 frames into the demo, against openMSX | 0 different bytes |
| the sound test and the demo | `tools/contraste.py`, `tools/lanza_contraste.ps1` | see [Secrets](SECRETS.html) |

## The tools

- `tools/trazar.py` and `tools/cartucho.py`: tracing the modules with code.
- `tools/tetris_run.py`: the cartridge run (Z80, ASCII8 mapper, port 0xA8 and page 0 RAM, SCREEN 7).
- `tools/anota.py`: the automatic comments (routines, variables, compiler idioms, the engine's channel record).
- `tools/canciones.py`, `tools/musica.py`: the songs read as the engine reads them, played and checked.
- `tools/imagenes.py`, `tools/gif_juego.py`: the pictures and the GIFs.
