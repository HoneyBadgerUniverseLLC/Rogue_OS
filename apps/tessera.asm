; SPDX-License-Identifier: MIT
; Original TesseraGrid console app, Conway B3/S23 fixed dead edges.
; MIT license for independently authored application source.
.cpu "65c02"
put=$ff00
line=$ff03
clear=$ff06
key=$ff09
board=$3000
nextboard=$3100
cx=$20
cy=$21
row=$22
col=$23
nr=$24
nc=$25
count=$26
index=$27
ptr=$28
generation=$2a
pop=$2c
scratch=$2d
*=$2000
entry:
    stz cx
    stz cy
    jsr reset_board
    jsr glider
render:
    jsr clear
    lda #<title
    ldx #>title
    jsr print
    jsr line
    lda #<status
    ldx #>status
    jsr print
    lda generation+1
    jsr hexbyte
    lda generation
    jsr hexbyte
    lda #<pop_label
    ldx #>pop_label
    jsr print
    stz pop
    ldx #0
pop_loop:
    lda board,x
    beq pop_next
    inc pop
pop_next:
    inx
    cpx #192
    bne pop_loop
    lda pop
    jsr hexbyte
    jsr line
    stz row
    stz index
render_row:
    stz col
render_cell:
    ldx index
    lda row
    cmp cy
    bne regular
    lda col
    cmp cx
    bne regular
    lda board,x
    beq cursor_dead
    lda #88
    bra show
cursor_dead:
    lda #43
    bra show
regular:
    lda board,x
    beq dead
    lda #35
    bra show
dead:
    lda #46
show:
    jsr put
    inc index
    inc col
    lda col
    cmp #16
    bcc render_cell
    jsr line
    inc row
    lda row
    cmp #12
    bcc render_row
    lda #<controls
    ldx #>controls
    jsr print
    jsr line
    lda #<controls2
    ldx #>controls2
    jsr print
    jsr line
wait:
    jsr key
    cmp #81
    bne not_quit
    rts
not_quit:
    cmp #87
    bne not_up
    lda cy
    beq wait
    dec cy
    jmp render
not_up:
    cmp #83
    bne not_down
    lda cy
    cmp #11
    beq wait
    inc cy
    jmp render
not_down:
    cmp #65
    bne not_left
    lda cx
    beq wait
    dec cx
    jmp render
not_left:
    cmp #68
    bne not_right
    lda cx
    cmp #15
    beq wait
    inc cx
    jmp render
not_right:
    cmp #32
    bne not_toggle
    lda cy
    asl
    asl
    asl
    asl
    ora cx
    tax
    lda board,x
    eor #1
    sta board,x
    jmp render
not_toggle:
    cmp #78
    bne not_step
    jsr step
    jmp render
not_step:
    cmp #71
    bne not_glider
    jsr reset_board
    jsr glider
    jmp render
not_glider:
    cmp #67
    bne wait
    jsr reset_board
    jmp render
reset_board:
    stz generation
    stz generation+1
    ldx #0
clear_loop:
    stz board,x
    inx
    cpx #192
    bne clear_loop
    rts
glider:
    lda #1
    sta board+1
    sta board+18
    sta board+32
    sta board+33
    sta board+34
    rts
step:
    stz row
    stz index
step_row:
    stz col
step_cell:
    stz count
    lda row
    dec a
    sta nr
nrow:
    lda nr
    cmp #12
    bcs skip_row
    lda col
    dec a
    sta nc
ncol:
    lda nc
    cmp #16
    bcs skip_col
    lda nr
    asl
    asl
    asl
    asl
    ora nc
    tax
    lda board,x
    clc
    adc count
    sta count
skip_col:
    inc nc
    lda col
    clc
    adc #2
    cmp nc
    bne ncol
skip_row:
    inc nr
    lda row
    clc
    adc #2
    cmp nr
    bne nrow
    ldx index
    lda count
    sec
    sbc board,x
    cmp #3
    beq alive
    cmp #2
    bne dies
    lda board,x
    bra store
alive:
    lda #1
    bra store
dies:
    lda #0
store:
    sta nextboard,x
    inc index
    inc col
    lda col
    cmp #16
    bcc step_cell
    inc row
    lda row
    cmp #12
    bcc step_row
    ldx #0
copy:
    lda nextboard,x
    sta board,x
    inx
    cpx #192
    bne copy
    inc generation
    bne step_done
    inc generation+1
step_done:
    rts
print:
    sta ptr
    stx ptr+1
    ldy #0
print_next:
    lda (ptr),y
    beq print_done
    jsr put
    iny
    bra print_next
print_done:
    rts
hexbyte:
    pha
    lsr
    lsr
    lsr
    lsr
    tax
    lda digits,x
    jsr put
    pla
    and #15
    tax
    lda digits,x
    jmp put
title: .byte 84,69,83,83,69,82,65,71,82,73,68,32,66,51,47,83,50,51,0
status: .byte 71,69,78,32,0
pop_label: .byte 32,80,79,80,32,0
controls: .byte 87,65,83,68,32,77,79,86,69,32,83,80,65,67,69,32,69,68,73,84,32,78,32,83,84,69,80,0
controls2: .byte 71,32,71,76,73,68,69,82,32,67,32,67,76,69,65,82,32,81,32,81,85,73,84,0
digits: .byte 48,49,50,51,52,53,54,55,56,57,65,66,67,68,69,70,0
