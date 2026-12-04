# Tetris (BPS, MSX2) - commented disassembly of the cartridge

*(Tambien [en castellano](README.es.md).)*

The commented disassembly of Bullet-Proof Software's **Tetris** (BPS, 1988) for the MSX2: a 128 KB cartridge (ASCII
8 KB MegaROM).

- `src/tetris_*.asm`: the ROM's 15 modules (start-up, the program copied to RAM, the music engine and the data
  pages), commented, which reassemble to their bytes and rebuild the whole ROM byte by byte (`make verify`). 22,816
  bytes of code and 108,256 of data, none unidentified; 40.4% of the instructions commented, no routine below 10%.
- The 7 songs in both arrangements (MSX-MUSIC and PSG) identical to openMSX, games in GIF, every picture in the ROM
  with who uses it, the hidden sound test and the demo that records your last game.

- The v2 disk, taken apart and rebuilt byte by byte (`src/disco/`): six SCREEN 8 photos for the ends of the rounds,
  another title and another map, the sector 41 protection at work, and what the other two disks change.

The website: **https://antxiko.github.io/TetrisBPS-disassembly/**

## Rebuilding it

The ROM is not distributed. Put it at `tetris.rom` (sha256 `9b450715...`) and run `make`. The disk (not distributed
either): `tetris_v2.dsk` (sha256 `c270bb00...`) and `make disco-listado disco-verify`. The details, in
[UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to Bullet-Proof Software and the holders of Tetris. The licence in `LICENSE` covers only the tools,
comments, analysis and documentation in this repository. See [LEGAL-NOTICE](LEGAL-NOTICE.md).
