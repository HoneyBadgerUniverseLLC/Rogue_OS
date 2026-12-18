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
buffer=$0200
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
    lda KB_STATUS
    and #4
    beq poll
    lda KB_DATA
    ldx skip
    beq not_skipping
    dec skip
    bra poll
not_skipping:
    cmp #$e1
    bne not_pause
    lda #7
    sta skip
    stz extended
    bra poll
not_pause:
    cmp #$e0
    bne not_extended
    lda #1
    sta extended
    bra poll
not_extended:
    cmp #$f0
    bne make_code
    lda #1
    sta skip
    stz extended
    bra poll
make_code:
    ldx extended
    beq plain
    stz extended
    bra poll
plain:
    cmp #$80
    bcs poll
    tax
    lda scancodes,x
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
submit:
    jsr newline
    lda length
    beq restart_prompt
    lda #<cmd_help
    ldx #>cmd_help
    jsr equals
    beq help
    lda #<cmd_ver
    ldx #>cmd_ver
    jsr equals
    beq version
    lda #<cmd_cls
    ldx #>cmd_cls
    jsr equals
    beq cls
    lda #<unknown
    ldx #>unknown
    bra reply
help:
    lda #<help_text
    ldx #>help_text
    bra reply
version:
    lda #<banner
    ldx #>banner
reply:
    jsr print
    jsr newline
restart_prompt:
    jmp prompt
cls:
    jsr clear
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
    sta VDP_CTL
    lda cursor+1
    ora #$40
    sta VDP_CTL
    pla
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
    jsr clear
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
    stz VDP_CTL
    lda #$40
    sta VDP_CTL
    lda #32
    ldx #3
    ldy #0
clear_page:
    sta VDP_DATA
    iny
    bne clear_page
    dex
    bne clear_page
    ldy #192
clear_tail:
    sta VDP_DATA
    dey
    bne clear_tail
    ply
    plx
    rts
nmi:
irq:
    rti
registers: .byte $00,$90,$00,$00,$01,$00,$00,$f4
banner: .byte 82,79,71,85,69,47,79,83,32,48,46,49,46,48,32,73,49,0 ; ASCII title
prompt_text: .byte 82,62,32,0
cmd_help: .byte 72,69,76,80,0
cmd_ver: .byte 86,69,82,0
cmd_cls: .byte 67,76,83,0
help_text: .byte 72,69,76,80,32,86,69,82,32,67,76,83,0
unknown: .byte 85,78,75,78,79,87,78,32,67,79,77,77,65,78,68,0
scancodes: .binary "../build/scancodes.bin"
glyphs: .binary "../build/glyphs.bin"
.fill $fffa-*, $ff
.word nmi,reset,irq
