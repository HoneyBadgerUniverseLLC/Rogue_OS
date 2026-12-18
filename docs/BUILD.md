# Building and source provenance

The 0.1.0 release publishes the exact physically qualified I4 UF2;
the I4 marker in its banner and carrier metadata is intentionally retained.
No binary was rebuilt merely to remove the development marker.

## ROM and application

Install 64tass, a C99 compiler, make, Python 3 and the pinned test dependency:

    python3 -m venv .venv
    .venv/bin/pip install -r requirements-dev.txt
    make test PYTHON=.venv/bin/python

Outputs: build/ROGUE.O (32 KiB ROM), build/TESS.RAP (native package).
To repeat the carrier CPU/video test with the supplied carrier source:

    C=../pico-56/submodules/vrEmu6502/src
    V=../pico-56/submodules/vrEmuTms9918/src
    cc -O2 -I"$C" -I"$V" tests/carrier_boot.c "$C/vrEmu6502.c" "$V/vrEmuTms9918.c" -o build/carrier-boot-test
    build/carrier-boot-test build/ROGUE.O "ROGUE/OS 0.1.0 I4"

## Firmware

The corresponding-source archive includes the exact modified carrier,
Rogue source, and Pico SDK source with nested dependencies. Extract it
into a dedicated directory. Use CMake, ARM GNU Toolchain 14.3.Rel1 and
a compatible picotool/build environment. From the extracted directory:

    cmake -S pico-56 -B carrier-build -DPICO_BOARD=pico2_w -DCMAKE_BUILD_TYPE=Release -DPICO_SDK_PATH="$PWD/pico-sdk" -DPICO_SDK_FETCH_FROM_GIT=OFF
    cmake --build carrier-build --target pico2_w-56-v0-6a -j 4

Output: carrier-build/src/pico2_w-56-v0-6a.uf2. Toolchain paths can be
supplied via PICO_TOOLCHAIN_PATH. Build metadata and timestamps may
differ from the released artifact. The published SHA256 is the tested image.

To regenerate carrier modifications from a clean checkout (rather than
use the patched source archive), build Rogue first, check out
Pico-56 at the pinned commit with recursive submodules, and run
`python3 tools/prepare_carrier.py /path/to/pico-56/src` on a disposable
copy. Never run the script against a working firmware checkout.

## Upstream versions and notices

* [Pico-56](https://github.com/visrealm/pico-56) d58eeecd01f63d80b489bb696430ac2cefd0bf09 — MIT.
* emu2149 a72c1cbae033fd11bc0d9696012a4e007789d048 — MIT.
* SD library 902aae35d89ba42a7a7fb304a2886a5e20b70046 — Apache 2.0; includes FatFS and other components with their notices.
* vrEmu6502 6bc80ad3d3674c159f1820d4125c0d421ed6b4af — MIT.
* vrEmu6522 b40d928ff4c627b8d7f8d2edca38c6102cafdcd6 — MIT.
* vrEmuTms9918 dc40960954395e5f9cf47d1a2b0ce3da8482e390 — MIT.
* [Pico SDK](https://github.com/raspberrypi/pico-sdk) 2.3.1, 079c6f39023649b154152db30f1d781e884879bc — upstream SDK license and third-party notices retained with their code.

Original Rogue/OS source is GPLv3; independent TesseraGrid source is MIT.
The carrier archive retains upstream copyright notices and component
licenses in situ. No upstream ROM is substituted for Rogue's original ROM;
src/rom.c contains the embedded assembled Rogue ROM. Carrier modifications:
boot directly into Rogue, read-only storage bridge and disabled legacy
write ports, conservative clock selection and power-up pause.
