import re, unittest, binascii, struct, random
from collections import deque
from pathlib import Path
from py65.devices.mpu65c02 import MPU
ROM=Path('build/ROGUE.O').read_bytes()
LABELS={m.group(1):int(m.group(2),16) for m in re.finditer(r'(?m)^\s*(\w+)\s*=\s*\$([0-9a-fA-F]+)',Path('build/rogue.labels').read_text())}
SCANS=Path('build/scancodes.bin').read_bytes()
class Bus:
    def __init__(self):
        self.ram=bytearray(0x7f00); self.vram=bytearray(0x4000); self.reg=[0]*8
        self.first=None; self.addr=0; self.keys=deque(); self.bad=[]; self.rom_writes=[]; self.fault=False; self.fault_restore=False; self.writes=[]; self.files={}; self.media=True; self.storage_status=0; self.storage_data=0; self.storage_name=bytearray(); self.stream=None; self.read_limit=None; self.reads=0
    def __getitem__(self,a):
        a &=65535
        if a>=0x8000:return ROM[a-0x8000]
        if a<0x7f00:return self.ram[a]
        if a==0x7f09:return self.storage_status
        if a==0x7f0a:return self.storage_data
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
        if a==0x7f0b:self.storage_name.append(v);return
        if a==0x7f08:
            self.storage_status=0
            if v==0:self.storage_name.clear();self.stream=None
            elif v==4:self.stream=None
            elif v==1:
                if not self.media:self.storage_status=4
                else:self.stream=deque((''.join(n+'\n' for n in sorted(self.files))).encode())
            elif v==2:
                name=self.storage_name.decode('ascii',errors='replace')
                if not self.media:self.storage_status=4
                elif name not in self.files:self.storage_status=5
                else:self.stream=deque(self.files[name]);self.reads=0
            elif v==3:
                if self.stream is None:self.storage_status=3
                elif self.read_limit is not None and self.reads>=self.read_limit:self.storage_status=2
                elif not self.stream:self.storage_status=1
                else:self.storage_data=self.stream.popleft();self.reads+=1
            else:self.storage_status=3
            return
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
            if self.cpu.pc in (LABELS['poll'],LABELS['getkey']) and not self.bus.keys:return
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
        self.assertEqual(self.bus.row(0),'ROGUE/OS 0.1.0 I4');self.assertEqual(self.bus.row(1),'R>')
        self.assertEqual(self.bus.reg,[0,0xd0,0,0,1,0,0,0xf4]);self.assertEqual(self.bus.vram[0x800:0xc00],Path('build/glyphs.bin').read_bytes())
        self.assertEqual(self.cpu.sp,0xff)
    def test_help_ver(self):
        self.type('HELP\n');self.assertEqual(self.bus.row(1),'R> HELP');self.assertEqual(self.bus.row(2),'HELP VER CLS MEM MEMTEST SYS');self.assertEqual(self.bus.row(3),'ECHO TEXT');self.assertEqual(self.bus.row(4),'DIR RUN NAME.RAP TESSERA');self.assertEqual(self.bus.row(5),'R>')
        self.type('VER\n');self.assertEqual(self.bus.row(6),'ROGUE/OS 0.1.0 I4')
    def test_edit_clear(self):
        self.type('HELX\bP\n');self.assertEqual(self.bus.row(2),'HELP VER CLS MEM MEMTEST SYS');self.type('CLS\n');self.assertEqual(self.bus.row(0),'R>');self.assertEqual(self.bus.row(1),'')
    def test_limit_unknown(self):
        self.type('A'*50);self.assertEqual(self.bus.ram[5],30);self.assertEqual(self.bus.ram[0x200:0x21f],b'A'*30+b'\0');self.type('\n');self.assertEqual(self.bus.row(2),'UNKNOWN COMMAND')
    def test_extended_break(self):
        self.send(0xe0,0x75,0xe0,0xf0,0x75,0xf0,0x1c,0xe1,0x14,0x77,0xe1,0xf0,0x14,0xf0,0x77)
        self.assertEqual(self.bus.ram[5],0);self.type('VER\n');self.assertEqual(self.bus.row(2),'ROGUE/OS 0.1.0 I4')
    def test_scroll_preserves_previous_rows(self):
        lines=['ROGUE/OS 0.1.0 I4']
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

    def rap(self,payload):return b'RAP1'+struct.pack('<HH',len(payload),binascii.crc_hqx(payload,0xffff))+payload
    def test_dir_storage(self):
        self.bus.files={'TESS.RAP':b'123','HELLO.TXT':b'hello'}
        self.type('DIR\n');self.assertEqual(self.bus.row(2),'HELLO.TXT');self.assertEqual(self.bus.row(3),'TESS.RAP');self.assertEqual(self.bus.row(4),'R>')
        self.bus.media=False;self.type('DIR\n');self.assertEqual(self.bus.row(5),'NO SD CARD')
    def test_native_loader(self):
        payload=bytes([0xa9,0x42,0x8d,0x00,0x32,0x60]);self.bus.files['HELLO.RAP']=self.rap(payload)
        self.type('RUN HELLO.RAP\n');self.assertEqual(self.bus.ram[0x3200],0x42);self.assertEqual(self.bus.ram[0x2000:0x2006],payload);self.assertEqual(self.bus.row(0),'APP RETURNED');self.assertEqual(self.cpu.sp,0xff)
    def test_reject_malformed(self):
        payload=bytes([0xa9,0x42,0x8d,0x00,0x32,0x60]);good=self.rap(payload)
        for bad in (b'BAD!'+good[4:],good[:-1],good+b'X',good[:6]+b'\0\0'+good[8:],b'RAP1'+struct.pack('<HH',4097,0)+payload,b'RAP1'+struct.pack('<HH',0,0)):
            self.bus.files['BAD.RAP']=bad;self.type('CLS\n');self.type('RUN BAD.RAP\n');self.assertEqual(self.bus.row(1),'INVALID APP');self.assertEqual(self.bus.ram[0x3200],0)
        self.bus.files['BAD.RAP']=good;self.bus.read_limit=9;self.type('CLS\n');self.type('RUN BAD.RAP\n');self.assertEqual(self.bus.row(1),'STORAGE ERROR');self.assertEqual(self.bus.ram[0x3200],0)
    def test_missing_file_and_remount(self):
        self.type('RUN TES.RAP\n');self.assertEqual(self.bus.row(2),'FILE NOT FOUND')
        self.bus.media=False;self.type('DIR\n');self.assertEqual(self.bus.row(4),'NO SD CARD')
        self.bus.media=True;self.bus.files={'TESS.RAP':Path('build/TESS.RAP').read_bytes()}
        self.type('RUN TESS.RAP\n');self.assertEqual(self.bus.row(0),'TESSERAGRID B3/S23');self.type('Q')
    def life_ref(self,b):
        out=[]
        for y in range(12):
            for x in range(16):
                n=sum(b[yy*16+xx] for yy in range(max(0,y-1),min(12,y+2)) for xx in range(max(0,x-1),min(16,x+2)) if (xx,yy)!=(x,y))
                out.append(int(n==3 or (n==2 and b[y*16+x])))
        return bytes(out)
    def test_tessera_embedded(self):
        self.type('TESSERA\n');self.assertEqual(self.bus.row(0),'TESSERAGRID B3/S23');self.assertEqual(sum(self.bus.ram[0x3000:0x30c0]),5)
        for _ in range(5):
            before=bytes(self.bus.ram[0x3000:0x30c0]);self.type('N');self.assertEqual(bytes(self.bus.ram[0x3000:0x30c0]),self.life_ref(before))
        rng=random.Random(55)
        for _ in range(12):
            b=bytes(rng.randrange(2) for _ in range(192));self.bus.ram[0x3000:0x30c0]=b;self.type('N');self.assertEqual(bytes(self.bus.ram[0x3000:0x30c0]),self.life_ref(b))
        self.type('C');self.assertEqual(sum(self.bus.ram[0x3000:0x30c0]),0);self.type('D S');self.assertEqual(self.bus.ram[0x3001],1);self.type('Q');self.assertEqual(self.bus.row(0),'APP RETURNED');self.assertEqual(self.cpu.sp,0xff)
    def test_tessera_package(self):
        self.bus.files['TESS.RAP']=Path('build/TESS.RAP').read_bytes();self.type('RUN TESS.RAP\n');self.assertEqual(self.bus.row(0),'TESSERAGRID B3/S23');self.type('Q');self.assertEqual(self.cpu.sp,0xff)
if __name__=='__main__':unittest.main(verbosity=2)
