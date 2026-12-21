import bpy, math
from mathutils import Vector, Euler
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
root = bpy.data.objects.new("Tigey", None); sc.collection.objects.link(root)

def knit(name, rgb, scale=38.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; n = nt.nodes; l = nt.links
    bsdf = n["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*rgb, 1)
    bsdf.inputs["Roughness"].default_value = 0.95
    bsdf.inputs["Sheen Weight"].default_value = 0.08
    tc = n.new("ShaderNodeTexCoord"); mp = n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (scale, scale, scale * 0.8)
    br = n.new("ShaderNodeTexBrick"); br.offset = 0.5
    br.inputs["Mortar Size"].default_value = 0.08; br.inputs["Brick Width"].default_value = 0.5; br.inputs["Row Height"].default_value = 0.6
    br.inputs["Color1"].default_value = (1,1,1,1); br.inputs["Color2"].default_value = (0.8,0.8,0.8,1); br.inputs["Mortar"].default_value = (0,0,0,1)
    bump = n.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 1.0; bump.inputs["Distance"].default_value = 0.02
    l.new(tc.outputs["Object"], mp.inputs["Vector"]); l.new(mp.outputs["Vector"], br.inputs["Vector"])
    l.new(br.outputs["Fac"], bump.inputs["Height"]); l.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    mix = n.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"; mix.inputs["Factor"].default_value = 0.35
    mix.inputs["A"].default_value = (*rgb, 1); l.new(br.outputs["Color"], mix.inputs["B"]); l.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
    return m

ORANGE = knit("orange", (0.86, 0.36, 0.02))
CREAM = knit("cream", (0.80, 0.72, 0.56))
BLACK = knit("black", (0.015, 0.015, 0.02))
BEAD = bpy.data.materials.new("bead"); BEAD.use_nodes = True
BEAD.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.01, 0.01, 0.01, 1)
BEAD.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.35

def blob(loc, scale, mat, rot=(0, 0, 0), seg=40):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2, location=loc, rotation=rot)
    o = bpy.context.object; o.scale = scale; o.data.materials.append(mat)
    bpy.ops.object.shade_smooth(); o.parent = root; return o

def rod(a, b, r, mat):
    a, b = Vector(a), Vector(b); d = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=r, depth=d.length, location=(a + b) / 2)
    o = bpy.context.object; o.rotation_euler = d.to_track_quat("Z", "Y").to_euler(); o.data.materials.append(mat); o.parent = root; return o

Z = 0.6
# legs (long, thin, floppy) + one black-tipped foot
for sx in (-1, 1):
    blob((sx * 0.24, 0, Z + 0.05), (0.15, 0.14, 0.62), ORANGE)
    for k in (-0.38, -0.08, 0.22):
        f = math.sqrt(1 - (k / 0.62) ** 2)
        blob((sx * 0.24, 0, Z + 0.05 + k), (0.15 * f + 0.008, 0.14 * f + 0.008, 0.075), BLACK)
blob((0.24, 0, Z - 0.48), (0.152, 0.142, 0.14), BLACK)
# flat sock-toy body + cream belly panel + side stripes
blob((0, 0, Z + 0.95), (0.55, 0.3, 0.72), ORANGE)
blob((0, -0.2, Z + 0.9), (0.38, 0.14, 0.55), CREAM)
for sx in (-1, 1):
    for k in range(3):
        blob((sx * 0.45, -0.05, Z + 0.62 + k * 0.28), (0.1, 0.2, 0.06), BLACK)
# arms: long thin, hanging slightly out, with knitted-in stripe bands
for sx in (-1, 1):
    a = -sx * 0.3
    axis = Vector((-math.sin(a), 0, -math.cos(a)))   # points down the arm
    c = Vector((sx * 0.68, 0, Z + 1.15))
    blob(c, (0.12, 0.12, 0.55), ORANGE, rot=(0, a, 0))
    for k in (-0.2, 0.08, 0.34):
        f = math.sqrt(1 - (k / 0.55) ** 2)
        blob(c + axis * k, (0.12 * f + 0.008, 0.12 * f + 0.008, 0.07), BLACK, rot=(0, a, 0))
# head: wide rounded, cream muzzle, round ears with cream insides
H = Z + 2.0
blob((0, 0, H), (0.6, 0.42, 0.55), ORANGE)
blob((0, -0.26, H - 0.12), (0.44, 0.2, 0.34), CREAM)
for sx in (-1, 1):
    blob((sx * 0.5, 0.02, H + 0.38), (0.19, 0.08, 0.19), ORANGE)
    blob((sx * 0.5, -0.05, H + 0.38), (0.12, 0.04, 0.12), CREAM)
    blob((sx * 0.2, -0.38, H + 0.2), (0.045, 0.03, 0.05), BEAD, seg=16)          # embroidered eyes
    rod((sx * 0.13, -0.38, H + 0.3), (sx * 0.27, -0.36, H + 0.33), 0.012, BLACK)   # brows
    for dz, ang in ((0.02, 0.15), (-0.04, 0.0), (-0.1, -0.15)):                     # whiskers
        rod((sx * 0.1, -0.46, H - 0.08 + dz), (sx * 0.42, -0.4, H - 0.08 + dz + ang * 0.6), 0.008, BLACK)
    rod((0, -0.47, H - 0.2), (sx * 0.08, -0.46, H - 0.24), 0.011, BLACK)            # "w" smile
    rod((sx * 0.08, -0.46, H - 0.24), (sx * 0.15, -0.45, H - 0.19), 0.011, BLACK)
blob((0, -0.45, H - 0.05), (0.08, 0.05, 0.06), BLACK, seg=20)                       # nose
rod((0, -0.47, H - 0.1), (0, -0.47, H - 0.2), 0.011, BLACK)
# head stripes (forehead chevrons, like the photo's back/top)
for sx in (-1, 1):
    blob((sx * 0.12, -0.3, H + 0.42), (0.06, 0.03, 0.02), BLACK, rot=(0, sx * 0.5, 0))

# lights, camera, render
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.5, 0.52, 0.58, 1)
w.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.6
for loc, e, s in (((-3, -4, 5), 450, 3), ((4, -3, 2), 120, 3), ((0, 4, 4), 160, 3)):
    ld = bpy.data.lights.new("L", "AREA"); ld.energy = e; ld.size = s
    lo = bpy.data.objects.new("L", ld); lo.location = loc; sc.collection.objects.link(lo)
    lo.rotation_euler = (Vector((0, 0, 1.5)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
cd = bpy.data.cameras.new("C"); cd.type = "ORTHO"; cd.ortho_scale = 3.6
cam = bpy.data.objects.new("C", cd); cam.location = (0, -10, 1.55); cam.rotation_euler = (math.pi / 2, 0, 0)
sc.collection.objects.link(cam); sc.camera = cam
sc.view_settings.view_transform = "Standard"; sc.render.engine = "CYCLES"; sc.cycles.device = "CPU"; sc.cycles.samples = 24; sc.cycles.use_denoising = True
sc.render.resolution_x, sc.render.resolution_y = 360, 460; sc.render.film_transparent = True
for i, (name, ang) in enumerate((("front", 0), ("right", 90), ("back", 180), ("left", 270))):
    root.rotation_euler = (0, 0, math.radians(ang))
    sc.render.filepath = f"/tmp/tigey3d/{name}.png"
    bpy.ops.render.render(write_still=True)
    print("rendered", name, flush=True)
bpy.ops.wm.save_as_mainfile(filepath="/tmp/tigey3d/tigey.blend")
