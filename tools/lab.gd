extends Node
## Checks, left out of the export. Start with -- --lab and any of:
##   --bot        plays by itself: buys, packs, fights, blocks, plunges, gets friends up
##   --secs=60    stops then and prints a RESULT line      --shots=5,12  --dir=...  --tag=x   saves pictures
##   --round=5    begins at a round                        --speed=4     runs time faster (alone only)
##   --die=12     goes down then, to see whether a friend helps
##   --kit=ember,file,...   puts these in the pack         --gold=99     --safe     can't be hurt
var began := 0.
var shots := []
var _told := 0.
var _think := 0.
var _packed := -1
var _done := false
var _rng := RandomNumberGenerator.new()
var log := {}
var _slow := 0
var _frames := 0
var _jumped := 0.
var _set := {}
var _acted := 1
var _downed := false
var _wood := ""
var _wood_for := 0.
var _seen := ""
var _saw := 0.

func _ready() -> void:
	name = "Lab"; began = Net.clock(); _rng.seed = int(Net.args.get("seed", 3))
	if Net.args.has("drill"): add_child(load("res://tools/drill.gd").new())
	for t in Net.args.get("shots", "").split(",", false): shots.append(float(t))
	if Net.args.has("burst"): add_child(load("res://tools/burst.gd").new())
	if Net.args.has("pose"): add_child(load("res://tools/pose.gd").new())
	if Net.args.has("acts"): add_child(load("res://tools/acts.gd").new())
	if Net.args.has("menus"): add_child(load("res://tools/menus.gd").new())
	if Net.args.has("table"): add_child(load("res://tools/table.gd").new())
	if Net.args.get("online", "") in ["open", "shut", "logic"]: add_child(load("res://tools/online.gd").new())
	if Net.args.has("under"): add_child(load("res://tools/under.gd").new())
	if Net.args.has("winter"): add_child(load("res://tools/winter.gd").new())
	if Net.args.has("feet"): add_child(load("res://tools/feet.gd").new())
	if Net.args.has("evening"): add_child(load("res://tools/evening.gd").new())
	if Net.args.has("blades"): add_child(load("res://tools/blades.gd").new())
	if Net.args.has("cast"): add_child(load("res://tools/cast.gd").new())
	if Net.args.has("show"): add_child(load("res://tools/show.gd").new())
	if Net.args.has("shrine"): add_child(load("res://tools/shrine.gd").new())
	if Net.args.has("town"): add_child(load("res://tools/town.gd").new())
	if Net.args.has("thu"): add_child(load("res://tools/thursday.gd").new())
	if Net.args.has("rail"): add_child(load("res://tools/rail.gd").new())
	if Net.args.has("fun"): add_child(load("res://tools/fun.gd").new())
	if Net.args.has("reel"): add_child(load("res://tools/reel.gd").new())
	if Net.args.has("ride"): add_child(load("res://tools/ride.gd").new())
	if Net.args.has("pads"): add_child(load("res://tools/pads.gd").new())
	if Net.args.has("tales"): add_child(load("res://tools/tale.gd").new())
	if Net.args.has("eos"): _eos()
	if Net.args.has("speed"): Engine.time_scale = float(Net.args.speed); Engine.physics_ticks_per_second = int(60 * Engine.time_scale); Engine.max_physics_steps_per_frame = 64   # the same size of step, only more of them
## The real service, as far as one PC can go: sign in, open a lobby, and find it again from outside.
func _eos() -> void:
	await get_tree().create_timer(1.).timeout
	await Net.host(); print("LAB EOS mode %s, code %s, signed in %s" % [Net.mode, Net.code, HAuth.product_user_id != ""])
	for i in 3:
		await get_tree().create_timer(3.).timeout
		var all := await HLobbies.search_by_bucket_id_async(Net.BUCKET); print("LAB EOS after %d s the list has %d games, %s" % [i * 3 + 3, all.size(), EOS.result_str(HLobbies.last_result)])
		if not all.is_empty(): break
	for l in await HLobbies.search_by_bucket_id_async(Net.BUCKET): print("LAB EOS the list has %s by %s, %d of %d, %s" % [l.lobby_id, l.get_attribute_value("host", "?"), l.max_members - l.available_slots, l.max_members, "this one" if l.lobby_id == Net.code else "another"])
	var f := await HLobbies.search_by_lobby_id_async(Net.code); print("LAB EOS found by its code: %d, same owner %s; peer status %d, id %d" % [f.size(), not f.is_empty() and f[0].owner_product_user_id == HAuth.product_user_id, multiplayer.multiplayer_peer.get_connection_status(), multiplayer.get_unique_id()])
	print("LAB EOS nat %d" % await HP2P.get_nat_type_async()); await Net.quit()
func game() -> Node: return get_tree().current_scene
func note(k: String) -> void: log[k] = log.get(k, 0) + 1
func drives(h: Hero) -> bool:
	if Net.args.has("tales"): return true
	if Net.args.has("drill") or Net.args.has("feet") or Net.args.has("evening") or Net.args.has("pose") or Net.args.has("acts") or Net.args.has("burst") or Net.args.has("under") or Net.args.has("ride") or Net.args.has("blades") or Net.args.has("cast") or Net.args.has("show") or Net.args.has("winter") or Net.args.has("shrine") or Net.args.has("town") or Net.args.has("thu") or Net.args.has("rail") or not Net.args.get("fun", "keys") in ["keys", "hands", "music"] or Net.args.has("reel") and Net.args.reel != "guest": return true
	if not Net.args.has("bot"): return false
	_play(h, get_physics_process_delta_time()); return true
func _play(h: Hero, dt: float) -> void:
	var g := game(); h.move = Vector2.ZERO; h.block_down = false; h.jump_down = true
	if not g.fighting() or h.down: return
	for o in g.heroes.values(): if o.down and o != h and g.seats[o.peer].playing and o.position.distance_to(h.position) < 30.: _go(h, o.position, 1.2); return
	var m: Monster = h.near(60.); _think -= dt
	if m == null: return
	var d: Vector3 = m.position - h.position; var flat := Vector2(d.x, d.z).length(); g.yaw = atan2(-d.x, -d.z); h.look = g.yaw
	for o in g.monsters.values(): if o.state == Monster.WINDUP and o.position.distance_to(h.position) < 4.5 and o.attack != Monster.SPIT: g.yaw = atan2(h.position.x - o.position.x, h.position.z - o.position.z); h.look = g.yaw; h.block_down = o.clock > o.wind() * _rng.randf_range(.72, .95); if o.attack == Monster.SLAM and o.clock > o.wind() * .85: h.jump_now = true; break
	# --deft=70: seven times in ten the shield goes up just as the blow comes, which is a parry
	if Net.args.has("deft"):
		if h.block_down and not _set.get("on", false): h.block_down = false
		_set.on = false
		for o in g.monsters.values():
			if not o.state in [Monster.WINDUP, Monster.STRIKE] or o.attack in [Monster.SPIT, Monster.FAN, Monster.WHISTLE, Monster.CALL, Monster.DROP] or o.position.distance_to(h.position) > 6.5: continue
			if _set.get(o.id, -1) != o.strike * 100 + o.attack and o.state == Monster.WINDUP: _set[o.id] = o.strike * 100 + o.attack; _set[-o.id] = _rng.randf() * 100. < float(Net.args.deft)
			if _set.get(-o.id, false) and (o.state == Monster.STRIKE and o.clock < .3 or o.state == Monster.WINDUP and o.clock > o.wind() - .05): g.yaw = atan2(h.position.x - o.position.x, h.position.z - o.position.z); h.look = g.yaw; h.block_down = true; _set.on = true
			elif _set.get(-o.id, false) and o.state == Monster.WINDUP and o.boss() and o.clock > o.wind() * .25: return   # hold back and wait for it
	for w in g.waves: var r: float = (Net.now() - w.at) * w.speed; var l := Vector2(h.position.x - w.from.x, h.position.z - w.from.z).length(); if l - r > .3 and l - r < 2.2: h.jump_now = true
	if h.block_down: return
	_go(h, m.position, h.sword().reach * .7 + m.k.r)
	if flat < h.sword().reach + m.k.r and absf(d.y) < 2.:
		if not Net.args.has("beat"): h.attack_now = true
		elif h.on_beat() and h._riposte <= 0.:
			if h._since > h._beat_at - .02 and not _set.get("kept", false): _set.kept = true; h.attack_now = _rng.randf() * 100. < float(Net.args.beat)
		else:
			_set.kept = false
			if h.beat() < 0. and h._swing < 0. or h._riposte > 0.: h.attack_now = true
	if h.position.y > 1.8 and not h.is_on_floor() and flat < 2.5 and d.y < -1.5: h.plunge_now = true
	if h.hp < h.top_hp * .4 and flat < 3. and _rng.randf() < .02: h.dash_now = true
func _go(h: Hero, to: Vector3, near: float) -> void:
	var d := to - h.position; var flat := Vector2(d.x, d.z); if flat.length() < near and absf(d.y) < 1.6: return
	if Town.here(h.position) and Town.side_at(h.position) == Town.side_at(to) and h.position.y < -4.: var q := Town.route(h.position, Town.nearest(Town.base(to), to, .6), .5); flat = Vector2(q.x - h.position.x, q.z - h.position.z)   # round the houses
	h.move = flat.normalized().rotated(h.look) if flat.length() > .3 else Vector2.ZERO
	if (d.y > 1. and flat.length() < 6. or h.is_on_wall()) and Net.clock() > _jumped: h.jump_now = true; _jumped = Net.clock() + .36
func _pack_up(g: Node) -> void:
	var p: Pack = g.pack; var how: String = Net.args.get("learn", "none"); var some := ["wide", "coat", "pop", "eye", "ring", "still", "answer", "fuse", "feet", "lunch", "march", "arm", "bristle", "thunder", "hang", "start"] if how == "mix" else Skills.of(how) if how != "none" else []
	for k in some: p.learn(k)
	for n in 14:
		for i in p.offers.size():
			var o: Variant = p.offers[i]; if o == null or p.price(o.id) > p.gold: continue
			for t in p.things: if t.id == o.id and t.level == 1: p.gold -= p.price(o.id); t.level += 1; p.offers[i] = null; o = null; note("pressed"); break
			if o == null: continue
			var spot := _spot(p, o.id); if spot.is_empty(): continue
			p.gold -= p.price(o.id); p.place({id = o.id, level = 1, turns = spot[1]}, spot[0]); p.offers[i] = null; note("bought")
		while p.stitches > 0:
			var c := []; for x in Pack.W: for y in Pack.H: if p.can_sew(Vector2i(x, y)): c.append(Vector2i(x, y))
			if c.is_empty(): break
			p.sew(c[_rng.randi_range(0, c.size() - 1)])
		if p.gold < p.reroll + 3 or not p.pay_for_roll(g.round_number, g.luck): break
func _spot(p: Pack, id: String) -> Array:
	for turns in 4: for y in Pack.H: for x in Pack.W: if p.fits({id = id, level = 1, turns = turns}, Vector2i(x, y)): return [Vector2i(x, y), turns]
	return []
var _was_waiting := false
var _was_mode := ""
var _went := false
var _was_in := false
var _shown_wait := false
## --vanish=20 pulls the plug then, without a word; --part=20 leaves by the menu; --break=20 loses the line for a moment and wants back in.
var _gold_then := 0
var _phase_then := 0
func _losses(g: Node, t: float) -> void:
	if g.phase != _phase_then and g.pack:
		if g.phase == g.FIGHT: _gold_then = g.pack.gold
		if g.phase == g.PAY and _phase_then == g.FIGHT: print("LAB GOLD round %d: %d picked up, %d paid, %d bags" % [g.round_number, g.pack.gold - _gold_then - g.earned.gold, g.earned.gold, g.total])
		_phase_then = g.phase
	if Net.mode != _was_mode: _was_mode = Net.mode; print("LAB MODE %s at %.1f, seat %s" % [Net.mode, t, g.seats[Net.id()].seat if g.seats.has(Net.id()) else "-"])
	if g.waiting != _was_waiting: _was_waiting = g.waiting; print("LAB %s at %.1f: phase %d round %d act %d lives %d, %d bags, %d left, %d players, host %s, clock %.1f, me %s hp %.0f gold %d" % ["STILL" if g.waiting else "GOES ON", t, g.phase, g.round_number, g.act, g.lives, g.monsters.size(), g.left, g.seats.size(), Net.is_host(), Net.now(), g.me().position.snapped(Vector3.ONE * .1) if g.me() else "gone", g.me().hp if g.me() else -1., g.pack.gold])
	if g.waiting and not _shown_wait and Net.args.has("dir"): _shown_wait = true; get_tree().create_timer(.9, true, false, true).timeout.connect(func(): _shot(-1.))
	if Net.args.has("again") and Net.mode == "menu" and not Net.busy and _was_in: _was_in = false; print("LAB TURNED OUT: ", Net.notice); await get_tree().create_timer(1.).timeout; await Net.join("x"); await get_tree().create_timer(1.).timeout; print("LAB TRIED AGAIN: %s, %s" % [Net.mode, Net.notice])
	if Net.mode == "client": _was_in = true
	if Net.args.has("chatter"): for s in g.seats.values(): Net.voice.pretend[s.uid] = s.seat != 1 or t > 9.   # as if they were talking, for pictures
	if Net.args.has("page") and t > float(Net.args.page): Net.args.erase("page"); g.pause(true); g.hud.menu.open("players")
	if Net.args.has("redo") and Net.is_host() and g.phase == g.OVER and t > float(Net.args.redo): Net.args.erase("redo"); print("LAB PLAYS AGAIN"); g.again()
	if _went: return
	if Net.args.has("kick") and t > float(Net.args.kick): for p in g.seats.keys(): if p != 1 and g.seats[p].name == Net.args.whom: _went = true; print("LAB SHOWS OUT ", g.seats[p].name); g.show_out(p)
	if Net.args.has("vanish") and (t > float(Net.args.vanish) if Net.args.vanish != "act" else g._next_act > 0. and g.boss() == null and g.hud.talk.on and g.hud.talk.at >= 1): print("LAB VANISHES: phase %d round %d act %d, %d bags, %d left, clock %.1f" % [g.phase, g.round_number, g.act, g.monsters.size(), g.left, Net.now()]); OS.kill(OS.get_process_id())
	if Net.args.has("part") and t > float(Net.args.part): _went = true; print("LAB PARTS: phase %d round %d act %d, %d bags, %d left, clock %.1f" % [g.phase, g.round_number, g.act, g.monsters.size(), g.left, Net.now()]); Net.leave("")
	if Net.args.has("fall") and t > float(Net.args.fall): _went = true; print("LAB FALLS OUT at %.1f" % t); Net.leave("The others went on without you", true)      # and --comeback, to see it find its own way back
	if Net.args.has("break") and t > float(Net.args["break"]): _went = true; print("LAB BREAKS at %.1f, round %d" % [t, g.round_number]); Net.gone(false)
var _heard := -1.
var _who_big := ""
## Goes through what's said as a player would, after --listen=N seconds of only listening.
func _listen(g: Node, t: float) -> void:
	if g.hud.talk.on:
		if _heard < 0.: _heard = t; print("LAB TALK begins at %.1f, round %d act %d" % [Net.now(), g.round_number, g.act])
		if t - _heard > float(Net.args.get("listen", 1.)): g.hud.talk.press()
	elif _heard >= 0.: _heard = -1.; print("LAB TALK over at %.1f" % Net.now())
	var k: String = g.boss().kind if g.boss() else ""; if k != _who_big: _who_big = k; print("LAB BIG %s at %.1f" % [k, Net.now()])
func _process(_d: float) -> void:
	_fins()
	var g := game(); var t := Net.clock() - began
	if g != null and "waiting" in g: _losses(g, t)
	if g != null and "phase" in g and g.phase != g.MENU and Net.args.has("tale") and not Net.args.has("tales") and not Net.args.has("reel"): _listen(g, t)
	if not shots.is_empty() and t >= shots[0]: var n: float = shots.pop_front(); _shot(n)
	if g == null or not "phase" in g or g.phase == g.MENU: _finish_if(t); return
	if Net.args.has("film"): _film(t)
	_frames += 1; if Performance.get_monitor(Performance.TIME_PROCESS) > .02: _slow += 1
	if not _done:
		_done = true
		if Net.is_host() and Net.args.has("round"): g.round_number = int(Net.args.round); g.pack.gold = 12 + 13 * (g.round_number - 1); g.pack.stitches = 2 * (g.round_number - 1)
		if Net.args.has("gold"): g.pack.gold = int(Net.args.gold)
		for id in Net.args.get("kit", "").split(",", false): var s := _spot(g.pack, id); if not s.is_empty(): g.pack.place({id = id, level = 1, turns = s[1]}, s[0])
		if Net.args.has("place"): var h: Hero = g.me(); if h: h.fresh(Vector3(0, 5, 0))
	if Net.args.has("die") and g.fighting() and t > float(Net.args.die) and g.me(): Net.args.erase("die"); g.me().position = Vector3(7.4, .05, 7.4); g.me()._safe = 0.; g.me()._lose(9999.); print("LAB DOWN at %.1f" % t); _downed = true
	if _downed and g.fighting() and g.me() and not g.me().down: _downed = false; print("LAB UP again at %.1f with %.0f health, round %d still on" % [t, g.me().hp, g.round_number])
	if g.me() and _seen != "%d %s" % [g.phase, g.in_fight()]: _seen = "%d %s" % [g.phase, g.in_fight()]; print("LAB PHASE %d at %.1f, round %d, in the fight %s, packing %s, monsters %d, players %d" % [g.phase, t, g.round_number, g.in_fight(), g.hud.packing(), g.monsters.size(), g.heroes.size()])
	if Net.args.has("watch") and g.fighting() and _frames % 120 == 0: for o in g.heroes.values(): if o.down: print("LAB WATCH %.1f %s is down at %s, I am at %s, %.1f apart, getting up %.2f, playing %s" % [t, o.title, o.position.snapped(Vector3.ONE * .1), g.me().position.snapped(Vector3.ONE * .1), o.position.distance_to(g.me().position), g.reviving(o.peer), g.seats[o.peer].playing])
	if Net.args.has("see") and g.fighting() and Net.now() > _saw + .25:
		_saw = Net.now(); for o in g.heroes.values(): print("SEE %.3f %s %.2f %.2f %.2f %d %d %d" % [_saw, o.title, o.global_position.x, o.global_position.y, o.global_position.z, int(o.mine), int(o.down), ceili(o.hp)])
	if Net.args.has("hurry") and Net.is_host() and g.boss() and g.fighting(): g.boss().take(g.boss().top_hp / float(Net.args.hurry) * _d, 1)   # wears the boss down, so that all the acts are seen
	if Net.args.has("wood") and Net.is_host() and g.fighting() and not g.wood and not g.wood_done and g.round_number % 5 and g.me() and not g.me().down and Net.now() > g._began + 1.: g.me().whisk(Wood.closet_at * Vector3(0, .05, -1.6), 0.); g._wood_said(1, "open"); g._wood_said(1, "in"); print("LAB WOOD at %.1f" % t)
	if g.wood and g.fighting() and g.arena.wood.here: _wood = "%s" % [g.monsters.values().map(func(m): return "%s %.0f%%" % [m.kind, 100. * m.hp / m.top_hp])]; _wood_for += _d
	elif _wood != "" and g.phase != g.FIGHT: print("LAB WOOD %s after %.0f s, %s left, %.0f hp" % ["won" if g.won else "lost", _wood_for, _wood, g.me().hp if g.me() else 0.]); _wood = ""; _wood_for = 0.
	if g.act != _acted: _acted = g.act; print("LAB ACT %d at %.1f scheme %s" % [g.act, t, Look.scheme])
	if Net.args.has("safe") and g.me(): g.me()._safe = maxf(g.me()._safe, .2)
	if Net.args.has("bot") and g.phase == g.PACK and _packed != g.round_number * 10 + g.lives and t > float(Net.args.get("wait", 1.)):
		_packed = g.round_number * 10 + g.lives; _pack_up(g); g.ready_up(true); print("LAB %s round %d packed %s" % [Net.player, g.round_number, g.pack.things.map(func(i): return i.id + "+".repeat(i.level - 1))])
	if Net.args.has("bot") and g.phase == g.OVER and not Net.args.has("stay"): print("LAB OVER won=%s round=%d lives=%d" % [g.won, g.round_number, g.lives]); began = -1e9
	if t > _told: _told = t + float(Net.args.get("trace", 5.)); var h: Hero = g.me(); if h: print("LAB %.0f %s phase %d round %d lives %d monsters %d left %d hp %.0f gold %d at %.1f %.1f %.1f fps %d ping %.0f" % [t, Net.mode, g.phase, g.round_number, g.lives, g.monsters.size(), g.left, h.hp, g.pack.gold, h.position.x, h.position.y, h.position.z, Engine.get_frames_per_second(), Net.ping * 1000])
	_finish_if(t)
func _finish_if(t: float) -> void:
	if t < float(Net.args.get("secs", 1e9)): return
	var g := game(); print("LAB SCENE act %d coat %d scheme %s snow %s boss %s" % [g.act, g.worn, Look.scheme, g._snow != null, g.boss().kind if g.boss() else "none"]); print("LAB RESULT %s phase=%d round=%d lives=%d seats=%s physics=%.1fms log=%s biggest=%d sent=%d" % [Net.mode, g.phase, g.round_number, g.lives, g.seats.values().map(func(s): return "%s slain %d dmg %d parries %d downs %d" % [s.name, s.slain, s.dmg, s.parries, s.downs]), Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, log, Wire.biggest, Wire.sent]); set_process(false); get_tree().quit()
## --film=3,15 keeps every picture between those seconds, twenty-four a second, and saves them at the end.
var _reel := []
var _cut := 0.
func _film(t: float) -> void:
	var w: PackedStringArray = Net.args.film.split(","); if t < float(w[0]) or t < _cut: return
	if t > float(w[1]): Net.args.erase("film"); for i in _reel.size(): _reel[i].save_png("%s/f%04d.png" % [Net.args.dir, i])
	else: _cut = maxf(_cut + 1. / 24., t - .04); _reel.append(get_viewport().get_texture().get_image())
func _shot(n: float) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [Net.args.get("dir", "user://"), Net.args.get("tag", "x"), str(n).replace(".", "_")])

## Says when somebody ends a string, their own or somebody else's, and where that began and ended on this copy.
var _fin := {}
func _fins() -> void:
	var g_ = get_tree().current_scene; if g_ == null or not "heroes" in g_: return
	if Net.args.has("finish") and g_.fighting() and g_.me() and g_.me().fin == null and g_.me()._fin_wait <= 0.: g_.me()._finish(Finish.ALL[randi() % Finish.ALL.size()])   # --finish: one after another, whatever is in the hands
	for h_ in g_.heroes.values():
		var f: Finish = h_.fin; var was: Array = _fin.get(h_.peer, ["", null])
		if f and was[1] != f: _fin[h_.peer] = [f.what, f]; print("LAB FIN begins %s %s %s %.2f" % ["mine" if h_.mine else "theirs", h_.title, f.what, Net.now()])
		elif f == null and was[1] != null: _fin[h_.peer] = ["", null]; print("LAB FIN ends %s %s %s at %s %.2f" % ["mine" if h_.mine else "theirs", h_.title, was[0], h_.position.snappedf(.1), Net.now()])
