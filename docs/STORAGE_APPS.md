# I3 development candidate: storage and native applications

The I2 shell commands remain available. I3 adds:

- DIR: list supported root-directory files on a FAT-formatted SD card.
- RUN TESS.RAP: load and execute a native 65C02 application package.
- TESSERA: run the built-in copy of TesseraGrid without an SD card.

Use a spare FAT32 card for hardware qualification; place TESS.RAP at its root.
Only uppercase 8.3 filenames are accepted by the shell (letters, digits,
hyphen and underscore where supported by the filename validator). Directory
listing is bounded by 64 entries and 640 bytes. Storage is read-only; no
format, write, rename, or deletion command is provided. No card and invalid
packages are reported instead of executing partial data.

TesseraGrid uses Conway B3/S23 on a 16-by-12 grid with fixed dead boundaries.
W/A/S/D move the cursor, Space toggles a cell, N advances one generation,
G loads a glider, C clears, and Q returns to the shell. Generation and
population are hexadecimal. State is volatile.

## Technical notes

I/O registers: 7F08 command (0 reset, 1 list, 2 open, 3 read, 4 close),
7F09 status (0 OK, 1 EOF, 2 I/O error, 3 invalid, 4 no media),
7F0A byte data, 7F0B filename argument.
RAP1 packages contain four ASCII magic bytes, little-endian payload length
(1 to 4096), little-endian CRC16-CCITT (initial FFFF), and exactly the payload.
The loader checks EOF and CRC before calling address 2000. Applications
return with RTS. Fixed entry points FF00 put character, FF03 newline,
FF06 clear screen, FF09 get key. TesseraGrid also uses RAM 3000 onward.
Native apps are trusted code, not sandboxed; CRC is not authentication.
Only run software you trust.

Original OS and carrier glue are GPLv3; independently authored TesseraGrid
source is MIT (apps/LICENSE-MIT). The combined ROM remains GPLv3.
The local carrier uses upstream Pico-56 components with their own licenses.
The carrier preparation tool patches a separate upstream copy, not the original.

## Qualification

Host C protocol checks and 65C02 ROM tests cover loading, malformed packages,
no-media behavior, shell regression and independent Life oracle comparisons.
Physical SD/card compatibility and on-device app controls remain outstanding
until recorded separately. Do not treat host results as a hardware pass.

### December 18, 2026 physical smoke test

Verified flash against the I3 UF2; immediate boot after flashing showed a
blue screen. After a complete power cycle the owner reported the command
prompt, then confirmed VER, DIR, TESSERA and TesseraGrid controls worked.
Whether DIR actually enumerated media is not yet recorded. External
RUN TESS.RAP and repeat cold boot remain outstanding. The exact upstream
vrEmu6502 and vrEmuTms9918 host implementations independently produced
the correct I2 and I3 banners and prompts (tests/carrier_boot.c). This
does not establish the cause of the transient physical boot issue.
