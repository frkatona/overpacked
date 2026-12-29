"""What Deacon Possum's sounds like: the machines, the band's one song, the tune that plays when the band doesn't, and THE UNPOUCHABLES. Run with Blender's own Python. All of it is made up here, note by note."""
import numpy as np, wave, os
R = 44100; OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'audio'); rng = np.random.default_rng(1961); hz = lambda n: 440 * 2 ** ((n - 69) / 12); t = lambda d: np.arange(int(R * d)) / R
step = lambda e: np.round(np.clip(e, 0, 1) * 15) / 15
def sq(n, d, v=1., duty=.25, fall=3., wob=0., slide=0.): q = t(d); ph = np.cumsum(hz(n + slide * q / d) * (1 + wob * np.sin(2 * np.pi * 5.5 * q) * np.minimum(1, q / .25)) / R) % 1; return np.where(ph < duty, 1., -1.) * step(np.exp(-fall * q / d)) * v
def tri(n, d, v=1.): q = t(d); ph = (hz(n) * q) % 1; return np.round((np.abs(ph * 4 - 2) - 1) * 8) / 8 * np.minimum(1, (d - q) / .01) * v
def hiss(d, rate, v=1., fall=6.): n = int(R * d); k = max(1, int(R / rate)); return np.repeat(rng.choice([-1., 1.], n // k + 1), k)[:n] * step(np.exp(-fall * t(d)[:n] / d)) * v
def kick(v=1., f=150): q = t(.16); return np.round(np.sin(2 * np.pi * np.cumsum(f * np.exp(-q * 26) + 42) / R) * 8) / 8 * np.exp(-q * 16) * v
def low(x, f): X = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(X / (1 + (q / f) ** 2), len(x))
def pluck(n, d, v=1.): q = t(d); f = hz(n); x = sum(np.sin(2 * np.pi * f * k * q * (1 + .0004 * k)) * np.exp(-q * (3.5 + 2.6 * k)) / k ** .8 for k in range(1, 9)); return (x + np.pad(rng.standard_normal(180) * .5, (0, len(q) - 180))) * v * np.minimum(1, (d - q) / .01)
def mix(*p):
    n = max(int(a * R) + len(x) for a, x in p); o = np.zeros(n)
    for a, x in p: i = int(a * R); o[i:i + len(x)] += x
    return o
def crush(x, bits=5, rate=11025): k = max(1, int(R / rate)); n = len(x); x = np.repeat(x[::k], k)[:n]; q = 2 ** (bits - 1); return np.round(x / (np.abs(x).max() + 1e-9) * q) / q
def save(name, x, v=.7, two=None):
    a = np.stack([x, two], 1) if two is not None else x; a = a / (np.abs(a).max() + 1e-9) * v; w = wave.open(os.path.join(OUT, name + '.wav'), 'wb'); w.setnchannels(2 if two is not None else 1); w.setsampwidth(2); w.setframerate(R); w.writeframes((a * 32767).astype('<i2').tobytes()); w.close()
def sweep(a, b, d, v=1., duty=.5, bend=1.): q = t(d); f = a + (b - a) * (q / d) ** bend; return np.where(np.cumsum(f) / R % 1 < duty, 1., -1.) * step(1 - q / d) * v
# THE UNPOUCHABLES
save('roo_hit', crush(mix((0, hiss(.09, 9000, .9, 5)), (0, sweep(320, 90, .09, .7)))), .6); save('roo_big', crush(mix((0, hiss(.24, 5200, 1., 4)), (0, kick(1.4, 260)), (.03, sweep(210, 40, .22, .7)))), .75); save('roo_hop', crush(sweep(170, 620, .16, 1., .25, .7)), .34); save('roo_hurt', crush(mix((0, sweep(520, 150, .16, .8, .3)), (0, hiss(.1, 6000, .5)))), .5)
save('roo_gift', crush(mix(*[(i * .035, sq(60 + n, .09, .8, .25, 2)) for i, n in enumerate((0, 7, 12, 16, 19, 24, 28, 31))], (.28, hiss(.3, 12000, .5, 3)))), .6); save('roo_zap', crush(mix((0, sweep(1500, 180, .2, .7, .125, .5)), (0, hiss(.14, 14000, .6)))), .5); save('roo_down', crush(mix((0, kick(1.1, 120)), (.02, hiss(.12, 2600, .5)))), .55)
save('roo_pick', crush(mix((0, sq(76, .05)), (.05, sq(83, .09)))), .4); save('roo_coin', crush(mix((0, sq(83, .07, 1, .5, 1)), (.07, sq(88, .34, 1, .5, 4)))), .45); save('roo_go', crush(mix(*[(i * .13, sq(n, .12, .8, .5, 2)) for i, n in enumerate((72, 72, 79))], (.4, sq(84, .3, .8, .5, 3)))), .5)
save('roo_boss', crush(mix(*[(i * .24, mix((0, sq(n, .24, .9, .5, 1.4)), (0, sq(n - 12.2, .24, .7, .25, 1.4)))) for i, n in enumerate((45, 44, 45, 51))], (.96, sq(39, .8, 1, .5, 2, .02)))), .6); save('roo_clear', crush(mix(*[(i * .11, sq(n, .16, .8, .25, 2)) for i, n in enumerate((67, 71, 74, 79, 74, 79, 83, 86))], (.88, sq(79, .8, .6)), (.88, sq(83, .8, .6)), (.88, sq(91, .8, .7, .5, 3, .01)))), .55)
# The others
save('mole_up', crush(sweep(420, 980, .08, 1., .5)), .22); save('mole_hit', crush(mix((0, kick(1.2, 200)), (.02, sweep(1300, 420, .2, .8, .3, .6)), (0, hiss(.05, 9000, .7)))), .65); save('mole_miss', crush(mix((0, kick(1., 90)), (0, hiss(.06, 1800, .5)))), .5)
q = t(1.2); save('loop_ball', low(rng.standard_normal(len(q)), 420) * (1 + .35 * np.sin(2 * np.pi * 10 * q)) + .1 * np.sin(2 * np.pi * 63.3333 * q), .5)
bell = lambda f, d: sum(np.sin(2 * np.pi * f * m * t(d)) * np.exp(-t(d) * k) * a for m, k, a in ((1, 4, 1), (2.76, 7, .6), (5.4, 11, .35), (8.9, 18, .2))); save('ski_ring', mix((0, bell(1180, .9)), (.12, bell(1180, .9)), (.24, bell(1570, 1.1))), .5); save('ski_drop', crush(mix((0, kick(.9, 130)), (.1, kick(.6, 110)), (.17, kick(.4, 100))), 6, 16000), .5); save('ski_ding', bell(1320, .5), .35)
q = t(.6); save('loop_claw', crush(.7 * np.sign(np.sin(2 * np.pi * 116.6667 * q)) * (.7 + .3 * np.sin(2 * np.pi * 25 * q)) + .4 * np.sign(np.sin(2 * np.pi * 233.3333 * q)), 5, 9000), .3); save('claw_grab', crush(mix((0, hiss(.05, 7000, .9)), (.03, sweep(300, 120, .12, .8)), (.14, hiss(.05, 5000, .7)))), .5)
save('tickets', crush(mix(*[(i * .062, mix((0, hiss(.026, 8000, .8, 3)), (.012, sq(64, .02, .4, .5, 1)))) for i in range(12)]), 5, 14000), .5); q = t(.34); save('servo', crush(np.sign(np.sin(2 * np.pi * np.cumsum(np.interp(q, [0, .06, .26, .34], [70, 210, 190, 60])) / R)) * np.interp(q, [0, .03, .28, .34], [0, 1, .8, 0]) + hiss(.34, 3000, .25, 2), 5, 9000), .32)
q = t(.9); save('giggle', crush(sum(np.where(np.cumsum((380 + 120 * np.exp(-((q - a) * 26) ** 2)) * (1 + .5 * (i % 2 == 0) * .2)) / R % 1 < .3, 1., -1.) * np.exp(-((q - a) * 30) ** 2) * (1 - i * .13) for i, a in enumerate((.06, .2, .33, .45, .56, .66))), 4, 7000), .3)
# The band's one song. It's a hymn, or it was before the Deacon had it; the machine that plays it has been left on since 1961 ----------------------------------------------------------------------------------------
B = 60 / 118; P = []; tune_ = [(0, 67, 1), (1, 71, .5), (1.5, 74, 1), (2.5, 76, .5), (3, 74, 1), (4, 71, .5), (4.5, 72, .5), (5, 71, .5), (5.5, 69, .5), (6, 67, 2), (8, 69, 1), (9, 72, .5), (9.5, 76, 1), (10.5, 78, .5), (11, 76, 1), (12, 74, .5), (12.5, 73, .5), (13, 74, .5), (13.5, 71, .5), (14, 69, 2)]
for turn in range(2):
    for b, n, d in tune_: P += [((b + 16 * turn) * B, pluck(n + (12 if turn and b >= 8 else 0), max(.3, B * d * 1.6), .9)), ((b + 16 * turn + .02) * B, sq(n - 12.12, B * d, .12, .5, 2, .01))]
    for i, r in enumerate((43, 43, 48, 43, 50, 48, 50, 43)): b = i * 2 + turn * 16; P += [(b * B, tri(r - 0, B * .9, .8)), ((b + 1) * B, tri(r + 7 if i % 2 == 0 else r - 5, B * .8, .6))] + [((b + k) * B, pluck(r + o, .3, .32)) for k, o in ((.5, 16), (.75, 19), (1.5, 24), (1.75, 19))]
    for i in range(32): P.append(((i * .5 + turn * 16) * B, hiss(.05 if i % 2 else .09, 9000 if i % 2 else 5000, .3 if i % 2 else .42, 5)))
x = mix(*P, (32 * B, mix((0, pluck(67, 1.6)), (0, pluck(71, 1.6)), (0, pluck(74, 1.6)), (0, tri(43, 1.2, .8))))); n = len(x); sp = 1 + .006 * np.sin(2 * np.pi * .9 * np.arange(n) / R) + .004 * np.sin(2 * np.pi * 3.7 * np.arange(n) / R); k = int(R * 2.6); sp[-k:] *= np.linspace(1, .32, k) ** 1.2; x = np.interp(np.cumsum(sp), np.arange(n), x, right=0); save('joyful', crush(np.tanh(low(x, 5200) * 1.4), 6, 16000), .8); print('joyful %.1f s' % (n / R))
# Loops ----------------------------------------------------------------------------------------
def tune(name, bpm, beats, parts, echo):
    B = 60 / bpm; n = int(beats * B * R); L, Q = np.zeros(n), np.zeros(n)
    for b, x, p in parts:
        for d, v in ((0, 1.), (echo * B, .26)): i = (int(b * B * R + d * R) + np.arange(len(x))) % n; np.add.at(L, i, x * v * (1 - max(0, p if d == 0 else -p))); np.add.at(Q, i, x * v * (1 + min(0, p if d == 0 else -p)))
    save(name, np.tanh(L * .5), .62, np.tanh(Q * .5)) if 0 else save(name, L, .62, Q)
# Inside, when nobody plays: a waltz for an empty room, on a machine with three good notes, and the other machines asking for company
B = 60 / 92; P = []
for i, r in enumerate((41, 41, 46, 41, 48, 46, 41, 48, 41, 41, 46, 47, 48, 43, 41, 41)): P += [(i * 3, tri(r, B * .9, .6), 0)] + [(i * 3 + k, sq(r + o, B * .4, .13, .25, 4), .3 * (-1) ** k) for k in (1, 2) for o in (24, 28, 31 if r != 47 else 30)]
for b, n, d in ((0, 77, 2), (2, 81, 1), (3, 84, 2), (5, 81, 1), (6, 82, 1.5), (7.5, 81, .5), (8, 79, 1), (9, 77, 3), (12, 79, 2), (14, 82, 1), (15, 86, 2), (17, 82, 1), (18, 81, 3), (21, 79, 3), (24, 77, 2), (26, 81, 1), (27, 84, 2), (29, 89, 1), (30, 86, 1.5), (31.5, 84, .5), (32, 82, 1), (33, 83.3, 3), (36, 84, 2), (38, 81, 1), (39, 79, 2), (41, 76, 1), (42, 77, 5)): P += [(b, sq(n, B * d, .24, .125, 3.4, .014), -.2), (b + .04, sq(n + .16, B * d, .1, .5, 3.4, .02), .4)]
for b, k in ((7, 0), (19, 1), (28.5, 2), (40, 0), (45, 1)): P += [(b + i * .11, sq(n, .07, .07, .5, 2), .8 if k % 2 else -.8) for i, n in enumerate(((84, 88, 91, 96), (96, 91, 88, 91, 96, 100), (72, 79, 84, 79, 84, 91))[k])]
tune('tune_jubilee', 92, 48, P, .5)
# THE UNPOUCHABLES: sixteen bars of getting on with it. E minor, 148 beats a minute
B = 60 / 148; P = []; bass = [(28, 28, 40, 28), (28, 31, 33, 35), (24, 24, 36, 24), (26, 26, 38, 30)] * 4
for i, bar in enumerate(bass):
    for k in range(8): P.append((i * 4 + k * .5, sq(bar[k // 2] + (12 if k % 2 else 0), B * .45, .42, .5, 2.5), 0))
    P += [(i * 4 + k, kick(1.1), 0) for k in (0, 1.5, 2)] + [(i * 4 + k, hiss(.12, 6000, .5, 5), .1) for k in (1, 3)] + [(i * 4 + k * .5, hiss(.03, 13000, .16, 3), -.3) for k in range(8)] + ([(i * 4 + 3 + k * .25, hiss(.07, 5000 - k * 700, .5, 4), 0) for k in range(4)] if i % 4 == 3 else [])
lead = [(0, 76, 1), (1, 79, .5), (1.5, 81, 1), (2.5, 79, .5), (3, 76, 1), (4, 74, .5), (4.5, 76, 1.5), (6, 71, 2), (8, 72, 1), (9, 76, .5), (9.5, 79, 1), (10.5, 76, .5), (11, 72, 1), (12, 74, 1), (13, 78, 1), (14, 81, 1), (15, 78, 1)]; two = [(0, 83, 1.5), (1.5, 81, .5), (2, 79, 1), (3, 81, 1), (4, 83, .5), (4.5, 86, 1.5), (6, 83, 2), (8, 84, 1.5), (9.5, 83, .5), (10, 81, 1), (11, 79, 1), (12, 81, .75), (12.75, 78, .75), (13.5, 74, .5), (14, 75, 2)]
for turn, m in enumerate((lead, lead, two, two)):
    for b, n, d in m: P += [(b + turn * 16, sq(n, B * d, .3, .25, 2.2, .01), .15), (b + turn * 16, sq(n - (12 if turn % 2 == 0 else 5), B * d, .16, .125, 2.2), -.4)]
tune('tune_roo', 148, 64, P, .75); print('ARCADE sounds done')
# PILGRIM'S PROGRESS, the ski ball that goes the long way ----------------------------------------------------------------------------------------
q = t(1.3); save('chime', sum(a * np.sin(2 * np.pi * hz(72) * m * q) * np.exp(-q * k) for m, a, k in ((1, 1, 3.2), (2.756, .42, 7), (5.404, .2, 14))) + np.pad(rng.standard_normal(90) * .25, (0, len(q) - 90)), .5)
save('psalm', crush(mix((0, hiss(.05, 3600, .8, 5)), (.004, kick(.6, 190))), 6, 16000), .42); save('boing', crush(sum(np.where(np.cumsum(150 + 260 * q_ + 90 * np.sin(2 * np.pi * 17 * q_) * np.exp(-q_ * 3)) / R % 1 < .4, 1., -1.) * np.exp(-q_ * 4.5) for q_ in (t(.7),)), 5, 11000), .45)
q = t(2.6); save('gong', crush(sum(a * np.sin(2 * np.pi * f * q * (1 + .002 * np.sin(2 * np.pi * 4 * q))) * np.exp(-q * k) for f, a, k in ((131, 1, 1.2), (187, .7, 1.6), (262, .6, 2), (371, .5, 2.4), (523, .4, 3.5), (789, .25, 5))), 7, 18000), .7)
save('toot', crush(mix((0, mix((0, sq(79, .16, .5, .5, 1)), (0, sq(83, .16, .5, .5, 1)))), (.22, mix((0, sq(79, .42, .5, .5, 1.5, .01)), (0, sq(83, .42, .5, .5, 1.5, .01))))), 5, 12000), .3); q = t(.95); save('boom', crush(np.tanh(low(rng.standard_normal(len(q)), 900) * np.exp(-q * 7) * 9) + 1.2 * np.sin(2 * np.pi * np.cumsum(110 * np.exp(-q * 9) + 34) / R) * np.exp(-q * 4), 6, 14000), .85)
q = t(.8); save('loop_fuse', low(rng.standard_normal(len(q)), 6000) * (.6 + .4 * (rng.random(len(q) // 400 + 1).repeat(400)[:len(q)])), .22); q = t(1.4); save('whoosh', low(rng.standard_normal(len(q)), 2600) * np.sin(np.pi * q / 1.4) ** 1.5 * (.5 + .5 * np.sin(2 * np.pi * np.cumsum(np.interp(q, [0, 1.4], [9, 34])) / R)), .5)
save('anvil', mix((0, bell(640, .9)), (0, kick(1.6, 170)), (0, hiss(.04, 9000, .8))), .7); q = t(.46); save('cluck', crush(sum(np.where(np.cumsum(420 + 520 * np.exp(-((q - a) * 40) ** 2)) / R % 1 < .35, 1., -1.) * np.exp(-((q - a) * w_) ** 2) * v_ for a, w_, v_ in ((.05, 40, .7), (.15, 40, .7), (.3, 17, 1.))), 5, 10000), .42); save('ratchet', crush(mix((0, hiss(.018, 7000, .9, 4)), (.01, sq(57, .02, .4, .5, 1))), 5, 14000), .25)
save('glory', crush(mix(*[(i * .09, mix((0, sq(n, .3, .6, .25, 2.4)), (0, sq(n + 12, .2, .3, .125, 3)))) for i, n in enumerate((67, 71, 74, 79, 83, 86, 91))], *[(.72, sq(n, 1.6, .5, .25, 1.6, .012)) for n in (67, 74, 79, 83, 91)], (.72, bell(1568, 1.6) * .6)), 6, 18000), .6); print('and the long way')
# THE UPPER ROOM: five games, and a tune for a place where nobody means any harm ----------------------------------------------------------------------------------------
save('clink', mix((0, bell(2350, .22) * .8), (.012, bell(3120, .16) * .5), (0, hiss(.012, 14000, .4))), .4); save('plop', crush(mix((0, sweep(240, 900, .1, .8, .5, 2.)), (.1, sweep(500, 1250, .06, .4, .5, 1.5))), 6, 16000), .4)
q = t(.7); save('splash', low(rng.standard_normal(len(q)), 5200) * np.exp(-q * 6) * (1 - np.exp(-q * 60)), .6); save('snap', crush(mix((0, hiss(.03, 15000, 1., 4)), (.01, sweep(2400, 160, .16, .9, .25, .4)), (.16, kick(.8, 90)))), .6)
q = t(.3); save('swish', low(rng.standard_normal(len(q)), 7000) * np.sin(np.pi * np.minimum(1, q / .3)) ** .7 * np.exp(-q * 5), .45); save('rim', mix((0, bell(410, .4)), (0, bell(655, .3) * .6), (0, kick(.5, 210))), .45)
save('brick', crush(mix((0, kick(1.3, 130)), (0, hiss(.05, 3200, .7, 5)), (.05, hiss(.05, 1500, .25, 5))), 6, 16000), .6); save('crack', crush(mix((0, hiss(.05, 11000, 1., 5)), (.05, hiss(.12, 4200, .6, 5)), (.1, kick(.5, 100))), 5, 13000), .5)
def pipes(notes, d, v=1.): q = t(d); return sum(np.sin(2 * np.pi * hz(n) * h * q * (1 + .0006 * i)) * a for i, n in enumerate(notes) for h, a in ((.5, .3), (1, 1.), (2, .55), (3, .25), (4, .22), (8, .08))) * np.minimum(1, q / .03) * np.minimum(1, (d - q) / .12) * (1 + .05 * np.sin(2 * np.pi * 6.2 * q)) * v
save('organ', mix((0, pipes((53, 60, 65, 69), 1.1)), (1.05, pipes((53, 58, 62, 70), .5)), (1.5, pipes((53, 60, 65, 69, 77), 1.3))), .55); save('amen', mix((0, pipes((58, 62, 65, 70), .55)), (.5, pipes((53, 60, 65, 69), .95))), .5)
q = t(3.2); save('thunder', np.tanh(low(rng.standard_normal(len(q)), 260) * (np.exp(-q * 1.6) + .7 * np.exp(-((q - .7) * 3) ** 2) + .5 * np.exp(-((q - 1.6) * 3) ** 2)) * 9), .85)
q = t(.5); k = np.zeros(len(q)); [k.__setitem__(slice(int(i * R / 24), int(i * R / 24) + 260), rng.standard_normal(260) * np.exp(-np.arange(260) / 60)) for i in range(12)]; save('loop_reel', low(k, 7000), .4)
q = t(1.); x = low(rng.standard_normal(len(q)), 8000) - low(rng.standard_normal(len(q)), 900); save('loop_jet', x * (.85 + .15 * np.sin(2 * np.pi * 7 * q)), .3); q = t(.6); save('flutter', low(rng.standard_normal(len(q)), 3000) * np.maximum(0, np.sin(2 * np.pi * 13 * q)) ** 2 * np.exp(-q * 2.2), .5)
# A shuffle in F for a small organ, a walking bass and somebody clapping: sixteen bars, 116 beats a minute
B = 60 / 116; P = []; roots = (41, 41, 46, 41, 41, 38, 43, 48, 41, 45, 46, 47, 48, 48, 41, 48); kinds = {41: (57, 60, 65), 46: (58, 62, 65), 38: (57, 62, 66), 43: (59, 62, 65), 48: (58, 60, 64), 45: (57, 61, 67), 47: (59, 62, 68)}
for i, r in enumerate(roots):
    nx = roots[(i + 1) % 16]; third = 3 if r in (47,) else 4
    for k, n in enumerate((r, r + third, r + 7, nx + (1 if nx < r + 7 else -1))): P.append((i * 4 + k, tri(n, B * .82, .62), 0))
    for k in (0, 1, 2, 3): P.append((i * 4 + k + .67, sum(sq(n, B * .28, .1, .5, 2.4) for n in kinds[r]), .35))
    P += [(i * 4 + k, hiss(.05, 4200, .4, 6), -.3) for k in (1, 3)] + [(i * 4 + k + o, hiss(.02, 13000, .12, 4), .2) for k in range(4) for o in (0, .67)]
for b, n, d in ((0, 72, .67), (.67, 74, .33), (1, 77, 1.6), (3, 74, .67), (3.67, 72, .33), (4, 69, 1.6), (6, 72, .67), (6.67, 69, .33), (7, 67, 1), (8, 70, .67), (8.67, 74, .33), (9, 77, 1), (10, 79, .67), (10.67, 77, .33), (11, 74, 1), (12, 77, 2.6), (16, 81, .67), (16.67, 79, .33), (17, 77, 1), (18, 74, .67), (18.67, 72, .33), (19, 69, 1), (20, 66, 1.6), (22, 69, .67), (22.67, 72, .33), (23, 74, 1), (24, 74, .67), (24.67, 71, .33), (25, 67, 1), (26, 71, .67), (26.67, 74, .33), (27, 77, 1), (28, 76, 1.6), (30, 72, .67), (30.67, 74, .33), (31, 76, 1),
    (32, 77, .67), (32.67, 77, .33), (33, 81, 1.6), (35, 79, .67), (35.67, 77, .33), (36, 79, 1), (37, 76, 1), (38, 73, 2), (40, 74, .67), (40.67, 77, .33), (41, 82, 1.6), (43, 81, 1), (44, 80, .67), (44.67, 77, .33), (45, 74, 1), (46, 71, 2), (48, 72, .67), (48.67, 77, .33), (49, 81, 1), (50, 84, 1.6), (52, 82, .67), (52.67, 81, .33), (53, 79, 1), (54, 76, 2), (56, 77, 3), (60, 72, .67), (60.67, 74, .33), (61, 75, .67), (61.67, 76, .33)): P += [(b, sq(n, B * d, .24, .25, 2., .008), -.12), (b, sq(n - 12, B * d, .1, .5, 2.), .3)]
tune('tune_upper', 116, 64, P, .67); print('and the Upper Room')
