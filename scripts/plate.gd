class_name Plate
extends Stall
## THE COLLECTION PLATE: a coin pusher. The pew goes out and in, what lies on it falls off, and what lies before it is pushed to the edge. Over the edge is what counts. The usher
## with the plate goes wherever you go, and what he catches counts three times and comes back to your hand; so there's the best place to let one go, and the best place to be when others fall, and they aren't
## always the same. Over the sides goes to the building fund. Five tin people stand about among the coins, and each of them does something when they go.
## Nothing here is rigged and nothing is rolled: a coin that goes over does so because another took its place. The deck stays as the last player left it.

const COINS := 24
const FOLK := ["THE WIDOW", "THE TREASURER", "THE ORGANIST", "THE SEXTON", "THE DEACON"]
const DOES := ["HER TWO COINS COUNT FOR FIFTY", "HE DROPS EVERYTHING", "IT SHAKES THE WHOLE CHURCH", "HE SHUTS THE SIDES", "HE WASN'T READY"]
class Sim:
	const R := .055; const BIG := .085; const W := .64; const EDGE := 1.2; const GATE := .8; const CELL := .115; const NX := 14; const NY := 12; const LONG := 60.; const HOLD := .2; const CATCH := -.13
	const SIDEWAYS := .4   # coins lie heavy: a push goes on forwards more than it spreads, so that where you drop one is about where another goes over
	enum {SHELF, DECK, DROP, OVER, LOST, NONE}
	var rng := RandomNumberGenerator.new()
	var x := PackedFloat32Array(); var y := PackedFloat32Array(); var z := PackedFloat32Array(); var vz := PackedFloat32Array(); var st := PackedByteArray(); var k := PackedByteArray()   # k: 0 is a coin, and 1 to 5 are people
	var t := 0.; var clock := 0.; var hand := 0; var score := 0; var front := .4; var chute := 0.; var wait := 0.; var shaking := 0.; var shut := 0.; var chain := 0; var since := 9.; var noise := []; var rain := []; var back := []; var fallen := 0; var gone := 0; var dropped := 0; var plated := 0; var last := 0.
	func _init(seed_ := 0) -> void:
		if seed_: rng.seed = seed_
		else: rng.randomize()
		for i in 5: _add(i + 1, lerpf(-.42, .42, i / 4.), [.86, .74, .92, .7, .64][i], DECK)
		for i in 70: _add(0, rng.randf_range(-W + R, W - R), rng.randf_range(.5, EDGE - .05), DECK)
		for i in 40: _add(0, rng.randf_range(-W + R, W - R), rng.randf_range(R, .4), SHELF)
		for i in 400: step(1. / 60.)
		noise.clear(); score = 0; fallen = 0; gone = 0; plated = 0
	func _add(kind: int, x_: float, y_: float, how: int, high := 0.) -> void:
		for i in st.size(): if st[i] == NONE: x[i] = x_; y[i] = y_; z[i] = high; vz[i] = 0.; st[i] = how; k[i] = kind; return
		x.append(x_); y.append(y_); z.append(high); vz.append(0.); st.append(how); k.append(kind)
	func again() -> void: clock = LONG; hand = COINS; score = 0; chain = 0; since = 9.; fallen = 0; gone = 0; plated = 0; dropped = 0; last = 0.
	var plate := 0.
	func pew(at_: float) -> float: return .4 + .17 * sin(at_ * TAU / 3.)
	func drop() -> bool:
		if hand <= 0 or wait > 0. or clock <= 0.: return false
		hand -= 1; dropped += 1; wait = .5; _add(0, clampf(chute + rng.randf_range(-.008, .008), -W + R, W - R), .36, DROP, .44); noise.append(["drop", chute]); return true
	func settled() -> bool: return (hand <= 0 or clock <= 0.) and last > 3.4 and rain.is_empty()
	func step(dt: float) -> void:
		t += dt; since += dt; wait -= dt; shaking = maxf(0., shaking - dt); shut = maxf(0., shut - dt); if clock > 0. and hand > 0: clock -= dt; last = 0.
		else: last += dt
		plate = move_toward(plate, chute, dt * 1.6); var was := front; front = pew(t); var df := front - was
		if not rain.is_empty() and fmod(t, .09) < dt: _add(0, rain.pop_back(), rng.randf_range(.5, .95), DROP, .8)
		for q in back: q[1] -= dt
		if not back.is_empty() and back[0][1] <= 0.: _add(back[0][0], rng.randf_range(-.3, .3), .14, DROP, .5); back.pop_front()
		var n := st.size(); var low := {}; var high := {}
		for i in n:
			match st[i]:
				DROP:
					vz[i] -= 9.8 * dt; z[i] += vz[i] * dt
					if z[i] <= 0.: z[i] = 0.; vz[i] = 0.; st[i] = SHELF if y[i] < front else DECK; noise.append(["land", x[i]])
				OVER, LOST:
					vz[i] -= 9.8 * dt; var above := z[i] > CATCH; z[i] += vz[i] * dt
					if above and z[i] <= CATCH and st[i] == OVER: _count(i)
					if z[i] < -.7: st[i] = NONE
				SHELF:
					y[i] += df; if y[i] > front + .01: st[i] = DECK; z[i] = .1
				DECK:
					if z[i] > 0.: z[i] = maxf(0., z[i] - 1.6 * dt)
					if shaking > 0.: y[i] += dt * .05; x[i] += rng.randf_range(-.0022, .0022)
			if st[i] == SHELF: _keep(high, i)
			elif st[i] == DECK: _keep(low, i)
		for turn in 3:
			_apart(high); _apart(low)
			for i in n:
				if st[i] > DECK: continue
				var r := BIG if k[i] else R
				if st[i] == SHELF: y[i] = maxf(y[i], r); x[i] = clampf(x[i], -W + r, W - r)
				else: y[i] = maxf(y[i], front + r); if y[i] < GATE or shut > 0.: x[i] = clampf(x[i], -W + r, W - r)
		for i in n:
			if st[i] != DECK: continue
			if y[i] > EDGE: _over(i)
			elif absf(x[i]) > W and y[i] >= GATE: st[i] = LOST; gone += 1; noise.append(["lost", x[i]]); if k[i]: back.append([k[i], 4.])
	func _keep(to: Dictionary, i: int) -> void:
		var c := int((x[i] + W + .1) / CELL) * 32 + int(y[i] / CELL)
		if to.has(c): to[c].append(i)
		else: to[c] = [i]
	func _apart(in_: Dictionary) -> void:
		for c in in_:
			var a: Array = in_[c]
			for q in [0, 1, 32, 33, 31, 2, 64]:
				if q and not in_.has(c + q): continue
				var b: Array = in_[c + q]
				for m in a.size():
					var i: int = a[m]
					for o in range(m + 1 if q == 0 else 0, b.size()):
						var j: int = b[o]; var dx := x[j] - x[i]; var dy := y[j] - y[i]; var far := (BIG if k[i] else R) + (BIG if k[j] else R); var l := dx * dx + dy * dy
						if l >= far * far: continue
						l = sqrt(l); if l < .0001: dx = .001; dy = .001; l = .0014
						var p := (far - l) * .5 / l; var h := .5 if k[i] == 0 and k[j] == 0 or k[i] and k[j] else .28 if k[i] else .72; dx *= SIDEWAYS; x[i] -= dx * p * 2. * h; y[i] -= dy * p * 2. * h; x[j] += dx * p * 2. * (1. - h); y[j] += dy * p * 2. * (1. - h)
	func _over(i: int) -> void:
		st[i] = OVER; vz[i] = .95; fallen += 1; noise.append(["tips", x[i]])   # up a little first, so that there's time to get under it
	func _count(i: int) -> void:
		var got: bool = absf(x[i] - plate) < HOLD; var two := 3 if got else 1; plated += int(got); if got: st[i] = NONE
		chain = chain + 1 if since < 1.1 else 1; since = 0.; var n := (5 + mini(chain - 1, 10)) * two
		if k[i]:
			n = [50, 20, 20, 20, 120][k[i] - 1] * two; back.append([k[i], 4.])
			match k[i]:
				2: for q in 9: rain.append(rng.randf_range(-.45, .45))
				3: shaking = 4.
				4: shut = 12.
		if got and k[i] == 0 and hand > 0 and clock > 0.: hand = mini(hand + 1, 30)
		score += n; noise.append(["folk" if k[i] else "over", x[i], n, k[i], two, chain])
	## Somebody else's hands: 0 for whoever has never seen one, and 1 for whoever has read this file.
	var _think := 0.; var _want := 0.; var _go := false
	func by_itself(skill: float, dt: float) -> void:
		_think -= dt; var falls := -9.
		for i in st.size(): if st[i] == OVER and z[i] > CATCH and rng.randf() < skill * .5: falls = x[i]   # it sees one tip, sooner or later, and runs
		if falls > -9.: _want = falls; _think = maxf(_think, .25); _go = false
		elif _think <= 0.:
			_think = lerpf(1.1, .55, skill) * rng.randf_range(.7, 1.3); _go = true
			if rng.randf() > skill: _want = rng.randf_range(-.6, .6)
			else:
				var best := -1.
				for c in 9:
					var at_ := (c - 4) * .13; var s := 0.
					for i in st.size(): if st[i] == DECK and absf(x[i] - at_) < .15 and y[i] > .9: s += (y[i] - .9) * ([1., 12., 7., 5., 3., 26.][k[i]])
					s *= .7 if absf(at_) > .5 and shut <= 0. else 1.
					if s > best: best = s; _want = at_
		chute = move_toward(chute, _want, dt * 1.15); if _go and absf(chute - _want) < .03 and drop(): _go = false

var sim := Sim.new()
var _coins: MultiMesh
var _light := 0.
func _init(d_: Deacon, c_: Dictionary, up_: Upper) -> void:
	super(d_, c_); up = up_; id = "plate"; place(Upper.D.frames.plate); for n in ["Pew", "Chute", "Usher"] + range(5).map(func(i): return "Folk_%d" % i): part(n)
	var m := CylinderMesh.new(); m.top_radius = Sim.R * .96; m.bottom_radius = m.top_radius; m.height = .02; m.radial_segments = 12; m.rings = 1; _coins = many(m, 220, "gold", root)
func goal() -> String: return "He goes where you go. What he catches counts three times, and comes back"
func keys() -> String: return "{move} Where   {hit} Let one go   {use} Leave"
func medals() -> Array: return [750, 1400, 1600]
func fresh() -> void:
	sim.again(); if not demo: sim.chute = 0.   # and not wherever the machine left it when it was showing off
func total() -> int: return sim.score
func left() -> String: return "%d coin%s" % [sim.hand, "" if sim.hand == 1 else "s"] if sim.hand else "Amen"
func finished() -> bool: return sim.settled()
func last_words() -> String: return "%d over, %d in the plate, %d to the building fund" % [sim.fallen, sim.plated, sim.gone]
func play(dt: float) -> void:
	sim.chute = steer(Vector2(sim.chute, 0), Vector2(.585, 1), 1.15, dt).x; if held() and t > .5: hit()
	sim.step(dt)
func hit() -> void: if not over and sim.drop(): Hands.buzz(.15, .1, .05)
func by_itself(dt: float) -> void: sim.by_itself(.75, dt); sim.step(dt)
func show_(_dt: float) -> void:
	var n := 0
	for i in sim.st.size():
		if sim.st[i] == Sim.NONE: continue
		var z := 1. + sim.z[i] + (.1 if sim.st[i] == Sim.SHELF or sim.st[i] == Sim.DROP and sim.y[i] < sim.front else 0.); var p := v(sim.x[i], 2.25 - sim.y[i] - (.05 if sim.st[i] == Sim.OVER else 0.), z); var fall := sim.st[i] in [Sim.OVER, Sim.LOST, Sim.DROP]
		if sim.k[i]: put(_parts["Folk_%d" % (sim.k[i] - 1)], p, Basis(Vector3.RIGHT, sim.z[i] * -4. if fall and sim.z[i] < 0. else 0.))
		elif n < 220: _coins.set_instance_transform(n, Transform3D(Basis(Vector3(1, 0, .3).normalized(), sim.z[i] * 9. + i if fall else .05 * sin(i * 7.)), p + Vector3(0, .01 + .0007 * (i % 5), 0))); n += 1
	_coins.visible_instance_count = n; for q in 5: _parts["Folk_%d" % q].visible = range(sim.st.size()).any(func(i): return sim.k[i] == q + 1 and sim.st[i] != Sim.NONE)
	put(_parts.Pew, v(0, 2.25 - sim.front, 1.)); put(_parts.Chute, v(sim.chute, 1.89, 1.62), Basis(Vector3.BACK, .1 * sin(sim.t * 9.) * float(sim.wait > 0.))); put(_parts.Usher, v(sim.plate, .84, .86 - .03 * absf(sin(sim.t * 14.)) * float(absf(sim.plate - sim.chute) > .02 or sim.since < .4)))
	for e in sim.noise:
		match e[0]:
			"drop": hear("clink", .35, .8)
			"land": hear("clink", .3, 1.1, at(e[1], 1.8, 1.))
			"lost": hear("clink", .3, .55, at(e[1], 1.2, .8))
			"tips": hear("clink", .25, .9, at(e[1], 1., 1.))
			"over":
				hear("clink", .7, 1.2 + .06 * mini(e[5], 12), at(e[1], 1., .9)); if e[4] == 3: hear("ski_ding", .4, 1. + .05 * mini(e[5], 12))
				if e[5] >= 4: say("%d in a row" % e[5], "+%d" % e[2], 1)
			"folk": hear("glory" if e[3] == 5 else "ski_ring", .8); shake(.25); fizz(at(e[1], 1., 1.), "gold:2", 12, 4., .08); say(FOLK[e[3] - 1], "+%d  %s" % [e[2], DOES[e[3] - 1]]); if e[3] == 3: hear("organ", .8)
	sim.noise.clear(); if sim.shaking > 0. and not demo: shake(.05)
func eye() -> Transform3D: return _look(at(sim.chute * .25, .05, 2.15), at(sim.chute * .15, 1.65, 1.04))
func wide() -> float: return 56.
func more(on: CanvasItem, hud: Hud, S: Vector2) -> void:
	if not over: cross(on, at(sim.chute, 2.25 - .36, 1.1 if sim.front > .36 else 1.), hud.c("gold" if sim.wait <= 0. else "plum2", 2), 3.)
	if sim.shut > 0.: Px.write(on, Vector2(S.x / 2., S.y - 36), "The sides are shut  %d" % ceili(sim.shut), hud.c("teal", 2), 1, 1, Look.ink())
	elif sim.clock < 15. and sim.hand > 0: Px.write(on, Vector2(S.x / 2., S.y - 36), "%d seconds" % ceili(sim.clock), hud.c("bad", 2), 1, 1, Look.ink())
