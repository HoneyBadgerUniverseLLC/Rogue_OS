# Rogue/OS Technical Guide (design status)

This is a technical design and qualification map, not a reference for
implemented code. The repository has no kernel or firmware build yet.
The [user guide](USER_GUIDE.md) explains what a user can currently do;
the [roadmap](ROADMAP.md) defines engineering stages.

## Target and verified assumptions

The target is the PICO-56/HBC-56 65C02 architecture. The processor,
Pico role, actual revision, memory banking, address decoding, reset
and interrupt vectors, ROM loader and peripheral interfaces must be
checked against the [upstream hardware](https://github.com/visrealm/pico-56)
before defining the native ABI. Do not import Gizmo/Neo addresses,
linker scripts or firmware binaries as though they were compatible.
A later Pico 2 W upgrade must be independently identified; no build
target or wireless support is asserted by this repository.

## Proposed implementation sequence

| Boundary | Technical work | Evidence required |
| --- | --- | --- |
| Boot | Reproducible 65C02 toolchain, ROM mapping, reset entry | Host build and instruction-level boot transcript |
| Console | Input/output contract, bounded input, error reporting | Emulator and physical keyboard/display checks |
| Kernel | Bank-aware memory ownership, IRQ/NMI, app entry/return | Slot bounds, register/stack preservation, repeated launch |
| Video | TMS9918A-compatible path, clipping and frame update | Mode and timing checks on actual revision |
| Audio/input | Device-specific sound and controller services | Independent peripheral qualification |
| Storage | Identify actual device, discovery, read first, persistence policy | Read-only tests, missing-media behavior, recovery |
| SDK | Assembly/C calling convention, executable headers and validation | Reproducible build and ABI conformance |
| Apps | Portable TesseraGrid and other tools | Rule engine tests and native input/graphics tests |

Only define a concrete memory map, system-call numbers, registers
or application executable format after the physical and model evidence
exists. Retain the shared portable code and fixture approach where
applicable; isolate hardware drivers and keep source/license
provenance.

## Recovery and release gates

Establish the exact board/firmware identity and preserve the original
boot image, provenance and verified restoration route. Build on the
host, test an emulator before hardware, then use isolated,
owner-approved bring-up. Keep the test image hash and test logs
separate from releases. Do not write flash automatically or operate on
a guessed serial device. Confirm reset and bus timing before enabling
peripherals. A build pass cannot establish an electrical result.
Only document operational commands after implementation and test
evidence; track open issues as such.

The next deliverable should be a minimal reproducible native boot
and console session with a known recovery path, not a claim of a
completed desktop. Original project code is GPLv3; upstream
components retain their terms.
