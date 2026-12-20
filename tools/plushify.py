"""Plush / felt look pass over the finished pixel art (run after make_art.py).
Puffy shading (bright, lifted centres; darker seams toward the outline, lit from the top-left),
felt fabric grain, and dashed stitch seams on larger shapes. Idempotent guard: skips files already
listed in assets/.plush_done so it never double-processes."""
import os
import sys
import cv2
import numpy as np

ASSETS = os.path.join(os.path.dirname(__file__), "..", "assets")
SPRITES = ["tigey", "ellie", "tangle", "dozey", "pan", "froggy", "dino", "bunny", "pinky", "jessica",
           "bear", "quackers", "crate", "barrel", "rock", "boulder", "cage", "bone", "golden_bone",
           "tiles", "tiles_w2", "hills", "hills_w2", "canopy_top", "canopy_top_w2", "debris", "wood_debris", "icon"]
STITCH_MIN = 5.0   # only shapes at least this thick get visible stitches (keeps tiny sprites clean)


def plush(path, stitches=True, frame_seed=0, knit=False):
    img = cv2.imread(path, cv2.IMREAD_UNCHANGED)
    if img is None or img.ndim != 3 or img.shape[2] != 4:
        raise SystemExit(f"plushify: cannot read RGBA image {path}")
    bgr = img[:, :, :3].astype(np.int16)
    a = img[:, :, 3]
    lum = bgr.mean(axis=2)
    outline = (a > 0) & (lum < 46)
    fill = ((a > 0) & ~outline).astype(np.uint8)
    h, w = fill.shape
    dist = cv2.distanceTransform(fill, cv2.DIST_L2, 3)
    # local "thickness" so shading scales per shape
    thick = cv2.dilate(dist, np.ones((7, 7), np.uint8))
    t = np.clip(dist / np.maximum(thick, 1.0), 0, 1)
    puff = np.sqrt(t)                                      # rounded pillow profile
    # top-left light: compare with neighbour toward the light
    shift = np.zeros_like(dist)
    shift[1:, 1:] = dist[:-1, :-1]
    light = np.clip((dist - shift), -1, 1)                 # >0 = facing the light
    shade = 0.66 + 0.44 * puff + 0.10 * light
    # felt grain: deterministic per-pixel noise + soft horizontal weave
    yy, xx = np.mgrid[0:h, 0:w]
    rnd = np.sin((xx * 12.9898 + yy * 78.233 + frame_seed) * 1.0) * 43758.5453
    grain = (rnd - np.floor(rnd) - 0.5) * 18.0 + ((xx + yy) % 2) * 4.0
    out = bgr * shade[:, :, None] + grain[:, :, None]
    # 2.5D volume: cool blue-purple shadows toward the seams, warm glossy highlight on the lit crown
    cool = np.clip(0.5 - puff, 0, 0.5)[:, :, None] * np.array([28.0, -6.0, -14.0])   # BGR: more blue, less red
    out = out + cool
    spec = (np.clip((puff - 0.72) / 0.28, 0, 1) * (light > 0) * (thick >= 3.0))[:, :, None]
    out = out + spec * np.array([34.0, 44.0, 52.0])
    if knit:   # Woolly-World style knit: rows of V stitches, 4px wide x 3px tall
        kx = xx % 4
        ky = (yy + np.where(kx < 2, kx, 3 - kx)) % 3
        out = out * np.where(ky == 0, 0.80, np.where(ky == 1, 1.06, 0.97))[:, :, None]
    if stitches:
        seam = (dist >= 1.5) & (dist < 2.5) & (thick >= STITCH_MIN) & (((xx + yy) // 2) % 2 == 0)
        out[seam] = out[seam] * 0.72
    res = np.clip(out, 0, 255).astype(np.uint8)
    keep = fill.astype(bool)
    img[:, :, :3][keep] = res[keep]
    cv2.imwrite(path, img)


def main():
    done_path = os.path.join(ASSETS, ".plush_done")
    done = set(open(done_path).read().split()) if os.path.exists(done_path) else set()
    force = "--force" in sys.argv
    for i, name in enumerate(SPRITES):
        p = os.path.join(ASSETS, name + ".png")
        if not os.path.exists(p) or (name in done and not force):
            continue
        plush(p, stitches=name not in ("debris", "wood_debris", "bone", "golden_bone"), frame_seed=i, knit=name.startswith("tiles"))
        done.add(name)
    open(done_path, "w").write("\n".join(sorted(done)) + "\n")
    print("plushified:", len(done), "images")


if __name__ == "__main__":
    main()
