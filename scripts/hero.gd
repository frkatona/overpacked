class_name Hero
extends CharacterBody3D
## A traveller. Your own is moved here, at once, with no waiting for the host. Everybody else's glides along behind what their copy says.

const SPEED := 6.9
const JUMP := 9.7
const G := 25.
const PARRY := .2
var game: Node
var peer := 1
var seat := 0
var title := ""
var mine := false
var down := false
var hp := 100.
var top_hp := 100.
var stamina := 100.
var stats: Dictionary
var held := 0
var guard_held := 0
var yaw := 0.
var riding := -1
var _rode := -9.           # when it last carried us
# What the keys ask for. The test bot fills these in too.
var move := Vector2.ZERO
var look := 0.
var jump_down := false
var jump_now := false
var attack_now := false
var block_down := false
var dash_now := false
var plunge_now := false

var _coyote := 0.
var _jump_soon := 0.
var _air_jumps := 0
var _dash := 0.
var _dash_wait := 0.
var _dash_dir := Vector3.ZERO
var rolls := false          # this one is a roll along the ground, and not a dart
var _safe := 0.
var _swing := -1.      # time into a swing, or -1
var _combo_rest := 0.
var _again := false
# In time: every swing has a beat, a little before its end. Whoever presses on it goes straight on to the next, which hits harder for as long as that lasts.
const EARLY := .085        # seconds either side that still count
const LATE := .095
var grip := "shield"       # what the hands do: see moves.gd
var streak := 0            # how many in a row were in time
var marks := {what = "", age = 9., n = 0}   # what the last press was, for the ring on the screen
var _move := {}
var _string := -1          # how far along the string of moves
var _since := 9.           # since this swing began, and on past its end
var _long := .4
var _beat_at := 0.
var _early := false        # pressed too soon, so this one is not in time any more
var _timed := false
var _clean := false        # every one since the first of this string was in time
var _landed_one := false
var _clapped := false
var _riposte := 0.         # just parried: the next is in time whenever it comes
var _aim := 0.             # which way the blow goes, which in the air isn't always the way you face
var _aerials := 0
var _spiked := {}
var _claps := 0            # blows in time, for the thunder
var _wrath := 0.           # since a parry: an answer
var _fresh_dash := 0.      # since a dash
var _lent := 0.            # healing on its way to friends
var _ached := -9.          # when it last hurt
var _kept := false         # still here, once a round
var boons := [0., 0., 0.]   # how much longer: faster feet, faster hands, less waiting
var _picked := false       # the player has chosen a grip, so the pack doesn't
var _struck := {}
var raised := 0.       # how long the shield has been up
var blocking := false
var _tired := 0.
var _stagger := 0.
var plunging := false
var _plunge_from := 0.
var _hang := 0.
var gliding := false
var _revived := false
var _on_floor := true
var _loose := []       # for every sword not in hand: {wait, fly, to}
var _spare := []       # for every shield not in hand: seconds until it is ready again
var _timers := []
var _bashed := {}
var _knock := Vector3.ZERO

var _said := []
var line := Track.new(1. / 30.)   # how their news comes in
var _side := 0             # whose ground was last underfoot: the yard's, Wednesday's or Thursday's
var _t := 0.
var _model: Node3D
var _n := {}
var _blade: Node3D
var _guard: Node3D
var _orbit: Node3D
var _turned: Node3D
var _blot: MeshInstance3D
var _smear: Smear
var _trails := {}       # behind the swords that fly by themselves
var _shown_kit := ""
var _swing_shown := -1.
var _swing_long := .4
var _shown_move := {}
var _blade2: Node3D
var _smear2: Smear
var stance: Stance
var kneel := -1.            # for how long, before the shrine, or -1
var _asked := false
var fin: Finish            # the end of a string, while it lasts
var _fin_wait := 0.
var _bend := 1.
var _tip := 0.
var _size := Vector3.ONE
var _flash := 0.
var _springs: Spring
var _doors_wait := 0.   # just been through a trunk
var flung := 0.         # how much longer the air does the steering
var playing := -1         # which machine at Deacon Possum's they're at
var hat := false
var halo := false
var _crown: Node3D
var _faced := INF         # which way the car looked in the last picture
var aboard := false     # goes where the train goes
var _local := Vector3.ZERO   # and where that is, from its nose
var _sway := 0.
static var _gear: Node

func _ready() -> void:
	collision_layer = 2; collision_mask = 1 | 4; floor_snap_length = .35; floor_max_angle = deg_to_rad(50); platform_floor_layers = 0; platform_wall_layers = 0; safe_margin = .02
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = .32; s.height = 1.35; c.shape = s; c.position.y = .675; add_child(c)
	if not mine: c.disabled = true; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	stance = Stance.new(self); _model = load("res://models/hero.glb").instantiate()
	for n in ["Hips", "Torso", "Head", "ArmL", "ArmR", "LegL", "LegR", "HandL", "HandR"]: _n[n] = _model.find_child(n)
	_n.rest = _n.Hips.position; _springs = Spring.of(_model); Look.dress(_model, true, {"Tint": Look.seat(seat)}); Studio.it.take(self, _model, .8, 2.5, true); _smear = Smear.make(_model, "pale", true, .11); _smear2 = Smear.make(_model, "pale", true, .11)
	_orbit = Node3D.new(); add_child(_orbit); _turned = Node3D.new(); _turned.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_turned); _blot = blot(self, .42)
func _exit_tree() -> void:
	if fin: fin.end()
	Studio.it.leave(self); for t in _trails.values(): if is_instance_valid(t): t.queue_free()
## The dark spot on the ground beneath somebody, which is how you tell where a jump will come down.
static func blot(to: Node3D, r: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = .03; c.radial_segments = 14; c.rings = 1; m.mesh = c; m.material_override = Look.world("ink"); m.top_level = true; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; to.add_child(m); return m
static func gear(id: String, in_studio := false) -> Node3D:
	if _gear == null: _gear = load("res://models/gear.glb").instantiate()
	var g := _gear.find_child(id) if id != "" else null
	if g == null: return Node3D.new()
	var d: Node3D = g.duplicate(); d.position = Vector3.ZERO; return Look.dress(d, in_studio)

## Swords and shields as {swords: [ids], shields: [ids]}: all that others need to know of a pack to draw it.
func kit() -> Dictionary: return {swords = stats.swords.map(func(s): return s.id), shields = stats.shields.map(func(s): return s.id)}
func equip(s: Dictionary) -> void:
	stats = s; top_hp = s.get("hp", 100.)
	if mine: held = clampi(held, 0, s.swords.size() - 1); guard_held = clampi(guard_held, 0, maxi(0, s.shields.size() - 1)); if not _picked or not grip in grips(): _picked = false; grip = natural()
	_loose.clear(); _spare.clear(); _timers.clear(); _shown_kit = ""
	for i in s.swords.size(): _loose.append({wait = 1.5 + i * .5, fly = -1., to = 0})
	for i in s.shields.size(): _spare.append(0.)
	if s.has("timers"): for i in s.timers.size(): _timers.append(s.timers[i].every * (.5 + .13 * i))
## Has the dead man's handle.
func driving() -> bool: return aboard and Train.driver == peer
## Where whoever is on the train is in this picture, and not only in the last step: at that speed it makes half a metre.
func carry() -> void:
	if not aboard or not mine: return
	position = Train.world(_local, Train.seen); var way := Train.heading(position, Train.seen); var to := atan2(-way.x, -way.z)
	if _faced != INF: var by := angle_difference(_faced, to); yaw += by; look += by; game.yaw += by   # it turns, and whoever stands on it turns with it
	_faced = to
## What this one has on file, on every copy: their own in the pack's sums, the others' as they last said.
func has(k: String) -> bool: return stats.get("skill", {}).has(k)
## Whether somebody near stands with me who has it, or I do.
func beside(k: String) -> bool: return game.heroes.values().any(func(o): return (o == self or not o.down and o.visible and o.position.distance_to(position) < 9.) and o.has(k))
## Something for me and whoever is near: healing, and quick hands and feet. The others hear of it, and each looks whether it reaches them.
func lend(n: float, quick := false) -> void: game.did("lend", int(n * 10.), int(quick))
func lent(n: float, quick: bool) -> void:
	if down: return
	if n > 0.: heal(n, true, false)
	if quick: boons[0] = maxf(boons[0], 4.); boons[1] = maxf(boons[1], 4.); Sfx.play("boon", null, .5); Fx.ring(game, position + Vector3.UP * .2, 1.6, "gold:2", .3)
## A blow all round, that isn't a swing.
func _round_blow(at: Vector3, r: float, dmg: float, push: float, stun: float, sound: String, but := -1) -> void:
	var hits := []; for m in game.monsters.values():
		var d: Vector3 = m.position - at; if m.id != but and m.alive() and Vector2(d.x, d.z).length() < r + m.k.r and absf(d.y) < 3.4: hits.append({id = m.id, dmg = dmg * randf_range(.93, 1.07), push = (Vector3(d.x, 0, d.z).normalized() + Vector3.UP * .4) * push, burn = 0., slow = 0., stun = stun, crit = false})
	game.strike(hits, sound)
## What comes with the end of a string that was in time all through.
func _string_ends(dmg: float) -> void:
	if has("ring"): Fx.ring(game, position + Vector3.UP * .4, 4.6, "coral:2", .35); game.did("rings", 46, 0); _round_blow(position, 4.6, dmg * .7, 7., .2, "bang")
	if has("encore"): lent(8., true); lend(8., true)
## Something I burst hurts what is beside it.
func popped(at: Vector3) -> void:
	if not has("pop"): return
	get_tree().create_timer(.13, false).timeout.connect(func(): if game.live() and not down: Fx.ring(game, at + Vector3.UP * .4, 2.9, "coral:2", .22); _round_blow(at, 2.9, (13. + 2. * game.round_number) * stats.all, 5., 0., ""))
func body_at() -> Vector3: return get_global_transform_interpolated().origin if mine and not aboard else global_position
func _off() -> void: _faced = INF; if aboard: aboard = false; if mine: physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT; reset_physics_interpolation()
func fresh(at: Vector3) -> void:
	if fin: fin.end()
	_off(); boons = [0., 0., 0.]; kneel = -1.; if mine and game.arena.deacon: game.arena.deacon.leave()
	hp = top_hp; stamina = 100.; down = false; _revived = false; _kept = false; _claps = 0; _wrath = 0.; _fresh_dash = 0.; _lent = 0.; velocity = Vector3.ZERO; position = at; plunging = false; _swing = -1.; riding = -1; _safe = 1.; _knock = Vector3.ZERO; yaw = atan2(at.x, at.z) if not Town.here(at) else Town.facing(Town.side_at(at)); look = yaw; _side = Town.side_at(at); _said.clear(); reset_physics_interpolation(); streak = 0; _string = -1; _since = 9.; _beat_at = 0.; _riposte = 0.
## Put down somewhere else, as they are.
func whisk(at: Vector3, face: float) -> void:
	_off(); position = at; velocity = Vector3.ZERO; plunging = false; _swing = -1.; _dash = 0.; riding = -1; _safe = maxf(_safe, 1.6); yaw = face; look = face; game.yaw = face; _said.clear(); reset_physics_interpolation()
func sword() -> Dictionary: return stats.swords[clampi(held, 0, stats.swords.size() - 1)]
## What is between you and a blow: the shield if there's one in hand, or else the sword, which stops less and tires more, but parries as well as anything.
func shield() -> Dictionary:
	if grip == "shield" and stats.shields.size(): return stats.shields[clampi(guard_held, 0, stats.shields.size() - 1)]
	var s := sword(); if s.id == "": return {}
	return {id = "", level = s.get("level", 1), block = {one = .45, two = .6, pair = .4}.get(grip, .45), tire = 1.5 * (.65 if has("arm") else 1.), window = (.035 if grip == "one" else .0) + (.06 if has("eye") else 0.), bash = .7, thorns = 14. if has("bristle") else 0., ring = 0., mirror = 1.}
## The sword in the other hand, or -1.
func other() -> int: return (held + 1) % stats.swords.size() if grip == "pair" and stats.swords.size() > 1 else -1
## What the hands could do with what's in the pack.
func grips() -> Array:
	var a := []; if stats.shields.size(): a.append("shield")
	a.append("one"); if sword().id != "": a.append("two")
	if stats.swords.size() > 1: a.append("pair")
	return a
## What they do if nobody says: a shield if there is one, both hands for the long and heavy. Two swords only for whoever asks, since the second can't fight by itself then.
func natural() -> String: return "shield" if stats.shields.size() else "two" if sword().get("time", .4) > .5 else "one"
func next_grip() -> void:
	var a := grips(); if a.size() < 2 or _swing >= 0.: return
	grip = a[(a.find(grip) + 1) % a.size()]; _picked = true; _string = -1; streak = 0; _beat_at = 0.; blocking = false; Sfx.play("grip"); game.hud.call_out(Moves.NAMES[grip], "pale"); game.did("grip", 0, 0)
func forward() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func next_sword(d := 1) -> void:
	if stats.swords.size() > 1 and _swing < 0.: held = posmod(held + d, stats.swords.size()); _string = -1; Sfx.play("pick")
func next_shield() -> void: if stats.shields.size() > 1: guard_held = (guard_held + 1) % stats.shields.size(); Sfx.play("pick")

# Your own ---------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	if not mine or stats.is_empty() or game.waiting: return
	_ride()
	if game.stopped(): return   # held for the blink of a blow; what is pressed meanwhile is kept
	for i in 3: boons[i] = maxf(0., boons[i] - dt)
	_safe -= dt; _dash_wait -= dt * (2.4 if boons[2] > 0. else 1.); _tired -= dt; _stagger -= dt; _combo_rest -= dt; _jump_soon = .12 if jump_now else _jump_soon - dt
	_fin_wait -= dt; _wrath -= dt; _fresh_dash -= dt
	if fin: _finishing(dt); return
	if kneel >= 0.: _pray(dt)
	var able: bool = kneel < 0. and not down and _stagger <= 0. and game.free_to_move() and not driving() and playing < 0
	var on := is_on_floor()
	if on: _coyote = .1; _air_jumps = stats.jumps; gliding = false; _aerials = 0
	else: _coyote -= dt
	# The shield
	var g := shield(); var up: bool = able and block_down and not g.is_empty() and _dash <= 0. and _swing < 0. and not plunging and stamina > 0.
	if up and not blocking: raised = 0.; Sfx.play("pick", null, .5, .7)
	blocking = up; raised += dt
	if _tired <= 0. and not (blocking and raised > .4): stamina = minf(100., stamina + 34. * dt)
	# Running
	var pace: float = SPEED * stats.speed * (1.35 if boons[0] > 0. else 1.) * ((.68 if has("arm") else .45) if blocking else {two = .55, one = .85, pair = .8}.get(grip, .72) if _swing >= 0. and on else 1.)
	var want: Vector3 = Vector3(move.x, 0, move.y).rotated(Vector3.UP, look).limit_length(1.) * pace if able else (Shrine.knees() - position) * Vector3(4, 0, 4) if kneel >= 0. else Vector3.ZERO
	if on: flung = 0.
	flung -= dt; var grip := 13. if on else 4.5 if flung <= 0. else .7
	if not driving(): velocity.x = lerpf(velocity.x, want.x, 1. - exp(-dt * grip)); velocity.z = lerpf(velocity.z, want.z, 1. - exp(-dt * grip))
	# Dashing: you can't be hurt while it lasts
	if dash_now and able and _dash_wait <= 0. and not plunging:
		rolls = on and not (block_down and not g.is_empty()); _dash = .3 if rolls else .18; _dash_wait = .56 if has("again") else .85; _fresh_dash = .95; _safe = maxf(_safe, .4 if rolls else .24); if rolls: stance.rolled()
		_dash_dir = (want.normalized() if want.length() > .5 else forward()); _bashed.clear(); _swing = -1.; Sfx.play("dash"); _whoosh(_dash_dir); game.did("dash", int(rolls), 0)
		if block_down and not g.is_empty(): _dash = .24; _dash_dir = Vector3(-sin(look), 0, -cos(look))
	if _dash > 0.:
		_dash -= dt; velocity = _dash_dir * (11.4 if rolls else 17.); if rolls and not on: velocity.y = -4.   # as far as ever, in more time
		yaw = atan2(-_dash_dir.x, -_dash_dir.z)
		if block_down and not g.is_empty(): blocking = true; _bash(g)
		elif has("slip"): _slip()
		if _dash <= 0.: velocity = _dash_dir * SPEED
	# Up and down
	if _jump_soon > 0. and able and not plunging and (_coyote > 0. or _air_jumps > 0):
		var first := _coyote > 0.
		if not first: _air_jumps -= 1; Fx.ring(game, position, .8, "pale:2", .25)
		velocity.y = JUMP * sqrt(stats.jump) * (1. if first else .94); _jump_soon = 0.; _coyote = 0.; riding = -1; _dash = 0.; if first: Fx.skirt(game, position, 6, 2.5, .24)
		Sfx.play("jump", null, 1., 1. if first else 1.25); stance.jumped(not first); game.did("jump", int(not first), 0)
	if plunge_now and able and not on and not plunging and _coyote <= 0.: plunging = true; _hang = .13; _plunge_from = position.y; _swing = -1.; _dash = 0.; _spiked.clear()
	if plunging:
		_plunge_from = maxf(_plunge_from, position.y); _hang -= dt; velocity = Vector3(want.x * .35, 2. if _hang > 0. else -25., want.z * .35); _spike()
	elif _dash <= 0.:
		var pull := G * (1.3 if velocity.y < 0. else 1.75 if not jump_down and velocity.y > 3. and velocity.y < JUMP * 1.2 else 1.)
		velocity.y = maxf(velocity.y - pull * dt, -26.)
		gliding = stats.glide and jump_down and velocity.y < -1.5 and not on and able
		if gliding: velocity.y = lerpf(velocity.y, -2.3, .25)
	velocity += _knock; _knock = Vector3.ZERO
	if _swing < 0. and _dash <= 0. and able:
		if blocking: yaw = lerp_angle(yaw, look, 1. - exp(-dt * 20.))
		elif want.length() > .4: yaw = lerp_angle(yaw, atan2(-want.x, -want.z), 1. - exp(-dt * 14.))
	var falling := velocity.y; var was := position
	move_and_slide()
	if is_on_floor() and not _on_floor: _landed(falling)
	_on_floor = is_on_floor(); _find_ride(); _pads(); if _on_floor and not aboard: _side = Town.side_at(position)
	_doors_wait -= dt; if _doors_wait <= 0.: var i := Doors.entered(was, position, velocity.y < 1.5); if i >= 0: _go_through(i)
	if position.y < -9.: _fell()
	if game.fighting() and not down: game.arena.wood.pick(self); if game.arena.wood.entered(was, position): game.wood_ask("in")
	_board(); if not down and not aboard and Train.state(Train.felt).y > .8 and Arena.train_hits(position, Train.felt): _run_over()
	if flung > 0. and not aboard and velocity.length() > 9. and Engine.get_physics_frames() % 3 == 0: Fx.sparks(game, position + Vector3.UP * .8, -velocity, "pale:2", 3, 7., .22, 12.)
	if able or _swing >= 0.: _swords(dt, able)
	if not down and game.phase == game.PACK and hp < top_hp and Net.real() - _ached > 3.: hp = minf(top_hp, hp + top_hp * .25 * dt)   # of an evening one gets over things
	if not down and game.live():
		_threats()
		if stats.regen > 0.: heal(stats.regen * dt, false)
		_by_themselves(dt)
	jump_now = false; attack_now = false; dash_now = false; plunge_now = false

## Down on one knee before the saint. Anything else you do gets you up again, and so does being hit.
func kneel_down() -> void: kneel = 0.; _asked = false; _swing = -1.; blocking = false; Sfx.play("kneel", null, .8); game.did("kneel", 1, 0)
func get_up() -> void: if kneel >= 0.: kneel = -1.; if mine: game.did("kneel", 0, 0)
func _pray(dt: float) -> void:
	if down or move.length() > .4 or jump_now or dash_now or attack_now or block_down or not game.fighting(): get_up(); return
	kneel += dt; var to: float = Shrine.towards(); yaw = lerp_angle(yaw, to, 1. - exp(-dt * 9.)); game.yaw = lerp_angle(game.yaw, to - .16, 1. - exp(-dt * 4.)); game.pitch = lerpf(game.pitch, -.15, 1. - exp(-dt * 4.))
	if kneel >= Shrine.LONG and not _asked: _asked = true; game.light_ask()
	if kneel > Shrine.LONG + 2.2: get_up()
## While a string is being ended nothing else is asked of anybody.
func _finishing(dt: float) -> void:
	var f := fin; velocity = f.drive(dt, Vector3(velocity.x, velocity.y - G * dt, velocity.z)); var falling := velocity.y; move_and_slide()
	if is_on_floor() and not _on_floor: _landed(falling)
	_on_floor = is_on_floor(); riding = -1; f.step(dt)
	if position.y < -9.: _fell()
	if f.over: fin = null; _fin_wait = Finish.WAIT; _safe = maxf(_safe, .3); _since = 0.; _long = .3; _beat_at = .28; _early = false; _landed_one = true; _combo_rest = .5; _string = -1; _swing = -1.   # and that's a beat to go on from
	if game.live(): _by_themselves(dt)
	jump_now = false; attack_now = false; dash_now = false; plunge_now = false
## The end of a string, if there's something to end it on.
func _finish(kind: String) -> bool:
	if _fin_wait > 0. or aboard or not game.live(): return false
	var m := near(Finish.FAR[kind]); if m == null: return false
	streak = mini(9, streak + 1); _again = false; _swing = -1.; _swing_shown = -1.; _dash = 0.; _beat_at = 0.; yaw = look; marks = {what = "time", age = 0., n = streak}; fin = Finish.start(self, kind, m.id); _string_ends(sword().dmg * 1.4); game.did("finish", Finish.ALL.find(kind), m.id | streak << 16); return true
## Lifts and the carousel take you along. Their movement is worked out, not felt, so it is the same for everybody.
func _ride() -> void:
	var t := Net.now(); var past := t - _rode; if past <= 0. or past > .5: past = get_physics_process_delta_time()   # as long as it has really been, so that nobody slips when the PC stumbles
	_rode = t; var s := Train.state(Train.felt); collision_mask = 5 | (8 if aboard or s.x != INF and s.y < 4. else 0)
	if aboard:
		position = Train.world(_local, Train.felt); var way := Train.heading(position, Train.felt)
		if _on_floor and not driving() and _local.y > 2.4: velocity -= Train.rightward(position, Train.felt) * Line.bent(s.x - _local.z) * s.y * s.y * .5 * past   # on the roof, the bends are for you to hold on in
		if _on_floor and not driving(): velocity -= way * s.z * 1.9 * past   # it goes, and you'd have stayed; it stops, and you'd have gone on
		if _on_floor and absf(s.z - _sway) > 5.5 and s.y > 1. and not driving() and not down: _stagger = maxf(_stagger, .22); stance._squash = maxf(stance._squash, .16); velocity -= way * signf(s.z - _sway) * 2.2
		_sway = s.z
		if driving(): var goal := Train.world(Vector3(-.02, Train.FLOOR, 1.42), Train.felt); velocity = Vector3((goal.x - position.x) * 9., velocity.y, (goal.z - position.z) * 9.); yaw = lerp_angle(yaw, atan2(-way.x, -way.z), .2)
		return
	if riding >= 0: position += Arena.mover_at(riding, t) - Arena.mover_at(riding, t - past)
	elif _on_floor and Arena.on_ring(position): position = position.rotated(Vector3.UP, Arena.data.ring.turn * past)
	elif _on_floor: position += (Arena.belt(position) + Shrine.loose(position)) * past
## Into one trunk and out of the other, as fast as before.
func _go_through(i: int) -> void:
	var o := Doors.out_of(i, position, velocity); _doors_wait = .3; position = o.at; velocity = o.v; plunging = false; _dash = 0.; riding = -1; _coyote = 0.; _air_jumps = stats.jumps; _safe = maxf(_safe, .35)
	if o.face != null: yaw = o.face; look = yaw; game.yaw = yaw
	else: yaw += o.turn; look += o.turn; game.yaw += o.turn; _dash_dir = _dash_dir.rotated(Vector3.UP, o.turn)
	flung = 1.5 if velocity.length() > 8. else 0.; reset_physics_interpolation(); Studio.it.hurry(); game.arena.doors.ripple(i); game.did("door", i, 0)
## Onto the train and off it again. Whoever gets off keeps its speed.
func _board() -> void:
	var s := Train.state(Train.felt); var on := Train.holds(position, Train.felt)
	if on and not aboard and s.y < 7.: aboard = true; _sway = s.z; velocity -= Train.heading(position, Train.felt) * s.y; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; Sfx.play("land", position, .5, .8); riding = -1
	elif aboard and not on:
		_off(); velocity += Train.heading(position, Train.felt) * s.y; if s.y > 4.: flung = 1.1; _safe = maxf(_safe, .8)
	if aboard: _local = Train.local(position, Train.felt); if _local.length() > 60.: _off()
## The 11:40 doesn't stop.
func _run_over() -> void:
	if _safe > 0.: return
	var way := Train.heading(position, Train.felt); var hard := clampf(Train.state(Train.felt).y / 25., .3, 1.3); velocity = (way * 13. + Train.rightward(position, Train.felt) * 9.) * maxf(.6, hard) + Vector3.UP * 9. * minf(1., .5 + hard * .5); flung = 1.; plunging = false; _swing = -1.; _dash = 0.; game.shake(.5); Fx.sparks(game, position + Vector3.UP, velocity, "gold:2", 18, 15., .26, 50.); Fx.papers(game, position + Vector3.UP, velocity * .5, 6); game.impact(position + Vector3.UP, 2)
	_safe = 1.; game.hud.say("That was the 11:40"); if game.phase in [game.PACK, game.FIGHT]: _lose(28. * hard)
func _find_ride() -> void:
	riding = -1
	if not _on_floor or aboard: return
	for i in get_slide_collision_count():
		var k: int = game.arena.movers.find(get_slide_collision(i).get_collider())
		if k >= 0 and get_slide_collision(i).get_normal().y > .6: riding = k
func _pads() -> void:
	for p in Arena.data.pads:
		var low: float = p.get("y", 0.); if velocity.y <= 1. and position.y - low < p.top + .12 and position.y - low > -.3 and Vector2(position.x - p.x, position.z - p.z).length() < p.r:
			velocity.y = p.up * sqrt(stats.jump); _air_jumps = stats.jumps; plunging = false; _coyote = 0.; p.node.scale.y = .35; Sfx.play("pad", position); game.did("pad", 0, 0); game.arena.pads.used(position)
func _landed(falling: float) -> void:
	if _swing >= 0. and _move.get("air", false): _swing = -1.; _combo_rest = .45; _string = -1   # the beat stands, so it can be carried on from the ground
	if falling < -6.: Sfx.play("land", null, clampf(-falling / 24., .3, 1.)); Fx.skirt(game, position, clampi(int(-falling * .6), 5, 14), clampf(-falling * .28, 2., 7.), clampf(-falling * .02, .22, .42))
	if not plunging: return
	plunging = false; _safe = maxf(_safe, .15); _stagger = .12
	var drop := clampf(_plunge_from - position.y, 0., 12.); var s := sword(); var r := (2.5 + drop * .12) * (1.45 if has("quake") else 1.); var hits := []
	for m in game.monsters.values():
		var d: Vector3 = m.position - position; var flat := Vector2(d.x, d.z).length()
		if m.alive() and flat < r + m.k.r and absf(d.y) < 2.: hits.append(_blow(m, s.dmg * (.9 + drop * .32) * stats.plunge * (1.35 if has("quake") else 1.), (Vector3(d.x, 0, d.z).normalized() * 5. + Vector3.UP * 5.) * (1. + drop * .06), s, .5))
	game.strike(hits, "hit_big"); game.did("plunge", int(r * 10.), 0); game.shake(.2 + drop * .05)
	_move = Moves.air("down"); _since = 0.; _long = .4; _beat_at = .3; _early = false; _landed_one = not hits.is_empty(); _combo_rest = .7; _string = -1   # and that is a beat to go on from too
func _fell() -> void:
	_off(); velocity = Vector3.ZERO; plunging = false; position = Town.foot(seat, _side) if _side else Vector3(0, Arena.data.tower.top + .1, 0) if game.candle.is_empty() else Shrine.top_step(); _safe = 1.6; reset_physics_interpolation(); game.fell()
	if game.phase in [game.PACK, game.FIGHT]: _lose(15.)

# Swords ----------------------------------------------------------------------------------------

func _blow(m: Monster, dmg: float, push: Vector3, s: Dictionary, stun := 0.) -> Dictionary:
	var crit: bool = randf() < s.crit or (m.state == Monster.STUN and m.stun_for > .9)
	if s.leech > 0.: heal(s.leech)
	if beside("march"): dmg *= 1.125
	if _wrath > 0.: dmg *= 1.5
	if has("hang") and not _on_floor: dmg *= 1.33
	return {id = m.id, dmg = dmg * (2. if crit else 1.) * randf_range(.93, 1.07), push = push, burn = s.burn, slow = s.slow, stun = stun, crit = crit}
## How long either side of the beat still counts. With one hand on one sword there's a little more to spare.
func _room() -> float: return 1.35 if grip == "one" else 1.
func on_beat() -> bool: return _riposte > 0. or _beat_at > 0. and not _early and _since >= _beat_at - EARLY * _room() and _since <= _beat_at + LATE * _room()
## How near the beat is: 0 as the swing begins, 1 on it. Below 0 when there's none to wait for.
func beat() -> float: return -1. if _beat_at <= 0. or _since > _beat_at + LATE * _room() else _since / _beat_at
## The sword in hand; or two of them, as one.
func _steel() -> Dictionary:
	var s := sword(); var i := other(); if i < 0: return s
	var o: Dictionary = stats.swords[i]; var d := s.duplicate(); d.dmg = s.dmg * .62 + o.dmg * .5; d.time = maxf(.34, (s.time + o.time) * .5); d.reach = maxf(s.reach, o.reach); d.arc = maxf(s.arc, o.arc)
	for k in ["burn", "slow", "leech", "crit"]: d[k] = maxf(s[k], o[k])
	return d
## Which attack it is in the air: the way you push, seen from the camera. Not pushing, it's round about; with jump held, or looking up, it's overhead.
func way() -> String:
	if game.pitch > .24: return "up"
	if move.length() < .35: return "up" if jump_down else "still"
	return "fore" if -move.y >= absf(move.x) * .8 else "back" if move.y >= absf(move.x) * .8 else "side"
func _begin(timed: bool) -> void:
	var s := _steel(); var airborne := not is_on_floor() and _coyote <= 0.; var goes_on := timed or _combo_rest > 0. or _swing >= 0.
	if timed and _landed_one and not airborne and _clean and streak >= 1 and _string >= 1 and _string == Moves.of(grip, sword().id).size() - 2 and _finish(Finish.BY[Moves.key(grip, sword().id)]): return
	if timed and _landed_one and airborne and _aerials >= 2 and streak >= 2 and _finish("kick"): return
	if timed and _riposte <= 0. and _landed_one: streak = mini(9, streak + 1)
	elif not timed: streak = 0
	if timed: marks = {what = "time", age = 0., n = streak}
	_again = false; _early = false; _riposte = 0.; blocking = false; _struck.clear(); _landed_one = false; _clapped = false; _timed = timed; _swing = 0.; _since = 0.; yaw = look; _aim = look
	if airborne:
		var w := way(); _move = Moves.air(w); _string = -1; _clean = false; _aerials += 1
		if w == "side": _aim = look - signf(move.x) * 1.35; yaw = _aim
		elif w == "back": _aim = look + PI
		if _aerials < 4: velocity.y = maxf(velocity.y, 2.2 - _aerials * .5)
		velocity += Vector3(-sin(_aim), 0, -cos(_aim)) * float(_move.step)
	else:
		var set_ := Moves.of(grip, sword().id); _string = (_string + 1) % set_.size() if goes_on else 0
		if _string == 0: _clean = true
		elif not timed: _clean = false
		_move = set_[_string]
	_long = clampf(s.time * _move.t, .28, 1.45) * (.7 if boons[1] > 0. else 1.); _beat_at = _long * float(_move.beat)
	var best: Monster = null; var near_: float = s.reach * _move.far + 1.6   # turn a little towards whatever is right there
	for m in game.monsters.values():
		var d: Vector3 = m.position - position; var l: float = Vector2(d.x, d.z).length() - m.k.r
		if m.alive() and l < near_ and absf(d.y) < 2.6 and absf(angle_difference(_aim, atan2(-d.x, -d.z))) < .9: near_ = l; best = m
	if best:
		_aim = atan2(position.x - best.position.x, position.z - best.position.z)
		if not _move.aim in ["behind", "above"]: yaw = _aim
	if not airborne and near_ > 1.: velocity += forward() * float(_move.step)
	Sfx.play("jab" if _move.aim == "point" else _move.sound, null, 1., clampf(.42 / _long, .7, 1.35)); if _move.blades == "rl": get_tree().create_timer(.07).timeout.connect(func(): Sfx.play("swing", null, .7, 1.25))
	if _last_of_string() and _clean and _string > 0: game.hud.call_out(Moves.ends(grip, sword().id), "gold")
	elif airborne and timed: game.hud.call_out(_move.say, "teal")
	var code: int = int(_move.n) | int(timed) << 8 | streak << 9; game.did("swing", code, held); swing(code, held)
func _last_of_string() -> bool: return _string == Moves.of(grip, sword().id).size() - 1
func _swords(dt: float, able: bool) -> void:
	_since += dt; _riposte -= dt; if _beat_at > 0. and _since > _beat_at + .9: streak = 0; _beat_at = 0.
	if attack_now:
		if on_beat() and able and not plunging and _dash <= 0.: _begin(true)
		else:
			if _beat_at > 0. and _since < _beat_at and not _early:
				_early = true; marks = {what = "early", age = 0., n = 0}; Sfx.play("early", null, .7 if streak else .3)
			elif _beat_at > 0. and not _early and _since < _beat_at + .45: marks = {what = "late", age = 0., n = 0}
			_again = true
	if _swing < 0.:
		if not (_again and able) or plunging or _dash > 0.: _again = _again and _swing >= 0.; return
		_begin(false)
	var s := _steel(); _swing += dt; var f := _swing / _long
	if f > .22 and f < .62 or _move.spin != 0. and f > .15 and f < .75:
		var hits := []; var end: bool = _last_of_string() and _clean and _string > 0 and not _move.air; var power := (1.15 + .07 * mini(streak, 5) if _timed else 1.) * (1.35 if end else 1.); var arc: float = maxf(24., s.arc + _move.arc); var far: float = s.reach * _move.far
		for m in game.monsters.values():
			if not m.alive() or _struck.has(m.id): continue
			var d: Vector3 = m.position - position; var flat := Vector2(d.x, d.z).length(); var high: float = m.position.y + m.k.h * .5 - position.y - _move.at
			if flat > far + m.k.r or absf(high) > _move.tall + m.k.h * .5: continue
			if arc < 330. and flat > m.k.r + .4 and absf(angle_difference(_aim, atan2(-d.x, -d.z))) > deg_to_rad(arc * .5 + 8.): continue
			var out := Vector3(d.x, 0, d.z).normalized(); if _move.aim in ["point", "behind", "shove"]: out = Vector3(-sin(_aim), 0, -cos(_aim))
			_struck[m.id] = true; var h := _blow(m, s.dmg * _move.dmg * power * (1.66 if has("start") and _fresh_dash > 0. else 1.), out * s.push * _move.out + Vector3.UP * float(_move.up), s, _move.stun); h.nerve = _move.nerve * ((1. + .25 * mini(streak, 5)) if _timed else .3) * (1.6 if end else 1.); hits.append(h)
		if not hits.is_empty():
			var heavy: bool = _move.dmg > 1.4 or s.dmg > 30.; _landed_one = true; game.strike(hits, "hit_big" if heavy else "hit", (3 if end else 1) if _timed else 0, streak); game.shake((.12 if heavy else .06) + (.05 if _timed else 0.))
			_fresh_dash = 0.; if end: _string_ends(s.dmg * _move.dmg)
			if _timed and not _clapped: _clapped = true; _clap()
			if _move.air and _aerials < 5: velocity.y = maxf(velocity.y, [3.6, 3.2, 2.4, 1.6, .8][_aerials])   # a blow that lands holds you up a moment
		var ahead := Vector3(-sin(_aim), 0, -cos(_aim)); for shot in game.shots.values(): if not shot.by and position.distance_to(shot.position - Vector3.UP * .7) < far and ahead.dot((shot.position - position).normalized()) > .2: game.cut(shot)
	if f >= 1.: _swing = -1.; _combo_rest = .45
## Coming down blade first, whatever is in the air below is taken along.
func _spike() -> void:
	if _hang > 0.: return
	var hits := []; var s := _steel()
	for m in game.monsters.values():
		var d: Vector3 = m.position - position
		if not m.alive() or _spiked.has(m.id) or Vector2(d.x, d.z).length() > m.k.r + .8 or d.y > .4 or d.y < -2.4 - m.k.h: continue
		if m.position.y < Arena.floor_under(m.position) + .5: continue
		_spiked[m.id] = true; var h := _blow(m, s.dmg * 1.4 * stats.plunge, Vector3.DOWN * 22., s, .8); h.nerve = 2.; hits.append(h)
	if not hits.is_empty(): game.strike(hits, "hit_big", 1, streak); game.hud.call_out(Moves.air("down").say, "teal")
## Every fifth of them.
func _clap() -> void:
	if not has("thunder"): return
	_claps += 1; if _claps < 5: return
	_claps = 0; Sfx.play("thunder", null, .8); game.shake(.2); Fx.ring(game, position + Vector3.UP * .3, 7., "glow2:2", .3); Fx.sparks(game, position + Vector3.UP * 5., Vector3.DOWN, "glow2:2", 16, 22., .34, 70.); game.did("rings", 70, 1); _round_blow(position, 7., (24. + 3.5 * game.round_number) * stats.all, 3., .5, "zap")
## Through them, and not round them.
func _slip() -> void:
	var hits := []
	for m in game.monsters.values():
		var d: Vector3 = m.position - position
		if not m.alive() or _bashed.has(m.id) or Vector2(d.x, d.z).length() > m.k.r + .9 or absf(d.y) > 1.8: continue
		_bashed[m.id] = true; hits.append({id = m.id, dmg = (15. + 2. * game.round_number) * stats.all, push = Vector3.UP * 3., burn = 0., slow = .3, stun = .25, crit = false})
	if hits.is_empty(): return
	game.strike(hits, "hit"); _dash_wait = 0.; _safe = maxf(_safe, .2)
func _bash(g: Dictionary) -> void:
	var hits := []
	for m in game.monsters.values():
		var d: Vector3 = m.position - position
		if not m.alive() or _bashed.has(m.id) or Vector2(d.x, d.z).length() > m.k.r + .95 or absf(d.y) > 1.8: continue
		_bashed[m.id] = true; hits.append({id = m.id, dmg = 7. * g.bash * Items.power(g.level) * stats.all, push = _dash_dir * 13. * g.bash + Vector3.UP * 3.5, burn = 0., slow = 0., stun = .8, crit = false})
	if hits.is_empty(): return
	game.strike(hits, "block"); game.shake(.15); _safe = maxf(_safe, .3)
## The swords and shields that aren't in hand look after themselves, and so does everything with a timer.
func _by_themselves(dt: float) -> void:
	if boons[2] > 0.: dt *= 2.4
	for i in _spare.size(): _spare[i] = maxf(0., _spare[i] - dt)
	for i in _loose.size():
		var l: Dictionary = _loose[i]
		if i == held or i == other() or stats.swords[i].id == "": l.wait = maxf(l.wait, 1.); continue
		l.wait -= dt
		if l.wait > 0.: continue
		var m := near(8.5)
		if m == null: l.wait = .3; continue
		var s: Dictionary = stats.swords[i]; var goal := m.id; l.wait = 1.7 + s.time * 2.4; send(i, goal); game.did("loose", i, goal)
		get_tree().create_timer(.2).timeout.connect(func():
			var o: Monster = game.monsters.get(goal)
			if o and o.alive(): game.strike([_blow(o, s.dmg * .6, (o.position - position).normalized() * s.push * .5, s)], "hit"))
	for i in _timers.size():
		_timers[i] -= dt
		if _timers[i] > 0.: continue
		var t: Dictionary = stats.timers[i]; _timers[i] = t.every
		match t.kind:
			"heal": if hp < top_hp: heal(t.power); Sfx.play("heal")
			"flame":
				var hits := []
				for m in game.monsters.values(): if m.alive() and m.chest().distance_to(position + Vector3.UP * .8) < 3.6 + m.k.r: hits.append({id = m.id, dmg = t.power * stats.all, push = Vector3.ZERO, burn = 0., slow = 0., stun = 0., crit = false})
				if hits.is_empty(): _timers[i] = .3; continue
				game.strike(hits, "flame"); game.did("flame", 0, 0); act("flame", 0, 0)
			"rocket":
				var m := near(14.)
				if m == null: _timers[i] = .4; continue
				game.did("rocket", 0, m.id); act("rocket", 0, m.id); var d: float = t.power * stats.all; var last := [m.position]; var goal := m.id
				get_tree().create_timer(.5).timeout.connect(func():
					var q: Monster = game.monsters.get(goal); var at: Vector3 = q.position if q else last[0]
					var hits := []; for o in game.monsters.values(): if o.alive() and o.position.distance_to(at) < 2.4 + o.k.r: hits.append({id = o.id, dmg = d, push = (o.position - at).normalized() * 4., burn = 0., slow = 0., stun = 0., crit = false})
					game.strike(hits, "bang"))
## How many of them are close enough to be busy with.
func monsters_near() -> int: return game.monsters.values().filter(func(m): return m.alive() and m.position.distance_to(position) < 9.).size()
func near(far: float) -> Monster:
	var best: Monster = null
	for m in game.monsters.values(): if m.alive() and m.position.distance_to(position) < far: far = m.position.distance_to(position); best = m
	return best

# Being hit -----------------------------------------------------------------------------------------

func _threats() -> void:
	_frosts()
	for m in game.monsters.values():
		var d: float = m.hits(position, .5 if aboard else 0.)   # they lean in at the door
		if d > 0. and m.struck_by.get("n", -1) != m.strike:
			if _safe > 0.: continue
			m.struck_by.n = m.strike; hurt(d, m.position, m, null)
	for s in game.shots.values():
		if s.by or s.gone or s.position.distance_to(position + Vector3.UP * .75) > .75 or _safe > 0.: continue
		hurt(s.dmg, position - s.velocity_at(maxf(0., s.age())), null, s)
	for w in game.waves:
		if w.done.has(peer): continue
		var r: float = (Net.now() if Net.is_host() else Net.shown() + .05) - w.at
		if r < 0.: continue
		r *= w.speed; var flat := Vector2(position.x - w.from.x, position.z - w.from.z).length()
		if absf(flat - r) < .5 and position.y - w.from.y < .45 and position.y - w.from.y > -.6 and r < w.far: w.done[peer] = true; if _safe <= 0.: hurt(w.dmg, w.from, null, null)
func _frosts() -> void:
	for f in game.frosts:
		var t: float = (Net.now() if Net.is_host() else Net.shown() + .05) - f.t
		if t < 0. or t > .3 or f.done.has(peer) or Vector2(position.x - f.at.x, position.z - f.at.z).length() > f.r or position.y - f.at.y > 1.5: continue
		f.done[peer] = true; if _safe <= 0.: hurt(f.dmg, f.at, null, null)
func hurt(dmg: float, from: Vector3, m: Monster, shot: Shot) -> void:
	if down or _safe > 0. or fin: return
	var away := Vector3(position.x - from.x, 0, position.z - from.z).normalized(); var g := shield()
	if blocking and forward().dot(-away) > .1:
		if raised < PARRY + g.window:   # just in time
			stamina = minf(100., stamina + 20.); _safe = .35; Sfx.play("parry"); game.shake(.12); game.parried(); var at := position + forward() * .7 + Vector3.UP; Fx.burst(game, at, "gold:2", 14, 7., .2); Fx.star(game, at, "glow:2", 1.7); Fx.sparks(game, at, forward() + Vector3.UP * .4, "gold:2", 16, 15., .24, 70.); Studio.it.hurry(); game.did("parry", 0, 0); _riposte = .75; streak = mini(9, streak + 1); marks = {what = "parry", age = 0., n = streak}
			if has("answer"): _wrath = 3.
			if has("cheer"): lent(7., false); lend(7.)
			var hits := []
			if m: hits.append({id = m.id, dmg = 6. * Items.power(g.level) + g.thorns, push = -away * 6., burn = 0., slow = 0., stun = 1.7, crit = false, nerve = 4.})
			if g.ring > 0.: for o in game.monsters.values(): if o != m and o.alive() and o.position.distance_to(position) < 4.5: hits.append({id = o.id, dmg = 2., push = (o.position - position).normalized() * 4., burn = 0., slow = 0., stun = .8 * g.ring, crit = false})
			if not hits.is_empty(): game.strike(hits, "")
			if m and m.boss(): game.hud.bark(m.voice(), Tale.PARRIED.pick_random() if not m.kind in Monster.LIONS else Tale.LICKED.pick_random())
			if shot: game.send_back(shot, 2. * g.mirror + g.thorns / 10.)
			return
		stamina -= dmg * 1.5 * g.tire; _tired = .7; Sfx.play("block"); _knock += away * 3.5; game.shake(.08); Fx.sparks(game, position + forward() * .6 + Vector3.UP * .9, -forward() + Vector3.UP * .7, "steel:2", 7, 9., .18, 60.); game.did("block", 0, 0)
		if shot: game.cut(shot)
		if m and g.thorns > 0.: game.strike([{id = m.id, dmg = g.thorns, push = Vector3.ZERO, burn = 0., slow = 0., stun = 0., crit = false}], "")
		if stamina <= 0.: stamina = 0.; _stagger = .9; blocking = false; _tired = 1.2; Sfx.play("down", null, .6, 1.6); game.told("Guard broken")
		if dmg * (1. - g.block) >= .5: _lose(dmg * (1. - g.block))
		_safe = maxf(_safe, .12); return
	if shot: game.cut(shot)
	for i in _spare.size():
		if (i != guard_held or grip != "shield") and _spare[i] <= 0.: _spare[i] = 12.; _safe = .4; Sfx.play("block", null, 1., 1.3); Fx.ring(game, position + Vector3.UP * .8, 1.4, "glow2:1"); game.did("spared", i, 0); return
	var behind := m != null and m.kind == "tails" and m.attack == Monster.POUNCE and forward().dot(-away) < -.15
	streak = 0; _string = -1; _knock += away * 7. + Vector3.UP * 3.; _safe = .55; _swing = -1.; _stagger = .14; plunging = false; _lose(dmg); game.shake(.22); Fx.sparks(game, position + Vector3.UP * .9, away, "coral", 8, 10., .2, 50.); game.impact(position + Vector3.UP * .9, 2 if dmg > top_hp * .22 or behind else 1)
	if behind and not down: _stagger = 1.35; _tired = 1.; game.hud.call_out("From behind", "bad"); Sfx.play("down", null, .5, 1.7); Fx.star(game, position + Vector3.UP * 2., "gold:2", 1.3); Fx.burst(game, position + Vector3.UP * 1.9, "gold:2", 7, 2.6, .24, 1., 2)
func _lose(d: float) -> void:
	get_up()
	if driving() and mine: game.arena.train.ask("let", 0)   # that is what the handle is for
	if beside("lee"): d *= .875
	if hp - d <= 0. and has("still") and not _kept and game.fighting(): _kept = true; hp = 1.; _safe = 2.5; _flash = .12; Sfx.play("rise"); game.told("Still here"); Fx.ring(game, position + Vector3.UP * .1, 3., "teal:2", .5); return
	hp -= d; _ached = Net.real(); _flash = .12; Sfx.play("hurt"); game.ouch(d); game.did("hurt", 0, 0)
	if hp > 0.: return
	if game.phase == game.PACK: game.flattened(); return
	if stats.revive > 0. and not _revived: _revived = true; hp = top_hp * minf(1., stats.revive); _safe = 2.; Sfx.play("rise"); game.told("The First-Aid Tin got you up again"); Fx.ring(game, position + Vector3.UP * .1, 3., "teal:2", .5); return
	hp = 0.; down = true; blocking = false; plunging = false; _swing = -1.; Sfx.play("down"); game.went_down(); if game.boss(): game.hud.bark(game.boss().voice(), Tale.FELLED.pick_random() if not game.wood else Tale.CHILLED.pick_random())
func heal(n: float, show := true, mine_ := true) -> void:
	if down: return
	if mine_ and has("lunch"): n *= 1.25; _lent += n * .5; if _lent >= 3.: lend(_lent); _lent = 0.
	var was := hp; hp = minf(top_hp, hp + n)
	if show and hp - was >= 1.: game.healed(hp - was); Fx.burst(game, position + Vector3.UP * .6, "teal:2", 5, 2.4, .26, 1., 3)
func rise(share: float) -> void: down = false; hp = top_hp * share; _safe = 2.; Sfx.play("rise"); Fx.ring(game, position + Vector3.UP * .1, 2.5, "gold:2", .5)
func swinging() -> bool: return _swing >= 0.
## The beat climbs a scale: minor, with nothing in it that jars.
static func note(n: int) -> float: return pow(2., [0, 3, 5, 7, 10, 12, 15, 17, 19, 22][clampi(n, 0, 9)] / 12.)
func dash_ready() -> float: return clampf(1. - _dash_wait / .85, 0., 1.)
func spare_ready(i: int) -> float: return 1. - _spare[i] / 12.

# To the others, and from them ---------------------------------------------------------------------------

const BYTES := 28   # what write() makes; the drill checks it
func write(b: StreamPeerBuffer) -> void:
	var p := position; var on: int = Arena.data.movers.size() if aboard else riding
	if aboard: p = _local
	elif riding >= 0: p -= Arena.mover_at(riding, Net.now())
	b.put_u32(peer); b.put_u8(on + 1); b.put_float(p.x); b.put_float(p.y); b.put_float(p.z); b.put_u16(int(fposmod(yaw, TAU) / TAU * 65535.)); b.put_u8(int(_on_floor) | int(blocking) << 1 | int(down) << 2 | int(plunging) << 3 | int(gliding) << 4 | int(_dash > 0.) << 5 | int(_stagger > .3) << 6); b.put_u16(ceili(maxf(0., hp))); b.put_u16(ceili(top_hp)); b.put_u8(held | Moves.GRIPS.find(grip) << 4); b.put_u8(guard_held); b.put_u16(int(clampf(stamina, 0., 100.) * 100.))
static func read(b: StreamPeerBuffer) -> Array: return [b.get_u32(), b.get_u8() - 1, Vector3(b.get_float(), b.get_float(), b.get_float()), b.get_u16() / 65535. * TAU, b.get_u8(), b.get_u16(), b.get_u16(), b.get_u8(), b.get_u8(), b.get_u16()]
func told(a: Array) -> void:
	_said.append([line.note(Net.clock()), a]); aboard = a[1] == Arena.data.movers.size(); hp = a[5]; top_hp = a[6]; down = a[4] & 4; held = a[7] & 15; grip = Moves.GRIPS[a[7] >> 4 & 3]; guard_held = a[8]
	if _said.size() > 20: _said.pop_front()
func _follow(dt: float) -> void:
	if _said.is_empty(): return
	var t := line.shown(Net.clock())
	while _said.size() > 2 and _said[1][0] <= t: _said.pop_front()
	var a: Array = _said[0]; var b: Array = _said[1] if _said.size() > 1 else a; var f := clampf((t - a[0]) / maxf(.001, b[0] - a[0]), 0., 1.)
	var pa := _where(a[1]); var pb := _where(b[1]); var p := pa.lerp(pb, f) if pa.distance_to(pb) < 5. else pb
	if a[1][1] == b[1][1] and a[1][1] >= 0: velocity = velocity.lerp((b[1][2] - a[1][2]) / maxf(b[0] - a[0], .01), .4) if b[0] > a[0] else Vector3.ZERO
	else: velocity = velocity.lerp((p - position) / maxf(dt, .001), .4) if p.distance_to(position) < 3. else Vector3.ZERO
	position = p; _local = Train.local(position, Train.seen) if aboard else Vector3.ZERO; yaw = lerp_angle(a[1][3], b[1][3], f)
	var s: int = b[1][4]; _on_floor = s & 1; blocking = s & 2; plunging = s & 8; gliding = s & 16; _dash = .05 if s & 32 else 0.; _stagger = .4 if s & 64 else 0.
func _where(a: Array) -> Vector3: return Train.world(a[2], Train.seen) if a[1] >= Arena.data.movers.size() else a[2] + (Vector3.ZERO if a[1] < 0 else Arena.mover_at(a[1], Net.now()))

# The picture -------------------------------------------------------------------------------------------------

## What a dash leaves behind it.
func _whoosh(way: Vector3) -> void: Fx.sparks(game, position + Vector3.UP * .8, -way, "pale:2", 7, 9., .22, 20.); Fx.burst(game, position, "dust", 4, 2., .3)
func swing(code: int, which: int) -> void:
	if stats.is_empty(): return
	var s: Dictionary = stats.swords[clampi(which, 0, stats.swords.size() - 1)]; var m := Moves.get_(code & 255); var timed := code >> 8 & 1; _shown_move = m; _swing_shown = 0.; _swing_long = clampf(s.get("time", .4) * m.t, .28, 1.45) if not mine else _long
	var c: String = {"ember": "bad", "hatpin": "glow2", "corkscrew": "pink", "queue": "coral:2"}.get(s.id, Look.seat(seat) + ":2"); if timed: c = "gold:2"
	var far: float = s.get("reach", 2.6) * m.far; var arc: float = clampf(s.get("arc", 120.) + m.arc, 24., 340.); Studio.it.hurry()
	get_tree().create_timer(_swing_long * .2).timeout.connect(func():
		if not is_inside_tree(): return
		var lay := Basis(Vector3.BACK, m.tilt)
		if m.aim == "above": lay = Basis(Vector3.RIGHT, 1.25) * lay
		elif m.aim == "behind": lay = Basis(Vector3.UP, PI) * lay
		if m.aim == "shove": Fx.ring(game, position + forward() * 1.1 + Vector3.UP * .9, 1.1, c, .18); return
		Fx.slash(_turned, far, arc if m.aim != "point" else 26., m.dir, c, 0., lay, m.at if m.aim == "above" else .8)
		if m.blades == "rl" and m.spin == 0.: Fx.slash(_turned, far * .92, arc, -m.dir, c, 0., Basis(Vector3.BACK, -m.tilt - .3))
		if m.aim in ["point", "behind"]: var way_ := forward() * (-1. if m.aim == "behind" else 1.); Fx.sparks(game, position + Vector3.UP * .9 + way_ * far * .55, way_, c, 6 if not timed else 11, 15., .24, 7.))
## Somebody's birthday: theirs.
## Or the other thing one may wear there, for whoever is kept at all five games of the Upper Room.
func crown(on: bool, ring := false) -> void:
	hat = on; halo = on and ring; if _crown: _crown.queue_free(); _crown = null
	if not on: return
	_crown = Node3D.new(); _n.Head.add_child(_crown); _crown.position = Vector3(0, .5, .02); _crown.rotation.z = -.16
	if halo:
		for k in 2: var m := MeshInstance3D.new(); var r := TorusMesh.new(); r.inner_radius = .15; r.outer_radius = .2; r.rings = 18; r.ring_segments = 6; var c := CylinderMesh.new(); c.top_radius = .01; c.bottom_radius = .01; c.height = .2; m.mesh = r if k == 0 else c; m.position = Vector3(0, .22, 0) if k == 0 else Vector3(0, .1, -.17); m.material_override = Look.studio("glow" if k == 0 else "steel"); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.layers = (_n.Head.find_children("*", "MeshInstance3D", true, false) + _model.find_children("*", "MeshInstance3D", true, false))[0].layers; _crown.add_child(m)
		return
	for q in [[.17, .012, .4, 0., "gold"], [.135, .1, .06, -.05, "coral"], [.06, .06, .08, .22, "teal"]]: var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = q[0]; c.top_radius = q[1]; c.height = q[2]; c.radial_segments = 12; m.mesh = c; m.position.y = q[3]; m.material_override = Look.studio(q[4]); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.layers = (_n.Head.find_children("*", "MeshInstance3D", true, false) + _model.find_children("*", "MeshInstance3D", true, false))[0].layers; _crown.add_child(m)
## Things that show on every copy, whoever they come from.
func act(what: String, a: int, b: int) -> void:
	match what:
		"play":
			var d: Deacon = game.arena.deacon; for i in d.taken.keys(): if d.taken[i] == peer: d.taken.erase(i)
			playing = a - 1; if a: d.taken[a - 1] = peer
			return
		"band": game.arena.deacon.band(); return
		"pilgrim": game.arena.deacon.progress.heard(a, b); return
		"hat": crown(a > 0, a == 2); return
		"upper": game.arena.deacon.upper.heard(title, a, b); return
		"flood": game.arena.deacon.upper.sea_heard(a, b); return
		"note", "loft": game.arena.deacon.loft.heard(peer, what, a, b); return
	match what:
		"lend":
			var h_: Hero = game.me(); if h_ and game.live() and not h_.down and h_.position.distance_to(position) < 10.: h_.lent(a / 10., b > 0)
		"rings": Fx.ring(game, position + Vector3.UP * .4, a / 10., "glow2:2" if b else "coral:2", .32); Sfx.play("thunder" if b else "bang", position, .6)
		"swing": swing(a, b); Sfx.play("swing", position, .6); if a >> 8 & 1: Sfx.play("beat", position, .5, Hero.note(a >> 9 & 15))
		"grip": Sfx.play("grip", position, .7)
		"bell": game.arena.evening.heard_ring(a > 0)
		"spar": game.arena.evening.heard_score(peer, a / 10., b > 0)
		"flat": Sfx.play("down", position, .6); game.hud.say("The dummy got %s" % title if position.distance_to(Evening.place(Evening.RING)) < 9. else "%s will be back in a moment" % title)
		"kneel": kneel = 0. if a else -1.; if a: Sfx.play("kneel", position, .6)
		"boon": Sfx.play("boon", position, .6); Fx.burst(game, position + Vector3.UP, "gold:2", 10, 5., .2)
		"dash": Sfx.play("dash", position, .6); _whoosh(velocity.normalized()); if a: stance.rolled()
		"finish":
			if fin: fin.end()
			streak = b >> 16; fin = Finish.start(self, Finish.ALL[a], b & 65535)
		"jump": stance.jumped(a == 1); Sfx.play("jump", position, .6); Fx.skirt(game, position, 5, 2.5, .22)
		"pad": Sfx.play("pad", position); game.arena.pads.used(position)
		"door": game.arena.doors.ripple(a)
		"hurt": _flash = .12; Sfx.play("hurt", position, .7)
		"block": Sfx.play("block", position, .8); Fx.sparks(game, position + forward() * .6 + Vector3.UP * .9, -forward() + Vector3.UP * .7, "steel:2", 7, 9., .18, 60.)
		"parry": Sfx.play("parry", position); Fx.star(game, position + forward() * .7 + Vector3.UP, "glow:2", 1.7); Fx.sparks(game, position + forward() * .7 + Vector3.UP, forward() + Vector3.UP * .4, "gold:2", 12, 14., .24, 70.)
		"spared": Fx.ring(game, position + Vector3.UP * .8, 1.4, "glow2:1")
		"plunge": Sfx.play("slam", position, .6, 1.3); Fx.ring(game, position + Vector3.UP * .1, a / 10., "pale:2"); Fx.burst(game, position, "dust", 12, 6.)
		"loose": send(a, b)
		"flame": Sfx.play("flame", position); Fx.ring(game, position + Vector3.UP * .15, 3.8, "bad", .3, .13); Fx.burst(game, position + Vector3.UP * .5, "bad:2", 16, 7., .2, .2)
		"rocket":
			var m: Monster = game.monsters.get(b); Sfx.play("rocket", position, .7)
			if m == null: return
			var r := Fx.prop("Rocket"); r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; game.add_child(r); var from := global_position + Vector3.UP * 1.4; r.global_position = from; var last := [m.chest()]
			var fly := func(f: float):
				var o: Monster = game.monsters.get(b)
				if o: last[0] = o.chest()
				var p := from.lerp(last[0], f) + Vector3.UP * sin(f * PI) * 2.6
				if p.distance_to(r.global_position) > .01: r.look_at_from_position(p, p * 2. - r.global_position, Vector3.UP if absf((p - r.global_position).normalized().y) < .95 else Vector3.RIGHT)
			var w := r.create_tween(); w.tween_method(fly, 0., 1., .5); w.tween_callback(func(): Sfx.play("bang", r.global_position); Fx.burst(game, r.global_position, "gold", 14, 8.); Fx.burst(game, r.global_position, "coral", 12, 6.); Fx.ring(game, r.global_position, 2.4, "gold:2"); r.queue_free())
func send(i: int, monster: int) -> void: if i < _loose.size(): _loose[i].fly = 0.; _loose[i].to = monster; Sfx.play("swing", position, .5, 1.3)
func _dress() -> void:
	var k := "%s/%s/%s/%s/%s" % [grip, held, guard_held, stats.swords.map(func(s): return s.id), stats.shields.map(func(s): return s.id)]
	if k == _shown_kit: return
	_shown_kit = k
	for n in [_blade, _guard, _blade2]: if n: n.queue_free()
	_blade2 = null
	for n in _orbit.get_children(): n.queue_free()
	_blade = Node3D.new(); var steel := gear(sword().id, true); _blade.add_child(steel); _n.HandR.add_child(_blade); _smear.follow(steel, 1, .3 if sword().id != "" else 0.); _smear.material_override = Look.smear({"ember": "glow", "hatpin": "glow2", "corkscrew": "pink", "queue": "coral", "splitter": "steel"}.get(sword().id, "pale"), true)
	for t in _trails.values(): t.queue_free()
	_trails.clear(); _guard = Node3D.new(); _n.HandL.add_child(_guard)
	if other() >= 0: _blade2 = Node3D.new(); var two := gear(stats.swords[other()].id, true); _blade2.add_child(two); _n.HandL.add_child(_blade2); _smear2.follow(two, 1, .3); _smear2.material_override = _smear.material_override
	if grip == "shield" and stats.shields.size(): var g := gear(shield().id, true); g.scale = Vector3.ONE * 1.12; g.position = Vector3(-.05, 0, -.12); _guard.add_child(g)
	for i in stats.swords.size(): if i != held and i != other() and stats.swords[i].id != "": var g := gear(stats.swords[i].id); g.name = "S%d" % i; g.scale = Vector3.ONE * .72; g.top_level = true; _orbit.add_child(g); var tr := Smear.make(game, "pale", false, .16); tr.follow(g, 1, .5); tr.about(Vector3.ZERO); _trails["S%d" % i] = tr; g.global_position = global_position + Vector3.UP
	for i in stats.shields.size(): if i != guard_held or grip != "shield": var g := gear(stats.shields[i].id); g.name = "G%d" % i; g.scale = Vector3.ONE * .6; g.top_level = true; _orbit.add_child(g); g.global_position = global_position + Vector3.UP
func _process(dt: float) -> void:
	if stats.is_empty(): return
	marks.age += dt
	if not mine: _follow(dt)
	_t += dt; _flash -= dt; _dress(); _turned.rotation.y = yaw
	var body := body_at(); var q_ := Train.local(body, Train.seen) if aboard else Vector3.ZERO; var up_ := Train.it.lift(q_) if aboard else 0.; var goes := Train.state(Train.seen); var pull := -Train.heading(body, Train.seen) * goes.z - Train.rightward(body, Train.seen) * Line.bent(goes.x - q_.z) * goes.y * goes.y * .4 if aboard else Vector3.ZERO; var ground := Arena.floor_under(body) if not aboard else body.y - q_.y + Train.ground(q_) + up_; if Studio.it.card(self): Studio.it.card(self).position.y = up_
	_blot.visible = visible and ground > -50.; _blot.global_position = Vector3(body.x, ground + .03, body.z)
	Studio.it.rim(self, "bad" if down else Look.seat(seat) if _safe > .25 and fmod(_t, .16) < .08 else "glow", 1 if down else 2, _flash > .04)
	var run := Vector2(velocity.x, velocity.z).length() if not (riding >= 0 and not mine) else 0.; var P := stance.pose(dt, run)
	if aboard: P.lean.x -= pull.dot(forward()) * .034; P.lean.z -= pull.dot(forward().cross(Vector3.UP)) * .034   # leaning against it
	if driving(): P.l = Vector3(1.15 + (Train.notch - 3) * .13, .3, .1); P.lean.x -= .06
	if stance.rolling < 1.: stance.roll(P)
	elif _dash > 0.: P.lean = Vector3(-.95, 0, 0); P.head = Vector3(.6, 0, 0); P.ll = 1.35; P.lr = -1.35; P.r = Vector3(-1.35, 0, -.4); P.l = Vector3(-1.35, 0, .4); P.size = Vector3(.76, .84, 1.75); P.e = .7
	if blocking and grip == "shield":
		P.l = Vector3(1.45, .55, 0); P.turn = -.42; P.lean = Vector3(-.16, 0, 0); P.r = Vector3(-.6, 0, -.5); P.crouch = maxf(P.crouch, .34); P.head = Vector3(.1, .3, 0); if run < .4: P.ll = .55; P.lr = -.55
	elif blocking:
		P.r = Vector3(1.5, .95, 0); P.l = Vector3(1.5, -.95, 0) if grip != "one" else Vector3(-.3, 0, .8); P.wrist = -1.75; P.lean = Vector3(-.12, 0, 0); P.turn = -.2; P.crouch = maxf(P.crouch, .3); if run < .4: P.ll = .5; P.lr = -.5   # the blade across
	if plunging:
		var up := velocity.y > 0.; P.r = Vector3(3.1, .2, 0) if up else Vector3(.9, .35, 0); P.l = Vector3(2.9, -.2, 0) if up else Vector3(.8, -.3, 0); P.wrist = -2.9; P.ll = 1.5 if up else .25; P.lr = 1.3 if up else -.1; P.lean = Vector3(.35 if up else -.15, 0, 0); P.size = Vector3(1.1, .86, 1.1) if up else Vector3(.8, 1.32, .8); P.e = 1. - exp(-dt * 40.); P.flip = 0.
	if _swing_shown >= 0. and not _shown_move.is_empty():
		_swing_shown += dt; var f := _swing_shown / _swing_long
		if f >= 1.: _swing_shown = -1.
		else:   # drawn back first, then past where it ends, and back to that
			var m := _shown_move; var go := Stance.swing(f); var hit := sin(clampf((f - .17) / .45, 0., 1.) * PI); P.e = 1. - exp(-dt * 45.); P.r = _on(m.r[0], m.r[1], go); P.turn = lerpf(m.turn[0], m.turn[1], go) * 1.15; P.lean = Vector3(lerpf(m.lean[0], m.lean[1], go) - .12 * hit, 0, P.turn * .12); P.wrist = lerpf(m.wrist[0], m.wrist[1], go); P.head = Vector3(-P.lean.x * .6, -P.turn * .75, 0)
			P.l = _on(m.l[0], m.l[1], go) if m.l != null else Vector3(-.5, 0, .8); P.arm = lerpf(1., m.long * 1.12, hit); P.arm_l = P.arm if m.blades in ["l", "", "rl"] else 1.; var round_ := smoothstep(.08, .8, f); P.spin = round_ * m.spin * TAU; P.flip = round_ * m.flip * TAU; P.size = Vector3(1. - .07 * hit, 1. - .07 * hit, 1. + .2 * hit) if f > .17 else Vector3(1.05, .93, 1.05); P.tip = 0.
			if _on_floor: var walks := smoothstep(1., 2.4, stance.going); var foot := lerpf(-.25, .95, clampf(go, 0., 1.)) * signf(m.dir + .1); P.ll = lerpf(foot, P.ll, walks); P.lr = lerpf(-foot, P.lr, walks); P.crouch = maxf(P.crouch, (.3 * hit + .15) * (1. - .7 * walks))   # and a foot goes with it, unless they're both busy walking
	if _stagger > .3: P.lean = Vector3(.45, 0, sin(_t * 20.) * .2); P.l = Vector3(-.2, 0, 1.4); P.r = Vector3(-.2, 0, -1.4); P.head = Vector3(.3, sin(_t * 13.) * .4, sin(_t * 17.) * .3); P.tip = sin(_t * 9.) * .1
	if down: P.l = Vector3(0, 0, 1.3); P.r = Vector3(0, 0, -1.3); P.ll = .1; P.lr = -.1; P.lean = Vector3(sin(_t * 1.6) * .03, 0, 0); P.turn = 0.; P.head = Vector3(0, sin(_t * .7) * .3, 0); P.crouch = 0.; P.size = Vector3.ONE; P.tip = 0.; P.flip = 0.; P.spin = 0.
	if fin and not mine: fin.step(dt)
	if fin: fin.pose(P)
	_apply(P); var f_ := _swing_shown / maxf(.01, _swing_long); var cuts: bool = _swing_shown >= 0. and f_ > .1 and f_ < .8 or P.bare or fin != null and not fin.what in ["ricochet", "kick", "barrage"]; _smear.sample(cuts and (_swing_shown < 0. or _shown_move.get("blades", "r") != "l") or plunging and velocity.y < -4.); _smear2.sample(cuts and grip == "pair" and (_swing_shown < 0. or _shown_move.get("blades", "r") != "r"))
	var e: float = P.e; _guard.visible = fin == null or fin.what != "ricochet" or not is_instance_valid(fin._node) or not fin._node.visible
	_guard.rotation = _guard.rotation.lerp(Vector3(-1.45, 0, 0) if blocking else P.guard, e)
	_orbits(dt)
	if visible and aboard: var way := Train.heading(body, Train.seen); _springs.step(dt, Transform3D(Basis(Vector3.UP, yaw), _local + Vector3.UP * up_), -way * Train.state(Train.seen).y * .55, pull + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * Train.state(Train.seen).y * .2)
	elif visible: _springs.step(dt, Transform3D(Basis(Vector3.UP, yaw), body), Arena.wind(body + Vector3.UP))
const OUT := Vector3(1, 1, -1)   # poses say how far the arms are from the body: more to the left for the left one, less for the right
static func _on(a: Vector3, b: Vector3, f: float) -> Vector3: return a + (b - a) * f   # and past either end
## Nearer to where it should be, the short way round.
static func _near(v: float, to: float, e: float) -> float: return lerpf(v if absf(to - v) <= PI + .4 else to - angle_difference(v, to), to, e)
static func _near3(v: Vector3, to: Vector3, e: float) -> Vector3: return Vector3(_near(v.x, to.x, e), _near(v.y, to.y, e), _near(v.z, to.z, e))
## From what the stance says to where everything goes. The feet stay on the ground: however far apart they are, and however low the knees, the hips come down by as much.
func _apply(P: Dictionary) -> void:
	var e: float = P.e; var bend: float = 1. - .42 * P.crouch; var hips: Node3D = _n.Hips; var ll := lerpf(_n.LegL.rotation.x, P.ll, e); var lr := lerpf(_n.LegR.rotation.x, P.lr, e); var sit := .5 - .5 * bend * maxf(cos(ll), cos(lr)) if _on_floor and not down and P.flip == 0. else 0.
	_n.LegL.rotation = Vector3(ll, 0, lerpf(_n.LegL.rotation.z, -P.splay + P.across, e)); _n.LegR.rotation = Vector3(lr, 0, lerpf(_n.LegR.rotation.z, P.splay - P.across, e)); _bend = lerpf(_bend, bend, e); _n.LegL.scale = Vector3(1. + (1. - _bend) * .3, _bend, 1. + (1. - _bend) * .3); _n.LegR.scale = _n.LegL.scale
	hips.position = hips.position.lerp(_n.rest + Vector3(P.sway, P.bob + P.lift - sit if not down else -.28, 0), maxf(e, .5)); hips.rotation.x = lerp_angle(hips.rotation.x, 1.45 if down else 0., e); hips.rotation.z = lerpf(hips.rotation.z, P.tilt, e)
	_n.Torso.rotation = _n.Torso.rotation.lerp(Vector3(P.lean.x, P.turn, P.lean.z), e); _n.Head.rotation = _n.Head.rotation.lerp(P.head, e); _n.ArmL.rotation = _near3(_n.ArmL.rotation, P.l * OUT, e); _n.ArmR.rotation = _near3(_n.ArmR.rotation, P.r * OUT, e); _n.ArmL.scale = Vector3(1, P.arm_l, 1); _n.ArmR.scale = Vector3(1, P.arm, 1)
	_blade.rotation.x = _near(_blade.rotation.x, P.wrist, e); _blade.position.y = lerpf(_blade.position.y, 0., .5); _blade.scale = Vector3.ONE * P.great; if P.toss > 0.: _blade.global_position = _n.HandR.global_position + _turn_up() * P.toss
	if _blade2: _blade2.rotation.x = _blade.rotation.x
	var q: float = stance._squash; _size = _size.lerp(P.size, maxf(e, .45)); _model.scale = _size * Vector3(1. + q * .6, 1. - q, 1. + q * .6); _tip = lerpf(_tip, P.tip, e)
	var turn_ := Basis.from_euler(Vector3(P.flip, P.spin, 0.)) * Basis(Vector3.BACK, P.roll); _model.basis = Basis(Vector3.BACK, _tip) * turn_ * Basis.from_scale(_model.scale); _model.position = Basis(Vector3.BACK, _tip) * (Vector3(0, stance.middle, 0) - turn_ * Vector3(0, stance.middle, 0)) + Vector3(0, -.8, 0)   # round its middle, not its heels; but a lean is from the heels
func _turn_up() -> Vector3: return _model.global_basis.y
func _orbits(dt: float) -> void:
	var n := _orbit.get_child_count(); var j := 0; var body: Vector3 = body_at()
	for g in _orbit.get_children():
		var a := _t * .9 + j * TAU / maxi(1, n); j += 1; var i := int(str(g.name).substr(1)); var rest := body + Vector3(cos(a) * .95, 1.25 + sin(_t * 2. + j) * .1, sin(a) * .95); g.visible = not down and g.global_position.distance_to(game.camera.global_position) > 2.6
		if str(g.name).begins_with("G"):
			g.global_position = g.global_position.lerp(rest, 1. - exp(-dt * 12.)); g.rotation = Vector3(0, -a - PI / 2., 0); g.visible = g.visible and (not mine or i >= _spare.size() or _spare[i] <= 0.)
		elif i < _loose.size() and _loose[i].fly >= 0.:
			var l: Dictionary = _loose[i]; l.fly += dt; var m: Monster = game.monsters.get(l.to); var to := m.chest() if m else rest
			if l.fly < .2:
				g.global_position = g.global_position.lerp(to, clampf(l.fly / .2, 0., 1.) ** 2.); var d: Vector3 = to - g.global_position; if d.length() > .2: g.basis = Basis(Quaternion(Vector3.UP, d.normalized())).scaled(Vector3.ONE * .85)
			elif l.fly < .55: g.global_position = g.global_position.lerp(rest, (l.fly - .2) / .35 * .4); g.rotate_z(dt * 22.)
			else: l.fly = -1.
		else: g.global_position = g.global_position.lerp(rest, 1. - exp(-dt * 12.)); g.basis = Basis(Vector3.UP, -a).rotated(Vector3.UP, 0.).scaled(Vector3.ONE * .72)
		if _trails.has(str(g.name)): _trails[str(g.name)].sample(i < _loose.size() and _loose[i].fly >= 0. and g.visible)
## Lets go of everything, as the game shuts down.
static func tidy() -> void:
	if is_instance_valid(_gear): _gear.free()
	_gear = null
