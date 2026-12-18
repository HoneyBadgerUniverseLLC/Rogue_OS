# Rogue/OS User Guide (project preview)

Rogue/OS is a planned independent environment for the PICO-56 and
HBC-56 architecture. The idea is to explore native 65C02 computing,
retro graphics, sound and small interactive applications, rather than
make a modern desktop operating system.

## What can I use today?

The repository is currently the roadmap and license. There is no
buildable kernel, boot image, command prompt, emulator download or
installable Rogue/OS release here. Do not copy a Gizmo or Neo binary
to this machine; they have different hardware services and memory maps.

If you own a PICO-56, continue using its existing documented firmware.
Read the [upstream project](https://github.com/visrealm/pico-56)
to understand its hardware and preserve any original firmware and
documents. You can examine the [technical plan](TECHNICAL_GUIDE.md)
and contribute observations from an unmodified machine. No flashing,
erasing or disassembly is necessary to read this guide.

## What the system is intended to do

When the corresponding milestones are implemented and checked, the
intended experience is a small console, keyboard input, launching
programs, experimenting with graphics and sound, a text editor,
calculator, games and eventually ports of TesseraGrid and other
suitable applications. File persistence and exact launch commands
depend on verified storage and firmware architecture. These are plans,
not instructions for a working product.

## How to participate

Record the exact board and revision, known working startup behavior,
display/keyboard or controller and upstream documentation. Avoid
posting private serial numbers or backups. Follow the [roadmap](ROADMAP.md)
for progress. A first hands-on guide will describe verified boot,
restore, help, a safe session and application controls once a native
artifact is available. Until then, keep using the original software.

[Technical guide and bring-up plan](TECHNICAL_GUIDE.md).
