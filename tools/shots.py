#!/usr/bin/env python3
"""Take the screenshots in screenshots/ and record the music as WAV files."""
from concurrent.futures import ProcessPoolExecutor
from driver import Game, NAMES, ROOT, CLOCK
import music

OUT = ROOT / "screenshots"


def screens(_):
    g = Game()
    g.run(2.5 * CLOCK)
    g.screenshot(OUT / "1-title.png")
    g.type(" ")
    g.run(2 * CLOCK)
    g.type("{LEFT}{UP}")
    g.run_until(lambda m: m.v("cursor") == 0 and m.v("blink") in (1, 2), 5e6, every=4000)
    g.screenshot(OUT / "2-select.png")
    g.put("beaten", 1, 1)
    g.put("beaten", 1, 4)
    g.s.pc = g.addr("select")
    g.run(1.2 * CLOCK)
    g.screenshot(OUT / "3-select-two-beaten.png")
    g.type("{DOWN}{LEFT}\n")
    g.run_to("startstage", 60e6)
    g.screenshot(OUT / "4-intro.png")
    g.start_room(5, 3)
    g.put("event", 3)
    g.run_to("nohook", 20e6)
    g.screenshot(OUT / "7-weapon.png")


def stage(i):
    g = Game()
    g.start_room(i, 0)
    g.run_room(45)
    g.screenshot(OUT / f"5-stage-{NAMES[i].lower()}.png")
    g = Game()
    g.start_room(i, 3)
    step = g.step
    g.step = lambda **k: (g.put("o_hp", 11), step(**k))
    g.fight(130)
    for _ in range(60):                         # wait for a moment with shots in the air
        if any(g.v("o_on", k) for k in range(8, 12)) and any(g.v("o_on", k) for k in (5, 6, 7)) and not g.v("hurt") & 2:
            break
        g.step(right=True, fire=len(g.times) % 6 < 3)
    g.screenshot(OUT / f"6-boss-{NAMES[i].lower()}.png")


def tune(i):
    name, speed, _, bars = music.SONGS[i]
    g = Game()
    g.run_to("title")
    g.run_to("playsong", 60e6)
    g.s.a = i
    g.put("nokeys", 1)
    g.poke("hook", g.sym["nohook"] & 255, g.sym["nohook"] >> 8)
    g.record(OUT / f"music-{name.lower()}.wav", len(bars) * 16 * speed / 61.0)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    with ProcessPoolExecutor(3) as p:
        jobs = [p.submit(screens, 0)] + [p.submit(stage, i) for i in range(8)] + \
               [p.submit(tune, i) for i in range(len(music.SONGS))]
        for j in jobs:
            j.result()
    print("wrote", len(list(OUT.iterdir())), "files to", OUT)
