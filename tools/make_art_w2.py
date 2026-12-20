"""World 2 (Lily Pond) art: Froggy, Dino, Pinky, Quackers, bubble, golden bone, pond tiles/backdrop.
Run via make_art.py (main() calls make_art_w2.main())."""
from PIL import Image
from make_art import (PAL, Part, Canvas, sheet, save, TIGEY_FW, TIGEY_FH, BUNNY_FRAMES,
                      tile, TILE_ORDER, hills, canopy_top, bone)

PAL.update({
    "x": (112, 200, 56), "X": (56, 136, 40), "y": (236, 236, 160),          # Froggy
    "D": (72, 124, 80), "z": (44, 84, 56), "c": (240, 240, 224), "i": (196, 236, 208),  # Dino
    "Q": (252, 228, 110), "u": (255, 248, 200), "o": (248, 128, 32),        # Quackers
    "k": (240, 204, 220), "p": (204, 168, 200),                              # Pinky
    "N": (80, 160, 208), "S": (48, 112, 168), "T": (204, 176, 100),          # pond
    "U": (132, 100, 66), "Z": (90, 66, 44), "B": (88, 176, 88),
    "I": (128, 184, 168), "1": (92, 148, 132),
})

HERO_FRAMES = ["idle0", "idle1", "walk0", "walk1", "walk2", "walk3",
               "jump", "fall", "atk0", "atk1", "atk2", "hurt"]


def _hero_pose(pose):
    feet = [(8.0, 21.3), (14.5, 21.3)]
    dy = 0
    if pose == "idle1":
        dy = 1
    elif pose.startswith("walk"):
        i = int(pose[-1])
        feet = [[(7.5, 21.3), (15.5, 21.3)], [(10.0, 21.3), (13.5, 20.3)],
                [(14.5, 21.3), (8.5, 21.3)], [(13.0, 20.3), (10.5, 21.3)]][i]
        dy = -1 if i in (1, 3) else 0
    elif pose == "jump":
        feet = [(9.0, 22.0), (14.0, 22.3)]; dy = -1
    elif pose == "fall":
        feet = [(6.5, 21.0), (16.5, 21.0)]
    return feet, dy


def froggy(pose):
    c = Canvas(TIGEY_FW, TIGEY_FH, ox=2, oy=4)
    feet, dy = _hero_pose(pose)
    mouth = "smile"
    eyes = "open"
    if pose == "atk0":
        mouth = "open"
    elif pose == "atk1":
        mouth = "wide"
    elif pose == "atk2":
        mouth = "open"
    elif pose == "hurt":
        eyes = "shut"; mouth = "o"
    hx, hy = 12.5, 11.0 + dy
    bx, by = 11.0, 17.0 + dy * 0.5
    c.add(Part().ellipse(feet[0][0], feet[0][1], 3.0, 1.5, "x").paint_ellipse(feet[0][0] + 1.5, feet[0][1], 1.2, 1.0, "y"))
    c.add(Part().ellipse(bx, by, 4.8, 4.0, "x").paint_ellipse(bx + 1.5, by + 0.8, 2.4, 2.6, "y"))
    c.add(Part().ellipse(feet[1][0], feet[1][1], 3.0, 1.5, "x").paint_ellipse(feet[1][0] + 1.5, feet[1][1], 1.2, 1.0, "y"))
    for ex in (hx - 3.5, hx + 3.0):                       # eye bumps on top
        e = Part().ellipse(ex, hy - 5.0, 2.6, 2.4, "x").paint_ellipse(ex, hy - 5.0, 1.8, 1.6, "y")
        ix, iy = int(round(ex)), int(round(hy - 5.0))
        if eyes == "open":
            e.dot([(ix, iy), (ix + 1, iy), (ix, iy + 1), (ix + 1, iy + 1)], "K")
        else:
            e.dot([(ix - 1, iy), (ix, iy), (ix + 1, iy)], "K")
        c.add(e)
    head = Part().ellipse(hx, hy, 6.6, 4.6, "x").paint_ellipse(hx + 1.0, hy + 2.0, 5.0, 2.2, "y")
    ix, iy = int(round(hx)), int(round(hy))
    if mouth == "smile":
        head.dot([(ix - 3, iy), (ix - 2, iy + 1)] + [(x, iy + 2) for x in range(ix - 1, ix + 4)] + [(ix + 4, iy + 1), (ix + 5, iy)], "K")
    elif mouth == "o":
        head.dot([(ix + 1, iy + 1), (ix + 2, iy + 1), (ix + 1, iy + 2), (ix + 2, iy + 2)], "K")
    else:
        w = 2 if mouth == "open" else 3
        head.paint_ellipse(hx + 1.5, hy + 1.5, w + 1.0, 1.6, "K").paint_ellipse(hx + 2.0, hy + 2.0, w - 0.5, 0.8, "P")
    c.add(head)
    c.add(Part().ellipse(bx + 4.0, by + 0.5, 1.4, 1.4, "x"))   # little arm
    return c.image()


def dino(pose):
    c = Canvas(TIGEY_FW, TIGEY_FH, ox=2, oy=4)
    feet, dy = _hero_pose(pose)
    eyes = "open"
    swing = 0
    if pose == "atk0":
        swing = 1
    elif pose in ("atk1", "atk2"):
        swing = 2
    elif pose == "hurt":
        eyes = "shut"
    bx, by = 10.5, 16.5 + dy * 0.5
    hx, hy = 14.5, 9.0 + dy
    tail = Part()
    tpts = [(bx - 4.5, by + 1.0, 2.6), (bx - 7.0, by + 2.0, 2.0), (bx - 9.0, by + 2.6, 1.4)]
    if swing == 1:
        tpts = [(bx - 4.5, by - 0.5, 2.6), (bx - 6.8, by - 2.0, 2.0), (bx - 8.5, by - 3.5, 1.4)]
    for (x, y, r) in tpts:
        tail.ellipse(x, y, r, r * 0.8, "D")
    c.add(tail)
    for (x, y, _) in tpts:                                # tail spikes
        c.add(Part().ellipse(x, y - 2.2, 0.9, 0.9, "i"))
    c.add(Part().ellipse(feet[0][0], feet[0][1], 2.4, 1.5, "D").paint_ellipse(feet[0][0] + 1, feet[0][1], 1.4, 1.0, "c"))
    body = Part().ellipse(bx, by, 5.0, 4.4, "D").paint_ellipse(bx + 1.8, by + 1.0, 2.6, 3.0, "c")
    body.dot([(int(bx) - 3 + k * 2, int(by) - 2) for k in range(3)], "z")   # corduroy ribs
    c.add(body)
    for sx, sy in ((bx - 2.5, by - 4.6), (bx + 0.5, by - 5.2), (hx - 4.5, hy - 2.5), (hx - 2.0, hy - 4.6)):
        c.add(Part().ellipse(sx, sy, 1.1, 1.1, "i"))
    c.add(Part().ellipse(feet[1][0], feet[1][1], 2.4, 1.5, "D").paint_ellipse(feet[1][0] + 1, feet[1][1], 1.4, 1.0, "c"))
    head = Part().ellipse(hx, hy, 4.8, 4.2, "D").ellipse(hx + 3.8, hy + 1.6, 3.4, 2.6, "D")
    ix, iy = int(round(hx)), int(round(hy))
    head.dot([(ix + 6, iy), (ix + 4, iy)], "z")               # nostrils
    head.dot([(ix + 2, iy + 3), (ix + 3, iy + 3), (ix + 4, iy + 3), (ix + 5, iy + 3), (ix + 6, iy + 2)], "K")  # grin
    if eyes == "open":
        head.dot([(ix, iy - 2), (ix + 1, iy - 2), (ix, iy - 1), (ix + 1, iy - 1)], "K")
        head.dot([(ix, iy - 2)], "W")
    else:
        head.dot([(ix - 1, iy - 1), (ix, iy - 2), (ix + 1, iy - 1)], "K")
    c.add(head)
    c.add(Part().ellipse(bx + 4.5, by + 0.5, 1.3, 1.3, "D"))
    img = c.image()
    if swing == 2:      # spinning: mirrored body with swoosh arcs
        img = img.transpose(Image.FLIP_LEFT_RIGHT)
        for x in range(4, 24, 2):
            img.putpixel((x, 25), PAL["W"] + (255,))
        if pose == "atk2":
            img = img.transpose(Image.FLIP_LEFT_RIGHT)
    return img


def pinky(pose):
    c = Canvas(24, 24)
    cx, cy, rx, ry = 11.5, 16.5, 5.8, 5.0
    feet_y = 21.5
    ears = "down"
    eyes = "grump"
    if pose == "idle1":
        cy += 0.5; ry = 4.6
    elif pose == "hop0":
        cy += 1; ry = 4.2; rx = 6.3
    elif pose == "hop1":
        cy -= 2; feet_y = 20.0; ears = "out"
    elif pose == "hurt":
        eyes = "shut"
    c.add(Part().ellipse(cx - 6.0, cy + 0.5, 1.6, 1.6, "k"))
    if ears == "down":                                    # floppy ears hanging beside the head
        for ex in (cx - 4.5, cx + 4.0):
            c.add(Part().ellipse(ex, cy - 1.5, 1.8, 4.2, "k").paint_ellipse(ex, cy - 1.0, 0.7, 3.0, "P"))
    else:                                                 # helicopter ears, spread wide
        for ex in (cx - 7.0, cx + 6.5):
            c.add(Part().ellipse(ex, cy - ry - 0.5, 4.0, 1.6, "k").paint_ellipse(ex, cy - ry - 0.5, 2.8, 0.6, "P"))
    c.add(Part().ellipse(cx - 3.0, feet_y, 2.2, 1.3, "k"))
    body = Part().ellipse(cx, cy, rx, ry, "k").paint_ellipse(cx + 1.0, cy + 2.0, 3.5, 2.0, "W")
    ix, iy = int(round(cx)), int(round(cy))
    if eyes == "grump":   # half-lidded mischief
        body.dot([(ix, iy - 1), (ix + 1, iy - 1), (ix + 1, iy), (ix + 4, iy - 1), (ix + 5, iy - 1), (ix + 4, iy)], "K")
        body.dot([(ix + 2, iy + 2), (ix + 3, iy + 2)], "K")
        body.dot([(ix - 1, iy + 1), (ix + 6, iy + 1)], "P")
    else:
        body.dot([(ix, iy - 2), (ix + 1, iy - 1), (ix, iy), (ix + 5, iy - 2), (ix + 4, iy - 1), (ix + 5, iy)], "K")
    body.paint_ellipse(cx - 3.0, cy + 1.5, 2.0, 2.0, "p")
    c.add(body)
    c.add(Part().ellipse(cx + 3.0, feet_y, 2.2, 1.3, "k"))
    return c.image()


QUACK_FRAMES = ["idle0", "idle1", "walk0", "walk1", "crouch", "fly", "hurt", "dizzy"]


def quackers(pose):
    c = Canvas(48, 52, oy=3)
    up = 0.0
    feet = [(17.0, 44.0), (29.0, 44.0)]
    wing = "down"
    eyes = "angry"
    if pose == "idle1":
        up = 1.0
    elif pose == "walk0":
        feet = [(14.0, 44.0), (31.0, 43.0)]; up = -1.0
    elif pose == "walk1":
        feet = [(19.0, 43.0), (27.0, 44.0)]
    elif pose == "crouch":
        up = 3.0
    elif pose == "fly":
        up = -2.0; wing = "up"; feet = [(18.0, 42.0), (28.0, 42.0)]
    elif pose == "hurt":
        eyes = "shut"; wing = "up"
    elif pose == "dizzy":
        eyes = "dizzy"; up = 2.0
    for fx_, fy in feet:
        c.add(Part().ellipse(fx_, fy, 4.6, 2.0, "o"))
    body = Part().ellipse(22.0, 31.0 + up / 2, 13.0, 11.0, "Q").paint_ellipse(24.0, 34.0 + up / 2, 8.0, 6.5, "u")
    c.add(body)
    wy = 30.0 + up / 2
    if wing == "down":
        c.add(Part().ellipse(13.0, wy, 4.5, 6.5, "Q").paint_ellipse(12.5, wy + 2, 2.5, 3.5, "u"))
    else:
        c.add(Part().ellipse(9.0, wy - 7, 6.5, 3.5, "Q").paint_ellipse(8.0, wy - 7, 4.0, 1.6, "u"))
    hy = 14.0 + up
    head = Part().ellipse(24.0, hy, 10.0, 9.0, "Q")
    hi = int(round(hy))
    if eyes == "angry":
        for ex in (24, 31):
            head.dot([(ex + dx, hi - 2 + dy) for dx in range(2) for dy in range(3)], "K")
        head.dot([(22, hi - 6), (23, hi - 5), (24, hi - 5), (25, hi - 4),
                  (34, hi - 6), (33, hi - 5), (32, hi - 5), (31, hi - 4)], "K")
    elif eyes == "shut":
        for ex in (24, 31):
            head.dot([(ex, hi - 2), (ex + 1, hi - 1), (ex, hi), (ex + 2, hi - 2), (ex + 2, hi)], "K")
    else:
        for ex in (24, 31):
            head.dot([(ex, hi - 2), (ex + 2, hi - 2), (ex + 1, hi - 1), (ex, hi), (ex + 2, hi)], "K")
    c.add(head)
    c.add(Part().ellipse(23.0, hy - 9.5, 1.2, 2.4, "Q"))      # head tuft
    c.add(Part().ellipse(26.0, hy - 10.0, 1.0, 2.0, "Q"))
    beak = Part().ellipse(36.0, hy + 3.5, 5.5, 2.2, "o").ellipse(35.0, hy + 5.5, 4.5, 1.6, "o")
    beak.dot([(x, int(round(hy + 4.5))) for x in range(32, 41)], "K")
    c.add(beak)
    if wing == "down":
        c.add(Part().ellipse(30.0, wy + 1, 3.5, 5.5, "Q"))
    if eyes == "dizzy":
        for sx, sy in ((14, 1), (24, 0), (34, 2)):
            c.set([(sx, sy + 1), (sx + 1, sy), (sx + 1, sy + 1), (sx + 1, sy + 2), (sx + 2, sy + 1)], "Y")
    return c.image()


def bubble():
    c = Canvas(10, 10)
    p = Part().ellipse(4.5, 4.5, 3.6, 3.6, "N").paint_ellipse(4.5, 4.5, 2.4, 2.4, "a")
    p.dot([(3, 3), (3, 2), (2, 3)], "W")
    c.add(p)
    return c.image()


def golden_bone():
    img = bone().resize((24, 15), Image.NEAREST) if bone().size[0] < 24 else bone()
    px = img.load()
    for y in range(img.size[1]):
        for x in range(img.size[0]):
            r, g, b, a = px[x, y]
            if a and r > 100:
                px[x, y] = (248, 216, 64, a) if r > 200 else (200, 144, 32, a)
    return img


def _remap(img, mapping):
    px = img.load()
    rgb = {PAL[a]: PAL[b] for a, b in mapping.items()}
    for y in range(img.size[1]):
        for x in range(img.size[0]):
            r, g, b, a = px[x, y]
            if a and (r, g, b) in rgb:
                px[x, y] = rgb[(r, g, b)] + (a,)
    return img


POND = {"j": "B", "J": "X", "m": "U", "M": "Z", "R": "o", "s": "T"}


def main():
    save(sheet([froggy(p) for p in HERO_FRAMES], TIGEY_FW, TIGEY_FH), "froggy.png")
    save(sheet([dino(p) for p in HERO_FRAMES], TIGEY_FW, TIGEY_FH), "dino.png")
    save(sheet([pinky(p) for p in BUNNY_FRAMES], 24, 24), "pinky.png")
    save(sheet([quackers(p) for p in QUACK_FRAMES], 48, 52), "quackers.png")
    save(bubble(), "bubble.png")
    save(golden_bone(), "golden_bone.png")
    save(_remap(sheet([tile(t) for t in TILE_ORDER], 16, 16), POND), "tiles_w2.png")
    save(_remap(hills(), {"v": "I", "V": "1", "q": "S"}), "hills_w2.png")
    save(_remap(canopy_top(), {"J": "X", "j": "B"}), "canopy_top_w2.png")
