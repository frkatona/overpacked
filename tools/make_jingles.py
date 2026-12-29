"""What the menus sound like: small tunes that have been through something. Run with Blender's own Python, after make_audio.py."""
import numpy as np, wave, os
R = 44100; OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'audio'); rng = np.random.default_rng(9); hz = lambda n: 440 * 2 ** ((n - 69) / 12); t = lambda d: np.arange(int(R * d)) / R
def sq(n, d, duty=.3, fall=4., slide=0.): q = t(d); ph = np.cumsum(hz(n + slide * np.exp(-q * 30)) / R) % 1; return np.where(ph < duty, 1., -1.) * np.exp(-fall * q / d) * np.minimum(1, (d - q) / .008)
def saw(n, d, fall=4.): q = t(d); return ((hz(n) * q) % 1 * 2 - 1) * np.exp(-fall * q / d) * np.minimum(1, (d - q) / .008)
def low(x, f): X = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(X / (1 + (q / f) ** 2), len(x))
def noise(d): return rng.standard_normal(int(R * d))
def slap(n, d): q = t(d); f = hz(n); return low(np.sign(np.sin(2 * np.pi * f * q)) + .6 * np.sin(4 * np.pi * f * q), 300 + 2600 * np.exp(-q[0] * 9)) * np.exp(-5 * q / d) + np.pad(noise(.006) * .5, (0, max(0, len(q) - int(R * .006))))[:len(q)]
def mix(*p):
    n = max(int(a * R) + len(x) for a, x in p); o = np.zeros(n)
    for a, x in p: i = int(a * R); o[i:i + len(x)] += x
    return o
def dirt(x, bits=4, rate=11000, drive=2.5, wow=.0035, stop=0.):
    """Overdriven, on a worn tape, through a cheap converter. stop: over how much of its end the tape runs down."""
    n = len(x); sp = 1 + wow * np.sin(2 * np.pi * 6.3 * np.arange(n) / R) + wow * .7 * np.sin(2 * np.pi * 2.1 * np.arange(n) / R + 1)
    if stop: k = int(n * stop); sp[-k:] *= np.linspace(1, .12, k) ** 1.3
    x = np.interp(np.cumsum(sp), np.arange(n), x, right=0); x = np.tanh(x / (np.abs(x).max() + 1e-9) * drive); h = max(1, int(R / rate)); x = np.repeat(x[::h], h)[:n]; q = 2 ** (bits - 1); x = np.round(x * q) / q; return low(x, 7500)
def save(name, x, v=.7, loop=False):
    x = np.asarray(x, float); x = x / np.abs(x).max() * v; x = x[:, None] if x.ndim == 1 else x
    if not loop: k = min(300, len(x) // 4); x[-k:] *= np.linspace(1, 0, k)[:, None]
    w = wave.open(os.path.join(OUT, name + '.wav'), 'wb'); w.setnchannels(x.shape[1]); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
def riff(notes, v=sq, d=.13, **k): return [(a, v(n, d * (m[0] if m else 1), **k)) for a, n, *m in notes]
stab = lambda a, ns, d=.3, v=.5: [(a, saw(n, d, 5) * v) for n in ns]; thud = lambda a, v=1.: (a, np.sin(2 * np.pi * np.cumsum(45 + 170 * np.exp(-t(.22) * 32)) / R) * np.exp(-t(.22) * 13) * 1.6 * v); crack = lambda a, d=.09, v=.7: (a, noise(d) * np.exp(-t(d) * 45) * v)
save('cut', dirt(mix((0, sq(72, .17, .25, 5, 1.2)), (0, saw(60, .1) * .4), crack(0, .012, .5)), 4, 12000), .42)   # one note, for a cursor that plays the tune as it goes
save('type', dirt(mix((0, sq(84, .05, .5, 6)), crack(0, .02, .8)), 3, 9000), .32); save('tick', dirt(sq(67, .06, .125, 5), 3, 9000), .3); save('toggle', dirt(mix((0, sq(67, .07)), (.06, sq(74, .13))), 4, 10000), .42)
save('yes', dirt(mix(*riff([(0, 60), (.065, 67), (.13, 70), (.195, 66)]), *stab(.26, (60, 63, 67, 70), .34), thud(.26), crack(.26)), 4, 11000, 3.), .62); save('yes2', dirt(mix(*riff([(0, 63), (.05, 70), (.15, 69), (.2, 66)]), *stab(.27, (58, 65, 68, 72), .34), thud(.27), crack(.27)), 4, 11000, 3.), .62); save('yes3', dirt(mix(*riff([(0, 72), (.09, 70), (.13, 67), (.22, 75)]), *stab(.28, (56, 63, 67, 74), .36), thud(.28), crack(.28)), 4, 11000, 3.), .62)
save('back', dirt(mix(*riff([(0, 70), (.07, 67), (.14, 63), (.21, 60, 2.6)])), 4, 9000, 3., .006, .7), .5); save('bad', dirt(mix((0, sq(51, .12, .5) + sq(57, .12, .5)), (.15, sq(50, .26, .5) + sq(56.3, .26, .5))), 3, 7000, 4.), .5)
save('stamp', dirt(mix(thud(0, 1.5), crack(0, .14, 1.), *stab(.02, (48, 55, 58, 63), .3, .4)), 5, 14000, 3.5), .8)
n = int(R * .42); z = np.zeros(n); at = np.cumsum(np.linspace(.017, .0045, 42)); [z.__setitem__(slice(int(a * R), int(a * R) + 160), z[int(a * R):int(a * R) + 160] + rng.standard_normal(len(z[int(a * R):int(a * R) + 160])) * np.exp(-np.arange(len(z[int(a * R):int(a * R) + 160])) / 40)) for a in at if a * R < n - 5]; save('zip', dirt(z + low(noise(.42), 3000) * np.linspace(.05, .5, n) * .5, 5, 16000, 2.), .5)
save('hello', dirt(mix(*riff([(0, 48, 1.4), (.18, 60), (.27, 63), (.36, 66), (.45, 67, 1.6), (.72, 70), (.81, 67), (.9, 72, 2.)]), *riff([(0, 36), (.18, 36), (.45, 39), (.72, 41), (.9, 36, 3)], slap), thud(0), thud(.45, .8), *stab(.9, (60, 63, 67, 70, 74), .8), thud(.9, 1.2), crack(.27), crack(.72), crack(.9, .2)), 5, 14000, 3., .005, .22), .7)
save('hosted', dirt(mix(*riff([(0, 67), (.09, 70), (.18, 72), (.27, 74), (.4, 79, 2.5)]), *stab(.0, (55, 60, 63), .2), *stab(.18, (56, 60, 65), .2), *stab(.4, (55, 59, 65, 71), .7), thud(0), thud(.18), thud(.4, 1.2), crack(.4, .16)), 4, 12000, 3.), .65)
save('packed', dirt(mix(thud(0, 1.6), crack(0, .12, 1.), *riff([(.09, 60), (.15, 63), (.21, 67), (.3, 66), (.36, 67), (.45, 72, 2.4)]), *stab(.45, (60, 67, 70, 75), .5), thud(.45)), 4, 11000, 3.2), .72); save('merged', dirt(mix(*riff([(i * .045, 60 + m) for i, m in enumerate((0, 7, 3, 10, 7, 14, 12, 19))], d=.11), *stab(.38, (72, 75, 79, 84), .4, .35), thud(.38), crack(.38)), 4, 13000), .6)
save('sting_win', dirt(mix(*riff([(0, 60), (.12, 63), (.24, 67), (.36, 72, 1.5), (.6, 70), (.72, 72), (.84, 75), (.96, 79, 6)]), *riff([(0, 36), (.24, 36), (.48, 44), (.72, 46), (.96, 48, 5)], slap), *stab(.96, (60, 64, 67, 74, 79), 1.3), thud(0), thud(.48), thud(.96, 1.3), crack(.24), crack(.72), crack(.96, .25)), 5, 14000, 3., .004), .75); save('sting_lose', dirt(mix(*riff([(0, 67, 2), (.25, 66, 2), (.5, 63, 2), (.75, 60, 9)]), *riff([(0, 43, 2), (.25, 42, 2), (.5, 39, 2), (.75, 36, 9)], slap), thud(0), thud(.75, 1.2)), 4, 9000, 3.2, .008, .62), .7)
# The menu's own loop: a walk through a closed station with somebody practising bass behind a door. F minor, 116 beats a minute.
B = 60 / 116; n = int(32 * B * R); L, Q = np.zeros(n), np.zeros(n)
def put(b, x, p=0., v=1.): i = (int(b * B * R) + np.arange(len(x))) % n; np.add.at(L, i, x * v * (1 - max(0, p))); np.add.at(Q, i, x * v * (1 + min(0, p)))
for bar in range(8):
    b = bar * 4; r = (41, 41, 39, 44, 41, 41, 37, 36)[bar]
    for k, o, d in ((0, 0, .7), (.75, 12, .3), (1.25, 0, .3), (1.5, 10, .4), (2.25, 12, .3), (2.5, 7, .4), (3, 6, .3), (3.25, 5, .3), (3.5, 3, .5)) if bar % 4 != 3 else ((0, 0, .5), (.5, 0, .3), (1, 12, .5), (1.75, 11, .3), (2, 10, .5), (2.75, 7, .3), (3, 5, .4), (3.5, 3, .4)): put(b + k, dirt(slap(r + o, B * d), 5, 14000, 2.2), 0, .85)
    for k in ((0, 1.75, 2.5) if bar % 2 else (0, 2.25)): put(b + k, thud(0)[1], 0, .8)
    for k in (1, 3): put(b + k, dirt(noise(.14) * np.exp(-t(.14) * 26), 4, 9000), .05, .42)
    for k in range(16): put(b + k * .25 + (.05 if k % 2 else 0), noise(.03) * np.exp(-t(.03) * 130), .4, .1 if k % 4 else .16)
    for k, c in (((.5, (0, 3, 7, 10)), (2.75, (0, 3, 6, 10))) if bar % 2 == 0 else ((1.5, (0, 3, 7, 14)),)):
        for o in c: put(b + k, dirt(saw(r + 24 + o, B * .35, 5), 4, 10000), -.35, .15)
for b, m, d in ((3.5, 72, .5), (4, 75, .75), (5, 74, .25), (5.25, 72, .25), (5.5, 68, 1), (11, 77, .5), (11.5, 76, .25), (11.75, 75, .25), (12, 72, 1.5), (19.5, 80, .5), (20, 79, .5), (20.5, 77, .25), (20.75, 75, .25), (21, 72, 1), (27, 73, .5), (27.5, 72, .5), (28, 68, .5), (28.5, 67, .5), (29, 64, 1.5)): put(b, dirt(sq(m, B * d * 1.4, .25, 2.5, -.6), 4, 12000, 2.5, .006), .25, .34)
k = int(.75 * B * R); L, Q = L + .22 * np.roll(Q, k), Q + .22 * np.roll(L, k); a = np.stack([L, Q], 1); save('tune_menu', np.tanh(a / np.abs(a).max() * 1.8), .55, True); print('jingles', round(n / R, 1), 's of tune')

# Voices, one syllable each: a clerk through a window, a landlady, a girl down a telephone, a wardrobe, a coat, and a helmet being moved
def vowel(n, d, f1, f2, buzz=.3, fall=2.5): x = sq(n, d, buzz, fall); X = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(X * (np.exp(-((q - f1) / 160) ** 2) + .7 * np.exp(-((q - f2) / 260) ** 2) + .08), len(x))
save('v_loomis', dirt(vowel(50, .085, 420, 950, .4), 5, 14000, 1.6), .5); save('v_stamps', dirt(vowel(58, .075, 700, 1700, .2), 4, 12000, 2.6), .5); x = vowel(72, .06, 900, 2500, .25); save('v_dell', dirt(x - low(x, 700), 4, 8000, 3.), .45); save('v_it', dirt(mix((0, vowel(33, .15, 220, 600, .5)), (0, saw(21, .15) * .6), (.0, low(noise(.15), 500) * .25)), 4, 9000, 3., .01), .75); save('v_coat', dirt(low(noise(.11), 1800) * np.hanning(int(R * .11)) + vowel(45, .11, 300, 800, .1) * .35, 5, 12000, 1.4), .45); q = t(.14); save('v_knight', dirt(sum(np.sin(2 * np.pi * f * q) * np.exp(-q * 30) for f in (523, 1240, 2110)), 5, 14000, 2.), .4)
# and what comes in with them
q = t(1.1); save('ring', dirt(sum(np.sin(2 * np.pi * f * q) for f in (1245, 1568)) * (np.sin(2 * np.pi * 20 * q) > -.2) * (q < .95), 4, 9000, 2.), .45); save('turn', dirt(mix((0, sq(76, .05, .5)), (.045, sq(83, .07, .5))), 4, 12000), .3)

# Underneath: a train that doesn't stop, the bell before it, and a trunk being gone through
def swell(x, a, b): q = np.linspace(0, 1, len(x)); return x * np.interp(q, a, b)
q = t(2.6); clack = sum(np.exp(-((q - k * .17 - (k % 2) * .05) * 60).clip(0) * 1.) * (q > k * .17 + (k % 2) * .05) for k in range(14)); x = low(noise(2.6), 260) * 3.2 + low(noise(2.6), 1800) * clack * .8 + sum(np.sin(2 * np.pi * f * q) for f in (311, 370, 466)) * .16 * (q < 1.1)
save('train', dirt(swell(x, [0, .12, .6, 1], [.1, 1, .8, 0]), 5, 14000, 2.2), .95); q = t(2.4); save('coming', dirt(swell(low(noise(2.4), 160) * 3.5 + np.sin(2 * np.pi * 41 * q) * .4, [0, .9, 1], [.02, 1, .7]), 5, 11000, 1.8), .7)
q = t(1.3); save('bell', dirt(sum(np.sin(2 * np.pi * f * (q - o)) * np.exp(-(q - o).clip(0) * 5) * (q > o) for o in (0, .33, .66) for f in (880, 1318, 2090)), 5, 16000, 1.6), .55)
q = t(.5); save('door', dirt(swell(low(noise(.5), 2600) * .9 + np.sin(2 * np.pi * np.cumsum(np.interp(q, [0, .2, .5], [120, 620, 210])) / R) * .7, [0, .3, 1], [.1, 1, 0]), 5, 15000, 1.7), .7)

# The line: levers, relays, the points, and a train that can be heard changing its mind. What goes on for as long as the train does is a loop without a seam: noise made round, in as many whole waves as fit.
def ring_noise(d, f): n = int(R * d); q = np.fft.rfftfreq(n, 1 / R); X = np.exp(2j * np.pi * rng.random(len(q))) * f(q); x = np.fft.irfft(X, n); return x / np.abs(x).max()
def whole(f, d): return round(f * d) / d
def rough(x, bits=5, rate=11025, drive=1.8): h = int(R / rate); x = np.tanh(x / np.abs(x).max() * drive); q = 2 ** (bits - 1); x = np.repeat(x[::h], h)[:len(x)]; return low(np.round(x * q) / q, 6000)
band_ = lambda a, b: (lambda q: 1 / (1 + (a / np.maximum(q, 1)) ** 4) / (1 + (q / b) ** 4))
D = 2.; q = t(D); wave_ = lambda f, k=0.: np.sin(2 * np.pi * whole(f, D) * q + k)
save('loop_roll', rough(ring_noise(D, band_(28, 170)) * (1 + .3 * wave_(3.5)) + .35 * ring_noise(D, band_(300, 1100)) * (.6 + .4 * wave_(7.)) + .25 * wave_(46), 5, 11025), .85, True)
save('loop_motor', rough(sum(wave_(98 * h, h) / h ** .8 for h in (1, 2, 3, 5, 8, 13)) * (1 + .25 * wave_(24.5)) + .15 * ring_noise(D, band_(500, 2000)), 4, 11025, 1.4), .6, True)
save('loop_squeal', rough(sum(wave_(f, f) * a for f, a in ((1410, 1.), (1423, .8), (2160, .5), (2817, .45), (3530, .3))) * (1 + .45 * wave_(11) + .25 * wave_(17.5)) + .35 * ring_noise(D, band_(1200, 4500)), 5, 14700, 1.6), .5, True)
save('loop_air', rough(ring_noise(D, band_(180, 900)) * (1 + .4 * wave_(1.5) + .2 * wave_(4.)), 6, 14700, 1.2), .6, True)
def clank(fs, d, k=16., b=.6): q = t(d); return sum(np.sin(2 * np.pi * f * q + f) * np.exp(-q * k * (1 + i * .35)) / (1 + i * .3) for i, f in enumerate(fs)) + np.pad(noise(.012) * b, (0, len(q) - int(R * .012)))
thunk = lambda d=.16, f=95, k=22.: np.sin(2 * np.pi * np.cumsum(f * (.55 + .9 * np.exp(-t(d) * 40))) / R) * np.exp(-t(d) * k) * 1.5
save('lever', dirt(mix(*[(i * .034, clank((900 + 60 * i, 2300), .03, 90, .8) * .5) for i in range(5)], (.18, thunk(.2, 110)), (.18, clank((410, 930, 1740, 2600), .34, 15, 1.)), (.262, clank((520, 1310), .12, 40, .3) * .4)), 5, 15000, 2.6), .8)   # over the teeth, and home
save('notch', dirt(mix((0, clank((1250, 2700), .06, 70, 1.)), (.018, thunk(.06, 170, 50) * .6)), 5, 14000, 2.2), .55); save('relay', dirt(mix((0, clank((1900, 3300), .03, 120, 1.)), (.052, clank((1500, 2900), .035, 110, .8) * .8), (.13, clank((2100, 3600), .025, 130, .7) * .6)), 5, 16000, 2.), .45)
z = t(.62); motor = saw(38, .62, .3) * np.interp(z, [0, .08, .5, .62], [0, 1, 1, 0]) * (1 + .4 * np.sin(2 * np.pi * 31 * z))
save('points', dirt(mix((0, clank((1700, 3100), .04, 100, 1.) * .8), (.05, motor * .55), (.6, thunk(.24, 85, 16) * 1.3), (.6, clank((330, 760, 1490, 2210, 3170), .7, 7, 1.) * 1.1), (.685, clank((390, 840, 1660), .3, 14, .6) * .7)), 5, 14000, 2.8), .9)
save('clack', dirt(mix((0, clank((240, 610, 1420), .1, 45, 1.)), (0, thunk(.1, 120, 38))), 5, 12000, 2.2), .6); save('couple', dirt(mix((0, thunk(.26, 72, 14) * 1.3), (0, clank((210, 505, 1130, 1890, 2750), .42, 11, 1.3))), 5, 13000, 3.), .9)
z = t(1.); save('hiss', dirt(low(noise(1.), 7000) * np.interp(z, [0, .02, .3, 1.], [0, 1, .5, 0]) - low(noise(1.), 900) * .3 * np.exp(-z * 4), 6, 22050, 1.3), .5); save('zap', dirt(mix((0, noise(.09) * np.exp(-t(.09) * 30)), (0, sq(43, .22, .15, 5) * .8), (.07, noise(.05) * np.exp(-t(.05) * 60) * .8)), 3, 11000, 3.), .55)
z = t(1.15); save('trainhorn', dirt(sum(np.sign(np.sin(2 * np.pi * f * z + .4 * np.sin(2 * np.pi * 5.5 * z))) * a for f, a in ((233.1, 1.), (277.2, .9), (349.2, .8), (415.3, .55))) * np.interp(z, [0, .05, .85, 1.15], [0, 1, .9, 0]), 5, 12000, 1.6, .005, .18), .85); save('gate', dirt(mix(*[(i * .045, clank((1150 + 130 * (i % 3), 2500), .05, 60, .7) * .6) for i in range(6)], (.3, clank((620, 1480, 2300), .2, 22, .8)), (.3, thunk(.1, 150, 30) * .7)), 5, 14000, 2.), .55)

# Blades in time. The beat is a ring with a hard edge that can be played up a scale; what isn't in time is only wood
def ringing(f, d, parts, k): q = t(d); return sum(np.sin(2 * np.pi * f * r * q) * a * np.exp(-q * k * (1 + .5 * i)) for i, (r, a) in enumerate(parts))
steel = ((1, 1.), (1.52, .75), (2.32, .7), (3.41, .55), (4.83, .4), (6.27, .3)); edge = lambda d=.02, v=1.: np.diff(noise(d), prepend=0) * np.exp(-t(d) * 170) * v
save('beat', dirt(mix((0, edge(.03, 1.6)), (0, ringing(1046.5, .55, steel, 9.)), (0, thunk(.12, 150, 30) * .8), (.028, ringing(2093., .3, steel[:3], 16.) * .35)), 6, 22050, 1.9), .72)
save('beat_end', dirt(mix((0, edge(.04, 2.)), (0, ringing(523.3, 1.1, steel, 5.)), (0, ringing(784., .9, steel[:4], 6.) * .6), (0, thunk(.3, 80, 12) * 1.6), (.05, edge(.03, 1.)), (.05, ringing(1568., .6, steel[:3], 9.) * .5), *stab(.02, (60, 67, 72, 75), .5, .16)), 6, 22050, 2.4), .85)
save('early', dirt(mix((0, thunk(.07, 210, 60)), (0, noise(.02) * .25)), 4, 9000, 2.), .3); save('grip', dirt(mix((0, clank((620, 1480), .1, 40, .5) * .5), (.07, clank((930, 2100, 3300), .16, 26, .9)), (.07, thunk(.08, 160, 40) * .6)), 5, 16000, 1.8), .5)
save('clasps', dirt(mix(*[(i * .05, clank((700 + 170 * i, 1900 + 230 * i), .12, 34, 1.2)) for i in range(4)], (.21, thunk(.34, 70, 11) * 1.7), (.21, ringing(392., .9, steel, 6.) * .8), (.21, edge(.05, 1.8)), *stab(.21, (55, 58, 62, 67), .45, .2)), 5, 18000, 2.8), .85)
q = t(.2); save('jab', low(noise(.2), 5200) * np.sin(np.pi * np.minimum(1, q / .16)) ** 2.4 - low(noise(.2), 700) * .4 * np.sin(np.pi * q / .2), .45)

# The other side of the small wardrobe
z = t(.9); save('coats', dirt(mix((0, swell(low(noise(.9), 3200) - low(noise(.9), 300), [0, .2, .5, 1], [.1, 1, .5, 0]) * (.6 + .4 * np.sin(2 * np.pi * 7 * z))), *[(.08 + i * .13, clank((1500 + 220 * i, 3400), .08, 50, .2) * .35) for i in range(4)]), 6, 22050, 1.3), .6)
z = t(1.5); f_ = np.interp(z, [0, .18, .7, 1.5], [70, 118, 96, 44]); save('lion', dirt(low(np.tanh(3.4 * (np.sin(2 * np.pi * np.cumsum(f_) / R) + .55 * np.sin(2 * np.pi * np.cumsum(f_ * 1.51) / R) + .7 * low(noise(1.5), 420) * (1 + .7 * np.sin(2 * np.pi * 27 * z)))), 1700) * np.interp(z, [0, .08, .6, 1.5], [0, 1, .9, 0]), 5, 14000, 2.2), .95)
z = t(.45); save('blink', dirt(mix((0, sum(np.sin(2 * np.pi * np.cumsum(np.interp(z, [0, .45], [f, f * 2.6])) / R) * np.exp(-z * 7) for f in (620, 930, 1395))), (0, swell(noise(.45), [0, .2, 1], [0, .5, 0]) * .5)), 5, 16000, 1.8), .5)
save('frost', dirt(mix((0, edge(.05, 1.8)), *[(i * .022, ringing(1300 + 370 * ((i * 5) % 7), .26, steel[:3], 20.) * .45) for i in range(7)], (0, thunk(.18, 95, 20))), 6, 20000, 2.), .65); save('chill', dirt(swell(ringing(1760, .7, steel[:3], 2.) * (1 + .5 * np.sin(2 * np.pi * 13 * t(.7))), [0, .8, 1], [.05, 1, 0]), 5, 14000, 1.4), .35)
save('boon', dirt(mix(*riff([(i * .055, 67 + m) for i, m in enumerate((0, 5, 10, 12, 17))], d=.14), (.22, ringing(1568, .5, steel[:3], 9.) * .5)), 5, 16000, 2.), .5); save('v_lion', dirt(mix((0, vowel(28, .16, 260, 720, .5)), (0, saw(16, .16) * .7), (0, low(noise(.16), 700) * .35)), 5, 9000, 2.6, .008), .75)

# The ends of strings: a sword drawn very slowly, what gathers before a great blow, that blow going off along the ground, and somebody turning far too fast
z = t(.42); save('sheath', dirt(mix((0, swell(low(noise(.42), 9000) - low(noise(.42), 2600), [0, .7, 1], [.05, .5, .1]) * .5), (0, sum(np.sin(2 * np.pi * np.cumsum(np.interp(z, [0, .42], [f, f * 1.35])) / R) for f in (1870, 2790, 4110)) * np.interp(z, [0, .3, .42], [.02, .3, .1])), (.33, ringing(2093., .3, steel[:4], 12.) * .8)), 6, 22050, 1.5), .5)
z = t(.62); save('aura', dirt(mix((0, sum(np.sign(np.sin(2 * np.pi * np.cumsum(np.interp(z, [0, .62], [f, f * 2.])) / R)) * a for f, a in ((65.4, 1.), (98., .7), (155.6, .4))) * np.interp(z, [0, .5, .62], [.1, 1, .7]) * (1 + .5 * np.sin(2 * np.pi * np.cumsum(np.interp(z, [0, .62], [9, 30])) / R))), (0, swell(low(noise(.62), 3000), [0, 1], [.05, .7]))), 5, 14000, 2.2), .7)
z = t(.8); save('wave', dirt(mix((0, thunk(.4, 62, 9) * 1.8), (0, swell(low(noise(.8), 2400) - low(noise(.8), 200), [0, .06, .4, 1], [0, 1.4, .6, 0])), (0, ringing(392., .7, steel, 7.) * .5), (0, edge(.05, 1.6)), (0, np.sin(2 * np.pi * np.cumsum(np.interp(z, [0, .8], [620, 90])) / R) * np.exp(-z * 4) * .6)), 5, 16000, 2.4), .9)
z = t(1.); whirl_ = np.interp(z, [0, .15, .8, 1.], [7, 17, 17, 9]); save('whirl', dirt(swell((low(noise(1.), 4200) - low(noise(1.), 500)) * (.25 + np.maximum(0, np.sin(2 * np.pi * np.cumsum(whirl_) / R)) ** 2 * 1.2), [0, .1, .8, 1], [.1, 1, .9, 0]), 5, 18000, 1.6), .6)

# The shrine: a match, a candle that takes, with an organ a long way off behind it, and armour going down on one knee
z = t(.5); save('match', dirt(mix((0, swell(low(noise(.5), 9000) - low(noise(.5), 1800), [0, .04, .12, .3, 1], [.1, 1., .5, .25, 0])), (.05, swell(low(noise(.4), 900), [0, .1, 1], [0, .8, 0]) * .7)), 6, 22050, 1.4), .5)
def organ(ns, d): q = t(d); return low(sum((np.sin(2 * np.pi * hz(n) * q + .02 * np.sin(2 * np.pi * 5 * q)) + .5 * np.sin(4 * np.pi * hz(n) * q) + .3 * np.sin(6 * np.pi * hz(n) * q) + .22 * np.sin(8 * np.pi * hz(n) * q)) / len(ns) for n in ns), 2600)
z = t(2.6); save('candle', dirt(mix((0, organ((48, 55, 60, 64), 1.3) * np.interp(t(1.3), [0, .12, .9, 1.3], [0, .8, .8, 0])), (.95, organ((41, 53, 60, 65, 69), 1.65) * np.interp(t(1.65), [0, .15, .7, 1.65], [0, 1., .7, 0])), *[(.1 + i * .16, ringing(hz(n), 1.1, steel[:3], 4.) * .3) for i, n in enumerate((84, 88, 91, 96))], (1.05, ringing(hz(101), 1.4, steel[:3], 3.) * .28)), 6, 20000, 1.4, .004), .62)
save('kneel', dirt(mix((0, clank((410, 1180, 2300), .12, 36, .5) * .5), (.13, thunk(.16, 105, 22) * 1.2), (.14, clank((330, 890), .1, 40, .3) * .5)), 5, 16000, 1.8), .5)

# On Wednesday: somebody's door, and somebody's garage
q = t(.62); x = sum(np.sin(2 * np.pi * f * (q - o)) * np.exp(-(q - o).clip(0) * 34) * (q > o) * a for o, a in ((0, 1.), (.17, .85), (.34, 1.)) for f in (178, 265, 412)) + low(noise(.62), 1800) * sum(np.exp(-(q - o).clip(0) * 120) * (q > o) for o in (0, .17, .34)); save('knock', dirt(x, 5, 12000, 2.2), .7)
q = t(1.1); x = low(noise(1.1), 900) * 1.3 * (.35 + .65 * (np.sin(2 * np.pi * np.cumsum(np.interp(q, [0, .25, 1.1], [9, 21, 12])) / R) > .3)) + .35 * np.sign(np.sin(2 * np.pi * np.cumsum(np.interp(q, [0, .3, 1.1], [52, 96, 70])) / R)); save('shutter', dirt(swell(x, [0, .1, .8, 1], [.2, 1, .8, 0]), 4, 9000, 2.), .75)

# On Thursday: a bell nobody rings, a step that isn't yours, something heavy being moved a little way, and a crow
q = t(3.2); save('toll', dirt(sum(a * np.sin(2 * np.pi * f * q * (1 + .0006 * np.sin(2 * np.pi * 1.3 * q))) * np.exp(-q * k) for f, a, k in ((98, 1., .9), (196.6, .8, 1.3), (233, .55, 1.6), (294, .4, 2.2), (393, .5, 2.6), (523, .2, 4), (811, .14, 7))) + low(noise(3.2), 1500) * np.exp(-q * 60) * .5, 6, 16000, 1.3), .7)
q = t(.2); save('step', dirt(np.sin(2 * np.pi * np.cumsum(110 * np.exp(-q * 22) + 46) / R) * np.exp(-q * 26) + low(noise(.2), 1900) * (np.exp(-q * 60) * .7 + .35 * np.exp(-((q - .07) * 55) ** 2)), 5, 11000, 1.5), .5)
q = t(.55); save('scrape', dirt(swell(low(noise(.55), 1300) * (.45 + .55 * (np.sin(2 * np.pi * np.cumsum(np.interp(q, [0, .3, .55], [34, 21, 27])) / R) > .1)) + .25 * np.sign(np.sin(2 * np.pi * 61 * q)), [0, .15, .7, 1], [0, 1, .7, 0]), 4, 8000, 1.8), .45)
def caw(o, d_): z = t(d_); return (np.abs((np.cumsum(np.interp(z, [0, d_ * .3, d_], [540, 690, 430]) * (1 + .1 * np.sign(np.sin(2 * np.pi * 47 * z)))) / R) % 1 - .5) * 4 - 1) * np.interp(z, [0, .03, d_ * .7, d_], [0, 1, .7, 0])
save('caw', dirt(mix((0, caw(0, .26)), (.33, caw(0, .22) * .8), (.62, caw(0, .3) * .6)), 4, 9000, 2.2), .5)
