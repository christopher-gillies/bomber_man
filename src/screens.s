; ---- title, stage select, boss introduction and end screens ----

.macro say x_, y_, hue_, str
        lda #x_
        sta col
        lda #y_
        sta line
        lda #hue_
        sta hue
        lda #<str
        ldy #>str
        jsr print
.endmacro
.macro sethook adr
        lda #<adr
        sta hook
        lda #>adr
        sta hook+1
.endmacro
.macro song n, quiet
        lda #quiet
        sta nokeys
        lda #n
        jsr playsong
.endmacro

; ---- title ----
title:  jsr clear
        jsr graphics
        lda #<s_bomber          ; the logo is built from font pixels 7 dots wide
        ldy #>s_bomber
        ldx #2
        jsr logo
        lda #72
        sta line
        lda #<s_man
        ldy #>s_man
        ldx #11
        jsr logo2
        say 9, 150, $80, s_press
        say 5, 166, 0, s_help1
        say 5, 176, 0, s_help2
        lda #<(portraits+8*120) ; hero portrait beside MAN
        sta src
        lda #>(portraits+8*120)
        sta src+1
        ldx #3
        jsr face40
        lda #<(portraits+8*120)
        sta src
        lda #>(portraits+8*120)
        sta src+1
        ldx #31
        jsr face40
        ldx #150                ; keep a copy of the prompt on page 2
@save:  lda rowlo,x
        sta scr
        sta bg
        lda rowhi,x
        sta scr+1
        eor #$60
        sta bg+1
        ldy #39
:       lda (scr),y
        sta (bg),y
        dey
        bpl :-
        inx
        cpx #158
        bne @save
        lda #32
        sta blink
        sethook titlehook
        jsr waitbtn
        song SONG_TITLE, 0
        jmp select
face40: stx col
        lda #82
        sta line
        lda #6
        sta wid
        lda #20
        sta rowsl
        jsr undim
        jmp picture
; flash "PRESS A KEY": one of its 8 lines per tick, from the copy on page 2
titlehook:
        inc blink
        lda blink
        and #31
        cmp #8
        bcs @no
        adc #150
        tax
        lda rowlo,x
        adc #9
        sta scr
        sta bg
        lda rowhi,x
        sta scr+1
        eor #$60
        sta bg+1
        ldy #19
@b:     lda blink
        and #32
        beq :+
        lda (bg),y
:       sta (scr),y
        dey
        bpl @b
@no:    rts

; big text: A/Y = string, X = first column, 6 columns per letter
logo:   pha
        lda #12
        sta line
        pla
logo2:  sta src
        sty src+1
        stx t4
@char:  ldy #0
        lda (src),y
        bne *+5
        jmp @done
        sec
        sbc #$20
        asl a                   ; $20-$5F * 8
        rol ptr+1
        asl a
        rol ptr+1
        asl a
        rol ptr+1
        clc
        adc #<font
        sta ptr
        lda ptr+1
        and #7
        adc #>font
        sta ptr+1
        lda line
        pha
        ldy #0
@prow:  sty t3                  ; font row
        lda (ptr),y
        lsr a                   ; bit 0 of the glyph is blank
        sta t2
        lda #7                  ; each font row is 7 lines tall
        sta t1
@ln:    ldx line
        lda rowlo,x
        clc
        adc t4
        sta scr
        lda rowhi,x
        sta scr+1
        lda t2
        sta t0
        ldx t3
        ldy #0
@px:    lsr t0
        bcc @off
        lda t1                  ; the bottom line of each block is the dark edge
        cmp #1
        beq @edge
        tya
        clc
        adc t4
        lsr a                   ; colours need opposite bytes in odd columns
        lda gradev,x
        bcc :+
        lda gradod,x
:       jmp @put
@edge:  lda #$80
@put:   sta (scr),y
@off:   iny
        cpy #5
        bne @px
        inc line
        dec t1
        bne @ln
        ldy t3
        iny
        cpy #7
        bne @prow
        pla
        sta line
        lda t4
        clc
        adc #6
        sta t4
        inc src
        beq *+5
        jmp @char
        inc src+1
        beq *+5
        jmp @char
@done:  rts
gradev: .byte $FF,$FF,$AA,$AA,$AA,$D5,$D5   ; white, orange, blue
gradod: .byte $FF,$FF,$D5,$D5,$D5,$AA,$AA
s_bomber: .byte "BOMBER",0
s_man:    .byte "MAN",0
s_press:  .byte "PRESS A KEY TO START",0
s_help1:  .byte "ARROWS MOVE   W CHANGES WEAPON",0
s_help2:  .byte "OPEN-APPLE JUMPS  SOLID FIRES",0

undim:  lda #$FF
        ldx #5
:       sta dimmask,x
        sta dimmask2,x
        dex
        bpl :-
        rts
dim:    ldx #5                  ; beaten bosses are shown through a dark mesh
:       lda dimpat,x
        sta dimmask,x
        lda #$80
        sta dimmask2,x
        dex
        bpl :-
        rts
dimpat: .byte $B3,$E6,$CC,$99,$B3,$E6

; ---- stage select ----
; cells 0-8 left to right, top to bottom; 4 is the hero
cellx:  .byte 2,16,30, 2,16,30, 2,16,30
celly:  .byte 14,14,14, 74,74,74, 134,134,134
cellboss: .byte 0,1,2,3,8,4,5,6,7

select: jsr clear
        jsr graphics
        ldx #$FF
        txs
        lda #8
        sta weapon
        lda #3
        sta lives
        lda #0
        sta inboss
        say 14, 2, 0, s_select
        jsr backdrop
        lda #8
        sta t3
@cell:  jsr drawcell
        dec t3
        bpl @cell
        jsr allbeaten
        bne :+
        jmp ending
:       lda #4
        sta cursor
        sethook selhook
        lda #0
        sta blink
        jsr selbox
        jsr waitbtn
        song SONG_SELECT, 0
@key:   pha
        lda #0                  ; plain frame on the cell we may leave
        jsr boxcolor
        pla
        cmp #27
        bne :+
        jmp title
:       cmp #13
        beq @pick
        cmp #' '
        beq @pick
        ldx cursor
        cmp #8
        beq @left
        cmp #21
        beq @right
        cmp #11
        beq @up
        cmp #10
        bne @resume
        cpx #6                  ; down
        bcs @resume
        inx
        inx
        inx
        bne @moved
@left:  lda col3,x
        beq @resume
        dex
        jmp @moved
@right: lda col3,x
        cmp #2
        beq @resume
        inx
        bne @moved
@up:    cpx #3
        bcc @resume
        dex
        dex
        dex
@moved: stx cursor
@resume:
        jsr selbox
        lda #0
        sta blink
        jsr resumesong
        jmp @key
@pick:  ldx cursor
        lda cellboss,x
        cmp #8
        beq @resume             ; the middle cell is only the hero
        tax
        lda beaten,x
        bne @resume
        stx stage
        jmp intro
waitbtn:                        ; wait for both buttons to be let go, forget old keys
        lda OAPPLE
        ora SAPPLE
        bmi waitbtn
        sta STROBE
        rts
col3:   .byte 0,1,2,0,1,2,0,1,2

allbeaten:                      ; Z set if every boss is beaten
        ldx #7
:       lda beaten,x
        beq @no
        dex
        bpl :-
        lda #0
        rts
@no:    lda #1
        rts

; thin circuit lines behind the cells
backdrop:
        ldx #36
        jsr @h
        ldx #96
        jsr @h
        ldx #156
@h:     stx t1
        ldy #39
        jsr hline
        lda t1
        clc
        adc #4
        tax
        ldy #39
hline:  lda rowlo,x             ; blue line on row X, columns 0-Y
        sta scr
        lda rowhi,x
        sta scr+1
:       tya
        lsr a
        lda #$D5
        bcc :+
        lda #$AA
:       sta (scr),y
        dey
        bpl :--
        rts

; portrait, frame and name of cell t3
drawcell:
        ldx t3
        lda celly,x             ; black panel behind the portrait
        sta ry
        lda cellx,x
        sta rx
        lda #48
        sta rh
        ldx ry
@clr:   lda rowlo,x
        clc
        adc rx
        sta scr
        lda rowhi,x
        sta scr+1
        ldy #7
        lda #0
:       sta (scr),y
        dey
        bpl :-
        inx
        dec rh
        bne @clr
        ldx t3
        lda cellx,x
        clc
        adc #1
        sta col
        lda celly,x
        clc
        adc #4
        sta line
        jsr undim
        ldx t3
        lda cellboss,x
        cmp #8
        beq :+
        tax
        lda beaten,x
        beq :+
        jsr dim
:       ldx t3
        ldy cellboss,x
        lda #<portraits         ; + 120 * boss
        sta src
        lda #>portraits
        sta src+1
        cpy #0
        beq @pic
:       lda src
        clc
        adc #120
        sta src
        bcc :+
        inc src+1
:       dey
        bne :--
@pic:   lda #6
        sta wid
        lda #20
        sta rowsl
        jsr picture
        lda t3
        sta cursor
        lda #0
        jsr boxcolor
        ldx t3
        lda cellboss,x
        cmp #8
        beq @ret
        tax
        lda bossname_len,x      ; centre the name under the 8-byte cell
        lsr a
        eor #$FF
        sec
        adc #4
        ldy t3
        clc
        adc cellx,y
        sta col
        lda celly,y
        clc
        adc #49
        sta line
        lda #0
        sta hue
        ldy bossname_hi,x
        lda bossname_lo,x
        jsr print
@ret:   rts

; frame around the cursor cell: A = 0 plain blue, else bright
boxcolor:
        sta t2
        ldx cursor
        lda cellx,x
        sta rx
        lda celly,x
        tax
        jsr @bar
        jsr @bar
        lda #44
        sta t1
@side:  lda rowlo,x
        clc
        adc rx
        sta scr
        lda rowhi,x
        sta scr+1
        ldy #0
        lda t2
        beq :+
        lda #$87                ; bright sides
        sta (scr),y
        lda #$F0
        bne @r
:       lda #$81
        sta (scr),y
        lda #$A0
@r:     ldy #7
        sta (scr),y
        inx
        dec t1
        bne @side
        jsr @bar
@bar:   lda rowlo,x
        clc
        adc rx
        sta scr
        lda rowhi,x
        sta scr+1
        ldy #7
@b:     lda t2
        bne :+
        tya
        lsr a
        lda #$D5
        bcc :+
        lda #$AA
:       sta (scr),y
        dey
        bpl @b
        inx
        rts
selbox: lda #$FF
        jmp boxcolor

; flash the box: called every tick, so only redraw on every eighth
selhook:
        inc blink
        lda blink
        and #7
        bne @no
        lda blink
        and #8
        beq :+
        lda #0
        jmp boxcolor
:       lda #$FF
        jmp boxcolor
@no:    rts
s_select: .byte "STAGE SELECT",0

; ---- boss introduction ----
intro:  lda STROBE
        jsr clear
        jsr stars
        ldx #0
        jsr band
        jsr clearobjs
        lda #1                  ; the boss drops into the middle of the band
        sta o_on+1
        lda #64
        sta o_x+1
        lda #20
        sta o_y+1
        jsr bosssprite
        lda #0
        sta hurt
        sta sfxn
        lda #SFX_JUMP
        jsr sfx
@drop:  ldx #1
        jsr drawobj
        jsr sfxframe
        jsr poll
        jsr waitframe
        lda o_y+1
        clc
        adc #4
        sta o_y+1
        cmp #96
        bcc @drop
        lda #0
        sta blink
        sethook introhook
        song SONG_INTRO, 1
        jmp startstage
introhook:                      ; type the name, a letter every eight ticks
        inc blink
        lda blink
        sec
        sbc #48
        bcc @no
        sta t0
        and #7
        bne @no
        lda t0
        lsr a
        lsr a
        lsr a
        tay
        ldx stage
        cmp bossname_len,x
        bcs @no
        lda bossname_lo,x
        sta src
        lda bossname_hi,x
        sta src+1
        lda #0
        sta hue
        lda bossname_len,x
        lsr a
        eor #$FF
        sec
        adc #20
        sta t1
        tya
        clc
        adc t1
        sta col
        lda #126
        sta line
        lda (src),y
        jmp putc
@no:    rts

; two bright bars across the screen, on both pages
band:   ldx #66
        jsr @two
        ldx #142
@two:   jsr @one
@one:   ldy #39
        jsr hline
        lda scr+1
        eor #$60
        sta scr+1
        ldy #39
:       tya
        lsr a
        lda #$D5
        bcc :+
        lda #$AA
:       sta (scr),y
        dey
        bpl :--
        inx
        rts

stars:  lda #70                 ; scattered stars on both pages
        sta t1
@s:     jsr rand
        cmp #192
        bcs @s
        cmp #60
        bcc @ok
        cmp #150
        bcc @s
@ok:    tax
@c:     jsr rand
        and #63
        cmp #40
        bcs @c
        tay
        lda rowlo,x
        sta scr
        lda rowhi,x
        sta scr+1
        lda #$18
        sta (scr),y
        lda scr+1
        eor #$60
        sta scr+1
        lda #$18
        sta (scr),y
        dec t1
        bne @s
        rts

; ---- after the boss ----
victory:
        jsr clear
        ldx stage
        lda #1
        sta beaten,x
        say 15, 40, 0, s_got
        ldx stage
        lda weapname_len,x
        lsr a
        eor #$FF
        sec
        adc #20
        sta col
        lda #64
        sta line
        lda #$80
        sta hue
        lda weapname_lo,x
        ldy weapname_hi,x
        jsr print
        say 6, 150, 0, s_use
        lda #17
        sta col
        lda #92
        sta line
        jsr heroface
        sethook nohook
        song SONG_VICTORY, 1
        jmp select
heroface:
        lda #<(portraits+8*120)
        sta src
        lda #>(portraits+8*120)
        sta src+1
        jsr undim
        lda #6
        sta wid
        lda #20
        sta rowsl
        jmp picture

gameover:
        jsr clear
        say 15, 90, $80, s_over
        sethook nohook
        song SONG_GAMEOVER, 1
        jmp select

ending: jsr clear
        say 12, 30, $80, s_end1
        say 5, 120, 0, s_end2
        say 7, 136, 0, s_end3
        lda #17
        sta col
        lda #60
        sta line
        jsr heroface
        sethook nohook
        jsr waitbtn
        song SONG_TITLE, 0
        jmp start
s_got:  .byte "YOU GOT THE",0
s_use:  .byte "PRESS W IN A STAGE TO USE IT",0
s_over: .byte "GAME OVER",0
s_end1: .byte "CONGRATULATIONS!",0
s_end2: .byte "ALL EIGHT ROBOTS ARE SCRAP.",0
s_end3: .byte "BOMBER MAN SAVED THE DAY!",0
