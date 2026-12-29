import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from stage import *
sc = begin(); random.seed(10); CN = ROOT.replace('\\', '/') + '/fonts/ComicNeue-Regular.ttf'
art = dict(a=cutout(put_in('Snapcase', yaw=15, open_=.7), 1.5, name='k1'), b=cutout(put_in('Hatbox', yaw=-15, open_=.4), 1.3, name='k2'), c=cutout(hero((0, 0, 0), 25, 1, 'swing', 'porter', 'lid', 'e8483f'), 2.4, name='k3'), d=cutout(put_in('Wardrobe', yaw=0, open_=0), 5.0, name='k4'))
P = {k: mk(k, h, .85) for k, h in dict(red='e5473c', yel='f7c531', blu='3f7fd0', grn='58ad4f', org='f2893a', pur='9462b8', pin='f29ab0', cre='fbf0d6', wood='d9a566', wood2='c48d4f', wall='bfe0dc', wall2='f8e2a8', white='fffaf0', black='3a3340', board='3f6f5c', rug='4f8fd0', trk='c9925a', sky='a8dcf5').items()}; P['sun'] = mk('sun', 'fff3c8', glow=5)
s = Shape(); [s.box((1.35, 40, .1), (-24 + i * 1.4, 8, -.05), 'wood' if i % 3 else 'wood2', .02) for i in range(36)]; s.box((60, .3, 22), (0, 15, 10), 'wall', 0); s.box((60, .4, 3.2), (0, 14.9, 1.5), 'wall2', .03); s.box((60, .5, .3), (0, 14.8, 3.2), 'white', .06); shape(s, 'Room', P)
s = Shape(); [s.cyl(r, .06 + .03 * i, (0, 3.5, .02), c, seg=72, bevel=.02) for i, (r, c) in enumerate(((10.2, 'red'), (9.2, 'org'), (8.1, 'yel'), (6.9, 'grn'), (3.7, 'rug')))]; shape(s, 'Rug', P)
# The carousel is a toy railway
s = Shape(); [s.box((1.15, .3, .08), (5.3 * math.cos(a), 3.5 + 5.3 * math.sin(a), .2), 'trk', .03, (0, 0, math.degrees(a))) for a in np.arange(0, math.tau, .105)]; [s.ring(r, .05, (0, 3.5, .29), 'black', seg=80, around=6) for r in (4.95, 5.65)]; shape(s, 'Track', P)
def wagon(a, col, load, engine=False):
    s = Shape(); s.box((1.0, 1.7, .5), (0, 0, .35), col, .1); [s.cyl(.26, .14, (x, y, .22), 'yel' if col != 'yel' else 'red', rot=(0, 90, 0), seg=18) for x in (-.55, .55) for y in (-.5, .5)]
    if engine: s.cyl(.4, 1.1, (0, .25, .95), 'red', rot=(90, 0, 0), seg=22, bevel=.07); s.box((.95, .6, 1.2), (0, -.5, 1.05), 'blu', .08); s.box((1.1, .8, .14), (0, -.5, 1.72), 'yel', .05); s.cyl(.14, .5, (0, .55, 1.5), 'yel', r2=.2, seg=16)
    x, y = 5.3 * math.cos(a), 3.5 + 5.3 * math.sin(a); shape(s, 'Wagon', P, (x, y, .2), (0, 0, math.degrees(a)))
    if load: put_in(load, (x, y, .82), math.degrees(a) + 150, 1.15, None, .7)
for a, c, l, e in ((-.72, 'red', None, True), (-1.08, 'grn', 'Snapcase', False), (-1.44, 'yel', 'Purse', False), (-1.8, 'pur', 'Snapcase', False)): wagon(a, c, l, e)
# The tower: letter blocks
def block(x, y, z, k, col, ch, yaw):
    s = Shape(); s.box((k, k, k), (0, 0, 0), 'cre', .09); [s.box((k * .82, .03, k * .82), (0, -k / 2 - .005, 0), col, .02, None) or s.box((.03, k * .82, k * .82), (q * k / 2, 0, 0), col, .02) for q in (-1, 1)]; s.box((k * .82, k * .82, .03), (0, 0, k / 2), col, .02); s.text(ch, k * .78, (0, -k / 2 - .04, -.02), 'white', (90, 0, 0), .02, CN); s.text(ch, k * .78, (k / 2 + .04, 0, -.02), 'white', (90, 0, 90), .02, CN); shape(s, 'Block', P, (x, y, z + k / 2), (0, 0, yaw))
for x, y, z, c, ch, yaw in ((-1.05, 3.2, .2, 'red', 'C', 6), (1.05, 3.3, .2, 'blu', 'K', -7), (0, 5.1, .2, 'grn', 'M', 12), (-.05, 3.6, 2.2, 'yel', 'A', -4), (.1, 3.8, 4.2, 'org', 'P', 9)): block(x, y, z, 2.0, c, ch, yaw)
# Platforms: books, paint pots, a box of crayons
def books(x, y, cols, yaw=0):
    s = Shape(); z = 0
    for i, c in enumerate(cols): s.box((3.2 - .2 * i, 2.3 - .1 * i, .56), (.1 * (i % 2), 0, z + .29), c, .06, (0, 0, 5 * (-1) ** i)); s.box((3.1 - .2 * i, 2.2 - .1 * i, .4), (.1 * (i % 2) + .09, -.09, z + .29), 'white', .02, (0, 0, 5 * (-1) ** i)); z += .58
    shape(s, 'Books', P, (x, y, .1), (0, 0, yaw))
books(-8.6, 2.0, ('blu', 'red', 'grn', 'yel'), 14); books(8.9, 7.6, ('pur', 'org', 'blu', 'red', 'grn'), -14)
for x, y, c in ((8.4, .6, 'red'), (10.0, 2.2, 'blu'), (-9.4, 8.2, 'yel'), (-7.8, 9.4, 'pin')): s = Shape(); s.cyl(.85, 1.5, (0, 0, .75), 'white', seg=28, bevel=.06); s.cyl(.87, .7, (0, 0, .7), c, seg=28, bevel=.02); s.cyl(.72, .08, (0, 0, 1.49), c, seg=26); s.box((.4, .06, .6), (.1, -.87, 1.1), c, .03); shape(s, 'Pot', P, (x, y, .1))
for i, c in enumerate(('red', 'org', 'yel', 'grn', 'blu', 'pur')): s = Shape(); s.cyl(.34, 3.2 + .3 * (i % 3), (0, 0, 1.6), c, seg=18); s.cyl(.34, .7, (0, 0, 3.5 + .15 * (i % 3)), c, r2=.1, seg=18); s.cyl(.352, .16, (0, 0, .7), 'black', seg=18, bevel=0); s.cyl(.352, .16, (0, 0, 2.7), 'black', seg=18, bevel=0); shape(s, 'Crayon', P, (-4.6 + i * .74, 12.2 + .3 * (i % 2), .1), (4 * (-1) ** i, 0, 0))
# On the wall: what the class painted, a window, a row of pegs with packs
for k, x, z, r, t in (('a', -12.2, 9.4, -4, 'cre'), ('c', -7.9, 9.9, 3, 'yel'), ('b', 7.7, 9.8, -3, 'pin'), ('d', 12.0, 9.5, 4, 'sky')):
    s = Shape(); s.box((3.7, .06, 3.9), (0, 0, 0), 'white', .01); s.box((3.35, .07, 3.55), (0, -.01, 0), t, .01); s.box((.9, .09, .3), (0, -.03, 1.95), 'yel', .01, (0, 10, 0)); shape(s, 'Art', P, (x, 14.8, z), (0, r, 0)); stand(art[k], (x, 14.66, z - 1.45), 0, 0, 2.1 / (art[k][1] / 1.5) , back='fffaf0', deep=.02)
s = Shape(); s.box((7.4, .2, 6.2), (0, 0, 0), 'white', .06); [s.box((3.3, .22, 2.7), (x * 1.75, -.02, z * 1.45), 'sun', .02) for x in (-1, 1) for z in (-1, 1)]; shape(s, 'Window', P, (0, 14.8, 10))
s = Shape(); s.box((26, .2, .5), (0, 0, 0), 'wood2', .05); shape(s, 'Rail', P, (0, 14.7, 5.9))
for i in range(9):
    c = ('red', 'blu', 'yel', 'grn', 'org', 'pur', 'pin', 'blu', 'red')[i]; s = Shape(); s.cyl(.09, .5, (0, -.2, 1.0), 'yel', rot=(90, 0, 0), seg=10); s.box((1.25, .6, 1.5), (0, -.4, -.1), c, .22); s.box((.9, .25, .65), (0, -.75, -.4), 'cre', .1); s.ring(.2, .05, (0, -.3, .85), c, (90, 0, 0), 14, 6); shape(s, 'Peg', P, (-11.2 + i * 2.8, 14.6, 4.9))
s = Shape(); [s.prism([(-.55, 0), (.55, 0), (0, -1.15)], .04, (-14 + i * 1.3, 0, 13.4 - 1.1 * math.sin(math.pi * ((i % 11) / 10.))), ('red', 'yel', 'blu', 'grn', 'org')[i % 5], 0) for i in range(23)]; shape(s, 'Bunting', P, (0, 13.6, 0))
# The children, as they see themselves
hero((-3.2, -2.6, .15), -30, 1.75, 'slash', 'porter', 'lid', 'e5473c'); hero((4.6, -2.2, .15), 28, 1.75, 'ready', 'brolly', 'compass', '3f7fd0'); put_in('Duffel', (.6, -1.9, .15), 160, 1.5); put_in('Hatbox', (3.4, 2.6, 4.6), 195, 1.6, None, .5); put_in('Hatbox', (-4.2, 5.4, 5.4), 150, 1.4, None, .4)
for i in range(34): a = random.uniform(0, 6.28); r = random.uniform(1, 9.5); s = Shape(); s.ball(random.uniform(.12, .5), (0, 0, 0), random.choice(['red', 'yel', 'blu', 'grn', 'pin']), (1, 1.3, .04), seg=12); shape(s, 'Splat', P, (r * math.cos(a), 3.5 + r * math.sin(a), .18), (0, 0, random.uniform(0, 180)))
world('d9b98f', 'cfe6f2', .75); light('SUN', (7, 15, 17), (0, 2, 0), 1.7, 'fff0c4', 2.5); light('SUN', (-7, -11, 11), (0, 2, 0), 1.75, 'ffedd2', 6); light('AREA', (0, -12, 9), (0, 2, 2), 420, 'fff2dc', 9)
camera((0, -19.5, 8.6), (0, 4.6, 3.7), 53); a = render('kinder', exposure=.1, view='Standard')
# Turned into gouache: big calm strokes, then smaller ones where there is something to see, wobbling edges, canvas
yy, xx = np.mgrid[0:H, 0:W]; dx, dy = rough(H, W, 9, 1) * 1.7, rough(H, W, 9, 2) * 1.7; a = a[np.clip(yy + dy, 0, H - 1).astype(int), np.clip(xx + dx, 0, W - 1).astype(int), :3]
big = daub(daub(a, 8), 6); small = daub(daub(a, 3), 2); d = np.abs(a.mean(-1) - blur(a.mean(-1), 9)); k = np.clip(blur(d, 5) * 40 - .05, 0, 1)[..., None]; p = big * (1 - k) + small * k
l = blur(p.mean(-1), 1.); ang = blur(rough(H, W, 26, 5), 4) * 2; n = np.random.default_rng(3).standard_normal((H, W)).astype(np.float32); st = np.zeros((H, W))
for i in range(-9, 10): st += n[np.clip(yy + np.sin(ang) * i, 0, H - 1).astype(int), np.clip(xx + np.cos(ang) * i, 0, W - 1).astype(int)]
st = st / st.std(); gx, gy = np.gradient(blur(st, .7) * .05 + l * .9); p = p * (1 + (np.clip(gx + gy, -.09, .09) * 1.5)[..., None]) + (st * .010)[..., None]; g = p.mean(-1, keepdims=True); p = g + (p - g) * 1.22; p *= 1 + (.012 * (np.sin(xx * 2.1) + np.sin(yy * 2.1)))[..., None]
edge = np.minimum.reduce([xx, yy, W - 1 - xx, H - 1 - yy]) - (16 + rough(H, W, 5, 8) * 4 + rough(H, W, 30, 9) * 5); k = np.clip(edge / 3, 0, 1)[..., None]; p = p * k + np.array([.985, .965, .92]) * (1 - k)
finish(p, '6_painterly_kindergarten')
