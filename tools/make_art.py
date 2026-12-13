#!/usr/bin/env python3
"""Generates every PNG in assets/ for Tigey's Adventure.

Run:  python3 tools/make_art.py      (needs Pillow)
All art is original pixel art drawn in code, GBC-style limited palettes.
Frame orders here MUST match the constants in scripts/*.gd (tools/audit.py checks).
"""
import math
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets")

PAL = {
    "K": (24, 16, 32),       # outline / black stripes
    "O": (232, 152, 40),     # Tigey orange (plush mustard-orange)
    "C": (248, 232, 192),    # Tigey cream (muzzle, belly, inner ears)
    "W": (248, 248, 248),    # bunny white
    "P": (240, 136, 160),    # bunny pink
    "G": (120, 128, 144),    # rock grey
    "L": (192, 200, 208),    # rock light
    "g": (104, 192, 72),     # grass light
    "d": (32, 120, 56),      # grass dark
    "b": (176, 112, 56),     # dirt
    "n": (112, 64, 32),      # dirt dark
    "s": (168, 152, 136),    # stone block
    "h": (120, 192, 112),    # far hills
    "H": (88, 160, 96),      # far hills shade
    "Y": (248, 216, 64),     # star yellow
    "R": (232, 64, 64),      # heart red
}

# ---------------------------------------------------------------- helpers

class Part:
    """A filled shape that gets its own 1px dark outline when composited."""
    def __init__(self):
        self.px = {}

    def ellipse(self, cx, cy, rx, ry, col):
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    self.px[(x, y)] = col
        return self

    def rect(self, x0, y0, x1, y1, col):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.px[(x, y)] = col
        return self

    def paint_ellipse(self, cx, cy, rx, ry, col):
        """Recolor existing pixels only (detail inside the shape)."""
        for (x, y) in list(self.px):
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                self.px[(x, y)] = col
        return self

    def dot(self, pts, col):
        for p in pts:
            if p in self.px:
                self.px[p] = col
        return self


class Canvas:
    def __init__(self, w, h, ox=0, oy=0):
        self.w, self.h = w, h
        self.ox, self.oy = ox, oy   # shifts the drawing inside a larger frame (head/fist room)
        self.px = {}

    def add(self, part, outline=True):
        if outline:
            for (x, y) in part.px:
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if (nx, ny) not in part.px:
                        self.px[(nx, ny)] = "K"
        for k, v in part.px.items():
            self.px[k] = v

    def set(self, pts, col):
        for p in pts:
            self.px[p] = col

    def image(self):
        img = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        for (x, y), c in self.px.items():
            x, y = x + self.ox, y + self.oy
            if 0 <= x < self.w and 0 <= y < self.h:
                img.putpixel((x, y), PAL[c] + (255,))
        return img


def sheet(frames, fw, fh):
    img = Image.new("RGBA", (fw * len(frames), fh), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        img.paste(f, (i * fw, 0))
    return img


def save(img, name):
    img.save(os.path.join(OUT, name))


# ---------------------------------------------------------------- Tigey
# 28x28 frames, facing RIGHT. Drawn on a 24x24 grid shifted by (2, 4) so ears and fist never clip.
TIGEY_FW, TIGEY_FH = 28, 28
TIGEY_FRAMES = ["idle0", "idle1", "walk0", "walk1", "walk2", "walk3",
                "jump", "fall", "punch0", "punch1", "punch2", "hurt"]


def tigey(pose):
    c = Canvas(TIGEY_FW, TIGEY_FH, ox=2, oy=4)
    hx, hy = 12.0, 8.0          # head centre
    bx, by = 11.0, 16.5         # body centre
    feet = [(8.0, 21.3), (14.5, 21.3)]   # back, front
    arm = (14.5, 16.5)          # front paw
    back_arm = None
    lean = 0
    body_ry = 4.0
    eyes = "open"
    tail_up = 0

    if pose == "idle1":
        hy += 1; by += 0.5; arm = (14.5, 17.0)
    elif pose.startswith("walk"):
        i = int(pose[-1])
        feet = [[(7.5, 21.3), (15.5, 21.3)],
                [(10.0, 21.3), (13.5, 20.3)],
                [(14.5, 21.3), (8.5, 21.3)],
                [(13.0, 20.3), (10.5, 21.3)]][i]
        if i in (1, 3):
            hy -= 1; by -= 1; arm = (14.0, 15.5)
        else:
            arm = (15.0, 16.5) if i == 0 else (12.5, 16.5)
        tail_up = 1 if i in (1, 3) else 0
    elif pose == "jump":
        feet = [(9.0, 19.8), (14.0, 20.0)]
        arm = (16.5, 12.5); back_arm = (6.5, 12.5)
        body_ry = 4.3; hy -= 1; tail_up = -1
    elif pose == "fall":
        feet = [(7.5, 21.6), (16.0, 21.6)]
        arm = (17.5, 14.5); back_arm = (5.5, 14.0)
        tail_up = 2
    elif pose == "punch0":
        lean = -1; arm = (8.5, 15.5)
    elif pose == "punch1":
        lean = 1; feet = [(7.0, 21.3), (16.0, 21.3)]
        arm = None
    elif pose == "punch2":
        arm = (17.0, 15.5)
    elif pose == "hurt":
        lean = -1; eyes = "shut"; arm = (16.0, 12.5); back_arm = (6.0, 12.0)
        feet = [(8.5, 20.8), (14.0, 21.3)]

    hx += lean; bx += lean

    # tail (behind everything) - orange with black tip, curls up
    tail = Part()
    pts = [(bx - 5, by + 1), (bx - 6.5, by + 0.5), (bx - 7.5, by - 0.5 - tail_up),
           (bx - 8, by - 2 - tail_up), (bx - 8, by - 3.5 - tail_up)]
    for (x, y) in pts:
        tail.ellipse(x, y, 1.0, 1.0, "O")
    tail.dot([(int(round(pts[-1][0])), int(round(pts[-1][1]))),
              (int(round(pts[-1][0])), int(round(pts[-1][1])) - 1)], "K")
    tail.dot([(int(round(pts[2][0])), int(round(pts[2][1])))], "K")
    c.add(tail)

    if back_arm:
        c.add(Part().ellipse(back_arm[0], back_arm[1], 1.6, 1.6, "O"))

    # back foot, body, front foot
    c.add(Part().ellipse(feet[0][0], feet[0][1], 2.1, 1.4, "O"))
    body = Part().ellipse(bx, by, 4.8, body_ry, "O")
    body.paint_ellipse(bx + 1.6, by + 0.6, 2.4, 2.8, "C")    # cream belly
    body.dot([(int(bx) - 4, int(by) - 1), (int(bx) - 4, int(by)),
              (int(bx) - 3, int(by) + 2)], "K")             # side stripes
    c.add(body)
    front = Part().ellipse(feet[1][0], feet[1][1], 2.1, 1.4, "O")
    c.add(front)

    # ears (round, cream inside) then head over them
    for ex, ey in ((hx - 4.5, hy - 5.0), (hx + 4.0, hy - 5.5)):
        ear = Part().ellipse(ex, ey, 2.2, 2.2, "O")
        ear.dot([(int(round(ex)), int(round(ey)))], "C")
        c.add(ear)
    head = Part().ellipse(hx, hy, 6.4, 5.8, "O")
    head.paint_ellipse(hx + 2.6, hy + 2.4, 3.6, 2.7, "C")    # muzzle
    ix, iy = int(round(hx)), int(round(hy))
    head.dot([(ix - 1, iy - 5), (ix - 1, iy - 4), (ix + 1, iy - 5), (ix + 3, iy - 5), (ix + 3, iy - 4),
              (ix - 5, iy - 1), (ix - 5, iy)], "K")          # forehead + cheek stripes
    if eyes == "open":
        head.dot([(ix + 1, iy - 2), (ix + 1, iy - 1),
                  (ix + 5, iy - 2), (ix + 5, iy - 1)], "K")
    else:
        head.dot([(ix, iy - 2), (ix + 1, iy - 1), (ix, iy),
                  (ix + 6, iy - 2), (ix + 5, iy - 1), (ix + 6, iy)], "K")
    head.dot([(ix + 3, iy + 1), (ix + 4, iy + 1)], "K")       # nose
    head.dot([(ix + 2, iy + 3), (ix + 3, iy + 4), (ix + 4, iy + 4), (ix + 5, iy + 3)], "K")  # smile
    c.add(head)

    # front arm / fist
    if pose == "punch1":
        armp = Part().rect(int(bx) + 3, int(by) - 2, int(bx) + 6, int(by), "O")
        c.add(armp)
        fist = Part().ellipse(bx + 8.5, by - 1.0, 2.3, 2.3, "O")
        fist.dot([(int(bx) + 8, int(by) - 1)], "C")
        c.add(fist)
    elif arm:
        c.add(Part().ellipse(arm[0] + lean, arm[1], 1.7, 1.7, "O"))
    return c.image()


# ---------------------------------------------------------------- Bunny
# 24x24 frames, facing RIGHT. Irritated: angry brows, frown, anger mark.
BUNNY_FRAMES = ["idle0", "idle1", "hop0", "hop1", "hurt"]


def bunny(pose):
    c = Canvas(24, 24)
    cx, cy, rx, ry = 11.5, 16.5, 5.8, 5.0
    ear_tilt = 0.0
    feet_y = 21.5
    eyes = "angry"
    mark = False
    if pose == "idle1":
        cy += 0.5; ry = 4.6; mark = True
    elif pose == "hop0":                      # crouch
        cy += 1; ry = 4.2; rx = 6.3; ear_tilt = 1
    elif pose == "hop1":                      # airborne stretch
        cy -= 2; ry = 5.4; rx = 5.3; ear_tilt = -1.5; feet_y = 20.0; mark = True
    elif pose == "hurt":
        eyes = "shut"; ear_tilt = 2

    # tail puff
    c.add(Part().ellipse(cx - 6.0, cy + 0.5, 1.6, 1.6, "W"))
    # ears (back then front), tall and stiff
    for ex, top, col in ((cx - 2.5, 4.5, "W"), (cx + 1.5, 3.5, "W")):
        ear = Part().ellipse(ex - ear_tilt, (top + cy - ry + 1) / 2 + 0.5, 1.7, (cy - ry + 1 - top) / 2 + 1.5, col)
        ear.paint_ellipse(ex - ear_tilt, (top + cy - ry + 1) / 2 + 1.0, 0.6, (cy - ry + 1 - top) / 2 - 0.5, "P")
        c.add(ear)
    # feet
    c.add(Part().ellipse(cx - 3.0, feet_y, 2.2, 1.3, "W"))
    body = Part().ellipse(cx, cy, rx, ry, "W")
    ix, iy = int(round(cx)), int(round(cy))
    if eyes == "angry":
        body.dot([(ix + 1, iy - 1), (ix + 1, iy), (ix + 2, iy), (ix + 4, iy - 1), (ix + 4, iy), (ix + 3, iy)], "K")  # eyes
        body.dot([(ix - 1, iy - 3), (ix, iy - 3), (ix + 1, iy - 2), (ix + 2, iy - 2),
                  (ix + 6, iy - 3), (ix + 5, iy - 3), (ix + 4, iy - 2), (ix + 3, iy - 2)], "K")  # V brows
        body.dot([(ix + 2, iy + 3), (ix + 3, iy + 2), (ix + 4, iy + 3)], "K")              # frown
        body.dot([(ix + 5, iy + 1), (ix - 1, iy + 1)], "P")                                # cheeks
    else:
        body.dot([(ix, iy - 2), (ix + 1, iy - 1), (ix, iy),
                  (ix + 5, iy - 2), (ix + 4, iy - 1), (ix + 5, iy)], "K")
        body.dot([(ix + 2, iy + 2), (ix + 3, iy + 2)], "K")
    c.add(body)
    c.add(Part().ellipse(cx + 3.0, feet_y, 2.2, 1.3, "W"))
    if mark:   # anger "vein" mark
        mx, my = 19, 5
        c.set([(mx, my), (mx + 2, my), (mx + 1, my + 1), (mx, my + 2), (mx + 2, my + 2)], "P")
        c.set([(mx - 1, my), (mx + 3, my), (mx - 1, my + 2), (mx + 3, my + 2)], "K")
    return c.image()


# ---------------------------------------------------------------- FX
FX_FRAMES = ["spark0", "spark1", "poof0", "poof1", "poof2"]   # 16x16


def fx(name):
    c = Canvas(16, 16)
    if name == "spark0":
        c.set([(8, 4), (8, 5), (8, 11), (8, 12), (4, 8), (5, 8), (11, 8), (12, 8)], "Y")
        c.set([(7, 7), (8, 7), (9, 7), (7, 8), (8, 8), (9, 8), (7, 9), (8, 9), (9, 9)], "W")
    elif name == "spark1":
        c.set([(8, 1), (8, 2), (8, 14), (8, 13), (1, 8), (2, 8), (14, 8), (13, 8),
               (4, 4), (12, 4), (4, 12), (12, 12)], "Y")
    else:
        i = int(name[-1])
        r = [3.0, 5.0, 6.5][i]
        p = Part()
        for a in range(5):
            ang = a * 2 * math.pi / 5 + i * 0.4
            p.ellipse(8 + math.cos(ang) * (r - 1.5), 8 + math.sin(ang) * (r - 1.5), 2.0 - i * 0.4, 2.0 - i * 0.4, "W")
        if i < 2:
            c.add(p)
        else:
            for k in p.px:
                c.px[k] = "W"
        if i >= 1:
            c.set([(1, 1), (14, 2), (2, 14), (13, 13)], "Y")
    return c.image()


# ---------------------------------------------------------------- Rocks
def rock_small():
    c = Canvas(16, 16)
    p = Part().ellipse(8.0, 9.5, 6.6, 5.6, "G")
    p.paint_ellipse(5.5, 7.0, 2.8, 1.8, "L")
    p.dot([(10, 7), (11, 8), (11, 9), (10, 10), (6, 12), (7, 12)], "K")     # crack
    c.add(p)
    return c.image()


def boulder():
    c = Canvas(32, 32)
    p = Part().ellipse(16.0, 18.5, 14.5, 12.8, "G")
    p.paint_ellipse(11.0, 12.0, 6.0, 3.5, "L")
    p.paint_ellipse(21.5, 22.0, 3.0, 2.0, "L")
    p.dot([(20, 12), (21, 13), (21, 14), (22, 15), (8, 21), (9, 22), (10, 22), (14, 26), (15, 25)], "K")
    c.add(p)
    return c.image()


def debris():
    c = Canvas(8, 8)
    p = Part().ellipse(3.5, 3.5, 2.2, 1.8, "G")
    p.dot([(2, 2), (3, 2)], "L")
    c.add(p)
    return c.image()


# ---------------------------------------------------------------- Tiles (16x16 atlas)
TILE_ORDER = ["grass", "dirt", "block", "flower", "tuft"]


def tile(name):
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    put = lambda x, y, k: img.putpixel((x, y), PAL[k] + (255,))
    if name in ("grass", "dirt"):
        for y in range(16):
            for x in range(16):
                k = "b"
                if (x * 7 + y * 13) % 11 == 0 or (x * 3 + y * 5) % 17 == 0:
                    k = "n"
                put(x, y, k)
        if name == "grass":
            for x in range(16):
                depth = 4 + (1 if (x % 4) in (1, 2) else 0)
                for y in range(depth):
                    put(x, y, "g")
                put(x, depth, "d")
                put(x, 0, "d")
            for x in (2, 7, 11, 14):
                put(x, 1, "d"); put(x, 2, "d")
    elif name == "block":
        for y in range(16):
            for x in range(16):
                put(x, y, "s")
        for x in range(16):
            put(x, 0, "K"); put(x, 15, "K"); put(x, 7, "K")
        for y in range(16):
            put(0, y, "K"); put(15, y, "K")
        for y in range(1, 7):
            put(8, y, "K")
        for y in range(8, 15):
            put(4, y, "K"); put(12, y, "K")
        for x in range(1, 7):
            put(x, 1, "L")
        for x in range(9, 15):
            put(x, 1, "L")
    elif name == "flower":
        for (x, y) in ((7, 15), (7, 14), (7, 13), (8, 12), (6, 13)):
            put(x, y, "d")
        for (x, y) in ((7, 9), (6, 10), (8, 10), (7, 11)):
            put(x, y, "P")
        put(7, 10, "Y")
    elif name == "tuft":
        for (x, y) in ((5, 15), (5, 14), (6, 13), (8, 15), (8, 14), (8, 13), (8, 12), (10, 15), (10, 14), (11, 13)):
            put(x, y, "d")
    return img


def hills():
    w, h = 128, 64
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    for x in range(w):
        t = x / w * 2 * math.pi
        top = 30 - 12 * math.sin(t) - 6 * math.sin(2 * t + 1.0) - 3 * math.sin(4 * t + 2.0)
        for y in range(int(top), h):
            k = "h"
            if y > top + 4 and x % 8 == 3 and y % 6 == 0:
                k = "H"
            img.putpixel((x, y), PAL[k] + (255,))
        img.putpixel((x, int(top)), PAL["H"] + (255,))
    return img


def cloud():
    c = Canvas(32, 16)
    p = Part()
    for (x, y, r) in ((9, 10, 4.5), (16, 7, 5.5), (23, 10, 4.5)):
        p.ellipse(x, y, r, r * 0.8, "W")
    p.rect(6, 10, 26, 13, "W")
    for k in p.px:
        c.px[k] = "W"
    return c.image()


def star():
    c = Canvas(16, 16)
    p = Part()
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        r = 6.5 if i % 2 == 0 else 3.0
        pts.append((8 + math.cos(ang) * r, 8.5 + math.sin(ang) * r))
    for y in range(16):
        for x in range(16):
            inside = False
            j = len(pts) - 1
            for i in range(len(pts)):
                xi, yi = pts[i]; xj, yj = pts[j]
                if ((yi > y) != (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi) + xi):
                    inside = not inside
                j = i
            if inside:
                p.px[(x, y)] = "Y"
    p.dot([(7, 7), (9, 7)], "K")
    c.add(p)
    return c.image()


def hearts():
    shape = [".##.##.", "#######", "#######", ".#####.", "..###..", "...#..."]
    img = Image.new("RGBA", (16, 8), (0, 0, 0, 0))
    for f, fill in enumerate(("R", None)):
        for y, row in enumerate(shape):
            for x, ch in enumerate(row):
                if ch == "#":
                    img.putpixel((f * 8 + x, y + 1), PAL[fill or "W"] + (255,) if fill or True else (0, 0, 0, 0))
        # outline
        base = {(x, y + 1) for y, row in enumerate(shape) for x, ch in enumerate(row) if ch == "#"}
        for (x, y) in base:
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if (nx, ny) not in base and 0 <= nx < 8 and 0 <= ny < 8:
                    img.putpixel((f * 8 + nx, ny), PAL["K"] + (255,))
        if fill is None:   # empty heart: dark inside
            for (x, y) in base:
                img.putpixel((f * 8 + x, y), PAL["G"] + (255,))
    return img


# ---------------------------------------------------------------- 3x5 font
FONT_ORDER = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!'.-:/ "
FONT_ROWS = """
A .#. #.# ### #.# #.#
B ##. #.# ##. #.# ##.
C .## #.. #.. #.. .##
D ##. #.# #.# #.# ##.
E ### #.. ##. #.. ###
F ### #.. ##. #.. #..
G .## #.. #.# #.# .##
H #.# #.# ### #.# #.#
I ### .#. .#. .#. ###
J ..# ..# ..# #.# .#.
K #.# #.# ##. #.# #.#
L #.. #.. #.. #.. ###
M #.# ### ### #.# #.#
N ##. #.# #.# #.# #.#
O .#. #.# #.# #.# .#.
P ##. #.# ##. #.. #..
Q .#. #.# #.# ##. .##
R ##. #.# ##. #.# #.#
S .## #.. .#. ..# ##.
T ### .#. .#. .#. .#.
U #.# #.# #.# #.# ###
V #.# #.# #.# #.# .#.
W #.# #.# ### ### #.#
X #.# #.# .#. #.# #.#
Y #.# #.# .#. .#. .#.
Z ### ..# .#. #.. ###
0 ### #.# #.# #.# ###
1 .#. ##. .#. .#. ###
2 ##. ..# .#. #.. ###
3 ##. ..# .#. ..# ##.
4 #.# #.# ### ..# ..#
5 ### #.. ##. ..# ##.
6 .## #.. ### #.# ###
7 ### ..# .#. .#. .#.
8 ### #.# ### #.# ###
9 ### #.# ### ..# ##.
! .#. .#. .#. ... .#.
' .#. .#. ... ... ...
. ... ... ... ... .#.
- ... ... ### ... ...
: ... .#. ... .#. ...
/ ..# ..# .#. #.. #..
"""
FONT = {line[0]: "".join(line[2:].split()) for line in FONT_ROWS.strip("\n").split("\n")}
FONT[" "] = "." * 15


def font():
    img = Image.new("RGBA", (4 * len(FONT_ORDER), 5), (0, 0, 0, 0))
    for i, ch in enumerate(FONT_ORDER):
        g = FONT[ch]
        assert len(g) == 15, (ch, len(g))
        for y in range(5):
            for x in range(3):
                if g[y * 3 + x] == "#":
                    img.putpixel((i * 4 + x, y), (255, 255, 255, 255))
    return img


# ---------------------------------------------------------------- touch buttons (24x24)
BUTTON_ORDER = ["left", "right", "jump", "punch"]
GLYPH_A = [".#.", "#.#", "###", "#.#", "#.#"]
GLYPH_B = ["##.", "#.#", "##.", "#.#", "##."]


def button(kind):
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    for y in range(24):
        for x in range(24):
            d = math.hypot(x - 11.5, y - 11.5)
            if d <= 10.5:
                img.putpixel((x, y), (248, 248, 248, 110))
            elif d <= 11.5:
                img.putpixel((x, y), (24, 16, 32, 200))
    ink = (24, 16, 32, 230)
    if kind in ("left", "right"):
        for i in range(6):
            for y in range(12 - i, 12 + i):
                x = 8 + i if kind == "left" else 15 - i
                img.putpixel((x, y), ink)
    else:
        g = GLYPH_A if kind == "jump" else GLYPH_B
        for y, row in enumerate(g):
            for x, ch in enumerate(row):
                if ch == "#":
                    for sy in range(2):
                        for sx in range(2):
                            img.putpixel((9 + x * 2 + sx, 7 + y * 2 + sy), ink)
    return img


def main():
    os.makedirs(OUT, exist_ok=True)
    save(sheet([tigey(p) for p in TIGEY_FRAMES], TIGEY_FW, TIGEY_FH), "tigey.png")
    save(sheet([bunny(p) for p in BUNNY_FRAMES], 24, 24), "bunny.png")
    save(sheet([fx(p) for p in FX_FRAMES], 16, 16), "fx.png")
    save(rock_small(), "rock.png")
    save(boulder(), "boulder.png")
    save(debris(), "debris.png")
    save(sheet([tile(t) for t in TILE_ORDER], 16, 16), "tiles.png")
    save(hills(), "hills.png")
    save(cloud(), "cloud.png")
    save(star(), "star.png")
    save(hearts(), "hearts.png")
    save(font(), "font.png")
    save(sheet([button(b) for b in BUTTON_ORDER], 24, 24), "buttons.png")
    icon = Image.new("RGBA", (24, 24), PAL["K"] + (255,))
    icon.paste(Image.new("RGBA", (22, 22), (168, 216, 248, 255)), (1, 1))
    t = tigey("idle0").crop((2, 4, 26, 28))
    icon.paste(t, (0, 0), t)
    save(icon.resize((96, 96), Image.NEAREST), "icon.png")
    print("art written to", OUT)


if __name__ == "__main__":
    main()
