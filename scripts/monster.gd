class_name Monster
extends Node3D
## A piece of lost luggage. On the host it thinks; everywhere else it follows what the host says, a tenth of a second behind. Whether it hits a hero is decided by that
## hero's own copy, by what is on their screen: then a dodge that looked good was good.

enum {EMERGE, CHASE, WINDUP, STRIKE, RECOVER, LEAP, STUN, FLUNG, DEAD}
enum {BITE, SLAM, CHARGE, SPIT, CALL, CUT, BACK, SPIN, LUNGE, FAN, WHISTLE, DROP, SWEEP, POUNCE, PILLARS}   # sixteen at most
## The last fight's own moves. wind is the warning, hit how long it lasts, reach how far past its own edge. One after another they make a combination; a parry ends it.
const MOVES := {
	CUT: {wind = .62, hit = .24, reach = 2.5}, BACK: {wind = .34, hit = .24, reach = 2.5}, SPIN: {wind = .55, hit = .34, reach = 2.6}, LUNGE: {wind = .5, hit = .3, reach = .9},
	FAN: {wind = .7, hit = .2, reach = 0.}, WHISTLE: {wind = .9, hit = .3, reach = 0.}, DROP: {wind = .55, hit = .1, reach = 0.}, SWEEP: {wind = .7, hit = .24, reach = 2.2},
	POUNCE: {wind = .44, hit = .28, reach = .8}, PILLARS: {wind = .75, hit = .25, reach = 0.}}
## The three acts of the last fight, in order.
const ACTS := ["wardrobe", "fitting", "coat"]
## On the other side of the small wardrobe: one, and then what it falls into.
const LIONS := ["lion", "heads", "tails"]
const G := 26.
const NAMES := ["snapcase", "purse", "hatbox", "duffel", "hamper", "trunk", "wardrobe"]
## r and h: its size. mass: how little it minds being pushed. nerve: how much its clasps can take before they burst, which blows in time and parries are best at. reach: from how far it starts an attack. worth: coins. cost: what it takes from a round's budget.
const KINDS := {
	"snapcase": {r = .55, h = 1.0, hp = 30., speed = 3.9, mass = 1., reach = 2.5, dmg = 9., wind = .5, hit = .28, rest = .8, worth = 1, cost = 1., nerve = 3.5},
	"purse": {r = .3, h = .6, hp = 9., speed = 5.6, mass = .5, reach = 1.9, dmg = 4., wind = .35, hit = .25, rest = .7, worth = 0, cost = .4, nerve = 1.5},
	"hatbox": {r = .5, h = .9, hp = 24., speed = 4.6, mass = .8, reach = 6.5, dmg = 8., wind = .6, hit = .6, rest = 1.3, worth = 1, cost = 1.4, nerve = 3.0},
	"duffel": {r = .6, h = .9, hp = 38., speed = 2.3, mass = 1.5, reach = 13., dmg = 10., wind = .75, hit = .15, rest = 2.0, worth = 2, cost = 1.9, nerve = 5.0},
	"hamper": {r = .75, h = 1.3, hp = 62., speed = 2.7, mass = 2.2, reach = 2.5, dmg = 12., wind = .65, hit = .3, rest = 1.0, worth = 1, cost = 2.6, nerve = 7.0},
	"trunk": {r = 1.0, h = 1.8, hp = 165., speed = 2.6, mass = 6., reach = 3.4, dmg = 18., wind = .85, hit = .25, rest = 1.3, worth = 4, cost = 5.5, nerve = 11.0},
	"wardrobe": {r = 1.7, h = 4.2, hp = 950., speed = 2.5, mass = 60., reach = 4.6, dmg = 22., wind = .95, hit = .3, rest = 1.2, worth = 14, cost = 0., nerve = 30.0},
	"fitting": {r = 1.15, h = 4.6, hp = 950., speed = 3.7, mass = 60., reach = 3.9, dmg = 14., wind = .7, hit = .3, rest = 1.05, worth = 8, cost = 0., nerve = 26.0},
	"coat": {r = .5, h = 2.2, hp = 950., speed = 5.0, mass = 9., reach = 2.9, dmg = 15., wind = .6, hit = .25, rest = .8, worth = 25, cost = 0., nerve = 19.0},
	"lion": {r = 1.15, h = 3.0, hp = 560., speed = 4.4, mass = 40., reach = 5., dmg = 12., wind = .8, hit = .3, rest = 1.35, worth = 10, cost = 0., nerve = 27., long = 1.2},
	"heads": {r = .5, h = 1.35, hp = 210., speed = 4.6, mass = 4., reach = 2.4, dmg = 8., wind = .6, hit = .25, rest = .7, worth = 6, cost = 0., nerve = 11.},
	"dummy": {r = .5, h = 1.95, hp = 1e6, speed = 0., mass = 90., reach = 3., dmg = 13., wind = .95, hit = .3, rest = 1., worth = 0, cost = 0., nerve = 12.},
	"tails": {r = .5, h = 1.35, hp = 230., speed = 6.6, mass = 4., reach = 2.4, dmg = 8., wind = .45, hit = .25, rest = .75, worth = 6, cost = 0., nerve = 11.}}

var id := 0
var kind := ""
var k: Dictionary
var level := 1
var game: Node
var top_hp := 1.
var hp := 1.
var state := EMERGE
var clock := 0.       # time in this state
var attack := BITE
var strike := 0       # counts attacks, so that one attack can't hit the same hero twice
var yaw := 0.
var burning := false
var slowed := false
var alone := false     # the other one is gone
var _spell := 1.5
var _even := false
var _last := -1
var _blink := 3.
var _legs := {}
var _gait := 0.
var _shine: OmniLight3D   # what the lamp-post still does
var strain := 0.      # on its clasps
var _calm := 0.
var struck_by := {}   # what this copy's hero has been hit by already
# Only on the host:
var vel := Vector3.ZERO
var target: Hero
var stun_for := 0.
var _aim := Vector3.ZERO
var _look := 0.
var _burn := 0.
var _burn_for := 0.
var _slow_for := 0.
var _slow := 0.
var _stuck := 0.
var _route := Vector3.INF   # the next corner on the way through the street, and what it's on the way to
var _route_to := Vector3.INF
var _route_for := 0.
var _route_ends := false
var _was := Vector3.ZERO
var _side := 1.
var _chain := []       # what follows the attack it is making
var _worn_for := 0.    # how long it has had this coat on
var wears := 0         # which of the three coats: 0 the porter's, 1 the conductor's, 2 the traveller's
var _shown := -1       # the last strike that has been drawn
var _turns := 0
var _burner := 0
var _pushed_by := 0
# Only elsewhere:
var _said := []
# The picture:
var _body: Node3D
var _lid: Node3D
var _parts := {}
var _flash := 0.
var _figure: Node3D
var _smear: Smear
var _embers: CPUParticles3D
var _frost: CPUParticles3D
var _stamp := 1.
var _remarks := 0      # how many of its remarks it has made
var _blot: MeshInstance3D
var _springs: Spring
var _through := 0.
var _run_over := 0.
var _pose := Vector3.ONE
static var _models: PackedScene
static var _lions: PackedScene

static func make(g: Node, i: int, what: String, at: Vector3, lvl: int, hp_scale: float) -> Monster:
	var m := Monster.new(); m.game = g; m.id = i; m.kind = what; m.k = KINDS[what]; m.level = lvl; m.top_hp = m.k.hp * hp_scale; m.hp = m.top_hp; m.position = at; m._side = 1. if i % 2 else -1.
	m.yaw = atan2(-at.x, -at.z) if not Town.here(at) else atan2(-Town.out_at(at).x, -Town.out_at(at).z); return m
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if _models == null: _models = load("res://models/monsters.glb")
	if kind in LIONS and _lions == null: _lions = load("res://models/lions.glb")
	var all := (_lions if kind in LIONS else _models).instantiate(); var mine: Node3D = all.find_child(kind.capitalize(), false)
	if mine == null: mine = all.find_child(kind.capitalize())
	mine.get_parent().remove_child(mine); mine.owner = null; all.free(); mine.position = Vector3.ZERO; _figure = mine; Look.dress(mine, true, {"black": "dark", "red": "bad"} if kind == "coat" else {"black": "dark" if kind == "fitting" else "brow"})
	_body = mine.get_child(0); _springs = Spring.of(mine)
	for n in _body.get_children(): _parts[str(n.name).rstrip("0123456789_") if str(n.name).begins_with("Lid") or str(n.name).begins_with("Base") else str(n.name)] = n
	if kind in LIONS: for n in ["Neck", "Head", "Jaw", "Lamp", "LegFL", "LegFR", "LegBL", "LegBR", "ShinFL", "ShinFR", "ShinBL", "ShinBR"]: for q in _body.find_children(n + "*", "Node3D", true, false): if not _legs.has(n): _legs[n] = q
	_lid = _parts.get("Lid"); mine.scale = Vector3.ONE * .05; _pose = Vector3.ONE
	if kind != "wardrobe" and not kind in LIONS and level > 1: _body.scale = Vector3.ONE * minf(1.18, 1. + .03 * level)
	Studio.it.take(self, mine, k.h * .5, {snapcase = 1.35, purse = .75, hatbox = 1.3, duffel = 1.5, hamper = 1.6, trunk = 2.2, wardrobe = 4.0, fitting = 4.6, coat = 2.7, lion = 5.2, heads = 1.7, tails = 1.8}[kind], k.r > .7 or kind in ["coat", "heads", "tails"], kind == "lion"); _blot = Hero.blot(self, k.r * .85)
	_embers = Fx.lasting(self, Vector3.UP * k.h * .6, "glow", 0, 9, .7, .17, Vector3.UP * 2.6, k.r * .8); _embers.emitting = false; _frost = Fx.lasting(self, Vector3.UP * k.h * .7, "glow2:2", 3, 5, .8, .18, Vector3.DOWN * .9, k.r); _frost.emitting = false
	if boss(): _smear = Smear.make(mine, "bad" if kind == "coat" else "pale", true, .13); _smear.about(Vector3(0, k.h * .72, 0)); _hold()
## The smear goes with whatever it has in its hand now.
func _hold() -> void:
	if kind in LIONS:
		if _legs.has("Lamp"): _smear.follow(_legs.Lamp, 3, .3); _shine = OmniLight3D.new(); _shine.light_color = Color(0, 1, 0); _shine.light_energy = 0.; _shine.omni_range = 7.5; _shine.omni_attenuation = .9; _shine.top_level = true; add_child(_shine)
		return
	var n: Node3D = _body.find_child({wardrobe = "ArmR", fitting = "Gear%d" % wears, coat = "Shear"}[kind], true, false); if n and _smear: _smear.follow(n, -1 if kind == "wardrobe" else 2, .35)
func _exit_tree() -> void: Studio.it.leave(self)

func chest() -> Vector3: return position + Vector3.UP * k.h * .55
func forward() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func alive() -> bool: return state != DEAD and hp > 0.
func boss() -> bool: return kind in ACTS or kind in LIONS
func voice() -> String: return kind if kind == "coat" or kind in LIONS else "it"
## How long it warns before this attack.
func wind() -> float:
	var w: float = MOVES[attack].wind if MOVES.has(attack) else k.wind * (1.25 if attack == CALL else .62 if kind == "fitting" else 1.); return w * (.82 if kind == "coat" and hp < top_hp * .4 else 1.)
func flies() -> bool: return kind == "hatbox"
func go(s: int) -> void: state = s; clock = 0.

# Thinking, on the host ----------------------------------------------------------------------

## Too large for a trunk.
func big() -> bool: return k.r > 1.1 or k.h > 2.6
func live(dt: float) -> void:
	var was := position; think(dt); _through -= dt
	if not alive(): return
	if Arena.train_hits(position, Train.felt, k.r) and Train.local(position, Train.felt).y < Train.ROOF - .64:
		var fast := Train.state(Train.felt).y; var hard := clampf(fast / 25., .3, 1.3)
		if fast > .8 and _run_over <= 0.: _run_over = 3. if fast > 6. else 1.; blow((110. if not boss() else 60.) * hard, (Train.heading(position, Train.felt) * 17. + Train.rightward(position, Train.felt) * 6.) * maxf(.6, hard) + Vector3.UP * 7., 0., 0., 0. if boss() else 1.2, Train.driver); game.fx("train", id, 0)
		elif fast <= .8 and state in [CHASE, RECOVER, STUN] and not flies(): var day: String = Train.stop_at(Train.at(Train.felt)).get("id", "tue"); _leap(Arena.nearest({wed = Arena.TOWN, tue = Arena.STATION}[day] if day in ["wed", "tue"] else Line.zone(day.to_upper()), position, 1.))   # it stands there. Up on the platform, then
	_run_over -= dt
	if big() or _through > 0. or state == EMERGE: return
	var i := Doors.entered(was, position, vel.y < 1.5 or state != FLUNG)
	if i < 0: return
	var o := Doors.out_of(i, position, vel); var plain: bool = o.face == null and not Doors.all[Doors.all[i].to].flat; _through = 1.; position = o.at; yaw = yaw + o.turn if o.face == null else o.face; game.fx("door", i, 0)
	if plain and not state in [FLUNG, LEAP]: vel = o.v; position.y = Doors.all[Doors.all[i].to].foot.y; clock = 0.
	else: vel = o.v.limit_length(15.); stun_for = .25; go(FLUNG)

func think(dt: float) -> void:
	clock += dt; _slow_for -= dt; slowed = _slow_for > 0.
	if _burn_for > 0.: _burn_for -= dt; take(_burn * dt, _burner)
	burning = _burn_for > 0.; _calm -= dt; if _calm < 0.: strain = maxf(0., strain - dt * 1.4)
	if not alive(): return
	if position.y < -14.: game.slain(self, _pushed_by); return
	var pace: float = k.speed * (1. + .025 * (level - 1)) * ((1. - _slow) if slowed else 1.)
	match state:
		EMERGE when kind in ["fitting", "coat"] or kind in LIONS:
			if target == null: target = game.prey(position, null)
			if target: _turn(_towards(target.position), 3., dt)
			if clock > (1.4 if kind != "lion" else 2.3): go(CHASE)
		EMERGE:
			var west: bool = Town.here(position); var flat := Vector3(position.x, 0, position.z); var away: Vector3 = Town.out_at(position) if west else flat.normalized() if flat.length() > .1 else Vector3.RIGHT
			position += away * 4.2 * dt; position.y = Arena.height(Town.base(position), position) + (minf(clock * 2.5, 2.4) if flies() else 0.); _turn(atan2(-away.x, -away.z), 9., dt)
			if clock > .85: go(CHASE)
		CHASE: _chase(dt, pace)
		WINDUP:
			if target and is_instance_valid(target) and clock < wind() * .7: _look = _towards(target.position); _aim = target.position
			_turn(_look, 7., dt); _settle(dt, 8.)
			if kind == "lion" and attack == LUNGE and clock < .3: var back := position - forward() * 11. * dt; if Arena.zone_under(back) == Arena.zone_under(position): position = back   # a leap back first, to have room
			if clock >= wind(): go(STRIKE); strike = (strike + 1) % 250; _loose()
		STRIKE:
			var long: float = (1.0 if kind != "fitting" else .7) if attack == CHARGE else MOVES[attack].hit if MOVES.has(attack) else k.hit
			if attack in [CHARGE, BITE, CUT, BACK, SPIN, LUNGE, POUNCE]:
				var fast: float = {CHARGE: 10.5 if kind != "fitting" else 13., BITE: 7.5, CUT: 5., BACK: 5., SPIN: 3.5, LUNGE: 17. if kind != "lion" else 23., POUNCE: 14.}[attack]
				if flies(): var way := (_aim + Vector3.UP * .5 - position); vel = vel.lerp(way.normalized() * 12., 1. - exp(-dt * 12.)) if clock < k.hit * .7 else vel; position += vel * dt
				else:
					var to := position + forward() * fast * dt * ((1. - _slow) if slowed else 1.); var z := Arena.zone_under(to)
					if z == Arena.zone_under(position) and (z != 0 or Vector2(to.x, to.z).length() < 18. or Arena.on_hill(to, -.8) and Arena.push_out(to, .4).distance_to(to) < .05) and (not Town.floor_(z) or Town.clear(to, .4)): position = to
					_ground(dt)
			else: _settle(dt, 10.)
			if clock >= long and state == STRIKE:
				if _chain.is_empty(): go(RECOVER)
				else: attack = _chain.pop_front(); go(WINDUP)
		RECOVER:
			if flies(): vel = vel.lerp(Vector3.UP * 3., 1. - exp(-dt * 5.)); position += vel * dt
			else: _settle(dt, 8.)
			if clock >= k.rest * (.8 if level > 6 else 1.) * (.7 if kind == "coat" and hp < top_hp * .4 or alone else 2.1 if limps() else 1.): go(CHASE)
		LEAP:
			vel.y -= G * dt; position += vel * dt
			var z := Arena.zone_under(position, .25)
			if vel.y < 0. and z >= 0 and position.y <= Arena.height(z, position) + .05:
				position.y = Arena.height(z, position); vel = Vector3.ZERO; go(RECOVER); clock = k.rest - (.35 if k.mass < 3. else .8)
				if k.mass > 3.: game.wave(position, 6., k.dmg * .6); game.fx("slam", id, 0)
		STUN:
			_settle(dt, 6.)
			if flies(): position.y = maxf(position.y - 1.5 * dt, .8 + maxf(0., Arena.height(maxi(0, Arena.zone_under(position)), position)))
			if clock >= stun_for: go(CHASE)
		FLUNG:
			vel.y -= G * dt; position += vel * dt; position = Arena.push_out(position, k.r * .5) if position.y > -1. or Arena.is_under(position) or Town.here(position) else position
			var z := Arena.zone_under(position, .5)
			if vel.y < 0. and z >= 0 and position.y <= Arena.height(z, position) + .05: position.y = Arena.height(z, position); vel *= .3; vel.y = 0.; stun_for = maxf(stun_for, .35); go(STUN)
	rotation.y = yaw

func _chase(dt: float, pace: float) -> void:
	if not is_instance_valid(target): target = null   # whoever it was after has left the game
	if target == null or target.down or fmod(clock, 1.2) < dt: target = game.prey(position, target)
	if target == null: _settle(dt, 5.); return
	var spot: Vector3 = target.position if not target.aboard else Train.beside(target.position); var away: bool = target.aboard and target.position.distance_to(position) > k.reach + 1.5   # whoever is on the train is waited for on the platform
	if target.playing >= 0: away = true; spot = _to_watch(spot)   # and whoever is at a machine is watched, politely, over their shoulder
	var there := Arena.fly_way(position, spot) if flies() else spot; var gap := Vector3(there.x - position.x, 0, there.z - position.z); var far := gap.length()
	if flies():
		var a := Net.clock() * .8 * _side + id; var over := there + Vector3(cos(a), 0, sin(a)) * 4.2 + Vector3.UP * 2.7 if there == spot else there
		vel = vel.lerp((over - position).limit_length(1.) * pace * 1.3, 1. - exp(-dt * 3.)); position += vel * dt + _apart() * dt; _turn(_towards(there), 6., dt)
		if Arena.is_under(position): position.y = minf(position.y, Arena.u.ceil - 1.)
		elif Deacon.inside(position): position.y = minf(position.y, Deacon.D.ceil - .9)
		if clock > 1.2 and there == spot and not away and far < k.reach and absf(there.y - position.y) < 4.5 and game.may_attack(self): attack = BITE; go(WINDUP)
		return
	var mine := Arena.zone_under(position, .6)
	if mine < 0: vel = Vector3(vel.x, 0, vel.z); go(FLUNG); return
	if kind in LIONS: _prowl(dt, pace, there, far, gap); return
	if not away and kind in ["fitting", "coat"] and _act(dt, far, there): return
	if kind == "duffel" and not away and clock > .6 and far < k.reach and far > 2. and absf(there.y - position.y) < 7. and (not Town.here(position) or Town.sees(position, there)) and game.may_attack(self): attack = SPIT; go(WINDUP); return
	var theirs := Arena.zone_under(there + Vector3.UP * .2, .4)
	var goal := there; var through := false   # about to go into a trunk, so there's no looking for a way round it
	if theirs >= 0 and theirs != mine:
		var next := Arena.way(mine, theirs, big()); var trunk: int = Arena.door_to(mine, next) if next >= 0 and not big() and not Arena.can_leap(mine, next) else -1
		if trunk >= 0: var d: Dictionary = Doors.all[trunk]; through = position.distance_to(d.foot) < 2.4; goal = d.at.origin if d.flat else d.foot - d.out * .9 if absf((d.at.affine_inverse() * position).x) < .8 else d.foot + d.out * 1.6
		if big() and clock > .6 and trunk < 0:   # it doesn't fit between the boxcars and the cases, so it goes over them
			var over := Town.leap_over(mine, next, position); if over != Vector3.INF: _leap(over); return
		if next >= 0 and trunk < 0 and Arena.on_stairs(mine, next): goal = Arena.stair_goal(mine, next, position, k.r)
		elif next >= 0 and trunk < 0:
			var land := Arena.nearest(next, position, .8 if next else .9) if mine <= Arena.THU else Line.down(mine, next, position); goal = Arena.nearest(mine, land, .5) if mine and not Town.floor_(mine) else land
			var hop := Vector2(land.x - position.x, land.z - position.z).length()
			if clock > .35 and (next > Arena.THU and hop < 17. or hop < 3.6 if mine == 0 or Town.floor_(mine) else Vector2(goal.x - position.x, goal.z - position.z).length() < .7): _leap(land); return
	elif kind == "duffel" and far < 6.: goal = position - gap.normalized() * 3.; goal = Arena.nearest(mine, goal, 1.)
	elif not away and not kind in ["fitting", "coat"] and absf(there.y - position.y) < 2.2 and far < k.reach + (6. if k.mass > 3. else 0.) and game.may_attack(self):
		_choose(far)
		if state == WINDUP: return
	if mine == 0: goal = Arena.by_foot(position, goal)
	elif Town.floor_(mine) and not through: goal = _round(goal, dt)
	var to := Vector3(goal.x - position.x, 0, goal.z - position.z)
	if to.length() < (k.r + .5 if goal == there else .15): to = Vector3.ZERO
	# Round whatever is in the way: sideways, when walking straight at it gets nowhere.
	if mine == 0 and to != Vector3.ZERO:
		var ahead := position + to.normalized() * 1.3; var out := Arena.push_out(Vector3(ahead.x, 0, ahead.z), k.r)
		if out.distance_to(Vector3(ahead.x, 0, ahead.z)) > .05: to = to.normalized().rotated(Vector3.UP, 1.15 * _side)
	if to != Vector3.ZERO and _was.distance_to(position) < pace * dt * .25: _stuck += dt
	else: _stuck = maxf(0., _stuck - dt)
	if _stuck > .8: _side = -_side; _stuck = 0.
	_was = position
	var want := to.normalized() * pace
	vel.x = lerpf(vel.x, want.x, 1. - exp(-dt * 7.)); vel.z = lerpf(vel.z, want.z, 1. - exp(-dt * 7.))
	var step := position + (Vector3(vel.x, 0, vel.z) + _apart()) * dt
	if mine == 0: step = Arena.nearest(0, step, .8) if Vector2(step.x, step.z).length() > Arena.data.ground - .8 and not Arena.on_hill(step, -.8) and not Town.gate(step) else Arena.push_out(step, k.r)
	elif mine > Arena.THU: step = Arena.nearest(mine, step, .3)
	elif mine >= Arena.BOARDS: step = Town.keep(mine, step, k.r, theirs >= 0 and theirs != mine and Arena.on_stairs(mine, Arena.way(mine, theirs, big())))
	elif mine >= Arena.STATION: step = Arena.push_out(step, minf(k.r, .6)) if position.y < -.9 else step
	else: step = Arena.nearest(mine, step, .3)
	position.x = step.x; position.z = step.z; _ground(dt); _turn(atan2(-to.x, -to.z) if to != Vector3.ZERO else _towards(there), 8., dt)

## A place in the half circle behind somebody who plays.
func _to_watch(p: Vector3) -> Vector3: var a: float = target.yaw + (id * 2.4 - floorf(id * 2.4 / 2.6) * 2.6) - 1.3; var r: float = 2.1 + k.r + (id % 3) * .9; var q := p + Vector3(sin(a), 0, cos(a)) * r; return q if Town.clear(q, .4) else p + Vector3(sin(target.yaw), 0, cos(target.yaw)) * r
## Round the houses. The way is only looked for a few times a second.
func _round(goal: Vector3, dt: float) -> Vector3:
	_route_for -= dt; if _route_for <= 0. or _route_to.distance_to(goal) > 1.4 or Vector2(_route.x - position.x, _route.z - position.z).length() < .5: _route_for = .3 + randf() * .12; _route_to = goal; _route = Town.route(position, goal, k.r); _route_ends = _route == goal
	return goal if _route_ends else _route

## The second and third acts choose here. Each coat has a manner of its own, and each manner is a string of moves with an end to wait for.
func _act(dt: float, far: float, there: Vector3) -> bool:
	_worn_for += dt; var level_with := absf(there.y - position.y) < 2.2
	if clock < .15: return false
	if kind == "fitting":
		if _turns >= 2 and _worn_for > 7.: _turns = 0; _worn_for = 0.; game.dress(self, (wears + luck_of(2) + 1) % 3); go(RECOVER); clock = -.5; return true
		match wears:
			0: if level_with and far > 3.: _begin([CHARGE, CHARGE, CHARGE, SLAM]); return true
			1: if far < 16.: _begin([FAN, FAN, WHISTLE] if far > 5. or not level_with else [SPIN, FAN, WHISTLE]); return true
			2: if level_with and far < k.r + 3.4: _begin([CUT, BACK, BACK, SPIN, SLAM]); return true
		if wears == 0 and level_with and far <= 3.: _begin([SPIN, CHARGE, CHARGE]); return true
		return false
	var worn := hp < top_hp * .4
	if level_with and far < 3.2: _begin([[CUT, BACK, BACK], [CUT, BACK, SWEEP], [SWEEP, LUNGE], [CUT, SPIN]][luck_of(4)] + ([LUNGE] if worn else [])); return true
	if level_with and far > 4.5 and far < 10.: _begin([LUNGE, CUT, BACK] if luck_of(2) else [LUNGE, LUNGE] if worn else [LUNGE, SPIN]); return true
	if far >= 6. and far < 13. and clock > .8: _begin([DROP] if luck_of(3) or worn else [FAN]); return true
	return false
## Worn down, it can hardly hold the lamp up.
func limps() -> bool: return kind == "lion" and hp < top_hp * .2
func _go_to(goal: Vector3, pace: float, face: float, dt: float) -> void:
	var to := Vector3(goal.x - position.x, 0, goal.z - position.z); var want := to.normalized() * pace if to.length() > .3 else Vector3.ZERO; vel.x = lerpf(vel.x, want.x, 1. - exp(-dt * 7.)); vel.z = lerpf(vel.z, want.z, 1. - exp(-dt * 7.))
	var step := Arena.push_out(position + (Vector3(vel.x, 0, vel.z) + _apart()) * dt, k.r); position.x = step.x; position.z = step.z; _ground(dt); _turn(face, 9., dt)
## The lions. The great one fights with the lamp-post in its jaws. Of the two, Heads keeps away and does it with ice, and Tails wants to be behind you.
func _prowl(dt: float, pace: float, there: Vector3, far: float, gap: Vector3) -> void:
	_spell -= dt; _blink -= dt; var face := _towards(there); var level_with := absf(there.y - position.y) < 2.4; var behind := Vector3(sin(target.yaw), 0, cos(target.yaw))
	match kind:
		"lion":
			if limps():
				if level_with and far < k.r + 3.4 and clock > .7: _begin([[CUT], [SLAM]][luck_of(2)]); return
				_go_to(there, pace * .42, face, dt); return
			if clock > .4:
				if level_with and far < k.r + 3.3: _begin([[CUT, BACK], [CUT, BACK, SLAM], [SPIN], [SLAM, SPIN], [BACK, CUT, SPIN], [LUNGE]][other(6)]); return
				if level_with and far > 5. and far < 13. and clock > .7: _begin([[LUNGE], [LUNGE, BACK], [DROP]][other(3)]); return
				if not level_with and clock > 1.4: _begin([DROP]); return
			_go_to(there, pace, face, dt)
		"heads":
			if far < 4. and _blink <= 0.:   # gone, and over there
				var way := Vector3(position.x - there.x, 0, position.z - there.z).normalized().rotated(Vector3.UP, 2.2 * _side); game.fx("blink", id, 0); position = Arena.nearest(Arena.WOOD, there + way * 10.5, 1.); if position.distance_to(there) < 6.: position = Arena.nearest(Arena.WOOD, there - way * 10.5, 1.)
				_side = -_side; vel = Vector3.ZERO; yaw = _towards(there); game.fx("blink", id, 0); _blink = 4.6 if not alone else 3.2; _spell = minf(_spell, .3); clock = 0.; return
			if _spell <= 0. and clock > .35 and far < 17.: _spell = (2.1 if not alone else 1.2) + randf() * .8; _even = not _even; _begin([[FAN], [FAN, PILLARS]][luck_of(2)] if _even else [[PILLARS], [PILLARS, PILLARS]][luck_of(2)]); return
			var goal := position - gap.normalized() * 4. if far < 8. else there if far > 13. else position + gap.normalized().rotated(Vector3.UP, 1.5 * _side) * 3.
			if fmod(clock, 2.3) < dt and luck_of(3) == 0: _side = -_side
			_go_to(goal, pace * (1. if far < 8. or far > 13. else .5), face, dt)
		"tails":
			var rel := Vector3(position.x - there.x, 0, position.z - there.z).normalized(); var back := rel.dot(behind)
			if back > .5 and level_with and far < 4.6 and clock > .5: _begin([POUNCE]); return
			if back < .1 and level_with and far < 2.3 and _blink <= 0. and game.may_attack(self): _blink = 2.4; _begin([CUT]); return
			if back > .25: _go_to(there + behind * 2.6, pace, face, dt)
			else: _go_to(there + rel.rotated(Vector3.UP, .75 * _side) * 4.4, pace * (1.15 if alone else 1.), face, dt); if _was.distance_to(position) < pace * dt * .2: _side = -_side
			_was = position
## One of so many, but not the same one twice running.
func other(n: int) -> int:
	var i := randi() % n; if i == _last: i = (i + 1 + randi() % (n - 1)) % n
	_last = i; return i
func luck_of(n: int) -> int: return randi() % n
func _begin(moves: Array) -> void: _turns += 1; _chain = moves; attack = _chain.pop_front(); go(WINDUP)

func _choose(far: float) -> void:
	attack = BITE; _turns += 1
	if kind == "trunk":
		if far < k.reach: attack = SLAM
		elif far > 4.5 and clock > 1.5: attack = CHARGE
		else: return
	elif kind == "wardrobe":
		if clock < .8: return
		if _turns % 4 == 0 and game.living() < 14: attack = CALL
		elif far < k.reach: attack = SLAM
		elif _turns % 2: attack = SPIT
		else: attack = CHARGE
	elif far > k.reach: return
	go(WINDUP)
## What an attack lets loose at the moment it lands.
func _loose() -> void:
	match attack:
		SLAM:
			game.wave(position + forward() * (k.r + .8), 7.5 if kind == "trunk" else 11. if kind == "lion" else 13., k.dmg * .7); game.fx("slam", id, 0)
			if kind == "lion" and hp < top_hp * .55: game.wave_later(.5, self, 11., k.dmg * .6)
			if kind == "wardrobe" and hp < top_hp * .5: game.wave_later(.45, self, 13., k.dmg * .7)
		SPIT:
			var n := 1 if kind == "duffel" else 5
			for i in n:
				var from: Vector3 = position + forward() * (k.r + .3) + Vector3.UP * k.h * (.45 if n == 1 else .6); var to := _aim + Vector3.UP * .8
				if n > 1: to += Vector3(cos(yaw), 0, -sin(yaw)) * (i - 2) * 2.4
				if target and is_instance_valid(target): to += Vector3(target.velocity.x, 0, target.velocity.z) * .25
				var t := clampf(from.distance_to(to) / 14., .5, 1.3); game.shoot(from, (to - from) / t + Vector3.UP * .5 * Shot.G * t, k.dmg * (1. + .08 * (level - 1)))
		FAN:
			var n := 7 if kind == "fitting" else 5
			for i in n: var from: Vector3 = position + forward() * (k.r + .4) + Vector3.UP * 1.3; var to: Vector3 = _aim + Vector3.UP * .8 - from; to = to.rotated(Vector3.UP, (i - (n - 1) / 2.) * .2); var t := clampf(to.length() / 17., .3, 1.); game.shoot(from, to / t + Vector3.UP * .5 * Shot.G * t, k.dmg * .75 * (1. + .08 * (level - 1)))
		PILLARS:
			var spots := PackedVector3Array(); var lead := Vector3(target.velocity.x, 0, target.velocity.z).limit_length(7.) * .55 if target and is_instance_valid(target) else Vector3.ZERO; var turned := randf() * TAU
			for i in (4 if not alone else 6): spots.append(Arena.nearest(Arena.WOOD, _aim + lead + (Vector3.ZERO if i == 0 else Vector3(cos(turned + i * 2.1), 0, sin(turned + i * 2.1)) * (2.6 + .5 * i)), .5))
			game.frost(spots, .85, 1.45, k.dmg * 1.25)
		WHISTLE: game.wave(position, 15., k.dmg * .9); game.wave_later(.85, self, 15., k.dmg * .9); game.wave_later(1.7, self, 15., k.dmg * .9); game.fx("whistle", id, 0)
		SWEEP: game.wave(position, 5., k.dmg * .6)
		DROP: var z := Arena.zone_under(_aim + Vector3.UP * .3); _leap(Arena.nearest(z, _aim, .6) if z >= 0 else Arena.nearest(Town.base(position), position, 1.))
		CALL: for i in 3: game.call_up("snapcase" if i else "hatbox", position + forward() * 1.6)
func _leap(to: Vector3) -> void:
	var top := maxf(position.y, to.y) + 1.1; var up := sqrt(2. * G * (top - position.y)); var t := up / G + sqrt(2. * (top - to.y) / G)
	vel = Vector3((to.x - position.x) / t, up, (to.z - position.z) / t); yaw = atan2(-vel.x, -vel.z); go(LEAP)
func _apart() -> Vector3:
	var push := Vector3.ZERO
	for m in game.monsters.values():
		if m == self or m.flies() != flies(): continue
		var d: Vector3 = position - m.position
		if absf(d.y) > 1.5: continue
		d.y = 0; var room: float = k.r + m.k.r + .1; var l := d.length()
		if l < room: push += (d / l if l > .01 else Vector3(_side, 0, .3)) * (room - l) * 7. * minf(2., m.k.mass / k.mass)
	return push.limit_length(5.)
func _ground(_dt: float) -> void:
	var z := Arena.zone_under(position, .6)
	if z < 0: go(FLUNG); return
	var h := Arena.height(z, position)
	if position.y > h + .4: vel.y = 0.; go(FLUNG); return
	position.y = h
	if z == 0 and Arena.on_ring(position): position = position.rotated(Vector3.UP, Arena.data.ring.turn / 60.)
	if z == Arena.STAIR: position += Arena.belt(position) / 60.
func _settle(dt: float, stop: float) -> void:
	vel = vel.lerp(Vector3.ZERO, 1. - exp(-dt * stop)); position += Vector3(vel.x, 0, vel.z) * dt
	if not flies(): position = Arena.push_out(position, k.r); _ground(dt)
func _turn(to: float, speed: float, dt: float) -> void: yaw = lerp_angle(yaw, to, 1. - exp(-dt * speed))
func _towards(p: Vector3) -> float: return atan2(position.x - p.x, position.z - p.z)

## A blow, on the host. push is a speed; what comes of it depends on the weight.
## nerve strains the clasps, and when they burst it lies open.
func blow(dmg: float, push: Vector3, burn: float, slow: float, stun: float, by: int, nerve := 0.) -> void:
	if not alive(): return
	_pushed_by = by; take(dmg, by)
	if burn > 0.: _burn = maxf(burn, _burn if _burn_for > 0. else 0.); _burn_for = 3.; _burner = by
	if slow > 0.: _slow = slow * (.4 if k.mass > 3. else 1.); _slow_for = 2.5
	if not alive(): return
	var v: Vector3 = push / k.mass
	if nerve > 0. and not (state == STUN and stun_for - clock > .9):
		strain += nerve; _calm = 2.4
		if strain >= toughness(): strain = 0.; stun = maxf(stun, 2.3); game.fx("clasps", id, 0)
	if boss() and stun > 0.:   # only a parry stops one of these
		if stun < 1.5: return
		_chain.clear(); stun = {wardrobe = 1.7, fitting = 1.9, coat = 2.3, lion = 2.2, heads = 1.8, tails = 1.8}[kind] * (2. if kind == "wardrobe" else 1.)
	if absf(v.y) > 6. and not boss():   # up, to be met there, or down. In the air already, it starts afresh, so that it can be kept up
		stun_for = maxf(stun, .45); vel = Vector3(v.x + vel.x * .3, v.y if state != FLUNG else signf(v.y) * maxf(absf(v.y) * .85, 5.), v.z + vel.z * .3); go(FLUNG); return
	if stun > 0. and state != LEAP: stun_for = stun * (.5 if kind == "wardrobe" else 1.); vel = v; go(FLUNG if v.length() > 6. and not flies() else STUN); return
	if state in [LEAP, FLUNG]: vel = vel * .25 + v if v.length() > 4. else vel + v * .5; return
	if v.length() > 5.5 and not flies(): vel = v + Vector3.UP * (4. if v.y < 3. else 0.); stun_for = .3; go(FLUNG)
	elif k.mass < 2. and state != STRIKE: vel = v; stun_for = .22; go(STUN)
	elif k.mass < 5.: vel += v
func toughness() -> float: return k.nerve * (1. + .05 * (level - 1))
func take(dmg: float, by: int) -> void:
	if not alive(): return
	hp -= dmg; game.credit(by, dmg)
	if hp <= 0.: game.slain(self, by)

# What it does to the hero of this copy --------------------------------------------------------

## The damage it does right now to something standing there, or 0. The caller sees to it that each strike counts once.
func hits(p: Vector3, more := 0.) -> float:
	if state != STRIKE: return 0.
	var d := p + Vector3.UP * .7 - chest(); var flat := Vector2(d.x, d.z).length(); var bite: float = k.dmg * (1. + .08 * (level - 1))
	match attack:
		BITE: return bite if flat < k.r + .75 + more and absf(d.y) < k.h * .5 + .8 else 0.
		CHARGE: return bite * 1.1 if flat < k.r + .6 and absf(d.y) < k.h * .5 + .7 else 0.
		CUT, BACK: return bite if clock < .17 and flat < k.r + MOVES[attack].reach + k.get("long", 0.) and absf(d.y) < k.h * .5 + .9 and forward().dot(Vector3(d.x, 0, d.z).normalized()) > .2 else 0.
		SPIN, SWEEP: return bite * 1.1 if clock < .26 and flat < k.r + MOVES[attack].reach + k.get("long", 0.) and absf(d.y) < k.h * .5 + .9 else 0.
		POUNCE: return bite * 1.15 if flat < k.r + .8 and absf(d.y) < k.h * .5 + .8 else 0.
		LUNGE: return bite * 1.2 if flat < k.r + .9 + k.get("long", 0.) * .5 and absf(d.y) < k.h * .5 + .7 else 0.
		SLAM: var f := forward(); return bite if clock < .15 and Vector2(d.x - f.x * k.r, d.z - f.z * k.r).length() < k.r + 1.2 and absf(d.y) < k.h * .5 + .8 else 0.
	return 0.

# Following the host ------------------------------------------------------------------------------

func write(b: StreamPeerBuffer) -> void:
	b.put_u16(id); b.put_16(int(position.x * 200)); b.put_16(int(position.y * 200)); b.put_16(int(position.z * 200)); b.put_u8(int(fposmod(yaw, TAU) / TAU * 255.)); b.put_u8(state | attack << 4); b.put_u8(strike); b.put_u8(ceili(clampf(hp / top_hp, 0., 1.) * 254.)); b.put_u8(int(burning) | int(slowed) << 1); b.put_u8(int(clampf(strain / toughness(), 0., 1.) * 254.))
const BYTES := 14
static func read(b: StreamPeerBuffer) -> Array: return [b.get_u16(), Vector3(b.get_16() / 200., b.get_16() / 200., b.get_16() / 200.), b.get_u8() / 255. * TAU, b.get_u8(), b.get_u8(), b.get_u8(), b.get_u8(), b.get_u8()]
func told(t: float, a: Array) -> void:
	if not _said.is_empty() and _said[-1][0] >= t: return
	_said.append([t, a]); hp = a[5] / 254. * top_hp; strain = a[7] / 254. * toughness()
	if _said.size() > 24: _said.pop_front()
func follow(dt: float) -> void:
	clock += dt
	if _said.is_empty(): return
	var t := Net.shown()
	while _said.size() > 2 and _said[1][0] <= t: _said.pop_front()
	var a: Array = _said[0]; var b: Array = _said[1] if _said.size() > 1 else a; var f := clampf((t - a[0]) / maxf(.001, b[0] - a[0]), 0., 1.) if b != a else 0.
	var p: Vector3 = a[1][1].lerp(b[1][1], f) if a[1][1].distance_to(b[1][1]) < 4. else b[1][1]
	vel = (p - position) / maxf(dt, .001); position = p; yaw = lerp_angle(a[1][2], b[1][2], f); rotation.y = yaw
	var now: Array = b[1] if f > .5 else a[1]
	if now[3] & 15 != state or now[4] != strike: state = now[3] & 15; clock = 0.
	attack = now[3] >> 4; strike = now[4]; burning = now[6] & 1; slowed = now[6] & 2

## This copy does the thinking from now on. It starts from the last thing that was heard, a little dazed.
func adopt() -> void:
	if not _said.is_empty(): var a: Array = _said[-1][1]; position = a[1]; yaw = a[2]; state = a[3] & 15; strike = a[4]; burning = false; slowed = false
	_said.clear(); vel = Vector3.ZERO; target = null; _chain.clear(); wears = game.worn if kind == "fitting" else wears
	if state == DEAD or state == EMERGE: clock = 0.; return
	stun_for = .8; go(FLUNG if not flies() and Arena.zone_under(position, .5) < 0 or position.y > Arena.height(maxi(0, Arena.zone_under(position)), position) + .4 and not flies() else STUN)

# The picture ----------------------------------------------------------------------------------------

## White for a moment when it is hit. The big ones only now and then, or they would be white all the time.
func flash() -> void:
	if not boss(): _flash = .1
	elif _flash < -.45: _flash = .05
func _process(dt: float) -> void:
	if state == DEAD: return
	if boss() and _remarks < 3 and hp < top_hp * (.75 - .25 * _remarks) and state != EMERGE: game.hud.bark(voice(), Tale.BARKS["first" if kind == "wardrobe" and game.round_number % 10 else kind][_remarks], true); _remarks += 1
	_flash -= dt; _embers.emitting = burning; _frost.emitting = slowed
	if _smear: _smear.sample(state == STRIKE and clock < .3 or state == WINDUP and _smear._path.size() > 1 and clock < .05)
	if state == FLUNG and vel.length() > 7. and fmod(clock, .05) < dt: Fx.burst(game, chest(), "dust", 1, .7, .3 + k.r * .2)   # a tail behind what has been knocked for six
	if state == STRIKE and attack in [CHARGE, LUNGE] and fmod(clock, .07) < dt: Fx.burst(game, position - forward() * k.r, "dust", 2, 2.5, .3)
	# The line round it says what it is up to: red and white just before it strikes, embers when it burns, pale when it is slowed.
	var beat := fmod(Net.clock() * 8., 2.) < 1.
	if state == WINDUP or state == STRIKE: Studio.it.rim(self, "warn", 1 if beat else 2, _flash > 0.)
	elif burning: Studio.it.rim(self, "glow" if beat else "coral", 1, _flash > 0.)
	elif slowed: Studio.it.rim(self, "glow2", 1, _flash > 0.)
	elif state == STUN and stun_for > .9 or state == STUN and clock > .5: Studio.it.rim(self, "gold", 2, _flash > 0.)
	else: Studio.it.rim(self, "pale" if kind == "coat" else "", 2, _flash > 0.)
	_figure.scale = _figure.scale.lerp(Vector3.ONE, 1. - exp(-dt * 9.)); var ground := Arena.floor_under(position); _blot.visible = ground > -50.; _blot.global_position = Vector3(position.x, ground + .03, position.z)
	var run := Vector2(vel.x, vel.z).length(); var t := Net.clock() + id * .37; var open := .12 + .05 * sin(t * 3.); var lift := 0.; var lean := 0.; var fat := Vector3.ONE; var roll := 0.
	var wind := clampf(clock / wind(), 0., 1.)
	if state == STRIKE and _shown != strike: _shown = strike; _draw_strike()
	if Studio.it.card(self) and Studio.it.card(self).visible: _springs.step(dt, Transform3D(Basis(Vector3.UP, yaw), position), Arena.wind(chest()))
	if kind in ["fitting", "coat"]: _pose_act(dt, wind, run); return
	if kind in LIONS: _pose_lion(dt, wind, run); return
	match state:
		CHASE, EMERGE:
			if kind in ["snapcase", "purse", "hamper"] and run > .4:   # from corner to corner, landing flat each time
				var hop := absf(sin(t * 7.)); lift = hop * .52 * minf(1., k.r * 1.6); fat = Vector3(1.24 - hop * .36, .7 + hop * .5, 1.24 - hop * .36); lean = .16 * cos(t * 7.) * signf(sin(t * 7.)) - .12; roll = sin(t * 7.) * .17; open = .08 + hop * .5
				var foot := signf(sin(t * 7.)); if foot != _stamp: _stamp = foot; Fx.burst(game, position, "dust", 2, 2., .2)
			elif kind in ["trunk", "duffel"] and run > .4: var side := sin(t * 6.); roll = side * .13; lift = absf(side) * .16; fat = Vector3(1.05 - absf(side) * .08, .94 + absf(side) * .1, 1.05 - absf(side) * .08); lean = -.12; open = .14 + absf(side) * .2
			elif kind == "hatbox": lift = sin(t * 3.4) * .16; roll = sin(t * 1.7) * .16; lean = -.05 * run; open = .15 + .12 * maxf(0., sin(t * 5.)); fat = Vector3(1. - sin(t * 3.4) * .06, 1. + sin(t * 3.4) * .08, 1. - sin(t * 3.4) * .06)
			elif kind != "wardrobe": var b := _wait_about(t, fat); lift = b.lift; roll = b.roll; lean = b.lean; open = b.open; fat = b.fat
			else: fat = Vector3(1. - sin(t * 1.6) * .02, 1. + sin(t * 1.6) * .035, 1. - sin(t * 1.6) * .02); roll = sin(t * .9) * .025
		WINDUP: open = wind * (1.0 if attack != SLAM else .5); lean = wind * .44; fat = Vector3(1. + wind * .15, 1. - wind * .26, 1. + wind * .15); roll = sin(clock * 55.) * .055 * wind; lift = wind * .5 if attack == SLAM and kind == "trunk" else 0.
		STRIKE: open = 1.1 * maxf(0., 1. - clock * 9.) if attack == BITE else 1.; lean = -.45; fat = Vector3(.72, .84, 1.75) if attack in [BITE, CHARGE] and clock < .13 else Vector3(.9, .94, 1.25)
		RECOVER: var pant := sin(t * 11.); open = .3 + .14 * pant; lean = -.08; fat = Vector3(1. - pant * .05, 1. + pant * .07, 1. - pant * .05)   # out of breath
		LEAP: open = .5; fat = Vector3(.8, 1.32, .8) if vel.y > 0. else Vector3(1.12, .88, 1.12); lean = .32 if vel.y > 0. else -.4
		STUN: roll = sin(t * 7.) * .3; lean = cos(t * 7.) * .16; open = .45 + .2 * sin(t * 14.); fat = Vector3(1.08, .9, 1.08)
		FLUNG: roll = clock * 9. * _side; open = .6
	_pose = _pose.lerp(fat, 1. - exp(-dt * 22.)); _body.scale = _pose * (minf(1.18, 1. + .03 * (level - 1)) if kind != "wardrobe" else 1.)
	_body.position.y = lerpf(_body.position.y, lift + (k.h * .4 * absf(sin(roll)) if state == FLUNG else 0.), 1. - exp(-dt * 25.)); _body.rotation.x = lerp_angle(_body.rotation.x, lean * (.35 if kind == "wardrobe" else 1.), 1. - exp(-dt * 16.)); _body.rotation.z = roll
	if _lid: _lid.rotation.x = lerpf(_lid.rotation.x, open * (.95 if kind != "duffel" else .3), 1. - exp(-dt * 26.))
	for n in _parts:
		var p: Node3D = _parts[n]
		if n.begins_with("Wheel"): p.rotation.x -= run * dt / p.position.y
		elif n.begins_with("Wing"): p.rotation.z = sin(t * (26. if state != STRIKE else 5.)) * .85 * (1. if n == "WingL" else -1.)
		elif n.begins_with("Seg"): var i := int(n.right(1)); p.scale = Vector3.ONE * (1. + .2 * sin(t * 6. - i * 1.7) * minf(1., .5 + run)) * Vector3(1, 1, 1. - .25 * wind * float(state == WINDUP) + .3 * float(state == STRIKE))
		elif n.begins_with("Door"): p.rotation.y = lerpf(p.rotation.y, (1.9 if attack in [SPIT, CALL] and state in [WINDUP, STRIKE] else .06 + .04 * sin(t * 2.)) * (-1. if n == "DoorL" else 1.) * -1., 1. - exp(-dt * 7.))
		elif n.begins_with("Arm"): var s := 1. if n == "ArmL" else -1.; var up := 2.6 * wind if state == WINDUP and attack == SLAM else -.35 if state == STRIKE and attack == SLAM else 1.3 if state in [WINDUP, STRIKE] and attack == CHARGE else .25 * sin(t * 2.2 + s); p.rotation.x = lerpf(p.rotation.x, up, 1. - exp(-dt * (28. if state == STRIKE else 8.)))

## Nothing is ever only luggage: it breathes, looks round, snaps at something that isn't there, and hops on the spot. Each at its own time.
func _wait_about(t: float, fat: Vector3) -> Dictionary:
	var b := sin(t * 2.6); var n := int(t / 1.9); var f := fmod(t, 1.9) / 1.9; var up := sin(clampf(f / .3, 0., 1.) * PI); var d := {lift = 0., roll = b * .04, lean = b * .03, open = .14 + .07 * b, fat = fat * Vector3(1. - b * .05, 1. + b * .07, 1. - b * .05)}
	match (n * 7 + id) % 4:
		0: d.lift = up * .3; d.fat = Vector3(1.1 - up * .2, .86 + up * .3, 1.1 - up * .2) if f < .4 else d.fat; d.roll = up * .12
		1: d.open = .14 + .75 * absf(sin(clampf(f / .45, 0., 1.) * PI * 2.)); d.lean = -.14 * up
		2: d.roll = sin(clampf(f / .6, 0., 1.) * TAU) * .22
		3: var q := sin(clampf(f / .5, 0., 1.) * PI); d.lean = .22 * q; d.open = .2 + .5 * q; d.fat = Vector3(1. - .08 * q, 1. + .16 * q, 1. - .08 * q)   # a yawn
	return d
## Puts one of the three coats on, on every copy.
func dress(n: int) -> void:
	wears = n
	for i in 3: for p in ["Coat%d" % i, "Gear%d" % i]: var q: Node3D = _body.find_child(p, true, false); if q: q.visible = i == n
	_hold(); Studio.it.hurry()
func _draw_strike() -> void:
	if not attack in [CUT, BACK, SPIN, SWEEP, LUNGE, POUNCE]: return
	Studio.it.hurry(); Sfx.play("swing_big", position, 1., .8 if kind == "fitting" else 1.15)
	if attack in [LUNGE, POUNCE]: Fx.burst(game, position, "dust", 5, 3.); return
	var at := Node3D.new(); at.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; game.add_child(at); at.position = position + Vector3.UP * (.9 if kind == "fitting" else .75 if kind == "lion" else .1); at.rotation.y = yaw; get_tree().create_timer(.5).timeout.connect(at.queue_free)
	Fx.slash(at, k.r + MOVES[attack].reach + k.get("long", 0.), 150. if attack in [CUT, BACK] else 330., -1. if attack == BACK else 1., "bad", .12 if attack == CUT else -.12 if attack == BACK else 0.)
## Four legs, a neck, a jaw, and whatever is in it.
func _pose_lion(dt: float, wind: float, run: float) -> void:
	var t := Net.clock() + id; var great := kind == "lion"; var weak := limps(); var e := 1. - exp(-dt * 15.); _gait += dt * (2. + run * (1.15 if great else 2.6)); var w := clampf(run / (4. if great else 5.), 0., 1.2); var neck := Vector3(-.1 + sin(t * 1.9) * .1, sin(t * .8) * .22 * (1. - minf(1., w)), 0) + Vector3(sin(_gait * 2.) * .1, 0, 0) * w; var head := Vector3(.08 - sin(t * 1.9) * .06, sin(t * .8 + .7) * .2 * (1. - minf(1., w)), sin(t * 1.3) * .06); var jaw := .12 if great else .04; var lean := 0.; var lift := 0.; var turn := 0.; var roll := 0.; var fat := Vector3.ONE; var crouch := 0.; var front := 0.; var hind := 0.
	match state:
		EMERGE:
			var up := clampf(clock / (1.5 if great else .7), 0., 1.); lift = -1.6 * k.h / 3. * (1. - up); lean = .55 * (1. - up); neck.x = .5 * sin(up * PI); jaw = .9 * sin(up * PI) + jaw
			if great and clock > 1.5: neck.x = .45 * sin((clock - 1.5) * 4.); jaw = .7
		WINDUP:
			e = 1. - exp(-dt * 18.)
			match attack:
				CUT: neck.y = -1.15 * wind; head.y = -.5 * wind; turn = -.3 * wind; crouch = .3 * wind
				BACK: neck.y = 1.15 * wind; head.y = .5 * wind; turn = .3 * wind; crouch = .3 * wind
				SPIN: neck.y = -1.2 * wind; head.y = -.6 * wind; turn = -.8 * wind; crouch = .5 * wind
				SLAM: neck.x = .85 * wind; head.x = .35 * wind; lean = .5 * wind; front = 1.1 * wind; roll = .25 * wind
				LUNGE, POUNCE, DROP: crouch = .85 * wind; neck.x = -.2 * wind; lean = -.08; hind = -.35 * wind; roll = sin(clock * 40.) * .02 * wind
				FAN: neck.x = .5 * wind; jaw = .8 * wind; lean = .15 * wind
				PILLARS: neck.x = .75 * wind; jaw = .55 * wind + .15 * sin(t * 30.); front = .7 * wind; lean = .4 * wind
		STRIKE:
			e = 1. - exp(-dt * 40.); crouch = .2
			match attack:
				CUT: neck.y = 1.1; head.y = .5; turn = .35; roll = -.12
				BACK: neck.y = -1.1; head.y = -.5; turn = -.35; roll = .12
				SPIN: neck.y = -.9; head.y = -.4; turn = clampf(clock / MOVES[SPIN].hit, 0., 1.) * TAU
				SLAM: neck.x = -.75; head.x = -.35; lean = -.25; crouch = .5; front = -.3; roll = .3
				LUNGE, POUNCE: lean = -.1; front = 1.2; hind = -1.1; neck.x = -.1; jaw = .8; fat = Vector3(.9, .92, 1.2)
				FAN, PILLARS: neck.x = -.35; jaw = 1.; crouch = .25; front = -.2
		LEAP: front = 1.1 if vel.y > 0. else .2; hind = -1. if vel.y > 0. else .5; lean = .35 if vel.y > 0. else -.35; neck.x = .2; jaw = .6
		RECOVER: neck.x = -.3; crouch = .25; jaw = .35
		STUN: neck.x = -.55; roll = .1 * sin(t * 9.); crouch = .7; jaw = .5; head.z = .3 * sin(t * 6.)
	if weak: neck.x -= .28; roll += .07 * sin(_gait); crouch = maxf(crouch, .22); jaw = .3
	_pose = _pose.lerp(fat, 1. - exp(-dt * 20.)); _body.scale = _pose; var high: float = _body.get_meta("y") if _body.has_meta("y") else _body.position.y; _body.set_meta("y", high)
	_body.position.y = lerpf(_body.position.y, high + lift - crouch * k.h * .13 + absf(sin(_gait)) * .1 * k.h * w + sin(t * 1.9) * .012 * k.h, 1. - exp(-dt * 16.)); _body.rotation.x = lerp_angle(_body.rotation.x, lean + sin(_gait * 2.) * .075 * w, e); _body.rotation.z = lerpf(_body.rotation.z, roll, e); _body.rotation.y = turn if state == STRIKE and attack == SPIN else lerp_angle(_body.rotation.y, turn, e)
	_legs.Neck.rotation = _legs.Neck.rotation.lerp(neck, e); _legs.Head.rotation = _legs.Head.rotation.lerp(head - Vector3(lean * .5, 0, 0), e); _legs.Jaw.rotation.x = lerpf(_legs.Jaw.rotation.x, -jaw * .55, e)
	for q in [["FL", 0., 1], ["FR", PI, 1], ["BL", PI * 1.1, 0], ["BR", .1, 0]]:
		var s := sin(_gait + q[1]); var c := cos(_gait + q[1]); var drag := .35 if weak and q[0] == "FR" else 1.; var a: float = s * .8 * w * drag + (front if q[2] else hind) + crouch * (.45 if q[2] else -.3); var b: float = (maxf(0., c) * w * drag + crouch * (.95 if q[2] else .75)) * (-1. if q[2] else 1.) - (maxf(0., front) * .8 if q[2] else 0.)   # the front ones fold back under it and the hind ones forward, whatever it is doing
		var up: Node3D = _legs["Leg" + q[0]]; var low: Node3D = _legs["Shin" + q[0]]; up.rotation.x = lerpf(up.rotation.x, a - lean, e); low.rotation.x = lerpf(low.rotation.x, b, e)
	if _shine: _shine.global_position = Transform3D(Basis(Vector3.UP, yaw), position) * ((_figure.global_transform.affine_inverse() * (_legs.Lamp as Node3D).global_transform).origin * 1. + (_figure.global_basis.inverse() * (_legs.Lamp as Node3D).global_basis).orthonormalized() * Vector3(3.9, 0, 0)); _shine.light_energy = 2.6 * clampf(clock - 1.2 if state == EMERGE else 1., 0., 1.) * (1. if not weak or fmod(t * 7., 2.) < 1.5 else .3)
	var foot := signf(sin(_gait)); if great and run > 1. and foot != _stamp: _stamp = foot; Fx.skirt(game, position + forward() * .8, 5, 2.4, .32); Sfx.play("land", position, .5, .5); if game.me() and game.me().position.distance_to(position) < 8.: game.shake(.05)
## Arms, legs and coat-tails for the acts that have them.
func _pose_act(dt: float, wind: float, run: float) -> void:
	var t := Net.clock(); var e := 1. - exp(-dt * 16.); var tall := kind == "fitting"; var foot := signf(sin(t * 5.5)); if tall and run > 1. and foot != _stamp: _stamp = foot; Fx.skirt(game, position + Vector3(cos(yaw), 0, -sin(yaw)) * foot * .5, 5, 2.5, .3); Sfx.play("land", position, .5, .6)
	var right := Vector3(.35 + .14 * sin(t * 2. + 1.), 0, -.2); var left := Vector3(.15 + .2 * sin(t * 2.), 0, .2 + .06 * sin(t * 1.3)); var lean := -.05 - run * .035 + .03 * sin(t * 2.); var turn := 0.; var lift := 0.; var step := t * (5.5 if tall else 8.); var stride := minf(1., run / 3.) * (.95 if tall else .0); var spread := .12 + minf(.5, run * .07); var fat := Vector3.ONE
	match state:
		EMERGE: lift = -2. * maxf(0., 1. - clock / 1.1) if not tall else 0.; right = Vector3(.2, 0, -.1); lean = .5 * maxf(0., 1. - clock)
		WINDUP:
			e = 1. - exp(-dt * 20.); lean = .16 * wind
			match attack:
				CUT: right = Vector3(1.9, -1.5 * wind, 0); turn = -.55 * wind
				BACK: right = Vector3(1.5, 1.5 * wind, 0); turn = .6 * wind
				SPIN, SWEEP: right = Vector3(1.3, -1.9 * wind, 0); left = Vector3(1.2, 1.4 * wind, 0); turn = -1.1 * wind; spread = .5
				LUNGE, CHARGE: right = Vector3(1.0 - .9 * wind, 0, -.2); lean = -.25 * wind; fat = Vector3(1.05, .92, 1.05)
				FAN: right = Vector3(1.6, -.5 * wind, 0); left = Vector3(1.4, .4, 0)
				WHISTLE: left = Vector3(2.7 * wind, -.3, 0); right = Vector3(.3, 0, -.6); fat = Vector3(1. - .05 * wind, 1. + .07 * wind, 1. - .05 * wind)
				SLAM: right = Vector3(2.9 * wind, 0, 0); left = Vector3(2.9 * wind, 0, 0); lean = .25 * wind
				DROP: fat = Vector3(1. + .12 * wind, 1. - .2 * wind, 1. + .12 * wind)
		STRIKE:
			e = 1. - exp(-dt * 45.); lean = -.28; spread = .7
			match attack:
				CUT: right = Vector3(1.4, 1.3, 0); turn = .6
				BACK: right = Vector3(1.4, -1.3, 0); turn = -.6
				SPIN, SWEEP: right = Vector3(1.5, -.9, 0); left = Vector3(1.4, .9, 0); turn = clampf(clock / MOVES[attack].hit, 0., 1.) * TAU; lean = -.1
				LUNGE, CHARGE: right = Vector3(1.55, 0, 0); left = Vector3(1.45 if attack == CHARGE else -.5, 0, .3); lean = -.4
				FAN: right = Vector3(1.6, .5, 0)
				WHISTLE: left = Vector3(2.7, -.3, 0)
				SLAM: right = Vector3(.5, 0, 0); left = Vector3(.5, 0, 0); lean = -.45
		LEAP: right = Vector3(2.7, 0, 0) if vel.y > 0. else Vector3(1.0, 0, 0); left = Vector3(1.8, 0, .7); spread = 1.1; lean = .1 if vel.y > 0. else -.3
		RECOVER: lean = -.12; right = Vector3(.15, 0, -.2)
		STUN: lean = -.42 + .05 * sin(t * 9.); right = Vector3(-.2, 0, -.4); left = Vector3(-.1, 0, .4); lift = -.18; spread = .3
	if state == CHASE: fat *= Vector3(1. - .025 * sin(t * 2.2), 1. + .04 * sin(t * 2.2), 1. - .025 * sin(t * 2.2)); turn += .16 * sin(step) * stride + .07 * sin(t * 1.1)
	_pose = _pose.lerp(fat, 1. - exp(-dt * 20.)); _body.scale = _pose; _body.position.y = lerpf(_body.position.y, lift + absf(sin(step)) * .22 * stride + (0. if tall else .12 + .11 * sin(t * 2.2)), 1. - exp(-dt * 14.)); _body.rotation.x = lerp_angle(_body.rotation.x, lean, e)
	_body.rotation.y = turn if state == STRIKE and attack in [SPIN, SWEEP] else lerp_angle(_body.rotation.y, turn, e)
	for n in _parts:
		var p: Node3D = _parts[n]
		if n == "ArmR": p.rotation = p.rotation.lerp(right, e)
		elif n == "ArmL": p.rotation = p.rotation.lerp(left, e)
		elif n.begins_with("Leg"): p.rotation.x = lerpf(p.rotation.x, sin(step) * stride * (1. if n == "LegL" else -1.), e)
		elif n == "Hat": p.position.y = 2.08 + .07 * maxf(0., sin(t * 2.2 + .6)) + (.2 if state == LEAP else 0.); p.rotation.z = .16 * sin(t * 1.4)
		elif n == "Tag": p.rotation.z = .35 * sin(t * 2.7) * (1. + run * .1)
		elif n.begins_with("Tail"): var i := int(n.right(1)); p.rotation.x = lerpf(p.rotation.x, -spread - .1 * sin(t * 4. + i * 1.9), 1. - exp(-dt * 9.))
## Lets go of everything, as the game shuts down.
static func tidy() -> void: _models = null; _lions = null
