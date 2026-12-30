extends "res://tools/town.gd"
## The Deacon's: the pizza place in Thursday and its games:  -- --lab --solo --fun=... [--dir=...]
func _init() -> void: key = "fun"
func _roo() -> void:
	for many in [1, 2, 4]:
		var r := Roo.new(); for i in many: r.join(10 + i)
		check("%d may join" % many, r.pals.size() == many and r.mode == Roo.PICK); for i in 40: r.step(1. / 60.)
		var who := r.pals.values().map(func(a): return a.who); check("each a different one", who.size() == who.reduce(func(q, x): return q if x in q else q + [x], []).size(), who)
		for a in r.pals.values(): r.press(a.peer, Vector2.ZERO, true, false, false)
		var t := 0.; var most := 0; var stages := []; var lost := 0; var last := -1; var odd := 0; var n := 0; var b := StreamPeerBuffer.new()
		while t < 900. and r.mode != Roo.END:
			t += 1. / 60.; n += 1
			if r.stage * 10 + r.wave != last: last = r.stage * 10 + r.wave; stages.append("%d.%d %.0fs" % [r.stage + 1, r.wave + 1, t])
			if r.mode == Roo.OVER and r.clock > 1.2:
				lost += 1; for a in r.pals.values(): r.press(a.peer, Vector2.ZERO, true, false, false)
			elif r.mode == Roo.PLAY: for a in r.pals.values(): r.by_itself(a, t)
			r.step(1. / 60.)
			if n in [36000, 36060]: print("UNDER      ", many, " cam ", r.cam, " locked ", r.locked, " to come ", r.to_come, " foes ", r.foes.map(func(f): return [f.k, f.state, snappedf(f.clock, .1), f.hp, int(f.x), int(f.y), int(f.z), snappedf(f.vz, 1.), snappedf(f.wait, .1)]), " pals ", r.pals.values().map(func(a): return [a.state, int(a.x), int(a.y), int(a.z), a.hp, a.lives]))
			if n % 7 == 0: b.clear(); r.write(b); most = maxi(most, b.get_size()); b.seek(0); var v := Roo.read(b); odd += int(b.get_available_bytes() != 0 or v.pals.size() != r.pals.size() or v.mode != r.mode); r.noise.clear()
		check("%d play it to the end" % many, r.mode == Roo.END, "%.0f s, %d times over, %d points; %s" % [t, lost, r.total(), stages]); check("what goes to the others is small and complete", most < 1000 and odd == 0, [most, odd])
	through = true
## The big machine's pictures, without the place around it.
func _tube() -> void:
	clear(); g.set_process(false); g.hud.visible = false; var c := CanvasLayer.new(); c.layer = 50; add_child(c); var back := ColorRect.new(); back.color = Color.BLACK; back.size = Vector2(480, 270); c.add_child(back); var tube := Tube.new(); tube.position = Vector2(80, 35); c.add_child(tube); tube.mine = 10; var r := Roo.new(); var b := StreamPeerBuffer.new()
	var look := func() -> void: b.clear(); r.write(b); b.seek(0); r.noise.clear(); tube.show_(Roo.read(b), false)
	look.call(); await secs(.3); await shot("00_title"); for i in 4: r.join(10 + i)
	for i in 5: r.step(.1)
	look.call(); await secs(.2); await shot("01_pick"); for i in 80: r.step(1. / 60.); r.press(10, Vector2.ZERO, true, false, false); r.press(11, Vector2.ZERO, true, false, false); r.press(12, Vector2.ZERO, true, false, false); r.press(13, Vector2.ZERO, true, false, false)
	var t := 0.; var k := 2; var when := {}
	while t < 400. and r.mode != Roo.END:
		t += 1. / 60.; r.step(1. / 60.); if r.mode == Roo.PLAY: for a in r.pals.values(): r.by_itself(a, t)
		var what := ""; for a in r.pals.values(): if a.state == Roo.GIFT and a.clock > .45: what = "gift%d" % a.who
		if what == "": for f in r.foes: if f.k >= 4 and f.clock > .3 and not f.state in [Roo.HURT, Roo.ABOVE]: what = "boss%d_%d" % [f.k, f.state]
		if what == "" and r.foes.size() > 3: what = "s%dw%d" % [r.stage, r.wave]
		if what != "" and not when.has(what): when[what] = true; look.call(); await get_tree().process_frame; await get_tree().process_frame; await shot("%02d_%s" % [k, what]); k += 1
	for i in 420: r.step(1. / 60.)
	look.call(); await secs(.2); await shot("99_end"); through = true
func inn(eye: Vector3, at_: Vector3, name_: String, fov := 66., scheme := "J") -> void: Look.use(scheme); Look.picture.set_shader_parameter("murk", 60. if scheme == "J" else 40.); await from(eye, at_, name_, fov)
func F(u: float, w: float, up: float) -> Vector3: return T(u, w, Deacon.D.floor + up)
func _views() -> void:
	clear(); var only: String = Net.args.get("only", ""); put(F(-73.5, 66., .1), 0.); hold(); await secs(.6)
	var all_ := {a_lane = [T(-49., 64.4, -3.4), T(-68., 63., -.6), 66., "T"], b_front = [T(-59.6, 66.4, -3.6), T(-70., 64.2, -1.2), 76., "T"], c_lot = [T(-57., 80., -1.), T(-70., 62., -2.), 70., "T"], d_in = [F(-70.6, 64.5, 2.2), F(-90., 64.5, 1.4), 78., "J"], e_stage = [F(-83.4, 62.4, 1.9), F(-90., 65.4, 1.9), 70., "J"], f_left = [F(-72., 62.6, 2.3), F(-84., 51.4, 1.4), 74., "J"], g_right = [F(-72., 68.4, 2.3), F(-84., 76.8, 1.5), 74., "J"],
		h_roo = [F(-80.6, 55.2, 1.8), F(-80.6, 51., 1.7), 66., "J"], i_mole = [F(-75.6, 53.6, 2.6), F(-75.6, 51.4, 1.2), 62., "J"], j_claw = [F(-86.2, 54.6, 2.3), F(-86.2, 51.5, 1.6), 62., "J"], k_ski = [F(-77., 74.6, 2.2), F(-84., 74.6, 1.6), 62., "J"], l_shop = [F(-73.9, 73.4, 2.), F(-73.9, 78., 1.7), 66., "J"], m_pit = [F(-86.4, 57., 2.4), F(-90.4, 53., .8), 66., "J"], n_kitchen = [F(-84.6, 73.6, 2.), F(-87.6, 78.4, 1.4), 66., "J"], o_possum = [F(-86.6, 64.2, 2.5), F(-89., 64.5, 2.5), 50., "J"], p_hen = [F(-87., 60.6, 2.4), F(-89.6, 61., 2.4), 50., "J"], q_hound = [F(-87., 67.6, 2.4), F(-89.6, 68., 2.4), 50., "J"], r_back = [F(-86.6, 64.5, 2.6), F(-70., 64.5, 1.4), 76., "J"]}
	for n in all_: if only == "" or n.left(1) in only: await inn(all_[n][0], all_[n][1], n, all_[n][2], all_[n][3])
	through = true
func stand(id: String, side := 0.) -> void: var c := Deacon.cab(id); put(T(c.at[0] + (side if c.look[0] == 0 else 0.), c.at[1] + (side if c.look[0] != 0 else 0.), Deacon.D.floor + .06), 0.); var d := Arena.under_world(Vector2(c.look[0], c.look[1]), 0.); h.look = atan2(-d.x, -d.z); h.yaw = h.look; g.yaw = h.look; g.pitch = -.1; hold(); h.reset_physics_interpolation()
func dea() -> Deacon: return g.arena.deacon
## Each machine as whoever plays it sees it, with somebody passable at it.
func _play() -> void:
	clear(); var only: String = Net.args.get("only", ""); var d := dea(); g.hud._lines.clear()
	if only == "" or "m" in only:
		stand("mole"); await secs(.5); await shot("m0_before"); d.use(h); await secs(1.); await shot("m1_begins"); var t := 0.; var n := 0
		while t < 24. and d.playing >= 0:
			var on: Deacon.Moles = d.on; var to := -1; for i in 9: if on.up[i].h > .5 and on.up[i].hit > .5 and not on.up[i].who: to = i
			if to >= 0: d.move = Vector2(to % 3 - 1, to / 3 - 1); if n in [3, 8]: await shot("m2_up%d" % n)
			if to >= 0: await secs(.09); on.hit(); n += 1; if n in [4, 9, 16]: await secs(.05); await shot("m2_hit%d" % n)
			d.move = Vector2.ZERO; await secs(.08); t += .17
			if on.up.any(func(q): return q.who and q.h > .8) and not d.has_meta("met"):
				d.set_meta("met", true); await shot("m3_who")
				for i in 9: if on.up[i].who and on.up[i].h > .5: d.move = Vector2(i % 3 - 1, i / 3 - 1)
				await secs(.1); on.hit(); await secs(.1); await shot("m4_oh")
		d.leave(); await secs(.6); await shot("m5_after")
	if only == "" or "s" in only:
		stand("ski"); await secs(.4); d.use(h); await secs(1.1); await shot("s0_begins")
		for k in 5:
			d.set_meta("held", true); await secs(.35 + k * .16); if k == 1: await shot("s1_power")
			d.set_meta("held", false); await secs(.55); if k == 1: await shot("s2_rolls")
			await secs(.5); if k < 3: await shot("s3_flies%d" % k)
			await secs(1.6); if k in [1, 3]: await shot("s4_in%d" % k)
			print("UNDER       power %.2f gave %d, now %d" % [(.35 + k * .16) * .85, d.on.last if d.on else -1, d.on.score if d.on else -1])
		d.leave(); await secs(.4)
	if only == "" or "c" in only:
		stand("claw"); await secs(.4); d.use(h); await secs(1.); await shot("c0_begins"); d.move = Vector2(1., -.55); await secs(.9); await shot("c1_moves"); d.move = Vector2.ZERO; await secs(.4); d.on.hit(); await secs(.9); await shot("c2_down"); await secs(1.1); await shot("c3_up"); await secs(1.6); await shot("c4_home"); await secs(2.); await shot("c5_then"); d.leave(); await secs(.4)
	if only == "" or "p" in only: d.tickets = 45; stand("shop"); await secs(.4); d.use(h); await secs(1.); d.move = Vector2(1, 0); await secs(.2); d.move = Vector2.ZERO; await secs(.3); await shot("p0_shop"); d.tickets = 80; d.move = Vector2(-1, 0); await secs(.1); d.move = Vector2.ZERO; await secs(.1); d.move = Vector2(-1, 0); await secs(.1); d.move = Vector2.ZERO; d.buy(3); await secs(.3); await shot("p1_hat"); d.leave(); stand("shop"); g.yaw += PI; await secs(.8); await shot("p2_worn")
	if only == "" or "r" in only:
		stand("roo"); await secs(.6); await shot("r0_before"); d.use(h); await secs(.45); await shot("r1_near"); await secs(1.2); await shot("r2_pick"); d.move = Vector2(1, 0); await secs(.2); d.move = Vector2.ZERO; await secs(.2); d.tap(0); await secs(1.4); await shot("r3_street"); var t := 0.
		while t < 9. and not d.roo.pals.is_empty(): var a: Dictionary = d.roo.pals.values()[0]; d.roo.by_itself(a, t); await get_tree().physics_frame; t += get_physics_process_delta_time()
		await shot("r4_fight"); d.leave(); await secs(.5); await shot("r5_left")
	if only == "" or "b" in only: stand("band"); await secs(.4); d.use(h); await secs(2.2); await shot("b0_show"); await secs(3.); await shot("b1_show"); put(F(-80., 62.6, .06), Town.facing() + PI); h.look = Town.facing() + PI; g.yaw = h.look; hold(); await secs(.6); await shot("b2_far"); d._show = 17.9; await secs(1.2); await shot("b3_stare")
	through = true
## What has to be true of it.
func _rules() -> void:
	clear(); g.monsters.clear(); var d := dea()
	for q in [[F(-73., 64.5, .1), "just inside"], [F(-79., 58., .1), "by the machines"], [F(-90., 74.6, .1), "behind the ski ball"], [T(-63., 64.5, -5.1), "the lot"]]: put(q[0]); hold(); await secs(.35); check("the floor holds, %s" % q[1], Arena.zone_under(h.position, .5) == Arena.THU and absf(h.position.y - Town.ground(Town.local(h.position))) < .12, h.position.y)
	put(G(-50., 64.5), atan2(-Town.way(Vector2(-1, 0)).x, -Town.way(Vector2(-1, 0)).z)); hold(); check("you can walk in from the dead end", await run_to(Vector2(-74., 64.5), 1., 9.), Town.local(h.position)); await secs(.3); check("it has its own colours", Look.scheme == "J" and Deacon.wears(), Look.scheme); put(G(-62., 64.5)); hold(); await secs(.3); check("which stay in there", Look.scheme == "T", Look.scheme)
	for c in Deacon.D.cabs: stand(c.id); await secs(.3); check("%s is in reach" % c.id, d.near(h) >= 0 and Deacon.D.cabs[d.near(h)].id == c.id, d.near(h))
	# starting, leaving, and what the luggage does about it
	stand("mole"); await secs(.2); var m := foe("snapcase", F(-74., 60., .05)); m.hp = 50.; m.top_hp = 50.; var m2 := foe("trunk", F(-80., 58.6, .05)); d.use(h); check("you're at it", d.playing >= 0 and h.playing == d.playing); h._safe = 0.; h.hp = 50.; var near_ := INF; var hurt := false; var t := 0.
	while t < 9.: h.move = Vector2.ZERO; await get_tree().physics_frame; t += get_physics_process_delta_time(); hurt = hurt or h.hp < 50.; near_ = minf(near_, m.position.distance_to(h.position))
	check("nobody hurts whoever plays", not hurt, h.hp); check("they come and watch", m.position.distance_to(h.position) < 6.5 and m2.position.distance_to(h.position) < 8. and m.state == Monster.CHASE, [m.position.distance_to(h.position), m2.position.distance_to(h.position)]); check("over your shoulder", (m.position - h.position).dot(Vector3(sin(h.yaw), 0, cos(h.yaw))) > 0.)
	h.hp = 50.; h.move = Vector2(1, 0); await secs(.4); check("your feet stay where they are", h.position.distance_to(F(Deacon.cab("mole").at[0], Deacon.cab("mole").at[1], .05)) < .4, h.position); d.leave(); check("and you can go again", d.playing < 0 and h.playing < 0); hold(); clear(); g.monsters.clear(); await secs(.3)
	# moles
	stand("mole"); d.use(h); await secs(1.); var on: Deacon.Moles = d.on; t = 0.; var was := d.tickets
	while t < 70. and d.playing >= 0:
		hold(); var to := -1
		if d.on: for i in 9: if on.up[i].h > .5 and on.up[i].hit > .5 and not on.up[i].who: to = i
		if to >= 0: d.move = Vector2(to % 3 - 1, to / 3 - 1); await secs(.06); on.hit()
		await secs(.05); d.move = Vector2.ZERO; await get_tree().process_frame; t += .1
	check("a game of moles ends, and pays", d.playing < 0 and d.tickets > was + 10, "%d tickets for %d in %d hits" % [d.tickets - was, on.score, on.hits])
	# ski ball: what the arm does tells
	stand("ski"); d.use(h); await secs(1.); var ski: Deacon.Ski = d.on; var got := []; was = d.tickets
	for k in 9: ski.power = .1 + k * .1; ski.holding = true; ski.aim = 0.; await get_tree().process_frame; await get_tree().process_frame; await until(func(): hold(); return not is_instance_valid(d.on) or d.on == null or ski.balls[-1].how == "wait" and ski.balls.size() > k + 1 or ski.over, 8.); got.append(ski.last)
	check("harder goes higher, up to a point", got[0] <= 20 and got.max() >= 50 and got.find(got.max()) > 3, got); await until(func(): return d.playing < 0, 8.); check("nine balls and it's over", d.playing < 0 and d.tickets > was, d.tickets - was)
	# the claw
	was = d.tickets; var won := 0
	for k in 5:
		stand("claw"); d.use(h); await secs(.6); var claw: Deacon.Claws = d.on; t = 0.
		while d.playing >= 0 and t < 50.:
			hold()
			if claw.how == "move":
				var goal := Vector2.ZERO; for i in 9: if d._parts["Prize_%d" % i].visible: goal = Vector2(Deacon.cab("claw").toys[i][0], Deacon.cab("claw").toys[i][1])
				var to := goal - claw.p; d.move = (to * 6.).limit_length(1.); if to.length() < .03 and claw.v.length() < .06: claw.hit()
			await get_tree().process_frame; t += get_process_delta_time()
		won += claw.score
	check("few are chosen, but some are", won >= 1 and won < 15, "%d of 15" % won); check("and that pays as well", d.tickets > was, d.tickets - was); d.restock()
	# the counter
	d.tickets = 200; h.hp = 20.; var gold: int = g.pack.gold; stand("shop"); d.use(h); await secs(.5); h.hp = 20.; d.buy(0); check("pizza", h.hp > 60. and d.tickets == 188, [h.hp, d.tickets]); d.buy(1); check("gold", g.pack.gold == gold + 10); d.buy(3); check("a hat", h.hat and h._crown != null); d.buy(3); check("one is enough", d.tickets == 98, d.tickets); d.buy(2); check("grace", h.boons[0] > 20. and h.hp == h.top_hp); d.tickets = 3; d.buy(2); check("nothing for nothing", d.tickets == 3); d.leave()
	# the band, and the fourth chair
	stand("band"); await secs(.2); d.use(h); await secs(1.); check("the band plays", d._show > .5); t = await until(func(): hold(); return d._show < 0., 24.); check("and stops", t < 20., t)
	stand("mole"); d.use(h); await secs(.2); d._since = 17.; await secs(.4); print("UNDER       sheet ", d._sheet.position, " seen ", d._in_view(d._sheet.position + Vector3.UP), " playing ", d.playing, " since ", d._since, " h ", h.position, " cam ", g.camera.global_position, " inside ", Deacon.inside(h.position)); t = await until(func(): hold(); return d._sheet.position != d._sheet_home, 6.); check("something has come up behind you", d._sheet.position.distance_to(h.position) < 4., d._sheet.position.distance_to(h.position)); d.leave(); hold(); var to_ := d._sheet.position - h.position; g.yaw = atan2(-to_.x, -to_.z); h.look = g.yaw; await secs(1.6); check("it's still there when you turn round", d._sheet.position != d._sheet_home); put(F(-72.4, 64.5, .05), Town.facing(1)); hold(); t = await until(func(): hold(); return d._sheet.position == d._sheet_home, 12.); check("and not the time after", t < 12., t)
	# a round's luggage comes out in here if this is where you are
	put(F(-76., 64.5, .05)); hold(); await secs(.2); var from := range(8).map(func(i): return Town.mouth_at(Town.mouth(i, 2)).what); check("the luggage comes out where you are", from.all(func(w): return w in ["pit", "kitchen", "lot"]), from); put(G(-30., 60.)); hold(); await secs(.2); from = range(8).map(func(i): return Town.mouth_at(Town.mouth(i, 2)).what); check("and out in the street if you're there", not from.any(func(w): return w in ["pit", "kitchen", "lot"]), from); through = true
func _find() -> void:
	for q in [["snapcase", F(-89., 74.6, .05), F(-74., 58., .05)], ["trunk", F(-87.4, 53.4, .05), F(-74., 71., .05)], ["wardrobe", G(-62., 67.), F(-79., 58.6, .05)], ["snapcase", G(-30., 62.), F(-83., 57.4, .05)], ["duffel", F(-87.4, 77., .05), F(-72., 60., .05)], ["snapcase", F(-74., 58., .05), F(-89., 59., 1.)], ["hatbox", G(-62., 64., 2.), F(-84., 58., .05)]]:
		put(q[2] + Vector3.UP * .05); hold(); var r := await chase(q[0], q[1], {duffel = 12.6, wardrobe = 5.2, hatbox = 5.6}.get(q[0], 3.6), 40.); check("%s finds its way from %s to %s" % [q[0], Town.local(q[1]).round(), Town.local(q[2]).round()], r[0] and r[2], r[1])
	through = true
## Three copies at one machine:  --fun=crew on each, with --round=7 on the host.
func _crew() -> void:
	var d := dea(); var seat: int = g.seats[Net.id()].seat; stand("roo", (seat - 1) * 1.1); hold(); await secs(.8); d.use(h); check("I'm at it", d.playing >= 0); await secs(1.6); check("everybody has joined", d._news.get("pals", []).size() == 3, d._news.get("pals", []).map(func(a): return [a.peer, a.who])); check("each somebody else", d._news.pals.map(func(a): return a.who).reduce(func(q, x): return q if x in q else q + [x], []).size() == 3); check("the others are seen to be at it", g.heroes.values().all(func(o): return o.playing >= 0))
	d.tap(0); await until(func(): hold(); return d._news.get("mode", 0) == Roo.PLAY, 6.); check("off we go", d._news.mode == Roo.PLAY); var t := 0.; var x0 := 0.; var seen_ := 0; var me_ := func() -> Array: return d._news.all.filter(func(q): return q.sheet == 0 and q.id == 200 + d._news.pals.filter(func(a): return a.peer == Net.id())[0].seat)
	x0 = me_.call()[0].x; while t < 14.:
		hold(); var mine: Array = me_.call(); var foes_: Array = d._news.all.filter(func(q): return q.sheet > 0 and not q.above); seen_ = maxi(seen_, foes_.size())
		if not mine.is_empty():
			var a: Dictionary = mine[0]; var f: Variant = null; for q in foes_: if f == null or absf(q.x - a.x) < absf(f.x - a.x): f = q
			if f == null: d.move = Vector2(1, 0)
			else: d.move = Vector2(signf(f.x - a.x) if absf(f.x - a.x) > 22. else 0., clampf((f.y - a.y) * .3, -1., 1.)); if absf(f.x - a.x) < 34. and fmod(t, .2) < .03: d.tap(0)
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	d.move = Vector2.ZERO; var pals: Array = d._news.pals; check("my kangaroo goes where I push it", absf(me_.call()[0].x - x0) > 40., [x0, me_.call()[0].x]); check("the same emus for everybody", seen_ > 0, seen_); print("SCORES %s stage %d wave %d" % [pals.map(func(a): return a.score > 0), d._news.stage, d._news.wave]); check("I've hit something", pals.filter(func(a): return a.peer == Net.id())[0].score > 0, pals.map(func(a): return a.score))
	if seat == 1: await secs(.6); d.leave(); await secs(1.); check("I may go, and am paid", d.tickets > 0 or pals.filter(func(a): return a.peer == Net.id())[0].score < 220, d.tickets)
	else: await until(func(): hold(); return d._news.pals.size() == 2, 6.); check("two go on without the third", d._news.pals.size() == 2 and d.playing >= 0, d._news.pals.size())
	if seat == 1: h.crown(true); g.did("hat", 1, 0)
	await secs(1.2); check("somebody has a hat on, and everybody sees it", g.heroes.values().filter(func(o): return o.hat).size() == 1); await secs(1.5); d.leave(); await secs(1.); check("nobody's left at it", g.heroes.values().all(func(o): return o.playing < 0)); if Net.is_host(): check("and it's a title again", d.roo.pals.is_empty() and d.roo.mode == Roo.TITLE, [d.roo.pals.size(), d.roo.mode])
	await secs(1.5); through = true
func _cost() -> void:
	clear(); var d := dea(); for q in [["the yard", Vector3(9., .05, 9.), 0.], ["Sunday", Line.centre(Line.zone("SUN")) + Vector3.UP * .1, 0.], ["the street", G(-30., 60.), Town.facing(2)], ["the lot", G(-60., 66.), Town.facing(1) + PI], ["inside", F(-72., 64.5, .05), Town.facing(1) + PI], ["at the machine", F(-80.6, 53.4, .05), 0.], ["in the upper room", F(-78., 80., .05), Town.facing(1) + PI / 2.], ["at the coin pusher", F(-84.5, 82., .05), Town.facing(1) - PI / 2.], ["in the choir loft", F(-68., 82.5, .05), Town.facing(1)], ["by the long slope", F(-77.6, 73.2, .05), atan2(-Progress.ex().x, -Progress.ex().z) - .25]]:
		put(q[1], q[2]); g.yaw = q[2]; h.look = q[2]; hold(); await secs(1.4); var n := 0; var t := Time.get_ticks_usec(); while Time.get_ticks_usec() - t < 1500000: hold(); await get_tree().process_frame; n += 1
		print("UNDER       %s: %d a second, %d pieces; upper %.2f, progress %.2f, deacon %.2f, line %.2f, train %.2f, thursday %.2f, town %.2f ms" % [q[0], int(n / 1.5), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), _took(20, func(): d.upper._process(.016)), _took(20, func(): d.progress._process(.0001)), _took(20, func(): d._process(.016)), _took(20, func(): g.arena.line._process(.016)), _took(20, func(): g.arena.train._process(.016)), _took(20, func(): g.arena.thursday._process(.016)), _took(20, func(): g.arena.town._process(.016))])
	through = true
## A whole round of it, with everybody in here:  with --round=7
func _round() -> void:
	put(F(-76., 64.5, .05)); hold(); g._plan(); var all_: int = g.total; var came := {}; var born := {}; var t := 0.
	while t < 60. and g.phase == g.FIGHT:
		hold(); await get_tree().physics_frame; t += get_physics_process_delta_time()
		for m in g.monsters.values(): if not came.has(m.id): came[m.id] = Town.mouth_at(m.position).what; born[m.id] = t
		for m in g.monsters.values(): if t - born[m.id] > 5.: m.take(9999., 1)
	check("it all comes out in here", came.size() >= all_ and came.values().all(func(w): return w in ["pit", "kitchen", "lot"]), came.values()); check("and the round ends", g.phase == g.PAY and g.won, "%.0f s" % t); through = true
## The other half of the film for 0.15.0.
func _film() -> void:
	var d := dea(); clear(); g.hud._lines.clear(); g.hud._banner_age = 99.; g.hud._clue_age = 99.; g.arena.thursday._told = {steps = true, lights = true}; print("FILM begins ", Engine.get_frames_drawn()); var west := atan2(-Town.way(Vector2(-1, 0)).x, -Town.way(Vector2(-1, 0)).z)
	put(G(-49., 64.4), west); g.pitch = -.03; hold(); await secs(.5); await run_to(Vector2(-60.6, 64.5), .9, 3.); await run_to(Vector2(-73.6, 64.5), .9, 4.); h.move = Vector2.ZERO; await secs(.8); g.hud._lines.clear()
	stand("band"); d.use(h); g.hud._lines.clear(); put(F(-73.4, 58.2, .05), west); hold(); Look.use("J"); await cam(F(-81.4, 60., 2.1), F(-89.4, 65., 2.2), F(-83.6, 67.4, 2.5), F(-89.4, 64.2, 2.3), 4.6, 58.); d._show = -1.
	stand("mole"); await secs(.2); g.hud._lines.clear(); d.use(h); await secs(.75); var on: Deacon.Moles = d.on; on.t = 14.; var t := 0.
	while t < 4.6:
		hold(); var to := -1; for i in 9: if on.up[i].h > .55 and on.up[i].hit > .5: to = i
		if to >= 0 and on.swing > .22: d.move = Vector2(to % 3 - 1, to / 3 - 1); await secs(.1); on.hit(); await secs(.16); t += .26
		else: await get_tree().process_frame; t += get_process_delta_time()
	d.leave(); stand("ski"); await secs(.1); g.hud._lines.clear(); d.use(h); await secs(.7)
	for k in 2: d.set_meta("held", true); await secs(.7 + k * .13); d.set_meta("held", false); await secs(2.05)
	d.leave(); stand("claw"); await secs(.1); d.use(h); await secs(.6); d.move = Vector2(.62, -.3); await secs(.8); d.move = Vector2.ZERO; await secs(.35); (d.on as Deacon.Claws).hit(); await secs(2.6); d.leave()
	stand("roo"); await secs(.5); g.hud._lines.clear(); d.use(h); await secs(1.7); d.move = Vector2(1, 0); await secs(.12); d.move = Vector2.ZERO; await secs(.5); d.tap(0); await until(func(): return d.roo.mode == Roo.PLAY, 3.); d.roo.clock = 2.; t = 0.
	for q in [[0, 0, 3.4], [1, 1, 3.], [2, 3, 4.6]]:
		var a: Dictionary = d.roo.pals.values()[0]; if q[0]: d.roo._begin(q[0]); d.roo.clock = 3.
		a.who = [1, 5, 0][q[0]]; a.gifts = 5; a.hp = 100.; a.safe = 99.; d.roo.wave = q[1]; d.roo.cam = Roo.STOPS[q[1]] - 2.; a.x = d.roo.cam + 120.; t = 0.; var gave := false
		while t < q[2]:
			hold(); d.roo.by_itself(a, t + 1.); if t > q[2] * .55 and not gave and d.roo._able(a): gave = true; d.roo._gift(a)
			await get_tree().physics_frame; t += get_physics_process_delta_time()
	d._since = 17.; d.roo._reset(); d.roo.pals.clear(); d.leave(); d._sheet.position = h.position + Vector3(sin(h.yaw), 0, cos(h.yaw)) * 2.6; d._sheet.position.y = Deacon.D.floor; await secs(.5); t = 0.; while t < 1.5: hold(); await get_tree().process_frame; t += get_process_delta_time(); g.yaw += get_process_delta_time() * 1.4; h.look = g.yaw; h.yaw = g.yaw
	print("FILM ends ", Engine.get_frames_drawn()); through = true
## With real keys and a real mouse, or what the engine takes for them: every machine from walking up to it to leaving it.
func kk(k: Key, down := true) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = down; Input.parse_input_event(e)
func tap_(k: Key) -> void: kk(k); await secs(.07); kk(k, false); await secs(.07)
func mouse(b: MouseButton, down := true) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = down; e.position = Vector2(240, 135); Input.parse_input_event(e)
func click(b := MOUSE_BUTTON_LEFT) -> void: mouse(b); await secs(.07); mouse(b, false); await secs(.07)
func pad(b: JoyButton) -> void: for down in [true, false]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = down; Input.parse_input_event(e); await secs(.07)
func _keys() -> void:
	clear(); g.monsters.clear(); var d := dea(); hold(); stand("mole"); await secs(.4); await tap_(KEY_F); check("F starts the moles", d.playing >= 0 and d.on is Deacon.Moles); await secs(.6); hold()
	for q in [[[KEY_W, KEY_A], 0], [[KEY_S, KEY_D], 8], [[KEY_D], 5], [[], 4]]:
		for k in q[0]: kk(k)
		await secs(.15); var on: Deacon.Moles = d.on; check("the keys point at hole %d" % q[1], on.at == q[1], on.at); on.up[q[1]].on = 1.; on.up[q[1]].h = 1.; on.up[q[1]].hit = 9.; on.up[q[1]].who = 0; var was: int = on.hits; await click(); check("and a click hits it", on.hits == was + 1, on.hits)
		for k in q[0]: kk(k, false)
		await secs(.2)
	await tap_(KEY_ESCAPE); check("Esc leaves, and doesn't pause", d.playing < 0 and not g.paused)
	stand("ski"); await secs(.3); await tap_(KEY_F); await secs(.8); var ski: Deacon.Ski = d.on; kk(KEY_D); await secs(.35); kk(KEY_D, false); check("D aims to the right", ski.aim > .1, ski.aim); mouse(MOUSE_BUTTON_LEFT); await secs(.7); check("holding winds it up", ski.power > .3, ski.power); mouse(MOUSE_BUTTON_LEFT, false); await secs(.3); check("letting go lets it go", ski.balls[-1].how != "wait" and ski.left == 8, [ski.balls[-1].how, ski.left]); await tap_(KEY_F); check("F leaves", d.playing < 0)
	stand("pilgrim"); await secs(.3); await tap_(KEY_F); await secs(.9); var pil: Deacon.Pilgrim = d.on; var p := d.progress; kk(KEY_D); await secs(.3); kk(KEY_D, false); check("D aims the long one too", pil.aim > .08, pil.aim); mouse(MOUSE_BUTTON_LEFT); await until(func(): hold(); return pil.power > .6, 3.); mouse(MOUSE_BUTTON_LEFT, false); await secs(.1); check("and off it goes", p.busy() and pil.left == 2, [p.on, pil.left])
	await until(func(): hold(); return p.on == "tee" and p._boot > .33, 20.); await click(); check("a click in time with the boot counts", pil.word in ["IN TIME", "VALLEY OF HUMILIATION"] and pil.score >= 70, [pil.word, pil.score]); await until(func(): hold(); return p.on == "loaded", 30.); await secs(.5); var z0 := pil.sight; kk(KEY_W); kk(KEY_D); await secs(.3); kk(KEY_W, false); kk(KEY_D, false); check("the cannon goes where it's pushed", pil.sight.x > z0.x + .15 and pil.sight.y > z0.y + .15, pil.sight - z0); await click(); check("and a click fires it", p.on in ["shot", "in"], p.on); await secs(2.2); check("the next one's ready", p.on == "ready" and pil.left == 2, [p.on, pil.left]); await tap_(KEY_F); check("F leaves that as well", d.playing < 0 and p.on == "")
	stand("claw"); await secs(.3); await tap_(KEY_F); await secs(.6); var claw: Deacon.Claws = d.on; var x0 := claw.p.x; kk(KEY_D); await secs(.5); kk(KEY_D, false); check("the claw goes where it's pushed", claw.p.x > x0 + .15, claw.p.x - x0); await click(); check("and down", claw.how != "move", claw.how); await tap_(KEY_F)
	d.tickets = 50; g.pack.gold = 10; stand("shop"); await secs(.3); await tap_(KEY_F); await secs(.6); await tap_(KEY_D); check("the counter shows the next", (d.on as Deacon.Shop).i == 1); await click(); check("and a click buys it", g.pack.gold == 20 and d.tickets == 20, [g.pack.gold, d.tickets]); await tap_(KEY_F)
	stand("roo"); await secs(.3); await tap_(KEY_F); await secs(1.2); check("in with the kangaroos", d.roo.pals.size() == 1); await tap_(KEY_D); await secs(.2); var a: Dictionary = d.roo.pals.values()[0]; check("D is the next one", a.who == 1, a.who); await click(); await secs(1.3); check("a click takes it, and off they go", d.roo.mode == Roo.PLAY, d.roo.mode); var from: float = a.x; kk(KEY_D); await secs(.8); kk(KEY_D, false); check("it hops along", a.x > from + 30., a.x - from); await tap_(KEY_SPACE); check("and up", a.z > 4. or a.vz != 0., a.z); await secs(.9); var gifts: int = a.gifts; await click(MOUSE_BUTTON_RIGHT); check("the other button is its gift", a.gifts == gifts - 1, a.gifts); await secs(1.2); await click(); check("and the first one hits", a.state in [Roo.JAB, Roo.HOOK, Roo.KICK] or a.chain > 0 or a.since < .5, a.state)
	await pad(JOY_BUTTON_X); await secs(.6); await pad(JOY_BUTTON_A); await until(func(): return a.z > 0. or a.state == Roo.JUMP, 1.); check("a controller does it too", a.z > 0. or a.vz != 0. or a.state == Roo.JUMP, [a.z, a.state]); await tap_(KEY_F); await secs(.4); check("F leaves, and it's empty", d.playing < 0 and d.roo.pals.is_empty())
	stand("band"); await secs(.4); await tap_(KEY_F); check("and F makes a joyful noise", d._show >= 0.); through = true
# Pilgrim's Progress ------------------------------------------------------------------------------------------------------------
func M(x: float, y: float, z: float) -> Vector3: return Progress.at3(Vector3(x, y, z))
func _long() -> void:
	clear(); put(F(-73.5, 66., .1), 0.); hold(); await secs(.5); dea().progress._alone = 1e9
	for q in [["a_front", M(-3.2, .9, 2.4), M(2.6, -.9, 2.3), 66.], ["b_side", M(2.4, 4.4, 2.9), M(2.75, -1.2, 2.35), 66.], ["c_loops", M(2.9, 1.6, 1.7), M(3.3, -.5, 1.3), 62.], ["d_funnel", M(3.7, .3, 3.), M(4.5, -1.35, 1.6), 58.], ["e_hen", M(3.2, .1, 1.7), M(2.4, -2., .95), 60.], ["f_boot", M(1.5, .4, 1.7), M(.8, -1.6, .95), 60.], ["g_wheel", M(1.2, 1.7, 3.), M(1.9, -1.1, 3.), 64.], ["h_top", M(1.6, .9, 4.9), M(2.8, -2., 3.9), 66.], ["i_chimes", M(3.9, .3, 3.2), M(4., -2.2, 3.1), 62.], ["j_anvil", M(-1.6, .4, 2.8), M(.6, -1.1, 2.5), 62.], ["k_city", M(-.4, -.2, 2.95), M(5.3, -.42, 2.98), 62.], ["l_room", F(-73., 69., 2.4), M(2.6, -.6, 2.2), 66.]]: await inn(q[1], q[2], q[0], q[3])
	through = true
## Where a ball goes, for how hard it's pushed and where it's let go.
func _balls() -> void:
	clear(); put(F(-76.6, 71., .1), atan2(-Progress.ex().x, -Progress.ex().z)); hold(); await secs(.6); var p := dea().progress; p._alone = 1e9; var some := []
	for q in [[.02, 0.], [.3, 0.], [.42, .1], [.5, 0.], [.62, .2], [.75, -.05], [.88, .1], [.95, 0.], [.1, -.28], [.5, -.28], [.75, -.28], [.97, -.28]]:
		var way_ := []; var said := []; var over := [false]; p.stop(); p.tell = func(w: String, n: int) -> void: said.append([w, n])
		p.ended = func(b: bool) -> void:
			over[0] = true; if b: said.append(["CAME BACK", 0])
		p.launch(q[0], q[1], "me"); var t := 0.; var jump := 0.; var was := p.pos; var last := "lane"
		while not over[0] and t < 60.:
			hold(); await get_tree().process_frame; t += get_process_delta_time()
			if p.on != last: last = p.on; way_.append(p.on); was = p.pos   # a hand-over may be a small step
			jump = maxf(jump, p.pos.distance_to(was) / maxf(.001, get_process_delta_time())); was = p.pos
			if p.on == "loaded": p.aimed = Vector2(D_(4)[0], D_(4)[1]); p.fire()
		var sum: int = said.reduce(func(n, x): return n + x[1], 0); some.append([q, said.map(func(x): return x[0]), sum, t, way_]); print("UNDER       push %.2f from %.2f: %.1f s, %d points, fastest %.0f m/s, %s" % [q[0], q[1], t, sum, jump, " > ".join(way_)])
	check("next to nothing comes back", "CAME BACK" in some[0][1]); check("too little falls off the hill", some[1][4].has("free") and some[2][4].has("free")); check("enough goes all the way", range(3, 7).all(func(i): return some[i][4].has("in") and some[i][4].has("chimes") and some[i][4].has("wheel")), some.map(func(x): return x[2])); check("too much rings the gong", "TOO MUCH ZEAL" in some[7][1])
	check("the strait way is another way, and pays twice", some[9][4].has("tube") and not some[9][4].has("wheel") and some[9][2] > some[4][2], [some[4][2], some[9][2]]); check("none of them takes too long", some.all(func(x): return x[3] < 34.), some.map(func(x): return snappedf(x[3], .1))); through = true
func D_(i: int) -> Array: return Progress.D.panes[i]
## As whoever plays it sees it, all the way.
func _pilgrim() -> void:
	clear(); g.hud._lines.clear(); var d := dea(); stand("pilgrim"); await secs(.6); await shot("00_before"); d.use(h); await secs(1.); await shot("01_ready"); var p := d.progress; var on: Deacon.Pilgrim = d.on; var n := 2
	for aim_ in [.1, -.28]:
		on.aim = aim_; d.set_meta("held", true); await secs(.62 if aim_ > 0. else .7); if n == 2: await shot("02_power")
		d.set_meta("held", false); await secs(.1); n += 1; var last := ""; var t := 0.
		while p.on != "" and p.on != "ready" and t < 45.:
			hold(); if p.on != last: last = p.on; await secs({lane = .2, broad = .5, strait = .45, funnel = 1.2, hen = .5, egg = .4, tee = .9, wheel = 1.6, train = 2.2, tube = .8, chimes = 1.6, cup = .3, fling = .5, loaded = 1.2, shot = .3}.get(p.on, .15)); if p.on == last or last == "strait": n += 1; await shot("%02d_%s" % [n, last])
			if p.on == "loaded" and p.t > 1.2: d.on.sight = Vector2(D_(Progress.lit(Net.now()))[0], D_(Progress.lit(Net.now()))[1]); await secs(.1); p.aimed = d.on.sight; p.fire()
			await get_tree().process_frame; t += get_process_delta_time()
		await secs(1.)
	n += 1; await shot("%02d_after" % n); d.leave(); through = true
## Three copies, and one of them plays the long one while the others look on:  --fun=watch
func _watch() -> void:
	var d := dea(); var p := d.progress; var seat: int = g.seats[Net.id()].seat; p._alone = 1e9
	if seat == 0: stand("pilgrim")
	else: put(F(-77. + seat, 70. + seat, .05), 0.)
	hold(); await secs(1.5); var been := []; var end := ""; if seat == 0: d.use(h)
	await secs(1.2); check("everybody sees that it's taken", d.at_it("pilgrim"))
	if seat == 0: p.launch(.7, .1, "me"); (d.on as Deacon.Pilgrim).left -= 1
	var t := 0.; var spots := {}
	while t < 34.:
		hold(); if p.on != end: end = p.on; been.append(end); spots[end] = p.pos
		if seat == 0 and p.on == "loaded" and p.t > .8: p.aimed = Vector2(D_(2)[0], D_(2)[1]); p.fire()
		if p.on in ["", "ready"] and been.has("in"): break
		await get_tree().process_frame; t += get_process_delta_time()
	print("WENT %s to %s" % [" > ".join(been.filter(func(q): return not q in ["", "ready"])), p.aimed.snapped(Vector2.ONE * .1)]); check("the ball goes the same way for everybody", been.has("funnel") and been.has("wheel") and been.has("train") and been.has("chimes") and been.has("shot") and been.has("in"), been.size()); check("and into the same window", Vector2(D_(2)[0], D_(2)[1]).distance_to(Vector2(p._shot[1].y, p._shot[1].z)) < .02, p._shot[1])
	await secs(1.); if seat == 0: d.leave()
	await secs(1.5); check("and it's free again", not d.at_it("pilgrim") and p.on == "", p.on); await secs(1.5); through = true
## The film for 0.16.0: past it, a ball all the way round, and another by the strait gate.
func _film2() -> void:
	var d := dea(); var p := d.progress; clear(); g.hud._lines.clear(); g.hud._banner_age = 99.; g.hud._clue_age = 99.; p._alone = 1e9; d._told = {"in": true, "watch": true}; g.arena.thursday._told = {steps = true, lights = true, bell = true}; print("FILM begins ", Engine.get_frames_drawn()); put(F(-73.4, 58.2, .05), 0.); hold(); Look.use("J")
	p._psalms = -1.; await cam(M(-2.6, 2.6, 2.1), M(2.4, -.9, 2.2), M(1.2, 2.5, 2.9), M(3., -1.2, 2.4), 4.2, 62.)
	stand("pilgrim"); await secs(.3); d.use(h); await secs(.9); var on: Deacon.Pilgrim = d.on
	for q in [[.1, .7], [-.28, .72]]:
		while on.p.on != "ready": hold(); await get_tree().process_frame
		on.aim = q[0]; await secs(.4); d.set_meta("held", true); while on.power < q[1]: hold(); await get_tree().process_frame
		d.set_meta("held", false); await secs(.2); var t := 0.
		while p.on != "in" and t < 40.:
			hold(); t += get_process_delta_time(); if p.on == "tee" and p._boot > .36: on.hit()
			if p.on == "loaded": var i: int = Progress.lit(Net.now() + .5); on.sight = on.sight.lerp(Vector2(D_(i)[0], D_(i)[1]), .1); if p.t > 1.7 and Progress.lit(Net.now() + .5) == Progress.lit(Net.now() + .25) and p.aimed.distance_to(Vector2(D_(i)[0], D_(i)[1])) < .07: on.hit()
			await get_tree().process_frame
		await secs(1.3)
	d.leave(); print("FILM ends ", Engine.get_frames_drawn()); through = true

# The Upper Room --------------------------------------------------------------------------------------------------------------------------------
## What hands of every sort get out of each machine, from the rules alone:  --fun=odds [--only=plate] [--games=60]. Writes what it finds to --dir as odds_<machine>.csv for tools/odds.py.
func _odds() -> void:
	clear(); g.set_process(false); var only: String = Net.args.get("only", "plate"); var games := int(Net.args.get("games", "60")); var out := PackedStringArray(["skill,score,seconds,first,lead"]); var rng := RandomNumberGenerator.new(); rng.seed = 7; var began := Time.get_ticks_msec(); var dt := 1. / 60.; var deck: Plate.Sim
	for s in 6:
		if Net.args.has("hands") and s != int(Net.args.hands): continue
		var skill := s * .2; var got := []; var long := []; var firsts := []; var notes := []
		for n in games:
			if Time.get_ticks_msec() - began > (48000 if Net.args.has("hands") else (s + 1) * 9000): break
			var t := 0.; var first := -1.; var score := 0; var note := 0.
			match only:
				"plate":
					if deck == null: deck = Plate.Sim.new(11 + int(Net.args.get("seed", "0")))
					deck.again(); while not deck.settled() and t < 120.: deck.by_itself(skill, dt); deck.step(dt); deck.noise.clear(); t += dt; if first < 0. and deck.score > 0: first = t
					score = deck.score; note = float(deck.gone) / maxi(1, deck.gone + deck.fallen)
				"wheels":
					var q := Wheels.Sim.new(); q.rng.seed = n + s * 1000; while not q.over() and t < 120.: q.by_itself(skill, dt); q.step(dt); q.noise.clear(); t += dt; if first < 0. and q.score > 0: first = t
					score = q.score; note = float(q.made) / maxi(1, q.thrown)
				"fish":
					var q := Fishers.Sim.new(); while not q.over() and t < 160.: q.by_itself(skill, dt); q.noise.clear(); t += dt; if first < 0. and q.score + q.stake > 0: first = t
					score = q.score; note = q.landed[3]
				"babel":
					var q := Babel.Sim.new(); while not q.over() and t < 200.: q.by_itself(skill, dt); q.noise.clear(); t += dt; if first < 0. and q.score > 0: first = t
					score = q.score; note = q.blocks.size()
				"flood":
					var q := Flood.Race.new(); q.start(rng.randf_range(0., 9999.)); q.humans = 1; q.lanes[1].who = 1; t = 0.
					while not q.closed and t < 60.:
						for i in 4: if i != 1: q.rival(i, i if i == 0 else i - 1, t); q.pour(i, t, dt)
						q.by_itself(1, skill, t, dt, rng); q.pour(1, t, dt); q.close(t); q.noise.clear(); t += dt; if first < 0. and q.lanes[1].p > .02: first = t
					score = q.points(1); note = q.place(1) + 1
			got.append(score); long.append(t); firsts.append(first); notes.append(note); out.append("%.1f,%d,%.1f,%.1f,%.3f" % [skill, score, t, first, note])
		var k := got.duplicate(); k.sort(); var mean := func(a: Array) -> float: return a.reduce(func(x, y): return x + y, 0.) / maxi(1, a.size())
		print("UNDER       %s, hands of %.1f: %d games, score %d / %d / %d (a quarter, half, three quarters), %.0f s, first point after %.1f s, note %.2f" % [only, skill, got.size(), k[k.size() / 4], k[k.size() / 2], k[k.size() * 3 / 4], mean.call(long), mean.call(firsts), mean.call(notes)])
	if Net.args.has("dir"): var f := FileAccess.open(str(Net.args.dir) + "/odds_%s.csv" % only, FileAccess.WRITE); f.store_string("\n".join(out)); f.close()
	through = true

## Whether it matters where a coin is dropped, and when:  --fun=drops [--side=.4]
func _drops() -> void:
	clear(); g.set_process(false); var q := Plate.Sim.new(5); var dt := 1. / 60.
	for when in ["any time", "pew in", "pew out"]:
		for c in [-.5, -.25, 0., .25, .5]:
			var xs := []; var lost := 0; var n := 0; q.again()
			for i in 70:
				q.hand = 9; q.clock = 50.; q.wait = 0.; q.chute = c; var t := 0.
				while t < 3. and (when == "pew in" and q.front > .29 or when == "pew out" and q.front < .5): q.step(dt); t += dt
				q.drop(); for k in 40: q.step(dt)
				for e in q.noise:
					if e[0] == "over": xs.append(e[1])
					elif e[0] == "lost": lost += 1
				q.noise.clear(); n += 1
			var mean: float = xs.reduce(func(a, b): return a + b, 0.) / maxi(1, xs.size()); var near_ := xs.filter(func(x): return absf(x - c) < .24).size(); print("UNDER       %s, dropped at %.2f: %d over, %d lost; they went at %.2f, %d%% within a plate of it" % [when, c, xs.size(), lost, mean, 100 * near_ / maxi(1, xs.size())])
	through = true

## The room itself, from where people stand:  --fun=room --dir=...
func _room() -> void:
	clear(); g.hud._lines.clear(); put(F(-78., 80.6, .06), 0.); hold(); await secs(1.2); var only: String = Net.args.get("only", "")
	var all_ := {a_sign = [F(-77.4, 70.6, 2.), F(-78., 78.5, 2.4), 66.], b_door = [F(-78., 79.4, 2.), F(-77.8, 92., 2.2), 78.], c_left = [F(-74., 84., 2.4), F(-91., 86., 1.7), 76.], d_right = [F(-86., 82., 2.4), F(-71., 89., 1.6), 76.], e_back = [F(-79., 91., 2.6), F(-79., 79., 1.7), 80.], f_plate = [F(-84.5, 82.6, 2.1), F(-84.5, 79.6, 1.5), 66.], g_wheels = [F(-77.6, 87.4, 1.9), F(-77.6, 92., 2.6), 72.], h_fish = [F(-75.6, 87.2, 1.8), F(-72., 87.2, 1.8), 70.], i_babel = [F(-84.4, 87.2, 2.2), F(-83.9, 91., 2.2), 72.], j_flood = [F(-85.4, 85.4, 2.1), F(-91., 85.4, 2.4), 76.], k_roll = [F(-74.2, 82.4, 2.), F(-74.2, 79., 2.2), 62.], l_kitchen = [F(-86.6, 83.4, 2.), F(-87.4, 79., 1.4), 66.]}
	for n in all_: if only == "" or n.left(1) in only: await inn(all_[n][0], all_[n][1], n, all_[n][2])
	await inn(T(-55., 88., -1.), T(-70., 84., -1.6), "m_outside", 66., "T"); through = true

## Each of the five as whoever plays it sees it, with somebody passable at it:  --fun=stalls [--only=plate] --dir=...
func _stalls() -> void:
	clear(); g.hud._lines.clear(); var d := dea(); var only: String = Net.args.get("only", ""); d.set_meta("bot", true); var u := d.upper
	for id in ["plate", "wheels", "fish", "babel", "flood1"]:
		if only != "" and not only.begins_with(id) and not id.begins_with(only): continue
		stand(id); await secs(.7); await shot("%s_00_before" % id); d.use(h); await secs(.9); var s: Stall = d.on; var n := 1; var t := 0.; var next := 0.; var last := ""; print("UNDER       at ", id)
		while t < 60. and d.playing >= 0 and not s.over:
			hold(); var what := ""
			match id:
				"plate": what = "" if s.told > .3 else s.word
				"wheels": what = "stage%d%s" % [s.sim.stage(), "alight" if s.sim.fire() else ""]
				"fish": what = s.sim.how + (s.sim.mood if s.sim.how == "fight" else "") + str(s.sim.bait)
				"babel": what = "part%d" % s.sim.part_() if s.sim.blocks.size() % 5 == 3 else ("heaven%d" % int(s.sim.clock * 1.4) if s.sim.blocks.size() >= 24 else "")
				"flood1": what = "wait" if s.clock() < 0. else "way%d" % int(s.clock() / 7.)
			if what != "" and what != last and t > next and n < 14: last = what; next = t + 1.1; await secs(.22); await shot("%s_%02d_%s" % [id, n, what.to_lower().replace(" ", "_")]); n += 1
			await get_tree().process_frame; t += get_process_delta_time()
		await secs(.6); await shot("%s_98_over" % id); print("UNDER       %s: %d after %.0f s, %d tickets" % [id, s.total(), t, s.pays()]); if d.playing >= 0: d.leave()
		await secs(.4); g.hud._lines.clear()
	if only == "" or only == "roll": u.best = {plate = 700, wheels = 300, fish = 1200}; u._light(); stand("roll"); await secs(.5); await shot("roll_0"); d.use(h); await secs(1.); await shot("roll_1"); u.best = {plate = 9999, wheels = 9999, fish = 9999, babel = 9999, flood = 9999}; u._light(); d.on.hit(); d.leave(); g.yaw += PI; h.look = g.yaw; await secs(1.); await shot("roll_2_halo")
	d.remove_meta("bot"); through = true

## What has to be true of the Upper Room:  --fun=upstairs
func _upstairs() -> void:
	clear(); g.monsters.clear(); var d := dea(); var u := d.upper; u.best = {}; u._light(); d.tickets = 0; DirAccess.remove_absolute(u._path())
	for q in [[-78., 80.], [-90., 80.4], [-90.6, 92.], [-80.6, 92.4], [-71., 92.6], [-78., 78.65]]: put(F(q[0], q[1], .1)); hold(); await secs(.3); check("the floor holds at %s" % [q], absf(h.position.y - Deacon.D.floor) < .15 and Upper.inside(h.position) == (q[1] > 78.5), h.position.y)
	put(F(-78., 74.6, .06), 0.); hold(); check("you can walk in from the arcade", await run_to(Vector2(-78., 83.), .8, 8.), Town.local(h.position)); await secs(.4); check("it has a tune of its own", Sfx._now == "tune_upper", Sfx._now); check("and out again", await run_to(Vector2(-78., 75.), .8, 8.)); await secs(.4); check("where the other one goes on", Sfx._now == "tune_jubilee", Sfx._now)
	for c in Upper.D.cabs: stand(c.id); await secs(.25); check("%s is in reach" % c.id, d.near(h) >= 0 and Deacon.D.cabs[d.near(h)].id == c.id, d.near(h))
	for q in [["snapcase", F(-74., 60., .05), F(-72., 91.6, .05)], ["trunk", F(-80., 70., .05), F(-86.4, 91.6, .05)], ["hamper", F(-72., 58., .05), F(-90.6, 80.4, .05)], ["hatbox", F(-74., 60., 2.), F(-79.6, 86., .05)], ["duffel", F(-87.4, 80.4, .05), F(-74., 74., .05)]]:
		put(q[2]); hold(); var r := await chase(q[0], q[1], {duffel = 12.6, wardrobe = 5.2, hatbox = 5.6}.get(q[0], 3.6), 40.); check("%s finds its way through the door" % q[0], r[0] and r[2], r[1])
	clear(); g.monsters.clear(); put(F(-78., 84., .05)); hold(); await secs(.3); check("the kitchen has a door in here", range(12).map(func(i): return Town.mouth_at(Town.mouth(i, 2)).at[1]).any(func(w): return absf(w - 80.2) < .1))
	for r in Upper.ROWS: check("the fifth lamp is the one that counts, %s" % r, not u._prized); u.earned(r, 5000, 2)
	await secs(.2); check("called by all five pays, once", u._prized and d.tickets == 50, d.tickets); u.earned("babel", 5001, 2); await secs(.2); check("and only once", d.tickets == 50, d.tickets); u.best = {}; u._light(); var kept := {}
	stand("plate"); d.use(h); await secs(1.); var p: Plate = d.on; for i in 3: p.hit(); await secs(.7)
	var had := d.tickets; d.leave(); check("leaving early pays nothing and costs nothing", d.tickets == had and u.best == kept); check("the pay is the same measure everywhere", Stall.pays_for(0, [10, 20, 30]) == 0 and Stall.pays_for(9.9, [10, 20, 30]) <= 15 and Stall.pays_for(20, [10, 20, 30]) == 43 and Stall.pays_for(30, [10, 20, 30]) == 80 and Stall.pays_for(9999, [10, 20, 30]) == 90)
	stand("roll"); d.use(h); await secs(.6); d.on.hit(); check("no halo before its time", not h.halo); for r in Upper.ROWS: u.best[r] = 99999
	d.on.hit(); check("and one for whoever is kept five times over", h.halo and h._crown != null); d.on.hit(); check("it comes off again", not h.halo and h._crown == null); d.leave(); DirAccess.remove_absolute(u._path()); u.best = {}; u._light(); hold(); through = true
func stick(x: float, y: float) -> void: for q in [[JOY_AXIS_LEFT_X, x], [JOY_AXIS_LEFT_Y, y]]: var e := InputEventJoypadMotion.new(); e.axis = q[0]; e.axis_value = q[1]; Input.parse_input_event(e)
func slide(x: float, y: float) -> void: var e := InputEventMouseMotion.new(); e.relative = Vector2(x, y); e.screen_relative = Vector2(x, y); e.position = Vector2(240, 135); Input.parse_input_event(e); await secs(.1)
## Every machine from sitting down to being paid:  --fun=ends --only=plate
func _ends() -> void:
	clear(); g.monsters.clear(); var d := dea(); var u := d.upper; u.best = {}; u._light(); d.tickets = 0
	# every machine: it plays by itself, somebody sits down, it ends, and it pays by the same measure as the rest
	d.set_meta("bot", true); g._began = Net.now()
	for id in ["plate", "wheels", "fish", "babel", "flood2"]:
		if not id.begins_with(Net.args.get("only", "")): continue
		stand(id); await secs(1.); var s: Stall = d.upper.stalls[id]; check("%s shows itself off" % id, s.demo and (id == "flood2" or s.t == 0.)); var was := d.tickets; var row: String = "flood" if id == "flood2" else id; d.use(h); check("%s: you're at it" % id, d.playing >= 0 and d.on == s and not s.demo); var m := foe("snapcase", F(-80., 87.4, .05)) if id == "wheels" else null; h.hp = 60.; var t := 0.
		while d.playing >= 0 and t < 110.: h.move = Vector2.ZERO; await get_tree().process_frame; t += get_process_delta_time()
		check("%s: it comes to an end, and pays" % id, d.playing < 0 and d.tickets - was == s.pays() and s.pays() > 0, "%d points, %d tickets, %.0f s" % [s.score, d.tickets - was, t]); check("%s: the roll has it" % id, u.best.get(row, 0) == s.score and u.lamp(Upper.ROWS.find(row)) == s.got, [u.best, s.got]); check("nobody was hurt over it", h.hp >= 60., h.hp); if m: clear(); g.monsters.clear()
	d.remove_meta("bot"); var kept := u.best.duplicate(); u.best = {}; u._read(); check("it's written down for another day", u.best == kept, u.best); DirAccess.remove_absolute(u._path()); u.best = {}; u._light(); through = true
## The five of them with real keys, a real mouse and a real controller's events:  --fun=hands
func _hands() -> void:
	clear(); g.monsters.clear(); var d := dea(); hold(); d.upper.best = {}
	stand("plate"); await secs(.4); await tap_(KEY_F); check("F starts the plate", d.on is Plate); await secs(.7); var p: Plate = d.on; kk(KEY_D); await secs(.3); kk(KEY_D, false); check("D takes the chute to the right", p.sim.chute > .1, p.sim.chute); var hand := p.sim.dropped; await click(); check("a click lets one go, and only one", p.sim.dropped == hand + 1, p.sim.dropped - hand); await secs(.5); mouse(MOUSE_BUTTON_LEFT); await secs(1.3); mouse(MOUSE_BUTTON_LEFT, false); check("holding lets them go one after another", p.sim.dropped >= hand + 3, p.sim.dropped - hand); await tap_(KEY_ESCAPE); check("Esc leaves", d.playing < 0 and not g.paused)
	stand("wheels"); await secs(.3); await tap_(KEY_F); await secs(.7); var w: Wheels = d.on; await slide(-60., -40.); await slide(-60., -40.); await secs(.4); check("the mouse takes the aim up and to the left", w.aim.x < -.6 and w.aim.y > .5, w.aim); await click(); check("a click throws", w.sim.thrown == 1, w.sim.thrown); w.sim.a = PI / 4.; w.sim.wait = 0.; w.sim.throw(Vector2(cos(PI * .75), sin(PI * .75)) * 1.12 + Vector2(0, .12)); await secs(1.); check("straight over a basket goes in", w.sim.made >= 1 and w.sim.score >= 10, [w.sim.made, w.sim.score]); await tap_(KEY_F); check("F leaves the wheels", d.playing < 0)
	stand("fish"); await secs(.3); await tap_(KEY_F); await secs(.7); var f: Fishers = d.on; kk(KEY_A); await secs(.35); kk(KEY_A, false); check("A rows to the left", f.sim.x < -.2, f.sim.x); await click(); check("a click lets the line down", f.sim.how == "sink", f.sim.how); await secs(.6); check("and it sinks", f.sim.hook.y > .15 or f.sim.how == "fight", f.sim.hook)
	f.sim.how = "fight"; f.sim.on = 0; f.sim.fish[0].y = .4; f.sim.pull = .3; f.sim.mood = "calm"; f.sim.clock = 9.; mouse(MOUSE_BUTTON_LEFT); await secs(.4); var y1: float = f.sim.fish[0].y; check("holding winds it in", y1 < .36 and f.sim.pull > .33, [y1, f.sim.pull]); mouse(MOUSE_BUTTON_LEFT, false); await secs(.25); check("letting go lets it run", f.sim.pull < .3 or f.sim.how == "landed", f.sim.pull); f.sim.fish[0].y = .1; mouse(MOUSE_BUTTON_LEFT); await until(func(): hold(); return f.sim.how == "landed", 2.); mouse(MOUSE_BUTTON_LEFT, false); check("up he comes", f.sim.how == "landed" and f.sim.stake == 10, f.sim.how)
	kk(KEY_D); await secs(.12); kk(KEY_D, false); await secs(.5); check("a touch doesn't choose for you", f.sim.how == "landed", f.sim.how); kk(KEY_D); await secs(.5); kk(KEY_D, false); check("holding right makes bait of him", f.sim.bait == 1 and f.sim.stake == 10 and f.sim.score == 0, [f.sim.bait, f.sim.stake]); f.sim.how = "landed"; f.sim.clock = 5.; f.sim.stake = 30; f.sim.choice = 0.; kk(KEY_A); await secs(.5); kk(KEY_A, false); check("and holding left keeps him", f.sim.score == 30 and f.sim.bait == 0, f.sim.score); await tap_(KEY_F)
	stand("babel"); await secs(.3); await tap_(KEY_F); await secs(.6); var b: Babel = d.on; await until(func(): hold(); return b.sim.how == "go" and absf(b.sim.pos) < .1, 6.); await tap_(KEY_SPACE); check("space lets the block go", b.sim.blocks.size() == 1 and b.sim.score >= 10, b.sim.blocks.size()); await until(func(): hold(); return b.sim.how == "go" and b.sim.going > .15, 4.); await click(); check("a bad one is forgiven, once", not b.sim.grace and b.sim.how != "over" and b.sim.blocks.size() == 1, [b.sim.grace, b.sim.blocks.size()]); await until(func(): hold(); return b.sim.how == "go" and b.sim.going > .15, 4.); await click(); check("not twice", b.sim.how in ["done", "over"], b.sim.how); await tap_(KEY_F)
	stand("flood1"); await secs(.3); await tap_(KEY_F); await secs(.5); var s: Flood = d.on; check("it counts down", s.clock() < 0. and s._in, s.clock()); await until(func(): hold(); return s.clock() > .3, 6.); for i in 40: var to: Vector2 = s.race.whale(s.clock() + .05); d.by_mouse = true; d.point = Vector2(to.x / .72, -to.y / .5); hold(); await secs(.05)
	check("water where it's aimed lifts the ark", s.race.lanes[1].p > .03, s.race.lanes[1].p); await tap_(KEY_F); check("F leaves the race", d.playing < 0)
	# and a controller
	stand("plate"); await secs(.3); await pad(JOY_BUTTON_Y); await secs(.7)
	if d.playing < 0: d.use(h); await secs(.7)
	p = d.on; var c0 := p.sim.chute; hand = p.sim.dropped; stick(-.9, 0.); await secs(.4); stick(0., 0.); check("the stick takes the chute to the left", p.sim.chute < c0 - .15, p.sim.chute - c0); await pad(JOY_BUTTON_A); check("and a button lets one go", p.sim.dropped == hand + 1, p.sim.dropped - hand); d.leave(); stand("wheels"); d.use(h); await secs(.7); var a0 := w.aim; stick(.9, .6); await secs(.4); stick(0., 0.); check("it aims both ways", w.aim.x > a0.x + .3 and w.aim.y < a0.y - .2, w.aim - a0); await pad(JOY_BUTTON_X); check("and throws", w.sim.thrown == 1, w.sim.thrown); d.leave(); through = true
## Three copies: two at the Flood against each other, and one looking on:  --fun=race on each
func _race() -> void:
	var d := dea(); var u := d.upper; var seat: int = g.seats[Net.id()].seat; u.best = {}; d.set_meta("bot", true); put(F(-85. + seat, 84. + seat, .05), 0.); hold(); await secs(1.2)
	if seat < 2: stand("flood%d" % seat); await secs(.2 + float(Net.args.get("late", str(seat * 1.4)))); d.use(h)
	else: await secs(1.8)
	var r := u.race; await until(func(): hold(); return r.humans == 2, 5.); await secs(.4); check("two are sitting, for everybody", r.humans == 2, r.humans); var t0 := r.t0; var most := [0., 0., 0., 0.]; var t := 0.
	while t < 44. and not (r.closed and t > 6.):
		hold(); await get_tree().process_frame; t += get_process_delta_time(); for i in 4: most[i] = maxf(most[i], r.lanes[i].p)
	print("RACE t0 %.2f far %s places %s" % [fposmod(r.t0, 1000.), most.map(func(x): return snappedf(x, .02)), range(4).map(func(i): return r.place(i))]); check("it was one race", absf(r.t0 - t0) < .06 and r.closed, r.t0 - t0); check("the arks went up for everybody", most.all(func(x): return x > .15), most); await secs(.4)
	if seat < 2: check("I'm paid for it", d.on is Flood and (d.on as Flood).over and d.tickets > 0, d.tickets)
	await secs(1.); var said: Array = g.hud._lines.map(func(l): return l.text); if seat == 2: print("HEARD ", said); check("and whoever looked on hears how they did", said.any(func(x): return "The Flood" in x), said)
	if seat == 0: d.leave(); h.crown(true, true); g.did("hat", 2, 0)
	await secs(1.2); var first: Hero = g.heroes[g.seats.keys().filter(func(p): return g.seats[p].seat == 0)[0]]; check("a halo shows for everybody", first.halo, first.halo); await secs(1.); through = true

## The film for 0.17.0, in two halves that can be made at the same time:  --fun=film3 --half=1 (or 2)
func _ff(s: Stall, long: float, until_ := Callable()) -> void:
	var t := 0.; while t < long and not (until_.is_valid() and until_.call()): s.by_itself(1. / 60.); s.sim.noise.clear(); t += 1. / 60.
func _watch_(long: float, until_ := Callable()) -> void:
	var t := 0.; while t < long and not (until_.is_valid() and until_.call()): hold(); await get_tree().process_frame; t += get_process_delta_time()
func _film3() -> void:
	var d := dea(); var u := d.upper; clear(); g.hud._lines.clear(); g.hud._banner_age = 99.; g.hud._clue_age = 99.; d._told = {"in": true, "watch": true, "upper": true, "kitchen": true}; g.arena.thursday._told = {steps = true, lights = true, bell = true}; d.set_meta("bot", true); u.best = {}; u._light(); var one: bool = str(Net.args.get("half", "1")) == "1"
	if one:
		put(F(-73., 62., .05), 0.); hold(); Look.use("J"); await secs(1.); print("FILM begins ", Engine.get_frames_drawn()); await cam(F(-75.6, 71.6, 1.9), F(-77.9, 78.5, 2.3), F(-77.9, 82.4, 2.), F(-78.2, 92., 2.1), 5.6, 68.)
		stand("plate"); await secs(.2); d.use(h); var p: Plate = d.on; await _watch_(9.); d.leave()
		stand("wheels"); await secs(.2); d.use(h); var w: Wheels = d.on; await _watch_(4.2); w.sim.made = maxi(w.sim.made, 11); _ff(w, 4.); await _watch_(7.); d.leave()
		stand("fish"); await secs(.2); d.use(h); var f: Fishers = d.on; await _watch_(5., func(): return f.sim.how == "landed" and f.sim.choice > .8)
		for i in 6:
			_ff(f, 60., func(): return f.sim.how == "fight" and f.sim.bait == 3); if f.sim.how == "fight": break
			f.fresh()
		if f.sim.on >= 0: f.sim.fish[f.sim.on].y = .62
		await _watch_(13., func(): return f.sim.landed[3] > 0); await _watch_(2.)
	else:
		stand("babel"); await secs(.6); d.use(h); await secs(.5); print("FILM begins ", Engine.get_frames_drawn()); var b: Babel = d.on; await _watch_(4.5)
		for goal in [[11, 5.5], [21, 60.]]:
			while b.sim.blocks.size() < goal[0]: b.sim.by_itself(.97, 1. / 60.); b.sim.noise.clear(); if b.sim.over(): b.fresh()
			b._high = b.sim.blocks.size() * Babel.Sim.HIGH; await _watch_(goal[1], func(): return b.sim.how == "over")
		d.leave(); stand("flood1"); await secs(.2); d.use(h); var r := u.race; await _watch_(4.2); r.t0 -= 3.; await _watch_(5.); r.t0 -= 10.; r.lanes[1].p += .3; r.lanes[2].p += .2; r.lanes[3].p += .12; await _watch_(5.); r.t0 -= 4.; r.lanes[1].p += .2; r.lanes[3].p += .1; await _watch_(9., func(): return r.closed); await _watch_(2.2); d.leave()
		for i in 5: u.best[Upper.ROWS[i]] = 9000 + i * 111
		u._light(); stand("roll"); await secs(.3); d.use(h); await _watch_(2.2); d.on.hit(); await _watch_(.8); d.leave(); g.yaw += PI; h.look = g.yaw; h.yaw = g.yaw; await _watch_(2.4)
	print("FILM ends ", Engine.get_frames_drawn()); through = true

## Whether the dots stay where they are when one walks past:  --fun=dots --dir=...   Points on a wall and a floor are looked up in pictures taken from places a little apart.
func _dots() -> void:
	clear(); g.monsters.clear(); g.hud.visible = false; h.visible = false; var shots := [["wall", F(-84., 66., 1.7), F(-78., 78.4, 2.), 60., "J"], ["yard", Vector3(9., 3., 12.), Vector3(-6., .5, -4.), 66., "A"], ["street", T(-49., 64.4, -3.4), T(-68., 63., -2.6), 66., "T"]]
	for way_ in [0, 1]:
		Look.picture.set_shader_parameter("stuck", 2 if way_ else 0); var name_ := "stuck" if way_ else "screen"
		for q in shots: Look.picture.set_shader_parameter("stuck", way_); await inn(q[1], q[2], "%s_%s" % [q[0], name_], q[3], q[4])
	Look.picture.set_shader_parameter("stuck", 2); for q in shots: await inn(q[1], q[2], "%s_x" % q[0], q[3], q[4])
	for q in shots: Look.picture.set_shader_parameter("stuck", 1); for i in 3: await inn(q[1] + (q[2] - q[1]).cross(Vector3.UP).normalized() * .11 * i + (q[2] - q[1]).normalized() * .5 * i, q[2] + (q[2] - q[1]).cross(Vector3.UP).normalized() * .11 * i, "%s_step%d" % [q[0], i], q[3], q[4])
	# the same points of the floor, seen from places a little apart: does each keep the dot it had?
	for how in [3, 2]:
		Look.picture.set_shader_parameter("stuck", how); var seen := []
		for q in [Vector2(0, 0), Vector2(.05, 0), Vector2(.23, .1), Vector2(.4, .6)]:
			var eye_ := F(-73. + q.x, 57. + q.y, 1.6); var goal := F(-76.5 + q.x, 57. + q.y, 0.); var name_ := "floor_%d_%d" % [how, seen.size()]; await inn(eye_, goal, name_, 60.); var im := Image.load_from_file(str(Net.args.dir) + "/" + name_ + ".png"); var size_ := Vector2(im.get_size()); var B := Basis.looking_at(goal - eye_, Vector3.UP); var deep := size_.y * .5 / tan(deg_to_rad(30.)); var row := []
			for i in 3000: var p := F(-76.2 + fposmod(i * .61803, 1.) * 1.6, 56.3 + fposmod(i * .4142, 1.) * 1.4, 0.); var v := B.inverse() * (p - eye_); var at := size_ / 2. + Vector2(v.x, -v.y) / -v.z * deep; row.append(im.get_pixelv(Vector2i(at).clamp(Vector2i.ZERO, im.get_size() - Vector2i.ONE)).get_luminance())
			seen.append(row)
		var out := []
		for j in [1, 2, 3]:
			var a: Array = seen[0]; var b: Array = seen[j]; var ma: float = a.reduce(func(x, y): return x + y, 0.) / a.size(); var mb: float = b.reduce(func(x, y): return x + y, 0.) / b.size(); var ab := 0.; var aa := 0.; var bb := 0.
			for i in a.size(): ab += (a[i] - ma) * (b[i] - mb); aa += (a[i] - ma) ** 2; bb += (b[i] - mb) ** 2
			out.append(snappedf(ab / sqrt(maxf(1e-9, aa * bb)), .01))
		print("UNDER       %s: how alike the dots on the floor are after 5 cm, 25 cm, 70 cm: %s" % ["on the screen" if how == 3 else "on the things", out])
		if how == 2: check("the dots stay where they are", out[0] > .6 and out[1] > .5, out)
	Look.picture.set_shader_parameter("stuck", 1); through = true

# The Choir Loft --------------------------------------------------------------------------------------------------------------------------------
func lof() -> Loft: return dea().loft
## The room and each instrument as it's played, in pictures:  --fun=loft --dir=...
func _loft() -> void:
	clear(); g.hud._lines.clear(); var d := dea(); d._told = {"in": true, "upper": true, "loft": true, "kitchen": true}; put(F(-68., 82.5, .06), 0.); hold(); await secs(1.)
	for q in {a_door = [F(-75., 82.9, 2.), F(-69.7, 82.5, 2.2), 66.], b_in = [F(-69., 82.4, 2.1), F(-59., 88., 1.6), 82.], c_back = [F(-58.6, 92.4, 2.4), F(-69., 83., 1.4), 82.]}.values(): await inn(q[0], q[1], "0_%d" % int(absf(q[0].x) * 10.), q[2])
	await inn(T(-60., 70., -2.6), T(-65., 80., -2.), "0_outside", 74., "T"); var l := lof()
	for id in ["hens", "tail", "drums", "line", "hotel", "angel"]:
		stand(id); await secs(.3); d.use(h); await secs(1.); var on: Loft.Instrument = d.on
		match id:
			"hens": for p in [60, 64, 67, 72]: l.play(Loft.HENS, true, p)
			"tail": d.point = Vector2(.4, -.4); on.down("t", Loft.TAIL, 70.)
			"drums": for i in [0, 3, 6]: l.play(Loft.DRUMS, true, i)
			"line": for i in 7: l.play(Loft.LINE, true, on.notes()[i])
		await secs(.12 if id != "angel" else .4); await shot("1_%s" % id); for p in [60, 64, 67, 72]: l.play(Loft.HENS, false, p)
		if id == "angel": l.set_(4, on.first_bar()); await secs(.5); await shot("2_angel_writes"); l.set_(5, 0)
		elif not on.tune().is_empty(): on._begin_lesson(); await until(func(): hold(); return l.beat() > on.lesson + 1.2, 9.); await shot("2_%s_sheet" % id)
		d.leave(); await secs(.2)
	through = true
## Getting in, for people and luggage:  --fun=stairs
func _stairs() -> void:
	clear(); g.monsters.clear(); var d := dea(); put(F(-73., 82.5, .06), 0.); hold(); check("you can walk in from the Upper Room", await run_to(Vector2(-66.6, 82.5), .8, 8.), Town.local(h.position)); await secs(.3); check("it's quiet in there, for once", Sfx._now == "", Sfx._now); check("and out again", await run_to(Vector2(-73., 82.5), .8, 8.)); await secs(.3); check("where the tune goes on", Sfx._now == "tune_upper", Sfx._now)
	for q in [[-69., 80.4], [-58.4, 80.6], [-58.4, 93.], [-68.6, 92.8], [-69.85, 82.5]]: put(F(q[0], q[1], .1)); hold(); await secs(.3); check("the floor holds at %s" % [q], absf(h.position.y - Deacon.D.floor) < .15 and Deacon.room_of(h.position) == 3, [h.position.y, Deacon.room_of(h.position)])
	for c in Loft.D.cabs: stand(c.id); await secs(.2); check("%s is in reach" % c.id, d.near(h) >= 0 and Deacon.D.cabs[d.near(h)].id == c.id)
	for q in [["snapcase", F(-74., 60., .05), F(-64., 88., .05)], ["trunk", F(-80., 70., .05), F(-64., 87., .05)], ["hatbox", F(-74., 60., 2.), F(-64., 86., .05)], ["hatbox", F(-64., 86., 2.), F(-74., 60., .05)], ["snapcase", G(-62., 71.), F(-64., 88., .05)]]:
		put(q[2]); hold(); var r := await chase(q[0], q[1], {hatbox = 5.6}.get(q[0], 3.8), 45.); check("%s finds its way from %s" % [q[0], Town.local(q[1]).round()], r[0] and r[2], r[1])
	through = true
## With real keys and a real mouse:  --fun=music
func _music() -> void:
	clear(); g.monsters.clear(); var d := dea(); var l := lof(); put(F(-64., 86., .06), 0.); hold(); await secs(.5); l.pegs.fill(0)
	stand("hens"); await secs(.3); await tap_(KEY_F); await secs(.6); var hens: Loft.Hens = d.on; var from := l.log_.size(); for k in [KEY_A, KEY_D, KEY_G]: kk(k)
	await secs(.2); check("three keys, three hens: C, E and G", l.sounding(Loft.HENS).map(func(p): return int(p)) == [60, 64, 67], l.sounding(Loft.HENS)); kk(KEY_F); await secs(.1); check("F is a note here, and not the way out", d.playing >= 0 and 65. in l.sounding(Loft.HENS)); for k in [KEY_A, KEY_D, KEY_G, KEY_F]: kk(k, false)
	await secs(.3); check("they stop when they're let go", l.sounding(Loft.HENS).is_empty()); kk(KEY_SPACE); await tap_(KEY_K); await secs(.2); check("the foot holds them", l.sounding(Loft.HENS) == [72.], l.sounding(Loft.HENS)); kk(KEY_SPACE, false); await secs(.2); check("until it's lifted", l.sounding(Loft.HENS).is_empty()); await tap_(KEY_X); await tap_(KEY_W); check("an octave up", l.log_[-2][3] == 73. or l.log_[-1][3] == 73., l.log_[-1]); await tap_(KEY_Z)
	hens._begin_lesson(); hens._begin_lesson(); await tap_(KEY_ENTER); check("Enter brings the hymn sheet", hens.lesson > 0.); var had := d.tickets
	for n in Loft.JOYFUL: await until(func(): hold(); return l.beat() >= hens.lesson + n[0] - .02, 12.); hens.down("x", Loft.HENS, n[1]); hens.up_("x")
	await until(func(): hold(); return hens.lesson < 0., 6.); check("played as it's written, it's worth something", d.tickets >= had + 24, [d.tickets - had, hens.done]); await tap_(KEY_ESCAPE); check("Esc is the way out", d.playing < 0 and not g.paused)
	stand("drums"); await tap_(KEY_F); await secs(.6); from = l.log_.size(); for k in [KEY_A, KEY_S, KEY_K]: await tap_(k)
	check("luggage, struck", l.log_.slice(from).map(func(q): return int(q[3])) == [0, 1, 7], l.log_.slice(from)); await tap_(KEY_ESCAPE)
	stand("line"); await tap_(KEY_F); await secs(.6); var line: Loft.Lines = d.on; await tap_(KEY_5); check("5 is G", line.called() == "G", line.called()); await tap_(KEY_6); check("6 is A minor", line.called() == "Am", line.called()); await slide(-300., 0.); from = l.log_.size(); mouse(MOUSE_BUTTON_LEFT); await secs(.05); for i in 12: await slide(32., 0.)
	mouse(MOUSE_BUTTON_LEFT, false); var rung := l.log_.slice(from).map(func(q): return q[3]); check("drawn across, every string sounds once, from low to high", rung.size() == 12 and range(11).all(func(i): return rung[i] < rung[i + 1]), rung); await tap_(KEY_ESCAPE)
	stand("tail"); await tap_(KEY_F); await secs(.6); var tail: Loft.Tail = d.on; tail.reach = 4; d.slow = 1.; mouse(MOUSE_BUTTON_LEFT); await secs(.2); var p0 := l.sounding(Loft.TAIL); for i in 8: await slide(12., 0.)
	await secs(.2); var p1 := l.sounding(Loft.TAIL); check("one voice that slides", p0.size() == 1 and p1.size() == 1 and p1[0] > p0[0] + 4., [p0, p1]); await click(MOUSE_BUTTON_RIGHT); await secs(.2); check("with frets it's on a note", absf(tail.pitch() - roundf(tail.pitch())) < .01 and l.in_scale(int(tail.pitch())), tail.pitch()); mouse(MOUSE_BUTTON_LEFT, false); await secs(.2); check("and stops", l.sounding(Loft.TAIL).is_empty()); await tap_(KEY_ESCAPE)
	stand("hotel"); await tap_(KEY_F); await secs(.6); await tap_(KEY_RIGHT); await tap_(KEY_UP); await tap_(KEY_SPACE); check("a light goes on", l.pegs.count(1) == 1 and l.pegs[1 * 16 + 1] == 1, l.pegs.find(1)); from = l.log_.size(); await secs(60. / l.bpm() * 8. + .3); check("and sings every time round", l.log_.slice(from).filter(func(q): return q[2] == Loft.HOTEL and q[3] == 62.).size() in [1, 2], l.log_.slice(from).size()); await tap_(KEY_BACKSPACE); check("all out", l.pegs.count(1) == 0); await tap_(KEY_ESCAPE); through = true
## The Washing Line's chords by real keys, and the wheel at the Possum's Tail:  --fun=chords
func _chords() -> void:
	clear(); g.monsters.clear(); var d := dea(); var l := lof(); put(F(-64., 86., .06), 0.); hold(); await secs(.5); l._become(1, 0, Net.now(), "me"); l._become(2, 0, Net.now(), "me"); stand("line"); await tap_(KEY_F); await secs(.6); var n: Loft.Lines = d.on
	var said := func() -> Array:
		var a := []; for p in n.notes(): if not posmod(p, 12) in a: a.append(posmod(p, 12))
		a.sort(); return a
	var with := func(k: Key, m: Array) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = true; e.shift_pressed = KEY_SHIFT in m; e.alt_pressed = KEY_ALT in m; e.ctrl_pressed = KEY_CTRL in m; d.press(e); var u: InputEventKey = e.duplicate(); u.pressed = false; d.press(u)
	for q in [[KEY_1, [], "C", [0, 4, 7]], [KEY_A, [KEY_SHIFT], "Cmaj7", [0, 4, 7, 11]], [KEY_G, [KEY_SHIFT], "G7", [2, 5, 7, 11]], [KEY_G, [KEY_ALT], "G9", [2, 5, 7, 9, 11]], [KEY_G, [KEY_SHIFT, KEY_ALT], "G7♭9", [2, 5, 7, 8, 11]], [KEY_S, [KEY_SHIFT], "Dm7", [0, 2, 5, 9]], [KEY_J, [], "B°", [2, 5, 11]], [KEY_D, [KEY_CTRL], "Em6", [1, 4, 7, 11]], [KEY_A, [KEY_CTRL, KEY_SHIFT], "C7", [0, 4, 7, 10]], [KEY_G, [KEY_CTRL, KEY_SHIFT, KEY_ALT], "G13", [2, 4, 5, 7, 9, 11]],
		[KEY_Q, [], "Cm", [0, 3, 7]], [KEY_W, [], "D♭", [1, 5, 8]], [KEY_E, [], "E♭", [3, 7, 10]], [KEY_R, [], "Fm", [0, 5, 8]], [KEY_T, [], "Gm", [2, 7, 10]], [KEY_Y, [KEY_SHIFT], "A♭maj7", [0, 3, 7, 8]], [KEY_U, [KEY_SHIFT], "B♭7", [2, 5, 8, 10]], [KEY_R, [KEY_CTRL], "Fm6", [0, 2, 5, 8]]]:
		with.call(q[0], q[1]); var a: Array = said.call(); var all_: Array = n.notes(); var rises := range(11).all(func(i): return all_[i + 1] > all_[i]); check("%s is %s" % ["+".join(q[1].map(func(m): return OS.get_keycode_string(m)) + [OS.get_keycode_string(q[0])]), q[2]], n.called() == q[2] and a == q[3] and all_.size() == 12 and rises and all_[0] >= 36 and all_[11] <= 96, [n.called(), a, all_])
	var e := InputEventKey.new(); e.physical_keycode = KEY_F; e.pressed = true; d.press(e); var m := InputEventKey.new(); m.physical_keycode = KEY_SHIFT; m.pressed = true; d.press(m); check("a modifier may come after, while the chord's key is down", n.called() == "Fmaj7", n.called()); e = e.duplicate(); e.pressed = false; d.press(e); m = m.duplicate(); m.pressed = false; d.press(m); check("and lets go without a change once it's up", n.called() == "Fmaj7", n.called())
	l._become(1, 1, Net.now(), "me"); l._become(2, 9, Net.now(), "me"); with.call(KEY_A, []); check("in A minor the first is Am", n.called() == "Am", n.called()); with.call(KEY_Q, []); check("and A is borrowed", n.called() == "A", n.called()); with.call(KEY_T, [KEY_SHIFT]); check("and E7", n.called() == "E7", n.called()); for s_ in Loft.SCALES.size(): l._become(1, s_, Net.now(), "me"); for c in 14: for t_ in 8: n.chord = c; n.top = t_; var all_: Array = n.notes(); if not range(11).all(func(i): return all_[i + 1] > all_[i]) or all_[11] > 98: check("scale %d, chord %d, top %d" % [s_, c, t_], false, all_)
	from_ = l.log_.size(); n.chord = 0; n.top = 2; await tap_(KEY_SPACE); await secs(.6); check("all twelve sound", l.log_.slice(from_).filter(func(q): return q[2] == Loft.LINE).size() == 12, l.log_.slice(from_).size()); await photo_("chords"); await tap_(KEY_ESCAPE); await secs(.4)
	stand("tail"); await tap_(KEY_F); await secs(.6); var tail: Loft.Tail = d.on; tail.reach = 4; d.slow = 1.; d.point = Vector2.ZERO; await slide(20., 0.); var one := d.point.x; for i in 3: await click(MOUSE_BUTTON_WHEEL_DOWN)
	await photo_("wheel"); d.point = Vector2.ZERO; await slide(20., 0.); check("the wheel makes the hand finer", d.point.x > 0. and d.point.x < one * .4, [one, d.point.x]); await tap_(KEY_ESCAPE); await secs(.4); check("only there", d.slow == 1.); stand("tail"); await tap_(KEY_F); await secs(.6); check("and it's as it was left", d.on.reach == 1); d.leave()
	for id in ["hens", "tail", "drums", "line", "hotel", "angel"]: stand(id); d.use(h); await secs(1.1); await photo_("i_" + id); d.leave(); await secs(.3)
	through = true
var from_ := 0
func photo_(n: String) -> void: if Net.args.has("dir"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [Net.args.dir, n])
## What the angel keeps, and what the room is set to:  --fun=tapes
func _tapes() -> void:
	clear(); g.monsters.clear(); var d := dea(); var l := lof(); put(F(-64., 86., .06), 0.); hold(); await secs(.5); l.pegs.fill(0); l._become(3, 6, Net.now(), "me"); stand("angel"); d.use(h); await secs(.5); var a: Loft.Angel = d.on; a.pick = 0; a.change(1); check("the angel waits for a bar", not l.taking.is_empty() and fposmod(l.taking.start, 4.) == 0. and l.taking.start > l.beat() + 2., [l.taking.start, l.beat()]); d.leave(); var start: float = l.taking.start
	for n in [[0., 60], [1.07, 64], [2.04, 67], [3.93, 72]]: await until(func(): hold(); return l.beat() >= start + n[0], 9.); l.play(Loft.HENS, true, n[1]); await secs(.12); l.play(Loft.HENS, false, n[1])
	await until(func(): hold(); return l.beat() >= start + 16.1, 12.); check("what was played is kept", l.tapes.size() == 1 and l.tapes[0].events.filter(func(e): return e.on).size() == 4, l.tapes.size()); var kept: Array = l.tapes[0].events.filter(func(e): return e.on).map(func(e): return snappedf(e.b, .01)); check("and straightened", kept == [0., 1., 2., 4.], kept)
	var from := l.log_.size(); await until(func(): hold(); return l.beat() >= start + 31.9, 12.); var again := l.log_.slice(from).filter(func(q): return q[4] and str(q[1]).begins_with("tape")); var at_ := l.log_.filter(func(q): return q[4] and str(q[1]).begins_with("tape")).map(func(q): return snappedf(l.beat(q[0]) - start - 16., .05)); check("it comes round, in time", at_.size() >= 4 and absf(at_[0]) < .1 and absf(at_[1] - 1.) < .1 and absf(at_[2] - 2.) < .1 and absf(at_[3] - 4.) < .1, at_); check("and nothing hangs", l.sounding(Loft.HENS).is_empty() or again.is_empty())
	l._become(8, 0, Net.now(), "me"); check("or left as it was played", absf(l.tapes[0].events.filter(func(e): return e.on)[1].b - 1.07) < .06, l.tapes[0].events.filter(func(e): return e.on).map(func(e): return snappedf(e.b, .01)))
	var b0 := l.beat(); l._become(3, 0, Net.now(), "me"); check("another speed goes on from the same beat", absf(l.beat() - b0) < .05, l.beat() - b0); l._become(1, 1, Net.now(), "me"); l._become(2, 9, Net.now(), "me"); check("A minor is A B C D E F G", range(8).map(func(i): return l.degree(i)) == [69, 71, 72, 74, 76, 77, 79, 81], range(8).map(func(i): return l.degree(i)))
	var q := l.whole(); check("all of it fits in a letter", q.size() < 16000, q.size()); l._fresh_room(); l.told(q); check("and can be read again", l.root == 9 and l.scale_ == 1 and l.tapes.size() == 1); l.told(var_to_bytes("nonsense")); check("nonsense is not", l.root == 9); l._become(6, 0, Net.now(), "me"); check("wiped", l.tapes.is_empty()); through = true
## Three copies: the first plays, the second plays along, the third comes late:  --fun=band on each
func _band() -> void:
	var d := dea(); var l := lof(); var seat: int = g.seats[Net.id()].seat; l.log_.clear()
	if seat < 2: put(F(-64. + seat, 86., .05), 0.)
	else: put(F(-80., 60., .05), 0.)
	hold(); await secs(1.5); if seat == 0: l.set_(7, 0); l.set_(0, 3 | 2 << 3 | 1 << 7); l.set_(1, 2); l.set_(2, 2)
	await secs(1.)
	if seat == 0: stand("hens"); d.use(h)
	elif seat == 1: stand("tail"); d.use(h)
	await secs(1.2); var times := []
	if seat == 0:
		var t0_ := Net.now() + .3; for i in 24: await until(func(): hold(); return Net.now() >= t0_ + i * .16, 3.); times.append(Net.now()); l.play(Loft.HENS, true, 60 + i % 12); l.play(Loft.HENS, false, 60 + i % 12)
	elif seat == 1:
		await secs(.6); for i in 40: hold(); l.play(Loft.TAIL, true, 60. + i * .3, .7); await secs(.06)
		l.play(Loft.TAIL, false, 72.)
	else: await secs(4.); put(F(-64., 88., .05), 0.)
	await secs(3.); hold()
	if seat > 0:
		var got := l.log_.filter(func(q): return q[2] == Loft.HENS and q[4] and not str(q[1]).begins_with("me")); check("every note has come", got.size() == 24 and range(24).all(func(i): return int(got[i][3]) == 60 + i % 12), got.size()); var off := 0.; for i in range(1, got.size()): off = maxf(off, absf(got[i][0] - got[i - 1][0] - .16))
		print("UNDER       the notes are 160 ms apart; as heard, never more than %.0f ms off that; heard %.0f ms after they were played" % [off * 1000., l.lag.values()[0] * 1000. if l.lag.size() else -1.]); check("in the player's own time", off < .04, off)
	if seat != 1: var slid := l.log_.filter(func(q): return q[2] == Loft.TAIL and q[4]); check("the tail slides for the others too", slid.size() > 30 and l.sounding(Loft.TAIL).is_empty(), slid.size())
	check("the hotel and the key are the same for all, also for who came late", l.pegs.count(1) == 1 and l.pegs[3 * 16 + 2] == 1 and l.key_name() == "D Dorian", [l.pegs.count(1), l.key_name()]); print("BEAT %.2f at %.2f" % [l.beat(100000.), l.bpm()]); if d.playing >= 0: d.leave()
	await secs(1.5); through = true

## The film for 0.18.0: the dots, and then the whole band, one after another:  --fun=film4 --dir=...
func _film4() -> void:
	clear(); g.hud._lines.clear(); g.hud._banner_age = 99.; g.hud._clue_age = 99.; var d := dea(); var l := lof(); d._told = {"in": true, "watch": true, "upper": true, "kitchen": true, "loft": true}; g.arena.thursday._told = {steps = true, lights = true, bell = true}; Sfx.sound = .85; put(F(-73., 58., .05), 0.); hold(); await secs(1.); Look.use("J"); print("FILM begins ", Engine.get_frames_drawn())
	await cam(F(-79.6, 66.2, 1.9), F(-83., 61., .8), F(-81.4, 63., 1.35), F(-83., 60.6, .8), 6., 58.); put(F(-73., 82.5, .05), 0.); hold(); await secs(.2); await cam(F(-74.4, 82.8, 1.9), F(-69., 82.5, 2.), F(-67.6, 84.4, 2.), F(-60., 89.4, 1.4), 5., 70.)
	l._become(3, 3, Net.now(), "me"); l.pegs.fill(0); stand("hotel"); d.use(h); await secs(.9)
	for q in [[0, 0], [2, 2], [4, 4], [6, 2], [8, 3], [10, 5], [12, 4], [14, 1]]: (d.on as Loft.Hotel).at_ = Vector2i(q[0], q[1]); l._become(0, q[1] | q[0] << 3 | 1 << 7, Net.now(), "me"); await secs(.34)
	await secs(1.4); d.leave(); var s0 := ceilf(l.beat() / 8.) * 8.; var on := func(b: float) -> void: await until(func(): hold(); return l.beat() >= s0 + b, 20.)
	stand("drums"); d.use(h); var kit := []; for bar_ in 4: for q in [[0, 0], [.5, 2], [1, 1], [1.5, 2], [2, 0], [2.5, 0], [2.75, 2], [3, 1], [3.5, 3 if bar_ < 3 else 6]]: kit.append([q[0] + bar_ * 4., q[1]])
	l.taking = {start = s0, who = "me", raw = [], events = []}; for q in kit: await on.call(q[0]); l.play(Loft.DRUMS, true, q[1], .85)
	await on.call(15.7); d.leave(); stand("line"); d.use(h); var line: Loft.Lines = d.on; l.taking = {}; if l.tapes.is_empty(): l.tapes.append({start = s0, who = "me", raw = kit.map(func(q): return {b = q[0], inst = Loft.DRUMS, on = true, pitch = float(q[1]), vel = .85, from = "me"}), events = [], done = true}); l.tapes[0].events = l._smooth(l.tapes[0].raw)
	var strum := []; for i in 8: await on.call(16.9 if i == 0 else 16. + i * 2.); line.chord = [0, 3, 4, 0, 5, 3, 4, 0][i]; for k in 12: d.point.x = lerpf(-1., 1., k / 11.) * (1. if i % 2 == 0 else -1.); var n: int = line.notes()[k if i % 2 == 0 else 11 - k]; l.play(Loft.LINE, true, n, .7); strum.append({b = 2. * i + k * .035, inst = Loft.LINE, on = true, pitch = float(n), vel = .55, from = "me"}); await secs(.02)
	await on.call(31.7); d.leave(); stand("hens"); d.use(h); l.tapes.append({start = s0 + 16., who = "me", raw = strum, events = strum, done = true}); var hens: Loft.Hens = d.on; hens.oct = 1; await secs(.7); hens.lesson = s0 + 36.; hens.sheet = hens.tune().map(func(n): return {b = float(n[0]), pitch = float(n[1]), long = float(n[2]), got = 0., over = false})
	for n in Loft.JOYFUL: await on.call(36. + n[0]); hens.down("a", Loft.HENS, n[1]); await on.call(36. + n[0] + n[2] * .82); hens.up_("a")
	await on.call(61.6); d.leave(); stand("tail"); d.use(h); var tail: Loft.Tail = d.on; await secs(.6); var t := 0.; tail.down("t", Loft.TAIL, 66.); var line_ := [[64, 67.], [66, 72.], [68, 69.], [69.5, 71.], [71, 67.], [73, 64.], [74.5, 62.], [76, 60.], [79, 60.]]; var k := 0
	while l.beat() < s0 + 79.:
		hold(); var b := l.beat() - s0; while k < line_.size() - 1 and b >= line_[k + 1][0]: k += 1
		d.point = Vector2(lerpf(d.point.x, (line_[k][1] - 66.) / 18., .16), -.35 + .1 * sin(b * 3.)); await get_tree().process_frame
	held_off(tail); await secs(.3); d.leave(); await cam(F(-59.6, 92.6, 2.5), F(-65., 84.6, 1.3), F(-61.6, 91.4, 2.1), F(-65.4, 85., 1.4), 4.5, 74.); print("FILM ends ", Engine.get_frames_drawn()); through = true
func held_off(on: Loft.Tail) -> void: on.press(_mouse_up(), false, -1)
func _mouse_up() -> InputEventMouseButton: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; return e
## The possum's voice trembles on a note that is held, and its jaw with it:  --fun=tremble
func _tremble() -> void:
	clear(); g.monsters.clear(); var d := dea(); var l := lof(); put(F(-64., 86., .06), 0.); hold(); await secs(.5); stand("tail"); d.use(h); await secs(.8); var tail: Loft.Tail = d.on; var jaw: Node3D = tail._parts.Jaw_; d.point = Vector2(.5, 0.); var home: Basis = (jaw.get_meta("home") as Transform3D).basis.inverse(); var wide := func() -> float: return (jaw.basis * home).orthonormalized().get_rotation_quaternion().get_angle()
	var take := func(long: float, each: Callable) -> Array:
		var out := []; var t := 0.; while t < long: each.call(t); await get_tree().process_frame; t += get_process_delta_time(); var q := l.voices.filter(func(v): return v.inst == Loft.TAIL and v.held); if not q.is_empty(): out.append([t, 12. * log(q[0].p.pitch_scale) / log(2.) + q[0].base, wide.call(), q[0].turn, q[0].vib])
		return out
	var none := func(_t: float) -> void: hold()
	tail.down("t", Loft.TAIL, tail.pitch(), .8); var a: Array = await take.call(2.8, none); var of := func(rows: Array, k: int) -> Array: return rows.map(func(r): return r[k])
	var first := a.filter(func(r): return r[0] < .28); var late := a.filter(func(r): return r[0] > 1.5); var p: Array = of.call(late, 1); var mid := 0.; for x in p: mid += x / p.size()
	check("it begins as a plain note", absf(of.call(first, 1).max() - 75.) < .03 and absf(of.call(first, 1).min() - 75.) < .03, [of.call(first, 1).min(), of.call(first, 1).max()]); check("held, it goes a good third of a semitone either way", p.max() - 75. > .3 and p.max() - 75. < .42 and 75. - p.min() > .3 and 75. - p.min() < .42, [p.min(), p.max()]); check("round the note itself", absf(mid - 75.) < .05, mid)
	var rate: float = (late[-1][3] - late[0][3]) / TAU / (late[-1][0] - late[0][0]); check("between five and six times a second", rate > 5. and rate < 6., rate)
	var j: Array = of.call(late, 2); var jm := 0.; for x in j: jm += x / j.size()
	var both := 0.; var pp := 0.; var jj := 0.; for r in late: both += (r[1] - mid) * (r[2] - jm); pp += (r[1] - mid) ** 2.; jj += (r[2] - jm) ** 2.
	check("the jaw goes with it", both / sqrt(pp * jj) > .8, both / sqrt(pp * jj)); check("so that one sees it", rad_to_deg(j.max() - j.min()) > 10., rad_to_deg(j.max() - j.min())); check("and never through its own face", j.min() > .05 and j.max() < .7, [j.min(), j.max()])
	for up in [true, false]: await until(func(): hold(); var q := l.voices.filter(func(v): return v.inst == Loft.TAIL and v.held); return not q.is_empty() and (sin(q[0].turn) > .93) == up and (sin(q[0].turn) < -.93) != up, 1.); await photo_("jaw_%s" % ("wide" if up else "narrow"))
	var slid: Array = await take.call(.9, func(t: float) -> void: hold(); d.point.x = .5 - t * .8); check("sliding, it doesn't", slid[-1][4] < .05, slid[-1][4]); a = await take.call(1.6, none); check("and does again where it stops", a[-1][4] > .9, a[-1][4])
	tail.held_.erase("t"); l.play(Loft.TAIL, false, tail.now_); await secs(.6); check("the mouth is shut when it's done", wide.call() < .01 and l.sounding(Loft.TAIL).is_empty(), wide.call())
	l._do("somebody", Loft.TAIL, true, 70., .8); await secs(1.6); var o: Dictionary = l.voices.filter(func(v): return v.key.begins_with("somebody"))[0]; check("others are heard so too", o.vib > .9, o.vib); l._do("somebody", Loft.TAIL, false, 70., 0.); await secs(.3); d.leave(); through = true
