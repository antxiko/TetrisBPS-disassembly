# lanza_ritmo.ps1 [-tras 10]: UN openMSX (Sony HB-F900, 60 Hz) con tools/omsx_ritmo.tcl; en work/ritmo/.
param([string]$tras = "10")
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
New-Item -ItemType Directory -Force "work/ritmo" | Out-Null
Remove-Item "work/ritmo/ritmo.txt" -ErrorAction SilentlyContinue
$env:RT_DIR = "work/ritmo"
$env:RT_TRAS = $tras
$args_ = @("-machine", "Sony_HB-F900", "-cart", "tetris.rom", "-romtype", "ASCII8", "-script", "tools/omsx_ritmo.tcl")
Start-Process -FilePath "C:\Program Files\openMSX\openmsx.exe" -WorkingDirectory $raiz -ArgumentList $args_ -Wait -WindowStyle Minimized
Get-Content "work/ritmo/ritmo.txt"
