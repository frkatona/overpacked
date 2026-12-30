class_name Dummy
extends Monster
## Somebody to hit between the rounds. It counts as luggage, so that every blow, timer and finisher finds it by itself, but it lives on each player's own copy and is never sent: it can't be beaten, doesn't walk,
## and hits back by the clock everybody shares. What a blow was worth goes to evening.gd, and from there onto the screens behind it.

const ID := 1
const EVERY := 4.6            # from one punch to the next, for as long as somebody stands near
const WARNS := .95
const FAR := 3.7              # how far its arm reaches
var _tilt := Vector2.ZERO     # how far the bag leans, and how fast
var _tilts := Vector2.ZERO
var _punch := 0.
var _n := {}
var _burns := 0.
var _since := 0.
var _left := false

static func stand(g: Node, at: Vector3, face: float) -> Dummy:
	var d := Dummy.new(); d.game = g; d.id = ID; d.kind = "dummy"; d.k = KINDS.dummy; d.level = 1; d.top_hp = d.k.hp; d.hp = d.top_hp; d.position = at; d.yaw = face; d.state = CHASE; return d
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var all_: Node3D = load("res://models/evening.glb").instantiate(); _figure = all_.find_child("Dummy", true, false); _figure.get_parent().remove_child(_figure); _figure.owner = null; all_.free(); Look.dress(_figure, true, {"black": "dark"})
	for n in ["Body", "Head", "ArmL", "ArmR", "Tongue"]: _n[n] = _figure.find_child(n, true, false)
	_body = _n.Body; Studio.it.take(self, _figure, k.h * .5, 1.75, true); _blot = Hero.blot(self, .55)
	_embers = Fx.lasting(self, Vector3.UP * 1.1, "glow", 0, 9, .7, .17, Vector3.UP * 2.6, .4); _embers.emitting = false; _frost = Fx.lasting(self, Vector3.UP * 1.3, "glow2:2", 3, 5, .8, .18, Vector3.DOWN * .9, .5); _frost.emitting = false
# It thinks for itself on every copy, so what the host does with the others is nothing to it.
func live(_dt: float) -> void: pass
func follow(_dt: float) -> void: pass
func adopt() -> void: pass
func told(_t: float, _a: Array) -> void: pass
func boss() -> bool: return false
func wind() -> float: return WARNS
func _physics_process(dt: float) -> void:
	clock += dt; _slow_for -= dt; slowed = _slow_for > 0.; _calm -= dt; if _calm < 0.: strain = maxf(0., strain - dt * 1.4)
	burning = _burn_for > 0.
	if burning: _burn_for -= dt; _burns += _burn * dt; _since += dt; if _since >= .5 or _burn_for <= 0.: game.arena.evening.scored(_burns, true); _burns = 0.; _since = 0.
	var t := fposmod(Net.now(), EVERY); var turn := int(Net.now() / EVERY); var near_: Hero = null; var d := 5.
	for h in game.heroes.values(): if not h.down and h.visible and h.position.distance_to(position) < d: d = h.position.distance_to(position); near_ = h
	match state:
		STUN: if clock >= stun_for: go(CHASE)
		CHASE: if t < WARNS and near_ and strike != turn % 250: go(WINDUP); clock = t; _left = turn % 2 == 0; _look = _towards(near_.position)
		WINDUP:
			if near_ and clock < WARNS * .75: _look = _towards(near_.position)
			if clock >= WARNS: go(STRIKE); strike = turn % 250; Sfx.play("swing_big", position, .8, 1.25); Sfx.play("boing", position, .5, 1.3); Studio.it.hurry()
		STRIKE: if clock > .34: go(RECOVER)
		RECOVER: if clock > .5: go(CHASE)
	yaw = lerp_angle(yaw, _look if state in [WINDUP, STRIKE] else _towards(near_.position) if near_ else yaw, 1. - exp(-dt * (9. if state == WINDUP else 2.5))); rotation.y = yaw
## A straight right, or a left. Behind it nothing happens.
func hits(p: Vector3, _more := 0.) -> float:
	if state != STRIKE or clock > .2: return 0.
	var d := p + Vector3.UP * .7 - chest(); var flat := Vector3(d.x, 0, d.z); return k.dmg + 1.5 * game.round_number if flat.length() < FAR and absf(d.y) < 1.6 and forward().dot(flat.normalized()) > .72 else 0.
## One blow of mine, on my own copy. push swings it, enough nerve bursts it open, a parry stuns it: all as with the real ones, but for the falling down.
func struck(h: Dictionary) -> void:
	game.arena.evening.scored(h.dmg, false); var v: Vector3 = Basis(Vector3.UP, -yaw) * (h.push as Vector3); _tilts += Vector2(v.z, -v.x).limit_length(16.) * .55 + Vector2(randf_range(-1., 1.), randf_range(-1., 1.)) * minf(4., h.dmg * .05); _pose = Vector3(1.25, .8, 1.25); Studio.it.hurry()
	if h.burn > 0.: _burn = maxf(h.burn, _burn if _burn_for > 0. else 0.); _burn_for = 3.
	if h.slow > 0.: _slow = h.slow; _slow_for = 2.5
	var stun: float = h.stun; if h.get("nerve", .2) > 0. and not (state == STUN and stun_for - clock > .9): strain += h.get("nerve", .2); _calm = 2.4; if strain >= toughness(): strain = 0.; stun = maxf(stun, 2.3); game._fx("clasps", id, 0)
	if stun >= 1.: stun_for = stun; go(STUN)
func _process(dt: float) -> void:
	_flash -= dt; _embers.emitting = burning; _frost.emitting = slowed; var beat := fmod(Net.clock() * 8., 2.) < 1.; var t := Net.clock()
	if state in [WINDUP, STRIKE]: Studio.it.rim(self, "warn", 1 if beat else 2, _flash > 0.)
	elif burning: Studio.it.rim(self, "glow" if beat else "coral", 1, _flash > 0.)
	elif state == STUN: Studio.it.rim(self, "gold", 2, _flash > 0.)
	else: Studio.it.rim(self, "", 2, _flash > 0.)
	var step := minf(dt, .033); _tilts += (-_tilt * 95. - _tilts * 4.5) * step; _tilt = (_tilt + _tilts * step).limit_length(1.15); _pose = _pose.lerp(Vector3.ONE, 1. - exp(-dt * 12.))
	var draw_back := clampf(clock / WARNS, 0., 1.) if state == WINDUP else 0.; var out := 1. - smoothstep(.12, .34, clock) if state == STRIKE else 0.; var wob := sin(t * 7.) * .22 if state == STUN else sin(t * 1.9) * .03
	_body.rotation = Vector3(_tilt.x + wob * .5 + draw_back * .3 - out * .35, sin(t * 7.) * .3 * float(state == STUN), _tilt.y + wob); _body.scale = _pose
	_n.Head.rotation = Vector3(-_tilt.x * .7 - draw_back * .2, sin(t * .8) * .25 * float(state == CHASE), -_tilt.y * .6 + sin(t * 1.3) * .06); _n.Tongue.scale.y = 1. + .6 * absf(sin(t * 3.)) if state != WINDUP else .3
	for q in [["ArmL", _left], ["ArmR", not _left]]: var a: Node3D = _n[q[0]]; a.rotation.x = lerpf(a.rotation.x, (1.9 * draw_back if state == WINDUP else 0.) + sin(t * 2.3 + float(q[1])) * .14 if q[1] else .35 + sin(t * 2.1) * .12, 1. - exp(-dt * 26.)); a.scale.z = lerpf(a.scale.z, 1. + 4.6 * out if q[1] else 1., 1. - exp(-dt * 40.))
	_blot.visible = visible; _blot.global_position = position + Vector3.UP * .03
