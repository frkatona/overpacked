class_name Poser
extends TextureRect
## The knight on the menus, who has an attitude to everything you point at.

const P := {   # right arm, left arm, legs, lean, turn of the body, head, whole turn, lift
	"stand": [Vector3(.35, 0, -.25), Vector3(1.2, 0, .5), .2, -.2, Vector3(0, .15, 0), Vector3(0, -.1, 0), .35, 0.], "welcome": [Vector3(2.5, 0, -.6), Vector3(.5, 0, 1.5), .35, -.3, Vector3(.12, .2, .1), Vector3(-.1, 0, .12), .25, 0.], "reach": [Vector3(1.7, .2, 0), Vector3(-.5, 0, .5), .8, -.75, Vector3(-.3, .5, 0), Vector3(.15, -.2, 0), -.75, -.1],
	"alone": [Vector3(2.75, .3, 0), Vector3(-.3, 0, .9), .3, -.35, Vector3(.1, -.35, 0), Vector3(0, .5, 0), .5, 0.], "think": [Vector3(.5, 0, -.3), Vector3(2.25, .75, 0), .1, -.1, Vector3(.08, .1, 0), Vector3(-.2, .15, .2), .3, 0.], "leave": [Vector3(.6, 0, -.1), Vector3(-.6, 0, .1), .7, -.7, Vector3(-.15, 0, 0), Vector3(0, .8, 0), 2.7, 0.],
	"strike": [Vector3(1.5, 1.25, 0), Vector3(-.6, 0, .7), .95, -.8, Vector3(-.35, .6, 0), Vector3(.2, -.3, 0), .3, -.12], "cheer": [Vector3(3., 0, -.25), Vector3(2.9, 0, .3), .5, -.55, Vector3(.15, 0, 0), Vector3(-.25, 0, 0), .2, .3], "slump": [Vector3(.1, 0, 0), Vector3(.1, 0, 0), 1.45, 1.4, Vector3(-.45, 0, 0), Vector3(-.5, 0, 0), .4, -.42]}
var _view: SubViewport
var _model: Node3D
var _springs: Spring
var _n := {}
var _pose := "stand"
var _pop := 0.
var _flash := 0.
var _beat := 0.
var _mat: ShaderMaterial
var _hand: Node3D

func _init() -> void:
	_view = SubViewport.new(); _view.size = Vector2i(300, 270); _view.own_world_3d = true; _view.transparent_bg = true; _view.use_hdr_2d = true; _view.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(_view); mouse_filter = Control.MOUSE_FILTER_IGNORE; texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; stretch_mode = TextureRect.STRETCH_KEEP; size = Vector2(300, 270)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 2.55; c.position = Vector3(0, 1.02, 8); _view.add_child(c)
	var w := WorldEnvironment.new(); w.environment = Environment.new(); w.environment.background_mode = Environment.BG_COLOR; w.environment.background_color = Color(0, 0, 0, 0); w.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR; _view.add_child(w)
	_model = load("res://models/hero.glb").instantiate(); _view.add_child(_model); for n in ["Hips", "Torso", "Head", "ArmL", "ArmR", "LegL", "LegR", "HandL", "HandR"]: _n[n] = _model.find_child(n)
	_springs = Spring.of(_model); Look.dress(_model, true, {"Tint": "tint1"}); _hand = Node3D.new(); _n.HandR.add_child(_hand); _hand.rotation.x = -2.7; take("porter"); var g := Hero.gear("compass", true); g.position = Vector3(-.05, 0, -.12); g.rotation = Vector3(-1.3, .3, 0); _n.HandL.add_child(g)
	_mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/poster.gdshader"); _mat.set_shader_parameter("ink_kind", Look.ids.ink); _mat.set_shader_parameter("glow_a", Look.ids.glow); material = _mat; texture = _view.get_texture()
func take(sword: String) -> void:
	for o in _hand.get_children(): o.queue_free()
	_hand.add_child(Hero.gear(sword, true))
func strike_pose(p: String, hard := false) -> void:
	if p == _pose and not hard: return
	_pose = p; _pop = 1.; _flash = .05 if hard else 0.
func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	_pop = maxf(0., _pop - dt * 5.); _flash -= dt; _beat -= dt; _mat.set_shader_parameter("palette", Look._tables.A); _mat.set_shader_parameter("rim", Cut.c("pale")); _mat.set_shader_parameter("drop", Look.ink()); _mat.set_shader_parameter("flash", 1. if _flash > 0. else 0.)
	if _beat > 0. and _pop < .9: return
	_beat = 1. / 14.; var t := Time.get_ticks_msec() / 1000.; var p: Array = P[_pose]; var e := .62; var b := sin(t * 2.6) * .04
	_n.ArmR.rotation = _n.ArmR.rotation.lerp((p[0] + Vector3(b * 3., 0, -absf(b) * 2.)) * Hero.OUT, e); _n.ArmL.rotation = _n.ArmL.rotation.lerp((p[1] + Vector3(-b * 3., 0, absf(b) * 2.)) * Hero.OUT, e); _n.LegL.rotation.x = lerpf(_n.LegL.rotation.x, p[2], e); _n.LegR.rotation.x = lerpf(_n.LegR.rotation.x, p[3], e); _n.Torso.rotation = _n.Torso.rotation.lerp(p[4] + Vector3(b * .9, sin(t * 1.3) * .07, sin(t * 1.3) * .05), e); _n.Head.rotation = _n.Head.rotation.lerp(p[5] + Vector3(-b * .8, sin(t * .9) * .16, sin(t * 1.3 + 1.) * .08), e); _n.Hips.rotation.z = lerpf(_n.Hips.rotation.z, -sin(t * 1.3) * .05, e)
	_model.rotation.y = lerp_angle(_model.rotation.y, PI + p[6], e); _model.position.y = lerpf(_model.position.y, p[7] + (absf(sin(t * 5.2)) * .13 if _pose in ["cheer", "welcome"] else 0.), e); _model.scale = Vector3(1. + _pop * .22 - b * .45, 1. - _pop * .28 + b * .7, 1. + _pop * .22 - b * .45)
	if _springs: _springs.step(1. / 14., Transform3D(Basis(Vector3.UP, _model.rotation.y), _model.position), Vector3(sin(t * .9) * 1.6, 0, .6))
