class_name Arena
extends Node3D
## The island. Heroes collide with bodies made here. Monsters don't: they walk on the same shapes by arithmetic, and leap from zone to zone along a map of which can
## be reached from which. Zone 0 is the ground with the carousel, 1 the top of the tower, and from 2 on the platforms.

static var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://arena.json"))
static var _way := []          # _way[from][to] is the next zone on the way there
var movers := []
var _carousel: Node3D
var _steam := []
var _shade: Node3D          # Mr. Loomis, in the painted window
var doors: Doors
var train: Train
var wood: Wood
var shrine: Shrine
var town: Town
var thursday: Thursday
var line: Line
var deacon: Deacon
var evening: Evening
var pads: Pads
var signs: Signs
static var hill: Dictionary = data.hill       # the one with the shrine on it, which counts as a part of the ground
var _steps := []             # the escalator's, down and up
var _springs := []           # {spring, at, far}: everything that hangs in the yard
var _gusts := -1
var _lamps := []
static var u: Dictionary = data.under
static var STATION: int = data.plats.size() + 2      # the zones underneath, after the ground, the tower and what there is to climb
static var TRACK: int = STATION + 1
static var STAIR: int = STATION + 2
static var WOOD: int = STATION + 3                   # and what is on the other side of the small wardrobe
static var BOARDS: int = STATION + 4                 # the trestle to Wednesday, its ground, and after that everything there is to climb on there (town.gd)
static var TOWN: int = STATION + 5
static var THU: int = TOWN + 1 + Town.data.decks.size()   # and across the track from it, Thursday
static var ZONES: int = THU + 4                      # and the three stations of the high line: Monday, Sunday, Saturday (line.gd)
static var _blasts := []     # {at, r, power, t}
static var _walkers := []    # {at, v}: whoever stirs the air, this frame
static var _way_big := []    # for whoever doesn't fit into a trunk

func _ready() -> void:
	Town.extend(); Line.extend(); var model: Node3D = load("res://models/yard.glb").instantiate(); Look.dress(model, false); add_child(model)
	_carousel = model.find_child("Carousel"); _shade = model.find_child("Shade")
	var trolley: Node3D = model.find_child("Trolley"); var pad: Node3D = model.find_child("Pad"); model.find_child("Fog").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for l in data.lamps: var o := OmniLight3D.new(); o.position = Vector3(l[0], l[1], l[2]) * Vector3(.96, 1, .96); o.light_color = Color(0, 1, 0); o.light_energy = 2.2; o.omni_range = 6.5; o.omni_attenuation = 1.2; add_child(o)
	var body := StaticBody3D.new(); body.collision_layer = 1; body.collision_mask = 0; add_child(body)
	_ground_shapes(body); var see := StaticBody3D.new(); see.collision_layer = 4; see.collision_mask = 0; add_child(see); _under_shapes(body, see); Doors.setup(); doors = Doors.new(); add_child(doors)
	_lay_steps(model.find_child("Step")); train = Train.new(); add_child(train); train.setup(self, model)
	for k in Doors.all:
		var t: Node3D = model.find_child(k.trunk); var q: Node3D = t if not t.has_meta("used") else t.duplicate(); t.set_meta("used", true); if q.get_parent() == null: model.add_child(q)
		q.transform = Transform3D(Basis((k.up as Vector3).cross(-(k.out as Vector3)).normalized(), k.up, -(k.out as Vector3)), k.foot)
	wood = Wood.new(); add_child(wood)
	for l in u.lamps: var o := OmniLight3D.new(); o.position = Vector3(l[0], l[1], l[2]); o.light_color = Color(0, 1, 0); o.light_energy = 2.6; o.omni_range = 7.5; o.omni_attenuation = 1.1; add_child(o); _lamps.append(o)
	var chains := {}
	for n in model.find_children("Sp*", "Node3D", true, false):
		var key := str(n.name).get_slice("_", 0) + str(n.name).get_slice("_", 1); if not chains.has(key): chains[key] = []
		chains[key].append(n)
	for k in chains: _springs.append({spring = Spring.of(model, chains[k]), at = chains[k][0].position, far = 0.}); for n in chains[k]: n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Fx.lasting(self, under_world(Vector2(u.e0 - .5, 0), u.floor + .1), "pale:2", 1, 3, 1.1, .22, Vector3.UP * .5, 1.2); for q in [[3.1, -7.], [6.8, 2.2], [-2.2, 6.4]]: Fx.lasting(self, under_world(Vector2(q[0], q[1]), u.ceil - .3), "glow2:2", 0, 1, .95, .07, Vector3.DOWN * 4., .02)   # it drips
	_shape(body, _cylinder(data.tower.r, data.tower.top + 1.), Vector3(0, data.tower.top / 2. - .5, 0))
	var ring := ConcavePolygonShape3D.new(); ring.set_faces(_ring_faces()); _shape(body, ring, Vector3.ZERO)
	for p in data.plats:
		var b := BoxShape3D.new(); b.size = Vector3(p.hx * 2, p.top + 1., p.hz * 2); _shape(body, b, Vector3(p.x, p.top / 2. - .5, p.z), deg_to_rad(p.yaw))
	for m in data.movers:
		var a := AnimatableBody3D.new(); a.sync_to_physics = false; a.collision_layer = 1; a.collision_mask = 0; a.rotation.y = deg_to_rad(m.yaw)
		var b := BoxShape3D.new(); b.size = Vector3(m.hx * 2, .3, m.hz * 2); _shape(a, b, Vector3(0, -.15, 0)); a.add_child(trolley.duplicate()); a.get_child(1).position = Vector3.ZERO; add_child(a); movers.append(a)
	trolley.queue_free()
	for p in data.pads.filter(func(q): return not q.has("town")): var n: Node3D = pad.duplicate(); n.position = Vector3(p.x, 0, p.z); add_child(n); p.node = n
	pad.queue_free()
	for l in data.lamps: Fx.lasting(self, Vector3(l[0], l[1] + .2, l[2]), "glow:2", 1, 4, 2.4, .1, Vector3.UP * .5, .45, 3.)   # moths
	for i in 4: var a := i * TAU / 4. + .5; _steam.append(Fx.lasting(self, Vector3(cos(a) * 7.5, .2, sin(a) * 7.5), "pale:2", 1, 7, 1.5, .55, Vector3(cos(a) * .5, 1.6, sin(a) * .5), .25)); _steam[-1].emitting = false
	shrine = Shrine.new(); add_child(shrine); shrine.setup(self, body, see); thursday = Thursday.new(); add_child(thursday); thursday.setup(self); town = Town.new(); add_child(town); town.setup(self, body, see); line = Line.new(); add_child(line); line.setup(self, body, see); deacon = Deacon.new(); add_child(deacon); deacon.setup(self); map(); wood.setup(self); evening = Evening.new(); add_child(evening); evening.setup(self); pads = Pads.new(); add_child(pads); pads.setup(); signs = Signs.new(); add_child(signs); signs.setup(get_parent())
## Lets go of everything, as the game shuts down.
static func tidy() -> void: _blasts.clear(); _walkers.clear()
func _shape(to: Node3D, s: Shape3D, at: Vector3, yaw := 0.) -> void: var c := CollisionShape3D.new(); c.shape = s; c.position = at; c.rotation.y = yaw; to.add_child(c)
## The ground is a disc with a hole in it, in four pieces round the hole, each of them bulging.
func _ground_shapes(body: Node3D) -> void:
	var rim: float = data.ground - .1; var cuts := [[Vector2(-1, 0), -u.hole], [Vector2(1, 0), u.e1], [Vector2(0, 1), u.ew], [Vector2(0, -1), u.ew]]
	for k in 4:
		var poly := PackedVector2Array(); for i in 72: poly.append(Vector2.from_angle(i * TAU / 72.) * rim)
		poly = _clip(poly, cuts[k][0], cuts[k][1])
		if k > 1: poly = _clip(_clip(poly, Vector2(1, 0), u.hole), Vector2(-1, 0), -u.e1)
		if poly.size() < 3: continue
		var pts := PackedVector3Array(); for v in poly: pts.append(under_world(v, 0.)); pts.append(under_world(v, -.7))
		var c := ConvexPolygonShape3D.new(); c.points = pts; _shape(body, c, Vector3.ZERO)
## What is left of an outline on the far side of a line: where p.n >= d.
static func _clip(poly: PackedVector2Array, n: Vector2, d: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in poly.size():
		var a := poly[i]; var b := poly[(i + 1) % poly.size()]; var x := a.dot(n) - d; var y := b.dot(n) - d
		if x >= 0.: out.append(a)
		if (x >= 0.) != (y >= 0.): out.append(a.lerp(b, x / (x - y)))
	return out
func _box(to: Node3D, u0: float, u1: float, w0: float, w1: float, y0: float, y1: float) -> void: var b := BoxShape3D.new(); b.size = Vector3(u1 - u0, y1 - y0, w1 - w0); _shape(to, b, under_world(Vector2((u0 + u1) / 2., (w0 + w1) / 2.), (y0 + y1) / 2.), deg_to_rad(u.yaw))
## Hard walls stop the camera too. Rails and the wall round the hole don't.
func _under_shapes(body: Node3D, see: Node3D) -> void:
	_box(body, u.s0, u.s1 + .6, -u.sw, u.sw, u.floor - .9, u.floor); _box(body, u.t0, u.s0 + .1, -u.tw, u.tw, u.bed - .6, u.bed); _box(body, u.t0 - .6, u.t0, -u.tw, u.tw, u.bed, u.ceil); _box(body, u.t0, u.s1 + .4, -u.tw, u.tw, u.ceil, u.ceil + .28)
	for k in [-1., 1.]:
		var a: float = minf(k * u.sw, k * u.tw); var b: float = maxf(k * u.sw, k * u.tw); _box(body, u.s0, u.s0 + .5, a, b, u.bed, u.ceil); _box(body, u.s0, u.s1 + .4, minf(k * u.sw, k * (u.sw + .4)), maxf(k * u.sw, k * (u.sw + .4)), u.floor, u.ceil)
		_box(body, u.s1, u.s1 + .4, minf(k * u.ew, k * u.sw), maxf(k * u.ew, k * u.sw), u.floor, u.ceil); _box(body, u.s1, u.e1 + .1, minf(k * u.ew, k * (u.ew + .3)), maxf(k * u.ew, k * (u.ew + .3)), u.floor, -.02); _box(see, u.hole, u.e1 + .1, minf(k * (u.ew + .08), k * (u.ew + .34)), maxf(k * (u.ew + .08), k * (u.ew + .34)), 0., .85)
	_box(see, u.hole - .25, u.hole + .02, -u.ew - .3, u.ew + .3, 0., .85)
	for k in [-u.ew + .1, 0., u.ew - .1]: _box(see, u.e1 - .1, u.e1 + .6, k - .11, k + .11, 0., .85); _box(see, u.e0 - 1.65, u.e0, k - .11, k + .11, u.floor, u.floor + .7)
	_box(see, data.desk.u - .28, data.desk.u + .28, -data.desk.half - .05, data.desk.half + .05, u.floor, u.floor + .72)
	# The line goes on both ways, and whoever likes can walk it: over the valley, and in under the office
	_box(body, data.train.u - 2.3, data.train.u + 2.3, u.tw, data.train.deck, u.bed - .6, u.bed); _box(body, u.t0 - .4, u.s0 + .4, -data.train.tube, -u.tw, u.bed - .6, u.bed); _box(body, u.t0 - .4, u.s0 + .4, -data.train.tube, -u.tw, u.ceil, u.ceil + .3); var mon: Array = Line.D.zones[0].rects[0]   # it comes out again at the far end, and Monday opens off it
	for q in [[u.t0 - .4, u.t0, -data.train.tube, -u.tw, u.ceil], [u.s0, u.s0 + .4, -data.train.tube, mon[2], u.ceil], [u.s0, u.s0 + .4, mon[2], mon[3], u.floor - .02], [u.s0, u.s0 + .4, mon[3], -u.tw, u.ceil]]: _box(body, q[0], q[1], q[2], q[3], u.bed, q[4])
	for q in [-2.3, 2.3]: _box(see, data.train.u + q - .15, data.train.u + q + .15, u.tw, data.train.deck, u.bed, u.bed + .45)
	for b in u.blocks: _box(body, b[0] - b[2], b[0] + b[2], b[1] - b[3], b[1] + b[3], b[4], b[5])
	var slope := atan2(-u.floor, u.e1 - u.e0); var long: float = Vector2(u.e1 - u.e0, u.floor).length() + .3   # it goes on a little under the platform, but not past the top, where it would be a step to trip over
	for q in [[body, 2. * u.ew, .6, -.3], [see, .26, 1., .5]]: var s := BoxShape3D.new(); s.size = Vector3(long, q[2], q[1]); var c := CollisionShape3D.new(); c.shape = s; c.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(u.yaw)) * Basis(Vector3.BACK, slope), under_world(Vector2((u.e0 + u.e1) / 2. - .15 * cos(slope), 0), u.floor / 2. - .15 * sin(slope)) + Vector3.UP * q[3] / cos(slope)); q[0].add_child(c)
	for d in data.doors:
		if d.out[1] > .7: continue
		var out := Vector3(d.out[0], 0, d.out[2]).normalized(); var x := Vector3.UP.cross(out); var foot := Vector3(d.at[0], d.at[1], d.at[2]); var turned := atan2(out.x, out.z)
		for q in [[0., -.78, 2. * d.w + .5, .16, d.h + .4, d.h / 2. + .1], [d.w + .13, -.36, .24, .72, d.h + .4, d.h / 2. + .1], [-d.w - .13, -.36, .24, .72, d.h + .4, d.h / 2. + .1], [0., -.36, 2. * d.w + .5, .72, .24, d.h + .26]]: var b := BoxShape3D.new(); b.size = Vector3(q[2], q[4], q[3]); _shape(body, b, foot + x * q[0] + out * q[1] + Vector3.UP * q[5], turned)
		for k in [-1., 1.]: var b := BoxShape3D.new(); b.size = Vector3(1.1, d.h + .4, .24); _shape(body, b, foot + x * k * (d.w + .24 + .27) + out * .52 + Vector3.UP * (d.h / 2. + .1), turned - k * deg_to_rad(62.))   # its doors, folded back
func _cylinder(r: float, h: float) -> CylinderShape3D: var c := CylinderShape3D.new(); c.radius = r; c.height = h; return c
func _ring_faces() -> PackedVector3Array:
	# Its edges slope, so that nobody has to jump onto it.
	var out := PackedVector3Array(); var R: Dictionary = data.ring; var prof := [[R.inner - .55, 0.], [R.inner, R.top], [R.outer, R.top], [R.outer + .55, 0.]]
	for i in 64:
		var a := i * TAU / 64.; var b := (i + 1) * TAU / 64.
		for k in 3:
			var p := Vector3(cos(a) * prof[k][0], prof[k][1], sin(a) * prof[k][0]); var q := Vector3(cos(b) * prof[k][0], prof[k][1], sin(b) * prof[k][0]); var r := Vector3(cos(b) * prof[k + 1][0], prof[k + 1][1], sin(b) * prof[k + 1][0]); var s := Vector3(cos(a) * prof[k + 1][0], prof[k + 1][1], sin(a) * prof[k + 1][0])
			out.append_array([p, r, q, p, s, r])
	return out

## Where a trolley is at a time: it waits a little at both ends.
static func mover_at(i: int, t: float) -> Vector3:
	var m: Dictionary = data.movers[i]; var w: float = .5 - .5 * cos(TAU * (t / m.period + m.phase)); w = smoothstep(.08, .92, w)
	return Vector3(m.a[0], m.a[1], m.a[2]).lerp(Vector3(m.b[0], m.b[1], m.b[2]), w)
func _physics_process(_d: float) -> void:
	for i in movers.size(): movers[i].position = mover_at(i, Net.now())
func _process(_d: float) -> void:
	for i in _steam.size(): _steam[i].emitting = fmod(Net.now() + i * 2.3, 9.2) < 1.4   # the turntable lets off steam, one side after another
	_carousel.rotation.y = fposmod(data.ring.turn * Net.now(), TAU)
	# Every so often he gets as far as standing up. On the last night he manages it.
	var q := fmod(Net.now(), 19.); var g := get_parent(); var up: float = 1. if g.has_method("last_fight") and g.last_fight() else smoothstep(11., 14.5, q) - smoothstep(16., 16.4, q); _shade.scale.y = 1. + .42 * up; _shade.rotation.z = sin(Net.now() * .7) * .03
	for p in data.pads: p.node.scale.y = lerpf(p.node.scale.y, 1., .12)
	_swing(_d); _run_steps()
static func on_ring(p: Vector3) -> bool: var r := Vector2(p.x, p.z).length(); return p.y < .6 and p.y > -.2 and r > data.ring.inner - .2 and r < data.ring.outer + .2

# Underneath ------------------------------------------------------------------------------

## u goes out along the escalator and w along the track.
static func under_local(p: Vector3) -> Vector2: return Vector2(p.x, p.z).rotated(deg_to_rad(u.yaw))
static func under_world(l: Vector2, y: float) -> Vector3: var v := l.rotated(-deg_to_rad(u.yaw)); return Vector3(v.x, y, v.y)
static func ramp(x: float) -> float: return clampf(u.floor + (x - u.e0) * -u.floor / (u.e1 - u.e0), u.floor, 0.)
static func in_hole(l: Vector2, more := 0.) -> bool: return l.x > u.hole - more and l.x < u.e1 + more and absf(l.y) < u.ew + more
static func is_under(p: Vector3) -> bool: return p.y < -.9 and not Town.here(p) and p.y > u.bed - 1.2 and under_inside(p)
static func under_inside(p: Vector3) -> bool: return Line.in_monday(p, .4) or inside(STATION, p, .4) or inside(TRACK, p, .4) or inside(STAIR, p, .4)
## Whether something has gone over the edge of everything, and isn't only down in the station.
static func lost(p: Vector3) -> bool: return p.y < -5. and not is_under(p) and not (p.y > -8. and Town.here(p))
static func zone_named(n: String) -> int:
	if n.begins_with("W:"): return Town.zone(n.substr(2))
	if n.begins_with("L:"): return Line.zone(n.substr(2))
	if n == "S": return STATION
	if n == "0": return 0
	for i in data.plats.size(): if data.plats[i].name == n: return i + 2
	return 0
## How fast the escalator takes whatever stands there: down on one side, up on the other.
static func belt(p: Vector3) -> Vector3:
	if Town.here(p): return Town.belt(p)
	var l := under_local(p); if absf(l.y) > u.ew or l.x < u.e0 or l.x > u.e1 or absf(p.y - ramp(l.x)) > .5: return Vector3.ZERO
	return under_world(Vector2(u.e1 - u.e0, 0), -u.floor).normalized() * u.belt * (-1. if l.y < 0. else 1.)
## The escalator's steps: one of them many times over. Each rises along the slope, and levels out at both ends, to come out of the floor below and go in under the plate above.
func _lay_steps(step: MeshInstance3D) -> void:
	var m: Mesh = step.mesh.duplicate(); for i in m.get_surface_count(): m.surface_set_material(i, step.get_surface_override_material(i))
	step.visible = false
	for k in 2:
		var q := MultiMesh.new(); q.transform_format = MultiMesh.TRANSFORM_3D; q.mesh = m; q.instance_count = roundi((u.e1 - u.e0) / .5) + 2; var n := MultiMeshInstance3D.new(); n.multimesh = q; n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(n); _steps.append(q)
	_run_steps()
## How high the top of a step is whose front edge is so far out.
static func step_top(x: float) -> float:
	var y: float = u.floor + (x - u.e0) * -u.floor / (u.e1 - u.e0) + .08; var hi := -.005; var lo: float = u.floor - .03
	y = minf(y, hi) - pow(maxf(0., .3 - absf(y - hi)), 2.) / 1.2; return maxf(y, lo)
func _run_steps() -> void:
	var s := fposmod(Net.now() * u.belt / Vector2(.5, -u.floor / 18.).length(), 1.) * .5
	for k in 2: for i in _steps[k].instance_count: var x: float = u.e0 - .5 + i * .5 + (s if k else .5 - s); _steps[k].set_instance_transform(i, Transform3D(Basis(), under_world(Vector2(x, .86 if k else -.86), step_top(x))))
## The head of the train along the track, or INF while there isn't one. It comes out of the valley and goes in under the office.
static func train_at(t: float) -> float: return Train.at(t)
## The camera stays on the platform while the train goes by, and a little before.
## The lintels over the hatches are straight and the hall is round, so their corners stand out from it further than the wall does. The camera goes round them.
static func clear_of_hall(eye: Vector3) -> Vector3:
	var r := Vector2(eye.x, eye.z).length(); var most: float = data.tower.r + .62 * (1. - smoothstep(.35, .8, absf(eye.y - 2.25)))
	return eye if r >= most or r < 1. or absf(eye.y - 2.25) > .8 else Vector3(eye.x * most / r, eye.y, eye.z * most / r)
static func clear_of_train(from: Vector3, eye: Vector3, t: float) -> Vector3:
	if not train_hits(eye, t + .35, .5) and not train_hits(eye, t, .5): return eye
	var a := Train.local(from, t).x; var b := Train.local(eye, t).x; var edge: float = data.train.wide + .45
	var far := -edge; if a < far and b > far: return from + (eye - from) * clampf((far - a) / (b - a), .15, 1.)   # or on the other side of it
	return from + (eye - from) * clampf((a - edge) / (a - b), .15, 1.) if a > edge and b < edge else eye
static func train_way() -> Vector3: return under_world(Vector2(0, -1), 0.)
static func train_hits(p: Vector3, t: float, wide := .3) -> bool:
	if train_at(t) == INF or p.y > 24.: return false
	var q := Train.local(p, t); return absf(q.x) < data.train.wide + wide and q.z > -.4 and q.z < Train.long() and q.y < data.train.high - .14 and q.y > -.74

# The hill ------------------------------------------------------------------------------------

## x goes outward up the steps, y to the right.
static func hill_local(p: Vector3) -> Vector2: return Vector2(p.x, p.z).rotated(deg_to_rad(hill.a))
static func hill_world(l: Vector2, y: float) -> Vector3: var v := l.rotated(-deg_to_rad(hill.a)); return Vector3(v.x, y, v.y)
static func along(tab: Array, x: float) -> float:
	if x <= tab[0][0]: return tab[0][1]
	for i in tab.size() - 1: if x <= tab[i + 1][0]: return lerpf(tab[i][1], tab[i + 1][1], (x - tab[i][0]) / (tab[i + 1][0] - tab[i][0]))
	return tab[-1][1]
static func on_hill(p: Vector3, margin := 0.) -> bool: var l := hill_local(p); return l.x > hill.x0 and l.x < hill.x1 + margin and absf(l.y) < along(hill.wide, l.x) + margin and p.y < 60.
static func hill_height(l: Vector2) -> float: var h := along(hill.high, l.x); return h if absf(l.y) < 2.4 and l.x < 25.95 else minf(h, along([[24., 1.36], [26., 1.3], [27.4, 1.1]], l.x))
## The nearest place up there, not inside the stones.
static func _on_hill_near(p: Vector3, margin: float) -> Vector3:
	var l := hill_local(p); l.x = minf(l.x, hill.x1 - margin); var w: float = along(hill.wide, l.x) - margin; l.y = clampf(l.y, -w, w); l = _round_stones(l, .5, 0.); return hill_world(l, hill_height(l))
## Out of the side of its walls. Whoever is too big for the arch finds it shut.
static func _round_stones(l: Vector2, r: float, y: float) -> Vector2:
	if l.x < 19. or l.x > 27.5: return l
	for i in hill.blocks.size() + 1:
		var b: Array = hill.blocks[i] if i < hill.blocks.size() else [22.9, 25.9, -2.4, 2.4]
		if i == hill.blocks.size() and r < 1.2 or y + .5 > (hill.tops[i] if i < hill.tops.size() else 5.) or l.x < b[0] - r or l.x > b[1] + r or l.y < b[2] - r or l.y > b[3] + r: continue
		var ways := [l.x - b[0] + r, b[1] + r - l.x, l.y - b[2] + r, b[3] + r - l.y]; var k := 0; for j in 4: if ways[j] < ways[k]: k = j
		if k == 0: l.x = b[0] - r
		elif k == 1: l.x = b[1] + r
		else: l.y = b[2] - r if k == 2 else b[3] + r
	return l
## Whoever is up there is reached by its foot, and whoever is down here from there; everything else goes over the edge. And its foot is reached between the cases and the signal
## box, from the middle of the yard, since the escalator is in the way for whoever comes round the outside.
static func by_foot(from: Vector3, goal: Vector3) -> Vector3:
	var a := hill_local(from); var b := hill_local(goal); var up_a: bool = a.x > 17.6 and on_hill(from, 1.); var up_b: bool = b.x > 17.6 and on_hill(goal, 1.)
	if up_a == up_b: return goal
	if up_a: return goal if b.x > 14. and absf(b.y) < 3.4 else hill_world(Vector2(15.6, clampf(a.y, -1.8, .8)), 0.)
	if a.x > 15. and absf(a.y) < 7.: return goal if absf(a.y) < 3. else hill_world(Vector2(16.4, clampf(a.y, -2.4, 2.4)), 0.)
	return hill_world(Vector2(16., -.4), 0.) if a.x > 8.2 and absf(a.y + .6) < 1.8 else hill_world(Vector2(8.9, -.6), 0.)

# Wind ------------------------------------------------------------------------------------

## Something has gone off: whatever hangs nearby is thrown away from it.
static func blast(at: Vector3, r: float, power: float) -> void: _blasts.append({at = at, r = r, power = power, t = Net.clock()}); if _blasts.size() > 12: _blasts.pop_front()
## How the air moves at a place: a breeze that turns, a gust that crosses the yard every so often, whoever runs past, blows, and the train.
static func wind(p: Vector3) -> Vector3:
	var t := Net.now(); var w := Vector3.ZERO; var under: bool = p.y < -.9 and not Town.here(p) or Wood.inside(p)
	if Wood.inside(p): var b := .6 + .5 * sin(t * .21); w = Vector3(cos(b), 0, sin(b)) * (3.2 + 2.2 * sin(t * .7 + p.x * .15) + 1.2 * sin(t * 2.9 + p.z * .4))
	if not under:
		var a := .8 + .5 * sin(t * .13); var d := Vector3(cos(a), 0, sin(a)); w = d * (1.3 + .8 * sin(t * .9 + p.x * .2) + .4 * sin(t * 2.3 + p.z * .3)); var front := fposmod(t, 13.) * 22. - 40.; var x := p.dot(d); w += d * 9. * exp(-pow((x - front) / 7., 2.))
	var v := train_at(t)
	if v != INF:
		var q := Train.local(p, t); var gap := maxf(0., maxf(-q.z, q.z - Train.long())); if absf(q.y) < 8.: w += Train.heading(p, t) * .68 * Train.state(t).y * exp(-gap / 9.) * exp(-maxf(0., absf(q.x) - 3.) / 7.) * (1. if under or p.y - q.y > -4. else .3)
	for b in _blasts:
		var age: float = Net.clock() - b.t; if age > .4 or age < 0.: continue
		var d: Vector3 = p - b.at; var far := d.length(); if far < b.r: w += (d / maxf(.2, far) + Vector3.UP * .4) * b.power * (1. - far / b.r) * (1. - age / .4)
	for q in _walkers: var d: float = p.distance_to(q.at); if d < 1.9: w += q.v * 1.1 * (1. - d / 1.9)
	return w
func _swing(dt: float) -> void:
	var g := get_parent(); if not g.has_method("me"): return
	_walkers.clear(); for h in g.heroes.values(): if h.velocity.length() > 1.: _walkers.append({at = h.global_position + Vector3.UP, v = h.velocity.limit_length(12.)})
	for m in g.monsters.values(): if _walkers.size() < 12 and m.vel.length() > 3.: _walkers.append({at = m.chest(), v = m.vel.limit_length(12.)})
	var eye: Vector3 = g.camera.global_position
	for s in _springs:
		if s.at.distance_squared_to(eye) > 2500.: continue
		var r := Train.rumble(s.at); s.spring.step(dt, Transform3D(), wind(s.at), Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 26. * r if r > .02 else Vector3.ZERO)   # what hangs rattles as it comes by
	var n := int(Net.now() / 13.)
	if n != _gusts and g.phase in [g.FIGHT, g.PACK] and not wood.here: _gusts = n; var a := .8 + .5 * sin(Net.now() * .13); var d := Vector3(cos(a), 0, sin(a)); for k in 6: Fx.papers(g, -d * 17. + d.rotated(Vector3.UP, PI / 2.) * (k - 2.5) * 5. + Vector3.UP * randf_range(1., 4.), d * 15. + Vector3.UP * 1.5, 2, 4, "pale:2", 2.4)

# For monsters ----------------------------------------------------------------------------

static func top_of(zone: int) -> float: return Line.top(zone) if zone > THU else Town.top_of(zone) if zone >= BOARDS else Wood.Y if zone == WOOD else u.floor if zone == STATION else u.bed if zone == TRACK else 0. if zone == 0 or zone == STAIR else data.tower.top if zone == 1 else data.plats[zone - 2].top
static func _local(zone: int, p: Vector3) -> Vector2: var q: Dictionary = data.plats[zone - 2]; return Vector2(p.x - q.x, p.z - q.z).rotated(deg_to_rad(q.yaw))
static func _world(zone: int, l: Vector2) -> Vector3: var q: Dictionary = data.plats[zone - 2]; var v := l.rotated(-deg_to_rad(q.yaw)); return Vector3(q.x + v.x, q.top, q.z + v.y)
static func inside(zone: int, p: Vector3, margin := 0.) -> bool:
	if zone > THU: return Line.inside(zone, p, margin)
	if zone >= BOARDS: return Town.inside(zone, p, margin)
	if zone == WOOD or Wood.inside(p): return zone == WOOD and Wood.inside(p) and Vector2(p.x, p.z).length() < Wood.R + 1. + margin
	if zone >= STATION or zone == 0:
		var g := under_local(p)
		if zone == 0: return Vector2(p.x, p.z).length() < data.ground + margin and not in_hole(g) or on_hill(p, margin)
		if zone == STATION: return g.x > u.s0 - margin and g.x < u.s1 + margin and absf(g.y) < u.sw + margin
		if zone == TRACK: return g.x > u.t0 - margin and g.x <= u.s0 + margin and g.y < data.train.deck and g.y > -data.train.tube
		return g.x > u.e0 - margin and g.x < u.e1 + margin and absf(g.y) < u.ew + margin
	if zone == 1: return Vector2(p.x, p.z).length() < data.tower.r + margin
	var l := _local(zone, p); var q: Dictionary = data.plats[zone - 2]; return absf(l.x) < q.hx + margin and absf(l.y) < q.hz + margin
## The highest thing to stand on that is not above the feet, or -1 over the edge.
static func zone_under(p: Vector3, step := .55) -> int:
	if Wood.inside(p): return WOOD if p.y + step >= Wood.Y and inside(WOOD, p) else -1
	var day := Line.under(p, step)   # one of the stations of the high line, unless there's something else in between
	if Town.here(p): var t := Town.zone_under(p, step); return day if day >= 0 and (t < 0 or Line.top(day) > Town.height(t, p)) else t
	var best := -1; var h := -INF
	for z in data.plats.size() + 5:
		var t := top_of(z) if z != STAIR else ramp(under_local(p).x)
		if t <= p.y + step and t > h and inside(z, p): best = z; h = t
	return day if day >= 0 and Line.top(day) > h else best
static func height(zone: int, p: Vector3) -> float:
	if zone > THU: return Line.top(zone)
	if zone >= BOARDS: return Town.height(zone, p)
	if zone == WOOD: return Wood.Y
	if zone == STAIR: return ramp(under_local(p).x)
	if zone != 0: return top_of(zone)
	if on_hill(p, .5): return hill_height(hill_local(p))
	var r := Vector2(p.x, p.z).length(); return data.ring.top * smoothstep(data.ring.inner - .5, data.ring.inner, r) * (1. - smoothstep(data.ring.outer, data.ring.outer + .5, r))
## The nearest place in a zone to a point, a little in from the edge.
static func nearest(zone: int, p: Vector3, margin := .7) -> Vector3:
	if zone > THU: return Line.nearest(zone, p, margin)
	if zone >= BOARDS: return Town.nearest(zone, p, margin)
	if zone == WOOD or Wood.inside(p): var q: Vector3 = Wood.push_out(Vector3(p.x, Wood.Y, p.z), margin); return Vector3(q.x, Wood.Y, q.z)
	if zone >= STATION:
		var l := under_local(p)
		if zone == STATION: if l.x < data.desk.u + .9 and absf(l.y) < data.desk.half + .8: l.y = (data.desk.half + .8) * (1. if l.y > 0. else -1.)   # not behind the levers
		if zone == STATION: return under_world(Vector2(clampf(l.x, u.s0 + margin, u.e0 - .2 if absf(l.y) < u.ew + margin else u.s1 - margin), clampf(l.y, -u.sw + margin, u.sw - margin)), u.floor)
		if zone == TRACK: return under_world(Vector2(clampf(l.x, u.t0 + margin, u.s0 - margin), clampf(l.y, 2. - data.train.tube, u.sw) if l.y < 40. else clampf(l.y, Town.data.w0 + 1., Town.data.w1 - 1.)), u.bed)
		l = Vector2(clampf(l.x, u.hole + .7, u.e1 - .4), -u.ew / 2.) if p.y > -.9 else Vector2(clampf(l.x, u.e0 + .3, u.e1 - .4), clampf(l.y, .4, u.ew - .3)); return under_world(l, ramp(l.x))
	if zone < 2:
		if zone == 0: var q := hill_local(p); if q.x > 17.4 and absf(q.y) < along(hill.wide, q.x) + 1.5: return _on_hill_near(p, margin)
		var most: float = (data.ground if zone == 0 else data.tower.r) - margin; var v := Vector2(p.x, p.z).limit_length(most)
		if zone == 0:   # not inside the things that stand on the ground
			var out := push_out(Vector3(v.x, 0, v.y), margin + .5); var l := under_local(out)
			if in_hole(l, margin):   # nor in the way down
				var side: float = u.ew + margin - absf(l.y); var back: float = l.x - u.hole + margin; var on: float = u.e1 + margin - l.x
				if on < side and on < back: l.x = u.e1 + margin
				elif side < back: l.y = (u.ew + margin) * (1. if l.y > 0. else -1.)
				else: l.x = u.hole - margin
				out = under_world(l, 0.)
			return Vector3(out.x, 0, out.z)
		return Vector3(v.x, data.tower.top, v.y)
	var l := _local(zone, p); var q: Dictionary = data.plats[zone - 2]
	return _world(zone, Vector2(clampf(l.x, -q.hx + margin, q.hx - margin), clampf(l.y, -q.hz + margin, q.hz - margin)))
## Out of the side of anything that stands higher than the feet.
static func push_out(p: Vector3, r: float) -> Vector3:
	if Wood.inside(p): return Wood.push_out(p, r)
	if Town.here(p): return Town.push(p, r)
	if Line.in_monday(p, .4): return Line.push(p, r)
	if p.y < -.9:   # down there the walls are the other way about
		var l := under_local(p); if not under_inside(p) and l.length() > 12. and absf(l.y) > u.tw - .5: return p
		if l.x > u.s1 - r: l.y = clampf(l.y, -u.ew + minf(r, .7), u.ew - minf(r, .7)); l.x = minf(l.x, u.e1)
		elif l.x < u.s0: l.x = clampf(l.x, u.t0 + r, INF if absf(l.y) < u.sw else u.s0 - r)
		else:
			l.y = clampf(l.y, -u.sw + r, u.sw - r)
			if l.x > u.e0 and absf(l.y) < u.ew + r and p.y < ramp(l.x) - .7: l.x = u.e0 - .1   # not under the escalator
			var dx: float = l.x - data.desk.u; var dy: float = absf(l.y) - data.desk.half   # and round the levers
			if absf(dx) < .25 + r and dy < r:
				if .25 + r - absf(dx) < r - dy: l.x = data.desk.u + (.25 + r) * (1. if dx > 0. else -1.)
				else: l.y = (1.3 + r) * (1. if l.y > 0. else -1.)
		return under_world(l, p.y)
	for z in range(1, data.plats.size() + 2):
		if top_of(z) < p.y + .5 or not inside(z, p, r): continue
		if z == 1: var v: Vector2 = Vector2(p.x, p.z).normalized() * (data.tower.r + r) if Vector2(p.x, p.z).length() > .01 else Vector2(data.tower.r + r, 0); p.x = v.x; p.z = v.y; continue
		var l := _local(z, p); var q: Dictionary = data.plats[z - 2]; var dx: float = q.hx + r - absf(l.x); var dz: float = q.hz + r - absf(l.y)
		if dx < dz: l.x += dx * (1. if l.x > 0 else -1.)
		else: l.y += dz * (1. if l.y > 0 else -1.)
		var w := _world(z, l); p.x = w.x; p.z = w.z
	var up := hill_local(p); if up.x > 19. and on_hill(p, 1.): var w := hill_world(_round_stones(up, r, p.y), p.y); p.x = w.x; p.z = w.z
	return p
## What there is under something, lifts and all: where its shadow falls. Far below when there is nothing.
static func floor_under(p: Vector3) -> float:
	if Wood.inside(p): return Wood.ground(p)
	var z := zone_under(p, .3); var h := height(z, p) if z >= 0 else -99.
	for i in data.movers.size(): var m := mover_at(i, Net.now()); var l := Vector2(p.x - m.x, p.z - m.z).rotated(deg_to_rad(data.movers[i].yaw)); if m.y <= p.y + .3 and m.y > h and absf(l.x) < data.movers[i].hx and absf(l.y) < data.movers[i].hz: h = m.y
	return h
static func can_leap(a: int, b: int) -> bool:
	if a > THU or b > THU: return Line.linked(a, b)
	if a >= BOARDS or b >= BOARDS: return Town.linked(a, b)
	if a >= STATION or b >= STATION: return [a, b] in [[0, STAIR], [STAIR, 0], [STAIR, STATION], [STATION, STAIR], [STATION, TRACK], [TRACK, STATION]]
	var up := top_of(b) - top_of(a)
	if up <= 0. and b == 0: return true
	if a == 0: return up <= 4.6
	var from := nearest(a, nearest(b, Vector3.ZERO if a != 1 else top_centre(b))); var to := nearest(b, from); from = nearest(a, to)
	return up <= 3.2 and Vector2(from.x - to.x, from.z - to.z).length() < 9.
static func top_centre(z: int) -> Vector3: return Line.centre(z) if z > THU else Town.centre(z) if z >= BOARDS else under_world(Vector2((u.s0 + u.e0) / 2., 0), u.floor) if z >= STATION else Vector3(0, top_of(z), 0) if z < 2 else Vector3(data.plats[z - 2].x, data.plats[z - 2].top, data.plats[z - 2].z)
static func map() -> void:
	var n := ZONES; _way.clear(); _way_big.clear(); var hop := []; var hop_big := []   # what one step costs, for the small and for the large
	for a in n: for z in n: var c := (1. if absi(a - z) > 0 and not (a == TRACK and Town.floor_(z) or z == TRACK and Town.floor_(a)) else 6.) if a != z and can_leap(a, z) else 1.5 if a != z and door_to(a, z) >= 0 else INF; hop.append(c); hop_big.append(c if can_leap(a, z) and not Town.narrow(a) and not Town.narrow(z) else 1. if Line.linked_big(a, z) else INF)
	for both in n * 2:   # what every step costs, towards every goal, and again for the big ones; a trunk counts as a step and a half, or everybody would go the long way round through them
		var goal := both % n; var big := both >= n; var next := []; next.resize(n); next.fill(-1); next[goal] = goal; var cost := []; cost.resize(n); cost.fill(INF); cost[goal] = 0.; var more := true
		while more:
			more = false
			for a in n: for z in n:
				if a == z or cost[z] == INF: continue
				var c: float = cost[z] + (hop_big if big else hop)[a * n + z]; if c < cost[a]: cost[a] = c; next[a] = z; more = true
		(_way_big if big else _way).append(next)
static func way(from: int, to: int, big := false) -> int: return (_way_big if big else _way)[to][from]
## The trunk in one zone whose other half is in the next.
static func door_to(a: int, b: int) -> int:
	for i in Doors.all.size(): if Doors.all[i].zone == a and Doors.all[Doors.all[i].to].zone == b: return i
	return -1
## Where to walk to for the escalator, on it, or off it again.
static func on_stairs(from: int, to: int) -> bool: return Town.walks(from, to) or from == STAIR or from == STATION and to == STAIR
static func stair_goal(from: int, to: int, p: Vector3, r := .6) -> Vector3:
	if from > THU or to > THU: return nearest(to, p)
	if from >= BOARDS or to >= BOARDS: return Town.stair_goal(from, to, p, r)
	var l := under_local(p)
	if from == STAIR: return under_world(Vector2(u.e0 - .9, clampf(l.y, -1.3, -.4)), u.floor) if to == STATION else under_world(Vector2(u.e1 + 1.1, clampf(l.y, .4, 1.3)), 0.)
	return under_world(Vector2(u.e0 - 1.5, .85), u.floor) if absf(l.y - .85) > .65 and l.x > u.e0 - 1.3 else under_world(Vector2(u.e0 + .9, .85), ramp(u.e0 + .9))
## Where something that flies has to go first, if whoever it is after is on the other side of the ground.
static func fly_way(p: Vector3, there: Vector3) -> Vector3:
	if Wood.inside(p): return there
	if Deacon.inside(p) or Deacon.inside(there) and Town.side_at(p) == 2: return Deacon.fly(p, there)
	if Town.here(there) or Town.here(p): return Town.fly_over(p, there) if not is_under(p) and not is_under(there) else fly_way(p, Vector3(there.x, 3., there.z)) if is_under(p) else Vector3(p.x, maxf(p.y, 2.), p.z).move_toward(Vector3(0, 6., 0), 3.)
	var l := under_local(p); var low := there.y < -.9
	if (p.y < -.6) == low: return there
	if low: return under_world(Vector2(14., 0), -.8) if in_hole(l, .6) or l.distance_to(Vector2(14., 0)) < 1.6 else under_world(Vector2(14., 0), 2.2)
	if l.x > u.s1 - .4: return under_world(Vector2(14.4, 0), 1.6 if l.x > 12.6 else -.9)
	return under_world(Vector2(u.s1 + .6, 0), -3.1) if l.x > 6.5 and absf(l.y) < 1.2 else under_world(Vector2(7., 0), -3.6)
