"""The city under the city, for whoever goes down a well in Naples: a cut through the street with vaults in the tufa, two shafts, a cistern.
Not a model but two pictures of the same view, colour and which way each spot faces, so that the game can carry a lantern through it.
blender -b --factory-startup --python-exit-code 1 --python tools/blender/under.py -- <output folder> [width]"""
import bpy, bmesh, math, random, sys
from mathutils import Vector
args = sys.argv[sys.argv.index("--") + 1:]; OUT = args[0]; WIDE = int(args[1]) if len(args) > 1 else 1536
random.seed(4)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
STREET = 4.0; DEEP = 2.6; LOW = -0.75
BAYS = [(-7.4, -4.3, 1.55, 0.95), (-4.3, -0.9, 1.35, 1.15), (-0.9, 3.3, 1.55, 1.75), (3.3, 7.4, 1.45, 0.95)]      # from, to, where the arch starts, how far it rises
SHAFTS = [(-6.95, -5.85), (5.85, 6.95)]
POOL = (-0.35, 2.75)

def ceiling(x):
    if any(a < x < b for a, b in SHAFTS): return None                       # open to the street
    for a, b, spring, rise in BAYS:
        if a <= x <= b:
            k = (x - (a + b) / 2) / ((b - a) / 2)
            return spring + rise * math.sqrt(max(0.0, 1 - k * k))
    return 0.0
def ground(x): return -0.62 if POOL[0] < x < POOL[1] else 0.0

# ---------------------------------------------------------------- what things are made of
MATS = []
def material(name, colour, colour2, scale=2.0, bump=0.3, rough=6.0, cut=False, stretch=(1, 1, 1)):
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); L = t.links.new; N = t.nodes.new
    geo = N("ShaderNodeNewGeometry"); mp = N("ShaderNodeMapping"); mp.inputs["Scale"].default_value = stretch; L(geo.outputs["Position"], mp.inputs["Vector"])
    n1 = N("ShaderNodeTexNoise"); n1.inputs["Scale"].default_value = scale; n1.inputs["Detail"].default_value = 5; L(mp.outputs[0], n1.inputs["Vector"])
    ramp = N("ShaderNodeMapRange"); ramp.inputs[1].default_value = 0.35; ramp.inputs[2].default_value = 0.68; L(n1.outputs[0], ramp.inputs[0])
    mix = N("ShaderNodeMix"); mix.data_type = "RGBA"; mix.inputs[6].default_value = (*colour, 1); mix.inputs[7].default_value = (*colour2, 1); L(ramp.outputs[0], mix.inputs[0])
    n2 = N("ShaderNodeTexNoise"); n2.inputs["Scale"].default_value = rough * 3; n2.inputs["Detail"].default_value = 3; L(mp.outputs[0], n2.inputs["Vector"])
    height = n2.outputs[0]; col = mix.outputs[2]
    if cut:                                                               # the marks of the pickaxe, and pores
        w = N("ShaderNodeTexWave"); w.wave_type = "BANDS"; w.bands_direction = "DIAGONAL"; w.inputs["Scale"].default_value = 1.7; w.inputs["Distortion"].default_value = 9.0; w.inputs["Detail"].default_value = 1.5; L(geo.outputs["Position"], w.inputs["Vector"])
        v = N("ShaderNodeTexVoronoi"); v.inputs["Scale"].default_value = 9.0; L(geo.outputs["Position"], v.inputs["Vector"])
        p = N("ShaderNodeMapRange"); p.inputs[1].default_value = 0.10; p.inputs[2].default_value = 0.24; L(v.outputs[0], p.inputs[0])
        a = N("ShaderNodeMath"); a.operation = "MULTIPLY_ADD"; L(w.outputs[1], a.inputs[0]); a.inputs[1].default_value = 0.42; L(n2.outputs[0], a.inputs[2])
        b = N("ShaderNodeMath"); b.operation = "MULTIPLY_ADD"; L(p.outputs[0], b.inputs[0]); b.inputs[1].default_value = 0.45; L(a.outputs[0], b.inputs[2]); height = b.outputs[0]
        dark = N("ShaderNodeMix"); dark.data_type = "RGBA"; dark.blend_type = "MULTIPLY"; dark.inputs[0].default_value = 0.40; L(col, dark.inputs[6]); L(p.outputs[0], dark.inputs[7]); col = dark.outputs[2]
        # where the picture is cut open the ground is plain and dark, so that the way through it stands out
        sep = N("ShaderNodeSeparateXYZ"); L(geo.outputs["Position"], sep.inputs[0]); front = N("ShaderNodeMapRange"); front.inputs[1].default_value = 0.20; front.inputs[2].default_value = 0.13; L(sep.outputs[1], front.inputs[0])
        soil = N("ShaderNodeMix"); soil.data_type = "RGBA"; soil.inputs[6].default_value = (0.085, 0.052, 0.030, 1); soil.inputs[7].default_value = (0.150, 0.098, 0.055, 1); L(ramp.outputs[0], soil.inputs[0])
        both = N("ShaderNodeMix"); both.data_type = "RGBA"; L(front.outputs[0], both.inputs[0]); L(col, both.inputs[6]); L(soil.outputs[2], both.inputs[7]); col = both.outputs[2]
    bm = N("ShaderNodeBump"); bm.inputs["Strength"].default_value = bump; bm.inputs["Distance"].default_value = 0.06; L(height, bm.inputs["Height"])
    d = N("ShaderNodeBsdfDiffuse"); L(col, d.inputs[0]); L(bm.outputs[0], d.inputs["Normal"])
    s = N("ShaderNodeSeparateXYZ"); L(bm.outputs[0], s.inputs[0]); parts = []
    for i, sign in ((0, 0.5), (2, 0.5), (1, -0.5)):
        q = N("ShaderNodeMath"); q.operation = "MULTIPLY_ADD"; L(s.outputs[i], q.inputs[0]); q.inputs[1].default_value = sign; q.inputs[2].default_value = 0.5; parts.append(q)
    c = N("ShaderNodeCombineXYZ"); [L(q.outputs[0], c.inputs[i]) for i, q in enumerate(parts)]
    e = N("ShaderNodeEmission"); L(c.outputs[0], e.inputs[0]); o = N("ShaderNodeOutputMaterial"); MATS.append((t, d, e, o)); return m
def show(what):
    for t, d, e, o in MATS: t.links.new((d if what == "colour" else e).outputs[0], o.inputs[0])

TUFA = material("tufa", (0.50, 0.335, 0.150), (0.66, 0.480, 0.250), 0.8, 0.55, cut=True)
STONE = material("stone", (0.16, 0.15, 0.15), (0.26, 0.24, 0.23), 3.0, 0.3)
CLAY = material("clay", (0.46, 0.165, 0.070), (0.60, 0.255, 0.120), 3.0, 0.2)
WOOD = material("wood", (0.20, 0.105, 0.045), (0.33, 0.190, 0.090), 2.0, 0.5, stretch=(1, 6, 6))
IRON = material("iron", (0.070, 0.055, 0.050), (0.20, 0.080, 0.035), 5.0, 0.3)
ROPE = material("rope", (0.42, 0.32, 0.18), (0.52, 0.42, 0.26), 9.0, 0.3)
WATER = material("water", (0.020, 0.130, 0.140), (0.045, 0.210, 0.205), 1.6, 0.10, 0.8, stretch=(1, 1, 1))

def put(name, bm, mat, smooth=True):
    me = bpy.data.meshes.new(name); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); ob = bpy.data.objects.new(name, me); scene.collection.objects.link(ob); me.materials.append(mat)
    for f in me.polygons: f.use_smooth = smooth
    return ob
def box(name, at, size, mat, turn=(0, 0, 0), soft=0.02):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0); bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    if soft: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(soft, min(size) * 0.4), segments=2, affect="EDGES")
    ob = put(name, bm, mat, False); ob.location = at; ob.rotation_euler = turn; return ob
def turned(name, at, rows, mat, turn=(0, 0, 0), seg=28):
    bm = bmesh.new(); rings = [[bm.verts.new((r * math.cos(a * math.tau / seg), r * math.sin(a * math.tau / seg), z)) for a in range(seg)] for z, r in rows]
    for a, b in zip(rings, rings[1:]):
        for i in range(seg): bm.faces.new((a[i], a[(i + 1) % seg], b[(i + 1) % seg], b[i]))
    ob = put(name, bm, mat); ob.location = at; ob.rotation_euler = turn; return ob
def tube(name, pts, r, mat):
    cu = bpy.data.curves.new(name, "CURVE"); cu.dimensions = "3D"; cu.bevel_depth = r; cu.bevel_resolution = 3; sp = cu.splines.new("POLY"); sp.points.add(len(pts) - 1)
    for p, q in zip(sp.points, pts): p.co = (*q, 1)
    ob = bpy.data.objects.new(name, cu); scene.collection.objects.link(ob); cu.materials.append(mat); return ob
def rough(ob, size, much):
    m = ob.modifiers.new("r", "REMESH"); m.mode = "VOXEL"; m.voxel_size = size
    for k, (scale, amount) in enumerate(((1.1, much), (0.28, much * 0.45))):
        tex = bpy.data.textures.new(ob.name + str(k), "CLOUDS"); tex.noise_scale = scale; d = ob.modifiers.new("d", "DISPLACE"); d.texture = tex; d.strength = amount; d.mid_level = 0.5; d.texture_coords = "GLOBAL"

# ---------------------------------------------------------------- the ground, cut open
bm = bmesh.new(); step = 0.05; xs = [-8.3 + i * step for i in range(int(16.6 / step) + 1)]
def prism(x0, x1, a0, a1, b0, b1, y0=0.0, y1=DEEP):
    v = [bm.verts.new((x, y, z)) for y in (y0, y1) for x, z in ((x0, a0), (x1, a1), (x1, b1), (x0, b0))]
    for f in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)): bm.faces.new([v[i] for i in f])
for x0, x1 in zip(xs, xs[1:]):
    mid = (x0 + x1) / 2; top = ceiling(mid); inside = -7.4 < mid < 7.4
    if not inside: prism(x0, x1 + 0.002, LOW - 0.3, LOW - 0.3, STREET, STREET); continue
    prism(x0, x1 + 0.002, LOW - 0.3, LOW - 0.3, ground(mid), ground(mid))
    if top is not None: prism(x0, x1 + 0.002, ceiling(x0) or top, ceiling(x1) or top, STREET, STREET)
rough(put("ground", bm, TUFA), 0.045, 0.16)
wall = box("wall", (0, DEEP + 0.6, 1.6), (16.6, 1.3, 5.4), TUFA, soft=0)
def niche(x, z, w, h, deep=0.55):
    bm = bmesh.new(); pts = [(-w / 2, 0), (w / 2, 0)] + [(math.cos(a * math.pi / 12) * w / 2, h - w / 2 + math.sin(a * math.pi / 12) * w / 2) for a in range(13)]
    v = [[bm.verts.new((px, y, pz)) for px, pz in pts] for y in (-0.5, deep)]; bm.faces.new(v[0][::-1]); bm.faces.new(v[1])
    for i in range(len(pts)): j = (i + 1) % len(pts); bm.faces.new((v[0][i], v[0][j], v[1][j], v[1][i]))
    ob = put("hole", bm, TUFA); ob.location = (x, DEEP, z); ob.hide_render = True; m = wall.modifiers.new("b", "BOOLEAN"); m.operation = "DIFFERENCE"; m.object = ob; m.solver = "EXACT"
for n in ((-3.55, 0.75, 0.62, 0.95), (-2.6, 0.0, 0.95, 1.75, 0.62), (-1.65, 0.75, 0.62, 0.95), (1.2, 0.35, 1.7, 2.15, 0.62), (4.0, 0.7, 0.55, 0.85), (4.85, 0.7, 0.55, 0.85), (5.35, 1.0, 0.01, 0.02)): niche(*n)
rough(wall, 0.045, 0.10)
# the street above: cobbles, seen from the side
x = -8.2
while x < 8.2:
    w = random.uniform(0.26, 0.44)
    if not any(a - 0.05 < x + w / 2 < b + 0.05 for a, b in SHAFTS):
        for y in (0.14, 0.52, 0.92): box("cobble", (x + w / 2, y, STREET + 0.02 + random.uniform(-0.02, 0.03)), (w - 0.035, 0.36, 0.24), STONE, soft=0.06)
    x += w
# stones in the soil
for i in range(46):
    x = random.uniform(-8, 8); z = random.uniform(2.9, 3.75); top = ceiling(x)
    if (top is None or z < top + 0.25) and -7.6 < x < 7.6: continue
    r = random.uniform(0.05, 0.13); bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r); bmesh.ops.scale(bm, vec=(1.4, 0.6, 1), verts=bm.verts); put("pebble", bm, STONE).location = (x, 0.0, z)

# ---------------------------------------------------------------- what people left down here
for a, b in SHAFTS:
    m = (a + b) / 2
    for s in (-0.19, 0.19): tube("ladder", [(m + s, 1.9, 0.02), (m + s, 1.9, STREET + 0.05)], 0.028, IRON)
    for i in range(15): tube("rung", [(m - 0.19, 1.9, 0.22 + i * 0.27), (m + 0.19, 1.9, 0.22 + i * 0.27)], 0.022, IRON)
    box("kerb", (a - 0.10, 0.55, STREET + 0.10), (0.22, 1.1, 0.34), STONE, soft=0.05); box("kerb", (b + 0.10, 0.55, STREET + 0.10), (0.22, 1.1, 0.34), STONE, soft=0.05)
JAR = [(0.0, 0.03), (0.06, 0.055), (0.25, 0.15), (0.46, 0.195), (0.62, 0.17), (0.74, 0.075), (0.90, 0.062), (0.94, 0.090), (0.98, 0.085), (0.97, 0.05), (0.7, 0.045)]
def jar(x, y, z, k=1.0, turn=(0, 0, 0)):
    ob = turned("jar", (x, y, z), [(h * k, r * k) for h, r in JAR], CLAY, turn)
    for s in (-1, 1):
        h = tube("ear", [(s * r * k, 0, q * k) for r, q in ((0.07, 0.87), (0.15, 0.86), (0.19, 0.76), (0.16, 0.63))], 0.018 * k, CLAY); h.parent = ob
for j in ((-3.55, 2.85, 0.80, 0.80), (-1.65, 2.85, 0.80, 0.72), (-4.35, 2.2, 0.0, 1.25, (0, 0.13, 0.4)), (-4.02, 2.32, 0.0, 1.0, (0, -0.10, 1.0)), (4.0, 2.85, 0.76, 0.66), (4.85, 2.85, 0.76, 0.66), (3.55, 1.95, 0.17, 1.15, (0, 1.50, 0.3))): jar(*j)
for x, y, z, s, t in ((4.35, 2.2, 0.24, 0.48, 0.2), (4.95, 2.25, 0.22, 0.44, -0.3), (4.62, 2.2, 0.67, 0.40, 0.5)):
    box("crate", (x, y, z), (s, s, s), WOOD, (0, 0, t))
    for k in (-0.3, 0.0, 0.3): box("slat", (x - math.sin(-t) * 0.0, y - s * 0.52, z + k * s), (s * 1.04, 0.03, s * 0.24), WOOD, (0, 0, t * 0.15), 0.008)
turned("barrel", (-7.05, 2.1, 0.0), [(0.0, 0.0), (0.0, 0.22), (0.2, 0.27), (0.42, 0.285), (0.64, 0.27), (0.84, 0.22), (0.84, 0.0)], WOOD)
for z in (0.12, 0.30, 0.54, 0.72): turned("hoop", (-7.05, 2.1, z), [(-0.02, 0.268), (-0.02, 0.292), (0.02, 0.292), (0.02, 0.268)], IRON)
# the cistern: water, planks across, a bucket on a rope from a hole in the vault
water = box("water", ((POOL[0] + POOL[1]) / 2, DEEP / 2 + 0.05, -0.27), (POOL[1] - POOL[0] + 0.3, DEEP - 0.02, 0.2), WATER, soft=0)
for y in (0.95, 1.28, 1.60): box("plank", ((POOL[0] + POOL[1]) / 2, y, 0.035), (POOL[1] - POOL[0] + 0.9, 0.29, 0.07), WOOD, (0, 0, random.uniform(-0.01, 0.01)), 0.01)
tube("line", [(2.25, 1.95, 3.4), (2.25, 1.95, 1.33)], 0.014, ROPE)
turned("bucket", (2.25, 1.95, 0.98), [(0.0, 0.0), (0.0, 0.10), (0.26, 0.145), (0.26, 0.125), (0.05, 0.09), (0.05, 0.0)], IRON)
tube("grip", [(2.25 + 0.14 * math.cos(a * math.pi / 8), 1.95, 1.23 + 0.12 * math.sin(a * math.pi / 8)) for a in range(9)], 0.010, IRON)
for x in (-5.2, -0.75, 3.05): box("step", (x, 1.7, 0.05), (0.42, 0.7, 0.10), STONE, soft=0.03)

# ---------------------------------------------------------------- two pictures
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scene.collection.objects.link(cam); scene.camera = cam
cam.data.type = "PERSP"; cam.data.lens_unit = "FOV"; cam.data.angle = math.radians(26); cam.location = (0, -34.6, 1.62); cam.rotation_euler = (math.radians(90), 0, 0)
scene.render.resolution_x = WIDE; scene.render.resolution_y = WIDE * 340 // 1024; scene.render.film_transparent = True
scene.render.engine = "CYCLES"; scene.cycles.device = "CPU"; scene.cycles.use_denoising = False
world = bpy.data.worlds.new("w"); world.use_nodes = True; world.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); world.node_tree.nodes["Background"].inputs[1].default_value = 1.25; scene.world = world
scene.render.image_settings.file_format = "WEBP"; scene.render.image_settings.color_mode = "RGBA"; scene.render.image_settings.quality = 88
for what, how, samples in (("colour", "Standard", 96), ("faces", "Raw", 24)):
    show(what); scene.view_settings.view_transform = how; scene.cycles.samples = samples; scene.render.filepath = "%s/under_%s.webp" % (OUT, what); bpy.ops.render.render(write_still=True)
print("built under")
