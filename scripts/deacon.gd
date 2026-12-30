class_name Deacon
extends Node3D
## DEACON POSSUM'S PIZZA JUBILEE, behind the dead end in Thursday: a band made of rubber, tables laid for somebody's party, and machines to play. The luggage doesn't bother whoever plays; it comes and watches.
## THE UNPOUCHABLES (roo.gd, tube.gd) is for up to four and is worked out by whoever hosts the game. The others are for one at a time, each on the copy of whoever stands at them, and the rest only see that it's taken.
## Where everything is comes from deacon.json, which tools/make_deacon.py writes.

static var D: Dictionary = _all()
static var it: Deacon
const NAMES := {roo = "Play The Unpouchables", mole = "Play Mind the Moles", ski = "Play Ski Ball", pilgrim = "Play Pilgrim's Progress", claw = "Play The Rapture", band = "Make a joyful noise", shop = "See what tickets are good for"}
const PRIZES := [["PIZZA", 12, "A slice. It's been under that lamp since 1961"], ["GOLD", 30, "Ten gold. The clerk counts it twice, in gloves"], ["GRACE", 40, "All of you, as good as new, and quicker with it"], ["HAT", 60, "Somebody's birthday. Yours, now"]]
const SHOW := 18.
var game: Node
var arena: Arena
var model: Node3D
var tickets := 0
var playing := -1          # which of the machines I'm at
var taken := {}            # machine -> whoever else is at it
var on: Machine            # what I play, but for the big one
var progress: Progress
var upper: Upper
var loft: Loft
var roo := Roo.new()       # the real thing, on the host's copy
var tube: Tube
var move := Vector2.ZERO
var slow := 1.              # an instrument may want the mouse finer, or coarser
var point := Vector2.ZERO  # where the mouse has got to, from -1 to 1
var by_mouse := false
var _glass: SubViewport
var _screen: MeshInstance3D
var _demo := Roo.new()
var _news := {}            # the last picture of the big one that came from the host
var _presses := [0, 0, 0]
var _heard := {}           # peer -> how often they'd pressed when last heard of
var _sent := 0.
var _tick := 0
var _since := 0.           # how long I've been at it
var _from := Transform3D()
var _show := -1.
var fourth: Fourth
var _parts := {}
var _band := {}            # name -> {head, jaw, lids, armL, armR, body, look, next}
var _sheet: Node3D
var _sheet_home := Vector3.ZERO
var _pit: Node3D
var _clerk: Node3D
var _flaps := []
var _flap := 0.
var _chase := []
var _shelf := 0
var _bought := {}
var _told := {}
var _seen_for := 0.
var _lights := []
var _rng := RandomNumberGenerator.new()

## This room and the one behind it, whose machines come after the ones in here (upper.gd).
static func _all() -> Dictionary:
	var a: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://deacon.json")); var b: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://upper.json")); var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://loft.json")); for q in [b, c]: a.cabs.append_array(q.cabs); a.lamps.append_array(q.lamps)
	return a
static func index(id: String) -> int: return D.cabs.find_custom(func(c): return c.id == id)
static func at3(u: float, w: float, y: float) -> Vector3: return Arena.under_world(Vector2(u, w), y)
static func v3(a: Array) -> Vector3: return at3(a[0], a[1], a[2])
## Under its roof.
static func inside(p: Vector3, more := 0.) -> bool:
	if p.y <= D.floor - 1. or p.y >= D.ceil: return false
	var l := Arena.under_local(p); return [D.den, D.loft].any(func(r): return l.x > r[0] - more and l.x < r[1] + more and l.y > r[2] - more and l.y < r[3] + more)
## Which room: 0 for none, 1 the first, 2 the Upper Room, 3 the Choir Loft. Each has a door to the one before it, and to no other.
static func room_of(p: Vector3) -> int:
	if not inside(p): return 0
	var l := Arena.under_local(p); return 3 if l.x > D.loft[0] - .3 and l.y > D.loft[2] - .3 else 2 if l.y > D.door[2] else 1
static func wears() -> bool: return it != null and it.game.me() != null and inside(it.game.me().position) and it.game.phase in [it.game.PACK, it.game.FIGHT, it.game.PAY]
static func tidy() -> void: it = null
## The way in and out for what flies, which would sit on the roof otherwise: by the door, like everybody else.
static func fly(p: Vector3, there: Vector3) -> Vector3:
	var a := room_of(p); var b := room_of(there); if a == b: return there
	var on := a if b > a else a - 1; var door: Array = [[D.den[1], 64.5, 1., 0.], [D.door[0], D.door[2], 0., -1.], [D.loft_door[2], D.loft_door[0], -1., 0.]][on]; var q := Arena.under_local(p) - Vector2(door[0], door[1]); var out := Vector2(door[2], door[3])   # out: the way back, through the door between room on and the next
	var through_ := absf(q.dot(out.orthogonal())) < .9 and absf(q.dot(out)) < 3.; var goal := Vector2(door[0], door[1]) + out * ((-2.6 if through_ else 2.) if b > a else (2.6 if through_ else -2.)); return at3(goal.x, goal.y, D.floor + 1.45)
## Whether most of those who are in Thursday are in here, since the luggage comes out where they are.
static func crowded() -> bool:
	if it == null: return false
	var n := 0; var all_ := 0
	for h in it.game.heroes.values(): if not h.down and Town.side_at(h.position) == 2: all_ += 1; n += int(inside(h.position, 9.))
	return n * 2 > all_

func setup(a: Arena) -> void:
	it = self; arena = a; game = a.get_parent(); model = load("res://models/deacon.glb").instantiate(); Look.dress(model, false); add_child(model); _rng.randomize()
	var part := func(n: String) -> Node3D:
		var q: Node3D = model.find_child(n, true, false); if q: q.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		return q
	for n in ["Mallet", "Intruder", "Claw", "Sheet", "PitEyes", "Clerk"]: _parts[n] = part.call(n)
	for i in 9: _parts["Mole_%d" % i] = part.call("Mole_%d" % i); _parts["Prize_%d" % i] = part.call("Prize_%d" % i)
	for i in 3: _parts["Finger_%d" % i] = part.call("Finger_%d" % i); _chase.append(part.call("Chase_%d" % i))
	for i in 2: _flaps.append(part.call("Flap_%d" % i))
	for n in _parts: _parts[n].set_meta("home", _parts[n].transform)
	for b in D.band: var q := {look = 0., nod = 0., next = _rng.randf_range(1., 3.), to = 0., blink = 2.}; for k in ["body", "head", "jaw", "lids", "armL", "armR"]: q[k] = part.call("An_%s_%s" % [b, k]); q[k].set_meta("home", q[k].transform); _band[b] = q
	fourth = Fourth.new(); add_child(fourth); fourth.setup(self); _sheet = _parts.Sheet; _sheet_home = _sheet.position; _pit = _parts.PitEyes; _clerk = _parts.Clerk; _parts.Mallet.visible = false; _parts.Intruder.visible = false
	for l in D.lamps: var o := OmniLight3D.new(); o.position = v3([l[0], l[1], l[2]]); o.light_color = Color(0, 1, 0); o.light_energy = l[4]; o.omni_range = l[3]; o.omni_attenuation = .9; add_child(o); _lights.append(o)
	# The big machine's screen
	_glass = SubViewport.new(); _glass.size = Vector2i(320, 200); _glass.render_target_update_mode = SubViewport.UPDATE_DISABLED; _glass.disable_3d = true; _glass.msaa_2d = Viewport.MSAA_DISABLED; add_child(_glass); tube = Tube.new(); _glass.add_child(tube)
	var c := cab("roo"); var up := Vector3.UP.rotated(Arena.under_world(Vector2(1, 0), 0.).normalized(), -deg_to_rad(c.tilt)); var right := Arena.under_world(Vector2(1, 0), 0.).normalized(); var q := QuadMesh.new(); q.size = Vector2(c.size[0], c.size[1]); _screen = MeshInstance3D.new(); _screen.mesh = q; var m := ShaderMaterial.new(); m.shader = load("res://shaders/tv.gdshader"); m.render_priority = -10; m.set_shader_parameter("view", _glass.get_texture()); _screen.material_override = m; _screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _screen.transform = Transform3D(Basis(right, up, right.cross(up)), v3(c.screen)); add_child(_screen)
	_demo._rng.seed = 7; progress = Progress.new(); add_child(progress); progress.setup(self); upper = Upper.new(); add_child(upper); upper.setup(self); loft = Loft.new(); add_child(loft); loft.setup(self)
## Whether anybody is at that one, here or elsewhere.
func at_it(id: String) -> bool: return playing >= 0 and D.cabs[playing].id == id or taken.keys().any(func(i): return D.cabs[i].id == id)
static func cab(id: String) -> Dictionary:
	for c in D.cabs: if c.id == id: return c
	return {}
func sound(n: String, id: String, volume := .8, pitch := 1.) -> void: var c := cab(id); Sfx.play(n, at3(c.at[0], c.at[1], D.floor + 1.2), volume, pitch)

# Coming up to one and going away again ---------------------------------------------------------------------------------

func near(h: Hero) -> int:
	if h == null or h.down or h.aboard or not inside(h.position): return -1
	var l := Arena.under_local(h.position); var best := -1; var far := 1.5
	for i in D.cabs.size():
		var c: Dictionary = D.cabs[i]; var d := Vector2(absf(l.x - c.at[0]), absf(l.y - c.at[1])); if c.id == "roo": d.x = maxf(0., d.x - 1.3)
		if c.id == "ski": d.y = maxf(0., d.y - .75)
		if d.length() < far: far = d.length(); best = i
	return best
func use(h: Hero) -> bool:
	if playing >= 0: leave(); return true
	var i := near(h); if i < 0: return false
	var id: String = D.cabs[i].id
	if id == "band":
		if _show < 0.: game.did("band", 0, 0); band()
		return true
	if taken.has(i) and id != "roo" and id != "shop": game.hud.say("Somebody's on it. You could watch"); Sfx.play("nope", null, .6); return true
	start(i); return true
func start(i: int) -> void:
	var h: Hero = game.me(); var c: Dictionary = D.cabs[i]; playing = i; h.playing = i; _since = 0.; point = Vector2.ZERO; by_mouse = false; move = Vector2.ZERO; _from = game.camera.global_transform; h.velocity = Vector3.ZERO; h.get_up(); game.did("play", i + 1, 0); Sfx.play("roo_coin", null, .6)
	var l := Vector2(c.at[0], c.at[1]); var p := Arena.under_local(h.position)
	match c.id:
		"roo": l.x = clampf(p.x, l.x - 1.3, l.x + 1.3); _presses = [0, 0, 0]; game.fun_ask("join", 0)
		"mole": on = Moles.new(self, c)
		"ski":
			for q in c.lanes: if absf(q - p.y) < absf(l.y - p.y): l.y = q
			on = Ski.new(self, c, l.y)
		"claw": on = Claws.new(self, c)
		"pilgrim": on = Pilgrim.new(self, c)
		"shop": on = Shop.new(self, c)
		_: on = upper.stalls[c.id] if upper.stalls.has(c.id) else loft.stalls[c.id]; on.begin()
	h.position = at3(l.x, l.y, D.floor + .04); h.reset_physics_interpolation(); var d := Arena.under_world(Vector2(c.look[0], c.look[1]), 0.); h.look = atan2(-d.x, -d.z); h.yaw = h.look; game.yaw = h.look; game.pitch = -.1
	if c.id == "roo": game._tune()
func leave() -> void:
	if playing < 0: return
	var id: String = D.cabs[playing].id; var h: Hero = game.me(); if on: on.ends(); on = null
	if id == "roo": game.fun_ask("leave", 0)
	playing = -1; if h: h.playing = -1; h._safe = maxf(h._safe, 1.6)   # a moment to look round
	game.did("play", 0, 0); if game.phase != game.MENU: game._tune()
func win(n: int, why := "") -> void:
	if n <= 0: return
	tickets += n; Sfx.play("tickets", null, .7); game.hud.call_out("+%d tickets" % n, "gold"); if why != "": game.hud.say(why)
## Keys and buttons, while I'm at one.
func press(e: InputEvent) -> void:
	if e is InputEventMouseMotion: point = (point + e.screen_relative * .006 * game.sensitivity * slow).clamp(Vector2(-1, -1), Vector2(1, 1)); by_mouse = by_mouse or e.screen_relative.length() > 1.5; return
	if on is Loft.Instrument:   # F and E are notes there, so only Esc is the way out
		if Hands.hit(e, "pause"): leave()
		elif _since > .35 or not e.is_pressed(): on.key(e)
		return
	if Hands.hit(e, "use") or Hands.hit(e, "pause"): leave(); return
	if _since < .35: return
	if on:
		if Hands.hit(e, "hit") or Hands.hit(e, "jump"): on.hit()
		return
	for i in 3: if Hands.hit(e, ["hit", "jump", "shield"][i]) or i == 2 and Hands.hit(e, "dash"): tap(i)
func tap(i: int) -> void: _presses[i] = (_presses[i] + 1) % 256

# The big machine ----------------------------------------------------------------------------------------

## On the host: what somebody wants of it, and which way they push.
func asked(p: int, what: String, _n: int) -> void:
	match what:
		"join": var h: Hero = game.heroes.get(p); if h and h.position.distance_to(at3(cab("roo").at[0], cab("roo").at[1], D.floor)) < 8.: _heard.erase(p); roo.join(p)
		"leave": _pay(p); roo.leave(p)
func _pay(p: int) -> void: if roo.pals.has(p): game.fun_tell(p, "won", mini(120, ceili(int(roo.pals[p].score) / 220.) + (40 if roo.mode == Roo.END else 0)))
func pushed(p: int, d: PackedByteArray) -> void:
	if d.size() != 5: return
	var m := Vector2((d[0] - 100) / 100., (d[1] - 100) / 100.); var was: Array = _heard.get(p, [d[2], d[3], d[4]]); _heard[p] = [d[2], d[3], d[4]]; roo.press(p, m, d[2] != was[0], d[3] != was[1], d[4] != was[2])
func pictured(d: PackedByteArray) -> void: var b := StreamPeerBuffer.new(); b.data_array = d; _news = Roo.read(b); _noises(_news.noise)
func _noises(all_: Array) -> void: for n in all_: if n >= 0 and n < Roo.NOISES.size(): sound(Roo.NOISES[n], "roo", .75)
func _physics_process(dt: float) -> void:
	if Net.is_host() and not roo.pals.is_empty():
		for p in roo.pals.keys(): var h: Hero = game.heroes.get(p); if h == null or h.playing < 0 or D.cabs[h.playing].id != "roo": if roo.pals[p].idle > .5: roo.leave(p)
		roo.step(dt); _tick += 1
		if _tick % 4 == 0:
			var b := StreamPeerBuffer.new(); roo.write(b); _noises(roo.noise); roo.noise.clear(); b.seek(0); _news = Roo.read(b)
			for p in game.heroes: if p != Net.id() and inside(game.heroes[p].position, 12.): game.fun_picture(p, b.data_array)
	elif Net.is_host() and not _news.is_empty(): _news = {}
	if playing >= 0 and D.cabs[playing].id == "roo":
		_sent += dt; if _sent > .045: _sent = 0.; var d := PackedByteArray([int(clampf(move.x, -1., 1.) * 100.) + 100, int(clampf(move.y, -1., 1.) * 100.) + 100, _presses[0], _presses[1], _presses[2]]); game.fun_push(d)

# The others -------------------------------------------------------------------------------------------------

## What they have in common: a time to play, a score, and somewhere to look from.
class Machine:
	var d: Deacon
	var c: Dictionary
	var t := 0.
	var score := 0
	var over := false
	var ended := 0.
	func _init(d_: Deacon, c_: Dictionary) -> void: d = d_; c = c_
	func step(_dt: float) -> void: pass
	func hit() -> void: pass
	func ends() -> void: pass
	func eye() -> Transform3D: return Transform3D()
	func wide() -> float: return 62.
	func paint(_on: CanvasItem, _hud: Hud) -> void: pass
	func _look(from: Vector3, to: Vector3) -> Transform3D: return Transform3D(Basis.looking_at(to - from, Vector3.UP), from)
	func _head(on: CanvasItem, hud: Hud, left: String, right: String, below: String) -> void:
		var S: Vector2 = hud.view.size; Px.panel(on, Rect2(S.x / 2. - 84, 34, 168, 17), Look.ink(), hud.c("gold", 2)); Px.write(on, Vector2(S.x / 2. - 78, 39), left, hud.c("pale", 2)); Px.write(on, Vector2(S.x / 2. + 78, 39), right, hud.c("gold", 2), 1, 2); Hands.line(on, Vector2(S.x / 2., S.y - 22), below, hud.c("pale", 2), 1, Look.ink())
## Nine holes, and whoever looks out of one. The way you push is the hole you mean.
class Moles extends Machine:
	const LONG := 40.
	var up := []; var at := 4; var swing := 9.; var chain := 0; var most := 0; var next := 1.; var got := 0; var quiet := 0.; var hits := 0
	func _init(d_: Deacon, c_: Dictionary) -> void:
		super(d_, c_); for i in 9: up.append({h = 0., on = 0., who = 0, hit = 9.})
		d._parts.Mallet.visible = true
	func hole(i: int) -> Vector3: return Deacon.v3(c.holes[i])
	func axis() -> Vector3: return Arena.under_world(Vector2(c.up[0], c.up[1]), c.up[2])
	func step(dt: float) -> void:
		t += dt; swing += dt; quiet -= dt; var left := LONG - t
		var p := d.point if d.by_mouse and d.move.length() < .3 else d.move; var x := int(signf(p.x)) if absf(p.x) > .35 else 0; var y := int(signf(p.y)) if absf(p.y) > .35 else 0; at = (y + 1) * 3 + x + 1
		if left > 0.:
			next -= dt
			if next <= 0.:
				var hard := clampf(t / LONG, 0., 1.); next = lerpf(.95, .34, hard) * d._rng.randf_range(.7, 1.2); var free := range(9).filter(func(i): return up[i].on <= 0. and up[i].h < .02)
				if not free.is_empty(): var q: Dictionary = up[free[d._rng.randi() % free.size()]]; q.who = int(t > 9. and d._rng.randf() < .13 and not up.any(func(o): return o.who == 1 and o.on > 0.)); q.on = lerpf(1.35, .7, hard) * (1.25 if q.who else 1.); q.hit = 9.; d.sound("mole_up" if not q.who else "servo", "mole", .5, d._rng.randf_range(.85, 1.2))
		elif not over: over = true; Sfx.play("roo_clear", null, .6); var n := score / 20; d.win(n, "%d moles. They'll be in again tomorrow" % hits)
		if over: ended += dt; if ended > 3.5: d.leave.call_deferred()
		for i in 9:
			var q: Dictionary = up[i]; q.on -= dt; q.hit += dt; var to := 1. if q.on > 0. and q.hit > .5 else 0.; q.h = move_toward(q.h, to, dt * (7. if to else 5.)); if q.hit < .5: q.h = maxf(0., 1. - q.hit * 5.); q.on = 0.
			var m: Node3D = d._parts["Mole_%d" % i]; var lift: float = (q.h * .34 - .33) + .012 * sin(t * 9. + i) * q.h; m.visible = q.h > .02 and not q.who; m.position = hole(i) + axis() * lift; m.scale = Vector3(1. + .35 * float(q.hit < .16), 1. - .4 * float(q.hit < .16), 1. + .2 * float(q.hit < .16))
			if q.who: var o: Node3D = d._parts.Intruder; o.visible = q.h > .02; o.position = hole(i) + axis() * (q.h * .36 - .34)
		var goal := hole(at) + (axis() * .5 + Arena.under_world(Vector2(.1, -.24), 0.) if swing > .16 else axis() * .16); var tilt := -.9 if swing > .16 else .15; var mal: Node3D = d._parts.Mallet; mal.position = mal.position.lerp(goal, 1. - exp(-dt * (26. if swing > .16 else 60.))); mal.basis = Basis(Arena.under_world(Vector2(1, 0), 0.).normalized(), lerpf(mal.basis.get_euler().x, tilt, 1. - exp(-dt * 40.)))
	func hit() -> void:
		if over or swing < .15: return
		swing = 0.; var q: Dictionary = up[at]; var p := hole(at)
		if q.h > .3 and q.hit > .5 and q.on > -.1:
			q.hit = 0.; if q.who: chain = 0; score = maxi(0, score - 40); quiet = 1.6; Sfx.play("giggle", p, .9); Sfx.hold(true); d.get_tree().create_timer(1.2).timeout.connect(func(): Sfx.hold(false)); d.game.hud.call_out("That was the Deacon", "bad"); d.game.shake(.4); d.stare(4.); return
			hits += 1; chain += 1; most = maxi(most, chain); score += 10 + mini(chain, 10) * 2; Sfx.play("mole_hit", p, 1., 1. + minf(chain, 12) * .03); d.game.shake(.12); Hands.buzz(.4, .7, .08); Fx.star(d.game, p + axis() * .2, "gold:2", .5); Fx.burst(d.game, p + axis() * .15, "gold:2", 6, 2.4, .05)
		else: chain = 0; Sfx.play("mole_miss", p, .7); d.game.shake(.05)
	func ends() -> void:
		d._parts.Mallet.visible = false; d._parts.Intruder.visible = false; for i in 9: d._parts["Mole_%d" % i].visible = true; d._parts["Mole_%d" % i].scale = Vector3.ONE; d._parts["Mole_%d" % i].position = hole(i) - axis() * .33
		Sfx.hold(false)
	func eye() -> Transform3D: return _look(Deacon.v3(c.eye), Deacon.v3(c.aim))
	func paint(on: CanvasItem, hud: Hud) -> void: _head(on, hud, "%d" % maxi(0, ceili(LONG - t)), "%d" % score if chain < 3 else "%d  x%d" % [score, chain], "{move} Which hole   {hit} Whack   {use} Leave" if not over else "Time. %d tickets" % (score / 20))
## Nine balls up a slope, over the lip and into the rings, if they go where you meant them to.
class Ski extends Machine:
	const G := 9.8
	var w := 0.; var balls := []; var left := 9; var aim := 0.; var power := -1.; var way := 1.; var last := 0; var told := 0.; var holding := false
	func _init(d_: Deacon, c_: Dictionary, w_: float) -> void: super(d_, c_); w = w_; _another()
	func _another() -> void:
		var n := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .066; s.height = .132; s.radial_segments = 12; s.rings = 6; n.mesh = s; n.material_override = Look.world("straw"); n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; d.add_child(n); balls.append({n = n, s = .1, x = 0., h = 0., vs = 0., vx = 0., vh = 0., how = "wait", t = 0., y = 0., pts = 0, turn = 0.})
	func height(s: float) -> float:
		for i in c.run.size() - 1: if s <= c.run[i + 1][0]: return lerpf(c.run[i][1], c.run[i + 1][1], clampf((s - c.run[i][0]) / (c.run[i + 1][0] - c.run[i][0]), 0., 1.))
		return c.run[-1][1]
	func board() -> Array: var a := Vector2(c.foot[0], c.foot[1]); var b := Vector2(c.head[0], c.head[1]); return [a, (b - a).normalized(), (b - a).length()]
	func place(s: float, x: float, h: float) -> Vector3: return Deacon.at3(c.front - s, w - x, h)   # x to the right of whoever stands there
	func hit() -> void: pass
	func step(dt: float) -> void:
		t += dt; told -= dt; var b: Dictionary = balls[-1]; var h: bool = Hands.held("hit") or Hands.held("jump") or d.get_meta("held", false)
		if b.how == "wait" and left > 0:
			if d.by_mouse and absf(d.move.x) < .2: aim = lerpf(aim, d.point.x * .34, 1. - exp(-dt * 14.))
			else: aim = clampf(aim + d.move.x * dt * .55, -.34, .34)
			b.x = aim; b.s = .1; b.h = height(.1) + .066
			if h and t > .5:
				if power < 0.: power = 0.; way = 1.
				power += way * dt * .85; if power > 1.: power = 1.; way = -1.
				elif power < 0.: power = 0.; way = 1.
				holding = true
			elif holding: holding = false; b.how = "roll"; b.vs = lerpf(3.2, 6.7, power); b.vx = 0.; b.t = 0.; power = -1.; left -= 1; Sfx.play("ski_drop", place(b.s, b.x, b.h), .5, 1.2)
		for q in balls: _ball(q, dt)
		if b.how == "done" and left > 0: _another()
		elif b.how == "done" and not over: over = true; Sfx.play("roo_clear", null, .6); d.win(score / 10, "Off the mountain with %d" % score)
		if over: ended += dt; if ended > 3.5: d.leave.call_deferred()
	func _ball(q: Dictionary, dt: float) -> void:
		q.t += dt; var B := board(); var a: Vector2 = B[0]; var u: Vector2 = B[1]
		match q.how:
			"roll":
				var slope := (height(q.s + .05) - height(q.s - .05)) / .1; q.vs -= G * slope * .72 * dt; q.vx += d.move.x * dt * .5 * float(not d.by_mouse); q.vx *= 1. - dt * .6; q.s += q.vs * dt; q.x += q.vx * dt; q.h = height(q.s) + .066
				if absf(q.x) > c.half - .06: q.x = signf(q.x) * (c.half - .06); q.vx *= -.55; Sfx.play("claw_grab", place(q.s, q.x, q.h), .25, 1.7)
				Sfx.hum("loop_ball", place(q.s, q.x, q.h), clampf(q.vs / 9., .1, .8), .6 + q.vs * .09)
				if q.s < .05: q.how = "wait"; left += 1; d.game.hud.say("It has come back to you. They do, if you don't mean it")
				if q.s > c.run[-1][0]: var k := .98; var v: float = q.vs; q.vs = v * cos(k); q.vh = v * sin(k); q.how = "fly"; Sfx.play("roo_hop", place(q.s, q.x, q.h), .3, .7)
			"fly":
				q.vh -= G * dt; q.s += q.vs * dt; q.h += q.vh * dt; q.x += q.vx * dt; var r := Vector2(q.s, q.h) - a; var off := r.x * -u.y + r.y * u.x
				if off < .066 and r.dot(u) > -.1: q.how = "slide"; q.y = r.dot(u); q.vs = clampf(Vector2(q.vs, q.vh).dot(u) * .22, -.4, .8); Sfx.play("ski_drop", place(q.s, q.x, q.h), .6)
				elif q.s > c.head[0] + .25: q.how = "slide"; q.y = B[2] - .05; q.vs = -.1; q.vx = d._rng.randf_range(-.4, .4); Sfx.play("slam", place(q.s, q.x, q.h), .5, 1.4)
				elif q.h < a.y - .4: q.how = "slide"; q.y = 0.; q.vs = 0.
			"slide":
				q.vs -= 2.6 * dt; q.y += q.vs * dt; q.x = clampf(q.x + q.vx * dt, -c.half, c.half); q.vx *= 1. - dt * 1.5; if q.y > B[2]: q.y = B[2]; q.vs = 0.
				for g in c.rings: if Vector2(q.x - g[0], q.y - g[1]).length() < g[2] - .03 and q.pts == 0: q.pts = int(g[3]); q.vx = 0.; q.x = lerpf(q.x, g[0], .5)
				if q.y < .06 and q.pts == 0: q.pts = 10
				if q.pts: q.how = "sink"; q.t = 0.; score += q.pts; last = q.pts; told = 1.4; Sfx.play("ski_ring" if q.pts >= 40 else "ski_ding", place(q.s, q.x, q.h), .9, 1. + q.pts * .004); if q.pts >= 50: Fx.star(d.game, place(c.head[0] - .3, q.x, c.head[1]), "gold:2", 1.1); Fx.papers(d.game, place(c.head[0] - .3, q.x, c.head[1]), Vector3.UP * 3., 8, 4, "coral:2", 1.4); d.game.shake(.1)
				var p: Vector2 = a + u * q.y + Vector2(-u.y, u.x) * .066; q.s = p.x; q.h = p.y
			"sink": q.h -= dt * .5; if q.t > .3: q.how = "done"; q.n.queue_free(); q.n = null
		if q.n: var to := place(q.s, q.x, q.h); q.n.position = to; q.turn += q.vs * dt / .066; q.n.basis = Basis(Arena.under_world(Vector2(0, 1), 0.).normalized(), q.turn)
	func ends() -> void: for q in balls: if q.n: q.n.queue_free()
	func eye() -> Transform3D: var b: Dictionary = balls[-1]; var on_: float = clampf(b.s / 5., 0., 1.) if b.how != "wait" else 0.; return _look(Deacon.at3(c.eye[0] - on_ * 1.3, w - aim * .3, c.eye[2] + on_ * .3), Deacon.at3(c.aim[0] - on_ * .9, w, c.aim[2] + on_ * .5))
	func paint(on: CanvasItem, hud: Hud) -> void:
		_head(on, hud, "%d left" % left, "%d" % score, "{move} Aim, and lean   {hit} Hold, and let go   {use} Leave" if not over else "%d. %d tickets" % [score, score / 10]); var S: Vector2 = hud.view.size
		if power >= 0.: var r := Rect2(S.x / 2. - 60, S.y - 44, 120, 9); Px.panel(on, r, Look.ink(), hud.c("gold", 2)); on.draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(118. * power, 7)), hud.c("teal" if power < .6 else "gold" if power < .8 else "bad", 1)); on.draw_rect(Rect2(r.position + Vector2(118. * .7, -2), Vector2(1, 13)), hud.c("pale", 2))
		if told > 0.: Px.write(on, Vector2(S.x / 2., 74 - (1.4 - told) * 8.), str(last), hud.c("gold" if last < 50 else "bad", 2), 3, 1, Look.ink())
## The third slope. You let the ball go, lean on it as far as the gate, and then it's out of your hands until the cannon.
class Pilgrim extends Machine:
	const BALLS := 3
	var p: Progress; var left := BALLS; var aim := 0.; var power := -1.; var way := 1.; var holding := false; var word := ""; var worth := 0; var told := 9.; var eye_ := Vector3.ZERO; var at_ := Vector3.ZERO; var sight := Vector2.ZERO; var wait := 0.
	func _init(d_: Deacon, c_: Dictionary) -> void:
		super(d_, c_); p = d.progress; p.stop(); p.tell = tell; p.ended = back; p.ready_(0.); sight = Vector2(Progress.D.things.city[1], Progress.D.things.city[2]); eye_ = Vector3(-1.75, .2, 2.05); at_ = Vector3(3.2, -.25, 1.25)
	func tell(what: String, pts: int) -> void: word = what; worth = pts; told = 0.; score += pts
	func pays() -> int: return mini(90, score / 18)
	## Come to its end, or come back.
	func back(came_back: bool) -> void:
		if came_back: left += 1; d.game.hud.say("It turned back at the hill. Many do")
		wait = .8
	func step(dt: float) -> void:
		t += dt; told += dt; var h: bool = Hands.held("hit") or Hands.held("jump") or d.get_meta("held", false)
		if p.on == "" and not over:
			wait -= dt; if wait <= 0. and left > 0: p.ready_(aim)
			elif wait <= 0.: over = true; Sfx.play("roo_clear", null, .6); d.win(pays(), "Arrived, with %d. It was a long way for a ball" % score)
		if p.on == "ready":
			if d.by_mouse and absf(d.move.x) < .2: aim = lerpf(aim, d.point.x * .36, 1. - exp(-dt * 14.))
			else: aim = clampf(aim + d.move.x * dt * .5, -.36, .38)
			p.ready_(aim)
			if h and t > .5:
				if power < 0.: power = 0.; way = 1.
				power += way * dt * .8; if power > 1.: power = 1.; way = -1.
				elif power < 0.: power = 0.; way = 1.
				holding = true
			elif holding: holding = false; left -= 1; p.launch(power, aim, "me"); power = -1.
		elif p.on == "loaded":
			var c_: Array = Progress.D.things.city; if d.by_mouse and d.move.length() < .2: sight = sight.lerp(Vector2(c_[1] + d.point.x * .72, c_[2] - d.point.y * .72), 1. - exp(-dt * 12.))
			else: sight = (sight + Vector2(d.move.x, -d.move.y) * dt * .95).clamp(Vector2(c_[1] - .72, c_[2] - .74), Vector2(c_[1] + .72, c_[2] + .74))
			p.aim_at(sight + Vector2(sin(t * 2.3), sin(t * 3.1 + 1.)) * .035)   # it doesn't hold quite still
		if over: ended += dt; if ended > 4.: d.leave.call_deferred()
		_follow(dt)
	func hit() -> void:
		if p.on == "loaded": p.fire()
		elif p.stamp(): tell("IN TIME", 30); Sfx.play("ski_ding", null, .8, 1.4)
	func ends() -> void: d.game.did("pilgrim", 4, 0); p.tell = Callable(); p.ended = Callable(); p.stop()
	## Where to look from. It goes along with the ball, on the side there's room on.
	func _follow(dt: float) -> void:
		var q := p.pos; var e := Vector3(-1.75, .2, 2.05); var a := Vector3(3.2, -.25, 1.25); var fast := 3.2
		match p.on:
			"ready", "": e.y += aim * .3
			"lane": e = Vector3(-1.2 + q.x * .7, .7, 1.95); a = q + Vector3(.6, -.1, .1)
			"broad", "strait", "free", "zeal", "wallow": e = Vector3(2.7, 1.75, 1.75); a = Vector3(q.x * .55 + 1.5, -.3, q.z * .4 + .85)
			"funnel": e = Vector3(3.9, .55, 3.0); a = Vector3(4.45, -1.3, 1.6)
			"gut", "hen": e = Vector3(1.75, -.3, 1.6); a = Vector3(2.9, -1.95, .98); fast = 4.2
			"egg", "tee": e = Vector3(1.4, .1, 1.5); a = Vector3(1.2, -1.75, .85)
			"kick", "pick": e = Vector3(1.2, 1.35, 1.9); a = Vector3(1.5, -1.1, 1.5)
			"wheel", "hop": e = Vector3(1.6, 1.8, q.z * .5 + 1.4); a = Vector3(1.8, -1.1, q.z * .8 + .5)
			"train", "drop": e = Vector3(q.x * .6 + 1.0, .7, 4.15); a = q + Vector3(0, 0, -.1)
			"tube": e = Vector3(3.2, .9, q.z * .6 + 1.3); a = q
			"chimes": e = Vector3(q.x * .35 + 2.6, .5, q.z * .6 + 1.3); a = Vector3(q.x * .5 + 2., -2.2, q.z)
			"lead": e = Vector3(.7, .95, 3.2); a = q
			"cup": e = Vector3(-1.5, .3, 2.7); a = Vector3(.6, -1.3, 2.2); fast = 5.
			"fling": e = Vector3(-1.6, .1, 2.7); a = Vector3(.6, -.9, 2.5)
			"loaded", "shot", "in": e = Vector3(.0, -.1, 2.95); a = Vector3(5.3, -.4, 2.86); fast = 5.
		var k := 1. - exp(-dt * fast); eye_ = eye_.lerp(e, k); at_ = at_.lerp(a, 1. - exp(-dt * fast * 1.5))
	func eye() -> Transform3D: return _look(Progress.at3(eye_), Progress.at3(at_))
	func wide() -> float: return 33. if p.on in ["loaded", "shot", "in"] else 62.
	func paint(on: CanvasItem, hud: Hud) -> void:
		var S: Vector2 = hud.view.size; var keys: String = "{move} Aim, and lean   {hit} Hold, and let go   {use} Leave" if p.on in ["ready", "lane", ""] else "{move} Aim   {hit} Fire" if p.on == "loaded" else "{hit} In time with the boot" if p.on in ["egg", "tee"] else "It's on its way"
		_head(on, hud, "%d ball%s left" % [left, "" if left == 1 else "s"], "%d" % score, keys if not over else "%d. %d tickets" % [score, pays()])
		if power >= 0.: var r := Rect2(S.x / 2. - 60, S.y - 44, 120, 9); Px.panel(on, r, Look.ink(), hud.c("gold", 2)); on.draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(118. * power, 7)), hud.c("teal" if power < Progress.NEED else "gold" if power < Progress.ZEAL else "bad", 1)); for q in [Progress.NEED, Progress.ZEAL]: on.draw_rect(Rect2(r.position + Vector2(118. * q, -2), Vector2(1, 13)), hud.c("pale", 2))
		var y := 66. if not p.on in ["loaded", "shot", "in"] else S.y - 74.
		if told < 1.9: Px.write(on, Vector2(S.x / 2., y), word, hud.c("gold", 2), 2 if word.length() < 26 else 1, 1, Look.ink()); if worth: Px.write(on, Vector2(S.x / 2., y + 18. - minf(told, .3) * 10.), "+%d" % worth, hud.c("bad" if worth >= 200 else "pale", 2), 2, 1, Look.ink())
		if p.on == "loaded":
			var q: Vector2 = d.game.camera.unproject_position(Progress.at3(Vector3(Progress.D.things.city[0], p.aimed.x, p.aimed.y))).round(); var c1: Color = hud.c("bad", 1); for v in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: on.draw_line(q + v * 5., q + v * 13., Look.ink(), 4.); on.draw_line(q + v * 5., q + v * 13., c1, 2.)
			var f := clampf(1. - p.t / Progress.FUSE, 0., 1.); on.draw_rect(Rect2(S.x / 2. - 41, S.y - 42, 82, 6), Look.ink()); on.draw_rect(Rect2(S.x / 2. - 40, S.y - 41, 80. * f, 4), hud.c("gold" if f > .3 else "bad", 1))
## Down it comes, and takes somebody up. Mostly it lets go of them again.
class Claws extends Machine:
	var p := Vector2.ZERO; var h := 1.14; var how := "move"; var left := 25.; var tries := 3; var shut := 0.; var has := -1; var lean := Vector2.ZERO; var lean_v := Vector2.ZERO; var firm := 0.; var slips := 9.; var v := Vector2.ZERO
	func _init(d_: Deacon, c_: Dictionary) -> void: super(d_, c_); p = Vector2(c.chute[0], c.chute[1])
	func step(dt: float) -> void:
		t += dt; ended += dt; var was := v; var to := Vector2.ZERO; var low := .42
		match how:
			"move": left -= dt; to = (d.move if not d.by_mouse or d.move.length() > .2 else ((d.point * c.reach - p) * 5.).limit_length(1.)) * .95; if left <= 0.: hit()
			"down": h = move_toward(h, low, dt * 1.5); if h <= low: how = "shut"; ended = 0.
			"shut": shut = move_toward(shut, 1., dt * 3.4); if shut >= 1. and ended > .45: _grab(); how = "up"
			"up": h = move_toward(h, 1.14, dt * .95); if h >= 1.14: how = "home"; slips = ended + d._rng.randf_range(.1, 1.) if firm < .55 else 1e9
			"home": to = ((Vector2(c.chute[0], c.chute[1]) - p) * 4.).limit_length(.8); if p.distance_to(Vector2(c.chute[0], c.chute[1])) < .03: how = "open"; ended = 0.
			"open":
				shut = move_toward(shut, 0., dt * 4.)
				if has >= 0 and shut < .5: _won()
				if ended > .9: tries -= 1; left = 20.; how = "move" if tries > 0 else "over"; ended = 0.
			"over": if ended > 1.6: d.leave.call_deferred()
		if has >= 0 and ended > slips and how in ["up", "home"]: _slip()
		v = v.move_toward(to, dt * 5.); p = (p + v * dt).limit_length(c.reach * 1.35).clamp(Vector2(-c.reach, -c.reach), Vector2(c.reach, c.reach)); var pull := (v - was) / maxf(dt, .001); lean_v += (-pull * .35 - lean * 46. - lean_v * 2.2) * dt; lean = (lean + lean_v * dt).limit_length(.6)
		if v.length() > .08 or how in ["down", "up"]: Sfx.hum("loop_claw", Deacon.v3(c.middle) + Vector3.UP * 1.4, .4, 1. if how != "down" else .8)
		var at := Deacon.at3(c.middle[0] + p.x, c.middle[1] + p.y, c.middle[2] + h); var B := Basis(Arena.under_world(Vector2(0, 1), 0.).normalized(), lean.x) * Basis(Arena.under_world(Vector2(1, 0), 0.).normalized(), -lean.y); var n: Node3D = d._parts.Claw; n.transform = Transform3D(B, at)
		for i in 3: var a := i * TAU / 3.; var f: Node3D = d._parts["Finger_%d" % i]; var out := Arena.under_world(Vector2(cos(a), -sin(a)), 0.).normalized(); f.transform = Transform3D(B * Basis(out.cross(Vector3.UP).normalized(), lerpf(.55, -.12, shut)), at + B * (out * .08))
		if has >= 0: var q: Node3D = d._parts["Prize_%d" % has]; q.transform = Transform3D(B, at - B.y * .62)
	func hit() -> void: if how == "move": how = "down"; Sfx.play("servo", null, .6)
	func _grab() -> void:
		var best := -1; var far := .24
		for i in 9: var q: Node3D = d._parts["Prize_%d" % i]; var l := Vector2(c.toys[i][0], c.toys[i][1]); if q.visible and l.distance_to(p) < far: far = l.distance_to(p); best = i
		Sfx.play("claw_grab", null, .7); if best < 0: return
		has = best; firm = 1. - far / .24 * .75 + d._rng.randf_range(-.28, .2) + .12 * (3 - tries); ended = 0.; slips = 1e9
		if firm < .3: slips = d._rng.randf_range(.25, .8)
	func _slip() -> void: var i := has; has = -1; slips = 1e9; var q: Node3D = d._parts["Prize_%d" % i]; var tw := q.create_tween(); tw.tween_property(q, "transform", q.get_meta("home"), .28).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); Sfx.play("nope", null, .6); d.game.hud.say(["Not chosen", "It let go. It does that", "Nearly. That's how they keep you"][i % 3])
	func _won() -> void:
		var i := has; has = -1; var q: Node3D = d._parts["Prize_%d" % i]; q.visible = false; score += 1; Sfx.play("ski_ring", null, .7); var what: String = ["the Deacon himself, small", "Sister Hen", "Brother Hound", "a very little suitcase", "somebody in a helmet. It has your face", "a rabbit nobody remembers"][i % 6]; d.win([15, 10, 10, 12, 20, 18][i % 6], "Chosen: %s" % what)
	func ends() -> void:
		if has >= 0: d._parts["Prize_%d" % has].transform = d._parts["Prize_%d" % has].get_meta("home")
	func eye() -> Transform3D: return _look(Deacon.v3(c.eye), Deacon.at3(c.aim[0] + p.x * .3, c.aim[1], c.aim[2]))
	func wide() -> float: return 52.
	func paint(on: CanvasItem, hud: Hud) -> void: _head(on, hud, "%d tr%s left" % [tries, "y" if tries == 1 else "ies"], "%d" % maxi(0, ceili(left)) if how == "move" else "...", "{move} Where   {hit} Down   {use} Leave")
## Tickets, and what they're good for.
class Shop extends Machine:
	var i := 0; var was := 0
	func step(_dt: float) -> void: var x := int(signf(d.move.x)) if absf(d.move.x) > .5 else 0; if x != was: was = x; if x: i = posmod(i + x, 4); Sfx.play("roo_pick", null, .5)
	func hit() -> void: d.buy(i)
	func eye() -> Transform3D: return _look(Deacon.at3(c.at[0], c.at[1] - .9, Deacon.D.floor + 1.9), Deacon.at3(c.at[0], c.at[1] + 2.3, Deacon.D.floor + 1.55))
	func paint(on: CanvasItem, hud: Hud) -> void:
		var S: Vector2 = hud.view.size; _head(on, hud, "Tickets", str(d.tickets), "{move} Which   {hit} Have it   {use} Leave"); var w := 92.
		for k in 4: var r := Rect2(S.x / 2. - w * 2. + k * w + 4, S.y - 88, w - 8, 34); var can: bool = d.tickets >= Deacon.PRIZES[k][1]; Px.panel(on, r, hud.c("plum2", 1) if k == i else Look.ink(), hud.c("gold" if k == i else "pale", 2 if k == i else 0)); Px.write(on, r.position + Vector2(r.size.x / 2., 7), Deacon.PRIZES[k][0], hud.c("pale", 2 if can else 0), 1, 1); Px.write(on, r.position + Vector2(r.size.x / 2., 20), "%d" % Deacon.PRIZES[k][1], hud.c("gold", 2 if can else 0), 1, 1)
		Px.write(on, Vector2(S.x / 2., S.y - 44), Deacon.PRIZES[i][2], hud.c("pale", 2), 1, 1, Look.ink())
func buy(i: int) -> void:
	var h: Hero = game.me(); var n: int = game.round_number; var what: String = PRIZES[i][0]
	if tickets < PRIZES[i][1]: game.hud.say("The gloves point at the price"); Sfx.play("nope", null, .6); return
	if what == "GOLD" and _bought.get(n, 0) >= 2: game.hud.say("The clerk has shut the drawer. Come back next round"); Sfx.play("nope", null, .6); return
	if what == "HAT" and h.hat: game.hud.say("You're wearing it"); return
	tickets -= PRIZES[i][1]; Sfx.play("buy", null, .8); Sfx.play("tickets", null, .4)
	match what:
		"PIZZA": h.heal(h.top_hp * .5)
		"GOLD": game.pack.gold += 10; _bought[n] = _bought.get(n, 0) + 1; game.hud.call_out("+10 gold", "gold")
		"GRACE": h.heal(h.top_hp); for k in 3: h.boons[k] = maxf(h.boons[k], 25.)
		"HAT": h.crown(true); game.did("hat", 1, 0)
	game.hud.say(PRIZES[i][2])

# The band ------------------------------------------------------------------------------------------------------

func band() -> void:
	_show = 0.; Sfx.play("joyful", at3(-88.4, 64.5, D.floor + 2.4), 1.)
	if fourth.on_stage(): Sfx.play("joyful_flute", fourth.global_position + Vector3.UP * 1.6, 1.); fourth.played += 1; game.hud.say("The Jubilee Four. There are four of them tonight")
	else: game.hud.say("The Jubilee Four. There are three of them")
var _stare := 0.
## All of them look at you, and nothing else, for as long as that.
func stare(long: float) -> void: _stare = long
func _in_view(p: Vector3) -> bool: return arena.thursday._in_view(p, .5)
func _players(dt: float, h: Hero) -> void:
	var p := h.position + Vector3.UP * 1.2; _stare -= dt; var t := Net.now(); var beat := 60. / 118.
	if _show >= 0.:
		_show += dt; if _show > SHOW: _show = -1.; stare(6.); game.hud.say("\"Thank you,\" says the Deacon. \"Nobody may leave.\""); Sfx.play("giggle", at3(-88.4, 64.5, D.floor + 2.4), .5, .7)
	var i := 0
	for n in _band:
		var b: Dictionary = _band[n]; i += 1; var at: Vector3 = b.head.global_position; var to := atan2(p.x - at.x, p.z - at.z) - atan2(Arena.under_world(Vector2(1, 0), 0.).x, Arena.under_world(Vector2(1, 0), 0.).z); to = clampf(wrapf(to, -PI, PI), -1.35, 1.35); b.next -= dt; b.blink -= dt
		var J := {body = Vector3.ZERO, head = Vector3.ZERO, jaw = 0., armL = 0., armR = 0., lids = 0.}
		if _show >= 0. and _stare <= 0.:   # it goes in jerks, as such things do, a little after the music
			var q := floorf((_show - .04 * i) / beat * 4.) / 4.; var slow := clampf((SHOW - _show) / 3., .2, 1.); J.body = Vector3(0, sin(q * PI) * .16 * slow, sin(q * PI / 2. + i) * .05); J.head = Vector3(0, sin(q * PI / 2. + i * 2.) * .5, .12 * absf(sin(q * PI))); J.jaw = .34 * float(fmod(q * 1.5 + i * .37, 1.) < .5) * slow; J.armR = (.5 * absf(sin(q * PI * (2. if n == "possum" else 1.) + i)) - .2) * slow; J.armL = (.4 * sin(q * PI + i * 2.)) * slow; b.look = lerpf(b.look, J.head.y, .4)
			if fmod(_show, beat * 2.) < dt and at.distance_to(p) < 20.: Sfx.play("servo", at, .2, .8 + .15 * i)
		else:
			# Otherwise they hold still while you look, more or less. Heads turn after you a little at a time, and with a noise
			if b.next <= 0. or _stare > 0.: b.next = _rng.randf_range(1.2, 4.5) if _stare <= 0. else .05; if absf(b.to - to) > .12: b.to = to; if at.distance_to(p) < 16. and _stare <= 0.: Sfx.play("servo", at, .28, _rng.randf_range(.6, .9))
			b.look = move_toward(b.look, b.to, dt * (1.1 if _stare <= 0. else 5.)); J.head = Vector3(0, b.look, 0); J.jaw = .4 if _stare > 0. else .05 * float(fmod(t + i, 7.) < .2); J.armR = -.1; J.armL = .05
			if not _in_view(at) and fmod(t + i * 1.7, 5.) < dt: b.nod = _rng.randf_range(-.3, .3)
			J.head.z = b.nod
		if b.blink < -.13: b.blink = _rng.randf_range(2., 6.)
		var fw := Arena.under_world(Vector2(1, 0), 0.).normalized(); var side := Arena.under_world(Vector2(0, 1), 0.).normalized(); var set_ := func(k: String, r: Basis) -> void: var o: Transform3D = b[k].get_meta("home"); b[k].transform = Transform3D(r * o.basis, o.origin)
		set_.call("body", Basis(Vector3.UP, J.body.y) * Basis(fw, J.body.z)); set_.call("head", Basis(Vector3.UP, J.head.y) * Basis(side, -J.head.z)); set_.call("jaw", Basis(side, -J.jaw)); set_.call("armR", Basis(side, J.armR)); set_.call("armL", Basis(side, J.armL)); b.lids.visible = b.blink < 0. and _stare <= 0.
## Whoever wades through the balls kicks some of them up, on every copy.
var _waded := {}
var kicked := 0              # for the tests
func in_pit(p: Vector3) -> bool: var l := Town.local(p); return l.x < -88.5 and l.x > -92. and l.y > 50.5 and l.y < 56.1 and p.y < D.floor + 1.3 and p.y > D.floor - .3
func _wade(dt: float) -> void:
	for h in game.heroes.values():
		if not h.visible or not in_pit(h.position): _waded.erase(h.peer); continue
		var fast := Vector2(h.velocity.x, h.velocity.z).length(); var new: bool = not _waded.has(h.peer); _waded[h.peer] = _waded.get(h.peer, 0.) - dt; if fast < .8 and not new or _waded[h.peer] > 0.: continue
		_waded[h.peer] = clampf(1.1 / maxf(1., fast), .13, .4); var way := Vector3(h.velocity.x, 0, h.velocity.z).limit_length(1.); var n := 7 if new else 2 + int(fast > 5.); kicked += n; for i in n: Fx.ball(game, h.position + way * .35 + Vector3(randf_range(-.3, .3), .25, randf_range(-.3, .3)), way * randf_range(.6, 2.6) + Vector3(randf_range(-1.4, 1.4), randf_range(3.6, 6.6), randf_range(-1.4, 1.4)), ["coral", "gold", "teal", "pink", "glow2"].pick_random())
		Sfx.play("pit" if not new else "pit_in", h.position, .55 if h.mine else .35, randf_range(.85, 1.25))
## The fourth chair. It's nearer than it was, whenever you look round.
## He has taken it off his chair; and there it is again.
var _bare := false            # he has. It still comes up behind people, all the same, and then isn't anywhere again
func uncovered() -> void: if not _bare: _bare = true; _sheet.visible = _sheet.position != _sheet_home; Sfx.play("coats", _sheet_home, .5, 1.3); Fx.papers(game, _sheet_home + Vector3.UP * 1.6, Vector3.UP * 3., 6, 4, "pale:2", 1.4)
func covered() -> void: _bare = false; _sheet.visible = true
func _under_the_sheet(h: Hero) -> void:
	if _in_view(_sheet.position + Vector3.UP): _seen_for += get_process_delta_time(); return
	var far := _sheet.position.distance_to(h.position)
	if playing >= 0 and _since > 16. and far > 3.4:
		var back := Vector3(sin(h.yaw), 0, cos(h.yaw)); var to := h.position + back * 2.3 + Vector3(back.z, 0, -back.x) * .9; to.y = D.floor; if Town.clear(to, .3) and not _in_view(to + Vector3.UP): _sheet.position = to; _seen_for = 0.
	elif playing < 0 and (_seen_for > .8 or far > 14.): _sheet.position = _sheet_home; _seen_for = 0.
	var face := h.position - _sheet.position; if _sheet.position != _sheet_home: _sheet.rotation.y = atan2(face.x, face.z) - atan2(Arena.under_world(Vector2(1, 0), 0.).x, Arena.under_world(Vector2(1, 0), 0.).z)
	else: _sheet.rotation.y = 0.
func opens(what: String, p: Vector3) -> void:
	match what:
		"pit":
			for i in 3: Fx.burst(game, p + Vector3.UP * .7, ["coral:2", "gold:2", "teal:2"][i], 6, 5., .15)
			Sfx.play("roo_pick", p, .5, .6)
		"kitchen": _flap = 1.; Sfx.play("gate", p, .6, 1.4)
		"lot": Sfx.play("couple", p, .5, 1.3); Fx.burst(game, p + Vector3.UP * .3, "dust", 6, 3., .3)

# Every step -------------------------------------------------------------------------------------------------------------

func _once(key: String, words: String) -> void: if not _told.has(key): _told[key] = true; game.hud.say(words)
func _process(dt: float) -> void:
	var g := game; var h: Hero = g.me(); if g.phase == g.MENU: tickets = 0; _told.clear(); _bought.clear(); taken.clear()
	var eye: Vector3 = g.camera.global_position; var near_ := inside(eye, 34.) and not arena.wood.here; model.visible = not arena.wood.here; for l in _lights: l.visible = near_
	if playing >= 0 and (h == null or h.down or not g.phase in [g.PACK, g.FIGHT, g.PAY] or not inside(h.position)): leave()
	var close := inside(eye, 9.) and h != null; _screen.visible = near_; _glass.render_target_update_mode = SubViewport.UPDATE_ALWAYS if close or playing >= 0 else SubViewport.UPDATE_DISABLED
	var tick := int(Net.now() * 5.) % 3; for i in 3: if _chase[i]: _chase[i].visible = i != tick
	if not near_: return
	if wears(): Look.picture.set_shader_parameter("murk", 60.)
	if close: _picture(dt)
	_flap = maxf(0., _flap - dt * .9); for i in 2: var o: Transform3D = _flaps[i].get_meta("home") if _flaps[i].has_meta("home") else _flaps[i].transform; _flaps[i].set_meta("home", o); _flaps[i].transform = Transform3D(Basis(Vector3.UP, (1. if i else -1.) * _flap * 1.5 * absf(cos(_flap * 9.))) * o.basis, o.origin)
	if h == null: return
	var p := h.body_at(); var in_ := inside(p); if in_: _once("in", "It smells of cheese and hot dust. Somebody has laid a place for you")
	_players(dt, h); _sheet.visible = not _bare or _sheet.position != _sheet_home; if in_: _under_the_sheet(h)
	if in_: _wade(dt)
	elif _sheet.position != _sheet_home and not _in_view(_sheet.position + Vector3.UP): _sheet.position = _sheet_home; _sheet.rotation.y = 0.
	_pit.visible = p.distance_to(_pit.position) > 4.2 and fmod(Net.now(), 4.7) > .2; _clerk.position = (_clerk.get_meta("home") as Transform3D).origin + Vector3.UP * .03 * sin(Net.now() * 1.3)
	if playing != -1 and D.cabs[playing].id != "mole" or playing == -1: _bored(dt)
	if playing < 0: return
	_since += dt; h._safe = maxf(h._safe, .4); if on: on.step(dt)
	if _since > 20. and not on is Stall: _once("watch", "You have the feeling of being next in line")
## Machines nobody plays try to look as if somebody did.
func _bored(_dt: float) -> void:
	var c := cab("mole"); var up := Arena.under_world(Vector2(c.up[0], c.up[1]), c.up[2]); var t := Net.now()
	for i in 9: var q: float = fposmod(t * .23 + i * .37 + sin(i * 9.) * .5, 1.); _parts["Mole_%d" % i].position = v3(c.holes[i]) + up * (-.33 + .3 * smoothstep(0., .03, q) * (1. - smoothstep(.1, .13, q)))
	if playing < 0 or D.cabs[playing].id != "claw":
		var k := cab("claw"); var a := Vector2(sin(t * .31) * .5, cos(t * .23) * .5); var o := at3(k.middle[0] + a.x, k.middle[1] + a.y, k.middle[2] + 1.14); _parts.Claw.position = o; _parts.Claw.basis = Basis(); for i in 3: var b := i * TAU / 3.; var out := Arena.under_world(Vector2(cos(b), -sin(b)), 0.).normalized(); _parts["Finger_%d" % i].transform = Transform3D(Basis(out.cross(Vector3.UP).normalized(), .4 + .15 * sin(t * .7)), o + out * .08)
var _demo_t := 0.
func _picture(dt: float) -> void:
	tube.mine = Net.id(); tube.free = _news.is_empty()
	if not _news.is_empty(): tube.show_(_news, true); _demo_t = 0.; return
	# It shows itself off: the title for a while, and then some of what you're missing
	_demo_t += dt; var in_turn := fmod(_demo_t, 34.)
	if in_turn < 9.:
		tube.view = {}
		if _demo.mode != Roo.TITLE: _demo._reset(); _demo.pals.clear()
	else:
		if _demo.pals.is_empty(): _demo.join(1); _demo.join(2); for a in _demo.pals.values(): a.who = (_rng.randi() % 3) * 2 + a.seat
		if _demo.mode == Roo.PICK: _demo._begin(int(_demo_t / 34.) % 3)
		_demo.step(minf(dt, .05)); if _demo.mode == Roo.PLAY: for a in _demo.pals.values(): _demo.by_itself(a, _demo_t)
		_demo.noise.clear(); var b := StreamPeerBuffer.new(); _demo.write(b); b.seek(0); tube.show_(Roo.read(b), false)
## New prizes, for a new round.
func restock() -> void: for i in 9: _parts["Prize_%d" % i].visible = true; _parts["Prize_%d" % i].transform = _parts["Prize_%d" % i].get_meta("home")

# What one sees -------------------------------------------------------------------------------------------------------------------

## Whether the big one has filled the picture by now.
func full() -> bool: return playing >= 0 and D.cabs[playing].id == "roo" and _since >= 1.05 and game.phase in [game.PACK, game.FIGHT, game.PAY]
## The camera, while I'm at a machine.
func view(cam: Camera3D, dt: float) -> bool:
	if playing < 0: return false
	var c: Dictionary = D.cabs[playing]; var to: Transform3D = on.eye() if on else Transform3D(Basis.looking_at(v3(c.screen) - v3(c.eye), Vector3.UP), v3(c.eye)); if c.id == "roo": var f := smoothstep(.2, .95, _since); to.origin = to.origin.lerp(v3(c.screen) + _screen.global_basis.z * 1.25, f); to.basis = to.basis.slerp(_screen.global_basis.orthonormalized(), f)
	var k := smoothstep(0., .55, _since); _from = _from.interpolate_with(to, 1. - exp(-dt * 9.)) if k >= 1. else _from; cam.global_transform = _from.interpolate_with(to, k) if k < 1. else to; cam.fov = lerpf(cam.fov, on.wide() if on else 62., 1. - exp(-dt * 6.)); return true
func paint(on_: CanvasItem, hud: Hud, h: Hero) -> void:
	if not game.phase in [game.PACK, game.FIGHT, game.PAY]: return
	var S: Vector2 = hud.view.size
	if playing < 0:
		var i := near(h)
		if h != null and inside(h.position) and tickets > 0: Px.write(on_, Vector2(S.x - 8, 54), "%d tickets" % tickets, hud.c("gold", 2), 1, 2, Look.ink())
		if i < 0: return
		if D.cabs[i].id == "band" and _show >= 0.: return
		var id: String = D.cabs[i].id; var words: String = "{use} " + NAMES.get(id, Upper.NAMES.get(id, Loft.NAMES.get(id, ""))); if Upper.NAMES.has(id): upper.paint_near(on_, hud, id)
		var q := Vector2(S.x / 2., S.y - 62).round(); var w := Hands.long(words); Px.panel(on_, Rect2((q - Vector2(w / 2. + 6, 5)).round(), Vector2(w + 12, 16)), Look.ink(), hud.c("gold", 2)); Hands.line(on_, q, words, hud.c("pale", 2), 1); return
	if on: on.paint(on_, hud); return
	# The big one takes the whole picture, with as much of its cabinet round it as there's room for
	var k := smoothstep(.75, 1.05, _since); if k <= 0.: return
	var ink := Look.ink(); on_.draw_rect(Rect2(0, 0, S.x, S.y), Color(ink, k)); if k < 1.: return
	var at := ((S - Vector2(320, 200)) / 2.).round() + Vector2(0, -6); for q in [[14, "plum2", 1], [11, "gold", 1], [9, "plum2", 0], [4, "dark", 0]]: on_.draw_rect(Rect2(at - Vector2(q[0], q[0]), Vector2(320 + q[0] * 2, 200 + q[0] * 2)), hud.c(q[1], q[2]))
	on_.draw_texture_rect(_glass.get_texture(), Rect2(at, Vector2(320, 200)), false); Hands.line(on_, Vector2(S.x / 2., S.y - 13), "{move} Hop about   {hit} Hit   {jump} Jump   {shield} Your gift   {use} Leave", hud.c("pale", 2), 1, ink)
