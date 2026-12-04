#!/usr/bin/env python3
"""El disquete (v2) ejecutado: la maquina del cartucho (tools/tetris_run.py: Z80, V9938, RAM en la pagina 0 con
la interrupcion en 0x0038) puesta como la deja el DOS al arrancar un disco sin MSXDOS.SYS:

- RAM en las cuatro paginas (0xA8 = 0xFF, la RAM en la ranura 3); la BIOS vuelve a la pagina 0 si el programa
  escribe 0xA8 con la ranura 0 ahi (como hace el cartucho).
- Las entradas del entorno del DOS en la pagina 0 se atrapan: 0x0005 (BDOS), 0x000C RDSLT, 0x0014 WRSLT,
  0x001C CALSLT (la BIOS en Python, la rutina en IX), 0x0024 ENASLT (todo es RAM: no cambia nada).
- El BDOS (0x0005 y 0xF37D): 0x1A pone el DTA, 0x2F lee sectores (DE el primero, H cuantos, L la unidad) del .dsk.
- LECTURAS: cada lectura se apunta (cuadro, sector, cuantos, destino, desde donde se llamo).
- ORIGEN: de que byte del disco viene cada byte de la RAM (las copias LDIR/LDDR lo llevan consigo), y
  codigo_disco: los bytes del disco ejecutados como primer byte de instruccion.

Uso: d = Disco(); d.arranca(); d.cuadros(600)
     disco_run.py lecturas N       corre N cuadros y lista las lecturas del disco
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from tetris_run import Tetris, SLOT_RAM  # noqa: E402

SECTOR = 512
DSK = os.path.join(RAIZ, "tetris_v2.dsk")
ENTRADAS_DOS = (0x0005, 0x000C, 0x0014, 0x001C, 0x0024)


class Disco(Tetris):
    def __init__(self, dsk=None):
        self.dsk = bytearray(open(DSK, "rb").read() if dsk is None else dsk)
        super().__init__(rom=bytes(0x20000))
        self.mem[0x4000:0xC000] = bytes(0x8000)
        self.ram_en_8000 = True
        self.bancos = {0x4000: None, 0x6000: None, 0x8000: None, 0xA000: None}
        self.origen = [None] * 0x10000
        self.codigo_disco = set()
        self._ult = None
        self.lecturas = []
        self.dta = 0x0080
        self.otros_bdos = []
        # la pagina 0 del DOS: RAM con sus entradas (atrapadas en paso) y la interrupcion sin hacer nada
        self.bios0 = bytes(self.mem[0:0x4000])
        ram0 = bytearray(0x4000)
        ram0[0x0038] = 0xFB                    # ei
        ram0[0x0039] = 0xC9                    # ret
        self.mem[0:0x4000] = ram0
        self.ram_en_0 = True
        self.a8 = 0xFF
        self.mem[0xF37D] = 0xC9

    # ------------------------------------------------------------ memoria: todo RAM
    def _leer(self, d):
        self._ult = d & 0xFFFF
        return super()._leer(d)

    def _escribir(self, d, v):
        d &= 0xFFFF
        if d < 0x4000 and not self.ram_en_0:
            return
        self.mem[d] = v & 0xFF
        op = getattr(self, "_op", -1)
        if op is not None and op >= 0 and self.mem[op] == 0xED and \
                self.mem[(op + 1) & 0xFFFF] in (0xA0, 0xB0, 0xA8, 0xB8):
            self.origen[d] = self.origen[self._ult] if self._ult is not None else None
        else:
            self.origen[d] = None

    def pon_banco(self, ventana, banco):
        pass

    def banco_de(self, a):
        return None

    def pon_a8(self, v):
        self.a8 = v
        quiere0 = (v & 3) == SLOT_RAM
        if quiere0 != self.ram_en_0:
            if quiere0:
                self.bios0 = bytes(self.mem[0:0x4000])
                self.mem[0:0x4000] = self.ram0
            else:
                self.ram0[:] = self.mem[0:0x4000]
                self.mem[0:0x4000] = self.bios0
            self.ram_en_0 = quiere0

    def enaslt(self, slot, pagina):
        pass

    # ------------------------------------------------------------ el DOS
    def bdos(self):
        c = self.c
        if c == 0x1A:
            self.dta = (self.d << 8) | self.e
        elif c == 0x2F:
            sec = (self.d << 8) | self.e
            n = self.h
            self.lecturas.append(("bdos", self.cuadro, sec, n, self.dta, self._llamado_desde()))
            for k in range(n * SECTOR):
                a = (self.dta + k) & 0xFFFF
                if a < 0x4000 and not self.ram_en_0:
                    continue
                self.mem[a] = self.dsk[sec * SECTOR + k]
                self.origen[a] = sec * SECTOR + k
            self.a = 0
        else:
            self.otros_bdos.append((self.cuadro, c, self._llamado_desde()))
            raise RuntimeError("BDOS 0x%02X sin hacer (llamado desde %04X)" % (c, self._llamado_desde()))

    def _llamado_desde(self):
        sp = self.sp
        return self.mem[sp] | (self.mem[(sp + 1) & 0xFFFF] << 8)

    def dos(self, pc):
        if pc == 0x0005:
            self.bdos()
        elif pc == 0x000C:                       # RDSLT: A el slot, HL la direccion -> A
            hl = (self.h << 8) | self.l
            self.a = self.bios0[hl] if (hl < 0x4000 and (self.a & 3) == 0) else self.mem[hl]
            self.iff = False
        elif pc == 0x0014:                       # WRSLT
            hl = (self.h << 8) | self.l
            if hl >= 0x4000:
                self.mem[hl] = self.e
            self.iff = False
        elif pc == 0x001C:                       # CALSLT: la BIOS en Python, la rutina en IX
            ix = self.ix
            self.bios(ix)
        elif pc == 0x0024:                       # ENASLT: todo es RAM
            self.iff = False
        self.pc = self._pop()

    parada = None
    parado = False

    def paso(self):
        if self.parada is not None and self.pc == self.parada:
            self.parado = True
            return
        if self.ram_en_0 and self.pc in ENTRADAS_DOS:
            self.dos(self.pc)
            return
        if self.pc == 0xF37D:
            self.bdos()
            self.pc = self._pop()
            return
        o = self.origen[self.pc]
        if o is not None:
            self.codigo_disco.add(o)
        super().paso()

    def llama_con_interrupciones(self, pc, tope=3000, **regs):
        """Llama a una rutina del programa dejando correr las interrupciones (los fundidos y las esperas cuentan
        cuadros en ellas) hasta que vuelve: la vuelta es una direccion centinela (0xF0F0, en la zona del sistema,
        donde no hay codigo). Devuelve los cuadros que tardo."""
        CENT = 0xF0F0
        for k, v in regs.items():
            setattr(self, k, v)
        self._push(CENT)
        self.pc = pc
        self.iff = True
        self.parada = CENT
        self.parado = False
        n = 0
        while not self.parado and n < tope:
            self.cuadros(1)
            n += 1
        self.parada, self.parado = None, False
        return n

    def foto8(self):
        """La pantalla de SCREEN 8 (G7): 256 x 212, un byte por punto (GGGRRRBB), la pagina de R#2."""
        from PIL import Image
        v = self.vdp
        im = Image.new("RGB", (256, 212))
        if not v.r[1] & 0x40:
            return im
        base = ((v.r[2] >> 5) & 1) * 0x10000
        px = im.load()
        az = (0, 2, 4, 7)
        for y in range(212):
            fila = base + ((y + v.r[23]) & 0xFF) * 256
            for x in range(256):
                b = v.vram[fila + x]
                px[x, y] = (((b >> 2) & 7) * 255 // 7, ((b >> 5) & 7) * 255 // 7, az[b & 3] * 255 // 7)
        return im

    def arranca(self):
        """Como el MSX con disco: el sector 0 en 0xC000 y `call 0xC01E` con Cy = 1."""
        self.mem[0xC000:0xC200] = self.dsk[:SECTOR]
        for i in range(SECTOR):
            self.origen[0xC000 + i] = i
        self.sp = 0xF000
        self._push(0x0000)
        self.f |= 1
        self.iff = False
        self.pc = 0xC01E


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "lecturas":
        d = Disco()
        d.arranca()
        try:
            for _ in range(int(sys.argv[2]) // 60):
                d.cuadros(60)
                print(d.cuadro, "pc %04X" % d.pc, "a8 %02X" % d.a8, len(d.lecturas), "lecturas")
        finally:
            for l in d.lecturas:
                print("  %s cuadro %d sector %d x%d -> %04X (desde %04X)" % l)
    else:
        sys.exit(__doc__)
