#!/usr/bin/env python3
"""Turn art.py and music.py into ca65 data (build/data.inc, build/low.inc)."""
import re, sys
from pathlib import Path
import art, music

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent / "apple2e_emulator"))
main, low, const = [], [], []
LOWPAL, HIPAL = set("GV"), set("BO")


def rows(t):
    r = t.split()
    assert len({len(x) for x in r}) == 1, f"uneven art: {[(x, len(x)) for x in r]}"
    return r


def dots(row, odd=False):
    """Two dots per pixel. In an odd byte column the same dots make the opposite colours."""
    out = []
    for c in row:
        d = {"K": (0, 0), ".": (0, 0), "W": (1, 1), "B": (1, 0), "V": (1, 0), "O": (0, 1), "G": (0, 1)}[c]
        out += d[::-1] if odd else d
    return out


def pack(bits):
    bits = bits + [0] * (-len(bits) % 7)
    return [sum(b << i for i, b in enumerate(bits[k:k + 7])) for k in range(0, len(bits), 7)]


def byts(name, data, out, per=16):
    out.append(f"{name}:")
    for i in range(0, len(data), per):
        out.append("        .byte " + ",".join(f"${b:02X}" for b in data[i:i + per]))


def picture(rs, odd=False):
    """Opaque picture; each byte takes the palette most of its coloured pixels need."""
    out = []
    for r in rs:
        for k, b in enumerate(pack(dots(r, odd))):
            px = [r[min(d // 2, len(r) - 1)] for d in range(k * 7, k * 7 + 7) if d // 2 < len(r)]
            hi = sum(c in HIPAL for c in px)
            lo = sum(c in LOWPAL for c in px)
            assert not (hi and lo), f"palette clash in {r} byte {k}"
            out.append(b | (0x80 if hi else 0))
    return out


sprites = []


def sprite(name, rs):
    chars = set("".join(rs))
    assert not (chars & HIPAL and chars & LOWPAL), name
    data = []
    for r in rs:
        data += pack(dots(r)) + pack([b for c in r for b in ((0, 0) if c == "." else (1, 1))])
    if any(data == d[1] for d in sprites):
        same = next(d[0] for d in sprites if d[1] == data)
        const.append(f"SP_{name} = SP_{same}")
        return
    const.append(f"SP_{name} = {len(sprites)}")
    w = -(-len(rs[0]) * 2 // 7)
    sprites.append((name, data, w, len(rs), 0x80 if chars & HIPAL else 0))


def mirror(rs):
    return [r[::-1] for r in rs]


for n, a in art.PLAYER.items():
    sprite(f"P_{n}_R", rows(a))
    sprite(f"P_{n}_L", mirror(rows(a)))
for i, (name, c1, c2, _) in enumerate(art.BOSSES):
    for f in range(2):
        rs = [r.replace("1", c1).replace("2", c2) for r in rows(art.BOSS_HEADS[i]) + rows(art.BOSS_BODY[f])]
        sprite(f"BOSS{i}_{f}_L", rs)
        sprite(f"BOSS{i}_{f}_R", mirror(rs))
main.append("boss_spr: .byte " + ",".join(f"SP_BOSS{i}_{f}_{d}" for i in range(8) for f in (0, 1) for d in "LR"))
for n, a in art.SMALL.items():
    sprite(n, rows(a))
for field, fn in (("spr_lo", lambda s: f"<S_{s[0]}"), ("spr_hi", lambda s: f">S_{s[0]}"), ("spr_w", lambda s: s[2]),
                  ("spr_h", lambda s: s[3]), ("spr_pal", lambda s: s[4])):
    vals = [str(fn(s)) for s in sprites]
    main.append(f"{field}:")
    main += ["        .byte " + ",".join(vals[i:i + 8]) for i in range(0, len(vals), 8)]
for name, data, *_ in sprites:                    # biggest things go to low memory
    byts("S_" + name, data, low if name.startswith("BOSS") else main)

# portraits: 0-7 bosses, 8 hero; 6 bytes x 20 rows, always shown at odd columns
faces = []
for i, p in enumerate(art.PORTRAITS + [art.HERO]):
    c1, c2 = art.BOSSES[i][1:3] if i < 8 else ("B", "O")
    faces += picture([(r + r[-2::-1]).replace("1", c1).replace("2", c2) for r in rows(p)], odd=True)
byts("portraits", faces, main)
for i, name in enumerate(("solid", "deco")):
    byts(name + "_tiles", sum((picture(rows(t)) for t in (art.SOLID, art.DECO)[i]), []), main)
byts("spike_tile", picture(rows(art.SPIKE)), main)

# rooms: 4 tiles per byte, then enemies (type, x, y)... 0
KIND = {"#": 1, "^": 2, "*": 3}
main.append("room_lo: .byte " + ",".join(f"<room{i}" for i in range(9)))
main.append("room_hi: .byte " + ",".join(f">room{i}" for i in range(9)))
for i, t in enumerate(art.ROOMS + [art.BOSSROOM]):
    rs = rows(t)
    assert len(rs) == 11 and len(rs[0]) == 20, (i, len(rs), len(rs[0]))
    cells = [KIND.get(c, 0) for r in rs for c in r]
    data = [sum(cells[k + j] << (2 * j) for j in range(4)) for k in range(0, 220, 4)]
    foes = [("wft".index(c) + 1, x * 7, 16 + y * 16) for y, r in enumerate(rs) for x, c in enumerate(r) if c in "wft"]
    assert len(foes) <= 3
    byts(f"room{i}", data + [b for f in foes for b in f] + [0], main)
byts("stage_rooms", [r for s in art.STAGES for r in s + (8,)], main)


def text(s):
    return list(s.encode()) + [0]


for label, k in (("bossname", 0), ("weapname", 3)):
    names = [b[k] for b in art.BOSSES] + (["BOMB"] if k == 3 else [])
    main.append(f"{label}_lo: .byte " + ",".join(f"<{label}{i}" for i in range(len(names))))
    main.append(f"{label}_hi: .byte " + ",".join(f">{label}{i}" for i in range(len(names))))
    main.append(f"{label}_len: .byte " + ",".join(str(len(n)) for n in names))
    for i, n in enumerate(names):
        byts(f"{label}{i}", text(n), main)

# font: the emulator's own 5x7 glyphs, $20-$5F
src = (ROOT.parent / "apple2e_emulator/core.c").read_text()
body = src[src.index("font[96][5]"):]
cols = [[int(v, 0) for v in g.split(",")] for g in re.findall(r"\{([^{}]+)\}", body[body.index("="):])[:64]]
assert all(len(g) == 5 for g in cols)
cols[ord("A") - 32] = [0x7C, 0x12, 0x11, 0x12, 0x7C]
glyphs = [sum((g[c] >> y & 1) << (c + 1) for c in range(5)) for g in cols for y in range(8)]
byts("font", glyphs, main)

# music
NAMES = "C C# D D# E F F# G G# A A# B".split()
RATE = 1020484 / 71                               # one pass of the tone loop in sound.s
incs = [round(65.406 * 2 ** (n / 12) * 65536 / RATE) for n in range(62)]
byts("note_lo", [0, 0] + [i & 255 for i in incs], main)
byts("note_hi", [0, 0] + [i >> 8 for i in incs], main)
pats = []


def pat(vals):
    if vals not in pats:
        pats.append(vals)
    return pats.index(vals)


def notes(bar):
    out = []
    for t in bar.split():
        m = re.fullmatch(r"([A-G]#?)(\d)(~?)", t)
        out.append({".": 0, "-": 1}[t] if not m else
                   2 + NAMES.index(m[1]) + 12 * (int(m[2]) - 2) | (0x80 if m[3] else 0))
    assert len(out) == 16, bar
    return out


for i, (name, speed, loop, bars) in enumerate(music.SONGS):
    const.append(f"SONG_{name} = {i}")
    order = [speed, loop]
    for lead, bass, drum in bars:
        d = [".khs".index(c) for c in drum.split()]
        assert len(d) == 16
        order += [pat(notes(lead)), pat(notes(bass)), pat(d)]
    byts(f"song{i}", order + [0xFF], main)
main.append("song_lo: .byte " + ",".join(f"<song{i}" for i in range(len(music.SONGS))))
main.append("song_hi: .byte " + ",".join(f">song{i}" for i in range(len(music.SONGS))))
byts("patterns", sum(pats, []), main)

out = ROOT / "build"
out.mkdir(exist_ok=True)
(out / "const.inc").write_text("\n".join(const) + "\n")
(out / "data.inc").write_text("\n".join(main) + "\n")
(out / "low.inc").write_text("\n".join(low) + "\n")
count = lambda ls: sum(l.count(",") + 1 for l in ls if ".byte" in l)
print(f"data {count(main)} + {count(low)} bytes, {len(sprites)} sprites, {len(pats)} music patterns")
