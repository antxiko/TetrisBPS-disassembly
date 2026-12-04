; ==========================================================================
; TETRIS - BPS (1988) - MSX2 - MegaROM de 128 KB (ASCII 8 KB) - p05
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cancion5_fin: El resto de la cancion 5 (RE.A)
;   0x4000..0x4222  (546 bytes)
DATA_cancion5_fin:
	defb 051h,02fh,053h,05fh,095h,05fh,095h,02fh,055h,02bh,053h,032h,051h,02fh,050h,0efh	; 4000  Q/S_._./U+S2Q/P.
	defb 067h,02fh,0cch,02fh,051h,02fh,053h,02fh,055h,05fh,097h,05fh,0b7h,02fh,077h,02eh	; 4010  g/./Q/S/U_._./w.
	defb 078h,02fh,05ah,02fh,07ch,0efh,0c7h,02fh,0d8h,02fh,078h,02eh,07ah,02fh,05ch,05fh	; 4020  x/Z/|.././x.z/\_
	defb 0bdh,05fh,09dh,02fh,07dh,0f9h,03ch,02fh,055h,02fh,073h,02fh,071h,0bfh,0d3h,05fh	; 4030  ._./}.</U/s/q.._
	defb 077h,05fh,07ah,05fh,0e7h,05fh,0ach,05fh,0cbh,02fh,08ch,02fh,04bh,05fh,0c9h,02fh	; 4040  w_z_._._././K_./
	defb 067h,02fh,045h,05fh,0e7h,0e3h,005h,02eh,040h,05fh,0c9h,02eh,065h,08fh,0c7h,02eh	; 4050  g/E_....@_..e...
	defb 044h,02fh,062h,0f9h,024h,02eh,093h,02fh,07ch,02fh,07ah,0bfh,038h,0f2h,0f9h,030h	; 4060  D/b.$../|/z.8..0
	defb 08fh,0d0h,02fh,051h,08fh,0d3h,02fh,030h,05fh,0f3h,02fh,031h,02bh,050h,063h,0d1h	; 4070  ../Q../0_./1+Pc.
	defb 05fh,0cbh,08fh,0d1h,02fh,053h,0e9h,0afh,02fh,031h,05fh,095h,02fh,053h,02fh,051h	; 4080  _.../S../1_./S/Q
	defb 0bfh,0b0h,05fh,0b8h,05fh,0bch,05fh,0bah,02fh,05ch,02fh,05ah,05fh,0f8h,02fh,05ch	; 4090  .._._._./\/Z_./\
	defb 02fh,05ah,05fh,0dch,0e3h,09fh,02fh,053h,05fh,0ddh,02fh,03ah,08fh,0dch,0f9h,048h	; 40a0  /Z_.../S_./:...H
	defb 02fh,02ch,02fh,065h,0f9h,030h,02fh,077h,02fh,07fh,02fh,05dh,0bfh,03ch,0f5h,0f5h	; 40b0  /,/e.0/w/./].<..
	defb 05fh,093h,05fh,093h,02fh,093h,02fh,051h,02fh,030h,02fh,04eh,0efh,087h,0bfh,0d0h	; 40c0  _._././Q/0/N....
	defb 05fh,08ch,05fh,08ch,02fh,06ch,02fh,04bh,02fh,049h,02fh,047h,0f9h,018h,05fh,097h	; 40d0  _._./l/K/I/G.._.
	defb 05fh,0b7h,02fh,077h,02eh,078h,02fh,05ah,02fh,07ch,0efh,0c7h,02fh,0d8h,02fh,078h	; 40e0  _./w.x/Z/|.././x
	defb 02eh,07ah,02fh,05ch,05fh,0bdh,05fh,09dh,02fh,07dh,0f9h,024h,02fh,055h,02fh,073h	; 40f0  .z/\_._./}.$/U/s
	defb 02fh,071h,0bbh,0d3h,063h,077h,05fh,07fh,0f9h,03ch,05fh,0ach,05fh,0b0h,05fh,0aeh	; 4100  /q..cw_..<_._._.
	defb 02fh,050h,02fh,04eh,05bh,0ech,033h,050h,02fh,04eh,05fh,0d0h,0e3h,03fh,02fh,047h	; 4110  /P/N[.3P/N_..?/G
	defb 05fh,0d1h,02fh,02eh,08fh,0d0h,02fh,038h,02fh,071h,02fh,06bh,02fh,073h,02fh,051h	; 4120  _./.../8/q/k/s/Q
	defb 0bfh,030h,0f2h,0f9h,030h,0a7h,0ach,02fh,04eh,08bh,0f0h,0dbh,064h,0c5h,05fh,0b0h	; 4130  .0..0../N...d._.
	defb 02fh,06eh,02ah,04ch,063h,0eeh,0e0h,03fh,017h,047h,08fh,0ceh,02fh,050h,08fh,0b1h	; 4140  /n*Lc..?.G../P..
	defb 017h,0ceh,0dah,077h,05fh,0b1h,02fh,070h,02fh,06eh,0a7h,0ech,0dah,067h,05fh,0f3h	; 4150  ...w_./p/n...g_.
	defb 05fh,0b8h,05fh,0d7h,02fh,098h,017h,0b7h,0dah,0bfh,05fh,0d5h,02fh,073h,02fh,051h	; 4160  _._./....._./s/Q
	defb 05fh,0f3h,0e0h,065h,0d9h,065h,036h,06ch,05fh,0d5h,02eh,071h,08fh,0d3h,016h,0d0h	; 4170  _..e.e6l_..q....
	defb 0dah,085h,02fh,06eh,02eh,087h,02fh,070h,02fh,06eh,0a7h,02ch,0dah,067h,05fh,097h	; 4180  ../n../p/n.,.g_.
	defb 05fh,097h,02fh,057h,02fh,058h,02fh,037h,017h,095h,0dah,0afh,0efh,09fh,0cbh,02fh	; 4190  _./W/X/7......./
	defb 050h,02fh,051h,017h,093h,0dah,09fh,05fh,095h,05fh,095h,02fh,055h,02bh,053h,032h	; 41a0  P/Q...._._./U+S2
	defb 051h,017h,090h,0dah,087h,0efh,067h,02fh,0cch,02fh,051h,02fh,053h,017h,0b5h,0dah	; 41b0  Q.....g/./Q/S...
	defb 0afh,05fh,097h,05fh,0b7h,02fh,077h,02eh,078h,02fh,05ah,017h,0dch,0dah,0e7h,0efh	; 41c0  ._._./w.x/Z.....
	defb 0c7h,02fh,0d8h,02fh,078h,02eh,07ah,017h,0bch,0dah,0e7h,05fh,0bdh,05fh,09dh,02fh	; 41d0  ././x.z...._._./
	defb 07dh,0f9h,03ch,02fh,055h,02fh,073h,017h,0d1h,0dah,08fh,0bfh,0d3h,05fh,077h,047h	; 41e0  }.</U/s......_wG
	defb 0bah,0dah,0d7h,05fh,0e7h,05fh,0ach,05fh,0cbh,02fh,08ch,017h,0abh,0dah,05fh,05fh	; 41f0  ..._._._./....__
	defb 0c9h,02fh,067h,02fh,045h,05fh,0e7h,0e0h,005h,046h,080h,05fh,0c9h,02eh,065h,08fh	; 4200  ./g/E_...F._..e.
	defb 0c7h,016h,0a4h,0dah,025h,02fh,062h,0f9h,024h,02eh,093h,02fh,07ch,02fh,07ah,0a7h	; 4210  ....%/b.$../|/z.
	defb 038h,0f2h	; 4220

; ----------------------------------------------------------------------
; DATOS hueco_c5_c6: Ceros entre canciones
;   0x4222..0x4230  (14 bytes)
DATA_hueco_c5_c6:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4222  ..............

; ----------------------------------------------------------------------
; DATOS cancion6: Cancion 6 (RE.B): prog:8F16. 9 pistas de FM y 3 de PSG
;   0x4230..0x49e6  (1974 bytes)
DATA_cancion6:
	defb 007h,030h,023h,030h,0f5h,0f5h,0f2h,000h,0a1h,030h,001h,0cch,030h,002h,0bah,030h	; 4230  .0#0.....0..0..0
	defb 003h,049h,030h,004h,096h,030h,005h,02dh,030h,006h,0c1h,030h,007h,05fh,030h,008h	; 4240  .I0..0.-0..0._0.
	defb 075h,030h,0ffh,009h,0ach,030h,00ah,054h,030h,00bh,080h,030h,0ffh,0f6h,000h,001h	; 4250  u0...0.T0..0....
	defb 0f8h,004h,0f7h,00fh,0f0h,0d7h,030h,0f1h,034h,030h,0f2h,0f6h,000h,001h,0f8h,022h	; 4260  ......0.40....."
	defb 0f7h,00fh,0f0h,0d7h,030h,0f1h,034h,030h,0f2h,0f8h,004h,0f7h,00ch,0f0h,095h,031h	; 4270  ....0.40.......1
	defb 0f1h,04dh,030h,0f2h,0f8h,022h,0f7h,00dh,0f0h,095h,031h,0f1h,058h,030h,0f2h,0f8h	; 4280  .M0.."....1.X0..
	defb 004h,0f7h,00fh,0f0h,04ch,032h,0f1h,063h,030h,0f2h,0f8h,022h,0f7h,00fh,0f0h,04ch	; 4290  ....L2.c0.."...L
	defb 032h,0f1h,063h,030h,0f2h,0f8h,004h,0f7h,00fh,0f0h,007h,033h,0f1h,079h,030h,0f2h	; 42a0  2.c0.......3.y0.
	defb 0f8h,022h,0f7h,00dh,0f0h,007h,033h,0f1h,084h,030h,0f2h,0f8h,022h,0f7h,00fh,0f0h	; 42b0  ."....3..0.."...
	defb 007h,033h,0f1h,079h,030h,0f2h,0f8h,001h,0f7h,00dh,0f0h,0dfh,033h,0f1h,09ah,030h	; 42c0  .3.y0.......3..0
	defb 0f2h,0f8h,022h,0f7h,00ch,0f0h,016h,035h,0f1h,0a5h,030h,0f2h,0f6h,000h,001h,0f8h	; 42d0  .."....5..0.....
	defb 022h,0f7h,00eh,0f0h,016h,035h,0f1h,0b3h,030h,0f2h,0f8h,022h,0f7h,00ah,0f1h,0c5h	; 42e0  "....5..0.."....
	defb 030h,0f8h,00ah,0f7h,00bh,0f0h,0e2h,035h,0f1h,0c5h,030h,0f2h,0f8h,022h,0f7h,00ah	; 42f0  0......5..0.."..
	defb 0f0h,0c9h,036h,0f1h,0d0h,030h,0f2h,0cbh,0f9h,030h,05fh,013h,05fh,033h,05fh,013h	; 4300  ..6..0...0_._3_.
	defb 02fh,053h,0ddh,09fh,05fh,033h,05fh,033h,05fh,017h,02fh,057h,0ddh,0bfh,05fh,037h	; 4310  /S.._3_3_./W.._7
	defb 05fh,037h,05fh,037h,02fh,057h,0ddh,0bfh,05fh,037h,05fh,017h,05fh,033h,02fh,053h	; 4320  _7_7/W.._7_._3/S
	defb 0ddh,09fh,05fh,013h,05fh,033h,05fh,033h,02fh,073h,0ddh,09fh,05fh,034h,05fh,034h	; 4330  .._._3_3/s.._4_4
	defb 05fh,033h,02fh,053h,0ddh,09fh,05fh,014h,05fh,034h,05fh,033h,02fh,053h,02fh,07dh	; 4340  _3/S.._._4_3/S/}
	defb 02fh,077h,02fh,07fh,02fh,05dh,0bfh,01bh,05fh,0aeh,05fh,08ch,0bfh,04eh,0e3h,077h	; 4350  /w/./].._._..N.w
	defb 0beh,093h,05fh,0b3h,05fh,091h,05fh,091h,0beh,051h,0e3h,08dh,0bfh,073h,05eh,0d3h	; 4360  .._._._..Q...s^.
	defb 0ddh,09dh,05eh,033h,05eh,033h,05eh,033h,02eh,073h,0ddh,09dh,05ah,033h,062h,033h	; 4370  ..^3^3^3.s..Z3b3
	defb 05eh,033h,02eh,073h,0ddh,09dh,05eh,034h,05eh,034h,05fh,034h,02fh,074h,0deh,0a7h	; 4380  ^3.s..^4^4_4/t..
	defb 05eh,037h,02fh,077h,05fh,07ah,057h,07ah,0deh,0d7h,05fh,013h,05fh,033h,05fh,033h	; 4390  ^7/w_zWz.._._3_3
	defb 027h,073h,0deh,09fh,05fh,034h,05fh,034h,05fh,033h,027h,073h,0deh,09fh,05fh,014h	; 43a0  's.._4_4_3's.._.
	defb 05fh,034h,05fh,033h,027h,053h,0d8h,09fh,02fh,07dh,02fh,077h,02fh,07fh,02fh,05dh	; 43b0  _4_3'S../}/w/./]
	defb 05fh,03bh,057h,02fh,0f2h,0f9h,024h,05fh,02ch,05fh,027h,05fh,02ch,05fh,047h,05fh	; 43c0  _.W/..$_,_'_,_G_
	defb 04ch,05fh,047h,05fh,02eh,05fh,027h,05bh,02eh,063h,047h,05fh,04eh,05fh,067h,05fh	; 43d0  L_G_._'[.cG_N_g_
	defb 02eh,05fh,047h,05fh,02ch,05fh,047h,05fh,02ch,05fh,067h,05fh,02ch,05fh,047h,05fh	; 43e0  ._G_,_G_,_g_,_G_
	defb 048h,05fh,083h,05fh,02ch,05fh,087h,05fh,048h,05fh,083h,05fh,02ch,05fh,087h,0d9h	; 43f0  H_._,_._H_._,_..
	defb 03fh,05fh,0b7h,02fh,093h,02fh,071h,05fh,0cfh,0e1h,067h,0d9h,067h,05fh,08ah,05fh	; 4400  ?_././q_..g.g_._
	defb 085h,0afh,04ah,0d9h,057h,0bfh,06ch,0afh,067h,0d9h,03fh,05fh,088h,05fh,0a3h,0afh	; 4410  ..J.W.l.g.?_._..
	defb 048h,0d9h,047h,0bfh,06ch,0e3h,047h,04fh,0c5h,0d9h,02fh,05fh,027h,05fh,02bh,05fh	; 4420  H.G.l.GO../_'_+_
	defb 02eh,04fh,027h,0d9h,03fh,05fh,02fh,05fh,02ch,05fh,027h,04fh,023h,0d9h,01fh,05fh	; 4430  .O'.?_/_,_'O#.._
	defb 028h,05fh,02ch,05fh,02fh,04fh,031h,0d9h,08fh,05fh,033h,05fh,02eh,05fh,02bh,04fh	; 4440  (_,_/O1.._3_._+O
	defb 033h,0d9h,09fh,05fh,02ch,05fh,067h,05fh,02ch,04fh,067h,0d9h,03fh,05fh,048h,05fh	; 4450  3.._,_g_,Og.?_H_
	defb 083h,05fh,02ch,04fh,0a7h,0d9h,03fh,05fh,048h,05fh,083h,05fh,02ch,04fh,0a7h,0d9h	; 4460  ._,O..?_H_._,O..
	defb 03fh,05fh,0b7h,02fh,093h,02fh,071h,05fh,02fh,04fh,02ch,0f2h,0cbh,0f9h,03ch,05fh	; 4470  ?_././q_/O,...<_
	defb 02ch,05fh,02ch,05fh,02ch,02fh,04ch,0ddh,067h,05fh,02ch,05fh,02ch,05fh,02eh,02fh	; 4480  ,_,_,/L.g_,_,_./
	defb 04eh,0ddh,077h,05fh,02eh,05fh,02eh,05fh,02eh,02fh,04eh,0ddh,077h,05fh,02eh,05fh	; 4490  N.w_._._./N.w_._
	defb 02eh,05fh,02ch,02fh,06ch,0ddh,067h,05fh,02ch,05fh,02ch,05fh,02ah,02fh,06ah,0ddh	; 44a0  ._,/l.g_,_,_*/j.
	defb 057h,05fh,02ch,05fh,02ch,05eh,02ch,02fh,06ch,0ddh,067h,05fh,02ch,05fh,02ch,05eh	; 44b0  W_,_,^,/l.g_,_,^
	defb 02ch,02eh,08ch,02fh,0bah,02fh,073h,02fh,07bh,02fh,07ah,0bfh,018h,05fh,085h,05eh	; 44c0  ,.././s/{/z.._.^
	defb 085h,0bfh,045h,0e3h,02fh,0bfh,08ch,05fh,0ach,05eh,08ah,05eh,08ah,0beh,06ah,0e3h	; 44d0  ..E./.._.^.^..j.
	defb 055h,0bfh,08ch,0e3h,067h,0cbh,05eh,02bh,05eh,02bh,05eh,02bh,02eh,06bh,0ddh,05dh	; 44e0  U...g.^+^+^+.k.]
	defb 05eh,02ch,05eh,02ch,05eh,02ch,02eh,06ch,0ddh,065h,05eh,02ch,05eh,02ch,05eh,02ch	; 44f0  ^,^,^,.l.e^,^,^,
	defb 02eh,06ch,0ddh,065h,05eh,02eh,02fh,06eh,05eh,073h,05eh,07dh,0ddh,0edh,05fh,02ch	; 4500  .l.e^./n^s^}.._,
	defb 05fh,02ch,05fh,02ah,02fh,06ah,0ddh,057h,05fh,02ch,05fh,02ch,05eh,02ch,02fh,06ch	; 4510  _,_*/j.W_,_,^,/l
	defb 0ddh,067h,05fh,02ch,05fh,02ch,05eh,02ch,02eh,08ch,02fh,0bah,02fh,073h,02fh,07bh	; 4520  .g_,_,^,.././s/{
	defb 02fh,07ah,05fh,038h,05fh,027h,0f2h,0cbh,0f9h,03ch,05fh,02fh,05fh,02fh,05fh,02fh	; 4530  /z_8_'...<_/_/_/
	defb 02fh,06fh,0ddh,07fh,05fh,02fh,05fh,02fh,05fh,033h,02fh,053h,0ddh,09fh,05fh,033h	; 4540  /o.._/_/_3/S.._3
	defb 05fh,033h,05fh,013h,02fh,053h,0ddh,09fh,05fh,033h,05fh,013h,05fh,02fh,02fh,04fh	; 4550  _3_./S.._3_._//O
	defb 0ddh,07fh,05fh,02fh,05fh,02fh,05fh,02fh,02fh,04fh,0ddh,07fh,05fh,02fh,05fh,00fh	; 4560  .._/_/_//O.._/_.
	defb 05fh,02fh,02fh,04fh,0ddh,07fh,05fh,02fh,05fh,00fh,05fh,02fh,02fh,04fh,0f9h,054h	; 4570  _//O.._/_._//O.T
	defb 02fh,053h,02fh,034h,02fh,035h,02fh,037h,0bfh,098h,0f9h,030h,05eh,0b6h,05fh,096h	; 4580  /S/4/5/7...0^._.
	defb 0bfh,056h,0e3h,0b7h,0bfh,07bh,05eh,0bbh,05eh,09bh,05fh,09ah,0beh,05bh,0e3h,0ddh	; 4590  .V...{^.^._..[..
	defb 0bfh,09bh,05fh,0dbh,0ddh,0dfh,05eh,03ah,05eh,03ah,05eh,03ah,02eh,07ah,0ddh,0d5h	; 45a0  .._...^:^:^:.z..
	defb 05eh,03bh,05eh,03bh,05eh,03bh,02eh,07bh,0ddh,0ddh,05fh,03dh,05eh,03dh,05eh,03dh	; 45b0  ^.^.^..{.._=^=^=
	defb 02eh,07dh,0ddh,0edh,05fh,03fh,02fh,07fh,0f9h,03ch,05fh,077h,05fh,077h,0f9h,054h	; 45c0  .}.._?/..<_w_w.T
	defb 02fh,053h,02fh,031h,02fh,02fh,02fh,04eh,02fh,04ch,02fh,02ah,02fh,048h,02fh,027h	; 45d0  /S/1///N/L/*/H/'
	defb 02fh,053h,02fh,031h,02fh,02fh,02fh,04eh,02fh,02fh,02fh,051h,02fh,053h,02eh,034h	; 45e0  /S/1///N///Q/S.4
	defb 02fh,056h,02fh,034h,02fh,053h,02fh,051h,02fh,02fh,02fh,04eh,02eh,02ch,02fh,02ah	; 45f0  /V/4/S/Q///N.,/*
	defb 02fh,053h,02fh,034h,02fh,035h,02fh,037h,05fh,038h,0f9h,03ch,05fh,02ch,0f2h,0f9h	; 4600  /S/4/5/7_8.<_,..
	defb 018h,02fh,0b4h,02fh,059h,02fh,0b4h,02fh,059h,02fh,0b4h,02fh,099h,02fh,0b4h,02fh	; 4610  ././Y/./Y/./././
	defb 0b9h,02fh,0b4h,02fh,099h,02fh,0b4h,02fh,0b9h,02fh,0d4h,013h,099h,01bh,0b9h,02fh	; 4620  ./././././...../
	defb 094h,02fh,079h,02fh,0b4h,02fh,059h,02fh,0b4h,02fh,079h,02fh,0b4h,02fh,099h,02fh	; 4630  ./y/./Y/./y/././
	defb 0b4h,02fh,0b9h,02fh,0b4h,02fh,099h,02fh,0b4h,02fh,0b9h,02fh,0d4h,017h,099h,017h	; 4640  ././././././....
	defb 0b9h,02fh,094h,02fh,079h,02fh,0b4h,02fh,059h,02fh,0b4h,02fh,079h,02fh,0b4h,02fh	; 4650  ././y/./Y/./y/./
	defb 099h,02fh,094h,02fh,0b9h,02fh,0b4h,02fh,099h,02fh,0b4h,02fh,0b9h,02fh,0d4h,017h	; 4660  ./././././././..
	defb 099h,017h,0b9h,02fh,094h,02fh,079h,02fh,094h,02fh,0b9h,037h,094h,02fh,099h,02fh	; 4670  ..././y/./.7././
	defb 0b4h,02fh,099h,02fh,0b4h,027h,0b9h,0d8h,0cfh,02fh,094h,02fh,0b9h,02fh,0d4h,02fh	; 4680  ././.'..././././
	defb 0b9h,05fh,054h,057h,054h,0d8h,0a7h,05fh,074h,05fh,054h,0b7h,034h,0d8h,0a7h,05fh	; 4690  ._TWT.._t_T.4.._
	defb 094h,05fh,079h,05fh,094h,057h,0b9h,0d8h,0cfh,05fh,054h,05fh,054h,0b7h,034h,0d8h	; 46a0  ._y_.W..._T_T.4.
	defb 0a7h,05fh,094h,05fh,079h,05fh,074h,057h,059h,0d8h,0cfh,02fh,094h,02fh,079h,02fh	; 46b0  ._._y_tWY.././y/
	defb 0b4h,02fh,059h,02fh,0b4h,02fh,079h,02fh,094h,027h,0b9h,0d8h,0cfh,02fh,094h,02fh	; 46c0  ./Y/./y/.'..././
	defb 079h,02fh,0b4h,02fh,059h,02fh,0b4h,02fh,079h,02fh,094h,027h,0b9h,0d8h,0cfh,02fh	; 46d0  y/./Y/./y/.'.../
	defb 094h,02fh,099h,02fh,0b4h,02fh,099h,02fh,0b4h,02fh,0b9h,02fh,0b4h,027h,0b9h,0d8h	; 46e0  ././././././.'..
	defb 0cfh,02fh,0b4h,017h,059h,017h,0b9h,02fh,094h,02fh,0b9h,05fh,054h,057h,034h,0d8h	; 46f0  ./..Y.././._TW4.
	defb 0a7h,02fh,0b4h,02fh,059h,02fh,0b4h,02fh,079h,02bh,0b4h,033h,099h,02fh,0b4h,027h	; 4700  ././Y/./y+.3./.'
	defb 0d9h,0d8h,0cfh,02fh,0b4h,02fh,099h,02fh,0b4h,02fh,0b9h,02fh,0d4h,017h,099h,017h	; 4710  .../././././....
	defb 0b9h,02fh,094h,027h,099h,0d8h,0cfh,02fh,094h,02fh,0b9h,02fh,0b4h,02fh,099h,02fh	; 4720  ./.'.../././././
	defb 0b4h,02bh,0b9h,033h,0b4h,027h,0b9h,0d8h,0cfh,02fh,094h,02fh,0b9h,02fh,0d4h,02fh	; 4730  .+.3.'..././././
	defb 0b9h,05fh,054h,057h,034h,0f2h,0f9h,030h,08fh,0cch,02fh,04eh,08fh,0efh,02eh,06ch	; 4740  ._TW4..0../N...l
	defb 05bh,0afh,033h,06eh,02eh,04ch,05fh,0eeh,05fh,0c7h,08fh,0ceh,02fh,04fh,08fh,0b1h	; 4750  [.3n.L_._.../O..
	defb 02fh,06eh,05fh,0b1h,02fh,06fh,02fh,06eh,0bfh,0cch,05fh,0f3h,05fh,0b8h,05fh,0d6h	; 4760  /n_./o/n.._._._.
	defb 02fh,098h,02fh,056h,05fh,0d4h,02fh,073h,02fh,051h,05fh,0f3h,0e3h,065h,02eh,04ch	; 4770  /./V_./s/Q_..e.L
	defb 05fh,0d4h,02eh,071h,08fh,0d3h,02eh,04fh,02fh,06eh,02eh,087h,02fh,06fh,02fh,04eh	; 4780  _..q...O/n../o/N
	defb 0bfh,00ch,05fh,096h,05fh,096h,02fh,056h,02fh,058h,02fh,036h,02fh,054h,0efh,09fh	; 4790  .._._./V/X/6/T..
	defb 0cbh,02fh,04fh,02fh,051h,02fh,053h,05fh,094h,05fh,094h,02fh,054h,02fh,053h,02eh	; 47a0  ./O/Q/S_._./T/S.
	defb 051h,02fh,04fh,0efh,067h,02fh,0cch,02fh,051h,02fh,053h,02fh,055h,05fh,097h,05fh	; 47b0  Q/O.g/./Q/S/U_._
	defb 0b7h,02fh,077h,02eh,078h,02fh,05ah,02fh,07dh,0efh,0dfh,02fh,0dbh,02fh,078h,02eh	; 47c0  ./w.x/Z/}.././x.
	defb 07ah,02fh,05bh,05fh,0bdh,05fh,09dh,02fh,07dh,0f9h,03ch,02fh,054h,02fh,073h,02fh	; 47d0  z/[_._./}.</T/s/
	defb 071h,0bfh,0d3h,05fh,077h,05fh,07ah,05fh,0e7h,05fh,0ach,05bh,0cah,033h,08ch,02fh	; 47e0  q.._w_z_._.[.3./
	defb 04ah,05bh,0c8h,033h,067h,02fh,045h,05fh,0e7h,0e3h,005h,02eh,040h,05fh,0c8h,02eh	; 47f0  J[.3g/E_....@_..
	defb 065h,08fh,0c7h,02eh,043h,02fh,062h,0f9h,024h,02eh,093h,02fh,07bh,02fh,07ah,0bfh	; 4800  e...C/b.$../{/z.
	defb 018h,0f2h,0f9h,030h,08fh,0cfh,02fh,051h,08fh,0d3h,02fh,02fh,05fh,0f3h,02fh,031h	; 4810  ...0../Q..//_./1
	defb 02fh,02fh,05fh,0d1h,05fh,0cbh,08fh,0d1h,02fh,053h,0e9h,0a7h,02fh,031h,05fh,094h	; 4820  //_._.../S../1_.
	defb 02fh,053h,02fh,051h,0bfh,0afh,05fh,0b6h,05fh,0bbh,05fh,0bah,02fh,05bh,02fh,05ah	; 4830  /S/Q.._._._./[/Z
	defb 05fh,0f8h,02fh,056h,02fh,054h,05fh,0d6h,0e3h,07fh,02fh,04fh,05fh,0d8h,02fh,034h	; 4840  _./V/T_.../O_./4
	defb 08fh,0d6h,02fh,033h,02fh,071h,02fh,06bh,02fh,073h,02fh,051h,0bfh,00fh,0f5h,0f5h	; 4850  ../3/q/k/s/Q....
	defb 05fh,093h,05fh,093h,02fh,093h,0d9h,08fh,0c7h,02fh,02fh,027h,04eh,0d8h,077h,0efh	; 4860  _._./....//'N.w.
	defb 07fh,0dfh,07fh,07fh,08fh,05fh,08ch,05fh,08ch,02fh,06ch,0d9h,057h,0c7h,02fh,048h	; 4870  ....._._./l.W./H
	defb 027h,067h,0d8h,03fh,0f9h,018h,05fh,097h,05fh,0b7h,02fh,077h,0d9h,0c5h,01eh,018h	; 4880  'g.?.._._./w....
	defb 02fh,05ah,027h,07dh,0d8h,0efh,0efh,0dfh,02fh,0dbh,0d9h,0c7h,01bh,038h,032h,07ah	; 4890  /Z'}..../....82z
	defb 027h,05bh,0d8h,0dfh,05fh,0bdh,05fh,09dh,02bh,09dh,0f9h,024h,013h,0d4h,0dbh,0a7h	; 48a0  '[.._._.+..$....
	defb 02fh,073h,027h,071h,0d8h,08fh,0bfh,0d3h,03fh,0bah,0dbh,0d7h,0f9h,03ch,057h,073h	; 48b0  /s'q....?....<Ws
	defb 0d8h,09fh,05fh,0aah,05fh,0afh,0dfh,077h,01fh,02eh,02fh,04fh,027h,04eh,0d8h,077h	; 48c0  .._._..w../O'N.w
	defb 05fh,0ech,02fh,04ah,02fh,048h,0dfh,057h,01fh,0aah,0e3h,01fh,02fh,043h,05fh,0cch	; 48d0  _./J/H.W..../C_.
	defb 02fh,028h,0dfh,057h,04fh,0aah,027h,047h,0d8h,03fh,02fh,065h,0f9h,024h,02fh,077h	; 48e0  /(.WO.'G.?/e.$/w
	defb 02fh,07fh,02fh,05dh,03fh,05bh,0e7h,0dfh,0f2h,0f9h,030h,0a7h,0ach,02fh,04eh,08fh	; 48f0  /./]?[....0../N.
	defb 0efh,0dah,065h,0c5h,05bh,0afh,033h,06eh,02eh,04ch,05fh,0eeh,0e0h,03fh,017h,047h	; 4900  ..e.[.3n.L_..?.G
	defb 08fh,0ceh,02fh,04fh,08fh,0b1h,017h,0ceh,0dah,077h,05fh,0b1h,02fh,06fh,02fh,06eh	; 4910  ../O.....w_./o/n
	defb 0a7h,0ech,0dah,067h,05fh,0f3h,05fh,0b8h,05fh,0d6h,02fh,098h,017h,0b6h,0dah,0b7h	; 4920  ...g_._._./.....
	defb 05fh,0d4h,02fh,073h,02fh,051h,05fh,0f3h,0e0h,065h,046h,08ch,05fh,0d4h,02eh,071h	; 4930  _./s/Q_..eF._..q
	defb 08fh,0d3h,016h,0cfh,0dah,07dh,02fh,06eh,02eh,087h,02fh,06fh,02fh,04eh,0a7h,00ch	; 4940  .....}/n../o/N..
	defb 0dah,067h,05fh,096h,05fh,096h,02fh,056h,02fh,058h,02fh,036h,017h,094h,0dah,0a7h	; 4950  .g_._./V/X/6....
	defb 0efh,09fh,0cbh,02fh,04fh,02fh,051h,017h,093h,0dah,09fh,05fh,094h,05fh,094h,02fh	; 4960  .../O/Q...._._./
	defb 054h,02fh,053h,02eh,051h,017h,08fh,0dah,07fh,0efh,067h,02fh,0cch,02fh,051h,02fh	; 4970  T/S.Q.....g/./Q/
	defb 053h,017h,0b5h,0dah,0afh,05fh,097h,05fh,0b7h,02fh,077h,02eh,078h,02fh,05ah,017h	; 4980  S...._._./w.x/Z.
	defb 0ddh,0dah,0efh,0efh,0dfh,02fh,0dbh,02fh,078h,02eh,07ah,017h,0bbh,0dah,0dfh,05fh	; 4990  ....././x.z...._
	defb 0bdh,05fh,09dh,02fh,07dh,0f9h,03ch,02fh,054h,02fh,073h,017h,0d1h,0dah,08fh,0bfh	; 49a0  ._./}.</T/s.....
	defb 0d3h,05fh,077h,047h,09ah,0dah,0d7h,05fh,0e7h,05fh,0ach,05bh,0cah,033h,08ch,017h	; 49b0  ._wG..._._.[.3..
	defb 0aah,0dah,057h,05bh,0c8h,033h,067h,02fh,045h,05fh,0e7h,0e0h,005h,046h,080h,05fh	; 49c0  ..W[.3g/E_...F._
	defb 0c8h,02eh,065h,08fh,0c7h,016h,0c3h,0dah,01dh,02fh,062h,0f9h,024h,02eh,093h,02fh	; 49d0  ..e....../b.$../
	defb 07bh,02fh,07ah,0a7h,018h,0f2h	; 49e0

; ----------------------------------------------------------------------
; DATOS hueco_c6_c1: Ceros entre canciones
;   0x49e6..0x49f0  (10 bytes)
DATA_hueco_c6_c1:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 49e6  ..........

; ----------------------------------------------------------------------
; DATOS cancion1: Cancion 1 (TITLE, la de la presentacion): prog:8EB5. 8
;   pistas de FM y 3 de PSG
;   0x49f0..0x53d2  (2530 bytes)
DATA_cancion1:
	defb 007h,030h,020h,030h,0f5h,0f5h,0f2h,000h,04fh,030h,001h,02ah,030h,003h,033h,030h	; 49f0  .0 0....O0.*0.30
	defb 004h,096h,030h,005h,066h,030h,006h,072h,030h,007h,07eh,030h,008h,0adh,030h,0ffh	; 4a00  ..0.f0.r0.~0..0.
	defb 009h,05bh,030h,00ah,0a2h,030h,00bh,041h,030h,0ffh,0c0h,0c1h,0f7h,009h,0f8h,008h	; 4a10  .[0..0.A0.......
	defb 0f1h,03ah,030h,0f6h,0cdh,000h,0f8h,007h,0f7h,00dh,0f0h,0b9h,030h,0f1h,03ah,030h	; 4a20  .:0.........0.:0
	defb 0f2h,0f6h,0cdh,000h,0f8h,022h,0f7h,00eh,0f0h,0b9h,030h,0f1h,048h,030h,0f2h,0c0h	; 4a30  ....."....0.H0..
	defb 0f8h,00ch,0f7h,007h,0f0h,03fh,032h,0f1h,050h,030h,0f2h,0f8h,022h,0f7h,00dh,0f0h	; 4a40  .....?2.P0.."...
	defb 03fh,032h,0f1h,05bh,030h,0f2h,0c0h,0f8h,00bh,0f7h,00ah,0f0h,034h,033h,0f1h,067h	; 4a50  ?2.[0.......43.g
	defb 030h,0f2h,0c0h,0f8h,00bh,0f7h,00ah,0f0h,002h,034h,0f1h,077h,030h,0f2h,0c0h,0f8h	; 4a60  0........4.w0...
	defb 00bh,0f7h,00ah,0f0h,0d8h,034h,0f1h,083h,030h,0f2h,0c0h,0f8h,00ah,0f7h,00eh,0f0h	; 4a70  .....4..0.......
	defb 0c9h,035h,0f1h,08fh,030h,0f2h,0c0h,0f8h,011h,0f7h,00dh,0f0h,085h,036h,0f1h,09bh	; 4a80  .5..0........6..
	defb 030h,0f2h,0f8h,023h,0f7h,00fh,0f0h,085h,036h,0f1h,0a6h,030h,0f2h,0c0h,0f8h,005h	; 4a90  0..#....6..0....
	defb 0f7h,00bh,0f0h,04eh,038h,0f1h,0b2h,030h,0f2h,0f9h,03ch,05eh,0b0h,02eh,0abh,02eh	; 4aa0  ...N8..0..<^....
	defb 0ach,05eh,0aeh,02eh,0ach,02eh,0abh,05eh,0a9h,02eh,0a9h,02eh,0ach,05eh,0b0h,02eh	; 4ab0  .^.....^.....^..
	defb 0aeh,02eh,0ach,05eh,0abh,02eh,0abh,02eh,0ach,05eh,0aeh,05eh,0b0h,05eh,0ach,05eh	; 4ac0  ...^.....^.^.^.^
	defb 0a9h,0beh,0a9h,02eh,0aeh,05eh,0aeh,02eh,0b1h,05eh,0b5h,02eh,0b3h,02eh,0b1h,05eh	; 4ad0  .....^...^.....^
	defb 0b0h,02eh,0b0h,02eh,0ach,05eh,0b0h,02eh,0aeh,02eh,0ach,05eh,0abh,02eh,0abh,02eh	; 4ae0  .....^.....^....
	defb 0ach,05eh,0aeh,05eh,0b0h,05eh,0ach,05eh,0a9h,0beh,0a9h,08eh,0b0h,02eh,0afh,08eh	; 4af0  .^.^.^.^........
	defb 0b0h,02eh,0afh,08eh,0b0h,02eh,0b5h,05eh,0b0h,02eh,0aeh,02eh,0ach,05eh,0abh,02eh	; 4b00  .......^.....^..
	defb 0abh,02eh,0ach,05eh,0aeh,05eh,0b0h,05eh,0ach,05eh,0a9h,0beh,0a9h,08eh,0b0h,02eh	; 4b10  ...^.^.^.^......
	defb 0afh,08eh,0b0h,02eh,0aeh,08eh,0b0h,02eh,0b5h,05eh,0b0h,02eh,0aeh,02eh,0ach,05eh	; 4b20  .........^.....^
	defb 0abh,02eh,0abh,02eh,0ach,05eh,0aeh,05eh,0b0h,0efh,0adh,0efh,0adh,0beh,075h,0d7h	; 4b30  .....^.^......u.
	defb 0c3h,04ch,015h,0f6h,000h,001h,05eh,0b0h,02eh,0abh,02eh,0ach,05eh,0aeh,02eh,0ach	; 4b40  .L....^.....^...
	defb 02eh,0abh,05eh,0a9h,02eh,0a9h,02eh,08ch,05eh,0b0h,02eh,0aeh,02eh,0ach,05eh,0abh	; 4b50  ..^.....^.....^.
	defb 02eh,0abh,02eh,0ach,05eh,0aeh,05eh,0b0h,05eh,0ach,05eh,0a9h,0beh,0a9h,02eh,0aeh	; 4b60  ....^.^.^.^.....
	defb 05eh,0aeh,02eh,0b1h,05eh,0b5h,02eh,0b3h,02eh,0b1h,05eh,0b0h,02eh,0b0h,02eh,0ach	; 4b70  ^...^.....^.....
	defb 05eh,0b0h,02eh,0aeh,02eh,0ach,05ah,0cbh,032h,0abh,02eh,0ach,05eh,0aeh,05eh,0b0h	; 4b80  ^.....Z.2...^.^.
	defb 05eh,0ach,05eh,0a9h,0beh,0a9h,05eh,0b0h,02eh,0abh,02eh,0ach,05eh,0aeh,02eh,0ach	; 4b90  ^.^...^.....^...
	defb 02eh,0abh,05eh,0a9h,02eh,0a9h,02eh,0ach,05eh,0b0h,02eh,0aeh,02eh,0ach,05eh,0abh	; 4ba0  ..^.....^.....^.
	defb 02eh,0abh,02eh,0ach,05eh,0aeh,05eh,0b0h,05eh,0ach,05eh,0a9h,0beh,0a9h,02eh,0aeh	; 4bb0  ....^.^.^.^.....
	defb 05eh,0aeh,02eh,0b1h,05eh,0b5h,02eh,0b3h,02eh,0b1h,05eh,0b0h,02eh,0b0h,02eh,0ach	; 4bc0  ^...^.....^.....
	defb 05eh,0b0h,02eh,0aeh,02eh,0ach,05eh,0abh,02eh,0abh,02eh,0ach,05eh,0aeh,05eh,0b0h	; 4bd0  ^.....^.....^.^.
	defb 05eh,0ach,05eh,0a9h,0beh,0a9h,08eh,0b0h,02eh,0afh,08eh,0b0h,02eh,0afh,08eh,0b0h	; 4be0  ^.^.............
	defb 02eh,0b5h,05eh,0b0h,02eh,0aeh,02eh,0ach,05eh,0abh,02eh,0abh,02eh,0ach,05eh,0aeh	; 4bf0  ..^.....^.....^.
	defb 05eh,0b0h,05eh,0ach,05eh,0a9h,0beh,0a9h,08eh,0b0h,02eh,0afh,08eh,0b0h,02eh,0aeh	; 4c00  ^.^.^...........
	defb 08eh,0b0h,02eh,0b5h,05eh,0b0h,02eh,0aeh,02eh,0ach,05eh,0abh,02eh,0abh,02eh,0ach	; 4c10  ....^.....^.....
	defb 05eh,0aeh,05eh,0b0h,0efh,0adh,0efh,0adh,0beh,075h,0d7h,0c3h,04ch,015h,0f2h,0f9h	; 4c20  ^.^......u..L...
	defb 030h,0efh,0a5h,0beh,0f4h,0efh,0adh,05eh,0f5h,02eh,0b5h,0ddh,0a5h,0efh,083h,05dh	; 4c30  0......^.......]
	defb 0f0h,0e3h,083h,0efh,0adh,0beh,0d5h,0efh,0d5h,05eh,0fah,02eh,0b8h,02eh,0d7h,0efh	; 4c40  .........^......
	defb 0adh,05eh,0f5h,02dh,0d7h,02dh,0d5h,0beh,0f4h,02eh,0d4h,016h,0b5h,0dah,0a5h,02eh	; 4c50  .^.-.-..........
	defb 0b0h,02eh,0d4h,0efh,0adh,0beh,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; 4c60  ................
	defb 0f5h,0efh,0adh,05eh,0f5h,02dh,0d7h,02dh,0d5h,0beh,0f4h,02eh,0d4h,016h,0b5h,0dah	; 4c70  ...^.-.-........
	defb 0a5h,02eh,0b0h,02eh,0d4h,0efh,0adh,0efh,0adh,0beh,055h,0d7h,0d6h,000h,075h,0efh	; 4c80  ..........U...u.
	defb 0a5h,0beh,0f4h,0efh,0adh,05eh,0f5h,02eh,0b5h,0ddh,0a5h,0efh,083h,05dh,0f0h,0e3h	; 4c90  .....^.......]..
	defb 083h,0efh,0adh,0beh,0b5h,0efh,0d5h,05eh,0fah,02eh,0b8h,02eh,0d7h,0efh,0adh,05eh	; 4ca0  .......^.......^
	defb 0f5h,02dh,0d7h,02dh,0d5h,0beh,0f4h,02eh,0d4h,016h,0b5h,0dah,0a5h,02eh,0b0h,02eh	; 4cb0  .-.-............
	defb 0d4h,0efh,0adh,0beh,0f5h,0efh,0a5h,0beh,0f4h,0efh,0adh,05eh,0f5h,02eh,0b5h,0ddh	; 4cc0  ...........^....
	defb 0a5h,0efh,083h,05dh,0f0h,0e3h,083h,0efh,0adh,0beh,0b5h,0efh,0d5h,05eh,0fah,02eh	; 4cd0  ...].........^..
	defb 0b8h,02eh,0d7h,0efh,0adh,05eh,0f5h,02dh,0d7h,02dh,0d5h,0beh,0f4h,02eh,0d4h,016h	; 4ce0  .....^.-.-......
	defb 0b5h,0dah,0a5h,02eh,0b0h,02eh,0d4h,0efh,0adh,0beh,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; 4cf0  ................
	defb 0f5h,0f5h,0f5h,0f5h,0f5h,0efh,0adh,05eh,0f5h,02dh,0d7h,02dh,0d5h,0beh,0f4h,02eh	; 4d00  .......^.-.-....
	defb 0d4h,016h,0b5h,0dah,0a5h,02eh,0b0h,02eh,0d4h,0efh,0adh,0efh,0adh,0beh,055h,0d7h	; 4d10  ..............U.
	defb 0d6h,000h,075h,0f2h,0f5h,0f9h,030h,0bfh,0f4h,0f5h,0bfh,0f0h,0d7h,0cbh,0efh,0a5h	; 4d20  ..u...0.........
	defb 02eh,0f4h,0d7h,0cbh,0efh,085h,02eh,0f0h,08fh,0f1h,02fh,0d1h,017h,0d1h,016h,0b3h	; 4d30  ........../.....
	defb 08ch,051h,08fh,0f0h,0efh,087h,02fh,0f0h,0efh,05dh,0beh,0ebh,0d7h,0cbh,0ddh,067h	; 4d40  .Q..../..].....g
	defb 0efh,0adh,0beh,015h,0bfh,0f0h,0bfh,0f0h,0bfh,0f0h,0bfh,0f4h,0bfh,0f4h,0efh,087h	; 4d50  ................
	defb 0bfh,0f0h,0f5h,0bfh,0f0h,0bfh,0f0h,0bfh,0f0h,0bfh,0f4h,0bfh,0f4h,0efh,085h,0efh	; 4d60  ................
	defb 085h,0beh,050h,0f5h,05ch,010h,0beh,048h,05eh,0a8h,0d7h,0beh,049h,05eh,0a9h,0d7h	; 4d70  ..P.\..H^...I^..
	defb 0beh,048h,05eh,0a8h,0d7h,0beh,049h,05eh,0a9h,0d7h,0beh,049h,05eh,0a9h,0d7h,0beh	; 4d80  .H^...I^...I^...
	defb 049h,05eh,0a9h,0d7h,0beh,048h,05eh,0a8h,0d7h,0beh,049h,05eh,0a9h,0d7h,0beh,048h	; 4d90  I^...H^...I^...H
	defb 05eh,0a8h,0d7h,0beh,049h,05eh,0a9h,0d7h,0beh,048h,05eh,0a8h,0d7h,0beh,049h,05eh	; 4da0  ^...I^...H^...I^
	defb 0a9h,0d7h,0beh,049h,05eh,0a9h,0d7h,0beh,049h,05eh,0a9h,0d7h,0beh,048h,05eh,0a8h	; 4db0  ...I^...I^...H^.
	defb 0d7h,0beh,049h,05eh,0a9h,0d7h,0beh,049h,05eh,0a9h,0d7h,0beh,049h,05eh,0a9h,0d7h	; 4dc0  ..I^...I^...I^..
	defb 0beh,048h,05eh,0a8h,0d7h,0beh,049h,05eh,0a9h,0d7h,0beh,049h,05eh,0a9h,0d7h,0beh	; 4dd0  .H^...I^...I^...
	defb 049h,05eh,0a9h,0d7h,0beh,048h,05eh,0a8h,0d7h,0beh,049h,05eh,0a9h,0efh,04dh,0beh	; 4de0  I^...H^...I^..M.
	defb 0a9h,0f2h,0d7h,0f9h,030h,0bfh,0eeh,05eh,0ceh,0d7h,0bfh,0ech,0e3h,067h,0d7h,05eh	; 4df0  ....0..^.....g.^
	defb 0ceh,0bfh,0eeh,0d7h,0efh,067h,05fh,0ech,0d7h,0beh,04eh,05eh,0eeh,0f5h,0beh,0cch	; 4e00  .....g_...N^....
	defb 0d7h,0cbh,05eh,0c9h,08fh,0e9h,0d7h,0e3h,04fh,0efh,085h,05eh,010h,0bfh,0ech,05fh	; 4e10  ..^.....O..^..._
	defb 0ech,0d7h,08fh,0cch,08fh,0ech,0d7h,08fh,0ceh,05fh,0ceh,02fh,0ceh,0d7h,0efh,067h	; 4e20  ........._./...g
	defb 05fh,0ech,0d7h,0bfh,0ech,05fh,0ech,0d7h,08fh,0cch,08fh,0ech,0d7h,08bh,0eeh,063h	; 4e30  _...._.........c
	defb 0ceh,02fh,0ceh,0efh,065h,0efh,065h,0beh,04ch,0f5h,05ch,00ch,0beh,050h,05eh,0b0h	; 4e40  ./..e.e.L.\..P^.
	defb 0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h	; 4e50  ..P^...P^...P^..
	defb 0beh,051h,05eh,0b1h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh	; 4e60  .Q^...P^...P^...
	defb 050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h	; 4e70  P^...P^...P^...P
	defb 05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,051h,05eh,0b1h,0d7h,0beh,050h,05eh	; 4e80  ^...P^...Q^...P^
	defb 0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h	; 4e90  ...P^...P^...P^.
	defb 0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h	; 4ea0  ..P^...P^...P^..
	defb 0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh,050h,05eh,0b0h,0d7h,0beh	; 4eb0  .P^...P^...P^...
	defb 050h,05eh,0b0h,0efh,085h,0beh,0b0h,0f2h,0cbh,0f9h,024h,05fh,0d7h,05eh,0f7h,05fh	; 4ec0  P^........$_.^._
	defb 0d7h,02eh,0d7h,0cbh,05eh,0d5h,05eh,0d5h,05eh,0f5h,02eh,0f5h,0cbh,0bfh,0f7h,05eh	; 4ed0  ....^.^.^......^
	defb 0f7h,02fh,0f7h,0cbh,0efh,0afh,08fh,0f5h,0cbh,0efh,0adh,05eh,0f5h,02eh,0d5h,05fh	; 4ee0  ./.........^..._
	defb 0d5h,08eh,0d5h,05eh,0d5h,02eh,095h,0d7h,0bfh,0ceh,05fh,0eeh,0cbh,0e9h,087h,0efh	; 4ef0  ...^......_.....
	defb 0c5h,0cbh,05eh,0d5h,05eh,0f5h,05eh,0d5h,02eh,0f5h,0cbh,0efh,0adh,02eh,0f5h,05eh	; 4f00  ..^.^.^........^
	defb 0f5h,0cbh,05eh,0d7h,08eh,0f7h,05eh,0f7h,0cbh,0efh,0adh,08eh,0f5h,0cbh,05eh,0d5h	; 4f10  ..^...^.......^.
	defb 05eh,0f5h,05eh,0d5h,02eh,0f5h,0cbh,0efh,0adh,02eh,0f5h,05eh,0f5h,0cbh,05eh,0d7h	; 4f20  ^.^........^..^.
	defb 08eh,0f7h,05eh,0f7h,0efh,0adh,0efh,0adh,0beh,055h,0f5h,05ch,015h,0beh,05ah,05eh	; 4f30  ..^......U.\..Z^
	defb 0bah,0d7h,0beh,058h,05eh,0b8h,0d7h,0beh,05ah,05eh,0bah,0d7h,0beh,058h,05eh,0b8h	; 4f40  ...X^...Z^...X^.
	defb 0d7h,0beh,05ah,05eh,0bah,0d7h,0beh,058h,05eh,0b8h,0d7h,0beh,05ah,05eh,0bah,0d7h	; 4f50  ..Z^...X^...Z^..
	defb 0beh,058h,05eh,0b8h,0d7h,0beh,05ah,05eh,0bah,0d7h,0beh,058h,05eh,0b8h,0d7h,0beh	; 4f60  .X^...Z^...X^...
	defb 05ah,05eh,0bah,0d7h,0beh,058h,05eh,0b8h,0d7h,0beh,05ah,05eh,0bah,0d7h,0beh,058h	; 4f70  Z^...X^...Z^...X
	defb 05eh,0b8h,0d7h,0beh,05ah,05eh,0bah,0d7h,0beh,058h,05eh,0b8h,0d7h,0beh,058h,05eh	; 4f80  ^...Z^...X^...X^
	defb 0b8h,0d7h,0beh,058h,05eh,0b8h,0d7h,0beh,05ah,05eh,0bah,0d7h,0beh,058h,05eh,0b8h	; 4f90  ...X^...Z^...X^.
	defb 0d7h,0beh,058h,05eh,0b8h,0d7h,0beh,058h,05eh,0b8h,0d7h,0beh,05ah,05eh,0bah,0d7h	; 4fa0  ..X^...X^...Z^..
	defb 0beh,058h,05eh,0b8h,0efh,0c5h,0beh,0b8h,0f2h,0f9h,030h,0efh,087h,0efh,087h,0bfh	; 4fb0  .X^.......0.....
	defb 070h,0d7h,0c6h,040h,010h,0efh,085h,05eh,0f0h,05dh,0f0h,0efh,085h,0beh,0b0h,0efh	; 4fc0  p..@...^.]......
	defb 075h,0beh,0eeh,0cbh,0efh,085h,02eh,0f0h,05eh,0d0h,0cbh,0efh,05dh,05eh,0ebh,02eh	; 4fd0  u.......^...]^..
	defb 0cbh,0efh,04dh,0efh,0adh,0efh,083h,02dh,0f0h,08ch,00fh,08eh,030h,0beh,0f0h,02eh	; 4fe0  ..M....-....0...
	defb 0f0h,0efh,085h,0beh,0f0h,0efh,083h,0bdh,0f0h,0efh,083h,02dh,0f0h,08ch,00fh,08eh	; 4ff0  ...........-....
	defb 030h,0beh,0f0h,02eh,0f0h,0efh,085h,0beh,0f0h,0efh,085h,0efh,085h,0beh,050h,0f5h	; 5000  0.............P.
	defb 0beh,044h,0beh,044h,0beh,049h,0beh,049h,0beh,044h,0beh,044h,0beh,049h,0beh,049h	; 5010  .D.D.I.I.D.D.I.I
	defb 0beh,042h,0beh,042h,0beh,049h,0beh,049h,0beh,044h,0beh,044h,0beh,049h,0beh,049h	; 5020  .B.B.I.I.D.D.I.I
	defb 0beh,044h,0beh,044h,0beh,049h,0beh,049h,0beh,044h,0beh,044h,0beh,049h,0beh,049h	; 5030  .D.D.I.I.D.D.I.I
	defb 0beh,042h,0beh,042h,0beh,049h,0beh,049h,0beh,044h,0beh,044h,0beh,049h,0beh,049h	; 5040  .B.B.I.I.D.D.I.I
	defb 0beh,049h,0beh,049h,0beh,049h,0beh,049h,0beh,044h,0beh,044h,0beh,049h,0beh,049h	; 5050  .I.I.I.I.D.D.I.I
	defb 0beh,049h,0beh,049h,0beh,049h,0beh,049h,0beh,044h,0beh,044h,0beh,049h,0beh,049h	; 5060  .I.I.I.I.D.D.I.I
	defb 0efh,04dh,0beh,0a9h,0f2h,0c5h,0f9h,03ch,05eh,0b0h,02eh,0abh,02eh,0ach,05eh,0aeh	; 5070  .M.....<^.....^.
	defb 02eh,0ach,0dah,05dh,016h,08bh,05eh,0a9h,02eh,0a9h,02eh,0ach,05eh,0b0h,02eh,0aeh	; 5080  ...]..^.....^...
	defb 0dah,065h,016h,08ch,05eh,0abh,02eh,0abh,02eh,0ach,05eh,0aeh,0e0h,085h,016h,010h	; 5090  .e..^.....^.....
	defb 05eh,0ach,05eh,0a9h,0a6h,0c9h,0c5h,02eh,0aeh,05eh,0aeh,02eh,0b1h,05eh,0b5h,02eh	; 50a0  ^.^......^...^..
	defb 0b3h,0dah,08dh,016h,091h,05eh,0b0h,02eh,0b0h,02eh,0ach,05eh,0b0h,02eh,0aeh,0dah	; 50b0  .....^.....^....
	defb 065h,016h,08ch,05eh,0abh,02ah,0cbh,032h,0ach,05eh,0aeh,0e0h,085h,016h,010h,05eh	; 50c0  e..^.*.2.^.....^
	defb 0ach,05eh,0a9h,0a6h,0c9h,0c5h,08eh,0b0h,02eh,0afh,08eh,0b0h,0dah,07dh,016h,08fh	; 50d0  .^...........}..
	defb 08eh,0b0h,02eh,0b5h,05eh,0b0h,02eh,0aeh,0dah,065h,012h,08ch,062h,0abh,02eh,0abh	; 50e0  ....^....e..b...
	defb 02eh,0ach,05eh,0aeh,0e0h,085h,016h,010h,05eh,0ach,05eh,0a9h,0a6h,0c9h,0c5h,08eh	; 50f0  ..^.....^.^.....
	defb 0b0h,02eh,0afh,08eh,0b0h,0dah,075h,016h,08eh,08eh,0b0h,02eh,0b5h,05eh,0b0h,02eh	; 5100  ......u......^..
	defb 0aeh,0dah,065h,016h,08ch,05eh,0abh,02eh,0abh,02eh,0ach,05eh,0aeh,0e0h,085h,016h	; 5110  ..e..^.....^....
	defb 010h,0efh,0adh,0ech,0adh,0beh,075h,0d7h,0c9h,034h,015h,0c5h,05eh,0b0h,02eh,0abh	; 5120  ......u..4..^...
	defb 02eh,0ach,05eh,0aeh,02ah,0cch,0dbh,05ch,016h,08bh,05eh,0a9h,02ah,0c9h,032h,0ach	; 5130  ..^.*..\..^.*.2.
	defb 05eh,0b0h,02eh,0aeh,0dah,065h,016h,08ch,05eh,0abh,02eh,0abh,02eh,0ach,05eh,0aeh	; 5140  ^....e..^.....^.
	defb 0e0h,085h,016h,010h,05eh,0ach,05eh,0a9h,0a6h,0c9h,0c5h,02eh,0aeh,05eh,0aeh,02eh	; 5150  ....^.^......^..
	defb 0b1h,05eh,0b5h,02eh,0b3h,0dah,08dh,016h,091h,05eh,0b0h,02eh,0b0h,02eh,0ach,05eh	; 5160  .^.......^.....^
	defb 0b0h,02eh,0aeh,0dah,065h,016h,08ch,05eh,0abh,02eh,0abh,02eh,0ach,05eh,0aeh,0e0h	; 5170  ....e..^.....^..
	defb 085h,016h,010h,05eh,0ach,05eh,0a9h,0a6h,0c9h,0c5h,05eh,0b0h,02eh,0abh,02eh,0ach	; 5180  ...^.^....^.....
	defb 05eh,0aeh,02eh,0ach,0dah,05dh,016h,08bh,05eh,0a9h,02eh,0a9h,02eh,0ach,05eh,0b0h	; 5190  ^....]..^.....^.
	defb 02eh,0aeh,0dah,065h,016h,08ch,05eh,0abh,02eh,0abh,02eh,0ach,05eh,0aeh,0e0h,085h	; 51a0  ...e..^.....^...
	defb 016h,010h,05eh,0ach,05eh,0a9h,0a6h,0c9h,0c5h,02eh,0aeh,05eh,0aeh,02eh,0b1h,05eh	; 51b0  ..^.^......^...^
	defb 0b5h,02eh,0b3h,0dah,08dh,016h,091h,05ah,0b0h,02eh,0d0h,032h,0ach,05eh,0b0h,02eh	; 51c0  .......Z...2.^..
	defb 0aeh,0dah,065h,016h,08ch,05eh,0abh,02ah,0cbh,032h,0ach,05eh,0aeh,0e0h,085h,016h	; 51d0  ..e..^.*.2.^....
	defb 010h,05eh,0ach,05eh,0a9h,0a6h,0c9h,0c5h,08eh,0b0h,02eh,0afh,08eh,0b0h,0dah,07dh	; 51e0  .^.^...........}
	defb 016h,08fh,08eh,0b0h,02eh,0b5h,05eh,0b0h,02eh,0aeh,0dah,065h,016h,08ch,05eh,0abh	; 51f0  ......^....e..^.
	defb 02eh,0abh,02eh,0ach,05eh,0aeh,0e0h,085h,016h,010h,05eh,0ach,05eh,0a9h,0a6h,0c9h	; 5200  ....^.....^.^...
	defb 0c5h,08eh,0b0h,02eh,0afh,08eh,0b0h,0dah,075h,016h,08eh,08eh,0b0h,02eh,0b5h,05eh	; 5210  ........u......^
	defb 0b0h,02eh,0aeh,0dah,065h,016h,08ch,05eh,0abh,02eh,0abh,02eh,0ach,05eh,0aeh,0e0h	; 5220  ....e..^.....^..
	defb 085h,016h,010h,0efh,0adh,0ech,0adh,0beh,075h,0d7h,0c9h,034h,015h,0f2h,0f5h,0f5h	; 5230  ........u..4....
	defb 0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; 5240  ................
	defb 0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; 5250  ................
	defb 0f9h,024h,0ddh,087h,0ddh,0bfh,0ddh,0d7h,0ddh,0bdh,0f9h,030h,0ddh,0a7h,0ddh,05fh	; 5260  .$.........0..._
	defb 0ddh,075h,02eh,0cbh,0ddh,025h,0ddh,04dh,0ddh,067h,0ddh,04dh,0ddh,087h,0ddh,04dh	; 5270  .u...%.M.g.M...M
	defb 0ddh,067h,02eh,0e9h,0ddh,025h,0ddh,05fh,0ddh,075h,0ddh,0a5h,0ddh,077h,0ddh,05dh	; 5280  .g...%._.u...w.]
	defb 0ddh,023h,02fh,0ebh,0ddh,025h,0ddh,04fh,02fh,0ech,0ddh,085h,0e3h,067h,05eh,0e9h	; 5290  .#/..%.O/....g^.
	defb 0ddh,08fh,0ddh,04dh,02eh,0eeh,02fh,0d1h,017h,0d1h,016h,0b3h,0ddh,089h,0ddh,075h	; 52a0  ...M../........u
	defb 02eh,0c9h,0ddh,087h,0ddh,025h,0ddh,04dh,0ddh,087h,0ddh,065h,0ddh,04dh,0ddh,025h	; 52b0  .....%.M...e.M.%
	defb 02eh,089h,0ddh,05dh,0f9h,018h,0ddh,0bdh,02fh,0fah,0f9h,024h,0ddh,0adh,0ddh,0bdh	; 52c0  ...]..../..$....
	defb 0ddh,0afh,0ddh,077h,02eh,0cbh,0ddh,04dh,0ddh,087h,0ddh,0afh,0ddh,0c7h,0f9h,030h	; 52d0  ...w...M.......0
	defb 0efh,0adh,02fh,0e4h,0ddh,05fh,0ddh,077h,0ddh,05dh,0ddh,0a7h,0ddh,05fh,02eh,0eeh	; 52e0  ../.._.w.]..._..
	defb 02eh,0cbh,0ddh,025h,0ddh,04dh,0ddh,067h,0ddh,04dh,0ddh,087h,0ddh,04dh,0ddh,067h	; 52f0  ...%.M.g.M...M.g
	defb 02eh,0e9h,02eh,0e4h,0ddh,05fh,0ddh,075h,0ddh,0a5h,0ddh,077h,0ddh,05dh,02dh,0e4h	; 5300  ....._.u...w.]-.
	defb 02fh,0ebh,0ddh,025h,0ddh,04fh,0ddh,067h,0ddh,085h,0e3h,067h,05eh,0e9h,0ddh,08fh	; 5310  /..%.O.g...g^...
	defb 0ddh,04dh,0ddh,075h,02fh,0d1h,017h,0d1h,016h,0b3h,0ddh,089h,0ddh,075h,02eh,0c9h	; 5320  .M.u/........u..
	defb 0ddh,087h,0ddh,025h,0ddh,04dh,0ddh,087h,0ddh,065h,0ddh,04dh,0ddh,025h,02eh,089h	; 5330  ...%.M...e.M.%..
	defb 0ddh,05dh,0f9h,018h,0ddh,0bdh,0ddh,0d7h,0f9h,024h,0ddh,0adh,0ddh,0bdh,0ddh,0afh	; 5340  .].......$......
	defb 0ddh,077h,02eh,0cbh,02eh,0e9h,0ddh,087h,0ddh,0afh,0ddh,0c7h,0f9h,030h,0efh,0adh	; 5350  .w...........0..
	defb 0ddh,023h,0ddh,04dh,0ddh,067h,0ddh,04dh,0ddh,087h,0ddh,04dh,0ddh,067h,02eh,0e9h	; 5360  .#.M.g.M...M.g..
	defb 02eh,0a4h,0ddh,04dh,0ddh,067h,0ddh,025h,0ddh,087h,0ddh,067h,0ddh,04dh,02eh,0e4h	; 5370  ...M.g.%...g.M..
	defb 0ddh,025h,0ddh,05dh,0ddh,077h,0ddh,05dh,0ddh,0a7h,0ddh,077h,0ddh,05dh,02fh,0ceh	; 5380  .%.].w.]...w.]/.
	defb 0ddh,023h,0ddh,04dh,0ddh,067h,0ddh,085h,0beh,0ech,0ddh,023h,0ddh,04dh,0ddh,067h	; 5390  .#.M.g.....#.M.g
	defb 0ddh,04dh,0ddh,087h,0ddh,04dh,0ddh,067h,02eh,0e9h,0ddh,087h,0ddh,04dh,0ddh,067h	; 53a0  .M...M.g.....M.g
	defb 0ddh,025h,0ddh,087h,0ddh,067h,0ddh,04dh,0ddh,025h,0ddh,025h,0ddh,05dh,0ddh,077h	; 53b0  .%...g.M.%.%.].w
	defb 0ddh,05dh,0ddh,0a7h,02fh,0eeh,02eh,0ebh,0ddh,077h,0efh,025h,0efh,025h,0beh,044h	; 53c0  .]../....w.%.%.D
	defb 0f5h,0f2h	; 53d0

; ----------------------------------------------------------------------
; DATOS hueco_c1_c0: Ceros entre canciones
;   0x53d2..0x53e0  (14 bytes)
DATA_hueco_c1_c0:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 53d2  ..............

; ----------------------------------------------------------------------
; DATOS cancion0: Cancion 7 (HIGH SCORE en la prueba de sonido): prog:8EA4, el
;   caso por defecto de musica_copia (cualquier numero que no sea 1-6). 10
;   pistas de FM y 3 de PSG
;   0x53e0..0x5dc4  (2532 bytes)
DATA_cancion0:
	defb 007h,030h,045h,030h,0f5h,0f5h,0f2h,000h,0f7h,030h,001h,0cbh,030h,002h,0e0h,031h	; 53e0  .0E0.....0..0..1
	defb 003h,012h,032h,004h,030h,031h,005h,099h,031h,008h,0beh,031h,009h,059h,030h,00ah	; 53f0  ..2.01..1..1.Y0.
	defb 0a0h,030h,00bh,04eh,031h,0ffh,000h,004h,031h,001h,0e2h,030h,002h,0edh,031h,003h	; 5400  .0.N1...1..0..1.
	defb 01fh,032h,004h,040h,031h,005h,0a6h,031h,008h,0d0h,031h,009h,08ch,030h,00ah,0b9h	; 5410  .2.@1..1..1..0..
	defb 030h,00bh,079h,031h,0ffh,009h,05eh,030h,00ah,053h,031h,00bh,00fh,031h,0ffh,009h	; 5420  0.y1..^0.S1..1..
	defb 076h,030h,00ah,067h,031h,00bh,021h,031h,0ffh,0f7h,009h,0f1h,062h,030h,0f8h,022h	; 5430  v0.g1.!1....b0."
	defb 0f7h,00bh,0f0h,02ah,032h,0f8h,022h,0f7h,009h,0f0h,02dh,032h,0f7h,00dh,0f8h,022h	; 5440  ...*2."...-2..."
	defb 0f0h,0efh,032h,0f1h,065h,030h,0f8h,022h,0f7h,00bh,0f0h,02ah,032h,0f8h,022h,0f7h	; 5450  ..2.e0."...*2.".
	defb 009h,0f0h,02dh,032h,0f7h,00dh,0f8h,022h,0f0h,0efh,032h,0f2h,0f7h,009h,0f0h,02ah	; 5460  ..-2..."..2....*
	defb 032h,0f8h,022h,0f7h,009h,0f0h,02dh,032h,0f7h,00dh,0f8h,022h,0f0h,0efh,032h,0f2h	; 5470  2."...-2..."..2.
	defb 0f7h,007h,0f1h,0a9h,030h,0f7h,008h,0f8h,00ah,0f0h,02ah,032h,0f7h,008h,0f0h,02dh	; 5480  ....0.....*2...-
	defb 032h,0f7h,00ah,0f0h,0aeh,032h,0f1h,0ach,030h,0f8h,022h,0f7h,007h,0f0h,02ah,032h	; 5490  2....2..0."...*2
	defb 0f7h,008h,0f0h,02dh,032h,0f7h,00ah,0f0h,0aeh,032h,0f2h,0f6h,0cdh,000h,0f8h,00ah	; 54a0  ...-2....2......
	defb 0f7h,00dh,0f0h,02ah,032h,0f7h,009h,0f0h,02dh,032h,0f7h,00bh,0f0h,0aeh,032h,0f1h	; 54b0  ...*2...-2....2.
	defb 0d5h,030h,0f6h,0cdh,000h,0f8h,00ah,0f7h,00dh,0f0h,02ah,032h,0f7h,009h,0f0h,02dh	; 54c0  .0........*2...-
	defb 032h,0f7h,00bh,0f0h,0aeh,032h,0f2h,0f0h,030h,033h,0f8h,00ch,0f7h,00eh,0f0h,033h	; 54d0  2....2..03.....3
	defb 033h,0f1h,0feh,030h,0f0h,030h,033h,0f8h,00ch,0f7h,00eh,0f0h,033h,033h,0f2h,0f7h	; 54e0  3..0.03.....33..
	defb 00ah,0f8h,002h,0f0h,0ebh,035h,0f8h,024h,0f7h,00eh,0f0h,033h,033h,0f1h,01ah,031h	; 54f0  .....5.$...33..1
	defb 0f2h,0f7h,00ah,0f8h,002h,0f0h,0ebh,035h,0f8h,024h,0f7h,00eh,0f0h,033h,033h,0f2h	; 5500  .......5.$...33.
	defb 0f7h,00ch,0f8h,00ah,0f0h,006h,034h,0f0h,009h,034h,0f0h,0cch,034h,0f1h,037h,031h	; 5510  ......4..4..4.71
	defb 0f7h,00ch,0f8h,00ah,0f0h,006h,034h,0f0h,009h,034h,0f0h,0cch,034h,0f2h,0f7h,009h	; 5520  ......4..4..4...
	defb 0f1h,055h,031h,0f7h,00dh,0f8h,023h,0f0h,006h,034h,0f8h,023h,0f0h,009h,034h,0f8h	; 5530  .U1...#..4.#..4.
	defb 022h,0f0h,0cch,034h,0f1h,05ah,031h,0f7h,00dh,0f8h,023h,0f0h,006h,034h,0f8h,023h	; 5540  "..4.Z1...#..4.#
	defb 0f0h,009h,034h,0f8h,022h,0f0h,0cch,034h,0f2h,0f7h,009h,0f8h,023h,0f0h,006h,034h	; 5550  ..4."..4....#..4
	defb 0f8h,023h,0f0h,009h,034h,0f8h,022h,0f0h,0cch,034h,0f2h,0f7h,00ah,0f8h,022h,0f0h	; 5560  .#..4."..4....".
	defb 006h,034h,0f0h,009h,034h,0f0h,0cch,034h,0f2h,0f8h,004h,0f7h,00ch,0f0h,0f9h,034h	; 5570  .4..4..4.......4
	defb 0f0h,0fch,034h,0f1h,0a0h,031h,0f8h,004h,0f7h,00ch,0f0h,0f9h,034h,0f0h,0fch,034h	; 5580  ..4..1......4..4
	defb 0f2h,0f8h,004h,0f7h,00bh,0f0h,0f9h,034h,0f0h,0fch,034h,0f1h,0b8h,031h,0f8h,001h	; 5590  .......4..4..1..
	defb 0f7h,00ch,0f0h,0ebh,035h,0f7h,00dh,0f0h,075h,036h,0f0h,0ebh,035h,0f1h,0c7h,031h	; 55a0  ....5...u6..5..1
	defb 0f8h,001h,0f7h,00ch,0f0h,0ebh,035h,0f7h,00dh,0f0h,075h,036h,0f0h,0ebh,035h,0f2h	; 55b0  ......5...u6..5.
	defb 0f8h,004h,0f7h,00dh,0f0h,0c7h,037h,0f0h,0cah,037h,0f1h,0e7h,031h,0f8h,004h,0f7h	; 55c0  ......7..7..1...
	defb 00dh,0f0h,0c7h,037h,0f0h,0cah,037h,0f2h,0f8h,004h,0f7h,00eh,0f0h,0c7h,037h,0f0h	; 55d0  ...7..7.......7.
	defb 0cah,037h,0f1h,0ffh,031h,0f8h,00ah,0f0h,04fh,038h,0f7h,00eh,0f0h,052h,038h,0f1h	; 55e0  .7..1...O8...R8.
	defb 00ch,032h,0f8h,00ch,0f7h,009h,0f0h,004h,039h,0f0h,007h,039h,0f1h,019h,032h,0f8h	; 55f0  .2......9..9..2.
	defb 00ch,0f7h,009h,0f0h,004h,039h,0f0h,007h,039h,0f2h,0f5h,0f5h,0f2h,0f9h,03ch,063h	; 5600  .....9..9.....<c
	defb 011h,01fh,051h,01eh,070h,01fh,051h,05eh,010h,01fh,051h,01ah,050h,01eh,051h,05eh	; 5610  ..Q.p.Q^..Q.P.Q^
	defb 010h,023h,051h,01ah,050h,01fh,051h,01dh,050h,023h,051h,01eh,051h,01fh,051h,01bh	; 5620  .#Q.P.Q.P#Q.Q.Q.
	defb 04fh,01fh,051h,063h,011h,01fh,051h,01eh,050h,01fh,051h,05eh,010h,01bh,051h,01eh	; 5630  O.Qc..Q.P.Q^..Q.
	defb 050h,01eh,051h,05eh,010h,023h,051h,01ah,050h,01fh,051h,01dh,050h,023h,051h,01eh	; 5640  P.Q^.#Q.P.Q.P#Q.
	defb 051h,01fh,071h,01bh,04fh,01fh,051h,063h,011h,01fh,051h,01eh,050h,01fh,051h,05eh	; 5650  Q.q.O.Qc..Q.P.Q^
	defb 010h,01fh,051h,01ah,050h,01eh,051h,05eh,010h,023h,051h,01ah,050h,01fh,051h,01dh	; 5660  ..Q.P.Q^.#Q.P.Q.
	defb 050h,023h,051h,01eh,051h,01fh,071h,01bh,04fh,01fh,051h,063h,011h,01fh,051h,01eh	; 5670  P#Q.Q.q.O.Qc..Q.
	defb 050h,01fh,051h,05eh,010h,01fh,051h,01ah,050h,01eh,051h,0beh,0f1h,0f2h,0f9h,03ch	; 5680  P.Q^..Q.P.Q....<
	defb 05fh,0f3h,05fh,0f4h,05fh,0f8h,02fh,0f6h,02fh,0f4h,02eh,0f2h,02fh,0f1h,02fh,0f2h	; 5690  _._._././..././.
	defb 02fh,0f4h,0bfh,0f5h,05fh,0f4h,05eh,0f0h,05fh,0f3h,02fh,0f2h,02ah,0f0h,023h,0eeh	; 56a0  /..._.^._./.*.#.
	defb 01fh,0f3h,01fh,0f5h,01fh,0f3h,01fh,0f5h,01fh,0dch,0efh,0dfh,0bfh,0fbh,0efh,07dh	; 56b0  ...............}
	defb 0beh,0efh,0efh,075h,0beh,0ceh,0efh,065h,0beh,0cch,0efh,08dh,0beh,0d1h,0f2h,0f9h	; 56c0  ...u...e........
	defb 048h,05fh,0f3h,05fh,0f4h,05fh,0f8h,02fh,0f6h,02fh,0f4h,02eh,0f2h,02fh,0f1h,02fh	; 56d0  H_._._././..././
	defb 0f2h,02fh,0f4h,0bfh,0f5h,05fh,0f4h,05eh,0f0h,05fh,0f3h,02fh,0f2h,02ah,0f0h,023h	; 56e0  ./..._.^._./.*.#
	defb 0eeh,01fh,0f3h,01fh,0f5h,01fh,0f3h,01fh,0f5h,01fh,0dch,0efh,0dfh,0bfh,0fbh,0efh	; 56f0  ................
	defb 07dh,0beh,0efh,0efh,075h,0beh,0ceh,0efh,065h,0beh,0cch,0efh,08dh,0efh,08dh,0f2h	; 5700  }...u...e.......
	defb 0f5h,0f5h,0f2h,0f9h,018h,05fh,013h,01fh,073h,01fh,053h,01eh,053h,05eh,013h,01fh	; 5710  ....._..s.S.S^..
	defb 053h,01fh,053h,01fh,073h,05fh,014h,01fh,034h,01fh,034h,01eh,034h,02fh,034h,02fh	; 5720  S.S.s_..4.4.4/4/
	defb 034h,02fh,034h,02fh,034h,05fh,013h,01fh,053h,01fh,033h,01eh,013h,05fh,033h,01fh	; 5730  4/4/4_..S.3.._3.
	defb 053h,01fh,073h,01fh,053h,05fh,014h,01fh,054h,01fh,054h,01fh,054h,02fh,034h,02fh	; 5740  S.s.S_..T.T.T/4/
	defb 034h,02fh,034h,02fh,034h,05fh,013h,01fh,053h,01fh,073h,01fh,053h,05fh,033h,01fh	; 5750  4/4/4_..S.s.S_3.
	defb 053h,01fh,053h,01fh,053h,05fh,034h,01fh,034h,01fh,054h,01fh,054h,02fh,034h,02fh	; 5760  S.S.S_4.4.T.T/4/
	defb 034h,02fh,054h,02fh,054h,05fh,013h,01fh,053h,01eh,053h,01fh,053h,05fh,033h,01fh	; 5770  4/T/T_..S.S.S_3.
	defb 053h,01fh,053h,01fh,053h,05fh,034h,01fh,054h,01fh,054h,01fh,054h,02fh,034h,02fh	; 5780  S.S.S_4.T.T.T/4/
	defb 034h,02fh,034h,02fh,034h,05fh,012h,01fh,052h,01fh,052h,01fh,052h,05fh,032h,01fh	; 5790  4/4/4_..R.R.R_2.
	defb 052h,01fh,032h,01fh,072h,05fh,03ch,01fh,05ch,01fh,05ch,01fh,05ch,02fh,05ch,02fh	; 57a0  R.2.r_<.\.\.\/\/
	defb 03ch,02fh,05ch,02fh,05ch,05fh,01ah,01fh,05ah,01fh,05ah,01fh,05ah,05fh,01ah,01fh	; 57b0  </\/\_..Z.Z.Z_..
	defb 05ah,01fh,05ah,01fh,05ah,05fh,019h,01fh,039h,01fh,059h,01fh,059h,02fh,039h,02fh	; 57c0  Z.Z.Z_..9.Y.Y/9/
	defb 039h,02fh,039h,02fh,059h,0efh,0f7h,0bfh,0feh,0beh,0fch,0beh,0f7h,0efh,0d7h,0bfh	; 57d0  9/9/Y...........
	defb 0fah,0efh,0cfh,0bfh,0d9h,0f2h,0f5h,0f5h,0f2h,0f9h,030h,05fh,010h,01fh,02ch,01eh	; 57e0  ..........0_..,.
	defb 030h,01fh,030h,05fh,00ch,01fh,02ch,01eh,02ch,01eh,050h,05eh,011h,01fh,02fh,01bh	; 57f0  0.0_..,.,.P^../.
	defb 02fh,023h,04fh,02fh,031h,02fh,02fh,02fh,02fh,02fh,031h,05fh,00ch,01fh,04ch,01eh	; 5800  /#O/1/////1_..L.
	defb 04ch,01fh,02ch,05bh,010h,023h,02ch,01bh,030h,022h,02ch,05fh,011h,01fh,02fh,01eh	; 5810  L.,[.#,.0",_../.
	defb 031h,01fh,031h,02fh,011h,02fh,00fh,02fh,02fh,02fh,031h,05fh,010h,01bh,02ch,022h	; 5820  1.1/././//1_..,"
	defb 030h,01fh,030h,05fh,00ch,01bh,02ch,022h,04ch,01eh,050h,05eh,011h,01fh,02fh,01fh	; 5830  0.0_..,"L.P^../.
	defb 02fh,01fh,04fh,02fh,031h,02fh,02fh,02fh,02fh,02fh,031h,05fh,00ch,01bh,04ch,022h	; 5840  /.O/1/////1_..L"
	defb 02ch,01fh,02ch,05fh,010h,01fh,02ch,01bh,030h,022h,02ch,05fh,011h,01fh,02fh,01eh	; 5850  ,.,_..,.0",_../.
	defb 031h,01fh,031h,02fh,011h,02fh,00fh,02fh,02fh,02fh,031h,05fh,014h,01fh,034h,01fh	; 5860  1.1/././//1_..4.
	defb 034h,01fh,05bh,05fh,014h,01fh,03bh,01fh,03bh,01fh,05bh,05fh,015h,01eh,035h,01fh	; 5870  4.[_......[_..5.
	defb 05ah,01eh,03ah,02bh,035h,033h,035h,02fh,035h,02fh,035h,05fh,013h,01fh,058h,01fh	; 5880  Z.:+535/5/5_..X.
	defb 038h,01fh,058h,05fh,013h,01fh,038h,01fh,038h,01eh,058h,05fh,01dh,01fh,056h,01eh	; 5890  8.X_..8.8.X_..V.
	defb 03dh,01fh,056h,02fh,036h,02fh,036h,02fh,036h,02fh,036h,0f2h,0f9h,030h,05eh,0ech	; 58a0  =.V/6/6/6/6..0^.
	defb 02eh,0eah,02eh,0e8h,02eh,0e6h,02eh,0e5h,02eh,0e6h,02eh,0e8h,0beh,0e9h,05eh,0e8h	; 58b0  ..............^.
	defb 05eh,0e4h,05eh,0e7h,02eh,0e6h,02eh,0e4h,01eh,0e2h,01eh,0e7h,01eh,0e9h,01eh,0e7h	; 58c0  ^.^.............
	defb 01eh,0e9h,01eh,0d0h,0efh,07dh,0efh,07dh,0f2h,0f5h,0f5h,0f2h,0f9h,030h,05fh,00ch	; 58d0  .....}.}.....0_.
	defb 01fh,030h,01eh,02ch,01eh,02ch,05bh,010h,022h,030h,01eh,010h,01eh,00ch,05fh,00fh	; 58e0  .0.,.,[."0...._.
	defb 01fh,031h,01eh,031h,01eh,031h,02fh,02fh,02eh,011h,02eh,011h,02fh,00fh,05eh,010h	; 58f0  .1.1.1//..../.^.
	defb 01fh,050h,01eh,030h,01eh,030h,05fh,00ch,01fh,030h,01eh,02ch,01eh,030h,05fh,00fh	; 5900  .P.0.0_..0.,.0_.
	defb 01eh,011h,01fh,02fh,01fh,04fh,02fh,02fh,02eh,011h,02eh,011h,02fh,00fh,05fh,00ch	; 5910  .../.O//..../._.
	defb 01bh,030h,022h,02ch,01eh,02ch,05fh,010h,01ah,030h,022h,010h,01eh,02ch,05fh,00fh	; 5920  .0",.,_..0"..,_.
	defb 01fh,031h,01eh,031h,01eh,031h,02fh,02fh,02eh,011h,02eh,011h,02fh,00fh,05eh,010h	; 5930  .1.1.1//..../.^.
	defb 01fh,050h,01eh,050h,01eh,030h,05fh,00ch,01bh,030h,022h,02ch,01eh,030h,05fh,00fh	; 5940  .P.P.0_..0",.0_.
	defb 01eh,011h,01fh,04fh,01fh,04fh,02fh,02fh,02eh,011h,02eh,011h,02fh,00fh,05fh,01bh	; 5950  ...O.O//..../._.
	defb 01bh,03bh,023h,03bh,01fh,034h,05fh,01bh,01fh,034h,01eh,034h,01fh,034h,05fh,01ah	; 5960  ..#..4_..4.4.4_.
	defb 01fh,05ah,01eh,055h,01eh,035h,02fh,03ah,02fh,01ah,02fh,03ah,02fh,03ah,05fh,018h	; 5970  .Z.U.5/:/./:/:_.
	defb 01eh,033h,01eh,053h,01eh,033h,05fh,018h,01eh,033h,01eh,033h,01eh,033h,05fh,016h	; 5980  .3.S.3_..3.3.3_.
	defb 01fh,05dh,01fh,036h,01eh,03dh,02fh,01dh,02bh,03dh,033h,03dh,02fh,01dh,0f9h,048h	; 5990  .].6.=/.+=3=/..H
	defb 05fh,0ech,02fh,0eah,02bh,0e8h,032h,0e6h,02fh,0e5h,02fh,0e6h,02fh,0e8h,0bfh,0e9h	; 59a0  _./.+.2./././...
	defb 05fh,0e8h,05eh,0e4h,05fh,0e7h,02fh,0e6h,02eh,0e4h,01fh,0e2h,01fh,0e7h,01fh,0e9h	; 59b0  _.^._./.........
	defb 01fh,0e7h,01fh,0e9h,01fh,0d0h,0efh,07fh,0efh,07fh,0f2h,0f9h,024h,008h,08dh,008h	; 59c0  ............$...
	defb 08dh,008h,08dh,008h,08dh,008h,08dh,008h,08dh,008h,08dh,008h,08dh,009h,08dh,008h	; 59d0  ................
	defb 08dh,008h,08dh,009h,08dh,009h,08dh,009h,08dh,009h,08dh,009h,08dh,009h,08dh,009h	; 59e0  ................
	defb 08dh,009h,08dh,005h,0adh,00eh,0adh,009h,08dh,00ah,08dh,006h,0adh,00eh,0adh,00ah	; 59f0  ................
	defb 08dh,00ah,08dh,00ah,08dh,00ah,08dh,00ah,08dh,00bh,08dh,00bh,08dh,0f2h,0f9h,024h	; 5a00  ...............$
	defb 014h,08dh,014h,08dh,014h,08dh,014h,08dh,015h,08dh,014h,08dh,015h,08dh,015h,08dh	; 5a10  ................
	defb 015h,08dh,011h,08dh,01ah,0adh,012h,08dh,01ah,0adh,016h,08dh,016h,08dh,017h,08dh	; 5a20  ................
	defb 0f2h,0c2h,0f9h,024h,014h,08dh,014h,08dh,014h,08dh,014h,08dh,014h,08dh,015h,08dh	; 5a30  ...$............
	defb 015h,08dh,015h,08dh,015h,08dh,015h,0adh,015h,08dh,016h,0adh,016h,08dh,016h,08dh	; 5a40  ................
	defb 016h,08dh,00bh,08dh,0f2h,0f9h,024h,05fh,00dh,00fh,06dh,00ah,06dh,012h,06dh,001h	; 5a50  ......$_..m.m.m.
	defb 08dh,012h,06dh,0c0h,012h,06dh,0c0h,05fh,00dh,013h,08dh,00ah,06dh,00eh,06dh,00ah	; 5a60  ..m..m._....m.m.
	defb 06dh,00ah,0adh,011h,06dh,001h,0edh,05fh,02dh,013h,08dh,009h,06dh,00eh,06dh,00ah	; 5a70  m...m.._-...m.m.
	defb 04dh,00ah,08dh,015h,04dh,02fh,02dh,02fh,02dh,02fh,02dh,02bh,04dh,05fh,00dh,00fh	; 5a80  M...M/-/-/-+M_..
	defb 06dh,00ah,06dh,012h,06dh,001h,08dh,012h,06dh,0c0h,012h,04dh,0c0h,05fh,00dh,013h	; 5a90  m.m.m...m..M._..
	defb 06dh,00ah,06dh,00eh,06dh,00ah,06dh,00ah,08dh,011h,06dh,001h,0edh,05fh,02dh,013h	; 5aa0  m.m.m.m...m.._-.
	defb 08dh,009h,06dh,00eh,06dh,00ah,04dh,00ah,08dh,015h,04dh,02fh,02dh,02fh,02dh,02fh	; 5ab0  ..m.m.M...M/-/-/
	defb 02dh,02bh,04dh,05fh,00dh,00fh,06dh,00ah,06dh,012h,06dh,001h,08dh,012h,06dh,0c0h	; 5ac0  -+M_..m.m.m...m.
	defb 012h,04dh,0c0h,05fh,00dh,013h,06dh,00ah,06dh,00eh,06dh,00ah,06dh,00ah,0adh,011h	; 5ad0  .M._..m.m.m.m...
	defb 06dh,001h,0edh,05fh,02dh,013h,08dh,009h,06dh,00eh,06dh,00ah,04dh,00ah,08dh,015h	; 5ae0  m.._-...m.m.M...
	defb 04dh,02fh,02dh,02fh,02dh,02fh,02dh,02bh,04dh,05fh,00dh,00fh,06dh,00ah,06dh,012h	; 5af0  M/-/-/-+M_..m.m.
	defb 06dh,001h,08dh,012h,06dh,0c0h,012h,04dh,0c0h,05fh,00dh,013h,06dh,00ah,06dh,00eh	; 5b00  m...m..M._..m.m.
	defb 06dh,00ah,06dh,00ah,0adh,011h,06dh,001h,0edh,05fh,02dh,013h,08dh,009h,06dh,00eh	; 5b10  m.m...m.._-...m.
	defb 06dh,00ah,06dh,00ah,08dh,015h,04dh,02fh,02dh,02fh,02dh,02fh,02dh,02bh,04dh,05fh	; 5b20  m.m...M/-/-/-+M_
	defb 00dh,00fh,06dh,00ah,06dh,012h,06dh,001h,08dh,012h,06dh,0c0h,012h,04dh,0c0h,05fh	; 5b30  ..m.m.m...m..M._
	defb 00dh,013h,06dh,00ah,06dh,00eh,06dh,00ah,06dh,00ah,08dh,011h,06dh,001h,0edh,05fh	; 5b40  ..m.m.m.m...m.._
	defb 02dh,013h,08dh,009h,06dh,00eh,06dh,00ah,06dh,00ah,08dh,015h,04dh,02fh,02dh,02fh	; 5b50  -...m.m.m...M/-/
	defb 02dh,02fh,02dh,02bh,04dh,05fh,00dh,00fh,06dh,00ah,06dh,012h,06dh,001h,08dh,012h	; 5b60  -/-+M_..m.m.m...
	defb 06dh,0c0h,012h,06dh,0c0h,05fh,00dh,013h,06dh,00ah,06dh,00eh,06dh,00ah,06dh,00ah	; 5b70  m..m._..m.m.m.m.
	defb 08dh,011h,06dh,001h,0edh,05fh,02dh,013h,08dh,009h,06dh,00eh,06dh,00ah,04dh,00ah	; 5b80  ..m.._-...m.m.M.
	defb 08dh,015h,04dh,02fh,02dh,02fh,02dh,02fh,02dh,02bh,04dh,0efh,06fh,0bfh,0edh,0bfh	; 5b90  ..M/-/-/-+M.o...
	defb 04dh,0f5h,0efh,06fh,0bfh,08dh,0f2h,0f5h,0f5h,0f2h,0f9h,030h,08eh,0ech,02eh,0e7h	; 5ba0  M..o.......0....
	defb 0beh,0f0h,05eh,0efh,05eh,0ech,02eh,0e8h,02eh,0eah,02eh,0c8h,02eh,0eah,08eh,0ech	; 5bb0  ..^.^...........
	defb 02eh,0e7h,0beh,0f0h,05eh,0e8h,05eh,0eah,02eh,0ech,02eh,0eeh,02eh,0efh,02eh,0f1h	; 5bc0  ....^.^.........
	defb 08eh,0ech,02eh,0e7h,0beh,0f0h,05eh,0efh,05eh,0ech,02eh,0e8h,02eh,0eah,02eh,0c8h	; 5bd0  ......^.^.......
	defb 02eh,0eah,08ah,0ech,032h,0e7h,0beh,0f0h,05eh,0e8h,05eh,0eah,02eh,0ech,02eh,0eeh	; 5be0  ....2...^.^.....
	defb 02ah,0efh,032h,0f1h,05eh,0f8h,02eh,0f6h,02eh,0f4h,02eh,0f2h,02eh,0f1h,02eh,0f2h	; 5bf0  *.2.^...........
	defb 02eh,0f4h,0beh,0f5h,05eh,0f4h,05eh,0f0h,05eh,0f3h,02eh,0f2h,02eh,0f0h,01eh,0eeh	; 5c00  ....^.^.^.......
	defb 01eh,0f3h,01eh,0f5h,01eh,0f3h,01eh,0f5h,01eh,0dch,0efh,0ddh,0beh,0fbh,0efh,0a3h	; 5c10  ................
	defb 0bdh,0f4h,0efh,0abh,0bdh,0d5h,0efh,09dh,0beh,0d3h,0efh,0b5h,0efh,0b5h,0f2h,0f5h	; 5c20  ................
	defb 0f5h,0f2h,0f9h,048h,063h,00ch,01fh,06ch,01fh,047h,01eh,04ch,05eh,027h,01fh,06ch	; 5c30  ...Hc..l.G.L^'.l
	defb 01bh,047h,01fh,06ch,05fh,007h,023h,04ch,01ah,047h,01fh,06ch,01fh,067h,023h,04eh	; 5c40  .G.l_.#L.G.l.g#N
	defb 01eh,04eh,01fh,06eh,01bh,04ah,01fh,06eh,063h,00ch,01fh,06ch,01fh,047h,01eh,04ch	; 5c50  .N.n.J.nc..l.G.L
	defb 05eh,027h,01fh,06ch,01bh,047h,01fh,06ch,05fh,007h,023h,04ch,01ah,047h,01fh,06ch	; 5c60  ^'.l.G.l_.#L.G.l
	defb 01fh,067h,023h,04eh,01eh,04eh,01fh,04eh,01bh,04ah,01fh,06eh,063h,00ch,01fh,06ch	; 5c70  .g#N.N.N.J.nc..l
	defb 01fh,047h,01eh,04ch,05ah,027h,023h,06ch,01bh,067h,01fh,06ch,05fh,007h,01fh,04ch	; 5c80  .G.LZ'#l.g.l_..L
	defb 01eh,047h,01fh,06ch,01fh,067h,023h,04eh,01eh,04eh,01bh,06eh,01fh,04ah,01fh,06eh	; 5c90  .G.l.g#N.N.n.J.n
	defb 063h,00ch,01fh,06ch,01fh,047h,01eh,04ch,05ah,027h,01fh,06ch,01fh,067h,01fh,06ch	; 5ca0  c..l.G.LZ'.l.g.l
	defb 05fh,007h,023h,04ch,01ah,047h,01fh,06ch,01fh,067h,023h,04eh,01eh,04eh,01bh,06eh	; 5cb0  _.#L.G.l.g#N.N.n
	defb 01fh,06ah,01fh,06eh,007h,0eeh,0beh,00ah,0d7h,0d5h,0beh,04ah,0f5h,0efh,055h,0beh	; 5cc0  .j.n.......J..U.
	defb 0aah,0efh,055h,0beh,0eah,0beh,00ah,0f5h,0beh,04ah,0f5h,0efh,055h,0beh,0aah,0efh	; 5cd0  ..U......J..U...
	defb 055h,0efh,055h,0f2h,0f5h,0f5h,0f2h,0c5h,0f9h,03ch,063h,011h,01fh,051h,01eh,050h	; 5ce0  U.U......<c..Q.P
	defb 01fh,051h,05eh,010h,01fh,051h,01ah,050h,006h,0f1h,016h,011h,05eh,010h,023h,051h	; 5cf0  .Q^..Q.P....^.#Q
	defb 01ah,050h,01fh,051h,01dh,050h,023h,051h,01eh,051h,01fh,051h,01bh,04fh,007h,0f1h	; 5d00  .P.Q.P#Q.Q.Q.O..
	defb 017h,011h,063h,011h,01fh,051h,01eh,050h,01fh,051h,05eh,010h,01bh,051h,01eh,050h	; 5d10  ..c..Q.P.Q^..Q.P
	defb 006h,0f1h,016h,011h,05eh,010h,023h,051h,01ah,050h,01fh,051h,01dh,050h,023h,051h	; 5d20  ....^.#Q.P.Q.P#Q
	defb 01eh,051h,01fh,051h,01bh,04fh,007h,0f1h,017h,011h,063h,011h,01fh,051h,01eh,050h	; 5d30  .Q.Q.O....c..Q.P
	defb 01fh,051h,05eh,010h,01fh,051h,01ah,050h,006h,0f1h,016h,011h,05eh,010h,023h,051h	; 5d40  .Q^..Q.P....^.#Q
	defb 01ah,050h,01fh,051h,01dh,050h,023h,051h,01eh,051h,01fh,051h,01bh,04fh,007h,0f1h	; 5d50  .P.Q.P#Q.Q.Q.O..
	defb 017h,011h,063h,011h,01fh,051h,01eh,050h,01fh,051h,05eh,010h,01fh,051h,01ah,050h	; 5d60  ..c..Q.P.Q^..Q.P
	defb 006h,0f1h,016h,011h,0beh,0f1h,05fh,0f3h,047h,0f4h,017h,0f4h,05fh,0f8h,02fh,0f6h	; 5d70  ......_.G..._./.
	defb 02fh,0f4h,02eh,0f2h,02fh,0f1h,02fh,0f2h,017h,0f4h,017h,0f4h,0bfh,0f5h,05fh,0f4h	; 5d80  /..././......._.
	defb 046h,0f0h,016h,0d0h,05fh,0f3h,02fh,0f2h,02ah,0f0h,023h,0eeh,01fh,0f3h,01fh,0f5h	; 5d90  F..._./.*.#.....
	defb 01fh,0f3h,01fh,0f5h,007h,0fch,017h,0bch,0efh,0dfh,0a7h,0fbh,017h,09bh,0efh,07dh	; 5da0  ...............}
	defb 0a6h,0efh,0c5h,0efh,075h,0a6h,0eeh,016h,0eeh,0efh,065h,0a6h,0ech,016h,0ech,0efh	; 5db0  ....u.....e.....
	defb 08dh,0ech,08dh,0f2h	; 5dc0

; ----------------------------------------------------------------------
; DATOS hueco_p05: Ceros hasta el final de la pagina
;   0x5dc4..0x6000  (572 bytes)
DATA_hueco_p05:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5dc4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5dd4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5de4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5df4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e04  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e14  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e24  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e34  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e44  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e54  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e64  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e74  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e84  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e94  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5ea4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5eb4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5ec4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5ed4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5ee4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5ef4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f04  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f14  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f24  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f34  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f44  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f54  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f64  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f74  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f84  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5f94  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fa4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fb4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fc4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fd4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fe4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5ff4  ............
