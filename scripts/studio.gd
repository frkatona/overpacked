class_name Studio
extends SubViewport
## Where the figures pose. Every hero and monster stands in a square of its own on one big sheet, turned to the nearest of eight sides and as large as it is far away.
## The sheet is taken anew fifteen times a second, or at once when something sudden happens, and each figure in the yard shows its square of it.

const SIDE := 1536
const BEAT := 1. / 15.
static var it: Studio
var cast := {}          # owner -> {pivot, card, cell, mid, big, reach}
var _wait := 0.
var _hurry := false
var _big := []
var _small := []
var _cam: Camera3D
static var _quad: QuadMesh

func _init() -> void:
	it = self; size = Vector2i(SIDE, SIDE); own_world_3d = true; transparent_bg = true; use_hdr_2d = true; msaa_3d = Viewport.MSAA_DISABLED; render_target_update_mode = SubViewport.UPDATE_DISABLED; positional_shadow_atlas_size = 0
	for i in 12: _big.append(Vector2i(i % 6, i / 6) * 256)
	for i in 96: _small.append(Vector2i(i % 12, i / 12) * 128 + Vector2i(0, 512))
func _ready() -> void:
	_cam = Camera3D.new(); _cam.projection = Camera3D.PROJECTION_ORTHOGONAL; _cam.size = SIDE; _cam.near = 1.; _cam.far = 1600.; _cam.position = Vector3(0, 0, 800); add_child(_cam)
	var w := WorldEnvironment.new(); w.environment = Environment.new(); w.environment.background_mode = Environment.BG_COLOR; w.environment.background_color = Color(0, 0, 0, 0); w.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR; add_child(w); Look.sprite.set_shader_parameter("sheet", get_texture())
## Takes a model in, and gives its owner a card to stand in for it. mid is half its height, reach how far it sticks out from there.
func take(who: Node3D, model: Node3D, mid: float, reach: float, large: bool, huge := false) -> void:
	var four: Array = [Vector2i(1024, 0), Vector2i(1280, 0), Vector2i(1024, 256), Vector2i(1280, 256)]   # four squares in one, for something that is both large and near
	huge = huge and four.all(func(c): return c in _big); if huge: for c in four.slice(1): _big.erase(c)
	var from: Array = _big if large and not _big.is_empty() else _small; if from.is_empty(): return
	var cell: Vector2i = four[0] if huge else from.pop_front(); if huge: _big.erase(cell)
	var s := 512 if huge else 256 if from == _big else 128; var pivot := Node3D.new(); add_child(pivot); pivot.position = Vector3(cell.x + s / 2. - SIDE / 2., SIDE / 2. - cell.y - s / 2., 0)
	pivot.add_child(model); model.position = Vector3(0, -mid, 0)
	if _quad == null: _quad = QuadMesh.new()
	var card := MeshInstance3D.new(); card.mesh = _quad; card.material_override = Look.sprite; card.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 9, 6)); card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; card.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT; who.add_child(card)
	cast[who] = {pivot = pivot, card = card, cell = cell, size = s, mid = mid, reach = reach, ppm = 0.}; card.visible = false; _hurry = true
func leave(who: Node3D) -> void:
	if not cast.has(who): return
	var c: Dictionary = cast[who]; (_big if c.size >= 256 else _small).append(c.cell); if c.size == 512: for q in [Vector2i(256, 0), Vector2i(0, 256), Vector2i(256, 256)]: _big.append(c.cell + q)
	c.pivot.queue_free(); if is_instance_valid(c.card): c.card.queue_free()
	cast.erase(who)
func card(who: Node3D) -> MeshInstance3D: return cast[who].card if cast.has(who) else null
func hurry() -> void: _hurry = true
## The line round a figure: a kind and a tone, or none.
func rim(who: Node3D, k: String, tone := 1, flash := false) -> void:
	if not cast.has(who): return
	var c: Dictionary = cast[who]; c.card.set_instance_shader_parameter("style", Vector4(3. if c.ppm > 24. else 2. if c.ppm > 9. else 1., Look.ids[k] if k != "" else -1., tone, 1. if flash else 0.))
func _process(dt: float) -> void:
	_wait -= dt
	if _wait > 0. and not _hurry or get_parent().stopped() and not _hurry: return
	_wait = BEAT; _hurry = false; var cam := get_parent().get_viewport().get_camera_3d()
	if cam == null or cast.is_empty(): return
	var high: float = get_parent().get_viewport().get_visible_rect().size.y; var f := high / 2. / tan(deg_to_rad(cam.fov) / 2.); var ahead := -cam.global_basis.z
	for who in cast.keys():
		if not is_instance_valid(who): leave(who); continue
		var c: Dictionary = cast[who]; var at: Vector3 = who.global_position + Vector3.UP * c.mid; var d := cam.global_position - at; var z := -d.dot(ahead)
		if z < 1. or -d.normalized().dot(ahead) < .62:   # not in front of the player; but perhaps in front of a trunk's other half
			for v in Doors.looking: var e := v.origin - at; var y := e.dot(v.basis.z); if y > .8 and e.normalized().dot(v.basis.z) > .62: d = e; z = maxf(1., y); break
		if z < 1.: c.card.visible = false; continue
		var ppm := minf(pow(1.07, roundf(log(f / z) / log(1.07))), c.size * .5 / c.reach); var flat := Vector2(d.x, d.z).length(); var up := clampf(roundf(rad_to_deg(atan2(d.y, flat)) / 18.) * 18., 0., 54.)
		c.ppm = ppm; c.card.set_instance_shader_parameter("ppm", ppm); c.card.visible = who.visible; c.pivot.basis = Basis(Vector3.RIGHT, deg_to_rad(up)) * Basis(Vector3.UP, roundf(angle_difference(atan2(d.x, d.z), who.yaw) / (PI / 4.)) * PI / 4.) * Basis.from_scale(Vector3.ONE * ppm); c.card.set_instance_shader_parameter("cell", Vector4(c.cell.x, c.cell.y, c.size, c.mid))
	render_target_update_mode = SubViewport.UPDATE_ONCE
## Lets go of everything, as the game shuts down.
static func tidy() -> void: it = null; _quad = null
