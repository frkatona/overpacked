"""blender -b --factory-startup --python tools/make_town.py   Wednesday, the next stop after Tuesday: a street with two houses on it and a farm with grain bins beside the line, after six photographs.
Writes models/town.glb, its textures in models/town, and town.json, which is what the game walks on: how high the ground is, what stands on it and what there is to climb.
u goes out from the track towards the houses and w along the street, away from the yard. Whoever stands in the road and looks at the houses has u in front of them and w to their right.
The number on the house and the name on the bins aren't the real ones. Run make_yard.py first."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from place import *; from paint import _rod; begin(1961, 'models/town')
SET.update(scale=dict(siding=2.4, boards=2.4, shake=3.4, shingle=2.8, tar=5., drive=5., paver=2.4, field=2.6, zinc=2.4, tin=3., rib=3., stubble=4.4, lawn=4.2, leafy=4., gravel=3., skin=3., block=1.6, needle=2.2, reed=1.6, rust=2.6, concrete=3.2, wood=1.4, ivy=2.2, plat=4.))

# Textures ------------------------------------------------------------------------------------------------------------------------------
grooves('siding', 'moss', 16, 1.3, 1.).save('siding'); t = grooves('boards', 'barn', 32, 1.1); t.tone(X_ % 32 == 2, .4); t.save('boards')
t = courses('shake', 'shake', 13 if N % 13 == 0 else 16, 6, 14, .6, 3, (('slate', .02),)); t.t -= .3; g = val(48, cy=5); t.tone(g > .86, .5); t.tone(g < .16, -.5); f = fbm(3); t.tone(f < .3, -.4); t.save('shake')
t = courses('shingle', 'shingle', 8, 10, 18, .28, 0); f = val(64); t.tone(f > .86, .4); t.save('shingle')
asphalt('tar', 0., .006, 3); asphalt('drive', -.4, .012, 7)
t = Tex('sand')   # bricks laid flat, no two from the same firing
for r in range(16):
    for c in range(8): x0 = c * 16 + 8 * (r % 2); q = [(x0 + i) % N for i in range(16)]; k = rnd.choice(('sand', 'sand', 'concrete', 'concrete', 'habit', 'slate')); t.k[r * 8:r * 8 + 8, q] = IDX[k]; t.t[r * 8:r * 8 + 8, q] = rnd.uniform(-.5, .25)
t.tone(Y_ % 8 == 0, -.9); [t.t.__setitem__((slice(r * 8, r * 8 + 8), (c * 16 + 8 * (r % 2)) % N), -.9) for r in range(16) for c in range(8)]; t.save('paver')
cobble('field', 5, ('sand', 'slate', 'concrete', 'sand', 'habit'), 3.2, .5).save('field'); t = cobble('gravel', 22, ('concrete', 'slate', 'sand'), .9, .6); t.save('gravel')
t = Tex('zinc', carved=.8); t.tone(Y_ % 4 == 0, .6); t.tone(Y_ % 4 == 2, -.7); f = fbm(3, cy=1); t.tone(f < .3, -.5); t.tone(f > .72, .4); t.tone(Y_ % 32 == 31, -.6); t.save('zinc')   # corrugated all the way round
t = Tex('zinc', carved=.8); f = fbm(4); t.tone(f > .68, .45); t.tone(f < .3, -.45); t.kind(fbm(6) > .93, 'sand'); t.save('tin'); t = Tex('zinc'); t.t[:] = -.95; f = fbm(6); t.tone(f > .66, .5); t.save('rib')
t = Tex('zinc', carved=.8); t.tone(Y_ % 4 == 0, .5); t.tone(Y_ % 4 == 2, -.7); f = fbm(3); t.kind(f > .45, 'sand'); t.kind(f > .82, 'leaf'); t.tone(fbm(5) < .3, -.5); t.save('rust')
grass('lawn', .1, 0, 4, 4, 0); grass('stubble', -.1, 0, 90, 0, .12); grass('leafy', -.3, 0, 26, 130, .5)
t = Tex('straw'); g = val(64, cy=2); t.tone(g > .72, .7); t.tone(g < .3, -.7); t.kind(val(32, cy=2) > .8, 'habit'); t.tone(Y_ > 100, -.6); t.save('reed')   # last summer's grass, standing
t = Tex('marble'); t.t[:] = -.25; f = fbm(3, cy=1); t.tone(f < .3, -.4); t.tone(f > .7, .35); t.tone(X_ % 32 < 2, -.6); t.kind(fbm(5) > .93, 'lichen'); t.save('skin')   # what is stretched over the hoops
t = Tex('concrete'); [t.t.__setitem__((slice(r * 32, r * 32 + 32), [(c * 64 + 32 * (r % 2) + i) % N for i in range(64)]), rnd.uniform(-.5, .3)) for r in range(4) for c in range(2)]; f = val(48); t.tone(f > .8, .4); t.tone(f < .2, -.5); t.tone(Y_ % 32 == 0, -1.); [t.t.__setitem__((slice(r * 32, r * 32 + 32), (c * 64 + 32 * (r % 2)) % N), -1.) for r in range(4) for c in range(2)]; t.save('block')
t = Tex('tree'); f = val(32, cy=16); t.tone(f > .7, .8); t.tone(f < .3, -.6); t.tone(fbm(4) < .3, -.4); t.save('needle')
t = Tex('concrete'); f = val(64); t.tone(f > .84, .4); t.tone(f < .15, -.5); t.tone(Y_ % 64 == 0, -.9); t.tone(X_ % 64 == 0, -.9); g = fbm(3); t.tone(g < .3, -.35); t.save('plat')
sheet('concepts/wednesday-textures.png', 7)

# The ground -------------------------------------------------------------------------------------------------------------------------------
U0, W0, NU, NW = .6, 45., 108, 101; HALT, ROAD = -6.2, -5.2; GU, GW = U0 + np.arange(NU) * STEP, W0 + np.arange(NW) * STEP
uu, ww = np.meshgrid(GU, GW, indexing='ij')
ZR, ZG, ZF = -5.6, -5.15, -5.42   # in front of the red house, of the green one, and among the bins
H = np.interp(uu, [.6, 4.4, 7.6, 22, 25.55, 25.65 + .45, 33.1, 33.6], [HALT, HALT, ZF, ZF + .02, -5.06, ROAD, ROAD, -5.06]); H += .1 * np.sin(ww * .33 + uu * .21) * ease(uu, 6, 9) * (1 - ease(uu, 21, 24)) * (1 - ease(ww, 50, 54))
red = np.interp(uu, [33.6, 34.9, 36.4, 47.5, 54.2], [-5.06, -5.1, ZR, ZR, -6.3]); green = np.interp(uu, [33.6, 38.5, 46.5, 54.2], [-5.09, ZG, ZG - .15, -6.4]) - .75 * ease(ww, 82, 86.5) * ease(uu, 34.5, 38) * (1 - ease(uu, 50, 54) * .6)
k = ease(ww, 67.4, 72.2); H = np.where(uu > 33.35, red * (1 - k) + green * k, H); m = (uu > 33.3) & (uu < 34.2) & (ww > 71.8) & (ww < 81.2); H[m] = -5.17
m = (ww > 55.2) & (ww < 57.8) & (uu > 37.3) & (uu < 41.2); PORCH = -4.95; H[m] = np.interp(uu[m], [37.4, 38.9], [ZR, PORCH]); H = np.round(H, 2)
settle(U0, W0, H); data.update(halt=[56., 80.], mark=-60., road=ROAD)
def what(u, w):
    if 26.1 < u < 33.1: return 'T_tar'
    if u < 4.6: return 'T_plat' if 56 < w < 80 else 'T_gravel'
    if u < 26.1: return 'T_gravel' if (70.6 < w < 76.4 and u > 15.5) or (u > 6 and math.hypot(u - 13.2, w - 79.6) < 6.9 and u < 21) or (u < 7.4 and w > 55) else 'T_stubble'
    if u > 47.6 or w < 47.2 or w > 86.5 or (w > 81.6 and u > 33): return 'T_leafy'
    return 'T_leafy' if 71.4 < w < 73 and u > 35 else 'T_lawn'
earth(what); s = Shape()
lay(s, [(33.05, 70.9), (34.2, 71.9), (36, 72.6), (38.6, 72.9)], [(33.05, 82.6), (34.2, 81.6), (36, 80.6), (38.6, 80.1)], 'T_drive'); lay(s, [(35.3, 57.9), (36.4, 56.6), (37.5, 55.3)], [(35.3, 68.6), (37.6, 67.9), (39.6, 67.4)], 'T_paver', .035); lay(s, [(33.05, 66.6), (34.4, 66.9), (35.6, 65.4)], [(33.05, 70.2), (34.4, 69.6), (35.6, 68.4)], 'T_paver', .03)
for u in (25.85, 33.35):   # kerbs, in lengths, with a gap for the drive and one for the drain
    w = 45.2
    while w < 94.6:
        l = min(rnd.uniform(1.6, 2.3), 94.8 - w)
        if u < 30 or not (w + l > 70.9 and w < 82.4 or w + l > 66.8 and w < 70.) and not 51.9 < w + l / 2 < 54.1: bx(s, (.3, l - .03, .34), (u, w + l / 2, -5.19 + (.03 if u < 30 else .01)), 'T_concrete', .04)
        elif u > 30 and not 51.9 < w + l / 2 < 54.1: bx(s, (.3, l - .03, .12), (u, w + l / 2, -5.2), 'T_concrete', .02)
        w += l
bx(s, (.34, 2.5, .13), (33.35, 53, -5.05), 'strap', .03); bx(s, (.1, 2.3, .3), (33.4, 53, -5.2), 'black', 0); bx(s, (.62, 2.0, .05), (32.8, 53, ROAD + .01), 'dark', .01); [bx(s, (.56, .07, .06), (32.8, 52.1 + k * .2, ROAD + .02), 'metal', .01) for k in range(10)]   # the drain, that swallows leaves and gives back luggage
for i in range(7): bx(s, (.13, 2.0, .02), (29.6, 48.6 + i * 6.6, ROAD + .02), 'gold', 0)   # what is left of the line down the middle
bx(s, (.16, 24, 1.1), (U0 - .06, 68, HALT - .56), 'T_concrete', .02); bx(s, (.3, 24, .1), (U0 + .16, 68, HALT + .01), 'hazard', .02); [bx(s, (.3, l, 1.2), (U0 - .12, c, HALT - .62), 'T_field', .03) for l, c in ((11, 50.5), (15, 87.5))]
finish(s, 'Laid'); s = Shape(); edge = [(u, W0) for u in np.arange(U0, GU[-1], 1.6)] + [(GU[-1], w) for w in np.arange(W0, GW[-1], 1.6)] + [(u, GW[-1]) for u in np.arange(GU[-1], U0, -1.6)] + [(U0, w) for w in np.arange(GW[-1], W0, -1.6)]   # and the rock it all stands on
crag(edge, (27.3, 70.), lambda u: u <= U0 + .01)


# The green house ------------------------------------------------------------------------------------------------------------------------------
# A garage on the left and the house itself on the right, both of them with a front of shakes that leans back; the windows upstairs are cut out of it.
z = ZG; gl, gr, hr = 73., 78.6, 85.8; s = Shape(); d = Shape()   # d is what's only worth drawing from near by
lean = lambda h: 37.95 + (h - 2.3) / 4.2   # how far back the big front is at a height
def shakes(s, a, b, lo, hi, at, ragged=True):
    """A leaning field of shakes from height lo to hi; the lowest row hangs down unevenly."""
    slab(s, [(at(lo), a, z + lo), (at(lo), b, z + lo), (at(hi), b, z + hi), (at(hi), a, z + hi)], 'T_shake', .16)
    w = a
    while ragged and w < b - .05: l = min(rnd.uniform(.13, .3), b - w); h = rnd.uniform(.3, .5); bx(s, (.05, l - .02, h), (at(lo) - .035 + rnd.uniform(-.02, .02), w + l / 2, z + lo + h * .5 - rnd.uniform(.05, .16)), 'T_shake', 0, 0, (0, 12, A0)); w += l
    for i in range(int((b - a) * (hi - lo) * 1.1)): h = rnd.uniform(lo + .4, hi - .3); bx(s, (.05, rnd.uniform(.14, .26), .3), (at(h) - .035, rnd.uniform(a + .2, b - .2), z + h), 'T_shake', 0, 0, (0, 13, A0))   # and here and there one stands off
gm = lambda h: 38.05 + (h - 2.1) * .42
shakes(s, gl - .08, gr + .02, 2.1, 3.75, gm); shakes(s, gr - .06, 80.1, 2.3, 6.5, lean); shakes(s, 81.15, 83.85, 2.3, 6.5, lean); shakes(s, 84.8, hr + .08, 2.3, 6.5, lean)
for a, b in ((80.1, 81.15), (83.85, 84.8)):   # the two slots, with a window in each
    shakes(s, a - .01, b + .01, 4.62, 6.5, lean, False); bx(s, (.14, b - a, .98), (38.6, (a + b) / 2, z + 2.8), 'T_siding', 0)
    for q in (a, b): slab(s, [(lean(2.3), q, z + 2.3), (38.75, q, z + 2.3), (38.95, q, z + 4.7), (lean(4.7), q, z + 4.7)], 'T_siding', .05)
    bx(s, (.12, b - a - .04, 1.36), (38.6, (a + b) / 2, z + 3.95), 'pale', .02); [bx(s, (.06, (b - a) / 2 - .12, 1.2), (38.53, (a + b) / 2 + o * (b - a) / 4, z + 3.95), 'grey' if o < 0 else 'booth', .01) for o in (-1, 1)]; [bx(s, (.05, .1, 1.18), (38.5, (a + b) / 2 + o, z + 3.95), 'pale', .01) for o in (-.36, .34)]
slab(s, [(gm(3.75), gl - .1, z + 3.78), (gm(3.75), gr, z + 3.78), (46.5, gr, z + 3.62), (46.5, gl - .1, z + 3.62)], 'T_shingle', .12, 'pale'); slab(s, [(38.93, gr - .08, z + 6.55), (38.93, hr + .1, z + 6.55), (46.6, hr + .1, z + 4.75), (46.6, gr - .08, z + 4.75)], 'T_shingle', .14, 'pale')
wall = lambda w, pts, thick=.12: slab(s, [(u, w, z + h) for u, h in pts], 'T_siding', thick)
wall(gl, [(38.5, -.5), (38.5, 2.2), (38.15, 2.2), (38.72, 3.7), (46.45, 3.55), (46.45, -.8)]); wall(gr, [(39.6, -.3), (39.6, 2.3), (37.98, 2.3), (38.92, 6.45), (46.45, 4.68), (46.45, -.8)]); wall(hr, [(38.5, -.9), (38.5, 2.3), (37.98, 2.3), (38.92, 6.45), (46.45, 4.68), (46.45, -1.2)]); bx(s, (.14, hr - gl, 6.4), (46.45, (gl + hr) / 2 + 0., z + 1.2), 'T_siding', 0, 0, None)
bx(s, (.16, hr - 80., 3.1), (38.56, (80 + hr) / 2, z + .82), 'T_siding', 0); bx(s, (.2, hr - 80.2, .62), (38.55, (80.2 + hr) / 2 + .1, z - .62), 'T_concrete', .02); bx(s, (1.2, .14, 2.6), (39.15, 80.02, z + 1.1), 'T_siding', 0); bx(s, (.14, 1.5, 2.6), (39.78, 79.3, z + 1.1), 'T_siding', 0); bx(s, (1.9, 7.2, .12), (39., 82.2, z + 2.34), 'T_siding', 0)
bx(s, (.14, .75, 2.4), (38.55, 73.36, z + 1.05), 'T_siding', 0); bx(s, (.14, .56, 2.4), (38.55, 78.34, z + 1.05), 'T_siding', 0); bx(s, (.14, 5.5, .3), (38.55, 75.8, z + 2.2), 'T_siding', 0)
b_ = (75.9, 4.34)   # the garage: how wide its door is, and what is behind it when it goes up
bx(s, (.1, b_[1], 2.2), (41.4, b_[0], z + 1.1), 'black', 0); bx(s, (2.9, .1, 2.2), (39.95, 73.72, z + 1.1), 'black', 0); bx(s, (2.9, .1, 2.2), (39.95, 78.08, z + 1.1), 'black', 0); bx(s, (2.9, b_[1], .1), (39.95, b_[0], z + 2.16), 'black', 0)
for k in range(9): suitcase(s, rnd.uniform(.8, 1.2), .5, rnd.uniform(.4, .6), P(41., 74.2 + (k % 5) * .85, z + .28 + (k // 5) * .62), A0 + 90, ('coral', 'mustard', 'navy', 'teal', 'plum')[k * 3 % 5])
g = Shape()
for r in range(4):
    bx(g, (.07, b_[1], .53), (38.44, b_[0], z + .29 + r * .535), 'pale', .015)
    for c in range(8): bx(g, (.03, .4, .32), (38.4, b_[0] - b_[1] / 2 + .29 + c * .54, z + .29 + r * .535), 'marble', .012)
finish(g, 'GarageDoor', None, None, P(38.44, b_[0], z))
s.box((1.25, 1.0, 6.4), P(44.2, 78.05, z + 3.1), 'T_siding', .02, yaw()); bx(s, (.75, .5, .3), (44.2, 78.05, z + 6.4), 'coral', .04); bx(s, (1.0, .75, .07), (44.2, 78.05, z + 6.72), 'metal', .02); [bx(s, (.05, .05, .25), (44.2 + a, 78.05 + c, z + 6.6), 'metal', 0) for a in (-.3, .3) for c in (-.2, .2)]
bx(d, (.1, .95, 2.12), (39.68, 79.28, z + 1.12), 'pale', .02); bx(d, (.06, .7, 1.8), (39.63, 79.28, z + 1.14), 'dark', .01); d.ball(.05, P(39.58, 79.6, z + 1.05), 'brass', seg=8); bx(d, (.08, .2, 1.9), (39.68, 79.87, z + 1.2), 'pale', .01); bx(d, (.05, .1, 1.7), (39.64, 79.87, z + 1.2), 'booth', .01); bx(d, (.1, .1, 2.4), (38.45, 79.62, z + 1.15), 'T_siding', .01); bx(d, (1.5, 1.45, .16), (39.0, 79.3, z + .06), 'T_concrete', .03); bx(d, (.6, .8, .03), (39.2, 79.25, z + .155), 'dark', .01)
for c, a, h in (('4', 78.15, 1.98), ('0', 78.32, 1.84), ('6', 78.49, 1.7)): words(d, c, .26, (38.45, a, z + h), 'pale')
bx(d, (.03, .1, .2), (38.45, 78.3, z + 1.36), 'black', .01); rod(d, (38.3, 78.42, z + .3), (38.44, 78.5, z + 1.45), .018, 'sand'); bx(d, (.1, .3, .34), (38.28, 78.41, z + .18), 'straw', .03, 0, None, (.8, .4)); d.cyl(.14, .32, P(38.25, 80.2, z + .3), 'pale', r2=.16, seg=12); d.ring(.13, .012, P(38.25, 80.2, z + .52), 'metal', (90, 0, A0), 12, 5)   # a broom and a bucket, for somebody who meant to come back out
bx(d, (.12, .16, .1), (gm(2.75) - .1, 75.9, z + 2.75), 'pale', .02); [d.ball(.075, P(gm(2.75) - .2, 75.9 + o, z + 2.68), 'pale', seg=8) for o in (-.11, .11)]; d.box((.6, .06, .75), P(39.85, gr - .08, z + 5.45), 'dark', .01, yaw()); [bx(d, (.56, .1, .05), (39.85, gr - .1, z + 5.17 + k * .11), 'T_siding', 0) for k in range(6)]
for u, h, a, b in ((41.5, 4.72, .5, .6), (43., 4.3, .42, .4), ): bx(d, (a + .12, .08, b + .12), (u, gr - .08, z + h), 'pale', .015); bx(d, (a, .1, b), (u, gr - .1, z + h), 'booth', .01)
bx(d, (.5, .1, .8), (40.2, gl - .08, z + 1.3), 'pale', .02); bx(d, (.4, .12, .7), (40.2, gl - .09, z + 1.3), 'booth', .01); bx(d, (.3, .22, .42), (39.3, gl - .16, z + .75), 'grey', .04); d.cyl(.26, .5, P(38.1, 72.7, z + .25), 'black', r2=.3, seg=12)
for w0, n_ in ((80.35, 26), (80.62, 34), (80.95, 24), (82.35, 22), (81.7, 9)):   # last year's vine
    pts = [(38.44, w0 + .05 * math.sin(k * 1.3 + w0), z - .3 + k * .075) for k in range(n_)]; [rod(d, a, b, .012, 'habit') for a, b in zip(pts[::3], pts[3::3])]; [leaf(d, V(*pts[rnd.randrange(n_)]) + (R0 @ Vector((-.05, rnd.uniform(-.1, .1), rnd.uniform(-.05, .05)))), R0 @ Vector((-1, rnd.uniform(-.5, .5), .4)), rnd.uniform(.09, .15), rnd.choice(('T_ivy', 'T_ivy', 'leaf'))) for _ in range(n_ * 2)]
finish(s, 'Green'); finish(d, 'FineGreen')
solid(38.5, 46.5, gl, gr, z - 1, z + 3.7, roof='g1'); solid(38.5, 46.5, 80., hr, z - 1.4, z + 2.4, roof='g2'); solid(39.75, 46.5, gr, 80., z - 1, z + 2.4, roof='g2'); solid(37.95, 46.5, gr, hr, z + 2.35, z + 4., nav=0, roof='g2'); solid(43.6, 44.8, 77.5, gr, z + 3, z + 6.6, nav=0); solid(37.9, 38.7, gl - .1, gr, z + 2.02, z + 3.7, nav=0); solid(38.1, 38.95, gr - .1, hr + .1, z + 3.9, z + 6.4, nav=0)
deck('g1', 'tab', ax='u', tab=[[38.65, z + 3.8], [46.5, z + 3.64]], lo=[[0, gl]], hi=[[0, gr]], base=z + 2.4); deck('g2', 'tab', ax='u', tab=[[38.9, z + 6.57], [46.5, z + 4.78]], lo=[[0, gr]], hi=[[0, hr]], base=z + 3.9)
link('G', 'g1', 'leap'); link('g1', 'g2', 'leap'); link('G', 'g2', 'down')

# The red house --------------------------------------------------------------------------------------------------------------------------------------
# On the left a great roof that comes down nearly to the ground, wider at the bottom than at the top; on the right a long low one; the door between them, up four steps.
z = ZR; s = Shape(); d = Shape(); E1, T1 = z + 1.7, z + 5.65; E2, T2 = z + 2.5, z + 4.3
slab(s, [(38.2, 47.0, E1), (38.2, 55.6, E1), (43., 55.6, T1), (43., 49.9, T1)], 'T_shingle', .16, 'dark'); slab(s, [(47.6, 47.4, E1 + .2), (47.6, 55.6, E1 + .2), (43., 55.6, T1), (43., 49.9, T1)], 'T_shingle', .16, 'dark'); slab(s, [(41.4, 51.4, z + 4.52), (41.4, 55.66, z + 4.52), (43.25, 55.66, z + 6.02), (43.25, 51.4, z + 6.02)], 'T_shingle', .2, 'dark'); slab(s, [(44.6, 51.4, z + 4.6), (44.6, 55.66, z + 4.6), (43.2, 55.66, z + 6.02), (43.2, 51.4, z + 6.02)], 'T_shingle', .2, 'dark'); bx(s, (.3, 4.4, .08), (43.22, 53.5, z + 6.03), 'dark', .02)
slab(s, [(38.9, 57.5, E2), (38.9, 67.7, E2), (42.9, 65.7, T2), (42.9, 55.5, T2), (40.4, 55.5, z + 3.18)], 'T_shingle', .16, 'dark'); slab(s, [(46.9, 55.5, E2), (46.9, 67.7, E2), (42.9, 65.7, T2), (42.9, 55.5, T2)], 'T_shingle', .16, 'dark'); slab(s, [(38.15, 55.4, z + 2.86), (38.15, 57.85, z + 2.86), (41., 57.85, z + 3.5), (41., 55.4, z + 3.5)], 'T_shingle', .16, 'coral')
R_ = 'T_boards'; slab(s, [(38.4, 55.45, E1), (39.2, 55.45, z - .3), (47.3, 55.45, z - .3), (47.3, 55.45, E1 + .2), (43., 55.45, T1 - .1)], R_, .1); slab(s, [(39.2, 48.2, z - .3), (39.2, 48.2, E1 + .5), (43., 50.1, T1 - .15), (47.3, 48.2, E1 + .3), (47.3, 48.2, z - .3)], R_, .1); bx(s, (.14, 7.3, 2.6), (39.25, 51.8, z + .95), R_, 0); bx(s, (.14, 19., 3.2), (46.7, 57.6, z + 1.1), R_, 0)
bx(s, (.14, 9.6, 1.9), (39.72, 62.4, z + 1.7), R_, 0); bx(s, (.3, 9.7, 1.3), (39.66, 62.4, z + .42), 'T_field', .02); bx(s, (.36, 9.74, .07), (39.65, 62.4, z + 1.08), 'T_concrete', .01); slab(s, [(39.7, 67.2, z - .3), (39.7, 67.2, E2), (42.9, 66.1, T2 - .12), (46.6, 67.2, E2), (46.6, 67.2, z - .3)], R_, .1); bx(s, (6.9, .3, 1.3), (43.2, 67.2, z + .42), 'T_field', .02)
bx(s, (3.1, .14, 3.2), (40.2, 57.65, z + 1.45), R_, 0); bx(s, (.14, 2.3, 3.6), (40.85, 56.5, z + 1.9), R_, 0); bx(s, (.26, .26, 2.4), (38.6, 55.5, z + .9), R_, .02); bx(s, (.16, .5, 2.6), (38.75, 55.4, z + 1.0), R_, 0)
for k in range(5): bx(s, (.62 if k < 4 else 2.0, 2.5, .2), (37.62 + k * .375 + (.7 if k == 4 else 0), 56.5, z + .06 + k * .147), 'T_field', .02); bx(s, (.09, 2.52, .05), (37.36 + k * .375, 56.5, z + .165 + k * .147), 'T_concrete', .01)
bx(s, (.85, 1.1, 1.7), (43.6, 62.6, z + 4.75), 'T_field', .03); bx(s, (.95, 1.2, .1), (43.6, 62.6, z + 5.6), 'T_concrete', .02); [bx(s, (.3, .3, .3), (43.6, 62.35 + o, z + 5.78), 'T_field', .03) for o in (0, .5)]; s.cyl(.07, .5, P(41.2, 64.4, z + 3.9), 'pale', seg=8); s.cyl(.2, .04, P(41.2, 64.4, z + 3.64), 'pale', seg=10)
P_ = PORCH; bx(d, (.1, 1.9, 2.3), (40.74, 56.5, P_ + 1.15), 'habit', .02)   # the two doors, with an oval of glass in each and a long thin one at both sides
for o in (-1, 1):
    bx(d, (.07, .72, 2.06), (40.68, 56.5 + o * .38, P_ + 1.05), 'wooddark', .03); d.ball(.27, P(40.63, 56.5 + o * .38, P_ + 1.36), 'glow' if o < 0 else 'odd', (.12, .62, 1.35), yaw(), 14); [rod(d, (40.6, 56.5 + o * .38, P_ + 1.36 + a), (40.6, 56.5 + o * .38 + .1, P_ + 1.36 + b), .012, 'dark') for a, b in ((-.3, 0), (0, .3), (.3, 0), (0, -.3))]; bx(d, (.05, .5, .1), (40.62, 56.5 + o * .38, P_ + .45), 'habit', .03); bx(d, (.05, .4, .07), (40.62, 56.5 + o * .38, P_ + .28), 'habit', .03); bx(d, (.06, .05, .3), (40.6, 56.5 + o * .07, P_ + 1.0), 'brass', .01); bx(d, (.08, .2, 1.9), (40.72, 56.5 + o * .9, P_ + 1.15), 'habit', .02); bx(d, (.09, .11, 1.6), (40.7, 56.5 + o * .9, P_ + 1.2), 'booth', .01)
bx(d, (.3, .26, .26), (40.5, 57.35, P_ + .13), 'pale', .02); rod(d, (37.5, 57.78, z + .1), (37.5, 57.78, z + 1.05), .025, 'iron'); rod(d, (39., 57.78, P_), (39., 57.78, P_ + .95), .025, 'iron'); rod(d, (37.5, 57.78, z + 1.05), (39., 57.78, P_ + .95), .028, 'iron')
w = 48.4
while w < 55.1: l = rnd.uniform(.36, .5); [bx(d, (.3, l - .015, .19), (36.85 + .25 * (w - 48.4) / 7 + rnd.uniform(-.02, .02), w + l / 2 + (.2 if k % 2 else 0), z + .06 + k * .19), 'T_block', .02) for k in range(3 if w > 52.6 else 2)]; w += l
[bx(d, (.42, .3, .19), (37.3 + k * .4, 55.12, z + .06 + r * .19), 'T_block', .02) for k in range(3) for r in range(4)]; [d.ball(rnd.uniform(.08, .16), P(rnd.uniform(36.1, 36.7), rnd.uniform(49, 55.4), z + .1), rnd.choice(('T_concrete', 'slate', 'sand')), (1.2, 1, .6), yaw(rnd.uniform(0, 90)), 7) for _ in range(46)]
bx(d, (.2, .26, .42), (39.5, 65.3, z + 1.55), 'pale', .03); rod(d, (39.5, 65.3, z + 1.4), (39.5, 65.3, z + .2), .02, 'metal')
strings(d, (38.12, 47., E1 - .1), (38.12, 55.7, E1 - .1)); strings(d, (38.12, 55.72, E1), (43., 55.72, T1)); strings(d, (38.08, 55.4, z + 2.72), (38.08, 57.9, z + 2.72)); strings(d, (38.08, 57.92, z + 2.72), (38.9, 57.92, z + 2.62)); strings(d, (38.82, 57.6, E2 - .1), (38.82, 67.8, E2 - .1)); finish(s, 'Red'); finish(d, 'FineRed')
solid(39.2, 47.3, 48.2, 55.5, z - 1, z + 2., roof='r1'); solid(39.6, 46.7, 57.6, 67.3, z - 1, z + 2.6, roof='r2'); solid(40.75, 42.7, 55.5, 57.6, z - 1, z + 2.9, roof='porch'); solid(42.7, 46.7, 55.5, 57.6, z - 1, z + 2.4, roof='r2'); solid(38.35, 39.3, 55.3, 55.55, z - 1, z + 1.8, nav=0); solid(38.9, 40.8, 57.6, 57.75, z - 1, z + 2.6, nav=0)
deck('r1', 'tab', ax='u', tab=[[38.2, E1 + .02], [43., T1 + .02], [47.6, E1 + .22]], lo=[[38.2, 47.], [43., 49.9], [47.6, 47.4]], hi=[[0, 55.6]], base=E1 - .15); deck('r2', 'tab', ax='u', tab=[[38.9, E2 + .02], [42.9, T2 + .02], [46.9, E2 + .02]], lo=[[0, 55.6], [40.6, 55.6]], hi=[[38.9, 67.7], [42.9, 65.7], [46.9, 67.7]], base=E2 - .15)
data['decks'][-1]['lo'] = [[38.9, 57.7], [42.6, 57.7], [42.7, 55.6]]; deck('porch', 'tab', ax='u', tab=[[38.15, z + 2.9], [42.75, T2 + .02]], lo=[[0, 55.5]], hi=[[0, 57.75]], base=z + 2.72); link('r1', 'porch', 'leap'); link('porch', 'r2', 'leap'); link('G', 'porch', 'leap')
link('G', 'r1', 'leap'); link('G', 'r2', 'leap'); link('r1', 'r2', 'leap')

# The bins ---------------------------------------------------------------------------------------------------------------------------------------------
TAN = math.tan(math.radians(27)); tops = {}
def bin_(name, u, w, r, high, z0, ribs, skin='T_zinc', slope=TAN, stair=None, badge=False, vents=8, cap=True):
    s = Shape(); d = Shape(); e = z0 + high; seg = max(20, int(r * 9)); s.cyl(r + .22, .5, P(u, w, z0 + .0), 'T_concrete', seg=seg, bevel=0); s.cyl(r, high, P(u, w, z0 + high / 2), skin, seg=seg, bevel=0); at = lambda a, q, h: (u + q * math.cos(math.radians(a)), w + q * math.sin(math.radians(a)), h)
    for i in range(ribs): a = (i + .5) * 360 / ribs; bx(s, (.09, .13, high - .1), at(a, r + .03, z0 + high / 2), 'T_rib', 0, -a)
    [s.ring(r + .03, .045, P(u, w, h), 'T_rib', seg=seg, around=4) for h in ([z0 + high * .69] if r > 4.5 else [])]; s.ring(r + .07, .07, P(u, w, e), 'T_tin', seg=seg, around=5); b = bmesh.new(); tip = e + (r + .12) * slope
    ro = [b.verts.new(P(*at(i * 360 / seg, r + .12, e))) for i in range(seg)]; ri = [b.verts.new(P(*at(i * 360 / seg, .42, tip - .42 * slope))) for i in range(seg)]; [b.faces.new((ro[i], ro[(i + 1) % seg], ri[(i + 1) % seg], ri[i])) for i in range(seg)]; b.faces.new(ri); s._take(b, 'T_tin', (0, 0, 0), None, 0, 1)
    for i in range(ribs): a = i * 360 / ribs; rod(s, at(a, r + .1, e + .04), at(a, .45, tip - .45 * slope + .04), .032, 'T_rib')
    for i in range(vents): a = (i + .5) * 360 / vents; q = r * .8; h = tip - q * slope; d.ball(.26, P(*at(a, q, h + .12)), 'T_tin', (1.15, .95, .9), yaw(-a), 10); bx(d, (.06, .4, .26), at(a, q + .24, h + .06), 'dark', .01, -a)
    if cap: s.cyl(.46, .22, P(u, w, tip - .1), 'T_tin', seg=14); s.cyl(.3, .22, P(u, w, tip + .1), 'T_tin', r2=.4, seg=12)
    if badge: q = 1 if r > 4.5 else .8; a = 4 if r > 4.5 else 10; words(d, 'HOLD', .95 * q, at(a, r + .12, e - .8 * q), 'dark', 90 - a, .03); [bx(d, (.05, 3.5 * q, .07), at(a, r + .1, e - .8 * q + o), 'dark', 0, -a) for o in (-.62 * q, .62 * q)]
    if stair:
        a0, a1 = stair; n = int(round(high / .2)); up = 1 if a1 > a0 else -1; mid_ = r + .1 + .55
        for i in range(n): a = a0 + (a1 - a0) * (i + .5) / n; bx(d, (1.02, math.radians(abs(a1 - a0)) * mid_ / n * 1.12, .06), at(a, mid_, z0 + (i + 1) * high / n - .03), 'T_tin' if i % 2 else 'T_rib', 0, -a)
        for q in (r + 1.18,):
            pts = [at(a0 + (a1 - a0) * i / 30, q, z0 + high * i / 30) for i in range(31)]; [rod(s, (*a[:2], a[2] - .05), (*b[:2], b[2] - .05), .11, 'T_tin') for a, b in zip(pts, pts[1:])]
            if q > r + .5: [rod(s, (*a[:2], a[2] + .95), (*b[:2], b[2] + .95), .045, 'T_tin') for a, b in zip(pts, pts[1:])]; [rod(s, a, (*a[:2], a[2] + .95), .04, 'T_tin') for a in pts[::5]]
        for i in range(1, 9): a = a0 + (a1 - a0) * i / 9; h = z0 + high * i / 9; rod(s, at(a, r, h - .9), at(a, r + 1.1, h - .1), .035, 'T_rib')
        data['decks'].append(dict(name='s' + name, k='helix', u=u, w=w, r=r + .1, wide=1.1, a0=a0, a1=a1, y0=round(z0, 3), y1=round(e, 3))); link('G', 's' + name, 'foot'); link('s' + name, name, 'head')
    deck(name, 'cone', u=u, w=w, r=round(r + .12, 3), y0=round(e + .02, 3), y1=round(tip, 3)); round_(u, w, r + .02, z0 - 1.2, e, roof=name, cone=round(tip, 3)); tops[name] = (u, w, tip); finish(s, 'Bin' + name); finish(d, 'FineBin' + name); return at, e, tip
Z_ = ZF - .03; atA, eA, tA = bin_('A', 13.2, 79.6, 5.2, 9., Z_, 30, stair=(76, -58), badge=True, vents=10); atB, eB, tB = bin_('B', 12.6, 68.4, 4.2, 8.2, Z_, 24, stair=(-80, 44)); atC, eC, tC = bin_('C', 12.8, 58.4, 3.4, 7.5, Z_, 20, stair=(-82, 64), badge=True, cap=False)
bin_('D', 19.6, 62.9, 1.8, 2.9, Z_, 14, 'T_rust', .55, vents=4); bin_('E', 5.8, 84.1, 1.75, 3.0, G(5.8, 84.1) - .1, 14, 'T_rust', .55, vents=4); link('G', 'D', 'leap'); link('G', 'E', 'leap')
s = Shape(); d = Shape(); a, b = atA(-79, 5.25, eA + .02), atB(66, 4.25, eB + .02); L_ = math.hypot(b[0] - a[0], b[1] - a[1])   # from the one roof to the other
dirv = ((b[0] - a[0]) / L_, (b[1] - a[1]) / L_); side = (-dirv[1], dirv[0]); a = (a[0] - dirv[0] * .5, a[1] - dirv[1] * .5, a[2] + .12); b = (b[0] + dirv[0] * .5, b[1] + dirv[1] * .5, b[2] + .12)
gang(s, a, b, 1.15, 'T_tin'); span('AB', a, b, 1.15, rail=1); link('A', 'AB', 'walk'); link('AB', 'B', 'walk')
cu, cw, cz = 12.8, 58.4, tC + .05; bx(s, (3.5, 3.5, .12), (cu, cw, cz - .06), 'metal', .02); [bx(s, (.16, .16, 1.5), (cu + a_ * 1.6, cw + c * 1.6, cz - .8), 'T_rib', 0) for a_ in (-1, 1) for c in (-1, 1)]   # a platform on the third, with something standing on it that nobody signed for
for a_, c, e_, g_ in ((-1.7, -1.7, -1.7, 1.7), (-1.7, 1.7, -.2, 1.7), (-1.7, -1.7, 1.7, -1.7), (1.7, -1.7, 1.7, -.5)): [rod(s, (cu + a_, cw + c, cz + h), (cu + e_, cw + g_, cz + h), .045, 'T_tin') for h in (.95,)]; [rod(s, (cu + a_ + (e_ - a_) * f, cw + c + (g_ - c) * f, cz), (cu + a_ + (e_ - a_) * f, cw + c + (g_ - c) * f, cz + .95), .045, 'T_tin') for f in (0, .5, 1)]
deck('Ct', 'tab', ax='u', tab=[[cu - 1.75, cz], [cu + 1.75, cz]], lo=[[0, cw - 1.75]], hi=[[0, cw + 1.75]], base=cz - .5); link('C', 'Ct', 'leap')
# The two legs that lift the corn up, and the spouts that let it down again: into the bins, and into the wagons on the line
lu, lw, top_ = 18.5, 73.2, 13.2
for o in (-.33, .33): bx(s, (.3, .42, top_ - Z_), (lu, lw + o, (top_ + Z_) / 2), 'T_tin', .01); [bx(s, (.34, .46, .05), (lu, lw + o, h), 'T_rib', 0) for h in np.arange(Z_ + 1.5, top_, 1.9)]
bx(s, (.75, 1.3, 1.), (lu, lw, top_ + .3), 'T_tin', .12); s.cyl(.5, .8, P(lu, lw, top_ + .8), 'T_tin', rot=(90, 0, A0 + 90), seg=14); bx(s, (.6, 1.3, .7), (lu, lw, Z_ + .3), 'T_tin', .05)
for h in np.arange(Z_ + .3, top_ - .4, .5): bx(s, (.05, .4, .06), (lu + .32, lw, h), 'T_tin', 0)
[rod(s, (lu + .32, lw + o, Z_), (lu + .32, lw + o, top_), .035, 'T_tin') for o in (-.2, .2)]; [s.ring(.34, .035, P(lu + .55, lw, h), 'T_tin', yaw(), 12, 4) for h in np.arange(Z_ + 2.6, top_, 1.6)]
tu, tw, tt = 10.3, 73.9, 16.4
for a_, c in ((-1, -1), (-1, 1), (1, -1), (1, 1)): rod(s, (tu + a_ * .55, tw + c * .55, Z_), (tu + a_ * .55, tw + c * .55, tt - 1.5), .06, 'T_tin')
for i in range(10): h = Z_ + .4 + i * 2.; k_ = 1 if i % 2 else -1; [rod(s, (tu + a_, tw + c, h), (tu + e_, tw + g_, h + 2.), .045, 'T_tin') for a_, c, e_, g_ in ((-.55, -.55 * k_, -.55, .55 * k_), (.55, -.55 * k_, .55, .55 * k_), (-.55 * k_, -.55, .55 * k_, -.55), (-.55 * k_, .55, .55 * k_, .55))]
bx(s, (.4, .5, tt - Z_), (tu, tw, (tt + Z_) / 2), 'T_tin', .01); bx(s, (2.2, 2.2, .08), (tu, tw, tt - 3.3), 'metal', .02); [rod(s, (tu + a_, tw + c, tt - 2.4), (tu + e_, tw + g_, tt - 2.4), .03, 'steel') for a_, c, e_, g_ in ((-1.1, -1.1, 1.1, -1.1), (1.1, -1.1, 1.1, 1.1), (1.1, 1.1, -1.1, 1.1), (-1.1, 1.1, -1.1, -1.1))]; [rod(s, (tu + a_, tw + c, tt - 3.3), (tu + a_, tw + c, tt - 2.4), .03, 'steel') for a_ in (-1.1, 1.1) for c in (-1.1, 1.1)]; bx(s, (.8, 1.2, 1.1), (tu, tw, tt), 'T_tin', .14); s.cyl(.6, .7, P(tu, tw, tt - 1.6), 'T_tin', r2=.25, seg=12); s.cyl(.25, .7, P(tu, tw, tt - 2.2), 'T_tin', r2=.6, seg=12)
def spout(s, a, b, r=.17, braces=1):
    a, b = Vector(a), Vector(b); s.cyl(r, (b - a).length, P(*((a + b) / 2)), 'T_tin', rot=[math.degrees(v) for v in (R0.to_3x3() @ Vector((b.x - a.x, a.y - b.y, b.z - a.z))).to_track_quat('Z', 'Y').to_euler()], seg=9, bevel=0); f = (b - a).normalized(); q = f.cross(Vector((0, 0, 1))).normalized(); v = f.cross(q)
    for i in range(braces):   # the diamonds that keep it straight
        c = a.lerp(b, (i + 1) / (braces + 1)); pts = [c + q, c + v, c - q, c - v]; [rod(s, pts[k], pts[(k + 1) % 4], .035, 'T_tin') for k in range(4)]; [rod(s, pts[k], pts[k + 2], .035, 'T_tin') for k in (0, 1)]
hub = (tu, tw, tt - 2.); spout(s, hub, (13.2, 79.6, tA + .5)); spout(s, hub, (12.6, 68.4, tB + .5), braces=0); spout(s, hub, (12.1, 58.9, tC + 1.5), braces=2); spout(s, hub, (19.6, 62.9, tops['D'][2] + .4), braces=2); LD = (-1.4, 85.6, -2.5); spout(s, hub, (LD[0], LD[1], LD[2] + 1.), braces=1); s.cyl(.2, 1.2, P(LD[0], LD[1], LD[2] + .5), 'T_tin', r2=.34, seg=10, bevel=0)
rod(s, (1.3, LD[1], -6.4), (1.3, LD[1], LD[2] + 1.3), .09, 'T_rib'); rod(s, (1.3, LD[1], LD[2] + 1.2), (LD[0], LD[1], LD[2] + 1.), .06, 'T_rib'); rod(s, (lu, lw, top_ + .2), hub, .13, 'T_tin')
finish(s, 'Legs'); s = Shape()   # small things at their feet
bx(s, (.16, 1.3, 1.9), (18.42, 80.2, Z_ + 1.05), 'dark', .02, -5); bx(s, (.1, 1.6, 2.2), (18.4, 80.2, Z_ + 1.1), 'T_rib', .02, -5); bx(s, (.24, 1.34, .3), (18.5, 80.2, Z_ + 2.1), 'hazard', .03, -5); s.cyl(.16, 1.5, P(18.9, 77.4, Z_ + 2.05), 'T_tin', rot=(0, 62, A0), seg=9); bx(s, (.4, .4, .5), (18.3, 77.4, Z_ + 2.2), 'T_tin', .03); rod(s, (19.3, 77.4, Z_), (19.3, 77.4, Z_ + 1.9), .06, 'T_rib')
m_ = atC(-132, 3.44, 0); bx(s, (.16, .9, 1.7), (m_[0], m_[1], Z_ + .95), 'dark', .02, 132); bx(s, (.1, 1.2, 2.), (m_[0], m_[1], Z_ + 1.), 'T_rib', .02, 132); bx(s, (.24, 1.0, .26), (m_[0], m_[1], Z_ + 1.95), 'hazard', .03, 132); finish(s, 'FineFeet')
solid(lu - .4, lu + .6, lw - .65, lw + .65, Z_ - 1, Z_ + 5, see=1); round_(tu, tw, .75, Z_ - 1, 9, see=1); round_(19.3, 77.4, .15, Z_, Z_ + 2, see=1, nav=0)
# What hoists people. It hangs from the leg, and goes up to the way across
data['movers'].append(dict(u=17.0, w=73.3, lo=Z_ + .12, hi=eA + .06, hx=1.0, hz=.95, period=13., phase=.1)); s = Shape(); [rod(s, (17.0 + o, 73.3 + .0, Z_), (17.0 + o, 73.3, eA + 4.2), .02, 'black') for o in (0,)]; bx(s, (1.9, .2, .22), (17.7, 73.3, eA + 4.2), 'T_rib', .02); finish(s, 'Hoist')
# The belt that carries luggage up into the small bin, since there's no corn
ba, bb = (19.6, 54.2, G(19.6, 54.2) + .05), (19.6, 61.35, tops['D'][2] - .32); s = Shape(); A_, B_ = Vector(ba), Vector(bb); n = int((B_ - A_).length / .3); til = math.degrees(math.atan2(B_.z - A_.z, B_.y - A_.y))
gang(s, (ba[0], ba[1], ba[2] - .04), (bb[0], bb[1], bb[2] - .04), 1.5, 'mustard', 0, .5, 'dark')
for o in (-.8, .8): rod(s, (ba[0] + o, ba[1], ba[2] + .12), (bb[0] + o, bb[1], bb[2] + .12), .06, 'mustard')
for f in (.42, .82): c = A_.lerp(B_, f); [rod(s, (c.x + o * .75, c.y, c.z), (c.x + o * .95, c.y - .3, G(c.x, c.y - .3)), .05, 'mustard') for o in (-1, 1)]
[s.cyl(.3, .16, P(ba[0] + o, 57.6, G(19.6, 57.6) + .28), 'pit', rot=(0, 90, A0), seg=14, bevel=.03) for o in (-1., 1.)]; finish(s, 'Belt'); span('belt', ba, bb, 1.5, belt=1.6); link('G', 'belt', 'foot'); link('belt', 'D', 'head')

# The barn, and the hoops with a skin over them --------------------------------------------------------------------------------------------------------------------
z = G(9, 90) - .02; s = Shape(); u0, u1, w0, w1 = 5.6, 12.6, 87.2, 94.2; wm = (w0 + w1) / 2; E_, T_ = z + 3.1, z + 5.9
for u in (u0, u1): slab(s, [(u, w0, z - .6), (u, w0, E_), (u, wm, T_), (u, w1, E_), (u, w1, z - .6)], 'T_boards', .12)
[bx(s, (u1 - u0, .12, 3.8), ((u0 + u1) / 2, w, z + 1.2), 'T_boards', 0) for w in (w0, w1)]; [slab(s, [(u0 - .3, w, E_ - .22), (u1 + .3, w, E_ - .22), (u1 + .3, wm, T_ + .1), (u0 - .3, wm, T_ + .1)], 'T_skin', .1, 'pale') for w in (w0 - .3, w1 + .3)]
bx(s, (.1, 3., 2.5), (u1 + .04, wm, z + 1.25), 'black', 0)
for o in (-1, 1): bx(s, (.1, 1.5, 2.5), (u1 + .12, wm + o * 2.28, z + 1.25), 'T_boards', .01); rod(s, (u1 + .2, wm + o * 1.55, z + .05), (u1 + .2, wm + o * 3., z + 2.45), .05, 'pale'); rod(s, (u1 + .2, wm + o * 3., z + .05), (u1 + .2, wm + o * 1.55, z + 2.45), .05, 'pale'); [bx(s, (.05, 1.5, .1), (u1 + .19, wm + o * 2.28, z + h), 'pale', .01) for h in (.06, 2.44)]
bx(s, (.1, .9, .9), (u1 + .06, wm, z + 4.1), 'pale', .02); bx(s, (.12, .72, .72), (u1 + .08, wm, z + 4.1), 'odd', .01); bx(s, (.14, .06, .74), (u1 + .1, wm, z + 4.1), 'pale', 0); bx(s, (.14, .74, .06), (u1 + .1, wm, z + 4.1), 'pale', 0); bx(s, (.06, 6.8, .08), (u1 + .07, wm, z + 3.12), 'pale', .01); finish(s, 'Barn'); solid(u0, u1, w0, w1, z - 1, E_, roof='barn')
deck('barn', 'tab', ax='w', tab=[[w0 - .3, E_ - .2], [wm, T_ + .12], [w1 + .3, E_ - .2]], lo=[[0, u0 - .3]], hi=[[0, u1 + .3]], base=E_ - .4); link('G', 'barn', 'leap')
z = G(19.4, 91) - .02; s = Shape(); hu, hr_, w0, w1 = 19.4, 2.55, 88.4, 94.6; seg = 14; b = bmesh.new(); g = [[b.verts.new(P(hu + hr_ * math.cos(math.pi * i / seg), w, z + (hr_ + .15) * math.sin(math.pi * i / seg))) for i in range(seg + 1)] for w in np.linspace(w0, w1, 7)]
[b.faces.new((p_[i], p_[i + 1], q[i + 1], q[i])) for p_, q in zip(g, g[1:]) for i in range(seg)]; s._take(b, 'T_skin', (0, 0, 0), None, 0, 1)
for w in np.linspace(w0, w1, 7): pts = [(hu + (hr_ + .02) * math.cos(math.pi * i / seg), w, z + (hr_ + .17) * math.sin(math.pi * i / seg)) for i in range(seg + 1)]; [rod(s, a, b_, .045 if w in (w0, w1) else .03, 'metal') for a, b_ in zip(pts, pts[1:])]
suitcase(s, 1.1, .7, .5, P(17.9, 92.6, z + .25), A0 + 20, 'coral'); suitcase(s, .9, .6, .42, P(17.95, 92.5, z + .7), A0 + 50, 'navy'); suitcase(s, 1.2, .8, .5, P(20.8, 93.4, z + .25), A0 - 12, 'mustard'); finish(s, 'Hoops'); data['hoops'] = dict(u=hu, r=hr_, y=round(z, 3), w0=w0, w1=w1)
solid(hu - hr_ - .1, hu - hr_ + .35, w0, w1, z - 1, z + 1.6, nav=1, see=1, thin=1); solid(hu + hr_ - .35, hu + hr_ + .1, w0, w1, z - 1, z + 1.6, nav=1, see=1, thin=1); solid(17.3, 18.6, 92., 93.2, z, z + .9, see=1); solid(20.1, 21.5, 92.9, 93.9, z, z + .5, see=1, nav=0)
deck('hoops', 'tab', ax='u', tab=[[round(hu - hr_ * math.cos(math.pi * i / 10), 3), round(z + (hr_ + .17) * math.sin(math.pi * i / 10), 3)] for i in range(2, 9)], lo=[[0, w0]], hi=[[0, w1]], base=z + 1.4); link('G', 'hoops', 'leap')

# The halt ----------------------------------------------------------------------------------------------------------------------------------------------------
z = HALT; s = Shape(); [bx(s, (.13, .13, 2.5), (4.2, w, z + 1.2), 'beam', .02) for w in (65.6, 71.4)]; bx(s, (.16, 5.9, .95), (4.2, 68.5, z + 2.15), 'cream', .03); bx(s, (.2, 5.7, .75), (4.2, 68.5, z + 2.15), 'sign', .03)
for t_, o in ((-90, -.12), (90, .12)): words(s, 'WEDNESDAY', .62, (4.2 + o, 68.5, z + 2.13), 'lamp', t_, .02)
for w in (74.6, 77.8): bx(s, (.12, .12, 2.3), (4.3, w, z + 1.15), 'beam', .02); bx(s, (.12, .12, 2.6), (2.9, w, z + 1.3), 'beam', .02)   # somewhere to wait
bx(s, (.08, 3.2, 1.5), (4.36, 76.2, z + .95), 'plank', .02); slab(s, [(2.5, 74.2, z + 2.72), (4.7, 74.2, z + 2.3), (4.7, 78.2, z + 2.3), (2.5, 78.2, z + 2.72)], 'T_shingle', .1, 'pale'); bx(s, (.5, 2.6, .09), (3.95, 76.2, z + .5), 'plank2', .02); [bx(s, (.4, .1, .48), (3.95, w, z + .24), 'beam', .02) for w in (75.2, 77.2)]; suitcase(s, .8, .4, .5, P(3.7, 74.6, z + .25), A0 + 80, 'plum'); solid(3.7, 4.5, 74.5, 77.9, z - .5, z + 1.6, see=1)
bx(s, (.05, .9, 1.2), (4.28, 73.4, z + 1.4), 'cream', .02); bx(s, (.06, .8, 1.1), (4.25, 73.4, z + 1.4), 'navy', .01); [bx(s, (.07, .5 + .1 * (k % 3), .07), (4.23, 73.35, z + 1.75 - k * .16), 'pale', 0) for k in range(5)]; [bx(s, (.08, .08, 1.9), (4.3, 73.4 + o, z + .9), 'beam', .01) for o in (-.42, .42)]
FL_ = (1.75, 63.4); bx(s, (.12, .12, 2.7), (FL_[0], FL_[1], z + 1.35), 'pale', .02); [bx(s, (.13, .13, .3), (FL_[0], FL_[1], z + .5 + k * .8), 'coral', .02) for k in range(3)]; bx(s, (.4, .4, .14), (FL_[0], FL_[1], z + .07), 'metal', .03); bx(s, (.26, .5, .3), (FL_[0], FL_[1] + .0, z + 1.1), 'sign', .03); finish(s, 'Halt')
s = Shape(); bx(s, (.05, 1.0, .3), (FL_[0] - .1, FL_[1] - .52, z + 2.5), 'coral', .02); bx(s, (.06, .14, .31), (FL_[0] - .1, FL_[1] - .8, z + 2.5), 'cream', .01); s.ball(.07, P(FL_[0] - .1, FL_[1], z + 2.5), 'brass', seg=8); finish(s, 'FlagArm', None, None, P(FL_[0] - .1, FL_[1], z + 2.5))
s = Shape(); bx(s, (.05, .06, .7), (FL_[0] + .16, FL_[1], z + 1.35), 'steel', .01); s.ball(.08, P(FL_[0] + .16, FL_[1], z + 1.72), 'red', seg=10); finish(s, 'FlagLever', None, None, P(FL_[0] + .16, FL_[1], z + 1.0)); data['flag'] = [FL_[0], FL_[1]]; round_(FL_[0], FL_[1], .16, z, z + 2.2, see=1)

# Along the street ----------------------------------------------------------------------------------------------------------------------------------------------------
import power; s = Shape(); [rod(s, (u, w, -11.), (u, w, z_ + .1), .15, 'beam') or bx(s, (2.2, .14, .14), (u, w, z_ - .22), 'beam', .02) or bx(s, (1.6, .12, .12), (u, w, z_ - .95), 'beam', .02) or [bx(s, (.07, .07, .2), (u + o, w, z_ - .08), 'booth', .01) for o in (-1., 1.)] for u, w, z_ in ((5.4, 35.4, 4.), (24.9, 118., -.6))]; wires = []; PW = [(24.9, 47.8), (24.9, 68.6), (24.9, 89.6)]; hang = lambda a, b, sag, n=9: [tuple(Vector(a).lerp(Vector(b), i / n) - Vector((0, 0, sag * math.sin(math.pi * i / n)))) for i in range(n + 1)]
for i, (u, w) in enumerate(PW):
    z = G(u, w); s.cyl(.14, 8.2, P(u, w, z + 4.), 'beam', r2=.1, seg=8, bevel=0); bx(s, (2.2, .12, .14), (u, w, z + 7.6), 'beam', .02); bx(s, (1.6, .12, .12), (u, w, z + 6.9), 'beam', .02); [bx(s, (.07, .07, .2), (u + o, w, z + 7.75), 'booth', .01) for o in (-1., -.4, .4, 1.)]; round_(u, w, .16, z, z + 8, see=1)
    if i == 1: s.cyl(.26, .7, P(u - .05, w + .36, z + 6.1), 'grey', seg=12, bevel=.04); rod(s, (u, w, z + 6.3), (u + 1.7, w, z + 6.7), .04, 'metal'); bx(s, (.55, .24, .14), (u + 1.8, w, z + 6.66), 'metal', .03); s.ball(.13, P(u + 1.85, w, z + 6.56), 'lamp', (1.3, .8, .5), yaw(), 8); data['lamps'].append([u + 1.85, w, z + 6.2, 8., 2.4])
for o, h in ((-1., 7.86), (1., 7.86), (0., 6.95)):
    for a, b in [((24.9 + o, 47.8), (24.9 + o, 68.6)), ((24.9 + o, 68.6), (24.9 + o, 89.6)), ((24.9 + o, 89.6), (24.9 + o, 118.)), ((24.9 + o, 47.8), (5.4 + o, 35.4)), ((5.4 + o, 35.4), power.end({-1.: 3, 0.: 4, 1.: 5}[o])[:2])]: hi = lambda q: 4.42 if q[1] < 30 else 4. + (h - 7.86) if q[1] < 40 else -.6 + (h - 7.86) if q[1] > 100 else G(24.9, 60) + h; pts = hang((*a, hi(a)), (*b, hi(b)), .5 if a[1] > 60 or b[1] > 60 else 1.); [rod(s, p_, q, .02, 'black') for p_, q in zip(pts, pts[1:])]
for a, b in (((24.9, 68.6, 1.6), (43., 66.4, -1.6)), ((24.9, 68.6, 1.5), (43.8, 78.6, 1.2))): pts = hang(a, b, .5); [rod(s, p_, q, .018, 'black') for p_, q in zip(pts, pts[1:])]
finish(s, 'Poles'); s = Shape()
for u, w, c, words_ in ((33.95, 69.2 + 1.2, 'coral', None), (33.95, 82.9, 'pale', '406')):   # letter boxes
    z = G(u, w); bx(s, (.09, .09, 1.05), (u, w, z + .5), 'beam', .01); bx(s, (.46, .24, .2), (u, w, z + 1.12), c, .03); s.cyl(.12, .46, P(u, w, z + 1.22), c, rot=(0, 90, A0), seg=12, bevel=.01); bx(s, (.03, .03, .2), (u + .05, w - .15, z + 1.32), 'red', 0)
    if words_: words(s, words_, .13, (u - .24, w, z + 1.18), 'dark')
post(s, 35., 60.8, 1.75); post(s, 34.9, 47.2, 1.75); data['lamps'] += [[40.1, 56.5, PORCH + 2.0, 4.5, 2.], [3.9, 60.5, HALT + 2.8, 6., 2.4]]; s.cyl(.06, 2.9, P(4.2, 60.5, HALT + 1.45), 'metal', seg=8, bevel=0); s.ball(.17, P(4.2, 60.5, HALT + 2.95), 'lamp', seg=10); s.cyl(.3, .12, P(4.2, 60.5, HALT + 3.1), 'metal', r2=.1, seg=10)
z = G(34.3, 90.2); bx(s, (.07, .07, 2.3), (34.3, 90.2, z + 1.1), 'metal', .01); bx(s, (.62, .05, .62), (34.3, 90.16, z + 2.1), 'gold', .02, 0, (0, 45, A0)); [s.text(t_, .16, P(34.3, 90.12, z + 2.18 - k * .2), 'black', (90, 0, A0 + 180), .01, FONT) for k, t_ in enumerate(('NO', 'OUTLET'))]
for k in range(3):   # the street stops here
    w = 94.3; bx(s, (1.9, .08, .24), (27.6 + k * 2.05, w, ROAD + .95), 'pale', .02); [bx(s, (.2, .1, .26), (26.95 + k * 2.05 + j * .42, w, ROAD + .95), 'coral', 0, 0, (0, 28, A0)) for j in range(4)]; [bx(s, (.08, .1, 1.1), (26.9 + k * 2.05 + o, w + .05, ROAD + .55), 'beam', .01) for o in (0, 1.4)]
solid(26.4, 33.2, 94.15, 94.45, ROAD, ROAD + 1.1, see=1)
# Somebody's car, nobody's in particular
z = G(37.1, 65.2) + .03; at = lambda x, y, h: (37.1 + y, 65.2 + x, z + h); prof = [(-2.15, .32), (-2.12, .72), (-1.5, .86), (1.0, .88), (1.95, .76), (2.16, .56), (2.16, .3)]; C_ = 'navy'
def along(s, pts, half, mat, at_=0., bevel=.05):
    """An outline seen from the side, w along and up, made as wide as a car."""
    b = bmesh.new(); f = b.faces.new([b.verts.new(P(37.1 - half, 65.2 + x, z + h)) for x, h in pts]); r = bmesh.ops.extrude_face_region(b, geom=[f]); [setattr(v, 'co', v.co + (R0.to_3x3() @ Vector((2 * half, 0, 0)))) for v in r['geom'] if isinstance(v, bmesh.types.BMVert)]; s._take(b, mat, (0, 0, 0), None, bevel, 2, 25)
along(s, prof, .86, C_, 0, .07); along(s, [(-1.55, .84), (-1.0, 1.27), (.15, 1.3), (1.05, .86)], .7, C_, 0, .05); along(s, [(-1.4, .9), (-.94, 1.21), (.1, 1.235), (.86, .9)], .725, 'dark', 0, .01); bx(s, (1.2, .06, .3), at(.62, 0, 1.08), 'booth', .01, 0, (math.degrees(math.atan2(.9, .44)) - 90, 0, A0)) if 0 else None
for x in (-1.32, 1.36):
    for o in (-.8, .8): s.cyl(.33, .2, P(*at(x, o, .33)), 'black', rot=(0, 90, A0), seg=16, bevel=.03); s.cyl(.19, .22, P(*at(x, o, .33)), 'steel', rot=(0, 90, A0), seg=10, bevel=.01)
for o in (-.62, .62): bx(s, (.34, .08, .14), at(2.12, o, .62), 'lamp', .02); bx(s, (.3, .07, .14), at(-2.12, o, .7), 'red', .02)
bx(s, (.8, .06, .2), at(2.17, 0, .5), 'black', .02); bx(s, (.34, .04, .12), at(2.19, 0, .36), 'pale', .01); bx(s, (.02, 1.8, .03), at(0, -.87, .62), 'steel', 0); [bx(s, (.14, .1, .1), at(.72, o, .98), C_, .02) for o in (-.86, .86)]; solid(36.2, 38., 63., 67.4, z - .1, z + 1.25, see=1)
# The net over the drive, that somebody still throws at
z = G(36.9, 58.8); hp = (36.9, 58.8); s.cyl(.06, 3.1, P(hp[0] + .55, hp[1], z + 1.5), 'black', seg=8, bevel=0); bx(s, (.9, .7, .2), (hp[0] + .6, hp[1], z + .1), 'dark', .06); rod(s, (hp[0] + .55, hp[1], z + 2.6), (hp[0] + .1, hp[1], z + 2.95), .04, 'black'); bx(s, (.05, 1.3, .85), (hp[0] + .06, hp[1], z + 3.05), 'pale', .02); bx(s, (.06, .45, .35), (hp[0] + .03, hp[1], z + 2.95), 'coral', .01); bx(s, (.07, .37, .27), (hp[0] + .02, hp[1], z + 2.95), 'pale', .01); s.ring(.25, .025, P(hp[0] - .27, hp[1], z + 2.7), 'coral', yaw(), 14, 5); round_(hp[0] + .55, hp[1], .18, z, z + 3, see=1); data['net'] = [hp[0] - .27, hp[1], round(z + 2.7, 3)]
finish(s, 'FineStreet')
for k in range(6): a = k * math.tau / 6; c, q = math.cos(a), math.sin(a); swing('net%d' % k, 'Cord', [(hp[0] - .27 + c * .24 * f, hp[1] + q * .24 * f, z + 2.7 - i * .15) for i, f in enumerate((1., .78, .62, .6))], 'pale', .014, .012)
swing('porch', 'Lamp', [(40.0, 56.5, PORCH + 2.62), (40.0, 56.5, PORCH + 2.36)], 'black', .015, .015, lambda h, b: (h.cyl(.1, .24, P(b[0], b[1], b[2] - .12), 'lamp', r2=.13, seg=8, bevel=0), h.cyl(.16, .08, P(b[0], b[1], b[2] + .04), 'dark', r2=.04, seg=8, bevel=0)))
for k, w in enumerate((48.6, 50.4, 52.3, 54.2, 58.6, 60.6, 62.7, 64.8, 66.6)): e = (38.1, E1 - .12) if w < 56 else (38.8, E2 - .12); swing('ice%d' % k, 'Cord', [(e[0], w, e[1]), (e[0], w, e[1] - .24), (e[0], w, e[1] - .46)], 'lamp', .024, .02)

# A sack of springs with a skin on it, for children -------------------------------------------------------------------------------------------------------------------------
tr = (43.6, 70.); z = G(*tr); s = Shape(); O = P(*tr, z); s.cyl(1.12, .05, (O[0], O[1], O[2] + .66), 'dark', seg=22, bevel=0); s.ring(1.24, .13, (O[0], O[1], O[2] + .66), 'teal', seg=22, around=6); [s._take(_rod(Vector(O) + Vector((1.2 * math.cos(a), 1.2 * math.sin(a), 0)), Vector(O) + Vector((1.2 * math.cos(a), 1.2 * math.sin(a), .62)), .035), 'metal', (0, 0, 0), None, 0, 1) for a in (i * math.tau / 6 for i in range(6))]; finish(s, 'Tramp', None, None, O); data['pads'].append(dict(u=tr[0], w=tr[1], y=round(z, 3), r=1.2, top=.72, up=16.5))

# What grows -----------------------------------------------------------------------------------------------------------------------------------------------------------------
s = Shape(); EVER = [(36.6, 46., 12.5, 2.6), (41.4, 46.1, 15, 3.0), (46.6, 46.8, 12, 2.5), (36.9, 87.7, 10.5, 2.1), (39.8, 88.4, 14, 2.7), (43.8, 88.2, 15, 2.9), (37.6, 92.2, 12, 2.3), (47., 90.4, 13, 2.7), (42.4, 92.6, 14, 2.5), (51., 50.4, 14, 2.7), (52., 56.4, 12, 2.3), (51.2, 63.2, 15, 2.8), (52., 69.8, 13, 2.5), (51., 76.4, 14, 2.7), (52., 83.2, 15, 2.8), (16.5, 47.2, 10, 2.2), (3., 47., 9, 2.), (52.4, 92., 12, 2.4), (2.4, 93., 8, 1.8)]
[hemlock(s, *q) for q in EVER]; [spruce(s, *q) for q in ((37.5, 69.1, 3., 1.05), (39.7, 70.3, 3.3, 1.1), (36.3, 71.2, 2.6, .85), (38.75, 63.5, 2.7, .8))]; finish(s, 'Evergreens'); s = Shape()
for (u, w, high, r), n in ((EVER[0], 60), (EVER[1], 50), ((38.75, 63.5, 2.7, .8), 26)):   # lights in them
    for i in range(n): f = rnd.random() ** 1.2; a = rnd.uniform(0, 6.3); q = r * (1 - f) ** .8 * .95; s.ball(.05, P(u + math.cos(a) * q, w + math.sin(a) * q, G(u, w) + high * (.14 + .8 * f)), rnd.choice(('lamp', 'booth', 'odd', 'eyebad', 'booth')), seg=5)
finish(s, 'FineLights'); s = Shape()
for i, (u, w, high, l) in enumerate(((48.9, 53.4, 11, 0), (49.4, 60.2, 12, 40), (48.6, 73., 13, 190), (49.2, 80.4, 12, 60), (6.6, 49.4, 9.5, 30), (22.6, 47., 8.5, 0), (48.4, 87., 11, 50))): bare(s, u, w, high, l, 40 + i)
finish(s, 'Bare'); s = Shape()
[bush(s, *q) for q in ((37.4, 72.1, .75, 'T_ivy'), (36.5, 71.9, .55, 'T_ivy'), (37.9, 84.6, .7, 'T_ivy'), (37.3, 86., .85, 'T_ivy'), (38.6, 49.6, .4, 'T_ivy'), (38.5, 51.6, .36, 'habit'), (38.55, 53.6, .4, 'T_ivy'), (39.0, 61.5, .34, 'habit'), (39., 62.3, .36, 'habit'), (39.05, 66.3, .42, 'leaf'), (34.8, 62.6, .3, 'habit'), (34.8, 63.5, .34, 'habit'), (34.75, 64.6, .3, 'habit'), (34.8, 68.9, .32, 'habit'))]
for u, w, h, r in ((34.8, 66.2, .75, .32), (34.9, 61.6, .6, .28), (34.7, 83.9, 1.1, .8), (35.9, 84.4, 1.35, .9), (37., 85.3, 1.2, .8), (35., 85.8, 1.2, .9), (36.2, 86.6, 1.4, 1.), (34.9, 87.8, 1.3, .9), (36., 88.6, 1.3, .9), (34.8, 89.6, 1.1, .8), (36.2, 90.4, 1.3, .9), (38., 90., 1.1, .8), (35.2, 91.6, 1.2, .9), (36.4, 82.9, .9, .6), (37.6, 83.2, .7, .5), (8.2, 52.6, .7, .6), (13.8, 48.2, .8, .7), (21.6, 49.6, .7, .6), (23.8, 58.6, .55, .5), (24.2, 65.6, .6, .5), (23.6, 82.4, .6, .5), (24., 91.8, .7, .6), (5.6, 77.6, .5, .4), (22.6, 93.6, .8, .7), (14.6, 93.4, .8, .7)): clump(s, u, w, h, r)
s.ball(.34, P(34.4, 82.2, G(34.4, 82.2) + .1), 'marble', (1.1, 1.3, .8), yaw(20), 8)
litter(s, 120, lambda: (33.0 - abs(rnd.gauss(0, .25)), rnd.uniform(45.5, 94.))); litter(s, 70, lambda: (26.2 + abs(rnd.gauss(0, .25)), rnd.uniform(45.5, 94.))); litter(s, 110, lambda: (rnd.uniform(33.6, 38), 72 - abs(rnd.gauss(0, 1.)))); litter(s, 46, lambda: (rnd.gauss(37.4, .5), rnd.uniform(73, 80))); litter(s, 34, lambda: (rnd.uniform(26.6, 32.8), rnd.uniform(46, 93))); litter(s, 60, lambda: (33. - abs(rnd.gauss(0, .3)), rnd.gauss(52.3, .5))); litter(s, 60, lambda: (rnd.uniform(34, 38), rnd.uniform(82, 93)))
finish(s, 'FineGrowth'); s = Shape()   # the tree that weeps, beside the car
z = G(35.2, 69.0); pts = [(35.2, 69.0, z), (35.25, 69.03, z + .8), (35.18, 68.98, z + 1.5)]; [rod(s, a, b, r, 'habit') for a, b, r in zip(pts, pts[1:], (.07, .055))]; round_(35.2, 69., .15, z, z + 1.8, see=1); K = Vector(pts[-1])
for j in range(16):
    a = j * 2.4; way = Vector((math.cos(a), math.sin(a), 0)); l = rnd.uniform(.5, .95); q = [K + way * l * f + Vector((0, 0, .5 * math.sin(f * 2.4) - .55 * f * f)) for f in (0, .3, .6, .85, 1.)]; q += [q[-1] + way * .08 - Vector((0, 0, .26)), q[-1] + way * .12 - Vector((0, 0, .55))]
    if j % 2 == 0: [rod(s, a_, b_, .014, 'habit') for a_, b_ in zip(q[:4], q[1:4])]; swing('weep%d' % j, 'Cord', [tuple(v) for v in q[3:]], 'habit', .013, .01)
    else: [rod(s, a_, b_, .013, 'habit') for a_, b_ in zip(q, q[1:])]
finish(s, 'FineWeeping')

# The street goes on as a trestle, back to the yard ------------------------------------------------------------------------------------------------------------------------------------
ta, tb = (9.9, 16.4, .02), (29.6, 45.6, ROAD + .02); s = Shape(); gang(s, (ta[0], ta[1], ta[2]), tb, 4., 'beam', .9, .62, 'plank'); A_, B_ = Vector(ta), Vector(tb); D_ = (B_ - A_); f_ = Vector((D_.x, D_.y, 0)).normalized(); q_ = Vector((-f_.y, f_.x, 0)); n = 8
for i in range(1, n):
    c = A_.lerp(B_, i / n + .02)
    for o in (-1, 1): rod(s, c + q_ * o * 1.6 - Vector((0, 0, .2)), c + q_ * o * 2.6 - Vector((0, 0, 13)), .17, 'beam')
    [rod(s, c + q_ * 2. - Vector((0, 0, h)), c - q_ * 2. - Vector((0, 0, h)), .1, 'beam') for h in (.45, 4.6)]; rod(s, c + q_ * 1.7 - Vector((0, 0, .6)), c - q_ * 2. - Vector((0, 0, 4.6)), .06, 'beam'); rod(s, c - q_ * 1.7 - Vector((0, 0, .6)), c + q_ * 2. - Vector((0, 0, 4.6)), .06, 'beam')
g = A_ + D_ * .035 + q_ * 2.35; bx(s, (.1, .1, 2.6), (g.x, g.y, g.z + 1.2), 'beam', .02); an = math.degrees(math.atan2(-f_.y, f_.x)); s.box((.12, 2.5, .5), P(g.x, g.y, g.z + 2.3), 'sign', .03, (0, 0, A0 + an)); [s.text('WEDNESDAY', .28, tuple(V(g.x, g.y, g.z + 2.29) + (R0.to_3x3() @ Vector((-math.cos(math.radians(an)), -math.sin(math.radians(an)), 0))) * o), 'lamp', (90, 0, A0 + an + t_), .015, FONT) for o, t_ in ((.075, -90), (-.075, 90))]
finish(s, 'Trestle'); data['boards'] = dict(a=list(ta), b=[tb[0], tb[1], ROAD + .02], wide=4.)
# Where luggage comes out, where whoever begins here stands, and the trunk at the end of the street
data['mouths'] = [dict(at=[38.2, 75.9], out=[-1, 0], what='garage'), dict(at=[33.1, 53.], out=[-1, 0], what='drain'), dict(at=[18.6, 80.2], out=[1, 0], what='bin'), dict(at=[19.4, 89.], out=[0, -1], what='hoops'), dict(at=[round(m_[0], 3), round(m_[1], 3)], out=[round(math.cos(math.radians(-132)), 4), round(math.sin(math.radians(-132)), 4)], what='bin')]; data['start'] = [29.6, 69.5]
data['trunks'] = [dict(name='outlet', trunk='TrunkT', zone='G', at=[29.6, 92.3, ROAD], out=[0, -1]), dict(name='crow', trunk='TrunkT', zone='Ct', at=[cu, cw + 1.05, round(cz, 3)], out=[0, -1])]; data['knock'] = dict(red=[40.2, 56.5], green=[39.2, 79.3]); data['bins'] = {k: [round(q, 3) for q in v] for k, v in tops.items()}
json.dump(data, open(os.path.join(ROOT, 'town.json'), 'w')); export('models/town.glb'); print('TOWN', len(data['solids']), 'solids', len(data['decks']), 'decks', len(data['h']), 'heights')
