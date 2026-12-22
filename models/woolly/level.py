"""Knitted rainforest level, rendered as separate parallax layers. World: x right, z up, camera at -y. Ground top z=0."""
import sys; sys.path.insert(0, "."); from cast import *
MOSS, MOSS2, GOLD = lin("#4f9e3a"), lin("#2f7f3c"), lin("#e2c25a"); EARTH, EARTH2 = lin("#8a4e2c"), lin("#6d3a24"); WOOD, WOOD2 = lin("#a86a3c"), lin("#7c4a30")
BTN = [lin(c) for c in ("#d8423a", "#f0b72e", "#2f7fc4", "#f3ead6", "#e0702a")]
K = Bag(); G = Bag(); FE = []
FACE = (0, -1, .15)
def sheet(f, nu, nv, **k):
    u, v = np.meshgrid(np.linspace(0, 1, nu), np.linspace(0, 1, nv)); return Surf(np.stack(f(u, v), -1), False, **k)
def button(c, n, r, col):
    R = basis(n); c = np.asarray(c, float)
    prof = [(0, .10), (.62, .10), (.72, .20), (.90, .22), (1.0, .10), (.98, -.05)]; a = np.linspace(0, 2*np.pi, 40, endpoint=False)
    P = np.stack([np.stack([rr*r*np.sin(a), np.full(40, -h*r), rr*r*np.cos(a)], -1) for rr, h in prof])@R.T+c; G.skin(Surf(P[::-1].copy(), True), solid(col))
    for s in (-1, 1): K.cord([c+R@np.array([s*.2*r, -.10*r, -.2*r]), c+R@np.array([0, -.24*r, 0]), c+R@np.array([-s*.2*r, -.10*r, .2*r])], .055*r, lin("#fff3d8"))
def block(x0, x1, z, depth=1.5, y0=-.75, h=1.6, st=.115, seed=0, stack=False):
    """Stuffed knit slab: mossy knit top with a rolled golden hem, ribbed earth-coloured rows below."""
    g = np.random.default_rng(seed); W = x1-x0; r = min(.22, W*.2); wob = lambda x: .025*np.sin(x*1.7+seed)+.018*np.sin(x*4.1+seed*2)
    plan = [(x0+.0, y0+depth), (x0, y0+r)]+[(x0+r-r*math.cos(t), y0+r-r*math.sin(t)) for t in np.linspace(0, math.pi/2, 8)][1:]
    plan += [(x, y0) for x in np.linspace(x0+r, x1-r, max(3, int(W*3)))[1:]]+[(x1-r+r*math.sin(t), y0+r-r*math.cos(t)) for t in np.linspace(0, math.pi/2, 8)][1:]+[(x1, y0+depth)]
    p = np.array(plan); a = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; L = a[-1]
    nm = np.gradient(p, axis=0); nm = norm(np.stack([nm[:, 1], -nm[:, 0]], -1))
    def side(u, v):
        s = u*L; X, Y = np.interp(s, a, p[:, 0]), np.interp(s, a, p[:, 1]); nx, ny = np.interp(s, a, nm[:, 0]), np.interp(s, a, nm[:, 1])
        d = v*h; rr = .13; e = np.where(d < rr, np.sqrt(np.maximum(0, rr**2-(rr-d)**2))-rr, 0)+.035*np.sin(np.clip(d-.5, 0, 9)*np.pi/.42)*(d > .5)
        return X+nx*e, Y+ny*e, z+wob(X)-d
    S = sheet(side, max(60, int(L*14)), 60, flip=True)
    def cs(u, w, v):
        d = v*h; edge = .40+.10*np.abs(((u*L/.62) % 1.)*2-1)+.03*np.sin(u*L*1.3); o = np.where((d < edge)[..., None], MOSS2, EARTH)
        row = np.floor((d-.5)/.42).astype(int); o = np.where(((d >= edge) & (row % 2 == 1))[..., None], EARTH2, o); o = np.where((np.abs(d-edge) < .045)[..., None], GOLD, o)
        return o
    K.knit(S, int(L/st), None, cs, jitter=.07)
    T = sheet(lambda u, v: (x0+.06+u*(W-.12), y0+.10+v*(depth-.1), z+wob(x0+u*W)+.0*u), max(40, int(W*10)), 12)
    K.knit(T, int(W/st), None, lambda u, w, v: np.where((v < .16)[..., None], GOLD, MOSS), jitter=.08)
    K.cord(np.stack([p[:, 0]*1.0, p[:, 1]-.01, z+wob(p[:, 0])+.0], -1), .05, GOLD*.95, smooth=False)
    for _ in range(int(W*.55)):
        x = g.uniform(x0+.3, x1-.3); button((x, y0-.115, z-g.uniform(.62, max(.63, h-.25))), (0, -1, .1), g.uniform(.09, .15), BTN[g.integers(5)])
    for _ in range(int(W*.8)):   # yarn grass
        x = g.uniform(x0+.2, x1-.2); y = g.uniform(y0+.7, y0+depth-.1)
        for k in range(4): a_ = g.uniform(-.8, .8); K.cord([(x+k*.03, y, z), (x+k*.03+a_*.07, y, z+.14), (x+k*.03+a_*.24, y-.02, z+g.uniform(.2, .30))], .017, MOSS*g.uniform(.8, 1.3))
def felt(name, outline, th, M, col, off, stitch=None, cup=0.):
    """Flat stuffed felt shape from a closed outline (n,2) star-shaped about 0; M basis (x,-front,z)."""
    o = np.asarray(outline, float); n = len(o); rs = np.array([0, .35, .7, .9, .97, 1.0, .97]); hh = np.array([1, .98, .92, .72, .45, 0, -.5])*th
    P = np.stack([np.stack([o[:, 0]*r, -h-cup*(o[:, 0]**2+o[:, 1]**2)*r*r*0-np.zeros(n), o[:, 1]*r], -1) for r, h in zip(rs, hh)]); S = Surf((P[::-1])@M.T+np.asarray(off), True)
    b = Bag(); b.skin(S, solid(col)); FE.append(b)
    if stitch is not None:
        k = int(np.linalg.norm(np.diff(np.vstack([o, o[:1]]), axis=0), axis=1).sum()/.13); q = np.linspace(0, n, k*2, endpoint=False)
        for i in range(0, 2*k, 2):
            e = [np.array([np.interp(t, range(n+1), np.r_[o[:, 0], o[0, 0]]), np.interp(t, range(n+1), np.r_[o[:, 1], o[0, 1]])])*.86 for t in (q[i], q[(i+1)] )]
            K.cord([np.array([a[0], -th*.86, a[1]])@M.T+off for a in (e[0], (e[0]+e[1])/2*1.0, e[1])], .014, stitch)
def leaf_outline(L, W, n=40):
    t = np.linspace(0, 1, n//2); w = W*np.sin(np.pi*t**.75); return np.r_[np.c_[w, t*L-L/2], np.c_[-w[::-1], (t*L-L/2)[::-1]]][:-1]
def leaf(c, L, W, ang, col, face=(0, -1, .15), vein=None):
    a = math.radians(ang); M = basis(face)@np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]]); felt("leaf", leaf_outline(L, W), .035, M, col, np.asarray(c, float), vein if vein is not None else col*1.9)
    v = vein if vein is not None else col*1.9
    for i in range(6): t0, t1 = -.42+.14*i, -.42+.14*i+.09; K.cord([np.array([0, -.045, t0*L])@M.T+c, np.array([0, -.052, (t0+t1)/2*L])@M.T+c, np.array([0, -.045, t1*L])@M.T+c], .016, v)
def tree(x, y, z0, h, r, canopy, seed=0, st=.13, c1=WOOD2, green=MOSS2, trunk_top=None):
    g = np.random.default_rng(seed); b = g.uniform(-.25, .25)
    T = tube([(x, y, z0), (x+b, y, z0+h*.4), (x-b*.6, y, z0+h*.75), (x, y, z0+h)], [(0, r*1.45), (.15, r*1.05), (.7, r*.85), (1, r*.95)], [(0, r*1.45), (.15, r*1.05), (1, r*.9)], nu=60, ends=(False, False))
    K.knit(T, int(2*math.pi*r/st), None, lambda u, w, v: np.where((np.sin(w*h*3.2+.5*np.sin(u*2)) > .72)[..., None], c1*.68, c1), jitter=.07)
    for (dx, dz, R, sq) in canopy:
        E = ell((x+dx, y-.1+.1*dx, z0+h+dz), (R, R*.75, R*sq), nu=72, nv=40); q = g.uniform(.85, 1.15)
        K.knit(E, int(2*math.pi*R/st), None, lambda u, w, v: np.where((np.sin(v*22) > .55)[..., None], green*q*1.35, green*q), jitter=.08)
def crochet_ball(c, r, col, n=26, sq=1.): K.knit(ell(c, (r, r, r*sq), nu=64, nv=40), n, None, lambda u, w, v: col*(1+.10*np.sin(v*40))[..., None], jitter=.08)
def yarnball(c, r, col, seed=0, strands=26, cr=None):
    g = np.random.default_rng(seed); b = Bag(); b.skin(ell(c, (r*.93,)*3), solid(col*.4)); FE.append(b); cr = cr or r*.085
    for k in range(5):
        ax = norm(g.normal(0, 1, 3)); R = basis(ax)
        for d in np.linspace(-.62, .62, strands//3):
            rr = math.sqrt(1-d*d); a = np.linspace(0, 2*np.pi, 40); K.cord(np.asarray(c)+(np.stack([np.cos(a)*rr, np.full(40, -d), np.sin(a)*rr], -1)*r*(1+.012*k))@R.T, cr, col*g.uniform(.88, 1.1), smooth=False)
def vine(x, y, z1, z0, col, seed=0):
    g = np.random.default_rng(seed); zs = np.linspace(z1, z0, 9); P = [(x+.16*math.sin(z*1.3+seed), y, z) for z in zs]; K.cord(P, .05, col)
    for i in range(1, 9):
        for s in ((-1, 1) if i % 2 else (1,)): leaf(np.array(P[i])+[s*.22, -.06, -.06], .44, .13, s*(115+g.uniform(-15, 15)), col*g.uniform(.9, 1.5))
def bone(c, a=20, s=.24):
    a = math.radians(a); M = np.array([math.cos(a), 0, math.sin(a)]); N = np.array([-math.sin(a), 0, math.cos(a)]); c = np.asarray(c, float); W = lin("#fff4da")
    K.knit(tube([c-M*s, c, c+M*s], .085, .085, nu=28), 12, 9, solid(W), jitter=.04)
    for e in (-1, 1):
        for k in (-1, 1): K.knit(ell(c+M*e*s*1.12+N*k*.085, (.105,)*3), 14, 8, solid(W), jitter=.04)
def crate(c, s=.46):
    """Quilted buddy crate with a felt star."""
    c = np.asarray(c, float); a = np.linspace(0, 2*np.pi, 64, endpoint=False); q = (np.abs(np.cos(a))**8+np.abs(np.sin(a))**8)**(-1/8)
    th = np.linspace(0, np.pi, 40); ps = np.abs(np.sin(th))**.28; pz = -np.sign(np.cos(th))*np.abs(np.cos(th))**.28
    P = np.stack([ps[:, None]*q*np.sin(a)*s, -ps[:, None]*q*np.cos(a)*s, pz[:, None]*np.ones(64)*s], -1)+c
    K.knit(Surf(P, True), 40, None, lambda u, w, v: np.where(((np.abs(np.sin(u*2)) < .30) | (v < .32) | (v > .68))[..., None], lin("#c9803a"), lin("#e9b567")), jitter=.06)
    t = np.linspace(0, 2*np.pi, 10, endpoint=False)+np.pi/2; r = np.where(np.arange(10) % 2 == 0, .29, .135); o = np.c_[np.cos(t)*r, np.sin(t)*r]; o = np.vstack([np.linspace(o[i], o[(i+1) % 10], 6, endpoint=False) for i in range(10)])
    felt("star", o, .05, basis((0, -1, 0)), lin("#f7d23c"), c+[0, -s-.10, 0], lin("#fff6cf"))
def pushstone(c, r=.62):
    B = lin("#7f9bbd"); K.knit(tube([(c[0], c[1], c[2]), (c[0], c[1], c[2]+r*.8), (c[0]+.05, c[1], c[2]+r*1.55)], [(0, r*.95), (.5, r), (1, r*.72)], [(0, r*.8), (1, r*.65)], nu=72), 40, None, lambda u, w, v: B*(1+.22*np.sin(v*26))[..., None], jitter=.09)
    for x, z in ((-.25, .7), (.28, .45)):
        for i in range(4): K.cord([(c[0]+x-.1, c[1]-r*.86, c[2]+z+i*.06-.09), (c[0]+x+.1, c[1]-r*.88, c[2]+z+i*.06-.06)], .014, lin("#e9f0fa"), smooth=False)
def flower(x, y, z, h, col, seed=0):
    K.cord([(x, y, z), (x+.05, y, z+h*.5), (x-.02, y, z+h)], .03, MOSS2*1.2); leaf(np.array([x+.16, y-.03, z+h*.35]), .34, .09, 60, MOSS*1.1); t = np.linspace(0, 2*np.pi, 60, endpoint=False); r = .17+.085*np.cos(t*6); felt("fl", np.c_[np.cos(t)*r, np.sin(t)*r], .04, basis((0, -1, .1)), col, np.array([x-.02, y-.03, z+h]), np.clip(col*2+.1, 0, 1)); crochet_ball((x-.02, y-.09, z+h), .075, GOLD*1.2, 12)
def sign(x, y, z):
    WB = lin("#e6c489"); K2 = Bag(); K2.skin(tube([(x, y, z), (x, y, z+1.35)], .05, .05, nu=20), solid(WB)); K2.skin(ell((x, y, z+1.42), (.11,)*3), solid(lin("#fbeccb"))); K2.build("stick", material=mat("wood", .45, 0, .1, 30, .5))
    o = np.array([(-.55, .17), (.12, .17), (.12, .34), (.58, 0), (.12, -.34), (.12, -.17), (-.55, -.17)]); o = np.vstack([np.linspace(o[i], o[(i+1) % 7], 10, endpoint=False) for i in range(7)]); felt("arrow", o, .06, basis((0, -1, .0)), lin("#d63a34"), np.array([x+.05, y-.09, z+.98]), lin("#fff2d6"))
def finish(name, fuzz=40000, fl=.035):
    if K.V: K.build(name, fuzz=fuzz, flen=fl, frad=.0014)
    if G.V: G.build(name+"_g", material=GLOSS())
    if FE:
        b = Bag(); [b.add(V, F, C) for q in FE for V, F, C in [(np.vstack(q.V), np.vstack(q.F), np.vstack(q.C))]]; b.build(name+"_f", material=FELT())
def cloud(c, s, seed):
    g = np.random.default_rng(seed); b = Bag(); W = lin("#fdfdf8")
    for dx, dz, r in ((-.95, 0, .42), (-.4, .22, .6), (.25, .3, .68), (.85, .02, .46), (0, -.08, .5)): S = ell(np.array(c)+[dx*s, 0, dz*s], (r*s, r*s*.55, r*s*.85), nu=40, nv=26); b.skin(S, solid(W)); fur(f"cl{seed}{dx}", S, 9000, solid(W*1.3), .10*s, (0, 0, 0), .004, spread=1., seed=seed, clump=1.)
    FE.append(b); K.cord([(c[0], .1, c[2]+.6*s), (c[0], .1, c[2]+9)], .012, W, smooth=False)
PXU = 135
if __name__ == "__main__":
    which = sys.argv[1]; scale = float(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2][0].isdigit() else 1.
    pxu = PXU*scale; H = int(1080*scale)
    U = 1.37   # world units per 16px tile
    if which == "world":     # python3 level.py world <x0 tile> <tiles>  -> one strip of the playable level
        import woolly_layout as L; x0, n = int(sys.argv[2]), int(sys.argv[3]); PT = 112; pxu = PT/U
        cz = (L.BASE-L.H/2)*U
        reset((n*PT, L.H*PT), pxu, ((x0+n/2)*U, cz/math.cos(math.radians(9))*1.0), 40); near = lambda a, b: b > x0-3 and a < x0+n+3
        bpy.context.scene.camera.location.z = cz*1.0+40*math.sin(math.radians(9)); bpy.context.scene.camera.data.ortho_scale = max(n, L.H)*U
        Y = math.cos(math.radians(9))   # stretch z so that grid rows land exactly on 16px rows despite the camera pitch
        Zt = lambda h: (h*U-cz)/Y+cz
        def top(x): return max([h for a, b, h in L.SOLID if a <= x < b] or [-9])
        for i, (a, b, h) in enumerate(L.SOLID):
            if near(a, b): deep = i % 2; block(a*U+.02, b*U-.02, Zt(h), seed=i+1, h=min(h*U+4.6, 14)/Y, y0=-.62-.02*deep, depth=1.5)
        for i, (a, b, h) in enumerate(L.LEDGE):
            if not near(a, b): continue
            xm, w, z = (a+b)/2*U, (b-a)*U/2, Zt(h); E = tube([(xm-w-.02, -.0, z-.30), (xm, 0, z-.30), (xm+w+.02, 0, z-.30)], .55, .31, front=(0, 0, 1), nu=64, nv=80); K.knit(E, 34, int(2*w/.125), lambda u, w_, v: np.where((np.abs(u) < 1.0)[..., None], MOSS, MOSS2)); 
            for sx in (-1, 1): K.cord([(xm+sx*(w-.35), .05, z-.1), (xm+sx*(w-.38), .05, z+3), (xm+sx*(w-.35), .05, z+22)], .04, GOLD, smooth=False)
            button((xm, -.66, z-.26), (0, -1, .1), .14, BTN[i % 5])
        gg = np.random.default_rng(11)
        for x, h, k in ((4, 0, 0), (9, 0, 1), (23, 0, 0), (41, 0, 2), (54, 0, 0), (62, 0, 1), (78.4, 2, 0), (88, 7, 1), (95, 7, 0)):
            if near(x-3, x+3): s_ = 1+.12*(k-1); tree(x*U, 1.5, Zt(h), 4.3*s_, .46, [(-.85, .1, 1.45, .42), (.95, .42, 1.45, .42), (.05, 1.0, 1.25, .5)], k+1, green=MOSS2*(.9+.12*k))
        for x in range(1, L.W-1):
            h = top(x); r = gg.random(); c = BTN[gg.integers(5)]; hh, s_, an = gg.uniform(.42, .62), gg.uniform(.75, 1.1), gg.uniform(-30, 30)
            if h < 0 or not near(x, x) or top(x-1) != h or top(x+1) != h: continue
            if r < .24: flower((x+.5)*U, .5, Zt(h), hh, c, x)
            elif r < .46: leaf(np.array([(x+.5)*U+.4*math.sin(math.radians(an)), .6, Zt(h)+.42*s_]), s_, .22*s_, an, MOSS2*1.25); leaf(np.array([(x+.5)*U+.1+.4*math.sin(math.radians(-an)), .64, Zt(h)+.38*s_]), .9*s_, .20*s_, -an, MOSS2*1.05)
            elif r < .51: yarnball(((x+.5)*U, .55, Zt(h)+.36), .38, c, x)
        for x, h in ((3.2, 0), (93.6, 7)):
            if near(x-1, x+1): sign(x*U, .2, Zt(h))
        finish("world", 9000*n, .03); shoot(f"/tmp/world_{x0:03d}.png"); print("DONE world", x0); sys.exit()
    if which in ("midT", "farT", "skyT"):     # horizontally seamless backdrops, 12 units tall
        P = 22; pxu = 48; reset((P*pxu, 12*pxu), pxu, (P/2, 2.5), 40)
        if which == "midT":
            HZ = lin("#6db7a0"); T2 = lin("#8b7a86")
            for i, x in enumerate((1.5, 5.2, 9.1, 12.6, 16.4, 19.9)):
                for d in (-P, 0, P):
                    if -4 < x+d < P+4: h = 4.2+(i*37 % 10)*.16; tree(x+d, 0, -1.9, h, .5, [(-1., .1, 1.65, .40), (1.05, .5, 1.55, .42), (0, 1.1, 1.45, .5)], i+20, st=.17, c1=T2, green=lin("#4fa383")*(1 if i % 2 else .82))
            for i, (x, r) in enumerate(((0, 1.8), (3.6, 1.7), (7.3, 2.1), (11, 1.7), (14.6, 2.2), (18.3, 1.8))):
                for d in (-P, 0, P):
                    if -4 < x+d < P+4: crochet_ball((x+d, 1.8, -1.8), r, HZ*(1. if i % 2 else .85), int(2*math.pi*r/.17), .95)
            E = sheet(lambda u, v: (u*P*1.2-.1*P, 3.2+0*u, -1.6-v*4+.35*np.sin(2*np.pi*(u*1.2-.1)*3)), 200, 12, flip=True); K.knit(E, 170, None, solid(HZ*.8))
        elif which == "farT":
            C = lin("#9bd3cf")
            for i, (x, r) in enumerate(((0, 2.9), (4.6, 3.2), (9., 2.7), (13.4, 3.3), (17.8, 2.8))):
                for d in (-P, 0, P):
                    if -5 < x+d < P+5: crochet_ball((x+d, 3, -1.6), r, C*(1 if i % 2 else .88), int(2*math.pi*r/.2))
            for i, (x, z, s) in enumerate(((2, 4.6, .9), (7, 5.6, .7), (12, 4.4, 1.), (18, 5.4, .8))): cloud((x, 0, z), s, i+50)
        else:
            bpy.context.scene.camera.rotation_euler = (math.pi/2, 0, 0); bpy.context.scene.camera.location.z = 2.5; b = Bag(); w_ = 2*math.pi/P; f = lambda x: .16*np.sin(x*w_*7+.6*np.sin(x*w_*2))+.07*np.sin(x*w_*17+1.)
            S = sheet(lambda u, v: (-1+u*(P+2), f(-1+u*(P+2)), 9-v*13), 900, 30, flip=True); top, bot = lin("#2aa3dc"), lin("#a2e6e0"); b.skin(S, lambda u, w, v: top*(1-v[..., None])+bot*v[..., None]); b.build("sky", material=mat("cloth", .9, .4, .3, 40))
        finish(which, 0); shoot(f"/tmp/{which}.png"); print("DONE", which); sys.exit()
    if which == "props":
        PT = 112; pxu = PT/U
        def go(name, w, h, fn, cz):
            global K, G, FE
            K, G, FE = Bag(), Bag(), []; reset((int(w*PT), int(h*PT)), pxu, (0, cz), 56); fn(); finish(name, 6000, .03); shoot(f"/tmp/pr_{name}.png"); print("DONE", name, flush=True)
        only = sys.argv[2:]
        if only: go_ = go; go = lambda n, *a: go_(n, *a) if n in only else None
        go("crate", 1.3, 1.3, lambda: crate((0, 0, .64), .60), .64)
        def cube():
            a = np.linspace(0, 2*np.pi, 64, endpoint=False); q = (np.abs(np.cos(a))**8+np.abs(np.sin(a))**8)**(-1/8); th = np.linspace(0, np.pi, 40); ps = np.abs(np.sin(th))**.28; pz = -np.sign(np.cos(th))*np.abs(np.cos(th))**.28; s = .66
            Pp = np.stack([ps[:, None]*q*np.sin(a)*s, -ps[:, None]*q*np.cos(a)*s, pz[:, None]*np.ones(64)*s], -1)+[0, 0, .68]; A, D = lin("#e8b04a"), lin("#c65f3a"); K.knit(Surf(Pp, True), 36, 18, lambda u, w, v: np.where(((np.abs(np.sin(u*2)) < .34) | (v < .33) | (v > .67))[..., None], D, A), jitter=.07)
            for sx in (-1, 1):
                for sz in (-1, 1): button((sx*.42, -.74, .68+sz*.42), (0, -1, 0), .085, BTN[3])
        go("block", 1.3, 1.3, cube, .68)
        go("stone", 2.3, 2.0, lambda: (pushstone((0, 0, 0), .0+1.12), None), 1.0)
        def lump(r, h, c, n):
            K.knit(tube([(0, 0, 0), (.05, 0, h*.5), (-.04, 0, h)], [(0, r*.95), (.45, r), (1, r*.6)], [(0, r*.75), (1, r*.5)], nu=60), n, None, lambda u, w, v: c*(1+.18*np.sin(v*17))[..., None], jitter=.1)
            for x, z in ((-.3, .55), (.32, .35)):
                for i in range(3): K.cord([(r*x-.09, -r*.80, h*z+i*.07-.07), (r*x+.09, -r*.82, h*z+i*.07-.04)], .016, lin("#f3ead6"), smooth=False)
        go("rock", 1.3, 1.1, lambda: lump(.58, .92, lin("#a39a90"), 26), .55)
        go("boulder", 2.3, 2.0, lambda: lump(1.14, 2.0, lin("#98816c"), 44), 1.05); sys.exit()
    if which == "play":     # x -1..29, z -2.2..5.8
        reset((int(30*pxu), H), pxu, (14, 1.8), 48)
        block(-1.6, 7.2, 0, seed=1, h=2.6); block(8.7, 17.4, 0, seed=2, h=2.6); block(18.9, 30, 0, seed=3, h=2.6)
        block(4.0, 6.9, .95, seed=5, h=1.1, depth=1.2, y0=-.45); block(11.6, 14.0, 1.15, seed=6, h=1.3, depth=1.2, y0=-.45); block(14.0, 16.2, 2.2, seed=7, h=2.35, depth=1.2, y0=-.45); block(24.2, 30, 1.1, seed=8, h=1.25, depth=1.2, y0=-.45)
        tree(2.2, 1.1, 0, 3.9, .42, [(-.8, .1, 1.35, .42), (.9, .45, 1.45, .42), (0, .95, 1.25, .5)], 1); tree(20.6, 1.1, 0, 4.2, .46, [(-.9, .1, 1.45, .42), (.95, .4, 1.4, .42), (.1, 1.0, 1.2, .5)], 2); tree(28.4, 1.2, 0, 4.4, .44, [(-.8, .1, 1.5, .42), (.7, .6, 1.4, .45)], 4)
        # floating knit ledges on yarn ropes
        for x, z, s in ((9.9, 2.6, 11), (18.2, 2.1, 12)):
            E = ell((x, -.1, z), (.95, .6, .22), nu=80, nv=30); K.knit(E, 54, None, lambda u, w, v: np.where((v > .5)[..., None], MOSS, MOSS2)); K.cord([(x-.6, .1, z+.1), (x-.55, .1, z+6)], .035, GOLD, smooth=False); K.cord([(x+.6, .1, z+.1), (x+.55, .1, z+6)], .035, GOLD, smooth=False); button((x, -.74, z+.03), (0, -1, .2), .13, BTN[int(s) % 5])
        crate((16.7, -.1, .47)); pushstone((23.0, .0, 0)); sign(26.6, .1, 1.1); sign(1.0, .35, 0)
        for x, z, h, c in ((.2, 0, .55, 0), (5.9, .95, .5, 2), (10.6, 0, .6, 4), (12.4, 1.15, .5, 1), (19.6, 0, .6, 0), (22.0, 0, .45, 2), (25.4, 1.1, .5, 4)): flower(x, .35, z, h, BTN[c], int(x))
        for x, z, a, s in ((3.2, 0, 35, 1.), (3.5, 0, -30, 1.1), (9.2, 0, 28, .9), (9.5, 0, -25, 1.05), (17.0, 0, -28, 1.), (16.8, 0, 22, .8), (24.0, 0, -20, 1), (15.7, 2.2, -28, .8), (15.4, 2.2, 25, .9)): leaf(np.array([x+.4*math.sin(math.radians(a)), .55, z+.42*s]), 1.0*s, .22*s, a, MOSS2*1.25)
        yarnball((-.4, .5, .42), .44, lin("#d8423a"), 1); yarnball((27.9, -.1, 1.45), .36, lin("#2f7fc4"), 2); finish("play", 160000)
    elif which == "mid":    # hazier jungle: trees, hills; x -1..23
        reset((int(24*pxu), H), pxu, (11, 1.8), 32); HZ = lin("#6db7a0"); T2 = lin("#8b7a86")
        for i, x in enumerate((-.5, 3.7, 7.6, 11.9, 15.6, 19.7, 23)): h = 4.4+(i*37 % 10)*.14; tree(x, 0, -1.6, h, .5, [(-1., .1, 1.7, .40), (1.05, .5, 1.6, .42), (0, 1.1, 1.5, .5)], i+20, st=.17, c1=T2, green=lin("#4fa383")*(1 if i % 2 else .82))
        for i, (x, r) in enumerate(((1.6, 1.7), (5.6, 2.1), (9.8, 1.6), (13.8, 2.2), (17.8, 1.7), (21.6, 2.0))): crochet_ball((x, 1.6, -1.2), r, HZ*(1.0 if i % 2 else .85), int(2*math.pi*r/.17), .95)
        E = sheet(lambda u, v: (-3+u*28, 2.8+0*u, -1.0-v*3+.35*np.sin(u*19)), 200, 10, flip=True); K.knit(E, 170, None, solid(HZ*.8)); finish("mid", 0)
    elif which == "far":    # x -1..19
        reset((int(20*pxu), H), pxu, (9, 1.8), 32); C = lin("#9bd3cf")
        for i, (x, r) in enumerate(((0, 2.6), (4.2, 3.0), (8.6, 2.5), (12.6, 3.2), (17.2, 2.8))): yarnball((x, 3, -1.2), r, C*(1 if i % 2 else .88), i+5, 42, r*.045) if i == 3 else crochet_ball((x, 3, -1.2), r, C*(1 if i % 2 else .88), int(2*math.pi*r/.2))
        for i, (x, z, s) in enumerate(((1.5, 4.3, .9), (6.2, 5.0, .7), (10.6, 4.2, 1.), (15.2, 4.9, .8), (18.6, 4.2, .7))): cloud((x, 0, z), s, i+50)
        finish("far", 0)
    elif which == "near":   # dark blurred foreground foliage; x -1..35
        reset((int(36*pxu), H), pxu, (17, 1.8), 16)
        for i, x in enumerate((-.6, 6.2, 13.3, 19.5, 26.8, 33.5)):
            for k, a in enumerate((-48, -15, 22, 55)): leaf(np.array([x+1.1*math.sin(math.radians(a)), -.1*k, -2.35+1.0*math.cos(math.radians(a))]), 2.3, .42, a, MOSS2*(.35+.1*k), vein=MOSS*.8)
        for i, x in enumerate((1.6, 9.4, 17.0, 23.4, 30.3)): vine(x, 0, 6.6, 4.35-(i % 3)*.35, MOSS2*.6, i+3)
        finish("near", 0)
    elif which == "sky":    # pleated cloth curtain
        sc = reset((int(20*pxu), H), pxu, (9, 1.8), 24, pitch=0); b = Bag(); f = lambda x: .22*np.sin(x*2.2+.6*np.sin(x*.7))+.10*np.sin(x*5.3+1.)
        S = sheet(lambda u, v: (-2+u*22, f(-2+u*22), 7-v*10.5), 900, 30, flip=True); top, bot = lin("#1f9ad6"), lin("#8fe0dc"); b.skin(S, lambda u, w, v: top*(1-v[..., None]**1.2)+bot*v[..., None]**1.2); b.build("sky", material=mat("cloth", .9, .4, .3, 40))
    shoot(f"/tmp/lv_{which}.png"); print("DONE", which)
