extends "res://tools/blades.gd"
## Everybody in the game, and how they move, written down for Blender:  godot --headless --path . --fixed-fps 30 -- --lab --quiet --solo --steady --cast=knight|strings|ends|luggage|acts|lions|people|stage|figures --dir=...
## Nobody here has animations in a file: they are worked out as they go (stance.gd, monster.gd, actor.gd and so on). So each is made to do everything it can do, by the game's own code, thirty times a second, and where every
## piece of it is goes into a file. tools/make_cast.py makes tools/rigs/characters.blend of them.
## They stay where they are, and look along -z: how far they get is up to whoever uses it. How high they jump is in it.

const DT := 1. / 30.
const GEAR := {Sword = "porter", Spear = "spear", Sword2 = "dirk", Shield = "lid", Compass = "compass"}
class Cast:
	var name := ""; var kind := "figure"; var nodes := []; var clips := []; var at := {}; var root := Transform3D.IDENTITY; var src := {}; var lifts := Callable(); var _now := []; var who: Hero
	## A figure and everything in it, as it was built. fresh: the same from its file, for how it stands when nobody moves it.
	func _init(n: String, k: String) -> void: name = n; kind = k
	func take(top: Node3D, fresh: Node3D = null, skip := []) -> Cast:
		_walk(top, -1, fresh, skip, true); return self
	static func bare(n: Node) -> String: var k := str(n.name); return k.left(-4) if k.length() > 4 and k[-4] == "_" and k.right(3).is_valid_int() else k
	func _walk(n: Node3D, parent: int, fresh: Node, skip: Array, first := false) -> void:
		if n is Light3D or n is CPUParticles3D or n is Smear or n in skip: return
		var k := "Root" if first else bare(n); while at.has(k): k += "+"
		var was: Node3D = null; if fresh and not first: for q in fresh.find_children("*", "Node3D", true, false): if bare(q) == k: was = q; break
		add(k, parent, Transform3D.IDENTITY if first else was.transform if was else n.transform, meshes(n), n); var i := nodes.size() - 1; for c in n.get_children(): if c is Node3D: _walk(c, i, fresh, skip)
	func add(k: String, parent: int, rest: Transform3D, m: Array, from: Node3D) -> void: at[k] = nodes.size(); src[k] = from; nodes.append({name = k, parent = parent, rest = _flat(rest), mesh = m})
	static func _flat(t: Transform3D) -> Array: var q := t.basis.get_rotation_quaternion(); var s := t.basis.get_scale(); return [t.origin.x, t.origin.y, t.origin.z, q.x, q.y, q.z, q.w, s.x, s.y, s.z]
	## Its faces, by what kind of thing they are, in its own space or some other's.
	static func meshes(n: Node3D, by := Transform3D.IDENTITY) -> Array:
		var out := []; if not n is MeshInstance3D or n.mesh == null: return out
		for i in n.mesh.get_surface_count():
			var a: Array = n.mesh.surface_get_arrays(i); var mat: Material = n.get_surface_override_material(i); var k := "dark"; if mat is ShaderMaterial and mat.get_shader_parameter("kind") != null: k = Look.data.kinds[int(mat.get_shader_parameter("kind"))]
			var v := PackedVector3Array(); for p in a[Mesh.ARRAY_VERTEX]: v.append(by * p)
			var w := PackedVector3Array(); for p in a[Mesh.ARRAY_NORMAL]: w.append((by.basis * p).normalized())
			var f: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(v.size())); out.append({kind = k, v = Marshalls.raw_to_base64(v.to_byte_array()), n = Marshalls.raw_to_base64(w.to_byte_array()), f = Marshalls.raw_to_base64(f.to_byte_array())})
		return out
	## Something that is held: all of it in one piece, moved by whatever holds it.
	func hold(k: String, by: String, thing: Node3D, from: Node3D) -> void:
		var m := []; for q in [thing] + thing.find_children("*", "MeshInstance3D", true, false):
			var t := Transform3D.IDENTITY; var p: Node = q; while p != null: t = (p as Node3D).transform * t; if p == thing: break
			else: p = p.get_parent()
			m.append_array(meshes(q, t))
		add(k, at[by], Transform3D.IDENTITY, m, from)
	func begin(n: String) -> void: _now = [n, PackedFloat32Array(), 0]
	func grab() -> void:
		for q in nodes:
			var o: Variant = src.get(q.name); if o is String: o = who.get(o)   # what is in the knight's hands comes and goes
			var t: Array; if not is_instance_valid(o):
				t = q.rest.duplicate(); if q.has("gear"): t[7] = 0.; t[8] = 0.; t[9] = 0.
			else:
				var T: Transform3D = o.transform if q.parent >= 0 else root * o.transform; if q.parent < 0 and lifts.is_valid(): T.origin.y += lifts.call()
				if o.top_level: T = Transform3D.IDENTITY
				t = _flat(T); if not o.visible and q.parent >= 0: t[7] = 0.; t[8] = 0.; t[9] = 0.
			_now[1].append_array(PackedFloat32Array(t))
		_now[2] += 1
	func end() -> void: clips.append({name = _now[0], frames = _now[2], data = Marshalls.raw_to_base64((_now[1] as PackedFloat32Array).to_byte_array())})
	func out() -> Dictionary: return {name = name, kind = kind, nodes = nodes, clips = clips}

var all_ := []
func _init() -> void: key = "cast"
func frame() -> void: await get_tree().process_frame
## A stretch of time, written down. each is told how far it has got, before every picture.
func clip(c: Cast, n: String, long: float, each := Callable()) -> void:
	c.begin(n); for i in maxi(2, roundi(long / DT)):
		if each.is_valid(): each.call(i * DT)
		await frame(); c.grab()
	c.end()
func done_(part: String) -> void:
	var n := 0; for c in all_: n += c.clips.size()
	var f := FileAccess.open("%s/%s.json" % [Net.args.dir, part], FileAccess.WRITE); f.store_string(JSON.stringify(all_.map(func(c): return c.out()))); f.close(); print("UNDER ok    %s: %d figures, %d moves" % [part, all_.size(), n]); through = true

# The knight -----------------------------------------------------------------------------------------------------------------------

## Whoever plays: the figure on the screen, with everything there is to hold and the coat from the end, which only shows where it's wanted.
func _hero() -> Cast:
	var fresh: Node3D = load("res://models/hero.glb").instantiate(); var c := Cast.new("Knight", "knight"); c.take(h._model, fresh, [h._blade, h._guard, h._blade2]); fresh.free(); c.root = Transform3D(Basis(), Vector3(0, .8, 0))
	for q in [["Sword", "HandR"], ["Spear", "HandR"], ["Sword2", "HandL"], ["Shield", "HandL"], ["Compass", "HandL"]]:
		var g_ := Hero.gear(GEAR[q[0]], true); if q[0] == "Shield": g_.scale = Vector3.ONE * 1.12; g_.position = Vector3(-.05, 0, -.12)
		if q[0] == "Compass": g_.position = Vector3(-.05, 0, -.12); g_.rotation = Vector3(-1.3, .3, 0)
		c.hold(q[0], q[1], g_, null); c.nodes[-1].gear = true; g_.free()
	var them: Node3D = load("res://models/people.glb").instantiate(); for k in ["Torso", "ArmL", "ArmR"]: var bit: Node3D = them.find_child("Worn" + k); Look.dress(bit, true); c.add("Worn" + k, c.at[k], Transform3D.IDENTITY, Cast.meshes(bit), null); c.nodes[-1].gear = true
	them.free(); all_.append(c); c.lifts = func() -> float: return h.position.y - _floor
	return c
var _floor := 0.
## What is in the hands: a kit and a grip.
func kit(c: Cast, things: Array, grip: String) -> void:
	await pack(things, grip); for i in 3: await frame()
	c.who = h; c.src.Sword = "_blade" if things and things[0] == "porter" else null; c.src.Spear = "_blade" if things and things[0] == "spear" else null; c.src.Sword2 = "_blade2" if grip == "pair" else null; c.src.Shield = "_guard" if grip == "shield" else null
## Takes the knight out of the world's hands, to be moved by whoever records them.
func still(v := Vector3.ZERO, floor_ := true) -> void: h.set_physics_process(false); h.position = Vector3(0, .05, 10.5); h.velocity = v; h._on_floor = floor_; h.yaw = 0.; h._dash = 0.; h.stance.rolling = 9.; h.stance._somersault = 9.; h.blocking = false; h.plunging = false; h._stagger = 0.; h.stance.idle = 0.; h.stance.fidget = ""; h.stance._skid = 0.; h.stance._hero = 0.; h.stance._yaw = 0.; _floor = .05
func goes() -> void: h.position += h.velocity * DT; h.reset_physics_interpolation()
func _knight() -> void:
	await kit(null_cast(), ["porter", "lid"], "shield"); var c := _hero(); await kit(c, ["porter", "lid"], "shield"); var on := func(v: Vector3) -> Callable: return func(_t): h.velocity = v; h.stance.idle = 0.; goes()
	still(); for i in 20: h.stance.idle = 0.; await frame()
	await clip(c, "Idle", TAU / 1.05, func(_t): h.stance.idle = 0.)
	for q in [["Walk", 2.4], ["Run", Hero.SPEED], ["Sprint", 9.8]]:
		still(Vector3(0, 0, -q[1])); for i in 18: goes(); await frame()
		await clip(c, q[0], 2. * TAU / (4.4 + q[1] * 1.12), on.call(Vector3(0, 0, -q[1])))
	still(Vector3(0, 0, -6.9)); for i in 12: goes(); await frame()
	await clip(c, "Stop", .6, func(t): h.velocity = Vector3(0, 0, -maxf(0., 6.9 - t * 60.)); goes())
	var foe_ := foe("snapcase", Vector3(0, 0, 4.)); foe_.go(Monster.STUN); foe_.stun_for = 1e9; still(); for i in 10: await frame()
	await clip(c, "Idle, enemies near", 2. * TAU / 5.4, func(_t): foe_.clock = 0.); clear(); g.monsters.clear(); await frame()
	var hp: float = h.hp; h.hp = h.top_hp * .15; still(); for i in 10: await frame()
	await clip(c, "Idle, low health", TAU / 6.4 * 2., func(_t): h.stance.idle = 0.); h.hp = hp
	var up := func(v0: float, twice: float) -> Callable: return func(t):
		if t < DT: h.velocity = Vector3(0, v0, 0); h._on_floor = false; h.stance.jumped(false)
		elif twice > 0. and absf(t - twice) < DT * .5: h.velocity.y = v0 * .92; h.stance.jumped(true)
		elif not h._on_floor: h.velocity.y -= Hero.G * DT
		goes(); if t > .1 and h.position.y <= .05 and h.velocity.y < 0.: h.position.y = .05; h.velocity = Vector3.ZERO; h._on_floor = true
	still(); await clip(c, "Jump", 1.1, up.call(Hero.JUMP, 0.)); still(); await clip(c, "Double jump", 1.6, up.call(Hero.JUMP, .4))
	still(Vector3(0, -15., 0), false); h.stance._air = 1.2; h.position.y = 20.; _floor = 20.; for i in 8: h.stance._air = 1.2; await frame()
	await clip(c, "Falling", 1., func(_t): h.stance._air = 1.3; h.velocity = Vector3(0, -15., 0)); h.position.y = .05; _floor = .05; h.velocity = Vector3(0, -17., 0); await frame(); await clip(c, "Hard landing", .8, func(_t): h._on_floor = true; h.velocity = Vector3.ZERO; h.stance.idle = 0.)
	still(Vector3(0, 0, -6.9)); for i in 6: goes(); await frame()
	await clip(c, "Roll", .55, func(t):
		if t < DT: h.stance.rolled()
		h.velocity = Vector3(0, 0, -11.4 if t < .3 else -6.9); goes())
	still(Vector3(0, 0, -11.4), false); h.position.y = 3.; _floor = 3.; await clip(c, "Air dash", .45, func(t): h._dash = .3 - t; h.velocity = Vector3(0, 0, -11.4) if t < .3 else Vector3(0, -2., -6.); h.position.z -= .3; h.reset_physics_interpolation())
	still(); for i in 4: h.blocking = true; await frame()
	await clip(c, "Shield up", 1.5, func(_t): h.blocking = true; h.stance.idle = 0.); await clip(c, "Shield up, walking", 1.6, func(_t): h.blocking = true; h.velocity = Vector3(0, 0, -2.6); goes())
	still(Vector3(0, 0, -11.)); h.blocking = true; await clip(c, "Shield bash", .5, func(t): h._dash = .3 - t; h.blocking = t < .35; h.velocity = Vector3(0, 0, -11. if t < .3 else 0.); goes())
	still(Vector3(0, 6., 0), false); h.position.y = 1.5; await clip(c, "Plunge", .75, func(t): h.plunging = h.position.y > .06; h.velocity.y = 6. - 20. * t if t < .3 else -26.; h._on_floor = not h.plunging; goes(); h.position.y = maxf(.05, h.position.y))
	still(); await clip(c, "Staggered", .9, func(t): h._stagger = .8 if t < .6 else 0.); still(); h.down = true; for i in 15: await frame()
	await clip(c, "Knocked out", TAU / 1.6, func(_t): h.down = true); h.down = false; still(); for i in 14: await frame()
	h.kneel = 0.; for i in 20: await frame()
	await clip(c, "Kneeling", TAU / 1.7, func(_t): h.kneel = 1.); h.kneel = -1.; still(); for i in 10: await frame()
	h.velocity = Vector3(0, -2., -3.); await clip(c, "Gliding", TAU / 1.9, func(_t): h.gliding = true; h._on_floor = false; h.velocity = Vector3(0, -2., -3.); h.position = Vector3(0, .05, 10.5); h.reset_physics_interpolation()); h.gliding = false
	var phase_: int = g.phase; g.phase = g.PAY
	for w in [true, false]:
		g.won = w; still(); for i in 10: await frame()
		await clip(c, "Round won" if w else "Round lost", TAU / 6.2 * 4. if w else TAU / 1.4)
	g.phase = phase_; g.won = false
	for q in [["porter", "shield", ["knock", "scan", "hitch"], ["porter", "lid"]], ["porter", "one", ["toss", "twirl"], ["porter"]], ["porter", "two", ["plant", "shoulder", "stretch"], ["porter"]], ["porter", "pair", ["cross"], ["porter", "dirk"]], ["", "one", ["box"], []]]:
		await kit(c, q[3], q[1])
		for f in q[2]:
			still(); for i in 12: h.stance.idle = 0.; await frame()
			await clip(c, "Fidget: " + f, Stance.LONG[f] + .3, func(t):
				h.stance.idle = 0.
				if t < DT: h.stance.fidget = f; h.stance._f = 0.)
	h.set_physics_process(true); done_("knight")
func null_cast() -> Cast: return Cast.new("", "")
## Every swing there is, with what it is swung with, and on the ground or in the air.
func _strings() -> void:
	await kit(null_cast(), ["porter", "lid"], "shield"); var c := _hero()
	for q in [["Sword and shield", ["porter", "lid"], "shield"], ["One hand", ["porter"], "one"], ["Two hands", ["porter"], "two"], ["Two swords", ["porter", "dirk"], "pair"], ["Spear", ["spear"], "one"], ["Fists", [], "one"]]:
		await kit(c, q[1], q[2]); var set_: Array = Moves.of(q[2], h.sword().id); still(); for i in 8: h.stance.idle = 0.; await frame()
		await clip(c, q[0] + ": idle", 2., func(_t): h.stance.idle = 0.)
		for i in set_.size():
			var m: Dictionary = set_[i]; var long: float = clampf(h.sword().get("time", .4) * m.t, .28, 1.45); still(); h._long = long; h.swing(m.n, h.held); await clip(c, "%s: swing %d" % [q[0], i + 1], long + .15, func(_t): h.stance.idle = 0.)
		var n := [-1]; var next := [0.]; var whole: Array = set_.map(func(m): return clampf(h.sword().get("time", .4) * m.t, .28, 1.45)); var sum := .3; for i in set_.size(): sum += whole[i] * set_[i].beat
		still(); await clip(c, q[0] + ": whole combo", sum + .1, func(t):
			h.stance.idle = 0.
			if n[0] < set_.size() - 1 and t >= next[0]: n[0] += 1; h._long = whole[n[0]]; next[0] = t + whole[n[0]] * set_[n[0]].beat; h.swing(set_[n[0]].n, h.held))
		for i in 6: await frame()
	await kit(c, ["porter", "lid"], "shield")
	for w in Moves.AIR:
		var m: Dictionary = Moves.air(w); var long: float = clampf(h.sword().get("time", .4) * m.t, .28, 1.45); still(Vector3(0, 2., 0), false); h.position.y = 3.; _floor = 3.; for i in 4: await frame()
		h._long = long; h.swing(m.n, h.held); await clip(c, "Air: " + m.say, long + .1, func(_t): h.velocity = Vector3(0, 1., 0); h.stance._somersault = 9.)
	h.set_physics_process(true); done_("strings")
## The finishers, on somebody who stands still for them; and how the knight stands on the menus and in conversation.
func _ends() -> void:
	await kit(null_cast(), ["porter", "lid"], "shield"); var c := _hero()
	for q in [["ricochet", ["porter", "lid"], "shield"], ["draw", ["porter"], "one"], ["crescent", ["porter"], "two"], ["whirl", ["porter", "dirk"], "pair"], ["barrage", [], "one"], ["signature", ["spear"], "one"], ["kick", ["porter", "lid"], "shield"]]:
		await kit(c, q[1], q[2]); h.set_physics_process(true); _floor = .0; await secs(.3); clear(); g.monsters.clear(); var m := dummy("trunk", Vector3(0, 0, -2.4)); await step(2); h._fin_wait = 0.; h.look = 0.; h.yaw = 0.; h._finish(q[0]); c.begin("Finisher: " + Finish.SAYS[q[0]]); var n := 0
		while n < 110 and (h.fin or n < 6): await frame(); c.grab(); n += 1
		for i in 6: await frame(); c.grab()
		c.end(); check("the finisher %s" % q[0], n > 20, n); clear(); g.monsters.clear(); await secs(.3)
	var held: Dictionary = c.src.duplicate(); var lift := c.lifts; c.lifts = Callable(); var layer := CanvasLayer.new(); g.add_child(layer); var p := Poser.new(); layer.add_child(p); var here := func(of: Node3D) -> void:
		for k in c.src: var q := of if k == "Root" else of.find_child(k, true, false); c.src[k] = q if q else null
	here.call(p._model); c.src.Sword = p._hand; c.src.Compass = null; c.root = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	for k in Poser.P: p.strike_pose(k); for i in 24: await frame()
	for k in Poser.P: p.strike_pose(k, true); await clip(c, "Menu: " + k, 1.6)
	p.queue_free()
	for q in [["knight", ["mild", "proud", "sad", "shock", "worry"]], ["heir", ["cheer", "soft"]]]:
		var a := Actor.new(1.); layer.add_child(a); a.visible = true; a.be(q[0]); here.call(a._model); var hand: Node = a._n.HandR; c.src.Sword = hand.get_child(hand.get_child_count() - 1) if q[0] == "knight" else null
		for k in ["Torso", "ArmL", "ArmR"]: c.src["Worn" + k] = null
		if q[0] == "heir": for k in ["Torso", "ArmL", "ArmR"]: c.src["Worn" + k] = a._n[k].get_child(a._n[k].get_child_count() - 1)
		for m in q[1]: await _mood(c, a, m, ("Wearing the coat: " if q[0] == "heir" else "Talking: ") + m)
		a.queue_free()
	c.src = held; c.lifts = lift; done_("ends")

# The luggage ------------------------------------------------------------------------------------------------------------------------

const SAY := ["Bite", "Slam", "Charge", "Spit", "Call", "Cut", "Backhand", "Spin", "Lunge", "Fan", "Whistle", "Drop", "Sweep", "Pounce", "Pillars"]
## One of them, that nobody but us tells what to do: as it stands about, goes, winds up, strikes and gets its breath back, and what becomes of it.
func _bag(kind: String, title: String, does: Array) -> Cast:
	var m := Monster.make(g, 7, kind, Vector3(0, 0, 3.), 1, 1.); g.add_child(m); m.set_physics_process(false); m.target = h; m.yaw = 0.; m.strike = 1; m._shown = 1; m.hp = m.top_hp; m._remarks = 9; if kind == "fitting": m.dress(0)
	var fresh: Node3D = (Monster._lions if kind in Monster.LIONS else Monster._models).instantiate(); var mine: Node3D = fresh.find_child(kind.capitalize(), false); if mine == null: mine = fresh.find_child(kind.capitalize())
	var c := Cast.new(title, "luggage"); c.take(m._figure, mine); fresh.free(); c.root = Transform3D(Basis(), Vector3(0, m.k.h * .5, 0)); all_.append(c); var up := [0.]; c.lifts = func() -> float: return up[0]
	var card := func() -> void: m.clock += DT; if Studio.it.card(m): Studio.it.card(m).visible = true
	var to := func(s: int) -> void: m.go(s); m.vel = Vector3.ZERO; m.position = Vector3(0, 0, 3.)
	if kind in Monster.ACTS or kind in Monster.LIONS: to.call(Monster.EMERGE); await clip(c, "Arrives", 2.2 if kind == "lion" else 1.2, func(_t): card.call())
	else: m._figure.scale = Vector3.ONE * .05; to.call(Monster.EMERGE); await clip(c, "Arrives", .8, func(_t): card.call())
	if kind == "fitting": m.dress(0)
	to.call(Monster.CHASE); for i in 30: card.call(); await frame()
	await clip(c, "Idle", 7.6 if not m.boss() else 4., func(_t): card.call(); m.clock = 0.)
	if kind == "fitting":
		for n in 2: m.dress(n + 1); await clip(c, ["Idle, in the conductor's coat", "Idle, in the traveller's coat"][n], 2.8, func(_t): card.call(); m.clock = 0.)
		m.dress(0)
	var pace: float = m.k.speed; if pace > 0.:
		for i in 20: m.vel = Vector3(0, 0, -pace); m.position.z = 3. - i * pace * DT; card.call(); await frame()
		var cycle: float = {snapcase = TAU / 7., purse = TAU / 7., hamper = TAU / 7., trunk = TAU / 6., duffel = TAU / 6., hatbox = TAU / 3.4, wardrobe = TAU / 1.6, fitting = TAU / 5.5, coat = TAU / 4.}.get(kind, TAU / (2. + pace * (1.15 if kind == "lion" else 2.6))); await clip(c, "Moves", cycle * 2., func(t): m.vel = Vector3(0, 0, -pace); m.position.z = 3. - fmod(t, 1.4) * 0. - t * pace; card.call())
	for a in does:
		to.call(Monster.CHASE); for i in 12: card.call(); await frame()
		m.attack = a; m.go(Monster.WINDUP); var w := m.wind(); var hit: float = Monster.MOVES[a].hit if Monster.MOVES.has(a) else m.k.hit; var rest: float = minf(m.k.rest, .9)
		await clip(c, "Attack: " + SAY[a], w + hit + rest, func(_t):
			card.call()
			if m.state == Monster.WINDUP and m.clock >= w: m.go(Monster.STRIKE)
			elif m.state == Monster.STRIKE and m.clock >= hit: m.go(Monster.RECOVER))
	if kind != "dummy" and kind != "wardrobe" and kind != "fitting":
		to.call(Monster.CHASE); for i in 8: card.call(); await frame()
		m.go(Monster.LEAP); await clip(c, "Leap", .85, func(t):
			card.call(); m.vel = Vector3(0, 9. - 26. * t * .82, -3.) if t < .72 else Vector3.ZERO; up[0] = maxf(0., up[0] + m.vel.y * DT) if t < .72 else 0.
			if t >= .72 and m.state == Monster.LEAP: m.go(Monster.CHASE)); up[0] = 0.
	to.call(Monster.STUN); m.stun_for = 9.; await clip(c, "Stunned", TAU / 7. * 2., func(_t): card.call())
	if not m.boss() : to.call(Monster.FLUNG); await clip(c, "Knocked flying", .7, func(_t): card.call()); to.call(Monster.CHASE)
	if kind == "lion": m.hp = m.top_hp * .1; to.call(Monster.CHASE); for i in 12: card.call(); await frame()
	if kind == "lion": await clip(c, "Limping", TAU / (2. + 1.6 * 1.15) * 1., func(_t): m.vel = Vector3(0, 0, -1.6); card.call())
	m.queue_free(); await frame(); return c
func _luggage() -> void:
	h._safe = 1e9; h.position = Vector3(0, .05, 10.5); g.yaw = 0.
	for q in [["snapcase", "Snapcase", [Monster.BITE]], ["purse", "Purse", [Monster.BITE]], ["hatbox", "Hatbox", [Monster.BITE]], ["duffel", "Duffel", [Monster.SPIT]], ["hamper", "Hamper", [Monster.BITE]], ["trunk", "Trunk", [Monster.SLAM, Monster.CHARGE]]]: await _bag(q[0], q[1], q[2])
	done_("luggage")
func _acts() -> void:
	h._safe = 1e9; var layer := CanvasLayer.new(); g.add_child(layer)
	for q in [["wardrobe", "Wardrobe", [Monster.SLAM, Monster.CHARGE, Monster.SPIT, Monster.CALL], "it", ["grave", "mild", "proud", "sad", "shock", "soft", "stern"]], ["fitting", "Fitting", [Monster.CUT, Monster.BACK, Monster.SPIN, Monster.SLAM, Monster.CHARGE, Monster.FAN, Monster.WHISTLE], "", []], ["coat", "Coat", [Monster.CUT, Monster.BACK, Monster.SPIN, Monster.SWEEP, Monster.LUNGE, Monster.FAN, Monster.DROP], "coat", ["curious", "grave", "mild", "soft", "warm"]]]:
		var c: Cast = await _bag(q[0], q[1], q[2]); if q[3] == "": continue
		var a := Actor.new(1.); layer.add_child(a); a.visible = true; a.be(q[3]); c.lifts = Callable(); c.root = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO); _from(c, a._model); for m in q[4]: await _mood(c, a, m, "Talking: " + m)
		a.queue_free()
	done_("acts")
func _lions() -> void:
	h._safe = 1e9
	for q in [["lion", "Lion", [Monster.CUT, Monster.BACK, Monster.SPIN, Monster.SLAM, Monster.LUNGE, Monster.DROP]], ["heads", "Heads", [Monster.FAN, Monster.PILLARS, Monster.CUT]], ["tails", "Tails", [Monster.POUNCE, Monster.CUT]]]: await _bag(q[0], q[1], q[2])
	done_("lions")

# People, and what stands in for them ------------------------------------------------------------------------------------------------

## From now on it's moved by another of the same figure.
func _from(c: Cast, of: Node3D) -> void:
	c.src.Root = of; for q in of.find_children("*", "Node3D", true, false): if c.src.has(Cast.bare(q)): c.src[Cast.bare(q)] = q
## A mood: listening for a second and a bit, and then speaking.
func _mood(c: Cast, a: Actor, m: String, n: String) -> void:
	a.feel(m); a.talking = false; for i in 24: await frame()
	await clip(c, n, 2.6, func(t):
		a.talking = t > 1.1
		if a.talking and fmod(t, .16) < DT: a.syllable())
	a.talking = false
func _people() -> void:
	var layer := CanvasLayer.new(); g.add_child(layer)
	for q in [["loomis", "Mr. Loomis", [["loomis", "", ["mild", "curious", "panic", "resolute", "shamed", "shock", "soft", "warm", "worry"]]]], ["stamps", "Mrs. Stamps", [["stamps", "", ["stern", "cheer", "curious", "proud", "sad", "shock", "shout", "sly", "soft", "warm"]]]], ["dell", "Dell", [["dell", "On the telephone: ", ["mild", "cheer", "curious", "soft", "warm"]], ["girl", "In 1961: ", ["cheer", "curious", "proud", "resolute", "shamed", "soft", "worry"]]]]]:
		var c: Cast = null
		for w in q[2]:
			var a := Actor.new(1.); layer.add_child(a); a.visible = true; a.be(w[0])
			if c == null: var fresh: Node3D = load("res://models/people.glb").instantiate(); c = Cast.new(q[1], "people"); c.take(a._model, fresh.find_child(Actor.CAST[w[0]][1])); fresh.free(); c.root = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO); all_.append(c)
			else: _from(c, a._model)
			for m in w[2]: await _mood(c, a, m, (w[1] if w[1] else "Talking: ") + m)
			a.queue_free()
		if q[0] != "dell":
			var f := Evening.Folk.make(q[0].capitalize(), Vector3(0, .1, 4.), 1.); g.add_child(f); await frame(); _from(c, f.get("_n").Body.get_parent()); c.root = Transform3D(Basis(), Vector3(0, .85, 0)); for i in 20: await frame()
			await clip(c, "At the counter", 6., func(t): if absf(t - 3.) < DT * .5: f.speak(1.6)); f.queue_free()
	done_("people")
## The dummy, the band with its fourth, and the birds.
func _stage() -> void:
	var u := Dummy.stand(g, Vector3(0, 0, 3.), 0.); g.add_child(u); u.set_physics_process(false); var fresh: Node3D = load("res://models/evening.glb").instantiate(); var c := Cast.new("Practice dummy", "stage"); c.take(u._figure, fresh.find_child("Dummy", true, false)); fresh.free(); c.root = Transform3D(Basis(), Vector3(0, u.k.h * .5, 0)); all_.append(c); u.state = Monster.CHASE; for i in 10: await frame()
	await clip(c, "Idle", TAU / 1.3)
	for q in [["Hit from the front", Vector2(9., 0.)], ["Hit from the left", Vector2(0., -9.)], ["Hit from the right", Vector2(0., 9.)]]: u._tilts = q[1]; u._pose = Vector3(1.25, .8, 1.25); await clip(c, q[0], 1.6); for i in 20: await frame()
	for left in [true, false]: u._left = left; u.go(Monster.WINDUP); await clip(c, "Punch, %s" % ("left" if left else "right"), 1.9, func(_t):
		u.clock += DT
		if u.state == Monster.WINDUP and u.clock >= Dummy.WARNS: u.go(Monster.STRIKE)
		elif u.state == Monster.STRIKE and u.clock > .34: u.go(Monster.RECOVER)); u.go(Monster.CHASE)
	u.go(Monster.STUN); await clip(c, "Stunned", TAU / 7. * 2.); u.queue_free()
	# The three on the stage, who are bolted to it
	var d: Deacon = g.arena.deacon; var fw := Arena.under_world(Vector2(1, 0), 0.).normalized()
	for b in d._band:
		var body: Node3D = d._band[b].body; var k := Cast.new({possum = "Deacon Possum", hen = "Hen (band)", hound = "Hound (band)"}.get(b, b), "stage"); k.take(body); k.nodes[0].rest = Cast._flat(Transform3D.IDENTITY); k.nodes[0].home = true
		k.root = Transform3D(Basis(Vector3.UP, -atan2(-fw.x, -fw.z)), Vector3.ZERO) * Transform3D(Basis(), -(body.get_meta("home") as Transform3D).origin); var foot := 99.; for q in [body] + body.find_children("*", "MeshInstance3D", true, false): if q is MeshInstance3D: foot = minf(foot, (body.global_transform.affine_inverse() * q.global_transform * q.get_aabb()).position.y)
		k.root.origin.y -= foot; all_.append(k); k.nodes[0].rest = Cast._flat(k.root * (body.get_meta("home") as Transform3D))
	h.set_physics_process(false); h.position = d.at3(-84., 64., d.D.floor + .1); for i in 30: await frame()
	var three: Array = all_.filter(func(q): return q.kind == "stage" and q.name != "Practice dummy"); for q in [["Watches you", 5., -1.], ["Performs", 60. / 118. * 16., 0.]]:
		if q[2] >= 0.: d._show = 2.
		for k in three: k.begin(q[0])
		for i in roundi(q[1] / DT): h.position = d.at3(-84., 64. + 5. * sin(i * DT * 1.2), d.D.floor + .1); await frame(); for k in three: k.grab()
		for k in three: k.end()
	d._show = -1.
	# and the fourth, who isn't
	var f: Fourth = d.fourth; f.set_process(false); f.visible = true; var gone: Node3D = load("res://models/fourth.glb").instantiate(); var o := Cast.new("Mr. Loomis as the goat", "people"); f.state = Fourth.ON; f._mask = 1.; f._flute = 0.; f._pose(0., 0.); o.take(f._figure, gone.find_child("Fourth", true, false)); gone.free(); o.root = Transform3D(Basis(), Vector3(0, 1.05, 0)); all_.append(o); var hop := [0.]; o.lifts = func() -> float: return hop[0]
	var act := func(n: String, long: float, s: int, each: Callable) -> void: f.state = s; await clip(o, n, long, func(t): var v: Array = each.call(t); f._mask = v[2]; f._flute = v[3]; f._gait += v[0] * DT; hop[0] = v[1]; f._pose(v[0], v[1]); f._springs.step(DT, Transform3D(Basis(), Vector3.ZERO), Vector3.ZERO))
	await act.call("Walks, head under his arm", .56 * 4. / Fourth.PACE, Fourth.COMING, func(_t): return [Fourth.PACE, 0., 0., 0.]); await act.call("Puts the head on", 1.9, Fourth.MASKING, func(t): return [0., 0., smoothstep(.35, 1.25, t), 0.]); await act.call("Walks, head on", .56 * 4. / Fourth.PACE, Fourth.LEAVING, func(_t): return [Fourth.PACE, 0., 1., 0.])
	await act.call("Climbs up", 1.05, Fourth.CLIMBING, func(t): return [0., sin(clampf(smoothstep(.1, 1., t) * 1.15, 0., 1.) * PI) * .4, 1., 0.]); await act.call("Waits with the flute", 4., Fourth.ON, func(_t): return [0., 0., 1., .25]); await act.call("Plays the flute", 60. / 118. * 8., Fourth.ON, func(t): d._show = 2. + t; return [0., 0., 1., 1.])
	d._show = -1.
	# Two of the twenty-five in the Henarmonium. As in loft.gd
	var loft: Node3D = load("res://models/loft.glb").instantiate(); for n in [["Hen", "Hen (Henarmonium)"], ["Crow", "Crow (Henarmonium)"]]:
		var top := Node3D.new(); var part := {}; for p in ["Body", "Head", "Jaw"]: var q: Node3D = loft.find_child(n[0] + p, true, false); q.get_parent().remove_child(q); q.owner = null; Look.dress(q, false); top.add_child(q); q.transform = Transform3D.IDENTITY; part[p] = q
		g.add_child(top); var k := Cast.new(n[1], "stage"); k.root = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO); var sing := func(T: float, w: float) -> void:
			var turn := Basis(Vector3.UP, .25 * sin(T * .7) * (1. - w)); part.Body.transform = Transform3D(turn.scaled(Vector3.ONE * (1. + .06 * w)), Vector3(0, .02 * w, 0)); var at_ := Vector3(0, .2 + .05 * w, 0) + turn * Vector3(0, 0, .1); var nod := turn * Basis(Vector3.RIGHT, -.55 * w + .12 * sin(T * 2.3) * (1. - w)); part.Head.transform = Transform3D(nod, at_); part.Jaw.transform = Transform3D(nod * Basis(Vector3.RIGHT, .7 * w), at_ + nod * Vector3(0, .1, .085))
		sing.call(0., 0.); k.take(top); all_.append(k); await clip(k, "Idle", 5.4, func(t): sing.call(t, 0.)); var open := [0.]; await clip(k, "Sings", 2.4, func(t): open[0] = move_toward(open[0], 1. if fmod(t, .6) < .35 else 0., DT * 14.); sing.call(t, open[0])); top.queue_free()
	loft.free(); done_("stage")
## Whoever is all of one piece, and is only ever moved about whole: no moves of their own.
func _figures() -> void:
	for q in [["deacon", ["Clerk", "Intruder", "Mole_0"]], ["upper", ["Usher", "Folk_0", "Folk_1", "Folk_2", "Folk_3", "Folk_4", "Mason_0", "Mason_1", "Mason_2", "Rival_0", "Rival_1", "Rival_2", "Whale", "Beast_0", "Beast_1", "Beast_2", "Beast_3", "Dove", "Fish_0", "Fish_1", "Fish_2", "Fish_3"]], ["loft", ["Porter"]], ["thursday", ["Owner", "Crow_0"]], ["progress", ["Hen"]]]:
		var m: Node3D = load("res://models/%s.glb" % q[0]).instantiate()
		for n in q[1]:
			var k: Node3D = m.find_child(n, true, false); check("there's a " + n, k != null)
			if k: Look.dress(k, false); var c := Cast.new("%s (%s)" % [n.replace("_", " "), q[0]], "minor"); c.take(k); all_.append(c)
		m.free()
	done_("figures")
## Which of its three coats the wardrobe shows, when it's told to change.
func _coats() -> void:
	for n in 3:
		g.call_up("fitting", Vector3(0, 0, 3.)); var m: Monster = g.monsters[g._next_id - 1]; await frame(); m.dress(n); await frame(); var seen := []; for i in 3: seen.append((m._figure.find_child("Coat%d" % i, true, false) as Node3D).visible)
		check("coat %d and no other" % n, seen == [n == 0, n == 1, n == 2], seen); check("and what it swings goes with it", m._smear._of != null if "_of" in m._smear else true); clear(); g.monsters.clear()
	if Net.args.has("dir"):   # and pictures of what they swing
		g.set_process(false); g.hud.visible = false; h.visible = false
		for q in [["wardrobe", Monster.SLAM], ["fitting", Monster.CUT], ["coat", Monster.CUT], ["coat", Monster.SPIN]]:
			g.call_up(q[0], Vector3(0, 0, 5.)); var m: Monster = g.monsters[g._next_id - 1]; m.position = Vector3(0, 0, 5.); m.target = h; h.position = Vector3(0, .05, 10.5); h._safe = 1e9; g.yaw = .5; g.pitch = -.1; if q[0] == "fitting": m.dress(0)
			g.camera.global_position = Vector3(5.6, 2.4, 9.6); g.camera.look_at(Vector3(0, 1.7, 9.)); m.position = Vector3(0, 0, 9.)
			m.set_physics_process(false); m.yaw = -PI / 2.; m.attack = q[1]; m.go(Monster.WINDUP); for i in 40: m.clock = i * .02; await frame()
			m.go(Monster.STRIKE); m.strike += 1; for i in 9: m.clock = i * DT * .6; await frame(); if i in [2, 3, 5]: await photo("%s_%d_%d" % [q[0], q[1], i])
			clear(); g.monsters.clear(); await secs(.3)
	through = true
