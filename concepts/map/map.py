"""The map of Overpacked, drawn from the same files the game walks on, so it can't disagree with it. Writes map.png (the whole line, the yard, Wednesday and Thursday) and map-jubilee.png (the three rooms at
Deacon Possum's) next to itself; readme.html shows both. Run it again after any tools/make_*.py that moves something:  python concepts/map/map.py
Everything is in the line's own metres: u goes out from the track, w along it. Up on the page is where the office is."""
import json, math, os
import numpy as np
import matplotlib as mpl; mpl.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.colors import LightSource, LinearSegmentedColormap
from matplotlib.patches import Circle, Polygon, Rectangle
import matplotlib.patheffects as pe

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE))
BLUE, VERM, GREEN, PINK, ORANGE, SKY, BLACK = ['#0072B2', '#D55E00', '#009E73', '#CC79A7', '#E69F00', '#56B4E9', '#000000']
mpl.rcParams.update({'font.family': 'sans-serif', 'font.sans-serif': ['Arial'], 'mathtext.fontset': 'dejavusans', 'font.size': 9, 'lines.linewidth': 1.25, 'axes.linewidth': .8, 'legend.frameon': True, 'savefig.dpi': 300, 'savefig.format': 'png', 'savefig.bbox': 'tight'})
A, T, H, L, D, U, C = [json.load(open(os.path.join(ROOT, n + '.json'))) for n in ('arena', 'town', 'thursday', 'line', 'deacon', 'upper', 'loft')]
YAW = math.radians(A['under']['yaw'])
def loc(x, z): return x * math.cos(YAW) - z * math.sin(YAW), x * math.sin(YAW) + z * math.cos(YAW)   # Arena.under_local
def pol(a, r): return loc(math.cos(math.radians(a)) * r, -math.sin(math.radians(a)) * r)
HALO = [pe.withStroke(linewidth=2.2, foreground='white')]
def say(ax, u, w, s, ha='center', va='center', size=9, bold=False, **k): return ax.text(u, w, s, ha=ha, va=va, fontsize=size, fontweight='bold' if bold else 'normal', path_effects=HALO, zorder=20, linespacing=1., **k)
def point(ax, s, at, to, ha='center', va='center', size=9): ax.annotate(s, at, to, ha=ha, va=va, fontsize=size, zorder=20, path_effects=HALO, linespacing=1., arrowprops=dict(arrowstyle='-', lw=.7, color='#333333', shrinkA=1, shrinkB=1))
EARTH = LinearSegmentedColormap.from_list('earth', ['#dcdcdc', '#fafafa'])

def ground(ax, d):
    h = np.array(d['h'], float).reshape(int(d['nu']), int(d['nw'])).T / 100
    img = LightSource(azdeg=315, altdeg=50).shade(h, cmap=EARTH, blend_mode='soft', vert_exag=2.5, dx=d['step'], dy=d['step'], vmin=-7, vmax=-3)
    ax.imshow(img, extent=(d['u0'], d['u1'], d['w1'], d['w0']), origin='upper', zorder=1, interpolation='bilinear')
def roofs(ax, d, skip=('d_',)):
    for q in d['decks']:
        if q['name'].startswith(skip): continue
        if q['k'] == 'tab':
            ks = [p[0] for p in q['tab']]; r = (min(ks), max(ks), min(p[1] for p in q['lo']), max(p[1] for p in q['hi'])); r = r if q['ax'] == 'u' else r[2:] + r[:2]   # what the house stands on, whatever its roof does
            rect(ax, r, fc='#8c8c8c', ec='#333333', lw=.6, zorder=5)
        elif q['k'] == 'cone': ax.add_patch(Circle((q['u'], q['w']), q['r'], fc='#8c8c8c', ec='#333333', lw=.6, zorder=5))
        elif q['k'] == 'span': ax.plot([q['a'][0], q['b'][0]], [q['a'][1], q['b'][1]], color='#555555', lw=1.6, zorder=6)
def track(ax, high=True, lw=1.6):
    ax.plot([-1.4, -1.4], [-90, 120], color=BLUE, lw=lw, zorder=7, solid_capstyle='butt')
    p = np.array(L['path'])
    if high: ax.plot(p[:, 0], p[:, 1], color=VERM, lw=lw, zorder=8)
def rect(ax, r, **k): ax.add_patch(Rectangle((r[0], r[2]), r[1] - r[0], r[3] - r[2], **k))
def bags(ax, d): [ax.plot(*m['at'], marker='v', ms=4.6, mfc=BLACK, mec='white', mew=.6, zorder=12) for m in d['mouths']]
def trunk(ax, u, w, n): ax.plot(u, w, 's', ms=8.2, mfc='white', mec=PINK, mew=1.4, zorder=15); ax.text(u, w + .02, n, ha='center', va='center_baseline', fontsize=7, zorder=16, color='#7a2f5a', fontweight='bold')
def bar(ax, u, w, n): ax.plot([u, u + n], [w, w], color=BLACK, lw=1.6, zorder=20, solid_capstyle='butt'); say(ax, u + n / 2, w, '%d m\n' % n, va='bottom', size=8)
def frame(ax, u0, u1, w0, w1): ax.set_xlim(u0, u1); ax.set_ylim(w1, w0); ax.set_aspect('equal'); ax.set_xticks([]); ax.set_yticks([]); [s.set_linewidth(.8) for s in ax.spines.values()]
def panel(ax, s): ax.text(0, 1.012, s, transform=ax.transAxes, ha='left', va='bottom', fontweight='bold')

# Where the halves of every pair of trunks are. The letters are only this map's.
def at(d, name): return next(q['at'] for q in d if q['name'] == name)
door = lambda n: loc(*[at(A['doors'], n)[i] for i in (0, 2)])
PAIRS = {'a': [door('station'), door('tank')], 'b': [door('floor'), door('cars')], 'c': [at(L['trunks'], 'over')[:2], at(L['trunks'], 'sunday')[:2]], 'd': [at(L['trunks'], 'monday')[:2], at(L['trunks'], 'saturday')[:2]], 'e': [at(T['trunks'], 'outlet')[:2], at(T['trunks'], 'crow')[:2]], 'f': [at(H['trunks'], 'again')[:2], at(H['trunks'], 'backs')[:2]]}
def trunks(ax, only): [trunk(ax, u, w, k) for k in only for u, w in PAIRS[k]]
def hill(ax, **k):
    h = A['hill']; c, s = math.cos(math.radians(h['a'])), -math.sin(math.radians(h['a'])); f = lambda a, b: loc(a * c - b * s, a * s + b * c)
    ax.add_patch(Polygon([f(a, b) for a, b in h['wide']] + [f(a, -b) for a, b in h['wide'][::-1]], fc='#d5d5d5', ec='#333333', lw=.6, **k)); return f
def yard(ax):
    ax.add_patch(Circle((0, 0), A['ground'], fc='#ececec', ec='#333333', lw=.8, zorder=3))
    a, b = T['boards']['a'], T['boards']['b']; n = math.hypot(b[0] - a[0], b[1] - a[1]); x, y = -(b[1] - a[1]) / n * 2, (b[0] - a[0]) / n * 2; ax.add_patch(Polygon([(a[0] + x, a[1] + y), (b[0] + x, b[1] + y), (b[0] - x, b[1] - y), (a[0] - x, a[1] - y)], fc='#c9b79a', ec='#333333', lw=.6, zorder=4))

fig = plt.figure(figsize=(7, 8.5)); aa, ab, ac = fig.add_axes([0, .335, .405, .65]), fig.add_axes([.44, .5, .56, .485]), fig.add_axes([0, 0, 1, .3])

# (a) the whole line
yard(aa); hill(aa, zorder=4); ground(aa, T); ground(aa, H); roofs(aa, T); roofs(aa, H); track(aa)
den = [D['den'][0], D['den'][1], D['den'][2], D['den'][3]]; [rect(aa, r, fc=ORANGE, ec='#333333', lw=.6, zorder=6) for r in (den, D['loft'])]
for z in L['zones']: [rect(aa, r, fc=GREEN, ec='#333333', lw=.5, zorder=9) for r in z['rects']]
frame(aa, -101, 83, -145, 208); panel(aa, '(a)')
say(aa, 9, -65, 'Monday', 'left', bold=True); say(aa, 0, 7.5, 'The yard', bold=True); say(aa, -6, -20.5, 'Sunday\n(above)', 'right', bold=True); say(aa, 64.5, 29, 'Saturday', 'right', bold=True)
say(aa, 27, 104, 'Wednesday', bold=True); say(aa, -45, 104, 'Thursday', bold=True); fr = L['path'][int(round((L['friday'] - A['train']['end']) / L['step']))]; aa.plot(fr[0], fr[1], 'o', ms=5, mfc='white', mec=VERM, mew=1.4, zorder=12); say(aa, fr[0] - 5, fr[1], 'Friday', 'right', bold=True)
point(aa, 'Deacon\nPossum’s', (-81, 52), (-80, 18)); say(aa, 58, -140, 'High line', 'center', 'top', color=VERM); say(aa, -6, 33, 'Old line', 'right', color=BLUE); bar(aa, -94, 200, 50)

# (b) the yard
yard(ab); f = hill(ab, zorder=4); track(ab)
R = A['ring']; ab.add_patch(Circle((0, 0), R['outer'], fc='#d2d2d2', ec='#333333', lw=.6, zorder=4)); ab.add_patch(Circle((0, 0), R['inner'], fc='#ececec', ec='#333333', lw=.6, zorder=4)); ab.add_patch(Circle((0, 0), A['tower']['r'], fc='#8c8c8c', ec='#333333', lw=.6, zorder=5))
NAMES = dict(A='Cases', B='Signal\nbox', C='Water tank', D='Car', E='Crates', F='Skills\n(shelter)', G='Items\n(cars)', H='Cases')
for q in A['plats']:
    a = math.radians(q['yaw']); c, s = math.cos(a), math.sin(a); pts = [loc(q['x'] + i * q['hx'] * c + j * q['hz'] * s, q['z'] - i * q['hx'] * s + j * q['hz'] * c) for i, j in ((1, 1), (1, -1), (-1, -1), (-1, 1))]
    ab.add_patch(Polygon(pts, fc='#a8a8a8', ec='#333333', lw=.6, zorder=5)); v, w = loc(q['x'], q['z']); say(ab, v, w + {'C': -4.4, 'G': 4.6}.get(q['name'], 0), NAMES[q['name']], size=8)
for q in A['pads']: ab.add_patch(Circle(loc(q['x'], q['z']), q['r'], fc=SKY, ec='#333333', lw=.6, zorder=6))
u = A['under']; rect(ab, (u['s0'], u['s1'], -u['sw'], u['sw']), fc=GREEN, alpha=.28, ec=GREEN, lw=.9, ls=(0, (3, 2)), zorder=6); rect(ab, (u['hole'], u['e1'], -u['ew'], u['ew']), fc='#666666', ec='#333333', lw=.6, zorder=6)
r = L['zones'][1]['rects'][0]; rect(ab, r, fc=GREEN, alpha=.75, ec='#333333', lw=.6, zorder=9); trunks(ab, 'abc'); cu, cw = pol(311, 17.1); ab.plot(cu, cw, 'D', ms=6, mfc=ORANGE, mec=BLACK, mew=.8, zorder=14); ku, kw = f(A['hill']['kneel'][0], 0); ab.plot(ku, kw, '*', ms=11, mfc=ORANGE, mec=BLACK, mew=.8, zorder=14)
frame(ab, -24.5, 30.5, -22.5, 24.5); panel(ab, '(b)')
[ab.plot(*pol(a_, r_), 'D', ms=7, mfc=ORANGE, mec=BLACK, mew=.9, zorder=15) for a_, r_ in ((225, 13.6), (229, 26.6))]; point(ab, 'Practice\ndummy', pol(225, 13.6), (-18.6, 15.2), size=8); point(ab, 'Generator', pol(229, 26.6), (-10.4, 22.6), size=8); point(ab, 'Shrine', (ku, kw), (24, -20.3)); point(ab, 'Small\nwardrobe', (cu, cw), (22.5, 9.4)); point(ab, 'Escalator', (u['e1'], .2), (24.8, 1.6)); say(ab, 5.1, 4.6, 'Tuesday\n(below)', size=8, bold=True); say(ab, 5.1, -3.4, 'Sunday (above)', size=8, bold=True); say(ab, 25.5, 21.6, 'to\nWednesday', size=8); bar(ab, -23, -18.6, 10)

# (c) Wednesday and Thursday
ground(ac, T); ground(ac, H); yard(ac)
for r in ((26.1, 33.1, 45, 95), (-33, -26.8, 45, 87), (-25, -9, 61.6, 65.6), (-69.4, -57.4, 48, 79.5)): rect(ac, r, fc='#c4c4c4', ec='none', zorder=2)
roofs(ac, T); roofs(ac, H); track(ac); [rect(ac, r, fc=ORANGE, ec='#333333', lw=.6, zorder=6) for r in ((den[0], den[1], den[2], 78.65), (den[0], den[1], 78.65, den[3]), D['loft'])]
rect(ac, (-3.9, .6, 61.6, 65.6), fc='#c9b79a', ec='#333333', lw=.6, zorder=6); [bags(ac, d) for d in (T, H, D)]; trunks(ac, 'ef')
frame(ac, -96.5, 56, 43.2, 96.8); panel(ac, '(c)')
say(ac, -81, 60, 'Pizza\nJubilee'); say(ac, -81, 86, 'Upper\nRoom'); say(ac, -63.7, 87, 'Choir\nLoft'); say(ac, -63.6, 58, 'Lot', size=8); say(ac, -45.8, 58.7, 'Church', size=8); say(ac, -29.9, 90.4, 'Library', size=8); say(ac, -51.8, 66.4, 'Dead end', size=8)
say(ac, 13, 79.6, 'Bins', size=8); say(ac, 12.6, 68.4, 'Bins', size=8); say(ac, 42.8, 81.3, 'Green\nhouse', size=8); say(ac, 42.8, 58.5, 'Red\nhouse', size=8); say(ac, 9.1, 90.7, 'Barn', size=8); point(ac, 'Crossing', (-1.6, 65.6), (-1.2, 73.2), size=8); say(ac, 29.6, 72, 'Street', size=8, rotation=90); say(ac, -29.9, 70, 'Street', size=8, rotation=90); bar(ac, -13.5, 93.5, 10)

# What the marks mean, in the space the yard leaves
key = fig.add_axes([.44, .335, .56, .145]); key.axis('off'); key.set_xlim(0, 2); key.set_ylim(4.7, -.3); marks = [
    (lambda x, y: key.plot([x - .05, x + .05], [y, y], color=BLUE, lw=1.6), 'Old line, on or under the ground'), (lambda x, y: key.plot([x - .05, x + .05], [y, y], color=VERM, lw=1.6), 'High line'), (lambda x, y: key.plot(x, y, 's', ms=7, mfc=GREEN, mec='#333333', mew=.6), 'Station'),
    (lambda x, y: key.plot(x, y, 's', ms=7, mfc=ORANGE, mec='#333333', mew=.6), 'Deacon Possum’s'), (lambda x, y: key.plot(x, y, 's', ms=7, mfc='#8c8c8c', mec='#333333', mew=.6), 'Something to climb'),
    (lambda x, y: (key.plot(x, y, 's', ms=8.2, mfc='white', mec=PINK, mew=1.4), key.text(x, y, 'a', ha='center', va='center_baseline', fontsize=7, color='#7a2f5a', fontweight='bold')), 'Trunk: same letter,\nsame inside'), (lambda x, y: key.plot(x, y, 'v', ms=5.5, mfc=BLACK, mec='white', mew=.6), 'Luggage comes out'), (lambda x, y: key.plot(x, y, 'o', ms=7, mfc=SKY, mec='#333333', mew=.6), 'Bounce pad')]
ROW = [(.06, 0), (.06, 1), (.06, 2), (.06, 3), (.06, 4), (1.2, 1), (1.2, 2.35), (1.2, 3.35)]
for (draw, words), (x, y) in zip(marks, ROW): draw(x, y); key.text(x + .09, y, words, va='center', fontsize=8.5, linespacing=1.)
fig.savefig(os.path.join(HERE, 'map.png'), facecolor='white'); plt.close(fig)

# Deacon Possum's, with what there is to play
fig, ax = plt.subplots(figsize=(7, 6.2)); X0, X1, W0, WM, W1 = den[0], den[1], den[2], D['door'][2], den[3]
rect(ax, (X0, X1, W0, WM), fc='#f6e3b8', ec='none', zorder=1); rect(ax, (X0, X1, WM, W1), fc='#dbe9f6', ec='none', zorder=1); rect(ax, D['loft'], fc='#f0dbe7', ec='none', zorder=1)
def wall(p, gap=None):   # a wall, with a way through it if there is one
    (a, b), (c, d) = p
    for q in ([p] if gap is None else [((a, b), (gap[0] if b == d else a, b if b == d else gap[0])), ((gap[1] if b == d else a, b if b == d else gap[1]), (c, d))]): ax.plot([q[0][0], q[1][0]], [q[0][1], q[1][1]], color=BLACK, lw=2.2, zorder=6, solid_capstyle='projecting')
way = lambda q: (q[0] - q[1], q[0] + q[1]); LD = D['loft_door']; LO = D['loft']
wall(((X0, W0), (X1, W0))); wall(((X0, W0), (X0, W1))); wall(((X0, WM), (X1, WM)), way(D['door'])); wall(((X0, W1), (LO[1], W1)))
FRONT = (62.8, 66.2); wall(((X1, W0), (X1, WM)), FRONT); wall(((X1, WM), (X1, W1)), way(LD)); wall(((X1, LO[2]), (LO[1], LO[2]))); wall(((LO[1], LO[2]), (LO[1], W1)))
for d in (D, U, C):
    for s in d['solids']:
        r = (s['u0'], s['u1'], s['w0'], s['w1']) if s['k'] == 'box' else (s['u'] - s['r'], s['u'] + s['r'], s['w'] - s['r'], s['w'] + s['r'])
        if r[0] < X0 - .05 or r[2] < W0 - .05 or r[3] > W1 + .05 or r[1] > LO[1] + .02 or min(r[1] - r[0], r[3] - r[2]) < .32 and max(r[1] - r[0], r[3] - r[2]) > 5 or (r[1] - r[0]) * (r[3] - r[2]) > 60 or r[0] > X1 and r[2] < LO[2] or s['y0'] > -3: continue
        ax.add_patch(Circle((s['u'], s['w']), s['r'], fc='#a8a8a8', ec='#333333', lw=.5, zorder=3) if s['k'] == 'round' else Rectangle((r[0], r[2]), r[1] - r[0], r[3] - r[2], fc='#a8a8a8', ec='#333333', lw=.5, zorder=3))
for q in D['decks']:
    if q['name'] == 'd_stage': rect(ax, (q['tab'][0][0], q['tab'][-1][0], q['lo'][0][1], q['hi'][0][1]), fc='#d9c08a', ec='#333333', lw=.5, zorder=2)
PLAY = [('band', 'The band'), ('roo', 'The Unpouchables'), ('mole', 'Mind the Moles'), ('claw', 'The Rapture'), ('ski', 'Ski Ball'), ('pilgrim', 'Pilgrim’s Progress'), ('shop', 'The counter'), ('plate', 'The Collection Plate'), ('wheels', 'A Wheel in a Wheel'), ('fish', 'Fishers of Men'), ('babel', 'Babel'), ('flood', 'The Flood'), ('roll', 'The Roll'), ('hens', 'The Henarmonium'), ('tail', 'The Possum’s Tail'), ('drums', 'The Baggage Claim'), ('line', 'The Washing Line'), ('hotel', 'The Grand Hotel'), ('angel', 'The Recording Angel')]
cab = {c['id']: c['at'] for d in (D, U, C) for c in d['cabs']}; cab['flood'] = [np.mean([cab['flood%d' % i][k] for i in range(4)]) for k in (0, 1)]
for i, (k, n) in enumerate(PLAY): ax.plot(*cab[k], 'o', ms=12.5, mfc=(ORANGE, SKY, PINK)[(i > 6) + (i > 12)], mec=BLACK, mew=.8, zorder=10); ax.text(*cab[k], str(i + 1), ha='center', va='center_baseline', fontsize=8, fontweight='bold', zorder=11)
frame(ax, X0 - 1.2, LO[1] + 1.2, W0 - 1.2, W1 + 1.2); [s.set_visible(False) for s in ax.spines.values()]
say(ax, -79.6, 57.2, 'Pizza Jubilee', bold=True); say(ax, -80.6, 87.0, 'Upper Room', bold=True)
ax.text(-63.8, LO[2] - .9, 'Choir Loft', ha='center', va='bottom', fontweight='bold'); ax.annotate('From\nThursday', (X1 - .6, 64.5), (X1 + 4.2, 64.5), ha='left', va='center', arrowprops=dict(arrowstyle='->', lw=1.1)); bar(ax, -68.5, 76, 5)
for k, (h, a, b) in enumerate((('Pizza Jubilee', 0, 7), ('Upper Room', 7, 13), ('Choir Loft', 13, 19))):
    y = .985 - (0, .379, .714)[k]; ax.text(1.03, y, h, transform=ax.transAxes, fontweight='bold', va='top')
    for j in range(a, b): ax.text(1.03, y - .044 * (j - a + 1), '%d' % (j + 1), transform=ax.transAxes, va='top'); ax.text(1.09, y - .044 * (j - a + 1), PLAY[j][1], transform=ax.transAxes, va='top')
fig.savefig(os.path.join(HERE, 'map-jubilee.png'), facecolor='white'); plt.close(fig); print('map.png, map-jubilee.png')
