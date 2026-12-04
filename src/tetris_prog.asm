; ==========================================================================
; TETRIS - BPS (1988) - MSX2 - MegaROM de 128 KB (ASCII 8 KB) - prog
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ======================================================================
; CODIGO 0x8000..0x8054  (84 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Puesta en marcha: la maquina, los graficos fijos, la musica; luego el juego (main, BD3C) =====
; ----------------------------------------------------------------------
inicio:		; Puesta en marcha (el arranque salta aqui): VDP, ganchos, paleta, teclado, letras y musica; acaba en main (BD3C)
	di			;8000
	ld sp,0f370h		;8001   ; la pila bajo las variables de la BIOS
	call prepara_vdp		;8004   ; puertos del VDP y registros de partida
	call pantalla_off		;8007   ; pantalla apagada
	call interrupcion_off		;800a   ; interrupciones del VDP apagadas
	xor a			;800d
	call borra_pagina0		;800e   ; borra la VRAM (HMMV de toda la pagina 0)
	di			;8011
	xor a			;8012
	ld bc,(08947h)		;8013   ; R#7 = 0: el borde negro
	out (c),a		;8017
	ld a,087h		;8019
	out (c),a		;801b
	call tecla_alguna		;801d   ; una tecla pulsada al arrancar? (L = 1 si si)
	ld a,l			;8020
	ld (0897dh),a		;8021   ; se guarda: main la pasa a D3FA
	ld a,006h		;8024   ; pagina 6 de la ROM en 0x6000
	ld (06800h),a		;8026
	ld de,06000h		;8029   ; descomprime el letrero de BPS (p06:6000, 1 bit) a 0xE000
	ld hl,0e000h		;802c
	call descomprime		;802f   ; descomprime: Descomprime de HL a DE (orden
	call letrero_a_vram		;8032   ; y lo pinta en la VRAM (0x3C20)
	call pantalla_on		;8035   ; pantalla encendida
	di			;8038
	ld a,054h		;8039   ; 'T' (0x54) de 7 x 8 en la pantalla (X 0xD8, Y 0x85)
	ld bc,00007h		;803b
	ld d,0d8h		;803e
	ld e,085h		;8040
	call pinta_letra		;8042   ; pinta_letra: Pinta la letra A (codigo ASCII) en X = D, Y = E con el color B
	ld a,04dh		;8045   ; 'M' (0x4D): la marca registrada TM junto al logotipo
	ld bc,00007h		;8047
	ld d,0e0h		;804a
	ld e,085h		;804c
	call pinta_letra		;804e   ; pinta_letra: Pinta la letra A (codigo ASCII) en X = D, Y = E con el color B
	jp sigue_inicio		;8051   ; sigue_inicio: Interrupcion propia, la RAM en la pagina 0 con el motor de musica, y a main (BD3

; ----------------------------------------------------------------------
; DATOS pinta_letra_args: Color y posicion de la letra que se pinta
;   (prog:809A)
;   0x8054..0x805a  (6 bytes)
DATA_pinta_letra_args:
	defb 000h,000h,000h,000h,000h,000h	; 8054

; ----------------------------------------------------------------------
; DATOS pinta_letra_buffer: La letra expandida a 4 bits por punto (8 x 8 = 32
;   bytes, y sobra) antes de mandarla al VDP
;   0x805a..0x809a  (64 bytes)
DATA_pinta_letra_buffer:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 805a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 806a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 807a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 808a  ................

; ======================================================================
; CODIGO 0x809a..0x811f  (133 bytes)
; ======================================================================


pinta_letra:		; Pinta la letra A (codigo ASCII) en X = D, Y = E con el color B: su dibujo (16 x 8 puntos) desde las letras de p06 (palabra en 6202) a 0x805A y de alli a la pantalla (HMMC)
	ld (08054h),bc		;809a   ; 0x8054 argumento de pinta_letra
	ld (08056h),de		;809e   ; 0x8056 argumento de pinta_letra
	sub 020h		;80a2   ; la fuente empieza en el espacio (0x20)
	add a,a			;80a4
	add a,a			;80a5
	ld h,000h		;80a6
	ld l,a			;80a8
	add hl,hl			;80a9
	add hl,hl			;80aa
	push hl			;80ab
	ld hl,06202h		;80ac   ; la direccion de la fuente: palabra de p06:6202
	ld e,(hl)			;80af   ; DE = la palabra de (HL)
	inc hl			;80b0
	ld d,(hl)			;80b1
	pop hl			;80b2
	add hl,de			;80b3
	ld a,(08054h)		;80b4   ; el color en las dos mitades del byte
	add a,a			;80b7
	add a,a			;80b8
	add a,a			;80b9
	add a,a			;80ba
	ld (08055h),a		;80bb   ; 0x8055 variable de pinta_letra
	ld de,(08054h)		;80be   ; 0x8054 argumento de pinta_letra
	ld b,h			;80c2
	ld c,l			;80c3
	ld hl,0805ah		;80c4
	ld a,010h		;80c7
	call expande		;80c9   ; expande los 8 bytes de 1 bit a 4 bits por punto (0x805A)
	ld de,(08056h)		;80cc   ; 0x8056 argumento de pinta_letra
	ld b,008h		;80d0
	ld c,008h		;80d2
	ld hl,0805ah		;80d4
	call hmmc		;80d7   ; y los manda a la pantalla (8 bytes x 8 filas)
	ret			;80da
descomprime:		; Descomprime de HL a DE (orden: ex de,hl): cada byte de la fuente, 7 bits de cuenta y 1 de valor: B bits iguales que se juntan en bytes (C es la mascara que corre). Acaba en un 0
	ex de,hl			;80db
	ld c,080h		;80dc
	ex af,af'			;80de
	xor a			;80df
	ex af,af'			;80e0
L_80E1:
	ld a,(hl)			;80e1   ; el byte de control
	inc hl			;80e2
	or a			;80e3
	ret z			;80e4   ; 0: fin
	srl a		;80e5   ; bit 0 = el valor; los 7 de arriba, cuantos bits
	jr nc,L_80EF		;80e7
	call descomprime_unos		;80e9   ; unos
	jp L_80E1		;80ec
L_80EF:
	call descomprime_ceros		;80ef   ; ceros
	jp L_80E1		;80f2
descomprime_unos:		; Pone B bits a 1 en el byte que se va haciendo (A'); al llenar 8 lo guarda en DE
	ld b,a			;80f5
	ex af,af'			;80f6
L_80F7:
	or c			;80f7
	rrc c		;80f8
	jr c,L_8100		;80fa
L_80FC:
	djnz L_80F7		;80fc
	ex af,af'			;80fe
	ret			;80ff
L_8100:
	ld (de),a			;8100
	inc de			;8101
	xor a			;8102
	jp L_80FC		;8103
descomprime_ceros:		; Pone B bits a 0 en el byte que se va haciendo (A'); al llenar 8 lo guarda en DE
	ld b,a			;8106
	ex af,af'			;8107
L_8108:
	rrc c		;8108
	jr c,L_8110		;810a
L_810C:
	djnz L_8108		;810c
	ex af,af'			;810e
	ret			;810f
L_8110:
	ld (de),a			;8110
	inc de			;8111
	xor a			;8112
	jp L_810C		;8113
letrero_a_vram:		; El letrero de BPS descomprimido (0xE000) a la VRAM 0x3C20 con el color 0x11
	ld a,011h		;8116
	ld de,03c20h		;8118
	call dibujo1bit_a_vram		;811b
	ret			;811e

; ----------------------------------------------------------------------
; DATOS dibujo1bit_vars: Colores, cuentas y punteros de prog:812B
;   0x811f..0x812b  (12 bytes)
DATA_dibujo1bit_vars:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 811f  ............

; ======================================================================
; CODIGO 0x812b..0x81d8  (173 bytes)
; ======================================================================


dibujo1bit_a_vram:		; Pasa un dibujo de 1 bit (0xE000, 384 x 80) a la VRAM en DE, a 4 bits por punto con los colores de A (los bits a 1 con el nibble alto en el punto izquierdo y el bajo en el derecho): 0x50 filas de 0x30 grupos de 4 bytes
	ld b,a			;812b
	and 00fh		;812c
	ld (0811fh),a		;812e   ; 0x811F variable de dibujo1bit_a_vram
	ld a,b			;8131
	and 0f0h		;8132
	ld (08120h),a		;8134   ; 0x8120 variable de dibujo1bit_a_vram
	ld hl,0e000h		;8137
	ld (08125h),hl		;813a   ; 0x8125 argumento de dibujo1bit_a_vram
	ld (08123h),de		;813d   ; 0x8123 argumento de dibujo1bit_a_vram
	ld a,050h		;8141   ; 0x50 filas
	ld (08122h),a		;8143   ; 0x8122 variable de dibujo1bit_a_vram
L_8146:
	ld a,030h		;8146   ; de 0x30 grupos
	ld (08121h),a		;8148   ; 0x8121 variable de dibujo1bit_a_vram
L_814B:
	ld hl,(08125h)		;814b   ; 0x8125 argumento de dibujo1bit_a_vram
	ld c,(hl)			;814e
	inc hl			;814f
	ld (08125h),hl		;8150   ; 0x8125 argumento de dibujo1bit_a_vram
	ld a,(08120h)		;8153   ; 0x8120 variable de dibujo1bit_a_vram
	ld d,a			;8156
	ld a,(0811fh)		;8157   ; 0x811F variable de dibujo1bit_a_vram
	ld e,a			;815a
	ld hl,08127h		;815b
	call expande_byte		;815e   ; 1 byte de la fuente -> 4 bytes de pantalla
	ld hl,(08123h)		;8161   ; 0x8123 argumento de dibujo1bit_a_vram
	ld a,040h		;8164
	call vram_escribe_dir		;8166   ; direccion de VRAM para escribir
	ld bc,(08945h)		;8169   ; 0x8945 variable de dibujo1bit_a_vram, imagen_eleccion, imagen_final_ronda
	ld hl,08127h		;816d
	di			;8170
	outi		;8171   ; los 4 bytes al VDP
	outi		;8173
	outi		;8175
	outi		;8177
	ld hl,(08123h)		;8179   ; 0x8123 argumento de dibujo1bit_a_vram
	ld de,00004h		;817c
	add hl,de			;817f
	ld (08123h),hl		;8180   ; 0x8123 argumento de dibujo1bit_a_vram
	ld a,(08121h)		;8183   ; 0x8121 variable de dibujo1bit_a_vram
	dec a			;8186
	ld (08121h),a		;8187   ; 0x8121 variable de dibujo1bit_a_vram
	jp nz,L_814B		;818a
	ld hl,(08123h)		;818d   ; 0x8123 argumento de dibujo1bit_a_vram
	ld de,00040h		;8190   ; la fila siguiente: 0x40 bytes mas abajo (en SCREEN 7 cada linea son 256)
	add hl,de			;8193
	ld (08123h),hl		;8194   ; 0x8123 argumento de dibujo1bit_a_vram
	ld a,(08122h)		;8197   ; 0x8122 variable de dibujo1bit_a_vram
	dec a			;819a
	ld (08122h),a		;819b   ; 0x8122 variable de dibujo1bit_a_vram
	jp nz,L_8146		;819e
	ret			;81a1
sigue_inicio:		; Interrupcion propia, la RAM en la pagina 0 con el motor de musica, y a main (BD3C)
	di			;81a2
	ld a,002h		;81a3   ; la ranura 2 de la cadena de la interrupcion: 931C (cuenta cuadros)
	ld hl,0931ch		;81a5
	call cadena_pon		;81a8   ; cadena_pon: Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion
	call interrupcion_on		;81ab   ; interrupcion_on: El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1
	ld a,006h		;81ae   ; pagina 6 en 0x6000 (los indices de la fuente)
	ld (06800h),a		;81b0
	call bloques_a_vram		;81b3   ; los dibujos de las piezas (bloques) a la VRAM
	call fuente_a_vram2		;81b6   ; y los del marco
	ld a,003h		;81b9   ; pagina 3 en 0x4000: el motor de musica de Goblin Sound
	ld (06000h),a		;81bb
	ld hl,04000h		;81be   ; copiado entero (8 KB) a 0x1000 (la RAM de la pagina 0, puesta por 88EB)
	ld de,01000h		;81c1
	ld bc,02000h		;81c4
	ldir		;81c7
	call musica_inicia		;81c9   ; enciende el motor y lo cuelga de la interrupcion
	ld a,(0897dh)		;81cc   ; la tecla pulsada al arrancar (8021)
	ld l,a			;81cf
	ld h,000h		;81d0
	ld (0d3fah),hl		;81d2   ; 0xD3FA tecla al arrancar
	jp main		;81d5   ; main

; ----------------------------------------------------------------------
; DATOS paleta: Paleta de partida: 16 colores, 2 bytes cada uno (0RRR0BBB,
;   00000GGG) para el puerto 0x9A
;   0x81d8..0x81f8  (32 bytes)
DATA_paleta:
	defb 000h,000h,016h,001h,061h,001h,065h,002h,011h,006h,027h,006h,061h,006h,066h,006h	; 81d8  ....a.e...'.a.f.
	defb 061h,006h,027h,003h,051h,001h,073h,003h,061h,006h,011h,004h,055h,005h,027h,003h	; 81e8  a.'.Q.s.a...U.'.

; ======================================================================
; CODIGO 0x81f8..0x8372  (378 bytes)
; ======================================================================


prepara_vdp:		; Puertos del VDP (de 0x0006/0x0007 de la BIOS, aunque al final los pone fijos a 0x98), ranuras, cadena de la interrupcion vacia, gancho en 0x0038 y H.TIMI, y registros: SCREEN 7 (G6, 512 x 212, 16 colores)
	di			;81f8
	ld a,(00006h)		;81f9
	ld a,098h		;81fc   ; (el valor de la BIOS se lee y se pisa: 0x98 siempre)
	ld hl,00000h		;81fe
	ld (08941h),hl		;8201   ; 0x8941 argumento de prepara_vdp
	ld (08943h),hl		;8204   ; 0x8943 argumento de prepara_vdp
	ld (08941h),a		;8207   ; 0x98 lectura de VRAM, 0x99 estado
	inc a			;820a
	ld (08943h),a		;820b   ; 0x8943 argumento de prepara_vdp
	ld a,(00007h)		;820e
	ld a,098h		;8211
	ld hl,00000h		;8213
	ld (08945h),hl		;8216   ; 0x8945 variable de dibujo1bit_a_vram, imagen_eleccion, imagen_final_ronda
	ld (08947h),hl		;8219   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	ld (08949h),hl		;821c   ; 0x8949 variable de pon_color, pon_paleta, prepara_vdp
	ld (0894bh),hl		;821f   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	ld (08945h),a		;8222   ; 0x98 dato, 0x99 registros, 0x9A paleta, 0x9B indirectos
	inc a			;8225
	ld (08947h),a		;8226   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	inc a			;8229
	ld (08949h),a		;822a   ; 0x8949 variable de pon_color, pon_paleta, prepara_vdp
	inc a			;822d
	ld (0894bh),a		;822e   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	call ranuras_lee		;8231   ; las ranuras de la RAM y de la BIOS
	call pagina0_bios		;8234   ; la BIOS en la pagina 0
	di			;8237
	xor a			;8238
	ld (0896dh),a		;8239   ; 0x896D variable de hmmm, hmmv, prepara_vdp
	ld (08973h),a		;823c   ; 0x8973 variable de prepara_vdp
	call cadena_quita		;823f   ; las cuatro ranuras de la cadena de la interrupcion, vacias
	ld a,001h		;8242
	call cadena_quita		;8244   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,002h		;8247
	call cadena_quita		;8249   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,003h		;824c
	call cadena_quita		;824e   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,0c9h		;8251   ; ret al final de la cadena (8961)
	ld (08961h),a		;8253   ; 0x8961 variable de prepara_vdp
	ld a,0c3h		;8256   ; jp 8324 en 0x0038 (vale cuando la RAM esta en la pagina 0) y en H.TIMI
	ld (00038h),a		;8258
	ld (0fd9fh),a		;825b   ; 0xFD9F variable de interrupcion_on, prepara_vdp
	ld hl,interrupcion		;825e
	ld (00039h),hl		;8261
	ld (0fda0h),hl		;8264   ; 0xFDA0 argumento de interrupcion_on
	ld a,00ah		;8267   ; R#0 = 0x0A: G6 (SCREEN 7)
	ld bc,(08947h)		;8269   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;826d
	ld (0f3dfh),a		;826f   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;8272
	out (c),a		;8274
	ld a,000h		;8276   ; R#1 = 0x00: pantalla apagada
	out (c),a		;8278
	ld (0f3e0h),a		;827a   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;827d
	out (c),a		;827f
	ld a,01fh		;8281   ; R#2 = 0x1F: la pagina 0
	out (c),a		;8283
	ld (0f3e1h),a		;8285   ; 0xF3E1 variable de prepara_vdp
	ld a,082h		;8288
	out (c),a		;828a
	xor a			;828c   ; R#7 = 0: el borde
	ld (0f3e6h),a		;828d   ; 0xF3E6 variable de prepara_vdp
	out (c),a		;8290
	ld a,087h		;8292
	out (c),a		;8294
	ld a,080h		;8296   ; R#9 = 0x80: 212 lineas, 60 Hz
	ld (0ffe8h),a		;8298   ; 0xFFE8 variable de prepara_vdp
	out (c),a		;829b
	ld a,089h		;829d
	out (c),a		;829f
	ld a,064h		;82a1   ; R#19 = 0x64: la linea de la interrupcion (sin usar: IE1 apagado)
	out (c),a		;82a3
	ld a,093h		;82a5
	out (c),a		;82a7
	ld a,03bh		;82a9   ; R#21 = 0x3B
	out (c),a		;82ab
	ld a,095h		;82ad
	out (c),a		;82af
	ld a,005h		;82b1   ; R#22 = 0x05
	out (c),a		;82b3
	ld a,096h		;82b5
	out (c),a		;82b7
pon_paleta:		; R#8 = 0x2A (VRAM de 64 KB, sprites apagados) y la paleta de partida (81D8)
	di			;82b9
	ld bc,(08947h)		;82ba   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	ld a,02ah		;82be
	out (c),a		;82c0
	ld (0ffe7h),a		;82c2   ; 0xFFE7 variable de pon_paleta
	ld a,088h		;82c5
	out (c),a		;82c7
	xor a			;82c9
	out (c),a		;82ca
	ld a,090h		;82cc
	out (c),a		;82ce
	ld hl,081d8h		;82d0
	ld bc,(08949h)		;82d3   ; los 16 colores por el puerto 0x9A
	ld b,010h		;82d7
L_82D9:
	ld a,(hl)			;82d9   ; rojo y azul
	out (c),a		;82da
	inc hl			;82dc
	ld a,(hl)			;82dd   ; verde
	out (c),a		;82de
	inc hl			;82e0
	djnz L_82D9		;82e1
	ret			;82e3
pon_screen7:		; R#0 = 0x0A (G6, SCREEN 7), pantalla encendida y la interrupcion (SIN LLAMAR)
	di			;82e4
	ld a,00ah		;82e5
	ld bc,(08947h)		;82e7   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;82eb
	ld (0f3dfh),a		;82ed   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;82f0
	out (c),a		;82f2
	ld a,000h		;82f4
	out (c),a		;82f6
	ld (0f3e0h),a		;82f8   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;82fb
	out (c),a		;82fd
	call interrupcion_on		;82ff   ; interrupcion_on: El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1
	ei			;8302
	ret			;8303
pon_screen8:		; R#0 = 0x0E (G7, SCREEN 8), pantalla encendida y la interrupcion (SIN LLAMAR)
	di			;8304
	ld a,00eh		;8305
	ld bc,(08947h)		;8307   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;830b
	ld (0f3dfh),a		;830d   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;8310
	out (c),a		;8312
	ld a,000h		;8314
	out (c),a		;8316
	ld (0f3e0h),a		;8318   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;831b
	out (c),a		;831d
	call interrupcion_on		;831f   ; interrupcion_on: El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1
	ei			;8322
	ret			;8323

; ----------------------------------------------------------------------
; ===== La interrupcion: 0x0038 (la RAM en la pagina 0) y H.TIMI saltan aqui =====
; ----------------------------------------------------------------------
interrupcion:		; Lee S#0 (o S#15 si hay otro puesto), corre la cadena de 8951 (hasta cuatro rutinas) y cuenta 0..16
	push af			;8324
	push bc			;8325
	push de			;8326
	push hl			;8327
	ld a,(0ffeeh)		;8328   ; R#15 que hay puesto (FFEE)
	or a			;832b
	jp z,L_834F		;832c   ; 0: lee S#0 directamente
	ld h,a			;832f
	xor a			;8330
	ld bc,(08947h)		;8331   ; si no, pasa a S#0, lo lee y deja R#15 como estaba
	out (c),a		;8335
	ld a,08fh		;8337
	out (c),a		;8339
	ld l,c			;833b
	ld bc,(08943h)		;833c   ; 0x8943 argumento de prepara_vdp
	in a,(c)		;8340
	ld (0894dh),a		;8342   ; 0x894D variable de interrupcion
	ld c,l			;8345
	out (c),h		;8346
	ld a,08fh		;8348
	out (c),a		;834a
	jp L_8358		;834c
L_834F:
	ld bc,(08943h)		;834f   ; 0x8943 argumento de prepara_vdp
	in a,(c)		;8353
	ld (0894dh),a		;8355   ; 0x894D variable de interrupcion
L_8358:
	call L_8951		;8358   ; la cadena de la interrupcion: hasta cuatro `call` (8951)
	ld a,(08372h)		;835b   ; la cuenta de 0 a 16 de 8372
	inc a			;835e
	ld (08372h),a		;835f   ; 0x8372 variable de interrupcion
	cp 011h		;8362
	jp c,L_836B		;8364
	xor a			;8367
	ld (08372h),a		;8368   ; 0x8372 variable de interrupcion
L_836B:
	pop hl			;836b
	pop de			;836c
	pop bc			;836d
	pop af			;836e
	ei			;836f
	reti		;8370   ; la salida: la de un gancho de la BIOS no vuelve a la BIOS

; ----------------------------------------------------------------------
; DATOS cuenta_17: Cuenta de 0 a 16 que la interrupcion pasa cada cuadro
;   0x8372..0x8373  (1 bytes)
DATA_cuenta_17:
	defb 001h	; 8372

; ======================================================================
; CODIGO 0x8373..0x8459  (230 bytes)
; ======================================================================


cadena_pon:		; Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion: `call HL / di` en 8951 + 4*A
	di			;8373   ; HL = 8951 + A * 4: la ranura
	push hl			;8374
	ld hl,08951h		;8375
	add a,a			;8378
	add a,a			;8379
	ld e,a			;837a
	ld d,000h		;837b
	add hl,de			;837d
	ld (hl),0cdh		;837e   ; `call`
	inc hl			;8380
	pop de			;8381
	ld (hl),e			;8382   ; la direccion
	inc hl			;8383
	ld (hl),d			;8384
	inc hl			;8385
	ld (hl),0f3h		;8386   ; `di` detras: la siguiente vuelve con las interrupciones cerradas
	ret			;8388
cadena_quita:		; Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	di			;8389
	push de			;838a
	push hl			;838b
	ld hl,08951h		;838c   ; HL = 8951 + A * 4
	add a,a			;838f
	add a,a			;8390
	ld e,a			;8391
	ld d,000h		;8392
	add hl,de			;8394
	xor a			;8395   ; cuatro ceros: cuatro nops
	ld (hl),a			;8396
	inc hl			;8397
	ld (hl),a			;8398
	inc hl			;8399
	ld (hl),a			;839a
	inc hl			;839b
	ld (hl),a			;839c
	pop hl			;839d
	pop de			;839e
	ret			;839f
interrupcion_on:		; El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1: la interrupcion de cuadro encendida; ei
	di			;83a0
	push af			;83a1
	push bc			;83a2
	ld a,0c3h		;83a3
	ld (00038h),a		;83a5
	ld (0fd9fh),a		;83a8   ; 0xFD9F variable de interrupcion_on, prepara_vdp
	ld bc,08324h		;83ab
	ld (00039h),bc		;83ae
	ld (0fda0h),bc		;83b2   ; 0xFDA0 argumento de interrupcion_on
	ld a,(0f3e0h)		;83b6   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	or 020h		;83b9
	ld bc,(08947h)		;83bb   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;83bf
	ld (0f3e0h),a		;83c1   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;83c4
	out (c),a		;83c6
	pop bc			;83c8
	pop af			;83c9
	ei			;83ca
	ret			;83cb
interrupcion_off:		; IE1 (R#0) e IE0 (R#1) apagados: ninguna interrupcion del VDP
	di			;83cc
	push af			;83cd
	push bc			;83ce
	ld a,(0f3dfh)		;83cf   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	and 0efh		;83d2
	ld bc,(08947h)		;83d4   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;83d8
	ld (0f3dfh),a		;83da   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;83dd
	out (c),a		;83df
	ld a,(0f3e0h)		;83e1   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	and 0dfh		;83e4
	ld bc,(08947h)		;83e6   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;83ea
	ld (0f3e0h),a		;83ec   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;83ef
	out (c),a		;83f1
	pop bc			;83f3
	pop af			;83f4
	ret			;83f5
pon_color:		; Color C (0x54 + n) de la paleta = la entrada A de la paleta de partida (81D8)  (SIN LLAMAR)
	push af			;83f6
	push bc			;83f7
	push de			;83f8
	push hl			;83f9
	add a,a			;83fa
	ld e,a			;83fb
	di			;83fc
	ld a,c			;83fd   ; el color: C - 0x54
	sub 054h		;83fe
	ld bc,(08947h)		;8400   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;8404   ; R#16 = el color de la paleta
	ld a,090h		;8406
	out (c),a		;8408
	ei			;840a
	ld d,000h		;840b
	ld hl,081d8h		;840d   ; la entrada A de la paleta de partida
	add hl,de			;8410
	ld bc,(08949h)		;8411   ; 0x8949 variable de pon_color, pon_paleta, prepara_vdp
	ld a,(hl)			;8415   ; rojo y azul
	out (c),a		;8416
	inc hl			;8418
	ld a,(hl)			;8419   ; verde
	out (c),a		;841a
	pop hl			;841c
	pop de			;841d
	pop bc			;841e
	pop af			;841f
	ret			;8420
vram_lee_dir:		; Direccion de VRAM para LEER: A = bloque de 16 KB, HL = direccion (R#14 y puerto 0x99)
	call espera_vdp		;8421   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	push bc			;8424
	push hl			;8425
	ld b,001h		;8426
	jp L_8432		;8428
vram_escribe_dir:		; Direccion de VRAM para ESCRIBIR: A = 0x40 | bloque de 16 KB, HL = direccion (R#14 y puerto 0x99)
	call espera_vdp		;842b   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	push bc			;842e
	push hl			;842f
	ld b,000h		;8430
L_8432:
	sla h		;8432   ; los 2 bits altos de H van a R#14
	rl b		;8434
	sla h		;8436
	rl b		;8438
	srl h		;843a
	srl h		;843c
	add a,h			;843e
	ld h,a			;843f
	ld a,b			;8440
	di			;8441
	ld bc,(08947h)		;8442   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;8446
	ld a,08eh		;8448
	out (c),a		;844a
	ld (0ffedh),a		;844c   ; 0xFFED variable de vram_escribe_dir
	ld a,l			;844f
	out (c),a		;8450
	ld a,h			;8452
	out (c),a		;8453
	pop hl			;8455
	pop bc			;8456
	ei			;8457
	ret			;8458

; ----------------------------------------------------------------------
; DATOS espera_vdp_hueco: Un 0 sin uso entre rutinas
;   0x8459..0x845a  (1 bytes)
DATA_espera_vdp_hueco:
	defb 0c9h	; 8459

; ======================================================================
; CODIGO 0x845a..0x853d  (227 bytes)
; ======================================================================


espera_vdp:		; Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	push af			;845a
	push bc			;845b
	di			;845c
	ld a,002h		;845d
	ld (0ffeeh),a		;845f   ; 0xFFEE variable de espera_vdp, interrupcion
	ld bc,(08947h)		;8462   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;8466
	ld a,08fh		;8468
	out (c),a		;846a
	ei			;846c
	ld bc,(08943h)		;846d   ; 0x8943 argumento de prepara_vdp
L_8471:
	in a,(c)		;8471
	and 001h		;8473
	jp nz,L_8471		;8475
	di			;8478
	xor a			;8479
	ld (0ffeeh),a		;847a   ; 0xFFEE variable de espera_vdp, interrupcion
	ld bc,(08947h)		;847d   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;8481
	ld a,08fh		;8483
	out (c),a		;8485
	ei			;8487
	pop bc			;8488
	pop af			;8489
	ret			;848a
borra_pagina1:		; HMMV de toda la pagina 1 con el byte A (SIN LLAMAR)
	push bc			;848b
	push hl			;848c
	ld h,001h		;848d
	jp L_8496		;848f
borra_pagina0:		; HMMV de toda la pagina 0 con el byte A (512 x 212 = 0x200 x 0xD4)
	push bc			;8492
	push hl			;8493
	ld h,000h		;8494
L_8496:
	ld l,a			;8496
	ld bc,(08947h)		;8497   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	call espera_vdp		;849b   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	di			;849e
	ld a,024h		;849f   ; R#36 en adelante, con autoincremento (R#17 = 0x24)
	out (c),a		;84a1
	ld a,091h		;84a3
	out (c),a		;84a5
	ei			;84a7
	ld bc,(0894bh)		;84a8   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	xor a			;84ac
	out (c),a		;84ad
	out (c),a		;84af
	out (c),a		;84b1
	out (c),h		;84b3
	out (c),a		;84b5
	out (c),a		;84b7
	ld h,0d4h		;84b9
	out (c),h		;84bb
	out (c),a		;84bd
	out (c),l		;84bf
	out (c),a		;84c1
	ld a,0c0h		;84c3   ; HMMV
	out (c),a		;84c5
	pop hl			;84c7
	pop bc			;84c8
	ret			;84c9
hmmc_lento:		; HMMC con la orden 0xF0 (A = 1: R#45 = 1, el otro sentido) desde HL: B x C puntos a (D, E)
	ld a,0f0h		;84ca
	ld (08967h),a		;84cc   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
	ld a,001h		;84cf
	jp L_84DA		;84d1
hmmc:		; Orden HMMC (0xF0): manda los bytes de HL a la pantalla, un rectangulo de B x C en X = D * 2, Y = E
	ld a,0f0h		;84d4
	ld (08967h),a		;84d6   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
	xor a			;84d9
L_84DA:
	push bc			;84da
	push bc			;84db
	push af			;84dc
	call espera_vdp		;84dd   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	di			;84e0
	ld a,024h		;84e1
	ld bc,(08947h)		;84e3   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;84e7
	ld a,091h		;84e9
	out (c),a		;84eb
	ei			;84ed
	ld bc,(0894bh)		;84ee   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	xor a			;84f2
	ld b,a			;84f3
	sla d		;84f4   ; DX = D * 2 (en SCREEN 7 un byte son 2 puntos)
	rla			;84f6
	out (c),d		;84f7
	out (c),a		;84f9
	pop af			;84fb
	out (c),e		;84fc
	out (c),a		;84fe
	pop de			;8500
	xor a			;8501
	sla d		;8502
	rla			;8504
	out (c),d		;8505
	out (c),a		;8507
	out (c),e		;8509
	out (c),b		;850b
	ld a,(hl)			;850d   ; el primer byte va en R#44
	inc hl			;850e
	out (c),a		;850f
	out (c),b		;8511
	ld a,(08967h)		;8513   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
	out (c),a		;8516
	di			;8518   ; los demas por el puerto 0x9B (R#44 sin autoincremento)
	ld bc,(08947h)		;8519   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	ld a,0ach		;851d
	out (c),a		;851f
	ld a,091h		;8521
	out (c),a		;8523
	ei			;8525
	ld bc,(0894bh)		;8526   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	pop de			;852a
L_852B:
	ld b,d			;852b   ; C filas de B bytes
	otir		;852c
	dec e			;852e
	jp nz,L_852B		;852f
	ret			;8532
lmmc_op:		; LMMC con la operacion logica A (0xB0 | op): los bytes de HL a la pantalla, punto a punto (SIN LLAMAR)
	or 0b0h		;8533
	ld (08967h),a		;8535   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
	ld a,001h		;8538
	jp lmmc		;853a   ; lmmc: LMMC

; ----------------------------------------------------------------------
; DATOS lmmc_op_hueco: Bytes sin uso entre rutinas
;   0x853d..0x8543  (6 bytes)
DATA_lmmc_op_hueco:
	defb 0f6h,0b0h,032h,067h,089h,0afh	; 853d

; ======================================================================
; CODIGO 0x8543..0x8788  (581 bytes)
; ======================================================================


lmmc:		; LMMC: manda los bytes de HL a la pantalla esperando a que el VDP pida cada uno (S#2 TR)
	push bc			;8543
	push af			;8544
	call espera_vdp		;8545   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	di			;8548
	ld a,024h		;8549
	ld bc,(08947h)		;854b   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;854f
	ld a,091h		;8551
	out (c),a		;8553
	ei			;8555
	ld bc,(0894bh)		;8556   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	xor a			;855a
	ld b,a			;855b
	sla d		;855c
	rla			;855e
	out (c),d		;855f
	out (c),a		;8561
	pop af			;8563
	out (c),e		;8564
	out (c),a		;8566
	pop de			;8568
	xor a			;8569
	sla d		;856a
	rla			;856c
	out (c),d		;856d
	out (c),a		;856f
	out (c),e		;8571
	out (c),b		;8573
	ld a,(hl)			;8575
	inc hl			;8576
	out (c),a		;8577
	out (c),b		;8579
	ld a,(08967h)		;857b   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
	out (c),a		;857e
	di			;8580
	ld bc,(08947h)		;8581   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	ld a,0ach		;8585
	out (c),a		;8587
	ld a,091h		;8589
	out (c),a		;858b
	ld a,002h		;858d
	out (c),a		;858f
	ld a,08fh		;8591
	out (c),a		;8593
	ld a,(08943h)		;8595   ; parchea el `in a,(n)` con el puerto de estado (8943)
	ld (L_859F+1),a		;8598
	ld bc,(0894bh)		;859b   ; 0x894B variable de borra_pagina0, hmmc, hmmm
L_859F:
	in a,(001h)		;859f   ; el estado (S#2; el puerto parcheado en 8598)
	bit 0,a		;85a1   ; CE a 0: la orden acabo
	jr z,L_85AF		;85a3
	bit 7,a		;85a5   ; TR: el VDP pide otro byte
	jp z,L_859F		;85a7
	outi		;85aa   ; el siguiente por el puerto 0x9B
	jp L_859F		;85ac
L_85AF:
	call espera_vdp		;85af   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	ei			;85b2
	ret			;85b3
lmmm_op_00:		; LMMM (0x90 | op) copia con operacion logica, DIX = 0, DIY = 1 (SIN LLAMAR)
	or 090h		;85b4
	ld (08967h),a		;85b6   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
	jp L_85D9		;85b9
lmmm_op_10:		; LMMM (0x90 | op), DIX = 1, DIY = 0 (SIN LLAMAR)
	or 090h		;85bc
	ld (08967h),a		;85be   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
	jp L_8608		;85c1
lmmm_op_11:		; LMMM (0x90 | op), DIX = 1, DIY = 1 (SIN LLAMAR)
	or 090h		;85c4
	ld (08967h),a		;85c6   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
	jp L_85E9		;85c9
lmmm_op_0:		; LMMM (0x90 | op), DIX = 0, DIY = 0 (SIN LLAMAR)
	or 090h		;85cc
	ld (08967h),a		;85ce   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
	jp L_85F9		;85d1
hmmm_01:		; HMMM (0xD0) copia un rectangulo de VRAM a VRAM: de (D, E) a (H, L), tamano B x C, hacia la izquierda y abajo
	ld a,0d0h		;85d4
	ld (08967h),a		;85d6   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
L_85D9:
	xor a			;85d9
	ld (08963h),a		;85da   ; 0x8963 variable de hmmm, hmmm_00, hmmm_01
	inc a			;85dd
	ld (08965h),a		;85de   ; 0x8965 variable de hmmm, hmmm_00, hmmm_01
	jp L_8611		;85e1
hmmm_11:		; HMMM (0xD0) hacia la izquierda y arriba
	ld a,0d0h		;85e4
	ld (08967h),a		;85e6   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
L_85E9:
	ld a,001h		;85e9
	ld (08963h),a		;85eb   ; 0x8963 variable de hmmm, hmmm_00, hmmm_01
	ld (08965h),a		;85ee   ; 0x8965 variable de hmmm, hmmm_00, hmmm_01
	jp L_8611		;85f1
hmmm_00:		; HMMM (0xD0) hacia la derecha y abajo (SIN LLAMAR)
	ld a,0d0h		;85f4
	ld (08967h),a		;85f6   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
L_85F9:
	or a			;85f9
	ld (08963h),a		;85fa   ; 0x8963 variable de hmmm, hmmm_00, hmmm_01
	ld (08965h),a		;85fd   ; 0x8965 variable de hmmm, hmmm_00, hmmm_01
	jp L_8611		;8600
hmmm:		; HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba): origen (D, E), destino (H, L), tamano B x C
	ld a,0d0h		;8603
	ld (08967h),a		;8605   ; 0x8967 variable de hmmc, hmmc_lento, hmmm
L_8608:
	ld a,001h		;8608
	ld (08963h),a		;860a   ; 0x8963 variable de hmmm, hmmm_00, hmmm_01
	xor a			;860d
	ld (08965h),a		;860e   ; 0x8965 variable de hmmm, hmmm_00, hmmm_01
L_8611:
	push bc			;8611
	call espera_vdp		;8612   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	di			;8615
	ld a,020h		;8616   ; R#32 en adelante: SX, SY, DX, DY, NX, NY
	ld bc,(08947h)		;8618   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;861c
	ld a,091h		;861e
	out (c),a		;8620
	ei			;8622
	ld bc,(0894bh)		;8623   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	xor a			;8627
	ld b,a			;8628
	sla d		;8629
	rla			;862b
	out (c),d		;862c
	out (c),a		;862e
	out (c),e		;8630
	ld a,(08963h)		;8632   ; 0x8963 variable de hmmm, hmmm_00, hmmm_01
	out (c),a		;8635
	xor a			;8637
	sla h		;8638
	rla			;863a
	out (c),h		;863b
	out (c),a		;863d
	out (c),l		;863f
	ld a,(08965h)		;8641   ; 0x8965 variable de hmmm, hmmm_00, hmmm_01
	out (c),a		;8644
	pop de			;8646
	xor a			;8647
	sla d		;8648
	rla			;864a
	out (c),d		;864b
	out (c),a		;864d
	out (c),e		;864f
	out (c),b		;8651
	out (c),b		;8653
	ld a,(0896dh)		;8655   ; 0x896D variable de hmmm, hmmv, prepara_vdp
	out (c),a		;8658
	ld a,(08967h)		;865a   ; la orden
	out (c),a		;865d
	ei			;865f
	ret			;8660
linea:		; Orden LINE (0x70 | op en A): de (H, L) a (D, E) con el color de la pila
	push af			;8661
	push bc			;8662
	call espera_vdp		;8663   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	di			;8666
	ld bc,(08947h)		;8667   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	ld a,024h		;866b
	out (c),a		;866d
	ld a,091h		;866f
	out (c),a		;8671
	ld bc,(0894bh)		;8673   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	xor a			;8677
	ld b,h			;8678
	sla h		;8679
	rla			;867b
	out (c),h		;867c
	out (c),a		;867e
	xor a			;8680
	out (c),l		;8681
	out (c),a		;8683
	ld a,b			;8685
	sub d			;8686
	ld d,004h		;8687
	jp nc,L_8690		;8689
	ld d,000h		;868c
	neg		;868e
L_8690:
	ld h,a			;8690   ; DX: hacia la izquierda si hace falta (R#45 bit 2)
	ld a,l			;8691
	sub e			;8692
	ld e,008h		;8693
	jp nc,L_869C		;8695
	ld e,000h		;8698   ; DY: hacia arriba (bit 3)
	neg		;869a
L_869C:
	ld l,a			;869c   ; el mayor de los dos lados es el largo de la linea
	cp h			;869d
	jp c,L_86B2		;869e
	xor a			;86a1   ; mas ancha que alta: NX = ancho, NY = alto, MAJ 0
	out (c),l		;86a2
	out (c),a		;86a4
	sla h		;86a6
	rla			;86a8
	out (c),h		;86a9
	out (c),a		;86ab
	ld a,001h		;86ad   ; MAJ = 1 (R#45 bit 0)
	jp L_86C0		;86af
L_86B2:
	xor a			;86b2   ; mas alta que ancha: al reves
	sla h		;86b3
	rla			;86b5
	out (c),h		;86b6
	out (c),a		;86b8
	xor a			;86ba
	out (c),l		;86bb
	out (c),a		;86bd
	xor a			;86bf
L_86C0:
	or d			;86c0   ; los sentidos y MAJ en R#45
	or e			;86c1
	pop hl			;86c2   ; el color
	out (c),h		;86c3
	out (c),a		;86c5
	pop af			;86c7
	or 070h		;86c8   ; LINE con su operacion
	out (c),a		;86ca
	ei			;86cc
	ret			;86cd
hmmv_atras:		; HMMV (0x0C... A = 1: sentido al reves) (de prog:86D5)
	push af			;86ce
	push bc			;86cf
	ld a,001h		;86d0
	jp L_86D8		;86d2
hmmv:		; HMMV: rellena un rectangulo B x C en (D * 2, E) con el byte L
	push af			;86d5
	push bc			;86d6
	xor a			;86d7
L_86D8:
	push af			;86d8
	call espera_vdp		;86d9   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	di			;86dc
	ld a,024h		;86dd
	ld bc,(08947h)		;86df   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;86e3
	ld a,091h		;86e5
	out (c),a		;86e7
	ei			;86e9
	ld bc,(0894bh)		;86ea   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	xor a			;86ee
	ld b,a			;86ef
	sla d		;86f0
	rla			;86f2
	out (c),d		;86f3
	out (c),a		;86f5
	pop af			;86f7
	out (c),e		;86f8
	out (c),a		;86fa
	pop de			;86fc
	xor a			;86fd
	sla d		;86fe
	rla			;8700
	out (c),d		;8701
	out (c),a		;8703
	out (c),e		;8705
	out (c),b		;8707
	pop af			;8709
	out (c),a		;870a
	ld a,(0896dh)		;870c   ; 0x896D variable de hmmm, hmmv, prepara_vdp
	out (c),a		;870f
	out (c),l		;8711
	ret			;8713
pantalla_on:		; R#1 bit 6 (BL): la pantalla encendida
	push af			;8714
	push bc			;8715
	di			;8716
	ld a,(0f3e0h)		;8717   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld bc,(08947h)		;871a   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	or 040h		;871e
	ld (0f3e0h),a		;8720   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	out (c),a		;8723
	ld a,081h		;8725
	out (c),a		;8727
	ei			;8729
	pop bc			;872a
	pop af			;872b
	ret			;872c
pantalla_off:		; R#1 bit 6 a 0: la pantalla apagada
	push af			;872d
	push bc			;872e
	di			;872f
	ld a,(0f3e0h)		;8730   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld bc,(08947h)		;8733   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	and 0bfh		;8737
	ld (0f3e0h),a		;8739   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	out (c),a		;873c
	ld a,081h		;873e
	out (c),a		;8740
	ei			;8742
	pop bc			;8743
	pop af			;8744
	ret			;8745
expande_byte:		; El byte C (2 bits por pasada) a 4 bytes en HL: el bit alto de cada pareja pone D, el bajo E
	ld b,004h		;8746
L_8748:
	xor a			;8748
	sla c		;8749
	jr nc,L_874E		;874b
	ld a,d			;874d
L_874E:
	sla c		;874e
	jr nc,L_8753		;8750
	or e			;8752
L_8753:
	ld (hl),a			;8753
	inc hl			;8754
	djnz L_8748		;8755
	ret			;8757
expande_byte_or:		; Como expande_byte pero sumando (or) a lo que ya hay en HL
	ld b,004h		;8758
L_875A:
	ld a,(hl)			;875a
	sla c		;875b
	jr nc,L_8760		;875d
	or d			;875f
L_8760:
	sla c		;8760
	jr nc,L_8765		;8762
	or e			;8764
L_8765:
	ld (hl),a			;8765
	inc hl			;8766
	djnz L_875A		;8767
	ret			;8769
expande:		; Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	push af			;876a
	push bc			;876b
	ld a,(bc)			;876c
	ld c,a			;876d
	call expande_byte		;876e   ; expande_byte: El byte C (2 bits por pasada) a 4 bytes en HL
	pop bc			;8771   ; quita de la pila el argumento que se le paso
	inc bc			;8772
	pop af			;8773
	dec a			;8774
	jp nz,expande		;8775   ; expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	ret			;8778
expande_or:		; Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	push af			;8779
	push bc			;877a
	ld a,(bc)			;877b
	ld c,a			;877c
	call expande_byte_or		;877d   ; expande_byte_or: Como expande_byte pero sumando (or) a lo que ya hay en HL
	pop bc			;8780   ; quita de la pila el argumento que se le paso
	inc bc			;8781
	pop af			;8782
	dec a			;8783
	jp nz,expande_or		;8784   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ret			;8787

; ----------------------------------------------------------------------
; DATOS expande_hueco: Bytes sin uso entre rutinas
;   0x8788..0x878f  (7 bytes)
DATA_expande_hueco:
	defb 0fdh,02ah,0f7h,0fah,0c3h,01ch,000h	; 8788

; ======================================================================
; CODIGO 0x878f..0x8863  (212 bytes)
; ======================================================================


lee_fila:		; Lee la fila C del teclado (PPI: puerto 0xAA la fila, 0xA9 lo que hay; bit a 0 = pulsada)
	di			;878f   ; la fila en los 4 bits bajos de 0xAA (sin tocar los de arriba)
	in a,(0aah)		;8790
	and 0f0h		;8792
	add a,c			;8794
	out (0aah),a		;8795
	in a,(0a9h)		;8797   ; lo que hay en ella
	ei			;8799
	ret			;879a
pinta_4planos:		; Monta un dibujo de 4 planos (bit 7, 4, 5, 6 -> colores 8, 1, 2, 4) desde HL (SIN LLAMAR)
	ld (08969h),a		;879b   ; 0x8969 variable de pinta_3planos, pinta_4planos
	ld (0896bh),hl		;879e   ; 0x896B argumento de pinta_4planos
	ld d,080h		;87a1
	ld e,008h		;87a3
	call expande		;87a5   ; expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	ld hl,(0896bh)		;87a8   ; 0x896B argumento de pinta_4planos
	ld d,010h		;87ab
	ld e,001h		;87ad
	ld a,(08969h)		;87af   ; 0x8969 variable de pinta_3planos, pinta_4planos
	call expande_or		;87b2   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ld hl,(0896bh)		;87b5   ; 0x896B argumento de pinta_4planos
	ld d,020h		;87b8
	ld e,002h		;87ba
	ld a,(08969h)		;87bc   ; 0x8969 variable de pinta_3planos, pinta_4planos
	call expande_or		;87bf   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ld hl,(0896bh)		;87c2   ; 0x896B argumento de pinta_4planos
	ld d,040h		;87c5
	ld e,004h		;87c7
	ld a,(08969h)		;87c9   ; 0x8969 variable de pinta_3planos, pinta_4planos
	call expande_or		;87cc   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ret			;87cf
pinta_3planos:		; Monta un dibujo de 3 planos (colores 1, 2, 4) desde HL a 4 bits por punto
	ld (08969h),a		;87d0   ; 0x8969 variable de pinta_3planos, pinta_4planos
	ld (0896bh),hl		;87d3   ; 0x896B argumento de pinta_4planos
	ld d,010h		;87d6
	ld e,001h		;87d8
	ld a,(08969h)		;87da   ; 0x8969 variable de pinta_3planos, pinta_4planos
	call expande		;87dd   ; expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	ld hl,(0896bh)		;87e0   ; 0x896B argumento de pinta_4planos
	ld d,020h		;87e3
	ld e,002h		;87e5
	ld a,(08969h)		;87e7   ; 0x8969 variable de pinta_3planos, pinta_4planos
	call expande_or		;87ea   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ld hl,(0896bh)		;87ed   ; 0x896B argumento de pinta_4planos
	ld d,040h		;87f0
	ld e,004h		;87f2
	ld a,(08969h)		;87f4   ; 0x8969 variable de pinta_3planos, pinta_4planos
	call expande_or		;87f7   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ret			;87fa
vram_bloque_lee:		; Orden de 0x50 | C (POINT?): lee un dato de VRAM en (DE, HL) por R#36-39 y R#44-45 (SIN LLAMAR)
	ld b,a			;87fb
	ld a,050h		;87fc
	or c			;87fe
	ld c,a			;87ff
	push bc			;8800
	call espera_vdp		;8801   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	di			;8804
	ld a,024h		;8805
	ld bc,(08947h)		;8807   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;880b
	ld a,091h		;880d
	out (c),a		;880f
	ld bc,(0894bh)		;8811   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	out (c),e		;8815
	out (c),d		;8817
	out (c),l		;8819
	out (c),h		;881b
	ld a,02ch		;881d
	di			;881f
	ld bc,(08947h)		;8820   ; 0x8947 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;8824
	ld a,091h		;8826
	out (c),a		;8828
	ld bc,(0894bh)		;882a   ; 0x894B variable de borra_pagina0, hmmc, hmmm
	pop hl			;882e
	out (c),h		;882f
	xor a			;8831
	out (c),a		;8832
	out (c),l		;8834
	ei			;8836
	ret			;8837

; ----------------------------------------------------------------------
; ===== Teclado y mandos =====
; ----------------------------------------------------------------------
mando_direccion:		; La palanca del mando A (A = 1) o B (A = 2): 0 nada, 1-8 las direcciones como GTSTCK (tabla 8863)
	di			;8838
	push bc			;8839
	push hl			;883a
	call psg_puerto		;883b   ; el registro 7 del PSG: el puerto B de salida, el A de entrada
	dec a			;883e
	ld a,00fh		;883f
	out (0a0h),a		;8841
	jr z,L_884A		;8843
	ld a,0cfh		;8845   ; registro 15: el mando 2 (bit 6)
	jp L_884C		;8847
L_884A:
	ld a,08fh		;884a   ; o el 1
L_884C:
	out (0a1h),a		;884c
	ld a,00eh		;884e
	out (0a0h),a		;8850
	ld b,000h		;8852
	ld hl,08863h		;8854
	in a,(0a2h)		;8857   ; registro 14: lo que hay en el puerto del mando
	cpl			;8859
	and 00fh		;885a
	ld c,a			;885c
	add hl,bc			;885d
	ld a,(hl)			;885e   ; de los 4 bits de direccion a 0-8
	pop hl			;885f
	pop bc			;8860
	ei			;8861
	ret			;8862

; ----------------------------------------------------------------------
; DATOS mando_tabla: Los 16 valores de los 4 bits de direccion del mando
;   (arriba, abajo, izquierda, derecha) en 0-8 como GTSTCK (1 arriba, 3
;   derecha, 5 abajo, 7 izquierda)
;   0x8863..0x8873  (16 bytes)
DATA_mando_tabla:
	defb 000h,001h,005h,000h,007h,008h,006h,007h,003h,002h,004h,003h,000h,001h,005h,000h	; 8863  ................

; ======================================================================
; CODIGO 0x8873..0x88e8  (117 bytes)
; ======================================================================


mando_boton:		; El boton 1 del mando A (A = 1) o B (A = 2): 0 suelto, 0xFF pulsado
	di			;8873
	call psg_puerto		;8874   ; psg_puerto: Registro 7 del PSG con el puerto A de entrada y el B de salida (bit 7 a 1)
	dec a			;8877
	ld a,00fh		;8878
	out (0a0h),a		;887a
	jr z,L_8883		;887c
	ld a,0cfh		;887e
	jp L_8885		;8880
L_8883:
	ld a,08fh		;8883
L_8885:
	out (0a1h),a		;8885   ; registro 15: el mando
	ld a,00eh		;8887   ; registro 14: lo que llega
	out (0a0h),a		;8889
	in a,(0a2h)		;888b
	cpl			;888d
	and 010h		;888e   ; bit 4: el boton 1
	ei			;8890
	ret z			;8891
	ld a,0ffh		;8892   ; pulsado: 0xFF
	ret			;8894
psg_puerto:		; Registro 7 del PSG con el puerto A de entrada y el B de salida (bit 7 a 1)
	push af			;8895   ; el registro 7 del PSG
	ld a,007h		;8896
	out (0a0h),a		;8898
	in a,(0a2h)		;889a   ; como esta
	and 03fh		;889c
	or 080h		;889e   ; bit 7 a 1 (puerto B de salida), bit 6 a 0 (puerto A de entrada)
	out (0a1h),a		;88a0
	pop af			;88a2
	ret			;88a3
tecla_clic_off:		; Puerto 0xAA bit 7 a 1: el clic del teclado (SIN LLAMAR)
	push af			;88a4
	di			;88a5
	in a,(0aah)		;88a6   ; PPI puerto C
	or 080h		;88a8   ; bit 7: el clic de las teclas
	out (0aah),a		;88aa
	ei			;88ac
	pop af			;88ad
	ret			;88ae
tecla_clic_on:		; Puerto 0xAA bit 7 a 0 (SIN LLAMAR)
	push af			;88af
	di			;88b0
	in a,(0aah)		;88b1   ; PPI puerto C
	and 07fh		;88b3   ; bit 7 a 0
	out (0aah),a		;88b5
	ei			;88b7
	pop af			;88b8
	ret			;88b9
ranuras_lee:		; La ranura de la RAM (F372: la de la pagina 3, que el arranque ha puesto) y la de la BIOS (EXPTBL, FCC1) en 897B y 8977
	di			;88ba
	ld a,(0f372h)		;88bb   ; 0xF372 variable de ranuras_lee
	ld (0897bh),a		;88be   ; 0x897B variable de pagina0_bios, ranuras_lee
	ld a,(0fcc1h)		;88c1   ; 0xFCC1 variable de ranuras_lee
	ld (08977h),a		;88c4   ; 0x8977 variable de pagina0_ram, ranuras_lee
	ret			;88c7
ranura_cartucho:		; Lee la ranura del cartucho (la de la pagina 1, con su subranura si esta expandida) en 8979 (SIN LLAMAR)
	in a,(0a8h)		;88c8   ; los bits de la pagina 1 en 0xA8: la ranura del cartucho
	and 00ch		;88ca
	rrca			;88cc
	rrca			;88cd
	ld hl,0fcc1h		;88ce   ; 0xFCC1 variable de ranuras_lee
	ld e,a			;88d1
	ld d,000h		;88d2
	add hl,de			;88d4
	bit 7,(hl)		;88d5   ; expandida?
	jr z,L_88E4		;88d7
	ld e,a			;88d9
	ld hl,0fcc5h		;88da   ; si: la subranura de la tabla SLTTBL (FCC5)
	add hl,de			;88dd
	ld a,(hl)			;88de
	and 00ch		;88df
	or 080h		;88e1   ; bit 7: expandida
	add a,e			;88e3
L_88E4:
	ld (08979h),a		;88e4   ; la ranura del cartucho
	ret			;88e7

; ----------------------------------------------------------------------
; DATOS ranuras_vars: El valor de 0xA8 de antes, la subranura y la ranura que
;   se pone (prog:8901)
;   0x88e8..0x88eb  (3 bytes)
DATA_ranuras_vars:
	defb 000h,000h,000h	; 88e8

; ======================================================================
; CODIGO 0x88eb..0x8941  (86 bytes)
; ======================================================================


pagina0_ram:		; Pone en la pagina 0 la ranura de 8977 (la RAM): ahi esta el motor de musica (0x1000)
	di			;88eb
	ld a,(08977h)		;88ec   ; 0x8977 variable de pagina0_ram, ranuras_lee
	ld (088eah),a		;88ef   ; 0x88EA variable de pagina0_bios, pagina0_pon, pagina0_ram
	call pagina0_pon		;88f2   ; pagina0_pon: Pone la ranura 88EA (bit 7 expandida, bits 2-3 subranura, 0-1 ranura) en la pagi
	ret			;88f5
pagina0_bios:		; Pone en la pagina 0 la ranura de 897B (la BIOS)
	di			;88f6
	ld a,(0897bh)		;88f7   ; 0x897B variable de pagina0_bios, ranuras_lee
	ld (088eah),a		;88fa   ; 0x88EA variable de pagina0_bios, pagina0_pon, pagina0_ram
	call pagina0_pon		;88fd   ; pagina0_pon: Pone la ranura 88EA (bit 7 expandida, bits 2-3 subranura, 0-1 ranura) en la pagi
	ret			;8900
pagina0_pon:		; Pone la ranura 88EA (bit 7 expandida, bits 2-3 subranura, 0-1 ranura) en la pagina 0: puerto 0xA8 y, si hace falta, la subranura en 0xFFFF
	in a,(0a8h)		;8901
	ld (088e8h),a		;8903   ; 0x88E8 variable de pagina0_pon
	and 03fh		;8906
	ld b,a			;8908
	ld a,(088eah)		;8909   ; 0x88EA variable de pagina0_bios, pagina0_pon, pagina0_ram
	bit 7,a		;890c
	jp z,L_8932		;890e
	and 003h		;8911
	rrca			;8913
	rrca			;8914
	or b			;8915
	out (0a8h),a		;8916
	ld a,(0ffffh)		;8918   ; 0xFFFF variable de pagina0_pon
	cpl			;891b
	ld (088e9h),a		;891c   ; 0x88E9 variable de pagina0_pon
	and 0fch		;891f
	ld b,a			;8921
	ld a,(088eah)		;8922   ; 0x88EA variable de pagina0_bios, pagina0_pon, pagina0_ram
	and 00ch		;8925
	rrca			;8927
	rrca			;8928
	or b			;8929
	ld (0ffffh),a		;892a   ; 0xFFFF variable de pagina0_pon
	ld a,(088e8h)		;892d   ; 0x88E8 variable de pagina0_pon
	out (0a8h),a		;8930
L_8932:
	ld a,(088e8h)		;8932   ; 0x88E8 variable de pagina0_pon
	and 0fch		;8935
	ld b,a			;8937
	ld a,(088eah)		;8938   ; 0x88EA variable de pagina0_bios, pagina0_pon, pagina0_ram
	and 003h		;893b
	or b			;893d
	out (0a8h),a		;893e
	ret			;8940

; ----------------------------------------------------------------------
; DATOS puertos_vdp: Los puertos del VDP: 8941 lectura VRAM, 8943 estado, 8945
;   dato, 8947 registros, 8949 paleta, 894B indirectos (y su byte alto a 0)
;   0x8941..0x8951  (16 bytes)

; ----------------------------------------------------------------------
; ===== Variables de la biblioteca =====
; ----------------------------------------------------------------------
DATA_puertos_vdp:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8941  ................

; ======================================================================
; CODIGO 0x8951..0x898c  (59 bytes)
; ======================================================================


L_8951:
	nop			;8951   ; ranura 0: call 1003 (el motor de musica) / di
	nop			;8952
	nop			;8953
	nop			;8954
	nop			;8955   ; ranura 1
	nop			;8956
	nop			;8957
	nop			;8958
	nop			;8959   ; ranura 2: call 931C (el reloj) / di
	nop			;895a
	nop			;895b
	nop			;895c
	nop			;895d   ; ranura 3
	nop			;895e
	nop			;895f
	nop			;8960
	nop			;8961   ; ret: el final de la cadena (lo pone prepara_vdp)
	nop			;8962   ; (de aqui en adelante, variables)
	nop			;8963
	nop			;8964
	nop			;8965
	nop			;8966
	nop			;8967
	nop			;8968
	nop			;8969
	nop			;896a
	nop			;896b
	nop			;896c
	nop			;896d
	nop			;896e
	nop			;896f
	nop			;8970
	nop			;8971
	nop			;8972
	nop			;8973
	nop			;8974
	nop			;8975
	nop			;8976
	nop			;8977
	nop			;8978
	nop			;8979
	nop			;897a
	nop			;897b
	nop			;897c
	nop			;897d
	nop			;897e
tecla_alguna:		; L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld hl,00001h		;897f
	call direccion_nueva		;8982   ; direccion_nueva: La direccion pulsada (898C la de antes)
	inc l			;8985
	dec l			;8986
	jr z,L_898B		;8987
	ld l,001h		;8989
L_898B:
	ret			;898b

; ----------------------------------------------------------------------
; DATOS direccion_antes: La direccion del cuadro anterior (direccion_nueva)
;   0x898c..0x898d  (1 bytes)
DATA_direccion_antes:
	defb 000h	; 898c

; ======================================================================
; CODIGO 0x898d..0x8a7c  (239 bytes)
; ======================================================================


direccion_nueva:		; La direccion pulsada (898C la de antes): 0 si es la misma que el cuadro anterior; arriba y abajo cambiadas (1 <-> 4)
	ld hl,00002h		;898d   ; L = la direccion pulsada (89BA)
	call direccion_pulsada		;8990   ; direccion_pulsada: El codigo de la tecla pulsada (0 nada)
	ld h,000h		;8993
	inc l			;8995
	dec l			;8996
	jr z,L_89B5		;8997
	ld a,l			;8999   ; 1 (espacio) y 4 (arriba) se cambian
	cp 001h		;899a
	jp nz,L_89A4		;899c
	ld l,004h		;899f
	jp L_89AB		;89a1
L_89A4:
	cp 004h		;89a4
	jp nz,L_89AB		;89a6
	ld l,001h		;89a9
L_89AB:
	ld a,(0898ch)		;89ab   ; la misma que el cuadro de antes: 0
	cp l			;89ae
	jr nz,L_89B5		;89af
	ld l,000h		;89b1
	jr L_89B9		;89b3
L_89B5:
	ld a,l			;89b5   ; nueva: se guarda
	ld (0898ch),a		;89b6   ; 0x898C variable de direccion_nueva, direccion_nueva_b
L_89B9:
	ret			;89b9
direccion_pulsada:		; El codigo de la tecla pulsada (0 nada): 1 disparo, 2 izquierda, 3 derecha, 4 arriba, 5 abajo, 6 ESC (cursores, teclado numerico, espacio y los dos mandos); la primera que encuentre
	call boton_disparo		;89ba   ; boton_disparo: L = 1 si el boton 1 del mando A o del B, o el espacio (fila 8 bit 0)
	ld a,l			;89bd
	or a			;89be
	ret nz			;89bf
	call tecla_2		;89c0   ; tecla_2: L = 2 si el 4 del teclado numerico (fila 9 bit 7) o el cursor izquierda (fila 8
	ld a,l			;89c3
	or a			;89c4
	ret nz			;89c5
	call tecla_3		;89c6   ; tecla_3: L = 3 si el 6 del teclado numerico (fila 10 bit 1) o el cursor derecha (fila 8 b
	ld a,l			;89c9
	or a			;89ca
	ret nz			;89cb
	call tecla_4		;89cc   ; tecla_4: L = 4 si el cursor arriba (fila 8 bit 5) o el 5 del teclado numerico (fila 10 bi
	ld a,l			;89cf
	or a			;89d0
	ret nz			;89d1
	call tecla_5		;89d2   ; tecla_5: L = 5 si el 8 del teclado numerico (fila 10 bit 3) o el cursor abajo (fila 8 bit
	ld a,l			;89d5
	or a			;89d6
	ret nz			;89d7
	call tecla_6		;89d8   ; tecla_6: L = 6 si ESC (fila 7 bit 2)
	ld a,l			;89db
	or a			;89dc
	ret nz			;89dd
	call mando_dir		;89de   ; mando_dir: La palanca del mando A o, si no, la del B, pasada a codigo del juego por la tabl
	ret			;89e1
boton_disparo:		; L = 1 si el boton 1 del mando A o del B, o el espacio (fila 8 bit 0); 0 si nada
	ld l,001h		;89e2
	ld a,001h		;89e4
	call mando_boton		;89e6   ; mando_boton: El boton 1 del mando A (A = 1) o B (A = 2)
	or a			;89e9
	ret nz			;89ea
	ld a,002h		;89eb
	call mando_boton		;89ed   ; mando_boton: El boton 1 del mando A (A = 1) o B (A = 2)
	or a			;89f0
	ret nz			;89f1
	ld c,008h		;89f2   ; fila 8 bit 0: espacio
	call lee_fila		;89f4   ; lee_fila: Lee la fila C del teclado (PPI
	and 001h		;89f7
	ret z			;89f9
	ld l,000h		;89fa
	ret			;89fc
tecla_2:		; L = 2 si el 4 del teclado numerico (fila 9 bit 7) o el cursor izquierda (fila 8 bit 4)
	ld l,002h		;89fd
	ld c,009h		;89ff
	call lee_fila		;8a01   ; lee_fila: Lee la fila C del teclado (PPI
	and 080h		;8a04
	ret z			;8a06
	ld c,008h		;8a07
	call lee_fila		;8a09   ; lee_fila: Lee la fila C del teclado (PPI
	and 010h		;8a0c
	ret z			;8a0e
	ld l,000h		;8a0f
	ret			;8a11
tecla_3:		; L = 3 si el 6 del teclado numerico (fila 10 bit 1) o el cursor derecha (fila 8 bit 7)
	ld l,003h		;8a12
	ld c,00ah		;8a14
	call lee_fila		;8a16   ; lee_fila: Lee la fila C del teclado (PPI
	and 002h		;8a19
	ret z			;8a1b
	ld c,008h		;8a1c
	call lee_fila		;8a1e   ; lee_fila: Lee la fila C del teclado (PPI
	and 080h		;8a21
	ret z			;8a23
	ld l,000h		;8a24
	ret			;8a26
tecla_4:		; L = 4 si el cursor arriba (fila 8 bit 5) o el 5 del teclado numerico (fila 10 bit 0)
	ld l,004h		;8a27
	ld c,008h		;8a29
	call lee_fila		;8a2b   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;8a2e
	ret z			;8a30
	ld c,00ah		;8a31
	call lee_fila		;8a33   ; lee_fila: Lee la fila C del teclado (PPI
	and 001h		;8a36
	ret z			;8a38
	ld l,000h		;8a39
	ret			;8a3b
tecla_5:		; L = 5 si el 8 del teclado numerico (fila 10 bit 3) o el cursor abajo (fila 8 bit 6)
	ld l,005h		;8a3c
	ld c,00ah		;8a3e
	call lee_fila		;8a40   ; lee_fila: Lee la fila C del teclado (PPI
	and 008h		;8a43
	ret z			;8a45
	ld c,008h		;8a46
	call lee_fila		;8a48   ; lee_fila: Lee la fila C del teclado (PPI
	and 040h		;8a4b
	ret z			;8a4d
	ld l,000h		;8a4e
	ret			;8a50
tecla_6:		; L = 6 si ESC (fila 7 bit 2)
	ld l,006h		;8a51
	ld c,007h		;8a53
	call lee_fila		;8a55   ; lee_fila: Lee la fila C del teclado (PPI
	and 004h		;8a58
	ret z			;8a5a
	ld l,000h		;8a5b
	ret			;8a5d
mando_dir:		; La palanca del mando A o, si no, la del B, pasada a codigo del juego por la tabla 8A7C (arriba 5, derecha 3, abajo 4, izquierda 2; las diagonales 0)
	ld l,000h		;8a5e
	ld a,001h		;8a60
	call mando_direccion		;8a62   ; mando_direccion: La palanca del mando A (A = 1) o B (A = 2)
	or a			;8a65
	jp z,L_8A72		;8a66
L_8A69:
	ld hl,08a7ch		;8a69   ; la direccion del mando
	ld e,a			;8a6c
	ld d,000h		;8a6d
	add hl,de			;8a6f   ; en codigo del juego (8A7C)
	ld l,(hl)			;8a70
	ret			;8a71
L_8A72:
	ld a,002h		;8a72
	call mando_direccion		;8a74   ; mando_direccion: La palanca del mando A (A = 1) o B (A = 2)
	or a			;8a77
	ret z			;8a78
	jp L_8A69		;8a79

; ----------------------------------------------------------------------
; DATOS mando_a_tecla: De la palanca (0-8 como GTSTCK) al codigo del juego: 0,
;   5 (arriba), 0, 3 (derecha), 0, 4 (abajo), 0, 2 (izquierda), 0
;   0x8a7c..0x8a85  (9 bytes)
DATA_mando_a_tecla:
	defb 000h,005h,000h,003h,000h,004h,000h,002h,000h	; 8a7c  .........

; ======================================================================
; CODIGO 0x8a85..0x8baf  (298 bytes)
; ======================================================================


tecla_arriba_abajo:		; L = 5 si el cursor arriba (fila 8 bit 5), 1 si el cursor abajo (bit 6), 0 si ninguno
	ld hl,00005h		;8a85
	ld c,008h		;8a88
	call lee_fila		;8a8a   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;8a8d
	ret z			;8a8f
	ld l,001h		;8a90
	ld c,008h		;8a92
	call lee_fila		;8a94   ; lee_fila: Lee la fila C del teclado (PPI
	and 040h		;8a97
	ret z			;8a99
	ld l,000h		;8a9a
	ret			;8a9c
tecla_4b:		; L = 4 si el 2 del teclado numerico (fila 9 bit 5) o el cursor arriba (fila 8 bit 5): en los menus el 2 numerico hace de arriba
	ld l,004h		;8a9d
	ld c,009h		;8a9f
	call lee_fila		;8aa1   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;8aa4
	ret z			;8aa6
	ld c,008h		;8aa7
	call lee_fila		;8aa9   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;8aac
	ret z			;8aae
	ld l,000h		;8aaf
	ret			;8ab1
direccion_nueva_b:		; Como direccion_nueva (898D) con la otra lista de teclas (8ADF)
	ld hl,00002h		;8ab2   ; L = la direccion pulsada (lista B, 8ADF)
	call direccion_pulsada_b		;8ab5   ; direccion_pulsada_b: Como direccion_pulsada (89BA) con tecla_4b (2 numerico o arriba) en lugar de tec
	ld h,000h		;8ab8
	inc l			;8aba
	dec l			;8abb
	jr z,L_8ADA		;8abc
	ld a,l			;8abe   ; 1 y 4 se cambian
	cp 001h		;8abf
	jp nz,L_8AC9		;8ac1
	ld l,004h		;8ac4
	jp L_8AD0		;8ac6
L_8AC9:
	cp 004h		;8ac9
	jp nz,L_8AD0		;8acb
	ld l,001h		;8ace
L_8AD0:
	ld a,(0898ch)		;8ad0   ; la misma que antes: 0
	cp l			;8ad3
	jr nz,L_8ADA		;8ad4
	ld l,000h		;8ad6
	jr L_8ADE		;8ad8
L_8ADA:
	ld a,l			;8ada   ; nueva: se guarda
	ld (0898ch),a		;8adb   ; 0x898C variable de direccion_nueva, direccion_nueva_b
L_8ADE:
	ret			;8ade
direccion_pulsada_b:		; Como direccion_pulsada (89BA) con tecla_4b (2 numerico o arriba) en lugar de tecla_4 (5 numerico o arriba)
	call boton_disparo		;8adf   ; boton_disparo: L = 1 si el boton 1 del mando A o del B, o el espacio (fila 8 bit 0)
	ld a,l			;8ae2
	or a			;8ae3
	ret nz			;8ae4
	call tecla_2		;8ae5   ; tecla_2: L = 2 si el 4 del teclado numerico (fila 9 bit 7) o el cursor izquierda (fila 8
	ld a,l			;8ae8
	or a			;8ae9
	ret nz			;8aea
	call tecla_3		;8aeb   ; tecla_3: L = 3 si el 6 del teclado numerico (fila 10 bit 1) o el cursor derecha (fila 8 b
	ld a,l			;8aee
	or a			;8aef
	ret nz			;8af0
	call tecla_4b		;8af1   ; tecla_4b: L = 4 si el 2 del teclado numerico (fila 9 bit 5) o el cursor arriba (fila 8 bit
	ld a,l			;8af4
	or a			;8af5
	ret nz			;8af6
	call tecla_5		;8af7   ; tecla_5: L = 5 si el 8 del teclado numerico (fila 10 bit 3) o el cursor abajo (fila 8 bit
	ld a,l			;8afa
	or a			;8afb
	ret nz			;8afc
	call tecla_6		;8afd   ; tecla_6: L = 6 si ESC (fila 7 bit 2)
	ld a,l			;8b00
	or a			;8b01
	ret nz			;8b02
	call mando_dir		;8b03   ; mando_dir: La palanca del mando A o, si no, la del B, pasada a codigo del juego por la tabl
	ret			;8b06

; ----------------------------------------------------------------------
; ===== Restos de una proteccion de disquete (nadie lo llama): la misma firma "HPR-0006" en el byte 0xF0 de un sector que la de los disquetes de la Konami Game Collection =====
; ----------------------------------------------------------------------
disco_original:		; Comprueba el disquete: si no es el original se cuelga para siempre (8B43). SIN LLAMAR en el cartucho (ni 8B07/8B14 ni 8DB7/8DB8 aparecen fuera de 8B07-8BAE). Es la rutina de la Konami Game Collection (KGC1 CD97) instruccion por instruccion; cambian el sector (41/14), la suma (0xE9/0x0A), el bufer (8BB7/8000) y la marca inicial (0 aqui, 0xC3 alli: aqui un sector 41 que se lee sin error NO pasa)
	call disco_lee		;8b07   ; disco_lee: BDOS
	ld a,(08db7h)		;8b0a   ; 0x8DB7 disquete original (0xFF)
	or a			;8b0d
	jp z,cuelgue		;8b0e   ; cuelgue: `jp 8B43`
	jp disco_bueno		;8b11   ; disco_bueno: Vuelve con A = 1
disco_lee:		; BDOS: DTA en 8BB7 (funcion 0x1A) y lectura absoluta del sector 0x29 (funcion 0x2F, 1 sector, unidad A) con el gancho de errores del disco (F323) cambiado a 8B46 mientras
	ld de,08bb7h		;8b14
	ld c,01ah		;8b17
	call 0f37dh		;8b19   ; BDOS 0x1A: DTA = 8BB7
	ld hl,(0f323h)		;8b1c   ; el gancho de errores del disco de la BIOS (DISKVE)
	push hl			;8b1f
	ld hl,08db8h		;8b20   ; 0x8DB8 argumento de disco_lee
	ld (0f323h),hl		;8b23   ; 0xF323 argumento de disco_lee
	ld hl,disco_error		;8b26
	ld (08db8h),hl		;8b29   ; 0x8DB8 argumento de disco_lee
	sub a			;8b2c
	ld (08db7h),a		;8b2d   ; 0x8DB7 disquete original (0xFF)
	ld de,00029h		;8b30   ; sector 41
	ld hl,00100h		;8b33
	ld c,02fh		;8b36   ; BDOS 0x2F: leer sectores absolutos
	call 0f37dh		;8b38
	pop hl			;8b3b
	ld (0f323h),hl		;8b3c   ; 0xF323 argumento de disco_lee
	ret			;8b3f
disco_bueno:		; Vuelve con A = 1: el disquete es el original
	ld a,001h		;8b40
	ret			;8b42
cuelgue:		; `jp 8B43`: un bucle sin salida. Lo que hace disco_original con un disquete copiado
	jp cuelgue		;8b43   ; cuelgue: `jp 8B43`
disco_error:		; El gancho de errores durante la lectura: con error 4 u 8 busca a mano el sector con la marca (suma de 512 bytes = 0xE9) en lo leido y mira si lleva "HPR-0006" 0xF0 bytes mas alla. Marca 8DB7 = 0xFF si si
	ld a,c			;8b46
	cp 004h		;8b47
	jr z,L_8B4F		;8b49
	cp 008h		;8b4b
	jr nz,L_8BA8		;8b4d
L_8B4F:
	ld hl,08bb7h		;8b4f
	push hl			;8b52
	call suma_512		;8b53   ; suma_512: Suma de los 512 bytes de HL (en A)
	cp 0e9h		;8b56
	pop hl			;8b58
	jr z,disco_marca		;8b59
	ld hl,0d000h		;8b5b   ; si no, lo busca entre 0xD000 y 0xFFFF: cada 0xE5
	ld bc,03000h		;8b5e
L_8B61:
	ld a,0e5h		;8b61   ; cada 0xE5 (relleno de sector vacio) puede ser el principio
	cp (hl)			;8b63
	call z,L_8B6F		;8b64
	inc hl			;8b67
	dec bc			;8b68
	ld a,b			;8b69
	or c			;8b6a
	jr nz,L_8B61		;8b6b
	jr L_8BA8		;8b6d
L_8B6F:
	push bc			;8b6f
	push hl			;8b70
	call suma_512		;8b71   ; suma_512: Suma de los 512 bytes de HL (en A)
	cp 0e9h		;8b74
	jr nz,L_8B7E		;8b76
	pop hl			;8b78
	pop bc			;8b79
	inc sp			;8b7a
	inc sp			;8b7b
	jr disco_marca		;8b7c
L_8B7E:
	pop hl			;8b7e
	pop bc			;8b7f
	ret			;8b80
suma_512:		; Suma de los 512 bytes de HL (en A)
	ld bc,00200h		;8b81
	sub a			;8b84
L_8B85:
	add a,(hl)			;8b85   ; la suma de 512 bytes
	inc hl			;8b86
	dec bc			;8b87
	ld e,a			;8b88
	ld a,b			;8b89
	or c			;8b8a
	ld a,e			;8b8b
	jr nz,L_8B85		;8b8c
	ret			;8b8e
disco_marca:		; Compara los 8 bytes de HL + 0xF0 con "HPR-0006": 8DB7 = 0xFF si estan
	ld bc,000f0h		;8b8f
	add hl,bc			;8b92
	ld de,08bafh		;8b93
	ld b,008h		;8b96
L_8B98:
	ld a,(de)			;8b98
	cp (hl)			;8b99
	jr nz,L_8BA8		;8b9a
	inc hl			;8b9c
	inc de			;8b9d
	djnz L_8B98		;8b9e
	ld a,0ffh		;8ba0
	ld (08db7h),a		;8ba2   ; 0x8DB7 disquete original (0xFF)
	ld c,000h		;8ba5
	ret			;8ba7
L_8BA8:
	sub a			;8ba8
	ld (08db7h),a		;8ba9   ; 0x8DB7 disquete original (0xFF)
	ld c,000h		;8bac
	ret			;8bae

; ----------------------------------------------------------------------
; DATOS marca_disco: "HPR-0006": la marca del disquete original (prog:8B8F)
;   0x8baf..0x8bb7  (8 bytes)
DATA_marca_disco:
	defb 048h,050h,052h,02dh,030h,030h,030h,036h	; 8baf  HPR-0006

; ----------------------------------------------------------------------
; DATOS disco_dta: El sector leido del disco (DTA, 512 bytes)
;   0x8bb7..0x8db7  (512 bytes)
DATA_disco_dta:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8be7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bf7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ca7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8cb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8cc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8cd7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ce7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8cf7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d17  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8da7  ................

; ----------------------------------------------------------------------
; DATOS disco_vars: 8DB7 = 0xFF si el disquete es el original; 8DB8 la
;   direccion del gancho de errores (8B46); 8DBE la cancion
;   0x8db7..0x8dc0  (9 bytes)
DATA_disco_vars:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8db7  .........

; ======================================================================
; CODIGO 0x8dc0..0x8f4b  (395 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La musica: el motor de Goblin Sound en 0x1000 (pagina 3 de la ROM) =====
; ----------------------------------------------------------------------
musica_inicia:		; Pone en la RAM de la pagina 0 las entradas de la BIOS que usa el motor (WRTPSG, RDPSG, GICINI, RDSLT, WRSLT: con la RAM ahi no esta la BIOS), lo inicia y lo cuelga de la interrupcion
	di			;8dc0
	ld a,0c3h		;8dc1   ; jp 8E57 en 0x0093 (WRTPSG)
	ld (00093h),a		;8dc3
	ld hl,wrtpsg_ram		;8dc6
	ld (00094h),hl		;8dc9
	ld (00096h),a		;8dcc   ; jp 8E5F en 0x0096 (RDPSG)
	ld hl,rdpsg_ram		;8dcf
	ld (00097h),hl		;8dd2
	ld (00090h),a		;8dd5   ; jp 8E47 en 0x0090 (GICINI)
	ld hl,gicini_ram		;8dd8
	ld (00091h),hl		;8ddb
	ld (0000ch),a		;8dde   ; jp 8E65 en 0x000C (RDSLT)
	ld hl,rdslt_ram		;8de1
	ld (0000dh),hl		;8de4
	ld (00014h),a		;8de7   ; jp 8E77 en 0x0014 (WRSLT)
	ld hl,wrslt_ram		;8dea
	ld (00015h),hl		;8ded
	xor a			;8df0   ; motor: orden 0 (iniciar)
	call 01000h		;8df1   ; entrada_orden: Una orden al motor en A (BC el dato)
	xor a			;8df4   ; la ranura 0 de la cadena: 1003 (el motor, cada cuadro)
	ld hl,01003h		;8df5
	call cadena_pon		;8df8   ; cadena_pon: Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion
	call interrupcion_on		;8dfb   ; interrupcion_on: El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1
	ei			;8dfe
	ld bc,03000h		;8dff   ; orden 7 con BC = 0x3000: la cancion que esta en 0x3000
	ld a,007h		;8e02
	call 01000h		;8e04   ; entrada_orden: Una orden al motor en A (BC el dato)
	ret			;8e07
musica_pon:		; Pone la cancion 9422 (0 = calla): la copia de la ROM a 0x3000 (8E89) y la arranca (ordenes 7 y 0x10)
	di			;8e08
	call interrupcion_off		;8e09   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	ld a,(09422h)		;8e0c   ; 0x9422 cancion
	or a			;8e0f
	jp z,musica_calla		;8e10   ; musica_calla: Orden 1 al motor
	call musica_copia		;8e13   ; musica_copia: Copia la cancion A (0-6) de la ROM a 0x3000 (4 KB) para el motor
	xor a			;8e16
	call 01000h		;8e17   ; entrada_orden: Una orden al motor en A (BC el dato)
	xor a			;8e1a
	ld hl,01003h		;8e1b
	call cadena_pon		;8e1e   ; cadena_pon: Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion
	call interrupcion_on		;8e21   ; interrupcion_on: El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1
	ei			;8e24
	ld bc,03000h		;8e25
	ld a,007h		;8e28
	call 01000h		;8e2a   ; entrada_orden: Una orden al motor en A (BC el dato)
	ld bc,00000h		;8e2d
	ld a,010h		;8e30
	call 01000h		;8e32   ; entrada_orden: Una orden al motor en A (BC el dato)
	ret			;8e35
musica_calla:		; Orden 1 al motor: para la musica
	ld (08dbeh),a		;8e36   ; 0x8DBE cancion copiada
musica_para:		; Orden 1 al motor (BC = 0) con la interrupcion
	di			;8e39
	ld a,001h		;8e3a
	ld bc,00000h		;8e3c
	call 01000h		;8e3f   ; entrada_orden: Una orden al motor en A (BC el dato)
	call interrupcion_on		;8e42   ; interrupcion_on: El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1
	ei			;8e45
	ret			;8e46
gicini_ram:		; GICINI en la RAM de la pagina 0: pone la BIOS, llama a la de verdad y vuelve la RAM
	call interrupcion_off		;8e47   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	call pagina0_ram		;8e4a   ; pagina0_ram: Pone en la pagina 0 la ranura de 8977 (la RAM)
	call 00090h		;8e4d   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	call pagina0_bios		;8e50   ; pagina0_bios: Pone en la pagina 0 la ranura de 897B (la BIOS)
	call interrupcion_on		;8e53   ; interrupcion_on: El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1
	ret			;8e56
wrtpsg_ram:		; WRTPSG en la RAM de la pagina 0: registro A del PSG = E
	push af			;8e57   ; R#A del PSG
	out (0a0h),a		;8e58
	ld a,e			;8e5a
	out (0a1h),a		;8e5b   ; = E
	pop af			;8e5d
	ret			;8e5e
rdpsg_ram:		; RDPSG en la RAM de la pagina 0: A = registro A del PSG
	out (0a0h),a		;8e5f
	nop			;8e61
	in a,(0a2h)		;8e62
	ret			;8e64
rdslt_ram:		; RDSLT en la RAM de la pagina 0: pone la BIOS, llama a la de verdad (0x000C) y vuelve la RAM
	push af			;8e65
	push hl			;8e66
	call pagina0_ram		;8e67   ; pagina0_ram: Pone en la pagina 0 la ranura de 8977 (la RAM)
	pop hl			;8e6a
	pop af			;8e6b
	call 0000ch		;8e6c   ; BIOS RDSLT - Reads the value of an address in another slot
	push af			;8e6f
	push hl			;8e70
	call pagina0_bios		;8e71   ; pagina0_bios: Pone en la pagina 0 la ranura de 897B (la BIOS)
	pop hl			;8e74
	pop af			;8e75
	ret			;8e76
wrslt_ram:		; WRSLT en la RAM de la pagina 0: pone la BIOS, llama a la de verdad (0x0014) y vuelve la RAM
	push af			;8e77
	push hl			;8e78
	call pagina0_ram		;8e79   ; pagina0_ram: Pone en la pagina 0 la ranura de 8977 (la RAM)
	pop hl			;8e7c
	pop af			;8e7d
	call 00014h		;8e7e   ; BIOS WRSLT - Writes a value to an address in another slot
	push af			;8e81
	push hl			;8e82
	call pagina0_bios		;8e83   ; pagina0_bios: Pone en la pagina 0 la ranura de 897B (la BIOS)
	pop hl			;8e86
	pop af			;8e87
	ret			;8e88
musica_copia:		; Copia la cancion A (0-6) de la ROM a 0x3000 (4 KB) para el motor: cada una de una pagina y un sitio (p04/p05/p06)
	ld (08dbeh),a		;8e89   ; 0x8DBE cancion copiada
	dec a			;8e8c
	jp z,L_8EB5		;8e8d
	dec a			;8e90
	jp z,L_8ECA		;8e91
	dec a			;8e94
	jp z,L_8EDF		;8e95
	dec a			;8e98
	jp z,L_8EF0		;8e99
	dec a			;8e9c
	jp z,L_8F01		;8e9d
	dec a			;8ea0
	jp z,L_8F16		;8ea1
	ld a,005h		;8ea4   ; 0 (y la de por defecto): p05:53E0
	ld (06000h),a		;8ea6
	ld hl,053e0h		;8ea9
	ld de,03000h		;8eac
	ld bc,01000h		;8eaf
	ldir		;8eb2
	ret			;8eb4
L_8EB5:
	ld a,005h		;8eb5   ; 1: p05:49F0 (sigue en p06)
	ld (06000h),a		;8eb7
	inc a			;8eba
	ld (06800h),a		;8ebb
	ld hl,049f0h		;8ebe
	ld de,03000h		;8ec1
	ld bc,01000h		;8ec4
	ldir		;8ec7
	ret			;8ec9
L_8ECA:
	ld a,003h		;8eca   ; 2: p03:5B20 (sigue en p04)
	ld (06000h),a		;8ecc
	inc a			;8ecf
	ld (06800h),a		;8ed0
	ld hl,05b20h		;8ed3
	ld de,03000h		;8ed6
	ld bc,01000h		;8ed9
	ldir		;8edc
	ret			;8ede
L_8EDF:
	ld a,004h		;8edf   ; 3: p04:5340
	ld (06000h),a		;8ee1
	ld hl,05340h		;8ee4
	ld de,03000h		;8ee7
	ld bc,01000h		;8eea
	ldir		;8eed
	ret			;8eef
L_8EF0:
	ld a,004h		;8ef0   ; 4: p04:4830
	ld (06000h),a		;8ef2
	ld hl,04830h		;8ef5
	ld de,03000h		;8ef8
	ld bc,01000h		;8efb
	ldir		;8efe
	ret			;8f00
L_8F01:
	ld a,004h		;8f01   ; 5: p04:5AF0 (sigue en p05)
	ld (06000h),a		;8f03
	inc a			;8f06
	ld (06800h),a		;8f07
	ld hl,05af0h		;8f0a
	ld de,03000h		;8f0d
	ld bc,01000h		;8f10
	ldir		;8f13
	ret			;8f15
L_8F16:
	ld a,005h		;8f16   ; 6: p05:4230
	ld (06000h),a		;8f18
	ld hl,04230h		;8f1b
	ld de,03000h		;8f1e
	ld bc,01000h		;8f21
	ldir		;8f24
	ret			;8f26
vacia_8f27:		; `ret` sin mas (SIN LLAMAR): una funcion vacia
	ret			;8f27
vacia_8f28:		; `ret` sin mas (SIN LLAMAR)
	ret			;8f28
vram_a_c000:		; Copia 4 KB de la VRAM (bloque A - 1, de 16 en 16 lineas) a 0xC000 (SIN LLAMAR)
	dec a			;8f29
	add a,a			;8f2a
	add a,a			;8f2b
	add a,a			;8f2c
	add a,a			;8f2d
	ld h,a			;8f2e
	ld l,000h		;8f2f
	xor a			;8f31
	call vram_lee_dir		;8f32   ; vram_lee_dir: Direccion de VRAM para LEER
	ld bc,(08941h)		;8f35   ; 0x8941 argumento de prepara_vdp
	ld hl,0c000h		;8f39
	ld d,010h		;8f3c
L_8F3E:
	ld b,000h		;8f3e
L_8F40:
	in a,(c)		;8f40   ; de la VRAM a la RAM, 256 bytes
	ld (hl),a			;8f42
	inc hl			;8f43
	djnz L_8F40		;8f44
	dec d			;8f46   ; 16 tandas: 4 KB
	jp nz,L_8F3E		;8f47
	ret			;8f4a

; ----------------------------------------------------------------------
; DATOS ret_suelto: Un `ret` al que no se llega (entre dos funciones vacias)
;   0x8f4b..0x8f4c  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; 8f4b

; ======================================================================
; CODIGO 0x8f4c..0x8fbd  (113 bytes)
; ======================================================================


musica_desde_vram:		; Version de musica_pon con la cancion copiada de la VRAM (8F28) (SIN LLAMAR)
	di			;8f4c
	call interrupcion_off		;8f4d   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	ld a,(09422h)		;8f50   ; 0x9422 cancion
	or a			;8f53
	jp z,musica_calla		;8f54   ; musica_calla: Orden 1 al motor
	call vacia_8f28		;8f57   ; vacia_8f28: `ret` sin mas (SIN LLAMAR)
	xor a			;8f5a
	call 01000h		;8f5b   ; entrada_orden: Una orden al motor en A (BC el dato)
	xor a			;8f5e
	ld hl,01003h		;8f5f
	call cadena_pon		;8f62   ; cadena_pon: Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion
	call interrupcion_on		;8f65   ; interrupcion_on: El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1
	ei			;8f68
	ld bc,03000h		;8f69
	ld a,007h		;8f6c
	call 01000h		;8f6e   ; entrada_orden: Una orden al motor en A (BC el dato)
	ld bc,00000h		;8f71
	ld a,010h		;8f74
	call 01000h		;8f76   ; entrada_orden: Una orden al motor en A (BC el dato)
	ret			;8f79
L_8F7A:
	ret			;8f7a
L_8F7B:
	ret			;8f7b
L_8F7C:
	ret			;8f7c
musica_desde_ram:		; Version de musica_pon con la cancion copiada de la RAM (A * 0x1000 -> 0xC000) (SIN LLAMAR)
	di			;8f7d
	call interrupcion_off		;8f7e   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	ld a,(09422h)		;8f81   ; 0x9422 cancion
	or a			;8f84
	jp z,musica_calla		;8f85   ; musica_calla: Orden 1 al motor
	dec a			;8f88
	jp z,musica_calla		;8f89   ; musica_calla: Orden 1 al motor
	add a,a			;8f8c
	add a,a			;8f8d
	add a,a			;8f8e
	add a,a			;8f8f
	ld de,0c000h		;8f90
	ld h,a			;8f93
	ld l,000h		;8f94
	ld bc,01000h		;8f96
	ldir		;8f99
	xor a			;8f9b
	call 01000h		;8f9c   ; entrada_orden: Una orden al motor en A (BC el dato)
	xor a			;8f9f
	ld hl,01003h		;8fa0
	call cadena_pon		;8fa3   ; cadena_pon: Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion
	call interrupcion_on		;8fa6   ; interrupcion_on: El gancho (0x0038 y H.TIMI a 8324) y el bit IE0 de R#1
	ei			;8fa9
	ld bc,03000h		;8faa
	ld a,007h		;8fad
	call 01000h		;8faf   ; entrada_orden: Una orden al motor en A (BC el dato)
	ld bc,00000h		;8fb2
	ld a,010h		;8fb5
	call 01000h		;8fb7   ; entrada_orden: Una orden al motor en A (BC el dato)
	ret			;8fba
L_8FBB:
	ret			;8fbb
L_8FBC:
	ret			;8fbc

; ----------------------------------------------------------------------
; DATOS marcos_eleccion: Los recuadros que se mueven en la pantalla de
;   eleccion: tabla de 2 punteros y sus posiciones (X, Y) de origen y destino
;   0x8fbd..0x8fe1  (36 bytes)
DATA_marcos_eleccion:
	defb 0c1h,08fh,0d5h,08fh,02fh,01dh,02fh,030h,02fh,043h,02fh,056h,02fh,069h,040h,01dh	; 8fbd  ...././0/C/V/i@.
	defb 040h,030h,040h,043h,040h,056h,040h,069h,02fh,0a2h,02fh,0b5h,02fh,0c8h,040h,0a2h	; 8fcd  @0@C@V@i/././.@.
	defb 040h,0b5h,040h,0c8h	; 8fdd

; ======================================================================
; CODIGO 0x8fe1..0x909d  (188 bytes)
; ======================================================================


marco_pon:		; Pinta el recuadro L (de la tabla 8FBD) en la casilla E de la pantalla de eleccion: HMMM 0x13 x 0x11 desde la copia escondida
	push de			;8fe1
	ld de,08fbdh		;8fe2
	sla l		;8fe5
	add hl,de			;8fe7
	ld e,(hl)			;8fe8   ; DE = la palabra de (HL)
	inc hl			;8fe9
	ld d,(hl)			;8fea
	pop hl			;8feb
	sla l		;8fec
	add hl,de			;8fee
	ld e,(hl)			;8fef   ; DE = la palabra de (HL)
	inc hl			;8ff0
	ld d,(hl)			;8ff1
	pop bc			;8ff2
	pop hl			;8ff3
	push bc			;8ff4
	ld b,013h		;8ff5
	ld c,011h		;8ff7
	call hmmm_01		;8ff9   ; hmmm_01: HMMM (0xD0) copia un rectangulo de VRAM a VRAM
	ret			;8ffc
marco_guarda:		; Guarda lo que tapa el recuadro (HMMM al reves)
	push de			;8ffd
	ld de,08fbdh		;8ffe
	sla l		;9001
	add hl,de			;9003
	ld e,(hl)			;9004   ; DE = la palabra de (HL)
	inc hl			;9005
	ld d,(hl)			;9006
	pop hl			;9007
	sla l		;9008
	add hl,de			;900a
	ld e,(hl)			;900b   ; DE = la palabra de (HL)
	inc hl			;900c
	ld d,(hl)			;900d
	pop bc			;900e
	pop hl			;900f
	push bc			;9010
	ex de,hl			;9011
	ld b,013h		;9012
	ld c,011h		;9014
	call hmmm		;9016   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	ret			;9019
marco_borra:		; Borra el recuadro L de la casilla E (HMMV con el byte 0x22)
	push de			;901a
	ld de,08fbdh		;901b
	sla l		;901e
	add hl,de			;9020
	ld e,(hl)			;9021   ; DE = la palabra de (HL)
	inc hl			;9022
	ld d,(hl)			;9023
	pop hl			;9024
	sla l		;9025
	add hl,de			;9027
	ld e,(hl)			;9028   ; DE = la palabra de (HL)
	inc hl			;9029
	ld d,(hl)			;902a
	ld b,013h		;902b
	ld c,011h		;902d
	ld l,082h		;902f
	ld a,022h		;9031
	call hmmv		;9033   ; hmmv: HMMV
	ret			;9036
imagen_eleccion:		; La imagen de la pantalla de eleccion a la VRAM: de p08:568F (0x2971 bytes), p0A-p0B (0x4000) y p0C (0x8F), cada byte con los nibbles cambiados de sitio y duplicados (907D)
	ld bc,(08945h)		;9037   ; el puerto de datos del VDP
	ld a,c			;903b
	ld (09089h),a		;903c   ; parcheado en los dos `out` de imagen_cruda
	ld (09094h),a		;903f   ; 0x9094 variable de imagen_eleccion
	ld a,040h		;9042   ; VRAM 0x00000 para escribir
	ld hl,00000h		;9044
	call vram_escribe_dir		;9047   ; vram_escribe_dir: Direccion de VRAM para ESCRIBIR
	ld a,008h		;904a   ; paginas 8 y 9 en 0x4000-0x7FFF
	ld (06000h),a		;904c
	inc a			;904f
	ld (06800h),a		;9050
	ld hl,0568fh		;9053
	ld de,02971h		;9056
	call imagen_cruda		;9059   ; imagen_cruda: Manda DE bytes de HL a la VRAM (puerto 0x98, parcheado en 9089 y 9094)
	ld a,00ah		;905c   ; paginas 0x0A y 0x0B
	ld (06000h),a		;905e
	inc a			;9061
	ld (06800h),a		;9062
	ld hl,04000h		;9065
	ld de,04000h		;9068
	call imagen_cruda		;906b   ; imagen_cruda: Manda DE bytes de HL a la VRAM (puerto 0x98, parcheado en 9089 y 9094)
	ld a,00ch		;906e   ; pagina 0x0C
	ld (06000h),a		;9070
	ld hl,04000h		;9073
	ld de,0008fh		;9076
	call imagen_cruda		;9079   ; imagen_cruda: Manda DE bytes de HL a la VRAM (puerto 0x98, parcheado en 9089 y 9094)
	ret			;907c
imagen_cruda:		; Manda DE bytes de HL a la VRAM (puerto 0x98, parcheado en 9089 y 9094): cada byte da dos (nibble alto doble y nibble bajo doble)
	ld a,(hl)			;907d   ; un byte de la ROM
	inc hl			;907e
	ld b,a			;907f
	and 0f0h		;9080   ; nibble alto
	ld c,a			;9082
	rrca			;9083   ; doble: los dos puntos del mismo color
	rrca			;9084
	rrca			;9085
	rrca			;9086
	or c			;9087
	out (000h),a		;9088   ; a la VRAM
	ld a,b			;908a   ; nibble bajo, doble
	and 00fh		;908b
	ld c,a			;908d
	rlca			;908e
	rlca			;908f
	rlca			;9090
	rlca			;9091
	or c			;9092
	out (000h),a		;9093   ; a la VRAM
	dec de			;9095   ; hasta acabar DE bytes
	ld a,d			;9096
	or e			;9097
	jp nz,imagen_cruda		;9098   ; imagen_cruda: Manda DE bytes de HL a la VRAM (puerto 0x98, parcheado en 9089 y 9094)
	ret			;909b
vacia_909c:		; `ret` (SIN LLAMAR)
	ret			;909c

; ----------------------------------------------------------------------
; DATOS vacia_hueco: Dos ceros entre funciones vacias
;   0x909d..0x909f  (2 bytes)
DATA_vacia_hueco:
	defb 000h,000h	; 909d

; ======================================================================
; CODIGO 0x909f..0x90a2  (3 bytes)
; ======================================================================


vacia_909f:		; `ret` (SIN LLAMAR)
	ret			;909f
vacia_90a0:		; `ret` (SIN LLAMAR)
	ret			;90a0
vacia_90a1:		; `ret` (SIN LLAMAR)
	ret			;90a1

; ----------------------------------------------------------------------
; DATOS vacia_hueco2: Ceros entre funciones vacias
;   0x90a2..0x90a6  (4 bytes)
DATA_vacia_hueco2:
	defb 000h,000h,000h,000h	; 90a2

; ======================================================================
; CODIGO 0x90a6..0x9193  (237 bytes)
; ======================================================================


vacia_90a6:		; `ret` (SIN LLAMAR)
	ret			;90a6
imagen_titulo:		; La imagen de la presentacion a la VRAM: p07-p08 desde 4000, 0x366D bytes en RLE de 4 bits (90C6)
	ld bc,(08945h)		;90a7   ; 0x8945 variable de dibujo1bit_a_vram, imagen_eleccion, imagen_final_ronda
	ld a,c			;90ab
	ld (L_90DE+1),a		;90ac
	ld a,040h		;90af
	ld hl,00000h		;90b1
	call vram_escribe_dir		;90b4   ; vram_escribe_dir: Direccion de VRAM para ESCRIBIR
	ld a,007h		;90b7
	ld (06000h),a		;90b9
	inc a			;90bc
	ld (06800h),a		;90bd
	ld hl,04000h		;90c0
	ld de,0366dh		;90c3
imagen_rle:		; RLE de un byte: nibble bajo = color (doble: 2 puntos), nibble alto = cuantas veces (0 = 16); DE bytes de HL al puerto 0x98 (parcheado en 90DF)
	ld a,(hl)			;90c6   ; un byte: cuenta y color
	inc hl			;90c7
	ld b,a			;90c8
	and 00fh		;90c9   ; el color, en los dos puntos del byte
	ld c,a			;90cb
	rlca			;90cc
	rlca			;90cd
	rlca			;90ce
	rlca			;90cf
	or c			;90d0
	srl b		;90d1   ; la cuenta (nibble alto)
	srl b		;90d3
	srl b		;90d5
	srl b		;90d7
	jp nz,L_90DE		;90d9   ; 0 = 16
	ld b,010h		;90dc
L_90DE:
	out (000h),a		;90de   ; ese byte, B veces
	djnz L_90DE		;90e0
	dec de			;90e2   ; hasta acabar DE
	ld a,d			;90e3
	or e			;90e4
	jp nz,imagen_rle		;90e5   ; imagen_rle: RLE de un byte
	ret			;90e8
imagen_partida:		; La pantalla de la partida a la VRAM: p0C-p0D desde 408F (0x3F71) y p0E desde 4000 (0x1508), en RLE de dos colores por byte (911C)
	ld bc,(08945h)		;90e9   ; 0x8945 variable de dibujo1bit_a_vram, imagen_eleccion, imagen_final_ronda
	ld a,c			;90ed
	ld (09164h),a		;90ee   ; 0x9164 variable de imagen_partida
	ld a,040h		;90f1
	ld hl,00000h		;90f3
	call vram_escribe_dir		;90f6   ; vram_escribe_dir: Direccion de VRAM para ESCRIBIR
	di			;90f9
	ld a,00ch		;90fa
	ld (06000h),a		;90fc
	inc a			;90ff
	ld (06800h),a		;9100
	ld hl,0408fh		;9103
	ld de,03f71h		;9106
	call imagen_rle2		;9109   ; imagen_rle2: RLE con la pareja de colores y la cuenta en el mismo byte (nibble bajo = cuantas
	ld a,00eh		;910c
	ld (06000h),a		;910e
	ld hl,04000h		;9111
	ld de,01508h		;9114
	call imagen_rle2		;9117   ; imagen_rle2: RLE con la pareja de colores y la cuenta en el mismo byte (nibble bajo = cuantas
	ei			;911a
	ret			;911b
imagen_rle2:		; RLE con la pareja de colores y la cuenta en el mismo byte (nibble bajo = cuantas, 0 = 16; alto = color); escribe en el puerto parcheado en 9160
	ld b,(hl)			;911c   ; el primer byte
	inc hl			;911d
	ld a,b			;911e
	and 00fh		;911f   ; el color (nibble bajo)
	ld c,a			;9121
	ld a,b			;9122   ; la cuenta y el otro color
	rrca			;9123
	rrca			;9124
	rrca			;9125
	rrca			;9126
	ld b,a			;9127
	and 0f0h		;9128
	ld (L_9136+1),a		;912a   ; el color, parcheado en el `ld a,n` de 9136
	ld a,b			;912d   ; la cuenta: 0 = 16
	and 00fh		;912e
	ld b,a			;9130
	jp nz,L_9136		;9131
	ld b,010h		;9134
L_9136:
	ld a,000h		;9136   ; el color de la tanda (parcheado)
	ld (L_9160+1),a		;9138   ; y en el `out` de 9160
	djnz L_9160		;913b   ; la tanda
	dec e			;913d   ; DE bytes en total
	jp nz,L_9146		;913e
	dec d			;9141
	jp p,L_9146		;9142
	ret			;9145
L_9146:
	ld b,(hl)			;9146   ; el byte siguiente, igual
	inc hl			;9147   ; el color (nibble bajo)
	ld a,b			;9148
	and 00fh		;9149
	ld c,a			;914b
	ld a,b			;914c   ; la cuenta y el otro color
	rrca			;914d
	rrca			;914e
	rrca			;914f
	rrca			;9150
	ld b,a			;9151
	and 0f0h		;9152
	ld (L_9136+1),a		;9154   ; el color de la tanda siguiente, parcheado en 9136
	ld a,b			;9157
	and 00fh		;9158
	ld b,a			;915a
	jp nz,L_9160		;915b   ; la cuenta: 0 = 16
	ld b,010h		;915e
L_9160:
	ld a,000h		;9160   ; (el `out` se completa con el color: el byte se escribe B veces)
	or c			;9162
	out (000h),a		;9163
	djnz L_9136		;9165
	dec e			;9167
	jp nz,imagen_rle2		;9168   ; imagen_rle2: RLE con la pareja de colores y la cuenta en el mismo byte (nibble bajo = cuantas
	dec d			;916b
	jp p,imagen_rle2		;916c   ; imagen_rle2: RLE con la pareja de colores y la cuenta en el mismo byte (nibble bajo = cuantas
	ret			;916f
imagen_final_ronda:		; La imagen del final de ronda a la VRAM: p0E-p0F desde 5510, 0x26D4 bytes en RLE (90C6)
	ld bc,(08945h)		;9170   ; 0x8945 variable de dibujo1bit_a_vram, imagen_eleccion, imagen_final_ronda
	ld a,c			;9174
	ld (L_90DE+1),a		;9175
	ld a,040h		;9178
	ld hl,00000h		;917a
	call vram_escribe_dir		;917d   ; vram_escribe_dir: Direccion de VRAM para ESCRIBIR
	ld a,00eh		;9180
	ld (06000h),a		;9182
	inc a			;9185
	ld (06800h),a		;9186
	ld hl,05510h		;9189
	ld de,026d4h		;918c
	call imagen_rle		;918f   ; imagen_rle: RLE de un byte
	ret			;9192

; ----------------------------------------------------------------------
; DATOS rand_hueco: Un byte sin uso
;   0x9193..0x9194  (1 bytes)
DATA_rand_hueco:
	defb 000h	; 9193

; ======================================================================
; CODIGO 0x9194..0x9199  (5 bytes)
; ======================================================================


rand:		; rand(HL) del juego: un numero de 0 a HL - 1 (c_rand)
	call c_rand		;9194   ; c_rand: rand(HL)
	ret			;9197
vacia_9198:		; `ret` (SIN LLAMAR)
	ret			;9198

; ----------------------------------------------------------------------
; DATOS letra_vars: Argumentos de letra_pinta (9199 texto, 919B posicion, 919D
;   color) y huecos
;   0x9199..0x91df  (70 bytes)
DATA_letra_vars:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9199  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 91a9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 91b9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 91c9  ................
	defb 000h,000h,000h,000h,000h,000h	; 91d9

; ======================================================================
; CODIGO 0x91df..0x928f  (176 bytes)
; ======================================================================


letra_pinta:		; Pinta la letra de (pila) en la posicion DE con el color HL: la copia de la fuente escondida en la VRAM (Y 0xDC o 0xE4) a un sitio de trabajo (F8D4), le cambia el color (HMMV con operacion) y la pone en DE (8 x 8)
	ld (0919dh),hl		;91df   ; 0x919D argumento de letra_pinta
	ld (0919bh),de		;91e2   ; 0x919B argumento de letra_pinta
	pop bc			;91e6
	pop hl			;91e7
	ld (09199h),hl		;91e8   ; 0x9199 argumento de letra_pinta
	push bc			;91eb
	ld a,(hl)			;91ec
	sub 020h		;91ed   ; de 0x20 a 0x3F: fila 0xDC de la fuente
	cp 020h		;91ef
	jp nc,L_91FD		;91f1
	add a,a			;91f4
	add a,a			;91f5
	add a,a			;91f6
	ld d,a			;91f7
	ld e,0dch		;91f8
	jp L_9205		;91fa
L_91FD:
	sub 020h		;91fd   ; de 0x40 en adelante: fila 0xE4
	add a,a			;91ff
	add a,a			;9200
	add a,a			;9201
	ld d,a			;9202
	ld e,0e4h		;9203
L_9205:
	ld a,(0919dh)		;9205   ; 0x919D argumento de letra_pinta
	ld b,a			;9208
	add a,a			;9209
	add a,a			;920a
	add a,a			;920b
	add a,a			;920c
	add a,b			;920d
	ld (0919dh),a		;920e   ; 0x919D argumento de letra_pinta
	ld b,008h		;9211
	ld c,008h		;9213
	ld hl,0f8d4h		;9215
	call hmmm_11		;9218   ; a la zona de trabajo
	ld de,0f8d4h		;921b
	ld b,008h		;921e
	ld c,b			;9220
	ld a,(0919dh)		;9221   ; 0x919D argumento de letra_pinta
	ld l,081h		;9224
	call hmmv_atras		;9226   ; el color: HMMV con la operacion logica 1 (AND)
	ld de,0f8d4h		;9229
	ld b,008h		;922c
	ld c,008h		;922e
	ld hl,(0919bh)		;9230   ; 0x919B argumento de letra_pinta
	call hmmm		;9233   ; a la pantalla
	ret			;9236
letra_pinta7:		; Como letra_pinta, con letras de 7 puntos de ancho
	ld (0919dh),hl		;9237   ; 0x919D argumento de letra_pinta
	ld (0919bh),de		;923a   ; 0x919B argumento de letra_pinta
	pop bc			;923e
	pop hl			;923f
	ld (09199h),hl		;9240   ; 0x9199 argumento de letra_pinta
	push bc			;9243
	ld a,(hl)			;9244
	sub 020h		;9245
	cp 020h		;9247
	jp nc,L_9255		;9249
	add a,a			;924c
	add a,a			;924d
	add a,a			;924e
	ld d,a			;924f
	ld e,0dch		;9250
	jp L_925D		;9252
L_9255:
	sub 020h		;9255   ; de 0x40 en adelante: la fila 0xE4 de la fuente
	add a,a			;9257
	add a,a			;9258
	add a,a			;9259
	ld d,a			;925a
	ld e,0e4h		;925b
L_925D:
	ld a,(0919dh)		;925d   ; 0x919D argumento de letra_pinta
	ld b,a			;9260
	add a,a			;9261
	add a,a			;9262
	add a,a			;9263
	add a,a			;9264
	add a,b			;9265
	ld (0919dh),a		;9266   ; 0x919D argumento de letra_pinta
	ld b,008h		;9269
	ld c,008h		;926b
	ld hl,0f8d4h		;926d
	call hmmm_11		;9270   ; hmmm_11: HMMM (0xD0) hacia la izquierda y arriba
	ld de,0f8d4h		;9273
	ld b,008h		;9276
	ld c,b			;9278
	ld a,(0919dh)		;9279   ; 0x919D argumento de letra_pinta
	ld l,081h		;927c
	call hmmv_atras		;927e   ; hmmv_atras: HMMV (0x0C... A = 1
	ld de,0f8d4h		;9281
	ld b,007h		;9284
	ld c,008h		;9286
	ld hl,(0919bh)		;9288   ; 0x919B argumento de letra_pinta
	call hmmm		;928b   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	ret			;928e

; ----------------------------------------------------------------------
; DATOS letra_hueco: Un byte sin uso
;   0x928f..0x9290  (1 bytes)
DATA_letra_hueco:
	defb 0ebh	; 928f

; ======================================================================
; CODIGO 0x9290..0x931b  (139 bytes)
; ======================================================================


pinta_bloque:		; Pinta el bloque L (los cuadros de 8 x 8 de las piezas, guardados en la fila 0xD4 de la VRAM) en la posicion DE: HMMM
	ld a,l			;9290   ; la X del bloque en la fila escondida: L * 8
	add a,a			;9291
	add a,a			;9292
	add a,a			;9293
	ld h,a			;9294
	ld l,0d4h		;9295   ; la Y: 0xD4
	ld b,008h		;9297   ; 8 x 8
	ld c,b			;9299
	ex de,hl			;929a
	call hmmm		;929b   ; HMMM a DE
	ret			;929e
bloques_a_vram:		; Los 9 bloques de las piezas (p06, puntero en 6200) a la VRAM, fila 0xD4: 3 planos de color cada uno
	ld hl,06200h		;929f
	ld e,(hl)			;92a2   ; DE = la palabra de (HL)
	inc hl			;92a3
	ld d,(hl)			;92a4
	ld b,009h		;92a5
	ld hl,000d4h		;92a7
	ex de,hl			;92aa
L_92AB:
	push bc			;92ab
	push hl			;92ac
	push de			;92ad
	ld a,010h		;92ae
	ld b,h			;92b0
	ld c,l			;92b1
	ld hl,0e000h		;92b2
	call pinta_3planos		;92b5   ; pinta_3planos: Monta un dibujo de 3 planos (colores 1, 2, 4) desde HL a 4 bits por punto
	pop de			;92b8   ; quita de la pila el argumento que se le paso
	push de			;92b9
	ld b,008h		;92ba
	ld c,b			;92bc
	ld hl,0e000h		;92bd
	call hmmc_lento		;92c0   ; hmmc_lento: HMMC con la orden 0xF0 (A = 1
	pop de			;92c3   ; quita de la pila el argumento que se le paso
	ld a,008h		;92c4
	add a,d			;92c6
	ld d,a			;92c7
	pop hl			;92c8
	ld bc,00030h		;92c9
	add hl,bc			;92cc
	pop bc			;92cd
	djnz L_92AB		;92ce
	ret			;92d0
fuente_a_vram2:		; Las letras (p06, puntero en 6202) a la VRAM: 32 en la fila 0xDC y 32 en la 0xE4, con los colores 0xF y 0
	ld hl,06202h		;92d1
	ld e,(hl)			;92d4   ; DE = la palabra de (HL)
	inc hl			;92d5
	ld d,(hl)			;92d6
	ld b,020h		;92d7
	ld hl,000dch		;92d9
	push de			;92dc
	ex de,hl			;92dd
	call fuente_letras		;92de   ; fuente_letras: B letras de 8 bytes desde DE a la VRAM en HL, expandidas a 4 bits por punto
	pop de			;92e1   ; quita de la pila el argumento que se le paso
	ld hl,00200h		;92e2
	add hl,de			;92e5
	ex de,hl			;92e6
	ld b,020h		;92e7
	ld hl,000e4h		;92e9
	ex de,hl			;92ec
	call fuente_letras		;92ed   ; fuente_letras: B letras de 8 bytes desde DE a la VRAM en HL, expandidas a 4 bits por punto
	ret			;92f0
fuente_letras:		; B letras de 8 bytes desde DE a la VRAM en HL, expandidas a 4 bits por punto
	push bc			;92f1
	push hl			;92f2
	push de			;92f3
	ld a,010h		;92f4
	ld b,h			;92f6
	ld c,l			;92f7
	ld hl,0e000h		;92f8
	ld de,0f00fh		;92fb
	call expande		;92fe   ; expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	pop de			;9301   ; quita de la pila el argumento que se le paso
	push de			;9302
	ld b,008h		;9303
	ld c,008h		;9305
	ld hl,0e000h		;9307
	call hmmc_lento		;930a   ; hmmc_lento: HMMC con la orden 0xF0 (A = 1
	pop de			;930d   ; quita de la pila el argumento que se le paso
	ld a,008h		;930e
	add a,d			;9310
	ld d,a			;9311
	pop hl			;9312
	ld bc,00010h		;9313
	add hl,bc			;9316
	pop bc			;9317
	djnz fuente_letras		;9318
	ret			;931a

; ----------------------------------------------------------------------
; DATOS cuadros: La cuenta de cuadros (la interrupcion la sube)
;   0x931b..0x931c  (1 bytes)
DATA_cuadros:
	defb 000h	; 931b

; ======================================================================
; CODIGO 0x931c..0x9333  (23 bytes)
; ======================================================================


reloj:		; En la cadena de la interrupcion (ranura 2): cuadros + 1 y el reloj del juego (9333) + 9, hasta 0x7FFF
	push hl			;931c
	push af			;931d
	ld hl,0931bh		;931e   ; 0x931B cuadros
	inc (hl)			;9321
	ld hl,(09333h)		;9322   ; 0x9333 reloj (+9 por cuadro)
	ld de,00009h		;9325
	add hl,de			;9328
	ld a,h			;9329
	and 07fh		;932a
	ld h,a			;932c
	ld (09333h),hl		;932d   ; 0x9333 reloj (+9 por cuadro)
	pop af			;9330
	pop hl			;9331
	ret			;9332

; ----------------------------------------------------------------------
; DATOS reloj_var: El reloj del juego: +9 por cuadro; la partida espera a que
;   llegue a la espera por fila (D29A)
;   0x9333..0x9335  (2 bytes)
DATA_reloj_var:
	defb 000h,000h	; 9333

; ======================================================================
; CODIGO 0x9335..0x933b  (6 bytes)
; ======================================================================


cuelgue2:		; `jr $`: un bucle sin salida (SIN LLAMAR)
	jr cuelgue2		;9335
vacia_9337:		; `ret` (SIN LLAMAR)
	ret			;9337
vacia_9338:		; `ret` (SIN LLAMAR)
	ret			;9338
vacia_9339:		; `ret` (SIN LLAMAR)
	ret			;9339
vacia_933a:		; `ret` (SIN LLAMAR)
	ret			;933a

; ----------------------------------------------------------------------
; DATOS numero_buffer: La cifra en texto que pintan los marcadores (933B, 30
;   bytes)
;   0x933b..0x9359  (30 bytes)
DATA_numero_buffer:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 933b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 934b  ..............

; ======================================================================
; CODIGO 0x9359..0x9408  (175 bytes)
; ======================================================================


espera_o_tecla:		; Espera HL * 100 vueltas; vuelve 1 en cuanto se pulsa algo, 0 si no
	ld (09fb3h),hl		;9359   ; 0x9FB3 argumento de espera_o_tecla
	ld hl,00000h		;935c
	ld (09fb9h),hl		;935f   ; 0x9FB9 argumento de espera_o_tecla
	ld hl,00000h		;9362
	ld (09fb5h),hl		;9365   ; 0x9FB5 argumento de espera_o_tecla
	jp L_9372		;9368
L_936B:
	ld hl,(09fb5h)		;936b   ; 0x9FB5 argumento de espera_o_tecla
	inc hl			;936e
	ld (09fb5h),hl		;936f   ; 0x9FB5 argumento de espera_o_tecla
L_9372:
	ld de,(09fb5h)		;9372   ; 0x9FB5 argumento de espera_o_tecla
	ld hl,00064h		;9376
	call c_ugt		;9379   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_93B7		;937c
	ld hl,00000h		;937f
	ld (09fb7h),hl		;9382   ; 0x9FB7 variable de espera_o_tecla
	jp L_938F		;9385
L_9388:
	ld hl,(09fb7h)		;9388   ; 0x9FB7 variable de espera_o_tecla
	inc hl			;938b
	ld (09fb7h),hl		;938c   ; 0x9FB7 variable de espera_o_tecla
L_938F:
	ld de,(09fb7h)		;938f   ; 0x9FB7 variable de espera_o_tecla
	ld hl,(09fb3h)		;9393   ; 0x9FB3 argumento de espera_o_tecla
	call c_ugt		;9396   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_939F		;9399
	jp L_9388		;939c
L_939F:
	call tecla_alguna		;939f   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;93a2
	call c_ne		;93a5   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_93B4		;93a8
	ld hl,00001h		;93ab
	ld (09fb9h),hl		;93ae   ; 0x9FB9 argumento de espera_o_tecla
	jp L_93B7		;93b1
L_93B4:
	jp L_936B		;93b4
L_93B7:
	ld hl,(09fb9h)		;93b7   ; 0x9FB9 argumento de espera_o_tecla
	ret			;93ba
espera_vueltas:		; Espera HL * 100 vueltas (sin mirar el teclado)
	ld (09fbbh),hl		;93bb   ; 0x9FBB argumento de espera_vueltas
	ld hl,00000h		;93be
	ld (09fc1h),hl		;93c1   ; 0x9FC1 argumento de espera_vueltas
	ld hl,00000h		;93c4
	ld (09fbdh),hl		;93c7   ; 0x9FBD argumento de espera_vueltas
	jp L_93D4		;93ca
L_93CD:
	ld hl,(09fbdh)		;93cd   ; 0x9FBD argumento de espera_vueltas
	inc hl			;93d0
	ld (09fbdh),hl		;93d1   ; 0x9FBD argumento de espera_vueltas
L_93D4:
	ld de,(09fbdh)		;93d4   ; 0x9FBD argumento de espera_vueltas
	ld hl,00064h		;93d8
	call c_ugt		;93db   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9404		;93de
	ld hl,00000h		;93e1
	ld (09fbfh),hl		;93e4   ; 0x9FBF variable de espera_vueltas
	jp L_93F1		;93e7
L_93EA:
	ld hl,(09fbfh)		;93ea   ; 0x9FBF variable de espera_vueltas
	inc hl			;93ed
	ld (09fbfh),hl		;93ee   ; 0x9FBF variable de espera_vueltas
L_93F1:
	ld de,(09fbfh)		;93f1   ; 0x9FBF variable de espera_vueltas
	ld hl,(09fbbh)		;93f5   ; 0x9FBB argumento de espera_vueltas
	call c_ugt		;93f8   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9401		;93fb
	jp L_93EA		;93fe
L_9401:
	jp L_93CD		;9401
L_9404:
	ld hl,(09fc1h)		;9404   ; 0x9FC1 argumento de espera_vueltas
	ret			;9407

; ----------------------------------------------------------------------
; DATOS musica_vars: Variables de la musica: 9420 la pantalla puesta (0x24 la
;   de partida), 9422 la cancion elegida, 9424 la tabla de entradas del motor
;   (1000, 1003, 1006)
;   0x9408..0x942c  (36 bytes)
DATA_musica_vars:
	defb 00ah,094h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9408  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,026h,094h,000h,010h	; 9418  ............&...
	defb 003h,010h,006h,010h	; 9428

; ======================================================================
; CODIGO 0x942c..0x9597  (363 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Pantallas de la partida: GAME OVER, pausa, efectos, marcadores, final de ronda =====
; ----------------------------------------------------------------------
game_over:		; GAME OVER: ventanas en el centro y las letras de "GAME  OVER" saliendo una a una con colores que cambian, hasta que se pulse algo o pasen 30 esperas
	ld hl,00000h		;942c
	call puntos_suma		;942f   ; puntos_suma: Suma HL a la puntuacion
	ld de,00002h		;9432
	ld hl,00008h		;9435
	call c_mul32		;9438   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;943b
	ld de,00002h		;943c
	ld hl,0000ah		;943f
	call c_mul32		;9442   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	inc hl			;9445
	inc hl			;9446
	inc hl			;9447
	ld de,00009h		;9448
	add hl,de			;944b
	ld de,00005h		;944c
	ex de,hl			;944f
	call puntos_pinta		;9450   ; puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ld hl,0000ah		;9453   ; una ventana de color 10
	push hl			;9456
	ld hl,00007h		;9457
	push hl			;945a
	ld hl,0000ch		;945b
	push hl			;945e
	ld de,00005h		;945f
	ld hl,00011h		;9462
	call ventana_abre		;9465   ; ventana_abre: Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila)
	ld hl,0000bh		;9468   ; otra dentro, de color 11
	push hl			;946b
	ld hl,00008h		;946c
	push hl			;946f
	ld hl,0000ah		;9470
	push hl			;9473
	ld de,00003h		;9474
	ld hl,00000h		;9477
	call ventana_abre		;947a   ; ventana_abre: Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila)
	ld hl,00000h		;947d   ; 6 vueltas de 5 colores
	ld (09fc5h),hl		;9480   ; 0x9FC5 variable de game_over
	jp L_948D		;9483
L_9486:
	ld hl,(09fc5h)		;9486   ; 0x9FC5 variable de game_over
	inc hl			;9489
	ld (09fc5h),hl		;948a   ; 0x9FC5 variable de game_over
L_948D:
	ld de,(09fc5h)		;948d   ; 0x9FC5 variable de game_over
	ld hl,00005h		;9491
	call c_ugt		;9494   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_94EB		;9497
	ld hl,00000h		;949a
	ld (09fc7h),hl		;949d   ; 0x9FC7 variable de game_over
	jp L_94AA		;94a0
L_94A3:
	ld hl,(09fc7h)		;94a3   ; 0x9FC7 variable de game_over
	inc hl			;94a6
	ld (09fc7h),hl		;94a7   ; 0x9FC7 variable de game_over
L_94AA:
	ld de,(09fc7h)		;94aa   ; 0x9FC7 variable de game_over
	ld hl,00004h		;94ae
	call c_ugt		;94b1   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_94E8		;94b4
	ld hl,0000bh		;94b7
	push hl			;94ba
	ld hl,00009h		;94bb
	push hl			;94be
	ld hl,(09fc9h)		;94bf   ; 0x9FC9 variable de game_over
	push hl			;94c2
	ld hl,(09fd6h)		;94c3   ; 0x9FD6 variable de game_over
	push hl			;94c6
	ld hl,(09fc7h)		;94c7   ; 0x9FC7 variable de game_over
	add hl,hl			;94ca
	pop de			;94cb
	add hl,de			;94cc
	ld a,(hl)			;94cd   ; HL = la palabra de (HL)
	inc hl			;94ce
	ld h,(hl)			;94cf
	ld l,a			;94d0
	pop de			;94d1
	call texto		;94d2   ; el texto
	ld hl,00001h		;94d5
	call espera_o_tecla		;94d8   ; espera_o_tecla: Espera HL * 100 vueltas
	ld de,00000h		;94db
	call c_ne		;94de   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_94E5		;94e1
	ret			;94e4
L_94E5:
	jp L_94A3		;94e5
L_94E8:
	jp L_9486		;94e8
L_94EB:
	ld hl,0000bh		;94eb   ; el texto ya fijo
	push hl			;94ee
	ld hl,00009h		;94ef
	push hl			;94f2
	ld de,(09fc9h)		;94f3   ; 0x9FC9 variable de game_over
	ld hl,00002h		;94f7
	call texto		;94fa   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,00000h		;94fd   ; 30 esperas o una tecla
	ld (09fc5h),hl		;9500   ; 0x9FC5 variable de game_over
	jp L_950D		;9503
L_9506:
	ld hl,(09fc5h)		;9506   ; 0x9FC5 variable de game_over
	inc hl			;9509
	ld (09fc5h),hl		;950a   ; 0x9FC5 variable de game_over
L_950D:
	ld de,(09fc5h)		;950d   ; 0x9FC5 variable de game_over
	ld hl,0001eh		;9511
	call c_ugt		;9514   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_952D		;9517
	ld hl,00002h		;951a
	call espera_o_tecla		;951d   ; espera_o_tecla: Espera HL * 100 vueltas
	ld de,00000h		;9520
	call c_ne		;9523   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_952A		;9526
	ret			;9529
L_952A:
	jp L_9506		;952a
L_952D:
	ret			;952d
vacia_952e:		; `ret`: la demostracion la llama al cortarla
	ret			;952e
pausa:		; La pausa (ESC): una ventana con "PAUSE"
	ld hl,0000ch		;952f
	push hl			;9532
	ld hl,00007h		;9533
	push hl			;9536
	ld hl,00007h		;9537
	push hl			;953a
	ld de,00005h		;953b
	ld hl,00011h		;953e
	call ventana_abre		;9541   ; ventana_abre: Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila)
	ld hl,0000dh		;9544
	push hl			;9547
	ld hl,00008h		;9548
	push hl			;954b
	ld hl,00005h		;954c
	push hl			;954f
	ld de,00003h		;9550
	ld hl,00000h		;9553
	call ventana_abre		;9556   ; ventana_abre: Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila)
	ld hl,0000dh		;9559
	push hl			;955c
	ld hl,00009h		;955d
	push hl			;9560
	ld de,(09fe0h)		;9561   ; 0x9FE0 variable de pausa
	ld hl,00002h		;9565
	call texto		;9568   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ret			;956b
pausa_fin:		; Cierra la ventana de la pausa
	ld hl,0000ch		;956c
	push hl			;956f
	ld hl,00007h		;9570
	push hl			;9573
	ld de,00007h		;9574
	ld hl,00005h		;9577
	call ventana_cierra		;957a   ; ventana_cierra: Cierra una ventana encogiendola hasta el centro y reponiendo el fondo guardado
	ret			;957d
espera_tecla:		; Espera a que se pulse algo (SIN LLAMAR)
	call tecla_alguna		;957e   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;9581
	call c_eq		;9584   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_958D		;9587
	jp espera_tecla		;958a   ; espera_tecla: Espera a que se pulse algo (SIN LLAMAR)
L_958D:
	ret			;958d
sonido:		; Efecto de sonido HL (0-5) al motor: orden 0x80 + el efecto de la tabla (4, 6, 1, 0, 3, 5)
	ld (09fe8h),hl		;958e   ; 0x9FE8 argumento de sonido
	ld hl,(09fe8h)		;9591   ; 0x9FE8 argumento de sonido
	call c_switch		;9594   ; c_switch: El switch de C

; ----------------------------------------------------------------------
; DATOS sonido_casos: Los casos del switch de sonido (6 palabras y el 0000 del
;   final)
;   0x9597..0x95a5  (14 bytes)
DATA_sonido_casos:
	defb 0a5h,095h,0aeh,095h,0b7h,095h,0c0h,095h,0c9h,095h,0d2h,095h,000h,000h	; 9597  ..............

; ======================================================================
; CODIGO 0x95a5..0x971b  (374 bytes)
; ======================================================================


L_95A5:
	ld hl,00004h		;95a5   ; 0: efecto 4
	ld (09feah),hl		;95a8   ; 0x9FEA argumento de sonido
	jp L_95DB		;95ab
L_95AE:
	ld hl,00006h		;95ae   ; 1 (girar): efecto 6
	ld (09feah),hl		;95b1   ; 0x9FEA argumento de sonido
	jp L_95DB		;95b4
L_95B7:
	ld hl,00001h		;95b7   ; 2 (mover): efecto 1
	ld (09feah),hl		;95ba   ; 0x9FEA argumento de sonido
	jp L_95DB		;95bd
L_95C0:
	ld hl,00000h		;95c0   ; 3 (dejar caer): efecto 0
	ld (09feah),hl		;95c3   ; 0x9FEA argumento de sonido
	jp L_95DB		;95c6
L_95C9:
	ld hl,00003h		;95c9   ; 4 (linea): efecto 3
	ld (09feah),hl		;95cc   ; 0x9FEA argumento de sonido
	jp L_95DB		;95cf
L_95D2:
	ld hl,00005h		;95d2   ; 5: efecto 5
	ld (09feah),hl		;95d5   ; 0x9FEA argumento de sonido
	jp L_95DB		;95d8
L_95DB:
	ld hl,00080h		;95db   ; orden 0x80 + efecto
	ld de,(09feah)		;95de   ; 0x9FEA argumento de sonido
	add hl,de			;95e2
	ld (09feah),hl		;95e3   ; 0x9FEA argumento de sonido
	ld a,l			;95e6
	ld bc,00000h		;95e7
	call 01000h		;95ea   ; entrada_orden: Una orden al motor en A (BC el dato)
	ret			;95ed
marcador_lineas:		; Pinta las lineas que faltan (DE - HL; 0 si se pasa) en el marcador
	ex de,hl			;95ee
	ld (09feeh),hl		;95ef   ; 0x9FEE argumento de marcador_lineas
	ld (09fech),de		;95f2   ; 0x9FEC argumento de marcador_lineas
	ld hl,00006h		;95f6
	ld (09ff4h),hl		;95f9   ; 0x9FF4 argumento de marcador_lineas
	ld hl,0933bh		;95fc
	ld (09ff0h),hl		;95ff   ; 0x9FF0 argumento de marcador_lineas
	ld hl,(09feeh)		;9602   ; 0x9FEE argumento de marcador_lineas
	ld de,(09fech)		;9605   ; 0x9FEC argumento de marcador_lineas
	or a			;9609
	sbc hl,de		;960a
	ld (09ff2h),hl		;960c   ; 0x9FF2 argumento de marcador_lineas
	ld de,(09ff2h)		;960f   ; 0x9FF2 argumento de marcador_lineas
	ld hl,08000h		;9613
	call c_ule		;9616   ; c_ule: HL = 1 si HL <= DE (sin signo), 0 si no
	jp c,L_9622		;9619
	ld hl,00000h		;961c
	ld (09ff2h),hl		;961f   ; 0x9FF2 argumento de marcador_lineas
L_9622:
	ld de,00006h		;9622
	ld hl,00008h		;9625
	call c_mul32		;9628   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;962b
	ld de,00007h		;962c
	ld hl,0000ah		;962f
	call c_mul32		;9632   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00009h		;9635
	add hl,de			;9638
	push hl			;9639
	ld hl,09ff6h		;963a
	ld de,00007h		;963d
	ex de,hl			;9640
	call texto_fino		;9641   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,(09ff2h)		;9644   ; 0x9FF2 argumento de marcador_lineas
	push hl			;9647
	ld de,(09ff0h)		;9648   ; 0x9FF0 argumento de marcador_lineas
	ld hl,00002h		;964c
	call numero_texto		;964f   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(09ff2h)		;9652   ; 0x9FF2 argumento de marcador_lineas
	ld hl,0000ah		;9656
	call c_ugt		;9659   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9665		;965c
	ld hl,00007h		;965f
	ld (09ff4h),hl		;9662   ; 0x9FF4 argumento de marcador_lineas
L_9665:
	ld de,(09ff4h)		;9665   ; 0x9FF4 argumento de marcador_lineas
	ld hl,00008h		;9669
	call c_mul32		;966c   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;966f
	ld de,00007h		;9670
	ld hl,0000ah		;9673
	call c_mul32		;9676   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00009h		;9679
	add hl,de			;967c
	push hl			;967d
	ld de,(09ff0h)		;967e   ; 0x9FF0 argumento de marcador_lineas
	ld hl,00007h		;9682
	call texto_fino		;9685   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ret			;9688
final_ronda:		; El final de una ronda (tras la fase 9): su imagen (9170) con su paleta y musica (la 6, o la 5 tras la ultima); espera una tecla
	ld (09ff9h),hl		;9689   ; 0x9FF9 argumento de final_ronda
	ld hl,(09422h)		;968c   ; 0x9422 cancion
	ld (09ffbh),hl		;968f   ; 0x9FFB argumento de final_ronda
	ld hl,(09420h)		;9692   ; 0x9420 pantalla puesta
	push hl			;9695
	ld hl,00050h		;9696
	push hl			;9699
	ld de,(09ff9h)		;969a   ; 0x9FF9 argumento de final_ronda
	ld hl,0000eh		;969e
	call c_mul32		;96a1   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;96a4   ; quita de la pila el argumento que se le paso
	add hl,de			;96a5
	pop de			;96a6
	call c_ne		;96a7   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_96E5		;96aa
	call fundido_salida		;96ad   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	ld hl,00050h		;96b0
	push hl			;96b3
	ld de,(09ff9h)		;96b4   ; 0x9FF9 argumento de final_ronda
	ld hl,0000eh		;96b8
	call c_mul32		;96bb   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;96be   ; quita de la pila el argumento que se le paso
	add hl,de			;96bf
	call imagen_final_ronda		;96c0
	ld de,(09ff9h)		;96c3   ; tras la ronda 5: cancion 5
	ld hl,00005h		;96c7
	call c_eq		;96ca   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_96D9		;96cd
	ld hl,00005h		;96d0
	ld (09422h),hl		;96d3   ; 0x9422 cancion
	jp L_96DF		;96d6
L_96D9:
	ld hl,00006h		;96d9   ; si no, cancion 6
	ld (09422h),hl		;96dc   ; 0x9422 cancion
L_96DF:
	ld hl,09bdfh		;96df
	call fundido_entrada		;96e2   ; fundido_entrada: Pone la musica de 9422, enciende la pantalla y lleva la paleta de trabajo hasta
L_96E5:
	ld hl,00050h		;96e5
	push hl			;96e8
	ld de,(09ff9h)		;96e9   ; 0x9FF9 argumento de final_ronda
	ld hl,0000eh		;96ed
	call c_mul32		;96f0   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;96f3   ; quita de la pila el argumento que se le paso
	add hl,de			;96f4
	ld (09420h),hl		;96f5   ; 0x9420 pantalla puesta
	ld hl,(09ffbh)		;96f8   ; 0x9FFB argumento de final_ronda
	ld (09422h),hl		;96fb   ; 0x9422 cancion
	ld de,(09ff9h)		;96fe   ; 0x9FF9 argumento de final_ronda
	ld hl,00005h		;9702
	call c_eq		;9705   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_971E		;9708
L_970B:
	call tecla_alguna		;970b   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;970e
	call c_eq		;9711   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_971A		;9714
	jp L_970B		;9717
L_971A:
	ret			;971a

; ----------------------------------------------------------------------
; DATOS salto_suelto: `jp 973B`: tres bytes que nadie ejecuta
;   0x971b..0x971e  (3 bytes)
DATA_salto_suelto:
	defb 0c3h,03bh,097h	; 971b

; ======================================================================
; CODIGO 0x971e..0x99c2  (676 bytes)
; ======================================================================


L_971E:
	call musica_estado		;971e   ; tras la ronda 5: la ultima pantalla (D75A) hasta que acabe (0x15) o se pulse algo
	ld de,00015h		;9721
	ex de,hl			;9724
	call c_ugt		;9725   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_973B		;9728
	call tecla_alguna		;972b   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;972e
	call c_ne		;9731   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_9738		;9734
	ret			;9737
L_9738:
	jp L_971E		;9738
L_973B:
	ret			;973b
marcador_vidas:		; Pinta las vidas (HL)
	ld (09ffdh),hl		;973c   ; 0x9FFD argumento de marcador_vidas
	ld de,00006h		;973f
	ld hl,00008h		;9742
	call c_mul32		;9745   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;9748
	call c_mul32		;974b   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;974e
	ld de,00004h		;974f
	ld hl,0000ah		;9752
	call c_mul32		;9755   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;9758   ; quita de la pila el argumento que se le paso
	add hl,de			;9759
	ld de,00007h		;975a
	add hl,de			;975d
	ld de,00009h		;975e
	add hl,de			;9761
	ld (09fffh),hl		;9762   ; 0x9FFF variable de marcador_vidas
	ld de,00006h		;9765
	ld hl,00008h		;9768
	call c_mul32		;976b   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;976e
	ld de,00004h		;976f
	ld hl,0000ah		;9772
	call c_mul32		;9775   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00007h		;9778
	add hl,de			;977b
	ld de,00009h		;977c
	add hl,de			;977f
	push hl			;9780
	ld hl,0a003h		;9781
	ld de,00007h		;9784
	ex de,hl			;9787
	call texto_fino		;9788   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,00000h		;978b
	ld (0a001h),hl		;978e   ; 0xA001 variable de marcador_vidas
	jp L_979B		;9791
L_9794:
	ld hl,(0a001h)		;9794   ; 0xA001 variable de marcador_vidas
	inc hl			;9797
	ld (0a001h),hl		;9798   ; 0xA001 variable de marcador_vidas
L_979B:
	ld de,(0a001h)		;979b   ; 0xA001 variable de marcador_vidas
	ld hl,(09ffdh)		;979f   ; 0x9FFD argumento de marcador_vidas
	call c_ugt		;97a2   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_97CD		;97a5
	ld de,(09fffh)		;97a8   ; 0x9FFF variable de marcador_vidas
	ld hl,00008h		;97ac
	call pinta_bloque		;97af   ; pinta_bloque: Pinta el bloque L (los cuadros de 8 x 8 de las piezas, guardados en la fila 0xD4
	ld hl,(09fffh)		;97b2   ; 0x9FFF variable de marcador_vidas
	push hl			;97b5
	ld de,00100h		;97b6
	ld hl,00002h		;97b9
	call c_mul32		;97bc   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;97bf
	call c_mul32		;97c2   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;97c5   ; quita de la pila el argumento que se le paso
	add hl,de			;97c6
	ld (09fffh),hl		;97c7   ; 0x9FFF variable de marcador_vidas
	jp L_9794		;97ca
L_97CD:
	ret			;97cd
marcador_ronda:		; Pinta la ronda (HL) y la fase (DE)
	ex de,hl			;97ce
	ld (0a009h),hl		;97cf   ; 0xA009 argumento de marcador_ronda
	ld (0a007h),de		;97d2   ; 0xA007 argumento de marcador_ronda
	ld hl,0933bh		;97d6
	ld (0a00bh),hl		;97d9   ; 0xA00B argumento de marcador_ronda
	ld hl,(0a009h)		;97dc   ; 0xA009 argumento de marcador_ronda
	push hl			;97df
	ld de,(0a00bh)		;97e0   ; 0xA00B argumento de marcador_ronda
	ld hl,00002h		;97e4
	call numero_texto		;97e7   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,00007h		;97ea
	ld hl,00008h		;97ed
	call c_mul32		;97f0   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;97f3
	ld de,00009h		;97f4
	ld hl,0000ah		;97f7
	call c_mul32		;97fa   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00005h		;97fd
	add hl,de			;9800
	ld de,00009h		;9801
	add hl,de			;9804
	push hl			;9805
	ld de,(0a00bh)		;9806   ; 0xA00B argumento de marcador_ronda
	ld hl,00007h		;980a
	call texto_fino		;980d   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,(0a007h)		;9810   ; 0xA007 argumento de marcador_ronda
	push hl			;9813
	ld de,(0a00bh)		;9814   ; 0xA00B argumento de marcador_ronda
	ld hl,00002h		;9818
	call numero_texto		;981b   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,00007h		;981e
	ld hl,00008h		;9821
	call c_mul32		;9824   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;9827
	ld de,0000bh		;9828
	ld hl,0000ah		;982b
	call c_mul32		;982e   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00009h		;9831
	add hl,de			;9834
	ld de,00009h		;9835
	add hl,de			;9838
	push hl			;9839
	ld de,(0a00bh)		;983a   ; 0xA00B argumento de marcador_ronda
	ld hl,00007h		;983e
	call texto_fino		;9841   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,00000h		;9844
	call puntos_suma		;9847   ; puntos_suma: Suma HL a la puntuacion
	ld de,00002h		;984a
	ld hl,00008h		;984d
	call c_mul32		;9850   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;9853
	ld de,00002h		;9854
	ld hl,0000ah		;9857
	call c_mul32		;985a   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	inc hl			;985d
	inc hl			;985e
	inc hl			;985f
	ld de,00009h		;9860
	add hl,de			;9863
	ld de,00005h		;9864
	ex de,hl			;9867
	call puntos_pinta		;9868   ; puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ret			;986b
pantalla_partida:		; Pone la pantalla de la partida (si no estaba: imagen 90E9 y paleta 9B9F) y el marcador
	ld (0a00dh),hl		;986c   ; 0xA00D argumento de pantalla_partida
	ld de,(09420h)		;986f   ; 0x9420 pantalla puesta
	ld hl,00024h		;9873
	call c_ne		;9876   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_988E		;9879
	call fundido_salida		;987c   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	ld de,00007h		;987f
	ld hl,00024h		;9882
	call imagen_partida		;9885   ; imagen_partida: La pantalla de la partida a la VRAM
	ld hl,09b9fh		;9888
	call fundido_entrada		;988b   ; fundido_entrada: Pone la musica de 9422, enciende la pantalla y lleva la paleta de trabajo hasta
L_988E:
	ld hl,00024h		;988e
	ld (09420h),hl		;9891   ; 0x9420 pantalla puesta
	ld hl,00000h		;9894
	call puntos_suma		;9897   ; puntos_suma: Suma HL a la puntuacion
	ld de,00002h		;989a
	ld hl,00008h		;989d
	call c_mul32		;98a0   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;98a3
	ld de,00002h		;98a4
	ld hl,0000ah		;98a7
	call c_mul32		;98aa   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	inc hl			;98ad
	inc hl			;98ae
	inc hl			;98af
	ld de,00009h		;98b0
	add hl,de			;98b3
	ld de,00005h		;98b4
	ex de,hl			;98b7
	call puntos_pinta		;98b8   ; puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ret			;98bb
texto:		; Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL: letras de 8 puntos (91DF)
	ld (0a013h),hl		;98bc   ; 0xA013 argumento de texto
	ld (0a015h),de		;98bf   ; 0xA015 argumento de texto
	pop de			;98c3
	pop hl			;98c4
	ld (0a011h),hl		;98c5   ; 0xA011 argumento de texto
	pop hl			;98c8
	ld (0a00fh),hl		;98c9   ; 0xA00F argumento de texto
	push de			;98cc
	ld de,(0a00fh)		;98cd   ; 0xA00F argumento de texto
	ld hl,00800h		;98d1
	call c_mul32		;98d4   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;98d7
	ld de,(0a011h)		;98d8   ; 0xA011 argumento de texto
	ld hl,0000ah		;98dc
	call c_mul32		;98df   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;98e2   ; quita de la pila el argumento que se le paso
	add hl,de			;98e3
	ld (0a017h),hl		;98e4   ; 0xA017 variable de texto
L_98E7:
	ld hl,(0a015h)		;98e7   ; 0xA015 argumento de texto
	ld l,(hl)			;98ea
	ld h,000h		;98eb
	ld a,h			;98ed
	or l			;98ee
	jp z,L_9915		;98ef
	ld hl,(0a015h)		;98f2   ; 0xA015 argumento de texto
	push hl			;98f5
	ld de,(0a017h)		;98f6   ; 0xA017 variable de texto
	ld hl,(0a013h)		;98fa   ; 0xA013 argumento de texto
	call letra_pinta		;98fd   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(0a015h)		;9900   ; 0xA015 argumento de texto
	inc hl			;9903
	ld (0a015h),hl		;9904   ; 0xA015 argumento de texto
	ld de,(0a017h)		;9907   ; 0xA017 variable de texto
	ld hl,00800h		;990b
	add hl,de			;990e
	ld (0a017h),hl		;990f   ; 0xA017 variable de texto
	jp L_98E7		;9912
L_9915:
	ret			;9915
texto7:		; Pinta la cadena DE con letras de 7 puntos (9237)
	ld (0a01dh),hl		;9916   ; 0xA01D argumento de texto7
	ld (0a01fh),de		;9919   ; 0xA01F argumento de texto7
	pop de			;991d
	pop hl			;991e
	ld (0a01bh),hl		;991f   ; 0xA01B argumento de texto7
	pop hl			;9922
	ld (0a019h),hl		;9923   ; 0xA019 argumento de texto7
	push de			;9926
	ld de,(0a019h)		;9927   ; 0xA019 argumento de texto7
	ld hl,00700h		;992b
	call c_mul32		;992e   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;9931
	ld de,(0a01bh)		;9932   ; 0xA01B argumento de texto7
	ld hl,0000ah		;9936
	call c_mul32		;9939   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;993c   ; quita de la pila el argumento que se le paso
	add hl,de			;993d
	ld (0a021h),hl		;993e   ; 0xA021 variable de texto7
L_9941:
	ld hl,(0a01fh)		;9941   ; 0xA01F argumento de texto7
	ld l,(hl)			;9944
	ld h,000h		;9945
	ld a,h			;9947
	or l			;9948
	jp z,L_996F		;9949
	ld hl,(0a01fh)		;994c   ; 0xA01F argumento de texto7
	push hl			;994f
	ld de,(0a021h)		;9950   ; 0xA021 variable de texto7
	ld hl,(0a01dh)		;9954   ; 0xA01D argumento de texto7
	call letra_pinta7		;9957   ; letra_pinta7: Como letra_pinta, con letras de 7 puntos de ancho
	ld hl,(0a01fh)		;995a   ; 0xA01F argumento de texto7
	inc hl			;995d
	ld (0a01fh),hl		;995e   ; 0xA01F argumento de texto7
	ld de,(0a021h)		;9961   ; 0xA021 variable de texto7
	ld hl,00700h		;9965
	add hl,de			;9968
	ld (0a021h),hl		;9969   ; 0xA021 variable de texto7
	jp L_9941		;996c
L_996F:
	ret			;996f
texto_fino:		; Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld (0a027h),hl		;9970   ; 0xA027 argumento de texto_fino
	ld (0a029h),de		;9973   ; 0xA029 argumento de texto_fino
	pop de			;9977
	pop hl			;9978
	ld (0a025h),hl		;9979   ; 0xA025 argumento de texto_fino
	pop hl			;997c
	ld (0a023h),hl		;997d   ; 0xA023 argumento de texto_fino
	push de			;9980
	ld de,(0a023h)		;9981   ; 0xA023 argumento de texto_fino
	ld hl,00100h		;9985
	call c_mul32		;9988   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0a025h)		;998b   ; 0xA025 argumento de texto_fino
	add hl,de			;998f
	ld (0a02bh),hl		;9990   ; 0xA02B variable de texto_fino
L_9993:
	ld hl,(0a029h)		;9993   ; 0xA029 argumento de texto_fino
	ld l,(hl)			;9996
	ld h,000h		;9997
	ld a,h			;9999
	or l			;999a
	jp z,L_99C1		;999b
	ld hl,(0a029h)		;999e   ; 0xA029 argumento de texto_fino
	push hl			;99a1
	ld de,(0a02bh)		;99a2   ; 0xA02B variable de texto_fino
	ld hl,(0a027h)		;99a6   ; 0xA027 argumento de texto_fino
	call letra_pinta		;99a9   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(0a029h)		;99ac   ; 0xA029 argumento de texto_fino
	inc hl			;99af
	ld (0a029h),hl		;99b0   ; 0xA029 argumento de texto_fino
	ld de,(0a02bh)		;99b3   ; 0xA02B variable de texto_fino
	ld hl,00800h		;99b7
	add hl,de			;99ba
	ld (0a02bh),hl		;99bb   ; 0xA02B variable de texto_fino
	jp L_9993		;99be
L_99C1:
	ret			;99c1

; ----------------------------------------------------------------------
; DATOS texto_hueco: Un `ret` suelto
;   0x99c2..0x99c3  (1 bytes)
DATA_texto_hueco:
	defb 0c9h	; 99c2

; ======================================================================
; CODIGO 0x99c3..0x9b9f  (476 bytes)
; ======================================================================


pinta_dibujo:		; Pinta un dibujo de 4 x 4 (BC) de bloques HL en la casilla (DE, pila); con -1 en las dos, en el recuadro de la siguiente
	pop ix		;99c3
	pop iy		;99c5
	push iy		;99c7
	push hl			;99c9
	push de			;99ca
	ld d,b			;99cb
	ld e,c			;99cc
	push iy		;99cd
	pop hl			;99cf
	push ix		;99d0
	ld (0a031h),hl		;99d2   ; 0xA031 argumento de pinta_dibujo
	ld (0a035h),de		;99d5   ; 0xA035 argumento de pinta_dibujo
	pop de			;99d9
	pop hl			;99da
	ld (0a02fh),hl		;99db   ; 0xA02F variable de pinta_dibujo
	pop hl			;99de
	ld (0a02dh),hl		;99df   ; 0xA02D variable de pinta_dibujo
	push de			;99e2
	ld hl,00009h		;99e3
	ld (0a037h),hl		;99e6   ; 0xA037 variable de pinta_dibujo
	ld hl,00001h		;99e9
	ld (0a039h),hl		;99ec   ; 0xA039 variable de pinta_dibujo
	ld hl,00000h		;99ef
	ld (0a03bh),hl		;99f2   ; 0xA03B variable de pinta_dibujo
	ld hl,00000h		;99f5
	ld (0a03dh),hl		;99f8   ; 0xA03D variable de pinta_dibujo
	ld hl,00000h		;99fb
	inc hl			;99fe
	inc hl			;99ff
	ld (0a033h),hl		;9a00   ; 0xA033 variable de pinta_dibujo
	ld de,(0a02dh)		;9a03   ; 0xA02D variable de pinta_dibujo
	ld hl,08000h		;9a07
	call c_ule		;9a0a   ; c_ule: HL = 1 si HL <= DE (sin signo), 0 si no
	push hl			;9a0d
	ld de,(0a02fh)		;9a0e   ; 0xA02F variable de pinta_dibujo
	ld hl,08000h		;9a12
	call c_ule		;9a15   ; c_ule: HL = 1 si HL <= DE (sin signo), 0 si no
	pop de			;9a18   ; quita de la pila el argumento que se le paso
	call c_or		;9a19   ; c_or: HL = HL | DE
	ld a,h			;9a1c
	or l			;9a1d
	jp z,L_9A4F		;9a1e
	ld hl,00000h		;9a21
	ld (0a02fh),hl		;9a24   ; 0xA02F variable de pinta_dibujo
	ld (0a02dh),hl		;9a27   ; 0xA02D variable de pinta_dibujo
	ld hl,00100h		;9a2a
	inc hl			;9a2d
	inc hl			;9a2e
	inc hl			;9a2f
	ld de,00009h		;9a30
	add hl,de			;9a33
	ld (0a033h),hl		;9a34   ; 0xA033 variable de pinta_dibujo
	ld hl,00019h		;9a37
	ld (0a037h),hl		;9a3a   ; 0xA037 variable de pinta_dibujo
	ld hl,00004h		;9a3d
	ld (0a039h),hl		;9a40   ; 0xA039 variable de pinta_dibujo
	ld hl,00000h		;9a43
	ld (0a03bh),hl		;9a46   ; 0xA03B variable de pinta_dibujo
	ld hl,00000h		;9a49
	ld (0a03dh),hl		;9a4c   ; 0xA03D variable de pinta_dibujo
L_9A4F:
	ld de,(0a02fh)		;9a4f   ; 0xA02F variable de pinta_dibujo
	ld hl,(0a039h)		;9a53   ; 0xA039 variable de pinta_dibujo
	add hl,de			;9a56
	ld (0a041h),hl		;9a57   ; 0xA041 variable de pinta_dibujo
	jp L_9A64		;9a5a
L_9A5D:
	ld hl,(0a041h)		;9a5d   ; 0xA041 variable de pinta_dibujo
	inc hl			;9a60
	ld (0a041h),hl		;9a61   ; 0xA041 variable de pinta_dibujo
L_9A64:
	ld hl,(0a041h)		;9a64   ; 0xA041 variable de pinta_dibujo
	push hl			;9a67
	ld de,(0a02fh)		;9a68   ; 0xA02F variable de pinta_dibujo
	ld hl,(0a039h)		;9a6c   ; 0xA039 variable de pinta_dibujo
	add hl,de			;9a6f
	ld de,00004h		;9a70
	add hl,de			;9a73
	pop de			;9a74
	call c_ugt		;9a75   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9AEA		;9a78
	ld hl,(0a02dh)		;9a7b   ; 0xA02D variable de pinta_dibujo
	ld (0a03fh),hl		;9a7e   ; 0xA03F variable de pinta_dibujo
	jp L_9A8B		;9a81
L_9A84:
	ld hl,(0a03fh)		;9a84   ; 0xA03F variable de pinta_dibujo
	inc hl			;9a87
	ld (0a03fh),hl		;9a88   ; 0xA03F variable de pinta_dibujo
L_9A8B:
	ld hl,(0a03fh)		;9a8b   ; 0xA03F variable de pinta_dibujo
	push hl			;9a8e
	ld de,(0a02dh)		;9a8f   ; 0xA02D variable de pinta_dibujo
	ld hl,00004h		;9a93
	add hl,de			;9a96
	pop de			;9a97
	call c_ugt		;9a98   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9AE7		;9a9b
	ld hl,(0a035h)		;9a9e   ; 0xA035 argumento de pinta_dibujo
	ld l,(hl)			;9aa1
	ld h,000h		;9aa2
	ld (0a043h),hl		;9aa4   ; 0xA043 variable de pinta_dibujo
	ld hl,(0a035h)		;9aa7   ; 0xA035 argumento de pinta_dibujo
	inc hl			;9aaa
	ld (0a035h),hl		;9aab   ; 0xA035 argumento de pinta_dibujo
	ld de,(0a043h)		;9aae   ; 0xA043 variable de pinta_dibujo
	ld hl,00000h		;9ab2
	call c_ult		;9ab5   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_9AE4		;9ab8
	ld a,(0a03fh)		;9abb   ; 0xA03F variable de pinta_dibujo
	ld l,a			;9abe
	ld a,(0a037h)		;9abf   ; 0xA037 variable de pinta_dibujo
	add a,l			;9ac2
	add a,a			;9ac3
	add a,a			;9ac4
	add a,a			;9ac5
	ld d,a			;9ac6
	ld a,(0a041h)		;9ac7   ; 0xA041 variable de pinta_dibujo
	ld l,a			;9aca
	ld a,(0a03dh)		;9acb   ; 0xA03D variable de pinta_dibujo
	add a,l			;9ace
	add a,a			;9acf
	add a,a			;9ad0
	add a,a			;9ad1
	ld e,a			;9ad2
	ld hl,(0a033h)		;9ad3   ; 0xA033 variable de pinta_dibujo
	add hl,de			;9ad6
	ld (0a045h),hl		;9ad7   ; 0xA045 variable de pinta_dibujo
	ld de,(0a045h)		;9ada   ; 0xA045 variable de pinta_dibujo
	ld hl,(0a031h)		;9ade   ; 0xA031 argumento de pinta_dibujo
	call pinta_bloque		;9ae1   ; pinta_bloque: Pinta el bloque L (los cuadros de 8 x 8 de las piezas, guardados en la fila 0xD4
L_9AE4:
	jp L_9A84		;9ae4
L_9AE7:
	jp L_9A5D		;9ae7
L_9AEA:
	ret			;9aea
itoa:		; Escribe el numero HL en la cadena DE (en base BC, con D328) y la devuelve
	pop ix		;9aeb
	push hl			;9aed
	push ix		;9aee
	ld h,b			;9af0
	ld l,c			;9af1
	ld (0a049h),hl		;9af2   ; 0xA049 argumento de itoa
	ld (0a04bh),de		;9af5   ; 0xA04B argumento de itoa
	pop de			;9af9
	pop hl			;9afa
	ld (0a047h),hl		;9afb   ; 0xA047 argumento de itoa
	push de			;9afe
	ld hl,(0a047h)		;9aff   ; 0xA047 argumento de itoa
	push hl			;9b02
	ld de,(0a04bh)		;9b03   ; 0xA04B argumento de itoa
	ld hl,00002h		;9b07
	call numero_texto		;9b0a   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,(0a04bh)		;9b0d   ; 0xA04B argumento de itoa
	ret			;9b10
pinta_filas:		; Pinta las filas del pozo de HL a DE desde BC: un bloque por casilla
	ld (0a04dh),hl		;9b11   ; 0xA04D argumento de pinta_filas
	ld (0a04fh),de		;9b14   ; 0xA04F argumento de pinta_filas
	ld (0a051h),bc		;9b18   ; 0xA051 argumento de pinta_filas
	jp L_9B2C		;9b1c
pinta_filas2:		; Como pinta_filas con los argumentos en otro orden
	ld (0a051h),hl		;9b1f   ; 0xA051 argumento de pinta_filas
	ld (0a04fh),de		;9b22   ; 0xA04F argumento de pinta_filas
	pop de			;9b26
	pop hl			;9b27
	ld (0a04dh),hl		;9b28   ; 0xA04D argumento de pinta_filas
	push de			;9b2b
L_9B2C:
	ld hl,(0a04dh)		;9b2c   ; 0xA04D argumento de pinta_filas
	inc hl			;9b2f
	inc hl			;9b30
	ld (0a053h),hl		;9b31   ; 0xA053 argumento de pinta_filas2
	jp L_9B3E		;9b34
L_9B37:
	ld hl,(0a053h)		;9b37   ; 0xA053 argumento de pinta_filas2
	inc hl			;9b3a
	ld (0a053h),hl		;9b3b   ; 0xA053 argumento de pinta_filas2
L_9B3E:
	ld hl,(0a053h)		;9b3e   ; 0xA053 argumento de pinta_filas2
	push hl			;9b41
	ld hl,(0a04fh)		;9b42   ; 0xA04F argumento de pinta_filas
	inc hl			;9b45
	inc hl			;9b46
	pop de			;9b47
	call c_uge		;9b48   ; c_uge: HL = 1 si HL >= DE (sin signo), 0 si no
	jp c,L_9B9E		;9b4b
	ld hl,0000bh		;9b4e
	ld (0a055h),hl		;9b51   ; 0xA055 variable de pinta_filas2
	jp L_9B5E		;9b54
L_9B57:
	ld hl,(0a055h)		;9b57   ; 0xA055 variable de pinta_filas2
	inc hl			;9b5a
	ld (0a055h),hl		;9b5b   ; 0xA055 variable de pinta_filas2
L_9B5E:
	ld de,(0a055h)		;9b5e   ; 0xA055 variable de pinta_filas2
	ld hl,00015h		;9b62
	call c_ugt		;9b65   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9B9B		;9b68
	ld hl,(0a051h)		;9b6b   ; 0xA051 argumento de pinta_filas
	ld l,(hl)			;9b6e
	ld h,000h		;9b6f
	ld (0a059h),hl		;9b71   ; 0xA059 variable de pinta_filas2
	ld hl,(0a051h)		;9b74   ; 0xA051 argumento de pinta_filas
	inc hl			;9b77
	ld (0a051h),hl		;9b78   ; 0xA051 argumento de pinta_filas
	ld a,(0a055h)		;9b7b   ; 0xA055 variable de pinta_filas2
	add a,a			;9b7e
	add a,a			;9b7f
	add a,a			;9b80
	ld h,a			;9b81
	ld a,(0a053h)		;9b82   ; 0xA053 argumento de pinta_filas2
	add a,a			;9b85
	add a,a			;9b86
	add a,a			;9b87
	ld l,a			;9b88
	inc hl			;9b89
	inc hl			;9b8a
	ld (0a057h),hl		;9b8b   ; 0xA057 variable de pinta_filas2
	ld de,(0a057h)		;9b8e   ; 0xA057 variable de pinta_filas2
	ld hl,(0a059h)		;9b92   ; 0xA059 variable de pinta_filas2
	call pinta_bloque		;9b95   ; pinta_bloque: Pinta el bloque L (los cuadros de 8 x 8 de las piezas, guardados en la fila 0xD4
	jp L_9B57		;9b98
L_9B9B:
	jp L_9B37		;9b9b
L_9B9E:
	ret			;9b9e

; ----------------------------------------------------------------------
; DATOS paletas: Tres paletas de 16 colores (2 bytes cada uno): 9B9F la de la
;   partida, 9BBF la de los records, 9BDF la del final de ronda
;   0x9b9f..0x9bff  (96 bytes)
DATA_paletas:
	defb 000h,000h,017h,001h,071h,001h,065h,002h,011h,006h,027h,006h,063h,006h,066h,006h	; 9b9f  ....q.e...'.c.f.
	defb 002h,001h,003h,000h,055h,005h,030h,003h,005h,004h,020h,002h,050h,004h,050h,003h	; 9baf  ....U.0... .P.P.
	defb 000h,000h,017h,001h,071h,001h,065h,002h,011h,006h,027h,006h,063h,006h,066h,006h	; 9bbf  ....q.e...'.c.f.
	defb 002h,001h,003h,000h,055h,005h,030h,003h,005h,004h,020h,002h,050h,004h,066h,006h	; 9bcf  ....U.0... .P.f.
	defb 000h,000h,002h,001h,010h,000h,007h,004h,051h,002h,062h,004h,052h,003h,041h,002h	; 9bdf  ........Q.b.R.A.
	defb 010h,001h,030h,001h,040h,001h,020h,001h,021h,001h,050h,001h,076h,007h,011h,001h	; 9bef  ..0.@. .!.P.v...

; ======================================================================
; CODIGO 0x9bff..0x9fb3  (948 bytes)
; ======================================================================


ventana_abre:		; Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila): guarda el fondo (9DE4) y la dibuja creciendo desde el centro
	ld (0a073h),hl		;9bff   ; 0xA073 argumento de ventana_abre
	ld (0a061h),de		;9c02   ; 0xA061 argumento de ventana_abre
	pop de			;9c06
	pop hl			;9c07
	ld (0a05fh),hl		;9c08   ; 0xA05F argumento de ventana_abre
	pop hl			;9c0b
	ld (0a05dh),hl		;9c0c   ; 0xA05D argumento de ventana_abre
	pop hl			;9c0f
	ld (0a05bh),hl		;9c10   ; 0xA05B argumento de ventana_abre
	push de			;9c13
	ld de,(0a05bh)		;9c14   ; 0xA05B argumento de ventana_abre
	ld hl,00008h		;9c18
	call c_mul32		;9c1b   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;9c1e
	dec hl			;9c1f
	ld (0a05bh),hl		;9c20   ; 0xA05B argumento de ventana_abre
	ld de,(0a05dh)		;9c23   ; 0xA05D argumento de ventana_abre
	ld hl,0000ah		;9c27
	call c_mul32		;9c2a   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;9c2d
	dec hl			;9c2e
	ld (0a05dh),hl		;9c2f   ; 0xA05D argumento de ventana_abre
	ld de,(0a05fh)		;9c32   ; 0xA05F argumento de ventana_abre
	ld hl,00008h		;9c36
	call c_mul32		;9c39   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;9c3c
	add hl,de			;9c3f
	ld (0a05fh),hl		;9c40   ; 0xA05F argumento de ventana_abre
	ld de,(0a061h)		;9c43   ; 0xA061 argumento de ventana_abre
	ld hl,0000ah		;9c47
	call c_mul32		;9c4a   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;9c4d
	add hl,de			;9c50
	ld (0a061h),hl		;9c51   ; 0xA061 argumento de ventana_abre
	ld hl,(0a073h)		;9c54   ; 0xA073 argumento de ventana_abre
	ld a,h			;9c57
	or l			;9c58
	jp z,L_9C71		;9c59
	ld hl,(0a05bh)		;9c5c   ; 0xA05B argumento de ventana_abre
	push hl			;9c5f
	ld hl,(0a05dh)		;9c60   ; 0xA05D argumento de ventana_abre
	push hl			;9c63
	ld hl,(0a05fh)		;9c64   ; 0xA05F argumento de ventana_abre
	inc hl			;9c67
	push hl			;9c68
	ld hl,(0a061h)		;9c69   ; 0xA061 argumento de ventana_abre
	inc hl			;9c6c
	pop de			;9c6d
	call fondo_guarda		;9c6e   ; fondo_guarda: Copia (HMMM) un rectangulo de la pantalla a la zona escondida
L_9C71:
	ld de,(0a05fh)		;9c71   ; 0xA05F argumento de ventana_abre
	ld hl,00002h		;9c75
	call c_udiv_de		;9c78   ; c_udiv_de: Division sin signo
	ld (0a069h),hl		;9c7b   ; 0xA069 variable de ventana_abre
	ld de,(0a061h)		;9c7e   ; 0xA061 argumento de ventana_abre
	ld hl,00002h		;9c82
	call c_udiv_de		;9c85   ; c_udiv_de: Division sin signo
	ld (0a06bh),hl		;9c88   ; 0xA06B variable de ventana_abre
	ld de,(0a05bh)		;9c8b   ; 0xA05B argumento de ventana_abre
	ld hl,(0a069h)		;9c8f   ; 0xA069 variable de ventana_abre
	add hl,de			;9c92
	ld (0a065h),hl		;9c93   ; 0xA065 variable de ventana_abre
	ld de,(0a05dh)		;9c96   ; 0xA05D argumento de ventana_abre
	ld hl,(0a06bh)		;9c9a   ; 0xA06B variable de ventana_abre
	add hl,de			;9c9d
	ld (0a067h),hl		;9c9e   ; 0xA067 variable de ventana_abre
	ld hl,00000h		;9ca1
	ld (0a06fh),hl		;9ca4   ; 0xA06F variable de ventana_abre
	ld (0a06dh),hl		;9ca7   ; 0xA06D variable de ventana_abre
	ld hl,(0a069h)		;9caa   ; 0xA069 variable de ventana_abre
	ld (0a071h),hl		;9cad   ; 0xA071 variable de ventana_abre
	ld de,(0a069h)		;9cb0   ; 0xA069 variable de ventana_abre
	ld hl,(0a06bh)		;9cb4   ; 0xA06B variable de ventana_abre
	call c_ugt		;9cb7   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9CC3		;9cba
	ld hl,(0a06bh)		;9cbd   ; 0xA06B variable de ventana_abre
	ld (0a071h),hl		;9cc0   ; 0xA071 variable de ventana_abre
L_9CC3:
	ld hl,00001h		;9cc3
	ld (0a063h),hl		;9cc6   ; 0xA063 variable de ventana_abre
	jp L_9CD3		;9cc9
L_9CCC:
	ld hl,(0a063h)		;9ccc   ; 0xA063 variable de ventana_abre
	inc hl			;9ccf
	ld (0a063h),hl		;9cd0   ; 0xA063 variable de ventana_abre
L_9CD3:
	ld de,(0a063h)		;9cd3   ; 0xA063 variable de ventana_abre
	ld hl,(0a071h)		;9cd7   ; 0xA071 variable de ventana_abre
	call c_uge		;9cda   ; c_uge: HL = 1 si HL >= DE (sin signo), 0 si no
	jp c,L_9DB5		;9cdd
	ld hl,(0a065h)		;9ce0   ; 0xA065 variable de ventana_abre
	ld de,(0a06dh)		;9ce3   ; 0xA06D variable de ventana_abre
	or a			;9ce7
	sbc hl,de		;9ce8
	push hl			;9cea
	ld hl,(0a067h)		;9ceb   ; 0xA067 variable de ventana_abre
	ld de,(0a06fh)		;9cee   ; 0xA06F variable de ventana_abre
	or a			;9cf2
	sbc hl,de		;9cf3
	push hl			;9cf5
	ld de,(0a06dh)		;9cf6   ; 0xA06D variable de ventana_abre
	ld hl,(0a06dh)		;9cfa   ; 0xA06D variable de ventana_abre
	add hl,de			;9cfd
	inc hl			;9cfe
	push hl			;9cff
	ld de,00001h		;9d00
	ld hl,(0a073h)		;9d03   ; 0xA073 argumento de ventana_abre
	call rectangulo		;9d06   ; rectangulo: HMMV
	ld hl,(0a065h)		;9d09   ; 0xA065 variable de ventana_abre
	ld de,(0a06dh)		;9d0c   ; 0xA06D variable de ventana_abre
	or a			;9d10
	sbc hl,de		;9d11
	push hl			;9d13
	ld de,(0a067h)		;9d14   ; 0xA067 variable de ventana_abre
	ld hl,(0a06fh)		;9d18   ; 0xA06F variable de ventana_abre
	add hl,de			;9d1b
	push hl			;9d1c
	ld de,(0a06dh)		;9d1d   ; 0xA06D variable de ventana_abre
	ld hl,(0a06dh)		;9d21   ; 0xA06D variable de ventana_abre
	add hl,de			;9d24
	inc hl			;9d25
	push hl			;9d26
	ld de,00001h		;9d27
	ld hl,(0a073h)		;9d2a   ; 0xA073 argumento de ventana_abre
	call rectangulo		;9d2d   ; rectangulo: HMMV
	ld hl,(0a065h)		;9d30   ; 0xA065 variable de ventana_abre
	ld de,(0a06dh)		;9d33   ; 0xA06D variable de ventana_abre
	or a			;9d37
	sbc hl,de		;9d38
	push hl			;9d3a
	ld hl,(0a067h)		;9d3b   ; 0xA067 variable de ventana_abre
	ld de,(0a06fh)		;9d3e   ; 0xA06F variable de ventana_abre
	or a			;9d42
	sbc hl,de		;9d43
	push hl			;9d45
	ld hl,00001h		;9d46
	push hl			;9d49
	ld de,(0a06fh)		;9d4a   ; 0xA06F variable de ventana_abre
	ld hl,(0a06fh)		;9d4e   ; 0xA06F variable de ventana_abre
	add hl,de			;9d51
	inc hl			;9d52
	ld de,(0a073h)		;9d53   ; 0xA073 argumento de ventana_abre
	ex de,hl			;9d57
	call rectangulo		;9d58   ; rectangulo: HMMV
	ld de,(0a065h)		;9d5b   ; 0xA065 variable de ventana_abre
	ld hl,(0a06dh)		;9d5f   ; 0xA06D variable de ventana_abre
	add hl,de			;9d62
	push hl			;9d63
	ld hl,(0a067h)		;9d64   ; 0xA067 variable de ventana_abre
	ld de,(0a06fh)		;9d67   ; 0xA06F variable de ventana_abre
	or a			;9d6b
	sbc hl,de		;9d6c
	push hl			;9d6e
	ld hl,00001h		;9d6f
	push hl			;9d72
	ld de,(0a06fh)		;9d73   ; 0xA06F variable de ventana_abre
	ld hl,(0a06fh)		;9d77   ; 0xA06F variable de ventana_abre
	add hl,de			;9d7a
	inc hl			;9d7b
	ld de,(0a073h)		;9d7c   ; 0xA073 argumento de ventana_abre
	ex de,hl			;9d80
	call rectangulo		;9d81   ; rectangulo: HMMV
	ld de,(0a06dh)		;9d84   ; 0xA06D variable de ventana_abre
	ld hl,(0a069h)		;9d88   ; 0xA069 variable de ventana_abre
	call c_ugt		;9d8b   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9D98		;9d8e
	ld hl,(0a06dh)		;9d91   ; 0xA06D variable de ventana_abre
	inc hl			;9d94
	ld (0a06dh),hl		;9d95   ; 0xA06D variable de ventana_abre
L_9D98:
	ld de,(0a06fh)		;9d98   ; 0xA06F variable de ventana_abre
	ld hl,(0a06bh)		;9d9c   ; 0xA06B variable de ventana_abre
	call c_ugt		;9d9f   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9DAC		;9da2
	ld hl,(0a06fh)		;9da5   ; 0xA06F variable de ventana_abre
	inc hl			;9da8
	ld (0a06fh),hl		;9da9   ; 0xA06F variable de ventana_abre
L_9DAC:
	ld hl,00000h		;9dac
	call espera_vueltas		;9daf   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	jp L_9CCC		;9db2
L_9DB5:
	ret			;9db5
rectangulo:		; HMMV: rellena un rectangulo con el color HL (argumentos en la pila)
	ld (0a07dh),hl		;9db6   ; 0xA07D argumento de rectangulo
	ld (0a07bh),de		;9db9   ; 0xA07B argumento de rectangulo
	pop de			;9dbd
	pop hl			;9dbe
	ld (0a079h),hl		;9dbf   ; 0xA079 argumento de rectangulo
	pop hl			;9dc2
	ld (0a077h),hl		;9dc3   ; 0xA077 argumento de rectangulo
	pop hl			;9dc6
	ld (0a075h),hl		;9dc7   ; 0xA075 argumento de rectangulo
	push de			;9dca
	ld a,(0a075h)		;9dcb   ; 0xA075 argumento de rectangulo
	ld d,a			;9dce
	ld a,(0a077h)		;9dcf   ; 0xA077 argumento de rectangulo
	ld e,a			;9dd2
	ld a,(0a079h)		;9dd3   ; 0xA079 argumento de rectangulo
	ld b,a			;9dd6
	ld a,(0a07bh)		;9dd7   ; 0xA07B argumento de rectangulo
	ld c,a			;9dda
	ld l,0c0h		;9ddb
	ld a,(0a07dh)		;9ddd   ; 0xA07D argumento de rectangulo
	call hmmv		;9de0   ; hmmv: HMMV
	ret			;9de3
fondo_guarda:		; Copia (HMMM) un rectangulo de la pantalla a la zona escondida
	ld (0a085h),hl		;9de4   ; 0xA085 argumento de fondo_guarda
	ld (0a083h),de		;9de7   ; 0xA083 argumento de fondo_guarda
	pop de			;9deb
	pop hl			;9dec
	ld (0a081h),hl		;9ded   ; 0xA081 argumento de fondo_guarda
	pop hl			;9df0
	ld (0a07fh),hl		;9df1   ; 0xA07F argumento de fondo_guarda
	push de			;9df4
	ld a,(0a07fh)		;9df5   ; 0xA07F argumento de fondo_guarda
	ld d,a			;9df8
	ld a,(0a081h)		;9df9   ; 0xA081 argumento de fondo_guarda
	ld e,a			;9dfc
	ld a,(0a083h)		;9dfd   ; 0xA083 argumento de fondo_guarda
	ld b,a			;9e00
	ld a,(0a085h)		;9e01   ; 0xA085 argumento de fondo_guarda
	ld c,a			;9e04
	push de			;9e05
	pop hl			;9e06
	call hmmm_01		;9e07   ; hmmm_01: HMMM (0xD0) copia un rectangulo de VRAM a VRAM
	ret			;9e0a
fondo_pon:		; Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld (0a08dh),hl		;9e0b   ; 0xA08D argumento de fondo_pon
	ld (0a08bh),de		;9e0e   ; 0xA08B argumento de fondo_pon
	pop de			;9e12
	pop hl			;9e13
	ld (0a089h),hl		;9e14   ; 0xA089 argumento de fondo_pon
	pop hl			;9e17
	ld (0a087h),hl		;9e18   ; 0xA087 argumento de fondo_pon
	push de			;9e1b
	ld a,(0a087h)		;9e1c   ; 0xA087 argumento de fondo_pon
	ld d,a			;9e1f
	ld a,(0a089h)		;9e20   ; 0xA089 argumento de fondo_pon
	ld e,a			;9e23
	ld a,(0a08bh)		;9e24   ; 0xA08B argumento de fondo_pon
	ld b,a			;9e27
	ld a,(0a08dh)		;9e28   ; 0xA08D argumento de fondo_pon
	ld c,a			;9e2b
	push de			;9e2c
	pop hl			;9e2d
	call hmmm		;9e2e   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	ret			;9e31
ventana_cierra:		; Cierra una ventana encogiendola hasta el centro y reponiendo el fondo guardado
	ld (0a095h),hl		;9e32   ; 0xA095 argumento de ventana_cierra
	ld (0a093h),de		;9e35   ; 0xA093 argumento de ventana_cierra
	pop de			;9e39
	pop hl			;9e3a
	ld (0a091h),hl		;9e3b   ; 0xA091 argumento de ventana_cierra
	pop hl			;9e3e
	ld (0a08fh),hl		;9e3f   ; 0xA08F argumento de ventana_cierra
	push de			;9e42
	ld de,(0a08fh)		;9e43   ; 0xA08F argumento de ventana_cierra
	ld hl,00008h		;9e47
	call c_mul32		;9e4a   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;9e4d
	dec hl			;9e4e
	ld (0a08fh),hl		;9e4f   ; 0xA08F argumento de ventana_cierra
	ld de,(0a091h)		;9e52   ; 0xA091 argumento de ventana_cierra
	ld hl,0000ah		;9e56
	call c_mul32		;9e59   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;9e5c
	dec hl			;9e5d
	ld (0a091h),hl		;9e5e   ; 0xA091 argumento de ventana_cierra
	ld de,(0a093h)		;9e61   ; 0xA093 argumento de ventana_cierra
	ld hl,00008h		;9e65
	call c_mul32		;9e68   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;9e6b
	add hl,de			;9e6e
	ld (0a093h),hl		;9e6f   ; 0xA093 argumento de ventana_cierra
	ld de,(0a095h)		;9e72   ; 0xA095 argumento de ventana_cierra
	ld hl,0000ah		;9e76
	call c_mul32		;9e79   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;9e7c
	add hl,de			;9e7f
	ld (0a095h),hl		;9e80   ; 0xA095 argumento de ventana_cierra
	ld de,(0a093h)		;9e83   ; 0xA093 argumento de ventana_cierra
	ld hl,00002h		;9e87
	call c_udiv_de		;9e8a   ; c_udiv_de: Division sin signo
	ld (0a09dh),hl		;9e8d   ; 0xA09D variable de ventana_cierra
	ld de,(0a095h)		;9e90   ; 0xA095 argumento de ventana_cierra
	ld hl,00002h		;9e94
	call c_udiv_de		;9e97   ; c_udiv_de: Division sin signo
	ld (0a09fh),hl		;9e9a   ; 0xA09F variable de ventana_cierra
	ld de,(0a08fh)		;9e9d   ; 0xA08F argumento de ventana_cierra
	ld hl,(0a09dh)		;9ea1   ; 0xA09D variable de ventana_cierra
	add hl,de			;9ea4
	ld (0a099h),hl		;9ea5   ; 0xA099 variable de ventana_cierra
	ld de,(0a091h)		;9ea8   ; 0xA091 argumento de ventana_cierra
	ld hl,(0a09fh)		;9eac   ; 0xA09F variable de ventana_cierra
	add hl,de			;9eaf
	ld (0a09bh),hl		;9eb0   ; 0xA09B variable de ventana_cierra
	ld hl,(0a09dh)		;9eb3   ; 0xA09D variable de ventana_cierra
	ld (0a0a1h),hl		;9eb6   ; 0xA0A1 variable de ventana_cierra
	ld hl,(0a09fh)		;9eb9   ; 0xA09F variable de ventana_cierra
	ld (0a0a3h),hl		;9ebc   ; 0xA0A3 variable de ventana_cierra
	ld hl,(0a09dh)		;9ebf   ; 0xA09D variable de ventana_cierra
	ld (0a0a5h),hl		;9ec2   ; 0xA0A5 variable de ventana_cierra
	ld de,(0a09dh)		;9ec5   ; 0xA09D variable de ventana_cierra
	ld hl,(0a09fh)		;9ec9   ; 0xA09F variable de ventana_cierra
	call c_ugt		;9ecc   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_9ED8		;9ecf
	ld hl,(0a09fh)		;9ed2   ; 0xA09F variable de ventana_cierra
	ld (0a0a5h),hl		;9ed5   ; 0xA0A5 variable de ventana_cierra
L_9ED8:
	ld hl,(0a0a5h)		;9ed8   ; 0xA0A5 variable de ventana_cierra
	ld (0a097h),hl		;9edb   ; 0xA097 variable de ventana_cierra
	jp L_9EE8		;9ede
L_9EE1:
	ld hl,(0a097h)		;9ee1   ; 0xA097 variable de ventana_cierra
	dec hl			;9ee4
	ld (0a097h),hl		;9ee5   ; 0xA097 variable de ventana_cierra
L_9EE8:
	ld de,(0a097h)		;9ee8   ; 0xA097 variable de ventana_cierra
	ld hl,00000h		;9eec
	call c_ne		;9eef   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_9FB2		;9ef2
	ld hl,(0a099h)		;9ef5   ; 0xA099 variable de ventana_cierra
	ld de,(0a0a1h)		;9ef8   ; 0xA0A1 variable de ventana_cierra
	or a			;9efc
	sbc hl,de		;9efd
	push hl			;9eff
	ld hl,(0a09bh)		;9f00   ; 0xA09B variable de ventana_cierra
	ld de,(0a0a3h)		;9f03   ; 0xA0A3 variable de ventana_cierra
	or a			;9f07
	sbc hl,de		;9f08
	push hl			;9f0a
	ld de,(0a0a1h)		;9f0b   ; 0xA0A1 variable de ventana_cierra
	ld hl,(0a0a1h)		;9f0f   ; 0xA0A1 variable de ventana_cierra
	add hl,de			;9f12
	inc hl			;9f13
	ld de,00001h		;9f14
	ex de,hl			;9f17
	call fondo_pon		;9f18   ; fondo_pon: Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld hl,(0a099h)		;9f1b   ; 0xA099 variable de ventana_cierra
	ld de,(0a0a1h)		;9f1e   ; 0xA0A1 variable de ventana_cierra
	or a			;9f22
	sbc hl,de		;9f23
	push hl			;9f25
	ld de,(0a09bh)		;9f26   ; 0xA09B variable de ventana_cierra
	ld hl,(0a0a3h)		;9f2a   ; 0xA0A3 variable de ventana_cierra
	add hl,de			;9f2d
	push hl			;9f2e
	ld de,(0a0a1h)		;9f2f   ; 0xA0A1 variable de ventana_cierra
	ld hl,(0a0a1h)		;9f33   ; 0xA0A1 variable de ventana_cierra
	add hl,de			;9f36
	inc hl			;9f37
	ld de,00001h		;9f38
	ex de,hl			;9f3b
	call fondo_pon		;9f3c   ; fondo_pon: Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld hl,(0a099h)		;9f3f   ; 0xA099 variable de ventana_cierra
	ld de,(0a0a1h)		;9f42   ; 0xA0A1 variable de ventana_cierra
	or a			;9f46
	sbc hl,de		;9f47
	push hl			;9f49
	ld hl,(0a09bh)		;9f4a   ; 0xA09B variable de ventana_cierra
	ld de,(0a0a3h)		;9f4d   ; 0xA0A3 variable de ventana_cierra
	or a			;9f51
	sbc hl,de		;9f52
	push hl			;9f54
	ld hl,00001h		;9f55
	push hl			;9f58
	ld de,(0a0a3h)		;9f59   ; 0xA0A3 variable de ventana_cierra
	ld hl,(0a0a3h)		;9f5d   ; 0xA0A3 variable de ventana_cierra
	add hl,de			;9f60
	inc hl			;9f61
	pop de			;9f62
	call fondo_pon		;9f63   ; fondo_pon: Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld de,(0a099h)		;9f66   ; 0xA099 variable de ventana_cierra
	ld hl,(0a0a1h)		;9f6a   ; 0xA0A1 variable de ventana_cierra
	add hl,de			;9f6d
	push hl			;9f6e
	ld hl,(0a09bh)		;9f6f   ; 0xA09B variable de ventana_cierra
	ld de,(0a0a3h)		;9f72   ; 0xA0A3 variable de ventana_cierra
	or a			;9f76
	sbc hl,de		;9f77
	push hl			;9f79
	ld hl,00001h		;9f7a
	push hl			;9f7d
	ld de,(0a0a3h)		;9f7e   ; 0xA0A3 variable de ventana_cierra
	ld hl,(0a0a3h)		;9f82   ; 0xA0A3 variable de ventana_cierra
	add hl,de			;9f85
	inc hl			;9f86
	pop de			;9f87
	call fondo_pon		;9f88   ; fondo_pon: Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld hl,(0a0a1h)		;9f8b   ; 0xA0A1 variable de ventana_cierra
	ld a,h			;9f8e
	or l			;9f8f
	jp z,L_9F9A		;9f90
	ld hl,(0a0a1h)		;9f93   ; 0xA0A1 variable de ventana_cierra
	dec hl			;9f96
	ld (0a0a1h),hl		;9f97   ; 0xA0A1 variable de ventana_cierra
L_9F9A:
	ld hl,(0a0a3h)		;9f9a   ; 0xA0A3 variable de ventana_cierra
	ld a,h			;9f9d
	or l			;9f9e
	jp z,L_9FA9		;9f9f
	ld hl,(0a0a3h)		;9fa2   ; 0xA0A3 variable de ventana_cierra
	dec hl			;9fa5
	ld (0a0a3h),hl		;9fa6   ; 0xA0A3 variable de ventana_cierra
L_9FA9:
	ld hl,00002h		;9fa9
	call espera_vueltas		;9fac   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	jp L_9EE1		;9faf
L_9FB2:
	ret			;9fb2

; ----------------------------------------------------------------------
; DATOS vars_pantallas: Variables de las pantallas (esperas, ventanas,
;   textos): 9FC9 "GAME  OVER", 9FE0 "PAUSE", 9FD6 sus colores...
;   0x9fb3..0xa0bb  (264 bytes)
DATA_vars_pantallas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fb3  ................
	defb 000h,000h,000h,000h,000h,000h,0cbh,09fh,047h,041h,04dh,045h,020h,020h,04fh,056h	; 9fc3  ........GAME  OV
	defb 045h,052h,000h,0d8h,09fh,005h,000h,001h,000h,000h,000h,001h,000h,0e2h,09fh,050h	; 9fd3  ER.............P
	defb 041h,055h,053h,045h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fe3  AUSE............
	defb 000h,009h,000h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ff3  ...  ...........
	defb 020h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a003     .............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a013  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a023  ................
	defb 000h,000h,000h,000h,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a033  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a043  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a053  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a063  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a073  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a083  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a093  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0a3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a0b3  ........

; ======================================================================
; CODIGO 0xa0bb..0xa629  (1390 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Resumen de la fase y puntos (10 cifras decimales) =====
; ----------------------------------------------------------------------
resumen_ronda:		; El resumen de la fase en una ventana: STAGE SCORE, cada jugada (1, 2, 3 y 4 lineas) por sus puntos (40, 100, 300, 1200), las caidas (DROPS), el total; lo suma a la puntuacion y espera 120 vueltas o una tecla
	exx			;a0bb
	pop bc			;a0bc
	pop de			;a0bd
	pop hl			;a0be
	push hl			;a0bf
	push de			;a0c0
	exx			;a0c1
	push hl			;a0c2
	push de			;a0c3
	push bc			;a0c4
	exx			;a0c5
	push bc			;a0c6
	ld (0a631h),hl		;a0c7   ; 0xA631 variable de resumen_ronda
	ld (0a62fh),de		;a0ca   ; 0xA62F variable de resumen_ronda
	pop de			;a0ce
	pop hl			;a0cf
	ld (0a62dh),hl		;a0d0   ; 0xA62D variable de resumen_ronda
	pop hl			;a0d3
	ld (0a62bh),hl		;a0d4   ; 0xA62B variable de resumen_ronda
	pop hl			;a0d7
	ld (0a629h),hl		;a0d8   ; 0xA629 variable de resumen_ronda
	push de			;a0db
	ld hl,0a0a7h		;a0dc
	ld (0a63bh),hl		;a0df   ; 0xA63B variable de resumen_ronda
	ld hl,00002h		;a0e2
	push hl			;a0e5
	ld hl,00004h		;a0e6
	push hl			;a0e9
	ld hl,0001ch		;a0ea
	push hl			;a0ed
	ld de,0000ah		;a0ee
	ld hl,00022h		;a0f1
	call ventana_abre		;a0f4   ; ventana de color 0x22
	ld hl,00003h		;a0f7
	push hl			;a0fa
	ld hl,00005h		;a0fb
	push hl			;a0fe
	ld hl,0001ah		;a0ff
	push hl			;a102
	ld de,00008h		;a103
	ld hl,00000h		;a106
	call ventana_abre		;a109   ; y otra dentro
	ld hl,00003h		;a10c
	ld (0a635h),hl		;a10f   ; 0xA635 variable de resumen_ronda
	ld hl,00005h		;a112
	ld (0a637h),hl		;a115   ; 0xA637 variable de resumen_ronda
	ld hl,(0a635h)		;a118   ; 0xA635 variable de resumen_ronda
	inc hl			;a11b
	inc hl			;a11c
	push hl			;a11d
	ld hl,(0a637h)		;a11e   ; 0xA637 variable de resumen_ronda
	push hl			;a121
	ld hl,0a63dh		;a122   ; "STAGE SCORE"
	ld de,00004h		;a125
	ex de,hl			;a128
	call texto		;a129   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a635h)		;a12c   ; 0xA635 variable de resumen_ronda
	push hl			;a12f
	ld hl,(0a637h)		;a130   ; 0xA637 variable de resumen_ronda
	inc hl			;a133
	push hl			;a134
	ld hl,0a64eh		;a135   ; "SINGLE    40 *"
	ld de,00007h		;a138
	ex de,hl			;a13b
	call texto		;a13c   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a629h)		;a13f   ; 0xA629 variable de resumen_ronda
	push hl			;a142
	ld hl,(0a637h)		;a143   ; 0xA637 variable de resumen_ronda
	inc hl			;a146
	pop de			;a147
	call cuenta_pinta		;a148   ; cuenta_pinta: Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la de
	ld de,(0a629h)		;a14b   ; jugadas de 1 linea * 40
	ld hl,00028h		;a14f
	call c_mul32		;a152   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;a155
	ld de,(0a63bh)		;a156   ; 0xA63B variable de resumen_ronda
	ld hl,00000h		;a15a
	call numero_texto		;a15d   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0a635h)		;a160   ; 0xA635 variable de resumen_ronda
	ld hl,00015h		;a164
	add hl,de			;a167
	push hl			;a168
	ld hl,(0a637h)		;a169   ; 0xA637 variable de resumen_ronda
	inc hl			;a16c
	push hl			;a16d
	ld de,(0a63bh)		;a16e   ; 0xA63B variable de resumen_ronda
	ld hl,00007h		;a172
	call texto		;a175   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a635h)		;a178   ; 0xA635 variable de resumen_ronda
	push hl			;a17b
	ld hl,(0a637h)		;a17c   ; 0xA637 variable de resumen_ronda
	inc hl			;a17f
	inc hl			;a180
	push hl			;a181
	ld hl,0a662h		;a182   ; "DOUBLE   100 *"
	ld de,00007h		;a185
	ex de,hl			;a188
	call texto		;a189   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a62bh)		;a18c   ; 0xA62B variable de resumen_ronda
	push hl			;a18f
	ld hl,(0a637h)		;a190   ; 0xA637 variable de resumen_ronda
	inc hl			;a193
	inc hl			;a194
	pop de			;a195
	call cuenta_pinta		;a196   ; cuenta_pinta: Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la de
	ld de,(0a62bh)		;a199   ; de 2 lineas * 100
	ld hl,00064h		;a19d
	call c_mul32		;a1a0   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;a1a3
	ld de,(0a63bh)		;a1a4   ; 0xA63B variable de resumen_ronda
	ld hl,00000h		;a1a8
	call numero_texto		;a1ab   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0a635h)		;a1ae   ; 0xA635 variable de resumen_ronda
	ld hl,00015h		;a1b2
	add hl,de			;a1b5
	push hl			;a1b6
	ld hl,(0a637h)		;a1b7   ; 0xA637 variable de resumen_ronda
	inc hl			;a1ba
	inc hl			;a1bb
	push hl			;a1bc
	ld de,(0a63bh)		;a1bd   ; 0xA63B variable de resumen_ronda
	ld hl,00007h		;a1c1
	call texto		;a1c4   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a635h)		;a1c7   ; 0xA635 variable de resumen_ronda
	push hl			;a1ca
	ld hl,(0a637h)		;a1cb   ; 0xA637 variable de resumen_ronda
	inc hl			;a1ce
	inc hl			;a1cf
	inc hl			;a1d0
	push hl			;a1d1
	ld hl,0a676h		;a1d2   ; "TRIPLE   300 *"
	ld de,00007h		;a1d5
	ex de,hl			;a1d8
	call texto		;a1d9   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a62dh)		;a1dc   ; 0xA62D variable de resumen_ronda
	push hl			;a1df
	ld hl,(0a637h)		;a1e0   ; 0xA637 variable de resumen_ronda
	inc hl			;a1e3
	inc hl			;a1e4
	inc hl			;a1e5
	pop de			;a1e6
	call cuenta_pinta		;a1e7   ; cuenta_pinta: Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la de
	ld de,(0a62dh)		;a1ea   ; de 3 lineas * 300
	ld hl,0012ch		;a1ee
	call c_mul32		;a1f1   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;a1f4
	ld de,(0a63bh)		;a1f5   ; 0xA63B variable de resumen_ronda
	ld hl,00000h		;a1f9
	call numero_texto		;a1fc   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0a635h)		;a1ff   ; 0xA635 variable de resumen_ronda
	ld hl,00015h		;a203
	add hl,de			;a206
	push hl			;a207
	ld hl,(0a637h)		;a208   ; 0xA637 variable de resumen_ronda
	inc hl			;a20b
	inc hl			;a20c
	inc hl			;a20d
	push hl			;a20e
	ld de,(0a63bh)		;a20f   ; 0xA63B variable de resumen_ronda
	ld hl,00007h		;a213
	call texto		;a216   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a635h)		;a219   ; 0xA635 variable de resumen_ronda
	push hl			;a21c
	ld de,(0a637h)		;a21d   ; 0xA637 variable de resumen_ronda
	ld hl,00004h		;a221
	add hl,de			;a224
	push hl			;a225
	ld hl,0a68ah		;a226   ; "TETRIS  1200 *"
	ld de,00007h		;a229
	ex de,hl			;a22c
	call texto		;a22d   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a62fh)		;a230   ; 0xA62F variable de resumen_ronda
	push hl			;a233
	ld de,(0a637h)		;a234   ; 0xA637 variable de resumen_ronda
	ld hl,00004h		;a238
	add hl,de			;a23b
	pop de			;a23c
	call cuenta_pinta		;a23d   ; cuenta_pinta: Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la de
	ld de,(0a62fh)		;a240   ; de 4 lineas * 1200
	ld hl,004b0h		;a244
	call c_mul32		;a247   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;a24a
	ld de,(0a63bh)		;a24b   ; 0xA63B variable de resumen_ronda
	ld hl,00000h		;a24f
	call numero_texto		;a252   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0a635h)		;a255   ; 0xA635 variable de resumen_ronda
	ld hl,00015h		;a259
	add hl,de			;a25c
	push hl			;a25d
	ld de,(0a637h)		;a25e   ; 0xA637 variable de resumen_ronda
	ld hl,00004h		;a262
	add hl,de			;a265
	push hl			;a266
	ld de,(0a63bh)		;a267   ; 0xA63B variable de resumen_ronda
	ld hl,00007h		;a26b
	call texto		;a26e   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a635h)		;a271   ; 0xA635 variable de resumen_ronda
	push hl			;a274
	ld de,(0a637h)		;a275   ; 0xA637 variable de resumen_ronda
	ld hl,00005h		;a279
	add hl,de			;a27c
	push hl			;a27d
	ld hl,0a69eh		;a27e   ; "DROPS": las filas de caida libre, 1 punto cada una
	ld de,00007h		;a281
	ex de,hl			;a284
	call texto		;a285   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a631h)		;a288   ; 0xA631 variable de resumen_ronda
	push hl			;a28b
	ld de,(0a63bh)		;a28c   ; 0xA63B variable de resumen_ronda
	ld hl,00000h		;a290
	call numero_texto		;a293   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0a635h)		;a296   ; 0xA635 variable de resumen_ronda
	ld hl,00015h		;a29a
	add hl,de			;a29d
	push hl			;a29e
	ld de,(0a637h)		;a29f   ; 0xA637 variable de resumen_ronda
	ld hl,00005h		;a2a3
	add hl,de			;a2a6
	push hl			;a2a7
	ld de,(0a63bh)		;a2a8   ; 0xA63B variable de resumen_ronda
	ld hl,00007h		;a2ac
	call texto		;a2af   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a635h)		;a2b2   ; 0xA635 variable de resumen_ronda
	push hl			;a2b5
	ld de,(0a637h)		;a2b6   ; 0xA637 variable de resumen_ronda
	ld hl,00006h		;a2ba
	add hl,de			;a2bd
	push hl			;a2be
	ld hl,0a6b2h		;a2bf   ; "TOTAL"
	ld de,00005h		;a2c2
	ex de,hl			;a2c5
	call texto		;a2c6   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a635h)		;a2c9   ; 0xA635 variable de resumen_ronda
	push hl			;a2cc
	ld de,(0a637h)		;a2cd   ; 0xA637 variable de resumen_ronda
	ld hl,00007h		;a2d1
	add hl,de			;a2d4
	push hl			;a2d5
	ld hl,0a6c6h		;a2d6   ; "SCORE"
	ld de,00003h		;a2d9
	ex de,hl			;a2dc
	call texto		;a2dd   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld de,(0a629h)		;a2e0   ; el total de la fase
	ld hl,00028h		;a2e4
	call c_mul32		;a2e7   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;a2ea
	ld de,(0a62bh)		;a2eb   ; 0xA62B variable de resumen_ronda
	ld hl,00064h		;a2ef
	call c_mul32		;a2f2   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;a2f5   ; quita de la pila el argumento que se le paso
	add hl,de			;a2f6
	push hl			;a2f7
	ld de,(0a62dh)		;a2f8   ; 0xA62D variable de resumen_ronda
	ld hl,0012ch		;a2fc
	call c_mul32		;a2ff   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;a302   ; quita de la pila el argumento que se le paso
	add hl,de			;a303
	push hl			;a304
	ld de,(0a62fh)		;a305   ; 0xA62F variable de resumen_ronda
	ld hl,004b0h		;a309
	call c_mul32		;a30c   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;a30f   ; quita de la pila el argumento que se le paso
	add hl,de			;a310
	ld de,(0a631h)		;a311   ; 0xA631 variable de resumen_ronda
	add hl,de			;a315
	ld (0a639h),hl		;a316   ; 0xA639 variable de resumen_ronda
	ld hl,(0a639h)		;a319   ; 0xA639 variable de resumen_ronda
	push hl			;a31c
	ld de,(0a63bh)		;a31d   ; 0xA63B variable de resumen_ronda
	ld hl,00000h		;a321
	call numero_texto		;a324   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0a635h)		;a327   ; 0xA635 variable de resumen_ronda
	ld hl,00015h		;a32b
	add hl,de			;a32e
	push hl			;a32f
	ld de,(0a637h)		;a330   ; 0xA637 variable de resumen_ronda
	ld hl,00006h		;a334
	add hl,de			;a337
	push hl			;a338
	ld de,(0a63bh)		;a339   ; 0xA63B variable de resumen_ronda
	ld hl,00005h		;a33d
	call texto		;a340   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0a639h)		;a343   ; a la puntuacion (A4DA)
	call puntos_suma		;a346   ; puntos_suma: Suma HL a la puntuacion
	ld de,(0a635h)		;a349   ; 0xA635 variable de resumen_ronda
	ld hl,00013h		;a34d   ; y la puntuacion en pantalla
	add hl,de			;a350
	ld de,00008h		;a351
	call c_mul32		;a354   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;a357
	ld de,(0a637h)		;a358   ; 0xA637 variable de resumen_ronda
	ld hl,00007h		;a35c
	add hl,de			;a35f
	ld de,0000ah		;a360
	call c_mul32		;a363   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00003h		;a366
	ex de,hl			;a369
	call puntos_pinta		;a36a   ; puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ld hl,00000h		;a36d   ; 120 esperas o una tecla
	ld (0a633h),hl		;a370   ; 0xA633 variable de resumen_ronda
	jp L_A37D		;a373
L_A376:
	ld hl,(0a633h)		;a376   ; 0xA633 variable de resumen_ronda
	inc hl			;a379
	ld (0a633h),hl		;a37a   ; 0xA633 variable de resumen_ronda
L_A37D:
	ld de,(0a633h)		;a37d   ; 0xA633 variable de resumen_ronda
	ld hl,00078h		;a381
	call c_ugt		;a384   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_A39F		;a387
	ld hl,00002h		;a38a
	call espera_o_tecla		;a38d   ; espera_o_tecla: Espera HL * 100 vueltas
	ld de,00000h		;a390
	call c_ne		;a393   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_A39C		;a396
	jp L_A39F		;a399
L_A39C:
	jp L_A376		;a39c
L_A39F:
	ld hl,00002h		;a39f   ; cierra la ventana
	push hl			;a3a2
	ld hl,00004h		;a3a3
	push hl			;a3a6
	ld de,0001ch		;a3a7
	ld hl,0000ah		;a3aa
	call ventana_cierra		;a3ad   ; ventana_cierra: Cierra una ventana encogiendola hasta el centro y reponiendo el fondo guardado
	ret			;a3b0
puntos_pinta3:		; Entrada de puntos_pinta con el tercer argumento en BC (prologo del compilador; SIN LLAMAR)
	pop ix		;a3b1
	push hl			;a3b3
	push ix		;a3b4
	ld h,b			;a3b6
	ld l,c			;a3b7
puntos_pinta:		; Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posicion (DE, pila) con el color HL
	ld (0a6deh),hl		;a3b8   ; 0xA6DE argumento de puntos_pinta
	ld (0a6dch),de		;a3bb   ; 0xA6DC argumento de puntos_pinta
	pop de			;a3bf
	pop hl			;a3c0
	ld (0a6dah),hl		;a3c1   ; 0xA6DA argumento de puntos_pinta
	push de			;a3c4
	ld hl,0a0a7h		;a3c5
	ld (0a6e4h),hl		;a3c8   ; 0xA6E4 argumento de puntos_pinta
	ld hl,00000h		;a3cb
	ld (0a6e2h),hl		;a3ce   ; 0xA6E2 argumento de puntos_pinta
	ld hl,00000h		;a3d1
	ld (0a6e0h),hl		;a3d4   ; 0xA6E0 argumento de puntos_pinta
	jp L_A3E1		;a3d7
L_A3DA:
	ld hl,(0a6e0h)		;a3da   ; 0xA6E0 argumento de puntos_pinta
	inc hl			;a3dd
	ld (0a6e0h),hl		;a3de   ; 0xA6E0 argumento de puntos_pinta
L_A3E1:
	ld de,(0a6e0h)		;a3e1   ; 0xA6E0 argumento de puntos_pinta
	ld hl,00009h		;a3e5
	call c_ugt		;a3e8   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_A449		;a3eb
	ld hl,(0a6e4h)		;a3ee   ; 0xA6E4 argumento de puntos_pinta
	push hl			;a3f1
	ld hl,00020h		;a3f2
	ld a,l			;a3f5
	pop hl			;a3f6
	ld (hl),a			;a3f7
	ld hl,(09408h)		;a3f8   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a3fb
	ld hl,(0a6e0h)		;a3fc   ; 0xA6E0 argumento de puntos_pinta
	add hl,hl			;a3ff
	pop de			;a400
	add hl,de			;a401
	ld a,(hl)			;a402   ; HL = la palabra de (HL)
	inc hl			;a403
	ld h,(hl)			;a404
	ld l,a			;a405
	ld de,00000h		;a406
	call c_ne		;a409   ; c_ne: HL = 1 si HL != DE, 0 si no
	push hl			;a40c
	ld de,(0a6e2h)		;a40d   ; 0xA6E2 argumento de puntos_pinta
	ld hl,00001h		;a411
	call c_eq		;a414   ; c_eq: HL = 1 si HL == DE, 0 si no
	pop de			;a417   ; quita de la pila el argumento que se le paso
	call c_or		;a418   ; c_or: HL = HL | DE
	ld a,h			;a41b
	or l			;a41c
	jp z,L_A43F		;a41d
	ld hl,(09408h)		;a420   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a423
	ld hl,(0a6e0h)		;a424   ; 0xA6E0 argumento de puntos_pinta
	add hl,hl			;a427
	pop de			;a428
	add hl,de			;a429
	ld a,(hl)			;a42a   ; HL = la palabra de (HL)
	inc hl			;a42b
	ld h,(hl)			;a42c
	ld l,a			;a42d
	push hl			;a42e
	ld de,(0a6e4h)		;a42f   ; 0xA6E4 argumento de puntos_pinta
	ld hl,00002h		;a433
	call numero_texto		;a436   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,00001h		;a439
	ld (0a6e2h),hl		;a43c   ; 0xA6E2 argumento de puntos_pinta
L_A43F:
	ld hl,(0a6e4h)		;a43f   ; 0xA6E4 argumento de puntos_pinta
	inc hl			;a442
	ld (0a6e4h),hl		;a443   ; 0xA6E4 argumento de puntos_pinta
	jp L_A3DA		;a446
L_A449:
	ld hl,(09408h)		;a449   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a44c
	ld hl,00009h		;a44d
	add hl,hl			;a450
	pop de			;a451
	add hl,de			;a452
	ld a,(hl)			;a453   ; HL = la palabra de (HL)
	inc hl			;a454
	ld h,(hl)			;a455
	ld l,a			;a456
	push hl			;a457
	ld de,(0a6e4h)		;a458   ; 0xA6E4 argumento de puntos_pinta
	ld hl,00002h		;a45c
	call numero_texto		;a45f   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,(0a6dah)		;a462   ; 0xA6DA argumento de puntos_pinta
	push hl			;a465
	ld hl,(0a6dch)		;a466   ; 0xA6DC argumento de puntos_pinta
	push hl			;a469
	ld hl,0a6e6h		;a46a
	ld de,00007h		;a46d
	ex de,hl			;a470
	call texto_fino		;a471   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,(0a6dah)		;a474   ; 0xA6DA argumento de puntos_pinta
	push hl			;a477
	ld hl,(0a6dch)		;a478   ; 0xA6DC argumento de puntos_pinta
	push hl			;a47b
	ld hl,0a0a7h		;a47c
	inc hl			;a47f
	inc hl			;a480
	inc hl			;a481
	ld de,(0a6deh)		;a482   ; 0xA6DE argumento de puntos_pinta
	ex de,hl			;a486
	call texto_fino		;a487   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ret			;a48a
cuenta_pinta:		; Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la derecha
	ld (0a6f0h),hl		;a48b   ; 0xA6F0 argumento de cuenta_pinta
	ld (0a6eeh),de		;a48e   ; 0xA6EE argumento de cuenta_pinta
	ld hl,0a0a7h		;a492
	ld (0a6f2h),hl		;a495   ; 0xA6F2 argumento de cuenta_pinta
	ld hl,(0a6eeh)		;a498   ; 0xA6EE argumento de cuenta_pinta
	push hl			;a49b
	ld de,(0a6f2h)		;a49c   ; 0xA6F2 argumento de cuenta_pinta
	ld hl,00002h		;a4a0
	call numero_texto		;a4a3   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0a6eeh)		;a4a6   ; 0xA6EE argumento de cuenta_pinta
	ld hl,0000ah		;a4aa
	call c_ugt		;a4ad   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_A4BC		;a4b0
	ld hl,00004h		;a4b3
	ld (0a6f4h),hl		;a4b6   ; 0xA6F4 variable de cuenta_pinta
	jp L_A4C2		;a4b9
L_A4BC:
	ld hl,00003h		;a4bc
	ld (0a6f4h),hl		;a4bf   ; 0xA6F4 variable de cuenta_pinta
L_A4C2:
	ld de,(0a6f4h)		;a4c2   ; 0xA6F4 variable de cuenta_pinta
	ld hl,0000fh		;a4c6
	add hl,de			;a4c9
	push hl			;a4ca
	ld hl,(0a6f0h)		;a4cb   ; 0xA6F0 argumento de cuenta_pinta
	push hl			;a4ce
	ld de,(0a6f2h)		;a4cf   ; 0xA6F2 argumento de cuenta_pinta
	ld hl,00007h		;a4d3
	call texto		;a4d6   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ret			;a4d9
puntos_suma:		; Suma HL a la puntuacion: 10 cifras decimales, una por palabra (940A, la mas alta primero), con acarreo cifra a cifra
	ld (0a6f6h),hl		;a4da   ; 0xA6F6 argumento de puntos_suma
	ld hl,(0a6f6h)		;a4dd   ; 0xA6F6 argumento de puntos_suma
	ld (0a6fah),hl		;a4e0   ; 0xA6FA argumento de puntos_suma
	ld (0a6f8h),hl		;a4e3   ; 0xA6F8 argumento de puntos_suma
	ld hl,0000ah		;a4e6
	ld (0a6fch),hl		;a4e9   ; 0xA6FC argumento de puntos_suma
	ld hl,00009h		;a4ec
	ld (0a6feh),hl		;a4ef   ; 0xA6FE argumento de puntos_suma
	jp L_A4FC		;a4f2
L_A4F5:
	ld hl,(0a6feh)		;a4f5   ; 0xA6FE argumento de puntos_suma
	dec hl			;a4f8
	ld (0a6feh),hl		;a4f9   ; 0xA6FE argumento de puntos_suma
L_A4FC:
	ld de,(0a6feh)		;a4fc   ; 0xA6FE argumento de puntos_suma
	ld hl,00005h		;a500
	call c_ult		;a503   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_A576		;a506
	ld hl,(0a6f8h)		;a509   ; 0xA6F8 argumento de puntos_suma
	push hl			;a50c
	ld de,(0a6f8h)		;a50d   ; 0xA6F8 argumento de puntos_suma
	ld hl,(0a6fch)		;a511   ; 0xA6FC argumento de puntos_suma
	call c_udiv_de		;a514   ; c_udiv_de: Division sin signo
	ld de,(0a6fch)		;a517   ; 0xA6FC argumento de puntos_suma
	call c_mul32		;a51b   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;a51e   ; quita de la pila el argumento que se le paso
	ex de,hl			;a51f
	or a			;a520
	sbc hl,de		;a521
	ld (0a6fah),hl		;a523   ; 0xA6FA argumento de puntos_suma
	ld hl,(0a6f8h)		;a526   ; 0xA6F8 argumento de puntos_suma
	ld de,(0a6fah)		;a529   ; 0xA6FA argumento de puntos_suma
	or a			;a52d
	sbc hl,de		;a52e
	ld (0a6f8h),hl		;a530   ; 0xA6F8 argumento de puntos_suma
	ld hl,(09408h)		;a533   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a536
	ld hl,(0a6feh)		;a537   ; 0xA6FE argumento de puntos_suma
	add hl,hl			;a53a
	pop de			;a53b
	add hl,de			;a53c
	ld a,(hl)			;a53d   ; HL = la palabra de (HL)
	inc hl			;a53e
	ld h,(hl)			;a53f
	ld l,a			;a540
	push hl			;a541
	ld hl,(0a6fah)		;a542   ; 0xA6FA argumento de puntos_suma
	push hl			;a545
	ld de,(0a6fch)		;a546   ; 0xA6FC argumento de puntos_suma
	ld hl,0000ah		;a54a
	call c_udiv_de		;a54d   ; c_udiv_de: Division sin signo
	pop de			;a550   ; quita de la pila el argumento que se le paso
	call c_udiv_de		;a551   ; c_udiv_de: Division sin signo
	pop de			;a554   ; quita de la pila el argumento que se le paso
	add hl,de			;a555
	ld de,(09408h)		;a556   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a55a
	push de			;a55b
	ld hl,(0a6feh)		;a55c   ; 0xA6FE argumento de puntos_suma
	add hl,hl			;a55f
	pop de			;a560
	add hl,de			;a561
	pop de			;a562
	ld (hl),e			;a563
	inc hl			;a564
	ld (hl),d			;a565
	ld hl,0000ah		;a566
	ld de,(0a6fch)		;a569   ; 0xA6FC argumento de puntos_suma
	call c_mul32		;a56d   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld (0a6fch),hl		;a570   ; 0xA6FC argumento de puntos_suma
	jp L_A4F5		;a573
L_A576:
	ld hl,(09408h)		;a576   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a579
	ld hl,00005h		;a57a
	add hl,hl			;a57d
	pop de			;a57e
	add hl,de			;a57f
	ld a,(hl)			;a580   ; HL = la palabra de (HL)
	inc hl			;a581
	ld h,(hl)			;a582
	ld l,a			;a583
	push hl			;a584
	ld de,(0a6f8h)		;a585   ; 0xA6F8 argumento de puntos_suma
	ld hl,(0a6fch)		;a589   ; 0xA6FC argumento de puntos_suma
	call c_udiv_de		;a58c   ; c_udiv_de: Division sin signo
	pop de			;a58f   ; quita de la pila el argumento que se le paso
	add hl,de			;a590
	ld de,(09408h)		;a591   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a595
	push de			;a596
	ld hl,00005h		;a597
	add hl,hl			;a59a
	pop de			;a59b
	add hl,de			;a59c
	pop de			;a59d
	ld (hl),e			;a59e
	inc hl			;a59f
	ld (hl),d			;a5a0
	ld hl,00009h		;a5a1
	ld (0a6feh),hl		;a5a4   ; 0xA6FE argumento de puntos_suma
	jp L_A5B1		;a5a7
L_A5AA:
	ld hl,(0a6feh)		;a5aa   ; 0xA6FE argumento de puntos_suma
	dec hl			;a5ad
	ld (0a6feh),hl		;a5ae   ; 0xA6FE argumento de puntos_suma
L_A5B1:
	ld de,(0a6feh)		;a5b1   ; 0xA6FE argumento de puntos_suma
	ld hl,00000h		;a5b5
	call c_ult		;a5b8   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_A628		;a5bb
	ld hl,(09408h)		;a5be   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a5c1
	ld hl,(0a6feh)		;a5c2   ; 0xA6FE argumento de puntos_suma
	add hl,hl			;a5c5
	pop de			;a5c6
	add hl,de			;a5c7
	ld a,(hl)			;a5c8   ; HL = la palabra de (HL)
	inc hl			;a5c9
	ld h,(hl)			;a5ca
	ld l,a			;a5cb
	ld de,00009h		;a5cc
	ex de,hl			;a5cf
	call c_ult		;a5d0   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_A625		;a5d3
	ld hl,00001h		;a5d6
	push hl			;a5d9
	ld hl,(09408h)		;a5da   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a5dd
	ld hl,(0a6feh)		;a5de   ; 0xA6FE argumento de puntos_suma
	dec hl			;a5e1
	add hl,hl			;a5e2
	pop de			;a5e3
	add hl,de			;a5e4
	ld a,(hl)			;a5e5   ; HL = la palabra de (HL)
	inc hl			;a5e6
	ld h,(hl)			;a5e7
	ld l,a			;a5e8
	pop de			;a5e9
	ex de,hl			;a5ea
	add hl,de			;a5eb
	ld de,(09408h)		;a5ec   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a5f0
	push de			;a5f1
	ld hl,(0a6feh)		;a5f2   ; 0xA6FE argumento de puntos_suma
	dec hl			;a5f5
	add hl,hl			;a5f6
	pop de			;a5f7
	add hl,de			;a5f8
	pop de			;a5f9
	ld (hl),e			;a5fa
	inc hl			;a5fb
	ld (hl),d			;a5fc
	ld hl,0000ah		;a5fd
	push hl			;a600
	ld hl,(09408h)		;a601   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a604
	ld hl,(0a6feh)		;a605   ; 0xA6FE argumento de puntos_suma
	add hl,hl			;a608
	pop de			;a609
	add hl,de			;a60a
	ld a,(hl)			;a60b   ; HL = la palabra de (HL)
	inc hl			;a60c
	ld h,(hl)			;a60d
	ld l,a			;a60e
	pop de			;a60f
	ex de,hl			;a610
	ex de,hl			;a611
	or a			;a612
	sbc hl,de		;a613
	ld de,(09408h)		;a615   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a619
	push de			;a61a
	ld hl,(0a6feh)		;a61b   ; 0xA6FE argumento de puntos_suma
	add hl,hl			;a61e
	pop de			;a61f
	add hl,de			;a620
	pop de			;a621
	ld (hl),e			;a622
	inc hl			;a623
	ld (hl),d			;a624
L_A625:
	jp L_A5AA		;a625
L_A628:
	ret			;a628

; ----------------------------------------------------------------------
; DATOS resumen_vars: Variables del resumen de fase y los textos: A63D "STAGE
;   SCORE", A64E "SINGLE    40 *    =", A662 DOUBLE, A676 TRIPLE, A68A TETRIS,
;   A69E "DROPS", A6B2 "TOTAL", A6C6 "SCORE"
;   0xa629..0xa700  (215 bytes)
DATA_resumen_vars:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a629  ................
	defb 000h,000h,000h,000h,020h,020h,020h,020h,020h,053h,054h,041h,047h,045h,020h,053h	; a639  ....     STAGE S
	defb 043h,04fh,052h,045h,000h,053h,049h,04eh,047h,04ch,045h,020h,020h,020h,020h,034h	; a649  CORE.SINGLE    4
	defb 030h,020h,02ah,020h,020h,020h,020h,03dh,000h,044h,04fh,055h,042h,04ch,045h,020h	; a659  0 *    =.DOUBLE
	defb 020h,020h,031h,030h,030h,020h,02ah,020h,020h,020h,020h,03dh,000h,054h,052h,049h	; a669    100 *    =.TRI
	defb 050h,04ch,045h,020h,020h,020h,033h,030h,030h,020h,02ah,020h,020h,020h,020h,03dh	; a679  PLE   300 *    =
	defb 000h,054h,045h,054h,052h,049h,053h,020h,020h,031h,032h,030h,030h,020h,02ah,020h	; a689  .TETRIS  1200 *
	defb 020h,020h,020h,03dh,000h,044h,052h,04fh,050h,053h,020h,020h,020h,020h,020h,020h	; a699     =.DROPS
	defb 020h,020h,020h,020h,020h,020h,020h,03dh,000h,020h,020h,020h,020h,020h,020h,020h	; a6a9         =.
	defb 020h,020h,054h,04fh,054h,041h,04ch,020h,020h,020h,020h,03dh,000h,020h,020h,020h	; a6b9    TOTAL    =.
	defb 020h,020h,020h,020h,020h,020h,053h,043h,04fh,052h,045h,020h,020h,020h,020h,03dh	; a6c9        SCORE    =
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,020h,020h	; a6d9  .............
	defb 020h,020h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6e9      ............
	defb 000h,000h,000h,000h,000h,000h,000h	; a6f9

; ======================================================================
; CODIGO 0xa700..0xac91  (1425 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Pantalla de eleccion: ronda, fase y musica =====
; ----------------------------------------------------------------------
eleccion:		; La pantalla de eleccion: ronda (6) y fase (10) con dos recuadros que se mueven con los cursores, luego la musica (SILENCE, TECHNOTRIS, KARINKA, TROIKA) sonando al elegirla; vuelve ronda * 10 + fase. Pone la puntuacion a 0
	jp L_A703		;a700
L_A703:
	ld hl,00000h		;a703
	ld (09422h),hl		;a706   ; 0x9422 cancion
	call fundido_salida		;a709   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	ld hl,00008h		;a70c
	call imagen_eleccion		;a70f   ; imagen_eleccion: La imagen de la pantalla de eleccion a la VRAM
	ld hl,0d8e7h		;a712
	call fundido_entrada		;a715   ; fundido_entrada: Pone la musica de 9422, enciende la pantalla y lleva la paleta de trabajo hasta
	ld hl,01000h		;a718
	ld (0acd5h),hl		;a71b   ; 0xACD5 argumento de eleccion
	ld hl,00008h		;a71e
	ld (09420h),hl		;a721   ; 0x9420 pantalla puesta
	ld hl,00000h		;a724
	ld (0acc3h),hl		;a727   ; 0xACC3 variable de eleccion
	ld (0acc1h),hl		;a72a   ; 0xACC1 variable de eleccion
	ld (0acbfh),hl		;a72d   ; 0xACBF variable de eleccion
	ld (0acbdh),hl		;a730   ; 0xACBD variable de eleccion
	ld hl,00000h		;a733
	ld (0acc9h),hl		;a736   ; 0xACC9 variable de eleccion
	ld hl,(0acc9h)		;a739   ; 0xACC9 variable de eleccion
	push hl			;a73c
	ld de,(0acbdh)		;a73d   ; 0xACBD variable de eleccion
	ld hl,00000h		;a741
	call marco_pon		;a744   ; marco_pon: Pinta el recuadro L (de la tabla 8FBD) en la casilla E de la pantalla de eleccio
	ld de,(0acbdh)		;a747   ; 0xACBD variable de eleccion
	ld hl,00000h		;a74b
	call marco_borra		;a74e   ; marco_borra: Borra el recuadro L de la casilla E (HMMV con el byte 0x22)
	ld hl,00000h		;a751
	ld (0acc7h),hl		;a754   ; 0xACC7 variable de eleccion
L_A757:
	call direccion_nueva		;a757   ; direccion_nueva: La direccion pulsada (898C la de antes)
	ld de,00004h		;a75a
	call c_eq		;a75d   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A766		;a760
	jp L_A757		;a763
L_A766:
	call direccion_nueva		;a766   ; direccion_nueva: La direccion pulsada (898C la de antes)
	ld (0acc5h),hl		;a769   ; 0xACC5 variable de eleccion
	ld de,00004h		;a76c
	call c_ne		;a76f   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_A816		;a772
	ld de,(0acc5h)		;a775   ; 0xACC5 variable de eleccion
	ld hl,(0acc7h)		;a779   ; 0xACC7 variable de eleccion
	call c_eq		;a77c   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A785		;a77f
	jp L_A813		;a782
L_A785:
	ld hl,(0acc5h)		;a785   ; 0xACC5 variable de eleccion
	ld (0acc7h),hl		;a788   ; 0xACC7 variable de eleccion
	ld de,(0acc5h)		;a78b   ; 0xACC5 variable de eleccion
	ld hl,00003h		;a78f
	call c_eq		;a792   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A7B9		;a795
	ld hl,00001h		;a798
	ld de,(0acbdh)		;a79b   ; 0xACBD variable de eleccion
	add hl,de			;a79f
	ld (0acbdh),hl		;a7a0   ; 0xACBD variable de eleccion
	ld de,(0acbdh)		;a7a3   ; 0xACBD variable de eleccion
	ld hl,0000ah		;a7a7
	call c_eq		;a7aa   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A7B6		;a7ad
	ld hl,00000h		;a7b0
	ld (0acbdh),hl		;a7b3   ; 0xACBD variable de eleccion
L_A7B6:
	jp L_A7E7		;a7b6
L_A7B9:
	ld de,(0acc5h)		;a7b9   ; 0xACC5 variable de eleccion
	ld hl,00002h		;a7bd
	call c_eq		;a7c0   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A7E7		;a7c3
	ld hl,00001h		;a7c6
	ld de,(0acbdh)		;a7c9   ; 0xACBD variable de eleccion
	ex de,hl			;a7cd
	or a			;a7ce
	sbc hl,de		;a7cf
	ld (0acbdh),hl		;a7d1   ; 0xACBD variable de eleccion
	ld de,(0acbdh)		;a7d4   ; 0xACBD variable de eleccion
	ld hl,0ffffh		;a7d8   ; 0xFFFF variable de pagina0_pon
	call c_eq		;a7db   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A7E7		;a7de
	ld hl,00009h		;a7e1
	ld (0acbdh),hl		;a7e4   ; 0xACBD variable de eleccion
L_A7E7:
	ld hl,(0acc9h)		;a7e7   ; 0xACC9 variable de eleccion
	push hl			;a7ea
	ld de,(0acbfh)		;a7eb   ; 0xACBF variable de eleccion
	ld hl,00000h		;a7ef
	call marco_guarda		;a7f2   ; marco_guarda: Guarda lo que tapa el recuadro (HMMM al reves)
	ld hl,(0acbdh)		;a7f5   ; 0xACBD variable de eleccion
	ld (0acbfh),hl		;a7f8   ; 0xACBF variable de eleccion
	ld hl,(0acc9h)		;a7fb   ; 0xACC9 variable de eleccion
	push hl			;a7fe
	ld de,(0acbdh)		;a7ff   ; 0xACBD variable de eleccion
	ld hl,00000h		;a803
	call marco_pon		;a806   ; marco_pon: Pinta el recuadro L (de la tabla 8FBD) en la casilla E de la pantalla de eleccio
	ld de,(0acbdh)		;a809   ; 0xACBD variable de eleccion
	ld hl,00000h		;a80d
	call marco_borra		;a810   ; marco_borra: Borra el recuadro L de la casilla E (HMMV con el byte 0x22)
L_A813:
	jp L_A766		;a813
L_A816:
	ld hl,(0acc9h)		;a816   ; 0xACC9 variable de eleccion
	push hl			;a819
	ld de,(0acc1h)		;a81a   ; 0xACC1 variable de eleccion
	ld hl,00001h		;a81e
	call marco_pon		;a821   ; marco_pon: Pinta el recuadro L (de la tabla 8FBD) en la casilla E de la pantalla de eleccio
	ld de,(0acc1h)		;a824   ; 0xACC1 variable de eleccion
	ld hl,00001h		;a828
	call marco_borra		;a82b   ; marco_borra: Borra el recuadro L de la casilla E (HMMV con el byte 0x22)
L_A82E:
	call direccion_nueva		;a82e   ; direccion_nueva: La direccion pulsada (898C la de antes)
	ld de,00004h		;a831
	call c_eq		;a834   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A83D		;a837
	jp L_A82E		;a83a
L_A83D:
	ld hl,00000h		;a83d
	ld (0acc7h),hl		;a840   ; 0xACC7 variable de eleccion
L_A843:
	call direccion_nueva		;a843   ; direccion_nueva: La direccion pulsada (898C la de antes)
	ld (0acc5h),hl		;a846   ; 0xACC5 variable de eleccion
	ld de,00004h		;a849
	call c_ne		;a84c   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_A8F3		;a84f
	ld de,(0acc5h)		;a852   ; 0xACC5 variable de eleccion
	ld hl,(0acc7h)		;a856   ; 0xACC7 variable de eleccion
	call c_eq		;a859   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A862		;a85c
	jp L_A8F0		;a85f
L_A862:
	ld hl,(0acc5h)		;a862   ; 0xACC5 variable de eleccion
	ld (0acc7h),hl		;a865   ; 0xACC7 variable de eleccion
	ld de,(0acc5h)		;a868   ; 0xACC5 variable de eleccion
	ld hl,00003h		;a86c
	call c_eq		;a86f   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A896		;a872
	ld hl,00001h		;a875
	ld de,(0acc1h)		;a878   ; 0xACC1 variable de eleccion
	add hl,de			;a87c
	ld (0acc1h),hl		;a87d   ; 0xACC1 variable de eleccion
	ld de,(0acc1h)		;a880   ; 0xACC1 variable de eleccion
	ld hl,00006h		;a884
	call c_eq		;a887   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A893		;a88a
	ld hl,00000h		;a88d
	ld (0acc1h),hl		;a890   ; 0xACC1 variable de eleccion
L_A893:
	jp L_A8C4		;a893
L_A896:
	ld de,(0acc5h)		;a896   ; 0xACC5 variable de eleccion
	ld hl,00002h		;a89a
	call c_eq		;a89d   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A8C4		;a8a0
	ld hl,00001h		;a8a3
	ld de,(0acc1h)		;a8a6   ; 0xACC1 variable de eleccion
	ex de,hl			;a8aa
	or a			;a8ab
	sbc hl,de		;a8ac
	ld (0acc1h),hl		;a8ae   ; 0xACC1 variable de eleccion
	ld de,(0acc1h)		;a8b1   ; 0xACC1 variable de eleccion
	ld hl,0ffffh		;a8b5   ; 0xFFFF variable de pagina0_pon
	call c_eq		;a8b8   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A8C4		;a8bb
	ld hl,00005h		;a8be
	ld (0acc1h),hl		;a8c1   ; 0xACC1 variable de eleccion
L_A8C4:
	ld hl,(0acc9h)		;a8c4   ; 0xACC9 variable de eleccion
	push hl			;a8c7
	ld de,(0acc3h)		;a8c8   ; 0xACC3 variable de eleccion
	ld hl,00001h		;a8cc
	call marco_guarda		;a8cf   ; marco_guarda: Guarda lo que tapa el recuadro (HMMM al reves)
	ld hl,(0acc1h)		;a8d2   ; 0xACC1 variable de eleccion
	ld (0acc3h),hl		;a8d5   ; 0xACC3 variable de eleccion
	ld hl,(0acc9h)		;a8d8   ; 0xACC9 variable de eleccion
	push hl			;a8db
	ld de,(0acc1h)		;a8dc   ; 0xACC1 variable de eleccion
	ld hl,00001h		;a8e0
	call marco_pon		;a8e3   ; marco_pon: Pinta el recuadro L (de la tabla 8FBD) en la casilla E de la pantalla de eleccio
	ld de,(0acc1h)		;a8e6   ; 0xACC1 variable de eleccion
	ld hl,00001h		;a8ea
	call marco_borra		;a8ed   ; marco_borra: Borra el recuadro L de la casilla E (HMMV con el byte 0x22)
L_A8F0:
	jp L_A843		;a8f0
L_A8F3:
	ld hl,00000h		;a8f3
	ld (0accbh),hl		;a8f6   ; 0xACCB variable de eleccion
	jp L_A903		;a8f9
L_A8FC:
	ld hl,(0accbh)		;a8fc   ; 0xACCB variable de eleccion
	inc hl			;a8ff
	ld (0accbh),hl		;a900   ; 0xACCB variable de eleccion
L_A903:
	ld de,(0accbh)		;a903   ; la puntuacion: las 11 cifras a 0
	ld hl,0000bh		;a907
	call c_ugt		;a90a   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_A926		;a90d
	ld hl,00000h		;a910
	ld de,(09408h)		;a913   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;a917
	push de			;a918
	ld hl,(0accbh)		;a919   ; 0xACCB variable de eleccion
	add hl,hl			;a91c
	pop de			;a91d
	add hl,de			;a91e
	pop de			;a91f
	ld (hl),e			;a920
	inc hl			;a921
	ld (hl),d			;a922
	jp L_A8FC		;a923
L_A926:
	ld hl,0000bh		;a926   ; la ventana de la musica
	push hl			;a929
	ld hl,0000bh		;a92a
	push hl			;a92d
	ld de,0000ah		;a92e
	ld hl,00004h		;a931
	call ventana_marco		;a934   ; ventana_marco: Un recuadro
	ld hl,0000ah		;a937
	ld (0acd1h),hl		;a93a   ; 0xACD1 variable de eleccion
	ld hl,0000bh		;a93d
	ld (0accfh),hl		;a940   ; 0xACCF variable de eleccion
	ld hl,00000h		;a943
	ld (0accbh),hl		;a946   ; 0xACCB variable de eleccion
	jp L_A953		;a949
L_A94C:
	ld hl,(0accbh)		;a94c   ; 0xACCB variable de eleccion
	inc hl			;a94f
	ld (0accbh),hl		;a950   ; 0xACCB variable de eleccion
L_A953:
	ld de,(0accbh)		;a953   ; los 4 nombres
	ld hl,00004h		;a957
	call c_ugt		;a95a   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_A984		;a95d
	ld hl,(0accfh)		;a960   ; 0xACCF variable de eleccion
	push hl			;a963
	ld hl,(0acd1h)		;a964   ; 0xACD1 variable de eleccion
	inc hl			;a967
	ld (0acd1h),hl		;a968   ; 0xACD1 variable de eleccion
	push hl			;a96b
	ld hl,(0ac91h)		;a96c   ; 0xAC91 variable de eleccion
	push hl			;a96f
	ld hl,(0accbh)		;a970   ; 0xACCB variable de eleccion
	add hl,hl			;a973
	pop de			;a974
	add hl,de			;a975
	ld a,(hl)			;a976   ; HL = la palabra de (HL)
	inc hl			;a977
	ld h,(hl)			;a978
	ld l,a			;a979
	ld de,00007h		;a97a
	ex de,hl			;a97d
	call texto		;a97e   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	jp L_A94C		;a981
L_A984:
	ld hl,(0accfh)		;a984   ; el elegido, en otro color
	push hl			;a987
	ld hl,0000ch		;a988
	push hl			;a98b
	ld hl,(0ac91h)		;a98c   ; 0xAC91 variable de eleccion
	push hl			;a98f
	ld hl,00001h		;a990
	add hl,hl			;a993
	pop de			;a994
	add hl,de			;a995
	ld a,(hl)			;a996   ; HL = la palabra de (HL)
	inc hl			;a997
	ld h,(hl)			;a998
	ld l,a			;a999
	ld de,00002h		;a99a
	ex de,hl			;a99d
	call texto		;a99e   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,0000ch		;a9a1
	ld (0acd1h),hl		;a9a4   ; 0xACD1 variable de eleccion
	ld (0acd3h),hl		;a9a7   ; 0xACD3 variable de eleccion
L_A9AA:
	call tecla_alguna		;a9aa   ; espera a que se suelte todo
	ld de,00000h		;a9ad
	call c_ne		;a9b0   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_A9B9		;a9b3
	jp L_A9AA		;a9b6
L_A9B9:
	ld hl,00002h		;a9b9   ; suena TECHNOTRIS (cancion 2)
	ld (09422h),hl		;a9bc   ; 0x9422 cancion
	call musica_pon		;a9bf   ; musica_pon: Pone la cancion 9422 (0 = calla)
	ld hl,00001h		;a9c2
	ld (0acc3h),hl		;a9c5   ; 0xACC3 variable de eleccion
	ld (0acc7h),hl		;a9c8   ; 0xACC7 variable de eleccion
L_A9CB:
	call direccion_nueva_b		;a9cb   ; arriba y abajo cambian de cancion; espacio (4) acaba
	ld (0acc5h),hl		;a9ce   ; 0xACC5 variable de eleccion
	ld de,00004h		;a9d1
	call c_ne		;a9d4   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_AAB9		;a9d7
	call tecla_arriba_abajo		;a9da   ; tecla_arriba_abajo: L = 5 si el cursor arriba (fila 8 bit 5), 1 si el cursor abajo (bit 6), 0 si nin
	ld (0acd7h),hl		;a9dd   ; 0xACD7 variable de eleccion
	ld a,h			;a9e0
	or l			;a9e1
	jp z,L_A9EB		;a9e2
	ld hl,(0acd7h)		;a9e5   ; 0xACD7 variable de eleccion
	ld (0acc5h),hl		;a9e8   ; 0xACC5 variable de eleccion
L_A9EB:
	ld de,(0acc5h)		;a9eb   ; 0xACC5 variable de eleccion
	ld hl,(0acc7h)		;a9ef   ; 0xACC7 variable de eleccion
	call c_eq		;a9f2   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A9FB		;a9f5
	jp L_AAB6		;a9f8
L_A9FB:
	ld hl,(0acc5h)		;a9fb   ; 0xACC5 variable de eleccion
	ld (0acc7h),hl		;a9fe   ; 0xACC7 variable de eleccion
	ld de,(0acc5h)		;aa01   ; 0xACC5 variable de eleccion
	ld hl,00001h		;aa05
	call c_eq		;aa08   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_AA27		;aa0b
	ld hl,(0acd1h)		;aa0e   ; 0xACD1 variable de eleccion
	inc hl			;aa11
	ld (0acd1h),hl		;aa12   ; 0xACD1 variable de eleccion
	ld de,0000fh		;aa15
	call c_eq		;aa18   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_AA24		;aa1b
	ld hl,0000bh		;aa1e
	ld (0acd1h),hl		;aa21   ; 0xACD1 variable de eleccion
L_AA24:
	jp L_AA50		;aa24
L_AA27:
	ld de,(0acc5h)		;aa27   ; 0xACC5 variable de eleccion
	ld hl,00005h		;aa2b
	call c_eq		;aa2e   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_AA4D		;aa31
	ld hl,(0acd1h)		;aa34   ; 0xACD1 variable de eleccion
	dec hl			;aa37
	ld (0acd1h),hl		;aa38   ; 0xACD1 variable de eleccion
	ld de,0000ah		;aa3b
	call c_eq		;aa3e   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_AA4A		;aa41
	ld hl,0000eh		;aa44
	ld (0acd1h),hl		;aa47   ; 0xACD1 variable de eleccion
L_AA4A:
	jp L_AA50		;aa4a
L_AA4D:
	jp L_AAB6		;aa4d
L_AA50:
	ld hl,(0accfh)		;aa50   ; 0xACCF variable de eleccion
	push hl			;aa53
	ld hl,(0acd3h)		;aa54   ; 0xACD3 variable de eleccion
	push hl			;aa57
	ld hl,(0ac91h)		;aa58   ; 0xAC91 variable de eleccion
	push hl			;aa5b
	ld hl,(0acc3h)		;aa5c   ; 0xACC3 variable de eleccion
	add hl,hl			;aa5f
	pop de			;aa60
	add hl,de			;aa61
	ld a,(hl)			;aa62   ; HL = la palabra de (HL)
	inc hl			;aa63
	ld h,(hl)			;aa64
	ld l,a			;aa65
	ld de,00007h		;aa66
	ex de,hl			;aa69
	call texto		;aa6a   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0acd1h)		;aa6d   ; 0xACD1 variable de eleccion
	ld de,0000bh		;aa70
	or a			;aa73
	sbc hl,de		;aa74
	ld (0acc3h),hl		;aa76   ; 0xACC3 variable de eleccion
	ld hl,(0acd1h)		;aa79   ; 0xACD1 variable de eleccion
	ld (0acd3h),hl		;aa7c   ; 0xACD3 variable de eleccion
	ld hl,(0accfh)		;aa7f   ; 0xACCF variable de eleccion
	push hl			;aa82
	ld hl,(0acd1h)		;aa83   ; 0xACD1 variable de eleccion
	push hl			;aa86
	ld hl,(0ac91h)		;aa87   ; 0xAC91 variable de eleccion
	push hl			;aa8a
	ld hl,(0acc3h)		;aa8b   ; 0xACC3 variable de eleccion
	add hl,hl			;aa8e
	pop de			;aa8f
	add hl,de			;aa90
	ld a,(hl)			;aa91   ; HL = la palabra de (HL)
	inc hl			;aa92
	ld h,(hl)			;aa93
	ld l,a			;aa94
	ld de,00002h		;aa95
	ex de,hl			;aa98
	call texto		;aa99   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	call musica_para		;aa9c   ; la cancion elegida suena
	ld de,(0acc3h)		;aa9f   ; 0xACC3 variable de eleccion
	ld hl,00000h		;aaa3
	call c_ne		;aaa6   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_AAB6		;aaa9
	ld hl,(0acc3h)		;aaac   ; 0xACC3 variable de eleccion
	inc hl			;aaaf
	ld (09422h),hl		;aab0   ; 0x9422 cancion
	call musica_pon		;aab3   ; musica_pon: Pone la cancion 9422 (0 = calla)
L_AAB6:
	jp L_A9CB		;aab6
L_AAB9:
	ld hl,(0acc3h)		;aab9   ; la elegida (0 = SILENCE) queda en 9422
	ld a,h			;aabc
	or l			;aabd
	jp z,L_AACB		;aabe
	ld hl,(0acc3h)		;aac1   ; 0xACC3 variable de eleccion
	inc hl			;aac4
	ld (09422h),hl		;aac5   ; 0x9422 cancion
	jp L_AAD1		;aac8
L_AACB:
	ld hl,00000h		;aacb
	ld (09422h),hl		;aace   ; 0x9422 cancion
L_AAD1:
	ld hl,(0acbdh)		;aad1   ; vuelve ronda * 10 + fase
	push hl			;aad4
	ld de,(0acc1h)		;aad5   ; 0xACC1 variable de eleccion
	ld hl,0000ah		;aad9
	call c_mul32		;aadc   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;aadf   ; quita de la pila el argumento que se le paso
	add hl,de			;aae0
	ret			;aae1
prueba_sonido:		; Prueba de sonido escondida: la llama la presentacion si al encender habia una tecla pulsada (D3FA). Lista de 7 canciones (TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B, HIGH SCORE) con arriba y abajo; espacio sale
	ld de,00062h		;aae2
	ld hl,0007eh		;aae5
	ld bc,0004ah		;aae8
	call hmmm_01		;aaeb   ; hmmm_01: HMMM (0xD0) copia un rectangulo de VRAM a VRAM
	call musica_para		;aaee   ; musica_para: Orden 1 al motor (BC = 0) con la interrupcion
	ld hl,00001h		;aaf1
	ld (09422h),hl		;aaf4   ; 0x9422 cancion
	ld hl,0000bh		;aaf7
	push hl			;aafa
	ld hl,0000ah		;aafb
	push hl			;aafe
	ld de,0000ah		;aaff
	ld hl,00007h		;ab02
	call ventana_marco		;ab05   ; ventana_marco: Un recuadro
	call musica_pon		;ab08   ; musica_pon: Pone la cancion 9422 (0 = calla)
	ld hl,0000ah		;ab0b
	ld (0acdbh),hl		;ab0e   ; 0xACDB variable de prueba_sonido
	ld hl,0000bh		;ab11
	ld (0acd9h),hl		;ab14   ; 0xACD9 variable de prueba_sonido
	ld hl,00000h		;ab17
	ld (0ace1h),hl		;ab1a   ; 0xACE1 variable de prueba_sonido
	jp L_AB27		;ab1d
L_AB20:
	ld hl,(0ace1h)		;ab20   ; 0xACE1 variable de prueba_sonido
	inc hl			;ab23
	ld (0ace1h),hl		;ab24   ; 0xACE1 variable de prueba_sonido
L_AB27:
	ld de,(0ace1h)		;ab27   ; 0xACE1 variable de prueba_sonido
	ld hl,00007h		;ab2b
	call c_ugt		;ab2e   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_AB59		;ab31
	ld hl,(0acd9h)		;ab34   ; 0xACD9 variable de prueba_sonido
	push hl			;ab37
	ld de,(0acdbh)		;ab38   ; 0xACDB variable de prueba_sonido
	ld hl,(0ace1h)		;ab3c   ; 0xACE1 variable de prueba_sonido
	add hl,de			;ab3f
	push hl			;ab40
	ld hl,(0ace9h)		;ab41   ; 0xACE9 variable de prueba_sonido
	push hl			;ab44
	ld hl,(0ace1h)		;ab45   ; 0xACE1 variable de prueba_sonido
	add hl,hl			;ab48
	pop de			;ab49
	add hl,de			;ab4a
	ld a,(hl)			;ab4b   ; HL = la palabra de (HL)
	inc hl			;ab4c
	ld h,(hl)			;ab4d
	ld l,a			;ab4e
	ld de,0000fh		;ab4f
	ex de,hl			;ab52
	call texto		;ab53   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	jp L_AB20		;ab56
L_AB59:
	ld hl,(0acd9h)		;ab59   ; 0xACD9 variable de prueba_sonido
	push hl			;ab5c
	ld hl,(0acdbh)		;ab5d   ; 0xACDB variable de prueba_sonido
	push hl			;ab60
	ld hl,(0ace9h)		;ab61   ; 0xACE9 variable de prueba_sonido
	push hl			;ab64
	ld hl,00000h		;ab65
	add hl,hl			;ab68
	pop de			;ab69
	add hl,de			;ab6a
	ld a,(hl)			;ab6b   ; HL = la palabra de (HL)
	inc hl			;ab6c
	ld h,(hl)			;ab6d
	ld l,a			;ab6e
	ld de,00007h		;ab6f
	ex de,hl			;ab72
	call texto		;ab73   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,0000ah		;ab76
	ld (0acdbh),hl		;ab79   ; 0xACDB variable de prueba_sonido
	ld (0acdfh),hl		;ab7c   ; 0xACDF variable de prueba_sonido
L_AB7F:
	call tecla_alguna		;ab7f   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;ab82
	call c_ne		;ab85   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_AB8E		;ab88
	jp L_AB7F		;ab8b
L_AB8E:
	ld hl,00000h		;ab8e
	ld (0ace7h),hl		;ab91   ; 0xACE7 variable de prueba_sonido
	ld (0acddh),hl		;ab94   ; 0xACDD variable de prueba_sonido
L_AB97:
	call direccion_nueva_b		;ab97   ; direccion_nueva_b: Como direccion_nueva (898D) con la otra lista de teclas (8ADF)
	ld (0ace3h),hl		;ab9a   ; 0xACE3 variable de prueba_sonido
	ld de,00004h		;ab9d
	call c_ne		;aba0   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_AC78		;aba3
	call tecla_arriba_abajo		;aba6   ; tecla_arriba_abajo: L = 5 si el cursor arriba (fila 8 bit 5), 1 si el cursor abajo (bit 6), 0 si nin
	ld (0ace5h),hl		;aba9   ; 0xACE5 variable de prueba_sonido
	ld a,h			;abac
	or l			;abad
	jp z,L_ABB7		;abae
	ld hl,(0ace5h)		;abb1   ; 0xACE5 variable de prueba_sonido
	ld (0ace3h),hl		;abb4   ; 0xACE3 variable de prueba_sonido
L_ABB7:
	ld de,(0ace3h)		;abb7   ; 0xACE3 variable de prueba_sonido
	ld hl,(0acddh)		;abbb   ; 0xACDD variable de prueba_sonido
	call c_eq		;abbe   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_ABC7		;abc1
	jp L_AC75		;abc4
L_ABC7:
	ld hl,(0ace3h)		;abc7   ; 0xACE3 variable de prueba_sonido
	ld (0acddh),hl		;abca   ; 0xACDD variable de prueba_sonido
	ld de,(0ace3h)		;abcd   ; 0xACE3 variable de prueba_sonido
	ld hl,00001h		;abd1
	call c_eq		;abd4   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_ABF3		;abd7
	ld hl,(0acdbh)		;abda   ; 0xACDB variable de prueba_sonido
	inc hl			;abdd
	ld (0acdbh),hl		;abde   ; 0xACDB variable de prueba_sonido
	ld de,00011h		;abe1
	call c_eq		;abe4   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_ABF0		;abe7
	ld hl,0000ah		;abea
	ld (0acdbh),hl		;abed   ; 0xACDB variable de prueba_sonido
L_ABF0:
	jp L_AC1C		;abf0
L_ABF3:
	ld de,(0ace3h)		;abf3   ; 0xACE3 variable de prueba_sonido
	ld hl,00005h		;abf7
	call c_eq		;abfa   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_AC19		;abfd
	ld hl,(0acdbh)		;ac00   ; 0xACDB variable de prueba_sonido
	dec hl			;ac03
	ld (0acdbh),hl		;ac04   ; 0xACDB variable de prueba_sonido
	ld de,00009h		;ac07
	call c_eq		;ac0a   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_AC16		;ac0d
	ld hl,00010h		;ac10
	ld (0acdbh),hl		;ac13   ; 0xACDB variable de prueba_sonido
L_AC16:
	jp L_AC1C		;ac16
L_AC19:
	jp L_AC75		;ac19
L_AC1C:
	ld hl,(0acd9h)		;ac1c   ; 0xACD9 variable de prueba_sonido
	push hl			;ac1f
	ld hl,(0acdfh)		;ac20   ; 0xACDF variable de prueba_sonido
	push hl			;ac23
	ld hl,(0ace9h)		;ac24   ; 0xACE9 variable de prueba_sonido
	push hl			;ac27
	ld hl,(0ace7h)		;ac28   ; 0xACE7 variable de prueba_sonido
	add hl,hl			;ac2b
	pop de			;ac2c
	add hl,de			;ac2d
	ld a,(hl)			;ac2e   ; HL = la palabra de (HL)
	inc hl			;ac2f
	ld h,(hl)			;ac30
	ld l,a			;ac31
	ld de,0000fh		;ac32
	ex de,hl			;ac35
	call texto		;ac36   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0acdbh)		;ac39   ; 0xACDB variable de prueba_sonido
	ld de,0000ah		;ac3c
	or a			;ac3f
	sbc hl,de		;ac40
	ld (0ace7h),hl		;ac42   ; 0xACE7 variable de prueba_sonido
	ld hl,(0acdbh)		;ac45   ; 0xACDB variable de prueba_sonido
	ld (0acdfh),hl		;ac48   ; 0xACDF variable de prueba_sonido
	ld hl,(0acd9h)		;ac4b   ; 0xACD9 variable de prueba_sonido
	push hl			;ac4e
	ld hl,(0acdbh)		;ac4f   ; 0xACDB variable de prueba_sonido
	push hl			;ac52
	ld hl,(0ace9h)		;ac53   ; 0xACE9 variable de prueba_sonido
	push hl			;ac56
	ld hl,(0ace7h)		;ac57   ; 0xACE7 variable de prueba_sonido
	add hl,hl			;ac5a
	pop de			;ac5b
	add hl,de			;ac5c
	ld a,(hl)			;ac5d   ; HL = la palabra de (HL)
	inc hl			;ac5e
	ld h,(hl)			;ac5f
	ld l,a			;ac60
	ld de,00007h		;ac61
	ex de,hl			;ac64
	call texto		;ac65   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	call musica_para		;ac68   ; musica_para: Orden 1 al motor (BC = 0) con la interrupcion
	ld hl,(0ace7h)		;ac6b   ; 0xACE7 variable de prueba_sonido
	inc hl			;ac6e
	ld (09422h),hl		;ac6f   ; 0x9422 cancion
	call musica_pon		;ac72   ; musica_pon: Pone la cancion 9422 (0 = calla)
L_AC75:
	jp L_AB97		;ac75
L_AC78:
	call musica_para		;ac78   ; musica_para: Orden 1 al motor (BC = 0) con la interrupcion
	ld hl,00062h		;ac7b
	ld de,0007eh		;ac7e
	ld bc,0004ah		;ac81
	call hmmm		;ac84   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	ld hl,00001h		;ac87
	ld (09422h),hl		;ac8a   ; 0x9422 cancion
	call musica_pon		;ac8d   ; musica_pon: Pone la cancion 9422 (0 = calla)
	ret			;ac90

; ----------------------------------------------------------------------
; DATOS musica_nombres: Los nombres de las canciones: AC91 la lista de la
;   eleccion (SILENCE, TECHNOTRIS, KARINKA, TROIKA) y ACEB la de la prueba de
;   sonido (TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B, HIGH SCORE), y las
;   variables de las dos pantallas
;   0xac91..0xad2e  (157 bytes)
DATA_musica_nombres:
	defb 093h,0ach,09bh,0ach,0a3h,0ach,0aeh,0ach,0b6h,0ach,053h,049h,04ch,045h,04eh,043h	; ac91  ..........SILENC
	defb 045h,000h,054h,045h,043h,048h,04eh,04fh,054h,052h,049h,053h,000h,04bh,041h,052h	; aca1  E.TECHNOTRIS.KAR
	defb 049h,04eh,04bh,041h,000h,054h,052h,04fh,049h,04bh,041h,000h,000h,000h,000h,000h	; acb1  INKA.TROIKA.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ebh,0ach,0f9h,0ach,0ffh,0ach,00ah,0adh	; ace1  ................
	defb 012h,0adh,019h,0adh,01eh,0adh,023h,0adh,054h,049h,054h,04ch,045h,000h,054h,045h	; acf1  ......#.TITLE.TE
	defb 043h,048h,04eh,04fh,054h,052h,049h,053h,000h,04bh,041h,052h,049h,04eh,04bh,041h	; ad01  CHNOTRIS.KARINKA
	defb 000h,054h,052h,04fh,049h,04bh,041h,000h,052h,045h,02eh,041h,000h,052h,045h,02eh	; ad11  .TROIKA.RE.A.RE.
	defb 042h,000h,048h,049h,047h,048h,020h,053h,043h,04fh,052h,045h,000h	; ad21  B.HIGH SCORE.

; ======================================================================
; CODIGO 0xad2e..0xb16f  (1089 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La tabla de records =====
; ----------------------------------------------------------------------
records:		; La tabla de records (10): si la puntuacion entra (cifra a cifra con las 11 de cada record), la mete en su puesto corriendo las de debajo y pide el nombre (B170); luego la pinta. Con HL = DE = 0 solo la ensena
	ex de,hl			;ad2e
	ld (0b5f8h),hl		;ad2f   ; 0xB5F8 ronda (records)
	ld (0b5f6h),de		;ad32   ; 0xB5F6 fase (records)
	call fundido_salida		;ad36   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	ld hl,00000h		;ad39
	ld (0b704h),hl		;ad3c   ; 0xB704 puesto (records)
	jp L_AD49		;ad3f
L_AD42:
	ld hl,(0b704h)		;ad42   ; 0xB704 puesto (records)
	inc hl			;ad45
	ld (0b704h),hl		;ad46   ; 0xB704 puesto (records)
L_AD49:
	ld de,(0b704h)		;ad49   ; busca el puesto: cada record
	ld hl,0000ah		;ad4d
	call c_ugt		;ad50   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,records_pinta		;ad53   ; records_pinta: Pinta la tabla
	ld hl,00000h		;ad56
	ld (0b710h),hl		;ad59   ; 0xB710 puesto nuevo (records)
	ld hl,00000h		;ad5c
	ld (0b706h),hl		;ad5f   ; 0xB706 cifra o puesto (records)
	jp L_AD6C		;ad62
L_AD65:
	ld hl,(0b706h)		;ad65   ; 0xB706 cifra o puesto (records)
	inc hl			;ad68
	ld (0b706h),hl		;ad69   ; 0xB706 cifra o puesto (records)
L_AD6C:
	ld de,(0b706h)		;ad6c   ; cifra a cifra, de la mas alta
	ld hl,0000ah		;ad70
	call c_ugt		;ad73   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_ADEE		;ad76
	ld hl,(09408h)		;ad79   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;ad7c
	ld hl,(0b706h)		;ad7d   ; 0xB706 cifra o puesto (records)
	add hl,hl			;ad80
	pop de			;ad81
	add hl,de			;ad82
	ld a,(hl)			;ad83   ; HL = la palabra de (HL)
	inc hl			;ad84
	ld h,(hl)			;ad85
	ld l,a			;ad86
	push hl			;ad87
	ld hl,(0b5fah)		;ad88   ; 0xB5FA puntero a las cifras de los records
	push hl			;ad8b
	ld de,(0b704h)		;ad8c   ; 0xB704 puesto (records)
	ld hl,0000bh		;ad90
	call c_mul32		;ad93   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0b706h)		;ad96   ; 0xB706 cifra o puesto (records)
	add hl,de			;ad9a
	add hl,hl			;ad9b
	pop de			;ad9c
	add hl,de			;ad9d
	ld a,(hl)			;ad9e   ; HL = la palabra de (HL)
	inc hl			;ad9f
	ld h,(hl)			;ada0
	ld l,a			;ada1
	pop de			;ada2
	call c_ult		;ada3   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_ADB2		;ada6
	ld hl,00001h		;ada9
	ld (0b710h),hl		;adac   ; 0xB710 puesto nuevo (records)
	jp L_ADEE		;adaf
L_ADB2:
	ld hl,(09408h)		;adb2   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;adb5
	ld hl,(0b706h)		;adb6   ; 0xB706 cifra o puesto (records)
	add hl,hl			;adb9
	pop de			;adba
	add hl,de			;adbb
	ld a,(hl)			;adbc   ; HL = la palabra de (HL)
	inc hl			;adbd
	ld h,(hl)			;adbe
	ld l,a			;adbf
	push hl			;adc0
	ld hl,(0b5fah)		;adc1   ; 0xB5FA puntero a las cifras de los records
	push hl			;adc4
	ld de,(0b704h)		;adc5   ; 0xB704 puesto (records)
	ld hl,0000bh		;adc9
	call c_mul32		;adcc   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0b706h)		;adcf   ; 0xB706 cifra o puesto (records)
	add hl,de			;add3
	add hl,hl			;add4
	pop de			;add5
	add hl,de			;add6
	ld a,(hl)			;add7   ; HL = la palabra de (HL)
	inc hl			;add8
	ld h,(hl)			;add9
	ld l,a			;adda
	pop de			;addb
	call c_ugt		;addc   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_ADEB		;addf
	ld hl,00014h		;ade2
	ld (0b710h),hl		;ade5   ; 0xB710 puesto nuevo (records)
	jp L_ADEE		;ade8
L_ADEB:
	jp L_AD65		;adeb
L_ADEE:
	ld de,(0b710h)		;adee   ; no entra en ninguno: solo ensenarla
	ld hl,00002h		;adf2
	call c_ugt		;adf5   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_AF6A		;adf8
	ld hl,00008h		;adfb
	ld (0b706h),hl		;adfe   ; 0xB706 cifra o puesto (records)
	jp L_AE0B		;ae01
L_AE04:
	ld hl,(0b706h)		;ae04   ; 0xB706 cifra o puesto (records)
	dec hl			;ae07
	ld (0b706h),hl		;ae08   ; 0xB706 cifra o puesto (records)
L_AE0B:
	ld hl,(0b706h)		;ae0b   ; corre hacia abajo los de debajo: nombre, ronda, fase y cifras
	inc hl			;ae0e
	push hl			;ae0f
	ld hl,(0b704h)		;ae10   ; 0xB704 puesto (records)
	inc hl			;ae13
	pop de			;ae14
	call c_ule		;ae15   ; c_ule: HL = 1 si HL <= DE (sin signo), 0 si no
	jp c,L_AED4		;ae18
	ld hl,(0b57ch)		;ae1b   ; 0xB57C puntero a la tabla de nombres
	push hl			;ae1e
	ld hl,(0b706h)		;ae1f   ; 0xB706 cifra o puesto (records)
	inc hl			;ae22
	add hl,hl			;ae23
	pop de			;ae24
	add hl,de			;ae25
	ld a,(hl)			;ae26   ; HL = la palabra de (HL)
	inc hl			;ae27
	ld h,(hl)			;ae28
	ld l,a			;ae29
	push hl			;ae2a
	ld hl,(0b57ch)		;ae2b   ; 0xB57C puntero a la tabla de nombres
	push hl			;ae2e
	ld hl,(0b706h)		;ae2f   ; 0xB706 cifra o puesto (records)
	add hl,hl			;ae32
	pop de			;ae33
	add hl,de			;ae34
	ld a,(hl)			;ae35   ; HL = la palabra de (HL)
	inc hl			;ae36
	ld h,(hl)			;ae37
	ld l,a			;ae38
	pop de			;ae39
	call c_strcpy		;ae3a   ; c_strcpy: strcpy(HL, DE)
	ld hl,(0b6eeh)		;ae3d   ; 0xB6EE puntero a las fases de los records
	push hl			;ae40
	ld hl,(0b706h)		;ae41   ; 0xB706 cifra o puesto (records)
	add hl,hl			;ae44
	pop de			;ae45
	add hl,de			;ae46
	ld a,(hl)			;ae47   ; HL = la palabra de (HL)
	inc hl			;ae48
	ld h,(hl)			;ae49
	ld l,a			;ae4a
	ld de,(0b6eeh)		;ae4b   ; 0xB6EE puntero a las fases de los records
	push hl			;ae4f
	push de			;ae50
	ld hl,(0b706h)		;ae51   ; 0xB706 cifra o puesto (records)
	inc hl			;ae54
	add hl,hl			;ae55
	pop de			;ae56
	add hl,de			;ae57
	pop de			;ae58
	ld (hl),e			;ae59
	inc hl			;ae5a
	ld (hl),d			;ae5b
	ld hl,(0b6d8h)		;ae5c   ; 0xB6D8 puntero a las rondas de los records
	push hl			;ae5f
	ld hl,(0b706h)		;ae60   ; 0xB706 cifra o puesto (records)
	add hl,hl			;ae63
	pop de			;ae64
	add hl,de			;ae65
	ld a,(hl)			;ae66   ; HL = la palabra de (HL)
	inc hl			;ae67
	ld h,(hl)			;ae68
	ld l,a			;ae69
	ld de,(0b6d8h)		;ae6a   ; 0xB6D8 puntero a las rondas de los records
	push hl			;ae6e
	push de			;ae6f
	ld hl,(0b706h)		;ae70   ; 0xB706 cifra o puesto (records)
	inc hl			;ae73
	add hl,hl			;ae74
	pop de			;ae75
	add hl,de			;ae76
	pop de			;ae77
	ld (hl),e			;ae78
	inc hl			;ae79
	ld (hl),d			;ae7a
	ld hl,00000h		;ae7b
	ld (0b708h),hl		;ae7e   ; 0xB708 variable de records
	jp L_AE8B		;ae81
L_AE84:
	ld hl,(0b708h)		;ae84   ; 0xB708 variable de records
	inc hl			;ae87
	ld (0b708h),hl		;ae88   ; 0xB708 variable de records
L_AE8B:
	ld de,(0b708h)		;ae8b   ; 0xB708 variable de records
	ld hl,0000ah		;ae8f
	call c_ugt		;ae92   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_AED1		;ae95
	ld hl,(0b5fah)		;ae98   ; 0xB5FA puntero a las cifras de los records
	push hl			;ae9b
	ld de,(0b706h)		;ae9c   ; 0xB706 cifra o puesto (records)
	ld hl,0000bh		;aea0
	call c_mul32		;aea3   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0b708h)		;aea6   ; 0xB708 variable de records
	add hl,de			;aeaa
	add hl,hl			;aeab
	pop de			;aeac
	add hl,de			;aead
	ld a,(hl)			;aeae   ; HL = la palabra de (HL)
	inc hl			;aeaf
	ld h,(hl)			;aeb0
	ld l,a			;aeb1
	ld de,(0b5fah)		;aeb2   ; 0xB5FA puntero a las cifras de los records
	push hl			;aeb6
	push de			;aeb7
	ld hl,(0b706h)		;aeb8   ; 0xB706 cifra o puesto (records)
	inc hl			;aebb
	ld de,0000bh		;aebc
	call c_mul32		;aebf   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0b708h)		;aec2   ; 0xB708 variable de records
	add hl,de			;aec6
	add hl,hl			;aec7
	pop de			;aec8
	add hl,de			;aec9
	pop de			;aeca
	ld (hl),e			;aecb
	inc hl			;aecc
	ld (hl),d			;aecd
	jp L_AE84		;aece
L_AED1:
	jp L_AE04		;aed1
L_AED4:
	ld hl,00000h		;aed4
	ld (0b706h),hl		;aed7   ; 0xB706 cifra o puesto (records)
	jp L_AEE4		;aeda
L_AEDD:
	ld hl,(0b706h)		;aedd   ; 0xB706 cifra o puesto (records)
	inc hl			;aee0
	ld (0b706h),hl		;aee1   ; 0xB706 cifra o puesto (records)
L_AEE4:
	ld de,(0b706h)		;aee4   ; 0xB706 cifra o puesto (records)
	ld hl,0000ah		;aee8
	call c_ugt		;aeeb   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_AF1E		;aeee
	ld hl,(09408h)		;aef1   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;aef4
	ld hl,(0b706h)		;aef5   ; 0xB706 cifra o puesto (records)
	add hl,hl			;aef8
	pop de			;aef9
	add hl,de			;aefa
	ld a,(hl)			;aefb   ; HL = la palabra de (HL)
	inc hl			;aefc
	ld h,(hl)			;aefd
	ld l,a			;aefe
	ld de,(0b5fah)		;aeff   ; 0xB5FA puntero a las cifras de los records
	push hl			;af03
	push de			;af04
	ld de,(0b704h)		;af05   ; 0xB704 puesto (records)
	ld hl,0000bh		;af09
	call c_mul32		;af0c   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0b706h)		;af0f   ; 0xB706 cifra o puesto (records)
	add hl,de			;af13
	add hl,hl			;af14
	pop de			;af15
	add hl,de			;af16
	pop de			;af17
	ld (hl),e			;af18
	inc hl			;af19
	ld (hl),d			;af1a
	jp L_AEDD		;af1b
L_AF1E:
	ld hl,(0b5f8h)		;af1e   ; 0xB5F8 ronda (records)
	ld de,(0b6d8h)		;af21   ; 0xB6D8 puntero a las rondas de los records
	push hl			;af25
	push de			;af26
	ld hl,(0b704h)		;af27   ; 0xB704 puesto (records)
	add hl,hl			;af2a
	pop de			;af2b
	add hl,de			;af2c
	pop de			;af2d
	ld (hl),e			;af2e
	inc hl			;af2f
	ld (hl),d			;af30
	ld hl,(0b5f6h)		;af31   ; 0xB5F6 fase (records)
	ld de,(0b6eeh)		;af34   ; 0xB6EE puntero a las fases de los records
	push hl			;af38
	push de			;af39
	ld hl,(0b704h)		;af3a   ; 0xB704 puesto (records)
	add hl,hl			;af3d
	pop de			;af3e
	add hl,de			;af3f
	pop de			;af40
	ld (hl),e			;af41
	inc hl			;af42
	ld (hl),d			;af43
	ld hl,(0b704h)		;af44   ; 0xB704 puesto (records)
	ld (0b710h),hl		;af47   ; 0xB710 puesto nuevo (records)
	ld hl,(0b57ch)		;af4a   ; 0xB57C puntero a la tabla de nombres
	push hl			;af4d
	ld hl,(0b710h)		;af4e   ; 0xB710 puesto nuevo (records)
	add hl,hl			;af51
	pop de			;af52
	add hl,de			;af53
	ld a,(hl)			;af54   ; HL = la palabra de (HL)
	inc hl			;af55
	ld h,(hl)			;af56
	ld l,a			;af57
	push hl			;af58
	ld hl,00000h		;af59
	ld a,l			;af5c
	pop hl			;af5d
	ld (hl),a			;af5e
	inc hl			;af5f
	push hl			;af60
	ld hl,00000h		;af61
	ld a,l			;af64
	pop hl			;af65
	ld (hl),a			;af66
	jp records_pinta		;af67   ; records_pinta: Pinta la tabla
L_AF6A:
	jp L_AD42		;af6a
records_pinta:		; Pinta la tabla: "HIGH SCORE", "RANK NAME R S SCORE" y los 10 puestos con nombre, ronda (R), fase (S) y puntos
	ld a,011h		;af6d
	call borra_pagina0		;af6f   ; borra_pagina0: HMMV de toda la pagina 0 con el byte A (512 x 212 = 0x200 x 0xD4)
	ld hl,00001h		;af72
	push hl			;af75
	ld hl,00002h		;af76
	push hl			;af79
	ld de,0001eh		;af7a
	ld hl,00010h		;af7d
	call ventana_marco		;af80   ; ventana_marco: Un recuadro
	ld hl,00007h		;af83
	ld (09422h),hl		;af86   ; 0x9422 cancion
	ld hl,00003h		;af89
	ld (0b70eh),hl		;af8c   ; 0xB70E variable de records_pinta
	ld hl,0000ah		;af8f
	push hl			;af92
	ld hl,(0b70eh)		;af93   ; 0xB70E variable de records_pinta
	push hl			;af96
	ld hl,0b720h		;af97
	ld de,00004h		;af9a
	ex de,hl			;af9d
	call texto		;af9e   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,00002h		;afa1
	ld de,(0b70eh)		;afa4   ; 0xB70E variable de records_pinta
	add hl,de			;afa8
	ld (0b70eh),hl		;afa9   ; 0xB70E variable de records_pinta
	ld hl,00001h		;afac
	push hl			;afaf
	ld hl,(0b70eh)		;afb0   ; 0xB70E variable de records_pinta
	push hl			;afb3
	ld hl,0b72bh		;afb4
	ld de,00007h		;afb7
	ex de,hl			;afba
	call texto		;afbb   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0b70eh)		;afbe   ; 0xB70E variable de records_pinta
	inc hl			;afc1
	ld (0b70eh),hl		;afc2   ; 0xB70E variable de records_pinta
	ld hl,00000h		;afc5
	ld (0b704h),hl		;afc8   ; 0xB704 puesto (records)
	jp L_AFD5		;afcb
L_AFCE:
	ld hl,(0b704h)		;afce   ; 0xB704 puesto (records)
	inc hl			;afd1
	ld (0b704h),hl		;afd2   ; 0xB704 puesto (records)
L_AFD5:
	ld de,(0b704h)		;afd5   ; 0xB704 puesto (records)
	ld hl,0000ah		;afd9
	call c_ugt		;afdc   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,records_fin		;afdf   ; records_fin: La musica de los records y, si hay puesto nuevo, el nombre (B170)
	ld hl,(0b704h)		;afe2   ; 0xB704 puesto (records)
	inc hl			;afe5
	push hl			;afe6
	ld de,(0b712h)		;afe7   ; 0xB712 variable de records_pinta
	ld hl,00000h		;afeb
	call numero_texto		;afee   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0b710h)		;aff1   ; 0xB710 puesto nuevo (records)
	ld hl,(0b704h)		;aff5   ; 0xB704 puesto (records)
	call c_eq		;aff8   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B007		;affb
	ld hl,00002h		;affe
	ld (0b71eh),hl		;b001   ; 0xB71E variable de records_pinta
	jp L_B00D		;b004
L_B007:
	ld hl,00007h		;b007
	ld (0b71eh),hl		;b00a   ; 0xB71E variable de records_pinta
L_B00D:
	ld hl,00001h		;b00d
	push hl			;b010
	ld hl,(0b70eh)		;b011   ; 0xB70E variable de records_pinta
	push hl			;b014
	ld hl,(0b712h)		;b015   ; 0xB712 variable de records_pinta
	inc hl			;b018
	inc hl			;b019
	inc hl			;b01a
	ld de,(0b71eh)		;b01b   ; 0xB71E variable de records_pinta
	ex de,hl			;b01f
	call texto		;b020   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,00006h		;b023
	push hl			;b026
	ld hl,(0b70eh)		;b027   ; 0xB70E variable de records_pinta
	push hl			;b02a
	ld hl,(0b57ch)		;b02b   ; 0xB57C puntero a la tabla de nombres
	push hl			;b02e
	ld hl,(0b704h)		;b02f   ; 0xB704 puesto (records)
	add hl,hl			;b032
	pop de			;b033
	add hl,de			;b034
	ld a,(hl)			;b035   ; HL = la palabra de (HL)
	inc hl			;b036
	ld h,(hl)			;b037
	ld l,a			;b038
	ld de,00007h		;b039
	ex de,hl			;b03c
	call texto		;b03d   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0b6d8h)		;b040   ; 0xB6D8 puntero a las rondas de los records
	push hl			;b043
	ld hl,(0b704h)		;b044   ; 0xB704 puesto (records)
	add hl,hl			;b047
	pop de			;b048
	add hl,de			;b049
	ld a,(hl)			;b04a   ; HL = la palabra de (HL)
	inc hl			;b04b
	ld h,(hl)			;b04c
	ld l,a			;b04d
	push hl			;b04e
	ld de,(0b712h)		;b04f   ; 0xB712 variable de records_pinta
	ld hl,00002h		;b053
	call numero_texto		;b056   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,00011h		;b059
	push hl			;b05c
	ld hl,(0b70eh)		;b05d   ; 0xB70E variable de records_pinta
	push hl			;b060
	ld de,(0b712h)		;b061   ; 0xB712 variable de records_pinta
	ld hl,(0b71eh)		;b065   ; 0xB71E variable de records_pinta
	call texto		;b068   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0b6eeh)		;b06b   ; 0xB6EE puntero a las fases de los records
	push hl			;b06e
	ld hl,(0b704h)		;b06f   ; 0xB704 puesto (records)
	add hl,hl			;b072
	pop de			;b073
	add hl,de			;b074
	ld a,(hl)			;b075   ; HL = la palabra de (HL)
	inc hl			;b076
	ld h,(hl)			;b077
	ld l,a			;b078
	push hl			;b079
	ld de,(0b712h)		;b07a   ; 0xB712 variable de records_pinta
	ld hl,00002h		;b07e
	call numero_texto		;b081   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,00014h		;b084
	push hl			;b087
	ld hl,(0b70eh)		;b088   ; 0xB70E variable de records_pinta
	push hl			;b08b
	ld de,(0b712h)		;b08c   ; 0xB712 variable de records_pinta
	ld hl,(0b71eh)		;b090   ; 0xB71E variable de records_pinta
	call texto		;b093   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,00000h		;b096
	ld (0b706h),hl		;b099   ; 0xB706 cifra o puesto (records)
	jp L_B0A6		;b09c
L_B09F:
	ld hl,(0b706h)		;b09f   ; 0xB706 cifra o puesto (records)
	inc hl			;b0a2
	ld (0b706h),hl		;b0a3   ; 0xB706 cifra o puesto (records)
L_B0A6:
	ld de,(0b706h)		;b0a6   ; 0xB706 cifra o puesto (records)
	ld hl,0000ah		;b0aa
	call c_ugt		;b0ad   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_B0E0		;b0b0
	ld hl,(0b5fah)		;b0b3   ; 0xB5FA puntero a las cifras de los records
	push hl			;b0b6
	ld de,(0b704h)		;b0b7   ; 0xB704 puesto (records)
	ld hl,0000bh		;b0bb
	call c_mul32		;b0be   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0b706h)		;b0c1   ; 0xB706 cifra o puesto (records)
	add hl,de			;b0c5
	add hl,hl			;b0c6
	pop de			;b0c7
	add hl,de			;b0c8
	ld a,(hl)			;b0c9   ; HL = la palabra de (HL)
	inc hl			;b0ca
	ld h,(hl)			;b0cb
	ld l,a			;b0cc
	ld de,(09408h)		;b0cd   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;b0d1
	push de			;b0d2
	ld hl,(0b706h)		;b0d3   ; 0xB706 cifra o puesto (records)
	add hl,hl			;b0d6
	pop de			;b0d7
	add hl,de			;b0d8
	pop de			;b0d9
	ld (hl),e			;b0da
	inc hl			;b0db
	ld (hl),d			;b0dc
	jp L_B09F		;b0dd
L_B0E0:
	ld de,00017h		;b0e0
	ld hl,00008h		;b0e3
	call c_mul32		;b0e6   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;b0e9
	ld de,(0b70eh)		;b0ea   ; 0xB70E variable de records_pinta
	ld hl,0000ah		;b0ee
	call c_mul32		;b0f1   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0b71eh)		;b0f4   ; 0xB71E variable de records_pinta
	ex de,hl			;b0f8
	call puntos_pinta		;b0f9   ; puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ld hl,(0b70eh)		;b0fc   ; 0xB70E variable de records_pinta
	inc hl			;b0ff
	ld (0b70eh),hl		;b100   ; 0xB70E variable de records_pinta
	jp L_AFCE		;b103
records_fin:		; La musica de los records y, si hay puesto nuevo, el nombre (B170); despues "GAME OVER" hasta que acabe la musica o se pulse algo
	ld de,00000h		;b106
	ld hl,00000h		;b109
	ld b,000h		;b10c
	ld c,0d4h		;b10e
	call hmmm_01		;b110   ; hmmm_01: HMMM (0xD0) copia un rectangulo de VRAM a VRAM
	ld hl,09bbfh		;b113
	call fundido_entrada		;b116   ; fundido_entrada: Pone la musica de 9422, enciende la pantalla y lleva la paleta de trabajo hasta
	ld de,(0b710h)		;b119   ; 0xB710 puesto nuevo (records)
	ld hl,0000ah		;b11d
	call c_ugt		;b120   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_B13C		;b123
	ld hl,(0b57ch)		;b126   ; 0xB57C puntero a la tabla de nombres
	push hl			;b129
	ld hl,(0b710h)		;b12a   ; 0xB710 puesto nuevo (records)
	add hl,hl			;b12d
	pop de			;b12e
	add hl,de			;b12f
	ld a,(hl)			;b130   ; HL = la palabra de (HL)
	inc hl			;b131
	ld h,(hl)			;b132
	ld l,a			;b133
	ld de,(0b710h)		;b134   ; 0xB710 puesto nuevo (records)
	ex de,hl			;b138
	call nombre_pide		;b139   ; nombre_pide: Pide el nombre (9 letras) para el record DE
L_B13C:
	ld hl,00006h		;b13c
	push hl			;b13f
	ld hl,00010h		;b140
	push hl			;b143
	ld hl,0b749h		;b144
	ld de,00002h		;b147
	ex de,hl			;b14a
	call texto		;b14b   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
L_B14E:
	call musica_estado		;b14e   ; musica_estado: Pregunta al motor (orden 8)
	ld de,00012h		;b151
	ex de,hl			;b154
	call c_ugt		;b155   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_B16E		;b158
	ld hl,00001h		;b15b
	call tecla_alguna		;b15e   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;b161
	call c_ne		;b164   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_B16B		;b167
	ret			;b16a
L_B16B:
	jp L_B14E		;b16b
L_B16E:
	ret			;b16e

; ----------------------------------------------------------------------
; DATOS records_hueco: Un byte sin uso
;   0xb16f..0xb170  (1 bytes)
DATA_records_hueco:
	defb 0ebh	; b16f

; ======================================================================
; CODIGO 0xb170..0xb344  (468 bytes)
; ======================================================================


nombre_pide:		; Pide el nombre (9 letras) para el record DE: una ventana con el abecedario (B759: A-Z . ! # $ espacio), las direcciones mueven la eleccion y el espacio pone la letra
	ld (0b753h),hl		;b170   ; 0xB753 argumento de nombre_pide
	ld (0b755h),de		;b173   ; 0xB755 argumento de nombre_pide
	ld hl,00000h		;b177
	ld de,(0b755h)		;b17a   ; 0xB755 argumento de nombre_pide
	ld a,l			;b17e
	ld (de),a			;b17f
	ld hl,00006h		;b180
	ld (0b782h),hl		;b183   ; 0xB782 argumento de nombre_pide
	ld hl,00002h		;b186
	ld (0b78ah),hl		;b189   ; 0xB78A argumento de nombre_pide
	ld de,(0b753h)		;b18c   ; 0xB753 argumento de nombre_pide
	ld hl,00006h		;b190
	add hl,de			;b193
	ld (0b784h),hl		;b194   ; 0xB784 variable de nombre_pide
	ld hl,00009h		;b197
	push hl			;b19a
	ld hl,00011h		;b19b
	push hl			;b19e
	ld de,0000fh		;b19f
	ld hl,00002h		;b1a2
	call ventana_marco		;b1a5   ; ventana_marco: Un recuadro
	ld hl,00000h		;b1a8
	ld (0b794h),hl		;b1ab   ; 0xB794 variable de nombre_pide
	jp L_B1B8		;b1ae
L_B1B1:
	ld hl,(0b794h)		;b1b1   ; 0xB794 variable de nombre_pide
	inc hl			;b1b4
	ld (0b794h),hl		;b1b5   ; 0xB794 variable de nombre_pide
L_B1B8:
	ld de,(0b794h)		;b1b8   ; 0xB794 variable de nombre_pide
	ld hl,00002h		;b1bc
	call c_ugt		;b1bf   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_B223		;b1c2
	ld hl,00000h		;b1c5
	ld (0b792h),hl		;b1c8   ; 0xB792 variable de nombre_pide
	jp L_B1D5		;b1cb
L_B1CE:
	ld hl,(0b792h)		;b1ce   ; 0xB792 variable de nombre_pide
	inc hl			;b1d1
	ld (0b792h),hl		;b1d2   ; 0xB792 variable de nombre_pide
L_B1D5:
	ld de,(0b792h)		;b1d5   ; 0xB792 variable de nombre_pide
	ld hl,0000fh		;b1d9
	call c_ugt		;b1dc   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_B220		;b1df
	ld hl,(0b796h)		;b1e2   ; 0xB796 variable de nombre_pide
	push hl			;b1e5
	ld de,(0b757h)		;b1e6   ; 0xB757 variable de nombre_letra, nombre_pide
	ld hl,(0b792h)		;b1ea   ; 0xB792 variable de nombre_pide
	add hl,de			;b1ed
	push hl			;b1ee
	ld de,(0b794h)		;b1ef   ; 0xB794 variable de nombre_pide
	ld hl,0000fh		;b1f3
	call c_mul32		;b1f6   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;b1f9   ; quita de la pila el argumento que se le paso
	add hl,de			;b1fa
	ld l,(hl)			;b1fb
	ld h,000h		;b1fc
	ld a,l			;b1fe
	pop hl			;b1ff
	ld (hl),a			;b200
	ld de,(0b792h)		;b201   ; 0xB792 variable de nombre_pide
	ld hl,00009h		;b205
	add hl,de			;b208
	push hl			;b209
	ld de,(0b794h)		;b20a   ; 0xB794 variable de nombre_pide
	ld hl,00011h		;b20e
	add hl,de			;b211
	push hl			;b212
	ld de,(0b796h)		;b213   ; 0xB796 variable de nombre_pide
	ld hl,00007h		;b217
	call texto		;b21a   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	jp L_B1CE		;b21d
L_B220:
	jp L_B1B1		;b220
L_B223:
	ld hl,00000h		;b223
	ld (0b78eh),hl		;b226   ; 0xB78E variable de nombre_letra, nombre_pide
	ld hl,00000h		;b229
	ld (0b790h),hl		;b22c   ; 0xB790 variable de nombre_letra, nombre_pide
	ld hl,00000h		;b22f
	ld (0b78ch),hl		;b232   ; 0xB78C variable de nombre_pide
	ld hl,00000h		;b235
	ld (0b778h),hl		;b238   ; 0xB778 variable de nombre_pide
	jp L_B245		;b23b
L_B23E:
	ld hl,(0b778h)		;b23e   ; 0xB778 variable de nombre_pide
	inc hl			;b241
	ld (0b778h),hl		;b242   ; 0xB778 variable de nombre_pide
L_B245:
	ld de,(0b778h)		;b245   ; 0xB778 variable de nombre_pide
	ld hl,00009h		;b249
	call c_ugt		;b24c   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_B475		;b24f
L_B252:
	call direccion_nueva_b		;b252   ; direccion_nueva_b: Como direccion_nueva (898D) con la otra lista de teclas (8ADF)
	ld de,00004h		;b255
	call c_eq		;b258   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B261		;b25b
	jp L_B252		;b25e
L_B261:
	ld hl,00000h		;b261
	ld (0b77eh),hl		;b264   ; 0xB77E variable de nombre_pide
L_B267:
	ld hl,00001h		;b267
	ld a,h			;b26a
	or l			;b26b
	jp z,L_B410		;b26c
	ld de,(0b782h)		;b26f   ; 0xB782 argumento de nombre_pide
	ld hl,00008h		;b273
	call c_mul32		;b276   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;b279
	call c_mul32		;b27c   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;b27f
	ld de,(0b784h)		;b280   ; 0xB784 variable de nombre_pide
	ld hl,0000ah		;b284
	call c_mul32		;b287   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;b28a   ; quita de la pila el argumento que se le paso
	add hl,de			;b28b
	ld (0b786h),hl		;b28c   ; 0xB786 variable de nombre_pide
	ld de,(0b78eh)		;b28f   ; 0xB78E variable de nombre_letra, nombre_pide
	ld hl,00009h		;b293
	add hl,de			;b296
	ld de,00008h		;b297
	call c_mul32		;b29a   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;b29d
	call c_mul32		;b2a0   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;b2a3
	ld de,(0b790h)		;b2a4   ; 0xB790 variable de nombre_letra, nombre_pide
	ld hl,00011h		;b2a8
	add hl,de			;b2ab
	ld de,0000ah		;b2ac
	call c_mul32		;b2af   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;b2b2   ; quita de la pila el argumento que se le paso
	add hl,de			;b2b3
	ld (0b788h),hl		;b2b4   ; 0xB788 variable de nombre_pide
	call direccion_nueva_b		;b2b7   ; direccion_nueva_b: Como direccion_nueva (898D) con la otra lista de teclas (8ADF)
	ld (0b77ch),hl		;b2ba   ; 0xB77C variable de nombre_pide
	ld de,(0b77ch)		;b2bd   ; 0xB77C variable de nombre_pide
	ld hl,00004h		;b2c1
	call c_eq		;b2c4   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B36D		;b2c7
	ld de,(0b78ch)		;b2ca   ; 0xB78C variable de nombre_pide
	ld hl,0001ch		;b2ce
	call c_eq		;b2d1   ; c_eq: HL = 1 si HL == DE, 0 si no
	push hl			;b2d4
	ld de,(0b782h)		;b2d5   ; 0xB782 argumento de nombre_pide
	ld hl,00006h		;b2d9
	call c_ne		;b2dc   ; c_ne: HL = 1 si HL != DE, 0 si no
	pop de			;b2df   ; quita de la pila el argumento que se le paso
	call c_and		;b2e0   ; c_and: HL = HL & DE
	ld a,h			;b2e3
	or l			;b2e4
	jp z,L_B347		;b2e5
	ld hl,0b79ah		;b2e8
	push hl			;b2eb
	ld de,(0b786h)		;b2ec   ; 0xB786 variable de nombre_pide
	ld hl,00007h		;b2f0
	call letra_pinta		;b2f3   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(0b782h)		;b2f6   ; 0xB782 argumento de nombre_pide
	dec hl			;b2f9
	ld (0b782h),hl		;b2fa   ; 0xB782 argumento de nombre_pide
	ld hl,(0b778h)		;b2fd   ; 0xB778 variable de nombre_pide
	dec hl			;b300
	ld (0b778h),hl		;b301   ; 0xB778 variable de nombre_pide
	ld de,(0b782h)		;b304   ; 0xB782 argumento de nombre_pide
	ld hl,00008h		;b308
	call c_mul32		;b30b   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;b30e
	call c_mul32		;b311   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;b314
	ld de,(0b784h)		;b315   ; 0xB784 variable de nombre_pide
	ld hl,0000ah		;b319
	call c_mul32		;b31c   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;b31f   ; quita de la pila el argumento que se le paso
	add hl,de			;b320
	ld (0b786h),hl		;b321   ; 0xB786 variable de nombre_pide
	ld hl,0b79ch		;b324
	push hl			;b327
	ld de,(0b786h)		;b328   ; 0xB786 variable de nombre_pide
	ld hl,00007h		;b32c
	call letra_pinta		;b32f   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
L_B332:
	call direccion_nueva_b		;b332   ; direccion_nueva_b: Como direccion_nueva (898D) con la otra lista de teclas (8ADF)
	ld de,00004h		;b335
	call c_eq		;b338   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B341		;b33b
	jp L_B332		;b33e
L_B341:
	jp L_B40D		;b341

; ----------------------------------------------------------------------
; DATOS salto_muerto: `jp B36D` detras de otro salto: el compilador de C lo
;   deja (un break tras un salto) y nadie lo ejecuta
;   0xb344..0xb347  (3 bytes)
DATA_salto_muerto:
	defb 0c3h,06dh,0b3h	; b344

; ======================================================================
; CODIGO 0xb347..0xb367  (32 bytes)
; ======================================================================


L_B347:
	ld de,(0b78ch)		;b347   ; 0xB78C variable de nombre_pide
	ld hl,0001dh		;b34b
	call c_eq		;b34e   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B357		;b351
	jp L_B475		;b354
L_B357:
	ld de,(0b78ch)		;b357   ; 0xB78C variable de nombre_pide
	ld hl,0001ch		;b35b
	call c_ne		;b35e   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_B36A		;b361
	jp L_B410		;b364

; ----------------------------------------------------------------------
; DATOS salto_muerto2: `jp B36D` detras de otro salto: tampoco se ejecuta
;   0xb367..0xb36a  (3 bytes)
DATA_salto_muerto2:
	defb 0c3h,06dh,0b3h	; b367

; ======================================================================
; CODIGO 0xb36a..0xb490  (294 bytes)
; ======================================================================


L_B36A:
	jp L_B40D		;b36a
L_B36D:
	ld de,(0b757h)		;b36d   ; 0xB757 variable de nombre_letra, nombre_pide
	ld hl,(0b78ch)		;b371   ; 0xB78C variable de nombre_pide
	add hl,de			;b374
	push hl			;b375
	ld de,(0b788h)		;b376   ; 0xB788 variable de nombre_pide
	ld hl,00002h		;b37a
	call letra_pinta		;b37d   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(0b780h)		;b380   ; 0xB780 variable de nombre_pide
	inc hl			;b383
	ld (0b780h),hl		;b384   ; 0xB780 variable de nombre_pide
	ld de,(0b780h)		;b387   ; 0xB780 variable de nombre_pide
	ld hl,002bch		;b38b
	call c_eq		;b38e   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B39A		;b391
	ld hl,00000h		;b394
	ld (0b780h),hl		;b397   ; 0xB780 variable de nombre_pide
L_B39A:
	ld de,(0b77ch)		;b39a   ; 0xB77C variable de nombre_pide
	ld hl,00000h		;b39e
	call c_eq		;b3a1   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B3B6		;b3a4
	ld hl,00000h		;b3a7
	ld (0b77ah),hl		;b3aa   ; 0xB77A variable de nombre_pide
	ld hl,00000h		;b3ad
	ld (0b77eh),hl		;b3b0   ; 0xB77E variable de nombre_pide
	jp L_B40D		;b3b3
L_B3B6:
	ld de,(0b77ch)		;b3b6   ; 0xB77C variable de nombre_pide
	ld hl,(0b77ah)		;b3ba   ; 0xB77A variable de nombre_pide
	call c_eq		;b3bd   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B3EA		;b3c0
	ld hl,(0b77eh)		;b3c3   ; 0xB77E variable de nombre_pide
	inc hl			;b3c6
	ld (0b77eh),hl		;b3c7   ; 0xB77E variable de nombre_pide
	ld de,(0b77eh)		;b3ca   ; 0xB77E variable de nombre_pide
	ld hl,00320h		;b3ce
	call c_eq		;b3d1   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B3EA		;b3d4
	ld de,(0b77ch)		;b3d7   ; 0xB77C variable de nombre_pide
	ld hl,(0b78ch)		;b3db   ; 0xB78C variable de nombre_pide
	call nombre_letra		;b3de   ; nombre_letra: Pinta la letra elegida y mueve el cursor de la ventana del abecedario
	ld (0b78ch),hl		;b3e1   ; 0xB78C variable de nombre_pide
	ld hl,002a8h		;b3e4
	ld (0b77eh),hl		;b3e7   ; 0xB77E variable de nombre_pide
L_B3EA:
	ld de,(0b77ch)		;b3ea   ; 0xB77C variable de nombre_pide
	ld hl,(0b77ah)		;b3ee   ; 0xB77A variable de nombre_pide
	call c_eq		;b3f1   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B3FA		;b3f4
	jp L_B40D		;b3f7
L_B3FA:
	ld hl,(0b77ch)		;b3fa   ; 0xB77C variable de nombre_pide
	ld (0b77ah),hl		;b3fd   ; 0xB77A variable de nombre_pide
	ld de,(0b77ch)		;b400   ; 0xB77C variable de nombre_pide
	ld hl,(0b78ch)		;b404   ; 0xB78C variable de nombre_pide
	call nombre_letra		;b407   ; nombre_letra: Pinta la letra elegida y mueve el cursor de la ventana del abecedario
	ld (0b78ch),hl		;b40a   ; 0xB78C variable de nombre_pide
L_B40D:
	jp L_B267		;b40d
L_B410:
	ld de,(0b78ch)		;b410   ; 0xB78C variable de nombre_pide
	ld hl,0001bh		;b414
	call c_eq		;b417   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B423		;b41a
	ld hl,0001eh		;b41d
	ld (0b78ch),hl		;b420   ; 0xB78C variable de nombre_pide
L_B423:
	ld de,(0b757h)		;b423   ; 0xB757 variable de nombre_letra, nombre_pide
	ld hl,(0b78ch)		;b427   ; 0xB78C variable de nombre_pide
	add hl,de			;b42a
	push hl			;b42b
	ld de,(0b786h)		;b42c   ; 0xB786 variable de nombre_pide
	ld hl,00002h		;b430
	call letra_pinta		;b433   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(0b57ch)		;b436   ; 0xB57C puntero a la tabla de nombres
	push hl			;b439
	ld hl,(0b753h)		;b43a   ; 0xB753 argumento de nombre_pide
	add hl,hl			;b43d
	pop de			;b43e
	add hl,de			;b43f
	ld a,(hl)			;b440   ; HL = la palabra de (HL)
	inc hl			;b441
	ld h,(hl)			;b442
	ld l,a			;b443
	ld de,(0b778h)		;b444   ; 0xB778 variable de nombre_pide
	add hl,de			;b448
	push hl			;b449
	ld de,(0b757h)		;b44a   ; 0xB757 variable de nombre_letra, nombre_pide
	ld hl,(0b78ch)		;b44e   ; 0xB78C variable de nombre_pide
	add hl,de			;b451
	ld l,(hl)			;b452
	ld h,000h		;b453
	ld a,l			;b455
	pop hl			;b456
	ld (hl),a			;b457
	ld de,(0b78ch)		;b458   ; 0xB78C variable de nombre_pide
	ld hl,0001eh		;b45c
	call c_eq		;b45f   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B46B		;b462
	ld hl,0001bh		;b465
	ld (0b78ch),hl		;b468   ; 0xB78C variable de nombre_pide
L_B46B:
	ld hl,(0b782h)		;b46b   ; 0xB782 argumento de nombre_pide
	inc hl			;b46e
	ld (0b782h),hl		;b46f   ; 0xB782 argumento de nombre_pide
	jp L_B23E		;b472
L_B475:
	ld hl,(0b57ch)		;b475   ; 0xB57C puntero a la tabla de nombres
	push hl			;b478
	ld hl,(0b753h)		;b479   ; 0xB753 argumento de nombre_pide
	add hl,hl			;b47c
	pop de			;b47d
	add hl,de			;b47e
	ld a,(hl)			;b47f   ; HL = la palabra de (HL)
	inc hl			;b480
	ld h,(hl)			;b481
	ld l,a			;b482
	ld de,(0b778h)		;b483   ; 0xB778 variable de nombre_pide
	add hl,de			;b487
	push hl			;b488
	ld hl,00000h		;b489
	ld a,l			;b48c
	pop hl			;b48d
	ld (hl),a			;b48e
	ret			;b48f

; ----------------------------------------------------------------------
; DATOS byte_muerto: Un `ex de,hl` detras del ret de la funcion: no se ejecuta
;   0xb490..0xb491  (1 bytes)
DATA_byte_muerto:
	defb 0ebh	; b490

; ======================================================================
; CODIGO 0xb491..0xb57c  (235 bytes)
; ======================================================================


nombre_letra:		; Pinta la letra elegida y mueve el cursor de la ventana del abecedario
	ld (0b7a0h),hl		;b491   ; 0xB7A0 argumento de nombre_letra
	ld (0b79eh),de		;b494   ; 0xB79E argumento de nombre_letra
	ld de,(0b78eh)		;b498   ; 0xB78E variable de nombre_letra, nombre_pide
	ld hl,00009h		;b49c
	add hl,de			;b49f
	ld de,00008h		;b4a0
	call c_mul32		;b4a3   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;b4a6
	call c_mul32		;b4a9   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;b4ac
	ld de,(0b790h)		;b4ad   ; 0xB790 variable de nombre_letra, nombre_pide
	ld hl,00011h		;b4b1
	add hl,de			;b4b4
	ld de,0000ah		;b4b5
	call c_mul32		;b4b8   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;b4bb   ; quita de la pila el argumento que se le paso
	add hl,de			;b4bc
	ld (0b7a4h),hl		;b4bd   ; 0xB7A4 variable de nombre_letra
	ld de,(0b79eh)		;b4c0   ; 0xB79E argumento de nombre_letra
	ld hl,00003h		;b4c4
	call c_eq		;b4c7   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B4E7		;b4ca
	ld hl,(0b78eh)		;b4cd   ; 0xB78E variable de nombre_letra, nombre_pide
	inc hl			;b4d0
	ld (0b78eh),hl		;b4d1   ; 0xB78E variable de nombre_letra, nombre_pide
	ld de,(0b78eh)		;b4d4   ; 0xB78E variable de nombre_letra, nombre_pide
	ld hl,0000fh		;b4d8
	call c_eq		;b4db   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B4E7		;b4de
	ld hl,00000h		;b4e1
	ld (0b78eh),hl		;b4e4   ; 0xB78E variable de nombre_letra, nombre_pide
L_B4E7:
	ld de,(0b79eh)		;b4e7   ; 0xB79E argumento de nombre_letra
	ld hl,00002h		;b4eb
	call c_eq		;b4ee   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B50E		;b4f1
	ld hl,(0b78eh)		;b4f4   ; 0xB78E variable de nombre_letra, nombre_pide
	dec hl			;b4f7
	ld (0b78eh),hl		;b4f8   ; 0xB78E variable de nombre_letra, nombre_pide
	ld de,(0b78eh)		;b4fb   ; 0xB78E variable de nombre_letra, nombre_pide
	ld hl,0ffffh		;b4ff   ; 0xFFFF variable de pagina0_pon
	call c_eq		;b502   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_B50E		;b505
	ld hl,0000eh		;b508
	ld (0b78eh),hl		;b50b   ; 0xB78E variable de nombre_letra, nombre_pide
L_B50E:
	ld de,(0b79eh)		;b50e   ; 0xB79E argumento de nombre_letra
	ld hl,00001h		;b512
	call c_eq		;b515   ; c_eq: HL = 1 si HL == DE, 0 si no
	push hl			;b518
	ld de,(0b79eh)		;b519   ; 0xB79E argumento de nombre_letra
	ld hl,00005h		;b51d
	call c_eq		;b520   ; c_eq: HL = 1 si HL == DE, 0 si no
	pop de			;b523   ; quita de la pila el argumento que se le paso
	call c_or		;b524   ; c_or: HL = HL | DE
	ld a,h			;b527
	or l			;b528
	jp z,L_B545		;b529
	ld hl,(0b790h)		;b52c   ; 0xB790 variable de nombre_letra, nombre_pide
	ld a,h			;b52f
	or l			;b530
	jp z,L_B53E		;b531
	ld hl,(0b790h)		;b534   ; 0xB790 variable de nombre_letra, nombre_pide
	dec hl			;b537
	ld (0b790h),hl		;b538   ; 0xB790 variable de nombre_letra, nombre_pide
	jp L_B545		;b53b
L_B53E:
	ld hl,(0b790h)		;b53e   ; 0xB790 variable de nombre_letra, nombre_pide
	inc hl			;b541
	ld (0b790h),hl		;b542   ; 0xB790 variable de nombre_letra, nombre_pide
L_B545:
	ld hl,(0b78eh)		;b545   ; 0xB78E variable de nombre_letra, nombre_pide
	push hl			;b548
	ld de,(0b790h)		;b549   ; 0xB790 variable de nombre_letra, nombre_pide
	ld hl,0000fh		;b54d
	call c_mul32		;b550   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;b553   ; quita de la pila el argumento que se le paso
	add hl,de			;b554
	ld (0b7a2h),hl		;b555   ; 0xB7A2 variable de nombre_letra
	ld de,(0b7a0h)		;b558   ; 0xB7A0 argumento de nombre_letra
	ld hl,(0b7a2h)		;b55c   ; 0xB7A2 variable de nombre_letra
	call c_ne		;b55f   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_B578		;b562
	ld de,(0b757h)		;b565   ; 0xB757 variable de nombre_letra, nombre_pide
	ld hl,(0b7a0h)		;b569   ; 0xB7A0 argumento de nombre_letra
	add hl,de			;b56c
	push hl			;b56d
	ld de,(0b7a4h)		;b56e   ; 0xB7A4 variable de nombre_letra
	ld hl,00007h		;b572
	call letra_pinta		;b575   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
L_B578:
	ld hl,(0b7a2h)		;b578   ; 0xB7A2 variable de nombre_letra
	ret			;b57b

; ----------------------------------------------------------------------
; DATOS records_nombres: Los nombres de los records: B57C la tabla de 10
;   punteros y los nombres por defecto (HASEGAWA, RICHARD, EVGENI, TATYANA,
;   BORIS, GREGOR, VLADIMIR, SVETLANA, STEPAN, MIKHAIL)
;   0xb57c..0xb5fa  (126 bytes)
DATA_records_nombres:
	defb 07eh,0b5h,092h,0b5h,09ch,0b5h,0a6h,0b5h,0b0h,0b5h,0bah,0b5h,0c4h,0b5h,0ceh,0b5h	; b57c  ~...............
	defb 0d8h,0b5h,0e2h,0b5h,0ech,0b5h,048h,041h,053h,045h,047h,041h,057h,041h,020h,000h	; b58c  ......HASEGAWA .
	defb 052h,049h,043h,048h,041h,052h,044h,020h,020h,000h,045h,056h,047h,045h,04eh,049h	; b59c  RICHARD  .EVGENI
	defb 020h,020h,020h,000h,054h,041h,054h,059h,041h,04eh,041h,020h,020h,000h,042h,04fh	; b5ac     .TATYANA  .BO
	defb 052h,049h,053h,020h,020h,020h,020h,000h,047h,052h,045h,047h,04fh,052h,020h,020h	; b5bc  RIS    .GREGOR
	defb 020h,000h,056h,04ch,041h,044h,049h,04dh,049h,052h,020h,000h,053h,056h,045h,054h	; b5cc   .VLADIMIR .SVET
	defb 04ch,041h,04eh,041h,020h,000h,053h,054h,045h,050h,041h,04eh,020h,020h,020h,000h	; b5dc  LANA .STEPAN   .
	defb 04dh,049h,04bh,048h,041h,049h,04ch,020h,020h,000h,000h,000h,000h,000h	; b5ec  MIKHAIL  .....

; ----------------------------------------------------------------------
; DATOS records_puntos: Las puntuaciones de los records: B5FA el puntero y 10
;   de 11 cifras (la mas alta primero): 100000, 90000, 80000 ... 10000
;   0xb5fa..0xb6d8  (222 bytes)
DATA_records_puntos:
	defb 0fch,0b5h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h	; b5fa  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b60a  ................
	defb 000h,000h,000h,000h,009h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b61a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h	; b62a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b63a  ................
	defb 007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b64a  ................
	defb 000h,000h,000h,000h,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b65a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,000h,000h,000h	; b66a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b67a  ................
	defb 000h,000h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b68a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,000h,000h,000h,000h,000h,000h,000h	; b69a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,000h	; b6aa  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6ba  ................
	defb 000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6ca  ..............

; ----------------------------------------------------------------------
; DATOS records_ronda_fase: B6D8 el puntero y las rondas (1 en todos) y B6EE
;   el puntero y las fases (9 a 0) de los records
;   0xb6d8..0xb71e  (70 bytes)
DATA_records_ronda_fase:
	defb 0dah,0b6h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h	; b6d8  ................
	defb 001h,000h,001h,000h,001h,000h,0f0h,0b6h,009h,000h,008h,000h,007h,000h,006h,000h	; b6e8  ................
	defb 005h,000h,004h,000h,003h,000h,002h,000h,001h,000h,000h,000h,000h,000h,000h,000h	; b6f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,0b7h,000h,000h,000h,000h	; b708  ................
	defb 000h,000h,000h,000h,000h,000h	; b718

; ----------------------------------------------------------------------
; DATOS records_textos: Textos: "HIGH SCORE", "RANK NAME       R  S    SCORE",
;   "GAME OVER", el abecedario del nombre (B759) y las variables del nombre
;   0xb71e..0xb7a6  (136 bytes)
DATA_records_textos:
	defb 000h,000h,048h,049h,047h,048h,020h,053h,043h,04fh,052h,045h,000h,052h,041h,04eh	; b71e  ..HIGH SCORE.RAN
	defb 04bh,020h,04eh,041h,04dh,045h,020h,020h,020h,020h,020h,020h,020h,052h,020h,020h	; b72e  K NAME       R
	defb 053h,020h,020h,020h,020h,053h,043h,04fh,052h,045h,000h,047h,041h,04dh,045h,020h	; b73e  S    SCORE.GAME
	defb 04fh,056h,045h,052h,000h,000h,000h,000h,000h,059h,0b7h,041h,042h,043h,044h,045h	; b74e  OVER.....Y.ABCDE
	defb 046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h,051h,052h,053h,054h,055h	; b75e  FGHIJKLMNOPQRSTU
	defb 056h,057h,058h,059h,05ah,02eh,021h,023h,024h,020h,000h,000h,000h,000h,000h,000h	; b76e  VWXYZ.!#$ ......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b77e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,098h,0b7h,020h,000h,020h,000h,020h,000h	; b78e  .......... . . .
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b79e  ........

; ----------------------------------------------------------------------
; DATOS basura_por_ronda: Filas de basura al empezar cada ronda (0-5): 0, 3,
;   6, 8, 10, 12 (y 14, 15, 16, 17 sin uso)
;   0xb7a6..0xb7ba  (20 bytes)
DATA_basura_por_ronda:
	defb 000h,000h,003h,000h,006h,000h,008h,000h,00ah,000h,00ch,000h,00eh,000h,00fh,000h	; b7a6  ................
	defb 010h,000h,011h,000h	; b7b6

; ----------------------------------------------------------------------
; DATOS espera_por_fase: Espera por fila de cada fase (0-9), en el reloj que
;   sube 9 por cuadro: 1000, 900, 800, 700, 600, 500, 400, 300, 200, 150 (de
;   111 a 17 cuadros por fila)
;   0xb7ba..0xb7ce  (20 bytes)
DATA_espera_por_fase:
	defb 0e8h,003h,084h,003h,020h,003h,0bch,002h,058h,002h,0f4h,001h,090h,001h,02ch,001h	; b7ba  .... ...X.....,.
	defb 0c8h,000h,096h,000h	; b7ca

; ----------------------------------------------------------------------
; DATOS lineas_por_fase: Lineas para pasar cada fase: 25 en las 10
;   0xb7ce..0xb7e2  (20 bytes)
DATA_lineas_por_fase:
	defb 019h,000h,019h,000h,019h,000h,019h,000h,019h,000h,019h,000h,019h,000h,019h,000h	; b7ce  ................
	defb 019h,000h,019h,000h	; b7de

; ----------------------------------------------------------------------
; DATOS piezas_dibujos: Las piezas en rejillas de 4 x 4 (16 bytes, 1 =
;   cuadro): O, I (2 giros), S (2), Z (2), L, J, T (4 cada una). 19 dibujos
;   distintos
;   0xb7e2..0xb912  (304 bytes)
DATA_piezas_dibujos:
	defb 000h,000h,000h,000h,000h,001h,001h,000h,000h,001h,001h,000h,000h,000h,000h,000h	; b7e2  ................
	defb 000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h	; b7f2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,000h,000h,000h,000h	; b802  ................
	defb 000h,000h,000h,000h,000h,000h,001h,001h,000h,001h,001h,000h,000h,000h,000h,000h	; b812  ................
	defb 000h,000h,001h,000h,000h,000h,001h,001h,000h,000h,000h,001h,000h,000h,000h,000h	; b822  ................
	defb 000h,000h,000h,000h,000h,001h,001h,000h,000h,000h,001h,001h,000h,000h,000h,000h	; b832  ................
	defb 000h,000h,000h,001h,000h,000h,001h,001h,000h,000h,001h,000h,000h,000h,000h,000h	; b842  ................
	defb 000h,000h,000h,000h,000h,000h,001h,000h,001h,001h,001h,000h,000h,000h,000h,000h	; b852  ................
	defb 000h,000h,000h,000h,001h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h	; b862  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h,001h,000h,000h,000h	; b872  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,001h,000h	; b882  ................
	defb 000h,000h,000h,000h,001h,000h,000h,000h,001h,001h,001h,000h,000h,000h,000h,000h	; b892  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,001h,001h,000h,000h	; b8a2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h,000h,000h,001h,000h	; b8b2  ................
	defb 000h,000h,000h,000h,000h,001h,001h,000h,000h,001h,000h,000h,000h,001h,000h,000h	; b8c2  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,001h,000h,000h,001h,000h,000h	; b8d2  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,001h,001h,001h,000h,000h,000h,000h,000h	; b8e2  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,001h,001h,000h,000h,000h,001h,000h,000h	; b8f2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h,000h,001h,000h,000h	; b902  ................

; ----------------------------------------------------------------------
; DATOS piezas_tabla: Los 28 punteros a los dibujos: pieza * 4 + giro. Orden:
;   O, I, S, Z, L, J, T
;   0xb912..0xb94a  (56 bytes)
DATA_piezas_tabla:
	defb 0e2h,0b7h,0e2h,0b7h,0e2h,0b7h,0e2h,0b7h,0f2h,0b7h,002h,0b8h,0f2h,0b7h,002h,0b8h	; b912  ................
	defb 012h,0b8h,022h,0b8h,012h,0b8h,022h,0b8h,032h,0b8h,042h,0b8h,032h,0b8h,042h,0b8h	; b922  .."...".2.B.2.B.
	defb 052h,0b8h,062h,0b8h,072h,0b8h,082h,0b8h,092h,0b8h,0a2h,0b8h,0b2h,0b8h,0c2h,0b8h	; b932  R.b.r...........
	defb 0d2h,0b8h,0e2h,0b8h,0f2h,0b8h,002h,0b9h	; b942  ........

; ----------------------------------------------------------------------
; DATOS guion_demo0: El guion de demostracion de la ronda 0 (500 bytes): "00"
;   ronda y fase, "N", y la partida grabada (cifras = pieza y giro; L, R, T,
;   D, +, S); acaba en X. La partida que se juegue en la ronda 0 lo reescribe
;   0xb94a..0xbb3e  (500 bytes)
DATA_guion_demo0:
	defb 030h,030h,04eh,035h,030h,04ch,04ch,044h,034h,031h,054h,054h,054h,052h,052h,052h	; b94a  00N50LLD41TTTRRR
	defb 052h,044h,032h,030h,052h,044h,032h,033h,04ch,04ch,02bh,04ch,04ch,02bh,052h,052h	; b95a  RD20RD23LL+LL+RR
	defb 052h,052h,052h,052h,044h,030h,032h,02bh,02bh,02bh,04ch,04ch,044h,036h,031h,054h	; b96a  RRRRD02+++LLD61T
	defb 054h,054h,044h,036h,033h,054h,04ch,04ch,04ch,044h,036h,033h,054h,054h,054h,052h	; b97a  TTD63TLLLD63TTTR
	defb 052h,052h,052h,052h,044h,034h,033h,052h,044h,031h,033h,054h,04ch,04ch,04ch,04ch	; b98a  RRRRD43RD13TLLLL
	defb 044h,030h,030h,04ch,044h,033h,030h,054h,052h,044h,033h,033h,052h,052h,052h,044h	; b99a  D00LD30TRD33RRRD
	defb 032h,033h,04ch,04ch,04ch,04ch,044h,034h,033h,054h,052h,044h,033h,033h,054h,052h	; b9aa  23LLLLD43TRD33TR
	defb 052h,044h,032h,032h,054h,04ch,04ch,04ch,044h,035h,031h,052h,052h,052h,052h,052h	; b9ba  RD22TLLLD51RRRRR
	defb 02bh,044h,032h,031h,04ch,04ch,044h,035h,032h,054h,052h,044h,031h,032h,04ch,04ch	; b9ca  +D21LLD52TRD12LL
	defb 04ch,04ch,02bh,044h,030h,030h,052h,052h,052h,044h,035h,030h,052h,052h,052h,052h	; b9da  LL+D00RRRD50RRRR
	defb 044h,034h,033h,054h,054h,054h,052h,044h,032h,030h,054h,052h,052h,044h,036h,030h	; b9ea  D43TTTRD20TRRD60
	defb 04ch,04ch,04ch,044h,034h,031h,052h,052h,052h,052h,052h,044h,032h,030h,04ch,04ch	; b9fa  LLLD41RRRRRD20LL
	defb 044h,034h,030h,054h,054h,054h,04ch,04ch,04ch,044h,030h,030h,052h,044h,031h,030h	; ba0a  D40TTTLLLD00RD10
	defb 04ch,04ch,04ch,04ch,044h,031h,032h,052h,052h,052h,052h,052h,044h,035h,033h,054h	; ba1a  LLLLD12RRRRRD53T
	defb 04ch,04ch,052h,044h,030h,033h,04ch,044h,036h,031h,054h,054h,054h,04ch,04ch,044h	; ba2a  LLRD03LD61TTTLLD
	defb 032h,030h,054h,04ch,04ch,044h,030h,030h,052h,052h,04ch,044h,031h,031h,054h,04ch	; ba3a  20TLLD00RRLD11TL
	defb 04ch,04ch,044h,030h,033h,052h,052h,052h,044h,033h,030h,054h,04ch,04ch,04ch,044h	; ba4a  LLD03RRRD30TLLLD
	defb 034h,033h,052h,044h,036h,031h,054h,054h,054h,02bh,044h,034h,032h,052h,052h,052h	; ba5a  43RD61TTT+D42RRR
	defb 044h,035h,032h,054h,054h,052h,052h,052h,044h,036h,032h,054h,054h,04ch,04ch,04ch	; ba6a  D52TTRRRD62TTLLL
	defb 044h,033h,032h,052h,052h,044h,035h,032h,044h,033h,030h,054h,04ch,04ch,04ch,044h	; ba7a  D32RRD52D30TLLLD
	defb 032h,033h,052h,052h,052h,044h,035h,030h,052h,044h,035h,030h,054h,054h,052h,052h	; ba8a  23RRRD50RD50TTRR
	defb 044h,031h,032h,054h,04ch,054h,04ch,04ch,04ch,044h,031h,030h,04ch,04ch,04ch,04ch	; ba9a  D12TLTLLLD10LLLL
	defb 044h,032h,030h,054h,052h,052h,052h,044h,036h,033h,054h,04ch,04ch,04ch,044h,036h	; baaa  D20TRRRD63TLLLD6
	defb 031h,04ch,044h,031h,030h,052h,052h,052h,052h,052h,044h,031h,032h,052h,052h,052h	; baba  1LD10RRRRRD12RRR
	defb 04ch,04ch,04ch,04ch,04ch,04ch,044h,032h,030h,052h,052h,044h,036h,030h,054h,054h	; baca  LLLLLLD20RRD60TT
	defb 054h,052h,044h,034h,030h,054h,054h,04ch,044h,036h,032h,054h,054h,054h,052h,052h	; bada  TRD40TTLD62TTTRR
	defb 052h,044h,035h,031h,054h,044h,036h,030h,04ch,04ch,02bh,044h,032h,031h,052h,052h	; baea  RD51TD60LL+D21RR
	defb 044h,036h,032h,052h,052h,044h,036h,033h,044h,032h,033h,052h,052h,052h,044h,036h	; bafa  D62RRD63D23RRRD6
	defb 031h,054h,054h,054h,04ch,04ch,04ch,044h,032h,032h,054h,04ch,04ch,04ch,044h,030h	; bb0a  1TTTLLLD22TLLLD0
	defb 030h,044h,034h,030h,054h,054h,058h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb1a  0D40TTX.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb2a  ................
	defb 000h,000h,000h,000h	; bb3a

; ----------------------------------------------------------------------
; DATOS guion_demo1: El guion de las rondas 1-5: "50" (ronda 5, fase 0), las
;   12 filas de basura en cifras, "N" y la partida; tambien lo reescribe la
;   ultima partida
;   0xbb3e..0xbd32  (500 bytes)
DATA_guion_demo1:
	defb 035h,030h,031h,036h,037h,031h,030h,030h,030h,033h,037h,037h,037h,035h,031h,035h	; bb3e  5016710003777515
	defb 032h,037h,031h,030h,030h,030h,033h,037h,031h,033h,031h,036h,030h,034h,030h,030h	; bb4e  2710003713160400
	defb 037h,033h,032h,031h,037h,030h,032h,030h,030h,037h,030h,030h,037h,030h,035h,030h	; bb5e  7321702007007050
	defb 035h,032h,035h,030h,030h,030h,030h,030h,030h,032h,030h,030h,035h,034h,031h,036h	; bb6e  5250000002005416
	defb 030h,037h,030h,030h,030h,031h,030h,030h,030h,032h,030h,030h,037h,037h,030h,030h	; bb7e  0700010002007700
	defb 030h,030h,030h,030h,030h,030h,033h,037h,034h,034h,031h,033h,030h,030h,030h,034h	; bb8e  0000003744130004
	defb 030h,030h,035h,030h,032h,036h,031h,030h,030h,030h,030h,037h,033h,030h,030h,037h	; bb9e  0050261000073007
	defb 030h,035h,035h,032h,030h,034h,030h,034h,030h,030h,04eh,032h,033h,054h,052h,044h	; bbae  0552040400N23TRD
	defb 032h,030h,054h,04ch,04ch,044h,034h,032h,054h,054h,04ch,04ch,04ch,044h,031h,030h	; bbbe  20TLLD42TTLLLD10
	defb 052h,052h,052h,052h,052h,044h,031h,032h,052h,052h,052h,052h,044h,030h,032h,04ch	; bbce  RRRRRD12RRRRD02L
	defb 04ch,04ch,04ch,044h,036h,031h,054h,054h,052h,044h,034h,030h,054h,052h,052h,052h	; bbde  LLLD61TTRD40TRRR
	defb 044h,033h,033h,052h,052h,052h,044h,031h,031h,04ch,044h,030h,030h,04ch,04ch,04ch	; bbee  D33RRRD11LD00LLL
	defb 04ch,044h,031h,032h,054h,04ch,044h,031h,031h,054h,052h,052h,044h,031h,032h,052h	; bbfe  LD12TLD11TRRD12R
	defb 052h,052h,044h,035h,033h,054h,04ch,044h,033h,033h,052h,052h,052h,044h,031h,030h	; bc0e  RRD53TLD33RRRD10
	defb 052h,044h,031h,033h,054h,04ch,04ch,04ch,04ch,044h,031h,032h,04ch,04ch,04ch,044h	; bc1e  RD13TLLLLD12LLLD
	defb 030h,030h,052h,052h,044h,033h,030h,054h,052h,052h,052h,044h,031h,032h,04ch,044h	; bc2e  00RRD30TRRRD12LD
	defb 033h,032h,054h,04ch,044h,034h,030h,054h,054h,04ch,044h,035h,031h,054h,052h,052h	; bc3e  32TLD40TTLD51TRR
	defb 052h,044h,035h,031h,054h,054h,054h,054h,054h,052h,02bh,052h,052h,052h,044h,036h	; bc4e  RD51TTTTTR+RRRD6
	defb 030h,054h,044h,032h,033h,054h,04ch,04ch,04ch,04ch,044h,031h,033h,054h,04ch,04ch	; bc5e  0TD23TLLLLD13TLL
	defb 04ch,04ch,044h,036h,033h,054h,054h,04ch,04ch,044h,031h,030h,052h,052h,052h,052h	; bc6e  LLD63TTLLD10RRRR
	defb 02bh,052h,04ch,04ch,052h,052h,044h,035h,032h,054h,054h,054h,052h,052h,052h,052h	; bc7e  +RLLRRD52TTTRRRR
	defb 044h,031h,030h,04ch,04ch,02bh,052h,052h,052h,052h,02bh,052h,044h,034h,030h,054h	; bc8e  D10LL+RRRR+RD40T
	defb 04ch,04ch,04ch,044h,030h,032h,052h,044h,031h,031h,054h,052h,052h,044h,033h,030h	; bc9e  LLLD02RD11TRRD30
	defb 04ch,04ch,044h,035h,031h,052h,044h,033h,032h,04ch,04ch,04ch,044h,034h,032h,04ch	; bcae  LLD51RD32LLLD42L
	defb 04ch,04ch,044h,031h,032h,04ch,04ch,02bh,04ch,04ch,044h,030h,032h,04ch,04ch,04ch	; bcbe  LLD12LL+LLD02LLL
	defb 044h,036h,032h,044h,035h,030h,054h,02bh,04ch,04ch,044h,033h,030h,054h,052h,052h	; bcce  D62D50T+LLD30TRR
	defb 052h,044h,030h,031h,052h,052h,052h,044h,036h,032h,054h,054h,04ch,044h,035h,033h	; bcde  RD01RRRD62TTLD53
	defb 054h,054h,054h,052h,052h,052h,052h,044h,033h,033h,044h,030h,030h,044h,031h,033h	; bcee  TTTRRRRD33D00D13
	defb 054h,04ch,052h,052h,052h,044h,034h,033h,054h,054h,054h,044h,036h,031h,054h,052h	; bcfe  TLRRRD43TTTD61TR
	defb 04ch,052h,052h,052h,052h,052h,044h,032h,031h,04ch,04ch,04ch,04ch,04ch,044h,034h	; bd0e  LRRRRRD21LLLLLD4
	defb 033h,054h,044h,032h,033h,054h,04ch,044h,058h,000h,000h,000h,000h,000h,000h,000h	; bd1e  3TD23TLDX.......
	defb 000h,000h,000h,000h	; bd2e

; ----------------------------------------------------------------------
; DATOS demo_str: "demo .str" y un 0: el nombre del fichero del que salieron
;   los guiones (en la version de desarrollo se leerian de disco)
;   0xbd32..0xbd3c  (10 bytes)
DATA_demo_str:
	defb 064h,065h,06dh,06fh,020h,02eh,073h,074h,072h,000h	; bd32  demo .str.

; ======================================================================
; CODIGO 0xbd3c..0xc406  (1738 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== main: presentacion, demostracion y records en bucle; eleccion de ronda y fase; la partida =====
; ----------------------------------------------------------------------
main:		; El programa en C: presentacion -> demostracion -> records hasta que se pulsa algo; luego elegir ronda y fase y jugar fase tras fase (25 lineas cada una) con 3 vidas
	ld hl,00001h		;bd3c   ; ensenar la siguiente: si
	ld (0d2aah),hl		;bd3f   ; 0xD2AA ensenar la siguiente
	ld hl,00000h		;bd42   ; ronda 0
	ld (0d29ch),hl		;bd45   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	ld hl,00001h		;bd48   ; primera vez
	ld (0d286h),hl		;bd4b   ; 0xD286 primera vez
	call vacia_d3fc		;bd4e   ; (una funcion vacia)
L_BD51:
	ld hl,00000h		;bd51   ; estado 0: la presentacion
	ld (0d2ach),hl		;bd54   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld hl,(0d29ch)		;bd57   ; el guion de demostracion: el de la ronda (0 o 1)
	ld de,00002h		;bd5a
	call c_cmp		;bd5d   ; c_cmp: Compara HL con DE con signo
	jp nc,L_BD6A		;bd60
	ld hl,(0d29ch)		;bd63   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	ex de,hl			;bd66
	jp L_BD71		;bd67
L_BD6A:
	ld hl,00002h		;bd6a   ; o uno al azar
	call rand		;bd6d   ; rand: rand(HL) del juego
	ex de,hl			;bd70
L_BD71:
	ld hl,(0d2ach)		;bd71   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld a,l			;bd74   ; HL = 0?
	or h			;bd75
	jp nz,L_BDB7		;bd76
	push de			;bd79
	call presentacion		;bd7a   ; la presentacion (D3FD): 1 si se pulsa algo
	ld (0d2ach),hl		;bd7d   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
	pop de			;bd80
	ld hl,(0d2ach)		;bd81   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld a,l			;bd84   ; HL = 0?
	or h			;bd85
	jp nz,L_BD71		;bd86
	push de			;bd89
	ex de,hl			;bd8a
	ld de,001f4h		;bd8b   ; la demostracion: el guion B94A + 500 * n
	call c_mul		;bd8e   ; c_mul: Multiplicacion
	ld de,0b94ah		;bd91
	add hl,de			;bd94
	call demostracion		;bd95   ; la demostracion (CE5A): 1 si se pulsa algo
	ld (0d2ach),hl		;bd98   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
	pop de			;bd9b
	ld hl,(0d2ach)		;bd9c   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld a,l			;bd9f   ; HL = 0?
	or h			;bda0
	jp nz,L_BD71		;bda1
	ld de,00000h		;bda4
	ld hl,00000h		;bda7
	call records		;bdaa   ; la tabla de records (sin nombre nuevo)
	ld hl,00002h		;bdad   ; y otro guion al azar
	call rand		;bdb0   ; rand: rand(HL) del juego
	ex de,hl			;bdb3
	jp L_BD71		;bdb4
L_BDB7:
	call eleccion		;bdb7   ; la pantalla de eleccion: ronda * 10 + fase
	ld (0d2a2h),hl		;bdba   ; 0xD2A2 lo elegido
	ld de,0000ah		;bdbd   ; ronda = lo elegido / 10
	call c_div		;bdc0   ; c_div: Division con signo
	ld (0d29ch),hl		;bdc3   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	ld hl,(0d2a2h)		;bdc6   ; 0xD2A2 lo elegido
	ld de,0000ah		;bdc9   ; fase = lo elegido % 10
	call c_div		;bdcc   ; c_div: Division con signo
	ex de,hl			;bdcf
	ld (0d2a0h),hl		;bdd0   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	ld hl,00003h		;bdd3   ; 3 vidas
	ld (0d280h),hl		;bdd6   ; 0xD280 vidas
	ld hl,00001h		;bdd9   ; fase nueva
	ld (0d2a4h),hl		;bddc   ; 0xD2A4 fase nueva
L_BDDF:
	ld hl,(0d29ch)		;bddf   ; el guion que se graba: el de la ronda 0 o el del 1 (los 1-5 comparten)
	ld de,00002h		;bde2
	call c_cmp		;bde5   ; c_cmp: Compara HL con DE con signo
	jp c,L_BDF1		;bde8
	ld hl,00001h		;bdeb
	jp L_BDF4		;bdee
L_BDF1:
	ld hl,(0d29ch)		;bdf1   ; 0xD29C ronda (ROUND en pantalla, 0-5)
L_BDF4:
	ld (0d284h),hl		;bdf4   ; 0xD284 guion de demostracion (0 o 1)
	ld hl,00001h		;bdf7   ; estado 1: jugando
	ld (0d2ach),hl		;bdfa   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld hl,(0d29ch)		;bdfd   ; filas de basura de la fase: B7A6[ronda]
	add hl,hl			;be00
	ld de,0b7a6h		;be01
	add hl,de			;be04
	ld a,(hl)			;be05   ; HL = la palabra de (HL)
	inc hl			;be06
	ld h,(hl)			;be07
	ld l,a			;be08
	ld (0d29eh),hl		;be09   ; 0xD29E filas de basura (B7A6)
	ld hl,(0d2a0h)		;be0c   ; espera por fila: B7BA[fase]
	add hl,hl			;be0f
	ld de,0b7bah		;be10
	add hl,de			;be13
	ld a,(hl)			;be14   ; HL = la palabra de (HL)
	inc hl			;be15
	ld h,(hl)			;be16
	ld l,a			;be17
	ld (0d29ah),hl		;be18   ; 0xD29A espera por fila (B7BA)
	ld hl,(0d2a0h)		;be1b   ; lineas a hacer: B7CE[fase] (25 siempre)
	add hl,hl			;be1e
	ld de,0b7ceh		;be1f
	add hl,de			;be22
	ld a,(hl)			;be23   ; HL = la palabra de (HL)
	inc hl			;be24
	ld h,(hl)			;be25
	ld l,a			;be26
	ld (0d296h),hl		;be27   ; 0xD296 lineas de la fase (25)
	ld hl,00000h		;be2a
	ld (0d298h),hl		;be2d   ; 0xD298 lineas hechas
	ld hl,00000h		;be30
	ld (0d282h),hl		;be33   ; 0xD282 espera de la repeticion de tecla
	ld hl,00000h		;be36
	ld (0d288h),hl		;be39   ; 0xD288 filas de caida libre (puntos de D)
	ld bc,00000h		;be3c   ; las 4 cuentas de jugadas (1, 2, 3 y 4 lineas) a 0
L_BE3F:
	ld l,c			;be3f   ; HL = BC
	ld h,b			;be40
	ld de,00004h		;be41
	call c_cmp		;be44   ; c_cmp: Compara HL con DE con signo
	jp nc,L_BE5B		;be47
	ld l,c			;be4a   ; HL = BC
	ld h,b			;be4b
	add hl,hl			;be4c
	ld de,0d278h		;be4d   ; 0xD278 jugadas de 1 linea
	add hl,de			;be50
	ld de,00000h		;be51
	ld (hl),e			;be54
	inc hl			;be55
	ld (hl),d			;be56
	inc bc			;be57
	jp L_BE3F		;be58
L_BE5B:
	ld hl,00007h		;be5b   ; la primera pieza siguiente: rand(7)
	call rand		;be5e   ; rand: rand(HL) del juego
	ld (0d28ah),hl		;be61   ; 0xD28A pieza siguiente
	ld hl,00004h		;be64   ; con un giro al azar: rand(4)
	call rand		;be67   ; rand: rand(HL) del juego
	ld (0d28ch),hl		;be6a   ; 0xD28C giro de la siguiente
	ld hl,(0d2a0h)		;be6d   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	call pantalla_partida		;be70   ; la pantalla de la partida y la fase
	ld hl,(0d296h)		;be73   ; 0xD296 lineas de la fase (25)
	ex de,hl			;be76
	ld hl,(0d298h)		;be77   ; 0xD298 lineas hechas
	call marcador_lineas		;be7a   ; lineas que faltan
	ld hl,(0d2a0h)		;be7d   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	ex de,hl			;be80
	ld hl,(0d29ch)		;be81   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;be84   ; ronda y fase
	ld hl,(0d280h)		;be87   ; 0xD280 vidas
	call marcador_vidas		;be8a   ; vidas
	ld hl,(0d2a4h)		;be8d   ; 0xD2A4 fase nueva
	ex de,hl			;be90
	ld hl,(0d29eh)		;be91   ; 0xD29E filas de basura (B7A6)
	call pozo_nuevo		;be94   ; el pozo vacio y, si la fase es nueva, las filas de basura
	ld bc,0d0c0h		;be97
	ld de,00017h		;be9a
	ld hl,00004h		;be9d
	call repinta		;bea0   ; el marco del pozo
	ld hl,(0d2a0h)		;bea3   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	ex de,hl			;bea6
	ld hl,(0d29ch)		;bea7   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	call guion_empieza		;beaa   ; empieza a grabar el guion: ronda, fase y basura
L_BEAD:
	ld hl,(0d28ch)		;bead   ; pieza nueva: la siguiente pasa a ser la de ahora
	ld c,l			;beb0   ; BC = HL
	ld b,h			;beb1
	ld hl,(0d28ah)		;beb2   ; 0xD28A pieza siguiente
	ex de,hl			;beb5
	ld hl,00000h		;beb6
	call pinta_siguiente		;beb9   ; pinta_siguiente: Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (99C
	ld hl,(0d28ah)		;bebc   ; 0xD28A pieza siguiente
	ld (0d28eh),hl		;bebf   ; 0xD28E pieza
	ld hl,(0d28ch)		;bec2   ; 0xD28C giro de la siguiente
	ld (0d290h),hl		;bec5   ; 0xD290 giro
	ld hl,(0d29ch)		;bec8   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	push hl			;becb
	ld bc,0000ah		;becc   ; el numero de la pieza (y su giro) al guion
	ld de,0d2aeh		;becf
	ld hl,(0d28eh)		;bed2   ; 0xD28E pieza
	call itoa		;bed5   ; itoa: Escribe el numero HL en la cadena DE (en base BC, con D328) y la devuelve
	pop de			;bed8   ; quita de la pila el argumento que se le paso
	ld bc,00002h		;bed9
	call guion_anade		;bedc   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	ld a,l			;bedf   ; HL = 0?
	or h			;bee0
	jp z,L_BF05		;bee1
	ld bc,0000ah		;bee4
	ld de,0d2aeh		;bee7
	ld hl,(0d290h)		;beea   ; 0xD290 giro
	call itoa		;beed   ; itoa: Escribe el numero HL en la cadena DE (en base BC, con D328) y la devuelve
	push hl			;bef0
	ld hl,(0d284h)		;bef1   ; 0xD284 guion de demostracion (0 o 1)
	ld de,001f4h		;bef4
	call c_mul		;bef7   ; c_mul: Multiplicacion
	ld de,0b94ah		;befa
	add hl,de			;befd
	pop de			;befe
	call c_strcat		;beff   ; c_strcat: strcat(HL, DE)
	jp L_BF12		;bf02
L_BF05:
	ld bc,00001h		;bf05
	ld hl,(0d29ch)		;bf08   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	ex de,hl			;bf0b
	ld hl,0c408h		;bf0c
	call guion_anade		;bf0f   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
L_BF12:
	ld hl,00003h		;bf12   ; X = 3, Y = 4: arriba en el centro
	ld (0d294h),hl		;bf15   ; 0xD294 X de la pieza
	ld hl,00004h		;bf18
	ld (0d292h),hl		;bf1b   ; 0xD292 Y de la pieza
	ld hl,00007h		;bf1e   ; la siguiente: rand(7) con giro rand(4)
	call rand		;bf21   ; rand: rand(HL) del juego
	ld (0d28ah),hl		;bf24   ; 0xD28A pieza siguiente
	ld hl,00004h		;bf27
	call rand		;bf2a   ; rand: rand(HL) del juego
	ld (0d28ch),hl		;bf2d   ; 0xD28C giro de la siguiente
	ld hl,(0d28eh)		;bf30   ; pinta la pieza (color pieza + 1)
	inc hl			;bf33
	push hl			;bf34
	ld hl,(0d290h)		;bf35   ; 0xD290 giro
	ex de,hl			;bf38
	ld hl,(0d28eh)		;bf39   ; 0xD28E pieza
	add hl,hl			;bf3c   ; pieza * 4
	add hl,hl			;bf3d
	add hl,de			;bf3e   ; + giro: una de las 28 entradas
	add hl,hl			;bf3f   ; palabras
	ld de,0b912h		;bf40   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;bf43
	ld c,(hl)			;bf44   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;bf45
	ld b,(hl)			;bf46
	ld hl,(0d292h)		;bf47   ; 0xD292 Y de la pieza
	ex de,hl			;bf4a
	ld hl,(0d294h)		;bf4b   ; 0xD294 X de la pieza
	call pinta_pieza		;bf4e   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;bf51   ; quita de la pila el argumento que se le paso
	ld hl,(0d292h)		;bf52   ; cabe?
	push hl			;bf55
	ld hl,(0d294h)		;bf56   ; 0xD294 X de la pieza
	ld c,l			;bf59   ; BC = HL
	ld b,h			;bf5a
	ld hl,(0d290h)		;bf5b   ; 0xD290 giro
	ex de,hl			;bf5e
	ld hl,(0d28eh)		;bf5f   ; 0xD28E pieza
	add hl,hl			;bf62   ; pieza * 4
	add hl,hl			;bf63
	add hl,de			;bf64   ; + giro: una de las 28 entradas
	add hl,hl			;bf65   ; palabras
	ld de,0b912h		;bf66   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;bf69
	ld e,(hl)			;bf6a   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;bf6b
	ld d,(hl)			;bf6c
	ld hl,(0d28eh)		;bf6d   ; 0xD28E pieza
	call cabe		;bf70   ; cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;bf73   ; quita de la pila el argumento que se le paso
	ld a,l			;bf74   ; HL = 0?
	or h			;bf75
	jp nz,L_BF7F		;bf76
	ld hl,00001h		;bf79
	jp L_BF82		;bf7c
L_BF7F:
	ld hl,00000h		;bf7f   ; no cabe: la pieza posada en la salida = fin de la fase
L_BF82:
	ld (0d2a8h),hl		;bf82   ; 0xD2A8 pieza posada
	ld a,l			;bf85   ; HL = 0?
	or h			;bf86
	jp z,L_C036		;bf87
	ld hl,0000ah		;bf8a   ; no cabe: parpadea (borrar, color 7, borrar, color) y se acaba
	call espera		;bf8d   ; espera: Espera ocupada
	ld hl,00001h		;bf90
	push hl			;bf93
	ld hl,(0d290h)		;bf94   ; 0xD290 giro
	ex de,hl			;bf97
	ld hl,(0d28eh)		;bf98   ; 0xD28E pieza
	add hl,hl			;bf9b   ; pieza * 4
	add hl,hl			;bf9c
	add hl,de			;bf9d   ; + giro: una de las 28 entradas
	add hl,hl			;bf9e   ; palabras
	ld de,0b912h		;bf9f   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;bfa2
	ld c,(hl)			;bfa3   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;bfa4
	ld b,(hl)			;bfa5
	ld hl,(0d292h)		;bfa6   ; 0xD292 Y de la pieza
	ex de,hl			;bfa9
	ld hl,(0d294h)		;bfaa   ; 0xD294 X de la pieza
	call pinta_pieza		;bfad   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;bfb0   ; quita de la pila el argumento que se le paso
	ld hl,0000ah		;bfb1
	call espera		;bfb4   ; espera: Espera ocupada
	ld hl,00007h		;bfb7
	push hl			;bfba
	ld hl,(0d290h)		;bfbb   ; 0xD290 giro
	ex de,hl			;bfbe
	ld hl,(0d28eh)		;bfbf   ; 0xD28E pieza
	add hl,hl			;bfc2   ; pieza * 4
	add hl,hl			;bfc3
	add hl,de			;bfc4   ; + giro: una de las 28 entradas
	add hl,hl			;bfc5   ; palabras
	ld de,0b912h		;bfc6   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;bfc9
	ld c,(hl)			;bfca   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;bfcb
	ld b,(hl)			;bfcc
	ld hl,(0d292h)		;bfcd   ; 0xD292 Y de la pieza
	ex de,hl			;bfd0
	ld hl,(0d294h)		;bfd1   ; 0xD294 X de la pieza
	call pinta_pieza		;bfd4   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;bfd7   ; quita de la pila el argumento que se le paso
	ld hl,0000ah		;bfd8
	call espera		;bfdb   ; espera: Espera ocupada
	ld hl,00001h		;bfde
	push hl			;bfe1
	ld hl,(0d290h)		;bfe2   ; 0xD290 giro
	ex de,hl			;bfe5
	ld hl,(0d28eh)		;bfe6   ; 0xD28E pieza
	add hl,hl			;bfe9   ; pieza * 4
	add hl,hl			;bfea
	add hl,de			;bfeb   ; + giro: una de las 28 entradas
	add hl,hl			;bfec   ; palabras
	ld de,0b912h		;bfed   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;bff0
	ld c,(hl)			;bff1   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;bff2
	ld b,(hl)			;bff3
	ld hl,(0d292h)		;bff4   ; 0xD292 Y de la pieza
	ex de,hl			;bff7
	ld hl,(0d294h)		;bff8   ; 0xD294 X de la pieza
	call pinta_pieza		;bffb   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;bffe   ; quita de la pila el argumento que se le paso
	ld hl,0000ah		;bfff
	call espera		;c002   ; espera: Espera ocupada
	ld hl,(0d28eh)		;c005   ; 0xD28E pieza
	inc hl			;c008
	push hl			;c009
	ld hl,(0d290h)		;c00a   ; 0xD290 giro
	ex de,hl			;c00d
	ld hl,(0d28eh)		;c00e   ; 0xD28E pieza
	add hl,hl			;c011   ; pieza * 4
	add hl,hl			;c012
	add hl,de			;c013   ; + giro: una de las 28 entradas
	add hl,hl			;c014   ; palabras
	ld de,0b912h		;c015   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c018
	ld c,(hl)			;c019   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c01a
	ld b,(hl)			;c01b
	ld hl,(0d292h)		;c01c   ; 0xD292 Y de la pieza
	ex de,hl			;c01f
	ld hl,(0d294h)		;c020   ; 0xD294 X de la pieza
	call pinta_pieza		;c023   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;c026   ; quita de la pila el argumento que se le paso
	ld hl,0000ah		;c027
	call espera		;c02a   ; espera: Espera ocupada
	ld hl,00002h		;c02d   ; estado 2
	ld (0d2ach),hl		;c030   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
	jp L_C045		;c033
L_C036:
	ld hl,(0d28ch)		;c036   ; ensena (o no) la siguiente
	ld c,l			;c039   ; BC = HL
	ld b,h			;c03a
	ld hl,(0d28ah)		;c03b   ; 0xD28A pieza siguiente
	ex de,hl			;c03e
	ld hl,(0d2aah)		;c03f   ; 0xD2AA ensenar la siguiente
	call pinta_siguiente		;c042   ; pinta_siguiente: Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (99C
L_C045:
	ld hl,(0d2a8h)		;c045   ; el bucle de una pieza: hasta que se posa
	ld a,l			;c048   ; HL = 0?
	or h			;c049
	jp nz,L_C22F		;c04a
	ld hl,(0d286h)		;c04d   ; la primera vez no se espera
	ld a,l			;c050   ; HL = 0?
	or h			;c051
	jp z,L_C061		;c052
	ld hl,00fa0h		;c055
	ld hl,00000h		;c058
	ld (0d286h),hl		;c05b   ; 0xD286 primera vez
	jp L_C064		;c05e
L_C061:
	ld hl,(0d29ah)		;c061   ; 0xD29A espera por fila (B7BA)
L_C064:
	ld hl,00000h		;c064   ; el reloj a 0: la fila se espera hasta D29A
	ld (09333h),hl		;c067   ; 0x9333 reloj (+9 por cuadro)
L_C06A:
	ld hl,(0d29ah)		;c06a   ; mientras no pase la espera de la fila
	ex de,hl			;c06d
	ld hl,(09333h)		;c06e   ; 0x9333 reloj (+9 por cuadro)
	call c_cmp		;c071   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C1FC		;c074
	ld hl,(0d2a8h)		;c077   ; 0xD2A8 pieza posada
	ld a,l			;c07a   ; HL = 0?
	or h			;c07b
	jp nz,L_C1FC		;c07c
	ld hl,(0d282h)		;c07f   ; la espera de la repeticion de tecla
	ld a,l			;c082   ; HL = 0?
	or h			;c083
	jp z,L_C08E		;c084
	ld hl,(0d282h)		;c087   ; 0xD282 espera de la repeticion de tecla
	dec hl			;c08a
	ld (0d282h),hl		;c08b   ; 0xD282 espera de la repeticion de tecla
L_C08E:
	call direccion_nueva		;c08e   ; la tecla nueva (0 si es la misma que antes)
	ld (0d2a6h),hl		;c091   ; 0xD2A6 tecla
	ld a,l			;c094   ; HL = 1?
	dec a			;c095
	or h			;c096
	jp z,L_C0C0		;c097
	ld a,l			;c09a   ; HL = 2?
	sub 002h		;c09b
	or h			;c09d
	jp z,L_C0F3		;c09e
	ld a,l			;c0a1   ; HL = 3?
	sub 003h		;c0a2
	or h			;c0a4
	jp z,L_C12B		;c0a5
	ld a,l			;c0a8   ; HL = 4?
	sub 004h		;c0a9
	or h			;c0ab
	jp z,L_C163		;c0ac
	ld a,l			;c0af   ; HL = 5?
	sub 005h		;c0b0
	or h			;c0b2
	jp z,L_C1A6		;c0b3
	ld a,l			;c0b6   ; HL = 6?
	sub 006h		;c0b7
	or h			;c0b9
	jp z,L_C1D7		;c0ba
	jp L_C06A		;c0bd
L_C0C0:
	ld hl,(0d282h)		;c0c0   ; 1 (arriba): girar
	ld a,l			;c0c3   ; HL = 0?
	or h			;c0c4
	jp nz,L_C06A		;c0c5
	ld hl,(0d29ch)		;c0c8   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	push hl			;c0cb
	ld hl,(0d292h)		;c0cc   ; 0xD292 Y de la pieza
	push hl			;c0cf
	ld hl,(0d294h)		;c0d0   ; 0xD294 X de la pieza
	ld c,l			;c0d3   ; BC = HL
	ld b,h			;c0d4
	ld hl,(0d290h)		;c0d5   ; 0xD290 giro
	ex de,hl			;c0d8
	ld hl,(0d28eh)		;c0d9   ; 0xD28E pieza
	call girar		;c0dc   ; girar: Gira la pieza HL (giro DE + 1, de 3 a 0) si cabe en X BC, Y arg
	pop bc			;c0df   ; quita de la pila el argumento que se le paso
	pop bc			;c0e0
	ld (0d290h),hl		;c0e1   ; 0xD290 giro
	ld hl,(0d29ah)		;c0e4   ; repeticion = espera / 50
	ld de,00032h		;c0e7
	call c_div		;c0ea   ; c_div: Division con signo
	ld (0d282h),hl		;c0ed   ; 0xD282 espera de la repeticion de tecla
	jp L_C06A		;c0f0
L_C0F3:
	ld hl,(0d282h)		;c0f3   ; 2 (izquierda): mover -1
	ld a,l			;c0f6   ; HL = 0?
	or h			;c0f7
	jp nz,L_C06A		;c0f8
	ld hl,(0d29ch)		;c0fb   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	push hl			;c0fe
	ld hl,0ffffh		;c0ff   ; 0xFFFF variable de pagina0_pon
	push hl			;c102
	ld hl,(0d292h)		;c103   ; 0xD292 Y de la pieza
	push hl			;c106
	ld hl,(0d294h)		;c107   ; 0xD294 X de la pieza
	ld c,l			;c10a   ; BC = HL
	ld b,h			;c10b
	ld hl,(0d290h)		;c10c   ; 0xD290 giro
	ex de,hl			;c10f
	ld hl,(0d28eh)		;c110   ; 0xD28E pieza
	call mover		;c113   ; mover: Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe
	pop bc			;c116   ; quita de la pila el argumento que se le paso
	pop bc			;c117
	pop bc			;c118
	ld (0d294h),hl		;c119   ; 0xD294 X de la pieza
	ld hl,(0d29ah)		;c11c   ; 0xD29A espera por fila (B7BA)
	ld de,00032h		;c11f
	call c_div		;c122   ; c_div: Division con signo
	ld (0d282h),hl		;c125   ; 0xD282 espera de la repeticion de tecla
	jp L_C06A		;c128
L_C12B:
	ld hl,(0d282h)		;c12b   ; 3 (derecha): mover +1
	ld a,l			;c12e   ; HL = 0?
	or h			;c12f
	jp nz,L_C06A		;c130
	ld hl,(0d29ch)		;c133   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	push hl			;c136
	ld hl,00001h		;c137
	push hl			;c13a
	ld hl,(0d292h)		;c13b   ; 0xD292 Y de la pieza
	push hl			;c13e
	ld hl,(0d294h)		;c13f   ; 0xD294 X de la pieza
	ld c,l			;c142   ; BC = HL
	ld b,h			;c143
	ld hl,(0d290h)		;c144   ; 0xD290 giro
	ex de,hl			;c147
	ld hl,(0d28eh)		;c148   ; 0xD28E pieza
	call mover		;c14b   ; mover: Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe
	pop bc			;c14e   ; quita de la pila el argumento que se le paso
	pop bc			;c14f
	pop bc			;c150
	ld (0d294h),hl		;c151   ; 0xD294 X de la pieza
	ld hl,(0d29ah)		;c154   ; 0xD29A espera por fila (B7BA)
	ld de,00032h		;c157
	call c_div		;c15a   ; c_div: Division con signo
	ld (0d282h),hl		;c15d   ; 0xD282 espera de la repeticion de tecla
	jp L_C06A		;c160
L_C163:
	ld hl,(0d292h)		;c163   ; 4 (espacio): dejar caer hasta abajo
	push hl			;c166
	ld hl,(0d294h)		;c167   ; 0xD294 X de la pieza
	ld c,l			;c16a   ; BC = HL
	ld b,h			;c16b
	ld hl,(0d290h)		;c16c   ; 0xD290 giro
	ex de,hl			;c16f
	ld hl,(0d28eh)		;c170   ; 0xD28E pieza
	call dejar_caer		;c173   ; dejar_caer: Busca cuantas filas puede bajar la pieza (C70E fila a fila), sonido 3, la borra,
	pop bc			;c176   ; quita de la pila el argumento que se le paso
	ex de,hl			;c177   ; las filas de caida, a Y y a los puntos
	ld hl,(0d292h)		;c178   ; 0xD292 Y de la pieza
	add hl,de			;c17b
	ld (0d292h),hl		;c17c   ; 0xD292 Y de la pieza
	ld hl,(0d288h)		;c17f   ; 0xD288 filas de caida libre (puntos de D)
	add hl,de			;c182
	ld (0d288h),hl		;c183   ; 0xD288 filas de caida libre (puntos de D)
	ld bc,00001h		;c186   ; "D" al guion
	ld hl,(0d29ch)		;c189   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	ex de,hl			;c18c
	ld hl,0c406h		;c18d
	call guion_anade		;c190   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	ld hl,00001h		;c193   ; posada
	ld (0d2a8h),hl		;c196   ; 0xD2A8 pieza posada
L_C199:
	call direccion_nueva		;c199   ; espera a que se suelte
	ld a,l			;c19c   ; HL = 4?
	sub 004h		;c19d
	or h			;c19f
	jp z,L_C199		;c1a0
	jp L_C06A		;c1a3
L_C1A6:
	ld hl,(0d2aah)		;c1a6   ; 5 (abajo): ensenar u ocultar la siguiente
	ld a,l			;c1a9   ; HL = 1?
	dec a			;c1aa
	or h			;c1ab
	jp nz,L_C1B5		;c1ac
	ld hl,00000h		;c1af
	jp L_C1B8		;c1b2
L_C1B5:
	ld hl,00001h		;c1b5
L_C1B8:
	ld (0d2aah),hl		;c1b8   ; 0xD2AA ensenar la siguiente
	ld hl,(0d28ch)		;c1bb   ; 0xD28C giro de la siguiente
	ld c,l			;c1be   ; BC = HL
	ld b,h			;c1bf
	ld hl,(0d28ah)		;c1c0   ; 0xD28A pieza siguiente
	ex de,hl			;c1c3
	ld hl,(0d2aah)		;c1c4   ; 0xD2AA ensenar la siguiente
	call pinta_siguiente		;c1c7   ; pinta_siguiente: Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (99C
L_C1CA:
	call direccion_nueva		;c1ca   ; direccion_nueva: La direccion pulsada (898C la de antes)
	ld a,l			;c1cd   ; HL = 5?
	sub 005h		;c1ce
	or h			;c1d0
	jp z,L_C1CA		;c1d1
	jp L_C06A		;c1d4
L_C1D7:
	call pausa		;c1d7   ; 6 (ESC): la pausa (952F) hasta que se suelte y se pulse algo
L_C1DA:
	call direccion_nueva		;c1da   ; direccion_nueva: La direccion pulsada (898C la de antes)
	ld (0d2a6h),hl		;c1dd   ; 0xD2A6 tecla
	ld a,l			;c1e0   ; HL = 0?
	or h			;c1e1
	jp nz,L_C1DA		;c1e2
L_C1E5:
	call direccion_nueva		;c1e5   ; direccion_nueva: La direccion pulsada (898C la de antes)
	ld (0d2a6h),hl		;c1e8   ; 0xD2A6 tecla
	ld a,l			;c1eb   ; HL = 0?
	or h			;c1ec
	jp z,L_C1E5		;c1ed
	ld hl,00000h		;c1f0
	ld (09333h),hl		;c1f3   ; 0x9333 reloj (+9 por cuadro)
	call pausa_fin		;c1f6   ; y sigue (956C)
	jp L_C06A		;c1f9
L_C1FC:
	ld hl,(0d2a8h)		;c1fc   ; paso la espera: una fila abajo (C58C: 1 si ya no puede, posada)
	ld a,l			;c1ff   ; HL = 0?
	or h			;c200
	jp nz,L_C045		;c201
	ld hl,(0d29ch)		;c204   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	push hl			;c207
	ld hl,(0d292h)		;c208   ; 0xD292 Y de la pieza
	push hl			;c20b
	ld hl,(0d294h)		;c20c   ; 0xD294 X de la pieza
	ld c,l			;c20f   ; BC = HL
	ld b,h			;c210
	ld hl,(0d290h)		;c211   ; 0xD290 giro
	ex de,hl			;c214
	ld hl,(0d28eh)		;c215   ; 0xD28E pieza
	call bajar		;c218   ; bajar: Baja la pieza una fila si cabe ("+" al guion) y vuelve 0
	pop bc			;c21b   ; quita de la pila el argumento que se le paso
	pop bc			;c21c
	ld (0d2a8h),hl		;c21d   ; 0xD2A8 pieza posada
	ld a,l			;c220   ; HL = 0?
	or h			;c221
	jp nz,L_C045		;c222
	ld hl,(0d292h)		;c225   ; Y + 1
	inc hl			;c228
	ld (0d292h),hl		;c229   ; 0xD292 Y de la pieza
	jp L_C045		;c22c
L_C22F:
	call lineas		;c22f   ; posada: las lineas completas (C8AC)
	ld c,l			;c232   ; BC = HL
	ld b,h			;c233
	ld a,c			;c234   ; BC = 0?
	or b			;c235
	jp z,L_C257		;c236
	ld l,c			;c239   ; cuenta la jugada de n lineas
	ld h,b			;c23a
	add hl,hl			;c23b
	ld de,0d276h		;c23c   ; 0xD276 lineas por jugada (D276 + 2 * n: n = 1..4)
	add hl,de			;c23f
	ld a,(hl)			;c240
	add a,001h		;c241
	ld (hl),a			;c243
	inc hl			;c244
	ld a,(hl)			;c245
	adc a,000h		;c246
	ld (hl),a			;c248
	ld hl,(0d296h)		;c249   ; lineas hechas + n y las que faltan en pantalla
	ex de,hl			;c24c
	ld hl,(0d298h)		;c24d   ; 0xD298 lineas hechas
	add hl,bc			;c250
	ld (0d298h),hl		;c251   ; 0xD298 lineas hechas
	call marcador_lineas		;c254   ; marcador_lineas: Pinta las lineas que faltan (DE - HL
L_C257:
	ld hl,(0d292h)		;c257   ; posada con Y < 4 (en la salida): fin de la fase
	ld de,00004h		;c25a
	call c_cmp		;c25d   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C269		;c260
	ld hl,00002h		;c263
	ld (0d2ach),hl		;c266   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
L_C269:
	ld hl,(0d296h)		;c269   ; si quedan lineas y no es el fin, otra pieza
	ex de,hl			;c26c
	ld hl,(0d298h)		;c26d   ; 0xD298 lineas hechas
	call c_cmp		;c270   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C280		;c273
	ld hl,(0d2ach)		;c276   ; 0xD2AC estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld a,l			;c279   ; HL = 2?
	sub 002h		;c27a
	or h			;c27c
	jp nz,L_BEAD		;c27d
L_C280:
	ld hl,(0d28ch)		;c280   ; fin de la fase: la siguiente, borrada
	ld c,l			;c283   ; BC = HL
	ld b,h			;c284
	ld hl,(0d28ah)		;c285   ; 0xD28A pieza siguiente
	ex de,hl			;c288
	ld hl,00000h		;c289
	call pinta_siguiente		;c28c   ; pinta_siguiente: Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (99C
	call pozo_guarda		;c28f   ; borra el pozo
	ld bc,00001h		;c292   ; "X": fin del guion
	ld hl,(0d29ch)		;c295   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	ex de,hl			;c298
	ld hl,0c408h		;c299
	call guion_anade		;c29c   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	ld hl,(0d296h)		;c29f   ; fase superada (lineas hechas >= 25)?
	ex de,hl			;c2a2
	ld hl,(0d298h)		;c2a3   ; 0xD298 lineas hechas
	call c_cmp		;c2a6   ; c_cmp: Compara HL con DE con signo
	jp c,L_C363		;c2a9
	ld hl,(0d288h)		;c2ac   ; si: el resumen de la fase (A0BB) con las cuentas de jugadas
	push hl			;c2af
	ld hl,(0d27eh)		;c2b0   ; 0xD27E jugadas de 4 lineas (tetris)
	push hl			;c2b3
	ld hl,(0d27ch)		;c2b4   ; 0xD27C jugadas de 3 lineas
	ld c,l			;c2b7   ; BC = HL
	ld b,h			;c2b8
	ld hl,(0d27ah)		;c2b9   ; 0xD27A jugadas de 2 lineas
	ex de,hl			;c2bc
	ld hl,(0d278h)		;c2bd   ; 0xD278 jugadas de 1 linea
	call resumen_ronda		;c2c0   ; resumen_ronda: El resumen de la fase en una ventana
	pop bc			;c2c3   ; quita de la pila el argumento que se le paso
	pop bc			;c2c4
	ld hl,(0d2a0h)		;c2c5   ; fase + 1
	inc hl			;c2c8
	ld (0d2a0h),hl		;c2c9   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	ex de,hl			;c2cc
	ld hl,00009h		;c2cd
	call c_cmp		;c2d0   ; pasada la 9: el final de la ronda (9689), fase 0 y ronda + 1 (hasta la 5)
	jp nc,L_C300		;c2d3
	ld hl,(0d29ch)		;c2d6   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	call final_ronda		;c2d9
	ld hl,00000h		;c2dc
	ld (0d2a0h),hl		;c2df   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	ld hl,(0d29ch)		;c2e2   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	inc hl			;c2e5
	ld (0d29ch),hl		;c2e6   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	ld a,l			;c2e9   ; HL = 6?
	sub 006h		;c2ea
	or h			;c2ec
	jp nz,L_C2F7		;c2ed
	ld hl,(0d29ch)		;c2f0   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	dec hl			;c2f3
	ld (0d29ch),hl		;c2f4   ; 0xD29C ronda (ROUND en pantalla, 0-5)
L_C2F7:
	ld hl,00001h		;c2f7
	ld (0d2a4h),hl		;c2fa   ; 0xD2A4 fase nueva
	jp L_C3DE		;c2fd
L_C300:
	ld hl,(0d2a0h)		;c300   ; si no, la fase parpadea en el marcador y sigue
	ex de,hl			;c303
	ld hl,(0d29ch)		;c304   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;c307
	ld hl,0000ah		;c30a
	call espera		;c30d   ; espera: Espera ocupada
	ld hl,(0d2a0h)		;c310   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	dec hl			;c313
	ld (0d2a0h),hl		;c314   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	ex de,hl			;c317
	ld hl,(0d29ch)		;c318   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;c31b
	ld hl,0000ah		;c31e
	call espera		;c321   ; espera: Espera ocupada
	ld hl,(0d2a0h)		;c324   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	inc hl			;c327
	ld (0d2a0h),hl		;c328   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	ex de,hl			;c32b
	ld hl,(0d29ch)		;c32c   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;c32f
	ld hl,0000ah		;c332
	call espera		;c335   ; espera: Espera ocupada
	ld hl,(0d2a0h)		;c338   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	dec hl			;c33b
	ld (0d2a0h),hl		;c33c   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	ex de,hl			;c33f
	ld hl,(0d29ch)		;c340   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;c343
	ld hl,0000ah		;c346
	call espera		;c349   ; espera: Espera ocupada
	ld hl,(0d2a0h)		;c34c   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	inc hl			;c34f
	ld (0d2a0h),hl		;c350   ; 0xD2A0 fase (STAGE en pantalla, 0-9)
	ex de,hl			;c353
	ld hl,(0d29ch)		;c354   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;c357
	ld hl,00000h		;c35a
	ld (0d2a4h),hl		;c35d   ; 0xD2A4 fase nueva
	jp L_C3DE		;c360
L_C363:
	ld hl,00002h		;c363   ; no superada: una vida menos, parpadeando
	call llena_pozo		;c366   ; llena_pozo: Llena el pozo (filas 2 a 0x17) con el color HL y lo repinta
	ld hl,0000ah		;c369
	call espera		;c36c   ; espera: Espera ocupada
	ld hl,(0d280h)		;c36f   ; 0xD280 vidas
	dec hl			;c372
	ld (0d280h),hl		;c373   ; 0xD280 vidas
	call marcador_vidas		;c376   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,0000ah		;c379
	call espera		;c37c   ; espera: Espera ocupada
	ld hl,(0d280h)		;c37f   ; 0xD280 vidas
	inc hl			;c382
	ld (0d280h),hl		;c383   ; 0xD280 vidas
	call marcador_vidas		;c386   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,0000ah		;c389
	call espera		;c38c   ; espera: Espera ocupada
	ld hl,(0d280h)		;c38f   ; 0xD280 vidas
	dec hl			;c392
	ld (0d280h),hl		;c393   ; 0xD280 vidas
	call marcador_vidas		;c396   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,0000ah		;c399
	call espera		;c39c   ; espera: Espera ocupada
	ld hl,(0d280h)		;c39f   ; 0xD280 vidas
	inc hl			;c3a2
	ld (0d280h),hl		;c3a3   ; 0xD280 vidas
	call marcador_vidas		;c3a6   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,0000ah		;c3a9
	call espera		;c3ac   ; espera: Espera ocupada
	ld hl,(0d280h)		;c3af   ; 0xD280 vidas
	dec hl			;c3b2
	ld (0d280h),hl		;c3b3   ; 0xD280 vidas
	call marcador_vidas		;c3b6   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,00000h		;c3b9
	call llena_pozo		;c3bc   ; llena_pozo: Llena el pozo (filas 2 a 0x17) con el color HL y lo repinta
	ld hl,(0d288h)		;c3bf   ; y el resumen
	push hl			;c3c2
	ld hl,(0d27eh)		;c3c3   ; 0xD27E jugadas de 4 lineas (tetris)
	push hl			;c3c6
	ld hl,(0d27ch)		;c3c7   ; 0xD27C jugadas de 3 lineas
	ld c,l			;c3ca   ; BC = HL
	ld b,h			;c3cb
	ld hl,(0d27ah)		;c3cc   ; 0xD27A jugadas de 2 lineas
	ex de,hl			;c3cf
	ld hl,(0d278h)		;c3d0   ; 0xD278 jugadas de 1 linea
	call resumen_ronda		;c3d3   ; resumen_ronda: El resumen de la fase en una ventana
	pop bc			;c3d6   ; quita de la pila el argumento que se le paso
	pop bc			;c3d7
	ld hl,00001h		;c3d8
	ld (0d2a4h),hl		;c3db   ; 0xD2A4 fase nueva
L_C3DE:
	call tecla_alguna		;c3de   ; espera a que no haya nada pulsado
	ld a,l			;c3e1   ; HL = 0?
	or h			;c3e2
	jp nz,L_C3DE		;c3e3
	ld hl,(0d280h)		;c3e6   ; quedan vidas: la fase otra vez
	ld a,l			;c3e9   ; HL = 0?
	or h			;c3ea
	jp nz,L_BDDF		;c3eb
	call game_over		;c3ee   ; sin vidas: GAME OVER (942C)
	ld hl,(0d29ch)		;c3f1   ; 0xD29C ronda (ROUND en pantalla, 0-5)
	ex de,hl			;c3f4
	ld hl,(0d2a0h)		;c3f5   ; y la tabla de records con la ronda y la fase (para meter nombre)
	call records		;c3f8   ; records: La tabla de records (10)
L_C3FB:
	call tecla_alguna		;c3fb   ; espera a que se pulse algo y vuelve a la presentacion
	ld a,l			;c3fe   ; HL = 0?
	or h			;c3ff
	jp z,L_BD51		;c400
	jp L_C3FB		;c403

; ----------------------------------------------------------------------
; DATOS guion_d_x: "D" (dejar caer) y "X" (fin) para el guion de la
;   demostracion
;   0xc406..0xc40a  (4 bytes)
DATA_guion_d_x:
	defb 044h,000h,058h,000h	; c406

; ======================================================================
; CODIGO 0xc40a..0xc4e7  (221 bytes)
; ======================================================================


pinta_siguiente:		; Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (99C3)
	push hl			;c40a
	ex de,hl			;c40b
	ld (0d2b2h),hl		;c40c   ; 0xD2B2 pieza (pinta_siguiente)
	ld l,c			;c40f   ; HL = BC
	ld h,b			;c410
	ld (0d2b0h),hl		;c411   ; 0xD2B0 giro (pinta_siguiente)
	pop de			;c414
	ld hl,(0d2b2h)		;c415   ; 0xD2B2 pieza (pinta_siguiente)
	inc hl			;c418
	call c_mul		;c419   ; c_mul: Multiplicacion
	push hl			;c41c
	ld hl,(0d2b0h)		;c41d   ; 0xD2B0 giro (pinta_siguiente)
	ex de,hl			;c420
	ld hl,(0d2b2h)		;c421   ; 0xD2B2 pieza (pinta_siguiente)
	add hl,hl			;c424   ; pieza * 4
	add hl,hl			;c425
	add hl,de			;c426   ; + giro: una de las 28 entradas
	add hl,hl			;c427   ; palabras
	ld de,0b912h		;c428   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c42b
	ld c,(hl)			;c42c   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c42d
	ld b,(hl)			;c42e
	ld de,0ffffh		;c42f   ; 0xFFFF variable de pagina0_pon
	ld hl,0ffffh		;c432   ; 0xFFFF variable de pagina0_pon
	call pinta_dibujo		;c435   ; pinta_dibujo: Pinta un dibujo de 4 x 4 (BC) de bloques HL en la casilla (DE, pila)
	pop bc			;c438   ; quita de la pila el argumento que se le paso
	ret			;c439
mover:		; Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe: borra, mueve, pinta, sonido 2 y "L"/"R" al guion; vuelve la X
	ld (0d2b8h),hl		;c43a   ; 0xD2B8 pieza (mover)
	ex de,hl			;c43d
	ld (0d2b6h),hl		;c43e   ; 0xD2B6 giro (mover)
	ld l,c			;c441   ; HL = BC
	ld h,b			;c442
	ld (0d2b4h),hl		;c443   ; 0xD2B4 X (mover)
	call c_lee_arg4		;c446   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	push hl			;c449
	call c_lee_arg8		;c44a   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;c44d
	ld hl,(0d2b4h)		;c44e   ; 0xD2B4 X (mover)
	add hl,de			;c451
	ld c,l			;c452   ; BC = HL
	ld b,h			;c453
	ld hl,(0d2b6h)		;c454   ; 0xD2B6 giro (mover)
	ex de,hl			;c457
	ld hl,(0d2b8h)		;c458   ; 0xD2B8 pieza (mover)
	add hl,hl			;c45b   ; pieza * 4
	add hl,hl			;c45c
	add hl,de			;c45d   ; + giro: una de las 28 entradas
	add hl,hl			;c45e   ; palabras
	ld de,0b912h		;c45f   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c462
	ld e,(hl)			;c463   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c464
	ld d,(hl)			;c465
	ld hl,(0d2b8h)		;c466   ; 0xD2B8 pieza (mover)
	call cabe		;c469   ; cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;c46c   ; quita de la pila el argumento que se le paso
	ld a,l			;c46d   ; HL = 0?
	or h			;c46e
	jp z,L_C4E3		;c46f
	ld hl,00002h		;c472
	call sonido		;c475   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,00000h		;c478
	push hl			;c47b
	ld hl,(0d2b6h)		;c47c   ; 0xD2B6 giro (mover)
	ex de,hl			;c47f
	ld hl,(0d2b8h)		;c480   ; 0xD2B8 pieza (mover)
	add hl,hl			;c483   ; pieza * 4
	add hl,hl			;c484
	add hl,de			;c485   ; + giro: una de las 28 entradas
	add hl,hl			;c486   ; palabras
	ld de,0b912h		;c487   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c48a
	ld c,(hl)			;c48b   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c48c
	ld b,(hl)			;c48d
	call c_lee_arg6		;c48e   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;c491
	ld hl,(0d2b4h)		;c492   ; 0xD2B4 X (mover)
	call pinta_pieza		;c495   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;c498   ; quita de la pila el argumento que se le paso
	call c_lee_arg6		;c499   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;c49c
	ld hl,(0d2b4h)		;c49d   ; 0xD2B4 X (mover)
	add hl,de			;c4a0
	ld (0d2b4h),hl		;c4a1   ; 0xD2B4 X (mover)
	ld hl,(0d2b8h)		;c4a4   ; 0xD2B8 pieza (mover)
	inc hl			;c4a7
	push hl			;c4a8
	ld hl,(0d2b6h)		;c4a9   ; 0xD2B6 giro (mover)
	ex de,hl			;c4ac
	ld hl,(0d2b8h)		;c4ad   ; 0xD2B8 pieza (mover)
	add hl,hl			;c4b0   ; pieza * 4
	add hl,hl			;c4b1
	add hl,de			;c4b2   ; + giro: una de las 28 entradas
	add hl,hl			;c4b3   ; palabras
	ld de,0b912h		;c4b4   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c4b7
	ld c,(hl)			;c4b8   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c4b9
	ld b,(hl)			;c4ba
	call c_lee_arg6		;c4bb   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;c4be
	ld hl,(0d2b4h)		;c4bf   ; 0xD2B4 X (mover)
	call pinta_pieza		;c4c2   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;c4c5   ; quita de la pila el argumento que se le paso
	ld bc,00001h		;c4c6
	call c_lee_arg8		;c4c9   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	push hl			;c4cc
	call c_lee_arg8		;c4cd   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ld a,l			;c4d0   ; HL = 1?
	dec a			;c4d1
	or h			;c4d2
	jp nz,L_C4DC		;c4d3
	ld hl,0c4e9h		;c4d6
	jp L_C4DF		;c4d9
L_C4DC:
	ld hl,0c4e7h		;c4dc
L_C4DF:
	pop de			;c4df
	call guion_anade		;c4e0   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
L_C4E3:
	ld hl,(0d2b4h)		;c4e3   ; 0xD2B4 X (mover)
	ret			;c4e6

; ----------------------------------------------------------------------
; DATOS guion_l_r: "L" y "R" para el guion
;   0xc4e7..0xc4eb  (4 bytes)
DATA_guion_l_r:
	defb 04ch,000h,052h,000h	; c4e7

; ======================================================================
; CODIGO 0xc4eb..0xc65a  (367 bytes)
; ======================================================================


dejar_caer:		; Busca cuantas filas puede bajar la pieza (C70E fila a fila), sonido 3, la borra, la fija abajo (C7CB) y vuelve las filas bajadas
	ld (0d2c0h),hl		;c4eb   ; 0xD2C0 pieza (dejar_caer)
	ex de,hl			;c4ee
	ld (0d2beh),hl		;c4ef   ; 0xD2BE giro (dejar_caer)
	ld l,c			;c4f2   ; HL = BC
	ld h,b			;c4f3
	ld (0d2bch),hl		;c4f4   ; 0xD2BC X (dejar_caer)
	ld hl,00000h		;c4f7
	ld (0d2bah),hl		;c4fa   ; 0xD2BA filas bajadas
L_C4FD:
	call c_lee_arg4		;c4fd   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;c500
	ld hl,(0d2bah)		;c501   ; 0xD2BA filas bajadas
	add hl,de			;c504
	inc hl			;c505
	push hl			;c506
	ld hl,(0d2bch)		;c507   ; 0xD2BC X (dejar_caer)
	ld c,l			;c50a   ; BC = HL
	ld b,h			;c50b
	ld hl,(0d2beh)		;c50c   ; 0xD2BE giro (dejar_caer)
	ex de,hl			;c50f
	ld hl,(0d2c0h)		;c510   ; 0xD2C0 pieza (dejar_caer)
	add hl,hl			;c513   ; pieza * 4
	add hl,hl			;c514
	add hl,de			;c515   ; + giro: una de las 28 entradas
	add hl,hl			;c516   ; palabras
	ld de,0b912h		;c517   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c51a
	ld e,(hl)			;c51b   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c51c
	ld d,(hl)			;c51d
	ld hl,(0d2c0h)		;c51e   ; 0xD2C0 pieza (dejar_caer)
	call cabe		;c521   ; cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;c524   ; quita de la pila el argumento que se le paso
	ld a,l			;c525   ; HL = 0?
	or h			;c526
	jp z,L_C534		;c527
	ld hl,(0d2bah)		;c52a   ; 0xD2BA filas bajadas
	inc hl			;c52d
	ld (0d2bah),hl		;c52e   ; 0xD2BA filas bajadas
	jp L_C4FD		;c531
L_C534:
	ld hl,00003h		;c534
	call sonido		;c537   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,00000h		;c53a
	push hl			;c53d
	ld hl,(0d2beh)		;c53e   ; 0xD2BE giro (dejar_caer)
	ex de,hl			;c541
	ld hl,(0d2c0h)		;c542   ; 0xD2C0 pieza (dejar_caer)
	add hl,hl			;c545   ; pieza * 4
	add hl,hl			;c546
	add hl,de			;c547   ; + giro: una de las 28 entradas
	add hl,hl			;c548   ; palabras
	ld de,0b912h		;c549   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c54c
	ld c,(hl)			;c54d   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c54e
	ld b,(hl)			;c54f
	call c_lee_arg6		;c550   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;c553
	ld hl,(0d2bch)		;c554   ; 0xD2BC X (dejar_caer)
	call pinta_pieza		;c557   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;c55a   ; quita de la pila el argumento que se le paso
	call c_lee_arg4		;c55b   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;c55e
	ld hl,(0d2bah)		;c55f   ; 0xD2BA filas bajadas
	add hl,de			;c562
	call c_pon_arg4		;c563   ; c_pon_arg4: Guarda HL en la pila, 4 bytes por encima
	call c_lee_arg4		;c566   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	push hl			;c569
	ld hl,(0d2bch)		;c56a   ; 0xD2BC X (dejar_caer)
	ld c,l			;c56d   ; BC = HL
	ld b,h			;c56e
	ld hl,(0d2beh)		;c56f   ; 0xD2BE giro (dejar_caer)
	ex de,hl			;c572
	ld hl,(0d2c0h)		;c573   ; 0xD2C0 pieza (dejar_caer)
	add hl,hl			;c576   ; pieza * 4
	add hl,hl			;c577
	add hl,de			;c578   ; + giro: una de las 28 entradas
	add hl,hl			;c579   ; palabras
	ld de,0b912h		;c57a   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c57d
	ld e,(hl)			;c57e   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c57f
	ld d,(hl)			;c580
	ld hl,(0d2c0h)		;c581   ; 0xD2C0 pieza (dejar_caer)
	call fija		;c584   ; fija: Escribe la pieza (pieza + 1) en las casillas del pozo D098 y repinta sus filas (
	pop bc			;c587   ; quita de la pila el argumento que se le paso
	ld hl,(0d2bah)		;c588   ; 0xD2BA filas bajadas
	ret			;c58b
bajar:		; Baja la pieza una fila si cabe ("+" al guion) y vuelve 0; si no, la fija en el pozo (C7CB), "S" al guion y vuelve 1 (posada)
	ld (0d2c6h),hl		;c58c   ; 0xD2C6 pieza (bajar)
	ex de,hl			;c58f
	ld (0d2c4h),hl		;c590   ; 0xD2C4 giro (bajar)
	ld l,c			;c593   ; HL = BC
	ld h,b			;c594
	ld (0d2c2h),hl		;c595   ; 0xD2C2 X (bajar)
	call c_lee_arg4		;c598   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	inc hl			;c59b
	push hl			;c59c
	ld hl,(0d2c2h)		;c59d   ; 0xD2C2 X (bajar)
	ld c,l			;c5a0   ; BC = HL
	ld b,h			;c5a1
	ld hl,(0d2c4h)		;c5a2   ; 0xD2C4 giro (bajar)
	ex de,hl			;c5a5
	ld hl,(0d2c6h)		;c5a6   ; 0xD2C6 pieza (bajar)
	add hl,hl			;c5a9   ; pieza * 4
	add hl,hl			;c5aa
	add hl,de			;c5ab   ; + giro: una de las 28 entradas
	add hl,hl			;c5ac   ; palabras
	ld de,0b912h		;c5ad   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c5b0
	ld e,(hl)			;c5b1   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c5b2
	ld d,(hl)			;c5b3
	ld hl,(0d2c6h)		;c5b4   ; 0xD2C6 pieza (bajar)
	call cabe		;c5b7   ; cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;c5ba   ; quita de la pila el argumento que se le paso
	ld a,l			;c5bb   ; HL = 0?
	or h			;c5bc
	jp z,L_C61C		;c5bd
	push hl			;c5c0
	ld hl,00000h		;c5c1
	push hl			;c5c4
	ld hl,(0d2c4h)		;c5c5   ; 0xD2C4 giro (bajar)
	ex de,hl			;c5c8
	ld hl,(0d2c6h)		;c5c9   ; 0xD2C6 pieza (bajar)
	add hl,hl			;c5cc   ; pieza * 4
	add hl,hl			;c5cd
	add hl,de			;c5ce   ; + giro: una de las 28 entradas
	add hl,hl			;c5cf   ; palabras
	ld de,0b912h		;c5d0   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c5d3
	ld c,(hl)			;c5d4   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c5d5
	ld b,(hl)			;c5d6
	call c_lee_arg8		;c5d7   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;c5da
	ld hl,(0d2c2h)		;c5db   ; 0xD2C2 X (bajar)
	call pinta_pieza		;c5de   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;c5e1   ; quita de la pila el argumento que se le paso
	call c_lee_arg6		;c5e2   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	inc hl			;c5e5
	call c_pon_arg6		;c5e6   ; c_pon_arg6: Guarda HL en la pila, 6 bytes por encima (un argumento de la funcion)
	ld hl,(0d2c6h)		;c5e9   ; 0xD2C6 pieza (bajar)
	inc hl			;c5ec
	push hl			;c5ed
	ld hl,(0d2c4h)		;c5ee   ; 0xD2C4 giro (bajar)
	ex de,hl			;c5f1
	ld hl,(0d2c6h)		;c5f2   ; 0xD2C6 pieza (bajar)
	add hl,hl			;c5f5   ; pieza * 4
	add hl,hl			;c5f6
	add hl,de			;c5f7   ; + giro: una de las 28 entradas
	add hl,hl			;c5f8   ; palabras
	ld de,0b912h		;c5f9   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c5fc
	ld c,(hl)			;c5fd   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c5fe
	ld b,(hl)			;c5ff
	call c_lee_arg8		;c600   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;c603
	ld hl,(0d2c2h)		;c604   ; 0xD2C2 X (bajar)
	call pinta_pieza		;c607   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;c60a   ; quita de la pila el argumento que se le paso
	ld bc,00001h		;c60b
	call c_lee_arg8		;c60e   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;c611
	ld hl,0c65ch		;c612
	call guion_anade		;c615   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	pop hl			;c618
	jp L_C64D		;c619
L_C61C:
	push hl			;c61c
	call c_lee_arg6		;c61d   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	push hl			;c620
	ld hl,(0d2c2h)		;c621   ; 0xD2C2 X (bajar)
	ld c,l			;c624   ; BC = HL
	ld b,h			;c625
	ld hl,(0d2c4h)		;c626   ; 0xD2C4 giro (bajar)
	ex de,hl			;c629
	ld hl,(0d2c6h)		;c62a   ; 0xD2C6 pieza (bajar)
	add hl,hl			;c62d   ; pieza * 4
	add hl,hl			;c62e
	add hl,de			;c62f   ; + giro: una de las 28 entradas
	add hl,hl			;c630   ; palabras
	ld de,0b912h		;c631   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c634
	ld e,(hl)			;c635   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c636
	ld d,(hl)			;c637
	ld hl,(0d2c6h)		;c638   ; 0xD2C6 pieza (bajar)
	call fija		;c63b   ; fija: Escribe la pieza (pieza + 1) en las casillas del pozo D098 y repinta sus filas (
	pop bc			;c63e   ; quita de la pila el argumento que se le paso
	ld bc,00001h		;c63f
	call c_lee_arg8		;c642   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;c645
	ld hl,0c65ah		;c646
	call guion_anade		;c649   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	pop hl			;c64c
L_C64D:
	ld a,l			;c64d   ; HL = 0?
	or h			;c64e
	jp nz,L_C656		;c64f
	ld hl,00001h		;c652
	ret			;c655
L_C656:
	ld hl,00000h		;c656
	ret			;c659

; ----------------------------------------------------------------------
; DATOS guion_s_mas: "S" (posada) y "+" (una fila abajo) para el guion
;   0xc65a..0xc65e  (4 bytes)
DATA_guion_s_mas:
	defb 053h,000h,02bh,000h	; c65a

; ======================================================================
; CODIGO 0xc65e..0xc70c  (174 bytes)
; ======================================================================


girar:		; Gira la pieza HL (giro DE + 1, de 3 a 0) si cabe en X BC, Y arg: borra, pinta, sonido 1 y "T" al guion; vuelve el giro
	ld (0d2ceh),hl		;c65e   ; 0xD2CE pieza (girar)
	ex de,hl			;c661
	ld (0d2cch),hl		;c662   ; 0xD2CC giro (girar)
	ld l,c			;c665   ; HL = BC
	ld h,b			;c666
	ld (0d2cah),hl		;c667   ; 0xD2CA X (girar)
	ld hl,(0d2cch)		;c66a   ; 0xD2CC giro (girar)
	inc hl			;c66d
	ex de,hl			;c66e
	ld hl,00003h		;c66f
	call c_cmp		;c672   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C67E		;c675
	ld hl,00000h		;c678
	jp L_C682		;c67b
L_C67E:
	ld hl,(0d2cch)		;c67e   ; 0xD2CC giro (girar)
	inc hl			;c681
L_C682:
	ld (0d2c8h),hl		;c682   ; 0xD2C8 giro nuevo (girar)
	call c_lee_arg4		;c685   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	push hl			;c688
	ld hl,(0d2cah)		;c689   ; 0xD2CA X (girar)
	ld c,l			;c68c   ; BC = HL
	ld b,h			;c68d
	ld hl,(0d2c8h)		;c68e   ; 0xD2C8 giro nuevo (girar)
	ex de,hl			;c691
	ld hl,(0d2ceh)		;c692   ; 0xD2CE pieza (girar)
	add hl,hl			;c695   ; pieza * 4
	add hl,hl			;c696
	add hl,de			;c697   ; + giro: una de las 28 entradas
	add hl,hl			;c698   ; palabras
	ld de,0b912h		;c699   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c69c
	ld e,(hl)			;c69d   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c69e
	ld d,(hl)			;c69f
	ld hl,(0d2ceh)		;c6a0   ; 0xD2CE pieza (girar)
	call cabe		;c6a3   ; cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;c6a6   ; quita de la pila el argumento que se le paso
	ld a,l			;c6a7   ; HL = 0?
	or h			;c6a8
	jp z,L_C708		;c6a9
	ld hl,00001h		;c6ac
	call sonido		;c6af   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,00000h		;c6b2
	push hl			;c6b5
	ld hl,(0d2cch)		;c6b6   ; 0xD2CC giro (girar)
	ex de,hl			;c6b9
	ld hl,(0d2ceh)		;c6ba   ; 0xD2CE pieza (girar)
	add hl,hl			;c6bd   ; pieza * 4
	add hl,hl			;c6be
	add hl,de			;c6bf   ; + giro: una de las 28 entradas
	add hl,hl			;c6c0   ; palabras
	ld de,0b912h		;c6c1   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c6c4
	ld c,(hl)			;c6c5   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c6c6
	ld b,(hl)			;c6c7
	call c_lee_arg6		;c6c8   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;c6cb
	ld hl,(0d2cah)		;c6cc   ; 0xD2CA X (girar)
	call pinta_pieza		;c6cf   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;c6d2   ; quita de la pila el argumento que se le paso
	ld hl,(0d2c8h)		;c6d3   ; 0xD2C8 giro nuevo (girar)
	ld (0d2cch),hl		;c6d6   ; 0xD2CC giro (girar)
	ld hl,(0d2ceh)		;c6d9   ; 0xD2CE pieza (girar)
	inc hl			;c6dc
	push hl			;c6dd
	ld hl,(0d2cch)		;c6de   ; 0xD2CC giro (girar)
	ex de,hl			;c6e1
	ld hl,(0d2ceh)		;c6e2   ; 0xD2CE pieza (girar)
	add hl,hl			;c6e5   ; pieza * 4
	add hl,hl			;c6e6
	add hl,de			;c6e7   ; + giro: una de las 28 entradas
	add hl,hl			;c6e8   ; palabras
	ld de,0b912h		;c6e9   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;c6ec
	ld c,(hl)			;c6ed   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;c6ee
	ld b,(hl)			;c6ef
	call c_lee_arg6		;c6f0   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;c6f3
	ld hl,(0d2cah)		;c6f4   ; 0xD2CA X (girar)
	call pinta_pieza		;c6f7   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;c6fa   ; quita de la pila el argumento que se le paso
	ld bc,00001h		;c6fb
	call c_lee_arg6		;c6fe   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;c701
	ld hl,0c70ch		;c702
	call guion_anade		;c705   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
L_C708:
	ld hl,(0d2cch)		;c708   ; 0xD2CC giro (girar)
	ret			;c70b

; ----------------------------------------------------------------------
; DATOS guion_t: "T" (girar) para el guion
;   0xc70c..0xc70e  (2 bytes)
DATA_guion_t:
	defb 054h,000h	; c70c

; ======================================================================
; CODIGO 0xc70e..0xcc1a  (1292 bytes)
; ======================================================================


cabe:		; 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg: cada cuadro dentro del pozo (0-9, 0-0x17) y en una casilla vacia de D098
	push hl			;c70e
	ex de,hl			;c70f
	ld (0d2d6h),hl		;c710   ; 0xD2D6 puntero al dibujo (cabe)
	pop hl			;c713
	ld hl,00001h		;c714
	ld (0d2d0h),hl		;c717   ; 0xD2D0 cabe (1) o no (0)
	ld hl,00000h		;c71a
	ld (0d2d2h),hl		;c71d   ; 0xD2D2 fila del dibujo (cabe)
L_C720:
	ld hl,(0d2d2h)		;c720   ; 0xD2D2 fila del dibujo (cabe)
	ld de,00004h		;c723
	call c_cmp		;c726   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C7C7		;c729
	ld hl,(0d2d0h)		;c72c   ; 0xD2D0 cabe (1) o no (0)
	ld a,l			;c72f   ; HL = 0?
	or h			;c730
	jp z,L_C7C7		;c731
	ld hl,00000h		;c734
	ld (0d2d4h),hl		;c737   ; 0xD2D4 columna del dibujo (cabe)
L_C73A:
	ld hl,(0d2d4h)		;c73a   ; 0xD2D4 columna del dibujo (cabe)
	ld de,00004h		;c73d
	call c_cmp		;c740   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C7BD		;c743
	ld hl,(0d2d0h)		;c746   ; 0xD2D0 cabe (1) o no (0)
	ld a,l			;c749   ; HL = 0?
	or h			;c74a
	jp z,L_C7BD		;c74b
	ld hl,(0d2d6h)		;c74e   ; un cuadro del dibujo
	ld a,(hl)			;c751
	inc hl			;c752
	ld (0d2d6h),hl		;c753   ; 0xD2D6 puntero al dibujo (cabe)
	or a			;c756
	jp z,L_C7B3		;c757
	call c_lee_arg4		;c75a   ; fuera por arriba?
	ex de,hl			;c75d
	ld hl,(0d2d2h)		;c75e   ; 0xD2D2 fila del dibujo (cabe)
	add hl,de			;c761
	inc h			;c762   ; HL negativo?
	dec h			;c763
	jp m,L_C7AD		;c764
	call c_lee_arg4		;c767   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;c76a
	ld hl,(0d2d2h)		;c76b   ; 0xD2D2 fila del dibujo (cabe)
	add hl,de			;c76e
	ex de,hl			;c76f
	ld hl,00017h		;c770   ; por abajo (0x17)?
	call c_cmp		;c773   ; c_cmp: Compara HL con DE con signo
	jp c,L_C7AD		;c776
	ld hl,(0d2d4h)		;c779   ; por la izquierda?
	add hl,bc			;c77c
	inc h			;c77d   ; HL negativo?
	dec h			;c77e
	jp m,L_C7AD		;c77f
	ld hl,(0d2d4h)		;c782   ; 0xD2D4 columna del dibujo (cabe)
	add hl,bc			;c785
	ex de,hl			;c786
	ld hl,00009h		;c787   ; por la derecha (9)?
	call c_cmp		;c78a   ; c_cmp: Compara HL con DE con signo
	jp c,L_C7AD		;c78d
	call c_lee_arg4		;c790   ; la casilla del pozo: D098 + 10 * fila + columna
	ex de,hl			;c793
	ld hl,(0d2d2h)		;c794   ; 0xD2D2 fila del dibujo (cabe)
	add hl,de			;c797
	add hl,hl			;c798   ; fila * 2
	ld e,l			;c799
	ld d,h			;c79a
	add hl,hl			;c79b   ; * 4
	add hl,hl			;c79c   ; * 8
	add hl,de			;c79d   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;c79e   ; el pozo (D098)
	add hl,de			;c7a1   ; la fila
	ex de,hl			;c7a2
	ld hl,(0d2d4h)		;c7a3   ; 0xD2D4 columna del dibujo (cabe)
	add hl,bc			;c7a6
	add hl,de			;c7a7
	ld a,(hl)			;c7a8
	or a			;c7a9
	jp z,L_C7B3		;c7aa
L_C7AD:
	ld hl,00000h		;c7ad
	ld (0d2d0h),hl		;c7b0   ; 0xD2D0 cabe (1) o no (0)
L_C7B3:
	ld hl,(0d2d4h)		;c7b3   ; 0xD2D4 columna del dibujo (cabe)
	inc hl			;c7b6
	ld (0d2d4h),hl		;c7b7   ; 0xD2D4 columna del dibujo (cabe)
	jp L_C73A		;c7ba
L_C7BD:
	ld hl,(0d2d2h)		;c7bd   ; 0xD2D2 fila del dibujo (cabe)
	inc hl			;c7c0
	ld (0d2d2h),hl		;c7c1   ; 0xD2D2 fila del dibujo (cabe)
	jp L_C720		;c7c4
L_C7C7:
	ld hl,(0d2d0h)		;c7c7   ; 0xD2D0 cabe (1) o no (0)
	ret			;c7ca
fija:		; Escribe la pieza (pieza + 1) en las casillas del pozo D098 y repinta sus filas (CAEA)
	ld (0d2deh),hl		;c7cb   ; 0xD2DE pieza (fija)
	ex de,hl			;c7ce
	ld (0d2dch),hl		;c7cf   ; 0xD2DC puntero al dibujo (fija)
	ld hl,00000h		;c7d2
	ld (0d2d8h),hl		;c7d5   ; 0xD2D8 fila del dibujo (fija)
L_C7D8:
	ld hl,(0d2d8h)		;c7d8   ; 0xD2D8 fila del dibujo (fija)
	ld de,00004h		;c7db
	call c_cmp		;c7de   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C846		;c7e1
	call c_lee_arg4		;c7e4   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;c7e7
	ld hl,(0d2d8h)		;c7e8   ; 0xD2D8 fila del dibujo (fija)
	add hl,de			;c7eb
	ex de,hl			;c7ec
	ld hl,00017h		;c7ed
	call c_cmp		;c7f0   ; c_cmp: Compara HL con DE con signo
	jp c,L_C846		;c7f3
	ld hl,00000h		;c7f6
	ld (0d2dah),hl		;c7f9   ; 0xD2DA columna del dibujo (fija)
L_C7FC:
	ld hl,(0d2dah)		;c7fc   ; 0xD2DA columna del dibujo (fija)
	ld de,00004h		;c7ff
	call c_cmp		;c802   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C83C		;c805
	ld hl,(0d2dch)		;c808   ; 0xD2DC puntero al dibujo (fija)
	ld a,(hl)			;c80b
	inc hl			;c80c
	ld (0d2dch),hl		;c80d   ; 0xD2DC puntero al dibujo (fija)
	or a			;c810
	jp z,L_C832		;c811
	ld hl,(0d2deh)		;c814   ; 0xD2DE pieza (fija)
	inc l			;c817
	ld a,l			;c818
	call c_lee_arg4		;c819   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;c81c
	ld hl,(0d2d8h)		;c81d   ; 0xD2D8 fila del dibujo (fija)
	add hl,de			;c820
	add hl,hl			;c821   ; fila * 2
	ld e,l			;c822
	ld d,h			;c823
	add hl,hl			;c824   ; * 4
	add hl,hl			;c825   ; * 8
	add hl,de			;c826   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;c827   ; el pozo (D098)
	add hl,de			;c82a   ; la fila
	ex de,hl			;c82b
	ld hl,(0d2dah)		;c82c   ; 0xD2DA columna del dibujo (fija)
	add hl,bc			;c82f
	add hl,de			;c830
	ld (hl),a			;c831
L_C832:
	ld hl,(0d2dah)		;c832   ; 0xD2DA columna del dibujo (fija)
	inc hl			;c835
	ld (0d2dah),hl		;c836   ; 0xD2DA columna del dibujo (fija)
	jp L_C7FC		;c839
L_C83C:
	ld hl,(0d2d8h)		;c83c   ; 0xD2D8 fila del dibujo (fija)
	inc hl			;c83f
	ld (0d2d8h),hl		;c840   ; 0xD2D8 fila del dibujo (fija)
	jp L_C7D8		;c843
L_C846:
	call c_lee_arg4		;c846   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	add hl,hl			;c849   ; fila * 2
	ld e,l			;c84a
	ld d,h			;c84b
	add hl,hl			;c84c   ; * 4
	add hl,hl			;c84d   ; * 8
	add hl,de			;c84e   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;c84f   ; el pozo (D098)
	add hl,de			;c852   ; la fila
	ld c,l			;c853   ; BC = HL
	ld b,h			;c854
	call c_lee_arg4		;c855   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;c858
	ld hl,(0d2d8h)		;c859   ; 0xD2D8 fila del dibujo (fija)
	add hl,de			;c85c
	dec hl			;c85d
	push hl			;c85e
	call c_lee_arg6		;c85f   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	pop de			;c862   ; quita de la pila el argumento que se le paso
	jp repinta		;c863   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
espera:		; Espera ocupada: cuenta un entero largo hasta HL * 100 (no mira el reloj: el tiempo depende del Z80)
	ld (0d2e4h),hl		;c866   ; 0xD2E4 espera
	ld hl,00000h		;c869
	ld (0d2e0h),hl		;c86c   ; 0xD2E0 cuenta de la espera
	ld hl,00000h		;c86f
	ld (0d2e2h),hl		;c872   ; 0xD2E2 argumento de espera
L_C875:
	ld hl,(0d2e2h)		;c875   ; 0xD2E2 argumento de espera
	push hl			;c878
	ld hl,(0d2e0h)		;c879   ; 0xD2E0 cuenta de la espera
	push hl			;c87c
	ld hl,(0d2e4h)		;c87d   ; HL * 100: (HL*4) + (HL*32) + (HL*64)
	add hl,hl			;c880
	add hl,hl			;c881
	ld e,l			;c882   ; DE = HL
	ld d,h			;c883
	add hl,hl			;c884
	add hl,hl			;c885
	add hl,hl			;c886
	ld c,l			;c887   ; BC = HL
	ld b,h			;c888
	add hl,hl			;c889
	add hl,de			;c88a
	add hl,bc			;c88b
	ld bc,00000h		;c88c
	inc h			;c88f   ; HL negativo?
	dec h			;c890
	jp p,L_C895		;c891
	dec bc			;c894
L_C895:
	push bc			;c895
	push hl			;c896
	call c_long_cmp		;c897   ; c_long_cmp: Compara los dos enteros largos (32 bits, con signo) de la pila
	ret nc			;c89a
	ld hl,00000h		;c89b
	push hl			;c89e
	ld hl,00001h		;c89f
	push hl			;c8a2
	ld hl,0d2e0h		;c8a3   ; 0xD2E0 cuenta de la espera
	call c_long_suma		;c8a6   ; c_long_suma: Suma de enteros largos (32 bits)
	jp L_C875		;c8a9
lineas:		; Busca las filas completas (de la 4 a la 0x17), las hace parpadear (colores 7 y 1, dos veces, sonido 4), las quita bajando lo de encima y vuelve cuantas eran
	push bc			;c8ac
	push bc			;c8ad
	push bc			;c8ae
	push bc			;c8af
	ld hl,00000h		;c8b0
	ld (0d2e6h),hl		;c8b3   ; 0xD2E6 filas completas
	ld hl,00004h		;c8b6
	ld (0d2e8h),hl		;c8b9   ; 0xD2E8 fila
L_C8BC:
	ld hl,(0d2e8h)		;c8bc   ; 0xD2E8 fila
	ex de,hl			;c8bf
	ld hl,00017h		;c8c0
	call c_cmp		;c8c3   ; c_cmp: Compara HL con DE con signo
	jp c,L_C915		;c8c6
	ld bc,00000h		;c8c9   ; cuenta las casillas llenas de la fila
L_C8CC:
	ld l,c			;c8cc   ; HL = BC
	ld h,b			;c8cd
	ld de,0000ah		;c8ce
	call c_cmp		;c8d1   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C8EE		;c8d4
	ld hl,(0d2e8h)		;c8d7   ; 0xD2E8 fila
	add hl,hl			;c8da   ; fila * 2
	ld e,l			;c8db
	ld d,h			;c8dc
	add hl,hl			;c8dd   ; * 4
	add hl,hl			;c8de   ; * 8
	add hl,de			;c8df   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;c8e0   ; el pozo (D098)
	add hl,de			;c8e3   ; la fila
	add hl,bc			;c8e4
	ld a,(hl)			;c8e5
	or a			;c8e6
	jp z,L_C8EE		;c8e7
	inc bc			;c8ea
	jp L_C8CC		;c8eb
L_C8EE:
	ld a,c			;c8ee   ; las 10: fila completa, se apunta en la pila
	sub 00ah		;c8ef
	or b			;c8f1
	jp nz,L_C90B		;c8f2
	ld hl,(0d2e8h)		;c8f5   ; 0xD2E8 fila
	push hl			;c8f8
	ld hl,(0d2e6h)		;c8f9   ; 0xD2E6 filas completas
	inc hl			;c8fc
	ld (0d2e6h),hl		;c8fd   ; 0xD2E6 filas completas
	add hl,hl			;c900
	ex de,hl			;c901
	ld hl,00000h		;c902
	add hl,sp			;c905
	add hl,de			;c906
	pop de			;c907
	ld (hl),e			;c908
	inc hl			;c909
	ld (hl),d			;c90a
L_C90B:
	ld hl,(0d2e8h)		;c90b   ; 0xD2E8 fila
	inc hl			;c90e
	ld (0d2e8h),hl		;c90f   ; 0xD2E8 fila
	jp L_C8BC		;c912
L_C915:
	ld hl,(0d2e6h)		;c915   ; 0xD2E6 filas completas
	ld a,l			;c918   ; HL = 0?
	or h			;c919
	jp z,L_CA00		;c91a
	ld bc,00007h		;c91d   ; parpadeo: color 7
	ld hl,00000h		;c920
	add hl,sp			;c923
	ex de,hl			;c924
	ld hl,(0d2e6h)		;c925   ; 0xD2E6 filas completas
	call parpadea_filas		;c928   ; parpadea_filas: Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lin
	ld hl,00004h		;c92b
	call sonido		;c92e   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,0000ah		;c931
	call espera		;c934   ; espera: Espera ocupada
	ld bc,00001h		;c937   ; color 1
	ld hl,00000h		;c93a
	add hl,sp			;c93d
	ex de,hl			;c93e
	ld hl,(0d2e6h)		;c93f   ; 0xD2E6 filas completas
	call parpadea_filas		;c942   ; parpadea_filas: Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lin
	ld hl,00004h		;c945
	call sonido		;c948   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,0000ah		;c94b
	call espera		;c94e   ; espera: Espera ocupada
	ld bc,00007h		;c951
	ld hl,00000h		;c954
	add hl,sp			;c957
	ex de,hl			;c958
	ld hl,(0d2e6h)		;c959   ; 0xD2E6 filas completas
	call parpadea_filas		;c95c   ; parpadea_filas: Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lin
	ld hl,00004h		;c95f
	call sonido		;c962   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,0000ah		;c965
	call espera		;c968   ; espera: Espera ocupada
	ld bc,00001h		;c96b
	ld hl,00000h		;c96e
	add hl,sp			;c971
	ex de,hl			;c972
	ld hl,(0d2e6h)		;c973   ; 0xD2E6 filas completas
	call parpadea_filas		;c976   ; parpadea_filas: Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lin
	ld hl,00004h		;c979
	call sonido		;c97c   ; sonido: Efecto de sonido HL (0-5) al motor
	ld bc,00000h		;c97f   ; cada fila completa: todo lo de encima baja una (D08E = la fila de arriba)
L_C982:
	ld hl,(0d2e6h)		;c982   ; 0xD2E6 filas completas
	ex de,hl			;c985
	ld l,c			;c986   ; HL = BC
	ld h,b			;c987
	call c_cmp		;c988   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C9EA		;c98b
	push bc			;c98e
	ld l,c			;c98f   ; HL = BC
	ld h,b			;c990
	add hl,hl			;c991
	ex de,hl			;c992
	ld hl,00002h		;c993
	add hl,sp			;c996
	add hl,de			;c997
	ld a,(hl)			;c998   ; HL = la palabra de (HL)
	inc hl			;c999
	ld h,(hl)			;c99a
	ld l,a			;c99b
	ld (0d2e8h),hl		;c99c   ; 0xD2E8 fila
L_C99F:
	ld hl,(0d2e8h)		;c99f   ; 0xD2E8 fila
	ld de,00004h		;c9a2
	call c_cmp		;c9a5   ; c_cmp: Compara HL con DE con signo
	jp c,L_C9E5		;c9a8
	ld bc,00000h		;c9ab
L_C9AE:
	ld l,c			;c9ae   ; HL = BC
	ld h,b			;c9af
	ld de,0000ah		;c9b0
	call c_cmp		;c9b3   ; c_cmp: Compara HL con DE con signo
	jp nc,L_C9DB		;c9b6
	ld hl,(0d2e8h)		;c9b9   ; 0xD2E8 fila
	add hl,hl			;c9bc   ; fila * 2
	ld e,l			;c9bd
	ld d,h			;c9be
	add hl,hl			;c9bf   ; * 4
	add hl,hl			;c9c0   ; * 8
	add hl,de			;c9c1   ; fila * 10: 10 casillas por fila
	ld de,0d08eh		;c9c2   ; el pozo una fila mas arriba
	add hl,de			;c9c5   ; la fila
	add hl,bc			;c9c6
	ld a,(hl)			;c9c7
	ld hl,(0d2e8h)		;c9c8   ; 0xD2E8 fila
	add hl,hl			;c9cb   ; fila * 2
	ld e,l			;c9cc
	ld d,h			;c9cd
	add hl,hl			;c9ce   ; * 4
	add hl,hl			;c9cf   ; * 8
	add hl,de			;c9d0   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;c9d1   ; el pozo (D098)
	add hl,de			;c9d4   ; la fila
	add hl,bc			;c9d5
	ld (hl),a			;c9d6
	inc bc			;c9d7
	jp L_C9AE		;c9d8
L_C9DB:
	ld hl,(0d2e8h)		;c9db   ; 0xD2E8 fila
	dec hl			;c9de
	ld (0d2e8h),hl		;c9df   ; 0xD2E8 fila
	jp L_C99F		;c9e2
L_C9E5:
	pop bc			;c9e5
	inc bc			;c9e6
	jp L_C982		;c9e7
L_C9EA:
	ld bc,0d0c0h		;c9ea   ; repinta el pozo de la fila 4 hacia abajo
	ld hl,(0d2e6h)		;c9ed   ; 0xD2E6 filas completas
	add hl,hl			;c9f0
	ex de,hl			;c9f1
	ld hl,0fffeh		;c9f2
	add hl,sp			;c9f5
	add hl,de			;c9f6
	ld e,(hl)			;c9f7   ; DE = la palabra de (HL)
	inc hl			;c9f8
	ld d,(hl)			;c9f9
	ld hl,00004h		;c9fa
	call repinta		;c9fd   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
L_CA00:
	ld hl,(0d2e6h)		;ca00   ; 0xD2E6 filas completas
	pop bc			;ca03
	pop bc			;ca04
	pop bc			;ca05
	pop bc			;ca06
	ret			;ca07
parpadea_filas:		; Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lineas)
	ld (0d2f0h),hl		;ca08   ; 0xD2F0 filas que quedan (parpadea_filas)
	ex de,hl			;ca0b
	ld (0d2eeh),hl		;ca0c   ; 0xD2EE lista de filas
	ld l,c			;ca0f   ; HL = BC
	ld h,b			;ca10
	ld (0d2ech),hl		;ca11   ; 0xD2EC color (parpadea_filas)
L_CA14:
	ld hl,(0d2f0h)		;ca14   ; 0xD2F0 filas que quedan (parpadea_filas)
	ex de,hl			;ca17
	ld hl,00000h		;ca18
	call c_cmp		;ca1b   ; c_cmp: Compara HL con DE con signo
	ret nc			;ca1e
	ld hl,(0d2f0h)		;ca1f   ; 0xD2F0 filas que quedan (parpadea_filas)
	dec hl			;ca22
	ld (0d2f0h),hl		;ca23   ; 0xD2F0 filas que quedan (parpadea_filas)
	add hl,hl			;ca26
	ex de,hl			;ca27
	ld hl,(0d2eeh)		;ca28   ; 0xD2EE lista de filas
	add hl,de			;ca2b
	ld a,(hl)			;ca2c   ; HL = la palabra de (HL)
	inc hl			;ca2d
	ld h,(hl)			;ca2e
	ld l,a			;ca2f
	ld (0d2eah),hl		;ca30   ; 0xD2EA fila (parpadea_filas)
	ld bc,00000h		;ca33
L_CA36:
	ld l,c			;ca36   ; HL = BC
	ld h,b			;ca37
	ld de,0000ah		;ca38
	call c_cmp		;ca3b   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CA58		;ca3e
	ld hl,(0d2ech)		;ca41   ; 0xD2EC color (parpadea_filas)
	ld a,l			;ca44
	ld hl,(0d2eah)		;ca45   ; 0xD2EA fila (parpadea_filas)
	add hl,hl			;ca48   ; fila * 2
	ld e,l			;ca49
	ld d,h			;ca4a
	add hl,hl			;ca4b   ; * 4
	add hl,hl			;ca4c   ; * 8
	add hl,de			;ca4d   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;ca4e   ; el pozo (D098)
	add hl,de			;ca51   ; la fila
	add hl,bc			;ca52
	ld (hl),a			;ca53
	inc bc			;ca54
	jp L_CA36		;ca55
L_CA58:
	ld hl,(0d2eah)		;ca58   ; 0xD2EA fila (parpadea_filas)
	add hl,hl			;ca5b   ; fila * 2
	ld e,l			;ca5c
	ld d,h			;ca5d
	add hl,hl			;ca5e   ; * 4
	add hl,hl			;ca5f   ; * 8
	add hl,de			;ca60   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;ca61   ; el pozo (D098)
	add hl,de			;ca64   ; la fila
	ld c,l			;ca65   ; BC = HL
	ld b,h			;ca66
	ld hl,(0d2eah)		;ca67   ; 0xD2EA fila (parpadea_filas)
	ex de,hl			;ca6a
	ld hl,(0d2eah)		;ca6b   ; 0xD2EA fila (parpadea_filas)
	call repinta		;ca6e   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
	jp L_CA14		;ca71
llena_pozo:		; Llena el pozo (filas 2 a 0x17) con el color HL y lo repinta: el fin de una vida (2) y el borrado (0)
	ld (0d2f4h),hl		;ca74   ; 0xD2F4 color (llena_pozo)
	ld hl,00002h		;ca77
	ld (0d2f2h),hl		;ca7a   ; 0xD2F2 fila (llena_pozo)
L_CA7D:
	ld hl,(0d2f2h)		;ca7d   ; 0xD2F2 fila (llena_pozo)
	ex de,hl			;ca80
	ld hl,00017h		;ca81
	call c_cmp		;ca84   ; c_cmp: Compara HL con DE con signo
	ret c			;ca87
	ld bc,00000h		;ca88
L_CA8B:
	ld l,c			;ca8b   ; HL = BC
	ld h,b			;ca8c
	ld de,0000ah		;ca8d
	call c_cmp		;ca90   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CAAD		;ca93
	ld hl,(0d2f4h)		;ca96   ; 0xD2F4 color (llena_pozo)
	ld a,l			;ca99
	ld hl,(0d2f2h)		;ca9a   ; 0xD2F2 fila (llena_pozo)
	add hl,hl			;ca9d   ; fila * 2
	ld e,l			;ca9e
	ld d,h			;ca9f
	add hl,hl			;caa0   ; * 4
	add hl,hl			;caa1   ; * 8
	add hl,de			;caa2   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;caa3   ; el pozo (D098)
	add hl,de			;caa6   ; la fila
	add hl,bc			;caa7
	ld (hl),a			;caa8
	inc bc			;caa9
	jp L_CA8B		;caaa
L_CAAD:
	ld hl,(0d2f2h)		;caad   ; 0xD2F2 fila (llena_pozo)
	add hl,hl			;cab0   ; fila * 2
	ld e,l			;cab1
	ld d,h			;cab2
	add hl,hl			;cab3   ; * 4
	add hl,hl			;cab4   ; * 8
	add hl,de			;cab5   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;cab6   ; el pozo (D098)
	add hl,de			;cab9   ; la fila
	ld c,l			;caba   ; BC = HL
	ld b,h			;cabb
	ld hl,(0d2f2h)		;cabc   ; 0xD2F2 fila (llena_pozo)
	ex de,hl			;cabf
	ld hl,(0d2f2h)		;cac0   ; 0xD2F2 fila (llena_pozo)
	call repinta		;cac3   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
	ld hl,(0d2f2h)		;cac6   ; 0xD2F2 fila (llena_pozo)
	inc hl			;cac9
	ld (0d2f2h),hl		;caca   ; 0xD2F2 fila (llena_pozo)
	jp L_CA7D		;cacd
pinta_pieza:		; Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color del argumento (0 la borra): en pantalla X + 2, Y - 1
	ld (0d2f8h),hl		;cad0   ; 0xD2F8 X (pinta_pieza)
	ex de,hl			;cad3
	ld (0d2f6h),hl		;cad4   ; 0xD2F6 Y (pinta_pieza)
	call c_lee_arg4		;cad7   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	push hl			;cada
	ld hl,(0d2f6h)		;cadb   ; 0xD2F6 Y (pinta_pieza)
	dec hl			;cade
	ex de,hl			;cadf
	ld hl,(0d2f8h)		;cae0   ; 0xD2F8 X (pinta_pieza)
	inc hl			;cae3
	inc hl			;cae4
	call pinta_dibujo		;cae5   ; pinta_dibujo: Pinta un dibujo de 4 x 4 (BC) de bloques HL en la casilla (DE, pila)
	pop bc			;cae8   ; quita de la pila el argumento que se le paso
	ret			;cae9
repinta:		; Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15 de la pantalla
	ld (0d2fah),hl		;caea   ; 0xD2FA primera fila (repinta)
	dec hl			;caed
	dec hl			;caee
	inc h			;caef   ; HL negativo?
	dec h			;caf0
	jp p,L_CAFA		;caf1
	ld hl,00000h		;caf4
	jp L_CAFF		;caf7
L_CAFA:
	ld hl,(0d2fah)		;cafa   ; 0xD2FA primera fila (repinta)
	dec hl			;cafd
	dec hl			;cafe
L_CAFF:
	ld (0d2fah),hl		;caff   ; 0xD2FA primera fila (repinta)
	ld l,e			;cb02   ; HL = DE
	ld h,d			;cb03
	dec hl			;cb04
	dec hl			;cb05
	inc h			;cb06   ; HL negativo?
	dec h			;cb07
	jp p,L_CB11		;cb08
	ld hl,00000h		;cb0b
	jp L_CB15		;cb0e
L_CB11:
	ld l,e			;cb11   ; HL = DE
	ld h,d			;cb12
	dec hl			;cb13
	dec hl			;cb14
L_CB15:
	ex de,hl			;cb15
	ld hl,00015h		;cb16
	call c_cmp		;cb19   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CB25		;cb1c
	ld hl,00015h		;cb1f
	jp L_CB27		;cb22
L_CB25:
	ld l,e			;cb25   ; HL = DE
	ld h,d			;cb26
L_CB27:
	ex de,hl			;cb27
	ld hl,(0d2fah)		;cb28   ; 0xD2FA primera fila (repinta)
	jp pinta_filas		;cb2b   ; pinta_filas: Pinta las filas del pozo de HL a DE desde BC
guion_empieza:		; Empieza a grabar el guion de demostracion de la ronda HL (el 0 o el 1): ronda y fase en cifras, las filas de basura casilla a casilla y "N"
	ld (0d304h),hl		;cb2e   ; 0xD304 ronda (guion_empieza)
	ex de,hl			;cb31
	ld (0d302h),hl		;cb32   ; 0xD302 fase (guion_empieza)
	ld hl,(0d304h)		;cb35   ; 0xD304 ronda (guion_empieza)
	ld de,00002h		;cb38
	call c_cmp		;cb3b   ; c_cmp: Compara HL con DE con signo
	jp c,L_CB47		;cb3e
	ld bc,00001h		;cb41
	jp L_CB4C		;cb44
L_CB47:
	ld hl,(0d304h)		;cb47   ; 0xD304 ronda (guion_empieza)
	ld c,l			;cb4a   ; BC = HL
	ld b,h			;cb4b
L_CB4C:
	push bc			;cb4c
	ld l,c			;cb4d   ; HL = BC
	ld h,b			;cb4e
	ld de,001f4h		;cb4f
	call c_mul		;cb52   ; c_mul: Multiplicacion
	ld de,0b94ah		;cb55
	add hl,de			;cb58
	ex de,hl			;cb59   ; la cifra de la ronda
	ld hl,(0d304h)		;cb5a   ; 0xD304 ronda (guion_empieza)
	ld a,l			;cb5d
	add a,030h		;cb5e
	ld (de),a			;cb60
	pop bc			;cb61
	push bc			;cb62
	ld l,c			;cb63   ; HL = BC
	ld h,b			;cb64
	ld de,001f4h		;cb65
	call c_mul		;cb68   ; c_mul: Multiplicacion
	ld de,0b94ah		;cb6b
	add hl,de			;cb6e
	inc hl			;cb6f
	ex de,hl			;cb70   ; la de la fase
	ld hl,(0d302h)		;cb71   ; 0xD302 fase (guion_empieza)
	ld a,l			;cb74
	add a,030h		;cb75
	ld (de),a			;cb77
	ld hl,00002h		;cb78
	ld (0d2fch),hl		;cb7b   ; 0xD2FC largo del guion
	ld hl,(0d304h)		;cb7e   ; desde la primera fila de basura (0x17 - B7A6[ronda])
	add hl,hl			;cb81
	ld de,0b7a6h		;cb82
	add hl,de			;cb85
	ld e,(hl)			;cb86   ; DE = la palabra de (HL)
	inc hl			;cb87
	ld d,(hl)			;cb88
	ld hl,00017h		;cb89
	ld a,l			;cb8c
	sub e			;cb8d
	ld l,a			;cb8e
	ld a,h			;cb8f
	sbc a,d			;cb90
	ld h,a			;cb91
	ld (0d2feh),hl		;cb92   ; 0xD2FE fila (guion_empieza)
	pop bc			;cb95
L_CB96:
	ld hl,(0d2feh)		;cb96   ; 0xD2FE fila (guion_empieza)
	ld de,00017h		;cb99
	call c_cmp		;cb9c   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CBFA		;cb9f
	ld hl,00000h		;cba2
	ld (0d300h),hl		;cba5   ; 0xD300 columna (guion_empieza)
L_CBA8:
	ld hl,(0d300h)		;cba8   ; 0xD300 columna (guion_empieza)
	ld de,0000ah		;cbab
	call c_cmp		;cbae   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CBF0		;cbb1
	push bc			;cbb4
	ld l,c			;cbb5   ; HL = BC
	ld h,b			;cbb6
	ld de,001f4h		;cbb7
	call c_mul		;cbba   ; c_mul: Multiplicacion
	ld de,0b94ah		;cbbd
	add hl,de			;cbc0
	ex de,hl			;cbc1
	ld hl,(0d2fch)		;cbc2   ; cada casilla en cifra (0 vacia, 1-7 color)
	add hl,de			;cbc5
	ld c,l			;cbc6   ; BC = HL
	ld b,h			;cbc7
	ld hl,(0d2feh)		;cbc8   ; 0xD2FE fila (guion_empieza)
	add hl,hl			;cbcb   ; fila * 2
	ld e,l			;cbcc
	ld d,h			;cbcd
	add hl,hl			;cbce   ; * 4
	add hl,hl			;cbcf   ; * 8
	add hl,de			;cbd0   ; fila * 10: 10 casillas por fila
	ld de,0d0a2h		;cbd1   ; el pozo desde la fila 1
	add hl,de			;cbd4   ; la fila
	ex de,hl			;cbd5
	ld hl,(0d300h)		;cbd6   ; 0xD300 columna (guion_empieza)
	add hl,de			;cbd9
	ld a,(hl)			;cbda
	add a,030h		;cbdb
	ld (bc),a			;cbdd
	ld hl,(0d300h)		;cbde   ; 0xD300 columna (guion_empieza)
	inc hl			;cbe1
	ld (0d300h),hl		;cbe2   ; 0xD300 columna (guion_empieza)
	ld hl,(0d2fch)		;cbe5   ; 0xD2FC largo del guion
	inc hl			;cbe8
	ld (0d2fch),hl		;cbe9   ; 0xD2FC largo del guion
	pop bc			;cbec
	jp L_CBA8		;cbed
L_CBF0:
	ld hl,(0d2feh)		;cbf0   ; 0xD2FE fila (guion_empieza)
	inc hl			;cbf3
	ld (0d2feh),hl		;cbf4   ; 0xD2FE fila (guion_empieza)
	jp L_CB96		;cbf7
L_CBFA:
	ld l,c			;cbfa   ; fin de la cadena
	ld h,b			;cbfb
	ld de,001f4h		;cbfc
	call c_mul		;cbff   ; c_mul: Multiplicacion
	ld de,0b94ah		;cc02
	add hl,de			;cc05
	ex de,hl			;cc06
	ld hl,(0d2fch)		;cc07   ; 0xD2FC largo del guion
	add hl,de			;cc0a
	ld (hl),000h		;cc0b
	ld bc,00001h		;cc0d   ; y "N"
	ld hl,(0d304h)		;cc10   ; 0xD304 ronda (guion_empieza)
	ex de,hl			;cc13
	ld hl,0cc1ah		;cc14
	jp guion_anade		;cc17   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1

; ----------------------------------------------------------------------
; DATOS guion_n: "N": fin de la cabecera del guion
;   0xcc1a..0xcc1c  (2 bytes)
DATA_guion_n:
	defb 04eh,000h	; cc1a

; ======================================================================
; CODIGO 0xcc1c..0xd098  (1148 bytes)
; ======================================================================


guion_anade:		; Anade el texto HL al guion de demostracion de la ronda DE (0 o 1; -1 ninguno) si cabe (500 bytes cada guion). Asi la demostracion pasa a ser la ultima partida jugada
	ld (0d30ch),hl		;cc1c   ; 0xD30C texto
	ex de,hl			;cc1f
	ld (0d30ah),hl		;cc20   ; 0xD30A ronda del guion
	ld l,c			;cc23   ; HL = BC
	ld h,b			;cc24
	ld (0d308h),hl		;cc25   ; 0xD308 largo del texto
	ld hl,(0d30ah)		;cc28   ; 0xD30A ronda del guion
	ld a,l			;cc2b
	and h			;cc2c
	inc a			;cc2d
	jp z,L_CC4F		;cc2e
	ld hl,(0d30ah)		;cc31   ; 0xD30A ronda del guion
	ld de,00002h		;cc34
	call c_cmp		;cc37   ; c_cmp: Compara HL con DE con signo
	jp c,L_CC46		;cc3a
	ld hl,00001h		;cc3d
	ld (0d306h),hl		;cc40   ; 0xD306 guion (0 o 1)
	jp L_CC55		;cc43
L_CC46:
	ld hl,(0d30ah)		;cc46   ; 0xD30A ronda del guion
	ld (0d306h),hl		;cc49   ; 0xD306 guion (0 o 1)
	jp L_CC55		;cc4c
L_CC4F:
	ld hl,00000h		;cc4f
	ld (0d306h),hl		;cc52   ; 0xD306 guion (0 o 1)
L_CC55:
	ld hl,(0d30ah)		;cc55   ; cabe: longitud + BC < 500
	ld a,l			;cc58
	and h			;cc59
	inc a			;cc5a
	jp z,L_CC9B		;cc5b
	ld de,001f4h		;cc5e
	ld hl,(0d308h)		;cc61   ; 0xD308 largo del texto
	ld a,e			;cc64   ; HL = DE - HL
	sub l			;cc65
	ld l,a			;cc66
	ld a,d			;cc67
	sbc a,h			;cc68
	ld h,a			;cc69
	push hl			;cc6a
	ld hl,(0d306h)		;cc6b   ; 0xD306 guion (0 o 1)
	ld de,001f4h		;cc6e
	call c_mul		;cc71   ; c_mul: Multiplicacion
	ld de,0b94ah		;cc74
	add hl,de			;cc77
	call c_strlen		;cc78   ; c_strlen: strlen(HL)
	pop de			;cc7b   ; quita de la pila el argumento que se le paso
	call c_cmp		;cc7c   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CC9B		;cc7f
	ld hl,(0d30ch)		;cc82   ; 0xD30C texto
	push hl			;cc85
	ld hl,(0d306h)		;cc86   ; 0xD306 guion (0 o 1)
	ld de,001f4h		;cc89
	call c_mul		;cc8c   ; c_mul: Multiplicacion
	ld de,0b94ah		;cc8f
	add hl,de			;cc92
	pop de			;cc93
	call c_strcat		;cc94   ; strcat
	ld hl,00001h		;cc97
	ret			;cc9a
L_CC9B:
	ld hl,00000h		;cc9b
	ret			;cc9e
pozo_nuevo:		; El pozo de la fase: si es nueva (DE = 1), HL filas de basura abajo, cada una con 3 a 7 casillas al azar de color al azar; si no (una fase superada), el pozo que quedo al acabar la anterior (copia en D188)
	ld (0d31ah),hl		;cc9f   ; 0xD31A filas de basura
	push de			;cca2
	ld de,00018h		;cca3
	ld hl,(0d31ah)		;cca6   ; 0xD31A filas de basura
	ld a,e			;cca9   ; HL = DE - HL
	sub l			;ccaa
	ld l,a			;ccab
	ld a,d			;ccac
	sbc a,h			;ccad
	ld h,a			;ccae
	ld (0d30eh),hl		;ccaf   ; 0xD30E primera fila de basura
	ld bc,00004h		;ccb2
L_CCB5:
	ld hl,00017h		;ccb5
	call c_cmp_bc		;ccb8   ; c_cmp_bc: Compara HL con BC con signo
	jp c,L_CD48		;ccbb
	push bc			;ccbe
	ld hl,00005h		;ccbf   ; casillas de la fila: rand(5) + 3
	call rand		;ccc2   ; rand: rand(HL) del juego
	inc hl			;ccc5
	inc hl			;ccc6
	inc hl			;ccc7
	ld (0d316h),hl		;ccc8   ; 0xD316 casillas que faltan
	ld hl,00009h		;cccb   ; de la columna 9 a la 0
	ld (0d318h),hl		;ccce   ; 0xD318 columna
	pop bc			;ccd1
L_CCD2:
	ld hl,(0d318h)		;ccd2   ; 0xD318 columna
	inc h			;ccd5   ; HL negativo?
	dec h			;ccd6
	jp m,L_CD44		;ccd7
	push bc			;ccda
	ld hl,00000h		;ccdb
	ld (0d314h),hl		;ccde   ; 0xD314 color
	ld hl,(0d30eh)		;cce1   ; 0xD30E primera fila de basura
	ex de,hl			;cce4
	ld l,c			;cce5   ; HL = BC
	ld h,b			;cce6
	call c_cmp		;cce7   ; c_cmp: Compara HL con DE con signo
	jp c,L_CD23		;ccea
	ld hl,(0d316h)		;cced   ; 0xD316 casillas que faltan
	ex de,hl			;ccf0
	ld hl,(0d318h)		;ccf1   ; 0xD318 columna
	call c_cmp		;ccf4   ; c_cmp: Compara HL con DE con signo
	jp c,L_CD12		;ccf7
	ld hl,00002h		;ccfa   ; si quedan mas casillas que columnas, a la fuerza; si no, a cara o cruz
	call rand		;ccfd   ; rand: rand(HL) del juego
	ld a,l			;cd00   ; HL = 0?
	or h			;cd01
	jp z,L_CD23		;cd02
	ld hl,(0d316h)		;cd05   ; 0xD316 casillas que faltan
	ex de,hl			;cd08
	ld hl,00000h		;cd09
	call c_cmp		;cd0c   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CD23		;cd0f
L_CD12:
	ld hl,00007h		;cd12   ; color: rand(7) + 1
	call rand		;cd15   ; rand: rand(HL) del juego
	inc hl			;cd18
	ld (0d314h),hl		;cd19   ; 0xD314 color
	ld hl,(0d316h)		;cd1c   ; 0xD316 casillas que faltan
	dec hl			;cd1f
	ld (0d316h),hl		;cd20   ; 0xD316 casillas que faltan
L_CD23:
	pop bc			;cd23
	ld hl,(0d314h)		;cd24   ; 0xD314 color
	ld a,l			;cd27
	ld l,c			;cd28   ; HL = BC
	ld h,b			;cd29
	add hl,hl			;cd2a   ; fila * 2
	ld e,l			;cd2b
	ld d,h			;cd2c
	add hl,hl			;cd2d   ; * 4
	add hl,hl			;cd2e   ; * 8
	add hl,de			;cd2f   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;cd30   ; el pozo (D098)
	add hl,de			;cd33   ; la fila
	ex de,hl			;cd34
	ld hl,(0d318h)		;cd35   ; 0xD318 columna
	add hl,de			;cd38
	ld (hl),a			;cd39
	ld hl,(0d318h)		;cd3a   ; 0xD318 columna
	dec hl			;cd3d
	ld (0d318h),hl		;cd3e   ; 0xD318 columna
	jp L_CCD2		;cd41
L_CD44:
	inc bc			;cd44
	jp L_CCB5		;cd45
L_CD48:
	pop de			;cd48
	ld a,e			;cd49
	or d			;cd4a
	ret nz			;cd4b
	ld hl,00000h		;cd4c   ; fase seguida: busca la primera fila no vacia de la copia
	ld (0d310h),hl		;cd4f   ; 0xD310 casilla (pozo_nuevo)
	ld hl,00004h		;cd52
	ld (0d312h),hl		;cd55   ; 0xD312 fila (pozo_nuevo)
L_CD58:
	ld hl,(0d312h)		;cd58   ; 0xD312 fila (pozo_nuevo)
	ex de,hl			;cd5b
	ld hl,(0d30eh)		;cd5c   ; 0xD30E primera fila de basura
	call c_cmp		;cd5f   ; c_cmp: Compara HL con DE con signo
	jp c,L_CDA2		;cd62
	ld hl,(0d310h)		;cd65   ; 0xD310 casilla (pozo_nuevo)
	ld a,l			;cd68   ; HL = 0?
	or h			;cd69
	jp nz,L_CDA2		;cd6a
	ld bc,00000h		;cd6d
L_CD70:
	ld l,c			;cd70   ; HL = BC
	ld h,b			;cd71
	ld de,0000ah		;cd72
	call c_cmp		;cd75   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CD98		;cd78
	ld hl,(0d312h)		;cd7b   ; 0xD312 fila (pozo_nuevo)
	add hl,hl			;cd7e   ; fila * 2
	ld e,l			;cd7f
	ld d,h			;cd80
	add hl,hl			;cd81   ; * 4
	add hl,hl			;cd82   ; * 8
	add hl,de			;cd83   ; fila * 10: 10 casillas por fila
	ld de,0d188h		;cd84   ; la copia del pozo (D188)
	add hl,de			;cd87   ; la fila
	add hl,bc			;cd88
	ld l,(hl)			;cd89
	ld h,000h		;cd8a
	ld (0d310h),hl		;cd8c   ; 0xD310 casilla (pozo_nuevo)
	ld a,l			;cd8f   ; HL = 0?
	or h			;cd90
	jp nz,L_CD98		;cd91
	inc bc			;cd94
	jp L_CD70		;cd95
L_CD98:
	ld hl,(0d312h)		;cd98   ; 0xD312 fila (pozo_nuevo)
	inc hl			;cd9b
	ld (0d312h),hl		;cd9c   ; 0xD312 fila (pozo_nuevo)
	jp L_CD58		;cd9f
L_CDA2:
	ld hl,(0d30eh)		;cda2   ; y la copia al pozo
	ld c,l			;cda5   ; BC = HL
	ld b,h			;cda6
	ld hl,(0d312h)		;cda7   ; 0xD312 fila (pozo_nuevo)
	dec hl			;cdaa
	ld (0d312h),hl		;cdab   ; 0xD312 fila (pozo_nuevo)
L_CDAE:
	ld hl,00017h		;cdae
	call c_cmp_bc		;cdb1   ; c_cmp_bc: Compara HL con BC con signo
	ret c			;cdb4
	ld hl,(0d312h)		;cdb5   ; 0xD312 fila (pozo_nuevo)
	ex de,hl			;cdb8
	ld hl,00017h		;cdb9
	call c_cmp		;cdbc   ; c_cmp: Compara HL con DE con signo
	ret c			;cdbf
	ld hl,00000h		;cdc0
	ld (0d318h),hl		;cdc3   ; 0xD318 columna
L_CDC6:
	ld hl,(0d318h)		;cdc6   ; 0xD318 columna
	ld de,0000ah		;cdc9
	call c_cmp		;cdcc   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CE01		;cdcf
	ld hl,(0d312h)		;cdd2   ; 0xD312 fila (pozo_nuevo)
	add hl,hl			;cdd5   ; fila * 2
	ld e,l			;cdd6
	ld d,h			;cdd7
	add hl,hl			;cdd8   ; * 4
	add hl,hl			;cdd9   ; * 8
	add hl,de			;cdda   ; fila * 10: 10 casillas por fila
	ld de,0d188h		;cddb   ; la copia del pozo (D188)
	add hl,de			;cdde   ; la fila
	ex de,hl			;cddf
	ld hl,(0d318h)		;cde0   ; 0xD318 columna
	add hl,de			;cde3
	ld a,(hl)			;cde4
	ld l,c			;cde5   ; HL = BC
	ld h,b			;cde6
	add hl,hl			;cde7   ; fila * 2
	ld e,l			;cde8
	ld d,h			;cde9
	add hl,hl			;cdea   ; * 4
	add hl,hl			;cdeb   ; * 8
	add hl,de			;cdec   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;cded   ; el pozo (D098)
	add hl,de			;cdf0   ; la fila
	ex de,hl			;cdf1
	ld hl,(0d318h)		;cdf2   ; 0xD318 columna
	add hl,de			;cdf5
	ld (hl),a			;cdf6
	ld hl,(0d318h)		;cdf7   ; 0xD318 columna
	inc hl			;cdfa
	ld (0d318h),hl		;cdfb   ; 0xD318 columna
	jp L_CDC6		;cdfe
L_CE01:
	inc bc			;ce01
	ld hl,(0d312h)		;ce02   ; 0xD312 fila (pozo_nuevo)
	inc hl			;ce05
	ld (0d312h),hl		;ce06   ; 0xD312 fila (pozo_nuevo)
	jp L_CDAE		;ce09
pozo_guarda:		; Copia el pozo (filas 4 a 0x17) en D188: lo que se repone al empezar la fase siguiente
	ld bc,00004h		;ce0c
L_CE0F:
	ld hl,00017h		;ce0f
	call c_cmp_bc		;ce12   ; c_cmp_bc: Compara HL con BC con signo
	ret c			;ce15
	ld hl,00000h		;ce16
	ld (0d31ch),hl		;ce19   ; 0xD31C columna (pozo_guarda)
L_CE1C:
	ld hl,(0d31ch)		;ce1c   ; 0xD31C columna (pozo_guarda)
	ld de,0000ah		;ce1f
	call c_cmp		;ce22   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CE56		;ce25
	ld l,c			;ce28   ; HL = BC
	ld h,b			;ce29
	add hl,hl			;ce2a   ; fila * 2
	ld e,l			;ce2b
	ld d,h			;ce2c
	add hl,hl			;ce2d   ; * 4
	add hl,hl			;ce2e   ; * 8
	add hl,de			;ce2f   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;ce30   ; el pozo (D098)
	add hl,de			;ce33   ; la fila
	ex de,hl			;ce34
	ld hl,(0d31ch)		;ce35   ; 0xD31C columna (pozo_guarda)
	add hl,de			;ce38
	ld a,(hl)			;ce39
	ld l,c			;ce3a   ; HL = BC
	ld h,b			;ce3b
	add hl,hl			;ce3c   ; fila * 2
	ld e,l			;ce3d
	ld d,h			;ce3e
	add hl,hl			;ce3f   ; * 4
	add hl,hl			;ce40   ; * 8
	add hl,de			;ce41   ; fila * 10: 10 casillas por fila
	ld de,0d188h		;ce42   ; la copia del pozo (D188)
	add hl,de			;ce45   ; la fila
	ex de,hl			;ce46
	ld hl,(0d31ch)		;ce47   ; 0xD31C columna (pozo_guarda)
	add hl,de			;ce4a
	ld (hl),a			;ce4b
	ld hl,(0d31ch)		;ce4c   ; 0xD31C columna (pozo_guarda)
	inc hl			;ce4f
	ld (0d31ch),hl		;ce50   ; 0xD31C columna (pozo_guarda)
	jp L_CE1C		;ce53
L_CE56:
	inc bc			;ce56
	jp L_CE0F		;ce57
demostracion:		; Juega el guion HL: ronda, fase y basura de la cabecera; luego cada letra con las mismas rutinas del juego (T girar, L/R mover, D dejar caer, + bajar, S fijar, cifras pieza nueva, N repintar, X fin). Para y vuelve 1 si se pulsa algo
	ld (0d326h),hl		;ce5a   ; 0xD326 puntero del guion
	ld hl,00000h		;ce5d
	call pantalla_partida		;ce60   ; pantalla_partida: Pone la pantalla de la partida (si no estaba
	ld bc,00000h		;ce63   ; el pozo vacio
	push bc			;ce66
	ld de,00001h		;ce67
	ld hl,00000h		;ce6a
	call pozo_nuevo		;ce6d   ; pozo_nuevo: El pozo de la fase
	ld hl,(0d326h)		;ce70   ; la cifra de la ronda
	ld a,(hl)			;ce73
	inc hl			;ce74
	ld (0d326h),hl		;ce75   ; 0xD326 puntero del guion
	add a,0d0h		;ce78
	ld l,a			;ce7a
	ld h,000h		;ce7b
	ld c,l			;ce7d   ; BC = HL
	ld b,h			;ce7e
	push bc			;ce7f
	ld hl,(0d326h)		;ce80   ; la de la fase
	ld a,(hl)			;ce83
	inc hl			;ce84
	ld (0d326h),hl		;ce85   ; 0xD326 puntero del guion
	add a,0d0h		;ce88
	ld l,a			;ce8a
	ld h,000h		;ce8b
	ld e,l			;ce8d   ; DE = HL
	ld d,h			;ce8e
	ld l,c			;ce8f   ; HL = BC
	ld h,b			;ce90
	call marcador_ronda		;ce91   ; ronda y fase en pantalla
	pop hl			;ce94
	add hl,hl			;ce95
	ld de,0b7a6h		;ce96
	add hl,de			;ce99
	ld e,(hl)			;ce9a   ; DE = la palabra de (HL)
	inc hl			;ce9b
	ld d,(hl)			;ce9c
	ld hl,00017h		;ce9d
	ld a,l			;cea0
	sub e			;cea1
	ld l,a			;cea2
	ld a,h			;cea3
	sbc a,d			;cea4
	ld h,a			;cea5
	ld (0d31eh),hl		;cea6   ; 0xD31E Y (demostracion)
	pop bc			;cea9
L_CEAA:
	ld hl,(0d326h)		;ceaa   ; la basura de la cabecera, hasta la N
	ld a,(hl)			;cead
	cp 04eh		;ceae
	jp z,L_CEFF		;ceb0
	ld hl,(0d31eh)		;ceb3   ; 0xD31E Y (demostracion)
	ld de,00017h		;ceb6
	call c_cmp		;ceb9   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CEFF		;cebc
	ld hl,(0d31eh)		;cebf   ; 0xD31E Y (demostracion)
	inc hl			;cec2
	ld (0d31eh),hl		;cec3   ; 0xD31E Y (demostracion)
	ld hl,00000h		;cec6
	ld (0d320h),hl		;cec9   ; 0xD320 X (demostracion)
L_CECC:
	ld hl,(0d320h)		;cecc   ; 0xD320 X (demostracion)
	ld de,0000ah		;cecf
	call c_cmp		;ced2   ; c_cmp: Compara HL con DE con signo
	jp nc,L_CEAA		;ced5
	ld hl,(0d326h)		;ced8   ; 0xD326 puntero del guion
	ld a,(hl)			;cedb
	inc hl			;cedc
	ld (0d326h),hl		;cedd   ; 0xD326 puntero del guion
	add a,0d0h		;cee0
	ld hl,(0d31eh)		;cee2   ; 0xD31E Y (demostracion)
	add hl,hl			;cee5   ; fila * 2
	ld e,l			;cee6
	ld d,h			;cee7
	add hl,hl			;cee8   ; * 4
	add hl,hl			;cee9   ; * 8
	add hl,de			;ceea   ; fila * 10: 10 casillas por fila
	ld de,0d098h		;ceeb   ; el pozo (D098)
	add hl,de			;ceee   ; la fila
	ex de,hl			;ceef
	ld hl,(0d320h)		;cef0   ; 0xD320 X (demostracion)
	add hl,de			;cef3
	ld (hl),a			;cef4
	ld hl,(0d320h)		;cef5   ; 0xD320 X (demostracion)
	inc hl			;cef8
	ld (0d320h),hl		;cef9   ; 0xD320 X (demostracion)
	jp L_CECC		;cefc
L_CEFF:
	ld hl,(0d326h)		;ceff   ; la letra del guion
	ld a,(hl)			;cf02
	inc hl			;cf03
	ld (0d326h),hl		;cf04   ; 0xD326 puntero del guion
	cp 054h		;cf07   ; T
	jp z,L_CF36		;cf09
	cp 04ch		;cf0c   ; L
	jp z,L_CF57		;cf0e
	cp 052h		;cf11   ; R
	jp z,L_CF7D		;cf13
	cp 044h		;cf16   ; D
	jp z,L_CFA3		;cf18
	cp 02bh		;cf1b   ; +
	jp z,L_CFC4		;cf1d
	or a			;cf20   ; 0: fin
	jp z,L_CFE9		;cf21
	cp 058h		;cf24   ; X: fin
	jp z,L_CFE9		;cf26
	cp 053h		;cf29   ; S
	jp z,L_CFEF		;cf2b
	cp 04eh		;cf2e   ; N
	jp z,L_D016		;cf30
	jp L_D027		;cf33   ; si no, una cifra: pieza nueva
L_CF36:
	push bc			;cf36   ; T: girar
	ld hl,0ffffh		;cf37   ; 0xFFFF variable de pagina0_pon
	push hl			;cf3a
	ld hl,(0d31eh)		;cf3b   ; 0xD31E Y (demostracion)
	push hl			;cf3e
	ld hl,(0d320h)		;cf3f   ; 0xD320 X (demostracion)
	ld c,l			;cf42   ; BC = HL
	ld b,h			;cf43
	ld hl,(0d322h)		;cf44   ; 0xD322 giro (demostracion)
	ex de,hl			;cf47
	ld hl,(0d324h)		;cf48   ; 0xD324 pieza (demostracion)
	call girar		;cf4b   ; girar: Gira la pieza HL (giro DE + 1, de 3 a 0) si cabe en X BC, Y arg
	pop bc			;cf4e   ; quita de la pila el argumento que se le paso
	pop bc			;cf4f
	ld (0d322h),hl		;cf50   ; 0xD322 giro (demostracion)
	pop bc			;cf53
	jp L_D06F		;cf54
L_CF57:
	push bc			;cf57   ; L: mover a la izquierda
	ld hl,0ffffh		;cf58   ; 0xFFFF variable de pagina0_pon
	push hl			;cf5b
	ld hl,0ffffh		;cf5c   ; 0xFFFF variable de pagina0_pon
	push hl			;cf5f
	ld hl,(0d31eh)		;cf60   ; 0xD31E Y (demostracion)
	push hl			;cf63
	ld hl,(0d320h)		;cf64   ; 0xD320 X (demostracion)
	ld c,l			;cf67   ; BC = HL
	ld b,h			;cf68
	ld hl,(0d322h)		;cf69   ; 0xD322 giro (demostracion)
	ex de,hl			;cf6c
	ld hl,(0d324h)		;cf6d   ; 0xD324 pieza (demostracion)
	call mover		;cf70   ; mover: Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe
	pop bc			;cf73   ; quita de la pila el argumento que se le paso
	pop bc			;cf74
	pop bc			;cf75
	ld (0d320h),hl		;cf76   ; 0xD320 X (demostracion)
	pop bc			;cf79
	jp L_D06F		;cf7a
L_CF7D:
	push bc			;cf7d   ; R: a la derecha
	ld hl,0ffffh		;cf7e   ; 0xFFFF variable de pagina0_pon
	push hl			;cf81
	ld hl,00001h		;cf82
	push hl			;cf85
	ld hl,(0d31eh)		;cf86   ; 0xD31E Y (demostracion)
	push hl			;cf89
	ld hl,(0d320h)		;cf8a   ; 0xD320 X (demostracion)
	ld c,l			;cf8d   ; BC = HL
	ld b,h			;cf8e
	ld hl,(0d322h)		;cf8f   ; 0xD322 giro (demostracion)
	ex de,hl			;cf92
	ld hl,(0d324h)		;cf93   ; 0xD324 pieza (demostracion)
	call mover		;cf96   ; mover: Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe
	pop bc			;cf99   ; quita de la pila el argumento que se le paso
	pop bc			;cf9a
	pop bc			;cf9b
	ld (0d320h),hl		;cf9c   ; 0xD320 X (demostracion)
	pop bc			;cf9f
	jp L_D06F		;cfa0
L_CFA3:
	push bc			;cfa3   ; D: dejar caer
	ld hl,(0d31eh)		;cfa4   ; 0xD31E Y (demostracion)
	push hl			;cfa7
	ld hl,(0d320h)		;cfa8   ; 0xD320 X (demostracion)
	ld c,l			;cfab   ; BC = HL
	ld b,h			;cfac
	ld hl,(0d322h)		;cfad   ; 0xD322 giro (demostracion)
	ex de,hl			;cfb0
	ld hl,(0d324h)		;cfb1   ; 0xD324 pieza (demostracion)
	call dejar_caer		;cfb4   ; dejar_caer: Busca cuantas filas puede bajar la pieza (C70E fila a fila), sonido 3, la borra,
	pop bc			;cfb7   ; quita de la pila el argumento que se le paso
	ex de,hl			;cfb8
	ld hl,(0d31eh)		;cfb9   ; 0xD31E Y (demostracion)
	add hl,de			;cfbc
	ld (0d31eh),hl		;cfbd   ; 0xD31E Y (demostracion)
	pop bc			;cfc0
	jp L_D06F		;cfc1
L_CFC4:
	push bc			;cfc4   ; +: bajar una fila
	ld hl,0ffffh		;cfc5   ; 0xFFFF variable de pagina0_pon
	push hl			;cfc8
	ld hl,(0d31eh)		;cfc9   ; 0xD31E Y (demostracion)
	push hl			;cfcc
	ld hl,(0d320h)		;cfcd   ; 0xD320 X (demostracion)
	ld c,l			;cfd0   ; BC = HL
	ld b,h			;cfd1
	ld hl,(0d322h)		;cfd2   ; 0xD322 giro (demostracion)
	ex de,hl			;cfd5
	ld hl,(0d324h)		;cfd6   ; 0xD324 pieza (demostracion)
	call bajar		;cfd9   ; bajar: Baja la pieza una fila si cabe ("+" al guion) y vuelve 0
	pop bc			;cfdc   ; quita de la pila el argumento que se le paso
	pop bc			;cfdd
	ld hl,(0d31eh)		;cfde   ; 0xD31E Y (demostracion)
	inc hl			;cfe1
	ld (0d31eh),hl		;cfe2   ; 0xD31E Y (demostracion)
	pop bc			;cfe5
	jp L_D06F		;cfe6
L_CFE9:
	ld bc,00001h		;cfe9   ; 0 o X: fin
	jp L_D06F		;cfec
L_CFEF:
	push bc			;cfef   ; S: fijar
	ld hl,(0d31eh)		;cff0   ; 0xD31E Y (demostracion)
	push hl			;cff3
	ld hl,(0d320h)		;cff4   ; 0xD320 X (demostracion)
	ld c,l			;cff7   ; BC = HL
	ld b,h			;cff8
	ld hl,(0d322h)		;cff9   ; 0xD322 giro (demostracion)
	ex de,hl			;cffc
	ld hl,(0d324h)		;cffd   ; 0xD324 pieza (demostracion)
	add hl,hl			;d000   ; pieza * 4
	add hl,hl			;d001
	add hl,de			;d002   ; + giro: una de las 28 entradas
	add hl,hl			;d003   ; palabras
	ld de,0b912h		;d004   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;d007
	ld e,(hl)			;d008   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;d009
	ld d,(hl)			;d00a
	ld hl,(0d324h)		;d00b   ; 0xD324 pieza (demostracion)
	call fija		;d00e   ; fija: Escribe la pieza (pieza + 1) en las casillas del pozo D098 y repinta sus filas (
	pop bc			;d011   ; quita de la pila el argumento que se le paso
	pop bc			;d012
	jp L_D06F		;d013
L_D016:
	push bc			;d016   ; N: repinta el pozo
	ld bc,0d0c0h		;d017
	ld de,00017h		;d01a
	ld hl,00004h		;d01d
	call repinta		;d020   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
	pop bc			;d023   ; quita de la pila el argumento que se le paso
	jp L_D06F		;d024
L_D027:
	push bc			;d027   ; una cifra: pieza nueva (y la siguiente cifra, su giro) en X 3, Y 4
	add a,0d0h		;d028
	ld l,a			;d02a
	ld h,000h		;d02b
	ld (0d324h),hl		;d02d   ; 0xD324 pieza (demostracion)
	ld hl,(0d326h)		;d030   ; 0xD326 puntero del guion
	ld a,(hl)			;d033
	inc hl			;d034
	ld (0d326h),hl		;d035   ; 0xD326 puntero del guion
	add a,0d0h		;d038
	ld l,a			;d03a
	ld h,000h		;d03b
	ld (0d322h),hl		;d03d   ; 0xD322 giro (demostracion)
	ld hl,00003h		;d040
	ld (0d320h),hl		;d043   ; 0xD320 X (demostracion)
	ld hl,00004h		;d046
	ld (0d31eh),hl		;d049   ; 0xD31E Y (demostracion)
	ld hl,(0d324h)		;d04c   ; 0xD324 pieza (demostracion)
	inc hl			;d04f
	push hl			;d050
	ld hl,(0d322h)		;d051   ; 0xD322 giro (demostracion)
	ex de,hl			;d054
	ld hl,(0d324h)		;d055   ; 0xD324 pieza (demostracion)
	add hl,hl			;d058   ; pieza * 4
	add hl,hl			;d059
	add hl,de			;d05a   ; + giro: una de las 28 entradas
	add hl,hl			;d05b   ; palabras
	ld de,0b912h		;d05c   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;d05f
	ld c,(hl)			;d060   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;d061
	ld b,(hl)			;d062
	ld hl,(0d31eh)		;d063   ; 0xD31E Y (demostracion)
	ex de,hl			;d066
	ld hl,(0d320h)		;d067   ; 0xD320 X (demostracion)
	call pinta_pieza		;d06a   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;d06d   ; quita de la pila el argumento que se le paso
	pop bc			;d06e
L_D06F:
	push bc			;d06f   ; entre letra y letra: una espera (6) y mira el teclado
	call tecla_alguna		;d070   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	push hl			;d073
	ld hl,00006h		;d074
	call espera		;d077   ; espera: Espera ocupada
	pop hl			;d07a
	ld a,l			;d07b
	or h			;d07c
	call z,tecla_alguna		;d07d   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	push hl			;d080
	call lineas		;d081   ; las lineas completas, como en la partida
	pop hl			;d084
	pop bc			;d085
	ld a,c			;d086   ; BC = 0?
	or b			;d087
	jp nz,L_D090		;d088
	ld a,l			;d08b   ; HL = 0?
	or h			;d08c
	jp z,L_CEFF		;d08d
L_D090:
	push hl			;d090
	ld a,l			;d091
	or h			;d092
	call nz,vacia_952e		;d093   ; una tecla: corta (952E)
	pop hl			;d096
	ret			;d097

; ----------------------------------------------------------------------
; DATOS pozo: El pozo: 24 filas (0-0x17) de 10 casillas; 0 vacia, 1-7 el color
;   (la pieza + 1, o uno al azar en la basura). Se juega de la fila 4 a la
;   0x17
;   0xd098..0xd188  (240 bytes)
DATA_pozo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d098  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d108  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d118  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d128  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d138  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d148  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d158  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d168  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d178  ................

; ----------------------------------------------------------------------
; DATOS pozo_copia: La copia del pozo al acabar una fase (pozo_guarda), 24
;   filas de 10
;   0xd188..0xd278  (240 bytes)
DATA_pozo_copia:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d188  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d198  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d208  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d218  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d228  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d238  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d248  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d258  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d268  ................

; ----------------------------------------------------------------------
; DATOS vars_partida: Las variables de la partida (D276-D2AC:
;   tools/variables.py) y las de las funciones del pozo y del guion
;   (D2AE-D326)
;   0xd278..0xd328  (176 bytes)
DATA_vars_partida:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d278  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d288  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d298  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d2a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d2b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d2c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d2d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d2e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d2f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d308  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d318  ................

; ======================================================================
; CODIGO 0xd328..0xd3f8  (208 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Numeros a texto, presentacion, final y fundidos =====
; ----------------------------------------------------------------------
numero_texto:		; Escribe el numero BC en el texto DE: decimal de 5 cifras (H = 0) o hexadecimal de 4 (bit 2); quita los ceros de delante (bit 0 a 0) o los junta a la izquierda (bit 1)
	pop ix		;d328   ; IX = la direccion de vuelta
	ld b,h			;d32a   ; BC = el numero
	ld c,l			;d32b
	pop hl			;d32c
	push ix		;d32d
	ld ix,0fffdh		;d32f   ; tres bytes en la pila: modo, destino
	add ix,sp		;d333
	ld sp,ix		;d335
	ld (ix+000h),c		;d337   ; el modo (H)
	ld (ix+001h),e		;d33a   ; el texto de destino
	ld (ix+002h),d		;d33d
	push de			;d340
	pop iy		;d341
	bit 2,(ix+000h)		;d343   ; bit 2: hexadecimal
	jr nz,L_D34F		;d347
	call a_decimal		;d349   ; si no, decimal
	jp L_D352		;d34c
L_D34F:
	call a_hexa		;d34f   ; a_hexa: "0" y 4 cifras hexadecimales de HL
L_D352:
	ld (iy+001h),000h		;d352   ; el 0 del final
	bit 0,(ix+000h)		;d356   ; bit 0 a 0: ceros de delante a espacios
	call z,sin_ceros		;d35a   ; sin_ceros: Cambia los ceros de delante por espacios (4 como mucho)
	bit 1,(ix+000h)		;d35d   ; bit 1: a la izquierda
	call nz,a_la_izquierda		;d361   ; a_la_izquierda: Quita los espacios de delante corriendo el texto
	ld ix,00003h		;d364   ; quita los tres bytes de la pila
	add ix,sp		;d368
	ld sp,ix		;d36a
	ret			;d36c
a_decimal:		; Las 5 cifras decimales de HL (restando 10000, 1000, 100, 10)
	ld de,02710h		;d36d
	call cifra		;d370   ; cifra: Cuantas veces cabe DE en HL
	ld de,003e8h		;d373
	call cifra		;d376   ; cifra: Cuantas veces cabe DE en HL
	ld de,00064h		;d379
	call cifra		;d37c   ; cifra: Cuantas veces cabe DE en HL
	ld e,00ah		;d37f
	call cifra		;d381   ; cifra: Cuantas veces cabe DE en HL
	ld a,030h		;d384
	add a,l			;d386
	ld (iy+000h),a		;d387
	ret			;d38a
a_hexa:		; "0" y 4 cifras hexadecimales de HL
	ld (iy+000h),030h		;d38b
	inc iy		;d38f
	ld de,01000h		;d391
	call cifra		;d394   ; cifra: Cuantas veces cabe DE en HL
	ld de,00100h		;d397
	call cifra		;d39a   ; cifra: Cuantas veces cabe DE en HL
	ld de,00010h		;d39d
	call cifra		;d3a0   ; cifra: Cuantas veces cabe DE en HL
	ld b,l			;d3a3
	call cifra_pon		;d3a4   ; cifra_pon: La cifra B en texto (0-9, A-F)
	dec iy		;d3a7
	ret			;d3a9
cifra:		; Cuantas veces cabe DE en HL: una cifra
	ld b,000h		;d3aa
	xor a			;d3ac
L_D3AD:
	sbc hl,de		;d3ad
	jr c,L_D3B5		;d3af
	inc b			;d3b1
	jp L_D3AD		;d3b2
L_D3B5:
	add hl,de			;d3b5
	call cifra_pon		;d3b6   ; cifra_pon: La cifra B en texto (0-9, A-F)
	ret			;d3b9
cifra_pon:		; La cifra B en texto (0-9, A-F)
	ld a,030h		;d3ba
	add a,b			;d3bc
	cp 03ah		;d3bd
	jr c,L_D3C3		;d3bf
	add a,007h		;d3c1
L_D3C3:
	ld (iy+000h),a		;d3c3
	inc iy		;d3c6
	ret			;d3c8
sin_ceros:		; Cambia los ceros de delante por espacios (4 como mucho)
	ld l,(ix+001h)		;d3c9
	ld h,(ix+002h)		;d3cc
	ld b,004h		;d3cf
L_D3D1:
	ld a,(hl)			;d3d1   ; un "0" de delante
	cp 030h		;d3d2
	jr nz,L_D3DB		;d3d4
	ld (hl),020h		;d3d6   ; a espacio
	inc hl			;d3d8
	djnz L_D3D1		;d3d9
L_D3DB:
	ret			;d3db
a_la_izquierda:		; Quita los espacios de delante corriendo el texto
	ld l,(ix+001h)		;d3dc
	ld h,(ix+002h)		;d3df
	ld b,004h		;d3e2
L_D3E4:
	ld a,(hl)			;d3e4   ; los espacios de delante
	cp 020h		;d3e5
	jr nz,L_D3EC		;d3e7
	inc hl			;d3e9
	djnz L_D3E4		;d3ea
L_D3EC:
	ld e,(ix+001h)		;d3ec   ; el texto corrido al principio (6 bytes)
	ld d,(ix+002h)		;d3ef
	ld bc,00006h		;d3f2
	ldir		;d3f5
	ret			;d3f7

; ----------------------------------------------------------------------
; DATOS tecla_arranque: D3F8 sin uso; D3FA: 1 si habia una tecla pulsada al
;   encender (abre la prueba de sonido)
;   0xd3f8..0xd3fc  (4 bytes)
DATA_tecla_arranque:
	defb 000h,000h,001h,000h	; d3f8

; ======================================================================
; CODIGO 0xd3fc..0xd8e7  (1259 bytes)
; ======================================================================


vacia_d3fc:		; `ret`: main la llama al empezar
	ret			;d3fc
presentacion:		; La presentacion: la primera vez, los derechos (D929, 19 lineas); luego la imagen del titulo con su musica y los creditos pasando; si al encender habia una tecla, antes la prueba de sonido. Vuelve 1 si se pulsa algo
	ld hl,00000h		;d3fd
	ld (0dc8ch),hl		;d400   ; 0xDC8C argumento de presentacion
	jp L_D40D		;d403
L_D406:
	ld hl,(0dc8ch)		;d406   ; 0xDC8C argumento de presentacion
	inc hl			;d409
	ld (0dc8ch),hl		;d40a   ; 0xDC8C argumento de presentacion
L_D40D:
	ld de,(0dc8ch)		;d40d   ; la puntuacion a 0
	ld hl,0000bh		;d411
	call c_ugt		;d414   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D430		;d417
	ld hl,00000h		;d41a
	ld de,(09408h)		;d41d   ; 0x9408 puntero a las cifras de la puntuacion (940A)
	push hl			;d421
	push de			;d422
	ld hl,(0dc8ch)		;d423   ; 0xDC8C argumento de presentacion
	add hl,hl			;d426
	pop de			;d427
	add hl,de			;d428
	pop de			;d429
	ld (hl),e			;d42a
	inc hl			;d42b
	ld (hl),d			;d42c
	jp L_D406		;d42d
L_D430:
	ld hl,00000h		;d430
	call puntos_suma		;d433   ; puntos_suma: Suma HL a la puntuacion
	ld hl,01000h		;d436
	ld (0dc96h),hl		;d439   ; 0xDC96 variable de presentacion
	ld hl,00000h		;d43c
	ld (0dc92h),hl		;d43f   ; 0xDC92 variable de presentacion
	ld (0dc94h),hl		;d442   ; 0xDC94 variable de presentacion
	ld hl,(0d927h)		;d445   ; la primera vez (D927): la pantalla de los derechos
	ld a,h			;d448
	or l			;d449
	jp z,L_D4B1		;d44a
	ld hl,000c8h		;d44d
	call espera_o_tecla		;d450   ; espera_o_tecla: Espera HL * 100 vueltas
	call fundido_salida		;d453   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	ld hl,00000h		;d456
	ld (0d927h),hl		;d459   ; 0xD927 variable de presentacion
	xor a			;d45c
	call borra_pagina0		;d45d   ; borra_pagina0: HMMV de toda la pagina 0 con el byte A (512 x 212 = 0x200 x 0xD4)
	ld hl,00000h		;d460
	ld (0dc98h),hl		;d463   ; 0xDC98 variable de presentacion
	jp L_D470		;d466
L_D469:
	ld hl,(0dc98h)		;d469   ; 0xDC98 variable de presentacion
	inc hl			;d46c
	ld (0dc98h),hl		;d46d   ; 0xDC98 variable de presentacion
L_D470:
	ld de,(0dc98h)		;d470   ; las 19 lineas de D929
	ld hl,00012h		;d474
	call c_ugt		;d477   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D49F		;d47a
	ld hl,00000h		;d47d
	push hl			;d480
	ld hl,(0dc98h)		;d481   ; 0xDC98 variable de presentacion
	inc hl			;d484
	inc hl			;d485
	push hl			;d486
	ld hl,(0d929h)		;d487   ; 0xD929 variable de presentacion
	push hl			;d48a
	ld hl,(0dc98h)		;d48b   ; 0xDC98 variable de presentacion
	add hl,hl			;d48e
	pop de			;d48f
	add hl,de			;d490
	ld a,(hl)			;d491   ; HL = la palabra de (HL)
	inc hl			;d492
	ld h,(hl)			;d493
	ld l,a			;d494
	ld de,0000fh		;d495
	ex de,hl			;d498
	call texto7		;d499   ; texto7: Pinta la cadena DE con letras de 7 puntos (9237)
	jp L_D469		;d49c
L_D49F:
	ld hl,00000h		;d49f
	ld (09422h),hl		;d4a2   ; 0x9422 cancion
	ld hl,0d907h		;d4a5
	call fundido_entrada		;d4a8   ; fundido_entrada: Pone la musica de 9422, enciende la pantalla y lleva la paleta de trabajo hasta
	ld hl,001f4h		;d4ab
	call espera_vueltas		;d4ae   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
L_D4B1:
	ld hl,00001h		;d4b1   ; la cancion 1 (TITLE)
	ld (09422h),hl		;d4b4   ; 0x9422 cancion
	call fundido_salida		;d4b7   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	ld de,00006h		;d4ba
	ld hl,00016h		;d4bd
	call imagen_titulo		;d4c0   ; la imagen del titulo
	ld hl,(0d3fah)		;d4c3   ; una tecla al encender?
	ld a,h			;d4c6
	or l			;d4c7
	jp z,L_D4F4		;d4c8
	ld hl,00000h		;d4cb
	ld (09422h),hl		;d4ce   ; 0x9422 cancion
	ld hl,0d907h		;d4d1
	call fundido_entrada		;d4d4   ; fundido_entrada: Pone la musica de 9422, enciende la pantalla y lleva la paleta de trabajo hasta
	call prueba_sonido		;d4d7   ; la prueba de sonido
	ld hl,00001h		;d4da
	push hl			;d4dd
	ld hl,00011h		;d4de
	push hl			;d4e1
	ld de,0001eh		;d4e2
	ld hl,00003h		;d4e5
	call ventana_marco		;d4e8   ; ventana_marco: Un recuadro
	ld hl,00000h		;d4eb
	ld (0d3fah),hl		;d4ee   ; 0xD3FA tecla al arrancar
	jp L_D50B		;d4f1
L_D4F4:
	ld hl,00001h		;d4f4
	push hl			;d4f7
	ld hl,00011h		;d4f8
	push hl			;d4fb
	ld de,0001eh		;d4fc
	ld hl,00003h		;d4ff
	call ventana_marco		;d502   ; ventana_marco: Un recuadro
	ld hl,0d907h		;d505
	call fundido_entrada		;d508   ; fundido_entrada: Pone la musica de 9422, enciende la pantalla y lleva la paleta de trabajo hasta
L_D50B:
	ld hl,00016h		;d50b   ; los creditos (DB11) pasando en la ventana, de 7 en 7 lineas
	ld (09420h),hl		;d50e   ; 0x9420 pantalla puesta
	ld hl,00000h		;d511
	ld (0dc8ch),hl		;d514   ; 0xDC8C argumento de presentacion
	jp L_D521		;d517
L_D51A:
	ld hl,(0dc8ch)		;d51a   ; 0xDC8C argumento de presentacion
	inc hl			;d51d
	ld (0dc8ch),hl		;d51e   ; 0xDC8C argumento de presentacion
L_D521:
	ld de,(0dc8ch)		;d521   ; 0xDC8C argumento de presentacion
	ld hl,00006h		;d525
	call c_ugt		;d528   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D688		;d52b
	ld hl,00000h		;d52e
	ld (0dc90h),hl		;d531   ; 0xDC90 variable de presentacion
	jp L_D53E		;d534
L_D537:
	ld hl,(0dc90h)		;d537   ; 0xDC90 variable de presentacion
	inc hl			;d53a
	ld (0dc90h),hl		;d53b   ; 0xDC90 variable de presentacion
L_D53E:
	ld de,(0dc90h)		;d53e   ; 0xDC90 variable de presentacion
	ld hl,00004h		;d542
	call c_ugt		;d545   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D5BB		;d548
	ld hl,00000h		;d54b
	ld (0dc8eh),hl		;d54e   ; 0xDC8E variable de presentacion
	jp L_D55B		;d551
L_D554:
	ld hl,(0dc8eh)		;d554   ; 0xDC8E variable de presentacion
	inc hl			;d557
	ld (0dc8eh),hl		;d558   ; 0xDC8E variable de presentacion
L_D55B:
	ld hl,(0dc8eh)		;d55b   ; 0xDC8E variable de presentacion
	push hl			;d55e
	ld de,(0db11h)		;d55f   ; 0xDB11 variable de presentacion
	ld hl,(0dc8ch)		;d563   ; 0xDC8C argumento de presentacion
	add hl,de			;d566
	ld l,(hl)			;d567
	ld h,000h		;d568
	pop de			;d56a
	call c_ugt		;d56b   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D5A3		;d56e
	ld hl,00001h		;d571
	push hl			;d574
	ld de,00012h		;d575
	ld hl,(0dc8eh)		;d578   ; 0xDC8E variable de presentacion
	add hl,de			;d57b
	push hl			;d57c
	ld hl,(0db1ch)		;d57d   ; 0xDB1C variable de presentacion
	push hl			;d580
	ld de,(0dc92h)		;d581   ; 0xDC92 variable de presentacion
	ld hl,(0dc8eh)		;d585   ; 0xDC8E variable de presentacion
	add hl,de			;d588
	add hl,hl			;d589
	pop de			;d58a
	add hl,de			;d58b
	ld a,(hl)			;d58c   ; HL = la palabra de (HL)
	inc hl			;d58d
	ld h,(hl)			;d58e
	ld l,a			;d58f
	push hl			;d590
	ld de,(0db0bh)		;d591   ; 0xDB0B variable de presentacion
	ld hl,(0dc90h)		;d595   ; 0xDC90 variable de presentacion
	add hl,de			;d598
	ld l,(hl)			;d599
	ld h,000h		;d59a
	pop de			;d59c
	call texto7		;d59d   ; texto7: Pinta la cadena DE con letras de 7 puntos (9237)
	jp L_D554		;d5a0
L_D5A3:
	ld hl,00001h		;d5a3
	call espera_vueltas		;d5a6   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	ld (0dc94h),hl		;d5a9   ; 0xDC94 variable de presentacion
	ld de,00000h		;d5ac
	call c_ne		;d5af   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_D5B8		;d5b2
	jp L_D740		;d5b5
L_D5B8:
	jp L_D537		;d5b8
L_D5BB:
	ld hl,0012ch		;d5bb
	call espera_o_tecla		;d5be   ; espera_o_tecla: Espera HL * 100 vueltas
	ld (0dc94h),hl		;d5c1   ; 0xDC94 variable de presentacion
	ld de,00000h		;d5c4
	call c_ne		;d5c7   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_D5D0		;d5ca
	jp L_D740		;d5cd
L_D5D0:
	ld hl,00003h		;d5d0
	ld (0dc90h),hl		;d5d3   ; 0xDC90 variable de presentacion
	jp L_D5E0		;d5d6
L_D5D9:
	ld hl,(0dc90h)		;d5d9   ; 0xDC90 variable de presentacion
	dec hl			;d5dc
	ld (0dc90h),hl		;d5dd   ; 0xDC90 variable de presentacion
L_D5E0:
	ld de,(0dc90h)		;d5e0   ; 0xDC90 variable de presentacion
	ld hl,0ffffh		;d5e4   ; 0xFFFF variable de pagina0_pon
	call c_ne		;d5e7   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_D65D		;d5ea
	ld hl,00000h		;d5ed
	ld (0dc8eh),hl		;d5f0   ; 0xDC8E variable de presentacion
	jp L_D5FD		;d5f3
L_D5F6:
	ld hl,(0dc8eh)		;d5f6   ; 0xDC8E variable de presentacion
	inc hl			;d5f9
	ld (0dc8eh),hl		;d5fa   ; 0xDC8E variable de presentacion
L_D5FD:
	ld hl,(0dc8eh)		;d5fd   ; 0xDC8E variable de presentacion
	push hl			;d600
	ld de,(0db11h)		;d601   ; 0xDB11 variable de presentacion
	ld hl,(0dc8ch)		;d605   ; 0xDC8C argumento de presentacion
	add hl,de			;d608
	ld l,(hl)			;d609
	ld h,000h		;d60a
	pop de			;d60c
	call c_ugt		;d60d   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D645		;d610
	ld hl,00001h		;d613
	push hl			;d616
	ld de,00012h		;d617
	ld hl,(0dc8eh)		;d61a   ; 0xDC8E variable de presentacion
	add hl,de			;d61d
	push hl			;d61e
	ld hl,(0db1ch)		;d61f   ; 0xDB1C variable de presentacion
	push hl			;d622
	ld de,(0dc92h)		;d623   ; 0xDC92 variable de presentacion
	ld hl,(0dc8eh)		;d627   ; 0xDC8E variable de presentacion
	add hl,de			;d62a
	add hl,hl			;d62b
	pop de			;d62c
	add hl,de			;d62d
	ld a,(hl)			;d62e   ; HL = la palabra de (HL)
	inc hl			;d62f
	ld h,(hl)			;d630
	ld l,a			;d631
	push hl			;d632
	ld de,(0db0bh)		;d633   ; 0xDB0B variable de presentacion
	ld hl,(0dc90h)		;d637   ; 0xDC90 variable de presentacion
	add hl,de			;d63a
	ld l,(hl)			;d63b
	ld h,000h		;d63c
	pop de			;d63e
	call texto7		;d63f   ; texto7: Pinta la cadena DE con letras de 7 puntos (9237)
	jp L_D5F6		;d642
L_D645:
	ld hl,00001h		;d645
	call espera_vueltas		;d648   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	ld (0dc94h),hl		;d64b   ; 0xDC94 variable de presentacion
	ld de,00000h		;d64e
	call c_ne		;d651   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_D65A		;d654
	jp L_D740		;d657
L_D65A:
	jp L_D5D9		;d65a
L_D65D:
	ld hl,000aah		;d65d
	call espera_o_tecla		;d660   ; espera_o_tecla: Espera HL * 100 vueltas
	ld (0dc94h),hl		;d663   ; 0xDC94 variable de presentacion
	ld de,00000h		;d666
	call c_ne		;d669   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_D672		;d66c
	jp L_D740		;d66f
L_D672:
	ld de,(0db11h)		;d672   ; 0xDB11 variable de presentacion
	ld hl,(0dc8ch)		;d676   ; 0xDC8C argumento de presentacion
	add hl,de			;d679
	ld l,(hl)			;d67a
	ld h,000h		;d67b
	ld de,(0dc92h)		;d67d   ; 0xDC92 variable de presentacion
	add hl,de			;d681
	ld (0dc92h),hl		;d682   ; 0xDC92 variable de presentacion
	jp L_D51A		;d685
L_D688:
	ld hl,00000h		;d688
	ld (0dc90h),hl		;d68b   ; 0xDC90 variable de presentacion
	jp L_D698		;d68e
L_D691:
	ld hl,(0dc90h)		;d691   ; 0xDC90 variable de presentacion
	inc hl			;d694
	ld (0dc90h),hl		;d695   ; 0xDC90 variable de presentacion
L_D698:
	ld de,(0dc90h)		;d698   ; 0xDC90 variable de presentacion
	ld hl,00004h		;d69c
	call c_ugt		;d69f   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D715		;d6a2
	ld hl,00000h		;d6a5
	ld (0dc8eh),hl		;d6a8   ; 0xDC8E variable de presentacion
	jp L_D6B5		;d6ab
L_D6AE:
	ld hl,(0dc8eh)		;d6ae   ; 0xDC8E variable de presentacion
	inc hl			;d6b1
	ld (0dc8eh),hl		;d6b2   ; 0xDC8E variable de presentacion
L_D6B5:
	ld hl,(0dc8eh)		;d6b5   ; 0xDC8E variable de presentacion
	push hl			;d6b8
	ld de,(0db11h)		;d6b9   ; 0xDB11 variable de presentacion
	ld hl,(0dc8ch)		;d6bd   ; 0xDC8C argumento de presentacion
	add hl,de			;d6c0
	ld l,(hl)			;d6c1
	ld h,000h		;d6c2
	pop de			;d6c4
	call c_ugt		;d6c5   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D6FD		;d6c8
	ld hl,00001h		;d6cb
	push hl			;d6ce
	ld de,00011h		;d6cf
	ld hl,(0dc8eh)		;d6d2   ; 0xDC8E variable de presentacion
	add hl,de			;d6d5
	push hl			;d6d6
	ld hl,(0db1ch)		;d6d7   ; 0xDB1C variable de presentacion
	push hl			;d6da
	ld de,(0dc92h)		;d6db   ; 0xDC92 variable de presentacion
	ld hl,(0dc8eh)		;d6df   ; 0xDC8E variable de presentacion
	add hl,de			;d6e2
	add hl,hl			;d6e3
	pop de			;d6e4
	add hl,de			;d6e5
	ld a,(hl)			;d6e6   ; HL = la palabra de (HL)
	inc hl			;d6e7
	ld h,(hl)			;d6e8
	ld l,a			;d6e9
	push hl			;d6ea
	ld de,(0db0bh)		;d6eb   ; 0xDB0B variable de presentacion
	ld hl,(0dc90h)		;d6ef   ; 0xDC90 variable de presentacion
	add hl,de			;d6f2
	ld l,(hl)			;d6f3
	ld h,000h		;d6f4
	pop de			;d6f6
	call texto7		;d6f7   ; texto7: Pinta la cadena DE con letras de 7 puntos (9237)
	jp L_D6AE		;d6fa
L_D6FD:
	ld hl,00001h		;d6fd
	call espera_vueltas		;d700   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	ld (0dc94h),hl		;d703   ; 0xDC94 variable de presentacion
	ld de,00000h		;d706
	call c_ne		;d709   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_D712		;d70c
	jp L_D740		;d70f
L_D712:
	jp L_D691		;d712
L_D715:
	ld hl,00000h		;d715
	ld (0d3f8h),hl		;d718   ; 0xD3F8 variable de presentacion
L_D71B:
	call musica_estado		;d71b   ; musica_estado: Pregunta al motor (orden 8)
	ld de,0002ah		;d71e
	ex de,hl			;d721
	call c_ugt		;d722   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D740		;d725
	call tecla_alguna		;d728   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;d72b
	call c_ne		;d72e   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_D73D		;d731
	ld hl,00001h		;d734
	ld (0dc94h),hl		;d737   ; 0xDC94 variable de presentacion
	jp L_D740		;d73a
L_D73D:
	jp L_D71B		;d73d
L_D740:
	ld de,(0dc94h)		;d740   ; 0xDC94 variable de presentacion
	ld hl,00000h		;d744
	call c_eq		;d747   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_D753		;d74a
	ld hl,00002h		;d74d
	ld (09422h),hl		;d750   ; 0x9422 cancion
L_D753:
	call musica_para		;d753   ; musica_para: Orden 1 al motor (BC = 0) con la interrupcion
	ld hl,(0dc94h)		;d756   ; 0xDC94 variable de presentacion
	ret			;d759
musica_estado:		; Pregunta al motor (orden 8): por donde va la cancion (BC)
	ld a,008h		;d75a
	ld bc,00000h		;d75c
	call 01000h		;d75f   ; entrada_orden: Una orden al motor en A (BC el dato)
	ld (0dc9ah),bc		;d762   ; 0xDC9A argumento de musica_estado
	ld hl,(0dc9ah)		;d766   ; 0xDC9A argumento de musica_estado
	ret			;d769
ventana_marco:		; Un recuadro: HMMV de borde (0xFF) y dentro (0) en las casillas (HL, DE) de ancho y alto de la pila
	ld (0dca2h),hl		;d76a   ; 0xDCA2 argumento de ventana_marco
	ld (0dca0h),de		;d76d   ; 0xDCA0 argumento de ventana_marco
	pop de			;d771
	pop hl			;d772
	ld (0dc9eh),hl		;d773   ; 0xDC9E argumento de ventana_marco
	pop hl			;d776
	ld (0dc9ch),hl		;d777   ; 0xDC9C argumento de ventana_marco
	push de			;d77a
	ld de,(0dc9ch)		;d77b   ; 0xDC9C argumento de ventana_marco
	ld hl,00008h		;d77f
	call c_mul32		;d782   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;d785
	dec hl			;d786
	ld (0dc9ch),hl		;d787   ; 0xDC9C argumento de ventana_marco
	ld de,(0dc9eh)		;d78a   ; 0xDC9E argumento de ventana_marco
	ld hl,0000ah		;d78e
	call c_mul32		;d791   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;d794
	dec hl			;d795
	ld (0dc9eh),hl		;d796   ; 0xDC9E argumento de ventana_marco
	ld de,(0dca0h)		;d799   ; 0xDCA0 argumento de ventana_marco
	ld hl,00008h		;d79d
	call c_mul32		;d7a0   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;d7a3
	add hl,de			;d7a6
	ld (0dca0h),hl		;d7a7   ; 0xDCA0 argumento de ventana_marco
	ld de,(0dca2h)		;d7aa   ; 0xDCA2 argumento de ventana_marco
	ld hl,0000ah		;d7ae
	call c_mul32		;d7b1   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;d7b4
	add hl,de			;d7b7
	ld (0dca2h),hl		;d7b8   ; 0xDCA2 argumento de ventana_marco
	ld a,(0dc9ch)		;d7bb   ; 0xDC9C argumento de ventana_marco
	ld d,a			;d7be
	ld a,(0dc9eh)		;d7bf   ; 0xDC9E argumento de ventana_marco
	ld e,a			;d7c2
	ld a,(0dca0h)		;d7c3   ; 0xDCA0 argumento de ventana_marco
	ld b,a			;d7c6
	ld a,(0dca2h)		;d7c7   ; 0xDCA2 argumento de ventana_marco
	ld c,a			;d7ca
	ld l,0c0h		;d7cb
	ld a,0ffh		;d7cd
	call hmmv		;d7cf   ; hmmv: HMMV
	ld hl,(0dc9ch)		;d7d2   ; 0xDC9C argumento de ventana_marco
	inc hl			;d7d5
	ld (0dc9ch),hl		;d7d6   ; 0xDC9C argumento de ventana_marco
	ld hl,(0dc9eh)		;d7d9   ; 0xDC9E argumento de ventana_marco
	inc hl			;d7dc
	ld (0dc9eh),hl		;d7dd   ; 0xDC9E argumento de ventana_marco
	ld hl,(0dca0h)		;d7e0   ; 0xDCA0 argumento de ventana_marco
	dec hl			;d7e3
	dec hl			;d7e4
	ld (0dca0h),hl		;d7e5   ; 0xDCA0 argumento de ventana_marco
	ld hl,(0dca2h)		;d7e8   ; 0xDCA2 argumento de ventana_marco
	dec hl			;d7eb
	dec hl			;d7ec
	ld (0dca2h),hl		;d7ed   ; 0xDCA2 argumento de ventana_marco
	ld a,(0dc9ch)		;d7f0   ; 0xDC9C argumento de ventana_marco
	ld d,a			;d7f3
	ld a,(0dc9eh)		;d7f4   ; 0xDC9E argumento de ventana_marco
	ld e,a			;d7f7
	ld a,(0dca0h)		;d7f8   ; 0xDCA0 argumento de ventana_marco
	ld b,a			;d7fb
	ld a,(0dca2h)		;d7fc   ; 0xDCA2 argumento de ventana_marco
	ld c,a			;d7ff
	ld l,0c0h		;d800
	xor a			;d802
	call hmmv		;d803   ; hmmv: HMMV
	ret			;d806
fundido_salida:		; Para la musica y oscurece la paleta en 8 pasos hasta negro; apaga la pantalla
	call musica_para		;d807   ; musica_para: Orden 1 al motor (BC = 0) con la interrupcion
	ld hl,00000h		;d80a
	ld (0dca4h),hl		;d80d   ; 0xDCA4 argumento de fundido_salida
	jp L_D81A		;d810
L_D813:
	ld hl,(0dca4h)		;d813   ; 0xDCA4 argumento de fundido_salida
	inc hl			;d816
	ld (0dca4h),hl		;d817   ; 0xDCA4 argumento de fundido_salida
L_D81A:
	ld de,(0dca4h)		;d81a   ; 0xDCA4 argumento de fundido_salida
	ld hl,00008h		;d81e
	call c_ugt		;d821   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D837		;d824
	call paleta_baja		;d827   ; paleta_baja: Baja un punto cada componente de los 16 colores de la paleta de trabajo (81D8)
	call pon_paleta		;d82a   ; pon_paleta: R#8 = 0x2A (VRAM de 64 KB, sprites apagados) y la paleta de partida (81D8)
	ei			;d82d
	ld hl,00005h		;d82e
	call espera_vueltas		;d831   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	jp L_D813		;d834
L_D837:
	call pantalla_off		;d837   ; pantalla_off: R#1 bit 6 a 0
	ret			;d83a
paleta_baja:		; Baja un punto cada componente de los 16 colores de la paleta de trabajo (81D8)
	ld b,010h		;d83b
	ld hl,081d8h		;d83d
L_D840:
	ld a,(hl)			;d840
	and 0f0h		;d841
	jr z,L_D847		;d843
	sub 010h		;d845
L_D847:
	ld d,a			;d847   ; el azul baja uno
	ld a,(hl)			;d848
	and 00fh		;d849
	jr z,L_D84E		;d84b
	dec a			;d84d
L_D84E:
	add a,d			;d84e   ; juntos de nuevo
	ld (hl),a			;d84f
	inc hl			;d850
	ld a,(hl)			;d851   ; el verde baja uno
	and 00fh		;d852
	jr z,L_D857		;d854
	dec a			;d856
L_D857:
	ld (hl),a			;d857
	inc hl			;d858
	djnz L_D840		;d859
	ret			;d85b
fundido_entrada:		; Pone la musica de 9422, enciende la pantalla y lleva la paleta de trabajo hasta la de HL en 8 pasos
	ld (0dca8h),hl		;d85c   ; 0xDCA8 argumento de fundido_entrada
	ld hl,01000h		;d85f
	ld (0dcaah),hl		;d862   ; 0xDCAA argumento de fundido_entrada
	ld hl,(09422h)		;d865   ; 0x9422 cancion
	ld a,h			;d868
	or l			;d869
	jp z,L_D87F		;d86a
	ld hl,(0dcaah)		;d86d   ; 0xDCAA argumento de fundido_entrada
	push hl			;d870
	ld hl,(09422h)		;d871   ; 0x9422 cancion
	dec hl			;d874
	add hl,hl			;d875
	pop de			;d876
	add hl,de			;d877
	ld a,(hl)			;d878   ; HL = la palabra de (HL)
	inc hl			;d879
	ld h,(hl)			;d87a
	ld l,a			;d87b
	call musica_pon		;d87c   ; musica_pon: Pone la cancion 9422 (0 = calla)
L_D87F:
	call pantalla_on		;d87f   ; pantalla_on: R#1 bit 6 (BL)
	ld hl,00000h		;d882
	ld (0dca6h),hl		;d885   ; 0xDCA6 variable de fundido_entrada
	jp L_D892		;d888
L_D88B:
	ld hl,(0dca6h)		;d88b   ; 0xDCA6 variable de fundido_entrada
	inc hl			;d88e
	ld (0dca6h),hl		;d88f   ; 0xDCA6 variable de fundido_entrada
L_D892:
	ld de,(0dca6h)		;d892   ; 0xDCA6 variable de fundido_entrada
	ld hl,00008h		;d896
	call c_ugt		;d899   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_D8B2		;d89c
	ld hl,(0dca8h)		;d89f   ; 0xDCA8 argumento de fundido_entrada
	call paleta_sube		;d8a2   ; paleta_sube: Sube un punto hacia la paleta HL cada componente de la de trabajo (81D8)
	call pon_paleta		;d8a5   ; pon_paleta: R#8 = 0x2A (VRAM de 64 KB, sprites apagados) y la paleta de partida (81D8)
	ei			;d8a8
	ld hl,00005h		;d8a9
	call espera_vueltas		;d8ac   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	jp L_D88B		;d8af
L_D8B2:
	ret			;d8b2
paleta_sube:		; Sube un punto hacia la paleta HL cada componente de la de trabajo (81D8)
	ld b,010h		;d8b3
	ld de,081d8h		;d8b5
L_D8B8:
	push bc			;d8b8   ; nibble alto: el rojo
	ld a,(hl)			;d8b9
	and 0f0h		;d8ba
	ld c,a			;d8bc
	ld a,(de)			;d8bd   ; el de trabajo
	and 0f0h		;d8be
	cp c			;d8c0   ; si no ha llegado, sube uno
	jr z,L_D8C5		;d8c1
	add a,010h		;d8c3
L_D8C5:
	ld b,a			;d8c5
	ld a,(hl)			;d8c6   ; nibble bajo: el azul
	and 00fh		;d8c7
	ld c,a			;d8c9
	ld a,(de)			;d8ca
	and 00fh		;d8cb
	cp c			;d8cd
	jr z,L_D8D1		;d8ce
	inc a			;d8d0
L_D8D1:
	add a,b			;d8d1   ; juntos
	ld (de),a			;d8d2
	inc hl			;d8d3
	inc de			;d8d4
	ld a,(hl)			;d8d5   ; el verde
	and 00fh		;d8d6
	ld c,a			;d8d8
	ld a,(de)			;d8d9
	and 00fh		;d8da
	cp c			;d8dc
	jr z,L_D8E0		;d8dd
	inc a			;d8df
L_D8E0:
	ld (de),a			;d8e0   ; guardado
	inc hl			;d8e1
	inc de			;d8e2
	pop bc			;d8e3
	djnz L_D8B8		;d8e4
	ret			;d8e6

; ----------------------------------------------------------------------
; DATOS paletas2: Dos paletas: D8E7 la de la pantalla de eleccion y D907 la de
;   la presentacion (y de los derechos)
;   0xd8e7..0xd927  (64 bytes)
DATA_paletas2:
	defb 000h,000h,032h,005h,042h,006h,042h,005h,052h,006h,000h,004h,031h,005h,077h,007h	; d8e7  ..2.B.B.R...1.w.
	defb 041h,005h,022h,005h,021h,005h,000h,005h,052h,005h,070h,000h,007h,007h,047h,007h	; d8f7  A.".!...R.p...G.
	defb 000h,000h,004h,000h,000h,001h,010h,001h,070h,007h,070h,004h,063h,005h,070h,000h	; d907  ........p.p.c.p.
	defb 052h,004h,031h,002h,007h,005h,011h,001h,021h,002h,011h,002h,021h,001h,066h,006h	; d917  R.1.....!...!.f.

; ----------------------------------------------------------------------
; DATOS derechos_tabla: D927 primera vez (1 al encender) y D929 los 19
;   punteros de las lineas de los derechos
;   0xd927..0xd94f  (40 bytes)
DATA_derechos_tabla:
	defb 001h,000h,02bh,0d9h,04fh,0d9h,073h,0d9h,091h,0d9h,092h,0d9h,0aeh,0d9h,0cdh,0d9h	; d927  ..+.O.s.........
	defb 0ceh,0d9h,0e8h,0d9h,009h,0dah,02bh,0dah,02ch,0dah,049h,0dah,066h,0dah,08bh,0dah	; d937  ......+.,.I.f...
	defb 0a8h,0dah,0ceh,0dah,0eeh,0dah,00ah,0dbh	; d947  ........

; ----------------------------------------------------------------------
; DATOS derechos: Los derechos: Academysoft-Elorg 1987, Andromeda Software,
;   Mirrorsoft, Sphere, Bullet-Proof Software; idea de Alexey Pazhitnov,
;   diseno y programa original de Vadim Gerasimov
;   0xd94f..0xdb0b  (444 bytes)
DATA_derechos:
	defb 020h,020h,054h,04dh,020h,041h,04eh,044h,020h,028h,043h,029h,031h,039h,038h,037h	; d94f    TM AND (C)1987
	defb 020h,041h,043h,041h,044h,045h,04dh,059h,053h,04fh,046h,054h,02dh,045h,04ch,04fh	; d95f   ACADEMYSOFT-ELO
	defb 052h,047h,02eh,000h,020h,020h,020h,020h,020h,020h,020h,020h,020h,041h,04ch,04ch	; d96f  RG..         ALL
	defb 020h,052h,049h,047h,048h,054h,053h,020h,052h,045h,053h,045h,052h,056h,045h,044h	; d97f   RIGHTS RESERVED
	defb 02eh,000h,000h,020h,020h,020h,020h,020h,020h,020h,020h,020h,054h,045h,054h,052h	; d98f  ...         TETR
	defb 049h,053h,020h,04ch,049h,043h,045h,04eh,053h,045h,044h,020h,054h,04fh,000h,020h	; d99f  IS LICENSED TO.
	defb 020h,020h,020h,020h,020h,020h,041h,04eh,044h,052h,04fh,04dh,045h,044h,041h,020h	; d9af        ANDROMEDA
	defb 053h,04fh,046h,054h,057h,041h,052h,045h,020h,04ch,054h,044h,02eh,000h,000h,020h	; d9bf  SOFTWARE LTD...
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,053h,055h,042h,04ch,049h,043h	; d9cf            SUBLIC
	defb 045h,04eh,053h,045h,044h,020h,054h,04fh,000h,020h,020h,020h,020h,04dh,049h,052h	; d9df  ENSED TO.    MIR
	defb 052h,04fh,052h,053h,04fh,046h,054h,020h,04ch,054h,044h,02eh,02ch,020h,053h,050h	; d9ef  RORSOFT LTD., SP
	defb 048h,045h,052h,045h,020h,049h,04eh,043h,02eh,000h,020h,020h,020h,041h,04eh,044h	; d9ff  HERE INC..   AND
	defb 020h,042h,055h,04ch,04ch,045h,054h,02dh,050h,052h,04fh,04fh,046h,020h,053h,04fh	; da0f   BULLET-PROOF SO
	defb 046h,054h,057h,041h,052h,045h,020h,049h,04eh,043h,02eh,000h,000h,020h,020h,020h	; da1f  FTWARE INC...
	defb 020h,020h,020h,020h,020h,028h,043h,029h,031h,039h,038h,038h,02ch,020h,053h,050h	; da2f       (C)1988, SP
	defb 048h,045h,052h,045h,020h,049h,04eh,043h,02eh,000h,020h,020h,020h,020h,020h,020h	; da3f  HERE INC..
	defb 020h,020h,041h,04ch,04ch,020h,052h,049h,047h,048h,054h,053h,020h,052h,045h,053h	; da4f    ALL RIGHTS RES
	defb 045h,052h,056h,045h,044h,02eh,000h,020h,028h,043h,029h,031h,039h,038h,038h,02ch	; da5f  ERVED.. (C)1988,
	defb 020h,042h,055h,04ch,04ch,045h,054h,02dh,050h,052h,04fh,04fh,046h,020h,053h,04fh	; da6f   BULLET-PROOF SO
	defb 046h,054h,057h,041h,052h,045h,020h,049h,04eh,043h,02eh,000h,020h,020h,020h,020h	; da7f  FTWARE INC..
	defb 020h,020h,020h,020h,041h,04ch,04ch,020h,052h,049h,047h,048h,054h,053h,020h,052h	; da8f      ALL RIGHTS R
	defb 045h,053h,045h,052h,056h,045h,044h,02eh,000h,04fh,052h,049h,047h,049h,04eh,041h	; da9f  ESERVED..ORIGINA
	defb 04ch,020h,043h,04fh,04eh,043h,045h,050h,054h,020h,042h,059h,020h,041h,04ch,045h	; daaf  L CONCEPT BY ALE
	defb 058h,045h,059h,020h,050h,041h,05ah,048h,049h,054h,04eh,04fh,056h,02eh,000h,020h	; dabf  XEY PAZHITNOV..
	defb 020h,020h,020h,04fh,052h,049h,047h,049h,04eh,041h,04ch,020h,044h,045h,053h,049h	; dacf     ORIGINAL DESI
	defb 047h,04eh,020h,041h,04eh,044h,020h,050h,052h,04fh,047h,052h,041h,04dh,000h,020h	; dadf  GN AND PROGRAM.
	defb 020h,020h,020h,020h,020h,020h,020h,042h,059h,020h,056h,041h,044h,049h,04dh,020h	; daef         BY VADIM
	defb 047h,045h,052h,041h,053h,049h,04dh,04fh,056h,02eh,000h,000h	; daff  GERASIMOV...

; ----------------------------------------------------------------------
; DATOS creditos: Los creditos de la version: productor y guion Yasuaki
;   Nagoshi, programa Bob Rutherford y Tomokazu Hasegawa, musica Goblin Sound,
;   graficos Hans Janssen, calidad Takahiro Koseki y Shinichi Kitami, gracias
;   al personal de B.P.S. y al grupo de usuarios de B.P.S.
;   0xdb0b..0xdc8c  (385 bytes)
DATA_creditos:
	defb 00dh,0dbh,000h,009h,005h,00fh,013h,0dbh,001h,001h,002h,001h,001h,002h,003h,000h	; db0b  ................
	defb 000h,01eh,0dbh,034h,0dbh,053h,0dbh,076h,0dbh,095h,0dbh,0b7h,0dbh,0d4h,0dbh,0f2h	; db1b  ...4.S.v........
	defb 0dbh,015h,0dch,038h,0dch,052h,0dch,06dh,0dch,020h,020h,020h,050h,052h,04fh,044h	; db2b  ...8.R.m.   PROD
	defb 055h,043h,045h,052h,02eh,02eh,02eh,02eh,059h,041h,053h,055h,041h,04bh,049h,02eh	; db3b  UCER....YASUAKI.
	defb 04eh,041h,047h,04fh,053h,048h,049h,000h,020h,053h,043h,045h,04eh,041h,052h,049h	; db4b  NAGOSHI. SCENARI
	defb 04fh,020h,055h,050h,044h,041h,054h,045h,02eh,02eh,02eh,059h,041h,053h,055h,041h	; db5b  O UPDATE...YASUA
	defb 04bh,049h,02eh,04eh,041h,047h,04fh,053h,048h,049h,000h,020h,020h,050h,052h,04fh	; db6b  KI.NAGOSHI.  PRO
	defb 047h,052h,041h,04dh,04dh,045h,052h,02eh,02eh,02eh,02eh,042h,04fh,042h,02eh,052h	; db7b  GRAMMER....BOB.R
	defb 055h,054h,048h,045h,052h,046h,04fh,052h,044h,000h,020h,020h,020h,020h,020h,020h	; db8b  UTHERFORD.
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,054h,04fh,04dh,04fh,04bh,041h	; db9b            TOMOKA
	defb 05ah,055h,02eh,048h,041h,053h,045h,047h,041h,057h,041h,000h,020h,020h,020h,020h	; dbab  ZU.HASEGAWA.
	defb 020h,020h,020h,04dh,055h,053h,049h,043h,02eh,02eh,02eh,02eh,047h,04fh,042h,04ch	; dbbb     MUSIC....GOBL
	defb 049h,04eh,020h,053h,04fh,055h,04eh,044h,000h,020h,020h,020h,020h,020h,047h,052h	; dbcb  IN SOUND.     GR
	defb 041h,050h,048h,049h,043h,053h,02eh,02eh,02eh,02eh,048h,041h,04eh,053h,02eh,04ah	; dbdb  APHICS....HANS.J
	defb 041h,04eh,053h,053h,045h,04eh,000h,051h,055h,041h,04ch,049h,054h,059h,020h,041h	; dbeb  ANSSEN.QUALITY A
	defb 053h,053h,055h,052h,041h,04eh,043h,045h,02eh,02eh,054h,041h,04bh,041h,048h,049h	; dbfb  SSURANCE..TAKAHI
	defb 052h,04fh,020h,04bh,04fh,053h,045h,04bh,049h,000h,020h,020h,020h,020h,020h,020h	; dc0b  RO KOSEKI.
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,053h,048h,049h	; dc1b               SHI
	defb 04eh,049h,043h,048h,049h,020h,04bh,049h,054h,041h,04dh,049h,000h,020h,020h,020h	; dc2b  NICHI KITAMI.
	defb 020h,020h,020h,020h,020h,053h,050h,045h,043h,049h,041h,04ch,020h,054h,048h,041h	; dc3b       SPECIAL THA
	defb 04eh,04bh,053h,020h,054h,04fh,000h,020h,020h,020h,020h,020h,020h,020h,054h,048h	; dc4b  NKS TO.       TH
	defb 045h,020h,053h,054h,041h,046h,046h,020h,041h,054h,020h,042h,02eh,050h,02eh,053h	; dc5b  E STAFF AT B.P.S
	defb 02eh,000h,020h,020h,020h,020h,020h,041h,04eh,044h,020h,054h,048h,045h,020h,042h	; dc6b  ..     AND THE B
	defb 02eh,050h,02eh,053h,02eh,020h,055h,053h,045h,052h,020h,047h,052h,04fh,055h,050h	; dc7b  .P.S. USER GROUP
	defb 000h	; dc8b

; ----------------------------------------------------------------------
; DATOS presentacion_vars: Variables de la presentacion, la ventana y los
;   fundidos
;   0xdc8c..0xdcac  (32 bytes)
DATA_presentacion_vars:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dc8c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dc9c  ................

; ======================================================================
; CODIGO 0xdcac..0xdcd4  (40 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La biblioteca del compilador de C: cadenas, enteros largos, comparar, multiplicar, dividir, rand, switch =====
; ----------------------------------------------------------------------
c_strlen:		; strlen(HL): la longitud de la cadena acabada en 0, en HL
	ld e,l			;dcac   ; DE = HL
	ld d,h			;dcad
	jp L_DCB2		;dcae
L_DCB1:
	inc hl			;dcb1
L_DCB2:
	ld a,(hl)			;dcb2   ; hasta el 0
	or a			;dcb3
	jp nz,L_DCB1		;dcb4
	ld a,l			;dcb7   ; la longitud: el final menos el principio
	sub e			;dcb8
	ld l,a			;dcb9
	ld a,h			;dcba
	sbc a,d			;dcbb
	ld h,a			;dcbc
	ret			;dcbd
c_strcat:		; strcat(HL, DE): anade la cadena DE al final de la HL; vuelve HL
	ld c,l			;dcbe   ; BC = HL
	ld b,h			;dcbf
	jp L_DCC4		;dcc0
L_DCC3:
	inc hl			;dcc3
L_DCC4:
	ld a,(hl)			;dcc4
	or a			;dcc5
	jp nz,L_DCC3		;dcc6
L_DCC9:
	ld a,(de)			;dcc9
	inc de			;dcca
	ld (hl),a			;dccb
	inc hl			;dccc
	or a			;dccd
	jp nz,L_DCC9		;dcce
	ld l,c			;dcd1   ; HL = BC
	ld h,b			;dcd2
	ret			;dcd3

; ----------------------------------------------------------------------
; DATOS c_hueco: Bytes sin uso entre rutinas de la biblioteca
;   0xdcd4..0xdcd8  (4 bytes)
DATA_c_hueco:
	defb 021h,006h,000h,039h	; dcd4

; ======================================================================
; CODIGO 0xdcd8..0xddfd  (293 bytes)
; ======================================================================


c_long_suma:		; Suma de enteros largos (32 bits): *HL += el largo que va en la pila; lo quita de la pila
	ex de,hl			;dcd8   ; HL = el largo de la pila (despues de la vuelta)
	ld hl,00002h		;dcd9
	add hl,sp			;dcdc
	ld a,(de)			;dcdd   ; byte 0, sumando
	add a,(hl)			;dcde
	ld (de),a			;dcdf
	inc de			;dce0
	inc hl			;dce1
	ld a,(de)			;dce2   ; byte 1 con acarreo
	adc a,(hl)			;dce3
	ld (de),a			;dce4
	inc de			;dce5
	inc hl			;dce6
	ld a,(de)			;dce7   ; byte 2
	adc a,(hl)			;dce8
	ld (de),a			;dce9
	inc de			;dcea
	inc hl			;dceb
	ld a,(de)			;dcec   ; byte 3
	adc a,(hl)			;dced
	ld (de),a			;dcee
	dec de			;dcef
	dec de			;dcf0
	dec de			;dcf1
	ex de,hl			;dcf2   ; HL = el largo resultado
	pop bc			;dcf3   ; quita el largo de la pila (4 bytes) y vuelve
	pop af			;dcf4
	pop af			;dcf5
	push bc			;dcf6
	ret			;dcf7
c_long_cmp:		; Compara los dos enteros largos (32 bits, con signo) de la pila; los quita y vuelve con las banderas (C si el primero es menor)
	ld hl,00009h		;dcf8   ; el primer largo (9 bytes por encima)
	add hl,sp			;dcfb
	ex de,hl			;dcfc
	ld hl,00005h		;dcfd   ; el segundo (5 por encima)
	add hl,sp			;dd00
	ld a,(de)			;dd01   ; signos distintos?
	xor (hl)			;dd02
	jp p,L_DD13		;dd03
	ex de,hl			;dd06   ; si: se comparan al reves
	jp L_DD13		;dd07
c_long_ucmp:		; Compara los dos enteros largos (32 bits, sin signo) de la pila; los quita y vuelve con las banderas
	ld hl,00009h		;dd0a
	add hl,sp			;dd0d
	ex de,hl			;dd0e
	ld hl,00005h		;dd0f
	add hl,sp			;dd12
L_DD13:
	call c_long_cmp4		;dd13   ; c_long_cmp4: Compara 4 bytes de DE y HL de arriba abajo (el mas alto primero)
	pop de			;dd16   ; quita de la pila el argumento que se le paso
	push af			;dd17
	ld hl,0000ah		;dd18
	add hl,sp			;dd1b
	pop af			;dd1c
	ld sp,hl			;dd1d
	ex de,hl			;dd1e
	jp (hl)			;dd1f   ; vuelve a quien llamo (su direccion, sacada de la pila, en HL)
c_long_cmp4:		; Compara 4 bytes de DE y HL de arriba abajo (el mas alto primero)
	ld a,(de)			;dd20   ; byte alto
	cp (hl)			;dd21
	ret nz			;dd22
	dec de			;dd23   ; el siguiente
	dec hl			;dd24
	ld a,(de)			;dd25
	cp (hl)			;dd26
	ret nz			;dd27
	dec de			;dd28   ; el siguiente
	dec hl			;dd29
	ld a,(de)			;dd2a
	cp (hl)			;dd2b
	ret nz			;dd2c
	dec de			;dd2d   ; el bajo
	dec hl			;dd2e
	ld a,(de)			;dd2f
	cp (hl)			;dd30
	ret			;dd31
c_cmp_bc:		; Compara HL con BC con signo: C si HL < BC
	ld a,h			;dd32   ; signos distintos?
	xor b			;dd33
	jp p,L_DD3A		;dd34
	ld a,b			;dd37   ; si: manda el signo
	cp h			;dd38
	ret			;dd39
L_DD3A:
	ld a,h			;dd3a   ; el byte alto
	cp b			;dd3b
	ret nz			;dd3c
	ld a,l			;dd3d   ; el bajo
	cp c			;dd3e
	ret			;dd3f
c_cmp:		; Compara HL con DE con signo: C si HL < DE, Z si iguales
	ld a,h			;dd40   ; signos distintos?
	xor d			;dd41
	jp p,L_DD48		;dd42
	ld a,d			;dd45   ; si: manda el signo
	cp h			;dd46
	ret			;dd47
L_DD48:
	ld a,h			;dd48   ; iguales los signos: el byte alto
	cp d			;dd49
	ret nz			;dd4a
	ld a,l			;dd4b   ; y el bajo
	cp e			;dd4c
	ret			;dd4d
c_div:		; Division con signo: HL = HL / DE y DE = HL % DE
	ld a,h			;dd4e
	or a			;dd4f
	push af			;dd50
	xor d			;dd51
	push af			;dd52
	call c_abs		;dd53   ; c_abs: HL = |HL|
	ex de,hl			;dd56
	call c_abs		;dd57   ; c_abs: HL = |HL|
	ex de,hl			;dd5a
	call c_udiv		;dd5b   ; c_udiv: Division sin signo
	pop af			;dd5e
	call m,c_neg		;dd5f   ; c_neg: HL = -HL
	pop af			;dd62
	ex de,hl			;dd63
	call m,c_neg		;dd64   ; c_neg: HL = -HL
	ex de,hl			;dd67
	ret			;dd68
c_abs:		; HL = |HL|
	ld a,h			;dd69
	or a			;dd6a
	ret p			;dd6b
c_neg:		; HL = -HL
	dec hl			;dd6c   ; -HL = ~(HL - 1)
	ld a,l			;dd6d   ; byte bajo invertido
	cpl			;dd6e
	ld l,a			;dd6f
	ld a,h			;dd70   ; byte alto invertido
	cpl			;dd71
	ld h,a			;dd72
	ret			;dd73
c_udiv:		; Division sin signo: HL = HL / DE, DE = el resto
	ld b,d			;dd74   ; BC = el divisor
	ld c,e			;dd75
	ex de,hl			;dd76   ; DE = el dividendo, HL = el resto
	ld hl,00000h		;dd77
	ld a,010h		;dd7a   ; 16 bits
L_DD7C:
	push af			;dd7c
	add hl,hl			;dd7d   ; el resto * 2 y el bit alto del dividendo dentro
	xor a			;dd7e
	ex de,hl			;dd7f
	add hl,hl			;dd80
	ex de,hl			;dd81
	adc a,l			;dd82
	sub c			;dd83   ; cabe el divisor?
	ld l,a			;dd84
	ld a,h			;dd85
	sbc a,b			;dd86
	ld h,a			;dd87
	inc e			;dd88   ; si: un 1 en el cociente
	jp nc,L_DD8E		;dd89
	add hl,bc			;dd8c   ; no: se deshace
	dec e			;dd8d
L_DD8E:
	pop af			;dd8e
	dec a			;dd8f
	jp nz,L_DD7C		;dd90
	ex de,hl			;dd93   ; HL = el cociente, DE = el resto
	ret			;dd94
c_mul:		; Multiplicacion: HL = HL * DE (16 bits)
	ld b,h			;dd95   ; BC = el primero
	ld c,l			;dd96
	ld hl,00000h		;dd97
	ld a,010h		;dd9a   ; 16 bits
L_DD9C:
	add hl,hl			;dd9c   ; desplaza el resultado y el segundo
	ex de,hl			;dd9d
	add hl,hl			;dd9e
	ex de,hl			;dd9f
	jp nc,L_DDA4		;dda0
	add hl,bc			;dda3   ; si el bit era 1, suma
L_DDA4:
	dec a			;dda4
	jp nz,L_DD9C		;dda5
	ret			;dda8
c_pon_arg6:		; Guarda HL en la pila, 6 bytes por encima (un argumento de la funcion)
	ld de,00006h		;dda9
	jp L_DDBB		;ddac
c_pon_arg4:		; Guarda HL en la pila, 4 bytes por encima
	ld de,00004h		;ddaf
	jp L_DDBB		;ddb2
c_pon_arg:		; Guarda HL en la pila a la distancia que va en la palabra detras del call
	ex (sp),hl			;ddb5
	ld e,(hl)			;ddb6   ; DE = la palabra de (HL)
	inc hl			;ddb7
	ld d,(hl)			;ddb8
	inc hl			;ddb9
	ex (sp),hl			;ddba
L_DDBB:
	ex de,hl			;ddbb   ; la distancia en la pila
	add hl,sp			;ddbc
	ld (hl),e			;ddbd   ; el valor, alli
	inc hl			;ddbe
	ld (hl),d			;ddbf
	ex de,hl			;ddc0   ; HL como estaba
	ret			;ddc1
c_lee_arg8:		; HL = la palabra de la pila 8 bytes por encima (un argumento)
	ld hl,00008h		;ddc2
	jp L_DDDB		;ddc5
c_lee_arg6:		; HL = la palabra de la pila 6 bytes por encima
	ld hl,00006h		;ddc8
	jp L_DDDB		;ddcb
c_lee_arg4:		; HL = la palabra de la pila 4 bytes por encima
	ld hl,00004h		;ddce
	jp L_DDDB		;ddd1
c_lee_arg:		; HL = la palabra de la pila a la distancia que va detras del call
	pop hl			;ddd4
	ld e,(hl)			;ddd5   ; DE = la palabra de (HL)
	inc hl			;ddd6
	ld d,(hl)			;ddd7
	inc hl			;ddd8
	push hl			;ddd9
	ex de,hl			;ddda
L_DDDB:
	add hl,sp			;dddb
	ld e,(hl)			;dddc   ; DE = la palabra de (HL)
	inc hl			;dddd
	ld d,(hl)			;ddde
	ex de,hl			;dddf
	ret			;dde0
c_rand:		; rand(HL): un numero de 0 a HL - 1. La semilla (DDFD) se mezcla con el registro R del Z80 (que corre con cada instruccion) y se divide por HL
	push hl			;dde1
	ld hl,(0ddfdh)		;dde2   ; 0xDDFD argumento de c_rand
	ld de,(0ddffh)		;dde5   ; 0xDDFF argumento de c_rand
	ld a,r		;dde9   ; R: cambia con cada instruccion ejecutada, asi que depende de cuanto se ha tardado
	add a,l			;ddeb
	ld l,a			;ddec
	adc hl,de		;dded
	inc de			;ddef
	ld (0ddffh),hl		;ddf0   ; 0xDDFF argumento de c_rand
	ld (0ddfdh),de		;ddf3   ; 0xDDFD argumento de c_rand
	pop de			;ddf7
	call c_udiv2		;ddf8   ; el resto de dividir por HL
	ex de,hl			;ddfb
	ret			;ddfc

; ----------------------------------------------------------------------
; DATOS c_rand_semilla: La semilla de rand (dos palabras)
;   0xddfd..0xde01  (4 bytes)
DATA_c_rand_semilla:
	defb 000h,000h,000h,000h	; ddfd

; ======================================================================
; CODIGO 0xde01..0xde88  (135 bytes)
; ======================================================================


c_and:		; HL = HL & DE
	ld a,h			;de01   ; byte alto
	and d			;de02
	ld h,a			;de03
	ld a,l			;de04   ; byte bajo
	and e			;de05
	ld l,a			;de06
	ret			;de07
c_or:		; HL = HL | DE
	ld a,h			;de08   ; byte alto
	or d			;de09
	ld h,a			;de0a
	ld a,l			;de0b   ; byte bajo
	or e			;de0c
	ld l,a			;de0d
	ret			;de0e
c_mul32:		; Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja)
	ld b,h			;de0f   ; BC = el primero
	ld c,l			;de10
	ld hl,00000h		;de11
	ld a,010h		;de14   ; 16 bits
L_DE16:
	add hl,hl			;de16   ; el resultado de 32 bits (DE:HL) a la izquierda
	rl e		;de17
	rl d		;de19
	jr nc,L_DE21		;de1b
	add hl,bc			;de1d   ; si salia un 1, suma
	jr nc,L_DE21		;de1e
	inc de			;de20   ; con acarreo a la parte alta
L_DE21:
	dec a			;de21
	jp nz,L_DE16		;de22
	ret			;de25
c_udiv2:		; Division sin signo: HL = HL / DE, DE = el resto
	ex de,hl			;de26
c_udiv_de:		; Division sin signo: HL = DE / HL, DE = el resto
	ld b,h			;de27   ; BC = el divisor
	ld c,l			;de28
	ld hl,00000h		;de29
	ld a,010h		;de2c   ; 16 bits
L_DE2E:
	sla e		;de2e   ; el dividendo a la izquierda, al resto
	rl d		;de30
	adc hl,hl		;de32
	inc e			;de34
	sbc hl,bc		;de35   ; cabe?
	jp nc,L_DE3C		;de37
	add hl,bc			;de3a   ; no: se deshace
	dec e			;de3b
L_DE3C:
	dec a			;de3c
	jp nz,L_DE2E		;de3d
	ex de,hl			;de40   ; HL = el cociente, DE = el resto
	ret			;de41
c_eq:		; HL = 1 si HL == DE, 0 si no
	or a			;de42   ; HL - DE
	sbc hl,de		;de43
	ld hl,00000h		;de45   ; 0 si distintos
	ret nz			;de48
	inc hl			;de49   ; 1 si iguales
	ret			;de4a
c_ne:		; HL = 1 si HL != DE, 0 si no
	or a			;de4b   ; HL - DE
	sbc hl,de		;de4c
	ld hl,00000h		;de4e   ; 0 si iguales
	ret z			;de51
	inc l			;de52   ; 1 si distintos
	ret			;de53
c_ugt:		; HL = 1 si HL > DE (sin signo), 0 si no
	inc de			;de54   ; DE + 1: HL > DE es HL >= DE + 1
c_uge:		; HL = 1 si HL >= DE (sin signo), 0 si no
	or a			;de55   ; HL - DE
	sbc hl,de		;de56
	ld hl,00000h		;de58   ; 0 si es menor
	ret c			;de5b
	inc l			;de5c   ; 1 si no
	ret			;de5d
c_ult:		; HL = 1 si HL < DE (sin signo), 0 si no
	inc hl			;de5e   ; HL + 1: HL < DE es HL + 1 <= DE
c_ule:		; HL = 1 si HL <= DE (sin signo), 0 si no
	or a			;de5f   ; DE - HL
	ex de,hl			;de60
	sbc hl,de		;de61
	ld hl,00000h		;de63   ; 0 si DE < HL
	ret c			;de66
	inc l			;de67   ; 1 si no
	ret			;de68
c_switch:		; El switch de C: salta al caso L (0, 1, ...) de la tabla de palabras pegada detras del call; si no lo hay (0000), sigue detras de la tabla
	ld c,000h		;de69   ; C = el caso que se mira
	ld b,l			;de6b   ; B = el que se busca
	pop hl			;de6c   ; HL = la tabla (la vuelta del call)
L_DE6D:
	ld e,(hl)			;de6d   ; la palabra del caso
	inc hl			;de6e
	ld d,(hl)			;de6f
	inc hl			;de70
	ld a,d			;de71
	or e			;de72
	jr z,L_DE7C		;de73   ; 0000: no hay: por defecto
	ld a,b			;de75
	cp c			;de76
	jr z,L_DE7D		;de77   ; el que se busca?
	inc c			;de79
	jr L_DE6D		;de7a
L_DE7C:
	ex de,hl			;de7c   ; por defecto: detras de la tabla
L_DE7D:
	ex de,hl			;de7d   ; al caso
	jp (hl)			;de7e
c_strcpy:		; strcpy(HL, DE): copia la cadena DE (con su 0) en HL
	ex de,hl			;de7f
L_DE80:
	ld a,(de)			;de80   ; un byte de la cadena
	ld (hl),a			;de81
	or a			;de82   ; hasta el 0, que tambien se copia
	ret z			;de83
	inc hl			;de84
	inc de			;de85
	jr L_DE80		;de86

; ----------------------------------------------------------------------
; DATOS relleno_final: Ceros hasta el final de lo copiado (0xDEFF): la ROM
;   0x5F88-0x5FFF
;   0xde88..0xdf00  (120 bytes)
DATA_relleno_final:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; de88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; de98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dea8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; deb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dec8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ded8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dee8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; def8  ........
