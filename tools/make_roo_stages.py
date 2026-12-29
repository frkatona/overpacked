"""Python with numpy and pillow: python tools/make_roo_stages.py   Where THE UNPOUCHABLES fight: a main street at sundown, a cannery at night, and the inside of the Magnate's refrigerator; and the title.
Each stage is a strip 1280 wide to walk along and a far one 640 wide behind it, which moves less. The floor is the lower part, from 118 down. Writes models/roo/stage*.png, far*.png and title.png."""
import numpy as np, math, os, random, sys
from PIL import Image, ImageDraw, ImageFont
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT = os.path.join(ROOT, 'models', 'roo'); r = random.Random(6); FLOOR = 118
B4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.
rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)); F = lambda s: ImageFont.truetype('C:/Windows/Fonts/ariblk.ttf', s)
def bands(w, h, cols, bend=1.):
    y, x = np.mgrid[0:h, 0:w]; f = (y / h) ** bend * (len(cols) - 1); i = np.clip((f + B4[y % 4, x % 4] - .5).round().astype(int), 0, len(cols) - 1); return Image.fromarray(np.array([rgb(c) for c in cols], np.uint8)[i])
class Pic:
    def __init__(s, w, h, im=None): s.im = im or Image.new('RGBA', (w, h), (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.im); s.d.fontmode = '1'
    def box(s, x, y, w, h, c, line=None): s.d.rectangle((x, y, x + w - 1, y + h - 1), rgb(c) + (255,), rgb(line) + (255,) if line else None)
    def poly(s, p, c, line=None): s.d.polygon(p, rgb(c) + (255,), rgb(line) + (255,) if line else None)
    def ell(s, x, y, a, b, c, line=None): s.d.ellipse((x - a, y - b, x + a, y + b), rgb(c) + (255,), rgb(line) + (255,) if line else None)
    def line(s, p, c, w=1): s.d.line(p, rgb(c) + (255,), w)
    def words(s, x, y, t, size, c, line=None, mid=True):
        f = F(size); w = s.d.textlength(t, f); x = x - w / 2 if mid else x
        if line: [s.d.text((x + a, y + b), t, rgb(line) + (255,), f) for a in (-1, 0, 1) for b in (-1, 0, 1, 2)]
        s.d.text((x, y), t, rgb(c) + (255,), f)
    def lit(s, x, y, w, h, c0, c1):   # a panel, light at the top and left
        s.box(x, y, w, h, c0); s.line((x, y, x + w - 1, y), c1); s.line((x, y, x, y + h - 1), c1)
    def grain(s, x, y, w, h, much, by):
        a = np.array(s.im); q = a[y:y + h, x:x + w]; g = np.random.default_rng(x * 7 + y).random(q.shape[:2]); m = (g < much) & (q[..., 3] > 0); q[m, :3] = np.clip(q[m, :3].astype(int) + by, 0, 255); s.im = Image.fromarray(a); s.d = ImageDraw.Draw(s.im); s.d.fontmode = '1'
    def save(s, n): s.im.save(os.path.join(OUT, n + '.png'))
def ground(p, w, cols, seams, step):
    """A floor that comes towards you: its seams fan out, and its rows get wider."""
    g = bands(w, 200 - FLOOR, cols).convert('RGBA'); p.im.paste(g, (0, FLOOR)); p.d = ImageDraw.Draw(p.im); p.d.fontmode = '1'; y = 0; h = 5.
    while y < 82: p.line((0, FLOOR + y, w, FLOOR + y), seams); y += h; h *= 1.32
    for x in range(-200, w + 200, step): p.line((x, FLOOR, x + (-46 if (x // step) % 1 == 0 else -46), 200), seams)
# One: Main Street, Wallaby Flats ---------------------------------------------------------------------------------------------------------
p = Pic(640, 130, bands(640, 130, ['3a1a5c', '6a2470', 'a83070', 'e85060', 'ff8a4c', 'ffc45c', 'ffe88c'], .9).convert('RGBA')); p.ell(420, 92, 34, 34, 'fff4b0'); [p.box(384, 78 + i * 9, 74, 1 + i, 'ff9a50') for i in range(5)]
for c, y0, amp, k in (('8c2c68', 96, 16, 1.7), ('5c1e58', 106, 10, 3.1)):
    pts = [(0, 130)]; x = 0; y = y0
    while x < 650: w = r.randint(18, 52); pts += [(x, y), (x + w * .8, y)]; x += w; y = y0 + r.choice((-1, 0, 0, 1)) * amp * r.random()
    p.poly(pts + [(650, 130)], c)
[p.poly([(x, 38 + i * 9), (x + w, 34 + i * 9), (x + w * 1.5, 38 + i * 9), (x + w, 41 + i * 9)], 'ff9c78') for i, (x, w) in enumerate(((40, 60), (240, 40), (520, 70), (130, 50)))]; p.save('far1')
p = Pic(1280, 200); x = -10; names = ['WALLABY FLATS', 'PIES', 'GENERAL STORE', 'BOTTLES', 'MILK BAR', 'HATS', 'LAST PETROL', 'BANK', 'TELEGRAPH', 'EMU & SONS']
hues = [('8c4c3c', 'b86c4c', 'e09c64'), ('4c6c5c', '6c947c', '9cc4a0'), ('7c3c5c', 'a8587c', 'd888a0'), ('4c5488', '6c78b0', '98a8d8'), ('9c6c2c', 'c89444', 'f0c46c')]
for i, n in enumerate(names):
    w = r.randint(112, 142); h = r.randint(62, 84); d, m, l = hues[i % 5]; y = FLOOR - h; p.lit(x, y, w, h, m, l); [p.line((x, y + k, x + w, y + k), d) for k in range(5, h, 5)]; f = r.randint(0, 2)
    if f == 0: p.poly([(x, y), (x + w * .2, y - 14), (x + w * .8, y - 14), (x + w, y)], m, '2a1030')
    elif f == 1: p.box(x - 2, y - 7, w + 4, 8, l, '2a1030'); [p.box(x + 4 + k * 12, y - 11, 6, 5, l) for k in range(w // 12)]
    else: p.box(x, y - 16, w, 17, m, '2a1030')
    p.box(x + 12, y - 2, w - 24, 17, '2a1030'); p.box(x + 13, y - 1, w - 26, 15, 'f4dca0'); p.words(x + w / 2, y - 3, n, 11 if len(n) < 11 else 9, '8c1c3c')
    a = FLOOR - 38; p.poly([(x - 3, a), (x + w + 3, a), (x + w + 9, a + 10), (x - 9, a + 10)], l, '2a1030'); [p.poly([(x - 3 + k, a), (x + 5 + k, a), (x + 4 + k * 1.05, a + 10), (x - 9 + k * 1.05, a + 10)], 'd83c4c') for k in range(0, w, 18)]
    dx = x + r.randint(14, w - 40); p.box(dx, FLOOR - 27, 18, 27, '2a1030'); p.box(dx + 2, FLOOR - 25, 14, 25, d); p.box(dx + 4, FLOOR - 22, 10, 10, 'ffd45c' if i % 3 else '4a2458'); p.box(dx + 12, FLOOR - 11, 2, 2, 'ffe88c')
    for q in ([dx - 40, dx + 24] if dx - 44 > x else [dx + 24, dx + 58]):
        if q + 28 < x + w: p.box(q, FLOOR - 26, 27, 17, '2a1030'); p.box(q + 2, FLOOR - 24, 23, 13, 'ffc84c'); p.line((q + 13, FLOOR - 24, q + 13, FLOOR - 12), '2a1030'); p.box(q + 3, FLOOR - 23, 8, 2, 'fff4b0'); r.random() < .4 and (p.ell(q + 18, FLOOR - 15, 4, 4, '3a1a4c'), p.poly([(q + 16, FLOOR - 18), (q + 15, FLOOR - 24), (q + 18, FLOOR - 18)], '3a1a4c'))
    [p.box(q, a + 10, 3, 28, d, '2a1030') for q in (x + 2, x + w - 6)]; x += w - 1
    if x > 1290: break
p.grain(0, 0, 1280, FLOOR, .05, -22); ground(p, 1280, ['c87848', 'b86440', 'a45038', '8c3c34', '702c34'], 'a85a3c', 64); p.box(0, FLOOR, 1280, 6, 'd8a070'); p.line((0, FLOOR + 6, 1280, FLOOR + 6), '5c2430'); p.grain(0, FLOOR + 7, 1280, 74, .06, 24); p.grain(0, FLOOR + 7, 1280, 74, .07, -26)
for x in (150, 430, 700, 980, 1200): p.box(x, 30, 4, 92, '3a1a3c', '2a1030'); p.box(x - 14, 36, 32, 3, '3a1a3c'); p.box(x - 10, 44, 24, 3, '3a1a3c')
[p.line([(x0 + k * (x1 - x0) / 12, 36 + 9 * math.sin(math.pi * k / 12)) for k in range(13)], '2a1030') for x0, x1 in ((0, 150), (150, 430), (430, 700), (700, 980), (980, 1200), (1200, 1290))]
for x, y, a in ((90, 176, 12), (560, 150, 9), (860, 184, 14), (1120, 160, 10)): p.ell(x, y, a, a * .28, '7c3434'); p.ell(x, y - 1, a - 2, a * .2, '8c4438')
p.save('stage1')
# Two: the cannery, at night ---------------------------------------------------------------------------------------------------------
p = Pic(640, 130, bands(640, 130, ['0c1430', '14204a', '1c3060', '244878']).convert('RGBA'))
for x in range(0, 640, 80): p.box(x + 8, 14, 60, 70, '0a1024'); p.box(x + 10, 16, 56, 66, '2c5c98' if x % 160 else '244c84'); [p.line((x + 10, 16 + k * 17, x + 66, 16 + k * 17), '0a1024') for k in range(5)]; [p.line((x + 10 + k * 14, 16, x + 10 + k * 14, 82), '0a1024') for k in range(5)]
p.ell(200, 40, 13, 13, 'e8f4ff'); [p.box(0, y, 640, 6, c) or p.line((0, y + 1, 640, y + 1), l) for y, c, l in ((92, '3c4464', '6c7ca8'), (104, '7c3c3c', 'b86454'), (112, '2c3450', '4c5880'))]; [p.box(x, 88, 8, 34, '4c5880', '0a1024') for x in range(20, 640, 96)]; p.save('far2')
p = Pic(1280, 200)
for i, x in enumerate(range(20, 1280, 210)):
    if i % 2 == 0: p.lit(x, 40, 70, 78, '3c5c54', '6c9c84'); p.ell(x + 35, 41, 35, 9, '5c8474', '101c24'); p.ell(x + 35, 41, 30, 6, '7cff6c'); [p.ell(x + 20 + k * 9, 40 - (k % 2) * 3, 3, 3, 'd0ffb0') for k in range(4)]; [p.line((x, 58 + k * 18, x + 69, 58 + k * 18), '24403c') for k in range(4)]; p.box(x + 12, 66, 46, 22, '101c24'); p.box(x + 13, 67, 44, 20, 'f4dca0'); p.words(x + 35, 65, 'SOUP', 12, 'd8342c')
    else: p.lit(x, 24, 58, 94, '5c4c7c', '8c78b8'); p.box(x + 8, 34, 42, 24, '101c24'); [p.box(x + 11 + k * 10, 37, 7, 18, ('ff5c3c', 'ffd43c', '3cf08c', '3cc8f0')[k]) for k in range(4)]; [p.ell(x + 14 + k * 15, 74, 5, 5, 'e8e4f4', '101c24') or p.line((x + 14 + k * 15, 74, x + 14 + k * 15 + (k - 1) * 3, 70), 'd8342c') for k in range(3)]; p.box(x + 10, 88, 38, 30, '3c3058', '101c24')
p.box(0, 96, 1280, 5, '101c24'); p.box(0, 97, 1280, 2, '8c98b8'); [p.box(x, 100, 5, 18, '4c5880', '101c24') for x in range(8, 1280, 46)]; p.box(0, 90, 1280, 7, '3a3f5c'); [p.box(x, 91, 9, 4, '5c6488') for x in range(0, 1280, 14)]
for x in range(6, 1280, 27): k = r.random(); k < .82 and (p.box(x, 74, 15, 16, '101c24'), p.box(x + 1, 75, 13, 14, 'c8d4e8'), p.box(x + 1, 78, 13, 8, ('d8342c', '2c8c4c', 'f0b41c')[int(k * 9) % 3]), p.box(x + 3, 75, 2, 14, 'f4f8ff'))
ground(p, 1280, ['4c5474', '3c4464', '303854', '242c44'], '1c2238', 40); [p.poly([(x, FLOOR), (x + 8, FLOOR), (x + 2, FLOOR + 7), (x - 6, FLOOR + 7)], 'ffc83c') for x in range(0, 1290, 16)]; p.line((0, FLOOR + 7, 1280, FLOOR + 7), '101c24'); p.grain(0, FLOOR + 8, 1280, 74, .05, 26)
for x, y, a in ((220, 164, 24), (640, 182, 30), (1010, 156, 20)): p.ell(x, y, a, a * .3, '3c8c4c'); p.ell(x - 3, y - 1, a * .7, a * .2, '7cff6c')
p.save('stage2')
# Three: inside the refrigerator ---------------------------------------------------------------------------------------------------------
p = Pic(640, 130, bands(640, 130, ['f4fcff', 'd4f0fc', 'a8dcf4', '78bce4', '5494cc'], 1.2).convert('RGBA')); [p.box(0, y, 640, 4, 'e8f8ff') or p.line((0, y + 4, 640, y + 4), '5494cc') for y in (30, 84)]
for x in range(10, 640, 90): k = (x // 90) % 4; k == 0 and (p.box(x, 46, 26, 38, 'ffffff', '78a4cc'), p.box(x + 7, 34, 12, 13, 'ffffff', '78a4cc'), p.box(x + 5, 31, 16, 5, 'd83c4c'), p.box(x + 1, 58, 24, 12, '4c8cd8')); k == 1 and [p.ell(x + 8 + i * 13, 77, 6, 8, 'fff4e0', 'c8a884') for i in range(4)]; k == 2 and (p.poly([(x, 84), (x + 52, 84), (x + 52, 62), (x, 78)], 'ffd43c', 'b87c1c'), [p.ell(x + 20 + i * 11, 78 - i * 3, 3, 2, 'd89c1c') for i in range(3)]); k == 3 and (p.box(x, 50, 34, 34, '8cd45c', '3c7c2c'), p.box(x + 2, 46, 30, 6, 'd8342c'), p.words(x + 17, 58, 'JAM', 9, 'ffffff', '3c7c2c'))
[p.box(x, 8, 12, 14, 'ffffff', 'a8dcf4') for x in range(30, 640, 120)]; p.save('far3')
p = Pic(1280, 200)
for i, x in enumerate(range(-20, 1280, 190)):
    if i % 3 == 0: p.lit(x, 36, 64, 82, 'd4ecf8', 'ffffff'); p.box(x, 60, 64, 34, 'd83c4c'); p.words(x + 32, 62, 'MILK', 17, 'ffffff', '8c1c3c'); p.poly([(x, 36), (x + 32, 18), (x + 64, 36)], 'e8f8ff', '78a4cc'); p.words(x + 32, 82, 'EXPIRED', 8, 'fff4b0')
    elif i % 3 == 1: p.ell(x + 36, 84, 40, 34, 'ffdc4c', 'b87c1c'); p.poly([(x + 36, 84), (x + 78, 66), (x + 78, 100)], 'fff0a0', 'b87c1c'); [p.ell(x + 14 + (k * 17) % 40, 68 + (k * 11) % 34, 4, 3, 'd89c1c') for k in range(5)]
    else: p.lit(x, 50, 54, 68, '7cc468', 'b0e89c'); p.box(x - 2, 42, 58, 10, '3c8c3c', '245c24'); [p.ell(x + 12 + (k % 3) * 15, 66 + (k // 3) * 17, 7, 7, 'a8e07c', '4c8c3c') for k in range(9)]; p.words(x + 27, 72, 'PICKLES', 9, 'ffffff', '245c24')
for x in (120, 480, 830, 1130):   # magnets, as the Magnate likes them
    p.d.arc((x, 60, x + 44, 104), 180, 360, rgb('d8342c') + (255,), 11); p.box(x, 82, 11, 22, 'd8342c'); p.box(x + 34, 82, 11, 22, 'd8342c'); p.box(x, 104, 11, 12, 'f4f8ff', '5c6c8c'); p.box(x + 34, 104, 11, 12, 'f4f8ff', '5c6c8c')
[p.poly([(x, 0), (x + 9, 0), (x + 4 + r.randint(-1, 1), r.randint(10, 32))], 'e8f8ff', 'a8dcf4') for x in range(0, 1280, 13)]
ground(p, 1280, ['e4f6ff', 'c4e6f8', 'a0d0f0', '80b4e0', '6494cc'], '90c4e8', 80); p.box(0, FLOOR, 1280, 3, 'ffffff'); p.grain(0, FLOOR + 4, 1280, 78, .03, 40)
[p.line((x, FLOOR + 6 + (x * 7) % 60, x + 26, FLOOR + 6 + (x * 7) % 60 - 5), 'ffffff') for x in range(10, 1280, 57)]; p.poly([(1206, 118), (1206, 60), (1218, 40), (1262, 40), (1274, 60), (1274, 118)], 'ffe88c', 'b87c1c'); p.box(1216, 78, 48, 40, 'd8342c', '8c1c3c'); p.words(1240, 48, 'M', 22, 'd8342c', '8c1c3c'); p.save('stage3')
# The title ---------------------------------------------------------------------------------------------------------
im = bands(320, 200, ['14083c', '2c0c5c', '6c1470', 'c82c60', 'ff6c3c', 'ffc03c']).convert('RGBA'); p = Pic(320, 200, im)
for i in range(28): a = i * math.tau / 28; i % 2 and p.poly([(160, 96), (160 + 320 * math.cos(a), 96 + 320 * math.sin(a)), (160 + 320 * math.cos(a + math.tau / 28), 96 + 320 * math.sin(a + math.tau / 28))], 'ff944c' if i % 4 == 1 else 'e84c50')
sh = Image.open(os.path.join(OUT, 'roos.png'))
def put(row, n, x, y, k=1, flip=False): c = sh.crop((n * 80, row * 72, n * 80 + 80, row * 72 + 72)); c = c.transpose(Image.FLIP_LEFT_RIGHT) if flip else c; c = c.resize((80 * k, 72 * k), Image.NEAREST); p.im.paste(c, (x, y), c); p.d = ImageDraw.Draw(p.im); p.d.fontmode = '1'
bo = Image.open(os.path.join(OUT, 'bosses.png')).crop((15 * 128, 224, 16 * 128, 336)).resize((256, 224), Image.NEAREST); dark = np.array(bo); dark[..., :3] = (dark[..., :3] * .32 + np.array([40, 6, 60])).astype(np.uint8); bo = Image.fromarray(dark); p.im.paste(bo, (36, -26), bo); p.d = ImageDraw.Draw(p.im); p.d.fontmode = '1'
put(5, 13, 0, 88); put(3, 9, 210, 76, 1, True); put(2, 15, 34, 96); put(4, 11, 238, 104, 1, True); put(1, 13, 176, 98); put(0, 15, 96, 96)
for dy, c in ((4, '14083c'), (3, '14083c'), (0, 'ffe03c')):
    w = 0
    for q, ch in enumerate('UNPOUCHABLES'): f = F(34 if q in (0, 11) else 30); cw = p.d.textlength(ch, f); y = 40 + 5 * math.sin(q / 11 * math.pi) * -1; [p.d.text((8 + w + a, y + dy + b), ch, rgb('14083c') + (255,), f) for a in (-2, 0, 2) for b in (-1, 1)] if dy else [p.d.text((8 + w, y + b), ch, rgb(cc) + (255,), f) for b, cc in ((0, 'd8342c'), (-1, 'ff8c3c'), (-3, 'ffe88c'))]; w += cw - .2
p.words(160, 22, 'THE', 15, 'ffffff', '14083c'); p.words(160, 78, 'SIX HEROES.  ONE POUCH EACH.', 11, 'ffffff', '14083c'); p.words(160, 183, '(C) 1961 DEACON AMUSEMENTS, TOPEKA', 8, 'ffe88c', '14083c'); p.save('title')
if '--look' in sys.argv:
    to = sys.argv[sys.argv.index('--look') + 1]; o = Image.new('RGB', (1280, 860))
    for i in (1, 2, 3): f = Image.open(OUT + '/far%d.png' % i); o.paste(f, (0, (i - 1) * 215)); o.paste(f, (640, (i - 1) * 215)); q = Image.open(OUT + '/stage%d.png' % i); o.paste(q, (0, (i - 1) * 215), q)
    o.paste(p.im, (0, 650)); o.save(to)
print('STAGES done')
