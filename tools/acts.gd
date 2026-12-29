extends Node
## The last fight, act by act:  -- --lab --solo --acts --speed=4
var g: Node
var h: Hero
var bad := 0
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("ACTS ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func step(n := 1) -> void: for i in n: await get_tree().physics_frame
func secs(t: float) -> void: await step(int(t * 60))
func until(f: Callable, most: float) -> bool:
	for i in int(most * 60):
		if f.call(): return true
		await get_tree().physics_frame
	return f.call()
func boss(k: String) -> bool: return g.boss() != null and g.boss().kind == k
func stand(at := Vector3(11.4, .05, 1.)) -> void: h.position = at; h.velocity = Vector3.ZERO; h.hp = h.top_hp; h._safe = 0.; h.block_down = false; h.stamina = 100.
func fell() -> void: g.boss().take(1e9, 1)
func _ready() -> void:
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.phase == 0: await get_tree().process_frame
	g = get_tree().current_scene; g.round_number = 10; g.ready_up(true); await secs(.3); h = g.me(); h.jump_down = true
	check("the last round begins with the Wardrobe", await until(func(): return boss("wardrobe"), 6.) and g.act == 1 and Look.scheme == "C", Look.scheme)
	h.hp = 40.; fell(); await step(3); check("which isn't the end of it", g.phase == g.FIGHT and g.act == 2 and g.monsters.is_empty() and h.hp > 70., "act %d, %.0f health" % [g.act, h.hp])
	check("the fitting steps out", await until(func(): return boss("fitting"), 5.)); var m: Monster = g.boss()
	# Every coat in turn, with somebody who only stands there
	for n in 3:
		g.dress(m, n); m._turns = 0; m._worn_for = 0.; m._chain.clear(); m.go(Monster.CHASE); stand(); m.position = Vector3(5.8 if n < 2 else 8.6, .3, .6); var saw := {}; var hurt := 0; var last := h.hp
		for i in 60 * 6: await step(); saw[m.attack] = true; if h.hp < last: hurt += 1; h.hp = h.top_hp; last = h.hp; if i % 90 == 0 and h.position.distance_to(Vector3(11.4, 0, 1)) > 2.5: h.position = Vector3(11.4, .05, 1.)
		var wants: Array = [[Monster.CHARGE], [Monster.FAN, Monster.WHISTLE], [Monster.CUT, Monster.BACK, Monster.SPIN]][n]; check("the %s coat fights its own way, and it hurts" % ["porter's", "conductor's", "traveller's"][n], wants.all(func(a): return saw.has(a)) and hurt > 0 and Look.scheme == "CBA"[n], "moves %s, hurt %d times, scheme %s" % [saw.keys(), hurt, Look.scheme])
	# Small stuns do nothing, a parry ends the string
	m._chain = [Monster.BACK, Monster.BACK]; m.attack = Monster.CUT; m.go(Monster.WINDUP); m.blow(5., Vector3.ZERO, 0., 0., .8, 1); check("a bash doesn't stop it", m.state == Monster.WINDUP and m._chain.size() == 2)
	stand(); m.position = h.position + Vector3(-2.6, 0, 0); m.position.y = 0.; m.target = h; h.look = PI / 2.; h.yaw = PI / 2.; m.go(Monster.WINDUP); var parries: int = g.seats[1].parries
	await until(func(): h.look = atan2(h.position.x - m.position.x, h.position.z - m.position.z); return m.clock > m.wind() - .05, 2.); h.block_down = true; await secs(.3); h.block_down = false; check("a parry does, and leaves it open", g.seats[1].parries == parries + 1 and m.state == Monster.STUN and m._chain.is_empty() and m.stun_for > 1.5, "parries %d, state %d, for %.1f s" % [g.seats[1].parries, m.state, m.stun_for])
	# Whoever jumps in time isn't touched by the whistle
	stand(); g.dress(m, 1); m._chain.clear(); m.position = Vector3(5.5, .3, .6); m.attack = Monster.WHISTLE; m.go(Monster.WINDUP); m._turns = 0; m._worn_for = 0.; var from := h.hp
	for i in 60 * 3: await step(); m._chain.clear(); if m.state == Monster.CHASE: m.clock = 0.
	stand(); m.stun_for = 99.; m.go(Monster.STUN); g.waves.clear(); for k in 3: g.wave_later(k * .85, m, 15., 20.)
	for i in 60 * 4:
		await step(); for w in g.waves: var r: float = (Net.now() - w.at) * w.speed; var l := Vector2(h.position.x - w.from.x, h.position.z - w.from.z).length(); if l - r > .2 and l - r < 1.6 and h.is_on_floor(): h.jump_now = true
	check("all three rings can be jumped", h.hp == h.top_hp, "%.0f of %.0f" % [h.hp, h.top_hp])
	fell(); await step(3); check("the colour goes", g.act == 3 and Look.scheme == "E" and g._snow != null, Look.scheme); check("your coat steps out", await until(func(): return boss("coat"), 5.)); m = g.boss()
	stand(); var hurt := 0; var last := h.hp; var saw := {}
	for i in 60 * 9: await step(); saw[m.attack] = true; if h.hp < last: hurt += 1; h.hp = h.top_hp; last = h.hp
	check("it fences, and it hurts", (saw.has(Monster.CUT) or saw.has(Monster.LUNGE)) and hurt > 1, "moves %s, hurt %d times" % [saw.keys(), hurt])
	stand(); m._chain = [Monster.BACK]; m.attack = Monster.CUT; m.target = h; m.position = h.position + Vector3(-1.9, 0, 0); m.go(Monster.WINDUP); parries = g.seats[1].parries
	await until(func(): h.look = atan2(h.position.x - m.position.x, h.position.z - m.position.z); return m.clock > m.wind() - .05, 2.); h.block_down = true; await secs(.3); h.block_down = false; check("a parry opens it up for longer", g.seats[1].parries == parries + 1 and m.state == Monster.STUN and m.stun_for > 2., "%.1f s" % m.stun_for)
	h._safe = 0.; h._revived = true; h._lose(9999.); await secs(.3); check("losing there costs a life", g.lives == 2 and g.phase == g.PAY)
	check("and packing comes round again", await until(func(): return g.phase == g.PACK, 8.) and g.round_number == 10); g.ready_up(true); await secs(.3); check("and it goes on from the act you lost", await until(func(): return boss("coat"), 5.) and g.act == 3, "act %d" % g.act)
	fell(); await secs(.5); check("and then it is over", g.phase == g.OVER and g.won, "phase %d" % g.phase); g.again(); await secs(.2); check("the rounds after that start afresh", g.round_number == 11 and g.act == 1 and g._snow == null, "round %d, act %d" % [g.round_number, g.act])
	print("ACTS ", "ALL GOOD" if bad == 0 else "%d FAILED" % bad); get_tree().quit(bad)
