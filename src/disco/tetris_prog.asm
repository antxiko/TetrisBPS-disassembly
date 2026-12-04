; ==========================================================================
; TETRIS - BPS (1988) - disquete v2 - prog
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x06000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
lb7f0h:	equ 0x0b7f0
lba22h:	equ 0x0ba22

; ======================================================================
; CODIGO 0x6000..0x6043  (67 bytes)
; ======================================================================


L_6000:
	di			;6000
	ld sp,0d800h		;6001
	call L_AF66		;6004
	call interrupcion_off		;6007   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	call pantalla_on		;600a   ; pantalla_on: R#1 bit 6 (BL)
	ld a,002h		;600d
	ld hl,0b985h		;600f
	call cadena_pon		;6012   ; cadena_pon: Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion
	call L_B908		;6015
	call L_B93A		;6018
	ld hl,00000h		;601b
	ld de,000a4h		;601e
	ld bc,04000h		;6021
	call lee_con_reintento		;6024   ; lee_con_reintento: Lee el bloque DE (en L
	ld hl,00000h		;6027
	ld de,000a5h		;602a
	ld bc,05000h		;602d
	call lee_con_reintento		;6030   ; lee_con_reintento: Lee el bloque DE (en L
	call canciones_ram		;6033   ; canciones_ram: Lee los bloques 167, 168 y 169 (TECHNOTRIS, KARINKA y TROIKA) en 0x1000, 0x2000
	ld a,(00000h)		;6036
	ld l,a			;6039
	ld h,000h		;603a
	ld (0a112h),hl		;603c
	ei			;603f
	jp main		;6040   ; main: El programa en C

; ----------------------------------------------------------------------
; DATOS numero_buffer: La cifra en texto que pintan los marcadores (6043, 30
;   bytes)
;   0x6043..0x6061  (30 bytes)
DATA_numero_buffer:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6043  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6053  ..............

; ======================================================================
; CODIGO 0x6061..0x6110  (175 bytes)
; ======================================================================


espera_o_tecla:		; Espera HL * 100 vueltas; vuelve 1 en cuanto se pulsa algo, 0 si no
	ld (06cb8h),hl		;6061   ; 0x6CB8 argumento de espera_o_tecla
	ld hl,00000h		;6064
	ld (06cbeh),hl		;6067   ; 0x6CBE argumento de espera_o_tecla
	ld hl,00000h		;606a
	ld (06cbah),hl		;606d   ; 0x6CBA argumento de espera_o_tecla
	jp L_607A		;6070
L_6073:
	ld hl,(06cbah)		;6073   ; 0x6CBA argumento de espera_o_tecla
	inc hl			;6076
	ld (06cbah),hl		;6077   ; 0x6CBA argumento de espera_o_tecla
L_607A:
	ld de,(06cbah)		;607a   ; 0x6CBA argumento de espera_o_tecla
	ld hl,00064h		;607e
	call L_BB70		;6081   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_60BF		;6084
	ld hl,00000h		;6087
	ld (06cbch),hl		;608a   ; 0x6CBC variable de espera_o_tecla
	jp L_6097		;608d
L_6090:
	ld hl,(06cbch)		;6090   ; 0x6CBC variable de espera_o_tecla
	inc hl			;6093
	ld (06cbch),hl		;6094   ; 0x6CBC variable de espera_o_tecla
L_6097:
	ld de,(06cbch)		;6097   ; 0x6CBC variable de espera_o_tecla
	ld hl,(06cb8h)		;609b   ; 0x6CB8 argumento de espera_o_tecla
	call L_BB70		;609e   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_60A7		;60a1
	jp L_6090		;60a4
L_60A7:
	call tecla_alguna		;60a7   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;60aa
	call c_ne		;60ad   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_60BC		;60b0
	ld hl,00001h		;60b3
	ld (06cbeh),hl		;60b6   ; 0x6CBE argumento de espera_o_tecla
	jp L_60BF		;60b9
L_60BC:
	jp L_6073		;60bc
L_60BF:
	ld hl,(06cbeh)		;60bf   ; 0x6CBE argumento de espera_o_tecla
	ret			;60c2
espera_vueltas:		; Espera HL * 100 vueltas (sin mirar el teclado)
	ld (06cc0h),hl		;60c3   ; 0x6CC0 argumento de espera_vueltas
	ld hl,00000h		;60c6
	ld (06cc6h),hl		;60c9   ; 0x6CC6 argumento de espera_vueltas
	ld hl,00000h		;60cc
	ld (06cc2h),hl		;60cf   ; 0x6CC2 argumento de espera_vueltas
	jp L_60DC		;60d2
L_60D5:
	ld hl,(06cc2h)		;60d5   ; 0x6CC2 argumento de espera_vueltas
	inc hl			;60d8
	ld (06cc2h),hl		;60d9   ; 0x6CC2 argumento de espera_vueltas
L_60DC:
	ld de,(06cc2h)		;60dc   ; 0x6CC2 argumento de espera_vueltas
	ld hl,00064h		;60e0
	call L_BB70		;60e3   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_610C		;60e6
	ld hl,00000h		;60e9
	ld (06cc4h),hl		;60ec   ; 0x6CC4 variable de espera_vueltas
	jp L_60F9		;60ef
L_60F2:
	ld hl,(06cc4h)		;60f2   ; 0x6CC4 variable de espera_vueltas
	inc hl			;60f5
	ld (06cc4h),hl		;60f6   ; 0x6CC4 variable de espera_vueltas
L_60F9:
	ld de,(06cc4h)		;60f9   ; 0x6CC4 variable de espera_vueltas
	ld hl,(06cc0h)		;60fd   ; 0x6CC0 argumento de espera_vueltas
	call L_BB70		;6100   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_6109		;6103
	jp L_60F2		;6106
L_6109:
	jp L_60D5		;6109
L_610C:
	ld hl,(06cc6h)		;610c   ; 0x6CC6 argumento de espera_vueltas
	ret			;610f

; ----------------------------------------------------------------------
; DATOS musica_vars: (cartucho) Variables de la musica: 6128 la pantalla
;   puesta (0x24 la de partida), 612A la cancion elegida, 9424 la tabla de
;   entradas del motor (1000, 1003, 1006)
;   0x6110..0x6134  (36 bytes)
DATA_6110:
	defb 012h,061h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6110  .a..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,02eh,061h,000h,010h	; 6120  .............a..
	defb 003h,010h,006h,010h	; 6130

; ======================================================================
; CODIGO 0x6134..0x629f  (363 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Pantallas de la partida: GAME OVER, pausa, efectos, marcadores, final de ronda =====
; ----------------------------------------------------------------------
game_over:		; GAME OVER: ventanas en el centro y las letras de "GAME  OVER" saliendo una a una con colores que cambian, hasta que se pulse algo o pasen 30 esperas
	ld hl,00000h		;6134
	call puntos_suma		;6137   ; puntos_suma: Suma HL a la puntuacion
	ld de,00002h		;613a
	ld hl,00008h		;613d
	call c_mul32		;6140   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6143
	ld de,00002h		;6144
	ld hl,0000ah		;6147
	call c_mul32		;614a   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	inc hl			;614d
	inc hl			;614e
	inc hl			;614f
	ld de,00009h		;6150
	add hl,de			;6153
	ld de,00005h		;6154
	ex de,hl			;6157
	call puntos_pinta		;6158   ; (cartucho) puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ld hl,0000ah		;615b   ; una ventana de color 10
	push hl			;615e
	ld hl,00007h		;615f
	push hl			;6162
	ld hl,0000ch		;6163
	push hl			;6166
	ld de,00005h		;6167
	ld hl,00011h		;616a
	call ventana_abre		;616d   ; ventana_abre: Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila)
	ld hl,0000bh		;6170   ; otra dentro, de color 11
	push hl			;6173
	ld hl,00008h		;6174
	push hl			;6177
	ld hl,0000ah		;6178
	push hl			;617b
	ld de,00003h		;617c
	ld hl,00000h		;617f
	call ventana_abre		;6182   ; ventana_abre: Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila)
	ld hl,00000h		;6185   ; 6 vueltas de 5 colores
	ld (06ccah),hl		;6188   ; 0x6CCA variable de game_over
	jp L_6195		;618b
L_618E:
	ld hl,(06ccah)		;618e   ; 0x6CCA variable de game_over
	inc hl			;6191
	ld (06ccah),hl		;6192   ; 0x6CCA variable de game_over
L_6195:
	ld de,(06ccah)		;6195   ; 0x6CCA variable de game_over
	ld hl,00005h		;6199
	call L_BB70		;619c   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_61F3		;619f
	ld hl,00000h		;61a2
	ld (06ccch),hl		;61a5   ; 0x6CCC variable de game_over
	jp L_61B2		;61a8
L_61AB:
	ld hl,(06ccch)		;61ab   ; 0x6CCC variable de game_over
	inc hl			;61ae
	ld (06ccch),hl		;61af   ; 0x6CCC variable de game_over
L_61B2:
	ld de,(06ccch)		;61b2   ; 0x6CCC variable de game_over
	ld hl,00004h		;61b6
	call L_BB70		;61b9   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_61F0		;61bc
	ld hl,0000bh		;61bf
	push hl			;61c2
	ld hl,00009h		;61c3
	push hl			;61c6
	ld hl,(06cceh)		;61c7   ; 0x6CCE variable de game_over
	push hl			;61ca
	ld hl,(06cdbh)		;61cb   ; 0x6CDB variable de game_over
	push hl			;61ce
	ld hl,(06ccch)		;61cf   ; 0x6CCC variable de game_over
	add hl,hl			;61d2
	pop de			;61d3
	add hl,de			;61d4
	ld a,(hl)			;61d5   ; HL = la palabra de (HL)
	inc hl			;61d6
	ld h,(hl)			;61d7
	ld l,a			;61d8
	pop de			;61d9
	call texto		;61da   ; el texto
	ld hl,00001h		;61dd
	call espera_o_tecla		;61e0   ; espera_o_tecla: Espera HL * 100 vueltas
	ld de,00000h		;61e3
	call c_ne		;61e6   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_61ED		;61e9
	ret			;61ec
L_61ED:
	jp L_61AB		;61ed
L_61F0:
	jp L_618E		;61f0
L_61F3:
	ld hl,0000bh		;61f3   ; el texto ya fijo
	push hl			;61f6
	ld hl,00009h		;61f7
	push hl			;61fa
	ld de,(06cceh)		;61fb   ; 0x6CCE variable de game_over
	ld hl,00002h		;61ff
	call texto		;6202   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,00000h		;6205   ; 30 esperas o una tecla
	ld (06ccah),hl		;6208   ; 0x6CCA variable de game_over
	jp L_6215		;620b
L_620E:
	ld hl,(06ccah)		;620e   ; 0x6CCA variable de game_over
	inc hl			;6211
	ld (06ccah),hl		;6212   ; 0x6CCA variable de game_over
L_6215:
	ld de,(06ccah)		;6215   ; 0x6CCA variable de game_over
	ld hl,0001eh		;6219
	call L_BB70		;621c   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_6235		;621f
	ld hl,00002h		;6222
	call espera_o_tecla		;6225   ; espera_o_tecla: Espera HL * 100 vueltas
	ld de,00000h		;6228
	call c_ne		;622b   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_6232		;622e
	ret			;6231
L_6232:
	jp L_620E		;6232
L_6235:
	ret			;6235
L_6236:
	ret			;6236
pausa:		; La pausa (ESC): una ventana con "PAUSE"
	ld hl,0000ch		;6237
	push hl			;623a
	ld hl,00007h		;623b
	push hl			;623e
	ld hl,00007h		;623f
	push hl			;6242
	ld de,00005h		;6243
	ld hl,00011h		;6246
	call ventana_abre		;6249   ; ventana_abre: Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila)
	ld hl,0000dh		;624c
	push hl			;624f
	ld hl,00008h		;6250
	push hl			;6253
	ld hl,00005h		;6254
	push hl			;6257
	ld de,00003h		;6258
	ld hl,00000h		;625b
	call ventana_abre		;625e   ; ventana_abre: Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila)
	ld hl,0000dh		;6261
	push hl			;6264
	ld hl,00009h		;6265
	push hl			;6268
	ld de,(06ce5h)		;6269   ; 0x6CE5 variable de pausa
	ld hl,00002h		;626d
	call texto		;6270   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ret			;6273
pausa_fin:		; Cierra la ventana de la pausa
	ld hl,0000ch		;6274
	push hl			;6277
	ld hl,00007h		;6278
	push hl			;627b
	ld de,00007h		;627c
	ld hl,00005h		;627f
	call ventana_cierra		;6282   ; ventana_cierra: Cierra una ventana encogiendola hasta el centro y reponiendo el fondo guardado
	ret			;6285
espera_tecla:		; (cambiada en el disco) Espera a que se pulse algo (en el cartucho SIN LLAMAR; en el disco la nombra 6292, B7B3)
	call tecla_alguna		;6286   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;6289
	call c_eq		;628c   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_6295		;628f
	jp espera_tecla		;6292   ; espera_tecla: (cambiada en el disco) Espera a que se pulse algo (en el cartucho SIN LLAMAR
L_6295:
	ret			;6295
L_6296:
	ld (06cedh),hl		;6296
	ld hl,(06cedh)		;6299
	call c_switch		;629c   ; c_switch: El switch de C

; ----------------------------------------------------------------------
; DATOS sonido_casos: La tabla del switch de sonido (629C): los seis casos
;   (62AD, 62B6, 62BF, 62C8, 62D1, 62DA) y el 0000 del final
;   0x629f..0x62ad  (14 bytes)
DATA_sonido_casos:
	defb 0adh,062h,0b6h,062h,0bfh,062h,0c8h,062h,0d1h,062h,0dah,062h,000h,000h	; 629f  .b.b.b.b.b.b..

; ======================================================================
; CODIGO 0x62ad..0x68e4  (1591 bytes)
; ======================================================================


L_62AD:
	ld hl,00004h		;62ad   ; efecto 0: el 4
	ld (06cefh),hl		;62b0
	jp sonido_manda		;62b3   ; sonido_manda: Manda al motor la orden 0x80 + el efecto elegido por el switch (6CEF)
L_62B6:
	ld hl,00006h		;62b6   ; efecto 1: el 6
	ld (06cefh),hl		;62b9
	jp sonido_manda		;62bc   ; sonido_manda: Manda al motor la orden 0x80 + el efecto elegido por el switch (6CEF)
L_62BF:
	ld hl,00001h		;62bf   ; efecto 2: el 1
	ld (06cefh),hl		;62c2
	jp sonido_manda		;62c5   ; sonido_manda: Manda al motor la orden 0x80 + el efecto elegido por el switch (6CEF)
L_62C8:
	ld hl,00000h		;62c8   ; efecto 3: el 0
	ld (06cefh),hl		;62cb
	jp sonido_manda		;62ce   ; sonido_manda: Manda al motor la orden 0x80 + el efecto elegido por el switch (6CEF)
L_62D1:
	ld hl,00003h		;62d1   ; efecto 4: el 3
	ld (06cefh),hl		;62d4
	jp sonido_manda		;62d7   ; sonido_manda: Manda al motor la orden 0x80 + el efecto elegido por el switch (6CEF)
L_62DA:
	ld hl,00005h		;62da   ; efecto 5: el 5
	ld (06cefh),hl		;62dd
	jp sonido_manda		;62e0   ; sonido_manda: Manda al motor la orden 0x80 + el efecto elegido por el switch (6CEF)
sonido_manda:		; Manda al motor la orden 0x80 + el efecto elegido por el switch (6CEF): `call 4000` con A = la orden y BC = 0
	ld hl,00080h		;62e3   ; 0x80...
	ld de,(06cefh)		;62e6   ; ...+ el efecto
	add hl,de			;62ea
	ld (06cefh),hl		;62eb   ; se guarda
	ld a,l			;62ee   ; A = la orden
	ld bc,00000h		;62ef   ; BC = 0
	call 04000h		;62f2   ; al motor de musica (0x4000)
	ret			;62f5
marcador_lineas:		; Pinta las lineas que faltan (DE - HL; 0 si se pasa) en el marcador
	ex de,hl			;62f6
	ld (06cf3h),hl		;62f7   ; 0x6CF3 argumento de marcador_lineas
	ld (06cf1h),de		;62fa   ; 0x6CF1 argumento de marcador_lineas
	ld hl,00006h		;62fe
	ld (06cf9h),hl		;6301   ; 0x6CF9 argumento de marcador_lineas
	ld hl,06043h		;6304
	ld (06cf5h),hl		;6307   ; 0x6CF5 argumento de marcador_lineas
	ld hl,(06cf3h)		;630a   ; 0x6CF3 argumento de marcador_lineas
	ld de,(06cf1h)		;630d   ; 0x6CF1 argumento de marcador_lineas
	or a			;6311
	sbc hl,de		;6312
	ld (06cf7h),hl		;6314   ; 0x6CF7 argumento de marcador_lineas
	ld de,(06cf7h)		;6317   ; 0x6CF7 argumento de marcador_lineas
	ld hl,08000h		;631b
	call c_ule		;631e   ; c_ule: HL = 1 si HL <= DE (sin signo), 0 si no
	jp c,L_632A		;6321
	ld hl,00000h		;6324
	ld (06cf7h),hl		;6327   ; 0x6CF7 argumento de marcador_lineas
L_632A:
	ld de,00006h		;632a
	ld hl,00008h		;632d
	call c_mul32		;6330   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6333
	ld de,00007h		;6334
	ld hl,0000ah		;6337
	call c_mul32		;633a   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00009h		;633d
	add hl,de			;6340
	push hl			;6341
	ld hl,06cfbh		;6342
	ld de,00007h		;6345
	ex de,hl			;6348
	call texto_fino		;6349   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,(06cf7h)		;634c   ; 0x6CF7 argumento de marcador_lineas
	push hl			;634f
	ld de,(06cf5h)		;6350   ; 0x6CF5 argumento de marcador_lineas
	ld hl,00002h		;6354
	call numero_texto		;6357   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(06cf7h)		;635a   ; 0x6CF7 argumento de marcador_lineas
	ld hl,0000ah		;635e
	call L_BB70		;6361   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_636D		;6364
	ld hl,00007h		;6367
	ld (06cf9h),hl		;636a   ; 0x6CF9 argumento de marcador_lineas
L_636D:
	ld de,(06cf9h)		;636d   ; 0x6CF9 argumento de marcador_lineas
	ld hl,00008h		;6371
	call c_mul32		;6374   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6377
	ld de,00007h		;6378
	ld hl,0000ah		;637b
	call c_mul32		;637e   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00009h		;6381
	add hl,de			;6384
	push hl			;6385
	ld de,(06cf5h)		;6386   ; 0x6CF5 argumento de marcador_lineas
	ld hl,00007h		;638a
	call texto_fino		;638d   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ret			;6390
L_6391:
	ld (06cfeh),hl		;6391
	ld hl,(0612ah)		;6394   ; 0x612A cancion
	ld (06d00h),hl		;6397
	ld hl,(06128h)		;639a   ; 0x6128 pantalla puesta
	push hl			;639d
	ld hl,00050h		;639e
	push hl			;63a1
	ld de,(06cfeh)		;63a2
	ld hl,0000eh		;63a6
	call c_mul32		;63a9   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;63ac   ; quita de la pila el argumento que se le paso
	add hl,de			;63ad
	pop de			;63ae
	call c_ne		;63af   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_63F0		;63b2
	call fundido_salida		;63b5   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	call pantalla_off		;63b8   ; pantalla_off: R#1 bit 6 a 0
	ld hl,00050h		;63bb
	push hl			;63be
	ld de,(06cfeh)		;63bf
	ld hl,0000eh		;63c3
	call c_mul32		;63c6   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;63c9   ; quita de la pila el argumento que se le paso
	add hl,de			;63ca
	call imagen_cruda		;63cb   ; imagen_cruda: Una pantalla entera desde el disco
	ld de,(06cfeh)		;63ce
	ld hl,00005h		;63d2
	call c_eq		;63d5   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_63E4		;63d8
	ld hl,00005h		;63db
	ld (0612ah),hl		;63de   ; 0x612A cancion
	jp L_63EA		;63e1
L_63E4:
	ld hl,00006h		;63e4   ; si no, cancion 6
	ld (0612ah),hl		;63e7   ; 0x612A cancion
L_63EA:
	ld hl,00000h		;63ea
	call L_6447		;63ed
L_63F0:
	ld hl,00050h		;63f0
	push hl			;63f3
	ld de,(06cfeh)		;63f4
	ld hl,0000eh		;63f8
	call c_mul32		;63fb   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;63fe   ; quita de la pila el argumento que se le paso
	add hl,de			;63ff
	ld (06128h),hl		;6400   ; 0x6128 pantalla puesta
	ld hl,(06d00h)		;6403
	ld (0612ah),hl		;6406   ; 0x612A cancion
	ld de,(06cfeh)		;6409
	ld hl,00005h		;640d
	call c_eq		;6410   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_6429		;6413
L_6416:
	call tecla_alguna		;6416   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;6419
	call c_eq		;641c   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_6425		;641f
	jp L_6416		;6422
L_6425:
	ret			;6425
L_6426:
	jp L_6446		;6426
L_6429:
	call musica_estado		;6429   ; musica_estado: Pregunta al motor (orden 8)
	ld de,00015h		;642c
	ex de,hl			;642f
	call L_BB70		;6430
	jp c,L_6446		;6433
	call tecla_alguna		;6436   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;6439
	call c_ne		;643c   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_6443		;643f
	ret			;6442
L_6443:
	jp L_6429		;6443
L_6446:
	ret			;6446
L_6447:
	ld (06d02h),hl		;6447
	ld hl,01000h		;644a
	ld (06d04h),hl		;644d
	ld hl,(0612ah)		;6450   ; 0x612A cancion
	ld a,h			;6453
	or l			;6454
	jp z,L_646A		;6455
	ld hl,(06d04h)		;6458
	push hl			;645b
	ld hl,(0612ah)		;645c   ; 0x612A cancion
	dec hl			;645f
	add hl,hl			;6460
	pop de			;6461
	add hl,de			;6462
	ld a,(hl)			;6463   ; HL = la palabra de (HL)
	inc hl			;6464
	ld h,(hl)			;6465
	ld l,a			;6466
	call musica_pon_disco		;6467   ; musica_pon_disco: Pone la cancion 612A leyendola del disco (BA34
L_646A:
	ld de,00000h		;646a
	ld hl,00000h		;646d
	ld b,000h		;6470
	ld c,0d4h		;6472
	call hmmm		;6474   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	call espera_vdp		;6477   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	call pon_screen8		;647a   ; pon_screen8: R#0 = 0x0E (G7, SCREEN 8), pantalla encendida y la interrupcion (en el cartucho
	call pantalla_on		;647d   ; pantalla_on: R#1 bit 6 (BL)
	ret			;6480
marcador_vidas:		; Pinta las vidas (HL)
	ld (06d06h),hl		;6481   ; 0x6D06 argumento de marcador_vidas
	ld de,00006h		;6484
	ld hl,00008h		;6487
	call c_mul32		;648a   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;648d
	call c_mul32		;6490   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6493
	ld de,00004h		;6494
	ld hl,0000ah		;6497
	call c_mul32		;649a   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;649d   ; quita de la pila el argumento que se le paso
	add hl,de			;649e
	ld de,00007h		;649f
	add hl,de			;64a2
	ld de,00009h		;64a3
	add hl,de			;64a6
	ld (06d08h),hl		;64a7   ; 0x6D08 variable de marcador_vidas
	ld de,00006h		;64aa
	ld hl,00008h		;64ad
	call c_mul32		;64b0   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;64b3
	ld de,00004h		;64b4
	ld hl,0000ah		;64b7
	call c_mul32		;64ba   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00007h		;64bd
	add hl,de			;64c0
	ld de,00009h		;64c1
	add hl,de			;64c4
	push hl			;64c5
	ld hl,06d0ch		;64c6
	ld de,00007h		;64c9
	ex de,hl			;64cc
	call texto_fino		;64cd   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,00000h		;64d0
	ld (06d0ah),hl		;64d3   ; 0x6D0A variable de marcador_vidas
	jp L_64E0		;64d6
L_64D9:
	ld hl,(06d0ah)		;64d9   ; 0x6D0A variable de marcador_vidas
	inc hl			;64dc
	ld (06d0ah),hl		;64dd   ; 0x6D0A variable de marcador_vidas
L_64E0:
	ld de,(06d0ah)		;64e0   ; 0x6D0A variable de marcador_vidas
	ld hl,(06d06h)		;64e4   ; 0x6D06 argumento de marcador_vidas
	call L_BB70		;64e7   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_6512		;64ea
	ld de,(06d08h)		;64ed   ; 0x6D08 variable de marcador_vidas
	ld hl,00008h		;64f1
	call pinta_bloque		;64f4   ; pinta_bloque: Pinta el bloque L (los cuadros de 8 x 8 de las piezas, guardados en la fila 0xD4
	ld hl,(06d08h)		;64f7   ; 0x6D08 variable de marcador_vidas
	push hl			;64fa
	ld de,00100h		;64fb
	ld hl,00002h		;64fe
	call c_mul32		;6501   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;6504
	call c_mul32		;6507   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;650a   ; quita de la pila el argumento que se le paso
	add hl,de			;650b
	ld (06d08h),hl		;650c   ; 0x6D08 variable de marcador_vidas
	jp L_64D9		;650f
L_6512:
	ret			;6512
marcador_ronda:		; Pinta la ronda (HL) y la fase (DE)
	ex de,hl			;6513
	ld (06d12h),hl		;6514   ; 0x6D12 argumento de marcador_ronda
	ld (06d10h),de		;6517   ; 0x6D10 argumento de marcador_ronda
	ld hl,06043h		;651b
	ld (06d14h),hl		;651e   ; 0x6D14 argumento de marcador_ronda
	ld hl,(06d12h)		;6521   ; 0x6D12 argumento de marcador_ronda
	push hl			;6524
	ld de,(06d14h)		;6525   ; 0x6D14 argumento de marcador_ronda
	ld hl,00002h		;6529
	call numero_texto		;652c   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,00007h		;652f
	ld hl,00008h		;6532
	call c_mul32		;6535   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6538
	ld de,00009h		;6539
	ld hl,0000ah		;653c
	call c_mul32		;653f   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00005h		;6542
	add hl,de			;6545
	ld de,00009h		;6546
	add hl,de			;6549
	push hl			;654a
	ld de,(06d14h)		;654b   ; 0x6D14 argumento de marcador_ronda
	ld hl,00007h		;654f
	call texto_fino		;6552   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,(06d10h)		;6555   ; 0x6D10 argumento de marcador_ronda
	push hl			;6558
	ld de,(06d14h)		;6559   ; 0x6D14 argumento de marcador_ronda
	ld hl,00002h		;655d
	call numero_texto		;6560   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,00007h		;6563
	ld hl,00008h		;6566
	call c_mul32		;6569   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;656c
	ld de,0000bh		;656d
	ld hl,0000ah		;6570
	call c_mul32		;6573   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00009h		;6576
	add hl,de			;6579
	ld de,00009h		;657a
	add hl,de			;657d
	push hl			;657e
	ld de,(06d14h)		;657f   ; 0x6D14 argumento de marcador_ronda
	ld hl,00007h		;6583
	call texto_fino		;6586   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,00000h		;6589
	call puntos_suma		;658c   ; puntos_suma: Suma HL a la puntuacion
	ld de,00002h		;658f
	ld hl,00008h		;6592
	call c_mul32		;6595   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6598
	ld de,00002h		;6599
	ld hl,0000ah		;659c
	call c_mul32		;659f   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	inc hl			;65a2
	inc hl			;65a3
	inc hl			;65a4
	ld de,00009h		;65a5
	add hl,de			;65a8
	ld de,00005h		;65a9
	ex de,hl			;65ac
	call puntos_pinta		;65ad   ; (cartucho) puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ret			;65b0
pantalla_partida:		; (cartucho) Pone la pantalla de la partida (si no estaba: imagen B7B9 y paleta 9B9F) y el marcador
	ld (06d16h),hl		;65b1   ; 0x6D16 argumento de pantalla_partida
	ld de,(06128h)		;65b4   ; 0x6128 pantalla puesta
	ld hl,00024h		;65b8
	call c_ne		;65bb   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_65D3		;65be
	call fundido_salida		;65c1   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	ld de,00007h		;65c4
	ld hl,00024h		;65c7
	call imagen_rle_disco		;65ca   ; imagen_partida: La pantalla de la partida a la VRAM
	ld hl,068e4h		;65cd
	call L_A573		;65d0   ; fundido_entrada: Pone la musica de 612A, enciende la pantalla y lleva la paleta de trabajo hasta
L_65D3:
	ld hl,00024h		;65d3
	ld (06128h),hl		;65d6   ; 0x6128 pantalla puesta
	ld hl,00000h		;65d9
	call puntos_suma		;65dc   ; puntos_suma: Suma HL a la puntuacion
	ld de,00002h		;65df
	ld hl,00008h		;65e2
	call c_mul32		;65e5   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;65e8
	ld de,00002h		;65e9
	ld hl,0000ah		;65ec
	call c_mul32		;65ef   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	inc hl			;65f2
	inc hl			;65f3
	inc hl			;65f4
	ld de,00009h		;65f5
	add hl,de			;65f8
	ld de,00005h		;65f9
	ex de,hl			;65fc
	call puntos_pinta		;65fd   ; (cartucho) puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ret			;6600
texto:		; Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL: letras de 8 puntos (B848)
	ld (06d1ch),hl		;6601   ; 0x6D1C argumento de texto
	ld (06d1eh),de		;6604   ; 0x6D1E argumento de texto
	pop de			;6608
	pop hl			;6609
	ld (06d1ah),hl		;660a   ; 0x6D1A argumento de texto
	pop hl			;660d
	ld (06d18h),hl		;660e   ; 0x6D18 argumento de texto
	push de			;6611
	ld de,(06d18h)		;6612   ; 0x6D18 argumento de texto
	ld hl,00800h		;6616
	call c_mul32		;6619   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;661c
	ld de,(06d1ah)		;661d   ; 0x6D1A argumento de texto
	ld hl,0000ah		;6621
	call c_mul32		;6624   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;6627   ; quita de la pila el argumento que se le paso
	add hl,de			;6628
	ld (06d20h),hl		;6629   ; 0x6D20 variable de texto
L_662C:
	ld hl,(06d1eh)		;662c   ; 0x6D1E argumento de texto
	ld l,(hl)			;662f
	ld h,000h		;6630
	ld a,h			;6632
	or l			;6633
	jp z,L_665A		;6634
	ld hl,(06d1eh)		;6637   ; 0x6D1E argumento de texto
	push hl			;663a
	ld de,(06d20h)		;663b   ; 0x6D20 variable de texto
	ld hl,(06d1ch)		;663f   ; 0x6D1C argumento de texto
	call letra_pinta		;6642   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(06d1eh)		;6645   ; 0x6D1E argumento de texto
	inc hl			;6648
	ld (06d1eh),hl		;6649   ; 0x6D1E argumento de texto
	ld de,(06d20h)		;664c   ; 0x6D20 variable de texto
	ld hl,00800h		;6650
	add hl,de			;6653
	ld (06d20h),hl		;6654   ; 0x6D20 variable de texto
	jp L_662C		;6657
L_665A:
	ret			;665a
texto7:		; Pinta la cadena DE con letras de 7 puntos (B8A0)
	ld (06d26h),hl		;665b   ; 0x6D26 argumento de texto7
	ld (06d28h),de		;665e   ; 0x6D28 argumento de texto7
	pop de			;6662
	pop hl			;6663
	ld (06d24h),hl		;6664   ; 0x6D24 argumento de texto7
	pop hl			;6667
	ld (06d22h),hl		;6668   ; 0x6D22 argumento de texto7
	push de			;666b
	ld de,(06d22h)		;666c   ; 0x6D22 argumento de texto7
	ld hl,00700h		;6670
	call c_mul32		;6673   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6676
	ld de,(06d24h)		;6677   ; 0x6D24 argumento de texto7
	ld hl,0000ah		;667b
	call c_mul32		;667e   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;6681   ; quita de la pila el argumento que se le paso
	add hl,de			;6682
	ld (06d2ah),hl		;6683   ; 0x6D2A variable de texto7
L_6686:
	ld hl,(06d28h)		;6686   ; 0x6D28 argumento de texto7
	ld l,(hl)			;6689
	ld h,000h		;668a
	ld a,h			;668c
	or l			;668d
	jp z,L_66B4		;668e
	ld hl,(06d28h)		;6691   ; 0x6D28 argumento de texto7
	push hl			;6694
	ld de,(06d2ah)		;6695   ; 0x6D2A variable de texto7
	ld hl,(06d26h)		;6699   ; 0x6D26 argumento de texto7
	call letra_pinta7		;669c   ; letra_pinta7: Como letra_pinta, con letras de 7 puntos de ancho
	ld hl,(06d28h)		;669f   ; 0x6D28 argumento de texto7
	inc hl			;66a2
	ld (06d28h),hl		;66a3   ; 0x6D28 argumento de texto7
	ld de,(06d2ah)		;66a6   ; 0x6D2A variable de texto7
	ld hl,00700h		;66aa
	add hl,de			;66ad
	ld (06d2ah),hl		;66ae   ; 0x6D2A variable de texto7
	jp L_6686		;66b1
L_66B4:
	ret			;66b4
texto_fino:		; Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld (06d30h),hl		;66b5   ; 0x6D30 argumento de texto_fino
	ld (06d32h),de		;66b8   ; 0x6D32 argumento de texto_fino
	pop de			;66bc
	pop hl			;66bd
	ld (06d2eh),hl		;66be   ; 0x6D2E argumento de texto_fino
	pop hl			;66c1
	ld (06d2ch),hl		;66c2   ; 0x6D2C argumento de texto_fino
	push de			;66c5
	ld de,(06d2ch)		;66c6   ; 0x6D2C argumento de texto_fino
	ld hl,00100h		;66ca
	call c_mul32		;66cd   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(06d2eh)		;66d0   ; 0x6D2E argumento de texto_fino
	add hl,de			;66d4
	ld (06d34h),hl		;66d5   ; 0x6D34 variable de texto_fino
L_66D8:
	ld hl,(06d32h)		;66d8   ; 0x6D32 argumento de texto_fino
	ld l,(hl)			;66db
	ld h,000h		;66dc
	ld a,h			;66de
	or l			;66df
	jp z,L_6706		;66e0
	ld hl,(06d32h)		;66e3   ; 0x6D32 argumento de texto_fino
	push hl			;66e6
	ld de,(06d34h)		;66e7   ; 0x6D34 variable de texto_fino
	ld hl,(06d30h)		;66eb   ; 0x6D30 argumento de texto_fino
	call letra_pinta		;66ee   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(06d32h)		;66f1   ; 0x6D32 argumento de texto_fino
	inc hl			;66f4
	ld (06d32h),hl		;66f5   ; 0x6D32 argumento de texto_fino
	ld de,(06d34h)		;66f8   ; 0x6D34 variable de texto_fino
	ld hl,00800h		;66fc
	add hl,de			;66ff
	ld (06d34h),hl		;6700   ; 0x6D34 variable de texto_fino
	jp L_66D8		;6703
L_6706:
	ret			;6706
L_6707:
	ret			;6707
pinta_dibujo:		; Pinta un dibujo de 4 x 4 (BC) de bloques HL en la casilla (DE, pila); con -1 en las dos, en el recuadro de la siguiente
	pop ix		;6708
	pop iy		;670a
	push iy		;670c
	push hl			;670e
	push de			;670f
	ld d,b			;6710
	ld e,c			;6711
	push iy		;6712
	pop hl			;6714
	push ix		;6715
	ld (06d3ah),hl		;6717   ; 0x6D3A argumento de pinta_dibujo
	ld (06d3eh),de		;671a   ; 0x6D3E argumento de pinta_dibujo
	pop de			;671e
	pop hl			;671f
	ld (06d38h),hl		;6720   ; 0x6D38 variable de pinta_dibujo
	pop hl			;6723
	ld (06d36h),hl		;6724   ; 0x6D36 variable de pinta_dibujo
	push de			;6727
	ld hl,00009h		;6728
	ld (06d40h),hl		;672b   ; 0x6D40 variable de pinta_dibujo
	ld hl,00001h		;672e
	ld (06d42h),hl		;6731   ; 0x6D42 variable de pinta_dibujo
	ld hl,00000h		;6734
	ld (06d44h),hl		;6737   ; 0x6D44 variable de pinta_dibujo
	ld hl,00000h		;673a
	ld (06d46h),hl		;673d   ; 0x6D46 variable de pinta_dibujo
	ld hl,00000h		;6740
	inc hl			;6743
	inc hl			;6744
	ld (06d3ch),hl		;6745   ; 0x6D3C variable de pinta_dibujo
	ld de,(06d36h)		;6748   ; 0x6D36 variable de pinta_dibujo
	ld hl,08000h		;674c
	call c_ule		;674f   ; c_ule: HL = 1 si HL <= DE (sin signo), 0 si no
	push hl			;6752
	ld de,(06d38h)		;6753   ; 0x6D38 variable de pinta_dibujo
	ld hl,08000h		;6757
	call c_ule		;675a   ; c_ule: HL = 1 si HL <= DE (sin signo), 0 si no
	pop de			;675d   ; quita de la pila el argumento que se le paso
	call c_or		;675e   ; c_or: HL = HL | DE
	ld a,h			;6761
	or l			;6762
	jp z,L_6794		;6763
	ld hl,00000h		;6766
	ld (06d38h),hl		;6769   ; 0x6D38 variable de pinta_dibujo
	ld (06d36h),hl		;676c   ; 0x6D36 variable de pinta_dibujo
	ld hl,00100h		;676f
	inc hl			;6772
	inc hl			;6773
	inc hl			;6774
	ld de,00009h		;6775
	add hl,de			;6778
	ld (06d3ch),hl		;6779   ; 0x6D3C variable de pinta_dibujo
	ld hl,00019h		;677c
	ld (06d40h),hl		;677f   ; 0x6D40 variable de pinta_dibujo
	ld hl,00004h		;6782
	ld (06d42h),hl		;6785   ; 0x6D42 variable de pinta_dibujo
	ld hl,00000h		;6788
	ld (06d44h),hl		;678b   ; 0x6D44 variable de pinta_dibujo
	ld hl,00000h		;678e
	ld (06d46h),hl		;6791   ; 0x6D46 variable de pinta_dibujo
L_6794:
	ld de,(06d38h)		;6794   ; 0x6D38 variable de pinta_dibujo
	ld hl,(06d42h)		;6798   ; 0x6D42 variable de pinta_dibujo
	add hl,de			;679b
	ld (06d4ah),hl		;679c   ; 0x6D4A variable de pinta_dibujo
	jp L_67A9		;679f
L_67A2:
	ld hl,(06d4ah)		;67a2   ; 0x6D4A variable de pinta_dibujo
	inc hl			;67a5
	ld (06d4ah),hl		;67a6   ; 0x6D4A variable de pinta_dibujo
L_67A9:
	ld hl,(06d4ah)		;67a9   ; 0x6D4A variable de pinta_dibujo
	push hl			;67ac
	ld de,(06d38h)		;67ad   ; 0x6D38 variable de pinta_dibujo
	ld hl,(06d42h)		;67b1   ; 0x6D42 variable de pinta_dibujo
	add hl,de			;67b4
	ld de,00004h		;67b5
	add hl,de			;67b8
	pop de			;67b9
	call L_BB70		;67ba   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_682F		;67bd
	ld hl,(06d36h)		;67c0   ; 0x6D36 variable de pinta_dibujo
	ld (06d48h),hl		;67c3   ; 0x6D48 variable de pinta_dibujo
	jp L_67D0		;67c6
L_67C9:
	ld hl,(06d48h)		;67c9   ; 0x6D48 variable de pinta_dibujo
	inc hl			;67cc
	ld (06d48h),hl		;67cd   ; 0x6D48 variable de pinta_dibujo
L_67D0:
	ld hl,(06d48h)		;67d0   ; 0x6D48 variable de pinta_dibujo
	push hl			;67d3
	ld de,(06d36h)		;67d4   ; 0x6D36 variable de pinta_dibujo
	ld hl,00004h		;67d8
	add hl,de			;67db
	pop de			;67dc
	call L_BB70		;67dd   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_682C		;67e0
	ld hl,(06d3eh)		;67e3   ; 0x6D3E argumento de pinta_dibujo
	ld l,(hl)			;67e6
	ld h,000h		;67e7
	ld (06d4ch),hl		;67e9   ; 0x6D4C variable de pinta_dibujo
	ld hl,(06d3eh)		;67ec   ; 0x6D3E argumento de pinta_dibujo
	inc hl			;67ef
	ld (06d3eh),hl		;67f0   ; 0x6D3E argumento de pinta_dibujo
	ld de,(06d4ch)		;67f3   ; 0x6D4C variable de pinta_dibujo
	ld hl,00000h		;67f7
	call L_BB7A		;67fa   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_6829		;67fd
	ld a,(06d48h)		;6800   ; 0x6D48 variable de pinta_dibujo
	ld l,a			;6803
	ld a,(06d40h)		;6804   ; 0x6D40 variable de pinta_dibujo
	add a,l			;6807
	add a,a			;6808
	add a,a			;6809
	add a,a			;680a
	ld d,a			;680b
	ld a,(06d4ah)		;680c   ; 0x6D4A variable de pinta_dibujo
	ld l,a			;680f
	ld a,(06d46h)		;6810   ; 0x6D46 variable de pinta_dibujo
	add a,l			;6813
	add a,a			;6814
	add a,a			;6815
	add a,a			;6816
	ld e,a			;6817
	ld hl,(06d3ch)		;6818   ; 0x6D3C variable de pinta_dibujo
	add hl,de			;681b
	ld (06d4eh),hl		;681c   ; 0x6D4E variable de pinta_dibujo
	ld de,(06d4eh)		;681f   ; 0x6D4E variable de pinta_dibujo
	ld hl,(06d3ah)		;6823   ; 0x6D3A argumento de pinta_dibujo
	call pinta_bloque		;6826   ; pinta_bloque: Pinta el bloque L (los cuadros de 8 x 8 de las piezas, guardados en la fila 0xD4
L_6829:
	jp L_67C9		;6829
L_682C:
	jp L_67A2		;682c
L_682F:
	ret			;682f
itoa:		; Escribe el numero HL en la cadena DE (en base BC, con A040) y la devuelve
	pop ix		;6830
	push hl			;6832
	push ix		;6833
	ld h,b			;6835
	ld l,c			;6836
	ld (06d52h),hl		;6837   ; 0x6D52 argumento de itoa
	ld (06d54h),de		;683a   ; 0x6D54 argumento de itoa
	pop de			;683e
	pop hl			;683f
	ld (06d50h),hl		;6840   ; 0x6D50 argumento de itoa
	push de			;6843
	ld hl,(06d50h)		;6844   ; 0x6D50 argumento de itoa
	push hl			;6847
	ld de,(06d54h)		;6848   ; 0x6D54 argumento de itoa
	ld hl,00002h		;684c
	call numero_texto		;684f   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,(06d54h)		;6852   ; 0x6D54 argumento de itoa
	ret			;6855
pinta_filas:		; Pinta las filas del pozo de HL a DE desde BC: un bloque por casilla
	ld (06d56h),hl		;6856   ; 0x6D56 argumento de pinta_filas
	ld (06d58h),de		;6859   ; 0x6D58 argumento de pinta_filas
	ld (06d5ah),bc		;685d   ; 0x6D5A argumento de pinta_filas
	jp L_6871		;6861
pinta_filas2:		; Como pinta_filas con los argumentos en otro orden
	ld (06d5ah),hl		;6864   ; 0x6D5A argumento de pinta_filas
	ld (06d58h),de		;6867   ; 0x6D58 argumento de pinta_filas
	pop de			;686b
	pop hl			;686c
	ld (06d56h),hl		;686d   ; 0x6D56 argumento de pinta_filas
	push de			;6870
L_6871:
	ld hl,(06d56h)		;6871   ; 0x6D56 argumento de pinta_filas
	inc hl			;6874
	inc hl			;6875
	ld (06d5ch),hl		;6876   ; 0x6D5C argumento de pinta_filas2
	jp L_6883		;6879
L_687C:
	ld hl,(06d5ch)		;687c   ; 0x6D5C argumento de pinta_filas2
	inc hl			;687f
	ld (06d5ch),hl		;6880   ; 0x6D5C argumento de pinta_filas2
L_6883:
	ld hl,(06d5ch)		;6883   ; 0x6D5C argumento de pinta_filas2
	push hl			;6886
	ld hl,(06d58h)		;6887   ; 0x6D58 argumento de pinta_filas
	inc hl			;688a
	inc hl			;688b
	pop de			;688c
	call c_uge		;688d   ; c_uge: HL = 1 si HL >= DE (sin signo), 0 si no
	jp c,L_68E3		;6890
	ld hl,0000bh		;6893
	ld (06d5eh),hl		;6896   ; 0x6D5E variable de pinta_filas2
	jp L_68A3		;6899
L_689C:
	ld hl,(06d5eh)		;689c   ; 0x6D5E variable de pinta_filas2
	inc hl			;689f
	ld (06d5eh),hl		;68a0   ; 0x6D5E variable de pinta_filas2
L_68A3:
	ld de,(06d5eh)		;68a3   ; 0x6D5E variable de pinta_filas2
	ld hl,00015h		;68a7
	call L_BB70		;68aa   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_68E0		;68ad
	ld hl,(06d5ah)		;68b0   ; 0x6D5A argumento de pinta_filas
	ld l,(hl)			;68b3
	ld h,000h		;68b4
	ld (06d62h),hl		;68b6   ; 0x6D62 variable de pinta_filas2
	ld hl,(06d5ah)		;68b9   ; 0x6D5A argumento de pinta_filas
	inc hl			;68bc
	ld (06d5ah),hl		;68bd   ; 0x6D5A argumento de pinta_filas
	ld a,(06d5eh)		;68c0   ; 0x6D5E variable de pinta_filas2
	add a,a			;68c3
	add a,a			;68c4
	add a,a			;68c5
	ld h,a			;68c6
	ld a,(06d5ch)		;68c7   ; 0x6D5C argumento de pinta_filas2
	add a,a			;68ca
	add a,a			;68cb
	add a,a			;68cc
	ld l,a			;68cd
	inc hl			;68ce
	inc hl			;68cf
	ld (06d60h),hl		;68d0   ; 0x6D60 variable de pinta_filas2
	ld de,(06d60h)		;68d3   ; 0x6D60 variable de pinta_filas2
	ld hl,(06d62h)		;68d7   ; 0x6D62 variable de pinta_filas2
	call pinta_bloque		;68da   ; pinta_bloque: Pinta el bloque L (los cuadros de 8 x 8 de las piezas, guardados en la fila 0xD4
	jp L_689C		;68dd
L_68E0:
	jp L_687C		;68e0
L_68E3:
	ret			;68e3

; ----------------------------------------------------------------------
; DATOS paleta_partida: La paleta de la partida, 16 colores de 2 bytes
;   (0RRR0BBB, 00000GGG): igual que la del cartucho (9B9F). La usan 65CD y
;   7E2B
;   0x68e4..0x6904  (32 bytes)
DATA_paleta_partida:
	defb 000h,000h,017h,001h,071h,001h,065h,002h,011h,006h,027h,006h,063h,006h,066h,006h	; 68e4  ....q.e...'.c.f.
	defb 002h,001h,003h,000h,055h,005h,030h,003h,005h,004h,020h,002h,050h,004h,050h,003h	; 68f4  ....U.0... .P.P.

; ======================================================================
; CODIGO 0x6904..0x6cb8  (948 bytes)
; ======================================================================


ventana_abre:		; Abre una ventana de color HL en (DE, Y) de ancho y alto en casillas (pila): guarda el fondo (6AE9) y la dibuja creciendo desde el centro
	ld (06d7ch),hl		;6904   ; 0x6D7C argumento de ventana_abre
	ld (06d6ah),de		;6907   ; 0x6D6A argumento de ventana_abre
	pop de			;690b
	pop hl			;690c
	ld (06d68h),hl		;690d   ; 0x6D68 argumento de ventana_abre
	pop hl			;6910
	ld (06d66h),hl		;6911   ; 0x6D66 argumento de ventana_abre
	pop hl			;6914
	ld (06d64h),hl		;6915   ; 0x6D64 argumento de ventana_abre
	push de			;6918
	ld de,(06d64h)		;6919   ; 0x6D64 argumento de ventana_abre
	ld hl,00008h		;691d
	call c_mul32		;6920   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;6923
	dec hl			;6924
	ld (06d64h),hl		;6925   ; 0x6D64 argumento de ventana_abre
	ld de,(06d66h)		;6928   ; 0x6D66 argumento de ventana_abre
	ld hl,0000ah		;692c
	call c_mul32		;692f   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;6932
	dec hl			;6933
	ld (06d66h),hl		;6934   ; 0x6D66 argumento de ventana_abre
	ld de,(06d68h)		;6937   ; 0x6D68 argumento de ventana_abre
	ld hl,00008h		;693b
	call c_mul32		;693e   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;6941
	add hl,de			;6944
	ld (06d68h),hl		;6945   ; 0x6D68 argumento de ventana_abre
	ld de,(06d6ah)		;6948   ; 0x6D6A argumento de ventana_abre
	ld hl,0000ah		;694c
	call c_mul32		;694f   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;6952
	add hl,de			;6955
	ld (06d6ah),hl		;6956   ; 0x6D6A argumento de ventana_abre
	ld hl,(06d7ch)		;6959   ; 0x6D7C argumento de ventana_abre
	ld a,h			;695c
	or l			;695d
	jp z,L_6976		;695e
	ld hl,(06d64h)		;6961   ; 0x6D64 argumento de ventana_abre
	push hl			;6964
	ld hl,(06d66h)		;6965   ; 0x6D66 argumento de ventana_abre
	push hl			;6968
	ld hl,(06d68h)		;6969   ; 0x6D68 argumento de ventana_abre
	inc hl			;696c
	push hl			;696d
	ld hl,(06d6ah)		;696e   ; 0x6D6A argumento de ventana_abre
	inc hl			;6971
	pop de			;6972
	call fondo_guarda		;6973   ; fondo_guarda: Copia (HMMM) un rectangulo de la pantalla a la zona escondida
L_6976:
	ld de,(06d68h)		;6976   ; 0x6D68 argumento de ventana_abre
	ld hl,00002h		;697a
	call c_udiv_de		;697d   ; c_udiv_de: Division sin signo
	ld (06d72h),hl		;6980   ; 0x6D72 variable de ventana_abre
	ld de,(06d6ah)		;6983   ; 0x6D6A argumento de ventana_abre
	ld hl,00002h		;6987
	call c_udiv_de		;698a   ; c_udiv_de: Division sin signo
	ld (06d74h),hl		;698d   ; 0x6D74 variable de ventana_abre
	ld de,(06d64h)		;6990   ; 0x6D64 argumento de ventana_abre
	ld hl,(06d72h)		;6994   ; 0x6D72 variable de ventana_abre
	add hl,de			;6997
	ld (06d6eh),hl		;6998   ; 0x6D6E variable de ventana_abre
	ld de,(06d66h)		;699b   ; 0x6D66 argumento de ventana_abre
	ld hl,(06d74h)		;699f   ; 0x6D74 variable de ventana_abre
	add hl,de			;69a2
	ld (06d70h),hl		;69a3   ; 0x6D70 variable de ventana_abre
	ld hl,00000h		;69a6
	ld (06d78h),hl		;69a9   ; 0x6D78 variable de ventana_abre
	ld (06d76h),hl		;69ac   ; 0x6D76 variable de ventana_abre
	ld hl,(06d72h)		;69af   ; 0x6D72 variable de ventana_abre
	ld (06d7ah),hl		;69b2   ; 0x6D7A variable de ventana_abre
	ld de,(06d72h)		;69b5   ; 0x6D72 variable de ventana_abre
	ld hl,(06d74h)		;69b9   ; 0x6D74 variable de ventana_abre
	call L_BB70		;69bc   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_69C8		;69bf
	ld hl,(06d74h)		;69c2   ; 0x6D74 variable de ventana_abre
	ld (06d7ah),hl		;69c5   ; 0x6D7A variable de ventana_abre
L_69C8:
	ld hl,00001h		;69c8
	ld (06d6ch),hl		;69cb   ; 0x6D6C variable de ventana_abre
	jp L_69D8		;69ce
L_69D1:
	ld hl,(06d6ch)		;69d1   ; 0x6D6C variable de ventana_abre
	inc hl			;69d4
	ld (06d6ch),hl		;69d5   ; 0x6D6C variable de ventana_abre
L_69D8:
	ld de,(06d6ch)		;69d8   ; 0x6D6C variable de ventana_abre
	ld hl,(06d7ah)		;69dc   ; 0x6D7A variable de ventana_abre
	call c_uge		;69df   ; c_uge: HL = 1 si HL >= DE (sin signo), 0 si no
	jp c,L_6ABA		;69e2
	ld hl,(06d6eh)		;69e5   ; 0x6D6E variable de ventana_abre
	ld de,(06d76h)		;69e8   ; 0x6D76 variable de ventana_abre
	or a			;69ec
	sbc hl,de		;69ed
	push hl			;69ef
	ld hl,(06d70h)		;69f0   ; 0x6D70 variable de ventana_abre
	ld de,(06d78h)		;69f3   ; 0x6D78 variable de ventana_abre
	or a			;69f7
	sbc hl,de		;69f8
	push hl			;69fa
	ld de,(06d76h)		;69fb   ; 0x6D76 variable de ventana_abre
	ld hl,(06d76h)		;69ff   ; 0x6D76 variable de ventana_abre
	add hl,de			;6a02
	inc hl			;6a03
	push hl			;6a04
	ld de,00001h		;6a05
	ld hl,(06d7ch)		;6a08   ; 0x6D7C argumento de ventana_abre
	call rectangulo		;6a0b   ; rectangulo: HMMV
	ld hl,(06d6eh)		;6a0e   ; 0x6D6E variable de ventana_abre
	ld de,(06d76h)		;6a11   ; 0x6D76 variable de ventana_abre
	or a			;6a15
	sbc hl,de		;6a16
	push hl			;6a18
	ld de,(06d70h)		;6a19   ; 0x6D70 variable de ventana_abre
	ld hl,(06d78h)		;6a1d   ; 0x6D78 variable de ventana_abre
	add hl,de			;6a20
	push hl			;6a21
	ld de,(06d76h)		;6a22   ; 0x6D76 variable de ventana_abre
	ld hl,(06d76h)		;6a26   ; 0x6D76 variable de ventana_abre
	add hl,de			;6a29
	inc hl			;6a2a
	push hl			;6a2b
	ld de,00001h		;6a2c
	ld hl,(06d7ch)		;6a2f   ; 0x6D7C argumento de ventana_abre
	call rectangulo		;6a32   ; rectangulo: HMMV
	ld hl,(06d6eh)		;6a35   ; 0x6D6E variable de ventana_abre
	ld de,(06d76h)		;6a38   ; 0x6D76 variable de ventana_abre
	or a			;6a3c
	sbc hl,de		;6a3d
	push hl			;6a3f
	ld hl,(06d70h)		;6a40   ; 0x6D70 variable de ventana_abre
	ld de,(06d78h)		;6a43   ; 0x6D78 variable de ventana_abre
	or a			;6a47
	sbc hl,de		;6a48
	push hl			;6a4a
	ld hl,00001h		;6a4b
	push hl			;6a4e
	ld de,(06d78h)		;6a4f   ; 0x6D78 variable de ventana_abre
	ld hl,(06d78h)		;6a53   ; 0x6D78 variable de ventana_abre
	add hl,de			;6a56
	inc hl			;6a57
	ld de,(06d7ch)		;6a58   ; 0x6D7C argumento de ventana_abre
	ex de,hl			;6a5c
	call rectangulo		;6a5d   ; rectangulo: HMMV
	ld de,(06d6eh)		;6a60   ; 0x6D6E variable de ventana_abre
	ld hl,(06d76h)		;6a64   ; 0x6D76 variable de ventana_abre
	add hl,de			;6a67
	push hl			;6a68
	ld hl,(06d70h)		;6a69   ; 0x6D70 variable de ventana_abre
	ld de,(06d78h)		;6a6c   ; 0x6D78 variable de ventana_abre
	or a			;6a70
	sbc hl,de		;6a71
	push hl			;6a73
	ld hl,00001h		;6a74
	push hl			;6a77
	ld de,(06d78h)		;6a78   ; 0x6D78 variable de ventana_abre
	ld hl,(06d78h)		;6a7c   ; 0x6D78 variable de ventana_abre
	add hl,de			;6a7f
	inc hl			;6a80
	ld de,(06d7ch)		;6a81   ; 0x6D7C argumento de ventana_abre
	ex de,hl			;6a85
	call rectangulo		;6a86   ; rectangulo: HMMV
	ld de,(06d76h)		;6a89   ; 0x6D76 variable de ventana_abre
	ld hl,(06d72h)		;6a8d   ; 0x6D72 variable de ventana_abre
	call L_BB70		;6a90   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_6A9D		;6a93
	ld hl,(06d76h)		;6a96   ; 0x6D76 variable de ventana_abre
	inc hl			;6a99
	ld (06d76h),hl		;6a9a   ; 0x6D76 variable de ventana_abre
L_6A9D:
	ld de,(06d78h)		;6a9d   ; 0x6D78 variable de ventana_abre
	ld hl,(06d74h)		;6aa1   ; 0x6D74 variable de ventana_abre
	call L_BB70		;6aa4   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_6AB1		;6aa7
	ld hl,(06d78h)		;6aaa   ; 0x6D78 variable de ventana_abre
	inc hl			;6aad
	ld (06d78h),hl		;6aae   ; 0x6D78 variable de ventana_abre
L_6AB1:
	ld hl,00000h		;6ab1
	call espera_vueltas		;6ab4   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	jp L_69D1		;6ab7
L_6ABA:
	ret			;6aba
rectangulo:		; HMMV: rellena un rectangulo con el color HL (argumentos en la pila)
	ld (06d86h),hl		;6abb   ; 0x6D86 argumento de rectangulo
	ld (06d84h),de		;6abe   ; 0x6D84 argumento de rectangulo
	pop de			;6ac2
	pop hl			;6ac3
	ld (06d82h),hl		;6ac4   ; 0x6D82 argumento de rectangulo
	pop hl			;6ac7
	ld (06d80h),hl		;6ac8   ; 0x6D80 argumento de rectangulo
	pop hl			;6acb
	ld (06d7eh),hl		;6acc   ; 0x6D7E argumento de rectangulo
	push de			;6acf
	ld a,(06d7eh)		;6ad0   ; 0x6D7E argumento de rectangulo
	ld d,a			;6ad3
	ld a,(06d80h)		;6ad4   ; 0x6D80 argumento de rectangulo
	ld e,a			;6ad7
	ld a,(06d82h)		;6ad8   ; 0x6D82 argumento de rectangulo
	ld b,a			;6adb
	ld a,(06d84h)		;6adc   ; 0x6D84 argumento de rectangulo
	ld c,a			;6adf
	ld l,0c0h		;6ae0
	ld a,(06d86h)		;6ae2   ; 0x6D86 argumento de rectangulo
	call hmmv		;6ae5   ; hmmv: HMMV
	ret			;6ae8
fondo_guarda:		; Copia (HMMM) un rectangulo de la pantalla a la zona escondida
	ld (06d8eh),hl		;6ae9   ; 0x6D8E argumento de fondo_guarda
	ld (06d8ch),de		;6aec   ; 0x6D8C argumento de fondo_guarda
	pop de			;6af0
	pop hl			;6af1
	ld (06d8ah),hl		;6af2   ; 0x6D8A argumento de fondo_guarda
	pop hl			;6af5
	ld (06d88h),hl		;6af6   ; 0x6D88 argumento de fondo_guarda
	push de			;6af9
	ld a,(06d88h)		;6afa   ; 0x6D88 argumento de fondo_guarda
	ld d,a			;6afd
	ld a,(06d8ah)		;6afe   ; 0x6D8A argumento de fondo_guarda
	ld e,a			;6b01
	ld a,(06d8ch)		;6b02   ; 0x6D8C argumento de fondo_guarda
	ld b,a			;6b05
	ld a,(06d8eh)		;6b06   ; 0x6D8E argumento de fondo_guarda
	ld c,a			;6b09
	push de			;6b0a
	pop hl			;6b0b
	call hmmm_01		;6b0c   ; hmmm_01: HMMM (0xD0) copia un rectangulo de VRAM a VRAM
	ret			;6b0f
fondo_pon:		; Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld (06d96h),hl		;6b10   ; 0x6D96 argumento de fondo_pon
	ld (06d94h),de		;6b13   ; 0x6D94 argumento de fondo_pon
	pop de			;6b17
	pop hl			;6b18
	ld (06d92h),hl		;6b19   ; 0x6D92 argumento de fondo_pon
	pop hl			;6b1c
	ld (06d90h),hl		;6b1d   ; 0x6D90 argumento de fondo_pon
	push de			;6b20
	ld a,(06d90h)		;6b21   ; 0x6D90 argumento de fondo_pon
	ld d,a			;6b24
	ld a,(06d92h)		;6b25   ; 0x6D92 argumento de fondo_pon
	ld e,a			;6b28
	ld a,(06d94h)		;6b29   ; 0x6D94 argumento de fondo_pon
	ld b,a			;6b2c
	ld a,(06d96h)		;6b2d   ; 0x6D96 argumento de fondo_pon
	ld c,a			;6b30
	push de			;6b31
	pop hl			;6b32
	call hmmm		;6b33   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	ret			;6b36
ventana_cierra:		; Cierra una ventana encogiendola hasta el centro y reponiendo el fondo guardado
	ld (06d9eh),hl		;6b37   ; 0x6D9E argumento de ventana_cierra
	ld (06d9ch),de		;6b3a   ; 0x6D9C argumento de ventana_cierra
	pop de			;6b3e
	pop hl			;6b3f
	ld (06d9ah),hl		;6b40   ; 0x6D9A argumento de ventana_cierra
	pop hl			;6b43
	ld (06d98h),hl		;6b44   ; 0x6D98 argumento de ventana_cierra
	push de			;6b47
	ld de,(06d98h)		;6b48   ; 0x6D98 argumento de ventana_cierra
	ld hl,00008h		;6b4c
	call c_mul32		;6b4f   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;6b52
	dec hl			;6b53
	ld (06d98h),hl		;6b54   ; 0x6D98 argumento de ventana_cierra
	ld de,(06d9ah)		;6b57   ; 0x6D9A argumento de ventana_cierra
	ld hl,0000ah		;6b5b
	call c_mul32		;6b5e   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;6b61
	dec hl			;6b62
	ld (06d9ah),hl		;6b63   ; 0x6D9A argumento de ventana_cierra
	ld de,(06d9ch)		;6b66   ; 0x6D9C argumento de ventana_cierra
	ld hl,00008h		;6b6a
	call c_mul32		;6b6d   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;6b70
	add hl,de			;6b73
	ld (06d9ch),hl		;6b74   ; 0x6D9C argumento de ventana_cierra
	ld de,(06d9eh)		;6b77   ; 0x6D9E argumento de ventana_cierra
	ld hl,0000ah		;6b7b
	call c_mul32		;6b7e   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;6b81
	add hl,de			;6b84
	ld (06d9eh),hl		;6b85   ; 0x6D9E argumento de ventana_cierra
	ld de,(06d9ch)		;6b88   ; 0x6D9C argumento de ventana_cierra
	ld hl,00002h		;6b8c
	call c_udiv_de		;6b8f   ; c_udiv_de: Division sin signo
	ld (06da6h),hl		;6b92   ; 0x6DA6 variable de ventana_cierra
	ld de,(06d9eh)		;6b95   ; 0x6D9E argumento de ventana_cierra
	ld hl,00002h		;6b99
	call c_udiv_de		;6b9c   ; c_udiv_de: Division sin signo
	ld (06da8h),hl		;6b9f   ; 0x6DA8 variable de ventana_cierra
	ld de,(06d98h)		;6ba2   ; 0x6D98 argumento de ventana_cierra
	ld hl,(06da6h)		;6ba6   ; 0x6DA6 variable de ventana_cierra
	add hl,de			;6ba9
	ld (06da2h),hl		;6baa   ; 0x6DA2 variable de ventana_cierra
	ld de,(06d9ah)		;6bad   ; 0x6D9A argumento de ventana_cierra
	ld hl,(06da8h)		;6bb1   ; 0x6DA8 variable de ventana_cierra
	add hl,de			;6bb4
	ld (06da4h),hl		;6bb5   ; 0x6DA4 variable de ventana_cierra
	ld hl,(06da6h)		;6bb8   ; 0x6DA6 variable de ventana_cierra
	ld (06daah),hl		;6bbb   ; 0x6DAA variable de ventana_cierra
	ld hl,(06da8h)		;6bbe   ; 0x6DA8 variable de ventana_cierra
	ld (06dach),hl		;6bc1   ; 0x6DAC variable de ventana_cierra
	ld hl,(06da6h)		;6bc4   ; 0x6DA6 variable de ventana_cierra
	ld (06daeh),hl		;6bc7   ; 0x6DAE variable de ventana_cierra
	ld de,(06da6h)		;6bca   ; 0x6DA6 variable de ventana_cierra
	ld hl,(06da8h)		;6bce   ; 0x6DA8 variable de ventana_cierra
	call L_BB70		;6bd1   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_6BDD		;6bd4
	ld hl,(06da8h)		;6bd7   ; 0x6DA8 variable de ventana_cierra
	ld (06daeh),hl		;6bda   ; 0x6DAE variable de ventana_cierra
L_6BDD:
	ld hl,(06daeh)		;6bdd   ; 0x6DAE variable de ventana_cierra
	ld (06da0h),hl		;6be0   ; 0x6DA0 variable de ventana_cierra
	jp L_6BED		;6be3
L_6BE6:
	ld hl,(06da0h)		;6be6   ; 0x6DA0 variable de ventana_cierra
	dec hl			;6be9
	ld (06da0h),hl		;6bea   ; 0x6DA0 variable de ventana_cierra
L_6BED:
	ld de,(06da0h)		;6bed   ; 0x6DA0 variable de ventana_cierra
	ld hl,00000h		;6bf1
	call c_ne		;6bf4   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_6CB7		;6bf7
	ld hl,(06da2h)		;6bfa   ; 0x6DA2 variable de ventana_cierra
	ld de,(06daah)		;6bfd   ; 0x6DAA variable de ventana_cierra
	or a			;6c01
	sbc hl,de		;6c02
	push hl			;6c04
	ld hl,(06da4h)		;6c05   ; 0x6DA4 variable de ventana_cierra
	ld de,(06dach)		;6c08   ; 0x6DAC variable de ventana_cierra
	or a			;6c0c
	sbc hl,de		;6c0d
	push hl			;6c0f
	ld de,(06daah)		;6c10   ; 0x6DAA variable de ventana_cierra
	ld hl,(06daah)		;6c14   ; 0x6DAA variable de ventana_cierra
	add hl,de			;6c17
	inc hl			;6c18
	ld de,00001h		;6c19
	ex de,hl			;6c1c
	call fondo_pon		;6c1d   ; fondo_pon: Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld hl,(06da2h)		;6c20   ; 0x6DA2 variable de ventana_cierra
	ld de,(06daah)		;6c23   ; 0x6DAA variable de ventana_cierra
	or a			;6c27
	sbc hl,de		;6c28
	push hl			;6c2a
	ld de,(06da4h)		;6c2b   ; 0x6DA4 variable de ventana_cierra
	ld hl,(06dach)		;6c2f   ; 0x6DAC variable de ventana_cierra
	add hl,de			;6c32
	push hl			;6c33
	ld de,(06daah)		;6c34   ; 0x6DAA variable de ventana_cierra
	ld hl,(06daah)		;6c38   ; 0x6DAA variable de ventana_cierra
	add hl,de			;6c3b
	inc hl			;6c3c
	ld de,00001h		;6c3d
	ex de,hl			;6c40
	call fondo_pon		;6c41   ; fondo_pon: Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld hl,(06da2h)		;6c44   ; 0x6DA2 variable de ventana_cierra
	ld de,(06daah)		;6c47   ; 0x6DAA variable de ventana_cierra
	or a			;6c4b
	sbc hl,de		;6c4c
	push hl			;6c4e
	ld hl,(06da4h)		;6c4f   ; 0x6DA4 variable de ventana_cierra
	ld de,(06dach)		;6c52   ; 0x6DAC variable de ventana_cierra
	or a			;6c56
	sbc hl,de		;6c57
	push hl			;6c59
	ld hl,00001h		;6c5a
	push hl			;6c5d
	ld de,(06dach)		;6c5e   ; 0x6DAC variable de ventana_cierra
	ld hl,(06dach)		;6c62   ; 0x6DAC variable de ventana_cierra
	add hl,de			;6c65
	inc hl			;6c66
	pop de			;6c67
	call fondo_pon		;6c68   ; fondo_pon: Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld de,(06da2h)		;6c6b   ; 0x6DA2 variable de ventana_cierra
	ld hl,(06daah)		;6c6f   ; 0x6DAA variable de ventana_cierra
	add hl,de			;6c72
	push hl			;6c73
	ld hl,(06da4h)		;6c74   ; 0x6DA4 variable de ventana_cierra
	ld de,(06dach)		;6c77   ; 0x6DAC variable de ventana_cierra
	or a			;6c7b
	sbc hl,de		;6c7c
	push hl			;6c7e
	ld hl,00001h		;6c7f
	push hl			;6c82
	ld de,(06dach)		;6c83   ; 0x6DAC variable de ventana_cierra
	ld hl,(06dach)		;6c87   ; 0x6DAC variable de ventana_cierra
	add hl,de			;6c8a
	inc hl			;6c8b
	pop de			;6c8c
	call fondo_pon		;6c8d   ; fondo_pon: Copia (HMMM) un rectangulo de la zona escondida a la pantalla
	ld hl,(06daah)		;6c90   ; 0x6DAA variable de ventana_cierra
	ld a,h			;6c93
	or l			;6c94
	jp z,L_6C9F		;6c95
	ld hl,(06daah)		;6c98   ; 0x6DAA variable de ventana_cierra
	dec hl			;6c9b
	ld (06daah),hl		;6c9c   ; 0x6DAA variable de ventana_cierra
L_6C9F:
	ld hl,(06dach)		;6c9f   ; 0x6DAC variable de ventana_cierra
	ld a,h			;6ca2
	or l			;6ca3
	jp z,L_6CAE		;6ca4
	ld hl,(06dach)		;6ca7   ; 0x6DAC variable de ventana_cierra
	dec hl			;6caa
	ld (06dach),hl		;6cab   ; 0x6DAC variable de ventana_cierra
L_6CAE:
	ld hl,00002h		;6cae
	call espera_vueltas		;6cb1   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	jp L_6BE6		;6cb4
L_6CB7:
	ret			;6cb7

; ----------------------------------------------------------------------
; DATOS vars_pantallas: Variables de las pantallas (esperas, ventanas,
;   textos): 6CCE "GAME  OVER", 6CE5 "PAUSE", 6CDB sus colores...
;   0x6cb8..0x6dc0  (264 bytes)
DATA_vars_pantallas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6cb8  ................
	defb 000h,000h,000h,000h,000h,000h,0d0h,06ch,047h,041h,04dh,045h,020h,020h,04fh,056h	; 6cc8  .......lGAME  OV
	defb 045h,052h,000h,0ddh,06ch,005h,000h,001h,000h,000h,000h,001h,000h,0e7h,06ch,050h	; 6cd8  ER..l.........lP
	defb 041h,055h,053h,045h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ce8  AUSE............
	defb 000h,009h,000h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6cf8  ...  ...........
	defb 000h,000h,000h,000h,020h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d08  ....   .........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00fh,000h,000h,000h,000h,000h,000h,000h	; 6d38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d88  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6d98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6da8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 6db8  ........

; ----------------------------------------------------------------------
; DATOS hueco_6dc0: Cuatro ceros que nadie nombra
;   0x6dc0..0x6dc4  (4 bytes)
DATA_hueco_6dc0:
	defb 000h,000h,000h,000h	; 6dc0

; ======================================================================
; CODIGO 0x6dc4..0x7332  (1390 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Resumen de la fase y puntos (10 cifras decimales) =====
; ----------------------------------------------------------------------
resumen_ronda:		; (cartucho) El resumen de la fase en una ventana: STAGE SCORE, cada jugada (1, 2, 3 y 4 lineas) por sus puntos (40, 100, 300, 4200), las caidas (DROPS), el total; lo suma a la puntuacion y espera 120 vueltas o una tecla
	exx			;6dc4
	pop bc			;6dc5
	pop de			;6dc6
	pop hl			;6dc7
	push hl			;6dc8
	push de			;6dc9
	exx			;6dca
	push hl			;6dcb
	push de			;6dcc
	push bc			;6dcd
	exx			;6dce
	push bc			;6dcf
	ld (0733ah),hl		;6dd0   ; 0x733A variable de resumen_ronda
	ld (07338h),de		;6dd3   ; 0x7338 variable de resumen_ronda
	pop de			;6dd7
	pop hl			;6dd8
	ld (07336h),hl		;6dd9   ; 0x7336 variable de resumen_ronda
	pop hl			;6ddc
	ld (07334h),hl		;6ddd   ; 0x7334 variable de resumen_ronda
	pop hl			;6de0
	ld (07332h),hl		;6de1   ; 0x7332 variable de resumen_ronda
	push de			;6de4
	ld hl,06db0h		;6de5
	ld (07344h),hl		;6de8   ; 0x7344 variable de resumen_ronda
	ld hl,00002h		;6deb
	push hl			;6dee
	ld hl,00004h		;6def
	push hl			;6df2
	ld hl,0001ch		;6df3
	push hl			;6df6
	ld de,0000ah		;6df7
	ld hl,00022h		;6dfa
	call ventana_abre		;6dfd   ; ventana de color 0x22
	ld hl,00003h		;6e00
	push hl			;6e03
	ld hl,00005h		;6e04
	push hl			;6e07
	ld hl,0001ah		;6e08
	push hl			;6e0b
	ld de,00008h		;6e0c
	ld hl,00000h		;6e0f
	call ventana_abre		;6e12   ; y otra dentro
	ld hl,00003h		;6e15
	ld (0733eh),hl		;6e18   ; 0x733E variable de resumen_ronda
	ld hl,00005h		;6e1b
	ld (07340h),hl		;6e1e   ; 0x7340 variable de resumen_ronda
	ld hl,(0733eh)		;6e21   ; 0x733E variable de resumen_ronda
	inc hl			;6e24
	inc hl			;6e25
	push hl			;6e26
	ld hl,(07340h)		;6e27   ; 0x7340 variable de resumen_ronda
	push hl			;6e2a
	ld hl,07346h		;6e2b   ; "STAGE SCORE"
	ld de,00004h		;6e2e
	ex de,hl			;6e31
	call texto		;6e32   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0733eh)		;6e35   ; 0x733E variable de resumen_ronda
	push hl			;6e38
	ld hl,(07340h)		;6e39   ; 0x7340 variable de resumen_ronda
	inc hl			;6e3c
	push hl			;6e3d
	ld hl,07357h		;6e3e   ; "SINGLE    40 *"
	ld de,00007h		;6e41
	ex de,hl			;6e44
	call texto		;6e45   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(07332h)		;6e48   ; 0x7332 variable de resumen_ronda
	push hl			;6e4b
	ld hl,(07340h)		;6e4c   ; 0x7340 variable de resumen_ronda
	inc hl			;6e4f
	pop de			;6e50
	call cuenta_pinta		;6e51   ; cuenta_pinta: Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la de
	ld de,(07332h)		;6e54   ; jugadas de 1 linea * 40
	ld hl,00028h		;6e58
	call c_mul32		;6e5b   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6e5e
	ld de,(07344h)		;6e5f   ; 0x7344 variable de resumen_ronda
	ld hl,00000h		;6e63
	call numero_texto		;6e66   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0733eh)		;6e69   ; 0x733E variable de resumen_ronda
	ld hl,00015h		;6e6d
	add hl,de			;6e70
	push hl			;6e71
	ld hl,(07340h)		;6e72   ; 0x7340 variable de resumen_ronda
	inc hl			;6e75
	push hl			;6e76
	ld de,(07344h)		;6e77   ; 0x7344 variable de resumen_ronda
	ld hl,00007h		;6e7b
	call texto		;6e7e   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0733eh)		;6e81   ; 0x733E variable de resumen_ronda
	push hl			;6e84
	ld hl,(07340h)		;6e85   ; 0x7340 variable de resumen_ronda
	inc hl			;6e88
	inc hl			;6e89
	push hl			;6e8a
	ld hl,0736bh		;6e8b   ; "DOUBLE   100 *"
	ld de,00007h		;6e8e
	ex de,hl			;6e91
	call texto		;6e92   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(07334h)		;6e95   ; 0x7334 variable de resumen_ronda
	push hl			;6e98
	ld hl,(07340h)		;6e99   ; 0x7340 variable de resumen_ronda
	inc hl			;6e9c
	inc hl			;6e9d
	pop de			;6e9e
	call cuenta_pinta		;6e9f   ; cuenta_pinta: Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la de
	ld de,(07334h)		;6ea2   ; de 2 lineas * 100
	ld hl,00064h		;6ea6
	call c_mul32		;6ea9   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6eac
	ld de,(07344h)		;6ead   ; 0x7344 variable de resumen_ronda
	ld hl,00000h		;6eb1
	call numero_texto		;6eb4   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0733eh)		;6eb7   ; 0x733E variable de resumen_ronda
	ld hl,00015h		;6ebb
	add hl,de			;6ebe
	push hl			;6ebf
	ld hl,(07340h)		;6ec0   ; 0x7340 variable de resumen_ronda
	inc hl			;6ec3
	inc hl			;6ec4
	push hl			;6ec5
	ld de,(07344h)		;6ec6   ; 0x7344 variable de resumen_ronda
	ld hl,00007h		;6eca
	call texto		;6ecd   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0733eh)		;6ed0   ; 0x733E variable de resumen_ronda
	push hl			;6ed3
	ld hl,(07340h)		;6ed4   ; 0x7340 variable de resumen_ronda
	inc hl			;6ed7
	inc hl			;6ed8
	inc hl			;6ed9
	push hl			;6eda
	ld hl,0737fh		;6edb   ; "TRIPLE   300 *"
	ld de,00007h		;6ede
	ex de,hl			;6ee1
	call texto		;6ee2   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(07336h)		;6ee5   ; 0x7336 variable de resumen_ronda
	push hl			;6ee8
	ld hl,(07340h)		;6ee9   ; 0x7340 variable de resumen_ronda
	inc hl			;6eec
	inc hl			;6eed
	inc hl			;6eee
	pop de			;6eef
	call cuenta_pinta		;6ef0   ; cuenta_pinta: Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la de
	ld de,(07336h)		;6ef3   ; de 3 lineas * 300
	ld hl,0012ch		;6ef7
	call c_mul32		;6efa   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6efd
	ld de,(07344h)		;6efe   ; 0x7344 variable de resumen_ronda
	ld hl,00000h		;6f02
	call numero_texto		;6f05   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0733eh)		;6f08   ; 0x733E variable de resumen_ronda
	ld hl,00015h		;6f0c
	add hl,de			;6f0f
	push hl			;6f10
	ld hl,(07340h)		;6f11   ; 0x7340 variable de resumen_ronda
	inc hl			;6f14
	inc hl			;6f15
	inc hl			;6f16
	push hl			;6f17
	ld de,(07344h)		;6f18   ; 0x7344 variable de resumen_ronda
	ld hl,00007h		;6f1c
	call texto		;6f1f   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0733eh)		;6f22   ; 0x733E variable de resumen_ronda
	push hl			;6f25
	ld de,(07340h)		;6f26   ; 0x7340 variable de resumen_ronda
	ld hl,00004h		;6f2a
	add hl,de			;6f2d
	push hl			;6f2e
	ld hl,07393h		;6f2f   ; "TETRIS  4200 *"
	ld de,00007h		;6f32
	ex de,hl			;6f35
	call texto		;6f36   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(07338h)		;6f39   ; 0x7338 variable de resumen_ronda
	push hl			;6f3c
	ld de,(07340h)		;6f3d   ; 0x7340 variable de resumen_ronda
	ld hl,00004h		;6f41
	add hl,de			;6f44
	pop de			;6f45
	call cuenta_pinta		;6f46   ; cuenta_pinta: Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la de
	ld de,(07338h)		;6f49   ; de 4 lineas * 4200
	ld hl,004b0h		;6f4d
	call c_mul32		;6f50   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6f53
	ld de,(07344h)		;6f54   ; 0x7344 variable de resumen_ronda
	ld hl,00000h		;6f58
	call numero_texto		;6f5b   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0733eh)		;6f5e   ; 0x733E variable de resumen_ronda
	ld hl,00015h		;6f62
	add hl,de			;6f65
	push hl			;6f66
	ld de,(07340h)		;6f67   ; 0x7340 variable de resumen_ronda
	ld hl,00004h		;6f6b
	add hl,de			;6f6e
	push hl			;6f6f
	ld de,(07344h)		;6f70   ; 0x7344 variable de resumen_ronda
	ld hl,00007h		;6f74
	call texto		;6f77   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0733eh)		;6f7a   ; 0x733E variable de resumen_ronda
	push hl			;6f7d
	ld de,(07340h)		;6f7e   ; 0x7340 variable de resumen_ronda
	ld hl,00005h		;6f82
	add hl,de			;6f85
	push hl			;6f86
	ld hl,073a7h		;6f87   ; (cartucho) "DROPS": las filas de caida libre, 1 punto cada una
	ld de,00007h		;6f8a
	ex de,hl			;6f8d
	call texto		;6f8e   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0733ah)		;6f91   ; 0x733A variable de resumen_ronda
	push hl			;6f94
	ld de,(07344h)		;6f95   ; 0x7344 variable de resumen_ronda
	ld hl,00000h		;6f99
	call numero_texto		;6f9c   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0733eh)		;6f9f   ; 0x733E variable de resumen_ronda
	ld hl,00015h		;6fa3
	add hl,de			;6fa6
	push hl			;6fa7
	ld de,(07340h)		;6fa8   ; 0x7340 variable de resumen_ronda
	ld hl,00005h		;6fac
	add hl,de			;6faf
	push hl			;6fb0
	ld de,(07344h)		;6fb1   ; 0x7344 variable de resumen_ronda
	ld hl,00007h		;6fb5
	call texto		;6fb8   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0733eh)		;6fbb   ; 0x733E variable de resumen_ronda
	push hl			;6fbe
	ld de,(07340h)		;6fbf   ; 0x7340 variable de resumen_ronda
	ld hl,00006h		;6fc3
	add hl,de			;6fc6
	push hl			;6fc7
	ld hl,073bbh		;6fc8   ; "TOTAL"
	ld de,00005h		;6fcb
	ex de,hl			;6fce
	call texto		;6fcf   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(0733eh)		;6fd2   ; 0x733E variable de resumen_ronda
	push hl			;6fd5
	ld de,(07340h)		;6fd6   ; 0x7340 variable de resumen_ronda
	ld hl,00007h		;6fda
	add hl,de			;6fdd
	push hl			;6fde
	ld hl,073cfh		;6fdf   ; "SCORE"
	ld de,00003h		;6fe2
	ex de,hl			;6fe5
	call texto		;6fe6   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld de,(07332h)		;6fe9   ; el total de la fase
	ld hl,00028h		;6fed
	call c_mul32		;6ff0   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;6ff3
	ld de,(07334h)		;6ff4   ; 0x7334 variable de resumen_ronda
	ld hl,00064h		;6ff8
	call c_mul32		;6ffb   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;6ffe   ; quita de la pila el argumento que se le paso
	add hl,de			;6fff
	push hl			;7000
	ld de,(07336h)		;7001   ; 0x7336 variable de resumen_ronda
	ld hl,0012ch		;7005
	call c_mul32		;7008   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;700b   ; quita de la pila el argumento que se le paso
	add hl,de			;700c
	push hl			;700d
	ld de,(07338h)		;700e   ; 0x7338 variable de resumen_ronda
	ld hl,004b0h		;7012
	call c_mul32		;7015   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;7018   ; quita de la pila el argumento que se le paso
	add hl,de			;7019
	ld de,(0733ah)		;701a   ; 0x733A variable de resumen_ronda
	add hl,de			;701e
	ld (07342h),hl		;701f   ; 0x7342 variable de resumen_ronda
	ld hl,(07342h)		;7022   ; 0x7342 variable de resumen_ronda
	push hl			;7025
	ld de,(07344h)		;7026   ; 0x7344 variable de resumen_ronda
	ld hl,00000h		;702a
	call numero_texto		;702d   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(0733eh)		;7030   ; 0x733E variable de resumen_ronda
	ld hl,00015h		;7034
	add hl,de			;7037
	push hl			;7038
	ld de,(07340h)		;7039   ; 0x7340 variable de resumen_ronda
	ld hl,00006h		;703d
	add hl,de			;7040
	push hl			;7041
	ld de,(07344h)		;7042   ; 0x7344 variable de resumen_ronda
	ld hl,00005h		;7046
	call texto		;7049   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(07342h)		;704c   ; a la puntuacion (71E3)
	call puntos_suma		;704f   ; puntos_suma: Suma HL a la puntuacion
	ld de,(0733eh)		;7052   ; 0x733E variable de resumen_ronda
	ld hl,00013h		;7056   ; y la puntuacion en pantalla
	add hl,de			;7059
	ld de,00008h		;705a
	call c_mul32		;705d   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;7060
	ld de,(07340h)		;7061   ; 0x7340 variable de resumen_ronda
	ld hl,00007h		;7065
	add hl,de			;7068
	ld de,0000ah		;7069
	call c_mul32		;706c   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00003h		;706f
	ex de,hl			;7072
	call puntos_pinta		;7073   ; (cartucho) puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ld hl,00000h		;7076   ; 120 esperas o una tecla
	ld (0733ch),hl		;7079   ; 0x733C variable de resumen_ronda
	jp L_7086		;707c
L_707F:
	ld hl,(0733ch)		;707f   ; 0x733C variable de resumen_ronda
	inc hl			;7082
	ld (0733ch),hl		;7083   ; 0x733C variable de resumen_ronda
L_7086:
	ld de,(0733ch)		;7086   ; 0x733C variable de resumen_ronda
	ld hl,00078h		;708a
	call L_BB70		;708d   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_70A8		;7090
	ld hl,00002h		;7093
	call espera_o_tecla		;7096   ; espera_o_tecla: Espera HL * 100 vueltas
	ld de,00000h		;7099
	call c_ne		;709c   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_70A5		;709f
	jp L_70A8		;70a2
L_70A5:
	jp L_707F		;70a5
L_70A8:
	ld hl,00002h		;70a8   ; cierra la ventana
	push hl			;70ab
	ld hl,00004h		;70ac
	push hl			;70af
	ld de,0001ch		;70b0
	ld hl,0000ah		;70b3
	call ventana_cierra		;70b6   ; ventana_cierra: Cierra una ventana encogiendola hasta el centro y reponiendo el fondo guardado
	ret			;70b9
puntos_pinta3:		; (cambiada en el disco) Entrada de puntos_pinta con el tercer argumento en BC (prologo del compilador; SIN LLAMAR)
	pop ix		;70ba
	push hl			;70bc
	push ix		;70bd
	ld h,b			;70bf
	ld l,c			;70c0
puntos_pinta:		; (cartucho) Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posicion (DE, pila) con el color HL
	ld (073e7h),hl		;70c1   ; 0x73E7 argumento de puntos_pinta
	ld (073e5h),de		;70c4   ; 0x73E5 argumento de puntos_pinta
	pop de			;70c8
	pop hl			;70c9
	ld (073e3h),hl		;70ca   ; 0x73E3 argumento de puntos_pinta
	push de			;70cd
	ld hl,06db0h		;70ce
	ld (073edh),hl		;70d1   ; 0x73ED argumento de puntos_pinta
	ld hl,00000h		;70d4
	ld (073ebh),hl		;70d7   ; 0x73EB argumento de puntos_pinta
	ld hl,00000h		;70da
	ld (073e9h),hl		;70dd   ; 0x73E9 argumento de puntos_pinta
	jp L_70EA		;70e0
L_70E3:
	ld hl,(073e9h)		;70e3   ; 0x73E9 argumento de puntos_pinta
	inc hl			;70e6
	ld (073e9h),hl		;70e7   ; 0x73E9 argumento de puntos_pinta
L_70EA:
	ld de,(073e9h)		;70ea   ; 0x73E9 argumento de puntos_pinta
	ld hl,00009h		;70ee
	call L_BB70		;70f1   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7152		;70f4
	ld hl,(073edh)		;70f7   ; 0x73ED argumento de puntos_pinta
	push hl			;70fa
	ld hl,00020h		;70fb
	ld a,l			;70fe
	pop hl			;70ff
	ld (hl),a			;7100
	ld hl,(06110h)		;7101   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7104
	ld hl,(073e9h)		;7105   ; 0x73E9 argumento de puntos_pinta
	add hl,hl			;7108
	pop de			;7109
	add hl,de			;710a
	ld a,(hl)			;710b   ; HL = la palabra de (HL)
	inc hl			;710c
	ld h,(hl)			;710d
	ld l,a			;710e
	ld de,00000h		;710f
	call c_ne		;7112   ; c_ne: HL = 1 si HL != DE, 0 si no
	push hl			;7115
	ld de,(073ebh)		;7116   ; 0x73EB argumento de puntos_pinta
	ld hl,00001h		;711a
	call c_eq		;711d   ; c_eq: HL = 1 si HL == DE, 0 si no
	pop de			;7120   ; quita de la pila el argumento que se le paso
	call c_or		;7121   ; c_or: HL = HL | DE
	ld a,h			;7124
	or l			;7125
	jp z,L_7148		;7126
	ld hl,(06110h)		;7129   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;712c
	ld hl,(073e9h)		;712d   ; 0x73E9 argumento de puntos_pinta
	add hl,hl			;7130
	pop de			;7131
	add hl,de			;7132
	ld a,(hl)			;7133   ; HL = la palabra de (HL)
	inc hl			;7134
	ld h,(hl)			;7135
	ld l,a			;7136
	push hl			;7137
	ld de,(073edh)		;7138   ; 0x73ED argumento de puntos_pinta
	ld hl,00002h		;713c
	call numero_texto		;713f   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,00001h		;7142
	ld (073ebh),hl		;7145   ; 0x73EB argumento de puntos_pinta
L_7148:
	ld hl,(073edh)		;7148   ; 0x73ED argumento de puntos_pinta
	inc hl			;714b
	ld (073edh),hl		;714c   ; 0x73ED argumento de puntos_pinta
	jp L_70E3		;714f
L_7152:
	ld hl,(06110h)		;7152   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7155
	ld hl,00009h		;7156
	add hl,hl			;7159
	pop de			;715a
	add hl,de			;715b
	ld a,(hl)			;715c   ; HL = la palabra de (HL)
	inc hl			;715d
	ld h,(hl)			;715e
	ld l,a			;715f
	push hl			;7160
	ld de,(073edh)		;7161   ; 0x73ED argumento de puntos_pinta
	ld hl,00002h		;7165
	call numero_texto		;7168   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,(073e3h)		;716b   ; 0x73E3 argumento de puntos_pinta
	push hl			;716e
	ld hl,(073e5h)		;716f   ; 0x73E5 argumento de puntos_pinta
	push hl			;7172
	ld hl,073efh		;7173
	ld de,00007h		;7176
	ex de,hl			;7179
	call texto_fino		;717a   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ld hl,(073e3h)		;717d   ; 0x73E3 argumento de puntos_pinta
	push hl			;7180
	ld hl,(073e5h)		;7181   ; 0x73E5 argumento de puntos_pinta
	push hl			;7184
	ld hl,06db0h		;7185
	inc hl			;7188
	inc hl			;7189
	inc hl			;718a
	ld de,(073e7h)		;718b   ; 0x73E7 argumento de puntos_pinta
	ex de,hl			;718f
	call texto_fino		;7190   ; texto_fino: Pinta la cadena DE en la posicion en puntos (de la pila) con el color HL
	ret			;7193
cuenta_pinta:		; Pinta el numero DE (cuantas jugadas) en la fila HL del resumen, alineado a la derecha
	ld (073f9h),hl		;7194   ; 0x73F9 argumento de cuenta_pinta
	ld (073f7h),de		;7197   ; 0x73F7 argumento de cuenta_pinta
	ld hl,06db0h		;719b
	ld (073fbh),hl		;719e   ; 0x73FB argumento de cuenta_pinta
	ld hl,(073f7h)		;71a1   ; 0x73F7 argumento de cuenta_pinta
	push hl			;71a4
	ld de,(073fbh)		;71a5   ; 0x73FB argumento de cuenta_pinta
	ld hl,00002h		;71a9
	call numero_texto		;71ac   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(073f7h)		;71af   ; 0x73F7 argumento de cuenta_pinta
	ld hl,0000ah		;71b3
	call L_BB70		;71b6   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_71C5		;71b9
	ld hl,00004h		;71bc
	ld (073fdh),hl		;71bf   ; 0x73FD variable de cuenta_pinta
	jp L_71CB		;71c2
L_71C5:
	ld hl,00003h		;71c5
	ld (073fdh),hl		;71c8   ; 0x73FD variable de cuenta_pinta
L_71CB:
	ld de,(073fdh)		;71cb   ; 0x73FD variable de cuenta_pinta
	ld hl,0000fh		;71cf
	add hl,de			;71d2
	push hl			;71d3
	ld hl,(073f9h)		;71d4   ; 0x73F9 argumento de cuenta_pinta
	push hl			;71d7
	ld de,(073fbh)		;71d8   ; 0x73FB argumento de cuenta_pinta
	ld hl,00007h		;71dc
	call texto		;71df   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ret			;71e2
puntos_suma:		; (cartucho) Suma HL a la puntuacion: 10 cifras decimales, una por palabra (940A, la mas alta primero), con acarreo cifra a cifra
	ld (073ffh),hl		;71e3   ; 0x73FF argumento de puntos_suma
	ld hl,(073ffh)		;71e6   ; 0x73FF argumento de puntos_suma
	ld (07403h),hl		;71e9   ; 0x7403 argumento de puntos_suma
	ld (07401h),hl		;71ec   ; 0x7401 argumento de puntos_suma
	ld hl,0000ah		;71ef
	ld (07405h),hl		;71f2   ; 0x7405 argumento de puntos_suma
	ld hl,00009h		;71f5
	ld (07407h),hl		;71f8   ; 0x7407 argumento de puntos_suma
	jp L_7205		;71fb
L_71FE:
	ld hl,(07407h)		;71fe   ; 0x7407 argumento de puntos_suma
	dec hl			;7201
	ld (07407h),hl		;7202   ; 0x7407 argumento de puntos_suma
L_7205:
	ld de,(07407h)		;7205   ; 0x7407 argumento de puntos_suma
	ld hl,00005h		;7209
	call L_BB7A		;720c   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_727F		;720f
	ld hl,(07401h)		;7212   ; 0x7401 argumento de puntos_suma
	push hl			;7215
	ld de,(07401h)		;7216   ; 0x7401 argumento de puntos_suma
	ld hl,(07405h)		;721a   ; 0x7405 argumento de puntos_suma
	call c_udiv_de		;721d   ; c_udiv_de: Division sin signo
	ld de,(07405h)		;7220   ; 0x7405 argumento de puntos_suma
	call c_mul32		;7224   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;7227   ; quita de la pila el argumento que se le paso
	ex de,hl			;7228
	or a			;7229
	sbc hl,de		;722a
	ld (07403h),hl		;722c   ; 0x7403 argumento de puntos_suma
	ld hl,(07401h)		;722f   ; 0x7401 argumento de puntos_suma
	ld de,(07403h)		;7232   ; 0x7403 argumento de puntos_suma
	or a			;7236
	sbc hl,de		;7237
	ld (07401h),hl		;7239   ; 0x7401 argumento de puntos_suma
	ld hl,(06110h)		;723c   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;723f
	ld hl,(07407h)		;7240   ; 0x7407 argumento de puntos_suma
	add hl,hl			;7243
	pop de			;7244
	add hl,de			;7245
	ld a,(hl)			;7246   ; HL = la palabra de (HL)
	inc hl			;7247
	ld h,(hl)			;7248
	ld l,a			;7249
	push hl			;724a
	ld hl,(07403h)		;724b   ; 0x7403 argumento de puntos_suma
	push hl			;724e
	ld de,(07405h)		;724f   ; 0x7405 argumento de puntos_suma
	ld hl,0000ah		;7253
	call c_udiv_de		;7256   ; c_udiv_de: Division sin signo
	pop de			;7259   ; quita de la pila el argumento que se le paso
	call c_udiv_de		;725a   ; c_udiv_de: Division sin signo
	pop de			;725d   ; quita de la pila el argumento que se le paso
	add hl,de			;725e
	ld de,(06110h)		;725f   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7263
	push de			;7264
	ld hl,(07407h)		;7265   ; 0x7407 argumento de puntos_suma
	add hl,hl			;7268
	pop de			;7269
	add hl,de			;726a
	pop de			;726b
	ld (hl),e			;726c
	inc hl			;726d
	ld (hl),d			;726e
	ld hl,0000ah		;726f
	ld de,(07405h)		;7272   ; 0x7405 argumento de puntos_suma
	call c_mul32		;7276   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld (07405h),hl		;7279   ; 0x7405 argumento de puntos_suma
	jp L_71FE		;727c
L_727F:
	ld hl,(06110h)		;727f   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7282
	ld hl,00005h		;7283
	add hl,hl			;7286
	pop de			;7287
	add hl,de			;7288
	ld a,(hl)			;7289   ; HL = la palabra de (HL)
	inc hl			;728a
	ld h,(hl)			;728b
	ld l,a			;728c
	push hl			;728d
	ld de,(07401h)		;728e   ; 0x7401 argumento de puntos_suma
	ld hl,(07405h)		;7292   ; 0x7405 argumento de puntos_suma
	call c_udiv_de		;7295   ; c_udiv_de: Division sin signo
	pop de			;7298   ; quita de la pila el argumento que se le paso
	add hl,de			;7299
	ld de,(06110h)		;729a   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;729e
	push de			;729f
	ld hl,00005h		;72a0
	add hl,hl			;72a3
	pop de			;72a4
	add hl,de			;72a5
	pop de			;72a6
	ld (hl),e			;72a7
	inc hl			;72a8
	ld (hl),d			;72a9
	ld hl,00009h		;72aa
	ld (07407h),hl		;72ad   ; 0x7407 argumento de puntos_suma
	jp L_72BA		;72b0
L_72B3:
	ld hl,(07407h)		;72b3   ; 0x7407 argumento de puntos_suma
	dec hl			;72b6
	ld (07407h),hl		;72b7   ; 0x7407 argumento de puntos_suma
L_72BA:
	ld de,(07407h)		;72ba   ; 0x7407 argumento de puntos_suma
	ld hl,00000h		;72be
	call L_BB7A		;72c1   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_7331		;72c4
	ld hl,(06110h)		;72c7   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;72ca
	ld hl,(07407h)		;72cb   ; 0x7407 argumento de puntos_suma
	add hl,hl			;72ce
	pop de			;72cf
	add hl,de			;72d0
	ld a,(hl)			;72d1   ; HL = la palabra de (HL)
	inc hl			;72d2
	ld h,(hl)			;72d3
	ld l,a			;72d4
	ld de,00009h		;72d5
	ex de,hl			;72d8
	call L_BB7A		;72d9   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_732E		;72dc
	ld hl,00001h		;72df
	push hl			;72e2
	ld hl,(06110h)		;72e3   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;72e6
	ld hl,(07407h)		;72e7   ; 0x7407 argumento de puntos_suma
	dec hl			;72ea
	add hl,hl			;72eb
	pop de			;72ec
	add hl,de			;72ed
	ld a,(hl)			;72ee   ; HL = la palabra de (HL)
	inc hl			;72ef
	ld h,(hl)			;72f0
	ld l,a			;72f1
	pop de			;72f2
	ex de,hl			;72f3
	add hl,de			;72f4
	ld de,(06110h)		;72f5   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;72f9
	push de			;72fa
	ld hl,(07407h)		;72fb   ; 0x7407 argumento de puntos_suma
	dec hl			;72fe
	add hl,hl			;72ff
	pop de			;7300
	add hl,de			;7301
	pop de			;7302
	ld (hl),e			;7303
	inc hl			;7304
	ld (hl),d			;7305
	ld hl,0000ah		;7306
	push hl			;7309
	ld hl,(06110h)		;730a   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;730d
	ld hl,(07407h)		;730e   ; 0x7407 argumento de puntos_suma
	add hl,hl			;7311
	pop de			;7312
	add hl,de			;7313
	ld a,(hl)			;7314   ; HL = la palabra de (HL)
	inc hl			;7315
	ld h,(hl)			;7316
	ld l,a			;7317
	pop de			;7318
	ex de,hl			;7319
	ex de,hl			;731a
	or a			;731b
	sbc hl,de		;731c
	ld de,(06110h)		;731e   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7322
	push de			;7323
	ld hl,(07407h)		;7324   ; 0x7407 argumento de puntos_suma
	add hl,hl			;7327
	pop de			;7328
	add hl,de			;7329
	pop de			;732a
	ld (hl),e			;732b
	inc hl			;732c
	ld (hl),d			;732d
L_732E:
	jp L_72B3		;732e
L_7331:
	ret			;7331

; ----------------------------------------------------------------------
; DATOS resumen_vars: Variables del resumen de fase y los textos: 7346 "STAGE
;   SCORE", 7357 "SINGLE    40 *    =", 736B DOUBLE, 737F TRIPLE, 7393 TETRIS,
;   73A7 "DROPS", 73BB "TOTAL", 73CF "SCORE"
;   0x7332..0x7409  (215 bytes)
DATA_resumen_vars:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7332  ................
	defb 000h,000h,000h,000h,020h,020h,020h,020h,020h,053h,054h,041h,047h,045h,020h,053h	; 7342  ....     STAGE S
	defb 043h,04fh,052h,045h,000h,053h,049h,04eh,047h,04ch,045h,020h,020h,020h,020h,034h	; 7352  CORE.SINGLE    4
	defb 030h,020h,02ah,020h,020h,020h,020h,03dh,000h,044h,04fh,055h,042h,04ch,045h,020h	; 7362  0 *    =.DOUBLE
	defb 020h,020h,031h,030h,030h,020h,02ah,020h,020h,020h,020h,03dh,000h,054h,052h,049h	; 7372    100 *    =.TRI
	defb 050h,04ch,045h,020h,020h,020h,033h,030h,030h,020h,02ah,020h,020h,020h,020h,03dh	; 7382  PLE   300 *    =
	defb 000h,054h,045h,054h,052h,049h,053h,020h,020h,031h,032h,030h,030h,020h,02ah,020h	; 7392  .TETRIS  1200 *
	defb 020h,020h,020h,03dh,000h,044h,052h,04fh,050h,053h,020h,020h,020h,020h,020h,020h	; 73a2     =.DROPS
	defb 020h,020h,020h,020h,020h,020h,020h,03dh,000h,020h,020h,020h,020h,020h,020h,020h	; 73b2         =.
	defb 020h,020h,054h,04fh,054h,041h,04ch,020h,020h,020h,020h,03dh,000h,020h,020h,020h	; 73c2    TOTAL    =.
	defb 020h,020h,020h,020h,020h,020h,053h,043h,04fh,052h,045h,020h,020h,020h,020h,03dh	; 73d2        SCORE    =
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,020h,020h	; 73e2  .............
	defb 020h,020h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 73f2      ............
	defb 000h,000h,000h,000h,000h,000h,000h	; 7402

; ======================================================================
; CODIGO 0x7409..0x79a9  (1440 bytes)
; ======================================================================


L_7409:
	jp L_740C		;7409
L_740C:
	ld hl,00000h		;740c
	ld (0612ah),hl		;740f   ; 0x612A cancion
	call fundido_salida		;7412   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	call interrupcion_off		;7415   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	call disco_original		;7418   ; disco_original: Comprueba el disquete
	call interrupcion_on		;741b   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ld hl,00008h		;741e
	call imagen_cruda		;7421   ; imagen_cruda: Una pantalla entera desde el disco
	ld hl,0a611h		;7424
	call L_A573		;7427   ; fundido_entrada: Pone la musica de 612A, enciende la pantalla y lleva la paleta de trabajo hasta
	ld hl,01000h		;742a
	ld (079edh),hl		;742d
	ld hl,00008h		;7430
	ld (06128h),hl		;7433   ; 0x6128 pantalla puesta
	ld hl,00000h		;7436
	ld (079dbh),hl		;7439
	ld (079d9h),hl		;743c
	ld (079d7h),hl		;743f
	ld (079d5h),hl		;7442
	ld hl,00000h		;7445
	ld (079e1h),hl		;7448
	ld hl,(079e1h)		;744b
	push hl			;744e
	ld de,(079d5h)		;744f
	ld hl,00000h		;7453
	call marco_pon		;7456   ; marco_pon: Pinta el recuadro L (tabla B66C) en la casilla E de la eleccion
	ld de,(079d5h)		;7459
	ld hl,00000h		;745d
	call marco_borra		;7460   ; marco_borra: Borra el recuadro L de la casilla E (HMMV con el byte 0x22). El marco_borra del
	ld hl,00000h		;7463
	ld (079dfh),hl		;7466
L_7469:
	call direccion_nueva		;7469   ; direccion_nueva: La direccion pulsada (AB18 la de antes)
	ld de,00004h		;746c
	call c_eq		;746f   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_7478		;7472
	jp L_7469		;7475
L_7478:
	call direccion_nueva		;7478   ; direccion_nueva: La direccion pulsada (AB18 la de antes)
	ld (079ddh),hl		;747b
	ld de,00004h		;747e
	call c_ne		;7481   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_7528		;7484
	ld de,(079ddh)		;7487
	ld hl,(079dfh)		;748b
	call c_eq		;748e   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_7497		;7491
	jp L_7525		;7494
L_7497:
	ld hl,(079ddh)		;7497
	ld (079dfh),hl		;749a
	ld de,(079ddh)		;749d
	ld hl,00003h		;74a1
	call c_eq		;74a4   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_74CB		;74a7
	ld hl,00001h		;74aa
	ld de,(079d5h)		;74ad
	add hl,de			;74b1
	ld (079d5h),hl		;74b2
	ld de,(079d5h)		;74b5
	ld hl,0000ah		;74b9
	call c_eq		;74bc   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_74C8		;74bf
	ld hl,00000h		;74c2
	ld (079d5h),hl		;74c5
L_74C8:
	jp L_74F9		;74c8
L_74CB:
	ld de,(079ddh)		;74cb
	ld hl,00002h		;74cf
	call c_eq		;74d2   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_74F9		;74d5
	ld hl,00001h		;74d8
	ld de,(079d5h)		;74db
	ex de,hl			;74df
	or a			;74e0
	sbc hl,de		;74e1
	ld (079d5h),hl		;74e3
	ld de,(079d5h)		;74e6
	ld hl,0ffffh		;74ea   ; 0xFFFF variable de pagina0_pon
	call c_eq		;74ed   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_74F9		;74f0
	ld hl,00009h		;74f3
	ld (079d5h),hl		;74f6
L_74F9:
	ld hl,(079e1h)		;74f9
	push hl			;74fc
	ld de,(079d7h)		;74fd
	ld hl,00000h		;7501
	call marco_guarda		;7504   ; marco_guarda: Guarda lo que tapa el recuadro (HMMM al reves, a la copia escondida). El marco_g
	ld hl,(079d5h)		;7507
	ld (079d7h),hl		;750a
	ld hl,(079e1h)		;750d
	push hl			;7510
	ld de,(079d5h)		;7511
	ld hl,00000h		;7515
	call marco_pon		;7518   ; marco_pon: Pinta el recuadro L (tabla B66C) en la casilla E de la eleccion
	ld de,(079d5h)		;751b
	ld hl,00000h		;751f
	call marco_borra		;7522   ; marco_borra: Borra el recuadro L de la casilla E (HMMV con el byte 0x22). El marco_borra del
L_7525:
	jp L_7478		;7525
L_7528:
	ld hl,(079e1h)		;7528
	push hl			;752b
	ld de,(079d9h)		;752c
	ld hl,00001h		;7530
	call marco_pon		;7533   ; marco_pon: Pinta el recuadro L (tabla B66C) en la casilla E de la eleccion
	ld de,(079d9h)		;7536
	ld hl,00001h		;753a
	call marco_borra		;753d   ; marco_borra: Borra el recuadro L de la casilla E (HMMV con el byte 0x22). El marco_borra del
L_7540:
	call direccion_nueva		;7540   ; direccion_nueva: La direccion pulsada (AB18 la de antes)
	ld de,00004h		;7543
	call c_eq		;7546   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_754F		;7549
	jp L_7540		;754c
L_754F:
	ld hl,00000h		;754f
	ld (079dfh),hl		;7552
L_7555:
	call direccion_nueva		;7555   ; direccion_nueva: La direccion pulsada (AB18 la de antes)
	ld (079ddh),hl		;7558
	ld de,00004h		;755b
	call c_ne		;755e   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_7605		;7561
	ld de,(079ddh)		;7564
	ld hl,(079dfh)		;7568
	call c_eq		;756b   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_7574		;756e
	jp L_7602		;7571
L_7574:
	ld hl,(079ddh)		;7574
	ld (079dfh),hl		;7577
	ld de,(079ddh)		;757a
	ld hl,00003h		;757e
	call c_eq		;7581   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_75A8		;7584
	ld hl,00001h		;7587
	ld de,(079d9h)		;758a
	add hl,de			;758e
	ld (079d9h),hl		;758f
	ld de,(079d9h)		;7592
	ld hl,00006h		;7596
	call c_eq		;7599   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_75A5		;759c
	ld hl,00000h		;759f
	ld (079d9h),hl		;75a2
L_75A5:
	jp L_75D6		;75a5
L_75A8:
	ld de,(079ddh)		;75a8
	ld hl,00002h		;75ac
	call c_eq		;75af   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_75D6		;75b2
	ld hl,00001h		;75b5
	ld de,(079d9h)		;75b8
	ex de,hl			;75bc
	or a			;75bd
	sbc hl,de		;75be
	ld (079d9h),hl		;75c0
	ld de,(079d9h)		;75c3
	ld hl,0ffffh		;75c7   ; 0xFFFF variable de pagina0_pon
	call c_eq		;75ca   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_75D6		;75cd
	ld hl,00005h		;75d0
	ld (079d9h),hl		;75d3
L_75D6:
	ld hl,(079e1h)		;75d6
	push hl			;75d9
	ld de,(079dbh)		;75da
	ld hl,00001h		;75de
	call marco_guarda		;75e1   ; marco_guarda: Guarda lo que tapa el recuadro (HMMM al reves, a la copia escondida). El marco_g
	ld hl,(079d9h)		;75e4
	ld (079dbh),hl		;75e7
	ld hl,(079e1h)		;75ea
	push hl			;75ed
	ld de,(079d9h)		;75ee
	ld hl,00001h		;75f2
	call marco_pon		;75f5   ; marco_pon: Pinta el recuadro L (tabla B66C) en la casilla E de la eleccion
	ld de,(079d9h)		;75f8
	ld hl,00001h		;75fc
	call marco_borra		;75ff   ; marco_borra: Borra el recuadro L de la casilla E (HMMV con el byte 0x22). El marco_borra del
L_7602:
	jp L_7555		;7602
L_7605:
	ld hl,00000h		;7605
	ld (079e3h),hl		;7608
	jp L_7615		;760b
L_760E:
	ld hl,(079e3h)		;760e
	inc hl			;7611
	ld (079e3h),hl		;7612
L_7615:
	ld de,(079e3h)		;7615
	ld hl,0000bh		;7619
	call L_BB70		;761c   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7638		;761f
	ld hl,00000h		;7622
	ld de,(06110h)		;7625   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7629
	push de			;762a
	ld hl,(079e3h)		;762b
	add hl,hl			;762e
	pop de			;762f
	add hl,de			;7630
	pop de			;7631
	ld (hl),e			;7632
	inc hl			;7633
	ld (hl),d			;7634
	jp L_760E		;7635
L_7638:
	ld hl,0000bh		;7638   ; la ventana de la musica
	push hl			;763b
	ld hl,0000bh		;763c
	push hl			;763f
	ld de,0000ah		;7640
	ld hl,00004h		;7643
	call recuadro_letras		;7646   ; ventana_marco: Un recuadro
	ld hl,0000ah		;7649
	ld (079e9h),hl		;764c
	ld hl,0000bh		;764f
	ld (079e7h),hl		;7652
	ld hl,00000h		;7655
	ld (079e3h),hl		;7658
	jp L_7665		;765b
L_765E:
	ld hl,(079e3h)		;765e
	inc hl			;7661
	ld (079e3h),hl		;7662
L_7665:
	ld de,(079e3h)		;7665
	ld hl,00004h		;7669
	call L_BB70		;766c   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7696		;766f
	ld hl,(079e7h)		;7672
	push hl			;7675
	ld hl,(079e9h)		;7676
	inc hl			;7679
	ld (079e9h),hl		;767a
	push hl			;767d
	ld hl,(079a9h)		;767e
	push hl			;7681
	ld hl,(079e3h)		;7682
	add hl,hl			;7685
	pop de			;7686
	add hl,de			;7687
	ld a,(hl)			;7688   ; HL = la palabra de (HL)
	inc hl			;7689
	ld h,(hl)			;768a
	ld l,a			;768b
	ld de,00007h		;768c
	ex de,hl			;768f
	call texto		;7690   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	jp L_765E		;7693
L_7696:
	ld hl,(079e7h)		;7696
	push hl			;7699
	ld hl,0000ch		;769a
	push hl			;769d
	ld hl,(079a9h)		;769e
	push hl			;76a1
	ld hl,00001h		;76a2
	add hl,hl			;76a5
	pop de			;76a6
	add hl,de			;76a7
	ld a,(hl)			;76a8   ; HL = la palabra de (HL)
	inc hl			;76a9
	ld h,(hl)			;76aa
	ld l,a			;76ab
	ld de,00002h		;76ac
	ex de,hl			;76af
	call texto		;76b0   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,0000ch		;76b3
	ld (079e9h),hl		;76b6
	ld (079ebh),hl		;76b9
L_76BC:
	call tecla_alguna		;76bc   ; espera a que se suelte todo
	ld de,00000h		;76bf
	call c_ne		;76c2   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_76CB		;76c5
	jp L_76BC		;76c8
L_76CB:
	ld hl,00002h		;76cb   ; suena TECHNOTRIS (cancion 2)
	ld (0612ah),hl		;76ce   ; 0x612A cancion
	call musica_desde_ram		;76d1   ; musica_desde_ram: Pone la cancion 612A (2-4) copiandola de la RAM (A - 1) * 0x1000 a 0xC000 (las d
	ld hl,00001h		;76d4
	ld (079dbh),hl		;76d7
	ld (079dfh),hl		;76da
L_76DD:
	call direccion_nueva_b		;76dd   ; arriba y abajo cambian de cancion; espacio (4) acaba
	ld (079ddh),hl		;76e0
	ld de,00004h		;76e3
	call c_ne		;76e6   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_77CB		;76e9
	call tecla_arriba_abajo		;76ec   ; tecla_arriba_abajo: L = 5 si el cursor arriba (fila 8 bit 5), 1 si el cursor abajo (bit 6), 0 si nin
	ld (079efh),hl		;76ef
	ld a,h			;76f2
	or l			;76f3
	jp z,L_76FD		;76f4
	ld hl,(079efh)		;76f7
	ld (079ddh),hl		;76fa
L_76FD:
	ld de,(079ddh)		;76fd
	ld hl,(079dfh)		;7701
	call c_eq		;7704   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_770D		;7707
	jp L_77C8		;770a
L_770D:
	ld hl,(079ddh)		;770d
	ld (079dfh),hl		;7710
	ld de,(079ddh)		;7713
	ld hl,00001h		;7717
	call c_eq		;771a   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_7739		;771d
	ld hl,(079e9h)		;7720
	inc hl			;7723
	ld (079e9h),hl		;7724
	ld de,0000fh		;7727
	call c_eq		;772a   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_7736		;772d
	ld hl,0000bh		;7730
	ld (079e9h),hl		;7733
L_7736:
	jp L_7762		;7736
L_7739:
	ld de,(079ddh)		;7739
	ld hl,00005h		;773d
	call c_eq		;7740   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_775F		;7743
	ld hl,(079e9h)		;7746
	dec hl			;7749
	ld (079e9h),hl		;774a
	ld de,0000ah		;774d
	call c_eq		;7750   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_775C		;7753
	ld hl,0000eh		;7756
	ld (079e9h),hl		;7759
L_775C:
	jp L_7762		;775c
L_775F:
	jp L_77C8		;775f
L_7762:
	ld hl,(079e7h)		;7762
	push hl			;7765
	ld hl,(079ebh)		;7766
	push hl			;7769
	ld hl,(079a9h)		;776a
	push hl			;776d
	ld hl,(079dbh)		;776e
	add hl,hl			;7771
	pop de			;7772
	add hl,de			;7773
	ld a,(hl)			;7774   ; HL = la palabra de (HL)
	inc hl			;7775
	ld h,(hl)			;7776
	ld l,a			;7777
	ld de,00007h		;7778
	ex de,hl			;777b
	call texto		;777c   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(079e9h)		;777f
	ld de,0000bh		;7782
	or a			;7785
	sbc hl,de		;7786
	ld (079dbh),hl		;7788
	ld hl,(079e9h)		;778b
	ld (079ebh),hl		;778e
	ld hl,(079e7h)		;7791
	push hl			;7794
	ld hl,(079e9h)		;7795
	push hl			;7798
	ld hl,(079a9h)		;7799
	push hl			;779c
	ld hl,(079dbh)		;779d
	add hl,hl			;77a0
	pop de			;77a1
	add hl,de			;77a2
	ld a,(hl)			;77a3   ; HL = la palabra de (HL)
	inc hl			;77a4
	ld h,(hl)			;77a5
	ld l,a			;77a6
	ld de,00002h		;77a7
	ex de,hl			;77aa
	call texto		;77ab   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	call musica_para		;77ae   ; la cancion elegida suena
	ld de,(079dbh)		;77b1
	ld hl,00000h		;77b5
	call c_ne		;77b8   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_77C8		;77bb
	ld hl,(079dbh)		;77be
	inc hl			;77c1
	ld (0612ah),hl		;77c2   ; 0x612A cancion
	call musica_desde_ram		;77c5   ; musica_desde_ram: Pone la cancion 612A (2-4) copiandola de la RAM (A - 1) * 0x1000 a 0xC000 (las d
L_77C8:
	jp L_76DD		;77c8
L_77CB:
	ld hl,(079dbh)		;77cb
	ld a,h			;77ce
	or l			;77cf
	jp z,L_77DD		;77d0
	ld hl,(079dbh)		;77d3
	inc hl			;77d6
	ld (0612ah),hl		;77d7   ; 0x612A cancion
	jp L_77E3		;77da
L_77DD:
	ld hl,00000h		;77dd
	ld (0612ah),hl		;77e0   ; 0x612A cancion
L_77E3:
	ld hl,(079d5h)		;77e3
	push hl			;77e6
	ld de,(079d9h)		;77e7
	ld hl,0000ah		;77eb
	call c_mul32		;77ee   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;77f1   ; quita de la pila el argumento que se le paso
	add hl,de			;77f2
	ret			;77f3
L_77F4:
	ld de,00062h		;77f4
	ld hl,0007eh		;77f7
	ld bc,0004ah		;77fa
	call hmmm_01		;77fd   ; hmmm_01: HMMM (0xD0) copia un rectangulo de VRAM a VRAM
	ld hl,000a6h		;7800   ; las 7 canciones (bloques 0xA6-0xAC) a la VRAM
	call canciones_a_vram		;7803   ; canciones_a_vram: 7 bloques desde HL a las lineas 0-111 de la VRAM
	call musica_para		;7806   ; la musica parada
	ld hl,00001h		;7809   ; la cancion 1 (TITLE) para empezar
	ld (0612ah),hl		;780c   ; 0x612A cancion
	ld hl,0000bh		;780f   ; la ventana de la lista: 11 de alto...
	push hl			;7812
	ld hl,0000ah		;7813   ; ...10 de ancho...
	push hl			;7816
	ld de,0000ah		;7817   ; ...en la columna 10, fila 7
	ld hl,00007h		;781a
	call recuadro_letras		;781d   ; recuadro_letras: Un recuadro alrededor de un trozo de pantalla dado en casillas de letras
	call musica_desde_vram		;7820   ; suena la cancion 1, sacada de la VRAM
	ld hl,0000ah		;7823   ; la fila del primer nombre: 10 (se le suma el contador: un nombre por fila)
	ld (079f3h),hl		;7826
	ld hl,0000bh		;7829   ; la columna: 11
	ld (079f1h),hl		;782c
	ld hl,00000h		;782f   ; el nombre 0
	ld (079f9h),hl		;7832
	jp lista_nombres		;7835   ; lista_nombres: Pinta los 7 nombres de las canciones (la tabla de 7A01) uno por fila, en el colo
lista_sig:		; El nombre siguiente de la lista de la prueba de sonido
	ld hl,(079f9h)		;7838   ; el contador de nombres + 1
	inc hl			;783b
	ld (079f9h),hl		;783c
lista_nombres:		; Pinta los 7 nombres de las canciones (la tabla de 7A01) uno por fila, en el color 7
	ld de,(079f9h)		;783f   ; el contador
	ld hl,00007h		;7843   ; 7 nombres
	call L_BB70		;7846   ; contador >= 7?
	jp c,L_7871		;7849   ; si: se acabo la lista
	ld hl,(079f1h)		;784c   ; la columna
	push hl			;784f
	ld de,(079f3h)		;7850   ; la fila de arriba...
	ld hl,(079f9h)		;7854   ; ...+ el contador
	add hl,de			;7857
	push hl			;7858
	ld hl,(07a01h)		;7859   ; la tabla de nombres
	push hl			;785c
	ld hl,(079f9h)		;785d   ; contador * 2: su palabra
	add hl,hl			;7860
	pop de			;7861
	add hl,de			;7862
	ld a,(hl)			;7863   ; el puntero al nombre
	inc hl			;7864
	ld h,(hl)			;7865
	ld l,a			;7866
	ld de,00007h		;7867   ; el color 7
	ex de,hl			;786a
	call texto		;786b   ; a la pantalla
	jp lista_sig		;786e   ; al siguiente
L_7871:
	ld hl,(079f1h)		;7871
	push hl			;7874
	ld hl,(079f3h)		;7875
	push hl			;7878
	ld hl,(07a01h)		;7879
	push hl			;787c
	ld hl,00000h		;787d
	add hl,hl			;7880
	pop de			;7881
	add hl,de			;7882
	ld a,(hl)			;7883   ; HL = la palabra de (HL)
	inc hl			;7884
	ld h,(hl)			;7885
	ld l,a			;7886
	ld de,00002h		;7887
	ex de,hl			;788a
	call texto		;788b   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,0000ah		;788e
	ld (079f3h),hl		;7891
	ld (079f7h),hl		;7894
L_7897:
	call tecla_alguna		;7897   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;789a
	call c_ne		;789d   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_78A6		;78a0
	jp L_7897		;78a3
L_78A6:
	ld hl,00000h		;78a6
	ld (079ffh),hl		;78a9
	ld (079f5h),hl		;78ac
L_78AF:
	call direccion_nueva_b		;78af   ; direccion_nueva_b: Como direccion_nueva (AB19) con la otra lista de teclas (AC6B)
	ld (079fbh),hl		;78b2
	ld de,00004h		;78b5
	call c_ne		;78b8   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_7990		;78bb
	call tecla_arriba_abajo		;78be   ; tecla_arriba_abajo: L = 5 si el cursor arriba (fila 8 bit 5), 1 si el cursor abajo (bit 6), 0 si nin
	ld (079fdh),hl		;78c1
	ld a,h			;78c4
	or l			;78c5
	jp z,L_78CF		;78c6
	ld hl,(079fdh)		;78c9
	ld (079fbh),hl		;78cc
L_78CF:
	ld de,(079fbh)		;78cf
	ld hl,(079f5h)		;78d3
	call c_eq		;78d6   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_78DF		;78d9
	jp L_798D		;78dc
L_78DF:
	ld hl,(079fbh)		;78df
	ld (079f5h),hl		;78e2
	ld de,(079fbh)		;78e5
	ld hl,00001h		;78e9
	call c_eq		;78ec   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_790B		;78ef
	ld hl,(079f3h)		;78f2
	inc hl			;78f5
	ld (079f3h),hl		;78f6
	ld de,00011h		;78f9
	call c_eq		;78fc   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_7908		;78ff
	ld hl,0000ah		;7902
	ld (079f3h),hl		;7905
L_7908:
	jp L_7934		;7908
L_790B:
	ld de,(079fbh)		;790b
	ld hl,00005h		;790f
	call c_eq		;7912   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_7931		;7915
	ld hl,(079f3h)		;7918
	dec hl			;791b
	ld (079f3h),hl		;791c
	ld de,00009h		;791f
	call c_eq		;7922   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_792E		;7925
	ld hl,00010h		;7928
	ld (079f3h),hl		;792b
L_792E:
	jp L_7934		;792e
L_7931:
	jp L_798D		;7931
L_7934:
	ld hl,(079f1h)		;7934
	push hl			;7937
	ld hl,(079f7h)		;7938
	push hl			;793b
	ld hl,(07a01h)		;793c
	push hl			;793f
	ld hl,(079ffh)		;7940
	add hl,hl			;7943
	pop de			;7944
	add hl,de			;7945
	ld a,(hl)			;7946   ; HL = la palabra de (HL)
	inc hl			;7947
	ld h,(hl)			;7948
	ld l,a			;7949
	ld de,00007h		;794a
	ex de,hl			;794d
	call texto		;794e   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(079f3h)		;7951
	ld de,0000ah		;7954
	or a			;7957
	sbc hl,de		;7958
	ld (079ffh),hl		;795a
	ld hl,(079f3h)		;795d
	ld (079f7h),hl		;7960
	ld hl,(079f1h)		;7963
	push hl			;7966
	ld hl,(079f3h)		;7967
	push hl			;796a
	ld hl,(07a01h)		;796b
	push hl			;796e
	ld hl,(079ffh)		;796f
	add hl,hl			;7972
	pop de			;7973
	add hl,de			;7974
	ld a,(hl)			;7975   ; HL = la palabra de (HL)
	inc hl			;7976
	ld h,(hl)			;7977
	ld l,a			;7978
	ld de,00002h		;7979
	ex de,hl			;797c
	call texto		;797d   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	call musica_para		;7980   ; musica_para: El motor para (A = 1 con BC = 0)
	ld hl,(079ffh)		;7983
	inc hl			;7986
	ld (0612ah),hl		;7987   ; 0x612A cancion
	call musica_desde_vram		;798a   ; musica_desde_vram: Pone la cancion 612A sacandola de la VRAM (donde canciones_a_vram las dejo al em
L_798D:
	jp L_78AF		;798d
L_7990:
	call musica_para		;7990   ; musica_para: El motor para (A = 1 con BC = 0)
	ld hl,00062h		;7993
	ld de,0007eh		;7996
	ld bc,0004ah		;7999
	call hmmm		;799c   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	ld hl,00001h		;799f
	ld (0612ah),hl		;79a2   ; 0x612A cancion
	call musica_pon_disco		;79a5   ; musica_pon_disco: Pone la cancion 612A leyendola del disco (BA34
	ret			;79a8

; ----------------------------------------------------------------------
; DATOS musica_nombres: Los nombres de las canciones: 79A9 la lista de la
;   eleccion (punteros a SILENCE, TECHNOTRIS, KARINKA, TROIKA) y 7A01 la de la
;   prueba de sonido (TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B, HIGH
;   SCORE), con sus cadenas; como el cartucho en AC91
;   0x79a9..0x7a46  (157 bytes)
DATA_musica_nombres:
	defb 0abh,079h,0b3h,079h,0bbh,079h,0c6h,079h,0ceh,079h,053h,049h,04ch,045h,04eh,043h	; 79a9  .y.y.y.y.ySILENC
	defb 045h,000h,054h,045h,043h,048h,04eh,04fh,054h,052h,049h,053h,000h,04bh,041h,052h	; 79b9  E.TECHNOTRIS.KAR
	defb 049h,04eh,04bh,041h,000h,054h,052h,04fh,049h,04bh,041h,000h,000h,000h,000h,000h	; 79c9  INKA.TROIKA.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79d9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79e9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,07ah,011h,07ah,017h,07ah,022h,07ah	; 79f9  .........z.z.z"z
	defb 02ah,07ah,031h,07ah,036h,07ah,03bh,07ah,054h,049h,054h,04ch,045h,000h,054h,045h	; 7a09  *z1z6z.zTITLE.TE
	defb 043h,048h,04eh,04fh,054h,052h,049h,053h,000h,04bh,041h,052h,049h,04eh,04bh,041h	; 7a19  CHNOTRIS.KARINKA
	defb 000h,054h,052h,04fh,049h,04bh,041h,000h,052h,045h,02eh,041h,000h,052h,045h,02eh	; 7a29  .TROIKA.RE.A.RE.
	defb 042h,000h,048h,049h,047h,048h,020h,053h,043h,04fh,052h,045h,000h	; 7a39  B.HIGH SCORE.

; ======================================================================
; CODIGO 0x7a46..0x8294  (2126 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La tabla de records =====
; ----------------------------------------------------------------------
records:		; (cartucho) La tabla de records (10): si la puntuacion entra (cifra a cifra con las 11 de cada record), la mete en su puesto corriendo las de debajo y pide el nombre (7E88); luego la pinta. Con HL = DE = 0 solo la ensena
	ex de,hl			;7a46
	ld (08310h),hl		;7a47   ; 0x8310 ronda (records)
	ld (0830eh),de		;7a4a   ; 0x830E fase (records)
	call fundido_salida		;7a4e   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	ld hl,00000h		;7a51
	ld (0841ch),hl		;7a54   ; 0x841C puesto (records)
	jp L_7A61		;7a57
L_7A5A:
	ld hl,(0841ch)		;7a5a   ; 0x841C puesto (records)
	inc hl			;7a5d
	ld (0841ch),hl		;7a5e   ; 0x841C puesto (records)
L_7A61:
	ld de,(0841ch)		;7a61   ; (cartucho) busca el puesto: cada record
	ld hl,0000ah		;7a65
	call L_BB70		;7a68   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,records_pinta		;7a6b   ; records_pinta: Pinta la tabla
	ld hl,00000h		;7a6e
	ld (08428h),hl		;7a71   ; 0x8428 puesto nuevo (records)
	ld hl,00000h		;7a74
	ld (0841eh),hl		;7a77   ; 0x841E cifra o puesto (records)
	jp L_7A84		;7a7a
L_7A7D:
	ld hl,(0841eh)		;7a7d   ; 0x841E cifra o puesto (records)
	inc hl			;7a80
	ld (0841eh),hl		;7a81   ; 0x841E cifra o puesto (records)
L_7A84:
	ld de,(0841eh)		;7a84   ; cifra a cifra, de la mas alta
	ld hl,0000ah		;7a88
	call L_BB70		;7a8b   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7B06		;7a8e
	ld hl,(06110h)		;7a91   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7a94
	ld hl,(0841eh)		;7a95   ; 0x841E cifra o puesto (records)
	add hl,hl			;7a98
	pop de			;7a99
	add hl,de			;7a9a
	ld a,(hl)			;7a9b   ; HL = la palabra de (HL)
	inc hl			;7a9c
	ld h,(hl)			;7a9d
	ld l,a			;7a9e
	push hl			;7a9f
	ld hl,(08312h)		;7aa0   ; 0x8312 puntero a las cifras de los records
	push hl			;7aa3
	ld de,(0841ch)		;7aa4   ; 0x841C puesto (records)
	ld hl,0000bh		;7aa8
	call c_mul32		;7aab   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0841eh)		;7aae   ; 0x841E cifra o puesto (records)
	add hl,de			;7ab2
	add hl,hl			;7ab3
	pop de			;7ab4
	add hl,de			;7ab5
	ld a,(hl)			;7ab6   ; HL = la palabra de (HL)
	inc hl			;7ab7
	ld h,(hl)			;7ab8
	ld l,a			;7ab9
	pop de			;7aba
	call L_BB7A		;7abb   ; c_ult: HL = 1 si HL < DE (sin signo), 0 si no
	jp c,L_7ACA		;7abe
	ld hl,00001h		;7ac1
	ld (08428h),hl		;7ac4   ; 0x8428 puesto nuevo (records)
	jp L_7B06		;7ac7
L_7ACA:
	ld hl,(06110h)		;7aca   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7acd
	ld hl,(0841eh)		;7ace   ; 0x841E cifra o puesto (records)
	add hl,hl			;7ad1
	pop de			;7ad2
	add hl,de			;7ad3
	ld a,(hl)			;7ad4   ; HL = la palabra de (HL)
	inc hl			;7ad5
	ld h,(hl)			;7ad6
	ld l,a			;7ad7
	push hl			;7ad8
	ld hl,(08312h)		;7ad9   ; 0x8312 puntero a las cifras de los records
	push hl			;7adc
	ld de,(0841ch)		;7add   ; 0x841C puesto (records)
	ld hl,0000bh		;7ae1
	call c_mul32		;7ae4   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0841eh)		;7ae7   ; 0x841E cifra o puesto (records)
	add hl,de			;7aeb
	add hl,hl			;7aec
	pop de			;7aed
	add hl,de			;7aee
	ld a,(hl)			;7aef   ; HL = la palabra de (HL)
	inc hl			;7af0
	ld h,(hl)			;7af1
	ld l,a			;7af2
	pop de			;7af3
	call L_BB70		;7af4   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7B03		;7af7
	ld hl,00014h		;7afa
	ld (08428h),hl		;7afd   ; 0x8428 puesto nuevo (records)
	jp L_7B06		;7b00
L_7B03:
	jp L_7A7D		;7b03
L_7B06:
	ld de,(08428h)		;7b06   ; no entra en ninguno: solo ensenarla
	ld hl,00002h		;7b0a
	call L_BB70		;7b0d   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7C82		;7b10
	ld hl,00008h		;7b13
	ld (0841eh),hl		;7b16   ; 0x841E cifra o puesto (records)
	jp L_7B23		;7b19
L_7B1C:
	ld hl,(0841eh)		;7b1c   ; 0x841E cifra o puesto (records)
	dec hl			;7b1f
	ld (0841eh),hl		;7b20   ; 0x841E cifra o puesto (records)
L_7B23:
	ld hl,(0841eh)		;7b23   ; corre hacia abajo los de debajo: nombre, ronda, fase y cifras
	inc hl			;7b26
	push hl			;7b27
	ld hl,(0841ch)		;7b28   ; 0x841C puesto (records)
	inc hl			;7b2b
	pop de			;7b2c
	call c_ule		;7b2d   ; c_ule: HL = 1 si HL <= DE (sin signo), 0 si no
	jp c,L_7BEC		;7b30
	ld hl,(08294h)		;7b33   ; 0x8294 puntero a la tabla de nombres
	push hl			;7b36
	ld hl,(0841eh)		;7b37   ; 0x841E cifra o puesto (records)
	inc hl			;7b3a
	add hl,hl			;7b3b
	pop de			;7b3c
	add hl,de			;7b3d
	ld a,(hl)			;7b3e   ; HL = la palabra de (HL)
	inc hl			;7b3f
	ld h,(hl)			;7b40
	ld l,a			;7b41
	push hl			;7b42
	ld hl,(08294h)		;7b43   ; 0x8294 puntero a la tabla de nombres
	push hl			;7b46
	ld hl,(0841eh)		;7b47   ; 0x841E cifra o puesto (records)
	add hl,hl			;7b4a
	pop de			;7b4b
	add hl,de			;7b4c
	ld a,(hl)			;7b4d   ; HL = la palabra de (HL)
	inc hl			;7b4e
	ld h,(hl)			;7b4f
	ld l,a			;7b50
	pop de			;7b51
	call c_strcpy		;7b52   ; c_strcpy: strcpy(HL, DE)
	ld hl,(08406h)		;7b55   ; 0x8406 puntero a las fases de los records
	push hl			;7b58
	ld hl,(0841eh)		;7b59   ; 0x841E cifra o puesto (records)
	add hl,hl			;7b5c
	pop de			;7b5d
	add hl,de			;7b5e
	ld a,(hl)			;7b5f   ; HL = la palabra de (HL)
	inc hl			;7b60
	ld h,(hl)			;7b61
	ld l,a			;7b62
	ld de,(08406h)		;7b63   ; 0x8406 puntero a las fases de los records
	push hl			;7b67
	push de			;7b68
	ld hl,(0841eh)		;7b69   ; 0x841E cifra o puesto (records)
	inc hl			;7b6c
	add hl,hl			;7b6d
	pop de			;7b6e
	add hl,de			;7b6f
	pop de			;7b70
	ld (hl),e			;7b71
	inc hl			;7b72
	ld (hl),d			;7b73
	ld hl,(083f0h)		;7b74   ; 0x83F0 puntero a las rondas de los records
	push hl			;7b77
	ld hl,(0841eh)		;7b78   ; 0x841E cifra o puesto (records)
	add hl,hl			;7b7b
	pop de			;7b7c
	add hl,de			;7b7d
	ld a,(hl)			;7b7e   ; HL = la palabra de (HL)
	inc hl			;7b7f
	ld h,(hl)			;7b80
	ld l,a			;7b81
	ld de,(083f0h)		;7b82   ; 0x83F0 puntero a las rondas de los records
	push hl			;7b86
	push de			;7b87
	ld hl,(0841eh)		;7b88   ; 0x841E cifra o puesto (records)
	inc hl			;7b8b
	add hl,hl			;7b8c
	pop de			;7b8d
	add hl,de			;7b8e
	pop de			;7b8f
	ld (hl),e			;7b90
	inc hl			;7b91
	ld (hl),d			;7b92
	ld hl,00000h		;7b93
	ld (08420h),hl		;7b96   ; 0x8420 variable de records
	jp L_7BA3		;7b99
L_7B9C:
	ld hl,(08420h)		;7b9c   ; 0x8420 variable de records
	inc hl			;7b9f
	ld (08420h),hl		;7ba0   ; 0x8420 variable de records
L_7BA3:
	ld de,(08420h)		;7ba3   ; 0x8420 variable de records
	ld hl,0000ah		;7ba7
	call L_BB70		;7baa   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7BE9		;7bad
	ld hl,(08312h)		;7bb0   ; 0x8312 puntero a las cifras de los records
	push hl			;7bb3
	ld de,(0841eh)		;7bb4   ; 0x841E cifra o puesto (records)
	ld hl,0000bh		;7bb8
	call c_mul32		;7bbb   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(08420h)		;7bbe   ; 0x8420 variable de records
	add hl,de			;7bc2
	add hl,hl			;7bc3
	pop de			;7bc4
	add hl,de			;7bc5
	ld a,(hl)			;7bc6   ; HL = la palabra de (HL)
	inc hl			;7bc7
	ld h,(hl)			;7bc8
	ld l,a			;7bc9
	ld de,(08312h)		;7bca   ; 0x8312 puntero a las cifras de los records
	push hl			;7bce
	push de			;7bcf
	ld hl,(0841eh)		;7bd0   ; 0x841E cifra o puesto (records)
	inc hl			;7bd3
	ld de,0000bh		;7bd4
	call c_mul32		;7bd7   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(08420h)		;7bda   ; 0x8420 variable de records
	add hl,de			;7bde
	add hl,hl			;7bdf
	pop de			;7be0
	add hl,de			;7be1
	pop de			;7be2
	ld (hl),e			;7be3
	inc hl			;7be4
	ld (hl),d			;7be5
	jp L_7B9C		;7be6
L_7BE9:
	jp L_7B1C		;7be9
L_7BEC:
	ld hl,00000h		;7bec
	ld (0841eh),hl		;7bef   ; 0x841E cifra o puesto (records)
	jp L_7BFC		;7bf2
L_7BF5:
	ld hl,(0841eh)		;7bf5   ; 0x841E cifra o puesto (records)
	inc hl			;7bf8
	ld (0841eh),hl		;7bf9   ; 0x841E cifra o puesto (records)
L_7BFC:
	ld de,(0841eh)		;7bfc   ; 0x841E cifra o puesto (records)
	ld hl,0000ah		;7c00
	call L_BB70		;7c03   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7C36		;7c06
	ld hl,(06110h)		;7c09   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7c0c
	ld hl,(0841eh)		;7c0d   ; 0x841E cifra o puesto (records)
	add hl,hl			;7c10
	pop de			;7c11
	add hl,de			;7c12
	ld a,(hl)			;7c13   ; HL = la palabra de (HL)
	inc hl			;7c14
	ld h,(hl)			;7c15
	ld l,a			;7c16
	ld de,(08312h)		;7c17   ; 0x8312 puntero a las cifras de los records
	push hl			;7c1b
	push de			;7c1c
	ld de,(0841ch)		;7c1d   ; 0x841C puesto (records)
	ld hl,0000bh		;7c21
	call c_mul32		;7c24   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0841eh)		;7c27   ; 0x841E cifra o puesto (records)
	add hl,de			;7c2b
	add hl,hl			;7c2c
	pop de			;7c2d
	add hl,de			;7c2e
	pop de			;7c2f
	ld (hl),e			;7c30
	inc hl			;7c31
	ld (hl),d			;7c32
	jp L_7BF5		;7c33
L_7C36:
	ld hl,(08310h)		;7c36   ; 0x8310 ronda (records)
	ld de,(083f0h)		;7c39   ; 0x83F0 puntero a las rondas de los records
	push hl			;7c3d
	push de			;7c3e
	ld hl,(0841ch)		;7c3f   ; 0x841C puesto (records)
	add hl,hl			;7c42
	pop de			;7c43
	add hl,de			;7c44
	pop de			;7c45
	ld (hl),e			;7c46
	inc hl			;7c47
	ld (hl),d			;7c48
	ld hl,(0830eh)		;7c49   ; 0x830E fase (records)
	ld de,(08406h)		;7c4c   ; 0x8406 puntero a las fases de los records
	push hl			;7c50
	push de			;7c51
	ld hl,(0841ch)		;7c52   ; 0x841C puesto (records)
	add hl,hl			;7c55
	pop de			;7c56
	add hl,de			;7c57
	pop de			;7c58
	ld (hl),e			;7c59
	inc hl			;7c5a
	ld (hl),d			;7c5b
	ld hl,(0841ch)		;7c5c   ; 0x841C puesto (records)
	ld (08428h),hl		;7c5f   ; 0x8428 puesto nuevo (records)
	ld hl,(08294h)		;7c62   ; 0x8294 puntero a la tabla de nombres
	push hl			;7c65
	ld hl,(08428h)		;7c66   ; 0x8428 puesto nuevo (records)
	add hl,hl			;7c69
	pop de			;7c6a
	add hl,de			;7c6b
	ld a,(hl)			;7c6c   ; HL = la palabra de (HL)
	inc hl			;7c6d
	ld h,(hl)			;7c6e
	ld l,a			;7c6f
	push hl			;7c70
	ld hl,00000h		;7c71
	ld a,l			;7c74
	pop hl			;7c75
	ld (hl),a			;7c76
	inc hl			;7c77
	push hl			;7c78
	ld hl,00000h		;7c79
	ld a,l			;7c7c
	pop hl			;7c7d
	ld (hl),a			;7c7e
	jp records_pinta		;7c7f   ; records_pinta: Pinta la tabla
L_7C82:
	jp L_7A5A		;7c82
records_pinta:		; Pinta la tabla: "HIGH SCORE", "RANK NAME R S SCORE" y los 10 puestos con nombre, ronda (R), fase (S) y puntos
	ld a,011h		;7c85
	call borra_pagina0		;7c87   ; borra_pagina0: HMMV de toda la pagina 0 con el byte A (512 x 212 = 0x200 x 0xD4)
	ld hl,00001h		;7c8a
	push hl			;7c8d
	ld hl,00002h		;7c8e
	push hl			;7c91
	ld de,0001eh		;7c92
	ld hl,00010h		;7c95
	call recuadro_letras		;7c98   ; ventana_marco: Un recuadro
	ld hl,00007h		;7c9b
	ld (0612ah),hl		;7c9e   ; 0x612A cancion
	ld hl,00003h		;7ca1
	ld (08426h),hl		;7ca4   ; 0x8426 variable de records_pinta
	ld hl,0000ah		;7ca7
	push hl			;7caa
	ld hl,(08426h)		;7cab   ; 0x8426 variable de records_pinta
	push hl			;7cae
	ld hl,08438h		;7caf
	ld de,00004h		;7cb2
	ex de,hl			;7cb5
	call texto		;7cb6   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,00002h		;7cb9
	ld de,(08426h)		;7cbc   ; 0x8426 variable de records_pinta
	add hl,de			;7cc0
	ld (08426h),hl		;7cc1   ; 0x8426 variable de records_pinta
	ld hl,00001h		;7cc4
	push hl			;7cc7
	ld hl,(08426h)		;7cc8   ; 0x8426 variable de records_pinta
	push hl			;7ccb
	ld hl,08443h		;7ccc
	ld de,00007h		;7ccf
	ex de,hl			;7cd2
	call texto		;7cd3   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(08426h)		;7cd6   ; 0x8426 variable de records_pinta
	inc hl			;7cd9
	ld (08426h),hl		;7cda   ; 0x8426 variable de records_pinta
	ld hl,00000h		;7cdd
	ld (0841ch),hl		;7ce0   ; 0x841C puesto (records)
	jp L_7CED		;7ce3
L_7CE6:
	ld hl,(0841ch)		;7ce6   ; 0x841C puesto (records)
	inc hl			;7ce9
	ld (0841ch),hl		;7cea   ; 0x841C puesto (records)
L_7CED:
	ld de,(0841ch)		;7ced   ; 0x841C puesto (records)
	ld hl,0000ah		;7cf1
	call L_BB70		;7cf4   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,records_fin		;7cf7   ; records_fin: La musica de los records y, si hay puesto nuevo, el nombre (7E88)
	ld hl,(0841ch)		;7cfa   ; 0x841C puesto (records)
	inc hl			;7cfd
	push hl			;7cfe
	ld de,(0842ah)		;7cff   ; 0x842A variable de records_pinta
	ld hl,00000h		;7d03
	call numero_texto		;7d06   ; numero_texto: Escribe el numero BC en el texto DE
	ld de,(08428h)		;7d09   ; 0x8428 puesto nuevo (records)
	ld hl,(0841ch)		;7d0d   ; 0x841C puesto (records)
	call c_eq		;7d10   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_7D1F		;7d13
	ld hl,00002h		;7d16
	ld (08436h),hl		;7d19   ; 0x8436 variable de records_pinta
	jp L_7D25		;7d1c
L_7D1F:
	ld hl,00007h		;7d1f
	ld (08436h),hl		;7d22   ; 0x8436 variable de records_pinta
L_7D25:
	ld hl,00001h		;7d25
	push hl			;7d28
	ld hl,(08426h)		;7d29   ; 0x8426 variable de records_pinta
	push hl			;7d2c
	ld hl,(0842ah)		;7d2d   ; 0x842A variable de records_pinta
	inc hl			;7d30
	inc hl			;7d31
	inc hl			;7d32
	ld de,(08436h)		;7d33   ; 0x8436 variable de records_pinta
	ex de,hl			;7d37
	call texto		;7d38   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,00006h		;7d3b
	push hl			;7d3e
	ld hl,(08426h)		;7d3f   ; 0x8426 variable de records_pinta
	push hl			;7d42
	ld hl,(08294h)		;7d43   ; 0x8294 puntero a la tabla de nombres
	push hl			;7d46
	ld hl,(0841ch)		;7d47   ; 0x841C puesto (records)
	add hl,hl			;7d4a
	pop de			;7d4b
	add hl,de			;7d4c
	ld a,(hl)			;7d4d   ; HL = la palabra de (HL)
	inc hl			;7d4e
	ld h,(hl)			;7d4f
	ld l,a			;7d50
	ld de,00007h		;7d51
	ex de,hl			;7d54
	call texto		;7d55   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(083f0h)		;7d58   ; 0x83F0 puntero a las rondas de los records
	push hl			;7d5b
	ld hl,(0841ch)		;7d5c   ; 0x841C puesto (records)
	add hl,hl			;7d5f
	pop de			;7d60
	add hl,de			;7d61
	ld a,(hl)			;7d62   ; HL = la palabra de (HL)
	inc hl			;7d63
	ld h,(hl)			;7d64
	ld l,a			;7d65
	push hl			;7d66
	ld de,(0842ah)		;7d67   ; 0x842A variable de records_pinta
	ld hl,00002h		;7d6b
	call numero_texto		;7d6e   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,00011h		;7d71
	push hl			;7d74
	ld hl,(08426h)		;7d75   ; 0x8426 variable de records_pinta
	push hl			;7d78
	ld de,(0842ah)		;7d79   ; 0x842A variable de records_pinta
	ld hl,(08436h)		;7d7d   ; 0x8436 variable de records_pinta
	call texto		;7d80   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,(08406h)		;7d83   ; 0x8406 puntero a las fases de los records
	push hl			;7d86
	ld hl,(0841ch)		;7d87   ; 0x841C puesto (records)
	add hl,hl			;7d8a
	pop de			;7d8b
	add hl,de			;7d8c
	ld a,(hl)			;7d8d   ; HL = la palabra de (HL)
	inc hl			;7d8e
	ld h,(hl)			;7d8f
	ld l,a			;7d90
	push hl			;7d91
	ld de,(0842ah)		;7d92   ; 0x842A variable de records_pinta
	ld hl,00002h		;7d96
	call numero_texto		;7d99   ; numero_texto: Escribe el numero BC en el texto DE
	ld hl,00014h		;7d9c
	push hl			;7d9f
	ld hl,(08426h)		;7da0   ; 0x8426 variable de records_pinta
	push hl			;7da3
	ld de,(0842ah)		;7da4   ; 0x842A variable de records_pinta
	ld hl,(08436h)		;7da8   ; 0x8436 variable de records_pinta
	call texto		;7dab   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	ld hl,00000h		;7dae
	ld (0841eh),hl		;7db1   ; 0x841E cifra o puesto (records)
	jp L_7DBE		;7db4
L_7DB7:
	ld hl,(0841eh)		;7db7   ; 0x841E cifra o puesto (records)
	inc hl			;7dba
	ld (0841eh),hl		;7dbb   ; 0x841E cifra o puesto (records)
L_7DBE:
	ld de,(0841eh)		;7dbe   ; 0x841E cifra o puesto (records)
	ld hl,0000ah		;7dc2
	call L_BB70		;7dc5   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7DF8		;7dc8
	ld hl,(08312h)		;7dcb   ; 0x8312 puntero a las cifras de los records
	push hl			;7dce
	ld de,(0841ch)		;7dcf   ; 0x841C puesto (records)
	ld hl,0000bh		;7dd3
	call c_mul32		;7dd6   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(0841eh)		;7dd9   ; 0x841E cifra o puesto (records)
	add hl,de			;7ddd
	add hl,hl			;7dde
	pop de			;7ddf
	add hl,de			;7de0
	ld a,(hl)			;7de1   ; HL = la palabra de (HL)
	inc hl			;7de2
	ld h,(hl)			;7de3
	ld l,a			;7de4
	ld de,(06110h)		;7de5   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;7de9
	push de			;7dea
	ld hl,(0841eh)		;7deb   ; 0x841E cifra o puesto (records)
	add hl,hl			;7dee
	pop de			;7def
	add hl,de			;7df0
	pop de			;7df1
	ld (hl),e			;7df2
	inc hl			;7df3
	ld (hl),d			;7df4
	jp L_7DB7		;7df5
L_7DF8:
	ld de,00017h		;7df8
	ld hl,00008h		;7dfb
	call c_mul32		;7dfe   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;7e01
	ld de,(08426h)		;7e02   ; 0x8426 variable de records_pinta
	ld hl,0000ah		;7e06
	call c_mul32		;7e09   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,(08436h)		;7e0c   ; 0x8436 variable de records_pinta
	ex de,hl			;7e10
	call puntos_pinta		;7e11   ; (cartucho) puntos_pinta: Pinta la puntuacion (las 10 cifras de 940A, sin los ceros de delante) en la posi
	ld hl,(08426h)		;7e14   ; 0x8426 variable de records_pinta
	inc hl			;7e17
	ld (08426h),hl		;7e18   ; 0x8426 variable de records_pinta
	jp L_7CE6		;7e1b
records_fin:		; La musica de los records y, si hay puesto nuevo, el nombre (7E88); despues "GAME OVER" hasta que acabe la musica o se pulse algo
	ld de,00000h		;7e1e
	ld hl,00000h		;7e21
	ld b,000h		;7e24
	ld c,0d4h		;7e26
	call hmmm_01		;7e28   ; hmmm_01: HMMM (0xD0) copia un rectangulo de VRAM a VRAM
	ld hl,068e4h		;7e2b
	call L_A573		;7e2e   ; fundido_entrada: Pone la musica de 612A, enciende la pantalla y lleva la paleta de trabajo hasta
	ld de,(08428h)		;7e31   ; 0x8428 puesto nuevo (records)
	ld hl,0000ah		;7e35
	call L_BB70		;7e38   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7E54		;7e3b
	ld hl,(08294h)		;7e3e   ; 0x8294 puntero a la tabla de nombres
	push hl			;7e41
	ld hl,(08428h)		;7e42   ; 0x8428 puesto nuevo (records)
	add hl,hl			;7e45
	pop de			;7e46
	add hl,de			;7e47
	ld a,(hl)			;7e48   ; HL = la palabra de (HL)
	inc hl			;7e49
	ld h,(hl)			;7e4a
	ld l,a			;7e4b
	ld de,(08428h)		;7e4c   ; 0x8428 puesto nuevo (records)
	ex de,hl			;7e50
	call nombre_pide		;7e51   ; nombre_pide: Pide el nombre (9 letras) para el record DE
L_7E54:
	ld hl,00006h		;7e54
	push hl			;7e57
	ld hl,00010h		;7e58
	push hl			;7e5b
	ld hl,08461h		;7e5c
	ld de,00002h		;7e5f
	ex de,hl			;7e62
	call texto		;7e63   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
L_7E66:
	call musica_estado		;7e66   ; musica_estado: Pregunta al motor (orden 8)
	ld de,00012h		;7e69
	ex de,hl			;7e6c
	call L_BB70		;7e6d   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7E86		;7e70
	ld hl,00001h		;7e73
	call tecla_alguna		;7e76   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld de,00000h		;7e79
	call c_ne		;7e7c   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_7E83		;7e7f
	ret			;7e82
L_7E83:
	jp L_7E66		;7e83
L_7E86:
	ret			;7e86
L_7E87:
	ex de,hl			;7e87
nombre_pide:		; (cartucho) Pide el nombre (9 letras) para el record DE: una ventana con el abecedario (B759: A-Z . ! # $ espacio), las direcciones mueven la eleccion y el espacio pone la letra
	ld (0846bh),hl		;7e88   ; 0x846B argumento de nombre_pide
	ld (0846dh),de		;7e8b   ; 0x846D argumento de nombre_pide
	ld hl,00000h		;7e8f
	ld de,(0846dh)		;7e92   ; 0x846D argumento de nombre_pide
	ld a,l			;7e96
	ld (de),a			;7e97
	ld hl,00006h		;7e98
	ld (0849ah),hl		;7e9b   ; 0x849A argumento de nombre_pide
	ld hl,00002h		;7e9e
	ld (084a2h),hl		;7ea1   ; 0x84A2 argumento de nombre_pide
	ld de,(0846bh)		;7ea4   ; 0x846B argumento de nombre_pide
	ld hl,00006h		;7ea8
	add hl,de			;7eab
	ld (0849ch),hl		;7eac   ; 0x849C variable de nombre_pide
	ld hl,00009h		;7eaf
	push hl			;7eb2
	ld hl,00011h		;7eb3
	push hl			;7eb6
	ld de,0000fh		;7eb7
	ld hl,00002h		;7eba
	call recuadro_letras		;7ebd   ; ventana_marco: Un recuadro
	ld hl,00000h		;7ec0
	ld (084ach),hl		;7ec3   ; 0x84AC variable de nombre_pide
	jp L_7ED0		;7ec6
L_7EC9:
	ld hl,(084ach)		;7ec9   ; 0x84AC variable de nombre_pide
	inc hl			;7ecc
	ld (084ach),hl		;7ecd   ; 0x84AC variable de nombre_pide
L_7ED0:
	ld de,(084ach)		;7ed0   ; 0x84AC variable de nombre_pide
	ld hl,00002h		;7ed4
	call L_BB70		;7ed7   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7F3B		;7eda
	ld hl,00000h		;7edd
	ld (084aah),hl		;7ee0   ; 0x84AA variable de nombre_pide
	jp L_7EED		;7ee3
L_7EE6:
	ld hl,(084aah)		;7ee6   ; 0x84AA variable de nombre_pide
	inc hl			;7ee9
	ld (084aah),hl		;7eea   ; 0x84AA variable de nombre_pide
L_7EED:
	ld de,(084aah)		;7eed   ; 0x84AA variable de nombre_pide
	ld hl,0000fh		;7ef1
	call L_BB70		;7ef4   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_7F38		;7ef7
	ld hl,(084aeh)		;7efa   ; 0x84AE variable de nombre_pide
	push hl			;7efd
	ld de,(0846fh)		;7efe   ; 0x846F variable de nombre_letra, nombre_pide
	ld hl,(084aah)		;7f02   ; 0x84AA variable de nombre_pide
	add hl,de			;7f05
	push hl			;7f06
	ld de,(084ach)		;7f07   ; 0x84AC variable de nombre_pide
	ld hl,0000fh		;7f0b
	call c_mul32		;7f0e   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;7f11   ; quita de la pila el argumento que se le paso
	add hl,de			;7f12
	ld l,(hl)			;7f13
	ld h,000h		;7f14
	ld a,l			;7f16
	pop hl			;7f17
	ld (hl),a			;7f18
	ld de,(084aah)		;7f19   ; 0x84AA variable de nombre_pide
	ld hl,00009h		;7f1d
	add hl,de			;7f20
	push hl			;7f21
	ld de,(084ach)		;7f22   ; 0x84AC variable de nombre_pide
	ld hl,00011h		;7f26
	add hl,de			;7f29
	push hl			;7f2a
	ld de,(084aeh)		;7f2b   ; 0x84AE variable de nombre_pide
	ld hl,00007h		;7f2f
	call texto		;7f32   ; texto: Pinta la cadena DE en la casilla (X, Y de la pila) con el color HL
	jp L_7EE6		;7f35
L_7F38:
	jp L_7EC9		;7f38
L_7F3B:
	ld hl,00000h		;7f3b
	ld (084a6h),hl		;7f3e   ; 0x84A6 variable de nombre_letra, nombre_pide
	ld hl,00000h		;7f41
	ld (084a8h),hl		;7f44   ; 0x84A8 variable de nombre_letra, nombre_pide
	ld hl,00000h		;7f47
	ld (084a4h),hl		;7f4a   ; 0x84A4 variable de nombre_pide
	ld hl,00000h		;7f4d
	ld (08490h),hl		;7f50   ; 0x8490 variable de nombre_pide
	jp L_7F5D		;7f53
L_7F56:
	ld hl,(08490h)		;7f56   ; 0x8490 variable de nombre_pide
	inc hl			;7f59
	ld (08490h),hl		;7f5a   ; 0x8490 variable de nombre_pide
L_7F5D:
	ld de,(08490h)		;7f5d   ; 0x8490 variable de nombre_pide
	ld hl,00009h		;7f61
	call L_BB70		;7f64   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_818D		;7f67
L_7F6A:
	call direccion_nueva_b		;7f6a   ; direccion_nueva_b: Como direccion_nueva (AB19) con la otra lista de teclas (AC6B)
	ld de,00004h		;7f6d
	call c_eq		;7f70   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_7F79		;7f73
	jp L_7F6A		;7f76
L_7F79:
	ld hl,00000h		;7f79
	ld (08496h),hl		;7f7c   ; 0x8496 variable de nombre_pide
L_7F7F:
	ld hl,00001h		;7f7f
	ld a,h			;7f82
	or l			;7f83
	jp z,L_8128		;7f84
	ld de,(0849ah)		;7f87   ; 0x849A argumento de nombre_pide
	ld hl,00008h		;7f8b
	call c_mul32		;7f8e   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;7f91
	call c_mul32		;7f94   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;7f97
	ld de,(0849ch)		;7f98   ; 0x849C variable de nombre_pide
	ld hl,0000ah		;7f9c
	call c_mul32		;7f9f   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;7fa2   ; quita de la pila el argumento que se le paso
	add hl,de			;7fa3
	ld (0849eh),hl		;7fa4   ; 0x849E variable de nombre_pide
	ld de,(084a6h)		;7fa7   ; 0x84A6 variable de nombre_letra, nombre_pide
	ld hl,00009h		;7fab
	add hl,de			;7fae
	ld de,00008h		;7faf
	call c_mul32		;7fb2   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;7fb5
	call c_mul32		;7fb8   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;7fbb
	ld de,(084a8h)		;7fbc   ; 0x84A8 variable de nombre_letra, nombre_pide
	ld hl,00011h		;7fc0
	add hl,de			;7fc3
	ld de,0000ah		;7fc4
	call c_mul32		;7fc7   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;7fca   ; quita de la pila el argumento que se le paso
	add hl,de			;7fcb
	ld (084a0h),hl		;7fcc   ; 0x84A0 variable de nombre_pide
	call direccion_nueva_b		;7fcf   ; direccion_nueva_b: Como direccion_nueva (AB19) con la otra lista de teclas (AC6B)
	ld (08494h),hl		;7fd2   ; 0x8494 variable de nombre_pide
	ld de,(08494h)		;7fd5   ; 0x8494 variable de nombre_pide
	ld hl,00004h		;7fd9
	call c_eq		;7fdc   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_8085		;7fdf
	ld de,(084a4h)		;7fe2   ; 0x84A4 variable de nombre_pide
	ld hl,0001ch		;7fe6
	call c_eq		;7fe9   ; c_eq: HL = 1 si HL == DE, 0 si no
	push hl			;7fec
	ld de,(0849ah)		;7fed   ; 0x849A argumento de nombre_pide
	ld hl,00006h		;7ff1
	call c_ne		;7ff4   ; c_ne: HL = 1 si HL != DE, 0 si no
	pop de			;7ff7   ; quita de la pila el argumento que se le paso
	call c_and		;7ff8   ; c_and: HL = HL & DE
	ld a,h			;7ffb
	or l			;7ffc
	jp z,L_805F		;7ffd
	ld hl,084b2h		;8000
	push hl			;8003
	ld de,(0849eh)		;8004   ; 0x849E variable de nombre_pide
	ld hl,00007h		;8008
	call letra_pinta		;800b   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(0849ah)		;800e   ; 0x849A argumento de nombre_pide
	dec hl			;8011
	ld (0849ah),hl		;8012   ; 0x849A argumento de nombre_pide
	ld hl,(08490h)		;8015   ; 0x8490 variable de nombre_pide
	dec hl			;8018
	ld (08490h),hl		;8019   ; 0x8490 variable de nombre_pide
	ld de,(0849ah)		;801c   ; 0x849A argumento de nombre_pide
	ld hl,00008h		;8020
	call c_mul32		;8023   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;8026
	call c_mul32		;8029   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;802c
	ld de,(0849ch)		;802d   ; 0x849C variable de nombre_pide
	ld hl,0000ah		;8031
	call c_mul32		;8034   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;8037   ; quita de la pila el argumento que se le paso
	add hl,de			;8038
	ld (0849eh),hl		;8039   ; 0x849E variable de nombre_pide
	ld hl,084b4h		;803c
	push hl			;803f
	ld de,(0849eh)		;8040   ; 0x849E variable de nombre_pide
	ld hl,00007h		;8044
	call letra_pinta		;8047   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
L_804A:
	call direccion_nueva_b		;804a   ; direccion_nueva_b: Como direccion_nueva (AB19) con la otra lista de teclas (AC6B)
	ld de,00004h		;804d
	call c_eq		;8050   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_8059		;8053
	jp L_804A		;8056
L_8059:
	jp L_8125		;8059
L_805C:
	jp L_8085		;805c
L_805F:
	ld de,(084a4h)		;805f   ; 0x84A4 variable de nombre_pide
	ld hl,0001dh		;8063
	call c_eq		;8066   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_806F		;8069
	jp L_818D		;806c
L_806F:
	ld de,(084a4h)		;806f   ; 0x84A4 variable de nombre_pide
	ld hl,0001ch		;8073
	call c_ne		;8076   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_8082		;8079
	jp L_8128		;807c
L_807F:
	jp L_8085		;807f
L_8082:
	jp L_8125		;8082
L_8085:
	ld de,(0846fh)		;8085   ; 0x846F variable de nombre_letra, nombre_pide
	ld hl,(084a4h)		;8089   ; 0x84A4 variable de nombre_pide
	add hl,de			;808c
	push hl			;808d
	ld de,(084a0h)		;808e   ; 0x84A0 variable de nombre_pide
	ld hl,00002h		;8092
	call letra_pinta		;8095   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(08498h)		;8098
	inc hl			;809b
	ld (08498h),hl		;809c
	ld de,(08498h)		;809f
	ld hl,002bch		;80a3
	call c_eq		;80a6   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_80B2		;80a9
	ld hl,00000h		;80ac
	ld (08498h),hl		;80af
L_80B2:
	ld de,(08494h)		;80b2   ; 0x8494 variable de nombre_pide
	ld hl,00000h		;80b6
	call c_eq		;80b9   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_80CE		;80bc
	ld hl,00000h		;80bf
	ld (08492h),hl		;80c2
	ld hl,00000h		;80c5
	ld (08496h),hl		;80c8   ; 0x8496 variable de nombre_pide
	jp L_8125		;80cb
L_80CE:
	ld de,(08494h)		;80ce   ; 0x8494 variable de nombre_pide
	ld hl,(08492h)		;80d2
	call c_eq		;80d5   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_8102		;80d8
	ld hl,(08496h)		;80db   ; 0x8496 variable de nombre_pide
	inc hl			;80de
	ld (08496h),hl		;80df   ; 0x8496 variable de nombre_pide
	ld de,(08496h)		;80e2   ; 0x8496 variable de nombre_pide
	ld hl,00320h		;80e6
	call c_eq		;80e9   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_8102		;80ec
	ld de,(08494h)		;80ef   ; 0x8494 variable de nombre_pide
	ld hl,(084a4h)		;80f3   ; 0x84A4 variable de nombre_pide
	call nombre_letra		;80f6   ; nombre_letra: Pinta la letra elegida y mueve el cursor de la ventana del abecedario
	ld (084a4h),hl		;80f9   ; 0x84A4 variable de nombre_pide
	ld hl,002a8h		;80fc
	ld (08496h),hl		;80ff   ; 0x8496 variable de nombre_pide
L_8102:
	ld de,(08494h)		;8102   ; 0x8494 variable de nombre_pide
	ld hl,(08492h)		;8106
	call c_eq		;8109   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_8112		;810c
	jp L_8125		;810f
L_8112:
	ld hl,(08494h)		;8112   ; 0x8494 variable de nombre_pide
	ld (08492h),hl		;8115
	ld de,(08494h)		;8118   ; 0x8494 variable de nombre_pide
	ld hl,(084a4h)		;811c   ; 0x84A4 variable de nombre_pide
	call nombre_letra		;811f   ; nombre_letra: Pinta la letra elegida y mueve el cursor de la ventana del abecedario
	ld (084a4h),hl		;8122   ; 0x84A4 variable de nombre_pide
L_8125:
	jp L_7F7F		;8125
L_8128:
	ld de,(084a4h)		;8128   ; 0x84A4 variable de nombre_pide
	ld hl,0001bh		;812c
	call c_eq		;812f   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_813B		;8132
	ld hl,0001eh		;8135
	ld (084a4h),hl		;8138   ; 0x84A4 variable de nombre_pide
L_813B:
	ld de,(0846fh)		;813b   ; 0x846F variable de nombre_letra, nombre_pide
	ld hl,(084a4h)		;813f   ; 0x84A4 variable de nombre_pide
	add hl,de			;8142
	push hl			;8143
	ld de,(0849eh)		;8144   ; 0x849E variable de nombre_pide
	ld hl,00002h		;8148
	call letra_pinta		;814b   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
	ld hl,(08294h)		;814e   ; 0x8294 puntero a la tabla de nombres
	push hl			;8151
	ld hl,(0846bh)		;8152   ; 0x846B argumento de nombre_pide
	add hl,hl			;8155
	pop de			;8156
	add hl,de			;8157
	ld a,(hl)			;8158   ; HL = la palabra de (HL)
	inc hl			;8159
	ld h,(hl)			;815a
	ld l,a			;815b
	ld de,(08490h)		;815c   ; 0x8490 variable de nombre_pide
	add hl,de			;8160
	push hl			;8161
	ld de,(0846fh)		;8162   ; 0x846F variable de nombre_letra, nombre_pide
	ld hl,(084a4h)		;8166   ; 0x84A4 variable de nombre_pide
	add hl,de			;8169
	ld l,(hl)			;816a
	ld h,000h		;816b
	ld a,l			;816d
	pop hl			;816e
	ld (hl),a			;816f
	ld de,(084a4h)		;8170   ; 0x84A4 variable de nombre_pide
	ld hl,0001eh		;8174
	call c_eq		;8177   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_8183		;817a
	ld hl,0001bh		;817d
	ld (084a4h),hl		;8180   ; 0x84A4 variable de nombre_pide
L_8183:
	ld hl,(0849ah)		;8183   ; 0x849A argumento de nombre_pide
	inc hl			;8186
	ld (0849ah),hl		;8187   ; 0x849A argumento de nombre_pide
	jp L_7F56		;818a
L_818D:
	ld hl,(08294h)		;818d   ; 0x8294 puntero a la tabla de nombres
	push hl			;8190
	ld hl,(0846bh)		;8191   ; 0x846B argumento de nombre_pide
	add hl,hl			;8194
	pop de			;8195
	add hl,de			;8196
	ld a,(hl)			;8197   ; HL = la palabra de (HL)
	inc hl			;8198
	ld h,(hl)			;8199
	ld l,a			;819a
	ld de,(08490h)		;819b   ; 0x8490 variable de nombre_pide
	add hl,de			;819f
	push hl			;81a0
	ld hl,00000h		;81a1
	ld a,l			;81a4
	pop hl			;81a5
	ld (hl),a			;81a6
	ret			;81a7
L_81A8:
	ex de,hl			;81a8
nombre_letra:		; Pinta la letra elegida y mueve el cursor de la ventana del abecedario
	ld (084b8h),hl		;81a9   ; 0x84B8 argumento de nombre_letra
	ld (084b6h),de		;81ac   ; 0x84B6 argumento de nombre_letra
	ld de,(084a6h)		;81b0   ; 0x84A6 variable de nombre_letra, nombre_pide
	ld hl,00009h		;81b4
	add hl,de			;81b7
	ld de,00008h		;81b8
	call c_mul32		;81bb   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00100h		;81be
	call c_mul32		;81c1   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	push hl			;81c4
	ld de,(084a8h)		;81c5   ; 0x84A8 variable de nombre_letra, nombre_pide
	ld hl,00011h		;81c9
	add hl,de			;81cc
	ld de,0000ah		;81cd
	call c_mul32		;81d0   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;81d3   ; quita de la pila el argumento que se le paso
	add hl,de			;81d4
	ld (084bch),hl		;81d5   ; 0x84BC variable de nombre_letra
	ld de,(084b6h)		;81d8   ; 0x84B6 argumento de nombre_letra
	ld hl,00003h		;81dc
	call c_eq		;81df   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_81FF		;81e2
	ld hl,(084a6h)		;81e5   ; 0x84A6 variable de nombre_letra, nombre_pide
	inc hl			;81e8
	ld (084a6h),hl		;81e9   ; 0x84A6 variable de nombre_letra, nombre_pide
	ld de,(084a6h)		;81ec   ; 0x84A6 variable de nombre_letra, nombre_pide
	ld hl,0000fh		;81f0
	call c_eq		;81f3   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_81FF		;81f6
	ld hl,00000h		;81f9
	ld (084a6h),hl		;81fc   ; 0x84A6 variable de nombre_letra, nombre_pide
L_81FF:
	ld de,(084b6h)		;81ff   ; 0x84B6 argumento de nombre_letra
	ld hl,00002h		;8203
	call c_eq		;8206   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_8226		;8209
	ld hl,(084a6h)		;820c   ; 0x84A6 variable de nombre_letra, nombre_pide
	dec hl			;820f
	ld (084a6h),hl		;8210   ; 0x84A6 variable de nombre_letra, nombre_pide
	ld de,(084a6h)		;8213   ; 0x84A6 variable de nombre_letra, nombre_pide
	ld hl,0ffffh		;8217   ; 0xFFFF variable de pagina0_pon
	call c_eq		;821a   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_8226		;821d
	ld hl,0000eh		;8220
	ld (084a6h),hl		;8223   ; 0x84A6 variable de nombre_letra, nombre_pide
L_8226:
	ld de,(084b6h)		;8226   ; 0x84B6 argumento de nombre_letra
	ld hl,00001h		;822a
	call c_eq		;822d   ; c_eq: HL = 1 si HL == DE, 0 si no
	push hl			;8230
	ld de,(084b6h)		;8231   ; 0x84B6 argumento de nombre_letra
	ld hl,00005h		;8235
	call c_eq		;8238   ; c_eq: HL = 1 si HL == DE, 0 si no
	pop de			;823b   ; quita de la pila el argumento que se le paso
	call c_or		;823c   ; c_or: HL = HL | DE
	ld a,h			;823f
	or l			;8240
	jp z,L_825D		;8241
	ld hl,(084a8h)		;8244   ; 0x84A8 variable de nombre_letra, nombre_pide
	ld a,h			;8247
	or l			;8248
	jp z,L_8256		;8249
	ld hl,(084a8h)		;824c   ; 0x84A8 variable de nombre_letra, nombre_pide
	dec hl			;824f
	ld (084a8h),hl		;8250   ; 0x84A8 variable de nombre_letra, nombre_pide
	jp L_825D		;8253
L_8256:
	ld hl,(084a8h)		;8256   ; 0x84A8 variable de nombre_letra, nombre_pide
	inc hl			;8259
	ld (084a8h),hl		;825a   ; 0x84A8 variable de nombre_letra, nombre_pide
L_825D:
	ld hl,(084a6h)		;825d   ; 0x84A6 variable de nombre_letra, nombre_pide
	push hl			;8260
	ld de,(084a8h)		;8261   ; 0x84A8 variable de nombre_letra, nombre_pide
	ld hl,0000fh		;8265
	call c_mul32		;8268   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	pop de			;826b   ; quita de la pila el argumento que se le paso
	add hl,de			;826c
	ld (084bah),hl		;826d   ; 0x84BA variable de nombre_letra
	ld de,(084b8h)		;8270   ; 0x84B8 argumento de nombre_letra
	ld hl,(084bah)		;8274   ; 0x84BA variable de nombre_letra
	call c_ne		;8277   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_8290		;827a
	ld de,(0846fh)		;827d   ; 0x846F variable de nombre_letra, nombre_pide
	ld hl,(084b8h)		;8281   ; 0x84B8 argumento de nombre_letra
	add hl,de			;8284
	push hl			;8285
	ld de,(084bch)		;8286   ; 0x84BC variable de nombre_letra
	ld hl,00007h		;828a
	call letra_pinta		;828d   ; letra_pinta: Pinta la letra de (pila) en la posicion DE con el color HL
L_8290:
	ld hl,(084bah)		;8290   ; 0x84BA variable de nombre_letra
	ret			;8293

; ----------------------------------------------------------------------
; DATOS records_nombres: Los nombres de los records: 8294 la tabla de 10
;   punteros y los nombres por defecto (HASEGAWA, RICHARD, EVGENI, TATYANA,
;   BORIS, GREGOR, VLADIMIR, SVETLANA, STEPAN, MIKHAIL)
;   0x8294..0x8312  (126 bytes)
DATA_records_nombres:
	defb 096h,082h,0aah,082h,0b4h,082h,0beh,082h,0c8h,082h,0d2h,082h,0dch,082h,0e6h,082h	; 8294  ................
	defb 0f0h,082h,0fah,082h,004h,083h,048h,041h,053h,045h,047h,041h,057h,041h,020h,000h	; 82a4  ......HASEGAWA .
	defb 052h,049h,043h,048h,041h,052h,044h,020h,020h,000h,045h,056h,047h,045h,04eh,049h	; 82b4  RICHARD  .EVGENI
	defb 020h,020h,020h,000h,054h,041h,054h,059h,041h,04eh,041h,020h,020h,000h,042h,04fh	; 82c4     .TATYANA  .BO
	defb 052h,049h,053h,020h,020h,020h,020h,000h,047h,052h,045h,047h,04fh,052h,020h,020h	; 82d4  RIS    .GREGOR
	defb 020h,000h,056h,04ch,041h,044h,049h,04dh,049h,052h,020h,000h,053h,056h,045h,054h	; 82e4   .VLADIMIR .SVET
	defb 04ch,041h,04eh,041h,020h,000h,053h,054h,045h,050h,041h,04eh,020h,020h,020h,000h	; 82f4  LANA .STEPAN   .
	defb 04dh,049h,04bh,048h,041h,049h,04ch,020h,020h,000h,000h,000h,000h,000h	; 8304  MIKHAIL  .....

; ----------------------------------------------------------------------
; DATOS records_puntos: Las puntuaciones de los records: 8312 el puntero y 10
;   de 11 cifras (la mas alta primero): 100000, 90000, 80000 ... 10000
;   0x8312..0x83f0  (222 bytes)
DATA_records_puntos:
	defb 014h,083h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h	; 8312  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8322  ................
	defb 000h,000h,000h,000h,009h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8332  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h	; 8342  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8352  ................
	defb 007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8362  ................
	defb 000h,000h,000h,000h,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8372  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,000h,000h,000h	; 8382  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8392  ................
	defb 000h,000h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83a2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,000h,000h,000h,000h,000h,000h,000h	; 83b2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,000h	; 83c2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83d2  ................
	defb 000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83e2  ..............

; ----------------------------------------------------------------------
; DATOS records_ronda_fase: 83F0 el puntero y las rondas (1 en todos) y 8406
;   el puntero y las fases (9 a 0) de los records
;   0x83f0..0x8436  (70 bytes)
DATA_records_ronda_fase:
	defb 0f2h,083h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h	; 83f0  ................
	defb 001h,000h,001h,000h,001h,000h,008h,084h,009h,000h,008h,000h,007h,000h,006h,000h	; 8400  ................
	defb 005h,000h,004h,000h,003h,000h,002h,000h,001h,000h,000h,000h,000h,000h,000h,000h	; 8410  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,02ch,084h,000h,000h,000h,000h	; 8420  ..........,.....
	defb 000h,000h,000h,000h,000h,000h	; 8430

; ----------------------------------------------------------------------
; DATOS records_textos: (cartucho) Textos: "HIGH SCORE", "RANK NAME       R  S
;   SCORE", "GAME OVER", el abecedario del nombre (B759) y las variables del
;   nombre
;   0x8436..0x84be  (136 bytes)
DATA_records_textos:
	defb 000h,000h,048h,049h,047h,048h,020h,053h,043h,04fh,052h,045h,000h,052h,041h,04eh	; 8436  ..HIGH SCORE.RAN
	defb 04bh,020h,04eh,041h,04dh,045h,020h,020h,020h,020h,020h,020h,020h,052h,020h,020h	; 8446  K NAME       R
	defb 053h,020h,020h,020h,020h,053h,043h,04fh,052h,045h,000h,047h,041h,04dh,045h,020h	; 8456  S    SCORE.GAME
	defb 04fh,056h,045h,052h,000h,000h,000h,000h,000h,071h,084h,041h,042h,043h,044h,045h	; 8466  OVER.....q.ABCDE
	defb 046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h,051h,052h,053h,054h,055h	; 8476  FGHIJKLMNOPQRSTU
	defb 056h,057h,058h,059h,05ah,02eh,021h,023h,024h,020h,000h,000h,000h,000h,000h,000h	; 8486  VWXYZ.!#$ ......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8496  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0b0h,084h,020h,000h,020h,000h,020h,000h	; 84a6  .......... . . .
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 84b6  ........

; ----------------------------------------------------------------------
; DATOS basura_por_ronda: (cartucho) Filas de basura al empezar cada ronda
;   (0-5): 0, 3, 6, 8, 10, 12 (y 14, 15, 16, 17 sin uso)
;   0x84be..0x84d2  (20 bytes)
DATA_basura_por_ronda:
	defb 000h,000h,003h,000h,006h,000h,008h,000h,00ah,000h,00ch,000h,00eh,000h,00fh,000h	; 84be  ................
	defb 010h,000h,011h,000h	; 84ce

; ----------------------------------------------------------------------
; DATOS espera_por_fase: (cartucho) Espera por fila de cada fase (0-9), en el
;   reloj que sube 9 por cuadro: 1000, 900, 800, 700, 600, 500, 400, 300, 200,
;   150 (de 111 a 17 cuadros por fila)
;   0x84d2..0x84e6  (20 bytes)
DATA_espera_por_fase:
	defb 0e8h,003h,084h,003h,020h,003h,0bch,002h,058h,002h,0f4h,001h,090h,001h,02ch,001h	; 84d2  .... ...X.....,.
	defb 0c8h,000h,096h,000h	; 84e2

; ----------------------------------------------------------------------
; DATOS lineas_por_fase: (cartucho) Lineas para pasar cada fase: 25 en las 10
;   0x84e6..0x84fa  (20 bytes)
DATA_lineas_por_fase:
	defb 019h,000h,019h,000h,019h,000h,019h,000h,019h,000h,019h,000h,019h,000h,019h,000h	; 84e6  ................
	defb 019h,000h,019h,000h	; 84f6

; ----------------------------------------------------------------------
; DATOS piezas_dibujos: (cartucho) Las piezas en rejillas de 4 x 4 (16 bytes,
;   1 = cuadro): O, I (2 giros), S (2), Z (2), L, J, T (4 cada una). 19
;   dibujos distintos
;   0x84fa..0x862a  (304 bytes)
DATA_piezas_dibujos:
	defb 000h,000h,000h,000h,000h,001h,001h,000h,000h,001h,001h,000h,000h,000h,000h,000h	; 84fa  ................
	defb 000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h	; 850a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,000h,000h,000h,000h	; 851a  ................
	defb 000h,000h,000h,000h,000h,000h,001h,001h,000h,001h,001h,000h,000h,000h,000h,000h	; 852a  ................
	defb 000h,000h,001h,000h,000h,000h,001h,001h,000h,000h,000h,001h,000h,000h,000h,000h	; 853a  ................
	defb 000h,000h,000h,000h,000h,001h,001h,000h,000h,000h,001h,001h,000h,000h,000h,000h	; 854a  ................
	defb 000h,000h,000h,001h,000h,000h,001h,001h,000h,000h,001h,000h,000h,000h,000h,000h	; 855a  ................
	defb 000h,000h,000h,000h,000h,000h,001h,000h,001h,001h,001h,000h,000h,000h,000h,000h	; 856a  ................
	defb 000h,000h,000h,000h,001h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h	; 857a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h,001h,000h,000h,000h	; 858a  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,001h,000h	; 859a  ................
	defb 000h,000h,000h,000h,001h,000h,000h,000h,001h,001h,001h,000h,000h,000h,000h,000h	; 85aa  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,001h,001h,000h,000h	; 85ba  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h,000h,000h,001h,000h	; 85ca  ................
	defb 000h,000h,000h,000h,000h,001h,001h,000h,000h,001h,000h,000h,000h,001h,000h,000h	; 85da  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,001h,000h,000h,001h,000h,000h	; 85ea  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,001h,001h,001h,000h,000h,000h,000h,000h	; 85fa  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,001h,001h,000h,000h,000h,001h,000h,000h	; 860a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h,000h,001h,000h,000h	; 861a  ................

; ----------------------------------------------------------------------
; DATOS piezas_tabla: Los 28 punteros a los dibujos: pieza * 4 + giro. Orden:
;   O, I, S, Z, L, J, T
;   0x862a..0x8662  (56 bytes)
DATA_piezas_tabla:
	defb 0fah,084h,0fah,084h,0fah,084h,0fah,084h,00ah,085h,01ah,085h,00ah,085h,01ah,085h	; 862a  ................
	defb 02ah,085h,03ah,085h,02ah,085h,03ah,085h,04ah,085h,05ah,085h,04ah,085h,05ah,085h	; 863a  *.:.*.:.J.Z.J.Z.
	defb 06ah,085h,07ah,085h,08ah,085h,09ah,085h,0aah,085h,0bah,085h,0cah,085h,0dah,085h	; 864a  j.z.............
	defb 0eah,085h,0fah,085h,00ah,086h,01ah,086h	; 865a  ........

; ----------------------------------------------------------------------
; DATOS guion_demo0: El guion de demostracion de la ronda 0 (500 bytes): "00"
;   ronda y fase, "N", y la partida grabada (cifras = pieza y giro; L, R, T,
;   D, +, S); acaba en X. La partida que se juegue en la ronda 0 lo reescribe
;   0x8662..0x8856  (500 bytes)
DATA_guion_demo0:
	defb 030h,030h,04eh,035h,030h,04ch,04ch,044h,034h,031h,054h,054h,054h,052h,052h,052h	; 8662  00N50LLD41TTTRRR
	defb 052h,044h,032h,030h,052h,044h,032h,033h,04ch,04ch,02bh,04ch,04ch,02bh,052h,052h	; 8672  RD20RD23LL+LL+RR
	defb 052h,052h,052h,052h,044h,030h,032h,02bh,02bh,02bh,04ch,04ch,044h,036h,031h,054h	; 8682  RRRRD02+++LLD61T
	defb 054h,054h,044h,036h,033h,054h,04ch,04ch,04ch,044h,036h,033h,054h,054h,054h,052h	; 8692  TTD63TLLLD63TTTR
	defb 052h,052h,052h,052h,044h,034h,033h,052h,044h,031h,033h,054h,04ch,04ch,04ch,04ch	; 86a2  RRRRD43RD13TLLLL
	defb 044h,030h,030h,04ch,044h,033h,030h,054h,052h,044h,033h,033h,052h,052h,052h,044h	; 86b2  D00LD30TRD33RRRD
	defb 032h,033h,04ch,04ch,04ch,04ch,044h,034h,033h,054h,052h,044h,033h,033h,054h,052h	; 86c2  23LLLLD43TRD33TR
	defb 052h,044h,032h,032h,054h,04ch,04ch,04ch,044h,035h,031h,052h,052h,052h,052h,052h	; 86d2  RD22TLLLD51RRRRR
	defb 02bh,044h,032h,031h,04ch,04ch,044h,035h,032h,054h,052h,044h,031h,032h,04ch,04ch	; 86e2  +D21LLD52TRD12LL
	defb 04ch,04ch,02bh,044h,030h,030h,052h,052h,052h,044h,035h,030h,052h,052h,052h,052h	; 86f2  LL+D00RRRD50RRRR
	defb 044h,034h,033h,054h,054h,054h,052h,044h,032h,030h,054h,052h,052h,044h,036h,030h	; 8702  D43TTTRD20TRRD60
	defb 04ch,04ch,04ch,044h,034h,031h,052h,052h,052h,052h,052h,044h,032h,030h,04ch,04ch	; 8712  LLLD41RRRRRD20LL
	defb 044h,034h,030h,054h,054h,054h,04ch,04ch,04ch,044h,030h,030h,052h,044h,031h,030h	; 8722  D40TTTLLLD00RD10
	defb 04ch,04ch,04ch,04ch,044h,031h,032h,052h,052h,052h,052h,052h,044h,035h,033h,054h	; 8732  LLLLD12RRRRRD53T
	defb 04ch,04ch,052h,044h,030h,033h,04ch,044h,036h,031h,054h,054h,054h,04ch,04ch,044h	; 8742  LLRD03LD61TTTLLD
	defb 032h,030h,054h,04ch,04ch,044h,030h,030h,052h,052h,04ch,044h,031h,031h,054h,04ch	; 8752  20TLLD00RRLD11TL
	defb 04ch,04ch,044h,030h,033h,052h,052h,052h,044h,033h,030h,054h,04ch,04ch,04ch,044h	; 8762  LLD03RRRD30TLLLD
	defb 034h,033h,052h,044h,036h,031h,054h,054h,054h,02bh,044h,034h,032h,052h,052h,052h	; 8772  43RD61TTT+D42RRR
	defb 044h,035h,032h,054h,054h,052h,052h,052h,044h,036h,032h,054h,054h,04ch,04ch,04ch	; 8782  D52TTRRRD62TTLLL
	defb 044h,033h,032h,052h,052h,044h,035h,032h,044h,033h,030h,054h,04ch,04ch,04ch,044h	; 8792  D32RRD52D30TLLLD
	defb 032h,033h,052h,052h,052h,044h,035h,030h,052h,044h,035h,030h,054h,054h,052h,052h	; 87a2  23RRRD50RD50TTRR
	defb 044h,031h,032h,054h,04ch,054h,04ch,04ch,04ch,044h,031h,030h,04ch,04ch,04ch,04ch	; 87b2  D12TLTLLLD10LLLL
	defb 044h,032h,030h,054h,052h,052h,052h,044h,036h,033h,054h,04ch,04ch,04ch,044h,036h	; 87c2  D20TRRRD63TLLLD6
	defb 031h,04ch,044h,031h,030h,052h,052h,052h,052h,052h,044h,031h,032h,052h,052h,052h	; 87d2  1LD10RRRRRD12RRR
	defb 04ch,04ch,04ch,04ch,04ch,04ch,044h,032h,030h,052h,052h,044h,036h,030h,054h,054h	; 87e2  LLLLLLD20RRD60TT
	defb 054h,052h,044h,034h,030h,054h,054h,04ch,044h,036h,032h,054h,054h,054h,052h,052h	; 87f2  TRD40TTLD62TTTRR
	defb 052h,044h,035h,031h,054h,044h,036h,030h,04ch,04ch,02bh,044h,032h,031h,052h,052h	; 8802  RD51TD60LL+D21RR
	defb 044h,036h,032h,052h,052h,044h,036h,033h,044h,032h,033h,052h,052h,052h,044h,036h	; 8812  D62RRD63D23RRRD6
	defb 031h,054h,054h,054h,04ch,04ch,04ch,044h,032h,032h,054h,04ch,04ch,04ch,044h,030h	; 8822  1TTTLLLD22TLLLD0
	defb 030h,044h,034h,030h,054h,054h,058h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8832  0D40TTX.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8842  ................
	defb 000h,000h,000h,000h	; 8852

; ----------------------------------------------------------------------
; DATOS guion_demo1: El guion de las rondas 1-5: "50" (ronda 5, fase 0), las
;   12 filas de basura en cifras, "N" y la partida; tambien lo reescribe la
;   ultima partida
;   0x8856..0x8a4a  (500 bytes)
DATA_guion_demo1:
	defb 035h,030h,031h,036h,037h,031h,030h,030h,030h,033h,037h,037h,037h,035h,031h,035h	; 8856  5016710003777515
	defb 032h,037h,031h,030h,030h,030h,033h,037h,031h,033h,031h,036h,030h,034h,030h,030h	; 8866  2710003713160400
	defb 037h,033h,032h,031h,037h,030h,032h,030h,030h,037h,030h,030h,037h,030h,035h,030h	; 8876  7321702007007050
	defb 035h,032h,035h,030h,030h,030h,030h,030h,030h,032h,030h,030h,035h,034h,031h,036h	; 8886  5250000002005416
	defb 030h,037h,030h,030h,030h,031h,030h,030h,030h,032h,030h,030h,037h,037h,030h,030h	; 8896  0700010002007700
	defb 030h,030h,030h,030h,030h,030h,033h,037h,034h,034h,031h,033h,030h,030h,030h,034h	; 88a6  0000003744130004
	defb 030h,030h,035h,030h,032h,036h,031h,030h,030h,030h,030h,037h,033h,030h,030h,037h	; 88b6  0050261000073007
	defb 030h,035h,035h,032h,030h,034h,030h,034h,030h,030h,04eh,032h,033h,054h,052h,044h	; 88c6  0552040400N23TRD
	defb 032h,030h,054h,04ch,04ch,044h,034h,032h,054h,054h,04ch,04ch,04ch,044h,031h,030h	; 88d6  20TLLD42TTLLLD10
	defb 052h,052h,052h,052h,052h,044h,031h,032h,052h,052h,052h,052h,044h,030h,032h,04ch	; 88e6  RRRRRD12RRRRD02L
	defb 04ch,04ch,04ch,044h,036h,031h,054h,054h,052h,044h,034h,030h,054h,052h,052h,052h	; 88f6  LLLD61TTRD40TRRR
	defb 044h,033h,033h,052h,052h,052h,044h,031h,031h,04ch,044h,030h,030h,04ch,04ch,04ch	; 8906  D33RRRD11LD00LLL
	defb 04ch,044h,031h,032h,054h,04ch,044h,031h,031h,054h,052h,052h,044h,031h,032h,052h	; 8916  LD12TLD11TRRD12R
	defb 052h,052h,044h,035h,033h,054h,04ch,044h,033h,033h,052h,052h,052h,044h,031h,030h	; 8926  RRD53TLD33RRRD10
	defb 052h,044h,031h,033h,054h,04ch,04ch,04ch,04ch,044h,031h,032h,04ch,04ch,04ch,044h	; 8936  RD13TLLLLD12LLLD
	defb 030h,030h,052h,052h,044h,033h,030h,054h,052h,052h,052h,044h,031h,032h,04ch,044h	; 8946  00RRD30TRRRD12LD
	defb 033h,032h,054h,04ch,044h,034h,030h,054h,054h,04ch,044h,035h,031h,054h,052h,052h	; 8956  32TLD40TTLD51TRR
	defb 052h,044h,035h,031h,054h,054h,054h,054h,054h,052h,02bh,052h,052h,052h,044h,036h	; 8966  RD51TTTTTR+RRRD6
	defb 030h,054h,044h,032h,033h,054h,04ch,04ch,04ch,04ch,044h,031h,033h,054h,04ch,04ch	; 8976  0TD23TLLLLD13TLL
	defb 04ch,04ch,044h,036h,033h,054h,054h,04ch,04ch,044h,031h,030h,052h,052h,052h,052h	; 8986  LLD63TTLLD10RRRR
	defb 02bh,052h,04ch,04ch,052h,052h,044h,035h,032h,054h,054h,054h,052h,052h,052h,052h	; 8996  +RLLRRD52TTTRRRR
	defb 044h,031h,030h,04ch,04ch,02bh,052h,052h,052h,052h,02bh,052h,044h,034h,030h,054h	; 89a6  D10LL+RRRR+RD40T
	defb 04ch,04ch,04ch,044h,030h,032h,052h,044h,031h,031h,054h,052h,052h,044h,033h,030h	; 89b6  LLLD02RD11TRRD30
	defb 04ch,04ch,044h,035h,031h,052h,044h,033h,032h,04ch,04ch,04ch,044h,034h,032h,04ch	; 89c6  LLD51RD32LLLD42L
	defb 04ch,04ch,044h,031h,032h,04ch,04ch,02bh,04ch,04ch,044h,030h,032h,04ch,04ch,04ch	; 89d6  LLD12LL+LLD02LLL
	defb 044h,036h,032h,044h,035h,030h,054h,02bh,04ch,04ch,044h,033h,030h,054h,052h,052h	; 89e6  D62D50T+LLD30TRR
	defb 052h,044h,030h,031h,052h,052h,052h,044h,036h,032h,054h,054h,04ch,044h,035h,033h	; 89f6  RD01RRRD62TTLD53
	defb 054h,054h,054h,052h,052h,052h,052h,044h,033h,033h,044h,030h,030h,044h,031h,033h	; 8a06  TTTRRRRD33D00D13
	defb 054h,04ch,052h,052h,052h,044h,034h,033h,054h,054h,054h,044h,036h,031h,054h,052h	; 8a16  TLRRRD43TTTD61TR
	defb 04ch,052h,052h,052h,052h,052h,044h,032h,031h,04ch,04ch,04ch,04ch,04ch,044h,034h	; 8a26  LRRRRRD21LLLLLD4
	defb 033h,054h,044h,032h,033h,054h,04ch,044h,058h,000h,000h,000h,000h,000h,000h,000h	; 8a36  3TD23TLDX.......
	defb 000h,000h,000h,000h	; 8a46

; ----------------------------------------------------------------------
; DATOS demo_str: "demo .str" y un 0: el nombre del fichero del que salieron
;   los guiones (en la version de desarrollo se leerian de disco)
;   0x8a4a..0x8a54  (10 bytes)
DATA_demo_str:
	defb 064h,065h,06dh,06fh,020h,02eh,073h,074h,072h,000h	; 8a4a  demo .str.

; ======================================================================
; CODIGO 0x8a54..0x911e  (1738 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== main: presentacion, demostracion y records en bucle; eleccion de ronda y fase; la partida =====
; ----------------------------------------------------------------------
main:		; (cartucho) El programa en C: presentacion -> demostracion -> records hasta que se pulsa algo; luego elegir ronda y fase y jugar fase tras fase (25 lineas cada una) con 3 vidas
	ld hl,00001h		;8a54   ; ensenar la siguiente: si
	ld (09fc2h),hl		;8a57   ; 0x9FC2 ensenar la siguiente
	ld hl,00000h		;8a5a   ; ronda 0
	ld (09fb4h),hl		;8a5d   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	ld hl,00001h		;8a60   ; primera vez
	ld (09f9eh),hl		;8a63   ; 0x9F9E primera vez
	call L_A114		;8a66   ; (una funcion vacia)
L_8A69:
	ld hl,00000h		;8a69   ; estado 0: la presentacion
	ld (09fc4h),hl		;8a6c   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld hl,(09fb4h)		;8a6f   ; el guion de demostracion: el de la ronda (0 o 1)
	ld de,00002h		;8a72
	call c_cmp		;8a75   ; c_cmp: Compara HL con DE con signo
	jp nc,L_8A82		;8a78
	ld hl,(09fb4h)		;8a7b   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	ex de,hl			;8a7e
	jp L_8A89		;8a7f
L_8A82:
	ld hl,00002h		;8a82   ; o uno al azar
	call rand_suelto		;8a85   ; rand: rand(HL) del juego
	ex de,hl			;8a88
L_8A89:
	ld hl,(09fc4h)		;8a89   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld a,l			;8a8c   ; HL = 0?
	or h			;8a8d
	jp nz,L_8ACF		;8a8e
	push de			;8a91
	call L_A115		;8a92   ; la presentacion (A115): 1 si se pulsa algo
	ld (09fc4h),hl		;8a95   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
	pop de			;8a98
	ld hl,(09fc4h)		;8a99   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld a,l			;8a9c   ; HL = 0?
	or h			;8a9d
	jp nz,L_8A89		;8a9e
	push de			;8aa1
	ex de,hl			;8aa2
	ld de,001f4h		;8aa3   ; la demostracion: el guion 8662 + 500 * n
	call c_mul		;8aa6   ; c_mul: Multiplicacion
	ld de,08662h		;8aa9
	add hl,de			;8aac
	call demostracion		;8aad   ; la demostracion (9B72): 1 si se pulsa algo
	ld (09fc4h),hl		;8ab0   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
	pop de			;8ab3
	ld hl,(09fc4h)		;8ab4   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld a,l			;8ab7   ; HL = 0?
	or h			;8ab8
	jp nz,L_8A89		;8ab9
	ld de,00000h		;8abc
	ld hl,00000h		;8abf
	call records		;8ac2   ; la tabla de records (sin nombre nuevo)
	ld hl,00002h		;8ac5   ; y otro guion al azar
	call rand_suelto		;8ac8   ; rand: rand(HL) del juego
	ex de,hl			;8acb
	jp L_8A89		;8acc
L_8ACF:
	call L_7409		;8acf   ; la pantalla de eleccion: ronda * 10 + fase
	ld (09fbah),hl		;8ad2   ; 0x9FBA lo elegido
	ld de,0000ah		;8ad5   ; ronda = lo elegido / 10
	call c_div		;8ad8   ; c_div: Division con signo
	ld (09fb4h),hl		;8adb   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	ld hl,(09fbah)		;8ade   ; 0x9FBA lo elegido
	ld de,0000ah		;8ae1   ; fase = lo elegido % 10
	call c_div		;8ae4   ; c_div: Division con signo
	ex de,hl			;8ae7
	ld (09fb8h),hl		;8ae8   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	ld hl,00003h		;8aeb   ; 3 vidas
	ld (09f98h),hl		;8aee   ; 0x9F98 vidas
	ld hl,00001h		;8af1   ; fase nueva
	ld (09fbch),hl		;8af4   ; 0x9FBC fase nueva
L_8AF7:
	ld hl,(09fb4h)		;8af7   ; el guion que se graba: el de la ronda 0 o el del 1 (los 1-5 comparten)
	ld de,00002h		;8afa
	call c_cmp		;8afd   ; c_cmp: Compara HL con DE con signo
	jp c,L_8B09		;8b00
	ld hl,00001h		;8b03
	jp L_8B0C		;8b06
L_8B09:
	ld hl,(09fb4h)		;8b09   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
L_8B0C:
	ld (09f9ch),hl		;8b0c   ; 0x9F9C guion de demostracion (0 o 1)
	ld hl,00001h		;8b0f   ; estado 1: jugando
	ld (09fc4h),hl		;8b12   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld hl,(09fb4h)		;8b15   ; filas de basura de la fase: 84BE[ronda]
	add hl,hl			;8b18
	ld de,084beh		;8b19
	add hl,de			;8b1c
	ld a,(hl)			;8b1d   ; HL = la palabra de (HL)
	inc hl			;8b1e
	ld h,(hl)			;8b1f
	ld l,a			;8b20
	ld (09fb6h),hl		;8b21   ; 0x9FB6 filas de basura (84BE)
	ld hl,(09fb8h)		;8b24   ; espera por fila: 84D2[fase]
	add hl,hl			;8b27
	ld de,084d2h		;8b28
	add hl,de			;8b2b
	ld a,(hl)			;8b2c   ; HL = la palabra de (HL)
	inc hl			;8b2d
	ld h,(hl)			;8b2e
	ld l,a			;8b2f
	ld (09fb2h),hl		;8b30   ; 0x9FB2 espera por fila (84D2)
	ld hl,(09fb8h)		;8b33   ; lineas a hacer: 84E6[fase] (25 siempre)
	add hl,hl			;8b36
	ld de,084e6h		;8b37
	add hl,de			;8b3a
	ld a,(hl)			;8b3b   ; HL = la palabra de (HL)
	inc hl			;8b3c
	ld h,(hl)			;8b3d
	ld l,a			;8b3e
	ld (09faeh),hl		;8b3f   ; 0x9FAE lineas de la fase (25)
	ld hl,00000h		;8b42
	ld (09fb0h),hl		;8b45   ; 0x9FB0 lineas hechas
	ld hl,00000h		;8b48
	ld (09f9ah),hl		;8b4b   ; 0x9F9A espera de la repeticion de tecla
	ld hl,00000h		;8b4e
	ld (09fa0h),hl		;8b51   ; 0x9FA0 filas de caida libre (puntos de D)
	ld bc,00000h		;8b54   ; las 4 cuentas de jugadas (1, 2, 3 y 4 lineas) a 0
L_8B57:
	ld l,c			;8b57   ; HL = BC
	ld h,b			;8b58
	ld de,00004h		;8b59
	call c_cmp		;8b5c   ; c_cmp: Compara HL con DE con signo
	jp nc,L_8B73		;8b5f
	ld l,c			;8b62   ; HL = BC
	ld h,b			;8b63
	add hl,hl			;8b64
	ld de,09f90h		;8b65   ; 0x9F90 jugadas de 1 linea
	add hl,de			;8b68
	ld de,00000h		;8b69
	ld (hl),e			;8b6c
	inc hl			;8b6d
	ld (hl),d			;8b6e
	inc bc			;8b6f
	jp L_8B57		;8b70
L_8B73:
	ld hl,00007h		;8b73   ; la primera pieza siguiente: rand(7)
	call rand_suelto		;8b76   ; rand: rand(HL) del juego
	ld (09fa2h),hl		;8b79   ; 0x9FA2 pieza siguiente
	ld hl,00004h		;8b7c   ; con un giro al azar: rand(4)
	call rand_suelto		;8b7f   ; rand: rand(HL) del juego
	ld (09fa4h),hl		;8b82   ; 0x9FA4 giro de la siguiente
	ld hl,(09fb8h)		;8b85   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	call pantalla_partida		;8b88   ; la pantalla de la partida y la fase
	ld hl,(09faeh)		;8b8b   ; 0x9FAE lineas de la fase (25)
	ex de,hl			;8b8e
	ld hl,(09fb0h)		;8b8f   ; 0x9FB0 lineas hechas
	call marcador_lineas		;8b92   ; lineas que faltan
	ld hl,(09fb8h)		;8b95   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	ex de,hl			;8b98
	ld hl,(09fb4h)		;8b99   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;8b9c   ; ronda y fase
	ld hl,(09f98h)		;8b9f   ; 0x9F98 vidas
	call marcador_vidas		;8ba2   ; vidas
	ld hl,(09fbch)		;8ba5   ; 0x9FBC fase nueva
	ex de,hl			;8ba8
	ld hl,(09fb6h)		;8ba9   ; 0x9FB6 filas de basura (84BE)
	call pozo_nuevo		;8bac   ; el pozo vacio y, si la fase es nueva, las filas de basura
	ld bc,09dd8h		;8baf
	ld de,00017h		;8bb2
	ld hl,00004h		;8bb5
	call repinta		;8bb8   ; el marco del pozo
	ld hl,(09fb8h)		;8bbb   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	ex de,hl			;8bbe
	ld hl,(09fb4h)		;8bbf   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	call guion_empieza		;8bc2   ; empieza a grabar el guion: ronda, fase y basura
L_8BC5:
	ld hl,(09fa4h)		;8bc5   ; pieza nueva: la siguiente pasa a ser la de ahora
	ld c,l			;8bc8   ; BC = HL
	ld b,h			;8bc9
	ld hl,(09fa2h)		;8bca   ; 0x9FA2 pieza siguiente
	ex de,hl			;8bcd
	ld hl,00000h		;8bce
	call pinta_siguiente		;8bd1   ; pinta_siguiente: Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (99C
	ld hl,(09fa2h)		;8bd4   ; 0x9FA2 pieza siguiente
	ld (09fa6h),hl		;8bd7   ; 0x9FA6 pieza
	ld hl,(09fa4h)		;8bda   ; 0x9FA4 giro de la siguiente
	ld (09fa8h),hl		;8bdd   ; 0x9FA8 giro
	ld hl,(09fb4h)		;8be0   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	push hl			;8be3
	ld bc,0000ah		;8be4   ; el numero de la pieza (y su giro) al guion
	ld de,09fc6h		;8be7
	ld hl,(09fa6h)		;8bea   ; 0x9FA6 pieza
	call itoa		;8bed   ; itoa: Escribe el numero HL en la cadena DE (en base BC, con A040) y la devuelve
	pop de			;8bf0   ; quita de la pila el argumento que se le paso
	ld bc,00002h		;8bf1
	call guion_anade		;8bf4   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	ld a,l			;8bf7   ; HL = 0?
	or h			;8bf8
	jp z,L_8C1D		;8bf9
	ld bc,0000ah		;8bfc
	ld de,09fc6h		;8bff
	ld hl,(09fa8h)		;8c02   ; 0x9FA8 giro
	call itoa		;8c05   ; itoa: Escribe el numero HL en la cadena DE (en base BC, con A040) y la devuelve
	push hl			;8c08
	ld hl,(09f9ch)		;8c09   ; 0x9F9C guion de demostracion (0 o 1)
	ld de,001f4h		;8c0c
	call c_mul		;8c0f   ; c_mul: Multiplicacion
	ld de,08662h		;8c12
	add hl,de			;8c15
	pop de			;8c16
	call c_strcat		;8c17   ; c_strcat: strcat(HL, DE)
	jp L_8C2A		;8c1a
L_8C1D:
	ld bc,00001h		;8c1d
	ld hl,(09fb4h)		;8c20   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	ex de,hl			;8c23
	ld hl,09120h		;8c24
	call guion_anade		;8c27   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
L_8C2A:
	ld hl,00003h		;8c2a   ; X = 3, Y = 4: arriba en el centro
	ld (09fach),hl		;8c2d   ; 0x9FAC X de la pieza
	ld hl,00004h		;8c30
	ld (09faah),hl		;8c33   ; 0x9FAA Y de la pieza
	ld hl,00007h		;8c36   ; la siguiente: rand(7) con giro rand(4)
	call rand_suelto		;8c39   ; rand: rand(HL) del juego
	ld (09fa2h),hl		;8c3c   ; 0x9FA2 pieza siguiente
	ld hl,00004h		;8c3f
	call rand_suelto		;8c42   ; rand: rand(HL) del juego
	ld (09fa4h),hl		;8c45   ; 0x9FA4 giro de la siguiente
	ld hl,(09fa6h)		;8c48   ; pinta la pieza (color pieza + 1)
	inc hl			;8c4b
	push hl			;8c4c
	ld hl,(09fa8h)		;8c4d   ; 0x9FA8 giro
	ex de,hl			;8c50
	ld hl,(09fa6h)		;8c51   ; 0x9FA6 pieza
	add hl,hl			;8c54   ; pieza * 4
	add hl,hl			;8c55
	add hl,de			;8c56   ; + giro: una de las 28 entradas
	add hl,hl			;8c57   ; palabras
	ld de,0862ah		;8c58   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;8c5b
	ld c,(hl)			;8c5c   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;8c5d
	ld b,(hl)			;8c5e
	ld hl,(09faah)		;8c5f   ; 0x9FAA Y de la pieza
	ex de,hl			;8c62
	ld hl,(09fach)		;8c63   ; 0x9FAC X de la pieza
	call pinta_pieza		;8c66   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;8c69   ; quita de la pila el argumento que se le paso
	ld hl,(09faah)		;8c6a   ; (cartucho) cabe?
	push hl			;8c6d
	ld hl,(09fach)		;8c6e   ; 0x9FAC X de la pieza
	ld c,l			;8c71   ; BC = HL
	ld b,h			;8c72
	ld hl,(09fa8h)		;8c73   ; 0x9FA8 giro
	ex de,hl			;8c76
	ld hl,(09fa6h)		;8c77   ; 0x9FA6 pieza
	add hl,hl			;8c7a   ; pieza * 4
	add hl,hl			;8c7b
	add hl,de			;8c7c   ; + giro: una de las 28 entradas
	add hl,hl			;8c7d   ; palabras
	ld de,0862ah		;8c7e   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;8c81
	ld e,(hl)			;8c82   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;8c83
	ld d,(hl)			;8c84
	ld hl,(09fa6h)		;8c85   ; 0x9FA6 pieza
	call cabe		;8c88   ; (cartucho) cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;8c8b   ; quita de la pila el argumento que se le paso
	ld a,l			;8c8c   ; HL = 0?
	or h			;8c8d
	jp nz,L_8C97		;8c8e
	ld hl,00001h		;8c91
	jp L_8C9A		;8c94
L_8C97:
	ld hl,00000h		;8c97   ; (cartucho) no cabe: la pieza posada en la salida = fin de la fase
L_8C9A:
	ld (09fc0h),hl		;8c9a   ; 0x9FC0 pieza posada
	ld a,l			;8c9d   ; HL = 0?
	or h			;8c9e
	jp z,L_8D4E		;8c9f
	ld hl,0000ah		;8ca2   ; (cartucho) no cabe: parpadea (borrar, color 7, borrar, color) y se acaba
	call espera		;8ca5   ; espera: Espera ocupada
	ld hl,00001h		;8ca8
	push hl			;8cab
	ld hl,(09fa8h)		;8cac   ; 0x9FA8 giro
	ex de,hl			;8caf
	ld hl,(09fa6h)		;8cb0   ; 0x9FA6 pieza
	add hl,hl			;8cb3   ; pieza * 4
	add hl,hl			;8cb4
	add hl,de			;8cb5   ; + giro: una de las 28 entradas
	add hl,hl			;8cb6   ; palabras
	ld de,0862ah		;8cb7   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;8cba
	ld c,(hl)			;8cbb   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;8cbc
	ld b,(hl)			;8cbd
	ld hl,(09faah)		;8cbe   ; 0x9FAA Y de la pieza
	ex de,hl			;8cc1
	ld hl,(09fach)		;8cc2   ; 0x9FAC X de la pieza
	call pinta_pieza		;8cc5   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;8cc8   ; quita de la pila el argumento que se le paso
	ld hl,0000ah		;8cc9
	call espera		;8ccc   ; espera: Espera ocupada
	ld hl,00007h		;8ccf
	push hl			;8cd2
	ld hl,(09fa8h)		;8cd3   ; 0x9FA8 giro
	ex de,hl			;8cd6
	ld hl,(09fa6h)		;8cd7   ; 0x9FA6 pieza
	add hl,hl			;8cda   ; pieza * 4
	add hl,hl			;8cdb
	add hl,de			;8cdc   ; + giro: una de las 28 entradas
	add hl,hl			;8cdd   ; palabras
	ld de,0862ah		;8cde   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;8ce1
	ld c,(hl)			;8ce2   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;8ce3
	ld b,(hl)			;8ce4
	ld hl,(09faah)		;8ce5   ; 0x9FAA Y de la pieza
	ex de,hl			;8ce8
	ld hl,(09fach)		;8ce9   ; 0x9FAC X de la pieza
	call pinta_pieza		;8cec   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;8cef   ; quita de la pila el argumento que se le paso
	ld hl,0000ah		;8cf0
	call espera		;8cf3   ; espera: Espera ocupada
	ld hl,00001h		;8cf6
	push hl			;8cf9
	ld hl,(09fa8h)		;8cfa   ; 0x9FA8 giro
	ex de,hl			;8cfd
	ld hl,(09fa6h)		;8cfe   ; 0x9FA6 pieza
	add hl,hl			;8d01   ; pieza * 4
	add hl,hl			;8d02
	add hl,de			;8d03   ; + giro: una de las 28 entradas
	add hl,hl			;8d04   ; palabras
	ld de,0862ah		;8d05   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;8d08
	ld c,(hl)			;8d09   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;8d0a
	ld b,(hl)			;8d0b
	ld hl,(09faah)		;8d0c   ; 0x9FAA Y de la pieza
	ex de,hl			;8d0f
	ld hl,(09fach)		;8d10   ; 0x9FAC X de la pieza
	call pinta_pieza		;8d13   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;8d16   ; quita de la pila el argumento que se le paso
	ld hl,0000ah		;8d17
	call espera		;8d1a   ; espera: Espera ocupada
	ld hl,(09fa6h)		;8d1d   ; 0x9FA6 pieza
	inc hl			;8d20
	push hl			;8d21
	ld hl,(09fa8h)		;8d22   ; 0x9FA8 giro
	ex de,hl			;8d25
	ld hl,(09fa6h)		;8d26   ; 0x9FA6 pieza
	add hl,hl			;8d29   ; pieza * 4
	add hl,hl			;8d2a
	add hl,de			;8d2b   ; + giro: una de las 28 entradas
	add hl,hl			;8d2c   ; palabras
	ld de,0862ah		;8d2d   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;8d30
	ld c,(hl)			;8d31   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;8d32
	ld b,(hl)			;8d33
	ld hl,(09faah)		;8d34   ; 0x9FAA Y de la pieza
	ex de,hl			;8d37
	ld hl,(09fach)		;8d38   ; 0x9FAC X de la pieza
	call pinta_pieza		;8d3b   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;8d3e   ; quita de la pila el argumento que se le paso
	ld hl,0000ah		;8d3f
	call espera		;8d42   ; espera: Espera ocupada
	ld hl,00002h		;8d45   ; estado 2
	ld (09fc4h),hl		;8d48   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
	jp L_8D5D		;8d4b
L_8D4E:
	ld hl,(09fa4h)		;8d4e   ; ensena (o no) la siguiente
	ld c,l			;8d51   ; BC = HL
	ld b,h			;8d52
	ld hl,(09fa2h)		;8d53   ; 0x9FA2 pieza siguiente
	ex de,hl			;8d56
	ld hl,(09fc2h)		;8d57   ; 0x9FC2 ensenar la siguiente
	call pinta_siguiente		;8d5a   ; pinta_siguiente: Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (99C
L_8D5D:
	ld hl,(09fc0h)		;8d5d   ; el bucle de una pieza: hasta que se posa
	ld a,l			;8d60   ; HL = 0?
	or h			;8d61
	jp nz,L_8F47		;8d62
	ld hl,(09f9eh)		;8d65   ; la primera vez no se espera
	ld a,l			;8d68   ; HL = 0?
	or h			;8d69
	jp z,L_8D79		;8d6a
	ld hl,00fa0h		;8d6d
	ld hl,00000h		;8d70
	ld (09f9eh),hl		;8d73   ; 0x9F9E primera vez
	jp L_8D7C		;8d76
L_8D79:
	ld hl,(09fb2h)		;8d79   ; 0x9FB2 espera por fila (84D2)
L_8D7C:
	ld hl,00000h		;8d7c   ; el reloj a 0: la fila se espera hasta 9FB2
	ld (0b99ch),hl		;8d7f   ; 0xB99C reloj (+9 por cuadro)
L_8D82:
	ld hl,(09fb2h)		;8d82   ; mientras no pase la espera de la fila
	ex de,hl			;8d85
	ld hl,(0b99ch)		;8d86   ; 0xB99C reloj (+9 por cuadro)
	call c_cmp		;8d89   ; c_cmp: Compara HL con DE con signo
	jp nc,L_8F14		;8d8c
	ld hl,(09fc0h)		;8d8f   ; 0x9FC0 pieza posada
	ld a,l			;8d92   ; HL = 0?
	or h			;8d93
	jp nz,L_8F14		;8d94
	ld hl,(09f9ah)		;8d97   ; la espera de la repeticion de tecla
	ld a,l			;8d9a   ; HL = 0?
	or h			;8d9b
	jp z,L_8DA6		;8d9c
	ld hl,(09f9ah)		;8d9f   ; 0x9F9A espera de la repeticion de tecla
	dec hl			;8da2
	ld (09f9ah),hl		;8da3   ; 0x9F9A espera de la repeticion de tecla
L_8DA6:
	call direccion_nueva		;8da6   ; la tecla nueva (0 si es la misma que antes)
	ld (09fbeh),hl		;8da9   ; 0x9FBE tecla
	ld a,l			;8dac   ; HL = 1?
	dec a			;8dad
	or h			;8dae
	jp z,L_8DD8		;8daf
	ld a,l			;8db2   ; HL = 2?
	sub 002h		;8db3
	or h			;8db5
	jp z,L_8E0B		;8db6
	ld a,l			;8db9   ; HL = 3?
	sub 003h		;8dba
	or h			;8dbc
	jp z,L_8E43		;8dbd
	ld a,l			;8dc0   ; HL = 4?
	sub 004h		;8dc1
	or h			;8dc3
	jp z,L_8E7B		;8dc4
	ld a,l			;8dc7   ; HL = 5?
	sub 005h		;8dc8
	or h			;8dca
	jp z,L_8EBE		;8dcb
	ld a,l			;8dce   ; HL = 6?
	sub 006h		;8dcf
	or h			;8dd1
	jp z,L_8EEF		;8dd2
	jp L_8D82		;8dd5
L_8DD8:
	ld hl,(09f9ah)		;8dd8   ; 1 (arriba): girar
	ld a,l			;8ddb   ; HL = 0?
	or h			;8ddc
	jp nz,L_8D82		;8ddd
	ld hl,(09fb4h)		;8de0   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	push hl			;8de3
	ld hl,(09faah)		;8de4   ; 0x9FAA Y de la pieza
	push hl			;8de7
	ld hl,(09fach)		;8de8   ; 0x9FAC X de la pieza
	ld c,l			;8deb   ; BC = HL
	ld b,h			;8dec
	ld hl,(09fa8h)		;8ded   ; 0x9FA8 giro
	ex de,hl			;8df0
	ld hl,(09fa6h)		;8df1   ; 0x9FA6 pieza
	call girar		;8df4   ; (cartucho) girar: Gira la pieza HL (giro DE + 1, de 3 a 0) si cabe en X BC, Y arg
	pop bc			;8df7   ; quita de la pila el argumento que se le paso
	pop bc			;8df8
	ld (09fa8h),hl		;8df9   ; 0x9FA8 giro
	ld hl,(09fb2h)		;8dfc   ; repeticion = espera / 50
	ld de,00032h		;8dff
	call c_div		;8e02   ; c_div: Division con signo
	ld (09f9ah),hl		;8e05   ; 0x9F9A espera de la repeticion de tecla
	jp L_8D82		;8e08
L_8E0B:
	ld hl,(09f9ah)		;8e0b   ; 2 (izquierda): mover -1
	ld a,l			;8e0e   ; HL = 0?
	or h			;8e0f
	jp nz,L_8D82		;8e10
	ld hl,(09fb4h)		;8e13   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	push hl			;8e16
	ld hl,0ffffh		;8e17   ; 0xFFFF variable de pagina0_pon
	push hl			;8e1a
	ld hl,(09faah)		;8e1b   ; 0x9FAA Y de la pieza
	push hl			;8e1e
	ld hl,(09fach)		;8e1f   ; 0x9FAC X de la pieza
	ld c,l			;8e22   ; BC = HL
	ld b,h			;8e23
	ld hl,(09fa8h)		;8e24   ; 0x9FA8 giro
	ex de,hl			;8e27
	ld hl,(09fa6h)		;8e28   ; 0x9FA6 pieza
	call mover		;8e2b   ; (cartucho) mover: Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe
	pop bc			;8e2e   ; quita de la pila el argumento que se le paso
	pop bc			;8e2f
	pop bc			;8e30
	ld (09fach),hl		;8e31   ; 0x9FAC X de la pieza
	ld hl,(09fb2h)		;8e34   ; 0x9FB2 espera por fila (84D2)
	ld de,00032h		;8e37
	call c_div		;8e3a   ; c_div: Division con signo
	ld (09f9ah),hl		;8e3d   ; 0x9F9A espera de la repeticion de tecla
	jp L_8D82		;8e40
L_8E43:
	ld hl,(09f9ah)		;8e43   ; 3 (derecha): mover +1
	ld a,l			;8e46   ; HL = 0?
	or h			;8e47
	jp nz,L_8D82		;8e48
	ld hl,(09fb4h)		;8e4b   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	push hl			;8e4e
	ld hl,00001h		;8e4f
	push hl			;8e52
	ld hl,(09faah)		;8e53   ; 0x9FAA Y de la pieza
	push hl			;8e56
	ld hl,(09fach)		;8e57   ; 0x9FAC X de la pieza
	ld c,l			;8e5a   ; BC = HL
	ld b,h			;8e5b
	ld hl,(09fa8h)		;8e5c   ; 0x9FA8 giro
	ex de,hl			;8e5f
	ld hl,(09fa6h)		;8e60   ; 0x9FA6 pieza
	call mover		;8e63   ; (cartucho) mover: Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe
	pop bc			;8e66   ; quita de la pila el argumento que se le paso
	pop bc			;8e67
	pop bc			;8e68
	ld (09fach),hl		;8e69   ; 0x9FAC X de la pieza
	ld hl,(09fb2h)		;8e6c   ; 0x9FB2 espera por fila (84D2)
	ld de,00032h		;8e6f
	call c_div		;8e72   ; c_div: Division con signo
	ld (09f9ah),hl		;8e75   ; 0x9F9A espera de la repeticion de tecla
	jp L_8D82		;8e78
L_8E7B:
	ld hl,(09faah)		;8e7b   ; 4 (espacio): dejar caer hasta abajo
	push hl			;8e7e
	ld hl,(09fach)		;8e7f   ; 0x9FAC X de la pieza
	ld c,l			;8e82   ; BC = HL
	ld b,h			;8e83
	ld hl,(09fa8h)		;8e84   ; 0x9FA8 giro
	ex de,hl			;8e87
	ld hl,(09fa6h)		;8e88   ; 0x9FA6 pieza
	call dejar_caer		;8e8b   ; dejar_caer: Busca cuantas filas puede bajar la pieza (9426 fila a fila), sonido 3, la borra,
	pop bc			;8e8e   ; quita de la pila el argumento que se le paso
	ex de,hl			;8e8f   ; las filas de caida, a Y y a los puntos
	ld hl,(09faah)		;8e90   ; 0x9FAA Y de la pieza
	add hl,de			;8e93
	ld (09faah),hl		;8e94   ; 0x9FAA Y de la pieza
	ld hl,(09fa0h)		;8e97   ; 0x9FA0 filas de caida libre (puntos de D)
	add hl,de			;8e9a
	ld (09fa0h),hl		;8e9b   ; 0x9FA0 filas de caida libre (puntos de D)
	ld bc,00001h		;8e9e   ; "D" al guion
	ld hl,(09fb4h)		;8ea1   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	ex de,hl			;8ea4
	ld hl,0911eh		;8ea5
	call guion_anade		;8ea8   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	ld hl,00001h		;8eab   ; posada
	ld (09fc0h),hl		;8eae   ; 0x9FC0 pieza posada
L_8EB1:
	call direccion_nueva		;8eb1   ; espera a que se suelte
	ld a,l			;8eb4   ; HL = 4?
	sub 004h		;8eb5
	or h			;8eb7
	jp z,L_8EB1		;8eb8
	jp L_8D82		;8ebb
L_8EBE:
	ld hl,(09fc2h)		;8ebe   ; 5 (abajo): ensenar u ocultar la siguiente
	ld a,l			;8ec1   ; HL = 1?
	dec a			;8ec2
	or h			;8ec3
	jp nz,L_8ECD		;8ec4
	ld hl,00000h		;8ec7
	jp L_8ED0		;8eca
L_8ECD:
	ld hl,00001h		;8ecd
L_8ED0:
	ld (09fc2h),hl		;8ed0   ; 0x9FC2 ensenar la siguiente
	ld hl,(09fa4h)		;8ed3   ; 0x9FA4 giro de la siguiente
	ld c,l			;8ed6   ; BC = HL
	ld b,h			;8ed7
	ld hl,(09fa2h)		;8ed8   ; 0x9FA2 pieza siguiente
	ex de,hl			;8edb
	ld hl,(09fc2h)		;8edc   ; 0x9FC2 ensenar la siguiente
	call pinta_siguiente		;8edf   ; pinta_siguiente: Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (99C
L_8EE2:
	call direccion_nueva		;8ee2   ; direccion_nueva: La direccion pulsada (AB18 la de antes)
	ld a,l			;8ee5   ; HL = 5?
	sub 005h		;8ee6
	or h			;8ee8
	jp z,L_8EE2		;8ee9
	jp L_8D82		;8eec
L_8EEF:
	call pausa		;8eef   ; 6 (ESC): la pausa (6237) hasta que se suelte y se pulse algo
L_8EF2:
	call direccion_nueva		;8ef2   ; direccion_nueva: La direccion pulsada (AB18 la de antes)
	ld (09fbeh),hl		;8ef5   ; 0x9FBE tecla
	ld a,l			;8ef8   ; HL = 0?
	or h			;8ef9
	jp nz,L_8EF2		;8efa
L_8EFD:
	call direccion_nueva		;8efd   ; direccion_nueva: La direccion pulsada (AB18 la de antes)
	ld (09fbeh),hl		;8f00   ; 0x9FBE tecla
	ld a,l			;8f03   ; HL = 0?
	or h			;8f04
	jp z,L_8EFD		;8f05
	ld hl,00000h		;8f08
	ld (0b99ch),hl		;8f0b   ; 0xB99C reloj (+9 por cuadro)
	call pausa_fin		;8f0e   ; y sigue (6274)
	jp L_8D82		;8f11
L_8F14:
	ld hl,(09fc0h)		;8f14   ; paso la espera: una fila abajo (92A4: 1 si ya no puede, posada)
	ld a,l			;8f17   ; HL = 0?
	or h			;8f18
	jp nz,L_8D5D		;8f19
	ld hl,(09fb4h)		;8f1c   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	push hl			;8f1f
	ld hl,(09faah)		;8f20   ; 0x9FAA Y de la pieza
	push hl			;8f23
	ld hl,(09fach)		;8f24   ; 0x9FAC X de la pieza
	ld c,l			;8f27   ; BC = HL
	ld b,h			;8f28
	ld hl,(09fa8h)		;8f29   ; 0x9FA8 giro
	ex de,hl			;8f2c
	ld hl,(09fa6h)		;8f2d   ; 0x9FA6 pieza
	call bajar		;8f30   ; (cartucho) bajar: Baja la pieza una fila si cabe ("+" al guion) y vuelve 0
	pop bc			;8f33   ; quita de la pila el argumento que se le paso
	pop bc			;8f34
	ld (09fc0h),hl		;8f35   ; 0x9FC0 pieza posada
	ld a,l			;8f38   ; HL = 0?
	or h			;8f39
	jp nz,L_8D5D		;8f3a
	ld hl,(09faah)		;8f3d   ; Y + 1
	inc hl			;8f40
	ld (09faah),hl		;8f41   ; 0x9FAA Y de la pieza
	jp L_8D5D		;8f44
L_8F47:
	call lineas		;8f47   ; posada: las lineas completas (95C4)
	ld c,l			;8f4a   ; BC = HL
	ld b,h			;8f4b
	ld a,c			;8f4c   ; BC = 0?
	or b			;8f4d
	jp z,L_8F6F		;8f4e
	ld l,c			;8f51   ; cuenta la jugada de n lineas
	ld h,b			;8f52
	add hl,hl			;8f53
	ld de,09f8eh		;8f54   ; 0x9F8E lineas por jugada (9F8E + 2 * n: n = 1..4)
	add hl,de			;8f57
	ld a,(hl)			;8f58
	add a,001h		;8f59
	ld (hl),a			;8f5b
	inc hl			;8f5c
	ld a,(hl)			;8f5d
	adc a,000h		;8f5e
	ld (hl),a			;8f60
	ld hl,(09faeh)		;8f61   ; lineas hechas + n y las que faltan en pantalla
	ex de,hl			;8f64
	ld hl,(09fb0h)		;8f65   ; 0x9FB0 lineas hechas
	add hl,bc			;8f68
	ld (09fb0h),hl		;8f69   ; 0x9FB0 lineas hechas
	call marcador_lineas		;8f6c   ; marcador_lineas: Pinta las lineas que faltan (DE - HL
L_8F6F:
	ld hl,(09faah)		;8f6f   ; posada con Y < 4 (en la salida): fin de la fase
	ld de,00004h		;8f72
	call c_cmp		;8f75   ; c_cmp: Compara HL con DE con signo
	jp nc,L_8F81		;8f78
	ld hl,00002h		;8f7b
	ld (09fc4h),hl		;8f7e   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
L_8F81:
	ld hl,(09faeh)		;8f81   ; si quedan lineas y no es el fin, otra pieza
	ex de,hl			;8f84
	ld hl,(09fb0h)		;8f85   ; 0x9FB0 lineas hechas
	call c_cmp		;8f88   ; c_cmp: Compara HL con DE con signo
	jp nc,L_8F98		;8f8b
	ld hl,(09fc4h)		;8f8e   ; 0x9FC4 estado (0 presentacion, 1 jugar, 2 fin de fase)
	ld a,l			;8f91   ; HL = 2?
	sub 002h		;8f92
	or h			;8f94
	jp nz,L_8BC5		;8f95
L_8F98:
	ld hl,(09fa4h)		;8f98   ; fin de la fase: la siguiente, borrada
	ld c,l			;8f9b   ; BC = HL
	ld b,h			;8f9c
	ld hl,(09fa2h)		;8f9d   ; 0x9FA2 pieza siguiente
	ex de,hl			;8fa0
	ld hl,00000h		;8fa1
	call pinta_siguiente		;8fa4   ; pinta_siguiente: Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (99C
	call pozo_guarda		;8fa7   ; borra el pozo
	ld bc,00001h		;8faa   ; "X": fin del guion
	ld hl,(09fb4h)		;8fad   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	ex de,hl			;8fb0
	ld hl,09120h		;8fb1
	call guion_anade		;8fb4   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	ld hl,(09faeh)		;8fb7   ; fase superada (lineas hechas >= 25)?
	ex de,hl			;8fba
	ld hl,(09fb0h)		;8fbb   ; 0x9FB0 lineas hechas
	call c_cmp		;8fbe   ; c_cmp: Compara HL con DE con signo
	jp c,L_907B		;8fc1
	ld hl,(09fa0h)		;8fc4   ; si: el resumen de la fase (6DC4) con las cuentas de jugadas
	push hl			;8fc7
	ld hl,(09f96h)		;8fc8   ; 0x9F96 jugadas de 4 lineas (tetris)
	push hl			;8fcb
	ld hl,(09f94h)		;8fcc   ; 0x9F94 jugadas de 3 lineas
	ld c,l			;8fcf   ; BC = HL
	ld b,h			;8fd0
	ld hl,(09f92h)		;8fd1   ; 0x9F92 jugadas de 2 lineas
	ex de,hl			;8fd4
	ld hl,(09f90h)		;8fd5   ; 0x9F90 jugadas de 1 linea
	call resumen_ronda		;8fd8   ; resumen_ronda: El resumen de la fase en una ventana
	pop bc			;8fdb   ; quita de la pila el argumento que se le paso
	pop bc			;8fdc
	ld hl,(09fb8h)		;8fdd   ; fase + 1
	inc hl			;8fe0
	ld (09fb8h),hl		;8fe1   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	ex de,hl			;8fe4
	ld hl,00009h		;8fe5
	call c_cmp		;8fe8   ; pasada la 9: el final de la ronda (6391), fase 0 y ronda + 1 (hasta la 5)
	jp nc,L_9018		;8feb
	ld hl,(09fb4h)		;8fee   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	call L_6391		;8ff1
	ld hl,00000h		;8ff4
	ld (09fb8h),hl		;8ff7   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	ld hl,(09fb4h)		;8ffa   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	inc hl			;8ffd
	ld (09fb4h),hl		;8ffe   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	ld a,l			;9001   ; HL = 6?
	sub 006h		;9002
	or h			;9004
	jp nz,L_900F		;9005
	ld hl,(09fb4h)		;9008   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	dec hl			;900b
	ld (09fb4h),hl		;900c   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
L_900F:
	ld hl,00001h		;900f
	ld (09fbch),hl		;9012   ; 0x9FBC fase nueva
	jp L_90F6		;9015
L_9018:
	ld hl,(09fb8h)		;9018   ; si no, la fase parpadea en el marcador y sigue
	ex de,hl			;901b
	ld hl,(09fb4h)		;901c   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;901f   ; marcador_ronda: Pinta la ronda (HL) y la fase (DE)
	ld hl,0000ah		;9022
	call espera		;9025   ; espera: Espera ocupada
	ld hl,(09fb8h)		;9028   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	dec hl			;902b
	ld (09fb8h),hl		;902c   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	ex de,hl			;902f
	ld hl,(09fb4h)		;9030   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;9033   ; marcador_ronda: Pinta la ronda (HL) y la fase (DE)
	ld hl,0000ah		;9036
	call espera		;9039   ; espera: Espera ocupada
	ld hl,(09fb8h)		;903c   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	inc hl			;903f
	ld (09fb8h),hl		;9040   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	ex de,hl			;9043
	ld hl,(09fb4h)		;9044   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;9047   ; marcador_ronda: Pinta la ronda (HL) y la fase (DE)
	ld hl,0000ah		;904a
	call espera		;904d   ; espera: Espera ocupada
	ld hl,(09fb8h)		;9050   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	dec hl			;9053
	ld (09fb8h),hl		;9054   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	ex de,hl			;9057
	ld hl,(09fb4h)		;9058   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;905b   ; marcador_ronda: Pinta la ronda (HL) y la fase (DE)
	ld hl,0000ah		;905e
	call espera		;9061   ; espera: Espera ocupada
	ld hl,(09fb8h)		;9064   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	inc hl			;9067
	ld (09fb8h),hl		;9068   ; 0x9FB8 fase (STAGE en pantalla, 0-9)
	ex de,hl			;906b
	ld hl,(09fb4h)		;906c   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	call marcador_ronda		;906f   ; marcador_ronda: Pinta la ronda (HL) y la fase (DE)
	ld hl,00000h		;9072
	ld (09fbch),hl		;9075   ; 0x9FBC fase nueva
	jp L_90F6		;9078
L_907B:
	ld hl,00002h		;907b   ; no superada: una vida menos, parpadeando
	call llena_pozo		;907e   ; llena_pozo: Llena el pozo (filas 2 a 0x17) con el color HL y lo repinta
	ld hl,0000ah		;9081
	call espera		;9084   ; espera: Espera ocupada
	ld hl,(09f98h)		;9087   ; 0x9F98 vidas
	dec hl			;908a
	ld (09f98h),hl		;908b   ; 0x9F98 vidas
	call marcador_vidas		;908e   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,0000ah		;9091
	call espera		;9094   ; espera: Espera ocupada
	ld hl,(09f98h)		;9097   ; 0x9F98 vidas
	inc hl			;909a
	ld (09f98h),hl		;909b   ; 0x9F98 vidas
	call marcador_vidas		;909e   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,0000ah		;90a1
	call espera		;90a4   ; espera: Espera ocupada
	ld hl,(09f98h)		;90a7   ; 0x9F98 vidas
	dec hl			;90aa
	ld (09f98h),hl		;90ab   ; 0x9F98 vidas
	call marcador_vidas		;90ae   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,0000ah		;90b1
	call espera		;90b4   ; espera: Espera ocupada
	ld hl,(09f98h)		;90b7   ; 0x9F98 vidas
	inc hl			;90ba
	ld (09f98h),hl		;90bb   ; 0x9F98 vidas
	call marcador_vidas		;90be   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,0000ah		;90c1
	call espera		;90c4   ; espera: Espera ocupada
	ld hl,(09f98h)		;90c7   ; 0x9F98 vidas
	dec hl			;90ca
	ld (09f98h),hl		;90cb   ; 0x9F98 vidas
	call marcador_vidas		;90ce   ; marcador_vidas: Pinta las vidas (HL)
	ld hl,00000h		;90d1
	call llena_pozo		;90d4   ; llena_pozo: Llena el pozo (filas 2 a 0x17) con el color HL y lo repinta
	ld hl,(09fa0h)		;90d7   ; y el resumen
	push hl			;90da
	ld hl,(09f96h)		;90db   ; 0x9F96 jugadas de 4 lineas (tetris)
	push hl			;90de
	ld hl,(09f94h)		;90df   ; 0x9F94 jugadas de 3 lineas
	ld c,l			;90e2   ; BC = HL
	ld b,h			;90e3
	ld hl,(09f92h)		;90e4   ; 0x9F92 jugadas de 2 lineas
	ex de,hl			;90e7
	ld hl,(09f90h)		;90e8   ; 0x9F90 jugadas de 1 linea
	call resumen_ronda		;90eb   ; resumen_ronda: El resumen de la fase en una ventana
	pop bc			;90ee   ; quita de la pila el argumento que se le paso
	pop bc			;90ef
	ld hl,00001h		;90f0
	ld (09fbch),hl		;90f3   ; 0x9FBC fase nueva
L_90F6:
	call tecla_alguna		;90f6   ; espera a que no haya nada pulsado
	ld a,l			;90f9   ; HL = 0?
	or h			;90fa
	jp nz,L_90F6		;90fb
	ld hl,(09f98h)		;90fe   ; quedan vidas: la fase otra vez
	ld a,l			;9101   ; HL = 0?
	or h			;9102
	jp nz,L_8AF7		;9103
	call game_over		;9106   ; sin vidas: GAME OVER (6134)
	ld hl,(09fb4h)		;9109   ; 0x9FB4 ronda (ROUND en pantalla, 0-5)
	ex de,hl			;910c
	ld hl,(09fb8h)		;910d   ; y la tabla de records con la ronda y la fase (para meter nombre)
	call records		;9110   ; records: La tabla de records (10)
L_9113:
	call tecla_alguna		;9113   ; espera a que se pulse algo y vuelve a la presentacion
	ld a,l			;9116   ; HL = 0?
	or h			;9117
	jp z,L_8A69		;9118
	jp L_9113		;911b

; ----------------------------------------------------------------------
; DATOS guion_d_x: "D" (dejar caer) y "X" (fin) para el guion de la
;   demostracion
;   0x911e..0x9122  (4 bytes)
DATA_guion_d_x:
	defb 044h,000h,058h,000h	; 911e

; ======================================================================
; CODIGO 0x9122..0x91ff  (221 bytes)
; ======================================================================


pinta_siguiente:		; Pinta (o borra, HL = 0) la pieza siguiente DE con el giro BC en su recuadro (6708)
	push hl			;9122
	ex de,hl			;9123
	ld (09fcah),hl		;9124   ; 0x9FCA pieza (pinta_siguiente)
	ld l,c			;9127   ; HL = BC
	ld h,b			;9128
	ld (09fc8h),hl		;9129   ; 0x9FC8 giro (pinta_siguiente)
	pop de			;912c
	ld hl,(09fcah)		;912d   ; 0x9FCA pieza (pinta_siguiente)
	inc hl			;9130
	call c_mul		;9131   ; c_mul: Multiplicacion
	push hl			;9134
	ld hl,(09fc8h)		;9135   ; 0x9FC8 giro (pinta_siguiente)
	ex de,hl			;9138
	ld hl,(09fcah)		;9139   ; 0x9FCA pieza (pinta_siguiente)
	add hl,hl			;913c   ; pieza * 4
	add hl,hl			;913d
	add hl,de			;913e   ; + giro: una de las 28 entradas
	add hl,hl			;913f   ; palabras
	ld de,0862ah		;9140   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;9143
	ld c,(hl)			;9144   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;9145
	ld b,(hl)			;9146
	ld de,0ffffh		;9147   ; 0xFFFF variable de pagina0_pon
	ld hl,0ffffh		;914a   ; 0xFFFF variable de pagina0_pon
	call pinta_dibujo		;914d   ; pinta_dibujo: Pinta un dibujo de 4 x 4 (BC) de bloques HL en la casilla (DE, pila)
	pop bc			;9150   ; quita de la pila el argumento que se le paso
	ret			;9151
mover:		; (cartucho) Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe: borra, mueve, pinta, sonido 2 y "L"/"R" al guion; vuelve la X
	ld (09fd0h),hl		;9152   ; 0x9FD0 pieza (mover)
	ex de,hl			;9155
	ld (09fceh),hl		;9156   ; 0x9FCE giro (mover)
	ld l,c			;9159   ; HL = BC
	ld h,b			;915a
	ld (09fcch),hl		;915b   ; 0x9FCC X (mover)
	call c_lee_arg4		;915e   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	push hl			;9161
	call c_lee_arg8		;9162   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;9165
	ld hl,(09fcch)		;9166   ; 0x9FCC X (mover)
	add hl,de			;9169
	ld c,l			;916a   ; BC = HL
	ld b,h			;916b
	ld hl,(09fceh)		;916c   ; 0x9FCE giro (mover)
	ex de,hl			;916f
	ld hl,(09fd0h)		;9170   ; 0x9FD0 pieza (mover)
	add hl,hl			;9173   ; pieza * 4
	add hl,hl			;9174
	add hl,de			;9175   ; + giro: una de las 28 entradas
	add hl,hl			;9176   ; palabras
	ld de,0862ah		;9177   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;917a
	ld e,(hl)			;917b   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;917c
	ld d,(hl)			;917d
	ld hl,(09fd0h)		;917e   ; 0x9FD0 pieza (mover)
	call cabe		;9181   ; (cartucho) cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;9184   ; quita de la pila el argumento que se le paso
	ld a,l			;9185   ; HL = 0?
	or h			;9186
	jp z,L_91FB		;9187
	ld hl,00002h		;918a
	call L_6296		;918d   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,00000h		;9190
	push hl			;9193
	ld hl,(09fceh)		;9194   ; 0x9FCE giro (mover)
	ex de,hl			;9197
	ld hl,(09fd0h)		;9198   ; 0x9FD0 pieza (mover)
	add hl,hl			;919b   ; pieza * 4
	add hl,hl			;919c
	add hl,de			;919d   ; + giro: una de las 28 entradas
	add hl,hl			;919e   ; palabras
	ld de,0862ah		;919f   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;91a2
	ld c,(hl)			;91a3   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;91a4
	ld b,(hl)			;91a5
	call c_lee_arg6		;91a6   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;91a9
	ld hl,(09fcch)		;91aa   ; 0x9FCC X (mover)
	call pinta_pieza		;91ad   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;91b0   ; quita de la pila el argumento que se le paso
	call c_lee_arg6		;91b1   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;91b4
	ld hl,(09fcch)		;91b5   ; 0x9FCC X (mover)
	add hl,de			;91b8
	ld (09fcch),hl		;91b9   ; 0x9FCC X (mover)
	ld hl,(09fd0h)		;91bc   ; 0x9FD0 pieza (mover)
	inc hl			;91bf
	push hl			;91c0
	ld hl,(09fceh)		;91c1   ; 0x9FCE giro (mover)
	ex de,hl			;91c4
	ld hl,(09fd0h)		;91c5   ; 0x9FD0 pieza (mover)
	add hl,hl			;91c8   ; pieza * 4
	add hl,hl			;91c9
	add hl,de			;91ca   ; + giro: una de las 28 entradas
	add hl,hl			;91cb   ; palabras
	ld de,0862ah		;91cc   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;91cf
	ld c,(hl)			;91d0   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;91d1
	ld b,(hl)			;91d2
	call c_lee_arg6		;91d3   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;91d6
	ld hl,(09fcch)		;91d7   ; 0x9FCC X (mover)
	call pinta_pieza		;91da   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;91dd   ; quita de la pila el argumento que se le paso
	ld bc,00001h		;91de
	call c_lee_arg8		;91e1   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	push hl			;91e4
	call c_lee_arg8		;91e5   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ld a,l			;91e8   ; HL = 1?
	dec a			;91e9
	or h			;91ea
	jp nz,L_91F4		;91eb
	ld hl,09201h		;91ee
	jp L_91F7		;91f1
L_91F4:
	ld hl,091ffh		;91f4
L_91F7:
	pop de			;91f7
	call guion_anade		;91f8   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
L_91FB:
	ld hl,(09fcch)		;91fb   ; 0x9FCC X (mover)
	ret			;91fe

; ----------------------------------------------------------------------
; DATOS guion_l_r: "L" y "R" para el guion
;   0x91ff..0x9203  (4 bytes)
DATA_guion_l_r:
	defb 04ch,000h,052h,000h	; 91ff

; ======================================================================
; CODIGO 0x9203..0x9372  (367 bytes)
; ======================================================================


dejar_caer:		; Busca cuantas filas puede bajar la pieza (9426 fila a fila), sonido 3, la borra, la fija abajo (94E3) y vuelve las filas bajadas
	ld (09fd8h),hl		;9203   ; 0x9FD8 pieza (dejar_caer)
	ex de,hl			;9206
	ld (09fd6h),hl		;9207   ; 0x9FD6 giro (dejar_caer)
	ld l,c			;920a   ; HL = BC
	ld h,b			;920b
	ld (09fd4h),hl		;920c   ; 0x9FD4 X (dejar_caer)
	ld hl,00000h		;920f
	ld (09fd2h),hl		;9212   ; 0x9FD2 filas bajadas
L_9215:
	call c_lee_arg4		;9215   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;9218
	ld hl,(09fd2h)		;9219   ; 0x9FD2 filas bajadas
	add hl,de			;921c
	inc hl			;921d
	push hl			;921e
	ld hl,(09fd4h)		;921f   ; 0x9FD4 X (dejar_caer)
	ld c,l			;9222   ; BC = HL
	ld b,h			;9223
	ld hl,(09fd6h)		;9224   ; 0x9FD6 giro (dejar_caer)
	ex de,hl			;9227
	ld hl,(09fd8h)		;9228   ; 0x9FD8 pieza (dejar_caer)
	add hl,hl			;922b   ; pieza * 4
	add hl,hl			;922c
	add hl,de			;922d   ; + giro: una de las 28 entradas
	add hl,hl			;922e   ; palabras
	ld de,0862ah		;922f   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;9232
	ld e,(hl)			;9233   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;9234
	ld d,(hl)			;9235
	ld hl,(09fd8h)		;9236   ; 0x9FD8 pieza (dejar_caer)
	call cabe		;9239   ; (cartucho) cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;923c   ; quita de la pila el argumento que se le paso
	ld a,l			;923d   ; HL = 0?
	or h			;923e
	jp z,L_924C		;923f
	ld hl,(09fd2h)		;9242   ; 0x9FD2 filas bajadas
	inc hl			;9245
	ld (09fd2h),hl		;9246   ; 0x9FD2 filas bajadas
	jp L_9215		;9249
L_924C:
	ld hl,00003h		;924c
	call L_6296		;924f   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,00000h		;9252
	push hl			;9255
	ld hl,(09fd6h)		;9256   ; 0x9FD6 giro (dejar_caer)
	ex de,hl			;9259
	ld hl,(09fd8h)		;925a   ; 0x9FD8 pieza (dejar_caer)
	add hl,hl			;925d   ; pieza * 4
	add hl,hl			;925e
	add hl,de			;925f   ; + giro: una de las 28 entradas
	add hl,hl			;9260   ; palabras
	ld de,0862ah		;9261   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;9264
	ld c,(hl)			;9265   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;9266
	ld b,(hl)			;9267
	call c_lee_arg6		;9268   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;926b
	ld hl,(09fd4h)		;926c   ; 0x9FD4 X (dejar_caer)
	call pinta_pieza		;926f   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;9272   ; quita de la pila el argumento que se le paso
	call c_lee_arg4		;9273   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;9276
	ld hl,(09fd2h)		;9277   ; 0x9FD2 filas bajadas
	add hl,de			;927a
	call c_pon_arg4		;927b   ; c_pon_arg4: Guarda HL en la pila, 4 bytes por encima
	call c_lee_arg4		;927e   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	push hl			;9281
	ld hl,(09fd4h)		;9282   ; 0x9FD4 X (dejar_caer)
	ld c,l			;9285   ; BC = HL
	ld b,h			;9286
	ld hl,(09fd6h)		;9287   ; 0x9FD6 giro (dejar_caer)
	ex de,hl			;928a
	ld hl,(09fd8h)		;928b   ; 0x9FD8 pieza (dejar_caer)
	add hl,hl			;928e   ; pieza * 4
	add hl,hl			;928f
	add hl,de			;9290   ; + giro: una de las 28 entradas
	add hl,hl			;9291   ; palabras
	ld de,0862ah		;9292   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;9295
	ld e,(hl)			;9296   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;9297
	ld d,(hl)			;9298
	ld hl,(09fd8h)		;9299   ; 0x9FD8 pieza (dejar_caer)
	call fija		;929c   ; fija: Escribe la pieza (pieza + 1) en las casillas del pozo 9DB0 y repinta sus filas (
	pop bc			;929f   ; quita de la pila el argumento que se le paso
	ld hl,(09fd2h)		;92a0   ; 0x9FD2 filas bajadas
	ret			;92a3
bajar:		; (cartucho) Baja la pieza una fila si cabe ("+" al guion) y vuelve 0; si no, la fija en el pozo (94E3), "S" al guion y vuelve 1 (posada)
	ld (09fdeh),hl		;92a4   ; 0x9FDE pieza (bajar)
	ex de,hl			;92a7
	ld (09fdch),hl		;92a8   ; 0x9FDC giro (bajar)
	ld l,c			;92ab   ; HL = BC
	ld h,b			;92ac
	ld (09fdah),hl		;92ad   ; 0x9FDA X (bajar)
	call c_lee_arg4		;92b0   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	inc hl			;92b3
	push hl			;92b4
	ld hl,(09fdah)		;92b5   ; 0x9FDA X (bajar)
	ld c,l			;92b8   ; BC = HL
	ld b,h			;92b9
	ld hl,(09fdch)		;92ba   ; 0x9FDC giro (bajar)
	ex de,hl			;92bd
	ld hl,(09fdeh)		;92be   ; 0x9FDE pieza (bajar)
	add hl,hl			;92c1   ; pieza * 4
	add hl,hl			;92c2
	add hl,de			;92c3   ; + giro: una de las 28 entradas
	add hl,hl			;92c4   ; palabras
	ld de,0862ah		;92c5   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;92c8
	ld e,(hl)			;92c9   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;92ca
	ld d,(hl)			;92cb
	ld hl,(09fdeh)		;92cc   ; 0x9FDE pieza (bajar)
	call cabe		;92cf   ; (cartucho) cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;92d2   ; quita de la pila el argumento que se le paso
	ld a,l			;92d3   ; HL = 0?
	or h			;92d4
	jp z,L_9334		;92d5
	push hl			;92d8
	ld hl,00000h		;92d9
	push hl			;92dc
	ld hl,(09fdch)		;92dd   ; 0x9FDC giro (bajar)
	ex de,hl			;92e0
	ld hl,(09fdeh)		;92e1   ; 0x9FDE pieza (bajar)
	add hl,hl			;92e4   ; pieza * 4
	add hl,hl			;92e5
	add hl,de			;92e6   ; + giro: una de las 28 entradas
	add hl,hl			;92e7   ; palabras
	ld de,0862ah		;92e8   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;92eb
	ld c,(hl)			;92ec   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;92ed
	ld b,(hl)			;92ee
	call c_lee_arg8		;92ef   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;92f2
	ld hl,(09fdah)		;92f3   ; 0x9FDA X (bajar)
	call pinta_pieza		;92f6   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;92f9   ; quita de la pila el argumento que se le paso
	call c_lee_arg6		;92fa   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	inc hl			;92fd
	call c_pon_arg6		;92fe   ; c_pon_arg6: Guarda HL en la pila, 6 bytes por encima (un argumento de la funcion)
	ld hl,(09fdeh)		;9301   ; 0x9FDE pieza (bajar)
	inc hl			;9304
	push hl			;9305
	ld hl,(09fdch)		;9306   ; 0x9FDC giro (bajar)
	ex de,hl			;9309
	ld hl,(09fdeh)		;930a   ; 0x9FDE pieza (bajar)
	add hl,hl			;930d   ; pieza * 4
	add hl,hl			;930e
	add hl,de			;930f   ; + giro: una de las 28 entradas
	add hl,hl			;9310   ; palabras
	ld de,0862ah		;9311   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;9314
	ld c,(hl)			;9315   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;9316
	ld b,(hl)			;9317
	call c_lee_arg8		;9318   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;931b
	ld hl,(09fdah)		;931c   ; 0x9FDA X (bajar)
	call pinta_pieza		;931f   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;9322   ; quita de la pila el argumento que se le paso
	ld bc,00001h		;9323
	call c_lee_arg8		;9326   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;9329
	ld hl,09374h		;932a
	call guion_anade		;932d   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	pop hl			;9330
	jp L_9365		;9331
L_9334:
	push hl			;9334
	call c_lee_arg6		;9335   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	push hl			;9338
	ld hl,(09fdah)		;9339   ; 0x9FDA X (bajar)
	ld c,l			;933c   ; BC = HL
	ld b,h			;933d
	ld hl,(09fdch)		;933e   ; 0x9FDC giro (bajar)
	ex de,hl			;9341
	ld hl,(09fdeh)		;9342   ; 0x9FDE pieza (bajar)
	add hl,hl			;9345   ; pieza * 4
	add hl,hl			;9346
	add hl,de			;9347   ; + giro: una de las 28 entradas
	add hl,hl			;9348   ; palabras
	ld de,0862ah		;9349   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;934c
	ld e,(hl)			;934d   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;934e
	ld d,(hl)			;934f
	ld hl,(09fdeh)		;9350   ; 0x9FDE pieza (bajar)
	call fija		;9353   ; fija: Escribe la pieza (pieza + 1) en las casillas del pozo 9DB0 y repinta sus filas (
	pop bc			;9356   ; quita de la pila el argumento que se le paso
	ld bc,00001h		;9357
	call c_lee_arg8		;935a   ; c_lee_arg8: HL = la palabra de la pila 8 bytes por encima (un argumento)
	ex de,hl			;935d
	ld hl,09372h		;935e
	call guion_anade		;9361   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
	pop hl			;9364
L_9365:
	ld a,l			;9365   ; HL = 0?
	or h			;9366
	jp nz,L_936E		;9367
	ld hl,00001h		;936a
	ret			;936d
L_936E:
	ld hl,00000h		;936e
	ret			;9371

; ----------------------------------------------------------------------
; DATOS guion_s_mas: "S" (posada) y "+" (una fila abajo) para el guion
;   0x9372..0x9376  (4 bytes)
DATA_guion_s_mas:
	defb 053h,000h,02bh,000h	; 9372

; ======================================================================
; CODIGO 0x9376..0x9424  (174 bytes)
; ======================================================================


girar:		; (cartucho) Gira la pieza HL (giro DE + 1, de 3 a 0) si cabe en X BC, Y arg: borra, pinta, sonido 1 y "T" al guion; vuelve el giro
	ld (09fe6h),hl		;9376   ; 0x9FE6 pieza (girar)
	ex de,hl			;9379
	ld (09fe4h),hl		;937a   ; 0x9FE4 giro (girar)
	ld l,c			;937d   ; HL = BC
	ld h,b			;937e
	ld (09fe2h),hl		;937f   ; 0x9FE2 X (girar)
	ld hl,(09fe4h)		;9382   ; 0x9FE4 giro (girar)
	inc hl			;9385
	ex de,hl			;9386
	ld hl,00003h		;9387
	call c_cmp		;938a   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9396		;938d
	ld hl,00000h		;9390
	jp L_939A		;9393
L_9396:
	ld hl,(09fe4h)		;9396   ; 0x9FE4 giro (girar)
	inc hl			;9399
L_939A:
	ld (09fe0h),hl		;939a   ; 0x9FE0 giro nuevo (girar)
	call c_lee_arg4		;939d   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	push hl			;93a0
	ld hl,(09fe2h)		;93a1   ; 0x9FE2 X (girar)
	ld c,l			;93a4   ; BC = HL
	ld b,h			;93a5
	ld hl,(09fe0h)		;93a6   ; 0x9FE0 giro nuevo (girar)
	ex de,hl			;93a9
	ld hl,(09fe6h)		;93aa   ; 0x9FE6 pieza (girar)
	add hl,hl			;93ad   ; pieza * 4
	add hl,hl			;93ae
	add hl,de			;93af   ; + giro: una de las 28 entradas
	add hl,hl			;93b0   ; palabras
	ld de,0862ah		;93b1   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;93b4
	ld e,(hl)			;93b5   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;93b6
	ld d,(hl)			;93b7
	ld hl,(09fe6h)		;93b8   ; 0x9FE6 pieza (girar)
	call cabe		;93bb   ; (cartucho) cabe: 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg
	pop bc			;93be   ; quita de la pila el argumento que se le paso
	ld a,l			;93bf   ; HL = 0?
	or h			;93c0
	jp z,L_9420		;93c1
	ld hl,00001h		;93c4
	call L_6296		;93c7   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,00000h		;93ca
	push hl			;93cd
	ld hl,(09fe4h)		;93ce   ; 0x9FE4 giro (girar)
	ex de,hl			;93d1
	ld hl,(09fe6h)		;93d2   ; 0x9FE6 pieza (girar)
	add hl,hl			;93d5   ; pieza * 4
	add hl,hl			;93d6
	add hl,de			;93d7   ; + giro: una de las 28 entradas
	add hl,hl			;93d8   ; palabras
	ld de,0862ah		;93d9   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;93dc
	ld c,(hl)			;93dd   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;93de
	ld b,(hl)			;93df
	call c_lee_arg6		;93e0   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;93e3
	ld hl,(09fe2h)		;93e4   ; 0x9FE2 X (girar)
	call pinta_pieza		;93e7   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;93ea   ; quita de la pila el argumento que se le paso
	ld hl,(09fe0h)		;93eb   ; 0x9FE0 giro nuevo (girar)
	ld (09fe4h),hl		;93ee   ; 0x9FE4 giro (girar)
	ld hl,(09fe6h)		;93f1   ; 0x9FE6 pieza (girar)
	inc hl			;93f4
	push hl			;93f5
	ld hl,(09fe4h)		;93f6   ; 0x9FE4 giro (girar)
	ex de,hl			;93f9
	ld hl,(09fe6h)		;93fa   ; 0x9FE6 pieza (girar)
	add hl,hl			;93fd   ; pieza * 4
	add hl,hl			;93fe
	add hl,de			;93ff   ; + giro: una de las 28 entradas
	add hl,hl			;9400   ; palabras
	ld de,0862ah		;9401   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;9404
	ld c,(hl)			;9405   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;9406
	ld b,(hl)			;9407
	call c_lee_arg6		;9408   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;940b
	ld hl,(09fe2h)		;940c   ; 0x9FE2 X (girar)
	call pinta_pieza		;940f   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;9412   ; quita de la pila el argumento que se le paso
	ld bc,00001h		;9413
	call c_lee_arg6		;9416   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	ex de,hl			;9419
	ld hl,09424h		;941a
	call guion_anade		;941d   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1
L_9420:
	ld hl,(09fe4h)		;9420   ; 0x9FE4 giro (girar)
	ret			;9423

; ----------------------------------------------------------------------
; DATOS guion_t: "T" (girar) para el guion
;   0x9424..0x9426  (2 bytes)
DATA_guion_t:
	defb 054h,000h	; 9424

; ======================================================================
; CODIGO 0x9426..0x9932  (1292 bytes)
; ======================================================================


cabe:		; (cartucho) 1 si la pieza (dibujo de 4 x 4 en DE) cabe en X = BC, Y = arg: cada cuadro dentro del pozo (0-9, 0-0x17) y en una casilla vacia de 9DB0
	push hl			;9426
	ex de,hl			;9427
	ld (09feeh),hl		;9428   ; (cartucho) 0x9FEE puntero al dibujo (cabe)
	pop hl			;942b
	ld hl,00001h		;942c
	ld (09fe8h),hl		;942f   ; (cartucho) 0x9FE8 cabe (1) o no (0)
	ld hl,00000h		;9432
	ld (09feah),hl		;9435   ; (cartucho) 0x9FEA fila del dibujo (cabe)
L_9438:
	ld hl,(09feah)		;9438   ; (cartucho) 0x9FEA fila del dibujo (cabe)
	ld de,00004h		;943b
	call c_cmp		;943e   ; c_cmp: Compara HL con DE con signo
	jp nc,L_94DF		;9441
	ld hl,(09fe8h)		;9444   ; (cartucho) 0x9FE8 cabe (1) o no (0)
	ld a,l			;9447   ; HL = 0?
	or h			;9448
	jp z,L_94DF		;9449
	ld hl,00000h		;944c
	ld (09fech),hl		;944f   ; (cartucho) 0x9FEC columna del dibujo (cabe)
L_9452:
	ld hl,(09fech)		;9452   ; (cartucho) 0x9FEC columna del dibujo (cabe)
	ld de,00004h		;9455
	call c_cmp		;9458   ; c_cmp: Compara HL con DE con signo
	jp nc,L_94D5		;945b
	ld hl,(09fe8h)		;945e   ; (cartucho) 0x9FE8 cabe (1) o no (0)
	ld a,l			;9461   ; HL = 0?
	or h			;9462
	jp z,L_94D5		;9463
	ld hl,(09feeh)		;9466   ; un cuadro del dibujo
	ld a,(hl)			;9469
	inc hl			;946a
	ld (09feeh),hl		;946b   ; (cartucho) 0x9FEE puntero al dibujo (cabe)
	or a			;946e
	jp z,L_94CB		;946f
	call c_lee_arg4		;9472   ; fuera por arriba?
	ex de,hl			;9475
	ld hl,(09feah)		;9476   ; (cartucho) 0x9FEA fila del dibujo (cabe)
	add hl,de			;9479
	inc h			;947a   ; HL negativo?
	dec h			;947b
	jp m,L_94C5		;947c
	call c_lee_arg4		;947f   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;9482
	ld hl,(09feah)		;9483   ; (cartucho) 0x9FEA fila del dibujo (cabe)
	add hl,de			;9486
	ex de,hl			;9487
	ld hl,00017h		;9488   ; por abajo (0x17)?
	call c_cmp		;948b   ; c_cmp: Compara HL con DE con signo
	jp c,L_94C5		;948e
	ld hl,(09fech)		;9491   ; por la izquierda?
	add hl,bc			;9494
	inc h			;9495   ; HL negativo?
	dec h			;9496
	jp m,L_94C5		;9497
	ld hl,(09fech)		;949a   ; (cartucho) 0x9FEC columna del dibujo (cabe)
	add hl,bc			;949d
	ex de,hl			;949e
	ld hl,00009h		;949f   ; por la derecha (9)?
	call c_cmp		;94a2   ; c_cmp: Compara HL con DE con signo
	jp c,L_94C5		;94a5
	call c_lee_arg4		;94a8   ; la casilla del pozo: 9DB0 + 10 * fila + columna
	ex de,hl			;94ab
	ld hl,(09feah)		;94ac   ; (cartucho) 0x9FEA fila del dibujo (cabe)
	add hl,de			;94af
	add hl,hl			;94b0   ; fila * 2
	ld e,l			;94b1   ; DE = HL
	ld d,h			;94b2
	add hl,hl			;94b3   ; * 4
	add hl,hl			;94b4   ; * 8
	add hl,de			;94b5   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;94b6   ; el pozo (9DB0)
	add hl,de			;94b9   ; la fila
	ex de,hl			;94ba
	ld hl,(09fech)		;94bb   ; (cartucho) 0x9FEC columna del dibujo (cabe)
	add hl,bc			;94be
	add hl,de			;94bf
	ld a,(hl)			;94c0
	or a			;94c1
	jp z,L_94CB		;94c2
L_94C5:
	ld hl,00000h		;94c5
	ld (09fe8h),hl		;94c8   ; (cartucho) 0x9FE8 cabe (1) o no (0)
L_94CB:
	ld hl,(09fech)		;94cb   ; (cartucho) 0x9FEC columna del dibujo (cabe)
	inc hl			;94ce
	ld (09fech),hl		;94cf   ; (cartucho) 0x9FEC columna del dibujo (cabe)
	jp L_9452		;94d2
L_94D5:
	ld hl,(09feah)		;94d5   ; (cartucho) 0x9FEA fila del dibujo (cabe)
	inc hl			;94d8
	ld (09feah),hl		;94d9   ; (cartucho) 0x9FEA fila del dibujo (cabe)
	jp L_9438		;94dc
L_94DF:
	ld hl,(09fe8h)		;94df   ; (cartucho) 0x9FE8 cabe (1) o no (0)
	ret			;94e2
fija:		; Escribe la pieza (pieza + 1) en las casillas del pozo 9DB0 y repinta sus filas (9802)
	ld (09ff6h),hl		;94e3   ; 0x9FF6 pieza (fija)
	ex de,hl			;94e6
	ld (09ff4h),hl		;94e7   ; 0x9FF4 puntero al dibujo (fija)
	ld hl,00000h		;94ea
	ld (09ff0h),hl		;94ed   ; 0x9FF0 fila del dibujo (fija)
L_94F0:
	ld hl,(09ff0h)		;94f0   ; 0x9FF0 fila del dibujo (fija)
	ld de,00004h		;94f3
	call c_cmp		;94f6   ; c_cmp: Compara HL con DE con signo
	jp nc,L_955E		;94f9
	call c_lee_arg4		;94fc   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;94ff
	ld hl,(09ff0h)		;9500   ; 0x9FF0 fila del dibujo (fija)
	add hl,de			;9503
	ex de,hl			;9504
	ld hl,00017h		;9505
	call c_cmp		;9508   ; c_cmp: Compara HL con DE con signo
	jp c,L_955E		;950b
	ld hl,00000h		;950e
	ld (09ff2h),hl		;9511   ; 0x9FF2 columna del dibujo (fija)
L_9514:
	ld hl,(09ff2h)		;9514   ; 0x9FF2 columna del dibujo (fija)
	ld de,00004h		;9517
	call c_cmp		;951a   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9554		;951d
	ld hl,(09ff4h)		;9520   ; 0x9FF4 puntero al dibujo (fija)
	ld a,(hl)			;9523
	inc hl			;9524
	ld (09ff4h),hl		;9525   ; 0x9FF4 puntero al dibujo (fija)
	or a			;9528
	jp z,L_954A		;9529
	ld hl,(09ff6h)		;952c   ; 0x9FF6 pieza (fija)
	inc l			;952f
	ld a,l			;9530
	call c_lee_arg4		;9531   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;9534
	ld hl,(09ff0h)		;9535   ; 0x9FF0 fila del dibujo (fija)
	add hl,de			;9538
	add hl,hl			;9539   ; fila * 2
	ld e,l			;953a   ; DE = HL
	ld d,h			;953b
	add hl,hl			;953c   ; * 4
	add hl,hl			;953d   ; * 8
	add hl,de			;953e   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;953f   ; el pozo (9DB0)
	add hl,de			;9542   ; la fila
	ex de,hl			;9543
	ld hl,(09ff2h)		;9544   ; 0x9FF2 columna del dibujo (fija)
	add hl,bc			;9547
	add hl,de			;9548
	ld (hl),a			;9549
L_954A:
	ld hl,(09ff2h)		;954a   ; 0x9FF2 columna del dibujo (fija)
	inc hl			;954d
	ld (09ff2h),hl		;954e   ; 0x9FF2 columna del dibujo (fija)
	jp L_9514		;9551
L_9554:
	ld hl,(09ff0h)		;9554   ; 0x9FF0 fila del dibujo (fija)
	inc hl			;9557
	ld (09ff0h),hl		;9558   ; 0x9FF0 fila del dibujo (fija)
	jp L_94F0		;955b
L_955E:
	call c_lee_arg4		;955e   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	add hl,hl			;9561   ; fila * 2
	ld e,l			;9562   ; DE = HL
	ld d,h			;9563
	add hl,hl			;9564   ; * 4
	add hl,hl			;9565   ; * 8
	add hl,de			;9566   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;9567   ; el pozo (9DB0)
	add hl,de			;956a   ; la fila
	ld c,l			;956b   ; BC = HL
	ld b,h			;956c
	call c_lee_arg4		;956d   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	ex de,hl			;9570
	ld hl,(09ff0h)		;9571   ; 0x9FF0 fila del dibujo (fija)
	add hl,de			;9574
	dec hl			;9575
	push hl			;9576
	call c_lee_arg6		;9577   ; c_lee_arg6: HL = la palabra de la pila 6 bytes por encima
	pop de			;957a   ; quita de la pila el argumento que se le paso
	jp repinta		;957b   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
espera:		; Espera ocupada: cuenta un entero largo hasta HL * 100 (no mira el reloj: el tiempo depende del Z80)
	ld (09ffch),hl		;957e   ; 0x9FFC espera
	ld hl,00000h		;9581
	ld (09ff8h),hl		;9584   ; 0x9FF8 cuenta de la espera
	ld hl,00000h		;9587
	ld (09ffah),hl		;958a   ; 0x9FFA argumento de espera
L_958D:
	ld hl,(09ffah)		;958d   ; 0x9FFA argumento de espera
	push hl			;9590
	ld hl,(09ff8h)		;9591   ; 0x9FF8 cuenta de la espera
	push hl			;9594
	ld hl,(09ffch)		;9595   ; HL * 100: (HL*4) + (HL*32) + (HL*64)
	add hl,hl			;9598
	add hl,hl			;9599
	ld e,l			;959a   ; DE = HL
	ld d,h			;959b
	add hl,hl			;959c
	add hl,hl			;959d
	add hl,hl			;959e
	ld c,l			;959f   ; BC = HL
	ld b,h			;95a0
	add hl,hl			;95a1
	add hl,de			;95a2
	add hl,bc			;95a3
	ld bc,00000h		;95a4
	inc h			;95a7   ; HL negativo?
	dec h			;95a8
	jp p,L_95AD		;95a9
	dec bc			;95ac
L_95AD:
	push bc			;95ad
	push hl			;95ae
	call c_long_cmp		;95af   ; c_long_cmp: Compara los dos enteros largos (32 bits, con signo) de la pila
	ret nc			;95b2
	ld hl,00000h		;95b3
	push hl			;95b6
	ld hl,00001h		;95b7
	push hl			;95ba
	ld hl,09ff8h		;95bb   ; 0x9FF8 cuenta de la espera
	call c_long_suma		;95be   ; c_long_suma: Suma de enteros largos (32 bits)
	jp L_958D		;95c1
lineas:		; Busca las filas completas (de la 4 a la 0x17), las hace parpadear (colores 7 y 1, dos veces, sonido 4), las quita bajando lo de encima y vuelve cuantas eran
	push bc			;95c4
	push bc			;95c5
	push bc			;95c6
	push bc			;95c7
	ld hl,00000h		;95c8
	ld (09ffeh),hl		;95cb   ; 0x9FFE filas completas
	ld hl,00004h		;95ce
	ld (0a000h),hl		;95d1   ; 0xA000 fila
L_95D4:
	ld hl,(0a000h)		;95d4   ; 0xA000 fila
	ex de,hl			;95d7
	ld hl,00017h		;95d8
	call c_cmp		;95db   ; c_cmp: Compara HL con DE con signo
	jp c,L_962D		;95de
	ld bc,00000h		;95e1   ; cuenta las casillas llenas de la fila
L_95E4:
	ld l,c			;95e4   ; HL = BC
	ld h,b			;95e5
	ld de,0000ah		;95e6
	call c_cmp		;95e9   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9606		;95ec
	ld hl,(0a000h)		;95ef   ; 0xA000 fila
	add hl,hl			;95f2   ; fila * 2
	ld e,l			;95f3   ; DE = HL
	ld d,h			;95f4
	add hl,hl			;95f5   ; * 4
	add hl,hl			;95f6   ; * 8
	add hl,de			;95f7   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;95f8   ; el pozo (9DB0)
	add hl,de			;95fb   ; la fila
	add hl,bc			;95fc
	ld a,(hl)			;95fd
	or a			;95fe
	jp z,L_9606		;95ff
	inc bc			;9602
	jp L_95E4		;9603
L_9606:
	ld a,c			;9606   ; las 10: fila completa, se apunta en la pila
	sub 00ah		;9607
	or b			;9609
	jp nz,L_9623		;960a
	ld hl,(0a000h)		;960d   ; 0xA000 fila
	push hl			;9610
	ld hl,(09ffeh)		;9611   ; 0x9FFE filas completas
	inc hl			;9614
	ld (09ffeh),hl		;9615   ; 0x9FFE filas completas
	add hl,hl			;9618
	ex de,hl			;9619
	ld hl,00000h		;961a
	add hl,sp			;961d
	add hl,de			;961e
	pop de			;961f
	ld (hl),e			;9620
	inc hl			;9621
	ld (hl),d			;9622
L_9623:
	ld hl,(0a000h)		;9623   ; 0xA000 fila
	inc hl			;9626
	ld (0a000h),hl		;9627   ; 0xA000 fila
	jp L_95D4		;962a
L_962D:
	ld hl,(09ffeh)		;962d   ; 0x9FFE filas completas
	ld a,l			;9630   ; HL = 0?
	or h			;9631
	jp z,L_9718		;9632
	ld bc,00007h		;9635   ; parpadeo: color 7
	ld hl,00000h		;9638
	add hl,sp			;963b
	ex de,hl			;963c
	ld hl,(09ffeh)		;963d   ; 0x9FFE filas completas
	call parpadea_filas		;9640   ; parpadea_filas: Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lin
	ld hl,00004h		;9643
	call L_6296		;9646   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,0000ah		;9649
	call espera		;964c   ; espera: Espera ocupada
	ld bc,00001h		;964f   ; color 1
	ld hl,00000h		;9652
	add hl,sp			;9655
	ex de,hl			;9656
	ld hl,(09ffeh)		;9657   ; 0x9FFE filas completas
	call parpadea_filas		;965a   ; parpadea_filas: Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lin
	ld hl,00004h		;965d
	call L_6296		;9660   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,0000ah		;9663
	call espera		;9666   ; espera: Espera ocupada
	ld bc,00007h		;9669
	ld hl,00000h		;966c
	add hl,sp			;966f
	ex de,hl			;9670
	ld hl,(09ffeh)		;9671   ; 0x9FFE filas completas
	call parpadea_filas		;9674   ; parpadea_filas: Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lin
	ld hl,00004h		;9677
	call L_6296		;967a   ; sonido: Efecto de sonido HL (0-5) al motor
	ld hl,0000ah		;967d
	call espera		;9680   ; espera: Espera ocupada
	ld bc,00001h		;9683
	ld hl,00000h		;9686
	add hl,sp			;9689
	ex de,hl			;968a
	ld hl,(09ffeh)		;968b   ; 0x9FFE filas completas
	call parpadea_filas		;968e   ; parpadea_filas: Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lin
	ld hl,00004h		;9691
	call L_6296		;9694   ; sonido: Efecto de sonido HL (0-5) al motor
	ld bc,00000h		;9697   ; (cartucho) cada fila completa: todo lo de encima baja una (9DA6 = la fila de arriba)
L_969A:
	ld hl,(09ffeh)		;969a   ; 0x9FFE filas completas
	ex de,hl			;969d
	ld l,c			;969e   ; HL = BC
	ld h,b			;969f
	call c_cmp		;96a0   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9702		;96a3
	push bc			;96a6
	ld l,c			;96a7   ; HL = BC
	ld h,b			;96a8
	add hl,hl			;96a9
	ex de,hl			;96aa
	ld hl,00002h		;96ab
	add hl,sp			;96ae
	add hl,de			;96af
	ld a,(hl)			;96b0   ; HL = la palabra de (HL)
	inc hl			;96b1
	ld h,(hl)			;96b2
	ld l,a			;96b3
	ld (0a000h),hl		;96b4   ; 0xA000 fila
L_96B7:
	ld hl,(0a000h)		;96b7   ; 0xA000 fila
	ld de,00004h		;96ba
	call c_cmp		;96bd   ; c_cmp: Compara HL con DE con signo
	jp c,L_96FD		;96c0
	ld bc,00000h		;96c3
L_96C6:
	ld l,c			;96c6   ; HL = BC
	ld h,b			;96c7
	ld de,0000ah		;96c8
	call c_cmp		;96cb   ; c_cmp: Compara HL con DE con signo
	jp nc,L_96F3		;96ce
	ld hl,(0a000h)		;96d1   ; 0xA000 fila
	add hl,hl			;96d4   ; fila * 2
	ld e,l			;96d5   ; DE = HL
	ld d,h			;96d6
	add hl,hl			;96d7   ; * 4
	add hl,hl			;96d8   ; * 8
	add hl,de			;96d9   ; fila * 10: 10 casillas por fila
	ld de,09da6h		;96da   ; el pozo una fila mas arriba
	add hl,de			;96dd   ; la fila
	add hl,bc			;96de
	ld a,(hl)			;96df
	ld hl,(0a000h)		;96e0   ; 0xA000 fila
	add hl,hl			;96e3   ; fila * 2
	ld e,l			;96e4   ; DE = HL
	ld d,h			;96e5
	add hl,hl			;96e6   ; * 4
	add hl,hl			;96e7   ; * 8
	add hl,de			;96e8   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;96e9   ; el pozo (9DB0)
	add hl,de			;96ec   ; la fila
	add hl,bc			;96ed
	ld (hl),a			;96ee
	inc bc			;96ef
	jp L_96C6		;96f0
L_96F3:
	ld hl,(0a000h)		;96f3   ; 0xA000 fila
	dec hl			;96f6
	ld (0a000h),hl		;96f7   ; 0xA000 fila
	jp L_96B7		;96fa
L_96FD:
	pop bc			;96fd
	inc bc			;96fe
	jp L_969A		;96ff
L_9702:
	ld bc,09dd8h		;9702   ; repinta el pozo de la fila 4 hacia abajo
	ld hl,(09ffeh)		;9705   ; 0x9FFE filas completas
	add hl,hl			;9708
	ex de,hl			;9709
	ld hl,0fffeh		;970a
	add hl,sp			;970d
	add hl,de			;970e
	ld e,(hl)			;970f   ; DE = la palabra de (HL)
	inc hl			;9710
	ld d,(hl)			;9711
	ld hl,00004h		;9712
	call repinta		;9715   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
L_9718:
	ld hl,(09ffeh)		;9718   ; 0x9FFE filas completas
	pop bc			;971b
	pop bc			;971c
	pop bc			;971d
	pop bc			;971e
	ret			;971f
parpadea_filas:		; Pinta del color BC las HL filas cuya lista va en DE (para el parpadeo de las lineas)
	ld (0a008h),hl		;9720   ; 0xA008 filas que quedan (parpadea_filas)
	ex de,hl			;9723
	ld (0a006h),hl		;9724   ; 0xA006 lista de filas
	ld l,c			;9727   ; HL = BC
	ld h,b			;9728
	ld (0a004h),hl		;9729   ; 0xA004 color (parpadea_filas)
L_972C:
	ld hl,(0a008h)		;972c   ; 0xA008 filas que quedan (parpadea_filas)
	ex de,hl			;972f
	ld hl,00000h		;9730
	call c_cmp		;9733   ; c_cmp: Compara HL con DE con signo
	ret nc			;9736
	ld hl,(0a008h)		;9737   ; 0xA008 filas que quedan (parpadea_filas)
	dec hl			;973a
	ld (0a008h),hl		;973b   ; 0xA008 filas que quedan (parpadea_filas)
	add hl,hl			;973e
	ex de,hl			;973f
	ld hl,(0a006h)		;9740   ; 0xA006 lista de filas
	add hl,de			;9743
	ld a,(hl)			;9744   ; HL = la palabra de (HL)
	inc hl			;9745
	ld h,(hl)			;9746
	ld l,a			;9747
	ld (0a002h),hl		;9748   ; 0xA002 fila (parpadea_filas)
	ld bc,00000h		;974b
L_974E:
	ld l,c			;974e   ; HL = BC
	ld h,b			;974f
	ld de,0000ah		;9750
	call c_cmp		;9753   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9770		;9756
	ld hl,(0a004h)		;9759   ; 0xA004 color (parpadea_filas)
	ld a,l			;975c
	ld hl,(0a002h)		;975d   ; 0xA002 fila (parpadea_filas)
	add hl,hl			;9760   ; fila * 2
	ld e,l			;9761   ; DE = HL
	ld d,h			;9762
	add hl,hl			;9763   ; * 4
	add hl,hl			;9764   ; * 8
	add hl,de			;9765   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;9766   ; el pozo (9DB0)
	add hl,de			;9769   ; la fila
	add hl,bc			;976a
	ld (hl),a			;976b
	inc bc			;976c
	jp L_974E		;976d
L_9770:
	ld hl,(0a002h)		;9770   ; 0xA002 fila (parpadea_filas)
	add hl,hl			;9773   ; fila * 2
	ld e,l			;9774   ; DE = HL
	ld d,h			;9775
	add hl,hl			;9776   ; * 4
	add hl,hl			;9777   ; * 8
	add hl,de			;9778   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;9779   ; el pozo (9DB0)
	add hl,de			;977c   ; la fila
	ld c,l			;977d   ; BC = HL
	ld b,h			;977e
	ld hl,(0a002h)		;977f   ; 0xA002 fila (parpadea_filas)
	ex de,hl			;9782
	ld hl,(0a002h)		;9783   ; 0xA002 fila (parpadea_filas)
	call repinta		;9786   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
	jp L_972C		;9789
llena_pozo:		; Llena el pozo (filas 2 a 0x17) con el color HL y lo repinta: el fin de una vida (2) y el borrado (0)
	ld (0a00ch),hl		;978c   ; 0xA00C color (llena_pozo)
	ld hl,00002h		;978f
	ld (0a00ah),hl		;9792   ; 0xA00A fila (llena_pozo)
L_9795:
	ld hl,(0a00ah)		;9795   ; 0xA00A fila (llena_pozo)
	ex de,hl			;9798
	ld hl,00017h		;9799
	call c_cmp		;979c   ; c_cmp: Compara HL con DE con signo
	ret c			;979f
	ld bc,00000h		;97a0
L_97A3:
	ld l,c			;97a3   ; HL = BC
	ld h,b			;97a4
	ld de,0000ah		;97a5
	call c_cmp		;97a8   ; c_cmp: Compara HL con DE con signo
	jp nc,L_97C5		;97ab
	ld hl,(0a00ch)		;97ae   ; 0xA00C color (llena_pozo)
	ld a,l			;97b1
	ld hl,(0a00ah)		;97b2   ; 0xA00A fila (llena_pozo)
	add hl,hl			;97b5   ; fila * 2
	ld e,l			;97b6   ; DE = HL
	ld d,h			;97b7
	add hl,hl			;97b8   ; * 4
	add hl,hl			;97b9   ; * 8
	add hl,de			;97ba   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;97bb   ; el pozo (9DB0)
	add hl,de			;97be   ; la fila
	add hl,bc			;97bf
	ld (hl),a			;97c0
	inc bc			;97c1
	jp L_97A3		;97c2
L_97C5:
	ld hl,(0a00ah)		;97c5   ; 0xA00A fila (llena_pozo)
	add hl,hl			;97c8   ; fila * 2
	ld e,l			;97c9   ; DE = HL
	ld d,h			;97ca
	add hl,hl			;97cb   ; * 4
	add hl,hl			;97cc   ; * 8
	add hl,de			;97cd   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;97ce   ; el pozo (9DB0)
	add hl,de			;97d1   ; la fila
	ld c,l			;97d2   ; BC = HL
	ld b,h			;97d3
	ld hl,(0a00ah)		;97d4   ; 0xA00A fila (llena_pozo)
	ex de,hl			;97d7
	ld hl,(0a00ah)		;97d8   ; 0xA00A fila (llena_pozo)
	call repinta		;97db   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
	ld hl,(0a00ah)		;97de   ; 0xA00A fila (llena_pozo)
	inc hl			;97e1
	ld (0a00ah),hl		;97e2   ; 0xA00A fila (llena_pozo)
	jp L_9795		;97e5
pinta_pieza:		; Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color del argumento (0 la borra): en pantalla X + 2, Y - 1
	ld (0a010h),hl		;97e8   ; 0xA010 X (pinta_pieza)
	ex de,hl			;97eb
	ld (0a00eh),hl		;97ec   ; 0xA00E Y (pinta_pieza)
	call c_lee_arg4		;97ef   ; c_lee_arg4: HL = la palabra de la pila 4 bytes por encima
	push hl			;97f2
	ld hl,(0a00eh)		;97f3   ; 0xA00E Y (pinta_pieza)
	dec hl			;97f6
	ex de,hl			;97f7
	ld hl,(0a010h)		;97f8   ; 0xA010 X (pinta_pieza)
	inc hl			;97fb
	inc hl			;97fc
	call pinta_dibujo		;97fd   ; pinta_dibujo: Pinta un dibujo de 4 x 4 (BC) de bloques HL en la casilla (DE, pila)
	pop bc			;9800   ; quita de la pila el argumento que se le paso
	ret			;9801
repinta:		; Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15 de la pantalla
	ld (0a012h),hl		;9802   ; 0xA012 primera fila (repinta)
	dec hl			;9805
	dec hl			;9806
	inc h			;9807   ; HL negativo?
	dec h			;9808
	jp p,L_9812		;9809
	ld hl,00000h		;980c
	jp L_9817		;980f
L_9812:
	ld hl,(0a012h)		;9812   ; 0xA012 primera fila (repinta)
	dec hl			;9815
	dec hl			;9816
L_9817:
	ld (0a012h),hl		;9817   ; 0xA012 primera fila (repinta)
	ld l,e			;981a   ; HL = DE
	ld h,d			;981b
	dec hl			;981c
	dec hl			;981d
	inc h			;981e   ; HL negativo?
	dec h			;981f
	jp p,L_9829		;9820
	ld hl,00000h		;9823
	jp L_982D		;9826
L_9829:
	ld l,e			;9829   ; HL = DE
	ld h,d			;982a
	dec hl			;982b
	dec hl			;982c
L_982D:
	ex de,hl			;982d
	ld hl,00015h		;982e
	call c_cmp		;9831   ; c_cmp: Compara HL con DE con signo
	jp nc,L_983D		;9834
	ld hl,00015h		;9837
	jp L_983F		;983a
L_983D:
	ld l,e			;983d   ; HL = DE
	ld h,d			;983e
L_983F:
	ex de,hl			;983f
	ld hl,(0a012h)		;9840   ; 0xA012 primera fila (repinta)
	jp pinta_filas		;9843   ; pinta_filas: Pinta las filas del pozo de HL a DE desde BC
guion_empieza:		; Empieza a grabar el guion de demostracion de la ronda HL (el 0 o el 1): ronda y fase en cifras, las filas de basura casilla a casilla y "N"
	ld (0a01ch),hl		;9846   ; 0xA01C ronda (guion_empieza)
	ex de,hl			;9849
	ld (0a01ah),hl		;984a   ; 0xA01A fase (guion_empieza)
	ld hl,(0a01ch)		;984d   ; 0xA01C ronda (guion_empieza)
	ld de,00002h		;9850
	call c_cmp		;9853   ; c_cmp: Compara HL con DE con signo
	jp c,L_985F		;9856
	ld bc,00001h		;9859
	jp L_9864		;985c
L_985F:
	ld hl,(0a01ch)		;985f   ; 0xA01C ronda (guion_empieza)
	ld c,l			;9862   ; BC = HL
	ld b,h			;9863
L_9864:
	push bc			;9864
	ld l,c			;9865   ; HL = BC
	ld h,b			;9866
	ld de,001f4h		;9867
	call c_mul		;986a   ; c_mul: Multiplicacion
	ld de,08662h		;986d
	add hl,de			;9870
	ex de,hl			;9871   ; la cifra de la ronda
	ld hl,(0a01ch)		;9872   ; 0xA01C ronda (guion_empieza)
	ld a,l			;9875
	add a,030h		;9876
	ld (de),a			;9878
	pop bc			;9879
	push bc			;987a
	ld l,c			;987b   ; HL = BC
	ld h,b			;987c
	ld de,001f4h		;987d
	call c_mul		;9880   ; c_mul: Multiplicacion
	ld de,08662h		;9883
	add hl,de			;9886
	inc hl			;9887
	ex de,hl			;9888   ; la de la fase
	ld hl,(0a01ah)		;9889   ; 0xA01A fase (guion_empieza)
	ld a,l			;988c
	add a,030h		;988d
	ld (de),a			;988f
	ld hl,00002h		;9890
	ld (0a014h),hl		;9893   ; 0xA014 largo del guion
	ld hl,(0a01ch)		;9896   ; desde la primera fila de basura (0x17 - 84BE[ronda])
	add hl,hl			;9899
	ld de,084beh		;989a
	add hl,de			;989d
	ld e,(hl)			;989e   ; DE = la palabra de (HL)
	inc hl			;989f
	ld d,(hl)			;98a0
	ld hl,00017h		;98a1
	ld a,l			;98a4
	sub e			;98a5
	ld l,a			;98a6
	ld a,h			;98a7
	sbc a,d			;98a8
	ld h,a			;98a9
	ld (0a016h),hl		;98aa   ; 0xA016 fila (guion_empieza)
	pop bc			;98ad
L_98AE:
	ld hl,(0a016h)		;98ae   ; 0xA016 fila (guion_empieza)
	ld de,00017h		;98b1
	call c_cmp		;98b4   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9912		;98b7
	ld hl,00000h		;98ba
	ld (0a018h),hl		;98bd   ; 0xA018 columna (guion_empieza)
L_98C0:
	ld hl,(0a018h)		;98c0   ; 0xA018 columna (guion_empieza)
	ld de,0000ah		;98c3
	call c_cmp		;98c6   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9908		;98c9
	push bc			;98cc
	ld l,c			;98cd   ; HL = BC
	ld h,b			;98ce
	ld de,001f4h		;98cf
	call c_mul		;98d2   ; c_mul: Multiplicacion
	ld de,08662h		;98d5
	add hl,de			;98d8
	ex de,hl			;98d9
	ld hl,(0a014h)		;98da   ; (cartucho) cada casilla en cifra (0 vacia, 1-7 color)
	add hl,de			;98dd
	ld c,l			;98de   ; BC = HL
	ld b,h			;98df
	ld hl,(0a016h)		;98e0   ; 0xA016 fila (guion_empieza)
	add hl,hl			;98e3   ; fila * 2
	ld e,l			;98e4   ; DE = HL
	ld d,h			;98e5
	add hl,hl			;98e6   ; * 4
	add hl,hl			;98e7   ; * 8
	add hl,de			;98e8   ; fila * 10: 10 casillas por fila
	ld de,09dbah		;98e9   ; el pozo desde la fila 1
	add hl,de			;98ec   ; la fila
	ex de,hl			;98ed
	ld hl,(0a018h)		;98ee   ; 0xA018 columna (guion_empieza)
	add hl,de			;98f1
	ld a,(hl)			;98f2
	add a,030h		;98f3
	ld (bc),a			;98f5
	ld hl,(0a018h)		;98f6   ; 0xA018 columna (guion_empieza)
	inc hl			;98f9
	ld (0a018h),hl		;98fa   ; 0xA018 columna (guion_empieza)
	ld hl,(0a014h)		;98fd   ; 0xA014 largo del guion
	inc hl			;9900
	ld (0a014h),hl		;9901   ; 0xA014 largo del guion
	pop bc			;9904
	jp L_98C0		;9905
L_9908:
	ld hl,(0a016h)		;9908   ; 0xA016 fila (guion_empieza)
	inc hl			;990b
	ld (0a016h),hl		;990c   ; 0xA016 fila (guion_empieza)
	jp L_98AE		;990f
L_9912:
	ld l,c			;9912   ; fin de la cadena
	ld h,b			;9913
	ld de,001f4h		;9914
	call c_mul		;9917   ; c_mul: Multiplicacion
	ld de,08662h		;991a
	add hl,de			;991d
	ex de,hl			;991e
	ld hl,(0a014h)		;991f   ; 0xA014 largo del guion
	add hl,de			;9922
	ld (hl),000h		;9923
	ld bc,00001h		;9925   ; y "N"
	ld hl,(0a01ch)		;9928   ; 0xA01C ronda (guion_empieza)
	ex de,hl			;992b
	ld hl,09932h		;992c
	jp guion_anade		;992f   ; guion_anade: Anade el texto HL al guion de demostracion de la ronda DE (0 o 1

; ----------------------------------------------------------------------
; DATOS guion_n: "N": fin de la cabecera del guion
;   0x9932..0x9934  (2 bytes)
DATA_guion_n:
	defb 04eh,000h	; 9932

; ======================================================================
; CODIGO 0x9934..0x9db0  (1148 bytes)
; ======================================================================


guion_anade:		; (cartucho) Anade el texto HL al guion de demostracion de la ronda DE (0 o 1; -1 ninguno) si cabe (500 bytes cada guion). Asi la demostracion pasa a ser la ultima partida jugada
	ld (0a024h),hl		;9934   ; 0xA024 texto
	ex de,hl			;9937
	ld (0a022h),hl		;9938   ; 0xA022 ronda del guion
	ld l,c			;993b   ; HL = BC
	ld h,b			;993c
	ld (0a020h),hl		;993d   ; 0xA020 largo del texto
	ld hl,(0a022h)		;9940   ; 0xA022 ronda del guion
	ld a,l			;9943
	and h			;9944
	inc a			;9945
	jp z,L_9967		;9946
	ld hl,(0a022h)		;9949   ; 0xA022 ronda del guion
	ld de,00002h		;994c
	call c_cmp		;994f   ; c_cmp: Compara HL con DE con signo
	jp c,L_995E		;9952
	ld hl,00001h		;9955
	ld (0a01eh),hl		;9958   ; 0xA01E guion (0 o 1)
	jp L_996D		;995b
L_995E:
	ld hl,(0a022h)		;995e   ; 0xA022 ronda del guion
	ld (0a01eh),hl		;9961   ; 0xA01E guion (0 o 1)
	jp L_996D		;9964
L_9967:
	ld hl,00000h		;9967
	ld (0a01eh),hl		;996a   ; 0xA01E guion (0 o 1)
L_996D:
	ld hl,(0a022h)		;996d   ; (cartucho) cabe: longitud + BC < 500
	ld a,l			;9970
	and h			;9971
	inc a			;9972
	jp z,L_99B3		;9973
	ld de,001f4h		;9976
	ld hl,(0a020h)		;9979   ; 0xA020 largo del texto
	ld a,e			;997c   ; HL = DE - HL
	sub l			;997d
	ld l,a			;997e
	ld a,d			;997f
	sbc a,h			;9980
	ld h,a			;9981
	push hl			;9982
	ld hl,(0a01eh)		;9983   ; 0xA01E guion (0 o 1)
	ld de,001f4h		;9986
	call c_mul		;9989   ; c_mul: Multiplicacion
	ld de,08662h		;998c
	add hl,de			;998f
	call c_strlen		;9990   ; c_strlen: strlen(HL)
	pop de			;9993   ; quita de la pila el argumento que se le paso
	call c_cmp		;9994   ; c_cmp: Compara HL con DE con signo
	jp nc,L_99B3		;9997
	ld hl,(0a024h)		;999a   ; 0xA024 texto
	push hl			;999d
	ld hl,(0a01eh)		;999e   ; 0xA01E guion (0 o 1)
	ld de,001f4h		;99a1
	call c_mul		;99a4   ; c_mul: Multiplicacion
	ld de,08662h		;99a7
	add hl,de			;99aa
	pop de			;99ab
	call c_strcat		;99ac   ; strcat
	ld hl,00001h		;99af
	ret			;99b2
L_99B3:
	ld hl,00000h		;99b3
	ret			;99b6
pozo_nuevo:		; (cartucho) El pozo de la fase: si es nueva (DE = 1), HL filas de basura abajo, cada una con 3 a 7 casillas al azar de color al azar; si no (una fase superada), el pozo que quedo al acabar la anterior (copia en 9EA0)
	ld (0a032h),hl		;99b7   ; 0xA032 filas de basura
	push de			;99ba
	ld de,00018h		;99bb
	ld hl,(0a032h)		;99be   ; 0xA032 filas de basura
	ld a,e			;99c1   ; HL = DE - HL
	sub l			;99c2
	ld l,a			;99c3
	ld a,d			;99c4
	sbc a,h			;99c5
	ld h,a			;99c6
	ld (0a026h),hl		;99c7   ; 0xA026 primera fila de basura
	ld bc,00004h		;99ca
L_99CD:
	ld hl,00017h		;99cd
	call c_cmp_bc		;99d0   ; c_cmp_bc: Compara HL con BC con signo
	jp c,L_9A60		;99d3
	push bc			;99d6
	ld hl,00005h		;99d7   ; casillas de la fila: rand(5) + 3
	call rand_suelto		;99da   ; rand: rand(HL) del juego
	inc hl			;99dd
	inc hl			;99de
	inc hl			;99df
	ld (0a02eh),hl		;99e0   ; 0xA02E casillas que faltan
	ld hl,00009h		;99e3   ; de la columna 9 a la 0
	ld (0a030h),hl		;99e6   ; 0xA030 columna
	pop bc			;99e9
L_99EA:
	ld hl,(0a030h)		;99ea   ; 0xA030 columna
	inc h			;99ed   ; HL negativo?
	dec h			;99ee
	jp m,L_9A5C		;99ef
	push bc			;99f2
	ld hl,00000h		;99f3
	ld (0a02ch),hl		;99f6   ; 0xA02C color
	ld hl,(0a026h)		;99f9   ; 0xA026 primera fila de basura
	ex de,hl			;99fc
	ld l,c			;99fd   ; HL = BC
	ld h,b			;99fe
	call c_cmp		;99ff   ; c_cmp: Compara HL con DE con signo
	jp c,L_9A3B		;9a02
	ld hl,(0a02eh)		;9a05   ; 0xA02E casillas que faltan
	ex de,hl			;9a08
	ld hl,(0a030h)		;9a09   ; 0xA030 columna
	call c_cmp		;9a0c   ; c_cmp: Compara HL con DE con signo
	jp c,L_9A2A		;9a0f
	ld hl,00002h		;9a12   ; si quedan mas casillas que columnas, a la fuerza; si no, a cara o cruz
	call rand_suelto		;9a15   ; rand: rand(HL) del juego
	ld a,l			;9a18   ; HL = 0?
	or h			;9a19
	jp z,L_9A3B		;9a1a
	ld hl,(0a02eh)		;9a1d   ; 0xA02E casillas que faltan
	ex de,hl			;9a20
	ld hl,00000h		;9a21
	call c_cmp		;9a24   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9A3B		;9a27
L_9A2A:
	ld hl,00007h		;9a2a   ; color: rand(7) + 1
	call rand_suelto		;9a2d   ; rand: rand(HL) del juego
	inc hl			;9a30
	ld (0a02ch),hl		;9a31   ; 0xA02C color
	ld hl,(0a02eh)		;9a34   ; 0xA02E casillas que faltan
	dec hl			;9a37
	ld (0a02eh),hl		;9a38   ; 0xA02E casillas que faltan
L_9A3B:
	pop bc			;9a3b
	ld hl,(0a02ch)		;9a3c   ; 0xA02C color
	ld a,l			;9a3f
	ld l,c			;9a40   ; HL = BC
	ld h,b			;9a41
	add hl,hl			;9a42   ; fila * 2
	ld e,l			;9a43   ; DE = HL
	ld d,h			;9a44
	add hl,hl			;9a45   ; * 4
	add hl,hl			;9a46   ; * 8
	add hl,de			;9a47   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;9a48   ; el pozo (9DB0)
	add hl,de			;9a4b   ; la fila
	ex de,hl			;9a4c
	ld hl,(0a030h)		;9a4d   ; 0xA030 columna
	add hl,de			;9a50
	ld (hl),a			;9a51
	ld hl,(0a030h)		;9a52   ; 0xA030 columna
	dec hl			;9a55
	ld (0a030h),hl		;9a56   ; 0xA030 columna
	jp L_99EA		;9a59
L_9A5C:
	inc bc			;9a5c
	jp L_99CD		;9a5d
L_9A60:
	pop de			;9a60
	ld a,e			;9a61
	or d			;9a62
	ret nz			;9a63
	ld hl,00000h		;9a64   ; fase seguida: busca la primera fila no vacia de la copia
	ld (0a028h),hl		;9a67   ; 0xA028 casilla (pozo_nuevo)
	ld hl,00004h		;9a6a
	ld (0a02ah),hl		;9a6d   ; 0xA02A fila (pozo_nuevo)
L_9A70:
	ld hl,(0a02ah)		;9a70   ; 0xA02A fila (pozo_nuevo)
	ex de,hl			;9a73
	ld hl,(0a026h)		;9a74   ; 0xA026 primera fila de basura
	call c_cmp		;9a77   ; c_cmp: Compara HL con DE con signo
	jp c,L_9ABA		;9a7a
	ld hl,(0a028h)		;9a7d   ; 0xA028 casilla (pozo_nuevo)
	ld a,l			;9a80   ; HL = 0?
	or h			;9a81
	jp nz,L_9ABA		;9a82
	ld bc,00000h		;9a85
L_9A88:
	ld l,c			;9a88   ; HL = BC
	ld h,b			;9a89
	ld de,0000ah		;9a8a
	call c_cmp		;9a8d   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9AB0		;9a90
	ld hl,(0a02ah)		;9a93   ; 0xA02A fila (pozo_nuevo)
	add hl,hl			;9a96   ; fila * 2
	ld e,l			;9a97   ; DE = HL
	ld d,h			;9a98
	add hl,hl			;9a99   ; * 4
	add hl,hl			;9a9a   ; * 8
	add hl,de			;9a9b   ; fila * 10: 10 casillas por fila
	ld de,09ea0h		;9a9c   ; la copia del pozo (9EA0)
	add hl,de			;9a9f   ; la fila
	add hl,bc			;9aa0
	ld l,(hl)			;9aa1
	ld h,000h		;9aa2
	ld (0a028h),hl		;9aa4   ; 0xA028 casilla (pozo_nuevo)
	ld a,l			;9aa7   ; HL = 0?
	or h			;9aa8
	jp nz,L_9AB0		;9aa9
	inc bc			;9aac
	jp L_9A88		;9aad
L_9AB0:
	ld hl,(0a02ah)		;9ab0   ; 0xA02A fila (pozo_nuevo)
	inc hl			;9ab3
	ld (0a02ah),hl		;9ab4   ; 0xA02A fila (pozo_nuevo)
	jp L_9A70		;9ab7
L_9ABA:
	ld hl,(0a026h)		;9aba   ; y la copia al pozo
	ld c,l			;9abd   ; BC = HL
	ld b,h			;9abe
	ld hl,(0a02ah)		;9abf   ; 0xA02A fila (pozo_nuevo)
	dec hl			;9ac2
	ld (0a02ah),hl		;9ac3   ; 0xA02A fila (pozo_nuevo)
L_9AC6:
	ld hl,00017h		;9ac6
	call c_cmp_bc		;9ac9   ; c_cmp_bc: Compara HL con BC con signo
	ret c			;9acc
	ld hl,(0a02ah)		;9acd   ; 0xA02A fila (pozo_nuevo)
	ex de,hl			;9ad0
	ld hl,00017h		;9ad1
	call c_cmp		;9ad4   ; c_cmp: Compara HL con DE con signo
	ret c			;9ad7
	ld hl,00000h		;9ad8
	ld (0a030h),hl		;9adb   ; 0xA030 columna
L_9ADE:
	ld hl,(0a030h)		;9ade   ; 0xA030 columna
	ld de,0000ah		;9ae1
	call c_cmp		;9ae4   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9B19		;9ae7
	ld hl,(0a02ah)		;9aea   ; 0xA02A fila (pozo_nuevo)
	add hl,hl			;9aed   ; fila * 2
	ld e,l			;9aee   ; DE = HL
	ld d,h			;9aef
	add hl,hl			;9af0   ; * 4
	add hl,hl			;9af1   ; * 8
	add hl,de			;9af2   ; fila * 10: 10 casillas por fila
	ld de,09ea0h		;9af3   ; la copia del pozo (9EA0)
	add hl,de			;9af6   ; la fila
	ex de,hl			;9af7
	ld hl,(0a030h)		;9af8   ; 0xA030 columna
	add hl,de			;9afb
	ld a,(hl)			;9afc
	ld l,c			;9afd   ; HL = BC
	ld h,b			;9afe
	add hl,hl			;9aff   ; fila * 2
	ld e,l			;9b00   ; DE = HL
	ld d,h			;9b01
	add hl,hl			;9b02   ; * 4
	add hl,hl			;9b03   ; * 8
	add hl,de			;9b04   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;9b05   ; el pozo (9DB0)
	add hl,de			;9b08   ; la fila
	ex de,hl			;9b09
	ld hl,(0a030h)		;9b0a   ; 0xA030 columna
	add hl,de			;9b0d
	ld (hl),a			;9b0e
	ld hl,(0a030h)		;9b0f   ; 0xA030 columna
	inc hl			;9b12
	ld (0a030h),hl		;9b13   ; 0xA030 columna
	jp L_9ADE		;9b16
L_9B19:
	inc bc			;9b19
	ld hl,(0a02ah)		;9b1a   ; 0xA02A fila (pozo_nuevo)
	inc hl			;9b1d
	ld (0a02ah),hl		;9b1e   ; 0xA02A fila (pozo_nuevo)
	jp L_9AC6		;9b21
pozo_guarda:		; Copia el pozo (filas 4 a 0x17) en 9EA0: lo que se repone al empezar la fase siguiente
	ld bc,00004h		;9b24
L_9B27:
	ld hl,00017h		;9b27
	call c_cmp_bc		;9b2a   ; c_cmp_bc: Compara HL con BC con signo
	ret c			;9b2d
	ld hl,00000h		;9b2e
	ld (0a034h),hl		;9b31   ; 0xA034 columna (pozo_guarda)
L_9B34:
	ld hl,(0a034h)		;9b34   ; 0xA034 columna (pozo_guarda)
	ld de,0000ah		;9b37
	call c_cmp		;9b3a   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9B6E		;9b3d
	ld l,c			;9b40   ; HL = BC
	ld h,b			;9b41
	add hl,hl			;9b42   ; fila * 2
	ld e,l			;9b43   ; DE = HL
	ld d,h			;9b44
	add hl,hl			;9b45   ; * 4
	add hl,hl			;9b46   ; * 8
	add hl,de			;9b47   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;9b48   ; el pozo (9DB0)
	add hl,de			;9b4b   ; la fila
	ex de,hl			;9b4c
	ld hl,(0a034h)		;9b4d   ; 0xA034 columna (pozo_guarda)
	add hl,de			;9b50
	ld a,(hl)			;9b51
	ld l,c			;9b52   ; HL = BC
	ld h,b			;9b53
	add hl,hl			;9b54   ; fila * 2
	ld e,l			;9b55   ; DE = HL
	ld d,h			;9b56
	add hl,hl			;9b57   ; * 4
	add hl,hl			;9b58   ; * 8
	add hl,de			;9b59   ; fila * 10: 10 casillas por fila
	ld de,09ea0h		;9b5a   ; la copia del pozo (9EA0)
	add hl,de			;9b5d   ; la fila
	ex de,hl			;9b5e
	ld hl,(0a034h)		;9b5f   ; 0xA034 columna (pozo_guarda)
	add hl,de			;9b62
	ld (hl),a			;9b63
	ld hl,(0a034h)		;9b64   ; 0xA034 columna (pozo_guarda)
	inc hl			;9b67
	ld (0a034h),hl		;9b68   ; 0xA034 columna (pozo_guarda)
	jp L_9B34		;9b6b
L_9B6E:
	inc bc			;9b6e
	jp L_9B27		;9b6f
demostracion:		; (cartucho) Juega el guion HL: ronda, fase y basura de la cabecera; luego cada letra con las mismas rutinas del juego (T girar, L/R mover, D dejar caer, + bajar, S fijar, cifras pieza nueva, N repintar, X fin). Para y vuelve 1 si se pulsa algo
	ld (0a03eh),hl		;9b72   ; 0xA03E puntero del guion
	ld hl,00000h		;9b75
	call pantalla_partida		;9b78   ; pantalla_partida: Pone la pantalla de la partida (si no estaba
	ld bc,00000h		;9b7b   ; el pozo vacio
	push bc			;9b7e
	ld de,00001h		;9b7f
	ld hl,00000h		;9b82
	call pozo_nuevo		;9b85   ; pozo_nuevo: El pozo de la fase
	ld hl,(0a03eh)		;9b88   ; la cifra de la ronda
	ld a,(hl)			;9b8b
	inc hl			;9b8c
	ld (0a03eh),hl		;9b8d   ; 0xA03E puntero del guion
	add a,0d0h		;9b90
	ld l,a			;9b92
	ld h,000h		;9b93
	ld c,l			;9b95   ; BC = HL
	ld b,h			;9b96
	push bc			;9b97
	ld hl,(0a03eh)		;9b98   ; la de la fase
	ld a,(hl)			;9b9b
	inc hl			;9b9c
	ld (0a03eh),hl		;9b9d   ; 0xA03E puntero del guion
	add a,0d0h		;9ba0
	ld l,a			;9ba2
	ld h,000h		;9ba3
	ld e,l			;9ba5   ; DE = HL
	ld d,h			;9ba6
	ld l,c			;9ba7   ; HL = BC
	ld h,b			;9ba8
	call marcador_ronda		;9ba9   ; ronda y fase en pantalla
	pop hl			;9bac
	add hl,hl			;9bad
	ld de,084beh		;9bae
	add hl,de			;9bb1
	ld e,(hl)			;9bb2   ; DE = la palabra de (HL)
	inc hl			;9bb3
	ld d,(hl)			;9bb4
	ld hl,00017h		;9bb5
	ld a,l			;9bb8
	sub e			;9bb9
	ld l,a			;9bba
	ld a,h			;9bbb
	sbc a,d			;9bbc
	ld h,a			;9bbd
	ld (0a036h),hl		;9bbe   ; 0xA036 Y (demostracion)
	pop bc			;9bc1
L_9BC2:
	ld hl,(0a03eh)		;9bc2   ; la basura de la cabecera, hasta la N
	ld a,(hl)			;9bc5
	cp 04eh		;9bc6
	jp z,L_9C17		;9bc8
	ld hl,(0a036h)		;9bcb   ; 0xA036 Y (demostracion)
	ld de,00017h		;9bce
	call c_cmp		;9bd1   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9C17		;9bd4
	ld hl,(0a036h)		;9bd7   ; 0xA036 Y (demostracion)
	inc hl			;9bda
	ld (0a036h),hl		;9bdb   ; 0xA036 Y (demostracion)
	ld hl,00000h		;9bde
	ld (0a038h),hl		;9be1   ; 0xA038 X (demostracion)
L_9BE4:
	ld hl,(0a038h)		;9be4   ; 0xA038 X (demostracion)
	ld de,0000ah		;9be7
	call c_cmp		;9bea   ; c_cmp: Compara HL con DE con signo
	jp nc,L_9BC2		;9bed
	ld hl,(0a03eh)		;9bf0   ; 0xA03E puntero del guion
	ld a,(hl)			;9bf3
	inc hl			;9bf4
	ld (0a03eh),hl		;9bf5   ; 0xA03E puntero del guion
	add a,0d0h		;9bf8
	ld hl,(0a036h)		;9bfa   ; 0xA036 Y (demostracion)
	add hl,hl			;9bfd   ; fila * 2
	ld e,l			;9bfe   ; DE = HL
	ld d,h			;9bff
	add hl,hl			;9c00   ; * 4
	add hl,hl			;9c01   ; * 8
	add hl,de			;9c02   ; fila * 10: 10 casillas por fila
	ld de,09db0h		;9c03   ; el pozo (9DB0)
	add hl,de			;9c06   ; la fila
	ex de,hl			;9c07
	ld hl,(0a038h)		;9c08   ; 0xA038 X (demostracion)
	add hl,de			;9c0b
	ld (hl),a			;9c0c
	ld hl,(0a038h)		;9c0d   ; 0xA038 X (demostracion)
	inc hl			;9c10
	ld (0a038h),hl		;9c11   ; 0xA038 X (demostracion)
	jp L_9BE4		;9c14
L_9C17:
	ld hl,(0a03eh)		;9c17   ; una letra del guion
	ld a,(hl)			;9c1a
	inc hl			;9c1b
	ld (0a03eh),hl		;9c1c   ; 0xA03E puntero del guion
	cp 054h		;9c1f   ; T
	jp z,L_9C4E		;9c21
	cp 04ch		;9c24   ; L
	jp z,L_9C6F		;9c26
	cp 052h		;9c29   ; R
	jp z,L_9C95		;9c2b
	cp 044h		;9c2e   ; D
	jp z,L_9CBB		;9c30
	cp 02bh		;9c33   ; +
	jp z,L_9CDC		;9c35
	or a			;9c38   ; 0: fin
	jp z,L_9D01		;9c39
	cp 058h		;9c3c   ; X: fin
	jp z,L_9D01		;9c3e
	cp 053h		;9c41   ; S
	jp z,L_9D07		;9c43
	cp 04eh		;9c46   ; N
	jp z,L_9D2E		;9c48
	jp L_9D3F		;9c4b   ; si no, una cifra: pieza nueva
L_9C4E:
	push bc			;9c4e   ; T: girar
	ld hl,0ffffh		;9c4f   ; 0xFFFF variable de pagina0_pon
	push hl			;9c52
	ld hl,(0a036h)		;9c53   ; 0xA036 Y (demostracion)
	push hl			;9c56
	ld hl,(0a038h)		;9c57   ; 0xA038 X (demostracion)
	ld c,l			;9c5a   ; BC = HL
	ld b,h			;9c5b
	ld hl,(0a03ah)		;9c5c   ; 0xA03A giro (demostracion)
	ex de,hl			;9c5f
	ld hl,(0a03ch)		;9c60   ; 0xA03C pieza (demostracion)
	call girar		;9c63   ; (cartucho) girar: Gira la pieza HL (giro DE + 1, de 3 a 0) si cabe en X BC, Y arg
	pop bc			;9c66   ; quita de la pila el argumento que se le paso
	pop bc			;9c67
	ld (0a03ah),hl		;9c68   ; 0xA03A giro (demostracion)
	pop bc			;9c6b
	jp L_9D87		;9c6c
L_9C6F:
	push bc			;9c6f   ; L: mover a la izquierda
	ld hl,0ffffh		;9c70   ; 0xFFFF variable de pagina0_pon
	push hl			;9c73
	ld hl,0ffffh		;9c74   ; 0xFFFF variable de pagina0_pon
	push hl			;9c77
	ld hl,(0a036h)		;9c78   ; 0xA036 Y (demostracion)
	push hl			;9c7b
	ld hl,(0a038h)		;9c7c   ; 0xA038 X (demostracion)
	ld c,l			;9c7f   ; BC = HL
	ld b,h			;9c80
	ld hl,(0a03ah)		;9c81   ; 0xA03A giro (demostracion)
	ex de,hl			;9c84
	ld hl,(0a03ch)		;9c85   ; 0xA03C pieza (demostracion)
	call mover		;9c88   ; (cartucho) mover: Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe
	pop bc			;9c8b   ; quita de la pila el argumento que se le paso
	pop bc			;9c8c
	pop bc			;9c8d
	ld (0a038h),hl		;9c8e   ; 0xA038 X (demostracion)
	pop bc			;9c91
	jp L_9D87		;9c92
L_9C95:
	push bc			;9c95   ; R: a la derecha
	ld hl,0ffffh		;9c96   ; 0xFFFF variable de pagina0_pon
	push hl			;9c99
	ld hl,00001h		;9c9a
	push hl			;9c9d
	ld hl,(0a036h)		;9c9e   ; 0xA036 Y (demostracion)
	push hl			;9ca1
	ld hl,(0a038h)		;9ca2   ; 0xA038 X (demostracion)
	ld c,l			;9ca5   ; BC = HL
	ld b,h			;9ca6
	ld hl,(0a03ah)		;9ca7   ; 0xA03A giro (demostracion)
	ex de,hl			;9caa
	ld hl,(0a03ch)		;9cab   ; 0xA03C pieza (demostracion)
	call mover		;9cae   ; (cartucho) mover: Mueve la pieza HL (giro DE, X BC, Y arg) DX = arg2 columnas si cabe
	pop bc			;9cb1   ; quita de la pila el argumento que se le paso
	pop bc			;9cb2
	pop bc			;9cb3
	ld (0a038h),hl		;9cb4   ; 0xA038 X (demostracion)
	pop bc			;9cb7
	jp L_9D87		;9cb8
L_9CBB:
	push bc			;9cbb   ; D: dejar caer
	ld hl,(0a036h)		;9cbc   ; 0xA036 Y (demostracion)
	push hl			;9cbf
	ld hl,(0a038h)		;9cc0   ; 0xA038 X (demostracion)
	ld c,l			;9cc3   ; BC = HL
	ld b,h			;9cc4
	ld hl,(0a03ah)		;9cc5   ; 0xA03A giro (demostracion)
	ex de,hl			;9cc8
	ld hl,(0a03ch)		;9cc9   ; 0xA03C pieza (demostracion)
	call dejar_caer		;9ccc   ; dejar_caer: Busca cuantas filas puede bajar la pieza (9426 fila a fila), sonido 3, la borra,
	pop bc			;9ccf   ; quita de la pila el argumento que se le paso
	ex de,hl			;9cd0
	ld hl,(0a036h)		;9cd1   ; 0xA036 Y (demostracion)
	add hl,de			;9cd4
	ld (0a036h),hl		;9cd5   ; 0xA036 Y (demostracion)
	pop bc			;9cd8
	jp L_9D87		;9cd9
L_9CDC:
	push bc			;9cdc   ; +: bajar una fila
	ld hl,0ffffh		;9cdd   ; 0xFFFF variable de pagina0_pon
	push hl			;9ce0
	ld hl,(0a036h)		;9ce1   ; 0xA036 Y (demostracion)
	push hl			;9ce4
	ld hl,(0a038h)		;9ce5   ; 0xA038 X (demostracion)
	ld c,l			;9ce8   ; BC = HL
	ld b,h			;9ce9
	ld hl,(0a03ah)		;9cea   ; 0xA03A giro (demostracion)
	ex de,hl			;9ced
	ld hl,(0a03ch)		;9cee   ; 0xA03C pieza (demostracion)
	call bajar		;9cf1   ; (cartucho) bajar: Baja la pieza una fila si cabe ("+" al guion) y vuelve 0
	pop bc			;9cf4   ; quita de la pila el argumento que se le paso
	pop bc			;9cf5
	ld hl,(0a036h)		;9cf6   ; 0xA036 Y (demostracion)
	inc hl			;9cf9
	ld (0a036h),hl		;9cfa   ; 0xA036 Y (demostracion)
	pop bc			;9cfd
	jp L_9D87		;9cfe
L_9D01:
	ld bc,00001h		;9d01   ; 0 o X: fin
	jp L_9D87		;9d04
L_9D07:
	push bc			;9d07   ; S: fijar
	ld hl,(0a036h)		;9d08   ; 0xA036 Y (demostracion)
	push hl			;9d0b
	ld hl,(0a038h)		;9d0c   ; 0xA038 X (demostracion)
	ld c,l			;9d0f   ; BC = HL
	ld b,h			;9d10
	ld hl,(0a03ah)		;9d11   ; 0xA03A giro (demostracion)
	ex de,hl			;9d14
	ld hl,(0a03ch)		;9d15   ; 0xA03C pieza (demostracion)
	add hl,hl			;9d18   ; pieza * 4
	add hl,hl			;9d19
	add hl,de			;9d1a   ; + giro: una de las 28 entradas
	add hl,hl			;9d1b   ; palabras
	ld de,0862ah		;9d1c   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;9d1f
	ld e,(hl)			;9d20   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;9d21
	ld d,(hl)			;9d22
	ld hl,(0a03ch)		;9d23   ; 0xA03C pieza (demostracion)
	call fija		;9d26   ; fija: Escribe la pieza (pieza + 1) en las casillas del pozo 9DB0 y repinta sus filas (
	pop bc			;9d29   ; quita de la pila el argumento que se le paso
	pop bc			;9d2a
	jp L_9D87		;9d2b
L_9D2E:
	push bc			;9d2e   ; N: repinta el pozo
	ld bc,09dd8h		;9d2f
	ld de,00017h		;9d32
	ld hl,00004h		;9d35
	call repinta		;9d38   ; repinta: Repinta las filas HL a DE del pozo (desde la direccion BC), recortadas a 0-0x15
	pop bc			;9d3b   ; quita de la pila el argumento que se le paso
	jp L_9D87		;9d3c
L_9D3F:
	push bc			;9d3f   ; una cifra: pieza nueva (y la siguiente cifra, su giro) en X 3, Y 4
	add a,0d0h		;9d40
	ld l,a			;9d42
	ld h,000h		;9d43
	ld (0a03ch),hl		;9d45   ; 0xA03C pieza (demostracion)
	ld hl,(0a03eh)		;9d48   ; 0xA03E puntero del guion
	ld a,(hl)			;9d4b
	inc hl			;9d4c
	ld (0a03eh),hl		;9d4d   ; 0xA03E puntero del guion
	add a,0d0h		;9d50
	ld l,a			;9d52
	ld h,000h		;9d53
	ld (0a03ah),hl		;9d55   ; 0xA03A giro (demostracion)
	ld hl,00003h		;9d58
	ld (0a038h),hl		;9d5b   ; 0xA038 X (demostracion)
	ld hl,00004h		;9d5e
	ld (0a036h),hl		;9d61   ; 0xA036 Y (demostracion)
	ld hl,(0a03ch)		;9d64   ; 0xA03C pieza (demostracion)
	inc hl			;9d67
	push hl			;9d68
	ld hl,(0a03ah)		;9d69   ; 0xA03A giro (demostracion)
	ex de,hl			;9d6c
	ld hl,(0a03ch)		;9d6d   ; 0xA03C pieza (demostracion)
	add hl,hl			;9d70   ; pieza * 4
	add hl,hl			;9d71
	add hl,de			;9d72   ; + giro: una de las 28 entradas
	add hl,hl			;9d73   ; palabras
	ld de,0862ah		;9d74   ; la tabla de dibujos de las piezas (7 x 4 giros)
	add hl,de			;9d77
	ld c,(hl)			;9d78   ; el dibujo de 4 x 4 de esa pieza con ese giro
	inc hl			;9d79
	ld b,(hl)			;9d7a
	ld hl,(0a036h)		;9d7b   ; 0xA036 Y (demostracion)
	ex de,hl			;9d7e
	ld hl,(0a038h)		;9d7f   ; 0xA038 X (demostracion)
	call pinta_pieza		;9d82   ; pinta_pieza: Pinta la pieza (dibujo BC) en la casilla X = HL, Y = DE del pozo con el color de
	pop bc			;9d85   ; quita de la pila el argumento que se le paso
	pop bc			;9d86
L_9D87:
	push bc			;9d87   ; entre letra y letra: una espera (6) y mira el teclado
	call tecla_alguna		;9d88   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	push hl			;9d8b
	ld hl,00006h		;9d8c
	call espera		;9d8f   ; espera: Espera ocupada
	pop hl			;9d92
	ld a,l			;9d93
	or h			;9d94
	call z,tecla_alguna		;9d95   ; tecla_alguna: L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	push hl			;9d98
	call lineas		;9d99   ; las lineas completas, como en la partida
	pop hl			;9d9c
	pop bc			;9d9d
	ld a,c			;9d9e   ; BC = 0?
	or b			;9d9f
	jp nz,L_9DA8		;9da0
	ld a,l			;9da3   ; HL = 0?
	or h			;9da4
	jp z,L_9C17		;9da5
L_9DA8:
	push hl			;9da8
	ld a,l			;9da9
	or h			;9daa
	call nz,L_6236		;9dab   ; una tecla: corta (6236)
	pop hl			;9dae
	ret			;9daf

; ----------------------------------------------------------------------
; DATOS pozo: El pozo: 24 filas (0-0x17) de 10 casillas; 0 vacia, 1-7 el color
;   (la pieza + 1, o uno al azar en la basura). Se juega de la fila 4 a la
;   0x17
;   0x9db0..0x9ea0  (240 bytes)
DATA_pozo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9db0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dc0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9dd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9de0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9df0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e70  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e80  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e90  ................

; ----------------------------------------------------------------------
; DATOS pozo_copia: La copia del pozo al acabar una fase (pozo_guarda), 24
;   filas de 10
;   0x9ea0..0x9f90  (240 bytes)
DATA_pozo_copia:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ea0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9eb0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ec0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ed0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ee0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ef0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f70  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f80  ................

; ----------------------------------------------------------------------
; DATOS vars_partida: Las variables de la partida (9F8E-9FC4:
;   tools/variables.py) y las de las funciones del pozo y del guion
;   (9FC6-A03E)
;   0x9f90..0xa040  (176 bytes)
DATA_vars_partida:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f90  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fa0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fb0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fc0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fe0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ff0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a000  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a010  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a020  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a030  ................

; ======================================================================
; CODIGO 0xa040..0xa110  (208 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Numeros a texto, presentacion, final y fundidos =====
; ----------------------------------------------------------------------
numero_texto:		; Escribe el numero BC en el texto DE: decimal de 5 cifras (H = 0) o hexadecimal de 4 (bit 2); quita los ceros de delante (bit 0 a 0) o los junta a la izquierda (bit 1)
	pop ix		;a040   ; IX = la direccion de vuelta
	ld b,h			;a042   ; BC = el numero
	ld c,l			;a043
	pop hl			;a044
	push ix		;a045
	ld ix,0fffdh		;a047   ; tres bytes en la pila: modo, destino
	add ix,sp		;a04b
	ld sp,ix		;a04d
	ld (ix+000h),c		;a04f   ; el modo (H)
	ld (ix+001h),e		;a052   ; el texto de destino
	ld (ix+002h),d		;a055
	push de			;a058
	pop iy		;a059
	bit 2,(ix+000h)		;a05b   ; bit 2: hexadecimal
	jr nz,L_A067		;a05f
	call a_decimal		;a061   ; si no, decimal
	jp L_A06A		;a064
L_A067:
	call a_hexa		;a067   ; a_hexa: "0" y 4 cifras hexadecimales de HL
L_A06A:
	ld (iy+001h),000h		;a06a   ; el 0 del final
	bit 0,(ix+000h)		;a06e   ; bit 0 a 0: ceros de delante a espacios
	call z,sin_ceros		;a072   ; sin_ceros: Cambia los ceros de delante por espacios (4 como mucho)
	bit 1,(ix+000h)		;a075   ; bit 1: a la izquierda
	call nz,a_la_izquierda		;a079   ; a_la_izquierda: Quita los espacios de delante corriendo el texto
	ld ix,00003h		;a07c   ; quita los tres bytes de la pila
	add ix,sp		;a080
	ld sp,ix		;a082
	ret			;a084
a_decimal:		; Las 5 cifras decimales de HL (restando 10000, 1000, 100, 10)
	ld de,02710h		;a085
	call cifra		;a088   ; (cartucho) cifra: Cuantas veces cabe DE en HL
	ld de,003e8h		;a08b
	call cifra		;a08e   ; (cartucho) cifra: Cuantas veces cabe DE en HL
	ld de,00064h		;a091
	call cifra		;a094   ; (cartucho) cifra: Cuantas veces cabe DE en HL
	ld e,00ah		;a097
	call cifra		;a099   ; (cartucho) cifra: Cuantas veces cabe DE en HL
	ld a,030h		;a09c
	add a,l			;a09e
	ld (iy+000h),a		;a09f
	ret			;a0a2
a_hexa:		; "0" y 4 cifras hexadecimales de HL
	ld (iy+000h),030h		;a0a3
	inc iy		;a0a7
	ld de,01000h		;a0a9
	call cifra		;a0ac   ; (cartucho) cifra: Cuantas veces cabe DE en HL
	ld de,00100h		;a0af
	call cifra		;a0b2   ; (cartucho) cifra: Cuantas veces cabe DE en HL
	ld de,00010h		;a0b5
	call cifra		;a0b8   ; (cartucho) cifra: Cuantas veces cabe DE en HL
	ld b,l			;a0bb
	call cifra_pon		;a0bc   ; cifra_pon: La cifra B en texto (0-9, A-F)
	dec iy		;a0bf
	ret			;a0c1
cifra:		; (cartucho) Cuantas veces cabe DE en HL: una cifra
	ld b,000h		;a0c2
	xor a			;a0c4
L_A0C5:
	sbc hl,de		;a0c5
	jr c,L_A0CD		;a0c7
	inc b			;a0c9
	jp L_A0C5		;a0ca
L_A0CD:
	add hl,de			;a0cd
	call cifra_pon		;a0ce   ; cifra_pon: La cifra B en texto (0-9, A-F)
	ret			;a0d1
cifra_pon:		; La cifra B en texto (0-9, A-F)
	ld a,030h		;a0d2
	add a,b			;a0d4
	cp 03ah		;a0d5
	jr c,L_A0DB		;a0d7
	add a,007h		;a0d9
L_A0DB:
	ld (iy+000h),a		;a0db
	inc iy		;a0de
	ret			;a0e0
sin_ceros:		; Cambia los ceros de delante por espacios (4 como mucho)
	ld l,(ix+001h)		;a0e1
	ld h,(ix+002h)		;a0e4
	ld b,004h		;a0e7
L_A0E9:
	ld a,(hl)			;a0e9   ; un "0" de delante
	cp 030h		;a0ea
	jr nz,L_A0F3		;a0ec
	ld (hl),020h		;a0ee   ; a espacio
	inc hl			;a0f0
	djnz L_A0E9		;a0f1
L_A0F3:
	ret			;a0f3
a_la_izquierda:		; Quita los espacios de delante corriendo el texto
	ld l,(ix+001h)		;a0f4
	ld h,(ix+002h)		;a0f7
	ld b,004h		;a0fa
L_A0FC:
	ld a,(hl)			;a0fc   ; los espacios de delante
	cp 020h		;a0fd
	jr nz,L_A104		;a0ff
	inc hl			;a101
	djnz L_A0FC		;a102
L_A104:
	ld e,(ix+001h)		;a104   ; el texto corrido al principio (6 bytes)
	ld d,(ix+002h)		;a107
	ld bc,00006h		;a10a
	ldir		;a10d
	ret			;a10f

; ----------------------------------------------------------------------
; DATOS vars_a110: A110: una variable de A42F; A112: la tecla pulsada al
;   arrancar (prog:603C la copia de 0x0000, la que dejo el cargador): distinta
;   de 0 = la prueba de sonido
;   0xa110..0xa114  (4 bytes)
DATA_vars_a110:
	defb 000h,000h,001h,000h	; a110

; ======================================================================
; CODIGO 0xa114..0xa611  (1277 bytes)
; ======================================================================


L_A114:
	ret			;a114
L_A115:
	call musica_inicia		;a115   ; musica_inicia: Pone la musica
presentacion:		; (cambiada en el disco) (cartucho) La presentacion: la primera vez, los derechos (D929, 19 lineas); luego la imagen del titulo con su musica y los creditos pasando; si al encender habia una tecla, antes la prueba de sonido. Vuelve 1 si se pulsa algo
	ld hl,00000h		;a118
	ld (0a9b6h),hl		;a11b
	jp L_A128		;a11e
L_A121:
	ld hl,(0a9b6h)		;a121
	inc hl			;a124
	ld (0a9b6h),hl		;a125
L_A128:
	ld de,(0a9b6h)		;a128
	ld hl,0000bh		;a12c
	call L_BB70		;a12f   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_A14B		;a132
	ld hl,00000h		;a135
	ld de,(06110h)		;a138   ; (cartucho) 0x6110 puntero a las cifras de la puntuacion (940A)
	push hl			;a13c
	push de			;a13d
	ld hl,(0a9b6h)		;a13e
	add hl,hl			;a141
	pop de			;a142
	add hl,de			;a143
	pop de			;a144
	ld (hl),e			;a145
	inc hl			;a146
	ld (hl),d			;a147
	jp L_A121		;a148
L_A14B:
	ld hl,00000h		;a14b
	call puntos_suma		;a14e   ; puntos_suma: Suma HL a la puntuacion
	ld hl,01000h		;a151
	ld (0a9c0h),hl		;a154
	call interrupcion_off		;a157   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	call interrupcion_on		;a15a   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ld hl,00000h		;a15d
	ld (0a9bch),hl		;a160
	ld (0a9beh),hl		;a163
	ld hl,(0a651h)		;a166
	ld a,h			;a169
	or l			;a16a
	jp z,presentacion_titulo		;a16b   ; presentacion_titulo: El titulo
	call fundido_salida		;a16e   ; fundido_salida: Para la musica y oscurece la paleta en 8 pasos hasta negro
	ld hl,00000h		;a171
	ld (0a651h),hl		;a174
	xor a			;a177
	call borra_pagina0		;a178   ; borra_pagina0: HMMV de toda la pagina 0 con el byte A (512 x 212 = 0x200 x 0xD4)
	ld hl,00000h		;a17b
	ld (0a9c2h),hl		;a17e
	jp L_A18B		;a181
L_A184:
	ld hl,(0a9c2h)		;a184
	inc hl			;a187
	ld (0a9c2h),hl		;a188
L_A18B:
	ld de,(0a9c2h)		;a18b   ; la linea de los derechos
	ld hl,00012h		;a18f   ; 18 lineas
	call L_BB70		;a192   ; hecho?
	jp c,L_A1BA		;a195
	ld hl,00000h		;a198   ; el color 0
	push hl			;a19b
	ld hl,(0a9c2h)		;a19c   ; la fila: la linea + 2
	inc hl			;a19f
	inc hl			;a1a0
	push hl			;a1a1
	ld hl,(0a653h)		;a1a2   ; la lista de las cadenas (A653)
	push hl			;a1a5
	ld hl,(0a9c2h)		;a1a6   ; la linea * 2: su puntero
	add hl,hl			;a1a9
	pop de			;a1aa
	add hl,de			;a1ab
	ld a,(hl)			;a1ac   ; HL = la palabra de (HL)
	inc hl			;a1ad
	ld h,(hl)			;a1ae
	ld l,a			;a1af
	ld de,00007h		;a1b0   ; la columna 7
	ex de,hl			;a1b3
	call texto7		;a1b4   ; a la pantalla, con letras de 7 puntos
	jp L_A184		;a1b7
L_A1BA:
	ld de,00000h		;a1ba   ; las lineas a la pagina escondida (HMMM de 0 a 0, 212 lineas)
	ld hl,00000h		;a1bd
	ld b,000h		;a1c0
	ld c,0d4h		;a1c2
	call hmmm_01		;a1c4   ; hmmm_01: HMMM (0xD0) copia un rectangulo de VRAM a VRAM
	ld hl,00000h		;a1c7   ; sin musica
	ld (0612ah),hl		;a1ca   ; 0x612A cancion
	ld hl,0a631h		;a1cd   ; con la paleta de la presentacion (A631)...
	call L_A573		;a1d0   ; ...se enciende
	ld hl,000c8h		;a1d3   ; un rato: 200 vueltas
	call espera_vueltas		;a1d6   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
presentacion_titulo:		; El titulo: la imagen (bloques 22-27) con la cancion 1 (TITLE); si al arrancar habia una tecla (A112), antes la prueba de sonido (77F4); luego los creditos
	ld hl,00001h		;a1d9   ; la cancion 1 (TITLE)
	ld (0612ah),hl		;a1dc   ; 0x612A cancion
	ld de,00006h		;a1df   ; 6 bloques...
	ld hl,00016h		;a1e2   ; ...desde el 22 (0x16)
	call imagen_rle_disco		;a1e5   ; la imagen del titulo a la VRAM
	call fundido_salida		;a1e8   ; a negro
	ld hl,(0a112h)		;a1eb   ; la tecla del arranque?
	ld a,h			;a1ee
	or l			;a1ef
	jp z,L_A20B		;a1f0
	ld hl,00000h		;a1f3   ; si: sin musica...
	ld (0612ah),hl		;a1f6   ; 0x612A cancion
	ld hl,0a631h		;a1f9   ; ...la paleta...
	call L_A573		;a1fc   ; fundido_entrada: Pone la musica de 612A, enciende la pantalla y lleva la paleta de trabajo hasta
	call L_77F4		;a1ff   ; ...y la prueba de sonido
	ld hl,00000h		;a202   ; ya no: la marca a 0
	ld (0a112h),hl		;a205
	jp L_A211		;a208
L_A20B:
	ld hl,0a631h		;a20b   ; se enciende con la paleta de la presentacion (A631)
	call L_A573		;a20e
L_A211:
	ld hl,00001h		;a211   ; el recuadro de los creditos: columna 1...
	push hl			;a214
	ld hl,00011h		;a215   ; ...fila 0x11...
	push hl			;a218
	ld de,0001eh		;a219   ; ...ancho 0x1E...
	ld hl,00003h		;a21c   ; ...alto 3 (A481 lo pasa a puntos: * 8 y * 10)
	call recuadro_letras		;a21f   ; recuadro_letras: Un recuadro alrededor de un trozo de pantalla dado en casillas de letras
	ld hl,00016h		;a222   ; la pantalla que hay puesta: la del bloque 22 (el titulo)
	ld (06128h),hl		;a225   ; 0x6128 pantalla puesta
	ld hl,00000h		;a228   ; la pagina 0
	ld (0a9b6h),hl		;a22b
	jp L_A238		;a22e
L_A231:
	ld hl,(0a9b6h)		;a231   ; la pagina siguiente
	inc hl			;a234
	ld (0a9b6h),hl		;a235
L_A238:
	ld de,(0a9b6h)		;a238   ; la pagina
	ld hl,00006h		;a23c   ; 7 paginas (0-6)
	call L_BB70		;a23f   ; hechas?
	jp c,L_A39F		;a242
	ld hl,00000h		;a245   ; el tono 0
	ld (0a9bah),hl		;a248
	jp L_A255		;a24b
L_A24E:
	ld hl,(0a9bah)		;a24e   ; el tono siguiente
	inc hl			;a251
	ld (0a9bah),hl		;a252
L_A255:
	ld de,(0a9bah)		;a255   ; el tono
	ld hl,00004h		;a259   ; 4 tonos (0-3): la pagina aparece
	call L_BB70		;a25c   ; hechos?
	jp c,L_A2D2		;a25f
	ld hl,00000h		;a262   ; la linea 0
	ld (0a9b8h),hl		;a265
	jp creditos_linea_entra		;a268   ; creditos_linea_entra: Pinta la linea A9B8 de la pagina A9B6 con el tono A9BA (aparece)
L_A26B:
	ld hl,(0a9b8h)		;a26b   ; la linea siguiente
	inc hl			;a26e
	ld (0a9b8h),hl		;a26f
creditos_linea_entra:		; Pinta la linea A9B8 de la pagina A9B6 con el tono A9BA (aparece): texto7 en la columna 1, fila 0x12 + linea
	ld hl,(0a9b8h)		;a272   ; la linea...
	push hl			;a275
	ld de,(0a83bh)		;a276   ; ...contra las lineas de la pagina (A83D + pagina)
	ld hl,(0a9b6h)		;a27a
	add hl,de			;a27d
	ld l,(hl)			;a27e
	ld h,000h		;a27f
	pop de			;a281
	call L_BB70		;a282   ; todas?
	jp c,L_A2BA		;a285
	ld hl,00001h		;a288   ; la columna 1
	push hl			;a28b
	ld de,00012h		;a28c   ; la fila: 0x12 + la linea
	ld hl,(0a9b8h)		;a28f
	add hl,de			;a292
	push hl			;a293
	ld hl,(0a846h)		;a294   ; la lista de las cadenas (A848)
	push hl			;a297
	ld de,(0a9bch)		;a298   ; la primera linea de la pagina (A9BC)...
	ld hl,(0a9b8h)		;a29c   ; ...+ la linea
	add hl,de			;a29f
	add hl,hl			;a2a0   ; * 2: su puntero
	pop de			;a2a1
	add hl,de			;a2a2
	ld a,(hl)			;a2a3   ; HL = la palabra de (HL)
	inc hl			;a2a4
	ld h,(hl)			;a2a5
	ld l,a			;a2a6
	push hl			;a2a7
	ld de,(0a835h)		;a2a8   ; los tonos (A837)...
	ld hl,(0a9bah)		;a2ac   ; ...+ el tono: el color
	add hl,de			;a2af
	ld l,(hl)			;a2b0
	ld h,000h		;a2b1
	pop de			;a2b3
	call texto7		;a2b4   ; a la pantalla
	jp L_A26B		;a2b7
L_A2BA:
	ld hl,00001h		;a2ba   ; el tono entero pintado: una vuelta de espera
	call espera_vueltas		;a2bd   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	ld (0a9beh),hl		;a2c0   ; se apunta si se pulso algo
	ld de,00000h		;a2c3
	call c_ne		;a2c6   ; pulsado?
	jp z,L_A2CF		;a2c9
	jp L_A457		;a2cc   ; si: se acabo la presentacion
L_A2CF:
	jp L_A24E		;a2cf   ; no: el tono siguiente
L_A2D2:
	ld hl,0012ch		;a2d2   ; la pagina entera: 300 vueltas o una tecla
	call espera_o_tecla		;a2d5   ; espera_o_tecla: Espera HL * 100 vueltas
	ld (0a9beh),hl		;a2d8   ; se apunta
	ld de,00000h		;a2db
	call c_ne		;a2de   ; pulsado?
	jp z,L_A2E7		;a2e1
	jp L_A457		;a2e4   ; si: se acabo
L_A2E7:
	ld hl,00003h		;a2e7   ; los tonos al reves (3 a 0): la pagina se apaga
	ld (0a9bah),hl		;a2ea
	jp L_A2F7		;a2ed
L_A2F0:
	ld hl,(0a9bah)		;a2f0   ; el tono anterior
	dec hl			;a2f3
	ld (0a9bah),hl		;a2f4
L_A2F7:
	ld de,(0a9bah)		;a2f7   ; el tono
	ld hl,0ffffh		;a2fb   ; pasado de 0 (0xFFFF)?
	call c_ne		;a2fe   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_A374		;a301   ; si: la pagina se fue
	ld hl,00000h		;a304   ; la linea 0
	ld (0a9b8h),hl		;a307
	jp creditos_linea_sale		;a30a   ; creditos_linea_sale: Pinta la linea A9B8 de la pagina A9B6 con el tono A9BA, ahora bajando (la pagina
L_A30D:
	ld hl,(0a9b8h)		;a30d   ; la linea siguiente
	inc hl			;a310
	ld (0a9b8h),hl		;a311
creditos_linea_sale:		; Pinta la linea A9B8 de la pagina A9B6 con el tono A9BA, ahora bajando (la pagina se apaga)
	ld hl,(0a9b8h)		;a314   ; la linea...
	push hl			;a317
	ld de,(0a83bh)		;a318   ; ...contra las lineas de la pagina
	ld hl,(0a9b6h)		;a31c
	add hl,de			;a31f
	ld l,(hl)			;a320
	ld h,000h		;a321
	pop de			;a323
	call L_BB70		;a324   ; todas?
	jp c,L_A35C		;a327
	ld hl,00001h		;a32a   ; la columna 1
	push hl			;a32d
	ld de,00012h		;a32e   ; la fila: 0x12 + la linea
	ld hl,(0a9b8h)		;a331
	add hl,de			;a334
	push hl			;a335
	ld hl,(0a846h)		;a336   ; la lista de las cadenas
	push hl			;a339
	ld de,(0a9bch)		;a33a   ; la primera linea de la pagina + la linea
	ld hl,(0a9b8h)		;a33e
	add hl,de			;a341
	add hl,hl			;a342   ; * 2: su puntero
	pop de			;a343
	add hl,de			;a344
	ld a,(hl)			;a345   ; HL = la palabra de (HL)
	inc hl			;a346
	ld h,(hl)			;a347
	ld l,a			;a348
	push hl			;a349
	ld de,(0a835h)		;a34a   ; los tonos + el tono: el color
	ld hl,(0a9bah)		;a34e
	add hl,de			;a351
	ld l,(hl)			;a352
	ld h,000h		;a353
	pop de			;a355
	call texto7		;a356   ; a la pantalla
	jp L_A30D		;a359
L_A35C:
	ld hl,00001h		;a35c   ; una vuelta de espera
	call espera_vueltas		;a35f   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	ld (0a9beh),hl		;a362   ; se apunta si se pulso algo
	ld de,00000h		;a365
	call c_ne		;a368   ; pulsado?
	jp z,L_A371		;a36b
	jp L_A457		;a36e   ; si: se acabo
L_A371:
	jp L_A2F0		;a371   ; no: el tono anterior
L_A374:
	ld hl,000aah		;a374   ; la pagina apagada: 170 vueltas o una tecla
	call espera_o_tecla		;a377   ; espera_o_tecla: Espera HL * 100 vueltas
	ld (0a9beh),hl		;a37a   ; se apunta
	ld de,00000h		;a37d
	call c_ne		;a380   ; pulsado?
	jp z,creditos_pagina_sig		;a383   ; creditos_pagina_sig: La pagina siguiente empieza tantas lineas mas alla como tenia esta (A9BC += line
	jp L_A457		;a386   ; si: se acabo
creditos_pagina_sig:		; La pagina siguiente empieza tantas lineas mas alla como tenia esta (A9BC += lineas de la pagina)
	ld de,(0a83bh)		;a389   ; las lineas de la pagina...
	ld hl,(0a9b6h)		;a38d
	add hl,de			;a390
	ld l,(hl)			;a391
	ld h,000h		;a392
	ld de,(0a9bch)		;a394   ; ...+ la primera de esta...
	add hl,de			;a398
	ld (0a9bch),hl		;a399   ; ...= la primera de la siguiente
	jp L_A231		;a39c   ; a la pagina siguiente
L_A39F:
	ld hl,00000h		;a39f   ; acabadas las 7: otra vuelta de tonos con la pagina 7, que tiene 0 lineas (no pinta nada: solo espera 4 vueltas)
	ld (0a9bah),hl		;a3a2
	jp L_A3AF		;a3a5
L_A3A8:
	ld hl,(0a9bah)		;a3a8   ; el tono siguiente
	inc hl			;a3ab
	ld (0a9bah),hl		;a3ac
L_A3AF:
	ld de,(0a9bah)		;a3af   ; el tono
	ld hl,00004h		;a3b3   ; 4 tonos
	call L_BB70		;a3b6   ; hechos?
	jp c,L_A42C		;a3b9
	ld hl,00000h		;a3bc   ; la linea 0
	ld (0a9b8h),hl		;a3bf
	jp creditos_linea_7		;a3c2   ; creditos_linea_7: Lo mismo con la fila 0x11 + linea para la pagina 7 (que no tiene lineas)
L_A3C5:
	ld hl,(0a9b8h)		;a3c5   ; la linea siguiente
	inc hl			;a3c8
	ld (0a9b8h),hl		;a3c9
creditos_linea_7:		; Lo mismo con la fila 0x11 + linea para la pagina 7 (que no tiene lineas)
	ld hl,(0a9b8h)		;a3cc   ; la linea...
	push hl			;a3cf
	ld de,(0a83bh)		;a3d0   ; ...contra las lineas de la pagina
	ld hl,(0a9b6h)		;a3d4
	add hl,de			;a3d7
	ld l,(hl)			;a3d8
	ld h,000h		;a3d9
	pop de			;a3db
	call L_BB70		;a3dc   ; todas?
	jp c,L_A414		;a3df
	ld hl,00001h		;a3e2   ; la columna 1
	push hl			;a3e5
	ld de,00011h		;a3e6   ; la fila: 0x11 + la linea
	ld hl,(0a9b8h)		;a3e9
	add hl,de			;a3ec
	push hl			;a3ed
	ld hl,(0a846h)		;a3ee   ; la lista de las cadenas
	push hl			;a3f1
	ld de,(0a9bch)		;a3f2   ; la primera linea de la pagina + la linea
	ld hl,(0a9b8h)		;a3f6
	add hl,de			;a3f9
	add hl,hl			;a3fa   ; * 2
	pop de			;a3fb
	add hl,de			;a3fc
	ld a,(hl)			;a3fd   ; HL = la palabra de (HL)
	inc hl			;a3fe
	ld h,(hl)			;a3ff
	ld l,a			;a400
	push hl			;a401
	ld de,(0a835h)		;a402   ; los tonos + el tono
	ld hl,(0a9bah)		;a406
	add hl,de			;a409
	ld l,(hl)			;a40a
	ld h,000h		;a40b
	pop de			;a40d
	call texto7		;a40e   ; a la pantalla
	jp L_A3C5		;a411
L_A414:
	ld hl,00001h		;a414   ; una vuelta de espera
	call espera_vueltas		;a417   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	ld (0a9beh),hl		;a41a   ; se apunta si se pulso algo
	ld de,00000h		;a41d
	call c_ne		;a420   ; pulsado?
	jp z,L_A429		;a423
	jp L_A457		;a426   ; si: se acabo
L_A429:
	jp L_A3A8		;a429
L_A42C:
	ld hl,00000h		;a42c   ; los creditos acabados: A110 = 0
	ld (0a110h),hl		;a42f
L_A432:
	call musica_estado		;a432   ; por donde va la musica
	ld de,0002ah		;a435   ; > 0x2A?
	ex de,hl			;a438
	call L_BB70		;a439   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_A457		;a43c   ; si: se acabo la presentacion (sin tecla)
	call tecla_alguna		;a43f   ; una tecla?
	ld de,00000h		;a442
	call c_ne		;a445   ; c_ne: HL = 1 si HL != DE, 0 si no
	jp z,L_A454		;a448
	ld hl,00001h		;a44b   ; si: se apunta 1
	ld (0a9beh),hl		;a44e
	jp L_A457		;a451
L_A454:
	jp L_A432		;a454   ; ni una cosa ni otra: otra vez
L_A457:
	ld de,(0a9beh)		;a457   ; se salio sin tecla?
	ld hl,00000h		;a45b
	call c_eq		;a45e   ; c_eq: HL = 1 si HL == DE, 0 si no
	jp nz,L_A46A		;a461
	ld hl,00002h		;a464   ; si: la cancion 2 (TECHNOTRIS) para lo que sigue
	ld (0612ah),hl		;a467   ; 0x612A cancion
L_A46A:
	call musica_para		;a46a   ; la musica parada
	ld hl,(0a9beh)		;a46d   ; vuelve 1 si se pulso algo
	ret			;a470
musica_estado:		; Pregunta al motor (orden 8): por donde va la cancion (BC)
	ld a,008h		;a471
	ld bc,00000h		;a473
	call 04000h		;a476   ; entrada_orden: Una orden al motor en A (BC el dato)
	ld (0a9c4h),bc		;a479   ; 0xA9C4 argumento de musica_estado
	ld hl,(0a9c4h)		;a47d   ; 0xA9C4 argumento de musica_estado
	ret			;a480
recuadro_letras:		; Un recuadro alrededor de un trozo de pantalla dado en casillas de letras: alto en HL, ancho en DE, y en la pila la columna y la fila; pasa a puntos (columna * 8 - 2, fila * 10 - 2, ancho * 8 + 4, alto * 10 + 4) y lo pinta
	ld (0a9cch),hl		;a481   ; el alto
	ld (0a9cah),de		;a484   ; el ancho
	pop de			;a488   ; la vuelta, fuera de en medio
	pop hl			;a489   ; la fila...
	ld (0a9c8h),hl		;a48a
	pop hl			;a48d   ; ...y la columna
	ld (0a9c6h),hl		;a48e
	push de			;a491   ; la vuelta, otra vez
	ld de,(0a9c6h)		;a492   ; la columna...
	ld hl,00008h		;a496   ; ...* 8...
	call c_mul32		;a499   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;a49c   ; ...- 2: la X de la esquina
	dec hl			;a49d
	ld (0a9c6h),hl		;a49e
	ld de,(0a9c8h)		;a4a1   ; la fila...
	ld hl,0000ah		;a4a5   ; ...* 10...
	call c_mul32		;a4a8   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	dec hl			;a4ab   ; ...- 2: la Y
	dec hl			;a4ac
	ld (0a9c8h),hl		;a4ad
	ld de,(0a9cah)		;a4b0   ; el ancho...
	ld hl,00008h		;a4b4   ; ...* 8...
	call c_mul32		;a4b7   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;a4ba   ; ...+ 4
	add hl,de			;a4bd
	ld (0a9cah),hl		;a4be
	ld de,(0a9cch)		;a4c1   ; el alto...
	ld hl,0000ah		;a4c5   ; ...* 10...
	call c_mul32		;a4c8   ; c_mul32: Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja
	ld de,00004h		;a4cb   ; ...+ 4
	add hl,de			;a4ce
	ld (0a9cch),hl		;a4cf
	ld a,(0a9c6h)		;a4d2
	ld d,a			;a4d5
	ld a,(0a9c8h)		;a4d6
	ld e,a			;a4d9
	ld a,(0a9cah)		;a4da
	ld b,a			;a4dd
	ld a,(0a9cch)		;a4de
	ld c,a			;a4e1
	ld l,0c0h		;a4e2
	ld a,077h		;a4e4
	call hmmv		;a4e6   ; hmmv: HMMV
	ld hl,(0a9c6h)		;a4e9
	inc hl			;a4ec
	ld (0a9c6h),hl		;a4ed
	ld hl,(0a9c8h)		;a4f0
	inc hl			;a4f3
	ld (0a9c8h),hl		;a4f4
	ld hl,(0a9cah)		;a4f7
	dec hl			;a4fa
	dec hl			;a4fb
	ld (0a9cah),hl		;a4fc
	ld hl,(0a9cch)		;a4ff
	dec hl			;a502
	dec hl			;a503
	ld (0a9cch),hl		;a504
	ld a,(0a9c6h)		;a507
	ld d,a			;a50a
	ld a,(0a9c8h)		;a50b
	ld e,a			;a50e
	ld a,(0a9cah)		;a50f
	ld b,a			;a512
	ld a,(0a9cch)		;a513
	ld c,a			;a516
	ld l,0c0h		;a517
	xor a			;a519
	call hmmv		;a51a   ; hmmv: HMMV
	ret			;a51d
fundido_salida:		; Para la musica y oscurece la paleta en 8 pasos hasta negro; apaga la pantalla
	call musica_para		;a51e   ; musica_para: Orden 1 al motor (BC = 0) con la interrupcion
	ld hl,00000h		;a521
	ld (0a9ceh),hl		;a524   ; 0xA9CE argumento de fundido_salida
	jp L_A531		;a527
L_A52A:
	ld hl,(0a9ceh)		;a52a   ; 0xA9CE argumento de fundido_salida
	inc hl			;a52d
	ld (0a9ceh),hl		;a52e   ; 0xA9CE argumento de fundido_salida
L_A531:
	ld de,(0a9ceh)		;a531   ; 0xA9CE argumento de fundido_salida
	ld hl,00008h		;a535
	call L_BB70		;a538   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_A54E		;a53b
	call paleta_baja		;a53e   ; (cartucho) paleta_baja: Baja un punto cada componente de los 16 colores de la paleta de trabajo (AF46)
	call pon_paleta		;a541   ; pon_paleta: R#8 = 0x2A (VRAM de 64 KB, sprites apagados) y la paleta de partida (AF46)
	ei			;a544
	ld hl,00005h		;a545
	call espera_vueltas		;a548   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	jp L_A52A		;a54b
L_A54E:
	call pantalla_off		;a54e   ; pantalla_off: R#1 bit 6 a 0
	ret			;a551
paleta_baja:		; (cartucho) Baja un punto cada componente de los 16 colores de la paleta de trabajo (AF46)
	ld b,010h		;a552
	ld hl,0af46h		;a554
L_A557:
	ld a,(hl)			;a557
	and 0f0h		;a558
	jr z,L_A55E		;a55a
	sub 010h		;a55c
L_A55E:
	ld d,a			;a55e   ; el azul baja uno
	ld a,(hl)			;a55f
	and 00fh		;a560
	jr z,L_A565		;a562
	dec a			;a564
L_A565:
	add a,d			;a565   ; juntos de nuevo
	ld (hl),a			;a566
	inc hl			;a567
	ld a,(hl)			;a568   ; el verde baja uno
	and 00fh		;a569
	jr z,L_A56E		;a56b
	dec a			;a56d
L_A56E:
	ld (hl),a			;a56e
	inc hl			;a56f
	djnz L_A557		;a570
	ret			;a572
L_A573:
	ld (0a9d2h),hl		;a573
	ld hl,01000h		;a576
	ld (0a9d4h),hl		;a579
	ld hl,(0612ah)		;a57c   ; 0x612A cancion
	ld a,h			;a57f
	or l			;a580
	jp z,L_A596		;a581
	ld hl,(0a9d4h)		;a584
	push hl			;a587
	ld hl,(0612ah)		;a588   ; 0x612A cancion
	dec hl			;a58b
	add hl,hl			;a58c
	pop de			;a58d
	add hl,de			;a58e
	ld a,(hl)			;a58f   ; HL = la palabra de (HL)
	inc hl			;a590
	ld h,(hl)			;a591
	ld l,a			;a592
	call musica_pon_disco		;a593   ; musica_pon_disco: Pone la cancion 612A leyendola del disco (BA34
L_A596:
	ld de,00000h		;a596
	ld hl,00000h		;a599
	ld b,000h		;a59c
	ld c,0d4h		;a59e
	call hmmm		;a5a0   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	call pon_screen7		;a5a3   ; pon_screen7: R#0 = 0x0A (G6, SCREEN 7), pantalla encendida y la interrupcion (en el cartucho
	call espera_vdp		;a5a6   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	call pantalla_on		;a5a9   ; pantalla_on: R#1 bit 6 (BL)
	ld hl,00000h		;a5ac
	ld (0a9d0h),hl		;a5af
	jp L_A5BC		;a5b2
L_A5B5:
	ld hl,(0a9d0h)		;a5b5
	inc hl			;a5b8
	ld (0a9d0h),hl		;a5b9
L_A5BC:
	ld de,(0a9d0h)		;a5bc
	ld hl,00008h		;a5c0
	call L_BB70		;a5c3   ; c_ugt: HL = 1 si HL > DE (sin signo), 0 si no
	jp c,L_A5DC		;a5c6
	ld hl,(0a9d2h)		;a5c9
	call paleta_sube		;a5cc   ; (cartucho) paleta_sube: Sube un punto hacia la paleta HL cada componente de la de trabajo (AF46)
	call pon_paleta		;a5cf   ; pon_paleta: R#8 = 0x2A (VRAM de 64 KB, sprites apagados) y la paleta de partida (AF46)
	ei			;a5d2
	ld hl,00005h		;a5d3
	call espera_vueltas		;a5d6   ; espera_vueltas: Espera HL * 100 vueltas (sin mirar el teclado)
	jp L_A5B5		;a5d9
L_A5DC:
	ret			;a5dc
paleta_sube:		; (cartucho) Sube un punto hacia la paleta HL cada componente de la de trabajo (AF46)
	ld b,010h		;a5dd
	ld de,0af46h		;a5df
L_A5E2:
	push bc			;a5e2   ; nibble alto: el rojo
	ld a,(hl)			;a5e3
	and 0f0h		;a5e4
	ld c,a			;a5e6
	ld a,(de)			;a5e7   ; el de trabajo
	and 0f0h		;a5e8
	cp c			;a5ea   ; si no ha llegado, sube uno
	jr z,L_A5EF		;a5eb
	add a,010h		;a5ed
L_A5EF:
	ld b,a			;a5ef
	ld a,(hl)			;a5f0   ; nibble bajo: el azul
	and 00fh		;a5f1
	ld c,a			;a5f3
	ld a,(de)			;a5f4
	and 00fh		;a5f5
	cp c			;a5f7
	jr z,L_A5FB		;a5f8
	inc a			;a5fa
L_A5FB:
	add a,b			;a5fb   ; juntos
	ld (de),a			;a5fc
	inc hl			;a5fd
	inc de			;a5fe
	ld a,(hl)			;a5ff   ; el verde
	and 00fh		;a600
	ld c,a			;a602
	ld a,(de)			;a603
	and 00fh		;a604
	cp c			;a606
	jr z,L_A60A		;a607
	inc a			;a609
L_A60A:
	ld (de),a			;a60a   ; guardado
	inc hl			;a60b
	inc de			;a60c
	pop bc			;a60d
	djnz L_A5E2		;a60e
	ret			;a610

; ----------------------------------------------------------------------
; DATOS paleta_eleccion: Una paleta de 16 colores: la de la pantalla de
;   eleccion (7424, tras cargar su imagen) y la de 96D9
;   0xa611..0xa631  (32 bytes)
DATA_paleta_eleccion:
	defb 000h,000h,017h,001h,071h,001h,065h,002h,011h,006h,027h,006h,063h,006h,066h,006h	; a611  ....q.e...'.c.f.
	defb 022h,007h,000h,000h,000h,006h,000h,005h,000h,004h,000h,003h,000h,002h,000h,001h	; a621  "...............

; ----------------------------------------------------------------------
; DATOS paleta_presentacion: La paleta de la presentacion (A1CD, A1F9, A20B)
;   0xa631..0xa651  (32 bytes)
DATA_paleta_presentacion:
	defb 000h,000h,005h,000h,070h,000h,007h,007h,052h,004h,063h,005h,073h,006h,066h,006h	; a631  ....p...R.c.s.f.
	defb 070h,007h,070h,006h,070h,004h,070h,002h,050h,005h,010h,001h,030h,002h,004h,000h	; a641  p.p.p.p.P...0...

; ----------------------------------------------------------------------
; DATOS derechos (tramo): La pantalla de los derechos: A651 la marca de "la
;   primera vez" (1), A653 el puntero a la lista (A655) de las 18 lineas y
;   desde A679 sus cadenas: (C)1987 Academysoft-Elorg, las licencias
;   (Andromeda, Mirrorsoft, Sphere, BPS), Alexey Pazhitnov y Vadim Gerasimov
;   0xa651..0xa679  (40 bytes)  de 0xa651..0xa835 (484 bytes)
DATA_A651:
	defb 001h,000h,055h,0a6h,079h,0a6h,09dh,0a6h,0bbh,0a6h,0bch,0a6h,0d8h,0a6h,0f7h,0a6h	; a651  ..U.y...........
	defb 0f8h,0a6h,012h,0a7h,033h,0a7h,055h,0a7h,056h,0a7h,073h,0a7h,090h,0a7h,0b5h,0a7h	; a661  ....3.U.V.s.....
	defb 0d2h,0a7h,0f8h,0a7h,018h,0a8h,034h,0a8h	; a671  ......4.

; ----------------------------------------------------------------------
; DATOS derechos: Los derechos: Academysoft-Elorg 1987, Andromeda Software,
;   Mirrorsoft, Sphere, Bullet-Proof Software; idea de Alexey Pazhitnov,
;   diseno y programa original de Vadim Gerasimov
;   0xa679..0xa835  (444 bytes)
DATA_A679:
	defb 020h,020h,054h,04dh,020h,041h,04eh,044h,020h,028h,043h,029h,031h,039h,038h,037h	; a679    TM AND (C)1987
	defb 020h,041h,043h,041h,044h,045h,04dh,059h,053h,04fh,046h,054h,02dh,045h,04ch,04fh	; a689   ACADEMYSOFT-ELO
	defb 052h,047h,02eh,000h,020h,020h,020h,020h,020h,020h,020h,020h,020h,041h,04ch,04ch	; a699  RG..         ALL
	defb 020h,052h,049h,047h,048h,054h,053h,020h,052h,045h,053h,045h,052h,056h,045h,044h	; a6a9   RIGHTS RESERVED
	defb 02eh,000h,000h,020h,020h,020h,020h,020h,020h,020h,020h,020h,054h,045h,054h,052h	; a6b9  ...         TETR
	defb 049h,053h,020h,04ch,049h,043h,045h,04eh,053h,045h,044h,020h,054h,04fh,000h,020h	; a6c9  IS LICENSED TO.
	defb 020h,020h,020h,020h,020h,020h,041h,04eh,044h,052h,04fh,04dh,045h,044h,041h,020h	; a6d9        ANDROMEDA
	defb 053h,04fh,046h,054h,057h,041h,052h,045h,020h,04ch,054h,044h,02eh,000h,000h,020h	; a6e9  SOFTWARE LTD...
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,053h,055h,042h,04ch,049h,043h	; a6f9            SUBLIC
	defb 045h,04eh,053h,045h,044h,020h,054h,04fh,000h,020h,020h,020h,020h,04dh,049h,052h	; a709  ENSED TO.    MIR
	defb 052h,04fh,052h,053h,04fh,046h,054h,020h,04ch,054h,044h,02eh,02ch,020h,053h,050h	; a719  RORSOFT LTD., SP
	defb 048h,045h,052h,045h,020h,049h,04eh,043h,02eh,000h,020h,020h,020h,041h,04eh,044h	; a729  HERE INC..   AND
	defb 020h,042h,055h,04ch,04ch,045h,054h,02dh,050h,052h,04fh,04fh,046h,020h,053h,04fh	; a739   BULLET-PROOF SO
	defb 046h,054h,057h,041h,052h,045h,020h,049h,04eh,043h,02eh,000h,000h,020h,020h,020h	; a749  FTWARE INC...
	defb 020h,020h,020h,020h,020h,028h,043h,029h,031h,039h,038h,038h,02ch,020h,053h,050h	; a759       (C)1988, SP
	defb 048h,045h,052h,045h,020h,049h,04eh,043h,02eh,000h,020h,020h,020h,020h,020h,020h	; a769  HERE INC..
	defb 020h,020h,041h,04ch,04ch,020h,052h,049h,047h,048h,054h,053h,020h,052h,045h,053h	; a779    ALL RIGHTS RES
	defb 045h,052h,056h,045h,044h,02eh,000h,020h,028h,043h,029h,031h,039h,038h,038h,02ch	; a789  ERVED.. (C)1988,
	defb 020h,042h,055h,04ch,04ch,045h,054h,02dh,050h,052h,04fh,04fh,046h,020h,053h,04fh	; a799   BULLET-PROOF SO
	defb 046h,054h,057h,041h,052h,045h,020h,049h,04eh,043h,02eh,000h,020h,020h,020h,020h	; a7a9  FTWARE INC..
	defb 020h,020h,020h,020h,041h,04ch,04ch,020h,052h,049h,047h,048h,054h,053h,020h,052h	; a7b9      ALL RIGHTS R
	defb 045h,053h,045h,052h,056h,045h,044h,02eh,000h,04fh,052h,049h,047h,049h,04eh,041h	; a7c9  ESERVED..ORIGINA
	defb 04ch,020h,043h,04fh,04eh,043h,045h,050h,054h,020h,042h,059h,020h,041h,04ch,045h	; a7d9  L CONCEPT BY ALE
	defb 058h,045h,059h,020h,050h,041h,05ah,048h,049h,054h,04eh,04fh,056h,02eh,000h,020h	; a7e9  XEY PAZHITNOV..
	defb 020h,020h,020h,04fh,052h,049h,047h,049h,04eh,041h,04ch,020h,044h,045h,053h,049h	; a7f9     ORIGINAL DESI
	defb 047h,04eh,020h,041h,04eh,044h,020h,050h,052h,04fh,047h,052h,041h,04dh,000h,020h	; a809  GN AND PROGRAM.
	defb 020h,020h,020h,020h,020h,020h,020h,042h,059h,020h,056h,041h,044h,049h,04dh,020h	; a819         BY VADIM
	defb 047h,045h,052h,041h,053h,049h,04dh,04fh,056h,02eh,000h,000h	; a829  GERASIMOV...

; ----------------------------------------------------------------------
; DATOS creditos: Los creditos de la presentacion: A835 el puntero a los 4
;   colores con que aparecen y se apagan (A837: 0, 0x0E, 0x0A, 0x07: negro,
;   marron, naranja y amarillo con la paleta A631), A83B el puntero a las
;   lineas de cada pagina (A83D: 1, 1, 2, 1, 1, 2, 3 y un 0), A846 el puntero
;   a la lista de las 11 cadenas (A848) y las cadenas
;   ("PRODUCER....YASUAKI.NAGOSHI"...). Los mismos textos que el cartucho
;   (DB0B), que los pasa de 7 en 7 lineas por una ventana; aqui van por
;   paginas
;   0xa835..0xa9d6  (417 bytes)
DATA_creditos:
	defb 037h,0a8h,000h,00eh,00ah,007h,03dh,0a8h,001h,001h,002h,001h,001h,002h,003h,000h	; a835  7.....=.........
	defb 000h,048h,0a8h,05eh,0a8h,07dh,0a8h,0a0h,0a8h,0bfh,0a8h,0e1h,0a8h,0feh,0a8h,01ch	; a845  .H.^.}..........
	defb 0a9h,03fh,0a9h,062h,0a9h,07ch,0a9h,097h,0a9h,020h,020h,020h,050h,052h,04fh,044h	; a855  .?.b.|...   PROD
	defb 055h,043h,045h,052h,02eh,02eh,02eh,02eh,059h,041h,053h,055h,041h,04bh,049h,02eh	; a865  UCER....YASUAKI.
	defb 04eh,041h,047h,04fh,053h,048h,049h,000h,020h,053h,043h,045h,04eh,041h,052h,049h	; a875  NAGOSHI. SCENARI
	defb 04fh,020h,055h,050h,044h,041h,054h,045h,02eh,02eh,02eh,059h,041h,053h,055h,041h	; a885  O UPDATE...YASUA
	defb 04bh,049h,02eh,04eh,041h,047h,04fh,053h,048h,049h,000h,020h,020h,050h,052h,04fh	; a895  KI.NAGOSHI.  PRO
	defb 047h,052h,041h,04dh,04dh,045h,052h,02eh,02eh,02eh,02eh,042h,04fh,042h,02eh,052h	; a8a5  GRAMMER....BOB.R
	defb 055h,054h,048h,045h,052h,046h,04fh,052h,044h,000h,020h,020h,020h,020h,020h,020h	; a8b5  UTHERFORD.
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,054h,04fh,04dh,04fh,04bh,041h	; a8c5            TOMOKA
	defb 05ah,055h,02eh,048h,041h,053h,045h,047h,041h,057h,041h,000h,020h,020h,020h,020h	; a8d5  ZU.HASEGAWA.
	defb 020h,020h,020h,04dh,055h,053h,049h,043h,02eh,02eh,02eh,02eh,047h,04fh,042h,04ch	; a8e5     MUSIC....GOBL
	defb 049h,04eh,020h,053h,04fh,055h,04eh,044h,000h,020h,020h,020h,020h,020h,047h,052h	; a8f5  IN SOUND.     GR
	defb 041h,050h,048h,049h,043h,053h,02eh,02eh,02eh,02eh,048h,041h,04eh,053h,02eh,04ah	; a905  APHICS....HANS.J
	defb 041h,04eh,053h,053h,045h,04eh,000h,051h,055h,041h,04ch,049h,054h,059h,020h,041h	; a915  ANSSEN.QUALITY A
	defb 053h,053h,055h,052h,041h,04eh,043h,045h,02eh,02eh,054h,041h,04bh,041h,048h,049h	; a925  SSURANCE..TAKAHI
	defb 052h,04fh,020h,04bh,04fh,053h,045h,04bh,049h,000h,020h,020h,020h,020h,020h,020h	; a935  RO KOSEKI.
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,053h,048h,049h	; a945               SHI
	defb 04eh,049h,043h,048h,049h,020h,04bh,049h,054h,041h,04dh,049h,000h,020h,020h,020h	; a955  NICHI KITAMI.
	defb 020h,020h,020h,020h,020h,053h,050h,045h,043h,049h,041h,04ch,020h,054h,048h,041h	; a965       SPECIAL THA
	defb 04eh,04bh,053h,020h,054h,04fh,000h,020h,020h,020h,020h,020h,020h,020h,054h,048h	; a975  NKS TO.       TH
	defb 045h,020h,053h,054h,041h,046h,046h,020h,041h,054h,020h,042h,02eh,050h,02eh,053h	; a985  E STAFF AT B.P.S
	defb 02eh,000h,020h,020h,020h,020h,020h,041h,04eh,044h,020h,054h,048h,045h,020h,042h	; a995  ..     AND THE B
	defb 02eh,050h,02eh,053h,02eh,020h,055h,053h,045h,052h,020h,047h,052h,04fh,055h,050h	; a9a5  .P.S. USER GROUP
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9b5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9c5  ................
	defb 000h	; a9d5

; ======================================================================
; CODIGO 0xa9d6..0xa9fe  (40 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La biblioteca del compilador de C: cadenas, enteros largos, comparar, multiplicar, dividir, rand, switch =====
; ----------------------------------------------------------------------
c_strlen:		; strlen(HL): la longitud de la cadena acabada en 0, en HL
	ld e,l			;a9d6   ; DE = HL
	ld d,h			;a9d7
	jp L_A9DC		;a9d8
L_A9DB:
	inc hl			;a9db
L_A9DC:
	ld a,(hl)			;a9dc   ; hasta el 0
	or a			;a9dd
	jp nz,L_A9DB		;a9de
	ld a,l			;a9e1   ; la longitud: el final menos el principio
	sub e			;a9e2
	ld l,a			;a9e3
	ld a,h			;a9e4
	sbc a,d			;a9e5
	ld h,a			;a9e6
	ret			;a9e7
c_strcat:		; strcat(HL, DE): anade la cadena DE al final de la HL; vuelve HL
	ld c,l			;a9e8   ; BC = HL
	ld b,h			;a9e9
	jp L_A9EE		;a9ea
L_A9ED:
	inc hl			;a9ed
L_A9EE:
	ld a,(hl)			;a9ee
	or a			;a9ef
	jp nz,L_A9ED		;a9f0
L_A9F3:
	ld a,(de)			;a9f3
	inc de			;a9f4
	ld (hl),a			;a9f5
	inc hl			;a9f6
	or a			;a9f7
	jp nz,L_A9F3		;a9f8
	ld l,c			;a9fb   ; HL = BC
	ld h,b			;a9fc
	ret			;a9fd

; ----------------------------------------------------------------------
; DATOS c_hueco: Bytes sin uso entre rutinas de la biblioteca
;   0xa9fe..0xaa02  (4 bytes)
DATA_c_hueco:
	defb 021h,006h,000h,039h	; a9fe

; ======================================================================
; CODIGO 0xaa02..0xab18  (278 bytes)
; ======================================================================


c_long_suma:		; Suma de enteros largos (32 bits): *HL += el largo que va en la pila; lo quita de la pila
	ex de,hl			;aa02   ; HL = el largo de la pila (despues de la vuelta)
	ld hl,00002h		;aa03
	add hl,sp			;aa06
	ld a,(de)			;aa07   ; byte 0, sumando
	add a,(hl)			;aa08
	ld (de),a			;aa09
	inc de			;aa0a
	inc hl			;aa0b
	ld a,(de)			;aa0c   ; byte 1 con acarreo
	adc a,(hl)			;aa0d
	ld (de),a			;aa0e
	inc de			;aa0f
	inc hl			;aa10
	ld a,(de)			;aa11   ; byte 2
	adc a,(hl)			;aa12
	ld (de),a			;aa13
	inc de			;aa14
	inc hl			;aa15
	ld a,(de)			;aa16   ; byte 3
	adc a,(hl)			;aa17
	ld (de),a			;aa18
	dec de			;aa19
	dec de			;aa1a
	dec de			;aa1b
	ex de,hl			;aa1c   ; HL = el largo resultado
	pop bc			;aa1d   ; quita el largo de la pila (4 bytes) y vuelve
	pop af			;aa1e
	pop af			;aa1f
	push bc			;aa20
	ret			;aa21
c_long_cmp:		; Compara los dos enteros largos (32 bits, con signo) de la pila; los quita y vuelve con las banderas (C si el primero es menor)
	ld hl,00009h		;aa22   ; el primer largo (9 bytes por encima)
	add hl,sp			;aa25
	ex de,hl			;aa26
	ld hl,00005h		;aa27   ; el segundo (5 por encima)
	add hl,sp			;aa2a
	ld a,(de)			;aa2b   ; signos distintos?
	xor (hl)			;aa2c
	jp p,L_AA3D		;aa2d
	ex de,hl			;aa30   ; si: se comparan al reves
	jp L_AA3D		;aa31
c_long_ucmp:		; Compara los dos enteros largos (32 bits, sin signo) de la pila; los quita y vuelve con las banderas
	ld hl,00009h		;aa34
	add hl,sp			;aa37
	ex de,hl			;aa38
	ld hl,00005h		;aa39
	add hl,sp			;aa3c
L_AA3D:
	call c_long_cmp4		;aa3d   ; c_long_cmp4: Compara 4 bytes de DE y HL de arriba abajo (el mas alto primero)
	pop de			;aa40   ; quita de la pila el argumento que se le paso
	push af			;aa41
	ld hl,0000ah		;aa42
	add hl,sp			;aa45
	pop af			;aa46
	ld sp,hl			;aa47
	ex de,hl			;aa48
	jp (hl)			;aa49   ; vuelve a quien llamo (su direccion, sacada de la pila, en HL)
c_long_cmp4:		; Compara 4 bytes de DE y HL de arriba abajo (el mas alto primero)
	ld a,(de)			;aa4a   ; byte alto
	cp (hl)			;aa4b
	ret nz			;aa4c
	dec de			;aa4d   ; el siguiente
	dec hl			;aa4e
	ld a,(de)			;aa4f
	cp (hl)			;aa50
	ret nz			;aa51
	dec de			;aa52   ; el siguiente
	dec hl			;aa53
	ld a,(de)			;aa54
	cp (hl)			;aa55
	ret nz			;aa56
	dec de			;aa57   ; el bajo
	dec hl			;aa58
	ld a,(de)			;aa59
	cp (hl)			;aa5a
	ret			;aa5b
c_cmp_bc:		; Compara HL con BC con signo: C si HL < BC
	ld a,h			;aa5c   ; signos distintos?
	xor b			;aa5d
	jp p,L_AA64		;aa5e
	ld a,b			;aa61   ; si: manda el signo
	cp h			;aa62
	ret			;aa63
L_AA64:
	ld a,h			;aa64   ; el byte alto
	cp b			;aa65
	ret nz			;aa66
	ld a,l			;aa67   ; el bajo
	cp c			;aa68
	ret			;aa69
c_cmp:		; Compara HL con DE con signo: C si HL < DE, Z si iguales
	ld a,h			;aa6a   ; signos distintos?
	xor d			;aa6b
	jp p,L_AA72		;aa6c
	ld a,d			;aa6f   ; si: manda el signo
	cp h			;aa70
	ret			;aa71
L_AA72:
	ld a,h			;aa72   ; iguales los signos: el byte alto
	cp d			;aa73
	ret nz			;aa74
	ld a,l			;aa75   ; y el bajo
	cp e			;aa76
	ret			;aa77
c_div:		; Division con signo: HL = HL / DE y DE = HL % DE
	ld a,h			;aa78
	or a			;aa79
	push af			;aa7a
	xor d			;aa7b
	push af			;aa7c
	call c_abs		;aa7d   ; c_abs: HL = |HL|
	ex de,hl			;aa80
	call c_abs		;aa81   ; c_abs: HL = |HL|
	ex de,hl			;aa84
	call c_udiv		;aa85   ; c_udiv: Division sin signo
	pop af			;aa88
	call m,c_neg		;aa89   ; c_neg: HL = -HL
	pop af			;aa8c
	ex de,hl			;aa8d
	call m,c_neg		;aa8e   ; c_neg: HL = -HL
	ex de,hl			;aa91
	ret			;aa92
c_abs:		; HL = |HL|
	ld a,h			;aa93
	or a			;aa94
	ret p			;aa95
c_neg:		; HL = -HL
	dec hl			;aa96   ; -HL = ~(HL - 1)
	ld a,l			;aa97   ; byte bajo invertido
	cpl			;aa98
	ld l,a			;aa99
	ld a,h			;aa9a   ; byte alto invertido
	cpl			;aa9b
	ld h,a			;aa9c
	ret			;aa9d
c_udiv:		; Division sin signo: HL = HL / DE, DE = el resto
	ld b,d			;aa9e   ; BC = el divisor
	ld c,e			;aa9f
	ex de,hl			;aaa0   ; DE = el dividendo, HL = el resto
	ld hl,00000h		;aaa1
	ld a,010h		;aaa4   ; 16 bits
L_AAA6:
	push af			;aaa6
	add hl,hl			;aaa7   ; el resto * 2 y el bit alto del dividendo dentro
	xor a			;aaa8
	ex de,hl			;aaa9
	add hl,hl			;aaaa
	ex de,hl			;aaab
	adc a,l			;aaac
	sub c			;aaad   ; (cartucho) cabe el divisor?
	ld l,a			;aaae
	ld a,h			;aaaf
	sbc a,b			;aab0
	ld h,a			;aab1
	inc e			;aab2   ; si: un 1 en el cociente
	jp nc,L_AAB8		;aab3
	add hl,bc			;aab6   ; no: se deshace
	dec e			;aab7
L_AAB8:
	pop af			;aab8
	dec a			;aab9
	jp nz,L_AAA6		;aaba
	ex de,hl			;aabd   ; HL = el cociente, DE = el resto
	ret			;aabe
c_mul:		; Multiplicacion: HL = HL * DE (16 bits)
	ld b,h			;aabf   ; BC = el primero
	ld c,l			;aac0
	ld hl,00000h		;aac1
	ld a,010h		;aac4   ; 16 bits
L_AAC6:
	add hl,hl			;aac6   ; desplaza el resultado y el segundo
	ex de,hl			;aac7
	add hl,hl			;aac8
	ex de,hl			;aac9
	jp nc,L_AACE		;aaca
	add hl,bc			;aacd   ; si el bit era 1, suma
L_AACE:
	dec a			;aace
	jp nz,L_AAC6		;aacf
	ret			;aad2
c_pon_arg6:		; Guarda HL en la pila, 6 bytes por encima (un argumento de la funcion)
	ld de,00006h		;aad3
	jp L_AAE5		;aad6
c_pon_arg4:		; Guarda HL en la pila, 4 bytes por encima
	ld de,00004h		;aad9
	jp L_AAE5		;aadc
c_pon_arg:		; Guarda HL en la pila a la distancia que va en la palabra detras del call
	ex (sp),hl			;aadf
	ld e,(hl)			;aae0   ; DE = la palabra de (HL)
	inc hl			;aae1
	ld d,(hl)			;aae2
	inc hl			;aae3
	ex (sp),hl			;aae4
L_AAE5:
	ex de,hl			;aae5   ; la distancia en la pila
	add hl,sp			;aae6
	ld (hl),e			;aae7   ; el valor, alli
	inc hl			;aae8
	ld (hl),d			;aae9
	ex de,hl			;aaea   ; HL como estaba
	ret			;aaeb
c_lee_arg8:		; HL = la palabra de la pila 8 bytes por encima (un argumento)
	ld hl,00008h		;aaec
	jp L_AB05		;aaef
c_lee_arg6:		; HL = la palabra de la pila 6 bytes por encima
	ld hl,00006h		;aaf2
	jp L_AB05		;aaf5
c_lee_arg4:		; HL = la palabra de la pila 4 bytes por encima
	ld hl,00004h		;aaf8
	jp L_AB05		;aafb
c_lee_arg:		; HL = la palabra de la pila a la distancia que va detras del call
	pop hl			;aafe
	ld e,(hl)			;aaff   ; DE = la palabra de (HL)
	inc hl			;ab00
	ld d,(hl)			;ab01
	inc hl			;ab02
	push hl			;ab03
	ex de,hl			;ab04
L_AB05:
	add hl,sp			;ab05
	ld e,(hl)			;ab06   ; DE = la palabra de (HL)
	inc hl			;ab07
	ld d,(hl)			;ab08
	ex de,hl			;ab09
	ret			;ab0a
tecla_alguna:		; L = 1 si hay algo pulsado (cursores, espacio, mando...), 0 si no
	ld hl,00001h		;ab0b
	call direccion_nueva		;ab0e   ; direccion_nueva: La direccion pulsada (AB18 la de antes)
	inc l			;ab11
	dec l			;ab12
	jr z,L_AB17		;ab13
	ld l,001h		;ab15
L_AB17:
	ret			;ab17

; ----------------------------------------------------------------------
; DATOS direccion_antes: La direccion del cuadro anterior (direccion_nueva)
;   0xab18..0xab19  (1 bytes)
DATA_direccion_antes:
	defb 000h	; ab18

; ======================================================================
; CODIGO 0xab19..0xac08  (239 bytes)
; ======================================================================


direccion_nueva:		; La direccion pulsada (AB18 la de antes): 0 si es la misma que el cuadro anterior; arriba y abajo cambiadas (1 <-> 4)
	ld hl,00002h		;ab19   ; L = la direccion pulsada (AB46)
	call direccion_pulsada		;ab1c   ; direccion_pulsada: El codigo de la tecla pulsada (0 nada)
	ld h,000h		;ab1f
	inc l			;ab21
	dec l			;ab22
	jr z,L_AB41		;ab23
	ld a,l			;ab25   ; 1 (espacio) y 4 (arriba) se cambian
	cp 001h		;ab26
	jp nz,L_AB30		;ab28
	ld l,004h		;ab2b
	jp L_AB37		;ab2d
L_AB30:
	cp 004h		;ab30
	jp nz,L_AB37		;ab32
	ld l,001h		;ab35
L_AB37:
	ld a,(0ab18h)		;ab37   ; la misma que el cuadro de antes: 0
	cp l			;ab3a
	jr nz,L_AB41		;ab3b
	ld l,000h		;ab3d
	jr L_AB45		;ab3f
L_AB41:
	ld a,l			;ab41   ; nueva: se guarda
	ld (0ab18h),a		;ab42   ; 0xAB18 variable de direccion_nueva, direccion_nueva_b
L_AB45:
	ret			;ab45
direccion_pulsada:		; El codigo de la tecla pulsada (0 nada): 1 disparo, 2 izquierda, 3 derecha, 4 arriba, 5 abajo, 6 ESC (cursores, teclado numerico, espacio y los dos mandos); la primera que encuentre
	call boton_disparo		;ab46   ; boton_disparo: L = 1 si el boton 1 del mando A o del B, o el espacio (fila 8 bit 0)
	ld a,l			;ab49
	or a			;ab4a
	ret nz			;ab4b
	call tecla_2		;ab4c   ; tecla_2: L = 2 si el 4 del teclado numerico (fila 9 bit 7) o el cursor izquierda (fila 8
	ld a,l			;ab4f
	or a			;ab50
	ret nz			;ab51
	call tecla_3		;ab52   ; tecla_3: L = 3 si el 6 del teclado numerico (fila 10 bit 1) o el cursor derecha (fila 8 b
	ld a,l			;ab55
	or a			;ab56
	ret nz			;ab57
	call tecla_4		;ab58   ; tecla_4: L = 4 si el cursor arriba (fila 8 bit 5) o el 5 del teclado numerico (fila 10 bi
	ld a,l			;ab5b
	or a			;ab5c
	ret nz			;ab5d
	call tecla_5		;ab5e   ; tecla_5: L = 5 si el 8 del teclado numerico (fila 10 bit 3) o el cursor abajo (fila 8 bit
	ld a,l			;ab61
	or a			;ab62
	ret nz			;ab63
	call tecla_6		;ab64   ; tecla_6: L = 6 si ESC (fila 7 bit 2)
	ld a,l			;ab67
	or a			;ab68
	ret nz			;ab69
	call mando_dir		;ab6a   ; mando_dir: La palanca del mando A o, si no, la del B, pasada a codigo del juego por la tabl
	ret			;ab6d
boton_disparo:		; L = 1 si el boton 1 del mando A o del B, o el espacio (fila 8 bit 0); 0 si nada
	ld l,001h		;ab6e
	ld a,001h		;ab70
	call mando_boton		;ab72   ; mando_boton: El boton 1 del mando A (A = 1) o B (A = 2)
	or a			;ab75
	ret nz			;ab76
	ld a,002h		;ab77
	call mando_boton		;ab79   ; mando_boton: El boton 1 del mando A (A = 1) o B (A = 2)
	or a			;ab7c
	ret nz			;ab7d
	ld c,008h		;ab7e   ; fila 8 bit 0: espacio
	call lee_fila		;ab80   ; lee_fila: Lee la fila C del teclado (PPI
	and 001h		;ab83
	ret z			;ab85
	ld l,000h		;ab86
	ret			;ab88
tecla_2:		; L = 2 si el 4 del teclado numerico (fila 9 bit 7) o el cursor izquierda (fila 8 bit 4)
	ld l,002h		;ab89
	ld c,009h		;ab8b
	call lee_fila		;ab8d   ; lee_fila: Lee la fila C del teclado (PPI
	and 080h		;ab90
	ret z			;ab92
	ld c,008h		;ab93
	call lee_fila		;ab95   ; lee_fila: Lee la fila C del teclado (PPI
	and 010h		;ab98
	ret z			;ab9a
	ld l,000h		;ab9b
	ret			;ab9d
tecla_3:		; L = 3 si el 6 del teclado numerico (fila 10 bit 1) o el cursor derecha (fila 8 bit 7)
	ld l,003h		;ab9e
	ld c,00ah		;aba0
	call lee_fila		;aba2   ; lee_fila: Lee la fila C del teclado (PPI
	and 002h		;aba5
	ret z			;aba7
	ld c,008h		;aba8
	call lee_fila		;abaa   ; lee_fila: Lee la fila C del teclado (PPI
	and 080h		;abad
	ret z			;abaf
	ld l,000h		;abb0
	ret			;abb2
tecla_4:		; L = 4 si el cursor arriba (fila 8 bit 5) o el 5 del teclado numerico (fila 10 bit 0)
	ld l,004h		;abb3
	ld c,008h		;abb5
	call lee_fila		;abb7   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;abba
	ret z			;abbc
	ld c,00ah		;abbd
	call lee_fila		;abbf   ; lee_fila: Lee la fila C del teclado (PPI
	and 001h		;abc2
	ret z			;abc4
	ld l,000h		;abc5
	ret			;abc7
tecla_5:		; L = 5 si el 8 del teclado numerico (fila 10 bit 3) o el cursor abajo (fila 8 bit 6)
	ld l,005h		;abc8
	ld c,00ah		;abca
	call lee_fila		;abcc   ; lee_fila: Lee la fila C del teclado (PPI
	and 008h		;abcf
	ret z			;abd1
	ld c,008h		;abd2
	call lee_fila		;abd4   ; lee_fila: Lee la fila C del teclado (PPI
	and 040h		;abd7
	ret z			;abd9
	ld l,000h		;abda
	ret			;abdc
tecla_6:		; L = 6 si ESC (fila 7 bit 2)
	ld l,006h		;abdd
	ld c,007h		;abdf
	call lee_fila		;abe1   ; lee_fila: Lee la fila C del teclado (PPI
	and 004h		;abe4
	ret z			;abe6
	ld l,000h		;abe7
	ret			;abe9
mando_dir:		; La palanca del mando A o, si no, la del B, pasada a codigo del juego por la tabla AC08 (arriba 5, derecha 3, abajo 4, izquierda 2; las diagonales 0)
	ld l,000h		;abea
	ld a,001h		;abec
	call mando_direccion		;abee   ; mando_direccion: La palanca del mando A (A = 1) o B (A = 2)
	or a			;abf1
	jp z,L_ABFE		;abf2
L_ABF5:
	ld hl,0ac08h		;abf5   ; la direccion del mando
	ld e,a			;abf8
	ld d,000h		;abf9
	add hl,de			;abfb   ; en codigo del juego (AC08)
	ld l,(hl)			;abfc
	ret			;abfd
L_ABFE:
	ld a,002h		;abfe
	call mando_direccion		;ac00   ; mando_direccion: La palanca del mando A (A = 1) o B (A = 2)
	or a			;ac03
	ret z			;ac04
	jp L_ABF5		;ac05

; ----------------------------------------------------------------------
; DATOS mando_a_tecla: De la palanca (0-8 como GTSTCK) al codigo del juego: 0,
;   5 (arriba), 0, 3 (derecha), 0, 4 (abajo), 0, 2 (izquierda), 0
;   0xac08..0xac11  (9 bytes)
DATA_mando_a_tecla:
	defb 000h,005h,000h,003h,000h,004h,000h,002h,000h	; ac08  .........

; ======================================================================
; CODIGO 0xac11..0xad3b  (298 bytes)
; ======================================================================


tecla_arriba_abajo:		; L = 5 si el cursor arriba (fila 8 bit 5), 1 si el cursor abajo (bit 6), 0 si ninguno
	ld hl,00005h		;ac11
	ld c,008h		;ac14
	call lee_fila		;ac16   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;ac19
	ret z			;ac1b
	ld l,001h		;ac1c
	ld c,008h		;ac1e
	call lee_fila		;ac20   ; lee_fila: Lee la fila C del teclado (PPI
	and 040h		;ac23
	ret z			;ac25
	ld l,000h		;ac26
	ret			;ac28
tecla_4b:		; L = 4 si el 2 del teclado numerico (fila 9 bit 5) o el cursor arriba (fila 8 bit 5): en los menus el 2 numerico hace de arriba
	ld l,004h		;ac29
	ld c,009h		;ac2b
	call lee_fila		;ac2d   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;ac30
	ret z			;ac32
	ld c,008h		;ac33
	call lee_fila		;ac35   ; lee_fila: Lee la fila C del teclado (PPI
	and 020h		;ac38
	ret z			;ac3a
	ld l,000h		;ac3b
	ret			;ac3d
direccion_nueva_b:		; Como direccion_nueva (AB19) con la otra lista de teclas (AC6B)
	ld hl,00002h		;ac3e   ; L = la direccion pulsada (lista B, AC6B)
	call direccion_pulsada_b		;ac41   ; direccion_pulsada_b: Como direccion_pulsada (AB46) con tecla_4b (2 numerico o arriba) en lugar de tec
	ld h,000h		;ac44
	inc l			;ac46
	dec l			;ac47
	jr z,L_AC66		;ac48
	ld a,l			;ac4a   ; 1 y 4 se cambian
	cp 001h		;ac4b
	jp nz,L_AC55		;ac4d
	ld l,004h		;ac50
	jp L_AC5C		;ac52
L_AC55:
	cp 004h		;ac55
	jp nz,L_AC5C		;ac57
	ld l,001h		;ac5a
L_AC5C:
	ld a,(0ab18h)		;ac5c   ; la misma que antes: 0
	cp l			;ac5f
	jr nz,L_AC66		;ac60
	ld l,000h		;ac62
	jr L_AC6A		;ac64
L_AC66:
	ld a,l			;ac66   ; nueva: se guarda
	ld (0ab18h),a		;ac67   ; 0xAB18 variable de direccion_nueva, direccion_nueva_b
L_AC6A:
	ret			;ac6a
direccion_pulsada_b:		; Como direccion_pulsada (AB46) con tecla_4b (2 numerico o arriba) en lugar de tecla_4 (5 numerico o arriba)
	call boton_disparo		;ac6b   ; boton_disparo: L = 1 si el boton 1 del mando A o del B, o el espacio (fila 8 bit 0)
	ld a,l			;ac6e
	or a			;ac6f
	ret nz			;ac70
	call tecla_2		;ac71   ; tecla_2: L = 2 si el 4 del teclado numerico (fila 9 bit 7) o el cursor izquierda (fila 8
	ld a,l			;ac74
	or a			;ac75
	ret nz			;ac76
	call tecla_3		;ac77   ; tecla_3: L = 3 si el 6 del teclado numerico (fila 10 bit 1) o el cursor derecha (fila 8 b
	ld a,l			;ac7a
	or a			;ac7b
	ret nz			;ac7c
	call tecla_4b		;ac7d   ; tecla_4b: L = 4 si el 2 del teclado numerico (fila 9 bit 5) o el cursor arriba (fila 8 bit
	ld a,l			;ac80
	or a			;ac81
	ret nz			;ac82
	call tecla_5		;ac83   ; tecla_5: L = 5 si el 8 del teclado numerico (fila 10 bit 3) o el cursor abajo (fila 8 bit
	ld a,l			;ac86
	or a			;ac87
	ret nz			;ac88
	call tecla_6		;ac89   ; tecla_6: L = 6 si ESC (fila 7 bit 2)
	ld a,l			;ac8c
	or a			;ac8d
	ret nz			;ac8e
	call mando_dir		;ac8f   ; mando_dir: La palanca del mando A o, si no, la del B, pasada a codigo del juego por la tabl
	ret			;ac92

; ----------------------------------------------------------------------
; ===== Restos de una proteccion de disquete (nadie lo llama): la misma firma "HPR-0006" en el byte 0xF0 de un sector que la de los disquetes de la Konami Game Collection =====
; ----------------------------------------------------------------------
disco_original:		; (cartucho) Comprueba el disquete: si no es el original se cuelga para siempre (ACCF). sin llamar en el cartucho; en el disco la nombra 7418 (ni AC93/ACA0 ni AF43/8DB8 aparecen fuera de AC93-8BAE). Es la rutina de la Konami Game Collection (KGC1 CD97) instruccion por instruccion; cambian el sector (41/14), la suma (0xE9/0x0A), el bufer (AD43/8000) y la marca inicial (0 aqui, 0xC3 alli: aqui un sector 41 que se lee sin error NO pasa)
	call disco_lee		;ac93   ; disco_lee: BDOS
	ld a,(0af43h)		;ac96   ; 0xAF43 disquete original (0xFF)
	or a			;ac99
	jp z,L_ACCF		;ac9a   ; cuelgue: `jp ACCF`
	jp L_ACCC		;ac9d   ; disco_bueno: Vuelve con A = 1
disco_lee:		; (cambiada en el disco) BDOS: DTA en AD43 (funcion 0x1A) y lectura absoluta del sector 0x29 (funcion 0x2F, 1 sector, unidad A) con el gancho de errores del disco (F323) cambiado a ACD2 mientras
	ld de,0ad43h		;aca0
	ld c,01ah		;aca3
	call 0f37dh		;aca5   ; BDOS 0x1A: DTA = AD43
	ld hl,(0f323h)		;aca8   ; el gancho de errores del disco de la BIOS (DISKVE)
	push hl			;acab
	ld hl,0af44h		;acac
	ld (0f323h),hl		;acaf   ; 0xF323 argumento de disco_lee
	ld hl,disco_error		;acb2
	ld (0af44h),hl		;acb5
	ld a,l			;acb8
	ld (0af43h),a		;acb9   ; 0xAF43 disquete original (0xFF)
	ld de,00029h		;acbc   ; sector 41
	ld hl,00100h		;acbf
	ld c,02fh		;acc2   ; BDOS 0x2F: leer sectores absolutos
	call 0f37dh		;acc4
	pop hl			;acc7
	ld (0f323h),hl		;acc8   ; 0xF323 argumento de disco_lee
	ret			;accb
L_ACCC:
	ld a,001h		;accc
	ret			;acce
L_ACCF:
	jp L_ACCF		;accf
disco_error:		; El gancho de errores durante la lectura: con error 4 u 8 busca a mano el sector con la marca (suma de 512 bytes = 0xE9) en lo leido y mira si lleva "HPR-0006" 0xF0 bytes mas alla. Marca AF43 = 0xFF si si
	ld a,c			;acd2
	cp 004h		;acd3
	jr z,L_ACDB		;acd5
	cp 008h		;acd7
	jr nz,L_AD34		;acd9
L_ACDB:
	ld hl,0ad43h		;acdb
	push hl			;acde
	call suma_512		;acdf   ; suma_512: Suma de los 512 bytes de HL (en A)
	cp 0e9h		;ace2
	pop hl			;ace4
	jr z,disco_marca		;ace5
	ld hl,0d000h		;ace7   ; (cartucho) si no, lo busca entre 0xD000 y 0xFFFF: cada 0xE5
	ld bc,03000h		;acea
L_ACED:
	ld a,0e5h		;aced   ; (cartucho) cada 0xE5 (relleno de sector vacio) puede ser el principio
	cp (hl)			;acef
	call z,L_ACFB		;acf0
	inc hl			;acf3
	dec bc			;acf4
	ld a,b			;acf5
	or c			;acf6
	jr nz,L_ACED		;acf7
	jr L_AD34		;acf9
L_ACFB:
	push bc			;acfb
	push hl			;acfc
	call suma_512		;acfd   ; suma_512: Suma de los 512 bytes de HL (en A)
	cp 0e9h		;ad00
	jr nz,L_AD0A		;ad02
	pop hl			;ad04
	pop bc			;ad05
	inc sp			;ad06
	inc sp			;ad07
	jr disco_marca		;ad08
L_AD0A:
	pop hl			;ad0a
	pop bc			;ad0b
	ret			;ad0c
suma_512:		; Suma de los 512 bytes de HL (en A)
	ld bc,00200h		;ad0d
	sub a			;ad10
L_AD11:
	add a,(hl)			;ad11   ; la suma de 512 bytes
	inc hl			;ad12
	dec bc			;ad13
	ld e,a			;ad14
	ld a,b			;ad15
	or c			;ad16
	ld a,e			;ad17
	jr nz,L_AD11		;ad18
	ret			;ad1a
disco_marca:		; Compara los 8 bytes de HL + 0xF0 con "HPR-0006": AF43 = 0xFF si estan
	ld bc,000f0h		;ad1b
	add hl,bc			;ad1e
	ld de,0ad3bh		;ad1f
	ld b,008h		;ad22
L_AD24:
	ld a,(de)			;ad24
	cp (hl)			;ad25
	jr nz,L_AD34		;ad26
	inc hl			;ad28
	inc de			;ad29
	djnz L_AD24		;ad2a
	ld a,0ffh		;ad2c
	ld (0af43h),a		;ad2e   ; 0xAF43 disquete original (0xFF)
	ld c,000h		;ad31
	ret			;ad33
L_AD34:
	sub a			;ad34
	ld (0af43h),a		;ad35   ; 0xAF43 disquete original (0xFF)
	ld c,000h		;ad38
	ret			;ad3a

; ----------------------------------------------------------------------
; DATOS marca_disco: "HPR-0006": la marca del disquete original (prog:AD1B)
;   0xad3b..0xad43  (8 bytes)
DATA_marca_disco:
	defb 048h,050h,052h,02dh,030h,030h,030h,036h	; ad3b  HPR-0006

; ----------------------------------------------------------------------
; DATOS disco_dta: El sector leido del disco (DTA, 512 bytes)
;   0xad43..0xaf43  (512 bytes)
DATA_disco_dta:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad43  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad53  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad73  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad83  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad93  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ada3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adb3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adc3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; add3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ade3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adf3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae03  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae33  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae43  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae53  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae73  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae83  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae93  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aea3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aeb3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aec3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aed3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aee3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aef3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af03  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af33  ................

; ----------------------------------------------------------------------
; DATOS disco_vars: (cartucho) AF43 = 0xFF si el disquete es el original; 8DB8
;   la direccion del gancho de errores (ACD2); 8DBE la cancion
;   0xaf43..0xaf4c  (9 bytes)
DATA_disco_vars:
	defb 000h,000h,000h,000h,000h,016h,001h,061h,001h	; af43  .......a.

; ----------------------------------------------------------------------
; DATOS paleta (tramo): (cartucho) Paleta de partida: 16 colores, 2 bytes cada
;   uno (0RRR0BBB, 00000GGG) para el puerto 0x9A
;   0xaf4c..0xaf66  (26 bytes)  de 0xaf46..0xaf66 (32 bytes)
DATA_paleta_AF4C:
	defb 065h,002h,011h,006h,027h,006h,061h,006h,066h,006h,061h,006h,027h,003h,051h,001h	; af4c  e...'.a.f.a.'.Q.
	defb 073h,003h,061h,006h,011h,004h,055h,005h,027h,003h	; af5c  s.a...U.'.

; ======================================================================
; CODIGO 0xaf66..0xb0e1  (379 bytes)
; ======================================================================


L_AF66:
	ld a,(0fcc1h)		;af66
	ld hl,00006h		;af69
	call 0000ch		;af6c   ; BIOS RDSLT - Reads the value of an address in another slot
	ld hl,00000h		;af6f
	ld (0d200h),hl		;af72   ; 0xD200 variable de vram_a_c000
	ld (0d202h),hl		;af75   ; 0xD202 variable de espera_vdp, interrupcion, lmmc
	ld (0d200h),a		;af78   ; 0xD200 variable de vram_a_c000
	inc a			;af7b
	ld (0d202h),a		;af7c   ; 0xD202 variable de espera_vdp, interrupcion, lmmc
	ld a,(0fcc1h)		;af7f
	ld hl,00007h		;af82
	call 0000ch		;af85   ; BIOS RDSLT - Reads the value of an address in another slot
	ld hl,00000h		;af88
	ld (0d204h),hl		;af8b
	ld (0d206h),hl		;af8e   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	ld (0d208h),hl		;af91   ; 0xD208 variable de pon_color, pon_paleta
	ld (0d20ah),hl		;af94   ; 0xD20A variable de borra_pagina0, hmmc, hmmm
	ld (0d204h),a		;af97
	inc a			;af9a
	ld (0d206h),a		;af9b   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	inc a			;af9e
	ld (0d208h),a		;af9f   ; 0xD208 variable de pon_color, pon_paleta
	inc a			;afa2
	ld (0d20ah),a		;afa3   ; 0xD20A variable de borra_pagina0, hmmc, hmmm
	di			;afa6
	xor a			;afa7
	ld (0d226h),a		;afa8   ; 0xD226 variable de hmmm, hmmv
	ld (0d22bh),a		;afab
	call cadena_quita		;afae   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,001h		;afb1
	call cadena_quita		;afb3   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,002h		;afb6
	call cadena_quita		;afb8   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,003h		;afbb
	call cadena_quita		;afbd   ; cadena_quita: Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	ld a,0c9h		;afc0
	ld (0d21eh),a		;afc2
	ld a,0c3h		;afc5
	ld (00038h),a		;afc7
	ld (0fd9fh),a		;afca
	ld hl,interrupcion		;afcd
	ld (00039h),hl		;afd0
	ld (0fda0h),hl		;afd3
	ld a,00ah		;afd6
	ld bc,(0d206h)		;afd8   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;afdc
	ld (0f3dfh),a		;afde
	ld a,080h		;afe1
	out (c),a		;afe3
	ld a,000h		;afe5
	out (c),a		;afe7
	ld (0f3e0h),a		;afe9
	ld a,081h		;afec
	out (c),a		;afee
	ld a,01fh		;aff0
	out (c),a		;aff2
	ld (0f3e1h),a		;aff4
	ld a,082h		;aff7
	out (c),a		;aff9
	xor a			;affb
	ld (0f3e6h),a		;affc
	out (c),a		;afff
	ld a,087h		;b001
	out (c),a		;b003
	ld a,080h		;b005
	ld (0ffe8h),a		;b007
	out (c),a		;b00a
	ld a,089h		;b00c
	out (c),a		;b00e
	ld a,064h		;b010
	out (c),a		;b012
	ld a,093h		;b014
	out (c),a		;b016
	ld a,03bh		;b018
	out (c),a		;b01a
	ld a,095h		;b01c
	out (c),a		;b01e
	ld a,005h		;b020
	out (c),a		;b022
	ld a,096h		;b024
	out (c),a		;b026
pon_paleta:		; R#8 = 0x2A (VRAM de 64 KB, sprites apagados) y la paleta de partida (AF46)
	di			;b028
	ld bc,(0d206h)		;b029   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	ld a,02ah		;b02d
	out (c),a		;b02f
	ld (0ffe7h),a		;b031   ; 0xFFE7 variable de pon_paleta
	ld a,088h		;b034
	out (c),a		;b036
	xor a			;b038
	out (c),a		;b039
	ld a,090h		;b03b
	out (c),a		;b03d
	ld hl,0af46h		;b03f
	ld bc,(0d208h)		;b042   ; los 16 colores por el puerto 0x9A
	ld b,010h		;b046
L_B048:
	ld a,(hl)			;b048   ; rojo y azul
	out (c),a		;b049
	inc hl			;b04b
	ld a,(hl)			;b04c   ; verde
	out (c),a		;b04d
	inc hl			;b04f
	djnz L_B048		;b050
	ret			;b052
pon_screen7:		; R#0 = 0x0A (G6, SCREEN 7), pantalla encendida y la interrupcion (en el cartucho SIN LLAMAR; en el disco la nombra A5A3)
	di			;b053
	ld a,00ah		;b054
	ld bc,(0d206h)		;b056   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b05a
	ld (0f3dfh),a		;b05c   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;b05f
	out (c),a		;b061
	ld a,000h		;b063
	out (c),a		;b065
	ld (0f3e0h),a		;b067   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;b06a
	out (c),a		;b06c
	call interrupcion_on		;b06e   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ei			;b071
	ret			;b072
pon_screen8:		; R#0 = 0x0E (G7, SCREEN 8), pantalla encendida y la interrupcion (en el cartucho SIN LLAMAR; en el disco la nombra 647A)
	di			;b073
	ld a,00eh		;b074
	ld bc,(0d206h)		;b076   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b07a
	ld (0f3dfh),a		;b07c   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;b07f
	out (c),a		;b081
	ld a,000h		;b083
	out (c),a		;b085
	ld (0f3e0h),a		;b087   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;b08a
	out (c),a		;b08c
	call interrupcion_on		;b08e   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ei			;b091
	ret			;b092

; ----------------------------------------------------------------------
; ===== La interrupcion: 0x0038 (la RAM en la pagina 0) y H.TIMI saltan aqui =====
; ----------------------------------------------------------------------
interrupcion:		; Lee S#0 (o S#15 si hay otro puesto), corre la cadena de D20E (hasta cuatro rutinas) y cuenta 0..16
	push af			;b093   ; se guardan los registros
	push bc			;b094
	push de			;b095
	push hl			;b096
	ld a,(0ffeeh)		;b097   ; R#15 que hay puesto (FFEE)
	or a			;b09a
	jp z,L_B0BE		;b09b   ; 0: lee S#0 directamente
	ld h,a			;b09e   ; H = el R#15 que habia
	xor a			;b09f   ; R#15 = 0...
	ld bc,(0d206h)		;b0a0   ; si no, pasa a S#0, lo lee y deja R#15 como estaba
	out (c),a		;b0a4   ; ...para leer S#0
	ld a,08fh		;b0a6
	out (c),a		;b0a8
	ld l,c			;b0aa   ; L = el puerto de registros
	ld bc,(0d202h)		;b0ab   ; 0xD202 argumento de prepara_vdp
	in a,(c)		;b0af   ; S#0 (y con eso se reconoce la interrupcion)
	ld (0d20ch),a		;b0b1   ; 0xD20C variable de interrupcion
	ld c,l			;b0b4   ; C = el puerto de registros otra vez
	out (c),h		;b0b5   ; R#15 como estaba
	ld a,08fh		;b0b7
	out (c),a		;b0b9
	jp L_B0C7		;b0bb
L_B0BE:
	ld bc,(0d202h)		;b0be   ; 0xD202 argumento de prepara_vdp
	in a,(c)		;b0c2
	ld (0d20ch),a		;b0c4   ; 0xD20C variable de interrupcion
L_B0C7:
	call 0d20eh		;b0c7   ; la cadena de la interrupcion: hasta cuatro `call` (D20E)
	ld a,(0b0e1h)		;b0ca   ; la cuenta de 0 a 16 de B0E1
	inc a			;b0cd
	ld (0b0e1h),a		;b0ce   ; 0xB0E1 variable de interrupcion
	cp 011h		;b0d1
	jp c,L_B0DA		;b0d3
	xor a			;b0d6
	ld (0b0e1h),a		;b0d7   ; 0xB0E1 variable de interrupcion
L_B0DA:
	pop hl			;b0da
	pop de			;b0db
	pop bc			;b0dc
	pop af			;b0dd
	ei			;b0de
	reti		;b0df   ; la salida: la de un gancho de la BIOS no vuelve a la BIOS

; ----------------------------------------------------------------------
; DATOS cuenta_17: (cartucho) Cuenta de 0 a 16 que la interrupcion pasa cada
;   cuadro
;   0xb0e1..0xb0e2  (1 bytes)
DATA_cuenta_17:
	defb 001h	; b0e1

; ======================================================================
; CODIGO 0xb0e2..0xb4f7  (1045 bytes)
; ======================================================================


cadena_pon:		; Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion: `call HL / di` en D20E + 4*A
	di			;b0e2   ; HL = D20E + A * 4: la ranura
	push hl			;b0e3
	ld hl,0d20eh		;b0e4
	add a,a			;b0e7
	add a,a			;b0e8
	ld e,a			;b0e9
	ld d,000h		;b0ea
	add hl,de			;b0ec
	ld (hl),0cdh		;b0ed   ; `call`
	inc hl			;b0ef
	pop de			;b0f0
	ld (hl),e			;b0f1   ; la direccion
	inc hl			;b0f2
	ld (hl),d			;b0f3
	inc hl			;b0f4
	ld (hl),0f3h		;b0f5   ; `di` detras: la siguiente vuelve con las interrupciones cerradas
	ret			;b0f7
cadena_quita:		; Vacia la ranura A (0-3) de la cadena de la interrupcion (4 nops)
	di			;b0f8
	push de			;b0f9
	push hl			;b0fa
	ld hl,0d20eh		;b0fb   ; HL = D20E + A * 4
	add a,a			;b0fe
	add a,a			;b0ff
	ld e,a			;b100
	ld d,000h		;b101
	add hl,de			;b103
	xor a			;b104   ; cuatro ceros: cuatro nops
	ld (hl),a			;b105
	inc hl			;b106
	ld (hl),a			;b107
	inc hl			;b108
	ld (hl),a			;b109
	inc hl			;b10a
	ld (hl),a			;b10b
	pop hl			;b10c
	pop de			;b10d
	ret			;b10e
interrupcion_on:		; El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1: la interrupcion de cuadro encendida; ei
	di			;b10f
	push af			;b110
	push bc			;b111
	ld a,0c3h		;b112
	ld (00038h),a		;b114
	ld (0fd9fh),a		;b117   ; 0xFD9F variable de interrupcion_on, prepara_vdp
	ld bc,0b093h		;b11a
	ld (00039h),bc		;b11d
	ld (0fda0h),bc		;b121   ; 0xFDA0 argumento de interrupcion_on
	ld a,(0f3e0h)		;b125   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	or 020h		;b128
	ld bc,(0d206h)		;b12a   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b12e
	ld (0f3e0h),a		;b130   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;b133
	out (c),a		;b135
	pop bc			;b137
	pop af			;b138
	ei			;b139
	ret			;b13a
interrupcion_off:		; IE1 (R#0) e IE0 (R#1) apagados: ninguna interrupcion del VDP
	di			;b13b
	push af			;b13c
	push bc			;b13d
	ld a,(0f3dfh)		;b13e   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	and 0efh		;b141
	ld bc,(0d206h)		;b143   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b147
	ld (0f3dfh),a		;b149   ; 0xF3DF variable de interrupcion_off, pon_screen7, pon_screen8
	ld a,080h		;b14c
	out (c),a		;b14e
	ld a,(0f3e0h)		;b150   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	and 0dfh		;b153
	ld bc,(0d206h)		;b155   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b159
	ld (0f3e0h),a		;b15b   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld a,081h		;b15e
	out (c),a		;b160
	pop bc			;b162
	pop af			;b163
	ret			;b164
pon_color:		; Color C (0x54 + n) de la paleta = la entrada A de la paleta de partida (AF46)  (SIN LLAMAR)
	push af			;b165   ; se guardan los registros
	push bc			;b166
	push de			;b167
	push hl			;b168
	add a,a			;b169   ; A * 2: la entrada de la paleta
	ld e,a			;b16a   ; E = A * 2
	di			;b16b   ; sin interrupciones mientras se escribe al VDP
	ld a,c			;b16c   ; el color: C - 0x54
	sub 054h		;b16d
	ld bc,(0d206h)		;b16f   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b173   ; R#16 = el color de la paleta
	ld a,090h		;b175   ; al R#16
	out (c),a		;b177
	ei			;b179   ; otra vez con interrupciones
	ld d,000h		;b17a   ; DE = A * 2
	ld hl,0af46h		;b17c   ; la entrada A de la paleta de partida
	add hl,de			;b17f   ; HL = la entrada A de la paleta (02BC)
	ld bc,(0d208h)		;b180   ; 0xD208 variable de pon_color, pon_paleta, prepara_vdp
	ld a,(hl)			;b184   ; rojo y azul
	out (c),a		;b185   ; al puerto de la paleta
	inc hl			;b187
	ld a,(hl)			;b188   ; verde
	out (c),a		;b189   ; al puerto de la paleta
	pop hl			;b18b
	pop de			;b18c
	pop bc			;b18d
	pop af			;b18e
	ret			;b18f
vram_lee_dir:		; Direccion de VRAM para LEER: A = bloque de 16 KB, HL = direccion (R#14 y puerto 0x99)
	call espera_vdp		;b190   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	push bc			;b193
	push hl			;b194
	ld b,001h		;b195
	jp L_B1A1		;b197
vram_escribe_dir:		; Direccion de VRAM para ESCRIBIR: A = 0x40 | bloque de 16 KB, HL = direccion (R#14 y puerto 0x99)
	call espera_vdp		;b19a   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	push bc			;b19d
	push hl			;b19e
	ld b,000h		;b19f
L_B1A1:
	sla h		;b1a1   ; H = la direccion de VRAM, bits 14-15 a B (con lo que trajera de A)
	rl b		;b1a3   ; al R#14
	sla h		;b1a5
	rl b		;b1a7
	srl h		;b1a9
	srl h		;b1ab
	add a,h			;b1ad
	ld h,a			;b1ae
	ld a,b			;b1af   ; A = los bits altos (R#14)
	di			;b1b0
	ld bc,(0d206h)		;b1b1   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b1b5   ; R#14...
	ld a,08eh		;b1b7   ; ...= 0x8E
	out (c),a		;b1b9
	ld (0ffedh),a		;b1bb   ; 0xFFED variable de vram_escribe_dir
	ld a,l			;b1be   ; el byte bajo de la direccion
	out (c),a		;b1bf
	ld a,h			;b1c1   ; el alto, con el bit de escribir (0x40) sumado en A
	out (c),a		;b1c2
	pop hl			;b1c4
	pop bc			;b1c5
	ei			;b1c6
	ret			;b1c7
L_B1C8:
	ret			;b1c8
espera_vdp:		; Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	push af			;b1c9
	push bc			;b1ca
	di			;b1cb
	ld a,002h		;b1cc
	ld (0ffeeh),a		;b1ce   ; 0xFFEE variable de espera_vdp, interrupcion
	ld bc,(0d206h)		;b1d1   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b1d5
	ld a,08fh		;b1d7
	out (c),a		;b1d9
	ei			;b1db
	ld bc,(0d202h)		;b1dc   ; 0xD202 argumento de prepara_vdp
L_B1E0:
	in a,(c)		;b1e0
	and 001h		;b1e2
	jp nz,L_B1E0		;b1e4
	di			;b1e7
	xor a			;b1e8
	ld (0ffeeh),a		;b1e9   ; 0xFFEE variable de espera_vdp, interrupcion
	ld bc,(0d206h)		;b1ec   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b1f0
	ld a,08fh		;b1f2
	out (c),a		;b1f4
	ei			;b1f6
	pop bc			;b1f7
	pop af			;b1f8
	ret			;b1f9
borra_pagina1:		; HMMV de toda la pagina 1 con el byte A (SIN LLAMAR)
	push bc			;b1fa
	push hl			;b1fb
	ld h,001h		;b1fc
	jp L_B205		;b1fe
borra_pagina0:		; HMMV de toda la pagina 0 con el byte A (512 x 212 = 0x200 x 0xD4)
	push bc			;b201
	push hl			;b202
	ld h,000h		;b203
L_B205:
	ld l,a			;b205   ; L = el byte con que se rellena (A)
	ld bc,(0d206h)		;b206   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	call espera_vdp		;b20a   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	di			;b20d   ; sin interrupciones
	ld a,024h		;b20e   ; R#36 en adelante, con autoincremento (R#17 = 0x24)
	out (c),a		;b210
	ld a,091h		;b212
	out (c),a		;b214
	ei			;b216
	ld bc,(0d20ah)		;b217   ; el puerto de registros indirectos (R#17 los va contando)
	xor a			;b21b
	out (c),a		;b21c   ; R#36-37: DX = 0
	out (c),a		;b21e
	out (c),a		;b220   ; R#38: DY = 0...
	out (c),h		;b222   ; R#39: la pagina (H)
	out (c),a		;b224   ; R#40-41: NX = 0 (512: todo el ancho)
	out (c),a		;b226
	ld h,0d4h		;b228   ; NY = 0xD4 (212 lineas)
	out (c),h		;b22a   ; R#42
	out (c),a		;b22c   ; R#43
	out (c),l		;b22e   ; R#44: el byte del relleno
	out (c),a		;b230   ; R#45: ARG = 0
	ld a,0c0h		;b232   ; HMMV
	out (c),a		;b234
	pop hl			;b236   ; se recuperan HL y BC
	pop bc			;b237
	ret			;b238
hmmc_lento:		; HMMC con la orden 0xF0 (A = 1: R#45 = 1, el otro sentido) desde HL: B x C puntos a (D, E)
	ld a,0f0h		;b239
	ld (0d222h),a		;b23b   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	ld a,001h		;b23e
	jp L_B249		;b240
hmmc:		; Orden HMMC (0xF0): manda los bytes de HL a la pantalla, un rectangulo de B x C en X = D * 2, Y = E
	ld a,0f0h		;b243
	ld (0d222h),a		;b245   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	xor a			;b248
L_B249:
	push bc			;b249   ; BC (el tamano) dos veces en la pila
	push bc			;b24a
	push af			;b24b   ; A (la pagina) a la pila
	call espera_vdp		;b24c   ; que acabe la orden de antes
	di			;b24f
	ld a,024h		;b250   ; R#17 = 0x24: R#36 en adelante, con autoincremento
	ld bc,(0d206h)		;b252   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b256   ; R#17...
	ld a,091h		;b258
	out (c),a		;b25a
	ei			;b25c
	ld bc,(0d20ah)		;b25d   ; el puerto de registros indirectos
	xor a			;b261   ; A = 0, B = 0
	ld b,a			;b262
	sla d		;b263   ; DX = D * 2 (en SCREEN 7 un byte son 2 puntos)
	rla			;b265
	out (c),d		;b266   ; R#36: DX bajo
	out (c),a		;b268   ; R#37: DX alto (el bit que salio)
	pop af			;b26a   ; A = la pagina
	out (c),e		;b26b   ; R#38: DY = E
	out (c),a		;b26d   ; R#39: la pagina
	pop de			;b26f   ; DE = el tamano
	xor a			;b270
	sla d		;b271   ; NX = D * 2
	rla			;b273
	out (c),d		;b274   ; R#40: NX bajo
	out (c),a		;b276   ; R#41: NX alto
	out (c),e		;b278   ; R#42: NY = E
	out (c),b		;b27a   ; R#43: 0
	ld a,(hl)			;b27c   ; el primer byte va en R#44
	inc hl			;b27d
	out (c),a		;b27e   ; R#44
	out (c),b		;b280   ; R#45: ARG = 0
	ld a,(0d222h)		;b282   ; la orden...
	out (c),a		;b285   ; ...R#46: empieza
	di			;b287   ; los demas por el puerto 0x9B (R#44 sin autoincremento)
	ld bc,(0d206h)		;b288   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	ld a,0ach		;b28c   ; R#17 = 0xAC: R#44 fijo
	out (c),a		;b28e
	ld a,091h		;b290
	out (c),a		;b292
	ei			;b294
	ld bc,(0d20ah)		;b295   ; 0xD20A variable de borra_pagina0, hmmc, hmmm
	pop de			;b299
L_B29A:
	ld b,d			;b29a   ; C filas de B bytes
	otir		;b29b
	dec e			;b29d
	jp nz,L_B29A		;b29e
	ret			;b2a1
lmmc_op:		; LMMC con la operacion logica A (0xB0 | op): los bytes de HL a la pantalla, punto a punto (SIN LLAMAR)
	or 0b0h		;b2a2
	ld (0d222h),a		;b2a4   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	ld a,001h		;b2a7
	jp lmmc		;b2a9   ; lmmc: LMMC
L_B2AC:
	or 0b0h		;b2ac
	ld (0d222h),a		;b2ae   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	xor a			;b2b1
lmmc:		; (cartucho) LMMC: manda los bytes de HL a la pantalla esperando a que el VDP pida cada uno (S#2 TR)
	push bc			;b2b2   ; BC (el tamano) a la pila
	push af			;b2b3   ; A (la pagina) a la pila
	call espera_vdp		;b2b4   ; que acabe la orden de antes
	di			;b2b7
	ld a,024h		;b2b8   ; R#17 = 0x24: R#36 en adelante, con autoincremento
	ld bc,(0d206h)		;b2ba   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b2be
	ld a,091h		;b2c0
	out (c),a		;b2c2
	ei			;b2c4
	ld bc,(0d20ah)		;b2c5   ; el puerto de registros indirectos
	xor a			;b2c9   ; A = 0, B = 0
	ld b,a			;b2ca
	sla d		;b2cb   ; DX = D * 2 (en SCREEN 7 un byte son 2 puntos)
	rla			;b2cd
	out (c),d		;b2ce   ; R#36: DX bajo
	out (c),a		;b2d0   ; R#37: DX alto
	pop af			;b2d2   ; A = la pagina
	out (c),e		;b2d3   ; R#38: DY = E
	out (c),a		;b2d5   ; R#39: la pagina
	pop de			;b2d7   ; DE = el tamano
	xor a			;b2d8
	sla d		;b2d9   ; NX = D * 2
	rla			;b2db
	out (c),d		;b2dc   ; R#40
	out (c),a		;b2de   ; R#41
	out (c),e		;b2e0   ; R#42: NY = E
	out (c),b		;b2e2   ; R#43: 0
	ld a,(hl)			;b2e4   ; el primer byte...
	inc hl			;b2e5
	out (c),a		;b2e6   ; ...R#44
	out (c),b		;b2e8   ; R#45: ARG = 0
	ld a,(0d222h)		;b2ea   ; la orden (LMMC con su operacion)...
	out (c),a		;b2ed   ; ...R#46: empieza
	di			;b2ef
	ld bc,(0d206h)		;b2f0   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	ld a,0ach		;b2f4   ; R#17 = 0xAC: R#44 fijo para los demas
	out (c),a		;b2f6
	ld a,091h		;b2f8
	out (c),a		;b2fa
	ld a,002h		;b2fc   ; R#15 = 2...
	out (c),a		;b2fe
	ld a,08fh		;b300   ; ...para leer S#2 (TR: listo para otro byte)
	out (c),a		;b302
	ld a,(0d202h)		;b304   ; parchea el `in a,(n)` con el puerto de estado (D202)
	ld (L_B30E+1),a		;b307
	ld bc,(0d20ah)		;b30a   ; 0xD20A variable de borra_pagina0, hmmc, hmmm
L_B30E:
	in a,(001h)		;b30e   ; (cartucho) el estado (S#2; el puerto parcheado en 8598)
	bit 0,a		;b310   ; CE a 0: la orden acabo
	jr z,L_B31E		;b312
	bit 7,a		;b314   ; TR: el VDP pide otro byte
	jp z,L_B30E		;b316
	outi		;b319   ; el siguiente por el puerto 0x9B
	jp L_B30E		;b31b
L_B31E:
	call espera_vdp		;b31e   ; espera_vdp: Espera a que acabe la orden del VDP en marcha (S#2 bit 0, CE) y deja R#15 en 0
	ei			;b321
	ret			;b322
lmmm_op_00:		; LMMM (0x90 | op) copia con operacion logica, DIX = 0, DIY = 1 (SIN LLAMAR)
	or 090h		;b323
	ld (0d222h),a		;b325   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	jp L_B348		;b328
lmmm_op_10:		; LMMM (0x90 | op), DIX = 1, DIY = 0 (SIN LLAMAR)
	or 090h		;b32b
	ld (0d222h),a		;b32d   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	jp L_B377		;b330
lmmm_op_11:		; LMMM (0x90 | op), DIX = 1, DIY = 1 (SIN LLAMAR)
	or 090h		;b333
	ld (0d222h),a		;b335   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	jp L_B358		;b338
lmmm_op_0:		; LMMM (0x90 | op), DIX = 0, DIY = 0 (SIN LLAMAR)
	or 090h		;b33b
	ld (0d222h),a		;b33d   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
	jp L_B368		;b340
hmmm_01:		; HMMM (0xD0) copia un rectangulo de VRAM a VRAM: de (D, E) a (H, L), tamano B x C, hacia la izquierda y abajo
	ld a,0d0h		;b343
	ld (0d222h),a		;b345   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
L_B348:
	xor a			;b348
	ld (0d220h),a		;b349   ; 0xD220 variable de hmmm, hmmm_00, hmmm_01
	inc a			;b34c
	ld (0d221h),a		;b34d   ; 0xD221 variable de hmmm, hmmm_00, hmmm_01
	jp L_B380		;b350
hmmm_11:		; HMMM (0xD0) hacia la izquierda y arriba
	ld a,0d0h		;b353
	ld (0d222h),a		;b355   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
L_B358:
	ld a,001h		;b358
	ld (0d220h),a		;b35a   ; 0xD220 variable de hmmm, hmmm_00, hmmm_01
	ld (0d221h),a		;b35d   ; 0xD221 variable de hmmm, hmmm_00, hmmm_01
	jp L_B380		;b360
hmmm_00:		; HMMM (0xD0) hacia la derecha y abajo (SIN LLAMAR)
	ld a,0d0h		;b363
	ld (0d222h),a		;b365   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
L_B368:
	or a			;b368
	ld (0d220h),a		;b369   ; 0xD220 variable de hmmm, hmmm_00, hmmm_01
	ld (0d221h),a		;b36c   ; 0xD221 variable de hmmm, hmmm_00, hmmm_01
	jp L_B380		;b36f
hmmm:		; HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba): origen (D, E), destino (H, L), tamano B x C
	ld a,0d0h		;b372
	ld (0d222h),a		;b374   ; 0xD222 variable de hmmc, hmmc_lento, hmmm
L_B377:
	ld a,001h		;b377
	ld (0d220h),a		;b379   ; 0xD220 variable de hmmm, hmmm_00, hmmm_01
	xor a			;b37c
	ld (0d221h),a		;b37d   ; 0xD221 variable de hmmm, hmmm_00, hmmm_01
L_B380:
	push bc			;b380   ; BC (el tamano) a la pila
	call espera_vdp		;b381   ; que acabe la orden de antes
	di			;b384
	ld a,020h		;b385   ; R#32 en adelante: SX, SY, DX, DY, NX, NY
	ld bc,(0d206h)		;b387   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b38b   ; R#17...
	ld a,091h		;b38d
	out (c),a		;b38f
	ei			;b391
	ld bc,(0d20ah)		;b392   ; el puerto de registros indirectos
	xor a			;b396   ; A = 0, B = 0
	ld b,a			;b397
	sla d		;b398   ; SX = D * 2
	rla			;b39a
	out (c),d		;b39b   ; R#32: SX bajo
	out (c),a		;b39d   ; R#33: SX alto
	out (c),e		;b39f   ; R#34: SY = E
	ld a,(0d220h)		;b3a1   ; la pagina de origen...
	out (c),a		;b3a4   ; ...R#35
	xor a			;b3a6
	sla h		;b3a7   ; DX = H * 2
	rla			;b3a9
	out (c),h		;b3aa   ; R#36: DX bajo
	out (c),a		;b3ac   ; R#37: DX alto
	out (c),l		;b3ae   ; R#38: DY = L
	ld a,(0d221h)		;b3b0   ; la pagina de destino...
	out (c),a		;b3b3   ; ...R#39
	pop de			;b3b5   ; DE = el tamano
	xor a			;b3b6
	sla d		;b3b7   ; NX = D * 2
	rla			;b3b9
	out (c),d		;b3ba   ; R#40
	out (c),a		;b3bc   ; R#41
	out (c),e		;b3be   ; R#42: NY = E
	out (c),b		;b3c0   ; R#43: 0
	out (c),b		;b3c2   ; R#44: 0
	ld a,(0d226h)		;b3c4   ; el ARG (la direccion)...
	out (c),a		;b3c7   ; ...R#45
	ld a,(0d222h)		;b3c9   ; la orden
	out (c),a		;b3cc   ; R#46: la orden, que empieza
	ei			;b3ce
	ret			;b3cf
linea:		; Orden LINE (0x70 | op en A): de (H, L) a (D, E) con el color de la pila
	push af			;b3d0   ; A (la orden) y BC a la pila
	push bc			;b3d1
	call espera_vdp		;b3d2   ; que acabe la orden de antes
	di			;b3d5
	ld bc,(0d206h)		;b3d6   ; R#17 = 0x24: R#36 en adelante
	ld a,024h		;b3da
	out (c),a		;b3dc
	ld a,091h		;b3de
	out (c),a		;b3e0
	ld bc,(0d20ah)		;b3e2   ; el puerto de registros indirectos
	xor a			;b3e6
	ld b,h			;b3e7   ; B = la X de partida
	sla h		;b3e8   ; DX = H * 2
	rla			;b3ea
	out (c),h		;b3eb   ; R#36
	out (c),a		;b3ed   ; R#37
	xor a			;b3ef
	out (c),l		;b3f0   ; R#38: DY = L
	out (c),a		;b3f2   ; R#39: 0
	ld a,b			;b3f4   ; la X de partida...
	sub d			;b3f5   ; ...- la de llegada: el largo en X
	ld d,004h		;b3f6   ; hacia la izquierda (bit 2 de ARG) si sale positivo
	jp nc,L_B3FF		;b3f8
	ld d,000h		;b3fb   ; si no, hacia la derecha...
	neg		;b3fd   ; ...y el largo en positivo
L_B3FF:
	ld h,a			;b3ff   ; DX: hacia la izquierda si hace falta (R#45 bit 2)
	ld a,l			;b400
	sub e			;b401
	ld e,008h		;b402
	jp nc,L_B40B		;b404
	ld e,000h		;b407   ; DY: hacia arriba (bit 3)
	neg		;b409
L_B40B:
	ld l,a			;b40b   ; el mayor de los dos lados es el largo de la linea
	cp h			;b40c
	jp c,L_B421		;b40d
	xor a			;b410   ; mas ancha que alta: NX = ancho, NY = alto, MAJ 0
	out (c),l		;b411
	out (c),a		;b413
	sla h		;b415
	rla			;b417
	out (c),h		;b418
	out (c),a		;b41a
	ld a,001h		;b41c   ; MAJ = 1 (R#45 bit 0)
	jp L_B42F		;b41e
L_B421:
	xor a			;b421   ; mas alta que ancha: al reves
	sla h		;b422
	rla			;b424
	out (c),h		;b425
	out (c),a		;b427
	xor a			;b429
	out (c),l		;b42a
	out (c),a		;b42c
	xor a			;b42e
L_B42F:
	or d			;b42f   ; los sentidos y MAJ en R#45
	or e			;b430
	pop hl			;b431   ; el color
	out (c),h		;b432
	out (c),a		;b434
	pop af			;b436
	or 070h		;b437   ; LINE con su operacion
	out (c),a		;b439
	ei			;b43b
	ret			;b43c
hmmv_atras:		; HMMV (0x0C... A = 1: sentido al reves) (de prog:B444)
	push af			;b43d
	push bc			;b43e
	ld a,001h		;b43f
	jp L_B447		;b441
hmmv:		; HMMV: rellena un rectangulo B x C en (D * 2, E) con el byte L
	push af			;b444
	push bc			;b445
	xor a			;b446
L_B447:
	push af			;b447   ; A (el color) a la pila
	call espera_vdp		;b448   ; que acabe la orden de antes
	di			;b44b
	ld a,024h		;b44c   ; R#17 = 0x24: R#36 en adelante, con autoincremento
	ld bc,(0d206h)		;b44e   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b452
	ld a,091h		;b454
	out (c),a		;b456
	ei			;b458
	ld bc,(0d20ah)		;b459   ; el puerto de registros indirectos
	xor a			;b45d   ; A = 0, B = 0
	ld b,a			;b45e
	sla d		;b45f   ; DX = D * 2
	rla			;b461
	out (c),d		;b462   ; R#36
	out (c),a		;b464   ; R#37
	pop af			;b466   ; A = la pagina
	out (c),e		;b467   ; R#38: DY = E
	out (c),a		;b469   ; R#39
	pop de			;b46b   ; DE = el tamano
	xor a			;b46c
	sla d		;b46d   ; NX = D * 2
	rla			;b46f
	out (c),d		;b470   ; R#40
	out (c),a		;b472   ; R#41
	out (c),e		;b474   ; R#42: NY = E
	out (c),b		;b476   ; R#43: 0
	pop af			;b478   ; el color...
	out (c),a		;b479   ; ...R#44
	ld a,(0d226h)		;b47b   ; ARG...
	out (c),a		;b47e   ; ...R#45
	out (c),l		;b480   ; R#46: la orden (L), que empieza
	ret			;b482
pantalla_on:		; R#1 bit 6 (BL): la pantalla encendida
	push af			;b483
	push bc			;b484
	di			;b485
	ld a,(0f3e0h)		;b486   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld bc,(0d206h)		;b489   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	or 040h		;b48d
	ld (0f3e0h),a		;b48f   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	out (c),a		;b492
	ld a,081h		;b494
	out (c),a		;b496
	ei			;b498
	pop bc			;b499
	pop af			;b49a
	ret			;b49b
pantalla_off:		; R#1 bit 6 a 0: la pantalla apagada
	push af			;b49c
	push bc			;b49d
	di			;b49e
	ld a,(0f3e0h)		;b49f   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	ld bc,(0d206h)		;b4a2   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	and 0bfh		;b4a6
	ld (0f3e0h),a		;b4a8   ; 0xF3E0 variable de interrupcion_off, interrupcion_on, pantalla_off
	out (c),a		;b4ab
	ld a,081h		;b4ad
	out (c),a		;b4af
	ei			;b4b1
	pop bc			;b4b2
	pop af			;b4b3
	ret			;b4b4
expande_byte:		; (cartucho) El byte C (2 bits por pasada) a 4 bytes en HL: el bit alto de cada pareja pone D, el bajo E
	ld b,004h		;b4b5
L_B4B7:
	xor a			;b4b7
	sla c		;b4b8
	jr nc,L_B4BD		;b4ba
	ld a,d			;b4bc
L_B4BD:
	sla c		;b4bd
	jr nc,L_B4C2		;b4bf
	or e			;b4c1
L_B4C2:
	ld (hl),a			;b4c2
	inc hl			;b4c3
	djnz L_B4B7		;b4c4
	ret			;b4c6
expande_byte_or:		; Como expande_byte pero sumando (or) a lo que ya hay en HL
	ld b,004h		;b4c7
L_B4C9:
	ld a,(hl)			;b4c9
	sla c		;b4ca
	jr nc,L_B4CF		;b4cc
	or d			;b4ce
L_B4CF:
	sla c		;b4cf
	jr nc,L_B4D4		;b4d1
	or e			;b4d3
L_B4D4:
	ld (hl),a			;b4d4
	inc hl			;b4d5
	djnz L_B4C9		;b4d6
	ret			;b4d8
expande:		; (cartucho) Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	push af			;b4d9
	push bc			;b4da
	ld a,(bc)			;b4db
	ld c,a			;b4dc
	call expande_byte		;b4dd   ; expande_byte: El byte C (2 bits por pasada) a 4 bytes en HL
	pop bc			;b4e0   ; quita de la pila el argumento que se le paso
	inc bc			;b4e1
	pop af			;b4e2
	dec a			;b4e3
	jp nz,expande		;b4e4   ; (cartucho) expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	ret			;b4e7
expande_or:		; Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	push af			;b4e8
	push bc			;b4e9
	ld a,(bc)			;b4ea
	ld c,a			;b4eb
	call expande_byte_or		;b4ec   ; expande_byte_or: Como expande_byte pero sumando (or) a lo que ya hay en HL
	pop bc			;b4ef   ; quita de la pila el argumento que se le paso
	inc bc			;b4f0
	pop af			;b4f1
	dec a			;b4f2
	jp nz,expande_or		;b4f3   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ret			;b4f6

; ----------------------------------------------------------------------
; DATOS expande_hueco: Bytes sin uso entre rutinas
;   0xb4f7..0xb4fe  (7 bytes)
DATA_expande_hueco:
	defb 0fdh,02ah,0f7h,0fah,0c3h,01ch,000h	; b4f7

; ======================================================================
; CODIGO 0xb4fe..0xb5d2  (212 bytes)
; ======================================================================


lee_fila:		; Lee la fila C del teclado (PPI: puerto 0xAA la fila, 0xA9 lo que hay; bit a 0 = pulsada)
	di			;b4fe   ; la fila en los 4 bits bajos de 0xAA (sin tocar los de arriba)
	in a,(0aah)		;b4ff
	and 0f0h		;b501
	add a,c			;b503
	out (0aah),a		;b504
	in a,(0a9h)		;b506   ; lo que hay en ella
	ei			;b508
	ret			;b509
pinta_4planos:		; Monta un dibujo de 4 planos (bit 7, 4, 5, 6 -> colores 8, 1, 2, 4) desde HL (SIN LLAMAR)
	ld (0d223h),a		;b50a   ; 0xD223 variable de pinta_3planos, pinta_4planos
	ld (0d224h),hl		;b50d   ; 0xD224 argumento de pinta_4planos
	ld d,080h		;b510
	ld e,008h		;b512
	call expande		;b514   ; (cartucho) expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	ld hl,(0d224h)		;b517   ; 0xD224 argumento de pinta_4planos
	ld d,010h		;b51a
	ld e,001h		;b51c
	ld a,(0d223h)		;b51e   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call expande_or		;b521   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ld hl,(0d224h)		;b524   ; 0xD224 argumento de pinta_4planos
	ld d,020h		;b527
	ld e,002h		;b529
	ld a,(0d223h)		;b52b   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call expande_or		;b52e   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ld hl,(0d224h)		;b531   ; 0xD224 argumento de pinta_4planos
	ld d,040h		;b534
	ld e,004h		;b536
	ld a,(0d223h)		;b538   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call expande_or		;b53b   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ret			;b53e
pinta_3planos:		; Monta un dibujo de 3 planos (colores 1, 2, 4) desde HL a 4 bits por punto
	ld (0d223h),a		;b53f   ; 0xD223 variable de pinta_3planos, pinta_4planos
	ld (0d224h),hl		;b542   ; 0xD224 argumento de pinta_4planos
	ld d,010h		;b545
	ld e,001h		;b547
	ld a,(0d223h)		;b549   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call expande		;b54c   ; (cartucho) expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	ld hl,(0d224h)		;b54f   ; 0xD224 argumento de pinta_4planos
	ld d,020h		;b552
	ld e,002h		;b554
	ld a,(0d223h)		;b556   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call expande_or		;b559   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ld hl,(0d224h)		;b55c   ; 0xD224 argumento de pinta_4planos
	ld d,040h		;b55f
	ld e,004h		;b561
	ld a,(0d223h)		;b563   ; 0xD223 variable de pinta_3planos, pinta_4planos
	call expande_or		;b566   ; expande_or: Expande A bytes desde BC a HL sumando a lo que hay (expande_byte_or)
	ret			;b569
vram_bloque_lee:		; Orden de 0x50 | C (POINT?): lee un dato de VRAM en (DE, HL) por R#36-39 y R#44-45 (SIN LLAMAR)
	ld b,a			;b56a   ; B = la pagina
	ld a,050h		;b56b   ; 0x50 | C: la orden
	or c			;b56d
	ld c,a			;b56e
	push bc			;b56f   ; a la pila
	call espera_vdp		;b570   ; que acabe la orden de antes
	di			;b573
	ld a,024h		;b574   ; R#17 = 0x24
	ld bc,(0d206h)		;b576   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b57a
	ld a,091h		;b57c
	out (c),a		;b57e
	ld bc,(0d20ah)		;b580   ; el puerto de registros indirectos
	out (c),e		;b584   ; R#36: E
	out (c),d		;b586   ; R#37: D
	out (c),l		;b588   ; R#38: L
	out (c),h		;b58a   ; R#39: H
	ld a,02ch		;b58c   ; R#17 = 0x2C: R#44 en adelante
	di			;b58e
	ld bc,(0d206h)		;b58f   ; 0xD206 variable de borra_pagina0, espera_vdp, hmmc
	out (c),a		;b593
	ld a,091h		;b595
	out (c),a		;b597
	ld bc,(0d20ah)		;b599   ; el puerto de registros indirectos
	pop hl			;b59d   ; H = la pagina, L = la orden
	out (c),h		;b59e   ; R#44: la pagina
	xor a			;b5a0
	out (c),a		;b5a1   ; R#45: 0
	out (c),l		;b5a3   ; R#46: la orden, que empieza
	ei			;b5a5
	ret			;b5a6

; ----------------------------------------------------------------------
; ===== Teclado y mandos =====
; ----------------------------------------------------------------------
mando_direccion:		; La palanca del mando A (A = 1) o B (A = 2): 0 nada, 1-8 las direcciones como GTSTCK (tabla B5D2)
	di			;b5a7
	push bc			;b5a8
	push hl			;b5a9
	call psg_puerto		;b5aa   ; el registro 7 del PSG: el puerto B de salida, el A de entrada
	dec a			;b5ad
	ld a,00fh		;b5ae
	out (0a0h),a		;b5b0
	jr z,L_B5B9		;b5b2
	ld a,0cfh		;b5b4   ; registro 15: el mando 2 (bit 6)
	jp L_B5BB		;b5b6
L_B5B9:
	ld a,08fh		;b5b9   ; o el 1
L_B5BB:
	out (0a1h),a		;b5bb   ; registro 15 del PSG: que mando
	ld a,00eh		;b5bd   ; registro 14...
	out (0a0h),a		;b5bf   ; ...lo que llega del mando
	ld b,000h		;b5c1   ; BC = 0x00nn
	ld hl,0b5d2h		;b5c3   ; la tabla de las 16 direcciones (0948)
	in a,(0a2h)		;b5c6   ; registro 14: lo que hay en el puerto del mando
	cpl			;b5c8   ; a 1: pulsado
	and 00fh		;b5c9   ; las 4 direcciones
	ld c,a			;b5cb
	add hl,bc			;b5cc   ; HL = tabla + las direcciones
	ld a,(hl)			;b5cd   ; de los 4 bits de direccion a 0-8
	pop hl			;b5ce   ; se recuperan HL y BC
	pop bc			;b5cf
	ei			;b5d0
	ret			;b5d1

; ----------------------------------------------------------------------
; DATOS mando_tabla: Los 16 valores de los 4 bits de direccion del mando
;   (arriba, abajo, izquierda, derecha) en 0-8 como GTSTCK (1 arriba, 3
;   derecha, 5 abajo, 7 izquierda)
;   0xb5d2..0xb5e2  (16 bytes)
DATA_mando_tabla:
	defb 000h,001h,005h,000h,007h,008h,006h,007h,003h,002h,004h,003h,000h,001h,005h,000h	; b5d2  ................

; ======================================================================
; CODIGO 0xb5e2..0xb66c  (138 bytes)
; ======================================================================


mando_boton:		; El boton 1 del mando A (A = 1) o B (A = 2): 0 suelto, 0xFF pulsado
	di			;b5e2
	call psg_puerto		;b5e3   ; psg_puerto: Registro 7 del PSG con el puerto A de entrada y el B de salida (bit 7 a 1)
	dec a			;b5e6
	ld a,00fh		;b5e7
	out (0a0h),a		;b5e9
	jr z,L_B5F2		;b5eb
	ld a,0cfh		;b5ed
	jp L_B5F4		;b5ef
L_B5F2:
	ld a,08fh		;b5f2
L_B5F4:
	out (0a1h),a		;b5f4   ; registro 15: el mando
	ld a,00eh		;b5f6   ; registro 14: lo que llega
	out (0a0h),a		;b5f8
	in a,(0a2h)		;b5fa
	cpl			;b5fc
	and 010h		;b5fd   ; bit 4: el boton 1
	ei			;b5ff
	ret z			;b600
	ld a,0ffh		;b601   ; pulsado: 0xFF
	ret			;b603
psg_puerto:		; Registro 7 del PSG con el puerto A de entrada y el B de salida (bit 7 a 1)
	push af			;b604   ; el registro 7 del PSG
	ld a,007h		;b605
	out (0a0h),a		;b607
	in a,(0a2h)		;b609   ; como esta
	and 03fh		;b60b
	or 080h		;b60d   ; bit 7 a 1 (puerto B de salida), bit 6 a 0 (puerto A de entrada)
	out (0a1h),a		;b60f
	pop af			;b611
	ret			;b612
tecla_clic_off:		; Puerto 0xAA bit 7 a 1: el clic del teclado (SIN LLAMAR)
	push af			;b613
	di			;b614
	in a,(0aah)		;b615   ; PPI puerto C
	or 080h		;b617   ; bit 7: el clic de las teclas
	out (0aah),a		;b619
	ei			;b61b
	pop af			;b61c
	ret			;b61d
tecla_clic_on:		; Puerto 0xAA bit 7 a 0 (SIN LLAMAR)
	push af			;b61e
	di			;b61f
	in a,(0aah)		;b620   ; PPI puerto C
	and 07fh		;b622   ; bit 7 a 0
	out (0aah),a		;b624
	ei			;b626
	pop af			;b627
	ret			;b628

; ----------------------------------------------------------------------
; ===== El disco: leer y escribir bloques de 4 KB (8 sectores) por el BDOS =====
; ----------------------------------------------------------------------
pon_dta:		; BDOS 0x1A: el DTA (donde la BDOS deja o coge los sectores) = HL
	ex de,hl			;b629   ; DE = el destino
	ld c,01ah		;b62a   ; funcion 0x1A
	call 0f37dh		;b62c
	ret			;b62f
escribe_bloque:		; Escribe 4 KB de HL en el bloque DE (BDOS 0x30, escribir sectores absolutos) y vuelve con HL 0x1000 mas alla. NADIE LA LLAMA: ni call ni jp ni palabra con B630 en todo el programa. Es la gemela de lee_bloque (B64D) con 0x30 en vez de 0x2F
	push de			;b630   ; lo mismo que lee_bloque...
	push hl			;b631
	push de			;b632
	call pon_dta		;b633   ; el DTA = HL
	pop hl			;b636
	ld a,h			;b637   ; la unidad (0: A)
	ld h,000h		;b638   ; HL = bloque * 8: el primer sector
	add hl,hl			;b63a
	add hl,hl			;b63b
	add hl,hl			;b63c
	ex de,hl			;b63d
	ld h,008h		;b63e   ; 8 sectores
	ld l,a			;b640
	ld c,030h		;b641   ; ...con la funcion 0x30: ESCRIBIR
	call 0f37dh		;b643
	pop hl			;b646   ; y HL 4 KB mas alla
	ld de,01000h		;b647
	add hl,de			;b64a
	pop de			;b64b
	ret			;b64c
lee_bloque:		; Lee el bloque DE (los sectores 8*DE a 8*DE+7) en HL (BDOS 0x2F, unidad A) y vuelve con HL 0x1000 mas alla. La misma que arranque:C037 y cargador:09C3
	push de			;b64d   ; DE y HL se guardan
	push hl			;b64e
	push de			;b64f   ; el destino para el DTA
	call pon_dta		;b650   ; pon_dta
	pop hl			;b653   ; HL = el bloque
	ld a,h			;b654   ; A = su byte alto: la unidad (0, la A)
	ld h,000h		;b655   ; HL = bloque * 8
	add hl,hl			;b657
	add hl,hl			;b658
	add hl,hl			;b659
	ex de,hl			;b65a   ; DE = el primer sector
	ld h,008h		;b65b   ; H = 8 sectores
	ld l,a			;b65d   ; L = la unidad
	ld c,02fh		;b65e   ; BDOS 0x2F: leer sectores absolutos
	call 0f37dh		;b660
	pop hl			;b663   ; el destino...
	ld de,01000h		;b664   ; ...mas 4 KB
	add hl,de			;b667
	pop de			;b668
	ret			;b669
vacia_b66a:		; `ret` (SIN LLAMAR: ninguna referencia)
	ret			;b66a
vacia_b66b:		; `ret` (SIN LLAMAR)
	ret			;b66b

; ----------------------------------------------------------------------
; DATOS marcos_eleccion: Los recuadros de la pantalla de eleccion: dos
;   punteros (B670 las 10 casillas de STAGE, B684 las 6 de ROUND) y las
;   posiciones (X, Y) de cada casilla. Como el cartucho (8FBD), con otros
;   sitios: el recuadro aqui es de 0x13 x 0x14 (alli 0x13 x 0x11)
;   0xb66c..0xb690  (36 bytes)
DATA_marcos_eleccion:
	defb 070h,0b6h,084h,0b6h,034h,016h,034h,029h,034h,03ch,034h,050h,034h,063h,048h,016h	; b66c  p...4.4)4<4P4cH.
	defb 048h,029h,048h,03ch,048h,050h,048h,063h,034h,0abh,034h,0beh,034h,0d1h,048h,0abh	; b67c  H)H<HPHc4.4.4.H.
	defb 048h,0beh,048h,0d1h	; b68c

; ======================================================================
; CODIGO 0xb690..0xb717  (135 bytes)
; ======================================================================


marco_pon:		; Pinta el recuadro L (tabla B66C) en la casilla E de la eleccion: HMMM de 0x13 x 0x14 desde la copia escondida. El marco_pon del cartucho (8FE1)
	push de			;b690
	ld de,0b66ch		;b691   ; la tabla de las dos listas
	sla l		;b694   ; L * 2: la lista L
	add hl,de			;b696
	ld e,(hl)			;b697   ; DE = la palabra de (HL)
	inc hl			;b698
	ld d,(hl)			;b699
	pop hl			;b69a
	sla l		;b69b   ; E * 2: la casilla E
	add hl,de			;b69d
	ld e,(hl)			;b69e   ; DE = su (X, Y)
	inc hl			;b69f
	ld d,(hl)			;b6a0
	pop bc			;b6a1
	pop hl			;b6a2
	push bc			;b6a3
	ld b,013h		;b6a4   ; 0x13 x 0x14
	ld c,014h		;b6a6
	call hmmm_01		;b6a8   ; hmmm_01: HMMM (0xD0) copia un rectangulo de VRAM a VRAM
	ret			;b6ab
marco_guarda:		; Guarda lo que tapa el recuadro (HMMM al reves, a la copia escondida). El marco_guarda del cartucho (8FFD)
	push de			;b6ac
	ld de,0b66ch		;b6ad   ; la tabla
	sla l		;b6b0   ; la lista L
	add hl,de			;b6b2
	ld e,(hl)			;b6b3   ; DE = la palabra de (HL)
	inc hl			;b6b4
	ld d,(hl)			;b6b5
	pop hl			;b6b6
	sla l		;b6b7   ; la casilla E
	add hl,de			;b6b9
	ld e,(hl)			;b6ba   ; DE = la palabra de (HL)
	inc hl			;b6bb
	ld d,(hl)			;b6bc
	pop bc			;b6bd
	pop hl			;b6be
	push bc			;b6bf
	ex de,hl			;b6c0   ; al reves: de la pantalla a la copia
	ld b,013h		;b6c1   ; 0x13 x 0x14
	ld c,014h		;b6c3
	call hmmm		;b6c5   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	ret			;b6c8
marco_borra:		; Borra el recuadro L de la casilla E (HMMV con el byte 0x22). El marco_borra del cartucho (901A)
	push de			;b6c9
	ld de,0b66ch		;b6ca   ; la tabla
	sla l		;b6cd   ; la lista L
	add hl,de			;b6cf
	ld e,(hl)			;b6d0   ; DE = la palabra de (HL)
	inc hl			;b6d1
	ld d,(hl)			;b6d2
	pop hl			;b6d3
	sla l		;b6d4   ; la casilla E
	add hl,de			;b6d6
	ld e,(hl)			;b6d7   ; DE = la palabra de (HL)
	inc hl			;b6d8
	ld d,(hl)			;b6d9
	ld b,013h		;b6da   ; 0x13 x 0x14
	ld c,014h		;b6dc
	ld l,082h		;b6de   ; HMMV con la operacion 0x82
	ld a,022h		;b6e0   ; relleno 0x22: dos puntos del color 2
	call hmmv		;b6e2   ; hmmv: HMMV
	ret			;b6e5

; ----------------------------------------------------------------------
; ===== Las imagenes que se leen del disco tal cual (sin comprimir) =====
; ----------------------------------------------------------------------
imagen_cruda:		; Una pantalla entera desde el disco: 13 bloques desde el bloque HL a las lineas 0-207 de la VRAM (16 lineas de 256 bytes cada uno) y uno mas con las 4 lineas que faltan (B729). Sirve para la eleccion (bloque 8, SCREEN 7) y para las seis fotos del final de ronda (bloque 0x50 + ronda * 14, SCREEN 8): en las dos un byte es un byte de la VRAM
	push hl			;b6e6   ; DE = el primer bloque
	pop de			;b6e7
	xor a			;b6e8   ; la linea de la VRAM: 0
	ld (0b717h),a		;b6e9
L_B6EC:
	call bloque_a_vram		;b6ec   ; un bloque: 16 lineas
	ld a,(0b717h)		;b6ef   ; 16 lineas mas abajo
	add a,010h		;b6f2
	ld (0b717h),a		;b6f4
	cp 0d0h		;b6f7   ; hasta la 0xD0 (208): 13 bloques
	jp nz,L_B6EC		;b6f9
	call bloque_a_vram4		;b6fc   ; y las 4 ultimas (208-211)
	ret			;b6ff
canciones_a_vram:		; 7 bloques desde HL a las lineas 0-111 de la VRAM: al entrar en la prueba de sonido (prog:7800, HL = 0xA6) las siete canciones (bloques 166-172) se guardan en la VRAM, y de alli las saca musica_desde_vram (BA6C)
	push hl			;b700   ; DE = el primer bloque
	pop de			;b701
	xor a			;b702   ; linea 0
	ld (0b717h),a		;b703
L_B706:
	call bloque_a_vram		;b706   ; un bloque: 16 lineas
	ld a,(0b717h)		;b709   ; 16 lineas mas abajo
	add a,010h		;b70c
	ld (0b717h),a		;b70e
	cp 070h		;b711   ; hasta la 0x70 (112): 7 bloques
	jp nz,L_B706		;b713
	ret			;b716

; ----------------------------------------------------------------------
; DATOS linea_vram: La linea de la VRAM donde va el bloque que se esta leyendo
;   (de 16 en 16)
;   0xb717..0xb719  (2 bytes)
DATA_linea_vram:
	defb 000h,000h	; b717

; ======================================================================
; CODIGO 0xb719..0xb75b  (66 bytes)
; ======================================================================


bloque_a_vram:		; Lee el bloque DE en 0xC000 (B75F) y lo manda a 16 lineas de la VRAM (B739); DE + 1
	ld bc,0c000h		;b719   ; a 0xC000
	ld hl,00000h		;b71c
	push de			;b71f
	call lee_con_reintento		;b720   ; leer, con reintento
	call c000_a_vram16		;b723   ; a la VRAM: 16 lineas
	pop de			;b726   ; quita de la pila el argumento que se le paso
	inc e			;b727   ; el bloque siguiente
	ret			;b728
bloque_a_vram4:		; Igual, pero manda solo 4 lineas (B74A): las ultimas de una pantalla de 212
	ld bc,0c000h		;b729   ; a 0xC000
	ld hl,00000h		;b72c
	push de			;b72f
	call lee_con_reintento		;b730   ; leer, con reintento
	call c000_a_vram4		;b733   ; a la VRAM: 4 lineas
	pop de			;b736   ; quita de la pila el argumento que se le paso
	inc e			;b737
	ret			;b738
c000_a_vram16:		; HMMC de 256 bytes x 16 lineas desde 0xC000 a la linea de B717
	ld a,(0b717h)		;b739   ; la linea
	ld e,a			;b73c
	ld d,000h		;b73d   ; X = 0
	ld b,000h		;b73f   ; 256 de ancho (0 = 256), 16 de alto
	ld c,010h		;b741
	ld hl,0c000h		;b743   ; desde 0xC000
	call hmmc_lento		;b746   ; hmmc_lento: HMMC con la orden 0xF0 (A = 1
	ret			;b749
c000_a_vram4:		; HMMC de 256 bytes x 4 lineas desde 0xC000
	ld a,(0b717h)		;b74a   ; la linea
	ld e,a			;b74d
	ld d,000h		;b74e
	ld b,000h		;b750   ; 256 x 4
	ld c,004h		;b752
	ld hl,0c000h		;b754   ; desde 0xC000
	call hmmc_lento		;b757   ; hmmc_lento: HMMC con la orden 0xF0 (A = 1
	ret			;b75a

; ----------------------------------------------------------------------
; DATOS lectura_args: El bloque (B75B) y el destino (B75D) de la lectura con
;   reintento
;   0xb75b..0xb75f  (4 bytes)
DATA_lectura_args:
	defb 000h,000h,000h,000h	; b75b

; ======================================================================
; CODIGO 0xb75f..0xb7fc  (157 bytes)
; ======================================================================


lee_con_reintento:		; Lee el bloque DE (en L: E = el bloque) en 0xC000 y lo copia a BC, comprobando que la lectura llego: antes de leer pone dos marcas en los 4 ultimos bytes del bufer (CFFC = 0x675F, CFFE = 0xF136); si despues de leer siguen alli, la lectura no ha traido nada (sin disco, o un error): espera una tecla (espera_tecla) y lo vuelve a intentar
	ld d,l			;b75f   ; DE = el bloque (L)
	ld h,b			;b760   ; HL = el destino (BC)
	ld l,c			;b761
	ld (0b75bh),de		;b762   ; se guardan
	ld (0b75dh),hl		;b766
	call interrupcion_off		;b769   ; sin la interrupcion mientras se lee
L_B76C:
	call marcas_pon		;b76c   ; las marcas en el final del bufer
	ld de,(0b75bh)		;b76f   ; el bloque
	ld hl,0c000h		;b773   ; a 0xC000
	call lee_bloque		;b776   ; lee_bloque
	jp marcas_mira		;b779   ; llego?
bufer_a_destino:		; Llego: los 4 KB de 0xC000 a su destino (B75D) y la interrupcion otra vez
	di			;b77c
	ld hl,0c000h		;b77d   ; de 0xC000...
	ld de,(0b75dh)		;b780   ; ...al destino
	ld bc,01000h		;b784   ; 4 KB
	ldir		;b787
	call interrupcion_on		;b789   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ei			;b78c
	ret			;b78d
marcas_pon:		; Las dos marcas del final del bufer: CFFC = 0x675F, CFFE = 0xF136
	ld hl,0675fh		;b78e   ; la primera
	ld (0cffch),hl		;b791
	ld hl,0f136h		;b794   ; la segunda
	ld (0cffeh),hl		;b797
	ret			;b79a
marcas_mira:		; Si las dos marcas siguen en el bufer, la lectura no ha traido nada: espera una tecla y vuelve a leer (B76C); si han cambiado, a copiar (B77C)
	ld hl,(0cffch)		;b79b   ; la primera marca...
	ld de,0675fh		;b79e
	or a			;b7a1
	sbc hl,de		;b7a2   ; ...sigue?
	jp nz,bufer_a_destino		;b7a4   ; no: la lectura llego
	ld hl,(0cffeh)		;b7a7   ; la segunda...
	ld de,0f136h		;b7aa
	or a			;b7ad
	sbc hl,de		;b7ae   ; ...sigue?
	jp nz,bufer_a_destino		;b7b0   ; bufer_a_destino: Llego
	call espera_tecla		;b7b3   ; las dos siguen: nada leido; espera una tecla (para meter el disco)...
	jp L_B76C		;b7b6   ; ...y otra vez

; ----------------------------------------------------------------------
; ===== Las imagenes comprimidas del disco (presentacion y partida) =====
; ----------------------------------------------------------------------
imagen_rle_disco:		; Una imagen comprimida en parejas (cuantas veces, que byte), en C bloques desde el bloque HL, a la VRAM desde la direccion 0: la presentacion (bloques 22-27, A1E2) y la partida (bloques 36-42, 65C7). Distinto del cartucho, que las lleva en RLE de un byte por nibbles (90C6) y en parejas de colores (911C)
	push de			;b7b9
	push hl			;b7ba
	ld hl,00000h		;b7bb   ; VRAM 0x00000...
	ld a,040h		;b7be
	call vram_lee_dir		;b7c0   ; ...para escribir (la rutina pone la direccion; el bit de lectura no se usa aqui)
	pop de			;b7c3   ; DE = el bloque
	pop bc			;b7c4   ; B = cuantos bloques
	ld b,c			;b7c5
L_B7C6:
	push bc			;b7c6   ; uno
	call bloque_rle		;b7c7   ; bloque_rle: Lee el bloque DE en 0xC000 y lo descomprime a la VRAM (B7E2)
	pop bc			;b7ca   ; quita de la pila el argumento que se le paso
	djnz L_B7C6		;b7cb
	ret			;b7cd
bloque_rle:		; Lee el bloque DE en 0xC000 y lo descomprime a la VRAM (B7E2); un 0 en 0xD000 para que el ultimo par del bufer acabe
	ld bc,0c000h		;b7ce   ; a 0xC000
	ld hl,00000h		;b7d1
	push de			;b7d4
	call lee_con_reintento		;b7d5   ; leer, con reintento
	xor a			;b7d8   ; un 0 detras del bufer: la marca de fin
	ld (0d000h),a		;b7d9
	call rle_parejas		;b7dc   ; descomprime
	pop de			;b7df   ; quita de la pila el argumento que se le paso
	inc e			;b7e0   ; el bloque siguiente
	ret			;b7e1
rle_parejas:		; Descomprime las parejas (cuantas, byte) de 0xC000 al puerto de datos del VDP hasta una cuenta 0
	ld de,0c000h		;b7e2   ; desde 0xC000
	ld bc,(0d204h)		;b7e5   ; el puerto de datos del VDP...
	ld a,c			;b7e9
	ld (L_B7F7+1),a		;b7ea   ; ...en el `out` de B7F7
	ld hl,lb7f0h		;b7ed   ; la vuelta del bucle
L_B7F0:
	ld a,(de)			;b7f0   ; la cuenta
	or a			;b7f1   ; 0: se acabo
	ret z			;b7f2
	ld b,a			;b7f3   ; B = cuantas veces
	inc de			;b7f4
	ld a,(de)			;b7f5   ; el byte
	inc de			;b7f6
L_B7F7:
	out (000h),a		;b7f7   ; a la VRAM...
	djnz L_B7F7		;b7f9   ; ...B veces
	jp (hl)			;b7fb   ; al siguiente par (jp (hl) a B7F0)

; ----------------------------------------------------------------------
; DATOS hueco_b7fc: Un cero entre funciones
;   0xb7fc..0xb7fd  (1 bytes)
DATA_hueco_b7fc:
	defb 000h	; b7fc

; ======================================================================
; CODIGO 0xb7fd..0xb802  (5 bytes)
; ======================================================================


rand_suelto:		; `call c_rand / ret` sin nadie que lo llame (el `rand` del cartucho, 9194, si se usa)
	call c_rand		;b7fd   ; c_rand: rand(HL)
	ret			;b800
vacia_b801:		; `ret` (SIN LLAMAR)
	ret			;b801

; ----------------------------------------------------------------------
; DATOS letra_vars: Argumentos de letra_pinta (B802 texto, B804 posicion, B806
;   color) y huecos
;   0xb802..0xb848  (70 bytes)
DATA_letra_vars:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b802  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b812  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b822  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b832  ................
	defb 000h,000h,000h,000h,000h,000h	; b842

; ======================================================================
; CODIGO 0xb848..0xb984  (316 bytes)
; ======================================================================


letra_pinta:		; Pinta la letra de (pila) en la posicion DE con el color HL: la copia de la fuente escondida en la VRAM (Y 0xDC o 0xE4) a un sitio de trabajo (F8D4), le cambia el color (HMMV con operacion) y la pone en DE (8 x 8)
	ld (0b806h),hl		;b848   ; 0xB806 argumento de letra_pinta
	ld (0b804h),de		;b84b   ; 0xB804 argumento de letra_pinta
	pop bc			;b84f
	pop hl			;b850
	ld (0b802h),hl		;b851   ; 0xB802 argumento de letra_pinta
	push bc			;b854
	ld a,(hl)			;b855
	sub 020h		;b856   ; de 0x20 a 0x3F: fila 0xDC de la fuente
	cp 020h		;b858
	jp nc,L_B866		;b85a
	add a,a			;b85d
	add a,a			;b85e
	add a,a			;b85f
	ld d,a			;b860
	ld e,0dch		;b861
	jp L_B86E		;b863
L_B866:
	sub 020h		;b866   ; de 0x40 en adelante: fila 0xE4
	add a,a			;b868
	add a,a			;b869
	add a,a			;b86a
	ld d,a			;b86b
	ld e,0e4h		;b86c
L_B86E:
	ld a,(0b806h)		;b86e   ; 0xB806 argumento de letra_pinta
	ld b,a			;b871
	add a,a			;b872
	add a,a			;b873
	add a,a			;b874
	add a,a			;b875
	add a,b			;b876
	ld (0b806h),a		;b877   ; 0xB806 argumento de letra_pinta
	ld b,008h		;b87a
	ld c,008h		;b87c
	ld hl,0f8d4h		;b87e
	call hmmm_11		;b881   ; a la zona de trabajo
	ld de,0f8d4h		;b884
	ld b,008h		;b887
	ld c,b			;b889
	ld a,(0b806h)		;b88a   ; 0xB806 argumento de letra_pinta
	ld l,081h		;b88d
	call hmmv_atras		;b88f   ; el color: HMMV con la operacion logica 1 (AND)
	ld de,0f8d4h		;b892
	ld b,008h		;b895
	ld c,008h		;b897
	ld hl,(0b804h)		;b899   ; 0xB804 argumento de letra_pinta
	call hmmm		;b89c   ; a la pantalla
	ret			;b89f
letra_pinta7:		; Como letra_pinta, con letras de 7 puntos de ancho
	ld (0b806h),hl		;b8a0   ; 0xB806 argumento de letra_pinta
	ld (0b804h),de		;b8a3   ; 0xB804 argumento de letra_pinta
	pop bc			;b8a7
	pop hl			;b8a8
	ld (0b802h),hl		;b8a9   ; 0xB802 argumento de letra_pinta
	push bc			;b8ac
	ld a,(hl)			;b8ad
	sub 020h		;b8ae
	cp 020h		;b8b0
	jp nc,L_B8BE		;b8b2
	add a,a			;b8b5
	add a,a			;b8b6
	add a,a			;b8b7
	ld d,a			;b8b8
	ld e,0dch		;b8b9
	jp L_B8C6		;b8bb
L_B8BE:
	sub 020h		;b8be   ; de 0x40 en adelante: la fila 0xE4 de la fuente
	add a,a			;b8c0
	add a,a			;b8c1
	add a,a			;b8c2
	ld d,a			;b8c3
	ld e,0e4h		;b8c4
L_B8C6:
	ld a,(0b806h)		;b8c6   ; 0xB806 argumento de letra_pinta
	ld b,a			;b8c9
	add a,a			;b8ca
	add a,a			;b8cb
	add a,a			;b8cc
	add a,a			;b8cd
	add a,b			;b8ce
	ld (0b806h),a		;b8cf   ; 0xB806 argumento de letra_pinta
	ld b,008h		;b8d2
	ld c,008h		;b8d4
	ld hl,0f8d4h		;b8d6
	call hmmm_11		;b8d9   ; hmmm_11: HMMM (0xD0) hacia la izquierda y arriba
	ld de,0f8d4h		;b8dc
	ld b,008h		;b8df
	ld c,b			;b8e1
	ld a,(0b806h)		;b8e2   ; 0xB806 argumento de letra_pinta
	ld l,081h		;b8e5
	call hmmv_atras		;b8e7   ; hmmv_atras: HMMV (0x0C... A = 1
	ld de,0f8d4h		;b8ea
	ld b,007h		;b8ed
	ld c,008h		;b8ef
	ld hl,(0b804h)		;b8f1   ; 0xB804 argumento de letra_pinta
	call hmmm		;b8f4   ; hmmm: HMMM (0xD0) copia un rectangulo de VRAM a VRAM (hacia la derecha y arriba)
	ret			;b8f7
resto_b8f8:		; `ex de,hl` delante de pinta_bloque: la entrada con DE en vez de HL; nadie salta aqui
	ex de,hl			;b8f8
pinta_bloque:		; Pinta el bloque L (los cuadros de 8 x 8 de las piezas, guardados en la fila 0xD4 de la VRAM) en la posicion DE: HMMM
	ld a,l			;b8f9   ; la X del bloque en la fila escondida: L * 8
	add a,a			;b8fa
	add a,a			;b8fb
	add a,a			;b8fc
	ld h,a			;b8fd
	ld l,0d4h		;b8fe   ; la Y: 0xD4
	ld b,008h		;b900   ; 8 x 8
	ld c,b			;b902
	ex de,hl			;b903
	call hmmm		;b904   ; HMMM a DE
	ret			;b907
L_B908:
	ld hl,04000h		;b908
	ld e,(hl)			;b90b   ; DE = la palabra de (HL)
	inc hl			;b90c
	ld d,(hl)			;b90d
	ld b,009h		;b90e
	ld hl,000d4h		;b910
	ex de,hl			;b913
L_B914:
	push bc			;b914
	push hl			;b915
	push de			;b916
	ld a,010h		;b917
	ld b,h			;b919
	ld c,l			;b91a
	ld hl,0c000h		;b91b
	call pinta_3planos		;b91e   ; pinta_3planos: Monta un dibujo de 3 planos (colores 1, 2, 4) desde HL a 4 bits por punto
	pop de			;b921   ; quita de la pila el argumento que se le paso
	push de			;b922
	ld b,008h		;b923
	ld c,b			;b925
	ld hl,0c000h		;b926
	call hmmc_lento		;b929   ; hmmc_lento: HMMC con la orden 0xF0 (A = 1
	pop de			;b92c   ; quita de la pila el argumento que se le paso
	ld a,008h		;b92d
	add a,d			;b92f
	ld d,a			;b930
	pop hl			;b931
	ld bc,00030h		;b932
	add hl,bc			;b935
	pop bc			;b936
	djnz L_B914		;b937
	ret			;b939
L_B93A:
	ld hl,04002h		;b93a
	ld e,(hl)			;b93d   ; DE = la palabra de (HL)
	inc hl			;b93e
	ld d,(hl)			;b93f
	ld b,020h		;b940
	ld hl,000dch		;b942
	push de			;b945
	ex de,hl			;b946
	call fuente_letras		;b947   ; fuente_letras: B letras de 8 bytes desde DE a la VRAM en HL, expandidas a 4 bits por punto
	pop de			;b94a   ; quita de la pila el argumento que se le paso
	ld hl,00200h		;b94b
	add hl,de			;b94e
	ex de,hl			;b94f
	ld b,020h		;b950
	ld hl,000e4h		;b952
	ex de,hl			;b955
	call fuente_letras		;b956   ; fuente_letras: B letras de 8 bytes desde DE a la VRAM en HL, expandidas a 4 bits por punto
	ret			;b959
fuente_letras:		; B letras de 8 bytes desde DE a la VRAM en HL, expandidas a 4 bits por punto
	push bc			;b95a
	push hl			;b95b
	push de			;b95c
	ld a,010h		;b95d
	ld b,h			;b95f
	ld c,l			;b960
	ld hl,0c000h		;b961
	ld de,0f00fh		;b964
	call expande		;b967   ; (cartucho) expande: Expande A bytes desde BC a HL (4 por cada uno) con expande_byte
	pop de			;b96a   ; quita de la pila el argumento que se le paso
	push de			;b96b
	ld b,008h		;b96c
	ld c,008h		;b96e
	ld hl,0c000h		;b970
	call hmmc_lento		;b973   ; hmmc_lento: HMMC con la orden 0xF0 (A = 1
	pop de			;b976   ; quita de la pila el argumento que se le paso
	ld a,008h		;b977
	add a,d			;b979
	ld d,a			;b97a
	pop hl			;b97b
	ld bc,00010h		;b97c
	add hl,bc			;b97f
	pop bc			;b980
	djnz fuente_letras		;b981
	ret			;b983

; ----------------------------------------------------------------------
; DATOS cuenta_cuadros: Un contador que la rutina de cada cuadro (B985) sube
;   en uno
;   0xb984..0xb985  (1 bytes)
DATA_cuenta_cuadros:
	defb 000h	; b984

; ======================================================================
; CODIGO 0xb985..0xb99c  (23 bytes)
; ======================================================================


cuadro:		; Cada cuadro: sube el contador B984 y el reloj B99C en 10 (sin pasar de 0x7FFF)
	push hl			;b985
	push af			;b986
	ld hl,0b984h		;b987   ; el contador de cuadros
	inc (hl)			;b98a
	ld hl,(0b99ch)		;b98b   ; el reloj...
	ld de,0000ah		;b98e   ; ...+ 10
	add hl,de			;b991
	ld a,h			;b992
	and 07fh		;b993   ; sin el bit 15
	ld h,a			;b995
	ld (0b99ch),hl		;b996   ; 0xB99C reloj (+9 por cuadro)
	pop af			;b999
	pop hl			;b99a
	ret			;b99b

; ----------------------------------------------------------------------
; DATOS reloj_var: El reloj del juego: +9 por cuadro; la partida espera a que
;   llegue a la espera por fila (9FB2)
;   0xb99c..0xb99e  (2 bytes)
DATA_reloj_var:
	defb 000h,000h	; b99c

; ======================================================================
; CODIGO 0xb99e..0xb9a4  (6 bytes)
; ======================================================================


cuelgue_b99e:		; `jr $`: un bucle sin salida (SIN LLAMAR)
	jr cuelgue_b99e		;b99e
vacia_b9a0:		; `ret` (SIN LLAMAR)
	ret			;b9a0
vacia_b9a1:		; `ret` (SIN LLAMAR)
	ret			;b9a1
vacia_b9a2:		; `ret` (SIN LLAMAR)
	ret			;b9a2
vacia_b9a3:		; `ret` (SIN LLAMAR)
	ret			;b9a3

; ----------------------------------------------------------------------
; DATOS musica_vars: B9A8: el numero de la cancion que esta puesta (BA34); el
;   resto, ceros
;   0xb9a4..0xb9aa  (6 bytes)
DATA_B9A4:
	defb 000h,000h,000h,000h,000h,000h	; b9a4

; ======================================================================
; CODIGO 0xb9aa..0xbb19  (367 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La musica del disco: el motor en 0x4000 y la cancion en 0xC000 =====
; ----------------------------------------------------------------------
musica_inicia:		; Pone la musica: WRTPSG, RDPSG y GICINI en la RAM de la pagina 0 apuntando al programa (BA26, BA2E, BA1B), inicia el motor (0x4000 con A = 0), lo cuelga de la interrupcion (4003 en la ranura 0 de la cadena) y le da la cancion de 0xC000 (A = 7)
	di			;b9aa
	ld a,0c3h		;b9ab   ; `jp` en WRTPSG (0x0093)...
	ld (00093h),a		;b9ad
	ld hl,wrtpsg_ram		;b9b0   ; ...a wrtpsg_ram
	ld (00094h),hl		;b9b3
	ld (00096h),a		;b9b6   ; `jp` en RDPSG (0x0096)
	ld hl,rdpsg_ram		;b9b9
	ld (00097h),hl		;b9bc
	ld (00090h),a		;b9bf   ; `jp` en GICINI (0x0090)
	ld hl,gicini_disco		;b9c2
	ld (00091h),hl		;b9c5
	xor a			;b9c8   ; el motor: A = 0, iniciar
	call 04000h		;b9c9
	xor a			;b9cc
	ld hl,04003h		;b9cd   ; 4003: lo que el motor hace en cada cuadro
	call cadena_pon		;b9d0   ; en la ranura 0 de la cadena
	call interrupcion_on		;b9d3   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ei			;b9d6
	ld bc,0c000h		;b9d7   ; la cancion esta en 0xC000
	ld a,007h		;b9da   ; el motor: A = 7, la cancion de BC
	call 04000h		;b9dc
	ret			;b9df
musica_pon_disco:		; Pone la cancion 612A leyendola del disco (BA34: bloque 0xA5 + cancion en 0xC000); 0 = silencio (BA0E)
	di			;b9e0
	call interrupcion_off		;b9e1   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	ld a,(0612ah)		;b9e4   ; la cancion
	or a			;b9e7
	jp z,silencio		;b9e8   ; 0: silencio
	call cancion_lee		;b9eb   ; leerla del disco
	xor a			;b9ee   ; el motor: iniciar
	call 04000h		;b9ef
	xor a			;b9f2
	ld hl,04003h		;b9f3   ; su rutina de cada cuadro...
	call cadena_pon		;b9f6   ; ...en la cadena
	call interrupcion_on		;b9f9   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ei			;b9fc
	ld bc,0c000h		;b9fd   ; la cancion de 0xC000
	ld a,007h		;ba00   ; A = 7: ponerla
	call 04000h		;ba02
	ld bc,00000h		;ba05   ; A = 0x10 con BC = 0
	ld a,010h		;ba08
	call 04000h		;ba0a
	ret			;ba0d
silencio:		; Cancion 0: se apunta y el motor la para (A = 1)
	ld (0b9a8h),a		;ba0e   ; la cancion puesta: 0
musica_para:		; El motor para (A = 1 con BC = 0)
	di			;ba11
	ld a,001h		;ba12   ; A = 1: parar
	ld bc,00000h		;ba14
	call 04000h		;ba17
	ret			;ba1a
gicini_disco:		; El GICINI de la RAM de la pagina 0: llama al de la BIOS (0x0090) en su ranura con RST 30h (CALLF): ranura y direccion van detras del rst, y la ranura se copia de EXPTBL (FCC1) antes
	ld a,(0fcc1h)		;ba1b   ; la ranura de la BIOS...
	ld (lba22h),a		;ba1e   ; ...en el byte de detras del rst
	rst 30h			;ba21   ; CALLF: ranura (BA22) y direccion (BA23: 0x0090)
L_BA22:
	nop			;ba22
L_BA23:
	sub b			;ba23
	nop			;ba24
	ret			;ba25
wrtpsg_ram:		; WRTPSG en la RAM de la pagina 0: registro A del PSG = E
	push af			;ba26   ; R#A del PSG
	out (0a0h),a		;ba27
	ld a,e			;ba29
	out (0a1h),a		;ba2a   ; = E
	pop af			;ba2c
	ret			;ba2d
rdpsg_ram:		; RDPSG en la RAM de la pagina 0: A = registro A del PSG
	out (0a0h),a		;ba2e
	nop			;ba30
	in a,(0a2h)		;ba31
	ret			;ba33
cancion_lee:		; Lee la cancion A del disco: el bloque 0xA5 + A en 0xC000 (con reintento, B75F). A = 1 es el bloque 166 (TITLE)... A = 7 el 172 (HIGH SCORE)
	ld (0b9a8h),a		;ba34   ; la cancion puesta
	add a,0a5h		;ba37   ; el bloque: 0xA5 + A
	ld bc,0c000h		;ba39   ; a 0xC000
	ld hl,00000h		;ba3c
	ld e,a			;ba3f
	ld d,000h		;ba40
	call lee_con_reintento		;ba42   ; leer, con reintento
	di			;ba45
	call interrupcion_off		;ba46   ; y sin la interrupcion
	ret			;ba49
vram_a_c000:		; (cartucho) Copia 4 KB de la VRAM (bloque A - 1, de 16 en 16 lineas) a 0xC000 (en el cartucho SIN LLAMAR; en el disco la nombra BA77)
	dec a			;ba4a
	add a,a			;ba4b
	add a,a			;ba4c
	add a,a			;ba4d
	add a,a			;ba4e
	ld h,a			;ba4f
	ld l,000h		;ba50
	xor a			;ba52
	call vram_lee_dir		;ba53   ; vram_lee_dir: Direccion de VRAM para LEER
	ld bc,(0d200h)		;ba56   ; 0xD200 argumento de prepara_vdp
	ld hl,0c000h		;ba5a
	ld d,010h		;ba5d
L_BA5F:
	ld b,000h		;ba5f
L_BA61:
	in a,(c)		;ba61   ; de la VRAM a la RAM, 256 bytes
	ld (hl),a			;ba63
	inc hl			;ba64
	djnz L_BA61		;ba65
	dec d			;ba67   ; 16 tandas: 4 KB
	jp nz,L_BA5F		;ba68
	ret			;ba6b
musica_desde_vram:		; Pone la cancion 612A sacandola de la VRAM (donde canciones_a_vram las dejo al empezar): 16 lineas de la VRAM (vram_a_c000) a 0xC000 y al motor. La usa la prueba de sonido (medido: en la cobertura solo corre alli)
	di			;ba6c
	call interrupcion_off		;ba6d   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	ld a,(0612ah)		;ba70   ; la cancion
	or a			;ba73
	jp z,silencio		;ba74   ; 0: silencio
	call vram_a_c000		;ba77   ; de la VRAM a 0xC000
	xor a			;ba7a   ; el motor: iniciar
	call 04000h		;ba7b
	xor a			;ba7e
	ld hl,04003h		;ba7f   ; su rutina de cada cuadro...
	call cadena_pon		;ba82   ; ...en la cadena
	call interrupcion_on		;ba85   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ei			;ba88
	ld bc,0c000h		;ba89   ; la cancion de 0xC000
	ld a,007h		;ba8c   ; A = 7: ponerla
	call 04000h		;ba8e
	ld bc,00000h		;ba91
	ld a,010h		;ba94
	call 04000h		;ba96
	ret			;ba99
canciones_ram:		; Lee los bloques 167, 168 y 169 (TECHNOTRIS, KARINKA y TROIKA) en 0x1000, 0x2000 y 0x3000: las tres canciones de la partida, siempre en la RAM (las de musica_desde_ram)
	ld hl,00000h		;ba9a
	ld de,000a7h		;ba9d   ; bloque 167 (0xA7)...
	ld bc,01000h		;baa0   ; ...a 0x1000
	call lee_con_reintento		;baa3   ; lee_con_reintento: Lee el bloque DE (en L
	ld hl,00000h		;baa6
	ld de,000a8h		;baa9   ; bloque 168 (0xA8)...
	ld bc,02000h		;baac   ; ...a 0x2000
	call lee_con_reintento		;baaf   ; lee_con_reintento: Lee el bloque DE (en L
	ld hl,00000h		;bab2
	ld de,000a9h		;bab5   ; bloque 169 (0xA9)...
	ld bc,03000h		;bab8   ; ...a 0x3000
	call lee_con_reintento		;babb   ; lee_con_reintento: Lee el bloque DE (en L
	ret			;babe
musica_desde_ram:		; Pone la cancion 612A (2-4) copiandola de la RAM (A - 1) * 0x1000 a 0xC000 (las de canciones_ram): la usa la partida (medido en la cobertura), sin leer el disco; 0 y 1 son silencio
	di			;babf
	call interrupcion_off		;bac0   ; interrupcion_off: IE1 (R#0) e IE0 (R#1) apagados
	ld a,(0612ah)		;bac3   ; la cancion
	or a			;bac6
	jp z,silencio		;bac7   ; 0: silencio
	dec a			;baca
	jp z,silencio		;bacb   ; 1: tambien
	add a,a			;bace   ; (A - 1) * 16: el byte alto de la direccion
	add a,a			;bacf
	add a,a			;bad0
	add a,a			;bad1
	ld de,0c000h		;bad2   ; a 0xC000...
	ld h,a			;bad5   ; ...desde (A - 1) * 0x1000
	ld l,000h		;bad6
	ld bc,01000h		;bad8   ; 4 KB
	ldir		;badb
	xor a			;badd   ; el motor: iniciar
	call 04000h		;bade
	xor a			;bae1
	ld hl,04003h		;bae2   ; su rutina de cada cuadro
	call cadena_pon		;bae5   ; cadena_pon: Pone la rutina HL en la ranura A (0-3) de la cadena de la interrupcion
	call interrupcion_on		;bae8   ; interrupcion_on: El gancho (0x0038 y H.TIMI a B093) y el bit IE0 de R#1
	ei			;baeb
	ld bc,0c000h		;baec   ; la cancion de 0xC000
	ld a,007h		;baef   ; A = 7: ponerla
	call 04000h		;baf1
	ld bc,00000h		;baf4
	ld a,010h		;baf7
	call 04000h		;baf9
	ret			;bafc
c_rand:		; (cartucho) rand(HL): un numero de 0 a HL - 1. La semilla (BB19) se mezcla con el registro R del Z80 (que corre con cada instruccion) y se divide por HL
	push hl			;bafd
	ld hl,(0bb19h)		;bafe   ; 0xBB19 argumento de c_rand
	ld de,(0bb1bh)		;bb01   ; 0xBB1B argumento de c_rand
	ld a,r		;bb05   ; (cartucho) R: cambia con cada instruccion ejecutada, asi que depende de cuanto se ha tardado
	add a,l			;bb07
	ld l,a			;bb08
	adc hl,de		;bb09
	inc de			;bb0b
	ld (0bb1bh),hl		;bb0c   ; 0xBB1B argumento de c_rand
	ld (0bb19h),de		;bb0f   ; 0xBB19 argumento de c_rand
	pop de			;bb13
	call L_BB42		;bb14   ; el resto de dividir por HL
	ex de,hl			;bb17
	ret			;bb18

; ----------------------------------------------------------------------
; DATOS c_rand_semilla: La semilla de rand (dos palabras)
;   0xbb19..0xbb1d  (4 bytes)
DATA_c_rand_semilla:
	defb 000h,000h,000h,000h	; bb19

; ======================================================================
; CODIGO 0xbb1d..0xbba4  (135 bytes)
; ======================================================================


c_and:		; HL = HL & DE
	ld a,h			;bb1d   ; byte alto
	and d			;bb1e
	ld h,a			;bb1f
	ld a,l			;bb20   ; byte bajo
	and e			;bb21
	ld l,a			;bb22
	ret			;bb23
c_or:		; HL = HL | DE
	ld a,h			;bb24   ; byte alto
	or d			;bb25
	ld h,a			;bb26
	ld a,l			;bb27   ; byte bajo
	or e			;bb28
	ld l,a			;bb29
	ret			;bb2a
c_mul32:		; Multiplicacion HL * DE con el resultado de 32 bits (DE la parte alta, HL la baja)
	ld b,h			;bb2b   ; BC = el primero
	ld c,l			;bb2c
	ld hl,00000h		;bb2d
	ld a,010h		;bb30   ; 16 bits
L_BB32:
	add hl,hl			;bb32   ; el resultado de 32 bits (DE:HL) a la izquierda
	rl e		;bb33
	rl d		;bb35
	jr nc,L_BB3D		;bb37
	add hl,bc			;bb39   ; si salia un 1, suma
	jr nc,L_BB3D		;bb3a
	inc de			;bb3c   ; con acarreo a la parte alta
L_BB3D:
	dec a			;bb3d
	jp nz,L_BB32		;bb3e
	ret			;bb41
L_BB42:
	ex de,hl			;bb42
c_udiv_de:		; Division sin signo: HL = DE / HL, DE = el resto
	ld b,h			;bb43   ; BC = el divisor
	ld c,l			;bb44
	ld hl,00000h		;bb45
	ld a,010h		;bb48   ; 16 bits
L_BB4A:
	sla e		;bb4a   ; el dividendo a la izquierda, al resto
	rl d		;bb4c
	adc hl,hl		;bb4e
	inc e			;bb50
	sbc hl,bc		;bb51   ; (cartucho) cabe?
	jp nc,L_BB58		;bb53
	add hl,bc			;bb56   ; no: se deshace
	dec e			;bb57
L_BB58:
	dec a			;bb58
	jp nz,L_BB4A		;bb59
	ex de,hl			;bb5c   ; HL = el cociente, DE = el resto
	ret			;bb5d
c_eq:		; HL = 1 si HL == DE, 0 si no
	or a			;bb5e   ; HL - DE
	sbc hl,de		;bb5f
	ld hl,00000h		;bb61   ; 0 si distintos
	ret nz			;bb64
	inc hl			;bb65   ; 1 si iguales
	ret			;bb66
c_ne:		; HL = 1 si HL != DE, 0 si no
	or a			;bb67   ; HL - DE
	sbc hl,de		;bb68
	ld hl,00000h		;bb6a   ; 0 si iguales
	ret z			;bb6d
	inc l			;bb6e   ; 1 si distintos
	ret			;bb6f
L_BB70:
	inc de			;bb70
c_uge:		; HL = 1 si HL >= DE (sin signo), 0 si no
	or a			;bb71   ; HL - DE
	sbc hl,de		;bb72
	ld hl,00000h		;bb74   ; 0 si es menor
	ret c			;bb77
	inc l			;bb78   ; 1 si no
	ret			;bb79
L_BB7A:
	inc hl			;bb7a
c_ule:		; HL = 1 si HL <= DE (sin signo), 0 si no
	or a			;bb7b   ; DE - HL
	ex de,hl			;bb7c
	sbc hl,de		;bb7d
	ld hl,00000h		;bb7f   ; 0 si DE < HL
	ret c			;bb82
	inc l			;bb83   ; 1 si no
	ret			;bb84
c_switch:		; El switch de C: salta al caso L (0, 1, ...) de la tabla de palabras pegada detras del call; si no lo hay (0000), sigue detras de la tabla
	ld c,000h		;bb85   ; C = el caso que se mira
	ld b,l			;bb87   ; B = el que se busca
	pop hl			;bb88   ; HL = la tabla (la vuelta del call)
L_BB89:
	ld e,(hl)			;bb89   ; la palabra del caso
	inc hl			;bb8a
	ld d,(hl)			;bb8b
	inc hl			;bb8c
	ld a,d			;bb8d
	or e			;bb8e
	jr z,L_BB98		;bb8f   ; 0000: no hay: por defecto
	ld a,b			;bb91
	cp c			;bb92
	jr z,L_BB99		;bb93   ; el que se busca?
	inc c			;bb95
	jr L_BB89		;bb96
L_BB98:
	ex de,hl			;bb98   ; por defecto: detras de la tabla
L_BB99:
	ex de,hl			;bb99   ; al caso
	jp (hl)			;bb9a
c_strcpy:		; strcpy(HL, DE): copia la cadena DE (con su 0) en HL
	ex de,hl			;bb9b
L_BB9C:
	ld a,(de)			;bb9c   ; un byte de la cadena
	ld (hl),a			;bb9d
	or a			;bb9e   ; hasta el 0, que tambien se copia
	ret z			;bb9f
	inc hl			;bba0
	inc de			;bba1
	jr L_BB9C		;bba2

; ----------------------------------------------------------------------
; DATOS libre_prog: El final del bloque 60 sin usar: ceros hasta BBFB y bytes
;   0x02 hasta 0xBFFF (lo que habia en la memoria al grabarlo)
;   0xbba4..0xc000  (1116 bytes)
DATA_libre_prog:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bba4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbb4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbc4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbd4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbe4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,002h,002h,002h	; bbf4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc04  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc14  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc24  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc34  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc44  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc54  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc64  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc74  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc84  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bc94  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bca4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bcb4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bcc4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bcd4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bce4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bcf4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd04  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd14  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd24  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd34  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd44  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd54  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd64  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd74  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd84  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bd94  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bda4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bdb4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bdc4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bdd4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bde4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bdf4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be04  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be14  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be24  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be34  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be44  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be54  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be64  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be74  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be84  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; be94  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bea4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; beb4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bec4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bed4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bee4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bef4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf04  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf14  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf24  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf34  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf44  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf54  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf64  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf74  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf84  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bf94  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bfa4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bfb4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bfc4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bfd4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bfe4  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; bff4  ............
