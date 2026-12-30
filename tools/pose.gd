extends Node
## Sets up moments to take pictures of:  -- --lab --solo --pose=parry|boss|crowd|leap|crew --dir=...
const TURN := -PI * .75
var g: Node
static func _r(v: Vector3) -> Vector3: return v.rotated(Vector3.UP, TURN)
func _ready() -> void:
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.phase == 0: await get_tree().process_frame
	g = get_tree().current_scene; var L: Node = get_parent(); var what: String = Net.args.pose; g.round_number = {boss = 5, crowd = 6, parry = 1, leap = 2, acts = 10, fx = 1}.get(what, 1); await get_tree().create_timer(.5).timeout
	for id in Net.args.get("kit", "porter,compass,ember").split(","): var s: Array = L._spot(g.pack, id); if not s.is_empty(): g.pack.place({id = id, level = 1, turns = s[1]}, s[0])
	g.ready_up(true); await get_tree().create_timer(.4).timeout; var h: Hero = g.me(); g._queue = [{at = 1e9, kind = "snapcase"}]; g.hud._banner_age = 9.; g.hud._clue_age = 1. if what in ["boss", "leap"] else 99.
	h.held = maxi(0, h.stats.swords.size() - 1) if what != "parry" else 0; h._safe = 0.; var m: Monster
	match what:
		"parry":
			h.fresh(_r(Vector3(11.4, .05, .7))); g.yaw = 1.75 + TURN; g.pitch = -.08; await get_tree().create_timer(.7).timeout; h._safe = 0.; m = _foe("snapcase", h.position + _r(Vector3(-1.5, 0, -.75))); m.go(Monster.WINDUP); m.target = h; await get_tree().create_timer(.42).timeout; h.look = atan2(h.position.x - m.position.x, h.position.z - m.position.z); h.block_down = true; await _until(func(): return m.state == Monster.STUN, 1.); await _shoot("1"); await get_tree().create_timer(.25).timeout; await _shoot("2")
		"fx":
			await get_tree().create_timer(1.).timeout; h.fresh(_r(Vector3(12.6, .05, 1.6))); g.yaw = 1.55 + TURN; g.pitch = -.06; h.look = 1.55 + TURN; h._safe = 1e9; h.held = 1; m = _foe("trunk", _r(Vector3(9.7, 0, .7))); m.hp = 1e5; m.top_hp = 1e5
			for n in 3: h.attack_now = true; await _until(func(): return h._swing_shown > h._swing_long * [.4, .4, .46][n], 1.); await _shoot(str(n)); await get_tree().create_timer(.22).timeout
			await get_tree().create_timer(1.).timeout; h.attack_now = true; await _until(func(): return g._drawing, 1.); g._drawn_for = -9.; await _shoot("3"); Look.impact(.5); await _shoot("4"); g._drawn_for = 1.; await get_tree().create_timer(.8).timeout
			m.blow(5., Vector3.ZERO, 6., .4, 0., 1); m.stun_for = 99.; m.go(Monster.STUN); h.move = Vector2(1, 0); h.dash_now = true; await get_tree().create_timer(.1).timeout; await _shoot("5"); h.move = Vector2.ZERO
			h.position = _r(Vector3(12.6, .05, 1.6)); await get_tree().create_timer(.4).timeout; h.look = 1.55 + TURN; m.hp = 1.; g.strike([{id = m.id, dmg = 50., push = _r(Vector3(-8, 3, 0)), burn = 0., slow = 0., stun = 0., crit = true}], "hit_big"); await get_tree().create_timer(.16).timeout; await _shoot("6")
			g._set_act(3); m = _foe("coat", _r(Vector3(10.0, 0, .3))); m.target = h; await get_tree().create_timer(.9).timeout; m.attack = Monster.CUT; m.go(Monster.WINDUP); await _until(func(): return m.state == Monster.STRIKE, 2.); await get_tree().create_timer(.05).timeout; await _shoot("7")
		"impact":   # with --write-movie: three great blows, in three rounds' colours, every frame of them
			h._safe = 1e9; h.fresh(_r(Vector3(12.6, .05, 1.6))); g.yaw = 1.55 + TURN; g.pitch = -.06; h.look = 1.55 + TURN; m = _foe("trunk", _r(Vector3(9.7, 0, .7))); m.hp = 1e5; m.top_hp = 1e5
			for r in [1, 5, 7]: g.round_number = r; await get_tree().create_timer(1.7).timeout; print("POSE IMPACT %d %d" % [r, Engine.get_frames_drawn()]); g.impact(m.chest(), 2)
			await get_tree().create_timer(.6).timeout
		"acts":
			_foe("wardrobe", _r(Vector3(7.4, .3, .4))); h.fresh(_r(Vector3(12.6, .05, 1.6))); g.yaw = 1.5 + TURN; g.pitch = .02; h._safe = 1e9; g.boss().position = _r(Vector3(7.4, .3, .4)); g.boss().take(1e9, 1); await get_tree().create_timer(3.1).timeout; await _shoot("0"); await _until(func(): return g.boss() != null, 5.); m = g.boss(); m.target = h
			for n in 3:
				g.dress(m, n); m.position = _r(Vector3(7.6, .3, -1.5)); m._chain.clear(); h.position = _r(Vector3(12.6, .05, 1.6)); h.look = 1.5 + TURN; g.yaw = 1.5 + TURN; g.hud._lines.clear(); await get_tree().create_timer(.3).timeout; m.attack = [Monster.CHARGE, Monster.FAN, Monster.CUT][n]; m.go(Monster.WINDUP)
				if n == 2: m.position = _r(Vector3(9.0, 0, -1.4))
				await _until(func(): return m.state == Monster.STRIKE, 2.); await get_tree().create_timer([.05, .22, .07][n]).timeout; await _shoot(str(n + 1))
			m.take(1e9, 1); await get_tree().create_timer(4.6).timeout; await _shoot("4"); await _until(func(): return g.boss() != null, 5.); m = g.boss(); m.target = h; await get_tree().create_timer(1.3).timeout; m.position = _r(Vector3(9.6, 0, -.7)); h.position = _r(Vector3(12.6, .05, 1.6)); g.pitch = -.03; m.attack = Monster.LUNGE; m._chain.clear(); m.go(Monster.WINDUP); await get_tree().create_timer(.4).timeout; await _shoot("5")
			m.position = _r(Vector3(10.2, 0, -.2)); m.attack = Monster.CUT; m._chain.clear(); m.go(Monster.WINDUP); await _until(func(): return m.state == Monster.STRIKE, 2.); await get_tree().create_timer(.06).timeout; await _shoot("6"); m.blow(5., Vector3.ZERO, 0., 0., 1.7, 1); await get_tree().create_timer(.5).timeout; await _shoot("7")
		"office":
			h._safe = 1e9; h.fresh(Vector3(4.4, .05, -17.5)); h.look = 0.; g.yaw = 0.; g.pitch = .02; await _until(func(): return fmod(Net.now(), 19.) < 10. and fmod(Net.now(), 19.) > 2., 14.); await _shoot("1"); await _until(func(): return fmod(Net.now(), 19.) > 14.8, 16.); await _shoot("2")
		"boss":
			h.fresh(_r(Vector3(14.6, .05, 2.0))); g.yaw = 1.62 + TURN; g.pitch = .06; _foe("wardrobe", _r(Vector3(7.6, .3, 0))); _foe("snapcase", _r(Vector3(10.6, 0, 3.4))); _foe("hatbox", _r(Vector3(9.4, 3.6, -3.2))); await get_tree().create_timer(1.6).timeout; for q in g.monsters.values(): if q.kind == "wardrobe": q.attack = Monster.SLAM; q.target = h; q.go(Monster.WINDUP)
			h.block_down = true; await get_tree().create_timer(.6).timeout; await _shoot("1"); await get_tree().create_timer(.55).timeout; await _shoot("2")
		"crowd":
			h.fresh(Vector3(-11.6, .05, 10.6)); g.yaw = -.83; g.pitch = -.2; var i := 0; for k in ["snapcase", "trunk", "duffel", "hatbox", "hamper", "snapcase", "purse", "hatbox"]: _foe(k, h.position + Vector3(sin(-g.yaw + (i - 3.5) * .27), 0, -cos(-g.yaw + (i - 3.5) * .27)) * (4.2 + 1.7 * (i % 3)) + Vector3.UP * (2.2 if k == "hatbox" else 0.)); i += 1
			await get_tree().create_timer(1.2).timeout; for q in g.monsters.values(): if q.kind == "trunk" or q.kind == "duffel": q.attack = 1; q.target = h; q.go(Monster.WINDUP)
			h.attack_now = true; await get_tree().create_timer(.17).timeout; await _shoot("1"); await get_tree().create_timer(.4).timeout; await _shoot("2")
		"leap":
			h.fresh(Vector3(0, 4.6, 0)); g.yaw = deg_to_rad(20.); g.pitch = -.22; _foe("snapcase", Vector3(-4.5, 6.05, -12.4)); _foe("hatbox", Vector3(2, 7.6, -9)); await get_tree().create_timer(.5).timeout; h.look = g.yaw; h.jump_down = true; h.move = Vector2(0, -1); h.jump_now = true; await get_tree().create_timer(.42).timeout; h.jump_now = true; await get_tree().create_timer(.22).timeout; await _shoot("1"); await get_tree().create_timer(.4).timeout; await _shoot("2")
	get_tree().quit()
func _foe(k: String, at: Vector3) -> Monster: g.call_up(k, at); var m: Monster = g.monsters[g._next_id - 1]; m.position = at; m.yaw = atan2(at.x - g.me().position.x, at.z - g.me().position.z); m.stun_for = 99.; m.go(Monster.STUN); m._figure.scale = Vector3.ONE; return m
func _until(f: Callable, most: float) -> void: while most > 0. and not f.call(): await get_tree().process_frame; most -= get_process_delta_time()
func _shoot(n: String) -> void: Studio.it.hurry(); await get_tree().process_frame; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/p_%s_%s.png" % [Net.args.dir, Net.args.pose, n])
