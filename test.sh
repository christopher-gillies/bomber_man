#!/bin/sh
# Build the game and play it automatically (a few seconds).
cd "$(dirname "$0")" && ./build.sh && python3 -m unittest -q tests.test_game "$@"
