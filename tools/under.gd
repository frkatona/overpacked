extends Node
## The trunks, the escalator, the station and its train, and everything that swings:  -- --lab --solo --under=rules|walk|bags|life|look|figures|outside|speed|tour [--dir=...]
var g: Node
var h: Hero
var bad := 0
var key := "under"
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("UNDER ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func secs(t: float) -> void: await get_tree().create_timer(t).timeout
func at(l: Vector2, y: float) -> Vector3: return Arena.under_world(l, y)
func put(p: Vector3, face := 0.) -> void: h.fresh(p); h.move = Vector2.ZERO; h.look = face; h.yaw = face; g.yaw = face; h.jump_down = false; h.flung = 0.; h._doors_wait = 0.; h._safe = 0.; h.velocity = Vector3.ZERO
func until(f: Callable, most: float) -> float:
	var t := 0.
	while t < most and not f.call(): await get_tree().physics_frame; t += get_physics_process_delta_time()
	return t
func foe(kind: String, p: Vector3) -> Monster: g.call_up(kind, p); var m: Monster = g.monsters[g._next_id - 1]; m.position = p; m.go(Monster.CHASE); m.target = h; m.hp = 1e6; m.top_hp = 1e6; return m
func clear() -> void: for m in g.monsters.values(): m.queue_free()
func photo(n: String) -> void: if Net.args.has("dir"): Studio.it.hurry(); await get_tree().process_frame; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/u_%s.png" % [Net.args.dir, n])
func _train_gone() -> void: while Arena.train_at(Net.now()) < 45.: await get_tree().physics_frame
func _ready() -> void:
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.phase == 0: await get_tree().process_frame
	g = get_tree().current_scene; get_tree().create_timer(75. if str(Net.args[key]) != "tour" and key != "cast" else 300., true, false, true).timeout.connect(func(): print("UNDER FAIL  took too long"); get_tree().quit(1)); await secs(.4)
	while g.seats.size() < int(Net.args.get("crowd", 1)): await get_tree().process_frame   # until everybody is here
	await secs(.3); g.ready_up(true); while g.phase != g.FIGHT: await get_tree().process_frame
	await secs(.6); h = g.me(); g._queue = [{at = 1e9, kind = "snapcase"}]; g._tag_at = 1e12; g.hud._banner_age = 9.; g.hud._clue_age = 99.; clear(); g.monsters.clear()
	var part: String = str(Net.args[key]); await call("_" + part); if key == "ride" and part in ["levers", "cab", "feel", "bags"] or key == "blades" and part in ["beat", "grips", "air", "clasps", "ends"] or key == "winter" and part in ["way", "lion", "two", "boons"]: check("it got to the end", get("through"))
	print("UNDER %s " % part, "ALL GOOD" if bad == 0 else "%d FAILED" % bad); get_tree().quit(bad)
func _rules() -> void:
	var u: Dictionary = Arena.u; var S := Arena.STATION
	# standing about
	put(at(Vector2(14., .85), .6)); await secs(.5); check("there's a hole in the ground, and stairs in it", h.position.y < -.8 and Arena.zone_under(h.position + Vector3.UP * .2) == Arena.STAIR, h.position); put(at(Vector2(14., 2.4), .3)); await secs(.4); check("and ground beside it", absf(h.position.y) < .05, h.position.y)
	put(at(Vector2(15.8, -.85), .1)); await secs(.3); var from := h.position; var t := await until(func(): return h.position.y < u.floor + .12, 14.); check("one side takes you down", h.position.y < u.floor + .15, "%.1f s, from %.1f to %.1f" % [t, from.y, h.position.y]); await secs(.5); check("and lets you off at the bottom", Arena.under_local(h.position).x < u.e0 + .4 and h._on_floor, Arena.under_local(h.position))
	var inward := Arena.under_world(Vector2(-1, 0), 0.); var down := atan2(-inward.x, -inward.z); put(at(Vector2(18.2, -.85), .05), down); h.move = Vector2(0, -1); await secs(.5); h.move = Vector2.ZERO; t = await until(func(): return h.position.y < u.floor + .15, 9.); check("you can walk onto it at the top", h.position.y < u.floor + .2, "%.1f s, at %s" % [t, Arena.under_local(h.position)])
	put(at(Vector2(6., .85), u.floor + .05), down + PI); h.move = Vector2(0, -1); await secs(.55); h.move = Vector2.ZERO; t = await until(func(): return h.position.y > -.1, 9.); check("and at the bottom", h.position.y > -.15, "%.1f s" % t); put(at(Vector2(15., 3.), .05), down + PI / 2.); h.move = Vector2(0, -1); await secs(.6); h.move = Vector2.ZERO; check("but not through the wall round the hole", h.position.y > -.2, h.position.y)
	put(at(Vector2(8.6, .85), u.floor + 1.)); await secs(.2); t = await until(func(): return h.position.y > -.15, 14.); check("the other takes you up", h.position.y > -.2, "%.1f s" % t); await secs(.6); check("and out", Arena.zone_under(h.position + Vector3.UP * .2) == 0, h.position)
	put(at(Vector2(4., 3.), u.floor + .1)); await secs(.3); check("the platform holds", absf(h.position.y - u.floor) < .1 and Arena.is_under(h.position) and not Arena.lost(h.position)); put(at(Vector2(-1.4, 5.), u.bed + .1)); await _train_gone(); await secs(.2); check("and so does the bed of the track, further down", absf(h.position.y - u.bed) < .1, h.position.y)
	# the trunks
	var a: Dictionary = Doors.all[0]; var b: Dictionary = Doors.all[1]; put(a.foot + a.out * 1.6 + Vector3.UP * .05, atan2(a.out.x, a.out.z)); h.move = Vector2(0, -1); await until(func(): return h.position.distance_to(b.foot) < 3., 2.); check("into the one in the station, and out on the tank", h.position.distance_to(b.foot) < 3. and h.position.y > 5.9, h.position); await secs(.25); var v := h.velocity; check("still walking, the way the other one faces", v.dot(b.out) > 3., v); check("the camera has turned with it", absf(angle_difference(g.yaw, atan2(-b.out.x, -b.out.z))) < .15, "%.2f" % angle_difference(g.yaw, atan2(-b.out.x, -b.out.z)))
	put(b.foot + b.out * 1.5 + Vector3.UP * .05, atan2(b.out.x, b.out.z)); h.move = Vector2(0, -1); await until(func(): return h.position.y < -3., 2.); check("and back", Arena.zone_under(h.position + Vector3.UP * .2) == S, h.position); h.move = Vector2.ZERO
	var c: Dictionary = Doors.all[2]; var e: Dictionary = Doors.all[3]; await until(func(): var m := Arena.mover_at(0, Net.now()); return Vector2(m.x - c.at.origin.x, m.z - c.at.origin.z).length() > 3.4, 10.); put(c.at.origin + Vector3.UP * 5.5); await until(func(): return h.position.distance_to(e.foot) < 3., 3.); var fast := h.velocity.length(); var start := h.position; check("falling into the one on the ground throws you out of the one on the cars", fast > 12., "%.1f m/s" % fast); await until(func(): return h._on_floor, 4.); check("a long way", Vector2(h.position.x - start.x, h.position.z - start.z).length() > 11., "%.1f m" % Vector2(h.position.x - start.x, h.position.z - start.z).length())
	put(c.at.origin + Vector3.UP * .1 + Vector3(1.9, 0, 0)); await secs(.2); var low := h.position.y; check("walking past it does nothing", h.position.distance_to(c.at.origin) < 3.5, low)
## The train, and what the luggage makes of it all.
func _bags() -> void:
	var u: Dictionary = Arena.u; var b: Dictionary = Doors.all[1]; var t := 0.
	put(at(Vector2(2.2, 0.), u.floor + .1), atan2(-Arena.under_world(Vector2(1, 0), 0.).x, -Arena.under_world(Vector2(1, 0), 0.).z)); g.pitch = 0.; h._safe = 1e9; var inside := 0; var seen := 0
	while seen < 40: await get_tree().process_frame; if Arena.train_hits(at(Vector2(-1.4, 0.), u.bed + 1.), Net.now()): seen += 1; inside += int(Arena.train_hits(g.camera.global_position, Net.now(), 0.))
	check("the camera never ends up in the train", inside == 0, "%d of %d" % [inside, seen])
	put(at(Vector2(-1.4, 2.), u.bed + .1)); h._safe = 0.; var hp := h.hp; t = await until(func(): return h.hp < hp, 40.); check("the train runs over whoever stands there", h.hp < hp, "%.0f lost after %.0f s" % [hp - h.hp, t]); await secs(.1); check("and throws them", h.velocity.length() > 6. or h.position.distance_to(at(Vector2(-1.4, 2.), u.bed)) > 2., "%.1f m/s" % h.velocity.length())
	# luggage
	put(at(Vector2(3., 0), u.floor + .1)); h._safe = 1e9; var m := foe("snapcase", at(Vector2(10., 6.), 0.)); t = await until(func(): h._safe = 1e9; return m.position.distance_to(h.position) < 2.2, 25.); check("luggage comes down after you", m.position.distance_to(h.position) < 2.5, "%.0f s, at %s" % [t, m.position.snapped(Vector3.ONE * .1)]); put(at(Vector2(13.5, 7.), .1)); h._safe = 1e9; t = await until(func(): h._safe = 1e9; return m.position.y > -.3 and m.position.distance_to(h.position) < 3., 30.); check("and up again", m.position.distance_to(h.position) < 3.2 and m.position.y > -.3, "%.0f s, at %s" % [t, m.position.snapped(Vector3.ONE * .1)])
	m.queue_free(); g.monsters.clear(); var j := foe("snapcase", at(Vector2(4., 0), u.floor)); put(b.foot + b.out * 2.4 + Vector3.UP * .05); h._safe = 1e9; t = await until(func(): h._safe = 1e9; return j.position.y > 5.5, 20.); check("it knows about the trunks", j.position.y > 5.5, "%.0f s, at %s" % [t, j.position.snapped(Vector3.ONE * .1)]); j.queue_free(); g.monsters.clear()
	var f := foe("hatbox", at(Vector2(8., 9.), 3.)); put(at(Vector2(4., 0), u.floor + .1)); t = await until(func(): h._safe = 1e9; return f.position.y < -2. and Arena.is_under(f.position) and f.position.distance_to(h.position) < 7., 20.); check("what flies finds the hole", f.position.y < -2. and Arena.is_under(f.position), "%.0f s, at %s" % [t, f.position.snapped(Vector3.ONE * .1)]); f.queue_free(); g.monsters.clear()
	var k := foe("trunk", at(Vector2(-1.4, 0), u.bed)); k.state = Monster.STUN; k.stun_for = 99.; put(at(Vector2(6., 6.), u.floor + .1)); t = await until(func(): h._safe = 1e9; return k.hp < 1e6 - 50., 40.); check("and the train doesn't mind who it hits", k.hp < 1e6 - 50., "%.0f" % (1e6 - k.hp))
func _life() -> void:
	# everything that swings: it moves when it's moved, comes to rest, and stays in one piece
	var arena: Arena = g.arena; check("things hang in the yard", arena._springs.size() >= 30, arena._springs.size()); put(at(Vector2(4., 7.), Arena.u.floor + .05), atan2(-Arena.train_way().x, -Arena.train_way().z)); await secs(.9); var sp: Spring = h._springs; check("and on the knight", sp.joints.size() == 14, sp.joints.size())
	var way := func() -> Array: return sp.joints.map(func(j): return j.n.basis.get_rotation_quaternion())
	var still: Array = way.call(); h.move = Vector2(0, -1); await secs(.6); var run: Array = way.call(); var most_ := 0.; for i in run.size(): most_ = maxf(most_, still[i].angle_to(run[i]))
	h.move = Vector2.ZERO; check("they stream out behind somebody running", most_ > .25, "%.0f degrees" % rad_to_deg(most_))
	var bent := 0.; var broken := 0; var n := 0; var t0 := Time.get_ticks_msec(); var frames := Engine.get_frames_drawn()
	for kind in ["snapcase", "purse", "hatbox", "duffel", "trunk", "hamper", "wardrobe", "fitting", "coat"]: var m := foe(kind, Vector3(randf_range(-9, 9), 0, randf_range(8, 12))); check("%s has something that swings" % kind, m._springs.joints.size() > 0, m._springs.joints.size())
	for i in 90:
		h._safe = 1e9; await get_tree().process_frame; if i % 30 == 5: Fx.ring(g, h.position, 4., "gold:2")
		for m in g.monsters.values(): for j in m._springs.joints: n += 1; if not j.tip.is_finite() or absf(j.n.basis.determinant() - 1.) > .02 or j.xf.origin.distance_to(j.tip) > j.long * 1.05: broken += 1
		for s in arena._springs: for j in s.spring.joints: if not j.tip.is_finite(): broken += 1
	check("not one of them comes apart", broken == 0, "%d looks" % n); print("UNDER       %.0f frames a second with all of them about" % ((Engine.get_frames_drawn() - frames) * 1000. / (Time.get_ticks_msec() - t0))); clear(); g.monsters.clear()
	var cloth: Dictionary = {}; for s in arena._springs: if str(s.spring.joints[0].n.name).begins_with("SpCloth"): cloth = s
	var j0: Spring.Joint = cloth.spring.joints[0]; await secs(.3); var tip := j0.tip; Arena.blast(cloth.at + Vector3(0, -.3, 2.), 6., 30.); await secs(.25); check("a blast swings the washing", j0.tip.distance_to(tip) > .06, "%.2f m" % j0.tip.distance_to(tip))
	var lamp: Spring.Joint = null; for s in arena._springs: if str(s.spring.joints[0].n.name).begins_with("SpLamp_s"): lamp = s.spring.joints[0]
	var most := 0.; g.camera.global_position = lamp.tip; put(at(Vector2(4.8, 2.), Arena.u.floor + .1)); var rest := lamp.xf.origin + Vector3.DOWN * lamp.long; var q := 0.
	while q < 34. and most < .1: await get_tree().process_frame; q += get_process_delta_time(); h._safe = 1e9; most = maxf(most, lamp.tip.distance_to(rest))
	check("the train swings the lamps", most > .1, "%.2f m" % most)
	var one := Actor.new(-1.); add_child(one); for who in ["loomis", "stamps", "dell", "coat", "it", "fitting"]: one.be(who); check("%s too" % who, one._springs.joints.size() > 0, one._springs.joints.size())
	one.queue_free()
func _trace() -> void:   # where a bag goes on its way up
	put(at(Vector2(13.5, 7.), .1)); var m := foe("snapcase", at(Vector2(4., 0), Arena.u.floor)); var t := 0.
	while t < 22. and m.position.distance_to(h.position) > 2.5:
		for i in 30: await get_tree().physics_frame; h._safe = 1e9
		t += .5; var l := Arena.under_local(m.position); print("UNDER       %.1f s: u %.1f w %.1f y %.1f, zone %d of %d, %s" % [t, l.x, l.y, m.position.y, Arena.zone_under(m.position, .6), Arena.STAIR, ["emerge", "chase", "windup", "strike", "recover", "leap", "stun", "flung", "dead"][m.state]])
func _figures() -> void:   # close enough to see what swings
	var way := atan2(-Arena.train_way().x, -Arena.train_way().z); put(at(Vector2(4.2, 7.2), Arena.u.floor + .05), way); g.pitch = .02; h._safe = 1e9; h.move = Vector2(0, -1); await secs(.6); await photo("f_run"); h.move = Vector2.ZERO; await secs(.3); h.yaw = way + 1.25; await secs(.5); await photo("f_side"); h._springs.kick(Vector3(4, 3, 3)); await secs(.1); await photo("f_side2"); var x := 0
	for kind in ["snapcase", "hatbox", "duffel", "trunk", "hamper", "wardrobe", "fitting", "coat"]:
		var m := foe(kind, h.position + Arena.train_way() * (2.6 + (2.6 if x in [5, 6] else 0.)) + Arena.under_world(Vector2(-1.1, 0), 1.2 if kind == "hatbox" else 0.)); m.stun_for = 99.; m.go(Monster.STUN); m.yaw = way + PI - .5; h.position = at(Vector2(4.2, 1.5), Arena.u.floor + .05); m.position = h.position + Arena.train_way() * (2.6 + (2.8 if x in [5, 6] else 0.)) + Arena.under_world(Vector2(-1.1, 0), 1.2 if kind == "hatbox" else 0.); await secs(.5); m._springs.kick(Vector3(3, 3, 4)); await secs(.12); await photo("f_%d_%s" % [x, kind]); m.queue_free(); g.monsters.clear(); x += 1; await secs(.05)
## Onto the escalator from every place somebody might come from, at a run and at a stroll.
func _walk() -> void:
	var u: Dictionary = Arena.u; var inward := Arena.under_world(Vector2(-1, 0), 0.); var down := atan2(-inward.x, -inward.z); var stuck := []
	for from in [18.3, 17.3, 16.9]: for w in [-1.3, -.85, -.4]: for fast in [1., .45]:
		put(at(Vector2(from, w), .05), down); h._safe = 1e9; await secs(.12); h.move = Vector2(0, -fast); var t := await until(func(): return h.position.y < -.8, 3.); h.move = Vector2.ZERO; var l := Arena.under_local(h.position); if h.position.y > -.8: stuck.append("from %.1f, %.1f at %.0f%%: stopped at %.2f, %.2f, %.2f up" % [from, w, fast * 100., l.x, l.y, h.position.y])
	check("from everywhere at the top", stuck.is_empty(), "\n      ".join(stuck)); stuck = []
	for from in [5.5, 6.8]: for w in [.4, .85, 1.3]: for fast in [1., .45]:
		put(at(Vector2(from, w), u.floor + .05), down + PI); h._safe = 1e9; await secs(.12); h.move = Vector2(0, -fast); await until(func(): return h.position.y > u.floor + 1.2, 4.); h.move = Vector2.ZERO; var l := Arena.under_local(h.position); if h.position.y < u.floor + 1.2: stuck.append("from %.1f, %.1f at %.0f%%: stopped at %.2f, %.2f" % [from, w, fast * 100., l.x, l.y])
	check("and at the bottom", stuck.is_empty(), "\n      ".join(stuck)); stuck = []
	for w in [.4, .85, 1.3]:
		put(at(Vector2(13.5, w), -2.), down + PI); h._safe = 1e9; await secs(3.6); var l := Arena.under_local(h.position); if h.position.y < -.15: stuck.append("at %.1f: stopped at %.2f, %.2f up" % [w, l.x, h.position.y])
	check("and it sets you down at the top by itself", stuck.is_empty(), "\n      ".join(stuck))
func _speed() -> void:   # with --disable-vsync --max-fps 0
	for q in [["the yard", Vector3(9., .05, 9.), .8], ["two trunks in view", Vector3(3., .05, 5.5), PI - .35], ["the station, and one trunk", at(Vector2(4., 6.5), Arena.u.floor + .05), atan2(-Arena.train_way().x, -Arena.train_way().z)]]:
		put(q[1], q[2]); g.pitch = .1; h._safe = 1e9; await secs(.6); var n := Engine.get_frames_drawn(); var t := Time.get_ticks_msec(); await secs(2.); print("UNDER       %.0f frames a second: %s" % [(Engine.get_frames_drawn() - n) * 1000. / (Time.get_ticks_msec() - t), q[0]])
	for i in 16: foe(["snapcase", "trunk", "duffel", "hatbox"][i % 4], Vector3(cos(i * .4) * 9., 0, sin(i * .4) * 9.))
	put(Vector3(9., .05, 9.), .8); await secs(.5); var n := Engine.get_frames_drawn(); var t := Time.get_ticks_msec(); h._safe = 1e9; await secs(2.); print("UNDER       %.0f frames a second: the yard with sixteen bags" % ((Engine.get_frames_drawn() - n) * 1000. / (Time.get_ticks_msec() - t)))
func _outside() -> void:   # the tunnel from over the valley, with the train coming out of the fog
	put(at(Vector2(17.8, 6.), .05)); await secs(.3); g.set_process(false); g.camera.global_position = at(Vector2(-15., 40.), -1.5); g.camera.look_at(at(Vector2(0., 14.), -4.)); await _train_gone(); while Arena.train_at(Net.now()) > 40. or Arena.train_at(Net.now()) < -27.: h._safe = 1e9; await get_tree().process_frame
	await photo("o_1"); await secs(.5); await photo("o_2")
func _steer(to: Vector3, close := .5, most := 6., pitch := -.12) -> void:
	var t := 0.
	while t < most and Vector2(to.x - h.position.x, to.z - h.position.z).length() > close:
		var want := atan2(h.position.x - to.x, h.position.z - to.z); g.yaw = lerp_angle(g.yaw, want, .09); g.pitch = lerpf(g.pitch, pitch, .06); h.move = Vector2(0, -1).rotated(angle_difference(want, g.yaw)); await get_tree().physics_frame; t += get_physics_process_delta_time()
	h.move = Vector2.ZERO
func _pan(yaw: float, pitch: float, t: float) -> void: var n := int(t * 60.); for i in n: g.yaw = lerp_angle(g.yaw, yaw, .06); g.pitch = lerpf(g.pitch, pitch, .06); await get_tree().physics_frame
## All of it in one go, to be filmed:  --write-movie x.png --fixed-fps 30 -- --lab --solo --under=tour
func _tour() -> void:
	Sfx.sound = .9; Sfx.music = .35; h._safe = 1e9; var u: Dictionary = Arena.u; var way := atan2(-Arena.train_way().x, -Arena.train_way().z); var n := Arena.under_world(Vector2(-1, 0), 0.); var down := atan2(-n.x, -n.z); put(at(Vector2(18.4, .9), .05), down); h._safe = 1e9; g.pitch = -.12
	while fposmod(Net.now(), Arena.data.train.period) < 18. or fposmod(Net.now(), Arena.data.train.period) > 18.4: h._safe = 1e9; await get_tree().process_frame
	print("TOUR from picture %d" % Engine.get_frames_drawn()); await _pan(down, -.12, 1.); await _steer(at(Vector2(17.3, -.85), 0.), .3, 3., -.16); g.yaw = down; h.move = Vector2(0, -1); await until(func(): return Arena.under_local(h.position).x < 15.9, 2.); h.move = Vector2.ZERO; await _pan(down, -.2, 2.2); await _pan(down + .18, -.04, 2.6); await until(func(): return h.position.y < u.floor + .15, 4.)
	await _steer(at(Vector2(3.6, 1.8), 0.), .4, 3., .0); await _pan(way + PI - .12, .03, 1.2); while Arena.train_at(Net.now()) > 40. or Arena.train_at(Net.now()) < -12.: await get_tree().process_frame
	await _pan(way + PI - .3, .05, 1.8); var a: Dictionary = Doors.all[0]; var b: Dictionary = Doors.all[1]
	await _steer(at(Vector2(5., -3.2), 0.), .7, 3., .0); await _pan(atan2(a.out.x, a.out.z), -.02, .6); await _pan(atan2(a.out.x, a.out.z), -.03, .8); h.move = Vector2(0, -1); await until(func(): return h.position.y > 5., 2.); await secs(.38); h.move = Vector2.ZERO; await secs(1.); g.yaw = atan2(-b.out.x, -b.out.z); await _pan(g.yaw, -.35, .5); h.move = Vector2(0, -1); await until(func(): return h.position.y < 5.7, 2.); h.move = Vector2.ZERO
	await until(func(): return h.position.distance_to(Doors.all[3].foot) < 3., 2.); g.pitch = -.12; await until(func(): return h._on_floor, 3.); await secs(.5)
	for i in 4: var m := foe(["snapcase", "duffel", "snapcase", "hamper"][i], h.position + Vector3(cos(i * 1.4) * 4.5, 0, sin(i * 1.4) * 4.5)); m.hp = 40.; m.top_hp = 40.; m.position = Arena.nearest(0, m.position, 1.)
	for i in 14:
		var m: Monster = h.near(30.); if m: var want := atan2(h.position.x - m.position.x, h.position.z - m.position.z); h.look = want; for k in 12: g.yaw = lerp_angle(g.yaw, want, .12); h.move = Vector2(0, -1).rotated(angle_difference(want, g.yaw)) if m != null and is_instance_valid(m) and m.position.distance_to(h.position) > 2.2 else Vector2.ZERO; await get_tree().physics_frame
		h.attack_now = true; await secs(.12)
	h.move = Vector2.ZERO; await secs(1.2)
func _look() -> void:
	var u: Dictionary = Arena.u; g.hud._lines.clear(); h._safe = 1e9
	var shot := func(n: String, p: Vector3, yaw: float, pitch: float, wait := .5) -> void: put(p, yaw); h._safe = 1e9; g.pitch = pitch; g.hud._lines.clear(); await secs(wait); await photo(n)
	var out := atan2(-Arena.under_world(Vector2(1, 0), 0).x, -Arena.under_world(Vector2(1, 0), 0).z); var way := atan2(-Arena.train_way().x, -Arena.train_way().z)
	await shot.call("0_hole", at(Vector2(18.2, .3), .05), out + PI, -.25); await shot.call("1_stair", at(Vector2(13., -.85), -1.), out + PI, -.1); await shot.call("2_platform", at(Vector2(7., 1.), u.floor + .05), out + PI + .5, .05); await shot.call("3_along", at(Vector2(4., 6.5), u.floor + .05), way, .02); var a: Dictionary = Doors.all[0]; var b: Dictionary = Doors.all[1]; await shot.call("4_trunk", a.foot + a.out * 4.5 + a.at.basis.x * 1.2 + Vector3.UP * .05, atan2(a.out.x, a.out.z) - .1, -.05)
	put(a.foot + a.out * 1.2 + Vector3.UP * .05, atan2(a.out.x, a.out.z)); g.pitch = -.05; h.move = Vector2(0, -1); await until(func(): return h.position.y > 5., 2.); await photo("5_through"); await secs(.12); await photo("6_through"); h.move = Vector2.ZERO; await secs(.7); await photo("7_tank"); var c: Dictionary = Doors.all[2]; await shot.call("8_floor", c.at.origin + Vector3(2.4, -.25, 1.8), .95, -.35); await shot.call("9_cars", Vector3(3., .05, 5.5), PI - .35, .18)
	await shot.call("a_washing", Vector3(-2., .05, -16.7), -1.68, .16); g.yaw = way + PI; put(at(Vector2(3.4, -3.), u.floor + .05), way + PI); g.pitch = .0; while Arena.train_at(Net.now()) > 40. or Arena.train_at(Net.now()) < -9. or Arena.train_at(Net.now()) > 12.: h._safe = 1e9; await get_tree().process_frame
	await photo("b_train"); await secs(.35); await photo("c_train"); print("UNDER       %.0f frames a second in the station" % Engine.get_frames_per_second())
