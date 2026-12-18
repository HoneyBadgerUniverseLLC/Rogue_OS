# Rogue/OS 0.1.0

Rogue/OS is a small, original 65C02 operating environment for the
PICO-56 (HBC-56 architecture) with a Raspberry Pi Pico 2 W. It boots
directly to a keyboard-driven console, supports read-only SD storage
and native applications, and includes TesseraGrid.

**First release:** December 18, 2026. The qualified build identifies
itself as `ROGUE/OS 0.1.0 I4` on screen.

[Download the release](https://github.com/HoneyBadgerUniverseLLC/Rogue_OS/releases/tag/v0.1.0) ·
[User guide](docs/USER_GUIDE.md) · [Technical guide](docs/TECHNICAL_GUIDE.md) ·
[Build and source provenance](docs/BUILD.md) · [Roadmap](docs/ROADMAP.md)

## What works

- 40×24 text console, PS/2 keyboard, scrolling, help and system diagnostics.
- FAT32 SD root directory listing, read-only access, card replacement at idle.
- Native 65C02 RAP1 apps with bounded payload, length and CRC validation.
- TesseraGrid: interactive 16×12 Conway Game of Life, built in or loaded from SD.

Type `HELP` at the prompt; try `TESSERA` without an SD card or
`RUN TESS.RAP` with the release package at its root.

## Qualification and scope

18 ROM tests, C storage and FAT adapter tests, the carrier CPU/video emulator
boot check, successful Pico 2 W build and verified physical flash passed.
On the owner's PICO-56/Pico 2 W: immediate boot, three cold boots and a normal
reset, keyboard/console, SD directory, card removal and reinsertion, missing
filename handling and both TesseraGrid launch paths passed. See
[qualification evidence](docs/QUALIFICATION.md). Other board revisions are
not qualified. No writable filesystem, networking, desktop, sound services
or app sandbox in this release.

## License

Original Rogue/OS OS code is [GPLv3](LICENSE); independently authored
[TesseraGrid source](apps/LICENSE-MIT) is MIT. The combined ROM is GPLv3.
The Pico-56 carrier and dependencies retain their upstream licenses and
notices in the accompanying source archive. See [provenance](docs/BUILD.md).
