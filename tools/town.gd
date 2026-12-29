extends "res://tools/under.gd"
## Wednesday: the street, the houses and the farm:  -- --lab --solo --town=views|ground|climb|bags|streets|line|doors|round [--dir=...]
var through := false
func _init() -> void: key = "town"
func shot(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [Net.args.dir, n])
func T(u: float, w: float, y: float) -> Vector3: return Town.world(Vector2(u, w), y)
func G(u: float, w: float, up := .05) -> Vector3: return Town.at(Vector2(u, w)) + Vector3.UP * up
func from(eye: Vector3, at_: Vector3, name_: String, fov := 62.) -> void:
	var c := Camera3D.new(); c.fov = fov; c.far = 400; c.cull_mask = g.camera.cull_mask; g.add_child(c); c.look_at_from_position(eye, at_); var q := MeshInstance3D.new(); q.mesh = QuadMesh.new(); q.material_override = Look.picture; q.extra_cull_margin = 16384.; q.position.z = -1.; c.add_child(q); var old: Camera3D = g.camera; g.camera.position = eye; c.make_current(); g.hud.visible = false
	g.set_process(false); old.position = eye; await secs(.3); await shot(name_); c.queue_free(); old.make_current(); g.set_process(true); g.hud.visible = true
## The six photographs again, and what's round them.
func _views() -> void:
	clear(); h.position = T(4., 54., -6.); var only: String = Net.args.get("only", "")
	var all_ := {a_green = [T(27., 77.2, -3.5), T(38.6, 78.6, -2.), 60.], b_green_far = [T(21.5, 78., -3.4), T(38.6, 78.2, -2.4), 66.], c_red_far = [T(24.4, 59., -3.4), T(39., 58.6, -3.), 78.], d_red = [T(29., 56.4, -3.7), T(39., 56.6, -3.3), 72.], e_bins = [T(33.6, 77.6, -4.3), T(12., 74., 1.6), 58.], f_bins_near = [T(30., 82., -4.6), T(13., 76.6, .2), 62.],
		g_door = [T(36.2, 78.3, -3.7), T(39.7, 79.2, -3.9), 62.], h_red_door = [T(35.6, 57.2, -3.9), T(41., 56.5, -3.7), 60.], i_street = [T(29.6, 92., -2.6), T(30., 60., -4.), 66.], j_street_back = [T(29.8, 47., -2.8), T(29., 80., -3.6), 66.], k_halt = [T(-6., 61., -3.6), T(8., 70., -3.), 70.], l_yard = [Vector3(2., 8., 2.), T(20., 70., 0.), 62.], m_above = [T(48., 40., 26.), T(24., 72., -5.), 62.],
		n_above2 = [T(-6., 98., 20.), T(24., 70., -5.), 62.], o_catwalk = [T(20.5, 70., 6.5), T(13., 74.6, 3.2), 66.], p_belt = [T(25., 54., -2.6), T(18.6, 60., -3.4), 62.], q_trestle = [T(6., 14., 3.4), T(27., 44., -4.), 62.], r_barn = [T(26., 83.5, -2.8), T(12., 91., -3.4), 66.], s_roof = [T(33., 88., 5.), T(42., 76., -1.), 62.], t_behind = [T(56., 78., 4.), T(38., 70., -2.), 70.], u_top = [T(17.6, 52.6, 7.4), T(12.8, 58.6, 4.), 62.]}
	for n in all_: if only == "" or n.left(1) in only: await from(all_[n][0], all_[n][1], n, all_[n][2])
	through = true
func trunk(n: String) -> Dictionary:
	for i in Arena.data.doors.size(): if Arena.data.doors[i].name == n: return Doors.all[i]
	return {}
func still() -> void: g._queue = [{at = 1e9, kind = "snapcase"}]; g._tag_at = 1e12
func hold() -> void: h._safe = 1e9; h.hp = h.top_hp
## Runs to a place, as a player would steer.
func run_to(to: Vector2, near_: float, most: float, jumps := false) -> bool:
	var t := 0.; while t < most:
		hold(); var l := Town.local(h.position); if l.distance_to(to) < near_: h.move = Vector2.ZERO; return true
		var d := Town.way(to - l); g.yaw = atan2(-d.x, -d.z); h.look = g.yaw; h.move = Vector2(0, -1); h.jump_down = true; if jumps and h.is_on_wall() and fmod(t, .4) < .02: h.jump_now = true
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	h.move = Vector2.ZERO; return false
func _ground() -> void:
	var off := []; var n := 0; for u in range(1, 54, 3): for w in range(46, 95, 3):
		var p := G(u, w, .4); if not Town.clear(p, .5): continue
		put(p); await secs(.22); n += 1; var y := h.position.y; if absf(y - Town.height(Arena.zone_under(h.position, .5), h.position)) > .13 or Arena.zone_under(h.position, .5) < 0: off.append([u, w, snappedf(y - Town.ground(Vector2(u, w)), .01), Arena.zone_under(h.position, .5) - Arena.TOWN])
	check("the ground is where the luggage thinks it is (%d places)" % n, off.size() <= 2, off)
	# what can be stood on
	for i in Town.data.decks.size():
		var d: Dictionary = Town.data.decks[i]; var z: int = Arena.TOWN + 1 + i; var c := Town.centre(z); put(c + Vector3.UP * .5); await secs(.3); var got := Arena.zone_under(h.position, .5); check("%s holds" % d.name, h.position.distance_to(c) < 1.1 and (got == z or d.name in ["C", "belt"]) and absf(h.position.y - Town.height(got, h.position)) < .16, [snappedf(h.position.y - Town.height(z, h.position), .01), got - z])
	# walls
	for q in [[36.5, 75.9, 1, 0, "the garage door"], [36.4, 82., 1, 0, "the green wall"], [38., 62., 1, 0, "the red wall"], [20.4, 79.6, -1, 0, "the great bin"], [15., 90.6, -1, 0, "the barn"], [27.2, 92., 0, 1, "the end of the street"]]:
		put(G(q[0], q[1])); hold(); var way_ := Town.way(Vector2(q[2], q[3])); g.yaw = atan2(-way_.x, -way_.z); h.look = g.yaw; h.move = Vector2(0, -1); await secs(1.1); h.move = Vector2.ZERO; var l := Town.local(h.position); check("nobody walks through %s" % q[4], (l - Vector2(q[0], q[1])).dot(Vector2(q[2], q[3])) < 2.9, l.snapped(Vector2.ONE * .1))
	put(G(19.4, 86.8)); check("but through the hoops", await run_to(Vector2(19.4, 94.), .8, 3.), Town.local(h.position)); put(G(2., 60.) + Vector3.UP * .1); hold(); check("up from the halt to the street", await run_to(Vector2(8., 52.), 1.5, 4.) and await run_to(Vector2(29., 53.), 1., 6.), Town.local(h.position))
	put(G(40.2, 58.9)); put(G(35.5, 56.5)); check("and up the steps to the red door", await run_to(Vector2(40.1, 56.5), .5, 3.), [Town.local(h.position), h.position.y])
	put(G(2., 60.)); hold(); g.yaw = atan2(-Town.way(Vector2(0, -1)).x, 0.); h._safe = 0.; h.position = T(25., 97., -5.); h._side = 1; h.velocity = Vector3.ZERO; await secs(1.6); check("whoever falls off the edge is put back in the street", h.position.distance_to(Town.foot(h.seat)) < 2., Town.local(h.position)); through = true
func _climb() -> void:
	for n in ["A", "B", "C"]:   # up the stairs, all the way round
		var d: Dictionary = Town.data.decks[Town._named["s" + n]]; put(Town.at(Town._step(d, -.08)) + Vector3.UP * .1); hold(); var t := 0.; var top: float = d.y1
		while t < 9. and h.position.y < top - .15:
			hold(); var l := Town.local(h.position); var f := clampf(Town._wound(d, l).x + .07, -.04, 1.); var to := Town._step(d, f); var v := Town.way(to - l); g.yaw = atan2(-v.x, -v.z); h.look = g.yaw; h.move = Vector2(0, -1); await get_tree().physics_frame; t += get_physics_process_delta_time()
		h.move = Vector2.ZERO; check("up the stairs of %s" % n, h.position.y > top - .2, "%.1f s, %.1f of %.1f" % [t, h.position.y, top]); check("and on to its roof", await run_to(Vector2(d.u, d.w), 1.2 if n != "C" else 2.6, 3., true), snappedf(h.position.y - top, .1))
	put(Town.centre(Town.zone("AB")) + Vector3.UP * .1); check("across from the one to the other", await run_to(Vector2(12.8, 69.6), .8, 2.5) and h.position.y > 2.5, h.position.y); put(Town.centre(Town.zone("AB")) + Vector3.UP * .1); check("and the other way", await run_to(Vector2(13.4, 78.), .8, 2.5) and h.position.y > 3.4, h.position.y)
	var b: Dictionary = Town.data.decks[Town._named.belt]; put(Town.at(Vector2(b.a[0], b.a[1] - .6)) + Vector3.UP * .1); h.move = Vector2.ZERO; var fw := Town.way(Vector2(0, 1)); g.yaw = atan2(-fw.x, -fw.z); h.look = g.yaw; h.move = Vector2(0, -1); await secs(.25); h.move = Vector2.ZERO; var t2 := await until(func(): hold(); return h.position.y > b.b[2] - .2, 9.); check("the belt carries you up by itself", h.position.y > b.b[2] - .25, "%.1f s" % t2)
	var i := 2; var m: Dictionary = Arena.data.movers[i]; await until(func(): return absf(Arena.mover_at(i, Net.now()).y - m.a[1]) < .02, 14.); put(Arena.mover_at(i, Net.now()) + Vector3.UP * .1); var rode := [0]; t2 = await until(func(): hold(); rode[0] += int(h.riding == i); return h.position.y > m.b[1] - .1, 14.); check("the hoist takes you to the way across", h.position.y > 3.4 and rode[0] > 60, "%.1f s, %.1f" % [t2, h.position.y]); check("and lets you off there", await run_to(Vector2(14.7, 73.4), .7, 2.5) and h.position.y > 2.7, [Town.local(h.position), h.position.y])
	var p: Dictionary = Arena.data.pads[-1]; put(Vector3(p.x, p.y + 1.6, p.z)); hold(); await until(func(): return h.velocity.y > 9., 2.); check("the trampoline throws you over the roofs", h.velocity.y > 9., h.velocity.y); var tall := [h.position.y]; var side := Town.way(Vector2(-.05, 1)); g.yaw = atan2(-side.x, -side.z); h.look = g.yaw; h.jump_down = true; await secs(.35); h.move = Vector2(0, -1); await until(func(): tall[0] = maxf(tall[0], h.position.y); return h.velocity.y < 0. and h.is_on_floor(), 3.); h.move = Vector2.ZERO
	check("on to the garage", Arena.zone_under(h.position, .4) in [Town.zone("g1"), Town.zone("g2")] and tall[0] > .2, [tall, Town.local(h.position)]); check("and from there on to the house", await run_to(Vector2(44.4, 80.5), .8, 3., true) and Arena.zone_under(h.position, .4) == Town.zone("g2"), [Town.local(h.position), h.position.y])
	var a := trunk("outlet"); var c := trunk("crow"); put(a.foot + a.out * 1.6 + Vector3.UP * .05, atan2(a.out.x, a.out.z)); hold(); h.move = Vector2(0, -1); await until(func(): return h.position.distance_to(c.foot) < 3., 2.5); h.move = Vector2.ZERO; check("through the trunk at the end of the street, on to the third bin", h.position.distance_to(c.foot) < 3. and h.position.y > 3., h.position); await secs(.5); check("and one stays up there", h.position.y > 3., h.position.y)
	put(G(36.4, 51.)); hold(); h.jump_down = true; h.jump_now = true; var fw2 := Town.way(Vector2(1, 0)); g.yaw = atan2(-fw2.x, -fw2.z); h.look = g.yaw; h.move = Vector2(0, -1); await secs(.3); h.jump_now = true; await secs(.9); h.move = Vector2.ZERO; check("you can jump on to the low end of the red roof", Arena.zone_under(h.position, .4) == Town.zone("r1"), h.position.y); check("and walk up it", await run_to(Vector2(43., 53.5), .8, 3.) and h.position.y > -.6, h.position.y); through = true
## Whether something gets to where the knight is, and how long that takes it.
func chase(kind: String, start: Vector3, near_: float, most: float) -> Array:
	var m := foe(kind, start); var t := 0.; var lost := 0; var walls := 0; var stay := h.position
	while t < most:
		hold(); h.move = Vector2.ZERO; if h.position.distance_to(stay) > 2.: put(stay); hold()
		await get_tree().physics_frame; t += get_physics_process_delta_time(); lost += int(Arena.lost(m.position)); walls += int(m.state == Monster.CHASE and not m.flies() and Town.here(m.position) and Arena.zone_under(m.position, .6) == Arena.TOWN and not Town.clear(m.position, m.k.r * .4))
		if m.position.distance_to(h.position) < near_: break
	var out := [t < most, "%.0f s, at %s %.1f%s%s" % [t, Town.local(m.position).snapped(Vector2.ONE * .1), m.position.y, ", fell" if lost > 5 else "", ", %d steps in a wall" % walls if walls > 20 else ""], lost <= 5 and walls <= 20]; m.queue_free(); g.monsters.clear(); await secs(.05); return out
func _streets() -> void:
	for q in [["snapcase", G(38., 76.), G(9., 60.), 2.2], ["snapcase", G(44., 70.5), G(3., 90.), 2.2], ["trunk", G(33., 53.), G(8.5, 71.5), 3.2], ["hamper", G(19., 80.), G(49.6, 66.), 2.6], ["duffel", Town.mouth(4), G(48.2, 77.5), 12.6], ["trunk", G(24., 90.), G(39.4, 56.5), 3.6], ["hatbox", G(10., 54.6) + Vector3.UP * 2.6, G(44., 70.), 5.2], ["snapcase", G(19.4, 87.), G(39.2, 79.2), 2.2]]:
		put(q[2] + Vector3.UP * .05); hold(); var r := await chase(q[0], q[1], q[3], 46.); check("%s finds its way from %s to %s" % [q[0], Town.local(q[1]).round(), Town.local(q[2]).round()], r[0] and r[2], r[1])
	through = true
func _bags() -> void:
	for q in [["snapcase", "g1", G(30., 78.), 2.3], ["snapcase", "g2", G(30., 78.), 2.3], ["trunk", "r1", G(30., 52.), 3.4], ["snapcase", "r2", G(50., 62.), 2.3], ["snapcase", "barn", G(22., 84.), 2.3], ["hamper", "D", G(24., 66.), 2.6], ["snapcase", "A", G(22., 86.), 2.3], ["snapcase", "B", G(22., 66.), 2.3], ["trunk", "C", G(22., 52.), 3.4], ["snapcase", "AB", G(22., 76.), 2.3], ["snapcase", "sA", G(24., 70.), 2.3], ["snapcase", "Ct", G(24., 90.), 2.6]]:
		var z := Town.zone(q[1]); put(Town.centre(z) + Vector3.UP * .1 + (Vector3(.6, 0, -.8) if q[1] == "Ct" else Vector3.ZERO)); await secs(.15); hold(); var r := await chase(q[0], q[2], q[3], 40.); check("%s gets up to %s" % [q[0], q[1]], r[0] and r[2], r[1])
	# and down again
	for q in [["snapcase", "A", 2.3], ["trunk", "g2", 3.4], ["snapcase", "sB", 2.3]]: put(G(30., 62.)); hold(); var r := await chase(q[0], Town.centre(Town.zone(q[1])), q[2], 40.); check("%s comes down from %s" % [q[0], q[1]], r[0] and r[2], r[1])
	through = true
## Between the yard and here.
func _between() -> void:
	put(G(30., 70.)); hold(); var r := await chase("snapcase", Vector3(2.6, .05, 0), 2.3, 50.); check("from the yard over the trestle", r[0] and r[2], r[1]); r = await chase("hatbox", Vector3(0, 6., 6.), 5.2, 50.); check("and by air", r[0], r[1]); r = await chase("trunk", Arena.top_centre(3), 3.4, 60.); check("the large ones too, from a platform", r[0] and r[2], r[1])
	put(Vector3(-8., .3, 3.)); hold(); r = await chase("snapcase", G(38., 76.), 2.4, 60.); check("and back to the yard", r[0], r[1]); r = await chase("hatbox", G(20., 60.) + Vector3.UP * 3., 5.2, 50.); check("by air as well", r[0], r[1])
	put(Arena.under_world(Vector2(3., 0), Arena.u.floor + .1)); hold(); r = await chase("snapcase", G(26., 50.), 2.4, 70.); check("even down into the station", r[0], r[1]); through = true
## The train, with somebody on it, and the flag.
func _line() -> void:
	var post := Town.at(Vector2(Town.data.flag[0], Town.data.flag[1])); put(post + Town.way(Vector2(.7, .3)) + Vector3.UP * .05); hold(); await secs(.2); check("there's a flag to put out", g.arena.town._doorstep(h) == "flag"); await until(func(): var s := Train.state(Train.felt); return s.x == INF or s.x > -30., 40.); g.arena.town.use(h); await secs(.3); check("and it's out", Train.sets.flag == 1)
	if Net.args.has("dir"): await secs(1.); g.yaw = atan2(-Town.way(Vector2(-.6, 1)).x, -Town.way(Vector2(-.6, 1)).z); await shot("flag")
	var t := await until(func(): hold(); var s := Train.state(Train.felt); return s.x != INF and s.y < .05 and s.x < -40., 60.); var s1 := Train.state(Train.felt); check("the train stops for it", s1.y < .05 and absf(s1.x - Train.CALL) < .6, "%.0f s, at %.1f" % [t, s1.x]); await secs(1.2); if Net.args.has("dir"): await shot("stands")
	put(Train.world(Vector3(2.6, Train.FLOOR + .1, 2.1), Train.felt)); hold(); var fw := Town.way(Vector2(-1, 0)); g.yaw = atan2(-fw.x, -fw.z); h.look = g.yaw; h.move = Vector2(0, -1); await until(func(): hold(); return h.aboard and Train.local(h.position, Train.felt).x < .4, 3.); h.move = Vector2.ZERO; check("you can get on", h.aboard, Train.local(h.position, Train.felt))
	t = await until(func(): hold(); var s := Train.state(Train.felt); return s.x > -20. and s.y < .05, 40.); s1 = Train.state(Train.felt); check("and it takes you to Tuesday", h.aboard and absf(s1.x - Train.MARK) < .6, "%.0f s, at %.1f" % [t, s1.x]); check("the flag is in again", Train.sets.flag == 0); Train.sets.points = 1; Train.side = 1.
	t = await until(func(): hold(); var s := Train.state(Train.felt); return s.x < -20. and s.y < .05, 60.); Train.sets.points = 0; s1 = Train.state(Train.felt); check("and round again to Wednesday, since you're on it", h.aboard and absf(s1.x - Train.CALL) < .6, "%.0f s, at %.1f" % [t, s1.x]); await secs(1.)
	fw = -fw; var off := func() -> bool: hold(); var q := Train.local(h.position, Train.felt); var v := Town.way(Vector2(1. if absf(q.z - 2.1) < .5 or q.x > 1.5 else 0., clampf((2.1 - q.z) * 3., -1., 1.))); g.yaw = atan2(-v.x, -v.z); h.look = g.yaw; h.move = Vector2(0, -1); return not h.aboard and Town.local(h.position).x > 1.4
	await until(off, 4.); await secs(.3); h.move = Vector2.ZERO; check("and lets you off", Town.here(h.position) and h.is_on_floor() and h.position.y > -6.4, [Town.local(h.position), h.position.y])
	await until(func(): return Train.state(Train.felt).x == INF or Train.state(Train.felt).x > 60., 40.); var stops := 0; t = 0.; while t < 34.: await get_tree().physics_frame; t += get_physics_process_delta_time(); var s := Train.state(Train.felt); stops += int(s.x != INF and s.y < 1.)
	check("with nobody waiting it goes through both", stops == 0, stops); through = true
## Knocking, the garage, the ring over the drive, and where the luggage comes out.
func _doors() -> void:
	put(G(40.2, 56.5)); await secs(.3); h.hp = 40.; check("you can knock at the red door", g.arena.town._doorstep(h) == "red"); g.arena.town.use(h); await secs(1.1); check("and get a sandwich", h.hp > 60., h.hp); h.hp = 40.; g.arena.town.use(h); await secs(1.1); check("but only one a round", h.hp < 45., h.hp); put(G(39.2, 79.3)); await secs(.3); check("and at the green one", g.arena.town._doorstep(h) == "green"); g.arena.town.use(h); await secs(1.)
	var c := T(Town.data.net[0], Town.data.net[1], Town.data.net[2]); put(G(34.6, 57.)); hold(); var gold: int = g.pack.gold; var m := foe("snapcase", c + Vector3.UP * 1.6); m.vel = Vector3.ZERO; m.go(Monster.FLUNG); await secs(1.2); check("two points", g.pack.gold == gold + 2, g.pack.gold - gold); m.queue_free(); g.monsters.clear()
	for i in Town.data.mouths.size():
		var p := Town.mouth(i); put(p + Town.out_at(p) * 9.); hold(); g.call_up("snapcase", p); var b: Monster = g.monsters.values()[0]; var in_wall := 0; for k in 50: hold(); await get_tree().physics_frame; in_wall += int(not Town.clear(b.position, .2))
		check("luggage comes out of the %s" % Town.data.mouths[i].what, (b.position - p).dot(Town.out_at(p)) > 2. and in_wall < 12, [snappedf((b.position - p).dot(Town.out_at(p)), .1), in_wall]); if i == 0: check("whose door goes up", g.arena.town._open > .9)
		b.queue_free(); g.monsters.clear(); await secs(.1)
	through = true
## Every change of the train's mind, for looking at.
func _trace() -> void:
	Train.sets.flag = 1; var was := ""; var t0 := Net.now(); while Net.now() - t0 < 45.:
		hold(); await get_tree().physics_frame; var s := Train.state(Train.felt); var k := "%s flag %d" % [Train.piece.why, Train.sets.flag]; if k != was: was = k; print("UNDER %.1f x %.1f v %.1f a %.1f  %s" % [Net.now() - t0, s.x, s.y, s.z, k])
	through = true
## Round four, seen as whoever plays it sees it: where it begins, what comes, and that it ends.
func _round() -> void:
	h._safe = 1e9; await until(func(): return false, .2); var now: int = int(Net.args.get("round", 4)); check("round %d begins in the street" % now, Town.here(h.position) and h.position.distance_to(Town.foot(0)) < 3. and g.round_number == now, Town.local(h.position)); check("looking at the houses", absf(angle_difference(g.yaw, Town.facing())) < .2); if Net.args.has("dir"): await secs(1.4); await shot("0_begins")
	g._plan(); var all_: int = g.total; var came := {}; var t := 0.; var i := 0; var away := 0; var born := {}
	while t < 60. and g.phase == g.FIGHT:
		hold(); await get_tree().physics_frame; t += get_physics_process_delta_time()
		for m in g.monsters.values(): if not came.has(m.id): came[m.id] = Town.mouth_at(m.position).what; born[m.id] = t; away += int(not Town.here(m.position))
		for m in g.monsters.values(): if t - born[m.id] > 4.5: m.take(9999., 1)
		i += 1; if Net.args.has("dir") and i in [260, 420, 600]: await shot("1_on%d" % i)
	print("UNDER left: ", g.monsters.values().map(func(m): return [m.kind, m.state, snappedf(m.clock, .1), Town.local(m.position).round(), snappedf(m.position.y, .1)]), " queue ", g._queue.size(), " phase ", g.phase); check("everything comes out here", came.size() >= all_ and away == 0, [came.size(), all_, came.values()]); check("from more than one place", came.values().reduce(func(a, b): return a if b in a else a + [b], []).size() >= 3); check("and the round ends", g.phase == g.PAY and g.won, "%.0f s" % t)
	await until(func(): return g.phase == g.PACK, 8.); var next_ := Town.turn(now + 1); check("the next begins %s" % ["in the yard", "in Wednesday", "in Thursday"][next_], Town.side_at(h.position) == next_ and g.round_number == now + 1 and (next_ == 0 or h.position.distance_to(Town.foot(0, next_)) < 3.), h.position); through = true
## Three copies: a guest puts the flag out, everybody sees the same train stop for it, a guest rides it, and everybody finds their own way.  --town=crew on each, with --round=4 on the host
func _crew() -> void:
	var seat: int = g.seats[Net.id()].seat; hold(); check("everybody begins in the street", Town.here(h.position) and h.position.distance_to(Town.foot(seat)) < 3., Town.local(h.position)); await secs(1.); check("and so do the others", g.heroes.values().all(func(o): return Town.here(o.position)), g.heroes.values().map(func(o): return Town.local(o.position).round()))
	if Net.is_host(): var m := foe("snapcase", G(38., 76.)); m.hp = 1e6; g.call_up("trunk", Town.mouth(2))
	await secs(1.); check("the same luggage", g.monsters.size() == 2 and g.monsters.values().all(func(m): return Town.here(m.position)), g.monsters.values().map(func(m): return [m.kind, Town.local(m.position).round()]))
	if seat == 1: put(Town.at(Vector2(Town.data.flag[0] + .7, Town.data.flag[1] + .3)) + Vector3.UP * .05); hold(); await secs(.3); g.arena.town.use(h)
	var t := await until(func(): hold(); return Train.sets.flag == 1, 9.); check("a guest puts the flag out, and everybody sees it", Train.sets.flag == 1, "%.1f s" % t); t = await until(func(): hold(); var s := Train.state(Train.felt); return s.x != INF and s.y < .05 and s.x < -40., 60.); check("the train stops for everybody", absf(Train.at(Train.felt) - Train.CALL) < .7, "%.1f s, at %.2f" % [t, Train.at(Train.felt)])
	if seat == 1: put(Train.world(Vector3(0., Train.FLOOR + .1, 2.1), Train.felt)); hold()
	await until(func(): hold(); var s := Train.state(Train.felt); return s.x > -20. and s.y < .05, 40.); await secs(.4); var rider: Hero = g.heroes.values().filter(func(o): return g.seats[o.peer].seat == 1)[0]; check("one of them is at Tuesday now", rider.aboard and absf(rider.global_position.z) < 16., [rider.aboard, rider.global_position.snapped(Vector3.ONE * .1)]); check("and the flag is in", Train.sets.flag == 0)
	if Net.is_host(): check("most are still here, so luggage comes out here", g._where() == 1); g.call_up("hatbox", Town.mouth(1))
	await secs(1.2); check("and everybody sees that too", g.monsters.size() == 3, g.monsters.size()); await secs(1.5); through = true
func _took(n: int, f: Callable) -> float:
	var t := Time.get_ticks_usec(); for i in n: f.call()
	return (Time.get_ticks_usec() - t) / 1000. / n
## What it costs, in milliseconds.
func _cost() -> void:
	var p := G(16., 75.); print("UNDER cost: the map of ways %.0f, a way round %.3f, out of a wall %.4f, what's underfoot %.4f" % [_took(1, Arena.map), _took(200, func(): Town.route(G(44, 70), G(9, 60), .55)), _took(2000, func(): Town.push(p, .6)), _took(2000, func(): Arena.zone_under(p, .5))])
	put(G(30., 62.)); hold(); g.round_number = 9; for i in 30: foe(["snapcase", "purse", "hamper", "hatbox", "duffel"][i % 5], Town.mouth(i) + Vector3(i % 3, 0, i % 4)); g.monsters.values()[-1].hp = 1e6
	var most := 0.; var all_ := 0.; for i in 300: hold(); await get_tree().physics_frame; var c := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.; most = maxf(most, c); all_ += c
	print("UNDER cost: a step with thirty of them %.2f, %.2f at most" % [all_ / 300., most]); check("thirty bags don't take a step's time", all_ / 300. < 8., all_ / 300.); clear(); g.monsters.clear()
	if DisplayServer.get_name() != "headless":
		var v := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(v, true)
		for q in [["the yard", Vector3(9., .05, 9.), 0.], ["the street", G(29.6, 62.), Town.facing()], ["the bins", G(31., 80.), Town.facing() + PI], ["the halt", G(2.4, 70.), Town.facing()]]:
			put(q[1], q[2]); hold(); await secs(.6); var gpu := 0.; var cpu := 0.; for i in 90: hold(); await get_tree().process_frame; gpu += RenderingServer.viewport_get_measured_render_time_gpu(v); cpu += RenderingServer.viewport_get_measured_render_time_cpu(v)
			print("UNDER cost: a picture of %s %.2f on the card, %.2f for the drawing, %d pieces, %d a second" % [q[0], gpu / 90., cpu / 90., Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Engine.get_frames_per_second()])
	through = true
## Whether the largest get here too.
func _boss() -> void:
	put(G(30., 62.)); hold(); for q in [["wardrobe", Vector3(9., .05, 4.), 6.5], ["coat", Vector3(-6., .05, 9.), 3.6]]: var r := await chase(q[0], q[1], q[2], 70.); check("%s comes over the trestle" % q[0], r[0] and r[2], r[1])
	put(Vector3(-8., .3, 3.)); hold(); var r := await chase("wardrobe", G(29.6, 52.), 6.5, 70.); check("and the wardrobe goes back again", r[0], r[1]); through = true
## What's on the screen there.
func _screen() -> void:
	put(G(40.2, 56.5), Town.facing()); hold(); g.pitch = -.12; await secs(.5); await shot("1_knock"); put(Town.at(Vector2(Town.data.flag[0] + .7, Town.data.flag[1] + .6)), atan2(Town.way(Vector2(0, 1)).x, Town.way(Vector2(0, 1)).z)); hold(); await secs(.5); await shot("2_flag")
	put(G(30., 86.), Town.facing() + 1.9); hold(); var m := foe("snapcase", Vector3(2., .05, 2.)); m.go(Monster.STUN); m.stun_for = 99.; await secs(3.4); await shot("3_arrow"); g.yaw += PI * .8; await secs(.4); await shot("4_arrow_behind"); m.queue_free(); g.monsters.clear()
	put(Town.centre(Town.zone("A")) + Vector3(1., .2, 1.), Town.facing()); hold(); g.pitch = -.3; await secs(.5); await shot("5_from_above"); put(Vector3(8., .1, 15.), atan2(-Town.way(Vector2(.4, 1.)).x, -Town.way(Vector2(.4, 1.)).z)); hold(); g.pitch = -.02; await secs(.5); await shot("6_from_the_yard")
	put(G(27.6, 58.), Town.facing() + .15); hold(); g.pitch = -.1; await secs(.4); await shot("7_red"); put(G(28., 77.2), Town.facing() - .05); hold(); await secs(.4); await shot("8_green"); put(G(30.4, 74.), Town.facing() + PI); hold(); g.pitch = .06; await secs(.4); await shot("9_bins"); through = true
## A short film: over the trestle, the street, a fight, up the bins, the ring and the train.  With --write-movie, --steady and --round=4
func cam(a: Vector3, at_: Vector3, b: Vector3, at2: Vector3, long: float, fov := 60., also := Callable()) -> void:
	var c := Camera3D.new(); c.fov = fov; c.far = 400; c.cull_mask = g.camera.cull_mask; c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; g.add_child(c); var q := MeshInstance3D.new(); q.mesh = QuadMesh.new(); q.material_override = Look.picture; q.extra_cull_margin = 16384.; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.position.z = -1.; c.add_child(q); var old: Camera3D = g.camera; c.make_current(); g.hud.visible = false; g.set_process(false); var t := 0.
	while t < long:
		var f := smoothstep(0., 1., t / long); c.look_at_from_position(a.lerp(b, f), at_.lerp(at2, f)); old.position = c.position; Train.seen = Net.now(); if also.is_valid(): also.call(t)
		hold(); await get_tree().process_frame; t += get_process_delta_time()
	c.queue_free(); old.make_current(); g.set_process(true); g.hud.visible = true
func _film() -> void:
	g.hud._lines.clear(); g.hud._banner_age = 99.; print("FILM begins ", Engine.get_frames_drawn()); g.round_number = 1; g.recolour(); put(T(28., 43., -4.7), Town.facing()); hold()
	await cam(Vector3(9.6, 3.2, 17.4), T(26., 60., -3.), T(27.6, 41., -.6), T(31., 70., -3.6), 4., 62.)
	g.round_number = 4; g.recolour(); put(G(29.6, 73.), Town.facing()); await cam(T(26.6, 51., -3.1), T(39., 57., -3.2), T(26.8, 77., -3.1), T(39., 78.6, -2.6), 4.6, 66.)
	# a fight in front of the garage
	put(G(28.2, 75.6), Town.facing()); g.pitch = -.12; hold(); var t := 0.; var out := [[.3, "snapcase", 0], [.9, "snapcase", 0], [1.6, "hatbox", 1], [2., "snapcase", 0], [3., "hamper", 0]]; h.grip = "shield"
	while t < 7.:
		while not out.is_empty() and t > out[0][0]: var o: Array = out.pop_front(); g.call_up(o[1], Town.mouth(o[2])); for m in g.monsters.values(): m.hp = minf(m.hp, 34.)
		var n: Monster = null; for m in g.monsters.values(): if m.alive() and not m.flies() and (n == null or m.position.distance_to(h.position) < n.position.distance_to(h.position)): n = m
		hold(); h.move = Vector2.ZERO
		if n: var d := n.position - h.position; g.yaw = lerp_angle(g.yaw, atan2(-d.x, -d.z), .16); h.look = g.yaw; var far := Vector2(d.x, d.z).length(); h.move = Vector2(0, -1) if far > 2.4 else Vector2.ZERO; if far < 3.2 and (h.on_beat() or h.beat() < 0. and h._swing < 0.): h.attack_now = true
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	h.move = Vector2.ZERO; clear(); g.monsters.clear()
	# the bins, and up the stairs of the great one
	g.round_number = 6; g.recolour(); put(G(30., 66.)); await cam(T(27., 53., -2.4), T(18.5, 60., -3.), T(24.6, 70., -.6), T(13., 77., 1.), 3.6, 64.)
	var s: Dictionary = Town.data.decks[Town._named.sA]; put(world_step(s, .12) + Vector3.UP * .1); g.pitch = -.2; t = 0.
	while t < 3.4 and h.position.y < s.y1 - .15:
		hold(); var l := Town.local(h.position); var to := Town._step(s, clampf(Town._wound(s, l).x + .07, 0., 1.)); var v := Town.way(to - l); var y := atan2(-v.x, -v.z); g.yaw = lerp_angle(g.yaw, y + .35, .1); h.look = y; h.move = Vector2(0, -1).rotated(g.yaw - y); h.look = g.yaw; await get_tree().physics_frame; t += get_physics_process_delta_time()
	h.move = Vector2.ZERO; put(Town.centre(Town.zone("A")) + Vector3(1.2, .1, .6), Town.facing()); g.pitch = -.26; for i in 70: hold(); g.yaw += .006; h.look = g.yaw; await get_tree().physics_frame
	# two points
	g.round_number = 1; g.recolour(); var c := T(Town.data.net[0], Town.data.net[1], Town.data.net[2]); put(G(33.8, 57.2), Town.facing() + .5); g.pitch = .06; hold(); await secs(.25); var b := foe("snapcase", c + Vector3(-.4, 2.6, 0)); b.vel = Vector3(.5, 1., 0.); b.go(Monster.FLUNG); await secs(1.7); clear(); g.monsters.clear()
	# and the 11:40, which calls here now
	Train.sets.flag = 1; Train.piece = Train._run(Net.now()); put(Town.at(Vector2(2.6, 66.5)), atan2(-Town.way(Vector2(-1, .4)).x, -Town.way(Vector2(-1, .4)).z)); await cam(T(8.4, 58.5, -3.4), T(-1.2, 78., -4.6), T(7.2, 59., -4.2), T(-1.2, 64., -4.8), 5.6, 62.)
	print("FILM ends ", Engine.get_frames_drawn()); through = true
func world_step(d: Dictionary, f: float) -> Vector3: return Town.world(Town._step(d, f), Town._top(d, Town._step(d, f)))
## With one's back to every wall, and one's nose: whether the camera ever ends up inside something.
func _walls() -> void:
	var n := 0; var bad_ := []; for q in [[38.0, 75.9, "garage"], [38.0, 73.4, "garage corner"], [38.1, 82.4, "green wall"], [39.1, 79.3, "green door"], [38.9, 51., "red eaves"], [39.2, 62., "red wall"], [40.3, 56.5, "red door"], [18.9, 80.2, "bin"], [13., 90.6, "barn"], [19.4, 91., "hoops"], [16.2, 73.4, "under the way across"], [14.6, 85.2, "foot of the stairs"], [47., 80., "behind the green one"], [47.2, 60., "behind the red one"]]:
		for turned in 4:
			put(G(q[0], q[1]), Town.facing() + turned * PI / 2.); hold(); g.pitch = -.12; await secs(.35); n += 1; var p: Vector3 = g.camera.global_position; var l := Town.local(p)
			var in_ := p.y < Town.ground(l) + .1; for s in Town.data.solids: if s.k == "box" and not s.has("see") and not s.has("thin") and l.x > s.u0 and l.x < s.u1 and l.y > s.w0 and l.y < s.w1 and p.y > s.y0 and p.y < s.y1: in_ = true
			for d in Town.data.decks: if d.k == "tab" and d.name != "hoops" and Town._on(d, l, -.25) and p.y > d.base + .1 and p.y < Town._top(d, l) - .1: in_ = true   # nor under a roof
			if Town.local(h.position).distance_to(l) > 1. and not get_viewport().get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(h.position + Vector3.UP * .8, p, 1)).is_empty(): in_ = true   # nor behind a wall
			if in_: bad_.append([q[2], turned, l.snapped(Vector2.ONE * .1), snappedf(p.y, .1)])
			if Net.args.has("dir") and q[2] in ["garage", "green door", "red eaves", "hoops"]: await shot("%s_%d" % [q[2].replace(" ", "_"), turned])
	check("the camera stays out of the walls (%d ways)" % n, bad_.is_empty(), bad_); through = true
## Pushing at the walls from every side, with jumps and dashes: nobody gets into a house, or through one.
func _squeeze() -> void:
	for turned in 4: put(G(38.9, 51.), Town.facing() + turned * PI / 2.); hold(); await secs(.4); var a := [Town.local(h.position).snapped(Vector2.ONE * .1)]; print("UNDER placed under the eaves, turned %d: %s, %.2f up, camera %s" % [turned, a, h.position.y - Town.ground(Town.local(h.position)), Town.local(g.camera.global_position).snapped(Vector2.ONE * .1)])
	var in_ := []; var n := 0; for q in [[37.2, 47.5, 1, 0], [37.2, 49., 1, 0], [37.2, 51., 1, 0], [37.2, 53., 1, 0], [37.4, 55., 1, 0], [37.4, 58.5, 1, 0], [37.8, 64.6, 1, 0], [48.6, 50., -1, 0], [48.6, 54., -1, 0], [48.6, 62., -1, 0], [42., 46.6, 0, 1], [43., 68.6, 0, -1], [43., 72., 0, 1], [37., 74., 1, 0], [37., 77., 1, 0], [37., 79.3, 1, 0], [37.2, 83., 1, 0], [48., 76., -1, 0], [48., 82., -1, 0], [42., 87., 0, -1], [20., 76.8, -1, 0], [14., 87.4, 0, -1], [14., 90.6, -1, 0], [4., 90.6, 1, 0], [9., 86., 0, 1]]:
		for go in 2:
			var from_ := Vector2(q[0], q[1]); var v := Town.way(Vector2(q[2], q[3])); put(G(q[0], q[1]), atan2(-v.x, -v.z)); h.move = Vector2(0, -1); var t := 0.; n += 1
			while t < 1.3: hold(); h.jump_down = true; h.jump_now = go == 1 and fmod(t, .5) < .02; h.dash_now = fmod(t, .6) < .02; h.move = Vector2(sin(t * 5.) * .5, -1); await get_tree().physics_frame; t += get_physics_process_delta_time(); var l := Town.local(h.position); if h.position.y < Town.ground(l) + 1. and Arena.zone_under(h.position, .4) == Arena.TOWN: for s in Town.data.solids: if s.k == "box" and s.has("roof") and s.y0 < h.position.y + .5 and l.x > s.u0 + .15 and l.x < s.u1 - .15 and l.y > s.w0 + .15 and l.y < s.w1 - .15: in_.append([q, go, l.snapped(Vector2.ONE * .1)]); t = 9.
			h.move = Vector2.ZERO
	check("nobody gets into a house or through it (%d tries)" % n, in_.is_empty(), in_); through = true
