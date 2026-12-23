; ---- the action ----

GRAV    = $A0                   ; gravity, 1/256 line per frame per frame
K_WALK  = 1                     ; monster kinds (o_on)
K_FLY   = 2
K_TURRET = 3
K_BOOM  = 4

startstage:
        jsr clear
        lda #0
        sta room
        sta inboss
        sta kills
        lda #MAXHP
        sta o_hp

enterroom:
        jsr clearobjs
        lda stage
        asl a
        asl a
        ora room
        tax
        lda stage_rooms,x
        jsr loadroom
        ldy #0                  ; monsters
        ldx #2
@foe:   lda (ptr2),y
        beq @done
        sta o_on,x
        iny
        lda (ptr2),y
        sta o_x,x
        iny
        lda (ptr2),y
        sta o_y,x
        iny
        lda #1
        sta o_hp,x
        lda o_on,x
        cmp #K_TURRET
        bne :+
        lda #3
        sta o_hp,x
:       cmp #K_WALK
        bne :+
        lda #2
        sta o_hp,x
:       lda #$FF                ; heading left
        sta o_vx,x
        lda #$80
        sta o_vxf,x
        inx
        cpx #5
        bne @foe
@done:  lda #3
        sta o_x
        lda #136
        sta o_y
        lda #1
        sta o_on
        lda #0
        sta face
        sta kdir
        sta hurt
        sta shoot
        sta event
        sta vbls
        sta sfxn
        lda room
        cmp #3
        bne :+
        jsr spawnboss
:       jsr hud

gameloop:
        jsr input
        jsr hero
        jsr monsters
        lda inboss
        beq :+
        jsr boss
:       jsr shots
        jsr poll
        jsr collide
        jsr poll
        ldx #1                  ; draw: boss and monsters, hero, then shots
:       jsr drawobj
        jsr poll
        ldx objx
        inx
        cpx #5
        bne :-
        ldx #0
        jsr drawobj
        ldx #5
:       jsr drawobj
        ldx objx
        inx
        cpx #NOBJ
        bne :-
        jsr poll
        jsr sfxframe
        jsr waitframe
        lda event
        beq gameloop
        cmp #1
        bne :+
        inc room
        jmp enterroom
:       cmp #2
        beq died
        cmp #3
        bne :+
        jmp victory
:       jmp select

died:   lda #SFX_BOOM
        jsr sfx
        lda #0
        sta hurt
        lda o_y                 ; keep the explosion on the screen
        cmp #160
        bcc :+
        lda #160
        sta o_y
:       lda #30
        sta t4
@fr:    lda t4
        and #4
        beq :+
        lda #1
:       clc
        adc #SP_BOOM1
        sta o_spr
        ldx #0
        jsr drawobj
        jsr sfxframe
        jsr waitframe
        dec t4
        bne @fr
        dec lives
        bne :+
        jmp gameover
:       lda #MAXHP
        sta o_hp
        jmp enterroom

clearobjs:
        ldx #NOBJ-1
        lda #0
:       sta o_on,x
        sta d_on,x
        sta o_xf,x
        sta o_yf,x
        sta o_vx,x
        sta o_vxf,x
        sta o_vy,x
        sta o_vyf,x
        sta o_t,x
        sta o_g,x
        dex
        bpl :-
        rts

; ---- controls ----
input:  lda #0
        sta jump
        sta fire
        lda KBD
        bpl @held
        sta STROBE
        and #$7F
        cmp #'a'
        bcc :+
        and #$DF
:       cmp #8
        beq @l
        cmp #'A'
        beq @l
        cmp #21
        beq @r
        cmp #'D'
        beq @r
        cmp #' '
        bne :+
        lda #$40                ; jump from the space bar: always full height
        sta jump
        bne @held
:       cmp #'F'
        bne :+
        sta fire
:       cmp #'W'
        bne :+
        jsr nextweapon
        jmp @held
:       cmp #'J'
        bne :+
        lda stick
        eor #1
        sta stick
:       cmp #27
        bne :+
        lda #4
        sta event
:       cmp #'P'
        bne @held
:       lda KBD                 ; paused until the next key
        bpl :-
        sta STROBE
        bmi @held
@l:     lda #1
        bne :+
@r:     lda #2
:       sta kdir
@held:  lda STROBE              ; bit 7: some key is still down
        bmi :+
        lda kdir
        sta dirn                ; a quick tap still counts for one frame
        lda #0
        sta kdir
        beq @btn
:       lda kdir
        sta dirn
@btn:   lda stick
        beq @b
        ldx #0
        jsr $FB1E               ; PREAD
        lda #0
        cpy #80
        bcs :+
        lda #1
:       cpy #176
        bcc :+
        lda #2
:       sta dirn
@b:     lda OAPPLE
        and #$80
        cmp btnj
        beq :+
        sta btnj
        ora jump
        sta jump
:       lda SAPPLE
        and #$80
        cmp btnf
        beq :+
        sta btnf
        ora fire
        sta fire
:       rts

nextweapon:
        ldx weapon
@n:     inx
        cpx #9
        bne :+
        ldx #0
:       cpx #8
        beq @ok
        lda beaten,x
        beq @n
@ok:    stx weapon
        jmp hudweapon

; Is there something solid at x = A, line = Y? Carry clear = yes. Kind left in t1.
rowmul: .byte 0,20,40,60,80,100,120,140,160,180,200
solidat:
        cmp #140
        bcs @wall
        tax
        lda tiltab,x
        sta t0
        tya
        sec
        sbc #16
        bcc @none
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #11
        bcs @none
        tax
        lda rowmul,x
        adc t0
        tax
        lda map,x
        sta t1
        sec
        sbc #1
        cmp #2
        rts
@wall:  lda #1
        sta t1
        clc
        rts
@none:  lda #0
        sta t1
        sec
        rts

; add velocity to position for object X
movex:  lda o_xf,x
        clc
        adc o_vxf,x
        sta o_xf,x
        lda o_x,x
        adc o_vx,x
        sta o_x,x
        rts
movey:  lda o_yf,x
        clc
        adc o_vyf,x
        sta o_yf,x
        lda o_y,x
        adc o_vy,x
        sta o_y,x
        rts
fall:   lda o_vyf,x             ; gravity, up to 7 lines a frame
        clc
        adc #GRAV
        sta o_vyf,x
        lda o_vy,x
        adc #0
        sta o_vy,x
        bmi :+
        cmp #7
        bcc :+
        lda #7
        sta o_vy,x
        lda #0
        sta o_vyf,x
:       rts

; ---- hero ----
hero:   lda hurt
        beq :+
        dec hurt
:       lda shoot
        beq :+
        dec shoot
:       lda dirn
        bne *+5
        jmp @fire
        inc o_t
        lda o_x
        sta t2
        lda o_xf
        sta t3
        lda dirn
        cmp #1
        beq @left
        lda #0
        sta face
        lda #1
        ldy #$80
        bne @step
@left:  lda #1
        sta face
        lda #$FE
        ldy #$80
@step:  sta o_vx
        sty o_vxf
        ldx #0
        jsr movex
        lda o_x
        cmp #200                ; off the left edge
        bcs @back
        cmp #124
        bcc @side
        lda room
        cmp #3
        beq @back
        lda #1
        sta event
@back:  lda t2
        sta o_x
        lda t3
        sta o_xf
        jmp @fire
@side:  ldy #1                  ; walls: three points down the leading edge
        lda face
        bne :+
        ldy #9
:       tya
        clc
        adc o_x
        sta t4
        lda o_y
        clc
        adc #4
        tay
        lda t4
        jsr solidat
        bcc @back
        lda o_y
        clc
        adc #14
        tay
        lda t4
        jsr solidat
        bcc @back
        lda o_y
        clc
        adc #23
        tay
        lda t4
        jsr solidat
        bcc @back

@fire:  lda fire
        beq :+
        jsr throw
:       lda jump
        beq @nojump
        lda ground
        beq @nojump
        lda #$F9                ; take off at 7 lines a frame
        sta o_vy
        lda #0
        sta o_vyf
        lda #SFX_JUMP
        jsr sfx
        lda jump
        sta rising
@nojump:
        lda rising              ; letting the button go early makes a small jump
        bpl @fly
        lda btnj
        bmi @fly
        lda #0
        sta rising
        lda o_vy
        bpl @fly
        cmp #$FE
        bcs @fly
        lda #$FE
        sta o_vy
@fly:   ldx #0
        stx ground
        jsr fall
        jsr movey
        lda o_vy
        bmi @up
        lda o_y                 ; feet
        clc
        adc #24
        tay
        lda o_x
        clc
        adc #2
        jsr solidat
        bcc @land
        lda o_y
        clc
        adc #24
        tay
        lda o_x
        clc
        adc #7
        jsr solidat
        bcs @air
@land:  lda o_y
        clc
        adc #8                  ; + 24 - 16
        and #$F0
        sec
        sbc #8
        sta o_y
        lda #0
        sta o_yf
        sta o_vy
        sta o_vyf
        sta rising
        lda #1
        sta ground
        lda t1
        cmp #2
        bne @pose
        lda #4                  ; spikes
        jsr hurthero
        jmp @pose
@up:    lda o_y
        cmp #17
        bcs :+
        lda #17
        sta o_y
        bne @bonk
:       clc
        adc #2
        tay
        lda o_x
        clc
        adc #3
        jsr solidat
        bcc @bonk
        lda o_y
        clc
        adc #2
        tay
        lda o_x
        clc
        adc #6
        jsr solidat
        bcs @air
@bonk:  lda #0
        sta o_vy
        sta o_vyf
@air:   lda o_y
        cmp #160
        bcc @pose
        lda #160
        sta o_y
        lda #2                  ; fell down a hole
        sta event

@pose:  ldy #SP_P_JUMP_R
        lda ground
        beq @set
        ldy #SP_P_STAND_R
        lda dirn
        beq @set
        lda o_t
        and #4
        beq :+
        ldy #SP_P_RUN1_R
        lda o_t
        and #8
        beq @set
        ldy #SP_P_RUN2_R
:
@set:   lda shoot
        beq :+
        ldy #SP_P_SHOOT_R
:       tya
        clc
        adc face                ; the mirrored picture follows each one
        sta o_spr
        rts
        .bss
rising: .res 1                  ; bit 7 = jump button still held since take-off
        .code

throw:  ldx #5                  ; a free shot?
:       lda o_on,x
        beq @ok
        inx
        cpx #8
        bne :-
        rts
@ok:    lda face
        bne @l
        lda o_x
        clc
        adc #9
        ldy #4
        bne @put
@l:     lda o_x
        sec
        sbc #2
        bcc @no
        ldy #$FC
@put:   sta o_x,x
        tya
        sta o_vx,x
        lda o_y
        clc
        adc #11
        sta o_y,x
        lda #0
        sta o_vxf,x
        sta o_vy,x
        sta o_vyf,x
        sta o_xf,x
        sta o_g,x
        lda #1
        sta o_on,x
        ldy weapon
        lda weapspr,y
        sta o_spr,x
        lda #8
        sta shoot
        lda #SFX_SHOT
        jmp sfx
@no:    rts
weapspr: .byte SP_FIRE,SP_ICE,SP_SPARK,SP_SPARK,SP_SPARK,SP_ROCK,SP_ROCK,SP_ICE,SP_BOMB

; take A points off the hero
hurthero:
        ldx hurt
        bne @no
        sta t0
        lda o_hp
        sec
        sbc t0
        beq @dead
        bcs @ok
@dead:  lda #2
        sta event
        lda #0
@ok:    sta o_hp
        lda #45
        sta hurt
        lda #SFX_HURT
        jsr sfx
        jmp hudhp
@no:    rts

; ---- monsters ----
monsters:
        ldx #2
monloop:
        stx objx
        lda o_on,x
        beq @next
        inc o_t,x
        cmp #K_WALK
        beq walker
        cmp #K_FLY
        bne :+
        jmp flyer
:       cmp #K_TURRET
        bne :+
        jmp turret
:       lda o_t,x               ; explosion
        cmp #16
        bcc :+
        lda #0
        sta o_on,x
        beq @next
:       and #4
        beq :+
        lda #1
:       clc
        adc #SP_BOOM1
        sta o_spr,x
@next:
nextmon:
        ldx objx
        inx
        cpx #5
        bne monloop
        rts

walker: lda frame
        lsr a
        lsr a
        lsr a
        and #1
        clc
        adc #SP_WALKER1
        sta o_spr,x
        jsr movex
        lda o_x,x
        beq turn
        cmp #130
        bcs turn
        ldy #0                  ; a wall ahead, or no floor ahead?
        lda o_vx,x
        bmi :+
        ldy #7
:       tya
        clc
        adc o_x,x
        sta t4
        lda o_y,x
        clc
        adc #8
        tay
        lda t4
        jsr solidat
        bcc turn
        ldx objx
        lda o_y,x
        clc
        adc #16
        tay
        lda t4
        jsr solidat
        bcs turn
        jmp nextmon
turn:   ldx objx                ; reverse, and step back out
        lda #0
        sec
        sbc o_vxf,x
        sta o_vxf,x
        lda #0
        sbc o_vx,x
        sta o_vx,x
        jsr movex
        jmp nextmon

flyer:  lda frame
        lsr a
        lsr a
        and #1
        clc
        adc #SP_FLYER1
        sta o_spr,x
        jsr movex
        lda o_t,x
        lsr a
        bcs @edge
        and #$10
        beq :+
        dec o_y,x
        dec o_y,x
:       inc o_y,x
@edge:  lda o_x,x
        beq turn
        cmp #130
        bcs turn
        jmp nextmon

turret: ldy #SP_TURRET2
        lda o_t,x
        and #63
        cmp #24
        bcs :+
        ldy #SP_TURRET1
:       pha
        tya
        sta o_spr,x
        pla
        cmp #12
        bne @no
        lda o_y,x
        clc
        adc #4
        sta t1
        lda o_x,x
        clc
        adc #2
        sta t0
        lda #0
        sta t3
        ldy #2                  ; towards the hero
        lda o_x
        cmp o_x,x
        bcs :+
        ldy #$FE
:       sty t2
        lda #SP_SPARK
        jsr enemyshot
@no:    jmp nextmon

; enemy shot: t0,t1 = position, t2,t3 = velocity, A = picture. X = slot used, C set if none.
enemyshot:
        ldx #8
:       ldy o_on,x
        beq @ok
        inx
        cpx #NOBJ
        bne :-
        rts                     ; carry set by cpx
@ok:    sta o_spr,x
        lda t0
        sta o_x,x
        lda t1
        sta o_y,x
        lda t2
        sta o_vx,x
        lda t3
        sta o_vy,x
        lda #0
        sta o_vxf,x
        sta o_vyf,x
        sta o_xf,x
        sta o_yf,x
        sta o_g,x
        lda #1
        sta o_on,x
        clc
        rts

; ---- shots of both sides ----
shots:  ldx #5
@loop:  stx objx
        lda o_on,x
        beq @next
        lda o_g,x
        beq :+
        jsr fall
:       jsr movex
        jsr movey
        lda o_x,x
        cmp #133
        bcs @off
        lda o_y,x
        cmp #17
        bcc @off
        cmp #184
        bcs @off
        clc
        adc #3
        tay
        lda o_x,x
        clc
        adc #1
        jsr solidat
        bcs @next
        ldx objx
@off:   lda #0
        sta o_on,x
@next:  ldx objx
        inx
        cpx #NOBJ
        bne @loop
        rts

; ---- collisions ----
; do objects X and Y overlap? Carry set = yes. (o_w is in bytes, so use picture sizes.)
kindw:  .byte 9,13,6,6,6,3,3,3,3,3,3,3
kindh:  .byte 23,27,15,15,15,5,5,5,5,5,5,5
overlap:
        lda o_x,x
        clc
        adc kindw,x
        cmp o_x,y
        bcc @no
        lda o_x,y
        clc
        adc kindw,y
        cmp o_x,x
        bcc @no
        lda o_y,x
        clc
        adc kindh,x
        cmp o_y,y
        bcc @no
        lda o_y,y
        clc
        adc kindh,y
        cmp o_y,x
@no:    rts

collide:
        ldx #5                  ; hero shots against monsters and boss
@shot:  lda o_on,x
        beq @nshot
        ldy #1
@foe:   lda o_on,y
        beq @nfoe
        cmp #K_BOOM
        beq @nfoe
        jsr overlap
        bcc @nfoe
        lda #0
        sta o_on,x
        stx t4
        jsr hitfoe
        ldx t4
        jmp @nshot
@nfoe:  iny
        cpy #5
        bne @foe
@nshot: inx
        cpx #8
        bne @shot

        lda hurt
        bne @done
        ldx #0                  ; everything dangerous against the hero
        ldy #1
@bad:   cpy #5
        bne :+
        ldy #8
:       lda o_on,y
        beq @nbad
        cmp #K_BOOM
        beq @nbad
        jsr overlap
        bcc @nbad
        cpy #8
        bcc @touch
        lda #0
        sta o_on,y
        lda #2
        jmp hurthero
@touch: lda #3
        jmp hurthero
@nbad:  iny
        cpy #NOBJ
        bne @bad
@done:  rts

; hero shot hits object Y
hitfoe: cpy #1
        beq hitboss
        lda o_hp,y
        sec
        sbc #1
        sta o_hp,y
        beq @kill
        lda #SFX_HIT
        jmp sfx
@kill:  lda #K_BOOM
        sta o_on,y
        lda #0
        sta o_t,y
        inc kills               ; every third one gives some energy back
        lda kills
        cmp #3
        bne @boom
        lda #0
        sta kills
        lda o_hp
        clc
        adc #4
        cmp #MAXHP
        bcc :+
        lda #MAXHP
:       sta o_hp
        jsr hudhp
        lda #SFX_PICK
        jmp sfx
@boom:  lda #SFX_BOOM
        jmp sfx

hitboss:
        lda ai
        cmp #$FF
        beq @no
        lda o_t+1               ; just hit: this shot bounces off
        bne @no
        ldx #1                  ; damage: 1, or 4 with the weapon this boss fears
        lda weapon
        clc
        adc #1
        and #7
        cmp stage
        bne :+
        lda weapon
        cmp #8
        beq :+
        ldx #4
:       stx t0
        lda o_hp+1
        sec
        sbc t0
        beq @dead
        bcc @dead
        sta o_hp+1
        lda #16
        sta o_t+1
        jsr hudboss
        lda #SFX_HIT
        jmp sfx
@dead:  lda #0
        sta o_hp+1
        jsr hudboss
        lda #$FF
        sta ai
        lda #60
        sta ait
        ldx #11                 ; clear the air
        lda #0
:       sta o_on,x
        dex
        cpx #7
        bne :-
        lda #SFX_BOOM
        jmp sfx
@no:    rts

; ---- bosses ----
style:  .byte 0,3,1,1,3,0,2,2   ; 0 jumps, 1 dashes, 2 floats, 3 hops and spreads
ammo:   .byte 1,2,0,0,1,3,3,4   ; 0 straight, 1 lobbed, 2 spread, 3 falling rocks, 4 aimed
ammospr: .byte SP_FIRE,SP_ICE,SP_SPARK,SP_SPARK,SP_SPARK,SP_ROCK,SP_ROCK,SP_SPARK

spawnboss:
        lda #1
        sta o_on+1
        sta inboss
        lda #104
        sta o_x+1
        lda #FLOOR-28
        sta o_y+1
        lda #MAXHP
        sta o_hp+1
        lda #0
        sta ai
        lda #45
        sta ait
bosssprite:                     ; picture for the way it faces and what it is doing
        lda stage
        asl a
        asl a
        sta t0
        lda o_x+1
        cmp o_x
        bcs :+
        inc t0
:       lda o_vx+1              ; second pose while moving fast or in the air
        ora o_vy+1
        beq :+
        inc t0
        inc t0
:       ldy t0
        lda boss_spr,y
        sta o_spr+1
        rts

boss:   lda ai
        cmp #$FF
        bne @alive
        dec ait                 ; dying: explosions all over it
        bne :+
        lda #3
        sta event
        rts
:       lda ait
        and #7
        bne @flash
        jsr rand
        pha
        and #1
        clc
        adc #2
        tax
        pla
        lsr a
        and #7
        adc o_x+1
        sta o_x,x
        lda seed
        and #15
        clc
        adc o_y+1
        cmp #174
        bcc :+
        lda #174
:       sta o_y,x
        lda #K_BOOM
        sta o_on,x
        lda #0
        sta o_t,x
        lda #SFX_BOOM
        jsr sfx
@flash: lda ait
        and #2
        sta o_on+1
        cmp #0
        beq :+
        lda #1
        sta o_on+1
:       rts

@alive: lda o_t+1
        beq :+
        dec o_t+1
:       ldx stage
        lda style,x
        cmp #2
        bne :+
        jmp floater
:       cmp #1
        bne :+
        jmp dasher
:       cmp #3
        beq hopper

; jumps at the hero, attacking as it lands
jumper: lda ai
        bne inair
        dec ait
        bne done2
        lda #$F8
        ldy #1                  ; leap 1.25 pixels a frame
        ldx #$40
        jmp leap
hopper: lda ai
        bne inair
        dec ait
        bne done2
        lda #$FA
        ldy #0
        ldx #$80
leap:   sta o_vy+1
        lda #0
        sta o_vyf+1
        jsr towards
        lda #1
        sta ai
        lda #SFX_JUMP
        jsr sfx
done2:  jmp bosssprite
inair:  ldx #1
        jsr fall
        jsr movex
        jsr movey
        jsr keepin
        lda o_vy+1
        bmi done2
        lda o_y+1
        cmp #FLOOR-28
        bcc done2
        jsr stand
        lda #28
        sta ait
        jsr attack
        jmp bosssprite

stand:  lda #FLOOR-28
        sta o_y+1
        lda #0
        sta o_yf+1
        sta o_vy+1
        sta o_vyf+1
        sta o_vx+1
        sta o_vxf+1
        sta ai
        rts

; set speed Y.X towards the hero
towards:
        lda o_x
        cmp o_x+1
        bcc @l
        sty o_vx+1
        stx o_vxf+1
        rts
@l:     stx t0
        sty t1
        lda #0
        sec
        sbc t0
        sta o_vxf+1
        lda #0
        sbc t1
        sta o_vx+1
        rts

; stay between the walls; carry set if one was touched
keepin: lda o_x+1
        cmp #8
        bcc @lo
        cmp #118
        bcc @ok
        lda #117
        bne @fix
@lo:    lda #8
@fix:   sta o_x+1
        sec
        rts
@ok:    clc
        rts

; shoots twice, then charges across the room
dasher: lda ai
        bne @run
        dec ait
        beq @go
        lda ait
        cmp #36
        beq @shoot
        cmp #20
        beq @shoot
        jmp bosssprite
@shoot: jsr attack
        jmp bosssprite
@go:    ldy #2
        ldx #$80
        jsr towards
        lda #1
        sta ai
        lda #SFX_HURT
        jsr sfx
        jmp bosssprite
@run:   ldx #1
        jsr movex
        jsr keepin
        bcc :+
        jsr stand
        lda #50
        sta ait
:       jmp bosssprite

; drifts from side to side, swooping up and down
floater:
        lda ai
        bne :+
        lda #$FF                ; start by going left and up
        sta o_vx+1
        sta o_vy+1
        lda #1
        sta ai
:       ldx #1
        jsr movex
        jsr movey
        jsr keepin
        bcc :+
        lda #0
        sec
        sbc o_vx+1
        sta o_vx+1
:       lda o_y+1
        cmp #60
        bcs :+
        lda #1
        sta o_vy+1
:       cmp #FLOOR-28
        bcc :+
        lda #$FF
        sta o_vy+1
:       dec ait
        bne :+
        lda #45
        sta ait
        jsr attack
:       jmp bosssprite

; ---- boss attacks ----
attack: lda #SFX_SHOT
        jsr sfx
        lda o_x+1
        clc
        adc #5
        sta t0
        lda o_y+1
        clc
        adc #14
        sta t1
        lda #0
        sta t3
        ldy #2                  ; towards the hero
        lda o_x
        cmp o_x+1
        bcs :+
        ldy #$FE
:       sty t2
        ldx stage
        ldy ammospr,x
        sty t4
        lda ammo,x
        beq @one
        cmp #1
        beq @lob
        cmp #2
        beq @spread
        cmp #3
        beq @rocks
        lda o_y                 ; aimed: also up or down a little
        cmp o_y+1
        beq @one
        bcc @one
        lda #1
        sta t3
@one:   lda t4
        jmp enemyshot
@lob:   lda #$FA
        sta t3
        jsr @one
        bcs @ret
        inc o_g,x
        lda #$FB                ; and a shorter one
        sta t3
        lda t2
        asl a                   ; sign of the speed
        lda #1
        bcc :+
        lda #$FF
:       sta t2
        jsr @one
        bcs @ret
        inc o_g,x
@ret:   rts
@spread:
        jsr @one
        dec t3
        jsr @one
        dec t3
        jmp @one
@rocks: lda #3
        sta t3                  ; speed, and how many
        sta wid
        lda #0
        sta t2
        lda #18
        sta t1
@rock:  jsr rand
        jsr rand
        and #63
        asl a
        cmp #112
        bcc :+
        sbc #40
:       adc #9
        sta t0
        jsr @one
        dec wid
        bne @rock
        rts

; ---- status line ----
hud:    lda #0
        sta hue
        say 1, 4, 0, s_hp
        lda #35
        sta col
        lda #4
        sta line
        lda #'X'
        jsr putc
        lda lives
        ora #'0'
        jsr putc
        lda inboss
        beq :+
        say 24, 4, $80, s_vs
        jsr hudboss
:       jsr hudhp
hudweapon:
        lda #13
        sta col
        lda #4
        sta line
        lda #0
        sta hue
        lda #<s_blank
        ldy #>s_blank
        jsr print
        lda #13
        sta col
        ldx weapon
        lda weapname_lo,x
        ldy weapname_hi,x
        jmp print
hudhp:  lda o_hp
        ldy #4
        bne bar
hudboss:
        lda o_hp+1
        ldy #26
; energy bar: A of 16 units at column Y
bar:    sta t2
        sty t3
        lda #5
        sta t1
@l:     ldx t1
        lda rowlo,x
        clc
        adc t3
        sta scr
        lda rowhi,x
        sta scr+1
        lda t2
        sta t0
        ldy #0
@b:     lda t0
        beq @none
        cmp #1
        beq @half
        dec t0
        dec t0
        lda #$36                ; two ticks
        bne @put
@half:  dec t0
        lda #$06
        bne @put
@none:  lda #0
@put:   sta (scr),y
        iny
        cpy #8
        bne @b
        inc t1
        lda t1
        cmp #11
        bne @l
        rts
s_hp:   .byte "HP",0
s_vs:   .byte "E",0
s_blank: .byte "          ",0
