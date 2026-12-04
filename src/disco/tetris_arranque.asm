; ==========================================================================
; TETRIS - BPS (1988) - disquete v2 - arranque
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c000


; ----------------------------------------------------------------------
; DATOS cabecera: "MSX_04  ": jp $ (EB FE) / nop, nombre, y los datos del
;   disco: 512 bytes por sector, 2 por grupo, 1 reservado, 2 FAT de 3
;   sectores, 112 entradas de directorio, 1440 sectores (0x05A0), medio 0xF9,
;   9 sectores por pista, 2 caras. El directorio esta vacio: el disco no lleva
;   ficheros
;   0xc000..0xc01e  (30 bytes)

; ----------------------------------------------------------------------
; ===== Sector 0: la cabecera del disco (la de un disco de 720 KB) y el arranque del juego =====
; ----------------------------------------------------------------------
DATA_cabecera:
	defb 0ebh,0feh,090h,04dh,053h,058h,05fh,030h,034h,020h,020h,000h,002h,002h,001h,000h	; c000  ...MSX_04  .....
	defb 002h,070h,000h,0a0h,005h,0f9h,003h,000h,009h,000h,002h,000h,000h,000h	; c010  .p............

; ======================================================================
; CODIGO 0xc01e..0xc054  (54 bytes)
; ======================================================================


arranca:		; El arranque: la primera llamada (Cy = 0) vuelve; la segunda lee el bloque 1 (sectores 8-15) en 0x0100 y salta alli (el cargador)
	ret nc			;c01e   ; Cy = 0: la primera llamada del MSX, sin el DOS todavia: se vuelve sin hacer nada
	di			;c01f   ; con Cy = 1 el DOS ya esta: RAM en las cuatro paginas
	ld sp,0d000h		;c020   ; la pila bajo 0xD000
	ld d,000h		;c023   ; DE = 1: el bloque 1
	ld e,001h		;c025
	ld hl,00100h		;c027   ; a 0x0100, en la RAM de la pagina 0
	call lee_bloque		;c02a   ; lee_bloque: 8 sectores
	jp 00100h		;c02d   ; al cargador (bloque 1)
pon_dta:		; BDOS 0x1A: el DTA (donde deja lo leido) = DE
	ex de,hl			;c030   ; DE = HL: el destino
	ld c,01ah		;c031   ; funcion 0x1A del BDOS
	call 0f37dh		;c033
	ret			;c036   ; (lo mismo que cargador:099F y prog:B629)
lee_bloque:		; Lee el bloque DE (4 KB: los sectores 8*DE a 8*DE+7) en HL por el BDOS (funcion 0x2F, unidad A) y vuelve con HL 0x1000 mas alla (el bloque siguiente). La misma rutina que cargador:09C3 y prog:B64D
	push de			;c037
	push hl			;c038
	push de			;c039   ; el destino, para el DTA
	call pon_dta		;c03a   ; pon_dta
	pop hl			;c03d   ; HL = el bloque
	ld a,h			;c03e   ; A = el byte alto del bloque (H): la unidad que se pasa en L (0 = A)
	ld h,000h		;c03f   ; HL = bloque * 8: el primer sector
	add hl,hl			;c041
	add hl,hl			;c042
	add hl,hl			;c043
	ex de,hl			;c044   ; DE = el primer sector
	ld h,008h		;c045   ; H = 8 sectores
	ld l,a			;c047   ; L = A (0: la unidad A)
	ld c,02fh		;c048   ; BDOS 0x2F: leer sectores absolutos
	call 0f37dh		;c04a
	pop hl			;c04d   ; el destino...
	ld de,01000h		;c04e   ; ...mas 4 KB: el sitio del bloque siguiente
	add hl,de			;c051
	pop de			;c052
	ret			;c053

; ----------------------------------------------------------------------
; DATOS resto_sector0: El resto del sector, que nadie lee (el programa solo
;   usa C01E-C053): ceros y, desde C080, tiras de bytes 0x11 cortadas por
;   0x70, 0x71 y 0x17, con forma de puntos de SCREEN 7 (dos puntos del color
;   1). Lo que habia en la memoria cuando se escribio el sector
;   0xc054..0xc200  (428 bytes)
DATA_resto_sector0:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c054  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c064  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,011h,011h,011h	; c074  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,070h,000h,000h,000h	; c084  ............p...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,071h,011h,011h,011h,011h,011h	; c094  ..........q.....
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c0a4  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c0b4  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,070h,000h,000h,000h,000h,000h	; c0c4  ..........p.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0f4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c104  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,071h,011h,011h,011h	; c114  ............q...
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c124  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c134  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c144  ................
	defb 011h,017h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,071h,011h,011h,011h	; c154  ............q...
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c164  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c174  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,070h,000h,000h,000h	; c184  ............p...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,011h,011h,011h,011h,011h,011h	; c194  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c1a4  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; c1b4  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,017h,000h,000h,000h,000h,000h,000h	; c1c4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1f4  ............
