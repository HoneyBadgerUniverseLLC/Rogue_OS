ASM ?= 64tass
PYTHON ?= python3
CC ?= cc
.PHONY: all test clean
all: build/ROGUE.O build/TESS.RAP
build/glyphs.bin build/scancodes.bin: tools/gen_tables.py
	$(PYTHON) tools/gen_tables.py
build/tessera.bin: apps/tessera.asm
	mkdir -p build
	$(ASM) -c -a -b -o $@ -l build/tessera.labels $<
build/TESS.RAP: build/tessera.bin tools/package_app.py
	$(PYTHON) tools/package_app.py $< $@
build/ROGUE.O: kernel/boot.asm build/glyphs.bin build/scancodes.bin build/tessera.bin
	$(ASM) -c -a -b -o $@ -l build/rogue.labels $<
build/storage-test: carrier/ro_storage.c carrier/ro_storage.h tests/storage_test.c
	mkdir -p build
	$(CC) -std=c99 -Wall -Wextra -Werror -Icarrier carrier/ro_storage.c tests/storage_test.c -o $@
build/fat-adapter-test: carrier/fat_adapter.h carrier/ro_storage.c carrier/ro_storage.h tests/fat_adapter_test.c tests/fat_stub/sdcard.h
	mkdir -p build
	$(CC) -std=c99 -Wall -Wextra -Werror -Itests/fat_stub -Icarrier tests/fat_adapter_test.c carrier/ro_storage.c -o $@
test: all build/storage-test build/fat-adapter-test
	build/storage-test
	build/fat-adapter-test
	$(PYTHON) tests/test_rom.py
clean:
	rm -rf build
