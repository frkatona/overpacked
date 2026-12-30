"""blender -b --factory-startup --python tools/make_models.py   Writes models/hero, monsters, gear and props .glb, and a picture of every item in icons/."""
import sys, os, re; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from lib import *
import numpy as np
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); random.seed(5)
def out(n): return os.path.join(ROOT, 'models', n + '.glb')
# The traveller -------------------------------------------------------------------
def hero():
    clear(); root = empty('Hero'); hips = empty('Hips', (0, 0, .5), root)
    s = Shape(); s.cyl(.25, .46, (0, 0, .72), 'Tint', r2=.2, bevel=.06); s.cyl(.285, .13, (0, 0, .53), 'Tint', r2=.25, bevel=.03); s.cyl(.262, .07, (0, 0, .62), 'leatherdark', bevel=.02); s.box((.13, .06, .1), (0, .26, .62), 'brass', .02)
    s.box((.36, .12, .26), (0, .15, .82), 'steel', .05, (-8, 0, 0), (1.05, 1)); s.box((.05, .04, .2), (0, .225, .82), 'brass', .015, (-8, 0, 0)); s.ring(.15, .055, (0, 0, .96), 'cream', seg=16)
    for x in (-1, 1): s.box((.06, .34, .05), (x * .14, 0, .95), 'leatherdark', .02); s.box((.06, .05, .34), (x * .15, .2, .8), 'leatherdark', .02)
    s.box((.5, .3, .54), (0, -.33, .78), 'leather', .09, top=(.9, .9)); s.box((.52, .33, .15), (0, -.33, 1.02), 'leatherdark', .06); s.box((.34, .1, .24), (0, -.51, .67), 'mustard', .05); s.box((.3, .04, .07), (0, -.56, .75), 'leatherdark', .02); s.box((.06, .05, .08), (0, -.585, .71), 'brass', .015)
    for x in (-1, 1): s.box((.1, .22, .28), (x * .29, -.33, .68), 'leatherdark', .045); s.box((.04, .32, .5), (x * .15, -.345, .81), 'cream', .012)
    s.cyl(.115, .62, (0, -.33, 1.19), 'teal', rot=(0, 90, 0), bevel=.03); s.cyl(.125, .05, (-.17, -.33, 1.19), 'cream', rot=(0, 90, 0)); s.cyl(.125, .05, (.17, -.33, 1.19), 'cream', rot=(0, 90, 0)); s.cyl(.06, .635, (0, -.33, 1.19), 'tealdark', rot=(0, 90, 0), bevel=.01)
    torso = s.at('Torso', (0, 0, .55), hips)
    s = Shape(); s.lathe([(.001, 1.0), (.17, 1.0), (.245, 1.05), (.262, 1.2), (.25, 1.36), (.18, 1.47), (.08, 1.52), (.001, 1.53)], (0, 0, 0), 'steel'); s.ring(.262, .025, (0, 0, 1.13), 'steeldark', seg=28); s.ring(.262, .022, (0, 0, 1.32), 'brass', seg=28)
    s.box((.36, .12, .1), (0, .2, 1.225), 'black', .035); s.box((.055, .09, .34), (0, .232, 1.19), 'brass', .02)
    for x in (-1, 1): s.ball(.037, (x * .092, .252, 1.225), 'eye', (1, .5, 1.25), seg=10); s.cyl(.05, .05, (x * .262, 0, 1.225), 'brass', rot=(0, 90, 0), seg=12)
    n = s.at('Head', (0, 0, 1.0), torso)
    for i, (p, balls) in enumerate((((.05, 1.5), ((.06, 1.57, .06), (-.03, 1.61, .085))), ((-.07, 1.61), ((-.14, 1.6, .1),)), ((-.2, 1.58), ((-.25, 1.53, .1),)), ((-.3, 1.48), ((-.33, 1.42, .08), (-.37, 1.31, .055))))):   # the plume
        s = Shape(); [s.ball(r, (0, y, z), 'Tint', (.62, 1.15, 1), seg=12) for y, z, r in balls]; n = s.at('SpPlume_h_%d' % i, (0, *p), n)
    chain('Scarf', 'h', [(-.17, -.1, .98), (-.27, -.2, .88), (-.33, -.3, .74), (-.37, -.4, .6)], torso, 'scarf', .13, .035)
    tag = lambda s, b: (s.box((.13, .03, .19), (b[0], b[1], b[2] - .09), 'cream', .01), s.ball(.022, (b[0], b[1] + .015, b[2] - .03), 'red', seg=6)); chain('Tag', 'h', [(.29, -.5, .98), (.32, -.54, .9), (.33, -.55, .8)], torso, 'red', .02, .02, end=tag)
    chain('Cup', 'h', [(-.33, -.44, .8), (-.36, -.47, .7)], torso, 'leatherdark', .03, .02, end=lambda s, b: (s.cyl(.085, .12, (b[0], b[1], b[2] - .06), 'steel', r2=.075, seg=12, bevel=.01), s.ring(.04, .013, (b[0] - .1, b[1], b[2] - .06), 'steel', (90, 0, 0), 10, 5)))
    [chain('Strap', 'h%d' % i, [(x, -.46, 1.14), (x * 1.1, -.5, 1.0), (x * 1.15, -.5, .86)], torso, 'cream', .045, .02) for i, x in enumerate((-.17, .17))]
    for n, x in (('L', -1), ('R', 1)):
        s = Shape(); s.ball(.115, (x * .3, 0, .89), 'steel', (1, 1.05, .9)); s.ring(.1, .018, (x * .31, 0, .85), 'brass', seg=16); s.cyl(.062, .26, (x * .33, 0, .75), 'Tint', bevel=.02, seg=12); s.cyl(.08, .1, (x * .335, 0, .62), 'leatherdark', r2=.07, bevel=.02, seg=12); s.ball(.085, (x * .335, .01, .55), 'leather', (1, 1.1, 1), seg=12)
        arm = s.at('Arm' + n, (x * .29, 0, .88), torso); empty('Hand' + n, (x * .335, .03, .545), arm)
        s = Shape(); s.cyl(.085, .26, (x * .125, 0, .39), 'navy', r2=.1, bevel=.02, seg=12); s.cyl(.1, .17, (x * .125, 0, .17), 'leatherdark', r2=.088, bevel=.02, seg=12); s.box((.19, .31, .13), (x * .125, .045, .065), 'leatherdark', .05, top=(.92, .82)); s.ring(.1, .022, (x * .125, 0, .26), 'cream', seg=14)
        s.at('Leg' + n, (x * .125, 0, .5), hips)
    save(out('hero'))
# Lost luggage ----------------------------------------------------------------------
def corners(s, w, d, h, c, k=.16, mat='brass'):
    for x in (-1, 1):
        for y in (-1, 1):
            for z in (-1, 1): s.box((k, k, k), (c[0] + x * (w / 2 - k * .32), c[1] + y * (d / 2 - k * .32), c[2] + z * (h / 2 - k * .32)), mat, .04)
def eyes(s, x, y, z, r, mat='eyebad', brow='black', lean=14):
    for k in (-1, 1): s.ball(r, (k * x, y, z), 'white', (1, .6, 1.1), seg=14); s.ball(r * .55, (k * x * .93, y + r * .42, z - r * .08), mat, (1, .5, 1.2), seg=12); s.box((r * 2.3, r * .7, r * .6), (k * x, y + r * .15, z + r * .95), brow, r * .2, (0, k * lean, 0))
def teeth(s, w, y, z, n, size, up, mat='bone', x0=0.):
    for i in range(n):
        x = x0 - w / 2 + w * (i + .5) / n; h = size * (1.25 if i in (0, n - 1) else 1); s.prism([(-w / n * .46, 0), (w / n * .46, 0), (0, h if up else -h)], size * .42, (x, y, z), mat, .008)
def monsters():
    clear(); purse_no = 0
    # Snapcase: lies on its back edge, opens like a mouth, hops
    m = empty('Snapcase'); b = empty('Body', (0, 0, 0), m)
    s = Shape(); s.box((.98, .74, .36), (0, 0, .2), 'coral', .08); s.box((.86, .62, .05), (0, 0, .375), 'mouth', .01); corners(s, .98, .74, .36, (0, 0, .2)); teeth(s, .86, .3, .37, 7, .13, True)
    for k in (-1, 1): teeth(s, .5, 0, 0, 1, .001, True); s.box((.11, .78, .4), (k * .3, 0, .2), 'leatherdark', .02)
    s.box((.3, .09, .08), (0, .4, .2), 'leatherdark', .03); s.at('Base', (0, 0, 0), b); chain('Tongue', 'snap', [(0, .0, .42), (0, .3, .45), (0, .52, .4), (0, .68, .3)], b, 'tongue', .3, .06, .7)
    chain('Tag', 'snap', [(.5, .12, .34), (.56, .12, .26), (.58, .12, .17)], b, 'red', .02, .02, end=lambda s, p: s.box((.03, .15, .2), (p[0], p[1], p[2] - .08), 'cream', .008))
    s = Shape(); s.box((.98, .74, .3), (0, 0, .56), 'coral', .08); s.box((.86, .62, .04), (0, 0, .415), 'mouth', .01); corners(s, .98, .74, .3, (0, 0, .56)); teeth(s, .86, .3, .42, 6, .13, False)
    for k in (-1, 1): s.box((.11, .78, .34), (k * .3, 0, .56), 'leatherdark', .02); s.box((.13, .06, .14), (k * .3, .39, .47), 'brass', .02)
    eyes(s, .2, .33, .74, .125); s.box((.22, .02, .13), (.36, -.1, .725), 'cream', .008, (0, 0, 20)); lid = s.at('Lid', (0, -.35, .4), b); [chain('Strap', 'snap%d' % i, [(x, .4, .5), (x, .44, .34), (x * 1.05, .45, .18)], lid, 'leatherdark', .1, .025) for i, x in enumerate((-.3, .3))]
    # Purse: what is inside a hamper
    m = empty('Purse'); b = empty('Body', (0, 0, 0), m); s = Shape(); s.ball(.24, (0, 0, .2), 'plum', (1.1, .85, .85)); s.ring(.2, .03, (0, 0, .33), 'brass', seg=18); teeth(s, .26, .15, .33, 4, .07, True); s.at('Base', (0, 0, 0), b)
    s = Shape(); s.ball(.2, (0, 0, .37), 'plum', (1.1, .85, .7)); s.ring(.2, .028, (0, 0, .37), 'brass', seg=18); eyes(s, .09, .13, .5, .062); s.ball(.045, (-.03, 0, .55), 'brass', seg=10); s.ball(.045, (.03, 0, .55), 'brass', seg=10); s.at('Lid', (0, -.16, .36), b); chain('Strap', 'purse', [(0, -.2, .34), (0, -.36, .26), (0, -.5, .15), (0, -.64, .08)], b, 'plumdark', .05, .03)
    # Hatbox: flies on the loops of its bow
    m = empty('Hatbox'); b = empty('Body', (0, 0, 0), m); s = Shape(); s.cyl(.42, .4, (0, 0, .2), 'cream', bevel=.04, seg=28); s.cyl(.37, .04, (0, 0, .4), 'mouth', bevel=0, seg=24)
    for i in range(12): a = i * math.tau / 12; s.box((.075, .02, .37), (.42 * math.cos(a), .42 * math.sin(a), .2), 'pink', .005, (0, 0, math.degrees(a) + 90))
    for i in range(9): a = math.radians(20 + i * 17.5); s.cyl(.035, .11, (.36 * math.cos(a), .36 * math.sin(a), .44), 'bone', r2=.004, bevel=0, seg=6)
    s.at('Base', (0, 0, 0), b); s = Shape(); s.cyl(.46, .2, (0, 0, .56), 'pink', bevel=.05, seg=28); s.ring(.46, .025, (0, 0, .47), 'plum', seg=28); eyes(s, .16, .41, .6, .105); s.ball(.09, (0, 0, .7), 'plum', seg=12); lid = s.at('Lid', (0, -.4, .46), b); [chain('Ribbon', 'hat%d' % i, [(x * .06, -.08, .72), (x * .16, -.3, .68), (x * .25, -.52, .58), (x * .3, -.72, .45)], lid, 'plum', .14, .03, .8) for i, x in enumerate((-1, 1))]
    for n, x in (('L', -1), ('R', 1)):
        s = Shape(); s.prism([(0, -.05), (x * .3, -.24), (x * .78, -.2), (x * .86, .08), (x * .6, .3), (x * .25, .2), (0, .06)], .05, (0, 0, 0), 'plum', .02, (90, 0, 0)); s.prism([(x * .12, -.02), (x * .34, -.13), (x * .64, -.1), (x * .68, .06), (x * .5, .18), (x * .26, .1)], .06, (0, 0, .004), 'plumdark', .015, (90, 0, 0))
        me = s.at('Wing' + n, (0, 0, 0), None); put(me, (x * .05, 0, .72), b)
    # Duffel: crawls, and spits what is in it
    m = empty('Duffel'); b = empty('Body', (0, 0, 0), m)
    for k, (y, r) in enumerate([(-.62, .3), (-.22, .37), (.2, .38)]):
        s = Shape(); s.ball(r, (0, y, r * .93), 'teal', (1.05, .92, .95), seg=20); s.ring(r * 1.0, .035, (0, y - .16, r * .93), 'mustard', (90, 0, 0), 24)
        for x in (-1, 1): s.box((.17, .2, .1), (x * r * .75, y, .06), 'tealdark', .04)
        if k == 1: s.ring(.2, .035, (0, y, r * 1.75), 'leatherdark', (90, 0, 0), 16, 6, 180)
        s.at('Seg%d' % k, (0, y, 0), b)
    s = Shape(); s.ball(.37, (0, .5, .42), 'teal', (1, .8, .95), seg=20); s.ring(.23, .075, (0, .76, .38), 'mustard', (90, 0, 0), 22); s.cyl(.21, .06, (0, .76, .38), 'mouth', rot=(90, 0, 0), bevel=0); s.ball(.12, (0, .73, .36), 'cream', seg=12); eyes(s, .17, .66, .7, .11); lid = s.at('Lid', (0, .3, .35), b); [chain('Strap', 'duf%d' % i, [(x * .1, .82, .22), (x * .16, .88, .1), (x * .2, .92, .0)], lid, 'cream', .03, .03, end=lambda s, p: s.ball(.04, p, 'cream', seg=6)) for i, x in enumerate((-1, 1))]; chain('Tag', 'duf', [(.0, -.88, .42), (.03, -.96, .34), (.04, -1.0, .24)], b, 'red', .02, .02, end=lambda s, p: s.box((.16, .03, .22), (p[0], p[1], p[2] - .09), 'cream', .008))
    # Trunk: rolls on casters
    m = empty('Trunk'); b = empty('Body', (0, 0, 0), m); s = Shape(); s.box((1.75, 1.25, .95), (0, 0, .72), 'navy', .1); s.box((1.6, 1.1, .05), (0, 0, 1.2), 'mouth', .01); corners(s, 1.75, 1.25, .95, (0, 0, .72), .27); teeth(s, 1.5, .52, 1.18, 8, .21, True)
    for x in (-.52, .52): s.box((.2, 1.32, 1.0), (x, 0, .72), 'leather', .03); s.box((.26, .1, .22), (x, .66, .95), 'brass', .03)
    s.box((1.79, 1.29, .1), (0, 0, .42), 'steeldark', .02); s.box((.44, .1, .34), (0, .64, .82), 'brass', .05); s.cyl(.05, .12, (0, .66, .85), 'black', rot=(90, 0, 0), bevel=0, seg=12)
    s.at('Base', (0, 0, 0), b); chain('Lock', 'tr', [(0, .7, .74), (0, .74, .64), (0, .76, .54)], b, 'steeldark', .05, .05, end=lambda s, p: (s.ring(.07, .02, (p[0], p[1], p[2] - .03), 'steel', (90, 0, 0), 12, 5), s.box((.2, .09, .19), (p[0], p[1], p[2] - .17), 'brass', .03), s.box((.04, .1, .08), (p[0], p[1], p[2] - .17), 'black', .005)))
    for i, x in enumerate((-1, 1)): s = Shape(); s.ring(.15, .035, (x * .94, 0, .75), 'brass', (0, 90, 0), 14, 6); s.at('SpRing_tr%d_0' % i, (x * .94, 0, .9), b)
    s = Shape(); s.box((1.75, 1.25, .4), (0, 0, 1.44), 'navy', .16); s.box((1.6, 1.1, .05), (0, 0, 1.25), 'mouth', .01); corners(s, 1.75, 1.25, .36, (0, 0, 1.42), .25); teeth(s, 1.5, .52, 1.25, 7, .21, False)
    for x in (-.52, .52): s.box((.2, 1.32, .43), (x, 0, 1.45), 'leather', .03)
    eyes(s, .32, .56, 1.74, .19, lean=18); s.at('Lid', (0, -.6, 1.22), b)
    for i, (x, y) in enumerate([(-.65, .42), (.65, .42), (-.65, -.42), (.65, -.42)]): s = Shape(); s.cyl(.16, .15, (x, y, .16), 'rubber', rot=(0, 90, 0)); s.cyl(.07, .17, (x, y, .16), 'steel', rot=(0, 90, 0)); s.at('Wheel%d' % i, (x, y, .16), b)
    # Hamper: full of purses
    m = empty('Hamper'); b = empty('Body', (0, 0, 0), m); s = Shape()
    for k in range(5): s.cyl(.56 + .035 * k, .17, (0, 0, .1 + k * .165), 'woodpale' if k % 2 else 'wood', r2=.585 + .035 * k, bevel=.05, seg=16)
    s.ring(.72, .06, (0, 0, .86), 'leatherdark', seg=24); s.cyl(.64, .03, (0, 0, .87), 'mouth', bevel=0); teeth(s, .8, .52, .87, 6, .15, True); s.at('Base', (0, 0, 0), b); n = b
    for i, (z0, z1) in enumerate(((.8, .5), (.5, .2))): s = Shape(); m_ = (z0 + z1) / 2; y = .7 - i * .03; s.box((.74 - .06 * i, .05, .31), (0, y, m_), 'cream', .015); [s.box((.12, .056, .312), (x, y + .003, m_), 'red', .005) for x in (-.18, .18)]; n = s.at('SpHem_ham_%d' % i, (0, y, z0), n)
    s = Shape(); s.lathe([(.001, .92), (.74, .92), (.74, 1.0), (.55, 1.14), (.25, 1.2), (.001, 1.21)], (0, 0, 0), 'wood'); s.ring(.74, .05, (0, 0, .95), 'leatherdark', seg=24); s.ring(.14, .04, (0, 0, 1.2), 'leatherdark', (90, 0, 0), 14, 6, 180); eyes(s, .24, .58, 1.08, .14); s.at('Lid', (0, -.66, .9), b)
    # The wardrobe: doors, wheels and two coat sleeves with nobody in them
    m = empty('Wardrobe'); b = empty('Body', (0, 0, 0), m); s = Shape(); s.box((2.7, 1.5, 3.5), (0, -.1, 2.15), 'plum', .14); s.box((2.9, 1.7, .28), (0, -.1, .4), 'wooddark', .08); s.box((3.0, 1.8, .32), (0, -.1, 3.98), 'wooddark', .1); s.box((2.3, .1, 3.0), (0, .62, 2.12), 'black', .02); corners(s, 2.9, 1.7, 3.9, (0, -.1, 2.18), .42)
    s.prism([(-1.1, 0), (1.1, 0), (.7, .42), (.25, .5), (0, .72), (-.25, .5), (-.7, .42)], .3, (0, .3, 4.1), 'brass', .05); s.ball(.17, (0, .46, 4.38), 'bosseye', (1, .5, 1), seg=14)
    for i, c in enumerate(['teal', 'coral', 'cream', 'mustard']): s.box((.3, .2, 1.5 + .2 * (i % 2)), (-.75 + i * .5, .5, 2.6), c, .06)
    s.cyl(.05, 2.2, (0, .55, 3.42), 'brass', rot=(0, 90, 0), seg=10); s.at('Base', (0, 0, 0), b)
    s = Shape(); eyes(s, .5, .74, 3.0, .3, 'bosseye', lean=20); s.at('Eyes', (0, .74, 3.0), b)
    for n, x in (('L', -1), ('R', 1)):
        s = Shape(); s.box((1.16, .16, 3.0), (x * .6, .74, 2.12), 'plumdark', .05); s.box((.86, .06, 1.1), (x * .6, .83, 1.3), 'plum', .04); s.box((.86, .06, 1.1), (x * .6, .83, 2.75), 'plum', .04); s.ball(.09, (x * .16, .88, 2.0), 'brass'); teeth(s, .1, 0, 0, 1, .001, True)
        for k in range(7): s.prism([(0, -.2), (0, .2), (-x * .26, 0)], .1, (x * .05, .78, .9 + k * .41), 'bone', .01)
        s.at('Door' + n, (x * 1.18, .72, 2.1), b)
        s = Shape()
        for k in range(6): t = k / 5; s.cyl(.27 - .03 * t, .42, (x * (1.55 + .28 * math.sin(t * 2)), .1 + t * .5, 3.0 - t * 1.55), 'navy', r2=.29 - .03 * t, bevel=.08, rot=(-18, x * (-12 + 14 * t), 0), seg=14)
        s.cyl(.32, .22, (x * 1.8, .66, 1.3), 'mustard', bevel=.06, rot=(-18, 0, 0), seg=16); s.ball(.31, (x * 1.8, .76, .98), 'cream', (1, 1, 1.05)); [s.ball(.115, (x * 1.8 - .2 + .13 * j, .94, .8), 'cream', (1, 1.1, 1.5), seg=10) for j in range(4)]; s.ball(.13, (x * 1.52, .86, 1.0), 'cream', (1, 1, 1.4), seg=10); s.at('Arm' + n, (x * 1.45, 0, 3.15), b)
    for i, (x, y) in enumerate([(-1.05, .5), (1.05, .5), (-1.05, -.6), (1.05, -.6)]): s = Shape(); s.cyl(.25, .24, (x, y, .25), 'rubber', rot=(0, 90, 0)); s.cyl(.11, .27, (x, y, .25), 'brass', rot=(0, 90, 0)); s.at('Wheel%d' % i, (x, y, .25), b)
    b = bpy.data.objects['Wardrobe'].children[0]; tassel = lambda s, p: (s.cyl(.05, .3, (p[0], p[1], p[2] - .14), 'mustard', r2=.1, seg=8, bevel=0), s.ball(.07, p, 'brass', seg=8))
    [chain('Tag', 'war%d' % i, [(x * .2, .95, 1.98), (x * .24, .98, 1.8), (x * .26, 1.0, 1.62)], b, 'mustard', .035, .035, end=tassel) for i, x in enumerate((-1, 1))]; chain('Scarf', 'war', [(1.46, .4, 3.8), (1.62, .42, 3.4), (1.68, .42, 2.95), (1.72, .4, 2.5), (1.74, .38, 2.05)], b, ['coral', 'cream'], .3, .06)
    chain('Tag', 'war9', [(-1.1, .86, 3.86), (-1.16, .92, 3.66), (-1.18, .94, 3.46)], b, 'red', .04, .04, end=lambda s, p: s.box((.34, .05, .5), (p[0], p[1], p[2] - .24), 'cream', .02))
    fitting(); coat(); save(out('monsters'))
def sleeve(s, x, y, z, long, r, col, cuff, glove, n=5, bend=.25):
    """An arm with nobody in it, hanging down from a shoulder."""
    for k in range(n): t = k / (n - 1); s.cyl(r * (1.1 - .25 * t), long / n * 1.25, (x + math.copysign(.12 * math.sin(t * 2.4), x), y + bend * t * t, z - long * (t * .82 + .08)), col, r2=r * (1.18 - .25 * t), bevel=r * .25, seg=12)
    e = z - long * .98; s.cyl(r * 1.05, r * .8, (x, y + bend, e + r * .4), cuff, bevel=r * .2, seg=14); s.ball(r * .95, (x, y + bend + .02, e - r * .45), glove, (1, 1, 1.1), seg=12); return (x, y + bend, e - r * .5)
def fitting():
    """The Wardrobe on its feet: a rail of coats on two coat-stand legs, wearing whichever of three it likes."""
    m = empty('Fitting'); b = empty('Body', (0, 0, 0), m); s = Shape(); s.box((1.9, .95, 2.2), (0, -.1, 3.0), 'plum', .1); s.box((1.55, .1, 1.95), (0, .36, 3.0), 'black', .02); s.box((2.15, 1.15, .24), (0, -.1, 1.86), 'wooddark', .06); s.box((2.2, 1.2, .26), (0, -.1, 4.16), 'wooddark', .07)
    s.prism([(-.8, 0), (.8, 0), (.5, .3), (.12, .36), (.3, .62), (-.05, .4), (-.5, .3)], .26, (0, .0, 4.26), 'brass', .04); s.cyl(.04, 1.5, (0, .36, 3.85), 'brass', rot=(0, 90, 0), seg=8)
    for x, z in ((-.62, 2.4), (.62, 2.5)): s.box((.16, .16, 1.5), (x, .4, z + .5), 'cream', .05)
    for x in (-1, 1):   # what is left of its doors
        s.prism([(0, -.9), (x * .62, -.7), (x * .5, -.1), (x * .7, .35), (x * .3, .5), (0, .8)], .12, (x * .98, .42, 3.1), 'plumdark', .03, (0, 0, x * -48)); [s.prism([(0, -.14), (0, .14), (x * .22, 0)], .08, (x * 1.32, .72, 2.6 + k * .32), 'bone', .01, (0, 0, x * -48)) for k in range(3)]
    s.at('Base', (0, 0, 0), b); s = Shape(); eyes(s, .36, .44, 3.35, .2, 'bosseye', lean=22); s.at('Eyes', (0, .44, 3.35), b)
    for n, x in (('L', -1), ('R', 1)):
        s = Shape(); s.cyl(.13, .95, (x * .5, .05, 1.4), 'wooddark', r2=.17, bevel=.03, rot=(14, 0, 0), seg=10); s.ball(.17, (x * .5, .17, .95), 'brass', seg=12); s.cyl(.1, .9, (x * .5, .04, .5), 'wooddark', r2=.13, bevel=.03, rot=(-16, 0, 0), seg=10); [s.cyl(.06, .5, (x * .5 + u * .17, .1 + v, .07), 'brass', r2=.09, rot=(90, 0, u * -28), seg=8) for u, v in ((-1, .12), (0, .2), (1, .12))]; s.at('Leg' + n, (x * .5, 0, 1.8), b)
        s = Shape(); h = sleeve(s, x * 1.2, 0, 3.85, 2.2, .25, 'navy', 'mustard', 'cream', 6); arm = s.at('Arm' + n, (x * 1.12, 0, 3.8), b)
        if x < 0: continue
        X, Y, Z = h; s = Shape()   # a porter's barrow
        for u in (-.3, .3): s.cyl(.06, 2.6, (X + u, Y + 1.0, Z), 'steeldark', rot=(90, 0, 0), seg=8)
        [s.box((.66, .08, .08), (X, Y + v, Z), 'steeldark', .02) for v in (0, .8, 1.6)]; s.box((.8, .1, .75), (X, Y + 2.3, Z + .3), 'steel', .03); [s.cyl(.26, .12, (X + u, Y + 2.15, Z - .1), 'rubber', rot=(0, 90, 0), seg=14) for u in (-.44, .44)]; s.at('Gear0', h, arm)
        s = Shape(); s.box((.2, 1.5, .24), (X, Y + .6, Z + .2), 'steel', .05, (10, 0, 0)); s.box((.2, 1.5, .24), (X, Y + .6, Z - .18), 'steel', .05, (-10, 0, 0)); s.box((.42, .5, .3), (X, Y + 1.4, Z + .36), 'red', .06); s.box((.42, .5, .3), (X, Y + 1.4, Z - .34), 'red', .06); s.cyl(.09, .5, (X, Y + 1.42, Z), 'brass', seg=10); s.at('Gear1', h, arm)   # a ticket punch
        s = Shape(); s.cyl(.05, 3.0, (X, Y + 1.0, Z), 'wood', rot=(90, 0, 0), seg=8); [s.prism([(0, 0), (.34, .18), (.3, 1.4), (0, 2.1)], .05, (X, Y + .5, Z), 'mustard' if i % 2 else 'plumdark', .01, (-90, i * 60, 0)) for i in range(6)]; s.blade(.12, .5, .05, 0, 'steel', .8, (0, 0, 0)) if 0 else s.cyl(.05, .5, (X, Y + 2.75, Z), 'steel', r2=.005, rot=(-90, 0, 0), bevel=0, seg=8); s.at('Gear2', h, arm)   # an umbrella
    for i, (c, trim) in enumerate((('teal', 'brass'), ('red', 'brass'), ('mustard', 'plumdark'))):
        s = Shape(); s.box((2.3, .16, 2.9), (0, -.72, 2.75), c, .06, (4, 0, 0), (.86, 1))
        for x in (-1, 1): s.box((.16, 1.15, 2.8), (x * 1.08, -.18, 2.75), c, .06, (0, x * 4, 0)); s.box((.62, .14, 2.7), (x * .8, .5, 2.72), c, .06, (0, x * 5, x * -12)); s.box((.5, .5, .2), (x * .98, 0, 4.05), trim, .06, (0, x * 14, 0)); [s.ball(.07, (x * .56, .6, 1.9 + k * .45), trim, seg=8) for k in range(4)]; s.prism([(0, 0), (x * .55, .12), (x * .42, .62), (x * .08, .36)], .12, (x * .28, .5, 3.95), c, .02)
        z = 4.75
        if i == 0: s.cyl(.42, .3, (0, 0, z), c, r2=.36, seg=18, bevel=.04); s.box((.7, .36, .07), (0, .42, z - .12), 'leatherdark', .02); s.box((.34, .05, .2), (0, .42, z + .02), 'brass', .02)
        elif i == 1: s.cyl(.4, .34, (0, 0, z), c, r2=.52, seg=18, bevel=.04); s.ring(.42, .05, (0, 0, z - .12), 'brass', seg=20); s.box((.72, .34, .06), (0, .44, z - .16), 'black', .02)
        else: s.cyl(.85, .07, (0, 0, z - .12), 'plumdark', seg=22); s.cyl(.42, .44, (0, 0, z + .1), 'plumdark', r2=.36, seg=18, bevel=.06); s.ring(.42, .05, (0, 0, z), c, seg=18)
        s.at('Coat%d' % i, (0, 0, 4.0), b)
    chain('Scarf', 'fit', [(.5, -.55, 4.2), (.72, -.86, 3.95), (.86, -1.12, 3.55), (.96, -1.3, 3.1), (1.02, -1.42, 2.65)], b, ['scarf', 'cream'], .3, .06); [chain('Hem', 'fit%d' % i, [(x, y, 1.72), (x * 1.05, y * 1.05, 1.36), (x * 1.08, y * 1.08, 1.0)], b, 'plumdark', .52, .07, .9) for i, (x, y) in enumerate(((-.72, -.66), (0, -.72), (.72, -.66)))]; chain('Tag', 'fit', [(-1.25, .5, 3.95), (-1.32, .56, 3.75), (-1.34, .58, 3.55)], b, 'red', .03, .03, end=lambda s, p: s.box((.26, .05, .38), (p[0], p[1], p[2] - .18), 'cream', .015))
def coat():
    """What was left on the rail: a travelling coat, a hat, and nothing between them but a tag."""
    m = empty('Coat'); b = empty('Body', (0, 0, 0), m); s = Shape(); s.lathe([(.001, .92), (.33, .92), (.3, 1.1), (.36, 1.4), (.42, 1.62), (.3, 1.72), (.2, 1.74)], (0, 0, 0), 'plumdark', seg=22); s.box((.1, .08, .74), (0, .335, 1.3), 'red', .02, (-9, 0, 0)); [s.ball(.03, (x, .36, 1.05 + k * .19), 'brass', seg=8) for k in range(3) for x in (-.11, .11)]; s.ring(.31, .035, (0, 0, 1.08), 'leatherdark', seg=20); s.box((.12, .05, .1), (0, .31, 1.08), 'brass', .01); s.cyl(.19, .03, (0, 0, 1.75), 'black', seg=16, bevel=0)
    for x in (-1, 1): s.prism([(0, 0), (x * .3, .02), (x * .26, .3), (x * .05, .2)], .06, (x * .03, .2, 1.66), 'plumdark', .012, (-14, 0, x * -24)); s.prism([(0, 0), (x * .26, .02), (x * .2, .22), (x * .05, .15)], .03, (x * .05, .24, 1.68), 'red', .006, (-14, 0, x * -24))
    s.box((.5, .06, .3), (0, -.22, 1.82), 'plumdark', .03, (12, 0, 0)); s.at('Base', (0, 0, 0), b)
    s = Shape(); s.cyl(.37, .035, (0, 0, 2.08), 'black', seg=24, bevel=.012); s.cyl(.215, .22, (0, 0, 2.19), 'black', r2=.2, seg=20, bevel=.035); s.ring(.215, .022, (0, 0, 2.12), 'red', seg=20); s.at('Hat', (0, 0, 2.08), b)
    s = Shape(); s.prism([(-.065, 0), (.065, 0), (.065, -.17), (-.065, -.17)], .02, (0, .03, 1.99), 'cream', .004); s.ball(.03, (0, .045, 1.9), 'bosseye', seg=8); s.cyl(.006, .1, (0, .03, 2.03), 'red', seg=6, bevel=0); s.at('SpTag_coat_0', (0, .03, 2.06), b)
    for n, x in (('L', -1), ('R', 1)):
        s = Shape(); s.ball(.13, (x * .4, 0, 1.6), 'plumdark', seg=12); h = sleeve(s, x * .43, 0, 1.6, .82, .1, 'plumdark', 'red', 'cream', 4, .12); arm = s.at('Arm' + n, (x * .4, 0, 1.6), b)
        if x > 0:   # one half of a very large pair of shears
            s = Shape(); s.ring(.15, .035, (h[0], h[1] - .16, h[2]), 'brass', (0, 90, 0), 18, 8); s.prism([(-.045, 0), (.05, 0), (.13, .35), (.09, 1.2), (-.02, 1.62), (-.06, .5)], .035, (h[0], h[1], h[2]), 'steel', .008, (-90, 0, 0)); s.box((.09, .16, .12), (h[0], h[1] + .03, h[2]), 'brass', .02); s.at('Shear', h, arm)
    for i, a in enumerate((35, 105, 180, 255, 325)):
        s = Shape(); s.prism([(-.17, 0), (.17, 0), (.25, -.48), (-.24, -.48)], .045, (0, 0, 0), 'plumdark', .012); s.prism([(-.14, -.02), (.14, -.02), (.2, -.48), (-.2, -.48)], .02, (0, -.03, 0), 'red', .004); o = s.at('Tail%d' % i, (0, 0, 0)); s = Shape(); s.prism([(-.24, -.44), (.25, -.44), (.2, -.9), (.05, -.82), (-.08, -.93), (-.25, -.84)], .045, (0, 0, 0), 'plumdark', .012); s.prism([(-.2, -.46), (.2, -.46), (.16, -.82), (-.19, -.78)], .02, (0, -.03, 0), 'red', .004); h = s.at('SpHem_coat%d_0' % i, (0, 0, -.46)); h.parent = o; r = math.radians(a); o.rotation_euler = (0, 0, r - math.pi / 2); put(o, (.27 * math.cos(r), .27 * math.sin(r), 1.0), b)
# Everything that goes in a pack --------------------------------------------------------
def hilt(s, guard, gm='brass', grip='leatherdark', pommel='brass', w=.05, long=.17):
    s.cyl(.03, long, (0, 0, 0), grip, bevel=.008, seg=12); [s.ring(.031, .006, (0, 0, -long * .35 + k * long * .18), 'brass', seg=12, around=6) for k in range(5)]; s.ball(.042, (0, 0, -long / 2 - .02), pommel, seg=12); s.box((guard, w, .045), (0, 0, long / 2 + .01), gm, .015)
def g_dirk(s): hilt(s, .2); s.blade(.105, .4, .03, .11, 'steel', .4); s.box((.018, .034, .24), (0, 0, .24), 'steeldark', 0)
def g_porter(s): hilt(s, .27); s.blade(.115, .72, .034, .11, 'steel', .2); s.box((.02, .038, .5), (0, 0, .37), 'steeldark', 0); s.ball(.03, (-.14, 0, .095), 'brass', seg=10); s.ball(.03, (.14, 0, .095), 'brass', seg=10)
def g_brolly(s):
    s.ring(.06, .02, (.06, 0, -.12), 'wood', (90, 0, 0), 12, 8, -180); s.cyl(.021, .26, (0, 0, .01), 'wood', seg=10); s.cyl(.045, .05, (0, 0, .14), 'brass', seg=14)
    for i in range(6): a = i * math.tau / 6; s.prism([(0, 0), (.085, .06), (.07, .5), (0, .72)], .03, (0, 0, .16), 'teal' if i % 2 else 'cream', .006, (0, 0, math.degrees(a)))
    s.blade(.05, .3, .03, .86, 'steel', .7)
def g_ember(s): hilt(s, .24, 'iron', 'red', 'fire'); s.blade(.15, .72, .035, .11, 'iron', .3, curve=.05); s.blade(.07, .62, .045, .13, 'fire', .5, curve=.035); [s.prism([(0, 0), (.09 * k, .07), (0, .13)], .03, (.055 * k, 0, z), 'iron', .005) for k, z in ((1, .3), (-1, .42), (1, .55))]
def g_hatpin(s): s.ball(.075, (0, 0, -.1), 'plum', seg=14); s.ring(.05, .014, (0, 0, -.03), 'brass', seg=14); s.cyl(.022, .16, (0, 0, .03), 'cream', seg=10); s.lathe([(.1, 0), (.12, .03), (.05, .07), (.02, .09)], (0, 0, .09), 'brass', seg=18); s.cyl(.017, 1.05, (0, 0, .7), 'steel', r2=.003, bevel=0, seg=10); s.ball(.028, (0, 0, .24), 'ice', seg=10)
def g_spear(s): s.cyl(.03, 1.9, (0, 0, .55), 'wood', seg=10, bevel=.01); [s.cyl(.038, .1, (0, 0, z), 'leatherdark', seg=10) for z in (-.32, .05, .16, .27)]; s.cyl(.045, .14, (0, 0, 1.46), 'brass', seg=12); s.blade(.12, .42, .05, 1.5, 'steel', .5); s.ring(.13, .022, (.13, 0, 1.5), 'steel', (90, 0, 0), 14, 6, 200); s.ball(.03, (0, 0, -.42), 'brass', seg=8)
def g_queue(s): hilt(s, .3, long=.24); s.blade(.17, 1.0, .04, .15, 'steel', .16, curve=.09); s.blade(.06, .86, .05, .16, 'coral', .2, curve=.065); [s.ball(.018, (-.03 + .07 * (k / 5) ** 2, .02, .24 + k * .14), 'brass', seg=8) for k in range(5)]
def g_corkscrew(s):
    s.cyl(.05, .62, (0, 0, .1), 'wood', rot=(0, 90, 0), bevel=.03, seg=16); s.ball(.06, (-.31, 0, .1), 'brass', seg=12); s.ball(.06, (.31, 0, .1), 'brass', seg=12); s.cyl(.03, .22, (0, 0, -.02), 'leatherdark', seg=12); s.ball(.045, (0, 0, -.14), 'brass', seg=12); s.cyl(.04, .1, (0, 0, .17), 'brass', seg=14)
    for i in range(46): t = i / 45; a = t * math.tau * 4.2; r = .085 * (1 - t * .55); s.ball(.042 * (1 - t * .55), (r * math.cos(a), r * math.sin(a), .22 + t * .72), 'steel', seg=8)
    s.cyl(.014, .74, (0, 0, .58), 'red', r2=.004, bevel=0, seg=8)
def g_splitter(s): s.cyl(.034, .52, (0, 0, .06), 'leatherdark', seg=12); s.ball(.06, (0, 0, -.22), 'brass', seg=12); s.box((.36, .09, .1), (0, 0, .33), 'brass', .03); s.prism([(-.2, 0), (.2, 0), (.27, .3), (.29, .75), (.17, .98), (-.05, 1.02), (-.2, .92), (-.24, .5)], .07, (0, 0, .36), 'steel', .025); s.prism([(-.12, .1), (.1, .1), (.13, .6), (-.13, .62)], .09, (0, 0, .4), 'steeldark', .01); [s.ball(.03, (x, .045, z), 'brass', seg=8) for x, z in ((-.06, .56), (.05, .56), (-.06, .9), (.05, .9))]
F = (-90, 0, 0)  # lays a round thing up to face forward
def g_lid(s): s.lathe([(.36, 0), (.37, .025), (.33, .05), (.18, .085), (.001, .09)], (0, 0, 0), 'steel', F); s.ring(.36, .02, (0, .02, 0), 'steeldark', F, 28); s.cyl(.035, .06, (0, .11, 0), 'iron', rot=F, seg=12); s.ball(.06, (0, .15, 0), 'red', (1, .7, 1), seg=12); s.ring(.24, .006, (0, .068, 0), 'steeldark', F)
def g_compass(s):
    s.cyl(.39, .06, (0, 0, 0), 'wood', rot=F, bevel=.02, seg=32); s.ring(.38, .035, (0, .02, 0), 'brass', F, 32); s.cyl(.27, .08, (0, .005, 0), 'cream', rot=F, seg=32); s.ring(.27, .014, (0, .045, 0), 'brass', F, 32)
    for a in range(0, 360, 45): r = math.radians(a); s.box((.02, .02, .05), (.22 * math.sin(r), .05, .22 * math.cos(r)), 'leatherdark', 0, (0, a, 0))
    s.prism([(-.045, 0), (.045, 0), (0, .2)], .03, (0, .065, 0), 'red', .004, (0, 30, 0)); s.prism([(-.045, 0), (.045, 0), (0, -.2)], .03, (0, .065, 0), 'navy', .004, (0, 30, 0)); s.ball(.03, (0, .085, 0), 'brass', seg=10)
def g_thistle(s):
    s.lathe([(.36, 0), (.35, .05), (.22, .11), (.001, .13)], (0, 0, 0), 'green', F); s.ring(.35, .032, (0, .02, 0), 'leatherdark', F, 28); s.ball(.12, (0, .13, 0), 'plum', (1, .8, 1), seg=14)
    for a in range(0, 360, 45): r = math.radians(a); s.cyl(.032, .17, (.27 * math.cos(r), .13, .27 * math.sin(r)), 'bone', r2=.003, rot=(-90 + 22 * math.sin(r), 0, -22 * math.cos(r)), bevel=0, seg=8)
    s.cyl(.045, .2, (0, .28, 0), 'bone', r2=.003, rot=F, bevel=0, seg=8)
def g_spring(s):
    s.cyl(.37, .05, (0, -.02, 0), 'steeldark', rot=F, bevel=.015, seg=28); s.ring(.35, .03, (0, .0, 0), 'coral', F, 28)
    for i in range(60): t = i / 59; a = t * math.tau * 3.5; s.ball(.024, (.16 * math.cos(a), .02 + t * .2, .16 * math.sin(a)), 'steel', seg=6)
    s.lathe([(.25, .22), (.27, .25), (.25, .29), (.12, .32), (.001, .32)], (0, 0, 0), 'coral', F); s.ring(.2, .012, (0, .305, 0), 'cream', F, 22)
def g_mirror(s): s.cyl(.3, .06, (0, 0, .06), 'brass', rot=F, bevel=.02, seg=32); [s.ball(.05, (.31 * math.cos(math.radians(a)), .01, .06 + .31 * math.sin(math.radians(a))), 'brass', seg=10) for a in range(0, 360, 30)]; s.cyl(.25, .075, (0, .002, .06), 'sky', rot=F, bevel=.01, seg=32); s.box((.05, .01, .3), (-.06, .045, .08), 'white', 0, (0, 38, 0)); s.box((.02, .01, .22), (.02, .045, .03), 'white', 0, (0, 38, 0)); s.cyl(.04, .28, (0, 0, -.38), 'plum', rot=(0, 0, 0), seg=12); s.ball(.055, (0, 0, -.53), 'brass', seg=12); s.box((.16, .06, .07), (0, 0, -.25), 'brass', .02)
def g_door(s): s.box((.68, .07, 1.06), (0, 0, 0), 'wooddark', .03); [s.box((.19, .09, .98), (-.21 + .21 * i, 0, 0), 'wood' if i % 2 else 'woodpale', .02) for i in range(3)]; [s.box((.66, .11, .08), (0, 0, z), 'iron', .02) for z in (-.34, .36)]; s.cyl(.12, .12, (0, 0, .13), 'brass', rot=F, seg=24); s.cyl(.09, .13, (0, 0, .13), 'sky', rot=F, bevel=.005, seg=24); s.ball(.04, (.24, .08, -.08), 'brass', seg=12); [s.ball(.018, (x, .058, z), 'steel', seg=8) for x in (-.27, 0, .27) for z in (-.34, .36)]
def g_file(s): s.box((.12, .05, .5), (0, 0, .12), 'steel', .02, (0, 28, 0), (.75, 1)); [s.box((.11, .06, .012), (.12 * .47 * k / 3 + .06 - .06, .0, .02 + k * .075), 'steeldark', 0, (0, 28, 0)) for k in range(5)]; s.cyl(.055, .22, (-.15, 0, -.18), 'coral', r2=.045, rot=(0, 28, 0), bevel=.02, seg=14)
def g_tape(s): s.ring(.2, .085, (0, 0, .05), 'mustard', F, 28, 4); s.ring(.13, .02, (0, .05, .05), 'cream', F, 24); s.box((.2, .1, .03), (.2, 0, -.13), 'mustard', .01, (0, 12, 0))
def g_oil(s): s.lathe([(.18, 0), (.2, .05), (.2, .3), (.12, .4), (.07, .44)], (0, 0, -.35), 'brass'); s.cyl(.06, .1, (0, 0, .1), 'iron', seg=14); s.lathe([(.08, 0), (.13, .1), (.12, .22), (.06, .32)], (0, 0, .14), 'sky'); s.ball(.07, (0, .0, .27), 'fire', (1, 1, 1.7), seg=12); s.cyl(.09, .05, (0, 0, .47), 'iron', seg=14); s.box((.26, .03, .16), (0, .2, -.17), 'cream', .01)
def g_clover(s): [s.ball(.115, (.115 * math.cos(math.radians(a)), 0, .1 + .115 * math.sin(math.radians(a))), 'green', (1, .45, 1), seg=14) for a in (45, 135, 225, 315)]; s.cyl(.02, .3, (.06, 0, -.16), 'green', rot=(0, -16, 0), seg=8); s.box((.3, .03, .15), (-.03, -.05, -.24), 'cream', .02, (0, -10, 0)); s.ring(.035, .01, (-.12, -.05, -.25), 'brass', F, 12, 6)
def g_rivets(s): s.cyl(.22, .24, (0, 0, -.1), 'red', bevel=.02, seg=26); s.ring(.22, .018, (0, 0, .02), 'steel', seg=26); s.box((.22, .02, .13), (0, .22, -.1), 'cream', .01); [s.ball(.06, (.12 * math.cos(a), .12 * math.sin(a), .06), 'steel', (1, 1, .8), seg=10) for a in np.arange(0, 6.2, 1.05)]; s.ball(.07, (0, 0, .1), 'steel', seg=10)
def g_bell(s): s.cyl(.25, .06, (0, 0, -.2), 'wooddark', bevel=.02, seg=26); s.lathe([(.22, 0), (.22, .03), (.19, .16), (.1, .24), (.001, .26)], (0, 0, -.16), 'brass'); s.cyl(.03, .08, (0, 0, .13), 'steel', seg=10); s.ball(.05, (0, 0, .18), 'steel', seg=12)
def g_apple(s): s.ball(.22, (0, 0, -.02), 'red', (1, 1, .92)); s.ball(.1, (0, 0, .17), 'red', (1.4, 1.4, .4)); s.cyl(.016, .14, (.01, 0, .24), 'wooddark', rot=(0, 14, 0), seg=8); s.ball(.08, (.1, 0, .26), 'green', (1.3, .3, .6), (0, -22, 0), 10); s.ball(.04, (-.1, .19, .06), 'white', (.8, .3, 1.4), seg=8)
def g_lunch(s): s.box((.8, .36, .26), (0, 0, -.06), 'teal', .06); s.box((.82, .38, .1), (0, 0, .1), 'cream', .04); s.ring(.12, .025, (0, 0, .15), 'leatherdark', (90, 0, 0), 14, 6, 180); s.box((.1, .05, .12), (0, .19, .05), 'brass', .02); s.box((.3, .02, .1), (-.2, .185, -.08), 'mustard', .01)
def g_cheese(s): s.lathe([(.001, 0), (.37, 0), (.4, .05), (.4, .2), (.36, .26), (.001, .26)], (0, 0, -.18), 'cheese'); s.ring(.39, .035, (0, 0, -.06), 'red', seg=28); s.prism([(0, 0), (.3, -.1), (.3, .1)], .3, (-.02, .16, .12), 'cream', .01, (90, 0, 90)); [s.ball(r, (x, y, z), 'mustard', (1, 1, .5), seg=10) for r, x, y, z in ((.05, -.2, .1, .08), (.035, .18, -.05, .08), (.045, .2, .16, .08))]
def g_tea(s): s.cyl(.16, .5, (0, 0, -.15), 'tealdark', bevel=.03, seg=24); s.ring(.16, .015, (0, 0, .02), 'brass', seg=24); s.ring(.16, .015, (0, 0, -.3), 'brass', seg=24); s.cyl(.13, .09, (0, 0, .14), 'steel', bevel=.02, seg=22); s.cyl(.145, .18, (0, 0, .28), 'cream', r2=.12, bevel=.03, seg=22); s.ring(.08, .02, (.16, 0, .28), 'cream', (90, 0, 0), 14, 6); s.ball(.08, (0, .15, -.13), 'green', (.7, .3, 1.2), seg=10)
def g_mustard(s): s.lathe([(.15, 0), (.21, .06), (.21, .2), (.14, .29), (.15, .33)], (0, 0, -.24), 'cream'); s.lathe([(.16, 0), (.16, .04), (.06, .09), (.001, .1)], (0, 0, .09), 'mustard'); s.ball(.04, (0, 0, .2), 'mustard', seg=10); s.box((.26, .03, .14), (0, .2, -.1), 'mustard', .02); s.prism([(-.04, 0), (.04, 0), (.045, .05), (0, .12), (-.045, .05)], .03, (0, .22, -.15), 'fire', .005)
def g_rockets(s):
    for x, c, z in ((-.09, 'red', -.04), (.1, 'navy', .06)): s.cyl(.075, .42, (x, 0, z), c, bevel=.01, seg=16); s.cyl(.085, .15, (x, 0, z + .28), 'mustard', r2=.004, bevel=0, seg=16); s.cyl(.012, .5, (x + .03, -.05, z - .34), 'woodpale', seg=8); s.ring(.076, .012, (x, 0, z + .1), 'cream', seg=16); s.ring(.076, .012, (x, 0, z - .1), 'cream', seg=16)
    s.box((.4, .2, .06), (0, 0, -.08), 'cream', .02)
def g_metronome(s): s.box((.36, .26, .72), (0, 0, -.04), 'wood', .03, top=(.45, .5)); s.box((.24, .02, .5), (0, .11, -.02), 'cream', .005, (13, 0, 0), (.5, 1)); s.box((.4, .3, .08), (0, 0, -.42), 'wooddark', .02); s.box((.02, .02, .6), (.05, .15, .05), 'steel', 0, (6, 14, 0)); s.box((.09, .05, .07), (.085, .14, .17), 'brass', .015, (6, 14, 0)); s.ball(.03, (0, .16, -.24), 'brass', seg=8)
def g_boots(s):
    for x in (-.19, .19):
        s.cyl(.12, .36, (x, -.05, .18), 'coral', r2=.14, bevel=.03, seg=18); s.box((.24, .4, .17), (x, .06, -.02), 'coral', .07, top=(.9, .8)); s.ring(.14, .03, (x, -.05, .35), 'cream', seg=18); s.box((.25, .43, .05), (x, .06, -.12), 'leatherdark', .02)
        for i in range(30): t = i / 29; a = t * math.tau * 3; s.ball(.02, (x + .09 * math.cos(a), .05 + .09 * math.sin(a), -.15 - t * .2), 'steel', seg=6)
        s.cyl(.12, .03, (x, .05, -.37), 'steeldark', seg=18)
def g_laces(s): s.ring(.11, .025, (-.09, 0, .08), 'mustard', (75, 20, 0), 18, 6); s.ring(.11, .025, (.09, 0, .08), 'mustard', (75, -20, 0), 18, 6); s.ball(.055, (0, .03, .02), 'mustard', seg=10); s.cyl(.02, .28, (-.08, .02, -.12), 'mustard', rot=(0, 28, 0), seg=8); s.cyl(.02, .28, (.08, .02, -.12), 'mustard', rot=(0, -28, 0), seg=8); s.cyl(.026, .07, (-.15, .02, -.25), 'steel', rot=(0, 28, 0), seg=8); s.cyl(.026, .07, (.15, .02, -.25), 'steel', rot=(0, -28, 0), seg=8)
def g_feather(s): s.prism([(0, -.2), (.09, -.08), (.13, .08), (.1, .22), (0, .34), (-.07, .2), (-.1, .04), (-.07, -.1)], .035, (.01, 0, 0), 'sky', .012, (0, 26, 0)); s.cyl(.013, .6, (-.02, .02, -.02), 'white', rot=(0, 26, 0), seg=8); s.prism([(0, 0), (.08, .05), (0, .1)], .04, (.03, .0, -.05), 'teal', .004, (0, 26, 0))
def g_magnet(s): s.ring(.15, .06, (0, 0, .12), 'red', (90, 0, 0), 18, 10, 180); [s.cyl(.06, .3, (x, 0, -.03), 'red', bevel=0, seg=14) for x in (-.15, .15)]; [s.cyl(.062, .1, (x, 0, -.22), 'steel', bevel=.01, seg=14) for x in (-.15, .15)]; s.cyl(.07, .025, (.02, .02, -.36), 'gold', rot=(70, 0, 20), seg=16); s.cyl(.07, .025, (-.12, .02, -.4), 'gold', rot=(80, 0, -20), seg=16)
def g_belt(s): s.box((1.16, .12, .2), (0, 0, 0), 'leather', .04); s.box((1.18, .13, .03), (0, 0, .07), 'cream', .005); s.box((1.18, .13, .03), (0, 0, -.07), 'cream', .005); s.box((.24, .17, .29), (0, .02, 0), 'brass', .04); s.box((.13, .19, .17), (0, .02, 0), 'leatherdark', .02); [s.box((.2, .2, .22), (x, .06, -.02), 'leatherdark', .04) for x in (-.36, .36)]; [s.cyl(.06, .03, (x, .17, .0), 'gold', rot=F, seg=16) for x in (-.36, .36)]
def g_sewing(s): s.box((.62, .36, .2), (.06, 0, -.12), 'plum', .06); s.box((.64, .38, .06), (.06, 0, .0), 'pink', .03); s.cyl(.09, .2, (-.24, .08, .1), 'coral', bevel=.01, seg=18); [s.cyl(.115, .03, (-.24, .08, z), 'woodpale', seg=18) for z in (0, .21)]; s.ball(.12, (.18, 0, .06), 'red', (1, 1, .7)); s.cyl(.008, .3, (.24, .02, .2), 'steel', rot=(0, 24, 0), bevel=0, seg=6); s.cyl(.008, .26, (.12, .04, .2), 'steel', rot=(0, -18, 0), bevel=0, seg=6); s.ball(.022, (.3, .02, .335), 'mustard', seg=8); s.ball(.022, (.08, .04, .325), 'teal', seg=8)
def g_aid(s): s.box((.76, .3, .42), (0, 0, -.02), 'green', .07); s.box((.78, .32, .03), (0, 0, .06), 'steeldark', .005); s.ring(.12, .025, (0, 0, .2), 'steeldark', (90, 0, 0), 14, 6, 180); s.box((.09, .03, .26), (0, .16, -.03), 'white', .008); s.box((.26, .03, .09), (0, .16, -.03), 'white', .008)
def g_light(s): s.box((.3, .05, .42), (0, 0, -.03), 'cream', .03); s.box((.31, .055, .08), (0, 0, .1), 'teal', .005); s.ring(.045, .014, (0, .02, .14), 'brass', F, 14, 6); s.ring(.07, .012, (0, 0, .23), 'red', (90, 0, 0), 14, 6); s.prism([(-.09, -.02), (-.02, .06), (.1, .1), (.03, .0), (.09, -.08), (0, -.06)], .06, (0, .0, -.12), 'coral', .004)
GEAR = {k[2:]: v for k, v in list(globals().items()) if k.startswith('g_')}
def icons(sizes):
    sc = bpy.context.scene
    for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
        try: sc.render.engine = e; break
        except TypeError: pass
    sc.render.film_transparent = True; sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - Medium High Contrast'; w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.7, .72, .85, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 1.1
    for e, c, r in ((4.5, (1, .9, .75), (50, 0, 215)), (2.2, (.6, .8, 1), (70, 0, 100))): l = bpy.data.lights.new('s', 'SUN'); l.energy = e; l.color = c; o = bpy.data.objects.new('s', l); o.rotation_euler = [math.radians(a) for a in r]; sc.collection.objects.link(o)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; things = {o.name: o for o in bpy.data.objects if o.type == 'MESH'}; P = 128
    for name, (cw, ch) in sizes.items():
        for o in things.values(): o.hide_render = True
        o = things[name]; o.hide_render = False; flat = name in SWORDS or name in SHIELDS; up = math.radians(4 if flat else 24); side = math.radians(0 if flat else 14); d = Vector((math.sin(side) * math.cos(up), math.cos(side) * math.cos(up), math.sin(up))); q = d.to_track_quat('Z', 'Y'); inv = q.to_matrix().inverted(); v = np.array([inv @ x.co for x in o.data.vertices]); lo, hi = v.min(0), v.max(0); mid = (lo + hi) / 2; W, H = hi[0] - lo[0], hi[1] - lo[1]
        pad = 1.13; unit = max(W * pad / cw, H * pad / ch); cam.ortho_scale = unit * max(cw, ch); co.rotation_euler = q.to_euler(); co.location = q.to_matrix() @ Vector((mid[0], mid[1], hi[2] + 3)); sc.render.resolution_x, sc.render.resolution_y = cw * P, ch * P; path = os.path.join(ROOT, 'icons', name + '.png'); sc.render.filepath = path; bpy.ops.render.render(write_still=True)
        img = bpy.data.images.load(path); a = np.array(img.pixels[:], np.float32).reshape(ch * P, cw * P, 4); al = a[..., 3]; big = al.copy()   # a dark edge, so that pictures stand off the cloth
        for dx in range(-4, 5):
            for dy in range(-4, 5):
                if dx * dx + dy * dy <= 17: big = np.maximum(big, np.roll(np.roll(al, dx, 1), dy, 0))
        ink = np.array([.11, .08, .15]); a[..., :3] = a[..., :3] * al[..., None] + ink * (1 - al[..., None]); a[..., 3] = big; img.pixels = a.ravel(); img.filepath_raw = path; img.file_format = 'PNG'; img.save(); bpy.data.images.remove(img)
    print('ICONS', len(sizes))
SWORDS = ['dirk', 'porter', 'brolly', 'ember', 'hatpin', 'queue', 'corkscrew', 'splitter', 'spear']; SHIELDS = ['lid', 'compass', 'thistle', 'spring', 'mirror', 'door']
def gear():
    clear(); src = open(os.path.join(ROOT, 'scripts/items.gd'), encoding='utf8').read(); sizes = {}
    for n, r in re.findall(r'^\t"(\w+)": \{name = "[^"]+", size = \[([^\]]+)\]', src, re.M): rows = re.findall(r'"([.#]+)"', r); sizes[n] = (len(rows[0]), len(rows))
    print('items without a model:', set(sizes) - set(GEAR), ' models without an item:', set(GEAR) - set(sizes))
    for n, f in GEAR.items(): s = Shape(); f(s); s.at(n)
    if 'noicons' not in sys.argv: icons(sizes)
    for o in list(bpy.data.objects):
        if o.name not in SWORDS + SHIELDS + ['rockets']: bpy.data.objects.remove(o)
    save(out('gear'))
def props():
    clear(); s = Shape(); s.cyl(.2, .07, (0, 0, 0), 'gold', rot=F, bevel=.02, seg=20); s.ring(.15, .018, (0, .035, 0), 'brass', F, 20, 6); s.ring(.15, .018, (0, -.035, 0), 'brass', F, 20, 6); s.box((.05, .09, .15), (0, 0, 0), 'brass', .01); s.at('Coin')
    s = Shape(); s.prism([(-.24, -.34), (.24, -.34), (.24, .2), (.12, .36), (-.12, .36), (-.24, .2)], .07, (0, 0, 0), 'gold', .02); s.ring(.06, .02, (0, .03, .23), 'white', F, 14, 6); s.box((.3, .09, .05), (0, 0, .02), 'leatherdark', .005); s.box((.3, .09, .05), (0, 0, -.1), 'leatherdark', .005); s.box((.18, .09, .05), (-.06, 0, -.22), 'leatherdark', .005); s.at('Tag')
    s = Shape(); s.ball(.2, (0, 0, 0), 'cream'); s.ring(.17, .05, (0, 0, .05), 'red', (20, 10, 0), 18); s.ring(.15, .05, (0, 0, -.08), 'teal', (-15, 30, 0), 18); s.at('Sock')
    s = Shape(); s.cyl(.07, .4, (0, 0, 0), 'red', rot=F, seg=14); s.cyl(.09, .16, (0, .28, 0), 'mustard', r2=.004, rot=F, bevel=0, seg=14); s.ball(.06, (0, -.24, 0), 'fire', (1, 1.8, 1), seg=10); s.at('Rocket')
    s = Shape(); s.box((.27, .22, .25), (0, .05, 0), 'white', .09); [s.ball(.062, (x, .17, .04), 'white', (1, .9, 1.25), seg=10) for x in (-.095, -.032, .032, .095)]; s.box((.1, .17, .1), (-.15, .06, -.05), 'white', .045, (0, 0, 24)); s.cyl(.07, .1, (0, -.1, 0), 'white', r2=.08, rot=F, bevel=.02, seg=14); s.ring(.075, .022, (0, -.13, 0), 'red', F, 14, 6); s.at('Fist')   # a glove, as in the funny papers
    save(out('props'))
which = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
for f in (hero, monsters, gear, props):
    if not which or f.__name__ in which: f()
