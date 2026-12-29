"""What simulated hands get out of the five machines of the Upper Room, with the first rules and with the final ones. Reads odds_first.csv and odds_final.csv next to it, writes upper-room-odds.png and prints
the table for UPPER-ROOM.md. The data come from the game itself: --fun=odds --only=<machine> --dir=<folder> (tools/fun.gd)."""
import csv, os, re, statistics as st
import matplotlib as mpl; mpl.use('Agg')
import matplotlib.pyplot as plt
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE))
OKABE_ITO = ['#0072B2', '#D55E00', '#009E73', '#CC79A7', '#E69F00', '#56B4E9', '#000000']
mpl.rcParams.update({
    'font.family': 'sans-serif', 'font.sans-serif': ['Arial'], 'mathtext.fontset': 'dejavusans', 'font.size': 9, 'lines.linewidth': 1.25, 'axes.linewidth': .8,
    'axes.spines.top': False, 'axes.spines.right': False, 'axes.grid': False, 'xtick.direction': 'out', 'ytick.direction': 'out', 'xtick.top': False, 'ytick.right': False,
    'xtick.minor.visible': False, 'ytick.minor.visible': False, 'axes.prop_cycle': mpl.cycler(color=OKABE_ITO), 'legend.frameon': True, 'savefig.dpi': 300, 'savefig.format': 'png', 'savefig.bbox': 'tight'})
MACHINES = [('plate', 'Collection Plate', 'plate'), ('wheels', 'Wheel in a Wheel', 'wheels'), ('fish', 'Fishers of Men', 'fishers'), ('babel', 'Babel', 'babel'), ('flood', 'Flood', 'flood')]

def read(which):
    d = {}
    for r in csv.DictReader(open(os.path.join(HERE, 'odds_%s.csv' % which))): d.setdefault(r['machine'], {}).setdefault(float(r['skill']), []).append((float(r['score']), float(r['seconds'])))
    return d
def lamps(script): return [int(x) for x in re.search(r'func medals\(\) -> Array: return \[(.*?)\]', open(os.path.join(ROOT, 'scripts', script + '.gd'), encoding='utf-8').read()).group(1).split(',')]
def pays(n, m):   # Stall.pays_for in scripts/stall.gd
    if n <= 0: return 0
    if n < m[0]: return -int(-15 * n // m[0])
    if n < m[1]: return int(18 + 22 * (n - m[0]) / (m[1] - m[0]))
    return min(90, int(43 + 37 * (n - m[1]) / (m[2] - m[1])))
def weigh(script): q = re.search(r'func weigh\(\) -> float: return ([\d.]+)', open(os.path.join(ROOT, 'scripts', script + '.gd'), encoding='utf-8').read()); return float(q.group(1)) if q else 1.
first, final = read('first'), read('final')

fig, axes = plt.subplots(2, 3, figsize=(7., 4.3)); axes = axes.flatten()
for i, (key, name, script) in enumerate(MACHINES):
    ax = axes[i]
    for data, color, off, label in ((first, OKABE_ITO[1], -.012, 'First rules'), (final, OKABE_ITO[0], .012, 'Final rules')):
        ks = sorted(data[key]); q = [st.quantiles([s for s, _ in data[key][k]], n=4) for k in ks]; top = q[-1][1]
        mid = [a[1] / top for a in q]; ax.errorbar([k + off for k in ks], mid, [[(a[1] - a[0]) / top for a in q], [(a[2] - a[1]) / top for a in q]], fmt='o-', mfc='white', mec=color, color=color, ms=4.5, mew=1.2, elinewidth=1., capsize=0, label=label)
    ax.set_ylim(0, 2.1 if key == 'plate' else 1.25); ax.set_xlim(-.06, 1.06); ax.set_xticks([0, .5, 1]); ax.set_yticks([0, .5, 1, 1.5, 2] if key == 'plate' else [0, .5, 1])
    ax.text(-.02, 1.06, '(%s)' % 'abcde'[i], transform=ax.transAxes, ha='right', va='bottom', fontweight='bold'); ax.text(.02, 1.06, name, transform=ax.transAxes, ha='left', va='bottom')
    if i in (0, 3): ax.set_ylabel('Score (best hands = 1)')
    if i > 1: ax.set_xlabel('Skill of the simulated player')
axes[1].legend(loc='upper left', fontsize=8, handlelength=1.6, borderpad=.4)
ax = axes[5]; ends = []
for i, (key, name, script) in enumerate(MACHINES):
    m = lamps(script); ks = sorted(final[key]); y = [st.median(60 * round(pays(s, m) * weigh(script)) / t for s, t in final[key][k]) for k in ks]; ax.plot(ks, y, 'o-', mfc='white', color=OKABE_ITO[i], ms=4, mew=1.1); ends.append([y[-1], name.split()[0] if key != 'plate' else 'Plate', OKABE_ITO[i]])
ends.sort(); last = -99
for e in ends: last = max(e[0], last + 14.5); ax.annotate(e[1], (1.02, e[0]), xytext=(1.09, last), va='center', color=e[2], fontsize=8, annotation_clip=False)
ax.set_xlim(-.06, 1.06); ax.set_xticks([0, .5, 1]); ax.set_ylim(0, None); ax.set_xlabel('Skill of the simulated player'); ax.set_ylabel('Tickets per minute'); ax.text(-.02, 1.06, '(f)', transform=ax.transAxes, ha='right', va='bottom', fontweight='bold')
fig.tight_layout(w_pad=1.6, h_pad=1.4); fig.savefig(os.path.join(HERE, 'upper-room-odds.png'))

print('| Machine | Games | Lamps at | Called / Chosen / Kept, skill 0.0 | skill 0.2 | skill 0.6 | skill 1.0 | Seconds a game | First point after |'); print('|---|---|---|---|---|---|---|---|---|')
rows = list(csv.DictReader(open(os.path.join(HERE, 'odds_final.csv'))))
for key, name, script in MACHINES:
    m = lamps(script); share = lambda k: ' / '.join('%d%%' % round(100 * sum(s >= x for s, _ in final[key][k]) / len(final[key][k])) for x in m); sec = [t for v in final[key].values() for _, t in v]; one = [float(r['first_point_s']) for r in rows if r['machine'] == key and float(r['first_point_s']) >= 0]
    print('| %s | %d | %s | %s | %s | %s | %s | %.0f | %.1f s |' % (name, len(sec), ', '.join(map(str, m)), share(0.), share(.2), share(.6), share(1.), st.mean(sec), st.median(one)))
