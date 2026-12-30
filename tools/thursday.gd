extends "res://tools/town.gd"
## Thursday:  -- --lab --solo --thu=views|ground|climb|bags|streets|across|doors|haunts|round|walls [--dir=...]
func _init() -> void: key = "thu"
func from2(eye: Vector3, at_: Vector3, name_: String, fov: float, murk := 21.) -> void: g.arena.thursday.mood = 1.; Look.use("T"); Look.picture.set_shader_parameter("murk", murk); g.arena.thursday.set_process(false); await from(eye, at_, name_, fov); g.arena.thursday.set_process(true)
## The street pictures again, more or less.
func _views() -> void:
	clear(); put(G(-30., 57.)); h.position = T(-20., 92.5, -5.); await secs(1.2); var only: String = Net.args.get("only", "")
	var all_ := {a_duplex = [T(-28.4, 80.8, -3.4), T(-40., 80.2, -2.2), 66.], b_cottage = [T(-29.6, 69.4, -3.5), T(-40., 70.6, -3.), 66.], c_church = [T(-28.8, 51.6, -3.4), T(-41., 51.6, .4), 76.], d_library = [T(-29.9, 73.5, -3.2), T(-29.9, 88., -.8), 66.], e_street = [T(-30.4, 47., -2.9), T(-29.6, 70., -3.6), 66.], f_back = [T(-29.6, 83.4, -2.6), T(-30.4, 60., -3.8), 66.], g_wine = [T(-31.4, 81.6, -3.4), T(-21., 81.4, -2.2), 68.], h_cream = [T(-32., 70., -3.4), T(-21., 71.6, -2.2), 70.],
		i_base_garage = [T(-31.6, 54.4, -3.2), T(-20., 53.6, -2.6), 74.], j_dead_end = [T(-28.4, 63.4, -3.4), T(-46., 65., -3.4), 62.], k_from_track = [T(4., 63.4, -3.6), T(-24., 64.4, -3.2), 66.], l_above = [T(-8., 40., 16.), T(-32., 72., -5.), 62.], m_rust = [T(-29., 88.4 - 2.6, -3.3), T(-40., 90., -2.2), 70.], n_eyes = [T(-32.6, 81.2, -2.6), T(-34., 90., 1.), 60.], o_library_near = [T(-29.9, 80.6, -3.6), T(-29.9, 88., -1.8), 72.], p_far_side = [T(-7.4, 72., -4.), T(-6.4, 60., -4.6), 66.], q_swings = [T(-33.6, 57.8, -3.4), T(-42., 58.4, -3.2), 70.], r_wires = [T(-31.4, 58.4, -3.9), T(-34.2, 66., -.4), 66.]}
	for n in all_: if only == "" or n.left(1) in only: await from2(all_[n][0], all_[n][1], n, all_[n][2], 60. if n.left(1) == "l" else 21.)
	through = true
func decks_() -> Array: return range(Town.data.decks.size()).filter(func(i): return str(Town.data.decks[i].name).begins_with("t_"))
func _ground() -> void:
	var off := []; var n := 0; for u in range(-56, -4, 3): for w in range(46, 94, 3):
		var p := G(u, w, .4); if not Town.clear(p, .5): continue
		put(p); await secs(.22); n += 1; var y := h.position.y; var z := Arena.zone_under(h.position, .5); if z < 0 or absf(y - Town.height(z, h.position)) > .14: off.append([u, w, snappedf(y - Town.ground(Vector2(u, w)), .01)])
	check("the ground is where the luggage thinks it is (%d places)" % n, off.size() <= 2, off); check("and it's Thursday's", Arena.zone_under(G(-30., 60.), .5) == Arena.THU and Town.side_at(G(-30., 60.)) == 2 and Town.side_at(G(30., 60.)) == 1)
	for i in decks_(): var d: Dictionary = Town.data.decks[i]; var z: int = Arena.TOWN + 1 + i; var c := Town.centre(z); put(c + Vector3.UP * .5); await secs(.3); var got := Arena.zone_under(h.position, .5); check("%s holds" % d.name, h.position.distance_to(c) < 1.2 and got == z and absf(h.position.y - Town.height(z, h.position)) < .18, [snappedf(h.position.y - Town.height(z, h.position), .01), got - z])
	put(G(-28., 95. - .6)); h._side = 2; h.position = T(-30., 97.5, -5.); h.velocity = Vector3.ZERO; h._safe = 0.; await secs(1.8); check("whoever falls off is put back in this street", h.position.distance_to(Town.foot(h.seat, 2)) < 2.5, Town.local(h.position)); through = true
func _squeeze() -> void:
	var in_ := []; var n := 0; for q in [[-36.6, 80.2, -1, 0], [-36.6, 78., -1, 0], [-36.4, 71., -1, 0], [-36.6, 90., -1, 0], [-37., 50., -1, 0], [-38., 57., -1, 0], [-24.4, 71.4, 1, 0], [-24.2, 81.4, 1, 0], [-24., 50., 1, 0], [-23.6, 57.5, 1, 0], [-30., 83.4, 0, 1], [-35.6, 84.8, 0, 1], [-24.6, 84.8, 0, 1], [-11.6, 71., -1, 0], [-11.6, 81., -1, 0], [-11.6, 50., -1, 0], [-50.4, 80., 1, 0], [-49.4, 70., 1, 0], [-52., 55., 1, 0]]:
		for go in 2:
			var v := Town.way(Vector2(q[2], q[3])); put(G(q[0], q[1]), atan2(-v.x, -v.z)); var t := 0.; n += 1
			while t < 1.3: hold(); h.jump_down = true; h.jump_now = go == 1 and fmod(t, .5) < .02; h.dash_now = fmod(t, .6) < .02; h.move = Vector2(sin(t * 5.) * .5, -1); await get_tree().physics_frame; t += get_physics_process_delta_time(); var l := Town.local(h.position); if h.position.y < Town.ground(l) + 1. and Town.floor_(Arena.zone_under(h.position, .4)): for s in Town.data.solids: if s.k == "box" and s.has("roof") and s.y0 < h.position.y + .5 and l.x > s.u0 + .15 and l.x < s.u1 - .15 and l.y > s.w0 + .15 and l.y < s.w1 - .15: in_.append([q, go, l.snapped(Vector2.ONE * .1)]); t = 9.
			h.move = Vector2.ZERO
	check("nobody gets into a house or through it (%d tries)" % n, in_.is_empty(), in_); through = true
func _climb() -> void:
	for s in ["t_stl", "t_str"]: var d: Dictionary = Town.data.decks[Town._named[s]]; put(Town.at(Town._spot(d, -.12, 0.)) + Vector3.UP * .1); check("up the library's stairs", await run_to(Vector2(-29.9, 86.6), 1., 3.) and h.position.y > -3.3, [Town.local(h.position), h.position.y])
	put(Town.centre(Town.zone("t_porch")) + Vector3.UP * .1); h.jump_down = true; h.jump_now = true; check("from there on to its roof", await run_to(Vector2(-25.4, 90.4), 1.2, 4., true) and h.position.y > -1.2, [Town.local(h.position), h.position.y])
	put(G(-36.4, 70.)); check("you can jump on to the cottage", await _up(Vector2(-1, 0), "t_cape"), h.position.y); put(G(-38.6, 57.)); check("and the church", await _up(Vector2(-1, 0), "t_nave"), h.position.y)
	var a := trunk("again"); var c := trunk("backs"); put(a.foot + a.out * 1.6 + Vector3.UP * .05, atan2(a.out.x, a.out.z)); hold(); h.move = Vector2(0, -1); await until(func(): return h.position.distance_to(c.foot) < 3., 2.5); h.move = Vector2.ZERO; check("the trunk at the dead end comes out behind the red house", h.position.distance_to(c.foot) < 3. and Town.side_at(h.position) == 1, Town.local(h.position))
	put(c.foot + c.out * 1.6 + Vector3.UP * .05, atan2(c.out.x, c.out.z)); hold(); h.move = Vector2(0, -1); await until(func(): return h.position.distance_to(a.foot) < 3., 2.5); h.move = Vector2.ZERO; check("and back", Town.side_at(h.position) == 2, Town.local(h.position)); through = true
func _up(way_: Vector2, deck_: String) -> bool:
	var v := Town.way(way_); g.yaw = atan2(-v.x, -v.z); h.look = g.yaw; hold(); h.jump_down = true; h.jump_now = true; h.move = Vector2(0, -1); await secs(.34); h.jump_now = true; await secs(.34); h.jump_now = true; await secs(.7); h.move = Vector2.ZERO; await secs(.15); return Arena.zone_under(h.position, .4) == Town.zone(deck_)
func _streets() -> void:
	for q in [["snapcase", Town.mouth(0, 2), G(-52., 64.4), 2.2], ["trunk", Town.mouth(4, 2), G(-12., 63.6), 3.4], ["hamper", Town.mouth(2, 2), G(-50., 86.), 2.6], ["snapcase", G(-6., 50.), G(-49.4, 74.6), 2.2], ["duffel", Town.mouth(1, 2), G(-48., 65.), 12.6], ["trunk", G(-30., 60.), G(-11., 84.), 3.4], ["hatbox", Town.mouth(3, 2) + Vector3.UP * 2.5, G(-12., 72.), 5.2]]:
		put(q[2] + Vector3.UP * .05); hold(); var r := await chase(q[0], q[1], q[3], 46.); check("%s finds its way from %s to %s" % [q[0], Town.local(q[1]).round(), Town.local(q[2]).round()], r[0] and r[2], r[1])
	through = true
func _bags() -> void:
	for i in decks_(): var n_: String = Town.data.decks[i].name; var big_: bool = n_ in ["t_dup", "t_far"]; put(Town.centre(Arena.TOWN + 1 + i) + Vector3.UP * .1); await secs(.15); hold(); var r := await chase("trunk" if big_ else "snapcase", G(-30., 66.), 3.4 if big_ else 2.4, 40.); check("%s gets up to %s" % ["trunk" if big_ else "snapcase", n_], r[0] and r[2], r[1])
	put(G(-30., 62.)); hold(); var r := await chase("snapcase", Town.centre(Town.zone("t_nose")), 2.4, 40.); check("and comes down again", r[0] and r[2], r[1]); through = true
## Over the line, both ways, and all the way from the yard.
func _across() -> void:
	put(G(-30., 64.)); hold(); var r := await chase("snapcase", G(29., 60.), 2.4, 60.); check("from Wednesday's street over the track", r[0], r[1]); r = await chase("trunk", G(10., 52.), 3.4, 60.); check("the large ones too", r[0], r[1]); r = await chase("hatbox", G(29., 60.) + Vector3.UP * 3., 5.2, 40.); check("and by air", r[0], r[1]); r = await chase("snapcase", Vector3(2.6, .05, 0), 2.4, 70.); check("from the yard", r[0], r[1])
	put(G(27., 52.)); hold(); r = await chase("snapcase", G(-24., 64.), 2.4, 60.); check("and back over it", r[0], r[1]); put(G(-9., 63.6), atan2(-Town.way(Vector2(1, 0)).x, -Town.way(Vector2(1, 0)).z)); check("you can cross it too", await run_to(Vector2(6., 63.6), 1.2, 6., true), Town.local(h.position)); check("and back", await run_to(Vector2(-9., 63.6), 1.2, 6., true), Town.local(h.position)); through = true
func _doors() -> void:
	var a: Thursday = g.arena.thursday; var i := a.door(); var k: Dictionary = Thursday.d.knocks[i]; g.pack.gold = 10; put(T(k.at[0], k.at[1], k.y + .05)); await secs(.4); check("one door has a light under it", a._sills[i].visible and a._sills.filter(func(s): return s.visible).size() == 1, i); check("and can be knocked at", a._at_door(h) == i); a.use(h); await secs(1.5); check("which pays, once", g.pack.gold == 10 + Thursday.GOLD and not a._sills[i].visible, g.pack.gold); a.use(h); await secs(1.8); check("and only once", g.pack.gold == 18, g.pack.gold)
	var n := 0; for j in Thursday.d.knocks.size(): var q: Dictionary = Thursday.d.knocks[j]; put(T(q.at[0], q.at[1], q.y + .1)); await secs(.25); n += int(a._at_door(h) == j and h.position.y > q.y - .1)
	check("every door has a step to stand on", n == Thursday.d.knocks.size(), n); var tally: int = Sfx.tally.get("knock", 0); var o: int = (i + 2) % Thursday.d.knocks.size(); var q2: Dictionary = Thursday.d.knocks[o]; put(T(q2.at[0], q2.at[1], q2.y + .05)); await secs(.3); a.use(h); await secs(2.); check("the others knock back", Sfx.tally.knock >= tally + 2 and g.pack.gold == 18, Sfx.tally.knock - tally)
	for m in Town.thu.mouths.size():
		var p := Town.mouth(m, 2); put(p + Town.out_at(p) * 8.); hold(); g.call_up("snapcase", p); var b: Monster = g.monsters.values()[0]; var wall := 0; for f in 50: hold(); await get_tree().physics_frame; wall += int(not Town.clear(b.position, .2))
		check("luggage comes out of the %s" % Town.thu.mouths[m].what, (b.position - p).dot(Town.out_at(p)) > 2. and wall < 14 and absf(b.position.y - Town.ground(Town.local(b.position))) < .3, [snappedf((b.position - p).dot(Town.out_at(p)), .1), wall]); b.queue_free(); g.monsters.clear(); await secs(.1)
	through = true
func _round() -> void:
	var now: int = int(Net.args.get("round", 7)); h._safe = 1e9; await secs(.2); check("round %d begins in the street" % now, h.position.distance_to(Town.foot(0, 2)) < 3. and g.round_number == now, Town.local(h.position)); check("looking at the library", absf(angle_difference(g.yaw, Town.facing(2))) < .2); if Net.args.has("dir"): await secs(1.6); await shot("0_begins")
	g._plan(); var all_: int = g.total; var came := {}; var born := {}; var t := 0.; var i := 0; var away := 0
	while t < 60. and g.phase == g.FIGHT:
		hold(); await get_tree().physics_frame; t += get_physics_process_delta_time()
		for m in g.monsters.values(): if not came.has(m.id): came[m.id] = Town.mouth_at(m.position).what; born[m.id] = t; away += int(Town.side_at(m.position) != 2)
		for m in g.monsters.values(): if t - born[m.id] > 4.5: m.take(9999., 1)
		i += 1; if Net.args.has("dir") and i in [260, 420, 600]: await shot("1_on%d" % i)
	check("everything comes out here", came.size() >= all_ and away == 0, [came.size(), all_, came.values()]); check("from more than one place", came.values().reduce(func(a, b): return a if b in a else a + [b], []).size() >= 3); check("and the round ends", g.phase == g.PAY and g.won, "%.0f s" % t); through = true
## What it does by itself.
func _haunts() -> void:
	var a: Thursday = g.arena.thursday; put(Vector3(9., .1, 3.)); await secs(1.); check("nothing of it reaches the yard", a.mood == 0. and Look.scheme == Clues.scheme(g.round_number) and a._lits.all(func(q): return q.on))
	put(G(-9., 63.6), Town.facing(2)); hold(); await secs(1.6); put(G(-30., 64.), Town.facing(2)); hold(); await secs(1.6); check("it closes in", a.mood > .9 and Look.scheme == "T", [a.mood, Look.scheme])
	var dup: Dictionary = a._lits[0]; put(G(-30., 62.), Town.facing(2)); hold(); await secs(.3); var was: bool = dup.on; put(G(-32., 79.), Town.facing(2)); hold(); await secs(1.2); check("a house puts its light out as you come", was and not dup.on and not dup.n.visible); put(G(-30., 50.), Town.facing(2)); hold(); var t := await until(func(): hold(); return dup.on, 40.); check("and on again when you've gone", dup.on, "%.0f s" % t)
	put(G(-35.2, 69.4), Town.facing(2)); hold(); await secs(1.); check("so do the lamps", not a._lamps[2].bulb.visible); await secs(.1)
	# the barrels: looking at them, and not
	put(G(-30., 60.), Town.facing(2)); hold(); await secs(.6); for b in a._barrels: b.at = b.home; b.n.position = Town.at(b.at)
	var held := a._barrels.map(func(b): return b.n.position); var saw := range(a._barrels.size()).filter(func(i): return a._in_view(a._barrels[i].n.position + Vector3.UP * .5)); await secs(2.); check("barrels stay put while you look (%d of them)" % saw.size(), saw.size() >= 2 and saw.all(func(i): return a._barrels[i].n.position.distance_to(held[i]) < .01))
	g.yaw += PI; h.look = g.yaw; h.yaw = g.yaw; await secs(4.); check("and not while you don't", saw.any(func(i): return a._barrels[i].n.position.distance_to(held[i]) > 1.5), saw.map(func(i): return snappedf(a._barrels[i].n.position.distance_to(held[i]), .1))); await secs(9.); check("but they never get to you, nor into a wall", a._barrels.all(func(b): return b.n.position.distance_to(h.position) > 1.8 and Town.clear(b.n.position, .3)), a._barrels.map(func(b): return snappedf(b.n.position.distance_to(h.position), .1)))
	# the library
	put(G(-33., 72.), Town.facing(2)); hold(); await secs(1.); var left: float = a._eyes[0].pupil.position.x; put(G(-27., 72.), Town.facing(2)); hold(); await secs(1.); check("the library looks after you", a._eyes[0].pupil.position.x - left > .05, a._eyes[0].pupil.position.x - left); put(Town.centre(Town.zone("t_near")) + Vector3.UP * .1); hold(); await secs(1.2); check("and shuts its eyes when you're on it", a._shut > .9, a._shut)
	# somebody
	var seen := 0; var near_ := 0; t = 0.; put(G(-30., 58.), Town.facing(2)); while t < 34.: hold(); h.move = Vector2.ZERO; g.yaw = Town.facing(2) + sin(t * .35) * 2.4; h.look = g.yaw; await get_tree().physics_frame; t += get_physics_process_delta_time(); if a._owner.visible: seen += 1; near_ += int(a._owner.position.distance_to(h.position) < 9.)
	check("somebody stands about, and never near", seen > 60 and near_ == 0, [seen, near_]); put(Town.at(Vector2(Thursday.d.seats[0][0] + 1.2, Thursday.d.seats[0][1]))); hold(); await secs(.8); check("the swings stop when you get to them", a._seats[0].wide < .08, a._seats[0].wide)
	var c: Dictionary = a._crows[0]; h.position = c.at + Vector3(1., -.5, 0.); await secs(.2); check("a crow leaves", c.gone > 0.); put(G(12., 52.)); hold(); await secs(3.); check("and over the line it's Wednesday again", a.mood < .05 and Look.scheme != "T", [a.mood, Look.scheme]); through = true
func _walls() -> void:
	var n := 0; var bad_ := []; for q in [[-38.2, 80.2, "duplex"], [-36.6, 77., "drive"], [-37.6, 70.8, "cottage"], [-38.2, 90.2, "rust"], [-39., 50.1, "church"], [-41., 58., "nave"], [-23., 71.4, "cream"], [-23.2, 81.4, "wine"], [-22.6, 50., "base"], [-22.2, 57.5, "garage"], [-30., 85.2, "library"], [-34.2, 86.6, "stairs"], [-13.4, 71., "backs"], [-48.8, 80., "behind"], [-53., 64.4, "dead end"]]:
		for turned in 4:
			put(G(q[0], q[1]), Town.facing() + turned * PI / 2.); hold(); g.pitch = -.12; await secs(.35); n += 1; var p: Vector3 = g.camera.global_position; var l := Town.local(p); var in_ := p.y < Town.ground(l) + .1; if Town.local(h.position).distance_to(l) > 1. and not get_viewport().get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(h.position + Vector3.UP * .8, p, 1)).is_empty(): in_ = true
			for d in Town.data.decks: if d.k == "tab" and str(d.name).begins_with("t_") and Town._on(d, l, -.25) and p.y > d.base + .1 and p.y < Town._top(d, l) - .1: in_ = true
			if in_ and Town.side_at(p) == 2: bad_.append([q[2], turned, l.snapped(Vector2.ONE * .1), snappedf(p.y, .1)])   # through a trunk it's somewhere else altogether
	check("the camera stays out of the walls (%d ways)" % n, bad_.is_empty(), bad_); through = true
## Close to, and as it's played.
func _screen() -> void:
	var a: Thursday = g.arena.thursday; var look := func(p: Vector3, at_: Vector3, pitch_: float) -> void: var d := at_ - p; put(p, atan2(-d.x, -d.z)); hold(); g.pitch = pitch_
	look.call(G(-32.2, 63.6), G(-40., 65.4), -.02); await secs(2.4); await shot("a_dead_end"); look.call(G(-40.4, 65.8), G(-30., 67.4), .06); await secs(.5); await shot("b_from_behind")
	look.call(G(-36.6, 50.2), G(-41., 50.2), .02); await secs(.5); a.opens("church", Town.mouth(2, 2)); await secs(.9); await shot("c_church_door"); look.call(G(-29.9, 81.6), G(-29.9, 88.), .1); await secs(.5); a.opens("library", Town.mouth(4, 2)); await secs(.9); await shot("d_library_door"); look.call(G(-25.6, 56.), G(-20., 55.), -.1); await secs(.5); a.opens("cellar", Town.mouth(1, 2)); await secs(.5); await shot("e_cellar_garage")
	var i: int = a.door(); var k: Dictionary = Thursday.d.knocks[i]; var at_ := T(k.at[0], k.at[1], k.y + .05); var out := Town.way(Vector2(1. if k.at[0] < -30. else -1., 0)); look.call(at_ + out * 1.9, at_, -.12); await secs(.6); await shot("f_the_door")
	a._told.clear(); put(G(-30., 74.), Town.facing(2)); hold(); g.pitch = -.05; await secs(5.); g.yaw += PI; h.look = g.yaw; h.yaw = g.yaw; await secs(.12); await shot("g_barrels"); await secs(.6)
	a._spot = 3; a._owner.position = G(-25.3, 61.2); a._owner.scale = Vector3.ONE; a._owner.visible = true; a._seen_for = -9.; look.call(G(-30., 76.), G(-26.6, 61.2), -.04); await secs(.8); await shot("h_somebody")
	put(G(-12., 63.6), atan2(-Town.way(Vector2(1, 0)).x, -Town.way(Vector2(1, 0)).z)); hold(); Train.sets.flag = 1; Train.piece = Train._run(Net.now()); await secs(2.1); await shot("i_crossing"); put(G(3.4, 58.), atan2(-Town.way(Vector2(-1, .55)).x, -Town.way(Vector2(-1, .55)).z)); hold(); await secs(1.2); await shot("j_over_there"); look.call(G(-30.4, 79.4), G(-29.6, 88.), .16); await secs(1.2); await shot("k_eyes"); through = true
func _close() -> void:
	var a: Thursday = g.arena.thursday; put(G(-31., 74.), Town.facing(2)); hold(); await secs(1.6); var i: int = a.door(); var k: Dictionary = Thursday.d.knocks[i]; var s := 1. if k.at[0] < -30. else -1.; a._spot = 3; a._owner.position = G(-25.3, 77.6); a._owner.scale = Vector3.ONE; a._owner.visible = true; a._seen_for = -99.
	for b in a._barrels: b.lid.basis = Basis(Town.way(Vector2(0, 1)), -.7)
	await from2(T(k.at[0] + 3. * s, k.at[1] + .6, k.y + 1.3), T(k.at[0], k.at[1], k.y + .7), "a_door", 60.); a._owner.rotation.y = Thursday._towards(a._owner.position, T(-30., 70.4, 0.)) + PI; await from2(T(-30.4, 69.6, -3.6), T(-25.3, 77.6, -4.), "b_somebody", 50.); await from2(T(-33.4, 65.4, -3.4), T(-35.2, 66.9, -2.8), "c_sign", 50.); await from2(T(-38., 66.4, -3.4), T(-35.2, 66.9, -2.8), "d_sign_behind", 50.); await from2(T(-32.6, 73.6, -4.), T(-34.4, 74.5, -4.4), "e_barrels", 55.); await from2(T(-6.5, 64.6, -5.), T(-6.4, 69.3, -4.4), "f_crossing", 70.); await from2(T(-3., 70., -4.4), T(-6.4, 69.3, -4.2), "g_name", 60.); through = true
## Three copies:  --thu=crew on each, with --round=7 on the host.
func _crew() -> void:
	var seat: int = g.seats[Net.id()].seat; hold(); check("everybody begins in this street", Town.side_at(h.position) == 2 and h.position.distance_to(Town.foot(seat, 2)) < 3., Town.local(h.position)); await secs(1.2); check("and so do the others", g.heroes.values().all(func(o): return Town.side_at(o.position) == 2)); print("DOOR %d" % g.arena.thursday.door())
	if Net.is_host(): var m := foe("snapcase", G(-50., 64.)); m.hp = 1e6; g.call_up("trunk", Town.mouth(4, 2))
	await secs(1.); check("the same luggage", g.monsters.size() == 2 and g.monsters.values().all(func(m): return Town.side_at(m.position) == 2), g.monsters.values().map(func(m): return [m.kind, Town.local(m.position).round()]))
	if seat == 1: put(G(30., 70.)); hold()
	await secs(1.2); var o_: Hero = g.heroes.values().filter(func(o): return g.seats[o.peer].seat == 1)[0]; check("one has gone over the line", Town.side_at(o_.global_position) == 1, Town.local(o_.global_position).round()); check("each sees their own colours", (Look.scheme == "T") == (seat != 1), [seat, Look.scheme]); if Net.is_host(): check("luggage goes on coming out here", g._where() == 2)
	if seat == 2: h._safe = 0.; h._lose(9999.)
	await secs(1.); var low: Hero = g.heroes.values().filter(func(o): return g.seats[o.peer].seat == 2)[0]; check("one is down", low.down); if seat == 0: put(low.position + Vector3(.8, .1, 0)); hold()
	var up_ := func() -> bool: h._safe = 1e9 if seat != 2 else 0.; return not low.down
	await until(up_, 8.); check("and is got up again", not low.down); await secs(1.); through = true
func _cost() -> void:
	put(G(-30., 66.)); hold(); g.round_number = 9; for i in 30: foe(["snapcase", "purse", "hamper", "hatbox", "duffel"][i % 5], Town.mouth(i, 2) + Vector3(i % 3, 0, i % 4)); g.monsters.values()[-1].hp = 1e6
	var most := 0.; var all_ := 0.; for i in 300: hold(); await get_tree().physics_frame; var c := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.; most = maxf(most, c); all_ += c
	print("UNDER cost: a step with thirty of them %.2f, %.2f at most" % [all_ / 300., most]); check("thirty bags don't take a step's time", all_ / 300. < 8., all_ / 300.); clear(); g.monsters.clear(); print("UNDER cost: the map of ways %.0f ms" % _took(1, Arena.map))
	if DisplayServer.get_name() != "headless":
		var v := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(v, true)
		for q in [["the yard", Vector3(9., .05, 9.), 0.], ["Wednesday", G(29.6, 62.), Town.facing()], ["Thursday, to the library", G(-30., 60.), Town.facing(2)], ["Thursday, back", G(-30., 82.), Town.facing(2) + PI], ["Thursday, the church", G(-29., 54.), Town.facing() + PI]]:
			put(q[1], q[2]); hold(); await secs(1.6); var gpu := 0.; var cpu := 0.; for i in 90: hold(); await get_tree().process_frame; gpu += RenderingServer.viewport_get_measured_render_time_gpu(v); cpu += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.
			print("UNDER cost: a picture of %s %.2f on the card, %.2f of work, %d pieces, %d a second" % [q[0], gpu / 90., cpu / 90., Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Engine.get_frames_per_second()])
	through = true
## Which part of a picture's work takes how long, and how many pictures there are in two seconds.
func _parts() -> void:
	var a: Thursday = g.arena.thursday; var w: Town = g.arena.town
	for q in [["the yard", Vector3(9., .05, 9.), 0.], ["Wednesday", G(29.6, 62.), Town.facing()], ["Thursday", G(-30., 60.), Town.facing(2)], ["Thursday, back", G(-30., 82.), Town.facing(2) + PI]]:
		put(q[1], q[2]); hold(); await secs(2.5); var n := 0; var t := Time.get_ticks_usec(); var worst := 0; var was := t; while Time.get_ticks_usec() - t < 2000000: hold(); await get_tree().process_frame; n += 1; worst = maxi(worst, Time.get_ticks_usec() - was); was = Time.get_ticks_usec()
		print("UNDER parts %s: %d a second, the slowest %.1f ms; thursday %.2f, town %.2f, arena %.2f, game %.2f, hud %.2f ms" % [q[0], n / 2, worst / 1000., _took(30, func(): a._process(.016)), _took(30, func(): w._process(.016)), _took(30, func(): g.arena._process(.016)), _took(10, func(): g._process(.0)), _took(10, func(): g.hud._process(.0))])
	through = true
## A short film: over the line, the street, the library, what isn't being looked at, a fight, and the way out.  With --write-movie, --steady and --round=7
func _film() -> void:
	var a: Thursday = g.arena.thursday; g.hud._lines.clear(); g.hud._banner_age = 99.; g.hud._clue_age = 99.; g.round_number = 1; a._told = {steps = true}; a._toll_wait = 7.; print("FILM begins ", Engine.get_frames_drawn())
	put(G(6., 63.6), atan2(-Town.way(Vector2(-1, 0)).x, -Town.way(Vector2(-1, 0)).z)); g.pitch = -.08; hold(); await secs(.6); await run_to(Vector2(-9.5, 63.8), .9, 5., true); await run_to(Vector2(-29.4, 63.4), 1., 5.)
	g.round_number = 7; await turn_to(Town.facing(2), .9); h.move = Vector2(0, -1); var t := 0.; while t < 2.6: hold(); h.look = g.yaw; h.move = Vector2(0, -1); await get_tree().physics_frame; t += get_physics_process_delta_time()
	h.move = Vector2.ZERO; g.hud._lines.clear(); await secs(1.2)
	# the library, watching somebody go by
	put(G(-34.4, 77.), Town.facing(2)); var from_ := T(-29.9, 78.4, -3.4); await cam(from_, T(-29.9, 88., -1.2), T(-29.9, 80.2, -3.5), T(-29.9, 88., -.9), 4.4, 62., func(t_: float) -> void: h.position = G(lerpf(-35.2, -24.6, t_ / 4.4), 83.4); h.velocity = Town.way(Vector2(5, 0)); h.yaw = atan2(-h.velocity.x, -h.velocity.z); a._watch(.033, h.position + Vector3.UP))
	# barrels
	h.velocity = Vector3.ZERO; put(G(-30., 74.), Town.facing(2)); g.pitch = -.05; hold(); await secs(2.4); await turn_to(Town.facing(2) + PI, .42); await secs(1.5); g.hud._lines.clear()
	var i: int = a.door(); var k: Dictionary = Thursday.d.knocks[i]; var out := Vector2(1. if k.at[0] < -30. else -1., 0); var at_ := Vector2(k.at[0], k.at[1]); put(G(at_.x + out.x * 3.4, at_.y), atan2(Town.way(out).x, Town.way(out).z)); g.pitch = -.12; hold(); await secs(.7); await run_to(at_ + out * .15, .4, 3.); await secs(.4); a.use(h); await secs(2.4); g.hud._lines.clear()
	# a fight under the wires
	put(G(-30., 60.), Town.facing(2)); g.pitch = -.1; t = 0.; var out_ := [[.1, "snapcase", 3], [.4, "snapcase", 4], [1.1, "hamper", 1], [2., "snapcase", 3], [2.6, "hatbox", 0]]; h.grip = "shield"; var m0 := foe("snapcase", G(-30., 66.)); m0.hp = 34.
	while t < 6.:
		while not out_.is_empty() and t > out_[0][0]: var o: Array = out_.pop_front(); g.call_up(o[1], Town.mouth(o[2], 2)); for m in g.monsters.values(): m.hp = minf(m.hp, 34.)
		var n: Monster = null; for m in g.monsters.values(): if m.alive() and not m.flies() and (n == null or m.position.distance_to(h.position) < n.position.distance_to(h.position)): n = m
		hold(); h.move = Vector2.ZERO
		if n: var d := n.position - h.position; g.yaw = lerp_angle(g.yaw, atan2(-d.x, -d.z), .14); h.look = g.yaw; var far := Vector2(d.x, d.z).length(); h.move = Vector2(0, -1) if far > 2.4 else Vector2.ZERO; if far < 3.2 and (h.on_beat() or h.beat() < 0. and h._swing < 0.): h.attack_now = true
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	h.move = Vector2.ZERO; clear(); g.monsters.clear(); g.hud._lines.clear()
	# and the sign, from both sides
	put(G(-30., 78.)); await cam(T(-31.4, 63.6, -3.6), T(-36., 66.8, -3.), T(-37.4, 64.9, -3.5), T(-35.1, 67., -2.8), 4., 58.); print("FILM ends ", Engine.get_frames_drawn()); through = true
func turn_to(to: float, long: float) -> void: var a := g.yaw as float; var t := 0.; while t < long: hold(); t += get_process_delta_time(); g.yaw = lerp_angle(a, to, smoothstep(0., 1., t / long)); h.look = g.yaw; h.yaw = g.yaw; h.move = Vector2.ZERO; await get_tree().process_frame
## Every place a knight fits, whether anybody can get out of it again, and whether it's inside something one can see:  --thu=holes [--only=u0,u1,w0,w1] [--fine=.2]
func _holes() -> void:
	clear(); g.monsters.clear(); put(G(-30., 57.)); await secs(.6); var o: PackedFloat64Array = str(Net.args.get("only", "-44,-16,80,95")).split_floats(","); var fine := float(Net.args.get("fine", ".2")); var y0 := -6.; var n := Vector3i(int((o[1] - o[0]) / fine), int(9. / fine), int((o[3] - o[2]) / fine)); h.collision_layer = 0
	var seen: Node = g.arena.thursday; var body := StaticBody3D.new(); body.collision_layer = 1 << 20; body.collision_mask = 0; g.add_child(body)   # what one sees, as something to be felt
	for m: MeshInstance3D in seen.find_children("*", "MeshInstance3D", true, false): if m.mesh and m.mesh.get_surface_count() and not m.name.begins_with("Bulb") and not m.name.begins_with("Sill") and m.is_visible_in_tree(): var c := CollisionShape3D.new(); c.shape = m.mesh.create_trimesh_shape(); if c.shape: (c.shape as ConcavePolygonShape3D).backface_collision = true; body.add_child(c); c.global_transform = m.global_transform
	await get_tree().physics_frame; await get_tree().physics_frame; var space := g.get_world_3d().direct_space_state as PhysicsDirectSpaceState3D; var q := PhysicsShapeQueryParameters3D.new(); var s := CapsuleShape3D.new(); s.radius = .3; s.height = 1.3; q.shape = s; q.collision_mask = 5; var p := PhysicsShapeQueryParameters3D.new(); var s2 := CapsuleShape3D.new(); s2.radius = .2; s2.height = .9; p.shape = s2; p.collision_mask = 1 << 20
	var free := PackedByteArray(); free.resize(n.x * n.y * n.z); var i := 0
	for x in n.x: for z in n.z:
		var l := Vector2(o[0] + (x + .5) * fine, o[2] + (z + .5) * fine); var low := Town.ground(l)
		for y in n.y:
			var at_ := Town.world(l, y0 + y * fine); if at_.y > low - .1: q.transform = Transform3D(Basis(), at_ + Vector3.UP * .69); if space.intersect_shape(q, 1).is_empty(): p.transform = Transform3D(Basis(), at_ + Vector3.UP * .75); free[i] = 1 if space.intersect_shape(p, 1).is_empty() else 2
			i += 1
	var f := FileAccess.open("%s/holes.bin" % Net.args.dir, FileAccess.WRITE); f.store_buffer(free); f.close(); print("UNDER holes ", n, " ", o, " ", fine); through = true
## Dropped all over the library's stairs, its porch and its roof: whoever lands there stands on what one sees, and gets down to the street again:  --thu=stoop [--only=l|r|roof]
func _stoop() -> void:
	clear(); g.monsters.clear(); var only: String = Net.args.get("only", ""); var at_ := []; var mid := -29.9
	for o in [-1, 1]: if only == "" or only == ("l" if o > 0 else "r"): for r in [3.1, 3.7, 4.5, 5.3, 6.1]: for w in [85.35, 85.7, 86.6, 87.45, 87.9, 88.2]: at_.append([mid + o * r, w, -1.9])
	if only in ["", "roof"]: for u in [-32.6, -31.4, -29.9, -28.4, -27.2]: for w in [90.4, 91.6, 92.9, 93.8, 94.5]: at_.append([u, w, 4.4])
	var in_ := []; var stuck := []
	for q in at_:
		put(T(q[0], q[1], q[2])); h.velocity = Vector3.ZERO; await secs(1.1); hold(); var l := Town.local(h.position); var y := h.position.y; var r := absf(l.x - mid)
		var least := -1.4 if q[2] > 0. else -5.2 + (2. * clampf((6.5 - r) / 3.54, 0., 1.) - .12 if l.y > 85.6 and r > 2.9 and r < 6.5 else 0.)
		if y < least and l.y < 95.: in_.append([snappedf(l.x, .1), snappedf(l.y, .1), snappedf(y, .1)])
		if not await run_to(Vector2(mid + (0. if q[2] > 0. else signf(q[0] - mid) * 4.6), 82.6), 1.2, 4., true): stuck.append([q[0], q[1], Town.local(h.position).snappedf(.1), snappedf(h.position.y, .1)])
	check("whoever lands on the library stands on it (%d places)" % at_.size(), in_.is_empty(), in_); check("and gets down to the street", stuck.is_empty(), stuck); through = true
func _steps() -> void: clear(); put(G(-30., 57.)); await secs(1.); await from2(T(-20.6, 83.2, .6), T(-26., 87., -4.), "a_side", 66.); await from2(T(-22.2, 86.6, -2.9), T(-27.4, 86.8, -3.2), "b_up", 66.); await from2(T(-28.6, 86.4, -1.2), T(-24., 87., -4.6), "c_down", 66.); through = true
