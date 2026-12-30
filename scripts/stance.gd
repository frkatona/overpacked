class_name Stance
extends RefCounted
## How the knight stands about, runs, jumps, falls and lands: all of it larger than life, since it's drawn fifteen times a second and seen from behind. First what the legs are
## doing, then what the hands are, then whatever overrules both.

var h: Hero
var idle := 0.              # for how long nothing has been done
var fidget := ""            # what is being done about it
var _f := 0.                # how far that has got, 0 to 1
var _next := 1.1
var _nth := 0
var _t := randf() * 9.
var _step := 0.
var _foot := 1.
var _bank := 0.             # leaning into a turn
var _yaw := 0.
var _speed := 0.
var going := 0.             # how fast they walk, without the lurch of a blow or a shove
var _skid := 0.
var _off := 0.              # setting off
var _air := 0.
var _somersault := 9.
var middle := .8            # what turns when one goes head over heels: lower down, rolled up
var rolling := 9.           # over one shoulder and up again, 0 to 1
var _hero := 0.             # one knee and one fist on the ground
var _glance := Vector2.ZERO
var _squash := 0.
var _was_up := true
var _fell := 0.
var _plunged := false
var P := {}

const LONG := {knock = 1.1, twirl = 1., shoulder = 2.4, plant = 2.6, scan = 2.2, hitch = 1., stretch = 1.9, box = 1.6, cross = 1.4, toss = 1.3}
const BY := {shield = ["knock", "scan", "hitch", "shoulder"], one = ["toss", "shoulder", "scan", "twirl"], two = ["plant", "shoulder", "stretch", "hitch"], pair = ["cross", "twirl", "scan", "cross"], fists = ["box", "stretch", "hitch", "box"]}

func _init(who: Hero) -> void: h = who
func jumped(again: bool) -> void: _squash = -.2; _hero = 0.; if again: _somersault = 0.
func rolled() -> void: rolling = 0.; _hero = 0.; _skid = 0.; _off = 0.; Studio.it.hurry(); Fx.skirt(h.game, h.global_position, 5, 3.4, .3)
## Chin on the chest, knees up, and round.
func roll(P_: Dictionary) -> void:
	var f := clampf(rolling, 0., 1.); var k := sin(f * PI); var tight := smoothstep(0., .22, f) * (1. - smoothstep(.72, 1., f)); P_.flip = -smoothstep(.02, .92, f) * TAU; P_.crouch = maxf(P_.crouch, tight); P_.ll = 1.95 * tight; P_.lr = 1.75 * tight; P_.lean = Vector3(-.85 * tight, 0, .12 * k); P_.head = Vector3(-.55 * tight, 0, 0); P_.turn = .2 * k; P_.r = Vector3(1.25, .75, 0) * tight; P_.l = Vector3(1.25, -.75, 0) * tight; P_.wrist = -2.4; P_.bob = -.36 * tight; P_.splay = .05; P_.across = 0.; P_.size = Vector3(1. + .08 * k, 1. - .22 * k, 1. + .08 * k); P_.tip = 0.; P_.e = .8; middle = lerpf(.8, .46, tight)
func _landed() -> void:
	_squash = clampf(.12 - _fell / 34., .2, .58)
	if _fell < -15.5 and not _plunged: _hero = .5
func _arc(f: float, a: float, b: float) -> float: return sin(clampf((f - a) / (b - a), 0., 1.) * PI)   # up and down again between two moments

func pose(dt: float, run: float) -> Dictionary:
	middle = .8; _t += dt; var t := _t; var w := clampf(run / Hero.SPEED, 0., 1.45); going = lerpf(going, run, 1. - exp(-dt * 7.)); var ahead := h.velocity.normalized().dot(h.forward()) if run > .4 else 1.; _step += dt * (4.4 + run * 1.12) * (-1. if busy_feet() and ahead < -.3 else 1.); var q := sin(_step); var c := cos(_step); var floor_: bool = h._on_floor; var foes: bool = h.game.live() and h.near(10.) != null; var busy: bool = h._swing_shown >= 0. or h.blocking or h.plunging or h._dash > 0. or h.fin != null or h.down or h._stagger > .3
	P = {r = Vector3(.25, 0, -.28), l = Vector3(.15, 0, .3), ll = .14, lr = -.14, splay = .08, lean = Vector3.ZERO, turn = 0., wrist = -1.15, bob = 0., sway = 0., tilt = 0., crouch = 0., head = Vector3.ZERO, spin = 0., flip = 0., tip = 0., size = Vector3.ONE, e = 1. - exp(-dt * 18.), arm = 1., arm_l = 1., guard = Vector3(-.1, 1.2, 0), lift = 0., roll = 0., across = 0., great = 1., toss = 0., bare = false}
	# What has just changed
	var turning := angle_difference(_yaw, h.yaw) / maxf(dt, .001); _yaw = h.yaw; _bank = lerpf(_bank, clampf(turning * .085, -.5, .5) * w, 1. - exp(-dt * 9.)); var slower := (_speed - run) / maxf(dt, .001)
	if floor_ and slower > 24. and _speed > 4.6 and run < 4.4 and not busy: _skid = .3; Fx.skirt(h.game, h.global_position + h.forward() * .4, 5, 2.6, .28); if h.mine: Sfx.play("dash", null, .25, .7)
	if floor_ and run > 2.4 and _speed <= 2.4 and not busy: _off = .16; Fx.burst(h.game, h.global_position - h.forward() * .3, "dust", 4, 2.6, .28)
	_speed = run; _skid -= dt; _off -= dt; _hero -= dt; _somersault += dt / .4; if rolling < 1.: var was := rolling; rolling += dt / .42; if was < .45 and rolling >= .45: Fx.skirt(h.game, h.global_position, 6, 3., .3); if h.mine: Sfx.play("land", null, .35, 1.3)
	if floor_ and not _was_up: _landed()
	if not floor_: _fell = h.velocity.y; _plunged = h.plunging
	_was_up = floor_; _air = 0. if floor_ else _air + dt; _squash = lerpf(_squash, 0., 1. - exp(-dt * (9. if _squash > 0. else 6.)))
	idle = idle + dt if floor_ and run < .4 and not busy else 0.
	if floor_ and run > .4 and not busy: _run(w, q, c, run)
	elif floor_:
		_stand(dt, t, foes, busy)
		if run > .4 and busy_feet(): _walk(q, c, run)
	else: _fly(t)
	_hands(t, q, w, foes and run < 5.)
	if h.kneel >= 0. and floor_: _kneel(t)
	elif h.game.phase == h.game.PAY and h.game.seats.has(h.peer) and floor_ and run < .5 and not busy: _after(t)
	return P
func _run(w: float, q: float, c: float, run: float) -> void:
	fidget = ""; var up := absf(c); var fast := clampf((run - 8.2) / 1.4, 0., 1.)
	P.ll = q * 1.2 * w; P.lr = -P.ll; P.bob = up * .2 * w - .03; P.sway = q * .06 * w; P.tilt = q * .11 * w; P.turn = -q * .42 * w; P.lean = Vector3(-.3 * w - .25 * fast, 0, -q * .2 * w); P.head = Vector3(.2 * w, q * .2 * w, q * .12 * w); P.tip = _bank
	P.r = Vector3(-q * 1.3 * w + .3, 0, -.3 - .3 * up * w); P.l = Vector3(q * 1.3 * w + .3, 0, .3 + .3 * up * w); P.splay = .1 + .1 * w; P.size = Vector3(1. - .05 * w * (up * 2. - 1.), 1. + .09 * w * (up * 2. - 1.), 1.)
	if fast > 0.: P.r = P.r.lerp(Vector3(-1.4, 0, -.38 + q * .06), fast); P.l = P.l.lerp(Vector3(-1.4, 0, .38 + q * .06), fast); P.wrist = lerpf(P.wrist, -2.9, fast)   # faster than anybody ought to be, with the arms left behind
	if _off > 0.: P.lean.x -= .35; P.size = Vector3(.9, .92, 1.25)
	if _skid > 0.: _brake()
	if signf(q) != _foot and run > 4.: _foot = signf(q); Fx.burst(h.game, h.global_position - h.velocity.normalized() * .35, "dust", 3 if run < 8. else 5, 1.9, .24)
## Whether the hands are at something while the feet are still free to walk.
func busy_feet() -> bool: return h._on_floor and h._dash <= 0. and not h.plunging and h.fin == null and not h.down and (h.blocking or h._swing_shown >= 0. or h._stagger > .3)
## Only the feet, for whoever holds up a shield or swings on the way. They step the way one is going, ahead, back or aside, and as far as the ground goes by: the legs are half a metre long.
func _walk(q: float, c: float, run: float) -> void:
	var far := clampf(run / (.5 * (4.4 + run * 1.12)), 0., 1.2); var way := h.velocity.normalized(); var on := absf(way.dot(h.forward())); var side := way.dot(h.forward().cross(Vector3.UP)); if on < .3: on = 0.
	P.ll = q * far * on; P.lr = -P.ll; P.across = q * far * .9 * side * (1. - on * .5); P.bob = absf(c) * .07 * far - .02; P.tilt = q * .06 * far
func _brake() -> void: P.lean = Vector3(.42, 0, 0); P.ll = 1.05; P.lr = .55; P.crouch = .35; P.r = Vector3(.9, 0, -1.3); P.l = Vector3(1.1, 0, 1.25); P.head = Vector3(-.35, 0, 0); P.bob = -.04; P.tip = 0.; P.turn = .25
func _stand(dt: float, t: float, foes: bool, busy: bool) -> void:
	var tired := h.hp < h.top_hp * .3 and not h.down; var cold: bool = h.game.wood; var breath := sin(t * (2.1 if not tired else 6.4)); var shift := sin(t * 1.05); var big := .045 if not tired else .075
	P.bob = breath * big * .7; P.size = Vector3(1. - breath * big * .7, 1. + breath * big, 1. - breath * big * .7); P.sway = shift * .075; P.tilt = shift * .12; P.lean = Vector3(breath * .05, 0, -shift * .15); P.turn = sin(t * .7) * .16; P.r = Vector3(.3 + .2 * breath, 0, -.42 - .12 * breath); P.l = Vector3(.2 - .16 * breath, 0, .44 + .12 * breath); P.ll = .16 - shift * .1; P.lr = -.16 - shift * .1
	if fmod(t, 1.9) < dt: _glance = Vector2(randf_range(-.75, .75), randf_range(-.12, .2)) if randf() < .7 else Vector2.ZERO
	P.head = Vector3(_glance.y, _glance.x, shift * .07)
	if busy: fidget = ""; return
	if _skid > 0.: _brake(); return
	if _hero > 0. and h.velocity.length() < 2.5: P.crouch = 1.; P.ll = 1.2; P.lr = -.5; P.lean = Vector3(-.62, 0, .12); P.r = Vector3(-.7, 0, -1.25); P.l = Vector3(1.0, -.35, 0); P.head = Vector3(.55, 0, 0); P.bob = -.12; P.e = .6; return   # everybody does it
	if tired: P.lean.x = -.42 + breath * .07; P.crouch = .3; P.head = Vector3(-.12 + breath * .1, 0, 0); P.r = Vector3(.55, 0, -.1); P.l = Vector3(.7, -.25, .1); if fmod(t, .9) < dt: Fx.burst(h.game, h.global_position + Vector3.UP * 1.5, "glow2:2", 2, 2.4, .1); return
	if foes:   # on the balls of the feet
		fidget = ""; var hop := absf(sin(t * 5.4)); P.bob = hop * .075 - .05; P.crouch = .26 - hop * .14; P.ll = .5; P.lr = -.42; P.size = Vector3(1.04 - hop * .06, .95 + hop * .1, 1.04 - hop * .06); P.turn = -.35; P.lean = Vector3(-.17, 0, sin(t * 2.7) * .05); P.head = Vector3(.12, .32, 0); P.r = Vector3(1.0 + .14 * sin(t * 5.4), -.35, -.15); P.l = Vector3(.95 - .1 * sin(t * 5.4), .4, .1); P.wrist = -1.95; return
	if cold and fidget == "": var brr := sin(t * 47.) * .035; P.lean += Vector3(-.12, brr, brr); P.r = Vector3(1.25, .75, 0); P.l = Vector3(1.3, -.8, 0); P.crouch = .18; P.head.z += brr * 2.; if fmod(t, 1.5) < dt: Fx.burst(h.game, h.global_position + Vector3.UP * 1.25 + h.forward() * .4, "pale:2", 2, .7, .2, 1., 1)
	if fidget == "" and idle > _next: var all: Array = BY["fists" if h.sword().id == "" and h.grip != "shield" else h.grip]; fidget = all[_nth % all.size()]; _nth += 1; _f = 0.
	if fidget != "":
		var was := _f; _f += dt / LONG[fidget]; _fiddle(_f, was)
		if _f >= 1.: fidget = ""; idle = 0.; _next = randf_range(.8, 2.2)
func _then(was: float, at: float) -> bool: return was < at and _f >= at
## Nobody can stand still with a sword in their hand.
func _fiddle(f: float, was: float) -> void:
	P.e = maxf(P.e, .4)
	match fidget:
		"knock":   # on the shield, twice
			var k := maxf(_arc(f, .2, .42), _arc(f, .48, .7)); P.l = Vector3(1.35, .5, 0); P.guard = Vector3(-1.3, .2, 0); P.r = Vector3(1.4, .2 + .75 * k, 0); P.wrist = -1.6; P.turn = -.2 + .35 * k; P.bob = -.03 * k; P.head = Vector3(-.1, -.2, .1); P.crouch = .15
			if _then(was, .3) or _then(was, .58): Fx.sparks(h.game, h.global_position + h.forward() * .5 + Vector3.UP, h.forward() + Vector3.UP, "gold:2", 3, 4., .1, 60.); if h.mine: Sfx.play("block", null, .22, 1.3)
		"twirl": var go := smoothstep(.1, .85, f); P.r = Vector3(1.25, -.5, -.2); P.wrist = -1.15 - go * TAU * 2.; P.lean.z = .1; P.tilt = .12; P.head = Vector3(-.15, -.4, 0); P.bare = true
		"shoulder": var k := smoothstep(0., .12, f) * (1. - smoothstep(.88, 1., f)); P.r = P.r.lerp(Vector3(2.35, .35, -.1), k); P.wrist = lerpf(P.wrist, -.35, k); P.tilt = .16 * k; P.sway = .07 * k; P.lean = Vector3(.12, 0, -.12) * k; P.ll = .3 * k; P.head = Vector3(.1, .35 * sin(f * 9.), .12) * k; P.l = P.l.lerp(Vector3(-.3, 0, .75), k); P.bob += absf(sin(f * 14.)) * .025 * k
		"plant":
			var k := smoothstep(.05, .2, f) * (1. - smoothstep(.88, 1., f)); P.r = P.r.lerp(Vector3(1.15, .75, 0), k); P.l = P.l.lerp(Vector3(1.15, -.75, 0), k); P.wrist = lerpf(P.wrist, -4.25, k); P.lean = Vector3(-.22 + .05 * sin(f * 12.), 0, 0) * k; P.head = Vector3(-.2 + .3 * smoothstep(.45, .6, f), .5 * sin(f * 7.), 0) * k; P.splay = .22 * k; P.ll = 0.; P.lr = 0.
			if _then(was, .16): Fx.skirt(h.game, h.global_position + h.forward() * .5, 4, 1.8, .2); if h.mine: Sfx.play("place", null, .4, .6)
		"scan": var k := smoothstep(0., .15, f) * (1. - smoothstep(.85, 1., f)); P.l = P.l.lerp(Vector3(2.55, -.55, 0), k); P.lean = Vector3(-.34, 0, 0) * k; P.head = Vector3(.2, sin(f * TAU * 1.25) * .95, 0) * k; P.turn = sin(f * TAU * 1.25) * .45 * k; P.ll = .75 * k; P.lr = -.5 * k; P.crouch = .22 * k
		"hitch": var k := _arc(f, .3, .62); P.crouch = .55 * _arc(f, .0, .34) + .45 * _arc(f, .6, .85); P.lift = .34 * k; P.r = Vector3(1.1, .5, -.2).lerp(Vector3(.3, 0, -1.), k); P.l = Vector3(1.1, -.5, .2).lerp(Vector3(.3, 0, 1.), k); P.lean = Vector3(-.25 + .45 * k, 0, 0); P.size = Vector3(1. - .1 * k, 1. + .16 * k, 1. - .1 * k)
		"stretch": var k := _arc(f, 0., 1.); P.r = P.r.lerp(Vector3(3.2, 0, -.35), k); P.l = P.l.lerp(Vector3(3.2, 0, .35), k); P.lean = Vector3(.4, 0, .12 * sin(f * 9.)) * k; P.size = Vector3(1. - .08 * k, 1. + .15 * k, 1. - .08 * k); P.head = Vector3(.5 * k, 0, .2 * k); P.wrist = lerpf(P.wrist, -.4, k); P.splay = .15 * k
		"box": var k := fmod(f * 6., 1.); var left := int(f * 6.) % 2 == 0; var hit := _arc(k, .1, .6); var on := Vector3(1.55, -.1, 0); var off := Vector3(1.0, .9, 0); P.r = off if left else off.lerp(on, hit); P.l = (off.lerp(on, hit) if left else off) * Vector3(1, -1, 1); P.turn = (.5 if left else -.5) * hit; P.crouch = .25; P.bob = absf(sin(f * 30.)) * .06; P.ll = .45; P.lr = -.4; P.lean = Vector3(-.2, 0, 0); P.arm = 1. + (.5 * hit if not left else 0.); P.arm_l = 1. + (.5 * hit if left else 0.)
		"cross":
			var go := smoothstep(.05, .6, f); var x := smoothstep(.62, .72, f) * (1. - smoothstep(.92, 1., f)); P.r = Vector3(1.4, -.7, -.2).lerp(Vector3(1.75, .75, 0), x); P.l = Vector3(1.4, .7, .2).lerp(Vector3(1.75, -.75, 0), x); P.wrist = lerpf(-1.15 - go * TAU * 2., -2.1 - TAU * 2., x); P.crouch = .3 * x; P.lean = Vector3(-.2 * x, 0, 0); P.bare = true
			if _then(was, .7): Fx.sparks(h.game, h.global_position + h.forward() * .6 + Vector3.UP * 1.2, Vector3.UP, "gold:2", 4, 5., .12, 80.); if h.mine: Sfx.play("block", null, .22, 1.5)
		"toss":   # up, round, and caught without looking
			var up := _arc(f, .22, .72); P.r = Vector3(1.2 + .9 * up, -.1, -.25); P.wrist = -1.15 - smoothstep(.2, .74, f) * TAU * 3.; P.head = Vector3(.55 * up, -.2, 0) if f < .5 else Vector3(-.1, .6, 0); P.crouch = .25 * _arc(f, .05, .25) + .2 * _arc(f, .7, .9); P.bare = true; P.toss = up * .75
func _fly(t: float) -> void:
	fidget = ""; var v := h.velocity.y; var fall := clampf(-v / 14., 0., 1.); var rise := clampf(v / 9., 0., 1.); P.size = Vector3(1. - .16 * rise + .04 * fall, 1. + .24 * rise - .02 * fall, 1. - .16 * rise + .04 * fall)
	P.ll = lerpf(.7, 1.25, rise) + sin(t * 19.) * .28 * fall; P.lr = lerpf(-.5, -.85, rise) - sin(t * 19.) * .28 * fall; P.splay = .22 * fall; P.lean = Vector3(-.2 * rise + .2 * fall, 0, 0); P.head = Vector3(.3 * rise - .4 * fall, 0, 0)
	P.r = Vector3(2.5, 0, -.5).lerp(Vector3(.4, 0, -1.55 + sin(t * 23.) * .4), clampf(fall * 1.6 + (0. if v > 0. else .3), 0., 1.)); P.l = Vector3(2.2, 0, .6).lerp(Vector3(.4, 0, 1.55 + sin(t * 23. + 1.) * .4), clampf(fall * 1.6 + (0. if v > 0. else .3), 0., 1.))
	if _air > 1.1 and v < -13.: P.r = Vector3(t * 17., 0, -.9); P.l = Vector3(t * 17. + PI, 0, .9); P.lean = Vector3(.35, 0, sin(t * 9.) * .2); P.bare = true   # that is a long way down
	if _somersault < 1.: var f := smoothstep(0., 1., _somersault); P.flip = -f * TAU; var k := sin(f * PI); P.ll = lerpf(P.ll, 1.9, k); P.lr = lerpf(P.lr, 1.7, k); P.lean.x -= .55 * k; P.r = P.r.lerp(Vector3(1.1, .6, 0), k); P.l = P.l.lerp(Vector3(1.1, -.6, 0), k); P.size = P.size.lerp(Vector3(1.08, .86, 1.08), k)
	if h.gliding: P.r = Vector3(3.05, 0, -.08); P.l = Vector3(.5 + sin(t * 2.3) * .3, 0, .9); P.wrist = 0.; P.ll = .5 + sin(t * 6.) * .5; P.lr = -.1 - sin(t * 6.) * .5; P.tip = sin(t * 1.9) * .24 + _bank * .5; P.lean = Vector3(.1, 0, 0); P.size = Vector3.ONE; P.head = Vector3(.1, sin(t * 1.2) * .5, 0)
## What the grip has to say, for whoever isn't doing anything in particular with their hands.
func _hands(t: float, q: float, w: float, ready: bool) -> void:
	if h.gliding or fidget != "" or _hero > 0. or _skid > 0. or not h._on_floor and _somersault < 1.: return
	if h.grip == "two" and h._dash <= 0.: P.r = Vector3((.95 if ready else .62) + q * .22 * w, .5, 0); P.l = Vector3((1.0 if ready else .68) + q * .22 * w, -.62, 0); P.wrist = -1.75 + sin(t * 2.2) * .06
	elif h.grip == "pair": P.l = Vector3(P.l.x, -P.r.y, maxf(P.l.z, .25)); if ready: P.l = Vector3(P.r.x, -P.r.y, .2)
## On one knee, both hands on the sword, which stands on its point; and the head goes down.
func _kneel(t: float) -> void:
	fidget = ""; idle = 0.; var breath := sin(t * 1.7); P.crouch = 1.; P.ll = 1.3; P.lr = -.75; P.splay = .1; P.bob = -.1 + breath * .012; P.sway = 0.; P.tilt = 0.; P.turn = 0.; P.lean = Vector3(-.2 + breath * .02, 0, 0); P.head = Vector3(-.5 + breath * .03, 0, 0); P.r = Vector3(1.25, .75, 0); P.l = Vector3(1.25, -.75, 0); P.wrist = -4.2; P.size = Vector3.ONE; P.tip = 0.; P.e = maxf(P.e, .2); P.guard = Vector3(-.1, 1.2, 0)
## Once it's over.
func _after(t: float) -> void:
	fidget = ""
	if h.game.won: var hop := absf(sin(t * 6.2)); P.lift = hop * .42; P.r = Vector3(2.95, 0, -.3 + sin(t * 12.4) * .25); P.l = Vector3(2.8, 0, .4 - sin(t * 12.4) * .25); P.size = Vector3(1.1 - hop * .2, .86 + hop * .3, 1.1 - hop * .2); P.ll = .7 * hop; P.lr = -.7 * hop; P.lean = Vector3(.15, 0, sin(t * 6.2) * .12); P.head = Vector3(.35, 0, 0); P.wrist = -.35 + sin(t * 12.4) * .4; P.spin = smoothstep(0., 1., fmod(t, 2.4) / .5) * TAU if fmod(t, 2.4) < .5 else 0.; P.bare = true
	else: P.lean = Vector3(-.5, 0, sin(t * 1.4) * .06); P.head = Vector3(-.55, sin(t * 1.8) * .3, 0); P.r = Vector3(.45, 0, 0); P.l = Vector3(.45, 0, 0); P.crouch = .3
## From drawing back, over the end, and back to it.
static func swing(f: float) -> float: return -.3 * sin(clampf(f / .17, 0., 1.) * PI * .5) if f < .17 else lerpf(-.3, 1.2, smoothstep(.17, .47, f)) if f < .47 else lerpf(1.2, 1., smoothstep(.47, .75, f))
