#!/bin/sh
# ./play.sh         play in the emulator window, with sound
# ./play.sh disk    build a bootable disk and copy it to ADTPro's disks folder
# ./play.sh mame    boot that disk in MAME
cd "$(dirname "$0")" && ./build.sh || exit 1
A2=../apple2e_emulator/a2
case "$1" in
    disk) exec $A2 disk --adt --org 0x4000 build/BOMBERMAN.bin ;;
    mame) exec $A2 mame --org 0x4000 build/BOMBERMAN.bin ;;
    *)    exec $A2 window --org 0x4000 build/BOMBERMAN.bin ;;
esac
