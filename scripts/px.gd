class_name Px
## Writing on the small picture: capitals five high, with a line round them if wanted.

static var _tex: Texture2D
static var _fat: Texture2D
static var _at := {}
static var _font: FontFile
static func _make() -> void:
	var f: Dictionary = Look.data.font; f["♭"] = ["10000", "10000", "11100", "10010", "11100"]; f["°"] = ["01100", "10010", "01100", "00000", "00000"]; var keys := f.keys(); var a := Image.create(keys.size() * 9, 9, false, Image.FORMAT_RGBA8); var b := a.duplicate()
	for i in keys.size():
		_at[keys[i]] = i
		for y in 5: for x in 5: if f[keys[i]][y][x] == "1":
			a.set_pixel(i * 9 + 2 + x, 2 + y, Color.WHITE)
			for dy in range(-1, 2): for dx in range(-1, 2): b.set_pixel(i * 9 + 2 + x + dx, 2 + y + dy, Color.WHITE)
	_tex = ImageTexture.create_from_image(a); _fat = ImageTexture.create_from_image(b)
	_font = FontFile.new(); _font.fixed_size = 5; _font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_INTEGER_ONLY; _font.antialiasing = TextServer.FONT_ANTIALIASING_NONE; _font.allow_system_fallback = true
	var s := Vector2i(5, 0); _font.set_texture_image(0, s, 0, a); _font.set_cache_ascent(0, 5, 6); _font.set_cache_descent(0, 5, 2)
	for k in keys:
		for c in ([k, k.to_lower()] if k.to_lower() != k else [k]): var u: int = c.unicode_at(0); _font.set_glyph_advance(0, 5, u, Vector2(6, 0)); _font.set_glyph_offset(0, s, u, Vector2(0, -5)); _font.set_glyph_size(0, s, u, Vector2(5, 5)); _font.set_glyph_uv_rect(0, s, u, Rect2(_at[k] * 9 + 2, 2, 5, 5)); _font.set_glyph_texture_idx(0, s, u, 0)
static func font() -> FontFile:
	if _font == null: _make()
	return _font
static func wide(s: String, k := 1) -> int: return (s.length() * 6 - 1) * k
static func glyph(on: CanvasItem, ch: String, at: Vector2, k: int, col: Color) -> void:
	if _tex == null: _make()
	on.draw_texture_rect_region(_tex, Rect2(at - Vector2(2, 2) * k, Vector2(9, 9) * k), Rect2(_at.get(ch, _at["?"]) * 9, 0, 9, 9), col)
## align: 0 from the left, 1 round the middle, 2 to the right of a point.
static func write(on: CanvasItem, at: Vector2, s: String, c: Color, k := 1, align := 0, line: Variant = null) -> void:
	if _tex == null: _make()
	s = s.to_upper(); at = (at - Vector2(wide(s, k) * align / 2., 0)).round()
	for fat in ([true, false] if line != null else [false]):
		for i in s.length():
			if s[i] == " ": continue
			var g: int = _at.get(s[i], _at["?"]); on.draw_texture_rect_region(_fat if fat else _tex, Rect2(at + Vector2((i * 6 - 2) * k, -2 * k), Vector2(9, 9) * k), Rect2(g * 9, 0, 9, 9), Color(line, c.a) if fat else c)
## The same letters leaning over, for what is said in passing: the upper rows of each stand a little to the right.
static func lean(on: CanvasItem, at: Vector2, s: String, c: Color) -> void:
	if _tex == null: _make()
	s = s.to_upper(); at = at.round()
	for i in s.length():
		if s[i] == " ": continue
		var g: int = _at.get(s[i], _at["?"]); for q in [[2, 2, 1.], [4, 3, 0.]]: on.draw_texture_rect_region(_tex, Rect2(at + Vector2(i * 6 - 2 + q[2], q[0] - 2), Vector2(9, q[1])), Rect2(g * 9, q[0], 9, q[1]), c)
static func fold(s: String, most: int) -> PackedStringArray:
	var out := PackedStringArray(); var row := ""
	for w in s.split(" "):
		if row != "" and row.length() + w.length() + 1 > most: out.append(row); row = w
		else: row += ("" if row == "" else " ") + w
	out.append(row); return out
## The same, but with lines of about the same length.
static func fair(s: String, most: int) -> PackedStringArray:
	var n := fold(s, most).size(); while most > 12 and fold(s, most - 1).size() == n: most -= 1
	return fold(s, most)
static func panel(on: CanvasItem, r: Rect2, fill: Color, edge: Color) -> void: on.draw_rect(r.grow(2), Look.ink()); on.draw_rect(r.grow(1), edge); on.draw_rect(r, fill)
## Lets go of everything, as the game shuts down.
static func tidy() -> void: _tex = null; _fat = null; _font = null
