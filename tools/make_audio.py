"""Run with Blender's own Python, which has numpy:  "C:/Program Files/Blender Foundation/Blender 5.3/5.3/python/bin/python.exe" tools/make_audio.py
Every sound and both tunes are made here from sines and noise."""
import numpy as np, wave, os
R = 44100; OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'audio'); rng = np.random.default_rng(7)
def t(d): return np.arange(int(R * d)) / R
def save(name, x, vol=.8):
    x = np.asarray(x, float); x = x / (np.abs(x).max() + 1e-9) * vol
    if x.ndim == 1: x = x[:, None]
    n = min(200, len(x) // 4)
    if not name.startswith('tune'): x[-n:] *= np.linspace(1, 0, n)[:, None]
    w = wave.open(os.path.join(OUT, name + '.wav'), 'wb'); w.setnchannels(x.shape[1]); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
def env(d, a=.004, k=5.): q = t(d); return np.minimum(1, q / a) * np.exp(-k * q / d)
def sweep(f0, f1, d, bend=1.): q = np.linspace(0, 1, int(R * d)) ** bend; return np.sin(2 * np.pi * np.cumsum(f0 * (f1 / f0) ** q) / R)
def noise(d): return rng.standard_normal(int(R * d))
def low(x, f):   # two gentle one-pole filters, done in the frequency domain
    X = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(X / (1 + (q / f) ** 2), len(x))
def high(x, f): return x - low(x, f)
def band(x, a, b): return high(low(x, b), a)
def glide(d, f0, f1, q=.35):   # noise whose pitch moves
    n = noise(d); out = np.zeros(len(n)); k = 24
    for i in range(k): f = f0 * (f1 / f0) ** (i / (k - 1)); w = np.exp(-((np.linspace(0, 1, len(n)) - i / (k - 1)) * k * .7) ** 2); out += band(n, f * (1 - q), f * (1 + q)) * w
    return out
def bell(f, d, parts=((1, 1), (2.76, .5), (5.4, .25), (8.9, .12)), k=5.): q = t(d); return sum(a * np.sin(2 * np.pi * f * m * q) * np.exp(-k * (1 + m * .25) * q / d) for m, a in parts)
def mix(*parts):
    n = max(int(at * R) + len(x) for at, x in parts); out = np.zeros(n)
    for at, x in parts: i = int(at * R); out[i:i + len(x)] += x
    return out
save('swing', glide(.2, 700, 2600) * np.sin(np.linspace(0, np.pi, int(R * .2))) ** 1.5, .42); save('swing_big', glide(.34, 300, 1500) * np.sin(np.linspace(0, np.pi, int(R * .34))) ** 1.4, .55)
save('hit', mix((0, sweep(260, 80, .13) * env(.13)), (0, band(noise(.09), 600, 3500) * env(.09, .001, 7) * .7)), .7); save('hit_big', mix((0, sweep(190, 45, .3) * env(.3)), (0, band(noise(.2), 300, 2800) * env(.2, .001, 7) * .8), (.03, bell(320, .3) * .25)), .85)
save('block', mix((0, bell(410, .35, ((1, 1), (2.3, .8), (3.9, .5), (6.1, .3)), 8)), (0, band(noise(.05), 1500, 7000) * env(.05, .001, 7) * .6), (0, sweep(170, 90, .1) * env(.1)))); save('parry', mix((0, bell(1180, 1.0, ((1, 1), (1.5, .6), (2.76, .5), (4.2, .3)), 6)), (0, high(noise(.05), 4000) * env(.05, .001, 6) * .7), (.05, bell(1770, .9) * .5)), .8)
save('hurt', mix((0, sweep(330, 120, .22) * env(.22, .003, 4)), (0, band(noise(.14), 200, 1500) * env(.14) * .8)), .7); save('coin', mix((0, bell(1568, .12, k=4)), (.06, bell(2093, .35, k=5))), .4); save('tag', mix(*[(i * .07, bell(f, .5)) for i, f in enumerate((784, 988, 1319, 1568))]), .55)
save('jump', sweep(230, 520, .14, .7) * env(.14, .008, 3), .3); save('land', mix((0, sweep(130, 60, .1) * env(.1)), (0, band(noise(.08), 200, 1200) * env(.08) * .5)), .4); save('dash', glide(.26, 1800, 400) * env(.26, .02, 3), .45); save('pad', mix((0, sweep(150, 720, .3, .6) * env(.3, .004, 3)), (0, sweep(75, 360, .3, .6) * env(.3, .004, 3) * .7)), .6)
save('pop', mix((0, sweep(500, 90, .1) * env(.1)), *[(.04 + i * .045 + rng.uniform(0, .02), bell(rng.uniform(500, 1500), .1, k=6) * rng.uniform(.2, .5)) for i in range(6)], (0, band(noise(.25), 400, 4000) * env(.25, .002, 6) * .6)), .7); save('spit', mix((0, sweep(170, 420, .12) * env(.12)), (.02, glide(.15, 500, 1500) * env(.15) * .6)), .5)
save('slam', mix((0, sweep(120, 28, .6) * env(.6, .002, 4)), (0, low(noise(.5), 700) * env(.5, .002, 5) * 1.3), (.02, band(noise(.2), 800, 3000) * env(.2, .001, 7) * .3)), .95); q = t(.4); save('creak', np.sign(np.sin(2 * np.pi * np.cumsum(38 + 60 * q / .4) / R)) * band(noise(.4), 500, 1600) * np.sin(np.pi * q / .4), .35)
q = t(1.6); save('roar', low(np.tanh(3 * (np.sin(2 * np.pi * np.cumsum(85 - 25 * q + 5 * np.sin(2 * np.pi * 13 * q)) / R) + .6 * low(noise(1.6), 500))), 1300) * np.sin(np.pi * np.minimum(1, q / 1.6)) ** .6, .85)
save('click', bell(900, .06, k=5), .25); save('pick', sweep(420, 640, .07) * env(.07), .3); save('place', mix((0, sweep(240, 130, .09) * env(.09)), (0, band(noise(.05), 500, 2500) * env(.05) * .5)), .5); save('press', mix((0, sweep(180, 90, .12) * env(.12)), *[(.06 + i * .06, bell(f, .45)) for i, f in enumerate((880, 1109, 1319, 1760))]), .6); save('buy', mix((0, bell(1319, .2)), (.07, bell(1760, .35)), (.0, band(noise(.05), 2000, 6000) * env(.05) * .3)), .45); save('sell', mix((0, bell(1760, .15)), (.07, bell(1175, .35))), .4)
save('sew', mix(*[(i * .055, band(noise(.035), 1500, 5000) * env(.035, .001, 5)) for i in range(4)], (.22, bell(1047, .3) * .4)), .45); save('roll', mix(*[(i * .04, bell(500 + 90 * ((i * 5) % 7), .08, k=6)) for i in range(7)]), .35); save('nope', mix((0, sweep(200, 170, .11) * env(.11)), (.12, sweep(170, 130, .16) * env(.16))), .4)
def brass(f, d): q = t(d); return low(sum(np.sin(2 * np.pi * f * h * q) / h for h in range(1, 9)), 1700) * np.minimum(1, q / .03) * np.minimum(1, (d - q) / .1)
save('horn', mix((0, brass(196, .3)), (.3, brass(261.6, .25)), (.55, brass(392, .9)), (.55, brass(329.6, .9) * .7)), .55); save('win', mix(*[(a, brass(f, d) * .6 + bell(f * 2, d) * .5) for a, f, d in ((0, 261.6, .18), (.18, 329.6, .18), (.36, 392, .18), (.54, 523.3, .9), (.54, 392, .9), (.54, 329.6, .9))]), .6); save('lose', mix(*[(a, brass(f, d)) for a, f, d in ((0, 293.7, .4), (.4, 277.2, .4), (.8, 233.1, .4), (1.2, 196, 1.3))]), .5)
save('down', mix((0, sweep(400, 70, .7) * env(.7, .01, 3)), (.5, low(noise(.2), 600) * env(.2))), .6); save('rise', mix(*[(i * .08, bell(f, .6)) for i, f in enumerate((523, 659, 784, 1047, 1319))]), .55); save('rocket', glide(.5, 500, 3500) * np.linspace(.3, 1, int(R * .5)), .35); save('bang', mix((0, low(noise(.5), 1200) * env(.5, .001, 6)), (0, sweep(160, 40, .3) * env(.3)), *[(.1 + i * .03, high(noise(.03), 3000) * env(.03) * .25) for i in range(9)]), .7)
save('flame', band(noise(.6), 150, 1100) * np.sin(np.pi * np.linspace(0, 1, int(R * .6)) ** .5) ** 1.2, .5); save('heal', mix((0, bell(880, .5, ((1, 1), (2, .3)))), (.1, bell(1175, .6, ((1, 1), (2, .3))))), .3); save('beep', bell(740, .16, ((1, 1), (2, .4)), 4), .4)
# The tunes ----------------------------------------------------------------------------
def hz(n): return 440 * 2 ** ((n - 69) / 12)
def mallet(n, d=.7, v=1.): return bell(hz(n), d, ((1, 1), (3.9, .22), (9.2, .05)), 6) * v
def pluck(n, d=.5, v=1., bright=1500): q = t(d); f = hz(n); return low(sum(np.sin(2 * np.pi * f * h * q) / h ** 1.2 for h in range(1, 12)), bright) * np.exp(-5.5 * q / d) * np.minimum(1, q / .003) * v
def pad(ns, d, v=1.): q = t(d); return sum(np.sin(2 * np.pi * hz(n) * q + np.sin(2 * np.pi * 4.7 * q) * .25) + .35 * np.sin(2 * np.pi * hz(n) * 2.003 * q) for n in ns) * np.minimum(1, q / .3) * np.minimum(1, (d - q) / .3) * v
def loop(beats, bpm, parts):
    n = int(beats * 60 / bpm * R); L = np.zeros(n); Q = np.zeros(n)
    for b, x, pan in parts:
        i = int(b * 60 / bpm * R) % n; idx = (i + np.arange(len(x))) % n; np.add.at(L, idx, x * (1 - max(0, pan))); np.add.at(Q, idx, x * (1 + min(0, pan)))   # tails run round to the start, so it loops without a seam
    for k, g in ((.27, .22), (.41, .13)): L, Q = L + np.roll(Q, int(k * R)) * g, Q + np.roll(L, int(k * R)) * g
    return np.tanh(np.stack([L, Q], 1) / max(np.abs(L).max(), np.abs(Q).max()) * 1.5)
kick = sweep(130, 42, .22) * env(.22, .002, 4); snare = band(noise(.16), 700, 6000) * env(.16, .001, 6) + sweep(230, 150, .08).tolist().__len__() * 0; hat = high(noise(.045), 6500) * env(.045, .001, 5); shake = band(noise(.07), 3000, 8000) * np.sin(np.linspace(0, np.pi, int(R * .07))); tick = bell(1900, .04, ((1, 1), (2.4, .5)), 6)
# In the packing room: F, 92 beats a minute, sixteen bars of an amble
P = []; chords = [(53, 57, 60, 64), (50, 57, 60, 65), (55, 58, 62, 65), (48, 58, 62, 64), (53, 57, 60, 64), (57, 60, 64, 67), (58, 62, 65, 69), (48, 55, 58, 64)] * 2
tune = [(0, 72), (.75, 69), (1.5, 65), (2.5, 67), (3, 69), (4, 74), (5.5, 72), (6, 69), (8, 70), (8.75, 67), (9.5, 62), (10.5, 65), (11, 67), (12, 64), (13.5, 67), (14, 70), (16, 69), (16.75, 72), (17.5, 76), (18.5, 74), (19, 72), (20, 76), (21.5, 74), (22, 71), (22.5, 72), (24, 74), (25, 70), (26, 77), (27, 74), (28, 72), (29.5, 70), (30, 67), (31, 64)]
for bar, c in enumerate(chords):
    b = bar * 4; P += [(b, pluck(c[0] - 12, .9, .95, 600), 0), (b + 1.5, pluck(c[0] - 12, .4, .5, 600), 0), (b + 2, pluck(c[0] - 5, .8, .75, 600), 0), (b, pad([n for n in c[1:]], 4 * 60 / 92, .045), 0)] + [(b + k, pluck(c[1 + i % 3] + 12, .3, .2, 2200), -.4) for i, k in enumerate((.5, 1, 1.5, 2.5, 3, 3.5))] + [(b + k, tick * .1, .5) for k in (1, 3)] + [(b + k * .5, shake * (.07 if k % 2 else .035), .3) for k in range(8)]
for rep in (0, 32): P += [(rep + b, mallet(n + (0 if rep == 0 else 12 * (int(b) % 8 == 6)), .8, .5), .2) for b, n in tune if not (rep and b in (.75, 8.75, 16.75))] + ([(rep + b + .5, mallet(n - 5, .5, .14), -.3) for b, n in tune[::2]] if rep else [])
save('tune_pack', loop(64, 92, P), .6)
# On the island: D minor, 138 beats a minute, sixteen bars at a run
P = []; roots = [38, 38, 34, 36, 38, 38, 43, 45, 34, 34, 36, 36, 41, 40, 38, 45]; third = [3, 3, 4, 4, 3, 3, 3, 4, 4, 4, 4, 4, 4, 3, 3, 4]
lead = [(0, 74), (.5, 77), (1.5, 76), (2, 74), (3, 69), (4, 72), (4.5, 74), (6, 69), (8, 70), (8.5, 74), (9.5, 72), (10, 70), (11, 65), (12, 67), (13, 64), (14, 67), (15, 72), (16, 74), (16.5, 77), (17.5, 81), (18, 79), (19, 77), (20, 76), (21, 77), (22, 74), (24, 79), (25, 77), (26, 74), (27, 70), (28, 73), (29, 76), (30, 81), (32, 82), (33.5, 81), (34, 77), (35, 74), (36, 77), (37.5, 74), (38, 70), (40, 79), (41.5, 76), (42, 72), (43, 76), (44, 79), (46, 84), (48, 81), (49, 77), (50, 72), (51, 77), (52, 76), (53, 79), (54, 74), (56, 77), (57, 76), (58, 74), (59, 69), (60, 73), (61, 76), (62, 79), (63, 81)]
for bar, r in enumerate(roots):
    b = bar * 4; P += [(b + k * .5, pluck(r + (12 if k in (3, 6) else 0), .28, .9 if k % 4 == 0 else .6, 900), 0) for k in range(8)] + [(b + k, kick * 1.5, 0) for k in ((0, 1.5, 2) if bar % 2 else (0, 2, 2.75))] + [(b + k, snare * .5, .05) for k in ((1, 3) if bar % 8 != 7 else (1, 2.5, 3, 3.25, 3.5, 3.75))] + [(b + k * .5, hat * (.22 if k % 2 else .1), .35) for k in range(8)]
    P += [(b + k, pluck(r + 24 + n, .22, .3, 2600), -.35) for k, n in ((.5, 0), (1, third[bar]), (1.75, 7), (2.5, third[bar]), (3, 12), (3.5, 7))]; P.append((b, pad([r + 24, r + 24 + third[bar], r + 31], 4 * 60 / 138, .05), .1))
P += [(b, brass(hz(n - 12), .3) * .33 + np.pad(mallet(n, .3, .4), (0, 0))[:int(R * .3)], .15) for b, n in lead]
save('tune_fight', loop(64, 138, P), .6); print('sounds', len(os.listdir(OUT)))
