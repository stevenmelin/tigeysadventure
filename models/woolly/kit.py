"""Modular knitted terrain: seamless 16 px tiles for any level. kit.py <theme> | props2
Sheet (112 px per tile, 18 cols x 5 rows of cells): col 0 = left end, cols 1-16 = seamless middle, col 17 = right end.
Row 0 = overhang above the surface, row 1 = surface tile, rows 2-4 = body (repeats)."""
from level import *; import level
U = 1.37; PT = 112; Y = math.cos(math.radians(9)); CPT, RPT = 12, 15
TH = dict(jungle=dict(top="#4f9e3a", band="#2f7f3c", hem="#e2c25a", a="#8a4e2c", b="#6d3a24"), rain=dict(top="#3f8f63", band="#27695a", hem="#b9d8d0", a="#6b5648", b="#50414a"),
          snow=dict(top="#f4f7ff", band="#c5d8f2", hem="#7fb2e6", a="#7a6f9a", b="#5c5480"), pond=dict(top="#8cc152", band="#4aa06a", hem="#ffd98a", a="#c08a4e", b="#a06a3c"), ember=dict(top="#d98b46", band="#a94f36", hem="#ffd36b", a="#5b3d46", b="#432b38"))
JIT = np.random.default_rng(3).normal(0, .07, (400, 16*CPT))
def slab(x0, n, z, T, capL, capR, h=4.0, phase=0):
    """n tiles wide starting at x0 (tile units, integer), stitch grid locked to the tile grid."""
    X0, W, r = x0*U, n*U, .20; y0, dep = -.62, 1.5; hs = [np.random.default_rng(40+i).uniform(-.035, .035) for i in range(16)]
    wob = lambda x: np.array([hs[int(i) % 16] for i in np.floor(np.ravel(x)/U)]).reshape(np.shape(x))*np.abs(np.sin(np.pi*np.asarray(x)/U))
    ex = 0 if capL else 2*U; eR = 0 if capR else 2*U; A, Bx = X0-ex, X0+W+eR; H_ = h*U
    def shape(x):   # plan offset near rounded ends: push back in y, no change in x -> grid stays aligned
        d = np.full(np.shape(x), 9.); 
        if capL: d = np.minimum(d, x-A)
        if capR: d = np.minimum(d, Bx-x)
        return np.where(d < r, r-np.sqrt(np.maximum(0, r*r-(r-np.clip(d, 0, r))**2)), 0)
    def side(u, v):
        x = A+u*(Bx-A); d = v*H_; e = np.where(d < .12, np.sqrt(np.maximum(0, .12**2-(.12-d)**2))-.12, 0)+.030*np.sin(np.clip(d-.5*U, 0, 99)*2*np.pi/(U/2))*(d > .5*U); return x, y0-e+shape(x), z+wob(x)-d
    n_ = int(round((Bx-A)/U)); c0 = int(round(A/U)); S = sheet(side, n_*24+1, int(h*48), flip=True); c = {k: lin(v) for k, v in T.items()}
    def cs(u, w, v):
        x = A+np.asarray(u)*(Bx-A); d = np.asarray(v)*H_/U; col = np.floor(np.asarray(u)*n_*CPT).astype(int)+c0*CPT; ph = (col % CPT)/CPT; edge = .30+.09*np.abs(ph*2-1)+.03*np.sign(np.sin(ph*2*np.pi*3))
        o = np.where((d < edge)[..., None], c["band"], c["a"]); row = np.floor((d-.5)*2).astype(int); o = np.where(((d >= edge) & (row % 2 == 1))[..., None], c["b"], o); o = np.where((np.abs(d-edge) < .04)[..., None], c["hem"], o)
        return o*(1+JIT[(np.asarray(v)*h*RPT).astype(int) % (RPT*3), col % (16*CPT)])[..., None]
    level.K.knit(S, n_*CPT, int(h*RPT), cs, jitter=0)
    Tp = sheet(lambda u, v: (A+u*(Bx-A), np.maximum(y0+.10+v*(dep-.1), y0+.05+shape(A+u*(Bx-A))), z+wob(A+u*(Bx-A))), n_*24+1, 12)
    level.K.knit(Tp, n_*CPT, None, lambda u, w, v: np.where((np.asarray(v) < .16)[..., None], c["hem"], c["top"])*(1+JIT[(np.asarray(v)*20).astype(int)+90, (np.floor(np.asarray(u)*n_*CPT).astype(int)+c0*CPT) % (16*CPT)])[..., None], jitter=0)
    xs = np.linspace(A, Bx, n_*24+1); level.K.cord(np.stack([xs, y0-.01+shape(xs), z+wob(xs)], -1), .05, c["hem"]*.95, smooth=False)
    if capL or capR: level.K.skin(sheet(lambda u, v: (A+.03+u*(Bx-A-.06), y0+.45+0*u, z-.05-v*(H_-.05)), 4, 4, flip=True), solid(c["b"]*.5))
    return c
def shot(name, w, h, cx, cz, spp=40):   # camera window in tiles
    cam = bpy.context.scene.camera; cam.location = (cx*U, -40*Y, cz+40*math.sin(math.radians(9))); cam.data.ortho_scale = max(w, h)*U; sc = bpy.context.scene; sc.render.resolution_x, sc.render.resolution_y = int(w*PT), int(h*PT); sc.cycles.samples = spp; shoot(f"/tmp/{name}.png"); print("DONE", name, flush=True)
def fresh(): level.K, level.G = Bag(), Bag(); level.FE.clear(); reset((112, 112), PT/U, (0, 0), 40)
def theme(t):
    T = TH[t]; g = np.random.default_rng(5); dz = lambda k: -k*U/Y
    # middle: camera sees exactly 16 tiles; rows 0..4 -> z from +1 tile to -4 tiles
    fresh(); c = slab(0, 16, 0, T, False, False, 5.2/Y)
    for i in range(24):
        x = g.uniform(.3, 15.7)*U; y = g.uniform(.1, .7)
        for k in range(4): a_ = g.uniform(-.8, .8); level.K.cord([(x+k*.03, y, 0), (x+k*.03+a_*.07, y, .14), (x+k*.03+a_*.24, y-.02, g.uniform(.2, .30))], .017, c["band"]*1.2*g.uniform(.8, 1.3))
    finish("mid", 60000, .03); shot(f"kit_{t}_mid", 16, 5, 8, dz(1.5))
    fresh(); slab(0, 2, 0, T, True, True, 5.2/Y); finish("caps", 8000, .03); shot(f"kit_{t}_cap", 2, 5, 1, dz(1.5))
    fresh(); slab(0, 1, 0, T, True, True, 5.2/Y); finish("one", 4000, .03); shot(f"kit_{t}_one", 1, 5, .5, dz(1.5))
    fresh(); w = 2.5*U; E = tube([(-w-.02, 0, -.62), (0, 0, -.62), (w+.02, 0, -.62)], .75, .62, front=(0, 0, 1), nu=64, nv=100); level.K.knit(E, 48, 5*CPT, lambda u, w_, v: np.where((np.abs(u) < 1.0)[..., None], c["top"], np.where((np.abs(np.abs(u)-1.12) < .12)[..., None], c["hem"], np.where((np.floor(np.abs(u)*5) % 2 == 0)[..., None], c["a"], c["b"]))), jitter=.07)
    button((0, -.80, -.62), (0, -1, 0), .15, BTN[1])
    finish("ledge", 12000, .03); shot(f"kit_{t}_ledge", 5, 1.4, 0, dz(.3))
def props2():
    def go(name, w, h, cz, fn, fz=5000, spp=48):
        if os.path.exists(f"/tmp/pr_{name}.png"): return
        fresh(); fn(); finish(name, fz, .03); shot(f"pr_{name}", w, h, 0, cz, spp)
    J = TH["jungle"]
    for n, gr, tr in (("jungle", MOSS2, WOOD2), ("rain", lin("#2f7a66"), lin("#5d5058")), ("snow", lin("#e8f0fb"), lin("#6f6590")), ("pond", lin("#6fae4e"), lin("#a97545")), ("ember", lin("#d9793a"), lin("#4f3540"))):
        go(f"tree_{n}", 4.2, 5.4, 2.7*U/Y, lambda: tree(0, 0, 0, 4.3, .46, [(-.85, .1, 1.45, .42), (.95, .42, 1.45, .42), (.05, 1.0, 1.25, .5)], 1, c1=tr, green=gr), 20000, 36)
    for i in range(3): go(f"flower{i}", .8, .8, .42, lambda: flower(0, 0, 0, .55, BTN[(0, 2, 3)[i]], i), 0)
    go("leaves", 1.6, 1.0, .55, lambda: [leaf(np.array([.42*math.sin(math.radians(a)), .05*k, .42*s]), s, .22*s, a, MOSS2*(1.3-.15*k)) for k, (a, s) in enumerate(((28, 1.), (-32, 1.05), (0, 1.15)))], 0)
    go("yarnball", .8, .8, .40, lambda: yarnball((0, 0, .38), .38, lin("#d8423a"), 3), 2000)
    go("sign", 1.4, 1.6, .80, lambda: sign(0, 0, 0), 0)
    def needles():   # spikes: knitting needles poking up through the knit
        b = Bag()
        for i, x in enumerate((-.42, -.14, .14, .42)):
            h = (.62, .78, .74, .60)[i]; dx = (-.10, -.03, .04, .11)[i]; P = [(x, 0, -.1), (x+dx*.5, 0, h*.5), (x+dx, 0, h)]; c_ = lin(("#d6dde8", "#e8607c", "#d6dde8", "#4aa3d8")[i]); b.skin(tube(P, [(0, .10), (.62, .10), (1, .008)], [(0, .10), (.62, .10), (1, .008)], nu=20, ends=(True, False)), solid(c_*1.1))
        b.build("needles", material=mat("metal", .22, 0, 0, spec=.8, coat=.6))
    go("spikes", 1.1, 1.0, .45, needles, 0)
    def firewall():
        for k in range(26): g = np.random.default_rng(k); x = g.uniform(-.48, .48); level.K.cord([(x+.09*math.sin(j*1.1+k), -.25-.1*(k % 3)+.05, j*U/6-.02) for j in range(7)], .062, lin(("#ff7a1f", "#ffb52e", "#f04a26", "#ffd95a")[k % 4])*1.15)
    def flames():
        for k in range(9): g = np.random.default_rng(k); x = -.52+k*.13; h = g.uniform(.45, .95); level.K.cord([(x+.10*math.sin(j*1.2+k)*(1-j/7), -.2-.05*(k % 2), h*j/6) for j in range(7)], .065*1, lin(("#ff7a1f", "#ffb52e", "#f04a26", "#ffd95a")[k % 4])*1.15)
    go("fire", 1.2, 1.0, U/2/Y, firewall, 4000); go("fire_top", 1.2, 1.0, U/2/Y, flames, 3000)
    def vines():
        for k in range(7): x = -.5+k*.165; level.K.cord([(x+.07*math.sin(j*1.05+k*2), -.12-.12*(k % 2), j*U/6-.02) for j in range(7)], .060, MOSS2*(.8+.15*(k % 3)))
        for k in range(9): g = np.random.default_rng(k+3); leaf(np.array([g.uniform(-.42, .42), -.34-.02*k, .14+k*.135]), .46, .14, g.uniform(-150, 150), MOSS*g.uniform(.9, 1.5))
    go("vines", 1.2, 1.0, U/2/Y, vines, 3000)
    def barrel():
        W1, W2 = lin("#c98a4b"), lin("#8a5530"); K_ = level.K; K_.knit(tube([(0, 0, 0), (0, 0, .62), (0, 0, 1.24)], [(0, .46), (.5, .60), (1, .46)], [(0, .46), (.5, .60), (1, .46)], nu=72), 34, None, lambda u, w, v: np.where((np.abs(np.abs(np.asarray(v)-.5)-.24) < .05)[..., None], lin("#e2c25a"), np.where((np.sin(np.asarray(u)*9) > .8)[..., None], W2, W1)), jitter=.06)
    go("barrel", 1.1, 1.1, .62, barrel)
    def cage():
        b = Bag(); c_ = lin("#c9ced8"); w, h = 1.22, 2.35
        for x in np.linspace(-w, w, 7): level.K.cord([(x, -.55, .1), (x, -.55, h)], .055, c_, smooth=False, n=30)
        for z in (.1, h): level.K.knit(tube([(-w-.12, -.55, z), (0, -.55, z), (w+.12, -.55, z)], .13, .13, nu=30), 14, 44, solid(lin("#8d95a8")))
        button((0, -.72, .55), (0, -1, 0), .20, lin("#f0b72e"))
    go("cage", 2.2, 2.2, 1.2, cage, 6000)
    go("water", .7, .6, 0, lambda: level.K.knit(tube([(-.34, 0, 0), (-.05, 0, 0), (.30, 0, 0)], [(0, .03), (.6, .20), (1, .20)], [(0, .03), (.6, .20), (1, .20)], front=(0, -1, 0), nu=40), 16, 12, solid(lin("#57b4f0")*1.15)), 2500)
    go("zap", .8, .8, 0, lambda: yarnball((0, 0, 0), .30, lin("#ffe14a")*1.1, 8, 18, .034), 2500); go("yarnshot", .7, .7, 0, lambda: yarnball((0, 0, 0), .26, lin("#8fd06a"), 9, 18, .030), 2000)
    go("bubble", .8, .8, 0, lambda: level.G.skin(ell((0, 0, 0), (.30,)*3), solid(lin("#8fd8f2"))), 0)
import os
if __name__ == "__main__":
    for a in sys.argv[1:]: props2() if a == "props2" else theme(a)
