"""Small modelling kit: every shape goes into one mesh with bevelled edges. Blender's +Y is the way things face, which becomes Godot's -Z."""
import bpy, bmesh, json, math, os, random, sys
from mathutils import Matrix, Vector, Euler
PAL = dict(scarf='e8405c', stoneA='8f889b', stoneB='a199a6', stoneC='7b7488', stoneD='5f5870', rock='6a5f74', rockdark='4b4459', moss='7fa457', wood='b0764a', wooddark='74462c', woodpale='d3a672',
  brass='e3a83e', steel='c8d1db', steeldark='7c8795', iron='4d4f5e', rubber='38344a', rubberlight='4c4762', cream='f3e5c6', leather='9c5b36', leatherdark='663823', teal='3f938d', tealdark='28605f',
  coral='e26a4c', plum='7a4a78', plumdark='4e2f52', mustard='e0ab3a', navy='3b4a78', red='c93f3c', pink='ef9aa5', green='6aa84f', white='f6f2ea', black='1d1a26', skin='e8b48c', cheese='f4c74e', sky='9fd0dc', mouth='5b1f2d', tongue='d8566a', Tint='ffffff', Tint2='d0d0d0', bone='efe3c8', blue='4f86c6')
METAL = dict(brass=.8, steel=.85, steeldark=.85, iron=.7); ROUGH = dict(brass=.35, steel=.3, steeldark=.42, iron=.5, rubber=.65, black=.4, sky=.1)
GLOW = dict(eye=('ffd45e', 5.), eyebad=('ff5a3c', 6.), lamp=('ffc06a', 7.), fire=('ff8a30', 6.), ice=('8fe6ff', 3.), chute=('ff9a4a', 2.2), gold=('ffcf4d', 1.2), bosseye=('c07cff', 7.))
def lin(h): return [((c / 12.92) if c <= .04045 else ((c + .055) / 1.055) ** 2.4) for c in (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))]
def material(name):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True; p = m.node_tree.nodes['Principled BSDF']
    c = lin(GLOW[name][0] if name in GLOW else PAL[name]); p.inputs['Base Color'].default_value = (*c, 1); m.diffuse_color = (*c, 1)
    p.inputs['Metallic'].default_value = METAL.get(name, 0); p.inputs['Roughness'].default_value = ROUGH.get(name, .82)
    if name in GLOW: p.inputs['Emission Color'].default_value = (*c, 1); p.inputs['Emission Strength'].default_value = GLOW[name][1]
    return m
def turn(rot): return Euler([math.radians(a) for a in rot]).to_matrix().to_4x4() if rot else Matrix()
class Shape:
    """Collects parts. at() gives it a pivot and a parent and turns it into an object."""
    def __init__(s): s.bm = bmesh.new(); s.mats = []
    def _take(s, b, mat, loc, rot, bevel, seg, angle=30):
        if bevel:
            b.edges.ensure_lookup_table(); bmesh.ops.recalc_face_normals(b, faces=b.faces)
            e = [x for x in b.edges if len(x.link_faces) == 2 and x.calc_face_angle(0) > math.radians(angle)]
            bmesh.ops.bevel(b, geom=e, offset=bevel, segments=seg, profile=.6, affect='EDGES', clamp_overlap=True)
        bmesh.ops.recalc_face_normals(b, faces=b.faces)
        if mat not in s.mats: s.mats.append(mat)
        i = s.mats.index(mat)
        for f in b.faces: f.material_index = i; f.smooth = True
        b.transform(Matrix.Translation(loc) @ turn(rot)); me = bpy.data.meshes.new('t'); b.to_mesh(me); b.free(); s.bm.from_mesh(me); bpy.data.meshes.remove(me); return s
    def box(s, size, loc, mat, bevel=.03, rot=None, top=(1, 1), seg=2):
        b = bmesh.new(); bmesh.ops.create_cube(b, size=1)
        for v in b.verts:
            k = top if v.co.z > 0 else (1, 1); v.co = Vector((v.co.x * size[0] * k[0], v.co.y * size[1] * k[1], v.co.z * size[2]))
        return s._take(b, mat, loc, rot, min(bevel, min(size) * .45), seg)
    def cyl(s, r, h, loc, mat, r2=None, bevel=.02, rot=None, seg=20):
        b = bmesh.new(); bmesh.ops.create_cone(b, cap_ends=True, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h); return s._take(b, mat, loc, rot, min(bevel, h * .45), 2, 40)
    def ball(s, r, loc, mat, scale=(1, 1, 1), rot=None, seg=18):
        b = bmesh.new(); bmesh.ops.create_uvsphere(b, u_segments=seg, v_segments=seg // 2 + 1, radius=r)
        for v in b.verts: v.co = Vector((v.co.x * scale[0], v.co.y * scale[1], v.co.z * scale[2]))
        return s._take(b, mat, loc, rot, 0, 1)
    def ring(s, R, r, loc, mat, rot=None, seg=24, around=8, arc=360):
        b = bmesh.new(); n = seg if arc == 360 else seg + 1; v = [[b.verts.new(((R + r * math.cos(j * math.tau / around)) * math.cos(math.radians(arc) * i / seg), (R + r * math.cos(j * math.tau / around)) * math.sin(math.radians(arc) * i / seg), r * math.sin(j * math.tau / around))) for j in range(around)] for i in range(n)]
        for i in range(seg):
            for j in range(around): b.faces.new((v[i][j], v[(i + 1) % n][j], v[(i + 1) % n][(j + 1) % around], v[i][(j + 1) % around]))
        if arc != 360: b.faces.new(v[0][::-1]); b.faces.new(v[-1])
        return s._take(b, mat, loc, rot, 0, 1)
    def prism(s, pts, depth, loc, mat, bevel=.015, rot=None, seg=1):
        """An outline in X and Z, made thick along Y."""
        b = bmesh.new(); f = b.faces.new([b.verts.new((x, -depth / 2, z)) for x, z in pts]); r = bmesh.ops.extrude_face_region(b, geom=[f])
        for v in r['geom']:
            if isinstance(v, bmesh.types.BMVert): v.co.y += depth
        return s._take(b, mat, loc, rot, bevel, seg, 25)
    def blade(s, w, h, thick, z, mat, tip=.25, loc=(0, 0, 0), curve=0., edge=.32):
        """A blade standing up along Z, thick in the middle and sharp at both edges."""
        b = bmesh.new(); rows = []; n = 10
        for i in range(n + 1):
            t = i / n; k = 1 if t < 1 - tip else max(.02, (1 - t) / tip) ** .65; x = curve * t * t
            rows.append([b.verts.new((x + a * w / 2 * k, y * thick / 2 * (1 if k > .5 else max(k * 2, .1)), z + h * t)) for a, y in ((-1, 0), (-edge, 1), (edge, 1), (1, 0), (edge, -1), (-edge, -1))])
        for a, c in zip(rows, rows[1:]):
            for j in range(6): b.faces.new((a[j], a[(j + 1) % 6], c[(j + 1) % 6], c[j]))
        b.faces.new(rows[0][::-1]); b.faces.new(rows[-1]); return s._take(b, mat, loc, None, 0, 1)
    def lathe(s, prof, loc, mat, rot=None, seg=24):
        b = bmesh.new(); rows = [[b.verts.new((r * math.cos(i * math.tau / seg), r * math.sin(i * math.tau / seg), z)) for i in range(seg)] for r, z in prof]
        for a, c in zip(rows, rows[1:]):
            for i in range(seg): b.faces.new((a[i], a[(i + 1) % seg], c[(i + 1) % seg], c[i]))
        b.faces.new(rows[0][::-1]); b.faces.new(rows[-1]); bmesh.ops.remove_doubles(b, verts=b.verts, dist=.0005); return s._take(b, mat, loc, rot, 0, 1)
    def text(s, words, size, loc, mat, rot=None, depth=.03, font=None):
        if os.environ.get('SIGNS'): n_ = os.path.basename(sys.argv[sys.argv.index('--python') + 1])[5:-3]; open(os.path.join(os.environ['SIGNS'], 'said_%s.jsonl' % n_), 'a').write(json.dumps([words, round(size, 3), [round(float(v), 3) for v in loc], [round(v, 2) for v in turn(rot).to_3x3() @ Vector((0, 0, 1))]]) + '\n')   # for make_signs.py
        c = bpy.data.curves.new('t', 'FONT'); c.body = words; c.size = size; c.extrude = depth; c.align_x = 'CENTER'; c.align_y = 'CENTER'
        if font: c.font = bpy.data.fonts.load(font, check_existing=True); c.offset = size * .018
        o = bpy.data.objects.new('t', c); bpy.context.collection.objects.link(o); bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); b = bmesh.new(); b.from_mesh(me); bpy.data.objects.remove(o); return s._take(b, mat, loc, rot, 0, 1)
    def strip(s, a, b, w, t, mat, bevel=.01, side='X'):
        """A flat piece from one point to another."""
        a, b = Vector(a), Vector(b); d = b - a; c = bmesh.new(); bmesh.ops.create_cube(c, size=1); q = d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
        for v in c.verts: v.co = q @ Vector((v.co.x * w, v.co.y * t, v.co.z * (d.length + .02)))
        return s._take(c, mat, (a + b) / 2, None, min(bevel, t * .45), 1)
    def at(s, name, pivot=(0, 0, 0), parent=None):
        me = bpy.data.meshes.new(name); s.bm.transform(Matrix.Translation(-Vector(pivot))); s.bm.to_mesh(me); s.bm.free()
        for m in s.mats: me.materials.append(material(m))
        me.set_sharp_from_angle(angle=math.radians(38)); o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); w = o.modifiers.new('n', 'WEIGHTED_NORMAL'); w.keep_sharp = True; w.weight = 60
        return put(o, pivot, parent)
def put(o, pivot, parent):
    o['pivot'] = list(pivot); o.location = Vector(pivot) - (Vector(parent['pivot']) if parent else Vector())
    if parent: o.parent = parent
    return o
def chain(style, name, pts, parent, mat, w=.08, t=.03, taper=1., end=None):
    """Joints for spring.gd, one for each piece between the points. The name says how it swings, and end() may put something on the last one."""
    n = parent; base = pts[0]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        s = Shape(); k = 1 - (1 - taper) * i / max(1, len(pts) - 2); s.strip(a, b, w * k, t, mat[i % len(mat)] if isinstance(mat, (list, tuple)) else mat)
        if end and i == len(pts) - 2: end(s, b)
        n = s.at('Sp%s_%s_%d' % (style, name, i), a, n)
    return n
def empty(name, pivot=(0, 0, 0), parent=None): o = bpy.data.objects.new(name, None); bpy.context.collection.objects.link(o); return put(o, pivot, parent)
def clear():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
def save(path):
    for o in bpy.data.objects:
        if 'pivot' in o: del o['pivot']
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_apply=True, export_yup=True, export_animations=False, export_cameras=False, export_lights=False, export_texcoords=False, export_extras=False); print('SAVED', path)
