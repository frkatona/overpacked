class_name Wheels
extends Stall
## A WHEEL IN A WHEEL: hoops. Four baskets hang on a great wheel, and to begin with nothing moves. Every four you make, something else does: the wheel, the one inside it, the whole of it from side to side.
## So the machine is never harder than whoever plays it has shown they can manage. A throw takes as long as it takes, always the same, and what there is to learn is where the basket will be by then.

class Sim:
	const LONG := 45.; const FLIGHT := .55; const R := .19; const EYE := .14; const BALL := .085; const R1 := 1.12; const R2 := .5; const G := 9.
	var rng := RandomNumberGenerator.new()
	var t := 0.; var left := LONG; var score := 0; var made := 0; var thrown := 0; var streak := 0; var best := 0; var a := PI / 4.; var b := .3; var sway := 0.; var phase := 0.; var speed := 0.; var inner := 0.; var wag := 0.; var wait := 0.; var balls := []; var noise := []; var eyes := 0
	func stage() -> int: return mini(3, made / 4)
	func fire() -> bool: return streak >= 3
	func late() -> bool: return left < 10.
	## Every basket: where it is, how wide, what it's worth, and how fast it goes. Or where it will be, so much later.
	func hoops(on := 0.) -> Array:
		var out := []; var s := sin(phase + on * 1.5) * .42 * wag; var q := a + speed * on; var i_ := b - inner * on
		for i in 4: var c := q + i * PI / 2.; out.append([Vector2(s + cos(c) * R1, sin(c) * R1), R, 10])
		for i in 2: var c := i_ + i * PI; out.append([Vector2(s + cos(c) * R2, sin(c) * R2), EYE, 20 if inner > .1 else 0])
		return out
	func throw(to: Vector2) -> bool:
		if wait > 0. or left <= 0.: return false
		wait = .36; thrown += 1; balls.append({t = 0., p = to, to = to, v = Vector2(to.x * .25, -2.1), how = "air", near = false}); noise.append(["throw"]); return true
	func over() -> bool: return left <= 0. and balls.is_empty()
	func step(dt: float) -> void:
		t += dt; left = maxf(0., left - dt); wait -= dt; var n := stage(); var more := minf(1.1, .1 * maxi(0, made / 4 - 3)); speed = move_toward(speed, [0., .55, .75, .85][n] + more, dt * .5); inner = move_toward(inner, 1.1 + more if n >= 2 else 0., dt * .6); wag = move_toward(wag, 1. if n >= 3 else 0., dt * .5); a += speed * dt; b -= inner * dt; phase += dt * 1.5
		var now := hoops()
		for q in balls:
			q.t += dt
			if q.how == "in" and q.t > .3: q.how = "gone"
			if q.how == "air" and q.t >= FLIGHT: q.how = "drop"
			elif q.how == "drop":
				var was: Vector2 = q.p; q.v.y -= G * dt; q.p += q.v * dt
				for h in now:
					if h[2] == 0: continue
					var c: Vector2 = h[0]
					if was.y >= c.y and q.p.y < c.y and absf(q.p.x - c.x) < h[1] - .02: _in(q, h); break
					for o in [-1, 1]:
						var e: Vector2 = c + Vector2(o * h[1], 0); var u: Vector2 = q.p - e; var l := u.length()
						if l < BALL and l > .001 and q.v.dot(u) < 0.: u /= l; q.p = e + u * BALL; q.v = q.v.bounce(u) * .55 + Vector2(-o * .12, .25); q.near = true; noise.append(["rim", q.p])
				if q.p.y < -1.95: q.how = "gone"; streak = 0; noise.append(["miss", q.near])
		balls = balls.filter(func(q): return q.how != "gone")
	func _in(q: Dictionary, h: Array) -> void: var was := stage(); q.how = "in"; q.t = 0.; q.hoop = h; made += 1; streak += 1; best = maxi(best, streak); eyes += int(h[2] == 20); var n: int = h[2] * (2 if streak > 3 else 1) * (2 if late() else 1); score += n; noise.append(["in", h[0], n, streak, h[2] == 20, stage() > was])
	var _think := 0.; var aim := Vector2.ZERO; var _goal := Vector2.ZERO
	func by_itself(skill: float, dt: float) -> void:
		_think -= dt
		if _think <= 0.:
			_think = lerpf(.95, .42, skill) * rng.randf_range(.85, 1.2); var all_ := hoops((FLIGHT + .12) * clampf(skill * 1.6, 0., 1.)); var pick: Array = all_[rng.randi() % 4]
			for h in all_: if h[2] and h[1] < R and rng.randf() < (skill - .55) * 1.1: pick = h
			var off := lerpf(.2, .045, skill); aim = pick[0] + Vector2(rng.randfn(0., off), .12 + absf(rng.randfn(0., off * .6))); throw(aim)

const D0 := 3.5; const HI := 2.75
var sim := Sim.new()
var aim := Vector2(-.8, .95)
var _balls := []
func _init(d_: Deacon, c_: Dictionary, up_: Upper) -> void:
	super(d_, c_); up = up_; id = "wheels"; place(Upper.D.frames.wheels); for n in ["WOuter", "WInner", "WHub"]: part(n)
	for i in 4: part("Hoop", "h%d" % i)
	for i in 2: part("EyeHoop", "e%d" % i); part("EyeLid", "l%d" % i)
	for n in ["Hoop", "EyeHoop", "EyeLid"]: up.model.find_child(n, true, false).visible = false
	for i in 8: _balls.append(shape(ball(.095, 12), "bad"))
func goal() -> String: return "Throw where the basket will be. It goes in from above"
func keys() -> String: return "{move} Aim   {hit} Throw   {use} Leave"
func medals() -> Array: return [230, 880, 1600]
func fresh() -> void: sim = Sim.new(); aim = Vector2(-.8, .95)
func total() -> int: return sim.score
func left() -> String: return "%d" % ceili(sim.left)
func finished() -> bool: return sim.over()
func last_words() -> String: return "%d of %d. The best run was %d" % [sim.made, sim.thrown, sim.best]
func play(dt: float) -> void:
	aim = steer(aim, Vector2(1.62, 1.55), 2.3, dt); if held() and t > .5: hit()
	sim.step(dt)
func hit() -> void: if not over and sim.throw(aim): Hands.buzz(.1, .2, .05)
func by_itself(dt: float) -> void: sim.by_itself(.8, dt); aim = aim.lerp(sim.aim, 1. - exp(-dt * 8.)); sim.step(dt)
func show_(_dt: float) -> void:
	var s := sin(sim.phase) * .42 * sim.wag; var all_ := sim.hoops(); put(_parts.WOuter, v(s, D0 + .24, HI), Basis(Vector3.BACK, sim.a - PI / 4.)); put(_parts.WInner, v(s, D0 + .1, HI), Basis(Vector3.BACK, sim.b)); put(_parts.WHub, v(s, D0 + .12, HI), Basis(Vector3.UP, sim.stage() * PI / 2. + sin(sim.t * 1.1) * .2))
	for i in 4: put(_parts["h%d" % i], v(all_[i][0].x, D0, HI + all_[i][0].y))
	for i in 2: var p := v(all_[4 + i][0].x, D0 - .06, HI + all_[4 + i][0].y); put(_parts["e%d" % i], p); put(_parts["l%d" % i], p); _parts["l%d" % i].visible = sim.inner < .1 or fmod(sim.t + i, 3.4) < .12
	for i in 8:
		var m: MeshInstance3D = _balls[i]; m.visible = i < sim.balls.size(); if not m.visible: continue
		var q: Dictionary = sim.balls[i]; var p: Vector2 = q.p; var deep := D0
		if q.how == "air": var f: float = q.t / Sim.FLIGHT; p = Vector2(q.to.x * f, lerpf(-1.35, q.to.y, f) + 4. * .62 * f * (1. - f)); deep = lerpf(.35, D0, f)
		elif q.how == "in": p = Vector2(q.hoop[0].x, q.hoop[0].y - q.t * 1.6)
		m.position = v(p.x, deep, HI + p.y); m.rotation = Vector3(-q.t * 9., 0, 0); m.material_override = Look.world("glow" if sim.fire() else "bad"); if sim.fire() and q.how == "air" and not demo and randf() < .4: fizz(m.global_position, "bad:2", 1, .6, .09)
	for e in sim.noise:
		match e[0]:
			"throw": hear("whoosh", .16, 2.2)
			"rim": hear("rim", .5, 1., at(e[1].x, D0, HI + e[1].y))
			"miss": hear("ski_drop", .3, .8); if e[1] and told > 2.5: say("In and out", "", 1)
			"in":
				var p := at(e[1].x, D0, HI + e[1].y); hear("swish", .8, 1., p); hear("ski_ding", .5, 1. + .07 * mini(e[3], 10), p); fizz(p, "gold:2" if not e[4] else "glow2:2", 7, 2.6, .06); shake(.05)
				if not demo: Fx.number(d.game, p, "+%d" % e[2], "gold" if e[2] < 40 else "bad", 1)
				if e[5]: hear("ratchet", .8); say(["", "The wheel turns", "And the wheel within it", "And the spirit was in the wheels"][sim.stage()], "", 1)
				elif e[3] == 3: say("Alight", "Twice as good, until you miss"); hear("roo_gift", .5)
	sim.noise.clear()
func eye() -> Transform3D: return _look(at(aim.x * .12, -.75, 2.05), at(aim.x * .1, D0, 2.68))
func wide() -> float: return 52.
func more(on: CanvasItem, hud: Hud, S: Vector2) -> void:
	if not over: cross(on, at(aim.x, D0, HI + aim.y), hud.c("bad" if sim.fire() else "pale", 2))
	if sim.late() and sim.left > 0.: Px.write(on, Vector2(S.x / 2., S.y - 36), "The last ten seconds count double", hud.c("bad", 2), 1, 1, Look.ink())
	elif sim.fire(): Px.write(on, Vector2(S.x / 2., S.y - 36), "Alight  %d" % sim.streak, hud.c("bad", 2), 1, 1, Look.ink())
