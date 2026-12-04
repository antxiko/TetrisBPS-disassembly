# Tetris (BPS / Bullet-Proof Software, 1988, MSX2) - desensamblado del cartucho
#
# El orden de las cosas: trazar el flujo (tools/trazar.py) -> generar el listado de cada modulo con sus notas
# (tools/mkasm.py) -> comprobar que cada modulo reensambla a sus bytes y que todos juntos dan la ROM byte a byte.
#
# Es un MegaROM de 128 KB con mapper ASCII de 8 KB: 16 paginas. Los modulos (tools/cartucho.py): el arranque
# (ROM 0x0000-0x00FF, en 0x4000), el programa que el arranque copia a la RAM (ROM 0x0100-0x5FFF, en 0x8000), el
# motor de musica que el programa copia a la RAM de la pagina 0 (pagina 3, en 0x1000) y las paginas de datos 4-15.
#
# La ROM no se distribuye. Hace falta en la raiz como tetris.rom, y `make comprueba` verifica el sha256.

ROM      = tetris.rom
SHA      = 9b450715a901ffb1e4d50087e08bc0b824a4a34621285188fdd03c32f573eced
SRC      = src
WORK     = work
TITULO   = TETRIS - BPS (1988) - MSX2 - MegaROM de 128 KB (ASCII 8 KB)
MODULOS  = $(shell python3 tools/trazar.py nombres)

all: listado verify sanity test

$(ROM):
	@echo "=================================================================="
	@echo " Falta $(ROM), y este repositorio NO lo distribuye."
	@echo ""
	@echo " Es Tetris (BPS, 1988) para MSX2, 131072 bytes exactos."
	@echo " Ponlo aqui con ese nombre. Para comprobar que es el mismo:"
	@echo "     sha256sum $(ROM)"
	@echo "     $(SHA)"
	@echo "=================================================================="
	@false

comprueba: $(ROM)
	@echo "$(SHA)  $(ROM)" | sha256sum -c -

trace: comprueba
	python3 tools/trazar.py

listado: trace
	@for m in $(MODULOS); do \
	  touch $(SRC)/$$m.notes; \
	  python3 tools/mkasm.py $(WORK)/$$m.bin `python3 tools/trazar.py org $$m` \
	        $(WORK)/$$m.trace.json $(SRC)/$$m.notes $(WORK)/msx.sym $(SRC)/tetris_$$m.asm \
	        "$(TITULO) - $$m" > /dev/null || exit 1; \
	done

# La prueba que decide si el desensamblado es fiable: cada modulo reensambla a sus bytes, y todos juntos (en el
# orden de la ROM) dan la ROM entera.
verify: comprueba
	@for m in $(MODULOS); do \
	  sh tools/verify_build.sh $(SRC)/tetris_$$m.asm $(WORK)/$$m.bin \
	     `python3 tools/trazar.py org $$m` $(WORK)/$$m.out.bin > $(WORK)/$$m.verify.txt || \
	     { cat $(WORK)/$$m.verify.txt; exit 1; }; \
	done
	@python3 tools/trazar.py monta $(WORK)/reensamblada.rom
	@echo "$(SHA)  $(WORK)/reensamblada.rom" | sha256sum -c -

# Lo que el reensamblado NO puede cazar: que algun byte se quede sin explicar.
sanity: comprueba
	@echo "== ni un byte sin explicar =="
	@python3 tools/presupuesto.py | tail -1

densidad:
	@for m in $(MODULOS); do \
	  echo "-- $$m"; python3 tools/densidad.py $(SRC)/tetris_$$m.asm | tail -2; \
	done

test:
	@python3 -m unittest discover -s tests -v

# ---------------------------------------------------------------------------
# La web: las paginas en markdown las escribe tools/paginas_web.py desde lo medido; GitHub Pages las convierte con
# Jekyll (tools/jekyll.py escribe su configuracion y plantillas); la portada la monta make_web.py. Necesitan PIL y
# lameenc: el python de Programs.
# ---------------------------------------------------------------------------
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	$(PYIMG) tools/disco_imagenes.py
	$(PYIMG) tools/paginas_web.py ficheros
	$(PYIMG) tools/paginas_web.py paginas
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

clean:
	rm -f $(WORK)/*.trace.json $(WORK)/*.blocks $(WORK)/*.out.bin $(WORK)/reensamblada.rom

# ---------------------------------------------------------------------------
# EL DISQUETE (v2): tetris_v2.dsk en la raiz (tampoco se distribuye). Los modulos de codigo (tools/disco_modulos.py)
# se trazan desde lo que se ejecuta (work/cob_disco.json, tools/disco_cobertura.py) y las rutinas del cartucho
# emparejadas (tools/disco_rom.py); sus notas, lo pasado del cartucho (tools/notas_disco.py) mas lo propio
# (src/disco/<m>.mano), juntadas por tools/compone_disco.py. disco-verify rehace el .dsk entero byte a byte.
# ---------------------------------------------------------------------------
DSK      = tetris_v2.dsk
MODULOS_DISCO = $(shell python3 tools/disco.py nombres)

disco-trace:
	python3 tools/disco_rom.py
	python3 tools/disco.py trazar

disco-notas:
	python3 tools/notas_disco.py
	python3 tools/compone_disco.py
	python3 tools/anota_disco.py
	python3 tools/compone_disco.py

disco-listado: disco-trace disco-notas
	@mkdir -p src/disco
	@for m in $(MODULOS_DISCO); do 	  python3 tools/mkasm.py $(WORK)/disco/$$m.bin `python3 tools/disco.py org $$m` 	        $(WORK)/disco/$$m.trace.json src/disco/$$m.notes $(WORK)/msx.sym src/disco/tetris_$$m.asm 	        "TETRIS - BPS (1988) - disquete v2 - $$m" > /dev/null || exit 1; 	done

disco-sanity:
	@python3 tools/disco_mapa.py | tail -1
	@for m in $(MODULOS_DISCO); do n=`grep -c 'DATOS sin identificar' src/disco/tetris_$$m.asm`; echo "$$m: $$n tramos sin identificar"; done

disco-verify:
	@for m in $(MODULOS_DISCO); do 	  sh tools/verify_build.sh src/disco/tetris_$$m.asm $(WORK)/disco/$$m.bin 	     `python3 tools/disco.py org $$m` $(WORK)/disco/$$m.out.bin > $(WORK)/disco/$$m.verify.txt || 	     { cat $(WORK)/disco/$$m.verify.txt; exit 1; }; 	done
	@python3 tools/disco.py monta $(WORK)/disco/rehecho.dsk
	@cmp $(WORK)/disco/rehecho.dsk $(DSK) && echo "disco rehecho byte a byte: OK"

.PHONY: all comprueba trace listado verify sanity densidad test clean web disco-trace disco-notas disco-listado disco-verify disco-sanity
