"""blender -b --factory-startup --python tools/make_loft.py   THE CHOIR LOFT at Deacon Possum's, beside the Upper Room: six instruments one can really play, built out of what was left over from the other rooms.
Writes models/loft.glb, one texture in models/deacon, and loft.json: where each stands, what's in the way, lamps. x goes to the right of whoever plays, y into the instrument, z up from the floor. The sounds come from
make_loft_sounds.py, and how it's played is in scripts/loft.gd. Run make_deacon.py first."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from place import *; from paint import _rod; begin(1741, 'models/deacon')
T_ = json.load(open(os.path.join(ROOT, 'thursday.json'))); GRID.update(u0=T_['u0'], w0=T_['w0'], h=np.array(T_['h'], float).reshape(T_['nu'], T_['nw']) / 100.); DEN = json.load(open(os.path.join(ROOT, 'deacon.json')))
X0, X1, W0, W1 = DEN['loft']; X0 += .3   # it begins on the other side of the wall
Z, C = DEN['floor'], DEN['ceil']; HI = C - Z; LD, LG = DEN['loft_door'][:2]; O = dict(solids=data['solids'], decks=[], links=[], mouths=[], lamps=[], cabs=[], frames={}); SET.update(scale=dict(loft=2.6, panel=2.4))
t = Tex('strap'); t.kind((X_ // 16 + Y_ // 16) % 2 == 0, 'bag'); f_ = fbm(5); t.tone(f_ > .66, .35); t.tone(f_ < .3, -.45); t.tone((X_ % 16 == 0) | (Y_ % 16 == 0), -.9); t.save('loft')   # boards, laid by somebody who had seen a checkerboard

class Fr:
    def __init__(s, name, lu, lw, u, w): s.l, s.r, s.o, s.t = (lu, lw), (-lw, lu), (u, w), math.degrees(math.atan2(-lu, -lw)); O['frames'][name] = dict(at=[u, w], look=[lu, lw]); O['cabs'].append(dict(id=name, at=[u, w], look=[lu, lw], y=Z))
    def __call__(s, x, y, z): return (s.o[0] + s.r[0] * x + s.l[0] * y, s.o[1] + s.r[1] * x + s.l[1] * y, Z + z)
    def P(s, x, y, z): return P(*s(x, y, z))
    def box(s, x0, x1, y0, y1, z0, z1, **k): a, b = s(x0, y0, 0), s(x1, y1, 0); solid(min(a[0], b[0]), max(a[0], b[0]), min(a[1], b[1]), max(a[1], b[1]), Z + z0, Z + z1, **k)
F = None
def B(s, size, at, mat, bevel=.02, tilt=(0, 0, 0), top=(1, 1)): s.box(size, F.P(*at), mat, bevel, (tilt[0], tilt[1], A0 + F.t + tilt[2]), top)
def Y(s, r, h, at, mat, way='z', r2=None, seg=16, bevel=.01): s.cyl(r, h, F.P(*at), mat, r2=r2, rot={'z': (0, 0, A0 + F.t), 'y': (90, 0, A0 + F.t), 'x': (0, 90, A0 + F.t)}[way], seg=seg, bevel=bevel)
def K(s, r, at, mat, sc=(1, 1, 1), seg=10): s.ball(r, F.P(*at), mat, sc, (0, 0, A0 + F.t), seg)
def L(s, a, b, r, mat): rod(s, F(*a), F(*b), r, mat)
def W(s, text, size, at, mat, depth=.02): words(s, text, size, F(*at), mat, F.t, depth)
def Rg(s, R, r, at, mat, way='y', seg=24, around=6, arc=360): s.ring(R, r, F.P(*at), mat, {'z': (0, 0, A0 + F.t), 'y': (90, 0, A0 + F.t), 'x': (0, 90, A0 + F.t)}[way], seg, around, arc)
def Pr(s, pts, thick, at, mat, bevel=.01): s.prism(pts, thick, F.P(*at), mat, bevel, (0, 0, A0 + F.t))
def part(s, name, at=(0, 0, 0)): return finish(s, name, None, None, F.P(*at))
def board(s, wide, high, at, text, size, back='sign', under=None):
    x, y, z = at; B(s, (wide, .1, high), (x, y, z), 'gold', .04); B(s, (wide - .12, .1, high - .12), (x, y - .03, z), back, .03); W(s, text, size, (x, y - .1, z + (0 if not under else size * .34)), 'lamp', .02)
    if under: W(s, under, size * .44, (x, y - .1, z - size * .8), 'pale', .01)

# The room: tall windows with nothing behind them, and curtains ----------------------------------------------------------------------------------------
s = Shape(); e = .02; mu, mw = (X0 + X1) / 2, (W0 + W1) / 2
for u, w, su, sw in ((X1 - e, mw, .06, W1 - W0), (mu, W0 + e, X1 - X0, .06), (mu, W1 - e, X1 - X0, .06), (X0 + e, (W0 + LD - LG) / 2, .06, LD - LG - W0), (X0 + e, (LD + LG + W1) / 2, .06, W1 - LD - LG)):
    bx(s, (su, sw, 1.3), (u, w, Z + .65), 'T_panel', 0); bx(s, (su + .03, sw + .03, .1), (u, w, Z + 1.34), 'gold', 0); bx(s, (su, sw, HI - 1.4), (u, w, Z + 1.4 + (HI - 1.4) / 2), 'plum', 0)
bx(s, (.06, LG * 2, HI - 2.6), (X0 + e, LD, Z + 2.6 + (HI - 2.6) / 2), 'plum', 0); bx(s, (X1 - X0, W1 - W0, .06), (mu, mw, C - .02), 'dark', 0); words(s, 'THE UPPER ROOM', .24, (X0 + .12, LD, Z + 3.1), 'lamp', 90, .015); words(s, '(IT DEPENDS ON WHERE YOU STAND)', .1, (X0 + .12, LD, Z + 2.86), 'pale', 90, .008)
for i in range(5): u = X0 + 1.2 + i * (X1 - X0 - 2.4) / 4; bx(s, (.16, W1 - W0, .22), (u, mw, C - .14), 'wood', .02)
s.cyl(2.3, .03, P(mu - .3, mw + .2, Z + .02), 'bad', seg=30, bevel=0); s.cyl(2.05, .034, P(mu - .3, mw + .2, Z + .022), 'plum2', seg=30, bevel=0); [s.prism([(math.sin(k * math.pi / 8) * (1.7 if k % 2 == 0 else .8), math.cos(k * math.pi / 8) * (1.7 if k % 2 == 0 else .8)) for k in range(16)], .036, P(mu - .3, mw + .2, Z + .024), 'gold', 0, (90, 0, 0))]   # where one stands to hear it best
for u, w, a in ((X0 + 1.1, W1 - .9, 40), (X1 - .9, W0 + 1., 200)):   # an audience, of a kind
    for k in range(3): x = u + (k - 1) * .5 * math.cos(math.radians(a)); y = w + (k - 1) * .5 * math.sin(math.radians(a)); bx(s, (.4, .4, .07), (x, y, Z + .45), 'coral', .02, a); bx(s, (.4, .05, .5), (x, y, Z + .72), 'coral', .02, a) if 0 else None; [s.cyl(.02, .44, P(x + i * .15, y + j * .15, Z + .22), 'steel', seg=5, bevel=0) for i in (-1, 1) for j in (-1, 1)]; bx(s, (.34, .22, .28), (x, y, Z + .63), ('teal', 'coral', 'gold')[k], .04, a); bx(s, (.36, .05, .3), (x, y, Z + .63), 'strap', .01, a)
finish(s, 'LoftIn')

# THE HENARMONIUM ----------------------------------------------------------------------------------------------------------------
F = Fr('hens', 1, 0, -62., 87.2); s = Shape()
for r_, (y, z, wide) in enumerate(((1.9, .8, 4.9), (2.45, 1.32, 4.9))): B(s, (wide, .56, z), (0, y + .05, z / 2), 'wood' if r_ == 0 else 'beam', .03); B(s, (wide + .06, .06, .1), (0, y - .24, z - .03), 'gold', .02)
for i in range(15): B(s, (.27, .4, .1), ((i - 7) * .315, 1.93, .85), 'straw', .04)
for i in range(15):
    if i % 7 in (0, 1, 3, 4, 5) and i < 14: B(s, (.27, .4, .1), ((i - 6.5) * .315, 2.48, 1.37), 'straw', .04)
for o in (-1, 1): Y(s, .14, 3.4, (o * 2.62, 2.5, 1.7), 'gold', seg=12); K(s, .2, (o * 2.62, 2.5, 3.5), 'gold')
for i in range(11): h = 1.1 + .9 * abs(math.cos(i * .63)); Y(s, .12, h, ((i - 5) * .44, 3.15, 1.6 + h / 2), 'steel' if i % 2 else 'gold', seg=10); Y(s, .04, .2, ((i - 5) * .44, 3.02, 1.9), 'black', 'y', seg=6, bevel=0)
board(s, 3.4, .62, (0, 2.95, 4.1), 'THE HENARMONIUM', .28, 'plum2', 'TWENTY-FIVE HENS, ALL IN TUNE'); finish(s, 'CabHens'); F.box(-2.75, 2.75, 1.5, 3.4, 0, 3.6)
for name, body, comb in (('Hen', 'pale', 'coral'), ('Crow', 'dark', 'bad')):
    s = Shape(); K(s, .125, (0, 0, .1), body, (.95, 1.25, .95), 11); Pr(s, [(-.05, 0), (.05, 0), (0, .16)], .05, (0, .15, .13), body, .01); [K(s, .06, (o * .1, .02, .11), body, (.5, 1.3, .9), 7) for o in (-1, 1)]; part(s, name + 'Body')
    s = Shape(); Y(s, .055, .13, (0, 0, .03), body, r2=.045, seg=9); K(s, .07, (0, -.02, .13), body, seg=10); [K(s, .028, (0, -.03 + k * .035, .2 + (k == 0) * .012), comb, (.6, 1, 1.2), 6) for k in (-1, 0, 1)]; [K(s, .014, (o * .045, -.07, .145), 'black' if body == 'pale' else 'glow', seg=6) for o in (-1, 1)]; Pr(s, [(-.022, 0), (.022, 0), (0, .028)], .07, (0, -.11, .115), 'gold', 0); part(s, name + 'Head')
    s = Shape(); Pr(s, [(-.02, 0), (.02, 0), (0, -.022)], .06, (0, -.03, 0), 'gold', 0); K(s, .022, (0, -.01, -.03), comb, (.8, .8, 1.3), 6); part(s, name + 'Jaw')

# THE POSSUM'S TAIL ----------------------------------------------------------------------------------------------------------------
F = Fr('tail', -1, 0, -66.6, 90.8); s = Shape(); B(s, (3.9, .5, .7), (0, 2.6, .35), 'teal', .04); K(s, .74, (0, 2.75, 2.3), 'grey', (1, .7, 1), 18); K(s, .6, (0, 2.5, 2.16), 'pale', (1, .75, .9), 16); Y(s, .3, .7, (0, 2.1, 2.05), 'pale', 'y', .12, 14); K(s, .13, (0, 1.75, 2.1), 'pink')
for o in (-1, 1): Y(s, .34, .1, (o * .62, 2.72, 2.95), 'grey', 'y', seg=16); Y(s, .23, .12, (o * .62, 2.69, 2.95), 'pink', 'y', seg=14); K(s, .13, (o * .3, 2.1, 2.42), 'pale'); K(s, .065, (o * .3, 2., 2.43), 'black', seg=8); L(s, (o * 1.95, 1.75, 0), (o * 1.95, 1.75, 1.35), .05, 'gold'); K(s, .09, (o * 1.95, 1.75, 1.4), 'gold')
Y(s, .8, .06, (0, 2.6, 3.0), 'straw', seg=20); Y(s, .45, .4, (0, 2.6, 3.2), 'straw', seg=18); Y(s, .46, .1, (0, 2.6, 3.08), 'coral', seg=18, bevel=0); L(s, (-1.95, 1.75, 1.3), (1.95, 1.75, 1.3), .055, 'pink'); [Rg(s, .062, .012, (-1.8 + i * .1, 1.75, 1.3), 'coral' if i % 12 else 'gold', 'x', 8, 4) for i in range(37)]
board(s, 2.8, .56, (0, 2.9, 4.1), "THE POSSUM'S TAIL", .25, 'teal', 'STROKE, NEVER PULL'); finish(s, 'CabTail'); F.box(-2., 2., 1.6, 3.05, 0, 3.4)
s = Shape(); Y(s, .2, .46, (0, .1, -.08), 'pale', 'y', .09, 12); B(s, (.16, .3, .05), (0, -.05, .06), 'pink', .02); part(s, 'Jaw_'); s = Shape(); K(s, .11, (0, 0, .1), 'marble', (1, .8, .9)); [Y(s, .028, .17, (-.066 + i * .044, -.03, -.01), 'marble', seg=7) for i in range(4)]; Y(s, .08, .16, (0, .02, .25), 'coral', seg=10); part(s, 'Glove')

# THE BAGGAGE CLAIM ----------------------------------------------------------------------------------------------------------------
F = Fr('drums', 0, -1, -60.9, 83.6); s = Shape(); spots = [(-.52, 1.35, .62, .6), (.0, 1.2, .85, .42), (-1.1, 1.3, .98, .3), (-1.42, 1.72, 1.3, .3), (.62, 1.4, .8, .44), (.3, 1.85, 1.22, .38), (1.2, 1.75, 1.42, .4), (1.12, 1.25, .95, .26)]
Y(s, 1.9, .16, (0, 1.7, .08), 'dark', seg=28); Rg(s, 1.9, .05, (0, 1.7, .16), 'gold', 'z', 32); Y(s, .5, .3, (0, 2.5, .3), 'steel', seg=14); B(s, (.9, .16, 1.), (0, 2.75, 2.7), 'dark', .04); Pr(s, [(-.32, 0), (.32, 0), (0, -.4)], .05, (0, 2.64, 2.9), 'gold', 0); [L(s, (x, y, .16), (x, y, z - .02), .03, 'steel') for x, y, z, k in spots]; L(s, (0, 2.75, .3), (0, 2.75, 2.3), .06, 'steel')
board(s, 3., .56, (0, 2.9, 3.75), 'THE BAGGAGE CLAIM', .25, 'coral', 'UNATTENDED ITEMS WILL BE STRUCK'); finish(s, 'CabDrums'); F.box(-1.95, 1.95, .95, 3.3, 0, 1.5); O['drums'] = [[round(v, 3) for v in q] for q in spots]
def bag(i):
    s = Shape(); k = spots[i][3]
    if i == 0: B(s, (.66, .5, .44), (0, 0, .22), 'coral', .05); [B(s, (.05, .52, .46), (o * .2, 0, .22), 'strap', .01) for o in (-1, 1)]; B(s, (.12, .04, .1), (0, -.26, .26), 'gold', .02)
    if i == 1: Y(s, .23, .2, (0, 0, .1), 'pale', seg=18); Rg(s, .235, .018, (0, 0, .2), 'steel', 'z', 18); Rg(s, .235, .018, (0, 0, .02), 'coral', 'z', 18)
    if i == 2: Y(s, .19, .02, (0, 0, .04), 'gold', r2=.2, seg=18, bevel=0); Y(s, .19, .02, (0, 0, .07), 'gold', seg=18, bevel=0)
    if i == 3: [Y(s, .012, .3, (math.cos(a) * .13, math.sin(a) * .13, .15), 'gold', seg=5, bevel=0) for a in np.arange(9) * .698]; Rg(s, .13, .014, (0, 0, .3), 'gold', 'z', 14); Rg(s, .14, .016, (0, 0, .01), 'gold', 'z', 14); K(s, .05, (0, 0, .14), 'glow2')
    if i in (4, 5): B(s, (.42 - (i - 4) * .1, .34 - (i - 4) * .06, .24), (0, 0, .12), ('teal', 'plum')[i - 4], .05); B(s, (.05, .36 - (i - 4) * .06, .26), (.08, 0, .12), 'strap', .01); B(s, (.14, .03, .05), (0, -.18 + (i - 4) * .03, .16), 'pale', .01)
    if i == 6: Y(s, .32, .025, (0, 0, .03), 'steel', seg=22, bevel=0); K(s, .06, (0, 0, .05), 'dark'); L(s, (-.1, 0, .06), (.1, 0, .06), .015, 'dark')
    if i == 7: B(s, (.15, .12, .24), (0, 0, .12), 'pale', .03, top=(.7, .8)); K(s, .05, (0, -.07, .1), 'pink', (1, .6, .7), 7); [K(s, .018, (o * .035, -.065, .17), 'black', seg=5) for o in (-1, 1)]; [K(s, .03, (o * .08, 0, .2), 'dark', (1.4, .6, .8), 6) for o in (-1, 1)]
    part(s, 'Bag_%d' % i)
[bag(i) for i in range(8)]

# THE WASHING LINE ----------------------------------------------------------------------------------------------------------------
F = Fr('line', -1, 0, -66.5, 86.6); s = Shape(); B(s, (3., .5, .3), (0, 1.75, .15), 'moss', .03)
for o in (-1, 1): L(s, (o * 1.38, 1.75, .2), (o * 1.38, 1.75, 2.95), .06, 'wood'); L(s, (o * 1.38 - .3, 1.75, 2.75), (o * 1.38 + .3, 1.75, 2.75), .04, 'wood')
L(s, (-1.38, 1.75, 2.6), (1.38, 1.75, 2.6), .035, 'steel'); L(s, (-1.38, 1.75, .62), (1.38, 1.75, .62), .05, 'wood'); B(s, (.7, .45, .4), (1.05, 1.2, .2), 'straw', .06, top=(1.15, 1.15)); board(s, 2.6, .52, (0, 2.3, 3.5), 'THE WASHING LINE', .24, 'moss', 'STRUM WITH CLEAN HANDS'); finish(s, 'CabLine'); F.box(-1.7, 1.7, 1.3, 2.4, 0, 3.)
s = Shape(); Pr(s, [(-.09, 0), (.09, 0), (.09, -.3), (0, -.38), (-.09, -.3)], .03, (0, 0, 0), 'pale', 0); part(s, 'Cloth_0'); s = Shape(); Pr(s, [(-.045, 0), (.045, 0), (.05, -.2), (.13, -.25), (.12, -.31), (-.03, -.3)], .04, (0, 0, 0), 'coral', .01); part(s, 'Cloth_1'); s = Shape(); Pr(s, [(-.12, 0), (.12, 0), (.14, -.14), (.03, -.09), (0, -.12), (-.03, -.09), (-.14, -.14)], .03, (0, 0, 0), 'pink', 0); part(s, 'Cloth_2'); s = Shape(); Y(s, .028, .08, (0, 0, .0), 'gold', seg=6); part(s, 'Peg')

# THE GRAND HOTEL ----------------------------------------------------------------------------------------------------------------
F = Fr('hotel', 0, 1, -62.6, 90.); s = Shape(); WX, WZ = .235, .3; B(s, (4.3, .5, 3.5), (0, 3.3, 1.75), 'brick', .04); B(s, (4.5, .7, .3), (0, 3.25, .15), 'marble', .03)
for r in range(8):
    B(s, (4.1, .06, .025), (0, 3.03, .72 + r * WZ), 'marble', 0)
    for c in range(16): B(s, (.155, .05, .2), ((c - 7.5) * WX, 3.045, .86 + r * WZ), 'dark', 0); B(s, (.19, .06, .025), ((c - 7.5) * WX, 3.03, .755 + r * WZ), 'gold' if c % 4 == 0 else 'pale', 0)
B(s, (4.4, .66, .2), (0, 3.25, 3.4), 'gold', .03); [B(s, (.2, .5, .22), ((k - 5) * .4, 3.25, 3.6), 'brick', .02) for k in range(11)]; board(s, 2.6, .56, (0, 2.95, 4.1), 'THE GRAND HOTEL', .26, 'strap', 'EVERY GUEST KNOWS ONE NOTE'); B(s, (.5, .1, .44), (0, 3.02, .42), 'glow2', .02); finish(s, 'CabHotel'); F.box(-2.25, 2.25, 2.85, 3.6, 0, 3.6); O['hotel'] = [WX, WZ, .86, 3.]
s = Shape(); Y(s, .06, .2, (0, 0, .12), 'coral', r2=.045, seg=9); K(s, .055, (0, 0, .27), 'skin', seg=9); Y(s, .05, .05, (0, 0, .325), 'coral', seg=9); L(s, (.05, 0, .16), (.13, 0, .36), .012, 'gold'); K(s, .035, (.13, 0, .39), 'glow', seg=7); part(s, 'Porter')

# THE RECORDING ANGEL ----------------------------------------------------------------------------------------------------------------
F = Fr('angel', 0, -1, -65.7, 83.6); s = Shape(); B(s, (2.1, .8, .95), (0, 1.7, .47), 'marble', .04); B(s, (2.2, .9, .1), (0, 1.7, .98), 'gold', .03); Y(s, .42, 1.3, (0, 2.35, 1.65), 'marble', r2=.2, seg=14); K(s, .2, (0, 2.3, 2.5), 'skin', seg=14); K(s, .21, (0, 2.36, 2.55), 'gold', (1, 1, .9), 12); Rg(s, .24, .025, (0, 2.35, 2.86), 'glow', 'z', 18); [K(s, .025, (o * .07, 2.11, 2.52), 'black', seg=6) for o in (-1, 1)]
for o in (-1, 1): [Pr(s, [(0, 0), (o * (.95 - k * .16), .52 - k * .24), (o * (.86 - k * .16), .2 - k * .24), (o * .1, -.18)], .05, (o * .16, 2.5 + k * .03, 2.0 - k * .12), 'pale' if k % 2 else 'marble', .01) for k in range(3)]; L(s, (o * .26, 2.3, 2.1), (o * .4, 1.95, 1.75), .06, 'marble'); L(s, (o * .4, 1.95, 1.75), (o * .12, 1.7, 1.85), .055, 'marble')
Y(s, .05, .5, (0, 1.72, 1.95), 'gold', 'y', .06, 10); s.cyl(.05, .55, F.P(0, 1.36, 2.02), 'gold', r2=.23, rot=(78, 0, A0 + F.t), seg=18, bevel=0); s.cyl(.2, .01, F.P(0, 1.085, 2.08), 'dark', rot=(78, 0, A0 + F.t), seg=18, bevel=0); board(s, 2.9, .56, (0, 2.9, 3.8), 'THE RECORDING ANGEL', .24, 'navy', 'EVERY IDLE NOTE SHALL BE ACCOUNTED FOR'); finish(s, 'CabAngel'); F.box(-1.15, 1.15, 1.2, 3.1, 0, 2.7)
s = Shape(); Y(s, .13, .34, (0, 0, 0), 'bag', 'x', seg=18); [Rg(s, .132, .006, (x, 0, 0), 'strap', 'x', 18, 4) for x in np.linspace(-.14, .14, 7)]; [Y(s, .14, .02, (o * .175, 0, 0), 'gold', 'x', seg=18, bevel=0) for o in (-1, 1)]; B(s, (.3, .012, .03), (0, -.128, 0), 'pale', 0); part(s, 'Wax')

O['lamps'] = [[-63.8, 86.6, C - 1.2, 11., 3.], [-61.8, 87.2, Z + 3.4, 7., 2.6], [-66.4, 90.6, Z + 3.2, 6., 2.2], [-60.9, 83.9, Z + 3.2, 6., 2.2], [-66.4, 86.6, Z + 3.2, 5.5, 2.], [-62.6, 90.2, Z + 3.4, 6.5, 2.4], [-65.7, 84., Z + 3.2, 5.5, 2.2]]
O['cabs'] = [{k: ([round(q, 3) for q in v] if k == 'at' else v) for k, v in c.items()} for c in O['cabs']]; json.dump(O, open(os.path.join(ROOT, 'loft.json'), 'w')); export('models/loft.glb'); print('LOFT', len(O['solids']), 'solids', [c['id'] for c in O['cabs']], [round(v, 1) for v in DEN['loft']])
