"""blender -b --factory-startup --python tools/make_thursday.py   Thursday, across the line from Wednesday: a few blocks of an old New England street, where the people live who said they'd be back.
The street, the houses with two front doors, the cottage behind its tree, the stone garage, the church and the library are after a real neighbourhood, looked at in street pictures and drawn afresh: no number,
no name of a street, no plate and nobody from there is in it. Writes models/thursday.glb, its textures in models/thursday, and thursday.json. Run make_yard.py first.
u goes out from the track and is negative on this side; w goes along it, away from the yard. The street runs along w; the church is on its far side, the library stands across the end."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from place import *; from paint import _rod; begin(406, 'models/thursday')
SET.update(scale=dict(clap=2.2, cream=2.2, cement=3., seam=3.4, granite=4., mossy=3.4, brownstone=3., tile=2.8, umber=2.8, shingle=2.8, oldtar=6., walk=4., brick=2., lawn=4.2, leafy=4., gravel=3., needle=2.2, block=1.6, concrete=3.2, reed=1.6, ivy=2.2, field=2.6, wood=1.4))
data.update(lits=[], knocks=[], lampposts=[], owners=[], crows=[], barrels=[], arrows=[], seats=[], sheds=[])

# Textures: what isn't in models/town already ---------------------------------------------------------------------------------------------------
def clap(name, kind, high, peel):
    """Clapboards, with the rain of a hundred years in them."""
    t = Tex(kind); t.t[:] = -.15; f = fbm(16, cy=1); t.tone(f > .72, .3); t.tone(f < .3, -.45); g = val(64, cy=3); t.tone(g < .14, -.5); t.tone(Y_ % high == high - 1, -.9); t.tone(Y_ % high == 0, .35)
    p = fbm(6, cy=5); t.kind(p > 1 - peel, 'slate'); t.tone(p > 1 - peel, -.5)
    for i in range(N // high): x = rnd.randrange(N); t.t[i * high:(i + 1) * high - 1, x] -= .7
    t.save(name)
clap('clap', 'marble', 8, .1); clap('cream', 'sand', 8, .07)
t = Tex('marble'); t.t[:] = -.2   # shingles of cement, with a wave in their lower edge
for r in range(8):
    x0 = 11 * (r % 2)
    for c in range(6):
        q = [(x0 + c * 22 + i) % N for i in range(22)]; d = rnd.uniform(-.3, .15); t.t[r * 16:r * 16 + 16, q] += d
        for i, x in enumerate(q): e = int(round(1.4 + 1.4 * math.sin(i * 1.15))); t.t[(r * 16 + 14 + e - 2) % N, x] -= .95
        t.t[r * 16:r * 16 + 15, q[0]] -= .8
f = fbm(12, cy=1); t.tone(f < .32, -.5); p = fbm(4); t.kind(p > .8, 'slate'); t.tone(p > .8, -.35); t.kind(fbm(7) > .92, 'lichen'); t.save('cement')
def ashlar(name, kinds, rows, lo, hi, much, line=1, rough=.4):
    """Squared stones, course on course, no two the same."""
    t = Tex(kinds[0]); y = 0
    while y < N:
        h = min(rnd.choice(rows), N - y); h = N - y if N - y - h < min(rows) else h; x = rnd.randrange(N); end = x + N
        while x < end:
            w = min(rnd.randint(lo, hi), end - x); w = end - x if end - x - w < lo else w; q = [(x + i) % N for i in range(w)]; k = rnd.choice(kinds); t.k[y:y + h, q] = IDX[k]; t.t[y:y + h, q] = rnd.uniform(-much, much); t.t[y:y + line, q] = .5; t.t[y + h - line:y + h, q] = -1.; t.t[y:y + h, q[0]] = -1.; x += w
        y += h
    f = fbm(9); t.tone(f > .7, rough); t.tone(f < .28, -rough); return t
ashlar('seam', ('sand', 'habit', 'slate', 'concrete', 'slate', 'habit', 'sand', 'leaf'), (7, 9, 11, 14), 8, 26, .45).save('seam')
ashlar('granite', ('concrete', 'concrete', 'marble', 'slate', 'concrete'), (14, 16, 18), 22, 44, .35, 1, .45).save('granite'); t = ashlar('mossy', ('slate', 'concrete', 'slate', 'habit'), (12, 16, 20), 18, 40, .3, 1, .5); t.t -= .45; g = fbm(4); m = g > .56; t.kind(m, 'lichen'); t.t[m] = -.5; t.tone(m & (fbm(9) > .62), .7); t.save('mossy'); ashlar('brownstone', ('habit',), (16, 16), 26, 44, .3, 1, .4).save('brownstone'); ashlar('brick', ('barn', 'habit', 'barn', 'barn'), (6,), 15, 17, .35).save('brick')
t = courses('tile', 'barn', 8, 7, 9, .35, 0); t.t -= .45; t.tone(fbm(4) < .3, -.4); t.save('tile'); t = courses('umber', 'habit', 8, 10, 18, .3, 0); t.t -= .25; t.save('umber')
t = Tex('tar'); f = val(64); t.tone(f > .82, .5); t.tone(f < .18, -.55); g = fbm(2); t.tone(g > .62, .4)   # asphalt that has been mended more often than laid
for x, y, w, h, d in ((14, 0, 26, 128, -.55), (70, 20, 34, 40, .45), (58, 84, 40, 26, -.5), (104, 60, 16, 50, .4)): t.t[y:y + h, x:x + w] += d; t.t[y:y + h, x] = -1.1; t.t[y:y + h, min(N - 1, x + w)] = -1.1; t.t[y % N, x:x + w] = -1.1
for s_ in (2, 2, 3): c = np.abs(fbm(s_) - .5); t.tone((c < .013) & (fbm(3) > .36), -1.2)
t.save('oldtar')
t = Tex('concrete'); t.t[:] = -.5; f = val(64); t.tone(f > .84, .4); t.tone(f < .16, -.5); t.tone(Y_ % 64 == 0, -1.); t.tone(X_ % 64 == 0, -1.); c = np.abs(fbm(2) - .5); t.tone((c < .012) & (fbm(3) > .4), -1.); [t.dab(rnd.uniform(0, N), rnd.uniform(0, N), 2.4, 1.4, 'leaf', rnd.choice((-.5, 0, .4)), rnd.uniform(0, 3)) for _ in range(9)]; t.kind(fbm(5) > .9, 'lichen'); t.save('walk')
sheet('concepts/thursday-textures.png', 5)

# Where everything goes, before the ground is laid, since every house has a stoop in it --------------------------------------------------------------------------------
U0, W0 = -95.4, 45.; GU, GW = U0 + np.arange(184) * STEP, W0 + np.arange(101) * STEP; uu, ww = np.meshgrid(GU, GW, indexing='ij'); ROAD, HALT, MID = -5.2, -6.2, -29.9
H = np.interp(uu, [-95.4, -94.2, -92.6, -57., -53., -50, -40, -36, -35, -33.4, -32.9, -26.9, -26.4, -25, -22, -13, -7, -3.9], [-6.1, -5.6, -5.2, -5.2, -5.1, -4.95, -4.9, -5.0, -5.06, -5.06, ROAD, ROAD, -5.06, -5.06, -5.1, -5.3, HALT, HALT])
H += .22 * (1 - ease(uu, -40, -36.5)) * (1 - ease(ww, 60, 63)) * ease(uu, -55, -51); H += .06 * np.sin(ww * .5 + uu * .3) * (1 - ease(uu, -54, -46)); LANE = (62.7, 66.3); k = ease(ww, 61.6, 62.7) * (1 - ease(ww, 66.3, 67.2)) * (uu < -34.9); H = H * (1 - k) + np.interp(uu, [-57.4, -52, -35], [-5.2, -5.1, -5.06]) * k * (uu > -57.4) + H * k * (uu <= -57.4)
BANK = ease(ww, 53.2, 55.6) * (1 - ease(ww, 59.4, 61.4)) * ease(uu, -21.4, -19.4) * (1 - ease(uu, -14.6, -11.8)); H += 2.35 * BANK; DEN = (-92., -70., 50.5, 93.7); H = np.where((uu >= DEN[0]) & (uu <= DEN[1]) & (ww >= DEN[2]) & (ww <= DEN[3]), -4.9, H); LOFT = (-70.4, -57.4, 79.5, 93.7); H = np.where((uu >= LOFT[0]) & (uu <= LOFT[1]) & (ww >= LOFT[2]) & (ww <= LOFT[3]), -4.9, H); H = np.where((uu > DEN[1]) & (uu <= DEN[1] + 1.5) & (np.abs(ww - 64.5) < 2.3), -4.9 - .3 * (uu - DEN[1]) / 1.5, H)   # Deacon Possum's stands there (make_deacon.py)
PLAZA = (ww > 84.6) & (uu > -38) & (uu < -21.8); H = np.where(PLAZA, np.maximum(H, -5.12), H)
class Frame:
    """A house as whoever stands before it sees it: r to the right, d into it, h up. It looks along +u, -u or -w."""
    def __init__(s, way, front, middle, z): s.way, s.f, s.m, s.z = way, front, middle, z
    def uw(s, r, d): return (s.f - d, s.m - r) if s.way == '+u' else (s.f + d, s.m + r) if s.way == '-u' else (s.m - r, s.f + d)
    def __call__(s, r, d, h): return (*s.uw(r, d), s.z + h)
    def size(s, r, d, h): return (d, r, h) if s.way != '-w' else (r, d, h)
    def turn(s): return {'+u': 90, '-u': -90, '-w': 180}[s.way]   # which way its writing looks
    def local(s, u, w): return (s.m - w, s.f - u) if s.way == '+u' else (w - s.m, u - s.f) if s.way == '-u' else (s.m - u, w - s.f)
STEPS = np.zeros_like(H, bool)
def stoop(F, r0, half, rise, out=1.2, run=1.3):
    """Steps and a landing, which are a part of the ground."""
    global H; r, d = F.local(uu, ww); m = (np.abs(r - r0) < half) & (d > -out - run) & (d < .3); STEPS[(np.abs(r - r0 + .0) < half + .3) & (d > -out - run - .5) & (d < .6)] = True; H = np.where(m, F.z + rise * np.clip((d + out + run) / run, 0, 1), H)
DUP = Frame('+u', -39.2, 80.2, -4.92); CAPE = Frame('+u', -38.8, 70.8, -4.95); RUST = Frame('+u', -39.4, 90.2, -4.92); CHURCH = Frame('+u', -40., 50.1, -4.72); BASE = Frame('-u', -22., 49.8, -5.12); CREAM = Frame('-u', -22.2, 71.4, -5.12); WINE = Frame('-u', -22., 81.4, -5.12); LIB = Frame('-w', 87.6, MID, -5.12); GAR = Frame('-u', -21.5, 57.5, -5.1)
for F, r0, half, rise in ((DUP, 0, 1.3, .72), (RUST, 0, 1.3, .6), (CREAM, 0, 1.3, .3), (WINE, 0, 1.4, .72), (CAPE, 2.2, .8, .45), (CHURCH, 0, 1.5, .5)): stoop(F, r0, half, rise)
H = np.round(H, 2); settle(U0, W0, H); data.update(road=ROAD, start=[MID, 57.], face=[0, 1])
def what(u, w):
    if DEN[0] < u < DEN[1] and DEN[2] < w < DEN[3]: return 'T_carpet' if w < 78.6 else 'T_cloud'   # the second is the Upper Room's (make_upper.py)
    if LOFT[0] < u < LOFT[1] and LOFT[2] < w < LOFT[3]: return 'T_loft'   # the Choir Loft's (make_loft.py)
    if u < -57.4: return 'T_oldtar' if -69.4 < u and 48 < w < 90 or u > -70.2 and abs(w - 64.5) < 2.4 else 'T_leafy'
    if STEPS[int((u - U0) / STEP), int((w - W0) / STEP)]: return 'T_block'
    if PLAZA[int((u - U0) / STEP), int((w - W0) / STEP)]: return 'T_brownstone' if w < 86 else 'T_walk'
    if -33. < u < -26.8: return 'T_oldtar'
    if -35. < u < -26.8 or -26.8 < u < -25.: return 'T_walk'
    if u < -34 and LANE[0] < w < LANE[1] or -25 < u < -9 and 61.6 < w < 65.6: return 'T_oldtar'
    if u > -7: return 'T_gravel'
    if u < -52 or u > -13.4 or w > 92 or (u < -36 and 62 < w < 69): return 'T_leafy'
    return 'T_lawn'
earth(what); s = Shape()
edge = [(u, W0) for u in np.arange(U0, GU[-1], 1.6)] + [(GU[-1], w) for w in np.arange(W0, GW[-1], 1.6)] + [(u, GW[-1]) for u in np.arange(GU[-1], U0, -1.6)] + [(U0, w) for w in np.arange(GW[-1], W0, -1.6)]
crag(edge, (-30.6, 70.), lambda u: u >= GU[-1] - .01); s = Shape()
for u in (-33.15, -26.65):   # kerbs of granite, some of them sunk
    w = 45.2
    while w < 84.4:
        l = min(rnd.uniform(1.5, 2.4), 84.6 - w); gap = 61.4 < w + l / 2 < 66. or (u > -30 and 47.6 < w + l / 2 < 49.6)
        bx(s, (.3, l - .04, .3 if not gap else .1), (u, w + l / 2, -5.17 + rnd.uniform(-.04, .02)), 'T_granite', .03, rnd.uniform(-1.2, 1.2)); w += l
for o in (-.13, .13):   # two lines down the middle, and where they have worn away
    w = 45.4
    while w < 84.: l = rnd.uniform(1.6, 4.2); bx(s, (.1, l, .02), (MID + o, w + l / 2, ROAD + .02), 'gold', 0); w += l + rnd.uniform(.05, .5)
bx(s, (.66, 1.9, .05), (-32.6, 60., ROAD + .01), 'dark', .01); [bx(s, (.6, .07, .06), (-32.6, 59.2 + k * .2, ROAD + .02), 'metal', .01) for k in range(9)]; bx(s, (.34, 2.2, .12), (-33.15, 60., -5.03), 'strap', .03); bx(s, (.1, 2., .28), (-33.05, 60., -5.2), 'black', 0)
for l, c in ((16.4, 53.2), (29.2, 80.4)): bx(s, (.3, l, 1.3), (GU[-1] + .02, c, HALT - .68), 'T_granite', .03)
finish(s, 'Laid')

# How a house is put together ------------------------------------------------------------------------------------------------------------------------------------------
lits = {}
def box(s, F, r, d, h, wr, wd, wh, mat, bevel=.02, tilt=None): bx(s, F.size(wr, wd, wh), F(r, d, h), mat, bevel, 0, tilt)
def flat(s, F, pts, mat, thick=.12, edge=None, into=None):
    """into: (r, d), which way it's made thick, if it stands up."""
    v = None if into is None else [a - b for a, b in zip(F(into[0], into[1], 0), F(0, 0, 0))]; slab(s, [F(*q) for q in pts], mat, thick, edge, v)
def window(s, F, r, h, wr, wh, lit=None, side=0, d=0., look=None, shutters=None):
    """A sash window, dark; and in another piece, which can be put out, the light in it, with somebody in it or not. side: 0 in front, -1 and 1 in the gable ends, 2 behind."""
    q = lambda a, o, b: (r + a, d - o, h + b) if side == 0 else (side * (r + o), d + a, h + b); z_ = (lambda x, y, z: (x, y, z)) if side == 0 else (lambda x, y, z: (y, x, z))
    b = lambda s_, a, o, c, x, y, z, m: box(s_, F, *q(a, o, c), *z_(x, y, z), m, .008); b(s, 0, .04, 0, wr + .22, .1, wh + .24, 'pale'); b(s, 0, .09, -wh / 2 - .13, wr + .34, .14, .07, 'pale'); b(s, 0, .075, 0, wr, .07, wh, 'dark'); b(s, 0, .12, 0, wr, .03, .05, 'pale'); b(s, 0, .115, 0, .04, .03, wh, 'pale')
    if shutters: [b(s, x * (wr / 2 + .27), .05, 0, .3, .06, wh + .1, shutters) for x in (-1, 1)]
    if lit is None: return
    l = lits.setdefault(lit, Shape()); b(l, 0, .1, 0, wr - .02, .035, wh - .02, 'lamp')
    if look == 'curtain': [b(l, x * wr * .34, .125, 0, wr * .26, .02, wh - .04, 'sand') for x in (-1, 1)]
    elif look: a = {'left': -.12, 'right': .14}.get(look, 0.) * wr; b(l, a, .13, -wh * .26, wr * .5, .02, wh * .44, 'black'); b(l, a, .13, wh * .06, wr * .22, .02, wh * .22, 'black'); b(l, a, .13, wh * .17, wr * .42, .02, .05, 'black'); b(l, a, .13, wh * .24, wr * .25, .02, wh * .13, 'black')   # in a hat
def shell(name, F, wide, deep, eave, ridge, wall, roof, over=.32, base='T_block', hip=0., trim='pale', back=None):
    """Four walls and a roof with its ridge along the front."""
    s = Shape(); m = deep / 2; box(s, F, 0, .07, eave / 2 - .1, wide, .14, eave + .2, wall, 0); box(s, F, 0, deep - .07, eave / 2 - .1, wide, .14, eave + .2, wall, 0)
    for o in (-1, 1): x = o * (wide / 2 - .06); flat(s, F, [(x, 0, -.2), (x, 0, eave), (x, m, ridge - .1 if not hip else eave), (x, deep, eave), (x, deep, -.2)], wall, .12)
    box(s, F, 0, m, -.35, wide + .1, deep + .1, 1., base, .02); [box(s, F, o * (wide / 2 - .02), d_, eave / 2, .18, .18, eave, trim, .01) for o in (-1, 1) for d_ in (.04, deep - .04)]
    k = (ridge - eave) / m; e = eave - over * k; w = wide / 2 + .22; flat(s, F, [(-w, -over, e), (w, -over, e), (w - hip, m, ridge), (-w + hip, m, ridge)], roof, .14, trim); flat(s, F, [(-w, deep + over, e), (w, deep + over, e), (w - hip, m, ridge), (-w + hip, m, ridge)], roof, .14, trim)
    if hip: [flat(s, F, [(o * w, -over, e), (o * w, deep + over, e), (o * (w - hip), m, ridge)], roof, .14, trim) for o in (-1, 1)]
    box(s, F, 0, -over + .02, e - .06, wide + .4, .1, .1, trim, .02)
    a, b = F.uw(-wide / 2, 0), F.uw(wide / 2, deep); solid(min(a[0], b[0]), max(a[0], b[0]), min(a[1], b[1]), max(a[1], b[1]), F.z - 1, F.z + eave - .1, roof=name)
    u0, u1 = sorted((F.uw(0, -over)[0], F.uw(0, deep + over)[0])); mw = F.m; prof = [[u0, F.z + e], [(u0 + u1) / 2, F.z + ridge], [u1, F.z + e]]; lo = [[u0, mw - w], [(u0 + u1) / 2, mw - w + hip], [u1, mw - w]]; hi = [[a_, 2 * mw - b_] for a_, b_ in lo]
    deck(name, 'tab', ax='u', tab=[[round(q, 3) for q in p] for p in prof], lo=[[round(q, 3) for q in p] for p in lo], hi=[[round(q, 3) for q in p] for p in hi], base=round(F.z + e - .16, 3)); link('T', name, 'leap'); return s
def chimney(s, F, r, d, top, a=.6, mat='T_brick'): box(s, F, r, d, top - 1.1, a, a * .9, 2.4, mat, .02); box(s, F, r, d, top + .1, a + .14, a * .9 + .14, .12, mat, .02); box(s, F, r, d, top + .22, a * .5, a * .45, .16, 'dark', .02)
def dormer(s, F, r, eave, slope, roof, lit=None, look=None, wide=1.7, wall='T_clap'):
    """One that breaks through the eaves, with a lid of its own."""
    box(s, F, r, .75, eave + .15, wide, 1.6, 2.3, wall, 0); window(s, F, r, eave + .25, .8, 1.35, lit, 0, -.05, look); box(s, F, r, -.02, eave + 1.32, wide + .3, .1, .12, 'pale', .02); d1 = 2.6; flat(s, F, [(r - wide / 2 - .16, -.28, eave + 1.3), (r + wide / 2 + .16, -.28, eave + 1.3), (r + wide / 2 + .16, d1, eave + 1.3 + .42), (r - wide / 2 - .16, d1, eave + 1.3 + .42)], roof, .1, 'pale')
doors_ = [0]
def twins(s, d, F, rise, colour, k, panel='wood', one=False):
    """Two front doors, side by side and alike. Each can be knocked at, and has a line of light under it that shows when it's the one."""
    for o in ((-1, 1) if not one else (0,)):
        r = F_[0] + o * .6; box(s, F, r, -.02, rise + 1.08, 1.0, .12, 2.24, 'pale', .02); box(s, F, r, -.06, rise + 1.04, .84, .08, 2.06, colour, .02); box(s, F, r, -.11, rise + 1.45, .56, .03, .86, 'booth' if panel == 'glass' else 'dark', .01); [box(s, F, r + q * .15, -.11, rise + .5, .22, .03, .6, 'dark' if panel == 'glass' else colour, .02) for q in (-1, 1)]; s.ball(.05, P(*F(r + .32, -.13, rise + 1.0)), 'brass', seg=8); box(d, F, r + .62 * (o or 1), -.06, rise + 1.5, .16, .1, .26, 'black', .02); g = Shape(); box(g, F, r, -.13, rise + .07, .84, .06, .07, 'lamp', 0); box(g, F, r, -.36, rise + .05, .8, .42, .02, 'lamp', 0); box(g, F, r, -.68, rise + .05, .5, .2, .02, 'lamp', 0); i = doors_[0]; finish(g, 'Sill_%d' % i); doors_[0] += 1; u, w = F.uw(r, -.6); data['knocks'].append(dict(at=[round(u, 3), round(w, 3)], y=round(F.z + rise, 3), house=k))
F_ = [0.]
def steps(s, F, r0, half, rise, tread, riser, rails='pale', out=1.2, run=1.3):
    n = max(2, round(rise / .17)); box(s, F, r0, -out / 2, rise / 2 - .06, half * 2, out, rise + .06, riser, .02); box(s, F, r0, -out / 2, rise - .01, half * 2 + .08, out + .06, .07, tread, .02)
    for i in range(n - 1): h = rise * (i + 1) / n; d_ = -out - run + run * (i + .6) / n; box(s, F, r0, d_ / 2 - out / 2, h / 2 - .06, half * 2, -d_ - out + .001 + run / n * .4, h + .06, riser, 0); box(s, F, r0, d_, h - .01, half * 2 + .06, run / n + .06, .06, tread, .015)
    if rails:
        for o in (-1, 1): x = r0 + o * (half - .02); a, b = F(x, -out - run + .1, .85), F(x, -out, rise + .85); rod(s, a, b, .05, rails); rod(s, b, F(x, -.1, rise + .85), .05, rails); rod(s, a, F(x, -out - run + .1, 0), .06, rails); rod(s, b, F(x, -out, rise), .06, rails)
def hood(s, F, r0, half, rise, roof, posts='pale', out=1.35, high=2.45):
    flat(s, F, [(r0 - half, -out, rise + high), (r0 + half, -out, rise + high), (r0 + half, .1, rise + high + .62), (r0 - half, .1, rise + high + .62)], roof, .12, 'pale'); [box(s, F, r0 + o * (half - .14), -out + .12, rise + high / 2, .11, .11, high, posts, .02) for o in (-1, 1)]
def lit_at(k, F, r=10.5): u, w = F.uw(0, 1.5); data['lits'].append(dict(k=k, u=round(u, 2), w=round(w, 2), r=r))

# The houses on the far side of the street ------------------------------------------------------------------------------------------------------------------------------------
F = DUP; s = shell('t_dup', F, 8.4, 8.4, 4.2, 7.0, 'T_cement', 'T_shingle'); d = Shape(); steps(s, F, 0, 1.3, .72, 'coral', 'pale'); twins(s, d, F, .72, 'habit', 0); hood(s, F, 0, 1.55, .72, 'T_shingle'); [chimney(s, F, r, 4.1, 7.5) for r in (-2.3, 2.3)]
for r in (-2.4, 2.4): dormer(s, F, r, 4.2, .66, 'T_shingle', 0, 'left' if r < 0 else 'curtain', wall='T_cement'); window(s, F, r, 1.95, 1., 1.55, 0, look='curtain' if r < 0 else None)
[window(s, F, 4.2, h, .8, 1.3, 0 if h > 3 else None, o, 0. + dd) for o in (-1, 1) for h, dd in ((1.9, 2.4), (1.9, 5.8), (4.6, 4.2))]; rod(s, F(-4.1, -.06, 4.), F(-4.1, -.06, .1), .05, 'pale'); rod(s, F(1.35, -.06, 4.), F(1.35, -.06, 3.3), .05, 'pale'); finish(s, 'House0'); finish(d, 'FineHouse0'); lit_at(0, F)
F = RUST; s = shell('t_rust', F, 6.6, 8., 4.7, 7.1, 'T_clap', 'T_shingle'); d = Shape(); steps(s, F, 0, 1.3, .6, 'concrete', 'T_block', 'iron'); twins(s, d, F, .6, 'pale', 1); hood(s, F, 0, 1.5, .6, 'T_shingle'); chimney(s, F, 1.2, 4., 7.6)
[window(s, F, r, h, .85, 1.4, 1 if (r, h) != (2.2, 1.9) else None, look=lk, shutters='coral') for r, h, lk in ((-2.3, 1.9, 'curtain'), (2.3, 1.9, None), (-2.3, 3.9, None), (0, 3.9, 'x'), (2.3, 3.9, 'curtain'))]; [window(s, F, 3.3, 3.9, .8, 1.3, None, o, 4.) for o in (-1, 1)]; finish(s, 'House1'); finish(d, 'FineHouse1'); lit_at(1, F)
# The cottage. Its tree has very nearly finished with it
F = CAPE; s = shell('t_cape', F, 7.6, 7., 2.6, 5.5, 'T_clap', 'T_shingle'); d = Shape(); F_[0] = 2.2; steps(s, F, 2.2, .8, .45, 'concrete', 'T_block', None); twins(s, d, F, .45, 'pale', 2, 'glass', True); F_[0] = 0.; window(s, F, -1.6, 1.5, 1.1, 1.2, 2, look='right'); window(s, F, .5, 1.5, .8, 1.2, 2, look='curtain'); k_ = (5.5 - 2.6) / 3.5
for r in (-1.9, -.5): flat(s, F, [(r - .42, 1.0, 2.6 + 1.0 * k_ + .05), (r + .42, 1.0, 2.6 + 1.0 * k_ + .05), (r + .42, 2.1, 2.6 + 2.1 * k_ + .05), (r - .42, 2.1, 2.6 + 2.1 * k_ + .05)], 'booth', .05, 'pale')
[window(s, F, 3.8, 3.5, .7, 1.2, 2 if o > 0 else None, o, 3.5, look='left') for o in (-1, 1)]; [window(s, F, 3.8, 1.4, .8, 1.2, None, 1, dd) for dd in (1.6, 5.2)]; bx(d, (.3, .4, .5), F(3.95, 4.4, .5), 'grey', .04); finish(s, 'House2'); lit_at(2, F, 9.)
base = Vector(F(.4, -2.3, -.1)); tips = []; q_ = random.Random(39)
def limb_(a, way, l, r, n):
    b = a + way * l; rod(d, a, b, r, 'beam')
    if n == 0: tips.append(b); return
    for _ in range(3 if n > 1 else 2): t = Vector((q_.uniform(-1, 1), q_.uniform(-1, 1), q_.uniform(-.5, .6))); limb_(b, (way + t * .85).normalized(), l * q_.uniform(.68, .85), r * .66, n - 1)
[limb_(base + Vector((q_.uniform(-.2, .2), q_.uniform(-.2, .2), 0)), Vector((q_.uniform(-.5, .5), q_.uniform(-.7, .7), 1)).normalized(), 1.15, .1, 3) for _ in range(3)]; round_(base.x, base.y, .35, base.z, base.z + 2, see=1)
for t in tips: [leaf(d, V(*(t + Vector((q_.gauss(0, .42), q_.gauss(0, .48), q_.gauss(-.05, .34))))), Vector((q_.uniform(-1, 1), q_.uniform(-1, 1), .7)), q_.uniform(.2, .34), q_.choice(('leaf', 'T_ivy', 'T_ivy', 'leaf', 'habit'))) for _ in range(9)]
[spruce(d, *F.uw(r, dd), h, .5) for r, dd, h in ((-3.3, -.9, 2.3), (-4.4, -.6, 2.7), (4.4, -.7, 2.2))]; finish(d, 'FineHouse2')
# The church. Nobody has rung the bell since 1961, so it has got used to doing it itself
F = CHURCH; z = F.z; s = Shape(); d = Shape(); hw = 3.6; e_, t_ = 4.4, 8.1
flat(s, F, [(-hw, 0, -.4), (-hw, 0, e_), (0, 0, t_), (hw, 0, e_), (hw, 0, -.4)], 'T_seam', .4, None, (0, 1)); flat(s, F, [(-hw, 10., -.4), (-hw, 10., e_), (0, 10., t_), (hw, 10., e_), (hw, 10., -.4)], 'T_seam', .4, None, (0, -1)); [box(s, F, o * (hw - .2), 5., 1.9, .4, 10., 5., 'T_seam', 0) for o in (-1, 1)]
for o in (-1, 1): flat(s, F, [(o * (hw + .1), -.12, e_ - .12), (0, -.12, t_ + .02), (0, 10.1, t_ + .02), (o * (hw + .1), 10.1, e_ - .12)], 'T_shingle', .16); rod(s, F(o * (hw + .12), -.1, e_ + .02), F(0, -.1, t_ + .2), .12, 'T_concrete'); box(s, F, o * hw, -.1, 1.7, .62, .7, 4.2, 'T_seam', .03); box(s, F, o * hw, -.14, 3.9, .7, .8, .24, 'T_concrete', .03)
def pointed(s, F, r, h0, half, spring, top, mat, d0=-.05, thick=.12, frame=None):
    """An opening with a point to it."""
    n = 7; arc = [(half * (1 - (i / n) ** 1.7), spring + (top - spring) * math.sin(math.pi / 2 * i / n) ** .85) for i in range(n + 1)]; pts = [(-half, h0), (half, h0)] + [(a, b) for a, b in arc] + [(-a, b) for a, b in arc[:-1][::-1]]
    if frame: k = 1 + .3 / half; [rod(s, F(r + a[0] * k, d0 - .1, a[1] + (.12 if a[1] > spring else 0)), F(r + b[0] * k, d0 - .1, b[1] + (.12 if b[1] > spring else 0)), .13, frame) for a, b in zip(pts[1:], pts[2:] + pts[:1]) if not (a[1] == h0 and b[1] == h0)]
    q = [V(*F(r + a, d0, b)) for a, b in pts]; b = bmesh.new(); f = b.faces.new([b.verts.new(v) for v in q]); s._take(b, mat, (0, 0, 0), None, 0, 1)
pointed(s, F, 0, .5, 1.05, 2.0, 3.3, 'black', -.02, frame='T_concrete'); g = Shape()   # its door swings by itself, the whole of it
pointed(g, F, 0, .52, 1., 2.0, 3.2, 'habit', -.12); [box(g, F, 0, -.16, h, 1.7, .04, .09, 'black', .01) for h in (1.0, 2.1)]; [box(g, F, x, -.15, 1.6, .03, .02, 2.1, 'beam', 0) for x in (-.6, -.3, 0, .3, .6)]; g.ball(.07, P(*F(.7, -.2, 1.5)), 'brass', seg=8); finish(g, 'Swing_church', None, None, P(*F(-1., -.12, .5))); steps(s, F, 0, 1.5, .5, 'T_concrete', 'T_seam', None)
box(s, F, 0, -.02, 5.0, 2.9, .1, 2.2, 'T_concrete', .02); box(s, F, 0, -.05, 4.9, 2.4, .1, 1.7, 'dark', 0); [box(s, F, x, -.12, 4.9, .09, .06, 1.7, 'T_concrete', 0) for x in (-.72, 0, .72)]; box(s, F, 0, -.12, 5.1, 2.4, .06, .09, 'T_concrete', 0); g = lits.setdefault(3, Shape()); box(g, F, 0, -.09, 4.9, 2.36, .03, 1.66, 'odd', 0)
[window(s, F, r, 4.6, .4, 1.1) for r in (-2.4, 2.4)]; box(s, F, 0, -.1, 3.75, 1., .1, .42, 'T_concrete', .03); s.ball(.14, P(*F(0, -.15, 3.76)), 'T_brownstone', seg=8)
N0, N1 = -13.6, -hw + .1   # the nave, to the left of it, with its long roof
nd = 1.6; ne, nr, dp = 3.3, 6.6, 8.2; box(s, F, (N0 + N1) / 2, nd + .2, 1.45, N1 - N0, .4, 4., 'T_seam', 0); box(s, F, (N0 + N1) / 2, nd + dp - .2, 1.45, N1 - N0, .4, 4., 'T_seam', 0); flat(s, F, [(N0 + .2, nd, -.4), (N0 + .2, nd, ne), (N0 + .2, nd + dp / 2, nr), (N0 + .2, nd + dp, ne), (N0 + .2, nd + dp, -.4)], 'T_seam', .4)
[flat(s, F, [(N0 - .2, a, ne - .2), (N1, a, ne - .2), (N1, nd + dp / 2, nr), (N0 - .2, nd + dp / 2, nr)], 'T_shingle', .16) for a in (nd - .3, nd + dp + .3)]
for i in range(3): r = N0 + 1.9 + i * 3.05; pointed(s, F, r, .75, .78, 1.7, 2.75, 'dark', nd - .03, frame='T_concrete'); [box(s, F, r + x, nd - .07, 1.6, .06, .05, 1.8, 'T_concrete', 0) for x in (-.26, .26)]; pointed(lits[3], F, r, .78, .74, 1.7, 2.68, 'odd' if i % 2 else 'lamp', nd - .05); box(s, F, r + 1.52, nd - .12, 1.2, .5, .6, 3.2, 'T_seam', .03)
TW = (-4.9, 7.4); th = 15.2; box(s, F, *TW, th / 2 - .4, 3.6, 3.6, th, 'T_seam', .03)   # the tower
for o in (-1, 1):
    for o2 in (-1, 1): x, y = TW[0] + o * 1.75, TW[1] + o2 * 1.75; box(s, F, x, y, th / 2 - 1.2, .72, .72, th - 1.4, 'T_seam', .03); box(s, F, x, y, th + .1, .62, .62, 1.7, 'T_concrete', .04); s.cyl(.42, 1.3, P(*F(x, y, th + 1.5)), 'T_concrete', r2=.02, seg=6, bevel=0); g_ = F(x + o * .5, y + o2 * .5, th - 1.); s.box((.26, .7, .24), P(*g_), 'T_concrete', .04, (24, 0, A0 + math.degrees(math.atan2(-o2, o)) + 45)); s.ball(.17, P(*F(x + o * .78, y + o2 * .78, th - 1.12)), 'T_concrete', seg=7)
[box(s, F, TW[0], TW[1], h, 3.9, 3.9, .22, 'T_concrete', .03) for h in (th - .5, th - 5.4)]
for side, (rx, dy) in {'f': (0, -1), 'b': (0, 1), 'l': (-1, 0), 'r': (1, 0)}.items():   # louvres where the bell is, and a clock that has made up its mind
    for x in (-.62, .62): c = (TW[0] + rx * 1.82 + (x if dy else 0), TW[1] + dy * 1.82 + (x if rx else 0)); box(s, F, *c, th - 2.7, .7 if dy else .06, .06 if dy else .7, 3.4, 'black', 0); [box(s, F, c[0] + rx * .03, c[1] + dy * .03, th - 4.2 + k * .42, .7 if dy else .08, .08 if dy else .7, .1, 'T_concrete', 0) for k in range(8)]
    c = (TW[0] + rx * 1.84, TW[1] + dy * 1.84); rot = (90, 0, A0 + F.turn() + 0) if dy else (0, 90, A0 + F.turn() - 90)
    if side in 'fl':
        a_ = P(*F(*c, th - 7.)); ax = (R0.to_3x3() @ Vector((dy * -1 * (-1 if F.way == '+u' else 1), 0, 0))) if dy else None; s.cyl(.82, .1, a_, 'pale', rot=(0, 90, A0) if dy else (90, 0, A0), seg=20, bevel=0); s.ring(.84, .08, a_, 'T_brownstone', (0, 90, A0) if dy else (90, 0, A0), 20, 5)
        for ang, ln, wd in ((350, .5, .09), (240, .72, .06)):   # twenty to twelve, as ever
            v = math.radians(ang); e = (.5 * ln * math.sin(v), .5 * ln * math.cos(v)); p0 = F(c[0] + rx * .1, c[1] + dy * .1, th - 7.); p1 = F(c[0] + rx * .1 + (2 * e[0] if dy else 0), c[1] + dy * .1 - (2 * e[0] * rx if rx else 0), th - 7. + 2 * e[1]); rod(s, p0, p1, wd * .6, 'black')
finish(s, 'Church'); a, b = F.uw(-hw, 0), F.uw(hw, 10.); solid(min(a[0], b[0]), max(a[0], b[0]), min(a[1], b[1]), max(a[1], b[1]), z - 1, z + e_ - .1, roof='t_gable'); u0, u1 = sorted((a[0], b[0])); deck('t_gable', 'tab', ax='w', tab=[[F.m - hw - .1, z + e_ - .12], [F.m, z + t_ + .02], [F.m + hw + .1, z + e_ - .12]], lo=[[0, u0 - .1]], hi=[[0, u1 + .1]], base=z + e_ - .4)
a, b = F.uw(N0, nd), F.uw(N1, nd + dp); solid(min(a[0], b[0]), max(a[0], b[0]), min(a[1], b[1]), max(a[1], b[1]), z - 1, z + ne - .1, roof='t_nave'); u0, u1 = sorted((F.uw(0, nd - .3)[0], F.uw(0, nd + dp + .3)[0])); w0, w1 = sorted((F.uw(N0 - .2, 0)[1], F.uw(N1, 0)[1])); deck('t_nave', 'tab', ax='u', tab=[[round(u0, 3), z + ne - .18], [round((u0 + u1) / 2, 3), z + nr + .02], [round(u1, 3), z + ne - .18]], lo=[[0, w0]], hi=[[0, w1]], base=z + ne - .4)
a = F.uw(*TW); solid(a[0] - 2.1, a[0] + 2.1, a[1] - 2.1, a[1] + 2.1, z - 1, z + th + 1.); link('T', 't_nave', 'leap'); link('t_nave', 't_gable', 'leap'); lit_at(3, Frame('+u', -40., 54., 0), 13.); data['bell'] = [round(a[0], 2), round(a[1], 2), z + th - 2.7]
[leaf(d, V(*F(q_.uniform(1.6, 3.7), -.42 - q_.random() * .12, max(.1, 4.6 - abs(q_.gauss(0, 1.9))))), R0 @ Vector((1, q_.uniform(-.6, .6), q_.uniform(-.2, .7))), q_.uniform(.16, .27), q_.choice(('T_ivy', 'T_ivy', 'T_ivy', 'leaf'))) for _ in range(330)]; [bush(d, *F.uw(r, -1.1), .8, 'T_ivy', 1.1) for r in (2.9, -2.7)]; spruce(d, *F.uw(-4.7, -.4), 3.6, 1.1)
# What the children had, who are grown up now or are supposed to be: a slide, and two swings
gz = lambda r, d_: G(*F.uw(r, d_)); PL = (-8.4, -1.2); q0 = gz(*PL); B = lambda s_, r, dd, h, a, b_, c, m, t=None: bx(s_, F.size(a, b_, c), (*F.uw(r, dd), q0 + h), m, .02, 0, t)
[rod(d, (*F.uw(-10.6 + x, PL[1] + y), q0), (*F.uw(-10.6 + x, PL[1]), q0 + 2.5), .05, 'coral') for x in (0, 3.4) for y in (-.8, .8)]; rod(d, (*F.uw(-10.7, PL[1]), q0 + 2.5), (*F.uw(-7.1, PL[1]), q0 + 2.5), .06, 'coral')
for i, x in enumerate((-9.7, -8.2)):
    g = Shape(); [rod(g, (*F.uw(x + o, PL[1]), q0 + 2.46), (*F.uw(x + o, PL[1]), q0 + .62), .018, 'steel') for o in (-.24, .24)]; B(g, x, PL[1], .6, .56, .24, .06, 'strap'); finish(g, 'Seat_%d' % i, None, None, P(*F.uw(x, PL[1]), q0 + 2.46)); data['seats'].append([round(v, 3) for v in (*F.uw(x, PL[1]), q0 + .6)])
B(d, -5.9, PL[1] - .2, .7, .9, .9, 1.4, 'teal'); flat(d, Frame(F.way, F.f, F.m, q0), [(-6.3, PL[1] - .6, 1.42), (-5.5, PL[1] - .6, 1.42), (-5.5, PL[1] - 2.5, .16), (-6.3, PL[1] - 2.5, .16)], 'gold', .06, 'teal'); [rod(d, (*F.uw(r, PL[1] - .6), q0 + 1.5), (*F.uw(r, PL[1] + .2), q0 + 2.5), .04, 'teal') for r in (-6.3, -5.5)]; flat(d, Frame(F.way, F.f, F.m, q0), [(-6.5, PL[1] - .8, 2.3), (-5.3, PL[1] - .8, 2.3), (-5.3, PL[1] + .4, 2.6), (-6.5, PL[1] + .4, 2.6)], 'gold', .06); a = F.uw(-5.9, PL[1] - .4); solid(a[0] - .7, a[0] + .7, a[1] - .6, a[1] + .6, q0 - .3, q0 + 1.4, see=1)
for w in np.arange(54.2, 62., 1.1): rod(d, (-36., w, G(-36., w)), (-36., w, G(-36., w) + 1.1), .035, 'metal')
rod(d, (-36., 54.2, G(-36., 54.2) + 1.1), (-36., 61.9, G(-36., 61.9) + 1.1), .035, 'metal'); solid(-36.06, -35.94, 54.2, 61.9, -5.3, -3.9, see=1); finish(d, 'FineChurch')

# The near side: they have their backs to the line -----------------------------------------------------------------------------------------------------------------------------------
F = BASE; s = shell('t_base', F, 6.4, 8., 5.1, 6.9, 'T_clap', 'T_umber', .45, 'T_granite', 2.2); d = Shape(); box(s, F, 0, 4., .35, 6.5, 8.1, 1.3, 'T_granite', .03); [window(s, F, r, h, .85, 1.35, 4 if h > 3 else None, look=lk) for r, h, lk in ((-1.9, 2.1, None), (-.2, 2.1, None), (.75, 2.1, None), (1.9, 4.1, 'x'), (-1.6, 4.1, 'curtain'))]; [window(s, F, 3.2, h, .8, 1.3, 4 if h > 3 else None, 1, dd) for h in (2.1, 4.1) for dd in (2.2, 5.6)]; [window(s, F, r, .45, .8, .5) for r in (-1.8, 1.6)]; chimney(s, F, -.6, 4., 7.5); finish(s, 'House4'); lit_at(4, F)
c = F(3.7, 2.4, 0); g0 = G(c[0], c[1]); flat(d, Frame(F.way, F.f, F.m, g0), [(3.2, 1.5, 1.25), (3.2, 3.3, 1.25), (4.6, 3.3, .12), (4.6, 1.5, .12)], 'black', .1); [flat(d, Frame(F.way, F.f, F.m, g0), [(3.18, a, -.2), (3.18, a, 1.25), (4.6, a, .1), (4.6, a, -.2)], 'T_granite', .1) for a in (1.5, 3.3)]   # the way down to the cellar, which doesn't stay shut
for n, (a, b) in enumerate(((1.52, 2.39), (2.41, 3.28))): g = Shape(); flat(g, Frame(F.way, F.f, F.m, g0), [(3.18, a, 1.32), (3.18, b, 1.32), (4.66, b, .18), (4.66, a, .18)], 'metal', .06); box(g, Frame(F.way, F.f, F.m, g0), 3.95, (a + b) / 2, .82, .3, .05, .05, 'steel', .01); finish(g, 'Swing_cellar%d' % n, None, None, P(*F(3.2, a if n == 0 else b, 1.3 + g0 - F.z)))
finish(d, 'FineHouse4'); solid(*sorted((F.uw(0, 1.5)[0], F.uw(0, 3.3)[0])), F.uw(3.2, 0)[1], F.uw(4.5, 0)[1], g0 - .5, g0 + .9, see=1, nav=0)
F = CREAM; s = shell('t_cream', F, 8.2, 8., 3.9, 6.9, 'T_cream', 'T_umber'); d = Shape(); steps(s, F, 0, 1.3, .3, 'concrete', 'T_block', None); twins(s, d, F, .3, 'habit', 5); hood(s, F, 0, 1.55, .3, 'T_umber', 'beam'); chimney(s, F, 1.9, 4., 7.5)
for r in (-2.4, 2.4): dormer(s, F, r, 3.9, .75, 'T_umber', 5, 'curtain' if r < 0 else 'right', wall='T_cream'); window(s, F, r, 1.75, .95, 1.5, 5 if r > 0 else None, look='curtain', shutters='coral')
[window(s, F, 4.1, h, .8, 1.3, 5 if h > 3 else None, o, dd) for o in (-1, 1) for h, dd in ((1.7, 2.2), (1.7, 5.6), (4.4, 4.))]; [box(d, F, r, -1.5, .35, 2.5, .8, 1.0, 'T_ivy', .12) for r in (-2.9, 2.9)]; finish(s, 'House5'); finish(d, 'FineHouse5'); lit_at(5, F)
F = WINE; s = shell('t_wine', F, 8., 7.4, 4.9, 6.9, 'T_clap', 'T_umber'); d = Shape(); steps(s, F, 0, 1.4, .72, 'T_brownstone', 'T_brick', 'iron'); twins(s, d, F, .72, 'red', 6)
flat(s, F, [(-1.75, -1.5, 3.2), (1.75, -1.5, 3.2), (.9, .1, 3.85), (-.9, .1, 3.85)], 'T_umber', .12, 'pale'); [flat(s, F, [(o * 1.75, -1.5, 3.2), (o * 1.75, .1, 3.2), (o * .9, .1, 3.85)], 'T_umber', .12, 'pale') for o in (-1, 1)]
for o in (-1, 1): [rod(s, F(o * 1.6 + x, -1.35, .72), F(o * 1.6 + x, -1.35, 3.15), .03, 'iron') for x in (-.16, .16)]; [rod(s, F(o * 1.6 - .16 * (-1) ** k, -1.35, .9 + k * .28), F(o * 1.6 + .16 * (-1) ** k, -1.35, 1.18 + k * .28), .022, 'iron') for k in range(8)]
[window(s, F, r, h, .85, 1.4, 6 if h > 3 or r < 0 else None, look=lk) for r, h, lk in ((-2.8, 1.9, 'left'), (2.8, 1.9, None), (-2.8, 4., 'curtain'), (-1., 4., None), (1., 4., 'x'), (2.8, 4., 'curtain'))]; [bush(d, *F.uw(r, -1.0), .9, 'T_ivy', .9) for r in (-2.7, 2.6, 3.3)]; finish(s, 'House6'); finish(d, 'FineHouse6'); lit_at(6, F)
# The garage, dug into a bank, with moss on it. The door stops a little way from the ground
F = GAR; s = Shape(); d = Shape(); box(s, F, 0, .9, 1.05, 4.2, 1.8, 2.9, 'T_mossy', .04); box(s, F, 0, -.04, 1.05, 3., .1, 2.1, 'black', 0); box(s, F, 0, -.02, 2.4, 4.5, .5, .4, 'T_mossy', .05); [box(s, F, o * 1.85, -.1, 1.05, .8, .4, 2.7, 'T_mossy', .05) for o in (-1, 1)]; [box(s, F, 0, -.12, .74 + k * .27, 2.9, .06, .25, 'sand', .015) for k in range(5)]
[box(s, F, q_.uniform(-2.1, 2.1), q_.uniform(-.15, 1.5), 2.62, q_.uniform(.3, .8), q_.uniform(.2, .5), .06, 'lichen', .02) for _ in range(14)]; finish(s, 'Garage'); solid(-21.5, -19.6, 55.3, 59.7, -6, -2.6, nav=1); g = Shape(); [g.ball(.075, P(*F(.5 + o * .16, -.12, .34)), 'glow', (.5, 1, .8), yaw(), 8) for o in (-1, 1)]; finish(g, 'GarageEyes', None, None, P(*F(.5, -.12, .34)))
data['mouths'] = [dict(at=[round(v, 3) for v in GAR.uw(0, -.2)], out=[-1, 0], what='garage'), dict(at=[round(v, 3) for v in BASE.uw(4.7, 2.4)], out=[-1, 0], what='cellar'), dict(at=[round(v, 3) for v in CHURCH.uw(0, -.4)], out=[1, 0], what='church'), dict(at=[-32.7, 60.], out=[1, 0], what='drain'), dict(at=[MID, 85.2], out=[0, -1], what='library')]

# The library --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# It lies across the end of the street, all of it roof, with a gable for a nose. The two windows in the roof were always a little like eyes
F = LIB; z = F.z; s = Shape(); d = Shape(); L, eb, rb, dp = 8.6, 4.3, 7.9, 7.0; box(s, F, 0, 1.2, eb / 2 - .3, 2 * L, .4, eb + .6, 'T_granite', 0); [box(s, F, o * (L - .2), 4.2, eb / 2 - .3, .4, 6., eb + .6, 'T_granite', 0) for o in (-1, 1)]; [flat(s, F, [(o * (L - .1), 1.1, eb - .1), (o * (L - .1), 1.1 + dp / 2, rb - .1), (o * (L - .1), 1.1 + dp, eb - .1)], 'T_granite', .3) for o in (-1, 1)]
[box(s, F, 0, 1.02, h, 2 * L + .1, .14, .26, 'T_brownstone', .03) for h in (.5, 2.5, eb - .1)]; k_ = (rb - eb) / (dp / 2); flat(s, F, [(-L - .3, .7, eb - .35), (L + .3, .7, eb - .35), (L + .3, 1.1 + dp / 2, rb), (-L - .3, 1.1 + dp / 2, rb)], 'T_tile', .2, 'T_brownstone'); flat(s, F, [(-L - .3, 1.5 + dp, eb - .35), (L + .3, 1.5 + dp, eb - .35), (L + .3, 1.1 + dp / 2, rb), (-L - .3, 1.1 + dp / 2, rb)], 'T_tile', .2, 'T_brownstone'); rod(s, F(-L - .3, 1.1 + dp / 2, rb + .05), F(L + .3, 1.1 + dp / 2, rb + .05), .14, 'T_brownstone')
for o in (-1, 1): [box(s, F, o * (4.35 + i * .82), 1.0, 3.35, .56, .1, 1.2, 'dark', .01) for i in range(5)]; [box(s, F, o * (4.35 + (i - .5) * .82), .97, 3.35, .2, .2, 1.35, 'T_brownstone', .03) for i in range(6)]; g = lits.setdefault(7, Shape()); [box(g, F, o * (4.35 + i * .82), .95, 3.35, .5, .03, 1.1, 'lamp', 0) for i in range(5)]
gw, ge, gt = 3.3, 5.6, 8.9; flat(s, F, [(-gw, 0, -.4), (-gw, 0, ge), (0, 0, gt), (gw, 0, ge), (gw, 0, -.4)], 'T_granite', .5, None, (0, 1)); [box(s, F, o * (gw - .2), 2.2, 2.4, .4, 4.4, 6.2, 'T_granite', 0) for o in (-1, 1)]; [flat(s, F, [(o * (gw + .2), -.25, ge - .2), (0, -.25, gt + .1), (0, 4.8, gt + .1), (o * (gw + .2), 4.8, ge - .2)], 'T_tile', .2, 'T_brownstone') for o in (-1, 1)]
[rod(s, F(o * (gw + .2), -.3, ge - .1), F(0, -.3, gt + .2), .16, 'T_brownstone') for o in (-1, 1)]; s.ball(.22, P(*F(0, -.28, gt + .5)), 'T_brownstone', seg=8); box(s, F, 0, -.04, 5.5, 2 * gw, .14, .22, 'T_brownstone', .03); box(s, F, 0, -.04, 2.0, 2 * gw, .14, .24, 'T_brownstone', .03)
for x in (-1.55, 0, 1.55):   # three round arches, and the dark behind them
    pts = [(.6, 2.3)] + [(.6 * math.cos(a), 4.0 + .62 * math.sin(a)) for a in np.linspace(0, math.pi, 11)] + [(-.6, 2.3)]; b = bmesh.new(); f = b.faces.new([b.verts.new(V(*F(x + a, -.03, h))) for a, h in pts]); s._take(b, 'black', (0, 0, 0), None, 0, 1); [rod(s, F(x + a[0] * 1.22, -.14, a[1] + (.12 if a[1] > 4. else 0)), F(x + c[0] * 1.22, -.14, c[1] + (.12 if c[1] > 4. else 0)), .13, 'T_brownstone') for a, c in zip(pts[1:], pts[2:-1])]
    g = lits[7]; b = bmesh.new(); f = b.faces.new([b.verts.new(V(*F(x + a * .9, -.06, h + .04))) for a, h in pts]); g._take(b, 'lamp', (0, 0, 0), None, 0, 1); [box(g, F, x, -.09, h, 1.05, .02, .05, 'black', 0) for h in (2.9, 3.6)]; box(g, F, x, -.09, 3.4, .05, .02, 2.2, 'black', 0)
[s.cyl(.13, 1.5, P(*F(x, -.16, 3.15)), 'T_brownstone', seg=8) for x in (-2.33, -.78, .78, 2.33)]; [box(s, F, x, -.16, 4., .42, .4, .24, 'T_brownstone', .04) for x in (-2.33, -.78, .78, 2.33)]
suitcase(s, 1.5, .24, .9, P(*F(0, -.12, 6.55)), A0 + 180, 'T_brownstone'); [flat(s, F, [(o * .8, -.16, 6.2), (o * 2.1, -.16, 6.35), (o * 1.5, -.16, 7.15), (o * .8, -.16, 6.95)], 'T_brownstone', .1, None, (0, 1)) for o in (-1, 1)]   # its arms: a case, with wings
BY = 1.95; BD = (-1.8, 0.); box(s, F, 0, -.9, BY / 2 - .1, 5.6, 1.8, BY + .1, 'T_granite', .03); box(s, F, 0, -.9, BY + .02, 5.8, 1.95, .14, 'T_brownstone', .03); box(s, F, 0, -1.84, .85, 1.5, .1, 1.7, 'black', 0); [box(s, F, o * .95, -1.86, .9, .4, .2, 1.9, 'T_brownstone', .03) for o in (-1, 1)]; box(s, F, 0, -1.86, 1.78, 2.3, .2, .3, 'T_brownstone', .03)
g = Shape(); box(g, F, 0, -1.92, .84, 1.44, .08, 1.62, 'habit', .02); [box(g, F, 0, -1.97, h, 1.3, .03, .07, 'black', .01) for h in (.4, 1.3)]; finish(g, 'Swing_library', None, None, P(*F(-.72, -1.92, 0)))
for o in (-1, 1):   # stairs from both sides, up to where the arches are, and as wide as there is room for: from the wall in front to the building itself. They're solid all the way down
    n = 11
    for i in range(n): x = 6.5 - (i + .5) * 3.7 / n; box(s, F, o * x, -.375, (i + 1) * BY / n / 2 - .1, 3.7 / n + .02, 2.75, (i + 1) * BY / n + .2, 'T_brownstone', .01)
    flat(s, F, [(o * 6.7, -1.86, -.3), (o * 6.7, -1.86, .7), (o * 2.8, -1.86, BY + .75), (o * 2.8, -1.86, -.3)], 'T_brownstone', .22, None, (0, -1)); data.setdefault('hulls', []).append([[*(round(v, 3) for v in F.uw(o * r, d_)), round(z + h, 3)] for r, h0, h1 in ((6.7, -.5, .7), (2.8, -.5, BY + .75)) for d_ in (-1.97, -1.75) for h in (h0, h1)])   # as high as it looks
    a, b = F(o * 6.5, -.375, .02), F(o * 2.96, -.375, BY + .1); a = (a[0], a[1], G(a[0], a[1]) + .02); span('t_st%s' % ('l' if o < 0 else 'r'), a, b, 2.75, base=round(z - .6, 3)); link('T', 't_st%s' % ('l' if o < 0 else 'r'), 'foot'); link('t_st%s' % ('l' if o < 0 else 'r'), 't_porch', 'walk')
    a, b = F.uw(o * 6.5, -1.97), F.uw(o * 2.9, 1.); solid(*sorted((a[0], b[0])), *sorted((a[1], b[1])), z - 1, z - .1, roof='t_st%s' % ('l' if o < 0 else 'r'))   # nobody walks through them, whoever goes round by the ground
a, b = F.uw(-2.9, -1.85), F.uw(2.9, 0); deck('t_porch', 'tab', ax='u', tab=[[b[0], z + BY + .1], [a[0], z + BY + .1]], lo=[[0, a[1]]], hi=[[0, b[1]]], base=z + BY - .3); link('T', 't_porch', 'down'); solid(b[0], a[0], a[1], b[1], z - 1, z + BY - .1, roof='t_porch')
a, b = F.uw(gw, 0), F.uw(-gw, 4.8); solid(a[0], b[0], a[1], b[1], z - 1, z + ge - .2, roof='t_nose'); deck('t_nose', 'tab', ax='u', tab=[[MID - gw - .2, z + ge - .18], [MID, z + gt + .12], [MID + gw + .2, z + ge - .18]], lo=[[0, 87.35]], hi=[[0, 92.4]], base=z + ge - .5)
for n, a, b in (('t_far', MID - L - .3, MID - gw), ('t_near', MID + gw, MID + L + .3)): solid(a + .3 if n == 't_far' else a, b if n == 't_far' else b - .3, 88.6, 95., z - 1, z + eb - .3, roof=n); deck(n, 'tab', ax='w', tab=[[88.3, z + eb - .33], [92.2, z + rb + .02], [95., z + rb - 2.8 * k_]], lo=[[0, a]] if n == 't_far' else [[88.3, a], [92.2, MID], [95., MID]], hi=[[0, b]] if n == 't_near' else [[88.3, b], [92.2, MID], [95., MID]], base=z + eb - .6); link('T', n, 'leap'); link('t_porch', n, 'leap'); link(n, 't_nose', 'leap')
solid(MID - gw, MID + gw, 92.4, 95., z - 1, z + eb - .3, roof='t_far')   # the roof goes on behind the nose, and so does the house
lit_at(7, Frame('-w', 87.6, MID, 0), 12.); finish(s, 'Library'); finish(d, 'FineLibrary') if d.mats else None
for i, o in enumerate((-1, 1)):   # the eyes: a low lid in the roof, something lit behind it, and something in that
    x, dd = o * 5.9, 2.35; h = eb - .35 + (dd - .7) * k_; s = Shape(); n = 12; arch = [(1.35 * math.cos(math.pi * j / n), .1 + .78 * math.sin(math.pi * j / n) ** 1.1) for j in range(n + 1)]; b = bmesh.new(); f0 = [b.verts.new(V(*F(x + a * 1.12, dd - .72, h + c * 1.12 - .5))) for a, c in arch]; f1 = [b.verts.new(V(*F(x + a * 1.5, dd + 1.5, h + 1.62 + c * .12))) for a, c in arch]; [b.faces.new((f0[j], f0[j + 1], f1[j + 1], f1[j])) for j in range(n)]; s._take(b, 'T_tile', (0, 0, 0), None, 0, 1)
    b = bmesh.new(); f = b.faces.new([b.verts.new(V(*F(x + a * 1.08, dd - .6, h + c * 1.08 - .52))) for a, c in arch]); s._take(b, 'black', (0, 0, 0), None, 0, 1); [rod(s, F(x + a[0] * 1.12, dd - .74, h + a[1] * 1.12 - .5), F(x + c[0] * 1.12, dd - .74, h + c[1] * 1.12 - .5), .08, 'T_brownstone') for a, c in zip(arch, arch[1:])]; finish(s, 'Brow_%d' % i)
    g = Shape(); b = bmesh.new(); f = b.faces.new([b.verts.new(V(*F(x + a * .98, dd - .64, h + c * .98 - .5))) for a, c in arch]); g._take(b, 'glow', (0, 0, 0), None, 0, 1); finish(g, 'Eye_%d' % i)
    g = Shape(); g.ball(.25, P(*F(x, dd - .7, h - .06)), 'black', (1., .3, 1.25), yaw(), 10); g.ball(.06, P(*F(x - .08, dd - .8, h + .06)), 'pale', seg=6); finish(g, 'Pupil_%d' % i, None, None, P(*F(x, dd - .7, h - .06)))
    g = Shape(); b = bmesh.new(); f = b.faces.new([b.verts.new(V(*F(x + a * 1.02, dd - .86, h + c * 1.02 - .5))) for a, c in arch]); g._take(b, 'T_tile', (0, 0, 0), None, 0, 1); finish(g, 'Lid_%d' % i, None, None, P(*F(x, dd - .86, h + .4)))
data['eyes'] = [[round(v, 3) for v in F(o * 5.9, 1.6, eb + .9)] for o in (-1, 1)]

# Along the street --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
s = Shape(); poles = [(-34.2, 47.4), (-34.2, 62.1), (-34.2, 75.4)]; hang = lambda a, b, sag, n=9: [tuple(Vector(a).lerp(Vector(b), i / n) - Vector((0, 0, sag * math.sin(math.pi * i / n)))) for i in range(n + 1)]
def wire(s, a, b, sag, r=.022, mat='black'): pts = hang(a, b, sag); [rod(s, p_, q, r, mat) for p_, q in zip(pts, pts[1:])]
tops = []
for i, (u, w) in enumerate(poles):   # and everything that anybody ever wanted to have connected
    z = G(u, w); t = (q_.uniform(-.35, .35), q_.uniform(-.3, .3)); a = (u, w, z - .2); b = (u + t[0], w + t[1], z + 7.4); s._take(_rod(V(*a), V(*b), .13), 'beam', (0, 0, 0), None, 0, 1); at = lambda f, o=0.: (u + t[0] * f + o, w + t[1] * f, z + 7.4 * f); round_(u, w, .16, z, z + 7, see=1)
    [bx(s, (2.1, .12, .13), at(f), 'beam', .02, 0, (0, q_.uniform(-5, 5), A0)) for f in (.97, .86)]; [bx(s, (.07, .07, .18), at(.985, o), 'booth', .01) for o in (-.95, -.4, .4, .95)]; tops.append(at)
    s.cyl(.24, .66, P(*at(.78, .34)), 'grey', seg=10, bevel=.03) if i % 2 else None; o = at(.66, -.1); [s.ring(.3 - k * .03, .03, P(o[0], o[1] + .5 + k * .05, o[2] - k * .06), 'black', (88, 10 * k, A0 + 90), 14, 4) for k in range(3 if i != 2 else 5)]; bx(s, (.3, .24, .4), at(.6, .2), 'grey', .03)
for i in range(len(poles) - 1):
    [wire(s, tops[i](.985, o), tops[i + 1](.985, o), .35) for o in (-.95, .95)]; wire(s, tops[i](.7), tops[i + 1](.7), .5, .055); wire(s, tops[i](.66), tops[i + 1](.67), .75, .035)
import power; wire(s, tops[0](.7), power.end(1), 1.9, .05); [wire(s, tops[0](.985, o), power.end(i), 1.6) for o, i in ((-.95, 0), (.95, 2))]; [wire(s, tops[i](.7), F_t, .4, .02) for i, F_t in ((0, CHURCH(0, .1, 7.6)), (0, BASE(-2., 0, 5.)), (1, CAPE(-3., 0, 2.7)), (2, DUP(2., 0, 4.3)), (2, CREAM(2.6, 0, 4.)), (2, RUST(1., 0, 4.7)), (2, WINE(-2., 0, 4.9)), (2, LIB(2.6, .2, 5.8)))]
for i, (k, f) in enumerate(((0, .3), (1, .42), (1, .62), (0, .66))):   # shoes, thrown over it, and one or two other things
    a, b = Vector(tops[k](.7)), Vector(tops[k + 1](.7)); c = a.lerp(b, f) - Vector((0, 0, .5 * math.sin(math.pi * f) + .05)); swing('hung%d' % i, 'Cord', [tuple(c), tuple(c - Vector((0, 0, .5))), tuple(c - Vector((0, 0, .85)))], 'strap', .012, .012, (lambda h, b_: suitcase(h, .5, .2, .34, P(b_[0], b_[1], b_[2] - .16), A0 + 70, 'plum')) if i == 2 else (lambda h, b_: [bx(h, (.12, .3, .13), (b_[0] + o, b_[1], b_[2] - .05), 'dark', .03) for o in (-.09, .09)]))
finish(s, 'Wires'); s = Shape()
lx = [(-35.2, 52.9), (-25.4, 60.6), (-35.2, 69.4), (-25.4, 77.)]
for i, (u, w) in enumerate(lx):   # lamps with a swan's neck. They go out as you come under them
    z = G(u, w); n = 1 if u < -30 else -1; pts = [(u, w, z), (u, w, z + 3.6), (u + n * .12, w, z + 3.95), (u + n * .45, w, z + 4.15), (u + n * .8, w, z + 4.05), (u + n * .95, w, z + 3.8)]; [rod(s, a, b, .06, 'dark') for a, b in zip(pts, pts[1:])]; s.cyl(.14, .5, P(u, w, z + .25), 'dark', r2=.08, seg=8, bevel=0); s.cyl(.1, .26, P(*pts[-1]), 'dark', r2=.26, seg=10, bevel=0, rot=(180, 0, 0)); g = Shape(); g.ball(.17, P(pts[-1][0], w, pts[-1][2] - .14), 'lamp', seg=10); finish(g, 'Bulb_%d' % i); data['lampposts'].append([round(q, 3) for q in (pts[-1][0], w, pts[-1][2] - .3)]); round_(u, w, .12, z, z + 4, see=1, nav=0)
z = G(-35.4, 61.9); u, w = -35.3, 66.9; z = G(u, w); s._take(_rod(V(u, w, z - .2), V(u + .12, w + .2, z + 3.2)), 'beam', (0, 0, 0), None, 0, 1) if 0 else rod(s, (u, w, z - .2), (u + .08, w + .1, z + 3.1), .1, 'beam'); c = (u + .2, w + .07, z + 2.4); bx(s, (.05, 1.05, 1.05), c, 'gold', .03, 0, (45, 0, A0)); bx(s, (.05, 1.05, 1.05), (u - .1, c[1], c[2]), 'dark', .03, 0, (45, 0, A0)); [words(s, t, .34, (c[0] + .035, c[1], c[2] + .19 - k * .38), 'ink', 90, .004) for k, t in enumerate(('DEAD', 'END'))]; [words(s, t, .27, (u - .135, c[1], c[2] + .16 - k * .34), 'pale', -90, .004) for k, t in enumerate(('YOU', 'AGAIN'))]; round_(u, w, .12, z, z + 3, see=1, nav=0)
u, w = -25.6, 66.2; z = G(u, w); s.cyl(.04, 2.9, P(u, w, z + 1.4), 'metal', seg=6, bevel=0); bx(s, (1.1, .04, .26), (u, w, z + 2.75), 'teal', .02); [words(s, 'SAME ST', .17, (u, w + o, z + 2.74), 'pale', t, .006) for o, t in ((-.025, 0), (.025, 180))]   # every street here is
u, w = -34.6, 72.9; z = G(u, w); bx(s, (.12, .12, 1.0), (u, w, z + .45), 'pale', .02, 0, (0, 9, A0)); bx(s, (.46, .22, .22), (u + .12, w, z + 1.05), 'pale', .05, 0, (0, 9, A0)); [bx(s, (.13, .13, 1.1), (-35.4, w + o, z + .5), 'pale', .02, 0, (0, q_.uniform(-7, 7), A0)) for o in (-3.2, -.9, 1.0)]
F = Frame('+u', -27.9, 49.6, ROAD); C = lambda s_, r, dd, h, a, b, c, m, bev=.04, t=None: box(s_, F, r, dd, h, a, b, c, m, bev, t)   # a van for whoever moves in. Nobody has
C(s, 0, .0, 1.75, 4.2, 2.0, 2.2, 'marble', .05); C(s, 0, 0, .62, 5.9, 1.7, .22, 'dark'); C(s, -2.85, 0, 1.25, 1.3, 1.9, 1.3, 'marble', .12); C(s, -3.15, 0, 1.55, .8, 1.7, .55, 'dark', .06); C(s, -3.5, 0, .75, .2, 1.9, .3, 'metal')
for x in (-2.7, 1.5): [s.cyl(.4, .28, P(*F(x, o * .85, .4)), 'black', rot=(90, 0, A0) if 0 else (0, 90, A0), seg=14, bevel=.03) for o in (-1, 1)]
[words(s, 'REMOVALS', .5, F(0, o, 2.0), 'dark', t, .01) for o, t in ((-1.02, 90), (1.02, -90))]; a, b = F.uw(-3.6, -1.), F.uw(2.2, 1.); solid(min(a[0], b[0]), max(a[0], b[0]), min(a[1], b[1]), max(a[1], b[1]), ROAD - .3, ROAD + 2.85, see=1)
z = HALT; [bx(s, (.13, .13, 2.6), (-6.4, w, z + 1.25), 'beam', .02) for w in (66.8, 71.8)]; c = (-6.4, 69.3, z + 2.05); s.box((.12, 4.6, .74), P(*c), 'cream', .03, (6.5, 0, A0)); s.box((.16, 4.4, .56), P(*c), 'sign', .03, (6.5, 0, A0)); [s.text('THURSDAY', .5, tuple(V(*c) + R0 @ Vector((o, 0, 0))), 'lamp', (90 if 1 else 0, 6.5 * k_s, A0 + t), .02, FONT) for o, t, k_s in ((.1, 90, -1), (-.1, -90, 1))]   # it hangs by one end
for w in (60.8, 66.2):   # where one crosses. Whether one should is another matter
    n = 0 if w < 63 else 1; u = -4.7; bx(s, (.12, .12, 2.9), (u, w, z + 1.4), 'pale', .02); [bx(s, (.05, 1.3, .2), (u + .1, w, z + 2.6), 'pale', .01, 0, (a, 0, A0)) for a in (42, -42)]; bx(s, (.08, .95, .3), (u + .05, w, z + 1.75), 'black', .03); round_(u, w, .12, z, z + 2.8, see=1)
    for k, o in enumerate((-.32, .32)): g = Shape(); g.ball(.13, P(u + .12, w + o, z + 1.75), 'eyebad', (.5, 1, 1), yaw(), 10); finish(g, 'Wink_%d%d' % (n, k))
for u in np.arange(-3.5, .6, .42): bx(s, (.38, 4.1, .1), (u, 63.6, -7.0), 'plank' if int(u * 10) % 2 else 'plank2', .01) if abs(u + 2.12) > .16 and abs(u + .68) > .16 else None
for lo, hi in ((45.4, 60.6), (66.4, 94.6)):   # a fence along the backs
    for w in np.arange(lo, hi, .34): h = rnd.uniform(1.25, 1.5); bx(s, (.05, .24, h), (-8.6, w, G(-8.6, w) + h / 2 - .1), 'T_clap', 0, rnd.uniform(-3, 3), (rnd.uniform(-4, 4), 0, A0)) if rnd.random() > .07 else None
    [bx(s, (.07, hi - lo, .09), (-8.52, (lo + hi) / 2, G(-8.6, 80) + h), 'beam', .01) for h in (.35, 1.0)]; solid(-8.68, -8.5, lo, hi, HALT - .5, G(-8.6, 80) + 1.35, see=1)
for lo, hi in ((46.6, 62.3), (66.7, 93.4)):   # and one across the end of the lane, which somebody has been through. DEAD END was the sign's opinion
    for w in np.arange(lo, hi, .3): h = rnd.uniform(1.5, 1.8); bx(s, (.05, .24, h), (-56.6, w, G(-56.6, w) + h / 2 - .1), 'T_clap', 0, rnd.uniform(-3, 3), (rnd.uniform(-3, 3), 0, A0)) if rnd.random() > .05 else None
    [bx(s, (.07, hi - lo, .09), (-56.52, (lo + hi) / 2, G(-56.6, 80) + h), 'beam', .01) for h in (.4, 1.25)]; solid(-56.7, -56.5, lo, hi, -6., G(-56.6, 80) + 1.6, see=1)
for w, a in ((62.5, 24), (66.5, -38)): bx(s, (.06, .26, 1.5), (-56.3 - abs(a) * .01, w, G(-56.6, w) + .5), 'T_clap', 0, 0, (a, 30, A0))
finish(s, 'Street'); barrels = [(-34.4, 74.1, 0), (-34.5, 74.9, 1), (-25.6, 72.6, 0), (-25.7, 69.2, 1), (-34.4, 87.4 - 5.6, 0), (-25.6, 79.6, 1), (-34.5, 67.9, 0), (-25.6, 53.8, 1)]
for i, (u, w, k) in enumerate(barrels):   # barrels, put out for a morning that hasn't come. They're never quite where they were
    z = G(u, w); g = Shape(); m = 'navy' if k else 'dark'; g.cyl(.27, .84, P(u, w, z + .46), m, r2=.35, seg=12, bevel=.02); g.cyl(.37, .06, P(u, w, z + .86), m, seg=12, bevel=.01); [g.cyl(.09, .06, P(u - .24, w + o, z + .09), 'black', rot=(90, 0, A0), seg=8, bevel=0) for o in (-.22, .22)]; bx(g, (.02, .2, .16), (u + .33, w, z + .55), 'pale', .01); o = finish(g, 'Barrel_%d' % i, None, None, P(u, w, z)); g = Shape(); g.cyl(.38, .07, P(u, w, z + .93), m, r2=.33, seg=12, bevel=.01); bx(g, (.1, .3, .06), (u + .1, w, z + .99), m, .02); [g.ball(.045, P(u + .27, w + q * .1, z + .885), 'glow', seg=6) for q in (-1, 1)]; finish(g, 'BarrelLid_%d' % i, None, o, P(u - .36, w, z + .92)); data['barrels'].append([u, w])
for i, (u, w, c) in enumerate(((-28.4, 63.6, 'lichen'), (-31.4, 71.6, 'tank'), (-28.2, 79.2, 'lichen'), (-31.6, 52.6, 'tank'))):   # what surveyors spray on the road. The arrows used to mean pipes
    z = ROAD + .025; g = Shape(); bx(g, (.12, 1.3, .015), (u, w, z), c, 0); [bx(g, (.12, .55, .015), (u + o * .17, w + .48, z), c, 0, o * 38) for o in (-1, 1)]; finish(g, 'Arrow_%d' % i, None, None, P(u, w, z)); data['arrows'].append([u, w])
s = Shape()   # somebody. There's never more than one, and never near
s.cyl(.3, 1.15, (0, 0, .62), 'black', r2=.2, seg=10, bevel=0); s.ball(.26, (0, 0, 1.22), 'black', (1.05, .7, .7), seg=10); s.ball(.15, (0, 0, 1.5), 'black', (1, 1, 1.15), seg=10); s.cyl(.27, .04, (0, 0, 1.6), 'black', seg=12, bevel=0); s.cyl(.16, .2, (0, 0, 1.7), 'black', r2=.14, seg=10, bevel=0); [s.box((.12, .14, .75), (o * .28, 0, .92), 'black', .02, (0, o * 7, 0)) for o in (-1, 1)]; [s.ball(.022, (o * .05, -.14, 1.52), 'glow', seg=5) for o in (-1, 1)]; finish(s, 'Owner')
data['owners'] = [[-35.3, 53.4], [-25.3, 61.2], [-35.4, 70.], [-25.3, 77.6], [-35.4, 83.8], [-49., 64.5], [-10.6, 63.6], [-41.8, 59.4], [-29.9, 83.4], [-37.2, 47.2], [-12.4, 76.6]]
for i, (u, w, y) in enumerate(((-34.5, 66.2, tops[1](.985)[2] - .27), (-34.4, 67.2, tops[1](.985)[2] - .3), (-34.2, 70.9, tops[1](.985)[2] - .29), (MID - 4., 92.1, LIB.z + 8.1), (MID + 5.6, 92.1, LIB.z + 8.1), (-44.9, 57., CHURCH.z + 6.75), (-44.9, 60.4, CHURCH.z + 6.75), (-26.2, 71.4, -1.1))):
    s = Shape(); s.ball(.13, P(u, w, y + .16), 'black', (.8, 1.5, .95), yaw(), 8); s.ball(.085, P(u, w + .17, y + .3), 'black', seg=8); s.cyl(.03, .14, P(u, w + .29, y + .29), 'black', r2=.0, rot=(90, 0, A0), seg=5, bevel=0); bx(s, (.1, .26, .03), (u, w - .26, y + .1), 'black', 0, 0, (-18, 0, A0)); [s.ball(.018, P(u + o * .06, w + .22, y + .33), 'glow', seg=5) for o in (-1, 1)]
    if i < 7: finish(s, 'Crow_%d' % i, None, None, P(u, w, y)); data['crows'].append([round(v, 3) for v in (u, w, y)])
    else: s.bm.free()
s = Shape()   # what grows, and what has stopped
[hemlock(s, *q) for q in ((-49.6, 68.6, 12, 2.4), (-52.6, 72.4, 14, 2.6), (-51.8, 84., 13, 2.5), (-54.6, 78.6, 11, 2.2), (-55., 57.4, 12, 2.3), (-11.2, 47.4, 9, 1.9), (-10.9, 87.2, 10, 2.), (-52.8, 93., 12, 2.4), (-54.4, 47.4, 13, 2.5))]; finish(s, 'Evergreens'); s = Shape()
[bare(s, *q, 170 + i) for i, q in enumerate(((-37.6, 64.9 - 3.1, 9.5, 10), (-50.8, 68.6, 11, 0), (-48.8, 75.2, 11, 20), (-11.6, 57.2, 8.5, 0), (-12.4, 78.2, 10, 24), (-37.2, 76.2, 7.5, 60), (-23.6, 66.6, 8.5, 90), (-12.2, 67.8, 9, 0), (-49.6, 88.4, 12, 0)))]; finish(s, 'Bare'); s = Shape()
[bush(s, *q) for q in ((-37.6, 77.6, .7, 'T_ivy'), (-37.7, 82.7, .75, 'T_ivy'), (-37.9, 84., .6, 'leaf'), (-38., 88., .6, 'T_ivy'), (-24., 47.2, .5, 'T_ivy'), (-23.6, 52., .55, 'T_ivy'), (-24.2, 76., .5, 'leaf'))]; [clump(s, *q) for q in ((-9.6, 53., .8, .7), (-9.8, 59., .9, .7), (-7.4, 49., .7, .6), (-7.6, 75., .8, .7), (-9.9, 71.4, 1., .8), (-7.2, 84., .8, .7), (-10.2, 90.6, 1., .8), (-46.8, 63., 1., .7), (-50., 62.4, 1.1, .8), (-46., 67.4, 1., .8), (-54., 66.8, 1.1, .9), (-37.4, 45.8, .8, .6), (-20.6, 60.6, .8, .6), (-17., 61., .9, .7))]
litter(s, 130, lambda: (-32.7 + abs(rnd.gauss(0, .3)), rnd.uniform(45.5, 84))); litter(s, 90, lambda: (-27.1 - abs(rnd.gauss(0, .3)), rnd.uniform(45.5, 84))); litter(s, 60, lambda: (rnd.uniform(-35, -25), rnd.uniform(84.6, 86))); litter(s, 90, lambda: (rnd.uniform(-52, -36), rnd.uniform(62.8, 66.2))); litter(s, 60, lambda: (-36.6 - abs(rnd.gauss(0, .8)), rnd.uniform(67.5, 74))); finish(s, 'FineGrowth')
# Farther off, on rocks of their own: more of the same, and a block of flats with everybody in ---------------------------------------------------------------------------------------------------
s = Shape(); g = Shape()
for u, w, a, b, h in ((-111., 84., 11., 17., 13.5), (-108., 60., 7., 8., 6.), (-106., 44., 7., 8., 6.2), (-78., 107., 8., 8., 6.), (-48., 110., 8., 8., 6.4), (-28., 112., 7., 8., 6.)):
    s.cyl(max(a, b) * .95, 16, P(u, w, -14.5), 'rock', r2=max(a, b) * .8, seg=9, bevel=0); bx(s, (a, b, h), (u, w, -6.5 + h / 2), 'T_clap' if h < 10 else 'dark', 0)
    if h < 10: s.prism([(-a / 2 - .4, 0), (a / 2 + .4, 0), (0, 3.)], b + .6, P(u, w, -6.5 + h), 'T_shingle', 0, yaw()); bx(s, (.6, .6, 1.6), (u + 1., w + 1.5, -6.5 + h + 2.6), 'T_brick', 0)
    for i in range(int(b / 2.4)):
        for j in range(int(h / 2.7)):
            if rnd.random() < .42: y = -6.5 + 1.7 + j * 2.7; e = w - b / 2 + 1.3 + i * 2.4; bx(g, (.1, .9, 1.4), (u + a / 2 + .03, e, y), 'lamp', 0) if u < -60 else bx(g, (.9, .1, 1.4), (u - a / 2 + 1.2 + i * 2., w - b / 2 - .03, y), 'lamp', 0)
finish(s, 'Beyond'); finish(g, 'BeyondLit')
for k, g in sorted(lits.items()): finish(g, 'Lit_%d' % k)
data['trunks'] = [dict(name='again', trunk='TrunkP', zone='T', at=[-53.2, 61.3, round(G(-53.2, 61.3), 3)], out=[0, 1]), dict(name='backs', trunk='TrunkP', zone='G', at=[49.9, 66.6, None], out=[-1, 0])]
json.dump(data, open(os.path.join(ROOT, 'thursday.json'), 'w')); export('models/thursday.glb'); print('THURSDAY', len(data['solids']), 'solids', len(data['decks']), 'decks', len(data['knocks']), 'doors')
