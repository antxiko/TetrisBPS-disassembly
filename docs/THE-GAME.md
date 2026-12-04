# The game

*Tetris* by **Bullet-Proof Software** (BPS) for the MSX2, from 1988, on a 128 KB cartridge. The usual game: four-square pieces fall into a well 10 squares wide; full rows disappear. This version arranges it into **six rounds of ten stages**, each stage asks for **25 lines** and you play with **3 lives**.

[![The title screen](imagenes/pantalla_presentacion_tele.png)](imagenes/pantalla_presentacion.png)

*The title screen, drawn from the ROM (pages 7 and 8) with the program's own steps. Click for the real size (512 x 212, the dots of SCREEN 7).*

![The title screen with the credits scrolling](imagenes/presentacion.gif)

*The title screen running in our emulator, at the MSX's pace: the TITLE song and the credits scrolling in the window.*

## How it is played

The keys are read by `direccion_pulsada` (89BA) and `direccion_nueva` (898D). Every move needs **releasing and pressing again**: `direccion_nueva` gives 0 if the key is the same as in the previous frame, so holding it does not repeat.

| key | joystick | does |
|---|---|---|
| cursor up or keypad 5 | stick down | rotate (always the same way) |
| cursor left or keypad 4 | stick left | move left |
| cursor right or keypad 6 | stick right | move right |
| space | button | drop all the way down |
| cursor down or keypad 8 | stick up | show or hide the next piece |
| ESC | | pause (PAUSE) until something is pressed |

On the joystick, up and down are the other way round from the keyboard: the `mando_a_tecla` table (8A7C) gives 5 to the stick pushed up and 4 to the stick pushed down, and `direccion_nueva` then turns 4 into 1 (rotate).

## The selection screen

[![The selection screen](imagenes/pantalla_eleccion_tele.png)](imagenes/pantalla_eleccion.png)

Before playing you choose the **round** (0-5) and the **stage** (0-9) with two moving boxes, and then the music for the game: SILENCE, TECHNOTRIS, KARINKA or TROIKA, which plays as you choose it (`eleccion`, A700). The function returns round × 10 + stage.

## Rounds and stages

- **The round** sets the **garbage rows** each stage starts with (table B7A6): 0, 3, 6, 8, 10, 12 rows for rounds 0 to 5. Each row has 3 to 7 random squares, in random colours (`pozo_nuevo`, CC9F).
- **The stage** sets **the speed** (table B7BA): the piece drops one row when the game clock (9333, which the interrupt raises by 9 every frame) reaches the stage's wait.

| stage | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|---|
| wait (B7BA) | 1000 | 900 | 800 | 700 | 600 | 500 | 400 | 300 | 200 | 150 |
| frames per row (wait / 9, rounded up) | 112 | 100 | 89 | 78 | 67 | 56 | 45 | 34 | 23 | 17 |

- **Every stage** asks for **25 lines** (table B7CE, 25 in all ten). Then come the summary and the next stage; after stage 9, the end of the round and the next round, up to 5, which repeats.
- **A life is lost** when a piece lands without fitting wholly in the well (the entry row, Y < 4: C257). The well fills with colour and empties (`llena_pozo`, CA74), the lives blink and the stage starts again with new garbage. With no lives left, **GAME OVER** and the high score table.

[![The game screen](imagenes/pantalla_partida_tele.png)](imagenes/pantalla_partida.png)

*The game screen (pages 0x0C to 0x0E). The counters, the well and the pieces are drawn on top by the program.*

## Scoring

Points are given **at the end of each stage**, in the STAGE SCORE summary (`resumen_ronda`, A0BB), and they are added even if the stage is lost:

| move | points |
|---|---|
| SINGLE (1 line) | 40 |
| DOUBLE (2) | 100 |
| TRIPLE (3) | 300 |
| TETRIS (4) | 1,200 |
| DROPS | 1 for every row a piece falls when dropped with space |

The score is kept as **10 decimal digits**, one per word (940A), and added digit by digit with its carry (`puntos_suma`, A4DA).

## The end of each round

[![The end of a round: Saint Basil's Cathedral](imagenes/pantalla_final_ronda_tele.png)](imagenes/pantalla_final_ronda.png)

After stage 9 comes **Saint Basil's Cathedral** in Moscow (pages 0x0E and 0x0F, `final_ronda`, 9689) with the RE.B song; after the last round, with RE.A, and it waits for the song to end or for a key.

## The demo

Left alone, after the title screen and the credits the game plays itself:

![The first demo: the round 0 script](imagenes/demostracion.gif)

*The first demo after power-on: the round 0 script the ROM brings (B94A), played by the game itself in our emulator.*

![The round 5 demo, with 12 garbage rows](imagenes/demostracion_nivel5.gif)

*The ROM's other script (BB3E): round 5, with its 12 garbage rows. The game picks one of the two at random (BDAD); here this one was forced to record it.*

Those scripts are not fixed: **every game you play rewrites them** (see [Secrets](SECRETS.html)).
