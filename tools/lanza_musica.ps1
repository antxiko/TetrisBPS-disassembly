# lanza_musica.ps1 -clase psg|fm -n 1..7 [-segs 150]
# UN openMSX con el cartucho y tools/omsx_musica.tcl: la cancion n tocada por su motor. psg: Sony HB-F900 (MSX2 sin
# MSX-MUSIC: el motor toca el arreglo de PSG); fm: Panasonic FS-A1GT (con MSX-MUSIC: el arreglo de FM). En
# work/musica/omsx_<clase>_<n>: escrituras.txt y sonido.wav.
param([string]$clase = "psg", [int]$n = 1, [int]$segs = 150, [string]$rom = "tetris.rom", [string]$suf = "")
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
$env:MUS_DIR = "work/musica/omsx_$($clase)_$($n)$($suf)"
$env:MUS_N = "$n"
$env:MUS_SEGS = "$segs"
New-Item -ItemType Directory -Force $env:MUS_DIR | Out-Null
$maquina = if ($clase -eq "psg") { "Sony_HB-F900" } else { "Panasonic_FS-A1GT" }
$args_ = @("-machine", $maquina, "-cart", $rom, "-romtype", "ASCII8", "-script", "tools/omsx_musica.tcl")
Start-Process -FilePath "C:\Program Files\openMSX\openmsx.exe" -WorkingDirectory $raiz -ArgumentList $args_ -Wait -WindowStyle Minimized
