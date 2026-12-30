"""The two tunes, on two square voices, a triangle and noise. Run with Blender's own Python, like make_audio.py."""
import numpy as np, wave, os
R = 44100; OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'audio'); rng = np.random.default_rng(4); hz = lambda n: 440 * 2 ** ((n - 69) / 12); t = lambda d: np.arange(int(R * d)) / R
def step(e): return np.round(np.clip(e, 0, 1) * 15) / 15   # sixteen loudnesses, as the old chips had
def sq(n, d, v=1., duty=.25, fall=3., wob=0.): q = t(d); ph = np.cumsum(hz(n) * (1 + wob * np.sin(2 * np.pi * 5.5 * q) * np.minimum(1, q / .25)) / R) % 1; return np.where(ph < duty, 1., -1.) * step(np.exp(-fall * q / max(d, .05)) * np.minimum(1, (d - q) / .012)) * v
def tri(n, d, v=1.): q = t(d); ph = (hz(n) * q) % 1; return np.round((np.abs(ph * 4 - 2) - 1) * 8) / 8 * np.minimum(1, (d - q) / .01) * v
def hiss(d, rate, v=1., fall=6.): n = int(R * d); k = max(1, int(R / rate)); return np.repeat(rng.choice([-1., 1.], n // k + 1), k)[:n] * step(np.exp(-fall * t(d)[:n] / d)) * v
def kick(v=1.): q = t(.16); return np.round(np.sin(2 * np.pi * np.cumsum(150 * np.exp(-q * 26) + 42) / R) * 8) / 8 * np.exp(-q * 16) * v
def tune(name, bpm, beats, parts, echo):
    n = int(beats * 60 / bpm * R); L, Q = np.zeros(n), np.zeros(n)
    for b, x, p in parts: i = (int(b * 60 / bpm * R) + np.arange(len(x))) % n; np.add.at(L, i, x * (1 - max(0, p))); np.add.at(Q, i, x * (1 + min(0, p)))
    k = int(echo * 60 / bpm * R); L, Q = L + .28 * np.roll(Q, k) + .1 * np.roll(L, 2 * k), Q + .28 * np.roll(L, k) + .1 * np.roll(Q, 2 * k); a = np.stack([L, Q], 1); a = np.tanh(a / np.abs(a).max() * 1.6) * .55; w = wave.open(os.path.join(OUT, name + '.wav'), 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(R); w.writeframes((a * 32767).astype('<i2').tobytes()); w.close(); print(name, round(n / R, 1), 's')
# The board: somebody thinking, late at night. C minor, 84 beats a minute.
B = 60 / 84; P = []; ch = [(36, (63, 67, 70)), (36, (63, 68, 72)), (41, (60, 63, 68)), (43, (59, 65, 68)), (36, (63, 67, 74)), (44, (60, 63, 67)), (38, (60, 65, 68)), (43, (59, 62, 68))] * 2
for i, (r, c) in enumerate(ch):
    b = i * 4; P += [(b, tri(r, B * 1.4, .8), 0), (b + 1.5, tri(r + 7, B * .4, .6), 0), (b + 2, tri(r + 12, B * .9, .65), 0), (b + 3, tri(r + (6 if i % 2 else 3), B * .4, .6), 0), (b + 3.5, tri(r + (5 if i % 2 else 1), B * .4, .6), 0)]
    P += [(b + 1 + j * .5 + (2 if j > 2 else 0) * .25, sq(c[j % 3], B * .45, .2, .125, 4), -.45 + .3 * j) for j in range(5)] + [(b + k, hiss(.05, 9000, .10), .3) for k in (1, 2, 3)] + [(b + 2, hiss(.12, 3500, .13), -.2)]
for s in (0, 32):
    for b, n, d in ((2, 79, 1), (3, 78, .5), (3.5, 75, 2), (7, 72, .75), (9, 80, .5), (9.5, 79, .5), (10, 75, 1.5), (13, 74, .5), (13.5, 71, 2), (17, 79, .5), (17.5, 82, 1), (18.5, 81, .5), (19, 79, 1.5), (22, 75, 1), (25, 77, .5), (25.5, 75, .5), (26, 74, 1.5), (29, 68, .5), (29.5, 71, .5), (30, 74, 1.5)):
        if s and b in (3, 9, 18.5): n += 12
        P.append((s + b, sq(n, B * d, .34, .5, 2.2, .006), .2))
tune('tune_pack', 84, 64, P, .75)
# The yard: running over roofs. E minor with a flat fifth, 144 beats a minute.
B = 60 / 144; P = []; rt = [40, 40, 43, 42, 40, 40, 36, 35, 45, 45, 40, 40, 36, 38, 41, 35]
for i, r in enumerate(rt):
    b = i * 4; P += [(b + k, tri(r + o, B * .42, 1.), 0) for k, o in ((0, 0), (.75, 0), (1.5, 12), (2, 0), (2.5, 10), (3, 12), (3.5, 6 if i % 4 == 3 else 7))] + [(b + k, kick(1.5), 0) for k in ((0, 1.75, 2.5) if i % 2 else (0, 2, 2.75))] + [(b + k, hiss(.13, 5200, .55), .05) for k in ((1, 3) if i % 8 != 7 else (1, 2, 2.5, 3, 3.25, 3.5, 3.75))] + [(b + k * .5, hiss(.035, 16000, .2 if k % 2 else .1), .3) for k in range(8)]
    third = 3 if r in (40, 45, 42) else 4; P += [(b + k, sq(r + 24 + o, B * .3, .26, .125, 5), -.4) for k, o in ((.5, 0), (.5, third), (1.25, 7), (2.25, third), (2.25, 10), (3.25, 7))]
for b, n, d in ((0, 76, .5), (.75, 79, .5), (1.5, 82, .5), (2, 81, .75), (3, 79, .5), (3.5, 76, 1), (6, 74, .5), (6.5, 76, 1.2), (8, 79, .5), (8.75, 82, .5), (9.5, 83, 1), (11, 81, .5), (12, 78, .75), (13, 81, .5), (14, 84, 1.5), (16, 88, .5), (16.75, 86, .5), (17.5, 83, .5), (18, 82, .75), (19, 79, .5), (19.5, 76, 1.5), (24, 79, .5), (24.5, 76, .5), (25, 72, 1), (28, 78, .5), (28.5, 75, .5), (29, 71, .5), (30, 83, 1.5), (32, 81, .75), (33, 84, .5), (33.5, 88, 1.5), (36, 86, .5), (36.5, 84, .5), (37, 81, 1.5), (40, 83, .5), (40.75, 82, .5), (41.5, 79, .5), (42, 76, 2), (45, 79, .5), (45.5, 82, .5), (46, 83, 1.5), (48, 84, .5), (48.75, 83, .5), (49.5, 79, 1), (52, 81, .5), (52.75, 78, .5), (53.5, 74, 1), (56, 77, .5), (56.5, 81, .5), (57, 84, 1), (58.5, 83, .5), (60, 87, .5), (60.5, 83, .5), (61, 81, .5), (61.5, 78, .5), (62, 75, 1.5)): P += [(b, sq(n, B * d, .42, .25, 1.8, .005), .15), (b, sq(n - 12, B * d, .14, .5, 2), -.2)]
tune('tune_fight', 144, 64, P, .75)

# The fitting: three styles, eight bars of each, and every one of them in a hurry. 160 beats a minute.
B = 60 / 160; P = []
for part, (root, duty, seq) in enumerate(((36, .5, (0, 0, 7, 0, 10, 0, 7, 3)), (38, .125, (0, 12, 0, 6, 0, 12, 5, 6)), (41, .25, (0, 3, 7, 10, 12, 10, 7, 3)))):
    for bar in range(8):
        b = part * 32 + bar * 4; r = root + (0, 0, 3, 1, 0, 0, -2, -1)[bar]; P += [(b + k * .5, tri(r + seq[k], B * .42, 1.), 0) for k in range(8)] + [(b + k, kick(1.5), 0) for k in ((0, 1, 2, 3) if part == 0 else (0, 1.5, 2.5) if part == 1 else (0, .75, 2, 2.75))] + [(b + k, hiss(.11, 6000, .5), .05) for k in ((1, 3) if bar % 4 != 3 else (1, 2, 2.5, 3, 3.5))] + [(b + k * .5, hiss(.03, 16000, .17), .35) for k in range(8)]
        if part == 0: P += [(b + k, sq(r + 24 + o, B * .4, .3, .5, 4), -.3) for k in (0, 1, 2) for o in (0, 7)] + ([(b + 3, sq(r + 36 + o, B * .9, .34, .5, 2), .2) for o in (0, 3)] if bar % 2 else [])
        elif part == 1: P += [(b + k * .25, sq(r + 36 + (0, 6, 12, 6)[k % 4] + (1 if bar % 2 else 0), B * .2, .26, .125, 3), -.4 + .1 * (k % 8)) for k in range(16) if k % 8 != 5]
        else: P += [(b + k, sq(r + 36 + o, B * d, .4, .25, 2, .006), .15) for k, o, d in (((0, 12, .5), (.5, 10, .5), (1, 7, 1), (2.25, 3, .5), (3, 7, 1)) if bar % 2 == 0 else ((0, 15, .75), (.75, 14, .75), (1.5, 12, 1), (3, 10, .5), (3.5, 7, .5)))]
tune('tune_fitting', 160, 96, P, .5)
# Your coat: the tune from the packing board, slowly, with nobody else playing. Three in a bar, 66 beats a minute.
B = 60 / 66; P = [(b, sq(n, B * d, .5, .5, 1.5, .004), 0) for b, n, d in ((0, 79, 1.5), (1.5, 78, .5), (2, 75, 2.5), (6, 72, 2), (9, 80, 1), (10, 79, 1), (11, 75, 2.5), (15, 74, 1), (16, 71, 3), (24, 79, 1), (25, 82, 1), (26, 81, .5), (26.5, 79, 2.5), (30, 75, 2), (33, 77, 1), (34, 75, 1), (35, 74, 2.5), (39, 68, 1), (40, 71, 1), (41, 72, 4))] + [(b, tri(n, B * 2.6, .5), 0) for b, n in ((3, 48), (6, 44), (12, 43), (18, 43), (21, 36), (27, 48), (30, 44), (36, 41), (39, 43), (42, 36))] + [(b, sq(n, B * 1.6, .13, .125, 2), p) for b, n, p in ((7, 63, -.5), (13, 62, .5), (19, 59, -.5), (22, 67, .5), (31, 63, -.5), (37, 65, .5), (44, 63, -.4), (45.5, 67, .4))]
tune('tune_coat', 66, 48, P, 1.5)

# The other side of the small wardrobe: three in a bar, 152 beats a minute, G minor. Sleigh bells, a music box that's cold, and something large walking on the first of every bar.
B = 60 / 152; P = []; R_ = (31, 31, 39, 38, 36, 36, 38, 38, 31, 34, 39, 41, 36, 37, 38, 30)
for bar in range(32):
    b = bar * 3; r = R_[bar % 16]; m = 3 if r in (31, 36, 38) and bar % 16 != 14 else 4; late = bar >= 16
    P += [(b, tri(r, B * 1.3, 1.1), 0), (b, kick(1.6), 0), (b + 1, tri(r + 7, B * .7, .7), 0), (b + 2, tri(r + 12, B * .7, .7), 0)] + [(b + k, hiss(.05, 14000, .3 if k == 0 else .17), .3) for k in (0, .5, 1, 1.5, 2, 2.5)] + ([(b + 2, hiss(.12, 5200, .5), .05)] if bar % 2 else []) + ([(b + 1.5, kick(1.), 0)] if late else [])
    P += [(b + k, sq(r + 36 + o, B * .45, .22, .125, 5), -.4) for k, o in ((0, 0), (.5, m), (1, 7), (1.5, 12), (2, 7), (2.5, m))] + ([(b + k, sq(r + 24 + o, B * .4, .2, .5, 4), .4) for k in (1, 2) for o in (m, 7)] if late else [])
for b, n, d in ((0, 79, 2), (2, 82, 1), (3, 81, 1), (4, 79, 2), (6, 75, 2), (8, 79, 1), (9, 78, 3), (12, 72, 2), (14, 75, 1), (15, 79, 1), (16, 77, 1), (17, 75, 1), (18, 74, 3), (21, 78, 2), (23, 81, 1), (24, 86, 2), (26, 84, 1), (27, 82, 2), (29, 79, 1), (30, 75, 1), (31, 79, 1), (32, 82, 1), (33, 81, 3), (36, 84, 1), (37, 82, 1), (38, 79, 1), (39, 80, 2), (41, 77, 1), (42, 78, 3), (45, 74, 3)):
    for o in (0, 48): P.append((b + o, sq(n + (12 if o and b % 6 < 3 else 0), B * d * .95, .3, .25, 2.2, .005), .15))
tune('tune_wood', 152, 96, P, .8)

# And the sound of an impact frame: everything stops, and something very heavy has already happened.
q = t(.5); x = np.tanh(2.2 * np.sin(2 * np.pi * np.cumsum(38 + 190 * np.exp(-q * 30)) / R) * np.exp(-q * 7)) * .8 + np.round(rng.standard_normal(len(q)) * 4) / 4 * np.exp(-q * 34) * .5; w = wave.open(os.path.join(OUT, 'impact.wav'), 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x / np.abs(x).max() * .9 * 32767).astype('<i2').tobytes()); w.close()

# Wednesday: a street in the evening with somebody's organ going behind a window, and boots on the pavement. D dorian with a swing to it, 126 beats a minute.
B = 60 / 126; P = []; R_ = (38, 38, 43, 43, 38, 38, 36, 33, 41, 41, 38, 38, 43, 40, 45, 33); third = {38: 3, 43: 4, 36: 4, 33: 3, 41: 4, 40: 3, 45: 3}; long_ = 2 / 3
for i, r in enumerate(R_):
    b = i * 4; m = third[r]; P += [(b + k, tri(r + o, B * .8, 1.), 0) for k, o in ((0, 0), (1, 7), (2, 12), (3, 10 if i % 2 else 7))] + [(b + 3 + long_, tri(R_[(i + 1) % 16] - 1, B * .3, .8), 0)] + [(b + k, kick(1.4), 0) for k in ((0, 2) if i % 2 else (0, 2, 2 + long_))] + [(b + k, hiss(.1, 4800, .42), .05) for k in ((1, 3) if i % 8 != 7 else (1, 2, 2 + long_, 3, 3 + long_))] + [(b + k + o, hiss(.035, 15000, .2 if o else .12), .3) for k in range(4) for o in (0, long_)]
    P += [(b + k, sq(r + 24 + o, B * d, .17, .5, 1.2, .004), -.4 + .1 * (o % 5)) for k, d in ((long_, .3), (1 + long_, .9), (3 + long_, .3)) for o in (m, 7, 9 if r != 33 else 10)]   # the organ, always a little after everybody else
for b, n, d in ((0, 74, 1), (1, 77, long_), (1 + long_, 81, 1.2), (3, 79, 1), (4, 77, long_), (4 + long_, 74, 1.4), (7, 72, 1), (8, 71, 1), (9, 74, long_), (9 + long_, 79, 1.6), (12, 77, long_), (12 + long_, 76, .4), (13, 74, 1), (14, 71, 1.6), (16, 74, 1), (17, 77, long_), (17 + long_, 81, 1), (18 + long_, 84, 1.3), (20, 83, long_), (20 + long_, 81, 1.4), (23, 77, 1), (24, 76, 1), (25, 79, 1), (26, 72, 1.6), (28, 73, 1), (29, 76, 1), (30, 69, 1.8), (32, 77, 1), (33, 81, 1), (34, 84, 1.5), (36, 82, long_), (36 + long_, 81, .4), (37, 77, 1.6), (40, 74, 1), (41, 77, 1), (42, 86, 1.6), (44, 84, long_), (44 + long_, 81, 1.3), (47, 79, 1), (48, 77, 1), (49, 74, 1), (50, 71, 1), (51, 74, 1), (52, 76, 1), (53, 79, 1), (54, 83, 1.6), (56, 81, 1), (57, 77, long_), (57 + long_, 74, 1), (59, 72, 1), (60, 69, 1), (61, 73, 1), (62, 76, 1.6)): P += [(b, sq(n, B * d * .95, .34, .25, 1.9, .006), .15), (b, sq(n - 12, B * d * .9, .1, .5, 2), -.25)]
tune('tune_town', 126, 64, P, long_)

# Thursday: the same street, much later. What Wednesday's organ played, by half as fast, with notes gone from it, on something small that wants winding; and under it one long note that isn't sure of itself. 66 beats a minute.
B = 60 / 66; P = []
for i, r in enumerate((26, 26, 25, 26, 29, 28, 26, 25, 26, 26, 24, 25, 26, 32, 27, 25)): P += [(i * 4, tri(r, B * 3.9, .62), 0), (i * 4 + .03, tri(r + .22, B * 3.8, .5), -.2)] + ([(i * 4 + 2.5, tri(r + 12, B * 1.1, .3), .3)] if i % 3 == 1 else []) + ([(i * 4 + k, hiss(.06, 7000, .1), .5) for k in (1, 3)] if i % 4 == 2 else []) + ([(i * 4, kick(.7), 0), (i * 4 + .38, kick(.5), 0)] if i % 2 == 0 else [])
for b, n, d in ((0, 86, 1.5), (2, 89, 1), (3.33, 93, 2), (8, 89, 1), (9.33, 86, 2.4), (14, 84, 1.5), (16, 83, 1.5), (18.67, 91, 2.6), (24, 89, 1), (25.33, 88, .6), (26, 86, 2), (32, 86, 1.5), (34, 89, 1), (35.33, 94, 2.6), (40, 95, 1), (41.33, 93, 2.4), (46, 89, 1.5), (48, 88, 1.5), (50.5, 84, 2.6), (56, 85, 1.5), (58, 88, 1.5), (60, 81, 3)): P += [(b, sq(n, B * d, .24, .125, 4.5, .012), .25), (b + .5, sq(n + .12, B * d * .7, .08, .125, 5, .02), -.5)] + ([(b, sq(n - 6, B * d * .8, .07, .5, 3), -.3)] if b % 16 == 0 else [])
tune('tune_thursday', 66, 64, P, 1.5)

# The evening between two rounds: nobody is after anybody. A waltz that has sat down, on a gramophone that somebody else is listening to. F major with a sixth in it, and the odd chord that has thought of something. 72 beats a minute.
B = 60 / 72; P = []; E_ = ((41, (57, 60, 64)), (38, (57, 60, 65)), (43, (58, 62, 65)), (36, (58, 60, 64)), (41, (57, 60, 67)), (45, (55, 60, 64)), (46, (57, 62, 65)), (36, (55, 58, 64)), (34, (58, 62, 65)), (35, (56, 62, 65)), (41, (57, 60, 65)), (38, (54, 60, 62)), (43, (58, 62, 65)), (36, (58, 60, 64)), (41, (57, 60, 62)), (36, (55, 58, 62)))
for i in range(32):
    r, c = E_[i % 16]; b = i * 3; P += [(b, tri(r, B * 2.2, .62), 0), (b + 2, tri(r + 7, B * .8, .34), 0)] + [(b + 1 + k * .06, sq(n, B * 1.6, .1, .5, 2.6, .003), -.35 + .3 * k) for k, n in enumerate(c)] + [(b + 2 + k * .05, sq(n, B * .9, .07, .5, 3.4, .003), .3 - .3 * k) for k, n in enumerate(c)] + ([(b + 2.5, hiss(.3, 2600, .035), .4)] if i % 4 == 3 else [])
for o, tr, v in ((0, 0, .2), (48, 0, .2)):
    for b, n, d in ((0, 72, 2), (2, 74, 1), (3, 77, 2.6), (6, 79, 1.5), (7.5, 77, .5), (8, 74, 1), (9, 72, 2.8), (12, 69, 2), (14, 72, 1), (15, 76, 2), (17, 74, 1), (18, 74, 2.6), (21, 70, 2), (23, 67, 1), (24, 74, 2), (26, 77, 1), (27, 80, 2.4), (30, 81, 2), (32, 79, 1), (33, 78, 2.6), (36, 77, 1.5), (37.5, 74, .5), (38, 70, 1), (39, 76, 2.4), (42, 72, 1), (43, 69, 1), (44, 65, 3.2)):
        if o and b in (3, 15, 27, 39): n += 12
        P.append((o + b, sq(n + tr, B * d * 1.1, v, .5, 1.5, .007), .18))
        if o and d > 2: P.append((o + b + 1.5, sq(n + 12, B * .5, .06, .125, 4), -.6))
tune('tune_evening', 72, 96, P, 1.5)
