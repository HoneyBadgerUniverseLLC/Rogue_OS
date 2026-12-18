"""Patch a disposable copy of the pinned Pico-56 carrier, never the upstream checkout."""
from pathlib import Path
import shutil, sys
root=Path(__file__).resolve().parents[1]
src=Path(sys.argv[1]).resolve()
rom=(root/'build/ROGUE.O').read_bytes()
assert len(rom)==32768
rows=['  '+','.join(f'0x{x:02x}' for x in rom[i:i+16])+',' for i in range(0,len(rom),16)]
(src/'rom.c').write_text('/* Original Rogue/OS ROM; GPLv3. */\n#include <stdint.h>\nuint8_t __attribute__((aligned(4))) pico56rom[] = {\n'+'\n'.join(rows)+'\n};\n')
for f in ['ro_storage.c','ro_storage.h','fat_adapter.h']:shutil.copyfile(root/'carrier'/f,src/f)
def patch(file, replacements):
    p=src/file;s=p.read_text()
    for old,new in replacements:
        assert s.count(old)==1,(file,old,s.count(old))
        s=s.replace(old,new,1)
    p.write_text(s)
patch('CMakeLists.txt',[('main.c bus.c rom.c)','main.c bus.c rom.c ro_storage.c)'),('pico_set_program_name(${PROGRAM} "pico-56")','pico_set_program_name(${PROGRAM} "Rogue/OS Pico-56 host")'),('pico_set_program_description(${PROGRAM} "PICO-56")','pico_set_program_description(${PROGRAM} "Rogue/OS 0.1.0 I4 development")')])
patch('bus.c',[
('#include <string.h>','#include <string.h>\n#include "fat_adapter.h"'),
('void busInit()\n{','void busInit()\n{\n  rs_init(&rogue_storage,&rogue_ops,NULL);'),
('void __not_in_flash_func(busWrite)(uint16_t addr, uint8_t val)\n{','void __not_in_flash_func(busWrite)(uint16_t addr, uint8_t val)\n{\n  if(addr==0x7f08){rs_cmd(&rogue_storage,val);return;}\n  if(addr==0x7f0b){rs_arg(&rogue_storage,val);return;}\n  if(addr==0x7f04||addr==0x7f05)return; /* disable legacy storage */'),
('uint8_t __not_in_flash_func(busRead)(uint16_t addr, bool isDbg)\n{','uint8_t __not_in_flash_func(busRead)(uint16_t addr, bool isDbg)\n{\n  if(addr==0x7f09)return rogue_storage.status;\n  if(addr==0x7f0a)return rogue_storage.data;\n  if(addr==0x7f04||addr==0x7f05)return 0;')])

patch('devices/tms9918/tms9918.c',[
('static const uint32_t MAX_CLOCK = 270000;', 'static const uint32_t MAX_CLOCK = 150000;'),
('uint32_t sysClockFreq = minSysClockFreq;', 'if (minSysClockFreq < 50000) minSysClockFreq *= 2;\n  uint32_t sysClockFreq = minSysClockFreq;'),
('while (!set_sys_clock_khz(clockKHz + offset, false)) {', 'while (offset < 1000 && !set_sys_clock_khz(clockKHz + offset, false)) {')])
patch('main.c',[('  busInit();','  sleep_ms(150);\n  busInit();\n  sleep_ms(100);'),('  runBootMenu();','  // Local Rogue/OS carrier boots the embedded ROM directly.')])
