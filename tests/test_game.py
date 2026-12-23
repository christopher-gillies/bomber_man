"""Plays the real game in the emulator. Run ./test.sh"""
import sys, unittest
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
from driver import Game, NAMES      # noqa: E402


def play_stage(stage):
    """Bot runs all three rooms and the boss. Returns a list of problems."""
    bad = []
    for room in range(4):
        g = Game()
        g.start_room(stage, room)
        step = g.step

        def healthy(**k):               # tests that rooms can be crossed, not the bot's skill
            g.put("o_hp", 16)
            step(**k)
        g.step = healthy
        frames = g.run_room() if room < 3 else g.fight()
        if frames is None:
            bad.append(f"{NAMES[stage]} room {room}: bot stuck or dead at x={g.v('o_x')}")
        t = sorted(g.times)
        if t[int(len(t) * .9)] > 2.2 * 17030:
            bad.append(f"{NAMES[stage]} room {room}: slower than 30 frames a second")
    return bad


class Stages(unittest.TestCase):
    def test_every_stage_can_be_finished_at_full_speed(self):
        with ProcessPoolExecutor(3) as pool:
            for bad in pool.map(play_stage, range(8)):
                self.assertEqual(bad, [])


class Play(unittest.TestCase):
    def test_select_screen_moves_and_starts_the_right_stage(self):
        for keys, stage in (("{LEFT}{UP}", 0), ("{UP}", 1), ("{RIGHT}{UP}", 2), ("{LEFT}", 3), ("{RIGHT}", 4),
                            ("{LEFT}{DOWN}", 5), ("{DOWN}", 6), ("{DOWN}{RIGHT}{RIGHT}", 7)):
            g = Game()
            g.to_select()
            g.type(keys + "\n")
            g.run_to("intro", 20e6)
            self.assertEqual(g.v("stage"), stage)

    def test_centre_and_beaten_cells_do_not_start(self):
        g = Game()
        g.to_select()
        g.put("beaten", 1, 0)
        g.type("\n{LEFT}{UP}\n")
        g.run(6e6)
        self.assertEqual((g.v("cursor"), g.v("event")), (0, 0))
        self.assertTrue(g.name(g.s.pc) != "intro")
        g.type("{RIGHT}\n")
        g.run_to("intro", 20e6)
        self.assertEqual(g.v("stage"), 1)

    def test_music_carries_on_when_the_cursor_moves(self):
        g = Game()
        g.to_select()
        g.run(8e6)
        before = g.v("ordi")
        g.type("{LEFT}")
        g.run(1e6)
        self.assertGreaterEqual(g.v("ordi"), before)
        self.assertGreater(before, 5)

    def test_keyboard_only(self):
        g = Game()
        g.start_room(0)
        x = g.v("o_x")
        g.s.akd = 1                                 # hold the right arrow
        g.type("{RIGHT}")
        g.run(17030 * 20)
        self.assertGreater(g.v("o_x"), x + 8)
        g.s.akd = 0
        g.run(17030 * 6)
        x = g.v("o_x")
        g.run(17030 * 10)
        self.assertEqual(g.v("o_x"), x)             # stops when it is let go
        g.type("f")
        g.run(17030 * 6)
        self.assertEqual(g.v("o_on", 5), 1)
        g.type(" ")
        g.run(17030 * 14)
        self.assertLess(g.v("o_y"), 120)
        g.run(17030 * 60)
        self.assertEqual(g.v("o_y"), 136)
        g.type("{ESC}")
        g.run_to("select", 5e6)

    def test_losing_three_lives_ends_the_game(self):
        g = Game()
        g.start_room(0)
        for lives in (2, 1, 0):
            g.put("event", 2)
            g.run_to("clearobjs" if lives else "gameover", 10e6)
            self.assertEqual(g.v("lives"), lives)
            if lives:
                g.run_to("input", 10e6)
        g.run_to("select", 60e6)

    def test_boss_defeat_gives_its_weapon(self):
        g = Game()
        g.start_room(2, 3)
        g.put("weapon", 1)                          # polar man's weapon: volt man's weakness
        self.assertIsNotNone(g.fight())
        self.assertGreater(len(g.times), 40)
        g.run_to("victory", 10e6)
        g.run_to("select", 60e6)
        self.assertEqual([g.v("beaten", i) for i in range(8)], [0, 0, 1, 0, 0, 0, 0, 0])
        g.start_room(0)
        g.type("w")
        for _ in range(4):                          # the key arrives a frame or two later
            g.step()
        self.assertEqual(g.v("weapon"), 2)

    def test_beating_everyone_shows_the_ending(self):
        g = Game()
        g.to_select()
        for i in range(8):
            g.put("beaten", 1, i)
        g.s.pc = g.addr("select")
        g.run_to("ending", 10e6)

    def test_sprites_leave_nothing_behind(self):
        """When all objects are removed the screen must equal the clean page again."""
        g = Game()
        g.start_room(6, 3)
        g.fight(150)
        for i in range(12):
            g.put("o_on", 0, i)
        for i in range(12):
            g.call("drawobj", x=i)
        for y in range(16, 192):
            a = 0x2000 + (y & 7) * 0x400 + ((y >> 3) & 7) * 0x80 + (y >> 6) * 40
            self.assertEqual(g.peek(a, 40), g.peek(a + 0x2000, 40), f"line {y}")

    def test_enhanced_iie_and_built_in_rom(self):
        for kw in ({"cpu": "65c02"}, {"rom": "builtin"}):
            g = Game(**kw)
            g.to_select()
            g.type("{UP}\n")
            g.run_to("gameloop", 60e6)


if __name__ == "__main__":
    unittest.main()
