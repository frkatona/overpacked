class_name Wood
extends Node3D
## The small wardrobe in the yard, and the winter on the other side of it: a clearing among hat-stands, high over the yard where nobody can see it, with a lion in it.
## Whoever has walked through is in a fight of its own that takes the place of the round. What is true of the fight is in game.gd; here is the place.

const Y := 100.
const R := 17.4               # as far as anybody can go
const TRUNKS := [45., 135., 225., 315.]
const STUMPS := [90., 210., 330.]
const LAMPS := [30., 90., 150., 210., 330.]
const TOP := 1.12             # of the trunks
## Something to pick up, for a while: what it's called, what it does, how long, and how long until there's another.
const BOONS := [["Skates", "You run a third faster"], ["Metronome", "You swing a third faster"], ["Pocket watch", "Everything is ready again sooner"]]
const LASTS := 11.
const AGAIN := 20.
static var it: Wood
static var closet_at := Transform3D()

var game: Node
var arena: Arena
var open := false
var _model: Node3D
var _closet: Node3D
var _doors := []
var _swung := 0.
var _shut: CollisionShape3D
var _springs := []
var _post: Node3D
var _snow: CPUParticles3D
var _drift: CPUParticles3D
var _boons := []              # {node, spot, back}
var _spikes: Node3D
var _icicle: Node3D
var _rest := []
var _half := 0
var here := false

static func pol(a: float, r: float, y := 0.) -> Vector3: return Vector3(cos(deg_to_rad(a)) * r, y, -sin(deg_to_rad(a)) * r)
static func middle() -> Vector3: return Vector3(0, Y, 0)
static func inside(p: Vector3) -> bool: return p.y > 60.
static func spot(n: int) -> Vector3: return pol(270. + (n - 1.5) * 9., 14.6, Y + .05)
## Out of the trunks, unless it's over them, and not into the trees.
static func push_out(p: Vector3, r: float) -> Vector3:
	var v := Vector2(p.x, p.z).limit_length(R - r)
	if p.y < Y + TOP - .1: for a in TRUNKS: var q := pol(a, 9.5); var d := v - Vector2(q.x, q.z); if d.length() < 1.15 + r: v = Vector2(q.x, q.z) + (d.normalized() if d.length() > .01 else Vector2.RIGHT) * (1.15 + r)
	return Vector3(v.x, p.y, v.y)
static func ground(p: Vector3) -> float:
	for a in TRUNKS: var q := pol(a, 9.5); if p.y > Y + TOP - .3 and Vector2(p.x - q.x, p.z - q.z).length() < 1.: return Y + TOP
	return Y

func setup(a: Arena) -> void:
	it = self; arena = a; game = a.get_parent(); _model = load("res://models/wood.glb").instantiate(); Look.dress(_model, false)
	var take := func(n: String) -> Node3D: var q: Node3D = _model.find_child(n, true, false); q.get_parent().remove_child(q); q.owner = null; return q
	_closet = take.call("Closet"); _icicle = take.call("Icicle"); _spikes = take.call("Spikes"); var boons := [take.call("Boon0"), take.call("Boon1"), take.call("Boon2")]; var back: Node3D = take.call("Back"); add_child(_model); _model.position = middle(); _post = _model.find_child("Post", true, false)
	# In the yard, against the fence, between two stacks of cases. There is nothing about it
	add_child(_closet); var p := pol(311., 17.1); _closet.transform = Transform3D(Basis(Vector3.UP, atan2(p.x, p.z)), p); closet_at = _closet.transform; for n in ["ClosetL", "ClosetR"]: _doors.append(_closet.find_child(n, true, false))
	_drift = Fx.lasting(_closet, Vector3(0, .15, -.5), "pale:2", 0, 5, 2.2, .06, Vector3(0, .1, -.5), .35, .2)
	add_child(back); var by := pol(236., 18.2, Y); back.transform = Transform3D(Basis(Vector3.UP, atan2(by.x, by.z)), by);   # to one side, or it would stand between them and the camera for n in ["BackL", "BackR"]: back.find_child(n, true, false).rotation.y = 1.9 if n == "BackL" else -1.9
	for n in LAMPS: var o := OmniLight3D.new(); o.light_color = Color(0, 1, 0); o.light_energy = 2.2; o.omni_range = 8.5; o.omni_attenuation = 1.1; o.position = pol(n, 17.3, Y + 3.2); add_child(o)
	for i in 3: var h := Node3D.new(); add_child(h); h.position = pol(STUMPS[i], 12.2, Y + 1.15); h.add_child(boons[i]); boons[i].position = Vector3.ZERO; boons[i].scale = Vector3.ONE * 2.1; h.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _boons.append({node = h, spot = h.position, back = 0., glow = Fx.lasting(h, Vector3.ZERO, "gold:2", 3, 8, 1.1, .2, Vector3.UP * .8, .7)})
	_snow = CPUParticles3D.new(); _snow.mesh = QuadMesh.new(); _snow.material_override = Fx._form(1); _snow.amount = 190; _snow.lifetime = 5.; _snow.preprocess = 4.; _snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; _snow.emission_box_extents = Vector3(22, 1, 22); _snow.position = middle() + Vector3.UP * 12.; _snow.direction = Vector3(.5, -1, .2); _snow.spread = 16.; _snow.gravity = Vector3.ZERO; _snow.initial_velocity_min = 2.4; _snow.initial_velocity_max = 3.8; _snow.scale_amount_min = .05; _snow.scale_amount_max = .13; _snow.color = Color("ffffff"); _snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_snow)
	for m in [[_model, 0], [_closet, 1], [back, 0]]:
		var chains := {}
		for n in m[0].find_children("Sp*", "Node3D", true, false):
			var key := str(n.name).get_slice("_", 1); if not chains.has(key): chains[key] = []
			chains[key].append(n)
		for k in chains: for n in chains[k]: n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		for k in chains: _springs.append({spring = Spring.of(m[0], chains[k]), root = m[0], at = m[0].transform * (chains[k][0] as Node3D).position, yard = m[1] == 1})
	var body := StaticBody3D.new(); body.collision_layer = 1; body.collision_mask = 0; add_child(body); var see := StaticBody3D.new(); see.collision_layer = 4; see.collision_mask = 0; add_child(see)
	var put := func(to: Node3D, s: Shape3D, at_: Vector3, yaw := 0.) -> void: var c := CollisionShape3D.new(); c.shape = s; c.position = at_; c.rotation.y = yaw; to.add_child(c)
	var floor_ := CylinderShape3D.new(); floor_.radius = 30.; floor_.height = 1.; put.call(body, floor_, middle() + Vector3.DOWN * .5)
	for i in 28: var w := BoxShape3D.new(); w.size = Vector3(4.4, 9., .6); var q := pol(i * 360. / 28., R + .65, Y + 4.); put.call(see, w, q, atan2(q.x, q.z))
	for i in 4: var t := CylinderShape3D.new(); t.radius = 1.02; t.height = TOP; put.call(see, t, pol(TRUNKS[i], 9.5, Y + TOP / 2.))
	for i in 3: var t := CylinderShape3D.new(); t.radius = .38; t.height = .5; put.call(see, t, pol(STUMPS[i], 12.2, Y + .25))
	for q in [[-.79, 0., .1, .8], [.79, 0., .1, .8], [0., .42, 1.6, .1]]: var b := BoxShape3D.new(); b.size = Vector3(q[2], 2.4, q[3]); put.call(see, b, _closet.transform * Vector3(q[0], 1.2, q[1]), _closet.rotation.y)
	_shut = CollisionShape3D.new(); var d := BoxShape3D.new(); d.size = Vector3(1.6, 2.4, .1); _shut.shape = d; _shut.position = _closet.transform * Vector3(0, 1.2, -.42); _shut.rotation.y = _closet.rotation.y; see.add_child(_shut)
	show_in(false)
static func tidy() -> void: it = null
func _exit_tree() -> void: for n in [_icicle, _spikes]: if is_instance_valid(n): n.free()   # they were never in the tree
## One place or the other. Nobody can see both.
func show_in(on: bool) -> void:
	here = on; _model.visible = on; _snow.visible = on; _snow.emitting = on; for b in _boons: b.node.visible = on
	for c in get_children(): if c is OmniLight3D or str(c.name).begins_with("Back"): c.visible = on
	_closet.visible = not on; for c in arena.get_children(): if c is Node3D and c != self and not c is StaticBody3D: c.visible = not on
	if on: _post.visible = true; for b in _boons: b.back = 0.
func icicle() -> Node3D: return _icicle.duplicate()
func spikes() -> Node3D: return _spikes.duplicate()

# The wardrobe ------------------------------------------------------------------------------------

func _local(p: Vector3) -> Vector3: return closet_at.affine_inverse() * p
func near(h: Hero) -> bool:
	if h == null or h.down or here or h.aboard or absf(h.position.y) > 1.5: return false
	var l := _local(h.position); return absf(l.x) < 1.1 and l.z < 0. and l.z > -2.1
func why_not() -> String: return "It's locked. Something is leaning on it from the inside" if game.round_number % 5 == 0 else "It's only a wardrobe now" if game.wood_done else ""
func use(h: Hero) -> bool:
	if not near(h) or game.phase != game.FIGHT: return false
	if open: return false
	var no := why_not(); if no != "": game.hud.say(no); Sfx.play("nope", closet_at.origin); _swung = .06; return true
	game.wood_ask("open"); return true
func set_open(on: bool) -> void:
	if on == open: return
	open = on; _shut.set_deferred("disabled", on); Sfx.play("creak", closet_at.origin, 1., .8); if on: Sfx.play("coats", closet_at.origin); Fx.burst(game, closet_at * Vector3(0, 1., -.5), "pale:2", 16, 3.5, .14, .3); var h: Hero = game.me(); if h and h.position.distance_to(closet_at.origin) < 6.: game.hud.say("Coats. And behind the coats, a draught")
## Whether somebody has just gone in among the coats.
func entered(was: Vector3, now: Vector3) -> bool:
	if not open or here or now.y > 1.5: return false
	var a := _local(was); var b := _local(now); return absf(b.x) < .72 and a.z <= -.28 and b.z > -.28 or absf(b.x) < .7 and b.z > -.28 and b.z < .4
func says() -> String: return "{use} Open it" if not open and why_not() == "" else ""
func paint(on: CanvasItem, hud: Hud, h: Hero) -> void:
	if near(h) and game.phase == game.FIGHT and not open:
		var q: Vector3 = closet_at * Vector3(0, 1.75, -.5); if not game.camera.is_position_behind(q): var p: Vector2 = game.camera.unproject_position(q); Hands.line(on, p.round(), "{use} Try the door", hud.c("pale", 2), 1, Look.ink())
	if h == null or not here: return
	var y := 52.; for i in 3: if h.boons[i] > 0.: hud.bar(Rect2(9, y + 9, 44, 2), h.boons[i] / LASTS, "gold"); Px.write(on, Vector2(8, y), BOONS[i][0], hud.c("gold", 2), 1, 0, Look.ink()); y += 16.

# Every step ------------------------------------------------------------------------------------------

## What can be picked up is there for everybody: each has their own, like the coins.
func pick(h: Hero) -> void:
	if not here or h.down: return
	for i in 3:
		var b: Dictionary = _boons[i]; if Net.now() < b.back or h.position.distance_to(b.spot - Vector3.UP * .6) > 1.25: continue
		b.back = Net.now() + AGAIN; h.boons[i] = LASTS; Sfx.play("boon"); Fx.burst(game, b.spot, "gold:2", 14, 6., .2); Fx.ring(game, b.spot, 1.8, "gold:2", .3); Fx.star(game, b.spot, "pale:2", 1.4); game.hud.call_out(BOONS[i][0], "gold"); game.hud.say(BOONS[i][1]); game.did("boon", i, 0)
func _process(dt: float) -> void:
	var to := 1. if open else 0.; _swung = lerpf(_swung, to, 1. - exp(-dt * 5.)); _doors[0].rotation.y = 1.95 * _swung; _doors[1].rotation.y = -1.8 * _swung; _drift.emitting = _closet.visible and (open or why_not() == "")
	var eye: Vector3 = game.camera.global_position; _half = 1 - _half; _rest.resize(2)
	for i in _springs.size():   # half of them each time, since there are a good many
		var s: Dictionary = _springs[i]; if s.yard == here or i % 2 != _half or s.yard and s.at.distance_squared_to(eye) > 900.: continue
		s.spring.step(dt * 2., s.root.global_transform, Arena.wind(s.at) + (Vector3(0, 0, 0) if not s.yard or not open else (closet_at.basis * Vector3(0, 0, -4.)) * (1. + .5 * sin(Net.now() * 3.))))
	if not here: return
	var t := Net.now()
	for i in 3: var b: Dictionary = _boons[i]; var there: bool = t >= b.back; b.node.visible = there; b.node.rotation.y = t * 1.6 + i; b.node.position = b.spot + Vector3.UP * sin(t * 2.2 + i) * .09; if i == 1: b.node.get_child(0).get_child(0).rotation.z = sin(t * 7.) * .5
