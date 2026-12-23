# Bomber Man

A Mega Man-style action game for the Apple IIe, in 6502 assembly: a stage select screen with
eight robot bosses, eight stages, and original music. All characters and tunes are original.

![Stage select](screenshots/2-select.png)

## Play

Building and running needs the `apple2e_emulator` project in a folder next to this one:

    git clone https://github.com/christopher-gillies/apple2e_emulator.git
    git clone https://github.com/christopher-gillies/bomber_man.git
    cd bomber_man

    ./play.sh          # in the emulator window, with sound
    ./play.sh disk     # make a bootable disk for a real Apple IIe (then see below)
    ./play.sh mame     # boot that disk in MAME

| Control | Key |
|---|---|
| Move / choose a stage | Arrow keys (or A and D to move) |
| Jump | Open-Apple (Left Alt on the Pi); hold for a higher jump. Or Space |
| Fire | Solid-Apple (Right Alt). Or F |
| Change weapon | W |
| Pause / give up | P / Esc |
| Joystick on or off | J (buttons are jump and fire) |

Run through three rooms, then beat the boss to win its weapon. Each boss is badly hurt by
one other boss's weapon: the one just before it, reading the select screen left to right and
top to bottom (Lava Man fears Ghost Man's). Every third robot you destroy restores energy.

**On a real IIe:** `./play.sh disk` puts `DEV.BOMBERMAN.PO` in ADTPro's `disks` folder. Send
it with ADTPro as described in `../apple2e_emulator/README.md`, step 3. The disk starts the game.

## Sound

The music plays on the built-in speaker: two pulse voices with fading notes, plus kick, snare
and hi-hat. It uses all of the processor, so it plays on the title, select, boss
introduction, victory and game over screens; the stages have sound effects only.
Recordings are in `screenshots/music-*.wav`.

## Change things

- `tools/art.py`: every portrait, sprite, tile and room, drawn as text. Boss names too.
- `tools/music.py`: the tunes, as note names in bars of sixteen.
- `src/play.s`: movement, robots and bosses. `src/screens.s`: title, select and end screens.
- `src/gfx.s`: tiles and flicker-free sprites. `src/sound.s`: music and effects.

`./test.sh` builds the game and plays it automatically: a bot crosses every room, beats every
boss and checks for 30 frames a second. `tools/shots.py` retakes the screenshots and recordings.
