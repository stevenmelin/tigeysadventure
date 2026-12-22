"""Yarn toolkit: builds real knitted geometry (one mesh lobe pair per stitch), fuzz, fur, cords and felt."""
import bpy, math
import numpy as np
from mathutils import Vector
RNG = np.random.default_rng(7)
def lin(h):  # '#rrggbb' -> linear rgb
    c = np.array([int(h[i:i+2], 16) for i in (1, 3, 5)]) / 255.
    return np.where(c <= .04045, c/12.92, ((c+.055)/1.055)**2.4)
def norm(a): return a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-9)

# ---------- materials
def mat(name, rough=.9, sheen=.35, bump=.25, bscale=90., spec=.25, coat=0.):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links; b = n["Principled BSDF"]
    a = n.new("ShaderNodeVertexColor"); a.layer_name = "Col"; l.new(a.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough; b.inputs["Sheen Weight"].default_value = sheen
    b.inputs["Sheen Roughness"].default_value = .45; b.inputs["Specular IOR Level"].default_value = spec
    b.inputs["Coat Weight"].default_value = coat; b.inputs["Coat Roughness"].default_value = .08
    if bump:
        t = n.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = bscale; t.inputs["Detail"].default_value = 3
        c = n.new("ShaderNodeTexCoord"); l.new(c.outputs["Object"], t.inputs["Vector"])
        u = n.new("ShaderNodeBump"); u.inputs["Strength"].default_value = bump; u.inputs["Distance"].default_value = .02
        l.new(t.outputs["Fac"], u.inputs["Height"]); l.new(u.outputs["Normal"], b.inputs["Normal"])
    return m
YARN = lambda: mat("yarn"); FELT = lambda: mat("felt", .95, .5, .6, 60); GLOSS = lambda: mat("gloss", .18, 0, 0, spec=.6, coat=1.)

def mesh(name, V, F, C, material, parent=None, smooth=True):
    V = np.asarray(V, np.float32); F = np.asarray(F, np.int32); k = F.shape[1]
    me = bpy.data.meshes.new(name); me.vertices.add(len(V)); me.vertices.foreach_set("co", V.ravel())
    me.loops.add(F.size); me.loops.foreach_set("vertex_index", F.ravel())
    me.polygons.add(len(F)); me.polygons.foreach_set("loop_start", np.arange(0, F.size, k, dtype=np.int32))
    me.polygons.foreach_set("use_smooth", np.full(len(F), smooth))
    C = np.broadcast_to(np.asarray(C, np.float32), (len(V), 3))
    at = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    at.data.foreach_set("color", np.hstack([C, np.ones((len(V), 1), np.float32)]).astype(np.float32).ravel())
    me.update(calc_edges=True); me.materials.append(material)
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    if parent: o.parent = parent
    return o

# ---------- surfaces: grid P[nv,nu,3], periodic in u or not
class Surf:
    def __init__(s, P, periodic=True, w=None, flip=False):
        # arc-length reparametrise v so that knit rows are even
        d = np.linalg.norm(np.diff(P, axis=0), axis=2).mean(1); a = np.r_[0, np.cumsum(d)]; s.length = a[-1]
        t = np.linspace(0, a[-1], P.shape[0]); w = np.linspace(0, 1, P.shape[0]) if w is None else w
        idx = np.interp(t, a, np.arange(P.shape[0])); i = np.clip(idx.astype(int), 0, P.shape[0]-2); f = (idx-i)[:, None, None]
        s.P = P[i]*(1-f)+P[i+1]*f; s.w = np.interp(t, a, w); s.per = periodic
        s.nv, s.nu = s.P.shape[:2]
        if periodic: du = np.roll(s.P, -1, 1)-np.roll(s.P, 1, 1)
        else: du = np.gradient(s.P, axis=1)
        dv = np.gradient(s.P, axis=0); N = np.cross(du, dv); s.N = norm(N if not flip else -N)
        # poles: borrow the neighbouring row's mean normal
        for e, q in ((0, 1), (-1, -2)):
            if np.linalg.norm(s.P[e]-s.P[e].mean(0), axis=1).max() < 1e-3: s.N[e] = norm(s.N[q].mean(0))
        s.width = (np.linalg.norm(np.roll(s.P, -1, 1)-s.P, axis=2).sum(1) if periodic else np.linalg.norm(np.diff(s.P, axis=1), axis=2).sum(1))
    def at(s, u, v):  # u,v in [0,1]
        y = np.clip(v, 0, 1)*(s.nv-1); j = np.minimum(y.astype(int), s.nv-2); fy = (y-j)[..., None]
        if s.per: x = (u % 1.)*s.nu; i = x.astype(int) % s.nu; i2 = (i+1) % s.nu
        else: x = np.clip(u, 0, 1)*(s.nu-1); i = np.minimum(x.astype(int), s.nu-2); i2 = i+1
        fx = (x-np.floor(x))[..., None] if s.per else (x-i)[..., None]
        def g(A): return (A[j, i]*(1-fx)+A[j, i2]*fx)*(1-fy)+(A[j+1, i]*(1-fx)+A[j+1, i2]*fx)*fy
        return g(s.P), norm(g(s.N))
    def v_of(s, w): return np.interp(w, s.w, np.linspace(0, 1, s.nv))

def spline(pts, n=90):
    p = np.asarray(pts, float); p = np.vstack([2*p[0]-p[1], p, 2*p[-1]-p[-2]]); k = len(p)-3
    t = np.linspace(0, k-1e-9, n); i = t.astype(int); f = (t-i)[:, None]
    a, b, c, d = p[i], p[i+1], p[i+2], p[i+3]
    return .5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3)

def tube(pts, rx, ry, front=(0, -1, 0), nu=72, nv=90, ends=(True, True), bump=None, sec=1.):
    """Stuffed tube around a spline. rx = sideways radius, ry = front/back radius: scalar or [(t,r)..]. u=0 faces `front`."""
    c = spline(pts, nv); T = norm(np.gradient(c, axis=0)); F = np.asarray(front, float)
    F = norm(F-(T@F)[:, None]*T); S = np.cross(T, F); t = np.linspace(0, 1, nv)
    r = lambda q: np.interp(t, *np.array(q).T) if np.ndim(q) else np.full(nv, float(q))
    X, Y = r(rx), r(ry)
    if np.ndim(rx):  # soften piecewise profile
        ker = np.hanning(13); ker /= ker.sum(); X, Y = (np.convolve(np.pad(q, 6, "edge"), ker, "valid") for q in (X, Y))
    L = np.linalg.norm(np.diff(c, axis=0), axis=1).sum(); d = t*L; cap = np.ones(nv)
    if ends[0]: q = np.clip(d/np.maximum(X.max()*.8, 1e-6), 0, 1); cap *= np.sqrt(np.maximum(1-(1-q)**2, 0))
    if ends[1]: q = np.clip((L-d)/np.maximum(X.max()*.8, 1e-6), 0, 1); cap *= np.sqrt(np.maximum(1-(1-q)**2, 0))
    a = np.linspace(0, 2*np.pi, nu, endpoint=False); ca, sa = np.cos(a), np.sin(a)
    P = c[:, None]+((Y*cap)[:, None]*ca)[..., None]*F[:, None]+((X*cap)[:, None]*sa)[..., None]*S[:, None]
    if bump: P = P+bump(a[None], t[:, None])[..., None]*(ca[None, :, None]*F[:, None]+sa[None, :, None]*S[:, None])*cap[:, None, None]
    return Surf(P, True, t)

# ---------- knit
_ns, _na = 7, 6
_s = np.linspace(-1, 1, _ns); _a = np.linspace(0, 2*np.pi, _na, endpoint=False)
_LF = np.array([[j*_na+i, j*_na+(i+1) % _na, (j+1)*_na+(i+1) % _na, (j+1)*_na+i] for j in range(_ns-1) for i in range(_na)])
class Bag:  # accumulates yarn into one mesh
    def __init__(s): s.V, s.F, s.C, s.n = [], [], [], 0; s.HP, s.HN, s.HC = [], [], []
    def add(s, V, F, C):
        s.V.append(V); s.F.append(F+s.n); s.C.append(np.broadcast_to(C, V.shape)); s.n += len(V)
    def knit(s, S, cols, rows, color, thick=1., jitter=.10, under=True, fat=1.):
        """color(u in [-pi,pi] or [0,1], w, v)->rgb per stitch, so patterns are knitted in stitch by stitch."""
        rows = rows or max(3, int(S.length/(S.width.max()/cols*.78)))
        J, I = np.mgrid[0:rows, 0:cols]; uc = (I+.5)/cols; vc = (J+.5)/rows; wc = np.interp(vc, np.linspace(0, 1, S.nv), S.w)
        ua = (uc+.5) % 1.*2*np.pi-np.pi if S.per else uc
        col = np.array(color(ua, wc, vc), float); col = np.broadcast_to(col, uc.shape+(3,)).copy()
        col *= 1+RNG.normal(0, jitter, uc.shape)[..., None]
        ww = np.interp(vc, np.linspace(0, 1, S.nv), S.width)/cols*np.ones_like(uc)
        rh = S.length/rows
        for side in (-1, 1):
            y = _s*.86+.0; x = side*(.245+.19*_s-.05*_s**2)               # one slanted leg of the V
            rad = (.27*np.sqrt(np.maximum(1-(.93*_s)**2, 0))+.03)*fat
            nz = .16+.20*(1-_s**2)
            X = x[:, None]+rad[:, None]*np.cos(_a); Y = y[:, None]+0*_a; Z = nz[:, None]*thick+rad[:, None]*np.sin(_a)*1.15*thick
            U = uc[..., None, None]+X/cols; W = vc[..., None, None]+Y/rows
            P, N = S.at(U, W); V = P+N*(Z*np.minimum(ww, rh*1.5)[..., None, None])[..., None]
            m = rows*cols; V = V.reshape(-1, 3); F = (_LF[None]+(np.arange(m)*_ns*_na)[:, None, None]).reshape(-1, 4)
            shade = 1-.30*np.abs(_s)**3; C = (col[:, :, None, None]*np.clip(shade, 0, 1)[None, None, :, None, None])*np.ones((1, 1, 1, _na, 1))
            s.add(V, F, np.clip(C, 0, 1).reshape(-1, 3))
            k = RNG.random(m) < .9; mid = V.reshape(m, _ns, _na, 3)[:, 3, 1]; s.HP.append(mid[k]); s.HN.append(N.reshape(m, _ns, _na, 3)[:, 3, 1][k]); s.HC.append(col.reshape(-1, 3)[k])
        if under: s.skin(S, lambda u, w, v: np.array(color(u, w, v), float)*.35, -.0)
    def skin(s, S, color, off=0.):
        nu = S.nu; J, I = np.mgrid[0:S.nv, 0:nu]; u = I/(nu if S.per else nu-1); ua = (u+.5) % 1.*2*np.pi-np.pi if S.per else u
        C = np.broadcast_to(color(ua, S.w[J], J/(S.nv-1)), S.P.shape); q = nu if S.per else nu-1
        j, i = np.mgrid[0:S.nv-1, 0:q]; i2 = (i+1) % nu
        s.add((S.P+S.N*off).reshape(-1, 3), np.stack([j*nu+i, j*nu+i2, (j+1)*nu+i2, (j+1)*nu+i], -1).reshape(-1, 4), C.reshape(-1, 3))
    def cord(s, pts, r, col, twist=9., smooth=True, n=None):
        """Twisted two-ply yarn."""
        p = spline(pts, n or max(8, len(pts)*8)) if smooth else np.asarray(pts, float); n = len(p); T = norm(np.gradient(p, axis=0))
        ref = np.array([.13, -.35, .93]); A = norm(np.cross(T, ref)); B = np.cross(T, A)
        L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; a = np.linspace(0, 2*np.pi, 8, endpoint=False)
        ph = L[:, None]/max(r, 1e-5)*(.35*twist/9)
        R = r*(1+.16*np.cos(2*(a[None]-ph)))
        V = p[:, None]+(R*np.cos(a))[..., None]*A[:, None]+(R*np.sin(a))[..., None]*B[:, None]
        sh = .82+.18*np.cos(2*(a[None]-ph)); C = np.asarray(col)*sh[..., None]
        j, i = np.mgrid[0:n-1, 0:8]; s.add(V.reshape(-1, 3), np.stack([j*8+i, j*8+(i+1) % 8, (j+1)*8+(i+1) % 8, (j+1)*8+i], -1).reshape(-1, 4), C.reshape(-1, 3))
    def build(s, name, parent=None, fuzz=0, flen=.04, frad=.0012, material=None):
        o = mesh(name, np.vstack(s.V), np.vstack(s.F), np.vstack(s.C), material or YARN(), parent)
        if fuzz and s.HP:
            P, N, C = map(np.vstack, (s.HP, s.HN, s.HC)); k = RNG.integers(0, len(P), fuzz)
            hairs(name+"_fuzz", P[k]+RNG.normal(0, .012, (fuzz, 3)), N[k]*.55+RNG.normal(0, .75, (fuzz, 3)), flen*RNG.uniform(.4, 1.3, fuzz), C[k]*1.25+.03, frad, parent, curl=.5)
        return o

def hairs(name, P, D, L, C, rad, parent=None, curl=.3, seg=4, droop=None):
    """P roots, D directions, L lengths, C colours -> Cycles hair curves."""
    n = len(P); D = norm(D); t = np.linspace(0, 1, seg)[None, :, None]
    bend = norm(RNG.normal(0, 1, (n, 3)))*curl
    if droop is not None: bend = bend+droop
    Q = P[:, None]+D[:, None]*t*L[:, None, None]+bend[:, None]*t**2*L[:, None, None]
    cu = bpy.data.hair_curves.new(name); cu.add_curves([seg]*n); cu.position_data.foreach_set("vector", Q.astype(np.float32).ravel())
    ra = cu.attributes.get("radius") or cu.attributes.new("radius", "FLOAT", "POINT"); ra.data.foreach_set("value", (rad*np.linspace(1, .35, seg)[None]*np.ones((n, 1))).astype(np.float32).ravel())
    ca = cu.attributes.new("Col", "FLOAT_COLOR", "CURVE"); ca.data.foreach_set("color", np.hstack([np.clip(C, 0, 1), np.ones((n, 1))]).astype(np.float32).ravel())
    m = bpy.data.materials.get("fibre")
    if not m:
        m = bpy.data.materials.new("fibre"); m.use_nodes = True; nn, l = m.node_tree.nodes, m.node_tree.links; b = nn["Principled BSDF"]
        a = nn.new("ShaderNodeAttribute"); a.attribute_name = "Col"; l.new(a.outputs["Color"], b.inputs["Base Color"])
        b.inputs["Roughness"].default_value = .75; b.inputs["Specular IOR Level"].default_value = .2; b.inputs["Sheen Weight"].default_value = .3
    cu.materials.append(m); o = bpy.data.objects.new(name, cu); bpy.context.scene.collection.objects.link(o)
    if parent: o.parent = parent
    return o

def fur(name, S, count, color, length=.05, lay=(0, 0, -1), rad=.0022, parent=None, spread=.35, seed=1, clump=.5, stand=.7):
    """Short plush pile. Roots are fixed per seed so fur doesn't boil between frames."""
    g = np.random.default_rng(seed); w = S.width/S.width.sum(); cdf = np.r_[0, np.cumsum(w)]
    v = np.interp(g.random(count), cdf, np.linspace(0, 1, S.nv+1)); u = g.random(count); P, N = S.at(u, v)
    ua = (u+.5) % 1*2*np.pi-np.pi if S.per else u; C = np.array(color(ua, np.interp(v, np.linspace(0, 1, S.nv), S.w), v), float)
    cu, cv = np.floor(u*26), np.floor(v*22); h = np.sin(cu*127.1+cv*311.7+seed)*43758.5; h2 = np.sin(cu*269.5+cv*183.3+seed)*43758.5
    cl = np.stack([h-np.floor(h)-.5, h2-np.floor(h2)-.5, 0*h], -1)*clump
    lay = np.asarray(lay, float); D = N*stand+(lay-(N@lay)[:, None]*N)*.6+cl+g.normal(0, spread, (count, 3))*.6
    C = np.broadcast_to(C, (count, 3))*(1+g.normal(0, .10, count)+cl[:, 0]*.25)[:, None]
    st = RNG.bit_generator.state; globals()['RNG'].bit_generator.state = np.random.default_rng(seed+5).bit_generator.state
    o = hairs(name, P-N*.004, D, length*g.uniform(.7, 1.2, count), C, rad, parent, curl=.25); RNG.bit_generator.state = st
    return o

def ell(c, r, rot=None, nu=32, nv=20):  # ellipsoid Surf, pole on z
    th = np.linspace(0, np.pi, nv); a = np.linspace(0, 2*np.pi, nu, endpoint=False)
    P = np.stack([np.sin(th)[:, None]*np.sin(a)*r[0], -np.sin(th)[:, None]*np.cos(a)*r[1], -np.cos(th)[:, None]*np.ones(nu)*r[2]], -1)
    if rot is not None: P = P@np.asarray(rot).T
    return Surf(P+np.asarray(c), True)
def basis(n, up=(0, 0, 1)):  # columns: right, -front(n), up  -> local -Y looks along n
    n = norm(np.asarray(n, float)); up = np.asarray(up, float); up = norm(up-n*(up@n)); return np.stack([np.cross(-n, up), -n, up], 1)

# ---------- scene
def reset(res, pxu, center, samples=48, pitch=9, seed=0):
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
    sc.render.engine = "CYCLES"; sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.cycles.use_adaptive_sampling = True; sc.cycles.adaptive_threshold = .03
    sc.cycles.max_bounces = 5; sc.cycles.diffuse_bounces = 3; sc.cycles.seed = seed
    sc.render.resolution_x, sc.render.resolution_y = res; sc.render.film_transparent = True; sc.render.use_persistent_data = False
    sc.view_settings.view_transform = "Khronos PBR Neutral"
    cd = bpy.data.cameras.new("C"); cd.type = "ORTHO"; cd.ortho_scale = max(res)/pxu; cd.clip_end = 200
    cam = bpy.data.objects.new("C", cd); p = math.radians(pitch); cx, cz = center
    cam.location = (cx, -40*math.cos(p), cz+40*math.sin(p)); cam.rotation_euler = (math.pi/2-p, 0, 0); sc.collection.objects.link(cam); sc.camera = cam
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; b = w.node_tree.nodes["Background"]; b.inputs[0].default_value = (.62, .78, 1, 1); b.inputs[1].default_value = .55
    for name, rot, e, col, ang in (("key", (-.62, .30, -.62), 3.6, (1, .93, .82), 14), ("fill", (.8, .55, -.25), .7, (.8, .9, 1), 60), ("rim", (.35, -.8, -.45), 1.5, (1, .97, .9), 25)):
        ld = bpy.data.lights.new(name, "SUN"); ld.energy = e; ld.color = col; ld.angle = math.radians(ang); lo = bpy.data.objects.new(name, ld)
        lo.rotation_euler = Vector(rot).to_track_quat("-Z", "Y").to_euler(); sc.collection.objects.link(lo)
    return sc
def shoot(path): bpy.context.scene.render.filepath = path; bpy.ops.render.render(write_still=True)
