"""The toys, modelled from the photos in reference/. Each function builds one posed frame."""
from yarn import *
OR, CR, BK = lin("#e3910f"), lin("#f0e2c4"), lin("#17161c")
def empty(rotz=0, loc=(0, 0, 0), sc=1.):
    e = bpy.data.objects.new("root", None); bpy.context.scene.collection.objects.link(e); e.rotation_euler = (0, 0, rotz); e.location = loc; e.scale = (sc,)*3 if np.isscalar(sc) else sc; return e
REST = dict(lean=0., nod=0., squash=0., legL=(0, 0, 0), legR=(0, 0, 0), armL=(.25, .1), armR=(.25, .1), tail=0., blink=0., ear=0., bob=0.)

def leg(sx, fwd, lift, kick, hip, L=.52):
    """fwd: foot forward offset, lift: foot height, kick: toe pitch (+ up)."""
    h = np.array(hip); a = np.array([sx*1.08, h[1]-fwd, max(.13, .13+lift)]); k = (h+a)/2+np.array([0, -.10-.12*lift, .02])
    c, s = math.cos(kick), math.sin(kick); toe = a+np.array([0, -c*.24, s*.24-.01])
    return [h, k, a+[0, .02, .03], a+np.array([0, -c*.1, s*.1-.01]), toe]
def arm(sx, sh, out, swing, L=.56):
    """out: angle away from body, swing: + forward."""
    sh = np.array(sh); g = np.sign(sx); d = np.array([g*math.sin(out), -math.sin(swing)*math.cos(out), -math.cos(swing)*math.cos(out)])
    mid = sh+d*L*.5+np.array([g*.05, .03, 0]); return [sh-d*.05, mid, sh+d*L]

def tigey(p, root, q=1.):
    p = {**REST, **p}; B = Bag(); sq = p["squash"]; Z = lambda z: .42+(z-.42)*(1-sq*.28)+p["bob"]; wide = 1+sq*.22
    ln, nd = p["lean"], p["nod"]
    zs = np.linspace(.40, 2.06, 9); spine = [(0, -ln*((z-.4)/1.2)**1.5*.6-nd*max(0, z-1.2)*.5, Z(z)) for z in zs]
    rel = lambda z: (z-.40)/1.66
    prof = lambda t: [(rel(z), r*wide) for z, r in t]
    rx = prof([(.4, .30), (.55, .39), (.78, .43), (1.0, .39), (1.16, .355), (1.32, .45), (1.55, .50), (1.8, .47), (2.06, .36)])
    ry = prof([(.4, .26), (.55, .33), (.78, .36), (1.0, .31), (1.16, .29), (1.32, .36), (1.55, .41), (1.8, .39), (2.06, .30)])
    snout = lambda a, t: .10*np.exp(-(((a+np.pi) % (2*np.pi)-np.pi)/.62)**2-((t-rel(1.44))/.085)**2)+.04*np.exp(-(((a+np.pi) % (2*np.pi)-np.pi)/.8)**2-((t-rel(.76))/.13)**2)
    S = tube(spine, rx, ry, nu=96, nv=120, bump=snout)
    zr = lambda w: .40+w*1.66
    def col(u, w, v):
        z = zr(w); a = np.abs(u); out = np.broadcast_to(OR, u.shape+(3,)).copy()
        mz = np.interp(z, [1.19, 1.24, 1.34, 1.48, 1.58, 1.63, 1.64], [0, .28, .72, .92, .86, .70, 0])
        bl = ((u/.92)**2+((z-.78)/.32)**2) < 1
        for zi, amp in ((.60, .05), (.81, .055), (1.01, .045)):
            tip = np.clip((a-.62)/.8, 0, 1)*np.clip((2.75-a)/.8, 0, 1); 
            out[np.abs(z-zi-.02*np.sin(a*5)) < amp*np.sqrt(tip)*(.75+.25*np.sign(np.sin(a*9)))] = BK
        for zi in (1.24, 1.34):
            tip = np.clip((a-1.15)/.3, 0, 1)*np.clip((2.0-a)/.3, 0, 1); out[np.abs(z-zi) < .026*tip] = BK
        for uc, z0 in ((0, 1.86), (.36, 1.90), (-.36, 1.90)): out[(np.abs(u-uc) < .10) & (z > z0) & (z < z0+.13)] = BK
        out[(a < mz)] = CR; out[bl & (a < .92)] = CR
        return out
    B.knit(S, 46, 40, col)
    at = lambda u, z, off=0.: (lambda PN: (PN[0]+PN[1]*off, PN[1]))(S.at(np.asarray(u, float)/(2*np.pi), S.v_of(rel(np.asarray(z, float)))))
    # ears
    for g in (-1, 1):
        P, N = at(g*1.42, 1.79); f = norm(np.array([g*.38, -1, .0])); up = norm(np.array([g*(.55+p["ear"]*.4), .1, .9])); R = basis(f, up); c = P+np.array([g*.10, -.02, .03])
        E = tube([c-R[:, 2]*.19, c, c+R[:, 2]*.19], [(0, .16), (.5, .20), (1, .17)], .075, front=f, nu=48, nv=40)
        B.knit(E, 24, 12, lambda u, w, v: np.where((((np.sin(u))/.68)**2+((w-.46)/.33)**2 < 1)[..., None] & (np.abs(u) < 1.5)[..., None], CR, OR), fat=1.05)
    # limbs, with bold jagged bands like the toy (few, heavy)
    def limb(bands, paw):
        def f(u, w, v):
            o = np.broadcast_to(OR, u.shape+(3,)).copy()
            for b, wd, ph in bands:
                tip = .35+.65*np.clip(np.cos(u-ph)*.5+.5, 0, 1); o[np.abs(w-b-.03*np.sign(np.sin(u*3))) < wd*tip] = BK
            if paw:
                for k in (-.55, 0, .55): o[(np.abs(u-k) < .16) & (w > .90) & (w < .975)] = BK
            return o
        return f
    hipz = Z(.60)
    for g, k, bs in ((-1, "legL", [(.20, .05, 1), (.42, .055, 1.5)]), (1, "legR", [(.20, .05, -1), (.42, .055, -1.5)])):
        fw, li, ki = p[k]; pts = leg(g*.21, fw, li, ki, (g*.19, 0, hipz))
        B.knit(tube(pts, [(0, .15), (.5, .145), (.78, .165), (1, .155)], [(0, .15), (.5, .14), (.78, .135), (1, .12)], front=(0, -.75, .66), nu=48), 20, 24, limb(bs, 1))
    for g, k in ((-1, "armL"), (1, "armR")):
        P, N = at(g*1.55, 1.05); pts = arm(g, P-np.array([g*.05, 0, 0]), *p[k])
        B.knit(tube(pts, [(0, .115), (.6, .115), (1, .13)], [(0, .11), (1, .12)], front=(0, -.9, .1) if abs(p[k][1]) < 1.2 else (0, -.2, 1), nu=48), 17, 19, limb([(.27, .06, g*1.5), (.60, .06, g*1.5)], 1))
    # tail with the black tip
    P, N = at(math.pi, .62); w = p["tail"]
    B.knit(tube([P-N*.05, P+[w*.10, .22, -.02], P+[w*.35, .40, .22], P+[w*.6, .42, .52], P+[w*.55, .30, .74]], .078, .078, nu=40), 13, 27, lambda u, w_, v: np.where((w_ > .74)[..., None], BK, OR))
    # stitched face: yarn lying on the knit
    def line(uz, r=.0135, c=BK, off=.045): Q, _ = at([a for a, _ in uz], [b for _, b in uz], off); B.cord(Q, r, c)
    for g in (-1, 1):
        for z0, z1 in ((1.50, 1.56), (1.455, 1.47), (1.41, 1.385)): line([(g*.36, z0), (g*.6, (z0+z1)/2+.006), (g*.92, z1)])
        line([(0, 1.44), (0, 1.385), (g*.07, 1.335), (g*.17, 1.325), (g*.25, 1.36)], .016)
    line([(0, 1.52), (0, 1.45), (0, 1.385)], .016)
    G = Bag()
    P, N = at(0, 1.545, .045); R = basis(N); n = ell(P, (.088, .05, .058), R); n.P[..., :] += 0; B.skin(n, lambda u, w, v: BK*1.2, .0)
    for t in np.linspace(-.07, .07, 9): B.cord([P+R@np.array([t, -.05*math.sqrt(1-(t/.095)**2), z]) for z in (.035-.2*abs(t), 0, -.045+.35*abs(t))], .0095, BK*1.3)
    for g in (-1, 1):
        P, N = at(g*.44, 1.745, .035); R = basis(N); h = .092*(1-.85*p["blink"])
        G.skin(ell(P, (.062, .035, h), R), lambda u, w, v: BK*.6)
        if p["blink"] < .5: G.skin(ell(P+R@np.array([-.018, -.033, .034]), (.019, .009, .023), R), lambda u, w, v: np.array([.95]*3))
        line([(g*.33, 1.865), (g*.45, 1.90), (g*.60, 1.875)], .016, off=.05)
        for k in (.0, .055): line([(g*(.57+k*.4), 1.80-k*.8), (g*(.68+k*.4), 1.835-k*.9)], .009, off=.045)
    B.build("tigey", root, fuzz=int(42000*q), flen=.026, frad=.0010); G.build("eyes", root, material=GLOSS()); return S

# ================= plush pile toys
GR, YL, BR = lin("#84cc6a")*1.12, lin("#fbf2b4")*1.35, lin("#4a2a1c")
def pile(S, n, color, root, name, ln=.05, seed=1, lay=(0, 0, -1), q=1., **k):
    b = Bag(); b.skin(S, lambda u, w, v: np.array(color(u, w, v), float)*.55, -.004); b.build(name+"_s", root, material=FELT())
    if q: fur(name, S, int(n*q), color, ln, lay, parent=root, seed=seed, **k)
solid = lambda c: (lambda u, w, v: np.broadcast_to(c, np.shape(u)+(3,)))

def froggy(p, root, q=1.):
    p = {**REST, **p}; sq = p["squash"]; wide = 1+sq*.22; ln, nd = p["lean"], p["nod"]
    Z = lambda z: .40+(z-.40)*(1-sq*.28)+p["bob"]; off = lambda z: -ln*max(0, (z-.4)/1.2)**1.5*.6
    body = tube([(0, off(z), Z(z)) for z in (.36, .6, .85, 1.08, 1.25)], [(0, .33*wide), (.35, .42*wide), (.7, .34*wide), (1, .25)], [(0, .30), (.35, .36), (.7, .28), (1, .22)], nu=64)
    pile(body, 30000, solid(GR), root, "fb", .055, 3, q=q)
    hy = off(1.5)-nd*.15; hz = Z(1.5); tilt = nd*.6-ln*.1; ct, st = math.cos(tilt), math.sin(tilt); R = np.array([[1, 0, 0], [0, ct, st], [0, -st, ct]]).T
    H = lambda v: np.array([0, hy, hz])+R@np.asarray(v, float)
    # upper head (green, long snout) sits over a cream jaw, like the toy
    top = ell(H((0, -.04, .06)), (.50, .47, .36), R, 48, 32); pile(top, 32000, solid(GR), root, "fh", .055, 4, lay=(0, -.4, -.8), q=q)
    jaw = ell(H((0, -.05, -.10)), (.455, .435, .27), R, 48, 32); pile(jaw, 16000, solid(YL), root, "fj", .022, 5, q=q, spread=.25, rad=.0020)
    B, G = Bag(), Bag()
    M = []
    for t in np.linspace(-1.25, 1.25, 25):   # wide stitched smile, on the seam
        n = np.array([math.sin(t), -math.cos(t)]); zz = -.115+.105*(abs(t)/1.25)**2.2; r = .5*math.sqrt(max(.05, 1-((zz-.0)/.40)**2)); M.append(H((n[0]*.505*r/.5, -.05+n[1]*.475*r/.5, zz)))
    B.cord(M, .021, BR)
    for g in (-1, 1):
        c = H((g*.30, -.02, .37)); f = norm(R@np.array([g*.42, -1, .10])); E = basis(f)
        bump = ell(c, (.185, .175, .20), E, 40, 26); pile(bump, 9000, solid(GR), root, f"fe{g}", .045, 6+g, lay=(0, .3, .6), q=q)
        pat = ell(c+f*.085+E[:, 2]*-.035, (.165, .150, .190), E, 40, 26); pile(pat, 9000, solid(YL), root, f"fp{g}", .016, 9+g, q=q, spread=.2, rad=.0018)
        h = 1-.88*p["blink"]; e = c+f*.215+E[:, 2]*.0
        G.skin(ell(e, (.078, .055, .082*h), E), solid(np.array([.004, .006, .012]))); G.skin(ell(e-f*.012, (.088, .045, .092*h), E), solid(lin("#1f5a30")*.6))
        if p["blink"] < .5: G.skin(ell(e+f*.046+E@np.array([-.022, 0, .032]), (.017, .010, .019), E), solid(np.array([.95]*3)))
    for g, k in ((-1, "legL"), (1, "legR")):
        fw, li, ki = p[k]; pts = leg(g*.22, fw, li, ki, (g*.20, 0, Z(.55))); L = tube(pts, [(0, .16), (.5, .15), (.75, .19), (1, .20)], [(0, .16), (.5, .15), (.78, .13), (1, .105)], front=(0, -.75, .66), nu=48)
        pile(L, 15000, lambda u, w, v: np.where(((np.abs(u) > 2.0) & (w > .52) | (w > .955))[..., None], YL, GR), root, f"fl{g}", .045, 12+g, lay=(0, -.5, -.7), q=q)
    for g, k in ((-1, "armL"), (1, "armR")):
        o, s = p[k]; pts = arm(g, (g*.27, off(1.08), Z(1.10)), o, s, .58); A = tube(pts, [(0, .115), (.6, .12), (1, .135)], [(0, .11), (1, .115)], nu=40, front=(0, -.9, .1) if abs(s) < 1.2 else (0, -.2, 1))
        pile(A, 11000, lambda u, w, v: np.where(((u*g < -.5) & (u*g > -2.6) & (w > .66))[..., None], YL, GR), root, f"fa{g}", .045, 15+g, q=q)
    if p.get("tongue", 0):
        a = H((0, -.50, -.10)); n = 24; L = p["tongue"]; B.cord([a+np.array([0, -L*i/n, .05*math.sin(i*.9)*(1-i/n)]) for i in range(n+1)], .035, lin("#e8607c")); T = ell(a+[0, -L, 0], (.085,)*3); B.knit(T, 14, 9, solid(lin("#e8607c")))
    B.build("frog_yarn", root); G.build("frog_eyes", root, material=GLOSS())

PK, PW = lin("#f3cfdc")*1.25, lin("#fdf6f2")*1.4
def pinky(p, root, q=1.):
    p = {**REST, **p}; sq = p["squash"]; wide = 1+sq*.2; Z = lambda z: .2+(z-.2)*(1-sq*.3)+p["bob"]
    pile(tube([(0, 0, Z(z)) for z in (.16, .45, .72, .9)], [(0, .30*wide), (.4, .36*wide), (1, .22)], [(0, .28), (.4, .32), (1, .2)], nu=56), 24000, solid(PK), root, "pb", .06, 31, q=q, clump=1.2, spread=.6)
    c = np.array([0, -.03, Z(1.08)]); pile(ell(c, (.36, .33, .31), None, 48, 30), 24000, solid(PK), root, "ph", .06, 32, q=q, clump=1.2, spread=.6)
    pile(ell(c+[0, -.25, -.07], (.17, .13, .12)), 7000, solid(p.get("muz", PW)), root, "pm", .035, 33, q=q)
    G, B = Bag(), Bag()
    for g in (-1, 1):
        e = p["ear"]; d = lambda t: np.array([g*(.20+.30*t+e*.42*t), .02, .24-(1-e*1.35)*.72*t**1.3+.12*math.sin(t*3.1)])
        if p.get("up"): d = lambda t: np.array([g*(.13+.10*t+(.28*e+.06)*t*t), .02+.10*t*t*max(0, e), .22+.74*t-.25*abs(e)*t*t])
        E = tube([c+d(t) for t in (0, .25, .5, .75, 1)], [(0, .085), (.6, .15), (1, .13)], .062, front=(g*.35, -1, 0), nu=40)
        pile(E, 13000, lambda u, w, v: np.where(((np.abs(u) < 1.15) & (w > .15) & (w < .95))[..., None], PW, PK), root, f"pe{g}", .045, 34+g, q=q, clump=1.)
        pile(ell((g*.19, -.20, .10+max(0, p["bob"])), (.135, .23, .105)), 8000, lambda u, w, v: np.where((np.abs(u) < 1.0)[..., None], PW, PK), root, f"pf{g}", .045, 37+g, q=q)
        pile(tube(arm(g, (g*.24, -.02, Z(.80)), *p["armL" if g < 0 else "armR"], .36), .09, .09, nu=32), 6500, lambda u, w, v: np.where((w > .75)[..., None], PW, PK), root, f"pa{g}", .045, 40+g, q=q)
        f = norm(np.array([g*.42, -1, .05])); R = basis(f); x = c+np.array([g*.155, -.325, .055]); G.skin(ell(x, (.048, .035, .055), R), solid(np.array([.01, .006, .01]))); G.skin(ell(x+f*.032+R@np.array([-.013, 0, .02]), (.012, .007, .013), R), solid(np.array([.95]*3)))
        if not p.get("nice"): B.cord([c+np.array([g*.08, -.355, .125]), c+np.array([g*.145, -.34, .145]), c+np.array([g*.21, -.305, .175])], .015, lin("#7d4a5e"))   # grumpy brows
        B.cord([c+np.array([0, -.40, -.075]), c+np.array([g*.04, -.395, -.105]), c+np.array([g*.085, -.375, -.085])], .010, lin("#7d4a5e"))
    G.skin(ell(c+np.array([0, -.40, -.035]), (.038, .025, .026)), solid(lin("#d9708f")))
    pile(ell((0, .33, Z(.32)), (.12,)*3), 5000, solid(PW), root, "pt", .05, 44, q=q)
    B.build("pk_yarn", root); G.build("pk_eyes", root, material=GLOSS())
