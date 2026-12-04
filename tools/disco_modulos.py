"""Los modulos de CODIGO del disquete (v2): de que sectores salen, donde se ejecutan y quien los carga. Medido
ejecutando el disco (tools/disco_run.py: cada lectura con su destino; origen[] de cada byte de la RAM).

El disco va por BLOQUES de 4 KB (8 sectores): el bloque n son los sectores 8n a 8n+7, y la lectura (cargador:09C?,
prog:B64D) siempre lee un bloque entero.

nombre: (primer sector, sectores, org, quien lo carga y que es)
"""
SECTOR = 512

MODULOS = {
    "arranque": (0, 1, 0xC000,
                 "el sector 0: el MSX lo lee en 0xC000 y llama a 0xC01E (la segunda vez, con el DOS puesto); lee el "
                 "bloque 1 en 0x0100 y salta alli"),
    "cargador": (8, 8, 0x0100,
                 "el bloque 1 en 0x0100: pone la maquina, comprueba el disquete (sector 41) y carga el programa"),
    "prog": (440, 48, 0x6000,
             "los bloques 55-60 en 0x6000-0xBFFF: el programa en C (el del cartucho, en otras direcciones)"),
    "musica": (1312, 16, 0x4000,
               "los bloques 164-165 en 0x4000-0x5FFF: el motor de musica (el de la pagina 3 del cartucho)"),
}
