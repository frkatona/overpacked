extends Node
## The evening between two rounds:  -- --lab --solo --evening=walk|board|spots|skills|crew [--dir=...]
## walk: coming out, the two of them, the bell, with real keys. spots: goes and stands wherever something may be lying. skills: what every form does, one after another. crew: three copies on one PC.
var g: Node
var h: Hero
var bad := 0
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("UNDER ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func secs(s: float) -> void: await get_tree().create_timer(s, false).timeout
func until(f: Callable, most: float) -> bool:
	while most > 0. and not f.call(): await get_tree().process_frame; most -= get_process_delta_time()
	return f.call()
func photo(n: String) -> void: if Net.args.has("dir"): Studio.it.hurry(); await get_tree().process_frame; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [Net.args.dir, n])
func key(k: Key) -> void: for down in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = down; Input.parse_input_event(e); Input.flush_buffered_events(); await get_tree().process_frame
func point(at: Vector2, button := 0) -> void:
	var to := get_viewport().get_final_transform() * at; var m := InputEventMouseMotion.new(); m.position = to; m.global_position = to; get_viewport().push_input(m); await get_tree().process_frame; await get_tree().process_frame
	if button: for down in [true, false]: var b := InputEventMouseButton.new(); b.button_index = button; b.pressed = down; b.position = to; b.global_position = to; get_viewport().push_input(b); await get_tree().process_frame
func done() -> void: print("UNDER ", "ALL GOOD" if bad == 0 else "%d FAILED" % bad); get_tree().quit(bad)
func _ready() -> void:
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.phase == 0 or get_tree().current_scene.me() == null: await get_tree().process_frame
	g = get_tree().current_scene; h = g.me(); await secs(.6); await call("_" + str(Net.args.evening)); done()
func _go(to: Vector3) -> void: h.whisk(to, Evening.towards()); g.pitch = -.12
func _walk() -> void:
	var e: Evening = g.arena.evening; check("the evening begins in the yard, on foot", g.phase == g.PACK and e.on and not g.hud.packing() and g.free_to_move() and h.is_on_floor() and h.position.distance_to(Evening.foot(h.seat)) < .5, h.position); check("in its own colours, to its own tune", Look.scheme == "N" and Sfx._now == "tune_evening", [Look.scheme, Sfx._now])
	await photo("0_out"); var gap := e.stamps.global_position.distance_to(e.loomis.global_position); check("the two stand a few feet apart", gap < 3.2, "%.1f m" % gap); check("nothing is after anybody", g.monsters.is_empty() and g._queue.is_empty())
	var was := h.position; h.move = Vector2(0, -1); await until(func(): return e.before(h) != "", 4.); h.move = Vector2.ZERO; check("walking up to them", e.before(h) != "" and h.position.distance_to(was) > 1.5, [e.before(h), h.position]); await secs(1.2); check("one of them says something", not g.hud._bark.is_empty(), g.hud._bark); await photo("1_met")
	_go(e.to_global(Vector3(-1.25, .05, -2.2))); await secs(.3); await key(KEY_F); await secs(.7); check("F before Mrs. Stamps is the counter", g.hud.table.visible and g.hud.open == "pack" and not g.free_to_move()); await photo("2_counter")
	g.pack.gold = 60; g.pack.offers = ["porter", "lid", "apple", "ember", "tape"].map(func(i): return {id = i, kept = false}); await secs(.1); g.pack.place({id = "ember", level = 1, turns = 0}, Vector2i(5, 1)); await key(KEY_ESCAPE); await secs(.5); check("Esc is back in the yard, with what's in the bag", g.hud.open == "" and not g.paused and g.free_to_move() and h.stats.swords.size() == 2, h.stats.swords.size())
	_go(e.to_global(Vector3(1.4, .05, -2.1))); await secs(.3); await key(KEY_F); await secs(.7); var t: SkillTable = g.hud.file; check("and before Mr. Loomis your file", t.visible and g.hud.open == "file"); g.pack.points = 3; await secs(.1); await photo("3_file")
	await point(t._spots.wide.get_center(), MOUSE_BUTTON_LEFT); check("a form filled in", g.pack.skills.has("wide") and g.pack.points == 2); await point(t._spots.thunder.get_center(), MOUSE_BUTTON_LEFT); check("the last of a drawer has to wait", not g.pack.skills.has("thunder") and g.pack.points == 2); await point(t._spots.pop.get_center(), MOUSE_BUTTON_LEFT); check("the next one doesn't", g.pack.skills.has("pop")); await photo("4_filled")
	await point(t._spots.wide.get_center(), MOUSE_BUTTON_RIGHT); check("what another rests on can't be taken back", g.pack.skills.has("wide")); await point(t._spots.pop.get_center(), MOUSE_BUTTON_RIGHT); check("what nothing rests on can", not g.pack.skills.has("pop") and g.pack.points == 2); await point(t._spots.leave.get_center(), MOUSE_BUTTON_LEFT); await secs(.5); check("Back is back", g.hud.open == "" and h.has("wide"))
	var k: String = e._things.keys()[0]; var gold: int = g.pack.gold; h.whisk(e._things[k].at, 0.); await secs(.5); check("something lost, and found", not e._things.has(k) and g.pack.gold == gold + Evening.GOLD and e.found.has(k), k); await photo("5_found")
	_go(e.to_global(Vector3(-3.4, .05, -3.))); await secs(.3); await photo("6_bell"); await key(KEY_F); check("the bell brings the round", await until(func(): return g.phase == g.FIGHT, 2.) and not e.on and not e.stamps.visible); await secs(.3); check("and the colours of the fight", Look.scheme != "N" and Sfx._now == "tune_fight", [Look.scheme, Sfx._now]); check("with what was filled in", h.has("wide"))
	h._safe = 1e9; g._queue.clear(); for m in g.monsters.values(): m.take(1e9, 1)
	var pts: int = g.pack.points; await until(func(): return g.phase == g.PAY, 5.); check("a round won is a point", g.pack.points == pts + 1); await until(func(): return g.phase == g.PACK, 8.); await secs(.3); check("and then it's evening again", e.on and g.round_number == 2 and h.position.distance_to(Evening.foot(0)) < 1. and e._things.size() == 3)
## Every place something may lie: there's ground there, one can stand on it, and nothing has moved one off.
func _spots() -> void:
	var e: Evening = g.arena.evening; var n := 0; await secs(.5); e._clear()
	for k in Evening.LOST:
		var p := e._floor(Evening.spot(k)); h.whisk(p + Vector3.UP * .06, 0.); g.pitch = -.35; var way := p - Vector3(0, p.y, 0); g.yaw = atan2(-way.x, -way.z) + PI; h._safe = 1e9; await secs(.55); var off := Vector2(h.position.x - p.x, h.position.z - p.z).length(); var fine := h._on_floor and off < .5 and absf(h.position.y - p.y) < .3
		check("%s: standing there" % k, fine, "%s, %.2f off, floor %s" % [p.snapped(Vector3.ONE * .1), off, h._on_floor])
		if Town.side_at(p) and k != "green_roof" and k != "trestle": var d := Town._half_of(Town.local(p)); var grid: AStarGrid2D = Town._grids[0 if Town.local(p).x > -2. else 3]; var from := Town._cell(grid, Vector2(d.start[0], d.start[1]), d); var to := Town._cell(grid, Town.local(p), d); check("%s: and a way there" % k, Town._middle(to, d).distance_to(Town.local(p)) < 1.6 and not grid.get_id_path(from, to).is_empty(), "%.1f from where the way ends" % Town._middle(to, d).distance_to(Town.local(p)))
		if Net.args.has("dir"): var m: Node3D = e._parts["Lost%d" % Evening.LOST[k][0]].duplicate(); m.visible = true; m.top_level = true; e.add_child(m); m.global_position = p + Vector3.UP * .55 + h.forward() * .0; h.whisk(p + Vector3(1.2, .1, 0) if n % 2 else p + Vector3(0, .1, 1.2), 0.); g.yaw = atan2(h.position.x - p.x, h.position.z - p.z); g.pitch = -.3; await secs(.25); await photo("s_%02d_%s" % [n, k]); m.queue_free()
		n += 1
	var seen := {}; for r in range(1, 13): g.round_number = r; for k in e._each(): seen[k] = seen.get(k, 0) + 1
	check("over twelve evenings every one of them has its turn", seen.size() == Evening.LOST.size(), seen.size())
# What the forms do ----------------------------------------------------------------------------------------------------------------
func _with(a: Array, at := Vector3(0, .05, 14.5)) -> void:
	for m in g.monsters.values(): m.queue_free()
	g.monsters.clear(); g._queue = [{at = 1e9, kind = "snapcase"}]; g.pack.skills.clear(); for k in a: g.pack.skills[k] = true
	h.equip(g.pack.stats()); h.fresh(at); h.look = 0.; h.yaw = 0.; g.yaw = 0.; h._safe = 0.; h.move = Vector2.ZERO; h.block_down = false; h._fin_wait = 1e9; h._dash_wait = 0.; h._dash = 0.; await secs(.12)
func _foe(d: Vector3, what := "trunk") -> Monster: g.call_up(what, h.position + d); var m: Monster = g.monsters[g._next_id - 1]; m.position = h.position + d; m.stun_for = 1e9; m.go(Monster.STUN); m.stun_for = .5; m.clock = -1e6; m.hp = 1e5; m.top_hp = 1e5; return m
func _blows(n: int, m: Monster) -> float:
	var was := m.hp; for i in n: m.position = h.position + Vector3(0, 0, -1.9); h.attack_now = true; await secs(.62)
	return was - m.hp
## The same thing done without and with: what each gives.
func _both(k: String, f: Callable) -> Array:
	var out := []; for a in [[], [k]]: await _with(a); out.append(await f.call())
	return out
func _skills() -> void:
	g.pack.things.clear(); for q in [["porter", 2, 1], ["lid", 3, 1], ["lunch", 3, 3], ["mustard", 2, 4]]: g.pack.place({id = q[0], level = 1, turns = 0}, Vector2i(q[1], q[2]))
	g.round_number = 3; g.ready_up(true); await until(func(): return g.phase == g.FIGHT, 2.); var r: Array;
	g.pack.skills.clear(); var p0: Dictionary = g.pack.stats(); for k in Skills.ALL: g.pack.skills[k] = true
	var p1: Dictionary = g.pack.stats(); check("elbow room, light feet, a second wind, higher jumps, health, quicker timers", p1.swords[0].reach > p0.swords[0].reach and p1.swords[0].arc > p0.swords[0].arc and p1.speed > p0.speed and p1.jumps == p0.jumps + 1 and p1.jump > p0.jump and p1.hp > p0.hp + 30. and p1.timers[0].every < p0.timers[0].every and p1.timers[0].power > p0.timers[0].power, [p0.hp, p1.hp])
	check("a firm arm, a good eye and bristles, on the shield", p1.shields[0].tire < p0.shields[0].tire and p1.shields[0].window > p0.shields[0].window and p1.shields[0].thorns > p0.shields[0].thorns)
	r = await _both("wide", func(): var m := _foe(Vector3(0, 0, -4.05)); var was := m.hp; h.attack_now = true; await secs(.5); return was - m.hp); check("elbow room reaches what was out of reach", r[0] == 0. and r[1] > 0., r)
	r = await _both("ring", func(): var m := _foe(Vector3(3.6, 0, 1.5)); var was := m.hp; h._string_ends(20.); await secs(.1); return was - m.hp); check("ring out", r[0] == 0. and r[1] > 5., r)
	r = await _both("pop", func(): var m := _foe(Vector3(0, 0, -1.9), "snapcase"); m.hp = 1.; var o := _foe(Vector3(2.3, 0, -2.6)); var was := o.hp; h.attack_now = true; await secs(.8); return [was - o.hp, g.monsters.size()]); check("chain reaction", r[1][0] > r[0][0] + 8. and r[1][1] == 1, r)
	r = await _both("quake", func(): var m := _foe(Vector3(4.2, 0, 0)); var was := m.hp; h.position.y += 7.; h._coyote = 0.; h._on_floor = false; await secs(.2); h.plunge_now = true; await secs(.9); return was - m.hp); check("heavy landing", r[0] == 0. and r[1] > 10., r)
	r = await _both("thunder", func():
		var m := _foe(Vector3(-6., 0, 2.)); var was := m.hp; for i in 5: h._clap()
		await secs(.1); return was - m.hp); check("all stations, at the fifth", r[0] == 0. and r[1] > 20., r)
	await _with(["still"]); h._lose(999.); check("still here", not h.down and h.hp == 1. and h._safe > 2., h.hp); h._safe = 0.; h._lose(999.); check("but only once", h.down); await until(func(): return g.phase == g.PACK, 9.); g.ready_up(true); await until(func(): return g.phase == g.FIGHT, 2.)
	r = await _both("bristle", func(): var m := _foe(Vector3(0, 0, -1.8)); var was := m.hp; h.block_down = true; await secs(.7); h.hurt(5., m.position, m, null); await secs(.05); return was - m.hp); check("bristles", r[0] == 0. and r[1] >= 12., r)
	r = await _both("eye", func(): var m := _foe(Vector3(0, 0, -1.8)); h.block_down = true; await until(func(): return h.blocking and h.raised > .215, 1.); h.hurt(5., m.position, m, null); return h._riposte > .5); check("a good eye parries a little later", r == [false, true], r)
	r = await _both("answer", func(): var m := _foe(Vector3(0, 0, -1.8)); h.block_down = true; await until(func(): return h.blocking, 1.); h.hurt(5., m.position, m, null); h.block_down = false; await secs(.1); return h._blow(m, 1000., Vector3.ZERO, h.sword().merged({crit = 0.}, true)).dmg / (2. if m.stun_for > .9 else 1.)); check("a short answer", r[1] > r[0] * 1.25, r)
	r = await _both("again", func(): h.dash_now = true; await secs(.05); return h._dash_wait); check("off again", r[1] < r[0] * .7, r)
	r = await _both("start", func(): var m := _foe(Vector3(0, 0, -1.9)); h._fresh_dash = .9; return await _blows(1, m)); check("a running start", r[1] > r[0] * 1.4, r)
	r = await _both("hang", func(): h.position.y += 3.; h._on_floor = false; var m := _foe(Vector3(0, 0, -1.9)); m.stun_for = .5; return h._blow(m, 1000., Vector3.ZERO, h.sword().merged({crit = 0.}, true)).dmg); check("hang time", r[1] > r[0] * 1.15, r)
	r = await _both("slip", func(): var m := _foe(Vector3(0, 0, -2.4), "snapcase"); m.hp = 1e5; var was := m.hp; h.move = Vector2(0, -1); h.dash_now = true; await secs(.3); h.move = Vector2.ZERO; return [was - m.hp, h._dash_wait <= 0.]); check("slipstream", r[0][0] == 0. and r[1][0] > 10. and r[1][1], r)
	r = await _both("lunch", func(): h.hp = 20.; h.heal(10.); return h.hp - 20.); check("shared lunch", r[0] == 10. and r[1] == 12.5, r)
	r = await _both("cheer", func(): h.hp = 20.; var m := _foe(Vector3(0, 0, -1.8)); h.block_down = true; await until(func(): return h.blocking, 1.); h.hurt(5., m.position, m, null); return h.hp - 20.); check("well done", r[0] == 0. and r[1] >= 7., r)
	r = await _both("march", func(): var m := _foe(Vector3(0, 0, -1.9)); m.stun_for = .5; return h._blow(m, 1000., Vector3.ZERO, h.sword().merged({crit = 0.}, true)).dmg); check("in step", r[1] > r[0] * .98, r)
	r = await _both("lee", func(): var was := h.hp; h._lose(40.); return was - h.hp); check("in your lee", r[0] == 40. and r[1] == 35., r)
	r = await _both("encore", func(): h.hp = 20.; h._string_ends(10.); return [h.hp - 20., h.boons[0], h.boons[1]]); check("once more", r[0][0] == 0. and r[1][0] >= 8. and r[1][1] > 3. and r[1][2] > 3., r)
	r = await _both("arm", func(): h.block_down = true; h.move = Vector2(0, -1); await secs(.7); var v := Vector2(h.velocity.x, h.velocity.z).length(); h.stamina = 100.; h.raised = 1.; var m := _foe(Vector3(0, 0, -1.8)); h.hurt(20., m.position, m, null); return [v, 100. - h.stamina]); check("a firm arm", r[1][0] > r[0][0] * 1.3 and r[1][1] < r[0][1] * .8, r)
	r = []
	for a in [false, true]:
		g.pack.skills.clear(); if a: g.pack.skills.hands = true
		r.append(g.pack.stats().hp)
	check("good hands make lunch worth more", r[1] == r[0] + 12.5, r)
	# keeping it: a candle keeps the file, and an older one has none
	g.pack.skills = {wide = true, pop = true}; g.pack.points = 4; g.pack.picked = ["2 tank"]; var q := Pack.from_kept(g.pack.keep()); check("a candle keeps the file", q.skills == g.pack.skills and q.points == 4 and q.picked == ["2 tank"]); var old: Dictionary = g.pack.keep(); for k in ["skills", "points", "picked"]: old.erase(k)
	q = Pack.from_kept(old); check("and one lit before there were files still burns", q.skills.is_empty() and q.points == 1 and q.things.size() == g.pack.things.size())
	for id in Skills.ALL: var s: Dictionary = Skills.ALL[id]; if s.art.length() != 89 or Px.fold(s.text, 52).size() > 3 or not s.from.all(func(f): return Skills.ALL[f].way == s.way): check("%s is well made" % id, false, s.art.length())
# Three copies on one PC: -- --here --crowd=3 --evening=crew, the first with --host ----------------------------------------------------------------
func _crew() -> void:
	await until(func(): return g.seats.size() == 3, 20.); check("three in the yard", g.seats.size() == 3 and g.phase == g.PACK, g.seats.size()); await secs(1.)
	var e: Evening = g.arena.evening; print("UNDER lies ", e._things.keys(), " run ", g.run); check("each at a place of their own", g.heroes.values().all(func(o): return o.position.distance_to(Evening.foot(o.seat)) < 1.2), g.heroes.values().map(func(o): return o.position.snapped(Vector3.ONE * .1)))
	var mine: Array = [["lunch", "hands", "march"], ["coat", "cheer"], ["feet", "lunch"]][h.seat]; for k in mine: g.pack.skills[k] = true
	if h.seat == 1: g.hud.counter("pack"); g.pack.place({id = "ember", level = 1, turns = 0}, Vector2i(5, 1)); await secs(.5); g.hud.counter("")
	else: g.repack()
	await secs(2.); check("what the others have on file is known here", g.heroes.values().all(func(o): return o.has(["march", "cheer", "feet"][o.seat])), g.heroes.values().map(func(o): return o.stats.get("skill", {}).keys())); check("and what they carry", g.heroes.values().filter(func(o): return o.seat == 1)[0].stats.swords.size() == 2)
	var k: String = e._things.keys()[0]; h.whisk(e._things[k].at, 0.); await secs(.6); check("everybody finds their own", not e._things.has(k) and e._things.size() == 2); await secs(1.2); h.whisk(Evening.foot(h.seat), Evening.towards()); await secs(.5)
	await secs(h.seat * 1.2); e.ring(); if h.seat == 0: await secs(.4); check("one has rung: the others have three minutes, and it's still evening", g.phase == g.PACK and g.ends - Net.now() > 170., g.ends - Net.now())
	check("when all have, it begins", await until(func(): return g.phase == g.FIGHT, 9.)); await secs(.5); g._queue = [{at = 1e9, kind = "snapcase"}]; h._safe = 1e9; h.whisk(Vector3(h.seat * 1.5 - 1.5, .05, 14.5), 0.); await secs(1.4)
	check("beside whoever keeps in step", h.beside("march")); h.hp = 20.; await secs(.6); if h.seat == 1: h.lent(7., false); h.lend(7.)
	await secs(1.2); check("one's parry does everybody good", h.hp >= 27., h.hp)
	if h.seat == 2: h.hp = h.top_hp; h._safe = 0.; h._lose(9999.); h.stats.revive = 0.
	await secs(.4); var o: Hero = g.heroes.values().filter(func(q): return q.seat == 2)[0]
	if h.seat == 0: h.whisk(o.position + Vector3(1., 0, 0), 0.); var t := Net.now(); await until(func(): return not o.down, 5.); check("good hands get a friend up in half the time", Net.now() - t < 1.9 and Net.now() - t > .8, "%.2f s" % (Net.now() - t))
	else:
		if h.seat == 1: h.whisk(Vector3(-9, .05, 12), 0.)
		await secs(3.4)
	await secs(1.)
## Pictures of the two boards, for looking at.
func _board() -> void:
	var t: SkillTable = g.hud.file; g.hud.counter("file"); g.pack.points = 9
	for i in 7: await secs(.3); await photo("f_%d" % i)
	for k in ["wide", "pop", "ring", "fuse", "thunder", "lunch"]: g.pack.learn(k)
	t._mouse = t._spots.thunder.get_center(); await secs(2.6); await photo("f_last"); t._mouse = t._spots["lost tank"].get_center(); g.arena.evening.found = {tank = true, saint = true}; await secs(.3); await photo("f_lost"); g.hud.counter(""); await secs(.5); g.hud.counter("pack"); var p: PackTable = g.hud.table; g.pack.gold = 40
	g.pack.offers = ["porter", "ember", "door", "splitter", "light"].map(func(i): return {id = i, kept = i == "door"}); await secs(1.)
	for q in [["offer1", "p_fine"], ["offer3", "p_heirloom"], ["offer2", "p_rare"]]: p._mouse = p._spots[q[0]].get_center(); await secs(.3); await photo(q[1])
	p._mouse = p._origin() + Vector2(2.5, 1.5) * PackTable.C; for i in 3: await secs(.09); await photo("p_shake%d" % i)
	g.hud.counter(""); await secs(.6); for i in 3: Look.stick(i == 1); Look.picture.set_shader_parameter("quiet", 1. if i == 2 else .72); await secs(.2); await photo("d_%s" % ["now", "fixed", "as_it_was"][i])
## The rest of the world is open too: the machines, the doors on Thursday, the train.
func _about() -> void:
	var d: Deacon = g.arena.deacon; var i := 0; for q in Deacon.D.cabs.size(): if Deacon.D.cabs[q].id == "mole": i = q
	var c: Dictionary = Deacon.D.cabs[i]; h.whisk(d.at3(c.at[0], c.at[1], Deacon.D.floor + .06) + Vector3(.0, 0, .0), 0.); await secs(.2)
	for a in 16: if d.near(h) < 0: h.whisk(d.at3(c.at[0], c.at[1], Deacon.D.floor + .06) + Vector3.FORWARD.rotated(Vector3.UP, a * TAU / 16.) * 1.5, 0.); await secs(.12)
	check("a machine at Deacon Possum's is in reach", d.near(h) >= 0, h.position); await key(KEY_F); await secs(.6); check("and plays, of an evening", d.playing >= 0 and h.playing >= 0, d.playing); check("in the colours of the place", Look.scheme == "J", Look.scheme); d.leave(); await secs(.4)
	var gold: int = g.pack.gold; var T: Thursday = g.arena.thursday; var o: Dictionary = Town.thu.knocks[T.door()]; h.whisk(Town.world(Vector2(o.at[0], o.at[1]), o.y + .05), 0.); await secs(.4); await key(KEY_F); await secs(3.4); check("the door with the light under it pays", g.pack.gold > gold, g.pack.gold - gold)
	h.whisk(Shrine.knees() + Vector3.UP * .05, Shrine.towards()); await secs(.3); await key(KEY_F); await secs(.2); check("the saint listens, but the candles are for the fight", g.candle.is_empty() and h.kneel < 0. and g.hud._lines.any(func(l): return l.text.begins_with("He's listening")))
	h.whisk(Vector3(0, -12., 0) + Vector3(24, 0, 0), 0.); await secs(1.2); check("falling off costs nothing", h.position.y > -1. and h.hp == h.top_hp, [h.position, h.hp])
	g.ready_up(true); await secs(.5); check("wherever one is, the round begins at its beginning", g.phase == g.FIGHT and h.position.distance_to(g._place(h.seat)) < 1.5 and h.playing < 0, h.position)
## The host goes in the middle of an evening: --host --vanish=9 on the first.
func _lost() -> void:
	await until(func(): return g.seats.size() == 3, 15.); g.pack.skills.coat = true; g.pack.gold = 33 + h.seat; await secs(1.); var e: Evening = g.arena.evening; var lies: Array = e._things.keys(); var run: int = g.run; await until(func(): return g.waiting, 14.); check("the host is gone", g.waiting); await until(func(): return not g.waiting, 34.)
	check("somebody goes on, and it's still the same evening", not g.waiting and g.phase == g.PACK and e.on and g.run == run and e._things.keys() == lies, [g.phase, e._things.keys(), lies]); check("with what I had", g.pack.skills.has("coat") and g.pack.gold == 33 + h.seat); await secs(2. + h.seat); h = g.me(); check("and free to walk", g.free_to_move()); e.ring(); check("and the bell still brings the round", await until(func(): return g.phase == g.FIGHT, 8.)); await secs(2.)
## The place from near, and how fast it draws there and in a fight.
func _look() -> void:
	var e: Evening = g.arena.evening
	for q in [["counter", Vector3(-1.1, .05, -2.6), -.1, .15], ["files", Vector3(1.3, .05, -2.4), -.1, -.1], ["both", Vector3(0, .05, -4.6), -.08, 0.], ["sit", Vector3(4.2, .05, -7.2), -.2, 0.], ["bell", Vector3(-2.2, .05, -4.4), -.02, .25]]: h.whisk(e.to_global(q[1]), Evening.towards() + q[3]); g.pitch = q[2]; await secs(1.); await photo("l_" + q[0])
	for k in ["wagon", "saint", "bins"]: var p := e._floor(Evening.spot(k)); e._clear(); var n: Node3D = e._parts["Lost%d" % Evening.LOST[k][0]].duplicate(); n.visible = true; n.top_level = true; e.add_child(n); n.global_position = p + Vector3.UP * .55; e._things[k] = {node = n, at = p, t = .5}; h.whisk(p + Vector3(1.5, .1, .6), atan2(1.5, .6)); g.pitch = -.2; await secs(.75); await photo("l_" + k)
	e._clear(); h.whisk(Evening.foot(0), Evening.towards()); g.pitch = -.12; await secs(1.); var t := Time.get_ticks_usec(); for i in 240: await get_tree().process_frame
	var a := (Time.get_ticks_usec() - t) / 240000.; g.ready_up(true); await secs(4.); h._safe = 1e9; t = Time.get_ticks_usec(); for i in 240: await get_tree().process_frame
	print("UNDER a picture takes %.2f ms of an evening, and %.2f in a fight" % [a, (Time.get_ticks_usec() - t) / 240000.])
