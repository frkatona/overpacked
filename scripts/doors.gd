class_name Doors
extends Node3D
## Steamer trunks that share one inside. Whoever goes into one comes out of the other as fast as they went in, whichever way that one happens to stand. What is seen in one is
## what is there: a second camera stands behind the other trunk just as the player's stands in front of this one, and the same picture is made of what it sees.

const LIVE := 1 << 10          # what only the player's camera sees, and only the others: one mustn't look at the picture it is making
const STILL := 1 << 11
const EYES := [1 << 12, 1 << 13]
const HIDE := STILL | (1 << 12) | (1 << 13)
static var all := []           # {at: middle of the opening, facing +Z, w, h, to, flat, zone, foot, tint}
static var looking: Array[Transform3D] = []   # where the second cameras are, for the studio
var _eyes := []
var _live := []
var _ripple := []
var game: Node

static func setup() -> void:
	all.clear()
	for d in Arena.data.doors:
		var v := func(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
		var out: Vector3 = v.call(d.out).normalized(); var up: Vector3 = v.call(d.up).normalized(); var foot: Vector3 = v.call(d.at)
		all.append({at = Transform3D(Basis(up.cross(out), up, out), foot + up * (d.lip + d.h / 2.)), w = float(d.w), h = float(d.h), to = int(d.pair), flat = out.y > .7, zone = Arena.zone_named(d.zone), foot = foot, up = up, out = out, trunk = d.trunk, tint = "glow2" if d.trunk == "TrunkP" else "odd"})
func _ready() -> void:
	game = get_parent().get_parent(); var quad := {}
	for i in all.size():
		var d: Dictionary = all[i]; var q := QuadMesh.new(); q.size = Vector2(d.w * 2., d.h); var two := []
		for live in [true, false]:
			var m := MeshInstance3D.new(); m.mesh = q; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.layers = LIVE if live else STILL; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var s := ShaderMaterial.new(); s.shader = load("res://shaders/door.gdshader"); s.render_priority = -10; Look.inked(s); m.material_override = s; add_child(m); m.transform = d.at.translated_local(Vector3(0, 0, .02)); two.append(s)
		_live.append(two); _ripple.append(9.); var p := Fx.lasting(self, d.at.origin + d.out * .25, d.tint + ":2", 0, 9, 1.1, .1, Vector3.ZERO, 1.5, .4); p.radial_accel_min = -4.; p.radial_accel_max = -2.
	for i in 2:
		var v := SubViewport.new(); v.msaa_3d = Viewport.MSAA_DISABLED; v.render_target_update_mode = SubViewport.UPDATE_DISABLED; v.positional_shadow_atlas_size = 0; v.handle_input_locally = false; add_child(v); var c := Camera3D.new(); c.fov = 62.; c.far = 400.; c.cull_mask = 1 | STILL | EYES[i]; c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; v.add_child(c); c.make_current(); _eyes.append([v, c])
## From in front of one to in front of the other.
static func carry(i: int) -> Transform3D: return all[all[i].to].at * Transform3D(Basis(Vector3.UP, PI)) * (all[i].at as Transform3D).affine_inverse()
## Which opening a line goes into from the front, or -1. at_ gets how far along it.
static func through(a: Vector3, b: Vector3) -> Array:
	for i in all.size():
		var m: Transform3D = (all[i].at as Transform3D).affine_inverse(); var p := m * a; var q := m * b
		if p.z < 0. or q.z >= 0.: continue
		var f := p.z / maxf(.0001, p.z - q.z); var h := p.lerp(q, f); if absf(h.x) < all[i].w and absf(h.y) < all[i].h / 2.: return [i, f]
	return []
## Somebody whose feet were at one place and are at another: which trunk they have gone into, or -1.
static func entered(was: Vector3, now: Vector3, falling: bool) -> int:
	for i in all.size():
		var d: Dictionary = all[i]; if d.at.origin.distance_squared_to(now) > 16.: continue
		var m: Transform3D = (d.at as Transform3D).affine_inverse()
		if d.flat: var l := m * now; if falling and absf(l.x) < d.w - .08 and absf(l.y) < d.h / 2. - .08 and l.z < .22 and l.z > -.8: return i
		if d.flat: continue
		var p := m * (was + Vector3.UP * .8); var q := m * (now + Vector3.UP * .8); if p.z >= -.02 and q.z < -.02 and absf(q.x) < d.w and absf(q.y) < d.h / 2. + .3: return i
	return -1
## Where somebody comes out who goes in there, how fast, and how much they have been turned.
static func out_of(i: int, feet: Vector3, v: Vector3) -> Dictionary:
	var a: Dictionary = all[i]; var b: Dictionary = all[a.to]; var t := carry(i); var n: Vector3 = b.out
	if not a.flat and not b.flat:
		var w := t.basis * v; var fast := w.dot(n); if fast < 3.: w += n * (3. - fast)
		return {at = t * (feet + Vector3.UP * .8) - Vector3.UP * .8 + n * .06, v = w, turn = t.basis.get_euler().y, face = null}
	if b.flat: return {at = b.at.origin + Vector3.UP * .12, v = Vector3.UP * clampf(Vector2(v.x, v.z).length() * 1.2, 12.5, 20.) - (b.up as Vector3) * 3.2, turn = 0., face = null}
	return {at = b.foot + Vector3.UP * .2 + n * .55, v = n * clampf(-v.y * 1.05, 8., 27.) + Vector3.UP * 6. + (a.at.basis.inverse() * v).x * b.at.basis.x * -.6, turn = 0., face = atan2(-n.x, -n.z)}
func ripple(i: int) -> void:
	for k in [i, all[i].to]:
		_ripple[k] = 0.; var d: Dictionary = all[k]; Fx.sparks(game, d.at.origin + d.out * .2, d.out, d.tint + ":2", 16, 13., .24, 40.); Fx.burst(game, d.at.origin + d.out * .3, d.tint + ":2", 10, 5., .2, 1., 3); Fx.star(game, d.at.origin + d.out * .3, "pale:2", 1.5); Fx.papers(game, d.at.origin + d.out * .3, d.out * 5. + Vector3.UP * 2., 4); Arena.blast(d.at.origin, 5., 9.); Sfx.play("door", d.at.origin, .9, 1. if k == i else 1.2)
func _process(dt: float) -> void:
	var cam: Camera3D = game.camera; var near := []; looking.clear(); var on: bool = game.phase in [game.PACK, game.FIGHT, game.PAY] and not game.hud.packing() and cam != null; var rect := get_viewport().get_visible_rect()
	for i in all.size():
		_ripple[i] += dt; var d: Dictionary = all[i]; for s in _live[i]: s.set_shader_parameter("tint", Look.colour(d.tint, 1)); s.set_shader_parameter("hot", Look.colour(d.tint, 2)); s.set_shader_parameter("dark", Look.colour("dark", 1)); s.set_shader_parameter("since", _ripple[i]); s.set_shader_parameter("open", 0.)
		if not on: continue
		var l: Vector3 = (d.at as Transform3D).affine_inverse() * cam.global_position; if l.z < .02 or l.length() > 38.: continue
		var seen := false; for c in [Vector3.ZERO, Vector3(-d.w, -d.h / 2., 0), Vector3(d.w, -d.h / 2., 0), Vector3(-d.w, d.h / 2., 0), Vector3(d.w, d.h / 2., 0)]: if cam.is_position_in_frustum(d.at * c): seen = true
		if seen or l.length() < 3.: near.append([l.length() / maxf(.08, l.normalized().z), i])   # the one that takes up most of the picture
	near.sort_custom(func(a, b): return a[0] < b[0])
	for k in 2:
		var v: SubViewport = _eyes[k][0]; var c: Camera3D = _eyes[k][1]
		if k >= near.size(): v.render_target_update_mode = SubViewport.UPDATE_DISABLED; continue
		var i: int = near[k][1]; var b: Dictionary = all[all[i].to]; var at := carry(i) * cam.global_transform; if v.size != Vector2i(rect.size): v.size = Vector2i(rect.size)
		c.global_transform = at; c.fov = cam.fov; looking.append(at); v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; var n: Vector3 = b.out; RenderingServer.global_shader_parameter_set("door_plane_a" if k == 0 else "door_plane_b", Vector4(n.x, n.y, n.z, n.dot(b.at.origin) - .03))
		_live[i][0].set_shader_parameter("view", v.get_texture()); _live[i][0].set_shader_parameter("open", 1.)
static func tidy() -> void: all.clear(); looking.clear()
