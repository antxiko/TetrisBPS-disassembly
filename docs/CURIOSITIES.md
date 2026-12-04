# Curiosities

## A game written in C

The program (ROM 0x0100-0x5FFF, in RAM 0x8000-0xDEFF) has a **C compiler library** underneath (DCAC-DE88): `strlen`, `strcat`, `strcpy`, signed and unsigned comparisons, multiply, divide, 32-bit integers, `rand` and a `switch` with its table stuck after the `call` (DE69). Functions keep their arguments and local variables at fixed places in RAM, next to their code, and are called with the arguments in HL, DE, BC and the stack. The machine part (VDP, keyboard, slots, music) is in assembly, at 0x8000-0x9400.

It shows in details like these:

- **It multiplies constants at run time**: `ld de,2 / ld hl,8 / call c_mul32` to work out 16 (for instance at 942C). The compiler did not fold them.
- **Empty functions and jumps nobody runs**: several functions are a bare `ret` (8F27, 9337...) and there are `jp`s after another `jp` (B344, B367).
- **Code nobody calls**: setting SCREEN 8 (8304), variants of VDP commands (LMMM, 85B4-85CC), the remains of a disk protection (8B07, below).

## The factory high scores

| rank | name | round | stage | score |
|---|---|---|---|---|
| 1 | HASEGAWA | 1 | 9 | 100,000 |
| 2 | RICHARD | 1 | 8 | 90,000 |
| 3 | EVGENI | 1 | 7 | 80,000 |
| 4 | TATYANA | 1 | 6 | 70,000 |
| 5 | BORIS | 1 | 5 | 60,000 |
| 6 | GREGOR | 1 | 4 | 50,000 |
| 7 | VLADIMIR | 1 | 3 | 40,000 |
| 8 | SVETLANA | 1 | 2 | 30,000 |
| 9 | STEPAN | 1 | 1 | 20,000 |
| 10 | MIKHAIL | 1 | 0 | 10,000 |

**HASEGAWA** heads the table with 100,000 points: Tomokazu Hasegawa is one of the two programmers in the credits. The others, except RICHARD, are Russian names, like the game.

## A sleeping bug in the music engine

The score's command table (17A5) has 16 entries, 0xF0 to 0xFF, and the one for 0xFF points to **18D8, in the middle of an instruction** (`ld (ix+6),a` starts at 18D6). If a score used it, the Z80 would run `ld b,0xDD / ld a,(hl) / dec b...`. **None of the 7 songs uses it** (`tools/canciones.py` walks every track: no 0xFF), so it never happens.

## HIGH SCORE runs faster on FM

The HIGH SCORE song sets tempo 0xCD in one track of its FM arrangement; the PSG one sets none and keeps the starting 0xCC. The FM version loops in 1,918 frames and the PSG one in 1,928.

## "demo .str"

After the two demo scripts sits the text "demo .str" (BD32), which nobody reads: the name of the file the scripts would have come from on the computer where the game was made.

## A disk protection nobody calls

At 8B07-8BAE there is an original-disk check. It reads sector 41 through the BDOS (function 0x2F) and meanwhile swaps the disk error hook (DISKVE, F323) for a routine of its own. That routine only accepts a data error (4) or a sector-not-found error (8). Then it looks in what was read for a 512-byte stretch whose sum is 0xE9 and checks for "HPR-0006" 0xF0 bytes further on. If it does not find it, the program hangs (8B43: `jp 8B43`).

In the cartridge nobody calls it: in the whole ROM, the only references to the routine (8B07, 8B14) and to its flag (8DB7, 8DB8) are inside it.

**It is the protection of the Konami Game Collection disks**, instruction for instruction: the same order, the same DISKVE swap, the same errors 4 and 8, the same search for 0xE5 between 0xD000 and 0xFFFF, the same 512-byte sum and the same "HPR-0006" signature at 0xF0. Only the constants change:

| | Tetris (8B07) | Konami Game Collection 1 (CD97) |
|---|---|---|
| Sector it reads | 41 | 14 |
| Sum of the good stretch | 0xE9 | 0x0A |
| Where it reads it | 8BB7 | 8000 |
| The flag, at the start | 0 | 0xC3 (the low byte of its error routine) |

The last row is the only difference in logic. In the collection, a sector that reads without error leaves the flag non-zero and passes. Here it starts at zero, so **only a disk whose sector 41 gives an error when read and carries the signature passes**. One with a sound sector 41 would be taken for a copy.

On the disk the routine is used, twice, with the flag starting as in the collection: see [Cartridge and disk](CARTRIDGE-AND-DISK.html), which also shows what that sector 41 looks like.
