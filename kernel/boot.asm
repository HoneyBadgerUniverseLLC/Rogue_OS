; Original Rogue/OS interactive ROM, source-reference PICO-56 bus map.
.cpu "65c02"
VDP_DATA=$7f10
VDP_CTL=$7f11
KB_DATA=$7f80
KB_STATUS=$7f81
cursor=$00
column=$02
ptr=$03
length=$05
skip=$06
extended=$07
shadowptr=$08
srcptr=$0a
test_result=$0c
expected=$0d
ST_CMD=$7f08
ST_STATUS=$7f09
ST_DATA=$7f0a
ST_ARG=$7f0b
loadptr=$0e
remaining=$10
crc=$12
want_crc=$14
list_count=$16
app_slot=$2000
buffer=$0200
screen=$0400
scratch=$0800
scratch_save=$0900
*=$8000
reset:
    sei
    cld
    ldx #$ff
    txs
    stz skip
    stz extended
    stz length
    lda VDP_CTL
    ldx #0
init_regs:
    lda registers,x
    sta VDP_CTL
    txa
    ora #$80
    sta VDP_CTL
    inx
    cpx #8
    bne init_regs
    ; Upload original glyphs at VRAM $0800; ASCII codes index glyphs.
    stz VDP_CTL
    lda #$48
    sta VDP_CTL
    lda #<glyphs
    sta ptr
    lda #>glyphs
    sta ptr+1
    ldx #4
    ldy #0
font_page:
    lda (ptr),y
    sta VDP_DATA
    iny
    bne font_page
    inc ptr+1
    dex
    bne font_page
    jsr clear
    lda #$d0
    sta VDP_CTL
    lda #$81
    sta VDP_CTL
    lda #<banner
    ldx #>banner
    jsr print
    jsr newline
prompt:
    stz length
    stz buffer
    lda #<prompt_text
    ldx #>prompt_text
    jsr print
poll:
    jsr fetch_key
    beq poll
    cmp #13
    beq submit
    cmp #8
    beq backspace
    ldx length
    cpx #30
    bcs poll
    sta buffer,x
    inc length
    stz buffer+1,x
    jsr putchar
    bra poll
backspace:
    ldx length
    beq poll
    dec length
    dex
    stz buffer,x
    jsr retreat
    lda #32
    jsr putchar
    jsr retreat
    bra poll
fetch_key:
    lda KB_STATUS
    and #4
    beq no_key
    lda KB_DATA
    ldx skip
    beq not_skipping
    dec skip
    bra no_key
not_skipping:
    cmp #$e1
    bne not_pause
    lda #7
    sta skip
    stz extended
    bra no_key
not_pause:
    cmp #$e0
    bne not_extended
    lda #1
    sta extended
    bra no_key
not_extended:
    cmp #$f0
    bne make_code
    lda #1
    sta skip
    stz extended
    bra no_key
make_code:
    ldx extended
    beq plain
    stz extended
    bra no_key
plain:
    cmp #$80
    bcs no_key
    tax
    lda scancodes,x
    beq no_key
    rts
no_key:
    lda #0
    rts
getkey:
    jsr fetch_key
    beq getkey
    rts
submit:
    jsr newline
    lda length
    bne dispatch_command
    jmp prompt
dispatch_command:
    lda #<cmd_help
    ldx #>cmd_help
    jsr equals
    bne check_ver
    jmp help
check_ver:
    lda #<cmd_ver
    ldx #>cmd_ver
    jsr equals
    bne check_cls
    jmp version
check_cls:
    lda #<cmd_cls
    ldx #>cmd_cls
    jsr equals
    bne check_mem
    jmp cls
check_mem:
    lda #<cmd_mem
    ldx #>cmd_mem
    jsr equals
    bne check_test
    jmp memory
check_test:
    lda #<cmd_memtest
    ldx #>cmd_memtest
    jsr equals
    bne check_sys
    jmp memory_test
check_sys:
    lda #<cmd_sys
    ldx #>cmd_sys
    jsr equals
    bne check_dir
    jmp system
check_dir:
    lda #<cmd_dir
    ldx #>cmd_dir
    jsr equals
    bne check_tessera
    jmp directory
check_tessera:
    lda #<cmd_tessera
    ldx #>cmd_tessera
    jsr equals
    bne check_run
    jmp embedded_app
check_run:
    ldy #0
run_match:
    lda buffer,y
    cmp run_prefix,y
    bne check_echo
    iny
    cpy #4
    bne run_match
    jmp load_app
check_echo:
    ldy #0
echo_match:
    lda buffer,y
    cmp echo_prefix,y
    bne unknown_cmd
    iny
    cpy #5
    bne echo_match
    lda #<(buffer+5)
    ldx #>(buffer+5)
    jmp reply
unknown_cmd:
    lda #<unknown
    ldx #>unknown
    jmp reply
help:
    lda #<help_text
    ldx #>help_text
    jsr print_line
    lda #<help_more
    ldx #>help_more
    jsr print_line
    lda #<help_apps
    ldx #>help_apps
    jmp reply
version:
    lda #<banner
    ldx #>banner
    jmp reply
memory:
    lda #<mem_line1
    ldx #>mem_line1
    jsr print_line
    lda #<mem_line2
    ldx #>mem_line2
    jsr print_line
    lda #<mem_line3
    ldx #>mem_line3
    jmp reply
system:
    lda #<sys_line1
    ldx #>sys_line1
    jsr print_line
    lda #<sys_line2
    ldx #>sys_line2
    jmp reply
memory_test:
    jsr test_scratch
    lda test_result
    beq memory_pass
    lda #<mem_fail
    ldx #>mem_fail
    jmp reply
memory_pass:
    lda #<mem_pass
    ldx #>mem_pass
reply:
    jsr print_line
    jmp prompt
print_line:
    jsr print
    jsr newline
    rts
cls:
    jsr clear
    jmp prompt
; Only the reserved $0800 page is tested; $0900 holds the original bytes.
; Restore the scratch page on both success and detected failure.
test_scratch:
    stz test_result
    ldx #0
save_scratch:
    lda scratch,x
    sta scratch_save,x
    inx
    bne save_scratch
    lda #$00
    jsr test_pattern
    lda #$ff
    jsr test_pattern
    lda #$55
    jsr test_pattern
    lda #$aa
    jsr test_pattern
    ldx #0
address_fill:
    txa
    eor #$a5
    sta scratch,x
    inx
    bne address_fill
address_verify:
    txa
    eor #$a5
    cmp scratch,x
    beq address_next
    lda #1
    sta test_result
address_next:
    inx
    bne address_verify
restore_scratch:
    lda scratch_save,x
    sta scratch,x
    inx
    bne restore_scratch
verify_restore:
    lda scratch_save,x
    cmp scratch,x
    beq restore_next
    lda #1
    sta test_result
restore_next:
    inx
    bne verify_restore
    rts
test_pattern:
    sta expected
    ldx #0
pattern_fill:
    sta scratch,x
    inx
    bne pattern_fill
pattern_verify:
    lda scratch,x
    cmp expected
    beq pattern_next
    lda #1
    sta test_result
pattern_next:
    inx
    bne pattern_verify
    rts
directory:
    lda #1
    sta ST_CMD
    lda ST_STATUS
    beq dir_start
    jmp storage_error
dir_start:
    stz list_count
    stz list_count+1
dir_loop:
    jsr read_byte
    bcs dir_end
    pha
    inc list_count
    bne dir_counted
    inc list_count+1
dir_counted:
    lda list_count+1
    cmp #3
    bcc dir_char
    pla
    jmp storage_error
dir_char:
    pla
    cmp #10
    bne dir_print
    jsr newline
    bra dir_loop
dir_print:
    cmp #32
    bcc dir_bad
    cmp #127
    bcs dir_bad
    jsr putchar
    bra dir_loop
dir_bad:
    jmp storage_error
dir_end:
    lda ST_STATUS
    cmp #1
    bne storage_error
    lda #4
    sta ST_CMD
    lda list_count
    ora list_count+1
    bne dir_done
    lda #<empty_dir
    ldx #>empty_dir
    jmp reply
dir_done:
    lda column
    beq dir_prompt
    jsr newline
dir_prompt:
    jmp prompt
storage_error:
    lda ST_STATUS
    cmp #4
    beq no_media
    cmp #5
    beq file_not_found
    cmp #6
    beq bad_filesystem
    cmp #3
    beq bad_filename
    lda #4
    sta ST_CMD
    lda #<storage_fail
    ldx #>storage_fail
    jmp reply
file_not_found:
    lda #4
    sta ST_CMD
    lda #<missing_file
    ldx #>missing_file
    jmp reply
bad_filesystem:
    lda #4
    sta ST_CMD
    lda #<bad_fs_text
    ldx #>bad_fs_text
    jmp reply
bad_filename:
    lda #4
    sta ST_CMD
    lda #<bad_name_text
    ldx #>bad_name_text
    jmp reply
no_media:
    lda #4
    sta ST_CMD
    lda #<no_card
    ldx #>no_card
    jmp reply
read_byte:
    lda #3
    sta ST_CMD
    lda ST_STATUS
    bne read_failed
    lda ST_DATA
    clc
    rts
read_failed:
    sec
    rts
; RUN NAME.RAP, fixed $2000 entry, up to 4096 bytes. Header RAP1 +
; little-endian length + CRC16-CCITT (initial FFFF). No sandbox claim.
load_app:
    lda #0
    sta ST_CMD
    ldy #4
send_name:
    lda buffer,y
    beq open_app
    sta ST_ARG
    iny
    cpy #31
    bcc send_name
open_app:
    lda #2
    sta ST_CMD
    lda ST_STATUS
    beq header_start
    jmp storage_error
header_start:
    ldy #0
header_magic:
    jsr read_byte
    bcs bad_app_jump
    cmp rap_magic,y
    bne bad_app_jump
    iny
    cpy #4
    bne header_magic
    jsr read_byte
    bcs bad_app_jump
    sta remaining
    jsr read_byte
    bcs bad_app_jump
    sta remaining+1
    cmp #$10
    bcc length_nonzero
    bne bad_app_jump
    lda remaining
    bne bad_app_jump
length_nonzero:
    lda remaining
    ora remaining+1
    beq bad_app_jump
    jsr read_byte
    bcs bad_app_jump
    sta want_crc
    jsr read_byte
    bcs bad_app_jump
    sta want_crc+1
    lda #$ff
    sta crc
    sta crc+1
    stz loadptr
    lda #>app_slot
    sta loadptr+1
    bra payload
bad_app_jump:
    jmp bad_app
payload:
    jsr read_byte
    bcs bad_app_jump
    sta (loadptr)
    jsr crc_byte
    inc loadptr
    bne payload_next
    inc loadptr+1
payload_next:
    lda remaining
    bne payload_low
    dec remaining+1
payload_low:
    dec remaining
    lda remaining
    ora remaining+1
    bne payload
    lda crc
    cmp want_crc
    bne bad_app
    lda crc+1
    cmp want_crc+1
    bne bad_app
    jsr read_byte
    bcc bad_app
    lda ST_STATUS
    cmp #1
    bne bad_app
    lda #4
    sta ST_CMD
    jmp launch
bad_app:
    lda ST_STATUS
    cmp #2
    beq bad_app_io
    cmp #4
    bne bad_app_format
bad_app_io:
    jmp storage_error
bad_app_format:
    lda #4
    sta ST_CMD
    lda #<app_invalid
    ldx #>app_invalid
    jmp reply
crc_byte:
    eor crc+1
    sta crc+1
    ldx #8
crc_bit:
    asl crc
    rol crc+1
    bcc crc_next
    lda crc
    eor #$21
    sta crc
    lda crc+1
    eor #$10
    sta crc+1
crc_next:
    dex
    bne crc_bit
    rts
; Built-in TesseraGrid uses the same fixed native RAM entry and ABI.
embedded_app:
    lda #<tessera_blob
    sta ptr
    lda #>tessera_blob
    sta ptr+1
    stz loadptr
    lda #>app_slot
    sta loadptr+1
    lda #<(tessera_end-tessera_blob)
    sta remaining
    lda #>(tessera_end-tessera_blob)
    sta remaining+1
copy_app:
    lda (ptr)
    sta (loadptr)
    inc ptr
    bne copy_dst
    inc ptr+1
copy_dst:
    inc loadptr
    bne copy_count
    inc loadptr+1
copy_count:
    lda remaining
    bne copy_low
    dec remaining+1
copy_low:
    dec remaining
    lda remaining
    ora remaining+1
    bne copy_app
launch:
    jsr app_slot
    cld
    sei
    stz skip
    stz extended
    jsr clear
    lda #<app_return
    ldx #>app_return
    jsr print_line
    jmp prompt
equals:
    sta ptr
    stx ptr+1
    ldy #0
compare:
    lda buffer,y
    cmp (ptr),y
    bne different
    cmp #0
    beq different
    iny
    bra compare
different:
    rts
print:
    sta ptr
    stx ptr+1
    ldy #0
next_char:
    lda (ptr),y
    beq print_done
    jsr putchar
    iny
    bra next_char
print_done:
    rts
putchar:
    pha
    lda cursor
    sta shadowptr
    sta VDP_CTL
    lda cursor+1
    clc
    adc #>screen
    sta shadowptr+1
    lda cursor+1
    ora #$40
    sta VDP_CTL
    pla
    sta (shadowptr)
    sta VDP_DATA
advance:
    inc cursor
    bne no_carry
    inc cursor+1
no_carry:
    inc column
    lda column
    cmp #40
    bne no_wrap
    stz column
no_wrap:
    lda cursor+1
    cmp #3
    bne advance_done
    lda cursor
    cmp #$c0
    bne advance_done
    jsr scroll
advance_done:
    rts
retreat:
    lda cursor
    bne no_borrow
    dec cursor+1
no_borrow:
    dec cursor
    dec column
    rts
newline:
    jsr advance
    lda column
    bne newline
    rts
clear:
    phx
    phy
    stz cursor
    stz cursor+1
    stz column
    lda #32
    ldx #0
clear_page:
    sta screen,x
    sta screen+$100,x
    sta screen+$200,x
    inx
    bne clear_page
    ldx #192
clear_tail:
    dex
    sta screen+$300,x
    bne clear_tail
    jsr redraw
    ply
    plx
    rts
; Shift rows 1..23 to 0..22 using a RAM shadow, never a VDP read.
; Copy forward as destination is lower; clear only the last row.
scroll:
    phx
    phy
    lda #<screen
    sta shadowptr
    lda #>screen
    sta shadowptr+1
    lda #<(screen+40)
    sta srcptr
    lda #>(screen+40)
    sta srcptr+1
    ldx #3
    ldy #0
scroll_page:
    lda (srcptr),y
    sta (shadowptr),y
    iny
    bne scroll_page
    inc srcptr+1
    inc shadowptr+1
    dex
    bne scroll_page
scroll_tail:
    lda (srcptr),y
    sta (shadowptr),y
    iny
    cpy #152
    bne scroll_tail
    ldx #40
    lda #32
scroll_blank:
    dex
    sta screen+920,x
    bne scroll_blank
    lda #<920
    sta cursor
    lda #>920
    sta cursor+1
    stz column
    jsr redraw
    ply
    plx
    rts
redraw:
    ; Caller preserves X/Y; avoid modifying print pointer.
    stz VDP_CTL
    lda #$40
    sta VDP_CTL
    ldx #0
redraw_page0:
    lda screen,x
    sta VDP_DATA
    inx
    bne redraw_page0
redraw_page1:
    lda screen+$100,x
    sta VDP_DATA
    inx
    bne redraw_page1
redraw_page2:
    lda screen+$200,x
    sta VDP_DATA
    inx
    bne redraw_page2
redraw_tail:
    lda screen+$300,x
    sta VDP_DATA
    inx
    cpx #192
    bne redraw_tail
    rts
nmi:
irq:
    rti
registers: .byte $00,$90,$00,$00,$01,$00,$00,$f4
banner: .byte 82,79,71,85,69,47,79,83,32,48,46,49,46,48,32,73,52,0 ; I4
prompt_text: .byte 82,62,32,0 ; R>
cmd_help: .byte 72,69,76,80,0 ; HELP
cmd_ver: .byte 86,69,82,0 ; VER
cmd_cls: .byte 67,76,83,0 ; CLS
cmd_mem: .byte 77,69,77,0 ; MEM
cmd_memtest: .byte 77,69,77,84,69,83,84,0 ; MEMTEST
cmd_sys: .byte 83,89,83,0 ; SYS
echo_prefix: .byte 69,67,72,79,32,0 ; ECHO
help_text: .byte 72,69,76,80,32,86,69,82,32,67,76,83,32,77,69,77,32,77,69,77,84,69,83,84,32,83,89,83,0 ; HELP VER CLS MEM MEMTEST SYS
help_more: .byte 69,67,72,79,32,84,69,88,84,0 ; ECHO TEXT
unknown: .byte 85,78,75,78,79,87,78,32,67,79,77,77,65,78,68,0 ; UNKNOWN COMMAND
mem_line1: .byte 82,65,77,32,48,48,48,48,45,55,69,70,70,32,51,50,53,49,50,32,66,89,84,69,83,0 ; RAM 0000-7EFF 32512 BYTES
mem_line2: .byte 73,79,32,55,70,48,48,45,55,70,70,70,32,82,79,77,32,56,48,48,48,45,70,70,70,70,0 ; IO 7F00-7FFF ROM 8000-FFFF
mem_line3: .byte 83,67,82,69,69,78,32,48,52,48,48,45,48,55,66,70,32,84,69,83,84,32,48,56,48,48,45,48,57,70,70,0 ; SCREEN 0400-07BF TEST 0800-09FF
sys_line1: .byte 80,73,67,79,45,53,54,32,47,32,54,53,67,48,50,0 ; PICO-56 / 65C02
sys_line2: .byte 86,68,80,32,52,48,88,50,52,32,80,83,47,50,32,75,69,89,66,79,65,82,68,0 ; VDP 40X24 PS/2 KEYBOARD
mem_pass: .byte 50,53,54,32,66,89,84,69,32,83,67,82,65,84,67,72,32,80,65,83,83,0 ; 256 BYTE SCRATCH PASS
mem_fail: .byte 50,53,54,32,66,89,84,69,32,83,67,82,65,84,67,72,32,70,65,73,76,0 ; 256 BYTE SCRATCH FAIL
cmd_dir: .byte 68,73,82,0
cmd_tessera: .byte 84,69,83,83,69,82,65,0
run_prefix: .byte 82,85,78,32,0
help_apps: .byte 68,73,82,32,82,85,78,32,78,65,77,69,46,82,65,80,32,84,69,83,83,69,82,65,0
empty_dir: .byte 78,79,32,70,73,76,69,83,0
storage_fail: .byte 83,84,79,82,65,71,69,32,69,82,82,79,82,0
missing_file: .byte 70,73,76,69,32,78,79,84,32,70,79,85,78,68,0
bad_fs_text: .byte 73,78,86,65,76,73,68,32,70,73,76,69,83,89,83,84,69,77,0
bad_name_text: .byte 73,78,86,65,76,73,68,32,70,73,76,69,78,65,77,69,0
no_card: .byte 78,79,32,83,68,32,67,65,82,68,0
app_invalid: .byte 73,78,86,65,76,73,68,32,65,80,80,0
app_return: .byte 65,80,80,32,82,69,84,85,82,78,69,68,0
rap_magic: .byte 82,65,80,49
scancodes: .binary "../build/scancodes.bin"
glyphs: .binary "../build/glyphs.bin"
tessera_blob: .binary "../build/tessera.bin"
tessera_end:
.if tessera_end-tessera_blob > 4096
.error "TesseraGrid exceeds app slot"
.endif
.fill $ff00-*, $ff
; ABI 1: fixed jump table, A=ASCII char; screen calls preserve X/Y.
jmp putchar
jmp newline
jmp clear
jmp getkey
.fill $fffa-*, $ff
.word nmi,reset,irq
