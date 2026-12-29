"""Six seconds of it moving:  blender -b --factory-startup --python tools/mystery_clip.py -- <first> <last> <folder>   and ffmpeg puts the pictures together."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from mystery import *
F0, F1, DIR = int(sys.argv[-3]), int(sys.argv[-2]), sys.argv[-1]; MOON[0], MOON[1] = math.radians(100), math.radians(13)
sc, suns = setup(.46, 24); C = car_at(.46); A0, A1 = Vector((10.0, -5.45, 6.12)), Vector((4.7, -5.1, 6.12)); L0, L1 = C + Vector((.5, -.5, 0)), C + Vector((.9, .1, 0)); R0 = Vector((9.0, 4.5, 5.95)); FOE = Vector((11.2, 5.7, 5.95)); N = 86
folk = {p: person((0, 0, 0), 0, p, 'porter', 'compass', 'tint1', i * 1.3) for i, p in enumerate(('run0', 'run1', 'run2', 'leap', 'high', 'plunge', 'brace', 'slash', 'point'))}; bag = [thing('Snapcase', FOE, 128, 1.9, q) for q in (.25, .85)]; hats = [thing('Hatbox', (-4.0, 6.5, 9.0), 150, 1.7, .5), thing('Hatbox', (5.5, 11, 9.6), 170, 1.7, .4)]; duf = thing('Duffel', (-7.8, -3.4, 5.83), -80, 1.5); it = thing('Wardrobe', (0, 4, .5), 262, 1.5, None); q = parts(it); q['DoorL'].rotation_euler.z = 1.5; q['DoorR'].rotation_euler.z = -1.5; q['ArmL'].rotation_euler = (2.5, -.4, 0); q['ArmR'].rotation_euler = (2.3, .4, 0); cast = [*folk.values(), *bag, *hats, duf, it]
mark = Shape(); shade(mark, 0, 0, 0, .55); mark = mk_(mark, 'Mark'); sc.append(mark)
KEYS = [(0, (15.2, -10.8, 8.9), (7.4, -4.6, 7.3)), (17, (10.8, -12.0, 9.2), (3.4, -2.4, 7.6)), (33, (5.4, -7.6, 9.0), (.4, 2.2, 7.3)), (43, (1.6, -7.4, 9.6), (4.6, 3.2, 8.9)), (53, (4.6, -2.0, 8.4), (9.6, 4.6, 7.2)), (61, (6.6, -1.7, 7.9), (10.0, 4.9, 7.2))]
def cam(f):
    if f >= 61:
        t = min(1, (f - 61) / 21); t = t * t * (3 - 2 * t); a = math.radians(-117.6 + t * 143); r = 7.45 - .6 * t; c = Vector((10.0, 4.9, 0)).lerp(Vector((8.6, 4.4, 0)), t); return c + Vector((r * math.cos(a), r * math.sin(a), 7.9 + .9 * t)), Vector((c.x, c.y, 7.2 - .1 * t))
    for (a, e0, l0), (b, e1, l1) in zip(KEYS, KEYS[1:]):
        if a <= f <= b: t = (f - a) / (b - a); t = t * t * (3 - 2 * t); return Vector(e0).lerp(Vector(e1), t), Vector(l0).lerp(Vector(l1), t)
def hop(a, b, t, up): p = a.lerp(b, t); p.z += up * 4 * t * (1 - t); return p
def face(a, b): d = b - a; return math.degrees(math.atan2(-d.x, d.y))
RUN = ('run0', 'run1', 'run2', 'run1')
def act(f):
    """Where the traveller is, which way they look, which drawing it is, and where their shadow falls."""
    if f < 15: p = A0.lerp(A1, f / 15); return p, face(A0, A1), RUN[f // 2 % 4], p.z
    if f < 32: t = (f - 15) / 17; p = hop(A1, L0, t, 2.5); return p, face(A1, L0), 'leap' if t < .8 else 'plunge', L0.z if t > .7 else .1 if t > .12 else 6.12
    if f < 37: p = L0.lerp(L1, (f - 32) / 5); return p, face(L0, L1), RUN[f // 2 % 4], C.z
    if f < 52: t = (f - 37) / 15; p = hop(L1, R0, t, 1.9); return p, face(L1, R0), 'high' if t < .45 else 'leap', R0.z if t > .72 else .1 if t > .1 else C.z
    if f < 60: return R0, face(R0, FOE), 'brace', R0.z
    if f < 67: return R0 + (FOE - R0).normalized() * min(.7, (f - 60) * .25), face(R0, FOE), 'slash', R0.z
    return R0 + (FOE - R0).normalized() * .7, face(R0, FOE) + 25, 'point', R0.z
for f in range(F0, F1):
    e, l = cam(f); v = View(e, l, 62); p, yaw, pose, floor = act(f); o = folk[pose]; o.location = p; o.rotation_euler.z = math.radians(yaw); mark.location = (p.x, p.y, floor); key = 'A' if f < 54 else 'D' if f < 59 else 'B' if f < 70 else 'C'; S_ = SCHEMES[key]; G = world_layers(v, sc, cast, suns); on = [(o, 2.0)]
    jump = 0 if f < 48 else max(0, math.sin((f - 48) / 7 * 3.1)) * .8; b = None
    if f < 60: b = bag[1 if 50 <= f else 0]; b.location = FOE + (R0 - FOE).normalized() * (0 if f < 48 else min(1.1, (f - 48) * .2)) + Vector((0, 0, jump if f < 55 else .35 + .12 * (f - 55))); on.append((b, 1.65))
    for i, h in enumerate(hats): h.location.z = 9.0 + i * .6 + .35 * math.sin(f * .45 + i * 2); on.append((h, 1.45))
    on.append((duf, 1.4)); 
    if f >= 70: on.append((it, 7.2))
    sp = [sprite(q, v, hh, sc, cast, suns, step=4, el=6) for q, hh in on]; sp[0]['rim'] = S_['glow'][2]
    if key == 'D':
        a = paint(v, G, [], 'D'); x, y, _ = v.put((R0 + FOE) / 2 + Vector((0, 0, 1.3))); rays(a, x, y, S_['ink'], 66, .27, f, .03); R_ = 40 + 14 * (f - 54); star(a, x, y, R_, R_ * .52, 13, 'ffffff', S_['ink'], f * .5, 3); star(a, x, y, R_ * .7, R_ * .32, 11, 'fff04c', None, f * .8)
        for s in sorted(sp[:2], key=lambda q_: -q_['z']): s['rim'] = 'ffffff'; k = 'A' if s is sp[0] else 'B'; draw(a, s, SCHEMES[k], table(SCHEMES[k]))
        star(a, x, y - 3, 22 - 2 * (f - 54), 6, 6, 'ffffff', S_['ink'], f)
        if f > 54: write(a, 'CLANG', 283, 19, '14c8e8', 6, S_['ink'], 4); write(a, 'CLANG', 280, 16, 'ff2c84', 6, 'ffffff', 1)
    else: a = paint(v, G, sp, key, f * .12)
    if f in (0, 4, 8, 12, 33, 35): x, y, _ = v.put(p); puff(a, [(x + 6, y + 1, 3), (x + 11, y - 2, 4)], S_['pale'][2], S_['pale'][1], S_['ink'])
    if 32 <= f < 35 or 52 <= f < 54: x, y, _ = v.put(p); d = 6 + 5 * (f % 4); puff(a, [(x - d, y, 4), (x + d, y, 4), (x - d * 1.6, y - 2, 3), (x + d * 1.6, y - 2, 3)], S_['pale'][2], S_['pale'][1], S_['ink'])
    if 60 <= f < 68:
        x, y, _ = v.put(FOE + Vector((-.5, -.4, 1.1))); t = f - 60
        if t < 4: arc(a, x - 14, y + 4, 26, 52 + 4 * t, 110 - t * 14, -70 - t * 14, 'fffff0', S_['ink'], .72, .35, S_['glow'][1])
        r = random.Random(5)
        for i in range(17): an, sp_ = r.uniform(-2.9, .1), r.uniform(5, 13); X, Y = x + math.cos(an) * sp_ * t, y + math.sin(an) * sp_ * t + 1.1 * t * t; z = max(2, 8 - t); c_ = ('coral', 'gold', 'strap', 'pale')[i % 4]; star(a, X, Y, z, z * .75, 2 + i % 2, S_[c_][1], S_['ink'], t * .7 + i, 1)
        if t < 3: star(a, x, y, 34 - 7 * t, 13, 9, 'fffff0', S_['ink'], t)
    tags(a, S_, 5); write(a, 'CLUES %d/5' % (2 if f < 60 else 3), 9, 28, S_['pale'][2], 1, S_['ink']); lie = 'A WITNESS LIED.' if f < 70 else 'IT WAS NEVER IN THE CUPBOARD.'
    if f >= 62: say8(a, S_, [lie[:max(0, (f - (62 if f < 70 else 72)) * 4)] if f < 80 else lie], 12, 236, None, width(lie) + 24)
    write_png(np.clip(a, 0, 1), '%s/f%03d.png' % (DIR, f))
print('FRAMES', F0, F1)
