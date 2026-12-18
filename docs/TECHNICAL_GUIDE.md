# Rogue/OS 0.1.0 — Technical guide

Rogue/OS runs an original 32 KiB 65C02 ROM in the PICO-56 carrier's
W65C02 emulation on RP2350. The carrier starts the embedded ROM directly.
The physical target is a PICO-56 with Pico 2 W; the raw ROM is not firmware.

## Address map

| Range | Purpose |
|---|---|
| 0000–7EFF | 32,512 bytes RAM |
| 0100–01FF | CPU stack |
| 0200 onward | Console input |
| 0400–07BF | 960-byte screen shadow |
| 0800–08FF | Diagnostic scratch |
| 0900–09FF | Scratch backup |
| 2000–2FFF | Native application slot |
| 3000 onward | TesseraGrid working RAM |
| 7F00–7FFF | Peripheral I/O |
| 8000–FFFF | ROM, reset vector at FFFC |

TMS9918 data/control: 7F10/7F11. PS/2 raw scan/status: 7F80/7F81,
ready bit 2. ROM boot initializes the video mode and font, clears the
display and polls keyboard input. Scroll redraws the RAM shadow.
MEMTEST checks five patterns and verifies restoration, not all RAM.

## Storage protocol

7F08 command (0 reset, 1 list, 2 open, 3 read, 4 close);
7F09 status (0 OK, 1 EOF, 2 I/O error, 3 invalid filename,
4 unavailable medium, 5 missing file, 6 invalid filesystem);
7F0A byte data, 7F0B filename argument. The carrier initializes media
for each list/open, reads files with bounded buffering and never provides
a write command. Legacy write ports are disabled. Root directory scan
is bounded at 64 entries and 640 output bytes. Card removal during I/O
is not supported.

## Native ABI 1

RAP1 header: ASCII RAP1, little-endian payload length (1–4096),
little-endian CRC16-CCITT (initial FFFF), then exactly that payload.
Load address 2000; entry JSR 2000; return RTS. CRC checks integrity,
not authenticity. No isolation or memory protection; apps must preserve
stack discipline and avoid kernel reserved memory.

| ROM entry | Operation |
|---|---|
| FF00 | Put ASCII character in A |
| FF03 | Newline |
| FF06 | Clear display |
| FF09 | Wait for key, return ASCII in A |

Screen routines preserve X/Y; application code otherwise owns its
registers and must not assume other undocumented state. Native
TesseraGrid source and package generator demonstrate the ABI.

## Limitations and qualification

The carrier uses the upstream VGA timing path with a conservative clock
limit and bounded PLL search. Physical tests showed no repeat of the
initial I3 blue screen, but the original cause was not established.
Storage hot-swapping was physically verified at idle. No general memory
allocator, multitasking, filesystem writes, networking or audio API.
See [build](BUILD.md), [qualification](QUALIFICATION.md) and
[storage design and history](STORAGE_APPS.md).
