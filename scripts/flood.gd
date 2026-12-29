class_name Flood
extends Stall
## THE FLOOD: a race with water, for up to four. Keep the jet in the whale's mouth, the water turns the mill, and the mill lifts your ark. Whoever is behind gets a wider mouth to aim at. A dove goes over now and
## then: leave the whale for it and lose a little, hit it and gain more. Where nobody stands, the band plays, on plywood.
## Everybody's copy knows when a race began, by the clock they share, and works out the whale from that. Each says how far their own ark has got, five times a second.

const LX := [-2.4, -.8, .8, 2.4]
const FOR := 4.1; const MID_ := 1.76
const RIVALS := ["The Deacon", "Sister Hen", "Brother Hound"]
class Race:
	const LONG := 40.; const FILL := 25.; const R := .15; const DOVES := [6.5, 15., 24., 32.]; const FLY := 2.6
	var t0 := -99.; var lanes := []; var seed_ := 1; var noise := []; var closed := false; var humans := 0; var real := false   # real: somebody sat down to it, and it isn't the machine showing itself off
	func _init() -> void: for i in 4: lanes.append({p = 0., aim = Vector2.ZERO, wet = 0., dove = 0., doves = 0, had = [], done = 99., who = 0, seen = 0.})
	func start(at_: float, real_ := false) -> void: t0 = at_; real = real_; seed_ = absi(int(at_ * 20.)) % 9973 + 1; closed = false; for l in lanes: l.p = 0.; l.wet = 0.; l.dove = 0.; l.doves = 0; l.had = []; l.done = 99.
	func spot(n: int) -> Vector2: var k := (seed_ * 7 + n * 13) % 6; return [Vector2(-.42, .2), Vector2(.4, -.2), Vector2(0, .26), Vector2(-.4, -.22), Vector2(.44, .18), Vector2(0, -.24)][k]
	## Where the whale is. First to and fro; then in an eight; then it jumps, and winks before it does; then the eight again, in a hurry.
	func _way(k: int, t: float) -> Vector2:
		match k:
			0: return Vector2(sin(t * 1.05) * .42, 0.)
			1: return Vector2(sin(t * 1.25) * .45, sin(t * 2.5) * .2)
			2: var n := floorf(t / 1.6); return spot(int(n) - 1).lerp(spot(int(n)), smoothstep(0., .22, t - n * 1.6))
			_: return Vector2(sin(t * 1.75) * .46, sin(t * 3.5) * .22)
	func whale(t: float) -> Vector2:
		t = maxf(t, 0.); var k := 0 if t < 9. else 1 if t < 18. else 2 if t < 28. else 3; var at_ := _way(k, t); var from: float = [0., 9., 18., 28.][k]; return _way(k - 1, t).lerp(at_, smoothstep(0., 1.2, t - from)) if k and t - from < 1.2 else at_
	func winks(t: float) -> bool: return t > 18. and t < 28. and fmod(t, 1.6) > 1.25
	func dove(t: float) -> Vector2:
		for i in DOVES.size(): if t >= DOVES[i] and t < DOVES[i] + FLY: var f: float = (t - DOVES[i]) / FLY; return Vector2(lerpf(-.8, .8, f if (i + seed_) % 2 else 1. - f), .4 + .07 * sin(t * 5.))
		return Vector2.INF
	func nth(t: float) -> int:
		for i in DOVES.size(): if t >= DOVES[i] and t < DOVES[i] + FLY: return i
		return -1
	func first() -> float: return lanes.reduce(func(m, l): return maxf(m, l.p), 0.)
	func mouth(l: Dictionary) -> float: return R * (1. + .55 * clampf((first() - l.p - .05) * 4., 0., 1.))
	func going(t: float) -> bool: return t >= 0. and t < LONG and not closed
	func place(i: int) -> int: return range(4).filter(func(q): return q != i and (lanes[q].done < lanes[i].done or lanes[q].done == lanes[i].done and lanes[q].p > lanes[i].p)).size()
	func points(i: int) -> int: var l: Dictionary = lanes[i]; return int(200. * l.p) + 15 * l.doves + (int((LONG - l.done) * 4.) if l.done < 99. else 0) + ([90, 50, 20, 0][place(i)] if closed else 0)
	## One step of one lane: water where it's aimed.
	func pour(i: int, t: float, dt: float) -> void:
		var l: Dictionary = lanes[i]; l.wet = 0.; if not going(t) or l.p >= 1.: return
		var far: float = l.aim.distance_to(whale(t)) / mouth(l); if far < 1.: l.wet = 1. - .45 * far * far; l.p += l.wet * dt / FILL
		var b := dove(t); var n := nth(t)
		if n >= 0 and not n in l.had and l.aim.distance_to(b) < .13: l.dove += dt / .22; if l.dove >= 1.: l.dove = 0.; l.had.append(n); l.doves += 1; l.p += .06; noise.append(["dove", i])
		if l.p >= 1.: l.p = 1.; l.done = t; noise.append(["ararat", i, place(i)])
	## The plywood ones. They have no luck and no shame: what they do comes from the clock alone, so that it's the same for everybody.
	func rival(i: int, k: int, t: float) -> void:
		var off: float = [.36, .23, .14][k] * (.78 + .44 * fposmod(sin(seed_ * 12.9 + i * 78.2) * 43758.5, 1.))   # and some days they're better than on others
		var l: Dictionary = lanes[i]; l.aim = whale(t - [.2, .14, .09][k]) + Vector2(sin(t * 2.3 + i * 9. + seed_) + sin(t * 3.7 + i * 5.), sin(t * 2.9 + i * 4. + seed_) + cos(t * 4.3 + i)) * off * .5
	func close(t: float) -> void:
		if closed or t < 0.: return
		var still := false; for l in lanes: still = still or l.who > 0 and l.done > 90.
		if t >= LONG or not still and humans > 0 and lanes.all(func(l): return l.who == 0 or t > l.done + 1.2) or humans == 0 and lanes.any(func(l): return l.done < 90. and t > l.done + 2.): closed = true; noise.append(["closed"])
	var _err := Vector2.ZERO; var _to := Vector2.ZERO; var _think := 0.
	func by_itself(i: int, skill: float, t: float, dt: float, rng: RandomNumberGenerator) -> void:
		_think -= dt; if _think <= 0.: _think = .22; var off := lerpf(.15, .03, skill); _err = Vector2(rng.randfn(0., off), rng.randfn(0., off))
		var b := dove(t); var goal := whale(t - lerpf(.3, .09, skill)); if b != Vector2.INF and not nth(t) in lanes[i].had and absf(b.x) < .55 and skill > .45: goal = dove(t + .04 - lerpf(.12, .03, skill)); if goal == Vector2.INF: goal = b
		_to = goal + _err; lanes[i].aim = lanes[i].aim.move_toward(_to, dt * lerpf(1.5, 3.2, skill))

var lane := 0
var race: Race
var _in := false
var _sent := 0.
var _over_line := false
func _init(d_: Deacon, c_: Dictionary, up_: Upper, lane_: int) -> void:
	super(d_, c_); up = up_; id = "flood"; lane = lane_; race = up.race; root = up.sea if up.sea else root
	if up.sea == null:
		place(Upper.D.frames.flood); up.sea = root
func goal() -> String: return "Keep the water in its mouth"
func keys() -> String: return "{move} Aim   {use} Leave"
func weigh() -> float: return .75
func medals() -> Array: return [130, 325, 385]
func clock() -> float: return Net.now() - race.t0
## Sitting down: in time for a race that hasn't begun, or else for the next one.
func fresh() -> void: _in = false; _over_line = false; race.lanes[lane].aim = Vector2.ZERO; _ask()
func _ask() -> void:
	var t := clock(); var others: bool = d.taken.keys().any(func(i): return Deacon.D.cabs[i].id.begins_with("flood"))
	if others and race.real and t < 0. and t > -8.: _in = true; return
	if others and race.real and not race.closed and t < Race.LONG: return
	race.start(floorf(20. * (Net.now() + (5. if d.game.heroes.size() > 1 else 3.))) / 20., true); _in = true; d.game.did("flood", lane | 4, roundi(race.t0 * 20.))
func total() -> int: return race.points(lane) if _in else 0
func left() -> String: var t := clock(); return "Wait for this one" if not _in else "In %d" % ceili(-t) if t < 0. else "%d" % maxi(0, ceili(Race.LONG - t))
func finished() -> bool: return _in and race.closed
func last_words() -> String: return ["Nobody got there. You were nearest", "Nobody got there. You were second", "Third, and afloat", "Last. Somebody had to be"][race.place(lane)] if race.lanes[lane].p < 1. else ["First to Ararat", "Second, and dry", "Third. It counted as an ark", "Last. Somebody had to be"][race.place(lane)]
func play(dt: float) -> void:
	race.lanes[lane].aim = steer(race.lanes[lane].aim, Vector2(.72, .5), 1.7, dt); _water(dt)
func by_itself(dt: float) -> void: race.by_itself(lane, .85, clock(), dt, up._rng); _water(dt)
func _water(dt: float) -> void:
	var l: Dictionary = race.lanes[lane]; if not _in: _ask()
	var t := clock(); race.pour(lane, t, dt); _sent += dt
	if _sent > .2 and race.going(t): _sent = 0.; d.game.did("flood", lane, int(l.p * 1023.) | int((l.aim.x + 1.) * 63.) << 10 | int((l.aim.y + 1.) * 63.) << 17 | l.doves << 24)
	if l.done < 90. and not _over_line: _over_line = true; d.game.did("flood", lane | 8, roundi(l.done * 1000.) | l.doves << 24)   # when, to the thousandth, so that nobody has to argue
	if l.wet > 0.: Hands.hum(.12 * l.wet, 0.)
func hit() -> void: pass
func ends() -> void: super(); _in = false
func idle(_dt: float, _far: float) -> void: pass   # the whole sea is looked after by the room: upper.gd
func show_(_dt: float) -> void: pass
func eye() -> Transform3D: var a: Vector2 = race.lanes[lane].aim; return _look(at(LX[lane] + a.x * .1, -.6, 1.95), at(LX[lane] * .97 + a.x * .12, FOR, 2.95))
func wide() -> float: return 55.
func more(on: CanvasItem, hud: Hud, S: Vector2) -> void:
	var t := clock(); var l: Dictionary = race.lanes[lane]; cross(on, at(LX[lane] + l.aim.x, FOR, MID_ + l.aim.y), hud.c("teal" if l.wet > 0. else "pale", 2), 3.)
	if t < 0. and _in: Px.write(on, Vector2(S.x / 2., 84), str(ceili(-t)), hud.c("gold", 2), 4, 1, Look.ink())
	elif race.going(t):
		if race.mouth(l) > Race.R * 1.12: Px.write(on, Vector2(S.x / 2., S.y - 36), "The last shall be first: its mouth is wider", hud.c("teal", 2), 1, 1, Look.ink())
		elif race.dove(t) != Vector2.INF and not race.nth(t) in l.had: Px.write(on, Vector2(S.x / 2., S.y - 36), "A dove", hud.c("gold", 2), 1, 1, Look.ink())
