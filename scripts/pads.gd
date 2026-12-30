class_name Pads
extends Node3D
## What makes the bounce pads easy to find: a ring of light on the ground that breathes, a lamp, a few motes going up, and leaves lying about, which go up too when somebody does.

var game: Node
var _all := []            # {at, ring, lamp, leaves, pop}

func setup() -> void:
	game = get_parent().get_parent(); var r := RandomNumberGenerator.new(); r.seed = 5
	for p in Arena.data.pads:
		var at := Vector3(p.x, p.get("y", 0.), p.z); var ring := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = p.r + .12; t.outer_radius = p.r + .3; t.rings = 32; t.ring_segments = 4; ring.mesh = t; ring.scale.y = .18; ring.material_override = Look.world("glow2"); ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ring.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(ring); ring.position = at + Vector3.UP * .05
		var lamp := OmniLight3D.new(); lamp.light_color = Color(0, 1, 0); lamp.omni_range = 3.6; lamp.omni_attenuation = 1.2; lamp.light_energy = 1.4; add_child(lamp); lamp.position = at + Vector3.UP * 1.1; var motes := Fx.lasting(self, at + Vector3.UP * .4, "glow2:2", 3, 5, 1.5, .1, Vector3.UP * 1.7, float(p.r) * .8); var leaves := []
		for i in 9:
			var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.17, .3) * r.randf_range(.8, 1.3); m.mesh = q; m.material_override = Look.world(["leaf", "gold", "coral"][i % 3]); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(m)
			var a := r.randf() * TAU; m.position = at + Vector3(cos(a), 0, sin(a)) * r.randf_range(p.r + .35, p.r + 1.2) + Vector3.UP * (.03 + i * .002); m.rotation = Vector3(-PI / 2. + r.randf_range(-.15, .15), r.randf() * TAU, 0); leaves.append(m)
		_all.append({at = at, ring = ring, lamp = lamp, motes = motes, leaves = leaves, pop = 0.})
## Somebody went up from the one nearest to there.
func used(p: Vector3) -> void:
	var best: Dictionary = {}; var d := 5.; for q in _all: if q.at.distance_to(p) < d: d = q.at.distance_to(p); best = q
	if best.is_empty(): return
	best.pop = 1.; Fx.leaves(game, best.at + Vector3.UP * .5, 13.); Fx.ring(game, best.at + Vector3.UP * .15, 2.6, "glow2:2", .35); Fx.skirt(game, best.at, 9, 4.5, .32); Arena.blast(best.at, 4., 7.)
func _process(dt: float) -> void:
	var t := Net.real(); var eye: Vector3 = game.camera.global_position
	for i in _all.size():
		var q: Dictionary = _all[i]; q.pop = maxf(0., q.pop - dt * 1.6); var near_: bool = q.at.distance_squared_to(eye) < 1600.; q.lamp.visible = near_ and not game.wood; q.motes.emitting = near_
		var b := .5 + .5 * sin(t * 2.6 + i); q.ring.scale = Vector3(1. + .05 * b + q.pop * .5, .18, 1. + .05 * b + q.pop * .5); q.lamp.light_energy = 1. + .7 * b + 4. * q.pop
		for m in q.leaves: m.visible = q.pop < .02 or q.pop > .97   # up with whoever it was, and down again by and by
