class_name Signs
extends Node
## Reading: beside anything with writing on it, E shows the words large and plain. What is written where is in signs.json (tools/make_signs.py).

static var ALL: Array = JSON.parse_string(FileAccess.get_file_as_string("res://signs.json"))
var game: Node
var open := -1
var _t := 0.

func setup(g: Node) -> void: game = g; for q in ALL: q.p = Vector3(q.at[0], q.at[1], q.at[2]); q.n = Vector3(q.front[0], 0, q.front[1]).normalized()
## The one I'm nearest to, for how near it can be read from, of those I'm more or less turned to. Not while there's luggage about: E is for the shield then.
func at(h: Hero) -> int:
	if h == null or h.down or h.playing >= 0 or h.driving() or game.wood or game.sparring() and h.position.distance_to(game.arena.evening.dummy.position) < 4.8 or not game.phase in [game.PACK, game.FIGHT, game.PAY] or game.fighting() and h.near(9.) != null: return -1
	var best := -1; var far := 99.; var ahead := Vector3(-sin(game.yaw), 0, -cos(game.yaw))
	for i in ALL.size():
		var q: Dictionary = ALL[i]; var d: Vector3 = q.p - h.position; if absf(d.y) > 9. or q.n.dot(d) > .3: continue   # from in front, not through the wall it hangs on
		var flat := Vector3(d.x, 0, d.z); var f := d.length(); if f < far and flat.length() < float(q.near) and (flat.length() < 1.2 or ahead.dot(flat.normalized()) > .35): far = f; best = i
	return best
func use(h: Hero) -> bool:
	if open >= 0: open = -1; Sfx.play("turn", null, .5, .9); return true
	open = at(h); _t = 0.; if open >= 0: Sfx.play("turn", null, .6)
	return open >= 0
## What it says. The Roll says how one has done.
func says(i: int) -> PackedStringArray:
	var s: String = ALL[i].text
	if s == "THE ROLL":
		var u: Upper = game.arena.deacon.upper; s += "|Called, chosen, kept|"; for k in 5: s += "|%s:  %s%s" % [Upper.TITLES[k], ["not yet", "called", "chosen", "kept"][clampi(u.lamp(k) + 1, 0, 3)], "  (%d)" % u.best[Upper.ROWS[k]] if u.best.has(Upper.ROWS[k]) else ""]
	return s.split("|")
func paint(on: CanvasItem, hud: Hud, h: Hero) -> void:
	_t += on.get_process_delta_time(); var S: Vector2 = hud.view.size; var ink := Look.ink(); if open >= 0 and at(h) != open and (h == null or h.position.distance_to(ALL[open].p) > float(ALL[open].near) + 1.5): open = -1
	if open < 0:
		if at(h) < 0: return
		var words := "{read} Read"; var w := Hands.long(words); var q := Vector2(S.x / 2., S.y - 82).round(); Px.panel(on, Rect2((q - Vector2(w / 2. + 6, 5)).round(), Vector2(w + 12, 16)), ink, hud.c("teal", 2)); Hands.line(on, q, words, hud.c("pale", 2), 1); return
	hud.quiet = true; var lines := says(open); var big := 3 if Px.wide(lines[0], 3) < S.x - 60. else 2; var w := float(Px.wide(lines[0], big)); var tall := 6. * big + 8.; var small := range(1, lines.size()).all(func(i): return Px.wide(lines[i], 2) < S.x - 60.); var k := 2 if small else 1; var step := 15. if small else 12.; var list := range(1, lines.size()).any(func(i): return lines[i].left(1).is_valid_int()); var most := 0.
	for i in range(1, lines.size()): most = maxf(most, Px.wide(lines[i], k)); tall += step if lines[i] != "" else 7.
	w = maxf(w, most)
	var up := 1. - pow(1. - clampf(_t * 6., 0., 1.), 3.); var r := Rect2(roundf((S.x - w) / 2.) - 14., roundf(S.y * .42 - tall / 2.), w + 28., tall + 26.); r = Rect2(r.position + Vector2(0, r.size.y * (1. - up) / 2.), Vector2(r.size.x, r.size.y * up)); Px.panel(on, r, ink, hud.c("gold", 2)); on.draw_rect(r.grow(-3.), hud.c("gold", 1), false, 1.); if up < .98: return
	var y := r.position.y + 11.; Px.write(on, Vector2(S.x / 2., y), lines[0], hud.c("gold", 2), big, 1); y += 6. * big + 8.
	for i in range(1, lines.size()):
		if lines[i] != "": Px.write(on, Vector2(roundf((S.x - most) / 2.) if list else S.x / 2., y), lines[i], hud.c("pale", 2), k, 0 if list else 1)
		y += step if lines[i] != "" else 7.
	Hands.line(on, Vector2(S.x / 2., r.end.y + 6.), "{read} Close", hud.c("pale", 2), 1, ink)
