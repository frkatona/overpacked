"""blender -b --factory-startup --python tools/make_evening.py   What stands in the yard between two rounds: Mrs. Stamps's counter, Mr. Loomis's files, the bell, somewhere to sit, and the small things that people have lost.
Writes models/evening.glb. Everything is in its own metres round the middle of the place, with +y towards the middle of the yard; scripts/evening.gd says where that is."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from lib import *
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); clear(); R = random.Random(12)
# Her counter: two trunks on end with a board across, and a striped roof -----------------------------------------------------------
X = -1.25; s = Shape()
for k in (-1, 1): s.box((.42, .5, .86), (X + k * .62, 1.05, .43), 'teal' if k < 0 else 'plum', .04); [s.box((.46, .54, .07), (X + k * .62, 1.05, z), 'leather', .015) for z in (.16, .7)]; [s.box((.08, .04, .1), (X + k * .62 + j * .12, 1.31, .45), 'brass', .01) for j in (-1, 1)]
s.box((1.86, .62, .07), (X, 1.05, .9), 'wood', .02); s.box((1.7, .03, .3), (X, 1.31, .72), 'cream', .01); s.text('NO REFUNDS', .17, (X, 1.33, .72), 'red', (90, 0, 180), .01)
for k in (-1, 1): s.cyl(.035, 2.5, (X + k * .95, 1.3, 1.25), 'wooddark', seg=8, bevel=0); s.cyl(.035, 2.8, (X + k * .95, -.55, 1.4), 'wooddark', seg=8, bevel=0)
for i in range(8): x = X - .98 + .28 * i; s.box((.28, 2.05, .035), (x, .38, 2.64), 'coral' if i % 2 else 'cream', 0, (-8.5, 0, 0)); s.prism([(-.14, 0), (.14, 0), (.14, -.13), (0, -.24), (-.14, -.13)], .03, (x, 1.4, 2.5), 'coral' if i % 2 else 'cream', 0)
s.box((.2, .16, .22), (X + .6, 1.05, 1.05), 'brass', .03); s.box((.24, .12, .1), (X + .6, 1.02, 1.2), 'brass', .02); [s.box((.2, .28, .05), (X - .55, 1.05, .96 + i * .055), m, .01, (0, 0, R.uniform(-14, 14))) for i, m in enumerate(('navy', 'coral', 'mustard'))]; s.at('Stall')
for i, (x, y) in enumerate(((-.7, 1.32), (-.2, 1.34), (.35, 1.33), (.8, 1.32))): chain('Tag', 't%d' % i, [(X + x, y, 2.3), (X + x, y, 2.16), (X + x, y, 1.98)], None, ('leather', 'cream'), .1, .02)
# His files: four drawers, one for each way of going about things ------------------------------------------------------------------
X = 1.25; s = Shape(); s.box((.6, .6, 1.5), (X + 1.02, .15, .75), 'steeldark', .025)
for i, m in enumerate(('coral', 'teal', 'mustard', 'plum')): z = 1.29 - i * .36; s.box((.5, .05, .31), (X + 1.02, .46, z), m, .015); s.box((.16, .04, .035), (X + 1.02, .5, z - .04), 'brass', .008); s.box((.2, .02, .08), (X + 1.02, .49, z + .07), 'cream', .004)
s.box((.44, .38, .24), (X + 1.0, .12, 1.62), 'leather', .02); [s.box((.34, .012, R.uniform(.2, .3)), (X + 1.0, -.02 + i * .05, 1.72), 'cream', 0, (R.uniform(-8, 8), 0, R.uniform(-5, 5))) for i in range(6)]
s.cyl(.03, 2.3, (X - .95, -.1, 1.15), 'wooddark', seg=8, bevel=0); [s.strip((X - .95, -.1, 2.2), (X - .95 + .22 * math.cos(a), -.1 + .22 * math.sin(a), 2.34), .03, .03, 'wooddark') for a in (0, 2.1, 4.2)]; [s.strip((X - .95, -.1, .14), (X - .95 + .26 * math.cos(a), -.1 + .26 * math.sin(a), .02), .04, .04, 'wooddark') for a in (1, 3.1, 5.2)]
s.lathe([(.2, 0), (.21, .02), (.1, .05), (.1, .15), (.06, .19), (.001, .19)], (X - .74, -.1, 2.33), 'navy', seg=16); s.at('Files')
# The bell that says you've seen enough --------------------------------------------------------------------------------------------
s = Shape(); s.box((.2, .2, 2.2), (0, 0, 1.1), 'wooddark', .02); s.box((.5, .5, .12), (0, 0, .06), 'wood', .03); s.strip((0, 0, 2.05), (0, .62, 2.05), .09, .09, 'iron'); s.strip((0, 0, 1.6), (0, .45, 2.03), .05, .05, 'iron'); s.box((.5, .05, .2), (0, .13, 1.5), 'cream', .01); s.text('RING', .14, (0, .165, 1.5), 'red', (90, 0, 180), .01); s.at('Post')
s = Shape(); s.lathe([(.23, -.36), (.24, -.34), (.17, -.24), (.13, -.1), (.07, -.03), (.001, -.02)], (0, .55, 2.02), 'brass', seg=18); s.ball(.05, (0, .55, 1.65), 'iron', seg=8); b_ = s.at('Bell', (0, .55, 2.02)); chain('Ribbon', 'r', [(0, .55, 1.64), (0, .55, 1.46), (0, .55, 1.28), (0, .55, 1.12)], b_, 'red', .06, .02)
# Somewhere to sit, and what the music comes out of -------------------------------------------------------------------------------------
s = Shape(); s.box((2.7, 1.9, .03), (0, 0, .015), 'plum', .01); [s.box((2.4 - i * .7, 1.6 - i * .5, .012), (0, 0, .034 + i * .008), m, 0) for i, m in enumerate(('mustard', 'navy', 'coral'))]
for x, y, a, m in ((-.85, -.3, 24, 'teal'), (.8, -.35, -28, 'coral')):
    e = Matrix.Translation((x, y, 0)) @ Matrix.Rotation(math.radians(a), 4, 'Z'); f = lambda p: tuple(e @ Vector(p)); s.box((.6, .55, .3), f((0, 0, .26)), m, .07, (0, 0, a)); s.box((.6, .16, .6), f((0, -.3, .58)), m, .07, (10, 0, a)); [s.box((.13, .56, .24), f((k * .34, 0, .44)), m, .05, (0, 0, a)) for k in (-1, 1)]; [s.box((.05, .05, .12), f((k * .25, j * .2, .06)), 'wooddark', 0, (0, 0, a)) for k in (-1, 1) for j in (-1, 1)]
s.box((.5, .4, .42), (0, -.55, .22), 'wood', .03); s.box((.42, .36, .16), (0, -.55, .51), 'wooddark', .02); s.cyl(.16, .02, (0, -.53, .6), 'black', seg=20, bevel=0); s.cyl(.05, .025, (0, -.53, .605), 'red', seg=12, bevel=0); s.strip((.12, -.68, .58), (.1, -.72, .86), .035, .035, 'brass'); s.lathe([(.03, 0), (.05, .12), (.12, .26), (.27, .36), (.26, .37), (.1, .27), (.02, .02)], (.1, -.74, .84), 'brass', (-52, 0, 8), 18)
s.lathe([(.001, 0), (.07, 0), (.08, .05), (.05, .1), (.001, .11)], (.1, .25, .05), 'cream', seg=12); [s.cyl(.035, .05, (.1 + x, .25 + y, .075), 'cream', seg=8, bevel=0) for x, y in ((-.18, .06), (.17, .1))]; s.at('Sit')
# A string of lamps from the awning to the bell and over the chairs ------------------------------------------------------------------------
s = Shape(); W = [(-3.6, 1.6, 2.7), (-2.25, 1.35, 2.72), (-.3, 1.5, 3.1), (1.6, 1.3, 3.1), (3.4, 1.9, 2.8)]
for x, y, z in (W[0], W[4]): s.cyl(.03, z, (x, y, z / 2), 'wooddark', seg=6, bevel=0)
for a, b in zip(W, W[1:]):
    n = 7; q = [tuple(a[k] + (b[k] - a[k]) * i / n - (.34 * math.sin(math.pi * i / n) if k == 2 else 0) for k in range(3)) for i in range(n + 1)]; [s.strip(c, d, .015, .015, 'black', 0) for c, d in zip(q, q[1:])]; [s.ball(.062, (c[0], c[1], c[2] - .07), 'lamp', seg=7) for c in q[1:-1]]
s.at('Lamps')
# What people have lost. Each stands about .3 high with its middle at the origin ------------------------------------------------------------------
def thing(n, f): s = Shape(); f(s); s.at('Lost%d' % n)
thing(0, lambda s: (s.box((.14, .34, .1), (0, 0, .02), 'coral', .04), s.box((.12, .14, .16), (0, -.09, .1), 'coral', .03), [s.cyl(.045, .05, (x * .06, y, -.07), 'mustard', rot=(0, 90, 0), seg=10, bevel=.005) for x in (-1, 1) for y in (-.11, .11)]))   # a skate
thing(1, lambda s: (s.ring(.075, .02, (0, 0, .11), 'brass', (90, 0, 0), 14, 6), s.box((.03, .03, .22), (0, 0, -.06), 'brass', .005), [s.box((.08, .03, .025), (.045, 0, z), 'brass', .004) for z in (-.15, -.09)]))   # a key
thing(2, lambda s: ([s.ring(.07, .014, (x * .085, 0, 0), 'black', (90, 0, 0), 16, 6) for x in (-1, 1)], [s.cyl(.062, .01, (x * .085, 0, 0), 'sky', rot=(90, 0, 0), seg=14, bevel=0) for x in (-1, 1)], s.box((.05, .02, .018), (0, 0, .02), 'black', 0), [s.strip((x * .155, 0, .02), (x * .15, -.18, .03), .015, .015, 'black', 0) for x in (-1, 1)]))   # spectacles
thing(3, lambda s: (s.box((.13, .06, .16), (0, 0, -.02), 'cream', .03), [s.cyl(.02, .13, (-.05 + i * .034, 0, .1 - abs(i - 1.3) * .015), 'cream', seg=8) for i in range(4)], s.cyl(.02, .1, (.085, 0, .01), 'cream', rot=(0, 50, 0), seg=8), s.box((.14, .07, .04), (0, 0, -.1), 'plum', .01)))   # a glove
thing(4, lambda s: (s.lathe([(.05, -.1), (.11, -.02), (.12, .08), (.105, .08), (.09, -.01), (.001, -.06)], (0, 0, 0), 'cream', seg=16), s.ring(.045, .014, (.14, 0, .02), 'cream', (90, 0, 0), 12, 6), s.cyl(.15, .015, (0, 0, -.11), 'teal', seg=18)))   # a cup
thing(5, lambda s: (s.box((.26, .04, .32), (0, 0, 0), 'brass', .015), s.box((.19, .045, .25), (0, 0, 0), 'cream', 0), s.ball(.05, (0, .02, .035), 'plumdark', (1, .3, 1.1), seg=10), s.box((.11, .02, .08), (0, .02, -.07), 'plumdark', .02)))   # a photograph
thing(6, lambda s: (s.box((.24, .18, .13), (0, 0, -.04), 'plum', .015), s.box((.24, .02, .16), (0, -.1, .08), 'plum', .01, (14, 0, 0)), s.cyl(.03, .1, (0, 0, .07), 'pink', r2=.01, seg=10), s.ball(.028, (0, 0, .14), 'skin', seg=8), s.box((.05, .02, .02), (.14, 0, -.04), 'brass', 0)))   # a music box
thing(7, lambda s: (s.box((.2, .28, .05), (0, 0, 0), 'navy', .01), s.box((.18, .26, .035), (.01, .005, 0), 'cream', 0), s.strip((0, -.14, .03), (0, -.22, .02), .03, .006, 'red', 0), s.box((.1, .03, .055), (0, .05, 0), 'brass', 0)))   # a small book
save(os.path.join(ROOT, 'models/evening.glb')); print('EVENING', sum(len(o.data.polygons) for o in bpy.data.objects if o.type == 'MESH'))
