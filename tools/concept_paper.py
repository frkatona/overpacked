import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from stage import *
# A pop-up world of card. Somebody has cut the sky, and behind it is the machine that prints the luggage: punched tape and bar codes.
sc = begin(); random.seed(6); rng = np.random.default_rng(6)
pics = dict(hero=cutout(hero((0, 0, 0), -118, 1, 'leap', 'porter', None, '3f9d96'), 2.2, name='h1'), mate=cutout(hero((0, 0, 0), -40, 1, 'ready', 'dirk', 'compass', 'e0694a'), 2.1, name='h2'), snap=cutout(put_in('Snapcase', yaw=28, open_=.8), 1.5, name='m1'), hat=cutout(put_in('Hatbox', yaw=20, open_=.5), 1.2, name='m2'), duf=cutout(put_in('Duffel', yaw=50), 1.4, name='m3'), trunk=cutout(put_in('Trunk', yaw=22, open_=.5), 2.4, name='m4'), blank=cutout(put_in('Snapcase', yaw=0, open_=0, f=lambda n: mk('g' + n, {'coral': '8f8a94', 'eyebad': 'efece6', 'white': 'efece6'}.get(n, '6b6670'), .9)), 1.4, name='m5'))
P = {k: mk(k, h, .95) for k, h in dict(sky='a9d6dc', skyb='f3ead6', kraft='c99d68', kraft2='b98a55', cream='f6ecd4', hill='8fbf7a', hill2='6fa86a', hill3='bcd48d', coral='e8765a', must='edbb4c', plum='8a5a92', stone='b4aebd', stone2='948da3', white='fffdf6', ink='1a1420', tape='2a2030', brick='7a6f8a').items()}; P['amber'] = mk('amber', 'ffb03a', glow=8); P['rose'] = mk('rose', 'ff4f7a', glow=7); P['void'] = mk('void', '120c18', 1)
S0 = lambda: Shape()
# The table and the ground
s = S0(); s.box((60, 40, .2), (0, 8, -.1), 'kraft', 0); shape(s, 'Ground', P); s = S0(); s.box((60, .02, .02), (0, .4, .012), 'kraft2', 0); s.box((60, .03, .02), (0, 6.2, .012), 'kraft2', 0); shape(s, 'Folds', P)
def sheet(pts, y, col, t=.06, edge='white', z=0): s = S0(); s.prism(pts, t, (0, y, z), col, 0); s.prism([(x + (0), q + .09) for x, q in pts], t * .7, (0, y + t, z), edge, 0); return shape(s, 'Sheet', P)
def hill(y, base, amp, col, f, ph): sheet([(-24, 0)] + [(x, base + amp * math.sin(x * f + ph) + amp * .4 * math.sin(x * f * 2.3 + ph * 2)) for x in np.arange(-24, 24.1, .5)] + [(24, 0)], y, col)
hill(8.6, 2.6, .8, 'hill3', .35, .6); hill(7.0, 1.7, .6, 'hill', .42, 2.2); hill(5.4, .8, .35, 'hill2', .6, 4.0)
# A card tower and card stacks of cases
def tower(x, y, w, h, col):
    s = S0(); s.box((w, .08, h), (x, y, h / 2), col, 0); s.box((w + .14, .05, h + .07), (x, y + .07, h / 2), 'white', 0)
    for r in range(int(h / .42)):
        for c in range(4): s.box((w / 4.6, .05, .3), (x - w / 2 + (c + .5 + .22 * (r % 2)) * w / 4.4, y - .05, .24 + r * .42), 'stone2', 0)
    for i in range(5): s.box((w / 7, .1, .35), (x - w / 2 + (i + .5) * w / 5, y, h + .17), col, 0)
    shape(s, 'Tower', P)
tower(-7.6, 4.2, 2.6, 5.0, 'stone'); tower(-10.6, 5.0, 2.2, 3.4, 'stone')
for x, y, cols in ((-4.3, 3.3, ('coral', 'must')), (9.8, 3.4, ('plum', 'coral', 'must')), (12.2, 4.4, ('must', 'plum'))):
    s = S0()
    for i, c in enumerate(cols): s.box((2.1 - .25 * i, .08, .8), (.12 * i, 0, .4 + i * .82), c, 0); s.box((2.2 - .25 * i, .05, .88), (.12 * i, .07, .4 + i * .82), 'white', 0); [s.box((.16, .1, .8), (.12 * i + k * .5, -.01, .4 + i * .82), 'kraft2', 0) for k in (-1, 1)]
    shape(s, 'Cases', P, (x, y, 0))
for x, z, k in ((-10, 8.6, 1.3), (-4.6, 9.6, 1.), (11.8, 9.2, 1.1)):
    s = S0(); [s.cyl(r * k, .06, (dx * k, 0, dz * k), 'white', rot=(90, 0, 0), bevel=0, seg=28) for dx, dz, r in ((-1, 0, .6), (0, .3, .85), (1, .05, .65), (.3, -.15, .6))]; s.box((.02, .02, 8), (0, 0, 4), 'kraft2', 0); shape(s, 'Cloud', P, (x, 9.4, z))
# The sky, with a long cut in it that curls open
A, Bp = Vector((-2.6, 2.6)), Vector((8.6, 9.6)); D = (Bp - A).normalized(); Nn = Vector((-D.y, D.x)); Ln = (Bp - A).length; gap = lambda t: 1.75 * math.sin(math.pi * min(1, max(0, t))) ** .75
def lens(side, n=48): return [A + D * Ln * i / n + Nn * side * gap(i / n) for i in range(n + 1)]
def mesh(name, v, f, m): me = bpy.data.meshes.new(name); me.from_pydata(v, [], f); me.materials.append(m); [setattr(p, 'use_smooth', True) for p in me.polygons]; o = bpy.data.objects.new(name, me); sc.collection.objects.link(o); return o
Y = 11.; up, dn = lens(1), lens(-1); far = lambda p, s: Vector((p.x, p.y)) + Nn * s * 40
for side, L in ((1, up), (-1, dn)): v = [(p.x, Y, p.y) for p in L] + [(far(p, side).x, Y, far(p, side).y) for p in L]; n = len(L); mesh('Sky', v, [(i, i + 1, n + i + 1, n + i) for i in range(n - 1)], P['sky'])
for e, d in ((A, -1), (Bp, 1)): v = [(*(e + Nn * 40),), (*(e - Nn * 40),), (*(e + D * d * 40 - Nn * 40),), (*(e + D * d * 40 + Nn * 40),)]; mesh('Sky', [(x, Y, z) for x, z in v], [(0, 1, 2, 3)], P['sky'])
for side, L in ((1, up), (-1, dn)):   # the flaps
    rows = []; m = 14
    for j in range(m + 1):
        th = 3.6 * j / m; rows.append([(p + Nn * side * (.62 * gap(i / 48) * .8 * (math.sin(th) * -.9)) , -(1 - math.cos(th)) * .62 * gap(i / 48) * .8) for i, p in enumerate(L)])
    v = [(q.x, Y - .02 + y, q.y) for r in rows for q, y in r]; n = len(L); f = [(j * n + i, j * n + i + 1, (j + 1) * n + i + 1, (j + 1) * n + i) for j in range(m) for i in range(n - 1)]; mesh('Flap', v, f, P['skyb'])
# Behind: tape, holes, bars
s = S0(); s.box((60, .1, 40), (0, 24, 8), 'void', 0); shape(s, 'Void', P); s = S0()
for i in range(26):
    x = -7 + i * .82; y = 13.4 + (i * 7 % 5) * 1.3; z0 = rng.uniform(-2, 2); s.box((.6, .03, 24), (x, y, 8), 'tape' if i % 3 else 'cream', 0)
    for k in range(60):
        z = z0 + k * .3
        if i % 3:
            for c in range(3):
                if rng.random() < .55: s.cyl(.052, .05, (x - .18 + c * .18, y - .02, z), 'amber' if i % 3 == 1 else 'rose', rot=(90, 0, 0), bevel=0, seg=8)
        else: s.box((.46, .05, rng.choice([.04, .08, .15])), (x, y - .02, z), 'ink', 0)
shape(s, 'Tapes', P); light('POINT', (3, 12.6, 6.4), (0, 0, 0), 700, 'ffae5a', 1.2); light('POINT', (6, 9.8, 7.4), (0, 0, 0), 60, 'ff7a9a', .6)
# The company
stand(pics['hero'], (-3.1, 3.0, 1.55), 6, 0, 1.45, flip=True, back='fffdf6'); stand(pics['mate'], (-5.0, -1.2, 0), -8, 0, 1.3); stand(pics['trunk'], (4.6, 1.4, 0), 8, 0, 1.35); stand(pics['duf'], (1.2, -1.0, 0), 14, 0, 1.25); stand(pics['snap'], (7.9, -1.4, 0), 10, 0, 1.2); stand(pics['hat'], (-1.6, .8, .02), -6, -68, 1.1)
for i in range(7):   # not finished yet: all alike, and already numbered
    x = 2.2 + i * 1.75; stand(pics['blank'], (x, 5.0, .85), 0, 0, .95); s = S0(); [s.box((w, .02, .26), (-.3 + j * .075, 0, 0), 'ink', 0) for j, w in enumerate([.03, .05, .02, .05, .03, .02, .05, .03, .05])]; s.box((.8, .012, .36), (0, .012, 0), 'white', 0); shape(s, 'Bar', P, (x, 4.93, 1.08))
for i in range(26): s = S0(); s.box((.12, .12, .012), (0, 0, 0), random.choice(['sky', 'skyb', 'white']), 0); shape(s, 'Snip', P, (random.uniform(-4, 5), random.uniform(1, 9), random.uniform(1.5, 8)), (random.uniform(0, 180), random.uniform(0, 180), 0))
world('6d7384', 'cfd8e4', .55); light('SUN', (-9, -9, 13), (0, 2, 0), 3.4, 'ffe9c8', 1.6); light('AREA', (-2, -12, 9), (0, 3, 3), 500, 'fff4e4', 8)
camera((-.4, -17.5, 5.4), (.9, 4.5, 3.45), 52, focus=20.4, f=1.1); a = render('paper', exposure=1.05, look='AgX - Punchy'); a = glow(a, .85, (4, 22), .35); g = fractal(H, W, 9, (.8, 2, 7)); a *= 1 + (g * .016)[..., None]
plate(44, 40, 300, 74, 'fffdf6', 10); plate(50, 46, 288, 62, 'e8765a', 7); say('Page 3 of 3', 74, 87, 30, 'fffdf6', ROOT.replace('\\', '/') + '/fonts/ComicNeue-Regular.ttf'); say('Something is printed on the back.', 50, 144, 22, '3a2a36', ROOT.replace('\\', '/') + '/fonts/ComicNeue-Regular.ttf')
finish(vignette(a, .28), '4_paper_world_with_a_machine_behind_it')
