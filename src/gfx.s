; ---- tables, text, tiles and sprites ----

maketabs:
        ldx #0                  ; line addresses for page 1 ($2000)
@line:  txa
        and #$C0                ; third of the screen -> $00/$28/$50
        lsr a
        sta t0
        lsr a
        lsr a
        ora t0
        sta t0
        txa
        and #$08                ; odd character rows start $80 further on
        beq :+
        lda #$80
:       ora t0
        sta rowlo,x
        txa
        and #$30
        lsr a
        lsr a
        lsr a
        lsr a
        sta t0
        txa
        and #7
        asl a
        asl a
        ora t0
        ora #$20
        sta rowhi,x
        inx
        cpx #192
        bne @line

        ldx #0                  ; x -> column and shift
        stx t0                  ; column
        stx t1                  ; shift
        stx t2                  ; tile column
        ldy #7
@x:     lda t0
        sta coltab,x
        lda t1
        sta shtab,x
        lda t2
        sta tiltab,x
        dey
        bne :+
        inc t2
        ldy #7
:       lda t1
        clc
        adc #2
        cmp #7
        bcc :+
        sbc #7
        inc t0
:       sta t1
        inx
        cpx #140
        bne @x

        lda #0                  ; shift tables: page s holds v<<s, then what spills over
        sta ptr
        lda #>SHTAB
        sta ptr+1
        lda #0
        sta t2                  ; shift
@shift: ldy #0
@val:   sty t0
        lda #0
        sta t1
        lda t2
        beq @put
        ldx t2
:       asl t0                  ; 7-bit bytes: bit 7 spills into the next one
        lda t0
        asl a
        rol t1
        lda t0
        and #$7F
        sta t0
        dex
        bne :-
@put:   lda t0
        sta (ptr),y
        tya
        ora #$80
        tay
        lda t1
        sta (ptr),y
        tya
        and #$7F
        tay
        iny
        bpl @val
        inc ptr+1
        inc t2
        lda t2
        cmp #7
        bne @shift
        rts

rand:   lda seed
        asl a
        bcc :+
        eor #$1D
:       sta seed
        rts

; clear both hi-res pages
clear:  lda #$20
        sta ptr+1
        lda #0
        sta ptr
        tay
        ldx #$40
:       sta (ptr),y
        iny
        bne :-
        inc ptr+1
        dex
        bne :-
        rts

graphics:
        lda $C050
        lda $C052
        lda $C054
        lda $C057
        rts

; show the clean page: copy page 2 to page 1
showbg: lda #0
        sta ptr
        sta ptr2
        lda #$40
        sta ptr+1
        lda #$20
        sta ptr2+1
        ldx #$20
        ldy #0
:       lda (ptr),y
        sta (ptr2),y
        iny
        lda (ptr),y
        sta (ptr2),y
        iny
        bne :-
        inc ptr+1
        inc ptr2+1
        dex
        bne :-
        rts

; print the zero-terminated string A/Y at col, line on page 1; hue = palette bit
print:  sta src
        sty src+1
@next:  ldy #0
        lda (src),y
        beq @done
        jsr putc
        inc src
        bne @next
        inc src+1
        bne @next
@done:  rts

putc:   sec                     ; A = ASCII
        sbc #$20
        sta ptr
        lda #0
        asl ptr
        rol a
        asl ptr
        rol a
        asl ptr
        rol a
        sta ptr+1
        lda ptr
        clc
        adc #<font
        sta ptr
        lda ptr+1
        adc #>font
        sta ptr+1
        ldx line
        ldy #0
@l:     lda rowlo,x
        clc
        adc col
        sta scr
        lda rowhi,x
        sta scr+1
        lda (ptr),y
        sta t0                  ; two dots wide, so it looks white
        lsr a
        ora t0
        ora hue
        sty t0
        ldy #0
        sta (scr),y
        ldy t0
        inx
        iny
        cpy #8
        bne @l
        inc col
        rts

; copy a picture (wid bytes x rowsl double rows) from src to col, line on page 1
picture:
        ldx line
@row:   lda rowlo,x
        clc
        adc col
        sta scr
        sta scr2
        lda rowhi,x
        sta scr+1
        lda rowhi+1,x
        sta scr2+1
        ldy wid
        dey
@b:     lda (src),y
        and dimmask,y
        sta (scr),y
        lda (src),y
        and dimmask2,y
        sta (scr2),y
        dey
        bpl @b
        lda src
        clc
        adc wid
        sta src
        bcc :+
        inc src+1
:       inx
        inx
        dec rowsl
        bne @row
        rts
dimmask:  .byte $FF,$FF,$FF,$FF,$FF,$FF
dimmask2: .byte $FF,$FF,$FF,$FF,$FF,$FF

; Count video frames. Called often enough (every few thousand cycles) not to miss one.
poll:   lda VBL
        and #$80
        cmp vst
        beq @no
        sta vst
        asl a
        bcs @no
        inc vbls
@no:    rts
; Wait until two video frames have passed since the last call: a steady 30 a second.
waitframe:
        jsr poll
        lda vbls
        cmp #2
        bcc waitframe
        lda #0
        sta vbls
        inc frame
        rts

; ---- rooms ----
; unpack room A into map and draw it on both pages; ptr2 is left at its monster list
loadroom:
        tax
        lda room_lo,x
        sta ptr2
        lda room_hi,x
        sta ptr2+1
        ldx #0
        ldy #0
@byte:  lda (ptr2),y
        sta t0
        lda #4
        sta t1
@cell:  lda t0
        and #3
        sta map,x
        lsr t0
        lsr t0
        inx
        dec t1
        bne @cell
        iny
        cpy #55
        bne @byte
        tya
        clc
        adc ptr2
        sta ptr2
        bcc :+
        inc ptr2+1
:       lda ptr2
        pha
        lda ptr2+1
        pha
        lda #16
        sta line
        ldx #0
        stx objx
@row:   lda #0
        sta col
@tile:  ldx objx
        lda map,x
        jsr drawtile
        inc objx
        lda col
        clc
        adc #2
        sta col
        cmp #40
        bne @tile
        lda line
        clc
        adc #16
        sta line
        cmp #192
        bne @row
        jsr showbg
        pla
        sta ptr2+1
        pla
        sta ptr2
        rts

; draw tile kind A at col, line on page 2
drawtile:
        cmp #0
        beq @blank
        cmp #2
        beq @spike
        tax
        lda stage               ; 16 bytes per stage
        asl a
        asl a
        asl a
        asl a
        cpx #1
        bne @deco
        clc
        adc #<solid_tiles
        sta src
        lda #>solid_tiles
        jmp @go
@deco:  clc
        adc #<deco_tiles
        sta src
        lda #>deco_tiles
@go:    adc #0
        sta src+1
        jmp @draw
@spike: lda #<spike_tile
        sta src
        lda #>spike_tile
        sta src+1
        jmp @draw
@blank: lda #<zeros
        sta src
        lda #>zeros
        sta src+1
@draw:  ldx line
        lda #0
        sta t0
@l:     lda rowlo,x
        clc
        adc col
        sta bg
        lda rowhi,x
        eor #$60
        sta bg+1
        lda t0
        and #$FE                ; two lines per row, two bytes per row
        tay
        lda (src),y
        pha
        iny
        lda (src),y
        ldy #1
        sta (bg),y
        dey
        pla
        sta (bg),y
        inx
        inc t0
        lda t0
        cmp #16
        bne @l
        rts
zeros:  .res 16, 0

; copy rx, ry, rw, rh from the clean page back to the screen
restore:
        lda rh
        beq @done
        lda rw
        beq @done
        ldx ry
@row:   lda rowlo,x
        clc
        adc rx
        sta scr
        sta bg
        lda rowhi,x
        sta scr+1
        eor #$60
        sta bg+1
        ldy rw
        dey
:       lda (bg),y
        sta (scr),y
        dey
        bpl :-
        inx
        dec rh
        bne @row
@done:  rts

; ---- sprites ----
; Bring object X on screen up to date. The new image is composed over the clean page
; in one pass and only the strips it no longer covers are erased, so nothing flickers.
drawobj:
        stx objx
        lda o_on,x
        beq @gone
        ldy o_spr,x
        lda spr_w,y
        clc
        adc #1
        sta o_w,x
        lda spr_h,y
        asl a
        sta o_h,x
        ldy o_x,x
        lda coltab,y
        sta n_col
        lda d_on,x
        beq @new
        jsr leftovers
@new:   ldx objx
        lda n_col
        sta d_col,x
        lda o_y,x
        sta d_y,x
        lda o_w,x
        sta d_w,x
        lda o_h,x
        sta d_h,x
        lda #1
        sta d_on,x
        cpx #0                  ; the hero blinks while invulnerable
        bne @vis
        lda hurt
        and #2
        beq @vis
        lda #0
        sta d_on
        jmp @whole
@vis:   jmp sprite
@gone:  lda d_on,x
        beq @ret
        lda #0
        sta d_on,x
@whole: lda d_col,x
        sta rx
        lda d_y,x
        sta ry
        lda d_w,x
        sta rw
        lda d_h,x
        sta rh
        jmp restore
@ret:   rts

leftovers:
        lda d_col,x             ; rows above or below the new position
        sta rx
        lda d_w,x
        sta rw
        lda o_y,x
        sec
        sbc d_y,x
        beq @cols
        bcc @up
        cmp d_h,x               ; moved down: uncover the top strip
        bcc :+
        lda d_h,x
:       sta rh
        lda d_y,x
        sta ry
        jsr restore
        jmp @cols
@up:    eor #$FF                ; moved up: uncover the bottom strip
        adc #1
        cmp d_h,x
        bcc :+
        lda d_h,x
:       sta rh
        lda d_y,x
        clc
        adc d_h,x
        sec
        sbc rh
        sta ry
        jsr restore
@cols:  ldx objx
        lda d_y,x
        sta ry
        lda d_h,x
        sta rh
        lda n_col
        sec
        sbc d_col,x
        beq @done
        bcc @left
        cmp d_w,x
        bcc :+
        lda d_w,x
:       sta rw
        jmp restore             ; rx is still the old column
@left:  eor #$FF
        adc #1
        cmp d_w,x
        bcc :+
        lda d_w,x
:       sta rw
        lda d_col,x
        clc
        adc d_w,x
        sec
        sbc rw
        sta rx
        jmp restore
@done:  rts

; draw object objx at o_x, o_y
sprite: ldx objx
        ldy o_x,x
        lda shtab,y
        clc
        adc #>SHTAB
        sta @lo1+2
        sta @hi1+2
        sta @lo2+2
        sta @hi2+2
        lda coltab,y
        sta rx
        lda o_y,x
        sta cury
        ldy o_spr,x
        lda spr_lo,y
        sta src
        lda spr_hi,y
        sta src+1
        lda spr_w,y
        sta wid
        lda spr_h,y
        sta rowsl
        lda spr_pal,y
        sta @pal1+1
        sta @pal2+1

@row:   ldy #0
        sty carry
@data:  lda (src),y
        tax
@lo1:   lda SHTAB,x
        ora carry
        sta dbuf,y
@hi1:   lda SHTAB+$80,x
        sta carry
        iny
        cpy wid
        bne @data
        lda carry
        sta dbuf,y
        lda src
        clc
        adc wid
        sta src
        bcc :+
        inc src+1
:       ldy #0
        sty carry
@mask:  lda (src),y
        tax
@lo2:   lda SHTAB,x
        ora carry
        eor #$FF
        sta obuf,y
@hi2:   lda SHTAB+$80,x
        sta carry
        iny
        cpy wid
        bne @mask
        lda carry
        eor #$FF
        sta obuf,y
        lda src
        clc
        adc wid
        sta src
        bcc :+
        inc src+1
:
        ldx cury
        lda rowlo,x
        clc
        adc rx
        sta scr
        sta bg
        lda rowhi,x
        sta scr+1
        eor #$60
        sta bg+1
        lda rowlo+1,x
        clc
        adc rx
        sta scr2
        sta bg2
        lda rowhi+1,x
        sta scr2+1
        eor #$60
        sta bg2+1
        inc cury
        inc cury

        ldy wid
@out:   ldx obuf,y
        inx
        beq @clear              ; nothing of the sprite in this byte
        lda (bg),y
        and obuf,y
        ora dbuf,y
        and #$7F
@pal1:  ora #$80
        sta (scr),y
        lda (bg2),y
        and obuf,y
        ora dbuf,y
        and #$7F
@pal2:  ora #$80
        sta (scr2),y
        dey
        bpl @out
        bmi @next
@clear: lda (bg),y
        sta (scr),y
        lda (bg2),y
        sta (scr2),y
        dey
        bpl @out
@next:  jsr poll
        dec rowsl
        beq :+
        jmp @row
:       rts
