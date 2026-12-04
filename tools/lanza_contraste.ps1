# lanza_contraste.ps1 -modo sonido|demo: UN openMSX (Sony HB-F900, MSX2 japones a 60 Hz) con tools/omsx_contraste.tcl;
# lo que ve, en work/contraste_<modo>/resultado.txt.
param([string]$modo = "sonido", [string]$maquina = "Sony_HB-F900")
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
$dir = "work/contraste_$modo"
New-Item -ItemType Directory -Force $dir | Out-Null
Remove-Item "$dir/resultado.txt" -ErrorAction SilentlyContinue
$env:CT_DIR = $dir
$env:CT_MODO = $modo
$args_ = @("-machine", $maquina, "-cart", "tetris.rom", "-romtype", "ASCII8", "-script", "tools/omsx_contraste.tcl")
Start-Process -FilePath "C:\Program Files\openMSX\openmsx.exe" -ArgumentList $args_ -WorkingDirectory $raiz -Wait -WindowStyle Minimized
Get-Content "$dir/resultado.txt"
