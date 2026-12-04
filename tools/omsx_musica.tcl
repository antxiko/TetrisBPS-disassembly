# omsx_musica.tcl - Una cancion (MUS_N, 1-7) tocada por el motor del cartucho en openMSX (tools/lanza_musica.ps1).
# La primera peticion de musica (prog:8E08, la de la presentacion) se cambia por la cancion MUS_N (0x9422); cuando
# musica_pon vuelve (8E35) el programa se queda en el `jr $` de 9335 con las interrupciones abiertas: solo suena el
# motor (0x1003, cada cuadro, desde la interrupcion). Apunta en $MUS_DIR/escrituras.txt: F en cada entrada al
# motor, W r v del PSG (puertos 0xA0/0xA1) y O r v del OPLL (0x7C/0x7D); graba el sonido en $MUS_DIR/sonido.wav.
# Para a los MUS_SEGS segundos emulados.
set renderer none
set throttle off
set mute on
set ::dir $::env(MUS_DIR)
set ::n $::env(MUS_N)
set ::segs $::env(MUS_SEGS)
file mkdir $::dir
set ::log {}
set ::va 0
set ::reg 0
set ::opll 0
debug set_watchpoint write_io 0xA0 {} { set ::reg [expr {$::wp_last_value & 0x0F}] }
debug set_watchpoint write_io 0xA1 {} { if {$::va} { lappend ::log "W $::reg $::wp_last_value" } }
debug set_watchpoint write_io 0x7C {} { set ::opll $::wp_last_value }
debug set_watchpoint write_io 0x7D {} { if {$::va} { lappend ::log "O $::opll $::wp_last_value" } }
# el motor: 0x1003 `jp 1076` en la RAM de la pagina 0
debug set_bp 0x1003 {[debug read memory 0x1003] == 0xC3 && [debug read memory 0x1004] == 0x76} {
    if {$::va} { lappend ::log "F" }
}
proc acaba {} {
    record stop
    set f [open [file join $::dir escrituras.txt] w]
    puts $f [join $::log "\n"]
    close $f
    exit
}
# musica_pon (8E08 `di`, 8E09 `call 83CC`): la primera vez, la cancion n
debug set_bp 0x8E08 {[debug read memory 0x8E08] == 0xF3 && [debug read memory 0x8E09] == 0xCD} {
    if {$::va == 0} {
        debug write memory 0x9422 $::n
        debug write memory 0x9423 0
        set ::va 1
        lappend ::log "S $::n"
        record start -audioonly [file join [pwd] $::dir sonido.wav]
        after time $::segs acaba
    }
}
# la vuelta de musica_pon (8E35 `ret`): al `jr $` de 9335
debug set_bp 0x8E35 {[debug read memory 0x8E35] == 0xC9 && [debug read memory 0x9335] == 0x18} {
    if {$::va == 1} { set ::va 2; reg pc 0x9335 }
}
after time 1500 exit
