class_name Score
extends Control
## The screens behind the dummy: for everybody in the game what their last blow was worth, and how much a second they've been doing. The second is measured over the two seconds up to the last blow, and stays when one stops.

const INK := Color("0c0620")
const HOT := Color("ffe03c")
const WINDOW := 2.
var game: Node
var all_ := {}          # peer -> {last, at, hits: [[when, how much]], pop, best}
var _t := 0.

func _ready() -> void: size = Vector2(260, 104); texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; clip_contents = true
func add(p: int, dmg: float, slow: bool) -> void:
	var q: Dictionary = all_.get_or_add(p, {last = 0., at = -99., hits = [], pop = 0., best = 0.}); q.at = Net.real(); q.hits.append([q.at, dmg]); q.hits = q.hits.filter(func(h): return h[0] > q.at - WINDOW)
	if not slow: q.last = dmg; q.pop = 1.; q.best = maxf(q.best, dmg)   # what burns on counts by the second, and isn't a blow
func rate(p: int) -> float: return all_[p].hits.reduce(func(a, h): return a + h[1], 0.) / WINDOW if all_.has(p) else 0.
func last(p: int) -> float: return all_[p].last if all_.has(p) else 0.
func _process(dt: float) -> void: _t += dt; for q in all_.values(): q.pop = maxf(0., q.pop - dt * 5.)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), INK); var ids: Array = game.seats.keys(); ids.sort(); var n := maxi(1, ids.size()); var w := size.x / n
	for i in ids.size():
		var p: int = ids[i]; var x := i * w; var m := x + w / 2.; var c := Look.steady(Look.seat(game.seats[p].seat), 1); var q: Dictionary = all_.get(p, {}); var fresh: bool = not q.is_empty() and Net.real() - q.at < 6.; var big := 4 if n == 1 else 3 if n == 2 else 2
		draw_rect(Rect2(x + 1, 1, w - 2, size.y - 2), c.darkened(.78)); draw_rect(Rect2(x + 1, 1, w - 2, 13), c); Px.write(self, Vector2(m, 5), str(game.seats[p].name).left(int((w - 8) / 6.)), INK, 1, 1)
		if n == 1: Px.write(self, Vector2(x + 8, 20), "Last", c.lightened(.5), 3); Px.write(self, Vector2(x + 8, 38), "hit", c.lightened(.5), 3); Px.write(self, Vector2(x + 8, 73), "DPS", c.lightened(.5), 3)
		else: Px.write(self, Vector2(m, 19), "Last hit", c.lightened(.5), 1, 1); Px.write(self, Vector2(m, 62), "DPS", c.lightened(.5), 1, 1)
		var a := "%d" % roundi(q.last) if not q.is_empty() else "-"; var b := "%d" % roundi(rate(p)) if not q.is_empty() else "-"; var pop: int = int(ceil(float(q.get("pop", 0.)) * 1.4)); var ink := HOT if fresh else Color("c8b878")
		if n == 1: var z := 8 + pop; Px.write(self, Vector2(x + w - 10, 18), a, ink, z if Px.wide(a, z) < 160 else 6, 2); Px.write(self, Vector2(x + w - 10, 66), b, Color("7cf0e0") if fresh else Color("5a9a94"), 6, 2)
		else: Px.write(self, Vector2(m, 29), a, ink, (big + 2 + mini(pop, 1)) if Px.wide(a, big + 3) < w - 4 else big, 1); Px.write(self, Vector2(m, 72), b, Color("7cf0e0") if fresh else Color("5a9a94"), big + 2 if Px.wide(b, big + 2) < w - 4 else big, 1)
	for y in range(0, int(size.y), 3): draw_rect(Rect2(0, y, size.x, 1), Color(0, 0, 0, .16))
