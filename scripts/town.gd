class_name Town
extends Node3D
## Wednesday, the next stop after Tuesday: a street with two houses on it and a farm with grain bins beside the line, which is where the office has been sending what it had no more
## shelves for. The street goes on as a trestle to the yard, and the train calls there. Two rounds in ten are fought here. Everything it is made of comes from town.json, which
## tools/make_town.py writes: how high the ground is, what stands on it, what there is to climb, and how to get from one to the other.
## u goes out from the track towards the houses and w along the street, away from the yard; on the whole it's what Arena.under_local says.

## Thursday lies on the other side of the track, where u is negative (thursday.gd, tools/make_thursday.py). It has ground, a street and mouths of its own; what stands and what there is to climb is all in one
## list with Wednesday's, so that everything that finds its way about finds it there as well.
static var thu: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://thursday.json"))
static var data: Dictionary = _both()
static var it: Town
static var _named := {}                    # what there is to climb, by name: its number among the decks
static var _links := {}                    # Vector2i(from, to), in zones, and how: leap, walk
static var _ramps := []                    # those of them that begin on the ground
static var _near := {}                     # which solids are anywhere near a square of ground
static var _grids: Array[AStarGrid2D] = [] # the ground for the small and for the large
static var _h: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array()]
const CELL := 4.
const ROUNDS := [4, 8]                     # of every ten
const LATER := [7, 9]                      # and these on Thursday
const KNOCKS := {green = ["Nobody comes. Somebody inside stops breathing", "A voice says there's nobody to ask you in", "You hear some papers being squared up"], red = ["The door opens a hand's breadth. There is a sandwich in the hand", "\"We're full,\" says somebody, and gives you a sandwich", "A sandwich comes out of the letter slot. It's from 1961"]}

var game: Node
var arena: Arena
var model: Node3D
var _fine := []            # {n, at}: what's only drawn from near by
var _door: Node3D
var _door_at := Vector3.ZERO
var _open := 0.
var _open_for := 0.
var _arm: Node3D
var _lever: Node3D
var _arm_v := 0.
var _arm_a := 0.
var _springs := []
var _half := 0
var _cases := []           # what rides up the belt
var _lights := []
var _knocked := {}
var _was_y := {}
var _called := false
var _lost_for := 0.
var _told := false

# Where things are ------------------------------------------------------------------------------

static func _both() -> Dictionary:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://town.json")); var den: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://deacon.json"))
	var room: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://upper.json")); den.mouths.append_array(room.mouths); var loft: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://loft.json"))
	for k in ["solids", "decks", "links"]: d[k].append_array(thu[k]); d[k].append_array(den[k]); d[k].append_array(room[k]); d[k].append_array(loft[k])
	for m in den.mouths: m.den = true; thu.mouths.append(m)   # Deacon Possum's, behind the dead end (deacon.gd)
	return d
## Which of the two a round belongs to: 1 for Wednesday, 2 for Thursday, or 0 for neither.
static func turn(n: int) -> int: return 1 if n % 10 in ROUNDS else 2 if n % 10 in LATER else 0
static func side_at(p: Vector3) -> int: return 0 if not here(p) else 1 if local(p).x > -2. else 2
static func _half_of(l: Vector2) -> Dictionary: return data if l.x > -2. else thu
static func _which(side: int) -> Dictionary: return thu if side == 2 else data
## The ground of either, and which ground is under somewhere: 0 is the yard's.
static func floor_(z: int) -> bool: return z == Arena.TOWN or z == Arena.THU
static func base(p: Vector3) -> int: return [0, Arena.TOWN, Arena.THU][side_at(p)]
static func local(p: Vector3) -> Vector2: return Arena.under_local(p)
static func world(l: Vector2, y: float) -> Vector3: return Arena.under_world(l, y)
static func at(l: Vector2) -> Vector3: return world(l, ground(l))
static func way(l: Vector2) -> Vector3: return world(l, 0.)
## On the ground there, or over it, or on the trestle. It's asked for everything that moves, so the quick answer comes first.
static func here(p: Vector3) -> bool:
	if p.z < 14.5 or p.y > 60.: return false
	var l := local(p); if l.x < -2.: return l.x < thu.u1 + .05 and l.x > thu.u0 - 3. and l.y > thu.w0 - 3. and l.y < thu.w1 + 6.
	return l.x > data.u0 - .05 and l.x < data.u1 + 3. and l.y > data.w0 - 3. or on_boards(l, 1.)
static func over(l: Vector2, margin := 0.) -> bool:
	var d := _half_of(l); var in_: float = minf(margin, .05); return l.x > d.u0 - (in_ if d == data else margin) and l.x < d.u1 + (margin if d == data else in_) and l.y > d.w0 - margin and l.y < d.w1 + margin
static func ground(l: Vector2) -> float:
	var k := 0 if l.x > -2. else 1; var d: Dictionary = data if k == 0 else thu; if _h[k].is_empty(): for v in d.h: _h[k].append(v / 100.)
	var a := clampf((l.x - d.u0) / d.step, 0., d.nu - 1.001); var b := clampf((l.y - d.w0) / d.step, 0., d.nw - 1.001); var i := int(a); var j := int(b); var f := a - i; var g := b - j; var n: int = d.nw
	var h00 := _h[k][i * n + j]; var h11 := _h[k][(i + 1) * n + j + 1]; var h10 := _h[k][(i + 1) * n + j]; var h01 := _h[k][i * n + j + 1]; return h00 + (h10 - h00) * f + (h11 - h10) * g if f >= g else h00 + (h01 - h00) * g + (h11 - h01) * f
## Along something straight: how far, from 0 at one end to 1 at the other, and how far to its side in metres.
static func _along(d: Dictionary, l: Vector2) -> Vector2: var a := Vector2(d.a[0], d.a[1]); var v := Vector2(d.b[0], d.b[1]) - a; var n := v.length(); v /= n; return Vector2((l - a).dot(v) / n, (l - a).dot(Vector2(-v.y, v.x)))
static func _long(d: Dictionary) -> float: return Vector2(d.b[0] - d.a[0], d.b[1] - d.a[1]).length()
static func _spot(d: Dictionary, f: float, side: float) -> Vector2: var a := Vector2(d.a[0], d.a[1]); var b := Vector2(d.b[0], d.b[1]); var v := (b - a).normalized(); return a + (b - a) * f + Vector2(-v.y, v.x) * side
static func on_boards(l: Vector2, margin := 0.) -> bool: var q := _along(data.boards, l); var n := _long(data.boards); return q.x * n > -.5 and q.x * n < n + .3 and absf(q.y) < data.boards.wide / 2. + margin
## Round a bin: how far up its stairs, 0 at the foot, and how far from its middle.
static func _wound(d: Dictionary, l: Vector2) -> Vector2: var v := l - Vector2(d.u, d.w); return Vector2((rad_to_deg(v.angle()) - d.a0) / (d.a1 - d.a0), v.length())
static func _step(d: Dictionary, f: float) -> Vector2: return Vector2(d.u, d.w) + Vector2.from_angle(deg_to_rad(lerpf(d.a0, d.a1, f))) * (d.r + d.wide / 2.)
static func _round_long(d: Dictionary) -> float: return deg_to_rad(absf(d.a1 - d.a0)) * (d.r + d.wide / 2.)

# What there is to climb ----------------------------------------------------------------------------

static func zone(n: String) -> int: return Arena.TOWN if n == "G" else Arena.THU if n == "T" else Arena.TOWN + 1 + int(_named[n])
static func deck(z: int) -> Dictionary: return data.boards if z == Arena.BOARDS else data.decks[z - Arena.TOWN - 1]
static func _top(d: Dictionary, l: Vector2) -> float:
	match d.get("k", "span"):
		"tab": return Arena.along(d.tab, l.x if d.ax == "u" else l.y)
		"cone": return lerpf(d.y1, d.y0, Vector2(l.x - d.u, l.y - d.w).length() / d.r)
		"helix": return lerpf(d.y0, d.y1, clampf(_wound(d, l).x, 0., 1.))
	return lerpf(d.a[2], d.b[2], clampf(_along(d, l).x, 0., 1.))
static func _on(d: Dictionary, l: Vector2, m: float) -> bool:
	match d.get("k", "span"):
		"tab": var t := l.x if d.ax == "u" else l.y; var o := l.y if d.ax == "u" else l.x; return t > d.tab[0][0] - m and t < d.tab[-1][0] + m and o > Arena.along(d.lo, t) - m and o < Arena.along(d.hi, t) + m
		"cone": return Vector2(l.x - d.u, l.y - d.w).length() < d.r + m
		"helix": var q := _wound(d, l); return q.x > -.01 and q.x < 1.02 and q.y > d.r - .15 - m and q.y < d.r + d.wide + m
	var q := _along(d, l); var n := _long(d); return q.x * n > -.1 - m and q.x * n < n + .1 + m and absf(q.y) < d.wide / 2. + m
static func inside(z: int, p: Vector3, m := 0.) -> bool:
	if p.y > 60. or p.z < 14.5: return false
	var l := local(p); if floor_(z): return (l.x > -2.) == (z == Arena.TOWN) and over(l, m)
	return on_boards(l, m) if z == Arena.BOARDS else _on(deck(z), l, m)
static func height(z: int, p: Vector3) -> float: return ground(local(p)) if floor_(z) else _top(deck(z), local(p))
static func top_of(z: int) -> float: return data.road if floor_(z) else height(z, centre(z))
static func centre(z: int) -> Vector3:
	if floor_(z): var s: Array = (thu if z == Arena.THU else data).start; return at(Vector2(s[0], s[1]))
	var d := deck(z); var l := Vector2.ZERO
	match d.get("k", "span"):
		"tab": var t: float = (d.tab[0][0] + d.tab[-1][0]) / 2.; var o := (Arena.along(d.lo, t) + Arena.along(d.hi, t)) / 2.; l = Vector2(t, o) if d.ax == "u" else Vector2(o, t)
		"cone": l = Vector2(d.u, d.w)
		"helix": l = _step(d, .5)
		_: l = _spot(d, .5, 0.)
	return world(l, _top(d, l))
static func nearest(z: int, p: Vector3, m := .7) -> Vector3:
	var l := local(p)
	if floor_(z):
		var e: Dictionary = thu if z == Arena.THU else data; l.x = clampf(l.x, e.u0 + m, e.u1 - m); l.y = clampf(l.y, e.w0 + m, e.w1 - m); var q := push(world(l, ground(l)), m); l = local(q); l.x = clampf(l.x, e.u0 + m, e.u1 - m); l.y = clampf(l.y, e.w0 + m, e.w1 - m)
		if not _grids.is_empty() and not clear(at(l), minf(m, .5)): l = _middle(_cell(_grids[0 if z == Arena.TOWN else 3], l, e), e)   # between two walls: the nearest place with room
		return at(l)
	var d := deck(z)
	match d.get("k", "span"):
		"tab": var a: bool = d.ax == "u"; var t := clampf(l.x if a else l.y, d.tab[0][0] + m, d.tab[-1][0] - m); var o := clampf(l.y if a else l.x, Arena.along(d.lo, t) + m, Arena.along(d.hi, t) - m); l = Vector2(t, o) if a else Vector2(o, t)
		"cone": l = Vector2(d.u, d.w) + (l - Vector2(d.u, d.w)).limit_length(maxf(.1, d.r - m))
		"helix": l = _step(d, clampf(_wound(d, l).x, .02, .98))
		_: var q := _along(d, l); l = _spot(d, clampf(q.x, .02, .98), clampf(q.y, -d.wide / 2. + .4, d.wide / 2. - .4))
	return world(l, _top(d, l))
## The highest thing to stand on that is not above the feet, or -1 over the edge.
static func zone_under(p: Vector3, step: float) -> int:
	var l := local(p); var best := -1; var h := -INF
	if over(l) and ground(l) <= p.y + step: h = ground(l); best = Arena.TOWN if l.x > -2. else Arena.THU
	if on_boards(l): var t := _top(data.boards, l); if t <= p.y + step and t > h: best = Arena.BOARDS; h = t
	for i in data.decks.size(): var d: Dictionary = data.decks[i]; if _on(d, l, 0.): var t := _top(d, l); if t <= p.y + step and t > h: best = Arena.TOWN + 1 + i; h = t
	return best
## How fast the belt takes whatever stands on it.
static func belt(p: Vector3) -> Vector3:
	var d: Dictionary = data.decks[_named.belt]; var l := local(p); if not _on(d, l, 0.) or absf(p.y - _top(d, l)) > .5: return Vector3.ZERO
	return (way(Vector2(d.b[0], d.b[1])) + Vector3.UP * d.b[2] - way(Vector2(d.a[0], d.a[1])) - Vector3.UP * d.a[2]).normalized() * d.belt
## The higher something is, the fewer walls there are: a roof is no wall to whoever stands on it.
static func _wall(s: Dictionary, l: Vector2) -> float: return s.y1 if not s.has("roof") else maxf(s.y1, _top(data.decks[_named[s.roof]], l)) if s.k == "box" else s.y1
static func _by(l: Vector2) -> PackedInt32Array: return _near.get(Vector2i(floori(l.x / CELL), floori(l.y / CELL)), PackedInt32Array())
## Out of the side of whatever stands higher than the feet.
static func push(p: Vector3, r: float) -> Vector3:
	var l := local(p); var was := l
	for i in _by(l):
		var s: Dictionary = data.solids[i]; if p.y + 1. < s.y0: continue
		if s.k == "round":
			var v := l - Vector2(s.u, s.w); var n := v.length(); if n >= s.r + r or p.y + .5 > s.y1: continue
			l = Vector2(s.u, s.w) + (v / n if n > .01 else Vector2.RIGHT) * (s.r + r); continue
		if l.x <= s.u0 - r or l.x >= s.u1 + r or l.y <= s.w0 - r or l.y >= s.w1 + r or p.y + .5 > _wall(s, l): continue
		var a: float = l.x - s.u0 + r; var b: float = s.u1 + r - l.x; var c: float = l.y - s.w0 + r; var e: float = s.w1 + r - l.y; var least := minf(minf(a, b), minf(c, e))
		if s.has("roof") and s.roof == "g1" and least == e: least = minf(a, minf(b, c))   # two walls of the same house: not out of one into the other
		if least == a: l.x = s.u0 - r
		elif least == b: l.x = s.u1 + r
		elif least == c: l.y = s.w0 - r
		else: l.y = s.w1 + r
	return p if l == was else world(l, p.y)
static func clear(p: Vector3, r: float) -> bool: return push(p, r).distance_squared_to(p) < .001
## Room to walk there: nothing in the way, and not under the low end of some stairs either, or on it by mistake.
static func _room(l: Vector2, r: float) -> bool:
	if not clear(at(l), r): return false
	for i in _ramps: var d: Dictionary = data.decks[i]; if _on(d, l, r * .5): var up := _top(d, l) - ground(l); if up > .02 and up < 1.5: return false
	return true
## Where the yard lets go of whoever walks out on to the trestle.
static func gate(p: Vector3) -> bool: var q := _along(data.boards, local(p)); var t := q.x * _long(data.boards); return t > -2.4 and t < 3. and absf(q.y) < data.boards.wide / 2. - .2
## The top of whatever is there, for what flies.
static func lid(l: Vector2) -> float:
	var h := ground(l) if over(l) else -9.
	for i in _by(l): var s: Dictionary = data.solids[i]; if s.k == "round" and l.distance_to(Vector2(s.u, s.w)) < s.r + .4: h = maxf(h, minf(s.get("cone", s.y1), 7.))
	for d in data.decks: if d.get("k", "span") == "tab" and _on(d, l, .4): h = maxf(h, _top(d, l))
	return h
## Whether something thrown from there gets there, or only as far as a roof.
static func sees(p: Vector3, there: Vector3) -> bool:
	if Deacon.inside(p) or Deacon.inside(there): return Deacon.inside(p) == Deacon.inside(there)
	var a := local(p); var b := local(there); var n := ceili(a.distance_to(b)); for i in range(1, n): var f := float(i) / n; if lid(a.lerp(b, f)) > lerpf(p.y, there.y, f) + 1. + 4. * f * (1. - f) * 1.8: return false
	return true
static func fly_over(p: Vector3, there: Vector3) -> Vector3:
	var d := Vector3(there.x - p.x, 0, there.z - p.z); var n := d.length(); if n < 1.: return there
	d /= n; var most := -INF; for i in range(1, 5): if i * 1.3 < n: most = maxf(most, lid(local(p + d * i * 1.3)))
	return there if most < there.y + 1. or most < p.y - 1. else Vector3(p.x, most + 2., p.z) + d * (2.6 if p.y > most else .4)

# Getting about ------------------------------------------------------------------------------------------

## Once, as the game starts: what of this the rest of the game has to know, put where it looks for it.
static func extend() -> void:
	if Arena.data.has("town"): return
	Arena.data.town = true; var v := func(p: Vector3) -> Array: return [p.x, p.y, p.z]
	for i in data.decks.size(): _named[data.decks[i].name] = i; if data.decks[i].k == "helix" or data.decks[i].name == "belt": _ramps.append(i)
	for i in data.solids.size():
		var s: Dictionary = data.solids[i]; if s.get("nav", 1) == 0: continue
		var lo := Vector2(s.u - s.r, s.w - s.r) if s.k == "round" else Vector2(s.u0, s.w0); var hi := Vector2(s.u + s.r, s.w + s.r) if s.k == "round" else Vector2(s.u1, s.w1)
		for x in range(floori((lo.x - 2.) / CELL), floori((hi.x + 2.) / CELL) + 1): for y in range(floori((lo.y - 2.) / CELL), floori((hi.y + 2.) / CELL) + 1): var k := Vector2i(x, y); var a: PackedInt32Array = _near.get(k, PackedInt32Array()); a.append(i); _near[k] = a
	for m in data.movers: Arena.data.movers.append(dict_mover(m))
	for p in data.pads: var o := world(Vector2(p.u, p.w), 0.); Arena.data.pads.append({x = o.x, z = o.z, y = p.y, r = p.r, top = p.top, up = p.up, town = true})
	for both in [data.trunks, thu.trunks]: var first: int = Arena.data.doors.size(); for i in both.size(): var t: Dictionary = both[i]; if t.at[2] == null: t.at[2] = ground(Vector2(t.at[0], t.at[1]))
	for both in [data.trunks, thu.trunks]: var first: int = Arena.data.doors.size(); for i in both.size(): var t: Dictionary = both[i]; Arena.data.doors.append({name = t.name, pair = first + 1 - i, trunk = t.trunk, zone = "W:" + t.zone, at = v.call(world(Vector2(t.at[0], t.at[1]), t.at[2])), out = v.call(way(Vector2(t.out[0], t.out[1]))), up = [0., 1., 0.], w = 1., h = 2.5, lip = .12})
	for q in data.links:
		var a := zone(q[0]); var b := zone(q[1])
		match q[2]:
			"leap": _links[Vector2i(a, b)] = "leap"; _links[Vector2i(b, a)] = "leap"
			"down": _links[Vector2i(b, a)] = "leap"
			_: _links[Vector2i(a, b)] = "walk"; if q[1] != "belt" and q[0] != "belt": _links[Vector2i(b, a)] = "walk"   # nobody walks down the belt
	for i in data.decks.size(): if data.decks[i].k in ["cone", "tab"]: var z: int = Arena.TOWN + 1 + i; var low: int = Arena.TOWN if local(centre(z)).x > -2. else Arena.THU; if not _links.has(Vector2i(z, low)): _links[Vector2i(z, low)] = "leap"
	for q in [[0, Arena.BOARDS], [Arena.BOARDS, Arena.TOWN]]: _links[Vector2i(q[0], q[1])] = "walk"; _links[Vector2i(q[1], q[0])] = "walk"
	for z in [Arena.TOWN, Arena.THU]: _links[Vector2i(z, Arena.TRACK)] = "leap"; _links[Vector2i(Arena.TRACK, z)] = "leap"
	for k in 6:   # where there's room to walk, for one of three sizes, on either side
		var r: float = [.62, .82, 1.12][k % 3]; var d: Dictionary = data if k < 3 else thu; var g := AStarGrid2D.new(); g.region = Rect2i(0, 0, int(d.u1 - d.u0), int(d.w1 - d.w0)); g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; g.update()
		for x in g.region.size.x: for y in g.region.size.y: var l := _middle(Vector2i(x, y), d); if not _room(l, r) or l.x < d.u0 + r * .8 or l.x > d.u1 - r * .8 or l.y < d.w0 + r * .4 or l.y > d.w1 - r: g.set_point_solid(Vector2i(x, y))
		_grids.append(g)
static func dict_mover(m: Dictionary) -> Dictionary:
	var o := world(Vector2(m.u, m.w), 0.); return {a = [o.x, m.lo, o.z], b = [o.x, m.hi, o.z], yaw = Arena.u.yaw, hx = m.hx, hz = m.hz, period = m.period, phase = m.phase, town = true}
static func _middle(c: Vector2i, d: Dictionary) -> Vector2: return Vector2(d.u0 + c.x + .5, d.w0 + c.y + .5)
static func _cell(g: AStarGrid2D, l: Vector2, d: Dictionary) -> Vector2i:
	var c := Vector2i(clampi(floori(l.x - d.u0), 0, g.region.size.x - 1), clampi(floori(l.y - d.w0), 0, g.region.size.y - 1)); if not g.is_point_solid(c): return c
	for r in range(1, 9):
		var best := c; var far := INF
		for x in range(-r, r + 1): for y in range(-r, r + 1):
			if maxi(absi(x), absi(y)) != r: continue
			var q := c + Vector2i(x, y); if g.is_in_boundsv(q) and not g.is_point_solid(q) and _middle(q, d).distance_to(l) < far: far = _middle(q, d).distance_to(l); best = q
		if far < INF: return best
	return c
static func _free(a: Vector2, b: Vector2, r: float) -> bool:
	var n := ceili(a.distance_to(b) / .6); for i in range(1, n + 1): var l := a.lerp(b, float(i) / n); if not _room(l, r - .1): return false
	return true
## Where to walk to next on the ground, to get there in the end: straight there if nothing is in the way.
static func route(p: Vector3, goal: Vector3, r: float) -> Vector3:
	var a := local(p); var b := local(goal); if a.distance_to(b) < 1.2 or _free(a, b, r): return goal
	var d := _half_of(a); var g := _grids[(0 if r < .62 else 1 if r < .85 else 2) + (0 if a.x > -2. else 3)]; var path := g.get_id_path(_cell(g, a, d), _cell(g, b, d), true); if path.is_empty(): return goal
	var best := path[mini(1, path.size() - 1)]; for i in range(2, mini(path.size(), 14)): if _free(a, _middle(path[i], d), r): best = path[i]
	if path.size() == 1 and a.distance_to(_middle(best, d)) < 1.: return goal
	return at(_middle(best, d))
static func linked(a: int, b: int) -> bool: return _links.has(Vector2i(a, b))
static func walks(a: int, b: int) -> bool: return _links.get(Vector2i(a, b), "") == "walk"
## Too narrow for the largest.
static func narrow(z: int) -> bool: return z > Arena.TOWN and z < Arena.THU and deck(z).get("k", "") in ["helix", "span"]
## Where the largest come down, on the trestle or in the yard again, or INF if it's too soon for that.
static func leap_over(from: int, to: int, p: Vector3) -> Vector3:
	var d: Dictionary = data.boards; var n := _long(d); var l := _spot(d, 1.6 / n, 0.)
	if from == 0 and to == Arena.BOARDS: var on := world(l, _top(d, l)); return on if p.distance_to(on) < 11.5 else Vector3.INF
	return Vector3(6.2, 0, 6.2) if from == Arena.BOARDS and to == 0 and _along(d, local(p)).x * n < 2.5 else Vector3.INF
## Where to put the next foot, where one walks from one thing on to another: on to the trestle, up the stairs, across and down again.
static func stair_goal(from: int, to: int, p: Vector3, r := .6) -> Vector3:
	var l := local(p); var B: int = Arena.BOARDS; var G: int = Arena.TOWN; var low := floor_(from)
	if from == B or to == B:
		var d: Dictionary = data.boards; var q := _along(d, l); var n := _long(d); var t := q.x * n; var s := clampf(q.y, -1.3, 1.3)
		if from == 0 and t < -.3:   # the boxcars stand in the way for whoever comes from the far side of the yard, and more so for the large
			var on := world(_spot(d, (.9 if absf(q.y) < 1.5 else -1.2) / n, clampf(s, -.8, .8) if r > 1.2 else s), 0.); var far := Vector2(on.x - p.x, on.z - p.z).length(); var m := ceili(far / .5); var free := true
			for i in range(1, m): var c := p.lerp(on, float(i) / m); c.y = 0.; if Arena.push_out(c, r).distance_squared_to(c) > .0025: free = false; break
			var one := Vector3(8.34, 0, 8.45); var two := Vector3(10.2, 0, 12.6); var past := (p - one).dot((two - one).normalized()); return on if free else two if past > -.5 and past < 3.9 and p.x > 7. else one   # between the boxcars and the cases, and round the end
		if from == G and (absf(q.y) > 1.5 or t > n + 1.8): return at(_spot(d, (n + 1.) / n, s))
		var f := (t + (2. if to == G or from == 0 else -2.)) / n; return world(_spot(d, f, s), _top(d, _spot(d, f, s)))
	var via := from if not low and deck(from).get("k", "") in ["helix", "span"] else to; var d := deck(via)
	if d.k == "helix":
		var q := _wound(d, l); var n := _round_long(d); var up := not floor_(to)
		if low: return at(_step(d, -.9 / n)) if q.x < -.02 and l.distance_to(_step(d, -.9 / n)) > .7 or q.x > .04 or absf(q.y - d.r - d.wide / 2.) > .7 else world(_step(d, .24 / n), d.y0)
		if from != via: return world(_step(d, .985), d.y1) if q.x < .9 or q.x > 1.1 or q.y > d.r + .5 or l.distance_to(_step(d, .985)) > 1. else world(_step(d, .95), d.y1)   # off the roof, on to the top step
		if up and q.x > .95: return nearest(to, p, 1.1)
		var f := q.x + (1.5 if up else -1.5) / n; return world(_step(d, f), _top(d, _step(d, f))) if f > -.02 else at(_step(d, -1.2 / n))
	var q := _along(d, l); var n := _long(d); var head := false
	if from != via:   # on to it, at the end that's nearer to where one is
		head = q.x > .5 and not low; var e := 1. if head else 0.; var k := -1. if head else 1.
		var off := (q.x - e) * k * n; return world(_spot(d, e - k * .85 / n, 0.), _top(d, _spot(d, e, 0.))) if absf(q.y) > .35 or off < -1. or off > .5 else world(_spot(d, e + k * (.3 if low else 1.4) / n, 0.), _top(d, _spot(d, e, 0.)))
	head = not floor_(to) and centre(to).distance_to(world(_spot(d, 1., 0.), d.b[2])) < centre(to).distance_to(world(_spot(d, 0., 0.), d.a[2]))
	if head and q.x > .97 or not head and q.x < .03: return nearest(to, p, 1.2)
	return world(_spot(d, q.x + (1.5 if head else -1.5) / n, 0.), p.y)
## A step on any of it, kept from going where it can't.
static func keep(z: int, p: Vector3, r: float, off: bool) -> Vector3:
	if floor_(z):
		var l := local(push(p, r)); if on_boards(l, .2): return world(l, p.y)
		var e: Dictionary = thu if z == Arena.THU else data; var m := minf(r, .8); return world(Vector2(clampf(l.x, e.u0 + m, e.u1 - m), clampf(l.y, e.w0 + m, e.w1 - m)), p.y)
	var d := deck(z); var l := local(p)
	match d.get("k", "span"):
		"helix": var q := _wound(d, l); if q.x > 0. and q.x < .97: var v := l - Vector2(d.u, d.w); l = Vector2(d.u, d.w) + v.normalized() * clampf(q.y, d.r + .35, d.r + d.wide - .3)
		"span": var q := _along(d, l); l = _spot(d, q.x, clampf(q.y, -d.wide / 2. + .3, d.wide / 2. - .3))
		_: return p if off else nearest(z, p, .3)
	return world(l, p.y)

# Coming out ---------------------------------------------------------------------------------------------

static func foot(n: int, side := 1) -> Vector3: var s: Array = _which(side).start; var l := Vector2(s[0], s[1] + (n - 1.5) * 1.5) if side != 2 else Vector2(s[0] + (n - 1.5) * 1.5, s[1]); return world(l, ground(l) + .05)
static func facing(side := 1) -> float: var d := way(Vector2(1, 0) if side != 2 else Vector2(0, 1)); return atan2(-d.x, -d.z)
static func mouth(n: int, side := 1) -> Vector3:
	var all_: Array = _which(side).mouths; if side == 2: var den := Deacon.crowded(); all_ = all_.filter(func(q): return q.has("den") == den)   # where they are, out there or in with the band
	var m: Dictionary = all_[posmod(n, all_.size())]; return at(Vector2(m.at[0], m.at[1])) + Vector3.UP * .05
static func mouth_at(p: Vector3) -> Dictionary:
	var l := local(p); var all_: Array = _half_of(l).mouths; var best: Dictionary = all_[0]; for m in all_: if l.distance_to(Vector2(m.at[0], m.at[1])) < l.distance_to(Vector2(best.at[0], best.at[1])): best = m
	return best
static func out_at(p: Vector3) -> Vector3: var m := mouth_at(p); return way(Vector2(m.out[0], m.out[1])).normalized()
## Something high up on one side or the other, for a tag to turn up on.
static func perch(side: int, n: int) -> int: var all_ := range(data.decks.size()).filter(func(i): return data.decks[i].name != "d_roof" and (local(centre(Arena.TOWN + 1 + i)).x > -2.) == (side != 2)); return Arena.TOWN + 1 + int(all_[posmod(n, all_.size())])
## Something is on its way out of there.
func opens(p: Vector3) -> void:
	var m := mouth_at(p); if local(p).distance_to(Vector2(m.at[0], m.at[1])) > 1.5: return
	if side_at(p) == 2: arena.thursday.opens(m.what, p); return
	match m.what:
		"garage": if _open_for <= 0.: Sfx.play("shutter", p, .9)
	if m.what == "garage": _open_for = 2.6
	elif m.what == "drain": for i in 3: Fx.burst(game, p + Vector3.UP * .2, "leaf:%d" % (i % 2 + 1), 5, 5., .16); Sfx.play("couple", p, .5, 1.5)
	elif m.what == "bin": Sfx.play("slam", p, .5, 1.7); Fx.burst(game, p + Vector3.UP * .8, "straw:2", 14, 5., .14, .6); Fx.burst(game, p + Vector3.UP * .5, "dust", 7, 3., .3)
	else: Fx.burst(game, p + Vector3.UP * .6, "straw:1", 6, 3., .14)

# Building it ------------------------------------------------------------------------------------------------

func setup(a: Arena, body: Node3D, see: Node3D) -> void:
	it = self; arena = a; game = a.get_parent(); model = load("res://models/town.glb").instantiate(); Look.dress(model, false); add_child(model)
	_door = model.find_child("GarageDoor", true, false); _door_at = _door.position; _arm = model.find_child("FlagArm", true, false); _lever = model.find_child("FlagLever", true, false); for n in [_door, _arm, _lever]: n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for n in model.find_children("Fine*", "MeshInstance3D", true, false) + arena.thursday.model.find_children("Fine*", "MeshInstance3D", true, false): _fine.append({n = n, box = (n.transform * n.get_aabb()) as AABB})
	for p in Arena.data.pads: if p.has("town"): p.node = model.find_child("Tramp", true, false); p.node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for l in data.lamps: var o := OmniLight3D.new(); o.position = world(Vector2(l[0], l[1]), l[2]); o.light_color = Color(0, 1, 0); o.light_energy = l[4]; o.omni_range = l[3]; o.omni_attenuation = 1.1; add_child(o); _lights.append(o)
	for l in [data.lamps[0], data.lamps[1]]: Fx.lasting(self, world(Vector2(l[0], l[1]), l[2] + .2), "glow:2", 1, 4, 2.4, .1, Vector3.UP * .5, .45, 3.)
	var chains := {}
	for n in model.find_children("Sp*", "Node3D", true, false):
		var key := str(n.name).get_slice("_", 1); if not chains.has(key): chains[key] = []
		chains[key].append(n); n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for k in chains: _springs.append({spring = Spring.of(model, chains[k]), at = (chains[k][0] as Node3D).position, net = k.begins_with("net")})
	for i in 5: var n := _case(i); add_child(n); _cases.append(n)
	_shapes(body, see)
static func tidy() -> void: it = null; _grids.clear()
## A small case for the belt, out of boxes.
func _case(i: int) -> Node3D:
	var o := Node3D.new(); o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var k: String = ["coral", "teal", "plum", "navy", "gold"][i]
	for q in [[Vector3(.72, .42, .3), Vector3.ZERO, k], [Vector3(.09, .45, .33), Vector3(-.2, 0, 0), "strap"], [Vector3(.09, .45, .33), Vector3(.2, 0, 0), "strap"], [Vector3(.22, .06, .08), Vector3(0, .25, 0), "strap"]]: var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[0]; m.mesh = b; m.position = q[1]; m.material_override = Look.world(q[2]); o.add_child(m)
	return o
func _put(to: Node3D, s: Shape3D, p: Vector3, turned := true) -> void: var c := CollisionShape3D.new(); c.shape = s; c.position = p; c.rotation.y = deg_to_rad(Arena.u.yaw) if turned else 0.; to.add_child(c)
func _hull(to: Node3D, pts: Array) -> void:
	var s := ConvexPolygonShape3D.new(); var v := PackedVector3Array(); for q in pts: v.append(world(Vector2(q[0], q[1]), q[2]))
	s.points = v; var c := CollisionShape3D.new(); c.shape = s; to.add_child(c)
func _shapes(body: Node3D, see: Node3D) -> void:
	var f := PackedVector3Array(); var g: ConcavePolygonShape3D
	for e in [data, thu]:
		f = PackedVector3Array(); var q := func(i: int, j: int) -> Vector3: var l := Vector2(e.u0 + i * e.step, e.w0 + j * e.step); return world(l, e.h[i * int(e.nw) + j] / 100.)
		for i in int(e.nu) - 1: for j in int(e.nw) - 1: var a: Vector3 = q.call(i, j); var b: Vector3 = q.call(i + 1, j); var c: Vector3 = q.call(i + 1, j + 1); var d: Vector3 = q.call(i, j + 1); f.append_array([a, b, c, a, c, d])
		g = ConcavePolygonShape3D.new(); g.backface_collision = true; g.set_faces(f); _put(body, g, Vector3.ZERO, false)
	for s in data.solids:
		if s.has("thin"): continue
		var to: Node3D = see if s.has("see") else body
		if s.k == "round": var c := CylinderShape3D.new(); c.radius = s.r; c.height = s.y1 - s.y0; _put(to, c, world(Vector2(s.u, s.w), (s.y0 + s.y1) / 2.))
		else: var b := BoxShape3D.new(); b.size = Vector3(s.u1 - s.u0, s.y1 - s.y0, s.w1 - s.w0); _put(to, b, world(Vector2((s.u0 + s.u1) / 2., (s.w0 + s.w1) / 2.), (s.y0 + s.y1) / 2.))
	for e in [data, thu]: for q in e.get("hulls", []): _hull(see, q)
	for d in data.decks: _deck_shape(d, body, see)
	var o: Dictionary = data.boards.duplicate(); o.rail = 1; o.more = .55; _deck_shape(o, body, see)
	# the skin over the hoops, which is open at both ends
	var H: Dictionary = data.hoops; f = PackedVector3Array(); for i in 12: var a := PI * i / 12.; var b := PI * (i + 1) / 12.; var p := [world(Vector2(H.u + H.r * cos(a), H.w0), H.y + (H.r + .15) * sin(a)), world(Vector2(H.u + H.r * cos(b), H.w0), H.y + (H.r + .15) * sin(b)), world(Vector2(H.u + H.r * cos(b), H.w1), H.y + (H.r + .15) * sin(b)), world(Vector2(H.u + H.r * cos(a), H.w1), H.y + (H.r + .15) * sin(a))]; f.append_array([p[0], p[1], p[2], p[0], p[2], p[3]])
	g = ConcavePolygonShape3D.new(); g.backface_collision = true; g.set_faces(f); _put(body, g, Vector3.ZERO, false)
func _deck_shape(d: Dictionary, body: Node3D, see: Node3D) -> void:
	match d.get("k", "span"):
		"tab":
			if d.name == "hoops": return
			var pts := []; for e in d.tab: for o in [d.lo, d.hi]: var s := Arena.along(o, e[0]); var l := [e[0], s] if d.ax == "u" else [s, e[0]]; pts.append([l[0], l[1], e[1]]); if e == d.tab[0] or e == d.tab[-1]: pts.append([l[0], l[1], d.base])
			_hull(body, pts)
		"cone":
			var pts := [[d.u, d.w, d.y1]]; for i in 20: var v: Vector2 = Vector2(d.u, d.w) + Vector2.from_angle(i * TAU / 20.) * float(d.r); pts.append([v.x, v.y, d.y0]); pts.append([v.x, v.y, d.y0 - .3])
			_hull(body, pts)
		"helix":
			var n := 26
			for i in n:
				var pts := []; var rail := []; for k in 2: var fr := float(i + k) / n; var v := Vector2.from_angle(deg_to_rad(lerpf(d.a0, d.a1, fr))); var y := lerpf(d.y0, d.y1, fr); for r in [d.r - .1, d.r + d.wide]: var l: Vector2 = Vector2(d.u, d.w) + v * r; pts.append([l.x, l.y, y]); pts.append([l.x, l.y, y - .16])
				for k in 2: var fr := float(i + k) / n; var v := Vector2.from_angle(deg_to_rad(lerpf(d.a0, d.a1, fr))); var y := lerpf(d.y0, d.y1, fr); for r in [d.r + d.wide + .02, d.r + d.wide + .1]: var l: Vector2 = Vector2(d.u, d.w) + v * r; rail.append([l.x, l.y, y]); rail.append([l.x, l.y, y + .95])
				_hull(see, pts); if i > 1: _hull(see, rail)
		"span":
			var n := _long(d); var more: float = d.get("more", .1) / n; var pts := []; for e in [[-more, d.a[2]], [1. + more, d.b[2]]]: for s in [-1., 1.]: var l := _spot(d, e[0], s * d.wide / 2.); pts.append([l.x, l.y, e[1]]); pts.append([l.x, l.y, d.get("base", e[1] - .2)])   # stone goes all the way down, boards don't
			_hull(see if d.get("name", "") == "AB" else body, pts)
			if d.has("rail"): for s in [-1., 1.]: _hull(see, _rail(d, s))
func _rail(d: Dictionary, s: float) -> Array:
	var pts := []; for e in [[0., d.a[2]], [1., d.b[2]]]: for w in [d.wide / 2., d.wide / 2. - .08]: var l := _spot(d, e[0], s * w); pts.append([l.x, l.y, e[1]]); pts.append([l.x, l.y, e[1] + .9])
	return pts

# What there is to do ----------------------------------------------------------------------------------------------

func _doorstep(h: Hero) -> String:
	if h == null or h.down or h.aboard or side_at(h.position) != 1: return ""
	var l := local(h.position); for k in data.knock: if l.distance_to(Vector2(data.knock[k][0], data.knock[k][1])) < 1.15 and absf(h.position.y - ground(l)) < .6: return k
	return "flag" if l.distance_to(Vector2(data.flag[0], data.flag[1])) < 1.5 and absf(h.position.y - ground(l)) < .6 else ""
func use(h: Hero) -> bool:
	var k := _doorstep(h); if k == "": return false
	if k == "flag": arena.train.ask("flag", 1 - int(Train.sets.flag)); return true
	var n: int = game.round_number; if _knocked.get(k, -1) == n: game.hud.say("They heard you the first time"); Sfx.play("knock", h.position, .7, .9); return true
	_knocked[k] = n; Sfx.play("knock", h.position, 1.); var says: Array = KNOCKS[k]; get_tree().create_timer(.75, false).timeout.connect(func():
		if not is_instance_valid(h): return
		game.hud.say(says[n % says.size()]); if k == "red" and not h.down: h.heal(h.top_hp * .3); Sfx.play("creak", h.position, .7, 1.3); Sfx.play("heal", null, .8))
	return true
func paint(on: CanvasItem, hud: Hud, h: Hero) -> void:
	if h == null or not game.phase in [game.PACK, game.FIGHT, game.PAY]: return
	var k := _doorstep(h)
	if k != "":
		var words := "{use} Knock" if k != "flag" else "{use} Flag down the train" if not Train.sets.flag else "{use} Let it go by"; var S: Vector2 = hud.view.size; var q := Vector2(S.x / 2., S.y - 62).round(); var w := Hands.long(words); Px.panel(on, Rect2((q - Vector2(w / 2. + 6, 5)).round(), Vector2(w + 12, 16)), Look.ink(), hud.c("gold", 2)); Hands.line(on, q, words, hud.c("pale", 2), 1)
	_point(on, hud, h)
## It's a long way from one end to the other: when there's no luggage anywhere near, an arrow says where it is.
func _point(on: CanvasItem, hud: Hud, h: Hero) -> void:
	if _lost_for < 2.5 or game.monsters.is_empty() or game.wood: return
	var m: Monster = h.near(999.); if m == null: return
	var cam: Camera3D = game.camera; var to: Vector3 = cam.global_basis.inverse() * (m.chest() - cam.global_position); var S: Vector2 = hud.view.size; var d := Vector2(to.x, -to.y * .4 if to.z < 0. else absf(to.x) * .2 + 4.).normalized(); var ahead := to.z < 0. and absf(to.x) < -to.z * .8
	var p := cam.unproject_position(m.chest() + Vector3.UP * 1.4).clamp(Vector2(24, 60), S - Vector2(24, 80)) if ahead else Vector2(S.x - 26 if to.x > 0. else 26., S.y * .5); var v := Vector2.DOWN if ahead else Vector2(signf(d.x), 0); var o := Vector2(-v.y, v.x); p = p.round(); var bob := roundf(sin(Net.real() * 7.) * 2.)
	on.draw_colored_polygon(PackedVector2Array([p + v * (9. + bob), p + o * 8. - v * (3. - bob), p - o * 8. - v * (3. - bob)]), Look.ink()); on.draw_colored_polygon(PackedVector2Array([p + v * (6. + bob), p + o * 5. - v * (1. - bob), p - o * 5. - v * (1. - bob)]), hud.c("coral", 1)); Px.write(on, p + Vector2(0, -16), "%d m" % roundi(h.position.distance_to(m.position)), hud.c("pale", 2), 1, 1, Look.ink())

# Every step ------------------------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	visible = not game.arena.wood.here; if not visible: return
	var eye: Vector3 = game.camera.global_position; var h: Hero = game.me(); var t := Net.now()
	for q in _fine: var b: AABB = q.box; q.n.visible = eye.distance_squared_to(eye.clamp(b.position, b.end)) < 1500.
	var close := eye.z > 30.; for i in _lights.size(): _lights[i].visible = close
	# The garage
	_open_for -= dt; _open = move_toward(_open, 1. if _open_for > 0. else 0., dt * (3.2 if _open_for > 0. else 1.1)); if _open == 0. and _open_for > -.4 and _open_for < -.3: Sfx.play("couple", _door_at, .3, .8)
	_door.position = _door_at + Vector3.UP * 1.86 * smoothstep(0., 1., _open); _door.scale.y = 1. - .84 * smoothstep(0., 1., _open)
	# The arm at the halt
	var to := 0. if Train.sets.get("flag", 0) else 1.05; for i in 3: _arm_v += ((to - _arm_a) * 95. - _arm_v * 5.) * minf(dt, .05) / 3.; _arm_a += _arm_v * minf(dt, .05) / 3.
	var ax := way(Vector2(1, 0)); _arm.basis = Basis(ax, _arm_a); _lever.basis = Basis(ax, .5 - _arm_a)
	if close:
		var d: Dictionary = data.decks[_named.belt]; var n := _long(d)
		for i in _cases.size():
			var s := fposmod(t * d.belt / 1.25 / (n + 1.6) + i / 5., 1.) * (n + 1.6) - .4; var f := clampf(s / n, -.05, 1.); var c: Node3D = _cases[i]; c.visible = i < 4; var l := _spot(d, f, -.12 + .1 * (i % 3)); var fall := maxf(0., s - n); c.position = world(l + (_spot(d, 1., 0.) - _spot(d, 0., 0.)).normalized() * fall * .6, lerpf(d.a[2], d.b[2], f) + .24 - fall * fall * 1.4)
			c.basis = Basis(Vector3.UP, deg_to_rad(Arena.u.yaw) + i * 1.3) * Basis(Vector3.RIGHT, 1.35); c.scale = Vector3.ONE * clampf(1. - (fall - .7) * 3., .05, 1.) * clampf((s + .4) * 3., .05, 1.)
		if eye.distance_to(centre(zone("belt"))) < 26.: Sfx.hum("loop_motor", centre(zone("belt")), .16, .62)
		_half = 1 - _half; for i in _springs.size(): var s: Dictionary = _springs[i]; if i % 2 == _half and s.at.distance_squared_to(eye) < 1200.: s.spring.step(dt * 2., Transform3D(), Arena.wind(s.at) * .7)
		_basket()
	if h == null: return
	var g := game; var there: Monster = h.near(26.) if g.phase == g.FIGHT and not g.monsters.is_empty() else null; _lost_for = _lost_for + dt if g.phase == g.FIGHT and not g.monsters.is_empty() and there == null else 0.
	# Somebody calls out the stop
	var s := Train.state(Train.seen); var stands: bool = h.aboard and s.x != INF and s.y < .1 and s.x > 5. - data.w1 and s.x < 1. - data.w0; if stands and not _called: g.hud.say(["Wednesday. Change here for Thursday", "Wednesday. Some of you were expected Tuesday"][g.round_number % 2])
	_called = stands
## Whatever is knocked down through the ring from above counts, and pays.
func _basket() -> void:
	var c := world(Vector2(data.net[0], data.net[1]), data.net[2])
	for i in _was_y.keys(): if not game.monsters.has(i): _was_y.erase(i)
	for m in game.monsters.values():
		if m.state != Monster.FLUNG or m.k.r > .8: _was_y.erase(m.id); continue
		var y: float = m.position.y + m.k.h * .5; if _was_y.has(m.id) and _was_y[m.id] >= c.y and y < c.y and Vector2(m.position.x - c.x, m.position.z - c.z).length() < .75: scored(c)
		_was_y[m.id] = y
func scored(c: Vector3) -> void:
	game.pack.gold += 2; game.hud.call_out("Two points", "gold"); Sfx.play("tag", c); Sfx.play("beat_end", null, .6); Fx.papers(game, c, Vector3.DOWN * 2., 10, 5, "coral:2", 1.4); Fx.sparks(game, c, Vector3.UP, "gold:2", 14, 9., .2, 60.); for s in _springs: if s.net: s.spring.kick(Vector3.DOWN * 9.)
