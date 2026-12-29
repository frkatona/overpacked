"""The voices of the Choir Loft (loft.gd): hens that sing, a possum's tail, a washing line, hotel guests, and eight pieces of luggage. Concert pitch, A at 440. What goes on for as long as a key is held is a whole
number of waves long, so that it goes round without a seam and stays in tune. Prints how far each is off, in cents (hundredths of a semitone)."""
import numpy as np, wave, os
R = 44100; OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'audio'); rng = np.random.default_rng(440); hz = lambda n: 440 * 2 ** ((n - 69) / 12); t = lambda d: np.arange(int(R * d)) / R
def save(name, x, v=.7): x = x / np.abs(x).max() * v; w = wave.open(os.path.join(OUT, name + '.wav'), 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
def low(x, f): X = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(X / (1 + (q / f) ** 2), len(x))
def turns(n, about=1.1):
    """How many waves of that note, and in how many samples, so that both come out whole."""
    f = hz(n); best = min(((abs(1200 * np.log2(k * R / round(k * R / f) / f)), k) for k in range(int(f * about * .8), int(f * about * 1.2))), key=lambda q: q[0]); return best[1], round(best[1] * R / f)
def sung(name, n, forms, tilt=1.2, choir=.35, breath=.0):
    k, m = turns(n); q = np.arange(m) / m; f0 = k * R / m; x = np.zeros(m)
    for h in range(1, int(9000 / f0)):
        f = f0 * h; a = h ** -tilt * (.04 + sum(g * np.exp(-((f - c) / w) ** 2) for c, w, g in forms)); x += a * np.sin(2 * np.pi * k * h * q + rng.uniform(0, 6.3)) + a * (choir if h > 1 else 0) * (np.sin(2 * np.pi * (k * h + max(1, round(h * .8))) * q + rng.uniform(0, 6.3)) + np.sin(2 * np.pi * (k * h - max(1, round(h * .8))) * q + rng.uniform(0, 6.3)))
    save(name, x, .5); return 1200 * np.log2(f0 / hz(n))
off = {}
for n in (48, 60, 72, 84): off['hen_%d' % n] = sung('hen_%d' % n, n, ((780, 260, 1.), (1350, 300, .8), (2900, 500, .35)), .7)            # "bawk", held
for n in (48, 60, 72, 84): off['tail_%d' % n] = sung('tail_%d' % n, n, ((420, 420, 1.), (1000, 500, .25)), 1.7, .12)                      # a saw, or somebody humming in a pipe
def pluck(n, d=3.2):
    """A string, by its own waves: each a little sharper than it ought to be, and gone sooner."""
    q = t(d); f = hz(n); x = sum(np.sin(2 * np.pi * f * k * np.sqrt(1 + 5e-5 * k * k) / np.sqrt(1 + 5e-5) * q) * np.sin(np.pi * k * .19) / k ** .9 * np.exp(-q * (1.1 + .42 * k) * (f / 220) ** .35) for k in range(1, int(min(24, 9000 / f)) + 1)); return (x + np.pad(low(rng.standard_normal(400), 5000) * np.linspace(1, 0, 400) * .5, (0, len(q) - 400))) * np.minimum(1, (d - q) / .3)
for n in (36, 48, 60, 72, 84): save('line_%d' % n, pluck(n), .6)
def guest(n, d=1.5): q = t(d); f = hz(n); return (np.sin(2 * np.pi * f * q) * np.exp(-q * 3.4) + .5 * np.sin(2 * np.pi * f * 2 * q) * np.exp(-q * 5) + .22 * np.sin(2 * np.pi * f * 4 * q) * np.exp(-q * 9) + .12 * np.sin(2 * np.pi * f * 6.27 * q) * np.exp(-q * 22)) * np.minimum(1, q / .004) * np.minimum(1, (d - q) / .2)
for n in (60, 72, 84): save('guest_%d' % n, guest(n), .5)
# The luggage: a trunk, a hatbox, two sizes of case, a purse, a lid, a birdcage and somebody's cow
q = t(.42); save('drum_0', np.sin(2 * np.pi * np.cumsum(46 + 120 * np.exp(-q * 34)) / R) * np.exp(-q * 8.5) + .3 * low(rng.standard_normal(len(q)), 2500) * np.exp(-q * 160), .9)
q = t(.3); save('drum_1', (rng.standard_normal(len(q)) - .7 * low(rng.standard_normal(len(q)), 900)) * np.exp(-q * 17) * .6 + (np.sin(2 * np.pi * 188 * q) + .6 * np.sin(2 * np.pi * 331 * q)) * np.exp(-q * 24), .75)
def metal(d, fall, lo): q = t(d); x = sum(np.sign(np.sin(2 * np.pi * f * q)) for f in (2071, 3113, 4153, 5437, 6211, 8317)) + 2.4 * rng.standard_normal(len(q)); return (x - low(x, lo)) * np.exp(-q * fall)
save('drum_2', metal(.09, 60, 6000), .4); save('drum_3', metal(.55, 8, 5500), .42)
for i, f in ((4, 98), (5, 156)): q = t(.5); save('drum_%d' % i, np.sin(2 * np.pi * np.cumsum(f * (1 + .55 * np.exp(-q * 22))) / R) * np.exp(-q * 7.5) + .18 * low(rng.standard_normal(len(q)), 3000) * np.exp(-q * 90), .8)
save('drum_6', metal(1.9, 2.4, 3200), .5); q = t(.4); save('drum_7', (np.sign(np.sin(2 * np.pi * 562 * q)) + np.sign(np.sin(2 * np.pi * 845 * q))) * np.exp(-q * 11) * .7 + np.sin(2 * np.pi * 562 * q) * np.exp(-q * 7), .5)
q = t(.05); save('peck', low(rng.standard_normal(len(q)), 4500) * np.exp(-q * 110), .35); q = t(.06); save('click_hi', np.sin(2 * np.pi * 1760 * q) * np.exp(-q * 90), .5); save('click_lo', np.sin(2 * np.pi * 1175 * q) * np.exp(-q * 90), .4)
print('LOFT sounds; furthest off pitch: %.3f cents' % max(abs(v) for v in off.values()))
# And by ear, that is, by counting: what note does each file sound?
for name in ['hen_%d' % n for n in (48, 60, 72, 84)] + ['tail_%d' % n for n in (48, 60, 72, 84)] + ['line_%d' % n for n in (36, 48, 60, 72, 84)] + ['guest_%d' % n for n in (60, 72, 84)]:
    w = wave.open(os.path.join(OUT, name + '.wav')); x = np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(float); n = int(name.split('_')[1]); f = hz(n); N = 1 << 20; X = np.abs(np.fft.rfft(x * np.hanning(len(x)), N)); fr = np.fft.rfftfreq(N, 1 / R); m = (fr > f * .97) & (fr < f * 1.03); got = fr[m][X[m].argmax()]; c = 1200 * np.log2(got / f); assert abs(c) < 3, (name, c); print('%s %+.1f' % (name, c), end='; ')
print()
