"""What the concept pictures share: the game's own models to pose, lights, a camera, flat writing on top, and paint in numpy afterwards."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from lib import *
import numpy as np
from mathutils import noise as mnoise
from bpy_extras.object_utils import world_to_camera_view
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); W, H = 1600, 900; SRC = {}; FLAT = []; WF = 'C:/Windows/Fonts/'
def begin():
    clear()
    for f in ('hero', 'monsters', 'gear', 'arena', 'props'):
        if not os.path.exists('%s/models/%s.glb' % (ROOT, f)): continue
        old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath='%s/models/%s.glb' % (ROOT, f))
        for o in set(bpy.data.objects) - old:
            o.use_fake_user = True; o['n'] = o.name.split('.')[0]; o.rotation_mode = 'XYZ'
            for c in list(o.users_collection): c.objects.unlink(o)
            if o.parent is None or f in ('gear', 'arena', 'props'): SRC.setdefault(o['n'], o)
    sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x, sc.render.resolution_y = W, H; sc.render.resolution_percentage = 100; sc.eevee.taa_render_samples = 48; sc.eevee.use_raytracing = True; return sc
def clone(src, parent=None):
    o = src.copy(); o.use_fake_user = False
    if src.data: o.data = src.data.copy()
    bpy.context.scene.collection.objects.link(o)
    if parent: o.parent = parent; o.matrix_parent_inverse = src.matrix_parent_inverse.copy()
    for c in src.children: clone(c, o)
    return o
def family(o): return [o, *o.children_recursive]
def parts(o): return {c['n']: c for c in family(o)}
def mk(name, h, rough=.8, metal=0, glow=0, alpha=1, coat=0):
    m = bpy.data.materials.get('_' + name)
    if m: return m
    m = bpy.data.materials.new('_' + name); m.use_nodes = True; p = m.node_tree.nodes['Principled BSDF']; c = (*lin(h), 1); p.inputs['Base Color'].default_value = c; p.inputs['Roughness'].default_value = rough; p.inputs['Metallic'].default_value = metal; p.inputs['Coat Weight'].default_value = coat
    if glow: p.inputs['Emission Color'].default_value = c; p.inputs['Emission Strength'].default_value = glow
    if alpha < 1: p.inputs['Alpha'].default_value = alpha; m.surface_render_method = 'BLENDED'
    return m
def dress(o, f):
    """Every material by its name in the game -> f(name) gives the new one, or None to keep it."""
    for c in family(o):
        if c.type == 'MESH':
            for s in c.material_slots:
                n = s.material.name.split('.')[0]; m = f(n)
                if m: s.material = m
    return o
def put_in(n, loc=(0, 0, 0), yaw=0., scale=1., f=None, open_=None, tilt=(0, 0)):
    o = clone(SRC[n]); o.location = loc; o.rotation_euler = (math.radians(tilt[0]), math.radians(tilt[1]), math.radians(yaw)); o.scale = [scale] * 3
    if open_ is not None and 'Lid' in parts(o): parts(o)['Lid'].rotation_euler.x = open_
    if f: dress(o, f)
    return o
POSE = dict(ready=dict(ArmR=(.5, 0, 0), ArmL=(1.35, 0, .5), LegL=.25, LegR=-.25, wrist=-1.0, guard=-1.35), swing=dict(ArmR=(2.7, 0, -.3), ArmL=(1.2, 0, .6), LegL=.6, LegR=-.5, wrist=-2.5, guard=-1.2, lean=-.15), slash=dict(ArmR=(1.5, 0, -.7), ArmL=(-.4, 0, .4), LegL=.6, LegR=-.6, wrist=-2.8, guard=-.1, lean=-.25, turn=-.4),
  leap=dict(ArmR=(2.9, 0, -.2), ArmL=(1.0, 0, .9), LegL=.9, LegR=-.7, wrist=-2.7, guard=-1.0, lean=-.2), sit=dict(ArmR=(.7, 0, 0), ArmL=(.7, 0, 0), LegL=1.5, LegR=1.45, wrist=-1.2, guard=-1.0, lean=-.12), slump=dict(ArmR=(.15, 0, 0), ArmL=(.15, 0, 0), LegL=0, LegR=0, wrist=-1.9, guard=-.2, lean=-.22, head=-.5))
def hero(loc, yaw=0., scale=1., pose='ready', sword='porter', shield='compass', tint='3f9d96', f=None):
    o = put_in('Hero', loc, yaw, scale); p = parts(o); q = POSE[pose]; t = mk('tint' + tint, tint)
    for n in ('ArmR', 'ArmL'): p[n].rotation_euler = q[n]
    p['LegL'].rotation_euler.x = q['LegL']; p['LegR'].rotation_euler.x = q['LegR']; p['Torso'].rotation_euler = (q.get('lean', 0), 0, q.get('turn', 0)); p['Head'].rotation_euler.x = q.get('head', -q.get('lean', 0) * .6)
    for n, hand, r in ((sword, 'HandR', q['wrist']), (shield, 'HandL', q['guard'])):
        if n: g = clone(SRC[n], p[hand]) if isinstance(n, str) else n; g.parent = p[hand]; g.matrix_parent_inverse = Matrix(); g.location = (0, 0, 0) if hand == 'HandR' else (-.05, .12, 0); g.rotation_euler = (r, 0, 0)
    dress(o, lambda n: (f(n) if f else None) or (t if n == 'Tint' else None)); return o
def shape(s, name, m, loc=(0, 0, 0), rot=(0, 0, 0)):
    """A Shape whose parts are named after keys of m, a dictionary of materials."""
    mats = list(s.mats); s.mats = []; o = s.at(name); 
    for n in mats: o.data.materials.append(m[n] if n in m else material(n))
    o.location = loc; o.rotation_euler = [math.radians(a) for a in rot]; return o
def outline(objs, thick=.03, h='2a1d18'):
    m = mk('line' + h, h, 1); m.use_backface_culling = True; m.use_backface_culling_shadow = True; p = m.node_tree.nodes['Principled BSDF']; p.inputs['Base Color'].default_value = (0, 0, 0, 1); p.inputs['Emission Color'].default_value = (*lin(h), 1); p.inputs['Emission Strength'].default_value = 1; p.inputs['Specular IOR Level'].default_value = 0
    for o in objs:
        if o.type != 'MESH': continue
        k = max(1e-3, sum(o.matrix_world.to_scale()) / 3); o.data.materials.append(m); d = o.modifiers.new('o', 'SOLIDIFY'); d.thickness = thick / k; d.offset = 1; d.use_flip_normals = True; d.use_rim = False; d.material_offset = len(o.data.materials) - 1
def world(low, high, power=1., mid=None):
    w = bpy.data.worlds.new('w'); bpy.context.scene.world = w; w.use_nodes = True; t = w.node_tree; b = t.nodes['Background']; b.inputs[1].default_value = power; c = t.nodes.new('ShaderNodeTexCoord'); x = t.nodes.new('ShaderNodeSeparateXYZ'); r = t.nodes.new('ShaderNodeValToRGB'); k = t.nodes.new('ShaderNodeMapRange'); k.inputs[1].default_value = -.25; k.inputs[2].default_value = .7
    t.links.new(c.outputs['Generated'], x.inputs[0]); t.links.new(x.outputs[2], k.inputs[0]); t.links.new(k.outputs[0], r.inputs[0]); t.links.new(r.outputs[0], b.inputs[0]); r.color_ramp.elements[0].color = (*lin(low), 1); r.color_ramp.elements[1].color = (*lin(high), 1)
    if mid: e = r.color_ramp.elements.new(.35); e.color = (*lin(mid), 1)
    return w
def aim(o, loc, at): o.location = loc; o.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); bpy.context.scene.collection.objects.link(o); return o
def light(kind, loc, at, e, c='ffffff', size=1., angle=45, blend=.3):
    l = bpy.data.lights.new('l', kind); l.energy = e; l.color = lin(c)
    if kind == 'SUN': l.angle = math.radians(size)
    elif kind == 'AREA': l.size = size
    else: l.shadow_soft_size = size
    if kind == 'SPOT': l.spot_size = math.radians(angle); l.spot_blend = blend
    return aim(bpy.data.objects.new('l', l), loc, at)
def camera(loc, at, fov=45, ortho=None, focus=None, f=2.8, roll=0):
    c = bpy.data.cameras.new('c'); c.angle = math.radians(fov); c.clip_end = 500; o = aim(bpy.data.objects.new('c', c), loc, at)
    if roll: o.rotation_euler = (o.rotation_euler.to_matrix() @ Matrix.Rotation(math.radians(roll), 3, 'Z')).to_euler()
    if ortho: c.type = 'ORTHO'; c.ortho_scale = ortho
    if focus: c.dof.use_dof = True; c.dof.focus_distance = focus; c.dof.aperture_fstop = f
    bpy.context.scene.camera = o; return o
def screen(p): bpy.context.view_layer.update(); v = world_to_camera_view(bpy.context.scene, bpy.context.scene.camera, Vector(p)); return v.x * W, (1 - v.y) * H
def pixels(path): i = bpy.data.images.load(path); a = np.array(i.pixels[:], np.float32).reshape(i.size[1], i.size[0], 4)[::-1].copy(); bpy.data.images.remove(i); return a
def write_png(a, path):
    h, w = a.shape[:2]; b = np.ones((h, w, 4), np.float32); b[..., :a.shape[2]] = np.clip(a, 0, 1); i = bpy.data.images.new('x', w, h, alpha=True); i.pixels = b[::-1].ravel(); i.filepath_raw = path; i.file_format = 'PNG'; i.save(); bpy.data.images.remove(i)
def render(name, look='AgX - Medium High Contrast', view='AgX', exposure=0., clearfilm=False, size=None):
    sc = bpy.context.scene; sc.view_settings.view_transform = view; sc.view_settings.look = look if view == 'AgX' else 'None'; sc.view_settings.exposure = exposure; sc.render.film_transparent = clearfilm
    if size: sc.render.resolution_x, sc.render.resolution_y = size
    p = os.path.join(bpy.app.tempdir, name + '.png'); sc.render.filepath = p; bpy.ops.render.render(write_still=True); return pixels(p)
# Flat things on top: collected, then rendered together with a clear background ---------------
def say(text, x, y, size, h='ffffff', font='georgia.ttf', align='LEFT', rot=0): FLAT.append(('t', text, x, y, size, h, font, align, rot))
def line(x0, y0, x1, y1, w=2, h='ffffff'): FLAT.append(('l', x0, y0, x1, y1, w, h))
def plate(x, y, w, hh, h='000000', r=0, a=1.): FLAT.append(('b', x, y, w, hh, h, r, a))
def flat_on(a):
    if not FLAT: return a
    sc = bpy.data.scenes.new('flat'); sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 24; sc.render.resolution_x, sc.render.resolution_y = W, H; sc.render.film_transparent = True; sc.view_settings.view_transform = 'Standard'; c = bpy.data.cameras.new('f'); c.type = 'ORTHO'; c.ortho_scale = W; c.clip_end = 5000; o = bpy.data.objects.new('f', c); o.location = (W / 2, -H / 2, 1000); sc.collection.objects.link(o); sc.camera = o
    def em(h, a=1.):
        m = bpy.data.materials.new('e'); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); out = t.nodes.new('ShaderNodeOutputMaterial'); e = t.nodes.new('ShaderNodeEmission'); e.inputs[0].default_value = (*lin(h), 1); mx = t.nodes.new('ShaderNodeMixShader'); mx.inputs[0].default_value = a; tr = t.nodes.new('ShaderNodeBsdfTransparent'); t.links.new(tr.outputs[0], mx.inputs[1]); t.links.new(e.outputs[0], mx.inputs[2]); t.links.new(mx.outputs[0], out.inputs[0]); m.surface_render_method = 'BLENDED'; return m
    for z, q in enumerate(FLAT):
        if q[0] == 't':
            _, text, x, y, size, h, font, align, rot = q; d = bpy.data.curves.new('t', 'FONT'); d.body = text; d.size = size * 1.35; d.align_x = align; d.font = bpy.data.fonts.load(font if '/' in font else WF + font, check_existing=True); ob = bpy.data.objects.new('t', d); ob.location = (x, -y, z * .5); ob.rotation_euler.z = math.radians(rot)
        else:
            if q[0] == 'l': _, x0, y0, x1, y1, w, h = q; r = 0; al = 1.; L = math.hypot(x1 - x0, y1 - y0); cx, cy, ww, hh, an = (x0 + x1) / 2, (y0 + y1) / 2, L, w, math.atan2(-(y1 - y0), x1 - x0)
            else: _, x, y, ww, hh, h, r, al = q; cx, cy, an = x + ww / 2, y + hh / 2, 0
            pts = [(sx * (ww / 2 - r) + r * math.cos(math.radians(a)), sy * (hh / 2 - r) + r * math.sin(math.radians(a))) for sx, sy, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)) for a in (range(a0, a0 + 91, 15) if r else (a0,))]
            me = bpy.data.meshes.new('b'); me.from_pydata([(px, py, 0) for px, py in pts], [], [list(range(len(pts)))]); ob = bpy.data.objects.new('b', me); ob.location = (cx, -cy, z * .5); ob.rotation_euler.z = an; d = me; q = (*q[:6], al) if q[0] == 'l' else q
        d.materials.append(em(h, 1. if q[0] == 't' else al)); sc.collection.objects.link(ob)
    p = os.path.join(bpy.app.tempdir, 'flat.png'); sc.render.filepath = p; bpy.ops.render.render(write_still=True, scene=sc.name); f = pixels(p); k = f[..., 3:]; return a[..., :3] * (1 - k) + f[..., :3] * k
# Paint -----------------------------------------------------------------------------------------
def blur(a, s):
    h, w = a.shape[:2]; fy = np.fft.fftfreq(h)[:, None]; fx = np.fft.rfftfreq(w)[None]; g = np.exp(-2 * (np.pi * s) ** 2 * (fx ** 2 + fy ** 2)); b = a if a.ndim == 3 else a[..., None]; r = np.stack([np.fft.irfft2(np.fft.rfft2(b[..., i]) * g, (h, w)) for i in range(b.shape[2])], -1); return r if a.ndim == 3 else r[..., 0]
def glow(a, over=.7, s=(6, 24, 70), k=.6): b = np.clip(a[..., :3] - over, 0, None) / (1 - over + 1e-6); return a[..., :3] + sum(blur(b * a[..., :3], q) for q in s) * k
def rough(h, w, s, seed=1): r = np.random.default_rng(seed); n = blur(r.standard_normal((h, w)).astype(np.float32), s); return n / n.std()
def fractal(h, w, seed=1, s=(2, 6, 18, 60)): return sum(rough(h, w, q, seed + i) * (i + 1) for i, q in enumerate(s)) / 6
def vignette(a, k=.4): y, x = np.mgrid[-1:1:a.shape[0] * 1j, -1:1:a.shape[1] * 1j]; return a * (1 - k * np.clip((x * x + y * y) / 2, 0, 1) ** 1.3)[..., None]
def boxmean(a, y0, y1, x0, x1):
    c = np.pad(np.cumsum(np.cumsum(np.pad(a, ((16, 16), (16, 16)) + ((0, 0),) * (a.ndim - 2), 'edge'), 0, np.float64), 1), ((1, 0), (1, 0)) + ((0, 0),) * (a.ndim - 2)); h, w = a.shape[:2]; Y = np.arange(h)[:, None] + 16; X = np.arange(w)[None] + 16; return (c[Y + y1 + 1, X + x1 + 1] - c[Y + y0, X + x1 + 1] - c[Y + y1 + 1, X + x0] + c[Y + y0, X + x0]) / ((y1 - y0 + 1) * (x1 - x0 + 1))
def daub(a, r):
    """Kuwahara: every point takes the calmest of the patches around it, which leaves strokes."""
    a = a[..., :3]; l = a @ np.array([.3, .59, .11]); best = np.full(l.shape, 1e9); out = a.copy()
    for y0, y1 in ((-r, 0), (0, r), (-r // 2, r // 2)):
        for x0, x1 in ((-r, 0), (0, r), (-r // 2, r // 2)):
            m = boxmean(a, y0, y1, x0, x1); v = boxmean(l * l, y0, y1, x0, x1) - boxmean(l, y0, y1, x0, x1) ** 2; k = v < best; best = np.where(k, v, best); out = np.where(k[..., None], m, out)
    return out
def finish(a, name): p = os.path.join(ROOT, 'concepts', name + '.png'); write_png(flat_on(a), p); print('PICTURE', p)
def cutout(o, high, px=560, edge=9, name='cut', card='fffdf6'):
    """One of the game's figures, photographed flat, with a white margin like something cut out of a printed sheet. Gives back a picture and its width for its height."""
    sc = bpy.context.scene; hid = {q: q.hide_render for q in sc.objects}; keep = family(o); cam = sc.camera; W0 = sc.world
    for q in sc.objects: q.hide_render = q not in keep
    ls = [light('SUN', (-5, 12, 10), (0, 0, 0), 3.0, 'fff4e2', 3), light('SUN', (7, 9, 3), (0, 0, 0), 1.1, 'dfe8ff', 3)]; world('b8bcc8', 'ffffff', .75); c = camera((0, 24, high * .62), (0, 0, high * .5), 40, high * 1.5); a = render(name, view='Standard', clearfilm=True, size=(px, px)); bpy.data.objects.remove(c)
    for l in ls: bpy.data.objects.remove(l)
    for q, v in hid.items(): q.hide_render = v
    for q in keep: bpy.data.objects.remove(q)
    sc.camera = cam; sc.world = W0; sc.render.resolution_x, sc.render.resolution_y = W, H; al = a[..., 3]; big = np.clip((blur(al, edge * .5) - .06) * 14, 0, 1); rgb = np.where(al[..., None] > .02, a[..., :3] / np.maximum(al[..., None], .02), 1); col = np.array([int(card[i:i + 2], 16) / 255 for i in (0, 2, 4)]); out = np.concatenate([rgb * al[..., None] + col * (1 - al[..., None]), big[..., None]], -1); p = os.path.join(bpy.app.tempdir, name + '_cut.png'); write_png(out, p); return p, high * 1.5
def stand(pic, loc, yaw=0, tilt=0, k=1., flip=False, back='c79a63', deep=.05):
    """A cut-out set up on its foot, with a thickness of card behind the print."""
    p, size = pic; size *= k; img = bpy.data.images.load(p, check_existing=True); objs = []
    for j in range(4):
        me = bpy.data.meshes.new('card'); h = size / 2; me.from_pydata([(-h, 0, 0), (h, 0, 0), (h, 0, size), (-h, 0, size)], [], [(0, 1, 2, 3)]); uv = me.uv_layers.new(); s = (1, 0) if flip else (0, 1)
        for i, q in enumerate([(s[0], 0), (s[1], 0), (s[1], 1), (s[0], 1)]): uv.data[i].uv = q
        m = bpy.data.materials.new('card'); m.use_nodes = True; t = m.node_tree; b = t.nodes['Principled BSDF']; b.inputs['Roughness'].default_value = .95; b.inputs['Specular IOR Level'].default_value = .1; x = t.nodes.new('ShaderNodeTexImage'); x.image = img; g = t.nodes.new('ShaderNodeMath'); g.operation = 'GREATER_THAN'; g.inputs[1].default_value = .5; t.links.new(x.outputs[1], g.inputs[0]); t.links.new(g.outputs[0], b.inputs['Alpha'])
        if j == 0: t.links.new(x.outputs[0], b.inputs['Base Color'])
        else: b.inputs['Base Color'].default_value = (*lin(back), 1)
        me.materials.append(m); o = bpy.data.objects.new('card', me); bpy.context.scene.collection.objects.link(o); R = Matrix.Rotation(math.radians(yaw), 4, 'Z') @ Matrix.Rotation(math.radians(tilt), 4, 'X'); o.matrix_world = Matrix.Translation(loc) @ R @ Matrix.Translation((0, j * deep / 3, -size * .165)); objs.append(o)
    return objs
