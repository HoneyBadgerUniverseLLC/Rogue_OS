ASM ?= 64tass
PYTHON ?= python3
.PHONY: all test clean
all: build/ROGUE.O
build/glyphs.bin build/scancodes.bin: tools/gen_tables.py
	$(PYTHON) tools/gen_tables.py
build/ROGUE.O: kernel/boot.asm build/glyphs.bin build/scancodes.bin
	$(ASM) -c -a -b -o $@ -l build/rogue.labels $<
test: all
	$(PYTHON) tests/test_rom.py
clean:
	rm -rf build
