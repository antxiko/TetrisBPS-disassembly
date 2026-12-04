# omsx_contraste.tcl - Los contrastes del repaso en openMSX (lo mismo que tools/contraste.py en nuestro emulador).
#   CT_MODO = sonido: el espacio pulsado desde el arranque; ?pasa por prog:AAE2 (la prueba de sonido)?
#   CT_MODO = demo:   espacio a golpes hasta GAME OVER (prog:942C); luego nada; al entrar en la demostracion
#                     (prog:CE5A) se vuelca el guion que va a jugar (HL) y el del nivel 0 (B94A).
# Todo en el programa copiado a la RAM (0x8000-0xDEFF): cada punto de parada mira su primer byte para no saltar
# con la ROM o la BIOS en esa direccion. Resultado en $CT_DIR/resultado.txt.
set renderer none
set throttle off
set mute on
set ::dir_ct $::env(CT_DIR)

proc ::ct_apunta {txt} {
    set f [open [file join $::dir_ct resultado.txt] a]
    puts $f $txt
    close $f
}
proc ::ct_cadena {a} {
    set s ""
    for {set k 0} {$k < 500} {incr k} {
        set c [debug read memory [expr {$a + $k}]]
        if {$c == 0} break
        append s [format %c $c]
    }
    return $s
}

if {$::env(CT_MODO) eq "sonido"} {
    keymatrixdown 8 0x01
    # se suelta justo despues de que la puesta en marcha lo lea (prog:801D tecla_alguna; 8020 `ld a,l`, 0x7D)
    debug set_bp 0x8020 {[debug read memory 0x8020] == 0x7D} {
        keymatrixup 8 0x01
        ::ct_apunta [format "puesta en marcha: tecla_alguna = %d" [reg L]]
    }
    # AAE2: `ld de,0062h` (0x11)
    debug set_bp 0xAAE2 {[debug read memory 0xAAE2] == 0x11} {
        ::ct_apunta "sonido: pasa por AAE2 (prueba de sonido)"
        exit
    }
    after time 60 {::ct_apunta "sonido: no pasa por AAE2"; exit}
}

if {$::env(CT_MODO) eq "demo"} {
    set ::ct_golpes 1
    proc ::ct_golpe {} {
        if {!$::ct_golpes} return
        keymatrixdown 8 0x01
        after time 0.07 {keymatrixup 8 0x01}
        after time 0.14 ::ct_golpe
    }
    after time 8 ::ct_golpe
    # 942C GAME OVER: `ld hl,0000h` (0x21); deja de pulsar
    debug set_bp 0x942C {[debug read memory 0x942C] == 0x21} {
        if {$::ct_golpes} {
            set ::ct_golpes 0
            ::ct_apunta "game over; guion del nivel 0: [::ct_cadena 0xB94A]"
            # la tabla de records espera una tecla
            after time 6 {keymatrixdown 8 0x01; after time 0.1 {keymatrixup 8 0x01}}
        }
    }
    # CE5A demostracion: `ld (D326),hl` (0x22)
    debug set_bp 0xCE5A {[debug read memory 0xCE5A] == 0x22 && !$::ct_golpes} {
        ::ct_apunta [format "demostracion con el guion 0x%04X: %s" [reg HL] [::ct_cadena [reg HL]]]
        exit
    }
    after time 600 {::ct_apunta "demo: no llega a la demostracion"; exit}
}
