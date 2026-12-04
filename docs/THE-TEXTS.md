# The texts

Every text in the cartridge is in English and ASCII, in the program that is copied to RAM.

## The copyright (D929, the first time it is switched on)

    OÙsÙÙÙ®ÙÍÙÎÙèÙ	Ú+Ú,ÚIÚfÚÚ¨ÚÎÚîÚ
Û  TM AND (C)1987 ACADEMYSOFT-ELORG.
      TM AND (C)1987 ACADEMYSOFT-ELORG.
             ALL RIGHTS RESERVED.
    
             TETRIS LICENSED TO
           ANDROMEDA SOFTWARE LTD.
    
               SUBLICENSED TO
        MIRRORSOFT LTD., SPHERE INC.
       AND BULLET-PROOF SOFTWARE INC.
    
            (C)1988, SPHERE INC.
            ALL RIGHTS RESERVED.
     (C)1988, BULLET-PROOF SOFTWARE INC.
            ALL RIGHTS RESERVED.
    ORIGINAL CONCEPT BY ALEXEY PAZHITNOV.
        ORIGINAL DESIGN AND PROGRAM
            BY VADIM GERASIMOV.
    

## The credits (DB11, scrolling in the title screen's window)

       PRODUCER....YASUAKI.NAGOSHI
     SCENARIO UPDATE...YASUAKI.NAGOSHI
      PROGRAMMER....BOB.RUTHERFORD
                    TOMOKAZU.HASEGAWA
           MUSIC....GOBLIN SOUND
         GRAPHICS....HANS.JANSSEN
    QUALITY ASSURANCE..TAKAHIRO KOSEKI
                       SHINICHI KITAMI
            SPECIAL THANKS TO
           THE STAFF AT B.P.S.
         AND THE B.P.S. USER GROUP

## The stage summary (A63D)

         STAGE SCORE
    SINGLE    40 *    =
    DOUBLE   100 *    =
    TRIPLE   300 *    =
    TETRIS  1200 *    =
    DROPS             =
             TOTAL    =
             SCORE    =

## The rest

| text | where |
|---|---|
| GAME  OVER | 9FCB: the letters come out one by one (`game_over`, 942C) |
| PAUSE | 9FE2: the pause window |
| HIGH SCORE / RANK NAME R S SCORE / GAME OVER | B720: the high score table |
| ABCDEFGHIJKLMNOPQRSTUVWXYZ.!#$ | B759: the letters to write your name (9 at most) |
| SILENCE, TECHNOTRIS, KARINKA, TROIKA | AC9B: the music for the game |
| TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B, HIGH SCORE | ACF9: the sound test |
| HASEGAWA, RICHARD, EVGENI, TATYANA, BORIS, GREGOR, VLADIMIR, SVETLANA, STEPAN, MIKHAIL | B592: the factory high scores |
| demo .str | BD32: a file name nobody reads (see [Curiosities](CURIOSITIES.html)) |
| HPR-0006 | 8BAF: the signature of a disk protection nobody calls |
| ODA-Q (C) Copyright 1988  Goblin Sound  All Rights Reserved. | p03:1006: the music engine's signature |
| APRLOPLL, PAC2OPLL | p03:10DE: what the engine looks for to find the MSX-MUSIC |
