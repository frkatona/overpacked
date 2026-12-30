"""What Mr. Loomis plays with the Jubilee Four, note for note over their one song (make_arcade_sounds.py, "joyful"), on a flute; and the balls in the pit. Run with Blender's own Python, like make_audio.py."""
import numpy as np, wave, os
R = 44100; OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'audio'); rng = np.random.default_rng(61); hz = lambda n: 440 * 2 ** ((n - 69) / 12); t = lambda d: np.arange(int(R * d)) / R
def save(name, x, v): x = x / np.abs(x).max() * v; w = wave.open(os.path.join(OUT, name + '.wav'), 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
def band(x, a, b): X = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / R); X[(q < a) | (q > b)] = 0; return np.fft.irfft(X, len(x))
def flute(n, d, v=1., crack=False):
    q = t(d); vib = 1 + .006 * np.sin(2 * np.pi * 5.2 * q) * np.clip((q - .18) / .3, 0, 1); f = hz(n) * vib * (1 - .03 * np.exp(-q * 40)); f = f * (1 + (q > d * .55) * .5 * crack) if crack else f; ph = 2 * np.pi * np.cumsum(f) / R; env = np.minimum(1, q / .035) * np.minimum(1, (d - q) / .05)
    breath = band(rng.standard_normal(len(q)), hz(n) * .8, hz(n) * 3.2) * (.05 + .25 * np.exp(-q * 30)); return (np.sin(ph) + .28 * np.sin(2 * ph) + .07 * np.sin(3 * ph) + breath) * env * v
B = 60 / 118; TUNE = [(0, 67, 1), (1, 71, .5), (1.5, 74, 1), (2.5, 76, .5), (3, 74, 1), (4, 71, .5), (4.5, 72, .5), (5, 71, .5), (5.5, 69, .5), (6, 67, 2), (8, 69, 1), (9, 72, .5), (9.5, 76, 1), (10.5, 78, .5), (11, 76, 1), (12, 74, .5), (12.5, 73, .5), (13, 74, .5), (13.5, 71, .5), (14, 69, 2)]
G = [0, 2, 4, 6, 7, 9, 11]   # what G major has over a C
def third(n):   # two steps of the scale up
    s = [k * 12 + g for k in range(3, 10) for g in G]; i = min(range(len(s)), key=lambda j: abs(s[j] - n)); return s[i + 2]
n = int(R * (32 * B + 2)); x = np.zeros(n)
def put(b, w): i = int(b * B * R) + int(.035 * R); w = w[:max(0, n - i)]; x[i:i + len(w)] += w   # always a little behind, like somebody reading it
for b, k, d in TUNE: put(b, flute(third(k), d * B * .96, .8))
for b, k, d in TUNE:   # the second time he has got the idea, and decorates
    m = k + 12 if b < 8 else third(k) + (12 if b > 11 else 0); m = m - 12 if m > 93 else m
    if d >= 2: [put(16 + b + i * .125, flute(m + (2 if i % 2 else 0), .125 * B * 1.05, .7)) for i in range(8)]; put(17 + b, flute(m, 1. * B, .75, crack=b > 13))
    else: put(16 + b, flute(m, d * B * .94, .75))
sp = 1 + .006 * np.sin(2 * np.pi * .9 * np.arange(n) / R) + .004 * np.sin(2 * np.pi * 3.7 * np.arange(n) / R); k = int(R * 2.6); sp[-k:] *= np.linspace(1, .32, k) ** 1.2; x = np.interp(np.cumsum(sp), np.arange(n), x, right=0); save('joyful_flute', np.round(x / np.abs(x).max() * 40) / 40, .6)
q = t(.4); save('flute_up', sum(np.pad(flute(k, .1, .8), (int(i * .07 * R), 0))[:int(.6 * R)] if False else np.pad(flute(k, .12, .8), (int(i * .08 * R), int((4 - i) * .08 * R))) for i, k in enumerate((79, 83, 86, 91, 90))), .4)
q = t(.09); save('pit', np.sin(2 * np.pi * np.cumsum(520 * np.exp(-q * 22) + 190) / R) * np.exp(-q * 55) + .35 * band(rng.standard_normal(len(q)), 900, 5200) * np.exp(-q * 90), .55)
q = t(.55); y = np.zeros(len(q))
for i in range(13): a = int(rng.uniform(0, .34) ** 1.3 * R); z = t(.08); f = rng.uniform(330, 760); w = np.sin(2 * np.pi * np.cumsum(f * np.exp(-z * 20) + 160) / R) * np.exp(-z * 50) * rng.uniform(.3, 1); y[a:a + len(w)] += w[:len(y) - a]
save('pit_in', y + .3 * band(rng.standard_normal(len(q)), 500, 3800) * np.exp(-q * 9), .6); print('BAND %.1f s' % (n / R))
