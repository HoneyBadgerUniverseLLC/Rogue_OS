import binascii,struct,sys
from pathlib import Path
payload=Path(sys.argv[1]).read_bytes()
if not 1<=len(payload)<=4096:raise SystemExit('Payload must fit 1..4096 bytes')
Path(sys.argv[2]).write_bytes(b'RAP1'+struct.pack('<HH',len(payload),binascii.crc_hqx(payload,0xffff))+payload)
