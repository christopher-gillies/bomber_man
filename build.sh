#!/bin/sh
# Build the game: build/BOMBERMAN.bin, which loads and starts at $4000.
set -e
cd "$(dirname "$0")"
python3 tools/gen.py
ca65 -g -I src -l build/game.lst -o build/game.o src/main.s
ld65 -C src/game.cfg -Ln build/game.lbl -m build/game.map -o build/BOMBERMAN.bin build/game.o
echo "build/BOMBERMAN.bin: $(stat -c %s build/BOMBERMAN.bin) bytes (limit 22016)"
