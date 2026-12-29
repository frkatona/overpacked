"""blender -b --factory-startup --python tools/make_line.py   The high line: where the 11:40 goes when it's sent the long way round. Out of the rock behind the office, up round the north, over the yard on
one long arch, past Saturday and Friday, and down on to the old line again beyond Wednesday. It runs backwards through the week, which is why it's always late.
Writes models/line.glb and line.json: the track, a point every metre or so, the stations, what is solid, and what there is to take hold of. Run make_yard.py first."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from place import *; from paint import _rod; begin(1140, 'models/line')
RAIL = UN['bed'] + TK['rail']; TR = TK['u']; END, START = TK['end'], TK['start']; TOP, SATY, FRIY = 14., 8.5, 5.9; YW = -7.5; EAST = 70.; FL = .76; EDGE = 2.0
# The way, on the plan: straight pieces and bends. Heading 0 is towards +u, 90 towards +w -----------------------------------------------------------------------
pts = [(TR, -END + 30.)]; head = -90.
def go(n):
    a = math.radians(head); u, w = pts[-1]; m = max(1, int(n / .1)); [pts.append((u + math.cos(a) * n * i / m, w + math.sin(a) * n * i / m)) for i in range(1, m + 1)]
def bend(r, by):
    global head
    u, w = pts[-1]; k = 1 if by > 0 else -1; a = math.radians(head); cu, cw = u - math.sin(a) * r * k, w + math.cos(a) * r * k; m = int(abs(math.radians(by)) * r / .1)
    for i in range(1, m + 1): b = a + math.radians(by) * i / m; pts.append((cu + math.sin(b) * r * k, cw - math.cos(b) * r * k))
    head += by
go(30. + 100. - END); bend(37.3, -180); go(100. - 38.5); bend(31., -90); go(75.); bend(40., 90); go(165. - 32.5); bend((EAST - TR) / 2, 180); go(165. + START + 40.)
q = np.array(pts); d = np.r_[0, np.cumsum(np.hypot(*np.diff(q, axis=0).T))]; fine = np.arange(0, d[-1], .1); q = np.stack([np.interp(fine, d, q[:, i]) for i in (0, 1)], 1)
def soft(v, far):
    """Nothing changes at once: neither the way it turns nor the way it climbs."""
    k = np.exp(-.5 * (np.arange(-int(far * 30), int(far * 30) + 1) / (far * 10)) ** 2); k /= k.sum(); n = len(k) // 2; a = np.r_[v[0] - (v[1] - v[0]) * np.arange(n, 0, -1), v, v[-1] + (v[-1] - v[-2]) * np.arange(1, n + 1)]; return np.convolve(a, k, 'valid')
q = np.stack([soft(q[:, 0], 3.2), soft(q[:, 1], 3.2)], 1); s_ = np.r_[0, np.cumsum(np.hypot(*np.diff(q, axis=0).T))]
def where(f): i = int(np.argmin(f(q[:, 0], q[:, 1]))); return s_[i]
near = lambda u, w: where(lambda a, b: np.hypot(a - u, b - w))
marks = [(0, RAIL), (near(TR, -END - 3), RAIL), (near(-25., YW), TOP), (near(9., YW), TOP), (near(EAST, 23.), SATY), (near(EAST, 55.), SATY), (near(EAST, 84.), FRIY), (near(EAST, 112.), FRIY), (near(TR, 172.), RAIL), (s_[-1], RAIL)]
y = soft(np.interp(s_, [m[0] for m in marks], [m[1] for m in marks]), 5.); full = np.r_[0, np.cumsum(np.sqrt(np.diff(q[:, 0]) ** 2 + np.diff(q[:, 1]) ** 2 + np.diff(y) ** 2))]
hd = np.unwrap(np.arctan2(np.gradient(q[:, 1]), np.gradient(q[:, 0]))); bent = np.gradient(hd, full); lean = soft(np.clip(bent * 4.2, -.13, .13), 4.)   # it leans into the bends
at_end = float(np.interp(0, np.r_[-1e9, q[:4000, 1][::-1] * 0], np.r_[0, full[:4000][::-1] * 0])) if 0 else float(full[int(np.argmin(np.abs(q[:400, 1] + END)))]); back = int(len(q) - 1 - np.argmin(np.abs(q[::-1, 1][:900] + START))); to_ = float(full[back])   # where the old line ends, and where it begins again
N_ = int(round(to_ - at_end)); STEP_ = (to_ - at_end) / N_; along = at_end + STEP_ * np.arange(N_ + 1); U_, W_, Y__, C_ = (np.interp(along, full, v) for v in (q[:, 0], q[:, 1], y, lean))
print('LINE %d m, steepest %.1f in 100, tightest %.0f m, highest %.1f' % (to_ - at_end, 100 * np.abs(np.gradient(y, full)).max(), 1 / np.abs(bent).max(), y.max()))
def mark(u, w): """How far along the line a nose is that stands there."""; i = int(np.argmin(np.hypot(U_ - u, W_ - w))); return round(END + i * STEP_, 2)
O_ = dict(step=round(STEP_, 6), path=[[round(float(v), 3) for v in p_] for p_ in zip(U_, W_, Y__)], lean=[round(float(v), 4) for v in C_], zones=[], solids=[], lamps=[], movers=[], trunks=[], stops=[], things={})
# The same with a piece of the tunnel before it, for the rails themselves ----------------------------------------------------------------------------------------
n0 = int(np.argmin(np.abs(q[:, 1] + 79.6))) if q[0, 1] > -79 else 0; idx = np.arange(n0, len(q), 10); idx = idx[[not (abs(q[i, 0] - TR) < .02 and q[i, 1] < 167.6 and q[i, 1] > 0) for i in idx]]
PP = [V(q[i, 0], q[i, 1], y[i]) for i in idx]; FR = []
for k, i in enumerate(idx):
    a, b = PP[max(0, k - 1)], PP[min(len(PP) - 1, k + 1)]; t = (b - a).normalized(); r = t.cross(Vector((0, 0, 1))).normalized(); up = r.cross(t); c, z = math.cos(-lean[i]), math.sin(-lean[i]); FR.append((PP[k], r * c + up * z, up * c - r * z, t, q[i, 0], q[i, 1], y[i]))
def on(k, x, h): o, r, up, t, *_ = FR[k]; return o + r * x + up * h
def sweep(s, prof, mat, k0=0, k1=None):
    b = bmesh.new(); rows = [[b.verts.new(on(k, x, h)) for x, h in prof] for k in [*range(k0, (k1 or len(FR)) - 1, 2), (k1 or len(FR)) - 1]]; n = len(prof)
    for a, c in zip(rows, rows[1:]): [b.faces.new((a[i], a[(i + 1) % n], c[(i + 1) % n], c[i])) for i in range(n)]
    b.faces.new(rows[0][::-1]); b.faces.new(rows[-1]); s._take(b, mat, (0, 0, 0), None, 0, 1)
bar = lambda x, w, h0, h1: [(x - w, h0), (x + w, h0), (x + w, h1), (x - w, h1)]
R_ = R0.to_3x3()
def beam(s, a, b, w, t, mat):
    """A square beam between two points in the world."""
    a, b = Vector(a), Vector(b); d_ = b - a; c = bmesh.new(); bmesh.ops.create_cube(c, size=1); m = d_.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    for v in c.verts: v.co = m @ Vector((v.co.x * w, v.co.y * t, v.co.z * d_.length))
    s._take(c, mat, (a + b) / 2, None, 0, 1)
s = Shape(); [sweep(s, bar(x, .075, -.13, 0.), 'steel') for x in (-.72, .72)]; [sweep(s, bar(x, .17, -1.15, -.34), 'coral') for x in (-1.02, 1.02)]; [sweep(s, bar(x, .1, -.3, -.02), 'beam') for x in (-1.72, 1.72)]
finish(s, 'Rails'); s = Shape()
for k in range(0, len(FR) - 1): o, r, up, t, *_ = FR[k]; m = Matrix((r, t, up)).transposed().to_4x4(); c = bmesh.new(); bmesh.ops.create_cube(c, size=1); [setattr(v, 'co', m @ Vector((v.co.x * 3.6, v.co.y * .34, v.co.z * .2)) + on(k, 0, -.235)) for v in c.verts]; s._take(c, 'plank' if k % 3 else 'plank2', (0, 0, 0), None, 0, 1)
finish(s, 'Ties')
# What it stands on: a bent every so often, down into the fog or on to whatever rock there is ----------------------------------------------------------------------------------------
ROCKS = [(-39.3, -105.4, 16., 6.6), (-46.9, -57.6, 9.8, 4.6), (-58., -46.3, 8.8, 8.8), (-54.1, -21.2, 7., .9), (-91.6, 9.1, 12.6, 6.2), (-40.9, 16.2, 7.8, 5.4), (20.4, -110.5, 14., 12.), (73.8, 3.7, 9.5, 5.5), (36.9, 23.7, 5.3, 1.6), (105.6, 36.3, 15.2, 11.), (32.5, -48.2, 8.6, 6.6), (68.4, -61.7, 13.4, 6.9), (86.7, -30.5, 11., 10.6), (-3., -66., 15.4, .3), (23.5, -4.5, 4.2, -3.2), (-24.8, -3.4, 4.2, -3.2)]
def floor_(u, w): return max([t for a, b, r, t in ROCKS if math.hypot(u - a, w - b) < r] + [-12.])
s = Shape(); legs = 0; last = -99.
for k, (o, r, up, t, u, w, h) in enumerate(FR):
    if k - last < 9.5 or h < -5.6 or (abs(u) < 24.5 and abs(w - YW) < 3.): continue
    last = k; flat = Vector((r.x, r.y, 0)).normalized(); top = o - up * 1.15; hi = top.z; feet = []
    for e in (-1, 1):
        wide = 1.25 + (hi + 12) * .085; a = top + flat * e * 1.15; g = floor_(*((R0.inverted() @ (top + flat * e * wide)).x, -(R0.inverted() @ (top + flat * e * wide)).y)); f = (hi - g) / (hi + 12) if hi > g else 0; b = a.lerp(Vector((top.x, top.y, -12)) + flat * e * wide, min(1., f)); feet.append((a, b))
    if hi - max(feet[0][1].z, feet[1][1].z) < .5: continue
    legs += 1; [beam(s, a, b, .3, .3, 'brick') for a, b in feet]; beam(s, top - flat * 1.9 - Vector((0, 0, .12)), top + flat * 1.9 - Vector((0, 0, .12)), .34, .3, 'brick'); n = max(1, round((hi + 9) / 5.2)); lv = [Vector((0, 0, 0))]
    for j in range(1, n + 1):
        z = hi - (hi + 9.) * j / n; c = [a.lerp(b, max(0., min(1., (a.z - z) / (a.z - b.z)))) for a, b in feet]; p_ = [a.lerp(b, max(0., min(1., (a.z - z - (hi + 9.) / n) / (a.z - b.z)))) for a, b in feet]
        if c[0].z > feet[0][1].z + .3 and c[1].z > feet[1][1].z + .3: beam(s, c[0], c[1], .2, .2, 'brick')
        if (c[0] - p_[0]).length > 1.5: beam(s, p_[0], c[1], .13, .13, 'beam'); beam(s, p_[1], c[0], .13, .13, 'beam')
finish(s, 'Bents')
# The arch over the yard, from one rim to the other, with nothing in between to run into ----------------------------------------------------------------------------------------
s = Shape(); half, foot, crown = 21.6, -.6, TOP - 1.5; arch = lambda u: foot + (crown - foot) * (1 - (u / half) ** 2)
for e in (-1, 1):
    m = 22; w_ = YW + e * 1.75; line_ = [V(-half + 2 * half * i / m, w_, arch(-half + 2 * half * i / m)) for i in range(m + 1)]; [beam(s, a, b, .46, .62, 'coral') for a, b in zip(line_, line_[1:])]
    for i in range(1, 12):
        u = -half + 2 * half * i / 12
        if TOP - 1.15 - arch(u) > .9: beam(s, V(u, w_, arch(u)), V(u, w_, TOP - 1.1), .26, .26, 'coral')
    beam(s, V(-half - 1, w_, TOP - 1.35), V(half + 1, w_, TOP - 1.35), .3, .4, 'brick')
for i in range(12): u, v = -half + 2 * half * (i + .5) / 12, -half + 2 * half * (i + 1) / 12; beam(s, V(u, YW - 1.75, arch(u)), V(u, YW + 1.75, arch(u)), .24, .24, 'brick'); beam(s, V(u, YW - 1.75, arch(u)), V(min(v, half), YW + 1.75, arch(min(v, half))), .13, .13, 'beam')
for e in (-1, 1):
    u = e * (half + .9); bx(s, (3.4, 6.4, 12.), (u, YW, -6.6), 'brick2', .06, 0, None, (.8, .9)); bx(s, (3.2, 6.2, .5), (u, YW, -.35), 'ground2', .06); [bx(s, (.9, .9, .9), (u - e * .5, YW + k * 1.75, .1), 'ground2', .05) for k in (-1, 1)]
    for k in (-1, 1): beam(s, V(u + e * .4, YW + k * 1.75, -.2), V(u + e * .4, YW + k * 1.75, TOP - 1.1), .34, .34, 'coral')
    [beam(s, V(u + e * .4, YW - 1.75, z), V(u + e * .4, YW + 1.75, z), .22, .22, 'brick') for z in (4., 8.2, 12.)]
[s.ball(.16, P(u, YW + e * 2.12, arch(u) + .34), 'lamp', seg=7) for u in np.linspace(-half + 2, half - 2, 13) for e in (-1, 1)]; finish(s, 'Arch')

# Stations ---------------------------------------------------------------------------------------------------------------------------------------------------
def zone(name, y, *rects): O_['zones'].append(dict(id=name, y=round(y, 3), rects=[[round(float(v), 3) for v in r] for r in rects]))
def solid_(u0, u1, w0, w1, y0, y1, see=0): O_['solids'].append([round(float(v), 3) for v in (u0, u1, w0, w1, y0, y1)] + [see])
def stop(name, title, x, lo, hi, flag, sign): O_['stops'].append(dict(id=name, name=title, x=x, lo=lo, hi=hi, flag=flag, sign=sign))
def boards(s, u0, u1, w0, w1, y, along='u', gaps=()):
    a0, a1, b0, b1 = (u0, u1, w0, w1) if along == 'u' else (w0, w1, u0, u1); n = max(1, int((a1 - a0) / .5)); r_ = random.Random(int(a0 * 7 + b1))
    for i in range(n):
        if i in gaps: continue
        c = a0 + (a1 - a0) * (i + .5) / n; e = r_.uniform(-.06, .06); size, at = ((a1 - a0) / n - .03, b1 - b0 + e, .12), (c, (b0 + b1) / 2, y - .06); size, at = (size, at) if along == 'u' else ((size[1], size[0], .12), (at[1], at[0], at[2])); bx(s, size, at, 'plank' if i % 2 else 'plank2', .01)
def rail_(s, a, b, y, solid=True, mat='steel'):
    """A railing, seen and felt, but the camera goes through it."""
    A, B = Vector((*a, y)), Vector((*b, y)); n = max(1, round((B - A).length / 1.7)); [rod(s, A.lerp(B, i / n), A.lerp(B, i / n) + Vector((0, 0, 1.)), .05, mat) for i in range(n + 1)]; [rod(s, A + Vector((0, 0, h)), B + Vector((0, 0, h)), .045, mat) for h in (.52, 1.)]
    if solid: solid_(min(a[0], b[0]) - .06, max(a[0], b[0]) + .06, min(a[1], b[1]) - .06, max(a[1], b[1]) + .06, y, y + .95, 1)
def name_board(s, text, u, w, y, turn_, wide, posts=True, size=.62):
    """The name of the day, to be read from both sides."""
    a = math.radians(turn_); e = (math.cos(a), -math.sin(a)); n = (math.sin(a), math.cos(a)); bx(s, (wide, .14, .92), (u, w, y), 'sign', .03, turn_); bx(s, (wide + .16, .1, 1.06), (u, w, y), 'gold', .03, turn_)
    for k in (-1, 1): words(s, text, size, (u + n[0] * .09 * k, w + n[1] * .09 * k, y - .02), 'lamp', turn_ + (0 if k > 0 else 180), .015)
    if posts: [rod(s, (u + e[0] * k * (wide / 2 - .2), w + e[1] * k * (wide / 2 - .2), y - 2.2), (u + e[0] * k * (wide / 2 - .2), w + e[1] * k * (wide / 2 - .2), y - .3), .06, 'dark') for k in (-1, 1)]
def bench(s, u, w, y, turn_=0): a = math.radians(turn_); bx(s, (1.7, .5, .09), (u, w, y + .46), 'wood', .02, turn_); bx(s, (1.7, .08, .5), (u - math.sin(a) * .24, w - math.cos(a) * .24, y + .78), 'wood', .02, turn_); [bx(s, (.1, .46, .46), (u + math.cos(a) * k, w - math.sin(a) * k, y + .23), 'dark', .02, turn_) for k in (-.7, .7)]
def lamp_(s, u, w, y, high=2.7, far=6.5): rod(s, (u, w, y), (u, w, y + high), .06, 'dark'); s.cyl(.3, .2, P(u, w, y + high + .1), 'metal', r2=.08, seg=10, bevel=0); s.ball(.18, P(u, w, y + high - .06), 'lamp', seg=9); O_['lamps'].append([u, w, round(y + high - .1, 2), far, 2.3])
def flag(name, u, w, y, turn_=0):
    """What to pull so that it stops: a post with a disc on an arm."""
    s = Shape(); rod(s, (u, w, y), (u, w, y + 2.1), .07, 'dark'); bx(s, (.34, .3, .5), (u, w, y + 1.15), 'gold', .04, turn_); finish(s, 'Post_' + name); s = Shape(); a = math.radians(turn_); e = (math.cos(a), -math.sin(a)); rod(s, (u, w, y + 2.0), (u + e[0] * .75, w + e[1] * .75, y + 2.0), .045, 'pale'); s.cyl(.27, .06, P(u + e[0] * .95, w + e[1] * .95, y + 2.0), 'coral', rot=(90, 0, A0 + turn_), seg=14, bevel=0); finish(s, 'Call_' + name, None, None, P(u, w, y + 2.0)); return [u, w, round(y, 3)]
def week(s, u, w, y, turn_, here):
    """The line, drawn on a board: six days round a loop, and a star at this one."""
    a = math.radians(turn_); n = (math.sin(a), math.cos(a)); e = (math.cos(a), -math.sin(a)); bx(s, (2.7, .1, 1.5), (u, w, y), 'pale', .03, turn_); bx(s, (2.84, .07, 1.64), (u, w, y), 'dark', .03, turn_); f = lambda x, z, o=.06: (u + e[0] * x + n[0] * o, w + e[1] * x + n[1] * o, y + z)
    days = (('WED', -.95, -.3), ('TUE', -.95, .22), ('MON', -.4, .42), ('SUN', .35, .42), ('SAT', .95, .22), ('FRI', .95, -.3)); ring_ = [(x, z) for _, x, z in days]; [beam(s, V(*f(*a_)), V(*f(*b_)), .07, .05, 'coral') for a_, b_ in zip(ring_, ring_[1:] + ring_[:1])]
    for d_, x, z in days: s.cyl(.1, .05, P(*f(x, z, .08)), 'gold' if d_ == here else 'navy', rot=(90, 0, A0 + turn_), seg=10, bevel=0); words(s, d_, .17, f(x, z - .21, .062), 'ink', turn_, .008)
    words(s, 'THE 11:40', .2, f(0, -.08), 'ink', turn_, .008); words(s, 'BACKWARDS THROUGH THE WEEK', .1, f(0, -.58), 'ink', turn_, .006)
# Monday, in the rock behind the office. It's where the office would like everybody to be ----------------------------------------------------------------------------------------
s = Shape(); m0, m1, mu, my, mc = -74.6, -56.4, 7.2, UN['floor'], UN['ceil']; bx(s, (mu - .6, m1 - m0, .5), ((mu + .6) / 2, (m0 + m1) / 2, my - .25), 'grey', .02); bx(s, (.34, m1 - m0, .04), (.8, (m0 + m1) / 2, my + .01), 'gold', 0)
for i in range(6): bx(s, (mu - 1.2, .05, .02), ((mu + 1.2) / 2, m0 + 1.5 + i * 3., my + .005), 'dark', 0)
bx(s, (.3, m1 - m0 + .6, mc - my), (mu + .15, (m0 + m1) / 2, (mc + my) / 2), 'pale', 0); [bx(s, (mu - .4, .3, mc - my), ((mu + .8) / 2, w + k * .15, (mc + my) / 2), 'pale', 0) for w, k in ((m0, -1), (m1, 1))]; bx(s, (mu + .6, m1 - m0 + .6, .3), ((mu + .4) / 2, (m0 + m1) / 2, mc + .15), 'grey', 0)
[bx(s, (.08, m1 - m0, .3), (mu - .02, (m0 + m1) / 2, my + z), 'slate', 0) for z in (1.3, 2.5)]; [bx(s, (.4, .4, mc - my), (.95, w, (mc + my) / 2), 'slate', .03) for w in (m0 + .3, m1 - .3)]
for i in range(4): w = m0 + 2.3 + i * 4.5; bx(s, (3.4, .22, .1), (4., w, mc - .12), 'glow2', .02); O_['lamps'].append([4., w, mc - .9, 6.5, 2.2])
for i in range(5):   # the same hour everywhere
    w = m0 + 4.6 + i * 2.2; s.cyl(.42, .1, P(mu - .06, w, my + 3.6), 'dark', rot=(90, 0, A0 + 90), seg=18, bevel=0); s.cyl(.36, .12, P(mu - .07, w, my + 3.6), 'marble', rot=(90, 0, A0 + 90), seg=18, bevel=0); beam(s, V(mu - .15, w, my + 3.6), V(mu - .15, w, my + 3.86), .05, .03, 'ink'); beam(s, V(mu - .15, w, my + 3.6), V(mu - .15, w + .2, my + 3.6), .05, .03, 'ink'); words(s, ('NEW YORK', 'TOPEKA', 'HERE', 'THE MOON', 'UPSTAIRS')[i], .15, (mu - .05, w, my + 3.02), 'ink', -90, .01)
for i in range(3): w = m0 + 3.2 + i * 3.2; bx(s, (1., 1.9, .08), (5.6, w, my + .78), 'wood', .02); [bx(s, (.9, .08, .76), (5.6, w + k * .85, my + .38), 'slate', .01) for k in (-1, 1)]; bx(s, (.34, .5, .1), (5.6, w - .4, my + .87), 'dark', .02); [bx(s, (.36, .28, .05), (5.5, w + .5, my + .85 + j * .055), 'pale', .005, rnd.uniform(-12, 12)) for j in range(5 + i * 4)]; bx(s, (.5, .5, .08), (4.6, w, my + .46), 'plum', .03); rod(s, (4.6, w, my), (4.6, w, my + .44), .05, 'dark'); solid_(5.1, 6.1, w - .95, w + .95, my, my + .82, 1)
name_board(s, 'MONDAY', 4.2, -65.5, my + 3.55, -90, 3.6, False); [rod(s, (4.2, -65.5 + k, my + 3.9), (4.2, -65.5 + k, mc), .03, 'dark') for k in (-1.4, 1.4)]; week(s, mu - .08, m0 + 1.7, my + 1.95, -90, 'MON'); words(s, 'NOBODY HAS EVER GOT OFF HERE ON PURPOSE', .2, (.82 + .11, -71.4, my + .02), 'ink', -90, .004) if 0 else None
bx(s, (.36, .62, 1.0), (mu - .2, -59.6, my + 1.5), 'sign', .04); s.cyl(.2, .06, P(mu - .4, -59.6, my + 1.72), 'pale', rot=(90, 0, A0 + 90), seg=14, bevel=0); bx(s, (.1, .3, .05), (mu - .41, -59.6, my + 1.28), 'ink', 0); bx(s, (.14, .9, 1.3), (mu - .08, -58.4, my + 1.6), 'wood', .02); [bx(s, (.05, .13, .2), (mu - .17, -58.76 + (i % 4) * .24, my + 1.12 + (i // 4) * .27), 'pale' if rnd.random() < .8 else 'gold', 0) for i in range(16)]; words(s, 'PUNCH IN', .16, (mu - .4, -59.6, my + 2.14), 'lamp', -90, .01)   # the clock everybody has a card for
s.cyl(.2, .5, P(6.5, -57.2, my + 1.25), 'glow2', seg=12, bevel=0); bx(s, (.4, .4, 1.), (6.5, -57.2, my + .5), 'pale', .03); solid_(6.2, 6.8, -57.5, -56.9, my, my + 1.4, 1); finish(s, 'Monday')
solid_(.6, mu + .3, m0 - .3, m1 + .3, my - .6, my); solid_(mu, mu + .4, m0 - .4, m1 + .4, my, mc); solid_(.6, mu + .4, m0 - .4, m0, my, mc); solid_(.6, mu + .4, m1, m1 + .4, my, mc); solid_(.6, mu + .4, m0 - .4, m1 + .4, mc, mc + .3)
zone('MON', my, (.6, mu, m0, m1)); stop('mon', 'Monday', 71.4, 60., 75.4, flag('mon', 1.5, -61.6, my, -90), 'Monday'); O_['things']['clock'] = [mu - .4, -59.6, my]
s = Shape()   # and the way out of the rock again, on the far side
tb = TK['tube']; [bx(s, (.9, 1.2, 7.), (u, -tb + .3, -4.), 'brick2', .06) for u in (UN['t0'] - .55, UN['s0'] + .55)]; bx(s, (6.2, 1.3, 1.2), (TR, -tb + .3, -.35), 'brick2', .06); bx(s, (.7, 1.45, 1.5), (TR, -tb + .3, -.3), 'ground2', .06); words(s, 'LONG WAY ROUND', .5, (TR, -tb - .4, -.35), 'lamp', 180, .02); finish(s, 'Portal')
# Sunday, over the yard ----------------------------------------------------------------------------------------------------------------------------------------------------------
sy = TOP + FL; s0, s1, sw0, sw1 = -13., 11., YW + EDGE, -1.3; s = Shape(); boards(s, s0, s1, sw0, sw1, sy); [bx(s, (s1 - s0, .3, .5), ((s0 + s1) / 2, w, sy - .4), 'coral', .02) for w in (sw0 + .3, (sw0 + sw1) / 2, sw1 - .3)]; bx(s, (s1 - s0, .3, .03), ((s0 + s1) / 2, sw0 + .2, sy + .012), 'gold', 0)
for u in np.arange(s0 + 1.2, s1, 4.3): beam(s, V(u, YW + 1.75, TOP - 1.6), V(u, sw1 - .3, sy - .62), .2, .24, 'coral'); beam(s, V(u, YW + 1.75, max(arch(u), 4.) if abs(u) > 8 else arch(u) - .1), V(u, sw1 - .5, sy - .6), .16, .16, 'brick')
rail_(s, (s0, sw1), (-6., sw1), sy); rail_(s, (-3.6, sw1), (3.4, sw1), sy); rail_(s, (5.8, sw1), (8.45, sw1), sy); rail_(s, (s0, sw0 + .3), (s0, sw1), sy); rail_(s, (s1, sw0 + .3), (s1, sw1), sy)
ch = -8.6; [bx(s, (.34, .34, 3.4), (ch + k * 1.35, sw1 - .45, sy + 1.7), 'pale', .03) for k in (-1, 1)]; bx(s, (3.2, .4, .3), (ch, sw1 - .45, sy + 3.3), 'pale', .03); s.prism([(-1.9, 0), (1.9, 0), (0, 1.7)], .9, P(ch, sw1 - .45, sy + 3.42), 'roof', .04, yaw()); bx(s, (.12, .12, .9), (ch, sw1 - .45, sy + 5.45), 'gold', .02); bx(s, (.5, .12, .12), (ch, sw1 - .45, sy + 5.6), 'gold', .02)   # a gable with a bell in it, and nothing behind it
name_board(s, 'SUNDAY', .4, sw1 - .32, sy + 2.75, 0, 3.8); week(s, 6.9, sw1 - .25, sy + 1.7, 180, 'SUN'); bench(s, -4.8 + .2, sw1 - .75, sy, 180) if 0 else None; bench(s, -2.4, sw1 - .55, sy, 180); bench(s, 2.6, sw1 - .55, sy, 180); lamp_(s, -11.6, sw1 - .35, sy); lamp_(s, 4.6, sw1 - .3, sy); lamp_(s, 10.6, sw0 + .75 + 3., sy)
finish(s, 'Sunday'); s = Shape(); s.lathe([(.06, .0), (.14, -.05), (.22, -.3), (.3, -.62), (.46, -.86), (.5, -.92), (.44, -.92), (.05, -.8)], P(ch, sw1 - .45, sy + 3.1), 'gold', seg=16); s.ball(.1, P(ch, sw1 - .45, sy + 2.1), 'dark', seg=8); rod(s, (ch, sw1 - .45, sy + 2.1), (ch, sw1 - .45, sy + 1.15), .025, 'straw'); s.ball(.08, P(ch, sw1 - .45, sy + 1.15), 'coral', seg=7); finish(s, 'Bell', None, None, P(ch, sw1 - .45, sy + 3.1)); O_['things']['bell'] = [ch, sw1 - .7, sy]
solid_(s0, s1, sw0, sw1, sy - .5, sy); [solid_(ch + k * 1.35 - .17, ch + k * 1.35 + .17, sw1 - .62, sw1 - .28, sy, sy + 3.3, 1) for k in (-1, 1)]; zone('SUN', sy, (s0, s1, sw0, sw1)); x_sun = mark(7.2, YW); stop('sun', 'Sunday', x_sun, x_sun - 14., x_sun + 4.6, flag('sun', 9.6, sw0 + .8, sy, 0), 'Sunday')
# the lift: a landing stage at the top, posts to run up, and a floor that arena.gd moves
lu, lw = 9.6, .02; s = Shape(); [rod(s, (lu + a * 1.14, lw + b * 1.14, -.1), (lu + a * 1.14, lw + b * 1.14, sy + 2.5), .075, 'steel') for a in (-1, 1) for b in (-1, 1)]
for z in np.arange(3.4, sy + 2.6, 3.72): [rod(s, (lu + a * 1.14, lw + b * 1.14, z), (lu + c * 1.14, lw + d_ * 1.14, z), .05, 'steel') for a, b, c, d_ in ((-1, -1, 1, -1), (-1, 1, 1, 1), (-1, -1, -1, 1), (1, -1, 1, 1))]
bx(s, (2.7, 2.7, .3), (lu, lw, sy + 2.6), 'coral', .04); bx(s, (1.9, .12, .5), (lu, lw + 1.36, sy + 2.6), 'sign', .02); words(s, 'SUNDAY', .34, (lu, lw + 1.44, sy + 2.6), 'lamp', 0, .01); bx(s, (2.2, .12, .56), (lu, lw + 1.3, 3.1), 'sign', .02); words(s, 'UP TO SUNDAY', .27, (lu, lw + 1.37, 3.1), 'lamp', 0, .01); words(s, 'UP TO SUNDAY', .27, (lu - 1.37, lw, 3.1), 'lamp', -90, .01) if 0 else None; finish(s, 'Lift'); [solid_(lu + a * 1.14 - .08, lu + a * 1.14 + .08, lw + b * 1.14 - .08, lw + b * 1.14 + .08, 0, sy + 2.4, 1) for a in (-1, 1) for b in (-1, 1)]
O_['movers'].append(dict(u=lu, w=lw, lo=.12, hi=sy, hx=1.02, hz=1.02, period=17., phase=0.))
# Saturday: a pier in the sky, with a tree in a tub and nothing to do ----------------------------------------------------------------------------------------------------------------
ty = SATY + FL; t0, t1 = 36., 56.5; tu0, tu1 = 61., EAST - EDGE; s = Shape(); boards(s, tu0, tu1, t0, t1, ty, 'w'); boards(s, 54.6, tu0, 45., 47.6, ty, 'u'); [bx(s, (.3, t1 - t0, .4), (u, (t0 + t1) / 2, ty - .34), 'beam', .02) for u in (tu0 + .4, 64.5, tu1 - .3)]; [bx(s, (tu0 - 54.4, .24, .34), ((tu0 + 54.6) / 2, w, ty - .3), 'beam', .02) for w in (45.3, 47.3)]; bx(s, (.3, t1 - t0, .03), (tu1 - .2, (t0 + t1) / 2, ty + .012), 'gold', 0)
for w in (t0 + 1., 42.6, 49.8, t1 - 1.): [beam(s, V(u, w, ty - .5), V(u + (u - 64.5) * .25, w, -12.), .32, .32, 'beam') for u in (tu0 + .5, tu1 - .5)]; [beam(s, V(tu0 + .5, w, z), V(tu1 - .5, w, z - 3.6), .13, .13, 'beam') for z in (7.5, 1.2, -4.)]
[beam(s, V(56., w, ty - .4), V(60., w, 1.6), .2, .2, 'beam') for w in (45.4, 47.2)]; rail_(s, (tu0, t0), (tu0, 45.), ty, True, 'wood'); rail_(s, (tu0, 47.6), (tu0, t1), ty, True, 'wood'); rail_(s, (tu0, t0), (tu1 - .4, t0), ty, True, 'wood'); rail_(s, (tu0, t1), (tu1 - .4, t1), ty, True, 'wood')
s.cyl(.85, .8, P(63., 53.6, ty + .4), 'teal', r2=1., seg=12, bevel=.04); s.cyl(.14, 2.4, P(63., 53.6, ty + 1.9), 'beam', seg=8, bevel=0); [s.ball(r, P(63. + a, 53.6 + b, ty + z), 'leaf' if i % 2 else 'tree', (1, 1, .8), yaw(i * 40), 9) for i, (a, b, z, r) in enumerate(((0, 0, 3.6, 1.2), (.8, .3, 3.1, .85), (-.8, -.2, 3.2, .8), (.1, -.8, 3.2, .8), (0, .2, 4.4, .8)))]; solid_(62.1, 63.9, 52.7, 54.5, ty, ty + .8)
[rod(s, (62.2, w, ty), (62.2, w, ty + 1.9), .08, 'wood') for w in (38.4, 42.)]; hm = [V(62.2, 38.4 + 3.6 * i / 10, ty + 1.7 - 1.15 * math.sin(math.pi * i / 10)) for i in range(11)]
b = bmesh.new(); rows = [[b.verts.new(p_ + R_ @ Vector((o * (.1 + .42 * math.sin(math.pi * i / 10)), 0, .1 * abs(o)))) for o in (-1, 0, 1)] for i, p_ in enumerate(hm)]; [b.faces.new((a[j], a[j + 1], c[j + 1], c[j])) for a, c in zip(rows, rows[1:]) for j in (0, 1)]; g = bmesh.ops.solidify(b, geom=b.faces[:], thickness=.05); s._take(b, 'coral', (0, 0, 0), None, 0, 1)   # a hammock
name_board(s, 'SATURDAY', 64.4, 45.9 + 3., ty + 2.9, 0, 4.6) if 0 else name_board(s, 'SATURDAY', tu0 + .25, 50.6, ty + 2.8, -90, 4.4); week(s, tu0 + .3, 43., ty + 1.75, 90, 'SAT'); lamp_(s, 66.9, t0 + .5, ty); lamp_(s, 66.9, t1 - .5, ty); lamp_(s, tu0 + .3, 47.9, ty)
for k in range(9): c = V(tu0 + .25, 47.9 + (t1 - .5 - 47.9) * k / 8, ty + 2.6 - .5 * math.sin(math.pi * k / 8)) ; s.prism([(-.16, 0), (.16, 0), (0, -.34)], .03, c, ('coral', 'gold', 'teal', 'pale')[k % 4], 0, yaw(90))
bx(s, (.5, .4, .34), (56.4, 47.1, ty + .17), 'glow2', .03); rod(s, (55.1, 45.5, ty), (55.1, 45.5, ty + .9), .06, 'dark'); rod(s, (55.3, 45.5, ty + .7), (51.6, 45.5, ty + 2.3), .035, 'straw'); finish(s, 'Saturday')
s = Shape(); s.ball(.16, P(51.6, 45.5, ty + 1.7), 'coral', seg=9); s.ball(.1, P(51.6, 45.5, ty + 1.84), 'pale', seg=8); finish(s, 'Float', None, None, P(51.6, 45.5, ty + 1.7)); O_['things']['rod'] = [55.6, 46.2, ty]; O_['things']['tip'] = [51.6, 45.5, round(ty + 2.3, 3)]
solid_(tu0, tu1, t0, t1, ty - .45, ty); solid_(54.6, tu0, 45., 47.6, ty - .35, ty); zone('SAT', ty, (tu0, tu1, t0, t1), (54.6, tu0 + .1, 45., 47.6)); x_sat = mark(EAST, 53.4); stop('sat', 'Saturday', x_sat, x_sat - 12.6, x_sat + 3.8, flag('sat', tu1 - .8, 37.4, ty, 0), 'Saturday')
# Friday. It doesn't stop there. It never has -------------------------------------------------------------------------------------------------------------------------------------------
fy = FRIY + FL; s = Shape(); f0, f1, fu = 89., 107., 62.6; boards(s, fu, tu1, f0, f1, fy, 'w', (3, 4, 9, 17, 18, 19, 26, 31)); [bx(s, (.3, f1 - f0, .4), (u, (f0 + f1) / 2, fy - .34), 'beam', .02) for u in (fu + .4, tu1 - .4)]
for w in (f0 + 1., 95., 101., f1 - 1.): [beam(s, V(u, w, fy - .5), V(u + (u - 65.) * .25, w, -12.), .3, .3, 'beam') for u in (fu + .5, tu1 - .5)]; beam(s, V(fu + .5, w, 3.), V(tu1 - .5, w, -3.), .13, .13, 'beam')
[rod(s, (fu + .4, w, fy), (fu + .4, w, fy + 3.2), .09, 'beam') for w in (93.2, 98.8)]; rod(s, (fu + .4, 93.2, fy + 3.1), (fu + .4, 98.8, fy + 3.1), .08, 'beam'); name_board(s, 'FRIDAY', fu + .45, 96., fy + 2.3, -90, 3.2, False); rod(s, (fu + .4, 94.6, fy + 2.7), (fu + .4, 94.6, fy + 3.1), .025, 'dark'); [beam(s, V(tu1 - .5, 97. + k * 1.7, fy + .1), V(tu1 - .5, 97. - k * 1.7, fy + 2.1), .3, .07, 'wood') for k in (-1, 1)]; words(s, 'CLOSED FOR THE WEEKEND', .24, (tu1 - .32, 102.2, fy + 1.4), 'ink', 90, .01); bx(s, (.08, 3.8, .6), (tu1 - .4, 102.2, fy + 1.4), 'pale', .02); [rod(s, (tu1 - .4, 102.2 + k, fy), (tu1 - .4, 102.2 + k, fy + 1.2), .05, 'wood') for k in (-1.5, 1.5)]
for u, w in ((64.6, 91.6), (65.2, 100.4), (64.2, 104.4)): bx(s, (.42, .34, 1.1), (u, w, fy + .75), 'black', .1); s.ball(.17, P(u, w, fy + 1.48), 'black', seg=8); s.cyl(.3, .04, P(u, w, fy + 1.58), 'black', seg=10, bevel=0); s.cyl(.17, .2, P(u, w, fy + 1.68), 'black', seg=9, bevel=0); bx(s, (.5, .2, .4), (u + .1, w + .5, fy + .2), ('teal', 'plum', 'navy')[int(w) % 3], .03)   # they've been waiting since the line was built
finish(s, 'Friday'); O_['friday'] = mark(EAST, 96.)
O_['trunks'] = [dict(name='over', trunk='TrunkT', zone='0', at=[-16.4, -.5, 0.], out=[1, 0]), dict(name='sunday', trunk='TrunkT', zone='L:SUN', at=[-12.2, -3.3, sy], out=[1, 0]), dict(name='monday', trunk='TrunkP', zone='L:MON', at=[4.2, m0 + .85, my], out=[0, 1]), dict(name='saturday', trunk='TrunkP', zone='L:SAT', at=[64.4, t0 + 1., ty], out=[0, 1])]
O_['length'] = round(STEP_ * N_, 3); json.dump(O_, open(os.path.join(ROOT, 'line.json'), 'w')); export('models/line.glb'); print('LINE', legs, 'bents,', len(O_['solids']), 'solids, stops', [(a['id'], a['x']) for a in O_['stops']], 'friday', O_['friday'], 'in all', END - START + O_['length'])
