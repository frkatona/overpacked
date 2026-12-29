class_name Tube
extends Control
## What THE UNPOUCHABLES looks like: 320 by 200, drawn from what roo.gd says there is to see. It hangs on the machine at Deacon Possum's, and fills the screen of whoever plays.

const SHEETS := [["roos", 80, 72, 36, 64], ["foes", 80, 72, 36, 64], ["bosses", 128, 112, 58, 104]]
const HUES := [Color("26b4b0"), Color("f4f0ff"), Color("ffcc2c"), Color("b8c8e0"), Color("c04c9c"), Color("ff5cb0")]
const INK := Color("0c0620")
const HOT := Color("ffe03c")
const LOUD := ["BOFF!", "THUD!", "BOING!", "POUCH!"]
static var _tex := {}
var view := {}
var names := {}            # peer -> what they're called
var mine := 0
var free := true           # nobody plays: it shows itself off
var _at := {}              # id -> where a figure was drawn last, since news of it comes only now and then
var _t := 0.
var _shook := 0.

static func tex(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load("res://models/roo/%s.png" % n)
	return _tex[n]
static func tidy() -> void: _tex.clear()
func _ready() -> void: custom_minimum_size = Vector2(320, 200); size = Vector2(320, 200); texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; clip_contents = true
func _process(dt: float) -> void: _t += dt; _shook = maxf(0., _shook - dt * 6.); queue_redraw()
func show_(v: Dictionary, smooth: bool) -> void:
	view = v; var seen := {}
	for q in v.all: var to := Vector3(q.x, q.y, q.z); var was: Vector3 = _at.get(q.id, to); seen[q.id] = to if not smooth or was.distance_to(to) > 40. else was.lerp(to, .45); q.at = seen[q.id]
	for f in v.fx: if f.k in [1, 5] and f.a & 7 == 0: _shook = 1.
	_at = seen
func say(at: Vector2, s: String, c := Color.WHITE, k := 1, align := 0) -> void: Px.write(self, at, s, c, k, align, INK)
func _draw() -> void:
	if view.is_empty() or view.mode == Roo.TITLE: _title(); return
	match int(view.mode):
		Roo.PICK: _pick()
		Roo.END: _end()
		_: _street()
	# lines, as such a screen has them
	for y in range(0, 200, 2): draw_rect(Rect2(0, y, 320, 1), Color(0, 0, 0, .13))
func _title() -> void:
	draw_texture(tex("title"), Vector2.ZERO)
	if fmod(_t, 1.) < .62: say(Vector2(160, 166), "FREE PLAY" if free else "PRESS HIT", HOT, 1, 1)
	if view.has("best") and view.best: say(Vector2(160, 6), "BEST %d" % view.best, Color.WHITE, 1, 1)
func _pick() -> void:
	draw_rect(Rect2(0, 0, 320, 200), Color("14083c")); for i in 12: draw_rect(Rect2(0, i * 18 + fmod(_t * 12., 18.) - 18., 320, 8), Color("1c0c4c"))
	say(Vector2(160, 8), "WHO WILL YOU BE?", HOT, 2, 1); say(Vector2(308, 12), "%d" % maxi(0, ceili(14. - view.clock)), Color.WHITE, 1, 2)
	for i in 6:
		var c := Vector2(14 + (i % 3) * 100, 30 + (i / 3) * 76); var by: Array = view.pals.filter(func(a): return a.who == i); var on := not by.is_empty(); draw_rect(Rect2(c, Vector2(92, 72)), INK); draw_rect(Rect2(c + Vector2(1, 1), Vector2(90, 70)), HUES[i].darkened(.55 if on else .8)); if on: draw_rect(Rect2(c, Vector2(92, 72)), HOT if fmod(_t, .3) < .15 or by[0].set else Color.WHITE, false, 2.)
		var n: int = (19 if by[0].set and fmod(_t, .6) < .4 else [2, 3, 4, 5][int(_t * 8.) % 4]) if on else int(_t * 2. + i) % 2; draw_texture_rect_region(tex("roos"), Rect2(c + Vector2(6, -3), Vector2(80, 72)), Rect2(n * 80, i * 72, 80, 72), Color.WHITE if on else Color(.55, .5, .7))
		say(c + Vector2(46, 58), Roo.NAMES[i], Color.WHITE if on else Color("8c7cb4"), 1, 1); if on: say(c + Vector2(3, 3), "P%d" % (by[0].seat + 1), HOT)
	var me: Array = view.pals.filter(func(a): return a.peer == mine); if not me.is_empty(): draw_rect(Rect2(20, 185, 280, 11), INK); say(Vector2(160, 187), Roo.WHAT[me[0].who], Color.WHITE, 1, 1)
func _figure(sheet: int, row: int, f: int, at: Vector2, back: bool, tint := Color.WHITE) -> void:
	var s: Array = SHEETS[sheet]; draw_set_transform(at.round(), 0., Vector2(-1. if back else 1., 1.)); draw_texture_rect_region(tex(s[0]), Rect2(-s[3], -s[4], s[1], s[2]), Rect2(f * s[1], row * s[2], s[1], s[2]), tint); draw_set_transform(Vector2.ZERO)
func _oval(at: Vector2, a: float, b: float, c: Color) -> void:
	if a < .6 or b < .6: return
	var p := PackedVector2Array(); for i in 14: p.append((at + Vector2(cos(i * TAU / 14.) * a, sin(i * TAU / 14.) * b)).round())
	draw_colored_polygon(p, c)
func _street() -> void:
	var n := int(view.stage) + 1; var j := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 2. * _shook; var cam: float = roundf(view.cam - j.x); var far := tex("far%d" % n); var o := fmod(cam * .4, 640.); draw_texture(far, Vector2(-o, j.y).round()); draw_texture(far, Vector2(640. - o, j.y).round()); draw_texture(tex("stage%d" % n), Vector2(-cam, j.y).round())
	var all_: Array = view.all.duplicate(); for f in view.fx: all_.append(f)
	for q in view.all:
		var p: Vector3 = q.at; var big: float = 22. if q.sheet == 2 else 13.; if q.above: big = 14. + 12. * absf(sin(_t * 8.))
		_oval(Vector2(p.x - cam, p.y + 1.), big, big * .28, Color(0, 0, 0, .42))
	all_.sort_custom(func(a, b): return a.y + (.5 if a.has("k") else 0.) < b.y + (.5 if b.has("k") else 0.))
	for q in all_:
		if q.has("k"): _bit(q, cam)
		elif not q.above: _figure(q.sheet, q.row, q.f, Vector2(q.at.x - cam, q.at.y - q.at.z), q.back, Color(3, 3, 3) if q.flash and q.sheet else Color(1, 1, 1, .45) if q.flash else Color.WHITE)
	_panels()
	if view.boss: var w := 200.; say(Vector2(160, 178), Roo.FOES[view.boss].name, Color("ff8c4c"), 1, 1); draw_rect(Rect2(59, 187, w + 2, 6), INK); draw_rect(Rect2(60, 188, w, 4), Color("5c1430")); draw_rect(Rect2(60, 188, w * view.boss_hp, 4), Color("ff3c4c"))
	if view.words: _words(Roo.SAYS[view.words])
	if view.mode == Roo.PLAY:
		if view.clock < 2.6: say(Vector2(160, 56), "STAGE %d" % n, HOT, 2, 1); say(Vector2(160, 76), Roo.TITLES[n - 1], Color.WHITE, 1, 1)
		elif not view.locked and view.wave < 4 and fmod(_t, .5) < .3: say(Vector2(270, 60), "GO", HOT, 2, 1); draw_colored_polygon(PackedVector2Array([Vector2(288, 58), Vector2(302, 67), Vector2(288, 76)]), INK); draw_colored_polygon(PackedVector2Array([Vector2(290, 61), Vector2(299, 67), Vector2(290, 73)]), HOT)
	elif view.mode == Roo.CLEAR: say(Vector2(160, 60), "STAGE CLEAR" if n < 3 else "THE DOOR IS SHUT", HOT, 2, 1)
	elif view.mode == Roo.OVER: draw_rect(Rect2(0, 0, 320, 200), Color(0, 0, 0, .55)); say(Vector2(160, 62), "HOP ON?", HOT, 3, 1); say(Vector2(160, 96), "%d" % maxi(0, ceili(10. - view.clock)), Color("ff5c4c"), 4, 1); say(Vector2(160, 138), "PRESS HIT TO GO ON", Color.WHITE, 1, 1)
func _panels() -> void:
	for a in view.pals:
		var x: float = 4. + a.seat * 79.; draw_rect(Rect2(x, 3, 75, 25), Color(0, 0, 0, .62)); draw_rect(Rect2(x, 3, 75, 1), HUES[a.who]); say(Vector2(x + 3, 6), Roo.NAMES[a.who], HUES[a.who]); draw_rect(Rect2(x + 3, 15, 69, 4), Color("5c1430")); draw_rect(Rect2(x + 3, 15, 69. * a.hp, 4), Color("ffd43c") if a.hp > .3 else Color("ff3c2c"))
		for i in int(a.lives): draw_rect(Rect2(x + 3 + i * 5, 22, 3, 4), Color("ff5c8c"))
		for i in int(a.gifts): draw_circle(Vector2(x + 24 + i * 5, 24), 1.8, Color("3cf0e0"))
		say(Vector2(x + 72, 21), str(a.score), Color.WHITE, 1, 2)
func _words(s: String) -> void:
	var rows := Px.fair(s, 38); var h := rows.size() * 10 + 7; draw_rect(Rect2(38, 38, 244, h), INK); draw_rect(Rect2(39, 39, 242, h - 2), Color("fff4d0")); draw_rect(Rect2(41, 41, 238, h - 6), Color("d8342c"), false, 1.)
	for i in rows.size(): Px.write(self, Vector2(160, 43 + i * 10), rows[i], Color("2a1030"), 1, 1)
## Whatever isn't somebody.
func _bit(q: Dictionary, cam: float) -> void:
	var p := Vector2(q.x - cam, q.y - q.z).round(); var f: float = (q.a & 7) / 7.; var w: int = q.a >> 3
	match int(q.k):
		0: for i in 5: var d := Vector2.from_angle(i * TAU / 5. + w) * (4. + f * 9.); draw_line(p + d * .4, p + d, HOT if i % 2 else Color.WHITE, 2.)
		1:
			var star := PackedVector2Array(); for i in 14: star.append(p + Vector2.from_angle(i * TAU / 14. + w) * (17. if i % 2 else 8.) * (.7 + f * .6))
			draw_colored_polygon(star, Color("ff5c2c")); var in_ := PackedVector2Array(); for v in star: in_.append(p + (v - p) * .62)
			draw_colored_polygon(in_, HOT); say(p + Vector2(0, -16 - f * 6.), LOUD[w % 4], Color.WHITE, 1, 1)
		2: var to := -10. if w else 330.; for k in [[9., "ff2c1c"], [5., "ffa03c"], [2., "fffbe0"]]: var h: float = k[0] * (1. - f * .5); draw_rect(Rect2(minf(p.x, to), p.y - h / 2., absf(to - p.x), h), Color(k[1]))
		3: for i in 3: draw_arc(p, 20. + i * 6. - f * 4., _t * 18. + i * 2., _t * 18. + i * 2. + 2.6, 10, [Color("dfe8f8"), Color("ffffff"), Color("a8b8d8")][i], 2.)
		4:
			_oval(p + Vector2(0, -108), 18., 7., Color("6c7ca8")); _oval(p + Vector2(-8, -112), 10., 7., Color("8c9cc8")); var a := p + Vector2(0, -102); for i in 6: var b := p + Vector2(((i * 7 + w * 5) % 17) - 8, -102 + (i + 1) * 17); draw_line(a, b, Color("3cc8f0"), 4.); draw_line(a, b, Color.WHITE, 2.); a = b
		5: for k in 2: var r := 14. + f * 66. - k * 9.; _hoop(p, r, [HOT, Color("ff7c3c")][k])
		6: for i in 5: _oval(p + Vector2.from_angle(i * 1.3) * (4. + f * 12.), 5. - f * 4., 5. - f * 4., Color("f4f0ff") if i % 2 else Color("a894d0"))
		7: for i in 3: draw_arc(p, 8. + f * 40. + i * 7., -.9 if w == 0 else PI - .9, .9 if w == 0 else PI + .9, 10, Color("ff3c5c") if i % 2 else Color("e8eefc"), 2.); draw_arc(p, 8. + f * 40. + i * 7., PI - .9, PI + .9, 10, Color("ff3c5c") if i % 2 else Color("e8eefc"), 2.)
		8: for i in 9: var d := Vector2.from_angle(i * TAU / 9. + w * .4) * (3. + f * 20.); draw_rect(Rect2((p + d).round() - Vector2(1, 1), Vector2(3, 3)), [Color("ff5cb0"), HOT, Color("3cf0e0"), Color.WHITE][(i + w) % 4])
		9: for i in 6: _oval(p + Vector2.from_angle(i * 1.1 + w) * (3. + f * 12.) + Vector2(0, f * f * 9.), 3., 2.4, Color.WHITE)
		20: draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), HOT); for i in 3: draw_rect(Rect2(p - Vector2(5 + i * 4, randi() % 5 - 2), Vector2(2, 2)), Color("ff5cb0"))
		21: draw_set_transform(p, q.a * 1.1); draw_line(Vector2(-6, -4), Vector2(1, 0), INK, 5.); draw_line(Vector2(1, 0), Vector2(-6, 5), INK, 5.); draw_line(Vector2(-6, -4), Vector2(1, 0), Color("e09c4c"), 3.); draw_line(Vector2(1, 0), Vector2(-6, 5), Color("c8783c"), 3.); draw_set_transform(Vector2.ZERO)
		22: draw_set_transform(p, q.a * .8); draw_rect(Rect2(-4, -5, 8, 12), INK); draw_rect(Rect2(-3, -4, 6, 10), Color.WHITE); draw_rect(Rect2(-2, -8, 4, 4), INK); draw_rect(Rect2(-1, -7, 2, 3), Color("d8342c")); draw_rect(Rect2(-3, 0, 6, 3), Color("4c8cd8")); draw_set_transform(Vector2.ZERO)
		30: _oval(p + Vector2(0, -3), 9., 4., INK); _oval(p + Vector2(0, -4), 8., 3., Color("e0a04c")); _oval(p + Vector2(0, -6), 6., 2.4, Color("ffcf7c")); draw_line(p + Vector2(-1, -10 - sin(_t * 6.)), p + Vector2(1, -13), Color(1, 1, 1, .7), 1.)
		31: _oval(p + Vector2(0, -6), 5.5, 5.5, INK); _oval(p + Vector2(0, -6), 4.5, 4.5, Color("3cf0e0")); _oval(p + Vector2(-1, -8), 1.6, 1.6, Color.WHITE)
func _hoop(p: Vector2, r: float, c: Color) -> void:
	var pts := PackedVector2Array(); for i in 27: pts.append(p + Vector2(cos(i * TAU / 26.) * r, sin(i * TAU / 26.) * r * .32))
	draw_polyline(pts, c, 3.)
func _end() -> void:
	draw_texture(tex("far1"), Vector2(-160, 0)); draw_rect(Rect2(0, 118, 320, 82), Color("a45038")); var c: float = view.clock
	for i in view.pals.size(): var a: Dictionary = view.pals[i]; _figure(0, a.who, 19 if fmod(_t + i * .2, .8) < .5 else 0, Vector2(160 + (i - (view.pals.size() - 1) / 2.) * 60., 168), i % 2 == 1)
	var says := ["THE MAGNATE IS SHUT IN HIS OWN REFRIGERATOR.", "THE EMUS HAVE GONE HOME TO THINK ABOUT IT.", "AND THE KANGAROOS?  THEY HAD LEFT THEIR KEYS IN THE FRIDGE."]
	for i in 3: if c > .6 + i * 1.6: for k in Px.fair(says[i], 46).size(): say(Vector2(160, 20 + i * 22 + k * 10), Px.fair(says[i], 46)[k], Color.WHITE, 1, 1)
	if c > 5.4: say(Vector2(160, 92), "THE END", HOT, 3, 1)
	say(Vector2(160, 186), "%d POINTS" % view.pals.reduce(func(n, a): return n + a.score, 0), Color("ffe88c"), 1, 1)
