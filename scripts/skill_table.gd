class_name SkillTable
extends Control
## Mr. Loomis's files, open on the counter: four drawers side by side, one for each way of going about things, with six forms in each. A form filled in costs a skill point, and until the round begins
## it can be taken back for nothing, so there's no harm in trying. Below is what the one you point at does, and the shelf with what you have found.

const BOX := 21.
var game: Node
var _mouse := Vector2.ZERO
var _spots := {}
var _t := 0.
var _pops := {}
var _over := ""
var _keys := false
var _quip := ""
var _quip_age := 99.
var _scraps := Cut.Scraps.new()
var _back: ColorRect
var _him: Actor
var _shake := 0.

func _ready() -> void:
	_back = ColorRect.new(); _back.set_anchors_preset(Control.PRESET_FULL_RECT); _back.mouse_filter = Control.MOUSE_FILTER_IGNORE; _back.show_behind_parent = true; var m := ShaderMaterial.new(); m.shader = load("res://shaders/backdrop.gdshader"); _back.material = m; add_child(_back)
	for q in [["one", Look.steady("navy", 0)], ["two", Look.ink()], ["three", Look.steady("teal", 0)], ["ink", Look.ink()]]: m.set_shader_parameter(q[0], q[1])
	_him = Actor.new(1., Vector2i(56, 44)); _him.show_behind_parent = true; add_child(_him); _him.be("loomis"); _him._cam.size = .98; _him._cam.position.y = 1.42; _him.visible = true; _him.feel("mild")
func sync() -> void: _pops.clear(); queue_redraw()
func hello() -> void: _say("hello"); if Hands.pad and _spots.has("wide"): _mouse = _spots.wide.get_center()
func _say(about: String) -> void: _quip = Tale.FILED[about].pick_random(); _quip_age = 0.; _him.feel({hello = "mild", learn = ["warm", "curious", "proud"].pick_random(), forget = "worry", no = "shamed", last = "shock"}[about])
func _process(dt: float) -> void:
	if not visible: return
	var heard := int(_quip_age * 34.); _quip_age += dt; if _quip != "" and heard < _quip.length() and int(_quip_age * 34.) > heard and heard % 2 == 0 and _quip[heard] != " ": Sfx.play("v_loomis", null, .55, pow(2., (_quip.unicode_at(heard) % 7 - 3) / 26.)); _him.syllable()
	_him.talking = _quip != "" and _quip_age < 3. + _quip.length() / 34.; if not _him.talking: _him.feel("mild")
	if Hands.pad: _mouse = (_mouse + Hands.stick(true) * dt * 190.).clamp(Vector2(4, 4), size - Vector2(4, 4))
	_t += dt; _shake = maxf(0., _shake - dt * 4.); _scraps.step(dt); _him.position = Vector2(size.x - 58, -2); _back.set_anchors_preset(Control.PRESET_TOP_LEFT); _back.position = -position; _back.size = get_parent().size; _back.material.set_shader_parameter("size", _back.size); _back.material.set_shader_parameter("t", _t * .5); _back.material.set_shader_parameter("jolt", _shake * .5); queue_redraw()
	var now := ""; for n in _spots: if _spots[n].has_point(_mouse): now = n
	if now != _over: _over = now; if now != "": game.hud.menu._note(.55)
	for k_ in _pops.keys(): _pops[k_] -= dt * 3.; if _pops[k_] <= 0.: _pops.erase(k_)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouse: _mouse = e.position; _keys = false
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT: _press()
		elif e.button_index == MOUSE_BUTTON_RIGHT: _undo()
		accept_event()
func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or not e.pressed or game.hud.menu.visible: return
	var way: Vector2i = Hands.arrow(e)
	if way != Vector2i.ZERO:
		if not _keys and _find() == "" and _spots.has("wide"): _mouse = _spots.wide.get_center()
		else: nudge(way)
		_keys = true
	elif e.echo: return
	elif e.physical_keycode in [KEY_R, KEY_BACKSPACE, KEY_DELETE]: _undo()
	elif e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]: _keys = true; _press()
	else: return
	get_viewport().set_input_as_handled()
func _unhandled_input(e: InputEvent) -> void:
	if not visible or not e is InputEventJoypadButton or not e.pressed: return
	if Hands.hit(e, "take"): _press()
	elif Hands.hit(e, "turn"): _undo()
	elif Hands.hit(e, "back"): Sfx.play("back"); game.hud.counter("")
	else: return
	get_viewport().set_input_as_handled()
func nudge(way: Vector2i) -> void:
	var best := INF; var there := _mouse
	for n in _spots:
		if n.begins_with("lost"): if way.y == 0 and not _over.begins_with("lost"): continue
		var d: Vector2 = _spots[n].get_center() - _mouse; var on := d.dot(Vector2(way)); var off := absf(d.dot(Vector2(way).orthogonal())) * (4. if way.x else 1.2); if on > 3. and on + off < best: best = on + off; there = _spots[n].get_center()   # along a row it keeps to the row
	_mouse = there
func _find() -> String:
	for n in _spots: if _spots[n].has_point(_mouse): return n
	return ""
func _press() -> void:
	var n := _find(); var p: Pack = game.pack
	if n == "leave": Sfx.play("back"); game.hud.counter(""); return
	if not Skills.ALL.has(n): return
	if p.skills.has(n): return
	if not p.learn(n): _no(); return
	var last: bool = Skills.ALL[n].at[1] == 3; _pops[n] = 1.; Sfx.play("stamp"); Sfx.play("merged" if last else "yes", null, .8); _scraps.burst(_spots[n].get_center(), 34 if last else 14, 190., ["gold", "pale", _ink(n)]); _shake = .8 if last else .35; _say("last" if last else "learn")
func _undo() -> void:
	var n := _find(); if not Skills.ALL.has(n) or not game.pack.skills.has(n): return
	if not game.pack.forget(n): _no(); return
	Sfx.play("cut"); Sfx.play("turn", null, .8); _scraps.burst(_spots[n].get_center(), 8, 110., ["pale"], 2); _say("forget")
func _no() -> void: Sfx.play("bad"); _shake = 1.; _scraps.burst(_mouse, 5, 90., ["scarf"], 2); _say("no")

func _ink(id: String) -> String: return Skills.WAYS.filter(func(w): return w.id == Skills.ALL[id].way)[0].ink
func k(kind: String, tone := 1) -> Color: return Look.steady(kind, tone)
## A picture of nine by nine points.
func _art(id: String, at: Vector2, c: Color, z := 2.) -> void:
	var rows: PackedStringArray = Skills.ALL[id].art.split("/"); for y in 9: for x in 9: if rows[y][x] == "#": draw_rect(Rect2(at + Vector2(x, y) * z, Vector2(z, z)), c)
func _draw() -> void:
	if game.pack == null: return
	var p: Pack = game.pack; var ink := Look.ink(); var W := size.x; var J := Vector2(sin(_t * 70.), cos(_t * 57.)) * _shake * 3.; var over := _find(); _spots.clear()
	Cut.word(self, Vector2(10, 11) + J, "Your file", 2, 6., 1., floorf(_t * 4.) * .1 if game.flashes else 0., .0)
	Px.write(self, Vector2(136, 8), "%d skill point%s" % [p.points, "" if p.points == 1 else "s"] if p.points else "No skill points now", k("gold", 2) if p.points else k("pale", 1), 1, 0, ink); Hands.line(self, Vector2(136, 22), "{take} Learn  {turn} Take back", k("pale", 1), 0, ink)
	var CW := (W - 16.) / 4.
	for i in 4:
		var w: Dictionary = Skills.WAYS[i]; var x := 8. + i * CW; var r := Rect2(x + 3, 42, CW - 6, 141); var e := 3. + sin(_t * 1.5 + i) * 1.3
		draw_colored_polygon(PackedVector2Array([r.position + Vector2(-3, -3 - e) + J, Vector2(r.end.x + 3, r.position.y - 3 + e) + J, r.end + Vector2(4, 4) + J, Vector2(r.position.x - 4, r.end.y + 3) + J]), k(w.ink, 1)); Px.panel(self, r, ink, k(w.ink, 0))
		Px.write(self, Vector2(x + CW / 2., 46), w.name, k(w.ink, 2), 1, 1); Px.write(self, Vector2(x + CW / 2., 54), w.says, k("pale", 0).lerp(k("pale", 1), .4), 1, 1)
		var at := func(id: String) -> Vector2: var q: Array = Skills.ALL[id].at; return Vector2(roundf(x + CW / 2.) + q[0] * 24., 74. + q[1] * 30.)
		for id in Skills.of(w.id): for f in Skills.ALL[id].from: var both: bool = p.skills.has(id) and p.skills.has(f); draw_line(at.call(f), at.call(id), k(w.ink, 2) if both else k("dark", 2), 3. if both else 1.)
		for id in Skills.of(w.id):
			var m: Vector2 = at.call(id); var b := Rect2(m - Vector2.ONE * floorf(BOX / 2.), Vector2.ONE * BOX); _spots[id] = b.grow(3); var has: bool = p.skills.has(id); var may := p.can_learn(id); var open := Skills.opens(id, p.skills); var z: float = 1. + .35 * _pops.get(id, 0.); if _pops.has(id): b = Rect2(m - b.size * z / 2., b.size * z)
			if over == id: draw_rect(b.grow(3), k("gold", 2)); draw_rect(b.grow(2), ink)
			elif may and fmod(_t * .9 + i * .2, 1.) < .5: draw_rect(b.grow(2), k(w.ink, 2), false, 1.)
			draw_rect(b.grow(1), k(w.ink, 1) if open or has else k("dark", 2)); draw_rect(b, k(w.ink, 1) if has else k("dark", 0)); _art(id, m - Vector2(9, 9), ink if has else k(w.ink, 2) if open else k("dark", 2).lerp(k("pale", 0), .35))
	# What it does, and what's said about it
	var y0 := 190.; Px.panel(self, Rect2(11, y0, 330, 71), ink, k("gold", 1)); var words := ""; var name_ := ""; var lore := ""; var side := ""; var tint := k("pale", 2)
	if Skills.ALL.has(over): var q: Dictionary = Skills.ALL[over]; name_ = q.name; words = q.text; lore = q.lore; tint = k(_ink(over), 2); side = "Learnt" if p.skills.has(over) else Skills.why_not(over, p.skills) if Skills.why_not(over, p.skills) != "" else "One skill point" if p.points else "No skill points now"
	elif over.begins_with("lost"): var id: String = over.substr(5); var got: bool = game.arena.evening.found.has(id); name_ = Evening.LOST[id][1] if got else "Not found yet"; lore = Evening.LOST[id][2] if got else "Somebody is missing it. Not very much."
	else: name_ = "Lost property"; words = "Every evening three more things that people have lost lie about. Mr. Loomis hears where, if you walk up to him."
	Px.write(self, Vector2(17, y0 + 6), name_, tint, 1); if side != "": Px.write(self, Vector2(335, y0 + 6), side if Px.wide(side) < 200 else side.left(33), k("gold", 1), 1, 2)
	var l := Px.fold(words, 52) if words != "" else PackedStringArray(); for i in l.size(): Px.write(self, Vector2(17, y0 + 18 + i * 8), l[i], k("pale", 1))
	if lore != "": var o := Px.fold(lore, 52); draw_rect(Rect2(17, y0 + 64 - o.size() * 8, 24, 1), k("dark", 2)); for i in o.size(): Px.lean(self, Vector2(17, y0 + 67 - (o.size() - i) * 8), o[i], k("pale", 0).lerp(k("pale", 1), .35))
	# The shelf
	var ids: Array = Evening.LOST.keys(); var found: Dictionary = game.arena.evening.found; Px.panel(self, Rect2(349, y0, W - 360, 48), ink, k("dark", 2)); Px.write(self, Vector2(354, y0 + 4), "Found  %d of %d" % [found.size(), ids.size()], k("pale", 1))
	for i in ids.size(): var r := Rect2(354 + (i % 8) * 14, y0 + 13 + (i / 8) * 11, 11, 9); _spots["lost " + ids[i]] = r.grow(1); draw_rect(r, k("gold", 1) if found.has(ids[i]) else k("dark", 1)); if found.has(ids[i]): draw_rect(Rect2(r.position + Vector2(3, 2), Vector2(5, 5)), ink); draw_rect(Rect2(r.position + Vector2(4, 3), Vector2(3, 3)), k("pale", 2)); if over == "lost " + ids[i]: draw_rect(r.grow(1), k("gold", 2), false, 1.)
	var bk := Rect2(349, y0 + 54, W - 360, 15); _spots.leave = bk; Px.panel(self, bk, k("teal", 2 if over == "leave" else 1), k("teal", 2)); Px.write(self, bk.get_center() - Vector2(0, 5), "Back", ink, 2, 1)
	var said := Px.fair(_quip, 19); var bw := 0; for s in said: bw = maxi(bw, Px.wide(s))
	if _quip != "" and _quip_age < 3. + _quip.length() / 34.: var q := Vector2(W - 66 - bw - 8, 4); Px.panel(self, Rect2(q, Vector2(bw + 10, 6 + said.size() * 8)), ink, k("teal", 2)); var n := int(_quip_age * 34.); for i in said.size(): Px.write(self, q + Vector2(5, 4 + i * 8), said[i].left(maxi(0, n)), k("pale", 2)); n -= said[i].length()
	if Hands.pad or _keys: for q in [[ink, 0.], [k("pale", 2), 1.]]: var i: float = q[1]; draw_colored_polygon(PackedVector2Array([_mouse + Vector2(i, i * 2.4), _mouse + Vector2(12 - i * 2.4, 10 - i * .6), _mouse + Vector2(6, 10 - i * .6), _mouse + Vector2(i, 15 - i * 2.4)]), q[0])
	_scraps.draw(self)
