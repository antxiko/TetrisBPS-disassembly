#!/usr/bin/env python3
"""La musica tocada por el motor del cartucho en nuestro emulador (tools/tetris_run.py) y cotejada con openMSX
(tools/lanza_musica.ps1 + tools/omsx_musica.tcl), registro a registro y cuadro a cuadro.

El mismo procedimiento en los dos lados: en la primera peticion de musica (prog:8E08, la de la presentacion) 0x9422
pasa a ser la cancion n (1-7); cuando musica_pon vuelve (8E35) el programa se queda en el `jr $` de 9335 y solo
suena el motor, una vez por cuadro desde la interrupcion. Se apuntan las escrituras a los puertos del PSG
(0xA0/0xA1) y del OPLL (0x7C/0x7D) y una F en cada entrada al motor (0x1003).

clase "psg": sin MSX-MUSIC (como el Sony HB-F900): el motor toca el arreglo de PSG.
clase "fm": con MSX-MUSIC (como la FS-A1GT): RDSLT da "APRLOPLL" en 0x4018 de la ranura 0 y el motor toca el
arreglo de FM (9 canales del OPLL) y lo que tenga para el PSG.

MUS_SUF (entorno): un sufijo para los directorios (una variante, con TETRIS_ROM); por defecto ninguno.

Uso:  musica.py toca <clase> <n> <cuadros>   escribe work/musica/emu_<clase>_<n>/escrituras.txt
      musica.py coteja <clase> <n>            compara con work/musica/omsx_<clase>_<n>/escrituras.txt: el estado de
                                              los registros en cada F
      musica.py mp3 <clase> <n> <segundos>    el sonido de openMSX (sonido.wav) a work/mp3/<clase>_<n>.mp3
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)

FIRMA = b"APRLOPLL"


def toca(clase, n, cuadros):
    from tetris_run import Tetris
    g = Tetris()
    log = []
    estado = {"va": 0, "reg": 0, "opll": 0, "fotos": []}
    maq = g.maq
    escribe0 = maq.escribe

    def escribe(p, v):
        p &= 0xFF
        if p == 0xA0:
            estado["reg"] = v & 0x0F
        elif p == 0xA1 and estado["va"]:
            log.append("W %d %d" % (estado["reg"], v & 0xFF))
        elif p == 0x7C:
            estado["opll"] = v & 0xFF
        elif p == 0x7D and estado["va"]:
            log.append("O %d %d" % (estado["opll"], v & 0xFF))
        escribe0(p, v)
    maq.escribe = escribe
    bios0 = g.bios

    def bios(pc):
        if pc == 0x0090:                                   # GICINI: lo que escribe la BIOS de verdad (openMSX)
            for r, v in ((8, 0), (9, 0), (10, 0), (7, 0xB8)):
                escribe(0xA0, r)
                escribe(0xA1, v)
            return
        if clase == "fm" and pc == 0x000C:                 # RDSLT: el MSX-MUSIC en la ranura 0
            hl = (g.h << 8) | g.l
            if (g.a & 3) == 0 and 0x4018 <= hl < 0x4020:
                g.a = FIRMA[hl - 0x4018]
                return
        bios0(pc)
    g.bios = bios
    paso0 = g.paso

    def paso():
        pc = g.pc
        if pc == 0x8E08 and g.mem[0x8E08] == 0xF3 and estado["va"] == 0:
            g.mem[0x9422], g.mem[0x9423] = n, 0
            estado["va"] = 1
            log.append("S %d" % n)
        elif pc == 0x8E35 and estado["va"] == 1:
            estado["va"] = 2
            g.pc = 0x9335
            return
        elif pc == 0x1003 and g.ram_en_0 and estado["va"]:
            log.append("F")
            estado["fotos"].append(g.mem[0x143C] | g.mem[0x143D] << 8)
        paso0()
    g.paso = paso
    g.apunta = False
    g.arranca()
    hechos = 0
    while hechos < cuadros:
        g.cuadros(1)
        if estado["va"]:
            hechos += 1
        # con la vuelta encontrada (o la cancion acabada: 143C = 0), 120 cuadros mas y basta
        fin = len(estado["fotos"]) > 10 and estado["fotos"][-1] == 0
        if fin and estado.get("tras") is None:
            estado["tras"] = hechos
        if estado.get("tras") is not None and hechos > estado["tras"] + 120:
            break
    fin = next((k for k, x in enumerate(estado["fotos"]) if k > 10 and x == 0), None)
    if fin is not None:
        log.append("E %d" % fin)
    d = os.path.join(RAIZ, "work", "musica", "emu_%s_%d%s" % (clase, n, os.environ.get("MUS_SUF", "")))
    os.makedirs(d, exist_ok=True)
    open(os.path.join(d, "escrituras.txt"), "w").write("\n".join(log) + "\n")
    return log


def estados(lineas):
    """El estado de los registros (PSG 0-13, OPLL 0x00-0x38) en cada F, desde la S."""
    psg, opll = [0] * 16, [0] * 0x40
    out = []
    empezado = False
    for ln in lineas:
        p = ln.split()
        if not p:
            continue
        if p[0] == "S":
            empezado = True
            continue
        if not empezado:
            continue
        if p[0] == "W":
            psg[int(p[1]) & 15] = int(p[2])
        elif p[0] == "O":
            opll[int(p[1]) & 0x3F] = int(p[2])
        elif p[0] == "F":
            out.append((tuple(psg[:14]), tuple(opll[:0x39])))
    return out


def lee(ruta):
    return open(ruta).read().split("\n")


def alinea(est):
    """Desde el primer cuadro con un tono puesto (PSG 0-5 u OPLL 0x10-0x18): lo de antes son las ordenes de
    musica_pon, y en que cuadro caen depende de donde llegue la interrupcion."""
    for k, (psg, opll) in enumerate(est):
        if any(psg[:6]) or any(opll[0x10:0x19]):
            return est[k:]
    return est


def vuelta(est, ventana=600):
    """(principio, largo) de la vuelta: el periodo mas corto P en que los ultimos `ventana` cuadros son iguales a
    los de P cuadros antes; el principio, lo mas atras que siga valiendo est[i] == est[i + P]. None si no vuelve."""
    n = len(est)
    for p in range(60, (n - ventana) // 1 + 1):
        if n - ventana - p < 0:
            break
        if est[n - ventana - p:n - p] == est[n - ventana:n]:
            i = n - ventana - p
            while i > 0 and est[i - 1] == est[i - 1 + p]:
                i -= 1
            return i, p
    return None


def coteja(clase, n):
    a = alinea(estados(lee(os.path.join(RAIZ, "work", "musica", "emu_%s_%d%s" % (clase, n, os.environ.get("MUS_SUF", "")), "escrituras.txt"))))
    b = alinea(estados(lee(os.path.join(RAIZ, "work", "musica", "omsx_%s_%d%s" % (clase, n, os.environ.get("MUS_SUF", "")), "escrituras.txt"))))
    m = min(len(a), len(b))
    distintos = [k for k in range(m) if a[k] != b[k]]
    print("%s %d: %d cuadros nuestros, %d de openMSX; comparados %d, distintos %d%s" % (
        clase, n, len(a), len(b), m, len(distintos),
        (" (el primero en el %d)" % distintos[0]) if distintos else ""))
    return m, distintos


def mp3(clase, n, segs):
    import wave
    import lameenc
    w = wave.open(os.path.join(RAIZ, "work", "musica", "omsx_%s_%d%s" % (clase, n, os.environ.get("MUS_SUF", "")), "sonido.wav"))
    fr = w.getframerate()
    datos = w.readframes(int(fr * float(segs)))
    e = lameenc.Encoder()
    e.set_bit_rate(128)
    e.set_in_sample_rate(fr)
    e.set_channels(w.getnchannels())
    e.set_quality(2)
    os.makedirs(os.path.join(RAIZ, "work", "mp3"), exist_ok=True)
    salida = os.path.join(RAIZ, "work", "mp3", "%s_%d.mp3" % (clase, n))
    open(salida, "wb").write(e.encode(datos) + e.flush())
    print(salida)


if __name__ == "__main__":
    if len(sys.argv) > 4 and sys.argv[1] == "toca":
        toca(sys.argv[2], int(sys.argv[3]), int(sys.argv[4]))
    elif len(sys.argv) > 3 and sys.argv[1] == "coteja":
        coteja(sys.argv[2], int(sys.argv[3]))
    elif len(sys.argv) > 4 and sys.argv[1] == "mp3":
        mp3(sys.argv[2], int(sys.argv[3]), sys.argv[4])
    else:
        sys.exit(__doc__)
