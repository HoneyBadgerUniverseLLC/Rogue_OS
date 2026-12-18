# Rogue/OS 0.1.0 — User guide

Rogue/OS is a compact console for hobbyists, tinkerers and curious minds.
It runs original 65C02 programs on a PICO-56 with a Pico 2 W carrier.

## Start here

Download the verified `ROGUE-0.1.0-PICO2W.uf2` from the release. **Use only
on the PICO-56 with a Pico 2 W**; other boards are not qualified. Before
flashing, identify your board and preserve its original firmware using
the upstream project's documented tools. Do not erase or flash other
connected devices. Connect a compatible monitor and PS/2 keyboard.

With Rogue powered off, hold BOOTSEL while connecting USB, then release.
Copy the UF2 to the Pico's BOOTSEL drive (or use picotool with verified
device identity). On completion it restarts; expect a blue screen with
white `ROGUE/OS 0.1.0 I4` and `R>`. If it does not boot, disconnect power
for five seconds and reconnect normally; if still unsuccessful restore
your known-good firmware using BOOTSEL. See [upstream PICO-56](https://github.com/visrealm/pico-56).
Never use the raw ROM as a UF2.

## Console commands

Enter commands in uppercase and press Enter. Backspace corrects typing.
The input line is limited to 30 characters. The console scrolls when full.

| Command | Purpose |
|---|---|
| HELP | List commands |
| VER | Show the version |
| CLS | Clear the display |
| SYS | Show the system |
| MEM | Show memory map |
| MEMTEST | Test and restore the reserved 256-byte scratch page |
| ECHO HELLO | Print text |
| DIR | List files in the SD root |
| RUN TESS.RAP | Load and execute an app |
| TESSERA | Start built-in TesseraGrid |

## SD cards and apps

Use a compatible FAT32 SD card. Copy `TESS.RAP` from the release to the
root on a computer and safely eject it before inserting it in Rogue.
Type DIR, then RUN TESS.RAP. SD access is deliberately read-only.
The console supports root-only short 8.3 uppercase names. Remove or
replace a card only at the idle prompt, never while DIR or RUN is busy.
A subsequent DIR reinitializes the card without needing a reboot.

Messages: FILE NOT FOUND means the filename is missing; INVALID FILENAME
means the name is invalid; NO SD CARD means the medium is unavailable;
INVALID FILESYSTEM means no recognized FAT volume; STORAGE ERROR means
an I/O failure; INVALID APP means the package did not pass validation.
Do not format a card just to diagnose an error.

## TesseraGrid

Use TESSERA, or RUN TESS.RAP from SD. The 16×12 Conway B3/S23 grid uses
fixed dead boundaries. Generation and population are hexadecimal.

| Key | Action |
|---|---|
| W/A/S/D | Move cursor |
| Space | Toggle cell |
| N | Advance generation |
| G | Load glider |
| C | Clear grid |
| Q | Return to shell |

The app state is volatile. Only load software you trust: native programs
are not sandboxed. See the [technical guide](TECHNICAL_GUIDE.md) for the ABI.
