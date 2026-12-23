"""Drives the game inside the emulator: used by the tests and the screenshot tool."""
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent / "apple2e_emulator"))
from a2 import Apple2, A2Error, CLOCK      # noqa: E402

NAMES = ["LAVA", "POLAR", "VOLT", "RAZOR", "VENOM", "QUAKE", "COMET", "GHOST"]


class Game(Apple2):
    def __init__(self, **kw):
        super().__init__(**kw)
        self.load(0x4000, (ROOT / "build/BOMBERMAN.bin").read_bytes())
        for line in (ROOT / "build/game.lbl").read_text().splitlines():
            _, a, n = line.split()
            self.sym[n[1:]] = int(a, 16)
        self.times = []

    def v(self, name, i=0):
        return self.peek(self.addr(name) + i)

    def put(self, name, val, i=0):
        self.poke(self.addr(name) + i, val)

    def to_select(self):
        self.run_to("title")
        self.type(" ")
        self.run_to("select", 60e6)
        self.run_to("nexttick", 20e6)

    def start_room(self, stage, room=0):
        """Jump straight into a room, as if the stage had just been picked."""
        self.s.btn[0] = self.s.btn[1] = self.s.akd = 0
        if self.s.cycles < 5e6 and not self.times:
            self.run_to("title")
        self.call("graphics")
        self.s.pc = self.addr("startstage")
        self.put("stage", stage)
        self.put("weapon", 8)
        self.put("lives", 3)
        self.run_to("enterroom")
        self.put("room", room)
        self.run_to("input")

    def step(self, left=False, right=False, jump=False, fire=False):
        """One game frame with these controls held."""
        self.put("kdir", 1 if left else 2 if right else 0)
        self.s.akd = left or right
        self.s.btn[0], self.s.btn[1] = jump, fire
        t = self.s.cycles
        self.breakpoint("input")
        if self.run(3e6) != "breakpoint":
            raise A2Error(self.why() + "\n" + self.trace(20))
        self.breakpoint("input", False)
        self.times.append(self.s.cycles - t)

    def tile(self, x, y):
        c, r = x // 7, (y - 16) // 16
        return self.v("map", r * 20 + c) if 0 <= c < 20 and 0 <= r < 11 else 0

    def run_room(self, frames=900):
        """Simple bot: run right, jump at walls and before holes and spikes, keep firing.
        Returns the frame count, or None if it did not get through."""
        room, held = self.v("room"), 0
        for n in range(frames):
            x, y = self.v("o_x"), self.v("o_y")
            hole = self.tile(x + 4, y + 26) in (0, 3)       # only the back foot is still on the edge
            spikes = self.tile(x + 10, y + 26) == 2
            wall = any(self.tile(x + 11, y + d) in (1, 2) for d in (6, 20))
            if self.v("ground") and not held and (wall or hole or spikes):
                held = 16
            self.step(right=True, jump=held > 0, fire=n % 8 < 4)
            held = max(0, held - 1)
            if self.v("room") != room:
                return n
            if self.v("lives") < 3:
                return None
        return None

    def fight(self, frames=2500):
        """Bot for the boss: face it, keep some distance, jump now and then, fire."""
        for n in range(frames):
            x, bx = self.v("o_x"), self.v("o_x", 1)
            away = abs(bx - x) < 30
            right = (bx > x) != away
            if n % 6 == 0:
                right = bx > x          # turn to face the boss before shooting
            self.step(left=not right, right=right, jump=n % 40 < 14, fire=n % 6 < 2)
            if self.v("o_hp", 1) == 0:
                return n
            if self.v("lives") < 3:
                return None
        return None
