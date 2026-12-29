import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from stage import *
sc = begin(); random.seed(8); sc.eevee.use_raytracing = False
W_ = mk('floor', 'dfe5ec', .35); GL = mk('glass', 'cfe4f2', .04, alpha=.13); EDGE = mk('edge', 'f4fbff', .1, glow=.6); WARM = mk('warm', 'ffb25a', glow=7)
s = Shape(); s.box((160, 160, .2), (0, 0, -.1), 'f', 0); shape(s, 'Floor', {'f': W_})
# Privacy: a house of suitcases with the curtain drawn, and a light on inside
def case(s, w, d, h, loc, col, yaw=0):
    s.box((w, d, h), loc, col, .08, (0, 0, yaw)); c, q = math.cos(math.radians(yaw)), math.sin(math.radians(yaw)); p = lambda a, b, e: (loc[0] + a * c - b * q, loc[1] + a * q + b * c, loc[2] + e)
    for k in (-.3, .3): s.box((.12, d + .05, h + .05), p(w * k, 0, 0), 'leatherdark', .02, (0, 0, yaw))
    for a in (-1, 1):
        for b in (-1, 1):
            for e in (-1, 1): s.box((.18, .18, .18), p(a * (w / 2 - .06), b * (d / 2 - .06), e * (h / 2 - .06)), 'brass', .04, (0, 0, yaw))
s = Shape(); cols = ['coral', 'plum', 'leather', 'navy', 'tealdark', 'red', 'mustard']; z = 0
for k in range(5):
    h = .78; random.shuffle(cols); x = -2.6
    for j in range(3):
        w = [1.75, 1.6, 1.85][(j + k) % 3]; cx = x + w / 2; x += w
        if not (k in (1, 2, 3) and -1.1 < cx < 1.1): case(s, w - .05, 1.15, h - .04, (cx, -2.4, z + h / 2), cols[j])
    for sd in (-1, 1):
        for j in range(2): case(s, 1.95, 1.05, h - .04, (sd * 2.35, -.85 + j * 2.0, z + h / 2), cols[3 + j], 90)
    for j in range(3): case(s, 1.7, 1.0, h - .04, (-1.75 + j * 1.75, 2.35, z + h / 2), cols[(j + 2) % 7])
    z += h
for j in range(4): case(s, 5.9, 1.35, .42, (0, -2.1 + j * 1.4, z + .21), cols[j])
for i in range(15): s.box((.16, .12, 2.3), (-1.08 + i * .154, -2.2 + .06 * (i % 2), 1.98), 'curtain', .05)
s.box((2.3, .3, .1), (0, -2.75, .82), 'woodpale', .03); s.cyl(.05, 2.5, (0, -2.45, 3.12), 'brass', rot=(0, 90, 0))
house = shape(s, 'House', {'curtain': mk('curtain', 'ffd9a0', .8, glow=1.5)}, (-6.2, 1.5, 0), (0, 0, 14)); light('POINT', (-6.2, .8, 2.2), (0, 0, 0), 260, 'ffa04a', .4); light('AREA', (-6.9, -2.6, 2.1), (-8.2, -8, 0), 190, 'ff9a3c', 1.6)
# On the curtain, only a shape: somebody sitting down with a cup
s = Shape(); s.ball(.34, (0, 0, .62), 'k', (1, .15, 1.05)); s.box((.85, .05, .75), (0, 0, .05), 'k', .02, top=(.7, 1)); s.ball(.13, (-.1, 0, 1.03), 'k', (.6, .2, 1)); s.box((.2, .04, .2), (.62, 0, .3), 'k', .03); s.box((.35, .04, .1), (.42, 0, .22), 'k', .03, (0, -18, 0)); shape(s, 'Shadow', {'k': mk('shade', '8a4020', 1, glow=.25)}, (-6.2 + .02 + 2.36 * math.sin(math.radians(14)), 1.5 - 2.36 * math.cos(math.radians(14)), 1.25), (0, 0, 14)).scale = (.8, 1, .8)
# Watchers, who can see nothing
for n, x, y, yaw, k in (('Snapcase', -9.5, -3.4, -32, 1.05), ('Snapcase', -4.0, -4.0, 38, 1.), ('Hatbox', -8.6, -4.6, -20, 1.), ('Purse', -5.9, -4.9, 6, 1.2), ('Duffel', -2.6, -2.1, 62, 1.)): put_in(n, (x, y, 1.7 if n == 'Hatbox' else 0), yaw, k, None, .1)
# Isolation: a glass box with nothing round it. Everybody could look. Nobody is there.
s = Shape(); a, b = 1.75, 3.5; [s.box((.05, .05, b), (x * a, y * a, b / 2), 'e', .01) for x in (-1, 1) for y in (-1, 1)]; [s.box((2 * a, .05, .05), (0, y * a, z), 'e', .01) or s.box((.05, 2 * a, .05), (y * a, 0, z), 'e', .01) for y in (-1, 1) for z in (.03, b)]
shape(s, 'Frame', {'e': EDGE}, (8.2, 2.2, 0), (0, 0, -20)); s = Shape(); s.box((2 * a, .02, b), (0, -a, b / 2), 'g', 0); s.box((2 * a, .02, b), (0, a, b / 2), 'g', 0); s.box((.02, 2 * a, b), (-a, 0, b / 2), 'g', 0); s.box((.02, 2 * a, b), (a, 0, b / 2), 'g', 0); shape(s, 'Glass', {'g': GL}, (8.2, 2.2, 0), (0, 0, -20))
hero((8.2, 2.2, .06), 162, 1.2, 'slump', 'porter', None, '8fa3b8', lambda n: mk('grey' + n, {'leather': '8d8f98', 'leatherdark': '5e626d', 'mustard': 'a5a698', 'teal': '8ba0ac', 'tealdark': '6d8290', 'navy': '66738a'}.get(n, 'c4ccd6'), .7) if n in ('leather', 'leatherdark', 'mustard', 'teal', 'tealdark', 'navy') else None)
for i, (x, y) in enumerate([(17, 17), (24, 30), (10, 34), (34, 20), (-3, 42), (22, 50), (40, 44)]):   # and more of them, all the way back
    s = Shape(); [s.box((.05, .05, b), (p * a, q * a, b / 2), 'e', .01) for p in (-1, 1) for q in (-1, 1)]; [s.box((2 * a, .05, .05), (0, q * a, z), 'e', .01) or s.box((.05, 2 * a, .05), (q * a, 0, z), 'e', .01) for q in (-1, 1) for z in (.03, b)]; shape(s, 'Frame', {'e': EDGE}, (x, y, 0), (0, 0, random.uniform(0, 90))); hero((x, y, 0), random.uniform(0, 360), 1.2, 'slump', None, None, 'aab6c4', lambda n: mk('far', 'b3bfcb', .8))
world('c9d6e2', '8fa9c4', .62, 'dfe8ef'); light('SUN', (14, -4, 9), (0, 0, 0), 2.3, 'dcebff', 1.2); sc.world.mist_settings.start = 20
camera((.5, -25.5, 5.6), (.5, 3.0, 2.3), 51); v = render('priv', exposure=.15); v = glow(v, .82, (5, 26), .3); y, x = np.mgrid[0:1:H * 1j, 0:1:W * 1j]; far = np.clip((.50 - y) / .2, 0, 1)[..., None]
mask = np.clip((.52 - x) / .2, 0, 1); mask = (mask * mask * (3 - 2 * mask))[..., None]; v = v * (1 - mask) + (v ** 1.12 * np.array([1.04, .84, .72])) * mask; g = v.mean(-1, keepdims=True); v = v * mask + (g + (v - g) * .75) * np.array([.985, 1.01, 1.035]) * (1 - mask); v += (rough(H, W, .7, 2) * .004)[..., None]
say('Door shut by you:  +3 health a second', 70, 838, 25, 'ffe2b8', 'segoeui.ttf'); say('Door shut on you:  -3 health a second', 1530, 838, 25, '3e4c5e', 'segoeui.ttf', 'RIGHT'); finish(vignette(v, .3), '3_privacy_vs_isolation')
