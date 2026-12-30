extends Node
## The evening between two rounds:  -- --lab --solo --evening=walk|board|spots|skills|dummy|signs|roll|fourth|crew|guests [--dir=...]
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
	await photo("0_out"); await secs(1.4); check("the gates are up and the signs on", e._gate == 1. and not e._parts.GateF.visible and e._parts.NeonItemsOn.visible and e._parts.NeonSkillsOn.visible and e._parts.OpenFOn.visible and not e._parts.OpenFOff.visible and e.stamps.visible and e.loomis.visible); check("the shops are near where one comes out", e.stamps.global_position.distance_to(h.position) < 9. and e.loomis.global_position.distance_to(h.position) < 9.); check("nothing is after anybody", g.monsters.keys() == [Dummy.ID] and g._queue.is_empty())
	var was := h.position; var to_ := Evening.place(Evening.ITEMS, -3.); g.yaw = atan2(h.position.x - to_.x, h.position.z - to_.z); h.move = Vector2(0, -1); await until(func(): return e.before(h) != "", 4.); h.move = Vector2.ZERO; check("walking up to them", e.before(h) != "" and h.position.distance_to(was) > 1.5, [e.before(h), h.position]); await secs(1.2); check("one of them says something", not g.hud._bark.is_empty(), g.hud._bark); await photo("1_met")
	_go(Evening.place(Evening.ITEMS, -3., 0., .05)); await secs(.3); await key(KEY_F); await secs(.7); check("F before Mrs. Stamps is the counter", g.hud.table.visible and g.hud.open == "pack" and not g.free_to_move()); await photo("2_counter")
	g.pack.gold = 60; g.pack.offers = ["porter", "lid", "apple", "ember", "tape"].map(func(i): return {id = i, kept = false}); await secs(.1); g.pack.place({id = "ember", level = 1, turns = 0}, Vector2i(5, 1)); await key(KEY_ESCAPE); await secs(.5); check("Esc is back in the yard, with what's in the bag", g.hud.open == "" and not g.paused and g.free_to_move() and h.stats.swords.size() == 2, h.stats.swords.size())
	_go(Evening.place(Evening.SKILLS, -3.4, 0., .05)); await secs(.3); await key(KEY_F); await secs(.7); var t: SkillTable = g.hud.file; check("and before Mr. Loomis your file", t.visible and g.hud.open == "file"); g.pack.points = 3; await secs(.1); await photo("3_file")
	await point(t._spots.wide.get_center(), MOUSE_BUTTON_LEFT); check("a form filled in", g.pack.skills.has("wide") and g.pack.points == 2); await point(t._spots.thunder.get_center(), MOUSE_BUTTON_LEFT); check("the last of a drawer has to wait", not g.pack.skills.has("thunder") and g.pack.points == 2); await point(t._spots.pop.get_center(), MOUSE_BUTTON_LEFT); check("the next one doesn't", g.pack.skills.has("pop")); await photo("4_filled")
	await point(t._spots.wide.get_center(), MOUSE_BUTTON_RIGHT); check("what another rests on can't be taken back", g.pack.skills.has("wide")); await point(t._spots.pop.get_center(), MOUSE_BUTTON_RIGHT); check("what nothing rests on can", not g.pack.skills.has("pop") and g.pack.points == 2); await point(t._spots.leave.get_center(), MOUSE_BUTTON_LEFT); await secs(.5); check("Back is back", g.hud.open == "" and h.has("wide"))
	var k: String = e._things.keys()[0]; var gold: int = g.pack.gold; h.whisk(e._things[k].at, 0.); await secs(.5); check("something lost, and found", not e._things.has(k) and g.pack.gold == gold + Evening.GOLD and e.found.has(k), k); await photo("5_found")
	_go(Evening.place(Evening.BELL, -.9, 0., .05)); await secs(.3); await photo("6_bell"); await key(KEY_F); check("the bell brings the round", await until(func(): return g.phase == g.FIGHT, 2.) and not e.on); await secs(1.); check("the gates are down, the signs off, and nobody to practise on", e._gate == 0. and e._parts.GateF.visible and not e._parts.NeonItemsOn.visible and not e._parts.OpenGOn.visible and e._parts.OpenGOff.visible and not e.stamps.visible and not e.loomis.visible and not is_instance_valid(e.dummy) and not e._screen.visible); check("and the colours of the fight", Look.scheme != "N" and Sfx._now == "tune_fight", [Look.scheme, Sfx._now]); check("with what was filled in", h.has("wide"))
	h._safe = 1e9; g._queue.clear(); for m in g.monsters.values(): m.take(1e9, 1)
	var pts: int = g.pack.points; await until(func(): return g.phase == g.PAY, 5.); check("a round won is a point", g.pack.points == pts + 1); await until(func(): return g.phase == g.PACK, 8.); await secs(.3); check("and then it's evening again", e.on and g.round_number == 2 and h.position.distance_to(Evening.foot(0)) < 1. and e._things.size() == 3)
func _beside(d := 1.9) -> void: h.fresh(Evening.place(Evening.RING, -d, 0., .05)); var a := Evening.inward(Evening.RING[0]) + PI; h.look = a; h.yaw = a; g.yaw = a; h._safe = 0.; h.move = Vector2.ZERO; h.block_down = false
## The machine one practises on: what the screens say, what it does, and what comes of being beaten.
func _dummy() -> void:
	var e: Evening = g.arena.evening; await secs(1.6); h._safe = 1e9; _beside(12.); await secs(.3); check("nothing to it from afar", not g.sparring()); _beside(); h._safe = 1e9; await secs(.3); check("and E is for the shield there", g.arena.signs.at(h) < 0); check("near it one can fight", g.sparring() and is_instance_valid(e.dummy) and g.monsters[Dummy.ID] == e.dummy); var me_ := Net.id()
	# The numbers: 10 a second ago and 30 now are 20 a second over two seconds, and what's older doesn't count
	e.score.all_.clear(); e.score.add(me_, 100., false); await secs(1.); e.score.add(me_, 10., false); await secs(1.2); e.score.add(me_, 30., false); check("the last blow, and the damage a second over the two seconds up to it", e.score.last(me_) == 30. and is_equal_approx(e.score.rate(me_), 20.), [e.score.last(me_), e.score.rate(me_)])
	await secs(1.); check("which stays when one stops", is_equal_approx(e.score.rate(me_), 20.)); e.score.add(me_, 4., true); check("what burns counts by the second and isn't a blow", e.score.last(me_) == 30. and e.score.rate(me_) > 16.9 and e.score.rate(me_) < 17.1, e.score.rate(me_))
	var hp: float = e.dummy.hp; e.score.all_.clear(); h.attack_now = true; await secs(.7); var one: float = e.score.last(me_); check("a blow of mine is on the screen", one > 5. and is_equal_approx(e.score.rate(me_), one / 2.), [one, e.score.rate(me_)]); check("and it's no worse for it", e.dummy.hp == hp and e.dummy.alive() and g.monsters.has(Dummy.ID))
	for i in 5: h.attack_now = true; await secs(.42)
	check("five more are more a second", e.score.rate(me_) > one, "%.1f a second" % e.score.rate(me_)); await photo("d_hits")
	# It hits back by the clock
	var d: Dummy = e.dummy; var struck_ := func() -> void: await until(func(): return d.state == Monster.CHASE and fposmod(Net.now(), Dummy.EVERY) > Dummy.WARNS + .2, 6.); await until(func(): return d.state == Monster.WINDUP, 6.)
	_beside(); h.hp = h.top_hp; await struck_.call(); await photo("d_winds"); await secs(1.15); var lost := h.top_hp - h.hp; check("its punch hurts, a little", lost > 3. and lost < 25. and not h.down, lost)
	_beside(); h.hp = h.top_hp; await struck_.call(); h.block_down = true; await secs(1.2); check("a shield takes most of it", h.top_hp - h.hp < lost * .5, h.top_hp - h.hp); h.block_down = false
	_beside(); h.hp = h.top_hp; var par: int = g.seats[me_].parries; await struck_.call(); await until(func(): return d.clock >= Dummy.WARNS - .07 or d.state == Monster.STRIKE, 2.); h.block_down = true; await secs(.35); check("in time, it's a parry, and it reels", h.hp == h.top_hp and g.seats[me_].parries == par + 1 and d.state == Monster.STUN, [h.top_hp - h.hp, g.seats[me_].parries - par, d.state]); h.block_down = false
	_beside(); h.hp = h.top_hp; await struck_.call(); h.position = Evening.place(Evening.RING, -5., 0., .05); await secs(1.2); check("out of reach it hits nothing", h.hp == h.top_hp)
	_beside(3.); h.hp = h.top_hp * .5; await until(func(): return h.hp >= h.top_hp, 14.); check("left in peace one gets better", h.hp == h.top_hp or h.hp > h.top_hp * .5 + 5., h.hp)
	# Beaten
	_beside(); g.hud._bark = []; var gold: int = g.pack.gold; var lives: int = g.lives; var bag: int = g.pack.things.size(); var pts: int = g.pack.points; h.hp = 1.; await until(func(): h.hp = minf(h.hp, 1.) if h.position.distance_to(Evening.foot(h.seat)) >= 1. else h.hp; return h.position.distance_to(Evening.foot(h.seat)) < 1., 14.); await get_tree().process_frame; check("beaten, one is up again at once, at the shops", not h.down and h.hp == h.top_hp and h.position.distance_to(Evening.foot(h.seat)) < 1., [h.down, h.hp, h.position])
	check("and nothing is lost by it", g.phase == g.PACK and g.lives == lives and g.pack.gold == gold and g.pack.things.size() == bag and g.pack.points == pts); await secs(.2); var said: Array = g.hud._bark.duplicate(); check("the dummy has something to say", said.size() > 1 and said[0] == "dummy" and not "NAME" in str(said), said); await photo("d_taunt"); await secs(3.6); said = g.hud._bark.duplicate(); check("and then one of the two is sorry", said.size() > 1 and said[0] in ["stamps", "loomis"], said); await photo("d_pity")
	h.whisk(Vector3(0, .05, 14.), 0.); g.ready_up(true); await until(func(): return g.phase == g.FIGHT, 3.); await secs(.4); check("in a fight there's none", not is_instance_valid(e.dummy) and not (g.monsters.get(Dummy.ID) is Dummy)); check("and nobody gets up for nothing there", not g.sparring())
## Every sign can be read from somewhere one can stand, and all of it fits.
func _signs() -> void:
	var s: Signs = g.arena.signs; await secs(1.6); var S: Vector2 = g.hud.view.size; h._safe = 1e9; h.set_physics_process(false); var space: PhysicsDirectSpaceState3D = h.get_world_3d().direct_space_state; var blind := []; var wide := []
	for i in Signs.ALL.size():
		var q: Dictionary = Signs.ALL[i]; var ok := false
		for r in [.3, .5, .7, .9]:
			for a in 16:
				var p: Vector3 = q.p + Vector3(cos(a * TAU / 16.), 0, sin(a * TAU / 16.)) * r * Signs.reach(q); var ray := PhysicsRayQueryParameters3D.create(p + Vector3.UP * .6, p + Vector3.DOWN * 9., 1); var hit := space.intersect_ray(ray); if hit.is_empty() or hit.normal.y < .7: continue
				h.position = hit.position; g.yaw = atan2(h.position.x - q.p.x, h.position.z - q.p.z); var b := Basis(Vector3.UP, g.yaw) * Basis(Vector3.RIGHT, -.05); g.camera.global_transform = Transform3D(b, h.position + Vector3.UP * 1.45 + b * Vector3(.55, .35, 3.)); if s.at(h) == i or s.at(h) >= 0 and Signs.ALL[s.at(h)].text == q.text: ok = true; break
			if ok: break
		if not ok: blind.append([q.text, q.p, q.front])
		var tall := 52.
		for l in s.says(i): tall += 15.; if Px.wide(l) > S.x - 40.: wide.append(l)
		if tall > S.y - 40.: wide.append(q.text)
	# Before the shops and beside them there's nothing to read, whichever way one looks: what's overhead, underneath or behind a wall is somebody else's
	var heard := []
	for w in [Evening.place(Evening.SKILLS, -3.4), Evening.place(Evening.ITEMS, -3.), Evening.place(Evening.SKILLS, -5.5, 1.), Evening.foot(0), Evening.foot(1)]:
		for a in 24: h.position = w; g.yaw = a * TAU / 24.; var b := Basis(Vector3.UP, g.yaw); g.camera.global_transform = Transform3D(b, w + Vector3.UP * 1.45 + b * Vector3(.55, .35, 5.6)); var i := s.at(h); if i >= 0 and not Signs.ALL[i].text in heard: heard.append(Signs.ALL[i].text)
	check("nothing to read at the shops", heard.is_empty(), heard)
	h.set_physics_process(true); check("each of %d signs can be read from somewhere near" % Signs.ALL.size(), blind.is_empty(), blind); check("and all of it fits", wide.is_empty(), wide)
	var find := func(t: String) -> int:
		for i in Signs.ALL.size(): if Signs.ALL[i].text.begins_with(t): return i
		return -1
	g.arena.deacon.upper.best = {plate = 900}; var n := 0
	for t in ["THE HENARMONIUM", "THE ROLL", "HOUSE RULES", "THE 11:40", "STAFF ONLY", "PILGRIM"]:
		var i: int = find.call(t); var q: Dictionary = Signs.ALL[i]; var got := false
		for a in 16:
			var p: Vector3 = q.p + Vector3(cos(a * TAU / 16.), 0, sin(a * TAU / 16.)) * .6 * Signs.reach(q); var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * .6, p + Vector3.DOWN * 6.4, 1)); var clear_ := space.intersect_ray(PhysicsRayQueryParameters3D.create(p, q.p.lerp(p, .15), 5)); if hit.is_empty() or hit.normal.y < .7 or not clear_.is_empty(): continue
			h.whisk(hit.position + Vector3.UP * .05, atan2(p.x - q.p.x, p.z - q.p.z)); g.pitch = -.05; await secs(.2); if s.at(h) == i: got = true; break
		check("%s: there's something to read" % t, got, h.position); await photo("s%d_a" % n); await key(KEY_E); await secs(.4); check("%s: E shows it" % t, s.open == i, s.open); await photo("s%d_b" % n); await key(KEY_E); await secs(.1); check("%s: and puts it away" % t, s.open < 0); n += 1
	await key(KEY_E); await secs(.1); check("open again", s.open >= 0); h.whisk(Evening.foot(0), 0.); await secs(.3); check("walking off closes it", s.open < 0)
	g.ready_up(true); await until(func(): return g.phase == g.FIGHT, 3.); await secs(.3); var i: int = find.call("LOST PROPERTY"); g._queue = [{at = 1e9, kind = "snapcase"}]; h.position = Signs.ALL[i].p + Vector3(0, -Signs.ALL[i].p.y + .05, 2.); g.yaw = 0.; h.look = 0.; var alone: int = s.at(h); var m := _foe(Vector3(0, 0, -2.)); await get_tree().process_frame; check("with luggage about, E is for the shield", s.at(h) < 0 and is_instance_valid(m), [alone, s.at(h)])
## Dashing on the ground is a roll, in the air a dart; and the long weapon.
func _roll() -> void:
	g.pack.things.clear(); g.pack.open[Vector2i(2, 0)] = true; check("five long, it goes in a bag with one more cell sewn on", g.pack.place({id = "spear", level = 1, turns = 0}, Vector2i(2, 0))); g.pack.place({id = "lid", level = 1, turns = 0}, Vector2i(4, 1)); g.ready_up(true); await until(func(): return g.phase == g.FIGHT, 3.); await _with([]); Arena.data.pads = []
	var from := h.position; h.move = Vector2(0, -1); h.dash_now = true; await get_tree().physics_frame; await get_tree().physics_frame; check("on the ground it's a roll", h.rolls and h._dash > 0. and h.stance.rolling < .3, [h.rolls, h.stance.rolling]); var turned := 0.; var safe := 0.; var t := 0.
	while t < .6:
		await get_tree().process_frame; t += get_process_delta_time(); turned = minf(turned, h.stance.P.flip) if "P" in h.stance else turned; if h._dash > 0. or h.stance.rolling < .85: safe = maxf(safe, 0. if h._safe > 0. or h.stance.rolling > .92 else 1.)
		if h._dash > 0.: h.move = Vector2.ZERO
	check("nothing touches one from beginning to end", safe == 0.); check("as far as a dash ever went", from.distance_to(h.position) > 2.8 and from.distance_to(h.position) < 5., from.distance_to(h.position))
	await _with([]); h._dash_wait = 0.; var m := _foe(Vector3(0, 0, -1.2)); h.move = Vector2(0, -1); h.dash_now = true; await secs(.1); var was := h.hp; h.hurt(20., m.position, m, null); check("a bite in the middle of it is nothing", h.hp == was)
	h.move = Vector2.ZERO; await _with([]); h._dash_wait = 0.; h.position.y += 3.; h._on_floor = false; h._coyote = 0.; h.stance.rolling = 9.; h.move = Vector2(0, -1); await secs(.05); h.dash_now = true; await secs(.05); check("in the air it's a dart, as ever", not h.rolls and h._dash > 0. and h.stance.rolling >= 1. and Vector2(h.velocity.x, h.velocity.z).length() > 15., [h.rolls, h.stance.rolling, h.velocity.length()]); h.move = Vector2.ZERO; await secs(.8)
	for f in 7: # what it looks like
		if not Net.args.has("dir"): break
		await _with([], Vector3(-1.5, .05, 13.)); h._dash_wait = 0.; g.set_process(false); g.hud.visible = false; h.look = -PI / 2.; h.yaw = h.look; g.yaw = h.look; g.camera.global_position = Vector3(-.1, 1.2, 17.2); g.camera.look_at(Vector3(-.1, .7, 13.)); h.move = Vector2(0, -1); h.dash_now = true; await secs(.03 + f * .06); h.move = Vector2.ZERO; get_tree().paused = true; await photo("r_%d" % f); get_tree().paused = false; await secs(.5); g.set_process(true); g.hud.visible = true
	g.yaw = 0.; check("The Boathook is in hand", h.sword().id == "spear" and Moves.key(h.grip, "spear") == "pointed", [h.sword().id, h.grip]); var far := {}
	for id in ["spear"] + Items.ALL.keys().filter(func(k): return Items.ALL[k].has("sword") and k != "spear"): far[id] = Items.ALL[id].sword.reach
	check("it reaches further than any other", far.keys().all(func(k): return k == "spear" or far[k] < far.spear), far); await _with([]); m = _foe(Vector3(0, 0, -4.6)); was = m.hp; h.attack_now = true; await secs(.6); check("a thrust gets somebody 4.6 m off", m.hp < was, was - m.hp)
	await _with([]); _foe(Vector3(0, 0, -2.6)); m = _foe(Vector3(2.8, 0, -.4)); was = m.hp; h.attack_now = true; await secs(.6); check("but nobody beside it", m.hp == was, was - m.hp); await _with([])
	await _with([], Vector3(-1.5, .05, 13.)); g.set_process(false); g.hud.visible = false; h.look = -PI / 2.; h.yaw = h.look; g.yaw = h.look; g.camera.global_position = Vector3(1., 1.3, 18.2); g.camera.look_at(Vector3(1., .8, 13.))
	for i in 5: h.attack_now = true; await secs(.08 + i * .05); await photo("w_%d" % i); await secs(.6)
	g.set_process(true); g.hud.visible = true
	for grip in ["shield", "one", "two"]: check("it thrusts with the grip %s" % grip, Moves.of(grip, "spear") == Moves.of("one", "hatpin")); check("the others are as they were (%s)" % grip, Moves.key(grip, "porter") == grip)
func _bends(f: Fourth, seen: Dictionary) -> void:   # knees go forward, elbows back; hands and feet get to where they ought to be
	for s in ["L", "R"]:
		var k := Fourth.bent(f._n["Thigh" + s], f._n["Shin" + s], Fourth.THIGH, Fourth.SHIN); var hip: Vector3 = f._n["Thigh" + s].position; var mid := hip.lerp(k[1], .5); if k[0].z - mid.z > .02: seen.knee = minf(seen.get("knee", 0.), mid.z - k[0].z)
		var a := Fourth.bent(f._n["Upper" + s], f._n["Fore" + s], Fourth.UPPER, Fourth.FORE); var sh: Vector3 = f._n["Upper" + s].position; mid = sh.lerp(a[1], .5); if (a[0] - mid).dot(Vector3((-1. if s == "L" else 1.) * .6, -.45, 1.)) < -.01: seen.elbow = true
	for q in f.short: seen[q] = maxf(seen.get(q, 0.), f.short[q])
## Mr. Loomis's other job, from the staff door to the stage and back; and the balls.
func _fourth() -> void:
	var d: Deacon = g.arena.deacon; var e: Evening = g.arena.evening; var f: Fourth = d.fourth; var seen := {}; await secs(1.); check("with somebody in the yard he's behind his counter", f.state == Fourth.AWAY and e.loomis.visible and d._sheet.visible)
	var hall := func(u: float, w: float) -> Vector3: return d.at3(u, w, Deacon.D.floor + .06)
	# the balls first
	h.whisk(hall.call(-86.6, 53.4), 0.); await secs(.4); check("beside the balls, not in them", not d.in_pit(h.position)); var live: int = d.kicked; h.whisk(hall.call(-90.2, 53.4) + Vector3.UP * .55, 0.); await secs(.16); check("in among them some fly up", d.in_pit(h.position) and d.kicked == live + 7, [h.position, d.kicked - live]); await photo("p_in"); await secs(1.); live = d.kicked; await secs(.4); check("standing still, none do", d.kicked == live, d.kicked - live)
	g.yaw = atan2(d.at3(-90., 53., 0.).x - d.at3(-90., 55., 0.).x, d.at3(-90., 53., 0.).z - d.at3(-90., 55., 0.).z); h.move = Vector2(0, -1); await secs(.3); check("wading kicks them up", d.kicked > live, d.kicked - live); await photo("p_wade"); await secs(.1); await photo("p_wade2"); await secs(.1); await photo("p_wade3"); h.move = Vector2.ZERO
	# and him
	h.whisk(hall.call(-82.4, 63.5), 0.); g.yaw = atan2(d.at3(-82.4, 0., 0.).x - d.at3(-90., 0., 0.).x, d.at3(-82.4, 0., 0.).z - d.at3(-90., 0., 0.).z); g.pitch = -.1; check("nobody in the yard, and here he comes", await until(func(): return f.state == Fourth.COMING, 6.) and f.visible); check("so he isn't at his counter", not e.loomis.visible)
	var was := -1; var n := 0; var t := 0.; var last := Vector3.ZERO; var jump := 0.
	while f.state != Fourth.ON and t < 30.:
		await get_tree().process_frame; t += get_process_delta_time(); _bends(f, seen); if last != Vector3.ZERO: jump = maxf(jump, last.distance_to(f.global_position) / maxf(.001, get_process_delta_time()))
		last = f.global_position; if f.state != was and Net.args.has("dir"): was = f.state; await photo("f_%d" % n); n += 1; last = Vector3.ZERO
		elif Net.args.has("dir") and int(t / 1.7) > n - 1: await photo("f_%d" % n); n += 1; last = Vector3.ZERO
	check("up on the stage with his head on", f.state == Fourth.ON and f._mask >= 1. and not d._sheet.visible, "%.1f s" % t); check("never by magic", jump < 9., "%.1f m/s" % jump); await secs(1.); await photo("f_on"); d.band(); await secs(2.); check("he's in the song", f.played == 1 and f._flute > .9); await photo("f_play"); for i in 90: await get_tree().process_frame; _bends(f, seen)
	check("knees forward, elbows back, at rest and moving", not seen.has("knee") and not seen.has("elbow"), seen); check("every hand and foot gets where it's meant to be", ["footL", "footR", "handL", "handR"].all(func(q): return seen.get(q, 9.) < .035), seen)
	h.whisk(Evening.foot(0), Evening.towards()); check("somebody is back in the yard: so is he", await until(func(): return f.state == Fourth.AWAY and e.loomis.visible, 5.) and not f.visible and d._sheet.visible, [f.state, e.loomis.visible])
	h.whisk(hall.call(-82.4, 63.5), 0.); await until(func(): return f.state == Fourth.COMING and f._went > 6., 14.); h.whisk(hall.call(-70., 60.), 0.); g.yaw += PI; await secs(.2); check("walking about in there doesn't send him home", f.state == Fourth.COMING, [f.state, f._went, h.position])
## Three copies: the first strikes the dummy, all go to the Deacon's, and then the second goes back.  --evening=guests on each
func _guests() -> void:
	await until(func(): return g.seats.size() == 3, 20.); await secs(1.5); var e: Evening = g.arena.evening; var d: Deacon = g.arena.deacon; var one: int = g.heroes.values().filter(func(o): return o.seat == 0)[0].peer; h._safe = 1e9
	if h.seat == 0: _beside(); h._safe = 1e9; await secs(.4); h.attack_now = true
	else: h.whisk(Evening.place(Evening.RING, -5., h.seat * 1.4 - 2., .05), 0.); await secs(.4)
	await secs(1.2); check("everybody sees what the first one did", e.score.last(one) > 5. and e.score.all_.keys() == [one], [e.score.last(one), e.score.rate(one)]); if h.seat == 2: _beside(); h._safe = 0.; h.hp = 1.; h._lose(50.); await secs(.3); check("beaten and up again", not h.down and h.hp == h.top_hp)
	await secs(1. if h.seat != 2 else .7); var third: Hero = g.heroes.values().filter(func(o): return o.seat == 2)[0]; check("on the others' too, and it's still evening", not third.down and g.phase == g.PACK and third.position.distance_to(Evening.foot(2)) < 2.5, [third.down, third.position])
	h.whisk(d.at3(-82.4, 61. + h.seat * 2., Deacon.D.floor + .06), 0.); check("he comes on everybody's", await until(func(): return d.fourth.state == Fourth.ON, 32.), d.fourth.state)
	h.dash_now = h.seat == 1; h.move = Vector2(0, -1) if h.seat == 1 else Vector2.ZERO; var rolled := false; var t := 0.
	while t < 1.2: await get_tree().process_frame; t += get_process_delta_time(); if g.heroes.values().any(func(o): return o.seat == 1 and o.stance.rolling < .9): rolled = true
	h.move = Vector2.ZERO; check("a roll is a roll on everybody's", rolled); await secs(.8); if h.seat == 1: h.whisk(Evening.foot(1), Evening.towards())
	check("and goes, on everybody's", await until(func(): return not d.fourth.at_work() or d.fourth.state == Fourth.LEAVING, 5.), d.fourth.state); await secs(2.)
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
	h.whisk(Vector3(0, -12., 0) + Vector3(24, 0, 0), 0.); await secs(1.2); check("falling off hurts, and puts one back", h.position.y > -1. and not h.down and h.hp > h.top_hp - 16., [h.position, h.hp]); check("and it passes", await until(func(): return h.hp == h.top_hp, 8.), h.hp)
	g.ready_up(true); await secs(.5); check("wherever one is, the round begins at its beginning", g.phase == g.FIGHT and h.position.distance_to(g._place(h.seat)) < 1.5 and h.playing < 0, h.position)
## The host goes in the middle of an evening: --host --vanish=9 on the first.
func _lost() -> void:
	await until(func(): return g.seats.size() == 3, 15.); g.pack.skills.coat = true; g.pack.gold = 33 + h.seat; await secs(1.); var e: Evening = g.arena.evening; var lies: Array = e._things.keys(); var run: int = g.run; await until(func(): return g.waiting, 14.); check("the host is gone", g.waiting); await until(func(): return not g.waiting, 34.)
	check("somebody goes on, and it's still the same evening", not g.waiting and g.phase == g.PACK and e.on and g.run == run and e._things.keys() == lies, [g.phase, e._things.keys(), lies]); check("with what I had", g.pack.skills.has("coat") and g.pack.gold == 33 + h.seat); await secs(2. + h.seat); h = g.me(); check("and free to walk", g.free_to_move()); e.ring(); check("and the bell still brings the round", await until(func(): return g.phase == g.FIGHT, 8.)); await secs(2.)
## The place from near, and how fast it draws there and in a fight.
func _look() -> void:
	var e: Evening = g.arena.evening; await secs(1.6); await photo("l_foot"); e.set_process(true)
	for q in [["items", Evening.ITEMS, -5.4, 0., -.08], ["skills", Evening.SKILLS, -5.4, 0., -.08], ["items2", Evening.ITEMS, -3.2, .6, -.05], ["skills2", Evening.SKILLS, -3.4, .6, -.05], ["dummy", Evening.RING, -5.6, 0., -.06], ["dummy2", Evening.RING, -2.2, .4, -.1], ["bell", Evening.BELL, -4.4, 0., -.08]]: h.whisk(Evening.place(q[1], q[2], q[3], .05), Evening.inward(q[1][0]) + PI); g.pitch = q[4]; h._safe = 1e9; await secs(.9); await photo("l_" + q[0])
	h.whisk(Evening.place(Evening.RING, -1.9, 0., .05), Evening.inward(Evening.RING[0]) + PI); h.look = g.yaw; h.yaw = g.yaw; for i in 4: h.attack_now = true; await secs(.5)
	await photo("l_hit"); await secs(1.); h.block_down = true; await secs(.2); await photo("l_block"); h.block_down = false
	h.whisk(Evening.place([225., 9.], 0., 0., .05), Evening.inward(Evening.RING[0]) + PI); await secs(.5); var t := Time.get_ticks_usec(); for i in 240: await get_tree().process_frame
	var a := (Time.get_ticks_usec() - t) / 240000.; g.ready_up(true); await secs(1.4); h._safe = 1e9; h.position = Evening.foot(0); h.look = Evening.towards(); g.yaw = h.look; g.pitch = -.08; g.hud._banner_age = 99.; await secs(.2); await photo("l_shut"); t = Time.get_ticks_usec(); for i in 240: await get_tree().process_frame
	print("UNDER a picture takes %.2f ms of an evening, and %.2f in a fight" % [a, (Time.get_ticks_usec() - t) / 240000.])
	g.arena.evening.set_process(false); g.hud.visible = false; h.visible = false; g.set_process(false)
	for q in [["p_gen", Vector3(-14., 3., 13.5), Vector3(-17.4, 1.2, 20.)], ["p_gen2", Vector3(-6., 7., 5.), Vector3(-17.4, 2., 20.)], ["p_thu", Vector3(-30., 4., 38.), Vector3(-18., 3., 20.)], ["p_wed", Vector3(22., 1., 44.), Vector3(-10., 3., 24.)], ["p_all", Vector3(12., 22., -6.), Vector3(-10., 0., 22.)]]: g.camera.global_position = q[1]; g.camera.look_at(q[2]); await secs(.3); await photo(q[0])
## The buildings round the yard from in front, and where the wires go, for whoever is about to change them.
func _survey() -> void:
	g.arena.evening._open(false); g.arena.evening.set_process(false); g.hud.visible = false; h.visible = false; g.set_process(false)
	for q in Arena.data.plats: var p := Vector3(q.x, 0, q.z); var n := -p.normalized(); g.camera.global_position = p + n * 7.5 + Vector3.UP * 2.4; g.camera.look_at(p + Vector3.UP * 1.6); await secs(.3); await photo("b_" + q.name)
	for q in [["w1", Vector2(-30, 40), 2., Vector2(-34, 47), 1.], ["w2", Vector2(-26, 20), 3., Vector2(-34.6, 34), 0.], ["w3", Vector2(2, 14), 3., Vector2(-34, 40), -1.], ["w4", Vector2(14, 34), 0., Vector2(25, 47), 1.], ["w5", Vector2(-60, 25), 6., Vector2(-10, 30), 0.], ["w6", Vector2(0, 60), 22., Vector2(-14, 10), 0.]]: g.camera.global_position = Arena.under_world(q[1], q[2]); g.camera.look_at(Arena.under_world(q[3], q[4])); await secs(.3); await photo(q[0])
## Every way of ending a string, on the dummy: whether the camera sees both of them while it lasts.
func _film() -> void:
	var e: Evening = g.arena.evening; await secs(1.6); h._safe = 1e9; var space: PhysicsDirectSpaceState3D = h.get_world_3d().direct_space_state; var hid := []
	for side in [0., 1.2, -1.2]:
		for kind in Finish.ALL:
			_beside(1.9 if side == 0. else 1.6); h._safe = 1e9; if side != 0.: h.whisk(e.dummy.position + Vector3(sin(Evening.inward(Evening.RING[0]) + side), 0, cos(Evening.inward(Evening.RING[0]) + side)) * -1.9 + Vector3.UP * .05, 0.); var a := atan2(h.position.x - e.dummy.position.x, h.position.z - e.dummy.position.z); h.look = a; h.yaw = a; g.yaw = a
			e.dummy.state = Monster.CHASE; g.pitch = -.1; await secs(.25); h._finish(kind); var seen := 0; var all_ := 0; var near_ := 99.; var shot := false
			while h.fin and g._film and g._film.t < g._film.long - .25:
				await get_tree().physics_frame
				if g._film and g._film.t > .2:
					all_ += 1; var eye: Vector3 = g.camera.global_position; var ok := true
					for p in [h.position + Vector3.UP * 1.1, e.dummy.position + Vector3.UP * 1.2]: ok = ok and space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, p, 1)).is_empty() and g.camera.is_position_in_frustum(p)
					near_ = minf(near_, eye.distance_to(h.position + Vector3.UP)); if ok: seen += 1
					if not shot and g._film.t > h.fin.long * .45: shot = true; await photo("f_%s_%d" % [kind, int(side * 10)])
			if seen < all_ * .8 or near_ < 2.2: hid.append("%s %.1f: %d of %d, %.1f m" % [kind, side, seen, all_, near_])
			h._fin_wait = 0.; h.fin = null if h.fin and h.fin.over else h.fin; if h.fin: h.fin.end(); h.fin = null
			g._film = {}
	check("the camera sees both all the while", hid.is_empty(), hid)
## The top of the escalator, from all round.
func _top() -> void:
	await secs(1.6); g.arena.evening.set_process(false); g.hud.visible = false; h.visible = false; g.set_process(false); var u: Dictionary = Arena.u
	for q in [["t_side", Vector2(u.e1 + 2.5, 4.), 1.5, Vector2(u.e1 - 1., 0.), .2], ["t_front", Vector2(u.e1 + 4., .4), 1.6, Vector2(u.e1 - 2., 0.), -.3], ["t_low", Vector2(u.e1 + 1.6, .9), .35, Vector2(u.e1 - 1., .5), .1], ["t_up", Vector2(u.e1 - 5., .8), -1.4, Vector2(u.e1, .8), .2], ["t_over", Vector2(u.e1 - .5, 3.6), 4.2, Vector2(u.e1 - .5, 0.), 0.], ["t_foot", Vector2(u.e0 - 3.5, .9), u.floor + 1.6, Vector2(u.e0 + 1., .5), u.floor + .3]]: g.camera.global_position = Arena.under_world(q[1], q[2]); g.camera.look_at(Arena.under_world(q[3], q[4])); await secs(.3); await photo(q[0])
## The same places with more and with fewer dots, and with those dots only far off: on the screen, and staying on things.
func _dither() -> void:
	await secs(1.6); g.arena.evening._said = {items = 1, skills = 1}; h._safe = 1e9; var spots := {"yard": [Evening.place(Evening.SKILLS, -7.5, 2.), Evening.inward(245.) + PI], "sign": [Vector3(-77.6, -4.85, 78.6), 0.]}
	for s in spots:
		h.whisk(spots[s][0], spots[s][1]); g.pitch = -.08; await secs(.7); if s == "yard": g.call_up("snapcase", h.position + h.forward() * 2.4 + Vector3(1.2, 0, 0)); var m: Monster = g.monsters[g._next_id - 1]; m.position = h.position + h.forward() * 2.6 + h.forward().cross(Vector3.UP) * 1.4; m.go(Monster.STUN); m.stun_for = 1e9
		for q in [["a", .7, 0., false], ["b", 1., 0., false], ["c", 1., .6, false], ["d", 1., 1., false], ["e", 1., 0., true], ["f", 1., .6, true], ["g", .4, .6, true], ["h", .7, .6, false]]: g.dots = q[3]; Look.stick(q[3]); Look.dither(q[1], q[2]); await secs(.15); await photo("%s_%s" % [s, q[0]])
