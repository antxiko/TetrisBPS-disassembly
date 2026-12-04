; ==========================================================================
; TETRIS - BPS (1988) - disquete v2 - musica
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x4006  (6 bytes)
; ======================================================================


L_4000:
	jp orden		;4000   ; orden: Ejecuta la orden A ya (4144) y devuelve su resultado en A
L_4003:
	jp cuadro		;4003   ; cuadro: Si el motor no esta ocupado

; ----------------------------------------------------------------------
; DATOS firma: (cartucho) "ODA-Q (C) Copyright 1988  Goblin Sound  All Rights
;   Reserved." y dos ceros
;   0x4006..0x4042  (60 bytes)
DATA_firma:
	defb 04fh,044h,041h,02dh,051h,020h,028h,043h,029h,020h,043h,06fh,070h,079h,072h,069h	; 4006  ODA-Q (C) Copyri
	defb 067h,068h,074h,020h,031h,039h,038h,038h,020h,020h,047h,06fh,062h,06ch,069h,06eh	; 4016  ght 1988  Goblin
	defb 020h,053h,06fh,075h,06eh,064h,020h,020h,041h,06ch,06ch,020h,052h,069h,067h,068h	; 4026   Sound  All Righ
	defb 074h,073h,020h,052h,065h,073h,065h,072h,076h,065h,064h,02eh	; 4036  ts Reserved.

; ----------------------------------------------------------------------
; DATOS motor_estado: 4042: 0xFF si hay FM (MSX-MUSIC); 4043: el motor esta
;   ocupado (no se entra dos veces)
;   0x4042..0x4044  (2 bytes)
DATA_motor_estado:
	defb 000h,000h	; 4042

; ======================================================================
; CODIGO 0x4044..0x40de  (154 bytes)
; ======================================================================


iniciar:		; Orden 0: busca el MSX-MUSIC, vacia la cola, GICINI (silencio del PSG), lee el registro 7 del PSG y pone los 12 canales a cero
	push bc			;4044
	push de			;4045
	push af			;4046
	push ix		;4047
	call busca_opll		;4049   ; busca el OPLL en las ranuras: acarreo si no esta
	sbc a,a			;404c   ; 4042 = 0xFF si lo hay, 0 si no
	cpl			;404d
	ld (04042h),a		;404e   ; 0x4042 hay FM (0xFF)
	xor a			;4051
	ld (04043h),a		;4052   ; 0x4043 motor ocupado
	call cola_vacia		;4055   ; la cola vacia
	call 00090h		;4058   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | GICINI (en la RAM: prog:8E47)
	ld a,007h		;405b   ; el registro 7 del PSG (mezclador)
	call psg_lee		;405d   ; psg_lee: D = registro E del PSG (RDPSG)
	ld (0491dh),a		;4060   ; se guarda
	call parar		;4063   ; los canales a cero
	pop ix		;4066
	pop af			;4068
	pop de			;4069
	pop bc			;406a
	ret			;406b
orden:		; Ejecuta la orden A ya (4144) y devuelve su resultado en A
	push hl			;406c
	push af			;406d
	call orden_ya		;406e   ; la orden
	ld l,a			;4071
	pop af			;4072
	ld a,l			;4073
	pop hl			;4074
	ret			;4075
cuadro:		; Si el motor no esta ocupado: la cola de ordenes (4158) y la musica de este cuadro (44E4), con las interrupciones abiertas
	push af			;4076
	ld a,(04043h)		;4077   ; ocupado?
	or a			;407a
	jr nz,L_4097		;407b
	cpl			;407d   ; marca de ocupado
	ld (04043h),a		;407e   ; 0x4043 motor ocupado
	ei			;4081   ; deja entrar otras interrupciones
	push bc			;4082
	push de			;4083
	push hl			;4084
	push ix		;4085
	call cola_corre		;4087   ; las ordenes que esperaban
	call cuadro_musica		;408a   ; el cuadro de musica
	pop ix		;408d
	pop hl			;408f
	pop de			;4090
	pop bc			;4091
	xor a			;4092   ; libre
	ld (04043h),a		;4093   ; 0x4043 motor ocupado
	di			;4096
L_4097:
	pop af			;4097
	ret			;4098

; ----------------------------------------------------------------------
; ===== Buscar el MSX-MUSIC (OPLL) =====
; ----------------------------------------------------------------------
busca_opll:		; Recorre las 4 ranuras (y sus subranuras) buscando "APRLOPLL" (el MSX-MUSIC de dentro) o "PAC2OPLL" (el FM-PAC); sin acarreo si lo encuentra
	ld hl,0fcc1h		;4099   ; 0xFCC1 variable de ranuras_lee
	xor a			;409c
L_409D:
	bit 7,(hl)		;409d   ; expandida?
	jr nz,L_40A7		;409f
	call mira_ranura		;40a1   ; no: mira la ranura
	ret nc			;40a4
	jr L_40B5		;40a5
L_40A7:
	or 080h		;40a7   ; si: las 4 subranuras
	ld b,004h		;40a9   ; 4 subranuras
L_40AB:
	call mira_ranura		;40ab   ; mira_ranura: Mira si la ranura A tiene el OPLL
	ret nc			;40ae
	add a,004h		;40af   ; la subranura siguiente
	djnz L_40AB		;40b1
	and 003h		;40b3   ; la ranura
L_40B5:
	inc hl			;40b5   ; la ranura siguiente de EXPTBL
	inc a			;40b6
	cp 004h		;40b7   ; las 4
	jr c,L_409D		;40b9
	scf			;40bb   ; no hay: acarreo
	ret			;40bc
mira_ranura:		; Mira si la ranura A tiene el OPLL: "APRLOPLL" en 0x4018, o "PAC2OPLL" y entonces enciende el FM-PAC (0x7FF6 = 1)
	ld c,a			;40bd
	push bc			;40be
	push hl			;40bf
	ld de,040deh		;40c0   ; "APRLOPLL"
	call compara_firma		;40c3   ; compara_firma: Compara los 8 bytes de la ranura C desde 0x4018 (RDSLT) con DE
	jr c,L_40D4		;40c6
	ld hl,07ff6h		;40c8   ; si es un FM-PAC: escribe 1 en su 0x7FF6 para encender los puertos (WRSLT)
	ld e,001h		;40cb   ; el valor 1
	ld a,c			;40cd
	call 00014h		;40ce   ; BIOS WRSLT - Writes a value to an address in another slot | WRSLT (en la RAM: prog:8E77)
	or a			;40d1
	jr L_40DA		;40d2
L_40D4:
	ld de,040e6h		;40d4   ; "PAC2OPLL"
	call compara_firma		;40d7   ; compara_firma: Compara los 8 bytes de la ranura C desde 0x4018 (RDSLT) con DE
L_40DA:
	pop hl			;40da
	pop bc			;40db
	ld a,c			;40dc
	ret			;40dd

; ----------------------------------------------------------------------
; DATOS firmas_opll: "APRLOPLL" y "PAC2OPLL": las firmas del MSX-MUSIC interno
;   y del FM-PAC en su 0x4018
;   0x40de..0x40ee  (16 bytes)
DATA_firmas_opll:
	defb 050h,041h,043h,032h,04fh,050h,04ch,04ch,041h,050h,052h,04ch,04fh,050h,04ch,04ch	; 40de  PAC2OPLLAPRLOPLL

; ======================================================================
; CODIGO 0x40ee..0x4106  (24 bytes)
; ======================================================================


compara_firma:		; Compara los 8 bytes de la ranura C desde 0x4018 (RDSLT) con DE: sin acarreo si son iguales
	ld hl,04018h		;40ee   ; la firma va en 0x4018 de la ranura
	ld b,008h		;40f1
L_40F3:
	ld a,c			;40f3
	push bc			;40f4
	push de			;40f5
	call 0000ch		;40f6   ; BIOS RDSLT - Reads the value of an address in another slot | RDSLT (en la RAM: prog:8E65)
	pop de			;40f9   ; quita de la pila el argumento que se le paso
	pop bc			;40fa
	ex de,hl			;40fb
	cp (hl)			;40fc   ; igual?
	ex de,hl			;40fd
	scf			;40fe   ; distinta: acarreo
	ret nz			;40ff
	inc hl			;4100
	inc de			;4101
	djnz L_40F3		;4102
	or a			;4104   ; las 8 iguales: sin acarreo
	ret			;4105

; ----------------------------------------------------------------------
; DATOS cola: (cartucho) Cola de ordenes: 4106 hay ordenes, 4107 la primera,
;   4108 la siguiente libre; 16 de 3 bytes (orden y BC) desde 1109
;   0x4106..0x4139  (51 bytes)
DATA_cola:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4106  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4116  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4126  ................
	defb 000h,000h,000h	; 4136

; ======================================================================
; CODIGO 0x4139..0x4264  (299 bytes)
; ======================================================================


cola_vacia:		; Vacia la cola de ordenes
	xor a			;4139   ; nada en cola
	ld (04106h),a		;413a   ; 0x4106 hay ordenes en cola
	ld (04107h),a		;413d   ; 0x4107 primera de la cola
	ld (04108h),a		;4140   ; 0x4108 sitio libre de la cola
	ret			;4143
orden_ya:		; (cambiada en el disco) (cartucho) La orden A: 0-15 por la tabla de 1264 (la primera palabra: lo que se hace al momento); 16 en adelante, a la cola (41A1)
	cp 010h		;4144   ; 0-15?
	jr nc,a_la_cola		;4146
	push af			;4148
	add a,a			;4149   ; la ficha de 4 bytes de la orden
	add a,a			;414a   ; HL = tabla + 2 * A
	add a,064h		;414b
	ld l,a			;414d
	adc a,042h		;414e
	sub l			;4150
	ld h,a			;4151
	ld a,(hl)			;4152   ; HL = la palabra de (HL)
	inc hl			;4153
	ld h,(hl)			;4154
	ld l,a			;4155
	pop af			;4156
	jp (hl)			;4157   ; a la rutina de la orden
cola_corre:		; Ejecuta las ordenes de la cola, una a una, con su BC
	ld hl,04107h		;4158   ; desde la primera de la cola
	ld a,(hl)			;415b
L_415C:
	inc hl			;415c
	cp (hl)			;415d   ; hasta la libre
	jr z,L_4178		;415e
	call cola_sitio		;4160   ; la orden de ese sitio
	ld a,(hl)			;4163
	inc hl			;4164
	ld c,(hl)			;4165
	inc hl			;4166
	ld b,(hl)			;4167
	call orden_ahora		;4168   ; se ejecuta
	ld hl,04107h		;416b   ; 0x4107 primera de la cola
	ld a,(hl)			;416e   ; la siguiente (16 sitios en circulo)
	inc a			;416f
	cp 010h		;4170
	jr c,L_4175		;4172
	xor a			;4174
L_4175:
	ld (hl),a			;4175
	jr L_415C		;4176
L_4178:
	xor a			;4178   ; cola vacia
	ld (04106h),a		;4179   ; 0x4106 hay ordenes en cola
	ret			;417c
orden_ahora:		; (cambiada en el disco) (cartucho) Ejecuta la orden A con BC: 0x80 en adelante efecto (4618), 0x10-0x7F cancion A - 0x10 (1479), 0-15 la segunda palabra de su ficha en 1264
	cp 080h		;417d
	jr c,L_418A		;417f   ; un efecto: la ficha del efecto (56FB + 2 * A)
	call efecto_ficha		;4181   ; la ficha del efecto
	ld c,(hl)			;4184
	inc hl			;4185
	ld a,(hl)			;4186
	jp efecto		;4187   ; a sonar
L_418A:
	cp 010h		;418a   ; una cancion
	jr c,L_4193		;418c
	sub 010h		;418e
	jp cancion		;4190   ; cancion: (cambiada en el disco) La cancion A (0x10 + n en la orden)
L_4193:
	add a,a			;4193   ; una orden de 0-15: su segunda palabra
	add a,a			;4194   ; HL = tabla + 2 * A
	add a,066h		;4195
	ld l,a			;4197
	adc a,042h		;4198
	sub l			;419a
	ld h,a			;419b
	ld a,(hl)			;419c   ; HL = la palabra de (HL)
	inc hl			;419d
	ld h,(hl)			;419e
	ld l,a			;419f
	jp (hl)			;41a0
a_la_cola:		; Las ordenes que no se hacen al momento: si el motor esta libre, ahora; si esta ocupado (dentro de un cuadro), a la cola
	ld l,a			;41a1
	ld a,(04043h)		;41a2   ; el motor esta en un cuadro?
	or a			;41a5
	jr nz,L_41BF		;41a6
	cpl			;41a8   ; libre: se hace ya
	ld (04043h),a		;41a9   ; 0x4043 motor ocupado
	ld a,l			;41ac
	push bc			;41ad
	push de			;41ae
	push af			;41af
	push ix		;41b0
	call orden_ahora		;41b2   ; orden_ahora: Ejecuta la orden A con BC
	xor a			;41b5
	ld (04043h),a		;41b6   ; 0x4043 motor ocupado
	pop ix		;41b9
	pop af			;41bb
	pop de			;41bc
	pop bc			;41bd
	ret			;41be
L_41BF:
	ld a,i		;41bf   ; ocupado: a la cola con las interrupciones cerradas
	ld a,l			;41c1
	push af			;41c2
	di			;41c3
	ld a,0ffh		;41c4   ; hay ordenes en cola
	ld (04106h),a		;41c6   ; 0x4106 hay ordenes en cola
	ld a,(04108h)		;41c9   ; el sitio libre
	call cola_sitio		;41cc   ; (cartucho) cola_sitio: HL = 1109 + 3 * A
	pop af			;41cf
	push af			;41d0
	ld (hl),a			;41d1   ; la orden y su BC
	inc hl			;41d2
	ld (hl),c			;41d3
	inc hl			;41d4
	ld (hl),b			;41d5
	ld hl,04108h		;41d6   ; el siguiente sitio libre
	ld a,(hl)			;41d9
	inc a			;41da
	cp 010h		;41db
	jr c,L_41E0		;41dd
	xor a			;41df
L_41E0:
	ld (hl),a			;41e0
	dec hl			;41e1   ; si alcanza a la primera, se pierde la mas vieja
	cp (hl)			;41e2
	jr nz,L_41ED		;41e3
	ld a,(hl)			;41e5
	inc a			;41e6
	cp 010h		;41e7
	jr c,L_41EC		;41e9
	xor a			;41eb
L_41EC:
	ld (hl),a			;41ec
L_41ED:
	pop af			;41ed
	ret po			;41ee   ; las interrupciones como estaban
	ei			;41ef
	ret			;41f0
L_41F1:
	ld (04446h),bc		;41f1
	ret			;41f5
orden_8:		; Orden 8: BC = por donde va la cancion (443C), A bit 7 = hay ordenes en cola
	ld bc,(0443ch)		;41f6   ; por donde va
	ld a,(04106h)		;41fa   ; hay cola?
	and 080h		;41fd
	ret			;41ff
orden_9:		; Orden 9: A = el estado del fundido (+1 si suena) y bit 7 la cola
	ld hl,(0443ch)		;4200   ; suena algo?
	ld a,l			;4203
	or h			;4204
	jr z,L_420B		;4205
	ld a,(04443h)		;4207   ; el estado del fundido + 1
	inc a			;420a
L_420B:
	ld l,a			;420b
	ld a,(04106h)		;420c   ; con la cola en el bit 7
	and 080h		;420f
	or l			;4211
	ret			;4212
orden_10:		; Orden 10: A = (4042), si hay FM (la del cartucho en 1213)
	ld a,(04042h)		;4213   ; 0x4042 hay FM (0xFF)
	ret			;4216
ret_suelto_4217:		; Un segundo `ret` que nadie alcanza
	ret			;4217
orden_2:		; Orden 2: corta: volumen 0 y estado 3 (callado)
	xor a			;4218   ; volumen 0
	ld (04442h),a		;4219   ; 0x4442 volumen general (0-15)
	ld a,003h		;421c   ; estado 3: callado
	ld (04443h),a		;421e   ; 0x4443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	jp callar		;4221   ; callar: Calla el PSG (4ABE) y, si lo hay, el FM (5074)
orden_3:		; Orden 3: volumen 15 y estado 0; marca los 12 canales para repintar
	ld a,00fh		;4224   ; volumen 15
	ld (04442h),a		;4226   ; 0x4442 volumen general (0-15)
	xor a			;4229   ; sin fundido
	ld (04443h),a		;422a   ; 0x4443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	ld hl,0466ah		;422d   ; los 12 canales
	ld b,00ch		;4230
L_4232:
	ld e,(hl)			;4232   ; DE = la palabra de (HL)
	inc hl			;4233
	ld d,(hl)			;4234
	inc hl			;4235
	ld a,(de)			;4236
	res 6,a		;4237   ; sin silencio
	ld (de),a			;4239
	inc de			;423a
	ld a,(de)			;423b
	set 4,a		;423c   ; a repintar volumen, tono e instrumento
	set 3,a		;423e
	set 5,a		;4240
	ld (de),a			;4242
	djnz L_4232		;4243
	ret			;4245
orden_6:		; Orden 6: el efecto C con el valor B
	ld a,c			;4246   ; el efecto C
	call efecto_ficha		;4247   ; efecto_ficha: HL = 56FB + 2 * A
	ld c,(hl)			;424a
	ld a,b			;424b
	jp efecto		;424c   ; con B, a sonar
L_424F:
	ret			;424f
cola_sitio:		; (cambiada en el disco) (cartucho) HL = 1109 + 3 * A: el sitio A de la cola
	ld l,a			;4250   ; 3 * A
	add a,a			;4251
	add a,l			;4252
	add a,009h		;4253   ; (cartucho) + 1109
	ld l,a			;4255
	adc a,041h		;4256
	sub l			;4258
	ld h,a			;4259
	ret			;425a
efecto_ficha:		; HL = 56FB + 2 * A: la ficha del efecto A (A >= 0x80)
	ld l,a			;425b   ; 2 * A
	ld h,000h		;425c
	add hl,hl			;425e
	ld de,056fbh		;425f   ; + 56FB
	add hl,de			;4262
	ret			;4263

; ----------------------------------------------------------------------
; DATOS ordenes: Las 16 ordenes del motor: dos palabras cada una (la rutina al
;   momento y la de la cola); la tabla del cartucho en 1264 con todos los
;   punteros 0x3000 mas arriba
;   0x4264..0x42a4  (64 bytes)
DATA_ordenes:
	defb 044h,040h,04fh,042h,0a1h,041h,048h,044h,0a1h,041h,018h,042h,0a1h,041h,024h,042h	; 4264  D@OB.AHD.A.B.A$B
	defb 0a1h,041h,095h,045h,0a1h,041h,0a4h,045h,0a1h,041h,046h,042h,0f1h,041h,04fh,042h	; 4274  .A.E.A.E.AFB.AOB
	defb 0f6h,041h,04fh,042h,000h,042h,04fh,042h,013h,042h,04fh,042h,017h,042h,04fh,042h	; 4284  .AOB.BOB.BOB.BOB
	defb 017h,042h,04fh,042h,017h,042h,04fh,042h,017h,042h,04fh,042h,017h,042h,04fh,042h	; 4294  .BOB.BOB.BOB.BOB

; ----------------------------------------------------------------------
; DATOS canales: Las fichas de los 12 canales (9 de FM y 3 de PSG): estado,
;   nota, duracion, instrumento, volumen, envolventes...
;   0x42a4..0x4448  (420 bytes)
DATA_canales:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42a4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42b4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42c4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42f4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4304  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4314  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4324  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4334  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4344  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4354  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4364  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4374  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4384  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4394  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 43a4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 43b4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 43c4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 43d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 43e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 43f4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4404  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4414  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4424  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4434  ................
	defb 000h,000h,000h,000h	; 4444

; ======================================================================
; CODIGO 0x4448..0x466a  (546 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Parar, empezar una cancion, el cuadro =====
; ----------------------------------------------------------------------
parar:		; Orden 1: los 12 canales a cero (con su numero 0-11), volumen 15, sin cancion; calla el PSG y el FM
	ld hl,0466ah		;4448
	ld bc,00c00h		;444b
L_444E:
	ld e,(hl)			;444e   ; cada ficha: estado a 0 y su numero de canal
	inc hl			;444f
	ld d,(hl)			;4450
	inc hl			;4451
	xor a			;4452   ; estado y marcas a 0
	ld (de),a			;4453
	inc de			;4454
	ld (de),a			;4455
	inc de			;4456
	ld a,c			;4457   ; el numero del canal
	ld (de),a			;4458
	inc c			;4459
	djnz L_444E		;445a
	xor a			;445c   ; sin fundido
	ld (04443h),a		;445d   ; 0x4443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	ld a,00fh		;4460   ; volumen 15
	ld (04442h),a		;4462   ; 0x4442 volumen general (0-15)
	ld hl,00000h		;4465   ; sin cancion
	ld (0443ch),hl		;4468   ; 0x443C pulsos de la cancion (0 = no suena)
	call cond_cero		;446b   ; la condicion a 0
	call psg_parar		;446e   ; el PSG callado
	ld a,(04042h)		;4471   ; hay FM?
	or a			;4474
	ret z			;4475
	jp fm_parar		;4476   ; y el FM
cancion:		; (cambiada en el disco) (cartucho) La cancion A (0x10 + n en la orden): su ficha en la tabla (1446): la primera palabra si hay FM, la segunda si no; cada pista (canal y direccion) a su canal; tempo inicial 0xCC
	ld hl,0466ah		;4479   ; los 12 canales: fuera de servicio hasta que les llegue pista
	ld b,00ch		;447c
L_447E:
	ld e,(hl)			;447e   ; DE = la palabra de (HL)
	inc hl			;447f
	ld d,(hl)			;4480
	inc hl			;4481
	ex de,hl			;4482
	res 5,(hl)		;4483   ; fuera de servicio
	inc hl			;4485
	set 6,(hl)		;4486   ; sin nota
	ex de,hl			;4488
	djnz L_447E		;4489
	ld l,a			;448b   ; 4 bytes por cancion
	ld h,000h		;448c
	add hl,hl			;448e
	add hl,hl			;448f
	ld a,(04042h)		;4490   ; sin FM: el arreglo de PSG (la segunda palabra)
	or a			;4493
	jr nz,L_4498		;4494
	inc hl			;4496
	inc hl			;4497
L_4498:
	ld de,(04446h)		;4498
	add hl,de			;449c
	ld e,(hl)			;449d   ; la direccion de la cancion
	inc hl			;449e
	ld d,(hl)			;449f
	ex de,hl			;44a0
L_44A1:
	ld a,(hl)			;44a1   ; cada pista: canal (0xFF fin) y direccion
	cp 0ffh		;44a2   ; 0xFF: no hay mas
	jr z,L_44CC		;44a4
	inc hl			;44a6
	ld e,(hl)			;44a7   ; su direccion
	inc hl			;44a8
	ld d,(hl)			;44a9
	inc hl			;44aa
	push hl			;44ab
	add a,a			;44ac   ; la ficha del canal (466A + 2 * canal)
	add a,06ah		;44ad
	ld l,a			;44af
	adc a,046h		;44b0
	sub l			;44b2
	ld h,a			;44b3
	ld c,(hl)			;44b4
	inc hl			;44b5
	ld b,(hl)			;44b6
	push bc			;44b7
	pop ix		;44b8
	ld c,(ix+000h)		;44ba   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,(ix+001h)		;44bd   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	call canal_empieza		;44c0   ; el canal empieza en esa direccion (4688)
	ld (ix+000h),c		;44c3   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;44c6   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop hl			;44c9
	jr L_44A1		;44ca
L_44CC:
	ld a,0ffh		;44cc   ; el tempo: 0xCC, y la cuenta de pulsos a 1
	ld (04441h),a		;44ce   ; 0x4441 fraccion del tempo
	ld de,000cch		;44d1   ; tempo 0xCC
	ld (0443fh),de		;44d4   ; 0x443F tempo
	ld de,00001h		;44d8   ; pulso 1
	ld (0443ch),de		;44db   ; 0x443C pulsos de la cancion (0 = no suena)
	xor a			;44df   ; la cuenta a 0
	ld (0443eh),a		;44e0   ; 0x443E cuenta del pulso (0x60)
	ret			;44e3
cuadro_musica:		; Un cuadro: el fundido, el tempo (cada 0x60 de cuenta, un pulso) y en cada pulso los 12 canales leen su partitura (46B7); despues los 9 de FM (4D48) y los 3 de PSG (494A) mandan sus registros
	call fundido		;44e4   ; el fundido
	ld a,(04443h)		;44e7   ; callado (3): nada
	cp 003h		;44ea
	ret z			;44ec
	ld hl,(0443ch)		;44ed   ; suena?
	ld a,l			;44f0   ; HL = 0?
	or h			;44f1
	jp z,L_454C		;44f2
	ld hl,(0443fh)		;44f5   ; la cuenta del tempo: + 443F
	ld a,(04441h)		;44f8   ; la fraccion del tempo
	add a,l			;44fb
	ld (04441h),a		;44fc   ; 0x4441 fraccion del tempo
	jr nc,L_4502		;44ff
	inc h			;4501
L_4502:
	ld a,h			;4502   ; pulsos de este cuadro
	or a			;4503
	jp z,L_454C		;4504
	ld b,h			;4507
	ld c,b			;4508
L_4509:
	ld hl,0443eh		;4509   ; cada 0x60, un pulso mas
	ld a,(hl)			;450c
	add a,b			;450d
	ld (hl),a			;450e
	cp 060h		;450f   ; 0x60 de cuenta: un pulso de la cancion
	jr c,L_4528		;4511
	sub 060h		;4513
	ld (hl),a			;4515
	ld hl,(0443ch)		;4516   ; los pulsos de la cancion: + 1 (hasta 0x7FFF)
	inc hl			;4519
	bit 7,h		;451a
	jr z,L_4521		;451c
	ld hl,07fffh		;451e
L_4521:
	ld (0443ch),hl		;4521   ; 0x443C pulsos de la cancion (0 = no suena)
	ld b,000h		;4524
	jr L_4509		;4526
L_4528:
	ld hl,0466ah		;4528   ; los 12 canales: su partitura
	ld b,00ch		;452b
L_452D:
	ld e,(hl)			;452d   ; DE = la palabra de (HL)
	inc hl			;452e
	ld d,(hl)			;452f
	inc hl			;4530
	push de			;4531   ; IX = la ficha
	pop ix		;4532
	push bc			;4534
	push hl			;4535
	ld e,c			;4536   ; cuantos pulsos han pasado
	ld c,(ix+000h)		;4537   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,(ix+001h)		;453a   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	bit 5,c		;453d   ; canal en marcha?
	call nz,partitura		;453f   ; partitura: Un pulso del canal IX
	ld (ix+000h),c		;4542   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;4545   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop hl			;4548
	pop bc			;4549
	djnz L_452D		;454a
L_454C:
	ld a,(04042h)		;454c   ; si hay FM, los 9 canales de FM a sus registros
	or a			;454f
	jr z,L_4573		;4550
	ld hl,0466ah		;4552
	ld b,009h		;4555
L_4557:
	ld e,(hl)			;4557   ; DE = la palabra de (HL)
	inc hl			;4558
	ld d,(hl)			;4559
	inc hl			;455a
	push de			;455b   ; IX = la ficha
	pop ix		;455c
	push bc			;455e
	push hl			;455f
	ld c,(ix+000h)		;4560   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,(ix+001h)		;4563   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	call fm_canal		;4566   ; fm_canal: El canal de FM (IX) a los registros del OPLL
	ld (ix+000h),c		;4569   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;456c   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop hl			;456f
	pop bc			;4570
	djnz L_4557		;4571
L_4573:
	ld hl,0467ch		;4573   ; los 3 de PSG
	ld b,003h		;4576
L_4578:
	ld e,(hl)			;4578   ; DE = la palabra de (HL)
	inc hl			;4579
	ld d,(hl)			;457a
	inc hl			;457b
	push de			;457c   ; IX = la ficha
	pop ix		;457d
	push bc			;457f
	push hl			;4580
	ld c,(ix+000h)		;4581   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,(ix+001h)		;4584   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	call psg_canal		;4587   ; psg_canal: El canal de PSG (IX) a los registros
	ld (ix+000h),c		;458a   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;458d   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop hl			;4590
	pop bc			;4591
	djnz L_4578		;4592
	ret			;4594
orden_4:		; Orden 4: fundido de salida con la velocidad B
	ld a,(04443h)		;4595   ; callado: nada
	cp 003h		;4598
	ret z			;459a
	ld a,(04442h)		;459b   ; volumen 0: nada
	or a			;459e
	ret z			;459f
	ld c,001h		;45a0   ; estado 1: bajando
	jr L_45B1		;45a2
orden_5:		; Orden 5: fundido de entrada con la velocidad B
	ld a,(04443h)		;45a4   ; sin fundido: nada
	or a			;45a7
	ret z			;45a8
	ld a,(04442h)		;45a9   ; volumen 15: nada
	cp 00fh		;45ac
	ret nc			;45ae
	ld c,002h		;45af   ; estado 2: subiendo
L_45B1:
	ld a,b			;45b1   ; la velocidad: 16 como poco
	cp 010h		;45b2
	jr nc,L_45B8		;45b4
	ld a,010h		;45b6
L_45B8:
	neg		;45b8   ; negativa
	ld (04444h),a		;45ba   ; 0x4444 velocidad del fundido
	sra a		;45bd   ; la mitad, la cuenta de partida
	ld (04445h),a		;45bf   ; 0x4445 cuenta del fundido
	ld a,c			;45c2
	ld (04443h),a		;45c3   ; 0x4443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	ret			;45c6
fundido:		; Un paso del fundido: cada tanto, el volumen general (4442) baja (4) o sube (5); al llegar a 0 corta
	ld a,(04443h)		;45c7   ; hay fundido?
	or a			;45ca
	ret z			;45cb
	cp 003h		;45cc
	ret z			;45ce
	ld hl,04445h		;45cf   ; la cuenta: + 16
	ld a,(hl)			;45d2
	add a,010h		;45d3
	ld (hl),a			;45d5
	ret nc			;45d6
	ld a,(04444h)		;45d7   ; al pasar: recarga
	add a,(hl)			;45da
	ld (hl),a			;45db
	ld hl,04442h		;45dc   ; 0x4442 volumen general (0-15)
	ld a,(04443h)		;45df   ; bajando?
	dec a			;45e2
	jr nz,L_45F2		;45e3
	dec (hl)			;45e5   ; volumen - 1
	jr nz,L_45FC		;45e6
	call callar		;45e8   ; en 0: callar
	ld a,003h		;45eb   ; y estado 3
	ld (04443h),a		;45ed   ; 0x4443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
	jr L_45FC		;45f0
L_45F2:
	inc (hl)			;45f2   ; subiendo: volumen + 1
	ld a,(hl)			;45f3
	cp 00fh		;45f4
	jr c,L_45FC		;45f6
	xor a			;45f8   ; en 15: sin fundido
	ld (04443h),a		;45f9   ; 0x4443 fundido (0 no, 1 bajando, 2 subiendo, 3 callado)
L_45FC:
	ld hl,0466ah		;45fc   ; los 12 canales: volumen por mandar
	ld b,00ch		;45ff
L_4601:
	ld e,(hl)			;4601   ; DE = la palabra de (HL)
	inc hl			;4602
	ld d,(hl)			;4603
	inc hl			;4604
	ex de,hl			;4605
	inc hl			;4606
	set 4,(hl)		;4607
	ex de,hl			;4609
	djnz L_4601		;460a
	ret			;460c
callar:		; Calla el PSG (4ABE) y, si lo hay, el FM (5074)
	call psg_callar		;460d   ; psg_callar: Registros 8, 9 y 10 a 0 y el 7 sin tono ni ruido
	ld a,(04042h)		;4610   ; hay FM?
	or a			;4613
	ret z			;4614
	jp fm_callar		;4615   ; fm_callar: Los 9 canales de FM sin nota (registros 0x20-0x28) y la bateria callada
efecto:		; (cambiada en el disco) Pone el efecto: el canal A a sonar con la ficha C
	add a,a			;4618   ; la ficha del canal A
	add a,06ah		;4619
	ld l,a			;461b
	adc a,046h		;461c
	sub l			;461e
	ld h,a			;461f
	ld e,(hl)			;4620   ; DE = la palabra de (HL)
	inc hl			;4621
	ld d,(hl)			;4622
	ld a,(de)			;4623   ; con efecto
	and 0f7h		;4624
	or 040h		;4626
	ld (de),a			;4628
	inc de			;4629
	ld a,(de)			;462a   ; todo por mandar
	or 0b8h		;462b
	ld (de),a			;462d
	ld hl,0000dh		;462e   ; el instrumento del efecto
	add hl,de			;4631
	ld (hl),c			;4632
	ret			;4633
nota_fuera:		; Quita la nota del canal (bandera 6 de C) y la marca para repintar
	res 6,c		;4634   ; sin nota
	set 5,b		;4636   ; todo por mandar
	set 4,b		;4638   ; volumen por mandar: si
	set 3,b		;463a   ; tono por mandar: si
	set 6,b		;463c   ; soltar la nota: si
	ld a,(ix+002h)		;463e   ; PSG (9-11)?
	cp 009h		;4641
	ret c			;4643
	cp 00ch		;4644
	ret nc			;4646
	jp env_vol_quita		;4647   ; env_vol_quita: Sin envolvente de volumen
fm_escribe:		; Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	push af			;464a
	ld a,e			;464b   ; el registro
	out (07ch),a		;464c
	nop			;464e
	nop			;464f
	ld a,d			;4650   ; el valor
	out (07dh),a		;4651
	pop af			;4653   ; la espera que pide el OPLL
	push af			;4654
	pop af			;4655
	nop			;4656
	nop			;4657
	ret			;4658
psg_escribe:		; Registro E del PSG = D (WRTPSG)
	push af			;4659
	ld a,e			;465a   ; A = el registro
	ld e,d			;465b
	call 00093h		;465c   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG (en la RAM: prog:BA26)
	ld e,a			;465f
	pop af			;4660
	ret			;4661
psg_lee:		; D = registro E del PSG (RDPSG)
	push af			;4662
	ld a,e			;4663   ; A = el registro
	call 00096h		;4664   ; BIOS RDPSG - Reads value from PSG-register | RDPSG (en la RAM: prog:BA2E)
	ld d,a			;4667
	pop af			;4668
	ret			;4669

; ----------------------------------------------------------------------
; DATOS canal_tabla: Los punteros a las 12 fichas de canal (466A: 9 de FM;
;   467C: 3 de PSG) y 4682 una variable de la partitura (saltos condicionados)
;   0x466a..0x4683  (25 bytes)
DATA_canal_tabla:
	defb 0a4h,042h,0c3h,042h,0e2h,042h,001h,043h,020h,043h,03fh,043h,05eh,043h,07dh,043h	; 466a  .B.B.B.C C?C^C}C
	defb 09ch,043h,0bbh,043h,0e6h,043h,011h,044h,000h	; 467a  .C.C.C.D.

; ======================================================================
; CODIGO 0x4683..0x47a5  (290 bytes)
; ======================================================================


cond_cero:		; La variable de los saltos condicionados (4682) a 0
	xor a			;4683   ; la condicion
	ld (04682h),a		;4684   ; 0x4682 condicion de la partitura
	ret			;4687
canal_empieza:		; El canal (IX) empieza su partitura en DE: duracion 0, sin vuelta, instrumento por defecto (3 en FM, 0x21 en PSG)
	bit 6,c		;4688   ; sin silencio: instrumento por mandar
	jr nz,L_468E		;468a
	set 5,b		;468c   ; instrumento por mandar: si
L_468E:
	ld a,c			;468e   ; en marcha, con nota sonando
	and 0e7h		;468f
	or 024h		;4691
	ld c,a			;4693
	ld (ix+003h),e		;4694   ; la partitura
	ld (ix+004h),d		;4697   ; canal +0x04 partitura (alto)
	xor a			;469a   ; sin vuelta ni duracion
	ld (ix+00ch),a		;469b   ; canal +0x0C vuelta de la llamada (bajo)
	ld (ix+00dh),a		;469e   ; canal +0x0D vuelta de la llamada (alto)
	ld (ix+005h),a		;46a1   ; canal +0x05 pulsos de la nota
	ld (ix+006h),0ffh		;46a4   ; sin soltar
	ld a,(ix+002h)		;46a8   ; FM o PSG?
	cp 009h		;46ab
	ld a,003h		;46ad   ; FM: instrumento 3
	jr c,L_46B3		;46af
	ld a,021h		;46b1   ; PSG: instrumento 0x21
L_46B3:
	ld (ix+007h),a		;46b3   ; canal +0x07 instrumento
	ret			;46b6

; ----------------------------------------------------------------------
; ===== La partitura: un pulso de un canal =====
; ----------------------------------------------------------------------
partitura:		; (cartucho) Un pulso del canal IX: baja la duracion de la nota; cuando se acaba lee bytes de la partitura: < 0xC0 nota, 0xC0-0xD7 silencio, 0xD8-0xEF nota con duracion, 0xF0-0xFF ordenes (tabla 17A5)
	push de			;46b7
	ld a,(ix+006h)		;46b8   ; la duracion de la nota soltada (gate)
	or a			;46bb   ; sin soltar?
	jp m,L_46C8		;46bc
	sub e			;46bf   ; los pulsos que han pasado
	ld (ix+006h),a		;46c0   ; canal +0x06 pulsos hasta soltarla
	jp p,L_46C8		;46c3
	set 6,b		;46c6   ; se suelta
L_46C8:
	ld a,(ix+005h)		;46c8   ; la duracion de la nota
	sub e			;46cb   ; los pulsos que han pasado
	ld (ix+005h),a		;46cc   ; canal +0x05 pulsos de la nota
	jp p,nota_fin		;46cf   ; queda nota: nada mas
	ld l,(ix+003h)		;46d2   ; canal +0x03 partitura (bajo)
	ld h,(ix+004h)		;46d5   ; canal +0x04 partitura (alto)
L_46D8:
	ld a,(hl)			;46d8   ; el byte siguiente de la partitura
	inc hl			;46d9
	cp 0d8h		;46da   ; 0xD8 en adelante?
	jr c,L_46E5		;46dc
	cp 0f0h		;46de   ; 0xF0 en adelante: una orden
	jp nc,partitura_orden		;46e0   ; partitura_orden: Las ordenes 0xF0-0xFF de la partitura
	jr L_46F5		;46e3
L_46E5:
	cp 0c0h		;46e5   ; 0xC0-0xD7: silencio de A - 0xBF pulsos
	jp c,L_4719		;46e7
	sub 0bfh		;46ea   ; los pulsos del silencio
	ld e,a			;46ec
L_46ED:
	res 4,c		;46ed   ; sin nota
	set 6,b		;46ef   ; soltar la nota: si
	xor a			;46f1
	jp L_48D5		;46f2
L_46F5:
	bit 4,c		;46f5   ; 0xD8-0xEF: nota y duracion en el byte siguiente
	jr nz,L_46FB		;46f7
	set 7,b		;46f9   ; nota nueva
L_46FB:
	set 4,c		;46fb   ; nota sonando: si
	sub 0d8h		;46fd   ; el byte de la duracion
	ld d,(hl)			;46ff
	inc hl			;4700
	srl d		;4701
	rla			;4703
	inc a			;4704
	ld e,a			;4705
	ld a,d			;4706
	and 003h		;4707
	ld (ix+00ah),a		;4709   ; la octava
	xor d			;470c
	rrca			;470d
	rrca			;470e
	add a,(ix+009h)		;470f   ; la nota + el transporte
	ld (ix+00bh),a		;4712   ; canal +0x0B nota
	xor a			;4715
	jp nota_pon		;4716   ; nota_pon: Pone la nota leida
L_4719:
	bit 4,c		;4719   ; < 0xC0: nota (bits 0-1 octava, el resto la duracion) y otro byte con el tono
	jr nz,L_471F		;471b
	set 7,b		;471d   ; nota nueva
L_471F:
	res 4,c		;471f   ; nota sonando: no
	ld d,a			;4721
	and 003h		;4722
	ld (ix+00ah),a		;4724   ; la octava
	xor d			;4727
	add a,004h		;4728
	ld e,a			;472a
	ld a,(hl)			;472b   ; el tono
	inc hl			;472c
	ld d,a			;472d
	and 01fh		;472e
	add a,(ix+009h)		;4730   ; + el transporte
	ld (ix+00bh),a		;4733   ; canal +0x0B nota
	ld a,d			;4736   ; la duracion de soltar: segun los bits altos del tono (1/8, 1/4, 3/8, 1/2, 5/8, 3/4, 7/8 o entera)
	rla			;4737
	jr c,L_475E		;4738
	rla			;473a
	jr c,L_474C		;473b
	rla			;473d
	jr c,L_4747		;473e
	ld a,e			;4740
	rrca			;4741
	rrca			;4742
	srl a		;4743
	jr L_4787		;4745
L_4747:
	ld a,e			;4747
	rrca			;4748
	rrca			;4749
	jr L_4787		;474a
L_474C:
	rla			;474c   ; 3/8 o 1/2
	jr c,L_4759		;474d
	ld a,e			;474f
	rrca			;4750
	rrca			;4751
	ld d,a			;4752   ; 3/8: (n/4) * 3 / 2
	add a,a			;4753
	add a,d			;4754
	srl a		;4755
	jr L_4787		;4757
L_4759:
	ld a,e			;4759   ; 1/2
	srl a		;475a
	jr L_4787		;475c
L_475E:
	rla			;475e   ; 5/8 en adelante
	jr c,L_4777		;475f
	rla			;4761
	jr c,L_476F		;4762
	ld a,e			;4764   ; 5/8: (n/4) * 5 / 2
	rrca			;4765
	rrca			;4766
	ld d,a			;4767
	add a,a			;4768
	add a,a			;4769
	add a,d			;476a
	srl a		;476b
	jr L_4787		;476d
L_476F:
	ld a,e			;476f   ; 3/4: (n/4) * 3
	rrca			;4770
	rrca			;4771
	ld d,a			;4772
	add a,a			;4773
	add a,d			;4774
	jr L_4787		;4775
L_4777:
	rla			;4777   ; 7/8 o entera
	jr c,L_4784		;4778
	ld a,e			;477a   ; 7/8: n - n/8
	rrca			;477b
	rrca			;477c
	srl a		;477d
	sub e			;477f
	neg		;4780
	jr L_4787		;4782
L_4784:
	ld a,e			;4784   ; entera: n
	jr L_478A		;4785
L_4787:
	jr nz,L_478A		;4787   ; al menos 1
	inc a			;4789
L_478A:
	rrca			;478a   ; el resultado
	rrca			;478b
	and 03fh		;478c
	srl e		;478e
	srl e		;4790
	jp nota_pon		;4792   ; nota_pon: Pone la nota leida
partitura_orden:		; (cambiada en el disco) (cartucho) Las ordenes 0xF0-0xFF de la partitura: tabla de 16 palabras en 17A5
	add a,a			;4795
	add a,0c5h		;4796
	ld e,a			;4798
	adc a,046h		;4799
	sub e			;479b
	ld d,a			;479c
	ex de,hl			;479d
	ld a,(hl)			;479e   ; HL = la palabra de (HL)
	inc hl			;479f
	ld h,(hl)			;47a0
	ld l,a			;47a1
	ex de,hl			;47a2
	push de			;47a3   ; la orden
	ret			;47a4

; ----------------------------------------------------------------------
; DATOS partitura_ordenes: Las 16 ordenes de la partitura (F0 llamar, F1
;   saltar, F2 volver, F3 condicion, F4 salto condicionado, F5 tempo, F6
;   volumen, F7 instrumento...): la del cartucho en 17A5, con los punteros
;   0x3000 mas arriba
;   0x47a5..0x47c5  (32 bytes)
DATA_partitura_ordenes:
	defb 0c5h,047h,0d8h,047h,0dfh,047h,021h,048h,038h,048h,04ch,048h,051h,048h,05ch,048h	; 47a5  .G.G.G!H8HLHQH\H
	defb 064h,048h,097h,048h,09fh,048h,0abh,048h,0bdh,048h,0c3h,048h,0cah,048h,0d8h,046h	; 47b5  dH.H.H.H.H.H.H.F

; ======================================================================
; CODIGO 0x47c5..0x491d  (344 bytes)
; ======================================================================


orden_llamar:		; F0: llama a la direccion (vuelve con F2)
	ld e,(hl)			;47c5   ; la direccion
	inc hl			;47c6
	ld d,(hl)			;47c7
	inc hl			;47c8
	ld (ix+00ch),l		;47c9   ; la vuelta
	ld (ix+00dh),h		;47cc   ; canal +0x0D vuelta de la llamada (alto)
	ex de,hl			;47cf
	bit 3,c		;47d0   ; con envolvente de tono: se quita
	call nz,env_tono_quita		;47d2   ; env_tono_quita: Sin envolvente de tono
	jp L_46D8		;47d5
orden_saltar:		; F1: salta a la direccion
	ld a,(hl)			;47d8   ; la direccion
	inc hl			;47d9
	ld h,(hl)			;47da
	ld l,a			;47db
	jp L_46D8		;47dc
orden_volver:		; F2: vuelve de una llamada; si no hay, la pista acaba (y si acaban todas, la cancion)
	ld e,(ix+00ch)		;47df   ; hay vuelta?
	ld d,(ix+00dh)		;47e2   ; canal +0x0D vuelta de la llamada (alto)
	ld a,e			;47e5
	or d			;47e6
	jr z,L_47F4		;47e7
	ex de,hl			;47e9   ; si: alli, y se borra
	xor a			;47ea
	ld (ix+00ch),a		;47eb   ; canal +0x0C vuelta de la llamada (bajo)
	ld (ix+00dh),a		;47ee   ; canal +0x0D vuelta de la llamada (alto)
	jp L_46D8		;47f1
L_47F4:
	res 5,c		;47f4   ; el canal se para
	set 6,b		;47f6   ; soltar la nota: si
	push bc			;47f8
	ld c,(ix+002h)		;47f9   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	ld hl,0466ah		;47fc   ; los 12 canales: queda alguno en marcha?
	ld b,00ch		;47ff
L_4801:
	ld e,(hl)			;4801   ; cada canal
	inc hl			;4802
	ld d,(hl)			;4803
	inc hl			;4804
	ld a,(de)			;4805   ; en marcha?
	and 020h		;4806
	jr z,L_4810		;4808
	inc de			;480a   ; su numero
	inc de			;480b
	ld a,(de)			;480c
	cp c			;480d   ; otro canal suena con el mismo numero?
	jr nz,L_481D		;480e
L_4810:
	djnz L_4801		;4810   ; el siguiente
	ld hl,00000h		;4812   ; ninguno: la cancion acabo
	ld (0443ch),hl		;4815   ; 0x443C pulsos de la cancion (0 = no suena)
	ld a,00fh		;4818   ; volumen 15
	ld (04442h),a		;481a   ; 0x4442 volumen general (0-15)
L_481D:
	pop bc			;481d
	jp nota_fin		;481e   ; nota_fin: Fin del pulso del canal
orden_cond:		; F3: cambia la variable de condicion (and, xor; con bit 7 mezcla el registro R: al azar)
	ld a,(04682h)		;4821   ; la condicion: and y xor
	and (hl)			;4824
	inc hl			;4825
	xor (hl)			;4826
	inc hl			;4827
	jp p,L_4832		;4828
	ld e,a			;482b
	ld a,r		;482c   ; con bit 7: un bit al azar del registro R
	rrca			;482e
	or 07fh		;482f
	and e			;4831
L_4832:
	ld (04682h),a		;4832   ; 0x4682 condicion de la partitura
	jp L_46D8		;4835
orden_si:		; F4: salto relativo si la condicion da 0
	ld a,(04682h)		;4838   ; 0x4682 condicion de la partitura
	and (hl)			;483b
	inc hl			;483c
	xor (hl)			;483d
	inc hl			;483e
	ld a,(hl)			;483f   ; el salto
	inc hl			;4840
	jp nz,L_46D8		;4841   ; la condicion no da 0: sigue
	ld e,a			;4844   ; salto con signo
	rla			;4845
	sbc a,a			;4846
	ld d,a			;4847
	add hl,de			;4848
	jp L_46D8		;4849
L_484C:
	ld e,030h		;484c
	jp L_46ED		;484e
orden_tempo:		; F5: el tempo (443F)
	ld e,(hl)			;4851   ; DE = la palabra de (HL)
	inc hl			;4852
	ld d,(hl)			;4853
	inc hl			;4854
	ld (0443fh),de		;4855   ; el tempo nuevo
	jp L_46D8		;4859
orden_volumen:		; F6: el volumen del canal
	ld a,(hl)			;485c
	inc hl			;485d
	ld (ix+008h),a		;485e   ; el volumen del canal
	jp L_46D8		;4861
orden_instrumento:		; F7: el instrumento (FM 3-0x20, PSG 0x21-0x34)
	ld a,(hl)			;4864
	inc hl			;4865
	cp 000h		;4866   ; los instrumentos validos: 0-2 siempre
	jp c,L_4870		;4868
	cp 003h		;486b
	jp c,L_488F		;486d
L_4870:
	ld e,a			;4870
	ld a,(ix+002h)		;4871   ; FM: 3-0x20
	cp 009h		;4874
	ld a,e			;4876
	jr nc,L_4885		;4877
	cp 003h		;4879
	jp c,L_46D8		;487b
	cp 021h		;487e
	jp nc,L_46D8		;4880
	jr L_488F		;4883
L_4885:
	cp 021h		;4885   ; PSG: 0x21-0x34
	jp c,L_46D8		;4887
	cp 035h		;488a
	jp nc,L_46D8		;488c
L_488F:
	ld (ix+007h),a		;488f   ; el instrumento
	set 5,b		;4892   ; instrumento por mandar
	jp L_46D8		;4894
orden_transporte:		; F8: transporte de las notas
	ld a,(hl)			;4897
	inc hl			;4898
	ld (ix+009h),a		;4899   ; el transporte
	jp L_46D8		;489c
orden_env_tono:		; F9: envolvente de tono
	ld e,(hl)			;489f   ; DE = la palabra de (HL)
	inc hl			;48a0
	ld d,(hl)			;48a1
	inc hl			;48a2
	bit 6,c		;48a3   ; si suena una nota
	call z,env_tono_pon		;48a5   ; env_tono_pon: Pone la envolvente de tono DE (orden F9)
	jp L_46D8		;48a8
orden_env_volumen:		; FA: envolvente de volumen
	ld e,(hl)			;48ab   ; DE = la palabra de (HL)
	inc hl			;48ac
	ld d,(hl)			;48ad
	inc hl			;48ae
	bit 6,c		;48af   ; si suena una nota
	jp nz,L_46D8		;48b1
	ld (ix+011h),e		;48b4   ; la envolvente de volumen
	ld (ix+012h),d		;48b7   ; canal +0x12 env. de tono (alto)
	jp L_46D8		;48ba
orden_fb:		; FB: nada (4A47)
	call L_4A47		;48bd   ; nada_1a47: `ret`
	jp L_46D8		;48c0
orden_ruido:		; FC: con ruido (ficha +0x1E = 0x20)
	ld (ix+01eh),020h		;48c3   ; con ruido
	jp L_46D8		;48c7
orden_sin_ruido:		; FD: sin ruido
	ld (ix+01eh),000h		;48ca   ; sin ruido
	jp L_46D8		;48ce
nota_pon:		; Pone la nota leida: duraciones y marcas de repintar
	set 4,b		;48d1   ; tono y volumen por mandar
	set 3,b		;48d3   ; tono por mandar: si
L_48D5:
	dec a			;48d5   ; los pulsos hasta soltar
	ld (ix+006h),a		;48d6   ; canal +0x06 pulsos hasta soltarla
	ld a,(ix+005h)		;48d9   ; la duracion + los pulsos
	add a,e			;48dc
	ld (ix+005h),a		;48dd   ; canal +0x05 pulsos de la nota
	jp m,L_46D8		;48e0   ; no llega a sonar: otro byte
	ld (ix+003h),l		;48e3   ; donde sigue la partitura
	ld (ix+004h),h		;48e6   ; canal +0x04 partitura (alto)
nota_fin:		; Fin del pulso del canal: lo que hay que mandar a los registros
	bit 6,c		;48e9   ; sin nota?
	jr z,L_48F2		;48eb
	ld b,(ix+001h)		;48ed   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	jr L_4910		;48f0
L_48F2:
	bit 7,b		;48f2   ; nota nueva?
	jr z,L_4904		;48f4
	bit 2,c		;48f6   ; nota ligada?
	set 2,c		;48f8   ; nota ligada: si
	jr z,L_490E		;48fa
	bit 6,b		;48fc   ; soltar la nota?
	jr nz,L_490E		;48fe
	res 7,b		;4900   ; nota nueva por mandar: no
	jr L_4910		;4902
L_4904:
	bit 6,b		;4904   ; soltar?
	jr z,L_4910		;4906
	bit 2,c		;4908   ; nota ligada?
	res 2,c		;490a   ; nota ligada: no
	jr nz,L_4910		;490c
L_490E:
	res 6,b		;490e   ; soltar la nota: no
L_4910:
	pop de			;4910
	bit 3,c		;4911   ; con envolvente de tono?
	ret z			;4913
L_4914:
	push de			;4914   ; un paso por cada pulso
	call env_tono_paso		;4915   ; env_tono_paso: Un paso de la envolvente de tono
	pop de			;4918   ; quita de la pila el argumento que se le paso
	dec e			;4919
	jr nz,L_4914		;491a
	ret			;491c

; ----------------------------------------------------------------------
; DATOS psg_mezcla: 491D: el registro 7 del PSG que se manda; 491E: la forma
;   de la envolvente
;   0x491d..0x491f  (2 bytes)
DATA_psg_mezcla:
	defb 000h,000h	; 491d

; ======================================================================
; CODIGO 0x491f..0x4ada  (443 bytes)
; ======================================================================


psg_parar:		; Los 3 canales de PSG a cero y el PSG callado
	ld hl,0467ch		;491f   ; los 3 canales de PSG
	ld b,003h		;4922
L_4924:
	push bc			;4924
	ld e,(hl)			;4925   ; DE = la palabra de (HL)
	inc hl			;4926
	ld d,(hl)			;4927
	inc hl			;4928
	push de			;4929   ; IX = la ficha
	pop ix		;492a
	ld c,(ix+000h)		;492c   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,000h		;492f
	call env_vol_cero		;4931   ; envolventes a cero
	call env_cero		;4934   ; env_cero: Envolvente de tono del canal a cero
	call psg_ruido_off		;4937   ; sin ruido
	ld (ix+000h),c		;493a   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;493d   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop bc			;4940
	djnz L_4924		;4941
	xor a			;4943   ; sin envolvente del PSG
	ld (0491eh),a		;4944   ; 0x491E forma de la envolvente del PSG
	jp psg_callar		;4947   ; el PSG callado

; ----------------------------------------------------------------------
; ===== Un canal de PSG a sus registros =====
; ----------------------------------------------------------------------
psg_canal:		; (cambiada en el disco) El canal de PSG (IX) a los registros: tono (con su envolvente), volumen (con la suya), ruido
	bit 7,b		;494a   ; nota nueva?
	jr z,L_498B		;494c
	res 7,b		;494e   ; nota nueva por mandar: no
	res 6,b		;4950   ; soltar la nota: no
	bit 5,b		;4952   ; instrumento por mandar?
	jr z,L_4967		;4954
	res 5,b		;4956   ; instrumento por mandar: no
	res 1,c		;4958   ; tabla de notas: no
	bit 6,c		;495a   ; sin nota: el instrumento del efecto
	ld a,(ix+007h)		;495c   ; canal +0x07 instrumento
	jr z,L_4964		;495f
	ld a,(ix+00eh)		;4961   ; canal +0x0E instrumento del efecto
L_4964:
	call instrumento_psg		;4964   ; el instrumento
L_4967:
	bit 1,c		;4967   ; con tabla de notas?
	jr z,L_4985		;4969
	ld l,(ix+00fh)		;496b   ; la tabla
	ld h,(ix+010h)		;496e   ; canal +0x10 tabla de notas (alto)
	ld a,(ix+00bh)		;4971   ; la nota en la tabla
	sub (hl)			;4974
	inc hl			;4975
	add a,a			;4976
	add a,l			;4977
	ld l,a			;4978
	jr nc,L_497C		;4979
	inc h			;497b
L_497C:
	ld a,(hl)			;497c   ; la nota de la tabla y su instrumento
	ld (ix+00bh),a		;497d   ; canal +0x0B nota
	inc hl			;4980
	ld a,(hl)			;4981
	call instrumento_psg		;4982   ; instrumento_psg: El instrumento A del PSG (tabla 5727)
L_4985:
	call env_tono_empieza		;4985   ; las envolventes de tono y de volumen
	call env_vol_empieza		;4988   ; env_vol_empieza: Empieza la envolvente de volumen
L_498B:
	bit 6,b		;498b   ; soltar?
	jp z,L_4995		;498d
	res 6,b		;4990   ; soltar la nota: no
	call env_vol_suelta		;4992   ; la parte final de la envolvente de volumen
L_4995:
	bit 0,c		;4995   ; envolvente de tono en curso?
	call nz,env_tono_paso		;4997   ; env_tono_paso: Un paso de la envolvente de tono
	bit 2,b		;499a   ; envolvente de volumen?
	call nz,env_vol_paso		;499c   ; env_vol_paso: Un paso de la envolvente de volumen (y de la de ruido
	bit 3,b		;499f   ; tono por mandar?
	jp z,L_4A1C		;49a1
	res 3,b		;49a4   ; tono por mandar: no
	bit 6,c		;49a6   ; sin nota: la nota 0x3C
	ld a,03ch		;49a8
	jr nz,L_49AF		;49aa
	ld a,(ix+00bh)		;49ac   ; si no, la del canal
L_49AF:
	add a,(ix+01ah)		;49af   ; la nota + el transporte
	jp p,L_49BA		;49b2
	jp po,tono_grave		;49b5   ; tono_grave: Nota por debajo
	jr tono_agudo		;49b8
L_49BA:
	cp 018h		;49ba   ; por debajo de 0x18?
	jr c,tono_grave		;49bc
	cp 078h		;49be   ; por encima de 0x78?
	jr nc,tono_agudo		;49c0
	add a,a			;49c2   ; (cartucho) la tabla de periodos del PSG (1AAA)
	add a,0aah		;49c3
	ld l,a			;49c5
	adc a,04ah		;49c6
	sub l			;49c8
	ld h,a			;49c9
	ld a,(ix+019h)		;49ca   ; el desplazamiento fino
	and 0f0h		;49cd
	or (hl)			;49cf
	rrca			;49d0
	rrca			;49d1
	rrca			;49d2
	rrca			;49d3
	ld e,a			;49d4
	ld d,000h		;49d5
	inc hl			;49d7
	ld a,(hl)			;49d8
	ld hl,04b9ah		;49d9
	add hl,de			;49dc
	add hl,de			;49dd
	ld e,(hl)			;49de   ; DE = la palabra de (HL)
	inc hl			;49df
	ld d,(hl)			;49e0
	add a,0f6h		;49e1   ; (cartucho) la octava: cuantos `srl` (19F6 + 3 * n)
	ld l,a			;49e3
	adc a,049h		;49e4
	sub l			;49e6
	ld h,a			;49e7
	ld a,e			;49e8
	jp (hl)			;49e9   ; (cartucho) y se divide por 2^octava saltando dentro de la escalera de `srl` (19F6)
tono_grave:		; Nota por debajo: el periodo mas grave
	ld d,0eeh		;49ea   ; el mas grave
	ld l,00eh		;49ec
	jr L_4A0D		;49ee
tono_agudo:		; Nota por encima: el periodo mas agudo
	ld d,00eh		;49f0   ; el mas agudo
	ld l,000h		;49f2
	jr L_4A0D		;49f4
L_49F6:
	srl d		;49f6   ; periodo / 2
	rra			;49f8
	srl d		;49f9
	rra			;49fb
	srl d		;49fc
	rra			;49fe
	srl d		;49ff
	rra			;4a01
	srl d		;4a02
	rra			;4a04
	srl d		;4a05
	rra			;4a07
	srl d		;4a08
	rra			;4a0a
	ld l,d			;4a0b   ; el periodo: L alto, D bajo
	ld d,a			;4a0c
L_4A0D:
	ld a,(ix+002h)		;4a0d   ; registros 0-5 del PSG: el periodo del canal
	add a,0f7h		;4a10
	add a,a			;4a12
	ld e,a			;4a13
	call psg_escribe		;4a14   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	inc e			;4a17   ; y el siguiente
	ld d,l			;4a18
	call psg_escribe		;4a19   ; psg_escribe: Registro E del PSG = D (WRTPSG)
L_4A1C:
	bit 4,b		;4a1c   ; volumen por mandar?
	ret z			;4a1e
	res 4,b		;4a1f   ; volumen por mandar: no
	bit 1,b		;4a21   ; con envolvente del PSG: no
	ret nz			;4a23
	bit 6,c		;4a24   ; el volumen: canal + nota + fundido + envolvente
	ld d,012h		;4a26   ; sin nota: 0x12
	jr nz,L_4A31		;4a28
	ld a,(ix+008h)		;4a2a   ; el volumen del canal + octava
	add a,(ix+00ah)		;4a2d   ; canal +0x0A octava
	ld d,a			;4a30
L_4A31:
	ld a,(04442h)		;4a31   ; + el volumen general
	add a,d			;4a34
	add a,(ix+024h)		;4a35   ; + la envolvente
	sub 021h		;4a38   ; - 0x21
	jr nc,L_4A3D		;4a3a
	xor a			;4a3c   ; por debajo de 0: 0
L_4A3D:
	ld d,a			;4a3d   ; registros 8-10
	ld a,(ix+002h)		;4a3e   ; registro 8 + (canal - 9)
	add a,0ffh		;4a41
	ld e,a			;4a43
	jp psg_escribe		;4a44   ; psg_escribe: Registro E del PSG = D (WRTPSG)
L_4A47:
	ret			;4a47
instrumento_psg:		; El instrumento A del PSG (tabla 5727): su envolvente de volumen y de tono
	ld l,a			;4a48   ; la ficha del instrumento: 5727 + 4 * A
	ld h,000h		;4a49
	add hl,hl			;4a4b
	add hl,hl			;4a4c
	ld de,05727h		;4a4d
	add hl,de			;4a50
	ld e,(hl)			;4a51   ; DE = la palabra de (HL)
	inc hl			;4a52
	ld d,(hl)			;4a53
	inc hl			;4a54
	ld a,e			;4a55   ; 1: es una tabla de notas
	dec a			;4a56
	or d			;4a57
	jr nz,L_4A66		;4a58
	set 1,c		;4a5a   ; tabla de notas: si
	ld a,(hl)			;4a5c
	ld (ix+00fh),a		;4a5d   ; canal +0x0F tabla de notas (bajo)
	inc hl			;4a60
	ld a,(hl)			;4a61
	ld (ix+010h),a		;4a62   ; canal +0x10 tabla de notas (alto)
	ret			;4a65
L_4A66:
	ld (ix+011h),e		;4a66   ; la envolvente de tono
	ld (ix+012h),d		;4a69   ; canal +0x12 env. de tono (alto)
	ld e,(hl)			;4a6c   ; la de volumen
	inc hl			;4a6d
	ld d,(hl)			;4a6e
	inc hl			;4a6f
	ld a,(de)			;4a70
	inc de			;4a71
	ld (ix+01bh),e		;4a72   ; canal +0x1B env. de volumen (bajo)
	ld (ix+01ch),d		;4a75   ; canal +0x1C env. de volumen (alto)
	push hl			;4a78
	ld e,a			;4a79   ; DE = A con su signo
	rla			;4a7a
	sbc a,a			;4a7b
	ld d,a			;4a7c
	ld hl,054c9h		;4a7d   ; sus saltos
	add hl,de			;4a80
	ld a,(hl)			;4a81
	ld (ix+025h),a		;4a82   ; canal +0x25 salto de volumen al soltar (bajo)
	inc hl			;4a85
	ld a,(hl)			;4a86
	ld (ix+026h),a		;4a87   ; canal +0x26 salto de volumen al soltar (alto)
	pop hl			;4a8a
	ret			;4a8b
psg_ruido_on:		; El canal con ruido (registro 7)
	set 0,b		;4a8c   ; ruido: bits 3-5 del registro 7
	ld d,038h		;4a8e
	jr L_4A96		;4a90
psg_ruido_off:		; El canal sin ruido (registro 7)
	res 0,b		;4a92   ; tono: bits 0-2
	ld d,007h		;4a94
L_4A96:
	ld a,(ix+002h)		;4a96   ; el canal 0-2
	add a,0f7h		;4a99
	ld e,a			;4a9b
	ld a,d			;4a9c
	push af			;4a9d
	ld a,e			;4a9e
	or a			;4a9f
	ld d,009h		;4aa0   ; el bit de ese canal
	jr z,L_4AAB		;4aa2
	rlc d		;4aa4
	dec a			;4aa6
	jr z,L_4AAB		;4aa7
	rlc d		;4aa9
L_4AAB:
	ld e,d			;4aab
	ld a,(0491dh)		;4aac   ; el registro 7
	or e			;4aaf
	ld d,a			;4ab0
	pop af			;4ab1
	and e			;4ab2   ; se cambia ese bit
	cpl			;4ab3
	and d			;4ab4
	ld (0491dh),a		;4ab5   ; 0x491D registro 7 del PSG
	ld d,a			;4ab8
	ld e,007h		;4ab9   ; registro 7
	jp psg_escribe		;4abb   ; psg_escribe: Registro E del PSG = D (WRTPSG)
psg_callar:		; Registros 8, 9 y 10 a 0 y el 7 sin tono ni ruido
	ld de,00008h		;4abe   ; registro 8 = 0
	call psg_escribe		;4ac1   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	inc e			;4ac4   ; registro 9 = 0
	call psg_escribe		;4ac5   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	inc e			;4ac8   ; registro 10 = 0
	call psg_escribe		;4ac9   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	ld a,(0491dh)		;4acc   ; registro 7: sin tono ni ruido
	and 0c0h		;4acf
	or 038h		;4ad1
	ld (0491dh),a		;4ad3   ; 0x491D registro 7 del PSG
	ld d,a			;4ad6
	jp psg_escribe		;4ad7   ; psg_escribe: Registro E del PSG = D (WRTPSG)

; ----------------------------------------------------------------------
; DATOS psg_tablas: (cartucho) Tablas del PSG: periodos de las notas (1AAA en
;   adelante), la escalera de octavas (1B9A) e instrumentos
;   0x4ada..0x4d1a  (576 bytes)
DATA_psg_tablas:
	defb 000h,015h,001h,015h,002h,015h,003h,015h,004h,015h,005h,015h,006h,015h,007h,015h	; 4ada  ................
	defb 008h,015h,009h,015h,00ah,015h,00bh,015h,000h,012h,001h,012h,002h,012h,003h,012h	; 4aea  ................
	defb 004h,012h,005h,012h,006h,012h,007h,012h,008h,012h,009h,012h,00ah,012h,00bh,012h	; 4afa  ................
	defb 000h,00fh,001h,00fh,002h,00fh,003h,00fh,004h,00fh,005h,00fh,006h,00fh,007h,00fh	; 4b0a  ................
	defb 008h,00fh,009h,00fh,00ah,00fh,00bh,00fh,000h,00ch,001h,00ch,002h,00ch,003h,00ch	; 4b1a  ................
	defb 004h,00ch,005h,00ch,006h,00ch,007h,00ch,008h,00ch,009h,00ch,00ah,00ch,00bh,00ch	; 4b2a  ................
	defb 000h,009h,001h,009h,002h,009h,003h,009h,004h,009h,005h,009h,006h,009h,007h,009h	; 4b3a  ................
	defb 008h,009h,009h,009h,00ah,009h,00bh,009h,000h,006h,001h,006h,002h,006h,003h,006h	; 4b4a  ................
	defb 004h,006h,005h,006h,006h,006h,007h,006h,008h,006h,009h,006h,00ah,006h,00bh,006h	; 4b5a  ................
	defb 000h,003h,001h,003h,002h,003h,003h,003h,004h,003h,005h,003h,006h,003h,007h,003h	; 4b6a  ................
	defb 008h,003h,009h,003h,00ah,003h,00bh,003h,000h,000h,001h,000h,002h,000h,003h,000h	; 4b7a  ................
	defb 004h,000h,005h,000h,006h,000h,007h,000h,008h,000h,009h,000h,00ah,000h,00bh,000h	; 4b8a  ................
	defb 05ch,00dh,050h,00dh,044h,00dh,038h,00dh,02bh,00dh,01fh,00dh,013h,00dh,007h,00dh	; 4b9a  \.P.D.8.+.......
	defb 0fbh,00ch,0efh,00ch,0e3h,00ch,0d7h,00ch,0cbh,00ch,0c0h,00ch,0b4h,00ch,0a8h,00ch	; 4baa  ................
	defb 09dh,00ch,091h,00ch,085h,00ch,07ah,00ch,06eh,00ch,063h,00ch,057h,00ch,04ch,00ch	; 4bba  ......z.n.c.W.L.
	defb 041h,00ch,035h,00ch,02ah,00ch,01fh,00ch,014h,00ch,008h,00ch,0fdh,00bh,0f2h,00bh	; 4bca  A.5.*...........
	defb 0e7h,00bh,0dch,00bh,0d1h,00bh,0c6h,00bh,0bch,00bh,0b1h,00bh,0a6h,00bh,09bh,00bh	; 4bda  ................
	defb 091h,00bh,086h,00bh,07bh,00bh,071h,00bh,066h,00bh,05ch,00bh,051h,00bh,047h,00bh	; 4bea  ....{.q.f.\.Q.G.
	defb 03ch,00bh,032h,00bh,028h,00bh,01dh,00bh,013h,00bh,009h,00bh,0ffh,00ah,0f4h,00ah	; 4bfa  <.2.(...........
	defb 0eah,00ah,0e0h,00ah,0d6h,00ah,0cch,00ah,0c2h,00ah,0b8h,00ah,0afh,00ah,0a5h,00ah	; 4c0a  ................
	defb 09bh,00ah,091h,00ah,087h,00ah,07eh,00ah,074h,00ah,06ah,00ah,061h,00ah,057h,00ah	; 4c1a  ......~.t.j.a.W.
	defb 04eh,00ah,044h,00ah,03bh,00ah,031h,00ah,028h,00ah,01eh,00ah,015h,00ah,00ch,00ah	; 4c2a  N.D...1.(.......
	defb 002h,00ah,0f9h,009h,0f0h,009h,0e7h,009h,0deh,009h,0d5h,009h,0cch,009h,0c3h,009h	; 4c3a  ................
	defb 0bah,009h,0b1h,009h,0a8h,009h,09fh,009h,096h,009h,08dh,009h,084h,009h,07bh,009h	; 4c4a  ..............{.
	defb 073h,009h,06ah,009h,061h,009h,059h,009h,050h,009h,047h,009h,03fh,009h,036h,009h	; 4c5a  s.j.a.Y.P.G.?.6.
	defb 02eh,009h,025h,009h,01dh,009h,014h,009h,00ch,009h,004h,009h,0fbh,008h,0f3h,008h	; 4c6a  ..%.............
	defb 0ebh,008h,0e3h,008h,0dah,008h,0d2h,008h,0cah,008h,0c2h,008h,0bah,008h,0b2h,008h	; 4c7a  ................
	defb 0aah,008h,0a2h,008h,09ah,008h,092h,008h,08ah,008h,082h,008h,07ah,008h,073h,008h	; 4c8a  ............z.s.
	defb 06bh,008h,063h,008h,05bh,008h,054h,008h,04ch,008h,044h,008h,03dh,008h,035h,008h	; 4c9a  k.c.[.T.L.D.=.5.
	defb 02dh,008h,026h,008h,01eh,008h,017h,008h,00fh,008h,008h,008h,001h,008h,0f9h,007h	; 4caa  -.&.............
	defb 0f2h,007h,0ebh,007h,0e3h,007h,0dch,007h,0d5h,007h,0cdh,007h,0c6h,007h,0bfh,007h	; 4cba  ................
	defb 0b8h,007h,0b1h,007h,0aah,007h,0a3h,007h,09ch,007h,095h,007h,08eh,007h,087h,007h	; 4cca  ................
	defb 080h,007h,079h,007h,072h,007h,06bh,007h,064h,007h,05dh,007h,057h,007h,050h,007h	; 4cda  ..y.r.k.d.].W.P.
	defb 049h,007h,042h,007h,03ch,007h,035h,007h,02eh,007h,028h,007h,021h,007h,01ah,007h	; 4cea  I.B.<.5...(.!...
	defb 014h,007h,00dh,007h,007h,007h,000h,007h,0fah,006h,0f4h,006h,0edh,006h,0e7h,006h	; 4cfa  ................
	defb 0e0h,006h,0dah,006h,0d4h,006h,0cdh,006h,0c7h,006h,0c1h,006h,0bbh,006h,0b4h,006h	; 4d0a  ................

; ----------------------------------------------------------------------
; DATOS fm_ritmo: (cartucho) Variables del FM: 4D1A-1D1C volumenes de la
;   bateria, 4D1D el registro 0x0E (modo ritmo)
;   0x4d1a..0x4d23  (9 bytes)
DATA_fm_ritmo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4d1a  .........

; ======================================================================
; CODIGO 0x4d23..0x50b0  (909 bytes)
; ======================================================================


fm_parar:		; Los 9 canales de FM a cero y el FM callado
	xor a			;4d23   ; sin modo ritmo
	ld (04d1dh),a		;4d24   ; 0x4D1D registro 0x0E del OPLL (ritmo)
	ld hl,0466ah		;4d27   ; los 9 de FM
	ld b,009h		;4d2a
L_4D2C:
	push bc			;4d2c
	ld e,(hl)			;4d2d   ; DE = la palabra de (HL)
	inc hl			;4d2e
	ld d,(hl)			;4d2f
	inc hl			;4d30
	push de			;4d31   ; IX = la ficha
	pop ix		;4d32
	ld c,(ix+000h)		;4d34   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld b,000h		;4d37
	call env_cero		;4d39   ; env_cero: Envolvente de tono del canal a cero
	ld (ix+000h),c		;4d3c   ; canal +0x00 estado (5 activo, 6 nota fuera, 4 silencio, 3 env. tono, 1 tabla de notas, 0 env. en marcha)
	ld (ix+001h),b		;4d3f   ; canal +0x01 marcas de repintar (7 nota nueva, 6 soltar, 5 instrumento, 4 volumen, 3 tono)
	pop bc			;4d42
	djnz L_4D2C		;4d43
	jp fm_callar		;4d45   ; fm_callar: Los 9 canales de FM sin nota (registros 0x20-0x28) y la bateria callada

; ----------------------------------------------------------------------
; ===== Un canal de FM a sus registros =====
; ----------------------------------------------------------------------
fm_canal:		; (cambiada en el disco) El canal de FM (IX) a los registros del OPLL: instrumento, volumen (0x30 + canal), tono y nota (0x10/0x20 + canal); en modo ritmo los canales 6-8 son la bateria
	bit 7,b		;4d48   ; nota nueva?
	jp z,L_4D84		;4d4a
	bit 5,b		;4d4d   ; instrumento por mandar?
	jp z,L_4D63		;4d4f
	res 5,b		;4d52   ; instrumento por mandar: no
	res 1,c		;4d54   ; tabla de notas: no
	bit 6,c		;4d56   ; sin nota (silencio)?
	ld a,(ix+007h)		;4d58   ; el instrumento
	jr z,L_4D60		;4d5b
	ld a,(ix+00eh)		;4d5d   ; sin nota: el del efecto
L_4D60:
	call instrumento_fm		;4d60   ; instrumento_fm: (cambiada en el disco) El instrumento A del FM
L_4D63:
	bit 1,c		;4d63   ; con tabla de notas?
	jr z,L_4D81		;4d65
	ld l,(ix+00fh)		;4d67   ; canal +0x0F tabla de notas (bajo)
	ld h,(ix+010h)		;4d6a   ; canal +0x10 tabla de notas (alto)
	ld a,(ix+00bh)		;4d6d   ; canal +0x0B nota
	sub (hl)			;4d70
	inc hl			;4d71
	add a,a			;4d72
	add a,l			;4d73
	ld l,a			;4d74
	jr nc,L_4D78		;4d75
	inc h			;4d77
L_4D78:
	ld a,(hl)			;4d78
	ld (ix+00bh),a		;4d79   ; canal +0x0B nota
	inc hl			;4d7c
	ld a,(hl)			;4d7d
	call instrumento_fm		;4d7e   ; instrumento_fm: (cambiada en el disco) El instrumento A del FM
L_4D81:
	call env_tono_empieza		;4d81   ; env_tono_empieza: Empieza la envolvente de tono del canal (si tiene)
L_4D84:
	bit 0,c		;4d84   ; envolvente de tono en curso?
	call nz,env_tono_paso		;4d86   ; env_tono_paso: Un paso de la envolvente de tono
	bit 4,b		;4d89   ; volumen por mandar?
	jp z,L_4E2F		;4d8b
	res 4,b		;4d8e   ; volumen por mandar: no
	ld a,(04d1dh)		;4d90   ; modo ritmo?
	and 020h		;4d93
	jr z,L_4DA5		;4d95
	ld a,(ix+002h)		;4d97   ; los canales 6-8 son la bateria
	cp 006h		;4d9a
	jr c,L_4DAA		;4d9c
	bit 1,b		;4d9e   ; envolvente del PSG / bateria?
	jr nz,L_4DAA		;4da0
	jp L_4E2F		;4da2
L_4DA5:
	bit 1,b		;4da5   ; envolvente del PSG / bateria?
	jp nz,L_4E2F		;4da7
L_4DAA:
	bit 6,c		;4daa   ; sin nota: volumen 0x15
	ld d,015h		;4dac
	jr nz,L_4DB8		;4dae
	ld a,(ix+00ah)		;4db0   ; octava * 2 + volumen
	add a,a			;4db3
	add a,(ix+008h)		;4db4   ; canal +0x08 volumen
	ld d,a			;4db7
L_4DB8:
	ld a,(04442h)		;4db8   ; + el volumen general
	add a,d			;4dbb
	bit 1,b		;4dbc   ; envolvente del PSG / bateria?
	jr nz,L_4DDC		;4dbe
	add a,(ix+01bh)		;4dc0   ; + la envolvente
	ld d,a			;4dc3
	ld a,033h		;4dc4   ; al reves: 0x33 - volumen (0 suena mas en el OPLL)
	sub d			;4dc6
	cp 010h		;4dc7
	jr c,L_4DCD		;4dc9
	ld a,00fh		;4dcb
L_4DCD:
	or (ix+01ch)		;4dcd   ; con el instrumento
	ld d,a			;4dd0
	ld a,(ix+002h)		;4dd1   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	add a,030h		;4dd4
	ld e,a			;4dd6
	call fm_escribe		;4dd7   ; registro 0x30 + canal: instrumento y volumen
	jr L_4E2F		;4dda
L_4DDC:
	ld d,a			;4ddc   ; (cartucho) bateria: cada instrumento de la bateria (20B6)
	ld e,(ix+01dh)		;4ddd   ; canal +0x1D paso de la env. de volumen (bajo)
	ld hl,050b6h		;4de0
	ld a,(hl)			;4de3
L_4DE4:
	rr e		;4de4   ; este instrumento de la bateria lo toca el canal?
	jr nc,L_4E24		;4de6
	inc hl			;4de8   ; la direccion de su volumen
	push de			;4de9
	ld e,a			;4dea
	ld a,(hl)			;4deb
	inc hl			;4dec
	push hl			;4ded
	ld h,(hl)			;4dee
	ld l,a			;4def
	ld a,(hl)			;4df0   ; + el volumen del canal
	add a,d			;4df1
	ld d,a			;4df2
	ld a,033h		;4df3   ; al reves (0x33 - volumen), hasta 15
	sub d			;4df5
	ld d,a			;4df6
	cp 010h		;4df7
	jr c,L_4DFD		;4df9
	ld d,00fh		;4dfb
L_4DFD:
	pop hl			;4dfd   ; la direccion de su registro
	inc hl			;4dfe
	ld a,(hl)			;4dff
	inc hl			;4e00
	push hl			;4e01
	ld h,(hl)			;4e02
	ld l,a			;4e03
	bit 7,e		;4e04   ; nibble alto o bajo del registro
	jr z,L_4E17		;4e06
	ld a,d			;4e08   ; alto: el volumen arriba
	rlca			;4e09
	rlca			;4e0a
	rlca			;4e0b
	rlca			;4e0c
	ld d,a			;4e0d
	ld a,(hl)			;4e0e
	and 00fh		;4e0f
	or d			;4e11
	ld (hl),a			;4e12
	res 7,e		;4e13
	jr L_4E1C		;4e15
L_4E17:
	ld a,(hl)			;4e17   ; bajo
	and 0f0h		;4e18
	or d			;4e1a
	ld (hl),a			;4e1b
L_4E1C:
	call fm_escribe		;4e1c   ; al OPLL
	pop hl			;4e1f
	inc hl			;4e20
	pop de			;4e21
	jr L_4E2B		;4e22
L_4E24:
	ld a,005h		;4e24   ; el siguiente instrumento de la bateria (5 bytes)
	add a,l			;4e26
	ld l,a			;4e27
	jr nc,L_4E2B		;4e28
	inc h			;4e2a
L_4E2B:
	ld a,(hl)			;4e2b   ; hasta un 0
	or a			;4e2c
	jr nz,L_4DE4		;4e2d
L_4E2F:
	bit 3,b		;4e2f   ; tono o nota por mandar?
	jr nz,L_4E3C		;4e31
	bit 7,b		;4e33   ; nota nueva por mandar?
	jr nz,L_4E3C		;4e35
	bit 6,b		;4e37   ; soltar la nota?
	jp z,L_4F17		;4e39
L_4E3C:
	res 3,b		;4e3c   ; tono por mandar: no
	ld a,(04d1dh)		;4e3e   ; 0x4D1D registro 0x0E del OPLL (ritmo)
	and 020h		;4e41
	jr z,L_4E7D		;4e43
	ld a,(ix+002h)		;4e45   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	cp 006h		;4e48
	jr c,L_4E76		;4e4a
	bit 1,b		;4e4c   ; envolvente del PSG / bateria?
	jr z,L_4E54		;4e4e
	bit 0,b		;4e50   ; ruido?
	jr nz,L_4E8A		;4e52
L_4E54:
	ld a,(ix+002h)		;4e54   ; (cartucho) bateria: su tono fijo (20A4)
	add a,a			;4e57   ; HL = tabla + 2 * A
	add a,0a4h		;4e58
	ld l,a			;4e5a
	adc a,050h		;4e5b
	sub l			;4e5d
	ld h,a			;4e5e
	ld a,(hl)			;4e5f   ; HL = la palabra de (HL)
	inc hl			;4e60
	ld h,(hl)			;4e61
	ld l,a			;4e62
	bit 1,b		;4e63   ; envolvente del PSG / bateria?
	jr nz,L_4E6D		;4e65
	res 7,b		;4e67   ; nota nueva por mandar: no
	res 6,b		;4e69   ; soltar la nota: no
	res 2,b		;4e6b   ; envolvente de volumen en curso: no
L_4E6D:
	ld a,(ix+002h)		;4e6d   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	add a,020h		;4e70
	ld e,a			;4e72
	jp L_4F0B		;4e73
L_4E76:
	bit 1,b		;4e76   ; envolvente del PSG / bateria?
	jr z,L_4E8A		;4e78
	jp L_4F17		;4e7a
L_4E7D:
	bit 1,b		;4e7d   ; envolvente del PSG / bateria?
	jr z,L_4E8A		;4e7f
	res 7,b		;4e81   ; nota nueva por mandar: no
	res 6,b		;4e83   ; soltar la nota: no
	res 2,b		;4e85   ; envolvente de volumen en curso: no
	jp L_4F17		;4e87
L_4E8A:
	bit 6,c		;4e8a   ; la nota
	ld a,03ch		;4e8c
	jr nz,L_4E93		;4e8e
	ld a,(ix+00bh)		;4e90   ; canal +0x0B nota
L_4E93:
	add a,(ix+01ah)		;4e93   ; + el desplazamiento
	jp p,L_4E9E		;4e96
	jp po,L_4EA6		;4e99
	jr L_4EAB		;4e9c
L_4E9E:
	cp 012h		;4e9e
	jr c,L_4EAB		;4ea0
	cp 072h		;4ea2
	jr c,L_4EB0		;4ea4
L_4EA6:
	ld hl,00fe6h		;4ea6   ; la mas grave
	jr L_4EDD		;4ea9
L_4EAB:
	ld hl,000f4h		;4eab   ; la mas aguda
	jr L_4EDD		;4eae
L_4EB0:
	add a,a			;4eb0   ; la tabla de tonos del FM
	add a,0b6h		;4eb1
	ld l,a			;4eb3
	adc a,050h		;4eb4
	sub l			;4eb6
	ld h,a			;4eb7
	ld a,(ix+019h)		;4eb8   ; canal +0x19 desplazamiento del tono (bajo)
	and 0f0h		;4ebb
	or (hl)			;4ebd
	rlca			;4ebe
	rlca			;4ebf
	rlca			;4ec0
	rlca			;4ec1
	ld e,a			;4ec2
	ld d,000h		;4ec3
	inc hl			;4ec5
	ld a,(hl)			;4ec6
	ld hl,0519ah		;4ec7
	add hl,de			;4eca
	add hl,de			;4ecb
	ld e,(hl)			;4ecc   ; DE = la palabra de (HL)
	inc hl			;4ecd
	ld d,(hl)			;4ece
	ex de,hl			;4ecf
	or h			;4ed0
	bit 1,c		;4ed1   ; tabla de notas?
	jr nz,L_4EDC		;4ed3
	bit 6,c		;4ed5   ; sin nota (silencio)?
	jr nz,L_4EDC		;4ed7
	or (ix+01eh)		;4ed9   ; con el bit de ruido... (sostener)
L_4EDC:
	ld h,a			;4edc
L_4EDD:
	ld a,(ix+002h)		;4edd   ; registro 0x20 + canal
	add a,020h		;4ee0
	ld e,a			;4ee2
	bit 1,b		;4ee3   ; envolvente del PSG / bateria?
	jr nz,L_4F0B		;4ee5
	bit 7,b		;4ee7   ; nota nueva: primero apagada y luego encendida
	jr z,L_4EFB		;4ee9
	res 7,b		;4eeb   ; nota nueva por mandar: no
	res 6,b		;4eed   ; soltar la nota: no
	bit 2,b		;4eef   ; envolvente de volumen en curso?
	jr z,L_4EF7		;4ef1
	ld d,h			;4ef3
	call fm_escribe		;4ef4   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
L_4EF7:
	set 2,b		;4ef7   ; envolvente de volumen en curso: si
	jr L_4F09		;4ef9
L_4EFB:
	bit 6,b		;4efb   ; soltar la nota?
	jr z,L_4F05		;4efd
	res 6,b		;4eff   ; soltar la nota: no
	res 2,b		;4f01   ; envolvente de volumen en curso: no
	jr L_4F0B		;4f03
L_4F05:
	bit 2,b		;4f05   ; envolvente de volumen en curso?
	jr z,L_4F0B		;4f07
L_4F09:
	set 4,h		;4f09   ; la nota encendida (bit 4)
L_4F0B:
	ld d,h			;4f0b
	call fm_escribe		;4f0c   ; registro 0x20 + canal: octava, nota encendida y el bit alto del tono
	ld a,e			;4f0f   ; registro 0x10 + canal
	add a,0f0h		;4f10
	ld e,a			;4f12
	ld d,l			;4f13
	call fm_escribe		;4f14   ; registro 0x10 + canal: el tono
L_4F17:
	ld a,(04d1dh)		;4f17   ; modo ritmo?
	and 020h		;4f1a
	ret z			;4f1c
	bit 1,b		;4f1d   ; envolvente del PSG / bateria?
	ret z			;4f1f
	ld l,(ix+01dh)		;4f20   ; los instrumentos de la bateria del canal
	ld e,00eh		;4f23
	bit 7,b		;4f25   ; nota nueva por mandar?
	jr z,L_4F39		;4f27
	res 7,b		;4f29   ; nota nueva por mandar: no
	res 6,b		;4f2b   ; soltar la nota: no
	ld a,(04d1dh)		;4f2d   ; 0x4D1D registro 0x0E del OPLL (ritmo)
	or l			;4f30
	xor l			;4f31
	ld d,a			;4f32
	call fm_escribe		;4f33   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	or l			;4f36
	jr L_4F43		;4f37
L_4F39:
	bit 6,b		;4f39   ; soltar la nota?
	ret z			;4f3b
	res 6,b		;4f3c   ; soltar la nota: no
	ld a,(04d1dh)		;4f3e   ; 0x4D1D registro 0x0E del OPLL (ritmo)
	or l			;4f41
	xor l			;4f42
L_4F43:
	ld d,a			;4f43
	ld (04d1dh),a		;4f44   ; 0x4D1D registro 0x0E del OPLL (ritmo)
	jp fm_escribe		;4f47   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
instrumento_fm:		; (cambiada en el disco) (cartucho) El instrumento A del FM: de los de serie (nibble alto) o uno propio de 8 bytes (2879) a los registros 0-7; o la bateria (modo ritmo)
	ld l,a			;4f4a   ; la ficha del instrumento: 5727 + 4 * A
	ld h,000h		;4f4b
	add hl,hl			;4f4d
	add hl,hl			;4f4e
	ld de,05727h		;4f4f
	add hl,de			;4f52
	ld e,(hl)			;4f53   ; DE = la palabra de (HL)
	inc hl			;4f54
	ld d,(hl)			;4f55
	inc hl			;4f56
	ld a,e			;4f57   ; 1: tabla de notas
	dec a			;4f58
	or d			;4f59
	jr nz,L_4F68		;4f5a
	set 1,c		;4f5c   ; tabla de notas: si
	ld a,(hl)			;4f5e
	ld (ix+00fh),a		;4f5f   ; canal +0x0F tabla de notas (bajo)
	inc hl			;4f62
	ld a,(hl)			;4f63
	ld (ix+010h),a		;4f64   ; canal +0x10 tabla de notas (alto)
	ret			;4f67
L_4F68:
	ld (ix+011h),e		;4f68   ; la envolvente de tono
	ld (ix+012h),d		;4f6b   ; canal +0x12 env. de tono (alto)
	ld a,(hl)			;4f6e   ; el instrumento del OPLL (nibble alto) y el volumen
	ld e,a			;4f6f
	and 00fh		;4f70
	ld (ix+01bh),a		;4f72   ; canal +0x1B env. de volumen (bajo)
	xor e			;4f75
	jr nz,L_4F96		;4f76   ; uno de serie
	inc hl			;4f78
	ld a,(hl)			;4f79
	bit 7,a		;4f7a   ; bit 7: bateria
	jr nz,L_4F9C		;4f7c
	ld l,a			;4f7e   ; (cartucho) propio: 8 bytes desde 2879 + 8 * n
	ld h,000h		;4f7f
	add hl,hl			;4f81
	add hl,hl			;4f82
	add hl,hl			;4f83
	ld de,05879h		;4f84
	add hl,de			;4f87
	ld e,000h		;4f88
L_4F8A:
	ld d,(hl)			;4f8a   ; a los registros 0-7 del OPLL
	inc hl			;4f8b
	call fm_escribe		;4f8c   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;4f8f
	ld a,e			;4f90
	cp 008h		;4f91
	jr c,L_4F8A		;4f93
	xor a			;4f95
L_4F96:
	ld (ix+01ch),a		;4f96   ; canal +0x1C env. de volumen (alto)
	jp fm_ritmo_off		;4f99   ; fm_ritmo_off: Sale del modo ritmo
L_4F9C:
	push af			;4f9c   ; bateria
	call fm_ritmo_on		;4f9d   ; fm_ritmo_on: Modo ritmo del OPLL (registro 0x0E = 0x20) con los tonos de la bateria
	pop af			;4fa0
	add a,a			;4fa1   ; HL = tabla + 2 * A
	add a,089h		;4fa2
	ld l,a			;4fa4
	adc a,058h		;4fa5
	sub l			;4fa7
	ld h,a			;4fa8
	ld e,(hl)			;4fa9
	push hl			;4faa
	ld hl,050d0h		;4fab
	ld d,005h		;4fae
L_4FB0:
	rr e		;4fb0
	jr nc,L_4FC3		;4fb2
	push hl			;4fb4
	ld a,(hl)			;4fb5   ; HL = la palabra de (HL)
	inc hl			;4fb6
	ld h,(hl)			;4fb7
	ld l,a			;4fb8
	ld a,(hl)			;4fb9   ; HL = la palabra de (HL)
	inc hl			;4fba
	ld h,(hl)			;4fbb
	ld l,a			;4fbc
	inc hl			;4fbd
	set 3,(hl)		;4fbe
	res 0,(hl)		;4fc0
	pop hl			;4fc2
L_4FC3:
	inc hl			;4fc3   ; el siguiente (2 bytes)
	inc hl			;4fc4
	dec d			;4fc5   ; los 5 de la bateria
	jr nz,L_4FB0		;4fc6
	pop hl			;4fc8
	ld a,(hl)			;4fc9   ; que instrumentos toca este canal
	inc hl			;4fca
	srl b		;4fcb
	rla			;4fcd
	rl b		;4fce
	rra			;4fd0
	ld (ix+01dh),a		;4fd1   ; los instrumentos de la bateria
	ld e,a			;4fd4
	ld a,(hl)			;4fd5   ; sus volumenes (nibbles)
	ld hl,04d1dh		;4fd6   ; 0x4D1D registro 0x0E del OPLL (ritmo)
L_4FD9:
	inc hl			;4fd9   ; el sitio de ese instrumento
	rr e		;4fda
	jr nc,L_4FD9		;4fdc
	ld d,a			;4fde   ; nibble bajo
	and 00fh		;4fdf
	ld (hl),a			;4fe1
	xor d			;4fe2   ; queda el alto?
	ret z			;4fe3
	rrca			;4fe4   ; al nibble bajo
	rrca			;4fe5
	rrca			;4fe6
	rrca			;4fe7
	jr L_4FD9		;4fe8
fm_ritmo_on:		; Modo ritmo del OPLL (registro 0x0E = 0x20) con los tonos de la bateria
	bit 1,b		;4fea   ; ya en modo ritmo?
	jr nz,L_5002		;4fec
	set 1,b		;4fee   ; envolvente del PSG / bateria: si
	ld a,(ix+002h)		;4ff0   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	add a,030h		;4ff3
	ld e,a			;4ff5
	ld d,0ffh		;4ff6   ; el canal callado
	call fm_escribe		;4ff8   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc d			;4ffb
	add a,0f0h		;4ffc
	ld e,a			;4ffe
	call fm_escribe		;4fff   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
L_5002:
	ld a,(04d1dh)		;5002   ; 0x4D1D registro 0x0E del OPLL (ritmo)
	and 020h		;5005
	ret nz			;5007
	ld d,0ffh		;5008   ; los tonos de la bateria
	ld hl,04d1ah		;500a
	ld (hl),d			;500d
	inc hl			;500e
	ld (hl),d			;500f
	inc hl			;5010
	ld (hl),d			;5011
	ld e,036h		;5012   ; registros 0x36-0x38: volumenes
	call fm_escribe		;5014   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;5017
	call fm_escribe		;5018   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;501b
	call fm_escribe		;501c   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc d			;501f
	ld e,026h		;5020   ; registros 0x26-0x28: notas
	call fm_escribe		;5022   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;5025
	call fm_escribe		;5026   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;5029
	call fm_escribe		;502a   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	ld a,020h		;502d   ; registro 0x0E = 0x20: modo ritmo
	ld (04d1dh),a		;502f   ; 0x4D1D registro 0x0E del OPLL (ritmo)
	ld d,a			;5032
	ld e,00eh		;5033
	jp fm_escribe		;5035   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
fm_ritmo_off:		; Sale del modo ritmo
	bit 1,b		;5038   ; envolvente del PSG / bateria?
	jr z,L_504F		;503a
	res 1,b		;503c   ; envolvente del PSG / bateria: no
	ld a,(04d1dh)		;503e   ; se quitan los de este canal
	ld e,(ix+01dh)		;5041   ; canal +0x1D paso de la env. de volumen (bajo)
	or e			;5044
	xor e			;5045
	ld (04d1dh),a		;5046   ; 0x4D1D registro 0x0E del OPLL (ritmo)
	ld d,a			;5049
	ld e,00eh		;504a
	call fm_escribe		;504c   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
L_504F:
	ld a,(ix+002h)		;504f   ; canal +0x02 numero de canal (0-8 FM, 9-11 PSG)
	cp 006h		;5052
	ret c			;5054
	ld a,(04d1dh)		;5055   ; los canales 6-8 vuelven a ser normales
	and 020h		;5058
	ret z			;505a
	ld d,0ffh		;505b   ; volumenes al minimo
	ld e,036h		;505d
	call fm_escribe		;505f   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;5062
	call fm_escribe		;5063   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc e			;5066
	call fm_escribe		;5067   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	xor a			;506a   ; registro 0x0E = 0: sin modo ritmo
	ld (04d1dh),a		;506b   ; 0x4D1D registro 0x0E del OPLL (ritmo)
	ld d,a			;506e
	ld e,00eh		;506f
	jp fm_escribe		;5071   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
fm_callar:		; Los 9 canales de FM sin nota (registros 0x20-0x28) y la bateria callada
	ld hl,0466ah		;5074   ; los 9 canales
	ld de,00030h		;5077
L_507A:
	ld c,(hl)			;507a
	inc hl			;507b
	ld b,(hl)			;507c
	inc hl			;507d
	inc bc			;507e
	ld a,(bc)			;507f   ; sin nota ligada
	and 0fbh		;5080
	ld (bc),a			;5082
	dec d			;5083   ; registro 0x30 + canal: volumen minimo
	call fm_escribe		;5084   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	inc d			;5087
	ld a,e			;5088
	add a,0f0h		;5089   ; 0x20 + canal: nota apagada
	ld e,a			;508b
	call fm_escribe		;508c   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	add a,0f0h		;508f   ; 0x10 + canal: tono 0
	ld e,a			;5091
	call fm_escribe		;5092   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)
	add a,021h		;5095
	ld e,a			;5097
	cp 039h		;5098
	jr c,L_507A		;509a
	ld hl,04d1ah		;509c   ; la bateria
	xor a			;509f
	ld (hl),a			;50a0
	inc hl			;50a1
	ld (hl),a			;50a2
	inc hl			;50a3
	ld (hl),a			;50a4
	inc hl			;50a5
	ld a,(hl)			;50a6   ; el modo ritmo como estaba, sin instrumentos
	and 020h		;50a7
	ld (hl),a			;50a9
	ld d,a			;50aa
	ld e,00eh		;50ab
	jp fm_escribe		;50ad   ; fm_escribe: Registro E del OPLL = D (puertos 0x7C y 0x7D, con esperas)

; ----------------------------------------------------------------------
; DATOS fm_tablas: (cartucho) Tablas del FM: la bateria (20B6, 20D0), los
;   tonos de las notas (21B6) y las octavas (219A)
;   0x50b0..0x531a  (618 bytes)
DATA_fm_tablas:
	defb 020h,005h,050h,005h,0c0h,001h,0b7h,01eh,04dh,01bh,04dh,038h,01fh,04dh,01ch,04dh	; 50b0   .P.....M.M8.M.M
	defb 0b8h,020h,04dh,01ch,04dh,037h,021h,04dh,01bh,04dh,036h,022h,04dh,01ah,04dh,000h	; 50c0  . M.M7!M.M6"M.M.
	defb 078h,046h,07ah,046h,07ah,046h,078h,046h,076h,046h,000h,000h,001h,000h,002h,000h	; 50d0  xFzFzFxFvF......
	defb 003h,000h,004h,000h,005h,000h,006h,000h,007h,000h,008h,000h,009h,000h,00ah,000h	; 50e0  ................
	defb 00bh,000h,000h,002h,001h,002h,002h,002h,003h,002h,004h,002h,005h,002h,006h,002h	; 50f0  ................
	defb 007h,002h,008h,002h,009h,002h,00ah,002h,00bh,002h,000h,004h,001h,004h,002h,004h	; 5100  ................
	defb 003h,004h,004h,004h,005h,004h,006h,004h,007h,004h,008h,004h,009h,004h,00ah,004h	; 5110  ................
	defb 00bh,004h,000h,006h,001h,006h,002h,006h,003h,006h,004h,006h,005h,006h,006h,006h	; 5120  ................
	defb 007h,006h,008h,006h,009h,006h,00ah,006h,00bh,006h,000h,008h,001h,008h,002h,008h	; 5130  ................
	defb 003h,008h,004h,008h,005h,008h,006h,008h,007h,008h,008h,008h,009h,008h,00ah,008h	; 5140  ................
	defb 00bh,008h,000h,00ah,001h,00ah,002h,00ah,003h,00ah,004h,00ah,005h,00ah,006h,00ah	; 5150  ................
	defb 007h,00ah,008h,00ah,009h,00ah,00ah,00ah,00bh,00ah,000h,00ch,001h,00ch,002h,00ch	; 5160  ................
	defb 003h,00ch,004h,00ch,005h,00ch,006h,00ch,007h,00ch,008h,00ch,009h,00ch,00ah,00ch	; 5170  ................
	defb 00bh,00ch,000h,00eh,001h,00eh,002h,00eh,003h,00eh,004h,00eh,005h,00eh,006h,00eh	; 5180  ................
	defb 007h,00eh,008h,00eh,009h,00eh,00ah,00eh,00bh,00eh,0f4h,000h,0f5h,000h,0f6h,000h	; 5190  ................
	defb 0f7h,000h,0f7h,000h,0f8h,000h,0f9h,000h,0fah,000h,0fbh,000h,0fch,000h,0fdh,000h	; 51a0  ................
	defb 0feh,000h,0ffh,000h,000h,001h,001h,001h,001h,001h,002h,001h,003h,001h,004h,001h	; 51b0  ................
	defb 005h,001h,006h,001h,007h,001h,008h,001h,009h,001h,00ah,001h,00bh,001h,00ch,001h	; 51c0  ................
	defb 00dh,001h,00eh,001h,00fh,001h,010h,001h,011h,001h,012h,001h,013h,001h,014h,001h	; 51d0  ................
	defb 015h,001h,016h,001h,017h,001h,018h,001h,019h,001h,01ah,001h,01bh,001h,01ch,001h	; 51e0  ................
	defb 01dh,001h,01eh,001h,01fh,001h,020h,001h,021h,001h,022h,001h,023h,001h,024h,001h	; 51f0  ...... .!.".#.$.
	defb 025h,001h,026h,001h,027h,001h,028h,001h,029h,001h,02bh,001h,02ch,001h,02dh,001h	; 5200  %.&.'.(.).+.,.-.
	defb 02eh,001h,02fh,001h,030h,001h,031h,001h,032h,001h,033h,001h,034h,001h,035h,001h	; 5210  ../.0.1.2.3.4.5.
	defb 037h,001h,038h,001h,039h,001h,03ah,001h,03bh,001h,03ch,001h,03dh,001h,03fh,001h	; 5220  7.8.9.:...<.=.?.
	defb 040h,001h,041h,001h,042h,001h,043h,001h,044h,001h,046h,001h,047h,001h,048h,001h	; 5230  @.A.B.C.D.F.G.H.
	defb 049h,001h,04ah,001h,04bh,001h,04dh,001h,04eh,001h,04fh,001h,050h,001h,051h,001h	; 5240  I.J.K.M.N.O.P.Q.
	defb 053h,001h,054h,001h,055h,001h,056h,001h,058h,001h,059h,001h,05ah,001h,05bh,001h	; 5250  S.T.U.V.X.Y.Z.[.
	defb 05dh,001h,05eh,001h,05fh,001h,060h,001h,062h,001h,063h,001h,064h,001h,066h,001h	; 5260  ].^._.`.b.c.d.f.
	defb 067h,001h,068h,001h,069h,001h,06bh,001h,06ch,001h,06dh,001h,06fh,001h,070h,001h	; 5270  g.h.i.k.l.m.o.p.
	defb 071h,001h,073h,001h,074h,001h,075h,001h,077h,001h,078h,001h,079h,001h,07bh,001h	; 5280  q.s.t.u.w.x.y.{.
	defb 07ch,001h,07eh,001h,07fh,001h,080h,001h,082h,001h,083h,001h,085h,001h,086h,001h	; 5290  |.~.............
	defb 087h,001h,089h,001h,08ah,001h,08ch,001h,08dh,001h,08eh,001h,090h,001h,091h,001h	; 52a0  ................
	defb 093h,001h,094h,001h,096h,001h,097h,001h,099h,001h,09ah,001h,09ch,001h,09dh,001h	; 52b0  ................
	defb 09fh,001h,0a0h,001h,0a2h,001h,0a3h,001h,0a5h,001h,0a6h,001h,0a8h,001h,0a9h,001h	; 52c0  ................
	defb 0abh,001h,0ach,001h,0aeh,001h,0afh,001h,0b1h,001h,0b3h,001h,0b4h,001h,0b6h,001h	; 52d0  ................
	defb 0b7h,001h,0b9h,001h,0bah,001h,0bch,001h,0beh,001h,0bfh,001h,0c1h,001h,0c2h,001h	; 52e0  ................
	defb 0c4h,001h,0c6h,001h,0c7h,001h,0c9h,001h,0cbh,001h,0cch,001h,0ceh,001h,0d0h,001h	; 52f0  ................
	defb 0d1h,001h,0d3h,001h,0d5h,001h,0d6h,001h,0d8h,001h,0dah,001h,0dch,001h,0ddh,001h	; 5300  ................
	defb 0dfh,001h,0e1h,001h,0e2h,001h,0e4h,001h,0e6h,001h	; 5310  ..........

; ======================================================================
; CODIGO 0x531a..0x544b  (305 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Envolventes =====
; ----------------------------------------------------------------------
env_cero:		; Envolvente de tono del canal a cero
	res 3,c		;531a   ; sin envolvente de tono
	res 0,c		;531c   ; envolvente de tono en curso: no
	xor a			;531e   ; sus valores a 0
	ld (ix+011h),a		;531f   ; canal +0x11 env. de tono (bajo)
	ld (ix+012h),a		;5322   ; canal +0x12 env. de tono (alto)
	ld (ix+019h),a		;5325   ; canal +0x19 desplazamiento del tono (bajo)
	ld (ix+01ah),a		;5328   ; canal +0x1A desplazamiento del tono (alto)
	ret			;532b
env_tono_empieza:		; Empieza la envolvente de tono del canal (si tiene)
	bit 3,c		;532c   ; ya puesta a mano (F9)?
	ret nz			;532e
	ld e,(ix+011h)		;532f   ; la del instrumento
	ld d,(ix+012h)		;5332   ; canal +0x12 env. de tono (alto)
	ld a,e			;5335
	or d			;5336
	jr nz,L_5346		;5337
	xor a			;5339   ; sin envolvente: desplazamiento 0
	ld (ix+019h),a		;533a   ; canal +0x19 desplazamiento del tono (bajo)
	ld (ix+01ah),a		;533d   ; canal +0x1A desplazamiento del tono (alto)
	bit 0,c		;5340   ; envolvente de tono en curso?
	jp nz,env_fin		;5342   ; env_fin: Fin de la envolvente
	ret			;5345
L_5346:
	set 0,c		;5346   ; en curso
	ld (ix+013h),e		;5348   ; desde el principio
	ld (ix+014h),d		;534b   ; canal +0x14 paso de la env. de tono (alto)
L_534E:
	set 3,b		;534e   ; tono por mandar
	xor a			;5350   ; todo a 0
	ld (ix+017h),a		;5351   ; canal +0x17 salto del tono (bajo)
	ld (ix+018h),a		;5354   ; canal +0x18 salto del tono (alto)
	ld (ix+019h),a		;5357   ; canal +0x19 desplazamiento del tono (bajo)
	ld (ix+01ah),a		;535a   ; canal +0x1A desplazamiento del tono (alto)
	ld (ix+016h),a		;535d   ; canal +0x16 repeticiones de la env. de tono
	inc a			;5360   ; la cuenta a 1: el primer paso ya
	ld (ix+015h),a		;5361   ; canal +0x15 cuenta de la env. de tono
	ret			;5364
env_fin:		; Fin de la envolvente: quita la nota si hace falta
	res 0,c		;5365   ; no esta en curso
	bit 6,c		;5367   ; sin nota?
	ret z			;5369
	jp nota_fuera		;536a   ; nota_fuera: Quita la nota del canal (bandera 6 de C) y la marca para repintar
env_tono_pon:		; Pone la envolvente de tono DE (orden F9)
	ld a,e			;536d   ; DE = 0?
	or d			;536e
	jr z,env_tono_quita		;536f
	set 3,c		;5371   ; puesta a mano
	res 0,c		;5373   ; envolvente de tono en curso: no
	ld (ix+013h),e		;5375   ; canal +0x13 paso de la env. de tono (bajo)
	ld (ix+014h),d		;5378   ; canal +0x14 paso de la env. de tono (alto)
	jr L_534E		;537b
env_tono_quita:		; Sin envolvente de tono
	res 3,c		;537d   ; quitada
	set 3,b		;537f   ; tono por mandar: si
	xor a			;5381   ; sin desplazamiento
	ld (ix+019h),a		;5382   ; canal +0x19 desplazamiento del tono (bajo)
	ld (ix+01ah),a		;5385   ; canal +0x1A desplazamiento del tono (alto)
	ret			;5388
env_tono_paso:		; Un paso de la envolvente de tono: suma el desplazamiento y lee la tabla (E0-EF valor, FC efecto, FD repetir, FE saltar, FF fin)
	ld e,(ix+019h)		;5389   ; el desplazamiento
	ld d,(ix+01ah)		;538c   ; canal +0x1A desplazamiento del tono (alto)
	ld l,(ix+017h)		;538f   ; + el salto
	ld h,(ix+018h)		;5392   ; canal +0x18 salto del tono (alto)
	or a			;5395
	adc hl,de		;5396
	jp po,L_53A3		;5398   ; con tope
	ld hl,08000h		;539b
	jr c,L_53A3		;539e
	ld hl,07fffh		;53a0
L_53A3:
	ld a,l			;53a3   ; cambia lo bastante para mandarlo?
	xor e			;53a4
	and 0f0h		;53a5
	jr nz,L_53AD		;53a7
	ld a,h			;53a9
	xor d			;53aa
	jr z,L_53AF		;53ab
L_53AD:
	set 3,b		;53ad   ; tono por mandar: si
L_53AF:
	ld (ix+019h),l		;53af   ; el desplazamiento nuevo
	ld (ix+01ah),h		;53b2   ; canal +0x1A desplazamiento del tono (alto)
	dec (ix+015h)		;53b5   ; la cuenta del paso
	ret nz			;53b8
	ld l,(ix+013h)		;53b9   ; un paso nuevo
	ld h,(ix+014h)		;53bc   ; canal +0x14 paso de la env. de tono (alto)
L_53BF:
	ld a,(hl)			;53bf   ; el byte de la envolvente
	inc hl			;53c0
	cp 0f0h		;53c1
	jr nc,L_5401		;53c3
	cp 0e0h		;53c5   ; 0xE0-0xEF: desplazamiento fijo
	jr c,L_53DB		;53c7
	sub 0e0h		;53c9
	rlca			;53cb
	rlca			;53cc
	rlca			;53cd
	rlca			;53ce
	ld (ix+019h),a		;53cf   ; canal +0x19 desplazamiento del tono (bajo)
	ld a,(hl)			;53d2
	inc hl			;53d3
	ld (ix+01ah),a		;53d4   ; canal +0x1A desplazamiento del tono (alto)
	set 3,b		;53d7   ; tono por mandar: si
	jr L_53BF		;53d9
L_53DB:
	or a			;53db   ; 0: espera larga
	jr nz,L_53E6		;53dc
	ld a,0dfh		;53de
	ld (ix+015h),a		;53e0   ; canal +0x15 cuenta de la env. de tono
	jp L_5444		;53e3
L_53E6:
	ld (ix+015h),a		;53e6   ; la cuenta y el salto
	ld a,(hl)			;53e9
	inc hl			;53ea
	push hl			;53eb
	ld e,a			;53ec   ; DE = A con su signo
	rla			;53ed
	sbc a,a			;53ee
	ld d,a			;53ef
	ld hl,054c9h		;53f0
	add hl,de			;53f3
	ld a,(hl)			;53f4
	ld (ix+017h),a		;53f5   ; canal +0x17 salto del tono (bajo)
	inc hl			;53f8
	ld a,(hl)			;53f9
	ld (ix+018h),a		;53fa   ; canal +0x18 salto del tono (alto)
	pop hl			;53fd
	jp L_5444		;53fe
L_5401:
	cp 0fch		;5401   ; 0xFC: un efecto
	jr nz,L_5412		;5403
	push bc			;5405
	ld a,(hl)			;5406
	inc hl			;5407
	ld c,(hl)			;5408
	inc hl			;5409
	push hl			;540a
	call efecto		;540b   ; efecto: Pone el efecto
	pop hl			;540e
	pop bc			;540f
	jr L_53BF		;5410
L_5412:
	cp 0fdh		;5412   ; 0xFD: repetir n veces
	jr nz,L_5432		;5414
	ld a,(hl)			;5416
	inc hl			;5417
	cp (ix+016h)		;5418   ; canal +0x16 repeticiones de la env. de tono
	jr c,L_542A		;541b
	inc (ix+016h)		;541d   ; canal +0x16 repeticiones de la env. de tono
L_5420:
	ld a,(hl)			;5420   ; salto relativo
	inc hl			;5421
	ld e,a			;5422   ; DE = A con su signo
	rla			;5423
	sbc a,a			;5424
	ld d,a			;5425
	add hl,de			;5426
	jp L_53BF		;5427
L_542A:
	inc hl			;542a   ; ya: sigue
	ld (ix+016h),000h		;542b   ; canal +0x16 repeticiones de la env. de tono
	jp L_53BF		;542f
L_5432:
	cp 0feh		;5432   ; 0xFE: saltar
	jr z,L_5420		;5434
	cp 0ffh		;5436   ; 0xFF: fin
	jp nz,L_53BF		;5438
	call env_fin		;543b   ; env_fin: Fin de la envolvente
	bit 3,c		;543e   ; envolvente de tono puesta?
	ret z			;5440
	jp env_tono_quita		;5441   ; env_tono_quita: Sin envolvente de tono
L_5444:
	ld (ix+013h),l		;5444   ; por donde va
	ld (ix+014h),h		;5447   ; canal +0x14 paso de la env. de tono (alto)
	ret			;544a

; ----------------------------------------------------------------------
; DATOS env_tablas: Tablas de las envolventes (54C9: los pasos)
;   0x544b..0x5549  (254 bytes)
DATA_env_tablas:
	defb 0a2h,0ebh,0d3h,0f5h,039h,0f9h,0ech,0fah,0f2h,0fbh,0a1h,0fch,01eh,0fdh,07dh,0fdh	; 544b  ....9.........}.
	defb 0c6h,0fdh,001h,0feh,031h,0feh,05ah,0feh,07dh,0feh,09ah,0feh,0b4h,0feh,0cbh,0feh	; 545b  ....1.Z.}.......
	defb 0dfh,0feh,0f1h,0feh,002h,0ffh,011h,0ffh,01eh,0ffh,02ah,0ffh,036h,0ffh,040h,0ffh	; 546b  ..........*.6.@.
	defb 04ah,0ffh,053h,0ffh,05ch,0ffh,064h,0ffh,06ch,0ffh,073h,0ffh,07ah,0ffh,080h,0ffh	; 547b  J.S.\.d.l.s.z...
	defb 086h,0ffh,08ch,0ffh,092h,0ffh,097h,0ffh,09ch,0ffh,0a1h,0ffh,0a6h,0ffh,0aah,0ffh	; 548b  ................
	defb 0afh,0ffh,0b3h,0ffh,0b7h,0ffh,0bch,0ffh,0c0h,0ffh,0c3h,0ffh,0c7h,0ffh,0cbh,0ffh	; 549b  ................
	defb 0cfh,0ffh,0d2h,0ffh,0d6h,0ffh,0d9h,0ffh,0ddh,0ffh,0e0h,0ffh,0e3h,0ffh,0e7h,0ffh	; 54ab  ................
	defb 0eah,0ffh,0edh,0ffh,0f0h,0ffh,0f3h,0ffh,0f7h,0ffh,0fah,0ffh,0fdh,0ffh,000h,000h	; 54bb  ................
	defb 003h,000h,006h,000h,009h,000h,00dh,000h,010h,000h,013h,000h,016h,000h,019h,000h	; 54cb  ................
	defb 01dh,000h,020h,000h,023h,000h,027h,000h,02ah,000h,02eh,000h,031h,000h,035h,000h	; 54db  .. .#.'.*...1.5.
	defb 039h,000h,03dh,000h,040h,000h,044h,000h,049h,000h,04dh,000h,051h,000h,056h,000h	; 54eb  9.=.@.D.I.M.Q.V.
	defb 05ah,000h,05fh,000h,064h,000h,069h,000h,06eh,000h,074h,000h,07ah,000h,080h,000h	; 54fb  Z._.d.i.n.t.z...
	defb 086h,000h,08dh,000h,094h,000h,09ch,000h,0a4h,000h,0adh,000h,0b6h,000h,0c0h,000h	; 550b  ................
	defb 0cah,000h,0d6h,000h,0e2h,000h,0efh,000h,0feh,000h,00fh,001h,021h,001h,035h,001h	; 551b  ............!.5.
	defb 04ch,001h,066h,001h,083h,001h,0a6h,001h,0cfh,001h,0ffh,001h,03ah,002h,083h,002h	; 552b  L.f.........:...
	defb 0e2h,002h,05fh,003h,00eh,004h,014h,005h,0c7h,006h,02dh,00ah,05eh,014h	; 553b  .._.......-.^.

; ======================================================================
; CODIGO 0x5549..0x5727  (478 bytes)
; ======================================================================


env_vol_cero:		; Envolvente de volumen del canal a cero
	res 2,b		;5549   ; sin envolvente de volumen
	xor a			;554b
	ld (ix+01bh),a		;554c   ; canal +0x1B env. de volumen (bajo)
	ld (ix+01ch),a		;554f   ; canal +0x1C env. de volumen (alto)
	ld (ix+023h),a		;5552   ; canal +0x23 volumen fino
	ld (ix+024h),a		;5555   ; canal +0x24 volumen de la envolvente
	ret			;5558
env_vol_empieza:		; Empieza la envolvente de volumen
	bit 0,b		;5559   ; con ruido? se quita
	call nz,psg_ruido_off		;555b   ; psg_ruido_off: El canal sin ruido (registro 7)
	ld e,(ix+01bh)		;555e   ; la del instrumento
	ld d,(ix+01ch)		;5561   ; canal +0x1C env. de volumen (alto)
	ld a,e			;5564
	or d			;5565
	jr z,env_vol_quita		;5566
	set 2,b		;5568   ; en curso y volumen por mandar
	set 4,b		;556a   ; volumen por mandar: si
	ld (ix+01dh),e		;556c   ; desde el principio
	ld (ix+01eh),d		;556f   ; canal +0x1E paso de la env. de volumen (alto)
	xor a			;5572
	ld (ix+021h),a		;5573   ; canal +0x21 salto del volumen (bajo)
	ld (ix+022h),a		;5576   ; canal +0x22 salto del volumen (alto)
	ld (ix+023h),080h		;5579   ; volumen fino 0x80
	ld (ix+024h),a		;557d   ; canal +0x24 volumen de la envolvente
	ld (ix+020h),a		;5580   ; canal +0x20 repeticiones de la env. de volumen
	inc a			;5583   ; la cuenta a 1
	ld (ix+01fh),a		;5584   ; canal +0x1F cuenta de la env. de volumen
	ret			;5587
env_vol_suelta:		; La nota soltada: la parte final de la envolvente de volumen
	bit 0,b		;5588   ; con ruido? se quita
	call nz,psg_ruido_off		;558a   ; psg_ruido_off: El canal sin ruido (registro 7)
	ld a,(ix+024h)		;558d   ; tiene parte de soltar?
	or a			;5590
	jr z,env_vol_quita		;5591
	set 2,b		;5593   ; envolvente de volumen en curso: si
	xor a			;5595
	ld (ix+01dh),a		;5596   ; sin pasos
	ld (ix+01eh),a		;5599   ; canal +0x1E paso de la env. de volumen (alto)
	ld a,(ix+025h)		;559c   ; el salto al soltar
	ld (ix+021h),a		;559f   ; canal +0x21 salto del volumen (bajo)
	ld a,(ix+026h)		;55a2   ; canal +0x26 salto de volumen al soltar (alto)
	ld (ix+022h),a		;55a5   ; canal +0x22 salto del volumen (alto)
	ret			;55a8
env_vol_quita:		; Sin envolvente de volumen
	res 2,b		;55a9   ; sin envolvente
	xor a			;55ab
	ld (ix+023h),a		;55ac   ; canal +0x23 volumen fino
	ld (ix+024h),a		;55af   ; canal +0x24 volumen de la envolvente
	ret			;55b2
env_vol_paso:		; Un paso de la envolvente de volumen (y de la de ruido: registro 6): F0 ruido, F1 sin ruido, F2 envolvente del PSG (registros 11-13), FD repetir, FE saltar, FF fin
	bit 1,b		;55b3   ; con envolvente del PSG: no
	jr nz,L_55F5		;55b5
	ld a,(ix+021h)		;55b7   ; el volumen fino + el salto
	add a,(ix+023h)		;55ba   ; canal +0x23 volumen fino
	ld e,a			;55bd
	ld a,(ix+022h)		;55be   ; canal +0x22 salto del volumen (alto)
	jr c,L_55C8		;55c1
	or a			;55c3
	jr z,L_55E3		;55c4
	jr L_55CC		;55c6
L_55C8:
	cp 0ffh		;55c8
	jr z,L_55E3		;55ca
L_55CC:
	adc a,(ix+024h)		;55cc   ; el volumen + el salto, de 0 a 15
	set 4,b		;55cf   ; volumen por mandar: si
	jp p,L_55D8		;55d1
	xor a			;55d4
	ld e,a			;55d5
	jr L_55E0		;55d6
L_55D8:
	cp 010h		;55d8
	jr c,L_55E0		;55da
	ld e,0ffh		;55dc
	ld a,00fh		;55de
L_55E0:
	ld (ix+024h),a		;55e0   ; el volumen de la envolvente
L_55E3:
	ld (ix+023h),e		;55e3   ; canal +0x23 volumen fino
	ld d,a			;55e6
	ld a,(ix+01dh)		;55e7   ; quedan pasos?
	or (ix+01eh)		;55ea   ; canal +0x1E paso de la env. de volumen (alto)
	jr nz,L_55F5		;55ed
	ld a,d			;55ef
	or a			;55f0
	ret nz			;55f1
	res 2,b		;55f2   ; envolvente de volumen en curso: no
	ret			;55f4
L_55F5:
	bit 0,b		;55f5   ; con ruido?
	jr z,L_5624		;55f7
	ld a,(ix+027h)		;55f9   ; el ruido + su salto
	add a,(ix+029h)		;55fc   ; canal +0x29 salto del ruido (bajo)
	ld (ix+027h),a		;55ff   ; canal +0x27 ruido (bajo)
	ld a,(ix+028h)		;5602   ; canal +0x28 ruido (registro 6)
	adc a,(ix+02ah)		;5605   ; canal +0x2A salto del ruido (alto)
	cp 020h		;5608   ; de 0 a 0x1F
	jr c,L_561B		;560a
	rla			;560c
	jr c,L_5617		;560d
	ld (ix+027h),0ffh		;560f   ; canal +0x27 ruido (bajo)
	ld a,01fh		;5613
	jr L_561B		;5615
L_5617:
	xor a			;5617
	ld (ix+027h),a		;5618   ; canal +0x27 ruido (bajo)
L_561B:
	ld (ix+028h),a		;561b   ; canal +0x28 ruido (registro 6)
	ld d,a			;561e   ; registro 6: el ruido
	ld e,006h		;561f
	call psg_escribe		;5621   ; psg_escribe: Registro E del PSG = D (WRTPSG)
L_5624:
	ld l,(ix+01dh)		;5624   ; hay pasos?
	ld h,(ix+01eh)		;5627   ; canal +0x1E paso de la env. de volumen (alto)
	ld a,l			;562a   ; HL = 0?
	or h			;562b
	ret z			;562c
	dec (ix+01fh)		;562d   ; la cuenta del paso
	ret nz			;5630
L_5631:
	ld a,(hl)			;5631   ; el byte de la envolvente
	inc hl			;5632
	cp 0f0h		;5633
	jr nc,L_5670		;5635
	cp 0e0h		;5637   ; 0xE0-0xEF: volumen fijo
	jr c,L_5648		;5639
	sub 0e0h		;563b
	ld (ix+023h),080h		;563d   ; canal +0x23 volumen fino
	ld (ix+024h),a		;5641   ; canal +0x24 volumen de la envolvente
	set 4,b		;5644   ; volumen por mandar: si
	jr L_5631		;5646
L_5648:
	or a			;5648   ; 0: espera larga
	jr nz,L_5653		;5649
	ld a,0dfh		;564b
	ld (ix+01fh),a		;564d   ; canal +0x1F cuenta de la env. de volumen
	jp env_vol_guarda		;5650   ; env_vol_guarda: Guarda por donde va la envolvente de volumen
L_5653:
	ld (ix+01fh),a		;5653   ; la cuenta y el salto
	ld a,(hl)			;5656
	inc hl			;5657
	push hl			;5658
	ld e,a			;5659   ; DE = A con su signo
	rla			;565a
	sbc a,a			;565b
	ld d,a			;565c
	ld hl,054c9h		;565d
	add hl,de			;5660
	ld a,(hl)			;5661
	ld (ix+021h),a		;5662   ; canal +0x21 salto del volumen (bajo)
	inc hl			;5665
	ld a,(hl)			;5666
	ld (ix+022h),a		;5667   ; canal +0x22 salto del volumen (alto)
	pop hl			;566a
	res 1,b		;566b   ; envolvente del PSG / bateria: no
	jp env_vol_guarda		;566d   ; env_vol_guarda: Guarda por donde va la envolvente de volumen
L_5670:
	cp 0f0h		;5670   ; 0xF0: ruido con su salto
	jr nz,L_5699		;5672
	ld d,(hl)			;5674
	inc hl			;5675
	ld (ix+027h),080h		;5676   ; canal +0x27 ruido (bajo)
	ld (ix+028h),d		;567a   ; canal +0x28 ruido (registro 6)
	ld e,006h		;567d
	call psg_escribe		;567f   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	ld a,(hl)			;5682
	and 0f8h		;5683
	ld (ix+029h),a		;5685   ; canal +0x29 salto del ruido (bajo)
	xor (hl)			;5688
	bit 2,a		;5689
	jr z,L_568F		;568b
	or 0f8h		;568d
L_568F:
	ld (ix+02ah),a		;568f   ; canal +0x2A salto del ruido (alto)
	inc hl			;5692
	call psg_ruido_on		;5693   ; psg_ruido_on: El canal con ruido (registro 7)
	jp L_5631		;5696
L_5699:
	cp 0f1h		;5699   ; 0xF1: sin ruido
	jr nz,L_56A3		;569b
	call psg_ruido_off		;569d   ; psg_ruido_off: El canal sin ruido (registro 7)
	jp L_5631		;56a0
L_56A3:
	cp 0f2h		;56a3   ; 0xF2: la envolvente del PSG
	jr nz,L_56EA		;56a5
	ld a,(hl)			;56a7
	inc hl			;56a8
	ld (ix+01fh),a		;56a9   ; canal +0x1F cuenta de la env. de volumen
	ld a,(hl)			;56ac
	inc hl			;56ad
	or a			;56ae
	jp p,L_56B9		;56af
	ld d,a			;56b2
	and 00fh		;56b3
	ld (0491eh),a		;56b5   ; 0x491E forma de la envolvente del PSG
	ld a,d			;56b8
L_56B9:
	and 040h		;56b9
	jr z,L_56CA		;56bb
	ld e,00bh		;56bd   ; registros 11 y 12: el periodo
	ld d,(hl)			;56bf
	inc hl			;56c0
	call psg_escribe		;56c1   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	inc e			;56c4
	ld d,(hl)			;56c5
	inc hl			;56c6
	call psg_escribe		;56c7   ; psg_escribe: Registro E del PSG = D (WRTPSG)
L_56CA:
	ld a,(ix+002h)		;56ca   ; el volumen del canal a 16: con envolvente
	add a,0ffh		;56cd
	ld e,a			;56cf
	ld d,010h		;56d0
	call psg_escribe		;56d2   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	ld e,00dh		;56d5   ; registro 13: la forma
	ld a,(0491eh)		;56d7   ; 0x491E forma de la envolvente del PSG
	ld d,a			;56da
	call psg_escribe		;56db   ; psg_escribe: Registro E del PSG = D (WRTPSG)
	xor a			;56de
	ld (ix+021h),a		;56df   ; canal +0x21 salto del volumen (bajo)
	ld (ix+022h),a		;56e2   ; canal +0x22 salto del volumen (alto)
	set 1,b		;56e5   ; envolvente del PSG / bateria: si
	jp env_vol_guarda		;56e7   ; env_vol_guarda: Guarda por donde va la envolvente de volumen
L_56EA:
	cp 0fdh		;56ea   ; 0xFD: repetir
	jr nz,L_570A		;56ec
	ld a,(hl)			;56ee
	inc hl			;56ef
	cp (ix+020h)		;56f0   ; canal +0x20 repeticiones de la env. de volumen
	jr c,L_5702		;56f3
	inc (ix+020h)		;56f5   ; canal +0x20 repeticiones de la env. de volumen
L_56F8:
	ld a,(hl)			;56f8   ; salto relativo
	inc hl			;56f9
	ld e,a			;56fa   ; DE = A con su signo
	rla			;56fb
	sbc a,a			;56fc
	ld d,a			;56fd
	add hl,de			;56fe
	jp L_5631		;56ff
L_5702:
	inc hl			;5702
	ld (ix+020h),000h		;5703   ; canal +0x20 repeticiones de la env. de volumen
	jp L_5631		;5707
L_570A:
	cp 0feh		;570a   ; 0xFE: saltar
	jr z,L_56F8		;570c
	cp 0ffh		;570e   ; 0xFF: fin
	jp nz,L_5631		;5710
	res 2,b		;5713   ; envolvente de volumen en curso: no
	ld a,(ix+024h)		;5715   ; se queda en su volumen
	or a			;5718
	ret nz			;5719
	bit 0,b		;571a   ; ruido?
	call nz,psg_ruido_off		;571c   ; psg_ruido_off: El canal sin ruido (registro 7)
	ret			;571f
env_vol_guarda:		; Guarda por donde va la envolvente de volumen
	ld (ix+01dh),l		;5720   ; por donde va
	ld (ix+01eh),h		;5723   ; canal +0x1E paso de la env. de volumen (alto)
	ret			;5726

; ----------------------------------------------------------------------
; DATOS instrumentos: (cartucho) Los instrumentos (5727, 4 bytes cada uno:
;   envolventes de tono y de volumen), los de FM propios (2879, 8 bytes para
;   los registros 0-7 del OPLL), los efectos (27FB en adelante) y sus datos
;   0x5727..0x5b20  (1017 bytes)
DATA_instrumentos:
	defb 001h,000h,00dh,058h,001h,000h,00dh,058h,001h,000h,046h,058h,000h,000h,07fh,000h	; 5727  ...X...X..FX....
	defb 000h,000h,01fh,000h,000h,000h,02fh,000h,000h,000h,03fh,000h,000h,000h,04fh,000h	; 5737  ....../...?...O.
	defb 000h,000h,05fh,000h,000h,000h,06fh,000h,000h,000h,07fh,000h,000h,000h,08fh,000h	; 5747  .._...o.........
	defb 000h,000h,09fh,000h,000h,000h,0afh,000h,000h,000h,0bfh,000h,000h,000h,0cfh,000h	; 5757  ................
	defb 000h,000h,0dfh,000h,000h,000h,0efh,000h,000h,000h,0ffh,000h,000h,000h,00fh,000h	; 5767  ................
	defb 000h,000h,00fh,001h,000h,000h,000h,080h,000h,000h,000h,081h,000h,000h,000h,082h	; 5777  ................
	defb 000h,000h,000h,083h,000h,000h,000h,084h,0b0h,058h,0bfh,000h,0cfh,058h,0ffh,000h	; 5787  .........X...X..
	defb 0bch,058h,000h,083h,0cch,058h,000h,084h,0d2h,058h,000h,088h,000h,000h,000h,085h	; 5797  .X...X...X......
	defb 000h,000h,000h,086h,000h,000h,0a9h,059h,0d5h,058h,0b3h,059h,000h,000h,0bfh,059h	; 57a7  .......Y.X.Y...Y
	defb 000h,000h,0c6h,059h,052h,059h,095h,059h,05bh,059h,0a1h,059h,044h,059h,084h,059h	; 57b7  ...YRY.Y[Y.YDY.Y
	defb 04bh,059h,08dh,059h,008h,059h,0d8h,059h,019h,059h,036h,05ah,027h,059h,019h,05ah	; 57c7  KY.Y.Y.Y.Y6Z'Y.Z
	defb 022h,059h,0f9h,059h,000h,000h,0cdh,059h,062h,059h,0b3h,059h,0dfh,05ah,047h,05ah	; 57d7  "Y.Y...YbY.Y.ZGZ
	defb 083h,05ah,05bh,05ah,09ch,05ah,06fh,05ah,0b5h,05ah,0ceh,05ah,000h,000h,000h,000h	; 57e7  .Z[Z.ZoZ.Z.Z....
	defb 000h,000h,000h,000h,02ch,00bh,029h,00bh,02ah,00bh,02fh,00bh,030h,00bh,031h,00bh	; 57f7  ....,.).*./.0.1.
	defb 032h,00bh,02bh,00bh,01ah,000h,023h,000h,019h,000h,019h,000h,017h,000h,017h,000h	; 5807  2.+...#.........
	defb 017h,000h,017h,000h,017h,000h,017h,000h,017h,000h,019h,000h,019h,000h,017h,000h	; 5817  ................
	defb 017h,000h,017h,000h,018h,000h,017h,000h,017h,000h,018h,000h,017h,000h,017h,000h	; 5827  ................
	defb 017h,000h,017h,000h,015h,000h,017h,000h,015h,000h,016h,000h,017h,000h,016h,023h	; 5837  ...............#
	defb 023h,026h,023h,026h,000h,027h,023h,025h,000h,027h,000h,027h,000h,027h,000h,027h	; 5847  #&#&.'#%.'.'.'.'
	defb 000h,027h,023h,026h,023h,026h,000h,027h,000h,027h,000h,027h,035h,025h,000h,027h	; 5857  .'#&#&.'.'.'5%.'
	defb 000h,027h,035h,025h,000h,027h,035h,025h,000h,027h,000h,027h,050h,028h,000h,027h	; 5867  .'5%.'5%.'.'P(.'
	defb 050h,028h,001h,001h,03fh,000h,055h,055h,0f5h,005h,001h,001h,000h,007h,055h,055h	; 5877  P(..?.UU......UU
	defb 0f5h,005h,001h,00fh,002h,00fh,004h,00fh,008h,00fh,010h,00fh,011h,0ffh,011h,0f8h	; 5887  ................
	defb 011h,0f8h,090h,00fh,019h,000h,002h,014h,004h,0ech,004h,014h,0feh,0fah,0ffh,019h	; 5897  ................
	defb 000h,002h,03ch,004h,0c4h,004h,03ch,0feh,0fah,00ah,000h,002h,03ch,004h,0c4h,004h	; 58a7  ..<...<.....<...
	defb 03ch,0fdh,008h,0f9h,0ffh,014h,0c4h,0fch,003h,01dh,014h,000h,0fch,004h,01bh,014h	; 58b7  <...............
	defb 000h,0fch,007h,01eh,0ffh,014h,000h,0ffh,014h,000h,0ffh,014h,000h,0ffh,0efh,0ffh	; 58c7  ................
	defb 001h,004h,005h,002h,005h,0feh,005h,002h,005h,0feh,005h,004h,005h,0fch,005h,006h	; 58d7  ................
	defb 005h,0fah,005h,008h,005h,0f8h,005h,008h,004h,0f6h,005h,0f8h,004h,00ah,0fdh,01ch	; 58e7  ................
	defb 0f5h,001h,002h,005h,00ah,004h,0f4h,001h,002h,005h,0f6h,004h,00ch,0fdh,01ch,0f1h	; 58f7  ................
	defb 0ffh,0e2h,003h,004h,09ch,0e2h,003h,004h,09ch,0e8h,002h,004h,09ch,0eeh,001h,004h	; 5907  ................
	defb 09ch,0ffh,0e0h,004h,001h,07eh,0e4h,005h,00ah,07eh,0ffh,0e6h,0ffh,01eh,0d0h,0ffh	; 5917  .....~...~......
	defb 0eah,005h,001h,000h,0e2h,005h,00ah,082h,0eeh,005h,001h,000h,0e1h,005h,00ah,082h	; 5927  ................
	defb 0edh,005h,001h,000h,0e0h,005h,00ah,082h,0ech,005h,001h,000h,0ffh,0ebh,0feh,001h	; 5937  ................
	defb 0d0h,0feh,0fch,0ffh,0e2h,003h,001h,0e4h,0feh,0fch,0ffh,0ech,0ffh,00ah,000h,001h	; 5947  ................
	defb 0feh,0feh,0fch,0ffh,0edh,0ffh,001h,082h,0feh,0fch,0ffh,0efh,0ffh,004h,008h,0efh	; 5957  ................
	defb 0ffh,004h,002h,004h,0feh,004h,004h,004h,0fch,004h,006h,004h,0fah,004h,008h,004h	; 5967  ................
	defb 0f8h,004h,0f6h,004h,00ah,004h,00ah,004h,0f6h,0fdh,01ch,0f5h,0ffh,0e0h,0efh,00ah	; 5977  ................
	defb 0b0h,0ebh,00ah,0b0h,0e0h,0ffh,0e0h,0efh,0f0h,01fh,0ffh,00ah,000h,0ffh,0e6h,0f0h	; 5987  ................
	defb 008h,000h,0eeh,00ah,0c4h,0ebh,00ah,0b0h,0e0h,0ffh,0c4h,0efh,002h,09ch,00ah,0b0h	; 5997  ................
	defb 0e0h,0ffh,0e0h,0e8h,004h,06ch,002h,0a4h,0edh,064h,0feh,0ffh,0c4h,0ech,004h,07eh	; 59a7  .....l...d.....~
	defb 002h,0a4h,0edh,064h,0feh,0feh,0fch,0ffh,0d8h,0eeh,002h,0a0h,064h,0c4h,0ffh,0d8h	; 59b7  ...d........d...
	defb 0efh,002h,0a0h,064h,0d8h,0ffh,0d8h,0eeh,001h,000h,0edh,006h,0ech,0ebh,064h,0feh	; 59c7  ...d..........d.
	defb 0ffh,0b0h,0f0h,005h,0f0h,0efh,004h,0b0h,0e1h,002h,07eh,0ebh,004h,0b0h,0e1h,002h	; 59d7  ..........~.....
	defb 07eh,0f1h,0e9h,004h,0b0h,0e1h,002h,07eh,0e7h,004h,0b0h,0e6h,004h,0b0h,0e1h,002h	; 59e7  ~......~........
	defb 07eh,0ffh,082h,0eeh,002h,000h,0f0h,001h,050h,0efh,005h,0ech,0f0h,003h,050h,0eeh	; 59f7  ~.......P.....P.
	defb 005h,0d8h,0edh,005h,0d8h,0ech,005h,0d8h,0eah,005h,0d8h,0e9h,005h,0d8h,0e8h,005h	; 5a07  ................
	defb 0d8h,0ffh,082h,0eeh,00bh,0e6h,0eeh,00bh,0e6h,0eeh,00bh,0e6h,0edh,00bh,0e6h,0edh	; 5a17  ................
	defb 00bh,0e6h,0edh,001h,0e6h,0ech,00bh,0e6h,0ech,00bh,0e6h,0e9h,00bh,0e6h,0ffh,082h	; 5a27  ................
	defb 0edh,003h,0ceh,0ebh,003h,0ceh,0e9h,002h,0ceh,0e8h,002h,0ceh,0e7h,002h,0ceh,0ffh	; 5a37  ................
	defb 082h,0ebh,00ch,032h,0e9h,00ch,032h,0e8h,00ch,032h,0e7h,00ch,032h,0e6h,00ch,032h	; 5a47  ...2..2..2..2..2
	defb 0e5h,00ch,032h,0ffh,082h,0edh,005h,032h,0ebh,005h,032h,0eah,005h,032h,0e9h,005h	; 5a57  ..2....2..2..2..
	defb 032h,0e8h,005h,032h,0e7h,005h,032h,0ffh,082h,0edh,008h,032h,0ebh,008h,032h,0eah	; 5a67  2..2..2....2..2.
	defb 008h,032h,0e9h,008h,032h,0e8h,008h,032h,0e7h,008h,032h,0ffh,0efh,006h,005h,056h	; 5a77  .2..2..2..2....V
	defb 0edh,006h,005h,056h,0ebh,006h,005h,056h,0eah,006h,005h,056h,0e8h,006h,005h,056h	; 5a87  ...V...V...V...V
	defb 0e4h,006h,005h,056h,0ffh,0e3h,006h,008h,056h,0e5h,005h,008h,056h,0e7h,004h,008h	; 5a97  ...V....V...V...
	defb 056h,0eah,003h,008h,056h,0ech,002h,008h,056h,0ech,001h,008h,056h,0ffh,0e8h,007h	; 5aa7  V...V...V...V...
	defb 005h,056h,0e9h,007h,005h,056h,0eah,007h,005h,056h,0ech,007h,005h,056h,0e0h,008h	; 5ab7  .V...V...V...V..
	defb 005h,056h,0e1h,008h,005h,056h,0ffh,082h,0efh,005h,082h,0efh,005h,082h,0edh,005h	; 5ac7  .V...V..........
	defb 082h,0eah,005h,082h,0e8h,005h,082h,0ffh,0ech,006h,002h,07eh,0e4h,008h,002h,07eh	; 5ad7  ...........~...~
	defb 0ech,006h,002h,07eh,0ech,006h,002h,07eh,0e4h,008h,002h,07eh,0ech,006h,002h,07eh	; 5ae7  ...~...~...~...~
	defb 0e4h,008h,002h,07eh,0ech,006h,002h,07eh,0e4h,008h,002h,07eh,0ech,006h,002h,07eh	; 5af7  ...~...~...~...~
	defb 0e4h,008h,002h,07eh,0ech,006h,002h,07eh,0e4h,008h,002h,07eh,0ech,006h,002h,07eh	; 5b07  ...~...~...~...~
	defb 0e4h,008h,002h,07eh,0ffh,000h,000h,000h,000h	; 5b17  ...~.....

; ----------------------------------------------------------------------
; DATOS resto_bloque165: El final del bloque 165, que el motor no usa: ceros
;   (5B20-5B7F), los mismos 400 bytes que el cartucho lleva en p04:46A0-482F
;   (el final de TECHNOTRIS y el trozo de partitura que no lee ninguna pista;
;   5B80-5D0F), ceros, y 640 bytes con forma de codigo del motor (saltos a
;   1Dxx, las direcciones de cuando corre en 0x1000) que tambien estan en el
;   bloque 166 desde +0xD80 (5D80-5FFF): lo que habia en la memoria al grabar
;   0x5b20..0x6000  (1248 bytes)
DATA_resto_bloque165:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b70  ................
	defb 04ah,0dah,047h,017h,0eah,017h,0cbh,017h,0cdh,05fh,04fh,017h,0efh,0dah,08fh,017h	; 5b80  J.G......_O.....
	defb 0d2h,017h,074h,0e3h,0b7h,02fh,016h,02fh,076h,02fh,096h,02fh,097h,05fh,0b4h,05fh	; 5b90  ..t.././v/./._._
	defb 0f6h,02fh,076h,02fh,0ebh,02fh,0adh,02fh,0f0h,02fh,0f2h,02fh,0d3h,02fh,094h,02fh	; 5ba0  ./v/././././././
	defb 0f5h,0efh,0afh,02fh,0f5h,02fh,093h,02fh,0d2h,0ddh,087h,0bfh,0f0h,02fh,0f5h,02fh	; 5bb0  .../././....././
	defb 0b6h,02fh,0b7h,02fh,0f8h,0efh,0c7h,02fh,0f8h,02fh,0b6h,02fh,098h,02fh,0fah,02fh	; 5bc0  ././.../././././
	defb 0dah,02fh,058h,02fh,05ah,0bfh,09ch,0cbh,0f2h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; 5bd0  ./X/Z...........
	defb 0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; 5be0  ................
	defb 0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f9h,03ch,0efh,07dh,05eh,0efh,0dah	; 5bf0  ..........<.}^..
	defb 075h,0dah,07dh,0dah,08dh,0dah,09dh,0efh,0a5h,0e3h,09dh,05eh,0f1h,02eh,0d3h,02eh	; 5c00  u.}........^....
	defb 04fh,08eh,0d6h,02eh,096h,02eh,0bah,02eh,09bh,0e9h,0edh,0e9h,0d5h,05eh,0b6h,0f9h	; 5c10  O............^..
	defb 048h,0efh,0b5h,0efh,0b5h,0beh,056h,0d7h,0d5h,0c1h,0f9h,030h,02eh,072h,02eh,06dh	; 5c20  H.....V....0.r.m
	defb 02eh,06bh,02eh,072h,02eh,06dh,02eh,06bh,02eh,092h,02eh,06dh,02eh,06bh,02eh,092h	; 5c30  .k.r.m.k...m.k..
	defb 02eh,06dh,02eh,06bh,02eh,0b2h,02eh,06dh,02eh,0abh,02eh,06dh,02eh,06fh,02eh,04dh	; 5c40  .m.k...m...m.o.M
	defb 02eh,06ah,02eh,06fh,02eh,06dh,02eh,04ah,02eh,04fh,02eh,06dh,02eh,06ah,02eh,06fh	; 5c50  .j.o.m.J.O.m.j.o
	defb 02eh,08dh,02eh,06ah,02eh,06fh,02eh,08dh,02eh,06ah,02eh,04dh,02eh,072h,02eh,06dh	; 5c60  ...j.o...j.M.r.m
	defb 02eh,06bh,02eh,072h,02eh,06dh,02eh,06bh,02eh,092h,02eh,04dh,02eh,06bh,02eh,092h	; 5c70  .k.r.m.k...M.k..
	defb 02eh,06dh,02eh,06bh,02eh,0b2h,02eh,06dh,02eh,0abh,02eh,06dh,02eh,06fh,02eh,08dh	; 5c80  .m.k...m...m.o..
	defb 02eh,06ah,02eh,06fh,02eh,08dh,02eh,06ah,02eh,06fh,02eh,0adh,02eh,06ah,02eh,06fh	; 5c90  .j.o...j.o...j.o
	defb 02eh,08dh,02eh,06ah,02eh,06fh,02eh,06dh,02eh,08ah,02eh,06dh,02eh,092h,02eh,06dh	; 5ca0  ...j.o.m...m...m
	defb 02eh,06bh,02eh,092h,02eh,06dh,02eh,06bh,02eh,092h,02eh,06dh,02eh,06bh,02eh,072h	; 5cb0  .k...m.k...m.k.r
	defb 02eh,06dh,02eh,06bh,02eh,052h,02eh,073h,02eh,054h,02eh,0f5h,02eh,053h,02eh,04eh	; 5cc0  .m.k.R.s.T...S.N
	defb 02eh,04bh,02eh,053h,02eh,04eh,02eh,04bh,02eh,073h,02eh,04eh,02eh,04bh,02eh,053h	; 5cd0  .K.S.N.K.s.N.K.S
	defb 02eh,04eh,02eh,04bh,02eh,093h,02eh,04eh,02eh,06bh,02eh,04eh,02eh,056h,02eh,051h	; 5ce0  .N.K...N.k.N.V.Q
	defb 02eh,04ch,02eh,031h,02eh,076h,02eh,04ch,02eh,051h,02eh,036h,02eh,098h,02eh,053h	; 5cf0  .L.1.v.L.Q.6...S
	defb 02eh,06eh,02eh,053h,02eh,0bah,02eh,055h,05eh,030h,0f2h,000h,000h,000h,000h,000h	; 5d00  .n.S...U^0......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d70  ................
	defb 0feh,009h,0cah,0f2h,01dh,0feh,00ah,0cah,0f8h,01dh,0feh,00bh,0cah,00bh,01eh,0feh	; 5d80  ................
	defb 010h,0cah,00bh,01eh,0feh,00ch,0cah,01eh,01eh,0feh,00dh,0cah,027h,01eh,0feh,00fh	; 5d90  ............'...
	defb 0cah,027h,01eh,0feh,00eh,0cah,03ah,01eh,0feh,011h,0cah,046h,01eh,0c3h,058h,01eh	; 5da0  .'....:....F..X.
	defb 0cdh,0beh,031h,0cdh,0ddh,02dh,0b7h,0cah,065h,01eh,0c3h,0b3h,01dh,0f5h,0cdh,075h	; 5db0  ..1..-..e......u
	defb 01ch,0f1h,0feh,005h,0c2h,0cah,01dh,0cdh,09fh,01ch,0cdh,07fh,01ch,0c3h,065h,01eh	; 5dc0  ..............e.
	defb 0f5h,0cdh,0d9h,01ch,0f1h,0feh,004h,0c2h,0ddh,01dh,0cdh,09fh,01ch,0cdh,07fh,01ch	; 5dd0  ................
	defb 0c3h,065h,01eh,0cdh,0f8h,01ch,0c3h,065h,01eh,0cdh,018h,01dh,0cdh,027h,01dh,0c3h	; 5de0  .e.....e.....'..
	defb 065h,01eh,0cdh,0beh,01ch,0c3h,065h,01eh,03ah,01ch,035h,03ch,0cdh,017h,032h,0cdh	; 5df0  e.....e.:.5<..2.
	defb 039h,01dh,0cdh,0f5h,00bh,0cdh,043h,01dh,0c3h,065h,01eh,0f5h,0cdh,008h,01dh,0cdh	; 5e00  9.....C..e......
	defb 07fh,01ch,0f1h,0feh,00bh,0c2h,065h,01eh,0cdh,027h,01dh,0c3h,065h,01eh,0cdh,039h	; 5e10  ......e..'..e..9
	defb 01dh,0cdh,043h,01dh,0c3h,065h,01eh,0f5h,0cdh,075h,01ch,0f1h,0feh,00dh,0c2h,034h	; 5e20  ..C..e...u.....4
	defb 01eh,0cdh,0beh,01ch,0cdh,027h,01dh,0c3h,065h,01eh,0cdh,0e8h,01ch,0cdh,08dh,01ch	; 5e30  .....'..e.......
	defb 0cdh,0beh,01ch,0c3h,065h,01eh,0cdh,039h,01dh,0cdh,043h,01dh,0cdh,008h,01dh,0cdh	; 5e40  ....e..9..C.....
	defb 07fh,01ch,0cdh,027h,01dh,0c3h,065h,01eh,02ah,0bch,033h,04dh,044h,03ah,025h,035h	; 5e50  ...'..e.*.3MD:%5
	defb 05fh,0afh,0cdh,0a5h,02bh,03ah,01ch,035h,05fh,021h,01bh,035h,03ah,01dh,035h,096h	; 5e60  _...+:.5_!.5:.5.
	defb 0cdh,0cfh,031h,0c9h,02ah,0c2h,033h,0ebh,02ah,0c4h,033h,07bh,0bdh,0c2h,082h,01eh	; 5e70  ..1.*.3.*.3{....
	defb 07ah,0bch,0c2h,087h,01eh,0afh,0c9h,021h,001h,000h,0cdh,09ch,004h,02ah,0bch,033h	; 5e80  z......!.....*.3
	defb 0cdh,054h,004h,022h,0bch,033h,02ah,0beh,033h,0cdh,054h,004h,022h,0beh,033h,02ah	; 5e90  .T.".3*.3.T.".3*
	defb 026h,035h,023h,022h,026h,035h,021h,022h,035h,03ah,01dh,035h,0beh,0d2h,0b6h,01eh	; 5ea0  &5#"&5!"5:.5....
	defb 03ah,022h,035h,032h,01dh,035h,0cdh,0f7h,009h,0cdh,048h,00ah,0b7h,0c0h,03eh,00fh	; 5eb0  :"52.5....H...>.
	defb 0c9h,03ah,01bh,035h,0b7h,0c2h,0cah,01eh,0afh,0c9h,03ah,01bh,035h,0d6h,008h,032h	; 5ec0  .:.5......:.5..2
	defb 01bh,035h,03ah,01dh,035h,0d6h,008h,032h,01dh,035h,03ah,01dh,035h,032h,022h,035h	; 5ed0  .5:.5..2.5:.52"5
	defb 0cdh,0f7h,009h,03eh,0ffh,0c9h,021h,024h,035h,03ah,023h,035h,096h,0cdh,068h,006h	; 5ee0  ...>..!$5:#5..h.
	defb 021h,01bh,035h,0beh,0c2h,0f9h,01eh,0afh,0c9h,02ah,0beh,033h,0cdh,004h,00ch,03ah	; 5ef0  !.5......*.3...:
	defb 01bh,035h,0c6h,008h,047h,07dh,0b8h,0d2h,00ch,01fh,0afh,0c9h,03ah,01bh,035h,0c6h	; 5f00  .5..G}......:.5.
	defb 008h,032h,01bh,035h,03ah,01dh,035h,0c6h,008h,032h,01dh,035h,03ah,01dh,035h,032h	; 5f10  .2.5:.5..2.5:.52
	defb 022h,035h,0cdh,0f7h,009h,03eh,0ffh,0c9h,02ah,026h,035h,07dh,0b4h,0c2h,032h,01fh	; 5f20  "5...>..*&5}..2.
	defb 0afh,0c9h,021h,001h,000h,0cdh,01ah,006h,02ah,0bch,033h,0cdh,00fh,003h,022h,0bch	; 5f30  ..!.....*.3...".
	defb 033h,02ah,0beh,033h,0cdh,00fh,003h,022h,0beh,033h,02ah,026h,035h,02bh,022h,026h	; 5f40  3*.3...".3*&5+"&
	defb 035h,021h,022h,035h,03ah,01dh,035h,0beh,0d2h,061h,01fh,03ah,022h,035h,032h,01dh	; 5f50  5!"5:.5..a.:"52.
	defb 035h,0cdh,0f7h,009h,0cdh,048h,00ah,0b7h,0c0h,03eh,00ch,0c9h,03ah,01fh,035h,04fh	; 5f60  5....H...>..:.5O
	defb 006h,000h,02ah,026h,035h,009h,0ebh,02ah,028h,035h,07bh,0bdh,0c2h,081h,01fh,07ah	; 5f70  ..*&5..*(5{....z
	defb 0bch,0c2h,097h,01fh,021h,01ch,035h,03ah,01fh,035h,0beh,0c2h,090h,01fh,0afh,0c9h	; 5f80  ....!.5:.5......
	defb 02ah,028h,035h,0cdh,0deh,004h,0c9h,03ah,025h,035h,0d6h,003h,032h,07bh,033h,03ah	; 5f90  *(5....:%5..2{3:
	defb 07bh,033h,03dh,032h,07bh,033h,03ch,0cah,0b0h,01fh,0cdh,074h,01eh,0c3h,09fh,01fh	; 5fa0  {3=2{3<....t....
	defb 03eh,0ffh,0c9h,02ah,026h,035h,07dh,0b4h,0c2h,0cbh,01fh,03ah,01ch,035h,0b7h,0c2h	; 5fb0  >..*&5}....:.5..
	defb 0c4h,01fh,0afh,0c9h,021h,000h,000h,0cdh,0deh,004h,0c9h,03ah,025h,035h,0d6h,003h	; 5fc0  ....!......:%5..
	defb 032h,07ch,033h,03ah,07ch,033h,03dh,032h,07ch,033h,03ch,0cah,0e4h,01fh,0cdh,028h	; 5fd0  2|3:|3=2|3<....(
	defb 01fh,0c3h,0d3h,01fh,03eh,0ffh,0c9h,00dh,00ah,044h,069h,073h,06bh,020h,066h,075h	; 5fe0  ....>....Disk fu
	defb 06ch,06ch,020h,021h,000h,032h,08dh,033h,03eh,0ffh,032h,09ah,033h,03eh,0ffh,0cdh	; 5ff0  ll !.2.3>.2.3>..
