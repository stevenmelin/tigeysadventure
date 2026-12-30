"""Packs the renders in /tmp into assets/woolly/ and writes scripts/woolly_data.gd (frame tables)."""
import glob, os, sys, json, numpy as np, cv2

OUT = os.path.join(os.path.dirname(__file__), "../../assets/woolly"); os.makedirs(OUT, exist_ok=True); U = 1.37; PXU = 135; CZ = 1.12; COS = np.cos(np.radians(9)); S = .72
rd = lambda p: cv2.imread(p, -1)
def bleed(im):  # spread colour under transparent pixels so linear filtering has no dark fringe
    a = im[..., 3:].astype(np.float32)/255; c = im[..., :3].astype(np.float32); b = cv2.GaussianBlur(c*a, (0, 0), 3); w = cv2.GaussianBlur(a, (0, 0), 3)[..., None]; f = b/np.maximum(w, 1e-3); im[..., :3] = np.where(a > .02, c, np.clip(f, 0, 255)).astype(np.uint8); return im
def res(im, w, h):
    f = im.astype(np.float32); f[..., :3] *= f[..., 3:]/255; f = cv2.resize(f, (w, h), interpolation=cv2.INTER_AREA); f[..., :3] /= np.maximum(f[..., 3:]/255, 1e-3); return np.clip(f, 0, 255).astype(np.uint8)
def save(n, im): cv2.imwrite(f"{OUT}/{n}.png", bleed(im))
if "--draft" in sys.argv:   # test packing while frames are still rendering: fill the gaps with the previous ones
    import shutil; shutil.rmtree("/tmp/spd", ignore_errors=True); shutil.copytree("/tmp/old/sp", "/tmp/spd"); shutil.copytree("/tmp/sp", "/tmp/spd", dirs_exist_ok=True)
SP = "/tmp/spd" if "--draft" in sys.argv else "/tmp/sp"
data = {}; HERO = ["idle", "run", "jump", "punch", "push", "hurt", "cheer", "duck", "crawl", "low", "hold", "holdrun", "holdjump", "ride"]; BOSS = ["idle", "walk", "crouch", "up", "down", "land", "hurt", "dizzy"]; MAP = ["front", "side", "back"]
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
def whiten(im, g=.45, lim=.14):   # white fur renders gray: lift only the near-neutral pixels
    c = im[..., :3].astype(np.float32)/255; m = c.max(2, keepdims=True); ne = np.clip((lim-(m-c.min(2, keepdims=True)))/lim*3, 0, 1); k = np.where(m > .22, np.clip(m, 1e-3, 1)**g/np.maximum(m, 1e-3), 1.); im[..., :3] = np.clip(c*(1+(k-1)*ne)*255, 0, 255).astype(np.uint8); return im
for f in glob.glob("/tmp/pr_*.png"):
    im = rd(f); n = os.path.basename(f)[3:-4]
    if n.startswith("cloud"): c = im[..., :3].astype(np.float32)/255; g_ = c.max(2, keepdims=True); k = np.where(np.abs(c-c.mean(2, keepdims=True)).max(2, keepdims=True) < .12, np.clip(g_, 1e-3, 1)**.42/np.maximum(g_, 1e-3), 1.); im[..., :3] = np.clip(c*np.where(g_ > .25, k, 1)*255, 0, 255).astype(np.uint8)      # bright white cotton
    if n == "tree_snow": im = whiten(im, .40, .22)
    if "yarnshot" not in f: save(n, im)
for f in glob.glob(f"{OUT}/kit_*")+glob.glob(f"{OUT}/yarnshot*"): os.remove(f)
def fade(im, edge, px): r = np.linspace(1, 0, px)[None, :, None] if edge == "right" else np.linspace(0, 1, px)[:, None, None]; f = im.astype(np.float32); (f[:, -px:, 3:] if edge == "right" else f[:px, :, 3:])[...] *= r; return f.astype(np.uint8)
if "--draft" in sys.argv:
    for t in ("rain", "snow", "pond", "ember", "cloud"):
        for k in ("fill", "top", "cap", "side", "bottom", "ledge"): cv2.imwrite(f"{OUT}/fl_{t}_{k}.png", rd(f"/tmp/fl_jungle_{k}.png")); cv2.imwrite(f"{OUT}/fl_{t}_sider.png", rd("/tmp/fl_jungle_side.png")[:, ::-1])
for f in glob.glob("/tmp/fl_*.png"):
    n = os.path.basename(f)[:-4]; im = rd(f)
    if ("snow" in n and not n.endswith(("fill", "side", "bottom"))) or "cloud" in n: im = whiten(im, .42, .30)
    if n.endswith("_fill"): a = im[..., 3:].astype(np.float32)/255; cv2.imwrite(f"{OUT}/{n}.png", (im[..., :3]*a+im[..., :3][a[..., 0] > .9].mean(0)*(1-a)).astype(np.uint8)); continue
    if n.endswith("_side"): im = fade(im, "right", 34); save(n, im); save(n+"r", im[:, ::-1].copy()); continue
    save(n, fade(im, "top", 24) if n.endswith("_bottom") else im)
for k in ("bee", "pins", "inch"): save(k, res(np.hstack([rd(f"/tmp/sp/{k}_{i:02d}.png") for i in range(4)]), 800, 200))
for n in ("left", "right", "up", "down", "a", "b", "x", "y", "start", "select", "pause", "sound", "mute", "shield", "map1", "map2"): save("ui_"+n, rd(f"/tmp/ui_{n}.png"))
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
    tint(l, l+"_snow", lambda h, s_, v: (h*0+110, (s_*0+(26 if k == 2 else 34)) if k else s_*.45, np.minimum(255*(v/255)**(.42 if k else .9), 252)))
    tint(l, l+"_pond", lambda h, s_, v: ((h+(-8 if k == 2 else 14 if k else 0)) % 180, s_*.85, v*1.08))
    tint(l, l+"_cloud", lambda h, s_, v: ((np.where(h < 100, 168, 130) if k == 2 else h*0+(150 if k else 100)), (s_*0+(58 if k == 2 else 44)) if k else s_*.38, np.minimum(255*(v/255)**(.42 if k else .85), 253)))
    tint(l, l+"_ember", lambda h, s_, v: (np.where(h > 80, 12, 8+h*.12) if k else h*0+14, s_*(.95 if k else .75), v*(.82 if k else 1.)))
for f in glob.glob(f"{OUT}/world_*"): os.remove(f)
def poses():   # small sheets (idle + cheer) for the title and buddy screens: a third of the memory of the full sheets
    for w in ("tigey", "froggy", "ellie", "tangle", "dozey", "pan", "dino"):
        d = data[w]; im = cv2.imread(f"{OUT}/{w}.png", -1); W, H = d["w"], d["h"]; fr = [d["anims"][a][0]+k for a in ("idle", "cheer") for k in range(d["anims"][a][1])]; n0 = d["anims"]["idle"][1]; o = np.zeros((4*H, 6*W, 4), np.uint8)
        for i, f in enumerate(fr): o[i//6*H:(i//6+1)*H, i%6*W:(i%6+1)*W] = im[f//d["cols"]*H:(f//d["cols"]+1)*H, f%d["cols"]*W:(f%d["cols"]+1)*W]
        assert len(fr) <= 24; cv2.imwrite(f"{OUT}/pose_{w}.png", o); data["pose_"+w] = dict(d, cols=6, rows=4, anims={"idle": [0, n0], "cheer": [n0, len(fr)-n0]})
poses()
def board():   # board game toys, pictures and playground (board.py), cropped so that feet touch the bottom edge
    for f in sorted(glob.glob("/tmp/bd_*.png")):
        n = os.path.basename(f)[:-4]; im = rd(f); ys, xs = np.where(im[..., 3] > 10); im = im[max(ys.min()-3, 0):ys.max()+3, max(xs.min()-3, 0):xs.max()+4].copy(); save(n, im)
board()
def buddies():   # one small picture of every hero, side by side, for the save files screen
    o = np.zeros((128, 7*128, 4), np.uint8)
    for i, w in enumerate(("tigey", "ellie", "tangle", "dozey", "pan", "dino", "froggy")):
        d = data["pose_"+w]; f = cv2.imread(f"{OUT}/pose_{w}.png", -1)[:d["h"], :d["w"]]; ys, xs = np.where(f[..., 3] > 20); f = f[ys.min():ys.max()+1, xs.min():xs.max()+1]; k = 122/max(f.shape[:2]); f = cv2.resize(f, None, fx=k, fy=k, interpolation=cv2.INTER_AREA); h, v = f.shape[:2]; o[125-h:125, i*128+(128-v)//2:i*128+(128-v)//2+v] = f
    cv2.imwrite(f"{OUT}/ui_buddies.png", o)
buddies()
gd = "extends RefCounted\n"+("## DRAFT\n" if "--draft" in sys.argv else "")+"## GENERATED by models/woolly/pack.py - do not edit by hand.\n\nconst PX_PER_UNIT := %.4f   # game px per render px for the heroes (each toy also has its own ppu)\nconst CHARS := %s\n" % (16/U/(PXU*S), json.dumps(data, indent="\t"))
open(os.path.join(os.path.dirname(__file__), "../../scripts/woolly_data.gd"), "w").write(gd)
