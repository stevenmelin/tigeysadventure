"""The kids' board game drawings as plush toys: board.py cast | icons | park   -> /tmp/bd_*.png"""
import sys, os, math; sys.path.insert(0, ".")
from fluff import *
B = lambda c, r, col, ln=.06, n=None: level.K.knit(ell(c, r if hasattr(r, "__len__") else (r,)*3), 24, None, solid(lin(col)*1.1), n=n or int(5000+22000*float(np.max(r))**2), ln=ln)
T = lambda pts, r, col, ln=.05, r2=None: level.K.knit(tube(pts, [(0, r), (1, r2 or r)], [(0, r), (1, r2 or r)]), 16, None, solid(lin(col)*1.1), n=6000, ln=ln)
def F(o, col, c, th=.06, st="#fff6e6", face=(0, -1, 0), sub=8): o = np.array(o, float); n = len(o); o = o if n > 24 else np.vstack([np.linspace(o[k], o[(k+1) % n], sub, endpoint=False) for k in range(n)]); m = o.mean(0); M = basis(face); level.felt("f", o-m, th, M, lin(col), np.asarray(c, float)+np.array([m[0], 0, 0])@M.T+np.array([0, 0, m[1]]), lin(st) if st else None)
def eyes(xs, z, y, r=.12, iris="#e8432e", white="#fff6ea"):   # big felt eyes with a shiny pupil
    for x in xs: B((x, y, z), (r*1.25, r*.5, r*1.4), white, .02, 3000); level.G.skin(ell((x, y-r*.45, z), (r*.80, r*.35, r*.95)), solid(lin(iris))); level.G.skin(ell((x, y-r*.78, z), (r*.36, r*.16, r*.42)), solid(np.array([.01, .008, .012]))); level.G.skin(ell((x-r*.25, y-r*.92, z+r*.3), (r*.14, r*.08, r*.14)), solid(np.array([.95]*3)))
def smile(x, z, y, w=.12, col="#3a1a20"): b = Bag(); b.cord([(x-w, y, z+w*.35), (x, y-.03, z-w*.2), (x+w, y, z+w*.35)], .020, lin(col)); b.build("m", material=FELT())
TL, RD = "#1fa08c", "#d62f4a"
def batty():    # drawing 1: big red ears edged in teal, teal crest, red eyes, red wing-arms and red bell boots
    B((0, 0, .72), (.27, .23, .34), "#178a6a", .07); B((0, -.02, 1.27), (.37, .31, .35), TL, .08)
    T([(0, 0, 1.55), (0, -.02, 1.78), (.02, -.03, 1.98)], .13, TL, .10, .05)
    for s in (-1, 1):
        o = [(0, 0), (s*.30, .30), (s*.78, .34), (s*.55, .06), (s*.20, -.14)]; F(o, TL, (s*.20, .06, 1.52), .09, None); F(np.array(o)*.78+np.array([s*.05, .015]), RD, (s*.20, -.05, 1.52), .05, "#ffb3be")
        F([(0, 0), (s*.30, .36), (s*.46, .40), (s*.36, .10), (s*.10, -.16)], RD, (s*.22, -.08, .84), .07, "#ffb3be"); T([(s*.13, 0, .46), (s*.18, 0, .25), (s*.24, -.03, .08)], .11, RD, .05, .20); B((s*.25, -.10, .07), (.21, .25, .08), RD, .05)
    eyes((-.14, .14), 1.34, -.30, .11); level.G.skin(ell((0, -.325, 1.10), (.12, .04, .085)), solid(lin("#7a1420"))); B((0, -.355, 1.065), (.07, .02, .04), "#ff8aa0", .01, 700)
def ghosty():   # drawing 3, top: light blue ghost with red ring eyes, spindly legs, holding a balloon
    level.K.knit(tube([(0, 0, .42), (0, 0, .75), (0, 0, 1.15), (0, 0, 1.55)], [(0, .30), (.5, .33), (.85, .36), (1, .20)], [(0, .24), (.5, .28), (.85, .30), (1, .18)]), 30, None, solid(lin("#9fdcff")*1.1), n=26000, ln=.09)
    for x, d in ((-.22, -.16), (-.07, -.03), (.08, .05), (.22, .18)): T([(x, 0, .50), (x+d*.5, 0, .25), (x+d, -.02, .04)], .075, "#7cc8f7", .05, .05)
    eyes((-.17, .17), 1.28, -.30, .15, "#d62f2f", "#c8322e"); smile(0, 1.0, -.31, .10)
    T([(-.30, 0, .95), (-.48, -.02, .75), (-.55, -.02, .55)], .06, "#7cc8f7"); T([(.30, 0, .95), (.46, -.04, .92), (.56, -.04, 1.0)], .06, "#7cc8f7"); level.K.cord([(.57, -.04, 1.0), (.62, -.04, 1.2), (.60, -.04, 1.38)], .012, lin("#ffffff")); B((.60, -.04, 1.56), (.18, .17, .20), "#4a9fe8", .03)
def hatty():    # drawing 3, right: yellow fellow, flat brown hat, red eyes, green fan and green legs
    B((0, 0, .85), (.40, .31, .46), "#ffd21f", .08); B((0, 0, 1.36), (.40, .36, .05), "#7a4a26", .03); B((0, 0, 1.46), (.24, .22, .13), "#7a4a26", .03); level.K.cord([(.24*math.sin(t), -.22*math.cos(t), 1.40) for t in np.linspace(0, 6.28, 40)], .025, lin("#e8432e"))
    eyes((-.17, .17), 1.12, -.27, .13); smile(0, .86, -.32, .13)
    for s in (-1, 1): T([(s*.17, 0, .45), (s*.20, 0, .24), (s*.22, -.02, .08)], .09, "#3fa24a"); B((s*.23, -.09, .06), (.16, .20, .07), "#3fa24a", .04)
    T([(.36, 0, .95), (.52, 0, .85), (.62, -.02, .92)], .07, "#ffd21f"); T([(-.36, 0, .95), (-.50, -.02, .90), (-.58, -.04, .95)], .07, "#ffd21f"); F([(0, 0), (-.30, .32), (-.40, 0), (-.30, -.30)], "#2f9a58", (-.56, -.08, .96), .05)
def snapper():  # drawing 3, right corner: green, yellow belly, red-and-blue eyes, brown arms
    B((0, 0, .72), (.36, .30, .46), "#2f9a4a", .08); B((0, -.13, .66), (.24, .20, .34), "#ffdc3a", .05); B((0, -.02, 1.28), (.38, .30, .24), "#2f9a4a", .08); B((0, -.22, 1.17), (.27, .18, .11), "#46b45c", .05)
    for k in range(3): B((0, .02, 1.50+.02*(k == 1)), (.10, .06, .10), "#7fd35a", .04, 1200) if k == 1 else B(((k-1)*.17, .02, 1.48), (.08, .06, .08), "#7fd35a", .04, 1200)
    eyes((-.17, .17), 1.36, -.25, .12, "#d62f2f", "#6fb8f2")
    for x in (-.14, 0, .14): F([(-.035, 0), (.035, 0), (0, -.07)], "#ffffff", (x, -.39, 1.10), .015, None, sub=4)
    for s in (-1, 1): T([(s*.30, 0, .95), (s*.50, -.03, .85), (s*.58, -.05, 1.02)], .07, "#8a5a34"); B((s*.19, -.08, .10), (.17, .22, .10), "#2f9a4a", .05)
def fizz():     # drawing 3, bottom left: wild orange hair, purple glasses, purple shirt with a V, blue legs, purple boots
    g = G_(3); B((0, 0, 1.18), (.27, .24, .26), "#ffd75a", .04)
    for k in range(15): a = -1.35+k*.193; L_ = .30+.10*(k % 3); T([(math.sin(a)*.20, 0, 1.30+math.cos(a)*.12), (math.sin(a)*(.24+L_*.5), -.03*(k % 2), 1.32+math.cos(a)*(.16+L_*.5)), (math.sin(a+.25)*(.24+L_), 0, 1.32+math.cos(a+.25)*(.12+L_))], .055, ("#ff8a1f", "#ff6f1a", "#ffa63a")[k % 3], .05, .025)
    for s in (-1, 1): B((s*.15, -.22, 1.20), (.145, .06, .12), "#6a2fa8", .025, 3000); level.G.skin(ell((s*.15, -.275, 1.20), (.095, .03, .080)), solid(lin("#3a1866"))); level.G.skin(ell((s*.15-.03, -.302, 1.23), (.022, .01, .022)), solid(np.array([.95]*3)))
    smile(0, 1.03, -.24, .08); level.K.knit(tube([(0, 0, .52), (0, 0, .75), (0, 0, .96)], [(0, .20), (1, .27)], [(0, .17), (1, .20)]), 24, None, solid(lin("#7a3fd0")*1.1), n=11000, ln=.05); F([(-.14, .10), (0, -.12), (.14, .10), (.10, .13), (0, -.02), (-.10, .13)], "#ffffff", (0, -.23, .82), .025, None)
    for s in (-1, 1): T([(s*.25, 0, .90), (s*.44, -.03, .72), (s*.24, -.18, .60)], .065, "#2b2630"); T([(s*.11, 0, .52), (s*.17, 0, .32), (s*.22, 0, .16)], .065, "#58b8f0"); B((s*.25, -.08, .09), (.13, .19, .10), "#6a2fa8", .04)
def shaggy():   # drawing 3, top left: brown, little orange crown, shaggy black sleeves, enormous feet
    B((0, 0, .72), (.33, .28, .36), "#7a4422", .12); B((0, -.02, 1.24), (.27, .25, .26), "#8a4a26", .10)
    for k in range(5): a = (k-2)*.42; F([(-.06, 0), (.06, 0), (0, .24)], "#ffb32a", (math.sin(a)*.20, -.05, 1.44+.05*math.cos(a)), .03, None)
    eyes((-.11, .11), 1.28, -.24, .085, "#3a2a20"); smile(0, 1.10, -.25, .08)
    for s in (-1, 1):
        T([(s*.28, 0, .92), (s*.48, -.02, .80), (s*.58, -.05, .58)], .09, "#2b2422", .14); T([(s*.16, 0, .44), (s*.20, 0, .26), (s*.24, 0, .12)], .10, "#7a4422", .07); B((s*.28, -.12, .10), (.24, .30, .11), "#5f3418", .07)
def robo():     # drawing 3, bottom right: black robot with a blue glow
    bx = lambda c, r, col: level.K.knit(Surf(np.stack([np.stack([np.sign(np.sin(a_))*np.abs(np.sin(a_))**.35*r[0]*k, -np.sign(np.cos(a_))*np.abs(np.cos(a_))**.35*r[1]*k, np.full(72, z*r[2])], -1) for k, z in ((.02, -1), (.80, -1), (.97, -.86), (1, 0), (.97, .86), (.80, 1), (.02, 1))])+np.array(c), True), 40, None, solid(lin(col)*1.1), n=16000, ln=.035)
    a_ = np.linspace(-np.pi, np.pi, 72, endpoint=False); bx((0, .08, 1.24), (.46, .24, .38), "#58c0f7"); bx((0, -.03, 1.24), (.37, .28, .29), "#2c2b34"); bx((0, 0, .66), (.30, .23, .27), "#2c2b34")
    for s in (-1, 1): level.G.skin(ell((s*.15, -.32, 1.28), (.10, .035, .08)), solid(lin("#5fe0ff")*1.6)); T([(s*.28, 0, .80), (s*.48, -.02, .66), (s*.54, -.03, .46)], .065, "#2c2b34", .03); B((s*.55, -.03, .40), .10, "#58c0f7", .04); T([(s*.14, 0, .42), (s*.16, 0, .24), (s*.17, 0, .12)], .085, "#2c2b34", .03); B((s*.18, -.07, .08), (.15, .19, .08), "#58c0f7", .04)
    level.K.cord([(-.14, -.32, 1.10), (.14, -.32, 1.10)], .020, lin("#5fe0ff"), smooth=False); T([(0, 0, 1.50), (0, 0, 1.70)], .02, "#58c0f7", .01); B((0, 0, 1.74), .07, "#ff5a4a", .04); level.button((0, -.245, .70), (0, -1, 0), .08, lin("#ffd23c"))
def shades():   # drawing 3, left: purple cap, green face, black shaggy body and a green tail
    B((0, 0, .62), (.36, .28, .38), "#26222c", .15); B((0, -.02, 1.14), (.31, .27, .23), "#35a06a", .06); B((0, .0, 1.36), (.35, .30, .10), "#5a3a86", .05); B((0, -.24, 1.31), (.30, .14, .035), "#5a3a86", .03); eyes((-.13, .13), 1.17, -.25, .095, "#7a3fd0"); smile(0, 1.0, -.27, .09)
    T([(.28, .08, .45), (.55, .06, .50), (.62, .02, .85), (.55, 0, 1.05)], .07, "#2fa060", .05, .035)
    for s in (-1, 1): T([(s*.30, -.02, .80), (s*.44, -.06, .60), (s*.40, -.12, .42)], .08, "#26222c", .12); B((s*.18, -.08, .10), (.17, .21, .10), "#26222c", .09)
def spidey():   # drawing 1: the blue spider
    B((0, 0, .58), (.38, .32, .32), "#2b2f96", .11); eyes((-.13, .13), .64, -.29, .10, "#1a1a50"); smile(0, .45, -.31, .09)
    for s in (-1, 1):
        for k in range(4): a = (1.15, .62, .12, -.42)[k]; T([(s*.30, 0, .56+.05*k), (s*(.36+.30*math.cos(a)), -.03*k, .62+.42*math.sin(a)+.10), (s*(.40+.52*math.cos(a*.8)), -.05*k, .10+.52*max(0, math.sin(a)))], .042, "#4a52d0", .03, .025)
CASTB = dict(batty=batty, ghosty=ghosty, hatty=hatty, snapper=snapper, fizz=fizz, shaggy=shaggy, robo=robo, shades=shades, spidey=spidey)
def go(n, fn, sz, cz, pxu=135, spp=36, pitch=9): reset(sz, pxu, (0, cz), spp, pitch); level.K, level.G = Plush(), Bag(); level.FE.clear(); CNT[0] = 0; fn(); finish(n, 0); shoot(f"/tmp/bd_{n}.png"); print("DONE", n, flush=True)
def cast_():
    for n, f in CASTB.items(): go(n, f, (290, 300), 1.0)
# ---- pictures on the spaces, seen flat on
def bolt(): F([(.10, .55), (-.30, -.06), (-.04, -.06), (-.14, -.55), (.32, .10), (.04, .10), (.26, .55)], "#ff8a1f", (0, 0, 0), .08)
def bloom():
    for k in range(6): a = k*math.pi/3; B((math.sin(a)*.27, 0, .12+math.cos(a)*.27), (.17, .09, .17), "#f0344e", .06)
    B((0, -.08, .12), .13, "#ffd23c", .05); T([(0, .05, -.05), (.02, .05, -.52)], .04, "#4fa84a", .03); level.leaf(np.array([.17, 0, -.36]), .32, .10, 55, lin("#58b83c"))
def clock():
    B((0, .04, 0), (.50, .12, .50), "#c02a78", .05); B((0, -.05, 0), (.39, .08, .39), "#fff6ea", .03)
    for p in ([(0, -.15, 0), (0, -.15, .27)], [(0, -.15, 0), (.17, -.15, .06)]): level.K.cord(p, .035, lin("#c02a78"), smooth=False)
    for k in range(12): a = k*math.pi/6; level.G.skin(ell((math.sin(a)*.32, -.125, math.cos(a)*.32), (.022,)*3), solid(lin("#3a1a50")))
def spike(): F([(-.55, -.32), (.55, 0), (-.55, .32)], "#d8286a", (0, 0, 0), .10, "#ffb3d0"); [level.K.cord([(-.45+.2*k, -.12, .22-.05*k), (-.36+.2*k, -.12, -.20+.05*k)], .02, lin("#ffb3d0"), smooth=False) for k in range(4)]
def ring(): [level.K.knit(tube([(math.sin(t)*r, 0, math.cos(t)*r) for t in np.linspace(0, 2*math.pi, 40)], .05, .05, nv=80, ends=(False, False)), 12, None, solid(lin(c)*1.1), n=7000, ln=.04) for r, c in ((.50, "#f0445a"), (.30, "#ff8a9a"))]
def hill(): B((0, 0, -.18), (.56, .20, .34), "#ff7a2a", .09); B((-.10, -.10, -.02), (.30, .14, .20), "#ffa04a", .07)
def block(): F([(-.42, -.42), (.42, -.42), (.42, .42), (-.42, .42)], "#c0243c", (0, 0, 0), .12, "#ff9aa8")
def arrow_(): F([(-1.25, .52), (1.20, .40), (1.05, -.62), (.30, -.58), (-1.30, -.44)], "#2fb09c", (0, 0, 0), .10, "#e8fff6"); [F([(-.32*k, 0), (.38*k, .30*k), (.38*k, .17*k), (-.02*k, 0), (.38*k, -.17*k), (.38*k, -.30*k)], "#ff6a2a", (x, -.12, -.04), .05, None) for x, k in ((-.72, 1.05), (.08, .85), (.72, .68))]
ICON = dict(bolt=(bolt, (180, 180)), bloom=(bloom, (180, 180)), clock=(clock, (180, 180)), spike=(spike, (180, 180)), ring=(ring, (180, 180)), hill=(hill, (180, 180)), block=(block, (150, 150)), arrow=(arrow_, (420, 200)))
def icons_():
    for n, (f, sz) in ICON.items(): go(n, f, sz, 0)
# ---- the playground: treehouse with slide and ladder, swings, slide, waterfall, rock
WD, WL, WK = "#a5693c", "#c98a54", "#7a4a2a"
def ladder(x0, z0, x1, z1, y=-.3, w=.17): d = norm(np.array([x1-x0, 0, z1-z0])); n = np.array([-d[2], 0, d[0]]); [T([np.array([x0, y, z0])+n*s*w, np.array([x1, y, z1])+n*s*w], .055, WD, .03) for s in (-1, 1)]; [T([np.array([x0, y-.02, z0])+(np.array([x1-x0, 0, z1-z0]))*t-n*w, np.array([x0, y-.02, z0])+(np.array([x1-x0, 0, z1-z0]))*t+n*w], .04, WL, .02) for t in np.linspace(.08, .92, 6)]
def chute(x0, z0, x1, z1, y=-.35, col="#f0445a"):
    P = [(x0, z0), (x0+(x1-x0)*.12, z0-.03), (x0+(x1-x0)*.5, z0+(z1-z0)*.52), (x0+(x1-x0)*.88, z1+.05), (x1, z1)]; level.K.knit(tube([(x, y, z) for x, z in P], [(0, .10), (1, .10)], [(0, .32), (1, .32)], front=(0, 0, 1)), 30, None, solid(lin(col)*1.1), n=26000, ln=.05); [T([(x, y-s*.32, z+.10) for x, z in P], .055, "#ffd23c", .03) for s in (-1, 1)]
def swings():
    for s in (-1, 1): T([(s*1.30, -.35, 0), (s*1.12, 0, 1.9)], .08, WD, .04); T([(s*1.30, .45, 0), (s*1.12, 0, 1.9)], .08, WK, .04)
    T([(-1.25, 0, 1.9), (0, 0, 1.93), (1.25, 0, 1.9)], .085, WL, .04)
    for x, d in ((-.52, -.10), (.52, .16)): [level.K.cord([(x+k*.19, 0, 1.88), (x+k*.19+d, -.06, .62)], .026, lin("#fff0cf"), smooth=False) for k in (-1, 1)]; T([(x-.25+d, -.06, .60), (x+.25+d, -.06, .60)], .07, ("#3f94e0", "#ffc93c")[x > 0], .04)
def swingframe():   # the big one you can ride: frame and seat apart, the ropes are drawn in the game
    for s in (-1, 1): T([(s*1.30, -.35, 0), (s*1.12, 0, 1.9)], .08, WD, .04); T([(s*1.30, .45, 0), (s*1.12, 0, 1.9)], .08, WK, .04)
    T([(-1.25, 0, 1.9), (0, 0, 1.93), (1.25, 0, 1.9)], .085, WL, .04)
def seat(): T([(-.62, 0, 0), (.62, 0, 0)], .15, "#ffc93c", .07); [B((s*.56, -.02, .02), .17, "#f0445a", .06) for s in (-1, 1)]
def slide(): ladder(.95, .02, .38, 1.62); T([(.42, .1, 0), (.36, .1, 1.60)], .07, WK, .04); B((.22, -.20, 1.62), (.30, .32, .07), WL, .04); chute(.05, 1.62, -1.25, .16)
def treehouse():
    T([(-.1, .5, 0), (-.05, .5, 1.6), (0, .5, 3.2)], .34, WK, .08); [fluffball((x, .5, z), r, lin("#4fa84a")*k, .22, None, 60+i) for i, (x, z, r, k) in enumerate(((-1.1, 3.5, .80, 1.), (0, 4.0, 1.0, 1.1), (1.1, 3.5, .82, .95), (-.5, 3.3, .7, .9), (.6, 3.25, .7, 1.05)))]
    for k in range(7): x = -1.26+.42*k; T([(x, -.62, 1.62), (x, .4, 1.62)], .20, (WL, WD)[k % 2], .05)
    for k in range(6): z = 1.85+.22*k; [T([(a, -.12, z), (b, -.12, z)], .12, (WD, WL)[k % 2], .05) for a, b in (((-1.05, 1.05),) if k in (0, 5) else ((-1.05, -.55), (.05, 1.05)))]
    B((0, .10, 2.35), (1.12, .10, .72), "#4a2d1c", .04, 12000)
    for s in (-1, 1): F([(0, 0), (s*1.45, -.62), (s*1.45, -.40), (0, .24)], "#d8423a", (0, -.30, 3.62), .09); T([(s*1.18, -.40, 0), (s*1.18, -.40, 1.55)], .09, WK, .05)
    level.K.knit(tube([(.52+.24*math.sin(t), -.30, 2.42+.24*math.cos(t)) for t in np.linspace(0, 6.28, 30)], .05, .05, nv=60, ends=(False, False)), 10, None, solid(lin("#ffd23c")*1.1), n=4000, ln=.03); ladder(.75, .02, .45, 1.60, -.75); chute(-1.15, 1.72, -2.55, .16, -.45, "#3f94e0"); [B((x, -.15, .34+.1*(k % 2)), (.30, .28, .28), WD, .08) for k, x in enumerate((-.75, -.35, .1))]
def falls():
    for k, x in enumerate(np.linspace(-.95, .95, 8)): level.K.knit(tube([(x, .03*(k % 2), 4.4), (x+.04*math.sin(k), -.06, 2.2), (x, -.10, .2)], .16, .13, nu=24, nv=60), 14, None, solid(lin(("#3f94e0", "#7cc8f7", "#58b0f0", "#a8e0ff")[k % 4])*1.1), n=11000, ln=.08)
    for i, x in enumerate((-1.05, -.55, 0, .5, 1.05)): fluffball((x, -.25, .14), .28, lin("#f4fbff")*1.1, .10, 5000, 60+i)
    for s in (-1, 1):
        for k, z in enumerate((.3, .95, 1.6, 2.3, 3.0, 3.7, 4.3)): B((s*1.35, .1, z), (.36, .34, .40), ("#8d8a94", "#a7a3b0")[k % 2], .06, 6000)
PARK = dict(swingframe=(swingframe, (800, 570), 1.0, 260), seat=(seat, (230, 80), 0, 135), swings=(swings, (420, 300), 1.0), slide=(slide, (440, 350), .85), treehouse=(treehouse, (800, 800), 2.42), falls=(falls, (480, 680), 2.25))
def park():
    for n, q in PARK.items(): go(n, *q)
if __name__ == "__main__":
    for a in sys.argv[1:]: {"cast": cast_, "icons": icons_, "park": park}[a]() if a in ("cast", "icons", "park") else (go(a, CASTB[a], (290, 300), 1.0) if a in CASTB else go(a, ICON[a][0], ICON[a][1], 0) if a in ICON else go(a, *PARK[a]))
