"""What Wednesday and Thursday are both built with: where things are along the line, how high the ground is, boards and shakes and asphalt, roofs, rails, trees, and what the game has to know about them.
u goes out from the track and w along it, away from the yard. begin() of paint.py first, then settle() with the heights."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from paint import *; from paint import _rod
YARD = json.load(open(os.path.join(ROOT, 'arena.json'))); UN, TK = YARD['under'], YARD['train']; FONT = 'C:/Windows/Fonts/ariblk.ttf'
A0 = UN['yaw']; R0 = Matrix.Rotation(math.radians(A0), 4, 'Z'); yaw = lambda t=0: (0, 0, A0 + t)
def P(u, w, z): return tuple(R0 @ Vector((u, -w, z)))
def V(u, w, z): return R0 @ Vector((u, -w, z))
SET.update(turn=R0, yaw=yaw())
data = dict(solids=[], decks=[], links=[], mouths=[], doors=[], movers=[], pads=[], lamps=[])
STEP = .5; GRID = {}; ease = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def settle(u0, w0, h): GRID.update(u0=u0, w0=w0, h=h); data.update(u0=u0, w0=w0, step=STEP, nu=h.shape[0], nw=h.shape[1], u1=float(u0 + (h.shape[0] - 1) * STEP), w1=float(w0 + (h.shape[1] - 1) * STEP), h=[int(round(v * 100)) for v in h.flatten()])

# Textures ---------------------------------------------------------------------------------------------------------------
Y_, X_ = np.mgrid[0:N, 0:N]
def grooves(name, kind, wide, deep, streaks=.5):
    """Boards on end, with the weather in them."""
    t = Tex(kind); g = val(64, cy=2); t.tone(g > .82, .5); t.tone(g < .2, -.45); f = fbm(16, cy=1); t.tone(f > .74, .4); t.tone(f < .22, -.4)
    for i in range(N // wide): t.t[:, i * wide:(i + 1) * wide] += rnd.uniform(-.28, .28) * streaks
    t.tone(X_ % wide == 0, -deep); t.tone(X_ % wide == 1, .35); return t
def courses(name, kind, high, lo, hi, much, ragged, extra=()):
    """Shakes or shingles: course on course, each piece with its own idea of where to stop."""
    t = Tex(kind); n = N // high
    for r in range(n):
        x = rnd.randrange(8); end = x + N
        while x < end:
            w = min(rnd.randint(lo, hi), end - x); w = end - x if end - x - w < lo else w; d = rnd.uniform(-much, much * .9); low = rnd.randint(0, ragged); k = next((e for e, p_ in extra if rnd.random() < p_), None)
            for c in range(w):
                q = (x + c) % N
                for y in range(high): t.t[(r * high + y + low) % N, q] = d + (.35 if y == 1 else 0) - (.9 if y == high - 1 else 0) - (.75 if c == 0 else 0)
                if k: t.k[[(r * high + y + low) % N for y in range(2, high - 1)], q] = IDX[k]
            x += w
    return t
def asphalt(name, base, cracks, leaves):
    t = Tex('tar'); t.t[:] = base; f = val(64); t.tone(f > .82, .55); t.tone(f < .16, -.55); g = fbm(2); t.tone(g > .64, .45); t.tone(g < .27, -.4); c = np.abs(fbm(2) - .5); t.tone((c < cracks) & (fbm(3) > .4), -1.)
    for i in range(leaves): t.dab(rnd.uniform(0, N), rnd.uniform(0, N), rnd.uniform(1.4, 2.6), rnd.uniform(1., 1.6), 'leaf', rnd.choice((-.4, .2, .5)), rnd.uniform(0, 3.1))
    t.save(name)
def cobble(name, n, kinds, line, much):
    """Stones of every shape, fitted: whichever middle is nearest, and mortar where two are as near."""
    pts = np.array([((i % n + rnd.uniform(.1, .9)) * N / n, (i // n + rnd.uniform(.1, .9)) * N / n) for i in range(n * n)]); d = np.stack([np.hypot((X_ - x + N / 2) % N - N / 2, ((Y_ - y + N / 2) % N - N / 2) * 1.25) for x, y in pts]); o = np.argsort(d, 0); near, two = np.take_along_axis(d, o[:2], 0); t = Tex(kinds[0])
    for i in range(n * n): m = o[0] == i; t.k[m] = IDX[rnd.choice(kinds)]; t.t[m] = rnd.uniform(-much, much)
    f = fbm(8); t.tone(f > .7, .4); t.tone(f < .28, -.4); m = two - near < line; t.k[m] = IDX['concrete']; t.t[m] = -.9; return t
def grass(name, base, dots, stalks, leaves, dead):
    t = Tex('turf'); t.t[:] = base; f = fbm(4); t.tone(f > .64, .4); t.tone(f < .32, -.4)
    for i in range(420): x, y, d = rnd.randrange(N), rnd.randrange(N), rnd.choice((-.8, .6, .7)); [t.t.__setitem__(((y + k) % N, x), d) for k in range(rnd.randint(2, 4))]
    if dead: t.kind(fbm(3) > 1 - dead, 'habit')
    for i in range(stalks): x, y = rnd.randrange(N), rnd.randrange(N); a = rnd.uniform(-.6, .6); l = rnd.randint(3, 7); [(t.k.__setitem__(((y + k) % N, int(x + k * a) % N), IDX['straw']), t.t.__setitem__(((y + k) % N, int(x + k * a) % N), .3)) for k in range(l)]
    for i in range(leaves): t.dab(rnd.uniform(0, N), rnd.uniform(0, N), rnd.uniform(1.5, 3.), rnd.uniform(1., 1.7), rnd.choice(('leaf', 'leaf', 'habit')), rnd.choice((-.5, 0, .5)), rnd.uniform(0, 3.1))
    t.save(name)

# The ground ---------------------------------------------------------------------------------------------------------------
def G(u, w):
    """How high the ground is there, by the same triangles as in the game."""
    H = GRID['h']; a, b = np.clip((u - GRID['u0']) / STEP, 0, H.shape[0] - 1.001), np.clip((w - GRID['w0']) / STEP, 0, H.shape[1] - 1.001); i, j = int(a), int(b); f, g = a - i, b - j
    return float(H[i, j] + (H[i + 1, j] - H[i, j]) * f + (H[i + 1, j + 1] - H[i + 1, j]) * g if f >= g else H[i, j] + (H[i, j + 1] - H[i, j]) * g + (H[i + 1, j + 1] - H[i, j + 1]) * f)
def earth(what):
    """The ground itself, by the same triangles, each square of whatever what() says."""
    H = GRID['h']; GU, GW = GRID['u0'] + np.arange(H.shape[0]) * STEP, GRID['w0'] + np.arange(H.shape[1]) * STEP; s = Shape(); cells = {}
    for i in range(len(GU) - 1):
        for j in range(len(GW) - 1): cells.setdefault(what(GU[i] + .25, GW[j] + .25), []).append((i, j))
    for mat, all_ in cells.items():
        b = bmesh.new(); vs = {}; v = lambda i, j: vs.get((i, j)) or vs.setdefault((i, j), b.verts.new(P(GU[i], GW[j], H[i, j])))
        for i, j in all_: b.faces.new((v(i, j), v(i + 1, j), v(i + 1, j + 1))); b.faces.new((v(i, j), v(i + 1, j + 1), v(i, j + 1)))
        s._take(b, mat, (0, 0, 0), None, 0, 1)
    finish(s, 'Ground')
def crag(edge, mid, straight):
    """The rock it all stands on, down into the fog."""
    rows = []; s = Shape()
    for z, out in ((None, 0.), (-.5, .35), (-1.9, 1.), (-4.2, .5), (-7., -.6), (-10., -2.4)):
        row = []
        for u, w in edge:
            d = Vector((u - mid[0], w - mid[1])).normalized(); o = 0 if z is None else out + rnd.uniform(-.35, .45); o = min(o, 0) - .1 if straight(u) else o; row.append((u + d.x * o, w + d.y * o, G(u, w) - .015 if z is None else G(u, w) + z + rnd.uniform(-.2, .2)))
        rows.append(row)
    b = bmesh.new(); vs = [[b.verts.new(P(*q)) for q in r] for r in rows]; n = len(edge); [b.faces.new((p_[i], p_[(i + 1) % n], q[(i + 1) % n], q[i])) for p_, q in zip(vs, vs[1:]) for i in range(n)]; s._take(b, 'rock', (0, 0, 0), None, 0, 1); finish(s, 'Rock')
def lay(s, left, right, mat, lift=.03, n=16, m=10):
    """A drive: from one edge to the other, each of them a line of (u, w), lying on the ground."""
    b = bmesh.new(); at = lambda line, t: (float(np.interp(t, np.linspace(0, 1, len(line)), [q[0] for q in line])), float(np.interp(t, np.linspace(0, 1, len(line)), [q[1] for q in line]))); g = []
    for i in range(n + 1):
        a, c = at(left, i / n), at(right, i / n); g.append([b.verts.new(P(a[0] + (c[0] - a[0]) * j / m, a[1] + (c[1] - a[1]) * j / m, G(a[0] + (c[0] - a[0]) * j / m, a[1] + (c[1] - a[1]) * j / m) + lift)) for j in range(m + 1)])
    for i in range(n): [b.faces.new((g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1])) for j in range(m)]
    s._take(b, mat, (0, 0, 0), None, 0, 1)

# Pieces ---------------------------------------------------------------------------------------------------------------
def bx(s, size, at, mat, bevel=.02, t=0, tilt=None, top=(1, 1)): s.box(size, P(*at), mat, bevel, tilt or yaw(t), top)
def rod(s, a, b, r, mat): s._take(_rod(V(*a), V(*b), r), mat, (0, 0, 0), None, 0, 1)
def slab(s, pts, mat, thick=.14, edge=None, into=None):
    """A flat piece with any outline, made thick downwards, or the way into says; its edge may be of something else."""
    b = bmesh.new(); q = [V(*p_) for p_ in pts]; n = Vector()
    for i in range(len(q)): a, c = q[i], q[(i + 1) % len(q)]; n += a.cross(c)
    n.normalize(); n = -n if n.z < 0 or abs(n.z) < 1e-4 and (R0.inverted() @ n).x > 0 else n; n = n if into is None else -(V(*into) - V(0, 0, 0)).normalized(); top = [b.verts.new(v) for v in q]; low = [b.verts.new(v - n * thick) for v in q]; b.faces.new(top); b.faces.new(low[::-1]); m = len(q)
    if edge:
        s._take(b, mat, (0, 0, 0), None, 0, 1); b = bmesh.new(); top = [b.verts.new(v + n * .012) for v in q]; low = [b.verts.new(v - n * (thick + .012)) for v in q]
    [b.faces.new((top[i], low[i], low[(i + 1) % m], top[(i + 1) % m])) for i in range(m)]; s._take(b, edge or mat, (0, 0, 0), None, 0, 1)
def words(s, text, size, at, mat, turn_=-90, depth=.02): s.text(text, size, P(*at), mat, (90, 0, A0 + turn_), depth, FONT)   # -90 looks towards the track, 90 towards the houses
def gang(s, a, b, wide, mat, rail=.95, every=.5, plank='metal'):
    """A way across: planks on two beams, with a rail on both sides."""
    A, B = Vector(a), Vector(b); D_ = B - A; f = Vector((D_.x, D_.y, 0)).normalized(); q = Vector((-f.y, f.x, 0)); n = int(D_.length / every); an = math.degrees(math.atan2(-f.y, f.x)); til = -math.degrees(math.atan2(D_.z, math.hypot(D_.x, D_.y)))
    for i in range(n): c = A.lerp(B, (i + .5) / n); s.box((D_.length / n - .03, wide, .1), P(c.x, c.y, c.z - .05), plank if i % 2 or plank == 'metal' else 'plank2', .01, (0, til, A0 + an))
    for o in (-1, 1):
        e = q * o * (wide / 2 - .04); rod(s, A + e - Vector((0, 0, .17)), B + e - Vector((0, 0, .17)), .08, mat)
        if rail: m = max(2, int(D_.length / 1.7)); [rod(s, A.lerp(B, i / m) + e, A.lerp(B, i / m) + e + Vector((0, 0, rail)), .05, mat) for i in range(m + 1)]; rod(s, A + e + Vector((0, 0, rail)), B + e + Vector((0, 0, rail)), .055, mat)
def strings(s, a, b, every=.2, long=(.1, .34)):
    """Icicles of light along an edge, not all of the same length."""
    a, b = Vector(a), Vector(b); n = int((b - a).length / every); rod(s, a, b, .014, 'pale')
    for i in range(n): q = a.lerp(b, (i + .5) / n); l = rnd.uniform(*long); rod(s, q, q - Vector((0, 0, l)), .02, 'lamp' if i % 3 else 'marble')
def swing(name, style, pts, mat, r0, r1, end=None):
    n = None
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        h = Shape(); f = i / max(1, len(pts) - 2)
        for m in (mat if isinstance(mat, list) else [mat]): h._take(_rod(V(*a), V(*b), r0 + (r1 - r0) * f), m, (0, 0, 0), None, 0, 1)
        if end and i == len(pts) - 2: end(h, b)
        n = finish(h, 'Sp%s_%s_%d' % (style, name, i), None, n, P(*a))
def post(s, u, w, high):
    z = G(u, w); s.cyl(.05, high, P(u, w, z + high / 2), 'dark', seg=8, bevel=0); s.cyl(.12, .36, P(u, w, z + high + .2), 'lamp', r2=.15, seg=8, bevel=0); s.cyl(.22, .12, P(u, w, z + high + .43), 'dark', r2=.05, seg=8, bevel=0); data['lamps'].append([u, w, z + high + .2, 5.5, 2.2]); round_(u, w, .1, z, z + high + .5, see=1, nav=0)

# What the game has to know ---------------------------------------------------------------------------------------------------------------
def solid(u0, u1, w0, w1, y0, y1, **k): data['solids'].append(dict(k='box', u0=round(u0, 3), u1=round(u1, 3), w0=round(w0, 3), w1=round(w1, 3), y0=round(y0, 3), y1=round(y1, 3), **k))
def round_(u, w, r, y0, y1, **k): data['solids'].append(dict(k='round', u=round(u, 3), w=round(w, 3), r=round(r, 3), y0=round(y0, 3), y1=round(y1, 3), **k))
def deck(name, k, **q): data['decks'].append(dict(name=name, k=k, **q))
def link(a, b, how): data['links'].append([a, b, how])
def span(name, a, b, wide, **k): deck(name, 'span', a=[round(float(q), 3) for q in a], b=[round(float(q), 3) for q in b], wide=wide, **k)

# What grows ---------------------------------------------------------------------------------------------------------------
def hemlock(s, u, w, high, r, z=None, low=.12):
    """Boughs that droop, tier over tier."""
    z = G(u, w) if z is None else z; O = V(u, w, z); s.cyl(.13 + high * .009, high * .9, tuple(O + Vector((0, 0, high * .45))), 'trunk', r2=.04, seg=7, bevel=0); n = int(high * 1.05); round_(u, w, .3, z - .5, z + 3, see=1)
    for i in range(n):
        f = i / (n - 1); h = high * (low + (1 - low) * f); q = r * (1 - f) ** .8 * rnd.uniform(.85, 1.12) + .12; m = 8 if q > 1.2 else 6; b = bmesh.new(); t0 = rnd.uniform(0, 6.3); c = b.verts.new(O + Vector((0, 0, h + .32 * q + .1))); e = []
        for k in range(m * 2): a = t0 + k * math.pi / m + rnd.uniform(-.1, .1); l = q * (rnd.uniform(.86, 1.1) if k % 2 == 0 else rnd.uniform(.42, .58)); e.append(b.verts.new(O + Vector((math.cos(a) * l, math.sin(a) * l, h - (.24 * l if k % 2 == 0 else .02) + rnd.uniform(-.08, .08)))))
        [b.faces.new((c, e[k], e[(k + 1) % (2 * m)])) for k in range(2 * m)]; s._take(b, 'T_needle', (0, 0, 0), None, 0, 1)
def spruce(s, u, w, high, r): z = G(u, w); [s.cyl(r * (1 - k * .115), high * .2, P(u, w, z + high * (.1 + k * .115)), 'T_needle', r2=r * (1 - k * .115) * .62, seg=11, bevel=0, rot=(0, 0, k * 23)) for k in range(8)]; round_(u, w, r * .72, z - .3, z + high * .8, see=1)
def bare(s, u, w, high, leaves=0, seed=1):
    q = random.Random(seed); a = V(u, w, G(u, w) - .15); tips = []; round_(u, w, .28, a.z, a.z + 3, see=1)
    def grow(a, d_, l, r, n):
        b = a + d_ * l; s._take(_rod(a, b, r), 'beam', (0, 0, 0), None, 0, 1)
        if n == 0: tips.append(b); return
        for k in range(3 if n > 2 and q.random() < .5 else 2): t = Vector((q.uniform(-1, 1), q.uniform(-1, 1), q.uniform(-.2, .8))); grow(b, (d_ + t * (.66 if k else .3)).normalized(), l * q.uniform(.7, .9), r * (.72 if k == 0 else .56), n - 1)
    grow(a, Vector((q.uniform(-.06, .06), q.uniform(-.06, .06), 1)).normalized(), high * .3, high * .021, 5)
    for i in range(leaves): t = q.choice(tips); leaf(s, t + Vector((q.uniform(-.3, .3), q.uniform(-.3, .3), q.uniform(-.4, .1))), (q.uniform(-1, 1), q.uniform(-1, 1), .4), q.uniform(.22, .36), 'leaf')
def bush(s, u, w, r, mat, h=.7): z = G(u, w); [s.ball(r * rnd.uniform(.5, .75), P(u + rnd.uniform(-.5, .5) * r, w + rnd.uniform(-.5, .5) * r, z + r * h * rnd.uniform(.5, 1.1)), mat, (1, 1, .85), yaw(rnd.uniform(0, 90)), 9) for _ in range(5)]
def clump(s, u, w, high, wide, mat='T_reed', planes=3):
    """Dry grass: a few ragged sheets through one another. Single blades would be nothing but ink."""
    z = G(u, w) - .06; t0 = rnd.uniform(0, 3.1)
    for k in range(planes):
        a = t0 + k * math.pi / planes; e = Vector((math.cos(a), math.sin(a), 0)); m = max(5, int(wide * 9)); b = bmesh.new(); O = V(u, w, z); f = []
        for i in range(m + 1):
            x = -1 + 2 * i / m; h = high * (1 - .55 * x * x) * (rnd.uniform(.86, 1.12) if i % 2 else rnd.uniform(.5, .74)); f.append((b.verts.new(O + e * x * wide * .62), b.verts.new(O + e * x * wide * (1 + .12 * h) + Vector((rnd.uniform(-.06, .06), rnd.uniform(-.06, .06), h)))))
        [b.faces.new((p_[0], q[0], q[1], p_[1])) for p_, q in zip(f, f[1:])]; s._take(b, mat, (0, 0, 0), None, 0, 1)
def litter(s, n, f):
    for _ in range(n): u, w = f(); leaf(s, P(u, w, G(u, w) + (.06 if 33 < u < 38.6 and 71 < w < 82.6 else .035) + rnd.uniform(0, .03)), (rnd.uniform(-.3, .3), rnd.uniform(-.3, .3), 1), rnd.uniform(.15, .27), rnd.choice(('leaf', 'leaf', 'habit', 'straw')))
