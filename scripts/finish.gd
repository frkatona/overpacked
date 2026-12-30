class_name Finish
extends RefCounted
## What a string that was in time from end to end is ended with, now and then. Each is after a kind of blow everybody has seen somewhere: the shield that comes back, the sword that is
## put away before anything falls, the great arc of light, the spinning top, the hundred fists, the initial, and the kick with an explosion nobody looks at.
## Whoever does it decides what is hit; on the other copies it is only shown.

const ALL := ["ricochet", "draw", "crescent", "whirl", "barrage", "signature", "kick"]
const BY := {shield = "ricochet", one = "draw", two = "crescent", pair = "whirl", fists = "barrage", pointed = "signature"}
const SAYS := {ricochet = "Claim check", draw = "Last call", crescent = "Dead weight", whirl = "Round trip", barrage = "Handled with care", signature = "Signed for", kick = "Left luggage"}
const LONG := {ricochet = 1.3, draw = 1.45, crescent = 1.35, whirl = 1.25, barrage = 1.55, signature = 1.5, kick = 2.6}
const FAR := {ricochet = 9., draw = 7., crescent = 11., whirl = 7., barrage = 4.2, signature = 5., kick = 9.}
const WAIT := 5.             # before there can be another

var h: Hero
var game: Node
var what := ""
var t := 0.
var long := 1.
var goals := []              # ids, the nearest first
var aim := 0.
var from := Vector3.ZERO
var over := false
var _was := 0.
var _n := 0                  # how many of whatever there are many of
var _node: Node3D
var _trail: Smear
var _path := []
var _left := []              # what is taken away at the end
var _hit := {}
var _landed := -1.
var _to := Vector3.ZERO

static func start(who: Hero, kind: String, first := -1) -> Finish:
	var f := Finish.new(); f.h = who; f.game = who.game; f.what = kind; f.long = LONG[kind]; f.aim = who.yaw; f.from = who.position; var near := []
	for m in f.game.monsters.values(): var d: float = m.position.distance_to(who.position); if m.alive() and d < FAR[kind] + m.k.r: near.append([d - (100. if m.id == first else 0.), m.id])
	near.sort_custom(func(a, b): return a[0] < b[0]); f.goals = near.map(func(q): return q[1]).slice(0, 6)
	if not f.goals.is_empty(): var m: Monster = f.game.monsters[f.goals[0]]; f.aim = atan2(who.position.x - m.position.x, who.position.z - m.position.z)
	f._begin(); return f
func ahead() -> Vector3: return Vector3(-sin(aim), 0, -cos(aim))
func right() -> Vector3: return ahead().cross(Vector3.UP)
func goal(i := 0) -> Monster: return game.monsters.get(goals[i]) if i < goals.size() else null
func passed(at: float) -> bool: return _was < at and t >= at
func share() -> float: return clampf(t / long, 0., 1.)
## A blow, from whoever does it.
func _blow(ms: Array, much: float, push: Vector3, stun := .4, beat := 1, sound := "hit_big") -> void:
	if not h.mine: return
	var hits := []; var s := h._steel()
	for m in ms:
		if m == null or not m.alive(): continue
		var out: Vector3 = push if push != Vector3.ZERO else (m.position - h.position).normalized() * s.push * 1.5 + Vector3.UP * 3.
		var b := h._blow(m, s.dmg * much * (1. + .05 * mini(h.streak, 6)), out, s, stun); b.nerve = 1.2 + much * .7 if beat else much * .6; hits.append(b)
	if hits.is_empty(): return
	if beat: game.strike(hits, sound, beat, h.streak + _n)
	else: game.strike(hits, ""); Sfx.play(sound, null, .7, 1. + .04 * _n)   # one of many: nothing stands still for it
func _about(p: Vector3, r: float) -> Array: return game.monsters.values().filter(func(m): return m.alive() and m.chest().distance_to(p) < r + m.k.r)
func _begin() -> void:
	if h.mine: game.cinema({ricochet = .9, draw = 1.2, crescent = .8, whirl = .7, barrage = .95, signature = .5, kick = .8}[what], long if what != "kick" else 9., what in ["draw", "signature", "crescent", "kick"], goals[0] if goals else -1); game.hud.call_out(SAYS[what], "gold")
	Studio.it.hurry()
	match what:
		"ricochet":
			var up := Vector3.UP * .9; _path = [from + up]
			for i in goals.size(): var m := goal(i); if m: _path.append(m.chest())
			while _path.size() < 4:   # with too few to go round, it comes off the scenery
				var last: Vector3 = _path[-1]; var n := _path.size()
				if n == 1: _path.append(last + ahead() * 5.)
				elif n % 2 == 0: _path.append(last + ahead().rotated(Vector3.UP, 2.2) * 3.4 + Vector3.UP * .8)
				else: _path.append(_path[1])
			_path.append(from + up); _node = Node3D.new(); var g := Hero.gear(h.shield().id if h.shield().get("id", "") != "" else h.stats.shields[0].id if h.stats.shields.size() else ""); g.scale = Vector3.ONE * 1.35; _node.add_child(g); _node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; game.add_child(_node); _node.global_position = _path[0]; _node.visible = false; _trail = Smear.make(game, "glow", false, .17); _trail.follow(g, 1, -.9); _trail.about(Vector3.ZERO); _left = [_node, _trail]
		"draw":
			Sfx.play("sheath", from, .8); var far := 0.; for i in goals.size(): var m := goal(i); if m: far = maxf(far, (m.position - from).dot(ahead()))
			_to = from; var go := clampf(far + 2.2, 4., 9.); var y := Arena.floor_under(from + Vector3.UP * .3)
			for i in int(go / .5):   # and not over an edge
				var p := from + ahead() * (i + 1) * .5
				if absf(Arena.floor_under(p + Vector3.UP * .6) - y) > .7: break
				_to = p
		"crescent": Sfx.play("aura", from)
		"whirl": Sfx.play("whirl", from)
		"signature": Sfx.play("jab", from)
		"kick": Sfx.play("whirl", from, .8, 1.3)
## Where it takes whoever does it, step by step.
func drive(dt: float, v: Vector3) -> Vector3:
	h._safe = maxf(h._safe, .2); h.yaw = aim; h.gliding = false; h.plunging = false; h.blocking = false
	match what:
		"draw":
			if t < .44: return Vector3(0, v.y, 0)
			if t < .5: var d := _to - h.position; return Vector3(d.x, 0, d.z) / maxf(.5 - t, dt)
			return Vector3(v.x * .8, v.y, v.z * .8)
		"whirl":
			if t < .16: return Vector3(0, 0, 0)
			if t > long - .2: return Vector3(v.x * .86, v.y, v.z * .86)
			var k := int((t - .16) / .15); var m := goal(k % maxi(1, goals.size())); var at := m.position if m and m.alive() else from + ahead() * 2.5; var side := 1. if k % 2 == 0 else -1.; var to := at + (at - h.position).normalized() * 1.9 + right() * side * 1.1; var y := Arena.floor_under(h.position) + .55
			return Vector3((to.x - h.position.x) * 11., (y - h.position.y) * 12., (to.z - h.position.z) * 11.).limit_length(26.)
		"barrage", "signature":
			var m := goal(); var want := 1.35 if what == "barrage" else 2.1
			if m and m.alive() and t < .3: var d := Vector3(m.position.x - h.position.x, 0, m.position.z - h.position.z); aim = atan2(-d.x, -d.z); return Vector3(0, v.y, 0) + d.normalized() * (d.length() - m.k.r - want) * 10.
			return Vector3(0, v.y, 0)
		"kick":
			if t < .42: return Vector3(0, 7. * (1. - t / .42) + .6, 0) - ahead() * 2.2
			if _landed < 0.:
				var m := goal(); var to := m.chest() if m and m.alive() else from + ahead() * 5. - Vector3.UP * 3.; var d := to - h.position; if d.length() > 1.6: _to = d.normalized()
				return _to * 31.
			return Vector3(ahead().x, 0, ahead().z) * maxf(1.4, 19. * (1. - (t - _landed) / .4)) + Vector3.UP * v.y
	return Vector3(v.x * .7, v.y, v.z * .7)
## One step further. The one who does it calls this from the step, the others from the picture.
func step(dt: float) -> void:
	_was = t; t += dt; call("_" + what)
	if t >= long: end()
func end() -> void:
	if over: return
	over = true; h.fin = null; for n in _left: if is_instance_valid(n): n.queue_free()

func _ricochet() -> void:
	if t < .3: return
	if passed(.3) or _was < .3: _node.visible = true; Sfx.play("dash", from, .9, 1.3); _n = 0
	var legs := _path.size() - 1; var each := (long - .45) / legs; var at := (t - .3) / each; var i := clampi(int(at), 0, legs - 1); var f := clampf(at - i, 0., 1.); var end_: Vector3 = _path[i + 1] if i < legs - 1 else h.body_at() + Vector3.UP * .9; _node.global_position = (_path[i] as Vector3).lerp(end_, f); _node.rotation = Vector3(PI * .5, t * 30., 0); _trail.sample(true)
	if i > _n or at >= legs and _n < legs:   # there
		_n = i if at < legs else legs; var p: Vector3 = _path[mini(_n, legs)]
		if _n >= legs: h.stance._squash = .3; Sfx.play("block", h.position, 1., .9); Fx.ring(game, h.body_at() + Vector3.UP * .9, 1.5, "gold:2", .2); _node.visible = false; return
		var hit := _about(p, .9).slice(0, 2); Fx.star(game, p, "glow:2", 1.3); Fx.sparks(game, p, Vector3.UP, "gold:2", 10, 13., .22, 90.); if hit.is_empty(): Sfx.play("block", p, .7, 1.2)
		_blow(hit, 2.6, Vector3.ZERO, .7, 1 if _n < legs - 1 else 3)
func _draw() -> void:
	if passed(.34): Fx.star(game, h.position + right() * -.35 + Vector3.UP * .75, "pale:2", 1.1); Sfx.play("notch", h.position, .7, 1.6)
	if passed(.44): Sfx.play("dash", h.position, 1., 1.5); Fx.skirt(game, h.position, 8, 5., .35)
	if passed(.52):
		if h.mine and game._film: game.film_from([2.5, 2., 1.3, .8])   # from in front: whoever did it, and behind them the rest, who don't know yet
		_to = h.position; Fx.line(game, from + Vector3.UP * .85, _to + Vector3.UP * .85, "pale:2", .1, .5); Fx.burst(game, h.position, "dust", 6, 3., .3)
	if passed(1.12):   # and now it's put away
		Sfx.play("notch", h.position, 1., 1.2); var cut := game.monsters.values().filter(func(m): var d: Vector3 = m.position - from; var f := d.dot(ahead()); return m.alive() and f > -.8 and f < from.distance_to(_to) + .5 and absf(d.dot(right())) < 1.9 + m.k.r and absf(d.y) < 2.6) as Array
		for m in cut: var s := randf_range(-.6, .6); var o: Vector3 = (right() * cos(s) + Vector3.UP * sin(s)) * (m.k.r + 1.1); Fx.line(game, m.chest() - o, m.chest() + o, "gold:2", .13, .35); Fx.papers(game, m.chest(), Vector3.UP * 6., 7, 5, "coral:2")
		_n = 3; _blow(cut, 6., Vector3.UP * 5., 1., 3)
		if h.mine: game.shake(.25); if game.film() > .9: game.yaw = aim + PI; h.look = game.yaw; game.pitch = -.15   # they're all behind now, so that's where to look next
func _crescent() -> void:
	if t < .6 and int(t / .07) != int(_was / .07): var a := randf() * TAU; Fx.sparks(game, h.body_at() + Vector3(cos(a), .05, sin(a)) * randf_range(.6, 1.7), Vector3.UP, "glow:2" if randf() < .6 else "pale:2", 3, 9., .2, 6.); Fx.burst(game, h.body_at() + Vector3(cos(a), .1, sin(a)) * 1.3, "ground2:2", 2, 3.4, .1, 1.)
	if passed(.62):
		Sfx.play("wave", h.position); Sfx.play("slam", h.position, .8, 1.2); Fx.skirt(game, h.position, 12, 8., .45); if h.mine: game.shake(.35); game.impact(h.position + ahead() * 2. + Vector3.UP, 2)
		_node = Node3D.new(); game.add_child(_node); _node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _node.global_position = h.position + Vector3.UP * .6 + ahead() * .4; _node.rotation.y = aim; _left.append(_node)
		for q in [[150, .52, 3.1, "glow:1"], [120, .74, 3.0, "pale:2"]]: var m := MeshInstance3D.new(); m.mesh = Fx._arc(q[0], q[1]); m.material_override = Fx._sweep(q[3], "pale:2", true); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _node.add_child(m); m.transform = Transform3D(Basis(Vector3.BACK, PI / 2.) * Basis.from_scale(Vector3.ONE * q[2]), Vector3(0, .5, 1.9))
	if _node and is_instance_valid(_node) and t > .62:
		var went := (t - .62) * 17.; _node.global_position = from + ahead() * (went + .4) + Vector3.UP * .6; _node.scale = Vector3.ONE * (1. + .25 * sin(clampf((t - .62) / .7, 0., 1.) * PI)); _node.visible = t < long - .08
		if int(t / .04) != int(_was / .04): var p := from + ahead() * (went + 2.); Fx.sparks(game, Vector3(p.x, Arena.floor_under(p + Vector3.UP) + .1, p.z), ahead() + Vector3.UP * .9, "glow:2", 6, 11., .22, 40.); Fx.burst(game, Vector3(p.x, Arena.floor_under(p + Vector3.UP) + .1, p.z), "dust", 2, 2., .35)
		var caught := game.monsters.values().filter(func(m): var d: Vector3 = m.position - from; var f := d.dot(ahead()); return m.alive() and not _hit.has(m.id) and f > 0. and f < went + 2.6 and absf(d.dot(right())) < 1.5 + m.k.r and d.y < 4. and d.y > -1.5) as Array
		if not caught.is_empty():
			_n += 1; for m in caught: _hit[m.id] = true
			_blow(caught, 8., ahead() * 11. + Vector3.UP * 4., 1., 1 if _n > 1 else 3)
func _whirl() -> void:
	if t < .16 or t > long - .2:
		if passed(long - .2):
			var p := h.body_at() + Vector3.UP * .9 + ahead() * .9; for k in [-1., 1.]: Fx.line(game, p - (right() * k + Vector3.UP) * 1.2, p + (right() * k + Vector3.UP) * 1.2, "gold:2", .13, .35)
			_n += 3; Sfx.play("beat_end", h.position, .7); Fx.skirt(game, h.position, 9, 5., .35); _blow(_about(h.position + Vector3.UP, 3.), 2.4, Vector3.ZERO, .8, 3)
		return
	if int(t / .045) != int(_was / .045): var a := t * 40.; Fx.sparks(game, h.body_at() + Vector3.UP * .7, Vector3(cos(a), .2, sin(a)), "pale:2" if randf() < .5 else "gold:2", 4, 10., .2, 15.)
	if int(t / .15) != int(_was / .15): _n += 1; var at := Node3D.new(); game.add_child(at); at.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; at.global_position = h.body_at() - Vector3.UP * .2; Fx.slash(at, 2.1, 320., 1. if _n % 2 else -1., "glow2:2", .25 * (1. if _n % 2 else -1.)); at.get_tree().create_timer(.3).timeout.connect(at.queue_free); _blow(_about(h.position + Vector3.UP * .8, 1.7), 1.1, Vector3.UP * 3.5, .35, 0, "hit")
func _barrage() -> void:
	var m := goal(); var at: Vector3 = m.chest() if m and m.alive() else h.position + ahead() * 2. + Vector3.UP
	if t > .22 and t < 1.12: for k in 2:   # a great many fists
		if k == 0 and int(t / .03) == int(_was / .03): break
		var p := h.body_at() + Vector3.UP * randf_range(.45, 1.55) + right() * randf_range(-.75, .75) + ahead() * .55; var f := Fx.prop("Fist"); f.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; game.add_child(f); f.global_position = p; f.global_basis = Basis(Vector3.UP, aim + randf_range(-.16, .16)) * Basis(Vector3.BACK, randf() * TAU); f.scale = Vector3(1.2, 1.2, 1.5); var w := f.create_tween(); w.tween_property(f, "global_position", p + ahead() * randf_range(1.1, 1.6), .09); w.parallel().tween_property(f, "scale", Vector3(1.9, 1.9, 1.5), .09); w.tween_interval(.04); w.tween_callback(f.queue_free); Fx.line(game, p, p + ahead() * 1.1, "pale:2", .05, .09)
	if t > .22 and t < 1.12 and int(t / .12) != int(_was / .12):
		_n += 1; Fx.star(game, at + Vector3(randf_range(-.5, .5), randf_range(-.5, .5), randf_range(-.5, .5)), "pale:2", randf_range(.4, .7)); _blow(_about(h.position + ahead() * 1.9 + Vector3.UP * .8, 1.3), .85, Vector3.UP * .5, .3, 0, "hit"); if h.mine: game.shake(.05)
	if passed(1.24):
		Sfx.play("slam", at, .9, 1.3); Fx.ring(game, at, 2.6, "gold:2", .3); Fx.sparks(game, at, ahead(), "gold:2", 20, 20., .3, 25.); Fx.line(game, h.position + Vector3.UP * .95, at + ahead() * 3., "pale:2", .16, .25); _n = 5; _blow(_about(h.position + ahead() * 1.9 + Vector3.UP * .8, 1.5), 3., ahead() * 17. + Vector3.UP * 6., 1.1, 3)
## D, for whoever signed for all of it. In three strokes.
func _signature() -> void:
	var m := goal(); if m and m.alive() and t < .3: _to = m.chest() + (h.body_at() + Vector3.UP - m.chest()).normalized() * (m.k.r + .25)
	elif _to == Vector3.ZERO: _to = h.body_at() + Vector3.UP + ahead() * 2.
	var s := 1.1; var u := right(); var pts := [[Vector2(-.6, 1.12), Vector2(-.6, -1.12)], [Vector2(-.85, 1.), Vector2(.1, .95), Vector2(.62, .62), Vector2(.8, -.02)], [Vector2(.8, .02), Vector2(.62, -.62), Vector2(.1, -.95), Vector2(-.85, -1.)]]
	for i in 3:
		if not passed(.32 + i * .17): continue
		var st: Array = pts[i]; for k in st.size() - 1: _left.append(Fx.line(game, _to + u * st[k].x * s + Vector3.UP * st[k].y * s, _to + u * st[k + 1].x * s + Vector3.UP * st[k + 1].y * s, "gold:2", .075, 1.55 - t, 14.))
		_n = i; Sfx.play("jab", h.position, 1., 1.1 + i * .15); Sfx.play("beat", h.position, .6, Hero.note(i * 2)); Fx.sparks(game, _to + u * st[-1].x * s + Vector3.UP * st[-1].y * s, u * (st[-1].x - st[0].x) + Vector3.UP * (st[-1].y - st[0].y), "gold:2", 9, 12., .2, 20.); if m: _blow([m], .5, Vector3.UP * .4, .5, 0, "hit")
	if passed(1.22): Sfx.play("notch", h.position, .9, 1.4); Fx.star(game, _to, "pale:2", 2.); Fx.papers(game, _to, Vector3.UP * 6., 10, 5, "pink:2"); Fx.ring(game, _to, 2.2, "gold:2", .3); _n = 4; _blow(_about(_to, 1.6), 5., ahead() * 6. + Vector3.UP * 6., 1.3, 3)
func _kick() -> void:
	if _landed < 0.:
		if t > .42 and int(t / .03) != int(_was / .03): Fx.sparks(game, h.body_at() + Vector3.UP * .5, -_to, "bad:2" if randf() < .5 else "glow:2", 6, 13., .24, 14.)
		var m := goal(); var there: bool = t > .46 and (h._on_floor or m != null and m.alive() and m.chest().distance_to(h.position + Vector3.UP * .5) < m.k.r + .9 or t > 1.1)
		if there:
			_landed = t; long = t + 1.35; if h.mine and game._film: game.film_from([2.75, 2.2, 1.4, .8]); game._film.long = game._film.t + 1.35
			from = h.position; Sfx.play("impact", h.position, .8); Sfx.play("hit_big", h.position); Fx.star(game, h.position + Vector3.UP * .6 + ahead() * .6, "pale:2", 2.2); Fx.ring(game, h.position + Vector3.UP * .3, 2.6, "pale:2", .25); _blow(_about(h.position + Vector3.UP * .5 + ahead() * .6, 1.6), 2., Vector3.UP * 1.5, 1.4, 1); if h.mine: game.shake(.3)
		return
	if _was < _landed + .62 and t >= _landed + .62:   # don't look
		var p := from + Vector3.UP * .8; Sfx.play("bang", p, 1., .75); Sfx.play("slam", p, .9, .8); Fx.burst(game, p, "glow:2", 26, 13., .55); Fx.burst(game, p, "bad:2", 22, 10., .6); Fx.burst(game, p, "pale:2", 16, 7., .8, 1., 1); Fx.ring(game, from + Vector3.UP * .15, 4.6, "bad:2", .4); Fx.ring(game, from + Vector3.UP * .8, 3.2, "glow:2", .3); Fx.papers(game, p, Vector3.UP * 10., 14, 5, "coral:2", 2.); Fx.sparks(game, p, Vector3.UP, "gold:2", 22, 20., .34, 95.); _n = 4; _blow(_about(p, 3.6), 3.2, Vector3.ZERO, 1.2, 3); if h.mine: game.shake(.55); if game.film() > .9: game.yaw = aim + PI; h.look = game.yaw; game.pitch = -.15

## What it looks like, over whatever the stance was.
func pose(P: Dictionary) -> void:
	P.e = .62; P.head = Vector3.ZERO; P.tip = 0.; P.splay = .1; P.tilt = 0.; P.sway = 0.; P.lift = 0.; P.spin = 0.; P.flip = 0.; P.bare = false; P.size = Vector3.ONE; P.arm = 1.; P.arm_l = 1.; P.turn = 0.; P.bob = 0.; P.lean = Vector3.ZERO; P.crouch = 0.; P.ll = .3; P.lr = -.3
	match what:
		"ricochet":
			var back := smoothstep(0., .2, t); var go := smoothstep(.2, .34, t)
			if t < .4: P.turn = 1.2 * back - 2.0 * go; P.l = Vector3(1.4, 1.5 * back - 2.1 * go, .3); P.r = Vector3(-.4, 0, -.9); P.lean = Vector3(-.3 * go, 0, .15); P.crouch = .5 * back - .2 * go; P.ll = .9 * go; P.lr = -.7; P.arm_l = 1. + .5 * go * (1. - go) * 4.
			elif t < long - .2: P.turn = -.75; P.l = Vector3(1.65, -.5, .2); P.r = Vector3(-.7, 0, -.7); P.wrist = -2.6; P.lean = Vector3(-.15, 0, 0); P.ll = .8; P.lr = -.6; P.crouch = .3; P.head = Vector3(.1, .5 + sin(t * 9.) * .5, 0)
			else: P.l = Vector3(2.2, .2, .2); P.r = Vector3(.4, 0, -.9); P.lean = Vector3(.25, 0, 0); P.crouch = .4; P.ll = .5; P.lr = -.9; P.turn = .3
			P.guard = Vector3(-1.4, 0, 0)
		"draw":
			if t < .44: var k := smoothstep(0., .22, t); P.crouch = .85 * k; P.lean = Vector3(-.62, 0, 0) * k; P.turn = .85 * k; P.r = Vector3(.75, 1.35, 0); P.l = Vector3(.55, -.1, .35); P.wrist = -.5; P.ll = 1.15 * k; P.lr = -.95 * k; P.head = Vector3(.4, -.7, 0) * k; P.size = Vector3(1. + .04 * sin(t * 90.) * k, 1., 1.)
			elif t < .62: P.turn = -.8; P.r = Vector3(1.6, -1.45, 0); P.wrist = -3.05; P.l = Vector3(-.9, 0, .5); P.lean = Vector3(-.5, 0, 0); P.ll = 1.3; P.lr = -1.2; P.crouch = .55; P.arm = 1.35; P.size = Vector3(.85, .92, 1.5) if t < .54 else Vector3.ONE
			else: var k := smoothstep(.7, 1.08, t); P.r = Vector3(1.5, -1.3, 0).lerp(Vector3(.7, 1.3, 0), k); P.wrist = lerpf(-3.0, -.45, k); P.l = Vector3(.5, -.1, .3); P.ll = .25; P.lr = -.2; P.lean = Vector3(.06, 0, 0); P.head = Vector3(-.35, 0, 0) if t < 1.12 else Vector3(-.1, .5, 0); P.turn = lerpf(-.4, .35, k)
		"crescent":
			if t < .6: var k := smoothstep(0., .3, t); P.r = Vector3(2.65 * k + .4, .35, 0); P.l = Vector3(2.65 * k + .4, -.5, 0); P.wrist = lerpf(-1.7, -3.1, k); P.lean = Vector3(.3 * k, 0, 0); P.crouch = .35 * k; P.ll = .6; P.lr = -.6; P.arm = 1.25; P.arm_l = 1.25; P.head = Vector3(.3, 0, 0) * k; P.bob = sin(t * 80.) * .012 * k; P.lift = .12 * smoothstep(.2, .6, t); P.great = 1. + 1.1 * k
			else: var k := smoothstep(.6, .68, t); P.r = Vector3(lerpf(3.05, .7, k), .4, 0); P.l = Vector3(lerpf(3.05, .7, k), -.55, 0); P.wrist = lerpf(-3.1, -1.5, k); P.lean = Vector3(-.85, 0, 0) * k; P.crouch = .9 * k; P.ll = 1.25 * k; P.lr = -1.05 * k; P.arm = 1.25; P.arm_l = 1.25; P.head = Vector3(.5, 0, 0) * k; P.great = lerpf(2.1, 1., smoothstep(.8, 1.1, t))
		"whirl":
			if t < .16: P.crouch = 1.; P.lean = Vector3(-.4, 0, 0); P.r = Vector3(1.4, -1.5, 0); P.l = Vector3(1.4, 1.5, 0); P.turn = -.6
			elif t < long - .2: P.flip = -PI * .5; P.spin = 0.; P.roll = t * 34.; P.r = Vector3(2.6, 0, -1.25); P.l = Vector3(2.6, 0, 1.25); P.wrist = -2.9; P.ll = .2; P.lr = -.1; P.crouch = .3; P.arm = 1.2; P.arm_l = 1.2
			else: P.crouch = .95; P.ll = 1.2; P.lr = -.8; P.lean = Vector3(-.5, 0, 0); P.r = Vector3(1.3, -1.2, -.3); P.l = Vector3(1.3, 1.2, .3); P.wrist = -2.9; P.head = Vector3(.45, 0, 0)
		"barrage":
			P.ll = .95; P.lr = -.85; P.crouch = .5
			if t < .22: P.r = Vector3(.6, 1., 0); P.l = Vector3(.6, -1., 0); P.lean = Vector3(.15, 0, 0)
			elif t < 1.12: var k := int(t / .05) % 2; P.r = Vector3(1.6, -.15 + randf_range(-.3, .3), 0) if k else Vector3(.9, .9, 0); P.l = Vector3(.9, -.9, 0) if k else Vector3(1.6, .15 + randf_range(-.3, .3), 0); P.arm = 1.7 if k else .9; P.arm_l = .9 if k else 1.7; P.turn = -.4 if k else .4; P.lean = Vector3(-.4, 0, randf_range(-.08, .08)); P.bob = randf_range(-.02, .02); P.e = 1.
			elif t < 1.24: P.r = Vector3(.2, .3, -.6); P.l = Vector3(1.5, .2, 0); P.turn = -1.15; P.lean = Vector3(.2, 0, 0); P.crouch = .7
			else: P.r = Vector3(1.6, .15, 0); P.arm = 1. + 1.5 * (1. - smoothstep(1.24, 1.5, t)); P.l = Vector3(.5, -.9, 0); P.turn = .85; P.lean = Vector3(-.55, 0, 0); P.ll = 1.3; P.lr = -1.1
			P.wrist = -1.5
		"signature":
			if t < .32: P.r = Vector3(1.5, -.2, 0); P.l = Vector3(2.5, 0, .7); P.wrist = -3.05; P.turn = -.8; P.lean = Vector3(.12, 0, 0); P.ll = .8; P.lr = -.5; P.crouch = .25
			elif t < .92: var k := int((t - .32) / .17); P.r = [Vector3(1.2, .1, 0), Vector3(1.9, -.7, 0), Vector3(1.1, -.6, 0), Vector3(1.4, .7, 0)][mini(k, 3)]; P.arm = 1.35; P.wrist = -3.05; P.l = Vector3(2.6, 0, .8); P.turn = [.2, -.5, .3, .5][mini(k, 3)]; P.lean = Vector3(-.35, 0, 0); P.ll = 1.2; P.lr = -.9; P.crouch = .4
			else: var k := smoothstep(.95, 1.15, t); P.lean = Vector3(-1.05, 0, 0) * k; P.r = Vector3(.9, 1.1, 0).lerp(Vector3(.9, 1.35, 0), k); P.wrist = -1.0; P.l = Vector3(-.5, 0, 1.45); P.ll = .7 * k; P.lr = -.35 * k; P.head = Vector3(-.4, 0, 0) * k; P.crouch = .25 * k   # a bow
		"kick":
			if t < .42: var k := smoothstep(0., 1., t / .42); P.flip = k * TAU; P.ll = 1.8 * sin(k * PI); P.lr = 1.6 * sin(k * PI); P.r = Vector3(1.2, .8, 0); P.l = Vector3(1.2, -.8, 0); P.lean = Vector3(-.4, 0, 0); P.wrist = -1.
			elif _landed < 0.: P.flip = .95; P.ll = 1.45; P.lr = .45; P.lean = Vector3(.1, 0, 0); P.r = Vector3(-.6, 0, -.8); P.l = Vector3(-.4, 0, .9); P.size = Vector3(.88, 1.22, .88); P.wrist = -1.
			elif t < _landed + .4: P.crouch = .8; P.lean = Vector3(.35, 0, 0); P.ll = 1.2; P.lr = .3; P.r = Vector3(.8, 0, -1.2); P.l = Vector3(.8, 0, 1.2)
			else: var k := t - _landed - .4; P.ll = sin(k * 7.) * .45; P.lr = -P.ll; P.lean = Vector3(.04, 0, sin(k * 7.) * .05); P.r = Vector3(.2 - sin(k * 7.) * .3, 0, -.15); P.l = Vector3(.2 + sin(k * 7.) * .3, 0, .15); P.head = Vector3(.1, 0, 0); P.size = Vector3(1., 1.04, 1.)
