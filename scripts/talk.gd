class_name Talk
extends Control
## A conversation: two on the stage, a sheet of paper below, and the words typed on it one letter at a time. Press once and the line is all there. Presses don't count
## for a moment after that, so nobody skips a line by leaning on the button; then another brings the next. Escape leaves the conversation.

signal done
const DEAF := .4            # how long the button does nothing after filling in a line
const WIDE := 33            # letters to a row
const LEFT := ["loomis", "knight", "heir"]
const PAUSE := {".": .26, "?": .3, "!": .2, ",": .12, ":": .16}
const VOICE := {loomis = "v_loomis", stamps = "v_stamps", dell = "v_dell", girl = "v_dell", heir = "v_knight", it = "v_it", fitting = "v_it", coat = "v_coat", knight = "v_knight", dummy = "beep", lion = "v_lion", heads = "v_coat", tails = "v_lion"}
var game: Node
var on := false
var lines := []
var at := -1
var shown := 0              # letters typed so far
var deaf := 0.
var text := ""              # the line as it is written, without its stars
var _lean := []             # which letters are leant on
var _rows := PackedStringArray()
var _next := 0.
var _t := 0.
var _age := 0.
var _mood := "mild"
var _who := ""
var _then: Callable
var _back: ColorRect
var _stage := {}
var _front: Control
var _scraps := Cut.Scraps.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_ALWAYS; visible = false
	_back = ColorRect.new(); _back.set_anchors_preset(Control.PRESET_FULL_RECT); _back.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/backdrop.gdshader"); _back.material = m; add_child(_back)
	for s in [-1., 1.]: _stage[s] = Actor.new(s); add_child(_stage[s])
	_front = Control.new(); _front.set_anchors_preset(Control.PRESET_FULL_RECT); _front.mouse_filter = Control.MOUSE_FILTER_IGNORE; _front.draw.connect(_draw_front); add_child(_front)
## Tests that play the game don't sit through it unless they ask to, with --tale.
func play(what: Array, then := Callable()) -> void:
	if what.is_empty() or Net.args.has("lab") and not Net.args.has("tale"):
		if then.is_valid(): then.call()
		return
	if on: stop()
	on = true; visible = true; lines = what; at = -1; _then = then; for a in _stage.values(): a.visible = false; a.who = ""
	_line()
func stop() -> void:
	if not on: return
	on = false; visible = false; _scraps.all.clear(); var f := _then; _then = Callable(); if f.is_valid(): f.call()
	done.emit()
func press() -> void:
	if not on or deaf > 0.: return
	if shown < text.length(): shown = text.length(); deaf = DEAF; Sfx.play("toggle", null, .6); return
	Sfx.play("turn", null, .8, 1. + .06 * (at % 5)); _line()
func full() -> bool: return shown >= text.length()
func _line() -> void:
	at += 1
	if at >= lines.size(): stop(); return
	var l: Array = lines[at]; _who = l[0] if l[0] != "it" or game.act != 2 or game.phase != game.FIGHT else "fitting"; _mood = l[1]; text = ""; _lean.clear(); var lean := false
	for ch in l[2]:
		if ch == "*": lean = not lean; continue
		text += ch; _lean.append(lean)
	_rows = Px.fold(text, WIDE); shown = 0; _next = .16; _age = 0.; deaf = .12; var side := -1. if _who in LEFT else 1.
	for s in _stage: _stage[s].talking = s == side
	var a: Actor = _stage[side]; a.be(_who, game.seats[Net.id()].seat if game.seats.has(Net.id()) else 0); a.visible = true; a.feel(_mood); var other: Actor = _stage[-side]; if other.visible: other.feel(l[3] if l.size() > 3 else {panic = "worry", shout = "shock", sad = "soft", shock = "curious"}.get(_mood, other.mood if other.mood in ["stern", "worry", "sad"] else "mild"))
	if _mood in ["shock", "panic", "shout"]: Sfx.play("stamp", null, .5, 1.2); _scraps.burst(Vector2(size.x * (.27 if side < 0. else .73), 90), 16, 210., ["gold", "scarf", "pale"], 3)
	if _who == "dell" and (at == 0 or lines[at - 1][0] != "dell"): Sfx.play("ring", null, .5)
func _input(e: InputEvent) -> void:
	if not on or game.hud.menu.visible: return
	if Hands.hit(e, "next"): press(); get_viewport().set_input_as_handled()
	elif Hands.hit(e, "no"): Sfx.play("back", null, .7); get_viewport().set_input_as_handled(); stop()
	elif e is InputEventMouseButton: get_viewport().set_input_as_handled()
func _process(dt: float) -> void:
	if not on: return
	_t += dt; _age += dt; deaf = maxf(0., deaf - dt); _scraps.step(dt); var m: Array = Actor.MOODS[_mood]; _next -= dt
	while shown < text.length() and _next <= 0.:
		var ch := text[shown]; shown += 1; var stop_here: bool = shown < text.length() and text[shown] == " " or text == "..."; _next += 1. / m[11] + (PAUSE.get(ch, 0.) if stop_here else 0.)
		if ch != " " and (shown % 2 == 1 or m[11] < 24.): _speak(ch)
		if shown == text.length(): deaf = maxf(deaf, .15)   # whoever meant to fill in the line doesn't lose the next one
	var S := size; var pack: bool = game.phase != game.FIGHT and game.phase != game.OVER; _back.visible = pack; var mat: ShaderMaterial = _back.material; var paper: String = m[14]
	mat.set_shader_parameter("one", Look.steady("plum2", 0)); mat.set_shader_parameter("two", Look.ink()); mat.set_shader_parameter("three", Look.steady(paper, 1 if paper != "pale" else 0) if _who != "girl" else Color("8c8698")); mat.set_shader_parameter("ink", Look.ink()); mat.set_shader_parameter("size", S); mat.set_shader_parameter("t", _t); mat.set_shader_parameter("jolt", maxf(0., 1. - _age * 5.) * .6); mat.set_shader_parameter("see", 0.)
	for s in _stage: var a: Actor = _stage[s]; var f := 1. - pow(1. - a.here, 3.); a.position = Vector2(lerpf(-250., -6., f) if s < 0. else lerpf(S.x, S.x - 244., f), S.y - 292. + (0. if a.talking else 7.)).round()
	_front.queue_redraw(); queue_redraw()
func _speak(ch: String) -> void:
	var a: Actor = _stage[-1. if _who in LEFT else 1.]; a.syllable(); var m: Array = Actor.MOODS[_mood]; Sfx.play(VOICE[_who], null, .85 if m[13] != "small" else .55, m[12] * pow(2., (ch.unicode_at(0) % 7 - 3) / 26.))
func _draw() -> void:   # behind them, while a fight is only holding its breath
	if game.phase == game.FIGHT or game.phase == game.OVER: var S := size; draw_rect(Rect2(Vector2.ZERO, S), Color(Look.ink(), .5)); var y := S.y * .3; draw_colored_polygon(PackedVector2Array([Vector2(-4, y + 34), Vector2(S.x + 4, y - 30), Vector2(S.x + 4, y + 92), Vector2(-4, y + 142)]), Look.steady(Actor.MOODS[_mood][14], 1) if _who != "coat" else Color("5a5768"))
func _draw_front() -> void:
	var S := size; var ink := Look.ink(); var c := _front; var m: Array = Actor.MOODS[_mood]; var side := -1. if _who in LEFT else 1.; var dark := _who in ["it", "fitting", "coat"]; var pop := maxf(0., 1. - _age * 7.); var y := S.y - 77. + pop * 5.; var x := roundf(S.x / 2.) - 214.; var w := 428.; var paper := ink if dark else Cut.c("pale"); var pen := Cut.c("pale") if dark else ink; var wob := sin(_t * 1.6) * 1.2
	c.draw_colored_polygon(PackedVector2Array([Vector2(x - 6, y - 3 + wob), Vector2(x + w + 9, y - 7), Vector2(x + w + 5, y + 73), Vector2(x - 3, y + 70 + wob)]), Look.steady(m[14], 1) if m[14] != "pale" else Cut.c("gold")); c.draw_colored_polygon(PackedVector2Array([Vector2(x - 2, y - 2), Vector2(x + w + 3, y - 1), Vector2(x + w + 1, y + 67), Vector2(x, y + 68)]), ink if not dark else Cut.c("pale")); c.draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + w, y + 1), Vector2(x + w - 1, y + 65), Vector2(x + 2, y + 66)]), paper)
	var name: String = Actor.CAST[_who][4]; var wide := name.length() * 13. + 24.; var nx := x + 8. if side < 0. else x + w - wide - 14.; Cut.tag(c, Vector2(nx, y - 11), wide, 17., -.012 * side, ink, Cut.c("pale"), Look.steady(m[14], 1) if m[14] != "pale" else Cut.c("scarf")); Px.write(c, Vector2(nx + 15, y - 16 - int(side > 0.)), name, Cut.c("gold"), 2)
	var i := 0; var k := 3 if m[13] == "big" else 2
	for r in _rows.size():
		for j in _rows[r].length():
			if i + j >= shown: break
			var ch := _rows[r][j].to_upper(); if ch == " ": continue
			var fresh := clampf(1. - (shown - i - j) * .34, 0., 1.) if shown < text.length() else 0.; var p := Vector2(x + 14 + j * 6 * k, y + 11 + r * 13 - fresh * 3.)
			match m[13]:
				"shake": p += Vector2(randf_range(-1, 1), randf_range(-1, 1)).round() if game.flashes else Vector2(0, sin(i + j) * 1.)
				"wave": p.y += sin(_t * 7. - (i + j) * .55) * 1.8
			var lean: bool = i + j < _lean.size() and _lean[i + j]; if lean: p.y += -absf(sin(_t * 6. + j * .4)) * 1.6
			Px.glyph(c, ch, p.round(), k, Look.steady("bad" if dark else "scarf", 1) if lean else pen.lerp(paper, .28) if m[13] == "small" else pen)
		i += _rows[r].length() + 1
	if full() and deaf <= 0.: Hands.draw(c, Vector2(x + w - 10 - Hands.wide("next"), y + 62 + absf(sin(_t * 6.)) * 3.), "next")
	Hands.line(c, Vector2(S.x / 2. - 10., 7), "{no} Enough talk", Cut.c("pale"), 1, ink); _scraps.draw(c)
