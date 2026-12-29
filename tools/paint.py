"""Textures and shapes for what is made after photographs: make_shrine.py and make_town.py use it.
A texture holds no colours. Red says which kind of thing a point is, as a number from look.json, green how much lighter or darker it is than the light makes it (128 for neither), and blue whether it's carved,
so that everything changes with the round. Run make_yard.py first: look.json has the kinds."""
import sys, os, json, zlib, struct; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from mystery import *; from mystery import _rod
from lib import put, clear
LOOK = json.load(open(os.path.join(ROOT, 'look.json'))); IDX = {k: i for i, k in enumerate(LOOK['kinds'])}
[PAL.setdefault(k, '888888') for k in list(KIND) + LOOK['kinds']]; rnd = random.Random(0); rng = np.random.default_rng(0)
SET = dict(to='models/shrine', turn=Matrix(), yaw=(0, 0, 0), scale={})   # the folder, which way it all stands, and how many metres a texture covers: 3.2 if it doesn't say
def begin(seed, to): clear(); rnd.seed(seed); rng.bit_generator.state = np.random.default_rng(seed).bit_generator.state; SET['to'] = to

N = 128
def val(cells, n=N, cy=None):
    """Smooth noise that repeats, 0 to 1."""
    cy = cy or cells; g = rng.random((cy, cells)); y, x = np.mgrid[0:n, 0:n] / n; x = x * cells; y = y * cy; i, j = x.astype(int), y.astype(int); f, h = x - i, y - j; f = f * f * (3 - 2 * f); h = h * h * (3 - 2 * h)
    a = lambda dy, dx: g[(j + dy) % cy, (i + dx) % cells]; return (a(0, 0) * (1 - f) + a(0, 1) * f) * (1 - h) + (a(1, 0) * (1 - f) + a(1, 1) * f) * h
def fbm(c, n=N, cy=None): v = val(c, n, cy) * .55 + val(c * 2, n, cy and cy * 2) * .28 + val(c * 4, n, cy and cy * 4) * .17; return (v - v.min()) / (v.max() - v.min())
class Tex:
    def __init__(s, kind, n=N, carved=False): s.carved = carved; s.k = np.full((n, n), IDX[kind]); s.t = np.zeros((n, n)); s.n = n
    def kind(s, where, kind): s.k[where] = IDX[kind]; return s
    def tone(s, where, d): s.t[where] += d; return s
    def dab(s, x, y, rx, ry, kind=None, d=None, turn_=0.):
        """An oval that goes on over the edge."""
        Y, X = np.mgrid[0:s.k.shape[0], 0:s.k.shape[1]]; h, w = s.k.shape; dx = (X + .5 - x + w / 2) % w - w / 2; dy = (Y + .5 - y + h / 2) % h - h / 2; c, q = math.cos(turn_), math.sin(turn_); m = ((dx * c + dy * q) / rx) ** 2 + ((dy * c - dx * q) / ry) ** 2 < 1
        if kind: s.k[m] = IDX[kind]
        if d is not None: s.t[m] = d
        return s
    def save(s, name):
        os.makedirs(os.path.join(ROOT, SET['to']), exist_ok=True); px = np.zeros((*s.k.shape, 3), np.uint8); px[..., 0] = s.k; px[..., 1] = np.clip(128 + s.t * 40, 0, 255).astype(np.uint8); px[..., 2] = np.uint8(255 * s.carved); png(os.path.join(ROOT, SET['to'], name + '.png'), px); ALL[name] = s
def png(path, px):
    h, w = px.shape[:2]; raw = b''.join(b'\0' + px[y].tobytes() for y in range(h)); c = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d)); open(path, 'wb').write(b'\x89PNG\r\n\x1a\n' + c(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + c(b'IDAT', zlib.compress(raw, 9)) + c(b'IEND', b''))
ALL = {}
def rock(name, base, other, much, lichen, layers=17):
    """Schist: thin layers that wander, chips, the odd patch of another stone, and what grows on it."""
    t = Tex(base); y = np.mgrid[0:N, 0:N][0] / N; w = fbm(3); lay = (y * layers + w * 3.2) % 1; t.tone(lay < .13, -.75); t.tone((lay > .13) & (lay < .3), .45); f = fbm(5); t.tone(f > .68, .6); t.tone(f < .27, -.6); t.kind(fbm(4) > 1 - much, other)
    if lichen: g = fbm(4); m = g > 1 - lichen; t.kind(m, 'lichen'); t.t[m] = 0; t.tone(m & (fbm(9) > .62), .7); t.tone(m & (fbm(9) < .3), -.7)
    for i in range(26): t.dab(rnd.uniform(0, N), rnd.uniform(0, N), rnd.uniform(.7, 2.2), rnd.uniform(.6, 1.1), None, rnd.choice((-.9, -.9, .8)))
    t.save(name); return t
def sheet(to, wide=8):
    A = LOOK['schemes']['A']['kinds']; pal = np.array([[[int(A[k][j][i:i + 2], 16) for i in (0, 2, 4)] for j in range(3)] for k in LOOK['kinds']]); out = np.full((-(-len(ALL) // wide) * 280, wide * 280, 3), 26, np.uint8)
    for i, (n, t) in enumerate(ALL.items()): tone = np.clip(np.round(1.1 + t.t), 0, 2).astype(int); c = pal[t.k, tone]; z = 256 // max(c.shape[:2]); c = c.repeat(z, 0).repeat(z, 1).astype(np.uint8); y, x = i // wide * 280 + 12, i % wide * 280 + 12; out[y:y + c.shape[0], x:x + c.shape[1]] = c
    png(os.path.join(ROOT, to), out)
def finish(s, name, uv=None, parent=None, pivot=(0, 0, 0)):
    """Makes the object, and lays the textures on it: from whichever side a face looks to, and from somewhere else for every stone."""
    mats = list(s.mats); s.mats = []; o = s.at(name, pivot, parent)
    for n in mats: o.data.materials.append(ANY[n])
    me = o.data; painted = [m.startswith('T_') for m in mats]
    if not any(painted): return o
    b = bmesh.new(); b.from_mesh(me); lay = b.loops.layers.uv.new('UVMap'); seen = {}; b.faces.ensure_lookup_table(); back = SET['turn'].to_3x3().inverted(); island = 0
    for f in b.faces:
        if f.index in seen: continue
        island += 1; todo = [f]; seen[f.index] = island
        while todo:
            for e in todo.pop().edges:
                for q in e.link_faces:
                    if q.index not in seen: seen[q.index] = island; todo.append(q)
    off = [(rnd.random(), rnd.random()) for _ in range(island + 1)]
    for f in b.faces:
        m = mats[f.material_index]
        if not m.startswith('T_'): continue
        k = SET['scale'].get(m[2:], 3.2); n = back @ f.normal; ax = max(range(3), key=lambda i: abs(n[i])); o_ = off[seen[f.index]]
        for l in f.loops:
            q = back @ (l.vert.co + Vector(pivot)); u, v = ((q.y, q.z), (q.x, q.z), (q.y, q.x))[ax]; l[lay].uv = uv(q, n) if uv else (u / k + o_[0], v / k + o_[1])
    b.to_mesh(me); b.free(); return o
def stone(s, at, size, mat, rot=None, rough=.05, bevel=.035):
    """No two alike: a box whose corners have all been knocked about."""
    b = bmesh.new(); bmesh.ops.create_cube(b, size=1); k = min(size)
    for v in b.verts: v.co = Vector([v.co[i] * size[i] + rnd.uniform(-1, 1) * min(rough, k * .22) for i in range(3)])
    s._take(b, mat, at, rot or SET['yaw'], min(bevel, k * .24), 1)
def leaf(s, at, n, size, mat, kinds=1):
    """One leaf: five corners, folded along the middle."""
    n = Vector(n).normalized(); u = n.cross(Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1)))).normalized(); w = n.cross(u); b = bmesh.new(); o = Vector(at); q = [o + u * size * .62, o + (w * .5 + u * .12) * size + n * size * .12, o + (w * .32 - u * .42) * size, o - u * size * .4, o + (-w * .32 - u * .42) * size, o + (-w * .5 + u * .12) * size + n * size * .12]; v = [b.verts.new(k) for k in q]; b.faces.new((v[0], v[1], v[2], v[3])); b.faces.new((v[0], v[3], v[4], v[5])); s._take(b, mat, (0, 0, 0), None, 0, 1)
def export(path):
    for o in bpy.data.objects:
        if 'pivot' in o: del o['pivot']
    bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, path), export_format='GLB', export_apply=True, export_yup=True, export_animations=False, export_cameras=False, export_lights=False, export_texcoords=True, export_extras=False)
    print('MADE', path, len(bpy.data.objects), 'pieces', sum(len(o.data.polygons) for o in bpy.data.objects if o.type == 'MESH'), 'faces')
