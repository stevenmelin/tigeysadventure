"""Plush world: the same props as kit.py/level.py but in faux fur, fleece and cotton wool.
fluff.py terrain <theme> | props | cotton | trees | back | foes | maps"""
import sys, os, math; sys.path.insert(0, ".")
import kit, level, ui, sprites, cast, cast2; from kit import *; from cast2 import *
LEN = [.055]; CNT = [0]
class Plush(Bag):   # "knit" now means: soft backing + short pile, so every knitted prop turns into a plush one
    def knit(s, S, cols, rows, color, thick=1., jitter=.1, under=True, fat=1., n=None, ln=None, **k):
        s.skin(S, lambda u, w, v: np.array(color(u, w, v), float)*.62); CNT[0] += 1; ln = ln or min(LEN[0], S.width.max()*.05+.012); area = S.length*S.width.mean(); n = n or int(min(60000, max(1500, area*9000*(.05/ln)**.8)))
        fur(f"pl{CNT[0]}", S, n, color, ln, k.get("lay", (0, 0, -.25)), k.get("rad", .0030), spread=k.get("spread", .75), seed=CNT[0], clump=k.get("clump", .9), stand=k.get("stand", .75))
def fresh(w=112, h=112): level.K, level.G = Plush(), Bag(); level.FE.clear(); CNT[0] = 0; reset((w, h), PT/U, (0, 0), 40)
kit.Bag = Plush; kit.fresh = fresh
def shot2(name, w, h, cx, cz, spp=36): kit.shot(name, w, h, cx, cz, spp)
G_ = np.random.default_rng
FT = dict(jungle=dict(top="#7ccf4a", tip="#c6ee7a", band="#3f9a3a", a="#e9b37c", b="#d79a60"), rain=dict(top="#4fb58a", tip="#a8e6cc", band="#2c7d6c", a="#c4a596", b="#ad8d80"), snow=dict(top="#f6f9ff", tip="#ffffff", band="#bcd3f2", a="#c4b9ea", b="#aba0d8"),
          pond=dict(top="#a5da62", tip="#e2f79a", band="#58ad66", a="#f0c48c", b="#e0ac70"), ember=dict(top="#f0a04c", tip="#ffd98a", band="#c25c3a", a="#b98098", b="#a06a84"), cloud=dict(top="#ffffff", tip="#ffffff", band="#ffd3e4", a="#dbe9ff", b="#c9dcfb"))
def strands(name, P, N, C, ln, lay, spread, curl, rad, seed): yarn_state = None; g = G_(seed); hairs(name, P, N+lay+g.normal(0, spread, P.shape), ln, C, rad, curl=curl, seg=5)
def dup(P, per, axis, m):   # copy a margin to the other side so the piece repeats without a seam
    out = [np.arange(len(P))]; off = [np.zeros((len(P), 3))]
    for s in (-1, 1): k = np.where((P[:, axis]*s > per[0]*s-1e9) & ((P[:, axis] < per[0]+m) if s > 0 else (P[:, axis] > per[1]-m)))[0]; o = np.zeros((len(k), 3)); o[:, axis] = s*(per[1]-per[0]); out.append(k); off.append(o)
    return np.concatenate(out), np.vstack(off)
def fil(name, P, N, C, ln, lay, sp, curl, rad, seed, dups=()):
    g = G_(seed); D = N+lay+g.normal(0, sp, P.shape); L = ln*g.uniform(.65, 1.25, len(P)); C = np.clip(C*(1+g.normal(0, .09, len(P)))[:, None], 0, 1)
    for per, ax, m in dups: k, o = dup(P, per, ax, m); P, D, L, C = P[k]+o, D[k], L[k], C[k]
    hairs(name, P, D, L, C, rad, curl=curl, seg=5)
def tuft(x, d):   # diamond-tufted cushion, repeats every 2 tiles
    a, b = (x+d)/2, (x-d)/2; return .20*np.sqrt(np.abs(np.sin(np.pi*a)*np.sin(np.pi*b))+1e-6)
def body_col(c, x, d, g): k = .5+.25*np.sin(np.pi*x/4+1)+.25*np.sin(np.pi*(d+x)/2); return c["a"]*k[:, None]+c["b"]*(1-k)[:, None]
def terrain(t):
    c = {k: lin(v)*1.12 for k, v in FT[t].items()}; dz = lambda k: -k*U/Y; H = U/Y
    fresh(); g = G_(1); n = 230000; x, d = g.uniform(0, 16, n), g.uniform(0, 4, n)     # ---- fill: 16 x 4 tiles
    gx, gd = np.meshgrid(np.linspace(-1, 17, 560), np.linspace(-1, 5, 190)); S = Surf(np.stack([gx*U, -tuft(gx, gd), -gd*H], -1), False, flip=True); level.G.skin(S, lambda u, w, v: c["b"]*.5); level.G.build("bk", material=FELT())
    e = 1e-3; Nx, Nz = (tuft(x+e, d)-tuft(x-e, d))/(2*e*U), -(tuft(x, d+e)-tuft(x, d-e))/(2*e*H); N = norm(np.stack([-Nx*-1, -np.ones(n), Nz*1], -1)); P = np.stack([x*U, -tuft(x, d), -d*H], -1)
    fil("f", P, N, body_col(c, x, d, g)*(.55+.5*np.clip(tuft(x, d)/.13, 0, 1))[:, None], .085, np.array([0, 0, -.45]), .55, .7, .0036, 2, (((0, 16*U), 0, U), ((-4*H, 0), 2, H))); shot2(f"fl_{t}_fill", 16, 4, 8, dz(2), 28)
    def lip(s):   # s: 0 back .. 1 bottom of the front hem -> (y, z, ny, nz)
        L1, r, L3 = 1.3, .16, .34; q = s*(L1+r*np.pi/2+L3); a = np.clip((q-L1)/r, 0, np.pi/2); return np.where(q < L1, .84-q, -.46-r*np.sin(a)), np.where(q < L1, 0, -r*(1-np.cos(a)))-np.clip(q-L1-r*np.pi/2, 0, 9), -np.sin(a), np.cos(a)
    def grass(x0, x1, n, seed, per, caps=False):
        g = G_(seed); x = g.uniform(x0, x1, n); s = g.random(n)**.75; y, z, ny, nz = lip(s); lay = np.stack([0*x, 0*x-.25, np.where(s > .8, -.95, .12)], -1); N = np.stack([0*x, ny, nz], -1)
        if caps:
            for xe, sg in ((x0, -1), (x1, 1)): q = np.clip(1-np.abs(x-xe)/.28, 0, 1); z = z-.16*q**2; lay[:, 0] += sg*q*1.1; lay[:, 2] -= q*.5
        k = g.random(n)[:, None]; wv = (.5+.5*np.sin(x*np.pi/2)*np.sin(x*np.pi*1.25+1))[:, None]; C = c["top"]*(1-.55*k*wv)+c["tip"]*.55*k*wv; C = np.where((s > .93)[:, None], c["band"], C); fil(f"g{seed}", np.stack([x*U, y, z], -1), N, C, .185+.10*(g.random(n) > .93), lay, .34, .45, .0046, seed+1, per)
        n2 = n//3; x = g.uniform(x0, x1, n2); fil(f"h{seed}", np.stack([x*U, 0*x-.60, g.uniform(-.42, -.24, n2)], -1), np.tile([0, -1., 0], (n2, 1)), c["band"]*g.uniform(.75, 1.05, (n2, 1)), .20, np.array([0, .3, -1.6]), .30, .4, .0046, seed+2, per)
        gx, gs = np.meshgrid(np.linspace(x0+(.06 if caps else -1), x1+(-.06 if caps else 1), 200), np.linspace(0, .97, 40)); yy, zz, _, _ = lip(gs); level.G.skin(Surf(np.stack([gx*U, yy, zz], -1), False, flip=True), lambda u, w, v: c["band"]*.6); level.G.build("gk", material=FELT())
    fresh(); grass(0, 16, 120000, 11, (((0, 16*U), 0, U),)); shot2(f"fl_{t}_top", 16, 1.6, 8, dz(.2), 40)
    fresh(); grass(0, 2, 15000, 21, (), True); shot2(f"fl_{t}_cap", 3, 1.6, 1, dz(.2), 40)
    R = .30; g = G_(31); n = 42000     # ---- side roll: 4 tiles tall, fur sticking out to the left
    a = g.uniform(-.5, np.pi/2, n); d = g.uniform(0, 4, n); inner = g.random(n) < .30; xx = np.where(inner, R+g.uniform(0, .22, n), R-R*np.sin(np.maximum(a, 0))); yy = np.where(inner, -R, -R*np.cos(np.maximum(a, 0))); N = np.stack([np.where(inner, 0, -np.sin(np.maximum(a, 0))), np.where(inner, -1, -np.cos(np.maximum(a, 0))), 0*a], -1)
    fresh(); gx, gd = np.meshgrid(np.linspace(0, np.pi/2, 14), np.linspace(-1, 5, 40)); level.G.skin(Surf(np.stack([R-R*np.sin(gx)+.03, -R*np.cos(gx)+.03, -gd*H], -1), False), lambda u, w, v: c["b"]*.5); level.G.build("sk", material=FELT())
    fil("s", np.stack([xx, yy, -d*H], -1), N, body_col(c, xx/U, d, g)*.95, .10, np.array([0, 0, -.45]), .5, .7, .0038, 32, (((-4*H, 0), 2, H),)); shot2(f"fl_{t}_side", .75, 4, .075, dz(2), 40)
    fresh(); n = 90000; x = g.uniform(0, 16, n); a = g.uniform(0, np.pi/2, n)      # ---- bottom roll
    gx, ga = np.meshgrid(np.linspace(-1, 17, 100), np.linspace(0, np.pi/2, 14)); level.G.skin(Surf(np.stack([gx*U, -R*np.cos(ga)+.03, R-R*np.sin(ga)+.03], -1), False, flip=True), lambda u, w, v: c["b"]*.4); level.G.build("bk", material=FELT())
    fil("b", np.stack([x*U, -R*np.cos(a), R-R*np.sin(a)], -1), np.stack([0*a, -np.cos(a), -np.sin(a)], -1), body_col(c, x, 0*x, g)*.9, .11, np.array([0, 0, -.45]), .45, .6, .0038, 33, (((0, 16*U), 0, U),)); shot2(f"fl_{t}_bottom", 16, .6, 8, .05, 30)
    fresh(); w = 2.5*U; E = tube([(-w+.02, 0, -.29), (0, 0, -.29), (w-.02, 0, -.29)], .60, .24, front=(0, 0, 1), nu=72, nv=120)      # ---- jump-through ledge: a long stuffed bolster
    level.K.knit(E, 48, 60, lambda u, w_, v: np.where((np.abs(np.asarray(u)) < 1.15)[..., None], c["top"], np.where((np.abs(np.abs(np.asarray(u))-1.28) < .13)[..., None], c["band"], c["a"])), n=70000, ln=.10, spread=.6)
    finish("ledge", 0); shot2(f"fl_{t}_ledge", 5, 1.4, 0, dz(.3), 40)
CW_ = lin("#ffffff")*1.5
def cottonball(c, r, seed, col=CW_, sq=.9, ln=.17):   # lumpy cotton wool: many overlapping tufts of very curly fibre
    g = G_(seed); S = ell(c, (r, r*.7, r*sq), nu=60, nv=36); ph = g.uniform(0, 6, 6); q = S.P-np.asarray(c); S.P = S.P+S.N*(r*.10*(np.sin(q[..., 0]*7/r+ph[0])*np.sin(q[..., 2]*6/r+ph[1])+.6*np.sin(q[..., 0]*13/r+ph[2])*np.sin(q[..., 2]*12/r+ph[3])))[..., None]
    level.FE.append(Bag()); level.FE[-1].skin(S, solid(col*.72)); n = int(26000*r*r/.16)+3000; v = np.arccos(g.uniform(-1, 1, n))/np.pi; u = g.random(n); P, N = S.at(u, v); hairs(f"ct{seed}", P-N*.02, N*.5+g.normal(0, 1., P.shape), ln*g.uniform(.5, 1.3, n), np.clip(np.tile(col, (n, 1))*g.uniform(.9, 1.05, (n, 1)), 0, 1.), .0034, curl=2.2, seg=8)
def cloudshape(seed, w, big=1.):   # a heap of cotton balls
    g = G_(seed)
    for i, t in enumerate(np.linspace(-1, 1, 7)): r = (.30+.34*(1-t*t))*big*g.uniform(.9, 1.1); cottonball((t*w, .1*(i % 2), r*.55-.05), r, seed*31+i, sq=.95, ln=.085)
    for i in range(9): t = g.uniform(-.72, .72); r = g.uniform(.26, .42)*big; cottonball((t*w, -.32-.05*i, (.18+.80*(1-t*t)*g.uniform(.3, 1.))*big), r, seed*31+10+i, sq=.95, ln=.085)
def cotton():
    for i, (w, b) in enumerate(((1.7, 1.), (1.25, .8), (2.2, 1.15))): fresh(); cloudshape(70+i, w, b); finish("c", 0); shot2(f"pr_cloud{i}", 5.6, 2.6, 0, .55, 48)
    fresh()     # friendly cloud you can ride
    for i, t in enumerate(np.linspace(-1.65, 1.65, 7)): cottonball((t, 0, -.40+.02*(i % 2)), .44-.05*abs(t)/1.65, 900+i, sq=.8, ln=.12)
    for g_ in (-1, 1): level.G.skin(ell((g_*.30, -.46, -.36), (.055, .04, .075)), solid(np.array([.02, .015, .03]))); level.FE.append(Bag()); level.FE[-1].skin(ell((g_*.56, -.44, -.50), (.10, .03, .06)), solid(lin("#ff9db8")))
    b = Bag(); b.cord([(-.11, -.50, -.47), (0, -.52, -.54), (.11, -.50, -.47)], .018, lin("#3a2a3a")); b.build("m", material=FELT()); finish("c", 0); shot2("pr_cloudplat", 3.4, 1.6, 0, -.35, 48)
def fluffball(c, r, col, ln=.20, n=None, seed=1, sq=1., dark=.6): 
    S = ell(c, (r, r*.8, r*sq), nu=56, nv=34); level.FE.append(Bag()); level.FE[-1].skin(S, solid(np.asarray(col)*dark)); f = lambda u, w, v: np.asarray(col)*(.80+.45*np.asarray(v))[..., None]; fur(f"fb{seed}", S, n or int(26000*r*r)+3000, f, ln, (0, 0, -.35), .0050, spread=.8, seed=seed, clump=1.2, stand=.9)
def pomtree(x, y, z, h, r, green, trunk, seed, k=1., ln=.24):
    g = G_(seed); b = g.uniform(-.2, .2); level.K.knit(tube([(x, y, z), (x+b, y, z+h*.45), (x, y, z+h)], [(0, r*1.5), (.2, r*1.05), (1, r*.9)], [(0, r*1.5), (.2, r*1.05), (1, r*.9)], nu=48, ends=(False, False)), 20, None, solid(trunk), ln=.07)
    for i, (dx, dz, R) in enumerate(((-.95, .05, .95), (.95, .15, .98), (0, .95, 1.05), (-.05, -.05, 1.05), (.55, .85, .7), (-.6, .8, .75))): fluffball((x+dx*k, y-.25-.1*(i % 2), z+h+dz*k), R*k, green*g.uniform(.86, 1.12), ln*k, seed=seed*17+i)
GREENS = dict(jungle=("#5fbf4a", "#8a5a3a"), rain=("#3f9c80", "#6d5c62"), snow=("#f2f7ff", "#7d70a6"), pond=("#8fd058", "#b07c4c"), ember=("#f0913f", "#5d3c50"), cloud=("#ffc4dc", "#b89ad8"))
def trees():
    for n, (a, b) in GREENS.items(): fresh(); pomtree(0, 0, 0, 3.6, .36, lin(a)*1.1, lin(b), 3); finish("t", 0); shot2(f"pr_tree_{n}", 4.2, 5.4, 0, 2.7*U/Y, 32)
def back():     # periodic 22-unit backdrops: fluffy pom-pom forest and fleece hills
    P = 22
    def bscene(name, fn, spp=20): fresh(); reset((P*48, 12*48), 48, (P/2, 2.5), spp); fn(); finish(name, 0); shoot(f"/tmp/{name}T.png"); print("DONE", name, flush=True)
    def per(x, w): return [x+d for d in (-P, 0, P) if -w < x+d < P+w]
    def mid():
        for i, x in enumerate((1.5, 5.4, 9.0, 12.7, 16.3, 19.8)):
            for xx in per(x, 3.5): pomtree(xx, 0, -1.9, 3.7+(i*37 % 10)*.16, .42, lin("#4fae84")*(1.05 if i % 2 else .88), lin("#8b7a86"), i+20, 1.12, .30)
        for i, (x, r) in enumerate(((0, 1.8), (3.6, 1.6), (7.3, 2.0), (11, 1.7), (14.6, 2.1), (18.3, 1.7))):
            for xx in per(x, 3): fluffball((xx, 1.8, -1.9), r, lin("#6fc4a2")*(1. if i % 2 else .86), .26, 60000, i+60)
        fluffball((P/2, 2.2, -4.2), 1, lin("#4f9e84"), .2, 1000, 99); level.K.knit(sheet(lambda u, v: (-2+u*26, 1.2+0*u, -1.75-v*2), 200, 10, flip=True), 100, None, solid(lin("#5aae8e")), n=90000, ln=.25)
    def far():
        for i, (x, r) in enumerate(((0, 2.5), (4.4, 2.9), (8.9, 2.4), (13.2, 3.1), (17.8, 2.7))):
            for xx in per(x, 4): fluffball((xx, 3, -1.3), r, lin("#a6dcd6")*(1. if i % 2 else .88), .30, 80000, i+80)
    bscene("mid", mid); bscene("far", far)
def frames(name, n, fn, sz=(240, 240), spp=32):
    for i in range(n): reset(sz, 135, (0, 0), spp); level.K, level.G = Plush(), Bag(); level.FE.clear(); CNT[0] = 0; fn(i); finish(name, 0); shoot(f"/tmp/sp/{name}_{i:02d}.png")
    print("DONE", name, flush=True)
def face(p, eyes, r=.05, brow=True):   # shiny safety eyes, grumpy stitched brows
    for x, z in eyes: level.G.skin(ell((x, p[1], z), (r, r*.7, r*1.1)), solid(np.array([.01, .008, .012]))); level.G.skin(ell((x-.015, p[1]-r*.62, z+.02), (r*.28, r*.2, r*.3)), solid(np.array([.95]*3)))
    if brow: b = Bag(); [b.cord([(x+s*.075, p[1]-.02, z+.115), (x-s*.055, p[1]-.045, z+.065)], .016, lin("#2a1a18")) for (x, z), s in zip(eyes, (-1, 1))]; b.build("brow", material=FELT())
def bee(i):    # Buzz: a chubby stuffed bumblebee, facing left
    t = i/4*2*math.pi; Yl, Bk = lin("#ffd23c")*1.1, lin("#2b2228"); z = .03*math.sin(t)
    level.K.knit(tube([(.42, 0, z), (0, 0, z+.02), (-.42, 0, z)], [(0, .20), (.5, .34), (1, .30)], [(0, .18), (.5, .33), (1, .30)], front=(0, -1, 0)), 40, None, lambda u, w, v: np.where((np.sin(np.asarray(v)*2*np.pi*2.2+.6) > .25)[..., None], Bk, Yl), n=26000, ln=.075)
    face((0, -.30), ((-.40, z+.06), (-.18, z+.07)), .05); level.K.cord([(.50, 0, z), (.62, 0, z-.01)], .03, Bk)
    for x in (-.40, -.24): level.K.cord([(x, -.05, z+.26), (x-.05, -.06, z+.42), (x-.12, -.08, z+.50)], .014, Bk); level.K.knit(ell((x-.12, -.08, z+.51), (.045,)*3), 8, None, solid(Bk), n=900, ln=.03)
    a = 62*math.sin(t); [level.felt("w", np.c_[.17*np.cos(np.linspace(0, 2*np.pi, 40, endpoint=False)), .30*np.sin(np.linspace(0, 2*np.pi, 40, endpoint=False))+.26], .04, basis((0, -1, .1))@np.array([[math.cos(math.radians(k)), 0, math.sin(math.radians(k))], [0, 1, 0], [-math.sin(math.radians(k)), 0, math.cos(math.radians(k))]]), lin("#eaf6ff"), np.array([.04+j*.10, -.10+j*.25, z+.26]), lin("#9fc8ea")) for j, k in enumerate((20+a*.55, 38+a*.45))]
def pins(i):   # Prickles: a grumpy tomato pincushion that trundles along
    t = i/4*2*math.pi; r = .40; Rd = lin("#e23b34")*1.1; z = -.02+.02*abs(math.sin(t)); g = G_(4); S = ell((0, 0, z), (r*1.08, r, r*.80), nu=64, nv=36)
    S.P = S.P*1.; level.K.knit(S, 40, None, lambda u, w, v: np.where((np.abs(np.sin(np.asarray(u)*3)) < .10)[..., None], lin("#8e1f24"), Rd), n=22000, ln=.035); [level.leaf(np.array([.12*math.sin(k), -.10*math.cos(k), z+r*.80]), .30, .07, math.degrees(k)*.0+(-60, 60, -20, 25)[j], lin("#4f9e3a")) for j, k in enumerate((-1.5, 1.5, -.5, .5))]
    face((0, -.385), ((-.24, z+.03), (.00, z+.03)), .05)
    for k in range(9):
        a = math.radians(-78+k*19.5+7*math.sin(t)); d = np.array([math.sin(a), g.uniform(-.25, .1), math.cos(a)]); p0 = np.array([0, 0, z])+d*np.array([r*1.0, r, r*.78]); p1 = p0+d*.26; level.G.skin(tube([p0, (p0+p1)/2, p1], .011, .011, nu=10, ends=(False, False)), solid(np.array([.72, .74, .80]))); level.G.skin(ell(p1, (.052,)*3), solid(lin(("#ffd23c", "#4aa3e0", "#f7f3ea", "#ff8ab0")[k % 4])))
    for s in (-1, 1): level.K.knit(ell((s*.17+.06*math.sin(t)*s, -.10, -.38+.05*max(0, math.sin(t)*s)), (.12, .15, .07)), 10, None, solid(lin("#8e1f24")), n=2500, ln=.03)
def heart_outline(k=1.): t = np.linspace(0, 2*np.pi, 90, endpoint=False); return np.c_[16*np.sin(t)**3, 13*np.cos(t)-5*np.cos(2*t)-2*np.cos(3*t)-np.cos(4*t)+2.5]/17*k
def heart(c, k, col, ln=.045, th=.42):
    o = heart_outline(k); rs = np.array([0, .3, .6, .8, .92, 1.0, .95, .6, 0]); hh = np.array([1, .97, .84, .62, .38, 0, -.35, -.8, -.9])*th*k; Pq = np.stack([np.stack([o[:, 0]*r, np.full(len(o), -h), o[:, 1]*r], -1) for r, h in zip(rs, hh)]); S = Surf(Pq[::-1]+np.asarray(c), True); level.K.knit(S, 40, None, solid(col), n=int(26000*k*k)+3000, ln=ln, spread=.6)
    for i in range(0, 60, 2): a, b = [np.array([np.interp(q, range(91), np.r_[o[:, j], o[0, j]]) for j in (0, 1)])*.78 for q in (i*1.5, i*1.5+1.7)]; level.K.cord([np.array([a[0], -th*k*.70, a[1]])+c, np.array([b[0], -th*k*.70, b[1]])+c], .020*k+.004, lin("#fff3ea"), smooth=False)
def pr(name, w, h, cz, fn, spp=40): fresh(); fn(); finish(name, 0); shot2(f"pr_{name}", w, h, 0, cz, spp)
def star(c, k, col, y): t = np.linspace(0, 2*np.pi, 10, endpoint=False)+np.pi/2; r = np.where(np.arange(10) % 2 == 0, .29, .14)*k; o = np.c_[np.cos(t)*r, np.sin(t)*r]; o = np.vstack([np.linspace(o[i], o[(i+1) % 10], 6, endpoint=False) for i in range(10)]); level.felt("star", o, .05, basis((0, -1, 0)), col, np.array([c[0], y, c[1]]), lin("#fff6cf"))
def props():
    pr("heart", 1.3, 1.3, 0, lambda: heart((0, 0, 0), .50, lin("#f0344e")*1.15))
    pr("leafshot", .8, .8, 0, lambda: level.leaf(np.array([0, 0, 0.]), .66, .20, 90, lin("#58b83c")*1.1, (0, -1, 0)))
    def pillow():
        a = np.linspace(0, 2*np.pi, 90, endpoint=False); q = (np.abs(np.cos(a))**5+np.abs(np.sin(a))**5)**(-1/5); pr_ = [(0, 1.), (.4, .96), (.75, .72), (.93, .36), (1.0, 0), (.93, -.36), (.75, -.72), (0, -1)]
        S = Surf(np.stack([np.stack([q*np.sin(a)*1.32*r, -q*np.cos(a)*.62*r, np.full(90, .34+.34*h)], -1) for r, h in pr_[::-1]]), True); level.K.knit(S, 40, None, lambda u, w, v: np.where((np.abs(np.asarray(w)-.57) < .05)[..., None], lin("#fff3d8"), lin("#ff7fae")*1.05), n=52000, ln=.075); star((0, .34), .62, lin("#ffe05a"), -.70)
    pr("pillow", 2.3, 1.1, .36, pillow)
    def arch():
        for r, col in ((1.42, "#f0344e"), (1.16, "#ffd23c"), (.92, "#58b8f0")): P = [(-r, 0, 0), (-r, 0, 1.7)]+[(-r*math.cos(t), 0, 1.7+r*math.sin(t)) for t in np.linspace(.2, math.pi-.2, 9)]+[(r, 0, 1.7), (r, 0, 0)]; level.K.knit(tube(P, .14, .16, nu=36, nv=150, ends=(False, False)), 16, None, solid(lin(col)*1.1), n=26000, ln=.06)
        for s in (-1, 1): cottonball((s*1.2, -.1, .12), .36, 40+s, ln=.12)
    pr("arch", 2.8, 2.9, 1.65, arch)
    def flag(): level.K.knit(tube([(0, 0, 0), (0, 0, .9), (0, 0, 1.7)], .055, .055, nu=24), 10, None, solid(lin("#fff3d8")), ln=.02); level.K.knit(ell((0, 0, 1.75), (.12,)*3), 10, None, solid(lin("#ffd23c")*1.1), ln=.05); level.K.knit(ell((0, 0, .05), (.42, .30, .12)), 20, None, solid(lin("#ffffff")*1.2), ln=.08); o = np.array([(0, .32), (.85, 0), (0, -.32)]); o = np.vstack([np.linspace(o[i], o[(i+1) % 3], 14, endpoint=False) for i in range(3)])-np.array([.28, 0]); level.felt("p", o, .07, basis((0, -1, 0)), lin("#3f94e0"), np.array([.33, -.05, 1.32]), lin("#ffffff"))
    pr("flag", 1.4, 1.9, .95, flag)
    for i, c in enumerate(("#f0344e", "#3f94e0", "#ffd23c")):
        def patch(c=c, i=i): t = [np.array([(-.5, .42), (.5, .5), (.46, -.46), (-.46, -.5)]), heart_outline(.52), np.array([(-.42, .5), (.42, .5), (.55, 0), (.42, -.5), (-.42, -.5), (-.55, 0)])][i]; n = len(t); t = t if n > 9 else np.vstack([np.linspace(t[k], t[(k+1) % n], 14, endpoint=False) for k in range(n)]); level.felt("pt", t, .05, basis((0, -1, 0)), lin(c)*.9, np.zeros(3), lin("#fff6e6"))
        pr(f"patch{i}", 1.1, 1.1, 0, patch)
    pr("sbutton", .5, .5, 0, lambda: level.button((0, 0, 0), (0, -1, 0), .22, lin("#ffd23c")))
    old = kit.props2; 
    for n in ("flower0", "flower1", "flower2", "leaves", "yarnball", "sign", "spikes", "fire", "fire_top", "vines", "barrel", "cage", "water", "zap", "bubble"):
        if os.path.exists(f"/tmp/pr_{n}.png"): os.remove(f"/tmp/pr_{n}.png")
    fr = kit.fresh; go = [f"tree_{t}" for t in ("jungle", "rain", "snow", "pond", "ember")]+["yarnshot"]; bak = [n for n in go if not os.path.exists(f"/tmp/pr_{n}.png")]
    for n in bak: open(f"/tmp/pr_{n}.png", "w").close()
    old(); [os.remove(f"/tmp/pr_{n}.png") for n in bak]
    pr("yarnball", 1.0, 1.0, .42, lambda: fluffball((0, 0, .42), .34, lin("#f0445a"), .16, 16000, 5)); pr("zap", .8, .8, 0, lambda: fluffball((0, 0, 0), .24, lin("#ffe14a")*1.2, .13, 12000, 6)); pr("water", .7, .6, 0, lambda: (fluffball((.10, 0, 0), .17, lin("#63bdf5")*1.1, .08, 9000, 7), level.K.knit(tube([(-.34, 0, 0), (-.1, 0, 0), (.1, 0, 0)], [(0, .02), (1, .16)], [(0, .02), (1, .16)], front=(0, -1, 0)), 10, None, solid(lin("#63bdf5")*1.1), n=5000, ln=.05)))
    for i in range(12): reset((130, 130), 135, (0, 0), 32); level.K = Plush(); CNT[0] = 0; level.bone((0, 0, 0), 28, .20); S0 = [o for o in bpy.context.scene.objects if o.type in ("CURVES",)]; e = sprites.empty(i/12*2*math.pi); level.K.build("b", e); [setattr(o, "parent", e) for o in S0]; shoot(f"/tmp/sp/bone_{i:02d}.png")
    for j, c in enumerate(("#ffffff", "#ffd23c", "#ff7fae")): reset((80, 80), 135, (0, 0), 32); level.K, level.G = Plush(), Bag(); level.FE.clear(); fluffball((0, 0, 0), .14, lin(c)*1.1, .10, 5000, j+3); finish("p", 0); shoot(f"/tmp/sp/pom_{j}.png")
def foes(): frames("bee", 4, bee); frames("pins", 4, pins)
def boxes():   # crate, block, rocks through level.py's own code, but plush
    src = open("level.py").read(); i = src.index('if which == "props"'); 
    def sq(c, s, A, D, pat):
        a = np.linspace(0, 2*np.pi, 64, endpoint=False); q = (np.abs(np.cos(a))**8+np.abs(np.sin(a))**8)**(-1/8); th = np.linspace(0, np.pi, 40); ps = np.abs(np.sin(th))**.28; pz = -np.sign(np.cos(th))*np.abs(np.cos(th))**.28
        level.K.knit(Surf(np.stack([ps[:, None]*q*np.sin(a)*s, -ps[:, None]*q*np.cos(a)*s, pz[:, None]*np.ones(64)*s], -1)+c, True), 40, None, lambda u, w, v: np.where(((np.abs(np.sin(np.asarray(u)*2)) < .30) | (np.asarray(v) < .32) | (np.asarray(v) > .68))[..., None], D, A), n=44000, ln=.06)
    pr("crate", 1.3, 1.3, .64, lambda: (sq((0, 0, .64), .56, lin("#ffcf8a"), lin("#d98a45"), 0), star((0, .64), 1.05, lin("#f7d23c"), -.66))); pr("block", 1.3, 1.3, .68, lambda: (sq((0, 0, .68), .62, lin("#8fd0ff"), lin("#4a90e0"), 0), heart((0, -.62, .68), .24, lin("#ffffff"), .02)))
    def lump(r, h, c, y): level.K.knit(tube([(0, 0, 0), (.05, 0, h*.5), (-.04, 0, h)], [(0, r*.95), (.45, r), (1, r*.6)], [(0, r*.75), (1, r*.5)], nu=72), 26, None, solid(c), n=int(46000*r), ln=.09 if r > .8 else .07); level.G.skin(ell((-.17*h, -y, h*.52), (.045*h**.4, .04, .055*h**.4)), solid(np.array([.01]*3))); level.G.skin(ell((.15*h, -y, h*.52), (.045*h**.4, .04, .055*h**.4)), solid(np.array([.01]*3))); b = Bag(); b.cord([(-.06*h, -y-.02, h*.38), (0, -y-.03, h*.36), (.06*h, -y-.02, h*.38)], .018, lin("#33302e")); b.build("m", material=FELT())
    pr("rock", 1.3, 1.1, .55, lambda: lump(.54, .84, lin("#b9b2aa"), .45)); pr("boulder", 2.3, 2.0, 1.05, lambda: lump(1.06, 1.9, lin("#a8927e"), .90)); pr("stone", 2.3, 2.0, 1.0, lambda: lump(1.04, 1.8, lin("#7fa6dc"), .88))
def maps():
    ui.Bag = Plush; ui.level.K = Plush(); LEN[0] = .10; ui.tree = lambda X, Y_, z, h, r, can, seed=0, st=.1, c1=None, green=None: (level.K.knit(tube([(X, Y_, z), (X, Y_, z+h*.6), (X, Y_, z+h)], r, r, nu=20), 10, None, solid(lin("#8a5a3a")), n=1500), fluffball((X, Y_, z+h+.12), can[0][2]*1.05, np.asarray(green)*1.25, .13, 7000, seed+200)); ui.wmap("map1"); ui.wmap("map2"); LEN[0] = .055; ui.icons()
def flame(x, y, h, r, seed, cs, z0=0.):   # soft furry flame
    g = G_(seed); P = [(x+.10*math.sin(j*1.3+seed)*(j/5), y, z0+h*j/5) for j in range(6)]; S = tube(P, [(0, r*.8), (.35, r), (1, .02)], [(0, r*.8), (.35, r*.9), (1, .02)], nu=32); a, b = lin(cs[0])*1.15, lin(cs[1])*1.2
    level.K.knit(S, 16, None, lambda u, w, v: a*(1-np.asarray(v))[..., None]+b*np.asarray(v)[..., None], n=int(9000*h*r/.15), ln=.085, lay=(0, 0, .9), spread=.35, rad=.0040)
FC = (("#f0401e", "#ff8a1f"), ("#ff7a1a", "#ffc02e"), ("#ffa21f", "#ffe45a"))
def soft():
    def col(fur_, top):
        for k in range(11): g = G_(k); x = -.44+.088*k+g.uniform(-.03, .03); fur_(k, x, g)
    T_ = U/Y
    def wall(): [flame(-.46+.115*k, -.1-.13*(k % 3), 1.0, .13, k+d*20, FC[k % 3], d*T_/2-T_*.75) for d in range(4) for k in range(9)]
    pr("fire", 1.2, 1.0, U/2/Y, wall); pr("fire_top", 1.2, 1.0, U/2/Y, lambda: [flame(-.46+.115*k, -.1-.13*(k % 3), .55+.35*((k*37) % 10)/10, .13, k, FC[k % 3], -.08) for k in range(9)])
    def vines():
        for k in range(6): x = -.42+k*.168; level.K.knit(tube([(x+.06*math.sin(j*2*math.pi/6+k*2), -.12-.12*(k % 2), (j-1)*T_/6) for j in range(9)], .085, .085, nu=24, nv=90, ends=(False, False)), 12, None, solid(lin(("#3f9a3a", "#5dba45", "#2f8238")[k % 3])*1.1), n=7000, ln=.07)
        for k in range(8): g = G_(k+3); level.leaf(np.array([g.uniform(-.40, .40), -.42-.02*k, .12+k*T_/9]), .44, .14, g.uniform(-150, 150), lin("#7ccf4a")*g.uniform(.8, 1.1))
    pr("vines", 1.2, 1.0, U/2/Y, vines)
def letter(ch, k=.50, z=0.):
    f = bpy.data.fonts.load(os.path.abspath("../../assets/fredoka-bold.ttf")); cu = bpy.data.curves.new("t", "FONT"); cu.body = ch; cu.font = f; cu.size = k; cu.extrude = .05; cu.bevel_depth = .022; cu.bevel_resolution = 5; cu.align_x = "CENTER"; o = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.update(); m = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o)
    V = np.array([v.co[:] for v in m.vertices]); m.calc_loop_triangles(); F = np.array([q.vertices[:] for q in m.loop_triangles]); c = (V.max(0)+V.min(0))/2; mesh("L"+ch, np.stack([V[:, 0]-c[0], -.24-V[:, 2], V[:, 1]-c[1]+z], 1), F, np.tile(ui.CR, (len(V), 1)), FELT())
def pad():      # controller face buttons + full D-pad
    ui.Bag = Plush
    def one(n, col, fn): ui.fresh((220, 220), 212); level.K = Plush(); CNT[0] = 0; ui.disc(lin(col)*1.1); fn(); finish(n, 0); shoot(f"/tmp/ui_{n}.png"); print("DONE", n, flush=True)
    for n, c in (("a", "#4fa84a"), ("b", "#d8423a"), ("x", "#3b82c9"), ("y", "#e6a52b")): one(n, c, lambda n=n: letter(n.upper(), .62))
    one("up", "#5a5f78", lambda: ui.L([(0, -.2), (0, .2)], [(-.17, .02), (0, .2), (.17, .02)])); one("down", "#5a5f78", lambda: ui.L([(0, .2), (0, -.2)], [(-.17, -.02), (0, -.2), (.17, -.02)]))
    one("left", "#5a5f78", lambda: ui.L([(.2, 0), (-.2, 0)], [(-.02, .17), (-.2, 0), (-.02, -.17)])); one("right", "#5a5f78", lambda: ui.L([(-.2, 0), (.2, 0)], [(.02, .17), (.2, 0), (.02, -.17)]))
    pills()
def pills():    # Select / Start: light fluffy pill, big dark flat lettering that stays sharp when small
    from PIL import Image, ImageDraw, ImageFont
    ui.Bag = Plush; ui.fresh((330, 130), 212); level.K = Plush(); CNT[0] = 0; r = [(0, .16), (.10, .27), (.90, .27), (1, .16)]
    level.K.knit(tube([(-.70, 0, 0), (0, 0, 0), (.70, 0, 0)], r, r, front=(0, -1, 0), nu=40, nv=80), 20, None, solid(lin("#fff0cf")*1.15), n=26000, ln=.035); finish("pill", 0); shoot("/tmp/ui_pill.png")
    for n in ("start", "select"):
        im = Image.open("/tmp/ui_pill.png").convert("RGBA"); d = ImageDraw.Draw(im); f = ImageFont.truetype(os.path.abspath("../../assets/fredoka-bold.ttf"), 64); t = n.upper(); sp = 5; ws = [d.textlength(c, font=f) for c in t]; x = 165-(sum(ws)+sp*(len(t)-1))/2
        for c, w in zip(t, ws): d.text((x, 65), c, font=f, fill=(58, 24, 92, 255), anchor="lm"); x += w+sp
        im.save(f"/tmp/ui_{n}.png"); print("DONE", n, flush=True)
def under():    # things to crawl under, sheets of 5 tiles: left end, 3 repeating, right end
    w = 2.5*U; Br, Lt = lin("#a5714a")*1.1, lin("#f0cf9a")*1.1
    fresh(); E = tube([(-w+.04, 0, -.60), (0, 0, -.60), (w-.04, 0, -.60)], .60, .56, front=(0, 0, 1), nu=72, nv=120)
    level.K.knit(E, 48, 60, lambda u, w_, v: np.where((np.abs(np.asarray(u)) < .8)[..., None], lin("#7ccf4a"), np.where((np.abs(np.sin(np.asarray(u)*4.5+np.sin(np.asarray(v)*40)*.4)) < .25)[..., None], Br*.62, Br)), n=90000, ln=.085, spread=.6)
    for s in (-1, 1):
        x = s*(w-.03)
        for r, c in ((.50, Lt), (.34, Br*.8), (.22, Lt)): level.K.knit(ell((x-s*.10*(r < .5), -.33, -.60), (.07, .20*r/.5+.12, r)), 14, None, solid(c), n=5000, ln=.04)
    for i, x in enumerate((-1.6, .5, 1.9)): level.leaf(np.array([x, -.55, -.16]), .42, .13, (-60, 50, 20)[i], lin("#58b83c"))
    for i, x in enumerate((-.6, 1.2)): level.K.knit(tube([(x, -.60, -.75), (x, -.64, -.62), (x, -.66, -.52)], .05, .05, nu=16), 8, None, solid(Lt), n=900, ln=.02); level.K.knit(ell((x, -.68, -.46), (.15, .13, .09)), 10, None, solid(lin("#f0445a")), n=3500, ln=.03)
    finish("log", 0); shot2("pr_log", 5, 1.4, 0, -.3*U/Y, 40)
    fresh()
    for k in range(15): x = -w+(k+.5)*w*2/15; level.K.knit(tube([(x, -.70, -.16), (x, 0, -.14), (x, .8, -.14)], .20, .13, front=(0, 0, 1), nu=28, nv=30), 14, None, solid((Lt if k % 2 else Br)*(.95+.1*(k % 3 == 0))), n=6000, ln=.05)
    for y, z in ((-.74, -.36), (-.70, .50)): level.K.knit(tube([(-w, y, z), (0, y, z-.06), (w, y, z)], .07, .07, nu=20, nv=90), 12, None, solid(lin("#fff0cf")*1.1), n=16000, ln=.04)
    for k in range(6): x = -w+k*w*2/5; x = max(-w+.10, min(w-.10, x)); level.K.knit(tube([(x, -.72, -.5), (x, -.72, .1), (x, -.72, .62)], .09, .09, nu=20), 12, None, solid(lin("#d8623a")), n=5000, ln=.045); level.K.knit(ell((x, -.72, .68), (.13,)*3), 10, None, solid(lin("#ffd23c")*1.1), n=3500, ln=.05)
    finish("bridge", 0); shot2("pr_bridge", 5, 2.0, 0, 0, 40)
    def spot():    # "throw your buddy here" sign: a big arrow pointing up with a Y button
        level.K.knit(tube([(0, 0, 0), (0, 0, .5), (0, 0, .9)], .07, .07, nu=20), 10, None, solid(Br), n=4000, ln=.03); o = np.array([(0, .62), (.52, .08), (.26, .08), (.26, -.48), (-.26, -.48), (-.26, .08), (-.52, .08)]); o = np.vstack([np.linspace(o[i], o[(i+1) % 7], 8, endpoint=False) for i in range(7)]); level.felt("ar", o, .08, basis((0, -1, 0)), lin("#ffc93c")*1.1, np.array([0, -.10, 1.25]), lin("#ffffff"))
        level.K.knit(ell((0, -.20, 1.10), (.21, .06, .21)), 14, None, solid(lin("#d8622a")), n=5000, ln=.03); letter("Y", .34, 1.10)
    pr("spot", 1.4, 2.1, 1.0, spot)
def inch(i):    # Inchy: a flat fuzzy caterpillar, too low to hit standing up
    t = i/4*2*math.pi; cs = [lin(c)*1.1 for c in ("#8fd94a", "#5fbf4a", "#8fd94a", "#5fbf4a", "#ffd23c")]
    for k in range(5): x = .44-.21*k-.02*math.sin(t); z = -.30+.07*max(0, math.sin(t+k*1.1)); level.K.knit(ell((x, 0, z), (.15, .15, .135+.02*(k == 4))), 12, None, solid(cs[k]), n=5200, ln=.05); level.G.skin(ell((x, -.10, -.43), (.045, .05, .035)), solid(lin("#d8622a")))
    face((0, -.145), ((-.47, z+.02), (-.36, z+.02)), .032)
    for x in (-.44, -.36): level.K.cord([(x, -.02, z+.11), (x-.03, -.03, z+.20), (x-.07, -.04, z+.25)], .012, lin("#2b2228")); level.K.knit(ell((x-.07, -.04, z+.26), (.032,)*3), 8, None, solid(lin("#f0445a")), n=500, ln=.02)
if __name__ == "__main__":
    for a in sys.argv[1:]: {"props": props, "cotton": cotton, "trees": trees, "back": back, "foes": foes, "boxes": boxes, "soft": soft, "pad": pad, "pills": pills, "under": under, "inch": lambda: frames("inch", 4, inch), "maps": maps}[a]() if not a in FT else terrain(a)
