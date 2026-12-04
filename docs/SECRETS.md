# Secrets

## The sound test

**Hold space (or any game key) down while switching on, until the cartridge starts.** Start-up reads the keyboard (`tecla_alguna` at 801D) and notes it in D3FA; if it finds a key, the title screen first opens a window with the **7 songs**: TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B and HIGH SCORE (`prueba_sonido`, AAE2). Up and down change song and space leaves.

Checked in our emulator and in openMSX (`tools/contraste.py sonido`, `tools/lanza_contraste.ps1 -modo sonido`): with space held, the program goes through AAE2; without it, it does not. In openMSX it has to be held **while the MSX2 boots**, not just a few seconds: the program reads it once it has started.

## The demo is your last game

The two demo scripts (B94A for round 0, BB3E for the others) are not read-only: at the start of each stage, `guion_empieza` (CB2E) **rewrites** the one for the round being played with the round, the stage and the garbage rows, and `guion_anade` (CC1C) appends every move to it: each piece's digit and its turn, L and R when moving, T when rotating, D when dropping, + for every row it falls on its own, S when it lands and X at the end. The next demo plays what was recorded.

Checked in both emulators, playing by hitting space until losing:

- our emulator: the round 0 script goes from 471 characters ("00N50LLD41TTT...") to "00N20D12D02D23D11D30D31D11D10D43X", and the next demo reads it whole;
- openMSX: "game over; round 0 script: 00N61D60D33D51D42D53D42D21D13D30D42X" and the next demo starts with that same string.

Each script has 500 bytes; whatever does not fit is no longer recorded. Since it is RAM, switching off brings back the ROM's.

## The keys

- **The numeric keypad** plays like the cursors: 4 and 6 move, 5 rotates, 8 shows the next piece.
- **In the menus** (the selection and the high score name, `direccion_pulsada_b` 8ADF) keypad **2** works as **up** (8A9D), not 8.
- **ESC** pauses.
