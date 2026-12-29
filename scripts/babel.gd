class_name Babel
extends Stall
## BABEL: a tower. One button lets the block go. What hangs over is cut off, so a mistake is something you have to go on living on; three in a row dead right and some of it grows back.
## Every five storeys the way the block comes is a little different, and from the eleventh on nobody can read what the machine says any more. By then nobody needs to: it's still the one button.

class Sim:
	const TOP := 24; const FULL := .8; const HIGH := .125; const NEAR := .035; const REACH := 1.
	var rng := RandomNumberGenerator.new()
	var t := 0.; var blocks := []; var at_ := Vector2.ZERO; var size := Vector2(FULL, FULL); var going := 0.; var axis := 0; var side := -1.; var pos := 0.; var how := "ready"; var clock := .6; var score := 0; var run := 0; var dead := 0; var grace := true; var noise := []; var bits := []; var grown := 0; var lapse := 0.
	func _init() -> void: rng.randomize()
	func storey() -> int: return blocks.size() + 1
	func part_() -> int: return mini(4, blocks.size() / 5)
	func speed() -> float: return [1.05, 1.3, 1.5, 1.55, 1.7][part_()] + .03 * (blocks.size() % 5)
	## How far along its way the block is, -1 to 1. Straight across at first; then it swings; then it stops in the middle to think, always in the same place; then the tower sways as well.
	func path(g: float) -> float:
		var p := part_()
		if p == 0 or p == 4: return 1. - absf(fposmod(g, 4.) - 2.)
		if p == 1 or p == 3: return -cos(g * PI / 2.)
		var q := fposmod(g, 5.); var u := q if q < 2.5 else 5. - q; return -1. + (u if u < .62 else .62 if u < 1.12 else u - .5)
	func lean() -> float: return .1 * sin(t * 1.1) if part_() == 3 else 0.
	func over() -> bool: return how == "over"
	func step(dt: float) -> void:
		t += dt; clock -= dt
		for b in bits: b.v.y -= 9.8 * dt; b.p += b.v * dt; b.r += b.w * dt
		bits = bits.filter(func(b): return b.p.y > -4.)
		match how:
			"ready":
				if clock <= 0.: how = "go"; going = 0.
			"go": going += dt * speed() / REACH; pos = path(going) * REACH * -side
			"done":
				if clock <= 0.: how = "over"
	func drop() -> bool:
		if how != "go" or going < .12: return false
		var goal := at_[axis] + (lean() if axis == 0 else 0.); var off := pos - goal; var wide := size[axis]
		if absf(off) >= wide:
			bits.append({p = Vector3(pos if axis == 0 else at_.x, blocks.size() * HIGH, pos if axis else at_.y), s = Vector3(size.x, HIGH, size.y), v = Vector3(0, 0, 0), r = 0., w = signf(off) * 3., ax = axis, k = blocks.size()}); run = 0
			if grace: grace = false; how = "ready"; clock = .7; noise.append(["grace"])
			else: how = "done"; clock = 1.5; noise.append(["fall"])
			return true
		if absf(off) <= NEAR:
			run += 1; dead += 1; var more := 10 + mini(run, 5) * 4; score += more; if run >= 3 and (size.x < FULL or size.y < FULL): size = (size + Vector2(.06, .06)).min(Vector2(FULL, FULL)); grown += 1; noise.append(["grow"])
			noise.append(["right", run, more])
		else:
			run = 0; score += 10; var cut := absf(off); size[axis] = wide - cut; at_[axis] += off / 2.; var c := at_[axis] + signf(off) * wide / 2.; var s := Vector3(size.x, HIGH, size.y); s[0 if axis == 0 else 2] = cut
			bits.append({p = Vector3(c if axis == 0 else at_.x, blocks.size() * HIGH, c if axis else at_.y), s = s, v = Vector3(signf(off) * .7 if axis == 0 else 0., .4, signf(off) * .7 if axis else 0.), r = 0., w = signf(off) * 5., ax = axis, k = blocks.size()}); noise.append(["cut", cut / FULL])
		blocks.append([at_, size]); axis = 1 - axis; side = -side if axis == 0 else side; how = "ready"; clock = .22
		if blocks.size() >= TOP: score += 100; how = "done"; clock = 5.; noise.append(["heaven"])
		elif blocks.size() % 5 == 0: clock = .8; noise.append(["part", part_()])
		return true
	var _off := 0.; var _new := true
	func by_itself(skill: float, dt: float) -> void:
		if how != "go": _new = true
		elif _new: _new = false; _off = rng.randfn(0., lerpf(.09, .02, skill))
		if how == "go" and going > .5:   # when it will be there, as well as whoever this is can tell
			var g := going + (dt - _off) * speed() / REACH; var soon := path(g) * REACH * -side; var was := path(g - dt * speed() / REACH) * REACH * -side; var goal := at_[axis] + (lean() * skill if axis == 0 else 0.); if (soon - goal) * (was - goal) <= 0.: drop()
		step(dt)

const BY := 2.1; const BZ := .62
const GUILDS := ["sand", "brick", "teal", "coral", "slate", "gold", "plum", "marble", "wood", "pink"]
const TALK := ["Brick", "Pendulum", "It stops to think", "The wind gets up", "Hold your nerve"]
var sim := Sim.new()
var _blocks := []
var _now: MeshInstance3D
var _bits := []
var _high := 0.
var _hop := 0.
var _told := []
func _init(d_: Deacon, c_: Dictionary, up_: Upper) -> void:
	super(d_, c_); up = up_; id = "babel"; place(Upper.D.frames.babel); for n in ["Jib", "Sling", "Mason_0", "Mason_1", "Mason_2", "Hand"]: part(n)
	for i in Sim.TOP: _blocks.append(shape(box(Vector3.ONE), GUILDS[i * 7 % 10]))
	_now = shape(box(Vector3.ONE), "sand"); for i in 8: _bits.append(shape(box(Vector3.ONE), "sand"))
func goal() -> String: return "Let it go when it's over the last one"
## From the eleventh storey on, what the machine says is in some other tongue. The keys stay as they are.
func tongue(s: String) -> String:
	if sim.blocks.size() < 10 or sim.blocks.size() >= Sim.TOP or over: return s
	var o := ""; var n := sim.blocks.size() / 3
	for i in s.length(): var c := s[i].to_upper(); o += c if not (c >= "A" and c <= "Z") else "BDKLMNRSTVZ"[(c.unicode_at(0) * 7 + n * 5) % 11] if not c in "AEIOU" else "AEIOU"[("AEIOU".find(c) + n) % 5]
	return o
func keys() -> String: return "{hit} %s   {use} %s" % [tongue("Let it go"), tongue("Leave")]
func weigh() -> float: return .7
func medals() -> Array: return [160, 270, 430]
func fresh() -> void: sim = Sim.new()
func total() -> int: return sim.score
func left() -> String: return tongue("Storey %d" % mini(sim.storey(), Sim.TOP))
func finished() -> bool: return sim.over()
func last_words() -> String: return "All %d. It has been noticed" % Sim.TOP if sim.blocks.size() >= Sim.TOP else "%d storeys, %d of them dead right" % [sim.blocks.size(), sim.dead]
func play(dt: float) -> void: sim.step(dt)
func hit() -> void: if not over and t > .5: sim.drop()
func by_itself(dt: float) -> void: sim.by_itself(.82, dt)
func _sway(i: int) -> float: var f := float(i) / Sim.TOP; return sim.lean() * f * f * 1.5 if sim.part_() == 3 else 0.
func show_(dt: float) -> void:
	var n := sim.blocks.size(); _high = lerpf(_high, n * Sim.HIGH, 1. - exp(-dt * 5.)); _hop = maxf(0., _hop - dt); var done := sim.how in ["done", "over"] and n >= Sim.TOP; var gone := 0. if not done else 9. if sim.how == "over" else clampf(3.2 - sim.clock, 0., 9.)
	for i in Sim.TOP:
		var q: MeshInstance3D = _blocks[i]; q.visible = i < n; if not q.visible: continue
		var b: Array = sim.blocks[i]; var lift := .0; var out := Vector3.ZERO; if gone > 0.: var f := maxf(0., gone - (Sim.TOP - i) * .03); out = Vector3(sin(i * 2.4), .4 - f * 2.2, cos(i * 2.4)) * f * 1.6
		var top: float = sim.lean() if i == n - 1 and sim.part_() == 3 else _sway(i); q.transform = Transform3D(Basis(Vector3.UP, out.x * .6).scaled_local(Vector3(b[1].x, Sim.HIGH - .006, b[1].y)), Vector3(b[0].x + top, BZ + (i + .5) * Sim.HIGH + lift, -BY + b[0].y) + out)
	_now.visible = sim.how in ["go", "ready"] and n < Sim.TOP; var p := Vector3(sim.at_.x, BZ + (n + .5) * Sim.HIGH + (.0 if sim.how == "go" else .3), -BY + sim.at_.y); var where: float = sim.pos if sim.how == "go" else -Sim.REACH * -sim.side
	if sim.axis == 0: p.x = where
	else: p.z = -BY + where
	_now.transform = Transform3D(Basis().scaled(Vector3(sim.size.x, Sim.HIGH - .006, sim.size.y)), p); _now.material_override = Look.world(GUILDS[n * 7 % 10]); put(_parts.Sling, p + Vector3(0, .06, 0)); _parts.Sling.visible = _now.visible; put(_parts.Jib, v(0, BY, BZ + _high + .85), Basis(Vector3.UP, .04 * sin(sim.t * .8)))
	for i in 8:
		var q: MeshInstance3D = _bits[i]; q.visible = i < sim.bits.size(); if not q.visible: continue
		var b: Dictionary = sim.bits[i]; q.material_override = Look.world(GUILDS[b.k * 7 % 10]); q.transform = Transform3D(Basis(Vector3.BACK if b.ax == 0 else Vector3.RIGHT, -b.r if b.ax == 0 else b.r).scaled_local(b.s), Vector3(b.p.x, BZ + b.p.y + Sim.HIGH / 2., -BY + b.p.z))
	for i in 3: var a := [-1.25, .95, 1.15][i] as float; put(_parts["Mason_%d" % i], v(a, [1.3, 1.05, 2.9][i], .2) + Vector3(0, absf(sin(_hop * 9. + i)) * .16 * float(_hop > 0.), 0), Basis(Vector3.UP, .5 * a + .2 * sin(sim.t + i)))
	var h := smoothstep(5., 3.4, sim.clock) if done else 0.; put(_parts.Hand, v(0, BY, lerpf(5.7, BZ + Sim.TOP * Sim.HIGH + .34, h) + (.06 * absf(sin(sim.t * 9.)) if h > .9 and sim.clock > 3.2 else 0.) + maxf(0., gone - .6) * 1.2)); _parts.Hand.visible = done and sim.how == "done"
	for e in sim.noise:
		match e[0]:
			"right": hear("brick", .7, .9); hear("chime", .8, pow(2., [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24][mini(e[1] - 1, 10)] / 12.) * .75, Vector3.INF, true); fizz(root.global_transform * Vector3(sim.at_.x, BZ + n * Sim.HIGH, -BY + sim.at_.y), "gold:2", 8, 2.6, .06); _hop = .7; say("Dead right" if e[1] < 3 else "%d in a row" % e[1], "+%d" % e[2])
			"cut": hear("brick", .8, .75); hear("crack", .5, 1.2); shake(.06 + e[1] * .4)
			"grow": hear("roo_gift", .4, 1.2); say("%d in a row" % sim.run, "It grows back")
			"grace": hear("crack", .9, .8); shake(.3); say("Somebody dropped it", "That one's forgiven. There's only the one")
			"fall": hear("slam", .9); hear("crack", .9, .6); shake(.5); say("That was the tower")
			"part": hear("organ", .5, .8 + .1 * e[1]); say(tongue(TALK[e[1]]), "", 1)
			"heaven": hear("glory", 1.); shake(.3); say("Heaven", "+100")
	sim.noise.clear()
	if done and gone > 0. and gone < .1 and not demo: hear("thunder", 1.); shake(.8)
func eye() -> Transform3D: var k := minf(_high, 2.6); return _look(at(-1.45, -.55, BZ + 1.8 + k), at(0., BY, BZ + .12 + _high * .98))
func wide() -> float: return 50.
func more(on: CanvasItem, hud: Hud, S: Vector2) -> void: if sim.grace and sim.blocks.size() < Sim.TOP and sim.how != "over": Px.write(on, Vector2(S.x / 2., S.y - 36), tongue("One mistake is free"), hud.c("pale", 1), 1, 1, Look.ink())
