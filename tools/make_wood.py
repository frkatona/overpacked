"""blender -b --factory-startup --python tools/make_wood.py   What is on the other side of the small wardrobe: models/wood.glb, the clearing and what stands in it, and models/lions.glb, the one lion and the two."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from mystery import *; from lib import chain, empty, put; from mystery import _rod
random.seed(23); clear(); [PAL.setdefault(k, '888888') for k in KIND]; pol = lambda a, r: (r * math.cos(math.radians(a)), r * math.sin(math.radians(a))); rnd = random.Random(8)
s = Shape(); s.cyl(44, .6, (0, 0, -.3), 'ground', seg=48, bevel=0)
for i in range(26): a, r = i * 360 / 26 + rnd.uniform(-5, 5), rnd.uniform(18.4, 22); x, y = pol(a, r); s.ball(rnd.uniform(1.6, 2.8), (x, y, -.3), 'ground', (1.3, 1.3, rnd.uniform(.35, .6)), seg=12)
for i in range(9): x, y = pol(i * 40 + 11, rnd.uniform(4, 14)); s.cyl(rnd.uniform(.9, 2.), .03, (x, y, .004), 'stone', seg=12, bevel=0)
s.ring(3.1, .05, (0, 0, .01), 'stone', seg=40, around=4); mk_(s, 'Snow')
def cap(s, x, y, z, w, d): s.box((w, d, .16), (x, y, z), 'ground', .07)
s = Shape()   # what somebody left out all winter: something to jump onto, or to get behind
for i, (a, c) in enumerate(((45, 'coral'), (135, 'teal'), (225, 'plum'), (315, 'navy'))):
    x, y = pol(a, 9.5); t = (0, 0, a + 20 * (i % 2)); s.box((1.9, 1.3, 1.0), (x, y, .5), c, .06, t); s.box((1.98, .16, 1.04), (x, y, .5), 'brass', .02, t); [s.box((.14, 1.36, 1.04), tuple(Vector((x, y, .5)) + turn(t) @ Vector((o, 0, 0))), 'leatherdark', .02, t) for o in (-.6, .6)]; s.box((2.0, 1.4, .18), (x, y, 1.06), 'ground', .08, t)
mk_(s, 'Trunks'); s = Shape()
for a in (90, 210, 330): x, y = pol(a, 12.2); s.cyl(.42, .5, (x, y, .22), 'beam', r2=.32, seg=10); s.cyl(.4, .12, (x, y, .5), 'ground', seg=10, bevel=.04)
mk_(s, 'Stumps'); lamps = []; s = Shape()
def lamppost(s, x, y, high, z0=0.):
    s.cyl(.26, .3, (x, y, z0 + .15), 'metal', r2=.16, seg=8); s.cyl(.075, high, (x, y, z0 + high / 2), 'metal', seg=8, bevel=0); s.ring(.1, .035, (x, y, z0 + high * .55), 'brass', seg=10, around=5); s.cyl(.2, .1, (x, y, z0 + high), 'metal', r2=.27, seg=6); s.cyl(.24, .5, (x, y, z0 + high + .3), 'lamp', r2=.3, seg=6, bevel=.01); s.cyl(.36, .22, (x, y, z0 + high + .66), 'metal', r2=.05, seg=6, bevel=.01); s.cyl(.3, .08, (x, y, z0 + high + .74), 'ground', r2=.12, seg=6)
for a in (30, 90, 150, 210, 330): x, y = pol(a, 17.6); lamppost(s, x, y, 3.0); lamps.append((x, y))
mk_(s, 'Lamps'); s = Shape(); lamppost(s, 0, 0, 3.6); s.ball(1.5, (0, 0, -.35), 'ground', (1, 1, .5), seg=14); mk_(s, 'Post')
# The trees are hat-stands. Nobody has collected the coats either
s = Shape(); C_ = ['coral', 'plum', 'navy', 'teal', 'mustard', 'leather', 'red', 'plumdark']
for i in range(15):
    a, r = i * 24 + rnd.uniform(-4, 4), rnd.uniform(19.4, 21.6); x, y = pol(a, r)
    if abs(a - 270) < 13: continue
    h = rnd.uniform(4.6, 6.2); s.cyl(.17, h, (x, y, h / 2), 'beam', r2=.1, seg=7, bevel=0); s.ball(.2, (x, y, h + .05), 'beam', seg=8); s.ball(.26, (x, y, h + .2), 'ground', (1, 1, .5), seg=8)
    for k in range(5): b = math.radians(k * 72 + i * 31); s._take(_rod(Vector((x, y, h - .25)), Vector((x + math.cos(b) * 1.15, y + math.sin(b) * 1.15, h + .18)), .055), 'beam', (0, 0, 0), None, 0, 1); s.ball(.1, (x + math.cos(b) * 1.15, y + math.sin(b) * 1.15, h + .22), 'ground', seg=6)
    for k in range(4): b = math.radians(k * 90 + i * 17); s.box((.12, .9, .12), (x + math.cos(b) * .4, y + math.sin(b) * .4, .3), 'beam', .02, (32, 0, math.degrees(b) - 90))
    for k in range(2):   # towards the clearing, where they can be seen to move
        b = math.radians(a + 180 + (k * 2 - 1) * 46); q = Vector((x + math.cos(b) * 1.05, y + math.sin(b) * 1.05, h - .1)); yaw = math.degrees(b) + 90; c = C_[(i * 3 + k * 5) % 8]; r_ = (0, 0, yaw); A_, B_ = Shape(), Shape()
        A_.box((.86, .26, .95), tuple(q + Vector((0, 0, -.62))), c, .08, r_, top=(.6, .8)); [A_.box((.2, .2, .95), tuple(q + turn(r_) @ Vector((o * .5, 0, -.68))), c, .06, (0, o * -9, yaw)) for o in (-1, 1)]; A_.box((.5, .3, .14), tuple(q + Vector((0, 0, -.16))), 'cream', .05, r_); A_.box((.8, .28, .07), tuple(q + Vector((0, 0, -.12))), 'ground', .03, r_)
        B_.box((.96, .24, .85), tuple(q + Vector((0, 0, -1.48))), c, .07, r_, top=(.9, 1)); B_.box((.06, .28, .8), tuple(q + Vector((0, 0, -1.46))), 'brass', .01, r_); n = A_.at('SpCloth_c%d%d_0' % (i, k), tuple(q)); B_.at('SpCloth_c%d%d_1' % (i, k), tuple(q + Vector((0, 0, -1.08))), n)
mk_(s, 'Stands'); s = Shape()
for i in range(58):
    a, r = rnd.uniform(0, 360), rnd.uniform(24, 41); x, y = pol(a, r); h, w = rnd.uniform(7, 13), rnd.uniform(1.8, 3.); s.cyl(w * .13, h * .3, (x, y, h * .15), 'trunk', seg=6, bevel=0)
    for j in range(5): t = j / 5; z = h * (.22 + t * .72) + h * .05; s.cyl(w * (1 - t * .82), h * .32, (x, y, z), 'tree', r2=w * .06, seg=7, bevel=0, rot=(0, 0, j * 37)); s.cyl(w * (1 - t * .82) * .62, h * .2, (x, y, z + h * .07), 'ground', r2=w * .05, seg=7, bevel=0, rot=(0, 0, j * 37))
mk_(s, 'Firs')
def closet(name, back):
    """A wardrobe nobody would look at twice, open towards +Y."""
    W, D, H = 1.5, .8, 2.35; s = Shape(); s.box((W + .1, D, .16), (0, 0, .1), 'wood', .02); s.box((W + .16, D + .1, .12), (0, 0, H), 'wood', .03); [s.box((.09, D, H - .1), (x * W / 2, 0, H / 2 + .05), 'wood', .02) for x in (-1, 1)]; [s.box((.1, .1, .12), (x * W * .45, y * D * .4, .02), 'beam', .01) for x in (-1, 1) for y in (-1, 1)]
    s.box((W - .04, .04, H - .15), (0, -D / 2 + .03, H / 2 + .05), 'black' if not back else 'beam', 0); s.cyl(.025, W, (0, .05, H - .3), 'metal', rot=(0, 90, 0), seg=6, bevel=0)
    if back: s.box((W + .2, D + .14, .14), (0, 0, H + .1), 'ground', .06)
    root = s.at(name)
    for i in range(5):
        x = -.56 + i * .28; c = C_[(i * 3 + back * 2) % 8]; A_, B_ = Shape(), Shape(); A_.box((.2, .5, .8), (x, .05, H - .78), c, .06, None, top=(.7, .7)); B_.box((.2, .54, .8), (x, .05, H - 1.5), c, .06); B_.box((.21, .05, .7), (x, .33, H - 1.46), 'brass' if i % 2 else 'cream', .01); n = A_.at('SpCloth_%s%d_0' % ('b' if back else 'f', i), (x, .05, H - .32), root); B_.at('SpCloth_%s%d_1' % ('b' if back else 'f', i), (x, .05, H - 1.14), n)
    for n, x in (('L', -1), ('R', 1)): d = Shape(); d.box((W / 2 - .02, .06, H - .2), (x * W / 4, D / 2 + .03, H / 2 + .06), 'wood', .02); [d.box((W / 2 - .22, .07, .8), (x * W / 4, D / 2 + .045, H / 2 + o), 'wood2' if 0 else 'plank2', .02) for o in (-.45, .55)]; d.ball(.035, (x * .08, D / 2 + .1, H / 2), 'brass', seg=8); d.at(name + n, (x * W / 2, D / 2 + .03, 0), root)
closet('Closet', False); closet('Back', True)
# Three things to pick up -------------------------------------------------------------------------------------------------
s = Shape(); s.box((.2, .52, .16), (0, .04, .1), 'red', .05); s.box((.2, .22, .34), (0, -.12, .28), 'red', .06); s.box((.22, .24, .07), (0, -.12, .46), 'cream', .03); s.box((.04, .7, .09), (0, .05, -.06), 'steel', .01); s.ball(.05, (0, .42, -.03), 'steel', seg=8); [s.prism([(0, 0), (.34, .14), (.3, 0), (.24, -.05), (.16, -.02)], .03, (.1 * x, -.14, .3), 'cream', .01, (0, 0, 180 if x < 0 else 0)) for x in (-1, 1)]; s.at('Boon0', (0, 0, 0))
s = Shape(); s.box((.34, .26, .56), (0, 0, .2), 'plank', .03, top=(.45, .5)); s.box((.24, .03, .4), (0, .13, .2), 'cream', .01, top=(.5, 1)); s.box((.4, .32, .07), (0, 0, -.08), 'beam', .02); o = s.at('Boon1', (0, 0, 0)); s = Shape(); s.box((.025, .03, .52), (0, .16, .28), 'steel', .005); s.box((.09, .05, .08), (0, .16, .42), 'red', .01); s.at('Arm1', (0, .16, .02), o)
s = Shape(); s.cyl(.27, .1, (0, 0, .16), 'brass', rot=(90, 0, 0), seg=20); s.cyl(.22, .12, (0, 0, .16), 'cream', rot=(90, 0, 0), seg=20, bevel=0); s.cyl(.05, .1, (0, 0, .47), 'brass', seg=8); s.ring(.08, .02, (0, 0, .56), 'brass', (90, 0, 0), 12, 6); s.box((.02, .14, .15), (0, 0, .23), 'black', 0); s.box((.12, .14, .02), (.05, 0, .16), 'black', 0); s.at('Boon2', (0, 0, 0))
s = Shape(); s.cyl(.13, .8, (0, 0, .1), 'ice', r2=.01, seg=6, bevel=0, rot=(-90, 0, 0)); s.cyl(.13, .22, (0, .0, 0), 'steel', r2=.03, seg=6, bevel=0, rot=(90, 0, 0)); s.at('Icicle', (0, 0, 0))
s = Shape(); [s.cyl(.3 - .04 * k, 1.9 - .3 * k, (math.cos(k * 2.1) * .5 * (k > 0), math.sin(k * 2.1) * .5 * (k > 0), .8 - .12 * k), ('ice', 'steel', 'ice', 'steel')[k], r2=.02, seg=6, bevel=0, rot=(math.sin(k * 2.1) * -16 * (k > 0), math.cos(k * 2.1) * 16 * (k > 0), 0)) for k in range(4)]; s.at('Spikes', (0, 0, 0))
save(os.path.join(ROOT, 'models/wood.glb')); clear()
# The lions. A good deal of them is scarves ------------------------------------------------------------------------------------
def lion(name, S, fur, belly, dark, mane, rings, eye, tail, lamp=False):
    P = lambda x, y, z: (x * S, y * S, z * S); m = empty(name); s = Shape(); B = lambda q, r, at, c, sc=(1, 1, 1), g=14: q.ball(r * S, P(*at), c, sc, seg=g)
    B(s, .35, (0, .36, .84), fur, (.92, 1.05, 1.), 16); B(s, .3, (0, 0, .82), fur, (.95, 1.5, .95), 16); B(s, .32, (0, -.42, .8), fur, (.95, 1., 1.), 16); B(s, .25, (0, .1, .68), belly, (.85, 2., .8), 14); b = s.at('Body', P(0, 0, .8), m)
    s = Shape(); B(s, .27, (0, .66, 1.02), fur, (1, 1.1, 1.05)); neck = s.at('Neck', P(0, .56, .96), b); s = Shape(); B(s, .24, (0, .93, 1.2), fur, (1.02, 1.05, .98), 16); s.box(P(.24, .3, .15), P(0, 1.17, 1.13), belly, .05 * S); B(s, .06, (0, 1.33, 1.18), 'black', (1.3, .8, .8), 8); s.box(P(.015, .03, .09), P(0, 1.33, 1.1), 'black', 0)
    for x in (-1, 1): B(s, .045, (x * .115, 1.13, 1.27), eye, (1, .7, 1), 8); s.box(P(.15, .04, .035), P(x * .115, 1.145, 1.33), dark, .01 * S, (0, x * 17, x * -8)); B(s, .085, (x * .19, .86, 1.41), fur, (1, .6, 1.1), 8); B(s, .05, (x * .19, .9, 1.41), 'pink', (1, .5, 1.1), 8); [s.box(P(.02, .02, .06), P(x * (.05 + .05 * k), 1.29, 1.05), 'bone', 0) for k in range(2)]
    head = s.at('Head', P(0, .8, 1.12), neck); s = Shape(); s.box(P(.19, .27, .06), P(0, 1.15, 1.03), belly, .02 * S); B(s, .09, (0, 1.1, .98), dark, (.9, 1.1, .9), 8); jaw = s.at('Jaw', P(0, 1.0, 1.07), head)
    for n, x, y, z, front in (('FL', -.2, .42, .8, 1), ('FR', .2, .42, .8, 1), ('BL', -.19, -.44, .8, 0), ('BR', .19, -.44, .8, 0)):
        s = Shape(); B(s, .15 if front else .19, (x, y, z - .08), fur, (.8, 1, 1.25), 10); s.cyl(.095 * S, .34 * S, P(x, y, z - .25), fur, r2=.12 * S, seg=9, bevel=0); g = s.at('Leg' + n, P(x, y, z), b); s = Shape(); s.cyl(.075 * S, .36 * S, P(x, y, .22), fur, r2=.09 * S, seg=9, bevel=0); B(s, .115, (x, y + .05, .075), belly, (1, 1.3, .65), 10); [s.box(P(.02, .07, .03), P(x + o, y + .18, .06), 'black', 0) for o in (-.05, 0, .05)]; s.at('Shin' + n, P(x, y, .42), g)
    def tuft(q, e): q.ball(.13 * S, tuple(e), mane[0], (1, 1.3, 1), seg=10); q.ball(.09 * S, (e[0], e[1] - .1 * S, e[2]), mane[1], seg=8)
    chain('Tail', name + 't', [P(0, -.7 - k * .15 * tail, .92 + .16 * math.sin(k * .75)) for k in range(6)], b, fur, .075 * S, .07 * S, .7, tuft); n_ = 0
    for (N, y, r, long, J, w, back, who) in rings:
        for i in range(N):
            a = (i + .5 * (n_ % 2)) / N * math.tau; o = Vector((math.cos(a), 0, math.sin(a))); at = Vector((0, y, 1.06)) + o * r; pts = [at]; d = Vector((o.x * .8, -back, o.z * .75 + .05))
            for k in range(J): d2 = d + Vector((0, -.12 * k, -.3 * k)); pts.append(pts[-1] + d2.normalized() * (long / J))
            c = mane[(i * 2 + n_) % len(mane)]; chain('Mane', '%s%d%02d' % (name.lower(), n_, i), [p * S for p in pts], neck if who == 'n' else head, [c, 'cream' if i % 3 == 0 else c, c] if J > 2 else c, w * S, .05 * S, .62)
        n_ += 1
    if lamp:   # taken up by the middle, like a stick
        s = Shape(); z, y = 1.09 * S, 1.2 * S; s.cyl(.075, 4.7, (1.25, y, z), 'iron', rot=(0, 90, 0), seg=8, bevel=0); s.cyl(.26, .3, (-1.05, y, z), 'iron', r2=.14, rot=(0, 90, 0), seg=8); s.ring(.11, .035, (.55, y, z), 'brass', (0, 90, 0), 10, 5); s.cyl(.2, .1, (3.6, y, z), 'iron', r2=.27, rot=(0, 90, 0), seg=6); s.cyl(.24, .5, (3.9, y, z), 'lamp', r2=.3, rot=(0, 90, 0), seg=6, bevel=.01); s.cyl(.36, .22, (4.26, y, z), 'iron', r2=.05, rot=(0, 90, 0), seg=6, bevel=.01); l = s.at('Lamp', (0, y, z), jaw)
        chain('Scarf', 'lamp', [(2.9, y, z - .05), (2.95, y - .1, z - .5), (2.9, y - .15, z - .95), (2.95, y - .1, z - 1.35)], l, ['red', 'cream', 'red'], .26, .05, .8)
    return m
big = ((15, .62, .3, .82, 3, .19, .55, 'n'), (13, .8, .27, .56, 2, .17, .25, 'h'), (11, .5, .3, .9, 3, .2, .75, 'n')); small = ((11, .64, .27, .5, 2, .17, .5, 'n'), (9, .82, .24, .34, 2, .15, .2, 'h'))
lion('Lion', 2.35, 'mustard', 'cream', 'leatherdark', ['coral', 'leather', 'plum', 'red', 'mustard', 'teal', 'leatherdark'], big, 'eye', 1., True)
lion('Heads', 1.0, 'cream', 'white', 'navy', ['navy', 'steel', 'teal', 'ice'], small, 'ice', .8); lion('Tails', 1.0, 'plumdark', 'pink', 'black', ['red', 'coral', 'plum', 'black'], small, 'eyebad', 1.5)
save(os.path.join(ROOT, 'models/lions.glb')); print('WOOD lamps', [[round(x, 2), round(-y, 2)] for x, y in lamps])
