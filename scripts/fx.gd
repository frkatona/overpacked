class_name Fx
## Sparks, puffs, stars, rings and sweeps that show for a moment and are gone. Colours are kinds of things, like "gold" or "pale:2", so that they follow the scheme.

static var _props: Node
static var _flat := []
static var _quad: QuadMesh
static var _meshes := {}
static var _shard: ShaderMaterial
static var _live := 0            # how many are going on, so that a crowd doesn't drown the picture
static var _lasting := []        # emitters that stay, with their kind, to follow the scheme

static func prop(n: String) -> Node3D:
	if _props == null: _props = load("res://models/props.glb").instantiate()
	var p: Node3D = _props.find_child(n).duplicate(); p.position = Vector3.ZERO; return Look.dress(p, false)
static func shade(c: String) -> Color: var a := c.split(":"); return Look.colour(a[0], int(a[1]) if a.size() > 1 else 1)
static func _form(f: int) -> ShaderMaterial:
	if _flat.is_empty():
		for i in 7: var m := ShaderMaterial.new(); m.shader = load("res://shaders/flat.gdshader"); m.set_shader_parameter("form", i); m.render_priority = 3; _flat.append(Look.inked(m))
		_quad = QuadMesh.new()
	return _flat[f]
## form: 0 bits, 1 puffs of dust, 2 stars, 3 crosses
static func burst(to: Node, at: Vector3, c: String, n := 10, speed := 5., size := .2, up := 1., form := 0) -> void:
	if _live > 70: return
	if c == "dust": c = "pale:2"; form = 1; size = maxf(size, .3)
	var p := CPUParticles3D.new(); p.material_override = _form(form); p.mesh = _quad; p.one_shot = true; p.amount = n; p.lifetime = .5; p.explosiveness = 1.; p.direction = Vector3.UP * up; p.spread = 180. if up < .5 else 85.; p.initial_velocity_min = speed * .4; p.initial_velocity_max = speed; p.gravity = Vector3.DOWN * (14. if form != 1 else -1.5); p.damping_min = 0. if form != 1 else 6.; p.damping_max = p.damping_min + .1; p.angle_max = 90.; p.angular_velocity_max = 500. if form == 0 else 0.
	p.scale_amount_min = size * .7; p.scale_amount_max = size * 1.4; p.color = shade(c).srgb_to_linear(); var s := Curve.new(); s.add_point(Vector2(0, 1)); s.add_point(Vector2(.6, .8)); s.add_point(Vector2(1, 0)); p.scale_amount_curve = s; p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_set_off(p, to, at, .8)
## Put in place first and only then set off: a burst that is added while it is emitting goes off where it was born, in the middle of the map.
static func _set_off(p: CPUParticles3D, to: Node, at: Vector3, after: float) -> void: p.emitting = false; to.add_child(p); p.global_position = at; p.restart(); p.emitting = true; _finish(p, after)
static func _finish(p: Node, after: float) -> void: _live += 1; p.tree_exited.connect(func(): _live -= 1); p.get_tree().create_timer(after).timeout.connect(p.queue_free)
## Splinters that fly the way the blow went.
static func sparks(to: Node, at: Vector3, way: Vector3, c: String, n := 8, speed := 11., size := .2, wide := 38.) -> void:
	if _live > 80: return
	if _shard == null: _shard = ShaderMaterial.new(); _shard.shader = load("res://shaders/shard.gdshader"); _shard.render_priority = 4; Look.inked(_shard); _form(0)
	var p := CPUParticles3D.new(); p.material_override = _shard; p.mesh = _quad; p.particle_flag_align_y = true; p.one_shot = true; p.amount = n; p.lifetime = .3; p.lifetime_randomness = .4; p.explosiveness = 1.; p.direction = way.normalized() if way.length() > .01 else Vector3.UP; p.spread = wide; p.initial_velocity_min = speed * .35; p.initial_velocity_max = speed; p.gravity = Vector3.DOWN * 9.; p.damping_min = 14.; p.damping_max = 22.; p.scale_amount_min = size * .6; p.scale_amount_max = size * 1.5; p.color = shade(c).srgb_to_linear(); p.scale_amount_curve = _fade(); p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_set_off(p, to, at, .5)
static var _curve: Curve
static func _fade() -> Curve:
	if _curve == null: _curve = Curve.new(); _curve.add_point(Vector2(0, 1)); _curve.add_point(Vector2(.5, .8)); _curve.add_point(Vector2(1, 0))
	return _curve
## Things that flutter: tickets (4), or what was packed (5).
static func papers(to: Node, at: Vector3, way: Vector3, n := 5, form := 4, c := "pale:2", long := 1.5) -> void:
	if _live > 60: return
	var p := CPUParticles3D.new(); p.material_override = _form(form); p.mesh = _quad; p.one_shot = true; p.amount = n; p.lifetime = long; p.lifetime_randomness = .3; p.explosiveness = .9; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = .4; p.direction = way.normalized() if way.length() > .01 else Vector3.UP; p.spread = 38.; p.initial_velocity_min = way.length() * .45; p.initial_velocity_max = way.length() * 1.15
	p.gravity = Vector3.DOWN * 2.6; p.damping_min = 1.; p.damping_max = 3.; p.angle_min = -180.; p.angle_max = 180.; p.angular_velocity_min = -160.; p.angular_velocity_max = 160.; p.scale_amount_min = .17 if form == 4 else .24; p.scale_amount_max = .26 if form == 4 else .36; p.scale_amount_curve = _fade(); p.color = shade(c).srgb_to_linear(); p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_set_off(p, to, at, long + .2)
## One plastic ball, kicked up out of many: it falls back among them.
static func ball(to: Node, at: Vector3, v: Vector3, c: String) -> void:
	if _live > 90: return
	var p := CPUParticles3D.new(); p.material_override = _form(1); p.mesh = _quad; p.one_shot = true; p.amount = 1; p.lifetime = clampf(v.y / 6.5 + .12, .3, 1.1); p.explosiveness = 1.; p.direction = v.normalized(); p.spread = 0.; p.initial_velocity_min = v.length(); p.initial_velocity_max = v.length(); p.gravity = Vector3.DOWN * 13.; p.scale_amount_min = .3; p.scale_amount_max = .34; p.color = shade(c + ":1").srgb_to_linear(); p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_set_off(p, to, at, p.lifetime + .1)
## Leaves, thrown up and in no hurry to come down.
static func leaves(to: Node, at: Vector3, up: float, n := 26) -> void:
	for c in ["leaf:2", "gold:1", "coral:1"]:
		if _live > 78: return
		var p := CPUParticles3D.new(); p.material_override = _form(6); p.mesh = _quad; p.one_shot = true; p.amount = maxi(1, n / 3); p.lifetime = 2.6; p.lifetime_randomness = .35; p.explosiveness = .96; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = .8; p.direction = Vector3.UP; p.spread = 32.; p.initial_velocity_min = up * .45; p.initial_velocity_max = up
		p.gravity = Vector3.DOWN * 4.2; p.damping_min = 2.6; p.damping_max = 4.6; p.angle_min = -180.; p.angle_max = 180.; p.angular_velocity_min = -220.; p.angular_velocity_max = 220.; p.orbit_velocity_min = 0.; p.scale_amount_min = .16; p.scale_amount_max = .3; p.scale_amount_curve = _fade(); p.color = shade(c).srgb_to_linear(); p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_set_off(p, to, at, 2.8)
## Dust that runs outward along the ground.
static func skirt(to: Node, at: Vector3, n := 8, speed := 4., size := .3) -> void:
	if _live > 70: return
	var p := CPUParticles3D.new(); p.material_override = _form(1); p.mesh = _quad; p.one_shot = true; p.amount = n; p.lifetime = .42; p.explosiveness = 1.; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; p.emission_ring_axis = Vector3.UP; p.emission_ring_radius = .35; p.emission_ring_inner_radius = .3; p.emission_ring_height = 0.; p.direction = Vector3.UP; p.spread = 10.; p.initial_velocity_min = .2; p.initial_velocity_max = .8; p.radial_accel_min = speed * 5.; p.radial_accel_max = speed * 7.; p.damping_min = 9.; p.damping_max = 11.; p.gravity = Vector3.ZERO; p.scale_amount_min = size * .7; p.scale_amount_max = size * 1.3; p.scale_amount_curve = _fade(); p.color = shade("pale:2").srgb_to_linear(); p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _set_off(p, to, at + Vector3.UP * .12, .7)
## Something that goes on: embers, frost, moths, steam. Switch it with emitting.
static func lasting(to: Node3D, at: Vector3, c: String, form: int, amount: int, life: float, size: float, rise: Vector3, round_about: float, wander := 0.) -> CPUParticles3D:
	var p := CPUParticles3D.new(); p.material_override = _form(form); p.mesh = _quad; p.amount = amount; p.lifetime = life; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = maxf(.01, round_about); p.direction = rise.normalized() if rise.length() > 0. else Vector3.UP; p.spread = 25. if wander == 0. else 180.; p.initial_velocity_min = rise.length() * .6; p.initial_velocity_max = rise.length() * 1.2; p.gravity = Vector3.ZERO; p.tangential_accel_min = -wander; p.tangential_accel_max = wander; p.scale_amount_min = size * .6; p.scale_amount_max = size * 1.3; p.scale_amount_curve = _fade(); p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.color = shade(c).srgb_to_linear(); to.add_child(p); p.position = at; _lasting.append([p, c]); return p
static func recolour() -> void:
	_lasting = _lasting.filter(func(l): return is_instance_valid(l[0])); for l in _lasting: l[0].color = shade(l[1]).srgb_to_linear()
static func star(to: Node, at: Vector3, c: String, size := .7, long := .16) -> void: burst(to, at, c, 1, 0., size, 1., 2)
static func _sweep(c: String, hot: String, ring_: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/sweep.gdshader"); m.set_shader_parameter("tint", shade(c)); m.set_shader_parameter("hot", shade(hot)); m.set_shader_parameter("ink", Look.ink()); m.set_shader_parameter("ring", ring_); m.render_priority = 2; return m
## A flat piece of a ring from one part of its radius to the edge, for rings and sweeps alike.
static func _arc(degrees: int, from: float) -> ArrayMesh:
	var key := "%d %.2f" % [degrees, from]
	if not _meshes.has(key):
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var n := maxi(12, degrees / 7)
		for i in n: for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: var a: float = deg_to_rad(degrees) * ((i + q[0]) / float(n) - .5); s.set_uv(Vector2((i + q[0]) / float(n), q[1])); s.add_vertex(Vector3(-sin(a), 0, -cos(a)) * lerpf(from, 1., q[1]))
		_meshes[key] = s.commit()
	return _meshes[key]
static func band(to: Node, at: Vector3, c: String, hot: String, thick: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = _arc(360, 1. - thick); m.material_override = _sweep(c, hot, true); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; to.add_child(m); m.global_position = at; return m
static func ring(to: Node, at: Vector3, r: float, c: String, long := .3, thick := .2) -> void:
	Arena.blast(at, r * 1.7, minf(16., r * 3.))
	var m := band(to, at, c, c.get_slice(":", 0) + ":2", thick); m.scale = Vector3.ONE * .2; var w := m.create_tween(); w.tween_property(m, "scale", Vector3.ONE * r, long).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); w.tween_callback(m.queue_free)
static func number(to: Node, at: Vector3, text: String, c: String, big := 1) -> void: to.hud.pop(at + Vector3(randf_range(-.4, .4), randf_range(0, .3), randf_range(-.4, .4)), text, c, big)
## The sweep of a sword, as wide and as long as it really reaches.
static func slash(to: Node3D, reach: float, arc: float, dir: float, c: String, tilt := 0., lay := Basis(), high := .8) -> void:
	Arena.blast(to.global_position + Vector3.UP * .8, reach * 1.3, 7.)
	var m := MeshInstance3D.new(); m.mesh = _arc(int(arc), .35); var mat := _sweep(c, "pale:2", false); mat.set_shader_parameter("go", 0.); m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(m); m.transform = Transform3D(lay * Basis(Vector3.BACK, tilt) * Basis.from_scale(Vector3(reach * dir, reach, reach)), Vector3(0, high, 0)); var w := m.create_tween(); w.tween_method(func(v): mat.set_shader_parameter("go", v), .1, 1.75, .22); w.tween_callback(m.queue_free)
## A cut from one place to another, for as long as it's told.
static func line(to: Node, a: Vector3, b: Vector3, c: String, thick := .1, long := .3, blunt := 3.) -> MeshInstance3D:
	_form(0); var m := MeshInstance3D.new(); m.mesh = _quad; var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/line.gdshader"); mat.render_priority = 4; mat.set_shader_parameter("tint", shade(c)); mat.set_shader_parameter("ink", Look.ink()); mat.set_shader_parameter("thick", thick); mat.set_shader_parameter("blunt", blunt); m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; m.extra_cull_margin = 1.
	to.add_child(m); m.global_transform = Transform3D(Basis(Vector3.RIGHT, b - a, Vector3.BACK), (a + b) * .5); var w := m.create_tween(); w.tween_method(func(v): mat.set_shader_parameter("go", v), 0., 1., maxf(.05, long)); w.tween_callback(m.queue_free); return m
## Lets go of everything, as the game shuts down.
static func tidy() -> void:
	if is_instance_valid(_props): _props.free()
	_props = null; _flat.clear(); _quad = null; _meshes.clear(); _shard = null; _lasting.clear(); _curve = null
