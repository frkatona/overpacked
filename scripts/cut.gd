class_name Cut
## Things cut out of paper: letters from different labels, luggage tags, scraps that fly.

const PAIRS := [["ink", "pale"], ["pale", "ink"], ["gold", "ink"], ["scarf", "pale"], ["teal", "ink"], ["pale", "scarf"], ["ink", "gold"]]
static func c(k: String) -> Color: return Look.ink() if k == "ink" else Look.steady(k, 2 if k in ["pale", "gold"] else 1)
static func h(n: float) -> float: return absf(fmod(sin(n * 127.1 + 11.7) * 43758.547, 1.))
## A word, every letter off another label. land goes from 0 to 1 as they slam down one after another; boil shakes them.
static func word(on: CanvasItem, at: Vector2, s: String, k: int, seed_ := 1., land := 1., boil := 0., tilt := 0.) -> float:
	s = s.to_upper(); var x := 0.; var n := s.length()
	for i in n:
		var ch := s[i]; var a := h(seed_ + i * 3.7); var b := h(seed_ * 2. + i * 5.3); var w := 5. * k + 3.
		if ch == " ": x += 3. * k; continue
		var f := clampf(land * (n + 3) - i, 0., 1.); if f <= 0.: x += w + 1.; continue
		var big := 1. + (1. - f) * 1.6; var turn := (a - .5) * .3 + tilt + (h(seed_ + i + floorf(boil * 11.)) - .5) * .16 * float(boil > 0.); var p := at + Vector2(x + w / 2., (b - .5) * 2.4 * k + x * sin(tilt)); var pair: Array = PAIRS[int(b * 97. + i) % PAIRS.size()]; var u := w / 2. + a * 1.5; var v := 2.5 * k + 2. + b * 2.
		on.draw_set_transform(p.round(), turn, Vector2.ONE * big); var q := PackedVector2Array([Vector2(-u, -v + a * 2.), Vector2(u - b, -v), Vector2(u, v - a), Vector2(-u + b * 2., v)])
		var o := PackedVector2Array(); for e in q: o.append(e + Vector2(2, 2))
		on.draw_colored_polygon(o, Look.ink()); on.draw_colored_polygon(q, c(pair[0])); Px.glyph(on, ch, Vector2(-2.5 * k, -2.5 * k), k, c(pair[1])); x += w + 1.
	on.draw_set_transform(Vector2.ZERO); return x
## A luggage tag lying along a slope: pointed where the string goes through, cut off slantwise at the other end.
static func tag(on: CanvasItem, at: Vector2, w: float, high: float, turn: float, fill: Color, edge: Color, drop: Color, away := Vector2(3, 3)) -> void:
	var q := PackedVector2Array([Vector2(0, 0), Vector2(high * .5, -high * .5), Vector2(w + 5, -high * .5), Vector2(w - 5, high * .5), Vector2(high * .5, high * .5)])
	on.draw_set_transform(at.round(), turn); var o := PackedVector2Array(); for e in q: o.append(e + away)
	on.draw_colored_polygon(o, drop); on.draw_colored_polygon(q, fill); q.append(q[0]); on.draw_polyline(q, edge, 1.); on.draw_circle(Vector2(high * .42, 0), 2.6, edge); on.draw_circle(Vector2(high * .42, 0), 1.4, drop); on.draw_set_transform(Vector2.ZERO)
## Scraps, splashes and stars that fly about on top of the menus.
class Scraps:
	var all := []
	func burst(at: Vector2, n: int, speed: float, kinds: Array, shape := -1) -> void:
		for i in n: var a := randf() * TAU; all.append({p = at, v = Vector2.from_angle(a) * speed * randf_range(.3, 1.) + Vector2.UP * speed * .3, r = randf() * TAU, w = randf_range(-9, 9), s = randf_range(2., 6.), k = kinds.pick_random(), f = shape if shape >= 0 else randi() % 4, a = 0., l = randf_range(.35, .75)})
		while all.size() > 220: all.pop_front()
	func step(dt: float) -> void:
		for b in all: b.a += dt; b.v = b.v * exp(-dt * 2.2) + Vector2.DOWN * 260. * dt; b.p += b.v * dt; b.r += b.w * dt
		all = all.filter(func(b): return b.a < b.l)
	func draw(on: CanvasItem) -> void:
		for b in all:
			var s: float = b.s * minf(1., (1. - b.a / b.l) * 2.); on.draw_set_transform(b.p.round(), b.r); var col := Cut.c(b.k)
			match b.f:
				0: on.draw_rect(Rect2(-s - 1, -s * .6 - 1, s * 2 + 2, s * 1.2 + 2), Look.ink()); on.draw_rect(Rect2(-s, -s * .6, s * 2, s * 1.2), col)
				1: on.draw_circle(Vector2.ZERO, s * .8 + 1, Look.ink()); on.draw_circle(Vector2.ZERO, s * .8, col)
				2: on.draw_colored_polygon(PackedVector2Array([Vector2(-s * 1.8, 0), Vector2(0, -s * .45), Vector2(s * 1.8, 0), Vector2(0, s * .45)]), col)
				_: for i in 4: on.draw_colored_polygon(PackedVector2Array([Vector2.from_angle(i * PI / 2.) * s * 1.7, Vector2.from_angle(i * PI / 2. + .8) * s * .5, Vector2.ZERO, Vector2.from_angle(i * PI / 2. - .8) * s * .5]), col)
		on.draw_set_transform(Vector2.ZERO)
## A zipper that runs across the screen and opens it. go from 0, shut, to 1.
static func zip(on: CanvasItem, S: Vector2, go: float) -> void:
	if go >= 1.: return
	var f := go * go * (3. - 2. * go); var x := lerpf(-30., S.x + 90., f); var ink := Look.ink(); var mid := func(u: float) -> float: return S.y * (.72 - .44 * u / S.x)
	for side in [-1., 1.]:
		var edge := PackedVector2Array(); for i in 25: var u := i * S.x / 24.; var gap := pow(maxf(0., x - u) / S.x, 1.25) * S.y * 1.5; edge.append(Vector2(u, mid.call(u) + side * gap))
		var q := edge.duplicate(); q.append(Vector2(S.x + 4, S.y * .5 + side * S.y * 3.)); q.append(Vector2(-4, S.y * .5 + side * S.y * 3.)); if absf(edge[0].y - S.y * .5) < S.y * 2.9: on.draw_colored_polygon(q, ink if side < 0. else c("plum").darkened(.55))
		on.draw_polyline(edge, c("scarf"), 5.); for i in 48: var u := i * S.x / 47. + (0. if side < 0. else S.x / 94.); var gap := pow(maxf(0., x - u) / S.x, 1.25) * S.y * 1.5; on.draw_rect(Rect2(Vector2(u - 2, mid.call(u) + side * gap - (0. if side < 0. else 5.)), Vector2(4, 5)), c("gold"))
	var p := Vector2(x, mid.call(x)); on.draw_set_transform(p, -.25); on.draw_rect(Rect2(-11, -9, 22, 18), ink); on.draw_rect(Rect2(-9, -7, 18, 14), c("gold")); on.draw_rect(Rect2(-32, -4, 25, 8), ink); on.draw_rect(Rect2(-30, -2, 22, 4), c("pale")); on.draw_set_transform(Vector2.ZERO)
