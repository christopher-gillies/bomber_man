"""All the artwork, as text. One character is one hi-res colour pixel (2 dots x 2 lines).
K black, W white, O orange, B blue (one palette); G green, V violet (the other).
1 and 2 are a boss's own two colours; '.' is transparent."""

BOSSES = [  # name, colours 1 and 2, weapon
    ("LAVA MAN", "O", "W", "LAVA BOMB"), ("POLAR MAN", "B", "W", "ICE BOMB"),
    ("VOLT MAN", "G", "V", "VOLT BOMB"), ("RAZOR MAN", "V", "W", "RAZOR BOMB"),
    ("VENOM MAN", "G", "V", "ACID BOMB"), ("QUAKE MAN", "O", "B", "ROCK BOMB"),
    ("COMET MAN", "B", "O", "STAR BOMB"), ("GHOST MAN", "W", "V", "SOUL BOMB")]

# Left halves of the 21x20 portraits; the last column is the centre line.
HERO = """
.........OW
..........W
......11111
....1111111
...11111WWW
..1111111WW
..111111111
.1111111111
.1112222222
11122222222
1112WWWK222
1112WKKK222
1112WKKK222
11122222222
.1122222222
.112222KKKK
..1222222WW
...12222222
....1111222
.....111111"""
PORTRAITS = ["""
...1......1
..11..1..11
..11.11.111
.1W1111111W
.1WW111W1WW
11WW1WWWWWW
1111WWWWWWW
11111111111
11KKKKKKKKK
11KWWKKKKKK
11KWWWWKKKK
11KKWWWKKKK
11KKKKKKKKK
1111KKKKKK1
.1111KKK111
.11W1111111
.11WKWKWKWK
..1WKWKWKWK
..111111111
....1111111""", """
..........W
....W....WW
....W1...W1
.W..W1..WW1
.W1.W11.W11
.W11W111W11
.WW11111111
..WWWWWWWWW
.1111111111
.1WWWWWWWWW
11WKKWWWWWW
11WKKKKWWWW
11WWKOOKWWW
11WWWKKWWWW
.1WWWWWWWWK
.1WWWWWWWKK
.11WWKKKKKK
..11WWWWWWW
...11WWWWWW
.....111111""", """
W..........
WW......111
.WW...11111
..WW.11111W
.WWW111111W
WW.111111WW
.WW11111WWW
..W11111111
..111111111
.1122222222
.12WWW22222
112WKWW2222
1122WWW2222
11222222222
.1122222K22
.112W2W2W2W
..12W2W2W2W
..112222222
...11111111
.....111111""", """
..........W
.........WW
........WWW
W.......WWK
WW.....WWWK
WWW..11WWWK
.WW1111WWWK
.W11111WWWK
..11111111W
.1111111111
.1KKKKKKKKK
.1KWWWWKKKK
.1KKKWWWKKK
.1111KKKKK1
..111111111
W.11WWWWWWW
WW11WKWKWKW
.WW11WWWWWW
..W11111111
....1111111""", """
......11111
...11111111
..111112211
.1111122221
.1121111111
11221111111
11221111111
11211K11111
1111KWWK111
1111KWWWK11
11111KKWK11
11211111111
1122111111K
.1122111111
.11KKKKKKKK
..1KWWKKKKK
..11WWKKKKK
...1KWK2222
...11KKK222
.....111122""", """
..111111111
.1W11111111
.1W1K111111
11111K11K11
111111KK111
11111111111
KKKKKKKKKKK
W1111111111
W11KKKKK111
W11KWWWKK11
W11KWKWWK11
W111KKKK111
11111111111
1111111111K
111KKKKKKKK
111KWWKWWKW
111KKKKKKKK
111KWWKWWKW
.11KKKKKKKK
..111111111""", """
O........11
OO....11111
.OO.111111W
.OOO11111WW
OOOO1WWWWWW
.OO111WWWWW
..O1111WWWW
..1111WWW1W
.11111W1111
.1111111111
11OOOOOOOOO
11OWWKOOOOO
11OWKKKOOOO
11OOOOOOOOO
.11OOOOOOOO
.11OOOOOKKK
..11OOOOOOO
...11OOOOOO
....1111111
......11111""", """
......VVVVV
....VVWWWWW
...VWWWWWWW
..VWWWWWWWW
..VWWWWWWWW
.VWWWWWWWWW
.VWWKKKKWWW
.VWKKKKKKWW
.VWKKGGKKWW
.VWKKGGKKWW
.VWKKKKKKWW
.VWWKKKKWWW
.VWWWWWWWWW
.VWWWWWWKKK
.VWWWWWKKKK
VVWWWWWKKKK
VWWWWWWWKKK
VWWVWWWWWWW
VWV.VWWVVWW
VV...VV..VV"""]

BOSS_HEADS = ["""
...1..11..1...
..11.1W11.11..
..1111WW1111..
...11111111...
...1KKKKKK1...
...1WWKKWW1...
...11KKKK11...""", """
......W.......
..W..WW..W....
..WW.W1.WW....
...11111111...
...1WWWWWW1...
...1KKWWKK1...
...1WWWWWW1...""", """
.W..........W.
..W........W..
.WW.111111.WW.
...11W11W11...
...12222221...
...1WW22WW1...
...12222221...""", """
......WW......
.....WWWW.....
.....WKKW.....
...11WKKW11...
...11111111...
...1WWKKWW1...
...11KKKK11...""", """
....111111....
..1111111111..
.112111111211.
.112111111211.
.111WW11WW111.
..1111111111..
...1W1111W1...""", """
..............
..1111111111..
..1W11K11111..
..1111K1K111..
..KKKKKKKKKK..
..1WW1111WW1..
..1111111111..""", """
OO............
.OO..1111.....
..OO11WW11....
...11WWWW11...
...12222221...
...1WW22WW1...
...12222221...""", """
.....1111.....
...11111111...
..1111111111..
..11KK11KK11..
..11KK11KK11..
..1111111111..
...111KK111..."""]
BOSS_BODY = ["""
..1122222211..
.111222222111.
WW.11222211.WW
WW..111111..WW
...111..111...
..111....111..
.WWWW....WWWW.""", """
..1122222211..
WW11222222111.
WW111222211.WW
....111111..WW
..1111..1111..
.WWW......111.
..........WWW."""]

_PH = """
.....O....
...BBBB...
..BBBBBB..
..BBOOOO..
..BBOKOK..
...BOOOO.."""
PLAYER = {  # facing right; mirrored for facing left
    "STAND": _PH + """
..BBBBB...
.BB.BB.BB.
.BB.WW.BB.
...BBBB...
..BB..BB..
.BBB..BBB.""",
    "RUN1": _PH + """
..BBBBB...
..BBBBBB..
...WWW.BB.
..BBBBB...
BBB...BB..
BB....BBB.""",
    "RUN2": _PH + """
..BBBBB...
..BBBBB...
...BWWB...
...BBBB...
...BBB....
...BBBB...""",
    "JUMP": _PH + """
.BBBBBBBB.
BB.BBB..BB
...WWW....
..BBBBB...
.BB..BBB..
.BB...BB..""",
    "SHOOT": _PH + """
..BBBBBBWW
.BBBBBBBWW
.BB.WW....
...BBBB...
..BB..BB..
.BBB..BBB."""}

SMALL = {
    "WALKER1": "..GGG.. .GGWGG. GGWWGGG GWKWKWG GGGGGGG .VVVVV. V.V.V.V .......",
    "WALKER2": "....... ..GGG.. .GGWGG. GGWWGGG GWKWKWG GGGGGGG .VVVVV. .V.V.V.",
    "FLYER1": "B.....B BB...BB .BBBBB. ..OOO.. .OWKWO. ..OOO.. ...O... .......",
    "FLYER2": "....... ....... ..BBB.. .BOOOB. BBWKWBB B.OOO.B ...O... .......",
    "TURRET1": "..VVV.. .VWWWV. VWKKKWV VWKWKWV .VWWWV. ..VVV.. .VVVVV. VVVVVVV",
    "TURRET2": "..VVV.. .VVVVV. VVVVVVV VKKKKKV .VVVVV. ..VVV.. .VVVVV. VVVVVVV",
    "BOOM1": "....... ..O.O.. .OWWWO. ..WWW.. .OWWWO. ..O.O.. ....... .......",
    "BOOM2": "O..W..O .O...O. ....... W.....W ....... .O...O. O..W..O .......",
    "BOMB": "BWB WWB BBB", "FIRE": "OOO OWO .O.", "ICE": ".B. BWB .B.", "SPARK": "W.G .W. G.W", "ROCK": "OO. OWO .OO"}

SOLID = ["OOOOOOK OWOOOOK OOOOKOK KKKKKKK OOKOOOO OOKOWOO OOKOOOO KKKKKKK",
         "WWWWWWW WBBBBBK WBWBBBK WBBWBBK WBBBBBK WBBBWBK BBBBBBK KKKKKKK",
         "GGGGGGG GKKKKKG GKGGGKG GKGWGKG GKGGGKG GKKKKKG GGGGGGG KKKKKKK",
         "WWWWWWW VVVVVVV KKKKKKK VWVVVWV VVVVVVV VWVVVWV VVVVVVV KKKKKKK",
         "GGGGGGG GGVGGVG VGVVGVV VVKVVKV VVVVVVV VKVVVKV VVVKVVV KVVVVVK",
         "OOOOOOO OOWOOOK OOOOOKO OOOOKOO KKOKOOO OOKOOWO OOOKOOO KOOOKKK",
         "BBBBBBB BOOOOOB BOKKKOB BOKWKOB BOKKKOB BOOOOOB BBBBBBB KKKKKKK",
         "WWWKWWW WVVKWVV VVVKVVV KKKKKKK KWWWKWW KWVVKWV KVVVKVV KKKKKKK"]
DECO = ["KKKKKKK KKKOKKK KKOKOKK KKKOKKK KKKKKKK KOKKKKK KKKKKKK KKKKKKK",
        "KKKBKKK KBKBKBK KKBBBKK BBBWBBB KKBBBKK KBKBKBK KKKBKKK KKKKKKK",
        "KKKGKKK KKKGKKK KKKGKKK GGGVGGG KKKGKKK KKKGKKK KKKGKKK KKKGKKK",
        "KKKKKVK KKKKVKK KKKVKKK KKVKKKK KVKKKKK KKKKKKK KKKKKKK KKKKKKK",
        "KKGKKKK KKGKKKK KKGKKGK KKKKKGK KVKKKKK KVKKKKK KKKKKKK KKKKKKK",
        "KKKKKKK KKKOKKK KKOOOKK KKOKOOK KOKKKOK KKKKKKK KKKKKKK KKKKKKK",
        "KKKKKKK KWKKKKK KKKKKKK KKKKKBK KKKKBWB KKKKKBK KKKKKKK KKWKKKK",
        "KKVVVKK KVKKKVK KKVVVKK KKKVKKK KKVVVKK KKKVKKK KKKVKKK KKKKKKK"]
SPIKE = "KKKWKKK KKKWKKK KKWWWKK KKWWWKK KWWWWWK KWWWWWK WWWWWWW WWWWWWW"

# 20x11 rooms: # solid, ^ spikes, * decoration, w walker, f flyer, t turret
ROOMS = ["""
..*.................
...........*........
....................
..............f.....
.....*..............
..........###.......
..................*.
......##............
.............w......
#########..#########
#########..#########""", """
....................
.*..............*...
........f...........
....................
...........*........
.......####.........
....................
...##........t......
.......w.....##.....
#######^^###########
####################""", """
...*................
.............*......
....................
......*.............
....f....##.........
..............##....
....................
................t...
.......w........##..
####...##...########
####...##...########""", """
....................
.*..........*.......
..................#.
......t...........#.
......###...........
...*............f...
...........##.......
..##................
.........w..........
######^^#####..#####
#############..#####""", """
.......*............
.................*..
...f................
....................
.........*..........
......##............
.............##.....
..........t.....w...
.........###...####.
####^^#######^^#####
####################""", """
*...................
.........*......*...
....................
...........f........
.....###............
.*.......###........
....................
..............t.....
....w.......####....
###########.....####
###########.....####""", """
.....*..............
...............*....
.........f..........
....................
..............*.....
....##..............
........##....f.....
............##......
................w...
###...............##
###...............##""", """
....................
...*......*.....*...
....................
......f.............
....................
.............*......
......##.....##.....
.....................
...........w....t...
#####^^#####^^######
####################"""]
# room 6 needs stepping stones low enough to reach
ROOMS[6] = """
.....*..............
...............*....
.........f..........
....................
..............*.....
....................
..............f.....
.......##...........
...........##...w...
####.........#######
####.........#######"""
ROOMS[7] = ROOMS[7].replace(".....................", "....................")
BOSSROOM = """
#..................#
#..*............*..#
#..................#
#..................#
#........*.........#
#..................#
#..................#
...................#
...................#
####################
####################"""
STAGES = [(0, 1, 4), (1, 2, 5), (3, 0, 7), (2, 4, 3), (7, 5, 1), (5, 3, 2), (6, 7, 4), (4, 6, 0)]
