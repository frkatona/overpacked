class_name Train
extends Node3D
## The 11:40, the line it runs on, and everything that can be pulled to change its mind. The host decides, and tells the others in pieces: from this moment, from this place, at this
## speed, with this much push until that speed. So everybody works out the same train for themselves, down to the centimetre, and whoever stands on it stands still.
## x is how far along the line its nose is: it comes out of the fog at START, stands at MARK, and at END either goes on up the high line (line.gd), all the way round to START, or, sent the short way,
## into the dark and is brought round from there.

static var K: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://arena.json")).train   # read again: Arena may not be there yet
static var START: float = K.start
static var END: float = K.end
static var MARK: float = K.mark
static var LOOP: float = END - START      # the short way round; the long one is Line.LONG more
static var CALL: float = Town.data.mark    # and here at the halt called Wednesday, if somebody rides it or has put the flag out
const FLOOR := .76                # above the rails, level with the platform
const ROOF := 3.62
const HOOD := 2.02                # of the engine, behind the cab
const PACE := [11., 25., 36.]
const SERVICE := 4.5              # how hard it brakes when there's time, and when there isn't
const HARDEST := 9.5
const NOTCHES := [[0., -9.], [0., -5.5], [0., -2.8], [0., -.25], [12., 1.7], [24., 2.9], [36., 4.4]]   # up to what speed, and how hard
const SAYS := ["EMERGENCY", "BRAKE HARD", "BRAKE", "COAST", "POWER", "MORE", "ALL OF IT"]
const SLACK := .09                # how much play there is in a coupling
const LEVERS := ["halt", "points", "pace"]

static var it: Train
static var piece := {gone = true, t = 0., back = 0., x = 0., v = 0., to = 0., a = 0., why = "away"}
static var before := {}
static var sets := {halt = 0, points = 0, pace = 1, flag = 0, call_mon = 0, call_sun = 0, call_sat = 0}   # let it through or stop it; the long way round or the short; how fast
static var _stops := []           # {id, name, x: where the nose stands, lo, hi: from where to where the gate opens on the platform, key: which of the sets asks for it}, in the order they come
static var _framed := [[INF, 0., []], [INF, 0., []]]
static var _next_frame := 0
static var driver := 0            # who has the handle
static var notch := 3
static var side := 0.             # whether it took the branch this time
static var seen := 0.             # the moment this picture shows
static var felt := 0.             # and the one this step is worked out for
static var dark := 0.             # how black it is before the eyes of whoever rides

var game: Node
var arena: Arena
var cars := []
var _bodies := []                 # one for each car
var _gate_shape: CollisionShape3D
var _springs := []
# What every car does by itself: along the line, nose up and down, side to side, up and down
var _y := [0., 0., 0.]
var _yv := [0., 0., 0.]
var _pit := [0., 0., 0.]
var _pv := [0., 0., 0.]
var _rol := [0., 0., 0.]
var _rv := [0., 0., 0.]
var _hv := [0., 0., 0.]
var _hvv := [0., 0., 0.]
var _yaw := [0., 0., 0.]
var _own := [0., 0., 0.]           # its own acceleration, bumps and all
var _taut := [0, 0, 0]
var _joints := [0, 0, 0, 0, 0, 0]
var _was := Vector3(INF, 0, 0)
var _parts := {}
var _swing := {}                  # what is thrown over: {n, axis, at, v, to, stiff, soft}
var _tongue := 0.
var _tongue_to := 0.
var _open := 0.
var _opening := false
var _beam: OmniLight3D
var _inside: OmniLight3D
var _arc: OmniLight3D
var _next_arc := 0.
var _lag := 0.                    # how far the camera is left behind
var _lag_v := 0.
var _free_at := -9.
var _warned := -999.
var _by := -999.
var _late := 0.
var _horn_at := -9.
var _nudge := 0.
var _steered := -9.               # when the handle was last moved here, and where to: news from before that is old
var _shook := 0.
var _bump := 0.
var _praise := -99.
var _judder := 0.
var _steam: CPUParticles3D

# Where it is ----------------------------------------------------------------------------------

## Where its nose is, how fast it goes, and how hard it is pushed. x is INF while there isn't one.
static func state(t: float) -> Vector3:
	var p := piece if t >= piece.t or before.is_empty() else before
	if p.gone: return Vector3(INF, 0, 0)
	var s := maxf(0., t - p.t); var k := maxf(0., (p.to - p.v) / p.a) if absf(p.a) > .0001 else 0.
	if s < k: return Vector3(p.x + p.v * s + .5 * p.a * s * s, p.v + p.a * s, p.a)
	return Vector3(p.x + p.v * k + .5 * p.a * k * k + p.to * (s - k), p.to, 0.)
static func at(t: float) -> float: return state(t).x
static func long() -> float: return K.gap * K.cars
## How far it goes before it's at the beginning again, and where that is.
static func lap() -> float: return LOOP if side > .5 else LOOP + Line.LONG
static func limit() -> float: return START + lap()
static func stops() -> Array:
	if _stops.is_empty():
		_stops = [{id = "wed", name = "Wednesday", x = CALL, lo = 5. - Town.data.w1, hi = 1. - Town.data.w0, key = "flag"}, {id = "tue", name = "Tuesday", x = MARK, lo = -3.9, hi = 8.1, key = "halt"}]
		for s in Line.D.stops: _stops.append({id = s.id, name = s.name, x = float(s.x), lo = float(s.lo), hi = float(s.hi), key = "call_" + s.id})
	return _stops
## The stop whose platform it stands at with its nose there, or nothing.
static func stop_at(x: float) -> Dictionary:
	for q in stops(): if x > q.lo and x < q.hi: return q
	return {}
## Where a car is whose middle is so far along: on two bogies, so it cuts the corners a little, and leans into them.
static func frame(mid: float) -> Transform3D: var f := Line.place(mid + 2.85); var b := Line.place(mid - 2.85); return Transform3D(Basis.looking_at(f - b, Vector3.UP) * Basis(Vector3.BACK, -Line.lean(mid)), (f + b) / 2.)
static func frames(t: float) -> Array:
	var x := at(t); if x == INF: x = END
	for q in _framed: if q[0] == x and q[1] == side: return q[2]
	var a := []; for i in int(K.cars): a.append(frame(x - K.gap * (i + .5)))
	_next_frame = 1 - _next_frame; _framed[_next_frame] = [x, side, a]; return a
static func _car(p: Vector3, all_: Array) -> int:
	var best := 0; var far := INF; for i in all_.size(): var d := (all_[i] as Transform3D).origin.distance_squared_to(p); if d < far: far = d; best = i
	return best
## The middle of its nose, at the height of the rails.
static func origin(t: float) -> Vector3: return world(Vector3.ZERO, t)
## From there: to its right, up, and back along it, through one car after another however the line bends.
static func local(p: Vector3, t: float) -> Vector3: var a := frames(t); var i := _car(p, a); var f: Transform3D = a[i]; var q := (p - f.origin) * f.basis; return Vector3(q.x, q.y, q.z + K.gap * (i + .5))
static func world(q: Vector3, t: float) -> Vector3: var i := clampi(int(q.z / K.gap), 0, int(K.cars) - 1); return (frames(t)[i] as Transform3D) * Vector3(q.x, q.y, q.z - K.gap * (i + .5))
## Which way it goes, there where that is.
static func heading(p: Vector3, t: float) -> Vector3: var a := frames(t); return -(a[_car(p, a)] as Transform3D).basis.z
static func rightward(p: Vector3, t: float) -> Vector3: var a := frames(t); return (a[_car(p, a)] as Transform3D).basis.x
## A place beside the rails or over them, so far along the line.
static func rail(v: float, x: float, y: float) -> Vector3: return frame(v) * Vector3(x, y, 0)
## Whether somebody with their feet there goes where it goes: in the cab, on the step, or on the roof.
static func holds(p: Vector3, t: float) -> bool:
	if at(t) == INF: return false
	var q := local(p, t); if q.z < 0. or q.z > long() - .2 or q.x < -1.55: return false
	if q.y > ground(q) + 3.2 or q.y < ground(q) - .3: return false
	return q.x < (1.8 if q.z > 1.1 and q.z < 3.1 else 1.5)
## The nearest place on the platform, for whoever wants something from somebody on the train and has to wait for it to come round again.
static func beside(p: Vector3) -> Vector3:
	var l := Arena.under_local(p); if at(seen) > END: l.y = Town.data.w1 - 3. if Town.turn(it.game.round_number) else 0.   # up there they can't follow. It comes down again
	return Town.at(Vector2(Town.data.u0 + .8, clampf(l.y, Town.data.w0 + 1.5, Town.data.w1 - 1.5))) if l.y > 40. else Arena.under_world(Vector2(Arena.u.s0 + .6, clampf(l.y, -Arena.u.sw + 1.2, Arena.u.sw - 1.2)), Arena.u.floor)
static func _bend(v: float) -> float: return K.side * smoothstep(0., 1., (v - K.points) / K.bend) * side
## Whether there's a train on the points, or as good as.
static func busy(t: float) -> bool: var s := state(t); return s.x != INF and s.x > K.points - 3. - s.y * .7 and s.x - long() < K.points + K.bend + 1.
## How much of it can be felt somewhere: 1 is standing beside it as it goes by.
static func rumble(p: Vector3) -> float:
	var s := state(seen); if s.x == INF: return 0.
	var q := local(p, seen); var gap := maxf(0., maxf(-q.z, q.z - long())); var far := maxf(0., absf(q.x) - 2.); var high := p.y - q.y > -4.
	var near := exp(-gap / 11.) * exp(-far / 13.) * (.85 * exp(-absf(q.y) / 13.) if high else 1. if p.y < -.9 else .42 * exp(-p.y / 6.)); return near * (pow(s.y / 25., .8) + (.45 * -s.z / 9. * minf(1., s.y / 3.) if s.z < -2. else 0.))

# Building it ------------------------------------------------------------------------------------

func setup(a: Arena, model: Node3D) -> void:
	it = self; arena = a; game = a.get_parent()
	for n in ["Engine", "Wagon"]: var c: Node3D = model.find_child(n); c.get_parent().remove_child(c); c.owner = null; add_child(c); cars.append(c)
	while cars.size() < int(K.cars): var c: Node3D = cars[1].duplicate(); add_child(c); cars.append(c)
	for c in cars: c.visible = false; c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _springs.append(Spring.of(c))
	for n in ["Handle", "Needle", "Gate"]: _parts[n] = cars[0].find_child(n, true, false); _parts[n + "0"] = _parts[n].position
	for n in ["Tongues", "SigStop", "SigGo"]: _parts[n] = model.find_child(n); _parts[n + "0"] = _parts[n].position; _parts[n].physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for l in LEVERS: var own: Node3D = cars[0].find_child("Lever_" + l, true, false); _swing[l] = {n = own if own else model.find_child("Lever_" + l), axis = Vector3.RIGHT if own else Arena.train_way(), at = _lean(l), v = 0., stiff = 420., soft = 13.}
	_swing.arm = {n = model.find_child("Arm"), axis = Arena.train_way(), at = .85, v = 0., stiff = 95., soft = 3.6}; for s in _swing.values(): s.n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; s.to = s.at
	_beam = _lamp(13., .8); _inside = _lamp(4.6, 1.); _arc = _lamp(12., .7)
	_steam = Fx.lasting(cars[0], Vector3(0, 3.05, 3.75), "pale:2", 1, 20, 1.5, .5, Vector3.UP * 2., .3)
	# What can be stood on and walked into, while it goes slowly enough for that
	for i in int(K.cars): var o := StaticBody3D.new(); o.collision_layer = 8; o.collision_mask = 0; o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(o); _bodies.append(o)
	for q in [[-1.35, 1.35, .2, FLOOR, .25, 3.8], [1.3, 1.82, .5, FLOOR, 1.17, 3.01], [-1.35, 1.35, FLOOR, 1.82, .1, .4], [-1.42, -1.2, FLOOR, 1.75, .25, 3.8], [1.22, 1.42, FLOOR, 1.75, .25, 1.18], [1.22, 1.42, FLOOR, 1.75, 3., 3.8], [-1.17, 1.17, .2, HOOD, 3.85, 9.3], [-1.37, 1.37, .2, FLOOR, 3.8, 9.55], [-.96, -.48, FLOOR, 1.68, .56, 1.2], [-1.35, -.98, FLOOR, 1.6, 1.7, 3.1]]: _box(q)
	for i in range(1, int(K.cars)): _box([-1.37, 1.37, .2, ROOF, i * K.gap + .25, i * K.gap + 9.55])
	_gate_shape = _box([1.32, 1.46, FLOOR, 1.7, 1.17, 3.01]); reset()
func _box(q: Array) -> CollisionShape3D: var b := BoxShape3D.new(); b.size = Vector3(q[1] - q[0], q[3] - q[2], q[5] - q[4]); var c := CollisionShape3D.new(); c.shape = b; var i := int((q[4] + q[5]) / 2. / K.gap); c.position = Vector3((q[0] + q[1]) / 2., (q[2] + q[3]) / 2., (q[4] + q[5]) / 2. - K.gap * (i + .5)); _bodies[i].add_child(c); return c
func _lamp(far: float, fall: float) -> OmniLight3D: var o := OmniLight3D.new(); o.light_color = Color(0, 1, 0); o.light_energy = 0.; o.omni_range = far; o.omni_attenuation = fall; o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(o); return o
static func _lean(l: String) -> float: return .44 * (sets[l] * 2 - 1) if l != "pace" else .44 * (sets[l] - 1)
## By the timetable again, with everything as it is found in the morning.
func reset() -> void:
	sets = {halt = 0, points = 0, pace = 1, flag = 0, call_mon = 0, call_sun = 0, call_sat = 0}; driver = 0; notch = 3; before = {}; side = 0.; dark = 0.; _free_at = -9.; _warned = -999.; _by = -999.; _horn_at = -9.
	var t := Net.now(); piece = _run(t); piece.x = START + fposmod(t * PACE[1], LOOP + Line.LONG); _shown()
static func _run(t: float) -> Dictionary: return {gone = false, t = t, x = START, v = PACE[sets.pace], to = PACE[sets.pace], a = 0., why = "go%d" % sets.pace}
## Every lever where it belongs, without a sound.
func _shown() -> void:
	for l in LEVERS: _swing[l].to = _lean(l)
	_swing.arm.to = 0. if sets.halt else .85
static func tidy() -> void: it = null; before = {}

# Deciding, on the host ------------------------------------------------------------------------------

func _riders() -> bool: return game.heroes.values().any(func(h): return h.aboard)
func _put(p: Dictionary, what := "", by := 0) -> void: before = piece; piece = p; _tell(what, by)
func _tell(what := "", by := 0) -> void: if Net.mode == "host": game._line.rpc(all(what, by))
func all(what := "", by := 0) -> Dictionary: return {piece = piece, before = before, sets = sets, driver = driver, notch = notch, side = side, what = what, by = by}
func _go(s: Vector3, t: float, to: float, a: float, why: String) -> void: _put({gone = false, t = t, x = s.x, v = s.y, to = to, a = a, why = why})
## Gone from now on, and back at a time. It only ever is when somebody has asked for that, for a picture or a test.
static func _away(back: float) -> Dictionary: return {gone = true, t = Net.now(), back = back, x = 0., v = 0., to = 0., a = 0., why = "away"}
## The same train, at the beginning of the line again: having gone all the way round, or brought round from the dark.
func _round(t: float, s: Vector3) -> Dictionary:
	var p := piece.duplicate(); p.t = t; p.x = s.x - lap(); p.v = s.y
	if s.z == 0.: p.a = 0.; p.to = s.y
	return p
func _decide(t: float) -> void:
	if driver: var h: Hero = game.heroes.get(driver); if h == null or not h.aboard or h.down or not game.phase in [game.PACK, game.FIGHT, game.PAY]: worked(driver, "let", 0)
	if piece.gone:
		if t >= piece.back: _put(_run(piece.back))
		return
	var s := state(t)
	if sets.points and (sets.call_sun or sets.call_sat) and not busy(t): sets.points = 0; _tell("points", 0); answer("points", 0)   # somebody waits up there, and it has to come the long way
	if s.x >= limit(): _put(_round(t, s)); return
	if driver:
		var why := "n%d" % notch; if piece.why == why: return
		var to: float = NOTCHES[notch][0]; var a: float = NOTCHES[notch][1]; _go(s, t, to, a if a < 0. or s.y <= to else -.7, why); return
	var riders := _riders(); var there := {}; for q in stops(): if there.is_empty() and q.x > s.x - .6 and (q.x < END or side < .5) and (sets[q.key] == 1 or riders) and not (absf(piece.x - q.x) < 2. and piece.why.begins_with("go")): there = q   # the first there's a reason to stop at, but none of them twice
	var left: float = there.x - s.x if there else -1.; var stop := not there.is_empty(); var standing := s.y < .05 and s.z <= 0.; var here := stop_at(s.x)   # and not just setting off, or it never would
	if standing and here:   # anywhere its gate opens on the platform is good enough to get off
		if piece.why != "stand": _go(s, t, 0., 0., "stand"); return
		var been: float = t - piece.t
		if here.id != "tue":   # it waits a little for whoever put the flag out
			if been < (6. if riders else 3.5 if sets[here.key] == 0 else 11.): return
			if sets[here.key] == 1: sets[here.key] = 0; var gone: String = "gone" if here.id == "wed" else "gone_" + here.id; _tell(gone, 0); answer(gone, 0)
		elif been < (6. if riders else 3.5) or sets.halt == 1 and been < 45.: return
		elif sets.halt == 1: sets.halt = 0; _tell("late", 0); answer("late", 0)
	elif standing and t < _free_at + 1.4: return
	elif piece.why == "brake" and stop: return
	elif stop and left > .05 and s.y * s.y / (2. * left) >= SERVICE * .98 and s.y * s.y / (2. * left) <= HARDEST: _go(s, t, 0., -s.y * s.y / (2. * left), "brake"); return
	var easy: bool = riders and s.x > END; var pace: float = PACE[sets.pace] * (.76 if easy else 1.); var why := "go%d%s" % [sets.pace, "easy" if easy else ""]; if piece.why != why: _go(s, t, pace, 2.4 if s.y < pace else -2.6, why)   # up there it takes its time, for the view
## Somebody has done something to it.
func worked(p: int, what: String, to: int) -> void:
	var h: Hero = game.heroes.get(p); var t := Net.now()
	if what != "let" and (h == null or h.down or not game.phase in [game.PACK, game.FIGHT, game.PAY]): return
	match what:
		"halt", "points", "pace":
			if h.position.distance_to(_desk()) > 6. if what == "halt" else not h.aboard: _tell(); return   # stopping it is for whoever waits; the rest for whoever is on it
			sets[what] = clampi(to, 0, 2 if what == "pace" else 1)
		"flag":
			if h.position.distance_to(Town.at(Vector2(Town.data.flag[0], Town.data.flag[1]))) > 6.: _tell(); return
			sets.flag = clampi(to, 0, 1)
		"call_mon", "call_sun", "call_sat":
			if h.position.distance_to(Line.post(what.substr(5))) > 6.: _tell(); return
			sets[what] = clampi(to, 0, 1)
		"bell":
			if h.position.distance_to(Line.thing("bell")) > 6. or Line.rung(): return
		"take":
			if driver or not h.aboard: _tell(); return
			driver = p; notch = 3
		"let":
			if driver != p: return
			driver = 0; notch = 3; _free_at = t
		"notch":
			if driver != p: return
			notch = clampi(to, 0, NOTCHES.size() - 1)
		"horn":
			if not h.aboard or t < _horn_at + .8: return
			var rests := t < _horn_at + 6.; _horn_at = t
			if not rests: for m in game.monsters.values(): if m.alive() and Arena.is_under(m.position) and m.position.distance_to(origin(t)) < 12.: m.blow(0., Vector3.ZERO, 0., 0., .9, p)
		_: return
	_tell(what, p); answer(what, p)
## What the host says, elsewhere.
func told(d: Dictionary) -> void:
	piece = d.piece; before = d.before; sets = d.sets; driver = d.driver; side = d.side; if driver != Net.id() or Net.clock() > _steered + .6: notch = d.notch
	_shown(); if d.what != "": answer(d.what, d.by)

# Whoever stands at the levers ----------------------------------------------------------------------------

static func _desk() -> Vector3: var d: Dictionary = Arena.data.desk; return Arena.under_world(Vector2(d.u, d.w), Arena.u.floor)
## What there is to take hold of, near enough and more or less in front: {id, at}.
func near(h: Hero) -> Dictionary:
	if h == null or h.down or not h.visible: return {}
	var all_ := []; var best := {}; var least := 1.75
	if h.aboard: all_ = [{id = "handle", at = world(Vector3(-.72, FLOOR + 1.7, .88), seen)}, {id = "horn", at = world(Vector3(.5, FLOOR + 1.55, .5), seen)}, {id = "points", at = world(Vector3(-1.1, FLOOR + 1.7, 2.), seen)}, {id = "pace", at = world(Vector3(-1.1, FLOOR + 1.7, 2.8), seen)}]
	else: for l in Arena.data.desk.levers: all_.append({id = l.id, at = Arena.under_world(Vector2(Arena.data.desk.u, l.w), Arena.u.floor + 1.8)})
	for c in all_:
		if absf(c.at.y - 1.8 - h.position.y) > 1.6: continue
		var d := Vector3(c.at.x - h.position.x, 0, c.at.z - h.position.z); var ahead := Vector3(-sin(game.yaw), 0, -cos(game.yaw)); var far := d.length() + (1. - (d.normalized().dot(ahead) if d.length() > .1 else 1.)) * .55 - (.35 if c.id == "handle" else 0.)
		if far < least: least = far; best = c
	return best
func use(h: Hero) -> bool:
	if driver == h.peer: ask("let", 0); return true
	var c := near(h); if c.is_empty(): return false
	match c.id:
		"halt": ask("halt", 1 - sets.halt)
		"points": ask("points", 1 - sets.points)
		"pace": ask("pace", (sets.pace + 1) % 3)
		"handle":
			if driver: game.hud.say("%s has the handle" % (game.seats[driver].name if game.seats.has(driver) else "Somebody")); return true
			ask("take", 0)
		"horn": ask("horn", 0)
	return true
func ask(what: String, to: int) -> void:
	if what in LEVERS: h_pull(what)
	if what == "bell" and Line.rung(): Sfx.play("nope", null, .6); return
	if Net.is_host(): worked(Net.id(), what, to)
	elif Net.mode == "client": game._work.rpc_id(1, what, to)
## Under your own hand it goes over at once, whatever the host may say to it.
func h_pull(l: String) -> void: _swing[l].v += 5. * (1. if _swing[l].to < 0. else -1.); Sfx.play("lever", _top(l), 1.); game.shake(.1); Hands.buzz(.5, .9, .16)
func _top(l: String) -> Vector3: return (_swing[l].n as Node3D).global_position + Vector3.UP * .8
## The handle under way, notch by notch, with whatever moves the knight otherwise.
func steer(up: float, dt: float) -> void:
	_nudge -= dt; if absf(up) < .5: _nudge = 0.; return
	if _nudge > 0.: return
	_nudge = .26; var n := clampi(notch + (1 if up > 0. else -1), 0, NOTCHES.size() - 1); if n == notch: return
	if Net.is_host(): worked(Net.id(), "notch", n)
	else: notch = n; _steered = Net.clock(); ask("notch", n)
## What everybody sees and hears of it.
func answer(what: String, by: int) -> void:
	var mine := by == Net.id(); var h: Hero = game.me(); var below: bool = h != null and (h.aboard or Arena.is_under(h.position)); var say := ""; _shown()
	if what in LEVERS:
		if not mine: Sfx.play("lever", _top(what), .9); _swing[what].v += 4. * (1. if _swing[what].to > 0. else -1.)
		Fx.sparks(game, _top(what) + Vector3.DOWN * .75, Vector3.UP, "gold:2", 5, 6., .13, 50.); get_tree().create_timer(.16).timeout.connect(func(): Sfx.play("relay", _top(what), .8))
	match what:
		"halt", "late":
			if what == "late": Sfx.play("lever", _top("halt"), .7)
			get_tree().create_timer(.2).timeout.connect(func(): Sfx.play("couple", _swing.arm.n.global_position, .55, 1.6); Fx.burst(game, _swing.arm.n.global_position, "dust", 3, 1.4, .2))
			say = "It has waited long enough" if what == "late" else "Let through" if not sets.halt else "Too late for this one. The next will stop" if _too_late() else "It will stop. It's as surprised as you are"
		"flag", "gone":
			var post: Vector3 = Town.at(Vector2(Town.data.flag[0], Town.data.flag[1])) + Vector3.UP * 1.6; Sfx.play("lever", post, .9, 1.2); get_tree().create_timer(.16).timeout.connect(func(): Sfx.play("relay", post, .7)); Fx.sparks(game, post, Vector3.UP, "gold:2", 5, 6., .13, 50.); below = h != null and Town.here(h.position) and h.position.distance_to(post) < 30.
			say = "It couldn't wait. Put the flag out again" if what == "gone" and not (h != null and h.aboard) else "" if what == "gone" else "It will stop for you. It doesn't have to like it" if sets.flag else "Let it go by"
		"call_mon", "call_sun", "call_sat", "gone_mon", "gone_sun", "gone_sat":
			var id := what.get_slice("_", 1); var post: Vector3 = Line.post(id) + Vector3.UP * 2.; Sfx.play("lever", post, .9, 1.2); get_tree().create_timer(.16).timeout.connect(func(): Sfx.play("relay", post, .7)); Fx.sparks(game, post, Vector3.UP, "gold:2", 5, 6., .13, 50.); below = h != null and h.position.distance_to(post) < 24.
			say = ("" if h != null and h.aboard else "It couldn't wait. Put the flag out again") if what.begins_with("gone") else "It will stop for you. It has the whole week" if sets[what] else "Let it go by"
		"bell": Line.it.ring(by)
		"points": below = h != null and h.aboard; say = ("Next time round: " if state(Net.now()).x > K.points - 1. else "") + ("the short way, through the dark" if sets.points else "the long way, over the top"); say = say.left(1).to_upper() + say.substr(1)   # past the points it's too late for this one
		"pace": below = h != null and h.aboard; Sfx.play("notch", _top("pace"), .8, .8 + .25 * sets.pace); say = ["Slow. It resents this", "As usual", "Express. Hold on to your hat"][sets.pace]
		"take": Sfx.play("lever", world(Vector3(-.72, 2., .9), Net.now()), .7, 1.2); say = "Dead man's handle. Don't let go" if mine else "%s has the handle" % _name(by)
		"let": Sfx.play("hiss", world(Vector3(0, .5, 2.), Net.now()), .6); say = "The 11:40 knows the way" if mine else ""
		"notch":
			Sfx.play("notch", world(Vector3(-.72, 2., .9), Net.now()), .9, .8 + .07 * notch)
			if mine: Hands.buzz(.3, .2, .06)
			if notch == 0: Sfx.play("hiss", world(Vector3(0, .5, 2.), Net.now()))
		"horn": _blow()
	if say != "" and (below or mine): game.hud.say(say)
func _name(p: int) -> String: return game.seats[p].name if game.seats.has(p) else "Somebody"
func _too_late() -> bool: var s := state(Net.now()); return s.x != INF and s.x < END and (s.x > MARK or s.y * s.y / (2. * maxf(.01, MARK - s.x)) > HARDEST)
func _tongues() -> Vector3: return Arena.under_world(Vector2(K.u, -K.points), Arena.u.bed + .2)
func _blow() -> void:
	var p := world(Vector3(1.1, 3.3, .5), Net.now()); Sfx.play("trainhorn", p, 1.); _springs[0].kick(Vector3(randf_range(-2, 2), -3., randf_range(-2, 2))); Arena.blast(p, 9., 12.); Hands.buzz(.4, .3, .5)
	for i in 4: get_tree().create_timer(i * .12).timeout.connect(func(): if at(seen) != INF: Fx.burst(game, world(Vector3(1.1, 3.4, .5), seen), "dust", 5, 4., .4, 1.))

# Every step -----------------------------------------------------------------------------------------------

func _physics_process(_dt: float) -> void:
	felt = Net.now(); var s := state(felt); if s.x > START + 12. and s.x < K.points - 1.: side = float(sets.points)
	if Net.mode in ["menu", "solo", "host"]: _decide(felt); s = state(felt)
	elif s.x != INF and s.x >= limit(): before = piece; piece = _round(felt, s); s = state(felt)   # the host will say the same, if there still is one
	var f := frames(felt)
	for i in _bodies.size():
		if s.x != INF: _bodies[i].global_transform = f[i]; _bodies[i].force_update_transform()
		else: _bodies[i].position = Vector3(0, -200, 0)
	_gate_shape.disabled = _open > .3
func _process(dt: float) -> void:
	var s := state(seen); var on := s.x != INF; _levers(dt); var h: Hero = game.me(); var riding: bool = h != null and h.aboard
	for c in cars: c.visible = on
	dark = maxf(smoothstep(END - 13., END - 6., s.x), 1. - smoothstep(START + 1., START + 9., s.x)) if on and riding and side > .5 else 0.
	_beam.light_energy = (3. + 2. * minf(1., s.y / 20.)) if on else 0.; _inside.light_energy = 1.5 * (1. - .5 * _judder) if on else 0.; _arc.light_energy = maxf(0., _arc.light_energy - dt * 90.); _steam.emitting = on
	if not on: _was = s; _lag = 0.; _lag_v = 0.; return
	var lap := _was.x == INF or absf(s.x - _was.x) > 40.
	if lap: for i in 6: _joints[i] = _joint(i, s.x)
	_cars(dt, s, lap); _beam.position = world(Vector3(0, 2.1, -2.5), seen); _inside.position = world(Vector3(0, 2.9, 2.2), seen)
	_gate(dt, s); if not lap: _bumps(s)
	_noise(s); _sights(dt, s, h, riding)
	var a: float = s.z if riding else 0.; for k in 4: _lag_v += (-a * 1.7 - 26. * _lag - 4.2 * _lag_v) * dt / 4.; _lag += _lag_v * dt / 4.
	_was = s

## Levers, the arm and the tongues all go over with a bounce at the end.
func _levers(dt: float) -> void:
	for k in _swing:
		var w: Dictionary = _swing[k]; for i in 3: w.v += ((w.to - w.at) * w.stiff - w.v * w.soft) * minf(dt, .05) / 3.; w.at += w.v * minf(dt, .05) / 3.
		w.n.basis = Basis(w.axis, w.at)
	_parts.SigStop.visible = _swing.arm.at < .4; _parts.SigGo.visible = not _parts.SigStop.visible
	if _tongue_to != float(sets.points) and not busy(seen): _tongue_to = float(sets.points); Sfx.play("points", _tongues())   # not from under a train
	if _tongue != _tongue_to:
		_tongue = move_toward(_tongue, _tongue_to, dt / .55); if randf() < dt * 24.: Fx.sparks(game, _tongues() + Vector3(randf_range(-.7, .7), 0, randf_range(-.6, .6)), Vector3.UP, "gold:2", 3, 5., .12, 60.)
		if _tongue == _tongue_to: Fx.sparks(game, _tongues(), Vector3.UP, "gold:2", 12, 9., .18, 70.); Fx.skirt(game, _tongues(), 7, 3., .26); Arena.blast(_tongues() + Vector3.UP, 5., 6.); var h: Hero = game.me(); if h and h.position.distance_to(_tongues()) < 12.: game.shake(.14); Hands.buzz(.2, .8, .12)
	_parts.Tongues.position = _parts.Tongues0 + Arena.under_world(Vector2(-.13 * _tongue, 0), 0.)
	_parts.Handle.rotation.x = lerp_angle(_parts.Handle.rotation.x, (3 - notch) * .25, 1. - exp(-dt * 22.))
func _joint(i: int, x: float) -> int: return floori((x - K.gap * (i / 2 + .5) + (2.85 if i % 2 == 0 else -2.85)) / K.joint)
## Each car hangs on its springs and is pulled by the one in front through a coupling with some play in it. So they bunch up one after the other when it brakes, and are jerked away one after the other when it pulls.
func _cars(dt: float, s: Vector3, lap: bool) -> void:
	var n := clampi(ceili(dt * 120.), 1, 14); var h := minf(dt, .11) / n
	for i in cars.size():
		var mid: float = s.x - K.gap * (i + .5); var fr := frame(mid + _y[i]); var way := -fr.basis.z; var turned := -atan2(-way.x, -way.z); var over := clampf(angle_difference(_yaw[i], turned) / maxf(dt, .001) * s.y, -16., 16.) if not lap else 0.; _yaw[i] = turned; var most := 0.
		for k in n:
			var push := 0.
			if i > 0:
				var rel: float = _y[i] - _y[i - 1]; var rv: float = _yv[i] - _yv[i - 1]; push = -s.z
				if absf(rel) > SLACK:
					push -= (rel - signf(rel) * SLACK) * 760. + rv * 15.
					if _taut[i] != int(signf(rel)): _taut[i] = int(signf(rel)); if absf(rv) > .16 and not lap: _clunk(i, absf(rv), s)
				else: push -= rel * 2.5 + rv * .9; if absf(rel) < SLACK * .55: _taut[i] = 0
				_yv[i] += push * h; _y[i] += _yv[i] * h
			var a := clampf(s.z + push, -30., 30.); most = a if absf(a) > absf(most) else most
			_pv[i] += (a * .24 - 36. * _pit[i] - 1.7 * _pv[i]) * h; _pit[i] = clampf(_pit[i] + _pv[i] * h, -.075, .075)
			_rv[i] += (-over * .55 - 52. * _rol[i] - 1.9 * _rv[i] + randf_range(-1., 1.) * s.y * .16) * h; _rol[i] = clampf(_rol[i] + _rv[i] * h, -.1, .1)
			_hvv[i] += (-240. * _hv[i] - 6. * _hvv[i] + randf_range(-1., 1.) * s.y * .55) * h; _hv[i] = clampf(_hv[i] + _hvv[i] * h, -.09, .09)
		_own[i] = most; var turn := fr.basis * Basis(Vector3.RIGHT, _pit[i]) * Basis(Vector3.BACK, _rol[i])
		cars[i].transform = Transform3D(turn, fr.origin + Vector3.UP * _hv[i])
		var shake_ := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * s.y * .16; _springs[i].step(dt, Transform3D(turn, Vector3.ZERO), -way * s.y * .4, -way * most + shake_)
	var v := s.y + randf_range(-1, 1) * minf(1., s.y * .1); _parts.Needle.basis = Basis(Vector3(0, sin(deg_to_rad(24.)), cos(deg_to_rad(24.))), 2.3 - 4.6 * clampf(v / 40., 0., 1.))
## A car has run up against the next, or been jerked along by it.
func _clunk(i: int, hard: float, _s: Vector3) -> void:
	var p := world(Vector3(0, .5, K.gap * i), seen); Sfx.play("couple", p, clampf(hard * 1.1, .3, 1.), 1.12 - .1 * i); Fx.sparks(game, p, Vector3.UP, "gold:2", clampi(int(hard * 10.), 3, 12), 7., .16, 80.); Fx.burst(game, p, "dust", 3, 2., .3)
	_hvv[i] += hard * .5; _bump = maxf(_bump, minf(1., hard) * _felt_at(p)); _springs[i].kick(Vector3(randf_range(-1, 1), 1., randf_range(-1, 1)) * hard)
func _felt_at(p: Vector3) -> float: var h: Hero = game.me(); return 0. if h == null else clampf(1.2 - h.position.distance_to(p) / 16., 0., 1.)
## The wheels, over every joint in the rails: da-dum, da-dum, and quicker and quicker. And over the points, where it's thrown aside if they're against it.
func _bumps(s: Vector3) -> void:
	var eye: Vector3 = game.camera.global_position
	for i in 6:
		var j := _joint(i, s.x); var car := i / 2; var where: float = s.x - K.gap * (car + .5) + (2.85 if i % 2 == 0 else -2.85); var was: float = where - (s.x - _was.x)
		if j != _joints[i]:
			_joints[i] = j; var p := rail(where, .7, .06); _hvv[car] -= .22 + s.y * .022; _pv[car] += (.09 if i % 2 == 0 else -.09) * (.4 + s.y * .03)
			if p.distance_to(eye) < 34.: Sfx.play("clack", p, clampf(.3 + s.y * .02, .3, .75), .85 + s.y * .012); _bump = maxf(_bump, .16 * _felt_at(p) * minf(1., .4 + s.y / 25.)); if randf() < .16 + s.y * .008 and s.y > 3.: _grind(where, -.3 - s.y * .02, 8, 7. + s.y * .25)
		if was < K.points + 1. and where >= K.points + 1.:
			var p := _tongues(); Sfx.play("couple", p, .5 + s.y * .015, 1.3); _rv[car] += (1. if i % 2 == 0 else -1.) * minf(1.3, s.y * .05) * (1. + side); for k in 2: _grind(where + k * .4, -.3 - s.y * .02, 14 if side > 0. else 7, 8. + s.y * .3)
			_bump = maxf(_bump, (.3 + .4 * side) * _felt_at(p) * minf(1., s.y / 12.))
## Sparks from under it. They come up beside it, where they can be seen: v is where along the line, ahead which way they are thrown.
func _grind(v: float, ahead: float, n: int, fast: float) -> void:
	var r := 1. if randf() < .68 else -1.; var f := frame(v); Fx.sparks(game, f * Vector3(r * 1.47, .28, 0), -f.basis.z * ahead + Vector3.UP * randf_range(.7, 1.1) + f.basis.x * r * .22, "gold:2" if randf() < .75 else "glow:2", n, fast, .21, 20.)
static func _beside(s: Vector3) -> bool: return not stop_at(s.x).is_empty()
func _gate(dt: float, s: Vector3) -> void:
	var want: bool = s.y < .3 and _beside(s); if want != _opening: _opening = want; Sfx.play("gate", world(Vector3(1.4, 1.2, 2.1), seen), .9); if want: Sfx.play("hiss", world(Vector3(0, .4, 2.), seen), 1.); for k in 5: Fx.burst(game, world(Vector3(1.3, .5, 1. + k * 5.), seen), "dust", 5, 3., .4)
	_open = move_toward(_open, float(want), dt * 2.6); _parts.Gate.position = _parts.Gate0 + Vector3(0, 0, 1.78 * smoothstep(0., 1., _open))
## What goes on for as long as it goes. It's all in the pitch: whoever listens knows how fast it is, and which way it is going about it.
func _noise(s: Vector3) -> void:
	var eye: Vector3 = game.camera.global_position; var l := local(eye, seen); var p := world(Vector3(0, 1., clampf(l.z, 0., long())), seen); var away := (p - eye).normalized().dot(heading(eye, seen)) * s.y if p.distance_to(eye) > 4. else 0.; var past := 1. - clampf(away * .0045, -.18, .18); var f := s.y / 25.; var riding: bool = game.me() != null and game.me().aboard   # riding, it's all round you, and the wheels, the horn and the brakes have to be heard over it
	Sfx.hum("loop_roll", p, clampf(f, 0., 1.) * (.34 if riding else .75), (.45 + .6 * f) * past); Sfx.hum("loop_motor", world(Vector3(0, .6, 5.), seen), clampf(.12 + .3 * f + maxf(0., s.z) * .13, 0., .8) * minf(1., s.y * .6 + maxf(0., s.z)) * (.7 if riding else 1.), (.28 + 1.05 * f) * past)
	Sfx.hum("loop_squeal", p, maxf(clampf((-s.z - 1.6) / 6., 0., 1.), clampf(absf(Line.bent(s.x - 14.)) * s.y * .75 - .2, 0., .4)) * clampf(s.y / 5., 0., 1.) * clampf(1.4 - s.y / 40., .3, 1.), (1.12 - .25 * f + .1 * exp(-s.y)) * past)
	if riding: Sfx.hum("loop_air", eye, clampf(f * .4, 0., .5), .7 + .5 * f)
## Sparks, dust, light, what jumps about on the platform, and what the hands and the eyes feel of it.
func _sights(dt: float, s: Vector3, h: Hero, riding: bool) -> void:
	var g := game; var way := heading(g.camera.global_position, seen) if riding else Arena.train_way(); var u := Arena.u; var here := Arena.under_world(Vector2(K.u, 0), u.bed + 1.5); var below: bool = h != null and Arena.is_under(h.position) and not riding; var fight: bool = g.phase in [g.PACK, g.FIGHT, g.PAY]
	var flick := s.x > -55. and s.x < 45. and s.y > 9.; for i in u.lamps.size(): arena._lamps[i].light_energy = 2.6 if not flick or fmod(seen * 11. + i * 1.7, 2.) < 1.4 else .5
	_judder = clampf((-s.z - 2.) / 6., 0., 1.) * minf(1., s.y / 2.)
	if _judder > 0. and randf() < dt * 46. * (.35 + _judder): for k in 2: _grind(s.x - .6 - randf() * (long() - 2.), .75 + s.y * .012, 9 if k else 5, 9. + s.y * .4)   # braking throws them forward
	elif s.y > 8. and randf() < dt * (1.5 + s.y * .16): _grind(s.x - .6 - randf() * (long() - 2.), -.8, 7, 9. + s.y * .2)
	if absf(Line.bent(s.x - 5.)) > .02 and s.y > 8. and randf() < dt * 9.: _grind(s.x - .6 - randf() * (long() - 2.), -.5, 6, 8. + s.y * .2)   # and the flanges, in the bends
	if s.z > 2. and s.y > .05 and s.y < 9. and randf() < dt * 14.: _grind(s.x - 1.5 - randf() * 7., -.9, 6, 8.)   # the wheels slip as it pulls away
	if s.y > 4. and seen > _next_arc:   # the shoe jumps off the live rail, now and then
		_next_arc = seen + randf_range(.7, 3.2) * (1. if s.y > 14. else 1.7); var p := world(Vector3(-1.5 if randf() < .5 else 1.5, .45, 2. + randf() * 25.), seen); Fx.sparks(g, p, Vector3.UP + way * .3, "glow2:2", 14, 13., .24, 70.); Fx.star(g, p, "glow2:2", 1.2); Sfx.play("zap", p, .7, randf_range(.8, 1.25)); if g.flashes: _arc.position = p + Vector3.UP * .8; _arc.light_energy = 7.
	if not fight: return
	if s.x > -100. and s.x < MARK - 40. and s.y > 3. and seen > _warned + 5.:
		_warned = seen; Sfx.play("bell", here); Sfx.play("coming", here, clampf(s.y / 25., .3, 1.))
		if below: g.hud.say("The 11:40 is going to stop. It says so itself" if sets.halt else ["The 11:40 does not stop here", "Stand back. It has been told about you", "This is Tuesday. Change here for nothing", "The next train is the last one, again"][int(seen / 7.) % 4])
	elif s.x >= MARK - 40.: _warned = minf(_warned, seen - 4.)
	if s.x > -16. and s.x < 20. and s.y > 9. and seen > _by + 4.: _by = seen; Sfx.play("train", here, clampf(s.y / 25., .4, 1.), clampf(.55 + s.y / 55., .7, 1.2)); for k in 5: Fx.papers(g, Arena.under_world(Vector2(u.s0 + .8 + randf() * 3., 7. - k * 3.4), u.floor + .3), way * s.y * .36 + Vector3.UP * 4., 5, 4)
	var near_stop := {}; for q in stops(): if absf(s.x - q.x) < 1.: near_stop = q
	if s.y < .05 and _was.y > .05 and driver == Net.id() and driver and near_stop and seen > _praise + 8.: _praise = seen; g.hud.say("On the mark" if absf(s.x - near_stop.x) < .35 else "Near enough for %s" % near_stop.name); Sfx.play("tag"); Fx.star(g, world(Vector3(0, 2.6, .6), seen), "gold:2", 1.6)
	var near_ := s.x > -14. and s.x < 40. and s.y > 3.
	if near_ and randf() < dt * 14. * minf(1.3, s.y / 25.): Fx.burst(g, Arena.under_world(Vector2(randf_range(u.t0, u.s1), randf_range(-u.sw, u.sw)), u.ceil - .3), "dust", 2, 1.2, .2, -1.)
	if near_ and below and randf() < dt * 10.: Fx.burst(g, Arena.under_world(Vector2(u.s0 + .15 + randf() * 1.4, randf_range(-u.sw, u.sw)), u.floor + .05), "ground2:2", 3, 1.4 + s.y * .06, .09, 1.)   # grit, dancing on the edge
	_calls(s, h, riding)
	if riding and s.y > 14. and randf() < dt * 7.: Fx.sparks(g, world(Vector3(randf_range(-1.7, 1.7), randf_range(1.6, 4.4), -3.), seen), -way, "pale:2", 2, 16. + s.y, .2, 3.)

var _called := ""
const CALLS := {mon = ["Monday. Nobody has ever got off here on purpose", "Monday already. Mind the desk"], sun = ["Sunday. Above all this", "Sunday. Change here for nothing, quietly"], sat = ["Saturday. There's nothing to do. It's wonderful", "Saturday. No hurry"], tue = ["Tuesday. This is where you came in"]}
## Somebody calls out the days, and that Friday is a day it doesn't stop at.
func _calls(s: Vector3, h: Hero, riding: bool) -> void:
	var at_ := stop_at(s.x); var id: String = at_.id if at_ and s.y < .1 else "fri" if s.x > Line.D.friday - 46. and s.x < Line.D.friday + 20. else ""
	if id == _called: return
	_called = id; if not riding or id == "" or h == null: return
	if id == "fri": game.hud.say(["Friday. We don't stop at Friday", "That was going to be Friday"][int(seen / 9.) % 2]); Sfx.play("trainhorn", world(Vector3(1.1, 3.3, .5), seen), .5, .9)
	elif CALLS.has(id): game.hud.say(CALLS[id][game.round_number % CALLS[id].size()])

# What it does to whoever is there --------------------------------------------------------------------------------

## How much higher or lower the floor is just now than it ought to be, somewhere on it.
func lift(q: Vector3) -> float: var i := clampi(int(q.z / K.gap), 0, cars.size() - 1); return _hv[i] + _pit[i] * (K.gap * (i + .5) - q.z) + _rol[i] * q.x
static func ground(q: Vector3) -> float: return FLOOR if q.z < 3.75 else HOOD if q.z < 9.62 else ROOF
## The camera of whoever rides goes over the roof, not through it.
static func over(p: Vector3) -> Vector3: var q := local(p, seen); var aside := 1. - smoothstep(1.5, 2.3, absf(q.x)); var w := aside * (1. - smoothstep(long() - .2, long() + .6, q.z)); return p + Vector3.UP * maxf(0., lerpf(lerpf(FLOOR + .25, HOOD + .4, smoothstep(3., 3.9, q.z)), ROOF + .45, smoothstep(8.8, 9.7, q.z)) - q.y) * w * smoothstep(-.5, .4, q.z)
## Shaking, and being left behind when it pulls and carried on when it brakes.
func feel(cam: Camera3D, h: Hero, dt: float) -> void:
	var riding := h != null and h.aboard; var s := state(seen); cam.fov = lerpf(cam.fov, 62. + (9. * pow(clampf(s.y / 36., 0., 1.), 1.5) if riding else 0.), 1. - exp(-dt * 3.)); _bump = maxf(0., _bump - dt * 3.4)
	if riding: cam.global_position += heading(h.position, seen) * clampf(_lag, -.75, .75) + Vector3.UP * _hv[0] * .5; cam.global_basis = Basis(rightward(h.position, seen).normalized(), _pit[0] * .45) * cam.global_basis
	var r := rumble(h.position + Vector3.UP if h else cam.global_position) * (.55 if riding else .8) + _bump * .8; _shook = lerpf(_shook, r, 1. - exp(-dt * 14.))
	if _shook > .01 and game.shaking > 0.: var t := seen; var k: float = minf(1.1, _shook) * .0105 * game.shaking; cam.global_basis = cam.global_basis * Basis.from_euler(Vector3((sin(t * 71.) + .6 * sin(t * 43. + 1.)) * k, (sin(t * 57. + 2.) + .5 * sin(t * 89.)) * k * .55, (sin(t * 64. + 4.) + .7 * sin(t * 37.)) * k * .9 + (_rol[0] * .5 if riding else 0.)))
	if _shook > .04: Hands.hum(clampf(_shook * .6, 0., .8), clampf(_shook * .95 + _judder * .3 * float(riding), 0., 1.))

# On the screen ------------------------------------------------------------------------------------------------------

func says(id: String) -> String:
	match id:
		"halt": return "{use} Don't stop the train here" if sets.halt else "{use} Stop the train here"
		"points": return "{use} Route: " + ("short. Switch to long" if sets.points else "long. Switch to short")
		"pace": return "{use} Speed: " + ["slow. Switch to normal", "normal. Switch to fast", "fast. Switch to slow"][sets.pace]
		"handle": return "{use} Take the dead man's handle" if not driver else "%s has the handle" % _name(driver)
	return "{use} Pull the chain"
func paint(on: CanvasItem, hud: Hud, h: Hero) -> void:
	var S: Vector2 = hud.view.size; var ink := Look.ink()
	if dark > 0.: var n := 18; for i in n: var f := clampf(dark * 1.7 - (i % 3) * .3, 0., 1.); on.draw_rect(Rect2(0, i * S.y / n, S.x, ceilf(S.y / n * f)), ink)
	if h == null or not game.phase in [game.PACK, game.FIGHT, game.PAY] or h.down: return
	if h.aboard: _strip(on, hud)
	if driver != h.peer:
		var c := near(h); if c.is_empty() or game.camera.is_position_behind(c.at): return
		var q: Vector2 = (game.camera.unproject_position(c.at) - Vector2(0, 22)).clamp(Vector2(90, 40), S - Vector2(90, 60)); var words := says(c.id); var w := Hands.long(words); Px.panel(on, Rect2((q - Vector2(w / 2. + 6, 5)).round(), Vector2(w + 12, 16)), ink, hud.c("gold", 2)); Hands.line(on, q.round(), words, hud.c("pale", 2), 1); on.draw_rect(Rect2((q + Vector2(-1, 11)).round(), Vector2(3, 5)), hud.c("gold", 2)); return
	var s := state(seen); var n := NOTCHES.size(); var x := roundf(S.x / 2. - n * 11.); var y := S.y - 35.
	Px.panel(on, Rect2(x - 7, y - 16, n * 22 + 14, 46), ink, hud.c("gold", 2)); Px.write(on, Vector2(S.x / 2., y - 11), SAYS[notch], hud.c("bad" if notch < 2 else "gold" if notch != 3 else "pale", 2 if notch > 1 else 1), 1, 1)
	for i in n: var r := Rect2(x + i * 22 + 1, y, 20, 7); on.draw_rect(r, hud.c("bad" if i < 3 else "pale" if i == 3 else "teal", 1 if i == notch else 0)); if i == notch: on.draw_rect(Rect2(r.position + Vector2(7, -3), Vector2(6, 13)), hud.c("gold", 2)); on.draw_rect(Rect2(r.position + Vector2(8, -2), Vector2(4, 11)), hud.c("coral", 1))
	Px.write(on, Vector2(x, y + 13), "%d km/h" % roundi(s.y * 3.6), hud.c("pale", 2), 1); var next_ := coming(s.x); var left: float = next_.left
	var stop_: String = next_.name; Px.write(on, Vector2(x + n * 22, y + 13), "%s %d m" % [stop_, roundi(left)] if absf(left) > .5 else stop_, hud.c("gold" if left > -1.5 and left < 60. else "pale", 2), 1, 2)
	if left > -6. and left < 60.: var w := n * 22.; on.draw_rect(Rect2(x, y + 24, w, 2), hud.c("dark", 2)); on.draw_rect(Rect2(x + w * .86, y + 21, 2, 8), hud.c("gold", 2)); on.draw_rect(Rect2(roundf(x + w * (.86 - .86 * left / 60.)) - 2, y + 22, 6, 6), hud.c("coral", 1))
	Hands.line(on, Vector2(S.x / 2., y - 28), "{move} Power, brake   {hit} Horn   {use} Let go", hud.c("pale", 2), 1, ink)
## The next stop from there, and how far it is.
static func coming(x: float) -> Dictionary:
	for q in stops(): if q.x > x - 1.5 and (q.x < END or side < .5): return {id = q.id, name = q.name, left = q.x - x}
	return {id = "wed", name = "Wednesday", left = CALL + lap() - x}
## The week from end to end over the picture, for whoever rides: where it is, where it's going, and which way.
func _strip(on: CanvasItem, hud: Hud) -> void:
	var s := state(seen); if s.x == INF: return
	var S: Vector2 = hud.view.size; var w := 216.; var x0 := roundf(S.x / 2. - w / 2.); var y := 50.; var all_ := stops().map(func(q): return [q.x, q.name.left(3).to_upper(), sets[q.key] == 1]); if side < .5: all_.append([Line.D.friday, "FRI", false])
	var f := func(x: float) -> float: return x0 + _along(x) * w
	Px.panel(on, Rect2(x0 - 14, y - 9, w + 28, 27), Look.ink(), hud.c("gold", 2)); on.draw_rect(Rect2(x0, y, w, 2), hud.c("pale", 0)); if side > .5: on.draw_rect(Rect2(f.call(END), y - 1, x0 + w - f.call(END), 4), Look.ink())
	for q in all_: var p := Vector2(f.call(q[0]), y + 1).round(); on.draw_circle(p, 3., hud.c("bad" if q[2] else "gold" if q[1] != "FRI" else "pale", 1 if q[1] != "FRI" else 0)); Px.write(on, p + Vector2(0, 6), q[1], hud.c("pale", 2), 1, 1)
	var p := Vector2(f.call(s.x), y + 1).round(); on.draw_colored_polygon(PackedVector2Array([p + Vector2(5, 0), p + Vector2(-4, -5), p + Vector2(-4, 5)]), hud.c("coral", 1))
## So far round, from 0 to 1, with the days about as far apart as a week likes to have them.
static func _along(x: float) -> float:
	var t := [[START, 0.], [CALL, .06], [MARK, .22], [Line.D.stops[0].x, .38], [Line.D.stops[1].x, .56], [Line.D.stops[2].x, .74], [Line.D.friday, .88], [START + LOOP + Line.LONG, 1.]]; return Arena.along(t, x)
