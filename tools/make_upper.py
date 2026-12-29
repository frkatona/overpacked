"""blender -b --factory-startup --python tools/make_upper.py   THE UPPER ROOM at Deacon Possum's, which is on the same floor: five games that every such place has, each of them built by somebody who couldn't stop.
Writes models/upper.glb, a texture or two in models/deacon, and upper.json: the machines and where one stands at them, what is in the way, lamps, and the frame each machine is measured in. Why the games are
the way they are is in UPPER-ROOM.md. In a machine's own frame x goes to the right of whoever plays, y into the machine and z up from the floor. Run make_deacon.py first."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from place import *; from paint import _rod; begin(1678, 'models/deacon')
T_ = json.load(open(os.path.join(ROOT, 'thursday.json'))); GRID.update(u0=T_['u0'], w0=T_['w0'], h=np.array(T_['h'], float).reshape(T_['nu'], T_['nw']) / 100.); DEN = json.load(open(os.path.join(ROOT, 'deacon.json')))
X0, X1, W0, W1 = -92., -70., 78.8, 93.7; Z, C = DEN['floor'], DEN['ceil']; HI = C - Z; DU, DW = DEN['door'][:2]
O = dict(solids=data['solids'], decks=[], links=[], mouths=data['mouths'], lamps=[], cabs=[], frames={})
SET.update(scale=dict(cloud=3.4, panel=2.4))
t = Tex('moss'); f_ = fbm(4); t.tone(f_ > .62, .35); t.tone(f_ < .32, -.45); g_ = fbm(6); t.kind(g_ > .7, 'ivy')   # the carpet up here: green pastures, by the yard
for i in range(30):
    x, y = rnd.uniform(0, N), rnd.uniform(0, N); k = rnd.choice(('gold', 'pale', 'pink', 'gold')); [t.dab(x + math.cos(a) * 2.1, y + math.sin(a) * 2.1, 1.35, 1.35, k, .15) for a in np.arange(5) * math.tau / 5]; t.dab(x, y, 1., 1., 'bad' if k != 'gold' else 'pale', .1)
t.save('cloud')

class Fr:
    """The frame of a machine: looked at along (lu, lw) by whoever stands at (u, w)."""
    def __init__(s, name, lu, lw, u, w): s.l, s.r, s.o, s.t = (lu, lw), (-lw, lu), (u, w), math.degrees(math.atan2(-lu, -lw)); O['frames'][name] = dict(at=[u, w], look=[lu, lw])
    def __call__(s, x, y, z): return (s.o[0] + s.r[0] * x + s.l[0] * y, s.o[1] + s.r[1] * x + s.l[1] * y, Z + z)
    def P(s, x, y, z): return P(*s(x, y, z))
    def box(s, x0, x1, y0, y1, z0, z1, **k): a, b = s(x0, y0, 0), s(x1, y1, 0); solid(min(a[0], b[0]), max(a[0], b[0]), min(a[1], b[1]), max(a[1], b[1]), Z + z0, Z + z1, **k)
F = None
def B(s, size, at, mat, bevel=.02, tilt=(0, 0, 0), top=(1, 1)): s.box(size, F.P(*at), mat, bevel, (tilt[0], tilt[1], A0 + F.t + tilt[2]), top)
def Y(s, r, h, at, mat, way='z', r2=None, seg=16, bevel=.01): s.cyl(r, h, F.P(*at), mat, r2=r2, rot={'z': (0, 0, A0 + F.t), 'y': (90, 0, A0 + F.t), 'x': (0, 90, A0 + F.t)}[way], seg=seg, bevel=bevel)
def K(s, r, at, mat, sc=(1, 1, 1), seg=10): s.ball(r, F.P(*at), mat, sc, (0, 0, A0 + F.t), seg)
def L(s, a, b, r, mat): rod(s, F(*a), F(*b), r, mat)
def W(s, text, size, at, mat, depth=.02): words(s, text, size, F(*at), mat, F.t, depth)
def Rg(s, R, r, at, mat, way='y', seg=28, around=7, arc=360): s.ring(R, r, F.P(*at), mat, {'z': (0, 0, A0 + F.t), 'y': (90, 0, A0 + F.t), 'x': (0, 90, A0 + F.t)}[way], seg, around, arc)
def Pr(s, pts, thick, at, mat, bevel=.01, turn_=0): s.prism(pts, thick, F.P(*at), mat, bevel, (0, 0, A0 + F.t + turn_))
def part(s, name, at): return finish(s, name, None, None, F.P(*at))
def board(s, wide, high, at, text, size, back='sign', ink='lamp', under=None):
    x, y, z = at; B(s, (wide, .12, high), (x, y, z), 'gold', .04); B(s, (wide - .14, .12, high - .14), (x, y - .03, z), back, .03); W(s, text, size, (x, y - .11, z + (.0 if not under else size * .32)), ink, .02)
    if under: W(s, under, size * .42, (x, y - .11, z - size * .78), 'pale', .01)
def bulbs(s, a, b, n): [s.ball(.05, F.P(*(a[i] + (b[i] - a[i]) * (k + .5) / n for i in range(3))), 'lamp' if (k * 7) % 5 else 'dark', seg=6) for k in range(n)]
def star(r): return [(r * (1 if k % 2 == 0 else .42) * math.sin(k * math.pi / 5), r * (1 if k % 2 == 0 else .42) * math.cos(k * math.pi / 5)) for k in range(10)]
def cloud(s, u, w, z, k, turn_):
    for x, y, r in ((-.75, 0, .34), (-.3, .16, .46), (.25, .1, .5), (.75, 0, .32), (0, -.08, .5)): s.cyl(r * k, .05, P(u + (x * k if turn_ in (0, 180) else 0), w + (x * k if turn_ in (90, -90) else 0), z + y * k), 'marble', rot=(90, 0, A0 + turn_), seg=14, bevel=0)

# The room ----------------------------------------------------------------------------------------------------------------
s = Shape(); e = .02; mu, mw = (X0 + X1) / 2, (W0 + W1) / 2
LD, LG = DEN['loft_door'][:2]
for u, w, su, sw in ((X1 - e, (W0 + LD - LG) / 2, .06, LD - LG - W0), (X1 - e, (LD + LG + W1) / 2, .06, W1 - LD - LG), (X0 + e, mw, .06, W1 - W0), (mu, W1 - e, X1 - X0, .06), ((X0 + DU - DW) / 2, W0 + e, DU - DW - X0, .06), ((DU + DW + X1) / 2, W0 + e, X1 - DU - DW, .06)):
    bx(s, (su, sw, 1.1), (u, w, Z + .55), 'T_panel', 0); bx(s, (su + .03, sw + .03, .1), (u, w, Z + 1.14), 'gold', 0); bx(s, (su, sw, HI - 1.2), (u, w, Z + 1.2 + (HI - 1.2) / 2), 'tank', 0)
bx(s, (.06, LG * 2, HI - 2.6), (X1 - e, LD, Z + 2.6 + (HI - 2.6) / 2), 'tank', 0); [bx(s, (.5, .16, 2.7), (X1 + .13, LD + k * (LG + .06), Z + 1.35), 'gold', .03) for k in (-1, 1)]; bx(s, (.5, LG * 2 + .28, .16), (X1 + .13, LD, Z + 2.68), 'gold', .03); bx(s, (.12, 3.2, 1.05), (X1 - .1, LD, Z + 3.5), 'gold', .04); bx(s, (.12, 3.04, .9), (X1 - .13, LD, Z + 3.5), 'plum', .03); words(s, 'THE CHOIR LOFT', .29, (X1 - .21, LD, Z + 3.62), 'lamp', -90, .02); words(s, '(GROUND LOFT)', .17, (X1 - .21, LD, Z + 3.26), 'pale', -90, .012)
bx(s, (DW * 2, .06, HI - 2.6), (DU, W0 + e, Z + 2.6 + (HI - 2.6) / 2), 'tank', 0); [bx(s, (.16, .14, 2.7), (DU + k * (DW + .06), W0 + .04, Z + 1.35), 'gold', .03) for k in (-1, 1)]; bx(s, (DW * 2 + .28, .14, .16), (DU, W0 + .04, Z + 2.68), 'gold', .03); words(s, 'THE LOWER ROOM', .2, (DU, W0 + .12, Z + 3.1), 'lamp', 0, .015); words(s, '(ALSO THIS FLOOR)', .13, (DU, W0 + .12, Z + 2.88), 'pale', 0, .01)
bx(s, (X1 - X0, W1 - W0, .06), (mu, mw, C - .02), 'navy', 0)
for i in range(24):
    side = i % 4; a = rnd.uniform(.05, .95); z = rnd.uniform(Z + 2.6, C - .7); k = rnd.uniform(.5, 1.)
    if side == 0: cloud(s, X0 + .08, W0 + a * (W1 - W0), z, k, 90)
    elif side == 1: abs(W0 + a * (W1 - W0) - LD) > 2.6 and cloud(s, X1 - .08, W0 + a * (W1 - W0), z, k, -90)
    elif side == 2: cloud(s, X0 + a * (X1 - X0), W1 - .08, z, k, 180)
    elif abs(X0 + a * (X1 - X0) - DU) > 2.2: cloud(s, X0 + a * (X1 - X0), W0 + .08, z, k, 0)
for i in range(60): u, w = rnd.uniform(X0 + .5, X1 - .5), rnd.uniform(W0 + .5, W1 - .5); s.prism(star(rnd.uniform(.07, .2)), .03, P(u, w, C - .07), 'gold' if i % 4 else 'pale', 0, (90, 0, rnd.uniform(0, 90)))
for u, w, f in ((-81.4, 86.2, 0), (-75., 83.6, 30), (-88.6, 80.9, 60), (-72.2, 91.4, 200)):   # cardboard angels on wires, cut from the same pattern
    z = C - 1.25; q = yaw(f); rod(s, (u, w, z + .3), (u, w, C), .01, 'pale'); s.cyl(.02, .34, P(u, w, z - .05), 'pale', r2=.02, seg=6); s.prism([(-.3, -.42), (.3, -.42), (.08, .2), (-.08, .2)], .04, P(u, w, z), 'pale', 0, q); s.cyl(.13, .05, P(u, w, z + .3), 'skin', rot=(90, 0, q[2]), seg=12, bevel=0); s.ring(.12, .016, P(u, w, z + .5), 'gold', (12, 0, 0), 14, 5); [s.prism([(o * .06, .12), (o * .62, .42), (o * .5, -.02), (o * .1, -.06)], .03, P(u, w, z), 'marble', 0, q) for o in (-1, 1)]
for u, w, a in ((-81.2, 84.6, 1),):   # somewhere to sit, round a palm that never was one
    s.cyl(1.05, .1, P(u, w, Z + .46), 'coral', seg=20, bevel=.03); s.cyl(.8, .42, P(u, w, Z + .21), 'dark', seg=16, bevel=0); s.cyl(.42, .5, P(u, w, Z + .72), 'gold', r2=.5, seg=14); s.cyl(.4, .04, P(u, w, Z + .96), 'strap', seg=14, bevel=0); s.cyl(.09, 2., P(u, w, Z + 1.9), 'strap', r2=.06, seg=8, bevel=0); [s.ring(.095 - i * .003, .02, P(u, w, Z + 1.1 + i * .2), 'bag', None, 8, 4) for i in range(9)]
    for i in range(9): a_ = i * math.tau / 9; d_ = Vector((math.cos(a_), math.sin(a_), 0)); b = bmesh.new(); O_ = Vector(P(u, w, Z + 2.9)); q = d_.cross(Vector((0, 0, 1))); g = [(O_ + d_ * r + Vector((0, 0, h)), o) for r, h, o in ((.05, 0, .03), (.45, .22, .13), (.9, .12, .15), (1.25, -.25, .02))]; v = [(b.verts.new(p_ - q * o), b.verts.new(p_ + Vector((0, 0, .05))), b.verts.new(p_ + q * o)) for p_, o in g]; [b.faces.new((m[k], m[k + 1], n_[k + 1], n_[k])) for m, n_ in zip(v, v[1:]) for k in (0, 1)]; s._take(b, 'teal' if i % 2 else 'moss', (0, 0, 0), None, 0, 1)
    round_(u, w, 1.05, Z, Z + .5, see=1); round_(u, w, .4, Z, Z + 3., see=1)
bx(s, (2.2, .08, 2.5), (-87.4, W0 + .08, Z + 1.25), 'dark', .02); words(s, 'KITCHEN', .26, (-87.4, W0 + .12, Z + 2.75), 'lamp', 0, .01); [(bx(s, (1.04, .06, 2.3), (-87.4 + o * .54, W0 + .14, Z + 1.18), 'steel', .02), s.cyl(.17, .08, P(-87.4 + o * .54, W0 + .15, Z + 1.75), 'black', rot=(90, 0, A0), seg=14, bevel=0)) for o in (-1, 1)]   # there's one on this side too
O['frames'] = {}; F = Fr('rules', 0, -1, -81.1, 80.8); B(s, (2.7, .1, 2.2), (0, 1.93, 2.3), 'gold', .04); B(s, (2.56, .1, 2.06), (0, 1.9, 2.3), 'pale', .02); W(s, 'HOUSE RULES', .24, (0, 1.83, 3.06), 'bad', .01)
for i, (a, b) in enumerate((('THE MACHINE', 'DOES THE HARD PART'), ('YOU WILL BE', 'WARNED FIRST'), ('ONE MISTAKE', 'IS NOT THE END'), ('IT IS NOT LUCK', 'UNLESS IT SAYS SO'))): W(s, str(i + 1), .22, (-1.12, 1.83, 2.68 - i * .42), 'coral', .006); W(s, a, .125, (.1, 1.83, 2.76 - i * .42), 'ink', .004); W(s, b, .125, (.1, 1.83, 2.59 - i * .42), 'ink', .004)
finish(s, 'UpperIn'); data['mouths'].append(dict(at=[-87.4, 80.2], out=[0, 1], what='kitchen'))

# THE COLLECTION PLATE, a coin pusher ----------------------------------------------------------------------------------------------------
F = Fr('plate', 0, -1, -84.5, 82.); s = Shape(); BK, DZ, HW = 2.25, 1., .64   # its back wall, how high the deck is, and half of how wide
B(s, (1.66, 1.5, .94), (0, 1.75, .47), 'plum', .04); B(s, (1.3, 1.24, .06), (0, 1.66, DZ - .03), 'navy', 0); [B(s, (.05, 1.5, .92), (o * .84, 1.75, .47), 'gold', .01) for o in (-1, 1)]
for o in (-1, 1):
    B(s, (.1, .86, .34), (o * (HW + .06), BK - .42, DZ + .14), 'coral', .02); B(s, (.22, .5, .05), (o * (HW + .13), 1.22, DZ - .16), 'black', 0); B(s, (.05, .5, .3), (o * (HW + .26), 1.22, DZ - .06), 'coral', .01); B(s, (.1, 1.5, 1.6), (o * .92, 1.8, 1.75), 'plum2', .02); B(s, (.12, .1, 2.6), (o * .92, 1.04, 1.3), 'gold', .02); W(s, 'BUILDING', .075, (o * .72, .99, .84), 'pale', .004); W(s, 'FUND', .075, (o * .72, .99, .75), 'pale', .004)
B(s, (1.9, .4, 2.1), (0, BK + .3, 2.05), 'plum2', .03); Pr(s, [(-1., 0), (1., 0), (0, .8)], .5, (0, BK + .25, 3.1), 'plum', .03); B(s, (1.3, .04, .8), (0, BK + .08, 1.6), 'strap', 0)
for i in range(9): h = .7 + .5 * math.cos((i - 4) * .4); Y(s, .065, h, ((i - 4) * .155, BK + .06, 2.2 + h / 2), 'gold' if i % 2 else 'pale', seg=10); Y(s, .02, .1, ((i - 4) * .155, BK - .01, 2.32), 'black', 'y', seg=6, bevel=0)
board(s, 2.1, .5, (0, 1.02, 2.72), 'THE COLLECTION PLATE', .17, 'plum'); bulbs(s, (-1., .94, 2.42), (1., .94, 2.42), 12); L(s, (-.84, BK - .36, 1.62), (.84, BK - .36, 1.62), .018, 'steel')
for o, n_, m_ in ((-1, 'SOME', 'LUCK'), (1, 'MOSTLY', 'YOU')): B(s, (.4, .03, .3), (o * .52, .985, .5), 'pale', .01); W(s, n_, .085, (o * .52, .96, .54), 'ink', .003); W(s, m_, .085, (o * .52, .96, .43), 'bad', .003)   # the fourth house rule: it says so
finish(s, 'CabPlate'); F.box(-.95, .95, 1., 2.6, 0, 3.); O['cabs'].append(dict(id='plate', at=list(F(0, 0, 0)[:2]), look=[0, -1], y=Z))
s = Shape(); B(s, (1.27, .62, .1), (0, BK - .31, DZ + .05), 'coral', .012); B(s, (1.27, .03, .12), (0, BK - .605, DZ + .06), 'gold', .01); [K(s, .03, ((i - 3) * .19, BK - .63, DZ + .06), 'lamp', seg=6) for i in range(7)]; part(s, 'Pew', (0, BK - .62, DZ))   # its front edge is where it's held
s = Shape(); Y(s, .07, .16, (0, 0, 0), 'gold', r2=.045, seg=10); Y(s, .1, .05, (0, 0, .1), 'coral', seg=10); B(s, (.05, .12, .05), (0, 0, .15), 'steel', .01); part(s, 'Chute', (0, 0, 0))
s = Shape(); Y(s, .24, .03, (0, 0, 0), 'gold', r2=.27, seg=20); Rg(s, .27, .02, (0, 0, .025), 'gold', 'z', 20, 6); Y(s, .2, .012, (0, 0, .018), 'bad', seg=18, bevel=0); K(s, .11, (0, 0, -.13), 'skin', seg=12); Y(s, .12, .04, (0, 0, -.05), 'hair', seg=12); [K(s, .018, (o * .04, -.1, -.12), 'black', seg=5) for o in (-1, 1)]; B(s, (.09, .02, .02), (0, -.105, -.18), 'hair', 0); Y(s, .13, .24, (0, 0, -.36), 'teal', r2=.07, seg=10); [L(s, (o * .12, 0, -.3), (o * .22, -.02, -.02), .025, 'teal') for o in (-1, 1)]; part(s, 'Usher', (0, 0, 0))
def folk(i):
    s = Shape(); c = ('pale', 'gold', 'coral', 'teal', 'grey')[i]; Y(s, .085, .02, (0, 0, .01), 'dark', seg=14, bevel=0); Y(s, .07, .17, (0, 0, .1), c, r2=.035, seg=12); K(s, .05, (0, 0, .22), 'skin' if i < 4 else 'grey', seg=10); [K(s, .009, (o * .018, -.045, .225), 'black', seg=5) for o in (-1, 1)]
    if i == 0: K(s, .055, (0, .015, .24), 'slate', (1, 1, .9), 9); K(s, .025, (0, .05, .28), 'slate', seg=6)
    if i == 1: Y(s, .06, .012, (0, 0, .262), 'dark', seg=12, bevel=0); Y(s, .042, .07, (0, 0, .3), 'dark', seg=12); B(s, (.07, .03, .06), (.06, -.05, .1), 'strap', .01)
    if i == 2: [Y(s, .012, .1 + .03 * abs(k), (k * .03, .05, .3), 'gold', seg=6, bevel=0) for k in (-2, -1, 0, 1, 2)]
    if i == 3: Y(s, .055, .05, (0, 0, .27), 'navy', seg=10); L(s, (.06, -.05, .04), (.06, -.05, .26), .008, 'gold'); Rg(s, .02, .006, (.06, -.05, .28), 'gold', 'y', 10, 4)
    if i == 4: Y(s, .035, .08, (0, -.05, .21), 'pale', 'y', .012, 8, 0); Y(s, .075, .01, (0, 0, .262), 'straw', seg=14, bevel=0); Y(s, .045, .05, (0, 0, .29), 'straw', seg=12, bevel=0); [K(s, .022, (o * .045, .01, .25), 'pink', seg=6) for o in (-1, 1)]
    part(s, 'Folk_%d' % i, (0, 0, 0))
[folk(i) for i in range(5)]

# A WHEEL IN A WHEEL, hoops ----------------------------------------------------------------------------------------------------------------
F = Fr('wheels', 0, 1, -77.6, 88.6); s = Shape(); CY, CZ, R1, R2 = 3.5, 2.75, 1.12, .5
B(s, (4.2, .1, 5.), (0, 4.9, 2.6), 'navy', 0); [Pr(s, [(math.cos(a - .05) * .3, math.sin(a - .05) * .3), (math.cos(a - .07) * 2.6, math.sin(a - .07) * 2.6), (math.cos(a + .07) * 2.6, math.sin(a + .07) * 2.6), (math.cos(a + .05) * .3, math.sin(a + .05) * .3)], .03, (0, 4.82, CZ), 'plum2' if i % 2 else 'plum', 0) for i, a in enumerate(np.arange(16) * math.tau / 16)]
for o in (-1, 1): L(s, (o * 1.5, 4.5, 0), (o * .1, 4.3, CZ), .07, 'steel'); B(s, (.1, 3.1, .5), (o * 1.98, 2.65, .8), 'coral', .02); B(s, (.12, .12, 4.9), (o * 1.98, 4.6, 2.45), 'gold', .02); B(s, (.12, .12, 1.3), (o * 1.98, 1.15, .65), 'gold', .02); [L(s, (o * 1.98, 1.2 + i * .42, 1.05), (o * 1.98, 1.2 + i * .42 + .3, 1.05 + i * .43), .012, 'pale') for i in range(8)]; L(s, (o * 1.98, 1.2, 1.1), (o * 1.98, 4.6, 4.6), .025, 'pale')
s.box((3.86, 3.45, .06), F.P(0, 2.9, .78), 'teal', 0, (7, 0, A0 + F.t)); B(s, (4.06, .18, .8), (0, 1.12, .4), 'coral', .03); B(s, (4.1, .24, .1), (0, 1.1, .84), 'gold', .02); W(s, 'EVERY FOUR YOU MAKE, IT GETS MORE SO', .15, (0, 1., .45), 'pale', .008)
[K(s, .1, (-1.5 + i * .23 + .02 * (i % 3), 1.45 + .12 * (i % 2), .76), 'bad', seg=9) for i in range(14)]; board(s, 3.7, .56, (0, 4.5, 4.86), 'A WHEEL IN A WHEEL', .3, 'plum2'); bulbs(s, (-1.8, 4.42, 4.5), (1.8, 4.42, 4.5), 16); finish(s, 'CabWheels'); F.box(-2.05, 2.05, 1., 5., 0, 1.1, see=1); F.box(-2.05, 2.05, 4.1, 5., 0, 5.)
O['cabs'].append(dict(id='wheels', at=list(F(0, 0, 0)[:2]), look=[0, 1], y=Z))
s = Shape(); Rg(s, R1, .055, (0, CY + .24, CZ), 'gold', 'y', 36, 8); Rg(s, R1 - .13, .02, (0, CY + .24, CZ), 'steel', 'y', 36, 5)
for i in range(16): a = (i + .5) * math.tau / 16; x, z = math.cos(a) * R1, math.sin(a) * R1; K(s, .06, (x, CY + .18, CZ + z), 'pale', seg=8); K(s, .028, (x, CY + .125, CZ + z), 'black', seg=6)
for i in range(8): a = i * math.tau / 8; L(s, (math.cos(a) * .2, CY + .26, CZ + math.sin(a) * .2), (math.cos(a) * R1, CY + .26, CZ + math.sin(a) * R1), .025, 'coral' if i % 2 else 'gold')
part(s, 'WOuter', (0, CY + .24, CZ)); s = Shape(); Rg(s, R2, .04, (0, CY + .1, CZ), 'glow2', 'y', 26, 7); [L(s, (math.cos(a) * .12, CY + .12, CZ + math.sin(a) * .12), (math.cos(a) * R2, CY + .12, CZ + math.sin(a) * R2), .018, 'glow2') for a in np.arange(5) * math.tau / 5]; part(s, 'WInner', (0, CY + .1, CZ))
s = Shape(); K(s, .19, (0, CY + .12, CZ), 'dark', seg=14)   # a face each way: the Deacon, the Sister, the Brother, and a suitcase
K(s, .1, (0, CY - .04, CZ), 'pale', seg=9); Y(s, .06, .14, (0, CY - .12, CZ - .02), 'pale', 'y', .02, 8, 0); [K(s, .025, (o * .05, CY - .12, CZ + .05), 'black', seg=6) for o in (-1, 1)]; Y(s, .14, .02, (0, CY - .02, CZ + .1), 'straw', seg=12, bevel=0)
K(s, .1, (.17, CY + .12, CZ), 'pale', seg=9); Y(s, .04, .1, (.28, CY + .12, CZ), 'gold', 'x', .005, 7, 0); K(s, .04, (.17, CY + .12, CZ + .11), 'coral', seg=6); K(s, .1, (-.17, CY + .12, CZ), 'bag', seg=9); [B(s, (.02, .05, .13), (-.18, CY + .12 + o * .1, CZ - .03), 'strap', .01) for o in (-1, 1)]; B(s, (.2, .1, .15), (0, CY + .3, CZ), 'coral', .02); part(s, 'WHub', (0, CY + .12, CZ))
def hoop(name, r, c, eye):
    s = Shape(); Rg(s, r + .012, .02, (0, 0, 0), c, 'z', 20, 6); [L(s, (math.cos(a) * r, math.sin(a) * r, -.01), (math.cos(a + .3) * r * .62, math.sin(a + .3) * r * .62, -.24), .008, 'pale') for a in np.arange(9) * math.tau / 9]; Rg(s, r * .62, .01, (0, 0, -.24), 'pale', 'z', 12, 4)
    if eye: K(s, .1, (0, r + .07, .12), 'pale', seg=10); K(s, .05, (0, r - .005, .12), 'bad', seg=8); K(s, .022, (0, r - .05, .12), 'black', seg=6)
    else: B(s, (r * 2.3, .03, .34), (0, r + .06, .16), 'marble', .02); B(s, (r * 1.1, .02, .16), (0, r + .04, .12), 'coral', .01); B(s, (r * .9, .025, .11), (0, r + .038, .12), 'marble', .005)
    L(s, (0, r + .06, .1), (0, r + .2, .1), .02, 'steel'); part(s, name, (0, 0, 0))
hoop('Hoop', .19, 'coral', 0); hoop('EyeHoop', .14, 'glow2', 1); s = Shape(); K(s, .108, (0, .21, .12), 'plum', (1, 1, 1), 10); part(s, 'EyeLid', (0, 0, 0))

# FISHERS OF MEN ----------------------------------------------------------------------------------------------------------------
F = Fr('fish', 1, 0, -74.2, 87.2); s = Shape(); T0, T1 = .72, 2.42   # the bottom of the sea and the top of it
B(s, (3.1, 1.3, T0), (0, 2.1, T0 / 2), 'teal', .04); B(s, (2.86, .06, T1 - T0 + .1), (0, 2.66, (T0 + T1) / 2), 'navy', 0); B(s, (2.86, 1.1, .05), (0, 2.1, T0 + .01), 'sand', 0)
for o in (-1, 1): B(s, (.16, 1.3, T1 - T0 + .1), (o * 1.5, 2.1, (T0 + T1) / 2 + .02), 'teal', .03); Y(s, .1, 1.9, (o * 1.5, 1.42, 1.6), 'gold', seg=10); K(s, .13, (o * 1.5, 1.42, 2.6), 'gold', seg=10)
for i, (x, h) in enumerate(((-1.2, .7), (-1.05, .45), (-.3, .3), (.52, .5), (1.12, .85), (1.24, .55))): [Pr(s, [(-.05, 0), (.05, 0), (.03 + .05 * k, h * .5), (.0, h * (1 - .2 * abs(k))), (-.03 + .05 * k, h * .5)], .02, (x + k * .07, 2.5 - .04 * k, T0), 'moss' if i % 2 else 'teal', 0) for k in (-1, 0, 1)]
B(s, (.42, .24, .3), (.75, 2.35, T0 + .13), 'coral', .03, (0, 12, 20)); B(s, (.05, .26, .32), (.65, 2.35, T0 + .13), 'strap', .01, (0, 12, 20)); Y(s, .16, .34, (-.7, 2.4, T0 + .16), 'slate', seg=10); [Y(s, .09, .2, (-.7 + k * .2, 2.42, T0 + .1), 'slate', seg=8) for k in (-1, 1)]; [Pr(s, [(-.12, 0), (.12, 0), (0, .2)], .1, (-.7, 2.4, T0 + .33), 'coral', 0)]
board(s, 3., .56, (0, 1.5, 3.42), 'FISHERS OF MEN', .29, 'teal'); [L(s, (o * 1.3, 1.5, 2.6), (o * 1.3, 1.5, 3.2), .03, 'gold') for o in (-1, 1)]; bulbs(s, (-1.4, 1.42, 3.09), (1.4, 1.42, 3.09), 14)
B(s, (2.9, .5, .12), (0, 1.24, T0 + .04), 'gold', .02); W(s, 'WHAT YOU CATCH IS BAIT FOR SOMETHING WORSE', .092, (0, 1.42, .42), 'pale', .006); Y(s, .34, .07, (0, 1.42, 2.84), 'pale', 'y', seg=24); Rg(s, .34, .03, (0, 1.38, 2.84), 'gold', 'y', 24, 6)
for k in range(9): a = math.radians(210 - k * 30); B(s, (.02, .02, .07), (math.cos(a) * .27, 1.37, 2.84 + math.sin(a) * .27), 'black' if k < 6 else 'bad', 0, (0, 90 - math.degrees(a), 0))
Pr(s, [(math.cos(math.radians(a)) * r, math.sin(math.radians(a)) * r) for r, q in ((.31, (30, 15, 0, -15, -30)), (.2, (-30, -15, 0, 15, 30))) for a in q], .012, (0, 1.375, 2.84), 'coral', 0); finish(s, 'CabFish'); F.box(-1.6, 1.6, .98, 2.75, 0, 3.); O['cabs'].append(dict(id='fish', at=list(F(0, 0, 0)[:2]), look=[1, 0], y=Z))
s = Shape(); B(s, (.03, .02, .3), (0, 0, .11), 'bad', .005); Y(s, .04, .03, (0, 0, 0), 'black', 'y', seg=10); part(s, 'Needle', (0, 0, 0)); s = Shape(); Y(s, .15, .05, (0, 0, 0), 'coral', 'y', seg=16); [L(s, (0, 0, 0), (math.cos(a) * .15, 0, math.sin(a) * .15), .02, 'gold') for a in (0, 2.1, 4.2)]; Y(s, .03, .16, (.12, -.1, 0), 'pale', 'y', seg=8); part(s, 'Crank', (0, 0, 0))
for i, (c, y) in enumerate((('tank', 1.62), ('glow2', 1.9), ('teal', 2.3))): s = Shape(); n_ = 14; Pr(s, [(-1.62, -.2)] + [(-1.62 + k * 3.24 / (n_ * 2), (.09 if k % 2 else -.02)) for k in range(n_ * 2 + 1)] + [(1.62, -.2)], .03, (0, 0, 0), c, 0); part(s, 'Wave_%d' % i, (0, 0, 0))
s = Shape(); Pr(s, [(-.34, .14), (.34, .14), (.22, -.06), (-.22, -.06)], .22, (0, 0, 0), 'wood', .02); Y(s, .07, .22, (-.1, 0, .22), 'plum', r2=.05, seg=9); K(s, .07, (-.1, 0, .38), 'grey', seg=9); Y(s, .035, .1, (0, 0, .36), 'pale', 'x', .01, 7, 0); Y(s, .1, .015, (-.1, 0, .43), 'straw', seg=12, bevel=0); Y(s, .06, .06, (-.1, 0, .46), 'straw', seg=10, bevel=0); L(s, (-.02, 0, .22), (0, -.12, .52), .012, 'wood'); part(s, 'Boat', (0, 0, 0))
s = Shape(); Rg(s, .045, .013, (0, 0, -.03), 'steel', 'y', 12, 5, 230); L(s, (.045, 0, -.03), (.045, 0, .06), .012, 'steel'); K(s, .03, (.045, 0, .08), 'bad', seg=7); part(s, 'Hook', (0, 0, 0))
def fishman(i):
    """A gentleman as far as the waistcoat. They look along +x."""
    s = Shape(); k = (.5, .66, .95, 1.5)[i]; suit = ('slate', 'bag', 'plum', 'coral')[i]; K(s, .13 * k, (0, 0, 0), suit, (1.7, .7, 1.), 12); Pr(s, [(-.17 * k, 0), (-.36 * k, .13 * k), (-.31 * k, 0), (-.36 * k, -.13 * k)], .03 * k, (0, 0, 0), 'teal' if i < 3 else 'bad', 0); Pr(s, [(-.1 * k, .1 * k), (.06 * k, .11 * k), (-.08 * k, .2 * k)], .025 * k, (0, 0, 0), 'teal', 0)
    if i < 3:
        K(s, .085 * k, (.2 * k, 0, .03 * k), 'skin', seg=10); Pr(s, [(.09 * k, -.02 * k), (.17 * k, -.08 * k), (.09 * k, -.12 * k)], .1 * k, (0, 0, 0), 'pale', 0); K(s, .02 * k, (.265 * k, -.035 * k, .05 * k), 'black', seg=6); Y(s, .1 * k, .015 * k, (.2 * k, 0, .1 * k), 'dark', seg=12, bevel=0); Y(s, .065 * k, (.05, .09, .16)[i] * k, (.2 * k, 0, (.13, .15, .18)[i] * k), 'dark', seg=12, bevel=0)
        if i == 1: B(s, (.14 * k, .05 * k, .1 * k), (.02 * k, -.11 * k, -.12 * k), 'strap', .01)
        if i == 2: K(s, .03 * k, (.27 * k, 0, -.01 * k), 'pale', (1, 2.4, .8), 7); L(s, (-.06 * k, -.1 * k, .0), (.1 * k, -.095 * k, -.04 * k), .008, 'gold')
    else:   # LEVIATHAN has been travelling a long time, and is a trunk
        B(s, (.44 * k, .2 * k, .13 * k), (.04 * k, 0, -.05 * k), 'coral', .02); B(s, (.44 * k, .2 * k, .1 * k), (.0, 0, .085 * k), 'coral', .02, (0, -14, 0)); [B(s, (.03 * k, .21 * k, .24 * k), (x * k, 0, .0), 'strap', .005) for x in (-.08, .12)]; [Pr(s, [(-.014, 0), (.014, 0), (0, .05)], .02, ((.05 + j * .045) * k, -.1 * k, .012 * k), 'marble', 0) for j in range(5)]; K(s, .035 * k, (.15 * k, -.1 * k, .1 * k), 'glow', seg=8); K(s, .016 * k, (.165 * k, -.13 * k, .1 * k), 'black', seg=6)
    part(s, 'Fish_%d' % i, (0, 0, 0))
[fishman(i) for i in range(4)]

# BABEL, a tower ----------------------------------------------------------------------------------------------------------------
F = Fr('babel', 0, 1, -83.9, 88.9); s = Shape(); BY, BZ = 2.1, .62; Y(s, 1.35, .2, (0, BY, .1), 'sand', seg=8, bevel=.03); Y(s, 1.12, .2, (0, BY, .3), 'bag', seg=8, bevel=.03); B(s, (1.3, 1.3, .22), (0, BY, .51), 'sand', .02)
B(s, (3.3, .08, 5.), (0, 4.7, 2.6), 'tank', 0); K(s, .42, (.95, 4.66, 4.2), 'gold', (1, .1, 1), 16); [Pr(s, [(math.cos(a - .12) * .5, math.sin(a - .12) * .5), (math.cos(a) * .72, math.sin(a) * .72), (math.cos(a + .12) * .5, math.sin(a + .12) * .5)], .03, (.95, 4.62, 4.2), 'gold', 0) for a in np.arange(12) * math.tau / 12]; [Pr(s, [(-.8, 0), (.8, 0), (.45, .28), (.1, .2), (-.25, .4), (-.6, .22)], .04, (x, 4.6, z), 'marble', 0) for x, z in ((-1., 3.4), (.7, 2.6), (-.8, 1.7), (1., 1.2))]
for n_, word in ((5, 'BRICK'), (10, 'TALK'), (15, 'DOUBT'), (20, 'NERVE'), (24, 'HEAVEN')): z = BZ + n_ * .125; B(s, (3., .03, .03), (0, 4.5, z), 'coral', 0); B(s, (.66, .05, .2), (-1.24, 4.46, z), 'pale', .01); W(s, word, .1, (-1.24, 4.42, z), 'ink', .004)
for o in (-1, 1): B(s, (.12, .12, 4.95), (o * 1.62, 4.55, 2.48), 'gold', .02)
board(s, 1.9, .62, (-.55, 4.46, 4.75), 'BABEL', .36, 'strap', under='ONE BUTTON. HOW HARD CAN IT BE'); B(s, (.5, .36, .95), (0, .82, .48), 'strap', .03); Y(s, .13, .08, (0, .78, .98), 'bad', seg=14); Y(s, .17, .04, (0, .78, .95), 'gold', seg=14)
L(s, (1.45, 3.1, 0), (1.45, 3.1, 5.2), .05, 'steel'); [L(s, (1.45, 3.1, i * .5), (1.62, 3.1, i * .5 + .25), .015, 'steel') for i in range(10)]; L(s, (1.62, 3.1, 0), (1.62, 3.1, 5.2), .03, 'steel'); finish(s, 'CabBabel'); F.box(-.3, .3, .6, 1.05, 0, 1., see=1); F.box(-1.3, 1.3, 1.05, 3.4, 0, .5, see=1); F.box(-.66, .66, 1.45, 2.75, 0, 3., see=1); F.box(-1.7, 1.7, 4.4, 4.8, 0, 5.); O['cabs'].append(dict(id='babel', at=list(F(0, 0, 0)[:2]), look=[0, 1], y=Z))
s = Shape(); L(s, (1.5, 1., 0), (-1.45, -.35, 0), .035, 'gold'); L(s, (1.5, 1., .3), (-.3, .2, .03), .015, 'gold'); B(s, (.26, .26, .26), (1.5, 1., .04), 'coral', .02); K(s, .07, (1.5, .93, .24), 'skin', seg=8); part(s, 'Jib', (0, 0, 0)); s = Shape(); B(s, (.2, .2, .07), (0, 0, .32), 'coral', .01); [L(s, (0, 0, .3), (x * .34, y * .34, .0), .009, 'pale') for x in (-1, 1) for y in (-1, 1)]; part(s, 'Sling', (0, 0, 0))
for i, c in enumerate(('teal', 'coral', 'gold')): s = Shape(); Y(s, .1, .26, (0, 0, .13), c, r2=.06, seg=9); K(s, .08, (0, 0, .33), 'skin', seg=9); Y(s, .1, .05, (0, 0, .4), 'gold', r2=.05, seg=10); [K(s, .012, (o * .03, -.075, .34), 'black', seg=5) for o in (-1, 1)]; L(s, (.09, -.04, .2), (.15, -.1, .32), .012, 'wood'); B(s, (.1, .04, .05), (.15, -.1, .34), 'steel', .005); part(s, 'Mason_%d' % i, (0, 0, 0))
s = Shape(); B(s, (.5, .2, .5), (0, 0, .3), 'marble', .08); [Y(s, .055, .42, (-.18 + i * .12, 0, -.1 + .04 * abs(i - 1.5)), 'marble', seg=9, bevel=.02) for i in range(4)]; L(s, (.24, 0, .2), (.42, 0, .02), .06, 'marble'); Y(s, .3, .16, (0, 0, .62), 'coral', seg=14); Y(s, .26, .9, (0, 0, 1.1), 'pale', seg=12); part(s, 'Hand', (0, 0, 0))

# THE FLOOD, for up to four ----------------------------------------------------------------------------------------------------------------
F = Fr('flood', -1, 0, -87.4, 85.4); s = Shape(); LX = (-2.4, -.8, .8, 2.4); FY = 4.1
B(s, (6.5, .55, .95), (0, .85, .47), 'navy', .03); B(s, (6.6, .65, .08), (0, .85, .98), 'gold', .02); B(s, (6.5, .1, 4.9), (0, 4.5, 2.5), 'plum2', 0); B(s, (6.5, 2.9, .12), (0, 2.75, .1), 'tank', 0)
for i in range(5): x = (i - 2) * 1.6; B(s, (.1, .3, 4.6), (x, 4.4, 2.3), 'gold', .02)
for i, x in enumerate(LX):
    c = ('teal', 'bad', 'pink', 'plum')[i]; B(s, (1.46, .06, 1.3), (x, 4.42, 1.75), 'navy', 0); [Pr(s, [(-.73, 0)] + [(-.73 + k * .0913, .05 if k % 2 else 0) for k in range(1, 16)] + [(.73, 0), (.73, -.06), (-.73, -.06)], .03, (x, 4.36, z), 'tank', 0) for z in (1.2, 1.5, 1.8, 2.1)]
    B(s, (1.46, .06, .1), (x, 4.4, 2.43), c, .01); B(s, (.05, .1, 1.95), (x - .3, 4.36, 3.5), 'steel', 0); [B(s, (.05, .12, .03), (x - .3, 4.34, 2.6 + k * .1), 'dark', 0) for k in range(19)]; [B(s, (.5, .24, .05), (x + .44, 4.28, 2.62 + k * .46), 'wood', .01) for k in range(4)]
    B(s, (.4, .03, .16), (x, .56, .7), c, .02); W(s, 'ABCD'[i], .13, (x, .53, .7), 'pale', .005); Y(s, .05, .2, (x, .85, 1.1), 'gold', seg=9)
Pr(s, [(-3.25, 0), (-2.6, .3), (-2.2, .16), (-1.3, .52), (-.9, .4), (0, .74), (.8, .36), (1.4, .5), (2.2, .2), (2.7, .32), (3.25, 0)], .1, (0, 4.38, 4.5), 'slate', 0); Pr(s, [(-.34, .5), (0, .74), (.36, .52), (.1, .56), (-.1, .5)], .12, (0, 4.36, 4.5), 'marble', 0); board(s, 2.7, .5, (-1.9, 4.24, 4.84), 'THE FLOOD', .3, 'navy'); board(s, 1.7, .36, (2.2, 4.24, 4.8), 'ARARAT', .2, 'moss'); finish(s, 'CabFlood'); F.box(-3.3, 3.3, .55, 1.15, 0, 1., see=1); F.box(-3.3, 3.3, 1.15, 4.6, 0, 5., nav=1, see=1)
for i, x in enumerate(LX): q = F(x, 0, 0); O['cabs'].append(dict(id='flood%d' % i, at=[round(q[0], 3), round(q[1], 3)], look=[-1, 0], y=Z))
s = Shape(); Y(s, .05, .5, (0, .1, 0), 'gold', 'y', .035, 10); K(s, .08, (0, -.1, 0), 'gold', seg=9); B(s, (.04, .06, .16), (0, -.12, -.1), 'coral', .01); Rg(s, .05, .012, (0, .34, 0), 'coral', 'y', 12, 5); part(s, 'Gun', (0, 0, 0))
s = Shape(); K(s, .26, (0, .12, 0), 'steel', (1.25, .7, 1.), 14); Rg(s, .13, .035, (0, -.07, -.02), 'pink', 'y', 18, 6); Y(s, .12, .03, (0, -.06, -.02), 'black', 'y', seg=16, bevel=0); [(K(s, .045, (o * .2, -.02, .14), 'pale', seg=8), K(s, .02, (o * .2, -.06, .14), 'black', seg=6)) for o in (-1, 1)]; [Pr(s, [(0, 0), (o * .16, .12), (o * .05, .16)], .03, (o * .04, .06, .24), 'steel', 0) for o in (-1, 1)]; part(s, 'Whale', (0, 0, 0))
s = Shape(); Pr(s, [(-.34, .1), (.34, .1), (.26, -.08), (-.26, -.08)], .2, (0, 0, 0), 'bag', .015); B(s, (.4, .16, .14), (0, 0, .17), 'wood', .01); Pr(s, [(-.24, 0), (.24, 0), (.16, .1), (-.16, .1)], .2, (0, 0, .24), 'coral', 0); B(s, (.07, .02, .08), (0, -.085, .16), 'black', 0); part(s, 'Ark', (0, 0, 0))
s = Shape(); [B(s, (.36, .1, .05), (0, 0, 0), 'wood', 0, (0, a, 0)) for a in (0, 45, 90, 135)]; Rg(s, .15, .015, (0, -.05, 0), 'gold', 'y', 16, 5); Y(s, .03, .16, (0, 0, 0), 'steel', 'y', seg=8); part(s, 'Mill', (0, 0, 0))
s = Shape(); K(s, .055, (0, 0, 0), 'marble', (1.6, .8, .9), 9); K(s, .035, (.08, 0, .04), 'marble', seg=7); Y(s, .012, .04, (.125, 0, .035), 'bad', 'x', .002, 5, 0); Pr(s, [(-.07, 0), (-.17, .04), (-.17, -.03)], .02, (0, 0, 0), 'marble', 0); [Pr(s, [(-.04, 0), (.05, 0), (-.03, .16)], .015, (0, o * .035, .02), 'pale', 0) for o in (-1, 1)]; Pr(s, [(0, 0), (.05, .02), (.09, -.01), (.04, -.02)], .015, (.13, 0, .02), 'moss', 0); part(s, 'Dove', (0, 0, 0))
def beast(i):
    s = Shape()
    for o in (-1, 1):
        x = o * .1; c = ('gold', 'pink', 'pale', 'coral')[i]; K(s, .055, (x, 0, .1), c, (1.3, .8, .9), 8); [L(s, (x + a * .045, 0, .08), (x + a * .045, 0, .0), .012, c) for a in (-1, 1)]
        if i == 0: L(s, (x + .05, 0, .12), (x + .08, 0, .31), .018, c); K(s, .028, (x + .1, 0, .32), c, (1.5, .8, .8), 7)
        if i == 1: K(s, .04, (x + .07, 0, .12), c, seg=7); Y(s, .02, .02, (x + .11, 0, .115), 'coral', 'x', seg=8, bevel=0)
        if i == 2: K(s, .032, (x + .06, 0, .18), c, seg=7); K(s, .015, (x + .06, 0, .215), 'coral', seg=5); Y(s, .01, .03, (x + .1, 0, .18), 'gold', 'x', .002, 5, 0)
        if i == 3: B(s, (.14, .08, .1), (x, 0, .12), 'coral', .01); B(s, (.02, .085, .105), (x - .03, 0, .12), 'strap', 0)
    part(s, 'Beast_%d' % i, (0, 0, 0))
[beast(i) for i in range(4)]
for i, (c, hat) in enumerate((('grey', 'straw'), ('pale', 'plum'), ('bag', 'dark'))):   # who plays when nobody does: the band, on plywood
    s = Shape(); Pr(s, [(-.24, 0), (.24, 0), (.2, .72), (-.2, .72)], .04, (0, 0, .3), ('plum', 'teal', 'navy')[i], .01); Y(s, .2, .05, (0, 0, 1.2), c, 'y', seg=16); [Y(s, .035, .06, (o * .075, -.005, 1.25), 'black', 'y', seg=8, bevel=0) for o in (-1, 1)]; B(s, (.5, .05, .06), (0, 0, 1.36), hat, .01); B(s, (.28, .05, .18), (0, 0, 1.46), hat, .01); Y(s, .03, .3, (0, 0, .15), 'steel', seg=7); Y(s, .16, .03, (0, 0, .015), 'dark', seg=12); L(s, (0, .02, .85), (.0, .34, .98), .04, c); part(s, 'Rival_%d' % i, (0, 0, 0))

# THE ROLL, by the door ----------------------------------------------------------------------------------------------------------------
F = Fr('roll', 0, -1, -74.2, 80.8); s = Shape(); B(s, (3., .1, 2.5), (0, 1.93, 2.35), 'gold', .04); B(s, (2.86, .1, 2.36), (0, 1.9, 2.35), 'wood', .02); W(s, 'THE ROLL', .3, (0, 1.83, 3.28), 'lamp', .015); [W(s, q, .09, (.62 + i * .32, 1.83, 3.04), 'pale', .004) for i, q in enumerate(('CALLED', 'CHOSEN', 'KEPT'))]
for i, q in enumerate(('PLATE', 'WHEELS', 'FISHERS', 'BABEL', 'FLOOD')): W(s, q, .19, (-.72, 1.83, 2.78 - i * .34), 'pale', .008); B(s, (2.6, .02, .015), (0, 1.84, 2.61 - i * .34), 'strap', 0); [Rg(s, .085, .018, (.62 + k * .32, 1.83, 2.78 - i * .34), 'gold', 'y', 16, 5) for k in range(3)]
finish(s, 'Roll'); O['cabs'].append(dict(id='roll', at=list(F(0, 0, 0)[:2]), look=[0, -1], y=Z)); O['roll'] = [[[round(.62 + k * .32, 3), 1.84, round(2.78 - i * .34, 3)] for k in range(3)] for i in range(5)]

O['lamps'] = [[-78., 82.4, C - 1.2, 11., 3.4], [-84.5, 82.6, Z + 3.4, 6.5, 1.7], [-77.6, 89.6, Z + 3.6, 8., 3.4], [-75., 87.2, Z + 3.2, 6.5, 1.7], [-84.6, 88.6, Z + 4., 7.5, 3.4], [-87.6, 85.4, Z + 3.6, 8., 2.2], [-74.6, 81.8, Z + 3.4, 6.5, 2.6], [-81.4, 85.6, C - 1.2, 11., 3.2], [-88.8, 91., C - 1.4, 8., 2.6], [-88., 81.4, C - 1.4, 7., 2.4], [-72.4, 91.4, C - 1.4, 7., 2.4], [-63.6, 77.4, Z + 4.4, 7., 2.4]]
O['cabs'] = [{k: ([round(q, 3) for q in v] if k == 'at' else v) for k, v in c.items()} for c in O['cabs']]; json.dump(O, open(os.path.join(ROOT, 'upper.json'), 'w')); export('models/upper.glb'); print('UPPER', len(O['solids']), 'solids', [c['id'] for c in O['cabs']])
