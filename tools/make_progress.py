"""blender -b --factory-startup --python tools/make_progress.py   PILGRIM'S PROGRESS, the third slope of the ski ball at Deacon Possum's, which goes the long way: a wicket gate, loops, a funnel, a hen that
swallows the ball, a row of psalters that fall over, a boot, a great wheel, the 11:40 in small, chimes, an anvil and a cannon. The places are called what Bunyan called them in 1678.
Writes models/progress.glb and progress.json: every rail as a line of points, which is both what is built here and what the ball runs on in progress.gd, and where everything is that moves.
x goes into the machine from whoever plays, y to their right, z up from the floor. Run make_deacon.py first."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from place import *; from paint import _rod; begin(1678, 'models/progress')
DEN = json.load(open(os.path.join(ROOT, 'deacon.json'))); FZ = DEN['floor']; F0, LW = -79.4, 75.94; BR = .075; G_ = 7.06
W = lambda x, y, z: (F0 - x, LW - y, FZ + z); WV = lambda x, y, z: V(*W(x, y, z)); PV = lambda q: P(*W(*q))
O = dict(front=F0, w=LW, floor=FZ, ball=BR, g=G_, rails={}, things={}, signs=[])
def bxl(s, size, at, mat, bevel=.02, t=0, tilt=None, top=(1, 1)): bx(s, size, W(*at), mat, bevel, t, tilt, top)
def rl(s, a, b, r, mat): rod(s, W(*a), W(*b), r, mat)
def say(s, text, size, at, mat, turn_=180, depth=.012): words(s, text, size, W(*at), mat, turn_, depth)   # 180 is read from the right-hand side, 90 from in front
def done(s, name, piv): finish(s, name, None, None, PV(piv))
# The rails. Points are where the middle of the ball goes ------------------------------------------------------------------------------------------------
def curve(pts, step=.04):
    """Through all of the points, evenly spaced."""
    p = [np.array(q, float) for q in pts]; p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]; out = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        for i in range(24): t = i / 24; out.append(.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (-a + 3 * b - 3 * c + d) * t ** 3))
    out.append(p[-2]); return even(np.array(out), step)
def even(q, step=.04): l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; n = max(2, int(round(l[-1] / step))); return np.stack([np.interp(np.linspace(0, l[-1], n + 1), l, q[:, i]) for i in range(3)], 1)
def loop(cx, z0, r, y0, y1, n=72): a = np.linspace(0, math.tau, n + 1); f = a / math.tau; f = f * f * (3 - 2 * f); return np.stack([cx + r * np.sin(a), y0 + (y1 - y0) * f, z0 + r * (1 - np.cos(a))], 1)
def rail(name, way_, **k): O["rails"][name] = dict(p=[[round(float(v), 4) for v in q] for q in way_], **k); return np.array(way_)
R1, R2 = .42, .33
def spans(p, all_):
    """From where to where along a rail each loop goes, how wide it is and how high it begins."""
    l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; out = []; at = 0
    for cx, z, r in all_: m = np.nonzero((np.abs(np.hypot(p[:, 0] - cx, p[:, 2] - z - r) - r) < .01) & (p[:, 2] > z + r * 1.6) & (l > at))[0]; top = m[0]; k = m[np.argmax(p[m, 2] * (l[m] < l[top] + r * 2))]; at = float(l[k] + math.pi * r); out.append([round(float(l[k] - math.pi * r), 3), round(at, 3), round(r, 4), z])
    return out
broad = even(np.concatenate([curve([(2.3, .1, .92), (2.6, .03, .93), (2.95, 0, .93), (3.2, 0, .93)])[:-1], loop(3.2, .93, R1, 0, -.26)[:-1], curve([(3.2, -.26, .93), (3.55, -.28, .98), (3.85, -.36, 1.22), (4.15, -.58, 1.6), (4.36, -.7, 1.79), (4.5, -.745, 1.86)])]))
strait = even(np.concatenate([curve([(2.3, -.28, .92), (2.7, -.46, .9), (3.1, -.6, .88), (3.45, -.62, .87)])[:-1], loop(3.45, .87, R2, -.62, -.84)[:-1], loop(3.45, .87, R2 * .82, -.84, -1.04)[:-1], curve([(3.45, -1.04, .87), (4.1, -1.02, .85), (4.75, -1.15, .83), (5.12, -1.5, .82), (5.24, -1.85, .84), (5.26, -2.02, .95)])]))
FC, FR = np.array([4.5, -1.365]), .62; a_ = np.linspace(0, 1, 260); an = np.radians(90 - 360 * 4.5 * a_); rr = .05 + (FR - .05) * (1 - a_) ** .72; fz = lambda r: 1.33 + .53 * (np.maximum(r, .05) / FR) ** 1.25
funnel = even(np.stack([FC[0] + rr * np.cos(an), FC[1] + rr * np.sin(an), fz(rr)], 1))
gut = curve([(4.5, -1.365, 1.3), (4.5, -1.375, 1.02), (4.3, -1.6, .93), (3.9, -1.84, .87), (3.5, -1.94, .83), (3.26, -1.95, .81)])
egg = curve([(2.48, -1.95, .86), (2.3, -1.95, .77), (2.12, -1.93, .745), (1.9, -1.76, .735), (1.5, -1.47, .725), (1., -1.32, .715), (.72, -1.3, .71)])
kick = curve([(.72, -1.3, .71), (1.1, -1.28, .73), (1.42, -1.2, .9), (1.68, -1.1, 1.3), (1.82, -1.05, 1.62), (1.9, -1.05, 1.86)])
WC, WR = (1.9, -1.05, 3.02), 1.16
train = curve([(1.7, -1.3, 4.2), (1.2, -1.32, 4.2), (.82, -1.45, 4.2), (.66, -1.75, 4.2), (.82, -2.05, 4.2), (1.2, -2.2, 4.2), (2., -2.24, 4.2), (3.4, -2.24, 4.2), (4.75, -2.24, 4.2)])
tube = curve([(5.26, -2.02, .95), (5.27, -2.06, 1.3), (5.27, -2.08, 2.4), (5.27, -2.1, 3.5), (5.25, -2.14, 3.92), (5.1, -2.2, 4.05), (4.98, -2.24, 3.98)])
drop = curve([(4.75, -2.24, 4.2), (4.92, -2.24, 4.12), (5.0, -2.24, 3.94)])
legs = [(5.0, 3.94), (4.8, 3.86), (3.1, 3.52), (2.98, 3.44), (2.98, 3.3), (3.1, 3.24), (4.9, 2.92), (5.04, 2.84), (5.04, 2.7), (4.9, 2.64), (3.1, 2.34), (2.8, 2.29)]
chimes = curve([(x, -2.24, z) for x, z in legs]); lead_out = curve([(2.8, -2.24, 2.29), (2.1, -2.24, 2.2), (1.2, -2.22, 2.12), (.72, -2.1, 2.07), (.5, -1.94, 2.03), (.42, -1.8, 1.99)])
rail('broad', broad, sign='HILL DIFFICULTY', pts=20, loops=spans(broad, ((3.2, .93, R1),))); rail('strait', strait, sign='THE STRAIT GATE', pts=60, loops=spans(strait, ((3.45, .87, R2), (3.45, .87, R2 * .82)))); rail('funnel', funnel, long=3.5, bend=1.75, sign='VANITY FAIR', pts=10); rail('gut', gut); rail('egg', egg, sign='THE INTERPRETER', pts=10); rail('kick', kick, sign='VALLEY OF HUMILIATION', pts=10)
rail('train', train, long=4.4, bend=1., sign='THE 11:40', pts=20); rail('tube', tube, long=1.5, bend=1.4, sign='TAKEN UP', pts=20); rail('drop', drop); rail('chimes', chimes, sign='DELECTABLE MOUNTAINS', pts=20); rail('lead', lead_out)
# A bar of the band's song, by where the ball is when each note is due. The same sums as in the game: it falls along the rail and loses a little ----------------------------------------------------------------
def runs(p, v, dt=1 / 240, drag=.22, least=.55, most=2.3):
    l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; s, out = 0., [(0., 0.)]; t = 0.
    while s < l[-1] - .001: i = min(int(np.searchsorted(l, s, 'right')) - 1, len(p) - 2); sl = (p[i + 1, 2] - p[i, 2]) / max(1e-6, l[i + 1] - l[i]); v = min(most, max(least, v + (-G_ * sl - drag * v) * dt)); s += v * dt; t += dt; out.append((t, s))
    return np.array(out), l
way, along = runs(chimes, .8); O['chime_rule'] = dict(v=.8, drag=.22, least=.55, most=2.3); beats = [1, .5, 1, .5, 1, .5, .5, .5, .5, 2, 1, .5, 1, .5, 1]; notes = [67, 71, 74, 76, 74, 71, 72, 71, 69, 67, 69, 72, 76, 78, 76]; on_ = np.r_[0, np.cumsum(beats)][:15]; T0, T1 = .22, way[-1, 0] - .25; when = T0 + on_ / on_[-1] * (T1 - T0); O['notes'] = []
print('CHIMES %.1f s' % way[-1, 0])

# Building it ------------------------------------------------------------------------------------------------
def frames(p, ups=None):
    t = np.gradient(p, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]; u = np.tile([0, 0, 1.], (len(p), 1)) if ups is None else ups; n = u - t * (u * t).sum(1)[:, None]; ln = np.linalg.norm(n, axis=1)[:, None]; n = n / np.maximum(ln, 1e-6); return t, n, np.cross(t, n)
def ribbon(s, p, mat, lip, wide=.115, i0=0, i1=None, ups=None, thick=.028, off=BR):
    """What the ball lies in: a floor and two lips."""
    t, n, b = frames(p, ups); i1 = len(p) if i1 is None else i1
    for prof, m in (([(-wide, -off - thick), (wide, -off - thick), (wide, -off), (-wide, -off)], mat), ([(-wide - .03, -off - thick - .01), (-wide, -off - thick - .01), (-wide, -off + .05), (-wide - .03, -off + .05)], lip), ([(wide, -off - thick - .01), (wide + .03, -off - thick - .01), (wide + .03, -off + .05), (wide, -off + .05)], lip)):
        bm = bmesh.new(); rows = [[bm.verts.new(WV(*(p[k] + b[k] * x + n[k] * z))) for x, z in prof] for k in range(i0, i1)]; [bm.faces.new((a[i], a[(i + 1) % 4], c[(i + 1) % 4], c[i])) for a, c in zip(rows, rows[1:]) for i in range(4)]; bm.faces.new(rows[0][::-1]); bm.faces.new(rows[-1]); s._take(bm, m, (0, 0, 0), None, 0, 1)
def props(s, p, every, base, i0=0, i1=None, mat='dark', r=.026):
    for k in range(i0 + int(every / 2), i1 or len(p), every): x, y, z = p[k]; z > base + .16 and rl(s, (x, y, base), (x, y, z - BR - .02), r, mat)
def toward(p, c): v = c - p; return v / np.maximum(np.linalg.norm(v, axis=1)[:, None], 1e-6)
def ups_of(p, spans):
    """Up, but in a loop towards the middle of it."""
    u = np.tile([0, 0, 1.], (len(p), 1))
    for (x, z, r, y0, y1) in spans:
        m = (np.abs(np.hypot(p[:, 0] - x, p[:, 2] - z - r) - r) < .012) & (p[:, 1] <= y0 + .01) & (p[:, 1] >= y1 - .01); c = np.stack([np.full(len(p), x), p[:, 1], np.full(len(p), z + r)], 1); u[m] = toward(p, c)[m]
    return u
s = Shape(); BT = .62; bxl(s, (5.5, 1.92, BT), (2.75, -1.49, BT / 2), 'navy', .05); bxl(s, (5.54, 1.96, .07), (2.75, -1.49, BT - .02), 'gold', .02); bxl(s, (3.2, 1.06, .5), (3.9, 0, .25), 'navy', .04); bxl(s, (2.3, 1.02, .66), (1.15, 0, .33), 'navy', .03)
bxl(s, (.12, 1.02, .5), (-.05, 0, .46), 'coral', .03); bxl(s, (.3, .9, .16), (.02, 0, .74), 'dark', .02); s.box((2.34, .94, .1), PV((1.15, 0, .73)), 'marble', 0, (0, math.degrees(math.atan2(.12, 2.3)), A0)); s.box((2.3, .4, .02), PV((1.15, .1, .787)), 'glow2', 0, (0, math.degrees(math.atan2(.12, 2.3)), A0)); s.box((2.3, .16, .022), PV((1.15, -.28, .787)), 'gold', 0, (0, math.degrees(math.atan2(.12, 2.3)), A0))
for y in (-.5, .53): bxl(s, (2.3, .08, 1.02), (1.15, y, .51), 'coral', .02)
bxl(s, (3.2, .08, .86), (3.9, .53, .43), 'coral', .02); [bxl(s, (.14, .02, .34), (x, -.52, .31), 'coral', 0) for x in np.arange(2.6, 5.4, .4)] if 0 else None
# the mountains behind it all, with the way winding up them
MB = -2.46; bxl(s, (5.6, .08, 4.9), (2.75, MB, 2.45), 'plum2', .02); bxl(s, (.08, 3., 4.5), (5.52, -.98, 2.25), 'plum2', .02)
for i, (x, w_, h, m) in enumerate(((.7, 2.2, 1.9, 'teal'), (2.3, 2.6, 2.7, 'glow2'), (4.2, 2.8, 3.6, 'teal'), (3.2, 1.6, 1.5, 'tree'), (5., 1.2, 2., 'tree'), (1.5, 1.4, 1.2, 'tree'))): pr = [(-w_ / 2, 0), (w_ / 2, 0), (.08, h)]; s.prism([(-a, b) for a, b in pr], .02 + .012 * (i % 3), P(*W(min(max(x, w_ / 2 - .02), 5.5 - w_ / 2), MB + .06 + .012 * i, BT)), m, 0, yaw()); s.prism([(-.16 * w_ / 2.4 - .08, h * .84), (.0, h * .78), (.18 * w_ / 2.4 - .08, h * .84), (-.08, h)], .05 + .012 * (i % 3), P(*W(min(max(x, w_ / 2 - .02), 5.5 - w_ / 2), MB + .065 + .012 * i, BT)), 'marble', 0, yaw()) if i < 3 else None
for i in range(15): a = math.radians(6 + i * 12); rl(s, (4.4 + math.cos(a) * .3, MB + .07, 4.25 + math.sin(a) * .1), (4.4 + math.cos(a) * .95, MB + .07, 4.25 + math.sin(a) * .5), .02, 'gold')
bxl(s, (5.7, .22, .16), (2.75, MB + .06, 4.94), 'gold', .03)
# the wicket gate: a wide way and a narrow one
for y in (-.4, -.16, .44): bxl(s, (.09, .07, .62), (2.3, y, 1.12), 'pale' if y > -.2 else 'gold', .015)
bxl(s, (.08, .62, .07), (2.3, .14, 1.42), 'pale', .015); s.ring(.12, .03, PV((2.3, -.28, 1.42)), 'gold', (90, 0, A0 + 90), 16, 6, 180) if 0 else bxl(s, (.08, .31, .07), (2.3, -.28, 1.42), 'gold', .015); say(s, 'BROAD', .13, (2.25, .14, 1.55), 'pale', 90); say(s, 'STRAIT', .1, (2.25, -.3, 1.55), 'lamp', 90)
[s.ball(.05, PV((2.3, y, 1.5)), 'lamp', seg=7) for y in (-.42, .46)]
s.box((.06, .3, .4), PV((2.32, -.16, 1.02)), 'coral', .01, yaw()) if 0 else None; finish(s, 'Case')
s = Shape(); ub = ups_of(broad, [(3.2, .93, R1, 0, -.26)]); ribbon(s, broad, 'coral', 'pale', ups=ub, i1=len(broad) - 1); us = ups_of(strait, [(3.45, .87, R2, -.62, -.84), (3.45, .87, R2 * .82, -.84, -1.04)]); ribbon(s, strait, 'gold', 'dark', wide=.1, ups=us, i1=len(strait) - 2)
props(s, broad, 12, .5, 0, 20); props(s, broad, 7, .5, len(broad) - 34, len(broad) - 4)
for x, r, z, ys in ((3.2, R1, .93, (.17, -.43)), (3.45, R2, .87, (-1.2,))): [(rl(s, (x + k * (r + .12), y, .5 if y > -.5 else BT), (x + k * (r + .12), y, z + r * 1.1), .035, 'steel'), rl(s, (x + k * (r + .12), y, z + r * 1.1), (x, y, z + 2 * r + .16), .035, 'steel')) for y in ys for k in (-1, 1)]
finish(s, 'Loops')
# the funnel, in stripes, like something sold at a fair
s = Shape(); rings = [.72, .62, .5, .38, .26, .16, .085]; zs = [float(fz(r)) - BR * .98 + (.07 if r > .65 else 0) for r in rings]; nS = 20
for m in (0, 1):
    bm = bmesh.new()
    for i in range(nS):
        for j in range(len(rings) - 1):
            if (i // 2 + j) % 2 != m: continue
            a0, a1 = i * math.tau / nS + j * .22, (i + 1) * math.tau / nS + j * .22; b0, b1 = a0 + .22, a1 + .22; bm.faces.new([bm.verts.new(WV(FC[0] + r * math.cos(a), FC[1] + r * math.sin(a), z)) for r, a, z in ((rings[j], a0, zs[j]), (rings[j], a1, zs[j]), (rings[j + 1], b1, zs[j + 1]), (rings[j + 1], b0, zs[j + 1]))])
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=.012); s._take(bm, ('pink', 'pale')[m], (0, 0, 0), None, 0, 1)
s.ring(.73, .035, PV((FC[0], FC[1], zs[0])), 'gold', None, 28, 6); [rl(s, (FC[0] + .7 * math.cos(a), FC[1] + .7 * math.sin(a), BT), (FC[0] + .7 * math.cos(a), FC[1] + .7 * math.sin(a), zs[0]), .03, 'gold') for a in (.5, 2.1, 3.7, 5.4)]
ribbon(s, gut, 'teal', 'pale', i0=7); ribbon(s, egg, 'teal', 'pale', i0=4); ribbon(s, kick, 'coral', 'pale', i0=2); props(s, kick, 9, BT, 14); finish(s, 'Fair')
# the great wheel ----------------------------------------------------------------------------------------------------------------
s = Shape()
for o in (-.15, .15):
    s.ring(WR - .1, .035, PV((WC[0], WC[1] + o, WC[2])), 'gold', (90, 0, A0), 40, 6); [rl(s, (WC[0], WC[1] + o, WC[2]), (WC[0] + math.cos(a) * (WR - .1), WC[1] + o, WC[2] + math.sin(a) * (WR - .1)), .026, 'coral') for a in np.arange(0, math.tau, math.tau / 8)]
s.cyl(.13, .42, PV(WC), 'gold', rot=(90, 0, A0), seg=16)
for i in range(8):
    a = i * math.tau / 8; c = np.array([WC[0] + math.cos(a) * WR, WC[1], WC[2] + math.sin(a) * WR]); t_ = np.array([-math.sin(a), 0, math.cos(a)]); r_ = np.array([math.cos(a), 0, math.sin(a)]); [rl(s, tuple(c + r_ * .1 - t_ * .1 + np.array([0, o, 0])), tuple(c - r_ * .1 - t_ * .1 + np.array([0, o, 0])), .02, 'steel') for o in (-.12, .12)]
    bm = bmesh.new(); q = [c + r_ * .1 - t_ * .1, c - r_ * .1 - t_ * .1, c - r_ * .13 + t_ * .06, c + r_ * .13 + t_ * .06]; lo = [bm.verts.new(WV(*(v + np.array([0, o, 0])))) for v in q[:2] for o in (-.13, .13)]; bm.faces.new((lo[0], lo[1], lo[3], lo[2])); bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=.03); s._take(bm, 'teal', (0, 0, 0), None, 0, 1)
done(s, 'Wheel', WC); O['things']['wheel'] = [*WC, WR]; s = Shape()
for o in (-.3, .3): [rl(s, (WC[0] + k * .75, WC[1] + o, BT), (WC[0], WC[1] + o, WC[2]), .045, 'steel') for k in (-1, 1)]
# the hen, who keeps the Interpreter's house
s.cyl(.42, .16, PV((2.86, -1.95, BT + .05)), 'straw', seg=16); finish(s, 'Stand'); s = Shape(); hc = (2.86, -1.95, 1.0); s.ball(.31, PV(hc), 'pale', (1.12, .9, .92), yaw(), 14); [s.ball(.16, PV((hc[0], hc[1] + o * .24, hc[2])), 'gold', (1.3, .5, .9), yaw(), 9) for o in (-1, 1)]; [s.prism([(0, 0), (.2, .1 + .07 * i), (.03, .15)], .05, PV((hc[0] - .26 - .02 * i, hc[1] + (i - 1) * .07, hc[2] + .12)), 'gold', 0, yaw()) for i in range(3)]; done(s, 'Hen', (hc[0], hc[1], .72))
s = Shape(); hh = (3.12, -1.95, 1.28); rl(s, (3.02, -1.95, 1.1), hh, .11, 'pale'); s.ball(.15, PV(hh), 'pale', seg=12); [s.ball(.05, PV((hh[0] - .02 + i * .06, hh[1], hh[2] + .15)), 'bad', (1, .6, 1.4), yaw(), 7) for i in range(3)]; s.prism([(-.02, -.05), (-.17, 0), (-.02, .06)], .08, PV((hh[0] + .1, hh[1], hh[2] - .02)), 'gold', .01, yaw()); [s.ball(.035, PV((hh[0] + .07, hh[1] + o * .11, hh[2] + .05)), 'black', seg=7) for o in (-1, 1)]; bxl(s, (.2, .24, .05), (hh[0] - .02, hh[1], hh[2] + .1), 'plum', .02); s.ball(.05, PV((hh[0] + .13, hh[1], hh[2] - .12)), 'bad', (.7, .7, 1.4), seg=7); done(s, 'HenHead', (3.0, -1.95, 1.08)); O['things']['hen'] = [2.86, -1.95, 1.0]
# psalters, stood on end
O['things']['psalms'] = []
for i in range(14):
    x = 2.06 - i * .108; y = -2.13 - .06 * math.sin(i / 13 * math.pi); s = Shape(); bxl(s, (.052, .25, .36), (x, y, BT + .2), ('coral', 'navy', 'plum', 'tree')[i % 4], .008); bxl(s, (.04, .23, .34), (x, y + .012, BT + .2), 'pale', 0); bxl(s, (.056, .02, .12), (x, y, BT + .24), 'gold', 0); bxl(s, (.056, .08, .02), (x, y, BT + .26), 'gold', 0); done(s, 'Psalm_%d' % i, (x - .026, y, BT + .02)); O['things']['psalms'].append([round(x, 3), round(y, 3), BT + .02])
# the boot
s = Shape(); bp = (.4, -1.3, 1.86); [rl(s, (bp[0], bp[1] + o, BT), (bp[0], bp[1] + o * .5, bp[2]), .035, 'steel') for o in (-.34, .34)]; rl(s, (bp[0], bp[1] - .2, bp[2]), (bp[0], bp[1] + .2, bp[2]), .045, 'gold'); finish(s, 'BootStand'); s = Shape(); rl(s, bp, (bp[0], bp[1], .98), .028, 'wood'); rl(s, (bp[0], bp[1], 1.04), (bp[0], bp[1], .82), .085, 'strap'); s.ball(.1, PV((bp[0] + .02, bp[1], .77)), 'strap', (1.1, .85, .8), yaw(), 10); s.ball(.105, PV((bp[0] + .15, bp[1], .745)), 'strap', (1.35, .85, .66), yaw(), 10); bxl(s, (.36, .16, .035), (bp[0] + .08, bp[1], .685), 'dark', .01); [bxl(s, (.02, .12, .02), (bp[0] + .1, bp[1], .8 + i * .05), 'pale', 0) for i in range(4)]; done(s, 'Boot', bp); O['things']['boot'] = [*bp, 1.1]
# the 11:40, in small
s = Shape(); t_, n_, b_ = frames(train); [bxl(s, (.05, .26, .025), tuple(train[k] + np.array([0, 0, -.13])), 'plank', 0, -math.degrees(math.atan2(t_[k][1], t_[k][0]))) for k in range(0, len(train), 3)]
for o in (-.075, .075): bm = bmesh.new(); rows = [[bm.verts.new(WV(*(train[k] + b_[k] * (o + x) + np.array([0, 0, z])))) for x, z in ((-.016, -.115), (.016, -.115), (.016, -.085), (-.016, -.085))] for k in range(len(train))]; [bm.faces.new((a[i], a[(i + 1) % 4], c[(i + 1) % 4], c[i])) for a, c in zip(rows, rows[1:]) for i in range(4)]; s._take(bm, 'steel', (0, 0, 0), None, 0, 1)
for k in range(6, len(train), 14):
    x, y, z = train[k]
    if y < -1.9: rl(s, (x, y, z - .15), (x, MB, z - .42), .024, 'brick'); rl(s, (x, y - .12, z - .15), (x, MB, z - .15), .024, 'brick')
    elif x < 1.5: rl(s, (x, y, z - .15), (x, y, 4.9), .02, 'dark')
finish(s, 'Line'); s = Shape(); c0 = (0, 0, 0); L_ = lambda x, y, z: V(-x, -y, z) if 0 else tuple(R0 @ Vector((-x, y, z)))
def part(size, at, m, bev=.01): s.box(size, L_(*at), m, bev, yaw())
part((.3, .2, .03), (0, 0, -.06), 'dark'); [part((.3, .02, .1), (0, o * .1, 0), 'teal') for o in (-1, 1)]; [part((.02, .2, .1), (o * .15, 0, 0), 'teal') for o in (-1, 1)]; [s.cyl(.04, .02, L_(x, y, -.085), 'gold', rot=(90, 0, A0), seg=10, bevel=0) for x in (-.09, .09) for y in (-.1, .1)]; finish(s, 'Wagon', None, None, (0, 0, 0))
s = Shape(); part((.34, .19, .04), (0, 0, -.06), 'dark'); s.cyl(.085, .22, L_(.05, 0, .04), 'gold', rot=(0, 90, A0), seg=14); part((.12, .18, .22), (-.11, 0, .07), 'coral'); part((.15, .21, .03), (-.11, 0, .19), 'dark'); s.cyl(.03, .1, L_(.11, 0, .16), 'dark', r2=.045, seg=10, bevel=0); s.ball(.03, L_(.17, 0, .05), 'lamp', seg=7); [s.cyl(.045, .02, L_(x, y, -.08), 'coral', rot=(90, 0, A0), seg=10, bevel=0) for x in (-.1, .0, .1) for y in (-.1, .1)]; finish(s, 'Engine', None, None, (0, 0, 0))
# the glass pipe, for whoever came by the strait gate
s = Shape(); t_, n_, b_ = frames(tube)
for k in range(0, len(tube), 5): d_ = Vector(R0 @ Vector((-t_[k][0], t_[k][1], t_[k][2]))); e = d_.to_track_quat('Z', 'Y').to_euler(); s.ring(.12, .02, PV(tuple(tube[k])), 'glow2' if k % 10 else 'gold', tuple(math.degrees(v) for v in e), 14, 5)
for a in (0, 1.57, 3.14, 4.71): bm = bmesh.new(); rows = [[bm.verts.new(WV(*(tube[k] + (b_[k] * math.cos(a) + np.cross(b_[k], t_[k]) * math.sin(a)) * .12 + np.array([ox, oy, 0])))) for ox, oy in ((-.01, -.01), (.01, -.01), (.01, .01), (-.01, .01))] for k in range(0, len(tube), 3)]; [bm.faces.new((q[i], q[(i + 1) % 4], c[(i + 1) % 4], c[i])) for q, c in zip(rows, rows[1:]) for i in range(4)]; s._take(bm, 'glow2', (0, 0, 0), None, 0, 1)
finish(s, 'Pipe')
# the chimes, and the way on from them
s = Shape(); ribbon(s, drop, 'pale', 'gold'); ribbon(s, chimes, 'pale', 'gold'); ribbon(s, lead_out, 'pale', 'gold'); [rl(s, (chimes[k][0], -2.24, chimes[k][2] - BR - .03), (chimes[k][0], MB, chimes[k][2] - .2), .022, 'dark') for k in range(8, len(chimes), 11)]; [rl(s, (lead_out[k][0], lead_out[k][1] - .1, lead_out[k][2] - BR - .03), (lead_out[k][0], MB, lead_out[k][2] - .22), .022, 'dark') for k in range(6, len(lead_out) - 8, 12)]; finish(s, 'Mountains')
for i, (t0, n) in enumerate(zip(when, notes)):
    at = float(np.interp(t0, way[:, 0], way[:, 1])); q = [float(np.interp(at, along, chimes[:, j])) for j in range(3)]; long = .34 - (n - 67) * .013; s = Shape(); bxl(s, (.1, .035, long), (q[0], -2.24 + .155, q[2] + .06), ('coral', 'gold', 'teal', 'pink', 'glow2')[(n * 3) % 5], .01); [s.ball(.016, PV((q[0], -2.24 + .18, q[2] + .06 + o * long * .36)), 'dark', seg=5) for o in (-1, 1)]; done(s, 'Chime_%d' % i, (q[0], -2.24 + .155, q[2] + .06 + long / 2)); O['notes'].append([round(at, 4), n])
# the anvil, and what it falls on
sp = (.42, -1.2, 1.84); s = Shape(); [rl(s, (sp[0] + k * .2, sp[1], BT), (sp[0], sp[1], sp[2]), .04, 'steel') for k in (-1, 1)]; [rl(s, (.42 + k * .16, -.56, 2.5), (.42 + k * .16, -.56, 4.9), .02, 'steel') for k in (-1, 1)]; bxl(s, (.5, .26, .1), (.42, -.56, 4.6), 'dark', .02); s.cyl(.09, .1, PV((.42, -.56, 4.5)), 'gold', rot=(0, 90, A0), seg=12); finish(s, 'AnvilStand')
s = Shape(); bxl(s, (.2, 1.36, .05), sp, 'wood', .015); s.cyl(.12, .1, PV((sp[0], sp[1] - .6, sp[2] + .07)), 'teal', r2=.15, seg=12); bxl(s, (.24, .24, .06), (sp[0], sp[1] + .6, sp[2] + .05), 'bad', .02); done(s, 'Beam', sp); O['things']['beam'] = [*sp, .6]
s = Shape(); ap = (.42, -.56, 3.3); bxl(s, (.36, .16, .1), (ap[0], ap[1], ap[2] + .2), 'dark', .02); bxl(s, (.16, .14, .12), (ap[0], ap[1], ap[2] + .1), 'dark', .02); bxl(s, (.26, .2, .08), (ap[0], ap[1], ap[2] + .02), 'dark', .02); s.prism([(-.14, .16), (-.32, .24), (-.14, .25)], .1, PV(ap), 'dark', .01, yaw()); say(s, '16 TONS', .07, (ap[0], ap[1] + .085, ap[2] + .2), 'pale', 180, .004); rl(s, (ap[0], ap[1], ap[2] + .25), (ap[0], ap[1], ap[2] + 1.2), .012, 'straw'); done(s, 'Anvil', ap); O['things']['anvil'] = [*ap, sp[2] + .1]
# the cannon
cp = (.98, -.62, 2.26); s = Shape(); rl(s, (cp[0], cp[1], .66), (cp[0], cp[1], cp[2] - .16), .06, 'steel'); [bxl(s, (.3, .04, .26), (cp[0], cp[1] + o * .14, cp[2] - .06), 'wood', .02) for o in (-1, 1)]; [s.cyl(.17, .05, PV((cp[0] - .02, cp[1] + o * .2, cp[2] - .12)), 'coral', rot=(90, 0, A0), seg=16) for o in (-1, 1)]; finish(s, 'CannonStand')
s = Shape(); s.cyl(.125, .74, PV((cp[0] + .2, cp[1], cp[2])), 'dark', r2=.15, rot=(0, 90, A0), seg=18); s.ball(.15, PV((cp[0] + .57, cp[1], cp[2])), 'dark', seg=14); [s.cyl(.155, .05, PV((cp[0] + x, cp[1], cp[2])), 'gold', rot=(0, 90, A0), seg=18) for x in (-.12, .2, .46)]; s.cyl(.1, .02, PV((cp[0] - .172, cp[1], cp[2])), 'black', rot=(0, 90, A0), seg=16, bevel=0); s.cyl(.16, .12, PV((cp[0] + .42, cp[1], cp[2] + .16)), 'gold', r2=.1, seg=12, rot=(180, 0, 0)); done(s, 'Barrel', cp); O['things']['cannon'] = [*cp, .2]
# The Celestial City: nine windows, and a light that goes from one to another
CX, CY, CZ = 5.36, -.44, 3.04; s = Shape(); bxl(s, (.1, 1.5, 1.62), (CX, CY, CZ - .04), 'gold', .03); bxl(s, (.06, 1.36, 1.46), (CX - .05, CY, CZ - .03), 'pale', .02); O['things']['city'] = [CX - .1, CY, CZ, .43]; O['panes'] = []
for j in range(3):
    for i in range(3):
        y, z = CY + (i - 1) * .43, CZ + (j - 1) * .43 - .03; s.cyl(.175, .04, PV((CX - .09, y, z)), 'gold', rot=(0, 90, A0), seg=20); s.cyl(.14, .045, PV((CX - .1, y, z)), 'black', rot=(0, 90, A0), seg=18, bevel=0); v = (50, 80, 120)[j]; O['panes'].append([round(y, 3), round(z, 3), v]); say(s, str(v), .075, (CX - .095, y, z - .21), 'ink', 90, .004); g = Shape(); g.cyl(.14, .05, PV((CX - .104, y, z)), 'lamp', rot=(0, 90, A0), seg=18, bevel=0); done(g, 'Pane_%d' % (j * 3 + i), (CX - .1, y, z))
for y, h, r in ((-.68, .5, .13), (-.34, .8, .16), (0, 1.12, .2), (.34, .8, .16), (.68, .5, .13)): s.cyl(r, h, PV((CX, CY + y, CZ + .76 + h / 2)), 'pale', seg=14); s.cyl(r + .03, .34, PV((CX, CY + y, CZ + .76 + h + .17)), 'gold', r2=.01, seg=14, bevel=0); bxl(s, (.02, .07, .16), (CX - r, CY + y, CZ + .76 + h * .6), 'lamp', 0)
finish(s, 'City'); s = Shape(); s.ring(.05, .02, PV((CX, CY, CZ + 2.3)), 'gold', None, 10, 5); [rl(s, (CX, CY, CZ + 2.24), (CX + a, CY + b_, CZ + 2.24), .02, 'gold') for a, b_ in ((.0, .22), (.0, -.22))]; s.prism([(0, -.07), (.16, 0), (0, .07)], .02, PV((CX, CY + .2, CZ + 2.24)), 'bad', 0, yaw(90)); done(s, 'Vane', (CX, CY, CZ + 2.24))
# a gong for the zealous, and the slough for whoever falls
s = Shape(); s.cyl(.3, .04, PV((5.2, .16, 1.62)), 'gold', rot=(0, 90, A0), seg=24); s.cyl(.09, .07, PV((5.18, .16, 1.62)), 'gold', rot=(0, 90, A0), seg=14); done(s, 'Gong', (5.2, .16, 1.94)); s = Shape(); [rl(s, (5.24, .16 + o * .36, .5), (5.24, .16 + o * .36, 2.02), .035, 'coral') for o in (-1, 1)]; rl(s, (5.24, -.2, 2.0), (5.24, .52, 2.0), .035, 'coral'); O['things']['gong'] = [5.16, .16, 1.62]
bxl(s, (1.5, .72, .1), (4.42, .1, .54), 'wood', .03); bxl(s, (1.36, .58, .06), (4.42, .1, .6), 'moss', 0); [s.ball(.06 + .02 * (i % 3), PV((3.9 + (i * .37) % 1.1, -.08 + (i * .23) % .4, .61)), 'moss', (1, 1, .5), seg=8) for i in range(9)]; [clump_ for clump_ in ()]; O['things']['slough'] = [4.4, .12, .62]; finish(s, 'Slough')
# What each place is called
s = Shape()
def board(text, at, turn_, size=.1, mat='sign'): a = math.radians(turn_); w_ = size * .82 * len(text) + .12; bxl(s, (w_, .03, size * 1.9) if abs(turn_) != 90 else (.03, w_, size * 1.9), at, mat, .01); n = (0, .022, 0) if abs(turn_) != 90 else (-.022, 0, 0); say(s, text, size, (at[0] + n[0], at[1] + n[1], at[2] - .005), 'lamp', turn_, .006)
board('HILL DIFFICULTY', (3.2, .2, 2.06), 180); board('SLOUGH OF DESPOND', (4.42, .5, .74), 180, .075); board('VANITY FAIR', (4.5, -.62, 2.12), 180); [rl(s, (4.5 + o, -.62, 1.86), (4.5 + o, -.62, 2.04), .015, 'gold') for o in (-.3, .3)]; board("INTERPRETER'S HOUSE", (2.86, -1.52, .74), 180, .07); board('VALLEY OF HUMILIATION', (1.1, -.56, .42), 180, .085) if 0 else board('HUMILIATION', (.95, -1.0, .72), 180, .075); board("JACOB'S LADDER", (WC[0], WC[1] + .32, 3.02), 180, .1); board('DELECTABLE MOUNTAINS', (4., -2.1, 3.72), 180, .085); board('THE CELESTIAL CITY', (5.27, CY, 2.13), 90, .1)
bxl(s, (.16, 3.04, .78), (.02, -.98, 4.46), 'gold', .04); bxl(s, (.12, 2.9, .64), (-.03, -.98, 4.46), 'sign', .03); say(s, "PILGRIM'S PROGRESS", .29, (-.1, -.98, 4.54), 'lamp', 90, .02); say(s, 'SKI BALL, BY THE LONG WAY', .13, (-.1, -.98, 4.25), 'pale', 90, .008); rl(s, (.02, -2.4, .62), (.02, -2.4, 4.7), .05, 'coral'); [rl(s, (.02, y, 4.8), (.02, y, 5.36), .03, 'dark') for y in (-1.6, .3)]; [s.ball(.06, PV((-.1, -2.38 + i * .2, 4.92)), 'lamp' if i % 4 else 'dark', seg=7) for i in range(15)]; finish(s, 'Signs')
O['length'] = round(sum(float(np.linalg.norm(np.diff(np.array(r['p']), axis=0), axis=1).sum()) for r in O['rails'].values()), 1); json.dump(O, open(os.path.join(ROOT, 'progress.json'), 'w')); export('models/progress.glb'); print('PROGRESS', len(O['rails']), 'rails', O['length'], 'm')
