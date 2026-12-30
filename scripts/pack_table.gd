class_name PackTable
extends Control
## The evidence board: the counter where things are bought, the pack, the bench, and what it all adds up to. Red string goes from whatever helps to whatever it helps.

const C := 24.             # a cell
const ROW := 7             # how many go in a row of what's set aside
const SHELF := Vector2(23, 18)
var game: Node
var held: Variant = null    # {id, level, turns} in the hand
var _from := {}             # where it came from, to go back to
var _grab := Vector2.ZERO
var _spots := {}            # what is where this frame: name -> Rect2
var _mouse := Vector2.ZERO
var _t := 0.
var _pops := {}
var ready_on := false
var _keys := false           # the arrows are pointing, and not the mouse
var _links := []            # what does something for what I point at: {name, r: Rect2, out, into, now}
var _scraps := Cut.Scraps.new()
var _shake := 0.
var _stamp := 9.
var _over := ""             # what the mouse is on, so that each new thing plays a note
var _back: ColorRect
var _quip := ""             # what Mrs. Stamps has just said
var _quip_age := 99.
var _her: Actor             # behind the counter, seeing over it
func _says(about: String) -> void: if randf() < .8 or about in ["poor", "ready"]: _quip = Tale.QUIPS[about].pick_random(); _quip_age = 0.; _her.feel({buy = "sly", poor = "stern", sell = "proud", merge = "curious", roll = "worry", ready = "warm"}[about])
func _ready() -> void:
	_back = ColorRect.new(); _back.set_anchors_preset(Control.PRESET_FULL_RECT); _back.mouse_filter = Control.MOUSE_FILTER_IGNORE; _back.show_behind_parent = true; var m := ShaderMaterial.new(); m.shader = load("res://shaders/backdrop.gdshader"); _back.material = m; add_child(_back); _her = Actor.new(-1., Vector2i(56, 44)); _her.show_behind_parent = true; add_child(_her); _her.be("stamps"); _her._cam.size = .98; _her._cam.position.y = 1.46; _her.position = Vector2(0, -2); _her.visible = true; _her.feel("stern")
	for q in [["one", Look.steady("plum2", 0)], ["two", Look.ink()], ["three", Look.steady("plum", 0)], ["ink", Look.ink()]]: m.set_shader_parameter(q[0], q[1])
## Something good or bad has happened, somewhere on the board.
func _hooray(sound: String, at: Vector2, n := 14, kinds := ["gold", "scarf", "pale", "teal"]) -> void: Sfx.play(sound); _scraps.burst(at, n, 60. + n * 7., kinds)
func _no() -> void: Sfx.play("bad"); _shake = 1.; _scraps.burst(_mouse, 5, 90., ["scarf"], 2)

func pack() -> Pack: return game.pack
func sync() -> void:
	var p := Net.id() if multiplayer.multiplayer_peer else 1
	ready_on = game.seats.has(p) and game.seats[p].ready
	if not visible: put_back()
	queue_redraw()
func _process(dt: float) -> void:
	if not visible: return
	var heard := int(_quip_age * 34.); _quip_age += dt; if _quip != "" and heard < _quip.length() and int(_quip_age * 34.) > heard and heard % 2 == 0 and _quip[heard] != " ": Sfx.play("v_stamps", null, .55, pow(2., (_quip.unicode_at(heard) % 7 - 3) / 26.)); _her.syllable()
	_her.talking = _quip != "" and _quip_age < 3. + _quip.length() / 34.; if not _her.talking: _her.feel("stern")
	if Hands.pad: _mouse = (_mouse + Hands.stick(true) * dt * 190.).clamp(Vector2(4, 4), size - Vector2(4, 4))
	_t += dt; _stamp += dt; _shake = maxf(0., _shake - dt * 4.); _scraps.step(dt); queue_redraw(); _back.set_anchors_preset(Control.PRESET_TOP_LEFT); _back.position = -position; _back.size = get_parent().size; _back.material.set_shader_parameter("size", _back.size); _back.material.set_shader_parameter("t", _t * .6); _back.material.set_shader_parameter("jolt", _shake * .5)
	var now := ""; for n in _spots: if _in(n): now = n
	if pack() and now == "":
		var t: Variant = pack().at(cell_at(_mouse))
		if t != null: now = "thing %d %d" % [t.x, t.y]
		elif pack().can_sew(cell_at(_mouse)): now = "sew %s" % cell_at(_mouse)
	if now != _over: _over = now; if now != "" and held == null and not now.begins_with("bench") and now != "sell": game.hud.menu._note(.55)
	for k in _pops.keys(): _pops[k] -= dt * 3.; if _pops[k] <= 0.: _pops.erase(k)
func _origin() -> Vector2: return Vector2(roundf(size.x / 2.) - 94, 42)
func cell_at(p: Vector2) -> Vector2i: return Vector2i(((p - _origin()) / C).floor())
func _where() -> Vector2i: return Vector2i(((_mouse - _grab - _origin()) / C).round())

# Hands ------------------------------------------------------------------------------------

func _gui_input(e: InputEvent) -> void:
	if pack() == null: return
	if e is InputEventMouse: _mouse = e.position; _keys = false
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: _press()
			else: _drop()
		elif e.pressed and e.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: turn()
		accept_event()
func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or not e.pressed or pack() == null or game.hud.talk.on or game.hud.menu.visible: return
	var way: Vector2i = Hands.arrow(e)
	if way != Vector2i.ZERO: _keys = true; nudge(way)
	elif e.echo: return
	elif e.physical_keycode == KEY_R: turn()
	elif e.physical_keycode == KEY_N and not ready_on: _roll()
	elif e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		_keys = true
		if held != null: _drop(true)
		else:
			_press(); if held != null and _from.kind != "pack": _first_room()
	elif e.physical_keycode in [KEY_BACKSPACE, KEY_DELETE] and held != null: put_back(); Sfx.play("back")
	else: return
	get_viewport().set_input_as_handled()
## With a controller the hand goes from thing to thing with the cross, or anywhere with the stick, and what it has taken stays in it until it's put down.
func _unhandled_input(e: InputEvent) -> void:
	if not visible or not e is InputEventJoypadButton or not e.pressed or pack() == null: return
	if Hands.hit(e, "take"):
		if held != null: _drop(true)
		else:
			_press(); if held != null and _from.kind != "pack": _first_room()
	elif Hands.hit(e, "turn"): turn()
	elif Hands.hit(e, "back"):
		if held != null: put_back(); Sfx.play("back")
		elif ready_on: game.ready_up(false); Sfx.play("click")
		elif game.phase == game.PACK: Sfx.play("back"); game.hud.counter("")
	elif Hands.hit(e, "roll"):
		if not ready_on: _roll()
	elif Hands.hit(e, "go"):
		if ready_on: game.ready_up(false); Sfx.play("click")
		else: put_back(); _go()
	else: return
	get_viewport().set_input_as_handled()
## Where it could go: onto its twin, or the first place with room, turned if need be.
func _first_room() -> void:
	var b := Vector2(Items.box(held.id, held.turns)); _grab = b * C / 2.
	for t in pack().things: if pack().twin(held, Vector2i(t.x, t.y)) != null: _mouse = _origin() + (Vector2(t.x, t.y) + Vector2.ONE * .5) * C; return
	for n in 4:
		for y in Pack.H: for x in Pack.W: if pack().fits(held, Vector2i(x, y)): _mouse = _origin() + Vector2(x, y) * C + _grab; return
		held.turns = (held.turns + 1) % 4; _grab = Vector2(Items.box(held.id, held.turns)) * C / 2.
func nudge(way: Vector2i) -> void:
	if pack() == null: return
	if held != null:
		var b := Items.box(held.id, held.turns); var w := _where() + way
		if _mouse.y < _origin().y + Pack.H * C + 4.:
			if w.y + b.y > Pack.H and way.y > 0: _mouse = _spots["bench%d" % clampi(int((_mouse.x - _origin().x) / SHELF.x), 0, ROW - 1)].get_center(); return
			_mouse = _origin() + Vector2(clampi(w.x, 0, Pack.W - b.x), clampi(w.y, 0, Pack.H - b.y)) * C + _grab; return
		if way.y < 0 and _mouse.y < _origin().y + Pack.H * C + 18. + SHELF.y: _mouse = _origin() + Vector2(clampi(int((_mouse.x - _origin().x) / C), 0, Pack.W - b.x), Pack.H - b.y) * C + _grab; return
	var to: Array = []
	for n in _spots: if (held != null and (n == "sell" or n.begins_with("bench"))) or (held == null and n != "sell" and not (n.begins_with("bench") and pack().bench[int(n.right(1))] == null)): to.append(_spots[n].get_center())
	if held == null:
		for t in pack().things: to.append(_origin() + (Vector2(pack().cells_of(t)[0]) + Vector2.ONE * .5) * C)
		if pack().stitches > 0: for x in Pack.W: for y in Pack.H: if pack().can_sew(Vector2i(x, y)): to.append(_origin() + (Vector2(x, y) + Vector2.ONE * .5) * C)
	var best := INF; var there := _mouse
	for q in to: var d: Vector2 = q - _mouse; var on := d.dot(Vector2(way)); var off := absf(d.dot(Vector2(way).orthogonal())); if on > 3. and on + off * 2.2 < best: best = on + off * 2.2; there = q
	_mouse = there
func turn() -> void:
	if held == null: return
	var b := Items.box(held.id, held.turns); held.turns = (held.turns + 1) % 4; _grab = Vector2(b.y * C - _grab.y, _grab.x); Sfx.play("pick")
func _take(what: Dictionary, from: Dictionary, corner: Vector2) -> void: held = {id = what.id, level = what.get("level", 1), turns = what.get("turns", 0)}; _from = from; _grab = _mouse - corner; Sfx.play("pick")
func _go() -> void: _hooray("packed", _origin() + Vector2(96, 72), 46); _shake = 1.; _stamp = 0.; game.ready_up(true); _says("ready")
func _roll() -> void:
	if pack().pay_for_roll(game.round_number, game.luck): _hooray("roll", _mouse, 12); Sfx.play("toggle"); _says("roll")
	else: _no()
func _press() -> void:
	if ready_on:
		if _in("ready"): game.ready_up(false); Sfx.play("click")
		elif _in("leave"): Sfx.play("back"); game.hud.counter("")
		return
	for n in _spots:
		if not _in(n): continue
		if n == "ready": _go(); return
		if n == "leave": Sfx.play("back"); game.hud.counter(""); return
		if n == "roll": _roll(); return
		if n == "copy": DisplayServer.clipboard_set(Net.code); _hooray("yes", _mouse, 12); _pops.copy = 3.; return
		if n.begins_with("keep"): var o: Variant = pack().offers[int(n.right(1))]; if o: o.kept = not o.kept; Sfx.play("toggle", null, 1., 1.2 if o.kept else .8); return
	for i in pack().offers.size():
		var o: Variant = pack().offers[i]
		if o != null and _in("offer%d" % i):
			if pack().price(o.id) > pack().gold: _no(); _pops.gold = 1.; _says("poor"); return
			_take(o, {kind = "shop", i = i}, _mouse - Vector2(Items.box(o.id)) * C / 2.); return
	for i in Pack.BENCH: if pack().bench[i] != null and _in("bench%d" % i): var b: Dictionary = pack().bench[i]; pack().bench[i] = null; _take(b, {kind = "bench", i = i}, _mouse - Vector2(Items.box(b.id, b.turns)) * C / 2.); return
	var c := cell_at(_mouse); var t: Variant = pack().at(c)
	if t != null: pack().remove(t); _take(t, {kind = "pack", x = t.x, y = t.y, turns = t.turns}, _origin() + Vector2(t.x, t.y) * C)
	elif pack().sew(c): _hooray("zip", _origin() + (Vector2(c) + Vector2.ONE * .5) * C, 10, ["gold", "scarf"]); _pops[c] = 1.
func _in(n: String) -> bool: return _spots.has(n) and _spots[n].has_point(_mouse)
func _paid() -> void: if _from.kind == "shop": pack().gold -= pack().price(held.id); pack().offers[_from.i] = null; _hooray(["yes", "yes2", "yes3"].pick_random(), _mouse, 16); _says("buy")
func _drop(hold := false) -> void:
	if held == null: return
	var p := pack(); var w := _where(); var twin: Variant = p.twin(held, cell_at(_mouse))
	if twin != null: _paid(); twin.level += 1; held = null; _hooray("merged", _mouse, 40, ["gold", "pale"]); _shake = .5; _says("merge"); for c in p.cells_of(twin): _pops[c] = 1.
	if twin != null: return
	if _from.kind != "shop" and not p.swap_plan(held, w, _from).is_empty() and _over_pack():
		var plan := p.swap_plan(held, w, _from); p.swap(held, w, _from); held = null; Sfx.play("place"); Sfx.play("turn", null, .8, 1.2); _scraps.burst(_mouse, 10, 120., ["teal", "gold"], 2); for q in plan: if q.has("x"): for c in p.cells_of(q.t): _pops[c] = .7
		return
	if p.fits(held, w): _paid(); p.place(held, w); held = null; Sfx.play("place"); Sfx.play("cut", null, .7, pow(2., [0, 3, 5, 6, 7, 10, 12, 15][w.x] / 12.)); _scraps.burst(_mouse, 6, 100., ["pale", "gold"], 2); return
	for i in Pack.BENCH:
		if not _in("bench%d" % i): continue
		var o: Variant = p.bench[i]
		if o == null: _paid(); p.bench[i] = held; held = null; Sfx.play("place"); return
		if o.id == held.id and o.level == held.level and o.level < Items.TOP_LEVEL: _paid(); o.level += 1; held = null; _hooray("merged", _mouse, 40, ["gold", "pale"]); return
		if _bench_swap(i): held = null; Sfx.play("place"); Sfx.play("turn", null, .8, 1.2); return
	if _in("sell") and _from.kind != "shop": p.sell(held); held = null; _hooray("sell", _mouse, 22, ["gold"]); Sfx.play("stamp", null, .6); _says("sell"); return
	if cell_at(_mouse).x >= 0 and cell_at(_mouse).x < Pack.W and _mouse.y > _origin().y and _mouse.y < _origin().y + Pack.H * C: _no()
	else: Sfx.play("pick")
	if not hold: put_back()
func _over_pack() -> bool: var c := cell_at(_mouse); return c.x >= 0 and c.y >= 0 and c.x < Pack.W and c.y < Pack.H
## What's in the hand goes where that one was set aside, and that one goes where the hand took its own from.
func _bench_swap(i: int, only_ask := false) -> bool:
	var p := pack(); var o: Variant = p.bench[i]; if o == null or held == null or _from.kind == "shop": return false
	if _from.kind == "bench":
		if not only_ask: p.bench[_from.i] = o; p.bench[i] = held
		return true
	for n in 4:   # as near to where the other was as it will go
		var q := {id = o.id, level = o.level, turns = (int(o.get("turns", 0)) + n) % 4}
		for d in [Vector2i.ZERO, Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT, Vector2i(-1, -1), Vector2i(1, 1)]:
			if not p.fits(q, Vector2i(_from.x, _from.y) + d): continue
			if not only_ask: p.place(q, Vector2i(_from.x, _from.y) + d); p.bench[i] = held
			return true
	return false
func put_back() -> void:
	if held == null or pack() == null: held = null; return
	match _from.get("kind", ""):
		"pack": held.turns = _from.turns; pack().place(held, Vector2i(_from.x, _from.y))
		"bench": pack().bench[_from.i] = held
	held = null

# Drawing --------------------------------------------------------------------------------------

func k(kind: String, tone := 1) -> Color: return Look.colour(kind, tone)
func _rare(id: String) -> Color: return TINTS[Items.ALL[id].rare][1]
func _item(id: String, corner: Vector2, turns: int, level: int, small := false) -> void:
	draw_texture(Look.icon(id, 10 if small else 24, turns), corner.round() - Vector2(3, 3)); var b := Vector2(Items.box(id, turns)) * (10. if small else 24.); for i in level - 1: _star(corner + Vector2(b.x - 5 - i * 8, 5), 4.)
## A place in the counter in the colour of what lies there, dark, middling and light; and since not everybody tells colours apart, with a stone for each step: one, two, three, and four for an heirloom, which also can't
## help catching the light.
const TINTS := [[Color("24222c"), Color("8c8798"), Color("f4efe2")], [Color("0b3a38"), Color("22b498"), Color("a8ffe0")], [Color("33165c"), Color("a45cf4"), Color("e6c8ff")], [Color("5a2a04"), Color("ffb01c"), Color("fff0a0")]]
func _shelf(r: Rect2, rare: int, n: int) -> void:
	var c: Array = TINTS[rare]; draw_rect(r, c[0]); draw_rect(Rect2(r.position, Vector2(7, r.size.y)), c[1]); if rare: draw_rect(r, c[1], false, 1.)
	if rare == 3: var x := fmod(_t * 60. + n * 37., 260.) - 20.; for j in int(r.size.y) - 2: var w := x - j * .5; if w > 7. and w < r.size.x - 4.: draw_rect(Rect2(r.position + Vector2(w, j + 1), Vector2(3, 1)), Color(c[1], .75))
	for j in rare + 1: var m := r.position + Vector2(3.5, r.size.y / 2. + (j - rare / 2.) * 6.); draw_colored_polygon(PackedVector2Array([m + Vector2(0, -3), m + Vector2(3, 0), m + Vector2(0, 3), m + Vector2(-3, 0)]), Look.ink()); draw_colored_polygon(PackedVector2Array([m + Vector2(0, -2), m + Vector2(2, 0), m + Vector2(0, 2), m + Vector2(-2, 0)]), c[2])
func _star(at: Vector2, r: float) -> void:
	var p := PackedVector2Array(); for i in 10: p.append(at + Vector2.UP.rotated(i * PI / 5.) * (r if i % 2 == 0 else r * .5))
	var o := PackedVector2Array(); for q in p: o.append(at + (q - at) * 1.6)
	draw_colored_polygon(o, Look.ink()); draw_colored_polygon(p, k("gold", 2))
func _button(n: String, r: Rect2, s: String, kind: String, on := true, big := 1) -> void: _spots[n] = r; Px.panel(self, r, k(kind, 2 if _in(n) and on else 1) if on else k("dark", 2), k(kind, 2) if on else k("dark", 2)); Px.write(self, r.position + Vector2(r.size.x / 2., (r.size.y - 5 * big) / 2.), s, Look.ink(), big, 1)
func _string(a: Vector2, b: Vector2) -> void:
	var p := PackedVector2Array(); for i in 13: var t := i / 12.; p.append((a.lerp(b, t) + Vector2.DOWN * 4. * sin(PI * t)).round())
	draw_polyline(p, Look.ink(), 4.); draw_polyline(p, k("scarf", 1), 2.)
	for q in [[a, "scarf"], [b, "gold"]]: draw_circle(q[0], 4., Look.ink()); draw_circle(q[0], 3., k(q[1], 1)); draw_rect(Rect2(q[0].round() - Vector2(1, 2), Vector2(2, 1)), k("pale", 2))
## Everything on the screen that the one pointed at, or in the hand, does something for, or that does something for it: what touches it now, and what would if it did.
func _find_links(me_: Dictionary) -> void:
	_links.clear(); var p := pack(); var O := _origin(); var near := []; var held_there := {}
	if held != null:
		var w := _where(); if _over_pack() and p.fits(held, w): held_there = {id = held.id, level = held.level, turns = held.turns, x = w.x, y = w.y}; near = p.touching(held_there)
	elif me_.has("x"): near = p.touching(me_)
	var all_ := []
	for t in p.things:
		var lo := Vector2(99, 99); var hi := Vector2.ZERO; for c in p.cells_of(t): lo = lo.min(Vector2(c)); hi = hi.max(Vector2(c) + Vector2.ONE)
		all_.append([t, Rect2(O + lo * C, (hi - lo) * C)])
	for i in Pack.BENCH: if p.bench[i] != null and _spots.has("bench%d" % i): all_.append([p.bench[i], _spots["bench%d" % i]])
	for i in p.offers.size(): if p.offers[i] != null and _spots.has("offer%d" % i): all_.append([p.offers[i], _spots["offer%d" % i]])
	for q in all_:
		if is_same(q[0], me_): continue
		var out := Pack.helps(me_, q[0]); var into := Pack.helps(q[0], me_); if out == "" and into == "": continue
		_links.append({t = q[0], r = q[1], out = out, into = into, now = near.any(func(o): return is_same(o, q[0]))})
## A frame round each of them, in one colour for what is helped and another for what helps, whole if it's so already and broken if they'd have to touch; and everything else a little darker.
func _show_links(me_: Dictionary) -> void:
	_find_links(me_); var p := pack(); var O := _origin(); var shade := Color(Look.ink(), .62)
	for t in p.things: if not is_same(t, me_) and not _links.any(func(l): return is_same(l.t, t)): for c in p.cells_of(t): draw_rect(Rect2(O + Vector2(c) * C, Vector2.ONE * C).grow(-1), shade)
	for n in _spots:
		if not (n.begins_with("offer") or n.begins_with("bench")): continue
		var o: Variant = p.offers[int(n.substr(5))] if n.begins_with("offer") else p.bench[int(n.substr(5))]; if o != null and not is_same(o, me_) and not _links.any(func(l): return is_same(l.t, o)): draw_rect(_spots[n], shade)
	for l in _links:
		var c := k("gold", 2) if l.out != "" else k("glow2", 1); var r: Rect2 = l.r.grow(1. + float(fmod(_t, .6) < .3)); draw_rect(r.grow(1), Look.ink(), false, 1.)
		if l.now: draw_rect(r, c, false, 2.)
		else:
			for e in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end], [Vector2(r.position.x, r.end.y), r.end], [r.position, Vector2(r.position.x, r.end.y)]]: draw_dashed_line(e[0], e[1], Look.ink(), 4., 5.); draw_dashed_line(e[0], e[1], c, 2., 5.)
	for l in _links:
		var words: String = l.out if l.out != "" else l.into; var c := k("gold", 2) if l.out != "" else k("glow2", 1); var small := Px.fold(words, 12)[0] if Px.wide(words) > 80 else words; var at := Vector2(clampf(l.r.get_center().x, Px.wide(small) / 2. + 4., size.x - Px.wide(small) / 2. - 4.), l.r.end.y - 5. if l.r.position.x > 124. else l.r.position.y - 2.).round()
		draw_rect(Rect2(at - Vector2(Px.wide(small) / 2. + 2, 1), Vector2(Px.wide(small) + 3, 7)), Look.ink()); Px.write(self, at, small, c, 1, 1)
func _draw() -> void:
	if pack() == null: return
	var p := pack(); _spots.clear(); var O := _origin(); var ink := Look.ink(); var over: Variant = null; var W := size.x; var J := Vector2(sin(_t * 70.), cos(_t * 57.)) * _shake * 3.
	for q in [[Rect2(7, 40, 122, 186), "scarf", 1.], [Rect2(O - Vector2.ONE * 5, Vector2(Pack.W, Pack.H) * C + Vector2.ONE * 10), "gold", -1.], [Rect2(W - 131., 40, 124, 154), "teal", 1.]]: var r: Rect2 = q[0]; var e := 4. + sin(_t * 1.7 + r.position.x) * 1.5; draw_colored_polygon(PackedVector2Array([r.position + Vector2(-3, -4 - e * q[2]) + J, Vector2(r.end.x + 5, r.position.y - 4 + e * q[2]) + J, r.end + Vector2(6, 6 + e * .5) + J, Vector2(r.position.x - 5, r.end.y + 5 - e * .5) + J]), k(q[1], 1))   # a sheet of coloured paper under every panel, not quite straight
	var head := "What have you got on you" if game.phase == game.PACK else "Pack while you wait"; Cut.word(self, Vector2(roundf(W / 2. - (head.length() * 14. - head.count(" ") * 8.) / 2.), 11) + J, head, 2, 4., 1., floorf(_t * 4.) * .1 if game.flashes else 0., .0)
	if game.ends > 0. and game.phase == game.PACK: Px.write(self, Vector2(W / 2., 24), "Round %d in %d seconds" % [game.round_number, maxi(0, ceili(game.ends - Net.now()))], k("bad", 1), 1, 1, ink)
	else: Hands.line(self, Vector2(W / 2., 26), ("Round %d   {take} Take   {turn} Turn   {roll} New stock   {go} Go out" if Hands.pad else "Round %d   {take} Drag, or arrows and {yes}   {turn} Turn   On its twin: better") % game.round_number, k("pale", 1), 1, ink)
	# The counter
	var sx := 7.; Px.panel(self, Rect2(sx, 40, 122, 186), ink, k("coral", 1)); Px.write(self, Vector2(sx + 5, 45), "The counter", k("coral", 2)); Px.write(self, Vector2(sx + 117, 45), "%dG" % p.gold, k("gold", 2) if not _pops.has("gold") else k("bad", 1), 1, 2)
	for i in p.offers.size():
		var r := Rect2(sx + 4, 54 + i * 31, 114, 29); var o: Variant = p.offers[i]
		if o == null: draw_rect(r, k("dark", 1)); Px.write(self, r.get_center() - Vector2(0, 3), "Sold", k("dark", 2), 1, 1); continue
		_spots["keep%d" % i] = Rect2(r.end - Vector2(28, 11), Vector2(26, 9)); _spots["offer%d" % i] = r; _shelf(r, Items.ALL[o.id].rare, i); var small := Look.icon(o.id, 10); var s := small.get_size()
		if s.y > 32.: small = Look.icon(o.id, 10, 1); s = small.get_size()   # long things lie down
		if not (held != null and _from.kind == "shop" and _from.i == i): draw_texture(small, (r.position + Vector2(9, 14.5 - s.y / 2.) if s.x > 22. else r.position + Vector2(20 - s.x / 2., 14.5 - s.y / 2.)).round())
		var tx := 33. if s.x < 24. else s.x + 11.; var words := Px.fold(Items.ALL[o.id].name, 13 if s.x < 24. else 9); for j in words.size(): Px.write(self, r.position + Vector2(tx, 4 + j * 7), words[j], TINTS[Items.ALL[o.id].rare][2])
		Px.write(self, r.position + Vector2(tx, 21), "%dG" % p.price(o.id), k("gold", 1) if p.price(o.id) <= p.gold else k("bad", 0)); draw_rect(_spots["keep%d" % i], k("teal", 1) if o.kept else k("dark", 2)); Px.write(self, _spots["keep%d" % i].position + Vector2(13, 2), "Kept" if o.kept else "Keep", ink if o.kept else k("pale", 1), 1, 1)
		if _in("offer%d" % i): over = o
	_button("roll", Rect2(sx + 4, 211, 114, 12), "New stock  %dG" % p.reroll, "gold", p.gold >= p.reroll)
	# The pack
	Px.panel(self, Rect2(O - Vector2.ONE * 5, Vector2(Pack.W, Pack.H) * C + Vector2.ONE * 10), k("strap", 1), k("bag", 1)); var hover := cell_at(_mouse)
	for x in Pack.W:
		for y in Pack.H:
			var c := Vector2i(x, y); var r := Rect2(O + Vector2(c) * C, Vector2.ONE * C); var lit := _pops.has(c)
			if p.open.has(c): draw_rect(r, ink); draw_rect(r.grow(-1), Color.WHITE if lit else k("glow", 2).lerp(k("bag", 2), .25 if (x + y) % 2 else .42))
			elif p.can_sew(c): draw_rect(r.grow(-1), k("strap", 2) if hover == c and held == null else k("strap", 0)); draw_rect(r.grow(-2), k("gold", 1), false, 1); Px.write(self, r.get_center() - Vector2(0, 5), "+", k("gold", 2), 2, 1)
			else: draw_rect(r.grow(-1), k("strap", 0)); draw_rect(Rect2(r.get_center() - Vector2(1, 1), Vector2(2, 2)), k("strap", 1))
	if held != null:
		var w := _where(); var fits := p.fits(held, w); var twin: Variant = p.twin(held, hover)
		if twin != null: for c in p.cells_of(twin): draw_rect(Rect2(O + Vector2(c) * C, Vector2.ONE * C).grow(-1), k("gold", 1))
		elif not fits and _from.kind != "shop" and not p.swap_plan(held, w, _from).is_empty():   # they'd trade places: this goes here, and that goes there
			for c in Items.cells(held.id, held.turns): draw_rect(Rect2(O + Vector2(c + w) * C, Vector2.ONE * C).grow(-1), k("teal", 1))
			for s in p.swap_plan(held, w, _from):
				if not s.has("x"): continue
				for c in Items.cells(s.t.id, s.turns): draw_rect(Rect2(O + Vector2(c + Vector2i(s.x, s.y)) * C, Vector2.ONE * C).grow(-1), k("teal", 0))
				draw_texture(Look.icon(s.t.id, 24, s.turns), (O + Vector2(s.x, s.y) * C).round() - Vector2(3, 3), Color(1, 1, 1, .55)); _string(O + (Vector2(p.cells_of(s.t)[0]) + Vector2.ONE * .5) * C, O + (Vector2(Items.cells(s.t.id, s.turns)[0] + Vector2i(s.x, s.y)) + Vector2.ONE * .5) * C)
		else: for c in Items.cells(held.id, held.turns): var q := c + w; if q.x >= 0 and q.y >= 0 and q.x < Pack.W and q.y < Pack.H: draw_rect(Rect2(O + Vector2(q) * C, Vector2.ONE * C).grow(-1), k("teal", 1) if fits else k("bad", 0))
	for t in p.things: for c in p.cells_of(t): draw_rect(Rect2(O + Vector2(c) * C, Vector2.ONE * C).grow(-1), _rare(t.id), false, 1)
	if held == null: for t in p.things: if hover in p.cells_of(t): over = t
	for t in p.things: if not is_same(t, over): _item(t.id, O + Vector2(t.x, t.y) * C, t.turns, t.level)
	if over != null and over.has("x"): _item(over.id, O + Vector2(over.x, over.y) * C + Vector2(sin(_t * 26.), -2. - absf(sin(_t * 13.)) * 2.), over.turns, over.level)   # what you point at can't keep still
	for q in p.threads():
		var best := [INF, Vector2.ZERO, Vector2.ZERO]
		for a in p.cells_of(q[0]): for b in p.cells_of(q[1]): var d := Vector2(a - b).length(); if d < best[0]: best = [d, Vector2(a), Vector2(b)]
		_string(O + (best[1] + Vector2.ONE * .5) * C, O + (best[2] + Vector2.ONE * .5) * C)
	if p.stitches: Hands.line(self, O + Vector2(Pack.W * C / 2., Pack.H * C - 3), "%d stitch%s   {take} on a +" % [p.stitches, "" if p.stitches == 1 else "es"], k("gold", 2), 1, ink)
	# What is set aside, and where to sell
	var by := O.y + Pack.H * C + 17; var aside := p.bench.filter(func(o): return o != null).size(); Px.write(self, Vector2(O.x - 4, by - 8), "Set aside", k("gold", 2), 1, 0, ink); Px.write(self, Vector2(O.x + ROW * SHELF.x - 6, by - 8), "Not worn" if aside == 0 else "%d of %d" % [aside, Pack.BENCH], k("pale", 1), 1, 2, ink)
	for i in Pack.BENCH:
		var r := Rect2(O.x + (i % ROW) * SHELF.x - 4, by + (i / ROW) * SHELF.y, SHELF.x - 2, SHELF.y - 2); _spots["bench%d" % i] = r; Px.panel(self, r, ink, (k("teal", 2) if held != null and (p.bench[i] == null or _bench_swap(i, true)) else k("dark", 2)) if not _in("bench%d" % i) else k("gold", 1))
		if p.bench[i] != null:
			var o: Dictionary = p.bench[i]; var t := Look.icon(o.id, 10); if t.get_height() > t.get_width() * 1.3: t = Look.icon(o.id, 10, 1)   # long things lie down
			var z := minf(1., minf((SHELF.x - 2.) / (t.get_width() - 4.), (SHELF.y - 2.) / (t.get_height() - 4.))); var s := t.get_size() * z; draw_texture_rect(t, Rect2((r.get_center() - s / 2.).round(), s.round()), false); for j in o.level - 1: _star(r.position + Vector2(17 - j * 7, 4), 3.)
			if _in("bench%d" % i): over = o
	var selling: bool = held != null and _from.kind != "shop"; _spots.sell = Rect2(O.x + ROW * SHELF.x - 1, by, 35, SHELF.y * 2. - 2.); Px.panel(self, _spots.sell, k("coral", 1) if selling and _in("sell") else k("coral", 0), k("coral", 1)); Px.write(self, _spots.sell.get_center() - Vector2(0, 2), "+%dG" % Items.worth(held.id, held.level) if selling else "Sell", k("pale", 2), 1, 1)
	# What it adds up to
	var rx := W - 131.; Px.panel(self, Rect2(rx, 40, 124, 106), ink, k("glow2", 0)); Px.write(self, Vector2(rx + 5, 45), "What we know", k("glow2", 1)); var s := p.stats(); var y := 56.; var rows := [["Health", "%d" % roundi(s.hp)]]
	for i in s.swords.size(): rows.append([Items.ALL[s.swords[i].id].name if s.swords[i].id != "" else "Fists", "%d/s" % roundi(s.swords[i].dmg / s.swords[i].time * (1. + s.swords[i].crit)) if i == 0 else "flies %d" % roundi(s.swords[i].dmg * .6)])
	for i in s.shields.size(): rows.append([Items.ALL[s.shields[i].id].name, "%d%%" % roundi(s.shields[i].block * 100) if i == 0 else "1 hit"])
	for t in s.timers: rows.append([Items.ALL[t.id].name, "%d/%.0fs" % [roundi(t.power), t.every]])
	if s.speed != 1.: rows.append(["Running", "%+d%%" % roundi((s.speed - 1.) * 100)])
	rows.append(["Pay", "%dG" % p.income(game.round_number)])
	for r in rows.slice(0, 11): Px.write(self, Vector2(rx + 5, y), str(r[0]).left((115 - Px.wide(r[1])) / 6), k("pale", 1)); Px.write(self, Vector2(rx + 119, y), r[1], k("pale", 2), 1, 2); y += 8.
	Px.panel(self, Rect2(rx, 152, 124, 42), ink, k("dark", 2)); y = 157.
	for q in game.seats.values():
		if Net.voice.speaking(q.uid) or q.uid == Net.uid and Net.voice.live: game.hud.waves(self, Vector2(rx - 1, y - 1), k(Look.seat(q.seat), 2))
		else: draw_rect(Rect2(rx + 5, y, 5, 5), k(Look.seat(q.seat), 1))
		Px.write(self, Vector2(rx + 14, y), str(q.name).left(14), k("pale", 2)); Px.write(self, Vector2(rx + 119, y), "Ready" if q.ready else "...", k("teal", 2) if q.ready else k("pale", 0), 1, 2); y += 9.
	if Net.mode in ["host", "client"] and Net.code != "": _button("copy", Rect2(rx, 200, 124, 9), "Copied" if _pops.has("copy") else "Code:  %s" % Net.code, "teal")
	if game.phase == game.PACK: _button("ready", Rect2(rx + 46, 214, 78, 14), "Not yet" if ready_on else "Go out", "gold" if ready_on else "teal", true, 1 if ready_on else 2); _button("leave", Rect2(rx, 214, 40, 14), "Back", "coral")
	var hers := _quip != "" and _quip_age < 3. + _quip.length() / 34.; var said := Px.fair(_quip if hers else Clues.line(game.round_number), 72); var bw := 0; for l in said: bw = maxi(bw, Px.wide(l))
	Px.panel(self, Rect2(roundf(W / 2.) - bw / 2 - 8, size.y - 14 - said.size() * 8, bw + 16, 7 + said.size() * 8), ink, k("gold", 2)); for i in said.size(): Px.write(self, Vector2(roundf(W / 2.) - bw / 2, size.y - 9 - (said.size() - i) * 8), said[i].left(maxi(0, int(_quip_age * 34.) - (0 if i == 0 else said[0].length()))) if hers else said[i], k("pale", 2))
	if hers: Cut.tag(self, Vector2(roundf(W / 2.) - bw / 2 - 14, size.y - 17 - said.size() * 8), 82, 12, -.03, k("coral", 1), ink, ink, Vector2(2, 2)); Px.write(self, Vector2(roundf(W / 2.) - bw / 2 - 3, size.y - 20 - said.size() * 8), "Mrs. Stamps", k("pale", 2))
	if ready_on and game.phase == game.PACK:
		draw_rect(Rect2(O - Vector2.ONE * 5, Vector2(Pack.W, Pack.H) * C + Vector2.ONE * 10), Color(ink, .6)); var z := 1. + maxf(0., 1. - _stamp * 9.) * 2.5; draw_set_transform(O + Vector2(Pack.W, Pack.H) * C / 2. - Vector2(0, 6), -.16, Vector2.ONE * z); draw_rect(Rect2(-62, -17, 124, 32), k("scarf", 1), false, 4.); Px.write(self, Vector2(0, -8), "Packed", k("scarf", 1), 3, 1); draw_set_transform(Vector2.ZERO)
		Px.write(self, O + Vector2(Pack.W, Pack.H) * C / 2. + Vector2(0, 10), "Waiting for the others", k("pale", 2), 1, 1, ink)
	if held != null: _show_links(held); _item(held.id, _mouse - _grab, held.turns, held.level)
	elif over != null: _show_links(over); _card(over)
	if Hands.pad or _keys: for q in [[ink, 0.], [k("pale", 2), 1.]]: var i: float = q[1]; draw_colored_polygon(PackedVector2Array([_mouse + Vector2(i, i * 2.4), _mouse + Vector2(12 - i * 2.4, 10 - i * .6), _mouse + Vector2(6, 10 - i * .6), _mouse + Vector2(i, 15 - i * 2.4)]), q[0])
	_scraps.draw(self)
## Where the card hides least of what it's about.
func _aside(at: Vector2, s: Vector2) -> Vector2:
	var best := INF; var out := at
	for q in [at, Vector2(_mouse.x - s.x - 10, at.y), Vector2(at.x, _mouse.y - s.y - 8), Vector2(_mouse.x - s.x - 10, _mouse.y - s.y - 8), Vector2(size.x - s.x - 4, 40), Vector2(size.x - s.x - 4, size.y - s.y - 4), Vector2(4, 40)]:
		var c := Vector2(clampf(q.x, 4, size.x - s.x - 4), clampf(q.y, 4, size.y - s.y - 4)).round(); var r := Rect2(c, s); var cost := c.distance_to(at) * .05 + (400. if r.grow(2).has_point(_mouse) else 0.)
		for l in _links: cost += r.intersection(l.r).get_area() / maxf(1., l.r.get_area()) * (30. if l.now else 14.)
		if cost < best - .01: best = cost; out = c
	return out
func _card(o: Dictionary) -> void:
	var lvl: int = o.get("level", 1); var lines := PackedStringArray(); for l in Items.describe(o.id, lvl): lines.append_array(Px.fold(l, 30))
	var now := _links.filter(func(l): return l.now).map(func(l): return Items.ALL[l.t.id].name); var could := _links.filter(func(l): return not l.now).size(); var more := []
	if not now.is_empty(): more.append(["With %s" % ", ".join(now), k("gold", 2)])
	if could: more.append(["%d more here if they touched" % could, k("glow2", 1)])
	var tail := []; for q in more: for l in Px.fold(q[0], 30): tail.append([l, q[1]])
	var lore := Px.fold(Items.lore(o.id), 30) if Items.lore(o.id) != "" else PackedStringArray()
	var s := Vector2(196, 27 + (lines.size() + tail.size() + lore.size()) * 8 + (5 if lore.size() else 0)); var at := (_mouse + Vector2(10, 6)).round(); if at.x + s.x > size.x - 4: at.x = _mouse.x - s.x - 8
	at = Vector2(clampf(at.x, 4, size.x - s.x - 4), clampf(at.y, 4, size.y - s.y - 4)).round(); at = _aside(at, s); Px.panel(self, Rect2(at, s), Look.ink(), _rare(o.id)); Px.write(self, at + Vector2(6, 6), Items.ALL[o.id].name, k("pale", 2)); for i in lvl - 1: _star(at + Vector2(s.x - 8 - i * 9, 8), 4.)
	Px.write(self, at + Vector2(6, 14), "%s %s" % [Items.RARITY[Items.ALL[o.id].rare], Items.ALL[o.id].tags[0]], _rare(o.id)); for i in lines.size(): Px.write(self, at + Vector2(6, 25 + i * 8), lines[i], k("pale", 1))
	for i in tail.size(): Px.write(self, at + Vector2(6, 25 + (lines.size() + i) * 8), tail[i][0], tail[i][1])
	if lore.size(): var y := at.y + s.y - 3 - lore.size() * 8; draw_rect(Rect2(at.x + 6, y - 3, 24, 1), k("dark", 2)); for i in lore.size(): Px.lean(self, Vector2(at.x + 6, y + i * 8), lore[i], k("pale", 0).lerp(k("pale", 1), .35))
