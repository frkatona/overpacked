"""The colours of an evening between two rounds: the first scheme's, an hour later. What the sun reached goes violet and blue, what the lamps reach stays warm, and nothing shouts.
make_yard.py asks for it; run by itself it puts the scheme into look.json without building the yard again:  python tools/dusk.py"""
import json, os
def rgb(h): return [int(h[i:i + 2], 16) for i in (0, 2, 4)]
def mix(a, b, k): return ''.join('%02x' % round(x + (y - x) * k) for x, y in zip(rgb(a), rgb(b)))
def calm(h, k):   # less of its colour
    r = rgb(h); g = .3 * r[0] + .59 * r[1] + .11 * r[2]; return ''.join('%02x' % round(x + (g - x) * k) for x in r)
def dusk(A):
    lit = ('glow', 'warn', 'bad', 'skin', 'gold')
    kinds = {k: ([mix(v[0], '10123c', .5), mix(calm(v[1], .22), '3a4288', .34), mix(calm(v[2], .12), 'ffd2a0', .3)] if k not in lit else [mix(v[0], '10123c', .25), v[1], v[2]]) for k, v in A['kinds'].items()}
    kinds.update(ink=['0c0e26'] * 3, ground=['1c2450', '3c5488', '8ca4c0'], ground2=['242a58', '4c6090', 'a4b4c4'], glow=['d08a30', 'ffd070', 'fff4c8'], tree=['0c2036', '1c4650', '3c7868'], turf=['12283c', '2c5850', '6c9468'], fog=['4c4a80', '8a78a4', 'd8a8a4'])
    return dict(sky=['0e1236', '262a66', '5a4a8c', 'b0709a', 'f4b088'], moon=['fff6dc', 'f0dcb8', 'c0a88c'], cloud=['6a5a9c', '3a3470'], ridge=['7468a0', '4a4680', '262a58'], fog=['d8a8a4', '8a78a4', '4c4a80'], ink='0c0e26', kinds=kinds)
if __name__ == '__main__':
    p = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'look.json'); d = json.load(open(p)); d['schemes']['N'] = dusk(d['schemes']['A']); json.dump(d, open(p, 'w')); print('DUSK', len(d['schemes']), 'schemes')
