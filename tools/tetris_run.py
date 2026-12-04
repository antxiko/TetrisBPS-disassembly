#!/usr/bin/env python3
"""El cartucho ejecutado: tools/ejecuta.py (Z80, interrupcion por cuadro, la BIOS en Python, lo que se apunta) con
el mapper ASCII de 8 KB, el V9938 del MSX2 (tools/msx2run.py) y las ranuras que este juego cambia.

Las ranuras (puerto 0xA8, una pareja de bits por pagina del Z80): la 0 es la BIOS, la 1 el cartucho y la 3 la RAM
(EXPTBL a 0: ninguna expandida). Al empezar: 0xD4 (BIOS, cartucho, cartucho, RAM).
  - El arranque (arranque:403F) pone la RAM en la pagina 2 con ENASLT y ahi copia el programa.
  - prog:8901 escribe 0xA8 directamente para poner la RAM en la pagina 0 (prog:88EB) y devolver la BIOS
    (prog:88F6): en esa RAM vive el motor de musica (la pagina 3 de la ROM, copiada a 0x1000 por prog:81B9).
    Con la RAM en la pagina 0, lo que corre alli es codigo del Z80, no la BIOS en Python.
El mapper: escribir n en 0x6000-0x67FF pone la pagina n de 8 KB en 0x4000; en 0x6800-0x6FFF, en 0x6000; en
0x7000-0x77FF y 0x7800-0x7FFF, en 0x8000 y 0xA000 (tapadas por la RAM en cuanto arranca).

Uso:  tetris_run.py cobertura N [salida.json]   corre N cuadros sin tocar nada y apunta cada pc ejecutado
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from ejecuta import Partida  # noqa: E402
from ciclos import ciclos  # noqa: E402

SLOT_RAM = 3
SLOT_CART = 1


class Tetris(Partida):
    def __init__(self, rom=None):
        if rom is None:
            # TETRIS_ROM: otra ROM (la del cartucho con algo cambiado, para cotejar una variante)
            rom = open(os.environ.get("TETRIS_ROM", os.path.join(RAIZ, "tetris.rom")), "rb").read()
        super().__init__(rom, msx2=True)
        for v, b in ((0x4000, 0), (0x6000, 1), (0x8000, 2), (0xA000, 3)):
            self.pon_banco(v, b)
        self.slot_ram = SLOT_RAM
        self.a8 = 0xD4
        self.ram0 = bytearray(0x4000)
        self.bios0 = None              # la pagina 0 de la BIOS mientras la tapa la RAM
        self.ram_en_0 = False
        self.mem[0xF341] = SLOT_RAM    # RAMAD0-RAMAD3: la RAM de cada pagina
        self.mem[0xF342] = SLOT_RAM
        self.mem[0xF343] = SLOT_RAM
        self.mem[0xF344] = SLOT_RAM
        maq = self.maq
        lee0, escribe0 = maq.lee, maq.escribe

        def lee(p):
            if p & 0xFF == 0xA8:
                return self.a8
            return lee0(p)

        def escribe(p, v):
            if p & 0xFF == 0xA8:
                self.pon_a8(v & 0xFF)
                return
            escribe0(p, v)
        maq.lee, maq.escribe = lee, escribe

    # ------------------------------------------------------------ ranuras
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
        self.enaslt(SLOT_RAM if ((v >> 4) & 3) == SLOT_RAM else SLOT_CART, 2)

    def enaslt(self, slot, pagina):
        super().enaslt(slot, pagina)
        if pagina == 2 and slot is not None:
            self.a8 = (self.a8 & ~0x30) | ((slot & 3) << 4)

    def _escribir(self, d, v):
        d &= 0xFFFF
        v &= 0xFF
        if d < 0x4000:
            if self.ram_en_0:
                self.mem[d] = v
            return
        if 0x6000 <= d < 0x8000:
            self.pon_banco(0x4000 + ((d - 0x6000) >> 11) * 0x2000, v)
            return
        if self.ram_en_8000 and 0x8000 <= d < 0xC000:
            self.mem[d] = v
            return
        if 0x4000 <= d < 0xC000:
            return
        self.mem[d] = v

    def paso(self):
        if self.ram_en_0 and self.pc < 0x4000 and self.pc not in (0x0039, 0x003A):
            pc = self.pc
            if self.apunta:
                k = ("r0", pc)
                if k not in self.ejecutado:
                    self.ejecutado.add(k)
                self._prev = k
            self._op = pc
            if self.ciclos_reales:
                bc = self.bc
                self._una()
                self._cuenta(ciclos(self.mem, pc, self.pc, bc, self.bc))
            else:
                self._una()
            self._op = -1
            self.ins += 1
            return
        super().paso()

    def interrupcion(self):
        """Con la RAM en la pagina 0, el Z80 (IM 1) salta a 0x0038 de la RAM, donde el juego pone `jp 8324`
        (prog:8258 y prog:83A5): su propia interrupcion, que acaba en `ei / reti`. Si no, la de la BIOS."""
        if self.ram_en_0:
            self._push(self.pc)
            self.iff = False
            self.pc = 0x0038
            return
        super().interrupcion()

    def arranca(self):
        self.arranca_cartucho(0x4010)

    def foto7(self):
        """La pantalla de SCREEN 7 como la saca el V9938: 512 x 212, la pagina de R#2 (bit 5), el desplazamiento
        vertical de R#23 y la paleta del VDP. Sin sprites: el juego los tiene apagados (R#8 = 0x2A, prog:82BA).
        Con la pantalla apagada (R#1 bit 6 a 0), negra."""
        from PIL import Image
        v = self.vdp
        im = Image.new("RGB", (512, 212))
        if not v.r[1] & 0x40:
            return im
        pal = [v.rgb(c) for c in range(16)]
        base = ((v.r[2] >> 5) & 1) * 0x10000
        px = im.load()
        for y in range(212):
            fila = base + ((y + v.r[23]) & 0xFF) * 256
            for xb in range(256):
                b = v.vram[fila + xb]
                px[2 * xb, y] = pal[b >> 4]
                px[2 * xb + 1, y] = pal[b & 15]
        return im

    def rutina(self, pc, **regs):
        """Llama a una rutina del programa y vuelve donde estaba el juego (PC, SP e interrupciones)."""
        guarda = (self.pc, self.sp, self.iff)
        self.iff = False
        self.llama(pc, **regs)
        self.pc, self.sp, self.iff = guarda


def cobertura(n, salida=None):
    import time
    t0 = time.time()
    g = Tetris()
    g.arranca()
    g.cuadros(n)
    print("%.0f s; cuadros %d, pc %04X, a8 %02X" % (time.time() - t0, g.cuadro, g.pc, g.a8))
    ej = sorted({k for k in g.ejecutado}, key=lambda k: (str(k[0]), k[1]))
    print("instrucciones distintas: %d" % len(ej))
    if salida:
        json.dump(dict(ejecutado=[[str(b), pc] for b, pc in ej]), open(salida, "w"))
    return g


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "cobertura":
        cobertura(int(sys.argv[2]), sys.argv[3] if len(sys.argv) > 3 else None)
    else:
        sys.exit(__doc__)
