# Rogue/OS

An independent 65C02 operating system for the PICO-56, from Honey Badger Universe LLC.

This is a hobby project in the same family as Gizmo OS and Neo/OS. Rogue/OS targets the PICO-56's emulated HBC-56 architecture, rather than assuming its hardware interfaces match those of other 6502 computers.

## Direction

- Native 65C02 kernel, shell, program loader and application ABI.
- Platform-specific video, keyboard, gamepad, sound and memory services.
- Lightweight graphical environment, utilities and games.
- Assembly and C SDK; evaluate BASIC and Forth.
- TesseraGrid and suitable Iago Academy applications.
- Evaluate storage, HB Link and future SiDi FPGA compatibility against actual hardware capabilities.

## Status

Initial planning. No Rogue/OS firmware or ROM has been built or tested. Before hardware changes, identify the exact device, preserve its original firmware and document the recovery procedure. Do not flash automatically or commit private firmware backups.

See [development roadmap](docs/ROADMAP.md).

## Related projects

- [PICO-56 upstream project](https://github.com/visrealm/pico-56)
- [Neo/OS](https://github.com/James-HoneyBadger/Neo_OS)
- [Gizmo OS](https://github.com/James-HoneyBadger/GizmoOS)
- [HB SiDi FPGA](https://github.com/James-HoneyBadger/HB_Sidi_FPGA)

Rogue/OS is independent of the upstream hardware project. Preserve upstream licenses and attribution. Original code licensing will be established before distribution.
