"""Fluffy alphabet (light, tinted in the game) -> assets/woolly/ui_letters.png + scripts/fluffy.gd table.   letters.py"""
import sys, os, re; sys.path.insert(0, ".")
from fluff import *
import cv2
CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!-.'&?"; COLS, CELL, PXU, SIZE = 7, 144, 144, 1.0
ROWS = -(-len(CHARS)//COLS); reset((COLS*CELL, ROWS*CELL), PXU, (0, 0), 48, 0)
f = bpy.data.fonts.load(os.path.abspath("../../assets/fredoka-bold.ttf")); g = np.random.default_rng(8); col = lin("#fbf4ea")*1.08; wid = []
for i, ch in enumerate(CHARS):
    cu = bpy.data.curves.new("t", "FONT"); cu.body = ch; cu.font = f; cu.size = SIZE; cu.extrude = .07; cu.bevel_depth = .045; cu.bevel_resolution = 5; cu.offset = -.032; o = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.update(); m = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o)
    V = np.array([v.co[:] for v in m.vertices]); m.calc_loop_triangles(); F = np.array([q.vertices[:] for q in m.loop_triangles])
    if ch == "8":      # the font's own 8 breaks when it is rounded off: two rings instead
        V, F, n0 = [], [], 0
        for cy_, rx, ry in ((.505, .135, .120), (.215, .160, .140)):
            t_, p_ = np.meshgrid(np.linspace(0, 2*np.pi, 48, endpoint=False), np.linspace(0, 2*np.pi, 20, endpoint=False), indexing="ij"); r = .078; V.append(np.stack([np.cos(t_)*(rx+r*np.cos(p_)), cy_+np.sin(t_)*(ry+r*np.cos(p_)), .10*np.sin(p_)], -1).reshape(-1, 3))
            for a_ in range(48):
                for b_ in range(20): q = [n0+(a_ % 48)*20+b_, n0+((a_+1) % 48)*20+b_, n0+((a_+1) % 48)*20+(b_+1) % 20, n0+a_*20+(b_+1) % 20]; F += [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]
            n0 += 960
        V = np.concatenate(V); F = np.array(F)
    x0, x1 = V[:, 0].min(), V[:, 0].max(); wid.append(x1-x0); cx, cz = (i % COLS-(COLS-1)/2)*CELL/PXU, ((ROWS-1)/2-i//COLS)*CELL/PXU
    P = np.stack([V[:, 0]-(x0+x1)/2+cx, -V[:, 2], V[:, 1]-.35*SIZE+cz], 1); mesh(f"L{i}", P, F, np.tile(col, (len(P), 1)), YARN())
    A, B_, C_ = P[F[:, 0]], P[F[:, 1]], P[F[:, 2]]; N = np.cross(B_-A, C_-A); ar = np.linalg.norm(N, axis=1); n = int(1500+9000*wid[-1]); q = g.choice(len(F), n, p=ar/ar.sum()); r1, r2 = np.sqrt(g.random(n))[:, None], g.random(n)[:, None]; R0 = A[q]*(1-r1)+B_[q]*r1*(1-r2)+C_[q]*r1*r2; hairs(f"h{i}", R0, N[q]/np.maximum(ar[q], 1e-9)[:, None]+g.normal(0, .5, (n, 3)), g.uniform(.018, .045, n), np.clip(col*g.uniform(.8, 1.15, (n, 1)), 0, 1), .003)
shoot("/tmp/ui_letters.png")
im = cv2.imread("/tmp/ui_letters.png", -1); cv2.imwrite("../../assets/woolly/ui_letters.png", im); print("DONE", im.shape, "max width", max(wid))
print("TABLE", "{" + ", ".join('"%s": %.2f' % (c, w+.05) for c, w in zip(CHARS, wid)) + "}")
