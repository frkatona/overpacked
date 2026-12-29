class_name Fishers
extends Stall
## FISHERS OF MEN: a fishing game. Hold to wind in, and let go while they pull. What you land you may keep, or put back on the hook, for whatever eats that; three or four times the worth each time, and all of it gone if the
## line breaks. A clerk takes a worm, a salesman takes a clerk, an alderman takes a salesman, and one thing down there takes aldermen.

const NAMES := ["A clerk", "A salesman", "An alderman", "Leviathan"]
class Sim:
	const LONG := 75.; const W := 1.15; const DEEP := 1.5; const LINES := 3; const WORTH := [10, 30, 120, 500]
	const REEL := [.6, .44, .34, .27]       # how fast each comes up while it's quiet
	const PULL := [1.1, 1.7, 2.2, 2.6]       # and how hard it pulls when it isn't
	const WARN := [.5, .4, .33, .28]        # how long it shows that it's going to
	const CALM := [1.7, 1.5, 1.3, 1.15]; const RUN := [.55, .75, .95, 1.1]
	var rng := RandomNumberGenerator.new()
	var t := 0.; var left := LONG; var lines := LINES; var score := 0; var how := "ready"; var x := 0.; var hook := Vector2.ZERO; var bait := 0; var stake := 0; var fish := []; var on := -1; var pull := 0.; var mood := "calm"; var clock := 0.; var slack := 0.; var noise := []; var wind := 0.; var landed := [0, 0, 0, 0]; var lost := 0; var runs := 0; var choice := 0.; var armed := false   # the press that lets the line down isn't the one that winds it in
	func _init() -> void:
		rng.randomize()
		for k in 4: for i in [4, 3, 2, 1][k]: fish.append({k = k, x = rng.randf_range(-W, W), y = [.42, .75, 1.05, 1.32][k] + rng.randf_range(-.12, .12), y0 = 0., way = 1. if rng.randf() < .5 else -1., v = [.3, .34, .26, .2][k] * rng.randf_range(.8, 1.2), out = 0., s = rng.randf() * 9.})
		for f in fish: f.y0 = f.y
	func over() -> bool: return how == "over"
	## Which side the mouth is.
	static func mouth(f: Dictionary) -> Vector2: return Vector2(f.x + f.way * [.13, .17, .26, .42][f.k], f.y)
	func step(dt: float, want: float, down: bool, pressed: bool) -> void:
		t += dt; wind = 0.; if how != "over": left = maxf(0., left - dt)
		for i in fish.size():
			var f: Dictionary = fish[i]; f.out -= dt; if i == on: continue
			var goal := hook; var keen: bool = how == "sink" and f.k == bait and f.out <= 0. and absf(f.y - hook.y) < .3 and absf(f.x - hook.x) < .55
			if keen: f.way = signf(goal.x - f.x) if absf(goal.x - f.x) > .1 else f.way; f.y = move_toward(f.y, goal.y, dt * .3)
			else: f.y = move_toward(f.y, f.y0 + .05 * sin(t * 1.3 + f.s), dt * .25)
			f.x += f.way * f.v * dt * (1.5 if keen else 1.); if absf(f.x) > W + .5 and f.x * f.way > 0.: f.way = -f.way; f.y0 = clampf(f.y0 + rng.randf_range(-.1, .1), .3, DEEP - .12)
			if keen and mouth(f).distance_to(hook) < .11: on = i; how = "fight"; runs = 0; pull = .35; mood = "calm"; clock = CALM[f.k] * .8; slack = 0.; noise.append(["bite", f.k])
		match how:
			"ready":
				x = clampf(x + want * dt * 1.2, -W, W); hook = Vector2(x, 0.)
				if left <= 0.: _keep_it(); how = "over"
				elif pressed: how = "sink"; armed = false; noise.append(["cast"])
			"sink":
				armed = armed or not down; down = down and armed
				hook.x = clampf(hook.x + want * dt * .75, -W, W); x = move_toward(x, hook.x, dt * .6); hook.y = clampf(hook.y + (-.95 if down and hook.y > .05 else .62) * dt, 0., DEEP); wind = -.6 if down else .5; clock -= dt
				if hook.y <= .02 and down: how = "ready"
				if left <= 0.: _keep_it(); how = "over"
			"fight": _fight(dt, down)
			"landed":
				clock -= dt; choice = move_toward(choice, signf(want) if absf(want) > .4 else 0., dt * 3.6)
				if choice <= -1. or clock <= 0. or left <= 0.: _keep_it(); how = "ready"
				elif choice >= 1.: bait += 1; how = "ready"; noise.append(["bait", bait])
	func _fight(dt: float, down: bool) -> void:
		var f: Dictionary = fish[on]; var k: int = f.k; clock -= dt
		if clock <= 0.:
			match mood:
				"calm": mood = "warn"; clock = WARN[k]; noise.append(["warn", k])
				"warn": mood = "run"; clock = RUN[k] * rng.randf_range(.8, 1.2) * pow(.84, runs); runs += 1   # it tires, so that no fight goes on for ever
				"run": mood = "calm"; clock = CALM[k] * rng.randf_range(.75, 1.25)
		var hard: float = 1. if mood == "run" else 0.
		if down: pull += dt * lerpf(.3, PULL[k], hard); f.y -= dt * lerpf(REEL[k] * lerpf(.45, 1.5, pull), .08, hard); wind = -.8 - pull   # a tight line comes in faster
		else: pull -= dt * lerpf(1.1, .5, hard); f.y += dt * lerpf(.02, .2, hard); wind = .3 if hard else 0.
		slack = slack + dt if pull <= 0. else 0.; pull = clampf(pull, 0., 1.1); f.y = minf(f.y, DEEP); f.x = clampf(f.x + sin(t * 2.1 + f.s) * dt * (.2 + hard * .7), -W + .1, W - .1); hook = mouth(f); x = move_toward(x, hook.x, dt * .5)
		if pull >= 1.: _lose("snap")
		elif slack > 1.3: _lose("off")
		elif f.y <= .08: landed[k] += 1; stake = WORTH[k]; f.out = 2.5; f.y = f.y0; f.x = -f.way * (W + .45); on = -1; hook = Vector2(x, 0.); clock = 5.; choice = 0.; how = "landed"; noise.append(["landed", k]); if k == 3: _keep_it(); how = "ready"
	func _keep_it() -> void: if stake: score += stake; noise.append(["keep", stake, bait]); stake = 0; bait = 0
	func _lose(what: String) -> void: fish[on].out = 2.; on = -1; lines -= 1; lost += stake; noise.append([what, stake]); stake = 0; bait = 0; how = "over" if lines <= 0 or left <= 0. else "ready"; hook = Vector2(x, 0.); clock = 0.
	# Somebody else's hands: slower to see, and less sure when to stop, the less they know
	var _react := 0.; var _seen := "calm"; var _nerve := -1.; var _tap := 0.; var _held := false; var _slow := 1.; var _felt := 0.
	func by_itself(skill: float, dt: float) -> void:
		var want := 0.; var down := false; var press := false; _tap -= dt
		match how:
			"ready", "sink":
				var best := INF; var goal: Dictionary = {}
				for f in fish: if f.k == bait and f.out <= 0. and absf(f.x) < W: var far: float = absf(f.x + f.way * f.v * .8 - (x if how == "ready" else hook.x)) + absf(f.y - hook.y) * .4; if far < best: best = far; goal = f
				if not goal.is_empty(): var to: float = goal.x + goal.way * (f_lead(goal, skill)) - hook.x; want = clampf(to * 5., -1., 1.); press = how == "ready" and absf(to) < lerpf(.5, .2, skill) and _tap <= 0.; down = how == "sink" and hook.y > goal.y + lerpf(.25, .06, skill)
				if press: _tap = .8
			"fight":
				_react = _react + dt if mood != _seen else 0.
				if _react > lerpf(.42, .16, skill) * _slow: _seen = mood; _react = 0.; _slow = rng.randf_range(.7, 1.5)
				_felt = lerpf(_felt, pull, 1. - exp(-dt / (lerpf(.42, .13, skill) * .7)))   # nobody reads a dial the moment it moves
				if _felt > lerpf(.86, .84 - .04 * fish[on].k, skill): _held = false
				elif _felt < lerpf(.3, .64, skill): _held = true
				down = _held and (_seen == "calm" or _seen == "warn" and pull < .4 * skill)
			"landed": _nerve = rng.randf() if _nerve < 0. else _nerve; want = 1. if _nerve < [.85, .35 + .6 * skill, skill * 1.05, 0.][mini(bait, 3)] and left > 9. else -1.
		if how != "landed": _nerve = -1.
		if how != "fight": _seen = "calm"; _held = true; _felt = .35
		step(dt, want, down, press)
	func f_lead(f: Dictionary, skill: float) -> float: return f.v * clampf((f.y - hook.y) / .62, 0., 2.) * skill + [.13, .17, .26, .42][f.k]

const TOP := 2.42; const FACE := 1.75
var sim := Sim.new()
var _wound := 0.
var _line: MeshInstance3D
var _over := [0., 0., 0.]
var _press := false
func _init(d_: Deacon, c_: Dictionary, up_: Upper) -> void:
	super(d_, c_); up = up_; id = "fish"; place(Upper.D.frames.fish); for n in ["Needle", "Crank", "Boat", "Hook", "Wave_0", "Wave_1", "Wave_2"]: part(n)
	for i in sim.fish.size(): part("Fish_%d" % sim.fish[i].k, "f%d" % i)
	for i in 4: up.model.find_child("Fish_%d" % i, true, false).visible = false
	for i in 3: part("Fish_%d" % i, "bait%d" % i)
	_line = shape(box(Vector3(.012, 1., .012)), "pale")
func goal() -> String: return "Hold to wind in. Let go when they pull"
func keys() -> String: return "{move} Left keeps, right baits" if sim.how == "landed" else "{hit} Hold to wind in, let go when it pulls" if sim.how == "fight" else "{move} Where   {hit} Let the line down   {use} Leave" if sim.how == "ready" else "{move} Drift   {hit} Hold to come up   {use} Leave"
func weigh() -> float: return 1.35
func medals() -> Array: return [180, 740, 950]
func fresh() -> void: sim = Sim.new()
func total() -> int: return sim.score
func left() -> String: return "%d   %d line%s" % [ceili(sim.left), sim.lines, "" if sim.lines == 1 else "s"]
func finished() -> bool: return sim.over()
func last_words() -> String: return "%s%d got away with it" % ["You had him. " if sim.landed[3] else "", Sim.LINES - sim.lines]
func play(dt: float) -> void:
	var want: float = d.move.x; if d.by_mouse and absf(want) < .2: want = clampf((d.point.x * Sim.W - (sim.hook.x if sim.how == "sink" else sim.x)) * 6., -1., 1.) if sim.how in ["ready", "sink"] else d.point.x * 1.2 if sim.how == "landed" else 0.
	sim.step(dt, want, held() and t > .5, _press); _press = false
func hit() -> void: _press = t > .5
func by_itself(dt: float) -> void: sim.by_itself(.8, dt)
func show_(dt: float) -> void:
	_wound += sim.wind * dt * 7.; var bob := .02 * sin(sim.t * 2.); put(_parts.Boat, v(sim.x, 1.8, TOP + .1 + bob), Basis(Vector3.BACK, .05 * sin(sim.t * 1.7) - (.16 * sim.pull if sim.how == "fight" else 0.))); put(_parts.Crank, v(1.12, 1.36, 1.02), Basis(Vector3.BACK, _wound)); var shown := sim.pull if sim.how == "fight" else 0.
	put(_parts.Needle, v(0, 1.35, 2.84), Basis(Vector3.BACK, deg_to_rad(120. - 240. * minf(shown, 1.05)) + (.03 * sin(sim.t * 60.) if sim.mood == "run" and shown else 0.)))
	for i in 3: put(_parts["Wave_%d" % i], v(.09 * sin(sim.t * (.9 + i * .2) + i * 2.), [1.62, 1.95, 2.3][i], TOP + .02 + .03 * sin(sim.t * 1.3 + i)))
	var tip := v(sim.x, 1.68, TOP + .6 + bob); var end := v(sim.hook.x, FACE - .02, TOP - sim.hook.y - (0. if sim.how != "ready" else -.18)); var mid := (tip + end) / 2.; _line.transform = Transform3D(Basis(Quaternion(Vector3.UP, (tip - end).normalized())).scaled_local(Vector3(1, tip.distance_to(end), 1)), mid); _line.material_override = Look.world("bad" if sim.how == "fight" and (sim.mood != "calm" or sim.pull > .75) else "pale")
	put(_parts.Hook, end); _parts.Hook.visible = sim.bait == 0 and sim.how != "fight"
	for i in 3: var q: Node3D = _parts["bait%d" % i]; q.visible = sim.bait == i + 1 and sim.how in ["ready", "sink"] or sim.how == "landed" and sim.bait == i; put(q, end + Vector3(0, -.12, 0), Basis(Vector3.BACK, PI / 2. + .3 * sin(sim.t * 7.)))
	for i in sim.fish.size():
		var f: Dictionary = sim.fish[i]; var q: Node3D = _parts["f%d" % i]; q.visible = f.out <= 0.; var fighting := i == sim.on; var turn := Basis(Vector3.UP, 0. if f.way > 0. else PI) * Basis(Vector3.UP, .22 * sin(sim.t * (18. if fighting and sim.mood == "run" else 6.) + f.s))
		if fighting: turn = Basis(Vector3.BACK, (.7 if sim.mood != "run" else -.4) * f.way) * turn
		put(q, v(f.x + (.02 * sin(sim.t * 70.) if fighting and sim.mood == "warn" else 0.), FACE + (.0 if fighting or f.k == sim.bait else .3 + .1 * f.k), TOP - f.y), turn)
	if sim.wind < -1.: Sfx.hum("loop_reel", at(1.1, 1.4, 1.), .5 * _hush, .8 + sim.pull * .7)
	for e in sim.noise:
		match e[0]:
			"cast": hear("plop", .6)
			"bite": hear("ski_ding", .7, .8); hear("plop", .5, .7); say(NAMES[e[1]], "On the line"); Hands.buzz(.3, .5, .15) if not demo else null
			"warn": hear("ratchet", .7, 1.5)
			"landed": hear("splash", .8); hear("ski_ring", .7, 1. + .1 * e[1]); fizz(at(sim.x, 1.6, TOP), "glow2:2", 12, 3.5, .08); say(NAMES[e[1]], "Worth %d" % Sim.WORTH[e[1]]); if e[1] == 3: hear("glory", .9); shake(.4)
			"keep": hear("coin", .8); say("Kept", "+%d" % e[1])
			"bait": hear("plop", .8, .7); say("Back down he goes", "", 1)
			"snap": hear("snap", .9); shake(.3); say("It broke", "Gone, and the %d with it" % e[1] if e[1] else "Let go sooner"); Hands.buzz(.6, .8, .2) if not demo else null
			"off": hear("nope", .6); say("It thought better of it", "Keep the line tight")
	sim.noise.clear(); if sim.how == "fight" and not demo: Hands.hum(.1 + .4 * float(sim.mood == "run"), .7 * sim.pull)
func eye() -> Transform3D: return _look(at(0, -1.05, 1.9), at(0, 1.75, 2.))
func wide() -> float: return 60.
func more(on: CanvasItem, hud: Hud, S: Vector2) -> void:
	if sim.how == "fight":
		bar(on, hud, Vector2(S.x / 2. - 60, S.y - 42), 120, sim.pull, "teal" if sim.pull < .6 else "gold" if sim.pull < .85 else "bad"); if sim.mood != "calm": Px.write(on, Vector2(S.x / 2., S.y - 54), "Let go", hud.c("bad", 2), 1, 1, Look.ink())
	elif sim.how == "landed":
		for i in 2: var r := Rect2(S.x / 2. - 118 + i * 122, S.y - 66, 114, 30); var k := maxf(0., sim.choice * (1. if i else -1.)); Px.panel(on, r, Look.ink(), hud.c("gold" if k > 0. else "pale", 2 if k > 0. else 0)); on.draw_rect(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), hud.c("plum2", 1)); Px.write(on, r.position + Vector2(57, 6), "Keep him" if i == 0 else "Use him as bait", hud.c("pale", 2), 1, 1); Px.write(on, r.position + Vector2(57, 18), "+%d now" % sim.stake if i == 0 else "For %d, or nothing" % Sim.WORTH[mini(sim.bait + 1, 3)], hud.c("gold", 2), 1, 1)
	elif sim.stake: Px.write(on, Vector2(S.x / 2., S.y - 36), "%d on the hook. %s eats those" % [sim.stake, NAMES[sim.bait]], hud.c("gold", 2), 1, 1, Look.ink())
