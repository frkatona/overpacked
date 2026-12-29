"""Where each copy saw everybody, against where they said they were:  python compare.py host.log guest.log ...   from runs with --see"""
import sys, bisect, math
own, seen = {}, []
for f in sys.argv[1:]:
    for l in open(f, encoding='utf8', errors='ignore'):
        if l.startswith('SEE '):
            _, t, n, x, y, z, mine, down, hp = l.split(); q = (float(t), (float(x), float(y), float(z)), int(down)); own.setdefault(n, []).append(q) if mine == '1' else seen.append((f.replace('\\', '/').split('/')[-1], n, *q))
out = {}
for f, n, t, p, d in seen:
    o = own.get(n, []); i = bisect.bisect([q[0] for q in o], t)
    if not 0 < i < len(o) or o[i][0] - o[i - 1][0] > .6: continue
    a, b = o[max(0, i - 2)], o[i]; out.setdefault((f, n), []).append((min(math.dist(p, q[1]) for q in o[max(0, i - 3):i + 1]), p))
bad = 0
for (f, n), v in sorted(out.items()):
    e = sorted(q[0] for q in v); went = max(math.dist(v[0][1], q[1]) for q in v); ok = e[len(e) // 2] < 1. and went > 3; bad += not ok
    print('SEEN %s %s saw %s: %d times, middle error %.2f m, 90%% within %.2f m, moved %.1f m' % ('ok  ' if ok else 'FAIL', f, n, len(v), e[len(e) // 2], e[int(len(e) * .9)], went))
print('SEEN', 'NOTHING' if not out else 'ALL GOOD' if not bad else '%d FAILED' % bad)
