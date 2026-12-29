class_name Actor
extends TextureRect
## Somebody on the stage of a conversation. A mood sets the brows, the eyes, the mouth, the arms and the way they move; speaking moves the rest.

const CAST := {loomis = ["people", "Loomis", 1.88, 1.01, "Mr. Loomis"], stamps = ["people", "Stamps", 2.1, 1.15, "Mrs. Stamps"], dell = ["people", "Dell", 1.72, .92, "Dell, long distance"], girl = ["people", "Dell", 1.72, .92, "A girl, 1961"], knight = ["hero", "", 2.1, 1.02, "You"], heir = ["hero", "", 2.1, 1.02, "You"], it = ["monsters", "Wardrobe", 6.2, 2.75, "The Wardrobe"], fitting = ["monsters", "Fitting", 6.3, 2.75, "The Wardrobe"], coat = ["monsters", "Coat", 3.0, 1.47, "Your coat"]}
## brow (anger, or worry below zero), lift, eyes, mouth, right arm, its bend, left arm, its bend, lean, head, way of moving, letters a second, pitch, lettering, paper
const MOODS := {
	"mild": [0., 0., 1., "Flat", Vector3(.35, 0, -.1), .9, Vector3(.3, 0, .1), .9, 0., Vector3(0, .1, .04), "sway", 32., 1., "plain", "teal"], "stern": [.45, -.01, .75, "Frown", Vector3(.2, 0, -.75), 1.9, Vector3(.2, 0, .75), 1.5, -.05, Vector3(-.08, 0, 0), "jab", 31., .94, "plain", "scarf"], "proud": [.1, .02, .5, "Smile", Vector3(.7, .5, 0), 1.9, Vector3(.1, 0, .5), 1.3, .12, Vector3(.24, .1, 0), "puff", 27., 1., "plain", "gold"], "worry": [-.45, .015, 1.15, "Frown", Vector3(1., .6, 0), 1.7, Vector3(1., -.6, 0), 1.7, -.1, Vector3(-.05, 0, .12), "tremble", 30., 1.08, "plain", "navy"],
	"shamed": [-.4, -.005, .6, "Flat", Vector3(.2, .3, 0), .8, Vector3(.2, -.3, 0), .8, -.22, Vector3(-.36, .25, 0), "droop", 23., .94, "small", "plum"], "panic": [-.6, .035, 1.45, "Open", Vector3(2.8, 0, -.4), .5, Vector3(2.8, 0, .4), .5, .05, Vector3(.1, 0, 0), "shake", 52., 1.3, "shake", "gold"], "sly": [.25, .02, .5, "Smile", Vector3(1.5, .6, 0), 1.5, Vector3(.1, 0, .2), .9, -.16, Vector3(-.05, .35, .16), "sway", 25., .96, "plain", "plum"], "curious": [-.15, .03, 1.2, "Flat", Vector3(1.3, .5, 0), 2.1, Vector3(.2, 0, .1), .8, -.14, Vector3(0, .1, .26), "sway", 31., 1.1, "plain", "teal"],
	"soft": [-.25, .005, .8, "Smile", Vector3(.7, .6, 0), 1.7, Vector3(.6, -.4, 0), 1.6, -.04, Vector3(-.1, .1, .1), "sway", 21., .96, "small", "navy"], "warm": [-.12, .02, .8, "Smile", Vector3(1.2, -.1, 0), .7, Vector3(.6, 0, .3), 1.1, -.1, Vector3(-.04, 0, .12), "sway", 27., 1.04, "plain", "coral"], "sad": [-.55, 0., .55, "Frown", Vector3(.1, 0, 0), .2, Vector3(.1, 0, 0), .2, -.24, Vector3(-.34, 0, .06), "droop", 18., .88, "small", "navy"], "shock": [-.3, .045, 1.55, "Open", Vector3(.5, 0, -1.1), .6, Vector3(.5, 0, 1.1), .6, .16, Vector3(.14, 0, 0), "jolt", 36., 1.18, "plain", "pale"],
	"cheer": [-.1, .03, 1.1, "Smile", Vector3(2.5, 0, -.5), .4, Vector3(.5, 0, .5), 1., .05, Vector3(.12, 0, .1), "bounce", 34., 1.12, "wave", "gold"], "grave": [.2, 0., .8, "Flat", Vector3(.9, 0, -.2), .6, Vector3(.2, 0, .1), .4, -.06, Vector3(-.12, 0, 0), "still", 17., .9, "plain", "plum2"], "shout": [.6, -.01, 1.3, "Open", Vector3(1.6, .1, 0), .1, Vector3(.2, 0, .8), 1.5, -.2, Vector3(.05, 0, 0), "jab", 60., 1.2, "big", "scarf"], "resolute": [.35, .01, 1.1, "Flat", Vector3(1.0, .7, 0), 2.0, Vector3(.05, 0, .05), .1, .1, Vector3(.1, 0, 0), "puff", 28., 1.05, "plain", "scarf"]}
var who := ""
var mood := "mild"
var talking := false
var here := 0.              # how far onto the stage, 0 to 1
var side := 1.              # -1 comes in from the left
var _view: SubViewport
var _cam: Camera3D
var _model: Node3D
var _springs: Spring
var _n := {}
var _rest := {}
var _mat: ShaderMaterial
var _t := 0.
var _beat := 0.
var _pop := 0.
var _blink := 2.
var _say := 0.              # how wide the mouth is just now
var _rise := 0.

func _init(from: float, dims := Vector2i(250, 236)) -> void:
	side = from; _view = SubViewport.new(); _view.size = dims; _view.own_world_3d = true; _view.transparent_bg = true; _view.use_hdr_2d = true; _view.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(_view); mouse_filter = Control.MOUSE_FILTER_IGNORE; texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; stretch_mode = TextureRect.STRETCH_KEEP; size = dims
	_cam = Camera3D.new(); _cam.projection = Camera3D.PROJECTION_ORTHOGONAL; _cam.position.z = 20.; _cam.far = 60.; _view.add_child(_cam); var w := WorldEnvironment.new(); w.environment = Environment.new(); w.environment.background_mode = Environment.BG_COLOR; w.environment.background_color = Color(0, 0, 0, 0); w.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR; _view.add_child(w)
	_mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/poster.gdshader"); _mat.set_shader_parameter("ink_kind", Look.ids.ink); _mat.set_shader_parameter("glow_a", Look.ids.glow); _mat.set_shader_parameter("thin", float(dims.x < 100)); material = _mat; texture = _view.get_texture(); visible = false
func be(name: String, seat := 0) -> void:
	if name == who: return
	who = name; here = 0.; _pop = 1.; _rise = 0.; if _model: _model.queue_free()
	var c: Array = CAST[name]; var all: Node3D = load("res://models/%s.glb" % c[0]).instantiate(); _model = all if c[1] == "" else all.find_child(c[1])
	if _model != all: _model.get_parent().remove_child(_model); _model.owner = null; all.free()
	_view.add_child(_model); _model.position = Vector3.ZERO; _cam.size = c[2]; _cam.position.y = c[3]; Look.dress(_model, true, {"Tint": Look.seat(seat), "black": "dark" if name in ["fitting", "coat"] else "black", "red": "bad" if name == "coat" else "red"}); _n.clear(); _rest.clear()
	for q in _model.find_children("*", "Node3D", true, false):
		var k := str(q.name); if k.length() > 4 and k[-4] == "_" and k.right(3).is_valid_int(): k = k.left(-4)   # the second and third person's parts come numbered
		_n[k] = q; _rest[k] = [q.position, q.rotation]
	_springs = Spring.of(_model)
	if name == "girl": _n.Receiver.visible = false
	if name == "heir":   # it fits
		var them: Node3D = load("res://models/people.glb").instantiate()
		for k in ["Torso", "ArmL", "ArmR"]: var bit: Node3D = them.find_child("Worn" + k); bit.get_parent().remove_child(bit); bit.owner = null; bit.transform = Transform3D.IDENTITY; Look.dress(bit, true, {}); _n[k].add_child(bit)
		them.free()
	for i in 3: for p in ["Coat%d" % i, "Gear%d" % i]: if _n.has(p): _n[p].visible = i == 2
	if name == "knight": var s := Hero.gear("porter", true); s.rotation.x = -2.6; _n.HandR.add_child(s)
func feel(m: String) -> void: if m != mood: _pop = 1.; mood = m
func syllable() -> void: _say = 1.
func _to(n: String, r: Vector3, e: float) -> void: if _n.has(n): _n[n].rotation = _n[n].rotation.lerp(_rest[n][1] + r, e)
func _process(dt: float) -> void:
	var seen := is_visible_in_tree() and _model != null; _view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if seen else SubViewport.UPDATE_DISABLED
	if not seen: return
	_t += dt; here = minf(1., here + dt * 4.5); _pop = maxf(0., _pop - dt * 4.5); _say = maxf(0., _say - dt * 9.); _blink -= dt; _beat -= dt; if _blink < -.12: _blink = randf_range(1.4, 4.2)
	_mat.set_shader_parameter("palette", Look._tables["E" if who in ["coat", "girl"] else "A"]); _mat.set_shader_parameter("rim", Cut.c("pale") if talking else Cut.c("pale").darkened(.45)); _mat.set_shader_parameter("drop", Look.ink()); _mat.set_shader_parameter("dim", 0. if talking or size.x < 100. else 1.)
	if _beat > 0.: return
	_beat = 1. / 14.; var m: Array = MOODS[mood]; var e := .55; var spoken := _say if talking else 0.; var live := 1. if talking else .35; var turn := PI - side * .3; var at := Vector3.ZERO; var tilt := 0.; var fat := Vector3.ONE; var ar: Vector3 = m[4]; var fr: float = m[5]; var al: Vector3 = m[6]; var fl: float = m[7]; var head: Vector3 = m[9]; var lean: float = m[8]; var q := sin(_t * 2.4)
	match m[10]:
		"sway": tilt = q * .03 * live; ar.x += q * .12 * live; head.z += sin(_t * 1.7) * .05
		"shake": at.x = randf_range(-.035, .035); at.y = absf(sin(_t * 17.)) * .05 * live; ar += Vector3(randf_range(-.3, .3), 0, randf_range(-.3, .3)); al += Vector3(randf_range(-.3, .3), 0, randf_range(-.3, .3)); head.y = sin(_t * 15.) * .3
		"tremble": at.x = randf_range(-.01, .01); ar.x += sin(_t * 19.) * .05; al.x += cos(_t * 17.) * .05; head.y = sin(_t * 2.8) * .28
		"droop": at.y = -.05; tilt = q * .015
		"puff": fat = Vector3(1.03, 1.03, 1.03) + Vector3.ONE * q * .015; at.y = .02
		"jab": ar.x += spoken * .7; head.x -= spoken * .12; at.y = spoken * .02
		"bounce": at.y = absf(sin(_t * 6.5)) * .09 * live; tilt = sin(_t * 6.5) * .05 * live; ar.z += sin(_t * 9.) * .35 * live
		"jolt": at.y = _pop * .16; at.x = randf_range(-.02, .02) * _pop
		"still": at.y = q * .006
	head.x += spoken * .09
	if who == "loomis":   # he doesn't stand up; and when he does, it makes very little difference
		_rise = lerpf(_rise, .05 if mood == "resolute" else 0., .4); at.y += _rise; at.x *= 1.
	var big := _cam.size / 1.8; _model.position = _model.position.lerp(at * big, .7) if who != "loomis" else Vector3.ZERO; _model.rotation.y = lerp_angle(_model.rotation.y, turn, e); _model.scale = fat * Vector3(1. + _pop * .12, 1. - _pop * .14, 1. + _pop * .12)
	if _n.has("ForeR"):   # the people
		if who == "loomis": _n.Body.position = _rest.Body[0] + at
		_to("Body", Vector3(lean, 0, tilt), e); _to("Head", head, e)
		if who == "dell": ar = Vector3(1.15, .15, -.35) + Vector3(0, 0, q * .03); fr = 2.25   # that arm has the telephone
		_to("ArmR", ar, e); _to("ForeR", Vector3(fr, 0, 0), e); _to("ArmL", al, e); _to("ForeL", Vector3(fl, 0, 0), e)
		for s in [["L", -1.], ["R", 1.]]: _n["Brow" + s[0]].rotation.z = lerpf(_n["Brow" + s[0]].rotation.z, m[0] * s[1], e); _n["Brow" + s[0]].position.y = lerpf(_n["Brow" + s[0]].position.y, _rest["Brow" + s[0]][0].y + m[1] + spoken * .008, e); _n["Eye" + s[0]].scale.y = .1 if _blink < 0. and m[2] < 1.4 else m[2]
		var mouth: String = "Open" if spoken > .35 else m[3] if m[3] != "Open" or not talking or spoken <= 0. else "Open"; for k in ["Flat", "Open", "Smile", "Frown"]: _n["Mouth" + k].visible = k == mouth
		_n.MouthOpen.scale = Vector3(1., .55 + spoken * .7 + (.5 if mood in ["panic", "shout", "shock"] else 0.), 1.)
	elif who in ["knight", "heir"]:
		_to("Torso", Vector3(lean, 0, tilt), e); _to("Head", head * 1.3, e); _to("ArmR", ar * .8, e); _to("ArmL", al * .9, e); _to("LegL", Vector3(.12, 0, 0), e); _to("LegR", Vector3(-.12, 0, 0), e)
	else:   # the wardrobe speaks with its doors, and the coat by raising its hat
		_to("Body", Vector3(lean * .5, 0, tilt), e); _to("ArmR", ar * (.9 if who != "it" else .75), e); _to("ArmL", al * (.9 if who != "it" else .75), e); if _n.has("DoorL"): _n.DoorL.rotation.y = .06 + spoken * .62; _n.DoorR.rotation.y = -.06 - spoken * .62
		if _n.has("Eyes"): _n.Eyes.scale.y = .12 if _blink < 0. else clampf(m[2], .55, 1.25)
		if _n.has("Hat"): _n.Hat.position.y = _rest.Hat[0].y + spoken * .13 + q * .012; _n.Hat.rotation = Vector3(-head.x * .5, 0, head.z + q * .03); for i in 5: _n["Tail%d" % i].rotation.x = -.14 - .07 * sin(_t * 2.6 + i * 1.7)
	if _springs: _springs.step(1. / 14., Transform3D(Basis(Vector3.UP, _model.rotation.y), _model.position), Vector3(sin(_t * .9) * 1.6, 0, .6))
