# omsx_ritmo.tcl - El ritmo del programa en openMSX: el tiempo emulado desde el INIT del cartucho (0x4010) hasta la
# presentacion (prog:D4C0) y la demostracion (prog:CE5A), y la VRAM (128 KB) RT_TRAS segundos despues de empezar
# la demostracion. En $RT_DIR: ritmo.txt y vram.bin.
set renderer none
set throttle off
set mute on
set ::dir_rt $::env(RT_DIR)
set ::t0 0
proc ::rt_apunta {txt} {
    set f [open [file join $::dir_rt ritmo.txt] a]
    puts $f $txt
    close $f
}
debug set_bp 0x4010 {[debug read memory 0x4010] == 0x31 && [debug read memory 0x4011] == 0x70} {
    if {$::t0 == 0} { set ::t0 [machine_info time]; ::rt_apunta "init 0" }
}
debug set_bp 0xD4C0 {[debug read memory 0xD4C0] == 0xCD && [debug read memory 0xD4C1] == 0xA7} {
    ::rt_apunta [format "titulo %.4f" [expr {[machine_info time] - $::t0}]]
}
debug set_bp 0xCE5A {[debug read memory 0xCE5A] == 0x22} {
    ::rt_apunta [format "demostracion %.4f" [expr {[machine_info time] - $::t0}]]
    after time $::env(RT_TRAS) {
        set f [open [file join $::dir_rt vram.bin] wb]
        puts -nonewline $f [debug read_block VRAM 0 0x20000]
        close $f
        ::rt_apunta [format "vram %.4f" [expr {[machine_info time] - $::t0}]]
        exit
    }
}
after time 600 exit
