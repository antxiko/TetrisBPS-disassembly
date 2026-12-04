; ==========================================================================
; TETRIS - BPS (1988) - MSX2 - MegaROM de 128 KB (ASCII 8 KB) - p03
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x01000


; ======================================================================
; CODIGO 0x1000..0x1006  (6 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Entradas: 0x1000 una orden (A), 0x1003 un cuadro (desde la interrupcion) =====
; ----------------------------------------------------------------------
entrada_orden:		; Una orden al motor en A (BC el dato): 0-15 por la tabla 1264; 0x10 en adelante una cancion; 0x80 en adelante un efecto. Vuelve lo que de la orden en A
	jp orden		;1000   ; orden: Ejecuta la orden A ya (1144) y devuelve su resultado en A
entrada_cuadro:		; Un cuadro del motor: la cola de ordenes y la musica (lo llama la interrupcion, ranura 0 de prog:8951)
	jp cuadro		;1003   ; cuadro: Si el motor no esta ocupado

; ----------------------------------------------------------------------
; DATOS firma: "ODA-Q (C) Copyright 1988  Goblin Sound  All Rights Reserved."
;   y dos ceros
;   0x1006..0x1042  (60 bytes)
DATA_firma:
	defb 04fh,044h,041h,02dh,051h,020h,028h,043h,029h,020h,043h,06fh,070h,079h,072h,069h	; 1006  ODA-Q (C) Copyri
	defb 067h,068h,074h,020h,031h,039h,038h,038h,020h,020h,047h,06fh,062h,06ch,069h,06eh	; 1016  ght 1988  Goblin
	defb 020h,053h,06fh,075h,06eh,064h,020h,020h,041h,06ch,06ch,020h,052h,069h,067h,068h	; 1026   Sound  All Righ
	defb 074h,073h,020h,052h,065h,073h,065h,072h,076h,065h,064h,02eh	; 1036  ts Reserved.

; ----------------------------------------------------------------------
; DATOS motor_estado: 1042: 0xFF si hay FM (MSX-MUSIC); 1043: el motor esta
;   ocupado (no se entra dos veces)
;   0x1042..0x1044  (2 bytes)
DATA_motor_estado:
	defb 000h,000h	; 1042

; ======================================================================
; CODIGO 0x1044..0x10de  (154 bytes)
; ======================================================================


iniciar:		; Orden 0: busca el MSX-MUSIC, vacia la cola, GICINI (silencio del PSG), lee el registro 7 del PSG y pone los 12 canales a cero
	push bc			;1044
	push de			;1045
	push af			;1046
	push ix		;1047
	call busca_opll		;1049   ; busca el OPLL en las ranuras: acarreo si no esta
	sbc a,a			;104c   ; 1042 = 0xFF si lo hay, 0 si no
	cpl			;104d
	ld (01042h),a		;104e   ; 0x1042 hay FM (0xFF)
	xor a			;1051
	ld (01043h),a		;1052   ; 0x1043 motor ocupado
	call cola_vacia		;1055   ; la cola vacia
	call 00090h		;1058   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | GICINI (en la RAM: prog:8E47)
	ld a,007h		;105b   ; el registro 7 del PSG (mezclador)
	call psg_lee		;105d   ; psg_lee: D = registro E del PSG (RDPSG)
	ld (0191dh),a		;1060   ; se guarda
	call parar		;1063   ; los canales a cero
	pop ix		;1066
	pop af			;1068
	pop de			;1069
	pop bc			;106a
	ret			;106b
orden:		; Ejecuta la orden A ya (1144) y devuelve su resultado en A
	push hl			;106c
	push af			;106d
	call orden_ya		;106e   ; la orden
	ld l,a			;1071
	pop af			;1072
	ld a,l			;1073
	pop hl			;1074
	ret			;1075
cuadro:		; Si el motor no esta ocupado: la cola de ordenes (1158) y la musica de este cuadro (14E4), con las interrupciones abiertas
	push af			;1076
	ld a,(01043h)		;1077   ; ocupado?
	or a			;107a
	jr nz,L_1097		;107b
	cpl			;107d   ; marca de ocupado
	ld (01043h),a		;107e   ; 0x1043 motor ocupado
	ei			;1081   ; deja entrar otras interrupciones
	push bc			;1082
	push de			;1083
	push hl			;1084
	push ix		;1085
	call cola_corre		;1087   ; las ordenes que esperaban
	call cuadro_musica		;108a   ; el cuadro de musica
	pop ix		;108d
	pop hl			;108f
	pop de			;1090
	pop bc			;1091
	xor a			;1092   ; libre
	ld (01043h),a		;1093   ; 0x1043 motor ocupado
	di			;1096
L_1097:
	pop af			;1097
	ret			;1098

; ----------------------------------------------------------------------
; ===== Buscar el MSX-MUSIC (OPLL) =====
; ----------------------------------------------------------------------
busca_opll:		; Recorre las 4 ranuras (y sus subranuras) buscando "APRLOPLL" (el MSX-MUSIC de dentro) o "PAC2OPLL" (el FM-PAC); sin acarreo si lo encuentra
	ld hl,0fcc1h		;1099   ; 0xFCC1 variable de ranuras_lee
	xor a			;109c
L_109D:
	bit 7,(hl)		;109d   ; expandida?
	jr nz,L_10A7		;109f
	call mira_ranura		;10a1   ; no: mira la ranura
	ret nc			;10a4
	jr L_10B5		;10a5
L_10A7:
	or 080h		;10a7   ; si: las 4 subranuras
	ld b,004h		;10a9   ; 4 subranuras
L_10AB:
	call mira_ranura		;10ab   ; mira_ranura: Mira si la ranura A tiene el OPLL
	ret nc			;10ae
	add a,004h		;10af   ; la subranura siguiente
	djnz L_10AB		;10b1
	and 003h		;10b3   ; la ranura
L_10B5:
	inc hl			;10b5   ; la ranura siguiente de EXPTBL
	inc a			;10b6
	cp 004h		;10b7   ; las 4
	jr c,L_109D		;10b9
	scf			;10bb   ; no hay: acarreo
	ret			;10bc
mira_ranura:		; Mira si la ranura A tiene el OPLL: "APRLOPLL" en 0x4018, o "PAC2OPLL" y entonces enciende el FM-PAC (0x7FF6 = 1)
	ld c,a			;10bd
	push bc			;10be
	push hl			;10bf
	ld de,010deh		;10c0   ; "APRLOPLL"
	call compara_firma		;10c3   ; compara_firma: Compara los 8 bytes de la ranura C desde 0x4018 (RDSLT) con DE
	jr c,L_10D4		;10c6
	ld hl,07ff6h		;10c8   ; si es un FM-PAC: escribe 1 en su 0x7FF6 para encender los puertos (WRSLT)
	ld e,001h		;10cb   ; el valor 1
	ld a,c			;10cd
	call 00014h		;10ce   ; BIOS WRSLT - Writes a value to an address in another slot | WRSLT (en la RAM: prog:8E77)
	or a			;10d1
	jr L_10DA		;10d2
L_10D4:
	ld de,010e6h		;10d4   ; "PAC2OPLL"
	call compara_firma		;10d7   ; compara_firma: Compara los 8 bytes de la ranura C desde 0x4018 (RDSLT) con DE
L_10DA:
	pop hl			;10da
	pop bc			;10db
	ld a,c			;10dc
	ret			;10dd

; ----------------------------------------------------------------------
; DATOS firmas_opll: "APRLOPLL" y "PAC2OPLL": las firmas del MSX-MUSIC interno
;   y del FM-PAC en su 0x4018
;   0x10de..0x10ee  (16 bytes)
DATA_firmas_opll:
	defb 050h,041h,043h,032h,04fh,050h,04ch,04ch,041h,050h,052h,04ch,04fh,050h,04ch,04ch	; 10de  PAC2OPLLAPRLOPLL

; ======================================================================
; CODIGO 0x10ee..0x1106  (24 bytes)
; ======================================================================


compara_firma:		; Compara los 8 bytes de la ranura C desde 0x4018 (RDSLT) con DE: sin acarreo si son iguales
	ld hl,04018h		;10ee   ; la firma va en 0x4018 de la ranura
	ld b,008h		;10f1
L_10F3:
	ld a,c			;10f3
	push bc			;10f4
	push de			;10f5
	call 0000ch		;10f6   ; BIOS RDSLT - Reads the value of an address in another slot | RDSLT (en la RAM: prog:8E65)
	pop de			;10f9   ; quita de la pila el argumento que se le paso
	pop bc			;10fa
	ex de,hl			;10fb
	cp (hl)			;10fc   ; igual?
	ex de,hl			;10fd
	scf			;10fe   ; distinta: acarreo
	ret nz			;10ff
	inc hl			;1100
	inc de			;1101
	djnz L_10F3		;1102
	or a			;1104   ; las 8 iguales: sin acarreo
	ret			;1105

; ----------------------------------------------------------------------
; DATOS cola: Cola de ordenes: 1106 hay ordenes, 1107 la primera, 1108 la
;   siguiente libre; 16 de 3 bytes (orden y BC) desde 1109
;   0x1106..0x1139  (51 bytes)
DATA_cola:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1106  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1116  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1126  ................
	defb 000h,000h,000h	; 1136

; ======================================================================
; CODIGO 0x1139..0x1264  (299 bytes)
; ======================================================================


cola_vacia:		; Vacia la cola de ordenes
	xor a			;1139   ; nada en cola
	ld (01106h),a		;113a   ; 0x1106 hay ordenes en cola
	ld (01107h),a		;113d   ; 0x1107 primera de la cola
	ld (01108h),a		;1140   ; 0x1108 sitio libre de la cola
	ret			;1143
orden_ya:		; La orden A: 0-15 por la tabla de 1264 (la primera palabra: lo que se hace al momento); 16 en adelante, a la cola (11A1)
	cp 010h		;1144   ; 0-15?
	jr nc,a_la_cola		;1146
	push af			;1148
	add a,a			;1149   ; la ficha de 4 bytes de la orden
	add a,a			;114a   ; HL = tabla + 2 * A
	add a,064h		;114b
	ld l,a			;114d
	adc a,012h		;114e
	sub l			;1150
	ld h,a			;1151
	ld a,(hl)			;1152   ; HL = la palabra de (HL)
	inc hl			;1153
	ld h,(hl)			;1154
	ld l,a			;1155
	pop af			;1156
	jp (hl)			;1157   ; a la rutina de la orden
cola_corre:		; Ejecuta las ordenes de la cola, una a una, con su BC
	ld hl,01107h		;1158   ; desde la primera de la cola
	ld a,(hl)			;115b
L_115C:
	inc hl			;115c
	cp (hl)			;115d   ; hasta la libre
	jr z,L_1178		;115e
	call cola_sitio		;1160   ; la orden de ese sitio
	ld a,(hl)			;1163
	inc hl			;1164
	ld c,(hl)			;1165
	inc hl			;1166
	ld b,(hl)			;1167
	call orden_ahora		;1168   ; se ejecuta
	ld hl,01107h		;116b   ; 0x1107 primera de la cola
	ld a,(hl)			;116e   ; la siguiente (16 sitios en circulo)
	inc a			;116f
	cp 010h		;1170
	jr c,L_1175		;1172
	xor a			;1174
L_1175:
	ld (hl),a			;1175
	jr L_115C		;1176
L_1178:
	xor a			;1178   ; cola vacia
	ld (01106h),a		;1179   ; 0x1106 hay ordenes en cola
	ret			;117c
orden_ahora:		; Ejecuta la orden A con BC: 0x80 en adelante efecto (1618), 0x10-0x7F cancion A - 0x10 (1479), 0-15 la segunda palabra de su ficha en 1264
	cp 080h		;117d
	jr c,L_118A		;117f   ; un efecto: la ficha del efecto (26FB + 2 * A)
	call efecto_ficha		;1181   ; la ficha del efecto
	ld c,(hl)			;1184
	inc hl			;1185
	ld a,(hl)			;1186
	jp efecto		;1187   ; a sonar
L_118A:
	cp 010h		;118a   ; una cancion
	jr c,L_1193		;118c
	sub 010h		;118e
	jp cancion		;1190   ; la cancion
L_1193:
	add a,a			;1193   ; una orden de 0-15: su segunda palabra
	add a,a			;1194   ; HL = tabla + 2 * A
	add a,066h		;1195
	ld l,a			;1197
	adc a,012h		;1198
	sub l			;119a
	ld h,a			;119b
	ld a,(hl)			;119c   ; HL = la palabra de (HL)
	inc hl			;119d
	ld h,(hl)			;119e
	ld l,a			;119f
	jp (hl)			;11a0
a_la_cola:		; Las ordenes que no se hacen al momento: si el motor esta libre, ahora; si esta ocupado (dentro de un cuadro), a la cola
	ld l,a			;11a1
	ld a,(01043h)		;11a2   ; el motor esta en un cuadro?
	or a			;11a5
	jr nz,L_11BF		;11a6
	cpl			;11a8   ; libre: se hace ya
	ld (01043h),a		;11a9   ; 0x1043 motor ocupado
	ld a,l			;11ac
	push bc			;11ad
	push de			;11ae
	push af			;11af
	push ix		;11b0
	call orden_ahora		;11b2   ; orden_ahora: Ejecuta la orden A con BC
	xor a			;11b5
	ld (01043h),a		;11b6   ; 0x1043 motor ocupado
	pop ix		;11b9
	pop af			;11bb
	pop de			;11bc
	pop bc			;11bd
	ret			;11be
L_11BF:
	ld a,i		;11bf   ; ocupado: a la cola con las interrupciones cerradas
	ld a,l			;11c1
	push af			;11c2
	di			;11c3
	ld a,0ffh		;11c4   ; hay ordenes en cola
	ld (01106h),a		;11c6   ; 0x1106 hay ordenes en cola
	ld a,(01108h)		;11c9   ; el sitio libre
	call cola_sitio		;11cc   ; cola_sitio: HL = 1109 + 3 * A
	pop af			;11cf
	push af			;11d0
	ld (hl),a			;11d1   ; la orden y su BC
	inc hl			;11d2
	ld (hl),c			;11d3
	inc hl			;11d4
	ld (hl),b			;11d5
	ld hl,01108h		;11d6   ; el siguiente sitio libre
	ld a,(hl)			;11d9
	inc a			;11da
	cp 010h		;11db
	jr c,L_11E0		;11dd
	xor a			;11df
L_11E0:
	ld (hl),a			;11e0
	dec hl			;11e1   ; si alcanza a la primera, se pierde la mas vieja
	cp (hl)			;11e2
	jr nz,L_11ED		;11e3
	ld a,(hl)			;11e5
	inc a			;11e6
	cp 010h		;11e7
	jr c,L_11EC		;11e9
	xor a			;11eb
L_11EC:
	ld (hl),a			;11ec
L_11ED:
	pop af			;11ed
	ret po			;11ee   ; las interrupciones como estaban
	ei			;11ef
	ret			;11f0
orden_7:		; Orden 7: BC = la tabla de canciones (prog:8DFF la pone en 0x3000)
	ld (01446h),bc		;11f1   ; la tabla de canciones
	ret			;11f5
orden_8:		; Orden 8: BC = por donde va la cancion (143C), A bit 7 = hay ordenes en cola
	ld bc,(0143ch)		;11f6   ; por donde va
	ld a,(01106h)		;11fa   ; hay cola?
	and 080h		;11fd
	ret			;11ff
orden_9:		; Orden 9: A = el estado del fundido (+1 si suena) y bit 7 la cola
	ld hl,(0143ch)		;1200   ; suena algo?
	ld a,l			;1203
	or h			;1204
	jr z,L_120B		;1205
	ld a,(01443h)		;1207   ; el estado del fundido + 1
	inc a			;120a
L_120B:
	ld l,a			;120b
	ld a,(01106h)		;120c   ; con la cola en el bit 7
	and 080h		;120f
	or l			;1211
	ret			;1212
orden_10:		; Orden 10: A = 0xFF si hay FM
	ld a,(01042h)		;1213   ; hay FM?
	ret			;1216
orden_nada:		; Ordenes 11-15: nada
	ret			;1217
orden_2:		; Orden 2: corta: volumen 0 y estado 3 (callado)
	xor a			;1218   ; volumen 0
	ld (01442h),a		;1219   ; 0x1442 volumen general (0-15)
	ld a,003h		;121c   ; estado 3: callado
	ld (01443h),a		;121e   ; 0x1443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	jp callar		;1221   ; callar: Calla el PSG (1ABE) y, si lo hay, el FM (2074)
orden_3:		; Orden 3: volumen 15 y estado 0; marca los 12 canales para repintar
	ld a,00fh		;1224   ; volumen 15
	ld (01442h),a		;1226   ; 0x1442 volumen general (0-15)
	xor a			;1229   ; sin fundido
	ld (01443h),a		;122a   ; 0x1443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	ld hl,0166ah		;122d   ; los 12 canales
	ld b,00ch		;1230
L_1232:
	ld e,(hl)			;1232   ; DE = la palabra de (HL)
	inc hl			;1233
	ld d,(hl)			;1234
	inc hl			;1235
	ld a,(de)			;1236
	res 6,a		;1237   ; sin silencio
	ld (de),a			;1239
	inc de			;123a
	ld a,(de)			;123b
	set 4,a		;123c   ; a repintar volumen, tono e instrumento
	set 3,a		;123e
	set 5,a		;1240
	ld (de),a			;1242
	djnz L_1232		;1243
	ret			;1245
orden_6:		; Orden 6: el efecto C con el valor B
	ld a,c			;1246   ; el efecto C
	call efecto_ficha		;1247   ; efecto_ficha: HL = 26FB + 2 * A
	ld c,(hl)			;124a
	ld a,b			;124b
	jp efecto		;124c   ; con B, a sonar
orden_ret:		; `ret`: la parte "en cola" de las ordenes que no tienen
	ret			;124f
cola_sitio:		; HL = 1109 + 3 * A: el sitio A de la cola
	ld l,a			;1250   ; 3 * A
	add a,a			;1251
	add a,l			;1252
	add a,009h		;1253   ; + 1109
	ld l,a			;1255
	adc a,011h		;1256
	sub l			;1258
	ld h,a			;1259
	ret			;125a
efecto_ficha:		; HL = 26FB + 2 * A: la ficha del efecto A (A >= 0x80)
	ld l,a			;125b   ; 2 * A
	ld h,000h		;125c
	add hl,hl			;125e
	ld de,026fbh		;125f   ; + 26FB
	add hl,de			;1262
	ret			;1263

; ----------------------------------------------------------------------
; DATOS ordenes: Las 16 ordenes: dos palabras cada una (la rutina al momento y
;   la de la cola). 0 iniciar, 1 parar, 2 cortar, 3 volumen, 4 fundido de
;   salida, 5 de entrada, 6 efecto, 7 tabla de canciones, 8/9 estado, 10 hay
;   FM
;   0x1264..0x12a4  (64 bytes)
DATA_ordenes:
	defb 044h,010h,04fh,012h,0a1h,011h,048h,014h,0a1h,011h,018h,012h,0a1h,011h,024h,012h	; 1264  D.O...H.......$.
	defb 0a1h,011h,095h,015h,0a1h,011h,0a4h,015h,0a1h,011h,046h,012h,0f1h,011h,04fh,012h	; 1274  ..........F...O.
	defb 0f6h,011h,04fh,012h,000h,012h,04fh,012h,013h,012h,04fh,012h,017h,012h,04fh,012h	; 1284  ..O...O...O...O.
	defb 017h,012h,04fh,012h,017h,012h,04fh,012h,017h,012h,04fh,012h,017h,012h,04fh,012h	; 1294  ..O...O...O...O.

; ----------------------------------------------------------------------
; DATOS canales: Las fichas de los 12 canales (9 de FM y 3 de PSG): estado,
;   nota, duracion, instrumento, volumen, envolventes...
;   0x12a4..0x1448  (420 bytes)
DATA_canales:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 12a4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 12b4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 12c4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 12d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 12e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 12f4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1304  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1314  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1324  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1334  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1344  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1354  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1364  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1374  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1384  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1394  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 13a4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 13b4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 13c4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 13d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 13e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 13f4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1404  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1414  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1424  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1434  ................
	defb 000h,000h,000h,000h	; 1444

; ======================================================================
; CODIGO 0x1448..0x166a  (546 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Parar, empezar una cancion, el cuadro =====
; ----------------------------------------------------------------------
parar:		; Orden 1: los 12 canales a cero (con su numero 0-11), volumen 15, sin cancion; calla el PSG y el FM
	ld hl,0166ah		;1448
	ld bc,00c00h		;144b
L_144E:
	ld e,(hl)			;144e   ; la ficha del canal
	inc hl			;144f
	ld d,(hl)			;1450
	inc hl			;1451
	xor a			;1452   ; estado y marcas a 0
	ld (de),a			;1453
	inc de			;1454
	ld (de),a			;1455
	inc de			;1456
	ld a,c			;1457   ; el numero del canal
	ld (de),a			;1458
	inc c			;1459
	djnz L_144E		;145a
	xor a			;145c   ; sin fundido
	ld (01443h),a		;145d   ; 0x1443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	ld a,00fh		;1460   ; volumen 15
	ld (01442h),a		;1462   ; 0x1442 volumen general (0-15)
	ld hl,00000h		;1465   ; sin cancion
	ld (0143ch),hl		;1468   ; 0x143C pulsos de la cancion (0 = no suena)
	call cond_cero		;146b   ; la condicion a 0
	call psg_parar		;146e   ; el PSG callado
	ld a,(01042h)		;1471   ; hay FM?
	or a			;1474
	ret z			;1475
	jp fm_parar		;1476   ; y el FM
cancion:		; La cancion A (0x10 + n en la orden): su ficha en la tabla (1446): la primera palabra si hay FM, la segunda si no; cada pista (canal y direccion) a su canal; tempo inicial 0xCC
	ld hl,0166ah		;1479   ; los 12 canales: fuera de servicio hasta que les llegue pista
	ld b,00ch		;147c
L_147E:
	ld e,(hl)			;147e   ; DE = la palabra de (HL)
	inc hl			;147f
	ld d,(hl)			;1480
	inc hl			;1481
	ex de,hl			;1482
	res 5,(hl)		;1483   ; fuera de servicio
	inc hl			;1485
	set 6,(hl)		;1486   ; sin nota
	ex de,hl			;1488
	djnz L_147E		;1489
	ld l,a			;148b   ; 4 bytes por cancion
	ld h,000h		;148c
	add hl,hl			;148e
	add hl,hl			;148f
	ld a,(01042h)		;1490   ; sin FM: el arreglo de PSG (la segunda palabra)
	or a			;1493
	jr nz,L_1498		;1494
	inc hl			;1496
	inc hl			;1497
L_1498:
	ld de,(01446h)		;1498   ; 0x1446 tabla de canciones
	add hl,de			;149c
	ld e,(hl)			;149d   ; la direccion de la cancion
	inc hl			;149e
	ld d,(hl)			;149f
	ex de,hl			;14a0
L_14A1:
	ld a,(hl)			;14a1   ; la pista siguiente
	cp 0ffh		;14a2   ; 0xFF: no hay mas
	jr z,L_14CC		;14a4
	inc hl			;14a6
	ld e,(hl)			;14a7   ; su direccion
	inc hl			;14a8
	ld d,(hl)			;14a9
	inc hl			;14aa
	push hl			;14ab
	add a,a			;14ac   ; la ficha del canal (166A + 2 * canal)
	add a,06ah		;14ad
	ld l,a			;14af
	adc a,016h		;14b0
	sub l			;14b2
	ld h,a			;14b3
	ld c,(hl)			;14b4
	inc hl			;14b5
	ld b,(hl)			;14b6
	push bc			;14b7
	pop ix		;14b8
	ld c,(ix+000h)		;14ba   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,(ix+001h)		;14bd   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	call canal_empieza		;14c0   ; el canal empieza en esa direccion (1688)
	ld (ix+000h),c		;14c3   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;14c6   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop hl			;14c9
	jr L_14A1		;14ca
L_14CC:
	ld a,0ffh		;14cc   ; el tempo: 0xCC, y la cuenta de pulsos a 1
	ld (01441h),a		;14ce   ; 0x1441 fraccion del tempo
	ld de,000cch		;14d1   ; tempo 0xCC
	ld (0143fh),de		;14d4   ; 0x143F tempo
	ld de,00001h		;14d8   ; pulso 1
	ld (0143ch),de		;14db   ; 0x143C pulsos de la cancion (0 = no suena)
	xor a			;14df   ; la cuenta a 0
	ld (0143eh),a		;14e0   ; 0x143E cuenta del pulso (0x60)
	ret			;14e3
cuadro_musica:		; Un cuadro: el fundido, el tempo (cada 0x60 de cuenta, un pulso) y en cada pulso los 12 canales leen su partitura (16B7); despues los 9 de FM (1D48) y los 3 de PSG (194A) mandan sus registros
	call fundido		;14e4   ; el fundido
	ld a,(01443h)		;14e7   ; callado (3): nada
	cp 003h		;14ea
	ret z			;14ec
	ld hl,(0143ch)		;14ed   ; suena?
	ld a,l			;14f0   ; HL = 0?
	or h			;14f1
	jp z,L_154C		;14f2
	ld hl,(0143fh)		;14f5   ; la cuenta del tempo: + 143F
	ld a,(01441h)		;14f8   ; la fraccion del tempo
	add a,l			;14fb
	ld (01441h),a		;14fc   ; 0x1441 fraccion del tempo
	jr nc,L_1502		;14ff
	inc h			;1501
L_1502:
	ld a,h			;1502   ; pulsos de este cuadro
	or a			;1503
	jp z,L_154C		;1504
	ld b,h			;1507
	ld c,b			;1508
L_1509:
	ld hl,0143eh		;1509   ; cada 0x60, un pulso mas
	ld a,(hl)			;150c
	add a,b			;150d
	ld (hl),a			;150e
	cp 060h		;150f   ; 0x60 de cuenta: un pulso de la cancion
	jr c,L_1528		;1511
	sub 060h		;1513
	ld (hl),a			;1515
	ld hl,(0143ch)		;1516   ; los pulsos de la cancion: + 1 (hasta 0x7FFF)
	inc hl			;1519
	bit 7,h		;151a
	jr z,L_1521		;151c
	ld hl,07fffh		;151e
L_1521:
	ld (0143ch),hl		;1521   ; 0x143C pulsos de la cancion (0 = no suena)
	ld b,000h		;1524
	jr L_1509		;1526
L_1528:
	ld hl,0166ah		;1528   ; los 12 canales: su partitura
	ld b,00ch		;152b
L_152D:
	ld e,(hl)			;152d   ; DE = la palabra de (HL)
	inc hl			;152e
	ld d,(hl)			;152f
	inc hl			;1530
	push de			;1531   ; IX = la ficha
	pop ix		;1532
	push bc			;1534
	push hl			;1535
	ld e,c			;1536   ; cuantos pulsos han pasado
	ld c,(ix+000h)		;1537   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,(ix+001h)		;153a   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	bit 5,c		;153d   ; canal en marcha?
	call nz,partitura		;153f   ; partitura: Un pulso del canal IX
	ld (ix+000h),c		;1542   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;1545   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop hl			;1548
	pop bc			;1549
	djnz L_152D		;154a
L_154C:
	ld a,(01042h)		;154c   ; si hay FM, los 9 canales de FM a sus registros
	or a			;154f
	jr z,L_1573		;1550
	ld hl,0166ah		;1552
	ld b,009h		;1555
L_1557:
	ld e,(hl)			;1557   ; DE = la palabra de (HL)
	inc hl			;1558
	ld d,(hl)			;1559
	inc hl			;155a
	push de			;155b   ; IX = la ficha
	pop ix		;155c
	push bc			;155e
	push hl			;155f
	ld c,(ix+000h)		;1560   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,(ix+001h)		;1563   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	call fm_canal		;1566   ; fm_canal: El canal de FM (IX) a los registros del OPLL
	ld (ix+000h),c		;1569   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;156c   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop hl			;156f
	pop bc			;1570
	djnz L_1557		;1571
L_1573:
	ld hl,0167ch		;1573   ; los 3 de PSG
	ld b,003h		;1576
L_1578:
	ld e,(hl)			;1578   ; DE = la palabra de (HL)
	inc hl			;1579
	ld d,(hl)			;157a
	inc hl			;157b
	push de			;157c   ; IX = la ficha
	pop ix		;157d
	push bc			;157f
	push hl			;1580
	ld c,(ix+000h)		;1581   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,(ix+001h)		;1584   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	call psg_canal		;1587   ; psg_canal: El canal de PSG (IX) a los registros
	ld (ix+000h),c		;158a   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;158d   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop hl			;1590
	pop bc			;1591
	djnz L_1578		;1592
	ret			;1594
orden_4:		; Orden 4: fundido de salida con la velocidad B
	ld a,(01443h)		;1595   ; callado: nada
	cp 003h		;1598
	ret z			;159a
	ld a,(01442h)		;159b   ; volumen 0: nada
	or a			;159e
	ret z			;159f
	ld c,001h		;15a0   ; estado 1: bajando
	jr L_15B1		;15a2
orden_5:		; Orden 5: fundido de entrada con la velocidad B
	ld a,(01443h)		;15a4   ; sin fundido: nada
	or a			;15a7
	ret z			;15a8
	ld a,(01442h)		;15a9   ; volumen 15: nada
	cp 00fh		;15ac
	ret nc			;15ae
	ld c,002h		;15af   ; estado 2: subiendo
L_15B1:
	ld a,b			;15b1   ; la velocidad: 16 como poco
	cp 010h		;15b2
	jr nc,L_15B8		;15b4
	ld a,010h		;15b6
L_15B8:
	neg		;15b8   ; negativa
	ld (01444h),a		;15ba   ; 0x1444 velocidad del fundido
	sra a		;15bd   ; la mitad, la cuenta de partida
	ld (01445h),a		;15bf   ; 0x1445 cuenta del fundido
	ld a,c			;15c2
	ld (01443h),a		;15c3   ; 0x1443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	ret			;15c6
fundido:		; Un paso del fundido: cada tanto, el volumen general (1442) baja (4) o sube (5); al llegar a 0 corta
	ld a,(01443h)		;15c7   ; hay fundido?
	or a			;15ca
	ret z			;15cb
	cp 003h		;15cc
	ret z			;15ce
	ld hl,01445h		;15cf   ; la cuenta: + 16
	ld a,(hl)			;15d2
	add a,010h		;15d3
	ld (hl),a			;15d5
	ret nc			;15d6
	ld a,(01444h)		;15d7   ; al pasar: recarga
	add a,(hl)			;15da
	ld (hl),a			;15db
	ld hl,01442h		;15dc   ; 0x1442 volumen general (0-15)
	ld a,(01443h)		;15df   ; bajando?
	dec a			;15e2
	jr nz,L_15F2		;15e3
	dec (hl)			;15e5   ; volumen - 1
	jr nz,L_15FC		;15e6
	call callar		;15e8   ; en 0: callar
	ld a,003h		;15eb   ; y estado 3
	ld (01443h),a		;15ed   ; 0x1443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	jr L_15FC		;15f0
L_15F2:
	inc (hl)			;15f2   ; subiendo: volumen + 1
	ld a,(hl)			;15f3
	cp 00fh		;15f4
	jr c,L_15FC		;15f6
	xor a			;15f8   ; en 15: sin fundido
	ld (01443h),a		;15f9   ; 0x1443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
L_15FC:
	ld hl,0166ah		;15fc   ; los 12 canales: volumen por mandar
	ld b,00ch		;15ff
L_1601:
	ld e,(hl)			;1601   ; DE = la palabra de (HL)
	inc hl			;1602
	ld d,(hl)			;1603
	inc hl			;1604
	ex de,hl			;1605
	inc hl			;1606
	set 4,(hl)		;1607
	ex de,hl			;1609
	djnz L_1601		;160a
	ret			;160c
callar:		; Calla el PSG (1ABE) y, si lo hay, el FM (2074)
	call psg_callar		;160d   ; psg_callar: Registros 8, 9 y 10 a 0 y el 7 sin tono ni ruido
	ld a,(01042h)		;1610   ; hay FM?
	or a			;1613
	ret z			;1614
	jp fm_callar		;1615   ; fm_callar: Los 9 canales de FM sin nota (registros 0x20-0x28) y la bateria callada
efecto:		; Pone el efecto: el canal A a sonar con la ficha C
	add a,a			;1618   ; la ficha del canal A
	add a,06ah		;1619
	ld l,a			;161b
	adc a,016h		;161c
	sub l			;161e
	ld h,a			;161f
	ld e,(hl)			;1620   ; DE = la palabra de (HL)
	inc hl			;1621
	ld d,(hl)			;1622
	ld a,(de)			;1623   ; con efecto
	and 0f7h		;1624
	or 040h		;1626
	ld (de),a			;1628
	inc de			;1629
	ld a,(de)			;162a   ; todo por mandar
	or 0b8h		;162b
	ld (de),a			;162d
	ld hl,0000dh		;162e   ; el instrumento del efecto
	add hl,de			;1631
	ld (hl),c			;1632
	ret			;1633
nota_fuera:		; Quita la nota del canal (bandera 6 de C) y la marca para repintar
	res 6,c		;1634   ; sin nota
	set 5,b		;1636   ; todo por mandar
	set 4,b		;1638   ; volumen por mandar: si
	set 3,b		;163a   ; tono por mandar: si
	set 6,b		;163c   ; soltar la nota: si
	ld a,(ix+002h)		;163e   ; PSG (9-11)?
	cp 009h		;1641
	ret c			;1643
	cp 00ch		;1644
	ret nc			;1646
	jp env_vol_quita		;1647   ; env_vol_quita: Sin envolvente de volumen
fm_escribe:		; Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	push af			;164a
	ld a,e			;164b   ; el registro
	out (07ch),a		;164c
	nop			;164e
	nop			;164f
	ld a,d			;1650   ; el valor
	out (07dh),a		;1651
	pop af			;1653   ; la espera que pide el OPLL
	push af			;1654
	pop af			;1655
	nop			;1656
	nop			;1657
	ret			;1658
psg_escribe:		; Registro E del PSG = D (WRTPSG)
	push af			;1659
	ld a,e			;165a   ; A = el registro
	ld e,d			;165b
	call 00093h		;165c   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG (en la RAM: prog:8E57)
	ld e,a			;165f
	pop af			;1660
	ret			;1661
psg_lee:		; D = registro E del PSG (RDPSG)
	push af			;1662
	ld a,e			;1663   ; A = el registro
	call 00096h		;1664   ; BIOS RDPSG - Reads value from PSG-register | RDPSG (en la RAM: prog:8E5F)
	ld d,a			;1667
	pop af			;1668
	ret			;1669

; ----------------------------------------------------------------------
; DATOS canal_tabla: Los punteros a las 12 fichas de canal (166A: 9 de FM;
;   167C: 3 de PSG) y 1682 una variable de la partitura (saltos condicionados)
;   0x166a..0x1683  (25 bytes)
DATA_canal_tabla:
	defb 0a4h,012h,0c3h,012h,0e2h,012h,001h,013h,020h,013h,03fh,013h,05eh,013h,07dh,013h	; 166a  ........ .?.^.}.
	defb 09ch,013h,0bbh,013h,0e6h,013h,011h,014h,000h	; 167a  .........

; ======================================================================
; CODIGO 0x1683..0x17a5  (290 bytes)
; ======================================================================


cond_cero:		; La variable de los saltos condicionados (1682) a 0
	xor a			;1683   ; la condicion
	ld (01682h),a		;1684   ; 0x1682 condicion de la partitura
	ret			;1687
canal_empieza:		; El canal (IX) empieza su partitura en DE: duracion 0, sin vuelta, instrumento por defecto (3 en FM, 0x21 en PSG)
	bit 6,c		;1688   ; sin silencio: instrumento por mandar
	jr nz,L_168E		;168a
	set 5,b		;168c   ; instrumento por mandar: si
L_168E:
	ld a,c			;168e   ; en marcha, con nota sonando
	and 0e7h		;168f
	or 024h		;1691
	ld c,a			;1693
	ld (ix+003h),e		;1694   ; la partitura
	ld (ix+004h),d		;1697   ; canal +0x04 partitura (alto)
	xor a			;169a   ; sin vuelta ni duracion
	ld (ix+00ch),a		;169b   ; canal +0x0C vuelta de la llamada (bajo)
	ld (ix+00dh),a		;169e   ; canal +0x0D vuelta de la llamada (alto)
	ld (ix+005h),a		;16a1   ; canal +0x05 pulsos de la nota
	ld (ix+006h),0ffh		;16a4   ; sin soltar
	ld a,(ix+002h)		;16a8   ; FM o PSG?
	cp 009h		;16ab
	ld a,003h		;16ad   ; FM: instrumento 3
	jr c,L_16B3		;16af
	ld a,021h		;16b1   ; PSG: instrumento 0x21
L_16B3:
	ld (ix+007h),a		;16b3   ; canal +0x07 instrumento
	ret			;16b6

; ----------------------------------------------------------------------
; ===== La partitura: un pulso de un canal =====
; ----------------------------------------------------------------------
partitura:		; Un pulso del canal IX: baja la duracion de la nota; cuando se acaba lee bytes de la partitura: < 0xC0 nota, 0xC0-0xD7 silencio, 0xD8-0xEF nota con duracion, 0xF0-0xFF ordenes (tabla 17A5)
	push de			;16b7
	ld a,(ix+006h)		;16b8   ; la duracion de la nota soltada (gate)
	or a			;16bb   ; sin soltar?
	jp m,L_16C8		;16bc
	sub e			;16bf   ; los pulsos que han pasado
	ld (ix+006h),a		;16c0   ; canal +0x06 pulsos hasta soltarla
	jp p,L_16C8		;16c3
	set 6,b		;16c6   ; se suelta
L_16C8:
	ld a,(ix+005h)		;16c8   ; la duracion de la nota
	sub e			;16cb   ; los pulsos que han pasado
	ld (ix+005h),a		;16cc   ; canal +0x05 pulsos de la nota
	jp p,nota_fin		;16cf   ; queda nota: nada mas
	ld l,(ix+003h)		;16d2   ; canal +0x03 partitura (bajo)
	ld h,(ix+004h)		;16d5   ; canal +0x04 partitura (alto)
L_16D8:
	ld a,(hl)			;16d8   ; el byte siguiente de la partitura
	inc hl			;16d9
	cp 0d8h		;16da   ; 0xD8 en adelante?
	jr c,L_16E5		;16dc
	cp 0f0h		;16de   ; 0xF0 en adelante: una orden
	jp nc,partitura_orden		;16e0   ; partitura_orden: Las ordenes 0xF0-0xFF de la partitura
	jr L_16F5		;16e3
L_16E5:
	cp 0c0h		;16e5   ; 0xC0-0xD7: silencio de A - 0xBF pulsos
	jp c,L_1719		;16e7
	sub 0bfh		;16ea   ; los pulsos del silencio
	ld e,a			;16ec
L_16ED:
	res 4,c		;16ed   ; sin nota
	set 6,b		;16ef   ; soltar la nota: si
	xor a			;16f1
	jp L_18D5		;16f2
L_16F5:
	bit 4,c		;16f5   ; 0xD8-0xEF: nota y duracion en el byte siguiente
	jr nz,L_16FB		;16f7
	set 7,b		;16f9   ; nota nueva
L_16FB:
	set 4,c		;16fb   ; nota sonando: si
	sub 0d8h		;16fd   ; el byte de la duracion
	ld d,(hl)			;16ff
	inc hl			;1700
	srl d		;1701
	rla			;1703
	inc a			;1704
	ld e,a			;1705
	ld a,d			;1706
	and 003h		;1707
	ld (ix+00ah),a		;1709   ; la octava
	xor d			;170c
	rrca			;170d
	rrca			;170e
	add a,(ix+009h)		;170f   ; la nota + el transporte
	ld (ix+00bh),a		;1712   ; canal +0x0B nota
	xor a			;1715
	jp nota_pon		;1716   ; nota_pon: Pone la nota leida
L_1719:
	bit 4,c		;1719   ; < 0xC0: nota (bits 0-1 octava, el resto la duracion) y otro byte con el tono
	jr nz,L_171F		;171b
	set 7,b		;171d   ; nota nueva
L_171F:
	res 4,c		;171f   ; nota sonando: no
	ld d,a			;1721
	and 003h		;1722
	ld (ix+00ah),a		;1724   ; la octava
	xor d			;1727
	add a,004h		;1728
	ld e,a			;172a
	ld a,(hl)			;172b   ; el tono
	inc hl			;172c
	ld d,a			;172d
	and 01fh		;172e
	add a,(ix+009h)		;1730   ; + el transporte
	ld (ix+00bh),a		;1733   ; canal +0x0B nota
	ld a,d			;1736   ; la duracion de soltar: segun los bits altos del tono (1/8, 1/4, 3/8, 1/2, 5/8, 3/4, 7/8 o entera)
	rla			;1737
	jr c,L_175E		;1738
	rla			;173a
	jr c,L_174C		;173b
	rla			;173d
	jr c,L_1747		;173e
	ld a,e			;1740
	rrca			;1741
	rrca			;1742
	srl a		;1743
	jr L_1787		;1745
L_1747:
	ld a,e			;1747
	rrca			;1748
	rrca			;1749
	jr L_1787		;174a
L_174C:
	rla			;174c   ; 3/8 o 1/2
	jr c,L_1759		;174d
	ld a,e			;174f
	rrca			;1750
	rrca			;1751
	ld d,a			;1752   ; 3/8: (n/4) * 3 / 2
	add a,a			;1753
	add a,d			;1754
	srl a		;1755
	jr L_1787		;1757
L_1759:
	ld a,e			;1759   ; 1/2
	srl a		;175a
	jr L_1787		;175c
L_175E:
	rla			;175e   ; 5/8 en adelante
	jr c,L_1777		;175f
	rla			;1761
	jr c,L_176F		;1762
	ld a,e			;1764   ; 5/8: (n/4) * 5 / 2
	rrca			;1765
	rrca			;1766
	ld d,a			;1767
	add a,a			;1768
	add a,a			;1769
	add a,d			;176a
	srl a		;176b
	jr L_1787		;176d
L_176F:
	ld a,e			;176f   ; 3/4: (n/4) * 3
	rrca			;1770
	rrca			;1771
	ld d,a			;1772
	add a,a			;1773
	add a,d			;1774
	jr L_1787		;1775
L_1777:
	rla			;1777   ; 7/8 o entera
	jr c,L_1784		;1778
	ld a,e			;177a   ; 7/8: n - n/8
	rrca			;177b
	rrca			;177c
	srl a		;177d
	sub e			;177f
	neg		;1780
	jr L_1787		;1782
L_1784:
	ld a,e			;1784   ; entera: n
	jr L_178A		;1785
L_1787:
	jr nz,L_178A		;1787   ; al menos 1
	inc a			;1789
L_178A:
	rrca			;178a   ; el resultado
	rrca			;178b
	and 03fh		;178c
	srl e		;178e
	srl e		;1790
	jp nota_pon		;1792   ; nota_pon: Pone la nota leida
partitura_orden:		; Las ordenes 0xF0-0xFF de la partitura: tabla de 16 palabras en 17A5
	add a,a			;1795
	add a,0c5h		;1796
	ld e,a			;1798
	adc a,016h		;1799
	sub e			;179b
	ld d,a			;179c
	ex de,hl			;179d
	ld a,(hl)			;179e   ; HL = la palabra de (HL)
	inc hl			;179f
	ld h,(hl)			;17a0
	ld l,a			;17a1
	ex de,hl			;17a2
	push de			;17a3   ; la orden
	ret			;17a4

; ----------------------------------------------------------------------
; DATOS partitura_ordenes: Las 16 ordenes de la partitura: F0 llamar, F1
;   saltar, F2 volver, F3 condicion, F4 salto condicionado, F5 tempo, F6
;   volumen, F7 instrumento, F8 transporte, F9 envolvente de tono, FA
;   envolvente de volumen, FB, FC ruido, FD sin ruido, FE silencio, FF fin
;   0x17a5..0x17c5  (32 bytes)
DATA_partitura_ordenes:
	defb 0c5h,017h,0d8h,017h,0dfh,017h,021h,018h,038h,018h,04ch,018h,051h,018h,05ch,018h	; 17a5  ......!.8.L.Q.\.
	defb 064h,018h,097h,018h,09fh,018h,0abh,018h,0bdh,018h,0c3h,018h,0cah,018h,0d8h,016h	; 17b5  d...............

; ======================================================================
; CODIGO 0x17c5..0x191d  (344 bytes)
; ======================================================================


orden_llamar:		; F0: llama a la direccion (vuelve con F2)
	ld e,(hl)			;17c5   ; la direccion
	inc hl			;17c6
	ld d,(hl)			;17c7
	inc hl			;17c8
	ld (ix+00ch),l		;17c9   ; la vuelta
	ld (ix+00dh),h		;17cc   ; canal +0x0D vuelta de la llamada (alto)
	ex de,hl			;17cf
	bit 3,c		;17d0   ; con envolvente de tono: se quita
	call nz,env_tono_quita		;17d2   ; env_tono_quita: Sin envolvente de tono
	jp L_16D8		;17d5
orden_saltar:		; F1: salta a la direccion
	ld a,(hl)			;17d8   ; la direccion
	inc hl			;17d9
	ld h,(hl)			;17da
	ld l,a			;17db
	jp L_16D8		;17dc
orden_volver:		; F2: vuelve de una llamada; si no hay, la pista acaba (y si acaban todas, la cancion)
	ld e,(ix+00ch)		;17df   ; hay vuelta?
	ld d,(ix+00dh)		;17e2   ; canal +0x0D vuelta de la llamada (alto)
	ld a,e			;17e5
	or d			;17e6
	jr z,L_17F4		;17e7
	ex de,hl			;17e9   ; si: alli, y se borra
	xor a			;17ea
	ld (ix+00ch),a		;17eb   ; canal +0x0C vuelta de la llamada (bajo)
	ld (ix+00dh),a		;17ee   ; canal +0x0D vuelta de la llamada (alto)
	jp L_16D8		;17f1
L_17F4:
	res 5,c		;17f4   ; el canal se para
	set 6,b		;17f6   ; soltar la nota: si
	push bc			;17f8
	ld c,(ix+002h)		;17f9   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	ld hl,0166ah		;17fc   ; los 12 canales: queda alguno en marcha?
	ld b,00ch		;17ff
L_1801:
	ld e,(hl)			;1801   ; cada canal
	inc hl			;1802
	ld d,(hl)			;1803
	inc hl			;1804
	ld a,(de)			;1805   ; en marcha?
	and 020h		;1806
	jr z,L_1810		;1808
	inc de			;180a   ; su numero
	inc de			;180b
	ld a,(de)			;180c
	cp c			;180d   ; otro canal suena con el mismo numero?
	jr nz,L_181D		;180e
L_1810:
	djnz L_1801		;1810   ; el siguiente
	ld hl,00000h		;1812   ; ninguno: la cancion acabo
	ld (0143ch),hl		;1815   ; 0x143C pulsos de la cancion (0 = no suena)
	ld a,00fh		;1818   ; volumen 15
	ld (01442h),a		;181a   ; 0x1442 volumen general (0-15)
L_181D:
	pop bc			;181d
	jp nota_fin		;181e   ; nota_fin: Fin del pulso del canal
orden_cond:		; F3: cambia la variable de condicion (and, xor; con bit 7 mezcla el registro R: al azar)
	ld a,(01682h)		;1821   ; la condicion: and y xor
	and (hl)			;1824
	inc hl			;1825
	xor (hl)			;1826
	inc hl			;1827
	jp p,L_1832		;1828
	ld e,a			;182b
	ld a,r		;182c   ; con bit 7: un bit al azar del registro R
	rrca			;182e
	or 07fh		;182f
	and e			;1831
L_1832:
	ld (01682h),a		;1832   ; 0x1682 condicion de la partitura
	jp L_16D8		;1835
orden_si:		; F4: salto relativo si la condicion da 0
	ld a,(01682h)		;1838   ; 0x1682 condicion de la partitura
	and (hl)			;183b
	inc hl			;183c
	xor (hl)			;183d
	inc hl			;183e
	ld a,(hl)			;183f   ; el salto
	inc hl			;1840
	jp nz,L_16D8		;1841   ; la condicion no da 0: sigue
	ld e,a			;1844   ; salto con signo
	rla			;1845
	sbc a,a			;1846
	ld d,a			;1847
	add hl,de			;1848
	jp L_16D8		;1849
orden_silencio_30:		; Silencio de 0x30 pulsos
	ld e,030h		;184c   ; 0x30 pulsos
	jp L_16ED		;184e
orden_tempo:		; F5: el tempo (143F)
	ld e,(hl)			;1851   ; DE = la palabra de (HL)
	inc hl			;1852
	ld d,(hl)			;1853
	inc hl			;1854
	ld (0143fh),de		;1855   ; el tempo nuevo
	jp L_16D8		;1859
orden_volumen:		; F6: el volumen del canal
	ld a,(hl)			;185c
	inc hl			;185d
	ld (ix+008h),a		;185e   ; el volumen del canal
	jp L_16D8		;1861
orden_instrumento:		; F7: el instrumento (FM 3-0x20, PSG 0x21-0x34)
	ld a,(hl)			;1864
	inc hl			;1865
	cp 000h		;1866   ; los instrumentos validos: 0-2 siempre
	jp c,L_1870		;1868
	cp 003h		;186b
	jp c,L_188F		;186d
L_1870:
	ld e,a			;1870
	ld a,(ix+002h)		;1871   ; FM: 3-0x20
	cp 009h		;1874
	ld a,e			;1876
	jr nc,L_1885		;1877
	cp 003h		;1879
	jp c,L_16D8		;187b
	cp 021h		;187e
	jp nc,L_16D8		;1880
	jr L_188F		;1883
L_1885:
	cp 021h		;1885   ; PSG: 0x21-0x34
	jp c,L_16D8		;1887
	cp 035h		;188a
	jp nc,L_16D8		;188c
L_188F:
	ld (ix+007h),a		;188f   ; el instrumento
	set 5,b		;1892   ; instrumento por mandar
	jp L_16D8		;1894
orden_transporte:		; F8: transporte de las notas
	ld a,(hl)			;1897
	inc hl			;1898
	ld (ix+009h),a		;1899   ; el transporte
	jp L_16D8		;189c
orden_env_tono:		; F9: envolvente de tono
	ld e,(hl)			;189f   ; DE = la palabra de (HL)
	inc hl			;18a0
	ld d,(hl)			;18a1
	inc hl			;18a2
	bit 6,c		;18a3   ; si suena una nota
	call z,env_tono_pon		;18a5   ; env_tono_pon: Pone la envolvente de tono DE (orden F9)
	jp L_16D8		;18a8
orden_env_volumen:		; FA: envolvente de volumen
	ld e,(hl)			;18ab   ; DE = la palabra de (HL)
	inc hl			;18ac
	ld d,(hl)			;18ad
	inc hl			;18ae
	bit 6,c		;18af   ; si suena una nota
	jp nz,L_16D8		;18b1
	ld (ix+011h),e		;18b4   ; la envolvente de volumen
	ld (ix+012h),d		;18b7   ; canal +0x12 env. de tono (alto)
	jp L_16D8		;18ba
orden_fb:		; FB: nada (1A47)
	call nada_1a47		;18bd   ; nada_1a47: `ret`
	jp L_16D8		;18c0
orden_ruido:		; FC: con ruido (ficha +0x1E = 0x20)
	ld (ix+01eh),020h		;18c3   ; con ruido
	jp L_16D8		;18c7
orden_sin_ruido:		; FD: sin ruido
	ld (ix+01eh),000h		;18ca   ; sin ruido
	jp L_16D8		;18ce
nota_pon:		; Pone la nota leida: duraciones y marcas de repintar
	set 4,b		;18d1   ; tono y volumen por mandar
	set 3,b		;18d3   ; tono por mandar: si
L_18D5:
	dec a			;18d5   ; los pulsos hasta soltar
	ld (ix+006h),a		;18d6   ; canal +0x06 pulsos hasta soltarla
	ld a,(ix+005h)		;18d9   ; la duracion + los pulsos
	add a,e			;18dc
	ld (ix+005h),a		;18dd   ; canal +0x05 pulsos de la nota
	jp m,L_16D8		;18e0   ; no llega a sonar: otro byte
	ld (ix+003h),l		;18e3   ; donde sigue la partitura
	ld (ix+004h),h		;18e6   ; canal +0x04 partitura (alto)
nota_fin:		; Fin del pulso del canal: lo que hay que mandar a los registros
	bit 6,c		;18e9   ; sin nota?
	jr z,L_18F2		;18eb
	ld b,(ix+001h)		;18ed   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	jr L_1910		;18f0
L_18F2:
	bit 7,b		;18f2   ; nota nueva?
	jr z,L_1904		;18f4
	bit 2,c		;18f6   ; nota ligada?
	set 2,c		;18f8   ; nota ligada: si
	jr z,L_190E		;18fa
	bit 6,b		;18fc   ; soltar la nota?
	jr nz,L_190E		;18fe
	res 7,b		;1900   ; nota nueva por mandar: no
	jr L_1910		;1902
L_1904:
	bit 6,b		;1904   ; soltar?
	jr z,L_1910		;1906
	bit 2,c		;1908   ; nota ligada?
	res 2,c		;190a   ; nota ligada: no
	jr nz,L_1910		;190c
L_190E:
	res 6,b		;190e   ; soltar la nota: no
L_1910:
	pop de			;1910
	bit 3,c		;1911   ; con envolvente de tono?
	ret z			;1913
L_1914:
	push de			;1914   ; un paso por cada pulso
	call env_tono_paso		;1915   ; env_tono_paso: Un paso de la envolvente de tono
	pop de			;1918   ; quita de la pila el argumento que se le paso
	dec e			;1919
	jr nz,L_1914		;191a
	ret			;191c

; ----------------------------------------------------------------------
; DATOS psg_mezcla: 191D: el registro 7 del PSG que se manda; 191E: la forma
;   de la envolvente
;   0x191d..0x191f  (2 bytes)
DATA_psg_mezcla:
	defb 000h,000h	; 191d

; ======================================================================
; CODIGO 0x191f..0x1ada  (443 bytes)
; ======================================================================


psg_parar:		; Los 3 canales de PSG a cero y el PSG callado
	ld hl,0167ch		;191f   ; los 3 canales de PSG
	ld b,003h		;1922
L_1924:
	push bc			;1924
	ld e,(hl)			;1925   ; DE = la palabra de (HL)
	inc hl			;1926
	ld d,(hl)			;1927
	inc hl			;1928
	push de			;1929   ; IX = la ficha
	pop ix		;192a
	ld c,(ix+000h)		;192c   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,000h		;192f
	call env_vol_cero		;1931   ; envolventes a cero
	call env_cero		;1934   ; env_cero: Envolvente de tono del canal a cero
	call psg_ruido_off		;1937   ; sin ruido
	ld (ix+000h),c		;193a   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;193d   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop bc			;1940
	djnz L_1924		;1941
	xor a			;1943   ; sin envolvente del PSG
	ld (0191eh),a		;1944   ; 0x191E forma de la envolvente del PSG
	jp psg_callar		;1947   ; el PSG callado

; ----------------------------------------------------------------------
; ===== Un canal de PSG a sus registros =====
; ----------------------------------------------------------------------
psg_canal:		; El canal de PSG (IX) a los registros: tono (con su envolvente), volumen (con la suya), ruido
	bit 7,b		;194a   ; nota nueva?
	jr z,L_198B		;194c
	res 7,b		;194e   ; nota nueva por mandar: no
	res 6,b		;1950   ; soltar la nota: no
	bit 5,b		;1952   ; instrumento por mandar?
	jr z,L_1967		;1954
	res 5,b		;1956   ; instrumento por mandar: no
	res 1,c		;1958   ; tabla de notas: no
	bit 6,c		;195a   ; sin nota: el instrumento del efecto
	ld a,(ix+007h)		;195c   ; canal +0x07 instrumento
	jr z,L_1964		;195f
	ld a,(ix+00eh)		;1961   ; canal +0x0E instrumento del efecto
L_1964:
	call instrumento_psg		;1964   ; el instrumento
L_1967:
	bit 1,c		;1967   ; con tabla de notas?
	jr z,L_1985		;1969
	ld l,(ix+00fh)		;196b   ; la tabla
	ld h,(ix+010h)		;196e   ; canal +0x10 tabla de notas (alto)
	ld a,(ix+00bh)		;1971   ; la nota en la tabla
	sub (hl)			;1974
	inc hl			;1975
	add a,a			;1976
	add a,l			;1977
	ld l,a			;1978
	jr nc,L_197C		;1979
	inc h			;197b
L_197C:
	ld a,(hl)			;197c   ; la nota de la tabla y su instrumento
	ld (ix+00bh),a		;197d   ; canal +0x0B nota
	inc hl			;1980
	ld a,(hl)			;1981
	call instrumento_psg		;1982   ; instrumento_psg: El instrumento A del PSG (tabla 2727)
L_1985:
	call env_tono_empieza		;1985   ; las envolventes de tono y de volumen
	call env_vol_empieza		;1988   ; env_vol_empieza: Empieza la envolvente de volumen
L_198B:
	bit 6,b		;198b   ; soltar?
	jp z,L_1995		;198d
	res 6,b		;1990   ; soltar la nota: no
	call env_vol_suelta		;1992   ; la parte final de la envolvente de volumen
L_1995:
	bit 0,c		;1995   ; envolvente de tono en curso?
	call nz,env_tono_paso		;1997   ; env_tono_paso: Un paso de la envolvente de tono
	bit 2,b		;199a   ; envolvente de volumen?
	call nz,env_vol_paso		;199c   ; env_vol_paso: Un paso de la envolvente de volumen (y de la de ruido
	bit 3,b		;199f   ; tono por mandar?
	jp z,L_1A1C		;19a1
	res 3,b		;19a4   ; tono por mandar: no
	bit 6,c		;19a6   ; sin nota: la nota 0x3C
	ld a,03ch		;19a8
	jr nz,L_19AF		;19aa
	ld a,(ix+00bh)		;19ac   ; si no, la del canal
L_19AF:
	add a,(ix+01ah)		;19af   ; + el desplazamiento
	jp p,L_19BA		;19b2
	jp po,tono_grave		;19b5   ; tono_grave: Nota por debajo
	jr tono_agudo		;19b8
L_19BA:
	cp 018h		;19ba   ; por debajo de 0x18?
	jr c,tono_grave		;19bc
	cp 078h		;19be   ; por encima de 0x78?
	jr nc,tono_agudo		;19c0
	add a,a			;19c2   ; la tabla de periodos del PSG (1AAA)
	add a,0aah		;19c3
	ld l,a			;19c5
	adc a,01ah		;19c6
	sub l			;19c8
	ld h,a			;19c9
	ld a,(ix+019h)		;19ca   ; el desplazamiento fino
	and 0f0h		;19cd
	or (hl)			;19cf
	rrca			;19d0
	rrca			;19d1
	rrca			;19d2
	rrca			;19d3
	ld e,a			;19d4
	ld d,000h		;19d5
	inc hl			;19d7
	ld a,(hl)			;19d8
	ld hl,01b9ah		;19d9   ; la tabla de periodos
	add hl,de			;19dc
	add hl,de			;19dd
	ld e,(hl)			;19de   ; DE = la palabra de (HL)
	inc hl			;19df
	ld d,(hl)			;19e0
	add a,0f6h		;19e1   ; la octava: cuantos `srl` (19F6 + 3 * n)
	ld l,a			;19e3
	adc a,019h		;19e4
	sub l			;19e6
	ld h,a			;19e7
	ld a,e			;19e8
	jp (hl)			;19e9   ; y se divide por 2^octava saltando dentro de la escalera de `srl` (19F6)
tono_grave:		; Nota por debajo: el periodo mas grave
	ld d,0eeh		;19ea   ; el mas grave
	ld l,00eh		;19ec
	jr L_1A0D		;19ee
tono_agudo:		; Nota por encima: el periodo mas agudo
	ld d,00eh		;19f0   ; el mas agudo
	ld l,000h		;19f2
	jr L_1A0D		;19f4
L_19F6:
	srl d		;19f6   ; periodo / 2
	rra			;19f8
L_19F9:
	srl d		;19f9
	rra			;19fb
L_19FC:
	srl d		;19fc
	rra			;19fe
L_19FF:
	srl d		;19ff
	rra			;1a01
L_1A02:
	srl d		;1a02
	rra			;1a04
L_1A05:
	srl d		;1a05
	rra			;1a07
L_1A08:
	srl d		;1a08
	rra			;1a0a
L_1A0B:
	ld l,d			;1a0b   ; el periodo: L alto, D bajo
	ld d,a			;1a0c
L_1A0D:
	ld a,(ix+002h)		;1a0d   ; registro 2 * (canal - 9)
	add a,0f7h		;1a10
	add a,a			;1a12
	ld e,a			;1a13
	call psg_escribe		;1a14   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	inc e			;1a17   ; y el siguiente
	ld d,l			;1a18
	call psg_escribe		;1a19   ; psg_escribe: Registro E del PSG = D (WRTPSG)
L_1A1C:
	bit 4,b		;1a1c   ; volumen por mandar?
	ret z			;1a1e
	res 4,b		;1a1f   ; volumen por mandar: no
	bit 1,b		;1a21   ; con envolvente del PSG: no
	ret nz			;1a23
	bit 6,c		;1a24   ; el volumen: canal + nota + fundido + envolvente
	ld d,012h		;1a26   ; sin nota: 0x12
	jr nz,L_1A31		;1a28
	ld a,(ix+008h)		;1a2a   ; el volumen del canal + octava
	add a,(ix+00ah)		;1a2d   ; canal +0x0A octava
	ld d,a			;1a30
L_1A31:
	ld a,(01442h)		;1a31   ; + el volumen general
	add a,d			;1a34
	add a,(ix+024h)		;1a35   ; + la envolvente
	sub 021h		;1a38   ; - 0x21
	jr nc,L_1A3D		;1a3a
	xor a			;1a3c   ; por debajo de 0: 0
L_1A3D:
	ld d,a			;1a3d   ; registros 8-10
	ld a,(ix+002h)		;1a3e   ; registro 8 + (canal - 9)
	add a,0ffh		;1a41
	ld e,a			;1a43
	jp psg_escribe		;1a44   ; psg_escribe: Registro E del PSG = D (WRTPSG)
nada_1a47:		; `ret`
	ret			;1a47
instrumento_psg:		; El instrumento A del PSG (tabla 2727): su envolvente de volumen y de tono
	ld l,a			;1a48   ; la ficha del instrumento: 2727 + 4 * A
	ld h,000h		;1a49
	add hl,hl			;1a4b
	add hl,hl			;1a4c
	ld de,02727h		;1a4d
	add hl,de			;1a50
	ld e,(hl)			;1a51   ; DE = la palabra de (HL)
	inc hl			;1a52
	ld d,(hl)			;1a53
	inc hl			;1a54
	ld a,e			;1a55   ; 1: es una tabla de notas
	dec a			;1a56
	or d			;1a57
	jr nz,L_1A66		;1a58
	set 1,c		;1a5a   ; tabla de notas: si
	ld a,(hl)			;1a5c
	ld (ix+00fh),a		;1a5d   ; canal +0x0F tabla de notas (bajo)
	inc hl			;1a60
	ld a,(hl)			;1a61
	ld (ix+010h),a		;1a62   ; canal +0x10 tabla de notas (alto)
	ret			;1a65
L_1A66:
	ld (ix+011h),e		;1a66   ; la envolvente de tono
	ld (ix+012h),d		;1a69   ; canal +0x12 env. de tono (alto)
	ld e,(hl)			;1a6c   ; la de volumen
	inc hl			;1a6d
	ld d,(hl)			;1a6e
	inc hl			;1a6f
	ld a,(de)			;1a70
	inc de			;1a71
	ld (ix+01bh),e		;1a72   ; canal +0x1B env. de volumen (bajo)
	ld (ix+01ch),d		;1a75   ; canal +0x1C env. de volumen (alto)
	push hl			;1a78
	ld e,a			;1a79   ; DE = A con su signo
	rla			;1a7a
	sbc a,a			;1a7b
	ld d,a			;1a7c
	ld hl,024c9h		;1a7d   ; sus saltos
	add hl,de			;1a80
	ld a,(hl)			;1a81
	ld (ix+025h),a		;1a82   ; canal +0x25 salto de volumen al soltar (bajo)
	inc hl			;1a85
	ld a,(hl)			;1a86
	ld (ix+026h),a		;1a87   ; canal +0x26 salto de volumen al soltar (alto)
	pop hl			;1a8a
	ret			;1a8b
psg_ruido_on:		; El canal con ruido (registro 7)
	set 0,b		;1a8c   ; ruido: bits 3-5 del registro 7
	ld d,038h		;1a8e
	jr L_1A96		;1a90
psg_ruido_off:		; El canal sin ruido (registro 7)
	res 0,b		;1a92   ; tono: bits 0-2
	ld d,007h		;1a94
L_1A96:
	ld a,(ix+002h)		;1a96   ; el canal 0-2
	add a,0f7h		;1a99
	ld e,a			;1a9b
	ld a,d			;1a9c
	push af			;1a9d
	ld a,e			;1a9e
	or a			;1a9f
	ld d,009h		;1aa0   ; el bit de ese canal
	jr z,L_1AAB		;1aa2
	rlc d		;1aa4
	dec a			;1aa6
	jr z,L_1AAB		;1aa7
	rlc d		;1aa9
L_1AAB:
	ld e,d			;1aab
	ld a,(0191dh)		;1aac   ; el registro 7
	or e			;1aaf
	ld d,a			;1ab0
	pop af			;1ab1
	and e			;1ab2   ; se cambia ese bit
	cpl			;1ab3
	and d			;1ab4
	ld (0191dh),a		;1ab5   ; 0x191D registro 7 del PSG
	ld d,a			;1ab8
	ld e,007h		;1ab9   ; registro 7
	jp psg_escribe		;1abb   ; psg_escribe: Registro E del PSG = D (WRTPSG)
psg_callar:		; Registros 8, 9 y 10 a 0 y el 7 sin tono ni ruido
	ld de,00008h		;1abe   ; registro 8 = 0
	call psg_escribe		;1ac1   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	inc e			;1ac4   ; registro 9 = 0
	call psg_escribe		;1ac5   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	inc e			;1ac8   ; registro 10 = 0
	call psg_escribe		;1ac9   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	ld a,(0191dh)		;1acc   ; registro 7: sin tono ni ruido
	and 0c0h		;1acf
	or 038h		;1ad1
	ld (0191dh),a		;1ad3   ; 0x191D registro 7 del PSG
	ld d,a			;1ad6
	jp psg_escribe		;1ad7   ; psg_escribe: Registro E del PSG = D (WRTPSG)

; ----------------------------------------------------------------------
; DATOS psg_tablas: Tablas del PSG: periodos de las notas (1AAA en adelante),
;   la escalera de octavas (1B9A) e instrumentos
;   0x1ada..0x1d1a  (576 bytes)
DATA_psg_tablas:
	defb 000h,015h,001h,015h,002h,015h,003h,015h,004h,015h,005h,015h,006h,015h,007h,015h	; 1ada  ................
	defb 008h,015h,009h,015h,00ah,015h,00bh,015h,000h,012h,001h,012h,002h,012h,003h,012h	; 1aea  ................
	defb 004h,012h,005h,012h,006h,012h,007h,012h,008h,012h,009h,012h,00ah,012h,00bh,012h	; 1afa  ................
	defb 000h,00fh,001h,00fh,002h,00fh,003h,00fh,004h,00fh,005h,00fh,006h,00fh,007h,00fh	; 1b0a  ................
	defb 008h,00fh,009h,00fh,00ah,00fh,00bh,00fh,000h,00ch,001h,00ch,002h,00ch,003h,00ch	; 1b1a  ................
	defb 004h,00ch,005h,00ch,006h,00ch,007h,00ch,008h,00ch,009h,00ch,00ah,00ch,00bh,00ch	; 1b2a  ................
	defb 000h,009h,001h,009h,002h,009h,003h,009h,004h,009h,005h,009h,006h,009h,007h,009h	; 1b3a  ................
	defb 008h,009h,009h,009h,00ah,009h,00bh,009h,000h,006h,001h,006h,002h,006h,003h,006h	; 1b4a  ................
	defb 004h,006h,005h,006h,006h,006h,007h,006h,008h,006h,009h,006h,00ah,006h,00bh,006h	; 1b5a  ................
	defb 000h,003h,001h,003h,002h,003h,003h,003h,004h,003h,005h,003h,006h,003h,007h,003h	; 1b6a  ................
	defb 008h,003h,009h,003h,00ah,003h,00bh,003h,000h,000h,001h,000h,002h,000h,003h,000h	; 1b7a  ................
	defb 004h,000h,005h,000h,006h,000h,007h,000h,008h,000h,009h,000h,00ah,000h,00bh,000h	; 1b8a  ................
	defb 05ch,00dh,050h,00dh,044h,00dh,038h,00dh,02bh,00dh,01fh,00dh,013h,00dh,007h,00dh	; 1b9a  \.P.D.8.+.......
	defb 0fbh,00ch,0efh,00ch,0e3h,00ch,0d7h,00ch,0cbh,00ch,0c0h,00ch,0b4h,00ch,0a8h,00ch	; 1baa  ................
	defb 09dh,00ch,091h,00ch,085h,00ch,07ah,00ch,06eh,00ch,063h,00ch,057h,00ch,04ch,00ch	; 1bba  ......z.n.c.W.L.
	defb 041h,00ch,035h,00ch,02ah,00ch,01fh,00ch,014h,00ch,008h,00ch,0fdh,00bh,0f2h,00bh	; 1bca  A.5.*...........
	defb 0e7h,00bh,0dch,00bh,0d1h,00bh,0c6h,00bh,0bch,00bh,0b1h,00bh,0a6h,00bh,09bh,00bh	; 1bda  ................
	defb 091h,00bh,086h,00bh,07bh,00bh,071h,00bh,066h,00bh,05ch,00bh,051h,00bh,047h,00bh	; 1bea  ....{.q.f.\.Q.G.
	defb 03ch,00bh,032h,00bh,028h,00bh,01dh,00bh,013h,00bh,009h,00bh,0ffh,00ah,0f4h,00ah	; 1bfa  <.2.(...........
	defb 0eah,00ah,0e0h,00ah,0d6h,00ah,0cch,00ah,0c2h,00ah,0b8h,00ah,0afh,00ah,0a5h,00ah	; 1c0a  ................
	defb 09bh,00ah,091h,00ah,087h,00ah,07eh,00ah,074h,00ah,06ah,00ah,061h,00ah,057h,00ah	; 1c1a  ......~.t.j.a.W.
	defb 04eh,00ah,044h,00ah,03bh,00ah,031h,00ah,028h,00ah,01eh,00ah,015h,00ah,00ch,00ah	; 1c2a  N.D...1.(.......
	defb 002h,00ah,0f9h,009h,0f0h,009h,0e7h,009h,0deh,009h,0d5h,009h,0cch,009h,0c3h,009h	; 1c3a  ................
	defb 0bah,009h,0b1h,009h,0a8h,009h,09fh,009h,096h,009h,08dh,009h,084h,009h,07bh,009h	; 1c4a  ..............{.
	defb 073h,009h,06ah,009h,061h,009h,059h,009h,050h,009h,047h,009h,03fh,009h,036h,009h	; 1c5a  s.j.a.Y.P.G.?.6.
	defb 02eh,009h,025h,009h,01dh,009h,014h,009h,00ch,009h,004h,009h,0fbh,008h,0f3h,008h	; 1c6a  ..%.............
	defb 0ebh,008h,0e3h,008h,0dah,008h,0d2h,008h,0cah,008h,0c2h,008h,0bah,008h,0b2h,008h	; 1c7a  ................
	defb 0aah,008h,0a2h,008h,09ah,008h,092h,008h,08ah,008h,082h,008h,07ah,008h,073h,008h	; 1c8a  ............z.s.
	defb 06bh,008h,063h,008h,05bh,008h,054h,008h,04ch,008h,044h,008h,03dh,008h,035h,008h	; 1c9a  k.c.[.T.L.D.=.5.
	defb 02dh,008h,026h,008h,01eh,008h,017h,008h,00fh,008h,008h,008h,001h,008h,0f9h,007h	; 1caa  -.&.............
	defb 0f2h,007h,0ebh,007h,0e3h,007h,0dch,007h,0d5h,007h,0cdh,007h,0c6h,007h,0bfh,007h	; 1cba  ................
	defb 0b8h,007h,0b1h,007h,0aah,007h,0a3h,007h,09ch,007h,095h,007h,08eh,007h,087h,007h	; 1cca  ................
	defb 080h,007h,079h,007h,072h,007h,06bh,007h,064h,007h,05dh,007h,057h,007h,050h,007h	; 1cda  ..y.r.k.d.].W.P.
	defb 049h,007h,042h,007h,03ch,007h,035h,007h,02eh,007h,028h,007h,021h,007h,01ah,007h	; 1cea  I.B.<.5...(.!...
	defb 014h,007h,00dh,007h,007h,007h,000h,007h,0fah,006h,0f4h,006h,0edh,006h,0e7h,006h	; 1cfa  ................
	defb 0e0h,006h,0dah,006h,0d4h,006h,0cdh,006h,0c7h,006h,0c1h,006h,0bbh,006h,0b4h,006h	; 1d0a  ................

; ----------------------------------------------------------------------
; DATOS fm_ritmo: Variables del FM: 1D1A-1D1C volumenes de la bateria, 1D1D el
;   registro 0x0E (modo ritmo)
;   0x1d1a..0x1d23  (9 bytes)
DATA_fm_ritmo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d1a  .........

; ======================================================================
; CODIGO 0x1d23..0x20b0  (909 bytes)
; ======================================================================


fm_parar:		; Los 9 canales de FM a cero y el FM callado
	xor a			;1d23   ; sin modo ritmo
	ld (01d1dh),a		;1d24   ; 0x1D1D registro 0x0E del OPLL (ritmo)
	ld hl,0166ah		;1d27   ; los 9 de FM
	ld b,009h		;1d2a
L_1D2C:
	push bc			;1d2c
	ld e,(hl)			;1d2d   ; DE = la palabra de (HL)
	inc hl			;1d2e
	ld d,(hl)			;1d2f
	inc hl			;1d30
	push de			;1d31   ; IX = la ficha
	pop ix		;1d32
	ld c,(ix+000h)		;1d34   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,000h		;1d37
	call env_cero		;1d39   ; env_cero: Envolvente de tono del canal a cero
	ld (ix+000h),c		;1d3c   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;1d3f   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop bc			;1d42
	djnz L_1D2C		;1d43
	jp fm_callar		;1d45   ; fm_callar: Los 9 canales de FM sin nota (registros 0x20-0x28) y la bateria callada

; ----------------------------------------------------------------------
; ===== Un canal de FM a sus registros =====
; ----------------------------------------------------------------------
fm_canal:		; El canal de FM (IX) a los registros del OPLL: instrumento, volumen (0x30 + canal), tono y nota (0x10/0x20 + canal); en modo ritmo los canales 6-8 son la bateria
	bit 7,b		;1d48   ; nota nueva?
	jp z,L_1D84		;1d4a
	bit 5,b		;1d4d   ; instrumento por mandar?
	jp z,L_1D63		;1d4f
	res 5,b		;1d52   ; instrumento por mandar: no
	res 1,c		;1d54   ; tabla de notas: no
	bit 6,c		;1d56   ; sin nota (silencio)?
	ld a,(ix+007h)		;1d58   ; el instrumento
	jr z,L_1D60		;1d5b
	ld a,(ix+00eh)		;1d5d   ; sin nota: el del efecto
L_1D60:
	call instrumento_fm		;1d60   ; instrumento_fm: El instrumento A del FM
L_1D63:
	bit 1,c		;1d63   ; con tabla de notas?
	jr z,L_1D81		;1d65
	ld l,(ix+00fh)		;1d67   ; canal +0x0F tabla de notas (bajo)
	ld h,(ix+010h)		;1d6a   ; canal +0x10 tabla de notas (alto)
	ld a,(ix+00bh)		;1d6d   ; canal +0x0B nota
	sub (hl)			;1d70
	inc hl			;1d71
	add a,a			;1d72
	add a,l			;1d73
	ld l,a			;1d74
	jr nc,L_1D78		;1d75
	inc h			;1d77
L_1D78:
	ld a,(hl)			;1d78
	ld (ix+00bh),a		;1d79   ; canal +0x0B nota
	inc hl			;1d7c
	ld a,(hl)			;1d7d
	call instrumento_fm		;1d7e   ; instrumento_fm: El instrumento A del FM
L_1D81:
	call env_tono_empieza		;1d81   ; env_tono_empieza: Empieza la envolvente de tono del canal (si tiene)
L_1D84:
	bit 0,c		;1d84   ; envolvente de tono en curso?
	call nz,env_tono_paso		;1d86   ; env_tono_paso: Un paso de la envolvente de tono
	bit 4,b		;1d89   ; volumen por mandar?
	jp z,L_1E2F		;1d8b
	res 4,b		;1d8e   ; volumen por mandar: no
	ld a,(01d1dh)		;1d90   ; modo ritmo?
	and 020h		;1d93
	jr z,L_1DA5		;1d95
	ld a,(ix+002h)		;1d97   ; los canales 6-8 son la bateria
	cp 006h		;1d9a
	jr c,L_1DAA		;1d9c
	bit 1,b		;1d9e   ; envolvente del PSG / bateria?
	jr nz,L_1DAA		;1da0
	jp L_1E2F		;1da2
L_1DA5:
	bit 1,b		;1da5   ; envolvente del PSG / bateria?
	jp nz,L_1E2F		;1da7
L_1DAA:
	bit 6,c		;1daa   ; sin nota: volumen 0x15
	ld d,015h		;1dac
	jr nz,L_1DB8		;1dae
	ld a,(ix+00ah)		;1db0   ; octava * 2 + volumen
	add a,a			;1db3
	add a,(ix+008h)		;1db4   ; canal +0x08 volumen
	ld d,a			;1db7
L_1DB8:
	ld a,(01442h)		;1db8   ; + el volumen general
	add a,d			;1dbb
	bit 1,b		;1dbc   ; envolvente del PSG / bateria?
	jr nz,L_1DDC		;1dbe
	add a,(ix+01bh)		;1dc0   ; + la envolvente
	ld d,a			;1dc3
	ld a,033h		;1dc4   ; al reves: 0x33 - volumen (0 suena mas en el OPLL)
	sub d			;1dc6
	cp 010h		;1dc7
	jr c,L_1DCD		;1dc9
	ld a,00fh		;1dcb
L_1DCD:
	or (ix+01ch)		;1dcd   ; con el instrumento
	ld d,a			;1dd0
	ld a,(ix+002h)		;1dd1   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	add a,030h		;1dd4
	ld e,a			;1dd6
	call fm_escribe		;1dd7   ; registro 0x30 + canal: instrumento y volumen
	jr L_1E2F		;1dda
L_1DDC:
	ld d,a			;1ddc   ; bateria: cada instrumento de la bateria (20B6)
	ld e,(ix+01dh)		;1ddd   ; canal +0x1D paso de la env. de volumen (bajo)
	ld hl,020b6h		;1de0
	ld a,(hl)			;1de3
L_1DE4:
	rr e		;1de4   ; este instrumento de la bateria lo toca el canal?
	jr nc,L_1E24		;1de6
	inc hl			;1de8   ; la direccion de su volumen
	push de			;1de9
	ld e,a			;1dea
	ld a,(hl)			;1deb
	inc hl			;1dec
	push hl			;1ded
	ld h,(hl)			;1dee
	ld l,a			;1def
	ld a,(hl)			;1df0   ; + el volumen del canal
	add a,d			;1df1
	ld d,a			;1df2
	ld a,033h		;1df3   ; al reves (0x33 - volumen), hasta 15
	sub d			;1df5
	ld d,a			;1df6
	cp 010h		;1df7
	jr c,L_1DFD		;1df9
	ld d,00fh		;1dfb
L_1DFD:
	pop hl			;1dfd   ; la direccion de su registro
	inc hl			;1dfe
	ld a,(hl)			;1dff
	inc hl			;1e00
	push hl			;1e01
	ld h,(hl)			;1e02
	ld l,a			;1e03
	bit 7,e		;1e04   ; nibble alto o bajo del registro
	jr z,L_1E17		;1e06
	ld a,d			;1e08   ; alto: el volumen arriba
	rlca			;1e09
	rlca			;1e0a
	rlca			;1e0b
	rlca			;1e0c
	ld d,a			;1e0d
	ld a,(hl)			;1e0e
	and 00fh		;1e0f
	or d			;1e11
	ld (hl),a			;1e12
	res 7,e		;1e13
	jr L_1E1C		;1e15
L_1E17:
	ld a,(hl)			;1e17   ; bajo
	and 0f0h		;1e18
	or d			;1e1a
	ld (hl),a			;1e1b
L_1E1C:
	call fm_escribe		;1e1c   ; al OPLL
	pop hl			;1e1f
	inc hl			;1e20
	pop de			;1e21
	jr L_1E2B		;1e22
L_1E24:
	ld a,005h		;1e24   ; el siguiente instrumento de la bateria (5 bytes)
	add a,l			;1e26
	ld l,a			;1e27
	jr nc,L_1E2B		;1e28
	inc h			;1e2a
L_1E2B:
	ld a,(hl)			;1e2b   ; hasta un 0
	or a			;1e2c
	jr nz,L_1DE4		;1e2d
L_1E2F:
	bit 3,b		;1e2f   ; tono o nota por mandar?
	jr nz,L_1E3C		;1e31
	bit 7,b		;1e33   ; nota nueva por mandar?
	jr nz,L_1E3C		;1e35
	bit 6,b		;1e37   ; soltar la nota?
	jp z,L_1F17		;1e39
L_1E3C:
	res 3,b		;1e3c   ; tono por mandar: no
	ld a,(01d1dh)		;1e3e   ; 0x1D1D registro 0x0E del OPLL (ritmo)
	and 020h		;1e41
	jr z,L_1E7D		;1e43
	ld a,(ix+002h)		;1e45   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	cp 006h		;1e48
	jr c,L_1E76		;1e4a
	bit 1,b		;1e4c   ; envolvente del PSG / bateria?
	jr z,L_1E54		;1e4e
	bit 0,b		;1e50   ; ruido?
	jr nz,L_1E8A		;1e52
L_1E54:
	ld a,(ix+002h)		;1e54   ; bateria: su tono fijo (20A4)
	add a,a			;1e57   ; HL = tabla + 2 * A
	add a,0a4h		;1e58
	ld l,a			;1e5a
	adc a,020h		;1e5b
	sub l			;1e5d
	ld h,a			;1e5e
	ld a,(hl)			;1e5f   ; HL = la palabra de (HL)
	inc hl			;1e60
	ld h,(hl)			;1e61
	ld l,a			;1e62
	bit 1,b		;1e63   ; envolvente del PSG / bateria?
	jr nz,L_1E6D		;1e65
	res 7,b		;1e67   ; nota nueva por mandar: no
	res 6,b		;1e69   ; soltar la nota: no
	res 2,b		;1e6b   ; envolvente de volumen en curso: no
L_1E6D:
	ld a,(ix+002h)		;1e6d   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	add a,020h		;1e70
	ld e,a			;1e72
	jp L_1F0B		;1e73
L_1E76:
	bit 1,b		;1e76   ; envolvente del PSG / bateria?
	jr z,L_1E8A		;1e78
	jp L_1F17		;1e7a
L_1E7D:
	bit 1,b		;1e7d   ; envolvente del PSG / bateria?
	jr z,L_1E8A		;1e7f
	res 7,b		;1e81   ; nota nueva por mandar: no
	res 6,b		;1e83   ; soltar la nota: no
	res 2,b		;1e85   ; envolvente de volumen en curso: no
	jp L_1F17		;1e87
L_1E8A:
	bit 6,c		;1e8a   ; la nota
	ld a,03ch		;1e8c
	jr nz,L_1E93		;1e8e
	ld a,(ix+00bh)		;1e90   ; canal +0x0B nota
L_1E93:
	add a,(ix+01ah)		;1e93   ; + el desplazamiento
	jp p,L_1E9E		;1e96
	jp po,L_1EA6		;1e99
	jr L_1EAB		;1e9c
L_1E9E:
	cp 012h		;1e9e
	jr c,L_1EAB		;1ea0
	cp 072h		;1ea2
	jr c,L_1EB0		;1ea4
L_1EA6:
	ld hl,00fe6h		;1ea6   ; la mas grave
	jr L_1EDD		;1ea9
L_1EAB:
	ld hl,000f4h		;1eab   ; la mas aguda
	jr L_1EDD		;1eae
L_1EB0:
	add a,a			;1eb0   ; la tabla de tonos del FM
	add a,0b6h		;1eb1
	ld l,a			;1eb3
	adc a,020h		;1eb4
	sub l			;1eb6
	ld h,a			;1eb7
	ld a,(ix+019h)		;1eb8   ; canal +0x19 desplazamiento del tono (bajo)
	and 0f0h		;1ebb
	or (hl)			;1ebd
	rlca			;1ebe
	rlca			;1ebf
	rlca			;1ec0
	rlca			;1ec1
	ld e,a			;1ec2
	ld d,000h		;1ec3
	inc hl			;1ec5
	ld a,(hl)			;1ec6
	ld hl,0219ah		;1ec7
	add hl,de			;1eca
	add hl,de			;1ecb
	ld e,(hl)			;1ecc   ; DE = la palabra de (HL)
	inc hl			;1ecd
	ld d,(hl)			;1ece
	ex de,hl			;1ecf
	or h			;1ed0
	bit 1,c		;1ed1   ; tabla de notas?
	jr nz,L_1EDC		;1ed3
	bit 6,c		;1ed5   ; sin nota (silencio)?
	jr nz,L_1EDC		;1ed7
	or (ix+01eh)		;1ed9   ; con el bit de ruido... (sostener)
L_1EDC:
	ld h,a			;1edc
L_1EDD:
	ld a,(ix+002h)		;1edd   ; registro 0x20 + canal
	add a,020h		;1ee0
	ld e,a			;1ee2
	bit 1,b		;1ee3   ; envolvente del PSG / bateria?
	jr nz,L_1F0B		;1ee5
	bit 7,b		;1ee7   ; nota nueva: primero apagada y luego encendida
	jr z,L_1EFB		;1ee9
	res 7,b		;1eeb   ; nota nueva por mandar: no
	res 6,b		;1eed   ; soltar la nota: no
	bit 2,b		;1eef   ; envolvente de volumen en curso?
	jr z,L_1EF7		;1ef1
	ld d,h			;1ef3
	call fm_escribe		;1ef4   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
L_1EF7:
	set 2,b		;1ef7   ; envolvente de volumen en curso: si
	jr L_1F09		;1ef9
L_1EFB:
	bit 6,b		;1efb   ; soltar la nota?
	jr z,L_1F05		;1efd
	res 6,b		;1eff   ; soltar la nota: no
	res 2,b		;1f01   ; envolvente de volumen en curso: no
	jr L_1F0B		;1f03
L_1F05:
	bit 2,b		;1f05   ; envolvente de volumen en curso?
	jr z,L_1F0B		;1f07
L_1F09:
	set 4,h		;1f09   ; la nota encendida (bit 4)
L_1F0B:
	ld d,h			;1f0b
	call fm_escribe		;1f0c   ; registro 0x20 + canal: octava, nota encendida y el bit alto del tono
	ld a,e			;1f0f   ; registro 0x10 + canal
	add a,0f0h		;1f10
	ld e,a			;1f12
	ld d,l			;1f13
	call fm_escribe		;1f14   ; registro 0x10 + canal: el tono
L_1F17:
	ld a,(01d1dh)		;1f17   ; modo ritmo?
	and 020h		;1f1a
	ret z			;1f1c
	bit 1,b		;1f1d   ; envolvente del PSG / bateria?
	ret z			;1f1f
	ld l,(ix+01dh)		;1f20   ; los instrumentos de la bateria del canal
	ld e,00eh		;1f23
	bit 7,b		;1f25   ; nota nueva por mandar?
	jr z,L_1F39		;1f27
	res 7,b		;1f29   ; nota nueva por mandar: no
	res 6,b		;1f2b   ; soltar la nota: no
	ld a,(01d1dh)		;1f2d   ; 0x1D1D registro 0x0E del OPLL (ritmo)
	or l			;1f30
	xor l			;1f31
	ld d,a			;1f32
	call fm_escribe		;1f33   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	or l			;1f36
	jr L_1F43		;1f37
L_1F39:
	bit 6,b		;1f39   ; soltar la nota?
	ret z			;1f3b
	res 6,b		;1f3c   ; soltar la nota: no
	ld a,(01d1dh)		;1f3e   ; 0x1D1D registro 0x0E del OPLL (ritmo)
	or l			;1f41
	xor l			;1f42
L_1F43:
	ld d,a			;1f43
	ld (01d1dh),a		;1f44   ; 0x1D1D registro 0x0E del OPLL (ritmo)
	jp fm_escribe		;1f47   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
instrumento_fm:		; El instrumento A del FM: de los de serie (nibble alto) o uno propio de 8 bytes (2879) a los registros 0-7; o la bateria (modo ritmo)
	ld l,a			;1f4a   ; la ficha del instrumento: 2727 + 4 * A
	ld h,000h		;1f4b
	add hl,hl			;1f4d
	add hl,hl			;1f4e
	ld de,02727h		;1f4f
	add hl,de			;1f52
	ld e,(hl)			;1f53   ; DE = la palabra de (HL)
	inc hl			;1f54
	ld d,(hl)			;1f55
	inc hl			;1f56
	ld a,e			;1f57   ; 1: tabla de notas
	dec a			;1f58
	or d			;1f59
	jr nz,L_1F68		;1f5a
	set 1,c		;1f5c   ; tabla de notas: si
	ld a,(hl)			;1f5e
	ld (ix+00fh),a		;1f5f   ; canal +0x0F tabla de notas (bajo)
	inc hl			;1f62
	ld a,(hl)			;1f63
	ld (ix+010h),a		;1f64   ; canal +0x10 tabla de notas (alto)
	ret			;1f67
L_1F68:
	ld (ix+011h),e		;1f68   ; la envolvente de tono
	ld (ix+012h),d		;1f6b   ; canal +0x12 env. de tono (alto)
	ld a,(hl)			;1f6e   ; el instrumento del OPLL (nibble alto) y el volumen
	ld e,a			;1f6f
	and 00fh		;1f70
	ld (ix+01bh),a		;1f72   ; canal +0x1B env. de volumen (bajo)
	xor e			;1f75
	jr nz,L_1F96		;1f76   ; uno de serie
	inc hl			;1f78
	ld a,(hl)			;1f79
	bit 7,a		;1f7a   ; bit 7: bateria
	jr nz,L_1F9C		;1f7c
	ld l,a			;1f7e   ; propio: 8 bytes desde 2879 + 8 * n
	ld h,000h		;1f7f
	add hl,hl			;1f81
	add hl,hl			;1f82
	add hl,hl			;1f83
	ld de,02879h		;1f84
	add hl,de			;1f87
	ld e,000h		;1f88
L_1F8A:
	ld d,(hl)			;1f8a   ; a los registros 0-7 del OPLL
	inc hl			;1f8b
	call fm_escribe		;1f8c   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;1f8f
	ld a,e			;1f90
	cp 008h		;1f91
	jr c,L_1F8A		;1f93
	xor a			;1f95
L_1F96:
	ld (ix+01ch),a		;1f96   ; canal +0x1C env. de volumen (alto)
	jp fm_ritmo_off		;1f99   ; fm_ritmo_off: Sale del modo ritmo
L_1F9C:
	push af			;1f9c   ; bateria
	call fm_ritmo_on		;1f9d   ; fm_ritmo_on: Modo ritmo del OPLL (registro 0x0E = 0x20) con los tonos de la bateria
	pop af			;1fa0
	add a,a			;1fa1   ; HL = tabla + 2 * A
	add a,089h		;1fa2
	ld l,a			;1fa4
	adc a,028h		;1fa5
	sub l			;1fa7
	ld h,a			;1fa8
	ld e,(hl)			;1fa9
	push hl			;1faa
	ld hl,020d0h		;1fab
	ld d,005h		;1fae
L_1FB0:
	rr e		;1fb0
	jr nc,L_1FC3		;1fb2
	push hl			;1fb4
	ld a,(hl)			;1fb5   ; HL = la palabra de (HL)
	inc hl			;1fb6
	ld h,(hl)			;1fb7
	ld l,a			;1fb8
	ld a,(hl)			;1fb9   ; HL = la palabra de (HL)
	inc hl			;1fba
	ld h,(hl)			;1fbb
	ld l,a			;1fbc
	inc hl			;1fbd
	set 3,(hl)		;1fbe
	res 0,(hl)		;1fc0
	pop hl			;1fc2
L_1FC3:
	inc hl			;1fc3   ; el siguiente (2 bytes)
	inc hl			;1fc4
	dec d			;1fc5   ; los 5 de la bateria
	jr nz,L_1FB0		;1fc6
	pop hl			;1fc8
	ld a,(hl)			;1fc9   ; que instrumentos toca este canal
	inc hl			;1fca
	srl b		;1fcb
	rla			;1fcd
	rl b		;1fce
	rra			;1fd0
	ld (ix+01dh),a		;1fd1   ; en la ficha
	ld e,a			;1fd4
	ld a,(hl)			;1fd5   ; sus volumenes (nibbles)
	ld hl,01d1dh		;1fd6   ; 0x1D1D registro 0x0E del OPLL (ritmo)
L_1FD9:
	inc hl			;1fd9   ; el sitio de ese instrumento
	rr e		;1fda
	jr nc,L_1FD9		;1fdc
	ld d,a			;1fde   ; nibble bajo
	and 00fh		;1fdf
	ld (hl),a			;1fe1
	xor d			;1fe2   ; queda el alto?
	ret z			;1fe3
	rrca			;1fe4   ; al nibble bajo
	rrca			;1fe5
	rrca			;1fe6
	rrca			;1fe7
	jr L_1FD9		;1fe8
fm_ritmo_on:		; Modo ritmo del OPLL (registro 0x0E = 0x20) con los tonos de la bateria
	bit 1,b		;1fea   ; ya en modo ritmo?
	jr nz,L_2002		;1fec
	set 1,b		;1fee   ; envolvente del PSG / bateria: si
	ld a,(ix+002h)		;1ff0   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	add a,030h		;1ff3
	ld e,a			;1ff5
	ld d,0ffh		;1ff6   ; el canal callado
	call fm_escribe		;1ff8   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc d			;1ffb
	add a,0f0h		;1ffc
	ld e,a			;1ffe
	call fm_escribe		;1fff   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
L_2002:
	ld a,(01d1dh)		;2002   ; 0x1D1D registro 0x0E del OPLL (ritmo)
	and 020h		;2005
	ret nz			;2007
	ld d,0ffh		;2008   ; los tonos de la bateria
	ld hl,01d1ah		;200a
	ld (hl),d			;200d
	inc hl			;200e
	ld (hl),d			;200f
	inc hl			;2010
	ld (hl),d			;2011
	ld e,036h		;2012   ; registros 0x36-0x38: volumenes
	call fm_escribe		;2014   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;2017
	call fm_escribe		;2018   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;201b
	call fm_escribe		;201c   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc d			;201f
	ld e,026h		;2020   ; registros 0x26-0x28: notas
	call fm_escribe		;2022   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;2025
	call fm_escribe		;2026   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;2029
	call fm_escribe		;202a   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	ld a,020h		;202d   ; registro 0x0E = 0x20: modo ritmo
	ld (01d1dh),a		;202f   ; 0x1D1D registro 0x0E del OPLL (ritmo)
	ld d,a			;2032
	ld e,00eh		;2033
	jp fm_escribe		;2035   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
fm_ritmo_off:		; Sale del modo ritmo
	bit 1,b		;2038   ; envolvente del PSG / bateria?
	jr z,L_204F		;203a
	res 1,b		;203c   ; envolvente del PSG / bateria: no
	ld a,(01d1dh)		;203e   ; se quitan los de este canal
	ld e,(ix+01dh)		;2041   ; canal +0x1D paso de la env. de volumen (bajo)
	or e			;2044
	xor e			;2045
	ld (01d1dh),a		;2046   ; 0x1D1D registro 0x0E del OPLL (ritmo)
	ld d,a			;2049
	ld e,00eh		;204a
	call fm_escribe		;204c   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
L_204F:
	ld a,(ix+002h)		;204f   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	cp 006h		;2052
	ret c			;2054
	ld a,(01d1dh)		;2055   ; los canales 6-8 vuelven a ser normales
	and 020h		;2058
	ret z			;205a
	ld d,0ffh		;205b   ; volumenes al minimo
	ld e,036h		;205d
	call fm_escribe		;205f   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;2062
	call fm_escribe		;2063   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;2066
	call fm_escribe		;2067   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	xor a			;206a   ; registro 0x0E = 0: sin modo ritmo
	ld (01d1dh),a		;206b   ; 0x1D1D registro 0x0E del OPLL (ritmo)
	ld d,a			;206e
	ld e,00eh		;206f
	jp fm_escribe		;2071   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
fm_callar:		; Los 9 canales de FM sin nota (registros 0x20-0x28) y la bateria callada
	ld hl,0166ah		;2074   ; los 9 canales
	ld de,00030h		;2077
L_207A:
	ld c,(hl)			;207a
	inc hl			;207b
	ld b,(hl)			;207c
	inc hl			;207d
	inc bc			;207e
	ld a,(bc)			;207f   ; sin nota ligada
	and 0fbh		;2080
	ld (bc),a			;2082
	dec d			;2083   ; registro 0x30 + canal: volumen minimo
	call fm_escribe		;2084   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc d			;2087
	ld a,e			;2088
	add a,0f0h		;2089   ; 0x20 + canal: nota apagada
	ld e,a			;208b
	call fm_escribe		;208c   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	add a,0f0h		;208f   ; 0x10 + canal: tono 0
	ld e,a			;2091
	call fm_escribe		;2092   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	add a,021h		;2095
	ld e,a			;2097
	cp 039h		;2098
	jr c,L_207A		;209a
	ld hl,01d1ah		;209c   ; la bateria
	xor a			;209f
	ld (hl),a			;20a0
	inc hl			;20a1
	ld (hl),a			;20a2
	inc hl			;20a3
	ld (hl),a			;20a4
	inc hl			;20a5
	ld a,(hl)			;20a6   ; el modo ritmo como estaba, sin instrumentos
	and 020h		;20a7
	ld (hl),a			;20a9
	ld d,a			;20aa
	ld e,00eh		;20ab
	jp fm_escribe		;20ad   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)

; ----------------------------------------------------------------------
; DATOS fm_tablas: Tablas del FM: la bateria (20B6, 20D0), los tonos de las
;   notas (21B6) y las octavas (219A)
;   0x20b0..0x231a  (618 bytes)
DATA_fm_tablas:
	defb 020h,005h,050h,005h,0c0h,001h,0b7h,01eh,01dh,01bh,01dh,038h,01fh,01dh,01ch,01dh	; 20b0   .P........8....
	defb 0b8h,020h,01dh,01ch,01dh,037h,021h,01dh,01bh,01dh,036h,022h,01dh,01ah,01dh,000h	; 20c0  . ...7!...6"....
	defb 078h,016h,07ah,016h,07ah,016h,078h,016h,076h,016h,000h,000h,001h,000h,002h,000h	; 20d0  x.z.z.x.v.......
	defb 003h,000h,004h,000h,005h,000h,006h,000h,007h,000h,008h,000h,009h,000h,00ah,000h	; 20e0  ................
	defb 00bh,000h,000h,002h,001h,002h,002h,002h,003h,002h,004h,002h,005h,002h,006h,002h	; 20f0  ................
	defb 007h,002h,008h,002h,009h,002h,00ah,002h,00bh,002h,000h,004h,001h,004h,002h,004h	; 2100  ................
	defb 003h,004h,004h,004h,005h,004h,006h,004h,007h,004h,008h,004h,009h,004h,00ah,004h	; 2110  ................
	defb 00bh,004h,000h,006h,001h,006h,002h,006h,003h,006h,004h,006h,005h,006h,006h,006h	; 2120  ................
	defb 007h,006h,008h,006h,009h,006h,00ah,006h,00bh,006h,000h,008h,001h,008h,002h,008h	; 2130  ................
	defb 003h,008h,004h,008h,005h,008h,006h,008h,007h,008h,008h,008h,009h,008h,00ah,008h	; 2140  ................
	defb 00bh,008h,000h,00ah,001h,00ah,002h,00ah,003h,00ah,004h,00ah,005h,00ah,006h,00ah	; 2150  ................
	defb 007h,00ah,008h,00ah,009h,00ah,00ah,00ah,00bh,00ah,000h,00ch,001h,00ch,002h,00ch	; 2160  ................
	defb 003h,00ch,004h,00ch,005h,00ch,006h,00ch,007h,00ch,008h,00ch,009h,00ch,00ah,00ch	; 2170  ................
	defb 00bh,00ch,000h,00eh,001h,00eh,002h,00eh,003h,00eh,004h,00eh,005h,00eh,006h,00eh	; 2180  ................
	defb 007h,00eh,008h,00eh,009h,00eh,00ah,00eh,00bh,00eh,0f4h,000h,0f5h,000h,0f6h,000h	; 2190  ................
	defb 0f7h,000h,0f7h,000h,0f8h,000h,0f9h,000h,0fah,000h,0fbh,000h,0fch,000h,0fdh,000h	; 21a0  ................
	defb 0feh,000h,0ffh,000h,000h,001h,001h,001h,001h,001h,002h,001h,003h,001h,004h,001h	; 21b0  ................
	defb 005h,001h,006h,001h,007h,001h,008h,001h,009h,001h,00ah,001h,00bh,001h,00ch,001h	; 21c0  ................
	defb 00dh,001h,00eh,001h,00fh,001h,010h,001h,011h,001h,012h,001h,013h,001h,014h,001h	; 21d0  ................
	defb 015h,001h,016h,001h,017h,001h,018h,001h,019h,001h,01ah,001h,01bh,001h,01ch,001h	; 21e0  ................
	defb 01dh,001h,01eh,001h,01fh,001h,020h,001h,021h,001h,022h,001h,023h,001h,024h,001h	; 21f0  ...... .!.".#.$.
	defb 025h,001h,026h,001h,027h,001h,028h,001h,029h,001h,02bh,001h,02ch,001h,02dh,001h	; 2200  %.&.'.(.).+.,.-.
	defb 02eh,001h,02fh,001h,030h,001h,031h,001h,032h,001h,033h,001h,034h,001h,035h,001h	; 2210  ../.0.1.2.3.4.5.
	defb 037h,001h,038h,001h,039h,001h,03ah,001h,03bh,001h,03ch,001h,03dh,001h,03fh,001h	; 2220  7.8.9.:...<.=.?.
	defb 040h,001h,041h,001h,042h,001h,043h,001h,044h,001h,046h,001h,047h,001h,048h,001h	; 2230  @.A.B.C.D.F.G.H.
	defb 049h,001h,04ah,001h,04bh,001h,04dh,001h,04eh,001h,04fh,001h,050h,001h,051h,001h	; 2240  I.J.K.M.N.O.P.Q.
	defb 053h,001h,054h,001h,055h,001h,056h,001h,058h,001h,059h,001h,05ah,001h,05bh,001h	; 2250  S.T.U.V.X.Y.Z.[.
	defb 05dh,001h,05eh,001h,05fh,001h,060h,001h,062h,001h,063h,001h,064h,001h,066h,001h	; 2260  ].^._.`.b.c.d.f.
	defb 067h,001h,068h,001h,069h,001h,06bh,001h,06ch,001h,06dh,001h,06fh,001h,070h,001h	; 2270  g.h.i.k.l.m.o.p.
	defb 071h,001h,073h,001h,074h,001h,075h,001h,077h,001h,078h,001h,079h,001h,07bh,001h	; 2280  q.s.t.u.w.x.y.{.
	defb 07ch,001h,07eh,001h,07fh,001h,080h,001h,082h,001h,083h,001h,085h,001h,086h,001h	; 2290  |.~.............
	defb 087h,001h,089h,001h,08ah,001h,08ch,001h,08dh,001h,08eh,001h,090h,001h,091h,001h	; 22a0  ................
	defb 093h,001h,094h,001h,096h,001h,097h,001h,099h,001h,09ah,001h,09ch,001h,09dh,001h	; 22b0  ................
	defb 09fh,001h,0a0h,001h,0a2h,001h,0a3h,001h,0a5h,001h,0a6h,001h,0a8h,001h,0a9h,001h	; 22c0  ................
	defb 0abh,001h,0ach,001h,0aeh,001h,0afh,001h,0b1h,001h,0b3h,001h,0b4h,001h,0b6h,001h	; 22d0  ................
	defb 0b7h,001h,0b9h,001h,0bah,001h,0bch,001h,0beh,001h,0bfh,001h,0c1h,001h,0c2h,001h	; 22e0  ................
	defb 0c4h,001h,0c6h,001h,0c7h,001h,0c9h,001h,0cbh,001h,0cch,001h,0ceh,001h,0d0h,001h	; 22f0  ................
	defb 0d1h,001h,0d3h,001h,0d5h,001h,0d6h,001h,0d8h,001h,0dah,001h,0dch,001h,0ddh,001h	; 2300  ................
	defb 0dfh,001h,0e1h,001h,0e2h,001h,0e4h,001h,0e6h,001h	; 2310  ..........

; ======================================================================
; CODIGO 0x231a..0x244b  (305 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Envolventes =====
; ----------------------------------------------------------------------
env_cero:		; Envolvente de tono del canal a cero
	res 3,c		;231a   ; sin envolvente de tono
	res 0,c		;231c   ; envolvente de tono en curso: no
	xor a			;231e   ; sus valores a 0
	ld (ix+011h),a		;231f   ; canal +0x11 env. de tono (bajo)
	ld (ix+012h),a		;2322   ; canal +0x12 env. de tono (alto)
	ld (ix+019h),a		;2325   ; canal +0x19 desplazamiento del tono (bajo)
	ld (ix+01ah),a		;2328   ; canal +0x1A desplazamiento del tono (alto)
	ret			;232b
env_tono_empieza:		; Empieza la envolvente de tono del canal (si tiene)
	bit 3,c		;232c   ; ya puesta a mano (F9)?
	ret nz			;232e
	ld e,(ix+011h)		;232f   ; la del instrumento
	ld d,(ix+012h)		;2332   ; canal +0x12 env. de tono (alto)
	ld a,e			;2335
	or d			;2336
	jr nz,L_2346		;2337
	xor a			;2339   ; sin envolvente: desplazamiento 0
	ld (ix+019h),a		;233a   ; canal +0x19 desplazamiento del tono (bajo)
	ld (ix+01ah),a		;233d   ; canal +0x1A desplazamiento del tono (alto)
	bit 0,c		;2340   ; envolvente de tono en curso?
	jp nz,env_fin		;2342   ; env_fin: Fin de la envolvente
	ret			;2345
L_2346:
	set 0,c		;2346   ; en curso
	ld (ix+013h),e		;2348   ; desde el principio
	ld (ix+014h),d		;234b   ; canal +0x14 paso de la env. de tono (alto)
L_234E:
	set 3,b		;234e   ; tono por mandar
	xor a			;2350   ; todo a 0
	ld (ix+017h),a		;2351   ; canal +0x17 salto del tono (bajo)
	ld (ix+018h),a		;2354   ; canal +0x18 salto del tono (alto)
	ld (ix+019h),a		;2357   ; canal +0x19 desplazamiento del tono (bajo)
	ld (ix+01ah),a		;235a   ; canal +0x1A desplazamiento del tono (alto)
	ld (ix+016h),a		;235d   ; canal +0x16 repeticiones de la env. de tono
	inc a			;2360   ; la cuenta a 1: el primer paso ya
	ld (ix+015h),a		;2361   ; canal +0x15 cuenta de la env. de tono
	ret			;2364
env_fin:		; Fin de la envolvente: quita la nota si hace falta
	res 0,c		;2365   ; no esta en curso
	bit 6,c		;2367   ; sin nota?
	ret z			;2369
	jp nota_fuera		;236a   ; nota_fuera: Quita la nota del canal (bandera 6 de C) y la marca para repintar
env_tono_pon:		; Pone la envolvente de tono DE (orden F9)
	ld a,e			;236d   ; DE = 0?
	or d			;236e
	jr z,env_tono_quita		;236f
	set 3,c		;2371   ; puesta a mano
	res 0,c		;2373   ; envolvente de tono en curso: no
	ld (ix+013h),e		;2375   ; canal +0x13 paso de la env. de tono (bajo)
	ld (ix+014h),d		;2378   ; canal +0x14 paso de la env. de tono (alto)
	jr L_234E		;237b
env_tono_quita:		; Sin envolvente de tono
	res 3,c		;237d   ; quitada
	set 3,b		;237f   ; tono por mandar: si
	xor a			;2381   ; sin desplazamiento
	ld (ix+019h),a		;2382   ; canal +0x19 desplazamiento del tono (bajo)
	ld (ix+01ah),a		;2385   ; canal +0x1A desplazamiento del tono (alto)
	ret			;2388
env_tono_paso:		; Un paso de la envolvente de tono: suma el desplazamiento y lee la tabla (E0-EF valor, FC efecto, FD repetir, FE saltar, FF fin)
	ld e,(ix+019h)		;2389   ; el desplazamiento
	ld d,(ix+01ah)		;238c   ; canal +0x1A desplazamiento del tono (alto)
	ld l,(ix+017h)		;238f   ; + el salto
	ld h,(ix+018h)		;2392   ; canal +0x18 salto del tono (alto)
	or a			;2395
	adc hl,de		;2396
	jp po,L_23A3		;2398   ; con tope
	ld hl,08000h		;239b
	jr c,L_23A3		;239e
	ld hl,07fffh		;23a0
L_23A3:
	ld a,l			;23a3   ; cambia lo bastante para mandarlo?
	xor e			;23a4
	and 0f0h		;23a5
	jr nz,L_23AD		;23a7
	ld a,h			;23a9
	xor d			;23aa
	jr z,L_23AF		;23ab
L_23AD:
	set 3,b		;23ad   ; tono por mandar: si
L_23AF:
	ld (ix+019h),l		;23af   ; el desplazamiento nuevo
	ld (ix+01ah),h		;23b2   ; canal +0x1A desplazamiento del tono (alto)
	dec (ix+015h)		;23b5   ; la cuenta del paso
	ret nz			;23b8
	ld l,(ix+013h)		;23b9   ; un paso nuevo
	ld h,(ix+014h)		;23bc   ; canal +0x14 paso de la env. de tono (alto)
L_23BF:
	ld a,(hl)			;23bf   ; el byte de la envolvente
	inc hl			;23c0
	cp 0f0h		;23c1
	jr nc,L_2401		;23c3
	cp 0e0h		;23c5   ; 0xE0-0xEF: desplazamiento fijo
	jr c,L_23DB		;23c7
	sub 0e0h		;23c9
	rlca			;23cb
	rlca			;23cc
	rlca			;23cd
	rlca			;23ce
	ld (ix+019h),a		;23cf   ; canal +0x19 desplazamiento del tono (bajo)
	ld a,(hl)			;23d2
	inc hl			;23d3
	ld (ix+01ah),a		;23d4   ; canal +0x1A desplazamiento del tono (alto)
	set 3,b		;23d7   ; tono por mandar: si
	jr L_23BF		;23d9
L_23DB:
	or a			;23db   ; 0: espera larga
	jr nz,L_23E6		;23dc
	ld a,0dfh		;23de
	ld (ix+015h),a		;23e0   ; canal +0x15 cuenta de la env. de tono
	jp L_2444		;23e3
L_23E6:
	ld (ix+015h),a		;23e6   ; la cuenta y el salto
	ld a,(hl)			;23e9
	inc hl			;23ea
	push hl			;23eb
	ld e,a			;23ec   ; DE = A con su signo
	rla			;23ed
	sbc a,a			;23ee
	ld d,a			;23ef
	ld hl,024c9h		;23f0
	add hl,de			;23f3
	ld a,(hl)			;23f4
	ld (ix+017h),a		;23f5   ; canal +0x17 salto del tono (bajo)
	inc hl			;23f8
	ld a,(hl)			;23f9
	ld (ix+018h),a		;23fa   ; canal +0x18 salto del tono (alto)
	pop hl			;23fd
	jp L_2444		;23fe
L_2401:
	cp 0fch		;2401   ; 0xFC: un efecto
	jr nz,L_2412		;2403
	push bc			;2405
	ld a,(hl)			;2406
	inc hl			;2407
	ld c,(hl)			;2408
	inc hl			;2409
	push hl			;240a
	call efecto		;240b   ; efecto: Pone el efecto
	pop hl			;240e
	pop bc			;240f
	jr L_23BF		;2410
L_2412:
	cp 0fdh		;2412   ; 0xFD: repetir n veces
	jr nz,L_2432		;2414
	ld a,(hl)			;2416
	inc hl			;2417
	cp (ix+016h)		;2418   ; canal +0x16 repeticiones de la env. de tono
	jr c,L_242A		;241b
	inc (ix+016h)		;241d   ; canal +0x16 repeticiones de la env. de tono
L_2420:
	ld a,(hl)			;2420   ; salto relativo
	inc hl			;2421
	ld e,a			;2422   ; DE = A con su signo
	rla			;2423
	sbc a,a			;2424
	ld d,a			;2425
	add hl,de			;2426
	jp L_23BF		;2427
L_242A:
	inc hl			;242a   ; ya: sigue
	ld (ix+016h),000h		;242b   ; canal +0x16 repeticiones de la env. de tono
	jp L_23BF		;242f
L_2432:
	cp 0feh		;2432   ; 0xFE: saltar
	jr z,L_2420		;2434
	cp 0ffh		;2436   ; 0xFF: fin
	jp nz,L_23BF		;2438
	call env_fin		;243b   ; env_fin: Fin de la envolvente
	bit 3,c		;243e   ; envolvente de tono puesta?
	ret z			;2440
	jp env_tono_quita		;2441   ; env_tono_quita: Sin envolvente de tono
L_2444:
	ld (ix+013h),l		;2444   ; por donde va
	ld (ix+014h),h		;2447   ; canal +0x14 paso de la env. de tono (alto)
	ret			;244a

; ----------------------------------------------------------------------
; DATOS env_tablas: Tablas de las envolventes (24C9: los pasos)
;   0x244b..0x2549  (254 bytes)
DATA_env_tablas:
	defb 0a2h,0ebh,0d3h,0f5h,039h,0f9h,0ech,0fah,0f2h,0fbh,0a1h,0fch,01eh,0fdh,07dh,0fdh	; 244b  ....9.........}.
	defb 0c6h,0fdh,001h,0feh,031h,0feh,05ah,0feh,07dh,0feh,09ah,0feh,0b4h,0feh,0cbh,0feh	; 245b  ....1.Z.}.......
	defb 0dfh,0feh,0f1h,0feh,002h,0ffh,011h,0ffh,01eh,0ffh,02ah,0ffh,036h,0ffh,040h,0ffh	; 246b  ..........*.6.@.
	defb 04ah,0ffh,053h,0ffh,05ch,0ffh,064h,0ffh,06ch,0ffh,073h,0ffh,07ah,0ffh,080h,0ffh	; 247b  J.S.\.d.l.s.z...
	defb 086h,0ffh,08ch,0ffh,092h,0ffh,097h,0ffh,09ch,0ffh,0a1h,0ffh,0a6h,0ffh,0aah,0ffh	; 248b  ................
	defb 0afh,0ffh,0b3h,0ffh,0b7h,0ffh,0bch,0ffh,0c0h,0ffh,0c3h,0ffh,0c7h,0ffh,0cbh,0ffh	; 249b  ................
	defb 0cfh,0ffh,0d2h,0ffh,0d6h,0ffh,0d9h,0ffh,0ddh,0ffh,0e0h,0ffh,0e3h,0ffh,0e7h,0ffh	; 24ab  ................
	defb 0eah,0ffh,0edh,0ffh,0f0h,0ffh,0f3h,0ffh,0f7h,0ffh,0fah,0ffh,0fdh,0ffh,000h,000h	; 24bb  ................
	defb 003h,000h,006h,000h,009h,000h,00dh,000h,010h,000h,013h,000h,016h,000h,019h,000h	; 24cb  ................
	defb 01dh,000h,020h,000h,023h,000h,027h,000h,02ah,000h,02eh,000h,031h,000h,035h,000h	; 24db  .. .#.'.*...1.5.
	defb 039h,000h,03dh,000h,040h,000h,044h,000h,049h,000h,04dh,000h,051h,000h,056h,000h	; 24eb  9.=.@.D.I.M.Q.V.
	defb 05ah,000h,05fh,000h,064h,000h,069h,000h,06eh,000h,074h,000h,07ah,000h,080h,000h	; 24fb  Z._.d.i.n.t.z...
	defb 086h,000h,08dh,000h,094h,000h,09ch,000h,0a4h,000h,0adh,000h,0b6h,000h,0c0h,000h	; 250b  ................
	defb 0cah,000h,0d6h,000h,0e2h,000h,0efh,000h,0feh,000h,00fh,001h,021h,001h,035h,001h	; 251b  ............!.5.
	defb 04ch,001h,066h,001h,083h,001h,0a6h,001h,0cfh,001h,0ffh,001h,03ah,002h,083h,002h	; 252b  L.f.........:...
	defb 0e2h,002h,05fh,003h,00eh,004h,014h,005h,0c7h,006h,02dh,00ah,05eh,014h	; 253b  .._.......-.^.

; ======================================================================
; CODIGO 0x2549..0x2727  (478 bytes)
; ======================================================================


env_vol_cero:		; Envolvente de volumen del canal a cero
	res 2,b		;2549   ; sin envolvente de volumen
	xor a			;254b
	ld (ix+01bh),a		;254c   ; canal +0x1B env. de volumen (bajo)
	ld (ix+01ch),a		;254f   ; canal +0x1C env. de volumen (alto)
	ld (ix+023h),a		;2552   ; canal +0x23 volumen fino
	ld (ix+024h),a		;2555   ; canal +0x24 volumen de la envolvente
	ret			;2558
env_vol_empieza:		; Empieza la envolvente de volumen
	bit 0,b		;2559   ; con ruido? se quita
	call nz,psg_ruido_off		;255b   ; psg_ruido_off: El canal sin ruido (registro 7)
	ld e,(ix+01bh)		;255e   ; la del instrumento
	ld d,(ix+01ch)		;2561   ; canal +0x1C env. de volumen (alto)
	ld a,e			;2564
	or d			;2565
	jr z,env_vol_quita		;2566
	set 2,b		;2568   ; en curso y volumen por mandar
	set 4,b		;256a   ; volumen por mandar: si
	ld (ix+01dh),e		;256c   ; desde el principio
	ld (ix+01eh),d		;256f   ; canal +0x1E paso de la env. de volumen (alto)
	xor a			;2572
	ld (ix+021h),a		;2573   ; canal +0x21 salto del volumen (bajo)
	ld (ix+022h),a		;2576   ; canal +0x22 salto del volumen (alto)
	ld (ix+023h),080h		;2579   ; volumen fino 0x80
	ld (ix+024h),a		;257d   ; canal +0x24 volumen de la envolvente
	ld (ix+020h),a		;2580   ; canal +0x20 repeticiones de la env. de volumen
	inc a			;2583   ; la cuenta a 1
	ld (ix+01fh),a		;2584   ; canal +0x1F cuenta de la env. de volumen
	ret			;2587
env_vol_suelta:		; La nota soltada: la parte final de la envolvente de volumen
	bit 0,b		;2588   ; con ruido? se quita
	call nz,psg_ruido_off		;258a   ; psg_ruido_off: El canal sin ruido (registro 7)
	ld a,(ix+024h)		;258d   ; tiene parte de soltar?
	or a			;2590
	jr z,env_vol_quita		;2591
	set 2,b		;2593   ; envolvente de volumen en curso: si
	xor a			;2595
	ld (ix+01dh),a		;2596   ; sin pasos
	ld (ix+01eh),a		;2599   ; canal +0x1E paso de la env. de volumen (alto)
	ld a,(ix+025h)		;259c   ; el salto al soltar
	ld (ix+021h),a		;259f   ; canal +0x21 salto del volumen (bajo)
	ld a,(ix+026h)		;25a2   ; canal +0x26 salto de volumen al soltar (alto)
	ld (ix+022h),a		;25a5   ; canal +0x22 salto del volumen (alto)
	ret			;25a8
env_vol_quita:		; Sin envolvente de volumen
	res 2,b		;25a9   ; sin envolvente
	xor a			;25ab
	ld (ix+023h),a		;25ac   ; canal +0x23 volumen fino
	ld (ix+024h),a		;25af   ; canal +0x24 volumen de la envolvente
	ret			;25b2
env_vol_paso:		; Un paso de la envolvente de volumen (y de la de ruido: registro 6): F0 ruido, F1 sin ruido, F2 envolvente del PSG (registros 11-13), FD repetir, FE saltar, FF fin
	bit 1,b		;25b3   ; con envolvente del PSG: no
	jr nz,L_25F5		;25b5
	ld a,(ix+021h)		;25b7   ; el volumen fino + el salto
	add a,(ix+023h)		;25ba   ; canal +0x23 volumen fino
	ld e,a			;25bd
	ld a,(ix+022h)		;25be   ; canal +0x22 salto del volumen (alto)
	jr c,L_25C8		;25c1
	or a			;25c3
	jr z,L_25E3		;25c4
	jr L_25CC		;25c6
L_25C8:
	cp 0ffh		;25c8
	jr z,L_25E3		;25ca
L_25CC:
	adc a,(ix+024h)		;25cc   ; el volumen + el salto, de 0 a 15
	set 4,b		;25cf   ; volumen por mandar: si
	jp p,L_25D8		;25d1
	xor a			;25d4
	ld e,a			;25d5
	jr L_25E0		;25d6
L_25D8:
	cp 010h		;25d8
	jr c,L_25E0		;25da
	ld e,0ffh		;25dc
	ld a,00fh		;25de
L_25E0:
	ld (ix+024h),a		;25e0   ; el volumen de la envolvente
L_25E3:
	ld (ix+023h),e		;25e3   ; canal +0x23 volumen fino
	ld d,a			;25e6
	ld a,(ix+01dh)		;25e7   ; quedan pasos?
	or (ix+01eh)		;25ea   ; canal +0x1E paso de la env. de volumen (alto)
	jr nz,L_25F5		;25ed
	ld a,d			;25ef
	or a			;25f0
	ret nz			;25f1
	res 2,b		;25f2   ; envolvente de volumen en curso: no
	ret			;25f4
L_25F5:
	bit 0,b		;25f5   ; con ruido?
	jr z,L_2624		;25f7
	ld a,(ix+027h)		;25f9   ; el ruido + su salto
	add a,(ix+029h)		;25fc   ; canal +0x29 salto del ruido (bajo)
	ld (ix+027h),a		;25ff   ; canal +0x27 ruido (bajo)
	ld a,(ix+028h)		;2602   ; canal +0x28 ruido (registro 6)
	adc a,(ix+02ah)		;2605   ; canal +0x2A salto del ruido (alto)
	cp 020h		;2608   ; de 0 a 0x1F
	jr c,L_261B		;260a
	rla			;260c
	jr c,L_2617		;260d
	ld (ix+027h),0ffh		;260f   ; canal +0x27 ruido (bajo)
	ld a,01fh		;2613
	jr L_261B		;2615
L_2617:
	xor a			;2617
	ld (ix+027h),a		;2618   ; canal +0x27 ruido (bajo)
L_261B:
	ld (ix+028h),a		;261b   ; canal +0x28 ruido (registro 6)
	ld d,a			;261e   ; registro 6: el ruido
	ld e,006h		;261f
	call psg_escribe		;2621   ; psg_escribe: Registro E del PSG = D (WRTPSG)
L_2624:
	ld l,(ix+01dh)		;2624   ; hay pasos?
	ld h,(ix+01eh)		;2627   ; canal +0x1E paso de la env. de volumen (alto)
	ld a,l			;262a   ; HL = 0?
	or h			;262b
	ret z			;262c
	dec (ix+01fh)		;262d   ; la cuenta del paso
	ret nz			;2630
L_2631:
	ld a,(hl)			;2631   ; el byte de la envolvente
	inc hl			;2632
	cp 0f0h		;2633
	jr nc,L_2670		;2635
	cp 0e0h		;2637   ; 0xE0-0xEF: volumen fijo
	jr c,L_2648		;2639
	sub 0e0h		;263b
	ld (ix+023h),080h		;263d   ; canal +0x23 volumen fino
	ld (ix+024h),a		;2641   ; canal +0x24 volumen de la envolvente
	set 4,b		;2644   ; volumen por mandar: si
	jr L_2631		;2646
L_2648:
	or a			;2648   ; 0: espera larga
	jr nz,L_2653		;2649
	ld a,0dfh		;264b
	ld (ix+01fh),a		;264d   ; canal +0x1F cuenta de la env. de volumen
	jp env_vol_guarda		;2650   ; env_vol_guarda: Guarda por donde va la envolvente de volumen
L_2653:
	ld (ix+01fh),a		;2653   ; la cuenta y el salto
	ld a,(hl)			;2656
	inc hl			;2657
	push hl			;2658
	ld e,a			;2659   ; DE = A con su signo
	rla			;265a
	sbc a,a			;265b
	ld d,a			;265c
	ld hl,024c9h		;265d
	add hl,de			;2660
	ld a,(hl)			;2661
	ld (ix+021h),a		;2662   ; canal +0x21 salto del volumen (bajo)
	inc hl			;2665
	ld a,(hl)			;2666
	ld (ix+022h),a		;2667   ; canal +0x22 salto del volumen (alto)
	pop hl			;266a
	res 1,b		;266b   ; envolvente del PSG / bateria: no
	jp env_vol_guarda		;266d   ; env_vol_guarda: Guarda por donde va la envolvente de volumen
L_2670:
	cp 0f0h		;2670   ; 0xF0: ruido con su salto
	jr nz,L_2699		;2672
	ld d,(hl)			;2674
	inc hl			;2675
	ld (ix+027h),080h		;2676   ; canal +0x27 ruido (bajo)
	ld (ix+028h),d		;267a   ; canal +0x28 ruido (registro 6)
	ld e,006h		;267d
	call psg_escribe		;267f   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	ld a,(hl)			;2682
	and 0f8h		;2683
	ld (ix+029h),a		;2685   ; canal +0x29 salto del ruido (bajo)
	xor (hl)			;2688
	bit 2,a		;2689
	jr z,L_268F		;268b
	or 0f8h		;268d
L_268F:
	ld (ix+02ah),a		;268f   ; canal +0x2A salto del ruido (alto)
	inc hl			;2692
	call psg_ruido_on		;2693   ; psg_ruido_on: El canal con ruido (registro 7)
	jp L_2631		;2696
L_2699:
	cp 0f1h		;2699   ; 0xF1: sin ruido
	jr nz,L_26A3		;269b
	call psg_ruido_off		;269d   ; psg_ruido_off: El canal sin ruido (registro 7)
	jp L_2631		;26a0
L_26A3:
	cp 0f2h		;26a3   ; 0xF2: la envolvente del PSG
	jr nz,L_26EA		;26a5
	ld a,(hl)			;26a7
	inc hl			;26a8
	ld (ix+01fh),a		;26a9   ; canal +0x1F cuenta de la env. de volumen
	ld a,(hl)			;26ac
	inc hl			;26ad
	or a			;26ae
	jp p,L_26B9		;26af
	ld d,a			;26b2
	and 00fh		;26b3
	ld (0191eh),a		;26b5   ; 0x191E forma de la envolvente del PSG
	ld a,d			;26b8
L_26B9:
	and 040h		;26b9
	jr z,L_26CA		;26bb
	ld e,00bh		;26bd   ; registros 11 y 12: el periodo
	ld d,(hl)			;26bf
	inc hl			;26c0
	call psg_escribe		;26c1   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	inc e			;26c4
	ld d,(hl)			;26c5
	inc hl			;26c6
	call psg_escribe		;26c7   ; psg_escribe: Registro E del PSG = D (WRTPSG)
L_26CA:
	ld a,(ix+002h)		;26ca   ; el volumen del canal a 16: con envolvente
	add a,0ffh		;26cd
	ld e,a			;26cf
	ld d,010h		;26d0
	call psg_escribe		;26d2   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	ld e,00dh		;26d5   ; registro 13: la forma
	ld a,(0191eh)		;26d7   ; 0x191E forma de la envolvente del PSG
	ld d,a			;26da
	call psg_escribe		;26db   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	xor a			;26de
	ld (ix+021h),a		;26df   ; canal +0x21 salto del volumen (bajo)
	ld (ix+022h),a		;26e2   ; canal +0x22 salto del volumen (alto)
	set 1,b		;26e5   ; envolvente del PSG / bateria: si
	jp env_vol_guarda		;26e7   ; env_vol_guarda: Guarda por donde va la envolvente de volumen
L_26EA:
	cp 0fdh		;26ea   ; 0xFD: repetir
	jr nz,L_270A		;26ec
	ld a,(hl)			;26ee
	inc hl			;26ef
	cp (ix+020h)		;26f0   ; canal +0x20 repeticiones de la env. de volumen
	jr c,L_2702		;26f3
	inc (ix+020h)		;26f5   ; canal +0x20 repeticiones de la env. de volumen
L_26F8:
	ld a,(hl)			;26f8   ; salto relativo
	inc hl			;26f9
	ld e,a			;26fa   ; DE = A con su signo
	rla			;26fb
	sbc a,a			;26fc
	ld d,a			;26fd
	add hl,de			;26fe
	jp L_2631		;26ff
L_2702:
	inc hl			;2702
	ld (ix+020h),000h		;2703   ; canal +0x20 repeticiones de la env. de volumen
	jp L_2631		;2707
L_270A:
	cp 0feh		;270a   ; 0xFE: saltar
	jr z,L_26F8		;270c
	cp 0ffh		;270e   ; 0xFF: fin
	jp nz,L_2631		;2710
	res 2,b		;2713   ; envolvente de volumen en curso: no
	ld a,(ix+024h)		;2715   ; se queda en su volumen
	or a			;2718
	ret nz			;2719
	bit 0,b		;271a   ; ruido?
	call nz,psg_ruido_off		;271c   ; psg_ruido_off: El canal sin ruido (registro 7)
	ret			;271f
env_vol_guarda:		; Guarda por donde va la envolvente de volumen
	ld (ix+01dh),l		;2720   ; por donde va
	ld (ix+01eh),h		;2723   ; canal +0x1E paso de la env. de volumen (alto)
	ret			;2726

; ----------------------------------------------------------------------
; DATOS instrumentos: Los instrumentos (2727, 4 bytes cada uno: envolventes de
;   tono y de volumen), los de FM propios (2879, 8 bytes para los registros
;   0-7 del OPLL), los efectos (27FB en adelante) y sus datos
;   0x2727..0x2b20  (1017 bytes)
DATA_instrumentos:
	defb 001h,000h,00dh,028h,001h,000h,00dh,028h,001h,000h,046h,028h,000h,000h,07fh,000h	; 2727  ...(...(..F(....
	defb 000h,000h,01fh,000h,000h,000h,02fh,000h,000h,000h,03fh,000h,000h,000h,04fh,000h	; 2737  ....../...?...O.
	defb 000h,000h,05fh,000h,000h,000h,06fh,000h,000h,000h,07fh,000h,000h,000h,08fh,000h	; 2747  .._...o.........
	defb 000h,000h,09fh,000h,000h,000h,0afh,000h,000h,000h,0bfh,000h,000h,000h,0cfh,000h	; 2757  ................
	defb 000h,000h,0dfh,000h,000h,000h,0efh,000h,000h,000h,0ffh,000h,000h,000h,00fh,000h	; 2767  ................
	defb 000h,000h,00fh,001h,000h,000h,000h,080h,000h,000h,000h,081h,000h,000h,000h,082h	; 2777  ................
	defb 000h,000h,000h,083h,000h,000h,000h,084h,0b0h,028h,0bfh,000h,0cfh,028h,0ffh,000h	; 2787  .........(...(..
	defb 0bch,028h,000h,083h,0cch,028h,000h,084h,0d2h,028h,000h,088h,000h,000h,000h,085h	; 2797  .(...(...(......
	defb 000h,000h,000h,086h,000h,000h,0a9h,029h,0d5h,028h,0b3h,029h,000h,000h,0bfh,029h	; 27a7  .......).(.)...)
	defb 000h,000h,0c6h,029h,052h,029h,095h,029h,05bh,029h,0a1h,029h,044h,029h,084h,029h	; 27b7  ...)R).)[).)D).)
	defb 04bh,029h,08dh,029h,008h,029h,0d8h,029h,019h,029h,036h,02ah,027h,029h,019h,02ah	; 27c7  K).).).).)6*').*
	defb 022h,029h,0f9h,029h,000h,000h,0cdh,029h,062h,029h,0b3h,029h,0dfh,02ah,047h,02ah	; 27d7  ").)...)b).).*G*
	defb 083h,02ah,05bh,02ah,09ch,02ah,06fh,02ah,0b5h,02ah,0ceh,02ah,000h,000h,000h,000h	; 27e7  .*[*.*o*.*.*....
	defb 000h,000h,000h,000h,02ch,00bh,029h,00bh,02ah,00bh,02fh,00bh,030h,00bh,031h,00bh	; 27f7  ....,.).*./.0.1.
	defb 032h,00bh,02bh,00bh,01ah,000h,023h,000h,019h,000h,019h,000h,017h,000h,017h,000h	; 2807  2.+...#.........
	defb 017h,000h,017h,000h,017h,000h,017h,000h,017h,000h,019h,000h,019h,000h,017h,000h	; 2817  ................
	defb 017h,000h,017h,000h,018h,000h,017h,000h,017h,000h,018h,000h,017h,000h,017h,000h	; 2827  ................
	defb 017h,000h,017h,000h,015h,000h,017h,000h,015h,000h,016h,000h,017h,000h,016h,023h	; 2837  ...............#
	defb 023h,026h,023h,026h,000h,027h,023h,025h,000h,027h,000h,027h,000h,027h,000h,027h	; 2847  #&#&.'#%.'.'.'.'
	defb 000h,027h,023h,026h,023h,026h,000h,027h,000h,027h,000h,027h,035h,025h,000h,027h	; 2857  .'#&#&.'.'.'5%.'
	defb 000h,027h,035h,025h,000h,027h,035h,025h,000h,027h,000h,027h,050h,028h,000h,027h	; 2867  .'5%.'5%.'.'P(.'
	defb 050h,028h,001h,001h,03fh,000h,055h,055h,0f5h,005h,001h,001h,000h,007h,055h,055h	; 2877  P(..?.UU......UU
	defb 0f5h,005h,001h,00fh,002h,00fh,004h,00fh,008h,00fh,010h,00fh,011h,0ffh,011h,0f8h	; 2887  ................
	defb 011h,0f8h,090h,00fh,019h,000h,002h,014h,004h,0ech,004h,014h,0feh,0fah,0ffh,019h	; 2897  ................
	defb 000h,002h,03ch,004h,0c4h,004h,03ch,0feh,0fah,00ah,000h,002h,03ch,004h,0c4h,004h	; 28a7  ..<...<.....<...
	defb 03ch,0fdh,008h,0f9h,0ffh,014h,0c4h,0fch,003h,01dh,014h,000h,0fch,004h,01bh,014h	; 28b7  <...............
	defb 000h,0fch,007h,01eh,0ffh,014h,000h,0ffh,014h,000h,0ffh,014h,000h,0ffh,0efh,0ffh	; 28c7  ................
	defb 001h,004h,005h,002h,005h,0feh,005h,002h,005h,0feh,005h,004h,005h,0fch,005h,006h	; 28d7  ................
	defb 005h,0fah,005h,008h,005h,0f8h,005h,008h,004h,0f6h,005h,0f8h,004h,00ah,0fdh,01ch	; 28e7  ................
	defb 0f5h,001h,002h,005h,00ah,004h,0f4h,001h,002h,005h,0f6h,004h,00ch,0fdh,01ch,0f1h	; 28f7  ................
	defb 0ffh,0e2h,003h,004h,09ch,0e2h,003h,004h,09ch,0e8h,002h,004h,09ch,0eeh,001h,004h	; 2907  ................
	defb 09ch,0ffh,0e0h,004h,001h,07eh,0e4h,005h,00ah,07eh,0ffh,0e6h,0ffh,01eh,0d0h,0ffh	; 2917  .....~...~......
	defb 0eah,005h,001h,000h,0e2h,005h,00ah,082h,0eeh,005h,001h,000h,0e1h,005h,00ah,082h	; 2927  ................
	defb 0edh,005h,001h,000h,0e0h,005h,00ah,082h,0ech,005h,001h,000h,0ffh,0ebh,0feh,001h	; 2937  ................
	defb 0d0h,0feh,0fch,0ffh,0e2h,003h,001h,0e4h,0feh,0fch,0ffh,0ech,0ffh,00ah,000h,001h	; 2947  ................
	defb 0feh,0feh,0fch,0ffh,0edh,0ffh,001h,082h,0feh,0fch,0ffh,0efh,0ffh,004h,008h,0efh	; 2957  ................
	defb 0ffh,004h,002h,004h,0feh,004h,004h,004h,0fch,004h,006h,004h,0fah,004h,008h,004h	; 2967  ................
	defb 0f8h,004h,0f6h,004h,00ah,004h,00ah,004h,0f6h,0fdh,01ch,0f5h,0ffh,0e0h,0efh,00ah	; 2977  ................
	defb 0b0h,0ebh,00ah,0b0h,0e0h,0ffh,0e0h,0efh,0f0h,01fh,0ffh,00ah,000h,0ffh,0e6h,0f0h	; 2987  ................
	defb 008h,000h,0eeh,00ah,0c4h,0ebh,00ah,0b0h,0e0h,0ffh,0c4h,0efh,002h,09ch,00ah,0b0h	; 2997  ................
	defb 0e0h,0ffh,0e0h,0e8h,004h,06ch,002h,0a4h,0edh,064h,0feh,0ffh,0c4h,0ech,004h,07eh	; 29a7  .....l...d.....~
	defb 002h,0a4h,0edh,064h,0feh,0feh,0fch,0ffh,0d8h,0eeh,002h,0a0h,064h,0c4h,0ffh,0d8h	; 29b7  ...d........d...
	defb 0efh,002h,0a0h,064h,0d8h,0ffh,0d8h,0eeh,001h,000h,0edh,006h,0ech,0ebh,064h,0feh	; 29c7  ...d..........d.
	defb 0ffh,0b0h,0f0h,005h,0f0h,0efh,004h,0b0h,0e1h,002h,07eh,0ebh,004h,0b0h,0e1h,002h	; 29d7  ..........~.....
	defb 07eh,0f1h,0e9h,004h,0b0h,0e1h,002h,07eh,0e7h,004h,0b0h,0e6h,004h,0b0h,0e1h,002h	; 29e7  ~......~........
	defb 07eh,0ffh,082h,0eeh,002h,000h,0f0h,001h,050h,0efh,005h,0ech,0f0h,003h,050h,0eeh	; 29f7  ~.......P.....P.
	defb 005h,0d8h,0edh,005h,0d8h,0ech,005h,0d8h,0eah,005h,0d8h,0e9h,005h,0d8h,0e8h,005h	; 2a07  ................
	defb 0d8h,0ffh,082h,0eeh,00bh,0e6h,0eeh,00bh,0e6h,0eeh,00bh,0e6h,0edh,00bh,0e6h,0edh	; 2a17  ................
	defb 00bh,0e6h,0edh,001h,0e6h,0ech,00bh,0e6h,0ech,00bh,0e6h,0e9h,00bh,0e6h,0ffh,082h	; 2a27  ................
	defb 0edh,003h,0ceh,0ebh,003h,0ceh,0e9h,002h,0ceh,0e8h,002h,0ceh,0e7h,002h,0ceh,0ffh	; 2a37  ................
	defb 082h,0ebh,00ch,032h,0e9h,00ch,032h,0e8h,00ch,032h,0e7h,00ch,032h,0e6h,00ch,032h	; 2a47  ...2..2..2..2..2
	defb 0e5h,00ch,032h,0ffh,082h,0edh,005h,032h,0ebh,005h,032h,0eah,005h,032h,0e9h,005h	; 2a57  ..2....2..2..2..
	defb 032h,0e8h,005h,032h,0e7h,005h,032h,0ffh,082h,0edh,008h,032h,0ebh,008h,032h,0eah	; 2a67  2..2..2....2..2.
	defb 008h,032h,0e9h,008h,032h,0e8h,008h,032h,0e7h,008h,032h,0ffh,0efh,006h,005h,056h	; 2a77  .2..2..2..2....V
	defb 0edh,006h,005h,056h,0ebh,006h,005h,056h,0eah,006h,005h,056h,0e8h,006h,005h,056h	; 2a87  ...V...V...V...V
	defb 0e4h,006h,005h,056h,0ffh,0e3h,006h,008h,056h,0e5h,005h,008h,056h,0e7h,004h,008h	; 2a97  ...V....V...V...
	defb 056h,0eah,003h,008h,056h,0ech,002h,008h,056h,0ech,001h,008h,056h,0ffh,0e8h,007h	; 2aa7  V...V...V...V...
	defb 005h,056h,0e9h,007h,005h,056h,0eah,007h,005h,056h,0ech,007h,005h,056h,0e0h,008h	; 2ab7  .V...V...V...V..
	defb 005h,056h,0e1h,008h,005h,056h,0ffh,082h,0efh,005h,082h,0efh,005h,082h,0edh,005h	; 2ac7  .V...V..........
	defb 082h,0eah,005h,082h,0e8h,005h,082h,0ffh,0ech,006h,002h,07eh,0e4h,008h,002h,07eh	; 2ad7  ...........~...~
	defb 0ech,006h,002h,07eh,0ech,006h,002h,07eh,0e4h,008h,002h,07eh,0ech,006h,002h,07eh	; 2ae7  ...~...~...~...~
	defb 0e4h,008h,002h,07eh,0ech,006h,002h,07eh,0e4h,008h,002h,07eh,0ech,006h,002h,07eh	; 2af7  ...~...~...~...~
	defb 0e4h,008h,002h,07eh,0ech,006h,002h,07eh,0e4h,008h,002h,07eh,0ech,006h,002h,07eh	; 2b07  ...~...~...~...~
	defb 0e4h,008h,002h,07eh,0ffh,000h,000h,000h,000h	; 2b17  ...~.....

; ----------------------------------------------------------------------
; DATOS cancion2_principio: El principio de la cancion 2 (TECHNOTRIS, ROM
;   0x07B20-0x086F8): prog:8ECA la copia de aqui (pagina 3) y de la 4 a
;   0x3000. En el motor no se usa: el motor lee la copia
;   0x2b20..0x3000  (1248 bytes)
DATA_cancion2_principio:
	defb 007h,030h,020h,030h,0f5h,0f5h,0f2h,000h,052h,030h,001h,06dh,030h,002h,0a7h,030h	; 2b20  .0 0....R0.m0..0
	defb 003h,095h,030h,004h,074h,030h,005h,062h,030h,008h,08bh,030h,009h,080h,030h,0ffh	; 2b30  ..0.t0.b0..0..0.
	defb 009h,02ah,030h,00ah,041h,030h,00bh,04bh,030h,0ffh,0f7h,00dh,0f6h,00ch,001h,0f7h	; 2b40  .*0.A0.K0.......
	defb 00eh,0f8h,023h,0f0h,048h,03ah,0f7h,00ch,0f8h,022h,0f0h,0d1h,03ah,0f1h,02fh,030h	; 2b50  ..#.H:..."..:./0
	defb 0f2h,0f8h,024h,0f7h,00dh,0f0h,066h,032h,0f1h,045h,030h,0f7h,00eh,0f8h,023h,0f1h	; 2b60  ..$...f2.E0...#.
	defb 079h,030h,0f6h,00ch,001h,0f8h,00fh,0f7h,00ch,0fdh,0f0h,0c3h,030h,0feh,0f1h,059h	; 2b70  y0..........0..Y
	defb 030h,0f2h,0f8h,012h,0f7h,00dh,0f0h,066h,032h,0f1h,066h,030h,0f2h,0f8h,00dh,0f7h	; 2b80  0......f2.f0....
	defb 00dh,0f1h,079h,030h,0f8h,00dh,0f7h,00ch,0c0h,0f0h,0d7h,034h,0f1h,079h,030h,0f2h	; 2b90  ..y0.......4.y0.
	defb 0f8h,022h,0f7h,00ah,0f0h,046h,037h,0f1h,084h,030h,0f2h,0f8h,001h,0f7h,00fh,0f0h	; 2ba0  ."...F7..0......
	defb 0f7h,037h,0f1h,08fh,030h,0cbh,0f8h,00bh,0f7h,008h,0f0h,048h,03ah,0f8h,007h,0f7h	; 2bb0  .7..0......H:...
	defb 00ah,0f0h,0d1h,03ah,0f1h,096h,030h,0f8h,00bh,0f7h,00bh,0f0h,048h,03ah,0f8h,007h	; 2bc0  ...:..0.....H:..
	defb 0f7h,00dh,0f0h,0d1h,03ah,0f1h,0a7h,030h,0f8h,007h,0f7h,00ch,0f0h,0d9h,03bh,0f1h	; 2bd0  ....:..0........
	defb 0bch,030h,0f2h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0cah,0f9h,03ch,02fh,053h,033h	; 2be0  .0..........</S3
	defb 058h,02fh,03bh,02bh,05ah,02fh,053h,02fh,058h,033h,053h,02bh,056h,02fh,053h,02fh	; 2bf0  X/.+Z/S/X3S+V/S/
	defb 058h,033h,053h,02bh,05ah,033h,053h,02bh,038h,05fh,033h,02fh,073h,02fh,058h,033h	; 2c00  X3S+Z3S+8_3/s/X3
	defb 05bh,02bh,05ah,02fh,073h,02fh,058h,033h,073h,02bh,076h,033h,073h,02bh,058h,033h	; 2c10  [+Z/s/X3s+v3s+X3
	defb 073h,02bh,05ah,033h,073h,02bh,05bh,05fh,03dh,02fh,073h,02fh,058h,033h,05bh,02bh	; 2c20  s+Z3s+[_=/s/X3[+
	defb 05ah,033h,053h,02bh,058h,033h,053h,02bh,056h,033h,053h,02fh,058h,02fh,053h,02fh	; 2c30  Z3S+X3S+V3S/X/S/
	defb 05ah,02fh,053h,02bh,058h,063h,033h,02fh,053h,02fh,058h,02fh,03bh,02bh,05ah,033h	; 2c40  Z/S+Xc3/S/X/.+Z3
	defb 073h,02bh,058h,033h,073h,02bh,076h,033h,073h,02fh,058h,02fh,053h,02fh,05ah,02fh	; 2c50  s+X3s+v3s/X/S/Z/
	defb 073h,02bh,05bh,05fh,03dh,033h,073h,02fh,058h,02fh,03bh,02bh,05ah,033h,053h,02bh	; 2c60  s+[_=3s/X/.+Z3S+
	defb 058h,033h,053h,02bh,056h,033h,053h,02fh,058h,02fh,053h,02bh,05ah,033h,073h,02bh	; 2c70  X3S+V3S/X/S+Z3s+
	defb 058h,063h,033h,02fh,053h,02fh,058h,02fh,03bh,02fh,05ah,02fh,053h,02fh,058h,02fh	; 2c80  Xc3/S/X/./Z/S/X/
	defb 073h,02fh,076h,02fh,053h,02fh,058h,02fh,053h,02bh,05ah,033h,073h,02bh,05bh,05fh	; 2c90  s/v/S/X/S+Z3s+[_
	defb 03dh,033h,073h,02fh,058h,02fh,03bh,02fh,05ah,02fh,053h,02fh,058h,02fh,053h,02bh	; 2ca0  =3s/X/./Z/S/X/S+
	defb 056h,033h,053h,02fh,058h,02fh,053h,02bh,05ah,033h,073h,02bh,058h,063h,013h,02fh	; 2cb0  V3S/X/S+Z3s+Xc./
	defb 053h,02fh,058h,02fh,03bh,02fh,05ah,02fh,053h,02bh,058h,033h,073h,02bh,076h,033h	; 2cc0  S/X/./Z/S+X3s+v3
	defb 073h,02fh,058h,02fh,053h,02bh,05ah,033h,073h,02bh,05bh,05fh,03dh,033h,073h,02fh	; 2cd0  s/X/S+Z3s+[_=3s/
	defb 058h,02fh,03bh,0efh,07fh,0efh,07fh,0bfh,04fh,0d7h,0d5h,0c1h,02fh,06fh,05fh,02ah	; 2ce0  X/......O.../o_*
	defb 05fh,02dh,05fh,028h,02fh,04ah,0ddh,057h,02fh,046h,02fh,048h,02fh,04ah,02fh,04dh	; 2cf0  _-_(/J.W/F/H/J/M
	defb 05fh,0afh,02fh,02dh,02fh,06fh,05fh,02ah,05fh,02dh,05fh,028h,02fh,06ah,0ddh,057h	; 2d00  _./-/o_*_-_(/j.W
	defb 05fh,026h,02fh,028h,05fh,0c1h,05fh,043h,02fh,06fh,05fh,02ah,05fh,02dh,05fh,028h	; 2d10  _&/(_._C/o_*_-_(
	defb 02fh,04ah,0ddh,057h,02fh,046h,02fh,048h,02fh,04ah,02fh,04dh,05fh,0afh,02fh,02dh	; 2d20  /J.W/F/H/J/M_./-
	defb 02fh,04fh,05fh,02ah,05fh,02dh,05fh,028h,02fh,04ah,0ddh,057h,05fh,026h,02fh,028h	; 2d30  /O_*_-_(/J.W_&/(
	defb 05fh,0c1h,05fh,023h,02fh,06fh,05fh,02ah,05fh,02dh,05fh,048h,0ddh,057h,02fh,0aah	; 2d40  _._#/o_*_-_H.W/.
	defb 0ddh,05fh,02fh,04dh,02fh,050h,02fh,04ah,02fh,04bh,02fh,04ch,0ddh,077h,0efh,077h	; 2d50  ._/M/P/J/K/L.w.w
	defb 02fh,0eeh,02fh,04ch,02fh,04bh,0ddh,04fh,0bfh,0a9h,02fh,04eh,02fh,02fh,02fh,050h	; 2d60  /./L/K.O../N///P
	defb 0ddh,08fh,0efh,08fh,02fh,0f1h,02fh,070h,02fh,051h,0ddh,09fh,02fh,0d3h,02fh,071h	; 2d70  ...././p/Q.././q
	defb 02fh,053h,0bfh,015h,0cbh,0f2h,0f9h,018h,02fh,02ch,02fh,038h,02fh,06ch,02fh,058h	; 2d80  /S....../,/8/l/X
	defb 02bh,04fh,033h,05bh,02fh,04fh,02fh,03bh,02fh,048h,02fh,034h,02bh,028h,033h,034h	; 2d90  +O3[/O/./H/4+(34
	defb 02fh,02ah,02fh,036h,02fh,02ah,02fh,036h,02fh,02ch,02fh,038h,02fh,04ch,02fh,038h	; 2da0  /*/6/*/6/,/8/L/8
	defb 02fh,02fh,02fh,03bh,02fh,02fh,02fh,03bh,02fh,028h,02fh,034h,02fh,028h,02fh,034h	; 2db0  ///.///./(/4/(/4
	defb 02fh,02ah,02fh,036h,02fh,02ah,02fh,036h,02fh,02ch,02fh,038h,02fh,06ch,02fh,038h	; 2dc0  /*/6/*/6/,/8/l/8
	defb 02fh,04fh,02fh,03bh,02fh,04fh,02fh,03bh,02fh,048h,02fh,034h,02fh,028h,02fh,034h	; 2dd0  /O/./O/./H/4/(/4
	defb 02fh,02ah,02fh,036h,02fh,02ah,02fh,036h,02fh,02ch,02fh,038h,02fh,04ch,02fh,038h	; 2de0  /*/6/*/6/,/8/L/8
	defb 02fh,02fh,02fh,03bh,02fh,02fh,02fh,03bh,02fh,028h,02fh,034h,02fh,028h,02fh,014h	; 2df0  ///.///./(/4/(/.
	defb 02fh,02ah,02fh,036h,02fh,02ah,02fh,036h,0cah,033h,058h,02fh,06ch,02fh,058h,02fh	; 2e00  /*/6/*/6.3X/l/X/
	defb 04fh,02fh,03bh,02bh,04fh,033h,05bh,02fh,048h,02fh,034h,02fh,028h,02fh,034h,02fh	; 2e10  O/.+O3[/H/4/(/4/
	defb 02ah,02fh,036h,02fh,02ah,02fh,036h,02fh,02ch,02fh,038h,02fh,04ch,02fh,038h,02fh	; 2e20  */6/*/6/,/8/L/8/
	defb 02fh,02fh,03bh,02fh,02fh,02fh,03bh,02fh,028h,02fh,034h,02fh,028h,02fh,034h,02fh	; 2e30  //.///./(/4/(/4/
	defb 02ah,02fh,036h,02fh,02ah,02fh,036h,0cbh,02fh,038h,02fh,06ch,02fh,058h,02fh,04fh	; 2e40  */6/*/6./8/l/X/O
	defb 02fh,03bh,02fh,04fh,02fh,03bh,02fh,048h,02fh,034h,02fh,028h,02fh,034h,02fh,02ah	; 2e50  /./O/./H/4/(/4/*
	defb 02fh,036h,02fh,02ah,02fh,036h,02fh,02ch,02fh,038h,02fh,04ch,02fh,038h,02fh,02fh	; 2e60  /6/*/6/,/8/L/8//
	defb 02fh,03bh,02fh,02fh,02fh,03bh,02fh,028h,02fh,034h,02fh,028h,02fh,034h,02fh,02ah	; 2e70  /.///./(/4/(/4/*
	defb 02fh,036h,02bh,02ah,033h,036h,02fh,02ch,02fh,038h,02fh,06ch,02fh,058h,02fh,04fh	; 2e80  /6+*36/,/8/l/X/O
	defb 02fh,03bh,02bh,04fh,033h,05bh,02fh,048h,02fh,034h,02fh,028h,02fh,034h,02fh,02ah	; 2e90  /.+O3[/H/4/(/4/*
	defb 02fh,036h,02fh,02ah,02fh,036h,02fh,02ch,02fh,038h,02fh,04ch,02fh,038h,02bh,02fh	; 2ea0  /6/*/6/,/8/L/8+/
	defb 033h,05bh,02fh,02fh,02fh,03bh,02fh,028h,02fh,034h,02fh,028h,02bh,034h,033h,02ah	; 2eb0  3[///./(/4/(+43*
	defb 02fh,036h,02fh,02ah,02fh,036h,02fh,04fh,017h,0cfh,017h,0cdh,02fh,04ah,02fh,04dh	; 2ec0  /6/*/6/O..../J/M
	defb 02fh,02fh,017h,06fh,017h,0cdh,02fh,06ah,02fh,04dh,02fh,02fh,017h,06fh,017h,0adh	; 2ed0  //.o../j/M//.o..
	defb 02fh,06ah,02fh,04dh,02fh,00fh,02fh,050h,02fh,031h,0ddh,097h,02fh,052h,017h,052h	; 2ee0  /j/M/./P/1../R.R
	defb 017h,090h,02fh,06dh,02fh,030h,02bh,032h,01bh,072h,017h,0d0h,02fh,06dh,02fh,050h	; 2ef0  ../m/0+2.r../m/P
	defb 02fh,032h,017h,072h,017h,0d0h,02fh,06dh,02fh,030h,02fh,032h,02fh,051h,02fh,050h	; 2f00  /2.r../m/0/2/Q/P
	defb 0ddh,07fh,02fh,06fh,017h,0cfh,017h,0cdh,02fh,04ah,02fh,04dh,02fh,02fh,017h,06fh	; 2f10  ../o..../J/M//.o
	defb 013h,0cdh,033h,06ah,02fh,04dh,02fh,02fh,017h,06fh,017h,0adh,02fh,06ah,02fh,04dh	; 2f20  ..3j/M//.o../j/M
	defb 02fh,00fh,02fh,050h,02fh,031h,0ddh,097h,02fh,052h,017h,052h,013h,0b0h,033h,06dh	; 2f30  /./P/1../R.R..3m
	defb 02fh,030h,02fh,032h,017h,072h,017h,0d0h,02fh,06dh,02fh,050h,02fh,032h,017h,072h	; 2f40  /0/2.r../m/P/2.r
	defb 017h,0d0h,02fh,06dh,02fh,030h,02fh,032h,02fh,051h,02fh,050h,0ddh,07fh,02fh,06fh	; 2f50  ../m/0/2/Q/P../o
	defb 017h,0cfh,017h,08dh,02fh,06ah,02fh,04dh,02fh,02fh,017h,04fh,017h,0cdh,02fh,06ah	; 2f60  ..../j/M//.O../j
	defb 02fh,04dh,02fh,02fh,017h,06fh,017h,08dh,02fh,04ah,02fh,04dh,02fh,02fh,02fh,030h	; 2f70  /M//.o../J/M///0
	defb 02fh,031h,0ddh,097h,02fh,052h,017h,092h,017h,0b0h,02fh,06dh,02fh,050h,02fh,032h	; 2f80  /1../R..../m/P/2
	defb 017h,092h,017h,090h,02bh,06dh,033h,050h,02fh,032h,017h,092h,0dah,087h,02fh,06dh	; 2f90  ....+m3P/2..../m
	defb 02fh,050h,02fh,032h,02fh,053h,02fh,034h,0ddh,0afh,02fh,055h,0dah,0afh,0dah,09fh	; 2fa0  /P/2/S/4../U....
	defb 02fh,0b0h,02fh,0b3h,02fh,095h,0dah,0afh,0dah,09fh,02fh,090h,02fh,093h,02fh,075h	; 2fb0  /././...../././u
	defb 0dah,0afh,0dah,09fh,02fh,0b0h,02fh,0b3h,02fh,055h,02fh,076h,02fh,077h,0ddh,067h	; 2fc0  ..../././U/v/w.g
	defb 02fh,0ach,0dah,067h,0dah,057h,02fh,087h,02fh,08ah,02fh,06ch,017h,0cch,0dah,057h	; 2fd0  /..g.W/././l...W
	defb 02fh,0c7h,02fh,08ah,02fh,06eh,0dah,077h,0dah,067h,02fh,0c9h,02fh,0ach,02fh,070h	; 2fe0  /././n.w.g/././p
	defb 0dah,087h,0dah,077h,05fh,06bh,0f2h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; 2ff0  ...w_k..........
