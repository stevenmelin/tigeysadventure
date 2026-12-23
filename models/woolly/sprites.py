"""Pre-renders animation frames. usage: sprites.py <who>"""
import sys, os; sys.path.insert(0, "."); import yarn; from cast import *; import level
PXU, SZ, CZ = 135, 480, 1.12
S, C, pi = math.sin, math.cos, math.pi
def run(f, n=12, lean=.42):
    t = 2*pi*f/n
    def L(t): return (0.47*S(t)+.05, .30*max(0, C(t))**1.2+(.05 if S(t) < -.6 else 0), .55*max(0, S(t))-.75*max(0, -S(t)-.25))
    return dict(legL=L(t), legR=L(t+pi), armL=(.42+.12*C(2*t), -1.05*S(t)+.25), armR=(.42+.12*C(2*t), 1.05*S(t)+.25), lean=lean, nod=-.18+.07*C(2*t-.6), bob=.075*C(2*t-.5)+.035, squash=-.20*C(2*t-.9), tail=.45*S(t), ear=.45*C(2*t-1.5))
JUMP = [  # anticipation, launch, rise, apex, fall, land, recover
    dict(squash=.62, bob=-.03, armL=(.5, -.8), armR=(.5, -.8), lean=.25, ear=-.3, nod=.2),
    dict(squash=-.55, bob=.10, armL=(.7, 1.9), armR=(.7, 2.2), legL=(-.22, .06, -.8), legR=(-.08, .0, -.9), lean=.25, ear=-.5, nod=-.3),
    dict(squash=-.28, bob=.08, armL=(.9, 2.0), armR=(.9, 2.3), legL=(.22, .30, .3), legR=(-.20, .12, -.7), lean=.2, ear=-.2, nod=-.25),
    dict(squash=.10, bob=.06, armL=(1.3, .8), armR=(1.3, .8), legL=(.26, .28, .5), legR=(-.02, .24, .1), lean=.12, ear=.5, tail=.5),
    dict(squash=-.22, bob=.05, armL=(1.9, .3), armR=(1.9, .3), legL=(.20, .10, .5), legR=(.02, .12, .3), lean=.1, ear=1.1, nod=.15, tail=.8),
    dict(squash=.75, bob=-.04, armL=(1.2, .3), armR=(1.2, .3), legL=(.12, 0, .1), legR=(-.06, 0, .1), lean=.2, ear=-.6, nod=.3, blink=1),
    dict(squash=-.12, bob=.02, armL=(.6, .3), armR=(.6, .3), lean=.1, ear=.3)]
def idle(f, n=12): t = 2*pi*f/n; return dict(squash=.10*S(t), bob=0, armL=(.32+.06*S(t), .15), armR=(.32+.06*S(t), .15), nod=.04*S(t-.8), tail=.5*S(t), ear=.12*S(t-1), blink=1. if f == 9 else 0)
def cheer(f, n=12):
    t = 2*pi*f/n; up = max(0, S(t)); return dict(squash=.42*max(0, -S(t))-.22*up, bob=.26*up**.8, armL=(2.25+.25*S(2*t), .25), armR=(2.25-.25*S(2*t), .25), legL=(.06*up, .20*up+.02, .3*up), legR=(-.04*up, .26*up, -.3*up), nod=-.12, ear=.6*C(t), tail=.6*C(t))
PUNCH = [dict(lean=-.12, squash=.25, armL=(.5, -1.5), armR=(.5, .9), legR=(.12, 0, 0), legL=(-.12, 0, 0), nod=.1), dict(lean=.55, squash=-.12, armL=(.10, 1.62), armR=(.6, -1.0), legR=(.30, .02, .1), legL=(-.28, .04, -.5), nod=-.1, tail=-.6, ear=-.5), dict(lean=.62, squash=.0, armL=(.05, 1.68), armR=(.7, -1.2), legR=(.32, 0, 0), legL=(-.30, .04, -.5), nod=-.1, tail=-.9, ear=.7), dict(lean=.3, squash=.12, armL=(.3, .9), armR=(.5, -.4), legR=(.16, 0, 0), legL=(-.14, 0, 0), tail=.2)]
def hop(f, n=12):
    t = f/n; up = S(pi*min(1, t/.7)) if t < .7 else 0; return dict(bob=.42*up, squash=(.55*S(pi*(t-.7)/.3) if t >= .7 else -.22*S(pi*t/.7)), ear=(1.0*max(0, S(pi*(t-.18)/.6)) if .18 < t < .78 else -.1), armL=(.7+.7*up, .4), armR=(.7+.7*up, .4))
SETS = dict(run=[run(f) for f in range(12)], jump=JUMP, idle=[idle(f) for f in range(12)], cheer=[cheer(f) for f in range(12)])
def push(f): p = run(f*3); p.update(lean=.75, blink=1., armL=(.15, 1.45), armR=(.15, 1.5), bob=0, squash=.12, nod=.1, ear=-.5); return p
EXTRA = dict(push=[push(f) for f in range(4)], hurt=[dict(squash=-.15, bob=.1, lean=-.4, armL=(1.9, .3), armR=(1.9, .3), legL=(.3, .2, .6), legR=(.05, .25, .5), blink=1, ear=.9, nod=-.3, tail=.8)])
if len(sys.argv) > 1 and sys.argv[1] == "froggy": EXTRA["punch"] = [dict(lean=-.15, squash=.2, nod=-.25, armL=(.6, -.6), armR=(.6, -.6)), dict(lean=.55, squash=-.15, nod=.05, armL=(.7, -1.1), armR=(.7, -1.1), legR=(-.25, .03, -.4), legL=(.22, 0, 0))]
def one(path, fn, pose, rot, spp=36):
    if os.path.exists(path): return
    yarn.RNG.bit_generator.state = np.random.default_rng(7).bit_generator.state
    reset((SZ, SZ), PXU, (0, CZ), spp); e = empty(math.radians(rot)); e.rotation_euler = (pose.get("pitch", 0), 0, math.radians(rot)); e.location = (0, 0, pose.get("dz", 0)); fn({k: v for k, v in pose.items() if k not in ("pitch", "dz")}, e); shoot(path); print("DONE", path, flush=True)

import cast, cast2
SPIN = [dict(lean=.1, squash=.18, armL=(1.5, .2), armR=(1.5, .2), tail=.5)]*8
SHOOT = {"ellie": [dict(lean=-.2, squash=.15, nod=-.2, trunk=.35), dict(lean=.3, squash=-.1, trunk=1., armL=(.7, -.9), armR=(.7, -.9), legR=(-.2, .03, -.4), legL=(.2, 0, 0), ear=.8)],
         "pan": [dict(lean=-.2, squash=.2, armL=(.6, -1.3), armR=(.3, .8), nod=.1), dict(lean=.45, squash=-.12, armL=(.15, 1.6), armR=(.6, -.9), legL=(-.25, .03, -.4), legR=(.28, 0, 0))]}
BOSS = dict(idle=[idle(f*3) for f in range(4)], walk=[{**run(f, 8, .22), "ear": 0} for f in range(8)], crouch=[dict(squash=.7, bob=-.03, armL=(.5, -.9), armR=(.5, -.9), lean=.3, nod=.15)], up=[dict(squash=-.4, bob=.08, armL=(2.2, .4), armR=(2.2, .4), legL=(.15, .2, .3), legR=(-.15, .1, -.6), quack=.6)], down=[dict(squash=-.15, bob=.05, armL=(1.9, .2), armR=(1.9, .2), legL=(.22, .1, .5), legR=(.1, .1, .4), nod=.2)],
            land=[dict(squash=.85, bob=-.04, armL=(1.3, .3), armR=(1.3, .3), legL=(.14, 0, .1), legR=(-.02, 0, .1), lean=.25, nod=.3, quack=1.)], hurt=EXTRA["hurt"], dizzy=[dict(squash=.35+.08*S(f*pi/2), lean=.15*S(f*pi/2), nod=.25+.2*C(f*pi/2), armL=(.6, .3), armR=(.6, .3), blink=1) for f in range(4)])
# low poses (must stay under one 16 px tile) and buddy-stack poses
LOW = dict(pitch=.62, squash=1.25, nod=-.55, dz=.04)
def crawl(f, n=6): t = 2*pi*f/n; return dict(LOW, bob=.03*C(2*t), armL=(.22, .95+.55*S(t)), armR=(.22, .95-.55*S(t)), legL=(-.10+.22*S(t+pi), .06*max(0, C(t+pi)), -.2), legR=(-.10+.22*S(t), .06*max(0, C(t)), -.2), tail=.5*S(t), ear=.25*C(2*t))
HOLD = dict(armL=(2.65, .25), armR=(2.65, .25), nod=-.08)
def moves(who):
    rng = who in ("ellie", "pan", "froggy"); lp = [dict(LOW, squash=1.35, armL=(.5, .4), armR=(.5, .4)), dict(LOW, squash=1.05, pitch=.72, armL=(.10, 2.05) if not rng else (.5, .9), armR=(.4, .5), trunk=1.)]
    if who == "froggy" or who == "ellie": lp[1].update(armL=(.5, .9), armR=(.5, .9))
    return dict(duck=[dict(LOW, armL=(.35, .75), armR=(.35, .75))], crawl=[crawl(f) for f in range(6)], low=lp, hold=[dict(HOLD, squash=.12)], holdrun=[{**run(f*2, 12, .10), **HOLD} for f in range(6)], holdjump=[dict(HOLD, squash=-.2, bob=.08, legL=(.20, .22, .3), legR=(-.12, .12, -.6))],
                ride=[dict(squash=.35, legL=(.42, .28, .9), legR=(.42, .28, .9), armL=(1.0, .9), armR=(1.0, .9), ear=.3)])
def legacy(who):
    if who in ("tigey", "froggy"):
        fn = dict(tigey=tigey, froggy=froggy)[who]; q = dict(SETS); 
        if who == "tigey": q["punch"] = PUNCH
        q.update(EXTRA)
        for k in ("push", "hurt", "run", "jump", "punch", "cheer", "idle"):
            for i, p in enumerate(q.get(k, [])): one(f"/tmp/sp/{who}_{k}_{i:02d}.png", fn, p, 38 if k == "cheer" else 58)
    elif who == "pinky":
        for i in range(12): one(f"/tmp/sp/pinky_hop_{i:02d}.png", pinky, hop(i), -48)
        one("/tmp/sp/pinky_hit_00.png", pinky, dict(squash=-.2, armL=(2.2, .4), armR=(2.2, .4), ear=1.3, blink=1), -40)
    else:
        for i in range(12):
            reset((130, 130), PXU, (0, 0), 48); level.K = Bag(); level.bone((0, 0, 0), 28, .20); level.K.build("b", empty(i/12*2*pi), fuzz=3000, flen=.03); shoot(f"/tmp/sp/bone_{i:02d}.png")
        for j, c in enumerate(("#d8423a", "#f0b72e", "#2f7fc4")): reset((80, 80), PXU, (0, 0), 48); level.K = Bag(); level.crochet_ball((0, 0, 0), .15, lin(c), 14); level.K.build("b", fuzz=3000, flen=.04); shoot(f"/tmp/sp/pom_{j}.png")
        print("DONE props")

if __name__ == "__main__":
    os.makedirs("/tmp/sp", exist_ok=True); who = sys.argv[1]
    if len(sys.argv) > 2 and sys.argv[2] == "moves":
        for k, l in moves(who).items():
            for i, p in enumerate(l): one(f"/tmp/sp/{who}_{k}_{i:02d}.png", getattr(cast2 if who not in ("tigey", "froggy") else cast, who), p, 58, 24)
        sys.exit()
    if who in ("tangle", "dozey", "pan", "dino", "ellie"):
        q = dict(run=SETS["run"], jump=JUMP, idle=[idle(f*1.5) for f in range(8)], cheer=[cheer(f*1.5) for f in range(8)], push=EXTRA["push"][:2], hurt=EXTRA["hurt"], punch=SHOOT.get(who, SPIN if who == "dino" else PUNCH))
        for k in ("run", "jump", "punch", "hurt", "idle", "push", "cheer"):
            for i, p in enumerate(q[k]): one(f"/tmp/sp/{who}_{k}_{i:02d}.png", getattr(cast2, who), p, (58+45*i if (who == "dino" and k == "punch") else 38 if k == "cheer" else 58), 24)
    elif who in ("teddy", "quackers"):
        PXU, SZ, CZ = 235, 800, 1.15
        for k, l in BOSS.items():
            for i, p in enumerate(l): one(f"/tmp/sp/{who}_{k}_{i:02d}.png", getattr(cast2, who), p, 50, 20)
    elif who == "bunny":
        for i in (0, 2, 4, 6, 10): one(f"/tmp/sp/bunny_hop_{i:02d}.png", cast2.bunny, hop(i), -48, 24)
        one("/tmp/sp/bunny_hit_00.png", cast2.bunny, dict(squash=-.2, armL=(2.2, .4), armR=(2.2, .4), ear=.8, blink=1), -40, 24)
    elif who == "jessica":
        for i in range(4): one(f"/tmp/sp/jessica_sad_{i:02d}.png", cast2.jessica, dict(squash=.14+.05*S(i*pi/2), nod=.2, armL=(.5, 1.2), armR=(.5, 1.2), ear=-.5+.1*S(i*pi/2)), -40, 24)
        for i in range(8): one(f"/tmp/sp/jessica_happy_{i:02d}.png", cast2.jessica, {**hop(i*1.5), "armL": (2., .4), "armR": (2., .4)}, -30, 24)
    else:
        legacy(who)

