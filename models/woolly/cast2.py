"""More toys from the family photos: Dozey, Pan, Dino, Quackers."""
from cast import *
def dark(c, k=.55): return np.asarray(c)*k
def biped(p, root, q, C, name, body, legc, armc, ln=.07, seed=50, clump=1., dens=1., legr=1., armr=1., hipx=.20, armL_=.54, shz=1.08, shx=.30, spread=.45, rad=.0024):
    """Shaggy stuffed biped body; returns helpers for the head. body = [(z, rx, ry)...]; colours are functions(u, w, v)."""
    p = {**REST, **p}; sq = p["squash"]; wide = 1+sq*.22; ln_ = p["lean"]; Z = lambda z: .40+(z-.40)*(1-sq*.28)+p["bob"]; off = lambda z: -ln_*max(0, (z-.4)/1.2)**1.5*.6
    z0, z1 = body[0][0], body[-1][0]; rel = lambda z: (z-z0)/(z1-z0); kw = dict(q=q*dens, clump=clump, spread=spread, rad=rad)
    B = tube([(0, off(z), Z(z)) for z in np.linspace(z0, z1, 6)], [(rel(z), rx*wide) for z, rx, _ in body], [(rel(z), ry) for z, _, ry in body], nu=64); pile(B, 34000, C["body"], root, name+"b", ln, seed, **kw)
    for g, k in ((-1, "legL"), (1, "legR")):
        fw, li, ki = p[k]; L = tube(leg(g*(hipx+.02), fw, li, ki, (g*hipx, 0, Z(.55))), [(0, .17*legr), (.5, .16*legr), (.78, .19*legr), (1, .18*legr)], [(0, .17*legr), (.5, .155*legr), (.78, .145*legr), (1, .125*legr)], front=(0, -.75, .66), nu=48); pile(L, 16000, legc, root, f"{name}l{g}", ln*.9, seed+2+g, lay=(0, -.5, -.7), **kw)
    for g, k in ((-1, "armL"), (1, "armR")):
        o, s = p[k]; A = tube(arm(g, (g*shx, off(shz), Z(shz+.02)), o, s, armL_), [(0, .125*armr), (.6, .13*armr), (1, .145*armr)], [(0, .12*armr), (1, .13*armr)], nu=40, front=(0, -.9, .1) if abs(s) < 1.2 else (0, -.2, 1)); pile(A, 13000, armc, root, f"{name}a{g}", ln*.9, seed+6+g, **kw)
    hz = 1.5; nd = p["nod"]; t = nd*.6-ln_*.1; ct, st = math.cos(t), math.sin(t); R = np.array([[1, 0, 0], [0, ct, st], [0, -st, ct]]).T; O = np.array([0, off(hz)-nd*.15, Z(hz)])
    return p, Z, off, (lambda v: O+R@np.asarray(v, float)), R
def flake(u, v, n=9., seed=0.):   # scattered six-arm snowflakes in surface coordinates (u,v in stitch-ish units)
    a, b = np.asarray(u)*n, np.asarray(v)*n; i, j = np.floor(a), np.floor(b); h = np.sin(i*127.1+j*311.7+seed)*43758.5; h -= np.floor(h); x, y = a-i-.5+(h-.5)*.3, b-j-.5+(h-.5)*.2
    r, t = np.hypot(x, y), np.arctan2(y, x)+h*2; return (h > .25) & (r < .42) & ((np.abs(np.sin(3*t)) < .30) | (r < .09) | ((np.abs(r-.27) < .045) & (np.abs(np.sin(3*t)) < .6)))
CB, CW = lin("#1f63d6")*1.2, lin("#d9f1fb")*1.2
def bowtie(c, R, s, col, root, name, q, pat=True):
    f = solid(col) if not pat else (lambda u, w, v: np.where(flake(u*.35, w*1.2, 4., 3.)[..., None], CW, col))
    for g in (-1, 1): S = tube([c, c+R@np.array([g*.10, -.02, .012])*s, c+R@np.array([g*.22, .0, .0])*s], [(0, .035*s), (.55, .10*s), (1, .125*s)], [(0, .035*s), (.6, .055*s), (1, .03*s)], front=R@np.array([0, -1, 0.]), nu=40); pile(S, 6000, f, root, f"{name}{g}", .016, 80+g, q=q, spread=.6, rad=.0018)
    pile(ell(c+R@np.array([0, -.035, 0])*s, np.array((.05, .045, .055))*s, R), 1500, solid(col), root, name+"k", .014, 83, q=q, spread=.6, rad=.0018)

HB = lin("#d8a264")*1.15
def dozey(p, root, q=1.):
    br = lambda u, w, v: HB*(.92+.16*np.sin(np.asarray(v)*9.))[..., None]*np.ones(3)
    p, Z, off, H, R = biped(p, root, q, dict(body=br), "dz", [(.36, .34, .30), (.62, .45, .39), (.9, .38, .32), (1.12, .30, .25), (1.25, .24, .22)], br, br, .085, 50, clump=1.5, legr=1.12, armr=1.12, spread=.6, rad=.0027)
    k = dict(q=q, clump=1.5, spread=.6, rad=.0027)
    LG, CF, LC = Bag(), Bag(), Bag(); RG = lin("#e0242c")*1.1     # boxing gloves
    for g, kk in ((-1, "armL"), (1, "armR")):
        A_ = arm(g, (g*.30, off(1.08), Z(1.10)), *p[kk], .54); e_ = np.asarray(A_[-1]); d = norm(e_-np.asarray(A_[1])); f_ = norm(np.array([-g*.25, -1, .15])-d*(np.array([-g*.25, -1, .15])@d)); M = np.stack([np.cross(f_, d), -f_, d], 1); at = lambda x, y, z: e_+M@np.array([x, y, z])
        S = ell(at(0, 0, .075), (.205, .195, .235), M, 48, 30); LG.skin(S, solid(RG)); LG.skin(ell(at(-g*.10, -.165, .02), (.085, .080, .150), M@basis((0, -1, .35))), solid(RG*.92))
        CF.knit(tube([at(0, 0, -.20), at(0, 0, -.13), at(0, 0, -.06)], .168, .162, front=f_, nu=40, ends=(False, False)), 26, 5, solid(lin("#fff6ea")*1.15)); LC.cord([at(.05*(-1)**k, -.172, -.18+.03*k) for k in range(5)], .012, RG*.8, smooth=False)
    LG.build("dz_glove", root, material=mat("leather", .34, .15, .10, 50, .5, .35)); CF.build("dz_cuff", root, fuzz=2500, flen=.03); LC.build("dz_lace", root)
    pile(ell(H((0, 0, .04)), (.47, .42, .40), R, 56, 34), 36000, br, root, "dzh", .085, 60, lay=(0, -.2, -.9), **k)
    pile(ell(H((0, -.38, -.07)), (.235, .23, .20), R), 13000, br, root, "dzm", .06, 61, lay=(0, .3, -.8), **k)
    G, B = Bag(), Bag(); pile(ell(H((0, -.605, -.02)), (.105, .062, .092), R), 6000, solid(lin("#121217")), root, "dzn", .010, 62, q=q, spread=.7, rad=.0018)
    for g in (-1, 1):
        e = ell(H((g*.43, .02, .30)), (.15, .085, .16), R@basis(norm(np.array([g*.45, -1, .1])))); pile(e, 8000, br, root, f"dze{g}", .06, 63+g, lay=(0, 0, .5), **k)
        c = H((g*.185, -.470, .150)); f = R@norm(np.array([g*.3, -1, .1])); E = basis(f); h = .064*(1-.85*p["blink"]); G.skin(ell(c, (.058, .042, h), E), solid(np.array([.012, .007, .005])))
        if p["blink"] < .5: G.skin(ell(c+f*.038+E@np.array([-.014, 0, .020]), (.016, .009, .017), E), solid(np.array([.95]*3)))
        pile(ell(c+E@np.array([0, .005, .072]), (.078, .035, .022), E), 1500, br, root, f"dzl{g}", .022, 66+g, q=q)       # sleepy lids
    B.cord([H((-.10, -.555, -.185)), H((0, -.575, -.155)), H((.10, -.555, -.185))], .012, lin("#2a1710"))
    # nightcap: striped stuffed brim on the crown, fleece cone flopping back, pom-pom
    n = norm(np.array([.10, .52, .85])); X = norm(np.cross(np.array([0, -1, 0.]), n)); Y = np.cross(n, X); c0 = np.array([.02, .10, .335]); a = np.linspace(0, 2*np.pi, 33); ring = [H(c0+X*math.cos(t)*.335+Y*math.sin(t)*.30) for t in a]
    pile(tube(ring, .088, .088, front=R@n, nu=32, nv=140, ends=(False, False)), 26000, lambda u, w, v: np.where((np.sin(np.asarray(v)*2*np.pi*17) > 0)[..., None], CB, CW), root, "dzr", .016, 70, q=q, spread=.6, rad=.0018)
    sw = p["tail"]*.5+p["ear"]*.25; pts = [H(c0+n*z+np.array([0, y, 0])) for z, y in ((-.02, 0), (.15, .03))]+[H((.03+sw*.1, .42, .50)), H((.05+sw*.25, .60, .22)), H((.06+sw*.4, .60+abs(sw)*.1, -.12))]
    pile(tube(pts, [(0, .30), (.22, .27), (.5, .19), (.8, .09), (1, .05)], [(0, .27), (.22, .22), (.5, .13), (.8, .07), (1, .05)], front=R@np.array([0, -1, 0.]), nu=64, ends=(False, True)), 26000, lambda u, w, v: np.where(flake(np.asarray(u)/6.283+.5, np.asarray(w)*.9, 6.)[..., None], CW, CB), root, "dzc", .020, 71, q=q, spread=.7, rad=.0019)
    pile(ell(pts[-1]+np.array([0, .01, -.07]), (.115,)*3), 7000, solid(PW), root, "dzp", .05, 72, q=q, spread=.9, clump=1.4)
    bowtie(np.array([0, off(1.17)-.30, Z(1.15)]), np.eye(3), 1.25, CB, root, "dzt", q)
    pile(ell((0, .36, Z(.55)), (.11, .10, .11)), 4000, br, root, "dzs", .07, 73, **k); B.build("dz_yarn", root); G.build("dz_eyes", root, material=GLOSS())

BL, WH = lin("#1b1b20"), lin("#f7f3ea")*1.25
def pan(p, root, q=1.):
    bd = lambda u, w, v: np.where((np.asarray(w) > .60)[..., None], BL, WH); bk = solid(BL)
    p, Z, off, H, R = biped(p, root, q, dict(body=bd), "pn", [(.36, .33, .30), (.62, .44, .39), (.9, .37, .32), (1.12, .29, .25), (1.25, .24, .22)], bk, bk, .06, 90, clump=1.1, spread=.5)
    k = dict(q=q, clump=1.1, spread=.5); wh = solid(WH)
    def hc(u, w, v): return np.broadcast_to(WH, np.shape(u)+(3,))
    pile(ell(H((0, 0, .06)), (.48, .43, .41), R, 56, 34), 36000, hc, root, "pnh", .062, 100, lay=(0, -.1, -.9), **k)
    G, B = Bag(), Bag(); pile(ell(H((0, -.36, -.09)), (.20, .22, .165), R), 9000, solid(lin("#efe6dc")*1.2), root, "pnm", .010, 101, q=q, spread=.6, rad=.0018)
    pile(ell(H((0, -.565, -.035)), (.088, .058, .068), R), 5000, solid(BL), root, "pnn", .008, 102, q=q, spread=.7, rad=.0016)
    mz = lambda x, z: H((x, -.36-.22*math.sqrt(max(0, 1-(x/.20)**2-((z+.09)/.165)**2))-.014, z))
    B.cord([mz(x, -.182+.062*(abs(x)/.125)**2) for x in np.linspace(-.125, .125, 9)], .0125, BL); B.cord([mz(0, -.10), mz(0, -.14), mz(0, -.18)], .010, BL)      # happy stitched smile
    for g in (-1, 1): pile(ell(mz(g*.148, -.095), (.030, .012, .022), R), 700, solid(lin("#ff9db4")), root, f"pnk{g}", .008, 110+g, q=q)
    for g in (-1, 1):
        f0 = norm(np.array([g*.50, -1, .05])); f = R@f0; E = basis(f); E = E@np.array([[math.cos(g*.45), 0, math.sin(g*.45)], [0, 1, 0], [-math.sin(g*.45), 0, math.cos(g*.45)]])
        c = H((g*.225, -.335, .075)); pile(ell(c, (.115, .075, .165), E), 9000, bk, root, f"pnp{g}", .030, 103+g, q=q, spread=.6)
        e = c+f*.070+R@np.array([-g*.02, 0, .015]); h = 1-.88*p["blink"]; G.skin(ell(e-f*.006, (.064, .038, .068*h), E), solid(lin("#b9651d"))); G.skin(ell(e+f*.006, (.054, .038, .058*h), E), solid(np.array([.006]*3)))
        if p["blink"] < .5: G.skin(ell(e+f*.040+R@np.array([-.014, 0, .020]), (.015, .008, .016), E), solid(np.array([.95]*3)))
        pile(ell(H((g*.42, .06, .35)), (.125, .085, .135), R@basis(norm(np.array([g*.5, -1, .1])))), 8000, bk, root, f"pne{g}", .06, 106+g, lay=(0, 0, .5), **k)
    pile(ell((0, .37, Z(.52)), (.10, .11, .10)), 4000, wh, root, "pnt", .07, 109, **k); B.build("pn_yarn", root); G.build("pn_eyes", root, material=GLOSS())

DG, DC, DM = lin("#94c09c")*1.1, lin("#f2efdf")*1.2, lin("#c9ece0")*1.1
def cord_pile(S, n, color, root, name, wales, seed, q, flat=None):   # corduroy: plush ridges with deep grooves between
    ph = lambda v: np.cos(np.asarray(v)*2*np.pi*wales); d = np.cos(np.linspace(0, 1, S.nv)*2*np.pi*wales); k_ = np.ones((S.nv, S.nu)) if flat is None else 1.-flat(((np.arange(S.nu)/S.nu+.5) % 1*2*np.pi-np.pi)[None]*np.ones((S.nv, 1)), S.w[:, None]*np.ones(S.nu)); S.P = S.P+S.N*(d[:, None]*.011*k_)[..., None]
    f = lambda u, w, v: np.array(color(u, w, v), float)*(np.where(flat(u, w), .95, .62+.48*np.clip(ph(v)*.8+.5, 0, 1)) if flat else .62+.48*np.clip(ph(v)*.8+.5, 0, 1))[..., None]; pile(S, n, f, root, name, .017, seed, q=q, spread=.35, rad=.0021, stand=1.)
def dino(p, root, q=1.):
    p = {**REST, **p}; sq = p["squash"]; wide = 1+sq*.22; L_ = p["lean"]; Z = lambda z: .40+(z-.40)*(1-sq*.28)+p["bob"]; off = lambda z: -L_*max(0, (z-.4)/1.2)**1.5*.6; g_ = solid(DG)
    bd = tube([(0, off(z), Z(z)) for z in (.34, .6, .85, 1.08, 1.3)], [(0, .33*wide), (.35, .42*wide), (.7, .32*wide), (1, .25)], [(0, .30), (.35, .37), (.7, .29), (1, .24)], nu=64, nv=160)
    cord_pile(bd, 34000, lambda u, w, v: np.where(((np.abs(u) < .85) & (np.asarray(w) < .86) & (np.asarray(w) > .05))[..., None], DC, DG), root, "db", 15, 120, q, flat=lambda u, w: ((np.abs(u) < .85) & (np.asarray(w) < .86) & (np.asarray(w) > .05)).astype(float))
    nd = p["nod"]; t = nd*.6-L_*.1; ct, st = math.cos(t), math.sin(t); R = np.array([[1, 0, 0], [0, ct, st], [0, -st, ct]]).T; O = np.array([0, off(1.5)-nd*.15, Z(1.52)]); H = lambda v: O+R@np.asarray(v, float)
    hd = tube([H(v) for v in ((0, .10, -.20), (0, .06, .06), (0, -.06, .25), (0, -.26, .12), (0, -.50, -.03), (0, -.66, -.07))], [(0, .27), (.25, .35), (.45, .36), (.65, .27), (.85, .235), (1, .20)], [(0, .27), (.25, .33), (.45, .30), (.65, .24), (.85, .185), (1, .16)], front=R@np.array([0, -.5, -.86]), nu=64, nv=170); cord_pile(hd, 36000, g_, root, "dh", 17, 121, q)
    for g, k in ((-1, "legL"), (1, "legR")):
        fw, li, ki = p[k]; L = tube(leg(g*.23, fw, li, ki, (g*.21, 0, Z(.55))), [(0, .17), (.5, .155), (.78, .18), (1, .175)], [(0, .17), (.5, .15), (.78, .14), (1, .12)], front=(0, -.75, .66), nu=48, nv=120); cord_pile(L, 15000, lambda u, w, v: np.where((np.asarray(w) > .93)[..., None], DC, DG), root, f"dl{g}", 8, 123+g, q)
    for g, k in ((-1, "armL"), (1, "armR")):
        o, s = p[k]; A = tube(arm(g, (g*.28, off(1.08), Z(1.10)), o, s, .54), [(0, .11), (.6, .115), (1, .125)], [(0, .105), (1, .11)], nu=40, nv=120, front=(0, -.9, .1) if abs(s) < 1.2 else (0, -.2, 1)); cord_pile(A, 11000, g_, root, f"da{g}", 9, 126+g, q)
    w = p["tail"]; tp = [np.array(v) for v in ((0, .20, Z(.62)), (w*.08, .46, Z(.46)), (w*.25, .74, Z(.42)), (w*.5, 1.0, Z(.52)))]; TL = tube(tp, [(0, .25), (.4, .17), (1, .06)], [(0, .25), (.4, .16), (1, .06)], nu=40, nv=120); cord_pile(TL, 12000, g_, root, "dt", 10, 129, q)
    F, B, G = Bag(), Bag(), Bag()   # felt spikes down the head, back and tail
    def spikes(S, v0, v1, n, r0, m):   # one continuous felt strip with sawtooth edge, like the toy
        k = 81; vs = np.linspace(v0, v1, k); P, N = S.at(np.full(k, .5), vs); T = norm(np.gradient(P, axis=0)); X = np.cross(T, N); t = np.linspace(0, n, k); saw = np.where(t % 1 < .72, (t % 1)/.72, (1-t % 1)/.28); h = r0*np.linspace(m[0], m[1], k)*(.18+.95*saw); th = .020
        prof = [(-1., -.10), (-1., .45), (-.8, .92), (0, 1.0), (.8, .92), (1., .45), (1., -.10)]; F.skin(Surf(np.stack([P+X*(x*th)+N*(y*h)[:, None] for x, y in prof]).transpose(1, 0, 2), False), solid(DM)); 
    spikes(hd, .50, .04, 3, .15, (1., 1.)); spikes(bd, .97, .30, 4, .15, (1.05, 1.)); spikes(TL, .34, .97, 3, .13, (1., .9))
    for g in (-1, 1):
        c, N = hd.at(np.array((np.pi+g*.62)/(2*np.pi)), np.array(.56)); E = basis(N); h = 1-.88*p["blink"]; G.skin(ell(c+N*.02, (.050, .032, .058*h), E), solid(np.array([.008]*3)))
        if p["blink"] < .5: G.skin(ell(c+N*.045+E@np.array([-.012, 0, .02]), (.013, .008, .014), E), solid(np.array([.95]*3)))
        c, N = hd.at(np.array((np.pi+g*.45)/(2*np.pi)), np.array(.90)); B.cord([c+N*.022+R@np.array([-.025, 0, -.012]), c+N*.032, c+N*.022+R@np.array([.025, 0, .018])], .016, lin("#17342a"))
    F.build("d_felt", root, material=FELT()); B.build("d_yarn", root); G.build("d_eyes", root, material=GLOSS())

YB, OG = lin("#ffe69c")*1.32, lin("#f47a1c")
def quackers(p, root, q=1.):
    y = lambda u, w, v: YB*(.95+.10*np.sin(np.asarray(v)*7.))[..., None]*np.ones(3)
    p = {**REST, **p}; sq = p["squash"]; wide = 1+sq*.22; Z = lambda z: .22+(z-.22)*(1-sq*.28)+p["bob"]; ln = p["lean"]; k = dict(q=q, clump=1.3, spread=.6, rad=.0027); off = lambda z: -ln*max(0, (z-.4)/1.2)**1.5*.5
    pile(tube([(0, off(z), Z(z)) for z in (.24, .55, .85, 1.1, 1.3)], [(0, .40*wide), (.35, .56*wide), (.7, .42*wide), (1, .28)], [(0, .38), (.35, .50), (.7, .37), (1, .26)], nu=72), 48000, y, root, "qb", .085, 140, **k)
    nd = p["nod"]; t = nd*.6-ln*.1; ct, st = math.cos(t), math.sin(t); R = np.array([[1, 0, 0], [0, ct, st], [0, -st, ct]]).T; O = np.array([0, off(1.55)-nd*.12, Z(1.55)]); H = lambda v: O+R@np.asarray(v, float)
    pile(ell(H((0, 0, .04)), (.43, .40, .40), R, 56, 34), 34000, y, root, "qh", .08, 141, **k); F, B, G = Bag(), Bag(), Bag(); op = p.get("quack", 0.)
    for s_, dz, rx, ry, rz, tl in ((1, -.035, .20, .235, .055, .10), (-1, -.095, .165, .19, .045, -.12-op*.55)):
        c, s = math.cos(tl), math.sin(tl); M = R@np.array([[1, 0, 0], [0, c, s], [0, -s, c]]).T; pile(ell(H((0, -.40, dz-.03*op*(s_ < 0))), (rx, ry, rz), M), 9000, solid(OG*1.15), root, f"qk{s_}", .012, 142+s_, q=q, spread=.6, rad=.0018)
    for g in (-1, 1):
        f = R@norm(np.array([g*.42, -1, .1])); E = basis(f); c = H((g*.185, -.420, .13)); h = 1-.88*p["blink"]; G.skin(ell(c-f*.004, (.074, .044, .084*h), E), solid(lin("#1f6f86"))); G.skin(ell(c+f*.008, (.052, .04, .060*h), E), solid(np.array([.006]*3)))
        if p["blink"] < .5: G.skin(ell(c+f*.042+E@np.array([-.014, 0, .022]), (.016, .009, .017), E), solid(np.array([.95]*3)))
        B.cord([H((g*.07, -.465, .205)), H((g*.16, -.455, .245)), H((g*.245, -.42, .29))], .021, lin("#8a4a12"))      # grumpy boss brows
        o, s = p["armL" if g < 0 else "armR"]; A = tube(arm(g, (g*.38, off(1.0)+.02, Z(1.02)), o+.25, s, .58), [(0, .10), (.45, .19), (1, .13)], [(0, .09), (.5, .10), (1, .06)], nu=44, front=(g*.8, -.6, 0)); pile(A, 14000, y, root, f"qw{g}", .075, 145+g, **k)
        fw, li, ki = p["legL" if g < 0 else "legR"]; ft = np.array([g*.27, -.10-fw, .075+li]); pile(tube([(g*.24, 0, Z(.42)), (g*.26, -fw*.5, .24+li*.6), ft+[0, .02, .05]], .12, .12, nu=32), 5000, y, root, f"ql{g}", .06, 148+g, **k)
        ck, sk = math.cos(ki*.7), math.sin(ki*.7)
        for j, a_ in enumerate((-.42, 0, .42)): d = np.array([math.sin(a_), -math.cos(a_)*ck, math.cos(a_)*sk]); pile(tube([ft+[0, .06, 0], ft+d*.17, ft+d*(.34 if j == 1 else .30)], [(0, .085), (.6, .095), (1, .085)], [(0, .06), (1, .062)], front=(0, 0, 1), nu=32), 5000, solid(OG*1.15), root, f"qf{g}{j}", .012, 151+j, q=q, spread=.6, rad=.0018)
    g = np.random.default_rng(9); hairs("qtuft", np.repeat(H((0, .02, .42))[None], 260, 0)+g.normal(0, .03, (260, 3)), (R@(np.array([0, .15, 1.])[:, None]+g.normal(0, .35, (3, 260)))).T, g.uniform(.10, .26, 260), np.repeat((YB*1.05)[None], 260, 0), .0035, root, curl=.6)
    B.build("q_yarn", root); G.build("q_eyes", root, material=GLOSS())

EB, EL = lin("#7f9fd2")*1.15, lin("#cfdcf2")*1.2
def ellie(p, root, q=1.):
    bd = lambda u, w, v: np.where(((np.abs(u)/1.0)**2+((np.asarray(w)-.42)/.36)**2 < 1)[..., None], EL, EB); b_ = solid(EB)
    lg = lambda u, w, v: np.where((np.asarray(w) > .965)[..., None], EL, EB)
    p, Z, off, H, R = biped(p, root, q, dict(body=bd), "el", [(.36, .33, .30), (.62, .44, .38), (.9, .36, .30), (1.12, .27, .23), (1.25, .23, .20)], lg, b_, .048, 170, clump=.5, spread=.35, rad=.0022)
    k = dict(q=q, spread=.35, rad=.0022); hd = ell(H((0, 0, .06)), (.44, .41, .42), R, 56, 34); pile(hd, 36000, b_, root, "elh", .050, 180, lay=(0, -.3, -.8), **k)
    G, B = Bag(), Bag(); tr = p.get("trunk", 0.); dn = np.array([(0, -.34, -.04), (0, -.54, -.14), (0, -.62, -.34), (0, -.66, -.50), (0, -.78, -.55)]); up = np.array([(0, -.34, -.02), (0, -.56, -.02), (0, -.76, .03), (0, -.94, .09), (0, -1.10, .15)]); sw = np.array([(p["tail"]*.10*i/4, 0, 0) for i in range(5)])
    T = tube([H(v) for v in dn*(1-tr)+up*tr+sw], [(0, .165), (.4, .115), (.85, .085), (1, .098)], [(0, .165), (.4, .115), (.85, .085), (1, .098)], front=R@np.array([0, -.6, .8]), nu=40, nv=130)
    T.P = T.P+T.N*(np.cos(np.linspace(0, 1, T.nv)*2*np.pi*11)*.006)[:, None, None]; pile(T, 14000, lambda u, w, v: np.where((np.asarray(w) > .955)[..., None], lin("#e9a9b8")*1.1, EB*(.86+.16*np.cos(np.asarray(v)*2*np.pi*11))[..., None]), root, "elt", .028, 181, **k)
    for g in (-1, 1):
        fl = p["ear"]; f0 = norm(np.array([g*(.10-fl*.35), -1, .05])); E = R@basis(f0); c = H((g*(.60+.03*fl), .04+.12*max(0, fl), .08)); S = ell(c, (.33, .060, .40), E, 48, 30); S.P = S.P+(E@np.array([0, -1., 0]))*(((S.P-c)@E[:, 0])**2*.55)[..., None]
        pile(S, 17000, lambda u, w, v: np.where(((np.abs(u) < 1.35) & (np.asarray(v) > .10) & (np.asarray(v) < .90))[..., None], EL, EB), root, f"ele{g}", .040, 182+g, lay=(0, 0, -.6), **k)
        f = R@norm(np.array([g*.45, -1, .12])); Q = basis(f); c = H((g*.20, -.365, .17)); h = 1-.88*p["blink"]; G.skin(ell(c, (.062, .042, .076*h), Q), solid(np.array([.006, .006, .012])))
        if p["blink"] < .5: G.skin(ell(c+f*.038+Q@np.array([-.016, 0, .026]), (.018, .009, .021), Q), solid(np.array([.95]*3)))
        for a_ in (.35, .8): B.cord([c+f*.02+Q@np.array([g*.045, 0, .055]), c+f*.03+Q@np.array([g*(.07+.03*a_), 0, .055+.07*a_])], .008, lin("#26304a"))
        pile(ell(H((g*.30, -.34, -.03)), (.055, .02, .04), R@basis(norm(np.array([g*.8, -1, 0])))), 1500, solid(lin("#f2b3c4")*1.15), root, f"elc{g}", .015, 185+g, **k)
    pl = np.array([(0, .28, Z(.62)), (.05+p["tail"]*.1, .42, Z(.60)), (.10+p["tail"]*.25, .50, Z(.48))]); B.cord(pl, .028, EB*.8); pile(ell(pl[-1], (.05, .05, .07)), 2000, solid(EB*.6), root, "elz", .06, 188, **k)
    B.build("el_yarn", root); G.build("el_eyes", root, material=GLOSS())

TB, TT = lin("#8a5128")*1.15, lin("#e2b878")*1.15
def teddy(p, root, q=1.):
    bd = lambda u, w, v: np.where(((np.abs(u)/1.0)**2+((np.asarray(w)-.45)/.38)**2 < 1)[..., None], TT, TB); b_ = solid(TB); pw = lambda u, w, v: np.where((np.asarray(w) > .93)[..., None], TT, TB)
    p, Z, off, H, R = biped(p, root, q, dict(body=bd), "td", [(.30, .42, .38), (.58, .60, .52), (.88, .52, .44), (1.14, .36, .30), (1.28, .28, .25)], pw, pw, .062, 200, clump=1.1, legr=1.35, armr=1.40, hipx=.27, armL_=.60, shx=.40, shz=1.06, spread=.5, dens=1.25, rad=.0026)
    k = dict(q=q, clump=1.1, spread=.5, rad=.0026); pile(ell(H((0, 0, .08)), (.52, .44, .45), R, 56, 34), 44000, b_, root, "tdh", .065, 210, lay=(0, -.2, -.9), **k); pile(ell(H((0, -.37, -.07)), (.25, .20, .19), R), 13000, solid(TT), root, "tdm", .035, 211, **k)
    G, B = Bag(), Bag(); pile(ell(H((0, -.565, .015)), (.095, .055, .070), R), 5000, solid(BL), root, "tdn", .008, 212, q=q, spread=.7, rad=.0016); K1 = BL*1.2
    B.cord([H((0, -.575, -.04)), H((0, -.570, -.12))], .013, K1); B.cord([H((-.13, -.52, -.185)), H((-.06, -.55, -.140)), H((0, -.565, -.125)), H((.06, -.55, -.140)), H((.13, -.52, -.185))], .014, K1)
    for g in (-1, 1):
        pile(ell(H((g*.44, .02, .42)), (.18, .10, .18), R@basis(norm(np.array([g*.4, -1, .1])))), 10000, lambda u, w, v: np.where(((np.abs(u) < 1.) & (np.asarray(v) > .2) & (np.asarray(v) < .8))[..., None], TT, TB), root, f"tde{g}", .045, 213+g, lay=(0, 0, .5), **k)
        f = R@norm(np.array([g*.36, -1, .12])); E = basis(f); c = H((g*.20, -.415, .17)); r = .080; h = 1-.80*p["blink"]      # sewn-on button eyes
        a = np.linspace(0, 2*np.pi, 36, endpoint=False); pr = [(0, .10), (.6, .10), (.72, .26), (.92, .28), (1., .1), (.98, -.2)]; P = np.stack([np.stack([x*r*np.sin(a), np.full(36, -y*r), x*r*h*np.cos(a)], -1) for x, y in pr])@E.T+c+f*.025; G.skin(Surf(P[::-1].copy(), True), solid(np.array([.012, .010, .014])))
        for s_ in (-1, 1): B.cord([c+f*.036+E@np.array([s_*.026, 0, -.026*h]), c+f*.044, c+f*.036+E@np.array([-s_*.026, 0, .026*h])], .008, lin("#f0e2c4"))
        B.cord([H((g*.07, -.480, .255)), H((g*.17, -.475, .300)), H((g*.27, -.435, .355))], .023, lin("#3a1f10"))
    P0 = np.array([.24, off(.9)-.485, Z(.72)])
    for i in range(4): B.cord([P0+np.array([-.055, -.012, i*.05-.07]), P0+np.array([.0, -.03, i*.05-.06]), P0+np.array([.055, -.002, i*.05-.05])], .011, K1)     # patched tummy
    B.build("td_yarn", root); G.build("td_eyes", root, material=GLOSS())

import cast as _c
def tangle(p, root, q=1.):
    sv = _c.OR, _c.BK; _c.OR, _c.BK = lin("#f3b23c"), lin("#4a2616")
    try: S = _c.tigey(p, root, q)
    finally: _c.OR, _c.BK = sv
    P, N = S.at(np.array(.05), np.array(S.v_of(.905))); R = basis(norm(np.array([.12, -1, .45]))); bowtie(P+N*.09, R, 1.25, lin("#f27aa8")*1.1, root, "tgb", q, pat=False)
def _bun(p, root, q, pk, pw, nice):
    p = {**p, "up": 1, "muz": lin("#fffaf4")*1.35}
    sv = _c.PK, _c.PW; _c.PK, _c.PW = pk, pw
    try: _c.pinky({**p, "nice": nice}, root, q)
    finally: _c.PK, _c.PW = sv
def bunny(p, root, q=1.): _bun(p, root, q, lin("#f3efe8")*1.25, lin("#f6b9c6")*1.1, False)
def jessica(p, root, q=1.):
    _bun(p, root, q, lin("#fffaf4")*1.35, lin("#f8c3d0")*1.15, True); z = .2+(1.42-.2)*(1-p.get("squash", 0)*.3)+p.get("bob", 0); bowtie(np.array([.10, -.20, z-.04]), basis(norm(np.array([.1, -1, .4]))), .95, lin("#f0609a")*1.1, root, "jsb", q, pat=False)
