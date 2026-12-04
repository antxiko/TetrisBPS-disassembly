# The pieces

[![The seven pieces with their four turns](imagenes/piezas_tele.png)](imagenes/piezas.png)

*The seven pieces with their turns, from table B912 (28 pointers: piece × 4 + turn) to the 4 × 4 drawings at B7E2, each square with the block of its colour (page 6). In this order: O, I, S, Z, L, J, T.*

## The turns

Each piece has **four entries** in the table, but not four drawings: the O repeats the same one four times, the I, S and Z alternate two, and the L, J and T have four. **19 drawings** in all. Rotating means moving to the next entry (`girar`, C65E: turn + 1, and from 3 to 0), so **you can only rotate one way**. If the rotated piece does not fit (`cabe`, C70E), it does not rotate: there are no wall kicks.

## The next piece

When a piece comes out, the next one is chosen with **`rand(7)`** and its turn with **`rand(4)`** (BF1E): pieces appear already rotated at random. `rand` (DDE1) is the C compiler library's, with a twist: it mixes the Z80's **R register** into the seed, which changes with every instruction executed, so the sequence depends on how long everything before took.

Pieces come out at column 3, row 4 of the well (BF12).

## The well

The well is **24 rows of 10 squares** (D098). Play goes from row 4 to row 0x17 (20 rows): the top four are the entry. Each square holds 0 (empty) or the colour, 1-7: the piece's number + 1 when it is fixed (`fija`, C7CB).

`lineas` (C8AC) looks for full rows, makes them **blink** (colours 7 and 1, twice, with sound effect 4), drops what is above and returns how many there were: 1, 2, 3 or 4.

## The garbage

At the start of a stage, `pozo_nuevo` (CC9F) puts the round's garbage rows at the bottom: in each, from right to left, **rand(5) + 3** full squares spread on a coin toss, each in one of **rand(7) + 1** colours. After a stage is cleared, instead of new garbage it puts back what was left in the well at the end of the previous one (`pozo_guarda`, CE0C, copies it to D188).

## Falling

- Every row a piece falls on its own (C1FC: `bajar`) adds one to the demo script (`+`).
- Space **drops** the piece all the way down (`dejar_caer`, C4EB): the rows dropped are added to Y and to the summary's **DROPS**.
