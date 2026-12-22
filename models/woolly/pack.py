"""Packs the renders in /tmp into assets/woolly/ and writes scripts/woolly_data.gd (frame tables)."""
import glob, os, sys, json, numpy as np, cv2
sys.path.insert(0, os.path.dirname(__file__)); import woolly_layout as L
OUT = os.path.join(os.path.dirname(__file__), "../../assets/woolly"); os.makedirs(OUT, exist_ok=True); U = 1.37; PXU = 135; CZ = 1.12; COS = np.cos(np.radians(9)); S = .72
rd = lambda p: cv2.imread(p, -1)
def bleed(im):  # spread colour under transparent pixels so linear filtering has no dark fringe
    a = im[..., 3:].astype(np.float32)/255; c = im[..., :3].astype(np.float32); b = cv2.GaussianBlur(c*a, (0, 0), 3); w = cv2.GaussianBlur(a, (0, 0), 3)[..., None]; f = b/np.maximum(w, 1e-3); im[..., :3] = np.where(a > .02, c, np.clip(f, 0, 255)).astype(np.uint8); return im
def res(im, w, h):
    f = im.astype(np.float32); f[..., :3] *= f[..., 3:]/255; f = cv2.resize(f, (w, h), interpolation=cv2.INTER_AREA); f[..., :3] /= np.maximum(f[..., 3:]/255, 1e-3); return np.clip(f, 0, 255).astype(np.uint8)
def save(n, im): cv2.imwrite(f"{OUT}/{n}.png", bleed(im))
if "--draft" in sys.argv:   # wiring test before every frame is rendered: borrow Froggy's frames
    import shutil
    N = dict(idle=8, run=12, jump=7, punch=2, push=2, hurt=1, cheer=8); rf = lambda p: glob.glob(p)
    def borrow(dst, src):
        if not os.path.exists(dst): shutil.copy(src, dst.replace("/tmp/sp/", "/tmp/spd/"))
    shutil.rmtree("/tmp/spd", ignore_errors=True); shutil.copytree("/tmp/sp", "/tmp/spd")
    fs = sorted(glob.glob("/tmp/sp/froggy_run_*")); big = lambda p, d, z: cv2.imwrite(d, cv2.resize(cv2.imread(p, -1), (z, z)))
    for w in ("tangle", "dozey", "pan", "dino"):
        for k, n in N.items():
            for i in range(n): borrow(f"/tmp/sp/{w}_{k}_{i:02d}.png", fs[i])
        for d in ("front", "side", "back"):
            for i in range(4): big(fs[i], f"/tmp/spd/map_{w}_{d}_{i}.png", 240); big(fs[i], f"/tmp/spd/map_tigey_{d}_{i}.png", 240)
    for w, ks in (("bunny", dict(hop=5, hit=1)), ("jessica", dict(sad=4, happy=8))):
        for k, n in ks.items():
            for i in range(n): borrow(f"/tmp/sp/{w}_{k}_{i:02d}.png", fs[i])
    for w in ("teddy", "quackers"):
        for k, n in dict(idle=4, walk=8, crouch=1, up=1, down=1, land=1, hurt=1, dizzy=4).items():
            for i in range(n): big(fs[i], f"/tmp/spd/{w}_{k}_{i:02d}.png", 800)
if "--draft" in sys.argv:
    for t in ("pond", "ember"):
        for p in ("mid", "cap", "one", "ledge"):
            if not os.path.exists(f"/tmp/kit_{t}_{p}.png"): shutil.copy(f"/tmp/kit_snow_{p}.png", f"/tmp/kit_{t}_{p}.png")
    for m in ("map1", "map2"):
        if not os.path.exists(f"/tmp/ui_{m}.png"): shutil.copy("/tmp/ui_logo.png", f"/tmp/ui_{m}.png")
SP = "/tmp/spd" if "--draft" in sys.argv else "/tmp/sp"
data = {}; HERO = ["idle", "run", "jump", "punch", "push", "hurt", "cheer"]; BOSS = ["idle", "walk", "crouch", "up", "down", "land", "hurt", "dizzy"]; MAP = ["front", "side", "back"]
CAST = [(w, HERO, 135, 480, 1.12, 1.) for w in ("tigey", "froggy", "ellie", "tangle", "dozey", "pan", "dino")]+[("pinky", ["hop", "hit"], 135, 480, 1.12, 1.), ("bunny", ["hop", "hit"], 135, 480, 1.12, 1.), ("jessica", ["sad", "happy"], 135, 480, 1.12, 1.), ("teddy", BOSS, 235, 800, 1.15, 1.85), ("quackers", BOSS, 235, 800, 1.15, 1.85)]+[("map_"+w, MAP, 68, 240, 1.12, .92) for w in ("tigey", "tangle", "dozey", "dino")]
def packed(who, order, pxu, sz, cz, big):
    fr, an = [], {}; sc = 1. if sz == 240 else S
    for k in order: f = sorted(glob.glob(f"{SP}/{who}_{k}_*.png")); assert f, (who, k); an[k] = [len(fr), len(f)]; fr += [rd(p) for p in f]
    m = np.max([f[..., 3] for f in fr], 0) > 8; ys, xs = np.where(m); c = sz//2; half = int(max(c-xs.min(), xs.max()-c))+4; y0, y1 = max(ys.min()-4, 0), min(ys.max()+5, sz)
    w, h = int(round(2*half*sc)), int(round((y1-y0)*sc)); cols = min(4096//w, 9, len(fr)); rows = -(-len(fr)//cols); sh = np.zeros((rows*h, cols*w, 4), np.uint8)
    for i, f in enumerate(fr): f = cv2.copyMakeBorder(f, 0, 0, c, c, cv2.BORDER_CONSTANT, value=(0, 0, 0, 0)); sh[i//cols*h:(i//cols+1)*h, i % cols*w:(i % cols+1)*w] = res(f[y0:y1, sz-half:sz+half], w, h)
    save(who, sh); data[who] = dict(cols=cols, rows=rows, w=w, h=h, foot=round((c+cz*COS*pxu-y0)*sc, 2), ppu=round(16/U*big/(pxu*sc), 5), anims=an); print(who, sh.shape, len(fr), flush=True)
for c_ in CAST: packed(*c_)
sh = np.hstack([rd(f"/tmp/sp/bone_{i:02d}.png") for i in range(12)]); save("bone", res(sh, 1152, 96)); save("poms", res(np.hstack([rd(f"/tmp/sp/pom_{j}.png") for j in range(3)]), 180, 60))
for f in glob.glob("/tmp/pr_*.png"): save(os.path.basename(f)[3:-4], rd(f))
for f in glob.glob("/tmp/kit_*.png"): save(os.path.basename(f)[:-4], rd(f))
for n in ("left", "right", "jump", "attack", "swap", "pause", "sound", "mute", "shield", "map1", "map2"): save("ui_"+n, rd(f"/tmp/ui_{n}.png"))
lg = rd("/tmp/ui_logo.png"); ys, xs = np.where(lg[..., 3] > 6); c = max(770-xs.min(), xs.max()-770); save("ui_logo", lg[ys.min():ys.max()+1, 770-c:770+c].copy())
g = np.random.default_rng(1); fe = sum(np.abs(np.fft.ifft2(np.fft.fft2(g.normal(0, 1, (512, 512)))*np.exp(-(np.fft.fftfreq(512)[None]*a)**2-(np.fft.fftfreq(512)[:, None]*b)**2)).real)*k for a, b, k in ((18, 3, 1.), (3, 18, 1.), (30, 30, 4.)))   # tileable matted-wool texture
fe = (fe-fe.mean())/fe.std(); cv2.imwrite(f"{OUT}/felt.png", np.dstack([np.where(fe > 0, 255, 0)]*3+[np.clip(np.abs(fe)*26, 0, 110)]).astype(np.uint8))
def soft(p, blur, haze, k, gain=1.):   # wrap-around blur + atmospheric haze
    f = rd(p).astype(np.float32); f[..., :3] *= f[..., 3:]/255; f = np.hstack([f[:, -60:], f, f[:, :60]]); f = cv2.GaussianBlur(f, (0, 0), blur)[:, 60:-60]; f[..., :3] = f[..., :3]/np.maximum(f[..., 3:]/255, 1e-3)*gain*(1-k)+np.array(haze[::-1])*255*k; return np.clip(f, 0, 255).astype(np.uint8)
save("far", soft("/tmp/farT.png", 1.5, (.66, .89, .94), .36, 1.1)); save("mid", soft("/tmp/midT.png", .9, (.56, .83, .85), .26)); cv2.imwrite(f"{OUT}/sky.png", soft("/tmp/skyT.png", 6, (.45, .78, .92), .35)[..., :3])
def tint(src, name, f):   # recolour a backdrop for another world
    im = cv2.imread(f"{OUT}/{src}.png", -1); hsv = cv2.cvtColor(im[..., :3], cv2.COLOR_BGR2HSV).astype(np.float32); o = np.clip(f(hsv[..., 0], hsv[..., 1], hsv[..., 2]), 0, 255); o = cv2.cvtColor(np.stack(o, -1).astype(np.uint8), cv2.COLOR_HSV2BGR); cv2.imwrite(f"{OUT}/{name}.png", np.dstack([o, im[..., 3]]) if im.shape[2] == 4 else o)
for l in ("sky", "far", "mid"):
    k = dict(sky=0, far=1, mid=2)[l]
    tint(l, l+"_rain", lambda h, s_, v: ((h+(22 if k else 6)) % 180, s_*(.62 if k else .55), v*(.80 if k else .78)))
    tint(l, l+"_snow", lambda h, s_, v: (h*0+108, s_*(.22 if k else .45), np.minimum(v*1.15+(70 if k else 10), 250)))
    tint(l, l+"_pond", lambda h, s_, v: ((h+(-8 if k == 2 else 14 if k else 0)) % 180, s_*.85, v*1.08))
    tint(l, l+"_ember", lambda h, s_, v: (np.where(h > 80, 12, 8+h*.12) if k else h*0+14, s_*(.95 if k else .75), v*(.82 if k else 1.)))
if "--props" in sys.argv: sys.exit()
for f in glob.glob(f"{OUT}/world_*"): os.remove(f)
tiles, C = [], 896
for x0 in range(0, L.W, 32):
    im = rd(f"/tmp/world_{x0:03d}.png")
    for cy in range(0, im.shape[0], C):
        for cx in range(0, im.shape[1], C):
            t = im[cy:cy+C, cx:cx+C]; ys, xs = np.where(t[..., 3] > 3)
            if len(ys) == 0: continue
            a, b, c, d = ys.min(), ys.max()+1, xs.min(), xs.max()+1; n = f"world_{len(tiles):02d}"; save(n, t[a:b, c:d].copy()); tiles.append([n, round((x0*112+cx+c)/7, 4), round((cy+a)/7, 4), round((d-c)/7, 4), round((b-a)/7, 4)])
gd = "extends RefCounted\n"+("## DRAFT\n" if "--draft" in sys.argv else "")+"## GENERATED by models/woolly/pack.py - do not edit by hand.\n\nconst PX_PER_UNIT := %.4f   # game px per render px for the heroes (each toy also has its own ppu)\nconst CHARS := %s\nconst WORLD := %s\nconst LEVEL := [\n%s\n]\n" % (16/U/(PXU*S), json.dumps(data, indent="\t"), json.dumps(tiles), "\n".join('\t"%s",' % r for r in L.ROWS))
open(os.path.join(os.path.dirname(__file__), "../../scripts/woolly_data.gd"), "w").write(gd); print("tiles", len(tiles))
