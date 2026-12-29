import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from stage import *
sc = begin(); random.seed(3)
GOLD = mk('gold', 'ffc23a', .18, 1); SILVER = mk('silver', 'e9ecff', .12, 1); PINK = mk('hot', 'ff2f92', .22, .75, coat=1); VIO = mk('vio', '5a1fd0', .25, .7, coat=1); BLK = mk('blk', '0c0714', .16, 0, coat=1); CY = mk('cy', '1fe0ff', .2, .7); FUR = mk('fur', 'ff5fae', .95); BULB = mk('bulb', 'ffe2a0', glow=9); HOT = mk('hotglow', 'ff3aa0', glow=7); ICE = mk('iceglow', '5fe8ff', glow=8); WHITE = mk('white', 'fff4fb', .3)
def glam(n): return {'plum': PINK, 'plumdark': VIO, 'wooddark': GOLD, 'brass': GOLD, 'navy': SILVER, 'cream': WHITE, 'coral': PINK, 'leather': GOLD, 'leatherdark': BLK, 'steel': SILVER, 'steeldark': SILVER, 'wood': VIO, 'woodpale': GOLD, 'mustard': GOLD, 'teal': CY, 'tealdark': VIO, 'pink': PINK, 'eyebad': ICE, 'bosseye': ICE, 'eye': HOT, 'mouth': BLK, 'rubber': BLK, 'iron': BLK}.get(n)
# The stage: a mirror-black floor, a star of light, stairs
s = Shape(); s.cyl(11, .5, (0, 0, -.25), 'f', seg=72); s.cyl(7.2, .35, (0, 1, .17), 'f', seg=72)
for i in range(72): a = i * math.tau / 72; s.ball(.075, (11 * math.cos(a), 11 * math.sin(a), -.02), 'b', seg=8); s.ball(.06, (7.2 * math.cos(a), 1 + 7.2 * math.sin(a), .33), 'b', seg=8)
shape(s, 'Stage', {'f': BLK, 'b': BULB})
def star(r, k=.45, n=5): return [((r if i % 2 == 0 else r * k) * math.sin(i * math.pi / n), (r if i % 2 == 0 else r * k) * math.cos(i * math.pi / n)) for i in range(2 * n)]
s = Shape(); s.prism(star(6.6), .3, (0, 9.4, 6.0), 'v', .05); s.prism(star(5.9), .36, (0, 9.35, 6.0), 'k', .04); P = star(6.25)
for (x0, z0), (x1, z1) in zip(P, P[1:] + P[:1]):
    for t in np.arange(0, 1, .125): s.ball(.13, (x0 + (x1 - x0) * t, 9.1, 6 + z0 + (z1 - z0) * t), 'b', seg=8)
shape(s, 'Star', {'v': PINK, 'k': VIO, 'b': BULB})
# Amplifiers made of trunks, in two walls
for side in (-1, 1):
    for c in range(3):
        for r in range(3 + (c < 2)):
            s = Shape(); s.box((2.5, 1.5, 1.9), (0, 0, .95), 'k', .1); s.cyl(.66, .1, (0, -.76, .95), 'g', rot=(90, 0, 0), seg=28); s.cyl(.5, .14, (0, -.77, .95), 'k', r2=.3, rot=(90, 0, 0), seg=28); s.ball(.17, (0, -.82, .95), 'c', seg=14)
            for x in (-1, 1):
                for z in (.16, 1.74): s.box((.34, 1.56, .34), (x * 1.1, 0, z), 'g', .07)
            shape(s, 'Amp', {'k': BLK, 'g': GOLD, 'c': HOT if (c + r) % 2 else ICE}, (side * (7.2 + c * 2.35), 6.2 - c * 1.5, r * 1.95), (0, 0, -side * 22))
# The headliner
w = put_in('Wardrobe', (0, 4.6, .34), 180, 1.28, glam); p = parts(w); p['ArmL'].rotation_euler = (2.5, -.35, 0); p['ArmR'].rotation_euler = (2.2, .5, 0); p['DoorL'].rotation_euler.z = .1; p['DoorR'].rotation_euler.z = -.1
s = Shape()   # a boa, and glitter on the doors
for i in range(230): t = i / 229; a = -2.2 + t * 4.4; s.ball(random.uniform(.17, .3), (2.35 * math.sin(a) + random.uniform(-.12, .12), 3.2 - 1.05 * math.cos(a) * .55 + random.uniform(-.12, .12), 4.15 - 1.5 * math.cos(a * .72) ** 2 + random.uniform(-.13, .13)), 'f', seg=8)
shape(s, 'Boa', {'f': FUR}); s = Shape()
for i in range(150): s.prism(star(random.uniform(.05, .13), .4, 4), .02, (random.uniform(-9, 9), random.uniform(-3, 5), random.uniform(1, 10)), random.choice('gpc'), 0, (random.uniform(0, 90), 0, random.uniform(0, 180)))
shape(s, 'Confetti', {'g': BULB, 'p': HOT, 'c': ICE})
# The band
HP = {'steel': mk('hs', 'f4f5ff', .22, .3), 'steeldark': mk('hs2', 'b9b4ff', .25, .3), 'leather': mk('hg', 'ffc648', .3, .35), 'leatherdark': mk('hp', 'ff3f9e', .35, .2), 'navy': mk('hv', '7a3cff', .3, .2), 'mustard': mk('hw', 'fff4fb', .4), 'teal': mk('hc', '35e4ff', .3, .2), 'tealdark': mk('hc2', '1a9fd0', .3, .2), 'cream': mk('hw', 'fff4fb', .4)}
h = hero((-3.5, -3.6, .02), -30, 1.75, 'swing', 'queue', 'mirror', 'ff5fae', lambda n: HP.get(n, None if n == 'Tint' else glam(n)))
hero((3.9, -3.2, .9), 34, 1.65, 'leap', 'splitter', 'spring', '35e4ff', lambda n: HP.get(n, None if n == 'Tint' else glam(n)))
put_in('Snapcase', (-6.6, -1.4, .1), -140, 1.35, glam, .8); put_in('Snapcase', (7.0, -1.8, .1), 140, 1.3, glam, .6); put_in('Hatbox', (4.6, 1.6, 3.7), 150, 1.5, glam, .5); put_in('Hatbox', (-4.7, 1.9, 4.3), 215, 1.4, glam, .5); put_in('Purse', (.3, -4.4, .02), 178, 1.6, glam, .7)
s = Shape(); [s.ball(.42, (x, -8.2 + random.uniform(-.7, .7), random.uniform(-.9, -.35)), 'k', (1, 1, 1.15)) for x in np.arange(-11, 11.1, 1.15)]   # the crowd: helmets and handles
for x in np.arange(-10.5, 11, 1.9): s.ring(.3, .07, (x, -8.0, .25 + random.uniform(-.2, .2)), 'k', (90, 0, random.uniform(-30, 30)), 14, 6, 180)
shape(s, 'Crowd', {'k': mk('crowd', '07040c', .7)})
world('12061f', '4a1a70', .9); sc.world.node_tree.nodes.new('ShaderNodeVolumePrincipled'); v = sc.world.node_tree.nodes['Principled Volume']; v.inputs['Density'].default_value = .014; sc.world.node_tree.links.new(v.outputs[0], sc.world.node_tree.nodes['World Output'].inputs['Volume']); sc.eevee.volumetric_end = 45; sc.eevee.volumetric_tile_size = '4'
for x, c, tx in ((-9, 'ff2f92', 1.5), (-5, 'ffb52e', -3), (-1.7, '8a3cff', 2.2), (1.7, '1fe0ff', -2.2), (5, 'ff2f92', 3), (9, 'ffb52e', -1.5)): light('SPOT', (x, 7.5, 13), (tx, -1.5, 0), 5200, c, .15, 17, .25)
light('AREA', (-3, -11, 7), (0, 0, 2), 260, 'ffd9ee', 6); light('AREA', (6, -8, 4), (2, 0, 1.5), 120, '7fdcff', 4); light('POINT', (0, 7.5, 6), (0, 0, 0), 900, 'ff3aa0', 1)
light('AREA', (-5, -11, 4), (-3.4, -3, 1.6), 170, 'fff0f6', 2.5); light('AREA', (5.5, -11, 4), (3.8, -3, 2), 160, 'eaf6ff', 2.5); light('AREA', (0, -9, 3), (0, 4, 4), 210, 'ffd0e6', 3); light('SPOT', (-4, -10, 9), (0, 4, 3.6), 2600, 'ffc4e2', .4, 30, .5); light('SPOT', (4, -10, 9), (0, 4, 3.6), 2000, 'c9b4ff', .4, 30, .5); light('AREA', (-11, -4, 7), (-9, 5, 3), 420, 'ff9ad0', 4); light('AREA', (11, -4, 7), (9, 5, 3), 420, 'a9c4ff', 4); camera((0, -19, 2.7), (0, 1.5, 4.05), 48); a = render('glam', exposure=.3); a = glow(a, .8, (3, 12, 50), .34); H2, W2 = a.shape[:2]; r = np.random.default_rng(2)
for i in range(46):   # lens stars on the brightest points
    m = a.sum(-1); y, x = np.unravel_index(np.argmax(m * (r.random(m.shape) > .93) * (np.arange(H2)[:, None] < 700)), m.shape); L = r.integers(9, 30)
    for d in range(-L, L + 1): k = (1 - abs(d) / (L + 1)) ** 2 * .9; a[min(max(y + d, 0), H2 - 1), x] += k; a[y, min(max(x + d, 0), W2 - 1)] += k
finish(vignette(a, .35), '5_glam_rock')
