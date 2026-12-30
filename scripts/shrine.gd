class_name Shrine
extends Node3D
## The grotto on the hill, after a real one: Saint Anthony, who is asked for lost things. Whoever kneels there lights a candle, and the candle keeps the place: the round, and
## everybody's bag as it is. When the last life is gone the game can go back to it instead of to the beginning, on another day too, since it is written down in a file.
## What is true of a candle is in game.gd ("The candles"). Here is the place, what it looks like, and the file.

const CANDLES := 3            # to every ten rounds
const LONG := 1.5             # on your knees before it burns
static var it: Shrine

var game: Node
var model: Node3D
var _flames := []
var _wax := []
var _lantern: Node3D
var _lantern_lit: Node3D
var _light: OmniLight3D
var _glow := 0.               # how far the light has come up
var _springs := []
var _smoke: CPUParticles3D
var _motes: CPUParticles3D
var _half := 0
var _new := 9.                # since the last one was lit

func setup(a: Arena, body: Node3D, see: Node3D) -> void:
	it = self; game = a.get_parent(); model = load("res://models/shrine.glb").instantiate(); Look.dress(model, false); add_child(model)
	for i in CANDLES: _flames.append(model.find_child("Flame%d" % i, true, false)); _wax.append(model.find_child("Wax%d" % i, true, false))
	for n in _flames: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visible = false; n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_lantern = model.find_child("Lantern", true, false); _lantern_lit = model.find_child("LanternLit", true, false); _lantern_lit.visible = false
	_light = OmniLight3D.new(); _light.light_color = Color(0, 1, 0); _light.light_energy = 0.; _light.omni_range = 3.3; _light.omni_attenuation = 1.3; add_child(_light); _light.position = place(-.25, .95, 1.55); _light.visible = false
	_smoke = Fx.lasting(self, place(-.4, 1.45, 1.4), "pale:2", 1, 4, 1.8, .05, Vector3.UP * .4, .05, .1); _smoke.emitting = false; _motes = Fx.lasting(self, place(0, .6, 1.5), "gold:2", 3, 7, 2.6, .055, Vector3.UP * .35, .9, .2); _motes.emitting = false
	var chains := {}
	for n in model.find_children("Sp*", "Node3D", true, false):
		var key := str(n.name).get_slice("_", 1); if not chains.has(key): chains[key] = []
		chains[key].append(n)
	for k in chains: for n in chains[k]: n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for k in chains: _springs.append({spring = Spring.of(model, chains[k]), at = (chains[k][0] as Node3D).position, inside = Arena.hill_local((chains[k][0] as Node3D).position).x > 23.2})
	_shapes(body, see)
static func tidy() -> void: it = null
## Somewhere in the grotto, as whoever stands before it sees it: to the right, further in, up from its floor.
static func place(right: float, deep: float, up: float) -> Vector3: return Arena.hill_world(Vector2(22.9 + deep, right), Arena.hill.floor + up)
static func knees() -> Vector3: return Arena.hill_world(Vector2(Arena.hill.kneel[0], Arena.hill.kneel[1]), Arena.hill.floor)
static func towards() -> float: var d := Arena.hill_world(Vector2(1, 0), 0.); return atan2(-d.x, -d.z)
## Where a round begins while a candle burns, at the foot of the steps, and where whoever fell off the edge finds themselves.
static func foot(n: int) -> Vector3: return Arena.hill_world(Vector2(15.7 - .5 * absf(n - 1.5), (n - 1.5) * 1.25), .05)
## The stones of the roof don't hold anybody: whoever lands there slides off to the front, or nothing on foot could ever reach them.
static func loose(p: Vector3) -> Vector3: var l := Arena.hill_local(p); return Arena.hill_world(Vector2(-10., 0), 0.) if p.y > Arena.hill.floor + 3. and p.y < 9. and l.x > 22.5 and l.x < 26.3 and absf(l.y) < 2.8 else Vector3.ZERO
static func top_step() -> Vector3: return Arena.hill_world(Vector2(20.1, 0), Arena.hill_height(Vector2(20.1, 0)) + .1)

func _put(to: Node3D, s: Shape3D, l: Vector2, y: float, tilt := 0.) -> void: var c := CollisionShape3D.new(); c.shape = s; c.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(Arena.hill.a)) * Basis(Vector3.BACK, tilt), Arena.hill_world(l, y)); to.add_child(c)
func _box(to: Node3D, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void: var b := BoxShape3D.new(); b.size = Vector3(x1 - x0, z1 - z0, y1 - y0); _put(to, b, Vector2((x0 + x1) / 2., (y0 + y1) / 2.), (z0 + z1) / 2.)
func _hull(to: Node3D, pts: Array) -> void:
	var s := ConvexPolygonShape3D.new(); var v := PackedVector3Array(); for q in pts: v.append(Arena.hill_world(Vector2(q[0], q[1]), q[2]))
	s.points = v
	var c := CollisionShape3D.new(); c.shape = s; to.add_child(c)
func _shapes(body: Node3D, see: Node3D) -> void:
	var H: Dictionary = Arena.hill; var F: float = H.floor; var edge := func(x: float, z: float, b_: float) -> Array: return [[x, -b_, z], [x, b_, z], [x, -b_, -.7], [x, b_, -.7]]
	var w := func(x: float) -> float: return Arena.along(H.wide, x)
	_hull(body, edge.call(16.9, 0., w.call(16.9)) + edge.call(19.75, 1.19, w.call(19.75))); _hull(body, edge.call(19.75, 1.19, w.call(19.75)) + edge.call(21.65, 1.36, w.call(21.65))); _hull(body, edge.call(21.65, 1.36, w.call(21.65)) + edge.call(24., 1.36, w.call(24.)) + edge.call(26., 1.3, w.call(26.)) + edge.call(27.4, 1.1, w.call(27.4)))
	_hull(body, edge.call(21.6, 1.3, 1.7) + edge.call(22., F, 1.7) + edge.call(22.9, F, 1.7)); _box(body, 22.85, 25.9, -2.4, 2.4, .6, F)
	for b in H.blocks.slice(0, 3): _box(body, b[0], b[1], b[2], b[3], F - .3, F + 3.6)
	_box(body, 22.9, 25.9, -1.5, 1.5, F + 3.05, F + 3.6); for k in [-1., 1.]: _box(body, 22.9, 25.9, minf(k * 1.5, k * .95), maxf(k * 1.5, k * .95), F + 2.55, F + 3.1)
	_box(see, 24.25, 25.2, -1.1, 1.1, F, F + .95); _box(body, 24.35, 25.1, -.45, .45, F, F + 2.8);   # the saint himself, so that no camera goes through him
	_box(see, 22.6, 23.05, -.48, .48, F, F + 1.); _box(see, 23.1, 23.75, -1.45, -.85, F, F + .5); _box(see, 24., 24.5, .65, 1.4, F, F + 1.2)
	for i in H.rail.size() - 1: var a: Array = H.rail[i]; var b: Array = H.rail[i + 1]; var s := BoxShape3D.new(); s.size = Vector3(Vector2(b[0] - a[0], b[1] - a[1]).length(), .95, .07); _put(see, s, Vector2((a[0] + b[0]) / 2., 1.02), (a[1] + b[1]) / 2. + .47, atan2(b[1] - a[1], b[0] - a[0]))
	var t := CylinderShape3D.new(); t.radius = .24; t.height = 3.2; _put(see, t, Vector2(20.6, 3.75), 2.6)

# Kneeling ------------------------------------------------------------------------------------------

func near(h: Hero) -> bool:
	if h == null or h.down or h.aboard or game.wood or not is_visible_in_tree(): return false
	var l := Arena.hill_local(h.position); return l.x > 21.2 and l.x < 22.8 and absf(l.y) < 1.15 and h.position.y > 1. and h.position.y < 2.6
func why_not() -> String: return "It is burning. It keeps round %d" % game.candle.round if game.candle.get("round", 0) == game.round_number and game.candle.get("act", 1) == game.act else "The candles are all burnt down" if game.candles <= 0 else ""
func use(h: Hero) -> bool:
	if near(h) and game.phase == game.PACK: game.hud.say("He's listening. The candles are for when there's trouble"); return true
	if not near(h) or game.phase != game.FIGHT: return false
	if h.kneel >= 0.: return true
	var no: String = why_not(); if no != "": game.hud.say(no); Sfx.play("nope", knees(), .7); return true
	h.kneel_down(); return true
## What shows once one is lit, or has gone out, or nobody has lit any.
func show_candle() -> void:
	var c: Dictionary = game.candle; var used: int = CANDLES - game.candles; for i in CANDLES: _wax[i].visible = i >= used or i == c.get("slot", -1); _flames[i].visible = i == c.get("slot", -1)
	_lantern.visible = true; _lantern_lit.visible = not c.is_empty(); _smoke.emitting = false; _motes.emitting = not c.is_empty()
## The moment itself.
func lit(slot: int) -> void:
	show_candle(); _new = 0.; var f: Node3D = _flames[clampi(slot, 0, CANDLES - 1)]; f.scale = Vector3.ONE * .05; var w := f.create_tween(); w.tween_property(f, "scale", Vector3(1.7, 2.6, 1.7), .16).set_delay(.1); w.tween_property(f, "scale", Vector3.ONE, .5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	var at := f.global_position; _smoke.position = at + Vector3.UP * .2; Sfx.play("match", at); Sfx.play("candle", at); Fx.star(game, at, "glow:2", .8, .3); Fx.sparks(game, at, Vector3.UP, "gold:2", 8, 4., .07, 60.)
	get_tree().create_timer(.42).timeout.connect(func():
		var o := place(0, .2, 0); Fx.ring(game, o + Vector3.UP * .1, 5.5, "gold:2", .8, .1); Fx.burst(game, place(0, .9, 2.5), "gold:2", 20, 3.4, .1, .3, 3); Fx.papers(game, place(0, .4, 2.6), Vector3.UP * 3. + (place(0, -1, 0) - place(0, 0, 0)) * 3., 9, 4, "pale:2", 2.6); Arena.blast(o, 6., 5.))
func paint(on: CanvasItem, hud: Hud, h: Hero) -> void:
	if game.phase in [game.FIGHT, game.PAY]:   # one little candle for each, under the lives
		var S: Vector2 = hud.view.size; for i in CANDLES: var burns: bool = i == game.candle.get("slot", -1); var there: bool = i >= CANDLES - game.candles or burns; var q := Vector2(S.x - 13 - i * 12, 34); on.draw_rect(Rect2(q - Vector2(1, 1), Vector2(5, 7)), Look.ink()); on.draw_rect(Rect2(q, Vector2(3, 5)), hud.c("pale" if there else "dark", 2 if there else 1)); if burns: on.draw_rect(Rect2(q + Vector2(-1, -5), Vector2(5, 5)), Look.ink()); on.draw_rect(Rect2(q + Vector2(0, -4 + int(Net.real() * 7.) % 2), Vector2(3, 3)), hud.c("gold", 2))
	if game.phase != game.FIGHT or h == null or not near(h) or _new < 4.2 and h.kneel < 0.: return
	var S: Vector2 = hud.view.size; var no: String = why_not()
	if h.kneel >= 0.:
		if h.kneel < LONG and no == "": Px.write(on, Vector2(S.x / 2., S.y - 66), "Saint Anthony, find what is lost", hud.c("pale", 2), 1, 1, Look.ink()); hud.bar(Rect2(S.x / 2. - 40, S.y - 52, 80, 4), h.kneel / LONG, "gold")
		return
	var words := "{use} Light a candle" if no == "" else no; var w: float = Hands.long(words) if no == "" else float(Px.wide(words)); var q := Vector2(S.x / 2., S.y - 62).round(); Px.panel(on, Rect2((q - Vector2(w / 2. + 6, 5)).round(), Vector2(w + 12, 16)), Look.ink(), hud.c("gold", 2))
	if no == "": Hands.line(on, q, words, hud.c("pale", 2), 1)
	else: Px.write(on, q, words, hud.c("pale", 2), 1, 1)

func _process(dt: float) -> void:
	visible = not game.wood or not game.arena.wood.here; if not visible: return
	_new += dt; var burns: bool = not game.candle.is_empty(); _glow = lerpf(_glow, 1. if burns else 0., 1. - exp(-dt * 3.)); _light.visible = _glow > .02
	var t := Net.real(); var flick := 1. + .07 * sin(t * 9.) + .05 * sin(t * 23.); _light.light_energy = _glow * .8 * flick * (1. + 1.5 * maxf(0., 1. - _new * .8)); _light.omni_range = 3.3 + 1.6 * maxf(0., 1. - _new * .8)
	if burns and _new > .8: var f: Node3D = _flames[clampi(game.candle.get("slot", 0), 0, CANDLES - 1)]; f.scale = Vector3(1. + .1 * sin(t * 17.), 1. + .2 * sin(t * 11.) + .1 * sin(t * 29.), 1. + .1 * sin(t * 17.))
	var eye: Vector3 = game.camera.global_position; _half = 1 - _half
	for i in _springs.size(): var s: Dictionary = _springs[i]; if i % 2 == _half and s.at.distance_squared_to(eye) < 900.: s.spring.step(dt * 2., Transform3D(), Arena.wind(s.at) * (.12 if s.inside else .6))   # hardly any of it gets in

# The file -------------------------------------------------------------------------------------------------

static func _path() -> String: return Net.cfg.replace(".cfg", "_candle%s.cfg" % str(Net.args.get("shelf", "")))   # several copies on one computer each need a file
static func write_down(d: Dictionary) -> void: var f := ConfigFile.new(); f.set_value("candle", "kept", d); f.save(_path())
## What the last candle on this computer keeps, or nothing.
static func read_back() -> Dictionary:
	var f := ConfigFile.new(); if f.load(_path()) != OK: return {}
	var d: Variant = f.get_value("candle", "kept", {}); if not d is Dictionary: return {}
	for k in ["run", "round", "act", "left", "slot", "pack"]: if not d.has(k): return {}
	return d if d.round is int and d.round > 0 and d.pack is Dictionary else {}
static func snuff(run: int) -> void: if read_back().get("run", -1) == run: DirAccess.remove_absolute(ProjectSettings.globalize_path(_path()))
