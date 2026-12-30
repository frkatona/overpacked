class_name Look
## The look: kinds of things, the colour schemes, and the materials that turn both into a picture. Everything comes from look.json, which tools/make_yard.py writes.

static var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://look.json"))
static var ids := {}                    # kind -> its number
static var scheme := ""
static var _tables := {}                # scheme -> texture
static var _world := {}
static var _painted := {}
static var _studio := {}
static var _smears := {}
static var picture: ShaderMaterial      # the whole screen
static var sprite: ShaderMaterial
static var _inked: Array[ShaderMaterial] = []   # whatever else needs the scheme's ink
static var _icons := {}

static func kind(name: String) -> String:
	var n := name.trim_prefix("ID_").get_slice(".", 0); return data.names.get(n, n if ids.has(n) else "dark")
static func setup() -> void:
	if picture: return
	for i in data.kinds.size(): ids[data.kinds[i]] = i
	for s in data.schemes:
		var im := Image.create(4, data.kinds.size(), false, Image.FORMAT_RGBA8)
		for i in data.kinds.size(): for t in 3: im.set_pixel(t, i, Color(data.schemes[s].kinds[data.kinds[i]][t]))
		_tables[s] = ImageTexture.create_from_image(im)
	picture = ShaderMaterial.new(); picture.shader = load("res://shaders/yard.gdshader"); picture.render_priority = -20
	sprite = ShaderMaterial.new(); sprite.shader = load("res://shaders/sprite.gdshader"); sprite.render_priority = 1
	for m in [picture, sprite]: m.set_shader_parameter("ink_kind", ids.ink); m.set_shader_parameter("glow_a", ids.glow); m.set_shader_parameter("glow_b", ids.bad)
	picture.set_shader_parameter("glow_c", ids.glow2); picture.set_shader_parameter("glow_d", ids.odd); picture.set_shader_parameter("fog_kind", ids.fog); picture.set_shader_parameter("soft", int(data.soft)); use("A")
static func use(s: String) -> void:
	if s == scheme: return
	scheme = s; var d: Dictionary = data.schemes[s]
	for m in [picture, sprite]: m.set_shader_parameter("palette", _tables[s])
	for k in ["sky", "moon", "cloud", "ridge", "fog"]: picture.set_shader_parameter(k, PackedColorArray(d[k].map(func(h): return Color(h))))
	picture.set_shader_parameter("ink", Color(d.ink)); picture.set_shader_parameter("lampglow", Color(d.kinds.glow[1]))
	for m in _inked: m.set_shader_parameter("ink", Color(d.ink))
	Fx.recolour()
static func stick(on: bool) -> void: picture.set_shader_parameter("stuck", int(on))
## How strong the dots between two shades are, 0 to 1, and how much of that is taken off what is near: at 1 there are none right in front of the camera.
static func dither(much: float, far: float) -> void:
	for m in [picture, sprite]: m.set_shader_parameter("quiet", much * 1.03); m.set_shader_parameter("nearer", far)
static func inked(m: ShaderMaterial) -> ShaderMaterial: _inked.append(m); m.set_shader_parameter("ink", ink()); return m
static func colour(k: String, tone := 1) -> Color: return Color(data.schemes[scheme].kinds[k][tone])
## The same in every scheme, for what has to be read at a glance: health, stamina, gold.
static func steady(k: String, tone := 1) -> Color: return Color(data.schemes.A.kinds[k][tone])
static func ink() -> Color: return Color(data.schemes[scheme].ink)
static func seat(n: int) -> String: return "tint%d" % (n + 1)

static func world(k: String) -> ShaderMaterial:
	if not _world.has(k): var m := ShaderMaterial.new(); m.shader = load("res://shaders/world.gdshader"); m.set_shader_parameter("kind", float(ids[k])); _world[k] = m
	return _world[k]
## A texture from models/thursday, models/town or models/shrine, where the kinds are painted on.
static func painted(n: String) -> ShaderMaterial:
	if not _painted.has(n): var m := ShaderMaterial.new(); m.shader = load("res://shaders/painted.gdshader"); m.set_shader_parameter("tex", load(["res://models/deacon/%s.png", "res://models/thursday/%s.png", "res://models/town/%s.png", "res://models/shrine/%s.png"].map(func(q): return q % n).filter(func(q): return ResourceLoader.exists(q))[0])); _painted[n] = m
	return _painted[n]
static func studio(k: String) -> ShaderMaterial:
	if not _studio.has(k): var m := ShaderMaterial.new(); m.shader = load("res://shaders/studio.gdshader"); m.set_shader_parameter("kind", float(ids[k])); _studio[k] = m
	return _studio[k]
static func smear(k: String, in_studio: bool) -> ShaderMaterial:
	var key := k + str(in_studio)
	if not _smears.has(key): var m := ShaderMaterial.new(); m.shader = load("res://shaders/smear.gdshader" if in_studio else "res://shaders/smear_world.gdshader"); m.set_shader_parameter("kind", float(ids[k])); _smears[key] = m
	return _smears[key]
## How much there is of the drawing of a great blow, from 0 to 1. A new one says where on the screen it is, which is where its lines run to.
static func impact(much: float, at := Vector2.INF) -> void:
	for m in [picture, sprite]: m.set_shader_parameter("impact", much)
	if at.is_finite():
		for m in [picture, sprite]: m.set_shader_parameter("hit_at", at); m.set_shader_parameter("paper", colour("pale", 1))
		picture.set_shader_parameter("throw_", randf() * 90.); sprite.set_shader_parameter("accent", steady("bad", 0) if scheme == "E" else steady("coral", 1))
## Gives every surface of a model its kind. swap changes some of the names on the way.
static func dress(n: Node, in_studio: bool, swap := {}) -> Node:
	for m in ([n] if n is MeshInstance3D else []) + n.find_children("*", "MeshInstance3D", true, false):
		if in_studio: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in m.mesh.get_surface_count(): var name := str(m.mesh.surface_get_material(i).resource_name); var bare := name.trim_prefix("ID_").get_slice(".", 0); var k := kind(swap.get(bare, name)); m.set_surface_override_material(i, painted(bare.substr(2)) if bare.begins_with("T_") else studio(k) if in_studio else world(k))
	return n
## An item's small picture in the colours of now, 24 or 10 to a cell, turned by quarter turns, its line already round it.
static func icon(id: String, cell: int, turns := 0) -> Texture2D:
	var key := "%s %d %d %s" % [id, cell, turns, scheme]
	if _icons.has(key): return _icons[key]
	var d: Array = data.icons[id][str(cell)]; var w := int(d[0]); var h := int(d[1]); var b := Marshalls.base64_to_raw(d[2]); var im := Image.create(w + 6, h + 6, false, Image.FORMAT_RGBA8); var thick := 2 if cell > 12 else 1
	for y in h: for x in w: if b[y * w + x]: for dy in range(-thick, thick + 1): for dx in range(-thick, thick + 1): if dx * dx + dy * dy <= thick * thick + 1: im.set_pixel(x + 3 + dx, y + 3 + dy, ink())
	for y in h: for x in w: var v := b[y * w + x] - 1; if v >= 0: im.set_pixel(x + 3, y + 3, colour(data.kinds[v / 3], v % 3))
	for i in posmod(turns, 4): im.rotate_90(CLOCKWISE)
	_icons[key] = ImageTexture.create_from_image(im); return _icons[key]
## Lets go of everything, as the game shuts down.
static func tidy() -> void: _tables.clear(); _world.clear(); _painted.clear(); _studio.clear(); _smears.clear(); picture = null; sprite = null; _inked.clear(); _icons.clear()
