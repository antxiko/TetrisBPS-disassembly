; ==========================================================================
; TETRIS - BPS (1988) - disquete v2 - cargador
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00100


; ======================================================================
; CODIGO 0x0100..0x01d4  (212 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== El cargador: la maquina, el disquete original, la pantalla de BPS y la carga del programa =====
; ----------------------------------------------------------------------
cargador:		; `jp 0103`: la entrada (el arranque salta a 0x0100)
	jp cargador_inicio		;0100   ; cargador_inicio: Sin interrupciones, la pila en 0xD800, y la RAM en las paginas 1 y 2 (la ranura
cargador_inicio:		; Sin interrupciones, la pila en 0xD800, y la RAM en las paginas 1 y 2 (la ranura de la pagina 3, que es RAM, puesta con ENASLT)
	di			;0103   ; sin interrupciones
	ld sp,0d800h		;0104   ; la pila bajo 0xD800
	in a,(0a8h)		;0107   ; las ranuras de ahora (0xA8)...
	ld (00268h),a		;0109   ; ...se guardan en 0x0268
	and 0c0h		;010c   ; la ranura de la pagina 3 (bits 6-7): la de la RAM
	rlca			;010e   ; bajada a los bits 0-1
	rlca			;010f
	ld hl,0fcc1h		;0110   ; EXPTBL: si esa ranura esta expandida
	ld e,a			;0113
	ld d,000h		;0114
	add hl,de			;0116
	ld e,000h		;0117   ; E = 0: sin subranura
	bit 7,(hl)		;0119   ; expandida?
	jr z,cargador_carga		;011b   ; no: A ya es la ranura
	ld e,a			;011d
	ld hl,0fcc5h		;011e   ; si: SLTTBL, la subranura de la pagina 3...
	add hl,de			;0121
	ld e,a			;0122
	ld a,(hl)			;0123
	and 0c0h		;0124   ; ...bits 6-7...
	rlca			;0126
	rlca			;0127
	rlca			;0128   ; ...a los bits 2-3...
	rlca			;0129
	or 080h		;012a   ; ...con el bit 7 de "expandida"
	add a,e			;012c   ; + la ranura
cargador_carga:		; Con la RAM puesta en las paginas 1 y 2: el VDP, la interrupcion, el teclado al arrancar (prueba de sonido), el disquete original, la pantalla de BPS, los graficos fijos y el programa
	ld hl,04000h		;012d   ; la pagina 1 (0x4000)...
	push af			;0130
	call 00024h		;0131   ; BIOS ENASLT - Switches to specified slot and page definitively | ...ENASLT: RAM
	pop af			;0134
	ld hl,08000h		;0135   ; la pagina 2 (0x8000)
	call 00024h		;0138   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: RAM
	di			;013b
	call prepara_vdp_cargador		;013c   ; prepara_vdp_cargador: puertos, ganchos y registros
	call pantalla_off		;013f   ; pantalla_off: la pantalla apagada mientras se prepara
	call interrupcion_off		;0142   ; interrupcion_off: sin interrupciones del VDP
	xor a			;0145   ; A = 0...
	call borra_pagina0		;0146   ; ...borra_pagina0: la pagina 0 de la VRAM a ceros
	xor a			;0149   ; R#7 = 0: el borde negro
	ld bc,(0d206h)		;014a   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;014e
	ld a,087h		;0150
	out (c),a		;0152
	call tecla_alguna		;0154   ; tecla_alguna: una tecla pulsada al arrancar?
	ld a,l			;0157   ; L = 1 si si...
	ld (00000h),a		;0158   ; ...en 0x0000: el programa la pasa a A112 y abre la prueba de sonido
	call disco_original		;015b   ; disco_original: el sector 41 del disquete (si no es el bueno, no vuelve)
	ld hl,00032h		;015e   ; el bloque 50 (0x32)...
	call pantalla_disco		;0161   ; ...la pantalla de BPS a la VRAM y la enciende (con la paleta de 02BC que puso prepara_vdp_cargador)
	di			;0164
	ld hl,00000h		;0165   ; a la RAM de 0x4000...
	ld de,00043h		;0168   ; ...el bloque 67 (0x43): los bloques de las piezas y las letras (lo mismo que la pagina 6 del cartucho)
	ld bc,04000h		;016b   ; (BC = 0x4000)
	call lee_bloque_bc		;016e   ; leer
	ld a,054h		;0171   ; la letra "T"...
	ld bc,00007h		;0173   ; ...color 7...
	ld d,0d8h		;0176   ; ...en X = 0xD8...
	ld e,085h		;0178   ; ...Y = 0x85
	call pinta_letra_cargador		;017a   ; pinta_letra_cargador
	ld a,04dh		;017d   ; la "M": "TM" junto al logotipo
	ld bc,00007h		;017f
	ld d,0e0h		;0182
	ld e,085h		;0184
	call pinta_letra_cargador		;0186   ; pinta_letra_cargador
	ld hl,00000h		;0189   ; y el programa: el bloque 55 (0x37)...
	ld de,00037h		;018c
	ld bc,06000h		;018f   ; ...en 0x6000
	call lee_bloque_bc		;0192   ; leer
	ld hl,00000h		;0195   ; el 56 en 0x7000
	ld de,00038h		;0198
	ld bc,07000h		;019b
	call lee_bloque_bc		;019e   ; lee_bloque_bc: Lee el bloque DE en BC (para lee_bloque
	ld hl,00000h		;01a1   ; el 57 en 0x8000
	ld de,00039h		;01a4
	ld bc,08000h		;01a7
	call lee_bloque_bc		;01aa   ; lee_bloque_bc: Lee el bloque DE en BC (para lee_bloque
	ld hl,00000h		;01ad   ; el 58 en 0x9000
	ld de,0003ah		;01b0
	ld bc,09000h		;01b3
	call lee_bloque_bc		;01b6   ; lee_bloque_bc: Lee el bloque DE en BC (para lee_bloque
	ld hl,00000h		;01b9   ; el 59 en 0xA000
	ld de,0003bh		;01bc
	ld bc,0a000h		;01bf   ; 0xA000 fila
	call lee_bloque_bc		;01c2   ; lee_bloque_bc: Lee el bloque DE en BC (para lee_bloque
	ld hl,00000h		;01c5   ; el 60 en 0xB000
	ld de,0003ch		;01c8
	ld bc,0b000h		;01cb
	call lee_bloque_bc		;01ce   ; lee_bloque_bc: Lee el bloque DE en BC (para lee_bloque
	jp 06000h		;01d1   ; al programa

; ----------------------------------------------------------------------
; DATOS letra_cargador_vars: Las variables de pinta_letra_cargador: 01D4 el
;   color (y 01D5 el color en el nibble alto), 01D6 la posicion (X, Y), y 01DA
;   el dibujo de la letra expandido (64 bytes: 16 x 8 puntos de 4 bits, para
;   el HMMC)
;   0x01d4..0x021a  (70 bytes)
DATA_letra_cargador_vars:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 01d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 01e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 01f4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0204  ................
	defb 000h,000h,000h,000h,000h,000h	; 0214

; ======================================================================
; CODIGO 0x021a..0x0267  (77 bytes)
; ======================================================================


pinta_letra_cargador:		; Pinta la letra A (codigo ASCII) en X = D, Y = E con el color C: su dibujo de 1 bit (de la tabla de letras del bloque 67, puntero en 4002) expandido a 4 bits por punto en 01DA y de alli a la pantalla con HMMC de 8 x 8. La pinta_letra del cartucho (809A)
	ld (001d4h),bc		;021a   ; el color
	ld (001d6h),de		;021e   ; la posicion
	sub 020h		;0222   ; de 0x20 (espacio) en adelante
	add a,a			;0224   ; * 4...
	add a,a			;0225
	ld h,000h		;0226
	ld l,a			;0228   ; ...* 4: * 16, el largo de cada letra
	add hl,hl			;0229
	add hl,hl			;022a
	push hl			;022b
	ld hl,04002h		;022c   ; el puntero a las letras (4002, del bloque 67)
	ld e,(hl)			;022f   ; DE = la palabra de (HL)
	inc hl			;0230
	ld d,(hl)			;0231
	pop hl			;0232
	add hl,de			;0233   ; HL = el dibujo de la letra
	ld a,(001d4h)		;0234   ; el color...
	add a,a			;0237   ; ...* 16: en el nibble alto
	add a,a			;0238
	add a,a			;0239
	add a,a			;023a
	ld (001d5h),a		;023b   ; 0x01D5 = color << 4
	ld de,(001d4h)		;023e   ; D = el color en el nibble alto, E = en el bajo
	ld b,h			;0242   ; BC = el dibujo
	ld c,l			;0243
	ld hl,001dah		;0244   ; a 01DA
	ld a,010h		;0247   ; 16 bytes de dibujo
	call L_084F		;0249   ; expande: 1 bit -> 4 bits con los colores de DE
	ld de,(001d6h)		;024c   ; la posicion
	ld b,008h		;0250   ; 8 x 8
	ld c,008h		;0252
	ld hl,001dah		;0254   ; desde 01DA
	call hmmc		;0257   ; HMMC a la pantalla
	ret			;025a
pantalla_disco:		; Una pantalla comprimida en parejas desde el bloque HL (un solo bloque): la de BPS (bloque 50) al arrancar
	push hl			;025b   ; DE = el bloque
	pop de			;025c
	call bloque_c000		;025d   ; lee el bloque en 0xC000
	call rle_parejas_cargador		;0260   ; lo descomprime a la VRAM
	call enciende		;0263   ; y enciende la pantalla (02AB)
	ret			;0266

; ----------------------------------------------------------------------
; DATOS ranuras_guardadas: 0x0268: las ranuras (0xA8) que habia al entrar
;   (cargador:0109)
;   0x0267..0x0269  (2 bytes)
DATA_ranuras_guardadas:
	defb 000h,000h	; 0267

; ======================================================================
; CODIGO 0x0269..0x02bc  (83 bytes)
; ======================================================================


bloque_c000:		; Lee el bloque DE en 0xC000; DE + 1
	ld bc,0c000h		;0269   ; a 0xC000
	ld hl,00000h		;026c
	push de			;026f
	call lee_bloque_bc		;0270   ; leer
	pop de			;0273   ; quita de la pila el argumento que se le paso
	inc e			;0274   ; el bloque siguiente
	ret			;0275
rle_parejas_cargador:		; Descomprime las parejas (cuantas, byte) de 0xC000 a la VRAM desde la direccion 0, hasta una cuenta 0 (la del programa es prog:B7E2)
	ld hl,00000h		;0276   ; VRAM 0x00000...
	ld a,040h		;0279
	call vram_escribe_dir		;027b   ; ...para escribir
	ld hl,0c000h		;027e   ; desde 0xC000
L_0281:
	ld a,(hl)			;0281   ; la cuenta
	or a			;0282   ; 0: se acabo
	ret z			;0283
	inc hl			;0284   ; el byte
	ld bc,(0d204h)		;0285   ; el puerto de datos del VDP
	ld b,a			;0289   ; B = cuantas veces
	ld a,(hl)			;028a   ; el byte
	inc hl			;028b
L_028C:
	out (c),a		;028c   ; a la VRAM...
	djnz L_028C		;028e   ; ...B veces
	jp L_0281		;0290   ; al siguiente par
lee_bloque_bc:		; Lee el bloque DE en BC (para lee_bloque: HL = destino)
	ld d,l			;0293   ; DE = el bloque (L)
	ld h,b			;0294   ; HL = el destino (BC)
	ld l,c			;0295
	call lee_bloque		;0296   ; lee_bloque
	ret			;0299
pantalla_off2:		; `call pantalla_off / ret` (SIN LLAMAR: ninguna referencia en el cargador)
	call pantalla_off		;029a   ; pantalla_off: R#1 bit 6 a 0
	ret			;029d
colores_v0:		; pon_color con A = 0 para C = 0x56 y 0x57 (SIN LLAMAR: ninguna referencia)
	ld a,000h		;029e
	ld c,056h		;02a0
	call pon_color		;02a2   ; pon_color: Color C (0x54 + n) de la paleta = la entrada A de la paleta de partida (AF46)  (
	ld c,057h		;02a5
	call pon_color		;02a7   ; pon_color: Color C (0x54 + n) de la paleta = la entrada A de la paleta de partida (AF46)  (
	ret			;02aa
enciende:		; `call pantalla_on / ret`: la pantalla encendida (pantalla_disco, 0263)
	call pantalla_on		;02ab   ; pantalla_on: R#1 bit 6 (BL)
	ret			;02ae
colores_v1:		; Igual que 029E con A = 1 (SIN LLAMAR: ninguna referencia)
	ld a,001h		;02af
	ld c,056h		;02b1
	call pon_color		;02b3   ; pon_color: Color C (0x54 + n) de la paleta = la entrada A de la paleta de partida (AF46)  (
	ld c,057h		;02b6
	call pon_color		;02b8   ; pon_color: Color C (0x54 + n) de la paleta = la entrada A de la paleta de partida (AF46)  (
	ret			;02bb

; ----------------------------------------------------------------------
; DATOS paleta_cargador: La paleta del cargador, 16 colores de 2 bytes
;   (0RRR0BBB, 00000GGG): la pone pon_paleta (039E, 03B5) al final de
;   prepara_vdp_cargador, y es la que tiene la pantalla de BPS
;   0x02bc..0x02dc  (32 bytes)
DATA_paleta_cargador:
	defb 000h,000h,016h,001h,061h,001h,065h,002h,011h,006h,027h,006h,061h,006h,066h,006h	; 02bc  ....a.e...'.a.f.
	defb 061h,006h,027h,003h,051h,001h,073h,003h,061h,006h,011h,004h,055h,005h,027h,003h	; 02cc  a.'.Q.s.a...U.'.

; ======================================================================
; CODIGO 0x02dc..0x0457  (379 bytes)
; ======================================================================


prepara_vdp_cargador:		; Los puertos del VDP (de la BIOS, 0x0006/0x0007 por RDSLT) a D200-D20A, la cadena de la interrupcion vacia, el gancho de 0x0038 y H.TIMI a la interrupcion, y los registros: SCREEN 7 (R#0 = 0x0A), pantalla apagada, R#2 = 0x1F, borde 0, R#9 = 0x80 (212 lineas), R#19 = 0x64, R#21 = 0x3B, R#22 = 0x05. La prepara_vdp del cartucho (81F8)
	ld a,(0fcc1h)		;02dc   ; la BIOS...
	ld hl,00006h		;02df   ; ...su byte 0x0006: el puerto de lectura del VDP
	call 0000ch		;02e2   ; BIOS RDSLT - Reads the value of an address in another slot | RDSLT
	ld hl,00000h		;02e5   ; D200 y D202 a cero
	ld (0d200h),hl		;02e8   ; 0xD200 variable de vram_a_c000
	ld (0d202h),hl		;02eb   ; 0xD202 variable de espera_vdp, interrupcion, lmmc
	ld (0d200h),a		;02ee   ; D200 = el puerto de datos (lectura)
	inc a			;02f1   ; D202 = el de estado (+1)
	ld (0d202h),a		;02f2   ; 0xD202 variable de espera_vdp, interrupcion, lmmc
	ld a,(0fcc1h)		;02f5
	ld hl,00007h		;02f8   ; el byte 0x0007: el de escritura
	call 0000ch		;02fb   ; BIOS RDSLT - Reads the value of an address in another slot | RDSLT
	ld hl,00000h		;02fe   ; D204-D20A a cero
	ld (0d204h),hl		;0301
	ld (0d206h),hl		;0304   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	ld (0d208h),hl		;0307   ; 0xD208 variable de pon_color, pon_paleta
	ld (0d20ah),hl		;030a   ; 0xD20A variable de borra_pagina0, hmmc, hmmm
	ld (0d204h),a		;030d   ; D204 = datos (escritura)
	inc a			;0310
	ld (0d206h),a		;0311   ; D206 = registros (+1)
	inc a			;0314
	ld (0d208h),a		;0315   ; D208 = paleta (+2)
	inc a			;0318
	ld (0d20ah),a		;0319   ; D20A = registros indirectos (+3)
	di			;031c   ; sin interrupciones
	xor a			;031d
	ld (0d226h),a		;031e   ; R#15 puesto: 0
	ld (0d22bh),a		;0321   ; nada en marcha
	call cadena_quita		;0324   ; las cuatro ranuras de la cadena de la interrupcion vacias
	ld a,001h		;0327
	call cadena_quita		;0329   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,002h		;032c
	call cadena_quita		;032e   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,003h		;0331
	call cadena_quita		;0333   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,0c9h		;0336   ; `ret` en D21E
	ld (0d21eh),a		;0338
	ld a,0c3h		;033b   ; `jp` en 0x0038...
	ld (00038h),a		;033d
	ld (0fd9fh),a		;0340   ; ...y en H.TIMI (FD9F)...
	ld hl,interrupcion		;0343   ; ...a la interrupcion del cargador
	ld (00039h),hl		;0346
	ld (0fda0h),hl		;0349
	ld a,00ah		;034c   ; R#0 = 0x0A: SCREEN 7 (G6)
	ld bc,(0d206h)		;034e   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;0352
	ld (0f3dfh),a		;0354   ; (y en RG0SAV)
	ld a,080h		;0357
	out (c),a		;0359
	ld a,000h		;035b   ; R#1 = 0: pantalla apagada
	out (c),a		;035d
	ld (0f3e0h),a		;035f
	ld a,081h		;0362
	out (c),a		;0364
	ld a,01fh		;0366   ; R#2 = 0x1F: la pagina 0
	out (c),a		;0368
	ld (0f3e1h),a		;036a
	ld a,082h		;036d
	out (c),a		;036f
	xor a			;0371   ; R#7 = 0: el borde negro
	ld (0f3e6h),a		;0372
	out (c),a		;0375
	ld a,087h		;0377
	out (c),a		;0379
	ld a,080h		;037b   ; R#9 = 0x80: 212 lineas
	ld (0ffe8h),a		;037d
	out (c),a		;0380
	ld a,089h		;0382
	out (c),a		;0384
	ld a,064h		;0386   ; R#19 = 0x64
	out (c),a		;0388
	ld a,093h		;038a
	out (c),a		;038c
	ld a,03bh		;038e   ; R#21 = 0x3B
	out (c),a		;0390
	ld a,095h		;0392
	out (c),a		;0394
	ld a,005h		;0396   ; R#22 = 0x05
	out (c),a		;0398
	ld a,096h		;039a
	out (c),a		;039c
pon_paleta:		; (copia de la de prog: sus direcciones son las de prog) R#8 = 0x2A (VRAM de 64 KB, sprites apagados) y la paleta de partida (AF46)
	di			;039e
	ld bc,(0d206h)		;039f   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	ld a,02ah		;03a3
	out (c),a		;03a5
	ld (0ffe7h),a		;03a7   ; 0xFFE7 variable de pon_paleta
	ld a,088h		;03aa
	out (c),a		;03ac
	xor a			;03ae
	out (c),a		;03af
	ld a,090h		;03b1
	out (c),a		;03b3
	ld hl,002bch		;03b5
	ld bc,(0d208h)		;03b8   ; los 16 colores por el puerto 0x9A
	ld b,010h		;03bc
L_03BE:
	ld a,(hl)			;03be   ; rojo y azul
	out (c),a		;03bf
	inc hl			;03c1
	ld a,(hl)			;03c2   ; verde
	out (c),a		;03c3
	inc hl			;03c5
	djnz L_03BE		;03c6
	ret			;03c8
pon_screen7:		; (copia de la de prog: sus direcciones son las de prog) R#0 = 0x0A (G6, SCREEN 7), pantalla encendida y la interrupcion (SIN LLAMAR)
	di			;03c9
	ld a,00ah		;03ca
	ld bc,(0d206h)		;03cc   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;03d0
	ld (0f3dfh),a		;03d2   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;03d5
	out (c),a		;03d7
	ld a,000h		;03d9
	out (c),a		;03db
	ld (0f3e0h),a		;03dd   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;03e0
	out (c),a		;03e2
	call interrupcion_on		;03e4   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ei			;03e7
	ret			;03e8
pon_screen8:		; (copia de la de prog: sus direcciones son las de prog) R#0 = 0x0E (G7, SCREEN 8), pantalla encendida y la interrupcion (SIN LLAMAR)
	di			;03e9
	ld a,00eh		;03ea
	ld bc,(0d206h)		;03ec   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;03f0
	ld (0f3dfh),a		;03f2   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;03f5
	out (c),a		;03f7
	ld a,000h		;03f9
	out (c),a		;03fb
	ld (0f3e0h),a		;03fd   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;0400
	out (c),a		;0402
	call interrupcion_on		;0404   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ei			;0407
	ret			;0408

; ----------------------------------------------------------------------
; ===== La interrupcion: 0x0038 (la RAM en la pagina 0) y H.TIMI saltan aqui =====
; ----------------------------------------------------------------------
interrupcion:		; (copia de la de prog: sus direcciones son las de prog) Lee S#0 (o S#15 si hay otro puesto), corre la cadena de D20E (hasta cuatro rutinas) y cuenta 0..16
	push af			;0409   ; se guardan los registros
	push bc			;040a
	push de			;040b
	push hl			;040c
	ld a,(0ffeeh)		;040d   ; R#15 que hay puesto (FFEE)
	or a			;0410
	jp z,L_0434		;0411   ; 0: lee S#0 directamente
	ld h,a			;0414   ; H = el R#15 que habia
	xor a			;0415   ; R#15 = 0...
	ld bc,(0d206h)		;0416   ; si no, pasa a S#0, lo lee y deja R#15 como estaba
	out (c),a		;041a   ; ...para leer S#0
	ld a,08fh		;041c
	out (c),a		;041e
	ld l,c			;0420   ; L = el puerto de registros
	ld bc,(0d202h)		;0421   ; 0xD202 argumento de prepara_vdp
	in a,(c)		;0425   ; S#0 (y con eso se reconoce la interrupcion)
	ld (0d20ch),a		;0427   ; 0xD20C variable de interrupcion
	ld c,l			;042a   ; C = el puerto de registros otra vez
	out (c),h		;042b   ; R#15 como estaba
	ld a,08fh		;042d
	out (c),a		;042f
	jp L_043D		;0431
L_0434:
	ld bc,(0d202h)		;0434   ; 0xD202 argumento de prepara_vdp
	in a,(c)		;0438
	ld (0d20ch),a		;043a   ; 0xD20C variable de interrupcion
L_043D:
	call 0d20eh		;043d   ; la cadena de la interrupcion: hasta cuatro `call` (D20E)
	ld a,(00457h)		;0440   ; la cuenta de 0 a 16 de B0E1
	inc a			;0443
	ld (00457h),a		;0444   ; 0xB0E1 variable de interrupcion
	cp 011h		;0447
	jp c,L_0450		;0449
	xor a			;044c
	ld (00457h),a		;044d   ; 0xB0E1 variable de interrupcion
L_0450:
	pop hl			;0450
	pop de			;0451
	pop bc			;0452
	pop af			;0453
	ei			;0454
	reti		;0455   ; la salida: la de un gancho de la BIOS no vuelve a la BIOS

; ----------------------------------------------------------------------
; DATOS cuenta_interrupcion: La cuenta de 0 a 16 que la interrupcion sube en
;   cada cuadro (0440-044D)
;   0x0457..0x0458  (1 bytes)
DATA_cuenta_interrupcion:
	defb 001h	; 0457

; ======================================================================
; CODIGO 0x0458..0x0622  (458 bytes)
; ======================================================================


cadena_pon:		; (copia de la de prog: sus direcciones son las de prog) Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion: `call HL / di` en D20E + 4*A
	di			;0458   ; HL = D20E + A * 4: la ranura
	push hl			;0459
	ld hl,0d20eh		;045a
	add a,a			;045d
	add a,a			;045e
	ld e,a			;045f
	ld d,000h		;0460
	add hl,de			;0462
	ld (hl),0cdh		;0463   ; `call`
	inc hl			;0465
	pop de			;0466
	ld (hl),e			;0467   ; la direccion
	inc hl			;0468
	ld (hl),d			;0469
	inc hl			;046a
	ld (hl),0f3h		;046b   ; `di` detras: la siguiente vuelve con las interrupciones cerradas
	ret			;046d
cadena_quita:		; (copia de la de prog: sus direcciones son las de prog) Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	di			;046e
	push de			;046f
	push hl			;0470
	ld hl,0d20eh		;0471   ; HL = D20E + A * 4
	add a,a			;0474
	add a,a			;0475
	ld e,a			;0476
	ld d,000h		;0477
	add hl,de			;0479
	xor a			;047a   ; cuatro ceros: cuatro nops
	ld (hl),a			;047b
	inc hl			;047c
	ld (hl),a			;047d
	inc hl			;047e
	ld (hl),a			;047f
	inc hl			;0480
	ld (hl),a			;0481
	pop hl			;0482
	pop de			;0483
	ret			;0484
interrupcion_on:		; (copia de la de prog: sus direcciones son las de prog) El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1: la interrupcion de cuadro encendida; ei
	di			;0485
	push af			;0486
	push bc			;0487
	ld a,0c3h		;0488
	ld (00038h),a		;048a
	ld (0fd9fh),a		;048d   ; 0xFD9F variable de interrupcion_on, prepara_vdp
	ld bc,00409h		;0490
	ld (00039h),bc		;0493
	ld (0fda0h),bc		;0497   ; 0xFDA0 argumento de interrupcion_on
	ld a,(0f3e0h)		;049b   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	or 020h		;049e
	ld bc,(0d206h)		;04a0   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;04a4
	ld (0f3e0h),a		;04a6   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;04a9
	out (c),a		;04ab
	pop bc			;04ad
	pop af			;04ae
	ei			;04af
	ret			;04b0
interrupcion_off:		; (copia de la de prog: sus direcciones son las de prog) IE1 (R#0) e IE0 (R#1) apagados: ninguna interrupcion del VDP
	di			;04b1
	push af			;04b2
	push bc			;04b3
	ld a,(0f3dfh)		;04b4   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	and 0efh		;04b7
	ld bc,(0d206h)		;04b9   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;04bd
	ld (0f3dfh),a		;04bf   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;04c2
	out (c),a		;04c4
	ld a,(0f3e0h)		;04c6   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	and 0dfh		;04c9
	ld bc,(0d206h)		;04cb   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;04cf
	ld (0f3e0h),a		;04d1   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;04d4
	out (c),a		;04d6
	pop bc			;04d8
	pop af			;04d9
	ret			;04da
pon_color:		; (copia de la de prog: sus direcciones son las de prog) Color C (0x54 + n) de la paleta = la entrada A de la paleta de partida (AF46)  (en el cartucho SIN LLAMAR; en el disco la nombra 02A2, 02A7, 02B3)
	push af			;04db   ; se guardan los registros
	push bc			;04dc
	push de			;04dd
	push hl			;04de
	add a,a			;04df   ; A * 2: la entrada de la paleta
	ld e,a			;04e0   ; E = A * 2
	di			;04e1   ; sin interrupciones mientras se escribe al VDP
	ld a,c			;04e2   ; el color: C - 0x54
	sub 054h		;04e3
	ld bc,(0d206h)		;04e5   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;04e9   ; R#16 = el color de la paleta
	ld a,090h		;04eb   ; al R#16
	out (c),a		;04ed
	ei			;04ef   ; otra vez con interrupciones
	ld d,000h		;04f0   ; DE = A * 2
	ld hl,002bch		;04f2   ; la entrada A de la paleta de partida
	add hl,de			;04f5   ; HL = la entrada A de la paleta (02BC)
	ld bc,(0d208h)		;04f6   ; 0xD208 variable de pon_color, pon_paleta, prepara_vdp
	ld a,(hl)			;04fa   ; rojo y azul
	out (c),a		;04fb   ; al puerto de la paleta
	inc hl			;04fd
	ld a,(hl)			;04fe   ; verde
	out (c),a		;04ff   ; al puerto de la paleta
	pop hl			;0501
	pop de			;0502
	pop bc			;0503
	pop af			;0504
	ret			;0505
vram_lee_dir:		; (copia de la de prog: sus direcciones son las de prog) Direccion de VRAM para LEER: A = bloque de 16 KB, HL = direccion (R#14 y puerto 0x99)
	call espera_vdp		;0506   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	push bc			;0509
	push hl			;050a
	ld b,001h		;050b
	jp L_0517		;050d
vram_escribe_dir:		; (copia de la de prog: sus direcciones son las de prog) Direccion de VRAM para ESCRIBIR: A = 0x40 | bloque de 16 KB, HL = direccion (R#14 y puerto 0x99)
	call espera_vdp		;0510   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	push bc			;0513
	push hl			;0514
	ld b,000h		;0515
L_0517:
	sla h		;0517   ; H = la direccion de VRAM, bits 14-15 a B (con lo que trajera de A)
	rl b		;0519   ; al R#14
	sla h		;051b
	rl b		;051d
	srl h		;051f
	srl h		;0521
	add a,h			;0523
	ld h,a			;0524
	ld a,b			;0525   ; A = los bits altos (R#14)
	di			;0526
	ld bc,(0d206h)		;0527   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;052b   ; R#14...
	ld a,08eh		;052d   ; ...= 0x8E
	out (c),a		;052f
	ld (0ffedh),a		;0531   ; 0xFFED variable de vram_escribe_dir
	ld a,l			;0534   ; el byte bajo de la direccion
	out (c),a		;0535
	ld a,h			;0537   ; el alto, con el bit de escribir (0x40) sumado en A
	out (c),a		;0538
	pop hl			;053a
	pop bc			;053b
	ei			;053c
	ret			;053d
ret_suelto_053e:		; Un segundo `ret` detras del de 053D: nadie llega aqui
	ret			;053e
espera_vdp:		; (copia de la de prog: sus direcciones son las de prog) Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	push af			;053f
	push bc			;0540
	di			;0541
	ld a,002h		;0542
	ld (0ffeeh),a		;0544   ; 0xFFEE variable de espera_vdp, interrupcion
	ld bc,(0d206h)		;0547   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;054b
	ld a,08fh		;054d
	out (c),a		;054f
	ei			;0551
	ld bc,(0d202h)		;0552   ; 0xD202 argumento de prepara_vdp
L_0556:
	in a,(c)		;0556
	and 001h		;0558
	jp nz,L_0556		;055a
	di			;055d
	xor a			;055e
	ld (0ffeeh),a		;055f   ; 0xFFEE variable de espera_vdp, interrupcion
	ld bc,(0d206h)		;0562   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;0566
	ld a,08fh		;0568
	out (c),a		;056a
	ei			;056c
	pop bc			;056d
	pop af			;056e
	ret			;056f
borra_pagina1:		; (copia de la de prog: sus direcciones son las de prog) HMMV de toda la pagina 1 con el byte A (SIN LLAMAR)
	push bc			;0570
	push hl			;0571
	ld h,001h		;0572
	jp L_057B		;0574
borra_pagina0:		; (copia de la de prog: sus direcciones son las de prog) HMMV de toda la pagina 0 con el byte A (512 x 212 = 0x200 x 0xD4)
	push bc			;0577
	push hl			;0578
	ld h,000h		;0579
L_057B:
	ld l,a			;057b   ; L = el byte con que se rellena (A)
	ld bc,(0d206h)		;057c   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	call espera_vdp		;0580   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	di			;0583   ; sin interrupciones
	ld a,024h		;0584   ; R#36 en adelante, con autoincremento (R#17 = 0x24)
	out (c),a		;0586
	ld a,091h		;0588
	out (c),a		;058a
	ei			;058c
	ld bc,(0d20ah)		;058d   ; el puerto de registros indirectos (R#17 los va contando)
	xor a			;0591
	out (c),a		;0592   ; R#36-37: DX = 0
	out (c),a		;0594
	out (c),a		;0596   ; R#38: DY = 0...
	out (c),h		;0598   ; R#39: la pagina (H)
	out (c),a		;059a   ; R#40-41: NX = 0 (512: todo el ancho)
	out (c),a		;059c
	ld h,0d4h		;059e   ; NY = 0xD4 (212 lineas)
	out (c),h		;05a0   ; R#42
	out (c),a		;05a2   ; R#43
	out (c),l		;05a4   ; R#44: el byte del relleno
	out (c),a		;05a6   ; R#45: ARG = 0
	ld a,0c0h		;05a8   ; HMMV
	out (c),a		;05aa
	pop hl			;05ac   ; se recuperan HL y BC
	pop bc			;05ad
	ret			;05ae
hmmc_lento:		; (copia de la de prog: sus direcciones son las de prog) HMMC con la orden 0xF0 (A = 1: R#45 = 1, el otro sentido) desde HL: B x C puntos a (D, E)
	ld a,0f0h		;05af
	ld (0d222h),a		;05b1   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	ld a,001h		;05b4
	jp L_05BF		;05b6
hmmc:		; (copia de la de prog: sus direcciones son las de prog) Orden HMMC (0xF0): manda los bytes de HL a la pantalla, un rectangulo de B x C en X = D * 2, Y = E
	ld a,0f0h		;05b9
	ld (0d222h),a		;05bb   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	xor a			;05be
L_05BF:
	push bc			;05bf   ; BC (el tamano) dos veces en la pila
	push bc			;05c0
	push af			;05c1   ; A (la pagina) a la pila
	call espera_vdp		;05c2   ; que acabe la orden de antes
	di			;05c5
	ld a,024h		;05c6   ; R#17 = 0x24: R#36 en adelante, con autoincremento
	ld bc,(0d206h)		;05c8   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;05cc   ; R#17...
	ld a,091h		;05ce
	out (c),a		;05d0
	ei			;05d2
	ld bc,(0d20ah)		;05d3   ; el puerto de registros indirectos
	xor a			;05d7   ; A = 0, B = 0
	ld b,a			;05d8
	sla d		;05d9   ; DX = D * 2 (en SCREEN 7 un byte son 2 puntos)
	rla			;05db
	out (c),d		;05dc   ; R#36: DX bajo
	out (c),a		;05de   ; R#37: DX alto (el bit que salio)
	pop af			;05e0   ; A = la pagina
	out (c),e		;05e1   ; R#38: DY = E
	out (c),a		;05e3   ; R#39: la pagina
	pop de			;05e5   ; DE = el tamano
	xor a			;05e6
	sla d		;05e7   ; NX = D * 2
	rla			;05e9
	out (c),d		;05ea   ; R#40: NX bajo
	out (c),a		;05ec   ; R#41: NX alto
	out (c),e		;05ee   ; R#42: NY = E
	out (c),b		;05f0   ; R#43: 0
	ld a,(hl)			;05f2   ; el primer byte va en R#44
	inc hl			;05f3
	out (c),a		;05f4   ; R#44
	out (c),b		;05f6   ; R#45: ARG = 0
	ld a,(0d222h)		;05f8   ; la orden...
	out (c),a		;05fb   ; ...R#46: empieza
	di			;05fd   ; los demas por el puerto 0x9B (R#44 sin autoincremento)
	ld bc,(0d206h)		;05fe   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	ld a,0ach		;0602   ; R#17 = 0xAC: R#44 fijo
	out (c),a		;0604
	ld a,091h		;0606
	out (c),a		;0608
	ei			;060a
	ld bc,(0d20ah)		;060b   ; 0xD20A variable de borra_pagina0, hmmc, hmmm
	pop de			;060f
L_0610:
	ld b,d			;0610   ; C filas de B bytes
	otir		;0611
	dec e			;0613
	jp nz,L_0610		;0614
	ret			;0617
lmmc_op:		; (copia de la de prog: sus direcciones son las de prog) LMMC con la operacion logica A (0xB0 | op): los bytes de HL a la pantalla, punto a punto (SIN LLAMAR)
	or 0b0h		;0618
	ld (0d222h),a		;061a   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	ld a,001h		;061d
	jp lmmc		;061f   ; lmmc: LMMC

; ----------------------------------------------------------------------
; DATOS lmmc_op_hueco: Bytes sin uso entre rutinas (como el cartucho en 853D)
;   0x0622..0x0628  (6 bytes)
DATA_lmmc_op_hueco:
	defb 0f6h,0b0h,032h,022h,0d2h,0afh	; 0622

; ======================================================================
; CODIGO 0x0628..0x086d  (581 bytes)
; ======================================================================


lmmc:		; (copia de la de prog: sus direcciones son las de prog) (cartucho) LMMC: manda los bytes de HL a la pantalla esperando a que el VDP pida cada uno (S#2 TR)
	push bc			;0628   ; BC (el tamano) a la pila
	push af			;0629   ; A (la pagina) a la pila
	call espera_vdp		;062a   ; que acabe la orden de antes
	di			;062d
	ld a,024h		;062e   ; R#17 = 0x24: R#36 en adelante, con autoincremento
	ld bc,(0d206h)		;0630   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;0634
	ld a,091h		;0636
	out (c),a		;0638
	ei			;063a
	ld bc,(0d20ah)		;063b   ; el puerto de registros indirectos
	xor a			;063f   ; A = 0, B = 0
	ld b,a			;0640
	sla d		;0641   ; DX = D * 2 (en SCREEN 7 un byte son 2 puntos)
	rla			;0643
	out (c),d		;0644   ; R#36: DX bajo
	out (c),a		;0646   ; R#37: DX alto
	pop af			;0648   ; A = la pagina
	out (c),e		;0649   ; R#38: DY = E
	out (c),a		;064b   ; R#39: la pagina
	pop de			;064d   ; DE = el tamano
	xor a			;064e
	sla d		;064f   ; NX = D * 2
	rla			;0651
	out (c),d		;0652   ; R#40
	out (c),a		;0654   ; R#41
	out (c),e		;0656   ; R#42: NY = E
	out (c),b		;0658   ; R#43: 0
	ld a,(hl)			;065a   ; el primer byte...
	inc hl			;065b
	out (c),a		;065c   ; ...R#44
	out (c),b		;065e   ; R#45: ARG = 0
	ld a,(0d222h)		;0660   ; la orden (LMMC con su operacion)...
	out (c),a		;0663   ; ...R#46: empieza
	di			;0665
	ld bc,(0d206h)		;0666   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	ld a,0ach		;066a   ; R#17 = 0xAC: R#44 fijo para los demas
	out (c),a		;066c
	ld a,091h		;066e
	out (c),a		;0670
	ld a,002h		;0672   ; R#15 = 2...
	out (c),a		;0674
	ld a,08fh		;0676   ; ...para leer S#2 (TR: listo para otro byte)
	out (c),a		;0678
	ld a,(0d202h)		;067a   ; parchea el `in a,(n)` con el puerto de estado (D202)
	ld (L_0684+1),a		;067d
	ld bc,(0d20ah)		;0680   ; 0xD20A variable de borra_pagina0, hmmc, hmmm
L_0684:
	in a,(001h)		;0684   ; (cartucho) el estado (S#2; el puerto parcheado en 8598)
	bit 0,a		;0686   ; CE a 0: la orden acabo
	jr z,L_0694		;0688
	bit 7,a		;068a   ; TR: el VDP pide otro byte
	jp z,L_0684		;068c
	outi		;068f   ; el siguiente por el puerto 0x9B
	jp L_0684		;0691
L_0694:
	call espera_vdp		;0694   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	ei			;0697
	ret			;0698
lmmm_op_00:		; (copia de la de prog) LMMM (0x90 | op) con DIX = 0, DIY = 1 (SIN LLAMAR: ninguna referencia en el cargador)
	or 090h		;0699   ; la orden 0x90 con la operacion logica
	ld (0d222h),a		;069b   ; se guarda
	jp L_06BE		;069e   ; a la parte comun
lmmm_op_10:		; (copia de la de prog) LMMM, DIX = 1, DIY = 0 (SIN LLAMAR)
	or 090h		;06a1   ; la orden 0x90 con la operacion logica
	ld (0d222h),a		;06a3   ; se guarda
	jp L_06ED		;06a6   ; a la parte comun
lmmm_op_11:		; (copia de la de prog) LMMM, DIX = 1, DIY = 1 (SIN LLAMAR)
	or 090h		;06a9   ; la orden 0x90 con la operacion logica
	ld (0d222h),a		;06ab   ; se guarda
	jp L_06CE		;06ae   ; a la parte comun
lmmm_op_0:		; (copia de la de prog) LMMM, DIX = 0, DIY = 0 (SIN LLAMAR)
	or 090h		;06b1   ; la orden 0x90 con la operacion logica
	ld (0d222h),a		;06b3   ; se guarda
	jp L_06DE		;06b6   ; a la parte comun
hmmm_01:		; (copia de la de prog: sus direcciones son las de prog) HMMM (0xD0) copia un rectangulo de VRAM a VRAM: de (D, E) a (H, L), tamano B x C, hacia la izquierda y abajo
	ld a,0d0h		;06b9
	ld (0d222h),a		;06bb   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
L_06BE:
	xor a			;06be
	ld (0d220h),a		;06bf   ; 0xD220 variable de hmmm, hmmm_00, hmmm_01
	inc a			;06c2
	ld (0d221h),a		;06c3   ; 0xD221 variable de hmmm, hmmm_00, hmmm_01
	jp L_06F6		;06c6
hmmm_11:		; (copia de la de prog: sus direcciones son las de prog) HMMM (0xD0) hacia la izquierda y arriba
	ld a,0d0h		;06c9
	ld (0d222h),a		;06cb   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
L_06CE:
	ld a,001h		;06ce
	ld (0d220h),a		;06d0   ; 0xD220 variable de hmmm, hmmm_00, hmmm_01
	ld (0d221h),a		;06d3   ; 0xD221 variable de hmmm, hmmm_00, hmmm_01
	jp L_06F6		;06d6
hmmm_00:		; (copia de la de prog: sus direcciones son las de prog) HMMM (0xD0) hacia la derecha y abajo (SIN LLAMAR)
	ld a,0d0h		;06d9
	ld (0d222h),a		;06db   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
L_06DE:
	or a			;06de
	ld (0d220h),a		;06df   ; 0xD220 variable de hmmm, hmmm_00, hmmm_01
	ld (0d221h),a		;06e2   ; 0xD221 variable de hmmm, hmmm_00, hmmm_01
	jp L_06F6		;06e5
hmmm:		; (copia de la de prog: sus direcciones son las de prog) HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba): origen (D, E), destino (H, L), tamano B x C
	ld a,0d0h		;06e8
	ld (0d222h),a		;06ea   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
L_06ED:
	ld a,001h		;06ed
	ld (0d220h),a		;06ef   ; 0xD220 variable de hmmm, hmmm_00, hmmm_01
	xor a			;06f2
	ld (0d221h),a		;06f3   ; 0xD221 variable de hmmm, hmmm_00, hmmm_01
L_06F6:
	push bc			;06f6   ; BC (el tamano) a la pila
	call espera_vdp		;06f7   ; que acabe la orden de antes
	di			;06fa
	ld a,020h		;06fb   ; R#32 en adelante: SX, SY, DX, DY, NX, NY
	ld bc,(0d206h)		;06fd   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;0701   ; R#17...
	ld a,091h		;0703
	out (c),a		;0705
	ei			;0707
	ld bc,(0d20ah)		;0708   ; el puerto de registros indirectos
	xor a			;070c   ; A = 0, B = 0
	ld b,a			;070d
	sla d		;070e   ; SX = D * 2
	rla			;0710
	out (c),d		;0711   ; R#32: SX bajo
	out (c),a		;0713   ; R#33: SX alto
	out (c),e		;0715   ; R#34: SY = E
	ld a,(0d220h)		;0717   ; la pagina de origen...
	out (c),a		;071a   ; ...R#35
	xor a			;071c
	sla h		;071d   ; DX = H * 2
	rla			;071f
	out (c),h		;0720   ; R#36: DX bajo
	out (c),a		;0722   ; R#37: DX alto
	out (c),l		;0724   ; R#38: DY = L
	ld a,(0d221h)		;0726   ; la pagina de destino...
	out (c),a		;0729   ; ...R#39
	pop de			;072b   ; DE = el tamano
	xor a			;072c
	sla d		;072d   ; NX = D * 2
	rla			;072f
	out (c),d		;0730   ; R#40
	out (c),a		;0732   ; R#41
	out (c),e		;0734   ; R#42: NY = E
	out (c),b		;0736   ; R#43: 0
	out (c),b		;0738   ; R#44: 0
	ld a,(0d226h)		;073a   ; el ARG (la direccion)...
	out (c),a		;073d   ; ...R#45
	ld a,(0d222h)		;073f   ; la orden
	out (c),a		;0742   ; R#46: la orden, que empieza
	ei			;0744
	ret			;0745
linea:		; (copia de la de prog: sus direcciones son las de prog) Orden LINE (0x70 | op en A): de (H, L) a (D, E) con el color de la pila
	push af			;0746   ; A (la orden) y BC a la pila
	push bc			;0747
	call espera_vdp		;0748   ; que acabe la orden de antes
	di			;074b
	ld bc,(0d206h)		;074c   ; R#17 = 0x24: R#36 en adelante
	ld a,024h		;0750
	out (c),a		;0752
	ld a,091h		;0754
	out (c),a		;0756
	ld bc,(0d20ah)		;0758   ; el puerto de registros indirectos
	xor a			;075c
	ld b,h			;075d   ; B = la X de partida
	sla h		;075e   ; DX = H * 2
	rla			;0760
	out (c),h		;0761   ; R#36
	out (c),a		;0763   ; R#37
	xor a			;0765
	out (c),l		;0766   ; R#38: DY = L
	out (c),a		;0768   ; R#39: 0
	ld a,b			;076a   ; la X de partida...
	sub d			;076b   ; ...- la de llegada: el largo en X
	ld d,004h		;076c   ; hacia la izquierda (bit 2 de ARG) si sale positivo
	jp nc,L_0775		;076e
	ld d,000h		;0771   ; si no, hacia la derecha...
	neg		;0773   ; ...y el largo en positivo
L_0775:
	ld h,a			;0775   ; DX: hacia la izquierda si hace falta (R#45 bit 2)
	ld a,l			;0776
	sub e			;0777
	ld e,008h		;0778
	jp nc,L_0781		;077a
	ld e,000h		;077d   ; DY: hacia arriba (bit 3)
	neg		;077f
L_0781:
	ld l,a			;0781   ; el mayor de los dos lados es el largo de la linea
	cp h			;0782
	jp c,L_0797		;0783
	xor a			;0786   ; mas ancha que alta: NX = ancho, NY = alto, MAJ 0
	out (c),l		;0787
	out (c),a		;0789
	sla h		;078b
	rla			;078d
	out (c),h		;078e
	out (c),a		;0790
	ld a,001h		;0792   ; MAJ = 1 (R#45 bit 0)
	jp L_07A5		;0794
L_0797:
	xor a			;0797   ; mas alta que ancha: al reves
	sla h		;0798
	rla			;079a
	out (c),h		;079b
	out (c),a		;079d
	xor a			;079f
	out (c),l		;07a0
	out (c),a		;07a2
	xor a			;07a4
L_07A5:
	or d			;07a5   ; los sentidos y MAJ en R#45
	or e			;07a6
	pop hl			;07a7   ; el color
	out (c),h		;07a8
	out (c),a		;07aa
	pop af			;07ac
	or 070h		;07ad   ; LINE con su operacion
	out (c),a		;07af
	ei			;07b1
	ret			;07b2
hmmv_atras:		; (copia de la de prog: sus direcciones son las de prog) HMMV (0x0C... A = 1: sentido al reves) (de prog:B444)
	push af			;07b3
	push bc			;07b4
	ld a,001h		;07b5
	jp L_07BD		;07b7
hmmv:		; (copia de la de prog: sus direcciones son las de prog) HMMV: rellena un rectangulo B x C en (D * 2, E) con el byte L
	push af			;07ba
	push bc			;07bb
	xor a			;07bc
L_07BD:
	push af			;07bd   ; A (el color) a la pila
	call espera_vdp		;07be   ; que acabe la orden de antes
	di			;07c1
	ld a,024h		;07c2   ; R#17 = 0x24: R#36 en adelante, con autoincremento
	ld bc,(0d206h)		;07c4   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;07c8
	ld a,091h		;07ca
	out (c),a		;07cc
	ei			;07ce
	ld bc,(0d20ah)		;07cf   ; el puerto de registros indirectos
	xor a			;07d3   ; A = 0, B = 0
	ld b,a			;07d4
	sla d		;07d5   ; DX = D * 2
	rla			;07d7
	out (c),d		;07d8   ; R#36
	out (c),a		;07da   ; R#37
	pop af			;07dc   ; A = la pagina
	out (c),e		;07dd   ; R#38: DY = E
	out (c),a		;07df   ; R#39
	pop de			;07e1   ; DE = el tamano
	xor a			;07e2
	sla d		;07e3   ; NX = D * 2
	rla			;07e5
	out (c),d		;07e6   ; R#40
	out (c),a		;07e8   ; R#41
	out (c),e		;07ea   ; R#42: NY = E
	out (c),b		;07ec   ; R#43: 0
	pop af			;07ee   ; el color...
	out (c),a		;07ef   ; ...R#44
	ld a,(0d226h)		;07f1   ; ARG...
	out (c),a		;07f4   ; ...R#45
	out (c),l		;07f6   ; R#46: la orden (L), que empieza
	ret			;07f8
pantalla_on:		; (copia de la de prog: sus direcciones son las de prog) R#1 bit 6 (BL): la pantalla encendida
	push af			;07f9
	push bc			;07fa
	di			;07fb
	ld a,(0f3e0h)		;07fc   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld bc,(0d206h)		;07ff   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	or 040h		;0803
	ld (0f3e0h),a		;0805   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	out (c),a		;0808
	ld a,081h		;080a
	out (c),a		;080c
	ei			;080e
	pop bc			;080f
	pop af			;0810
	ret			;0811
pantalla_off:		; (copia de la de prog: sus direcciones son las de prog) R#1 bit 6 a 0: la pantalla apagada
	push af			;0812
	push bc			;0813
	di			;0814
	ld a,(0f3e0h)		;0815   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld bc,(0d206h)		;0818   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	and 0bfh		;081c
	ld (0f3e0h),a		;081e   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	out (c),a		;0821
	ld a,081h		;0823
	out (c),a		;0825
	ei			;0827
	pop bc			;0828
	pop af			;0829
	ret			;082a
expande_byte:		; (copia de la de prog: sus direcciones son las de prog) (cartucho) El byte C (2 bits por pasada) a 4 bytes en HL: el bit alto de cada pareja pone D, el bajo E
	ld b,004h		;082b
L_082D:
	xor a			;082d
	sla c		;082e
	jr nc,L_0833		;0830
	ld a,d			;0832
L_0833:
	sla c		;0833
	jr nc,L_0838		;0835
	or e			;0837
L_0838:
	ld (hl),a			;0838
	inc hl			;0839
	djnz L_082D		;083a
	ret			;083c
expande_byte_or:		; (copia de la de prog: sus direcciones son las de prog) Como expande_byte pero sumando (or) a lo que ya hay en HL
	ld b,004h		;083d
L_083F:
	ld a,(hl)			;083f
	sla c		;0840
	jr nc,L_0845		;0842
	or d			;0844
L_0845:
	sla c		;0845
	jr nc,L_084A		;0847
	or e			;0849
L_084A:
	ld (hl),a			;084a
	inc hl			;084b
	djnz L_083F		;084c
	ret			;084e
L_084F:
	push af			;084f
	push bc			;0850
	ld a,(bc)			;0851
	ld c,a			;0852
	call expande_byte		;0853   ; expande_byte: El byte C (2 bits por pasada) a 4 bytes en HL
	pop bc			;0856   ; quita de la pila el argumento que se le paso
	inc bc			;0857
	pop af			;0858
	dec a			;0859
	jp nz,L_084F		;085a
	ret			;085d
L_085E:
	push af			;085e
	push bc			;085f
	ld a,(bc)			;0860
	ld c,a			;0861
	call expande_byte_or		;0862   ; expande_byte_or: Como expande_byte pero sumando (or) a lo que ya hay en HL
	pop bc			;0865   ; quita de la pila el argumento que se le paso
	inc bc			;0866
	pop af			;0867
	dec a			;0868
	jp nz,L_085E		;0869
	ret			;086c

; ----------------------------------------------------------------------
; DATOS expande_hueco: Bytes sin uso entre rutinas (como el cartucho en 8788)
;   0x086d..0x0874  (7 bytes)
DATA_expande_hueco:
	defb 0fdh,02ah,0f7h,0fah,0c3h,01ch,000h	; 086d

; ======================================================================
; CODIGO 0x0874..0x0948  (212 bytes)
; ======================================================================


lee_fila:		; (copia de la de prog: sus direcciones son las de prog) Lee la fila C del teclado (PPI: puerto 0xAA la fila, 0xA9 lo que hay; bit a 0 = pulsada)
	di			;0874   ; la fila en los 4 bits bajos de 0xAA (sin tocar los de arriba)
	in a,(0aah)		;0875
	and 0f0h		;0877
	add a,c			;0879
	out (0aah),a		;087a
	in a,(0a9h)		;087c   ; lo que hay en ella
	ei			;087e
	ret			;087f
pinta_4planos:		; (copia de la de prog: sus direcciones son las de prog) Monta un dibujo de 4 planos (bit 7, 4, 5, 6 -> colores 8, 1, 2, 4) desde HL (SIN LLAMAR)
	ld (0d223h),a		;0880   ; 0xD223 variable de pinta_3planos, pinta_4planos
	ld (0d224h),hl		;0883   ; 0xD224 argumento de pinta_4planos
	ld d,080h		;0886
	ld e,008h		;0888
	call L_084F		;088a   ; (cartucho) expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	ld hl,(0d224h)		;088d   ; 0xD224 argumento de pinta_4planos
	ld d,010h		;0890
	ld e,001h		;0892
	ld a,(0d223h)		;0894   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call L_085E		;0897   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ld hl,(0d224h)		;089a   ; 0xD224 argumento de pinta_4planos
	ld d,020h		;089d
	ld e,002h		;089f
	ld a,(0d223h)		;08a1   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call L_085E		;08a4   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ld hl,(0d224h)		;08a7   ; 0xD224 argumento de pinta_4planos
	ld d,040h		;08aa
	ld e,004h		;08ac
	ld a,(0d223h)		;08ae   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call L_085E		;08b1   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ret			;08b4
pinta_3planos:		; (copia de la de prog: sus direcciones son las de prog) Monta un dibujo de 3 planos (colores 1, 2, 4) desde HL a 4 bits por punto
	ld (0d223h),a		;08b5   ; 0xD223 variable de pinta_3planos, pinta_4planos
	ld (0d224h),hl		;08b8   ; 0xD224 argumento de pinta_4planos
	ld d,010h		;08bb
	ld e,001h		;08bd
	ld a,(0d223h)		;08bf   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call L_084F		;08c2   ; (cartucho) expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	ld hl,(0d224h)		;08c5   ; 0xD224 argumento de pinta_4planos
	ld d,020h		;08c8
	ld e,002h		;08ca
	ld a,(0d223h)		;08cc   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call L_085E		;08cf   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ld hl,(0d224h)		;08d2   ; 0xD224 argumento de pinta_4planos
	ld d,040h		;08d5
	ld e,004h		;08d7
	ld a,(0d223h)		;08d9   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call L_085E		;08dc   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ret			;08df
vram_bloque_lee:		; (copia de la de prog: sus direcciones son las de prog) Orden de 0x50 | C (POINT?): lee un dato de VRAM en (DE, HL) por R#36-39 y R#44-45 (SIN LLAMAR)
	ld b,a			;08e0   ; B = la pagina
	ld a,050h		;08e1   ; 0x50 | C: la orden
	or c			;08e3
	ld c,a			;08e4
	push bc			;08e5   ; a la pila
	call espera_vdp		;08e6   ; que acabe la orden de antes
	di			;08e9
	ld a,024h		;08ea   ; R#17 = 0x24
	ld bc,(0d206h)		;08ec   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;08f0
	ld a,091h		;08f2
	out (c),a		;08f4
	ld bc,(0d20ah)		;08f6   ; el puerto de registros indirectos
	out (c),e		;08fa   ; R#36: E
	out (c),d		;08fc   ; R#37: D
	out (c),l		;08fe   ; R#38: L
	out (c),h		;0900   ; R#39: H
	ld a,02ch		;0902   ; R#17 = 0x2C: R#44 en adelante
	di			;0904
	ld bc,(0d206h)		;0905   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;0909
	ld a,091h		;090b
	out (c),a		;090d
	ld bc,(0d20ah)		;090f   ; el puerto de registros indirectos
	pop hl			;0913   ; H = la pagina, L = la orden
	out (c),h		;0914   ; R#44: la pagina
	xor a			;0916
	out (c),a		;0917   ; R#45: 0
	out (c),l		;0919   ; R#46: la orden, que empieza
	ei			;091b
	ret			;091c

; ----------------------------------------------------------------------
; ===== Teclado y mandos =====
; ----------------------------------------------------------------------
mando_direccion:		; (copia de la de prog: sus direcciones son las de prog) La palanca del mando A (A = 1) o B (A = 2): 0 nada, 1-8 las direcciones como GTSTCK (tabla B5D2)
	di			;091d
	push bc			;091e
	push hl			;091f
	call psg_puerto		;0920   ; el registro 7 del PSG: el puerto B de salida, el A de entrada
	dec a			;0923
	ld a,00fh		;0924
	out (0a0h),a		;0926
	jr z,L_092F		;0928
	ld a,0cfh		;092a   ; registro 15: el mando 2 (bit 6)
	jp L_0931		;092c
L_092F:
	ld a,08fh		;092f   ; o el 1
L_0931:
	out (0a1h),a		;0931   ; registro 15 del PSG: que mando
	ld a,00eh		;0933   ; registro 14...
	out (0a0h),a		;0935   ; ...lo que llega del mando
	ld b,000h		;0937   ; BC = 0x00nn
	ld hl,00948h		;0939   ; la tabla de las 16 direcciones (0948)
	in a,(0a2h)		;093c   ; registro 14: lo que hay en el puerto del mando
	cpl			;093e   ; a 1: pulsado
	and 00fh		;093f   ; las 4 direcciones
	ld c,a			;0941
	add hl,bc			;0942   ; HL = tabla + las direcciones
	ld a,(hl)			;0943   ; de los 4 bits de direccion a 0-8
	pop hl			;0944   ; se recuperan HL y BC
	pop bc			;0945
	ei			;0946
	ret			;0947

; ----------------------------------------------------------------------
; DATOS mando_tabla: Los 16 valores de los 4 bits de direccion del mando en
;   0-8 como GTSTCK (1 arriba, 3 derecha, 5 abajo, 7 izquierda); la tabla del
;   cartucho en 8863
;   0x0948..0x0958  (16 bytes)
DATA_mando_tabla:
	defb 000h,001h,005h,000h,007h,008h,006h,007h,003h,002h,004h,003h,000h,001h,005h,000h	; 0948  ................

; ======================================================================
; CODIGO 0x0958..0x09ed  (149 bytes)
; ======================================================================


mando_boton:		; (copia de la de prog: sus direcciones son las de prog) El boton 1 del mando A (A = 1) o B (A = 2): 0 suelto, 0xFF pulsado
	di			;0958
	call psg_puerto		;0959   ; psg_puerto: Registro 7 del PSG con el puerto A de entrada y el B de salida (bit 7 a 1)
	dec a			;095c
	ld a,00fh		;095d
	out (0a0h),a		;095f
	jr z,L_0968		;0961
	ld a,0cfh		;0963
	jp L_096A		;0965
L_0968:
	ld a,08fh		;0968
L_096A:
	out (0a1h),a		;096a   ; registro 15: el mando
	ld a,00eh		;096c   ; registro 14: lo que llega
	out (0a0h),a		;096e
	in a,(0a2h)		;0970
	cpl			;0972
	and 010h		;0973   ; bit 4: el boton 1
	ei			;0975
	ret z			;0976
	ld a,0ffh		;0977   ; pulsado: 0xFF
	ret			;0979
psg_puerto:		; (copia de la de prog: sus direcciones son las de prog) Registro 7 del PSG con el puerto A de entrada y el B de salida (bit 7 a 1)
	push af			;097a   ; el registro 7 del PSG
	ld a,007h		;097b
	out (0a0h),a		;097d
	in a,(0a2h)		;097f   ; como esta
	and 03fh		;0981
	or 080h		;0983   ; bit 7 a 1 (puerto B de salida), bit 6 a 0 (puerto A de entrada)
	out (0a1h),a		;0985
	pop af			;0987
	ret			;0988
tecla_clic_off:		; (copia de la de prog: sus direcciones son las de prog) Puerto 0xAA bit 7 a 1: el clic del teclado (SIN LLAMAR)
	push af			;0989
	di			;098a
	in a,(0aah)		;098b   ; PPI puerto C
	or 080h		;098d   ; bit 7: el clic de las teclas
	out (0aah),a		;098f
	ei			;0991
	pop af			;0992
	ret			;0993
tecla_clic_on:		; (copia de la de prog: sus direcciones son las de prog) Puerto 0xAA bit 7 a 0 (SIN LLAMAR)
	push af			;0994
	di			;0995
	in a,(0aah)		;0996   ; PPI puerto C
	and 07fh		;0998   ; bit 7 a 0
	out (0aah),a		;099a
	ei			;099c
	pop af			;099d
	ret			;099e
pon_dta:		; BDOS 0x1A: el DTA = HL
	ex de,hl			;099f
	ld c,01ah		;09a0
	call 0f37dh		;09a2
	ret			;09a5
escribe_bloque_cargador:		; (copia) Escribe 4 KB de HL en el bloque DE (BDOS 0x30). NADIE LA LLAMA (ninguna referencia en el cargador): la misma que prog:B630
	push de			;09a6   ; DE y HL se guardan
	push hl			;09a7
	push de			;09a8
	call pon_dta		;09a9   ; el DTA = HL
	pop hl			;09ac
	ld a,h			;09ad   ; la unidad
	ld h,000h		;09ae   ; HL = bloque * 8: el primer sector
	add hl,hl			;09b0
	add hl,hl			;09b1
	add hl,hl			;09b2
	ex de,hl			;09b3
	ld h,008h		;09b4   ; 8 sectores
	ld l,a			;09b6
	ld c,030h		;09b7   ; la funcion 0x30: escribir
	call 0f37dh		;09b9   ; BDOS
	pop hl			;09bc
	ld de,01000h		;09bd   ; 4 KB mas alla
	add hl,de			;09c0
	pop de			;09c1
	ret			;09c2
lee_bloque:		; Lee el bloque DE (los sectores 8*DE a 8*DE+7) en HL (BDOS 0x2F, unidad A) y vuelve con HL 0x1000 mas alla. La misma que arranque:C037 y prog:B64D
	push de			;09c3   ; DE y HL se guardan
	push hl			;09c4
	push de			;09c5   ; el destino para el DTA
	call pon_dta		;09c6   ; pon_dta (099F)
	pop hl			;09c9   ; HL = el bloque
	ld a,h			;09ca   ; A = su byte alto: la unidad
	ld h,000h		;09cb   ; HL = bloque * 8
	add hl,hl			;09cd
	add hl,hl			;09ce
	add hl,hl			;09cf
	ex de,hl			;09d0   ; DE = el primer sector
	ld h,008h		;09d1   ; 8 sectores
	ld l,a			;09d3   ; la unidad
	ld c,02fh		;09d4   ; BDOS 0x2F: leer sectores absolutos
	call 0f37dh		;09d6
	pop hl			;09d9   ; el destino...
	ld de,01000h		;09da   ; ...4 KB mas alla
	add hl,de			;09dd
	pop de			;09de
	ret			;09df
tecla_alguna:		; (copia de la de prog: sus direcciones son las de prog) L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld hl,00001h		;09e0
	call direccion_nueva_cargador		;09e3   ; direccion_nueva: La direccion pulsada (AB18 la de antes)
	inc l			;09e6
	dec l			;09e7
	jr z,L_09EC		;09e8
	ld l,001h		;09ea
L_09EC:
	ret			;09ec

; ----------------------------------------------------------------------
; DATOS direccion_antes: La direccion de la vuelta anterior (09EE)
;   0x09ed..0x09ee  (1 bytes)
DATA_direccion_antes:
	defb 000h	; 09ed

; ======================================================================
; CODIGO 0x09ee..0x0add  (239 bytes)
; ======================================================================


direccion_nueva_cargador:		; La direccion pulsada (09ED la de antes): 0 si es la misma que en la vuelta anterior; espacio y arriba cambiados (1 <-> 4). La direccion_nueva del cartucho (898D)
	ld hl,00002h		;09ee   ; la direccion pulsada
	call L_0A1B		;09f1   ; direccion_pulsada
	ld h,000h		;09f4
	inc l			;09f6   ; nada?
	dec l			;09f7
	jr z,L_0A16		;09f8
	ld a,l			;09fa   ; 1 (espacio)...
	cp 001h		;09fb
	jp nz,L_0A05		;09fd
	ld l,004h		;0a00   ; ...pasa a 4
	jp L_0A0C		;0a02
L_0A05:
	cp 004h		;0a05   ; 4 (arriba)...
	jp nz,L_0A0C		;0a07
	ld l,001h		;0a0a   ; ...pasa a 1
L_0A0C:
	ld a,(009edh)		;0a0c   ; la de antes
	cp l			;0a0f   ; la misma?
	jr nz,L_0A16		;0a10
	ld l,000h		;0a12   ; si: 0 (nada nuevo)
	jr L_0A1A		;0a14
L_0A16:
	ld a,l			;0a16   ; no: se guarda como la de antes
	ld (009edh),a		;0a17
L_0A1A:
	ret			;0a1a
L_0A1B:
	call boton_disparo		;0a1b   ; boton_disparo: L = 1 si el boton 1 del mando A o del B, o el espacio (fila 8 bit 0)
	ld a,l			;0a1e
	or a			;0a1f
	ret nz			;0a20
	call tecla_2		;0a21   ; tecla_2: L = 2 si el 4 del teclado numerico (fila 9 bit 7) o el cursor izquierda (fila 8
	ld a,l			;0a24
	or a			;0a25
	ret nz			;0a26
	call tecla_3		;0a27   ; tecla_3: L = 3 si el 6 del teclado numerico (fila 10 bit 1) o el cursor derecha (fila 8 b
	ld a,l			;0a2a
	or a			;0a2b
	ret nz			;0a2c
	call tecla_4		;0a2d   ; tecla_4: L = 4 si el cursor arriba (fila 8 bit 5) o el 5 del teclado numerico (fila 10 bi
	ld a,l			;0a30
	or a			;0a31
	ret nz			;0a32
	call tecla_5		;0a33   ; tecla_5: L = 5 si el 8 del teclado numerico (fila 10 bit 3) o el cursor abajo (fila 8 bit
	ld a,l			;0a36
	or a			;0a37
	ret nz			;0a38
	call tecla_6		;0a39   ; tecla_6: L = 6 si ESC (fila 7 bit 2)
	ld a,l			;0a3c
	or a			;0a3d
	ret nz			;0a3e
	call mando_dir		;0a3f   ; mando_dir: La palanca del mando A o, si no, la del B, pasada a codigo del juego por la tabl
	ret			;0a42
boton_disparo:		; (copia de la de prog: sus direcciones son las de prog) L = 1 si el boton 1 del mando A o del B, o el espacio (fila 8 bit 0); 0 si nada
	ld l,001h		;0a43
	ld a,001h		;0a45
	call mando_boton		;0a47   ; mando_boton: El boton 1 del mando A (A = 1) o B (A = 2)
	or a			;0a4a
	ret nz			;0a4b
	ld a,002h		;0a4c
	call mando_boton		;0a4e   ; mando_boton: El boton 1 del mando A (A = 1) o B (A = 2)
	or a			;0a51
	ret nz			;0a52
	ld c,008h		;0a53   ; fila 8 bit 0: espacio
	call lee_fila		;0a55   ; lee_fila: Lee la fila C del teclado (PPI
	and 001h		;0a58
	ret z			;0a5a
	ld l,000h		;0a5b
	ret			;0a5d
tecla_2:		; (copia de la de prog: sus direcciones son las de prog) L = 2 si el 4 del teclado numerico (fila 9 bit 7) o el cursor izquierda (fila 8 bit 4)
	ld l,002h		;0a5e
	ld c,009h		;0a60
	call lee_fila		;0a62   ; lee_fila: Lee la fila C del teclado (PPI
	and 080h		;0a65
	ret z			;0a67
	ld c,008h		;0a68
	call lee_fila		;0a6a   ; lee_fila: Lee la fila C del teclado (PPI
	and 010h		;0a6d
	ret z			;0a6f
	ld l,000h		;0a70
	ret			;0a72
tecla_3:		; (copia de la de prog: sus direcciones son las de prog) L = 3 si el 6 del teclado numerico (fila 10 bit 1) o el cursor derecha (fila 8 bit 7)
	ld l,003h		;0a73
	ld c,00ah		;0a75
	call lee_fila		;0a77   ; lee_fila: Lee la fila C del teclado (PPI
	and 002h		;0a7a
	ret z			;0a7c
	ld c,008h		;0a7d
	call lee_fila		;0a7f   ; lee_fila: Lee la fila C del teclado (PPI
	and 080h		;0a82
	ret z			;0a84
	ld l,000h		;0a85
	ret			;0a87
tecla_4:		; (copia de la de prog: sus direcciones son las de prog) L = 4 si el cursor arriba (fila 8 bit 5) o el 5 del teclado numerico (fila 10 bit 0)
	ld l,004h		;0a88
	ld c,008h		;0a8a
	call lee_fila		;0a8c   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;0a8f
	ret z			;0a91
	ld c,00ah		;0a92
	call lee_fila		;0a94   ; lee_fila: Lee la fila C del teclado (PPI
	and 001h		;0a97
	ret z			;0a99
	ld l,000h		;0a9a
	ret			;0a9c
tecla_5:		; (copia de la de prog: sus direcciones son las de prog) L = 5 si el 8 del teclado numerico (fila 10 bit 3) o el cursor abajo (fila 8 bit 6)
	ld l,005h		;0a9d
	ld c,00ah		;0a9f
	call lee_fila		;0aa1   ; lee_fila: Lee la fila C del teclado (PPI
	and 008h		;0aa4
	ret z			;0aa6
	ld c,008h		;0aa7
	call lee_fila		;0aa9   ; lee_fila: Lee la fila C del teclado (PPI
	and 040h		;0aac
	ret z			;0aae
	ld l,000h		;0aaf
	ret			;0ab1
tecla_6:		; (copia de la de prog: sus direcciones son las de prog) L = 6 si ESC (fila 7 bit 2)
	ld l,006h		;0ab2
	ld c,007h		;0ab4
	call lee_fila		;0ab6   ; lee_fila: Lee la fila C del teclado (PPI
	and 004h		;0ab9
	ret z			;0abb
	ld l,000h		;0abc
	ret			;0abe
mando_dir:		; (copia de la de prog: sus direcciones son las de prog) La palanca del mando A o, si no, la del B, pasada a codigo del juego por la tabla AC08 (arriba 5, derecha 3, abajo 4, izquierda 2; las diagonales 0)
	ld l,000h		;0abf
	ld a,001h		;0ac1
	call mando_direccion		;0ac3   ; mando_direccion: La palanca del mando A (A = 1) o B (A = 2)
	or a			;0ac6
	jp z,L_0AD3		;0ac7
L_0ACA:
	ld hl,00addh		;0aca   ; la direccion del mando
	ld e,a			;0acd
	ld d,000h		;0ace
	add hl,de			;0ad0   ; en codigo del juego (AC08)
	ld l,(hl)			;0ad1
	ret			;0ad2
L_0AD3:
	ld a,002h		;0ad3
	call mando_direccion		;0ad5   ; mando_direccion: La palanca del mando A (A = 1) o B (A = 2)
	or a			;0ad8
	ret z			;0ad9
	jp L_0ACA		;0ada

; ----------------------------------------------------------------------
; DATOS mando_a_tecla: De la palanca (0-8) al codigo del juego: 0, 5 (arriba),
;   0, 3 (derecha), 0, 4 (abajo), 0, 2 (izquierda), 0; la del cartucho en 8A7C
;   0x0add..0x0ae6  (9 bytes)
DATA_mando_a_tecla:
	defb 000h,005h,000h,003h,000h,004h,000h,002h,000h	; 0add  .........

; ======================================================================
; CODIGO 0x0ae6..0x0c10  (298 bytes)
; ======================================================================


tecla_arriba_abajo:		; (copia de la de prog: sus direcciones son las de prog) L = 5 si el cursor arriba (fila 8 bit 5), 1 si el cursor abajo (bit 6), 0 si ninguno
	ld hl,00005h		;0ae6
	ld c,008h		;0ae9
	call lee_fila		;0aeb   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;0aee
	ret z			;0af0
	ld l,001h		;0af1
	ld c,008h		;0af3
	call lee_fila		;0af5   ; lee_fila: Lee la fila C del teclado (PPI
	and 040h		;0af8
	ret z			;0afa
	ld l,000h		;0afb
	ret			;0afd
tecla_4b:		; (copia de la de prog: sus direcciones son las de prog) L = 4 si el 2 del teclado numerico (fila 9 bit 5) o el cursor arriba (fila 8 bit 5): en los menus el 2 numerico hace de arriba
	ld l,004h		;0afe
	ld c,009h		;0b00
	call lee_fila		;0b02   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;0b05
	ret z			;0b07
	ld c,008h		;0b08
	call lee_fila		;0b0a   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;0b0d
	ret z			;0b0f
	ld l,000h		;0b10
	ret			;0b12
direccion_nueva_b:		; (copia de la de prog) Como direccion_nueva con la otra lista de teclas (0B40) (SIN LLAMAR: ninguna referencia en el cargador)
	ld hl,00002h		;0b13   ; la direccion pulsada (de la otra lista)
	call direccion_pulsada_b		;0b16   ; direccion_pulsada_b
	ld h,000h		;0b19
	inc l			;0b1b   ; nada?
	dec l			;0b1c
	jr z,L_0B3B		;0b1d
	ld a,l			;0b1f   ; 1 (espacio)...
	cp 001h		;0b20
	jp nz,L_0B2A		;0b22
	ld l,004h		;0b25   ; ...pasa a 4
	jp L_0B31		;0b27
L_0B2A:
	cp 004h		;0b2a   ; 4 (arriba)...
	jp nz,L_0B31		;0b2c
	ld l,001h		;0b2f   ; ...pasa a 1
L_0B31:
	ld a,(009edh)		;0b31   ; la de antes
	cp l			;0b34
	jr nz,L_0B3B		;0b35
	ld l,000h		;0b37   ; la misma: 0
	jr L_0B3F		;0b39
L_0B3B:
	ld a,l			;0b3b   ; se guarda
	ld (009edh),a		;0b3c
L_0B3F:
	ret			;0b3f
direccion_pulsada_b:		; (copia de la de prog) La primera tecla pulsada de la lista: tecla_2, 3, 4, (0AFE), 5, 6 y el mando (direccion_pulsada_b del cartucho)
	call boton_disparo		;0b40   ; tecla_2
	ld a,l			;0b43
	or a			;0b44
	ret nz			;0b45
	call tecla_2		;0b46   ; tecla_3
	ld a,l			;0b49
	or a			;0b4a
	ret nz			;0b4b
	call tecla_3		;0b4c   ; tecla_4
	ld a,l			;0b4f
	or a			;0b50
	ret nz			;0b51
	call tecla_4b		;0b52   ; 0AFE
	ld a,l			;0b55
	or a			;0b56
	ret nz			;0b57
	call tecla_5		;0b58   ; tecla_5
	ld a,l			;0b5b
	or a			;0b5c
	ret nz			;0b5d
	call tecla_6		;0b5e   ; tecla_6
	ld a,l			;0b61
	or a			;0b62
	ret nz			;0b63
	call mando_dir		;0b64   ; el mando
	ret			;0b67

; ----------------------------------------------------------------------
; ===== Restos de una proteccion de disquete (nadie lo llama): la misma firma "HPR-0006" en el byte 0xF0 de un sector que la de los disquetes de la Konami Game Collection =====
; ----------------------------------------------------------------------
disco_original:		; (copia de la de prog: sus direcciones son las de prog) (cartucho) Comprueba el disquete: si no es el original se cuelga para siempre (ACCF). sin llamar en el cartucho; en el disco la nombra 015B (ni AC93/ACA0 ni AF43/8DB8 aparecen fuera de AC93-8BAE). Es la rutina de la Konami Game Collection (KGC1 CD97) instruccion por instruccion; cambian el sector (41/14), la suma (0xE9/0x0A), el bufer (AD43/8000) y la marca inicial (0 aqui, 0xC3 alli: aqui un sector 41 que se lee sin error NO pasa)
	call disco_lee		;0b68   ; disco_lee: BDOS
	ld a,(00e18h)		;0b6b   ; 0xAF43 disquete original (0xFF)
	or a			;0b6e
	jp z,L_0BA4		;0b6f   ; cuelgue: `jp ACCF`
	jp L_0BA1		;0b72   ; disco_bueno: Vuelve con A = 1
disco_lee:		; BDOS: DTA en 0C18 (funcion 0x1A) y lectura absoluta del sector 41 (funcion 0x2F, 1 sector, unidad A) con el gancho de errores del disco (DISKVE, F323) cambiado a 0BA7 mientras. La marca 0E18 empieza en 0xA7 (el byte bajo de la rutina de errores): si la lectura no da error, el disquete pasa. En el cartucho (prog:8B14) la misma rutina la pone a 0
	ld de,00c18h		;0b75   ; el DTA: 0C18
	ld c,01ah		;0b78   ; BDOS 0x1A
	call 0f37dh		;0b7a
	ld hl,(0f323h)		;0b7d   ; DISKVE, el gancho de errores del disco...
	push hl			;0b80   ; ...se guarda
	ld hl,00e19h		;0b81   ; DISKVE -> 0E19...
	ld (0f323h),hl		;0b84
	ld hl,disco_error		;0b87   ; ...y en 0E19 la rutina de errores (0BA7)
	ld (00e19h),hl		;0b8a
	ld a,l			;0b8d   ; la marca = 0xA7 (distinto de cero): leido sin error = disquete bueno
	ld (00e18h),a		;0b8e
	ld de,00029h		;0b91   ; el sector 41
	ld hl,00100h		;0b94   ; H = 1 sector, L = la unidad A
	ld c,02fh		;0b97   ; BDOS 0x2F
	call 0f37dh		;0b99
	pop hl			;0b9c   ; DISKVE como estaba
	ld (0f323h),hl		;0b9d
	ret			;0ba0
L_0BA1:
	ld a,001h		;0ba1
	ret			;0ba3
L_0BA4:
	jp L_0BA4		;0ba4
disco_error:		; (copia de la de prog: sus direcciones son las de prog) El gancho de errores durante la lectura: con error 4 u 8 busca a mano el sector con la marca (suma de 512 bytes = 0xE9) en lo leido y mira si lleva "HPR-0006" 0xF0 bytes mas alla. Marca AF43 = 0xFF si si
	ld a,c			;0ba7
	cp 004h		;0ba8
	jr z,L_0BB0		;0baa
	cp 008h		;0bac
	jr nz,L_0C09		;0bae
L_0BB0:
	ld hl,00c18h		;0bb0
	push hl			;0bb3
	call suma_512		;0bb4   ; suma_512: Suma de los 512 bytes de HL (en A)
	cp 0e9h		;0bb7
	pop hl			;0bb9
	jr z,disco_marca		;0bba
	ld hl,0d000h		;0bbc   ; (cartucho) si no, lo busca entre 0xD000 y 0xFFFF: cada 0xE5
	ld bc,03000h		;0bbf
L_0BC2:
	ld a,0e5h		;0bc2   ; (cartucho) cada 0xE5 (relleno de sector vacio) puede ser el principio
	cp (hl)			;0bc4
	call z,L_0BD0		;0bc5
	inc hl			;0bc8
	dec bc			;0bc9
	ld a,b			;0bca
	or c			;0bcb
	jr nz,L_0BC2		;0bcc
	jr L_0C09		;0bce
L_0BD0:
	push bc			;0bd0
	push hl			;0bd1
	call suma_512		;0bd2   ; suma_512: Suma de los 512 bytes de HL (en A)
	cp 0e9h		;0bd5
	jr nz,L_0BDF		;0bd7
	pop hl			;0bd9
	pop bc			;0bda
	inc sp			;0bdb
	inc sp			;0bdc
	jr disco_marca		;0bdd
L_0BDF:
	pop hl			;0bdf
	pop bc			;0be0
	ret			;0be1
suma_512:		; (copia de la de prog: sus direcciones son las de prog) Suma de los 512 bytes de HL (en A)
	ld bc,00200h		;0be2
	sub a			;0be5
L_0BE6:
	add a,(hl)			;0be6   ; la suma de 512 bytes
	inc hl			;0be7
	dec bc			;0be8
	ld e,a			;0be9
	ld a,b			;0bea
	or c			;0beb
	ld a,e			;0bec
	jr nz,L_0BE6		;0bed
	ret			;0bef
disco_marca:		; (copia de la de prog: sus direcciones son las de prog) Compara los 8 bytes de HL + 0xF0 con "HPR-0006": AF43 = 0xFF si estan
	ld bc,000f0h		;0bf0
	add hl,bc			;0bf3
	ld de,00c10h		;0bf4
	ld b,008h		;0bf7
L_0BF9:
	ld a,(de)			;0bf9
	cp (hl)			;0bfa
	jr nz,L_0C09		;0bfb
	inc hl			;0bfd
	inc de			;0bfe
	djnz L_0BF9		;0bff
	ld a,0ffh		;0c01
	ld (00e18h),a		;0c03   ; 0xAF43 disquete original (0xFF)
	ld c,000h		;0c06
	ret			;0c08
L_0C09:
	sub a			;0c09
	ld (00e18h),a		;0c0a   ; 0xAF43 disquete original (0xFF)
	ld c,000h		;0c0d
	ret			;0c0f

; ----------------------------------------------------------------------
; DATOS marca_disco: "HPR-0006": la firma que disco_marca busca 0xF0 bytes mas
;   alla del principio del sector
;   0x0c10..0x0c18  (8 bytes)
DATA_marca_disco:
	defb 048h,050h,052h,02dh,030h,030h,030h,036h	; 0c10  HPR-0006

; ----------------------------------------------------------------------
; DATOS sector41: El bufer del sector 41 (512 bytes): en el disco son ceros;
;   al arrancar, disco_lee deja aqui el sector 41 (sobre todo 0xE5, con
;   "HPR-0006" en +0xF0 y suma 0xE9)
;   0x0c18..0x0e18  (512 bytes)
DATA_sector41:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0c18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0c28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0c38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0c48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0c58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0c68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0c78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0c88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0c98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0ca8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0cb8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0cc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0cd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0ce8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0cf8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0d98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0da8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0db8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0dc8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0dd8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0de8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0df8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e08  ................

; ----------------------------------------------------------------------
; DATOS disco_vars: 0E18: la marca del disquete original; 0E19: el gancho de
;   errores (la palabra a la que apunta DISKVE)
;   0x0e18..0x0e1b  (3 bytes)
DATA_disco_vars:
	defb 000h,000h,000h	; 0e18

; ----------------------------------------------------------------------
; DATOS resto_bloque1: El final del bloque 1, que nadie lee ni ejecuta: ceros
;   y, desde 0E80, bytes con forma de codigo Z80 (llamadas a 06B9, 02F5 y
;   02ED, variables en 032C-0330) que no estan en el cartucho, y los textos
;   "Not file name" (0FF3), "File not found" (1001) y "Program Ok." (1012):
;   restos de otro programa, uno que trabaja con ficheros, que estaban en la
;   memoria al grabar el bloque. Nadie los usa
;   0x0e1b..0x1100  (741 bytes)
DATA_resto_bloque1:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e1b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e2b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e3b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e4b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e5b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0e6b  ................
	defb 000h,000h,000h,000h,000h,02ch,003h,06eh,026h,000h,022h,030h,003h,011h,000h,000h	; 0e7b  .....,.n&."0....
	defb 0cdh,0b9h,006h,07ch,0b5h,0cah,0e7h,001h,02ah,030h,003h,0cdh,0f5h,002h,0cdh,0edh	; 0e8b  ...|....*0......
	defb 002h,02ah,02ch,003h,023h,022h,02ch,003h,0c3h,0c0h,001h,021h,000h,000h,0cdh,0f5h	; 0e9b  .*,.#",....!....
	defb 002h,0cdh,0edh,002h,021h,000h,000h,022h,032h,003h,021h,001h,000h,07ch,0b5h,0cah	; 0eab  ....!.."2.!..|..
	defb 076h,002h,021h,000h,000h,022h,02ch,003h,0c3h,00eh,002h,02ah,02ch,003h,023h,022h	; 0ebb  v.!..",....*,.#"
	defb 02ch,003h,0edh,05bh,02ch,003h,021h,080h,000h,0cdh,0c2h,006h,07ch,0b5h,0cah,067h	; 0ecb  ,..[,.!.....|..g
	defb 002h,02ah,02ah,003h,0e5h,02ah,028h,003h,0e5h,02ah,02ch,003h,011h,080h,000h,0cdh	; 0edb  .**..*(..*,.....
	defb 07dh,006h,0d1h,019h,0d1h,0cdh,0d7h,006h,011h,000h,000h,0cdh,0b0h,006h,07ch,0b5h	; 0eeb  }.............|.
	defb 0cah,05dh,002h,02ah,032h,003h,07ch,0b5h,0cah,04dh,002h,02ah,032h,003h,0cdh,076h	; 0efb  .].*2.|..M.*2..v
	defb 002h,021h,000h,000h,0cdh,0f5h,002h,021h,051h,003h,0cdh,050h,004h,0cdh,069h,006h	; 0f0b  .!.....!Q..P..i.
	defb 0c9h,02ah,032h,003h,023h,022h,032h,003h,0c3h,007h,002h,02ah,032h,003h,0cdh,076h	; 0f1b  .*2.#"2....*2..v
	defb 002h,021h,000h,000h,022h,032h,003h,0c3h,0f6h,001h,022h,05fh,003h,0edh,05bh,05fh	; 0f2b  .!.."2...."_..[_
	defb 003h,021h,005h,000h,0cdh,0aah,003h,02ah,05fh,003h,0cdh,0f5h,002h,0cdh,0edh,002h	; 0f3b  .!.....*_.......
	defb 02ah,028h,003h,022h,069h,003h,021h,000h,000h,022h,063h,003h,0c3h,0a2h,002h,02ah	; 0f4b  *(."i.!.."c....*
	defb 063h,003h,023h,022h,063h,003h,0edh,05bh,063h,003h,02ah,05fh,003h,0cdh,0c2h,006h	; 0f5b  c.#"c..[c.*_....
	defb 07ch,0b5h,0cah,0ech,002h,021h,000h,000h,022h,061h,003h,0c3h,0c1h,002h,02ah,061h	; 0f6b  |....!.."a....*a
	defb 003h,023h,022h,061h,003h,0edh,05bh,061h,003h,021h,080h,000h,0cdh,0c2h,006h,07ch	; 0f7b  .#"a..[a.!.....|
	defb 0b5h,0cah,0e9h,002h,02ah,069h,003h,06eh,026h,000h,022h,065h,003h,0cdh,0f5h,002h	; 0f8b  ....*i.n&."e....
	defb 0cdh,0edh,002h,02ah,069h,003h,023h,022h,069h,003h,0c3h,0bah,002h,0c3h,09bh,002h	; 0f9b  ...*i.#"i.......
	defb 0c9h,0f3h,0cdh,016h,003h,06fh,026h,000h,0c9h,0f3h,04dh,0cdh,01eh,003h,0c9h,001h	; 0fab  .....o&...M.....
	defb 037h,04eh,0f3h,0afh,0d3h,081h,0d3h,081h,0d3h,081h,03eh,040h,0d3h,081h,078h,0d3h	; 0fbb  7N........>@..x.
	defb 081h,079h,0d3h,081h,0c9h,0dbh,081h,0e6h,002h,0c9h,0cdh,011h,003h,028h,0fbh,0dbh	; 0fcb  .y...........(..
	defb 080h,0c9h,0dbh,081h,0e6h,001h,028h,0fah,079h,0d3h,080h,0c9h,000h,000h,000h,000h	; 0fdb  ......(.y.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,04eh,06fh,074h,020h,066h,069h,06ch,065h	; 0feb  ........Not file
	defb 020h,06eh,061h,06dh,065h,000h,046h,069h,06ch,065h,020h,06eh,06fh,074h,020h,066h	; 0ffb   name.File not f
	defb 06fh,075h,06eh,064h,000h,00dh,00ah,050h,072h,06fh,067h,072h,061h,06dh,020h,04fh	; 100b  ound...Program O
	defb 06bh,02eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0edh	; 101b  k...............
	defb 053h,09ah,003h,022h,09ch,003h,0edh,05bh,09ah,003h,02ah,09ch,003h,0cdh,069h,004h	; 102b  S.."...[..*...i.
	defb 0edh,05bh,09ch,003h,00eh,00fh,0cdh,005h,000h,0feh,0ffh,020h,004h,021h,000h,000h	; 103b  .[......... .!..
	defb 0c9h,02ah,09ch,003h,011h,020h,000h,019h,0afh,077h,021h,001h,000h,0c9h,000h,000h	; 104b  .*... ...w!.....
	defb 000h,000h,0cdh,094h,006h,07bh,0c6h,030h,0feh,03ah,0d8h,0c6h,007h,0c9h,07dh,032h	; 105b  .....{.0.:....}2
	defb 04eh,004h,0afh,032h,04dh,004h,0ebh,07ch,0b5h,0cah,0f2h,003h,0cbh,07ch,028h,014h	; 106b  N..2M..|.....|(.
	defb 0e5h,02eh,02dh,0cdh,0b2h,005h,0e1h,0cdh,0cfh,006h,03ah,04eh,004h,0b7h,028h,004h	; 107b  ..-.......:N..(.
	defb 03dh,032h,04eh,004h,011h,00ah,000h,0cdh,09eh,003h,0f5h,03ah,04dh,004h,03ch,032h	; 108b  =2N........:M.<2
	defb 04dh,004h,07ch,0b5h,0c2h,0d0h,003h,03ah,04eh,004h,04fh,03ah,04dh,004h,091h,00eh	; 109b  M.|....:N.O:M...
	defb 020h,0dch,015h,004h,018h,014h,03ah,04eh,004h,00eh,020h,0b7h,028h,006h,03dh,0edh	; 10ab   .....:N.. .(.=.
	defb 044h,0dch,015h,004h,02eh,030h,0cdh,0b2h,005h,0c9h,0c1h,068h,0cdh,0b2h,005h,03ah	; 10bb  D....0.....h...:
	defb 04dh,004h,03dh,0c8h,032h,04dh,004h,018h,0f1h,0edh,044h,0f5h,079h,032h,04fh,004h	; 10cb  M.=.2M....D.y2O.
	defb 0f1h,0f5h,03ah,04fh,004h,06fh,0cdh,0b2h,005h,0f1h,03dh,020h,0f4h,0c9h,026h,000h	; 10db  ..:O.o....= ..&.
	defb 011h,010h,000h,0cdh,09eh,003h,0f5h,011h,010h,000h,0cdh,09eh,003h,06fh,0cdh,0b2h	; 10eb  .............o..
	defb 005h,0f1h,06fh,0cdh,0b2h	; 10fb
