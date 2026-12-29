"""blender -b --factory-startup --python tools/mystery_shots.py -- leap | parry | boss | swap | board | sprites"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from mystery import *
which = sys.argv[sys.argv.index('--') + 1]
def tagged(sp, S, who, col): 
    for s in sp:
        if s['who'] in who: s['rim'] = col
    return sp
def marks(places):
    s = Shape(); [shade(s, *p) for p in places]; o = mk_(s, 'Marks'); return o
if which in ('leap', 'swap'):
    sc, suns = setup(.46, 24); C = car_at(.46); hero_at = Vector((3.1, -2.2, 8.0)); sc.append(marks([(3.0, -1.0, .1, .55), (5.3, -6.0, 6.12, .5), (C.x + .3, C.y, C.z, .55), (10.6, 5.0, 5.95, .6), (-8.6, -3.5, 5.83, .5), (-1.6, 3.2, .5, .7)]))
    h = person(hero_at, 24, 'leap', 'porter', 'compass', 'tint1', .6); m = person((5.3, -6.1, 6.12), 14, 'run0', 'ember', 'lid', 'tint2', 2.2); b = thing('Hatbox', (-3.4, 5.6, 9.2), 158, 1.7, .6); c = thing('Snapcase', (10.6, 5.0, 5.95), 128, 1.7, .85); d = thing('Snapcase', (-1.6, 3.2, .5), 166, 1.7, .7); e = thing('Duffel', (-7.8, -3.4, 5.83), -80, 1.5); f = thing('Hatbox', (7.6, 9.6, 8.7), 150, 1.6, .3); cast = [h, m, b, c, d, e, f]; HH = [2.0, 2.0, 1.4, 1.5, 1.5, 1.4, 1.3]
    v = View((8.6, -14.4, 9.3), (.2, 5.4, 6.5), 66); G = world_layers(v, sc, cast, suns); sp = [sprite(o, v, q, sc, cast, suns) for o, q in zip(cast, HH)]
    if which == 'leap':
        S_ = SCHEMES['A']; a = paint(v, G, tagged(sp, S_, [h, m], S_['glow'][2]), 'A')
        for k, u in enumerate((.12, .34, .58, .8)): x, y, _ = v.put(Vector((5.6, -5.4, 6.6)).lerp(hero_at, u) + Vector((0, 0, 1.1 * math.sin(u * 2.2)))); rect(a, x - 2, y - 2, 5, 5, S_['ink']); rect(a, x - 1, y - 1, 3, 3, S_['scarf'][2])
        x, y, _ = v.put((6.0, -5.3, 6.2)); puff(a, [(x - 7, y + 1, 4), (x - 1, y - 2, 5), (x + 6, y + 1, 3.4)], S_['pale'][2], S_['pale'][1], S_['ink'])
        for zone, z in ((C + Vector((0, 0, 1.0)), 0),): x, y, _ = v.put(zone); 
        tags(a, S_, 5); write(a, 'CLUES 2/5', 9, 28, S_['pale'][2], 1, S_['ink']); write(a, 'NIGHT 3', W8 - width('NIGHT 3', 2) - 12, 10, S_['gold'][2], 2, S_['ink'], 2); slots(a, S_, ['porter', 'ember'], 0); say8(a, S_, ['THE LAST TRAIN LEFT IN 1961.', 'SO WHO KEEPS CLEANING THE RAILS?'], 12, 230, None); big(a, '1_rooftop_leap')
    else:
        P = {k: paint(v, G, tagged([dict(q) for q in sp], SCHEMES[k], [h, m], SCHEMES[k]['glow'][2]), k) for k in 'ABCD'}; y, x = np.mgrid[0:H8, 0:W8]; u = x + (y - H8 / 2) * .34; a = P['A'].copy(); cuts = [-99, 128, 246, 362, 999]
        for i, k in enumerate('ABCD'): m_ = (u >= cuts[i]) & (u < cuts[i + 1]); a[m_] = P[k][m_]
        for c_ in cuts[1:4]: a[np.abs(u - c_) < 4] = hexs('0c0620'); a[np.abs(u - c_) < 2] = hexs('ffffff')
        for i, (k, t, n) in enumerate((('A', 'TUESDAY', 14), ('B', 'A LIE', 142), ('C', 'IT IS HERE', 258), ('D', 'PARRY', 392))): write(a, t, n, 250 - 0, SCHEMES[k]['pale'][2], 1, '0c0620', 2)
        big(a, '4_four_colour_schemes')
elif which == 'parry':
    MOON[0], MOON[1] = math.radians(62), math.radians(15); sc, suns = setup(.8, 24); X, Y, Z = 10.4, 5.2, 5.95; sc.append(marks([(X - 1.35, Y - .5, Z, .6), (X + 1.1, Y - .2, Z, .7)])); h = person((X - 1.35, Y - .5, Z), -78, 'brace', 'porter', 'compass', 'tint1', 1.4); c = thing('Snapcase', (X + .95, Y - .2, Z + .5), 118, 2.1, .8); b = thing('Hatbox', (X - 4.2, Y + 7.5, Z + 3.4), 170, 1.7, .5); cast = [h, c, b]
    v = View((X - 2.1, Y - 6.4, Z + 1.75), (X + .1, Y + .2, Z + 1.5), 58); G = world_layers(v, sc, cast, suns); sp = [sprite(o, v, q, sc, cast, suns) for o, q in zip(cast, (2.0, 1.75, 1.4))]; S_ = SCHEMES['D']; a = paint(v, G, [], 'D'); T = table(S_); cx, cy, _ = v.put((X - .22, Y - .5, Z + 1.3)); rays(a, cx, cy, S_['ink'], 74, .30, 5, .03)
    star(a, cx, cy, 86, 44, 13, 'ffffff', S_['ink'], .2, 3); star(a, cx, cy, 60, 27, 11, 'fff04c', None, .5)
    for s in sorted(sp, key=lambda q: -q['z']): s['rim'] = 'ffffff'; draw(a, s, SCHEMES['A'] if s['who'] == h else SCHEMES['B'], table(SCHEMES['A']) if s['who'] == h else table(SCHEMES['B']))
    star(a, cx + 2, cy - 4, 25, 6, 6, 'ffffff', S_['ink'], .3, 2); star(a, cx + 2, cy - 4, 13, 4, 6, '14c8e8', None, .8); [star(a, cx + q * math.cos(t), cy + q * .8 * math.sin(t), 7, 2.4, 4, 'fff04c', S_['ink'], t) for t, q in ((2.2, 78), (.6, 92), (-1.0, 84), (-2.6, 90), (3.4, 100), (1.4, 80))]
    write(a, 'CLANG', 17, 21, '14c8e8', 6, S_['ink'], 4); write(a, 'CLANG', 14, 18, 'ff2c84', 6, 'ffffff', 1); tags(a, SCHEMES['A'], 5, 7, 8, 248); say8(a, SCHEMES['A'], ['IT FLINCHED BEFORE YOU HIT IT.', 'IT KNOWS THIS SHIELD.'], None, 230, 'CLUE 3'); big(a, '2_parry')
elif which == 'boss':
    MOON[0], MOON[1] = math.radians(80), math.radians(15.5); sc, suns = setup(.2, 24); sc.append(marks([(0, 4, .5, 2.3), (-3.0, -4.3, 2.73, .5), (1.2, -5.5, .1, .5), (3.9, -.6, .1, .6)])); s = Shape(); [suitcase(s, 2.6, 1.9, .9, (-3.0 + .1 * i, -4.3, .45 + .9 * i), 8 * (-1) ** i, ['coral', 'mustard', 'navy'][i]) for i in range(3)]; sc.append(mk_(s, 'Step'))
    w = thing('Wardrobe', (0, 4, .5), 172, 1.55, None); p = parts(w); p['ArmL'].rotation_euler = (2.7, -.45, 0); p['ArmR'].rotation_euler = (1.2, .2, 0); p['DoorL'].rotation_euler.z = 1.5; p['DoorR'].rotation_euler.z = -1.5
    h = person((-3.0, -4.3, 2.73), -16, 'point', 'porter', 'compass', 'tint1', .3); m = person((1.2, -5.6, .1), 12, 'swing', 'ember', 'lid', 'tint2', 1.9); c = thing('Snapcase', (3.9, -.6, .1), 158, 1.8, .9); d = thing('Snapcase', (-5.6, 1.6, .1), 205, 1.8, .7); e = thing('Hatbox', (4.6, 3.0, 6.6), 165, 1.8, .5); cast = [w, h, m, c, d, e]
    v = View((-3.3, -17.2, 4.6), (.35, 4, 5.0), 58); G = world_layers(v, sc, cast, suns); sp = [sprite(o, v, q, sc, cast, suns, el=0 if o == w else 6) for o, q in zip(cast, (7.4, 2.0, 2.0, 1.6, 1.6, 1.1))]; S_ = SCHEMES['C']; a = paint(v, G, tagged(sp, S_, [w], S_['glow'][0]) and tagged(sp, S_, [h, m], S_['pale'][2]), 'C')
    x, y, _ = v.put((0, 4, .6)); rect(a, 8, 246, 200, 12, S_['ink']); rect(a, 10, 248, 196, 8, S_['dark'][1]); rect(a, 10, 248, 132, 8, S_['bad'][0]); rect(a, 10, 248, 132, 3, S_['bad'][1]); write(a, 'THE WARDROBE', 10, 230, S_['pale'][2], 2, S_['ink'], 2); tags(a, S_, 4); say8(a, S_, ['YOU LEFT WITHOUT YOUR COAT.', 'I HAVE KEPT IT WARM.'], 288, 18, 'IT', 184); big(a, '3_the_wardrobe')
elif which == 'board':
    begin(); S_ = SCHEMES['A']; r = np.random.default_rng(3); a = np.zeros((H8, W8, 3)); a[:] = hexs('3a1280'); n = r.random((H8, W8)); a[n > .86] = hexs('4a1c98'); a[n < .1] = hexs('2c0c68'); rect(a, 0, 0, W8, 4, S_['strap'][0]); rect(a, 0, H8 - 4, W8, 4, S_['strap'][0]); C_ = 24; X0, Y0 = 150, 58; cells = {(x, y) for x in range(1, 7) for y in range(0, 5)} - {(1, 0), (6, 0), (6, 4)} | {(7, 2)}
    panel(a, X0 - 8, Y0 - 8, 8 * C_ + 16, 6 * C_ + 16, S_['strap'][1], S_['bag'][1], S_['ink'])
    for x in range(8):
        for y in range(6):
            q = X0 + x * C_, Y0 + y * C_
            if (x, y) in cells: rect(a, q[0], q[1], C_, C_, S_['ink']); rect(a, q[0] + 1, q[1] + 1, C_ - 2, C_ - 2, 'ffe9a8' if (x + y) % 2 else 'ffd98a')
            else: rect(a, q[0] + 1, q[1] + 1, C_ - 2, C_ - 2, S_['strap'][0]); rect(a, q[0] + 11, q[1] + 11, 2, 2, S_['strap'][2]) 
            if (x, y) in {(1, 0), (0, 2), (6, 4), (3, 5)}: rect(a, q[0] + 2, q[1] + 2, 20, 20, S_['strap'][1]); write(a, '+', q[0] + 7, q[1] + 7, S_['gold'][2], 2)
    pos = dict(porter=(2, 0, 0), file=(3, 0, 0), ember=(4, 0, 0), oil=(5, 0, 0), compass=(1, 3, 0), rivets=(3, 3, 0), tea=(5, 2, 0), apple=(4, 3, 0), mustard=(6, 2, 0), bell=(1, 2, 0)); mid = {}
    for k, (x, y, t) in pos.items(): ic = icon8(k, C_ - 2, S_, t); h_, w_ = ic[1].shape; q = X0 + x * C_ + 1, Y0 + y * C_ + 1; place(a, ic, q[0], q[1], S_, 2); mid[k] = q[0] + w_ / 2, q[1] + h_ / 2
    pin = lambda x, y, c: (star(a, x, y, 4, 4, 5, c, S_['ink'], 0, 1), rect(a, x - 1, y - 2, 2, 2, 'ffffff'))
    for p_, q_ in (('file', 'porter'), ('file', 'ember'), ('oil', 'ember'), ('rivets', 'compass'), ('bell', 'compass'), ('apple', 'tea'), ('mustard', 'tea')): A_, B_ = [np.array(mid[k]) for k in (p_, q_)]; cord(a, A_, B_, 'ff2c5c', S_['ink'], 5, 2); pin(*A_, 'ff2c5c'); pin(*B_, S_['gold'][2])
    write(a, 'WHAT HAVE YOU GOT ON YOU?', (W8 - width('WHAT HAVE YOU GOT ON YOU?', 2)) // 2, 15, S_['gold'][2], 2, S_['ink'], 2); write(a, 'RED STRING JOINS WHAT HELPS TO WHAT IT HELPS', (W8 - width('RED STRING JOINS WHAT HELPS TO WHAT IT HELPS')) // 2, 34, S_['pale'][1], 1, S_['ink'])
    panel(a, 10, 50, 116, 168, S_['ink'], S_['coral'][1], S_['ink']); write(a, 'THE COUNTER', 17, 57, S_['coral'][2]); write(a, '14G', 104, 57, S_['gold'][2])
    for i, (k, nm, c) in enumerate((('brolly', 'BROLLY BLADE', 6), ('lid', 'PAN LID', 3), ('metronome', 'METRONOME', 6), ('laces', 'LACES', 3))):
        y = 69 + i * 37; rect(a, 14, y, 108, 34, S_['dark'][1]); rect(a, 14, y, 3, 34, (S_['teal'], S_['pale'], S_['plum'], S_['pale'])[i][1]); ic = icon8(k, 8 if k == 'brolly' else 14, S_); place(a, ic, 33 - ic[1].shape[1] / 2, y + 17 - ic[1].shape[0] / 2, S_, 1); write(a, nm, 48, y + 8, S_['pale'][2]); write(a, '%d GOLD' % c, 48, y + 20, S_['gold'][1])
    panel(a, 364, 50, 106, 126, S_['ink'], S_['glow2'][0], S_['ink']); write(a, 'WHAT WE KNOW', 371, 57, S_['glow2'][1]); [(write(a, l, 371, 71 + i * 12, S_['pale'][1]), write(a, v_, 463 - width(v_), 71 + i * 12, S_['pale'][2])) for i, (l, v_) in enumerate((('HEALTH', '110'), ('SWORD', '44/S'), ('FLYING', '9'), ('BURNS', '9/S'), ('SHIELD', '93%'), ('TEA', '+8'), ('PAY', '10G')))]; write(a, 'CLUES', 371, 160, S_['coral'][2]); [star(a, 418 + i * 11, 163, 4, 1.8, 5, S_['gold'][2] if i < 3 else S_['dark'][2], None, -math.pi / 2) for i in range(5)]
    panel(a, 364, 186, 106, 32, S_['teal'][1], S_['teal'][2], S_['ink']); write(a, 'GO OUT', 364 + (106 - width('GO OUT', 2)) // 2, 197, S_['ink'], 2); say8(a, S_, ['THE NAIL FILE HAS SOMEBODY ELSE\'S INITIALS ON IT.'], None, 232); cx, cy = 318, 206; poly(a, [(cx, cy), (cx, cy + 14), (cx + 4, cy + 10), (cx + 7, cy + 16), (cx + 9, cy + 15), (cx + 6, cy + 9), (cx + 11, cy + 9)], 'ffffff', S_['ink'], 1); big(a, '5_the_evidence_board')
elif which == 'sprites':
    begin(); suns = (lights() and [], [light('SUN', (0, 0, 9), (0, 0, 0), 2.7, 'ff0000', 1), light('SUN', (0, 0, 9), (0, 0, 0), 3.0, '00ff00', 1)]); [o for o in bpy.data.objects if o.type == 'LIGHT' and o not in suns[1] and bpy.data.objects.remove(o)]; suns[1][1].data.use_shadow = False
    v = View((0, -20, 0), (0, 0, 0), 2 * math.degrees(math.atan(240 / (20 * 21.5)))); a = np.zeros((H8, W8, 3)); y, x = np.mgrid[0:H8, 0:W8]; bands = [(0, 96, 'A'), (96, 184, 'B'), (184, 270, 'C')]
    for y0, y1, k in bands: S_ = SCHEMES[k]; m_ = (y >= y0) & (y < y1); a[m_] = hexs(S_['sky'][1] if k != 'C' else S_['sky'][2]); a[m_ & ((x + y) % 44 < 22)] = hexs(S_['sky'][2] if k != 'C' else S_['sky'][3]); a[m_ & (y > y1 - 14)] = hexs(S_['ground'][1]); a[m_ & (y >= y1 - 16) & (y <= y1 - 14)] = hexs(S_['ink']); a[(y >= y1 - 2) & (y < y1 + 1)] = hexs(S_['ink'])
    def put_row(objs, k, base, high, xs):
        for o, X_ in zip(objs, xs): s = sprite(o, v, high, [], [o], suns); [q.__setattr__('hide_render', True) for q in family(o)]; s['x'] = X_ - s['size'] // 2; f = s['id'] > 0; low = np.where(f.any(1))[0].max(); s['y'] = base - low; s['rim'] = SCHEMES[k]['glow'][2]; draw(a, s, SCHEMES[k], table(SCHEMES[k]))
    xs = [44 + i * 56 for i in range(8)]; O_ = []
    for i in range(8): o = person((0, 0, 0), 180 - i * 45, 'ready', 'porter', 'compass', 'tint1', .4); [q.__setattr__('hide_render', True) for q in family(o)]; O_.append(o)
    put_row(O_, 'A', 88, 2.0, xs); O_ = []
    for i, p_ in enumerate(('run0', 'run1', 'run2', 'leap', 'swing', 'slash', 'brace', 'plunge')): o = person((0, 0, 0), -90 if p_ != 'brace' else -120, p_, 'ember', 'lid', 'tint2', i * .8); [q.__setattr__('hide_render', True) for q in family(o)]; O_.append(o)
    put_row(O_, 'B', 176, 2.0, xs); O_ = []; S_ = SCHEMES['B']; arc(a, xs[4] + 6, 142, 18, 31, 100, -30, 'fffff0', S_['ink'], .95, 0, S_['glow'][1]); arc(a, xs[5] + 8, 150, 16, 29, 60, -60, 'fffff0', S_['ink'], .7, 0, S_['glow'][1]); star(a, xs[7] + 28, 172, 9, 3.5, 6, 'fffff0', S_['ink'], .2)
    for n, yaw, k_ in (('Snapcase', 150, 1.7), ('Snapcase', 230, 1.7), ('Hatbox', 165, 1.6), ('Duffel', 130, 1.7), ('Hamper', 170, 1.3), ('Trunk', 155, 1.25), ('Purse', 190, 2.0)): o = thing(n, (0, 0, 0), yaw, k_, .7); [q.__setattr__('hide_render', True) for q in family(o)]; O_.append(o)
    for o, X_, hh in zip(O_, (36, 92, 152, 214, 282, 358, 436), (1.7, 1.7, 1.5, 1.6, 1.8, 2.6, 1.3)): put_row([o], 'C', 262, hh, [X_])
    for t, y_, k in (('EIGHT SIDES, ALWAYS TURNED TO YOU', 5, 'A'), ('ONE DRAWING FOR EVERY BEAT', 101, 'B'), ('THE LUGGAGE', 189, 'C')): write(a, t, 8, y_, SCHEMES[k]['pale'][2], 1, SCHEMES[k]['ink'], 1)
    big(a, '6_the_sprites')
