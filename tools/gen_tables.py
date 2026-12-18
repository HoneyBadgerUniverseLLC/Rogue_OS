from pathlib import Path
# Original 5x7 glyphs, stored in the high five bits of each row.
patterns = {
'A':'0E11111F111111','B':'1E11111E11111E','C':'0E11101010110E','D':'1E11111111111E','E':'1F10101E10101F','F':'1F10101E101010','G':'0E11101711110F','H':'1111111F111111','I':'0E04040404040E','J':'0702020212120C','K':'11121418141211','L':'1010101010101F','M':'111B1515111111','N':'11191513111111','O':'0E11111111110E','P':'1E11111E101010','Q':'0E11111115120D','R':'1E11111E141211','S':'0F10100E01011E','T':'1F040404040404','U':'1111111111110E','V':'11111111110A04','W':'11111115151B11','X':'11110A040A1111','Y':'11110A04040404','Z':'1F01020408101F',
'0':'0E11131519110E','1':'040C040404040E','2':'0E11010204081F','3':'1E01010601011E','4':'02060A121F0202','5':'1F10101E01011E','6':'0E10101E11110E','7':'1F010204080808','8':'0E11110E11110E','9':'0E11110F01010E','/':'01010204081010','.':'00000000000C0C','>':'10080402040810','-':'0000001F000000','?':'0E110102040004','#':'0A0A1F0A1F0A0A','+':'0004041F040400',':':'000C0C000C0C00'}
glyphs=bytearray(1024)
for c,pattern in patterns.items():
    rows=bytes.fromhex(pattern)
    assert len(rows)==7 and all(x<32 for x in rows)
    glyphs[ord(c)*8:ord(c)*8+7]=bytes(x<<3 for x in rows)
scans=bytearray(128)
for c,code in zip('ABCDEFGHIJKLMNOPQRSTUVWXYZ',[0x1c,0x32,0x21,0x23,0x24,0x2b,0x34,0x33,0x43,0x3b,0x42,0x4b,0x3a,0x31,0x44,0x4d,0x15,0x2d,0x1b,0x2c,0x3c,0x2a,0x1d,0x22,0x35,0x1a]): scans[code]=ord(c)
for c,code in zip('0123456789',[0x45,0x16,0x1e,0x26,0x25,0x2e,0x36,0x3d,0x3e,0x46]): scans[code]=ord(c)
scans[0x49]=ord("."); scans[0x4e]=ord("-"); scans[0x29]=32; scans[0x5a]=13; scans[0x66]=8
Path('build').mkdir(exist_ok=True)
Path('build/glyphs.bin').write_bytes(glyphs)
Path('build/scancodes.bin').write_bytes(scans)
