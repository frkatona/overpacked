class_name Fourth
extends Node3D
## The fourth of the Jubilee Four. When nobody is left in the yard and somebody is at Deacon Possum's, Mr. Loomis comes out of the staff door in a goat's costume with its head under his arm, walks round to the stage,
## puts the head on, gets up, and is there for the next song, with a flute. When somebody goes back to the yard he has to be behind his counter, so he's off again. Each copy works it out from where everybody is.
##
## His legs and arms are of two pieces each and are placed from the hand or the foot, bent the way a pole says (limb, below), as in tools/rigs/fourth.blend. A foot that's down stays where it was put.

enum {AWAY, COMING, MASKING, CLIMBING, ON, LEAVING}
const WAY := [Vector2(-91.7, 56.72), Vector2(-90.4, 56.72), Vector2(-86.1, 56.9), Vector2(-86.1, 63.), Vector2(-86.1, 68.4), Vector2(-86.35, 68.7)]   # from the door, between the balls and the stage, and along the front of it
const SPOT := Vector2(-87.95, 68.7)       # beside the amplifier, where he can be seen
const PACE := 1.35
const THIGH := .295
const SHIN := .302
const UPPER := .278
const FORE := .287
var d: Deacon
var game: Node
var yaw := 0.
var state := AWAY
var _t := 0.
var _went := 0.                 # how far along the way
var _long := 0.
var _figure: Node3D
var _n := {}
var _door: Node3D
var _open := 0.
var _springs: Spring
var _mask := 0.                 # 0 under his arm, 1 on
var _flute := 0.                # 0 at his side, 1 at his mouth
var _gait := 0.
var _waited := 0.
var _said := -99.
var _beat := 0.
var _blink := 2.
var _off_for := 0.
var short := {}                 # by how much each hand and foot falls short of where it should be, for the tests
var played := 0                 # how many songs he has been in, for the tests

func setup(deacon: Deacon) -> void:
	d = deacon; game = d.game; var all_: Node3D = load("res://models/fourth.glb").instantiate(); _figure = all_.find_child("Fourth", true, false); _door = all_.find_child("Door", true, false); var frame: Node3D = all_.find_child("Frame", true, false)
	for n in [_figure, _door, frame]: n.get_parent().remove_child(n); n.owner = null
	all_.free(); var there := Transform3D(Basis(Vector3.UP, atan2(_way(Vector2(1, 0)).x, _way(Vector2(1, 0)).z) + PI), d.at3(-91.95, 57.2, d.D.floor)); for n in [_door, frame]: Look.dress(n, false); d.add_child(n); n.transform = there; n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Look.dress(_figure, true, {"black": "dark"}); for n in ["Body", "Mask", "Flute", "ThighL", "ThighR", "ShinL", "ShinR", "UpperL", "UpperR", "ForeL", "ForeR"]: _n[n] = _figure.find_child(n, true, false)
	var them: Node3D = load("res://models/people.glb").instantiate(); var head: Node3D = them.find_child("Loomis").find_child("Head*", true, false); head.get_parent().remove_child(head); head.owner = null; them.free(); Look.dress(head, true); _n.Body.add_child(head); head.position = Vector3(0, .74, 0); _n.Head = head; _springs = Spring.of(head)
	for q in head.find_children("*", "Node3D", true, false):
		var k := str(q.name); if k.length() > 4 and k[-4] == "_" and k.right(3).is_valid_int(): k = k.left(-4)
		if not _n.has(k): _n[k] = q
	Studio.it.take(self, _figure, 1.05, 1.45, true); visible = false; for i in WAY.size() - 1: _long += WAY[i].distance_to(WAY[i + 1])
func _exit_tree() -> void: if Studio.it: Studio.it.leave(self)
static func _way(v: Vector2) -> Vector3: return Arena.under_world(v, 0.).normalized()

## Whether he's wanted: nobody in the yard or under it, and somebody in the parlor.
func wanted() -> bool:
	if not game.phase in [game.PACK, game.FIGHT, game.PAY] or game.wood: return false
	var here := false
	for h in game.heroes.values():
		if not h.visible or not game.seats.has(h.peer) or not game.seats[h.peer].playing: continue
		if Town.side_at(h.position) == 0: return false
		here = here or Deacon.inside(h.position)
	return here
func on_stage() -> bool: return state == ON
func at_work() -> bool: return state != AWAY
func _go(s: int) -> void: state = s; _t = 0.
func _place_at(w: float) -> Array:   # where that is, and which way it goes on from there
	for i in WAY.size() - 1:
		var l: float = WAY[i].distance_to(WAY[i + 1]); if w <= l or i == WAY.size() - 2: return [WAY[i].lerp(WAY[i + 1], clampf(w / l, 0., 1.)), (WAY[i + 1] - WAY[i]).normalized()]
		w -= l
	return [WAY[-1], Vector2(0, 1)]
func _face(v: Vector2, dt: float, fast := 7.) -> void: var q := _way(v); yaw = lerp_angle(yaw, atan2(-q.x, -q.z), 1. - exp(-dt * fast))
func say(text: String) -> void: if Net.real() - _said > 5. and game.hud._bark.is_empty(): _said = Net.real(); game.hud._bark_again = 0.; game.hud.bark("loomis", text, true)

func _process(dt: float) -> void:
	var want := wanted(); _waited = _waited + dt if want else 0.; _off_for = _off_for + dt if not want else 0.; _t += dt; var h: Hero = game.me(); var floor_: float = d.D.floor; var near_: bool = h != null and Deacon.inside(h.position); var speed := 0.; var hop := 0.
	match state:
		AWAY: if want and _waited > 2.5: _went = 0.; _mask = 0.; _flute = 0.; _go(COMING); visible = true; Sfx.play("creak", d.at3(-91.6, 56.7, floor_ + 1.), .8, 1.2)
		COMING:
			if not want and _off_for > 1.: _go(LEAVING)
			elif _t > .7: speed = PACE; _went += dt * speed; if _went >= _long: _went = _long; _go(MASKING)
			if near_ and _went > 5. and _went < 6. and h.position.distance_to(global_position) < 14.: say(Tale.FOURTH[0])
		MASKING:
			_mask = smoothstep(.35, 1.25, _t); if _t > 1.2 and _t - dt <= 1.2: Sfx.play("place", global_position, .8, .7); Fx.burst(game, global_position + Vector3.UP * 2., "pale:2", 5, 2.4, .2, 1., 1)
			if _t > 1.9: _go(CLIMBING)
		CLIMBING: if _t > 1.05: _go(ON); d.uncovered(); if near_: say(Tale.FOURTH[1 + randi() % 3])
		ON:
			_flute = move_toward(_flute, 1. if d._show >= 0. or _t > 2.2 and fmod(_t, 13.) < 3.4 else .25, dt * 1.8); if _t > 3. and _t - dt <= 3. and near_: Sfx.play("flute_up", global_position + Vector3.UP * 1.6, .5)
			if not want and _off_for > 1.: _went = _long; _go(LEAVING)
		LEAVING:
			speed = PACE * 1.7; _went -= dt * speed; _flute = 0.
			if _went <= 0. or _t > .3 and not d._in_view(global_position + Vector3.UP): _go(AWAY); visible = false; d.covered(); if near_: Sfx.play("creak", d.at3(-91.6, 56.7, floor_ + 1.), .7, .9)
	_open = move_toward(_open, 1. if state == COMING and _went < 1.7 or state == LEAVING and _went < 2.2 else 0., dt * 2.2); _door.transform.basis = Basis(Vector3.UP, atan2(_way(Vector2(1, 0)).x, _way(Vector2(1, 0)).z) + PI - 1.45 * smoothstep(0., 1., _open))
	if state == AWAY: return
	var p: Array = _place_at(_went); var l: Vector2 = p[0]; var y := floor_
	if state == CLIMBING: var f := smoothstep(.1, 1., _t); l = WAY[-1].lerp(SPOT, f); y += .9 * smoothstep(0., .45, f); hop = sin(clampf(f * 1.15, 0., 1.) * PI) * .4; _face(SPOT - WAY[-1], dt, 12.)
	elif state == ON: l = SPOT; y += .9; _face(Vector2(1, -.12 + .1 * sin(_t * .4)), dt, 4.)
	elif state == MASKING: _face(Vector2(1, .2), dt, 6.)
	else: _face(p[1] * (1. if state == COMING else -1.), dt)
	global_position = d.at3(l.x, l.y, y + hop); Studio.it.rim(self, "", 1); _blink -= dt; if _blink < -.12: _blink = randf_range(1.6, 4.)
	_beat -= dt; _gait += dt * speed; if _beat <= 0.: _beat = 1. / 15.; _pose(speed, hop); _springs.step(1. / 15., Transform3D(Basis(Vector3.UP, yaw), global_position), Vector3.ZERO)
	if state == ON and d._show >= 0. and fmod(d._show, .5) < dt and near_: Fx.star(game, global_position + Vector3(randf_range(-.5, .5), 2.1, randf_range(-.5, .5)), "glow2:2", .5, .5)

# How he holds himself ------------------------------------------------------------------------------------------------------------------------

## What every limb is after: where its end should be and which way its joint points, in the figure's own space, whose front is -z.
func _pose(speed: float, hop: float) -> void:
	var walk := clampf(speed / PACE, 0., 1.); var step := .56; var ph := _gait / step; var bob := absf(sin(ph * PI)) * .045 * walk; var sway := sin(ph * PI) * .05 * walk; var show_: bool = state == ON and d._show >= 0.; var beat := d._show * 118. / 60. if show_ else 0.; var body: Node3D = _n.Body
	var jig := sin(beat * PI) if show_ else 0.; var low := -.05 - .055 * walk + bob - .03 * absf(jig); body.position = Vector3(sway + jig * .05, .62 + low, 0);   # the knees stay bent, or a stride is more than the legs have
	body.rotation = Vector3(.06 * walk - .05 * _flute, jig * .12, -sway * .9 - jig * .06)
	for s in [["L", -1., 0.], ["R", 1., 1.]]:   # one foot down while the other goes over: the one that's down goes back as fast as he goes on
		var f := fposmod((ph + s[2]) * .5, 1.); var z := 0.; var up := 0.
		if walk > 0.: z = lerpf(-step * .5, step * .5, f / .5) if f < .5 else lerpf(step * .5, -step * .5, smoothstep(0., 1., (f - .5) / .5)); up = 0. if f < .5 else sin((f - .5) * TAU) * .11
		elif show_ and s[1] > 0.: up = .07 * maxf(0., sin(beat * TAU * .5))   # and keeps time
		if hop > 0.: up = maxf(up, .16 * hop / .4); z = -.12 * s[1]
		_n["Thigh" + s[0]].position = Vector3(s[1] * .17 + sway * .6, .66 + low, 0); short["foot" + s[0]] = limb(_n["Thigh" + s[0]], _n["Shin" + s[0]], Vector3(s[1] * .18, .07 + up, z), Vector3(s[1] * .12, 0, -1.), THIGH, SHIN)
	# The head: his own, looking about him; and the other one, on its way from under his arm to the top of it
	var at_: Vector3 = Vector3(-.52, .28, -.12).lerp(Vector3(0, .74, 0), smoothstep(.25, 1., _mask)) + Vector3(0, .2 * sin(_mask * PI), -.12 * sin(_mask * PI)); var mask: Node3D = _n.Mask; var look := .35 * sin(Net.now() * .7) * (1. - .6 * _flute); mask.position = body.transform * at_; mask.rotation = Vector3(1.2, .5, .9).lerp(Vector3(.06 * sin(beat * PI) - .1 * _flute, look + jig * .2, jig * .1), smoothstep(.2, .9, _mask)); mask.scale = Vector3.ONE * lerpf(.86, 1., _mask)
	var head: Node3D = _n.Head; head.rotation = Vector3(-.05, look, 0.); head.visible = _mask < .93; for e in ["EyeL", "EyeR"]: if _n.has(e): _n[e].scale.y = .1 if _blink < 0. else 1.
	for m in ["Flat", "Open", "Smile", "Frown"]: if _n.has("Mouth" + m): _n["Mouth" + m].visible = m == "Flat"
	# The hands: on the mask, on the flute, or swinging. In the body's own space
	var flute: Node3D = _n.Flute; var play := smoothstep(0., 1., _flute) * float(state == ON); var fl: Vector3 = Vector3(.42, .2, -.22).lerp(Vector3(.2, .8, -.42), play); var turn := Basis(Vector3.UP, .14) * Basis(Vector3.BACK, lerpf(1.35, -.1, play)); flute.visible = state == ON or state == CLIMBING; flute.transform = body.transform * Transform3D(turn, fl)
	var swing := sin(ph * PI) * .2 * walk; var on_mask := 1. - smoothstep(.85, 1., _mask) if state == MASKING else 0.; var wiggle := .02 * sin(beat * TAU * 2.) if show_ else 0.
	var left: Vector3 = Vector3(-.5, .12, -.02 + swing).lerp(Vector3(-.36, .22, -.2), 1. - _mask) if state != ON else Vector3(-.5, .16, -.1).lerp(fl + turn * Vector3(-.3, wiggle, .03), play)
	var right: Vector3 = Vector3(.52, .14, -.02 - swing) if state != ON else fl + turn * Vector3(lerpf(-.1, .15, play), -wiggle, .03); if on_mask > 0.: left = left.lerp(at_ + Vector3(-.3, .06, -.06), on_mask); right = right.lerp(at_ + Vector3(.3, .06, -.06), on_mask * smoothstep(.5, .85, _mask))
	short.handL = limb(_n.UpperL, _n.ForeL, left, Vector3(-.6, -.45, 1.), UPPER, FORE); short.handR = limb(_n.UpperR, _n.ForeR, right, Vector3(.6, -.45, 1.), UPPER, FORE)
## Two pieces from a joint that stays put to a hand or a foot, bent towards the pole. The pieces hang down their own -y. Out of reach, it stretches as far as it goes, and never quite straight.
static func limb(up: Node3D, low: Node3D, to: Vector3, pole: Vector3, a: float, b: float) -> float:
	var v := to - up.position; var l := clampf(v.length(), absf(a - b) + .02, (a + b) * .995); var way := v.normalized() if v.length() > .001 else Vector3.DOWN; var side := pole - way * pole.dot(way); side = side.normalized() if side.length() > .001 else Vector3.FORWARD
	var c := (a * a + l * l - b * b) / (2. * a * l); var joint := way * a * c + side * a * sqrt(maxf(0., 1. - c * c)); var end := way * l; up.basis = _along(joint, side); low.basis = up.basis.inverse() * _along(end - joint, side); return end.distance_to(v)
static func _along(v: Vector3, front: Vector3) -> Basis: var y := -v.normalized(); var z := -(front - y * front.dot(y)).normalized(); return Basis(y.cross(z), y, z)
## Where the joint of a limb and its end are, for the tests: in the space of whatever it hangs on.
static func bent(up: Node3D, low: Node3D, a: float, b: float) -> Array: var j := up.position + up.basis * Vector3(0, -a, 0); return [j, j + up.basis * low.basis * Vector3(0, -b, 0)]
