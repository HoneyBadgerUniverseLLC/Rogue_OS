# Rogue/OS 0.1.0 qualification — 2026-12-18

Release firmware is the unchanged, physically qualified I4 candidate
(code commit 59ee160, owner confirmation recorded at 9139cdf/f789509).

* 18/18 ROM instruction-level tests, C storage protocol tests and simulated
  FAT adapter reinitialization/error tests passed.
* Independent Game of Life oracle: 5 glider and 12 deterministic random
  generations matched. Both built-in and external app launch tested.
* Actual upstream vrEmu6502 and vrEmuTms9918 boot check produced title and R>.
* Pico SDK 2.3.1 release build, pico2_w target; exact tested ROM embedded in UF2.
* Physical owner confirmation: prior shell commands and scrolling; I3
  SD directory, built-in and external TesseraGrid; I4 immediate post-flash
  boot, directory listing, FILE NOT FOUND, SD app loading, NO SD CARD after
  removal, reinsertion without reboot. 3/3 cold boots and normal reset passed.
* Flash verification completed 100%; no initial-blue-screen recurrence
  during I4 qualification. Original cause remains unproven.

Firmware SHA256: 8ddb3b5e8f4710771038fd72f3f6c8a4cc8123a68cdf2a8dce422e2ca0088c61.
ROM SHA256: 546671ed04dd08bfe9f008fc0738174cc30f9d35c155f23ac00f1aedd1900509.
App SHA256: d721cd5981be4c475c6c4a19417f95bf38ab890d61ff0a531f682d0d65841b34.

Only this physical platform is qualified; no broader board compatibility
or writable filesystem claim. Physical checks are owner observations,
not automated laboratory instrumentation.
