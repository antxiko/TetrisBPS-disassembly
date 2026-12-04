; ==========================================================================
; TETRIS - BPS (1988) - MSX2 - MegaROM de 128 KB (ASCII 8 KB) - arranque
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: Cabecera de cartucho: "AB", INIT = 0x4010, sin STATEMENT,
;   DEVICE ni TEXT
;   0x4000..0x4010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............

; ======================================================================
; CODIGO 0x4010..0x4070  (96 bytes)
; ======================================================================


init:		; INIT del cartucho: busca la ranura de la RAM (la de la pagina 3), la pone en la pagina 2 y copia el programa
	ld sp,0f370h		;4010   ; la pila bajo las variables de la BIOS
	in a,(0a8h)		;4013   ; las ranuras de ahora
	ld (0f373h),a		;4015   ; se guardan en F373
	and 0c0h		;4018   ; la de la pagina 3: la RAM
	rlca			;401a   ; a los bits 0-1
	rlca			;401b
	ld hl,0fcc1h		;401c   ; EXPTBL: esta expandida?
	ld e,a			;401f
	ld d,000h		;4020   ; HL = EXPTBL + ranura
	add hl,de			;4022
	ld e,000h		;4023
	bit 7,(hl)		;4025   ; bit 7: la ranura esta expandida
	jr z,L_4039		;4027
	ld e,a			;4029   ; si: su subranura (SLTTBL, FCC5)
	ld hl,0fcc5h		;402a
	add hl,de			;402d
	ld e,a			;402e
	ld a,(hl)			;402f   ; la subranura de la pagina 3
	and 0c0h		;4030
	rlca			;4032
	rlca			;4033
	rlca			;4034
	rlca			;4035
	or 080h		;4036   ; bit 7: expandida
	add a,e			;4038   ; + la ranura
L_4039:
	ld (0f372h),a		;4039   ; la ranura de la RAM, en F372 (el programa la vuelve a leer en 88BA)
	ld hl,08000h		;403c   ; ENASLT: la RAM en la pagina 2 (0x8000-0xBFFF)
	call 00024h		;403f   ; BIOS ENASLT - Switches to specified slot and page definitively
	di			;4042
	ld a,000h		;4043   ; pagina 0 de la ROM en 0x6000
	ld (06800h),a		;4045
	ld hl,06100h		;4048   ; su 0x0100-0x1FFF a 0x8000
	ld de,08000h		;404b   ; destino 0x8000
	ld bc,01f00h		;404e   ; 0x1F00 bytes (sin la cabecera ni este codigo)
	ldir		;4051
	ld a,001h		;4053   ; pagina 1: 0x2000-0x3FFF a 0x9F00
	ld (06800h),a		;4055
	ld hl,06000h		;4058   ; 0x6000-0x7FFF de la pagina 1
	ld bc,02000h		;405b   ; 8 KB, detras de lo anterior
	ldir		;405e
	ld a,002h		;4060   ; pagina 2: 0x4000-0x5FFF a 0xBF00
	ld (06800h),a		;4062
	ld hl,06000h		;4065   ; 0x6000-0x7FFF de la pagina 2
	ld bc,02000h		;4068   ; 8 KB
	ldir		;406b
	jp 08000h		;406d   ; al programa en la RAM (inicio)

; ----------------------------------------------------------------------
; DATOS arranque_relleno: Ceros hasta 0x40FF: lo que sigue (ROM 0x0100) es el
;   programa
;   0x4070..0x4100  (144 bytes)
DATA_arranque_relleno:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4070  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4080  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4090  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40f0  ................
