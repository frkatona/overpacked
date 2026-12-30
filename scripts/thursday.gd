class_name Thursday
extends Node3D
## Across the line from Wednesday: a few blocks where the people live who said they'd be back for their bags. They see you coming with the luggage, and they put out their lights.
## The ground, the walls and the ways about are town.gd's. Here is what the place does by itself. None of it hurts anybody, all of it is about whoever plays this copy, and nothing of it is told to the others:
## lights go out as you come near; barrels, arrows and somebody in a hat move only while you aren't looking; the library watches; crows turn their heads; and there's one step too many when you stop.

const KNOCKS := ["Somebody knocks back", "Nobody is at home. They say so themselves", "Something is leaned against the door, gently", "Somebody knocks back. It's a better knock than yours", "You can hear them holding very still"]
const PAYS := ["Some money comes out under the door. Nobody asks what for", "\"Is it Tuesday?\" somebody says, and pushes money out in case it is", "An envelope. It says: keep the bag, and this"]
const GOLD := 8
static var it: Thursday
static var d := {}          # thursday.json, which Town has read

var game: Node
var arena: Arena
var model: Node3D
var mood := 0.             # 0 anywhere else, 1 well into it
var _lits := []            # {n, at, r, on, wait, left}: a house's lights
var _sills := []
var _lamps := []           # {bulb, light, at, on}
var _eyes := []            # {eye, pupil, lid, at, rest}
var _blink := 4.
var _shut := 0.
var _barrels := []         # {n, lid, home, at, lift, crept}
var _arrows := []
var _crows := []           # {n, at, gone}
var _owner: Node3D
var _spot := -1
var _seen_for := 0.
var _owner_wait := 6.
var _seats := []
var _winks := []
var _swings := []          # {n, axis, to, a, left}: doors that open for luggage
var _garage: Node3D
var _toll := 0
var _toll_wait := 14.
var _told := {}            # what has been remarked on, since the game began
var _paid := -1            # the round whose envelope has been had
var _run_for := 0.
var _tuned := false
var _half := 0
var _springs := []
var _rng := RandomNumberGenerator.new()

static func wears() -> bool: return it != null and it.mood > .4
static func tidy() -> void: it = null

func setup(a: Arena) -> void:
	it = self; d = Town.thu; arena = a; game = a.get_parent(); model = load("res://models/thursday.glb").instantiate(); Look.dress(model, false); add_child(model); _rng.seed = 406
	var part := func(n: String) -> Node3D:
		var q: Node3D = model.find_child(n, true, false); if q: q.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		return q
	for l in d.lits: _lits.append({n = part.call("Lit_%d" % l.k), at = Vector2(l.u, l.w), r = float(l.r), on = true, wait = 0., left = 0.})
	for i in d.knocks.size(): _sills.append(part.call("Sill_%d" % i))
	for i in d.lampposts.size():
		var l: Array = d.lampposts[i]; var o := OmniLight3D.new(); o.position = Town.world(Vector2(l[0], l[1]), l[2]); o.light_color = Color(0, 1, 0); o.light_energy = 2.4; o.omni_range = 7.; o.omni_attenuation = 1.1; add_child(o); _lamps.append({bulb = part.call("Bulb_%d" % i), light = o, at = Vector2(l[0], l[1]), on = 1.})
	for i in 2: _eyes.append({eye = part.call("Eye_%d" % i), pupil = part.call("Pupil_%d" % i), lid = part.call("Lid_%d" % i), at = Vector3(d.eyes[i][0], d.eyes[i][1], d.eyes[i][2])}); _eyes[i].rest = _eyes[i].pupil.position
	for i in d.barrels.size(): var q := Vector2(d.barrels[i][0], d.barrels[i][1]); _barrels.append({n = part.call("Barrel_%d" % i), lid = part.call("BarrelLid_%d" % i), home = q, at = q, lift = 0., crept = 0.})
	for i in d.arrows.size(): _arrows.append(part.call("Arrow_%d" % i))
	for i in d.crows.size(): _crows.append({n = part.call("Crow_%d" % i), at = Vector3.ZERO, gone = 0.}); _crows[i].at = _crows[i].n.position
	for i in d.seats.size(): _seats.append({n = part.call("Seat_%d" % i), wide = .5, was = 0.})
	for n in 2: _winks.append([part.call("Wink_%d0" % n), part.call("Wink_%d1" % n)])
	var up := Vector3.UP; var along := Town.way(Vector2(0, 1)); for q in [["church", "Swing_church", up, -1.7], ["library", "Swing_library", up, 1.7], ["cellar", "Swing_cellar0", along, 1.9], ["cellar", "Swing_cellar1", along, -1.9]]: var n: Node3D = part.call(q[1]); if n: _swings.append({what = q[0], n = n, axis = q[2], to = q[3], a = 0., left = 0.})
	_garage = part.call("GarageEyes"); _owner = part.call("Owner"); _owner.visible = false
	for n in model.find_children("*", "MeshInstance3D", true, false): if str(n.name).begins_with("Lit") or str(n.name).begins_with("Bulb") or str(n.name).begins_with("Sill") or str(n.name).begins_with("BeyondLit"): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var chains := {}
	for n in model.find_children("Sp*", "Node3D", true, false): var key := str(n.name).get_slice("_", 1); if not chains.has(key): chains[key] = []
	for n in model.find_children("Sp*", "Node3D", true, false): chains[str(n.name).get_slice("_", 1)].append(n); n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for k in chains: _springs.append({spring = Spring.of(model, chains[k]), at = (chains[k][0] as Node3D).position})
	model.find_child("BeyondLit", true, false).visible = true

# Doors --------------------------------------------------------------------------------------

## The one door in the street with a light under it, this round. It's the same for everybody.
func door() -> int: return posmod(hash([game.run, game.round_number, "door"]), d.knocks.size())
func _at_door(h: Hero) -> int:
	if h == null or h.down or h.aboard or Town.side_at(h.position) != 2: return -1
	var l := Town.local(h.position); var best := -1; var far := 1.05
	for i in d.knocks.size(): var k: Dictionary = d.knocks[i]; var q := Vector2(k.at[0], k.at[1]).distance_to(l); if q < far and absf(h.position.y - k.y) < .5: far = q; best = i
	return best
func use(h: Hero) -> bool:
	var i := _at_door(h); if i < 0: return false
	var k: Dictionary = d.knocks[i]; var at := Town.world(Vector2(k.at[0], k.at[1]), k.y + 1.2); Sfx.play("knock", at, 1.); var n: int = game.round_number
	if i == door() and _paid != n:
		_paid = n; get_tree().create_timer(1.1, false).timeout.connect(func():
			game.pack.gold += GOLD; game.hud.say(PAYS[n % PAYS.size()]); game.hud.call_out("+%d gold" % GOLD, "gold"); Sfx.play("tag", at); Sfx.play("coin", at); Fx.papers(game, at + Vector3.DOWN * 1., Vector3.UP * 2.5, 5, 4, "pale:2", 1.6); Fx.burst(game, at + Vector3.DOWN * 1., "gold:2", 12, 4., .14))
		return true
	get_tree().create_timer(1.5, false).timeout.connect(func(): Sfx.play("knock", at, 1., .74); game.hud.say(KNOCKS[(n + i) % KNOCKS.size()]))
	if _rng.randf() < .5: var o: Dictionary = d.knocks[(i + 3 + _rng.randi() % 4) % d.knocks.size()]; get_tree().create_timer(4.2, false).timeout.connect(func(): Sfx.play("knock", Town.world(Vector2(o.at[0], o.at[1]), o.y + 1.2), .8, .6))   # and somebody over there
	return true
func paint(on: CanvasItem, hud: Hud, h: Hero) -> void:
	if not game.phase in [game.PACK, game.FIGHT, game.PAY] or _at_door(h) < 0: return
	var words := "{use} Knock"; var S: Vector2 = hud.view.size; var q := Vector2(S.x / 2., S.y - 62).round(); var w := Hands.long(words); Px.panel(on, Rect2((q - Vector2(w / 2. + 6, 5)).round(), Vector2(w + 12, 16)), Look.ink(), hud.c("gold", 2)); Hands.line(on, q, words, hud.c("pale", 2), 1)
## Something is on its way out.
func opens(what: String, p: Vector3) -> void:
	for s in _swings: if s.what == what: s.left = 2.4
	if what in ["pit", "kitchen", "lot"]: Deacon.it.opens(what, p); return
	match what:
		"garage": Sfx.play("creak", p, .8, .55); Fx.burst(game, p + Vector3.UP * .4, "lichen", 8, 3., .14)
		"drain": Sfx.play("couple", p, .5, 1.3); Fx.burst(game, p + Vector3.UP * .2, "leaf:1", 8, 5., .16)
		"cellar": Sfx.play("slam", p, .7, 1.2); Fx.burst(game, p + Vector3.UP * .5, "dust", 8, 3., .3)
		_: Sfx.play("creak", p, .9, .7); Sfx.play("chill", p, .4, .6)

# What it does -------------------------------------------------------------------------------------

func _once(key: String, words: String) -> void: if not _told.has(key): _told[key] = true; game.hud.say(words)
## Whether that can be seen in this copy's picture just now.
func _in_view(p: Vector3, wide := .6) -> bool:
	var c: Camera3D = game.camera; for q in [Vector3.ZERO, Vector3(wide, 0, 0), Vector3(-wide, 0, 0), Vector3(0, 0, wide), Vector3(0, 0, -wide)]: if c.is_position_in_frustum(p + q): return true
	return false
## How far to turn something that was made looking along w, so that it looks at a point.
static func _towards(from: Vector3, to: Vector3) -> float: var w := Town.way(Vector2(0, 1)); return atan2(to.x - from.x, to.z - from.z) - atan2(w.x, w.z)
func _process(dt: float) -> void:
	visible = not arena.wood.here; var h: Hero = game.me(); var g := game; var t := Net.now()
	var inside: bool = visible and h != null and not h.aboard and g.phase in [g.PACK, g.FIGHT, g.PAY] and Town.side_at(h.position) == 2 and not g.hud.packing()
	var want := smoothstep(-5., -11., Town.local(h.position).x) if inside else 0.; mood = move_toward(mood, want, dt * (.8 if inside else 2.5)); Look.picture.set_shader_parameter("murk", lerpf(40., 21., smoothstep(0., 1., mood)))
	if g.phase == g.MENU: _told.clear(); _paid = -1
	_wink(t)
	var eye: Vector3 = g.camera.global_position; var near_: bool = visible and eye.z > 30. and Town.local(eye).x < 20.; for l in _lamps: l.light.visible = near_ and l.on > .05
	if not near_: _tuned = false; return
	for i in _sills.size(): _sills[i].visible = i == door() and _paid != g.round_number
	_doors(dt); _half = 1 - _half; for i in _springs.size(): if i % 2 == _half: _springs[i].spring.step(dt * 2., Transform3D(), Arena.wind(_springs[i].at) * .5)
	if h == null: return
	if inside and mood > .5 != _tuned and g.phase in [g.FIGHT, g.PACK] and g.act == 1 and not g.wood: _tuned = mood > .5; g._tune()
	elif _tuned and mood < .3: _tuned = false; if g.phase in [g.FIGHT, g.PACK] and not g.wood: g._tune()
	if mood > .05: Sfx.hum("loop_air", eye, .2 * mood, .5)
	var p := h.body_at(); _houses(dt, p, inside); _watch(dt, p); _creep(dt, p, inside); _birds(dt, p); _somebody(dt, p, inside); _children(t, p); _garage.visible = p.distance_to(_garage.position) > 4.5 and fmod(t, 5.3) > .22
	if inside: _bell(dt); _steps(dt, h)
## Lights go out as you come, one house after another, and come on again when you've gone. So do the lamps.
func _houses(dt: float, p: Vector3, inside: bool) -> void:
	var l := Town.local(p)
	for q in _lits:
		if q.n == null: continue
		var far: float = q.at.distance_to(l); q.wait -= dt
		if q.on and inside and far < q.r: q.on = false; q.left = .7; Sfx.play("relay", Town.world(q.at, p.y + 2.), .7, .8); _once("lights", "Somebody saw you coming with that, and put their light out")
		elif not q.on and far <= q.r + 4.5: q.wait = _rng.randf_range(2., 6.)
		elif not q.on and q.wait < 0.: q.wait = _rng.randf_range(2., 6.); q.on = _rng.randf() < .5
		q.left = maxf(0., q.left - dt); q.n.visible = q.on or q.left > .3 and fmod(q.left, .13) < .07
	for q in _lamps:
		var to := 0. if inside and q.at.distance_to(l) < 5. else 1.; q.on = move_toward(q.on, to, dt * (5. if to == 0. else .7)); var lit: bool = q.on > .5 or q.on > .05 and _rng.randf() < q.on * .7; q.bulb.visible = lit; q.light.light_energy = 2.4 * float(lit) * (.6 + .4 * q.on)
## The library looks at you. It blinks now and then, and shuts both of them if you climb on it.
func _watch(dt: float, p: Vector3) -> void:
	_blink -= dt; if _blink < -.2: _blink = _rng.randf_range(2.6, 8.)
	var c := Town.world(Vector2(d.start[0], 88.), p.y); var on_it: bool = Town.local(p).y > 87.4 and p.y > -1.6; var close := 1. - smoothstep(9., 22., p.distance_to(c)); var want := 1. if on_it else 1. if _blink < 0. else lerpf(.42, .04, close); _shut = lerpf(_shut, want, 1. - exp(-dt * (26. if _blink < .1 else 5.)))
	for e in _eyes:
		var o: Vector3 = Town.world(Vector2(e.at.x, e.at.y), e.at.z); var v := p + Vector3.UP - o; var side: float = Town.local(p).x - e.at.x; var far: float = maxf(1.5, absf(Town.local(p).y - e.at.y)); var to: Vector3 = e.rest + Town.way(Vector2(clampf(side / far * .9, -.62, .62), 0)) + Vector3.UP * clampf(v.y / v.length() * .5 + .06, -.16, .16); e.pupil.position = e.pupil.position.lerp(to, 1. - exp(-dt * 7.)); e.lid.scale.y = maxf(.03, _shut); e.pupil.visible = _shut < .9; e.eye.visible = _shut < .97
	if on_it: _once("roof", "It has shut its eyes. It would rather not know")
## Barrels and arrows, which only move while nobody looks.
func _creep(dt: float, p: Vector3, inside: bool) -> void:
	for i in _barrels.size():
		var b: Dictionary = _barrels[i]; var n: Node3D = b.n; var far := Vector2(p.x - n.position.x, p.z - n.position.z).length(); var seen := _in_view(n.position + Vector3.UP * .5); b.lift = lerpf(b.lift, .55 if far < 3.4 and inside else 0., 1. - exp(-dt * 6.)); (b.lid as Node3D).basis = Basis(Town.way(Vector2(0, 1)), -b.lift * (1. + .15 * sin(Net.now() * 9. + i)))
		if seen or not inside and far < 40.: continue
		if far > 34.: b.at = b.home; n.position = Town.at(b.at); n.rotation.y = 0.; continue
		n.rotation.y = _towards(n.position, p) - PI / 2.; if far < 2.7: continue   # near enough
		var step: Vector2 = b.at + (Town.local(p) - b.at).normalized() * 1.7 * dt; if not Town.clear(Town.at(step), .36) or _barrels.any(func(o): return o != b and o.at.distance_to(step) < .85): continue
		b.at = step; n.position = Town.at(step); b.crept += dt; if fmod(b.crept, .8) < dt and far < 14.: Sfx.play("scrape", n.position, .5, _rng.randf_range(.8, 1.1))
		if b.crept > 3. and far < 6.: _once("barrels", "Weren't the barrels over there?")
	for a in _arrows: if not _in_view(a.position, 1.): a.rotation.y = _towards(a.position, p)
## Crows turn their heads after you, and are elsewhere if you come too near.
func _birds(dt: float, p: Vector3) -> void:
	for c in _crows:
		if c.gone > 0.:
			c.gone -= dt; if c.gone > 17.: c.n.position += (Vector3.UP * 5. + (c.n.position - p).normalized() * 7.) * dt; c.n.scale = Vector3(1., 1. + .5 * sin(c.gone * 40.), 1.)
			else: c.n.visible = false
			if c.gone <= 0.: c.n.position = c.at; c.n.visible = true; c.n.scale = Vector3.ONE
			continue
		c.n.rotation.y = lerp_angle(c.n.rotation.y, _towards(c.n.position, p), 1. - exp(-dt * 5.)); if p.distance_to(c.n.position) < 5.5: c.gone = 20.; Sfx.play("caw", c.n.position, .9)
## Somebody in a hat, under a lamp, a good way off. When you look again they aren't.
func _somebody(dt: float, p: Vector3, inside: bool) -> void:
	if _spot < 0:
		_owner_wait -= dt; if _owner_wait > 0. or not inside or mood < .6: return
		var may := range(d.owners.size()).filter(func(i): var q := Town.at(Vector2(d.owners[i][0], d.owners[i][1])); var far := q.distance_to(p); return far > 13. and far < 27. and not _in_view(q + Vector3.UP, 1.2)); if may.is_empty(): _owner_wait = .5; return
		_spot = may[_rng.randi() % may.size()]; _owner.position = Town.at(Vector2(d.owners[_spot][0], d.owners[_spot][1])); _owner.scale = Vector3.ONE; _owner.visible = true; _seen_for = 0.; return
	var far := _owner.position.distance_to(p); _owner.rotation.y = atan2(p.x - _owner.position.x, p.z - _owner.position.z) + PI; if _in_view(_owner.position + Vector3.UP, .2) and far < 30.: _seen_for += dt
	if far > 10. and far < 36. and _seen_for < 2.6 and inside: return
	_owner.scale.x = move_toward(_owner.scale.x, .02, dt * 7.); if _owner.scale.x > .03: return
	if _seen_for > .4: Sfx.play("blink", _owner.position, .5, .5); _once("somebody", "There was somebody there. There was a hat, at any rate")
	_owner.visible = false; _spot = -1; _owner_wait = _rng.randf_range(4., 10.)
## Two swings go by themselves, until you get to them.
func _children(t: float, p: Vector3) -> void:
	var a := Town.way(Vector2(0, 1))
	for i in _seats.size():
		var s: Dictionary = _seats[i]; var far := p.distance_to(Town.world(Vector2(d.seats[i][0], d.seats[i][1]), d.seats[i][2])); s.wide = lerpf(s.wide, .52 if far > 4.5 else 0., .02 if far > 4.5 else .25); var v := sin(t * 2.25 + i * 1.1); s.n.basis = Basis(a, s.wide * v)
		if signf(v) != signf(s.was) and far < 18. and s.wide > .2: Sfx.play("creak", s.n.global_position, .22, 1.7 + .2 * i)
		s.was = v
func _wink(t: float) -> void:
	var s := Train.state(Train.seen); var on: bool = s.x != INF and s.x > -118. and s.x - Train.long() < -52. and (s.y > .5 or s.x < -62.); for q in _winks: for k in 2: if q[k]: q[k].visible = on and fmod(t, .9) < .45 == (k == 0)
	var h: Hero = game.me(); if on and h and Town.side_at(h.position) == 2 and fmod(t, .9) < get_process_delta_time() and Town.local(h.position).x > -16.: Sfx.play("bell", Town.world(Vector2(-4.7, 60.8), -4.), .3, 1.3)
func _doors(dt: float) -> void:
	for s in _swings: s.left -= dt; s.a = lerpf(s.a, 1. if s.left > 0. else 0., 1. - exp(-dt * (9. if s.left > 0. else 2.5))); s.n.basis = Basis(s.axis, s.to * s.a)
## Thirteen, however late it is.
func _bell(dt: float) -> void:
	if mood < .6: return
	_toll_wait -= dt; if _toll_wait > 0.: return
	_toll += 1; Sfx.play("toll", Town.world(Vector2(d.bell[0], d.bell[1]), d.bell[2]), .75); _toll_wait = 2.1; if _toll >= 13: _toll = 0; _toll_wait = 55.; _once("bell", "That was thirteen")
## When you stop, something that was walking behind you takes one step more.
func _steps(dt: float, h: Hero) -> void:
	var v := Vector2(h.velocity.x, h.velocity.z).length(); if h._on_floor and v > 4.5: _run_for += dt; return
	if v > .7: return
	if _run_for > 1.1 and h.monsters_near() == 0 and _rng.randf() < .7:
		var at := h.position + Vector3(sin(h.yaw), 0, cos(h.yaw)) * 3.2; for w in [.28, .62]: get_tree().create_timer(w, false).timeout.connect(func(): Sfx.play("step", at, .8, _rng.randf_range(.9, 1.05)))
		if _run_for > 3.: _once("steps", "You've stopped. It took one more step")
	_run_for = 0.
