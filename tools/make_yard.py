"""blender -b --factory-startup --python tools/make_yard.py   The railway yard: models/yard.glb, arena.json for the collision, and look.json with the palettes, the small icons and the letters."""
import sys, os, json, base64; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from mystery import *
from lib import chain
random.seed(12); clear()
for p in (KIND,): p.update(tint3='tint3', tint4='tint4', shadow='ink', skin='skin', hair='hair', grey='grey')
[PAL.setdefault(k, '888888') for k in KIND]   # at() wants a colour for everything, though the game only goes by the name
MORE = dict(A=dict(tint3='7c0c50 ff3c98 ffb0d4', tint4='2c1080 8050ff c4b0ff'), B=dict(tint3='0c5c34 10c870 90ffc0', tint4='70106c e43cdc ffb0fc'), C=dict(tint3='0c6c40 1cf088 b0ffd0', tint4='1c3c9c 4c8cff b8d8ff'), D=dict(tint3='ff2c84 ffffff ffffff', tint4='ff2c84 ffffff ffffff'))
for k in 'ABCD': MORE[k].update(skin='b8506c ffb48c ffe4c4', hair='4a1430 9c3c30 e07848', grey='4c4478 9c94c4 e4e0f8')   # people look like people in every scheme
MORE['E'] = {**MORE['A'], 'skin': 'a07070 e0b4a0 fce8dc'}
for k, v in MORE.items(): SCHEMES[k].update({a: b.split() for a, b in v.items()}); SCHEMES[k]['warn'] = 'ff2010 ff2010 ffffff'.split()
# Winter, for the other side of the small wardrobe: the first scheme with its shadows gone blue, and snow for ground
def cold(h, to, k): return ''.join('%02x' % round(int(h[i:i + 2], 16) * (1 - k) + int(to[i:i + 2], 16) * k) for i in (0, 2, 4))
SCHEMES['W'] = {k: [cold(v[0], '1c2c80', .6), cold(v[1], '6a90e0', .18), v[2]] if isinstance(v, list) and len(v) == 3 else v for k, v in SCHEMES['A'].items()}
SCHEMES['W'].update({k: v.split() for k, v in dict(sky='080c30 122060 2a4698 5e8ad4 b8d8f4', moon='ffffff dceafc 9cb8e8', cloud='3a5cb0 1c3478', ridge='6c94d8 3c5ca8 1c2c64', fog='e8f4ff c0d8f8 90b0e8', ground='4c6cc8 a4c4f6 ffffff', ground2='3c5cb8 84a8ea dcecff', tree='081c40 14406c 2c7094', beam='180f38 3a2a64 6e58a0', metal='141c48 344a8c 7c9ce0', skin='7c6c9c e0b8b0 fff0e8', warn='ff2010 ff2010 ffffff').items()}); SCHEMES['W']['ink'] = '070a24'
# What the shrine is made of (make_shrine.py), and from moss on the houses and the farm (make_town.py). These come last in the list, because yard.gdshader draws no lines between one of them and the next: they're patches on the same stone.
SOFT = ['slate', 'sand', 'lichen', 'ivy', 'leaf', 'marble', 'concrete', 'habit', 'turf', 'moss', 'barn', 'shake', 'shingle', 'tar', 'zinc', 'straw']
for k, v in dict(A=dict(slate='2c2458 8078b4 d4ccec', sand='5c2c50 c08c84 f8d8b0', lichen='5c5c08 c4c01c f8f45c', ivy='0c3c34 1c7c3c 6cd050', leaf='5c1830 c4482c ff9048', marble='6c609c d8d0e8 ffffff', concrete='3c2c58 9c88a0 e8d4d4', habit='3c1c28 8c5034 d89858', turf='14483c 4c9c4c b4dc5c',
                        moss='0c3834 1c7458 58b878', barn='4c1030 9c2c40 d44c4c', shake='2c2038 6c5058 ac8c80', shingle='201c44 544c80 948cbc', tar='1c1838 443c64 80749c', zinc='3c3c74 8c9cc8 e4f0fc', straw='6c3c1c c89838 fce078'),
                 B=dict(slate='3c1c5c 9080b0 e8dcf4', sand='642c40 c89c80 ffe4b8', lichen='5c6c08 b8cc1c f4ff6c', ivy='1c3c2c 3c8c34 9cdc4c', leaf='5c1818 c4501c ffa03c', marble='80609c e4d4ec ffffff', concrete='482858 a488a4 f0d8dc', habit='3c1c20 90502c dc9c50', turf='3c1c60 7c5ca0 c8d068',
                        moss='142c44 2c6c5c 7cc070', barn='501028 a83438 e46448', shake='341c3c 78505c bc9078', shingle='24184c 5c4884 a08cc4', tar='201440 4c3868 8c74a4', zinc='44347c 9890cc f0ecfc', straw='70341c d49034 ffe470'),
                 C=dict(slate='1c2450 6888b0 d0ecf0', sand='3c3044 a09c80 f0ecc0', lichen='3c6008 a4c41c ecfc6c', ivy='0c3c20 1c8c3c 74e45c', leaf='54201c b8602c ffb454', marble='5c709c d0dcec ffffff', concrete='2c2c50 8490a0 dce4dc', habit='2c2024 785434 c8a058', turf='1c2c50 4c70a0 a4d088',
                        moss='08302c 147050 50c87c', barn='441830 90343c cc6050', shake='20203c 5c5860 a09c84', shingle='182048 44588c 84a4c8', tar='14183c 34486c 708cac', zinc='2c4078 78a8cc d8f8f8', straw='583c1c b89c38 f4e87c')).items(): SCHEMES[k].update({a: b.split() for a, b in v.items()})
SCHEMES['D'].update({a: SCHEMES['D'][b] for a, b in dict(slate='metal', sand='brick', lichen='pale', ivy='tree', leaf='tree', marble='pale', concrete='metal', habit='tree', turf='ground', moss='tree', barn='brick', shake='metal', shingle='metal', tar='ground', zinc='pale', straw='pale').items()})
def ashen(h): l = sum(int(h[i:i + 2], 16) * w for i, w in ((0, .3), (2, .59), (4, .11))); return ''.join('%02x' % min(255, round(l * m)) for m in (.98, .96, 1.04))
SCHEMES['E'].update({a: [ashen(h) for h in SCHEMES['A'][a]] for a in SOFT}); SCHEMES['W'].update({a: [cold(v[0], '1c2c80', .6), cold(v[1], '6a90e0', .18), v[2]] for a in SOFT for v in (SCHEMES['A'][a],)})
# Thursday (make_thursday.py), where they have put the lights out: the same things with most of their colour gone and something green in what's left, except what shines
def drained(h, k, keep=.34): c = [int(h[i:i + 2], 16) for i in (0, 2, 4)]; l = c[0] * .3 + c[1] * .59 + c[2] * .11; return ''.join('%02x' % max(0, min(255, round((l * t * (1 - keep) + v * keep) * k))) for v, t in zip(c, (.86, 1.04, .94)))
SCHEMES['T'] = {k: [drained(v[0], .5), drained(v[1], .74), drained(v[2], .9)] if isinstance(v, list) and len(v) == 3 else v for k, v in SCHEMES['A'].items()}
SCHEMES['T'].update({k: v.split() for k, v in dict(sky='060a10 0c1620 162a30 2a4644 567468', moon='e4e0b0 b4b080 78784c', cloud='1a2c32 0c161c', ridge='47665c 2a443f 15272a', fog='567468 3a5650 233a3a', glow='c8901c f4d450 fff6b8', glow2='2c5c54 6cc0a0 c8f0d4', bad='a01818 f03028 ffb098', odd='6c1c20 c03830 f08c68', gold='8c5c10 e0a828 fcea88', warn='ff2010 ff2010 ffffff', skin='6c5c60 c0a498 ece0cc', tree='07181a 143430 2c5c4c', turf='0c1c1c 26443a 587c54', moss='0a1c1c 1c4438 42745c').items()}); SCHEMES['T']['ink'] = '03070a'
# angle, distance, half its size outward, half across, height, what it is ---------------------------------------
PLATS = [('A', 20, 13.4, 2.4, 2.4, 2.0, 'cases'), ('B', 65, 14.0, 2.3, 2.3, 4.2, 'signal'), ('C', 110, 13.2, 2.4, 2.4, 6.0, 'tank'), ('D', 155, 13.8, 1.7, 3.2, 2.8, 'car'), ('E', 200, 13.4, 2.5, 2.3, 1.6, 'crates'), ('F', 245, 13.8, 2.1, 2.5, 3.6, 'shelter'), ('G', 290, 13.4, 1.7, 3.1, 5.5, 'cars'), ('H', 335, 14.0, 2.2, 2.2, 3.0, 'cases')]
RING, TOWER = (4.2, 7.2, .3), (3., 4.4); pol = lambda a, r: (r * math.cos(math.radians(a)), r * math.sin(math.radians(a)))
data = dict(ground=19., ring=dict(inner=RING[0], outer=RING[1], top=RING[2], turn=.34), tower=dict(r=TOWER[0], top=TOWER[1]), plats=[], movers=[], pads=[], lamps=[])
for n, a, r, hx, hy, top, k in PLATS: x, y = pol(a, r); data['plats'].append(dict(name=n, x=x, z=-y, yaw=a, hx=hx, hz=hy, top=top))
for a, lo, hi, ph in ((110, 4.6, 5.9, 0.), (290, 4.6, 5.4, .5)): p, q = pol(a, 4.9), pol(a, 9.0); data['movers'].append(dict(a=[p[0], lo, -p[1]], b=[q[0], hi, -q[1]], yaw=a, hx=1.35, hz=1.35, period=9., phase=ph))
for a, r in ((51, 10.1), (178, 10.6), (267, 10.2)): x, y = pol(a, r); data['pads'].append(dict(x=x, z=-y, r=1.15, top=.45, up=16.5))
# Underneath: a station across the yard, along v, and an escalator down to it, along u. u goes out from the middle at the angle U. All of it is in arena.json for the collision.
U = 357.5; FL, BED, CEIL = -6.2, -7.1, -1.0; SU0, SU1, SW = .6, 9.0, 8.2; TU0, TW = -3.4, 16.5; EU0, EU1, EW = 7.6, 16.6, 1.7; HU = 11.6; SLOPE = math.degrees(math.atan2(-FL, EU1 - EU0)); TR = (TU0 + SU0) / 2
data['under'] = dict(yaw=U, floor=FL, bed=BED, ceil=CEIL, s0=SU0, s1=SU1, sw=SW, t0=TU0, tw=TW, e0=EU0, e1=EU1, ew=EW, hole=HU, belt=1.7, blocks=[], lamps=[])
data['train'] = dict(period=29., speed=25., start=-120., end=90., gap=9.8, cars=3, long=9.3, u=TR, wide=1.45, high=3.7, rail=.14, mark=6.6, points=2.6, bend=4., side=-.45, tube=84.4, deck=168., joint=6.)
DK = 1.72; data['desk'] = dict(u=DK, w=0., half=.55, levers=[dict(id='halt', w=0.)])
class At:
    """Somewhere on the yard: x goes outward from the middle, y across."""
    def __init__(s, a, r): s.a = a; s.R = Matrix.Rotation(math.radians(a), 4, 'Z'); s.o = Vector((*pol(a, r), 0))
    def __call__(s, x, y, z): return tuple(s.o + s.R @ Vector((x, y, z)))
    def rot(s, t=0): return (0, 0, s.a + t)
def planks(s, p, hx, hy, top, along=False):
    n = int((hy if along else hx) * 2 / .55)
    for i in range(n):
        u = -1 + (2 * i + 1) / n
        s.box((2 * hx / n - .04, 2 * hy, .2) if not along else (2 * hx, 2 * hy / n - .04, .2), p(u * hx, 0, top - .1) if not along else p(0, u * hy, top - .1), 'plank' if i % 2 else 'plank2', .02, p.rot())
    s.box((2 * hx + .08, 2 * hy + .08, .16), p(0, 0, top - .27), 'beam', .03, p.rot())
# The ground ----------------------------------------------------------------------------------------------------
R = lambda a: 19.15 + .22 * math.sin(5 * a) + .14 * math.sin(11 * a + 1); s = Shape(); N = 56; s.prism([(R(i * math.tau / N) * math.cos(i * math.tau / N), -R(i * math.tau / N) * math.sin(i * math.tau / N)) for i in range(N)], .7, (0, 0, -.35), 'ground', .1, (90, 0, 0)); mk_(s, 'Ground'); s = Shape(); b = bmesh.new()
def in_mouth(vs): c = sum((v.co for v in vs), Vector()) / 4; a = math.radians(U); u = c.x * math.cos(a) + c.y * math.sin(a); return -4.9 < u < 2.1 and c.z < -2.4 and c.z > -7.5
rows = [[b.verts.new((R(i * math.tau / N) * k * random.uniform(.95, 1.04) * math.cos(i * math.tau / N), R(i * math.tau / N) * k * random.uniform(.95, 1.04) * math.sin(i * math.tau / N), z)) for i in range(N)] for k, z in ((.985, -.55), (.95, -2.2), (.8, -4.6), (.6, -8), (.5, -13))]
for p, q in zip(rows, rows[1:]):
    for i in range(N):
        f = (p[i], p[(i + 1) % N], q[(i + 1) % N], q[i])
        if not in_mouth(f): b.faces.new(f)
s._take(b, 'rock', (0, 0, 0), None, 0, 1); mk_(s, 'Cliff'); s = Shape()
for i in range(110): a, r = random.uniform(0, 360), random.uniform(8.2, 18.6); x, y = pol(a, r); z = (random.uniform(.15, .45), random.uniform(0, 90)); w = Vector((x, y)); e = (w.x * math.cos(math.radians(U)) + w.y * math.sin(math.radians(U)), -w.x * math.sin(math.radians(U)) + w.y * math.cos(math.radians(U))); (HU - .6 < e[0] and abs(e[1]) < EW + .6) or s.box((z[0], .18, .06), (x, y, .015), 'stone', .02, (0, 0, z[1]))
for a in (87, 132, 222, 312):
    p = At(a, 0)
    for r in np.arange(8.4, 19.2, .8): s.box((.34, 2.3, .07), p(r, 0, .02), 'beam', .02, p.rot())
    for o in (-.72, .72): s.box((11.0, .13, .1), p(13.6, o, .07), 'metal', .02, p.rot())
mk_(s, 'Rails')
# The turntable turns in the game -------------------------------------------------------------------------------
s = Shape(); n = 30
for i in range(n):
    a0, a1 = i * math.tau / n + .01, (i + 1) * math.tau / n - .01; b = bmesh.new(); f = b.faces.new([b.verts.new((r * math.cos(a), r * math.sin(a), .04)) for a, r in ((a0, RING[0] + .1), (a0, RING[1] - .1), (a1, RING[1] - .1), (a1, RING[0] + .1))]); g = bmesh.ops.extrude_face_region(b, geom=[f])
    for v in g['geom']:
        if isinstance(v, bmesh.types.BMVert): v.co.z = RING[2]
    s._take(b, 'hazard' if i % 5 == 0 else 'plank' if i % 2 else 'plank2', (0, 0, 0), None, .03, 1)
for r in (4.95, 6.45): s.ring(r, .06, (0, 0, RING[2] + .02), 'metal', seg=60, around=5)
mk_(s, 'Carousel'); s = Shape(); [s.ring(r, .13, (0, 0, RING[2] - .05), 'metal', seg=64, around=6) for r in RING[:2]]; s.cyl(4.2, .1, (0, 0, .01), 'pit', seg=40); mk_(s, 'Rim')
# The booking hall in the middle, with a hatch on every side ------------------------------------------------------
s = Shape(); T = TOWER[0]
for k in range(8):
    for i in range(16):
        a = (i + (k % 2) * .5) * 22.5
        if k < 4 and min(abs((a - c + 180) % 360 - 180) for c in (0, 90, 180, 270)) < 21: continue
        p = At(a, T - .3); s.box((.55, 1.1, .5), p(0, 0, .27 + k * .52), 'brick' if (i + k) % 3 else 'brick2', .05, p.rot())
s.cyl(T - .45, 4.1, (0, 0, 2.05), 'pit', seg=32, bevel=0); s.cyl(T + .06, .22, (0, 0, TOWER[1] - .3), 'roof', bevel=.04, seg=40)
for i in range(-5, 6): w = 2 * math.sqrt(max(0, T * T - (i * .54) ** 2)); s.box((.5, w, .18), (i * .54, 0, TOWER[1] - .1), 'plank' if i % 2 else 'plank2', .02)
for c in (0, 90, 180, 270):
    p = At(c, T); [s.box((.45, .28, 2.1), p(-.18, o, 1.05), 'metal', .04, p.rot()) for o in (-1.0, 1.0)]; s.box((.55, 2.5, .36), p(-.15, 0, 2.25), 'hazard', .05, p.rot()); s.box((.1, 1.7, 2.0), p(-.45, 0, 1.0), 'odd', 0, p.rot()); [s.box((.05, .27, 1.75 + .12 * (i % 2)), p(-.16, -.7 + i * .28, 1.16), 'door' if i % 2 else 'pit', .01, p.rot()) for i in range(6)]; s.box((1.4, 1.7, .1), p(.6, 0, .33), 'metal', .02, (0, 4, c))
s.cyl(.09, 4.2, (0, 0, TOWER[1] + 2.0), 'metal', seg=8, bevel=0); s.box((7.4, .3, 1.35), (0, 0, TOWER[1] + 3.9), 'beam', .06); s.box((7.1, .36, 1.1), (0, 0, TOWER[1] + 3.9), 'sign', .04)
for yaw, y in ((0, -.2), (180, .2)): s.text('LOST PROPERTY', .92, (0, y, TOWER[1] + 3.88), 'lamp', (90, 0, yaw), .03, 'C:/Windows/Fonts/ariblk.ttf')
mk_(s, 'Tower')
# What there is to climb -------------------------------------------------------------------------------------------
C = ['coral', 'mustard', 'navy', 'teal', 'plum']
def boxcar(s, p, hx, hy, z, h, c):
    s.box((2 * hx - .12, 2 * hy - .1, h - .55), p(0, 0, z + .45 + (h - .55) / 2), c, .05, p.rot()); [s.box((2 * hx, .14, h - .6), p(0, u, z + .45 + (h - .55) / 2), 'beam', .02, p.rot()) for u in np.linspace(-hy + .1, hy - .1, 7)]; s.box((2 * hx + .06, 1.7, h - 1.0), p(0, .2, z + .4 + (h - .9) / 2), 'door', .03, p.rot()); s.box((.08, .9, .5), p(-hx - .05, .2, z + h * .55), 'sign', .02, p.rot())
    s.box((2 * hx, 2 * hy, .24), p(0, 0, z + .36), 'metal', .04, p.rot())
    if z < 1: [s.cyl(.36, .26, p(u, v, .36), 'pit', rot=(90, 0, p.a + 90), seg=14, bevel=.03) for u in (-hx + .1, hx - .1) for v in (-hy + .7, -hy + 1.6, hy - 1.6, hy - .7)]
for n, a, r, hx, hy, top, kind in PLATS:
    s = Shape(); p = At(a, r)
    if kind in ('cases', 'crates'):
        z = 0.; k = 0; rows_ = max(1, round((top - .3) / .85)); h = (top - .3) / rows_
        for k in range(rows_):
            for u in (-.5, .5):
                if k % 2: suitcase(s, 2 * hy - .2, hx - .16, h - .06, p(u * hx, 0, k * h + h / 2), a + 90, C[(k * 2 + int(u + 1) + PLATS.index((n, a, r, hx, hy, top, kind))) % 5])
                else: suitcase(s, 2 * hx - .2, hy - .16, h - .06, p(0, u * hy, k * h + h / 2), a, C[(k * 2 + int(u + 1) + 2) % 5])
        planks(s, p, hx, hy, top)
    elif kind == 'signal':
        s.box((2 * hx - .5, 2 * hy - .5, 2.2), p(0, 0, 1.1), 'brick', .04, p.rot()); [s.box((2 * hx - .46, .6, .2), p(0, -1.6 + j * .8 + .3 * (k % 2), .35 + k * .5), 'brick2', .02, p.rot()) for k in range(4) for j in range(5)]; [s.box((.6, 2 * hy - .46, .2), p(-1.6 + j * .8 + .3 * (k % 2), 0, .35 + k * .5), 'brick2', .02, p.rot()) for k in range(4) for j in range(5)]
        s.box((2 * hx - .2, 2 * hy - .2, 1.6), p(0, 0, 3.0), 'wall', .05, p.rot()); s.box((2 * hx - .16, 2 * hy - 1.0, 1.0), p(0, 0, 3.05), 'window', .01, p.rot()); s.box((2 * hx - 1.0, 2 * hy - .16, 1.0), p(0, 0, 3.05), 'window', .01, p.rot())
        for u in (-1.2, -.4, .4, 1.2): s.box((2 * hx - .1, .12, 1.05), p(0, u, 3.05), 'wall', .01, p.rot()); s.box((.12, 2 * hy - .1, 1.05), p(u, 0, 3.05), 'wall', .01, p.rot())
        s.box((2 * hx + .1, 2 * hy + .1, .2), p(0, 0, top - .4), 'roof', .04, p.rot()); planks(s, p, hx, hy, top); s.cyl(.1, 7.4, p(hx + .4, hy - .3, 3.7), 'metal', seg=8, bevel=0); [s.box((.12, 1.7, .4), p(hx + .4, hy - 1.2, z), 'hazard', .02, (t, 0, a)) or s.ball(.22, p(hx + .4, hy - .3, z), c, seg=10) for z, c, t in ((7.0, 'lamp', 24), (5.9, 'eyebad', -8))]
    elif kind == 'tank':
        s.box((2 * hx - .4, 2 * hy - .4, 2.3), p(0, 0, 1.15), 'brick', .05, p.rot()); [s.box((2 * hx - .36, .7, .22), p(0, -1.7 + j * .85 + .3 * (k % 2), .35 + k * .52), 'brick2', .02, p.rot()) for k in range(4) for j in range(5)]; [s.box((.7, 2 * hy - .36, .22), p(-1.7 + j * .85 + .3 * (k % 2), 0, .35 + k * .52), 'brick2', .02, p.rot()) for k in range(4) for j in range(5)]
        s.cyl(hx - .12, 3.2, p(0, 0, 3.95), 'tank', seg=20, bevel=.05); [s.ring(hx - .1, .08, p(0, 0, z), 'metal', seg=24, around=5) for z in (2.7, 3.9, 5.1)]; planks(s, p, hx, hy, top)
    elif kind == 'car': boxcar(s, p, hx, hy, 0, top - .1, 'car1'); planks(s, p, hx, hy, top, True)
    elif kind == 'cars': boxcar(s, p, hx, hy, 0, 2.75, 'car2'); boxcar(s, p, hx, hy, 2.6, 2.75, 'car1'); planks(s, p, hx, hy, top, True)
    elif kind == 'shelter':
        s.box((2 * hx - .3, 2 * hy - .3, top - .5), p(0, 0, (top - .5) / 2), 'wall', .05, p.rot()); [s.box((2 * hx - .24, 2 * hy - .24, .07), p(0, 0, z), 'beam', 0, p.rot()) for z in np.arange(.5, top - .5, .5)]; s.box((2 * hx - .2, 1.1, 1.2), p(0, -1.2, 1.8), 'window', .01, p.rot()); s.box((2 * hx - .2, 1.1, 1.2), p(0, 1.2, 1.8), 'odd', .01, p.rot()); [s.box((2 * hx - .16, .1, 1.2), p(0, u, 1.8), 'beam', 0, p.rot()) for u in (-1.2, 1.2)]; [s.box((2 * hx - .16, 1.1, .1), p(0, u, 1.8), 'beam', 0, p.rot()) for u in (-1.2, 1.2)]
        s.box((2 * hx + .2, 2 * hy + .2, .26), p(0, 0, top - .42), 'roof', .05, p.rot()); planks(s, p, hx, hy, top)
    mk_(s, 'Plat' + n)
s = Shape()   # masts and the cables the cars hang on
for a, lo, hi, _ in ((110, 4.6, 5.9, 0), (290, 4.6, 5.4, 0)):
    p = At(a, 0); z = lambda r: lo + 1.85 + (hi - lo) * (r - 4.9) / 4.1; end = 11.0 if a == 110 else 11.8
    from mystery import _rod
    s._take(_rod(Vector(p(3.0, 0, z(3.0))), Vector(p(end, 0, z(end))), .05), 'black', (0, 0, 0), None, 0, 1); s.box((.2, .2, z(3.0) - 4.3), p(2.92, 0, (z(3.0) + 4.4) / 2), 'metal', .03, p.rot()); top = 6.0 if a == 110 else 5.5; s.box((.2, .2, z(end) - top + .1), p(end, 0, (z(end) + top) / 2), 'metal', .03, p.rot())
mk_(s, 'Cables'); s = Shape(); planks(s, At(0, 0), 1.35, 1.35, 0.)
for x in (-1.2, 1.2):
    for y in (-1.2, 1.2): s._take(_rod(Vector((x, y, 0)), Vector((0, 0, 1.75)), .045), 'metal', (0, 0, 0), None, 0, 1)
s.box((.5, .3, .32), (0, 0, 1.78), 'hazard', .04); mk_(s, 'Trolley'); s = Shape(); s.ball(1.05, (0, 0, .16), 'cream', (1.1, 1.1, .34), seg=18); s.box((.42, 2.2, .08), (0, 0, .46), 'coral', .03); s.ball(.2, (1.0, 0, .3), 'coral', seg=8); mk_(s, 'Pad')
s = Shape()
for a in (52, 87.5, 132, 178, 222.5, 267, 312.5, 357):   # the first stands aside for the hill
    a += 7 if a == 357 else 0; p = At(a + 4, 18.45); s.cyl(.09, 3.5, p(0, 0, 1.75), 'metal', seg=8, bevel=0); s.box((.55, .55, .65), p(0, 0, 3.75), 'lamp', .05); s.box((.75, .75, .15), p(0, 0, 4.15), 'metal', .03, top=(.5, .5)); x, y, _ = p(0, 0, 0); data['lamps'].append([x, 3.6, -y])
mk_(s, 'Lamps')
# The hole in the ground, and what is down there ----------------------------------------------------------------------------------------
def cut(name, size, loc, rot):
    o = bpy.data.objects[name]; me = bpy.data.meshes.new('cutter'); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); b.transform(Matrix.Translation(loc) @ turn(rot) @ Matrix.Diagonal((*size, 1))); b.to_mesh(me); b.free(); c = bpy.data.objects.new('cutter', me); bpy.context.collection.objects.link(c)
    m = o.modifiers.new('cut', 'BOOLEAN'); m.operation = 'DIFFERENCE'; m.object = c; m.solver = 'EXACT'; bpy.context.view_layer.update(); n = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); o.modifiers.remove(m); o.data = n; bpy.data.objects.remove(c)
Q = At(U, 0); cut('Ground', (EU1 - HU, 2 * EW, 3), Q((EU1 + HU) / 2, 0, -.4), Q.rot()); tilt = (0, -SLOPE, U); long = math.hypot(EU1 - EU0, FL); mid = lambda v, up: Q((EU0 + EU1) / 2 - math.sin(math.radians(SLOPE)) * up, v, FL / 2 + math.cos(math.radians(SLOPE)) * up); ramp = lambda u: FL + (u - EU0) * -FL / (EU1 - EU0)
s = Shape()   # the platform, its tiles, and the bed of the track
for i in range(9):
    for j in range(17): u0 = SU0 + .45 + i * .93; s.box((.9, .93, .12), Q(u0 + .02, -SW + .48 + j * .965, FL - .06), 'stone' if (i + j) % 2 else 'metal', .015, Q.rot())
s.box((SU1 - SU0 + .6, 2 * SW + .6, .9), Q((SU0 + SU1) / 2 + .3, 0, FL - .52), 'beam', .03, Q.rot()); s.box((.34, 2 * SW, .13), Q(SU0 + .18, 0, FL - .055), 'hazard', .02, Q.rot()); s.box((.12, 2 * SW, .5), Q(SU0 - .02, 0, FL - .34), 'brick2', .02, Q.rot())
s.box((SU0 - TU0 + .4, 2 * TW, .4), Q(TR, 0, BED - .25), 'pit', .02, Q.rot())
for k in range(41): s.box((2.5, .36, .1), Q(TR, -TW + .4 + k * .8, BED - .02), 'beam', .02, Q.rot())
for o in (-.72, .72): s.box((.13, 2 * TW + 7, .13), Q(TR + o, 0, BED + .08), 'metal', .02, Q.rot())
mk_(s, 'Platform'); s = Shape()   # tiled walls, with a band round them; brick in the tunnel
H = CEIL - BED; zc = (CEIL + BED) / 2
s.box((.3, 2 * SW, H), Q(TU0 - .15, 0, zc), 'wall', .02, Q.rot())
for v in (-1, 1): s.box((SU1 - SU0 + .6, .3, CEIL - FL), Q((SU0 + SU1) / 2, v * (SW + .15), (CEIL + FL) / 2), 'wall', .02, Q.rot()); s.box((.3, SW - EW, CEIL - FL), Q(SU1 + .15, v * (SW + EW) / 2, (CEIL + FL) / 2), 'wall', .02, Q.rot())
for z, h, c in ((FL + .55, 1.1, 'teal'), (FL + 1.2, .12, 'cream'), (CEIL - .55, .3, 'cream')):
    s.box((.1, 2 * SW, h), Q(TU0 + .04, 0, z), c, .02, Q.rot())
    for v in (-1, 1): s.box((SU1 - SU0, .1, h), Q((SU0 + SU1) / 2, v * (SW - .04), z), c, .02, Q.rot()); s.box((.1, SW - EW - .02, h), Q(SU1 - .04, v * (SW + EW) / 2, z), c, .02, Q.rot())
for v in (-1, 1):   # the tunnel, and its mouth in the cliff
    L = TW - SW; c = v * (SW + TW) / 2
    for u, w in ((TU0 - .2, .4), (SU0 + .2, .4)): s.box((w, L, H), Q(u, c, zc), 'brick', .02, Q.rot()); [s.box((.5, .7, .24), Q(u, v * (SW + .6 + k * 1.05 + .5 * (r % 2)), BED + .4 + r * .62), 'brick2', .02, Q.rot()) for k in range(7) for r in range(9)]
    s.box((SU0 - TU0 + .8, L, .4), Q(TR, c, CEIL - .1), 'brick2', .02, Q.rot())
    for k in range(4): s.box((SU0 - TU0, .3, .3), Q(TR, v * (SW + 1 + k * 2.1), CEIL - .42), 'metal', .03, Q.rot())
    for u in (TU0 - .75, SU0 + .75): s.box((1.5, 1.6, 7.4), Q(u, v * (TW - .5), BED + 2.4), 'brick', .06, Q.rot()); s.box((1.7, 1.8, .4), Q(u, v * (TW - .5), BED + 6.0), 'wall', .06, Q.rot())
    s.box((SU0 - TU0 + 1.2, 1.5, .5), Q(TR, v * (TW - .5), CEIL - .2), 'brick', .06, Q.rot()); s.box((SU0 - TU0 + 3.4, 1.8, .22), Q(TR, v * (TW - .5), CEIL + .12), 'wall', .04, Q.rot()); s.box((SU0 - TU0 + 3.2, 1.4, 2.4), Q(TR, v * (TW - .4), BED - 1.4), 'brick2', .06, Q.rot())
s.box((SU1 - TU0 + .4, 2 * SW + .4, .3), Q((SU1 + TU0) / 2, 0, CEIL + .13), 'beam', .02, Q.rot())
for k in range(9): s.box((SU1 - TU0, .26, .26), Q((SU1 + TU0) / 2, -SW + 1 + k * 1.8, CEIL - .1), 'metal', .03, Q.rot())
for v in (-1, 1):   # the shaft
    s.box((EU1 - SU1 + .1, .3, -FL + .2), Q((SU1 + EU1) / 2 + .05, v * (EW + .15), FL / 2 - .1), 'wall', .02, Q.rot())
    for k in range(7): u = SU1 + .7 + k * 1.02; s.box((.72, .06, .95), Q(u, v * (EW - .02), ramp(u) + 1.75), 'metal', .02, Q.rot()); s.box((.6, .08, .82), Q(u, v * (EW - .03), ramp(u) + 1.75), ('sign', 'coral', 'plum', 'teal', 'mustard', 'navy', 'odd')[(k * 3 + (v > 0)) % 7], .01, Q.rot()); s.box((.4, .1, .1), Q(u, v * (EW - .03), ramp(u) + 1.55 + .1 * (k % 3)), 'cream', .01, Q.rot())
s.box((HU - SU1, 2 * EW + .4, .3), Q((HU + SU1) / 2, 0, CEIL + .13), 'beam', .02, Q.rot()); s.box((long, 2 * EW, .5), mid(0, -.55), 'dark' if 0 else 'pit', .02, tilt)
s.text('TUESDAY', 1.15, Q(TU0 + .16, 0, FL + 2.35), 'lamp', (90, 0, U + 90), .03, 'C:/Windows/Fonts/ariblk.ttf'); s.box((.08, 6.4, 1.5), Q(TU0 + .08, 0, FL + 2.35), 'sign', .03, Q.rot()); s.box((.06, 6.7, 1.8), Q(TU0 + .05, 0, FL + 2.35), 'cream', .03, Q.rot())
for k, (v, c) in enumerate(((-6.3, 'coral'), (-4.4, 'mustard'), (4.4, 'plum'), (6.3, 'teal'))): s.box((.06, 1.35, 1.9), Q(TU0 + .06, v, FL + 2.3), 'black', .02, Q.rot()); s.box((.08, 1.2, 1.75), Q(TU0 + .07, v, FL + 2.3), c, .01, Q.rot()); s.ball(.34, Q(TU0 + .1, v, FL + 2.5), 'cream', (.2, 1, 1 if k % 2 else .6), Q.rot(), 12); s.box((.1, .9, .14), Q(TU0 + .08, v, FL + 1.75), 'cream', .01, Q.rot())
def block(u, v, hu, hv, z0, z1): data['under']['blocks'].append([u, -v, hu, hv, z0, z1])
for v in (-5.2, 4.9):   # benches, a machine for tickets, and what somebody left
    s.box((.62, 2.4, .12), Q(8.55, v, FL + .52), 'plank', .03, Q.rot()); s.box((.12, 2.4, .7), Q(8.86, v, FL + .95), 'plank2', .03, Q.rot()); [s.box((.55, .12, .5), Q(8.55, v + o, FL + .25), 'metal', .03, Q.rot()) for o in (-.9, .9)]; block(8.6, v, .4, 1.2, FL, FL + .58)
s.box((.8, 1.1, 2.1), Q(8.5, -2.7, FL + 1.05), 'coral', .08, Q.rot()); s.box((.1, .7, .6), Q(8.08, -2.7, FL + 1.5), 'booth', .02, Q.rot()); s.box((.1, .5, .16), Q(8.07, -2.7, FL + .8), 'black', .02, Q.rot()); s.box((.84, 1.14, .2), Q(8.5, -2.7, FL + 2.05), 'hazard', .04, Q.rot()); block(8.5, -2.7, .45, .6, FL, FL + 2.1)
suitcase(s, 1.2, .8, .5, Q(8.3, 7.3, FL + .25), U + 80, 'plum'); suitcase(s, 1.0, .7, .42, Q(8.35, 7.25, FL + .71), U + 97, 'mustard'); block(8.3, 7.3, .5, .65, FL, FL + .92)
mk_(s, 'Station'); s = Shape()   # the escalator: what stands still of it
s.box((long + .3, .2, .5), mid(0, .2), 'metal', .04, tilt); s.box((long + .3, .26, .1), mid(0, .92), 'black', .04, tilt); [s.box((.09, .12, .5), Q(u, 0, ramp(u) + .8), 'metal', .02, Q.rot()) for u in np.arange(EU0 + .4, EU1, 1.3)]
for v in (-1, 1): s.box((long + .3, .1, .55), mid(v * (EW - .05), .2), 'metal', .03, tilt); s.box((long + .3, .2, .1), mid(v * (EW - .1), .92), 'black', .04, tilt)
s.box((.9, 2 * EW, .1), Q(EU1 + .42, 0, .05), 'metal', .02, Q.rot()); s.box((.14, 2 * EW, .11), Q(EU1 + .02, 0, .052), 'hazard', .02, Q.rot()); s.box((.8, 2 * EW, .06), Q(EU0 - .42, 0, FL + .012), 'metal', .02, Q.rot()); s.box((.14, 2 * EW, .07), Q(EU0 - .02, 0, FL + .015), 'hazard', .02, Q.rot())
for v in (-1, 1):   # a wall to lean on round the hole, and a sign over the way in
    s.box((EU1 - HU + .3, .24, .75), Q((EU1 + HU) / 2, v * (EW + .22), .36), 'brick', .05, Q.rot()); s.box((EU1 - HU + .4, .34, .14), Q((EU1 + HU) / 2, v * (EW + .22), .78), 'wall', .04, Q.rot()); s.box((.3, .3, 3.2), Q(EU1 + .1, v * (EW + .25), 1.6), 'metal', .05, Q.rot())
s.box((.24, 2 * EW + .7, .75), Q(HU - .1, 0, .36), 'brick', .05, Q.rot()); s.box((.34, 2 * EW + .8, .14), Q(HU - .1, 0, .78), 'wall', .04, Q.rot()); s.box((.34, 4.3, .95), Q(EU1 + .1, 0, 3.3), 'beam', .06, Q.rot()); s.box((.4, 4.1, .75), Q(EU1 + .1, 0, 3.3), 'sign', .04, Q.rot())
for yaw, o in ((90, .22), (-90, -.22)): s.text('TRAINS', .62, Q(EU1 + .1 + o, 0, 3.28), 'lamp', (90, 0, U + yaw), .03, 'C:/Windows/Fonts/ariblk.ttf')
mk_(s, 'Escalator'); s = Shape()
for z, w, e in ((0, EU1, 1), (FL, EU0, -1)):   # where the handrails level out and turn down, above and below
    r = EU1 - .4 if e > 0 else EU0 - .65; h = z + (.842 if e > 0 else .672)
    for v in (-(EW - .1), 0, EW - .1): s.box((.95, .2, .1), Q(r + e * .45, v, h), 'black', .04, Q.rot()); s.cyl(.17, .2, Q(r + e * .9, v, h - .12), 'black', rot=(90, 0, U), seg=14, bevel=.02); s.box((.9, .1, h - z - .04), Q(r + e * .4, v, (h + z) / 2 - .02), 'metal', .03, Q.rot())
mk_(s, 'Newels')
# One step. Arena puts as many as it takes on their way (steps() in arena.gd): they come out of the floor below and go in under the plate above.
s = Shape(); s.box((.5, 1.44, .34), Q(EU0 + .25, 0, -.17), 'metal', .01, Q.rot()); s.box((.06, 1.44, .05), Q(EU0 + .03, 0, -.01), 'hazard', .005, Q.rot()); [s.box((.42, .03, .03), Q(EU0 + .27, -.6 + k * .2, .005), 'steeldark', 0, Q.rot()) for k in range(7)]; s.at('Step', Q(EU0, 0, 0))
s = Shape()   # the line goes on: over the valley on one side, and into the rock under the office on the other
for a, b_ in ((-168, -TW + .3), (TW - .3, 80)): s.box((4.6, b_ - a, .5), Q(TR, (a + b_) / 2, BED - .3), 'brick2', .03, Q.rot()); [s.box((.3, b_ - a, .7), Q(TR + o, (a + b_) / 2, BED + .1), 'brick', .03, Q.rot()) for o in (-2.3, 2.3)]; [s.box((.13, b_ - a, .13), Q(TR + o, (a + b_) / 2, BED + .08), 'metal', 0, Q.rot()) for o in (-.72, .72)]
for k in range(10): v = -26 - k * 14; s.box((3.4, 1.7, 22), Q(TR, v, BED - 11.4), 'brick', .05, Q.rot()); s.prism([(-3.4, 0), (3.4, 0), (2.2, 1.3), (0, 1.9), (-2.2, 1.3)], 3.2, Q(TR, v, BED - 2.4), 'brick2', .05, (0, 0, U + 90))
mk_(s, 'Viaduct'); s = Shape()   # the way under the office, with a lamp every so often to see how fast it goes; it ends in the dark
TE, M0, M1 = data['train']['tube'], 56.4, 74.6   # where the tunnel comes out again on to the high line (make_line.py), and Monday, which opens off it
for u, a, b_ in ((TU0 - .2, TW, TE), (SU0 + .2, TW, M0), (SU0 + .2, M1, TE)): s.box((.4, b_ - a, CEIL - BED + .6), Q(u, (a + b_) / 2, (CEIL + BED) / 2), 'brick', 0, Q.rot())
s.box((.4, M1 - M0, FL - BED), Q(SU0 + .2, (M0 + M1) / 2, (FL + BED) / 2 - .02), 'brick', 0, Q.rot()); s.box((SU0 - TU0 + .8, TE - TW, .4), Q(TR, (TE + TW) / 2, CEIL + .1), 'brick2', 0, Q.rot())
for k in range(20): v = TW + .6 + k * 3.5; [s.box((.24, .4, CEIL - BED), Q(u, v, (CEIL + BED) / 2), 'brick2' if k % 2 else 'metal', 0, Q.rot()) for u in (TU0 + .08, SU0 - .08) if u < 0 or not M0 - .3 < v < M1 + .3]; s.box((SU0 - TU0, .4, .26), Q(TR, v, CEIL - .2), 'brick2' if k % 2 else 'metal', 0, Q.rot()); s.box((2.5, .36, .1), Q(TR, v + 1.2, BED - .02), 'beam', 0, Q.rot())
for k in range(9): v = TW + 4 + k * 7; u = SU0 - .16 if k % 2 and not M0 - .5 < v < M1 + .5 else TU0 + .16; s.box((.12, .5, .3), Q(u, v, BED + 3.6), 'metal', 0, Q.rot()); s.ball(.17, Q(u + (-.1 if k % 2 else .1), v, BED + 3.6), 'lamp', seg=8)
mk_(s, 'Tube'); s = Shape(); s.cyl(15.6, .6, (0, 66, .5), 'tree', seg=12, bevel=0); r_ = random.Random(9); [fir(s, u, 66 + v, .7, r_.uniform(7, 12), r_.uniform(2, 3)) for u, v in (pol(r_.uniform(0, 360), r_.uniform(2, 13)) for _ in range(9))]; mk_(s, 'HillTop'); s = Shape(); s.cyl(17, 18, (0, 66, -8.6), 'rock', r2=15.5, seg=12, bevel=0); mk_(s, 'Hill'); cut('Hill', (4.9, 44, 7.3), Q(TR, 66.2, -4.35), Q.rot()); cut('Hill', (7.4, 18.9, 6.4), Q(4., (M0 + M1) / 2, -3.9), Q.rot()); s = Shape()
# The points: the way that branches off runs so close beside the other that both fit into the same tunnel
PT, BD, SD = 2.6, 4., -.45; bend = lambda v: SD * max(0, min(1, (v - PT) / BD)) ** 2 * (3 - 2 * max(0, min(1, (v - PT) / BD)))
for o in (-.72, .72):
    for i in range(10): a, b_ = PT + 1.6 + i * .24, PT + 1.6 + (i + 1) * .24; s._take(_rod(Vector(Q(TR + o + bend(a), a, BED + .09)), Vector(Q(TR + o + bend(b_), b_, BED + .09)), .06), 'metal', (0, 0, 0), None, 0, 1)
    s.box((.13, 80 - PT - BD, .13), Q(TR + o + SD, (80 + PT + BD) / 2, BED + .085), 'metal', 0, Q.rot())
s.box((.5, .8, .34), Q(TR + 1.35, PT + .5, BED + .16), 'mustard', .04, Q.rot()); s.box((.52, .82, .08), Q(TR + 1.35, PT + .5, BED + .34), 'black', .02, Q.rot())
for k in range(5): s.box((2.0, .12, .06), Q(TR - .2, PT + .1 + k * .5, BED + .05), 'steeldark', 0, Q.rot())
mk_(s, 'Branch'); s = Shape()
for o, side in ((-.72, 1), (.72, -1)):   # the two tongues, which slide
    s.prism([(-.055, 0), (.055, 0), (.04, .13), (-.04, .13)], 2.0, Q(TR + o + side * .15, PT + 1.0, BED + .06), 'steel', .01, Q.rot()); s.box((.2, .34, .15), Q(TR + o + side * .15, PT + .14, BED + .13), 'hazard', .02, Q.rot())
s.box((1.35, .09, .07), Q(TR + .04, PT + .3, BED + .06), 'coral', .01, Q.rot()); s.box((.9, .06, .06), Q(TR + .95, PT + .45, BED + .1), 'steeldark', .01, Q.rot()); s.at('Tongues', Q(TR, PT, BED))
# The frame with the lever that stops the train. Whoever works it looks across the track. The other two are in the cab.
s = Shape(); s.box((.62, 1.2, .16), Q(DK, 0, FL + .06), 'metal', .03, Q.rot()); s.box((.42, 1.0, .5), Q(DK, 0, FL + .36), 'beam', .05, Q.rot()); s.box((.5, 1.1, .1), Q(DK, 0, FL + .62), 'steeldark', .03, Q.rot()); s.box((.1, .9, .34), Q(DK + .22, 0, FL + .36), 'sign', .02, Q.rot())
for v, c, w in ((0, 'coral', 'STOP'),):
    s.text(w, .2, Q(DK + .28, v, FL + .36), 'lamp', (90, 0, U + 90), .015, 'C:/Windows/Fonts/ariblk.ttf')
    for d in (-.13, .13): s.prism([(-.3, 0), (.3, 0), (.24, .14), (0, .2), (-.24, .14)], .035, Q(DK, v + d, FL + .66), 'brass', .01, Q.rot())
for v in (-.5, .5): s.cyl(.05, 1.0, Q(DK, v, FL + 1.1), 'metal', seg=8, bevel=0); s.ball(.1, Q(DK, v, FL + 1.62), 'lamp', seg=8)
mk_(s, 'Desk')
for n, v, c in (('halt', 0, 'coral'),):
    s = Shape(); s.box((.09, .1, 1.05), Q(DK, v, FL + 1.12), 'steel', .02, Q.rot()); s.box((.13, .14, .42), Q(DK, v, FL + 1.52), c, .04, Q.rot()); s.ball(.12, Q(DK, v, FL + 1.78), c, seg=12); s.box((.04, .05, .5), Q(DK + .1, v, FL + 1.35), 'brass', .01, Q.rot()); s.at('Lever_' + n, Q(DK, v, FL + .62))
# The arm that tells the train: up for stop
s = Shape(); x_ = SU0 + .28; s.box((.16, .16, 1.75), Q(x_, 3.9, CEIL - .9), 'beam', .03, Q.rot()); s.box((.3, .3, .1), Q(x_, 3.9, CEIL - .06), 'metal', .02, Q.rot()); s.box((.24, .22, .62), Q(x_ + .16, 3.86, CEIL - 1.5), 'black', .04, Q.rot()); mk_(s, 'Mast')
s = Shape(); s.box((1.15, .07, .26), Q(x_ + .66, 3.78, CEIL - .62), 'coral', .02, Q.rot()); s.box((.14, .08, .27), Q(x_ + 1.0, 3.775, CEIL - .62), 'cream', .01, Q.rot()); s.ball(.1, Q(x_, 3.76, CEIL - .62), 'brass', seg=8); s.at('Arm', Q(x_, 3.8, CEIL - .62))
for n, k, z in (('SigStop', 'eyebad', CEIL - 1.36), ('SigGo', 'sky', CEIL - 1.64)): s = Shape(); s.ball(.12, Q(x_ + .16, 3.74, z), k, seg=10); s.at(n, Q(x_ + .16, 3.74, z))
def wagon(front):
    """The engine has its cab in front, and it is open, so that whoever drives can be seen. FZ is the floor, level with the platform."""
    s = Shape(); c = 'car2' if front else 'car1'; W = 2.7; L = 9.3; FZ = .76; y0, y1 = -L / 2, 1.1 if front else L / 2; m, l = (y0 + y1) / 2, y1 - y0; name = 'Engine' if front else 'Wagon'; late = []
    if not front: s.box((W, l, 1.5), (0, m, 1.35), c, .08); s.box((W - .1, l - .1, 1.25), (0, m, 2.6), 'wall', .06); s.box((W + .1, l + .04, .14), (0, m, 2.05), 'cream', .03); s.box((W + .16, l + .1, .26), (0, m, 3.3), 'roof', .1); s.box((W - .7, l - .8, .22), (0, m, 3.5), 'roof2', .08)
    else:   # the motor under a low hood, so that whoever drives can be seen from behind
        s.box((2.3, 5.2, 1.25), (0, -1.8, 1.335), c, .16); s.box((W, 5.55, .5), (0, -1.85, .52), c, .06); s.box((2.36, 5.0, .1), (0, -1.8, 1.05), 'cream', .02); s.box((1.1, 4.2, .1), (0, -1.9, 1.96), 'roof2', .04); s.box((2.0, .06, .5), (0, .82, 1.45), 'booth', .02)
        for k in range(9): [s.box((.06, .22, .5), (x * 1.15, -3.8 + k * .5, 1.5), 'booth', .01) for x in (-1, 1)]; s.box((.8, .09, .06), (0, -3.4 + k * .42, 2.02), 'black', .01)
        s.cyl(.2, .75, (0, -3.75, 2.35), 'metal', r2=.17, seg=12); s.cyl(.17, .3, (0, -3.75, 2.8), 'brass', r2=.3, seg=12, bevel=.02); [s.box((.5, .34, .06), (x * .75, .3 - k, 1.985), 'hazard', .01) for x in (-1, 1) for k in (0, 3.9)]
    s.box((W - .3, L - .3, .5), (0, 0, .45), 'pit', .05)
    for y in (-L / 2 - .12, L / 2 + .1) if not front else (-L / 2 - .12,): s.box((.3, .3, .2), (0, y, .5), 'metal', .03); s.cyl(.17, .1, (-.6, y, .52), 'steel', rot=(90, 0, 0), seg=10); s.cyl(.17, .1, (.6, y, .52), 'steel', rot=(90, 0, 0), seg=10)
    for x in (-1, 1):
        for k in range(0 if front else 6):
            y = -3.7 + k * 1.48; s.box((.06, 1.02, .82), (x * (W / 2 - .03), y, 2.62), 'booth', .02)
            if (k * 5 + (x > 0) + front) % 3 == 0: late.append((x, y, k))   # somebody, in a hat
        [s.cyl(.42, .16, (x * .95, y, .42), 'steel', rot=(0, 90, 0), seg=14) for y in (-3.4, -2.3, 2.3, 3.4)]
    if front:
        cy, cl = (1.1 + L / 2) / 2, L / 2 - 1.1; s.box((W, cl, .16), (0, cy, FZ - .08), 'plank', .02); [s.box((W - .1, .03, .02), (0, 1.35 + k * .36, FZ + .005), 'wooddark', 0) for k in range(9)]
        s.box((W, .14, 1.0), (0, L / 2 - .07, FZ + .5), c, .05); s.box((W + .08, .2, .1), (0, L / 2 - .07, FZ + 1.02), 'cream', .03); s.box((.12, cl, .92), (-W / 2 + .06, cy, FZ + .46), c, .04); s.box((.18, cl, .1), (-W / 2 + .06, cy, FZ + .95), 'cream', .03)
        for ya, yb in ((1.1, 1.9), (3.72, L / 2)): s.box((.12, yb - ya, .92), (W / 2 - .06, (ya + yb) / 2, FZ + .46), c, .04); s.box((.18, yb - ya, .1), (W / 2 - .06, (ya + yb) / 2, FZ + .95), 'cream', .03)
        s.box((.5, 1.84, .1), (W / 2 + .2, 2.81, FZ - .06), 'metal', .02); s.box((.08, 1.84, .11), (W / 2 + .42, 2.81, FZ - .055), 'hazard', .01)
        s.ball(.32, (0, L / 2 + .03, 1.12), 'lamp', (1, .5, 1), seg=14); s.ring(.34, .07, (0, L / 2 + .03, 1.12), 'hazard', (90, 0, 0), 16, 6); s.box((1.4, .06, .34), (0, L / 2 + .01, 1.6), 'black', .02); s.text('11:40', .32, (0, L / 2 + .06, 1.6), 'lamp', (90, 0, 180), .02, 'C:/Windows/Fonts/ariblk.ttf'); [s.prism([(-.16, 0), (.16, 0), (.1, .7), (-.1, .7)], .5, (-1.0 + k * .4, L / 2 + .2, .12), 'hazard', .02, (-24, 0, 0)) for k in range(6)]
        s.box((.46, .62, .86), (-.72, 4.02, FZ + .43), 'booth', .05); s.box((.52, .7, .08), (-.72, 4.02, FZ + .88), 'brass', .02)   # the stand with the dead man's handle on it
        for d in (-.12, .12): s.prism([(-.32, 0), (.32, 0), (.27, .12), (0, .19), (-.27, .12)], .035, (-.72 + d, 4.02, FZ + .92), 'steel', .01, (0, 0, 90))
        s.box((.3, 1.4, .78), (-1.14, 2.25, FZ + .39), 'booth', .04); s.box((.36, 1.48, .08), (-1.14, 2.25, FZ + .8), 'brass', .02)   # and along the side the two levers for which way round and how fast
        for y, w in ((2.65, 'ROUTE'), (1.85, 'SPEED')): s.box((.03, .6, .2), (-.985, y, FZ + .6), 'sign', .01); s.text(w, .15, (-.965, y, FZ + .6), 'lamp', (90, 0, 90), .012, 'C:/Windows/Fonts/ariblk.ttf'); [s.prism([(-.24, 0), (.24, 0), (.2, .1), (0, .15), (-.2, .1)], .03, (-1.14 + d, y, FZ + .83), 'steel', .01, (0, 0, 90)) for d in (-.1, .1)]
        s.box((.7, .1, .7), (.35, 4.42, FZ + 1.16), 'booth', .05, (-24, 0, 0)); s.cyl(.3, .06, (.35, 4.35, FZ + 1.2), 'cream', rot=(66, 0, 0), seg=18, bevel=0); s.ring(.31, .035, (.35, 4.33, FZ + 1.21), 'brass', (66, 0, 0), 18, 6)   # how fast
        s.cyl(.045, 1.7, (1.1, 4.4, FZ + 1.4), 'metal', seg=8, bevel=0); s.box((.7, .07, .07), (.8, 4.4, FZ + 2.2), 'metal', .01); s.cyl(.12, .3, (1.1, 4.4, FZ + 2.4), 'brass', r2=.2, seg=10, bevel=0)
    root = s.at(name)
    for i, (x, y, k) in enumerate(late): h = Shape(); X = x * (W / 2 + .01); h.box((.04, .42, .3), (X, y + .1, 2.32), 'black', .02); h.ball(.2, (X, y + .1, 2.55), 'black', (.12, 1, 1.1), seg=10); h.box((.04, .62, .07), (X, y + .1, 2.74), 'black', 0); h.box((.04, .36, .2), (X, y + .1, 2.83), 'black', 0); h.at('SpRider_%s%d_0' % ('e' if front else 'w', i), (X, y + .1, 2.2), root)
    for x in (-.35, .35): chain('Cord', '%s%d' % ('ec' if front else 'wc', x > 0), [(x, -L / 2 - .1 - k * .05, .46 - k * .14) for k in range(4)], root, 'steeldark', .05, .05)   # the chains between the cars
    if not front: h = Shape(); h.cyl(.02, .34, (.95, -L / 2 - .16, 2.75), 'black', seg=5, bevel=0); h.box((.2, .2, .26), (.95, -L / 2 - .16, 2.48), 'coral', .03); h.ball(.09, (.95, -L / 2 - .26, 2.48), 'eyebad', seg=8); h.at('SpLamp_%s_0' % ('el' if front else 'wl'), (.95, -L / 2 - .16, 2.92), root)
    if front:
        for n, y, k in (('points', 2.65, 'teal'), ('pace', 1.85, 'mustard')): h = Shape(); h.box((.08, .09, .56), (-1.14, y, FZ + 1.1), 'steel', .02); h.box((.13, .13, .3), (-1.14, y, FZ + 1.36), k, .04); h.ball(.12, (-1.14, y, FZ + 1.56), k, seg=12); h.at('Lever_' + n, (-1.14, y, FZ + .84), root)
        h = Shape(); h.box((.08, .09, .62), (-.72, 4.02, FZ + 1.3), 'steel', .02); h.ball(.15, (-.72, 4.02, FZ + 1.68), 'red', seg=12); h.box((.14, .05, .05), (-.72, 4.02, FZ + 1.46), 'brass', .01); h.at('Handle', (-.72, 4.02, FZ + .98), root)
        h = Shape(); h.box((.035, .03, .25), (.35, 4.29, FZ + 1.32), 'red', .005, (-24, 0, 0)); h.ball(.05, (.35, 4.3, FZ + 1.21), 'black', seg=8); h.at('Needle', (.35, 4.3, FZ + 1.21), root)
        h = Shape(); [h.box((.05, .06, .74), (W / 2 + .06, 1.98 + k * .28, FZ + .42), 'steel', .01) for k in range(7)]; [h.box((.06, 1.76, .08), (W / 2 + .06, 2.81, FZ + z), 'hazard', .01) for z in (.1, .78)]; h.at('Gate', (W / 2 + .06, 2.81, FZ + .4), root)
        chain('Cord', 'horn', [(.5, 4.4, FZ + 2.17 - k * .16) for k in range(5)], root, 'brass', .04, .04, 1., lambda q, b: q.ring(.09, .025, (b[0], b[1], b[2] - .08), 'coral', (90, 0, 0), 12, 6))
wagon(True); wagon(False)
# Two pairs of steamer trunks that share one inside. They stand open towards +Y, with the opening at 0 -------------------------------------
W, HI, D = 1.0, 2.5, .72
for name, c, trim, inner in (('TrunkP', 'plum', 'brass', 'booth'), ('TrunkT', 'coral', 'brass', 'odd')):
    s = Shape(); s.box((2 * W + .5, .16, HI + .5), (0, -D, HI / 2 + .12), c, .05)
    for x in (-1, 1): s.box((.24, D, HI + .5), (x * (W + .13), -D / 2, HI / 2 + .12), c, .05); s.box((.07, .1, HI), (x * (W - .02), -.03, HI / 2 + .12), inner, .01); s.box((.27, D + .06, .16), (x * (W + .13), -D / 2, HI * .3), 'leatherdark', .02); s.box((.27, D + .06, .16), (x * (W + .13), -D / 2, HI * .82), 'leatherdark', .02)
    for z in (-.0, HI + .25): s.box((2 * W + .5, D, .24), (0, -D / 2, z), c, .05)
    for z in (.15, HI + .1): s.box((2 * W, .1, .07), (0, -.03, z), inner, .01)
    s.box((2 * W, .04, HI), (0, -D + .1, HI / 2 + .12), 'black', 0)
    for x in (-1, 1):
        for z in (0, HI + .25): s.box((.34, .34, .34), (x * (W + .16), -.12, z), trim, .05); s.box((.34, .34, .34), (x * (W + .16), -D, z), trim, .05)
        o = Vector((x * (W + .24), 0, 0))   # the doors, folded back
        q = Matrix.Translation(o) @ Matrix.Rotation(math.radians(x * 62), 4, 'Z'); w = lambda a, b, z: tuple(q @ Vector((x * a, b, z))); rr = (0, 0, x * 62); s.box((1.12, .2, HI + .45), w(.58, 0, HI / 2 + .12), c, .05, rr); s.box((.98, .06, HI + .2), w(.58, .11, HI / 2 + .12), 'cream', .02, rr)
        for k in range(3): s.box((.86, .1, .62), w(.58, .13, .6 + k * .76), 'plumdark' if x < 0 else 'leather', .03, rr); s.ball(.05, w(.58, .22, .6 + k * .76), 'brass', seg=8)
        for z in (0, HI + .25): s.box((.24, .28, .3), w(1.05, 0, z), trim, .04, rr)
    for k, (x, z, col, a) in enumerate(((-.5, .8, 'cream', 12), (.4, 1.5, 'teal', -18), (-.2, 2.1, 'mustard', 6))): s.box((.5, .03, .32), (x, -D - .09, z), col, .01, (0, a, 0))
    mk_(s, name)
def door(name, pair, trunk, zone, at, out, up): f = lambda v: [round(v[0], 4), round(v[2], 4), round(-v[1], 4)]; data['doors'].append(dict(name=name, pair=pair, trunk=trunk, zone=zone, at=f(at), out=f(out), up=f(up), w=W, h=HI, lip=.12))
data['doors'] = []; vec = lambda p, a, b, c: tuple(Vector(p(a, b, c)) - Vector(p(0, 0, 0))); PC, PG, GR = At(110, 13.2), At(290, 13.4), At(110, 9.2)
door('station', 1, 'TrunkP', 'S', Q(5.0, SW - .95, FL), vec(Q, 0, -1, 0), (0, 0, 1)); door('tank', 0, 'TrunkP', 'C', PC(1.55, 0, 6.0), vec(PC, -1, 0, 0), (0, 0, 1))
door('floor', 3, 'TrunkT', '0', GR(-1.37, 0, .3), (0, 0, 1), vec(GR, 1, 0, 0)); door('cars', 2, 'TrunkT', 'G', PG(1.0, 1.8, 5.5), vec(PG, -1, 0, 0), (0, 0, 1))
# What hangs, and swings when it is blown at, walked past or shaken: names that begin with Sp go to spring.gd ----------------------------------
def wash(kind, name, at, yaw, c):
    """A thing on a line, in two pieces, so that it can fold in the wind."""
    o = At(yaw, 0); g = lambda x, z: tuple(Vector(at) + Vector(o(x, 0, z))); a = Shape(); b = Shape(); r = (0, 0, yaw); top = None
    if kind == 'sock': a.box((.2, .07, .42), g(0, -.2), c, .03, r); a.box((.24, .09, .1), g(0, -.03), 'cream', .02, r); b.box((.2, .08, .24), g(0, -.5), c, .04, r); b.box((.36, .08, .17), g(.1, -.62), 'cream', .05, r); f = .4
    elif kind == 'shirt': a.box((.62, .08, .46), g(0, -.24), c, .04, r); [a.box((.42, .08, .2), g(x * .45, -.16), c, .04, (0, x * 24, yaw)) for x in (-1, 1)]; b.box((.58, .08, .48), g(0, -.68), c, .04, r, ); b.box((.1, .1, .4), g(0, -.66), 'cream', .02, r); f = .46
    elif kind == 'johns': a.box((.5, .08, .4), g(0, -.2), c, .04, r); b.box((.2, .08, .72), g(-.15, -.74), c, .04, r); b.box((.2, .08, .72), g(.15, -.74), c, .04, r); f = .4
    elif kind == 'glove': a.box((.2, .07, .22), g(0, -.1), 'cream', .03, r); b.box((.24, .08, .26), g(0, -.33), c, .05, r); [b.box((.05, .06, .18), g(-.09 + k * .06, -.52), c, .02, r) for k in range(4)]; f = .21
    else: a.box((.26, .06, .62), g(0, -.3), c, .03, r); b.box((.26, .06, .6), g(0, -.9), c, .03, r); [b.box((.27, .065, .08), g(0, -.75 - k * .16), 'cream', .01, r) for k in range(3)]; f = .6
    [a.box((.05, .1, .12), g(x, 0), 'plank', .01, r) for x in ((-.08, .08) if kind in ('sock', 'glove', 'scarf') else (-.24, .24))]; n = a.at('SpCloth_%s_0' % name, at); b.at('SpCloth_%s_1' % name, g(0, -f), n)
s = Shape(); T_ = ['sock', 'shirt', 'scarf', 'glove', 'johns', 'sock', 'glove', 'shirt']; C_ = ['coral', 'teal', 'mustard', 'plum', 'pink', 'navy', 'red', 'cream']
for l, (a0, a1) in enumerate(((56, 91.5), (182, 226.5), (226.5, 271))):
    p, q = Vector((*pol(a0, 18.4), 3.45)), Vector((*pol(a1, 18.4), 3.45)); at = lambda t: p.lerp(q, t) + Vector((0, 0, -.5 * math.sin(math.pi * t))); yaw = math.degrees(math.atan2(q.y - p.y, q.x - p.x))
    for i in range(10): s._take(_rod(at(i / 10), at((i + 1) / 10), .025), 'black', (0, 0, 0), None, 0, 1)
    for k in range(7): wash(T_[(k * 3 + l * 2) % 8], '%d%d' % (l, k), tuple(at((k + 1) / 8)), yaw, C_[(k * 5 + l * 3) % 8])
for x in (-3.55, 3.55):   # flags on the sign
    s.cyl(.045, 2.2, (x, 0, TOWER[1] + 5.4), 'metal', seg=6, bevel=0); s.ball(.1, (x, 0, TOWER[1] + 6.5), 'hazard', seg=8); n = None
    for k in range(5): f = Shape(); h = .34 - k * .045; f.prism([(0, -h), (.36, -h + .045), (.36, h - .045), (0, h)], .05, (x + .05 + k * .34, 0, TOWER[1] + 6.05), 'coral' if k % 2 == 0 else 'cream', .01); n = f.at('SpFlag_%s_%d' % ('l' if x < 0 else 'r', k), (x + .05 + k * .34, 0, TOWER[1] + 6.05), n)
mk_(s, 'Lines2')
def hang(name, at, drop, what):
    s = Shape(); x, y, z = at; s.cyl(.02, drop, (x, y, z - drop / 2), 'black', seg=5, bevel=0)
    if what == 'lamp': s.cyl(.34, .16, (x, y, z - drop), 'metal', r2=.1, seg=12, bevel=.02); s.ball(.17, (x, y, z - drop - .12), 'lamp', seg=10)
    s.at('SpLamp_' + name, at)
for k, (u, v) in enumerate(((4.9, -5.6), (4.9, 0), (4.9, 5.6), (-1.4, -3.2), (-1.4, 3.2))): hang('s%d_0' % k, Q(u, v, CEIL - .1), 1.15 if u > 0 else .6, 'lamp'); x, y, z = Q(u, v, CEIL - (1.4 if u > 0 else .85)); data['under']['lamps'].append([x, z, -y])
hang('arch_0', Q(EU1 + .1, 0, 2.85), .55, 'lamp'); x, y, z = Q(EU1 + .1, 0, 2.1); data['under']['lamps'].append([x, z, -y]); x, y, z = Q(10.6, 0, ramp(10.6) + 2.4); data['under']['lamps'].append([x, z, -y])
for k, (v, words) in enumerate(((-2.8, 'NO STOP'), (2.8, 'WAY OUT'))):
    s = Shape(); z = CEIL - 1.15; [s.cyl(.02, .8, Q(5.2, v + o, CEIL - .5), 'black', seg=5, bevel=0) for o in (-.8, .8)]; s.box((.14, 2.3, .56), Q(5.2, v, z), 'sign', .03, Q.rot()); [s.text(words, .36, Q(5.2 + o, v, z - .01), 'lamp', (90, 0, U + yw), .02, 'C:/Windows/Fonts/ariblk.ttf') for yw, o in ((90, .085), (-90, -.085))]; s.at('SpSign_%d_0' % k, Q(5.2, v, CEIL - .1))
# All round it: the office, a telephone, trees, poles, a bridge, rocks in the fog -----------------------------------------
s = Shape(); s.cyl(13, 14.4, (0, 33, -8.0), 'rock', r2=11.5, seg=11, bevel=0); mk_(s, 'OfficeRock'); cut('OfficeRock', (4.9, 32, 6.92), Q(TR, 33, -4.54), Q.rot())   # the line goes through it
s = Shape(); s.cyl(11.7, .5, (0, 33, -.84), 'ground', seg=11, bevel=0); s.box((13, 5, 4.2), (0, 31.5, 1.0), 'wall', .06); [s.box((13.1, 5.08, .07), (0, 31.5, z), 'beam', 0) for z in np.arange(-.6, 3.1, .5)]; s.prism([(-3.7, 0), (3.7, 0), (0, 2.6)], 14.6, (0, 31.5, 3.1), 'roof', .04, (0, 0, 90)); [s.box((14.7, .1, .16), (0, 31.5 - k * .74, 3.15 + (3.7 - k * .74) * 2.6 / 3.7), 'roof2', .01) for k in range(1, 5)]; s.box((.9, .9, 2.4), (4.2, 31.8, 5.5), 'brick', .05)
for x, c in ((-4.6, 'window'), (-2.2, 'window'), (4.4, 'odd')): s.box((1.8, .2, 2.0), (x, 28.95, 1.2), 'beam', .03); s.box((1.5, .26, 1.7), (x, 28.93, 1.2), c, 0); s.box((.1, .3, 1.7), (x, 28.92, 1.2), 'beam', 0); s.box((1.5, .3, .1), (x, 28.92, 1.2), 'beam', 0)
S_ = Shape(); S_.box((.86, .05, .42), (4.4, 28.7, .57), 'black', 0, top=(.7, 1)); S_.box((.22, .05, .2), (4.4, 28.7, .82), 'black', 0); S_.cyl(.25, .05, (4.4, 28.7, 1.06), 'black', rot=(90, 0, 0), seg=12); S_.box((.52, .05, .07), (4.28, 28.7, 1.13), 'black', 0, (0, 8, 0)); S_.box((.36, .05, .07), (4.4, 28.7, .94), 'black', 0); S_.at('Shade', (4.4, 28.7, .36)); s.box((1.7, .2, 3), (1.2, 28.95, .4), 'door', .03); s.box((9, .3, 1.4), (0, 28.2, 4.2), 'sign', .04); s.text('BAGGAGE OFFICE', 1.0, (0, 28.0, 4.18), 'lamp', (90, 0, 0), .04, 'C:/Windows/Fonts/ariblk.ttf')
x, y = pol(146, 21.0); s.cyl(1.7, 5, (x, y, -2.75), 'rock', r2=1.5, seg=9, bevel=0); s.box((1.5, 1.5, .2), (x, y, -.15), 'metal', .03); s.box((1.2, 1.2, 2.7), (x, y, 1.25), 'booth', .02); [s.box((.14, .14, 2.9), (x + u * .66, y + v * .66, 1.25), 'metal', .02) for u in (-1, 1) for v in (-1, 1)]; [s.box((1.42, 1.42, .1), (x, y, z), 'metal', .01) for z in (.75, 1.75)]; s.box((1.6, 1.6, .4), (x, y, 2.8), 'sign', .05); s.box((.42, .1, .6), (x + .45, y - .62, 1.45), 'black', 0); mk_(s, 'Decor'); r_ = random.Random(4); s = Shape()
for a, r, k in ((8, 24, 4), (43, 37, 5), (124, 26, 4), (170, 25, 5), (212, 24, 4), (246, 25, 5), (322, 25, 5)):
    x, y = pol(a, r); s.cyl(5.2, 14, (x, y, -10.5), 'rock', r2=4.2, seg=9, bevel=0); s.cyl(4.4, .5, (x, y, -3.4), 'tree', seg=10, bevel=0)
    for i in range(k): u, v = pol(r_.uniform(0, 360), r_.uniform(.4, 3.4)); fir(s, x + u, y + v, -3.3, r_.uniform(7, 13), r_.uniform(1.9, 3.0))
mk_(s, 'Firs'); s = Shape(); P = [(-13 - i * 3.6, 25 + i * 10, -4 - i * .6) for i in range(6)]
for x, y, z in P: s.cyl(.17, 13, (x, y, z + 4.5), 'beam', seg=6, bevel=0); [s.box((3.2 - k * .6, .2, .2), (x, y, z + 10.4 - k * .9), 'beam', .02) for k in (0, 1)]
for A_, B_ in zip(P, P[1:]):
    for o in (-1.4, 1.4):
        for i in range(8): u, v = [Vector((A_[0] + o + (B_[0] - A_[0]) * t, A_[1] + (B_[1] - A_[1]) * t, A_[2] + 10.6 + (B_[2] - A_[2]) * t - 1.3 * math.sin(math.pi * t))) for t in (i / 8, (i + 1) / 8)]; s._take(_rod(u, v, .035), 'black', (0, 0, 0), None, 0, 1)
mk_(s, 'Lines'); s = Shape()   # rocks in the fog, but not where Wednesday and Thursday are (make_town.py, make_thursday.py)
def in_town(x, y, r): w_ = math.radians(U); u, w = x * math.cos(w_) + y * math.sin(w_), x * math.sin(w_) - y * math.cos(w_); return math.hypot(max(0, -96. - u, u - 54), max(0, 45 - w, w - 95)) < r * 1.25 + 7
for i in range(20):
    a = i * 18 + r_.uniform(-6, 6); d = r_.choice([44, 58, 74, 92, 112]); x, y = pol(a, d); r = d * .12 + r_.uniform(0, 3); top = -3 + d * .11 + r_.uniform(-3, 4)
    if 80 < a < 100 and d < 70: continue
    keep, w_ = s, math.radians(U); s = Shape() if in_town(x, y, r) or y < -10 and abs(x * math.cos(w_) + y * math.sin(w_) - TR) < r * 1.25 + 4 else s   # not on the line: made all the same, so that the others stay where they were, and thrown away
    s.cyl(r * 1.25, 34, (x, y, top - 17), 'rock', r2=r, seg=9, bevel=0); s.cyl(r * 1.02, .8, (x, y, top), 'tree', seg=11, bevel=0); [fir(s, x + u, y + v, top, r_.uniform(7, 13), r_.uniform(2, 3.2), 4) for u, v in (pol(r_.uniform(0, 360), r_.uniform(0, r * .8)) for _ in range(7))]
    s = keep
mk_(s, 'Far'); s = Shape(); s.box((700, 700, .1), (0, 0, -9), 'fog', 0); mk_(s, 'Fog')
# The hill with the shrine on it hangs on to the yard at this angle. x goes outward from the middle, y across, to the right for whoever walks up: how wide it is and how high, where the walls are for whoever can't go through them, and where to kneel
data['hill'] = dict(a=40, x0=16.6, x1=27.4, wide=[[16.6, 4.6], [19, 4.4], [24, 4.4], [26, 3.7], [27.4, 2.2]], high=[[16.9, 0], [19.75, 1.19], [21.65, 1.36], [22., 1.62], [27.4, 1.62]], floor=1.62, kneel=[22.32, 0],
    blocks=[[22.9, 25.9, 1.45, 2.4], [22.9, 25.9, -2.4, -1.45], [25.2, 25.9, -2.4, 2.4], [24.25, 25.2, -1.1, 1.1], [20.35, 20.85, 3.5, 4.0]], tops=[4.9, 4.9, 5.4, 2.6, 9.0], rail=[[17.1, 0], [19.9, 1.2], [22.2, 1.6]])
json.dump(data, open(os.path.join(ROOT, 'arena.json'), 'w'), indent=1); save(os.path.join(ROOT, 'models/yard.glb'))
# Indoors at Deacon Possum's (make_deacon.py), the only place on Thursday with its colours still on: the first scheme by the light of a drinks machine
SCHEMES['J'] = {k: [cold(v[0], '1a0838', .55), cold(v[1], '3c1c78', .16), cold(v[2], 'fff0b8', .12)] if isinstance(v, list) and len(v) == 3 else v for k, v in SCHEMES['A'].items()}
SCHEMES['J'].update({k: v.split() for k, v in dict(sky='060a10 0c1620 162a30 2a4644 567468', cloud='1a2c32 0c161c', ridge='47665c 2a443f 15272a', fog='567468 3a5650 233a3a', ground='1c0c34 3c1c5c 6c3c8c', ground2='1c1038 443070 7c5ca8', glow='ffa81c ffe850 fffcd0', glow2='0c6c8c 2cd8e8 c8fff8', pale='4c3468 dcc8b8 fff4d8', dark='0a0418 1c1034 3c2454', turf='0c1c1c 26443a 587c54').items()}); SCHEMES['J']['ink'] = '080210'
# The look ----------------------------------------------------------------------------------------------------------------------
kinds = sorted(set(KIND.values()) | {'warn', 'ink', 'fog'}) + SOFT; full = {}
for key, S in SCHEMES.items(): full[key] = {**{k: S[k] for k in ('sky', 'moon', 'cloud', 'ridge', 'fog')}, 'ink': S['ink'], 'kinds': {k: ([S['ink']] * 3 if k == 'ink' else S['fog'][::-1] if k == 'fog' else S[k]) for k in kinds}}
small = {}; src = {'steel': 'c8d1db', 'gold': 'e3a83e', 'coral': 'e26a4c', 'teal': '3f938d', 'plum': '7a4a78', 'bag': 'b0764a', 'strap': '74462c', 'pale': 'f3e5c6', 'navy': '3b4a78', 'glow2': '9fd0dc', 'tint1': '6aa84f'}; K = list(src); Pk = np.array([hexs(src[k]) for k in K])
for f in sorted(os.listdir(os.path.join(ROOT, 'icons'))):
    if not f.endswith('.png'): continue
    p = pixels(os.path.join(ROOT, 'icons', f)); small[f[:-4]] = {}
    for cell in (24, 10):
        h, w = p.shape[0] // 128 * cell, p.shape[1] // 128 * cell; out = bytearray()
        for y in range(h):
            for x in range(w):
                b = p[y * 128 // cell:(y + 1) * 128 // cell, x * 128 // cell:(x + 1) * 128 // cell].reshape(-1, 4); al = b[:, 3].mean()
                if al < .45: out.append(0); continue
                c = (b[:, :3] * b[:, 3:]).sum(0) / b[:, 3].sum(); i = int(((c - Pk) ** 2).sum(-1).argmin()); l = float(c @ [.3, .59, .11]); r = l - float(Pk[i] @ [.3, .59, .11]); out.append(1 + kinds.index('ink') * 3 if l < .2 else 1 + kinds.index(K[i]) * 3 + (0 if r < -.09 else 1 if r < .06 else 2))
        small[f[:-4]][str(cell)] = [w, h, base64.b64encode(bytes(out)).decode()]
F5.update({'#': '01010 11111 01010 11111 01010'.split(), '(': '00010 00100 00100 00100 00010'.split(), ')': '01000 00100 00100 00100 01000'.split(), '&': '01100 10010 01101 10010 01101'.split(), '=': '00000 01110 00000 01110 00000'.split(), '_': '00000 00000 00000 00000 11111'.split(), '*': '01010 00100 11111 00100 01010'.split(), '"': '01010 01010 00000 00000 00000'.split(), '<': '00010 00100 01000 00100 00010'.split(), '>': '01000 00100 00010 00100 01000'.split()})
import dusk; full['N'] = dusk.dusk(full['A'])   # the evenings between the rounds
json.dump(dict(kinds=kinds, soft=len(kinds) - len(SOFT), names=KIND, schemes=full, icons=small, font=F5), open(os.path.join(ROOT, 'look.json'), 'w')); print('YARD', len(kinds), 'kinds', len(small), 'icons')
