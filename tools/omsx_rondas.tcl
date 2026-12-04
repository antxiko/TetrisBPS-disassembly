# omsx_rondas.tcl - Las seis imagenes de final de ronda del disquete, en openMSX (lo que pinta el MSX de verdad).
# Con el disco arrancado, espacio a golpes hasta que el programa entra en la pantalla de eleccion (prog:7412,
# `call A51E`, 0xCD). Ahi se le desvia a final_ronda (prog:6391, `ld (6CFE),hl`, 0x22) con HL = la ronda y la
# vuelta puesta en 7412; cuando final_ronda vuelve de cargar la imagen (prog:63CE, 0xED: justo tras `call B6E6`)
# se vuelcan los primeros 54272 bytes de la VRAM a $CT_DIR/ronda_<r>.bin y los registros del VDP. Luego sigue
# (con una tecla pulsada para que no espere) y en la siguiente entrada a la eleccion va la ronda siguiente.
set renderer none
set throttle off
set mute on
set ::dir_ct $::env(CT_DIR)
set ::ronda 0

proc ::ct_apunta {txt} {
    set f [open [file join $::dir_ct resultado.txt] a]
    puts $f $txt
    close $f
}

set ::ct_golpes 1
proc ::ct_golpe {} {
    if {!$::ct_golpes} return
    keymatrixdown 8 0x01
    after time 0.07 {keymatrixup 8 0x01}
    after time 0.3 ::ct_golpe
}
after time 6 ::ct_golpe

debug set_bp 0x7412 {[debug read memory 0x7412] == 0xCD && [debug read memory 0x6391] == 0x22} {
    if {$::ronda < 6} {
        set ::ct_golpes 0
        keymatrixdown 8 0x01
        set sp [expr {[reg SP] - 2}]
        debug write memory $sp [expr {0x7412 & 0xFF}]
        debug write memory [expr {$sp + 1}] [expr {0x7412 >> 8}]
        reg SP $sp
        reg HL $::ronda
        reg PC 0x6391
        ::ct_apunta [format "ronda %d: a final_ronda" $::ronda]
    } else {
        ::ct_apunta "hecho"
        exit
    }
}

debug set_bp 0x63CE {[debug read memory 0x63CE] == 0xED} {
    set f [open [file join $::dir_ct [format "ronda_%d_bp.bin" $::ronda]] wb]
    puts -nonewline $f [debug read_block VRAM 0 131072]
    close $f
    set ::r_tarde $::ronda
    after time 3 {
        set f [open [file join $::dir_ct [format "ronda_%d.bin" $::r_tarde]] wb]
        puts -nonewline $f [debug read_block VRAM 0 131072]
        close $f
        set r ""
        for {set k 0} {$k < 24} {incr k} { append r [format "%02X " [vdpreg $k]] }
        ::ct_apunta [format "ronda %d: 3 s despues R#0-23 = %s" $::r_tarde $r]
    }
    set r ""
    for {set k 0} {$k < 24} {incr k} { append r [format "%02X " [vdpreg $k]] }
    ::ct_apunta [format "ronda %d: VRAM volcada; R#0-23 = %s" $::ronda $r]
    incr ::ronda
    keymatrixup 8 0x01
    set ::ct_golpes 1
    after time 4 ::ct_golpe
}

after time 400 {::ct_apunta "tiempo agotado"; exit}
