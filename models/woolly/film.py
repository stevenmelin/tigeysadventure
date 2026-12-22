"""Composites the pre-rendered layers + sprites into a playable-looking scene. film.py video|still"""
import cv2, numpy as np, glob, os, subprocess, sys, math
PX = 135; W, H = 1920, 1080; COS = math.cos(math.radians(9)); FPS = 30
def load(p): im = cv2.imread(p, -1); assert im is not None, p; im = im.astype(np.float32)/255; im[..., :3] *= im[..., 3:]; return im   # premultiplied
def layer(n, blur=0, haze=None, k=0, gain=1.):
    im = load(f"/tmp/lv_{n}.png"); im = cv2.resize(im, None, fx=H/im.shape[0], fy=H/im.shape[0], interpolation=cv2.INTER_CUBIC) if im.shape[0] != H else im
    im = np.clip(im, 0, 1); im[..., :3] *= gain
    if haze is not None: im[..., :3] = im[..., :3]*(1-k)+np.array(haze[::-1])*k*im[..., 3:]
    return np.clip(cv2.GaussianBlur(im, (0, 0), blur) if blur else im, 0, 1)
SKY = layer("sky"); m = cv2.GaussianBlur(SKY, (0, 0), 60); SKY = SKY*.5+m*.5; SKY[..., 3] = 1
FAR = layer("far", 2.6, (.62, .87, .93), .34, 1.12); MID = layer("mid", 1.3, (.55, .82, .84), .24); PLAY = layer("play"); NEAR = layer("near", 9)
SP = {}
for p in glob.glob("/tmp/sp/*.png"): n = os.path.basename(p)[:-4]; SP[n] = load(p)
def over(dst, src, x, y):
    x, y = int(round(x)), int(round(y)); h, w = src.shape[:2]; x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x+w, dst.shape[1]), min(y+h, dst.shape[0])
    if x1 <= x0 or y1 <= y0: return
    s = src[y0-y:y1-y, x0-x:x1-x]; d = dst[y0:y1, x0:x1]; d *= 1-s[..., 3:]; d += s[..., :3]
def para(dst, im, cam, f, base=0): x = (cam*f+base)*PX; x = min(max(x, 0), im.shape[1]-W-1); i = int(x); a = im[:, i:i+W]; dst *= 1-a[..., 3:]; dst += a[..., :3]
GROUND = [(-2, 4.0, 0), (4.0, 6.95, .95), (6.95, 7.25, 0), (8.65, 11.6, 0), (11.6, 14, 1.15), (14, 16.25, 2.2), (16.25, 17.45, 0)]
def gz(x): return max([z for a, b, z in GROUND if a <= x <= b] or [-9])
# --- choreography -> list of (x, z, sprite) per frame at 30fps
def path(who, x0, script):
    out, x, z, ph = [], x0, gz(x0), 0.
    for op, *a in script:
        if op == "run":
            while x < a[0]: x += a[1]/FPS; ph += a[1]/FPS/2.05; out.append((x, z, f"{who}_run_{int(ph*12) % 12:02d}"))
        elif op == "jump":   # to x1, apex height above the higher end, time
            x1, ap, T = a; z1 = gz(x1); out += [(x, z, f"{who}_jump_00")]*3; n = int(T*FPS); top = max(z, z1)+ap; g1 = math.sqrt(top-z); g2 = math.sqrt(top-z1); tu = g1/(g1+g2)
            for i in range(1, n+1):
                t = i/n; zz = top-(top-z)*(1-t/tu)**2 if t < tu else top-(top-z1)*((t-tu)/(1-tu))**2
                k = 1 if t < tu*.35 else 2 if t < tu*.8 else 3 if t < tu+(1-tu)*.35 else 4; out.append((x+(x1-x)*t, zz, f"{who}_jump_{k:02d}"))
            x, z = x1, z1; out += [(x, z, f"{who}_jump_05")]*3+[(x, z, f"{who}_jump_06")]*2
        elif op == "punch": out += [(x, z, f"{who}_punch_00")]*4+[(x+.12, z, f"{who}_punch_01")]*2+[(x+.16, z, f"{who}_punch_02")]*5+[(x+.08, z, f"{who}_punch_03")]*4
        elif op in ("idle", "cheer"):
            for i in range(int(a[0]*FPS)): out.append((x, z, f"{who}_{op}_{int(i*(.5 if op == 'cheer' else .33)) % 12:02d}"))
    return out
T = path("tigey", 1.4, [("idle", .7), ("run", 3.0, 3.6), ("jump", 4.7, .85, .62), ("run", 6.25, 3.8), ("jump", 9.35, 1.25, .86), ("run", 9.75, 3.0), ("punch",), ("run", 10.75, 3.6), ("jump", 12.2, .8, .62), ("run", 13.05, 3.4), ("jump", 14.75, .8, .64), ("run", 15.45, 3.2), ("cheer", 2.6)])
F = path("froggy", .05, [("idle", 1.0), ("run", 2.7, 3.5), ("jump", 4.5, 1.3, .74), ("run", 6.2, 3.8), ("jump", 9.05, 1.75, .98), ("idle", .25), ("run", 10.6, 3.6), ("jump", 12.0, 1.2, .72), ("run", 12.95, 3.4), ("jump", 14.35, 1.1, .72), ("cheer", 3)])
N = len(T); F = (F+[F[-1]]*N)[:N]; hit = next(i for i, a in enumerate(T) if a[2] == "tigey_punch_02")
BONES = [(8.0-math.cos(a)*1.15, 2.0+math.sin(a)*.75) for a in np.linspace(.35, math.pi-.35, 4)]+[(5.3+i*.55, 2.1) for i in range(2)]+[(10.75+i*.5, 2.3+i*.35) for i in range(2)]+[(9.45+i*.45, 3.5) for i in range(3)]
got = {}
for j, (bx, bz) in enumerate(BONES):
    for i in range(N):
        if any(abs(P[i][0]-bx) < .6 and -.35 < bz-P[i][1] < 2.2 for P in (T, F)): got[j] = i; break
g = np.random.default_rng(4); BUR = [(*g.normal(0, 1, 2)*[2.6, 1.2]+[1.6, 3.6], g.integers(3)) for _ in range(9)]
def frame(i, cam):
    img = np.zeros((H, W, 3), np.float32); para(img, SKY, cam, .06, .5); para(img, FAR, cam, .16, .4); para(img, MID, cam, .42, .6); para(img, PLAY, cam, 1)
    sx = lambda x: (x+1-cam)*PX; sy = lambda z: H/2-(z-1.8)*COS*PX
    def shadow(x, z):
        G = gz(x); 
        if G < -5: return
        d = max(0, z-G); a = .42*math.exp(-d*.7); r = .50-.08*min(d, 2); c = np.zeros((90, 200, 1), np.float32); cv2.ellipse(c, (100, 45), (int(r*PX), int(r*PX*.20)), 0, 0, 360, 1., -1, cv2.LINE_AA); c = cv2.GaussianBlur(c, (0, 0), 6)[..., None]*a
        over(img, np.dstack([c*0, c*0, c*0, c]), sx(x)-100, sy(G)-45)
    def spr(n, x, z, rot=0, cz=1.12, sc=1.):
        s = SP[n]; h = s.shape[0]
        if rot or sc != 1: s = np.clip(cv2.warpAffine(s, cv2.getRotationMatrix2D((h/2, h/2), rot, sc), (h, h), flags=cv2.INTER_LINEAR), 0, 1)
        fx, fy = sx(x)-h/2, sy(z)-h/2-cz*COS*PX; M = np.float32([[1, 0, fx-math.floor(fx)], [0, 1, fy-math.floor(fy)]]); over(img, cv2.warpAffine(s, M, (h, h)), math.floor(fx), math.floor(fy))
    for j, (bx, bz) in enumerate(BONES):
        k = i-got.get(j, 10**9)
        if k < 0: spr(f"bone_{(i//2+j*2) % 12:02d}", bx, bz+.06*math.sin(i*.14+j), cz=0)
        elif k < 9:   # stretches up, spins, shrinks away
            spr(f"bone_{(k*2) % 12:02d}", bx, bz+.75*math.sin(k/9*math.pi*.6), cz=0, sc=max(.05, 1.25-k*.13))
            for q in range(6): r = .25+.09*k; spr(f"pom_{q % 3}", bx+r*math.cos(q*1.05+.3), bz+.2+r*math.sin(q*1.05+.3), cz=0, sc=.38*(1-k/9))
    px, k = 11.05, i-hit
    if k < 0: shadow(px, 0); spr(f"pinky_hop_{(i//2) % 12:02d}", px, 0)
    elif k < 40: t = k/FPS; spr("pinky_hit_00", px+5.2*t, 6.0*t-9*t*t, rot=-560*t)
    for P in (F, T): x, z, n = P[i]; shadow(x, z); spr(n, x, z)
    if 0 <= k < 16:
        t = k/FPS
        for vx, vz, c in BUR: spr(f"pom_{c}", 10.85+vx*t, 1.0+vz*t-6*t*t, cz=0, sc=.75*(1-k/20))
    para(img, NEAR, cam, 1.22, .2)
    img = img[:, :, :3]; b = cv2.resize(cv2.GaussianBlur(cv2.resize(np.maximum(img-.72, 0), (W//4, H//4), interpolation=cv2.INTER_AREA), (0, 0), 14), (W, H)); img = 1-(1-np.clip(img, 0, 1))*(1-np.clip(b*.55, 0, 1))
    return (np.clip(img*VIG, 0, 1)*255+.5).astype(np.uint8)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); VIG = (1-.22*np.clip(((xx/W-.5)**2*1.6+(yy/H-.5)**2*1.6)-.15, 0, 1)*2)[..., None]
cam, cams, focus = 0., [], T[0][0]
for a in T: focus += (a[0]+.8-focus)*.09; cams.append(min(max(focus+1-W/PX/2, 0.02), 30-W/PX-.05))
if __name__ == "__main__":
    if sys.argv[1] == "still":
        for i in map(int, sys.argv[2:]): cv2.imwrite(f"/tmp/still_{i}.png", frame(i, cams[i]))
        print(N, hit)
    else:
        ff = subprocess.Popen(f"ffmpeg -y -v error -f rawvideo -pix_fmt bgr24 -s 1280x720 -r {FPS} -i - -c:v libx264 -crf 17 -preset medium -pix_fmt yuv420p -movflags +faststart /tmp/knitted_level.mp4".split(), stdin=subprocess.PIPE)
        for i in range(N): ff.stdin.write(cv2.resize(frame(i, cams[i]), (1280, 720), interpolation=cv2.INTER_AREA).tobytes())
        ff.stdin.close(); print("ffmpeg", ff.wait(), N/FPS, "s")
