"""blender -b --factory-startup --python tools/make_shrine.py   The hill with the stone grotto on it, after two photographs of a real one: models/shrine.glb, and its textures in models/shrine.
A texture holds no colours. Red says which kind of thing a point is, as a number from look.json, and green how much lighter or darker it is than the light makes it (128 for neither), and blue whether it's carved, so that
it changes with the round like everything else. concepts/shrine-textures.png shows them as they look by day. Run make_yard.py first: arena.json says where the hill is and look.json has the kinds."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from paint import *; from paint import _rod
HILL = json.load(open(os.path.join(ROOT, 'arena.json')))['hill']; begin(1231, 'models/shrine')

# Textures -------------------------------------------------------------------------------------------------------------------------
rock('slate', 'slate', 'sand', .24, .12); rock('sand', 'sand', 'slate', .27, .1, 11); rock('lichen', 'sand', 'slate', .36, .6, 13)
t = rock('wash', 'slate', 'sand', .16, .05, 9); g = fbm(3); m = g > .36; t.kind(m, 'marble'); t.t[m] = -.45; t.tone(m & (fbm(7) > .6), .4); t.tone(m & (fbm(8) < .24), -.5); t.save('wash')   # it was painted white once
t = Tex('sand'); f = fbm(9); t.t[:] = -.5; t.tone(f > .66, .5); t.tone(f < .3, -.5); t.save('mortar')
t = Tex('concrete'); f = val(64); t.tone(f > .8, .5); t.tone(f < .17, -.55); g = fbm(3); t.tone(g < .28, -.5); t.tone(g > .8, .3); c = np.abs(fbm(2) - .5); t.tone((c < .008) & (fbm(3) > .45), -1.); t.kind(fbm(5) > .9, 'lichen'); t.save('concrete')
t = Tex('turf'); f = fbm(4); t.tone(f > .62, .5); t.tone(f < .34, -.4); t.kind(fbm(3) > .74, 'lichen')
for i in range(420): x, y, d = rnd.randrange(N), rnd.randrange(N), rnd.choice((-.8, .7, .7)); l = rnd.randint(2, 5); [t.t.__setitem__(((y + k) % N, (x + (k // 2 if i % 2 else 0)) % N), d) for k in range(l)]
for i in range(70): t.dab(rnd.uniform(0, N), rnd.uniform(0, N), rnd.uniform(1.6, 3.2), rnd.uniform(1., 1.7), 'leaf', rnd.choice((-.5, 0, .5)), rnd.uniform(0, 3.1))
for i in range(12): t.dab(rnd.uniform(0, N), rnd.uniform(0, N), rnd.uniform(3, 6), .6, 'habit', -.4, rnd.uniform(0, 3.1))
t.save('turf')
t = Tex('ivy'); f = fbm(8); t.tone(f > .6, .6); t.tone(f < .36, -.8); [t.dab(rnd.uniform(0, N), rnd.uniform(0, N), 2.4, .6, None, .9, rnd.uniform(0, 3.1)) for i in range(120)]; t.save('ivy')
t = Tex('marble', carved=True); f = fbm(7, cy=2); t.tone(f < .24, -.6); t.tone(fbm(6) > .72, .3); t.kind(fbm(6) > .95, 'slate'); t.save('marble'); t = Tex('marble', carved=True); t.t[:] = -.9; t.tone(fbm(9) > .66, .8); t.save('shade')
t = Tex('habit'); y = np.mgrid[0:N, 0:N][0] / N; g = (y * 13 + fbm(2) * 2.4) % 1; t.tone(g < .16, -.8); t.tone(g > .76, .55); t.save('wood')
t = Tex('coral'); f = fbm(6); t.tone(f < .3, -.6); t.tone(f > .7, .5); t.kind(fbm(7) > .84, 'slate'); t.save('red')
t = Tex('marble'); t.t[:] = -.1; f = fbm(3); m = f > .64; t.kind(m, 'slate'); t.t[m] = -.5; e = (f > .6) & ~m; t.t[e] = -.8; t.tone(fbm(8) > .7, .4); t.save('peel')
def picture():
    """What hangs on the wall, painted again from nothing: the saint, bent over a child in white linen, with lilies, a window and a book."""
    t = Tex('slate', 48); t.k = t.k[:, :36]; t.t = t.t[:, :36]; w = t; w.t[:] = -.4; w.k[:22, :11] = IDX['glow2']; w.t[:22, :11] = 0; w.k[:22, 5] = IDX['habit']; w.k[10, :11] = IDX['habit']; w.k[22:, :] = IDX['habit']; w.t[22:, :] = -.5
    w.dab(21, 12, 9.5, 9.5, 'gold', .6); w.dab(21, 12, 8, 8, 'gold', 0.); w.dab(23, 33, 12.5, 16, 'habit', -1.); w.dab(28, 24, 6, 8, 'habit', -.4); w.dab(20.5, 12.5, 5, 6.3, 'skin', 0.); w.dab(20.5, 8.2, 5.8, 3.2, 'hair', -.7); w.dab(20.5, 6.6, 3, 1.4, 'skin', .4); w.dab(25.3, 11.5, 1.6, 3.6, 'hair', -.7)
    for x, y in ((18.5, 12.5), (22.5, 12.8)): w.k[int(y), int(x)] = IDX['ink']
    w.dab(20, 16.4, 1.6, .7, 'coral', 0.); w.dab(19, 19.4, 5, 2, 'habit', .5, .3); w.dab(9.5, 23, 6, 6, 'gold', .8); w.dab(9.5, 23, 3.9, 4.4, 'skin', .5); w.dab(9.3, 19.8, 3.8, 1.9, 'gold', -.4)
    for x, y in ((8, 23), (11, 23)): w.k[y, x] = IDX['ink']
    w.dab(15, 33, 9.5, 6, 'marble', .6, .35); w.dab(18, 35.5, 8, 2, 'marble', -.6, .35); w.dab(12, 29, 3, 1.4, 'skin', .4, .5); w.dab(24, 31, 4.6, 1.5, 'skin', .1, -.5); w.k[43:47, 5:22] = IDX['marble']; w.t[43:47, 5:22] = 0.; w.t[45, 5:22] = -.8; w.k[43:47, 13] = IDX['habit']
    for x, y in ((30, 5), (33, 9), (29, 10)): w.dab(x, y, 1.8, 1.8, 'marble', .7); w.dab(x, y + 4, .7, 3, 'ivy', 0.)
    w.save('picture')
picture()
t = Tex('marble', 24); t.t[:] = .4; t.k[:5] = IDX['slate']; t.t[:5] = .4; t.k[5:15] = IDX['navy']; t.t[5:15] = .3; t.dab(6, 10, 2.6, 4.6, 'coral', .4); t.dab(6, 6.8, 1.5, 1.5, 'skin', .4); t.k[12:14, 11:20] = IDX['marble']; t.k[8, 12:19] = IDX['gold']; t.save('label')
# The same as anybody would see them on a fine day, for looking at
sheet('concepts/shrine-textures.png')

# Where things are: p(x, y, z) on the hill, x outward and y to the left; G(r, d, h) in the grotto, as whoever stands before it sees it: right, further in, up from its floor -------------------------------
A0, F, X0 = HILL['a'], HILL['floor'], 22.9; R0 = Matrix.Rotation(math.radians(A0), 4, 'Z')
def p(x, y, z): return tuple(R0 @ Vector((x, y, z)))
def G(r, d, h): return p(X0 + d, -r, F + h)
def yaw(t=0): return (0, 0, A0 + t)
def terp(tab, x): return float(np.interp(x, [a for a, _ in tab], [b for _, b in tab]))
wide = lambda x: terp(HILL['wide'], x)
def high(x, y): return min(terp(HILL['high'], x), 9 if abs(y) < 2.3 else 1.36) if x > 21.6 else terp(HILL['high'], x)
SET.update(turn=R0, yaw=yaw(), scale=dict(marble=1.5, shade=1., wood=1.4, turf=4.2, ivy=2.2))
pick = lambda lich=0.: 'T_lichen' if rnd.random() < lich else 'T_slate' if rnd.random() < .62 else 'T_sand'

# The grotto --------------------------------------------------------------------------------------------------------------------------
AW, SP, AH = 1.45, 1.6, 1.5; W = 2.35; TOP = [(-W, 3.42), (-1.2, 3.66), (0, 3.98), (1.2, 3.7), (W, 3.55)]; top = lambda r: terp(TOP, r); arc = lambda k, n=24, g=0.: (-(AW + g) * math.cos(math.pi * k / n), SP + (AH + g) * math.sin(math.pi * k / n))
def gap(h, g=0.):   # half the width of the opening at a height
    return AW + g if h < SP else 0. if h > SP + AH + g else (AW + g) * math.sqrt(max(0, 1 - ((h - SP) / (AH + g)) ** 2))
s = Shape(); s.prism([(-W + .06, -.5), (-W + .06, 3.3)] + [(r, h - .12) for r, h in TOP] + [(W - .06, 3.4), (W - .06, -.5), (AW, -.5)] + [arc(24 - k) for k in range(25)] + [(-AW, -.5)], 2.4, G(0, 1.24, 0), 'T_mortar', 0, yaw(-90)); s.box((.62, 2 * W - .12, 3.9), G(0, 2.68, 1.4), 'T_wash', 0, yaw()); finish(s, 'Core')
s = Shape(); h = -.42   # the front, course by course, round the arch
while h < 3.95:
    t = rnd.uniform(.15, .3); g = gap(h, .36) if h > SP else AW + (.36 if h + t > SP + .06 else .02)
    for a, b in ([(-W, -g), (g, W)] if g > .05 else [(-W, W)]):
        r = a
        while r < b - .1:
            w = min(rnd.uniform(.26, .72), b - r); w = b - r if b - r - w < .16 else w; mid = r + w / 2
            if h + t * .6 < top(mid): out = rnd.uniform(0, .1) + (.1 if mid > 1.9 and rnd.random() < .35 else 0); stone(s, G(mid, .12 - out / 2, h + t / 2), (.3 + out, w - .035, t - .03), pick(.55 if mid > 1.2 and h < 1.5 else .3 if h < .5 else .05))
            r += w
    h += t
k = 0   # the arch itself: thin stones on end, pointing at the middle
while k < 34:
    a = math.pi * (k + .5) / 34; c, q = math.cos(a), math.sin(a); l = rnd.uniform(.3, .46); r, h = -(AW + l / 2 - .02) * c, SP + (AH + l / 2 - .02) * q; stone(s, G(r, .06 + rnd.uniform(-.03, .03), h), (.36, rnd.uniform(.1, .15), l), 'T_sand' if rnd.random() < .6 else 'T_slate', tuple(math.degrees(v) for v in (R0 @ Matrix.Rotation(math.pi / 2 - a, 4, 'X')).to_euler()), .03, .025); k += 1
for side in (-1, 1):   # its sides, and the back of it that nobody sees
    h = -.5
    while h < 3.3:
        t = rnd.uniform(.22, .38); d = .25
        while d < 2.9: w = min(rnd.uniform(.35, .8), 3.02 - d); w = 3.02 - d if 3.02 - d - w < .2 else w; stone(s, G(side * (W - .1 + rnd.uniform(0, .07)), d + w / 2, h + t / 2), (w - .03, .3, t - .03), pick(.12)); d += w
        h += t
h = -.5
while h < 3.5:
    t = rnd.uniform(.35, .55); r = -W
    while r < W - .1: w = min(rnd.uniform(.5, 1.), W - r); w = W - r if W - r - w < .25 else w; stone(s, G(r + w / 2, 2.95, h + t / 2), (.26, w - .03, t - .03), pick(.1)); r += w
    h += t
for i in range(30): r = rnd.uniform(-W, W); stone(s, G(r, rnd.uniform(.1, 2.9), top(r) - .03), (rnd.uniform(.4, .8), rnd.uniform(.4, .8), .16), pick(.1), yaw(rnd.uniform(-20, 20)))
for r, d, h, a, b, c in ((0, .3, 3.98, .7, .8, .26), (.03, .3, 4.2, .55, .6, .24), (-.03, .28, 4.4, .42, .44, .24), (.02, .3, 4.58, .3, .32, .24), (0, .3, 4.76, .2, .2, .22), (2.02, .3, 3.68, .5, .62, .24), (2.04, .3, 3.88, .42, .46, .24), (2.0, .3, 4.06, .28, .3, .2)): stone(s, G(r, d, h), (a, b, c), pick(.2), yaw(rnd.uniform(-25, 25)), .07, .06)
for i in range(7): stone(s, G(W + rnd.uniform(-.02, .1), .1, .9 + i * .38 + rnd.uniform(-.1, .1)), (.36, .4, .07), 'T_slate', yaw(rnd.uniform(-8, 8)))   # flat ones that stick out at the corner
for side in (-1, 1):   # low walls to both sides, half fallen down
    for i in range(16): r = rnd.uniform(2.55, 3.5); stone(s, G(side * r, .1 + rnd.uniform(-.2, .25), -.22 + rnd.uniform(0, .34) * (3.7 - r)), (rnd.uniform(.3, .5), rnd.uniform(.35, .65), .13), pick(.3), yaw(rnd.uniform(-20, 20)))
s.ball(.55, G(-1.96, -.02, .22), 'T_lichen', (.62, .72, 1.), yaw(12), 9); finish(s, 'Stones')
s = Shape()   # inside: it was whitewashed once
b = bmesh.new(); rows = []
for k in range(25): r, h = arc(k); rows.append([b.verts.new(G(r * .985, d, h - .01)) for d in (.1, .9, 1.7, 2.42)])
rows = [[b.verts.new(G(-AW * .985, d, -.4)) for d in (.1, .9, 1.7, 2.42)]] + rows + [[b.verts.new(G(AW * .985, d, -.4)) for d in (.1, .9, 1.7, 2.42)]]
for a, c in zip(rows, rows[1:]): [b.faces.new((a[i], a[i + 1], c[i + 1], c[i])) for i in range(3)]
s._take(b, 'T_wash', (0, 0, 0), None, 0, 1); h = .0
while h < 3.0:
    t = rnd.uniform(.2, .36); g = gap(h + t * .7) - .02; r = -g
    while r < g - .08: w = min(rnd.uniform(.3, .85), g - r); w = g - r if g - r - w < .2 else w; stone(s, G(r + w / 2, 2.36 + rnd.uniform(-.03, .03), h + t / 2), (.16, w - .025, t - .025), 'T_wash', None, .04, .025); r += w
    if h < SP:
        for side in (-1, 1):
            d = .2
            while d < 2.25: w = min(rnd.uniform(.3, .7), 2.3 - d); stone(s, G(side * (AW - .01), d + w / 2, h + t / 2), (w - .03, .1, t - .03), 'T_lichen' if side > 0 and rnd.random() < .6 else 'T_wash', None, .03, .02); d += w
    h += t
finish(s, 'Inside'); s = Shape()   # the floor, with its edge gone yellow
s.box((3.3, 2 * AW + .1, .5), G(0, .8, -.27), 'T_slate', 0, yaw()); s.box((.8, 3.0, .5), G(0, -.42, -.28), 'T_lichen', 0, yaw())
for i in range(3):
    r = -1.62 + rnd.uniform(0, .1)
    while r < 1.6: w = rnd.uniform(.3, .75); stone(s, G(r + w / 2, -.84 + rnd.uniform(-.05, .03) + i * .02, -.22 + i * .088), (.34, w - .02, .085), 'T_lichen', yaw(rnd.uniform(-3, 3)), .03, .02); r += w
for i in range(5):
    r = -1.5 if i < 2 else -1.4
    while r < 1.4: w = rnd.uniform(.4, .8); stone(s, G(min(1.4, r + w / 2), -.5 + i * .55, .0), (.5, w - .03, .06), 'T_lichen' if i < 2 and rnd.random() < .7 else 'T_slate', None, .03, .02); r += w
h = .02   # the altar: two stacks, a painted post between them, and a red board
while h < .76:
    t = rnd.uniform(.09, .16)
    for a, b in ((-1.05, -.24), (.24, 1.05)):
        r = a
        while r < b - .05: w = min(rnd.uniform(.25, .55), b - r); w = b - r if b - r - w < .14 else w; stone(s, G(r + w / 2, 1.82 + rnd.uniform(-.03, .02), h + t / 2), (.8, w - .02, t - .015), 'T_wash' if rnd.random() < .6 else pick(.4), None, .03, .02); r += w
    h += t
s.box((.84, .46, .84), G(0, 1.78, .42), 'T_peel', .04, yaw(), (.92, .92)); s.box((.8, .92, .1), G(-.72, 1.76, .84), 'T_red', .03, yaw(1)); s.box((.8, .9, .1), G(.7, 1.77, .84), 'T_red', .03, yaw(-1))
for i in range(9): stone(s, G(1.0 + rnd.uniform(-.25, .25), 1.2 + rnd.uniform(-.2, .2), .02 + .045 * (i // 2)), (.4, .4, .09), 'T_wash'); stone(s, G(-1.05 + rnd.uniform(-.2, .2), 1.25 + rnd.uniform(-.2, .2), .02 + .05 * (i // 2)), (.4, .4, .1), 'T_wash')
finish(s, 'Floor')

# What stands in it ----------------------------------------------------------------------------------------------------------------------------
def sculpt(name, parts, size, at, face, mat, fine=.02, faces=5200):
    """Balls and turned pieces run together into one figure, as if carved. parts() is given a Shape; the figure looks towards +Y and stands on 0."""
    s = Shape(); parts(s); s.mats = []; o = s.at('raw'); o.modifiers.clear(); r = o.modifiers.new('r', 'REMESH'); r.mode = 'VOXEL'; r.voxel_size = fine; q = o.modifiers.new('s', 'SMOOTH'); q.factor = .5; q.iterations = 2; d = o.modifiers.new('d', 'DECIMATE'); bpy.context.view_layer.update()
    n = len(o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.polygons); d.ratio = min(1, faces / (2 * max(1, n))); bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o); b = bmesh.new(); b.from_mesh(me)
    out = Shape(); b.transform(Matrix.Diagonal((size, size, size, 1))); out._take(b, mat, at, face, 0, 1); return finish(out, name)
def robe(s, rows, folds, deep, at=(0, 0), seg=48, turn_=0.):
    """A garment: half widths across and through at each height, with folds that die out upwards."""
    b = bmesh.new(); v = []
    for z, rx, ry, k in rows: v.append([b.verts.new((at[0] + rx * (1 + deep * k * math.sin(folds * a + turn_ + 1.3 * math.sin(2 * a))) * math.cos(a), at[1] + ry * (1 + deep * k * math.sin(folds * a + turn_ + 1.3 * math.sin(2 * a))) * math.sin(a), z)) for a in (i * math.tau / seg for i in range(seg))])
    for p_, q in zip(v, v[1:]): [b.faces.new((p_[i], p_[(i + 1) % seg], q[(i + 1) % seg], q[i])) for i in range(seg)]
    b.faces.new(v[0][::-1]); b.faces.new(v[-1]); s._take(b, 'x', (0, 0, 0), None, 0, 1)
def limb(s, pts, r0, r1, n=6):
    pts = [Vector(q) for q in pts]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        for k in range(n): f = (i + k / n) / (len(pts) - 1); s.ball(r0 + (r1 - r0) * f, tuple(a.lerp(b, k / n)), 'x', seg=10)
    s.ball(r1, tuple(pts[-1]), 'x', seg=10)
def curls(s, c, r, n, size, low=-.2, high_=.55, seed=3):
    q = random.Random(seed)
    for i in range(n): a, e = i * 2.399, q.uniform(low, high_); s.ball(size * q.uniform(.85, 1.2), (c[0] + r[0] * math.cos(a) * math.cos(e), c[1] + r[1] * math.sin(a) * math.cos(e), c[2] + r[2] * math.sin(e)), 'x', seg=8)
def anthony(s):
    robe(s, [(0, .33, .25, 1), (.04, .335, .255, 1), (.4, .29, .22, 1), (.8, .25, .19, .9), (1.08, .215, .165, .6), (1.14, .205, .16, .3), (1.2, .22, .168, .5), (1.4, .25, .175, .25), (1.52, .235, .15, 0), (1.6, .13, .11, 0), (1.66, .085, .085, 0)], 9, .24)
    for i in range(14): a = i * math.tau / 14; s.ball(.05, (.2 * math.cos(a), .02 + .155 * math.sin(a), 1.145), 'x', seg=8)   # the cord
    robe(s, [(1.33, .265, .2, 1), (1.42, .275, .2, .5), (1.52, .25, .175, .2), (1.6, .16, .13, 0), (1.645, .13, .125, 0)], 9, .04)   # the cape round the shoulders
    [s.ball(.055, (.12 * math.cos(a), .02 + .115 * math.sin(a), 1.625 - .02 * math.sin(a)), 'x', seg=8) for a in (i * math.tau / 12 for i in range(12))]   # and the hood, down
    s.cyl(.06, .2, (0, .01, 1.68), 'x', seg=12); s.ball(.108, (0, .03, 1.82), 'x', (.95, 1.06, 1.3), seg=18); s.ball(.03, (0, .143, 1.795), 'x', (.6, .8, 1.3), seg=8); s.ball(.045, (0, .1, 1.715), 'x', (1, .8, .7), seg=8); [s.ball(.026, (x, .02, 1.805), 'x', (.6, 1, 1.5), seg=8) for x in (-.108, .108)]
    limb(s, [(.24, 0, 1.5), (.34, .06, 1.24), (.27, .27, 1.16)], .095, .07); limb(s, [(.33, .1, 1.14), (.29, .16, .98)], .1, .055, 4); s.ball(.05, (.25, .32, 1.165), 'x', (1, 1.2, .7), seg=10)
    limb(s, [(-.24, 0, 1.5), (-.35, .07, 1.26), (-.25, .2, 1.45)], .095, .062); limb(s, [(-.36, .09, 1.2), (-.33, .14, 1.04)], .1, .06, 4); limb(s, [(-.24, .215, 1.48), (-.22, .24, 1.56)], .04, .045, 4)
    [limb(s, [(-.255 + i * .025, .245, 1.58), (-.265 + i * .03, .262, 1.66 + .02 * (i == 1) - .015 * i)], .015, .012, 5) for i in range(4)]; limb(s, [(-.19, .25, 1.55), (-.165, .27, 1.61)], .016, .013, 5)
def child(s):
    robe(s, [(.02, .1, .085, 1), (.14, .1, .085, .8), (.3, .082, .07, .4), (.42, .08, .062, .2), (.48, .05, .045, 0), (.51, .034, .034, 0)], 6, .2, seg=28); [s.ball(.028, (x, .05, .015), 'x', (.8, 1.7, .7), seg=8) for x in (-.04, .04)]
    s.ball(.062, (0, .01, .575), 'x', (.95, 1.02, 1.14), seg=14); limb(s, [(-.07, 0, .43), (-.12, .05, .37), (-.22, .04, .36)], .032, .02); limb(s, [(.075, 0, .43), (.11, .02, .32), (.08, .08, .27)], .032, .02)
def mary(s):
    robe(s, [(0, .2, .16, .5), (.06, .24, .19, 1), (.5, .235, .175, 1), (.8, .2, .14, .7), (.98, .17, .12, .3), (1.06, .1, .09, 0), (1.12, .07, .08, 0)], 8, .2); robe(s, [(1.02, .13, .11, .4), (1.1, .1, .105, .2), (1.2, .088, .1, 0), (1.27, .055, .07, 0)], 7, .04, (0, -.012))
    s.ball(.07, (0, .055, 1.165), 'x', (.92, 1.05, 1.25), seg=14); s.ball(.017, (0, .13, 1.155), 'x', (.6, .8, 1.3), seg=8)
    for x in (-1, 1): limb(s, [(x * .03, .06, 1.285), (x * .09, .07, 1.2), (x * .1, .06, 1.08), (x * .13, .09, .98)], .026, .034, 7)   # the edge of the veil
    for x in (-1, 1): limb(s, [(x * .15, 0, .96), (x * .25, .05, .74), (x * .29, .14, .6)], .062, .045); limb(s, [(x * .27, .08, .68), (x * .28, .06, .4)], .075, .04, 5); limb(s, [(x * .29, .15, .59), (x * .3, .2, .53)], .028, .02, 4)
    s.ball(.24, (0, 0, -.02), 'x', (1.05, .85, .35), seg=14)
def cradling(s):
    anthony_small(s); limb(s, [(-.12, .2, 1.18), (.1, .24, 1.3)], .085, .07, 5); s.ball(.065, (.1, .22, 1.42), 'x', seg=12); limb(s, [(-.12, .2, 1.14), (-.17, .24, 1.0)], .045, .03, 4)
def anthony_small(s):
    robe(s, [(0, .27, .22, 1), (.4, .25, .2, 1), (.9, .22, .17, .7), (1.1, .2, .155, .3), (1.4, .24, .17, .2), (1.55, .2, .14, 0), (1.66, .08, .08, 0)], 8, .22); s.cyl(.055, .2, (0, .01, 1.7), 'x', seg=10); s.ball(.13, (0, .03, 1.86), 'x', (.95, 1.05, 1.25), seg=14)
    [limb(s, [(x * .22, 0, 1.48), (x * .3, .08, 1.22), (x * .1, .25, 1.18)], .09, .065) for x in (-1, 1)]
face = yaw(90); sculpt('Anthony', anthony, 1., G(0, 1.82, .84), face, 'T_marble', .017, 7600)
C = lambda x, y, z: tuple(Vector(G(0, 1.82, .84)) + Matrix.Rotation(math.radians(A0 + 90), 4, 'Z') @ Vector((x, y, z)))   # on the statue: its own right, forward, up
sculpt('Child', child, 1.02, C(.27, .24, 1.235), yaw(90 + 25), 'T_marble', .011, 3000); sculpt('Mary', mary, .95, G(.98, 1.18, .26), yaw(90 + 6), 'T_marble', .016, 4200); sculpt('Little', cradling, .52, G(-1.02, 1.22, .3), yaw(90 - 12), 'T_marble', .022, 3000); sculpt('Gold', cradling, .29, G(1.24, .5, .04), yaw(90 + 20), 'gold', .03, 1300)
def tonsure(s): curls(s, (0, .012, 1.87), (.106, .114, .074), 38, .033, -.35, .5)
def tonsure_small(s): curls(s, (0, .012, 1.925), (.128, .136, .085), 30, .045, -.35, .5)
def mop(s): curls(s, (0, -.004, .592), (.058, .06, .052), 30, .024, -.7, 1.2, 5)
sculpt('Hair', tonsure, 1., G(0, 1.82, .84), face, 'T_shade', .013, 1600); sculpt('Curls', mop, 1.02, C(.27, .24, 1.235), yaw(90 + 25), 'T_shade', .011, 1200); sculpt('HairL', tonsure_small, .52, G(-1.02, 1.22, .3), yaw(90 - 12), 'T_shade', .024, 700)
s = Shape(); K_ = lambda x, y, z: tuple(Vector(C(.27, .24, 1.235)) + Matrix.Rotation(math.radians(A0 + 115), 4, 'Z') @ (Vector((x, y, z)) * 1.02)); l_ = lambda x, y, z: tuple(Vector(G(-1.02, 1.22, .3)) + Matrix.Rotation(math.radians(A0 + 78), 4, 'Z') @ (Vector((x, y, z)) * .52)); m_ = lambda x, y, z: tuple(Vector(G(.98, 1.18, .26)) + Matrix.Rotation(math.radians(A0 + 96), 4, 'Z') @ (Vector((x, y, z)) * .95))   # brows, eyes and a mouth each, or nobody would be looking at you
for f_, a_, w_, z_, y_, x_, e_ in ((C, 90, 1.05, 1.818, .13, .038, 1.05), (K_, 115, .55, .583, .066, .02, .6), (m_, 96, .68, 1.175, .117, .026, .7), (l_, 78, 1.25, 1.87, .15, .046, 1.25)):
    k_ = .52 if f_ is l_ else 1.   # these are in the figure's own size, and the pieces aren't
    for x in (-1, 1): s.ball(.0125 * e_ * k_, f_(x * x_, y_, z_), 'slate', (1.1, .5, .8), yaw(a_), 6); s.box((.034 * w_ * k_, .012, .009 * e_ * k_), f_(x * x_ * 1.05, y_ - .004, z_ + .026 * w_), 'slate', 0, (0, x * 9, A0 + a_))
    s.box((.036 * w_ * k_, .014, .009 * e_ * k_), f_(0, y_ + .012 * e_, z_ - .066 * w_), 'slate', 0, yaw(a_))
def fold(f_, rows, folds, deep, k, lo, hi, r=.008, size=1., at=(0, 0)):
    """A line cut into a garment, down the valley between two folds."""
    z = [lo + (hi - lo) * i / 7 for i in range(8)]; row = lambda j, h: float(np.interp(h, [q[0] for q in rows], [q[j] for q in rows])); a = (k * math.tau - math.pi / 2) / folds
    for _ in range(30): a -= (folds * a + 1.3 * math.sin(2 * a) - (k * math.tau - math.pi / 2)) / (folds + 2.6)
    pts = [Vector(f_(at[0] + row(1, h) * (1 - deep * row(3, h) * .82) * math.cos(a), at[1] + row(2, h) * (1 - deep * row(3, h) * .82) * math.sin(a), h)) for h in z]; [s._take(_rod(u, v, r * (1.15 - .1 * i)), 'T_shade', (0, 0, 0), None, 0, 1) for i, (u, v) in enumerate(zip(pts, pts[1:]))]
A_ = [(0, .33, .25, 1), (.4, .29, .22, 1), (.8, .25, .19, .9), (1.08, .215, .165, .6), (1.4, .25, .175, .25)]; M_ = [(0, .2, .16, .5), (.06, .24, .19, 1), (.5, .235, .175, 1), (.8, .2, .14, .7), (.98, .17, .12, .3)]; L_ = [(0, .27, .22, 1), (.4, .25, .2, 1), (.9, .22, .17, .7), (1.1, .2, .155, .3)]
for k, hi in ((1, .7), (2, 1.0), (3, .86), (4, 1.02), (5, .74)): fold(C, A_, 9, .24, k, .03, hi)
for k, hi in ((1, .66), (2, .84), (3, .8), (4, .6)): fold(m_, M_, 8, .2, k, .05, hi)
for k in (1, 2, 3, 4): fold(l_, L_, 8, .22, k, .04, .9, .008)
for a in range(15): b = -.35 + a * (math.pi + .7) / 14; e = b + (math.pi + .7) / 14; s._take(_rod(Vector(C(.272 * math.cos(b), .008 + .205 * math.sin(b), 1.325)), Vector(C(.272 * math.cos(e), .008 + .205 * math.sin(e), 1.325)), .011), 'T_shade', (0, 0, 0), None, 0, 1)   # the hem of the cape, and the hood
for a in range(9): b = .15 + a * (math.pi - .3) / 8; s.ball(.036, C(.135 * math.cos(b), .03 + .125 * math.sin(b), 1.612 - .04 * math.sin(b)), 'T_shade', seg=8)
for x, y, z in ((.3, .33, 1.13), (-.265, .235, 1.42)): s.ball(.052, C(x, y, z), 'T_shade', (1.15, 1., .8), yaw(90), 8)   # and the dark of the sleeves
for x in (-1, 1): s.ball(.045, m_(x * .3, .155, .575), 'T_shade', (1., 1., .8), yaw(96), 8); [s._take(_rod(Vector(m_(x * (.055 + .012 * i), .145 + .012 * i, 1.0 - i * .15)), Vector(m_(x * (.067 + .012 * i), .157 + .012 * i, .85 - i * .15)), .009), 'T_shade', (0, 0, 0), None, 0, 1) for i in range(3)]; s.ball(.03, m_(x * .062, .075, 1.2), 'T_shade', (.7, .9, 1.9), yaw(96), 8)
finish(s, 'Faces'); s = Shape(); q = lambda t=0, u=0: (u, 0, A0 + 90 + t)
s.box((.46, .32, .035), C(.24, .27, 1.205), 'T_shade', .01, (-7, 4, A0 + 90)); [s.box((.2, .28, .03), C(.24 + x * .105, .275, 1.232), 'T_marble', .008, (-7, 4 - x * 5, A0 + 90)) for x in (-1, 1)]   # the book the child stands on
pts = [C(.11 + .012 * math.sin(k * 1.1), .185 + .045 * (1 - k / 13), 1.14 - k * .083) for k in range(14)]; [s._take(_rod(Vector(a), Vector(b), .013), 'T_shade', (0, 0, 0), None, 0, 1) for a, b in zip(pts, pts[1:])]; [s.ball(.03, pts[k], 'T_shade', seg=8) for k in (5, 8, 11)]
pts = [C(-.1 - .02 * math.sin(k), .2, 1.13 - k * .05) for k in range(8)]; [s.ball(.015, a, 'T_shade', seg=6) for a in pts]; s.box((.02, .02, .11), C(-.11, .215, .7), 'T_shade', .004, face); s.box((.07, .02, .02), C(-.11, .215, .72), 'T_shade', .004, face)
m = lambda x, y, z: tuple(Vector(G(.98, 1.18, .26)) + Matrix.Rotation(math.radians(A0 + 96), 4, 'Z') @ Vector((x, y, z)))   # her rosary, green, with a gold cross
for k in range(17): a = math.pi * k / 16; s.ball(.013, m(.095 * math.cos(a), .125 + .03 * math.sin(a), 1.0 - .2 * math.sin(a)), 'ivy', seg=6)
s.box((.02, .02, .13), m(0, .175, .7), 'gold', .004, yaw(96)); s.box((.075, .02, .022), m(0, .175, .725), 'gold', .004, yaw(96))
finish(s, 'Trinkets'); s = Shape()
s.box((.05, .56, .72), G(.86, 2.24, 1.72), 'beam', .015, yaw()); finish(s, 'Frame'); s = Shape(); s.box((.02, .47, .63), G(.86, 2.21, 1.72), 'T_picture', 0, yaw()); finish(s, 'Picture', lambda q, n: ((.86 + .235 + q.y) / -.47 + 1. + .0, 1 - (q.z - F - 1.72 + .315) / .63) if 0 else (((-q.y) - (.86 - .235)) / .47, (q.z - F - (1.72 - .315)) / .63))
# To kneel at: a wooden one with black pads. A bench. A lamp that lives on sunshine
s = Shape(); [s.box((.07, .06, .94), G(x * .28, -.08, .49), 'T_wood', .015, yaw()) for x in (-1, 1)]; s.box((.05, .52, .19), G(0, -.08, .81), 'T_wood', .015, yaw()); s.box((.27, .7, .045), G(0, -.1, .95), 'T_wood', .015, yaw()); s.box((.25, .68, .075), G(0, -.1, 1.005), 'iron', .035, yaw()); s.box((.05, .52, .08), G(0, -.08, .16), 'T_wood', .015, yaw())
[s.box((.42, .06, .07), G(x * .28, -.24, .07), 'T_wood', .015, yaw()) for x in (-1, 1)]; s.box((.2, .68, .035), G(0, -.33, .13), 'T_wood', .01, yaw()); s.box((.19, .66, .065), G(0, -.33, .18), 'iron', .03, yaw())
for k in range(4): s.box((.6, .09, .035), G(-1.27 + k * .115, .5, .43), 'T_wood', .01, yaw())
for d in (.22, .78):
    e = yaw(90); s.ring(.1, .012, G(-.86, d, .56), 'iron', (90, 0, A0 - 90), 14, 5); s.ring(.06, .011, G(-1.02, d, .62), 'iron', (90, 0, A0 - 90), 12, 5); [s._take(_rod(Vector(G(*a, )), Vector(G(*b)), .013), 'iron', (0, 0, 0), None, 0, 1) for a, b in (((-1.36, d, .95), (-1.3, d, .0)), ((-1.36, d, .66), (-.86, d, .66)), ((-.84, d, .5), (-.8, d, .0)), ((-1.34, d, .4), (-.82, d, .4)), ((-1.3, d, .12), (-.84, d, .34)), ((-.86, d, .12), (-1.28, d, .34)))]
for h in (.62, .78, .94): s.box((.6, .02, .05), G(-1.36, .5, h), 'iron', .006, yaw())
s.prism([(0, 0), (.16, 0), (.02, .26)], .16, G(1.36, .28, 1.32), 'black', .01, yaw(-90 + 180)); s.box((.1, .12, .02), G(1.3, .28, 1.46), 'steel', .004, (0, -50, A0))
s.box((.16, .24, .1), G(-.95, 1.52, .94), 'T_wood', .01, yaw(6)); s.box((.12, .2, .09), G(-.17, 1.4, .885), 'steeldark', .015, yaw(-4)); finish(s, 'Furniture')
# Candles: three that count, and a red lantern that burns while one of them does. Flames are pieces of their own, so that the game can put them out
SPOT = [(-.72, 1.5), (-.42, 1.47), (.46, 1.5)]
for i, (r, d) in enumerate(SPOT):
    def wrap(q, n, r=r, d=d): x, y = q.x - X0 - d, -q.y - r; return (math.atan2(y, -x) / math.tau + .5, (q.z - F - .89) / .27)
    s = Shape(); s.cyl(.062, .27, G(r, d, 1.025), 'T_label', bevel=0, seg=14); finish(s, 'Candle%d' % i, wrap); s = Shape(); s.cyl(.052, .02, G(r, d, 1.165), 'pale', bevel=0, seg=10); s.cyl(.008, .05, G(r, d, 1.19), 'black', bevel=0, seg=5); finish(s, 'Wax%d' % i)
    s = Shape(); s.ball(.056, G(r, d, 1.26), 'lamp', (1, 1, 1.25), seg=10); s.cyl(.05, .17, G(r, d, 1.375), 'lamp', r2=.002, bevel=0, seg=10); finish(s, 'Flame%d' % i, None, None, G(r, d, 1.19))
s = Shape(); r, d = .17, 1.42; s.cyl(.085, .2, G(r, d, .95), 'coral', r2=.095, bevel=.01, seg=12); s.cyl(.11, .035, G(r, d, .855), 'black', bevel=.01, seg=12); s.cyl(.12, .05, G(r, d, 1.07), 'black', bevel=.015, seg=12); s.cyl(.1, .06, G(r, d, 1.12), 'black', r2=.05, bevel=.01, seg=12); finish(s, 'Lantern'); s = Shape(); s.cyl(.09, .18, G(r, d, .95), 'eyebad', r2=.1, bevel=.01, seg=12); finish(s, 'LanternLit')

# The hill, the way up, and what grows ----------------------------------------------------------------------------------------------------------
s = Shape(); b = bmesh.new(); xs = list(np.arange(16.6, 27.4, .36)) + [27.4]; ys = np.linspace(-1, 1, 21); bump = lambda x, y: .05 * math.sin(x * 2.1 + y) + .04 * math.sin(y * 2.7 - x)
def lawn(x, y): e = max(0, abs(y) / wide(x) - .82) / .18; k = max(0, (x - 26.4)); z = high(x, y) - .03 + (bump(x, y) * min(1, max(0, (x - 17) / 2)) if abs(y) > 1.4 else 0) - .34 * e * e - .3 * k * k; return z - .1 * max(0, 17.6 - x)
g = [[b.verts.new(p(x, y * wide(x), lawn(x, y * wide(x)))) for y in ys] for x in xs]
for a, c in zip(g, g[1:]): [b.faces.new((a[i], a[i + 1], c[i + 1], c[i])) for i in range(len(ys) - 1)]
rim = [r[0] for r in g] + g[-1][1:-1] + [r[-1] for r in g[::-1]]; s._take(b, 'T_turf', (0, 0, 0), None, 0, 1); ed = []; mid = Vector((20.4, 0))
edge = [(x, -wide(x)) for x in xs] + [(27.4, y * wide(27.4)) for y in ys[1:-1]] + [(x, wide(x)) for x in xs[::-1]]; b = bmesh.new(); rows = []
for k, z in ((1.0, None), (1.015, -.35), (.97, -1.6), (.84, -4.), (.6, -7.5), (.42, -12.)): rows.append([b.verts.new(p(mid.x + (x - mid.x) * k * (1 if z is None else rnd.uniform(.97, 1.03)), y * k * (1 if z is None else rnd.uniform(.96, 1.04)), lawn(x, y) if z is None else z if z != -.35 else lawn(x, y) - .5)) for x, y in edge])
for a, c in zip(rows, rows[1:]): [b.faces.new((a[i], a[i + 1], c[i + 1], c[i])) for i in range(len(edge) - 1)]
s._take(b, 'rock', (0, 0, 0), None, 0, 1); finish(s, 'HillUp')
s = Shape(); Y0, Y1 = -1.12, 1.12
for i in range(7): x = 17.12 + i * .39; z = .17 * (i + 1); s.box((.46, Y1 - Y0 + .06 * (i < 2), .3), p(x + .2, 0, z - .15), 'T_concrete', .035, yaw(), seg=1); s.box((.42, Y1 - Y0 - .02, .5), p(x + .22, 0, z - .4), 'T_concrete', 0, yaw())
for a, c in ((19.84, 20.9), (20.92, 22.08)): z0, z1 = terp(HILL['high'], a) + .02, terp(HILL['high'], min(c, 21.65)) + .02; s.box((c - a - .02, Y1 - Y0 - .1, .3), p((a + c) / 2, 0, (z0 + z1) / 2 - .15), 'T_concrete', .02, (0, -math.degrees(math.atan2(z1 - z0, c - a)), A0), seg=1)
finish(s, 'Path'); s = Shape()   # the rail, on the right going up
Yr = -1.02; line = [(17.05, 0.), (19.86, 1.19), (22.0, 1.4)]; at = lambda x: terp(line, x) + .93; bar = lambda a, c, r=.032: s._take(_rod(Vector(a), Vector(c), r), 'iron', (0, 0, 0), None, 0, 1)
bar(p(17.0, Yr, at(17.05)), p(19.86, Yr, at(19.86)), .024); bar(p(19.94, Yr, at(19.94) - .02), p(22.05, Yr, at(22.05) - .02), .02)
for x in (17.6, 19.8, 20.55, 21.3, 22.02): z = terp(line, x); s.box((.032, .032, .94), p(x, Yr, z + .47), 'iron', .006, yaw()); s.box((.14, .11, .02), p(x, Yr, z + .02), 'iron', .004, yaw())
for x, k in ((17.6, 1), (17.6, -1)): z = at(x); s.ring(.075, .01, p(x + k * .11, Yr, z - .13), 'iron', (90, 0, A0), 12, 5); s.ring(.05, .01, p(x + k * .1, Yr, z - .29), 'iron', (90, 0, A0), 10, 5)
s.ring(.09, .012, p(16.98, Yr, at(17.05) - .1), 'iron', (90, 0, A0), 12, 5); finish(s, 'Rail')
s = Shape(); out = -(R0 @ Vector((1, 0, 0))); right = R0 @ Vector((0, -1, 0)); up = Vector((0, 0, 1))   # ivy, over the left of it
for r, d, h, a, c, e in ((-2.0, .12, 2.9, .34, .5, .85), (-1.75, .1, 3.5, .34, .62, .42), (-1.1, .12, 3.72, .3, .6, .3), (-.45, .14, 3.9, .24, .42, .2), (-2.2, .15, 1.9, .26, .3, .8), (-2.28, .16, 1.1, .2, .2, .6), (-2.2, 1., 3.2, .8, .35, .6)): s.ball(1., G(r, d, h), 'T_ivy', (a, c, e), yaw(), 12)
def spread(n, spots):
    for i in range(n):
        r, h, rr, rh, dd = rnd.choices([q[:5] for q in spots], [q[5] for q in spots])[0]; a, k = rnd.uniform(0, math.tau), math.sqrt(rnd.random()); r += rr * k * math.cos(a); h += rh * k * math.sin(a)
        if gap(h) > abs(r) + .04: continue
        leaf(s, G(r, -.06 - dd * (1 - k * k) - rnd.uniform(0, .07), h), out + up * rnd.uniform(-.2, .9) + right * rnd.uniform(-.7, .7), rnd.uniform(.13, .22), 'T_ivy')
spread(1150, [(-1.95, 2.9, .5, .9, .26, 5), (-1.7, 3.5, .7, .42, .26, 4), (-1.0, 3.75, .7, .3, .2, 3), (-.4, 3.95, .5, .2, .14, 1.4), (-2.15, 1.8, .3, .8, .2, 3), (-2.22, .9, .22, .7, .14, 2), (-1.5, 2.75, .4, .4, .1, 1.2)])
for i in range(230): d, h = rnd.uniform(.1, 2.), rnd.uniform(1.2, 3.6); leaf(s, G(-W - .1 - rnd.uniform(0, .1), d, h), -right + up * rnd.uniform(-.2, .8) + out * rnd.uniform(-.5, .7), rnd.uniform(.14, .22), 'T_ivy')
for i in range(210): r = rnd.uniform(-W, .1); leaf(s, G(r, rnd.uniform(.0, 1.7), top(r) + .12 + rnd.uniform(0, .22)), up + out * rnd.uniform(-.2, .9) + right * rnd.uniform(-.5, .5), rnd.uniform(.14, .22), 'T_ivy')
finish(s, 'Ivy'); s = Shape()   # leaves nobody has raked, and grass along the edges
def heap(n, f):
    for i in range(n):
        x, y = f()
        if abs(y) > wide(x) * .93 or (x > 22.7 and abs(y) < 2.5): continue
        z = lawn(x, y) + .03 if abs(y) > 1.14 else terp(HILL['high'], x) + .06; leaf(s, p(x, y, z + rnd.uniform(0, .04)), (rnd.uniform(-.35, .35), rnd.uniform(-.35, .35), 1), rnd.uniform(.13, .22), rnd.choice(('leaf', 'leaf', 'habit', 'leaf')))
heap(330, lambda: (rnd.uniform(17.4, 25.8), -1.25 - abs(rnd.gauss(0, 1.1)))); heap(150, lambda: (rnd.uniform(17.4, 25.8), 1.2 + abs(rnd.gauss(0, 1.5)))); heap(34, lambda: (rnd.uniform(17.3, 22), rnd.uniform(-1, 1))); heap(120, lambda: (rnd.uniform(21.7, 22.8), rnd.choice((-1, 1)) * rnd.uniform(1.5, 2.8)))
for i in range(230):
    x = rnd.uniform(17.2, 22.3); y = rnd.choice((1.18, -1.18)) * rnd.uniform(1., 1.12) if i < 150 else rnd.choice((1, -1)) * rnd.uniform(1.4, 4.); h = rnd.uniform(.1, .24); c, w = lawn(x, y) - .02, rnd.uniform(-.09, .09); b = bmesh.new(); a = rnd.uniform(0, 3.1); u = Vector((math.cos(a), math.sin(a), 0)) * .035; o = Vector(p(x, y, c)); b.faces.new([b.verts.new(q) for q in (o - u, o + u, o + Vector((w, w, h)))]); s._take(b, 'T_turf', (0, 0, 0), None, 0, 1)
finish(s, 'Litter')
# A bare tree on the right, that reaches over the steps
s = Shape(); r_ = random.Random(77); tips = []
def grow(a, d, l, r, n):
    b = a + d * l; s._take(_rod(a, b, r), 'beam', (0, 0, 0), None, 0, 1)
    if n == 0: tips.append(b); return
    for k in range(3 if n > 3 and r_.random() < .5 else 2): t = Vector((r_.uniform(-1, 1), r_.uniform(-1, 1), r_.uniform(-.45, .75))); grow(b, (d + t * (.62 if k else .3) + LEAN * .12).normalized(), l * r_.uniform(.68, .86), r * (.74 if k == 0 else .56), n - 1)
LEAN = (R0.to_3x3() @ Vector((-.2, 1., -.05))); base = Vector(p(20.6, -3.75, lawn(20.6, -3.75) - .15)); a = base
for d, l, r in (((.02, -.05, 1), 1.1, .24), ((.0, .06, 1), 1.0, .2), ((-.08, .2, 1), .9, .18)): b = a + (R0.to_3x3() @ Vector(d)).normalized() * l; s._take(_rod(a, b, r), 'beam', (0, 0, 0), None, 0, 1); a = b
for d, l, r, n in (((-.25, 1., .75), 1.5, .13, 5), ((.5, .5, 1.), 1.25, .11, 5), ((-.2, -.5, 1.), 1.2, .1, 4), ((.1, 1., 1.3), 1.4, .1, 5)): grow(a, (R0.to_3x3() @ Vector(d)).normalized(), l, r, n)
for q in tips[::7]: leaf(s, q + Vector((0, 0, -.06)), (r_.uniform(-1, 1), r_.uniform(-1, 1), .3), .16, 'leaf')
finish(s, 'Bare')
# What hangs, and swings: the rosary from the hand, some ivy, and the twigs of a bush that weeps on the left
def hangs(name, style, pts, mat, r0, r1, end=None, more=None):
    n = None
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        h = Shape(); f = i / max(1, len(pts) - 2); h._take(_rod(Vector(a), Vector(b), r0 + (r1 - r0) * f), mat, (0, 0, 0), None, 0, 1)
        if more: more(h, Vector(a), Vector(b), i)
        if end and i == len(pts) - 2: end(h, Vector(b))
        n = finish(h, 'Sp%s_%s_%d' % (style, name, i), None, n, a)
def beads(h, a, b, i): [h.ball(.017, tuple(a.lerp(b, k / 3)), 'habit', seg=6) for k in range(3)]
def cross(h, b): h.box((.02, .02, .12), tuple(b - Vector((0, 0, .06))), 'gold', .004, face); h.box((.07, .02, .02), tuple(b - Vector((0, 0, .045))), 'gold', .004, face)
hangs('ros', 'Tag', [C(-.215 - .01 * i, .275, 1.57 - i * .1) for i in range(7)], 'habit', .006, .006, cross, beads)
for j, (r, h, n) in enumerate(((-1.32, 2.55, 4), (-.95, 3.0, 3), (-1.72, 2.2, 5))): hangs('ivy%d' % j, 'Cord', [G(r + .03 * i, -.14, h - i * .17) for i in range(n + 1)], 'T_ivy', .014, .01, None, lambda q, a, b, i: [leaf(q, tuple(a.lerp(b, k / 2)), out + right * rnd.uniform(-.6, .6), .15, 'T_ivy') for k in range(2)])
s = Shape(); foot = Vector(p(21.85, 2.95, 1.3)); [s._take(_rod(Vector(a), Vector(b), r), 'habit', (0, 0, 0), None, 0, 1) for a, b, r in ((foot, foot + Vector((0, 0, .9)), .04), (foot + Vector((0, 0, .9)), foot + Vector((.05, .02, 1.7)), .032), (foot + Vector((.05, .02, 1.7)), foot + Vector((.02, .05, 2.2)), .024))]; crown = foot + Vector((.02, .05, 2.15))
for j in range(11):
    a = -2.2 + j * .45; way = right * math.cos(a) * 1. + out * math.sin(a) * .75; l = r_.uniform(.75, 1.25); pts = [crown + way * l * f + up * (.42 * math.sin(f * 2.2) - .75 * f * f * l) for f in (0, .25, .5, .75, 1.)]; pts += [pts[-1] + way * .12 - up * .22, pts[-1] + way * .18 - up * .5]
    if j % 3 == 0: [s._take(_rod(a_, b_, .009), 'habit', (0, 0, 0), None, 0, 1) for a_, b_ in zip(pts[:4], pts[1:4])]; hangs('twig%d' % j, 'Cord', [tuple(q) for q in pts[3:]], 'habit', .009, .007)
    else: [s._take(_rod(a_, b_, .01 - .001 * i), 'habit', (0, 0, 0), None, 0, 1) for i, (a_, b_) in enumerate(zip(pts, pts[1:]))]
finish(s, 'Bush')
export('models/shrine.glb')
