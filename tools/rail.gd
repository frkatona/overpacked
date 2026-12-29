extends "res://tools/town.gd"
## The high line and its stations:  -- --lab --solo --rail=above|... [--dir=...]
func _init() -> void: key = "rail"
func _above() -> void:
	clear(); Look.picture.set_shader_parameter("murk", 400.); g.arena.thursday.set_process(false)
	for q in [["a_top", Vector3(0., 170., 20.), Vector3(0., 0., 19.9), 60.], ["b_south", Vector3(0., 60., 130.), Vector3(0., 0., 20.), 60.], ["c_north", Vector3(10., 45., -110.), Vector3(0., 0., 0.), 60.], ["d_east", Vector3(120., 50., 20.), Vector3(0., 0., 20.), 60.], ["e_west", Vector3(-120., 50., 30.), Vector3(-10., 0., 30.), 60.], ["f_yard", Vector3(26., 22., 26.), Vector3(0., 4., 0.), 60.]]:
		await from(q[1], q[2], q[0], q[3])
	through = true
func _near() -> void:
	clear(); for q in [["a_top", Vector3(0., 44., .1), Vector3(0., 0., 0.), 50.], ["b_n", Vector3(1., 3., -4.), Vector3(0., 1., -16.), 70.], ["c_e", Vector3(4., 3., .5), Vector3(14., 1., 0.), 70.], ["d_from_s", Vector3(-2., 4., 17.), Vector3(0., 8., -8.), 70.]]: await from(q[1], q[2], q[0], q[3])
	through = true
func _track() -> void:
	# As arithmetic: no jumps, no kinks, and a place on the train stays that place
	var most := 0.; var kink := 0.; var off := 0.; var was := Train.frame(Train.START + 2.); var x := Train.START + 2.; Train.side = 0.
	while x < Train.limit() - 1.: x += .5; var f := Train.frame(x); most = maxf(most, absf(f.origin.distance_to(was.origin) - .5)); kink = maxf(kink, f.basis.z.angle_to(was.basis.z)); was = f
	check("the line has no gaps", most < .03, most); check("nor kinks", kink < .03, kink)
	var a := Train.frame(Train.limit()); var b := Train.frame(Train.START); check("its end is its beginning", a.origin.distance_to(b.origin) < .05 and a.basis.z.angle_to(b.basis.z) < .01, a.origin - b.origin); a = Train.frame(Train.limit() - 28.); b = Train.frame(Train.START - 28.); check("for the last car as well", a.origin.distance_to(b.origin) < .05, a.origin - b.origin)
	for xx in [-60., 6.6, 71.4, 180., 250., 300., 380., 440., 486., 600., 700.]:
		Train.piece = {gone = false, t = 0., x = xx, v = 0., to = 0., a = 0., why = "stand"}; for q in [Vector3(0, 1, .2), Vector3(1., .76, 2.), Vector3(-.5, 3.62, 14.), Vector3(.8, 3.62, 27.)]: off = maxf(off, Train.local(Train.world(q, 1.), 1.).distance_to(q))
	check("a place on it is a place on it", off < .001, off)
	print("LINE the week: ", Train.stops().map(func(q): return "%s %.1f (%.1f to %.1f)" % [q.name, q.x, q.lo, q.hi])); through = true
func away() -> void: Train.piece = {gone = false, t = Net.now(), x = -110., v = 0., to = 0., a = 0., why = "stand"}
func train(x: float, v := 20.) -> void: Train.before = {}; Train.side = 0.; Train.piece = {gone = false, t = Net.now(), x = x, v = v, to = v, a = 0., why = "go1"}
func _views() -> void:
	clear(); var only: String = Net.args.get("only", ""); var tr: Train = g.arena.train; h.position = Vector3(5, 0, 9)
	var all_ := {a_from_yard = [Vector3(-.6, 2.4, 17.6), Vector3(0., 9., -8.), 76., 395.], b_from_top = [Vector3(-34., 24., 30.), Vector3(0., 9., -6.), 62., 385.], c_sunday = [T(9., -3., 16.4), T(-6., -4., 15.6), 72., 380.], d_sunday_south = [T(-4., 14., 17.), T(0., -4., 14.5), 66., 380.], e_monday = [T(5.6, -73., -4.4), T(.6, -58., -4.8), 74., 71.4], f_monday_out = [T(-1.4, -50., -4.4), T(3., -70., -4.6), 70., 20.],
		g_portal = [T(8., -100., -2.), T(-1.4, -84., -5.), 62., 112.], h_climb = [T(-52., -84., 16.), T(-76., -60., 3.), 66., 290.], i_saturday = [T(67.2, 55.4, 11.4), T(60., 44., 9.8), 72., 486.], j_saturday_far = [T(34., 30., 4.), T(66., 46., 6.), 60., 486.], k_friday = [T(80., 88., 10.), T(64., 99., 6.6), 62., 535.], l_wednesday = [T(29.6, 58., -3.4), T(66., 49., 7.), 66., 505.], m_arch = [T(24., 14., 5.), T(0., -7., 9.), 70., 392.], n_all = [T(100., 100., 60.), T(0., 0., 0.), 60., 420.], o_lift = [T(3., 7., 2.2), T(10., 0., 5.), 74., 380.], p_trunk = [T(-9.6, -.6, 2.), T(-17., -.6, 1.4), 66., 380.]}
	for n in all_:
		if only != "" and not n.left(1) in only: continue
		train(all_[n][3], 0.); Train.piece.why = "stand"; await secs(.1); Train.seen = Net.now(); g.set_process(false); tr.set_process(true); await from(all_[n][0], all_[n][1], n, all_[n][2])
	through = true
func now_() -> Vector3: return Train.state(Train.felt)
func on(q: Vector3) -> void: h.aboard = true; h._local = q; h.position = Train.world(q, Train.felt); h.velocity = Vector3.ZERO; h._faced = INF; h.move = Vector2.ZERO
## The whole week in one go, standing in the cab: where it stops, and whether one stays where one is.
func _ride() -> void:
	var fine := h.position; train(-12., 12.); Train.piece.why = "go1"; await get_tree().physics_frame; on(Vector3(.3, Train.FLOOR + .02, 2.2)); var seen_ := []; var moved := 0.; var t := 0.; var last := ""; var most := 0.; var yaw0 := h.yaw; var turned := 0.; var was: float = h.yaw; var fell := false; var low := INF; var high := -INF
	while t < 150. and not (seen_.size() >= 5 and seen_[-1] == "tue"):
		hold(); await get_tree().physics_frame; t += get_physics_process_delta_time(); var s := now_(); low = minf(low, h.position.y); high = maxf(high, h.position.y); turned += angle_difference(was, h.yaw); was = h.yaw
		if not h.aboard and not fell: fell = true; print("UNDER      off at %.1f, %s" % [s.x, h.position])
		var q := Train.stop_at(s.x); if s.y < .02 and q and q.id != last: last = q.id; seen_.append(q.id); most = maxf(most, absf(s.x - q.x)); print("UNDER      %s after %.1f s, %.2f off the mark" % [q.name, t, s.x - q.x])
		if h.aboard: moved = maxf(moved, Vector2(h._local.x - .3, h._local.z - 2.2).length())
	check("it calls at every day in turn", seen_ in [["tue", "mon", "sun", "sat", "wed", "tue"], ["mon", "sun", "sat", "wed", "tue"]], seen_); check("on the mark", most < .3, most); check("you stay on it all the way", not fell and h.aboard); check("and more or less where you stood", moved < 1.6, moved)
	check("you've been down to -6 and up to 14", low < -6. and high > 14., [low, high]); check("and turned right round with it", absf(absf(turned) - 0.) < .6, turned); through = true
## The roof, where the bends pull at you.
func _roof() -> void:
	for x in [120., 150., 330., 420.]:
		train(x, 18.); await get_tree().physics_frame; on(Vector3(0., Train.ROOF + .05, 14.)); var t := 0.; var far := 0.
		while t < 3.: hold(); await get_tree().physics_frame; t += get_physics_process_delta_time(); far = maxf(far, absf(h._local.x))
		check("you can stand on the roof from %d on" % x, h.aboard, [h._local, far])
func _days() -> void:
	for id in ["MON", "SUN", "SAT"]: var z := Line.zone(id); put(Line.centre(z) + Vector3(0, .6, 0)); hold(); await secs(.5); check("%s holds" % id, Arena.zone_under(h.position, .5) == z and absf(h.position.y - Line.top(z)) < .06, h.position)
	put(T(57., 46.3, Line.top(Line.zone("SAT")) + .4)); hold(); await secs(.5); check("so does the end of the pier", Arena.zone_under(h.position, .5) == Line.zone("SAT"))
	# the lift
	await until(func(): return Arena.mover_at(Arena.data.movers.size() - 1, Net.now()).y < .2, 20.); put(T(9.6, .02, .5)); hold(); var t := await until(func(): hold(); return h.position.y > 14.6, 20.); check("the lift goes up to Sunday", h.position.y > 14.6, "%.1f s, %.2f" % [t, h.position.y])
	h.look = atan2(-Arena.under_world(Vector2(0, -1), 0.).x, -Arena.under_world(Vector2(0, -1), 0.).z); h.move = Vector2(0, -1); t = await until(func(): hold(); return Arena.zone_under(h.position, .4) == Line.zone("SUN") and Arena.under_local(h.position).y < -2.2, 3.); h.move = Vector2.ZERO; check("and lets you off there", t < 3., Arena.under_local(h.position))
	put(T(4.6, -1.7, 15.)); h.look = atan2(-Arena.under_world(Vector2(0, 1), 0.).x, -Arena.under_world(Vector2(0, 1), 0.).z); h.move = Vector2(0, -1); h._safe = 1e9; t = await until(func(): return h.position.y < 6., 4.); h.move = Vector2.ZERO; await secs(1.2); check("there's a gap in the railing, and the yard under it", h.position.y > -.2 and h.position.y < 6.5 and h._side == 0, h.position)
	# the trunks
	for q in [["over", Line.zone("SUN")], ["sunday", 0], ["monday", Line.zone("SAT")], ["saturday", Line.zone("MON")]]:
		var i := -1; for k in Arena.data.doors.size(): if Arena.data.doors[k].name == q[0]: i = k
		var d: Dictionary = Doors.all[i]; put(d.foot + d.out * 1.5 + Vector3.UP * .1, atan2(d.out.x, d.out.z)); hold(); h.move = Vector2(0, -1); t = await until(func(): hold(); return h.position.distance_to(d.foot) > 9., 3.); h.move = Vector2.ZERO; await secs(.5); check("through the trunk %s" % q[0], Arena.zone_under(h.position, .6) == q[1], [h.position, Arena.zone_under(h.position, .6)])
	# what there is to do
	var gold: int = g.pack.gold; put(Line.thing("clock") + Arena.under_world(Vector2(-.8, 0), .1)); hold(); await secs(.3); check("the clock is in reach", g.arena.line.at(h) == "clock", h.position); g.arena.line.use(h); await secs(.1); g.arena.line.use(h); check("it pays, once", g.pack.gold == gold + Line.PAY, g.pack.gold - gold)
	put(Line.thing("bell") + Arena.under_world(Vector2(0, -.6), .1)); hold(); await secs(.3); check("the bell too", g.arena.line.at(h) == "bell"); var m := foe("snapcase", Vector3(9., .05, 9.)); await secs(.3); g.arena.line.use(h); await secs(.3); check("it stops them", m.state == Monster.STUN, m.state); check("and wants a rest", Line.rung()); clear(); g.monsters.clear()
	put(Line.thing("rod") + Vector3.UP * .1); hold(); await secs(.3); check("and the rod", g.arena.line.at(h) == "rod"); var got := 0; for i in 5: g.arena.line.use(h); await until(func(): hold(); return g.arena.line._cast.is_empty() or Net.clock() > g.arena.line._cast.bite + .2, 9.); g.arena.line.use(h); got = 0; for v in g.arena.line._caught.values(): got += v
	check("something bites", got == 5, got); through = true
## Flagging it down up there, and what that does to the points.
func _calls() -> void:
	for id in ["sun", "sat", "mon"]:
		Train.sets.points = 1 if id != "mon" else 0; train(20. if id == "sun" else 60. if id == "sat" else -20.); Train.side = 0.; put(Line.post(id) + Arena.under_world(Vector2(.4 if id != "mon" else .9, .5), .1)); hold(); await secs(.3); check("the flag for %s is in reach" % id, g.arena.line.at(h) == id, [h.position, Line.post(id)]); g.arena.line.use(h); await secs(.2); check("it's out", Train.sets["call_" + id] == 1); if id != "mon": await until(func(): hold(); return not Train.sets.points, 3.); check("and the points have gone over", Train.sets.points == 0)
		var x: float = Train.stops().filter(func(q): return q.id == id)[0].x; var t := await until(func(): hold(); return now_().y < .02 and absf(now_().x - x) < .4, 60.); check("it stops for %s" % id, t < 60., "%.1f s, %s" % [t, now_()]); t = await until(func(): hold(); return now_().y > 1., 20.); check("waits, and goes", t > 6. and t < 14. and Train.sets["call_" + id] == 0, t)
	Train.sets.points = 1; train(-10.); await secs(1.); var least := INF; var t := await until(func(): hold(); return now_().x < -90., 12.); check("the short way is still the short way", t < 6., t); Train.sets.points = 0; train(-10.); t = await until(func(): return now_().x < -90., 60.); check("and the long way takes its time", t > 24., t); through = true
func _bags() -> void:
	for q in [["snapcase", Vector3(6., .05, 6.), "SUN"], ["trunk", Vector3(6., .05, 6.), "SUN"], ["wardrobe", Vector3(6., .05, 6.), "SUN"], ["snapcase", T(4., 3., -6.1), "MON"], ["hamper", T(4., 3., -6.1), "MON"], ["snapcase", T(4., -.6, -6.1), "SAT"], ["wardrobe", G(29., 66.), "SAT"], ["hatbox", Vector3(6., 2., 6.), "SUN"], ["hatbox", T(4., 3., -4.), "MON"]]:
		clear(); g.monsters.clear(); var z := Line.zone(q[2]); var c := Line.centre(z); if q[2] == "MON": c = Line.nearest(z, c + Arena.under_world(Vector2(-2., 3.), 0.), 1.)
		put(c + Vector3.UP * .1); hold(); if not Net.args.has("only") or q[0].left(2) + q[2] in Net.args.only.split(","):
			var m := foe(q[0], q[1]); var t := 0.; var lost := false; while t < 75. and not (Arena.zone_under(m.position, 1.) == z or m.flies() and m.position.distance_to(h.position) < 6.): hold(); m.target = h; await get_tree().physics_frame; t += get_physics_process_delta_time(); lost = lost or m.position.y < -9.
			check("%s gets to %s" % [q[0], q[2]], t < 75. and not lost, "%.0f s, at %s in %d" % [t, m.position, Arena.zone_under(m.position, .6)])
	clear(); g.monsters.clear(); put(Vector3(8., .1, 8.)); hold(); var n := foe("snapcase", Line.centre(Line.zone("SUN"))); var t := 0.; while t < 20. and Arena.zone_under(n.position, .6) != 0: hold(); n.target = h; await get_tree().physics_frame; t += get_physics_process_delta_time()
	check("and down again", t < 20., [t, n.position]); through = true
## As somebody sees it who plays.
func _look() -> void:
	clear(); g.hud._lines.clear(); var north := atan2(-Arena.under_world(Vector2(0, -1), 0.).x, -Arena.under_world(Vector2(0, -1), 0.).z)
	put(Vector3(-1., .1, 15.6), .1); g.pitch = .12; train(372., 0.); hold(); await secs(.5); await shot("a_yard"); put(T(9.6, 5.4, .1), north); g.pitch = .1; hold(); await secs(.4); await shot("b_lift")
	put(T(-9., -3.4, 14.8), north - PI / 2.); g.pitch = -.12; hold(); await secs(.5); await shot("c_sunday"); put(T(-6.8, -2.3, 14.8), north - 2.4); hold(); await secs(.4); await shot("d_bell"); put(T(55.4, 46.2, 9.4), north + PI / 2.); g.pitch = -.2; hold(); await secs(.4); g.arena.line.use(h); await secs(1.6); await shot("e_rod")
	for q in [[200., "f_climb", 0., -.1], [268., "g_turn", .5, -.12], [330., "h_onto_arch", 0., -.1], [430., "i_east", -.4, -.14], [525., "j_friday", -.9, -.06], [560., "k_down", 0., -.12], [640., "l_round", .7, -.1]]:
		train(q[0], 19.); Train.piece.why = "go1easy"; await get_tree().physics_frame; on(Vector3(.1, Train.FLOOR + .02, 2.6)); var w := Train.heading(h.position, Train.felt); g.yaw = atan2(-w.x, -w.z) + q[2]; h.look = g.yaw; h.yaw = g.yaw; g.pitch = q[3]; hold(); await secs(.5); await shot(q[1])
	train(300., 18.); Train.piece.why = "go1easy"; await get_tree().physics_frame; on(Vector3(0., Train.ROOF + .05, 14.)); var w2 := Train.heading(h.position, Train.felt); g.yaw = atan2(-w2.x, -w2.z); h.look = g.yaw; h.yaw = g.yaw; g.pitch = -.16; hold(); await secs(1.2); await shot("m_roof"); put(T(4., -66., -6.1), north + PI); g.pitch = -.06; train(71.4, 0.); hold(); await secs(.5); await shot("n_monday"); through = true
## Half of the film for 0.15.0, with --write-movie, --steady and --dir
func _film() -> void:
	clear(); g.hud._lines.clear(); g.hud._banner_age = 99.; g.hud._clue_age = 99.; print("FILM begins ", Engine.get_frames_drawn()); put(Vector3(9., .05, 9.)); hold()
	train(338., 17.); Train.piece.why = "go1easy"; await cam(Vector3(-30., 21., 27.), Vector3(-3., 9., -6.), Vector3(-15., 15., 24.), Vector3(4., 11., -6.), 4.6, 62.)
	train(214., 19.); Train.piece.why = "go1easy"; await get_tree().physics_frame; await cam(T(-60., -92., 13.), T(-77., -98., 2.), T(-63., -66., 13.), T(-77., -48., 6.), 3.2, 66.)
	train(300., 18.); Train.piece.why = "go1easy"; await get_tree().physics_frame; on(Vector3(.1, Train.FLOOR + .02, 2.6)); var w := Train.heading(h.position, Train.felt); g.yaw = atan2(-w.x, -w.z) - .35; h.look = g.yaw; h.yaw = g.yaw; g.pitch = -.2; hold(); var t := 0.
	while t < 4.6: hold(); await get_tree().process_frame; var dt := get_process_delta_time(); t += dt; g.yaw += dt * .16; h.look = g.yaw
	put(T(-6.6, -2.5, 14.8), atan2(-T(-2.6, .6, 0.).x + T(0, 0, 0.).x, -T(-2.6, .6, 0.).z + T(0, 0, 0.).z)); g.pitch = -.1; hold(); for q in [Vector3(-9., .05, 9.), Vector3(7., .05, 7.)]: foe("snapcase", q)
	await secs(.7); g.arena.line.use(h); await secs(2.4); clear(); g.monsters.clear(); g.hud._lines.clear()
	train(462., 13.); Train.piece.to = 0.; Train.piece.a = -3.6; await cam(T(56., 60., 11.6), T(66., 46., 9.8), T(59., 57., 11.), T(66., 49., 9.8), 2.8, 66.)
	train(505., 19.); Train.piece.why = "go1easy"; await get_tree().physics_frame; on(Vector3(.1, Train.FLOOR + .02, 2.6)); w = Train.heading(h.position, Train.felt); g.yaw = atan2(-w.x, -w.z) - 1.; h.look = g.yaw; h.yaw = g.yaw; g.pitch = -.06; t = 0.; while t < 3.: hold(); await get_tree().process_frame; t += get_process_delta_time()
	print("FILM ends ", Engine.get_frames_drawn()); through = true
## The same with the real key.
func _keys() -> void:
	clear(); g.monsters.clear(); var f := func(down: bool) -> void: var e := InputEventKey.new(); e.physical_keycode = KEY_F; e.keycode = KEY_F; e.pressed = down; Input.parse_input_event(e)
	for q in [["bell", Vector2(0, -.6), func(): return Line.rung()], ["clock", Vector2(-.8, 0), func(): return g.arena.line._paid == g.round_number], ["rod", Vector2.ZERO, func(): return not g.arena.line._cast.is_empty()]]:
		put(Line.thing(q[0]) + Arena.under_world(q[1], .1)); hold(); await secs(.4); f.call(true); await secs(.1); f.call(false); await secs(.3); check("F at the %s" % q[0], q[2].call())
	for id in ["mon", "sun", "sat"]: put(Line.post(id) + Arena.under_world(Vector2(.4 if id != "mon" else .9, .5), .1)); hold(); await secs(.4); f.call(true); await secs(.1); f.call(false); await secs(.3); check("F at the post on %s" % id, Train.sets["call_" + id] == 1)
	train(66., 0.); Train.piece.why = "stand"; await get_tree().physics_frame; on(Vector3(-.1, Train.FLOOR + .02, 1.5)); hold(); var w := Train.heading(h.position, Train.felt); g.yaw = atan2(-w.x, -w.z); h.look = g.yaw; await secs(.2); f.call(true); await secs(.1); f.call(false); await secs(.3); check("and F takes the handle", h.driving()); through = true
