extends "res://tools/under.gd"
## The hill with the grotto, and its candles:  -- --lab --solo --shrine=views|round|rules|bags|end [--dir=...]
var through := false
func _init() -> void: key = "shrine"
func shot(name_: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [Net.args.dir, name_])
func l(x: float, y: float, z: float) -> Vector3: return Arena.hill_world(Vector2(x, y), z)
func from(eye: Vector3, at_: Vector3, name_: String, fov := 62.) -> void:
	var c := Camera3D.new(); c.fov = fov; c.far = 400; c.cull_mask = g.camera.cull_mask; g.add_child(c); c.look_at_from_position(eye, at_); var q := MeshInstance3D.new(); q.mesh = QuadMesh.new(); q.material_override = Look.picture; q.extra_cull_margin = 16384.; q.position.z = -1.; c.add_child(q); c.make_current(); g.hud.visible = false
	await secs(.25); await shot(name_); c.queue_free(); g.camera.make_current(); g.hud.visible = true
## The two photographs again, and a few more.
func _views() -> void:
	clear(); h.position = Vector3(0, 5, 0)
	await from(l(14.6, -.5, 1.25), l(24., -.5, 3.1), "a_way_up", 74.); await from(l(18.6, .1, 2.6), l(23.4, -.05, 3.), "b_grotto", 52.); await from(l(20.9, -.2, 2.9), l(24.6, -.1, 2.9), "c_near", 60.); await from(l(22.3, .5, 3.2), l(24.6, .1, 3.1), "d_statue", 50.)
	await from(l(21.6, .0, 3.9), l(24.7, .02, 3.95), "i_saint", 24.); await from(l(21.8, .9, 2.6), l(24.1, .97, 2.55), "j_mary", 27.); await from(l(21.8, -.9, 2.5), l(24.1, -1.02, 2.4), "k_little", 24.)
	await from(l(19., -7., 5.), l(23., 0, 2.4), "e_left"); await from(l(18., 8., 4.), l(23., 0, 2.4), "f_right"); await from(l(3., 0, 6.4), l(23., 0, 2.), "g_yard"); await from(l(34., 6., 9.), l(20., 0, 1.), "h_behind")
	through = true
func still() -> void: g._queue = [{at = 1e9, kind = "snapcase"}]; g._tag_at = 1e12
func fight() -> void:
	g.hud.table.put_back(); g.ready_up(true); await until(func(): return g.phase == g.FIGHT, 5.); await secs(.2); h = g.me(); still(); clear(); g.monsters.clear(); g.hud._banner_age = 99.; g.hud._clue_age = 99.
func climb() -> void: put(l(16.2, 0, .05), Shrine.towards()); h._safe = 1e9; h.move = Vector2(0, -1); await until(func(): return Arena.hill_local(h.position).x > 22.05, 6.); h.move = Vector2.ZERO; await secs(.25)
func pray() -> void: put(l(22.2, .2, Arena.hill.floor + .05), Shrine.towards()); await secs(.15); g.arena.shrine.use(h)
## Kneeling and the candle, seen as whoever plays it sees them.
func _round() -> void:
	clear(); g.monsters.clear(); put(l(15.4, -.4, .05), Shrine.towards()); g.pitch = -.05; await secs(.4); await shot("0_foot"); h.move = Vector2(0, -1); var i := 0
	while Arena.hill_local(h.position).x < 21.9 and i < 12: await secs(.28); i += 1; if i in [2, 4]: await shot("1_up%d" % i)
	h.move = Vector2.ZERO; await secs(.4); await shot("2_there"); g.arena.shrine.use(h); await secs(.7); await shot("3_kneels"); await secs(.75)
	for k in 9: await secs(.13 if k < 6 else .4); await shot("4_lit%d" % k)
	await secs(1.4); await shot("5_after"); g.yaw = Shrine.towards() + PI; h.look = g.yaw; h.yaw = g.yaw; g.pitch = -.12; await secs(.3); await shot("6_back"); through = true
func _rules() -> void:
	var H: Dictionary = Arena.hill; DirAccess.remove_absolute(ProjectSettings.globalize_path(Shrine._path())); check("nothing is kept to begin with", g.candle.is_empty() and g.candles == 3 and Shrine.read_back().is_empty())
	# the ground
	await climb(); check("you can walk up to it", g.arena.shrine.near(h) and absf(h.position.y - H.floor) < .1, h.position.y); h.move = Vector2(0, -1); await secs(.8); h.move = Vector2.ZERO; check("but not through what stands in it", Arena.hill_local(h.position).x < 24.2, Arena.hill_local(h.position))
	for q in [[24.4, 0.], [23.2, 1.9], [23.2, -2.], [25.5, .3]]: put(l(q[0], q[1], 8.)); await secs(1.6); check("nobody can stand on the roof (%.1f %.1f)" % q, h.position.y < 2.7, h.position)
	for q in [[20., 3.6], [20., -3.6], [26.6, 0.], [23.5, 3.2]]: put(l(q[0], q[1], 3.)); await secs(.7); var z: float = h.position.y; check("the grass holds (%.1f %.1f)" % q, z > .8 and absf(z - Arena.height(0, h.position)) < .2 and Arena.zone_under(h.position, .5) == 0, "%.2f, %.2f" % [z, Arena.height(0, h.position)])
	put(l(20., 5.6, 2.)); await secs(.5); check("and stops where it stops", h.position.y < 0., h.position.y)
	# getting up again
	h.hp = 30.; await pray(); check("you kneel", h.kneel >= 0. and h.is_on_floor()); await secs(.6); h.move = Vector2(1, 0); await secs(.2); h.move = Vector2.ZERO; check("and walking off is getting up", h.kneel < 0.); await secs(1.4); check("and nothing burns", g.candle.is_empty())
	await pray(); await secs(.6); h._safe = 0.; h.hurt(3., h.position + Vector3(2, 0, 0), null, null); await secs(.1); check("so is being hit", h.kneel < 0. and g.candles == 3); h.hp = 30.
	# the first candle
	g.pack.gold = 77; g.pack.stitches = 3; var bag: String = str(g.pack.things); g.round_number = 4; await secs(.6); await pray(); await secs(1.8); check("it burns", g.candle.get("round", 0) == 4 and g.candles == 2 and g.arena.shrine._flames[0].visible and g.arena.shrine._lantern_lit.visible, g.candle); check("and mends you a little", h.hp > 60., h.hp); check("it's written down", Shrine.read_back().get("round", 0) == 4 and Shrine.read_back().pack.gold == 77)
	await secs(2.4); check("then you're up again", h.kneel < 0.); await pray(); await secs(1.8); check("one is enough for a round", g.candles == 2 and h.kneel < 0.); h._safe = 0.; put(Vector3(0, -8., 24.)); await secs(.5); check("whoever falls off comes back to it", h.position.distance_to(Shrine.top_step()) < 1.5, h.position)
	# a life gone, and then the last
	h.hp = 1.; h._safe = 0.; h.hurt(50., Vector3.ZERO, null, null); await until(func(): return g.phase == g.PAY, 3.); check("a life is a life", g.lives == 2 and g.round_number == 4); await until(func(): return g.phase == g.PACK, 8.); g.round_number = 6; g.pack.things.clear(); g.pack.gold = 200; await fight(); check("rounds begin at its foot", h.position.distance_to(Shrine.foot(0)) < 2.5, h.position)
	g.lives = 1; h._safe = 0.; h.hurt(500., Vector3.ZERO, null, null); await until(func(): return g.phase == g.OVER, 3.); await secs(.3); var ids: Array = g.hud.menu.items.map(func(i): return i.id); check("the last one gone, there's a way back", ids == ["to_candle", "again", "leave"], ids); if Net.args.has("dir"): await secs(1.2); await shot("over")
	g.hud.menu._act("to_candle"); await secs(.4); check("the round it was lit in, with three lives", g.phase == g.PACK and g.round_number == 4 and g.lives == 3 and g.candles == 2, [g.phase, g.round_number, g.lives]); check("and the bag as it was", str(g.pack.things) == bag and g.pack.gold == 77 and g.pack.stitches == 3, [g.pack.gold, g.pack.things.size()])
	# the second is another
	await fight(); g.round_number = 5; await pray(); await secs(1.8); check("a later one takes its place", g.candle.round == 5 and g.candles == 1 and g.arena.shrine._flames[1].visible and not g.arena.shrine._flames[0].visible); g.lives = 1; h._safe = 0.; h.hurt(500., Vector3.ZERO, null, null); await until(func(): return g.phase == g.OVER, 3.)
	g.hud.menu._act("again"); await secs(.4); check("or from the beginning", g.round_number == 1 and g.candle.is_empty() and g.candles == 3 and g.pack.gold == 12 and not g.arena.shrine._lantern_lit.visible, [g.round_number, g.pack.gold])
	# on another day
	Net.leave(""); await secs(.6); ids = g.hud.menu.items.map(func(i): return i.id); check("it's on the menu", "candle_page" in ids, ids); if Net.args.has("dir"): await secs(1.5); await shot("menu")
	g.hud.menu._act("candle_page"); await secs(.3); ids = g.hud.menu.items.map(func(i): return i.id); check("alone or with friends", ids == ["on_alone", "on_open", "on_shut", "back"], ids); if Net.args.has("dir"): await secs(.8); await shot("menu2")
	g.hud.menu._act("on_alone"); await until(func(): return g.phase == g.PACK, 4.); await secs(.3); check("and takes you back", g.round_number == 5 and g.lives == 3 and g.pack.gold == 77 and str(g.pack.things) == bag and g.candles == 1, [g.round_number, g.pack.gold, g.candles]); await fight(); check("with the candle burning", g.arena.shrine._flames[1].visible and h.position.distance_to(Shrine.foot(0)) < 2.5)
	Net.leave(""); await secs(.4); g.hud.menu._act("solo"); await until(func(): return g.phase == g.PACK, 4.); check("a new game is a new game", g.round_number == 1 and g.candle.is_empty() and g.pack.gold == 12); check("and what was kept is still kept", Shrine.read_back().get("round", 0) == 5)
	# ten rounds done
	await fight(); g.round_number = 9; await pray(); await secs(1.8); g.round_number = 10; g._set_act(3); g._finish(true); await secs(.4); check("once it's over nothing is kept", g.phase == g.OVER and Shrine.read_back().is_empty()); ids = g.hud.menu.items.map(func(i): return i.id); check("nor offered", ids == ["again", "leave"], ids)
	through = true
## What the luggage makes of the hill.
func _bags() -> void:
	var t := 0.; clear(); g.monsters.clear(); var reached := func(m: Monster, d: float) -> bool: h._safe = 1e9; h.hp = h.top_hp; return m.position.distance_to(h.position) < d
	for q in [["snapcase", Vector3(-12., 0, 8.), 2.2], ["snapcase", Vector3(3., 0, -16.), 2.2], ["trunk", Vector3(9., 0, 3.), 3.4], ["duffel", Vector3(0., 0, 12.), 9.5], ["hatbox", Vector3(-6., 3., -6.), 5.2]]:
		put(l(22.2, 0., Arena.hill.floor + .05), Shrine.towards()); var m := foe(q[0], q[1]); var low := 9.; var lost := false; t = 0.
		while t < 26. and not reached.call(m, q[2]): await get_tree().physics_frame; t += get_physics_process_delta_time(); lost = lost or Arena.lost(m.position)
		check("%s finds the way up" % q[0], t < 26. and not lost, "%.0f s, at %s" % [t, Arena.hill_local(m.position).snapped(Vector2.ONE * .1)]); var side := 1 if q[0] == "duffel" else -1
		if q[0] == "snapcase": put(Vector3(-13., .05, 3. * side)); t = await until(func(): return reached.call(m, 2.4), 24.); check("and down again", t < 24., "%.0f s, at %s" % [t, m.position.snapped(Vector3.ONE * .1)])
		if q[0] == "trunk": var inside_ := 0; for i in 400: h._safe = 1e9; h.hp = h.top_hp; await get_tree().physics_frame; var a := Arena.hill_local(m.position); inside_ += int(a.x > 23.1 and a.x < 25.7 and (absf(a.y) > 1.6 and absf(a.y) < 2.2) and m.position.y < 4.)
		m.queue_free(); g.monsters.clear(); await secs(.1)
	# a crowd, for a while: nothing goes over the edge by itself, or into the walls
	put(l(21., 1.5, 1.4)); var all_ := []; for i in 9: all_.append(foe(["snapcase", "purse", "hamper"][i % 3], Arena.hill_world(Vector2(17., (i - 4) * .8), .3)))
	var out := 0; var walls := 0; for i in 60 * 14:
		h._safe = 1e9; h.hp = h.top_hp; h.move = Vector2(sin(i * .02), cos(i * .013)); await get_tree().physics_frame; if Arena.hill_local(h.position).x < 17.4 or h.position.y < .3 or i % 400 == 399: put(l(21., [1.5, -2., 0.][i % 3], 1.6))
		for m in all_: if is_instance_valid(m): out += int(m.position.y < -1.); var a := Arena.hill_local(m.position); walls += int(a.x > 23.2 and a.x < 25.6 and absf(a.y) > 1.7 and absf(a.y) < 2.2 and m.position.y < 4.5 and m.state == Monster.CHASE)
	check("nothing falls off by itself", out < 30, out); check("nor walks into the stones", walls < 30, walls); through = true
## Three copies: a guest lights it, everybody loses, the host goes back; then the host is gone, and the next one goes back too.  --shrine=three on each, with --shelf=a, b and c
func _three() -> void:
	var seat: int = g.seats[Net.id()].seat; var mine: int = 40 + 10 * seat; g.pack.gold = mine; g.pack.stitches = seat; g.round_number = 3; h._safe = 1e9; put(l(21., -2.2 + seat * 1.4, 1.5)); h._safe = 1e9; await secs(1.)
	if seat == 2: h._safe = 0.; h._lose(9999.); print("UNDER ok    down, to be got up again")
	await secs(.8); if seat == 1: await pray(); h._safe = 1e9
	await until(func(): return not g.candle.is_empty(), 6.); check("it burns for everybody", g.candle.get("round", 0) == 3 and g.candles == 2 and g.arena.shrine._flames[0].visible, g.candle); await secs(.6); check("everybody is up", g.heroes.values().all(func(o): return not o.down)); if seat == 1: check("and the others see who kneels", true)
	else: check("the others see who kneels", g.heroes.values().any(func(o): return o != h and o.kneel >= 0.))
	for go in 2:
		await secs(1.4); g.pack.gold = 999; g.pack.things.clear(); if Net.is_host(): g.lives = 1; g.round_number = 7
		await secs(.4); h._safe = 0.; h._lose(9999.); await until(func(): return g.phase == g.OVER, 8.); check("all is lost", g.phase == g.OVER); await secs(.8); if Net.is_host(): g.hud.menu._act("to_candle")
		await until(func(): return g.phase == g.PACK, 6.); await secs(.3); check("back to it, each with their own", g.round_number == 3 and g.lives == 3 and g.pack.gold == mine and g.pack.stitches == seat and g.pack.things.size() == 2 and g.candles == 2, [g.round_number, g.lives, g.pack.gold, g.candles])
		g.hud.table.put_back(); g.ready_up(true); await until(func(): return g.phase == g.FIGHT, 6.); h = g.me(); await secs(.3); still(); check("at its foot", h.position.distance_to(Shrine.foot(h.seat)) < 2.6, h.position); h._safe = 1e9; await secs(.8)
		if go == 0: if seat == 0: print("UNDER ok    and now the host is gone"); print("UNDER three ALL GOOD" if bad == 0 else "UNDER three FAILED"); OS.kill(OS.get_process_id())
		if go == 0: await until(func(): h._safe = 1e9; return g.waiting, 12.); await until(func(): h._safe = 1e9; return not g.waiting, 25.); h = g.me(); await secs(.8); still(); check("somebody goes on, and it still burns", g.candle.get("round", 0) == 3 and g.arena.shrine._lantern_lit.visible, [Net.is_host(), g.candle])
	await secs(1.); through = true
## And the day after: the host with --goon, a guest who was there, and one who wasn't.
func _later() -> void:
	var seat: int = g.seats[Net.id()].seat; check("the round it was", g.round_number == 3 and g.lives == 3 and g.candle.get("round", 0) == 3 and g.candles == 2, [g.round_number, g.candle]); var knew: bool = Net.args.shelf != "z"
	check("their own bag" if knew else "what the others have earned by now", g.pack.gold == (Net.args.gold_ as String).to_int() if knew else g.pack.gold == 12 + 22, g.pack.gold); await secs(1.5); through = true
## The same in every scheme, with and without a candle; and what it costs to draw.
func _colours() -> void:
	clear(); g.monsters.clear(); h.position = Vector3(0, 5, 0); var vp := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true)
	for q in [["A", 1, 1], ["B", 3, 1], ["C", 5, 1], ["E", 10, 3]]:
		g.round_number = q[1]; g.act = q[2]; g.candle = {}; g.candles = 3; g.arena.shrine.show_candle(); await secs(.7); await from(l(17.6, .3, 2.7), l(23.4, -.1, 2.9), "%s_1" % q[0], 58.); g.candle = {run = 1, round = q[1], act = q[2], left = 2, slot = 0, wood_done = false}; g.candles = 2; g.arena.shrine.show_candle(); await secs(1.2); await from(l(20.6, .3, 3.), l(24., -.1, 2.9), "%s_2" % q[0], 58.); if q[0] == "A": await secs(3.); await from(l(22.9, .4, 3.3), l(24.6, .1, 3.), "A_3", 50.); await from(l(22.4, .1, 3.7), l(24.6, .05, 3.8), "A_4", 34.)
	g.round_number = 1; g.act = 1
	for q in [["towards it", Shrine.towards()], ["away from it", Shrine.towards() + PI]]:
		put(l(17., 0, .2), q[1]); g.pitch = -.1; await secs(.6); var c := 0.; var u_ := 0.; for i in 60: await get_tree().process_frame; c += RenderingServer.viewport_get_measured_render_time_cpu(vp); u_ += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		print("UNDER ok    looking %s: %.2f ms of the processor, %.2f ms of the graphics card, %d things drawn, %d thousand corners" % [q[0], c / 60., u_ / 60., RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	through = true
## The way up and the candle, for a film:  --write-movie x/f.png --fixed-fps 30 --steady
func _film() -> void:
	clear(); g.monsters.clear(); g.round_number = 6; g._clear(); put(l(9.8, 1.2, .05), Shrine.towards()); g.pitch = -.16; h._safe = 1e9; g.hud._clue_age = 99.; print("FILM begins ", Engine.get_frames_drawn())
	var to := Shrine.towards(); h.move = Vector2(0, -1); var t := 0.; var lean := .34
	while Arena.hill_local(h.position).x < 21.9 and t < 7.: await get_tree().process_frame; var d := get_process_delta_time(); t += d; h._safe = 1e9; var q := Arena.hill_local(h.position); lean = lerpf(lean, clampf(q.y * .22, -.4, .4), 1. - exp(-d * 3.)); g.yaw = to + lean; g.pitch = lerpf(g.pitch, -.08, 1. - exp(-d * 1.5))
	h.move = Vector2.ZERO; await secs(.5); g.arena.shrine.use(h); await secs(6.6); print("FILM ends ", Engine.get_frames_drawn()); through = true
