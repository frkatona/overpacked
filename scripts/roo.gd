class_name Roo
extends RefCounted
## THE UNPOUCHABLES, the big machine at Deacon Possum's: six kangaroos with a gift each against emus, and against whoever sent them. One to four play. All of it is worked out here, on the copy that hosts
## the game, sixty times a second; what is seen of it goes to the others as a couple of hundred bytes, and everybody draws the picture from that. x is along the street, y how near to you, z how high.

const W := 320.
const TOP := 126.
const LOW := 188.
const LONG := 1280.
enum {TITLE, PICK, PLAY, CLEAR, OVER, END}
enum {WALK, JAB, HOOK, KICK, JUMP, AIRKICK, GIFT, HURT, FLY, DOWN, WIN, WIND, ROLL, ABOVE, DROP, THROW, RISE}
const NAMES := ["SQUINT", "SPOONS", "DOWNPOUR", "BIG TIN", "HICCUP", "SPARKLER"]
const WHAT := ["LOOKS AT THINGS, HARD", "THE BEST THERE IS AT SOUP", "BRINGS HER OWN WEATHER", "KEEPS UNTIL 1974", "IS NEVER QUITE THERE", "AND JOEY"]
const PACE := [74., 82., 72., 62., 80., 86.]
const HARD := [1., 1.1, .95, 1.4, 1., .85]
const FOES := [{name = "EMU", hp = 26., pace = 52., dmg = 6., pts = 100}, {name = "EMU", hp = 22., pace = 46., dmg = 5., pts = 150}, {name = "WOMBAT", hp = 34., pace = 38., dmg = 9., pts = 200}, {name = "CROC", hp = 74., pace = 34., dmg = 12., pts = 400},
	{name = "THE DROP BEAR", hp = 260., pace = 44., dmg = 13., pts = 3000}, {name = "COL. CASSOWARY", hp = 320., pace = 70., dmg = 12., pts = 4000}, {name = "THE MAGNATE", hp = 420., pace = 40., dmg = 12., pts = 9000}]
## What comes at each of the four places where the street won't let you on: kinds of foe, and the boss at the last.
const WAVES := [[[0, 0, 0], [0, 1, 0, 0], [2, 0, 1, 0], [4]], [[1, 0, 2, 0], [3, 0, 0], [2, 2, 1, 1], [5]], [[3, 1, 0, 0], [2, 3, 2, 1], [3, 3, 1, 1], [6]]]
const STOPS := [150., 430., 710., 960.]
const TITLES := ["MAIN STREET, WALLABY FLATS", "THE CANNERY", "INSIDE THE REFRIGERATOR"]
const SAYS := ["", "SOMETHING IS IN THE TREES!  THERE ARE NO TREES!", "YOU ARE A DISGRACE TO THE UNIFORM!  WHERE IS YOUR UNIFORM?", "WELCOME TO DINE!", "I SAID DINE!  WHY DOES NOBODY SIT DOWN!", "THE LIGHT GOES OUT WHEN YOU SHUT THE DOOR.  IT ALWAYS DID.", "HOP!  HOP!  HOP!", "YOU HAVE NOT SEEN THE LAST OF MY LEFTOVERS!"]
const NOISES := ["roo_hit", "roo_big", "roo_hop", "roo_gift", "roo_down", "roo_pick", "roo_coin", "roo_boss", "roo_go", "roo_hurt", "roo_zap", "roo_clear"]

var mode := TITLE
var clock := 0.
var stage := 0
var wave := 0
var locked := false
var cam := 0.
var pals := {}             # peer -> what they play
var foes := []
var shots := []            # {k, x, y, z, vx, vy, vz, t, long, by, dmg, hit}
var bits := []             # what only shows: {k, x, y, z, t, long, a}
var pies := []             # {k, x, y, z, t}
var to_come := []
var words := 0
var words_for := 0.
var noise := []            # since the last picture
var best := 0
var _id := 1
var _next := 0.
var _stop := 0.
var _rng := RandomNumberGenerator.new()

func _init() -> void: _rng.seed = 1961
func say(n: int, long := 3.2) -> void: words = n; words_for = long
func sound(n: String) -> void: if noise.size() < 12: noise.append(NOISES.find(n))
func join(p: int) -> void:
	if pals.has(p) or pals.size() >= 4: return
	var free := range(6).filter(func(i): return not pals.values().any(func(q): return q.who == i))
	pals[p] = {peer = p, who = free[0], set = false, x = cam + 40. + pals.size() * 14., y = 140. + pals.size() * 13., z = 0., vz = 0., vx = 0., vy = 0., face = 1., hp = 100., top = 100., state = WALK, clock = 0., lives = 3, gifts = 2, score = 0, chain = 0, since = 9., hit = [], move = Vector2.ZERO, safe = 1.5, again = 0., id = 200 + pals.size(), seat = pals.size(), hop = 0., queue = 0, idle = 0.}
	sound("roo_coin"); if mode in [TITLE, OVER, END]: mode = PICK; clock = 0.; stage = 0
func leave(p: int) -> void:
	pals.erase(p); if pals.is_empty(): _reset()
func _reset() -> void: mode = TITLE; clock = 0.; foes.clear(); shots.clear(); bits.clear(); pies.clear(); to_come.clear(); stage = 0; wave = 0; cam = 0.; locked = false; words_for = 0.
## What somebody does: which way, and whether they've pressed one of the three buttons since.
func press(p: int, move: Vector2, hit: bool, jump: bool, gift: bool) -> void:
	if not pals.has(p): return
	var a: Dictionary = pals[p]; var was: Vector2 = a.move; a.move = move; if move != Vector2.ZERO or hit or jump or gift: a.idle = 0.
	match mode:
		PICK:
			if not a.set and absf(move.x) > .5 and absf(was.x) <= .5: _choose(a, int(signf(move.x)))
			if (hit or jump) and clock > .4: a.set = true; sound("roo_pick")
		OVER: if (hit or jump) and clock > 1.: a.again = 1.
		END: if (hit or jump) and clock > 3.: _reset(); pals.clear()
		PLAY:
			if jump: _jump(a)
			if gift: _gift(a)
			elif hit: _attack(a)
func _choose(a: Dictionary, d: int) -> void:
	for i in 6:
		a.who = posmod(a.who + d, 6)
		if not pals.values().any(func(q): return q != a and q.who == a.who): break
	sound("roo_pick")
func _able(a: Dictionary) -> bool: return a.state in [WALK, JUMP] and a.hp > 0.
func _go(a: Dictionary, s: int) -> void: a.state = s; a.clock = 0.; a.hit = []
func _jump(a: Dictionary) -> void: if a.state == WALK and a.z <= 0.: a.vz = 178.; _go(a, JUMP); sound("roo_hop")
func _attack(a: Dictionary) -> void:
	if a.state == JUMP: _go(a, AIRKICK); sound("roo_hop"); return
	if a.state in [JAB, HOOK]: a.queue = 1; return
	if a.state != WALK: return
	a.chain = a.chain + 1 if a.since < .5 else 0; _go(a, [JAB, JAB, HOOK, KICK][a.chain % 4]); a.queue = 0
func _gift(a: Dictionary) -> void:
	if not _able(a) or a.z > 40.: return
	if a.gifts > 0: a.gifts -= 1
	elif a.hp > 14.: a.hp -= 12.   # it costs something
	else: return
	_go(a, GIFT); a.safe = maxf(a.safe, 1.); sound("roo_gift")

# Every step ---------------------------------------------------------------------------------------

func step(dt: float) -> void:
	clock += dt; words_for = maxf(0., words_for - dt)
	for b in bits: b.t += dt
	bits = bits.filter(func(b): return b.t < b.long)
	match mode:
		PICK: if clock > 14. or not pals.is_empty() and pals.values().all(func(a): return a.set) and clock > .8: _begin(0)
		CLEAR:
			for a in pals.values(): a.clock += dt; if a.state != WIN and a.z <= 0.: _go(a, WIN)
			if clock > 3.6 and stage < 2: _begin(stage + 1)
			elif clock > 3.6: mode = END; clock = 0.; sound("roo_clear")
		OVER:
			for a in pals.values(): if a.again > 0.: a.hp = 100.; a.lives = 3; a.gifts = 2; a.again = 0.; a.safe = 2.; a.z = 60.; a.vz = 0.; _go(a, JUMP); mode = PLAY
			if clock > 10.: best = maxi(best, total()); _reset(); pals.clear()
		END: if clock > 24.: _reset(); pals.clear()
		PLAY:
			if _stop > 0.: _stop -= dt; return   # held for the blink of a good one
			_street(dt); for a in pals.values(): _pal(a, dt)
			for f in foes.duplicate(): _foe(f, dt)
			_shots(dt); _pies(dt)
			if not pals.is_empty() and pals.values().all(func(a): return a.hp <= 0. and a.lives <= 0 and a.state == DOWN and a.clock > 1.2): mode = OVER; clock = 0.; sound("roo_down")
func total() -> int: return pals.values().reduce(func(n, a): return n + int(a.score), 0)
func _begin(n: int) -> void:
	mode = PLAY; clock = 0.; stage = n; wave = 0; cam = 0.; locked = false; foes.clear(); shots.clear(); pies.clear(); to_come.clear(); say(6 if n == 0 else 5 if n == 2 else 0, 2.6); sound("roo_go")
	for a in pals.values(): a.x = 30. + a.seat * 16.; a.y = 142. + a.seat * 12.; a.z = 0.; a.state = WALK; a.face = 1.; a.safe = 2.; a.hp = maxf(a.hp, 60.) if a.lives > 0 else 0.; a.set = true
## The street lets you on until the next place where they wait for you, and then not until there's nobody left of them.
func _street(dt: float) -> void:
	var up := pals.values().filter(func(a): return a.hp > 0. or a.lives > 0); if up.is_empty(): return
	var mid := 0.; for a in up: mid += a.x / up.size()
	var most: float = STOPS[mini(wave, 3)] if wave < 4 else LONG - W; cam = clampf(move_toward(cam, clampf(mid - W * .42, cam, most), dt * 130.), 0., LONG - W)
	if not locked and wave < 4 and cam >= STOPS[wave] - 1.:
		locked = true; _next = clock + .2; to_come = WAVES[stage][wave].duplicate()
		if wave < 3: for i in pals.size() - 1: to_come.append(to_come[i % to_come.size()])
		if wave == 3: say(stage + 1, 3.4); sound("roo_boss")
	if locked:
		if not to_come.is_empty() and clock > _next and foes.size() < 5 + pals.size(): _next = clock + _rng.randf_range(.5, 1.3); _come(to_come.pop_front())
		elif to_come.is_empty() and foes.is_empty():
			locked = false; wave += 1; sound("roo_go")
			if wave >= 4: mode = CLEAR; clock = 0.; sound("roo_clear"); say(7 if stage == 2 else 0, 4.)
func _come(k: int, at := -1.) -> void:
	var side := 1. if k >= 4 or _rng.randf() < .7 else -1.; var hp: float = FOES[k].hp * (1. + (.45 if k >= 4 else .12) * (pals.size() - 1)) * (1. + .16 * stage if k < 4 else 1.); _id = _id % 190 + 1
	foes.append({k = k, id = _id, x = at if at >= 0. else cam + W * .5 + side * (W * .5 + 30.), y = _rng.randf_range(TOP + 6., LOW - 6.), z = 150. if k == 4 else 0., vx = 0., vy = 0., vz = 0., face = -side, hp = hp, top = hp, state = ABOVE if k == 4 else WALK, clock = 0., hit = [], wait = _rng.randf_range(.3, 1.2), off = _rng.randf_range(-12., 12.), flash = 0., said = false, turn = 0, hop = 0.})

# The kangaroos -------------------------------------------------------------------------------------

func _pal(a: Dictionary, dt: float) -> void:
	a.clock += dt; a.since += dt; a.safe -= dt; a.idle += dt; a.vx = move_toward(a.vx, 0., 260. * dt); a.x += a.vx * dt
	var pace: float = PACE[a.who]
	match a.state:
		WALK, JUMP:
			if a.hp <= 0.: _go(a, DOWN)
			elif a.move.length() > .2:
				var m: Vector2 = a.move.limit_length(1.); a.x += m.x * pace * dt * (1.15 if a.z > 0. else 1.); if a.z <= 0.: a.y += m.y * pace * .62 * dt
				if absf(m.x) > .25: a.face = signf(m.x)
				a.hop += dt
			else: a.hop = 0.
		JAB, HOOK, KICK:
			var long: float = {JAB: .2, HOOK: .32, KICK: .4}[a.state]; var from: float = {JAB: .05, HOOK: .09, KICK: .1}[a.state]; if a.state == KICK and a.clock < .2: a.x += a.face * 90. * dt
			if a.clock > from and a.clock < from + .14: _strike(a, {JAB: 31., HOOK: 28., KICK: 40.}[a.state], {JAB: 6., HOOK: 10., KICK: 15.}[a.state], {JAB: 0, HOOK: 1, KICK: 2}[a.state])
			if a.clock > long: a.since = 0.; var more: bool = a.queue == 1; a.queue = 0; a.state = WALK; if more: _attack(a)
		AIRKICK: a.x += a.face * 96. * dt; _strike(a, 34., 12., 2)
		GIFT: _giving(a, dt)
		HURT: if a.clock > .28: _go(a, WALK)
		FLY: if a.z <= 0. and a.clock > .1: _go(a, DOWN); a.vx *= .3; sound("roo_down")
		DOWN:
			if a.hp > 0. and a.clock > .7: _go(a, WALK); a.safe = 1.2
			elif a.hp <= 0. and a.clock > 1.4 and a.lives > 0:
				a.lives -= 1
				if a.lives > 0: a.hp = a.top; a.gifts = 2; a.safe = 2.5; a.z = 120.; a.vz = 0.; _go(a, JUMP)
	if a.z > 0. or a.vz > 0.:
		a.z += a.vz * dt; a.vz -= 520. * dt
		if a.z <= 0. and a.vz < 0.:
			a.z = 0.; a.vz = 0.
			if a.state in [JUMP, AIRKICK]: _go(a, WALK)
	a.x = clampf(a.x, cam + 10., cam + W - 10.); a.y = clampf(a.y, TOP, LOW)
func _strike(a: Dictionary, far: float, dmg: float, how: int, round_ := false) -> void:
	for f in foes: if not f.id in a.hit and f.state != ABOVE and absf(f.y - a.y) < 11. and absf(f.z - a.z) < 34. and (absf(f.x - a.x) < far + _wide(f) if round_ else (f.x - a.x) * a.face > -8. and (f.x - a.x) * a.face < far + _wide(f)): a.hit.append(f.id); _hurt(f, dmg * HARD[a.who], a, how)
func _wide(f: Dictionary) -> float: return 14. if f.k >= 4 else 7. if f.k == 3 else 3.
func _hurt(f: Dictionary, dmg: float, a: Dictionary, how: int) -> void:
	if f.hp <= 0.: return
	f.hp -= dmg; f.flash = .1; a.score += int(dmg) * 5; _stop = maxf(_stop, .035 if how < 2 else .06); bits.append({k = 0 if how < 2 else 1, x = (f.x + a.x) / 2. + a.face * 6., y = f.y + 1., z = f.z + 28., t = 0., long = .16, a = _rng.randi() % 4}); sound("roo_hit" if how < 2 else "roo_big"); var way: float = signf(f.x - a.x) if f.x != a.x else a.face
	if f.hp <= 0.:
		a.score += int(FOES[f.k].pts); f.vx = way * 120.; f.vz = 150.; f.z = maxf(f.z, 1.); _go(f, FLY)
		if _rng.randf() < .2 and f.k < 4: pies.append({k = 0 if _rng.randf() < .6 else 1, x = f.x, y = f.y, z = 30., t = 0.})
	elif f.k >= 4:
		f.vx = way * 24.; f.turn += 1
		if f.turn % 9 == 0 and f.state in [WALK, HURT]: _go(f, HURT)
	elif how == 2: f.vx = way * 130.; f.vz = 130.; f.z = maxf(f.z, 1.); _go(f, FLY)
	elif f.k != 3 or how == 1: f.vx = way * (60. if how else 30.); _go(f, HURT); f.face = -way
## Each one's own.
func _giving(a: Dictionary, dt: float) -> void:
	var t: float = a.clock; var long := .8
	match a.who:
		0:   # looks
			if t > .22 and t < .62 and fmod(t, .1) < dt: bits.append({k = 2, x = a.x + a.face * 14., y = a.y, z = a.z + 43., t = 0., long = .12, a = 0 if a.face > 0. else 1})
			if t > .22 and t < .62: for f in foes: if not f.id in a.hit and absf(f.y - a.y) < 13. and (f.x - a.x) * a.face > 0. and f.state != ABOVE: a.hit.append(f.id); _hurt(f, 26., a, 2)
			if t > .2 and t - dt <= .2: sound("roo_zap")
		1:   # stirs
			a.x += a.face * 120. * dt; a.y = clampf(a.y + a.move.y * 60. * dt, TOP, LOW); if fmod(t, .2) < dt: a.hit = []; bits.append({k = 3, x = a.x, y = a.y + 1., z = a.z + 22., t = 0., long = .2, a = 0})
			_strike(a, 34., 9., 2 if t > .6 else 1, true)
		2:   # rains
			if t > .2 and fmod(t, .16) < dt:
				var all_ := foes.filter(func(q): return q.hp > 0. and q.state != ABOVE and q.x > cam and q.x < cam + W)
				if not all_.is_empty(): var f: Dictionary = all_[_rng.randi() % all_.size()]; bits.append({k = 4, x = f.x, y = f.y + 1., z = 0., t = 0., long = .2, a = _rng.randi() % 3}); _hurt(f, 12., a, 1); sound("roo_zap")
			long = 1.2
		3:   # comes down
			if t < .3: a.z = 60. * sin(t / .3 * PI / 2.)
			elif t < .4: a.z = lerpf(60., 0., (t - .3) / .1)
			elif t - dt < .4:
				a.z = 0.; _stop = .1; sound("roo_big"); bits.append({k = 5, x = a.x, y = a.y, z = 0., t = 0., long = .35, a = 0})
				for f in foes: if absf(f.x - a.x) < 78. and absf(f.y - a.y) < 40. and f.state != ABOVE: _hurt(f, 24., a, 2)
			a.vz = 0.
		4:   # is elsewhere, three times
			if fmod(t, .3) < dt:
				var hit_: Array = a.hit; var f: Variant = _nearest(a, foes.filter(func(q): return not q.id in hit_ and q.state != ABOVE)); bits.append({k = 6, x = a.x, y = a.y, z = 20., t = 0., long = .3, a = 0})
				if f != null: a.x = clampf(f.x - f.face * 18., cam + 10., cam + W - 10.); a.y = f.y; a.face = signf(f.x - a.x); a.hit.append(f.id); _hurt(f, 20., a, 2); bits.append({k = 6, x = a.x, y = a.y, z = 20., t = 0., long = .3, a = 0}); sound("roo_zap")
			long = .95
		5:   # and Joey
			if t > .2 and fmod(t, .11) < dt and t < .8: shots.append({k = 0, x = a.x + a.face * 10., y = clampf(a.y + _rng.randf_range(-16., 16.), TOP, LOW), z = 40., vx = a.face * _rng.randf_range(90., 210.), vy = 0., vz = _rng.randf_range(60., 130.), t = 0., long = 1.4, by = a.peer, dmg = 13., hit = []})
			long = 1.
	if t > long: a.since = 9.; _go(a, WALK)
func _nearest(a: Dictionary, all_: Array) -> Variant:
	var got: Variant = null; var far := INF
	for f in all_: var d := Vector2(f.x - a.x, (f.y - a.y) * 1.6).length(); if d < far and f.hp > 0.: far = d; got = f
	return got
func _ouch(a: Dictionary, dmg: float, from: float, hard := false) -> bool:
	if a.safe > 0. or a.hp <= 0. or a.state in [FLY, DOWN, GIFT, WIN]: return false
	a.hp -= dmg * (.8 if a.who == 3 else 1.); a.safe = .35; a.chain = 0; bits.append({k = 0, x = a.x, y = a.y + 1., z = a.z + 30., t = 0., long = .16, a = 1}); sound("roo_hurt")
	if a.hp <= 0. or hard: a.hp = maxf(0., a.hp); a.vx = signf(a.x - from) * 120.; a.vz = 140.; a.z = maxf(a.z, 1.); _go(a, FLY)
	else: a.vx = signf(a.x - from) * 40.; _go(a, HURT)
	return true

# And everybody else ------------------------------------------------------------------------------------

func _foe(f: Dictionary, dt: float) -> void:
	f.clock += dt; f.flash -= dt; f.x += f.vx * dt; f.vx = move_toward(f.vx, 0., 240. * dt); var K: Dictionary = FOES[f.k]
	if f.state != ABOVE and f.state != DROP and (f.z > 0. or f.vz > 0.) and not (f.k == 6 and f.state in [WALK, WIND, THROW]):
		f.z += f.vz * dt; f.vz -= 520. * dt; if f.z <= 0. and f.vz < 0.: f.z = 0.; f.vz = 0.
	match f.state:
		HURT:
			if f.clock > .32: _go(f, WALK); f.wait = _rng.randf_range(.1, .5)
			return
		FLY:
			if f.z <= 0. and f.clock > .1: _go(f, DOWN); sound("roo_down")
			return
		DOWN:
			if f.hp > 0.:
				if f.clock > .6: _go(f, WALK); f.wait = .3
			elif f.clock > (.9 if f.k < 4 else 2.):
				foes.erase(f); bits.append({k = 6, x = f.x, y = f.y, z = 8., t = 0., long = .3, a = 0})
				if f.k >= 4: for q in foes: if q.hp > 0.: q.hp = 0.; _go(q, FLY); q.vz = 120.; q.z = 1.   # they were only there for him
			return
	var a: Variant = _nearest(f, pals.values()); if a == null: f.x += f.face * 20. * dt; return
	var d := Vector2(a.x - f.x, a.y - f.y); f.wait -= dt
	match f.k:
		4: _bear(f, a, d, dt)
		5: _colonel(f, a, d, dt)
		6: _magnate(f, a, d, dt)
		_: _common(f, a, d, dt, K)
	f.y = clampf(f.y, TOP, LOW)
func _walk(f: Dictionary, to: Vector2, pace: float, dt: float) -> void:
	to.x = clampf(to.x, cam + 44., cam + W - 44.); var v := to - Vector2(f.x, f.y); if v.length() > 2.: v = v.normalized() * pace; f.x += v.x * dt; f.y += v.y * dt * .7; f.hop += dt
	for o in foes: if o != f and o.state == WALK and absf(o.x - f.x) < 15. and absf(o.y - f.y) < 7.: f.y += signf(f.y - o.y + .01) * 22. * dt
func _common(f: Dictionary, a: Dictionary, d: Vector2, dt: float, K: Dictionary) -> void:
	var reach: float = [27., 120., 70., 36.][f.k]
	match f.state:
		WALK:
			f.face = signf(d.x) if absf(d.x) > 3. else f.face; var side: float = -signf(d.x); _walk(f, Vector2(a.x + side * reach * .8, a.y + (f.off if f.wait > 0. else 0.)), K.pace * (1. + .1 * stage), dt)
			if f.wait <= 0. and absf(d.x) < reach + 4. and absf(d.y) < (7. if f.k != 1 else 9.) and a.state != DOWN and f.x > cam + 4. and f.x < cam + W - 4.: _go(f, WIND)
		WIND: if f.clock > [.34, .42, .5, .5][f.k]: _go(f, [JAB, THROW, ROLL, JAB][f.k]); if f.k == 1: shots.append({k = 1, x = f.x + f.face * 10., y = f.y, z = 30., vx = f.face * 150., vy = 0., vz = 0., t = 0., long = 1.7, by = 0, dmg = K.dmg, hit = []}); sound("roo_hop")
		JAB:
			if f.clock > .04 and f.clock < .16 and absf(d.y) < 9. and d.x * f.face > -4. and d.x * f.face < reach + 5. and absf(a.z - f.z) < 26.: _ouch(a, K.dmg, f.x, f.k == 3)
			if f.clock > .4: _go(f, WALK); f.wait = _rng.randf_range(.7, 1.7)
		THROW: if f.clock > .5: _go(f, WALK); f.wait = _rng.randf_range(1.6, 2.6)
		ROLL:
			f.x += f.face * 170. * dt; if absf(d.x) < 14. and absf(d.y) < 9. and a.z < 16.: _ouch(a, K.dmg, f.x, true)
			if f.clock > 1.1: _go(f, WALK); f.wait = _rng.randf_range(1., 2.)
## Drops on whoever stands where its shadow is.
func _bear(f: Dictionary, a: Dictionary, d: Vector2, dt: float) -> void:
	match f.state:
		ABOVE:
			f.z = 170.
			if f.clock < 1.1: f.x = lerpf(f.x, a.x, 1. - exp(-dt * 7.)); f.y = lerpf(f.y, a.y, 1. - exp(-dt * 7.))
			elif f.clock > 1.5: _go(f, DROP); f.vz = -120.
		DROP:
			f.vz -= 900. * dt; f.z += f.vz * dt
			if f.z <= 0.:
				f.z = 0.; f.vz = 0.; _stop = .08; sound("roo_big"); bits.append({k = 5, x = f.x, y = f.y, z = 0., t = 0., long = .35, a = 0}); _go(f, WALK); f.wait = .7; f.turn = 0; f.off = 3.
				for q in pals.values(): if absf(q.x - f.x) < 34. and absf(q.y - f.y) < 16. and q.z < 20.: _ouch(q, 18., f.x, true)
		WALK:
			f.face = signf(d.x) if absf(d.x) > 3. else f.face
			if f.wait <= 0.: _walk(f, Vector2(a.x - signf(d.x) * 28., a.y), 62., dt); if absf(d.x) < 38. and absf(d.y) < 9.: _go(f, WIND)
		WIND: if f.clock > .36: _go(f, JAB if int(f.off) % 2 else HOOK)
		JAB, HOOK:
			f.x += f.face * 50. * dt * float(f.clock < .15); if f.clock > .04 and f.clock < .18 and absf(d.y) < 11. and d.x * f.face > -6. and d.x * f.face < 46.: _ouch(a, 13., f.x, f.off <= 1.)
			if f.clock > .42: f.off -= 1.; f.wait = .22; _go(f, WALK if f.off > 0. else RISE)
		RISE:
			if f.clock > 1.5: f.vz = 0.; f.z += 330. * dt
			if f.z > 165.: _go(f, ABOVE)
func _colonel(f: Dictionary, a: Dictionary, d: Vector2, dt: float) -> void:
	match f.state:
		WALK:
			f.face = signf(d.x) if absf(d.x) > 3. else f.face; _walk(f, Vector2(a.x - signf(d.x) * (110. if f.wait > .4 else 40.), a.y), 70., dt)
			if f.wait <= 0.:
				var n: float = _rng.randf()
				if n < .42: _go(f, WIND)
				elif n < .8 and absf(d.x) < 60. and absf(d.y) < 12.: _go(f, KICK)
				elif foes.size() < 3 + pals.size(): _go(f, THROW); say(2, 2.); _come(0 if f.hp > f.top * .5 else 1)
				else: f.wait = .3
		WIND: f.x -= f.face * 14. * dt; if f.clock > .55: _go(f, ROLL); sound("roo_boss")
		ROLL:
			f.x += f.face * 250. * dt; if absf(d.x) < 20. and absf(d.y) < 11. and a.z < 24.: _ouch(a, 15., f.x, true)
			if f.clock > .95 or f.x < cam + 14. or f.x > cam + W - 14.: _go(f, WALK); f.wait = _rng.randf_range(1.1, 1.8); f.x = clampf(f.x, cam + 14., cam + W - 14.)
		KICK:
			if f.clock > .3 and f.clock < .44 and absf(d.y) < 12. and d.x * f.face > -6. and d.x * f.face < 54.: _ouch(a, 14., f.x, true)
			if f.clock > .7: _go(f, WALK); f.wait = _rng.randf_range(.8, 1.4)
		THROW: if f.clock > .8: _go(f, WALK); f.wait = 1.4
## Hangs in the air, and draws whoever has metal on them to him, which is mostly Big Tin and Spoons.
func _magnate(f: Dictionary, a: Dictionary, d: Vector2, dt: float) -> void:
	var low: bool = f.state in [ROLL, HURT]; if not low: f.z = lerpf(f.z, 14. + 5. * sin(clock * 2.6), 1. - exp(-dt * 4.)); f.vz = 0.
	if not f.said and f.hp < f.top * .5: f.said = true; say(4, 3.); _come(0); _come(3); sound("roo_boss")
	match f.state:
		WALK:
			f.face = signf(d.x) if absf(d.x) > 3. else f.face; _walk(f, Vector2(a.x - signf(d.x) * (92. if f.wait > .3 else 40.), a.y), 52., dt)
			if f.wait <= 0.: var n: float = _rng.randf(); _go(f, GIFT if n < .4 else WIND if n < .8 or absf(d.x) > 60. else JAB)
		GIFT:
			if fmod(f.clock, .3) < dt: bits.append({k = 7, x = f.x + f.face * 14., y = f.y, z = f.z + 52., t = 0., long = .5, a = 0}); sound("roo_zap")
			for q in pals.values(): if q.hp > 0. and q.state != DOWN and absf(q.x - f.x) > 22.: var much := 175. if q.who in [1, 3] else 88.; q.x += signf(f.x - q.x) * much * dt; q.y = move_toward(q.y, f.y, 40. * dt)
			if f.clock > 1.3: _go(f, HOOK)
		HOOK, JAB:
			if f.clock > .08 and f.clock < .24: for q in pals.values(): if absf(q.x - f.x) < 48. and absf(q.y - f.y) < 14.: _ouch(q, 16., f.x, true)
			if f.clock > .6: _go(f, WALK); f.wait = _rng.randf_range(.9, 1.6)
		WIND:
			if f.clock > .4: _go(f, THROW); for i in 3: shots.append({k = 2, x = f.x + f.face * 16., y = clampf(f.y + (i - 1) * 17., TOP, LOW), z = 46., vx = f.face * (120. + i * 22.), vy = 0., vz = 40., t = 0., long = 3., by = 0, dmg = 10., hit = []})
		THROW: if f.clock > .6: _go(f, WALK); f.wait = _rng.randf_range(.8, 1.4)
		_: _go(f, WALK)
func _shots(dt: float) -> void:
	for s in shots.duplicate():
		s.t += dt
		match s.k:
			1:
				if not s.has("way"): s.way = signf(s.vx)
				s.vx -= s.way * 190. * dt   # a boomerang comes back
			0, 2: s.vz -= 260. * dt
		s.x += s.vx * dt; s.z += s.vz * dt; var ends: bool = s.t > s.long
		if s.by: for f in foes: if not f.id in s.hit and f.hp > 0. and f.state != ABOVE and absf(f.x - s.x) < 14. and absf(f.y - s.y) < 14. and absf(f.z + 24. - s.z) < 30. and pals.has(s.by): s.hit.append(f.id); _hurt(f, s.dmg, pals[s.by], 1); ends = true
		if not s.by: for a in pals.values(): if absf(a.x - s.x) < 9. and absf(a.y - s.y) < 8. and s.z - a.z > -4. and s.z - a.z < 44. and _ouch(a, s.dmg, s.x - s.vx): ends = ends or s.k == 2
		if s.k != 1 and s.z <= 0.: ends = true
		if ends: shots.erase(s); if s.k != 1: bits.append({k = 8 if s.k == 0 else 9, x = s.x, y = s.y, z = maxf(0., s.z), t = 0., long = .3, a = _rng.randi() % 4})
func _pies(dt: float) -> void:
	for p in pies.duplicate():
		p.t += dt; p.z = maxf(0., p.z - 70. * dt)
		for a in pals.values(): if a.hp > 0. and absf(a.x - p.x) < 13. and absf(a.y - p.y) < 9. and a.z < 20.: pies.erase(p); sound("roo_coin"); a.score += 50; a.hp = minf(a.top, a.hp + (35. if p.k == 0 else 0.)); a.gifts = mini(5, a.gifts + p.k); break
		if p.t > 12.: pies.erase(p)

# The picture ------------------------------------------------------------------------------------------------

## Which of its twenty drawings a figure is in.
static func frame(a: Dictionary, t: float) -> int:
	var c: float = a.clock
	match int(a.state):
		WALK: return [2, 3, 4, 5][int(a.hop * 9.) % 4] if a.hop > 0. else int(t * 2.4 + a.id) % 2
		JAB: return 6 if c < .05 else 7
		HOOK: return 8 if c < .09 else 9
		KICK: return 10 if c < .1 else 11
		JUMP: return 12
		AIRKICK: return 13
		GIFT: return 14 if c < .2 else 15
		HURT: return 16
		FLY: return 17
		DOWN: return 18
		WIN: return 19 if fmod(c, .7) < .45 else 0
		WIND: return 6 if a.get("k", 0) != 2 else 1
		ROLL: return 12 + int(c * 16.) % 4 if a.get("k", 0) == 2 else [2, 3, 4, 5][int(c * 14.) % 4]
		ABOVE, DROP: return 12
		THROW: return 7 if c < .3 else 1
		RISE: return 14 if c < 1.5 else 12
	return 0
## Everything there is to see, as few bytes as it goes into.
func write(b: StreamPeerBuffer) -> void:
	b.put_u8(mode); b.put_u8(stage | wave << 2 | int(locked) << 5 | int(not to_come.is_empty()) << 6); b.put_u16(int(cam * 8.)); b.put_u16(int(minf(clock, 600.) * 100.)); b.put_u8(words if words_for > 0. else 0); b.put_u32(best)
	b.put_u8(pals.size()); for a in pals.values(): b.put_u32(a.peer); b.put_u8(a.who | a.seat << 3 | int(a.set) << 5); b.put_u8(int(clampf(a.hp, 0., 100.) * 2.)); b.put_u8(a.lives | a.gifts << 4); b.put_u32(a.score)
	var boss := {}; for f in foes: if f.k >= 4: boss = f
	b.put_u8(int(boss.k) if boss else 0); b.put_u8(int(clampf(boss.hp / boss.top, 0., 1.) * 255.) if boss else 0)
	var all_ := []; for a in pals.values(): if not (a.hp <= 0. and a.lives <= 0 and a.clock > 1.5): all_.append([a, 0, a.who, a.safe > 0. and fmod(clock, .16) < .06 and a.state != GIFT])
	for f in foes: all_.append([f, 1 if f.k < 4 else 2, f.k if f.k < 4 else f.k - 4, f.flash > 0.])
	b.put_u8(all_.size()); for q in all_: var a: Dictionary = q[0]; b.put_u8(a.id); b.put_u8(q[1] | int(q[2]) << 2 | int(a.face < 0.) << 5 | int(q[3]) << 6 | int(a.state == ABOVE) << 7); b.put_u8(frame(a, clock)); b.put_16(int((a.x) * 8.)); b.put_u8(int(a.y)); b.put_u8(int(clampf(a.z, 0., 255.)))
	var fx := []; for s in shots: fx.append([20 + s.k, s.x, s.y, s.z, int(s.t * 20.) % 16])
	for p in pies: if p.t < 9. or fmod(p.t, .3) < .15: fx.append([30 + p.k, p.x, p.y, p.z, 0])
	for q in bits: fx.append([q.k, q.x, q.y, q.z, int(q.t / q.long * 7.99) | q.a << 3])
	fx = fx.slice(-40); b.put_u8(fx.size()); for q in fx: b.put_u8(q[0]); b.put_16(int(q[1] * 8.)); b.put_u8(int(q[2])); b.put_u8(int(clampf(q[3], 0., 255.))); b.put_u8(q[4])
	b.put_u8(noise.size()); for n in noise: b.put_u8(n)
static func read(b: StreamPeerBuffer) -> Dictionary:
	var v := {mode = b.get_u8()}; var s := b.get_u8(); v.stage = s & 3; v.wave = s >> 2 & 7; v.locked = s >> 5 & 1; v.more = s >> 6 & 1; v.cam = b.get_u16() / 8.; v.clock = b.get_u16() / 100.; v.words = b.get_u8(); v.best = b.get_u32(); v.pals = []; v.all = []; v.fx = []; v.noise = []
	for i in b.get_u8(): var a := {peer = b.get_u32()}; var w := b.get_u8(); a.who = w & 7; a.seat = w >> 3 & 3; a.set = w >> 5 & 1; a.hp = b.get_u8() / 200.; var l := b.get_u8(); a.lives = l & 15; a.gifts = l >> 4; a.score = b.get_u32(); v.pals.append(a)
	v.boss = b.get_u8(); v.boss_hp = b.get_u8() / 255.
	for i in b.get_u8(): var q := {id = b.get_u8()}; var w := b.get_u8(); q.sheet = w & 3; q.row = w >> 2 & 7; q.back = w >> 5 & 1; q.flash = w >> 6 & 1; q.above = w >> 7 & 1; q.f = b.get_u8(); q.x = b.get_16() / 8.; q.y = float(b.get_u8()); q.z = float(b.get_u8()); v.all.append(q)
	for i in b.get_u8(): v.fx.append({k = b.get_u8(), x = b.get_16() / 8., y = float(b.get_u8()), z = float(b.get_u8()), a = b.get_u8()})
	for i in b.get_u8(): v.noise.append(b.get_u8())
	return v

# By itself -------------------------------------------------------------------------------------------------------

## Somebody who plays it passably, for when the machine shows itself off: up to the nearest, hits, hops now and then, and gives what they have when there are many.
func by_itself(a: Dictionary, t: float) -> void:
	var f: Variant = _nearest(a, foes.filter(func(q): return q.state != ABOVE)); if f == null: press(a.peer, Vector2(1, clampf((156. - a.y) * .1, -1., 1.)), false, false, false); return
	var d := Vector2(f.x - a.x, f.y - a.y); var m := Vector2(signf(d.x) if absf(d.x) > 22. else 0., clampf(d.y * .4, -1., 1.)); if absf(d.x) < 6.: m.x = -signf(d.x + .01)
	if absf(d.x) <= 26. and signf(d.x) != a.face: m.x = signf(d.x)
	press(a.peer, m, absf(d.x) < 32. and absf(d.y) < 9. and fmod(t, .12) < .02, fmod(t + a.seat, 5.) < .02, foes.size() > 3 and a.gifts > 0 and fmod(t, 1.) < .02)
