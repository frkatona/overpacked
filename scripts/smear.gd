class_name Smear
extends MeshInstance3D
## Remembers where a blade was over the last moment and fills the space it went through.

var _space: Node3D      # what the path is drawn in: the figure's model, or the yard
var _blade: Node3D
var _near := Vector3.ZERO
var _tip := Vector3.UP
var _turns_round := Vector3(0, .95, 0)
var _long := .1
var _path := []
var _im := ImmediateMesh.new()

static func make(space: Node3D, k: String, in_studio: bool, long := .1) -> Smear:
	var s := Smear.new(); s._space = space; s._long = long; s.mesh = s._im; s.material_override = Look.smear(k, in_studio); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; s.custom_aabb = AABB(Vector3(-40, -40, -40), Vector3(80, 80, 80)); space.add_child(s); return s
## along: 1 for things that stand up out of the hand, 2 for things that point ahead, 3 for things held crosswise, -1 for arms that hang.
func follow(blade: Node3D, along: int, from := .4) -> void:
	_blade = blade; _path.clear(); var box := AABB()
	for m in ([blade] if blade is MeshInstance3D else []) + blade.find_children("*", "MeshInstance3D", true, false): box = m.get_aabb() if box.size == Vector3.ZERO else box.merge(m.get_aabb())
	_tip = Vector3(0, box.end.y, 0) if along == 1 else Vector3(0, 0, box.position.z) if along == 2 else Vector3(box.end.x, 0, 0) if along == 3 else Vector3(0, box.position.y, 0); _near = _tip * from
func about(p: Vector3) -> void: _turns_round = p
func sample(on: bool) -> void:
	var t := Net.clock()
	if on and is_instance_valid(_blade) and _blade.is_inside_tree(): var x := _space.global_transform.affine_inverse() * _blade.global_transform; _path.append([t, x * _near, x * _tip])
	while not _path.is_empty() and _path[0][0] < t - _long: _path.pop_front()
	_im.clear_surfaces(); visible = _path.size() > 1
	if not visible: return
	var pts := []; var o := _turns_round if _space != null and not _space is Node3D or _long < .3 else Vector3.ZERO
	for i in _path.size() - 1:
		var a: Array = _path[i]; var b: Array = _path[i + 1]; var n := clampi(int(a[2].distance_to(b[2]) / .22), 1, 7)
		for j in n: var f := j / float(n); pts.append([_bend(a[1], b[1], f, o), _bend(a[2], b[2], f, o)])
	pts.append([_path[-1][1], _path[-1][2]]); var far := 0.; for i in pts.size() - 1: far += pts[i][1].distance_to(pts[i + 1][1])
	if far < .25: visible = false; return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in pts.size(): var f := i / float(pts.size() - 1); var inner: Vector3 = pts[i][1].lerp(pts[i][0], pow(f, .6)); _im.surface_set_uv(Vector2(f, 0)); _im.surface_add_vertex(inner); _im.surface_set_uv(Vector2(f, 1)); _im.surface_add_vertex(pts[i][1])
	_im.surface_end()
## Round the shoulder and not straight through the body.
func _bend(a: Vector3, b: Vector3, f: float, o: Vector3) -> Vector3:
	if o == Vector3.ZERO: return a.lerp(b, f)
	var u := a - o; var v := b - o; return o + (u.slerp(v, f) if u.length() > .05 and v.length() > .05 and u.normalized().dot(v.normalized()) > -.98 else u.lerp(v, f))
