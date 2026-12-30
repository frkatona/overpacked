extends Node
## Every rule of moving and fighting, one at a time:  -- --lab --solo --drill --speed=3
var g: Node
var h: Hero
var bad := 0
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("DRILL ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func step(n := 1) -> void: for i in n: await get_tree().physics_frame
func secs(t: float) -> void: await step(int(t * 60))
func set_up(at: Vector3, kit := ["porter", "lid"]) -> void:
	for m in g.monsters.values(): m.queue_free()
	for s in g.shots.values(): s.queue_free()
	for w in g.waves: w.node.queue_free()
	g.monsters.clear(); g.shots.clear(); g.waves.clear(); g._queue = [{at = 1e9, kind = "snapcase"}]; g._tag_at = 1e12
	g.pack.things.clear(); for x in Pack.W: for y in Pack.H: g.pack.open[Vector2i(x, y)] = true
	for id in kit: var s: Array = get_parent()._spot(g.pack, id); g.pack.place({id = id, level = 1, turns = s[1]}, s[0])
	h.equip(g.pack.stats()); h.fresh(at); h._safe = 0.; h.move = Vector2.ZERO; h.block_down = false; h.jump_down = true; h.held = 0; g.yaw = 0.; h.look = 0.; h.yaw = 0.; await step(8); h._safe = 0.
func foe(kind: String, at: Vector3, asleep := true) -> Monster:
	g.call_up(kind, at); var m: Monster = g.monsters[g._next_id - 1]; m.position = at; m.yaw = 0. if at.z > h.position.z else PI; m.stun_for = 1e9 if asleep else .01; m.go(Monster.STUN); return m
func strike_with(m: Monster, attack := Monster.BITE) -> void: m.target = h; m.attack = attack; m._look = m._towards(h.position); m._aim = h.position; m.yaw = m._look; m.go(Monster.WINDUP)
func _ready() -> void:
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.phase == 0: await get_tree().process_frame
	g = get_tree().current_scene; g.ready_up(true); await secs(.3); h = g.me()
	var A := Vector3(0, .05, 10.5)   # open ground, looking at the tower
	var b := StreamPeerBuffer.new(); h.write(b); var c := StreamPeerBuffer.new(); foe("snapcase", A + Vector3(0, 0, -5)).write(c); check("messages are as long as they are said to be", b.get_size() == Hero.BYTES and c.get_size() == Monster.BYTES, "%d, %d" % [b.get_size(), c.get_size()])
	b.seek(0); var back := Hero.read(b); check("and say the same when read", back[2].distance_to(h.position) < .01 and back[5] == 100 and back[4] & 1 == 1, back)
	var pads: Array = Arena.data.pads; Arena.data.pads = []   # one of them is right here
	await set_up(A); check("fighting, and standing on the ground", g.fighting() and h.is_on_floor(), h.position)
	# Being hit
	var m := foe("snapcase", A + Vector3(0, 0, -1.6)); strike_with(m); await secs(1.); check("a bite hurts once", is_equal_approx(h.hp, 91.), h.hp)
	await set_up(A); m = foe("snapcase", A + Vector3(0, 0, -1.6)); strike_with(m); h.block_down = true; await secs(.9); check("a raised shield stops most of it, and tires", h.hp > 96. and h.hp < 99. and h.stamina < 99., "%.1f hp, %.0f stamina" % [h.hp, h.stamina])
	await set_up(A); m = foe("snapcase", A + Vector3(0, 0, -1.6)); strike_with(m); await secs(.45); h.block_down = true; await secs(.35); check("a parry costs nothing and stuns", h.hp == 100. and m.state == Monster.STUN and g.seats[1].parries == 1, "%.0f hp, state %d, %d" % [h.hp, m.state, g.seats[1].parries])
	await set_up(A); m = foe("snapcase", A + Vector3(0, 0, 1.6)); strike_with(m); h.block_down = true; await secs(.9); check("a shield is no use behind you", h.hp <= 91.1, h.hp)
	await set_up(A); m = foe("snapcase", A + Vector3(0, 0, -1.6)); strike_with(m); await secs(.5); h.move = Vector2(1, 0); h.dash_now = true; await secs(.5); check("a dash gets you out", h.hp == 100., h.hp); h.move = Vector2.ZERO
	await set_up(A, ["porter", "lid", "compass"]); m = foe("snapcase", A + Vector3(0, 0, -1.6)); strike_with(m); await secs(1.); check("a spare shield takes a hit", h.hp == 100. and h._spare[1] > 8., "%.0f, %.1f" % [h.hp, h._spare[1]])
	await set_up(A); g.wave(A + Vector3(0, 0, -5), 9., 12.); await secs(1.2); check("a shock wave hurts on the ground", h.hp == 88., h.hp)
	await set_up(A); g.wave(A + Vector3(0, 0, -5), 9., 12.); await secs(.4); h.jump_now = true; await secs(.9); check("and not in the air", h.hp == 100., h.hp)
	await set_up(A); m = foe("duffel", A + Vector3(0, 0, -7.5)); strike_with(m, Monster.SPIT); await secs(2.2); check("socks hit", h.hp < 91., h.hp)
	await set_up(A); m = foe("duffel", A + Vector3(0, 0, -7.5)); var full := m.hp; strike_with(m, Monster.SPIT)
	for i in 200:
		await step()
		for s in g.shots.values(): if s.position.distance_to(h.position + Vector3.UP * .75) < 2.0: h.block_down = true
	check("a parried shot goes back and hits", h.hp == 100. and m.hp < full, "%.0f hp, duffel %.0f of %.0f" % [h.hp, m.hp, full])
	# Hitting
	await set_up(A); m = foe("trunk", A + Vector3(0, 0, -2.4)); full = m.hp; m.stun_for = .5; m.clock = -1e6
	for i in 3: h.attack_now = true; await secs(.5)
	check("three swings land, the third harder", full - m.hp > 14. * 3.3 and full - m.hp < 14. * 4., "%.0f damage" % (full - m.hp))
	await set_up(A); m = foe("trunk", A + Vector3(0, 0, 2.6)); full = m.hp; h.attack_now = true; await secs(.5); check("nothing behind you is hit", m.hp == full)
	var got := []
	for up in [2., 6.]: await set_up(A + Vector3(0, up, 0)); m = foe("trunk", A + Vector3(0, 0, -1.8)); full = m.hp; h.position = A + Vector3.UP * up; h._coyote = 0.; h._on_floor = false; await step(3); h.plunge_now = true; await secs(1.2); got.append(full - m.hp)
	check("a plunge from higher up hits harder", got[0] > 8. and got[1] > got[0] * 1.6, "%.0f, then %.0f" % got)
	await set_up(Vector3(0, .05, 16.2)); h.look = PI; g.yaw = PI; h.yaw = PI; m = foe("snapcase", Vector3(0, 0, 17.6)); var slain: int = g.seats[1].slain; h.block_down = true; await step(4); h.dash_now = true; await secs(2.4); check("a bash sends luggage over the edge", g.seats[1].slain == slain + 1, "%d" % (g.seats[1].slain - slain))
	await set_up(A, ["porter", "ember"]); m = foe("trunk", A + Vector3(0, 0, -5)); full = m.hp; await secs(3.5); check("a spare sword fights by itself, and burns", m.hp < full - 12., "%.0f damage" % (full - m.hp))
	# Impact frames
	var shown := func(): return Look.picture.get_shader_parameter("impact")
	await secs(1.); g.camera.global_position = A + Vector3(0, 3, 6); g.impact(A, 2); var first: float = shown.call(); await secs(.12); var going: float = shown.call(); await secs(.4); var after: float = shown.call(); g.impact(A, 2); var again: float = shown.call(); check("a great blow shows its drawing, which dissolves, and not twice in a row", first == 1. and going > 0. and going < 1. and after == 0. and again == 0., "%.2f, %.2f, %.2f, %.2f" % [first, going, after, again])
	await secs(1.4); g.flashes = false; g.impact(A, 2); check("and none at all when they are turned off, only the pause", shown.call() == 0 and g.stopped()); g.flashes = true; await secs(1.); check("which ends", not g.stopped())
	# Getting about
	await set_up(A); var top := 0.; h.jump_now = true
	for i in 50: await step(); top = maxf(top, h.position.y)
	await set_up(A); var twice := 0.; h.jump_now = true
	for i in 70: await step(); twice = maxf(twice, h.position.y); if i == 22: h.jump_now = true
	check("a jump and a double jump", top > 1.6 and top < 2.1 and twice > 3.1 and twice < 3.9, "%.2f, %.2f m" % [top, twice])
	Arena.data.pads = pads; var pad: Dictionary = pads[0]; await set_up(Vector3(pad.x, 1.5, pad.z)); top = 0.
	for i in 90: await step(); top = maxf(top, h.position.y)
	check("a cushion throws you up", top > 4.8, "%.1f m" % top)
	var R := Vector3(5.7, .4, 0); await set_up(R); var before := h.position; await secs(2.); check("the carousel takes you along", h.position.distance_to(before) > 3. and absf(Vector2(h.position.x, h.position.z).length() - 5.7) < .25, "%.1f m, r %.2f" % [h.position.distance_to(before), Vector2(h.position.x, h.position.z).length()])
	await set_up(Arena.mover_at(0, Net.now()) + Vector3.UP * .3); await secs(4.); check("a trolley takes you along", h.position.distance_to(Arena.mover_at(0, Net.now())) < .5 and h.riding == 0, "%.2f m off" % h.position.distance_to(Arena.mover_at(0, Net.now())))
	h.position = Vector3(25, -5, 0); h.velocity = Vector3.ZERO; await secs(1.); check("falling off costs 15 and puts you on the tower", h.hp <= 85. and h.position.y > 4., "%.0f hp, y %.1f" % [h.hp, h.position.y])
	await set_up(R + Vector3(4, 0, 0)); h.position = Vector3(10.5, .05, 0); h.move = Vector2(0, -1); h.look = PI / 2.; g.yaw = PI / 2.; await secs(.65); check("you can run up onto the carousel", h.position.y > .2 and absf(h.position.x) < 7.6, h.position); h.move = Vector2.ZERO
	# Finding you, wherever you stand
	for z in range(1, 10):
		await set_up(Arena.top_centre(z) + Vector3.UP * .1); h._safe = 1e9; var from := Arena.nearest(0, Vector3(-h.position.x, 0, -h.position.z).normalized() * 11., 1.); m = foe("snapcase", from, false); var t := 0
		while t < 1500 and is_instance_valid(m) and m.position.distance_to(h.position) > 3.: await step(); t += 1
		check("a snapcase gets to zone %d" % z, t < 1500, "%.1f s to %.1f m up" % [t / 60., Arena.top_of(z)])
	h._safe = 0.; await set_up(A); h._lose(500.); await secs(.3); check("with nobody up, a life is lost", g.lives == 2 and g.phase == g.PAY, "lives %d, phase %d" % [g.lives, g.phase])
	print("DRILL ", "ALL GOOD" if bad == 0 else "%d FAILED" % bad); get_tree().quit(bad)
