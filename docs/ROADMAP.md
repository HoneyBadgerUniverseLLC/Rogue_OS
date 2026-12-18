# Rogue/OS roadmap

## 0.1.0 — released foundation

Completed: native boot/console, keyboard, scrolling, bounded diagnostics,
read-only SD root listing and idle hot-swap, native RAP1 app loading,
TesseraGrid, documented ABI, hardware qualification and recovery guidance.

## 0.2 — system services

Expand file access and memory ownership; investigate safe write support,
interrupts, input and sound APIs. Add negative tests and recovery checks.
Do not enable write operations without explicit data-integrity qualification.

## 0.3 — interactive environment

Menu-driven interface, editor, calculator, graphics and controller services.
Measure performance and maintain small-system constraints.

## 0.4 — SDK and applications

Assembly and C examples, app packaging, ABI conformance, BASIC/Forth
feasibility and additional portable applications.

## Later

Evaluate HB Link transports, additional hardware, SiDi FPGA compatibility.
Share portable logic with Gizmo/OS and Neo/OS, not undocumented bus assumptions.

Every release needs reproducible source, tests, artifact hashes, recovery
instructions and evidence for the physical hardware it claims to support.
