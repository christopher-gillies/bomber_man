; ---- sound: one-bit speaker, two tone voices plus drums, and sound effects ----

TICKN   = 230                   ; tone loop passes per tick (about 1/60 second)

; Play one tick. Each voice is a 16-bit phase whose output is high while the top byte is
; below its duty; the speaker flips whenever the combined parity of both voices changes.
; Every pass takes 71 cycles (note_lo/note_hi in gen.py depend on that).
tone:   ldx #TICKN
toneloop:
        clc                     ; 2
        lda p1                  ; 3
i1l:    adc #0                  ; 2
        sta p1                  ; 3
        lda p1+1                ; 3
i1h:    adc #0                  ; 2
        sta p1+1                ; 3
d1:     cmp #0                  ; 2
        lda #0                  ; 2
        rol a                   ; 2
        sta par                 ; 3
        clc                     ; 2
        lda p2                  ; 3
i2l:    adc #0                  ; 2
        sta p2                  ; 3
        lda p2+1                ; 3
i2h:    adc #0                  ; 2
        sta p2+1                ; 3
d2:     cmp #0                  ; 2
        lda par                 ; 3
        adc #0                  ; 2
        and #1                  ; 2
        cmp last                ; 3
        beq @same               ; 2 / 3
        sta last                ; 3
        sta SPKR                ; 4
        dex                     ; 2
        bne toneloop            ; 3
        rts
@same:  nop                     ; keep both paths the same length
        nop
        nop
        dex
        bne toneloop
        rts

envlead:  .byte 120,104,92,84,76,70,64,60,56,52,48,44,42,40,38,36
envbass:  .byte 128,112,92,72,56,44,36,30,26,22,20,18,16,14,12,10

; Play song A until it ends or a key is pressed. Returns the key in A (0 = ended).
; (hook) is called once per tick and must be quick. nokeys = 1 ignores the keyboard.
playsong:
        tax
        lda song_lo,x
        sta sp_ord
        lda song_hi,x
        sta sp_ord+1
        ldy #0
        lda (sp_ord),y
        sta speed
        iny
        lda (sp_ord),y
        sta loops
        lda #0
        sta lnote
        sta bnote
        sta last
nextpass:
        ldy #2                  ; Y walks the order list
nextbar:
        lda (sp_ord),y
        cmp #$FF
        bne :+
        lda loops
        bne nextpass
        lda #0
        rts
:       ldx #0
:       lda (sp_ord),y          ; three pattern pointers: lead, bass, drums
        jsr patptr
        sta sp_l+1,x
        lda t0
        sta sp_l,x
        iny
        inx
        inx
        cpx #6
        bne :-
        sty ordi
        lda #0
        sta row
nextrow:
        ldy row
        lda (sp_l),y
        beq :+
        sta lnote
        lda #0
        sta lenv
:       lda (sp_b),y
        beq :+
        sta bnote
        lda #0
        sta benv
:       lda (sp_d),y
        sta drum
        lda #0
        sta tick
nexttick:
        jsr setvoices
        lda tick
        bne @tone
        lda drum
        beq @tone
        jsr playdrum
        jmp @after
@tone:  jsr tone
@after: jsr callhook
        lda nokeys
        bne resumesong
        lda KBD
        bmi @key
        lda OAPPLE
        ora SAPPLE
        bpl resumesong
        lda #13                 ; either button counts as Return
        rts
@key:   sta STROBE
        and #$7F
        rts
resumesong:                     ; call this to carry on after a key
        inc tick
        lda tick
        cmp speed
        bne nexttick
        inc row
        lda row
        cmp #16
        bne nextrow
        ldy ordi
        jmp nextbar
callhook:
        jmp (hook)
nohook: rts

patptr: sta t0                  ; A -> patterns + A*16, low byte in t0, high in A
        lda #0
        asl t0
        rol a
        asl t0
        rol a
        asl t0
        rol a
        asl t0
        rol a
        pha
        lda t0
        clc
        adc #<patterns
        sta t0
        pla
        adc #>patterns
        rts

; work out pitch and duty of both voices for this tick
setvoices:
        lda lnote
        cmp #2
        bcs :+
        lda #0
        sta d1+1
        jmp @bass
:       bpl @plain
        and #$7F
        tax
        lda lenv                ; shimmer: every other tick an octave up
        lsr a
        bcc @set
        txa
        clc
        adc #12
@plain: tax
@set:   lda note_hi,x
        sta i1h+1
        ldy lenv
        cpy #10                 ; vibrato once a note has been held for a while
        lda note_lo,x
        bcc :+
        tya
        and #4
        beq @flat
        lda note_lo,x
        clc
        adc #16
        bcc :+
        inc i1h+1
        bcs :+
@flat:  lda note_lo,x
:       sta i1l+1
        cpy #15
        bcs :+
        inc lenv
:       lda envlead,y
        sta d1+1
@bass:  ldx bnote
        cpx #2
        bcs :+
        lda #0
        sta d2+1
        rts
:       lda note_lo,x
        sta i2l+1
        lda note_hi,x
        sta i2h+1
        ldy benv
        cpy #15
        bcs :+
        inc benv
:       lda envbass,y
        sta d2+1
        rts

; drums take the place of one tone tick, so they must last about as long
playdrum:
        cmp #1
        beq @kick
        cmp #2
        beq @hat
        ldy #56                 ; snare: noise
@noise: jsr rand
        and #$3F
        ora #$10
        tax
:       dex
        bne :-
        bit SPKR
        dey
        bne @noise
        rts
@hat:   ldy #22                 ; hat: a very short hiss, then the tone goes on
:       jsr rand
        lsr a
        bcc @no
        bit SPKR
@no:    dey
        bne :-
        ldx #216
        jmp toneloop
@kick:  ldy #10                 ; kick: falling pitch
        sty t0
@k:     ldy t0
:       ldx #20
:       dex
        bne :-
        dey
        bne :--
        bit SPKR
        lda t0
        clc
        adc #2
        sta t0
        cmp #28
        bcc @k
        rts

; ---- sound effects: a few milliseconds per game frame ----
; A = effect
SFX_SHOT = 0
SFX_HIT = 1
SFX_JUMP = 2
SFX_BOOM = 3
SFX_HURT = 4
SFX_PICK = 5
sfx:    tay
        lda fx_n,y
        sta sfxn
        lda fx_p,y
        sta sfxp
        lda fx_d,y
        sta sfxd
        lda fx_k,y
        sta sfxk
        rts
fx_n:   .byte 4,3,5,12,8,4             ; frames
fx_p:   .byte 20,60,90,120,50,70       ; starting period
fx_d:   .byte 14,<-10,<-9,8,16,<-12    ; period change per frame
fx_k:   .byte 0,1,0,1,0,0              ; 1 = noise

sfxframe:
        lda sfxn
        beq @done
        dec sfxn
        lda sfxp
        clc
        adc sfxd
        sta sfxp
        ldy #3                  ; about 4 ms in all
@part:  lda #255
        sta t0
@cyc:   lda sfxk
        beq @pure
        jsr rand
        and #$7F
        ora #$08
        bne @dly
@pure:  lda sfxp
@dly:   sta t1
        tax
:       dex
        bne :-
        bit SPKR
        lda t0
        sec
        sbc t1
        sta t0
        bcs @cyc
        dey
        bne @part
@done:  rts
