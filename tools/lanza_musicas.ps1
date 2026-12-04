# lanza_musicas.ps1: las 7 canciones en PSG y en FM, una tras otra (tools/lanza_musica.ps1), 300 s cada una.
$raiz = Split-Path -Parent $PSScriptRoot
foreach ($clase in @("psg", "fm")) {
    foreach ($n in 1..7) {
        & "$PSScriptRoot\lanza_musica.ps1" -clase $clase -n $n -segs 300
        "$clase $n hecho" | Out-File -Append -Encoding ascii "$raiz\work\musica\progreso.txt"
    }
}
