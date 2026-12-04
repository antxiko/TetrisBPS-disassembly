#!/usr/bin/env python3
"""La cobertura del disquete: que bytes del disco se ejecutan (tools/disco_run.py, codigo_disco), en varias pasadas
que se corren por separado y se juntan:

  arranque   el arranque, la presentacion y la demostracion: 6000 cuadros sin tocar nada
  partida    espacio en la presentacion, eleccion y una partida con teclas (izquierda, derecha, giro, abajo)
  sonido     el espacio pulsado desde el arranque: la prueba de sonido; cambia de cancion con los cursores
  rondas     una partida empezada y luego final_ronda (prog:6391) llamada con cada ronda 0-5, con una tecla
             pulsada al final para que siga
  junta      junta las pasadas en work/cob_disco.json

Uso: disco_cobertura.py <pasada> | junta
"""
import json
import os
import random
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from disco_run import Disco  # noqa: E402

WORK = os.path.join(RAIZ, "work", "disco")
FINAL_RONDA = 0x6391


def pulsa(d, fila, bit, cuadros=4):
    d.maq.teclado[fila] &= ~(1 << bit) & 0xFF
    d.cuadros(cuadros)
    d.maq.teclado[fila] |= 1 << bit


def guarda(d, nombre):
    json.dump(dict(codigo=sorted(d.codigo_disco), lecturas=d.lecturas),
              open(os.path.join(WORK, "cob_%s.json" % nombre), "w"))
    print(nombre, "bytes de codigo del disco:", len(d.codigo_disco), "lecturas:", len(d.lecturas))


def partida(d, cuadros):
    rnd = random.Random(1)
    hechos = 0
    while hechos < cuadros:
        bit = rnd.choice((4, 7, 5, 6, 0))          # izquierda, derecha, arriba, abajo, espacio
        pulsa(d, 8, bit, 3)
        d.cuadros(9)
        hechos += 12


def main(argv):
    os.makedirs(WORK, exist_ok=True)
    p = argv[1]
    if p == "junta":
        cod, lec = set(), []
        for f in sorted(os.listdir(WORK)):
            if f.startswith("cob_") and f.endswith(".json"):
                j = json.load(open(os.path.join(WORK, f)))
                cod |= set(j["codigo"])
                lec += j["lecturas"]
        json.dump(dict(codigo=sorted(cod), lecturas=lec), open(os.path.join(RAIZ, "work", "cob_disco.json"), "w"))
        print("en total:", len(cod), "bytes de codigo del disco")
        return
    d = Disco()
    d.arranca()
    if p == "arranque":
        d.cuadros(6000)
    elif p == "partida":
        d.cuadros(500)
        pulsa(d, 8, 0)
        d.cuadros(200)
        pulsa(d, 8, 7)                              # en la eleccion: otra fase
        d.cuadros(30)
        pulsa(d, 8, 0)
        d.cuadros(300)
        partida(d, 6000)
    elif p == "sonido":
        d.maq.teclado[8] &= 0xFE
        d.cuadros(200)
        d.maq.teclado[8] |= 1
        for _ in range(12):
            d.cuadros(120)
            pulsa(d, 8, 7)
        d.cuadros(200)
        pulsa(d, 8, 0)
        d.cuadros(300)
    elif p == "rondas":
        d.cuadros(500)
        pulsa(d, 8, 0)
        d.cuadros(500)
        for r in range(6):
            d.maq.teclado[8] &= 0xFE                # una tecla pulsada: que no se quede esperando
            n = d.llama_con_interrupciones(FINAL_RONDA, tope=1500, h=0, l=r)
            d.maq.teclado[8] |= 1
            print("ronda", r, "cuadros", n)
    else:
        sys.exit(__doc__)
    guarda(d, p)


if __name__ == "__main__":
    main(sys.argv)
