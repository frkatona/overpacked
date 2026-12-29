import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from stage import *
# Sixteen colours, 320 by 180. A lost-property office on a mountain line, at night. Everything here is this game's own.
HERO1, HERO2 = -58, -34; sc = begin(); PALETTE = ['0b0a14', '15172b', '1d2c44', '24485a', '3a7276', '78ab9b', 'c8dcb9', '331326', '661f38', 'a4383d', 'd8703b', 'f0b254', 'fbe9ab', '57382a', '8b6849', '57506c']; PAL_ = np.array([[int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)] for h in PALETTE]); w, h = 320, 180; rng = np.random.default_rng(12); cv = np.zeros((h, w), int)
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + 1 / 32; B = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]; Y, X = np.mgrid[0:h, 0:w]
def fade(mask, t, cols): i = np.clip(t, 0, .999) * (len(cols) - 1); k = i.astype(int); j = np.minimum(k + (i - k > B), len(cols) - 1); cv[mask] = np.array(cols)[j][mask]
fade(Y < 130, Y / 128, [0, 1, 1, 2, 3, 4]); 
for _ in range(60): cv[rng.integers(0, 60), rng.integers(0, w)] = rng.choice([4, 5, 15])
m = (X - 284) ** 2 + (Y - 41) ** 2; cv[(m < 700) & (B > .8)] = 4; cv[m < 361] = 6; cv[(m < 361) & ((X - 291) ** 2 + (Y - 38) ** 2 > 330)] = 5
for x, y, r in ((277, 35, 3), (288, 48, 4), (280, 50, 2)): cv[(X - x) ** 2 + (Y - y) ** 2 < r * r] = 5
def fir(x, base, tall, c, lit=None):
    for i in range(tall):
        y = base - tall + i; ww = int((i % max(4, tall // 6)) * .42 + i * .19) + (1 if i > 2 else 0)
        if 0 <= y < h: a, b = max(0, x - ww), min(w, x + ww + 1); cv[y, a:b] = c; 
        if lit is not None and 0 <= y < h and ww > 1 and i % 3 == 0 and x + ww < w: cv[y, max(0, x + ww - 1):min(w, x + ww + 1)] = lit
for x in range(-4, w + 6, 5): fir(x + rng.integers(-2, 3), 104 + int(9 * math.sin(x * .025)), rng.integers(24, 42), 2)
fade((Y > 84) & (Y < 112) & (np.sin(X * .045 + 1) * 5 + 97 < Y), (Y - 84) / 26., [3, 4, 5, 4])
for x in range(-4, w + 8, 9): fir(x + rng.integers(-3, 4), 122 + rng.integers(-2, 3), rng.integers(42, 66), 1, 3)
fade((Y > 108) & (Y < 134) & (np.sin(X * .06) * 3 + 118 < Y), (Y - 110) / 24., [2, 3, 4, 3])
for x in (-2, 12, 30, 300, 316): fir(x, 140, rng.integers(84, 112), 0, 2)
def rect(x, y, a, b, c): cv[max(0, y):y + b, max(0, x):x + a] = c
F5 = {c: v.split() for c, v in dict(A='01110 10001 11111 10001 10001', B='11110 10001 11110 10001 11110', C='01111 10000 10000 10000 01111', D='11110 10001 10001 10001 11110', E='11111 10000 11110 10000 11111', F='11111 10000 11110 10000 10000', G='01111 10000 10011 10001 01111', H='10001 10001 11111 10001 10001', I='11111 00100 00100 00100 11111', K='10001 10010 11100 10010 10001', L='10000 10000 10000 10000 11111', M='10001 11011 10101 10001 10001', N='10001 11001 10101 10011 10001', O='01110 10001 10001 10001 01110', P='11110 10001 11110 10000 10000', R='11110 10001 11110 10010 10001', S='01111 10000 01110 00001 11110', T='11111 00100 00100 00100 00100', U='10001 10001 10001 10001 01110', V='10001 10001 10001 01010 00100', W='10001 10001 10101 11011 10001', Y='10001 01010 00100 00100 00100').items()}; F5.update({' ': ['00000'] * 5, '.': '00000 00000 00000 00000 00100'.split(), '?': '01110 10001 00110 00000 00100'.split(), '3': '11110 00001 01110 00001 11110'.split()})
def write(t, x, y, c, shade=None):
    for ch in t:
        for r, row in enumerate(F5[ch]):
            for q, b in enumerate(row):
                if b == '1':
                    if shade is not None: cv[y + r + 1, x + q + 1] = shade
                    cv[y + r, x + q] = c
        x += 6
# The office, with one window lit wrong
rect(92, 72, 128, 64, 13); [rect(92, y, 128, 1, 7) for y in range(76, 136, 5)]; rect(86, 66, 140, 7, 7); rect(90, 62, 132, 4, 8); [rect(x, 62, 1, 11, 7) for x in range(96, 222, 8)]
rect(108, 50, 96, 14, 0); rect(110, 52, 92, 10, 8); write('LOST PROPERTY', 118, 54, 11, 7); [rect(x, 64, 1, 3, 0) for x in (116, 196)]
for x, c, d in ((100, 11, 12), (124, 11, 12), (192, 9, 10)): rect(x - 1, 83, 20, 26, 0); rect(x, 84, 18, 24, c); rect(x + 1, 85, 16, 11, d); rect(x + 8, 84, 1, 24, 0); rect(x, 96, 18, 1, 0)
rect(197, 98, 7, 10, 0); rect(198, 94, 5, 5, 0); rect(196, 92, 9, 2, 0)   # somebody in it
rect(154, 86, 26, 50, 0); rect(156, 88, 22, 48, 1); fade((X >= 156) & (X < 178) & (Y >= 100) & (Y < 136), (Y - 96) / 44., [1, 7, 8, 9]); rect(158, 92, 18, 1, 9)
# The platform, wet with light
fade(Y >= 134, (Y - 134) / 50., [15, 13, 7, 0]); [rect(0, y, w, 1, 7 if y > 140 else 13) for y in (134, 139, 146, 155, 167)]; 
for x0 in range(-40, 360, 26):
    for y in range(134, 180):
        x = int(160 + (x0 - 160) * (1 + (y - 134) / 46))
        if 0 <= x < w: cv[y, x] = 7
for x, ww, c in ((109, 20, 11), (133, 20, 11), (201, 18, 9), (270, 20, 6)):
    k = (np.abs(X - x - (X - 160) * 0) < ww * .4 + (Y - 134) * .3) & (Y > 135) & (Y < 172); cv[k & (B < .62 - (Y - 134) / 70.)] = c
rect(258, 78, 26, 58, 0); rect(260, 86, 22, 48, 5); rect(262, 88, 18, 44, 6); rect(260, 80, 22, 5, 3); rect(270, 88, 1, 44, 3); rect(260, 108, 22, 1, 3); rect(264, 96, 5, 9, 0); rect(265, 97, 3, 3, 11); [rect(267 + i % 2, 105 + i, 1, 1, 0) for i in range(12)]   # a telephone, off the hook
for x, y in ((250, 84), (290, 92), (255, 74), (293, 76), (247, 99)): rect(x, y, 2, 1, 12); rect(x + 1, y - 1, 1, 1, 6)
[rect(x, 60, 2, 76, 0) for x in (46,)]; rect(36, 64, 22, 1, 0); rect(38, 70, 18, 1, 0); [cv.__setitem__((min(179, 64 + int(((x - 46) / 46.) ** 2 * 9)), x), 0) for x in range(0, 92)]
# Sprites from the game's models
sc.eevee.use_raytracing = False; world('3a5570', 'c8d8e8', .8); light('SUN', (-6, 10, 10), (0, 0, 0), 4.2, 'ffe2b0', 1); light('SUN', (8, 4, 4), (0, 0, 0), 1.6, '58a0b0', 1)
def sprite(o, size, foot, high, yaw=0):
    for q in sc.objects:
        if q.type in ('MESH', 'EMPTY'): q.hide_render = q not in family(o)
    camera((0, 20, high / 2 + 1.6), (0, 0, high / 2), 40, high * 1.12); a = render('sprite', view='Standard', clearfilm=True, size=(size[0] * 6, size[1] * 6)); a = a.reshape(size[1], 6, size[0], 6, 4).mean((1, 3)); on = a[..., 3] > .45; rgb = np.clip(a[..., :3] / np.maximum(a[..., 3:], .01), 0, 1) ** 1.05; rgb = (rgb - .5) * 1.25 + .5
    d = ((rgb[:, :, None] - PAL_[None, None]) ** 2 * np.array([.35, .5, .3])).sum(-1); q = d.argmin(-1); x0, y0 = foot[0] - size[0] // 2, foot[1] - size[1]
    rim = np.zeros_like(on); [np.logical_or(rim, np.roll(np.roll(on, dy, 0), dx, 1), out=rim) for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0))]
    for y in range(size[1]):
        for x in range(size[0]):
            if 0 <= y0 + y < h and 0 <= x0 + x < w and (on[y, x] or rim[y, x]): cv[y0 + y, x0 + x] = q[y, x] if on[y, x] else 0
sprite(put_in('Wardrobe', yaw=24, open_=0), (66, 66), (52, 150), 5.0); sprite(put_in('Snapcase', yaw=50, open_=.9), (30, 30), (104, 158), 1.7); sprite(put_in('Duffel', yaw=58), (34, 30), (84, 170), 1.7); sprite(hero((0, 0, 0), HERO1, 1, 'ready', 'porter', 'compass', 'd8703b'), (46, 46), (160, 163), 2.05); sprite(hero((0, 0, 0), HERO2, 1, 'ready', 'ember', 'lid', '3a7276'), (46, 46), (196, 171), 2.05)
rect(8, 8, 70, 17, 0); [rect(8 + i * 9 + 4, 12, 6, 8, 9 if i < 5 else 7) or rect(8 + i * 9 + 6, 11, 2, 2, 12 if i < 5 else 15) for i in range(7)]; rect(262, 8, 50, 11, 0); write('NIGHT 3', 267, 11, 11)
rect(58, 147, 0, 0, 0); a = PAL_[cv]; box = (44, 20, 232, 0)
def dialog(lines, x, y, ww): rect(x, y, ww, 10 + 9 * len(lines), 12); rect(x + 1, y + 1, ww - 2, 8 + 9 * len(lines), 0); [write(t, x + 7, y + 6 + 9 * i, 12) for i, t in enumerate(lines)]; rect(x + ww - 9, y + 3 + 9 * len(lines), 4, 2, 10)
dialog(['SOMEBODY PACKED THIS BAG.', 'NOBODY HERE REMEMBERS WHO.'], 84, 8, 172)
a = np.repeat(np.repeat(PAL_[cv], 5, 0), 5, 1); finish(a, '2_8bit_small_town_mystery')
