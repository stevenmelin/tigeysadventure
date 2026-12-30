"""Tall plush levels. y counts UP from the bottom row; a platform in row y is stood on at y+1.
python3 tools/levels/levels.py          -> checks every level and writes scripts/levels.gd + tools/levels/paths.json
# solid  - jump-through ledge  % false wall (hides a secret)  = bonk block  ^ pins  F fire  V vines  b bunny  z bee  i pincushion  j Inchy (only low attacks)
l log  g bridge (solid: crawl under it)  Y sign: buddy throw needed
r rock  B boulder  H push-stone  c crate  U pillow spring (2 wide)  M cloud (sideways)  N cloud (up/down)  @ Stuffing Heart  K checkpoint  D heart gate  S sign"""
import ctypes, json, os, sys, collections, subprocess, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); MR, NR = 3, 3     # cloud travel, tiles each way
class L:
    def __init__(s, name, w, h, theme, **k): s.name, s.w, s.h, s.theme, s.k = name, w, h, theme, k; s.g = [["."]*w for _ in range(h)]; s.stone = None; s.free = set()
    def p(s, c, x, y): assert 0 <= x < s.w and 0 <= y < s.h, (s.name, c, x, y); s.g[s.h-1-y][x] = c
    def at(s, x, y): return s.g[s.h-1-y][x]
    def f(s, x0, x1, y0, y1=None, c="#"):
        for y in range(y0, (y0 if y1 is None else y1)+1):
            for x in range(x0, x1+1): s.p(c, x, y)
    def cut(s, x0, x1, y0, y1=None): s.f(x0, x1, y0, y1, ".")
    def l(s, x0, x1, y): s.f(x0, x1, y, y, "-")
    def ls(s, *a): [s.l(*q) for q in a]
    def put(s, c, *a): [s.p(c, x, y) for x, y in a]
    def room(s, x0, x1, y0, y1, door): s.cut(x0, x1, y0, y1); [s.p("%", *d) for d in door]     # secret chamber
    def add(s, c, *a):      # like put, but never on top of something else
        for x, y in a:
            if s.at(x, y) not in ".tf*": print("  TAKEN", s.name, c, (x, y), s.at(x, y)); continue
            s.p(c, x, y)
    def log(s, x0, x1, y, top): s.cut(x0, x1, y); s.f(x0, x1, y+1, None, "l"); s.f(x0, x1, y+2, top)      # crawl through, no way over
    def bridge(s, x0, x1, y): s.cut(x0, x1, y); s.f(x0, x1, y+1, None, "g"); s.put("*", (x0+1, y), (x1-1, y))      # over or under
    def calm(s):      # checkpoints are safe spots: no enemy starts next to a flag
        for fy, r in [(y, r) for y, r in enumerate(s.g)]:
            for fx, c in enumerate(r):
                if c != "K": continue
                for y in range(max(0, fy-3), min(len(s.g), fy+4)):
                    for x in range(max(0, fx-4), min(len(r), fx+5)):
                        if (s.g[y][x] in "bij" and y == fy and abs(x-fx) <= 3) or s.g[y][x] == "z": s.g[y][x] = "."
    def rows(s): s.calm(); return ["".join(r) for r in s.g]
LV = []
def level(*a, **k): q = L(*a, **k); LV.append(q); return q

# ---------------------------------------------------------------- WORLD 1
a = level("1-1 RAINFOREST", 46, 49, "jungle", weather="jungle")           # up the giant tree, five branches high
a.f(0, 45, 0, 1); a.f(40, 45, 2, 40); a.put("P", (3, 2)); a.put("t", (1, 2), (6, 2), (21, 2)); a.put("f", (5, 2), (15, 2), (30, 2)); a.put("b", (10, 2), (31, 2)); a.cut(13, 14, 0, 1); a.put("r", (8, 2), (19, 2)); a.put("H", (17, 2)); a.f(25, 26, 5); a.put("@", (25, 6)); a.put("c", (28, 2)); a.put("z", (22, 5)); a.put("i", (35, 2))
a.ls((33, 36, 3), (36, 39, 5), (33, 35, 7)); a.f(0, 31, 8, 9); a.put("z", (30, 5)); a.put("*", (37, 7), (38, 7))
a.f(19, 21, 13, 15); a.put("V", (20, 10), (20, 11), (20, 12)); a.put("i", (26, 10), (11, 10)); a.put("^", (15, 10), (16, 10)); a.put("b", (24, 10), (8, 10)); a.put("t", (29, 10), (18, 10)); a.put("f", (13, 10)); a.put("*", (15, 13), (16, 13)); a.put("r", (22, 10))
a.ls((3, 6, 11), (0, 3, 13), (4, 6, 15)); a.f(8, 39, 16, 17); a.cut(17, 24, 16, 17); a.put("M", (20, 17)); a.put("z", (21, 20)); a.put("b", (12, 18), (30, 18)); a.put("K", (10, 18)); a.put("c", (27, 18)); a.put("i", (36, 18)); a.put("t", (14, 18), (33, 18)); a.put("*", (19, 20), (21, 21), (23, 20))
a.room(41, 44, 18, 20, ((40, 18), (40, 19))); a.put("@", (44, 18)); a.put("i", (42, 18))
a.ls((33, 36, 19), (36, 39, 21), (33, 35, 23)); a.f(0, 31, 24, 25); a.put("z", (37, 24)); a.put("=", (22, 28), (23, 28), (24, 28)); a.put("b", (26, 26), (18, 26)); a.put("^", (13, 26), (14, 26)); a.put("i", (9, 26)); a.put("*", (13, 29), (14, 29)); a.put("z", (15, 29)); a.put("r", (21, 26)); a.put("f", (29, 26), (11, 26))
a.ls((3, 6, 27), (0, 3, 29), (4, 6, 31)); a.f(8, 39, 32, 33); a.put("b", (16, 34), (24, 34)); a.put("U", (28, 34)); a.put("f", (12, 34), (20, 34)); a.put("c", (22, 34)); a.put("t", (37, 34))
a.ls((12, 15, 35), (17, 20, 37), (7, 9, 37), (22, 25, 39), (31, 34, 38)); a.put("@", (8, 38)); a.put("z", (10, 40), (19, 40), (28, 42)); a.put("i", (13, 36)); a.f(28, 45, 40, 41); a.put("D", (33, 42)); a.put("S", (42, 42)); a.put("t", (44, 42)); a.put("f", (39, 42)); a.stone = (24.4, 2, "@", (25, 6))
a.cut(28, 30, 40, 41); a.cut(31, 31, 40, 41)
a.cut(33, 39, 19, 21); a.add("Y", (32, 18)); a.log(16, 19, 26, 31); a.add("b", (28, 26)); a.bridge(25, 28, 10); a.add("j", (17, 26), (14, 18), (23, 10), (32, 34), (23, 2))      # throw to the top branch, crawl under the log

a = level("1-2 WATERFALL CLIMB", 32, 70, "rain", weather="rain")          # one tall shaft, clouds and springs
a.f(0, 31, 0, 1); a.f(0, 1, 2, 69); a.f(30, 31, 2, 69); a.put("P", (11, 2)); a.put("b", (17, 2)); a.put("i", (22, 2)); a.put("r", (19, 2), (27, 2)); a.put("t", (14, 2), (25, 2)); a.ls((10, 13, 3), (15, 19, 5)); a.f(22, 29, 7); a.put("i", (26, 8)); a.ls((16, 19, 9), (10, 13, 11)); a.f(2, 7, 13); a.put("b", (4, 14)); a.put("c", (2, 14)); a.put("z", (14, 8), (21, 11)); a.put("*", (17, 11), (11, 13), (12, 13))
a.put("M", (13, 15), (20, 17)); a.f(25, 29, 19); a.put("i", (28, 20)); a.put("N", (20, 22)); a.f(11, 15, 25); a.put("z", (16, 19), (10, 21), (24, 24)); a.put("*", (20, 25), (20, 26)); a.put("K", (12, 26));
a.f(2, 12, 28, 29); a.f(17, 29, 28, 29); a.cut(17, 18, 28, 29); a.l(13, 16, 27); a.f(2, 12, 34, 35); a.f(7, 9, 33); a.put("F", (8, 30), (8, 31), (8, 32)); a.put("i", (5, 30)); a.put("@", (2, 30)); a.put("b", (25, 30)); a.put("U", (22, 30)); a.put("H", (8, 2)); a.f(2, 3, 5); a.put("@", (2, 6)); a.stone = (4.6, 2, "@", (2, 6)); a.put("z", (15, 32))
a.ls((17, 20, 35), (24, 27, 37)); a.f(13, 16, 37, 47); a.ls((18, 21, 39), (24, 27, 41), (18, 21, 43), (24, 27, 45), (18, 21, 47)); a.put("z", (22, 39), (22, 44)); a.put("i", (26, 42), (26, 46)); a.put("*", (19, 41), (19, 45)); a.put("K", (14, 48)); a.f(2, 6, 38); a.put("@", (3, 39)); a.put("i", (5, 39)); a.ls((8, 11, 40), (4, 6, 42), (8, 11, 44), (8, 11, 46)); a.put("z", (8, 42)); a.f(2, 12, 36, 36)
a.put("M", (9, 49), (20, 51)); a.put("z", (14, 52), (6, 53)); a.put("N", (15, 54)); a.f(19, 27, 58); a.put("^", (23, 59)); a.put("b", (26, 59)); a.put("z", (14, 60)); a.ls((26, 29, 60), (20, 23, 62)); a.f(2, 14, 64); a.put("D", (9, 65)); a.put("S", (4, 65)); a.put("i", (12, 65)); a.put("*", (27, 62), (28, 62)); a.l(15, 18, 64)
a.cut(18, 21, 39); a.cut(24, 27, 41, 42); a.cut(8, 11, 44); a.add("Y", (25, 38), (5, 43)); a.log(10, 12, 65, 69); a.bridge(23, 26, 2); a.add("j", (11, 65), (6, 14), (27, 8), (24, 30), (21, 59))

a = level("1-3 VINE CANOPY", 48, 56, "jungle", weather="jungle", tint="deep")          # start in the treetops, find a way DOWN
a.f(0, 47, 0, 1); a.f(0, 1, 2, 48); a.f(46, 47, 2, 55); a.put("P", (3, 50)); a.f(0, 16, 48, 49); a.f(15, 16, 45, 47); a.put("b", (11, 50)); a.put("t", (6, 50)); a.put("z", (17, 51)); a.ls((19, 20, 47), (22, 24, 50), (27, 30, 48)); a.put("i", (28, 49)); a.put("z", (25, 53)); a.f(34, 45, 46, 47); a.put("b", (38, 48)); a.put("^", (41, 48)); a.put("*", (19, 49), (23, 52), (41, 51)); a.cut(43, 45, 46, 47)
a.f(8, 45, 38, 39); a.cut(43, 45, 38, 39); a.f(43, 45, 38, 39); a.put("c", (44, 40)); a.f(36, 38, 43, 45); a.put("V", (37, 40), (37, 41), (37, 42)); a.put("i", (32, 40)); a.put("b", (27, 40), (18, 40)); a.put("^", (23, 40)); a.put("r", (30, 40)); a.ls((11, 13, 41), (8, 10, 43)); a.put("@", (8, 44)); a.put("i", (10, 44)); a.f(15, 33, 43, 44); a.l(31, 33, 45); a.put("^", (22, 45), (27, 45)); a.put("b", (25, 45)); a.put("i", (19, 45)); a.put("*", (23, 42), (24, 42)); a.put("t", (34, 40), (13, 40)); 
a.f(2, 38, 28, 29); a.f(2, 3, 30, 47); a.ls((5, 7, 36), (4, 6, 33)); a.put("K", (6, 30)); a.put("b", (14, 30)); a.put("i", (20, 30)); a.f(24, 26, 33, 37); a.put("F", (25, 30), (25, 31), (25, 32)); a.put("z", (17, 33), (31, 33)); a.put("H", (29, 30)); a.f(37, 38, 33); a.put("@", (38, 34)); a.stone = (36.4, 30, "@", (38, 34)); a.f(39, 39, 34, 37); a.put("t", (11, 30), (28, 30)); a.put("f", (16, 30)); a.f(38, 38, 33, 33)
a.ls((42, 45, 27), (39, 41, 24), (43, 45, 21)); a.put("z", (42, 30)); a.f(10, 45, 18, 19); a.put("b", (34, 20), (22, 20)); a.put("i", (28, 20), (15, 20)); a.put("^", (18, 20), (19, 20), (31, 20)); a.put("=", (24, 23), (25, 23), (26, 23)); a.put("*", (18, 23), (19, 23), (24, 26)); a.put("c", (37, 20)); a.f(2, 3, 19, 27); a.room(2, 4, 20, 22, ()); a.f(5, 5, 20, 27); a.put("%", (5, 20), (5, 21)); a.f(2, 9, 18, 19); a.cut(6, 9, 18, 19); a.l(6, 7, 19); a.put("@", (2, 20)); a.put("i", (3, 20))
a.ls((7, 9, 15), (3, 5, 12)); a.f(0, 30, 8, 9); a.f(0, 1, 8, 20); a.put("K", (9, 10)); a.put("b", (15, 10), (26, 10)); a.put("U", (20, 10)); a.put("z", (18, 13), (24, 14)); a.ls((22, 25, 15)); a.put("*", (23, 17), (24, 17)); a.put("i", (12, 10)); a.ls((33, 36, 7), (39, 42, 5), (34, 36, 3)); a.put("z", (37, 8)); a.put("b", (41, 6)); a.f(31, 45, 13, 17); a.cut(31, 45, 13, 17)
a.f(8, 10, 2, 4); a.put("i", (28, 2), (20, 2)); a.put("^", (24, 2)); a.put("b", (15, 2)); a.put("D", (13, 2)); a.put("S", (4, 2)); a.cut(8, 10, 2, 4); a.put("t", (7, 2), (17, 2)); a.put("f", (10, 2), (31, 2)); a.put("r", (26, 2))
a.f(34, 35, 43, 45); a.f(36, 37, 48, 52); a.add("Y", (34, 48)); a.log(9, 12, 30, 37); a.bridge(22, 25, 10); a.add("j", (11, 30), (21, 40), (35, 20), (17, 10), (22, 2))

a = level("1-4 SNOWY RIDGE", 60, 50, "snow", weather="snow")          # over the mountain, then down through the ice cave
a.f(0, 59, 0, 1); a.put("P", (3, 2)); a.put("b", (9, 2)); a.put("r", (7, 2)); a.f(12, 16, 2, 3); a.f(17, 59, 2, 5); a.put("i", (14, 4)); a.put("b", (20, 6)); a.f(23, 59, 6, 9); a.ls((20, 22, 7)); a.put("z", (18, 9)); a.put("^", (25, 10)); a.f(28, 59, 10, 13); a.l(25, 27, 11); a.put("z", (24, 13)); a.put("i", (30, 14)); a.f(33, 59, 14, 17); a.ls((30, 32, 15)); a.put("b", (35, 18)); a.put("K", (34, 18)); a.f(39, 59, 18, 31); a.put("U", (37, 18)); a.f(33, 38, 25, 25); a.cut(37, 38, 25); a.put("i", (34, 26)); a.ls((28, 31, 27), (23, 26, 29)); a.put("z", (30, 30), (26, 32)); a.put("*", (29, 29), (24, 31)); a.f(14, 20, 27); a.put("b", (17, 28)); a.put("@", (14, 28)); a.put("i", (15, 28)); a.put("z", (21, 31)); a.ls((28, 31, 31), (33, 36, 33)); a.put("i", (34, 34))
a.f(39, 59, 32, 35); a.put("b", (41, 36)); a.put("^", (44, 36), (45, 36)); a.ls((43, 46, 39)); a.put("*", (44, 41), (45, 41)); a.put("z", (47, 40)); a.f(49, 53, 36, 37); a.put("i", (51, 38)); a.cut(55, 57, 32, 35); a.f(58, 59, 32, 49); a.put("c", (49, 38)); a.put("z", (55, 39))
a.cut(42, 57, 24, 30); a.cut(55, 57, 24, 35); a.put("K", (55, 24)); a.f(49, 51, 27, 30); a.put("F", (50, 24), (50, 25), (50, 26)); a.put("i", (47, 24)); a.f(42, 43, 27, 27); a.put("@", (42, 28)); a.stone = None; a.cut(42, 44, 20, 23); a.put("z", (46, 28)); a.ls((45, 47, 25), ); a.put("t", (53, 24))
a.cut(42, 57, 11, 17); a.cut(42, 44, 18, 23); a.ls((42, 43, 20)); a.put("b", (47, 11)); a.put("^", (50, 11), (51, 11)); a.put("i", (54, 11)); a.put("z", (50, 15)); a.l(49, 52, 12); a.put("*", (50, 14), (51, 14)); a.cut(55, 57, 3, 10); a.ls((55, 56, 8), ); a.cut(27, 57, 3, 5); a.cut(27, 57, 6, 7); a.f(27, 57, 2, 2); a.put("b", (50, 3), (36, 3)); a.put("i", (44, 3)); a.put("H", (41, 3)); a.f(33, 34, 6); a.cut(33, 38, 7, 8); a.put("@", (33, 7)); a.stone = (36.2, 3, "@", (33, 7)); a.put("D", (31, 3)); a.put("S", (28, 3)); a.put("t", (52, 3), (39, 3)); a.put("V", (47, 3), (47, 4), (47, 5)); a.f(46, 48, 6, 7); a.put("z", (39, 6)); a.put("*", (54, 24), (43, 13))
a.cut(28, 31, 27); a.cut(33, 38, 26); a.add("Y", (34, 26)); a.p(".", 41, 3); a.p("H", 39, 3); a.log(43, 45, 3, 7); a.bridge(46, 49, 11); a.add("j", (44, 3), (52, 24), (19, 28), (35, 3))

a = level("1-5 BIG TEDDY LAIR", 50, 44, "ember", weather="jungle", arena=36)          # drop down the tower to the bear's den
a.f(0, 49, 0, 1); a.f(33, 35, 6, 43); a.f(36, 49, 22, 43); a.cut(36, 49, 22, 43); a.f(0, 1, 2, 33); a.put("P", (3, 36)); a.f(0, 10, 34, 35); a.put("b", (8, 36)); a.ls((13, 15, 34), (18, 20, 36)); a.put("z", (16, 38)); a.f(23, 32, 33, 34); a.put("i", (26, 35)); a.put("c", (24, 35)); a.put("z", (29, 38)); a.cut(30, 32, 33, 34); a.put("*", (14, 36), (19, 38)); a.f(28, 30, 38, 38); a.l(25, 27, 36); a.f(28, 30, 41); a.put("@", (29, 39)); a.put("i", (28, 39))
a.f(8, 32, 25, 26); a.f(11, 12, 30, 35); a.put("V", (11, 27), (11, 28), (11, 29), (12, 27), (12, 28), (12, 29)); a.put("b", (26, 27), (18, 27)); a.put("^", (22, 27), (23, 27)); a.put("i", (15, 27)); a.put("z", (20, 31)); a.ls((21, 24, 30)); a.put("*", (22, 32), (23, 32)); a.put("r", (28, 27)); a.f(2, 26, 16, 17); a.ls((3, 5, 24), (4, 7, 21)); a.put("K", (4, 18)); a.f(12, 14, 21, 24); a.put("F", (13, 18), (13, 19), (13, 20)); a.put("i", (10, 18)); a.put("b", (18, 18)); a.put("z", (16, 21), (24, 22)); a.f(26, 26, 22, 24); a.room(27, 27, 22, 24, ()); a.f(27, 27, 18, 19); a.cut(27, 27, 18, 24); a.put("H", (20, 18)); a.f(24, 25, 21); a.put("@", (24, 22)); a.stone = (22.4, 18, "@", (24, 22))
a.ls((29, 32, 15), (27, 29, 12)); a.f(10, 32, 9, 10); a.cut(27, 32, 9, 10); a.f(2, 3, 11, 15); a.put("b", (22, 11)); a.put("i", (16, 11)); a.put("^", (19, 11)); a.room(6, 9, 9, 13, ()); a.f(4, 9, 9, 10); a.f(10, 10, 11, 15); a.put("%", (10, 11), (10, 12)); a.put("@", (5, 11)); a.put("i", (7, 11)); a.f(2, 3, 9, 10); a.ls((28, 31, 7), (24, 26, 5), (29, 31, 3)); a.put("z", (27, 6)); a.put("b", (20, 2), (12, 2)); a.put("i", (16, 2)); a.put("t", (8, 2)); a.put("c", (6, 2)); a.put("*", (3, 2), (4, 2), (5, 2)); a.put("K", (31, 2)); a.put("o", (38, 2), (41, 2)); a.put("c", (39, 2)); a.put("T", (44, 2)); a.put("J", (47, 2))
a.f(17, 18, 18, 22); a.add("Y", (15, 18)); a.add("b", (22, 18)); a.log(33, 35, 2, 5); a.bridge(13, 16, 11); a.add("j", (25, 27), (6, 18), (20, 11), (24, 2), (9, 36))

# ---------------------------------------------------------------- WORLD 2
a = level("2-1 LILY POND", 70, 40, "pond", weather="pond")          # springs and clouds over open water, up and down in big waves
a.f(0, 9, 0, 1); a.put("P", (3, 2)); a.put("b", (7, 2)); a.ls((11, 13, 2), (15, 17, 4), (12, 14, 6)); a.f(17, 23, 7, 8); a.put("i", (20, 9)); a.put("z", (15, 9), (12, 9)); a.put("*", (12, 5), (16, 7)); a.put("U", (22, 9)); a.ls((25, 27, 13), (20, 22, 15), (17, 19, 16)); a.f(12, 17, 18); a.put("b", (15, 19)); a.put("K", (13, 19)); a.ls((8, 10, 20), (6, 8, 22)); a.f(0, 4, 24); a.put("@", (1, 25)); a.put("i", (3, 25)); a.put("z", (9, 25), (18, 23)); a.ls((19, 21, 20), (15, 17, 22), (19, 21, 24), (23, 25, 26)); a.put("*", (16, 24), (24, 28))
a.f(27, 33, 27, 28); a.put("b", (29, 29)); a.put("^", (32, 29)); a.put("M", (38, 28)); a.put("z", (36, 32), (41, 31)); a.f(43, 48, 26, 27); a.put("i", (46, 28)); a.put("K", (44, 28)); a.ls((50, 52, 29), (46, 48, 31)); a.put("*", (38, 31), (47, 33)); a.f(38, 43, 33); a.put("@", (39, 34)); a.put("i", (41, 34)); a.put("z", (45, 36)); a.ls((50, 53, 24), (55, 57, 21)); a.put("z", (53, 27)); a.f(48, 53, 17, 18); a.put("b", (51, 19)); a.put("c", (49, 19)); a.put("N", (44, 15)); a.f(34, 40, 12, 13); a.put("i", (37, 14)); a.put("z", (42, 19)); a.f(27, 31, 10, 11); a.put("r", (29, 12))
a.f(24, 31, 0, 5); a.put("U", (24, 6)); a.f(32, 33, 0, 26); a.f(34, 46, 0, 3); a.put("b", (42, 4)); a.put("i", (37, 4)); a.put("^", (39, 4)); a.f(49, 53, 0, 5); a.put("b", (51, 6)); a.f(56, 69, 0, 3); a.put("i", (58, 4)); a.put("D", (62, 4)); a.put("S", (67, 4)); a.put("t", (60, 4), (1, 2)); a.put("f", (65, 4), (5, 2)); a.ls((50, 52, 7), (54, 56, 9), (50, 52, 11), (53, 55, 13)); a.put("z", (54, 16), (47, 8)); a.f(56, 57, 14, 20); a.f(58, 69, 14, 15); a.f(68, 69, 16, 24); a.put("%", (57, 16), (56, 16), (56, 17), (57, 17)); a.f(58, 69, 20, 21); a.put("@", (66, 16)); a.put("i", (61, 16)); a.put("^", (64, 16))
a.cut(15, 17, 4); a.cut(12, 14, 6); a.add("Y", (9, 2)); a.log(59, 60, 4, 13); a.bridge(36, 39, 14); a.add("j", (59, 4), (18, 9), (47, 28), (44, 4), (52, 19))

a = level("2-2 QUACKERS SWAMP", 54, 42, "pond", weather="pond", arena=40, tint="deep")         # up the reeds, across, then a long drop to the duck
a.f(0, 53, 0, 1); a.f(37, 39, 6, 41); a.put("P", (3, 2)); a.put("b", (10, 2)); a.put("i", (17, 2)); a.put("^", (13, 2), (14, 2)); a.put("r", (7, 2)); a.f(22, 24, 2, 12); a.ls((18, 21, 3), (13, 15, 5), (18, 21, 7), (13, 15, 9), (18, 21, 11)); a.put("z", (16, 6), (11, 11)); a.f(4, 10, 7); a.put("@", (5, 8)); a.put("i", (7, 8)); a.put("*", (14, 7), (14, 11)); a.put("i", (23, 13)); a.ls((26, 29, 14), (21, 24, 16), (16, 19, 18)); a.f(4, 13, 19, 20); a.put("K", (11, 21)); a.put("b", (8, 21)); a.put("z", (14, 23), (25, 19)); a.put("U", (4, 21)); a.ls((7, 10, 26), (13, 16, 28)); a.put("z", (12, 31)); a.put("*", (8, 28), (9, 28))
a.f(19, 30, 29, 30); a.put("b", (28, 31)); a.put("i", (22, 31)); a.put("^", (24, 31), (25, 31)); a.ls((23, 26, 32)); a.put("z", (24, 36), (33, 33)); a.put("*", (24, 34), (25, 34)); a.f(19, 20, 34); a.put("@", (19, 35)); a.ls((33, 36, 28), (31, 33, 24), (35, 36, 21)); a.f(26, 33, 19, 19); a.put("c", (28, 20)); a.put("i", (30, 20)); a.put("z", (34, 25)); a.ls((34, 36, 16), (31, 33, 12)); a.f(25, 28, 9, 9); a.put("@", (25, 10)); a.put("b", (27, 10)); a.ls((34, 36, 8), (30, 32, 5)); a.put("z", (32, 9)); a.put("i", (30, 2)); a.put("b", (34, 2)); a.put("K", (36, 2)); a.put("o", (42, 2), (45, 2)); a.put("c", (43, 2)); a.put("T", (48, 2)); a.put("J", (51, 2)); a.put("t", (27, 2), (1, 2))
a.f(22, 24, 2, 28); a.cut(16, 19, 18); a.l(14, 17, 17); a.cut(21, 21, 16); a.add("Y", (19, 12)); a.log(37, 39, 2, 5); a.bridge(6, 9, 21); a.add("j", (29, 31), (13, 21), (32, 20), (28, 2), (9, 8), (20, 2))

# ---------------------------------------------------------------- SECRET LEVELS (a new friend waits at each sign)
a = level("COTTON CLOUD HOP", 34, 44, "cloud", weather="jungle", bonus="tangle")
a.f(0, 7, 0, 1); a.put("P", (3, 2)); a.put("M", (12, 3)); a.f(19, 23, 5); a.put("b", (21, 6)); a.put("N", (27, 9)); a.ls((20, 23, 13)); a.put("z", (16, 9), (24, 11)); a.put("M", (14, 14)); a.f(2, 7, 16); a.put("i", (5, 17)); a.put("K", (3, 17)); a.put("N", (11, 20)); a.f(15, 20, 24); a.put("U", (18, 25)); a.put("z", (14, 22), (22, 27)); a.ls((23, 26, 30)); a.put("M", (17, 32)); a.put("z", (20, 35)); a.f(5, 10, 34); a.put("b", (7, 35)); a.put("^", (9, 35)); a.put("N", (14, 37)); a.f(19, 33, 38, 39); a.put("i", (23, 40)); a.put("S", (30, 40)); a.put("*", (12, 6), (13, 6), (27, 12), (27, 13), (14, 17), (11, 23), (11, 24), (17, 35), (24, 32), (25, 32))
# made easier (playtest: "too hard"): cotton floor below, safe nets under the clouds, fewer enemies and no spikes, one more checkpoint
for x, y in ((16, 9), (24, 11), (14, 22), (22, 27), (20, 35), (9, 35), (5, 17), (23, 40)): a.p(".", x, y)
a.f(8, 33, 0, 1); a.ls((8, 16, 11), (24, 29, 11), (8, 12, 18), (21, 27, 24), (12, 21, 29), (11, 15, 35)); a.p("K", 16, 25); a.put("i", (15, 2)); a.add("j", (28, 40))
a = level("PILLOW FORT", 30, 46, "ember", weather="jungle", bonus="dozey")
a.f(0, 29, 0, 1); a.f(0, 0, 2, 45); a.f(29, 29, 2, 45); a.put("P", (3, 2)); a.put("i", (12, 2)); a.put("U", (18, 2)); a.l(21, 24, 7); a.f(25, 28, 8); a.put("b", (26, 9)); a.l(21, 23, 10); a.f(6, 20, 11, 12); a.put("i", (17, 13), (11, 13)); a.put("z", (14, 16), (22, 14)); a.l(3, 5, 11); a.put("U", (1, 11)); a.l(1, 2, 10); a.put("K", (8, 13)); a.l(3, 6, 17); a.f(8, 28, 18, 19); a.put("b", (13, 20), (20, 20)); a.put("^", (16, 20), (17, 20)); a.put("U", (26, 20)); a.put("z", (18, 23), (24, 24)); a.ls((20, 23, 25), (14, 17, 27)); a.f(5, 11, 29); a.put("i", (8, 30)); a.put("U", (2, 29)); a.l(2, 3, 28); a.put("K", (10, 30)); a.l(6, 8, 34); a.put("z", (11, 34)); a.l(11, 13, 36); a.f(16, 28, 37, 38); a.put("b", (19, 39)); a.put("S", (26, 39)); a.put("*", (18, 6), (19, 7), (1, 15), (2, 16), (26, 24), (27, 24), (2, 33), (3, 33))
# made harder (playtest): spikes, holes in the floors, more bees, and a buddy throw to reach the top
a.bridge(11, 14, 20); a.add("j", (24, 20), (22, 39)); a.put("^", (9, 2), (15, 2), (14, 13), (24, 39), (22, 39)); a.cut(12, 13, 11, 12); a.cut(22, 23, 18, 19)
a.put("z", (22, 5), (11, 15), (12, 24), (16, 30), (8, 23)); a.cut(6, 8, 34); a.cut(11, 13, 36); a.l(13, 15, 35); a.put("Y", (9, 30)); a.add("b", (6, 30), (16, 13)); a.put("z", (14, 38))
a = level("LEAFY DROP", 32, 48, "jungle", weather="jungle", bonus="pan", tint="deep")
a.f(0, 31, 0, 1); a.put("P", (3, 42)); a.f(0, 9, 40, 41); a.put("b", (7, 42)); a.ls((12, 15, 39), (18, 21, 41)); a.put("z", (16, 43)); a.f(24, 31, 38); a.cut(29, 31, 38); a.put("i", (26, 39)); a.f(10, 31, 31, 32); a.put("^", (27, 33)); a.put("b", (22, 33)); a.put("i", (15, 33)); a.put("z", (19, 36)); a.ls((18, 21, 36)); a.ls((5, 7, 29), (1, 3, 26)); a.put("K", (12, 33)); a.f(0, 20, 22, 23); a.put("b", (8, 24)); a.f(12, 14, 27, 30); a.put("V", (13, 24), (13, 25), (13, 26)); a.put("i", (18, 24)); a.put("z", (24, 25)); a.ls((23, 26, 20), (28, 31, 17), (22, 25, 14)); a.put("z", (27, 16)); a.f(4, 20, 11, 12); a.put("b", (15, 13), (9, 13)); a.put("^", (12, 13), (18, 13)); a.ls((1, 3, 9), (5, 8, 6)); a.put("i", (6, 7)); a.put("z", (11, 7)); a.ls((14, 17, 5), (18, 20, 3)); a.put("b", (20, 2)); a.put("i", (14, 2)); a.put("S", (28, 2)); a.put("t", (24, 2), (10, 2)); a.put("*", (13, 41), (19, 43), (19, 38), (20, 38), (6, 31), (24, 22), (29, 19), (15, 7), (16, 7))
a.bridge(5, 8, 24); a.add("j", (18, 33), (6, 13), (24, 33))
a = level("BUTTON CAVERN", 40, 40, "snow", weather="snow", bonus="dino", tint="deep")
a.f(0, 39, 0, 39); a.cut(1, 38, 33, 38); a.cut(33, 38, 23, 32); a.cut(8, 38, 23, 28); a.cut(8, 13, 13, 22); a.cut(8, 38, 13, 18); a.cut(33, 38, 2, 12); a.cut(1, 38, 2, 8); a.put("P", (3, 33)); a.put("b", (12, 33), (22, 33)); a.put("^", (16, 33), (17, 33), (27, 33)); a.put("i", (24, 33)); a.put("z", (19, 37)); a.ls((15, 18, 34), (34, 36, 30), (35, 38, 27)); a.put("K", (36, 23)); a.put("z", (31, 26), (18, 26)); a.put("i", (28, 23)); a.f(23, 25, 26, 28); a.put("F", (24, 23), (24, 24), (24, 25)); a.put("b", (18, 23)); a.put("^", (21, 23), (15, 23)); a.ls((8, 10, 20), (11, 13, 17)); a.put("i", (17, 13)); a.put("b", (23, 13)); a.put("^", (20, 13), (27, 13), (28, 13)); a.put("z", (25, 17)); a.ls((26, 29, 16)); a.put("U", (31, 13)); a.ls((36, 38, 10), (33, 35, 6)); a.put("z", (30, 6)); a.put("i", (26, 2)); a.put("b", (20, 2)); a.put("^", (23, 2), (16, 2), (17, 2)); a.put("z", (14, 6)); a.put("i", (11, 2)); a.put("S", (4, 2)); a.put("*", (16, 36), (17, 36), (35, 32), (9, 22), (27, 18), (28, 18), (34, 8), (16, 5), (17, 5))
a.log(29, 31, 23, 28); a.add("j", (30, 23), (25, 13), (8, 2))
a = level("MOONLIT LILIES", 50, 34, "pond", weather="snow", bonus="froggy", tint="night")
a.f(0, 6, 0, 1); a.put("P", (2, 2)); a.ls((8, 10, 3), (12, 14, 5)); a.put("z", (11, 8)); a.put("U", (16, 4)); a.l(16, 17, 3); a.ls((20, 22, 11)); a.put("N", (25, 14)); a.f(28, 32, 17); a.put("i", (30, 18)); a.put("z", (23, 16), (28, 21)); a.ls((25, 27, 19), (20, 22, 21)); a.f(12, 17, 22); a.put("b", (14, 23)); a.put("K", (16, 23)); a.ls((8, 10, 24), (4, 6, 26)); a.put("z", (10, 27)); a.put("U", (1, 26)); a.l(1, 2, 25); a.put("M", (10, 29)); a.put("M", (19, 29)); a.put("z", (15, 32), (24, 31)); a.f(26, 31, 28); a.put("^", (29, 29)); a.ls((34, 36, 26), (38, 40, 23), (42, 44, 20)); a.put("z", (37, 28), (41, 25)); a.f(37, 41, 16); a.put("i", (39, 17)); a.ls((33, 35, 13), (37, 39, 10)); a.put("z", (36, 14)); a.ls((33, 35, 7)); a.f(38, 49, 4, 5); a.put("b", (41, 6)); a.put("S", (47, 6)); a.put("*", (9, 5), (13, 7), (21, 13), (30, 21), (5, 28), (15, 31), (35, 28), (39, 25), (43, 22), (38, 12))
a.add("j", (13, 23), (27, 29), (43, 6))

a = level("TREEHOUSE PARK", 68, 30, "jungle", weather="jungle", bonus="-")          # from a kid's drawing: waterfall, trees, swings, slide, treehouse
a.f(0, 67, 0, 1); a.put("P", (3, 2)); a.cut(19, 21, 0, 1); a.put("b", (15, 2)); a.ls((11, 14, 4), (16, 19, 6), (21, 24, 5)); a.put("*", (12, 6), (13, 6), (17, 8), (18, 8), (20, 5), (22, 7), (23, 7)); a.put("z", (20, 9)); a.put("t", (6, 2), (25, 2)); a.put("f", (10, 2), (17, 2), (38, 2), (52, 2))
a.put("w", (30, 7), (34, 7)); a.put("K", (26, 2)); a.put("*", (28, 6), (32, 6), (36, 6)); a.put("j", (37, 2)); a.ls((38, 41, 4), (43, 47, 5), (40, 42, 8), (35, 37, 10), (30, 33, 12), (25, 28, 13)); a.put("*", (26, 15), (27, 15), (31, 14), (36, 12)); a.put("z", (33, 15)); a.put("U", (42, 2)); a.put("c", (49, 2)); a.put("i", (47, 2))
a.put("K", (51, 2)); a.ls((52, 54, 3), (55, 61, 5), (52, 54, 7), (61, 63, 9), (53, 56, 11), (58, 61, 13)); a.put("*", (57, 7), (58, 7), (59, 7), (53, 9), (62, 11), (54, 13), (59, 15)); a.put("z", (58, 11)); a.f(62, 67, 14, 15); a.put("S", (66, 16)); a.put("M", (47, 13)); a.put("*", (47, 15), (48, 15))
a.k["decor"] = [["falls", 8, 2, 2.0], ["treehouse", 58, 2, 2.6], ["slide", 44.5, 2, 3.0], ["swingframe", 32.5, 2, 3.7], ["batty", 5, 2, 1], ["fizz", 27.6, 2, 1], ["snapper", 36, 11, 1], ["robo", 26.5, 14, 1], ["hatty", 56, 6, 1], ["shades", 60.6, 6, 1], ["ghosty", 59.5, 14, 1], ["shaggy", 64, 16, 1]]

# ---------------------------------------------------------------- checks
lib = ctypes.CDLL("/tmp/solve.so"); C = dict(EMPTY=0, SOLID=1, ONEWAY=2, SPIKE=3, BOUNCE=4)
def grid(q, blocks):
    G = np.zeros((q.h, q.w), np.uint8); R = q.rows()
    for y in range(q.h):
        for x in range(q.w):
            c = R[y][x]
            if c in "#lg" or (c == "=" and blocks): G[y, x] = 1
            elif c == "-": G[y, x] = 2
            elif c == "^": G[y, x] = 3
            elif c == "U": G[y, x:x+2] = 4
    for y in range(q.h):
        for x in range(q.w):
            if R[y][x] in "MN":
                for d in range(-MR, MR+1) if R[y][x] == "M" else range(-NR, NR+1):
                    for k in (-2, -1, 0, 1, 2):      # clouds are 4.5 tiles wide
                        xx, yy = (x+k+d, y) if R[y][x] == "M" else (x+k, y+d)
                        if 0 <= xx < q.w and 0 <= yy < q.h and G[yy, xx] == 0: G[yy, xx] = 2
    return G
def find(q, c): return [(x, y) for y, r in enumerate(q.rows()) for x, k in enumerate(r) if k == c]
def solve(q, blocks=True, stone=None):
    G = np.ascontiguousarray(grid(q, blocks)); (sx, sy), = find(q, "P"); N = 400000; M = 9000000; seen = np.zeros((q.h, q.w), np.uint8); ox, oy = np.zeros(N, np.float32), np.zeros(N, np.float32); fr, ac = np.zeros(N, np.int32), np.zeros(N, np.int32); oe = np.zeros(M*2, np.int32); ne = ctypes.c_int(); P = lambda a: a.ctypes.data_as(ctypes.c_void_p); f = ctypes.c_float; st = stone or (0, 0)
    n = lib.solve(q.w, q.h, P(G), f(sx*16+8), f((sy+1)*16), 1 if stone else 0, f(st[0]*16+8), f((q.h-st[1])*16), P(seen), P(ox), P(oy), P(fr), P(ac), N, P(oe), M, ctypes.byref(ne)); assert n < N; return n, seen, ox[:n], oy[:n], fr[:n], ac[:n], oe[:ne.value*2].reshape(-1, 2)
def check(q):
    bad = []; R = q.rows(); n, seen, ox, oy, fr, ac, E = solve(q); touch = lambda s, c: bool(s[c[1], c[0]]); goal = find(q, "S") or [(q.k["arena"]+2, q.h-3)]
    if not touch(seen, goal[0]): bad.append("GOAL not reachable")
    if not q.k.get("bonus"):      # buddy throws and crawling are really needed, not just decoration
        for fl, what in (((0, 1), "a buddy throw"), ((1, 0), "crawling")):
            lib.flags(*fl)
            if touch(solve(q)[1], goal[0]): bad.append(f"finishable without {what}")
        lib.flags(1, 1)
    n2, seen2, *_ = solve(q, False); need = q.stone[3] if q.stone else None
    for c in find(q, "@"):
        up = (c[0], q.h-1-c[1]); ok = touch(seen2, c)
        if need == up:
            if not touch(solve(q, True, q.stone[:2])[1], c): bad.append(f"stone heart {up} not reachable with the stone")
        elif not ok: bad.append(f"heart {up} not reachable")
    if len(find(q, "@")) != (0 if q.k.get("bonus") else 3): bad.append(f"{len(find(q, '@'))} hearts")
    for ch in "KDcb": bad += [f"{ch} at {(c[0], q.h-1-c[1])} floats" for c in find(q, ch) if R[c[1]+1][c[0]] not in "#-=lg"]
    for ch in "ijYrtfHS^BoT": bad += [f"{ch} at {(c[0], q.h-1-c[1])} floats" for c in find(q, ch) if R[c[1]+1][c[0]] not in "#-=lg"]
    for ch in "KD": bad += [f"{ch} at {(c[0], q.h-1-c[1])} not reachable" for c in find(q, ch) if not touch(seen, c)]
    # nobody may get stuck: every spot you can stand on must still lead to the goal
    gn = [i for i in range(n) if abs(ox[i]-goal[0][0]*16-8) < 14 and abs(oy[i]-(goal[0][1]+1)*16) < 20]; rev = collections.defaultdict(list); [rev[b].append(a_) for a_, b in E.tolist()]; good = set(gn); dq = collections.deque(gn)
    while dq:
        for a_ in rev[dq.popleft()]:
            if a_ not in good: good.add(a_); dq.append(a_)
    trap = sorted({(int(ox[i]//16), q.h-int(oy[i]//16)) for i in range(n) if i not in good and not (q.k.get("arena") and ox[i] > q.k["arena"]*16)})
    if trap: bad.append(f"TRAPS {trap[:12]}")
    plat = set()
    for y in range(q.h):
        for x in range(q.w):
            if R[y][x] == "-" and (x == 0 or R[y][x-1] != "-") :
                e = x
                while e < q.w and R[y][e] == "-": e += 1
                if not seen[y-1, x:e].any() and "U" not in R[y-1][x:e]: bad.append(f"ledge {(x, q.h-1-y)} never reached")
    path = []
    if gn:
        i = min(gn)
        while i >= 0: path.append((float(ox[i]), float(oy[i]), int(ac[i]))); i = int(fr[i])
    q.path = path[::-1]; en = sum(r.count(c) for r in R for c in "bzij"); jumps = sum(1 for p in q.path if (p[2] >> 8 & 3) != 1); print(f"{q.name:22s} {q.w}x{q.h} enemies {en:2d} jumps on route {jumps:2d} climb {max(p[1] for p in q.path)/16-min(p[1] for p in q.path)/16 if q.path else 0:.0f} tiles", "OK" if not bad else "\n   "+"\n   ".join(bad)); return bad
if __name__ == "__main__":
    only = sys.argv[1:]; allbad = [b for i, q in enumerate(LV) if not only or str(i) in only for b in check(q)]
    if only: sys.exit()
    if allbad: sys.exit("levels have problems - nothing written")
    o = "extends RefCounted\n## GENERATED by tools/levels/levels.py (every level is proven finishable there) - do not edit by hand.\n\nconst ALL := [\n"
    for q in LV: o += "\t{\"name\": \"%s\", \"theme\": \"%s\", \"weather\": \"%s\", \"tint\": \"%s\", \"arena_col\": %d, \"bonus\": \"%s\", \"decor\": %s, \"rows\": [\n%s\n\t]},\n" % (q.name, q.theme, q.k["weather"], q.k.get("tint", ""), q.k.get("arena", -1), q.k.get("bonus", "").strip("-"), json.dumps(q.k.get("decor", [])), "\n".join('\t\t"%s",' % r for r in q.rows()))
    open(os.path.join(HERE, "../../scripts/levels.gd"), "w").write(o+"]\n"); json.dump([[[round(x, 2), round(y, 2), c] for x, y, c in q.path] for q in LV], open(os.path.join(HERE, "paths.json"), "w"), separators=(",", ":")); print("wrote scripts/levels.gd")
