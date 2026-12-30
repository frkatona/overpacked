class_name Moves
## The ways of swinging something. What there is in the hands decides which string of moves it is, and in the air it is the way you push. Only data, so that the fighting can be
## changed here.
##
## t       how long it takes, as a share of the sword's own time       beat    when to press again, as a share of that: on the beat, and the next one comes at once and harder
## dmg     how much of the sword's damage                              nerve   how much it strains the luggage's clasps
## arc     degrees more or less than the sword's; at least 24          far     how much of its reach
## out, up how it throws what it hits, in shares of the sword's push and in metres a second          step   how far it carries you
## at      the height of its middle over your feet, tall half of how high it reaches
## stun    seconds
## The rest is what it looks like. r, l, turn, lean and wrist go from the first to the second; spin and flip are whole turns of the body. tilt and dir lay the sweep, aim says where its middle is.

const GRIPS := ["shield", "one", "two", "pair"]
const NAMES := {shield = "Sword and shield", one = "One hand", two = "Both hands", pair = "Two swords"}
const POINTED := ["hatpin", "corkscrew", "brolly", "spear"]
## What a string is called that was in time from end to end.
const ENDS := {shield = "Claim check", one = "Last call", two = "Dead weight", pair = "Round trip", fists = "Handled with care"}

const BASE := {say = "", t = 1., beat = .82, dmg = 1., nerve = 1., arc = 0., far = 1., out = 1., up = 0., step = 4., at = .8, tall = 1.3, stun = 0., aim = "ahead", air = false, blades = "r", tilt = 0., dir = 1., spin = 0., flip = 0., long = 1., sound = "swing",
	r = [Vector3(1.45, -1.25, 0), Vector3(1.45, 1.35, 0)], l = null, turn = [-.6, .7], lean = [0., 0.], wrist = [-2.85, -2.85]}

const CUT := {}
const BACKHAND := {dir = -1., r = [Vector3(1.45, 1.25, 0), Vector3(1.45, -1.35, 0)], turn = [.6, -.7]}
const FALL := {t = 1.25, beat = .85, dmg = 1.6, out = 1.9, arc = -30., tilt = 1.15, r = [Vector3(3.3, .15, 0), Vector3(.5, .15, 0)], turn = [0., 0.], lean = [.22, -.5], wrist = [-2.2, -3.], sound = "swing_big"}
const RISE := {t = .9, dmg = .95, up = 6., out = .4, arc = -40., tilt = 1.35, dir = -1., r = [Vector3(.1, -.5, 0), Vector3(2.75, .5, 0)], turn = [-.5, .35], lean = [-.35, .2], wrist = [-2.9, -2.7]}
const POINT := {t = 1.05, beat = .84, dmg = 1.5, nerve = 1.4, arc = -80., far = 1.35, out = 1.7, step = 8.5, aim = "point", long = 1.4, r = [Vector3(1.2, -.9, 0), Vector3(1.6, .12, 0)], turn = [-.95, .55], lean = [.1, -.42], wrist = [-3.05, -3.12]}
const SHOVE := {t = 1., dmg = 1.2, nerve = 2., arc = -50., far = .8, out = 3., stun = .8, step = 7., aim = "shove", blades = "", r = [Vector3(-.2, 0, -.4), Vector3(-.5, 0, -.5)], l = [Vector3(.8, .9, 0), Vector3(1.6, .1, 0)], turn = [.7, -.6], lean = [.1, -.3], sound = "swing_big"}

## On the ground, by what the hands are doing.
const STRINGS := {
	shield = [[CUT, {}], [BACKHAND, {}], [FALL, {}], [SHOVE, {}]],
	one = [[CUT, {t = .8, beat = .78, dmg = .85}], [BACKHAND, {t = .8, beat = .78, dmg = .85}], [RISE, {}], [POINT, {}]],
	two = [[CUT, {t = 1.2, beat = .85, dmg = 1.3, arc = 45., far = 1.12, out = 1.6, nerve = 1.5, step = 3., turn = [-1., 1.], sound = "swing_big"}], [BACKHAND, {t = 1.2, beat = .85, dmg = 1.3, arc = 45., far = 1.12, out = 1.6, nerve = 1.5, step = 3., turn = [1., -1.], sound = "swing_big"}],
		[RISE, {t = 1.25, dmg = 1.5, up = 10.5, nerve = 1.6, sound = "swing_big"}], [FALL, {t = 1.6, beat = .87, dmg = 2.6, nerve = 3., arc = 30., far = 1.1, step = 5., lean = [.4, -.75]}]],
	pair = [[CUT, {t = .85, beat = .78, dmg = .95, blades = "rl", l = [Vector3(1.5, .9, 0), Vector3(1.3, -1.2, 0)]}], [BACKHAND, {t = .85, beat = .78, dmg = .95, blades = "rl", l = [Vector3(1.4, -1.1, 0), Vector3(1.5, 1.1, 0)]}],
		[CUT, {t = 1., dmg = 1.2, arc = 240., out = 1.3, step = 2., blades = "rl", spin = 1., r = [Vector3(1.5, -.9, 0), Vector3(1.5, -.9, 0)], l = [Vector3(1.5, .9, 0), Vector3(1.5, .9, 0)], turn = [0., 0.], sound = "swing_big"}],
		[RISE, {t = .85, dmg = 1., blades = "rl", l = [Vector3(.1, .5, 0), Vector3(2.75, -.5, 0)]}], [FALL, {t = 1.2, dmg = 1.9, nerve = 2.2, arc = 20., blades = "rl", r = [Vector3(3., -.7, 0), Vector3(.9, 1., 0)], l = [Vector3(3., .7, 0), Vector3(.9, -1., 0)]}]],
	pointed = [[POINT, {t = .82, beat = .78, dmg = .95, far = 1.2, step = 5., arc = -65.}], [POINT, {t = .82, beat = .78, dmg = .95, far = 1.2, step = 5., arc = -65., r = [Vector3(1.4, .9, 0), Vector3(1.55, -.1, 0)], turn = [.5, -.4]}], [RISE, {}], [POINT, {t = 1.15, dmg = 1.75, far = 1.5, step = 11., nerve = 2.}]],
	fists = [[POINT, {t = .85, dmg = .9, far = 1., step = 4., arc = -30.}], [POINT, {t = .85, dmg = .9, far = 1., step = 4., arc = -30., blades = "l", r = [Vector3(.6, 0, 0), Vector3(.2, 0, -.3)], l = [Vector3(1.2, .9, 0), Vector3(1.6, -.12, 0)], turn = [.8, -.6]}], [CUT, {t = 1.25, dmg = 1.7, out = 2.2, stun = .5}]]}

## In the air, by the way you push. Each throws its own way.
const AIR := {
	still = [CUT, {say = "Carousel", t = .95, dmg = .85, arc = 260., out = 1.1, up = 3.5, tall = 1.5, step = 0., spin = 1., r = [Vector3(1.5, -.9, 0), Vector3(1.5, -.9, 0)], turn = [0., 0.]}],
	fore = [FALL, {say = "Forwarding", t = 1.05, dmg = 1.25, out = 2.4, up = 3., tall = 1.6, at = .7, step = 5., flip = -1.}],
	back = [POINT, {say = "Return to sender", t = 1.15, beat = .86, dmg = 1.45, nerve = 1.8, out = 3.8, up = 4., arc = -30., far = 1.2, step = 0., tall = 1.4, aim = "behind", r = [Vector3(1.6, .4, 0), Vector3(1.4, -2.7, 0)], turn = [.6, -1.5], lean = [-.1, .3]}],
	side = [CUT, {say = "Siding", t = .95, dmg = 1.1, out = 2., up = 3., arc = 30., tall = 1.5, step = 6., tilt = .35}],
	up = [RISE, {say = "Overhead bin", t = .95, dmg = 1.05, out = .15, up = 11.5, arc = 60., far = 1., at = 2.1, tall = 1.7, step = 0., aim = "above", r = [Vector3(1.2, -.2, 0), Vector3(4., .2, 0)], turn = [0., 0.], lean = [-.2, .5], flip = 1.}],
	down = [FALL, {say = "Express", t = .7, beat = .6, dmg = 1.}]}

static var all := []               # every one there is, so that a number says which
static var _by := {}
static func _make() -> void:
	for g in STRINGS: _by[g] = []; for m in STRINGS[g]: _add(g, m, {})
	for a in AIR: _by["air " + a] = []; _add("air " + a, AIR[a], {air = true})
static func _add(g: String, m: Array, more: Dictionary) -> void:
	var d: Dictionary = BASE.merged(m[0], true).merged(m[1], true).merged(more, true); d.n = all.size(); d.of = g
	if g == "two": d.l = d.r.map(func(v): return Vector3(v.x, v.y - 1.05, 0.))   # the other hand on the same hilt
	all.append(d); _by[g].append(d)
static func get_(n: int) -> Dictionary:
	if all.is_empty(): _make()
	return all[clampi(n, 0, all.size() - 1)]
## The string that goes with a grip and a sword.
static func of(grip: String, id: String) -> Array:
	if all.is_empty(): _make()
	return _by[key(grip, id)]
static func key(grip: String, id: String) -> String: return "fists" if id == "" and grip != "shield" else "pointed" if grip == "one" and id in POINTED or id == "spear" and grip != "pair" else grip
static func air(way: String) -> Dictionary:
	if all.is_empty(): _make()
	return _by["air " + way][0]
static func ends(grip: String, id: String) -> String: return ENDS["fists" if id == "" and grip != "shield" else grip]
