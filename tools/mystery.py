"""The 8-bit mystery look: a 3D yard drawn at 480 by 270 in flat inks, with sprites that always face the camera.
Blender only says what is where, how far off and how lit; the colours come afterwards, so that one picture can be had in any scheme."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from stage import *
W8, H8 = 480, 270; OUT = os.path.join(ROOT, 'concepts', 'mystery'); IDS = ['']; MATS = {}
BAY = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + 1 / 32
def bay(h, w): return np.tile(BAY, (h // 4 + 1, w // 4 + 1))[:h, :w]
def idm(n):
    if n in MATS: return MATS[n]
    IDS.append(n); m = MATS[n] = bpy.data.materials.new('ID_' + n); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); N = t.nodes.new; out = N('ShaderNodeOutputMaterial'); out.name = 'O'; e = N('ShaderNodeEmission'); e.name = 'E'; d = N('ShaderNodeBsdfDiffuse'); d.name = 'D'; d.inputs[0].default_value = (1, 1, 1, 1)
    c = N('ShaderNodeCombineXYZ'); c.inputs[0].default_value = len(IDS) - 1; z = N('ShaderNodeCameraData'); t.links.new(z.outputs[1], c.inputs[1]); g = N('ShaderNodeNewGeometry'); v = N('ShaderNodeVectorMath'); v.operation = 'DOT_PRODUCT'; v.inputs[1].default_value = (.36, .48, .8); t.links.new(g.outputs['Normal'], v.inputs[0]); t.links.new(v.outputs['Value'], c.inputs[2]); t.links.new(c.outputs[0], e.inputs[0]); return m
class Any(dict):
    def __contains__(s, k): return True
    def __getitem__(s, k): return idm(k)
ANY = Any(); mk_ = lambda s, name='x', loc=(0, 0, 0), rot=(0, 0, 0): shape(s, name, ANY, loc, rot)
def idify(o, swap={}):
    for c in family(o):
        if c.type == 'MESH':
            for s in c.material_slots: n = s.material.name.split('.')[0].replace('ID_', ''); s.material = idm(swap.get(n, n))
    return o
def shoot(w, h, mode, samples):
    sc = bpy.context.scene
    for m in MATS.values(): t = m.node_tree; t.links.new(t.nodes[mode].outputs[0], t.nodes['O'].inputs[0])
    r = sc.render; r.resolution_x, r.resolution_y = w, h; r.film_transparent = True; r.filter_size = .01 if mode == 'E' else 1.; sc.eevee.taa_render_samples = samples; sc.eevee.use_raytracing = False; r.image_settings.file_format = 'OPEN_EXR'; r.image_settings.color_depth = '32'; r.image_settings.color_mode = 'RGBA'; p = os.path.join(bpy.app.tempdir, 'p_%s.exr' % mode); r.filepath = p; bpy.ops.render.render(write_still=True); return pixels(p)
# The yard ------------------------------------------------------------------------------------------
def suitcase(s, w, d, h, loc, yaw, col):
    R = Matrix.Rotation(math.radians(yaw), 4, 'Z'); p = lambda a, b, c: tuple(Vector(loc) + (R @ Vector((a, b, c)))); r = (0, 0, yaw); s.box((w, d, h), loc, col, .06, r)
    for k in (-.28, .28): s.box((.16, d + .08, h + .08), p(w * k, 0, 0), 'leatherdark', .02, r)
    s.box((.5, d + .2, .12), p(0, 0, h * .1), 'brass', .02, r)
def fir(s, x, y, z, h, r, n=6):
    s.cyl(r * .13, h * .3, (x, y, z + h * .15), 'trunk', seg=6, bevel=0)
    for i in range(n): t = i / n; s.cyl(r * (1 - t * .82), h * .34, (x, y, z + h * (.22 + t * .72) + h * .05), 'tree', r2=r * .06, seg=7, bevel=0, rot=(0, 0, i * 37))
def deck(s, x, y, z, w, d, yaw=0, n=None, th=.28):
    R = Matrix.Rotation(math.radians(yaw), 4, 'Z'); n = n or int(w / .5)
    for i in range(n): u = -w / 2 + (i + .5) * w / n; v = R @ Vector((u, 0, 0)); s.box((w / n - .04, d, th), (x + v.x, y + v.y, z - th / 2), 'plank', .02, (0, 0, yaw))
    s.box((w + .1, d - .3, .2), (x, y, z - th - .08), 'beam', .02, (0, 0, yaw))
LAMPS = []; CAR = (-9.5, -1.0, 7.4), (10.4, 5.2, 8.2)
def car_at(t): a, b = Vector(CAR[0]), Vector(CAR[1]); p = a.lerp(b, t); p.z -= 1.5 * math.sin(math.pi * t); return p
def yard(car=.42, spin=24):
    random.seed(9); s = Shape(); R = [(17.5 + 1.2 * math.sin(3 * a) + .8 * math.sin(7 * a + 1)) for a in np.linspace(0, math.tau, 48, endpoint=False)]
    s.prism([(r * math.cos(i * math.tau / 48), -r * math.sin(i * math.tau / 48)) for i, r in enumerate(R)], .9, (0, 4, -.45), 'ground', .12, (90, 0, 0)); mk_(s, 'Ground')
    s = Shape(); b = bmesh.new(); rows = [[b.verts.new((r * k * math.cos(i * math.tau / 48) * random.uniform(.94, 1.05), 4 + r * k * math.sin(i * math.tau / 48) * random.uniform(.94, 1.05), z)) for i, r in enumerate(R)] for k, z in ((.99, -.7), (.95, -2.4), (.8, -4.6), (.62, -8), (.5, -14))]
    for p, q in zip(rows, rows[1:]):
        for i in range(48): b.faces.new((p[i], p[(i + 1) % 48], q[(i + 1) % 48], q[i]))
    s._take(b, 'rock', (0, 0, 0), None, 0, 1); mk_(s, 'Cliff')
    s = Shape()   # gravel marks, sleepers and rails that run to the turntable
    for i in range(90): a, r = random.uniform(0, 6.28), random.uniform(6, 16.5); s.box((random.uniform(.15, .4), .16, .1), (r * math.cos(a), 4 + r * math.sin(a), .03), 'stone', .03, (0, 0, random.uniform(0, 90)))
    for a in (90, 200, 318):
        c, q = math.cos(math.radians(a)), math.sin(math.radians(a))
        for r in np.arange(6.0, 16.6, .85): s.box((.36, 2.5, .14), (r * c, 4 + r * q, .05), 'beam', .02, (0, 0, a))
        for o in (-.78, .78): s.box((10.8, .16, .2), (11.2 * c - o * q, 4 + 11.2 * q + o * c, .18), 'metal', .03, (0, 0, a))
    mk_(s, 'Rails'); s = Shape(); s.ring(5.5, .24, (0, 4, .1), 'metal', seg=48); s.cyl(5.3, .1, (0, 4, .02), 'pit', seg=48); mk_(s, 'Pit'); s = Shape(); s.box((10.4, 3.0, .3), (0, 0, .2), 'beam', .04)
    for i in range(20): s.box((.44, 3.3, .14), (-4.95 + i * .52, 0, .4), 'plank' if i % 2 else 'plank2', .02)
    for o in (-.78, .78): s.box((10.4, .18, .2), (0, o, .56), 'metal', .03)
    for x in (-4.9, 4.9): s.box((.3, 3.3, .3), (x, 0, .56), 'hazard', .03)
    mk_(s, 'Table', (0, 4, 0), (0, 0, spin))
    # The water tower, with a walk round it
    s = Shape(); X, Y = CAR[0][:2]
    for a in range(45, 405, 90): c, q = math.cos(math.radians(a)), math.sin(math.radians(a)); s.box((.34, .34, 5.7), (X + 2.0 * c, Y + 2.0 * q, 2.85), 'beam', .04, (0, 0, a))
    for z, k in ((1.4, 1), (4.0, -1)):
        for a in range(0, 360, 90): c, q = math.cos(math.radians(a)), math.sin(math.radians(a)); s.box((.12, 3.7, .2), (X + 1.45 * c, Y + 1.45 * q, z), 'beam', .02, (k * 34, 0, a))
    for i in range(18): a = i * 20; c, q = math.cos(math.radians(a)), math.sin(math.radians(a)); s.box((1.5, 1.06, .22), (X + 2.55 * c, Y + 2.55 * q, 5.72), 'plank' if i % 2 else 'plank2', .03, (0, 0, a))
    s.cyl(1.9, 3.0, (X, Y, 7.3), 'tank', seg=16, bevel=.05); [s.ring(1.92, .07, (X, Y, z), 'metal', seg=20, around=5) for z in (6.3, 7.3, 8.3)]; s.cyl(2.35, 1.6, (X, Y, 9.6), 'roof', r2=.1, seg=12, bevel=0); s.ball(.2, (X, Y, 10.5), 'brass'); mk_(s, 'Tower')
    # The signal box and its mast
    s = Shape(); X, Y = CAR[1][:2]; s.box((3.3, 3.3, 3.6), (X, Y, 1.8), 'brick', .05)
    for k in range(6):
        for j in range(5): s.box((.55, 3.36, .22), (X - 1.3 + j * .66 + .16 * (k % 2), Y, .4 + k * .58), 'brick2', .02)
    s.box((3.7, 3.7, 1.9), (X, Y, 4.5), 'wall', .06); s.box((3.0, 3.8, 1.05), (X, Y, 4.65), 'window', .02); s.box((3.8, 3.0, 1.05), (X, Y, 4.65), 'window', .02)
    for u in (-1.5, -.5, .5, 1.5): s.box((.13, 3.9, 1.1), (X + u, Y, 4.65), 'wall', .01); s.box((3.9, .13, 1.1), (X, Y + u, 4.65), 'wall', .01)
    deck(s, X, Y, 5.95, 4.9, 4.9); s.box((5.1, 5.1, .2), (X, Y, 5.5), 'roof', .05); s.cyl(.12, 7.5, (X + 3.3, Y - 2.4, 3.7), 'metal', seg=8)
    for z, c, a in ((7.0, 'lamp', 28), (5.6, 'eyebad', -8)): s.box((1.7, .12, .4), (X + 2.6, Y - 2.5, z), 'hazard', .02, (0, a, 0)); s.ball(.24, (X + 3.35, Y - 2.65, z), c, seg=10)
    mk_(s, 'Signal')
    # Boxcars, one on another
    s = Shape()
    for x, y, z, yaw, c in ((6.6, -5.6, .55, 12, 'car1'), (7.3, -5.3, 3.35, -4, 'car2')):
        R_ = Matrix.Rotation(math.radians(yaw), 4, 'Z'); p = lambda a, b, e: tuple(Vector((x, y, z)) + (R_ @ Vector((a, b, e)))); r = (0, 0, yaw); s.box((6.4, 2.7, 2.5), p(0, 0, 1.35), c, .06, r); [s.box((.14, 2.84, 2.5), p(u, 0, 1.35), 'beam', .02, r) for u in np.arange(-3, 3.1, 1.0)]; s.box((1.9, 2.9, 2.0), p(.5, 0, 1.25), 'door', .02, r); s.box((6.7, 3.0, .2), p(0, 0, 2.7), 'metal', .04, r)
        if z < 1: [s.cyl(.42, .3, p(a, b, -.1), 'pit', rot=(90, 0, yaw), seg=12) for a in (-2.3, -1.3, 1.3, 2.3) for b in (-1.2, 1.2)]
    mk_(s, 'Cars')
    # The office
    s = Shape(); s.box((12.5, 5, 4.2), (1.5, 16.4, 2.1), 'wall', .06); [s.box((12.6, 5.08, .07), (1.5, 16.4, z), 'beam', 0) for z in np.arange(.5, 4.2, .5)]
    s.prism([(-3.7, 0), (3.7, 0), (0, 2.5)], 14.2, (1.5, 16.4, 4.2), 'roof', .04, (0, 0, 90)); [s.box((14.3, .1, .16), (1.5, 16.4 - k * .74, 4.25 + (3.7 - k * .74) * 2.5 / 3.7), 'roof2', .01) for k in range(1, 5)]
    s.box((.9, .9, 2.4), (5.6, 16.6, 6.6), 'brick', .05); s.box((9.0, .3, 1.5), (1.5, 12.9, 5.6), 'beam', .05); s.box((8.7, .36, 1.2), (1.5, 12.86, 5.6), 'sign', .03); s.text('LOST PROPERTY', 1.12, (1.5, 12.62, 5.58), 'lamp', (90, 0, 0), .04, 'C:/Windows/Fonts/ariblk.ttf')
    for x, c in ((-3.2, 'window'), (-1.0, 'window'), (5.6, 'odd')): s.box((1.7, .2, 1.9), (x, 13.85, 2.3), 'beam', .03); s.box((1.4, .26, 1.6), (x, 13.83, 2.3), c, 0); s.box((.1, .3, 1.6), (x, 13.82, 2.3), 'beam', 0); s.box((1.4, .3, .1), (x, 13.82, 2.3), 'beam', 0)
    s.cyl(.34, .05, (5.6, 13.6, 2.05), 'black', rot=(90, 0, 0), seg=10); s.box((.8, .05, .8), (5.6, 13.6, 1.7), 'black', 0); s.box((1.1, .05, .12), (5.6, 13.6, 2.35), 'black', 0); s.box((.6, .05, .4), (5.6, 13.6, 2.6), 'black', 0); s.box((1.7, .2, 3), (2.2, 13.85, 1.5), 'door', .03); mk_(s, 'Office')
    # A telephone that is ringing
    s = Shape(); s.box((1.5, 1.5, .2), (-6.4, 11.6, .1), 'metal', .03); s.box((1.2, 1.2, 2.7), (-6.4, 11.6, 1.5), 'booth', .02); [s.box((.14, .14, 2.9), (-6.4 + x * .66, 11.6 + y * .66, 1.5), 'metal', .02) for x in (-1, 1) for y in (-1, 1)]; [s.box((1.42, 1.42, .1), (-6.4, 11.6, z), 'metal', .01) for z in (1.0, 2.0)]; s.box((1.6, 1.6, .4), (-6.4, 11.6, 3.05), 'sign', .05); s.box((.4, .1, .6), (-6.4, 10.95, 1.7), 'black', 0); mk_(s, 'Booth'); LAMPS.append((-6.4, 10.2, 1.8, 60))
    # Lost luggage to climb, and sacks of post to bounce on
    s = Shape(); C = ['coral', 'mustard', 'navy', 'teal', 'plum']
    for x, y, yaw, n in ((-5.2, -3.2, 14, 3), (-3.3, -2.0, -10, 1), (-13.4, 3.2, 30, 2), (3.4, -8.2, 8, 2), (12.4, 9.2, -20, 2), (-12.5, 9.5, 12, 4)): z = 0.; [suitcase(s, 2.3 - .2 * i, 1.7 - .1 * i, .9, (x + .12 * i, y, z + .45 + i * .9), yaw + 7 * (-1) ** i, C[(i + int(abs(x))) % 5]) for i in range(n)]
    mk_(s, 'Cases'); s = Shape(); [s.ball(1.0, (x, y, .4), 'cream', (1.25, 1.1, .55), seg=12) or s.box((.3, 1.2, .2), (x, y, .9), 'coral', .04, (0, 0, 30)) for x, y in ((-1.8, -7.2), (13.3, .4))]; mk_(s, 'Sacks')
    for x, y in ((-3.9, 11.2), (6.2, 10.6), (-13.8, -3.4), (2.0, -9.6), (14.2, -1.8)):
        s = Shape(); s.cyl(.1, 3.6, (x, y, 1.8), 'metal', seg=8); s.box((.6, .6, .7), (x, y, 3.85), 'lamp', .05); s.box((.8, .8, .16), (x, y, 4.28), 'metal', .03, top=(.5, .5)); mk_(s, 'Lamp'); LAMPS.append((x, y, 3.8, 90))
    # Poles and wires going off into the valley, and the cable with its car
    s = Shape(); P = [(-15.5 - i * 3.2, 10 + i * 11, -1 - i * 1.4) for i in range(6)]
    for x, y, z in P: s.cyl(.17, 11, (x, y, z + 4.5), 'beam', seg=6); [s.box((3.2 - k * .6, .2, .2), (x, y, z + 9.6 - k * .9), 'beam', .02) for k in (0, 1)]
    for (x0, y0, z0), (x1, y1, z1) in zip(P, P[1:]):
        for o in (-1.4, 1.4):
            for i in range(8): a, b_ = [Vector((x0 + o + (x1 - x0) * t, y0 + (y1 - y0) * t, z0 + 9.8 + (z1 - z0) * t - 1.3 * math.sin(math.pi * t))) for t in (i / 8, (i + 1) / 8)]; d = b_ - a; s._take(_rod(a, b_, .035), 'black', (0, 0, 0), None, 0, 1)
    for i in range(16): s._take(_rod(car_at(i / 16) + Vector((0, 0, 1.7)), car_at((i + 1) / 16) + Vector((0, 0, 1.7)), .06), 'black', (0, 0, 0), None, 0, 1)
    mk_(s, 'Wires'); c = car_at(car); s = Shape(); deck(s, 0, 0, 0, 3.0, 2.3, 0, 6); [s._take(_rod(Vector((x * 1.3, y * 1.0, 0)), Vector((0, 0, 1.65)), .05), 'metal', (0, 0, 0), None, 0, 1) for x in (-1, 1) for y in (-1, 1)]; s.box((.5, .3, .35), (0, 0, 1.68), 'hazard', .04); s.box((3.1, .1, .3), (0, -1.15, -.12), 'hazard', .02); mk_(s, 'Car', c - Vector((0, 0, 0)), (0, 0, 17))
    # Trees, near and far, on rocks that stand out of the fog; and a bridge the last train went over
    s = Shape()
    for x, y, h, r in ((-15.8, 7.5, 9, 2.4), (-16.2, 1, 7, 2.0), (15.6, 11.5, 10, 2.6), (10.6, 18.5, 12, 2.9), (-9.5, 18.6, 11, 2.7), (16.3, 5.4, 7, 1.9), (-5.2, 20.3, 13, 3.0)): fir(s, x, y, 0, h, r)
    mk_(s, 'Firs'); s = Shape(); r_ = random.Random(4)
    for x, y, top, r in ((-34, 30, 1, 7), (32, 34, 4, 8), (-52, 62, 7, 11), (12, 58, 2, 9), (50, 70, 9, 13), (-22, 84, 10, 14), (34, 96, 14, 15), (-44, 4, -2, 6), (44, 2, -1, 7), (-30, -30, -2, 7), (30, -28, 0, 7)):
        s.cyl(r * 1.25, 30, (x, y, top - 15), 'rock', r2=r, seg=9, bevel=0); s.cyl(r * 1.02, .8, (x, y, top), 'tree', seg=11, bevel=0)
        for i in range(8): a, q = r_.uniform(0, 6.28), r_.uniform(0, r * .8); fir(s, x + q * math.cos(a), y + q * math.sin(a), top, r_.uniform(6, 12), r_.uniform(1.8, 2.8), 4)
    mk_(s, 'Far'); s = Shape()
    for i in range(14): y = 23 + i * 7; x = -.6 * i; s.box((3.4, 7.1, .5), (x, y, -.3), 'beam', .02); [s.box((.45, .45, 22), (x + o, y, -11), 'beam', 0, (0, -o * 3, 0)) for o in (-1.5, 1.5)]; s.box((4, .4, .4), (x, y, -4), 'beam', 0); s.box((4.6, .4, .4), (x, y, -8.5), 'beam', 0)
    mk_(s, 'Bridge'); s = Shape(); s.box((600, 600, .1), (0, 100, -9), 'fog', 0); mk_(s, 'Fog')
def _rod(a, b, r):
    m = bmesh.new(); d = b - a; bmesh.ops.create_cone(m, cap_ends=True, segments=4, radius1=r, radius2=r, depth=d.length); m.transform(Matrix.Translation((a + b) / 2) @ d.to_track_quat('Z', 'Y').to_matrix().to_4x4()); return m
MOON = [math.radians(74), math.radians(13)]
def lights():
    a, e = math.radians(128), math.radians(44); d = Vector((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e))); d = Vector((-.62, -.42, .66)); L = [light('SUN', d * 40, (0, 0, 0), 3.0, 'ff0000', .5)]
    for x, y, z, e in LAMPS: L.append(light('POINT', (x, y, z), (0, 0, 0), e * 7, '00ff00', .2))
    w = bpy.data.worlds.new('a'); w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (1, 0, 0, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .16; bpy.context.scene.world = w; return L
# Colour schemes: for every kind of thing a shadow, a middle and a light. Hues are swapped freely; what stays put is how dark things are ------------
KIND = dict(ground='ground', stone='ground2', pit='dark', plank='wood', plank2='wood2', beam='beam', trunk='beam', metal='metal', tank='tank', roof='roof', roof2='roof2', wall='wall', brick='brick', brick2='brick2', car1='car1', car2='car2', door='door', hazard='gold', rock='rock', tree='tree', sign='sign', booth='glow2', window='glow', odd='odd', lamp='glow', fog='fog', black='ink', brow='strap',
  steel='steel', steeldark='steel', iron='dark', leather='bag', leatherdark='strap', cream='pale', white='pale', bone='pale', woodpale='pale', brass='gold', mustard='gold', navy='navy', teal='teal', tealdark='teal', coral='coral', red='coral', plum='plum', plumdark='plum2', pink='pink', tongue='pink', mouth='dark', rubber='dark', wood='wood', wooddark='beam', eye='glow', eyebad='bad', bosseye='bad', fire='glow', ice='glow2', sky='glow2', green='teal', Tint='tint1', tint1='tint1', tint2='tint2', scarf='scarf', cheese='gold', gold='gold')
def scheme(ink, sky, moon, cloud, ridge, fog, **k): d = dict(ink=ink, sky=sky, moon=moon, cloud=cloud, ridge=ridge, fog=fog, **{q: v.split() for q, v in k.items()}); return d
A = scheme('0c0620', ['24105e', '4a1690', '9a1f9a', 'ee3f7e', 'ff9a3a'], ['fff27a', 'ffcf2a', 'f08a1f'], ['6a22b0', '3a1280'], ['c22a86', '6a1c90', '2c1068'], ['ffb04a', 'fa5f76', 'b2309a'],
  ground='0e3a5c 157a8c 4fdcc0', ground2='0e3a5c 1f98a0 a0f4d8', rock='1c1458 3a2a94 6a58d0', tree='07304e 0c6a6c 2fc48c', wood='6a1448 d63a5e ff8a5a', wood2='581044 b82c5c f86a5a', beam='2a0c44 5c1a66 a03480', metal='1c2060 5866c8 b8d4ff', tank='123c8c 2a78e0 7cc4ff', roof='4c0c50 b01a6c ff4c74', roof2='4c0c50 7c1260 d02c70', wall='26249a 4a58e4 90a8ff', brick='4a1050 9c2470 f05a80', brick2='4a1050 7c1a64 c03c78', car1='0a4a50 10988c 5cf0b0', car2='7a3a08 f0981c ffe05a', door='30085c 6418a0 a83ce0', sign='300a50 8a0f5c d01c64', dark='0c0620 1c1040 34205c',
  steel='34489c 90b4f4 f4fcff', bag='6a2010 d0601c ffb03c', strap='3c0c28 7c1c38 c03c48', pale='a058a0 ffd0b8 fffbe0', gold='b0480c ffb01c fff06c', navy='141a70 2c3cc8 6c8cff', teal='06484c 0ca088 5cf4c0', coral='7c0c34 f03050 ff8060', plum='3a0c6c 7c24c0 c468ff', plum2='280850 541490 9040e0', pink='a01060 ff4c98 ffa8c8', tint1='06504c 0cb898 7cffd0', tint2='80340c ff901c ffe06c', scarf='8c0c3c ff2c5c ff9c70', glow='ffb01c ffe84c fffcc8', glow2='1cc0c0 7cfce0 e8fff4', odd='c00c3c ff2c4c ff8c5c', bad='ff3c1c ff9c1c fff06c')
Bs = scheme('10061c', ['0a5a4c', '12945a', '6cd048', 'd4f04c', 'fffa9c'], ['ff9cd0', 'ff4c9c', 'c01c84'], ['0c7a6c', '085048'], ['3cb468', '127068', '0a3850'], ['fffa9c', 'a8e858', '34b478'],
  ground='4c1484 9438d8 dc94ff', ground2='4c1484 a850e8 f4c8ff', rock='2c0c60 602098 a050d8', tree='600838 b81458 ff5488', wood='8c2c04 f0701c ffc048', wood2='742004 d05814 ffa038', beam='3c0c34 7c1c44 c83c50', metal='34206c 8464d0 e4d0ff', tank='8c0c50 e42c80 ff94bc', roof='141c80 2c54e0 7cb4ff', roof2='141c80 2038b0 4c84f0', wall='8c0c48 dc2c74 ff90ac', brick='14407c 1c84c8 68dcff', brick2='14407c 1864a0 40b0e8', car1='7c5400 e8b40c fff46c', car2='4c0c8c 9c2ce4 e08cff', door='04404c 08848c 3cd8c8', sign='14145c 2424a8 4c50f0', dark='10061c 28103c 401c5c',
  steel='6c3c90 d8a0f0 fff4ff', bag='14407c 2c8cd8 90e4ff', strap='14145c 2838a8 5c74f0', pale='90b03c fff4a0 fffff0', gold='c8500c ffc01c fff880', navy='6c0c3c c81c5c ff6c8c', teal='6c2c04 e8841c ffd05c', coral='0c3c8c 1c80e8 78ccff', plum='04544c 0ca484 6cf8c0', plum2='043c40 08746c 34c89c', pink='4c1ca0 8c50f8 ccacff', tint1='a03404 ff8014 ffd860', tint2='0c3ca0 1c8cff 90dcff', scarf='4c0c9c 9c2cff e09cff', glow='ff7cc0 ffc4e4 fffcff', glow2='c0f03c f0ff90 fffff0', odd='14145c 3c3cf0 90a0ff', bad='4c1cff 9c6cff f0e0ff')
Cs = scheme('0a0410', ['2c0414', '780a24', 'dc2420', 'ff7c18', 'ffd83c'], ['0a0410', '2c0414', 'fff8e0'], ['a0101c', '580818'], ['b02820', '64102c', '280828'], ['ffd83c', 'f07820', 'a82430'],
  ground='180c54 3c28b4 8c74ff', ground2='180c54 5038d0 b8a8ff', rock='1c0834 442068 7c48a4', tree='04384c 088490 40ecdc', wood='54340c c08c10 ffec4c', wood2='442808 a07008 f0d034', beam='240c3c 502074 9440b4', metal='143c54 3c98b4 c0fcff', tank='5c0c5c c028ac ff80e0', roof='04404c 0c9ca0 78fce4', roof2='04404c 087078 30c8c0', wall='4c0c54 a0249c f470e0', brick='0c4c3c 14a870 80fcac', brick2='0c4c3c 107c58 40d088', car1='5c0c5c b824a4 ff7cd8', car2='0c4c54 14a0a4 7cfcec', door='2c0440 60109c a840f4', sign='0a0410 2c0c44 58207c', dark='0a0410 1c0c2c 34184c',
  steel='1c5c78 74d8e8 f4ffff', bag='4c0c6c a02cd0 f08cff', strap='2c0848 6418a0 a848f0', pale='b8783c ffe8a0 ffffff', gold='14784c 2ce47c c0ffa0', navy='0c4454 108c98 54ecdc', teal='6c5400 e0c008 fffc74', coral='38109c 7440ff b89cff', plum='141c6c 2c4ce0 70a4ff', plum2='0c1048 1c30a4 4870f0', pink='ff5c0c ffb03c fff4a0', tint1='6c5c00 f0dc0c ffffa0', tint2='8c0c6c ff2cbc ffa0ec', scarf='048c7c 14fcc8 c0fff0', glow='2cfcc0 a0ffe4 ffffff', glow2='fc4cc8 ffa4ec ffffff', odd='fc4cc8 ffa4ec ffffff', bad='d01488 ff2cbc ffa0ec')
Ds = scheme('08040c', ['fff04c', 'fff04c', 'fff8a0', 'ffffff', 'ffffff'], ['ff2c84', 'ff2c84', 'c00c5c'], ['ffc81c', 'ffa00c'], ['ff8cb8', 'ff4c94', 'd41c70'], ['ffffff', 'ffe04c', 'ffb01c'], **{k: '08040c 2c0c8c 14c8e8' for k in 'ground ground2 rock roof roof2 brick brick2 dark navy plum plum2'.split()}, **{k: '08040c c00c5c ff70ac' for k in 'tree wall door sign beam car1 strap coral'.split()}, **{k: '2c0c8c 14c8e8 ffffff' for k in 'wood wood2 metal tank car2 steel teal bag'.split()}, **{k: 'ff2c84 ffffff ffffff' for k in 'pale gold pink tint1 tint2 scarf glow glow2 odd bad'.split()})
def drained(h, warm=.0):
    """A colour of the first scheme with nearly all of its colour gone."""
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]; l = .3 * c[0] + .59 * c[1] + .11 * c[2]; l = .06 + l * .9; return ''.join('%02x' % int(255 * min(1, max(0, v))) for v in (l * 1.0 + (c[0] - l) * .07, l * .975 + (c[1] - l) * .07, l * 1.06 + (c[2] - l) * .07))
KEEPS = 'tint1 tint2 tint3 tint4 scarf'.split()   # only the living keep theirs, and the lining of a coat
Es = scheme('0a0a12', ['1e1e2c', '3c3c4e', '716f82', 'aaa6b0', 'ddd7d2'], ['fffaf0', 'e2dad4', 'b4acb0'], ['565464', '3c3a4a'], ['8c8896', '5a5768', '34323f'], ['e8e2dc', 'c2bcc4', '9591a2'], **{k: ' '.join(v if k in KEEPS else [drained(h) for h in v]) for k, v in A.items() if k not in ('ink', 'sky', 'moon', 'cloud', 'ridge', 'fog')})
Es.update({k: v.split() for k, v in dict(bad='c80c30 ff2448 ffb0b8', glow='ffc870 ffe8b0 fffcf0', plum2='14121e 2c2838 524c62').items()})
SCHEMES = dict(A=A, B=Bs, C=Cs, D=Ds, E=Es); hexs = lambda h: np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
def table(S): return np.array([[hexs(S[KIND[n]][t]) if n and KIND[n] != 'ink' and KIND[n] != 'fog' else hexs(S['ink']) if n != 'fog' else hexs(S['fog'][2 - t]) for t in range(3)] for n in IDS])
# Taking the picture ----------------------------------------------------------------------------------------------------------
class View:
    def __init__(s, eye, at, fov):
        s.eye, s.at, s.fov = Vector(eye), Vector(at), fov; s.F = W8 / 2 / math.tan(math.radians(fov) / 2); q = (s.at - s.eye).to_track_quat('-Z', 'Y').to_matrix(); s.r, s.u, s.f = q.col[0], q.col[1], -q.col[2]
    def put(s, p): d = Vector(p) - s.eye; z = d.dot(s.f); return W8 / 2 + d.dot(s.r) / z * s.F, H8 / 2 - d.dot(s.u) / z * s.F, z
def show(objs, on):
    for o in objs: o.hide_render = not on
def world_layers(v, scenery, cast, suns):
    show(scenery, True); [show(family(c), False) for c in cast]; show(suns[0], True); show(suns[1], False); c = camera(v.eye, v.at, v.fov); g = shoot(W8, H8, 'E', 1); l = shoot(W8 * 2, H8 * 2, 'D', 10); bpy.data.objects.remove(c)
    l = l[..., :3].reshape(H8, 2, W8, 2, 3).mean((1, 3)); return dict(id=np.where(g[..., 3] > .5, np.rint(g[..., 0]), 0).astype(int), z=np.where(g[..., 3] > .5, g[..., 1], 1e4), n=g[..., 2], l=l)
KEEP = {'eye', 'eyebad', 'bosseye', 'white', 'bone'}
def sprite(o, v, high, scenery, cast, suns, step=2, turn_=0, el=9, cache={}):
    """What this one looks like from the nearest of eight sides, at the size it has from here."""
    p = Vector(o.location); d = p - v.eye; z = d.dot(v.f); az = math.degrees(math.atan2(-d.y, -d.x)); yaw = math.degrees(o.rotation_euler.z); q = round((az - yaw) / 45) * 45; S = high * 1.9; n = max(12, int(round(S * v.F / z / step)) * step); key = (o.name, o.get('pose', 0), q % 360, n)
    if key not in cache:
        show(scenery, False); [show(family(c), c == o) for c in cast]; show(suns[0], False); show(suns[1], True); a, e = math.radians(yaw + q), math.radians(el); mid = p + Vector((0, 0, high * .52)); c = camera(mid + Vector((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e))) * 20, mid, 40, S)
        side = Vector((-math.sin(a), math.cos(a), 0)); f = Vector((math.cos(a), math.sin(a), 0))
        for L, w in zip(suns[1], (side * -.75 + f * .55 + Vector((0, 0, .9)), side * .9 - f * .8 + Vector((0, 0, .35)))): L.rotation_euler = (-w).to_track_quat('-Z', 'Y').to_euler()
        g = shoot(n * 3, n * 3, 'E', 1); l = shoot(n * 2, n * 2, 'D', 6); bpy.data.objects.remove(c); i = np.where(g[..., 3] > .5, np.rint(g[..., 0]), 0).astype(int).reshape(n, 3, n, 3).transpose(0, 2, 1, 3).reshape(n, n, 9); keep = [IDS.index(k) for k in KEEP if k in IDS]; ids = np.zeros((n, n), int)
        for y in range(n):
            for x in range(n):
                b = i[y, x]
                if (b > 0).sum() < 4: continue
                k = np.bincount(b[b > 0]); ids[y, x] = k.argmax()
                for e_ in keep:
                    if e_ < len(k) and k[e_] >= 3: ids[y, x] = e_
        cache[key] = dict(id=ids, l=l[..., :3].reshape(n, 2, n, 2, 3).mean((1, 3)), n=g[1::3, 1::3, 2], size=n)
    s = dict(cache[key]); x, y, _ = v.put(p + Vector((0, 0, high * .52))); s.update(x=int(round(x - n / 2)), y=int(round(y - n / 2)), z=z, ppm=v.F / z, high=high, who=o); return s
def spread(m, k, square=False):
    out = m.copy()
    for dy in range(-k, k + 1):
        for dx in range(-k, k + 1):
            if (dx or dy) and (square or dx * dx + dy * dy <= k * k + 1): out |= np.roll(np.roll(m, dy, 0), dx, 1)
    return out
def sky(v, S, t=0.):
    y, x = np.mgrid[0:H8, 0:W8]; D = np.array(v.f)[None, None] + np.array(v.r) * ((x + .5 - W8 / 2) / v.F)[..., None] - np.array(v.u) * ((y + .5 - H8 / 2) / v.F)[..., None]; D /= np.linalg.norm(D, axis=-1, keepdims=True); el = np.arcsin(D[..., 2]); az = np.arctan2(D[..., 1], D[..., 0]); ink = hexs(S['ink']); B = bay(H8, W8)
    k = np.clip(1 - (el + .02 * np.sin(az * 9)) / .95, 0, .999) * 4.6; c = np.clip(np.floor(k + (B - .5) * .55), 0, 4).astype(int); a = np.array([hexs(h) for h in S['sky']])[c]
    st = (np.sin(np.floor(az * 170) * 12.9898 + np.floor(el * 170) * 78.233) * 43758.5453) % 1; a[(st > .9965) & (el > .3)] = hexs(S['moon'][0])
    m = np.array([math.cos(MOON[0]) * math.cos(MOON[1]), math.sin(MOON[0]) * math.cos(MOON[1]), math.sin(MOON[1])]); ang = np.degrees(np.arccos(np.clip(D @ m, -1, 1))); right = np.degrees(az - MOON[0]) * math.cos(MOON[1]); up = np.degrees(el - MOON[1])
    a[ang < 15.2] = np.where((B > .5)[..., None], hexs(S['moon'][1]), a)[ang < 15.2]; a[ang < 12.6] = ink; a[ang < 12] = hexs(S['moon'][0]); a[(ang < 12) & (np.hypot(right - 3.2, up - 2.2) > 11.2)] = hexs(S['moon'][1]); a[(ang < 12) & (np.hypot(right - 5.6, up - 4) > 13.2)] = hexs(S['moon'][2])
    for cx, cy, r in ((-4, 4, 2.2), (3, -3, 3), (4.5, 5, 1.4), (-5, -4, 1.3)): q = np.hypot(right - cx, up - cy); a[(ang < 12) & (q < r)] = hexs(S['moon'][1]); a[(ang < 12) & (q < r) & (np.hypot(right - cx + .5, up - cy - .5) > r)] = ink
    w = np.sin(az * 5 + 2.6 * np.sin(el * 13 + az * 1.3) + t * .25) + .9 * np.sin(el * 21 + 2.2 * np.sin(az * 3.4 + 1)) + .35 * np.sin(az * 17 + el * 30); cl = (w > 1.12) & (el > .13) & (el < .9); lo = cl & ~np.roll(cl, -4, 0) | (cl & (w < 1.34)); a[cl] = hexs(S['cloud'][0]); a[lo] = hexs(S['cloud'][1]); a[(spread(cl, 1) & ~cl) & (el > .08)] = ink
    for j, (base, amp, freq, tall) in enumerate(((.045, .03, 30, .05), (.0, .025, 21, .07), (-.045, .015, 14, .08))):
        f = az * freq + j * 3.3; i = np.floor(f); r = (np.sin(i * 91.7 + j * 7) * 9871.3) % 1; tooth = 1 - np.abs((f - i) * 2 - 1); h = base + amp * np.sin(az * 3 + j * 2) + tall * (.35 + .65 * r) * np.floor(tooth * 6 + .5 * (np.floor(el * 160) % 2)) / 6; g = el < h; a[g] = hexs(S['ridge'][j]); a[spread(g, 1) & ~g & (el > -.1)] = ink if j else hexs(S['ridge'][1])
    return a, D
def paint(v, G, sprites, key, t=0., hatch=True):
    S = SCHEMES[key]; T = table(S); ink = hexs(S['ink']); y, x = np.mgrid[0:H8, 0:W8]; B = bay(H8, W8); a, D = sky(v, S, t); i, z = G['id'], G['z']; on = i > 0; L, Q = G['l'][..., 0], G['l'][..., 1]
    tone = np.where(L + (B - .5) * .10 < .17, 0, np.where(L + (B - .5) * .07 < .5, 1, 2)); warm = Q + (B - .5) * .5 > .42; tone = np.where(warm, np.minimum(tone + 1, 2), tone); c = T[i, tone]; glow_ = np.isin(i, [IDS.index(k) for k in ('window', 'lamp', 'booth', 'odd', 'eyebad') if k in IDS]); c = np.where(glow_[..., None], T[i, 1], c); c = np.where((warm & (Q + (B - .5) * .8 > 1.1) & ~glow_)[..., None], hexs(S['glow'][1]) * .55 + c * .45, c)
    far = on & (z > 42) & (i != IDS.index('fog')); c = np.where(far[..., None], np.array([hexs(S['ridge'][2]), hexs(S['ridge'][1]), hexs(S['ridge'][0])])[tone], c)
    F = i == IDS.index('fog'); zz = np.maximum(-D[..., 2], .004); P = np.array(v.eye)[None, None] + D * ((v.eye.z + 9) / zz)[..., None]; w = np.sin(P[..., 0] * .11 + 1.6 * np.sin(P[..., 1] * .07 + t * .3)) + np.sin(P[..., 1] * .16 + 1.4 * np.sin(P[..., 0] * .09 - t * .2)); k = np.where(z > 95, 0, np.where(w + (B - .5) * .3 > .55, 0, np.where(w + (B - .5) * .3 > -.5, 1, 2))); c = np.where(F[..., None], np.array([hexs(h) for h in S['fog']])[k], c)
    if hatch: c = np.where((on & ~F & (tone == 0) & (z < 34) & ((x + y) % 4 == 0) & ~glow_)[..., None], ink, c)
    a = np.where(on[..., None], c, a); zi = z.copy(); near = np.minimum.reduce([np.roll(z, 1, 0), np.roll(z, -1, 0), np.roll(z, 1, 1), np.roll(z, -1, 1)]); e = (near < z * .955 - .12) & (near < 60); far_e = (near < z * .9 - 1) & (near >= 60) & (near < 130); e2 = spread(e & (near < 22), 1) & (np.minimum(near, z) < 22); a[far_e] = hexs(S['ridge'][2]); a[e | e2] = ink
    crease = on & (z < 26) & ((np.abs(G['n'] - np.roll(G['n'], 1, 1)) > .22) | (np.abs(G['n'] - np.roll(G['n'], 1, 0)) > .22) | (i != np.roll(i, 1, 1)) | (i != np.roll(i, 1, 0))) & (np.abs(z - np.roll(z, 1, 1)) < 1.2) & (np.abs(z - np.roll(z, 1, 0)) < 1.2); a[crease] = a[crease] * .25 + ink * .75
    for s in sorted(sprites, key=lambda q: -q['z']): draw(a, s, S, T, zi)
    return a
def draw(a, s, S, T, z=None, rim=None, solid=None):
    n = s['size']; ink = hexs(S['ink']); pad = 6; i = np.pad(s['id'], pad); m = i > 0; L = np.pad(s['l'][..., 0], pad); K = np.pad(s['l'][..., 1], pad); N = np.pad(s['n'], pad); B = bay(*i.shape); tone = np.where(L + (B - .5) * .08 < .30, 0, np.where(L < .74, 1, 2)); tone = np.where(K > .5, 2, tone); c = T[i, tone]; gl = np.isin(i, [IDS.index(k) for k in ('eye', 'eyebad', 'bosseye', 'fire') if k in IDS]); c[gl] = T[i, 1][gl]
    big = s['ppm'] > 15
    if big: k = m & ((i != np.roll(i, 1, 1)) | (i != np.roll(i, 1, 0)) | (np.abs(N - np.roll(N, 1, 0)) > .5)) & np.roll(m, 1, 0) & np.roll(m, 1, 1) & ~gl & ~np.roll(gl, 1, 0) & ~np.roll(gl, 1, 1); c[k] = ink
    thick = 3 if s['ppm'] > 23 else 2 if s['ppm'] > 9 else 1; o = spread(m, thick); r = spread(o, 1) & ~o if rim or s.get('rim') else np.zeros_like(o); c[~m] = ink
    if solid is not None: c[m] = solid
    if r.any(): c[r] = hexs(rim or s['rim'])
    yy, xx = np.where(o | r); Y, X = yy + s['y'] - pad, xx + s['x'] - pad; ok = (Y >= 0) & (Y < a.shape[0]) & (X >= 0) & (X < a.shape[1]); yy, xx, Y, X = yy[ok], xx[ok], Y[ok], X[ok]
    if z is not None: ok = z[Y, X] > s['z'] - s.get('front', .9); yy, xx, Y, X = yy[ok], xx[ok], Y[ok], X[ok]
    a[Y, X] = c[yy, xx]
# Drawing by hand on the small picture -------------------------------------------------------------------------------------------
F5 = {c: v.split() for c, v in dict(A='01110 10001 11111 10001 10001', B='11110 10001 11110 10001 11110', C='01111 10000 10000 10000 01111', D='11110 10001 10001 10001 11110', E='11111 10000 11110 10000 11111', F='11111 10000 11110 10000 10000', G='01111 10000 10011 10001 01111', H='10001 10001 11111 10001 10001', I='11111 00100 00100 00100 11111', J='00111 00010 00010 10010 01100', K='10001 10010 11100 10010 10001', L='10000 10000 10000 10000 11111', M='10001 11011 10101 10001 10001', N='10001 11001 10101 10011 10001', O='01110 10001 10001 10001 01110', P='11110 10001 11110 10000 10000', Q='01110 10001 10101 10010 01101', R='11110 10001 11110 10010 10001', S='01111 10000 01110 00001 11110', T='11111 00100 00100 00100 00100', U='10001 10001 10001 10001 01110', V='10001 10001 10001 01010 00100', W='10001 10001 10101 11011 10001', X='10001 01010 00100 01010 10001', Y='10001 01010 00100 00100 00100', Z='11111 00010 00100 01000 11111').items()}
F5.update({'0': '01110 10011 10101 11001 01110', '1': '00100 01100 00100 00100 01110', '2': '11110 00001 01110 10000 11111', '3': '11110 00001 01110 00001 11110', '4': '10010 10010 11111 00010 00010', '5': '11111 10000 11110 00001 11110', '6': '01110 10000 11110 10001 01110', '7': '11111 00001 00010 00100 00100', '8': '01110 10001 01110 10001 01110', '9': '01110 10001 01111 00001 01110', ' ': '00000 00000 00000 00000 00000', '.': '00000 00000 00000 00000 00100', ',': '00000 00000 00000 00100 01000', '?': '01110 10001 00110 00000 00100', '!': '00100 00100 00100 00000 00100', '-': '00000 00000 01110 00000 00000', '+': '00000 00100 01110 00100 00000', ':': '00000 00100 00000 00100 00000', "'": '00100 00100 00000 00000 00000', '/': '00001 00010 00100 01000 10000', '%': '11001 11010 00100 01011 10011'}); F5 = {k: v.split() if isinstance(v, str) else v for k, v in F5.items()}
def width(t, k=1): return (len(t) * 6 - 1) * k
def write(a, t, x, y, col, k=1, edge=None, thick=1, slant=0):
    m = np.zeros((5 * k + 2 * thick + 2, width(t, k) + 2 * thick + 2 + abs(slant) * 5 * k), bool)
    for j, ch in enumerate(t):
        for r, row in enumerate(F5[ch]):
            for q, b in enumerate(row):
                if b == '1': m[thick + r * k:thick + r * k + k, thick + (j * 6 + q) * k + slant * (4 - r) * k // 2:][:, :k] = True
    o = spread(m, thick, True) if edge else m
    for mm, cc in ((o, edge), (m, col)):
        if cc is None: continue
        yy, xx = np.where(mm); Y, X = yy + int(y) - thick, xx + int(x) - thick; ok = (Y >= 0) & (Y < a.shape[0]) & (X >= 0) & (X < a.shape[1]); a[Y[ok], X[ok]] = hexs(cc)
def rect(a, x, y, w, h, c): a[max(0, int(y)):max(0, int(y + h)), max(0, int(x)):max(0, int(x + w))] = hexs(c)
def panel(a, x, y, w, h, fill, edge, ink): rect(a, x - 2, y - 2, w + 4, h + 4, ink); rect(a, x - 1, y - 1, w + 2, h + 2, edge); rect(a, x, y, w, h, fill)
def poly(a, pts, col, ink=None, thick=2, dither=None):
    P = np.array(pts, float); y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]; m = np.zeros(x.shape, bool); n = len(P)
    for i in range(n): (x0, y0), (x1, y1) = P[i], P[(i + 1) % n]; k = ((y0 > y) != (y1 > y)); m ^= k & (x < (x1 - x0) * (y - y0) / ((y1 - y0) if y1 != y0 else 1e-9) + x0)
    if ink: a[spread(m, thick)] = hexs(ink)
    a[m if dither is None else m & (bay(*x.shape) < dither)] = hexs(col); return m
def big(a, name, k=4): p = os.path.join(OUT, name + '.png'); write_png(np.repeat(np.repeat(np.clip(a, 0, 1), k, 0), k, 1), p); print('PICTURE', p)
# People ----------------------------------------------------------------------------------------------------------------------------
POSE.update(run0=dict(ArmR=(-.8, 0, -.1), ArmL=(1.0, 0, .2), LegL=-.75, LegR=.95, wrist=-1.3, guard=-1.0, lean=-.28), run1=dict(ArmR=(.1, 0, -.1), ArmL=(.3, 0, .2), LegL=.15, LegR=.1, wrist=-1.3, guard=-1.0, lean=-.24), run2=dict(ArmR=(.9, 0, -.1), ArmL=(-.6, 0, .2), LegL=.95, LegR=-.75, wrist=-1.3, guard=-.6, lean=-.28), plunge=dict(ArmR=(1.0, 0, .35), ArmL=(.9, 0, -.3), LegL=.9, LegR=.6, wrist=-3.0, guard=-.3, lean=-.2), brace=dict(ArmR=(-.5, 0, -.5), ArmL=(1.5, 0, .1), LegL=.7, LegR=-.6, wrist=-1.0, guard=-1.5, lean=-.12, turn=-.25), high=dict(ArmR=(3.0, 0, -.25), ArmL=(.9, 0, 1.1), LegL=1.1, LegR=-.9, wrist=-2.9, guard=-1.2, lean=.12, turn=.2), point=dict(ArmR=(1.6, 0, -.2), ArmL=(-.4, 0, .8), LegL=.35, LegR=-.35, wrist=-3.0, guard=-.4, lean=.1, turn=.35))
def scarf(o, wave=0., long=7):
    """Something to stream out behind, so that a flat figure shows which way it is going."""
    t = parts(o)['Torso']; s = Shape(); s.ring(.2, .085, (0, 0, .42), 'scarf', seg=14, around=6)
    for k in range(2):   # two ribbons, each one smooth strip
        m = bmesh.new(); L = []
        for i in range(long + 1): t_ = i / long; y = -.5 - t_ * (1.0 if k else 1.25); z = .5 + .13 * math.sin(i * .8 + wave + k * 1.4) * t_ + .1 * t_; w = .13 * (1 - .35 * t_); L.append([m.verts.new((-.1 + .2 * k + .05 * math.sin(i * .7 + wave), y, z + e)) for e in (-w, w)])
        for p_, q_ in zip(L, L[1:]): m.faces.new((p_[0], p_[1], q_[1], q_[0]))
        s._take(m, 'scarf', (0, 0, 0), None, 0, 1)
    q = mk_(s, 'Scarf'); q.parent = t; q.location = (0, 0, 0); return o
def person(loc, yaw, pose, sword, shield, tint, wave=0.): o = hero(loc, yaw, 1.2, pose, sword, shield, '3f9d96'); idify(o, {'_tint3f9d96': tint}); scarf(o, wave); o['pose'] = pose; return o
def thing(n, loc, yaw, k=1., open_=.7): o = idify(put_in(n, loc, yaw, k, None, open_), {'black': 'brow'}); return o
def shade(s, x, y, z, r): s.cyl(r, .02, (x, y, z + .03), 'black', seg=14, bevel=0)
def setup(car=.42, spin=24):
    begin(); yard(car, spin); scenery = [o for o in bpy.context.scene.objects if o.type == 'MESH']; key = lights(); two = [light('SUN', (0, 0, 9), (0, 0, 0), 2.7, 'ff0000', 1), light('SUN', (0, 0, 9), (0, 0, 0), 3.0, '00ff00', 1)]; [setattr(l.data, 'use_shadow', False) for l in two[1:]]; return scenery, (key, two)
def tags(a, S, hp=5, of=7, x=8, y=8): 
    for i in range(of): on = i < hp; rect(a, x + i * 13, y + 2, 11, 13, S['ink']); rect(a, x + 1 + i * 13, y + 3, 9, 11, (S['coral'][1] if on else S['dark'][1])); rect(a, x + 1 + i * 13, y + 3, 9, 3, (S['coral'][2] if on else S['dark'][2])); rect(a, x + 3 + i * 13, y, 5, 4, S['ink']); rect(a, x + 4 + i * 13, y + 1, 3, 2, S['gold'][2 if on else 0])

def icon8(name, cell, S, turns=0):
    """An item's picture made small, in the scheme's own colours, with its line round it."""
    p = pixels(os.path.join(ROOT, 'icons', name + '.png')); k = 128 // cell; h, w = p.shape[0] // 128 * cell, p.shape[1] // 128 * cell; yy, xx = (np.arange(h) * 128 // cell), (np.arange(w) * 128 // cell); q = np.zeros((h, w, 4))
    for y in range(h):
        for x in range(w): b = p[y * 128 // cell:(y + 1) * 128 // cell, x * 128 // cell:(x + 1) * 128 // cell].reshape(-1, 4); q[y, x] = [*((b[:, :3] * b[:, 3:]).sum(0) / max(b[:, 3].sum(), .01)), b[:, 3].mean()]
    src = {'steel': 'c8d1db', 'gold': 'e3a83e', 'coral': 'e26a4c', 'teal': '3f938d', 'plum': '7a4a78', 'bag': 'b0764a', 'strap': '74462c', 'pale': 'f3e5c6', 'navy': '3b4a78', 'glow2': '9fd0dc', 'tint1': '6aa84f'}; K = list(src); P = np.array([hexs(src[k]) for k in K]); rgb = q[..., :3]; d = ((rgb[:, :, None] - P) ** 2).sum(-1); i = d.argmin(-1); lum = rgb @ [.3, .59, .11]; base = P @ [.3, .59, .11]; r = lum - base[i]; tone = np.where(r < -.09, 0, np.where(r < .06, 1, 2)); c = np.array([[hexs(S[k][t]) for t in range(3)] for k in K])[i, tone]; m = q[..., 3] > .45; c[(lum < .2) & m] = hexs(S['ink']); return np.rot90(c, -turns), np.rot90(m, -turns)
def place(a, ic, x, y, S, thick=2, rim=None):
    c, m = ic; pad = 5; m = np.pad(m, pad); c = np.pad(c, ((pad, pad), (pad, pad), (0, 0))); o = spread(m, thick); r = spread(o, 1) & ~o if rim else np.zeros_like(o); c[~m] = hexs(S['ink']); 
    if rim: c[r] = hexs(rim)
    yy, xx = np.where(o | r); Y, X = yy + int(y) - pad, xx + int(x) - pad; ok = (Y >= 0) & (Y < a.shape[0]) & (X >= 0) & (X < a.shape[1]); a[Y[ok], X[ok]] = c[yy[ok], xx[ok]]
def rays(a, cx, cy, col, n=60, clear=.42, seed=1, wide=.022, keep=None):
    r = random.Random(seed); y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]; ang = np.arctan2((y - cy) * 1.4, x - cx); d = np.hypot((y - cy) * 1.5, x - cx) / a.shape[1]; m = np.zeros(x.shape, bool)
    for i in range(n): t = r.uniform(-math.pi, math.pi); w = r.uniform(.4, 1.5) * wide; s = clear * r.uniform(.8, 1.35); m |= (np.abs((ang - t + math.pi) % math.tau - math.pi) < w * np.clip((d - s) * 3.4, 0, 1))
    if keep is not None: m &= ~keep
    a[m] = hexs(col)
def arc(a, cx, cy, r0, r1, a0, a1, col, ink, squash=.6, tilt=0., hot=None):
    A = np.radians(np.linspace(a0, a1, 26)); f = lambda r, t: (cx + r * math.cos(t) * math.cos(tilt) - r * squash * math.sin(t) * math.sin(tilt), cy - r * math.cos(t) * math.sin(tilt) - r * squash * math.sin(t) * math.cos(tilt)); mid = lambda i: math.sin(math.pi * i / 25) ** .8
    poly(a, [f(r1, t) for t in A] + [f(r1 - (r1 - r0) * mid(i), A[i]) for i in range(25, -1, -1)], col, ink, 2)
    if hot: poly(a, [f(r1 - 1, t) for t in A[6:]] + [f(r1 - 1 - (r1 - r0) * .45 * mid(i), A[i]) for i in range(25, 5, -1)], hot)
def star(a, cx, cy, R, r, n, col, ink, turn_=0., thick=2): poly(a, [(cx + (R if i % 2 == 0 else r) * math.cos(turn_ + i * math.pi / n), cy + (R if i % 2 == 0 else r) * math.sin(turn_ + i * math.pi / n)) for i in range(2 * n)], col, ink, thick)
def puff(a, discs, light_, dark_, ink):
    y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]; m = np.zeros(x.shape, bool); h = m.copy()
    for cx, cy, r in discs: m |= np.hypot(x - cx, y - cy) < r; h |= np.hypot(x - cx + r * .25, y - cy + r * .3) < r * .78
    a[spread(m, 2) & ~m] = hexs(ink); a[m] = hexs(dark_); a[m & h] = hexs(light_)
def cord(a, p, q, col, ink, sag=6, w=1):
    P = [(p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t + sag * math.sin(math.pi * t)) for t in np.linspace(0, 1, 60)]
    for c, k in ((ink, w + 1), (col, w)):
        for x, y in P: rect(a, x - k / 2 + .5, y - k / 2 + .5, k + 1, k + 1, c)
def say8(a, S, lines, x=None, y=None, who=None, w=None):
    w = w or max(width(l) for l in lines) + 22; x = (W8 - w) // 2 if x is None else x; h = 12 + 10 * len(lines); y = H8 - h - 10 if y is None else y; panel(a, x, y, w, h, S['ink'], S['gold'][2], S['ink']); [write(a, l, x + 10, y + 8 + i * 10, S['pale'][2]) for i, l in enumerate(lines)]
    if who: ww = width(who) + 10; panel(a, x + 6, y - 8, ww, 10, S['coral'][1], S['ink'], S['ink']); write(a, who, x + 11, y - 6, S['pale'][2])
    rect(a, x + w - 10, y + h - 6, 5, 2, S['coral'][2])
def slots(a, S, items, on=0, x=None, y=None):
    x = x or W8 - 12; y = y or H8 - 12
    for j, n in list(enumerate(items))[::-1]:
        ic = icon8(n, 16 if j != on else 20, S); h, w = ic[1].shape; W_ = max(w, 18) + 8; H_ = h + (8 if j != on else 12); x -= W_ + 5; panel(a, x, y - H_, W_, H_, S['dark'][1], S['gold'][1] if j == on else S['dark'][2], S['ink']); place(a, ic, x + (W_ - w) // 2, y - H_ + (H_ - h) // 2, S, 1)
