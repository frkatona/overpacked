import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from stage import *
# Three in the morning. The files go up further than the building does.
sc = begin(); random.seed(21)
P = {k: mk(k, h, r, m) for k, h, r, m in (('cab', '66736c', .5, .3), ('cab2', '55625f', .5, .3), ('face', '7b8a81', .45, .3), ('pull', 'c9cfc8', .25, .9), ('paper', 'e9ebdf', .9, 0), ('paper2', 'd6dccb', .9, 0), ('desk', '4a2c1f', .35, 0), ('desk2', '6a4030', .35, 0), ('blk', '14161c', .4, 0), ('red', '8c2f2b', .7, 0), ('grn', '2f4f41', .7, 0), ('gold', 'c8a24a', .3, .9), ('folder', 'b8864f', .85, 0), ('suit', '2c3442', .85, 0), ('shirt', 'e4e8ea', .8, 0), ('stone', '3c4a48', .8, 0), ('mug', 'e8e2d2', .4, 0), ('cof', '2a1710', .2, 0))}; P['tube'] = mk('tube', 'd6ffe4', glow=7); P['lamp'] = mk('lampg', 'ffc27a', glow=9); P['clock'] = mk('clock', 'eaf6dc', glow=1.7); P['door'] = mk('doorl', '9fe6ff', glow=5); P['shade'] = mk('shadeg', '2f7a56', .25, glow=.12); P['screen'] = mk('screen', '9fd8c4', glow=1.6)
# A sea of paper
s = Shape(); n = 0
for i in range(1500):
    x, y = random.uniform(-34, 34), random.uniform(-13, 60) ; z = -2.2 + .8 * math.sin(x * .35 + y * .2) + .6 * math.sin(y * .5 - x * .15) + random.uniform(-.15, .15); s.box((1.25, 1.65, .015), (x, y, z), 'paper' if i % 3 else 'paper2', 0, (random.uniform(-22, 22), random.uniform(-22, 22), random.uniform(0, 180)))
shape(s, 'Sea', P); s = Shape(); s.box((120, 120, .1), (0, 30, -3.6), 'stone', 0); shape(s, 'Bed', P)
def cabinet(x, y, tall, yaw, z0=-3.2, open_=()):
    s = Shape(); s.box((1.9, 2.1, tall * 1.1), (0, 0, tall * .55), 'cab' if tall % 2 else 'cab2', .04)
    for k in range(tall):
        d = open_[k % len(open_)] if open_ and random.random() < .4 else 0; s.box((1.72, .12 + d, 1.0), (0, -1.07 - d / 2, .55 + k * 1.1), 'face', .03); s.box((.5, .1, .09), (0, -1.17 - d, .72 + k * 1.1), 'pull', .02); s.box((.42, .03, .2), (0, -1.14 - d, .42 + k * 1.1), 'paper', .01)
        if d: [s.box((1.4, .05, .95), (0, -1.0 - q * d, .72 + k * 1.1), 'folder' if j % 2 else 'paper', .01, (random.uniform(-8, 8), 0, 0)) for j, q in enumerate(np.arange(.12, .95, .14))]
    shape(s, 'Cabinet', P, (x, y, z0), (0, 0, yaw))
for x, y, t, yaw in ((-13.5, 9, 14, 24), (-11.3, 11, 19, 10), (-16.2, 6.5, 9, 34), (-9.0, 15, 24, 4), (13.2, 8, 13, -26), (11.2, 11.5, 20, -12), (15.8, 5.2, 8, -36), (8.6, 16.5, 26, -5), (-5.6, 23, 30, 2), (5.4, 25, 32, -2), (-19, 17, 26, 20), (19, 16, 27, -20)): cabinet(x, y, t, yaw, open_=(1.5, .9, 1.9))
# Ceiling lights, going on for ever
s = Shape(); [s.box((3.0, 1.0, .08), (x, y, 17.5 + .02 * y), 'tube', .02) for x in (-15, -9, -3, 3, 9, 15) for y in range(2, 75, 7) if random.random() < .86]; shape(s, 'Tubes', P)
# A clock with no hands; every tenth of an hour is marked
s = Shape(); s.cyl(3.5, .3, (0, 0, 0), 'gold', rot=(90, 0, 0), seg=64); s.cyl(3.2, .36, (0, 0, 0), 'clock', rot=(90, 0, 0), seg=64)
for i in range(60): a = i * math.tau / 60; L = .5 if i % 6 == 0 else .2; s.box((.13 if i % 6 == 0 else .05, .05, L), ((2.95 - L / 2) * math.sin(a), -.2, (2.95 - L / 2) * math.cos(a)), 'blk', 0, (0, math.degrees(a), 0))
s.cyl(.17, .1, (0, -.22, 0), 'blk', rot=(90, 0, 0)); [s.text('.%d' % ((i % 10) or 10) if i % 10 else '1.0', .5, (2.0 * math.sin(i * math.tau / 10), -.2, 2.0 * math.cos(i * math.tau / 10)), 'blk', (90, 0, 0), .01, WF + 'georgia.ttf') for i in range(1, 11)]; shape(s, 'Clock', P, (0, 21, 11.6))
# The partner: the wardrobe, buttoned into a suit, with a stamp
W2 = put_in('Wardrobe', (0, 12.5, -2.6), 180, 1.75, lambda n: {'plum': P['suit'], 'plumdark': P['blk'], 'navy': P['suit'], 'mustard': P['shirt'], 'wooddark': P['desk'], 'bosseye': mk('tired', 'd8ffd0', glow=5), 'coral': P['suit'], 'teal': P['suit'], 'brass': P['gold']}.get(n)); q = parts(W2); q['ArmL'].rotation_euler = (1.35, 0, -.2); q['ArmR'].rotation_euler = (2.35, 0, .15)
s = Shape(); s.prism([(-.62, 0), (.62, 0), (.0, -1.5)], .12, (0, 0, 0), 'shirt', .02); s.prism([(-.2, 0), (.2, 0), (.14, -.32), (.3, -2.6), (0, -3.0), (-.3, -2.6), (-.14, -.32)], .16, (0, -.08, -.02), 'red', .02); shape(s, 'Tie', P, (0, 10.75, 3.85))
s = Shape(); s.cyl(.3, 1.2, (0, 0, .9), 'desk2', seg=16); s.ball(.42, (0, 0, 1.6), 'desk2'); s.box((2.3, 1.1, .5), (0, 0, .1), 'desk', .06); s.box((2.2, 1.0, .12), (0, 0, -.2), 'red', .02); shape(s, 'Stamp', P, (3.15, 8.3, 6.5), (-14, 8, 0))
# His desk, on top of his own cabinet, in the only warm light there is
D = (-2.4, -1.4, 1.2); s = Shape(); s.box((5.2, 2.7, .22), (0, 0, 0), 'desk2', .05); [s.box((1.2, 2.3, 1.7), (x, 0, -.95), 'desk', .04) for x in (-1.85, 1.85)]; s.box((5.4, 3.0, .3), (0, 0, -1.9), 'cab', .04); s.box((4.8, 2.6, 5), (0, 0, -4.5), 'cab2', .04)
z = .12
for i in range(17): s.box((1.0, 1.35, .09), (-1.75 + random.uniform(-.06, .06), .3 + random.uniform(-.06, .06), z + i * .1), random.choice(['paper', 'paper2', 'folder', 'paper']), .005, (0, 0, random.uniform(-7, 7)))
for i in range(9): s.box((1.0, 1.35, .13), (2.0 + random.uniform(-.06, .06), .1, z + .02 + i * .15), ['red', 'grn', 'folder'][i % 3], .02, (0, 0, random.uniform(-6, 6)))
s.cyl(.3, .06, (1.0, .95, .15), 'gold', seg=20); s.cyl(.03, 1.3, (1.0, .95, .8), 'gold', seg=8); s.cyl(.62, .3, (.85, .7, 1.52), 'shade', r2=.3, rot=(12, 0, 0), seg=24); s.ball(.14, (.85, .67, 1.36), 'lamp'); s.cyl(.15, .3, (-.75, -.75, .27), 'mug', seg=18); s.cyl(.13, .02, (-.75, -.75, .42), 'cof', seg=16); [s.cyl(.15, .3, (x, y, .27), 'mug', seg=18) for x, y in ((-1.05, -.95), (-.6, -1.05))]
shape(s, 'Desk', P, D); light('POINT', (D[0] + .55, D[1] - .1, D[2] + 1.25), (0, 0, 0), 120, 'ffb765', .12); light('SPOT', (D[0] + .6, D[1] + .4, D[2] + 3.2), (D[0] - .1, D[1] - .2, D[2]), 420, 'ffbe74', .2, 74, .7)
h = hero((D[0] - .3, D[1] + 1.1, D[2] - .62), 180, 1.55, 'sit', None, None, 'e4e8ea', lambda n: {'navy': P['suit'], 'leatherdark': P['blk'], 'teal': P['paper'], 'tealdark': P['paper2']}.get(n)); q = parts(h); q['Torso'].rotation_euler = (-.42, 0, .1); q['Head'].rotation_euler = (-.55, .25, .1); q['ArmL'].rotation_euler = (1.1, 0, -.5); q['ArmR'].rotation_euler = (1.0, 0, .5)
s = Shape(); s.prism([(-.06, 0), (.06, 0), (.045, -.1), (.1, -.42), (0, -.52), (-.1, -.42), (-.045, -.1)], .03, (0, 0, 0), 'red', .004); o = shape(s, 'Tie2', P); o.parent = q['Torso']; o.location = (0, .3, .42); o.rotation_euler.x = -.1
g = clone(SRC['porter']); g.location = (D[0] + 1.1, D[1] - .75, D[2] + .2); g.rotation_euler = (math.radians(90), 0, math.radians(68)); g.scale = [1.25] * 3
# Briefs, coming for him
brief = lambda n: {'coral': mk('case', '23201f', .35, coat=.4), 'leatherdark': mk('strap', '3b2a22', .5), 'eyebad': mk('redeye', 'ff6a4a', glow=6), 'tongue': P['paper'], 'plum': P['blk'], 'pink': P['paper2'], 'plumdark': P['folder']}.get(n)
for x, y, z, yaw, k in ((3.2, -.3, -.9, 118, 1.5), (5.6, 1.8, -1.0, 128, 1.45), (4.6, -3.0, -1.2, 92, 1.4), (7.9, .2, -1.0, 112, 1.35), (-7.6, 1.6, -1.0, 238, 1.45), (-9.6, -1.0, -1.0, 262, 1.4), (7.2, 4.6, -1.0, 140, 1.4)): put_in('Snapcase', (x, y, z), yaw, k, brief, random.uniform(.5, .95), tilt=(random.uniform(-6, 12), random.uniform(-6, 6)))
s = Shape(); [s.box((.95, 1.3, .012), (x, y, z), 'paper', 0, (random.uniform(0, 180), random.uniform(0, 180), random.uniform(0, 180))) for x, y, z in ((random.uniform(-13, 13), random.uniform(3, 18), random.uniform(1, 14)) for _ in range(95)) if not (abs(x) < 3.6 and z < 8) and not (4.5 < x < 10.5 and z < 10.5) and not (abs(x) < 4.2 and z > 7.5 and y > 6)]; shape(s, 'Loose', P)
# The way out: steps of law books, going up to a door with the sea behind it
s = Shape(); [s.box((1.7, .75, .42), (0, i * .72, i * .46), ['red', 'grn', 'desk2', 'folder'][i % 4], .05, (0, 0, random.uniform(-7, 7))) for i in range(15)]; [s.box((.05, .77, .3), (-.8, i * .72, i * .46), 'gold', 0) for i in range(15)]; s.box((1.7, .12, 3.0), (0, 11.3, 8.2), 'door', .02); [s.box((.2, .3, 3.3), (x, 11.3, 8.2), 'desk2', .03) for x in (-.95, .95)]; s.box((2.1, .3, .2), (0, 11.3, 9.8), 'desk2', .03); shape(s, 'Steps', P, (8.6, 2.0, -1.2), (0, 0, -8)); light('SPOT', (10.2, 12.4, 8.2), (7.2, 1, -1), 1500, '8fdcff', .5, 60, .8)
w = world('0b1413', '1d2f2b', .55); n = w.node_tree.nodes.new('ShaderNodeVolumePrincipled'); n.inputs['Density'].default_value = .011; n.inputs['Color'].default_value = (*lin('b8d8c4'), 1); w.node_tree.links.new(n.outputs[0], w.node_tree.nodes['World Output'].inputs['Volume']); sc.eevee.volumetric_end = 80; sc.eevee.volumetric_tile_size = '4'
light('AREA', (D[0] - .3, D[1] - 2.6, D[2] + 1.6), (D[0] - .3, D[1] + 1, D[2] + .6), 60, 'ffcf98', 1.2); light('AREA', (0, 9, 17), (0, 9, 0), 2600, 'c2f2d2', 16); light('AREA', (-4, -12, 10), (-1, 4, 2), 420, 'a8cfc8', 8); light('SPOT', (0, 5, 16), (0, 12, 3), 2600, 'd8ffe2', .6, 50, .6)
camera((-.4, -15.5, 5.2), (.5, 8, 4.0), 55); a = render('law', exposure=.55, look='AgX - Medium High Contrast'); a = glow(a, .74, (4, 20, 70), .5); a = a * np.array([.97, 1.02, .97])
plate(486, 842, 628, 38, '0b1413', 10, .6); say('HOURS BILLED', 60, 64, 17, 'cfe3d2', 'georgia.ttf'); say('2,417.6', 60, 104, 38, 'f3f7ec', 'georgia.ttf'); say('HOURS SLEPT', 1540, 64, 17, 'cfe3d2', 'georgia.ttf', 'RIGHT'); say('0.3', 1540, 104, 38, 'ffb98a', 'georgia.ttf', 'RIGHT'); say('New objective:  remember why you wanted this', 800, 868, 25, 'f4faee', 'georgiai.ttf', 'CENTER')
finish(vignette(a, .45), '7_dream_of_an_overworked_lawyer')
