# Rogue/OS roadmap

## 0.1: Bring-up

Identify board and firmware revision; confirm processor instruction set, memory banking, reset vectors, ROM loading mechanism, peripheral registers and timing from upstream documentation. Preserve and verify the original firmware before writing to hardware. Establish a reproducible 65C02 build and emulator test harness. Develop an original minimal kernel, then produce a compatible boot ROM and test it in an emulator before hardware qualification.

## 0.2: System services

Implement a native console, command shell, keyboard handling, bank-aware memory management, interrupt handling and application loading. Investigate supported storage and persistence; do not assume a filesystem device exists.

## 0.3: Interactive environment

Implement video services for the TMS9918A-compatible display architecture, sound services, gamepad input, a lightweight menu-driven interface, an editor, calculator and diagnostics. Measure memory and display performance.

## 0.4: SDK and applications

Document system calls, memory conventions and application formats. Provide assembly and C examples, packaging tools and BASIC/Forth feasibility studies. Port TesseraGrid and suitable Iago Academy components using portable application logic and Rogue-specific drivers.

## Later work

Evaluate HB Link transports, additional peripheral support and SiDi FPGA compatibility. Share portable source and conventions with Gizmo OS and Neo/OS, not undocumented hardware assumptions.

## Release gates

Reproducible build, automated tests, verified platform mappings, artifact hashes, private recovery backup, owner-approved hardware testing and a documented recovery path. No automatic flashing or release claims without evidence.
