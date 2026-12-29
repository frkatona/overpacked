"""Python with numpy and pillow: python tools/make_roos.py   The players and the villains of THE UNPOUCHABLES, the machine at Deacon Possum's: six kangaroos with a gift each, emus in helmets, and worse.
Each figure is a handful of rounded cones on a skeleton that is posed frame by frame, lit from the upper left, cut to four tones and given a line round it. Everything in it is made up here.
Writes models/roo/*.png: roos (six rows of twenty frames, 80 x 72), foes (the same), bosses (128 x 112), and with --look a sheet to look at."""
import numpy as np, math, os, sys
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT = os.path.join(ROOT, 'models', 'roo'); os.makedirs(OUT, exist_ok=True)
L = np.array([-.5, .68, .54]); L /= np.linalg.norm(L); INK = (22, 12, 34)
def ramp(h, n=4):
    c = np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float); lo, hi = np.array([44, 14, 84.]), np.array([255, 246, 206.]); return [c * .42 + lo * .34, c * .72 + lo * .16, c, c * .62 + hi * .4]
RAMPS = {}
def col(h):
    if h not in RAMPS: RAMPS[h] = np.clip(np.array(ramp(h)), 0, 255)
    return RAMPS[h]
class Fig:
    def __init__(s, w, h, cx, scale=1.): s.w, s.h, s.cx, s.k = w, h, cx, scale; s.z = np.full((h, w), -1e9); s.t = np.zeros((h, w), int); s.m = np.full((h, w), -1); s.mats = []; s.base = h - 8; s.g = np.zeros((h, w), int); s.limb = 0
    def cone(s, a, b, ra, rb, c, glow=False):
        """From one ball to another, both (x forward, y up, z towards you)."""
        a, b = np.array(a, float) * s.k, np.array(b, float) * s.k; ra *= s.k; rb *= s.k; n = max(1, int(np.linalg.norm(b - a) / .6)); key = (c, glow)
        if key not in s.mats: s.mats.append(key)
        i = s.mats.index(key); Y, X = np.mgrid[0:s.h, 0:s.w]; X = X + .5 - s.cx; Y = s.base - Y - .5
        for q in range(n + 1):
            f = q / n; o = a + (b - a) * f; r = ra + (rb - ra) * f; x0, x1 = int(max(0, s.cx + o[0] - r - 1)), int(min(s.w, s.cx + o[0] + r + 2)); y0, y1 = int(max(0, s.base - o[1] - r - 1)), int(min(s.h, s.base - o[1] + r + 2))
            if x0 >= x1 or y0 >= y1: continue
            dx, dy = X[y0:y1, x0:x1] - o[0], Y[y0:y1, x0:x1] - o[1]; d = r * r - dx * dx - dy * dy; hit = d > 0; z = o[2] + np.sqrt(np.maximum(d, 0)); v = hit & (z > s.z[y0:y1, x0:x1])
            if not v.any(): continue
            nl = (dx * L[0] + dy * L[1] + np.sqrt(np.maximum(d, 0)) * L[2]) / r; tone = np.where(nl < .02, 0, np.where(nl < .42, 1, np.where(nl < .86, 2, 3))); tone = np.full_like(tone, 3 if glow == 2 else 2) if glow else tone
            s.z[y0:y1, x0:x1][v] = z[v]; s.t[y0:y1, x0:x1][v] = tone[v]; s.m[y0:y1, x0:x1][v] = i; s.g[y0:y1, x0:x1][v] = s.limb
    def ball(s, a, r, c, glow=False): s.cone(a, a, r, r, c, glow)
    def out(s):
        o = np.zeros((s.h, s.w, 4), np.uint8); on = s.m >= 0
        for i, (c, g) in enumerate(s.mats): m = s.m == i; o[m, :3] = col(c)[s.t[m]]; o[m, 3] = 255
        z = np.where(on, s.z, -1e9); line = np.zeros_like(on); soft = np.zeros_like(on)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            q = np.roll(z, (dy, dx), (0, 1)); line |= on & (q > z + 3.2 * max(1, s.k)) & (q > -1e8); soft |= on & (np.roll(s.g, (dy, dx), (0, 1)) != s.g) & (q > z + .4) & (q > -1e8); near = np.roll(on, (dy, dx), (0, 1)); o[~on & near] = (*INK, 255)
        o[soft & ~line, :3] = o[soft & ~line, :3] * .42 + np.array(INK) * .58; o[line, :3] = o[line, :3] * .25 + np.array(INK) * .75; o[0], o[-1] = 0, 0; o[:, 0], o[:, -1] = 0, 0; return o
def ik(a, b, l1, l2, way):
    """The joint between two ends."""
    a, b = np.array(a, float), np.array(b, float); d = b - a; n = max(1e-3, np.linalg.norm(d)); n2 = min(n, l1 + l2 - .01); x = (l1 * l1 - l2 * l2 + n2 * n2) / (2 * n2); h = math.sqrt(max(0, l1 * l1 - x * x)); u = d / n; return a + u * x + np.array([-u[1], u[0]]) * h * way, a + u * n2
at = lambda p, z: (p[0], p[1], z)
# Poses: where the hips are, how the body leans, both feet, both hands (from the shoulder), the head, the tail ----------------------------------------------------
def P(hip=(0, 21), lean=.12, fn=(3, 0), ff=(-3, 0), hn=(8, -3), hf=(9, -1), head=0., tail=(-1.2, .55), toe=(0., 0.), ear=0., mouth=0., turn=0.): return dict(hip=hip, lean=lean, fn=fn, ff=ff, hn=hn, hf=hf, head=head, tail=tail, toe=toe, ear=ear, mouth=mouth, turn=turn)
FRAMES = [P(), P(hip=(0, 20), hn=(8, -4), hf=(9, -2), tail=(-1.15, .6)),
    P(hip=(1, 16), lean=.5, fn=(4, 0), ff=(-1, 0), hn=(5, -6), hf=(6, -5), tail=(-.9, .3)), P(hip=(3, 25), lean=.42, fn=(-5, 2), ff=(-8, 1), hn=(7, -2), hf=(8, 0), toe=(-.9, -.9), tail=(-1.6, .2), ear=-.4), P(hip=(3, 27), lean=.3, fn=(5, 8), ff=(1, 7), hn=(7, 0), hf=(8, 1), toe=(-.2, -.2), tail=(-1.9, .5), ear=-.5), P(hip=(1, 19), lean=.24, fn=(7, 0), ff=(3, 0), hn=(8, -4), hf=(8, -2), tail=(-1.3, .8), ear=.2),
    P(hip=(-2, 20), lean=-.1, hn=(-3, -3), hf=(9, 1), head=-.05), P(hip=(3, 20), lean=.35, fn=(7, 0), ff=(-6, 0), hn=(16, 1), hf=(4, -3), tail=(-1.4, .3), mouth=1), P(hip=(0, 16), lean=.45, fn=(5, 0), ff=(-4, 0), hn=(4, -9), hf=(-4, -3), tail=(-1., .4)), P(hip=(2, 24), lean=-.12, fn=(4, 0), ff=(-4, 0), hn=(8, 13), hf=(-3, -6), head=-.35, tail=(-1.3, .5), mouth=1),
    P(hip=(-4, 18), lean=-.35, fn=(2, 5), ff=(0, 4), hn=(6, 3), hf=(6, 4), tail=(-1.05, -.1)), P(hip=(-5, 20), lean=-.85, fn=(17, 19), ff=(16, 15), hn=(4, 6), hf=(5, 7), toe=(.9, .9), tail=(-1.05, -.35), mouth=1), P(hip=(0, 24), lean=.2, fn=(4, 12), ff=(0, 10), hn=(8, 3), hf=(8, 5), toe=(-.5, -.5), tail=(-1.9, .6), ear=-.6), P(hip=(-2, 22), lean=-.3, fn=(17, 13), ff=(3, 9), hn=(-4, 4), hf=(7, 6), toe=(.5, -.4), tail=(-1.7, .3), ear=-.5, mouth=1),
    P(hip=(-1, 18), lean=-.18, hn=(3, 6), hf=(5, 8), head=.25, tail=(-1.1, .7)), P(hip=(1, 22), lean=.05, fn=(7, 0), ff=(-6, 0), hn=(13, 7), hf=(12, 11), head=-.2, tail=(-1.5, .7), mouth=1), P(hip=(-3, 19), lean=-.45, fn=(4, 0), ff=(-1, 0), hn=(6, 8), hf=(2, 9), head=-.5, tail=(-1.2, .9), ear=.6, mouth=1), P(hip=(-2, 16), lean=-1.25, fn=(13, 15), ff=(9, 18), hn=(2, 12), hf=(-2, 12), toe=(.6, .8), head=-.5, tail=(-.6, .8), ear=.7, mouth=1),
    P(hip=(4, 6), lean=-1.52, fn=(17, 4), ff=(19, 2), hn=(-4, 9), hf=(4, 7), toe=(.8, .9), head=-.1, tail=(-.2, .05), ear=.4), P(hip=(0, 21), lean=-.06, fn=(5, 0), ff=(-5, 0), hn=(3, 12), hf=(-6, 11), head=-.15, tail=(-1.3, .9), mouth=1)]
def roo(f, p, c, n):
    H = np.array(p['hip'], float) + c.get('lift', (0, 0)); up = np.array([math.sin(p['lean']), math.cos(p['lean'])]); fw = np.array([up[1], -up[0]]); big = c.get('big', 1.); C = H + up * 14 * c.get('tall', 1.); fur, suit = c['fur'], c['suit']; boots, gloves, trunks = c.get('boots', fur), c.get('gloves', fur), c.get('trunks', suit)
    # tail
    if c.get('tail', 1):
        a, k = p['tail']; q = H + np.array([-4, -1]); r = 4.6; ang = a
        for i in range(7): e = q + np.array([math.sin(ang), math.cos(ang)]) * 4.3 * c.get('tail', 1); e[1] = max(e[1], 1.6); f.cone(at(q, -1), at(e, -1), r, r - .55, c.get('tip', fur) if i > 5 else fur); q = e; r -= .55; ang += k * .28 - (.18 if i > 4 else 0)
    # legs: the far one first
    for foot, toe, z in ((p['ff'], p['toe'][1], -4.5), (p['fn'], p['toe'][0], 4.5)):
        f.limb = 1 if z < 0 else 2; hp = H + np.array([0, -2]); an = np.array(foot, float) + np.array([0, 2.4]); kn, an = ik(hp, an, 10.5, 10.5, 1 if not c.get('knees') else 1); f.cone(at(hp, z * .7), at(kn, z), 6.2 * big, 4. * big, trunks); f.cone(at(kn, z), at(an, z), 3.1 * big, 2.3 * big, c.get('shin', boots)); d = np.array([math.cos(toe), math.sin(toe)]); f.cone(at(an + d * -1.5, z), at(an + d * 8.5, z), 2.6 * big, 1.9 * big, boots)
    f.limb = 2   # body, belly and pouch
    f.cone(at(H, 0), at(H + up * 5, 0), 8.2 * big, 7.6 * big, trunks); f.cone(at(H + up * 5, 0), at(C, 0), 7.2 * big, 6.6 * big, suit); f.cone(at(H + up * 3 + fw * 3.4, 1.5), at(C - up * 2 + fw * 2.6, 1.5), 5.8 * big, 4.6 * big, c.get('front', suit))
    if c.get('belt'): f.cone(at(H + up * 4.4 - fw * 4, 5.4), at(H + up * 4.4 + fw * 6.4, 5.2), 1.8, 1.8, c['belt'])
    if c.get('extra_body'): c['extra_body'](f, p, H, C, up, fw)
    # neck and head
    f.limb = 5; N = C + up * 4 + fw * 1.4; ha = p['lean'] * .35 + p['head']; hu = np.array([math.sin(ha), math.cos(ha)]); hf = np.array([hu[1], -hu[0]]); h = N + hu * 5 + hf * 2; f.cone(at(C, 0), at(N + hu * 2, 0), 4.2, 3.4, fur); hs = c.get('head', 1.); mask = c.get('mask', fur)
    c.get('skull', skull)(f, p, c, h, hu, hf, hs, fur, mask)
    # arms
    for hand, z, near in ((p['hf'], -5.5, 0), (p['hn'], 6.5, 1)):
        f.limb = 3 + near; sh = C + up * .5 + fw * 1.; ha_ = sh + np.array(hand, float); el, ha_ = ik(sh, ha_, 7.2 * c.get('arm', 1.), 7.4 * c.get('arm', 1.), -1); f.cone(at(sh, z * .85), at(el, z), 3.4 * big, 2.7 * big, c.get('sleeve', suit)); f.cone(at(el, z), at(ha_, z + 1), 2.6 * big, 2.3 * big, c.get('fore', fur)); f.ball(at(ha_, z + 1), 3.2 * big, gloves)
        if c.get('extra_hand'): c['extra_hand'](f, n, ha_, (ha_ - el) / max(.1, np.linalg.norm(ha_ - el)), z + 1, near)
def skull(f, p, c, h, hu, hf, hs, fur, mask):
    for z in (-2.6, 2.6): ea = -.45 + p['ear'] + (0 if z > 0 else -.28); d = hu * math.cos(ea) + hf * math.sin(ea); b = h + hu * 3 * hs - hf * 1.4; f.cone(at(b, z), at(b + d * 9.5 * hs, z * 1.3), 1.9 * hs, 1.5 * hs, c.get('ears', fur)); f.cone(at(b + d * 2 + hf * .7, z + 1.1), at(b + d * 8 * hs + hf * .5, z * 1.3 + 1.1), .8, .7, 'e88a9c')
    f.cone(at(h - hf * .5, 0), at(h + hf * 1.5, 0), 4.9 * hs, 4.5 * hs, mask); f.cone(at(h + hf * 3 - hu * 1.2, 0), at(h + hf * 8.6 * hs - hu * 2, 0), 3.3 * hs, 2.3 * hs, c.get('snout', fur)); f.ball(at(h + hf * 10.6 * hs - hu * 1.4, 0), 1.3, '2a1830')
    if p['mouth']: f.cone(at(h + hf * 5.5 - hu * 3.9, 1.6), at(h + hf * 8 - hu * 4.1, 1.6), 1.1, .9, '7a1430')
    if not c.get('noeye'): f.ball(at(h + hf * 3.1 + hu * 1.5, 4.), 1.5, 'fffbe8', 1); f.ball(at(h + hf * 3.8 + hu * 1.4, 5.2), .8, '1a1026', 1)
    if c.get('extra_head'): c['extra_head'](f, p, h, hu, hf)
# What each of them wears --------------------------------------------------------------------------------------------------------------------------------------
def goggles(f, p, h, hu, hf): f.cone(at(h + hf * 1.2 + hu * 1.4, 3.6), at(h + hf * 5. + hu * 1.1, 3.), 2.1, 1.9, 'ff4a1c', 1); f.cone(at(h - hf * 4 + hu * 1.8, 2.), at(h + hf * .5 + hu * 1.5, 4.), .9, .9, '1c2440')
def toque(f, p, h, hu, hf): b = h + hu * 5 - hf * .8; f.cone(at(b, 0), at(b + hu * 3.4, 0), 3.7, 3.9, 'f4f0ff'); [f.ball(at(b + hu * 6.6 + hf * x, z), 3.5, 'f4f0ff') for x, z in ((-3.2, 0), (2.8, .5), (0, 2.2))]; f.cone(at(h + hf * 5 - hu * 2.6, 3), at(h + hf * 1 - hu * 3.6, 4.4), 1., .8, '3a2430')
def spoons(f, n, a, d, z, near):
    q = np.array([-d[1], d[0]]); long = 9 if n in (7, 9, 13, 14, 15) else 4.5
    for o in (-2, 0, 2): b = a + q * o + d * 2; e = b + d * long + q * o * .35; f.cone(at(b, z + 1), at(e, z + 1), .7, .7, 'c8d4ea'); f.ball(at(e + d * 1.2, z + 1.2), 1.7, 'dfe8f8')
def souwester(f, p, h, hu, hf): f.cone(at(h + hu * 3.8 - hf * 6.4 - hu * 1.6, 0), at(h + hu * 3.4 + hf * 4.4, 0), 2.6, 1.6, 'f0b41c'); f.cone(at(h + hu * 4.2 - hf * 1., 0), at(h + hu * 6.4 - hf * 1., 0), 4.5, 3.1, 'ffcc2c'); f.cone(at(h - hf * 4.2 - hu * 1, 1.4), at(h - hf * 6. - hu * 6, 1.4), 2., 1.2, 'eef4ff')
def coat(f, p, H, C, up, fw): f.cone(at(H - up * 2 - fw * 2.4, 0), at(H + up * 2 - fw * 1, 0), 8.4, 7.4, 'ffcc2c'); [f.ball(at(H + up * k + fw * 7.4, 3.4), .9, '3a3050') for k in (4, 8, 12)]
def rivets(f, p, H, C, up, fw): f.cone(at(H + up * 8. - fw * 4., 5.6), at(H + up * 8. + fw * 5.6, 5.4), 3.1, 3.1, 'd8342c'); [f.ball(at(H + up * 8. + fw * x, 8.2), 1., 'fff2d0', 1) for x in (-3, -.4, 2.2, 4.6)]; [f.cone(at(C - up * k - fw * 5, 5), at(C - up * k + fw * 5, 5), .8, .8, '8fa4c4') for k in (-1, 11)]
def lid(f, p, h, hu, hf): f.cone(at(h + hu * 4.4 - hf * 3.6, 0), at(h + hu * 4.4 + hf * 3.4, 0), 1.9, 1.9, 'e4eefc'); f.cone(at(h + hu * 5.6 - hf * 5.8, 0), at(h + hu * 9 - hf * 7.4, 0), 1.3, .9, 'b8c8e0')
def tails(f, p, H, C, up, fw): f.cone(at(C - up * 4 + fw * 4.8, 2.6), at(C + fw * 4.4, 2.6), 2.8, 2.6, 'fff8ea'); f.ball(at(C + up * 1.4 + fw * 6., 5), 1.4, 'ff3c4c'); f.ball(at(C + up * 1.4 + fw * 6., 3), 1.4, 'ff3c4c'); f.cone(at(H - fw * 5 + up * 3, 1), at(H - fw * 9.5 - up * 7, 1), 3.6, 1.6, '7a2468')
def monocle(f, p, h, hu, hf): f.cone(at(h - hf * 2 + hu * 4, 0), at(h + hf * 2 + hu * 4.4, 0), 2.6, 2.2, '241838'); f.cone(at(h + hf * 5.6 - hu * 2.8, 2.6), at(h + hf * 9 - hu * 1.6, 2.6), .7, .5, '241838')
def party(f, p, h, hu, hf): b = h + hu * 4.4 - hf * .4; f.cone(at(b, 0), at(b + hu * 8.5 - hf * 1, 0), 3.3, .8, 'ffe03c'); f.cone(at(b + hu * 3 - hf * 2.2, 1.9), at(b + hu * 4.4 + hf * 2, 1.9), .9, .9, 'ff3c94'); f.ball(at(b + hu * 9.8 - hf * 1.1, 0), 1.6, '3cf0e0')
def joey(f, p, H, C, up, fw): j = H + up * 8 + fw * 7.4; f.ball(at(j, 3.4), 3.1, 'c88a5c'); f.cone(at(j + fw * 2 - up * .6, 3.6), at(j + fw * 3.6 - up * .8, 3.6), 1.7, 1.2, 'e0a878'); [f.cone(at(j + up * 2, 3.4 + z), at(j + up * 6.5 - fw * 1, 3.4 + z), 1., .7, 'c88a5c') for z in (-1.2, 1.4)]; f.ball(at(j + fw * 1.4 + up * .8, 6.), .8, '1a1026', 1)
def fizz(f, n, a, d, z, near):
    if near: f.cone(at(a, z + 1), at(a + d * 5, z + 1), .7, .6, 'c0c0d0'); f.ball(at(a + d * 6.5, z + 1.5), 2.4 if n in (7, 9, 15) else 1.7, 'fff68c', 2); [f.ball(at(a + d * 6.5 + np.array([math.cos(i * 1.26 + n), math.sin(i * 1.26 + n)]) * 3.8, z + 1.6), .8, 'ff5cb0', 1) for i in range(5)]
ROOS = [dict(name='SQUINT', fur='b8784a', suit='1c8c94', front='26b4b0', gloves='ffc83c', boots='ffc83c', trunks='145c78', belt='ffc83c', noeye=1, extra_head=goggles),
    dict(name='SPOONS', fur='8c5c40', suit='e8e4f4', front='ffffff', gloves='8c5c40', boots='3a3050', trunks='3c5cb4', sleeve='e8e4f4', belt='d8342c', extra_head=toque, extra_hand=spoons, tall=.95),
    dict(name='DOWNPOUR', fur='6c4a52', suit='ffcc2c', front='ffcc2c', gloves='6c4a52', boots='d8342c', trunks='ffcc2c', sleeve='ffcc2c', extra_head=souwester, extra_body=coat),
    dict(name='BIG TIN', fur='a8bcd8', suit='b8c8e0', front='d4e0f0', gloves='c4d4ea', boots='8fa4c4', trunks='7c90b4', snout='c4d4ea', ears='a8bcd8', big=1.2, tall=1.08, arm=1.12, extra_head=lid, extra_body=rivets, tip='8fa4c4'),
    dict(name='HICCUP', fur='4c44a4', suit='7a2468', front='8c2c74', gloves='f4f0ff', boots='241838', trunks='341c4c', snout='6058c0', extra_head=monocle, extra_body=tails, tip='ff5c8c'),
    dict(name='SPARKLER', fur='e0a878', suit='ff5cb0', front='fff0c8', gloves='3cf0e0', boots='3cf0e0', trunks='5c3cc8', extra_head=party, extra_body=joey, extra_hand=fizz, tall=.92, head=1.06)]
# Emus. They've won before --------------------------------------------------------------------------------------------------------------------------------------
def emu(f, p, c, n):
    H = np.array(p['hip'], float) + np.array([0, 4]); k = c.get('big', 1.); tilt = p['lean'] * .5; up = np.array([math.sin(tilt), math.cos(tilt)]); fw = np.array([up[1], -up[0]]); down = n == 18
    for foot, toe, z in ((p['ff'], p['toe'][1], -3), (p['fn'], p['toe'][0], 3)):
        hp = H + np.array([1, -3]); an = np.array(foot, float) + np.array([0, 1.4]); kn, an = ik(hp, an, 12, 13, -1); f.cone(at(hp, z), at(kn, z), 3.8 * k, 1.9, c['suit']); f.cone(at(kn, z), at(an, z), 1.4, 1.2, c['leg']); [f.cone(at(an, z), at(an + np.array([math.cos(toe + a), math.sin(toe + a)]) * 5, z + a * 2), 1.2, .8, c['leg']) for a in (-.1, .5)]; f.cone(at(an, z), at(an - np.array([2.4, 0]), z), 1., .7, c['leg'])
    f.cone(at(H - fw * 6 + up * .5, 0), at(H + fw * 4 + up * 2, 0), 7. * k, 7.6 * k, c['fur']); [f.cone(at(H - fw * (5 + i * 1.5) + up * (3 - i * 2.4), 2 + i), at(H - fw * (13 - i) - up * (2 + i * 2.6), 1), 3. * k, 1., c['fur2']) for i in range(3)]; f.cone(at(H + fw * 1 + up * 3, 5), at(H - fw * 6 - up * 2, 6.5), 3.2 * k, 1.6, c['wing'])
    S_ = H + fw * 7 + up * 4; w = {6: (-2, 13), 7: (15, 5), 8: (0, 11), 9: (13, 9), 14: (-3, 14), 15: (12, 12), 16: (-6, 9), 17: (-6, 6), 18: (8, 1), 11: (-5, 12), 13: (-2, 14)}.get(n, (4 + (n % 2), 15 - (n == 1) - 2 * (n == 2))); hd = S_ + np.array(w, float) * (1.12 if k > 1 else 1.); mid = (S_ + hd) / 2 + np.array([-1.5, 1.5]); f.cone(at(S_, 0), at(mid, 0), 4.2 * k, 2.6 * k, c['neck']); f.cone(at(mid, 0), at(hd, 0), 2.5 * k, 2.3 * k, c['neck'])
    op = 1.6 if p['mouth'] or n in (7, 9, 15) else .4; f.ball(at(hd + np.array([.8, 1.4]), 0), 3.4 * k, c['face']); f.cone(at(hd + np.array([3, 1.6 + op * .4]), 0), at(hd + np.array([9 * k, .8 + op * .6]), 0), 1.6, .7, c['beak']); f.cone(at(hd + np.array([3, .4 - op * .4]), 0), at(hd + np.array([7.6 * k, -op * .9]), 0), 1.3, .6, c['beak']); f.ball(at(hd + np.array([2, 2.4]), 3 * k), 1.4, 'ffe03c', 1); f.ball(at(hd + np.array([2.5, 2.3]), 4.1 * k), .7, '1a1026', 1); f.cone(at(hd + np.array([.6, 4.2]), 3 * k), at(hd + np.array([3.8, 3.2]), 3.4 * k), .7, .6, '1a1026')
    if c.get('hat') == 'pot': f.cone(at(hd + np.array([-1.4, 4.2]), 0), at(hd + np.array([1.8, 4.2]), 0), 3.6, 3.4, c['wing']); f.cone(at(hd + np.array([-5, 3.2]), 0), at(hd + np.array([5, 3.4]), 0), 1.2, 1., c['wing'])
    if c.get('hat') == 'casque': f.cone(at(hd + np.array([-1, 4.5]), 0), at(hd + np.array([-4, 13]), 0), 3.8, 1.8, 'a87c4c'); f.cone(at(hd + np.array([-1, 3.4]), 2), at(hd + np.array([4.4, 3.6]), 2), 1.4, 1., 'd8342c'); [f.ball(at(mid + np.array([3.4, -i * 2.6 + 2]), 2), 1.7, 'ff3c4c') for i in range(2)]
    if c.get('medals'): [f.ball(at(H + fw * (2 + i * 2.6) + up * (3 - i % 2), 8. * k), 1.5, ('ffe03c', 'ff5c3c', '3cc8f0')[i]) for i in range(3)]; f.cone(at(H + fw * 5 + up * 5, 6 * k), at(H - fw * 4 - up * 1, 7 * k), 1.1, 1.1, 'ffe03c')
    if c.get('stick') and n not in (17, 18): a = H + fw * 4 + up * 1; e = {6: (-6, 10), 7: (13, 4), 14: (-7, 8), 15: (12, 6)}.get(n, (5, 6)); q = a + np.array(e, float); (f.cone(at(q, 8), at(q + np.array([4.5, 3]), 8), 1.3, 1., 'c8783c'), f.cone(at(q, 8), at(q + np.array([-1, 5.4]), 8), 1.3, 1., 'c8783c')) if n not in (7, 15) else None
def wombat(f, p, c, n):
    if n in (12, 13, 14, 15):   # rolled up
        o = np.array([0, 10]); f.ball(at(o, 0), 10, c['fur']); a = -n * .9; [f.cone(at(o + np.array([math.cos(a + i * 2.1), math.sin(a + i * 2.1)]) * 6, 5), at(o + np.array([math.cos(a + i * 2.1 + .8), math.sin(a + i * 2.1 + .8)]) * 7, 5), 2., 1.6, (c['suit'], c['fur2'], 'e0a878')[i]) for i in range(3)]; return
    H = np.array([p['hip'][0] - 3, 9.5 if n != 18 else 7]); b = .8 * (n % 2); up = np.array([0, 1.])
    for i, z in enumerate((-4, 4, -3.6, 4.6)): x = (-7, -7, 6, 6)[i] + (2.2 * math.sin(n * 1.6 + i * 2.) if 2 <= n <= 5 else 0); f.cone(at(H + np.array([x, -2]), z), at((H[0] + x, 1.8 if n != 18 else 14), z), 3.2, 2.6, c['fur2'])
    f.cone(at(H + np.array([-6, 1 + b]), 0), at(H + np.array([6, 1 + b]), 0), 8.4, 8., c['fur']); f.cone(at(H + np.array([-4, 4 + b]), 3), at(H + np.array([4, 4 + b]), 3), 6.6, 6.4, c['suit']); h = H + np.array([12 + (4 if n in (7, 9) else 0), 4 + b - (2 if n in (7, 9) else 0)]); f.ball(at(h, 0), 6.2, c['fur']); f.cone(at(h + np.array([4, -1.5]), 0), at(h + np.array([6, -1.6]), 0), 3.4, 2.8, 'e0a878'); f.ball(at(h + np.array([8.6, -.6]), 0), 1.5, '2a1830'); [f.ball(at(h + np.array([-2.4, 5]), z), 2.2, c['fur2']) for z in (-3, 3)]; f.ball(at(h + np.array([2.6, 1.8]), 5), 1.4, 'ffe03c', 1); f.ball(at(h + np.array([3.1, 1.7]), 6.1), .7, '1a1026', 1); f.cone(at(h + np.array([-2, 5.4]), 1), at(h + np.array([3, 4.6]), 1), 2.8, 2.2, c['suit'])
def croc_head(f, p, c, h, hu, hf, hs, fur, mask):
    op = 2.4 if p['mouth'] else .6; f.cone(at(h - hf * 2, 0), at(h + hf * 2, 0), 5.2, 4.6, fur); f.cone(at(h + hf * 3 + hu * (.8 + op * .3), 0), at(h + hf * 16 + hu * (.4 + op), 0), 3.4, 2., fur); f.cone(at(h + hf * 3 - hu * (2 + op * .3), 0), at(h + hf * 14.5 - hu * (2. + op * 1.1), 0), 2.6, 1.5, 'c8d87c'); [f.cone(at(h + hf * (6 + i * 2.6) - hu * .4 + hu * op * (.35 + i * .13), 2.6), at(h + hf * (6 + i * 2.6) - hu * 1.9 + hu * op * (.35 + i * .13), 2.6), .8, .3, 'fffbe8', 1) for i in range(4)]
    f.ball(at(h + hf * 1.6 + hu * 4.4, 2.4), 2.3, fur); f.ball(at(h + hf * 2.6 + hu * 4.6, 4.2), 1.3, 'ffe03c', 1); f.ball(at(h + hf * 3. + hu * 4.5, 5.2), .7, '1a1026', 1); f.ball(at(h + hf * 15.6 + hu * (2. + op), 1.4), 1.4, fur)
    if c.get('bandana'): f.cone(at(h - hf * 5 + hu * 2.4, 1.4), at(h + hf * 1 + hu * 4, 2.6), 1.6, 1.4, c['bandana'])
def koala_head(f, p, c, h, hu, hf, hs, fur, mask):
    [(f.ball(at(h + hu * 6.6 - hf * (4.6 if z < 0 else 2.6), z), 5.2, fur), f.ball(at(h + hu * 6.8 - hf * (4. if z < 0 else 1.8), z + 2.6), 3.2, 'f4d8e0')) for z in (-6, 5)]; f.ball(at(h + hf * 1.5 + hu * 1, 0), 8.6, fur); f.cone(at(h + hf * 6 + hu * 2, 2.6), at(h + hf * 7.4 - hu * 2, 2.6), 2.8, 2.4, '2a1830'); f.cone(at(h + hf * 5 - hu * 4.6, 3), at(h + hf * 8. - hu * 4., 3), 1.6, 1.2, '7a1430'); [f.cone(at(h + hf * x - hu * 3.4, 5), at(h + hf * x - hu * 6.4, 5), .9, .3, 'fffbe8', 1) for x in (4.4, 7.4)]; f.ball(at(h + hf * 3.6 + hu * 3, 7.4), 1.9, 'ff3c1c', 1); f.ball(at(h + hf * 4.1 + hu * 3, 9.), .8, 'fff68c', 1); f.cone(at(h + hf * .6 + hu * 6, 7.4), at(h + hf * 6 + hu * 3.8, 7.4), .9, .8, '2a1830')
def claws(f, n, a, d, z, near): q = np.array([-d[1], d[0]]); [f.cone(at(a + q * o + d * 2, z + 1), at(a + q * o * 1.5 + d * 7.5, z + 1), 1., .3, 'fffbe8') for o in (-2.2, 0, 2.2)]
def bill(f, p, c, h, hu, hf, hs, fur, mask):
    op = 1.5 if p['mouth'] else .3; f.ball(at(h + hf * .6, 0), 6., fur); f.cone(at(h + hf * 5 - hu * .6 + hu * op * .3, 0), at(h + hf * 13 - hu * .6 + hu * op * .6, 0), 2.6, 2.4, '3a3c54'); f.cone(at(h + hf * 5 - hu * 2.4 - hu * op * .4, 0), at(h + hf * 11.6 - hu * 2.6 - hu * op, 0), 2., 1.8, '56587a'); f.ball(at(h + hf * 3.4 + hu * 2, 4.8), 1.7, 'ffe03c', 1); f.ball(at(h + hf * 4 + hu * 1.9, 6), .8, '1a1026', 1)
    b = h + hu * 5.; f.cone(at(b - hf * 4.6, 0), at(b + hf * 4.4, 0), 2.8, 2.6, 'd8342c')   # a horseshoe magnet, worn with its ends up
    for x in (-5.6, 5.4): f.cone(at(b + hf * x, 0), at(b + hf * x * 1.12 + hu * 8, 0), 2.6, 2.5, 'd8342c'); f.cone(at(b + hf * x * 1.14 + hu * 9.6, 0), at(b + hf * x * 1.16 + hu * 12.6, 0), 2.6, 2.6, 'e8eefc')
def cape(f, p, H, C, up, fw): [f.cone(at(C - fw * 4 + up * 1, -3 + i * 2.4), at(H - fw * (11 + 2 * math.sin(i)) - up * 13, -5 + i * 2.2), 3.4, 4.6, ('8c1c5c', 'a82468', '8c1c5c')[i]) for i in range(3)]; f.cone(at(C - fw * 4 + up * 2.6, 3), at(C + fw * 4 + up * 1.6, 4), 2.2, 2., 'ffc83c')
FOES = [(emu, dict(fur='6c4a3a', fur2='4c3230', suit='5c3cc8', wing='7c54f0', leg='8c7c8c', neck='8ca4c8', face='6c5a64', beak='3a3050', hat='pot')), (emu, dict(fur='6c4a3a', fur2='4c3230', suit='2c8c4c', wing='3cc864', leg='8c7c8c', neck='8ca4c8', face='6c5a64', beak='3a3050', hat='pot', stick=1)), (wombat, dict(fur='8c6a54', fur2='6c4c44', suit='f08c1c')),
    (roo, dict(fur='5c8c3c', suit='b43c3c', front='d8e08c', gloves='5c8c3c', boots='5c8c3c', trunks='3c4c8c', sleeve='5c8c3c', skull=croc_head, bandana='ff3c4c', big=1.16, tall=1.05, arm=1.05, tip='4c7434'))]
BOSSES = [(roo, dict(fur='8c94a8', suit='8c94a8', front='d8dce8', gloves='6c7488', boots='6c7488', trunks='7c8498', skull=koala_head, extra_hand=claws, tail=0, big=1.24, tall=1., arm=1.25)), (emu, dict(fur='2a2440', fur2='1c1830', suit='2a2440', wing='3c8c4c', leg='a8a49c', neck='2c8cf0', face='38a8f8', beak='8c8478', hat='casque', medals=1, big=1.18)),
    (roo, dict(fur='7c5440', suit='3c4cb4', front='4c60d0', gloves='ffc83c', boots='ffc83c', trunks='2c3480', sleeve='3c4cb4', fore='3c4cb4', skull=bill, extra_body=cape, big=1.12, tall=1.05, tip='5c3c30', tail=.8, belt='ffc83c'))]
def sheet(rows, w, h, cx, k):
    o = np.zeros((h * len(rows), w * 20, 4), np.uint8)
    for r, (make, c) in enumerate(rows):
        for n, p in enumerate(FRAMES): f = Fig(w, h, cx, k * c.get('scale', 1.)); make(f, p, c, n); o[r * h:(r + 1) * h, n * w:(n + 1) * w] = f.out()
    return o
if __name__ == '__main__':
    A = sheet([(roo, c) for c in ROOS], 80, 72, 36, 1.); B = sheet(FOES, 80, 72, 36, 1.); C = sheet(BOSSES, 128, 112, 58, 1.55); [Image.fromarray(a).save(os.path.join(OUT, n + '.png')) for a, n in ((A, 'roos'), (B, 'foes'), (C, 'bosses'))]; print('ROOS', A.shape, B.shape, C.shape)
    if '--look' in sys.argv:
        to = sys.argv[sys.argv.index('--look') + 1]; bg = np.array([96, 120, 150]); f = lambda a: Image.fromarray((a[..., :3] * (a[..., 3:] / 255.) + bg * (1 - a[..., 3:] / 255.)).astype(np.uint8)); f(A).save(to + '_roos.png'); f(B).save(to + '_foes.png'); f(C).save(to + '_bosses.png')
