# Interactive prototype 0.1.0 I1

> Historical milestone notes. For released 0.1.0 see [user guide](USER_GUIDE.md) and [qualification](QUALIFICATION.md).

Original 32 KiB 65C02 ROM for the PICO-56/HBC-56 emulated bus. This is
not Pico firmware or UF2. Host verification uses assembled instructions
in py65 with a minimal TMS9918 and PS/2 register model; actual video and
keyboard compatibility require a physical test. The earlier owner photo
shows a different 0.1.0 startup banner; its exact source and hash are
not established here.

Build: install 64tass, install requirements-dev.txt, `make test`.
Artifact: `build/ROGUE.O`. The `*.o` suffix is required by the ROM menu in
the upstream PICO-56 source at d58eeecd01f63d80b489bb696430ac2cefd0bf09
(`src/boot-menu/boot-menu.c`); verify installed firmware supports that menu.
Use a dedicated SD card and normal ROM selection only, not BOOTSEL or UF2.
Do not overwrite any working ROM. No flash write or storage access is
implemented in this ROM.

Expected display: white `ROGUE/OS 0.1.0 I1` on blue with `R>` below.
Type `HELP`, `VER`, `CLS`, each followed by Enter. Backspace corrects a
character, unsupported scancodes are ignored, commands use uppercase,
and input is bounded to 30 characters. The screen clears on reaching the
last row; true scrolling, interrupts and broader device support are not
qualified. Physical tests pending.

Source-derived mapping: upstream `src/config.h` and `src/bus.c` at the
pinned commit above define RAM $0000–$7EFF, ROM $8000–$FFFF, TMS9918
VRAM/control $7F10/$7F11 and PS/2 raw data/status $7F80/$7F81 (ready bit 2).
No upstream code, images, or ROMs are included. The glyph patterns and
kernel are original. The installed board firmware may differ.
