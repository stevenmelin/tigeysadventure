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
    "E": (112, 144, 208),    # Ellie blue
    "e": (200, 212, 232),    # Ellie light blue-grey
    "A": (64, 152, 240),     # water
    "a": (208, 236, 255),    # water highlight
    "r": (156, 96, 52),      # teddy brown
    "t": (232, 184, 124),    # teddy tan
    "w": (208, 144, 80),     # crate wood
    "F": (240, 96, 32),      # flame orange-red
    # rainforest theme
    "j": (96, 176, 64),      # moss / leaf light
    "J": (32, 104, 48),      # jungle dark green
    "m": (120, 72, 40),      # rich soil
    "M": (72, 40, 24),       # soil dark
    "v": (96, 164, 104),     # far canopy
    "V": (60, 120, 88),      # far canopy shade
    "q": (44, 92, 72),       # far trunks
}
SKY = (176, 224, 200)        # misty rainforest sky (main.gd / project.godot clear colour)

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
FX_FRAMES = ["spark0", "spark1", "poof0", "poof1", "poof2", "splash0", "splash1", "flame0", "flame1", "zap0", "zap1"]   # 16x16


def fx(name):
    c = Canvas(16, 16)
    if name == "spark0":
        c.set([(8, 4), (8, 5), (8, 11), (8, 12), (4, 8), (5, 8), (11, 8), (12, 8)], "Y")
        c.set([(7, 7), (8, 7), (9, 7), (7, 8), (8, 8), (9, 8), (7, 9), (8, 9), (9, 9)], "W")
    elif name.startswith("flame"):
        i = int(name[-1])
        p = Part().ellipse(8.0, 9.5 - i, 4.2 - i * 0.6, 5.5 - i * 0.5, "F")
        p.paint_ellipse(8.0, 10.5 - i, 2.4, 3.2, "Y")
        p.dot([(8, 3 + i), (5, 5 + i), (11, 4 + i)], "F")
        c.add(p, outline=False)
        c.set([(8, 2 + i), (5, 4 + i), (11, 3 + i)], "F")
    elif name.startswith("zap"):
        i = int(name[-1])
        pts = [(2, 8), (4, 6), (6, 9), (8, 5), (10, 10), (12, 6), (14, 8)] if i == 0 else [(2, 6), (4, 10), (6, 5), (8, 11), (10, 6), (12, 10), (14, 7)]
        for (a, b), (x2, y2) in zip(pts, pts[1:]):
            for k in range(3):
                c.set([(a + (x2 - a) * k // 2, b + (y2 - b) * k // 2)], "Y")
        c.set([(8, 8)], "W")
    elif name.startswith("splash"):
        i = int(name[-1])
        pts = [(8, 8), (5, 6), (11, 6), (4, 10), (12, 10)] if i == 0 else [(3, 4), (13, 4), (2, 10), (14, 10), (8, 3)]
        for (x, y) in pts:
            c.set([(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)], "A")
            c.set([(x, y)], "a")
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
# Frame orders MUST match rock.gd
ROCK_FRAMES = ["intact", "crack", "split", "crumble"]            # 16x16
BOULDER_FRAMES = ["intact", "crack1", "crack2", "split", "crumble"]  # 32x32


def _rock_body(c, cx, cy, rx, ry, cracks, hl):
    p = Part().ellipse(cx, cy, rx, ry, "G")
    p.paint_ellipse(cx - rx * 0.35, cy - ry * 0.45, rx * 0.42, ry * 0.32, "L")
    for hx, hy, hrx, hry in hl:
        p.paint_ellipse(hx, hy, hrx, hry, "L")
    p.dot(cracks, "K")
    c.add(p)


def _rubble(c, cx, cy, spread, n, size):
    for i in range(n):
        ang = i * 2.4
        x = cx + math.cos(ang) * spread * (0.5 + (i % 3) * 0.25)
        y = cy + abs(math.sin(ang)) * spread * 0.4
        p = Part().ellipse(x, y, size, size * 0.8, "G")
        p.dot([(int(x) - 1, int(y) - 1)], "L")
        c.add(p)


def rock_small(stage="intact"):
    c = Canvas(16, 16)
    base = [(10, 7), (11, 8), (11, 9), (10, 10), (6, 12), (7, 12)]
    more = base + [(8, 6), (8, 7), (7, 8), (7, 9), (8, 10), (8, 11), (4, 9), (5, 10)]
    if stage == "intact":
        _rock_body(c, 8.0, 9.5, 6.6, 5.6, base, [])
    elif stage == "crack":
        _rock_body(c, 8.0, 9.5, 6.6, 5.6, more, [])
    elif stage == "split":
        for dx in (-1.6, 1.6):
            p = Part().ellipse(8.0 + dx * 1.6, 10.5, 3.6, 4.4, "G")
            p.paint_ellipse(7.0 + dx * 1.6, 8.5, 1.6, 1.2, "L")
            c.add(p)
    else:
        _rubble(c, 8.0, 12.0, 6.0, 5, 1.8)
    return c.image()


def boulder(stage="intact"):
    c = Canvas(32, 32)
    base = [(20, 12), (21, 13), (21, 14), (22, 15), (8, 21), (9, 22), (10, 22), (14, 26), (15, 25)]
    c1 = base + [(16, 10), (16, 11), (15, 12), (15, 13), (16, 14), (16, 15), (17, 16), (17, 17)]
    c2 = c1 + [(17, 18), (16, 19), (16, 20), (15, 21), (15, 22), (16, 23), (16, 24), (6, 16), (7, 17), (8, 17),
               (25, 20), (26, 21), (27, 21), (24, 24), (23, 25)]
    hl = [(21.5, 22.0, 3.0, 2.0)]
    if stage == "intact":
        _rock_body(c, 16.0, 18.5, 14.5, 12.8, base, hl)
    elif stage == "crack1":
        _rock_body(c, 16.0, 18.5, 14.5, 12.8, c1, hl)
    elif stage == "crack2":
        _rock_body(c, 16.0, 18.5, 14.5, 12.8, c2, hl)
    elif stage == "split":
        for dx in (-1, 1):
            p = Part().ellipse(16.0 + dx * 8.5, 21.0, 7.0, 9.5, "G")
            p.paint_ellipse(14.0 + dx * 8.5, 16.0, 3.0, 2.2, "L")
            p.dot([(16 + dx * 8, 22), (17 + dx * 8, 23)], "K")
            c.add(p)
    else:
        _rubble(c, 16.0, 25.0, 13.0, 8, 3.0)
    return c.image()


def debris(col="G", hi="L"):
    c = Canvas(8, 8)
    p = Part().ellipse(3.5, 3.5, 2.2, 1.8, col)
    p.dot([(2, 2), (3, 2)], hi)
    c.add(p)
    return c.image()


def wood_debris():
    c = Canvas(8, 8)
    p = Part().rect(1, 3, 6, 4, "w")
    p.dot([(2, 3), (5, 4)], "n")
    c.add(p)
    return c.image()


# ---------------------------------------------------------------- Ellie the elephant (28x28, facing right)
ELLIE_FRAMES = ["idle0", "idle1", "walk0", "walk1", "walk2", "walk3",
                "jump", "fall", "spit0", "spit1", "spit2", "hurt"]


def ellie(pose):
    c = Canvas(TIGEY_FW, TIGEY_FH, ox=2, oy=4)
    hx, hy = 12.5, 9.5
    bx, by = 11.0, 16.8
    feet = [(8.0, 21.3), (14.5, 21.3)]
    lean = 0
    trunk = "down"
    eyes = "open"
    cheek = 0.0
    if pose == "idle1":
        hy += 1; by += 0.4
    elif pose.startswith("walk"):
        i = int(pose[-1])
        feet = [[(7.5, 21.3), (15.5, 21.3)], [(10.0, 21.3), (13.5, 20.3)],
                [(14.5, 21.3), (8.5, 21.3)], [(13.0, 20.3), (10.5, 21.3)]][i]
        if i in (1, 3):
            hy -= 1; by -= 1
        trunk = "down" if i in (0, 2) else "swing"
    elif pose == "jump":
        feet = [(9.0, 19.8), (14.0, 20.0)]; hy -= 1; trunk = "up"
    elif pose == "fall":
        feet = [(7.5, 21.6), (16.0, 21.6)]; trunk = "swing"
    elif pose == "spit0":
        lean = -1; trunk = "up"; cheek = 0.8
    elif pose == "spit1":
        lean = 1; trunk = "straight"
    elif pose == "spit2":
        trunk = "swing"
    elif pose == "hurt":
        lean = -1; eyes = "shut"; trunk = "up"
        feet = [(8.5, 20.8), (14.0, 21.3)]
    hx += lean; bx += lean

    tail = Part()
    for (x, y) in ((bx - 5, by), (bx - 6.2, by - 0.5)):
        tail.ellipse(x, y, 0.8, 0.8, "E")
    tail.dot([(int(bx - 7), int(by - 1)), (int(bx - 7), int(by))], "K")
    c.add(tail)

    back = Part().ellipse(feet[0][0], feet[0][1], 2.2, 1.5, "E")
    back.dot([(int(feet[0][0]) + 1, int(feet[0][1]))], "e")
    c.add(back)
    body = Part().ellipse(bx, by, 5.0, 4.2, "E")
    body.paint_ellipse(bx + 1.6, by + 0.8, 2.4, 2.6, "e")
    c.add(body)
    front = Part().ellipse(feet[1][0], feet[1][1], 2.2, 1.5, "E")
    front.dot([(int(feet[1][0]) + 1, int(feet[1][1])), (int(feet[1][0]) + 2, int(feet[1][1]))], "e")
    c.add(front)

    # ears behind the head (front-ish view like Tigey), then head, then trunk
    for ex, erx, ery in ((hx - 5.2, 3.8, 4.4), (hx + 5.4, 2.8, 3.8)):
        ear = Part().ellipse(ex, hy + 0.5, erx, ery, "E")
        ear.paint_ellipse(ex, hy + 0.8, erx - 1.4, ery - 1.5, "e")
        c.add(ear)
    head = Part().ellipse(hx, hy, 6.0 + cheek, 5.6, "E")
    ix, iy = int(round(hx)), int(round(hy))
    if eyes == "open":
        head.dot([(ix, iy - 2), (ix, iy - 1), (ix + 4, iy - 2), (ix + 4, iy - 1)], "K")
    else:
        head.dot([(ix - 1, iy - 2), (ix, iy - 1), (ix - 1, iy), (ix + 5, iy - 2), (ix + 4, iy - 1), (ix + 5, iy)], "K")
    head.dot([(ix - 2, iy + 1), (ix + 6, iy + 1)], "e")                      # cheeks
    c.add(head)

    tx, ty = hx + 2.0, hy + 2.2
    tr = Part()
    if trunk == "down":
        pts = [(tx, ty), (tx + 0.3, ty + 1.6), (tx + 1.0, ty + 3.0), (tx + 2.2, ty + 3.4)]
    elif trunk == "swing":
        pts = [(tx, ty), (tx + 0.8, ty + 1.5), (tx + 2.2, ty + 2.4), (tx + 3.4, ty + 1.8)]
    elif trunk == "up":
        pts = [(tx, ty), (tx + 1.6, ty + 0.8), (tx + 3.0, ty - 0.2), (tx + 3.8, ty - 1.8)]
    else:   # straight, spraying
        pts = [(tx, ty), (tx + 1.8, ty + 0.4), (tx + 3.6, ty + 0.4), (tx + 5.2, ty + 0.2)]
    for (x, y) in pts:
        tr.ellipse(x, y, 1.2, 1.2, "E")
    c.add(tr)

    if trunk == "straight":
        tipx, tipy = int(round(tx + 5.2)), int(round(ty + 0.2))
        c.set([(tipx + 2, tipy - 1), (tipx + 3, tipy), (tipx + 2, tipy + 1)], "a")
    return c.image()


# ---------------------------------------------------------------- Teddy boss (48x52 frames, facing right)
BEAR_FW, BEAR_FH = 48, 52
BEAR_FRAMES = ["idle0", "idle1", "walk0", "walk1", "crouch", "jump", "hurt", "dizzy"]


def bear(pose):
    c = Canvas(BEAR_FW, BEAR_FH, oy=3)
    up = 0.0
    feet = [(16.0, 43.5), (30.0, 43.5)]
    arms = [(10.5, 31.0), (34.5, 31.5)]
    eyes = "angry"
    sq = 0.0
    if pose == "idle1":
        up = 1.0
    elif pose == "walk0":
        feet = [(13.0, 43.5), (31.0, 42.5)]; up = -1.0
    elif pose == "walk1":
        feet = [(18.0, 42.5), (28.0, 43.5)]
    elif pose == "crouch":
        up = 3.0; sq = 1.5; feet = [(14.0, 43.5), (32.0, 43.5)]
        arms = [(9.5, 34.0), (35.5, 34.5)]
    elif pose == "jump":
        up = -2.0; feet = [(17.0, 41.0), (29.0, 41.0)]
        arms = [(9.0, 25.0), (36.0, 25.0)]
    elif pose == "hurt":
        eyes = "shut"; arms = [(9.0, 26.0), (36.0, 27.0)]
    elif pose == "dizzy":
        eyes = "dizzy"; up = 2.0; arms = [(10.0, 35.0), (35.0, 35.0)]

    for fx_, fy in feet[:1]:
        c.add(Part().ellipse(fx_, fy, 4.2, 2.6, "r").paint_ellipse(fx_ + 1, fy, 2.0, 1.4, "t"))
    c.add(Part().ellipse(arms[0][0], arms[0][1] + up, 3.6, 3.6, "r"))
    body = Part().ellipse(22.5, 33.5 + up / 2, 12.0 + sq, 9.6 - sq / 2, "r")
    body.paint_ellipse(24.5, 34.5 + up / 2, 7.0, 6.6, "t")
    by = int(33 + up / 2)
    body.dot([(25, by - 3), (24, by - 2), (26, by - 2), (25, by), (24, by + 1), (26, by + 1), (25, by + 3)], "K")  # stitches
    c.add(body)
    for fx_, fy in feet[1:]:
        c.add(Part().ellipse(fx_, fy, 4.2, 2.6, "r").paint_ellipse(fx_ + 1, fy, 2.0, 1.4, "t"))

    hy = 15.5 + up
    for ex, ey in ((13.5, hy - 8.0), (31.5, hy - 8.5)):
        c.add(Part().ellipse(ex, ey, 4.4, 4.4, "r").paint_ellipse(ex, ey + 0.5, 2.2, 2.2, "t"))
    head = Part().ellipse(22.5, hy, 11.5, 9.6, "r")
    head.paint_ellipse(27.0, hy + 4.0, 5.2, 3.8, "t")
    hy_i = int(round(hy))
    head.dot([(27, hy_i + 2), (28, hy_i + 2), (29, hy_i + 2), (28, hy_i + 3)], "K")          # nose
    head.dot([(15, hy_i + 3), (16, hy_i + 4), (17, hy_i + 3), (16, hy_i + 2)], "K")          # head stitch
    if eyes == "angry":
        for ex in (21, 29):   # button eyes with holes
            head.dot([(ex + dx, hy_i - 3 + dy) for dx in range(3) for dy in range(3)], "K")
            head.dot([(ex + 1, hy_i - 2)], "t")
        head.dot([(19, hy_i - 7), (20, hy_i - 7), (21, hy_i - 6), (22, hy_i - 6), (23, hy_i - 5),
                  (33, hy_i - 7), (32, hy_i - 7), (31, hy_i - 6), (30, hy_i - 6), (29, hy_i - 5)], "K")  # brows
        head.dot([(25, hy_i + 7), (26, hy_i + 6), (27, hy_i + 6), (28, hy_i + 6), (29, hy_i + 6), (30, hy_i + 7)], "K")  # frown
    elif eyes == "shut":
        for ex in (21, 29):
            head.dot([(ex, hy_i - 3), (ex + 1, hy_i - 2), (ex + 2, hy_i - 1), (ex + 2, hy_i - 3), (ex, hy_i - 1)], "K")
        head.dot([(26, hy_i + 6), (27, hy_i + 7), (28, hy_i + 6), (29, hy_i + 7)], "K")
    else:
        for ex in (21, 29):
            head.dot([(ex, hy_i - 3), (ex + 1, hy_i - 2), (ex + 2, hy_i - 1), (ex + 2, hy_i - 3), (ex, hy_i - 1)], "K")
        head.dot([(26, hy_i + 6), (27, hy_i + 6), (28, hy_i + 6)], "K")
    c.add(head)
    c.add(Part().ellipse(arms[1][0], arms[1][1] + up, 3.6, 3.6, "r").paint_ellipse(arms[1][0] + 1, arms[1][1] + up, 1.6, 1.6, "t"))
    if eyes == "dizzy":
        for sx, sy in ((14, 2), (24, 0), (34, 3)):
            c.set([(sx, sy + 1), (sx + 1, sy), (sx + 1, sy + 1), (sx + 1, sy + 2), (sx + 2, sy + 1)], "Y")
    return c.image()


# ---------------------------------------------------------------- Jessica the bunny (24x24, facing right)
JESSICA_FRAMES = ["sad0", "sad1", "happy0", "happy1"]


def jessica(pose):
    c = Canvas(24, 24)
    cy = 17.0 if pose != "happy1" else 15.5
    happy = pose.startswith("happy")
    c.add(Part().ellipse(6.0, cy + 0.5, 1.6, 1.6, "W"))
    for ex, top in ((9.5, 4.5 + (cy - 17)), (13.5, 3.5 + (cy - 17))):
        ear = Part().ellipse(ex, (top + cy - 4) / 2 + 0.5, 1.7, (cy - 4 - top) / 2 + 1.5, "W")
        ear.paint_ellipse(ex, (top + cy - 4) / 2 + 1.0, 0.6, (cy - 4 - top) / 2 - 0.5, "P")
        c.add(ear)
    c.add(Part().ellipse(9.0, 21.5 if not happy or pose == "happy0" else 20.0, 2.2, 1.3, "W"))
    body = Part().ellipse(12.0, cy, 5.6, 4.8, "W")
    ix, iy = 12, int(round(cy))
    if happy:
        body.dot([(ix, iy - 1), (ix + 1, iy - 2), (ix + 2, iy - 1), (ix + 3, iy - 1), (ix + 4, iy - 2), (ix + 5, iy - 1)], "K")  # ^ ^
        body.dot([(ix + 2, iy + 2), (ix + 3, iy + 3), (ix + 4, iy + 2)], "K")
        body.dot([(ix, iy + 1), (ix + 5, iy + 1)], "P")
    else:
        body.dot([(ix + 1, iy - 1), (ix + 1, iy), (ix + 4, iy - 1), (ix + 4, iy)], "K")
        body.dot([(ix + 2, iy + 3), (ix + 3, iy + 2), (ix + 4, iy + 3)], "K")
        body.dot([(ix + 1, iy + 1 + (pose == "sad1"))], "a")   # tear
    c.add(body)
    c.add(Part().ellipse(15.0, 21.5 if not happy or pose == "happy0" else 20.0, 2.2, 1.3, "W"))
    # pink bow between the ears
    bx, byy = 11, int(round(cy)) - 5
    c.set([(bx - 1, byy - 1), (bx - 1, byy + 1), (bx, byy), (bx + 1, byy), (bx + 2, byy - 1), (bx + 2, byy + 1),
           (bx - 1, byy), (bx + 2, byy)], "P")
    if happy:
        c.set([(19, 6), (21, 6), (18, 7), (19, 7), (20, 7), (21, 7), (22, 7), (19, 8), (20, 8), (21, 8), (20, 9)], "R")
    return c.image()


def cage():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    put = lambda x, y, k: img.putpixel((x, y), PAL[k] + (255,))
    for x in range(1, 31):
        for y in (1, 2, 3, 28, 29, 30):
            put(x, y, "G")
        put(x, 0, "K"); put(x, 4, "K"); put(x, 27, "K"); put(x, 31, "K")
        put(x, 1, "L")
    for y in range(0, 32):
        put(0, y, "K"); put(31, y, "K")
    for bx in (5, 11, 17, 23, 28):
        for y in range(5, 27):
            put(bx, y, "K"); put(bx + 1, y, "L") if bx + 1 < 31 else None
    for (x, y) in ((14, 23), (15, 23), (16, 23), (14, 24), (16, 24), (13, 25), (14, 25), (15, 25), (16, 25), (17, 25), (13, 26), (17, 26)):
        put(x, y, "Y")
    return img


# ---------------------------------------------------------------- buddy crate, bone, water
def crate():
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    put = lambda x, y, k: img.putpixel((x, y), PAL[k] + (255,))
    for y in range(16):
        for x in range(16):
            edge = x in (0, 15) or y in (0, 15)
            inner = x in (1, 14) or y in (1, 14)
            put(x, y, "K" if edge else "n" if inner else "w")
    for x in range(2, 14):
        put(x, 5, "n"); put(x, 10, "n")
    star = [(7, 6), (8, 6), (6, 7), (7, 7), (8, 7), (9, 7), (7, 8), (8, 8), (6, 9), (9, 9)]
    for (x, y) in star:
        put(x, y, "Y")
    for (x, y) in ((7, 5), (8, 5), (5, 7), (10, 7), (6, 8), (9, 8), (5, 9), (10, 9), (6, 10), (9, 10), (7, 9), (8, 9)):
        put(x, y, "K")
    return img


SHOP_ICONS = ["zap", "flame", "shield"]   # 16x16, MUST match overlay.gd ITEMS order


def shop_icon(kind):
    c = Canvas(16, 16)
    if kind == "zap":
        p = Part().ellipse(7.5, 7.5, 5.5, 5.5, "A")
        p.paint_ellipse(7.5, 7.5, 3.2, 3.2, "Y")
        p.dot([(6, 6), (7, 6)], "W")
        c.add(p)
        c.set([(1, 3), (2, 2), (13, 2), (14, 3), (1, 12), (14, 12)], "Y")
    elif kind == "flame":
        fl = Part().ellipse(8.0, 6.0, 4.5, 5.5, "F")
        fl.paint_ellipse(8.0, 7.0, 2.6, 3.4, "Y")
        c.add(fl)
        fist = Part().ellipse(8.0, 11.5, 4.0, 3.2, "O")
        fist.dot([(6, 11), (8, 11), (10, 11)], "K")
        c.add(fist)
    else:   # shield
        p = Part()
        for y in range(1, 15):
            for x in range(2, 14):
                if y < 9 or abs(x - 7.5) < (15 - y) * 0.8:
                    p.px[(x, y)] = "E"
        p.paint_ellipse(7.5, 6.0, 3.0, 3.5, "e")
        p.dot([(7, 3), (8, 3), (7, 4), (8, 4), (6, 5), (9, 5)], "W")
        c.add(p)
    return c.image()


ZAP_FRAMES = ["a", "b"]   # 12x10 electric ball, MUST match pickups.gd ZAP_FRAME_COUNT


def zap_ball(f):
    c = Canvas(12, 10)
    p = Part().ellipse(5.5, 4.5, 3.4, 3.0, "Y")
    p.dot([(4, 3), (5, 3)], "W")
    c.add(p)
    sp = [(0, 2), (1, 7), (10, 1), (11, 6)] if f == "a" else [(0, 6), (1, 1), (10, 7), (11, 3)]
    c.set(sp, "A")
    return c.image()


def barrel():
    """16x16 throwable barrel (boss arena). Rolls when thrown."""
    c = Canvas(16, 16)
    p = Part().ellipse(7.5, 7.5, 6.2, 7.0, "w")
    for y in range(16):
        for x in (5, 10):
            if (x, y) in p.px:
                p.px[(x, y)] = "n"
    for x in range(16):
        for y in (3, 12):
            if (x, y) in p.px:
                p.px[(x, y)] = "K"
    p.dot([(3, 6), (3, 7), (3, 8)], "Y")
    c.add(p)
    return c.image()


def bone():
    shape = ["##......##", "###....###", ".########.", ".########.", "###....###", "##......##"]
    c = Canvas(14, 10)
    p = Part()
    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch == "#":
                p.px[(x + 2, y + 2)] = "W"
    p.dot([(4, 5), (5, 5), (6, 5), (7, 5), (8, 5), (9, 5)], "L")
    c.add(p)
    return c.image()


def water():
    c = Canvas(10, 8)
    p = Part().ellipse(4.5, 3.5, 3.0, 2.0, "A")
    p.dot([(3, 3), (4, 3), (3, 2)], "a")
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
                k = "m"
                if (x * 5 + y * 11) % 13 == 0 or (x * 7 + y * 3) % 19 == 0:
                    k = "M"
                put(x, y, k)
        for (x, y) in ((3, 10), (4, 10), (11, 13), (12, 13)):      # pebbles
            put(x, y, "G")
        if name == "grass":                       # thick moss with leafy edge and roots
            for x in range(16):
                depth = 4 + (2 if x % 5 in (1, 2) else 1 if x % 5 == 3 else 0)
                for y in range(depth):
                    put(x, y, "j")
                put(x, depth, "J")
                put(x, 0, "J")
            for x in (1, 6, 9, 13):
                put(x, 1, "J"); put(x, 2, "J")
            for (x, y) in ((4, 7), (4, 8), (5, 9), (12, 8), (12, 9)):  # roots
                put(x, y, "M")
            put(7, 1, "Y")
    elif name == "block":                         # mossy temple stone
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
        for x in range(1, 15):
            put(x, 1, "j"); put(x, 2, "J" if x % 3 == 0 else "j")
        for (x, y) in ((3, 3), (3, 4), (10, 3), (13, 3), (13, 4), (13, 5)):
            put(x, y, "J")
    elif name == "flower":                        # red rainforest bloom
        for (x, y) in ((7, 15), (7, 14), (7, 13), (8, 12), (6, 13), (5, 12), (9, 13), (10, 12)):
            put(x, y, "J")
        for (x, y) in ((7, 8), (6, 9), (8, 9), (5, 10), (9, 10), (7, 11), (6, 10), (8, 10)):
            put(x, y, "R")
        put(7, 9, "Y"); put(7, 10, "Y")
    elif name == "tuft":                          # fern
        fronds = [(3, 15), (4, 14), (5, 13), (6, 12), (2, 13), (3, 12), (5, 11),
                  (8, 15), (8, 14), (8, 13), (8, 12), (8, 11), (8, 10), (7, 9), (9, 9),
                  (13, 15), (12, 14), (11, 13), (10, 12), (13, 13), (12, 12), (11, 11)]
        for (x, y) in fronds:
            put(x, y, "J")
        for (x, y) in ((4, 13), (8, 12), (12, 13), (7, 11), (9, 11)):
            put(x, y, "j")
    return img


def hills():
    """Far rainforest layer, 128x88: tall trunks under a rolling canopy, bushes at the bottom."""
    w, h = 128, 88
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    put = lambda x, y, k: img.putpixel((x % w, y), PAL[k] + (255,)) if 0 <= y < h else None
    for tx, tw in ((10, 5), (37, 4), (60, 6), (88, 4), (110, 5)):        # trunks
        for y in range(18, h):
            for x in range(tx, tx + tw):
                put(x, y, "q" if x == tx else "V")
    for x in range(w):                                                    # canopy band
        t = x / w * 2 * math.pi
        bottom = 26 + 6 * math.sin(t * 3 + 0.5) + 3 * math.sin(t * 7)
        top = 4 + 4 * math.sin(t * 2 + 1.0) + 2 * math.sin(t * 5)
        for y in range(int(top), int(bottom)):
            k = "v"
            if y > bottom - 4 or ((x * 3 + y * 5) % 23 == 0):
                k = "V"
            put(x, y, k)
    for x in range(w):                                                    # undergrowth
        t = x / w * 2 * math.pi
        top = 66 - 6 * math.sin(t * 4 + 2.0) - 3 * math.sin(t * 9)
        for y in range(int(top), h):
            put(x, y, "V" if (x + y) % 11 else "q")
        put(x, int(top), "q")
    return img


def canopy_top():
    """Near leaves and vines hanging from the top of the screen, 128x40 (parallax layer)."""
    w, h = 128, 40
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    put = lambda x, y, k: img.putpixel((x % w, y), PAL[k] + (255,)) if 0 <= y < h else None
    for x in range(w):
        t = x / w * 2 * math.pi
        depth = int(7 + 3 * math.sin(t * 4) + 2 * math.sin(t * 11 + 1))
        for y in range(depth):
            put(x, y, "J" if y < depth - 1 else "K")
        if x % 6 == 2:
            put(x, depth - 2, "j")
    for vx, length in ((8, 30), (29, 18), (47, 36), (70, 24), (93, 33), (117, 20)):   # vines
        for y in range(6, length):
            put(vx + (1 if (y // 6) % 2 else 0), y, "J")
            if y % 5 == 0:
                put(vx + 2, y, "j"); put(vx - 1, y + 1, "j")
        put(vx, length, "j"); put(vx + 1, length + 1, "j")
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
FONT_ORDER = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!'.-:/+? "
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
+ ... .#. ### .#. ...
? ##. ..# .#. ... .#.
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
BUTTON_ORDER = ["left", "right", "jump", "attack", "swap"]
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
    if kind == "swap":
        for x in range(6, 18):
            img.putpixel((x, 9), ink); img.putpixel((x, 14), ink)
        for i in range(1, 4):
            img.putpixel((17 - i, 9 - i), ink); img.putpixel((17 - i, 9 + i), ink)
            img.putpixel((6 + i, 14 - i), ink); img.putpixel((6 + i, 14 + i), ink)
    elif kind in ("left", "right"):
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


SPEAKER_FRAMES = ["on", "off"]   # 16x14, MUST match main.gd SPEAKER_FRAME_COUNT


def speaker(state):
    c = Canvas(16, 14)
    body = Part().rect(2, 5, 4, 8, "W")
    for i in range(4):                          # cone
        body.rect(5 + i, 5 - i, 5 + i, 8 + i, "W")
    c.add(body)
    if state == "on":
        c.set([(11, 5), (11, 6), (11, 7), (11, 8), (13, 3), (14, 4), (14, 5), (14, 6), (14, 7), (14, 8), (14, 9), (13, 10)], "W")
        c.set([(12, 4), (12, 9), (10, 5), (10, 8)], "K")
    else:
        for i in range(4):
            c.set([(11 + i, 5 + i), (14 - i, 5 + i)], "R")
    return c.image()


def pause_icon():
    """16x14 HUD pause button: II"""
    c = Canvas(16, 14)
    c.add(Part().rect(4, 2, 6, 11, "W"))
    c.add(Part().rect(9, 2, 11, 11, "W"))
    return c.image()


def pals_icon():
    """48x48 app/home-screen icon: Tigey and Ellie side by side as pals, both facing right."""
    icon = Image.new("RGBA", (48, 48), (168, 216, 248, 255))
    d = icon.load()
    for x in range(48):
        top = 33 + (1 if (x % 6) in (2, 3) else 0)
        for y in range(top, 48):
            d[x, y] = PAL["g"] + (255,) if y < top + 3 else PAL["b"] + (255,)
        d[x, top + 3] = PAL["d"] + (255,)
    for (cx, cy, r) in ((9, 8, 3.5), (14, 7, 4.2), (19, 8, 3.5)):     # little cloud
        for y in range(48):
            for x in range(48):
                if ((x - cx) / r) ** 2 + ((y - cy) / (r * 0.75)) ** 2 <= 1:
                    d[x, y] = PAL["W"] + (255,)
    t = tigey("idle0")
    e = ellie("idle0")
    icon.paste(e, (-1, 9), e)      # Ellie behind, Tigey leading - both facing right
    icon.paste(t, (19, 9), t)
    border = PAL["K"] + (255,)
    for i in range(48):
        d[i, 0] = d[i, 47] = d[0, i] = d[47, i] = border
    return icon


def main():
    os.makedirs(OUT, exist_ok=True)
    save(sheet([tigey(p) for p in TIGEY_FRAMES], TIGEY_FW, TIGEY_FH), "tigey.png")
    save(sheet([bunny(p) for p in BUNNY_FRAMES], 24, 24), "bunny.png")
    save(sheet([fx(p) for p in FX_FRAMES], 16, 16), "fx.png")
    save(sheet([rock_small(f) for f in ROCK_FRAMES], 16, 16), "rock.png")
    save(sheet([boulder(f) for f in BOULDER_FRAMES], 32, 32), "boulder.png")
    save(debris(), "debris.png")
    save(wood_debris(), "wood_debris.png")
    save(sheet([ellie(p) for p in ELLIE_FRAMES], TIGEY_FW, TIGEY_FH), "ellie.png")
    save(sheet([bear(p) for p in BEAR_FRAMES], BEAR_FW, BEAR_FH), "bear.png")
    save(sheet([jessica(p) for p in JESSICA_FRAMES], 24, 24), "jessica.png")
    save(cage(), "cage.png")
    save(crate(), "crate.png")
    save(bone(), "bone.png")
    save(barrel(), "barrel.png")
    save(sheet([shop_icon(k) for k in SHOP_ICONS], 16, 16), "shop_icons.png")
    save(sheet([zap_ball(f) for f in ZAP_FRAMES], 12, 10), "zap.png")
    save(water(), "water.png")
    save(sheet([tile(t) for t in TILE_ORDER], 16, 16), "tiles.png")
    save(hills(), "hills.png")
    save(canopy_top(), "canopy_top.png")
    save(star(), "star.png")
    save(font(), "font.png")
    save(sheet([button(b) for b in BUTTON_ORDER], 24, 24), "buttons.png")
    save(pals_icon().resize((192, 192), Image.NEAREST), "icon.png")
    save(sheet([speaker(f) for f in SPEAKER_FRAMES], 16, 14), "speaker.png")
    save(pause_icon(), "pause.png")
    import make_art_w2
    make_art_w2.main()
    print("art written to", OUT)


if __name__ == "__main__":
    main()
