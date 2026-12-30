class_name Line
extends Node3D
## The high line, and the days along it. The 11:40 runs backwards through the week: Wednesday, Tuesday, Monday in the rock behind the office, Sunday on an arch over the yard, Saturday on a pier in
## the sky, and Friday, where it doesn't stop. Everything comes from line.json, which tools/make_line.py writes: where the track is, metre by metre, the stations, and what there is to take hold of.
## What is here is the track as arithmetic, the stations as places luggage can find its way to, and the few things each day has to offer. How the train goes is train.gd's.

static var D: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://line.json"))
static var LONG: float = D.length                 # of the new part, from where the tunnel ends to where the train comes out of the fog
static var _path := PackedVector3Array()          # (u, w, how high the rails are), every step
static var _lean := PackedFloat32Array()
static var it: Line
const STUN := 2.2
const PAY := 6

var game: Node
var arena: Arena
var model: Node3D
var _call := {}            # what to pull at each stop: {n, a, v}
var _bell: Node3D
var _bell_a := 0.
var _bell_v := 0.
var _bell_at := -99.
var _float: Node3D
var _float_home := Vector3.ZERO
var _string: MeshInstance3D
var _paid := -1
var _cast := {}            # fishing: {t, bite, at}
var _caught := {}          # round -> how many
var _rng := RandomNumberGenerator.new()

# The track ------------------------------------------------------------------------------------

static func _read() -> void:
	if not _path.is_empty(): return
	for p in D.path: _path.append(Vector3(p[0], p[1], p[2]))
	for l in D.lean: _lean.append(l)
## Where the rails are, so far along the line: as (u, w, height). Up to K.end it's the old line, dead straight, and after that the high one.
static func spot(x: float) -> Vector3:
	var K: Dictionary = Train.K
	if x <= K.end: return Vector3(K.u + Train._bend(x), -x, Arena.u.bed + K.rail)
	_read(); var f: float = (x - K.end) / D.step; var i := clampi(int(f), 0, _path.size() - 2); return _path[i].lerp(_path[i + 1], f - i)
static func lean(x: float) -> float:
	if x <= Train.K.end: return 0.
	_read(); var f: float = (x - Train.K.end) / D.step; var i := clampi(int(f), 0, _lean.size() - 2); return lerpf(_lean[i], _lean[i + 1], f - i)
static func place(x: float) -> Vector3: var s := spot(x); return Arena.under_world(Vector2(s.x, s.y), s.z)
## How sharply it turns there: to the right is more than nothing.
static func bent(x: float) -> float:
	if x <= Train.K.end + 1.: return 0.
	var a := spot(x - 3.); var b := spot(x); var c := spot(x + 3.); return angle_difference(atan2(b.y - a.y, b.x - a.x), atan2(c.y - b.y, c.x - b.x)) / 3.

# The stations, as somewhere to be ----------------------------------------------------------------------

## They come last of all the zones, after Thursday.
static func zone(id: String) -> int:
	for i in D.zones.size(): if D.zones[i].id == id: return Arena.THU + 1 + i
	return -1
static func _z(z: int) -> Dictionary: return D.zones[z - Arena.THU - 1]
static func inside(z: int, p: Vector3, m := 0.) -> bool: var l := Arena.under_local(p); return _z(z).rects.any(func(r): return l.x > r[0] - m and l.x < r[1] + m and l.y > r[2] - m and l.y < r[3] + m)
static func top(z: int) -> float: return _z(z).y
## The highest of them that's not above the feet, or -1.
static func under(p: Vector3, step: float) -> int:
	if p.z < 0. and p.z > -50. and p.y < 0.: return -1
	var best := -1; for i in int(D.zones.size()): var z: int = Arena.THU + 1 + i; if D.zones[i].y <= p.y + step and (best < 0 or D.zones[i].y > top(best)) and inside(z, p): best = z
	return best
static func nearest(z: int, p: Vector3, m := .7) -> Vector3:
	var l := Arena.under_local(p); var best := Vector2.ZERO; var far := INF
	for r in _z(z).rects:
		var k: float = minf(m, minf(r[1] - r[0], r[3] - r[2]) * .45); var q := Vector2(clampf(l.x, r[0] + k, r[1] - k), clampf(l.y, r[2] + k, r[3] - k)); if q.distance_to(l) < far: far = q.distance_to(l); best = q
	return Arena.under_world(best, top(z))
static func centre(z: int) -> Vector3: var r: Array = _z(z).rects[0]; return Arena.under_world(Vector2((r[0] + r[1]) / 2., (r[2] + r[3]) / 2.), top(z))
## Up from the track on to Monday, and down from the others wherever it is that's under them.
static func linked(a: int, b: int) -> bool:
	var M := zone("MON"); var S := zone("SUN"); var A := zone("SAT")
	return [a, b] in [[Arena.TRACK, M], [M, Arena.TRACK], [S, 0], [A, Arena.TOWN]]
## Where to come down from up there: clear of the edge, and not on the hall's roof.
static func down(z: int, next: int, p: Vector3) -> Vector3:
	if z != zone("SUN") or next != 0: return Arena.nearest(next, p, .9)
	var l := Arena.under_local(p); l.x = clampf(l.x, -8., 7.6); if absf(l.x) < 4.6: l.x = 4.6 if l.x > 0. else -4.6
	return Arena.nearest(0, Arena.under_world(Vector2(l.x, 2.8), 0.), .9)
## The large don't fit into a trunk. They jump.
static func linked_big(a: int, b: int) -> bool: return linked(a, b) or [a, b] in [[1, zone("SUN")], [Arena.TOWN, zone("SAT")]]
static func in_monday(p: Vector3, m := 0.) -> bool: return p.y < -.9 and p.y > -8.5 and p.z < -50. and inside(zone("MON"), p, m)
## Its walls, for what walks by arithmetic: out of the platform's side or the back of it, but not back through the wall.
static func push(p: Vector3, r: float) -> Vector3: var l := Arena.under_local(p); var q: Array = D.zones[0].rects[0]; return Arena.under_world(Vector2(clampf(l.x, Arena.u.t0 + r, q[1] - r), clampf(l.y, q[2] + r, q[3] - r)), p.y)
static func extend() -> void:
	if Arena.data.has("line"): return
	Arena.data.line = true; _read(); var first: int = Arena.data.doors.size(); var v := func(p: Vector3) -> Array: return [p.x, p.y, p.z]
	for m in D.movers: var o := Arena.under_world(Vector2(m.u, m.w), 0.); Arena.data.movers.append({a = [o.x, m.lo, o.z], b = [o.x, m.hi, o.z], yaw = Arena.u.yaw, hx = m.hx, hz = m.hz, period = m.period, phase = m.phase, town = true})
	for i in D.trunks.size(): var t: Dictionary = D.trunks[i]; Arena.data.doors.append({name = t.name, pair = first + (i ^ 1), trunk = t.trunk, zone = t.zone, at = v.call(Arena.under_world(Vector2(t.at[0], t.at[1]), t.at[2])), out = v.call(Arena.under_world(Vector2(t.out[0], t.out[1]), 0.)), up = [0., 1., 0.], w = 1., h = 2.5, lip = .12})

# Building it ----------------------------------------------------------------------------------------

func setup(a: Arena, body: Node3D, see: Node3D) -> void:
	it = self; arena = a; game = a.get_parent(); model = load("res://models/line.glb").instantiate(); Look.dress(model, false); add_child(model); _rng.randomize()
	var part := func(n: String) -> Node3D:
		var q: Node3D = model.find_child(n, true, false); q.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		return q
	for s in D.stops: _call[s.id] = {n = part.call("Call_" + s.id), a = 0., v = 0.}
	_bell = part.call("Bell"); _float = part.call("Float"); _float_home = _float.position
	for l in D.lamps: var o := OmniLight3D.new(); o.position = Arena.under_world(Vector2(l[0], l[1]), l[2]); o.light_color = Color(0, 1, 0); o.light_energy = l[4]; o.omni_range = l[3]; o.omni_attenuation = 1.1; add_child(o)
	for s in D.solids: a._box(see if s[6] else body, s[0], s[1], s[2], s[3], s[4], s[5])
	# The deck of the track, so that whoever misses the platform comes down on that
	for i in range(0, _path.size() - 1, 4):
		var j := mini(i + 4, _path.size() - 1); var p := _path[i]; var q := _path[j]; if absf(p.x - Train.K.u) < .05 and p.y > 0.: break
		var pts := PackedVector3Array(); var f := Vector2(q.x - p.x, q.y - p.y).normalized(); var r := Vector2(-f.y, f.x)
		for e in [[p, _lean[i]], [q, _lean[j]]]: for k in [-1.8, 1.8]: for h in [-.12, -1.1]: var l: Vector2 = Vector2(e[0].x, e[0].y) + r * k; pts.append(Arena.under_world(l, e[0].z + h - tan(e[1]) * k))
		var c := CollisionShape3D.new(); var s := ConvexPolygonShape3D.new(); s.points = pts; c.shape = s; body.add_child(c)
	var y: float = Arena.u.bed; a._box(body, Arena.u.t0 - .4, Arena.u.s0 + .4, -Train.K.end - 1., -Train.K.tube, y - .6, y)
	_string = MeshInstance3D.new(); var m := BoxMesh.new(); m.size = Vector3(.035, 1., .035); _string.mesh = m; _string.material_override = Look.world("pale"); _string.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _string.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_string)
static func tidy() -> void: it = null; _path.clear(); _lean.clear()

# What there is to do ------------------------------------------------------------------------------------

static func thing(n: String) -> Vector3: var q: Array = D.things[n]; return Arena.under_world(Vector2(q[0], q[1]), q[2])
static func post(id: String) -> Vector3:
	for s in D.stops: if s.id == id: return Arena.under_world(Vector2(s.flag[0], s.flag[1]), s.flag[2])
	return Vector3.INF
## What somebody has within reach: a flag, the bell, the clock or the rod.
func at(h: Hero) -> String:
	if h == null or h.down or h.aboard: return ""
	for s in D.stops: if h.position.distance_to(post(s.id)) < 1.6: return s.id
	for n in ["bell", "clock", "rod"]: if h.position.distance_to(thing(n)) < 1.7: return n
	return ""
func use(h: Hero) -> bool:
	var w := at(h)
	match w:
		"": return false
		"bell": arena.train.ask("bell", 0)
		"clock":
			var n: int = game.round_number; Sfx.play("relay", thing("clock"), 1., .8); Sfx.play("slam", thing("clock"), .4, 1.8)
			if _paid == n: game.hud.say("You're already in. That was the easy part")
			else: _paid = n; game.pack.gold += PAY; game.hud.call_out("+%d gold" % PAY, "gold"); Sfx.play("coin", thing("clock")); game.hud.say(["You've punched in. Somebody has been paid for it, and it's you", "Nine o'clock. It's always nine o'clock", "A week's wages. It was a short week"][n % 3])
		"rod": _fish()
		_: arena.train.ask("call_" + w, 0 if Train.sets.get("call_" + w, 0) else 1)
	return true
## Everybody hears it, and what has come for the bags stands still for a moment.
func ring(_by: int) -> void:
	_bell_v += 7.; _bell_at = Net.now(); var p := _bell.global_position; Sfx.play("toll", p, 1., 1.5); get_tree().create_timer(.9, false).timeout.connect(func(): Sfx.play("toll", p, .7, 1.5)); Fx.ring(game, thing("bell") + Vector3.UP * .2, 9., "gold:2", .7); Arena.blast(p, 14., 9.)
	var h: Hero = game.me(); if h and h.position.distance_to(p) < 60.: game.hud.say("Sunday. Everything stops, out of habit")
	if Net.is_host(): for m in game.monsters.values(): if m.alive() and Vector2(m.position.x - p.x, m.position.z - p.z).length() < 34. and m.position.y > -2.: m.blow(0., Vector3.ZERO, 0., 0., STUN * (.5 if m.boss() else 1.), _by)
static func rung() -> bool: return it != null and Net.now() < it._bell_at + 25.
## Off the end of the pier. Wait for it, and then don't.
func _fish() -> void:
	var t := Net.clock()
	if _cast.is_empty(): _cast = {t = t, bite = t + _rng.randf_range(2.6, 7.), out = 0.}; Sfx.play("swing", thing("tip"), .7, .7); return
	var late: float = t - _cast.bite; _cast = {}
	if late < 0.: game.hud.say("Too soon. Something down there laughed"); Sfx.play("nope", thing("tip"), .7); return
	if late > .95: game.hud.say("Too late. It has kept the worm, with thanks"); Sfx.play("nope", thing("tip"), .7); return
	var n: int = game.round_number; var had: int = _caught.get(n, 0); _caught[n] = had + 1; var p := thing("tip"); Sfx.play("tag", p); Fx.star(game, p, "gold:2", 1.4); var what := _rng.randi() % 4 if had < 3 else 3
	match what:
		0: game.pack.gold += 5; game.hud.call_out("+5 gold", "gold"); game.hud.say("A purse, with somebody's name in it. It isn't yours. Five gold"); Sfx.play("coin", p)
		1: var h: Hero = game.me(); h.heal(h.top_hp * .4); game.hud.say("A sandwich, still wrapped. The fog keeps things fresh"); Sfx.play("heal", null, .8)
		2: h_boon()
		_: game.hud.say(["A left shoe. You've caught its other half before", "A timetable. It says you should be at work", "Weed, and a very small umbrella"][n % 3]); Fx.papers(game, p, Vector3.UP * 3., 5, 4)
func h_boon() -> void: var h: Hero = game.me(); h.boons[0] = maxf(h.boons[0], 14.); game.hud.say("A pair of running shoes, nearly new. They fit"); Sfx.play("rise", null, .7)

func _process(dt: float) -> void:
	visible = not arena.wood.here; if not visible: return
	for id in _call: var c: Dictionary = _call[id]; var to := -1.15 if Train.sets.get("call_" + id, 0) else 0.; for i in 3: c.v += ((to - c.a) * 110. - c.v * 6.) * minf(dt, .05) / 3.; c.a += c.v * minf(dt, .05) / 3.
	for s in D.stops: var c: Dictionary = _call[s.id]; var a := deg_to_rad(-90. if s.id == "mon" else 0.); c.n.basis = Basis(Arena.under_world(Vector2(sin(a), cos(a)), 0.).normalized(), c.a)
	for i in 3: _bell_v += (-_bell_a * 14. - _bell_v * .7) * minf(dt, .05) / 3.; _bell_a += _bell_v * minf(dt, .05) / 3.
	_bell.basis = Basis(Arena.under_world(Vector2(1, 0), 0.).normalized(), clampf(_bell_a, -1.1, 1.1))
	# The float goes down into the fog, and under when something has it
	var t := Net.clock(); var down := 0.; var h: Hero = game.me()
	if not _cast.is_empty():
		_cast.out = minf(1., _cast.out + dt * 1.6); down = 15. * smoothstep(0., 1., _cast.out) + .16 * sin(t * 1.7); var late: float = t - _cast.bite
		if late > 0. and late < .95: down += 1.1 + .25 * sin(t * 40.); if late - dt <= 0.: Sfx.play("tag", thing("rod"), .9, 1.4); Hands.buzz(.5, .7, .25); Fx.burst(game, _float_home + Vector3.DOWN * 15., "pale:2", 8, 4., .3)
		if late > 2.6 or h == null or at(h) != "rod": _cast = {}
	_float.position = _float.position.lerp(_float_home + Vector3.DOWN * down, 1. - exp(-dt * 14.)); var tip := thing("tip"); var long := maxf(.05, tip.y - _float.position.y); _string.position = Vector3(tip.x, tip.y - long / 2., tip.z); _string.scale.y = long
func says(w: String) -> String:
	match w:
		"bell": return "{use} Ring the bell" if not rung() else "It's still humming. Give it a moment"
		"clock": return "{use} Punch in"
		"rod": return "{use} Cast a line" if _cast.is_empty() else "{use} NOW!" if Net.clock() > _cast.bite else "{use} Wait for it..."
	return "{use} Let it go by" if Train.sets.get("call_" + w, 0) else "{use} Flag down the train"
func paint(on: CanvasItem, hud: Hud, h: Hero) -> void:
	if not game.phase in [game.PACK, game.FIGHT, game.PAY]: return
	var w := at(h); if w == "": return
	var words := says(w); var S: Vector2 = hud.view.size; var hot: bool = w == "rod" and not _cast.is_empty() and Net.clock() > _cast.bite; var q := Vector2(S.x / 2., S.y - 62).round(); var n := Hands.long(words); Px.panel(on, Rect2((q - Vector2(n / 2. + 6, 5)).round(), Vector2(n + 12, 16)), Look.ink(), hud.c("bad" if hot else "gold", 1 if hot else 2)); Hands.line(on, q, words, hud.c("pale", 2), 1)
