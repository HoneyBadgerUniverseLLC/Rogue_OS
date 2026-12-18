# Rogue/OS 0.1.0 I2

> Historical milestone notes. For released 0.1.0 see [user guide](USER_GUIDE.md) and [qualification](QUALIFICATION.md).

Build on the physically confirmed I1 shell (boot, prompt, keyboard, HELP,
VER and CLS). I2 is a host-qualified candidate, not yet physically tested.

- HELP, VER, CLS remain available.
- SYS shows the source-derived PICO-56 emulated CPU and configured VDP/keyboard.
- MEM displays the source-derived RAM, I/O and ROM map and the reserved areas.
- MEMTEST saves the dedicated 256-byte scratch page at $0800–$08FF into
  reserved $0900–$09FF, writes/checks 00, FF, 55, AA and address-derived
  patterns, restores the scratch page and verifies restoration. A detected
  pattern or restore mismatch reports FAIL. It is not a full RAM test;
  a faulty backup page or unstable RAM can defeat restoration. Neither
  arbitrary application memory nor peripheral space is tested.
- ECHO TEXT prints the bounded ASCII input after ECHO.
- The 40x24 display scrolls up one line, retains the previous 23 rows and
  clears the bottom row. A 960-byte RAM shadow at $0400–$07BF is redrawn;
  timing/flicker and keyboard responsiveness during a scroll need hardware QA.

Host tests use the actual assembled 65C02 ROM, with a bounded modeled VDP
and keyboard. They verify I1 regressions, exact retained rows during 35
command submissions, memory map, system command, input limit, pattern
values, scratch restoration and injected failure. No media operations,
flash writes, storage service or real-time metrics exist in this ROM.
