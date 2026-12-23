; BOMBER MAN - an Apple IIe hi-res action game. See README.md.
        .setcpu "6502"
        .include "../build/const.inc"

KBD     = $C000
STROBE  = $C010                 ; bit 7 = a key is held down (IIe)
SPKR    = $C030
OAPPLE  = $C061                 ; also joystick button 0
SAPPLE  = $C062                 ; also joystick button 1
VBL     = $C019                 ; bit 7 clear during vertical blanking
SHTAB   = $0900                 ; 7 pages of pixel-shift tables
FLOOR   = 160                   ; top line of the floor in boss rooms
NOBJ    = 12                    ; 0 hero, 1 boss, 2-4 monsters, 5-7 hero shots, 8-11 enemy shots
MAXHP   = 16

        .zeropage
ptr:    .res 2
ptr2:   .res 2
src:    .res 2
scr:    .res 2
bg:     .res 2
scr2:   .res 2
bg2:    .res 2
t0:     .res 1
t1:     .res 1
t2:     .res 1
t3:     .res 1
t4:     .res 1
carry:  .res 1
cury:   .res 1
rowsl:  .res 1
wid:    .res 1
rx:     .res 1                  ; restore rectangle: column, line, width, height
ry:     .res 1
rw:     .res 1
rh:     .res 1
dbuf:   .res 6
obuf:   .res 6
col:    .res 1                  ; text cursor: byte column, line
line:   .res 1
hue:    .res 1
objx:   .res 1
seed:   .res 1
frame:  .res 1
key:    .res 1
kdir:   .res 1
jump:   .res 1                  ; bit 7 = pressed this frame
fire:   .res 1
btnj:   .res 1
btnf:   .res 1
stick:  .res 1
stage:  .res 1
room:   .res 1
inboss: .res 1
lives:  .res 1
weapon: .res 1                  ; 0-7 = boss weapons, 8 = plain bomb
beaten: .res 8
ground: .res 1
face:   .res 1                  ; 0 right, 1 left
hurt:   .res 1                  ; frames of invulnerability
shoot:  .res 1                  ; frames left in the firing pose
kills:  .res 1
event:  .res 1                  ; 1 next room, 2 died, 3 boss beaten, 4 quit
cursor: .res 1
blink:  .res 1
ai:     .res 1
ait:    .res 1
sfxn:   .res 1
sfxp:   .res 1
sfxd:   .res 1
sfxk:   .res 1
hook:   .res 2
; music player
sp_ord: .res 2
sp_l:   .res 2
sp_b:   .res 2
sp_d:   .res 2
speed:  .res 1
loops:  .res 1
row:    .res 1
tick:   .res 1
lnote:  .res 1
lenv:   .res 1
bnote:  .res 1
benv:   .res 1
drum:   .res 1
p1:     .res 2
p2:     .res 2
par:    .res 1
last:   .res 1
nokeys: .res 1
ordi:   .res 1
vst:    .res 1                  ; last VBL state seen, and frames counted
vbls:   .res 1
dirn:   .res 1                  ; 0, 1 left, 2 right

        .bss
rowlo:  .res 192
rowhi:  .res 192
coltab: .res 140                ; x (colour pixels) -> byte column, shift, tile column
shtab:  .res 140
tiltab: .res 140
map:    .res 220
o_on:   .res NOBJ               ; 0 off, else kind
o_x:    .res NOBJ
o_xf:   .res NOBJ
o_y:    .res NOBJ
o_yf:   .res NOBJ
o_vx:   .res NOBJ
o_vxf:  .res NOBJ
o_vy:   .res NOBJ
o_vyf:  .res NOBJ
o_spr:  .res NOBJ
o_hp:   .res NOBJ
o_t:    .res NOBJ
o_g:    .res NOBJ               ; gravity on this shot
o_w:    .res NOBJ
o_h:    .res NOBJ
d_on:   .res NOBJ               ; what is on screen now
d_col:  .res NOBJ
d_y:    .res NOBJ
d_w:    .res NOBJ
d_h:    .res NOBJ
n_col:  .res 1

        .segment "BOOT"
        jmp boot
        .segment "LOW"
        .include "../build/low.inc"

        .segment "BOOT"
        .import __LOW_LOAD__, __LOW_RUN__
boot:   sei
        cld
        ldx #0                  ; copy LOW (16 pages) to $1000
@page:
@src:   lda __LOW_LOAD__,x
@dst:   sta __LOW_RUN__,x
        inx
        bne @page
        inc @src+2
        inc @dst+2
        lda @dst+2
        cmp #$20
        bne @page
        jmp start

        .code
start:  ldx #$FF
        txs
        lda #<reset             ; Ctrl-Reset restarts the game
        sta $3F2
        lda #>reset
        sta $3F3
        eor #$A5
        sta $3F4
        jsr maketabs
        lda #0
        ldx #7
:       sta beaten,x
        dex
        bpl :-
        sta stick
        sta sfxn
        sta inboss
        sta cursor
        lda #$5B
        sta seed
        jmp title
reset:  cld
        jmp start

        .include "gfx.s"
        .include "sound.s"
        .include "screens.s"
        .include "play.s"
        .data
        .include "../build/data.inc"
