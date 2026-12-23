"""Knitted UI: ui.py icons | logo | map1 | map2 | walk (4-direction toys for the world map)."""
from level import *; import level, os, cast, cast2, sprites
from sprites import run
CR = lin("#fff4dc")*1.2
def fresh(res, pxu, c=(0, 0), spp=48, pitch=9): level.K, level.G = Bag(), Bag(); level.FE.clear(); reset(res, pxu, c, spp, pitch)
def arrow(pts, r=.07): level.K.cord(np.array([(x, -.24, z) for x, z in pts]), r, CR, smooth=False, n=40)
def disc(col, r=.46):
    a = np.linspace(0, 2*np.pi, 72, endpoint=False); prof = [(0, -.10), (.35, -.13), (.7, -.12), (.9, -.05), (1., .05), (.9, .14)]
    S = Surf(np.stack([np.stack([k*r*np.sin(a), np.full(72, y), k*r*np.cos(a)], -1) for k, y in prof[::-1]]), True); level.K.knit(S, 38, 11, solid(col), jitter=.06)
    level.K.cord(np.array([(r*.99*math.sin(t), -.02, r*.99*math.cos(t)) for t in np.linspace(0, 2*np.pi, 60)]), .035, CR, smooth=False)
def L(*seg): [arrow(s) for s in seg]
def fist():
    b = Bag(); b.skin(ell((0, -.2, -.02), (.21, .11, .19)), solid(CR)); [b.skin(ell((-.135+.09*i, -.31, .06), (.052, .05, .085)), solid(CR*.93)) for i in range(4)]; b.skin(ell((.0, -.32, -.07), (.15, .045, .05), basis((.1, -1, .2))), solid(CR*.86)); level.FE.append(b)
ICONS = dict(left=("#3b82c9", lambda: L([(.2, 0), (-.2, 0)], [(-.02, .17), (-.2, 0), (-.02, -.17)])), right=("#3b82c9", lambda: L([(-.2, 0), (.2, 0)], [(.02, .17), (.2, 0), (.02, -.17)])),
    jump=("#4fa84a", lambda: L([(0, -.2), (0, .2)], [(-.17, .02), (0, .2), (.17, .02)])), attack=("#d8423a", fist), swap=("#e6a52b", lambda: L([(-.2, .09), (.2, .09)], [(.08, .2), (.2, .09)], [(.2, -.09), (-.2, -.09)], [(-.08, -.2), (-.2, -.09)])),
    pause=("#8b63b8", lambda: L([(-.09, .16), (-.09, -.16)], [(.09, .16), (.09, -.16)])), sound=("#4aa0a8", lambda: (L([(-.21, .07), (-.10, .07), (.0, .17), (0, -.17), (-.10, -.07), (-.21, -.07), (-.21, .07)], [(.10, .10), (.145, 0), (.10, -.10)]))),
    mute=("#8d8a94", lambda: L([(-.21, .07), (-.10, .07), (.0, .17), (0, -.17), (-.10, -.07), (-.21, -.07), (-.21, .07)], [(.09, .08), (.23, -.08)], [(.09, -.08), (.23, .08)])), shield=("#3b82c9", lambda: L([(-.2, .16), (0, .21), (.2, .16), (.17, -.05), (0, -.22), (-.17, -.05), (-.2, .16)])))
def icons():
    for n, (c, f) in ICONS.items(): fresh((220, 220), 212); disc(lin(c)*1.1); f(); finish(n, 9000, .022); shoot(f"/tmp/ui_{n}.png"); print("DONE", n, flush=True)
def logo():
    fresh((1540, 700), 200, (0, 0), 48, 0); f = bpy.data.fonts.load(os.path.abspath("../../assets/fredoka-bold.ttf")); g = np.random.default_rng(4); cols = [lin(c)*1.15 for c in ("#e2483d", "#f2a52a", "#ffd94f", "#5cb850", "#3f94d6", "#a067cc", "#ee6fa4")]; k = 0
    for word, size, cz, arc in (("TIGEY'S", 1.75, .62, .16), ("ADVENTURE", 1.18, -.82, -.10)):
        ob = []; x = 0
        for ch in word:
            cu = bpy.data.curves.new("t", "FONT"); cu.body = ch; cu.font = f; cu.size = size; cu.extrude = .10; cu.bevel_depth = .07; cu.bevel_resolution = 6; cu.offset = -.055; o = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.update(); bb = np.array(o.bound_box); ob.append((o, x-bb[:, 0].min(), k)); x += bb[:, 0].max()-bb[:, 0].min()+.055; k += 1
        for i, (o, ox, j) in enumerate(ob):
            t = (i-(len(word)-1)/2)/len(word)*2; me = o.data; dg = bpy.context.evaluated_depsgraph_get(); m = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); bpy.data.objects.remove(o); V = np.array([v.co[:] for v in m.vertices]); m.calc_loop_triangles(); F = np.array([q.vertices[:] for q in m.loop_triangles]); c = np.array([V[:, 0].mean(), size*.35, 0]); a = math.radians((-1)**i*3.5-t*arc*40); W = V-c; W = np.stack([W[:, 0]*math.cos(a)-W[:, 1]*math.sin(a), W[:, 0]*math.sin(a)+W[:, 1]*math.cos(a), W[:, 2]], 1); P = np.stack([W[:, 0]+c[0]+ox-x/2, -W[:, 2], W[:, 1]+cz-arc*t*t+(.04 if i % 2 else -.02)], 1)
            col = cols[j % 7]; mesh(f"L{j}", P, F, np.tile(col, (len(P), 1)), YARN())
            A, B, C_ = P[F[:, 0]], P[F[:, 1]], P[F[:, 2]]; N = np.cross(B-A, C_-A); ar = np.linalg.norm(N, axis=1); n = 16000; q = g.choice(len(F), n, p=ar/ar.sum()); r1, r2 = np.sqrt(g.random(n))[:, None], g.random(n)[:, None]; R0 = A[q]*(1-r1)+B[q]*r1*(1-r2)+C_[q]*r1*r2; hairs(f"h{j}", R0, N[q]/np.maximum(ar[q], 1e-9)[:, None]+g.normal(0, .5, (n, 3)), g.uniform(.02, .052, n), np.clip(col*g.uniform(.8, 1.2, (n, 1)), 0, 1), .0035)
    shoot("/tmp/ui_logo.png"); print("DONE logo", flush=True)
import re
NODES = dict(map1=[(22, 84), (52, 64), (82, 82), (110, 58), (138, 40)], map2=[(36, 80), (118, 50)])
def wmap(which):
    p = 52; s, co = math.sin(math.radians(p)), math.cos(math.radians(p)); PX = 100; k = 7/PX; fresh((1120, 700), PX, (0, 0), 44, p); W = lambda x, y: ((x-80)*k, (68-y)*k/s)   # game px in the 160x100 map window (y 18..118) -> blanket
    w1 = which == "map1"; g = np.random.default_rng(2)
    H = lambda x, y: .10*np.sin(x*1.1+1)*np.cos(y*.9)+.05*np.sin(x*2.3+y)
    pal = [lin(c) for c in (("#4f9e3a", "#6fb648", "#3f8a3f", "#8cc152") if w1 else ("#4aa3c8", "#3a8fbd", "#5bb5cf", "#4aa3c8"))]
    S = sheet(lambda u, v: ((u-.5)*12, (.5-v)*9.6, H((u-.5)*12, (.5-v)*9.6)), 260, 200, flip=True)
    def cs(u, w, v):
        x, y = (np.asarray(u)-.5)*12, (.5-np.asarray(v))*9.6; q = (np.floor((x+20)/1.5).astype(int)*3+np.floor((y+20)/1.5).astype(int)*5) % 4; o = np.array(pal)[q]
        def blob(cx, cy, r, c): d = np.hypot((x-W(cx, cy)[0]), (y-W(cx, cy)[1])*.8)+.12*np.sin(x*4+y*3); return np.where((d < r)[..., None], lin(c), o)
        if w1: o = blob(110, 56, 1.25, "#f4f7ff"); o = blob(142, 38, 1.3, "#d9793a"); o = blob(50, 40, .95, "#4a9fdc")
        else: o = blob(36, 84, 1.35, "#7dbb56"); o = blob(122, 52, 1.7, "#5f8f4a"); o = blob(80, 100, .7, "#7dbb56")
        e = (np.minimum((x+20) % 1.5, (y+20) % 1.5) < .07); return np.where(e[..., None], o*.72, o)
    level.K.knit(S, 170, 130, cs, jitter=.06)
    pts = NODES[which]; path = []
    for a, b in zip(pts, pts[1:]):
        for t in np.linspace(0, 1, 14): x, y = a[0]+(b[0]-a[0])*t, a[1]+(b[1]-a[1])*t+(5*math.sin(t*math.pi)*(1 if a[1] > b[1] else -1)); X, Y_ = W(x, y); path.append((X, Y_, H(X, Y_)+.12))
    level.K.cord(np.array(path), .12, lin("#fff0c4"), n=160)
    for i, (x, y) in enumerate(pts): X, Y_ = W(x, y); button((X, Y_, H(X, Y_)+.16), (0, -.25, 1), .36, lin("#d8423a") if i == len(pts)-1 else BTN[1])
    free = lambda x, y: all(math.hypot(x-a, (y-b)*1.2) > 15 for a, b in pts) and all(math.hypot((x-80)*k-q[0], (68-y)*k/s-q[1]) > .55 for q in path)
    n = 0
    for _ in range(400):
        x, y = g.uniform(8, 152), g.uniform(28, 112)
        if n >= (17 if w1 else 9) or not free(x, y) or (w1 and math.hypot(x-50, y-40) < 17): continue
        X, Y_ = W(x, y); z = H(X, Y_); n += 1; r = g.uniform(.26, .40)
        if w1:
            c = lin("#eef4ff") if math.hypot(x-110, y-56) < 20 else (lin("#f0a04a") if math.hypot(x-142, y-38) < 22 else MOSS2*g.uniform(1.1, 1.7)); tree(X, Y_, z, .55, .10, [(0, .22, r, .95)], n, .06, green=c)
        elif n % 2: level.K.knit(ell((X, Y_, z+.05), (.42, .36, .05), nu=48, nv=24), 26, None, solid(lin("#4d9a45"))); flower(X, Y_-.05, z+.05, .32, BTN[(0, 3, 4)[n % 3]], n)
        else: [level.K.cord([(X+d, Y_, z), (X+d*1.3, Y_, z+.35), (X+d*1.8, Y_, z+.62+.1*j)], .03, MOSS2) or level.K.cord([(X+d*1.75, Y_, z+.45+.1*j), (X+d*1.85, Y_, z+.72+.1*j)], .06, WOOD2) for j, d in enumerate((-.12, .02, .14))]
    if w1:
        for j in range(5): X, Y_ = W(42+j*4, 33+(j % 2)*8); level.K.cord([(X-.2, Y_, H(X, Y_)+.08), (X, Y_, H(X, Y_)+.13), (X+.2, Y_, H(X, Y_)+.08)], .035, CR)
        X, Y_ = W(146, 30); z = H(X, Y_); level.K.knit(tube([(X, Y_+.5, z), (X, Y_+.5, z+.5), (X, Y_+.5, z+.95)], [(0, .75), (1, .16)], [(0, .75), (1, .16)], nu=60), 40, None, lambda u, w, v: np.where((np.asarray(v) > .72)[..., None], lin("#ff8a2a"), lin("#6b4350"))*1.)
    finish("map", 60000, .03); shoot(f"/tmp/ui_{which}.png"); print("DONE", which, flush=True)
def walk(whos=("tigey", "tangle", "dozey", "dino")):
    sprites.PXU, sprites.SZ = 68, 240
    for who in whos:
        fn = getattr(cast2 if hasattr(cast2, who) and who not in ("tigey", "froggy") else cast, who)
        for d, rot in (("front", 0), ("side", 70), ("back", 180)):
            for f in range(4): sprites.one(f"/tmp/sp/map_{who}_{d}_{f}.png", fn, run(f*3, 12, .12), rot, 20)
if __name__ == "__main__":
    for a in sys.argv[1:]: {"icons": icons, "logo": logo, "walk": walk}.get(a, lambda a=a: wmap(a))()
