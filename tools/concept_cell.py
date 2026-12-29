import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from stage import *
sc = begin(); random.seed(4)
C = dict(cyto='cfe6e2', mem='e8a48f', tail='f4d9a8', nuc='a98cc9', nucin='c9b3e0', core='7b5aa6', chrom='5f3f8f', er='e79ab0', erin='f6c9d3', ribo='7a3f63', mito='e9954f', mitoin='f7c98c', crist='d9713c', golgi='86b77f', golgi2='a8cf98', ves='cfe3a6', bad='9fb63f', baddark='6d8128', white='fbfaf4', lyso='7fb0d6')
M = {k: mk(k, h, .55, coat=.25) for k, h in C.items()}; M['clear'] = mk('clear', 'dff0c8', .1, alpha=.2); M['jelly'] = mk('jelly', 'bfe0dc', .3)
R = lambda a: 17.6 + .9 * math.sin(3 * a + .5) + .55 * math.sin(5 * a + 1); ink = []
s = Shape(); s.prism([(R(i * math.tau / 120) * math.cos(i * math.tau / 120), -R(i * math.tau / 120) * math.sin(i * math.tau / 120)) for i in range(120)], 1.4, (0, 0, 0), 'jelly', .1, (90, 0, 0)); ink.append(shape(s, 'Cyto', M, (0, 0, -.7)))
s = Shape(); n = 190   # the membrane: two rows of heads, with tails between
for i in range(n):
    a = i * math.tau / n; r = R(a); c, q = math.cos(a), math.sin(a)
    for k, d in ((-1, -.05), (1, 1.25)): s.ball(.3, ((r + d) * c, (r + d) * q, .15), 'mem', seg=10); s.box((.42, .07, .07), ((r + .6 + k * .27) * c, (r + .6 + k * .27) * q, .1), 'tail', .02, (0, 0, math.degrees(a)))
ink.append(shape(s, 'Membrane', M))
s = Shape(); s.lathe([(1.2, .02), (3.0, .5), (3.75, 1.6), (3.8, 2.3), (3.5, 2.34), (3.42, 1.7), (2.8, .85), (.001, .5)], (0, 0, 0), 'nuc', seg=48); s.lathe([(3.44, 1.75), (2.8, .9), (.001, .55)][::-1], (0, 0, .03), 'nucin', seg=40); s.ball(1.15, (.5, .3, 1.45), 'core', seg=24)
for i in range(26): a = i * math.tau / 26; s.ball(.13, (3.78 * math.cos(a), 3.78 * math.sin(a), 1.75), 'core', seg=8)
for k in range(5):
    a0 = k * 1.26 + .4
    for i in range(26): t = i / 25; a = a0 + t * .9; r = 2.2 + .35 * math.sin(t * 13 + k); s.ball(.12, (r * math.cos(a), r * math.sin(a), 2.0 + .12 * math.sin(t * 9 + k)), 'chrom', seg=7)
ink.append(shape(s, 'Nucleus', M)); s = Shape()
for k, (r, lo, hi) in enumerate([(4.9, 20, 330), (5.9, 50, 395), (6.9, 0, 300)]):
    for i in range(110):
        a = math.radians(lo + (hi - lo) * i / 109); w = r + .22 * math.sin(a * 9 + k); s.box((.36, .5, .85), (w * math.cos(a), w * math.sin(a), .45), 'er', .13, (0, 0, math.degrees(a)))
        if i % 4 == 0: s.ball(.1, ((w + .27) * math.cos(a), (w + .27) * math.sin(a), .7), 'ribo', seg=7)
ink.append(shape(s, 'ER', M))
for x, y, yaw, k in ((-11.6, 4.0, 60, 1.), (11.8, 5.2, -50, 1.1), (4.0, 12.6, 12, .95), (-6.2, -12.4, -20, .95)):   # mitochondria, cut open: the platforms
    s = Shape(); s.prism([(2.5 * math.copysign(abs(math.cos(t)) ** .7, math.cos(t)) + .0, 1.35 * math.copysign(abs(math.sin(t)) ** .8, math.sin(t))) for t in np.linspace(0, math.tau, 40, endpoint=False)], 1.5, (0, 0, .75), 'mito', .14, (90, 0, 0)); s.prism([(2.2 * math.copysign(abs(math.cos(t)) ** .7, math.cos(t)), 1.07 * math.copysign(abs(math.sin(t)) ** .8, math.sin(t))) for t in np.linspace(0, math.tau, 40, endpoint=False)], .1, (0, 0, 1.52), 'mitoin', .02, (90, 0, 0))
    for i in range(7): u = -1.65 + i * .55; s.box((.2, 1.45, .22), (u, .28 * (1 if i % 2 else -1), 1.62), 'crist', .09)
    o = shape(s, 'Mito', M, (x, y, 0), (0, 0, yaw)); o.scale = [k] * 3; ink.append(o)
s = Shape()   # Golgi: it packs things
for i in range(5):
    for j in range(24): a = math.radians(-52 + j * 104 / 23); r = 3.2 + i * .62; s.box((.34, .42 + i * .05, .95 - .08 * abs(i - 2)), (r * math.cos(a) - 4.5, r * math.sin(a), .48), 'golgi' if i % 2 else 'golgi2', .13, (0, 0, math.degrees(a)))
ink.append(shape(s, 'Golgi', M, (11.6, -5.4, 0), (0, 0, 196))); 
for (x, y), g, k in (((7.6, -8.6), 'compass', 1.9), ((11.7, -9.4), 'porter', 1.7), ((14.0, -6.0), 'rockets', 1.9)):
    o = put_in(g, (x, y, 1.5), 180, k, tilt=(54, 0)); ink.append(o); s = Shape(); s.ball(1.15, (0, 0, 1.1), 'clear', seg=28); shape(s, 'Vesicle', M, (x, y, 0))
s = Shape(); [s.ball(random.uniform(.12, .3), (r * math.cos(a), r * math.sin(a), .1), random.choice(['lyso', 'ribo', 'ves']), seg=9) for r, a in ((random.uniform(8, 16.4), random.uniform(0, 6.28)) for _ in range(95))]; ink.append(shape(s, 'Bits', M))
germ = lambda n: {'coral': M['bad'], 'plum': M['bad'], 'pink': M['bad'], 'cream': mk('pale', 'dfe6a5', .5), 'leatherdark': M['baddark'], 'brass': M['baddark'], 'plumdark': M['baddark']}.get(n)
bugs = []
for n, x, y, yaw, k in (('Snapcase', -9.9, -4.2, -62, 2.4), ('Snapcase', -13.6, -2.0, -75, 2.1), ('Hatbox', -11.6, -7.6, -50, 2.1), ('Purse', -8.4, -8.6, -35, 2.7)):
    o = put_in(n, (x, y, .1 if n != 'Hatbox' else 1.6), yaw, k, germ, .75); bugs.append((x, y)); ink += family(o); s = Shape()
    for i in range(12): a = i * math.tau / 12; r = {'Snapcase': .62, 'Hatbox': .5, 'Purse': .3}[n]; s.cyl(.03, .2, ((r + .1) * math.cos(a), (r + .1) * math.sin(a), .3), 'baddark', rot=(0, 90, math.degrees(a)), seg=8); s.ball(.065, ((r + .22) * math.cos(a), (r + .22) * math.sin(a), .3), 'bad', seg=8)
    q = shape(s, 'Spikes', M); q.location = o.location; q.scale = o.scale; q.rotation_euler = o.rotation_euler; ink.append(q)
h = hero((-6.9, -5.6, .1), 72, 2.5, 'slash', 'porter', 'lid', 'f7f4ea', lambda n: {'navy': M['white'], 'leather': M['nucin'], 'teal': M['lyso'], 'tealdark': M['lyso'], 'leatherdark': M['nuc']}.get(n)); ink += family(h)
bpy.context.view_layer.update(); outline(ink, .075, '4a3040')
world('fdf6e4', 'ffffff', .9); light('SUN', (-8, -10, 20), (0, 0, 0), 2.6, 'fff3dc', 9); light('SUN', (12, 4, 14), (0, 0, 0), .7, 'dfe8ff', 20)
camera((0, -34, 45), (0, -2.6, 0), 63); P = {k: screen(p) for k, p in dict(nuc=(1, 2.6, 2.3), er=(5.9, -2.5, .9), mito=(11.8, 6.0, 1.7), golgi=(12.0, -4.0, 1), ves=(7.6, -8.6, 1.8), germ=(-13.6, -2.0, 1.8), mem=(-15.2, 9.6, .2), hero=(-6.6, -5.9, 3.2), cyto=(-3.4, 10.2, 0)).items()}
a = render('cell', view='Standard', clearfilm=True); k = a[..., 3:]; paper = np.array([.965, .933, .855]) + (fractal(H, W, 5) * .012)[..., None]; shade = blur(np.roll(a[..., 3], (14, 6), (0, 1)), 16)[..., None]; a = paper * (1 - .17 * shade) * (1 - k) + (a[..., :3] * .93 + .03) * k; a *= 1 + (rough(H, W, .8, 3) * .012)[..., None]; I = '3b2a33'
def label(key, x, y, name, note, side):
    px, py = P[key]; e = x - 10 if side == 'LEFT' else x + 10; line(e, y - 8, px, py, 1.7, I); plate(px - 4, py - 4, 8, 8, I, 3.9); say(name, x, y, 21, I, 'georgiab.ttf', side); say(note, x, y + 21, 15.5, '6a5560', 'georgiai.ttf', side)
label('mem', 236, 120, 'Cell membrane', 'mind the edge', 'RIGHT'); label('germ', 214, 402, 'Snapcase', 'a pathogen; bites', 'RIGHT'); label('hero', 232, 640, 'Traveller', 'white blood cell', 'RIGHT'); label('nuc', 1364, 92, 'Nucleus', 'the tower; plans rounds', 'LEFT'); label('mito', 1364, 236, 'Mitochondrion', 'platform; restores stamina', 'LEFT'); label('er', 1364, 372, 'Carousel (ER)', 'carries everything round', 'LEFT'); label('golgi', 1364, 506, 'Golgi shop', 'sorts, packs and ships', 'LEFT'); label('ves', 1364, 646, 'Vesicle', 'one item, wrapped', 'LEFT')
say('Fig. 4.2', 40, 846, 25, I, 'georgiab.ttf'); say('The depot in cross-section.', 144, 846, 21, I, 'georgiai.ttf'); say('CHAPTER 4     DEFENCE OF THE PACK', 40, 44, 15, '8a7480', 'georgia.ttf'); say('117', 1560, 846, 19, I, 'georgia.ttf', 'RIGHT'); line(40, 58, 1560, 58, 1.2, 'b9a7a2'); line(40, 812, 1560, 812, 1.2, 'b9a7a2')
finish(a, '1_biology_textbook')
