# lanza_rondas.ps1: UN openMSX (Sony HB-F900, MSX2 con disquetera) con el disquete v2 y tools/omsx_rondas.tcl;
# las VRAM volcadas en work/disco/rondas_omsx/ronda_<r>.bin y lo visto en resultado.txt.
param([string]$maquina = "Sony_HB-F900")
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
$dir = "work/disco/rondas_omsx"
New-Item -ItemType Directory -Force $dir | Out-Null
Remove-Item "$dir/*" -ErrorAction SilentlyContinue
$env:CT_DIR = $dir
$args_ = @("-machine", $maquina, "-diska", "tetris_v2.dsk", "-script", "tools/omsx_rondas.tcl")
Start-Process -FilePath "C:\Program Files\openMSX\openmsx.exe" -ArgumentList $args_ -WorkingDirectory $raiz -Wait -WindowStyle Minimized
Get-Content "$dir/resultado.txt"
