class_name Upper
extends Node3D
## THE UPPER ROOM at Deacon Possum's, which is on the same floor, through a doorway next to the counter. Five games every such place has, each built by somebody who couldn't stop: a coin pusher (plate.gd), hoops
## (wheels.gd), a fishing game (fishers.gd), a tower (babel.gd) and a race with water for four (flood.gd). The Roll by the door says how you've done at each: called, chosen or kept.
## Why they are the way they are, and what the tests measured, is in UPPER-ROOM.md. Where everything is comes from upper.json, which tools/make_upper.py writes.

static var D: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://upper.json"))
const NAMES := {plate = "Play The Collection Plate", wheels = "Play A Wheel in a Wheel", fish = "Play Fishers of Men", babel = "Play Babel", flood0 = "Play The Flood", flood1 = "Play The Flood", flood2 = "Play The Flood", flood3 = "Play The Flood", roll = "Read the roll"}
const ROWS := ["plate", "wheels", "fish", "babel", "flood"]
const TITLES := ["The Collection Plate", "A Wheel in a Wheel", "Fishers of Men", "Babel", "The Flood"]
var deacon: Deacon
var game: Node
var model: Node3D
var stalls := {}
var race := Flood.Race.new()
var sea: Node3D                  # the frame of the Flood
var best := {}                   # what I've managed so far, on any day: row -> points
var _lamps := []
var _bits := {}
var _water: Array[MultiMesh] = []
var _prized := false
var _here := false
var _rng := RandomNumberGenerator.new()

## Inside it, not just inside the building.
static func inside(p: Vector3) -> bool: return Deacon.inside(p) and Arena.under_local(p).y > Deacon.D.door[2]
func setup(d: Deacon) -> void:
	deacon = d; game = d.game; model = load("res://models/upper.glb").instantiate(); Look.dress(model, false); add_child(model); _rng.randomize(); _read()
	for c in D.cabs:
		match c.id:
			"plate": stalls[c.id] = Plate.new(d, c, self)
			"wheels": stalls[c.id] = Wheels.new(d, c, self)
			"fish": stalls[c.id] = Fishers.new(d, c, self)
			"babel": stalls[c.id] = Babel.new(d, c, self)
			"roll": stalls[c.id] = Roll.new(d, c, self)
			_: stalls[c.id] = Flood.new(d, c, self, int(c.id.right(1)))
	var s: Stall = stalls.flood0; for n in ["Gun", "Whale", "Ark", "Mill", "Dove"]: for i in 4: _bits[n + str(i)] = s.part(n, n + str(i))
	for k in 4: for i in 4: _bits["Beast%d%d" % [k, i]] = s.part("Beast_%d" % k, "b%d%d" % [k, i])
	for k in 3: for i in 4: _bits["Rival%d%d" % [k, i]] = s.part("Rival_%d" % k, "r%d%d" % [k, i])
	for n in ["Gun", "Whale", "Ark", "Mill", "Dove", "Beast_0", "Beast_1", "Beast_2", "Beast_3", "Rival_0", "Rival_1", "Rival_2"]: model.find_child(n, true, false).visible = false
	var pipe := CylinderMesh.new(); pipe.top_radius = 1.; pipe.bottom_radius = 1.; pipe.height = 1.; pipe.radial_segments = 8; pipe.rings = 1; pipe.cap_top = false; pipe.cap_bottom = false
	for i in 4: _water.append(Stall.many(pipe, 14, "glow2", sea))
	var r: Stall = stalls.roll
	for row in D.roll:
		var a := []; for p in row: var m := r.shape(Stall.ball(.075, 10), "dark"); m.position = Stall.v(p[0], p[1], p[2]); a.append(m)
		_lamps.append(a)
	_light()
func _light() -> void:
	for i in 5: var m: Array = stalls[["plate", "wheels", "fish", "babel", "flood0"][i]].medals(); var k := Stall.lamp_for(best.get(ROWS[i], 0), m); for q in 3: _lamps[i][q].material_override = Look.world(["pale", "glow2", "glow"][q] if q <= k else "dark")
func lamp(i: int) -> int: return Stall.lamp_for(best.get(ROWS[i], 0), stalls[["plate", "wheels", "fish", "babel", "flood0"][i]].medals())
func all_at(k: int) -> bool: return range(5).all(func(i): return lamp(i) >= k)

## How I've done at the one I'm standing before, and what comes next.
func paint_near(on: CanvasItem, hud: Hud, id: String) -> void:
	var i := ROWS.find("flood" if id.begins_with("flood") else id); if i < 0: return
	var S: Vector2 = hud.view.size; var m: Array = stalls[id].medals(); var k := lamp(i); var b: int = best.get(ROWS[i], 0); Px.write(on, Vector2(S.x / 2., S.y - 78), ("Your best %d.  " % b if b else "") + ("%s at %d" % [Stall.LAMPS[k + 1], m[k + 1]] if k < 2 else "Kept"), hud.c("gold", 2), 1, 1, Look.ink())

# The Roll ------------------------------------------------------------------------------------------------------------------

func _path() -> String: return Net.cfg.replace(".cfg", "_roll%s.cfg" % str(Net.args.get("shelf", "")))
func _read() -> void:
	var f := ConfigFile.new(); if f.load(_path()) != OK: return
	for r in ROWS: var n := clampi(int(f.get_value("roll", r, 0)), 0, 99999); if n: best[r] = n
func earned(id: String, n: int, k: int) -> bool:
	var i := ROWS.find(id); var was := all_at(0); var more: bool = n > best.get(id, 0)
	if more:
		best[id] = n; var f := ConfigFile.new(); for r in best: f.set_value("roll", r, best[r])
		f.save(_path())
	_light(); game.did("upper", i | (k + 1) << 3, n)
	if all_at(0) and not was and not _prized: _prized = true; deacon.win.call_deferred(50, "All five have called you. The Deacon has written it down"); Sfx.play("glory", null, .8)
	if more and all_at(2): game.hud.say("Kept, five times over. There's a halo for you at the Roll")
	return more
## What somebody else has done, for the others to know of.
func heard(who: String, a: int, n: int) -> void: var i := a & 7; if i < 5 and n > 0 and inside(game.camera.global_position): game.hud.say("%s: %d at %s%s" % [who, n, TITLES[i], ["", ". Called", ". Chosen", ". Kept"][clampi(a >> 3, 0, 3)]])
class Roll extends Stall:
	func _init(d_: Deacon, c_: Dictionary, up_: Upper) -> void: super(d_, c_); up = up_; id = "roll"; place(Upper.D.frames.roll)
	func begin() -> void: t = 0.
	func step(dt: float) -> void: t += dt
	func ends() -> void: pass
	func idle(_dt: float, _far: float) -> void: pass
	func hit() -> void:
		if up.all_at(2):
			var on: bool = not d.game.me().halo; d.game.me().crown(on, on); d.game.did("hat", 2 if on else 0, 0); Sfx.play("glory" if on else "click", null, .7)
		else: Sfx.play("nope", null, .5); d.game.hud.say("When every lamp is lit there's something in it for you")
	func eye() -> Transform3D: return _look(at(0, -.3, 2.05), at(0, 1.9, 2.25))
	func paint(on: CanvasItem, hud: Hud) -> void:
		var S: Vector2 = hud.view.size; _head(on, hud, "The Roll", "%d lamps of 15" % range(5).reduce(func(n, i): return n + up.lamp(i) + 1, 0), "{hit} %s   {use} Leave" % ("The halo" if up.all_at(2) else "Anything for me"))
		Px.panel(on, Rect2(S.x / 2. - 150, S.y - 104, 300, 72), Look.ink(), hud.c("gold", 2))
		for i in 5:
			var y := S.y - 98. + i * 13; var b: int = up.best.get(Upper.ROWS[i], 0); var m: Array = up.stalls[["plate", "wheels", "fish", "babel", "flood0"][i]].medals(); var k: int = up.lamp(i); Px.write(on, Vector2(S.x / 2. - 144, y), Upper.TITLES[i], hud.c("pale", 2)); Px.write(on, Vector2(S.x / 2. + 34, y), str(b) if b else "-", hud.c("gold", 2), 1, 2); Px.write(on, Vector2(S.x / 2. + 44, y), "%s at %d" % [Stall.LAMPS[k + 1], m[k + 1]] if k < 2 else "Kept", hud.c(["pale", "teal", "gold", "gold"][k + 1], 1 if k < 2 else 2))

# The Flood, all four lanes of it --------------------------------------------------------------------------------------------------------

func sea_heard(peer_lane: int, n: int) -> void:
	var l: Dictionary = race.lanes[peer_lane & 3]
	if peer_lane & 4:   # somebody has sat down, and says when it begins. The earliest that's said counts
		var at_ := n / 20.; var mine := _me(); var now := Net.now()
		if not race.real or race.closed or now > race.t0 + Flood.Race.LONG or now < race.t0 and at_ < race.t0:
			race.start(at_, true); if mine >= 0: stalls["flood%d" % mine]._in = true
		return
	if peer_lane & 8: l.p = 1.; l.done = (n & 0xffffff) / 1000.; l.doves = n >> 24 & 7; race.noise.append(["ararat", peer_lane & 3, race.place(peer_lane & 3)]); return
	l.p = maxf(l.p, (n & 1023) / 1023.); l.seen = Net.now(); l.aim = Vector2((n >> 10 & 127) / 63. - 1., (n >> 17 & 127) / 63. - 1.); l.doves = n >> 24 & 7
func _me() -> int: var c: int = deacon.playing; return int(Deacon.D.cabs[c].id.right(1)) if c >= 0 and Deacon.D.cabs[c].id.begins_with("flood") else -1
func _sea(dt: float, loud: float) -> void:
	var t := Net.now() - race.t0; race.humans = 0; var k := 0
	for i in 4:
		var l: Dictionary = race.lanes[i]; var c := deacon.index("flood%d" % i); l.who = 1 if deacon.playing == c else 2 if deacon.taken.has(c) else 0; race.humans += int(l.who > 0)
	if race.humans == 0 and (race.closed and t > Flood.Race.LONG + 6. or t > Flood.Race.LONG + 6. or t < -20.): race.start(Net.now() + 2.); t = -2.
	for i in 4:
		var l: Dictionary = race.lanes[i]
		if l.who == 0: race.rival(i, k if k < 3 else i % 3, t); race.pour(i, t, dt)
		if l.who == 2: l.wet = 1. if race.going(t) and l.aim.distance_to(race.whale(t)) < race.mouth(l) else 0.
		for q in 3: _bits["Rival%d%d" % [q, i]].visible = l.who == 0 and q == (k if k < 3 else i % 3)
		k += int(l.who == 0); _lane(i, l, t, dt, loud)
	race.close(t)
	for e in race.noise:
		var f: Stall = stalls.flood0; var mine: bool = e.size() > 1 and e[1] == _me()
		match e[0]:
			"dove": Sfx.play("flutter", f.at(Flood.LX[e[1]], 4., 2.2), .8 * loud); if mine: stalls["flood%d" % e[1]].say("An olive leaf", "+15, and up you go"); Sfx.play("ski_ring", null, .6)
			"ararat": Sfx.play("horn", f.at(Flood.LX[e[1]], 4., 4.), .5 * loud, 1.3); Fx.papers(game, f.at(Flood.LX[e[1]], 3.8, 4.2), Vector3.UP * 2., 8, 4, "glow2:2", 1.4); if mine: stalls["flood%d" % e[1]].say(["First to Ararat", "Second", "Third", "Aground"][e[2]]); game.shake(.2)
	race.noise.clear()
func _lane(i: int, l: Dictionary, t: float, dt: float, loud: float) -> void:
	var f: Stall = stalls.flood0; var x: float = Flood.LX[i]; var w := race.whale(t); var wide: float = race.mouth(l) / Flood.Race.R; var q: Node3D = _bits["Whale%d" % i]; f.put(q, Stall.v(x + w.x, Flood.FOR, Flood.MID_ + w.y), Basis(Vector3.BACK, .12 * sin(t * 3.)), wide * (1. + .06 * sin(t * 20.) * l.wet)); q.scale.y *= .55 if race.winks(t) else 1.
	var ark: float = lerpf(2.62, 4.34, l.p) + .02 * sin(t * 2. + i); f.put(_bits["Ark%d" % i], Stall.v(x - .3, 4.18, ark), Basis(Vector3.BACK, .07 * sin(t * 1.6 + i))); var m: Node3D = _bits["Mill%d" % i]; var spin: float = m.get_meta("spin", 0.) + l.wet * dt * 7.; m.set_meta("spin", spin); f.put(m, Stall.v(x + .5, 4.18, 2.34), Basis(Vector3.BACK, -spin))
	for k in 4:   # the beasts wait on their ledges until the ark comes by
		var b: Node3D = _bits["Beast%d%d" % [k, i]]; var in_: bool = l.p > (k + .35) * .25; var a: float = move_toward(b.get_meta("in", 0.), 1. if in_ else 0., dt * 2.2); b.set_meta("in", a); var home := Stall.v(x + .44, 4.22, 2.65 + k * .46); var seat := Stall.v(x - .3 + (k - 1.5) * .1, 4.08, ark + .1); f.put(b, home.lerp(seat, a) + Vector3(0, sin(a * PI) * .3, 0), Basis(), lerpf(1., .55, a))
	var g := Stall.v(x, .85, 1.22); var goal := Stall.v(x + l.aim.x, Flood.FOR - .05, Flood.MID_ + l.aim.y); var dir := (goal - g).normalized(); var gun: Node3D = _bits["Gun%d" % i]; f.put(gun, g, Basis.looking_at(dir + Vector3(0, .12, 0), Vector3.UP)); var on: bool = race.going(t) and l.p < 1.
	if l.who == 0: var c := i; for r in 3: f.put(_bits["Rival%d%d" % [r, c]], Stall.v(x, .28, 0), Basis(Vector3.BACK, .06 * sin(t * 2.4 + i * 2.)))
	var n := 14 if on else 0; _water[i].visible_instance_count = n; var from := g + dir * .4; var last := from
	for d_ in n:
		var u := (d_ + 1.) / n; var p := from.lerp(goal, u) + Vector3(0, sin(u * PI) * .22, 0); var r := .03 + .035 * u + .012 * sin(t * 30. - u * 22.); _water[i].set_instance_transform(d_, Transform3D(Basis(Quaternion(Vector3.UP, (p - last).normalized())).scaled_local(Vector3(r, p.distance_to(last) * 1.08, r)), (p + last) / 2.)); last = p
	if on and l.who == 1:
		Sfx.hum("loop_jet", f.at(x, 2.5, 1.6), .35, .9 + .25 * l.wet + .3 * l.p); if l.wet > 0. and _rng.randf() < .25: Fx.burst(game, f.root.global_transform * goal, "glow2:2", 2, 1.4, .05)
	elif on and loud > .1: Sfx.hum("loop_air", f.at(0, 3., 1.6), .06 * loud)
	var b := race.dove(t); var o: Node3D = _bits["Dove%d" % i]; o.visible = b != Vector2.INF and not race.nth(t) in l.had and race.going(t); if o.visible: var way := 1. if race.dove(t + .02).x > b.x else -1.; f.put(o, Stall.v(x + b.x, Flood.FOR - .2, Flood.MID_ + b.y), Basis(Vector3.UP, 0. if way > 0. else PI) * Basis(Vector3.RIGHT, .3 * sin(t * 22.)), 1.25)

func _process(dt: float) -> void:
	if game.phase == game.MENU: _prized = false
	var eye: Vector3 = game.camera.global_position; var h: Hero = game.me(); var near_: bool = Deacon.inside(eye, 14.) and not deacon.arena.wood.here; model.visible = near_
	for s in stalls.values(): s.root.visible = near_
	if not near_ or h == null: return
	var here := inside(eye) or inside(h.position); if inside(h.position) != _here: _here = not _here; game._tune()
	if _here: deacon._once("upper", "Five games. Somebody has been at every one of them with a wrench")
	if _here and Arena.under_local(h.position).distance_to(Vector2(-87.4, 80.)) < 2.: deacon._once("kitchen", "There's a door to the kitchen on this side too. You have begun to doubt the kitchen")
	var p := Arena.under_local(h.position); var door := Vector2(Deacon.D.door[0], Deacon.D.door[2])
	if not here and p.distance_to(door) > 7.: return
	for k in stalls:
		var s: Stall = stalls[k]; if s == deacon.on: continue
		var c: Dictionary = s.c; s.idle(dt, Vector2(c.at[0], c.at[1]).distance_to(p))
	var on := _me() >= 0; _sea(minf(dt, .05), 1. if on else .2 if p.distance_to(Vector2(-87.4, 85.4)) < 6. else 0.)
