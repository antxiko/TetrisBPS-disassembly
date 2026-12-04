# The music

The music is by **Goblin Sound** and the engine carries its signature: "ODA-Q (C) Copyright 1988 Goblin Sound All Rights Reserved." (p03:1006). The program copies page 3 of the ROM to the page 0 RAM (0x1000) and calls it every frame from the interrupt.

## Two arrangements of every song

At start-up the engine looks for an **MSX-MUSIC** in the slots: "APRLOPLL" (the one built into the computer) or "PAC2OPLL" (the FM-PAC, which it switches on by writing to its 0x7FF6). **Every song comes with two arrangements**: one of 8 to 10 tracks for the FM (the OPLL's 9 channels, through ports 0x7C/0x7D) and one of 3 tracks for the PSG; the engine plays the right one (`cancion`, 1479).

## The songs

| no. | name | plays in | loop | listen |
|---|---|---|---|---|
| 1 | TITLE | the title screen (D4B1) | 67.2 s | [FM](musica/fm_1.mp3) - [PSG](musica/psg_1.mp3) |
| 2 | TECHNOTRIS | the game, if chosen (and the selection screen, A9B9) | 55.0 s | [FM](musica/fm_2.mp3) - [PSG](musica/psg_2.mp3) |
| 3 | KARINKA | the game, if chosen | 48.0 s | [FM](musica/fm_3.mp3) - [PSG](musica/psg_3.mp3) |
| 4 | TROIKA | the game, if chosen | 54.6 s | [FM](musica/fm_4.mp3) - [PSG](musica/psg_4.mp3) |
| 5 | RE.A | the end of the last round (96D0) | 31.4 s | [FM](musica/fm_5.mp3) - [PSG](musica/psg_5.mp3) |
| 6 | RE.B | the end of the other rounds (96D9) | 32.0 s | [FM](musica/fm_6.mp3) - [PSG](musica/psg_6.mp3) |
| 7 | HIGH SCORE | the sound test (the default case of 8E89) | 32.1 s | [FM](musica/fm_7.mp3) - [PSG](musica/psg_7.mp3) |

The names are those of the hidden sound test (see [Secrets](SECRETS.html)). The loop comes from the score (units × 256 / tempo, at 60 frames a second). The MP3s are one whole pass, recorded in openMSX: the FM on a Panasonic FS-A1GT (with MSX-MUSIC) and the PSG on a Sony HB-F900 (without it).

## Checked against openMSX

Every song, in both versions, is played by the cartridge's engine in our emulator and in openMSX, and **the state of every PSG and OPLL register in every frame** is compared: 16 recordings, **0 different frames** (`tools/musica.py`, from 3,698 to 4,299 frames each, always more than one loop).

## The engine

- **12 channels**: 9 FM and 3 PSG (the records at 166A). With FM, channels 6 to 8 can be the OPLL's drums (rhythm mode).
- **The score** (`partitura`, 16B7): bytes below 0xC0 are notes (with their length in the high bits), 0xC0-0xD7 rests, 0xD8-0xEF long notes and 0xF0-0xFE commands: call, jump, return, conditions (one with the R register: random), tempo, volume, instrument, transpose, envelopes, noise.
- **The tempo** adds a fraction every frame (143F, 1441), so a loop does not last a whole number of frames.
- **Orders to the engine** (`entrada_orden`, 0x1000): 0-15 through the table at 1264 (start, stop, fades, the song table, the state); 0x10 onwards, a song; 0x80 onwards, an effect. The game uses six effects: rotate, move, drop, line... (`sonido`, 958E).
