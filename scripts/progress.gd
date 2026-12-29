class_name Progress
extends Node3D
## PILGRIM'S PROGRESS, the third slope of the ski ball at Deacon Possum's, which goes the long way. A ball let go here runs up a lane to a gate. The broad way takes it round a loop and into a funnel; out of that a
## hen has it, and gives it back; it sets off a row of psalters, the last of them lets go of a boot, and the boot sends it up to a wheel. The wheel lifts it on to the 11:40, in small, which tips it on to
## the chimes. An anvil throws it into a cannon, and whoever plays may aim that. The strait way is hard to hit, and goes round two loops and up a pipe, for twice as much.
## Where everything is comes from progress.json, which tools/make_progress.py writes: x goes in from whoever plays, y to their right, z up. Whoever plays decides, and tells the others three things about each
## ball: how it was let go, which way it took, and where the cannon was pointed. The rest is the same sum on every copy.

static var D: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://progress.json"))
const LOW := 2.3                 # how fast a ball goes with next to no push, and with all there is
const HIGH := 6.7
const NEED := .46                # what it takes to get round the loop
const ZEAL := .9                 # and from how much it's too much
const FUSE := 7.
const PRIZE := 300
static var _ex := Vector3.ZERO
static var _ey := Vector3.ZERO
var deacon: Deacon
var game: Node
var model: Node3D
var on := ""                     # where the ball is: "" for nowhere, a rail, or what has it just now
var s := 0.
var v := 0.
var t := 0.                      # how long it's been there
var pos := Vector3.ZERO
var strait := false
var whose := ""                  # me, them or nobody
var tell := Callable()           # what there is to say to whoever plays: (name of the place, points)
var ended := Callable()
var aimed := Vector2.ZERO        # where the cannon points: y and z on the city's wall
var _rails := {}
var _parts := {}
var _things: Dictionary
var _ball: MeshInstance3D
var _vel := Vector3.ZERO
var _off := 0.                   # how far to the side of a rail it came on to it
var _push := 0.
var _note := 0
var _wheel := 0.
var _wheel_v := .15
var _hooked := 0.
var _wagon := 0.                 # so far along its line
var _psalms := -1.               # since the first was hit
var _psalm_a := []
var _psalm_v := []
var _boot := -9.                 # since it was let go
var _boot_a := -1.25
var _hen := 9.
var _anvil := -9.
var _beam := -.2
var _beam_v := 0.
var _gong := 9.
var _rung := []                  # since each chime was struck
var _kicked := false
var _shot := [Vector3.ZERO, Vector3.ZERO]
var _vane := 0.
var _alone := 6.
var _clicks := 0
var _rng := RandomNumberGenerator.new()

static func at3(q: Vector3) -> Vector3: return Deacon.at3(D.front - q.x, D.w - q.y, D.floor + q.z)
static func v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
static func ex() -> Vector3:
	if _ex == Vector3.ZERO: _ex = Arena.under_world(Vector2(-1, 0), 0.).normalized(); _ey = Arena.under_world(Vector2(0, -1), 0.).normalized()
	return _ex
static func ey() -> Vector3: ex(); return _ey
## A direction in the machine, out here.
static func dir(q: Vector3) -> Vector3: return ex() * q.x + ey() * q.y + Vector3.UP * q.z

func setup(d: Deacon) -> void:
	deacon = d; game = d.game; _things = D.things; model = load("res://models/progress.glb").instantiate(); Look.dress(model, false); add_child(model); _rng.randomize()
	for n in ["Wheel", "Hen", "HenHead", "Boot", "Wagon", "Engine", "Beam", "Anvil", "Barrel", "Gong", "Vane"] + range(14).map(func(i): return "Psalm_%d" % i) + range(15).map(func(i): return "Chime_%d" % i) + range(9).map(func(i): return "Pane_%d" % i):
		var q: Node3D = model.find_child(n, true, false); q.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; q.set_meta("home", q.position); _parts[n] = q
	for n in D.rails:
		var p := PackedVector3Array(); var l := PackedFloat32Array(); for q in D.rails[n].p: l.append(l[-1] + p[-1].distance_to(v3(q)) if l.size() else 0.); p.append(v3(q))
		_rails[n] = {p = p, l = l, long = l[-1]}
	for i in 14: _psalm_a.append(0.); _psalm_v.append(0.)
	for i in 15: _rung.append(9.)
	_ball = MeshInstance3D.new(); var m := SphereMesh.new(); m.radius = D.ball * 1.25; m.height = D.ball * 2.5; m.radial_segments = 14; m.rings = 7; _ball.mesh = m; _ball.material_override = Look.world("bad"); _ball.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_ball); _ball.visible = false; aimed = Vector2(D.things.city[1], D.things.city[2])

# On the rails ---------------------------------------------------------------------------------------------------

func _i(r: Dictionary, x: float) -> int: return clampi(r.l.bsearch(x) - 1, 0, r.l.size() - 2)
func along(n: String, x: float) -> Vector3: var r: Dictionary = _rails[n]; var i := _i(r, x); return r.p[i].lerp(r.p[i + 1], clampf((x - r.l[i]) / maxf(.0001, r.l[i + 1] - r.l[i]), 0., 1.))
func slope(n: String, x: float) -> float: var r: Dictionary = _rails[n]; var i := _i(r, x); return (r.p[i + 1].z - r.p[i].z) / maxf(.0001, r.l[i + 1] - r.l[i])
func heading(n: String, x: float) -> Vector3: var r: Dictionary = _rails[n]; var i := _i(r, x); return (r.p[i + 1] - r.p[i]).normalized()
static func lane_z(x: float) -> float: return lerpf(.72, .84, clampf(x / 2.3, 0., 1.)) + .06 + D.ball
func _go(to: String, fast := -1.) -> void: on = to; s = 0.; t = 0.; _off = 0.; if fast >= 0.: v = fast
func _say(n: String) -> void:
	var r: Dictionary = D.rails.get(n, {}); if r.has("sign") and tell.is_valid() and whose == "me": tell.call(r.sign, int(r.pts) * (2 if strait else 1))
func _hear(what: String, loud := .8, pitch := 1., tuned := false) -> void: Sfx.play(what, at3(pos), loud * (1. if whose != "nobody" else .55), pitch, tuned)

# What whoever plays does, and what the others are told of it ------------------------------------------------------------

func busy() -> bool: return on != "" and on != "ready"
## In the hand of whoever stands there.
func ready_(aim: float) -> void: on = "ready"; pos = Vector3(.1, aim, lane_z(.1)); whose = "me"; strait = false
func launch(power: float, aim: float, by: String) -> void:
	_push = power; whose = by; strait = false; on = "lane"; t = 0.; s = .1; v = lerpf(LOW, HIGH, power); pos = Vector3(.1, aim, lane_z(.1)); _vel = Vector3.ZERO; _kicked = false; _hear("ski_drop", .5, 1.2)
	if by == "me": game.did("pilgrim", 1, int(power * 1000.) | int((aim + .5) * 1000.) << 10)
func _gate() -> void:
	strait = pos.y > -.37 and pos.y < -.195; if not strait and absf(pos.y + .16) < .05: v *= .85; _hear("claw_grab", .5, 1.6)
	if whose == "me": game.did("pilgrim", 2, int(strait) | int(clampf(v, 0., 9.) * 100.) << 1 | int((pos.y + .5) * 1000.) << 12)
	_take()
func _take() -> void: var y := pos.y; var n := "strait" if strait else "broad"; on = n; s = 0.; t = 0.; _off = y - _rails[n].p[0].y
func aim_at(q: Vector2) -> void: aimed = q
func fire() -> void:
	if on != "loaded" or t < .35: return
	if whose == "me": game.did("pilgrim", 3, int((aimed.x + 2.) * 1000.) | int(aimed.y * 1000.) << 13)
	_fire()
func _fire() -> void: _shot = [muzzle(), Vector3(D.things.city[0], aimed.x, aimed.y)]; on = "shot"; t = 0.; _hear("boom", 1.); var at := at3(muzzle()); Fx.burst(game, at, "dust", 10, 4., .22); Fx.sparks(game, at, ex(), "gold:2", 14, 12., .2, 30.); if whose == "me": game.shake(.35); Hands.buzz(.8, 1., .2)
## Elsewhere: what they were told.
func heard(what: int, n: int) -> void:
	if whose == "me" and busy(): return
	match what:
		1: launch((n & 1023) / 1000., (n >> 10) / 1000. - .5, "them")
		2:
			if on != "lane" and not busy(): return
			strait = n & 1; v = (n >> 1 & 2047) / 100.; pos = Vector3(2.3, (n >> 12) / 1000. - .5, lane_z(2.3)); whose = "them"; _take()
		3: aimed = Vector2((n & 8191) / 1000. - 2., (n >> 13) / 1000.); if on == "loaded" or on == "fling": _fire()
		4: if whose == "them": stop()
func stop() -> void: on = ""; whose = ""; _ball.visible = false; _psalms = minf(_psalms, 8.) if _psalms < 0. else 8.
## The window with the light in it. The same one for everybody.
static func lit(now: float) -> int: var n := int(now / 1.5); return posmod(hash(n) + n, 9)
func muzzle() -> Vector3: var c := v3(D.things.cannon); return c + (Vector3(D.things.city[0], aimed.x, aimed.y) - c).normalized() * .68
## In time with the boot: once for each ball.
func stamp() -> bool:
	if on != "tee" or _boot < 0. or absf(_boot - .42) > .13 or _kicked: return false
	_kicked = true; return true

# The way it goes ------------------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	var near_: bool = Deacon.inside(game.camera.global_position, 12.) and not deacon.arena.wood.here; model.visible = near_
	if not near_:
		if busy() and whose == "nobody": stop()
		return
	var n := clampi(ceili(dt * 240.), 1, 40); for i in n: _step(dt / n)
	_ball.visible = on != "" and on != "hen"; _ball.position = at3(pos); _ball.rotate(ey(), -v * dt / D.ball); _show(dt)
	# Now and then it sends one round by itself, to be looked at
	var h: Hero = game.me()
	if on == "" and h and Deacon.inside(h.position) and not deacon.at_it("pilgrim"):
		_alone -= dt
		if _alone < 0.: _alone = _rng.randf_range(9., 16.); launch(_rng.randf_range(.54, .86), _rng.randf_range(-.3, .3), "nobody")
	elif busy(): _alone = maxf(_alone, 5.)
func _physical(n: String, dt: float, drag := .22, least := .6, most := 9.) -> bool:
	v = clampf(v + (-float(D.g) * slope(n, s) - drag * v) * dt, least, most); s += v * dt; _off *= exp(-dt * 9.); pos = along(n, s) + Vector3(0, _off, 0); return s >= _rails[n].long - .001
func _timed(n: String, dt: float) -> bool:
	var r: Dictionary = D.rails[n]; var was := s; s = _rails[n].long * pow(clampf(t / r.long, 0., 1.), r.bend); v = (s - was) / maxf(dt, .0001); pos = along(n, s); return t >= r.long
func _step(dt: float) -> void:
	t += dt
	match on:
		"lane":
			v -= float(D.g) * .052 * dt; s += v * dt; if whose == "me": pos.y += deacon.move.x * dt * .5 * float(not deacon.by_mouse)
			pos = Vector3(s, clampf(pos.y, -.36, .42), lane_z(s)); Sfx.hum("loop_ball", at3(pos), .4, .6 + v * .09); if s >= 2.3: _gate()
		"broad", "strait": _loops(dt)
		"free":
			_vel.z -= 9.8 * dt; pos += _vel * dt; if pos.z < .74: _hear("ski_drop", .7); _go("wallow"); _vel = pos
		"wallow":   # down to the slough, whichever way it fell
			var f := smoothstep(0., .9, t); pos = _vel.lerp(v3(_things.slough), f) + Vector3(0, 0, .16 * absf(sin(f * PI * 2.)) * (1. - f)); if t > .9: _hear("roo_down", .5, .6); Fx.burst(game, at3(pos), "moss:2", 9, 3., .1); _over("SLOUGH OF DESPOND", 10)
		"zeal":
			var f := minf(1., t / .5); pos = _shot[0].lerp(_shot[1], f) + Vector3(0, 0, .5 * sin(f * PI))
			if t > .5: _gong = 0.; _hear("gong", 1.); _vel = Vector3(-1.6, -.05, 1.); on = "free"; t = 0.; if whose == "me": tell.call("TOO MUCH ZEAL", 25); game.shake(.2)
		"funnel":
			Sfx.hum("loop_ball", at3(pos), .5, 1. + t * .45); if _timed("funnel", dt): _go("gut", 1.); _hear("claw_grab", .5, 1.3)
		"gut": if _physical("gut", dt, .4, .7, 2.2): on = "hen"; t = 0.; _hen = 0.; _hear("cluck", .7, 1.1)
		"hen": pos = v3(_things.hen); if t > 1.35: _go("egg", .9); _say("egg"); _hear("cluck", .9, .85); Fx.burst(game, at3(pos), "pale:2", 7, 2.4, .08)
		"egg":
			var was := s; var end := _physical("egg", dt, .5, .8, 1.5); if was < .36 and s >= .36: _psalms = 0.; for i in 14: _psalm_a[i] = maxf(0., _psalm_a[i])
			if end: on = "tee"; t = 0.; v = 0.
		"tee":
			if _boot < 0. and _psalms > 1.5: _boot = 0.; _hear("relay", .8, .7)
			if _boot >= .42: _say("kick"); _go("kick", 4.35); _hear("boing", .9); _hear("slam", .5, 1.6); Fx.star(game, at3(pos), "gold:2", .6); if whose == "me": game.shake(.12)
		"kick": if _physical("kick", dt, .1, .5): on = "pick"; t = 0.; _hear("claw_grab", .6)
		"pick": pos = Vector3(_things.wheel[0], _things.wheel[1], _things.wheel[2] - _things.wheel[3]); if _wagon <= 0. and fposmod(_wheel, TAU / 8.) < .035: on = "wheel"; t = 0.; _hooked = _wheel; _say_ladder()
		"wheel":
			var a := -PI / 2. + _wheel - _hooked; pos = v3(_things.wheel) + Vector3(cos(a), 0, sin(a)) * float(_things.wheel[3]); if a > PI / 2. - .1: on = "hop"; t = 0.; _vel = pos
		"hop": var f := minf(1., t / .4); pos = _vel.lerp(along("train", 0.) + Vector3(0, 0, .05), f) + Vector3(0, 0, .16 * sin(f * PI)); if f >= 1.: _go("train"); _say("train"); _hear("toot", .7)
		"train":
			var r: Dictionary = D.rails.train; var f := smoothstep(0., 1., clampf((t - .25) / r.long, 0., 1.)); _wagon = f * _rails.train.long; s = _wagon; pos = along("train", s) + Vector3(0, 0, .05); var c := int(_wagon / .22); if c != _clicks: _clicks = c; _hear("clack", .22, 1.7)
			if t > r.long + .3: _go("drop", .8)
		"tube": Sfx.hum("loop_ball", at3(pos), .3, 1.8); if _timed("tube", dt): _go("chimes", D.chime_rule.v); _note = 0; _say("chimes")
		"drop": if _physical("drop", dt): _go("chimes", D.chime_rule.v); _note = 0; _say("chimes")
		"chimes":
			var c: Dictionary = D.chime_rule; var end := _physical("chimes", dt, c.drag, c.least, c.most); while _note < D.notes.size() and s >= D.notes[_note][0]: _rung[_note] = 0.; _hear("chime", .75, pow(2., (int(D.notes[_note][1]) - 72) / 12.), true); Fx.star(game, at3(pos + Vector3(0, .18, 0)), "gold:2", .22); _note += 1
			if end: _go("lead")
		"lead": if _physical("lead", dt, .3, .8, 2.): on = "cup"; t = 0.; _hear("claw_grab", .6, .8)
		"cup":
			pos = _cup(); if t > .45 and _anvil < 0.: _anvil = 0.; _hear("relay", .7, .8)
			if _anvil > .5: _fling()
		"fling":
			var f := minf(1., t / .95); pos = _shot[0].lerp(_shot[1], f) + Vector3(0, 0, 4.9 * .9025 * f * (1. - f)); if f >= 1.: on = "loaded"; t = 0.; _hear("claw_grab", .7, .7); if whose == "me": tell.call("LOADED", 0)
		"loaded":
			pos = v3(_things.cannon) - Vector3(.05, 0, 0); Sfx.hum("loop_fuse", at3(pos), .5); if fmod(t, .12) < dt: Fx.sparks(game, at3(v3(_things.cannon) + Vector3(-.2, 0, .12)), Vector3.UP, "gold:2", 2, 3., .06, 40.)
			if whose == "nobody": aimed = Vector2(D.panes[(int(_alone * 7.) + 4) % 9][0], D.panes[(int(_alone * 7.) + 4) % 9][1])
			if t > (FUSE if whose == "me" else 1.4 if whose == "nobody" else FUSE + 3.):
				if whose == "me": fire()
				else: _fire()
		"shot":
			var f := minf(1., t / .5); pos = _shot[0].lerp(_shot[1], f) + Vector3(0, 0, .22 * sin(f * PI)); if f >= 1.: _arrive()
		"in": pos.x += dt * .4; if t > .3: _over("", 0)
func _say_ladder() -> void: _hear("ratchet", .8); if tell.is_valid() and whose == "me": tell.call("JACOB'S LADDER", 20)
func _cup() -> Vector3: var b := v3(_things.beam); return b + Vector3(0, -cos(_beam) * .6, sin(_beam) * .6 + .16)
func _fling() -> void: _shot = [_cup(), v3(_things.cannon) + Vector3(-.02, 0, .28)]; on = "fling"; t = 0.; _beam_v = 14.; _hear("anvil", 1.); Fx.star(game, at3(v3(_things.beam) + Vector3(0, .6, .1)), "gold:2", .9); if whose == "me": game.shake(.3); Hands.buzz(.5, 1., .15); tell.call("AN ANVIL", 10)
## Round and round, if it's quick enough. Too slow and it comes back, or comes off at the top; too quick and it doesn't take the bend after.
func _loops(dt: float) -> void:
	var n := on; var r: Dictionary = D.rails[n]; v += (-float(D.g) * slope(n, s) - .1 * v) * dt; var past: float = r.loops[-1][1]; if s > past: v = maxf(v, 1.15)
	s += v * dt; _off *= exp(-dt * 9.); if s < 0.: on = "back"; t = 0.; _home(); return
	pos = along(n, s) + Vector3(0, _off, 0); Sfx.hum("loop_ball", at3(pos), clampf(absf(v) / 8., .1, .8), .6 + absf(v) * .1)
	for l in r.loops:
		if s < l[0] or s > l[1]: continue
		var up := (pos.z - float(l[3])) / float(l[2])
		if up > 1. and v * v / float(l[2]) + float(D.g) * (1. - up) < 0.:
			_vel = heading(n, s) * v + Vector3(0, .15, 0); on = "free"; t = 0.; _hear("nope", .6); if whose == "me": tell.call("IT LOST HEART", 0)
			return
	if n == "broad" and _push > ZEAL and s > past + .15: _shot = [pos, v3(_things.gong)]; on = "zeal"; t = 0.; _hear("whoosh", .5, 1.6); return
	if s >= _rails[n].long - .001:
		_say(n); _go("funnel" if n == "broad" else "tube"); _say(on)
		if on == "tube": _hear("whoosh", .8)
func _home() -> void: var w := whose; on = ""; if w == "me" and ended.is_valid(): ended.call(true)
func _over(what: String, pts: int) -> void:
	if whose == "me" and what != "": tell.call(what, pts)
	var w := whose; on = ""; whose = ""; _ball.visible = false; if w == "me" and ended.is_valid(): ended.call(false)
func _arrive() -> void:
	on = "in"; t = 0.; var best := -1; var far := .155; var now := lit(Net.now())
	for i in 9: var d := Vector2(D.panes[i][0] - aimed.x, D.panes[i][1] - aimed.y).length(); if d < far: far = d; best = i
	var at := at3(pos)
	if best < 0:
		_hear("slam", .7, 1.2); Fx.burst(game, at, "gold:2", 6, 3., .1); if whose == "me": tell.call("THE WALL OF THE CITY", 25)
		return
	var big := best == now; _hear("glory" if big else "ski_ring", 1. if big else .8); Fx.papers(game, at, -ex() * 3. + Vector3.UP * 2., 16 if big else 6, 5, "gold:2" if big else "coral:2", 1.6); Fx.star(game, at, "gold:2", 2. if big else 1.)
	if whose == "me": tell.call("GLORY" if big else "THE CELESTIAL CITY", (PRIZE if big else int(D.panes[best][2])) * (2 if strait else 1)); game.shake(.3 if big else .1)

# What moves ----------------------------------------------------------------------------------------------------------

func _turned(n: String, b: Basis, by := Vector3.ZERO) -> void: _parts[n].transform = Transform3D(b, _parts[n].get_meta("home") + by)
func _show(dt: float) -> void:
	var now := Net.now(); _wheel_v = move_toward(_wheel_v, .98 if on in ["pick", "wheel", "kick"] else .12, dt * 1.2); var was := int(_wheel / (TAU / 16.)); _wheel += _wheel_v * dt; if int(_wheel / (TAU / 16.)) != was and _wheel_v > .5: Sfx.play("ratchet", at3(v3(_things.wheel)), .4 if whose != "nobody" else .2)
	_turned("Wheel", Basis(ey(), _wheel))
	# The psalters, each knocked by the one before; they get up again when it's all over
	if _psalms >= 0.: _psalms += dt
	for i in 14:
		if _psalms >= i * .1 and _psalms < 7.:
			if _psalm_a[i] < .02 and _psalms < i * .1 + .1: Sfx.play("psalm", at3(v3(_things.psalms[i])), .5, 1.25 - i * .03)
			_psalm_v[i] += (6. + 26. * sin(_psalm_a[i])) * dt; _psalm_a[i] += _psalm_v[i] * dt; var most := 1.12 if i < 13 else 1.5
			if _psalm_a[i] > most: _psalm_a[i] = most; _psalm_v[i] *= -.2
		elif _psalms >= 7. or _psalms < 0.: _psalm_a[i] = move_toward(_psalm_a[i], 0., dt * 2.4) if _psalms < 0. or _psalms > 7. + (13 - i) * .06 else _psalm_a[i]; _psalm_v[i] = 0.
		_turned("Psalm_%d" % i, Basis(ey(), _psalm_a[i]))
	if _psalms > 8.8: _psalms = -1.
	# The boot hangs back until it's let go, swings, and is drawn back again
	if _boot >= 0.:
		_boot += dt; _boot_a = -1.25 * cos(_boot * 4.4) * exp(-maxf(0., _boot - .4) * 1.1)
		if _boot > 3.: _boot = -9.
	else: _boot_a = lerpf(_boot_a, -1.25, 1. - exp(-dt * 2.))
	_turned("Boot", Basis(ey(), _boot_a))
	_hen += dt; var gulp := sin(clampf(_hen / .3, 0., 1.) * PI); var swell := .22 * sin(clampf((_hen - .2) / 1.1, 0., 1.) * PI); _turned("HenHead", Basis(ey(), -.85 * gulp + .1 * sin(now * 1.7) * float(_hen > 2.) - .35 * float(_hen > 1.2 and _hen < 1.5))); _parts.Hen.transform = Transform3D(Basis().scaled(Vector3(1. + swell, 1. + swell * .7 + .02 * sin(now * 3.), 1. + swell)), _parts.Hen.get_meta("home"))
	# The small train goes home by itself
	if on != "train": _wagon = maxf(0., _wagon - dt * 3.4)
	for q in [["Wagon", 0.], ["Engine", .33]]:
		var x: float = _wagon + q[1]; var p := along("train", minf(x, _rails.train.long)); var f := heading("train", clampf(x, .02, _rails.train.long - .05)); var o := dir(f); if x > _rails.train.long: p += f * (x - _rails.train.long)
		var b := Basis(Vector3.UP, atan2(o.x, o.z) - atan2(ex().x, ex().z)); if q[0] == "Wagon" and on == "train" and t > float(D.rails.train.long): b = Basis(ey(), .9 * smoothstep(0., .25, t - float(D.rails.train.long))) * b
		_parts[q[0]].transform = Transform3D(b, at3(p))
	for i in 15: _rung[i] += dt; if _rung[i] < 1.6: _turned("Chime_%d" % i, Basis(ex(), .5 * sin(_rung[i] * 26.) * exp(-_rung[i] * 3.2)))
	# The anvil comes down, and is wound up again
	if _anvil >= 0.: _anvil += dt
	var drop: float = _things.anvil[2] - _things.anvil[3]; var fell := 0. if _anvil < 0. else drop * minf(1., pow(_anvil / .5, 2.)) if _anvil < 2.2 else drop * maxf(0., 1. - (_anvil - 2.2) / 2.); if _anvil > 4.3: _anvil = -9.
	_turned("Anvil", Basis(), Vector3.DOWN * fell); var to := .3 if _anvil > .5 and _anvil < 2.4 else -.2; for i in 3: _beam_v += ((to - _beam) * 210. - _beam_v * 9.) * minf(dt, .05) / 3.; _beam = clampf(_beam + _beam_v * minf(dt, .05) / 3., -.32, .5)
	_turned("Beam", Basis(ex(), _beam))
	var c := v3(_things.cannon); var d := (Vector3(D.things.city[0], aimed.x, aimed.y) - c).normalized(); if on != "loaded" and on != "shot" and on != "in": aimed = aimed.lerp(Vector2(D.things.city[1] + .3 * sin(now * .4), D.things.city[2]), 1. - exp(-dt * 1.5))
	_turned("Barrel", Basis(Quaternion(ex(), dir(d))), -dir(d) * (.14 * exp(-t * 7.) if on == "shot" else 0.))
	_gong += dt; _turned("Gong", Basis(ey(), .45 * sin(_gong * 13.) * exp(-_gong * 1.2))); _vane += dt * (1. + (9. if on == "in" else 0.)); _turned("Vane", Basis(Vector3.UP, _vane))
	var l := lit(now); for i in 9: _parts["Pane_%d" % i].visible = i == l or on == "in" and fmod(now, .16) < .08
