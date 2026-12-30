"""blender -b --factory-startup --python tools/make_cast.py -- <folder with the files of tools/cast.gd> [out.blend]
tools/rigs/characters.blend: everybody in the game, with everything they can do. Nobody in the game has an animation in a file, so tools/cast.gd has the game act all of it and writes down where every piece is; here that
becomes, for each of them, one mesh, one armature and one action a move. The actions stand one after another on an NLA track, so that Play shows all of it, and are in the action list by name.
Limbs have IK: a target for the end and a pole for the way the joint bends, with keys like the bones. The property IK on an armature object goes from 1, the targets, to 0, the bones as they were written down.
The game doesn't read this file. It's for looking, posing and exporting; what the game is made of comes from the other make_*.py."""
import base64, json, math, os, sys, time
import bpy, numpy as np
from mathutils import Matrix, Quaternion, Vector
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); ARGS = sys.argv[sys.argv.index('--') + 1:]; SRC = ARGS[0]; OUT = ARGS[1] if len(ARGS) > 1 else os.path.join(ROOT, 'tools', 'rigs', 'characters.blend'); T0 = time.time()
LOOK = json.load(open(os.path.join(ROOT, 'look.json'))); FPS = 30
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
for c in list(bpy.data.collections): bpy.data.collections.remove(c)
scene = bpy.context.scene; scene.render.fps = FPS; scene.name = 'Characters'

# What they are painted with: the three tones of the game's first colour scheme, in steps -----------------------------------------------------------
lin = lambda h: tuple(((v := int(h[i:i + 2], 16) / 255) <= .04045 and v / 12.92 or ((v + .055) / 1.055) ** 2.4) for i in (0, 2, 4)) + (1.,)
def material(kind):
    m = bpy.data.materials.get(kind)
    if m: return m
    tones = [lin(h.lstrip('#')) for h in LOOK['schemes']['A']['kinds'].get(kind, LOOK['schemes']['A']['kinds']['dark'])]; m = bpy.data.materials.new(kind); m.diffuse_color = tones[1]; m.use_nodes = True; t = m.node_tree; t.nodes.clear(); n = t.nodes.new
    d, s, r, e, o = n('ShaderNodeBsdfDiffuse'), n('ShaderNodeShaderToRGB'), n('ShaderNodeValToRGB'), n('ShaderNodeEmission'), n('ShaderNodeOutputMaterial'); d.inputs['Color'].default_value = (1, 1, 1, 1)
    r.color_ramp.interpolation = 'CONSTANT'; a = r.color_ramp.elements; a[0].position, a[0].color = 0., tones[0]; a[1].position, a[1].color = .12, tones[1]; q = a.new(.62); q.color = tones[2]
    for i, x in enumerate((d, s, r, e, o)): x.location = (i * 220, 0)
    for x, y in ((d.outputs[0], s.inputs[0]), (s.outputs[0], r.inputs[0]), (r.outputs[0], e.inputs[0]), (e.outputs[0], o.inputs[0])): t.links.new(x, y)
    m.use_backface_culling = False; return m

# Godot's axes to Blender's: x stays, y is up there and z is up here, and what looks along -z looks along +y ---------------------------------------
def vec(a): return np.stack([a[..., 0], -a[..., 2], a[..., 1]], -1)
def quat(a): return np.stack([a[..., 3], a[..., 0], -a[..., 2], a[..., 1]], -1)          # to w, x, y, z
def scale(a): return np.stack([a[..., 0], a[..., 2], a[..., 1]], -1)
def mul(a, b):
    w, x, y, z = np.moveaxis(a, -1, 0); W, X, Y, Z = np.moveaxis(b, -1, 0); return np.stack([w * W - x * X - y * Y - z * Z, w * X + x * W + y * Z - z * Y, w * Y - x * Z + y * W + z * X, w * Z + x * Y - y * X + z * W], -1)
def conj(a): return a * np.array([1., -1., -1., -1.])
def turn(q, v): return mul(mul(q, np.concatenate([np.zeros(v.shape[:-1] + (1,)), v], -1)), conj(q))[..., 1:]
def mats(t, q, s):   # n x 4 x 4
    w, x, y, z = np.moveaxis(q / np.linalg.norm(q, axis=-1, keepdims=True), -1, 0); m = np.zeros(t.shape[:-1] + (4, 4)); m[..., 3, 3] = 1.
    m[..., 0, 0], m[..., 0, 1], m[..., 0, 2] = 1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w); m[..., 1, 0], m[..., 1, 1], m[..., 1, 2] = 2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w); m[..., 2, 0], m[..., 2, 1], m[..., 2, 2] = 2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)
    m[..., :3, :3] *= s[..., None, :]; m[..., :3, 3] = t; return m
def thin(v, tol):
    """The fewest of these values from which straight lines come within tol of all the others."""
    n = len(v); keep = np.zeros(n, bool); keep[0] = keep[-1] = True; todo = [(0, n - 1)]
    if v.max() - v.min() <= tol: return np.array([0])
    while todo:
        a, b = todo.pop()
        if b - a < 2: continue
        d = np.abs(v[a + 1:b] - (v[a] + (v[b] - v[a]) * np.arange(1, b - a) / (b - a))); i = int(d.argmax())
        if d[i] > tol: keep[a + 1 + i] = True; todo += [(a, a + 1 + i), (a + 1 + i, b)]
    return np.nonzero(keep)[0]

LIMBS = [('Arm%s', 'Fore%s', 'Hand'), ('Upper%s', 'Fore%s', 'Hand'), ('Thigh%s', 'Shin%s', 'Foot'), ('Leg%s', 'Shin%s', 'Foot')]
def limbs(names):
    out = []; low = {n.lower(): n for n in names}
    for s in ('L', 'R', 'FL', 'FR', 'BL', 'BR'):
        for up, lo, end in LIMBS:
            u = low.get((up % s).lower()) or next((n for n in names if n.lower().endswith('_' + (up % s).lower())), None)
            if u: out.append((u, names.index(low[(lo % s).lower()]) if (lo % s).lower() in low else None, end + s));
    return [(names.index(u), l, e) for u, l, e in out]

WIDGETS = bpy.data.collections.new('Widgets'); scene.collection.children.link(WIDGETS)
def widget(name, pts, edges): me = bpy.data.meshes.new(name); me.from_pydata(pts, edges, []); o = bpy.data.objects.new(name, me); WIDGETS.objects.link(o); return o
CUBE = widget('W_target', [(x, y, z) for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)], [(0, 1), (0, 2), (0, 4), (1, 3), (1, 5), (2, 3), (2, 6), (3, 7), (4, 5), (4, 6), (5, 7), (6, 7)])
RING = [(math.cos(a) * .5, math.sin(a) * .5) for a in np.linspace(0, math.tau, 17)[:-1]]; BALL = widget('W_pole', [(x, y, 0) for x, y in RING] + [(x, 0, y) for x, y in RING] + [(0, x, y) for x, y in RING], [(k * 16 + i, k * 16 + (i + 1) % 16) for k in range(3) for i in range(16)])
raw = lambda s, t: np.frombuffer(base64.b64decode(s), t)
report = []

class Figure:
    def __init__(f, d, col, at):
        f.name = d['name']; f.d = d; f.names = [n['name'] for n in d['nodes']]; f.parent = [n['parent'] for n in d['nodes']]; N = len(f.names); r = np.array([n['rest'] for n in d['nodes']], float); f.rt, f.rq = vec(r[:, :3]), quat(r[:, 3:7]); f.rq /= np.linalg.norm(f.rq, axis=-1, keepdims=True)
        L = mats(f.rt, f.rq, np.ones((N, 3))); f.G = np.zeros((N, 4, 4))
        for i in range(N): f.G[i] = L[i] if f.parent[i] < 0 else f.G[f.parent[i]] @ L[i]
        f.build_mesh(col); f.limbs = limbs(f.names) if d['clips'] else []; f.at = at
        if d['clips']: f.build_rig(col)
        top = f.rig if d['clips'] else f.ob; top.location = at; top.rotation_euler = (0, 0, math.pi)
    def build_mesh(f, col):
        V, F, M, W, kinds, loops = [], [], [], [], [], []; f.low = {}
        for i, n in enumerate(f.d['nodes']):
            for s in n['mesh']:
                v, w, t = vec(raw(s['v'], '<f4').reshape(-1, 3).astype(float)), vec(raw(s['n'], '<f4').reshape(-1, 3).astype(float)), raw(s['f'], '<i4').reshape(-1, 3)[:, ::-1]
                if s['kind'] not in kinds: kinds.append(s['kind'])
                key, back = np.unique(np.round(v, 5), axis=0, return_inverse=True); base = len(V); back = back.reshape(-1); f.low.setdefault(i, []).append(key); V += list(map(tuple, key @ f.G[i][:3, :3].T + f.G[i][:3, 3])); W += [i] * len(key); w = w @ f.G[i][:3, :3].T
                for q in t:
                    a = back[q]
                    if len(set(a)) == 3: F.append(tuple(int(base + x) for x in a)); M.append(kinds.index(s['kind'])); loops += [tuple(w[x]) for x in q]
        me = bpy.data.meshes.new(f.name); me.from_pydata(V, [], F); [me.materials.append(material(k)) for k in kinds]; me.polygons.foreach_set('material_index', M); me.polygons.foreach_set('use_smooth', [True] * len(F)); me.normals_split_custom_set(loops); me.update(); f.ob = bpy.data.objects.new(f.name + (' mesh' if f.d['clips'] else ''), me); col.objects.link(f.ob); f.W = np.array(W); f.V = np.array(V)
        if f.d['clips']:
            for i, n in enumerate(f.names): g = f.ob.vertex_groups.new(name=n); ix = np.nonzero(f.W == i)[0].tolist(); g.add(ix, 1., 'REPLACE') if ix else None
    def build_rig(f, col):
        N = len(f.names); arm = bpy.data.armatures.new(f.name); f.rig = bpy.data.objects.new(f.name, arm); col.objects.link(f.rig); kids = [[j for j in range(N) if f.parent[j] == i] for i in range(N)]; inside = {u: l for u, l, _ in f.limbs if l is not None}; f.P = np.zeros((N, 4)); f.long = np.zeros(N); lower = {l for l in inside.values()} | {u for u, l, _ in f.limbs if l is None}
        for i in range(N):   # every bone along one of its own axes, so that a squash is still a squash; a limb that isn't built along one goes the way it goes
            own = np.concatenate(f.low[i]) if i in f.low else None; to = None
            if i in inside: to = f.rt[inside[i]]
            elif i in lower and own is not None: to = np.array([0, 0, own[:, 2].min()]) if abs(own[:, 2].min()) > abs(own[:, 2].max()) else np.array([0, 0, own[:, 2].max()])
            elif i in lower: to = np.array([0, 0, -.2])
            elif kids[i] and np.linalg.norm(f.rt[kids[i][0]]) > .03 and len(kids[i]) == 1: to = f.rt[kids[i][0]]
            elif own is not None: to = (own.min(0) + own.max(0)) / 2
            if to is None or np.linalg.norm(to) < .02: to = np.array([0, 0, .15])
            axis = np.zeros(3); k = int(np.abs(to).argmax()); axis[k] = np.sign(to[k])
            if i in inside and np.linalg.norm(np.cross(axis, to / np.linalg.norm(to))) > .02 or f.name.endswith('goat') and i in lower: axis = to / np.linalg.norm(to)
            f.P[i] = tuple(Vector((0, 1, 0)).rotation_difference(Vector(axis))); f.long[i] = max(.03, abs(float(np.dot(to, axis))))
        bpy.context.view_layer.objects.active = f.rig; bpy.ops.object.mode_set(mode='EDIT'); e = arm.edit_bones; f.B = np.zeros((N, 4, 4))
        for i, n in enumerate(f.names):
            f.B[i] = f.G[i] @ mats(np.zeros(3), f.P[i], np.ones(3)); b = e.new(n); b.head = (0, 0, 0); b.tail = (0, f.long[i], 0); b.matrix = Matrix(f.B[i]); b.length = f.long[i]; b.parent = e[f.names[f.parent[i]]] if f.parent[i] >= 0 else None; b.use_deform = True
        f.ctrl = []
        for u, l, end in f.limbs:
            tip = l if l is not None else u; at_ = (f.B[tip] @ np.array([0, f.long[tip], 0, 1]))[:3]; joint = f.B[u][:3, 3] if l is None else f.B[l][:3, 3]; reach = f.long[u] + (f.long[l] if l is not None else 0.); side = f.way(u, l)
            pole = joint + (f.G[u][:3, :3] @ side) * reach * 1.5; f.ctrl.append(dict(u=u, l=l, tip=tip, end=end, side=side, reach=reach, at=at_, pole=pole))
            for n, p in (('IK_' + end, at_), ('Pole_' + end, pole)): b = e.new(n); b.head = p; b.tail = p + f.B[0][:3, 1] * .1; m = f.B[0].copy(); m[:3, 3] = p; b.matrix = Matrix(m); b.length = max(.05, reach * .25); b.parent = e[f.names[0]]; b.use_deform = False
        bpy.ops.object.mode_set(mode='OBJECT'); mod = f.ob.modifiers.new('Armature', 'ARMATURE'); mod.object = f.rig; f.ob.parent = f.rig; sets = {k: arm.collections.new(k) for k in ('Body', 'Hanging', 'Controls')}
        for b in arm.bones: k = 'Controls' if b.name.startswith(('IK_', 'Pole_')) else 'Hanging' if b.name.startswith('Sp') else 'Body'; sets[k].assign(b); b.color.palette = {'Controls': 'THEME09', 'Hanging': 'THEME04', 'Body': 'DEFAULT'}[k]
        sets['Hanging'].is_visible = False; arm.display_type = 'STICK'; f.rig.show_in_front = True; f.rig['IK'] = 1.; f.rig.id_properties_ui('IK').update(min=0., max=1., description='1: hands and feet go where their targets are. 0: every bone as the game had it')
        for p in f.rig.pose.bones: p.rotation_mode = 'QUATERNION'
        for c in f.ctrl:
            q = f.rig.pose.bones[f.names[c['tip']]].constraints.new('IK'); q.name = 'IK'; q.target = q.pole_target = f.rig; q.subtarget = 'IK_' + c['end']; q.pole_subtarget = 'Pole_' + c['end']; q.chain_count = 1 if c['l'] is None else 2; q.use_stretch = False; q.iterations = 60; d = q.driver_add('influence').driver; d.type = 'AVERAGE'; v = d.variables.new(); v.targets[0].id = f.rig; v.targets[0].data_path = '["IK"]'; c['con'] = q
            s = turn(conj(f.P[c['u']]), c['side']); q.pole_angle = math.atan2(-s[2], s[0]) if False else math.atan2(s[2], s[0])   # where the pole is round the bone, from its x
            for n, w in (('IK_', CUBE), ('Pole_', BALL)): p = f.rig.pose.bones[n + c['end']]; p.custom_shape = w; p.custom_shape_scale_xyz = (.6,) * 3 if n == 'IK_' else (.35,) * 3; p.lock_scale = (True,) * 3
    def way(f, u, l):
        """Which way the joint goes when the limb bends, in the upper piece's own space, from everything it's seen to do. A limb of one piece has none: any will do, so it's the front."""
        front = np.array([0., 1., 0.])
        if l is None: return front
        q = np.concatenate([f.local(c)[1][:, l] for c in f.d['clips']]); a = np.array([0, 0, -1.]) if f.rt[l][2] < 0 else np.array([0, 0, 1.]); a = f.rt[l] / np.linalg.norm(f.rt[l]); b = turn(q, np.broadcast_to(a, (len(q), 3))); off = b - (b @ a)[:, None] * a; big = np.linalg.norm(off, axis=1); ok = big > .09
        if not ok.any(): return -front if 'Fore' in f.names[l] else front
        d = -off[ok] / big[ok][:, None]; m = d.mean(0); m /= max(1e-6, np.linalg.norm(m)); worst = float((d @ m).min()); report.append((f.name, f.names[l], 'bends %.0f to %.0f degrees' % (math.degrees(math.asin(min(1, big.min()))), math.degrees(np.arccos(np.clip((b @ a).min(), -1, 1)))), 'always the same way' if worst > .5 else 'BOTH WAYS %.2f' % worst)); return m
    def local(f, clip):
        a = raw(clip['data'], '<f4').reshape(clip['frames'], len(f.names), 10).astype(float); q = quat(a[..., 3:7]); return vec(a[..., :3]), q / np.maximum(1e-9, np.linalg.norm(q, axis=-1, keepdims=True)), scale(a[..., 7:])
    def world(f, clip):
        L = mats(*f.local(clip)); G = np.zeros_like(L)
        for i, p in enumerate(f.parent): G[:, i] = L[:, i] if p < 0 else G[:, p] @ L[:, i]
        return G
    def act(f, clip, start):
        t, q, s = f.local(clip); n = clip['frames']; loc = turn(conj(f.P)[None], turn(conj(f.rq)[None], t - f.rt[None])); rot = mul(mul(conj(f.P)[None], mul(conj(f.rq)[None], q)), f.P[None]); G = f.world(clip)
        P3 = mats(np.zeros((len(f.P), 3)), f.P, np.ones((len(f.P), 3)))[:, :3, :3] ** 2; sc = np.einsum('nji,fnj->fni', P3, s)
        for i in range(1, n): flip = (rot[i] * rot[i - 1]).sum(-1) < 0; rot[i][flip] *= -1
        a = bpy.data.actions.new('%s | %s' % (f.name, clip['name'])); a.use_fake_user = True; slot = a.slots.new(id_type='OBJECT', name=f.name); bag = a.layers.new('Layer').strips.new(type='KEYFRAME').channelbag(slot, ensure=True)
        def put(bone, what, vals, tol):
            for k in range(vals.shape[1]):
                ix = thin(vals[:, k], tol); fc = bag.fcurves.new('pose.bones["%s"].%s' % (bone, what), index=k, group_name=bone); fc.keyframe_points.add(len(ix)); fc.keyframe_points.foreach_set('co', np.stack([ix + 1., vals[ix, k]], 1).ravel()); fc.keyframe_points.foreach_set('interpolation', [1] * len(ix)); fc.update()
        for i, b in enumerate(f.names):
            k = 2. if b.startswith('Sp') else 1.
            if f.moves[0][i]: put(b, 'location', loc[:, i], 4e-4 * k)
            if f.moves[1][i]: put(b, 'rotation_quaternion', rot[:, i], 8e-4 * k)
            if f.moves[2][i]: put(b, 'scale', sc[:, i], 1.5e-3 * k)
        root = np.linalg.inv(G[:, 0] @ mats(np.zeros(3), f.P[0], np.ones(3))); rest = np.linalg.inv(f.B[0])
        # The target is where the end of the limb is, and the pole straight out from the line between its ends, on the side from which Blender measures it: by the bone's own x and z, squashed as they may be.
        pose = G @ mats(np.zeros((len(f.P), 3)), f.P, np.ones((len(f.P), 3)))[None]
        for c in f.ctrl:
            u = c['u']; hip = pose[:, u, :3, 3]; N = pose[:, u, :3, :3] / np.maximum(1e-9, np.linalg.norm(pose[:, u, :3, :3], axis=-2, keepdims=True)); k = c['con'].pole_angle; side = N[..., 0] * math.cos(k) + N[..., 2] * math.sin(k); tip = pose[:, c['tip'], :3, 3] + pose[:, c['tip'], :3, 1] * f.long[c['tip']]
            line = tip - hip; line /= np.maximum(1e-6, np.linalg.norm(line, axis=1, keepdims=True)); side = side - (side * line).sum(1, keepdims=True) * line; side /= np.maximum(1e-6, np.linalg.norm(side, axis=1, keepdims=True)); pole = (hip + tip) / 2 + side * c['reach'] * 1.5
            for w, p, r in (('IK_', tip, c['at']), ('Pole_', pole, c['pole'])): put(w + c['end'], 'location', np.einsum('fij,fj->fi', root, np.c_[p, np.ones(n)])[:, :3] - (rest @ np.append(r, 1.))[:3], 4e-4)
        strip = f.track.strips.new(clip['name'], start, a); strip.action_slot = slot; strip.extrapolation = 'HOLD' if start == 1 else 'HOLD_FORWARD'; strip.name = clip['name']; f.acts.append((a, bag)); return n
    def play(f):
        f.rig.animation_data_create(); f.track = f.rig.animation_data.nla_tracks.new(); f.track.name = 'Everything ' + f.name + ' does'; f.starts = []; f.acts = []; at = 1; every = [f.local(c) for c in f.d['clips']]; f.moves = [np.max([np.abs(t - f.rt).max((0, 2)) for t, q, s in every], 0) > 2e-4, np.max([1. - np.abs((q * f.rq).sum(-1)).min(0) for t, q, s in every], 0) > 1e-7, np.max([np.abs(s - 1.).max((0, 2)) for t, q, s in every], 0) > 1e-3]   # what never moves in any of them needs no keys
        for c in f.d['clips']: f.starts.append(at); at += f.act(c, at) + 8
        f.end = at
    def compare(f, ik):
        """How far the corners of the mesh are from where the game had them, at the worst, for every move."""
        f.rig['IK'] = float(ik); f.rig.update_tag(); out = []; back = np.linalg.inv(f.B); rest = np.linalg.inv(f.G); V = np.c_[f.V, np.ones(len(f.V))]; ix = np.random.default_rng(1).permutation(len(V))[:1500]; ix = np.union1d(ix, [np.nonzero(f.W == i)[0][k] for i in range(len(f.names)) if (f.W == i).any() for k in (0, -1)]); W = f.W[ix]; V = V[ix]
        for c, s in zip(f.d['clips'], f.starts):
            G = f.world(c); worst = (0., '')
            for k in range(0, c['frames'], 4):
                scene.frame_set(s + k); D = np.array([np.array(f.rig.pose.bones[n].matrix) for n in f.names]) @ back; far = np.linalg.norm((np.einsum('nij,nj->ni', (G[k] @ rest)[W], V) - np.einsum('nij,nj->ni', D[W], V))[:, :3], axis=1); i = int(far.argmax())
                if far[i] > worst[0]: worst = (float(far[i]), f.names[W[i]])
            out.append(worst)
        return out
    def switch(f, i, on): fc = f.acts[i][1].fcurves.new('["IK"]', index=0); fc.keyframe_points.add(1); fc.keyframe_points[0].co = (1., float(on)); fc.keyframe_points[0].interpolation = 'CONSTANT'; fc.update()

# Everybody, in rows ---------------------------------------------------------------------------------------------------------------------------------
people = {}
for p in ('knight', 'strings', 'ends', 'people', 'luggage', 'acts', 'lions', 'stage', 'figures'):
    for d in json.load(open(os.path.join(SRC, p + '.json'))):
        if d['name'] in people: assert [n['name'] for n in d['nodes']] == [n['name'] for n in people[d['name']]['nodes']], d['name']; people[d['name']]['clips'] += d['clips']
        else: people[d['name']] = d
ROWS = [('Knight and company', ['Knight', 'Mr. Loomis', 'Mrs. Stamps', 'Dell', 'Mr. Loomis as the goat', 'Practice dummy']), ('Luggage', ['Snapcase', 'Purse', 'Hatbox', 'Duffel', 'Hamper', 'Trunk']), ('The last fight', ['Wardrobe', 'Fitting', 'Coat']), ('The lion', ['Lion', 'Heads', 'Tails']), ('Deacon Possum\'s', [n for n in people if people[n]['kind'] == 'stage' and n != 'Practice dummy']), ('Small parts', [n for n in people if people[n]['kind'] == 'minor'])]
assert sorted(sum((r[1] for r in ROWS), [])) == sorted(people), set(people) ^ set(sum((r[1] for r in ROWS), []))
cast = []; y = 0.; font = material('pale')
for title, names in ROWS:
    row = bpy.data.collections.new(title); scene.collection.children.link(row); x = 0.; made = []
    for n in names:
        col = bpy.data.collections.new(n); row.children.link(col); f = Figure(people[n], col, (0, 0, 0)); lo, hi = f.V.min(0), f.V.max(0); wide = max(1.5 if d_['kind'] != 'stage' else 2.9, (hi[0] - lo[0]) + 1.) if (d_ := f.d)['clips'] else max(.5, hi[0] - lo[0] + .35); f.x = x + wide / 2; x += wide; f.wide = wide; f.deep = hi[1] - lo[1]; f.foot = lo[2]; f.mid = (lo + hi) / 2; made.append(f); cast.append(f)
        t = bpy.data.curves.new(n + ' name', 'FONT'); t.body = n; t.size = .22 if f.d['clips'] else .1; t.align_x = 'CENTER'; f.label = bpy.data.objects.new(n + ' name', t); t.materials.append(font); col.objects.link(f.label)
    for f in made:
        top = f.rig if f.d['clips'] else f.ob; still = not f.d['clips']; top.location = (f.x - x / 2 + (f.mid[0] if still else 0), y + (f.mid[1] if still else 0), -f.foot if still else 0); f.label.rotation_euler = (math.pi / 2, 0, 0); f.label.location = (f.x - x / 2, y - min(2.2, f.deep / 2 + .2) if not still else y - .4, -.42 if not still else -.2)
    y += {'Luggage': 7., 'The last fight': 11., 'The lion': 10.}.get(title, 6.)
print('CAST built', len(cast), 'figures in %.0f s' % (time.time() - T0))
for f in cast:
    if f.d['clips']: f.play()
scene.frame_start = 1; scene.frame_end = max(f.end for f in cast if f.d['clips']); print('CAST', sum(len(f.d['clips']) for f in cast), 'moves in %.0f s' % (time.time() - T0))

# Whether it is what the game does -------------------------------------------------------------------------------------------------------------------
for r in report: print('JOINT', *r, sep=' | ')
WIDGETS.hide_render = True; bpy.context.view_layer.layer_collection.children['Widgets'].hide_viewport = True
if 'nocheck' not in ARGS:
    others = [f for f in cast if f.d['clips']]
    for f in others:   # one at a time, or every picture is all of them
        for o in others: o.rig.hide_viewport = o.ob.hide_viewport = o is not f
        f.ob.hide_viewport = True; a = f.compare(0); b = f.compare(1); tall = f.V[:, 2].max() - f.V[:, 2].min(); off = [i for i, q in enumerate(b) if q[0] > tall * .045]; w = int(np.argmax([q[0] for q in a])); far = max(b)[0] if f.ctrl else 0.
        if f.ctrl: [f.switch(i, i not in off) for i in range(len(b))]
        f.rig['IK'] = 1.; print('SAME | %s | %d moves | bones within %.4f m (%s, %s) | %d limbs, IK within %.3f m in %d moves; off in %s' % (f.name, len(b), a[w][0], f.d['clips'][w]['name'], a[w][1], len(f.ctrl), max([q[0] for i, q in enumerate(b) if i not in off] or [0]), len(b) - len(off), ', '.join('%s (%.2f %s)' % (f.d['clips'][i]['name'], *b[i]) for i in off) or 'none'))
    for o in others: o.rig.hide_viewport = o.ob.hide_viewport = False

# To look at it by -----------------------------------------------------------------------------------------------------------------------------------
sun = bpy.data.lights.new('Sun', 'SUN'); sun.energy = 3.2; so = bpy.data.objects.new('Sun', sun); so.rotation_euler = (math.radians(52), 0, math.radians(-38)); scene.collection.objects.link(so)
cam = bpy.data.cameras.new('Camera'); co = bpy.data.objects.new('Camera', cam); cam.type = 'ORTHO'; cam.ortho_scale = 52; cam.clip_end = 300; tilt = math.radians(50); co.location = (0, 21 - 80 * math.sin(tilt), 80 * math.cos(tilt)); co.rotation_euler = (tilt, 0, 0); scene.collection.objects.link(co); scene.camera = co
w = bpy.data.worlds.new('World') if not scene.world else scene.world; scene.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (*lin(LOOK['schemes']['A']['kinds']['navy'][0].lstrip('#'))[:3], 1); scene.view_settings.view_transform = 'Standard'
txt = bpy.data.texts.new('READ ME'); txt.write("""Everybody in Overpacked, with everything they can do.

Press Play: each of them goes through all their moves, one after another, on their own NLA track.
One move by itself: select an armature, and pick its action in the Action Editor ("Knight | Run"). Mute the NLA track first, or press the star beside it.

In the game nobody has a stored animation. The code works each pose out as it goes, and tools/cast.gd wrote down what it did, 30 times a second.
They stay on the spot, facing the front view. Jumps go up and down; how far anybody runs is up to you.

IK: IK_ bones are where a hand or foot goes, Pole_ bones are which way the elbow or knee points. Both have keys.
The property IK on each armature object (Object Properties, Custom Properties): 1 follows the targets, 0 follows the bones exactly as the game had them.
Every action has a key for it: 0 in those where the whole figure is squashed or stretched so far that IK can't follow, and 1 in the others. To pose one of those with IK, set that key to 1.
Limbs of a single piece (the knight's, the wardrobe's, the coat's, the band's) have a target and a pole too, but no knee or elbow to bend.

Bones that begin with Sp hang loose (plumes, straps, manes) and are in a hidden bone collection.
What isn't in use at the moment, such as the second sword or the other three mouths, is scaled down to nothing.
Made by tools/make_cast.py. The game doesn't read this file.
"""); txt.cursor_set(0)
scene.frame_set(1); bpy.ops.object.select_all(action='DESELECT'); os.makedirs(os.path.dirname(OUT), exist_ok=True)
for b in (bpy.data.brushes, bpy.data.linestyles):
    for q in list(b): b.remove(q) if not q.use_fake_user else None
bpy.ops.wm.save_as_mainfile(filepath=OUT, compress=False)
import re, zstandard; raw_ = open(OUT, 'rb').read(); raw_ = re.sub(rb'[A-Z]:[\\/]Users[\\/][^\0]*', lambda m: b'//' + b'\0' * (len(m.group(0)) - 2), raw_)   # Blender writes down folders of this PC, which are nobody's business
open(OUT, 'wb').write(zstandard.ZstdCompressor(level=12).compress(raw_)); print('CAST saved %s, %.1f MB (%.1f open), %d moves, frames 1 to %d, %.0f s' % (os.path.basename(OUT), os.path.getsize(OUT) / 1e6, len(raw_) / 1e6, len(bpy.data.actions), scene.frame_end, time.time() - T0))
