import re, unittest
from collections import deque
from pathlib import Path
from py65.devices.mpu65c02 import MPU
ROM=Path('build/ROGUE.O').read_bytes()
LABELS={m.group(1):int(m.group(2),16) for m in re.finditer(r'(?m)^\s*(\w+)\s*=\s*\$([0-9a-fA-F]+)',Path('build/rogue.labels').read_text())}
SCANS=Path('build/scancodes.bin').read_bytes()
class Bus:
    def __init__(self):
        self.ram=bytearray(0x7f00); self.vram=bytearray(0x4000); self.reg=[0]*8
        self.first=None; self.addr=0; self.keys=deque(); self.bad=[]; self.rom_writes=[]; self.fault=False; self.fault_restore=False; self.writes=[]
    def __getitem__(self,a):
        a &=65535
        if a>=0x8000:return ROM[a-0x8000]
        if a<0x7f00:return self.ram[a]
        if a==0x7f81:return 4 if self.keys else 0
        if a==0x7f80:return self.keys.popleft() if self.keys else 0
        if a==0x7f11:self.first=None;return 0
        self.bad.append(('read',a));return 0
    def __setitem__(self,a,v):
        a &=65535;v &=255
        if a<0x7f00:
            self.writes.append((a,v))
            if self.fault and a==0x0842 and v==0x55:v ^= 1
            if self.fault_restore and a==0x0842 and v==0x42:v ^= 1
            self.ram[a]=v;return
        if a>=0x8000:self.rom_writes.append(a);return
        if a==0x7f10:self.vram[self.addr]=v;self.addr=(self.addr+1)&0x3fff;return
        if a==0x7f11:
            if self.first is None:self.first=v;return
            lo=self.first;self.first=None
            if v&0x80:self.reg[v&7]=lo
            else:self.addr=((v&0x3f)<<8)|lo
            return
        self.bad.append(('write',a))
    def row(self,n):return bytes(self.vram[n*40:n*40+40]).decode('ascii').rstrip()
class Tests(unittest.TestCase):
    def setUp(self):self.bus=Bus();self.cpu=MPU(memory=self.bus,pc=None);self.run_until_poll()
    def run_until_poll(self):
        for _ in range(100000):
            if self.cpu.pc==LABELS['poll'] and not self.bus.keys:return
            self.cpu.step()
        self.fail('poll timeout')
    def send(self,*codes):
        self.bus.keys.extend(codes);self.cpu.step();self.run_until_poll()
    def type(self,s):
        for c in s:
            v=13 if c=='\n' else 8 if c=='\b' else ord(c)
            code=SCANS.index(v);self.send(code,0xf0,code)
    def tearDown(self):self.assertEqual(self.bus.bad,[]);self.assertEqual(self.bus.rom_writes,[])
    def test_boot(self):
        self.assertEqual(len(ROM),32768);self.assertEqual(int.from_bytes(ROM[-4:-2],'little'),0x8000)
        for off in (-6,-2):self.assertGreaterEqual(int.from_bytes(ROM[off:off+2] if off!=-2 else ROM[-2:],'little'),0x8000)
        self.assertEqual(self.bus.row(0),'ROGUE/OS 0.1.0 I2');self.assertEqual(self.bus.row(1),'R>')
        self.assertEqual(self.bus.reg,[0,0xd0,0,0,1,0,0,0xf4]);self.assertEqual(self.bus.vram[0x800:0xc00],Path('build/glyphs.bin').read_bytes())
        self.assertEqual(self.cpu.sp,0xff)
    def test_help_ver(self):
        self.type('HELP\n');self.assertEqual(self.bus.row(1),'R> HELP');self.assertEqual(self.bus.row(2),'HELP VER CLS MEM MEMTEST SYS');self.assertEqual(self.bus.row(3),'ECHO TEXT');self.assertEqual(self.bus.row(4),'R>')
        self.type('VER\n');self.assertEqual(self.bus.row(5),'ROGUE/OS 0.1.0 I2')
    def test_edit_clear(self):
        self.type('HELX\bP\n');self.assertEqual(self.bus.row(2),'HELP VER CLS MEM MEMTEST SYS');self.type('CLS\n');self.assertEqual(self.bus.row(0),'R>');self.assertEqual(self.bus.row(1),'')
    def test_limit_unknown(self):
        self.type('A'*50);self.assertEqual(self.bus.ram[5],30);self.assertEqual(self.bus.ram[0x200:0x21f],b'A'*30+b'\0');self.type('\n');self.assertEqual(self.bus.row(2),'UNKNOWN COMMAND')
    def test_extended_break(self):
        self.send(0xe0,0x75,0xe0,0xf0,0x75,0xf0,0x1c,0xe1,0x14,0x77,0xe1,0xf0,0x14,0xf0,0x77)
        self.assertEqual(self.bus.ram[5],0);self.type('VER\n');self.assertEqual(self.bus.row(2),'ROGUE/OS 0.1.0 I2')
    def test_scroll_preserves_previous_rows(self):
        lines=['ROGUE/OS 0.1.0 I2']
        for i in range(35):
            self.type(f'ECHO MARK{i}\n');lines.extend([f'R> ECHO MARK{i}',f'MARK{i}'])
            expected=(lines+['R>'])[-24:]
            actual=[self.bus.row(n) for n in range(len(expected))]
            self.assertEqual(actual,expected)
            self.assertEqual(self.bus.ram[0x400:0x7c0],self.bus.vram[:960])
        self.assertLess(int.from_bytes(self.bus.ram[:2],'little'),960);self.assertEqual(self.cpu.sp,0xff)
    def test_memory_map(self):
        self.type('MEM\n');self.assertEqual(self.bus.row(2),'RAM 0000-7EFF 32512 BYTES');self.assertEqual(self.bus.row(3),'IO 7F00-7FFF ROM 8000-FFFF');self.assertEqual(self.bus.row(4),'SCREEN 0400-07BF TEST 0800-09FF')
    def test_system(self):
        self.type('SYS\n');self.assertEqual(self.bus.row(2),'PICO-56 / 65C02');self.assertEqual(self.bus.row(3),'VDP 40X24 PS/2 KEYBOARD')
    def test_memory_patterns_and_restore(self):
        original=bytes(x^0x37 for x in range(256));self.bus.ram[0x800:0x900]=original
        self.bus.ram[0xa00:0x7f00]=b'\x6b'*(0x7f00-0xa00);before=bytes(self.bus.ram[0xa00:]);self.bus.writes.clear()
        self.type('MEMTEST\n');self.assertEqual(self.bus.row(2),'256 BYTE SCRATCH PASS');self.assertEqual(self.bus.ram[0x800:0x900],original)
        self.assertEqual(bytes(self.bus.ram[0xa00:]),before)
        self.assertEqual({v for a,v in self.bus.writes if a==0x800},{0,255,85,170,165,0x37})
        self.assertEqual(self.cpu.sp,0xff)
    def test_memory_failure_and_restore(self):
        original=b'\x42'*256;self.bus.ram[0x800:0x900]=original;self.bus.fault=True
        self.type('MEMTEST\n');self.assertEqual(self.bus.row(2),'256 BYTE SCRATCH FAIL');self.assertEqual(self.bus.ram[0x800:0x900],original);self.assertEqual(self.cpu.sp,0xff)
    def test_restore_fault_reported(self):
        self.bus.ram[0x800:0x900]=b'\x42'*256;self.bus.fault_restore=True
        self.type('MEMTEST\n');self.assertEqual(self.bus.row(2),'256 BYTE SCRATCH FAIL')
        self.assertEqual(self.bus.ram[0x842],0x43);self.assertEqual(self.cpu.sp,0xff)
    def test_echo_and_empty(self):
        self.type('ECHO HELLO WORLD\n');self.assertEqual(self.bus.row(2),'HELLO WORLD');self.type('\n');self.assertEqual(self.bus.row(4),'R>');self.type('ECHOX\n');self.assertEqual(self.bus.row(5),'UNKNOWN COMMAND')

if __name__=='__main__':unittest.main(verbosity=2)
