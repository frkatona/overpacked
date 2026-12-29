import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from mystery import *
sc, suns = setup(); LEAP = Vector((-5.6, -.2, 7.0))
s = Shape(); mk_(s if s.mats else (shade(s, -9.2, -3.55, 5.83, .5), s)[1]); scenery = sc
h = person(LEAP, -72, 'leap', 'porter', 'compass', 'tint1', .5); m = person((-8.7, -3.5, 5.83), -60, 'run0', 'ember', 'lid', 'tint2', 2.); b = thing('Hatbox', (1.6, 4.6, 7.6), 128, 1.5, .6); c = thing('Snapcase', (10.3, 4.4, 5.95), 108, 1.5, .8); d = thing('Snapcase', (-2.6, .2, 0), 40, 1.4, .7); e = thing('Duffel', (3.2, 8.4, .7), 150, 1.6); cast = [h, m, b, c, d, e]; H = [2.0, 2.0, 1.3, 1.3, 1.2, 1.3]
v = View((-15.2, -8.6, 10.2), (.6, 3.4, 5.0), 62); G = world_layers(v, scenery, cast, suns); sp = [sprite(o, v, q, scenery, cast, suns) for o, q in zip(cast, H)]
for k in 'ABCD': write_png(np.repeat(np.repeat(np.clip(paint(v, G, sp, k), 0, 1), 2, 0), 2, 1), sys.argv[sys.argv.index('--') + 1] + '/try_%s.png' % k)
print('TRIED', len(IDS))
