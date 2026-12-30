extends Node
## The conversations, by key and by mouse:  -- --lab --tales=words|faces|fight|tour --tale --solo [--dir=...]
var g: Node
var t: Talk
var bad := 0
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("TALE ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func wait(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func key(k: Key, echo := false) -> void:
	for down in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = down; e.echo = echo and down; get_viewport().push_input(e)
	await get_tree().process_frame
func click() -> void:
	for down in [true, false]: var b := InputEventMouseButton.new(); b.button_index = MOUSE_BUTTON_LEFT; b.pressed = down; b.position = Vector2(700, 400); b.global_position = b.position; get_viewport().push_input(b)
	await get_tree().process_frame
func photo(n: String) -> void: if Net.args.has("dir"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/t_%s.png" % [Net.args.dir, n])
func _all() -> Array:
	var out := []; for r in Tale.ROUNDS: out.append(["round %d" % r, Tale.ROUNDS[r]])
	for a in Tale.ACTS: out.append(["act %d" % a, Tale.ACTS[a]])
	for i in Tale.FALLS.size(): out.append(["fall %d" % i, Tale.FALLS[i]])
	out.append(["a crowd", Tale.CROWD]); out.append(["the end", Tale.ENDING]); return out
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.phase == 0: await get_tree().process_frame
	g = get_tree().current_scene; t = g.hud.talk; var part: String = str(Net.args.tales); get_tree().create_timer(70. if part != "tour" else 200., true, false, true).timeout.connect(func(): print("TALE FAIL  %s took too long" % part); get_tree().quit(1))
	await call("_" + part); print("TALE %s " % part, "ALL GOOD" if bad == 0 else "%d FAILED" % bad); get_tree().quit(bad)
func _words() -> void:
	# the words themselves
	var letters := {}; var long := []; var odd := []; var n := 0
	for s in _all(): for l in s[1]:
		n += 1; if not Actor.CAST.has(l[0]) or not Actor.MOODS.has(l[1]) or l.size() > 3 and not Actor.MOODS.has(l[3]): odd.append(l)
		var plain: String = l[2].replace("*", ""); if l[2].count("*") % 2: odd.append(l)
		for c in plain.to_upper(): letters[c] = true
		var rows := Px.fold(plain, Talk.WIDE); if rows.size() > 4: long.append(plain)
		if "".join(rows).length() + rows.size() - 1 != plain.length(): odd.append(plain)
		if Actor.MOODS[l[1]][13] == "big" and plain.length() > 20: long.append(plain)
	var said := []; for k in Tale.BARKS: said.append_array(Tale.BARKS[k])
	said.append_array(Tale.PARRIED); said.append_array(Tale.FELLED); for s in said: for c in s.to_upper(): letters[c] = true
	for s in said: if Px.fair(s, 44).size() > 2: long.append(s)
	for k in Tale.QUIPS: for s in Tale.QUIPS[k]: for c in s.to_upper(): letters[c] = true
	for k in Tale.QUIPS: for s in Tale.QUIPS[k]: if Px.fair(s, 72).size() > 2: long.append(s)
	var none := []; for c in letters: if c != " " and not Look.data.font.has(c): none.append(c)
	check("%d lines, everyone in them is somebody and every mood is known" % n, odd.is_empty(), odd if odd else ""); check("they all fit their boxes", long.is_empty(), long if long else ""); check("every letter can be drawn", none.is_empty(), none if none else "")
	# round 1 has begun, so they're talking
	check("the first round opens with a conversation", t.on and t.visible and not g.hud.table.visible); await wait(.5); var a := t.shown; await wait(.12); check("typed a few letters at a time", t.shown > a and t.shown - a < 8 and not t.full(), "%d, then %d of %d" % [a, t.shown, t.text.length()]); await photo("0_typing")
	await key(KEY_SPACE); check("a press fills it in", t.full() and t.at == 0); await key(KEY_SPACE); check("another straight away does nothing", t.at == 0); await wait(.2); await key(KEY_SPACE); check("nor a moment later", t.at == 0, "%.2f s left" % t.deaf); await wait(.35); await key(KEY_SPACE, true); check("nor holding it down", t.at == 0); await photo("1_filled")
	await key(KEY_SPACE); check("and then it brings the next line", t.at == 1 and t.shown <= 1, "line %d, %d letters" % [t.at, t.shown]); await wait(.3); await click(); check("the mouse does the same", t.full() and t.at == 1); await wait(.45); await click(); check("both times", t.at == 2 and not t.full())
	while not t.full(): await get_tree().process_frame
	await get_tree().process_frame; await click(); check("a press meant to fill in, just too late, doesn't lose a line", t.at == 2); await wait(.3); await click(); check("and nothing's stuck", t.at == 3)
	while t.on: await key(KEY_ENTER); await wait(.1)
	await wait(.1); check("after the last line comes the evening", not t.on and g.free_to_move() and g.phase == g.PACK); g.hud.counter("pack"); await wait(.1); await photo("2_board"); g.hud.table._says("ready"); await wait(1.); await photo("3_quip")
	t.play(Tale.ROUNDS[7]); await wait(.4); await key(KEY_ESCAPE); await wait(.1); check("escape leaves a conversation, and only that", not t.on and not g.paused and g.hud.table.visible)
## One of everybody, in every mood, for looking at.
func _faces() -> void:
	t.stop()
	var them := {}; for who in Actor.CAST: var a := Actor.new(-1.); add_child(a); a.be(who); a.visible = true; a.talking = true; them[who] = {a = a, ways = {}, mouths = []}
	for mood in Actor.MOODS:   # everybody has to act, not only the first of them
		for q in them.values(): q.a.feel(mood)
		await wait(.3)
		for who in them: var a: Actor = them[who].a; them[who].ways[a._n["ArmL" if who == "dell" else "ArmR"].rotation.snapped(Vector3.ONE * .12)] = true; if a._n.has("MouthFlat"): them[who].mouths.append(["Flat", "Open", "Smile", "Frown"].filter(func(k): return a._n["Mouth" + k].visible).size())
	for who in them: var q: Dictionary = them[who]; check("%s has a way of standing for every mood" % who, q.ways.size() >= Actor.MOODS.size() - 5 and q.mouths.all(func(n): return n == 1), "%d ways of %d, %s" % [q.ways.size(), Actor.MOODS.size(), "one mouth" if q.mouths else "no mouth"]); q.a.queue_free()
	if Net.args.has("dir"):
		for q in [["loomis", "panic"], ["stamps", "stern"], ["dell", "cheer"], ["it", "grave"], ["it", "shock"], ["knight", "sad"], ["loomis", "shamed"], ["stamps", "sad"], ["stamps", "shout"], ["loomis", "resolute"], ["stamps", "sly"], ["stamps", "proud"], ["coat", "warm"], ["girl", "proud"], ["girl", "shamed"], ["heir", "cheer"], ["heir", "soft"]]:
			var s := Tale.ROUNDS[5].duplicate(); for z in _all(): for i in z[1].size(): if z[1][i][0] == q[0] and z[1][i][1] == q[1]: s = z[1]; t.play(s); t.at = maxi(-1, i - 2); break
			t._line(); await wait(.35); while t.on and not (t._who == q[0] and t._mood == q[1]): t.deaf = 0.; t.press(); await wait(.12)
			await wait(.7); await photo("m_%s_%s" % q); t.stop()
## The last fight waits for what's said in the middle of it.
func _fight() -> void:
	t.stop(); await wait(.2)
	g.round_number = 10; g.ready_up(true); await wait(.8); var h: Hero = g.me(); h._safe = 1e9; g._queue.clear(); g.call_up("wardrobe", Vector3(7.4, .3, .4)); await wait(.3); var m: Monster = g.boss(); m.take(m.hp * .3, 1); await wait(.9); check("worn down a little, it passes a remark", not g.hud._bark.is_empty(), g.hud._bark[1] if g.hud._bark else ""); await photo("4_bark"); m.take(1e9, 1); await wait(1.8)
	check("between the acts it speaks", t.on and g.act == 2 and not g.free_to_move()); await wait(1.2); await photo("5_act2"); await wait(3.); check("and nothing comes until it's been heard", g.boss() == null and t.on)
	while t.on: t.deaf = 0.; t.press(); await wait(.05)
	await wait(1.4); check("then the next act steps out", g.boss() != null and g.boss().kind == "fitting" and g.free_to_move()); await photo("6_after"); g.boss().take(1e9, 1); await wait(2.); check("and again before the last", t.on and g.act == 3); await wait(1.3); await photo("7_act3"); await key(KEY_ESCAPE); await wait(1.6)
	check("leaving early is as good as listening", g.boss() != null and g.boss().kind == "coat", g.boss()); g.boss().take(1e9, 1); var left := 12.; while g.phase != g.OVER and left > 0.: await get_tree().process_frame; left -= get_process_delta_time()
	await wait(.5); check("when it's won they have something to say", g.won and t.on and t.lines == Tale.ENDING, "phase %d won %s" % [g.phase, g.won]); await wait(.8); await photo("8_end"); while t.on: t.deaf = 0.; t.press(); await wait(.05)
	await wait(.6); check("and then the last page", g.hud.menu.page == "over"); await photo("9_over")
## A walk through some of it, to be filmed:  --write-movie x.png --fixed-fps 30 -- --lab --tales=tour --tale --solo
func _read(hurry := []) -> void:
	var was := -1
	while t.on:
		if t.at != was: was = t.at; if was in hurry: await wait(.75); t.press()
		if t.full() and t.deaf <= 0.: await wait(.75 + t.text.length() * .006); t.press()
		await get_tree().process_frame
func _tour() -> void:
	Sfx.sound = .9; Sfx.music = .4; t.stop(); await wait(.2); var r := Tale.ROUNDS
	t.play([r[1][0], r[1][3], r[2][7], r[4][5], r[4][6], r[7][0], r[7][1], r[7][2], r[7][3], r[5][1], r[5][5], r[5][6], r[5][7], r[8][0], r[8][4], r[8][5]]); await _read([3]); await wait(.8); g.hud.table._says("sell"); await wait(2.6)
	g.round_number = 10; g.ready_up(true); await wait(.9); var h: Hero = g.me(); h.fresh(Vector3(12.6, .05, 1.6)); g.yaw = 1.5; h.look = 1.5; h._safe = 1e9; g._queue.clear(); g.call_up("wardrobe", Vector3(7.4, .3, .4)); await wait(1.6); var m: Monster = g.boss(); m.take(m.hp * .3, 1); await wait(2.6); m.take(1e9, 1); await wait(1.4)
	var a: Array = Tale.ACTS[2]; if t.on: t.lines = [a[0], a[1], a[2], a[4], a[5]]; await _read()
	await wait(2.4); if g.boss(): g.boss().take(1e9, 1)
	await wait(1.4); if t.on: t.lines = [Tale.ACTS[3][0], Tale.ACTS[3][2], Tale.ACTS[3][3], Tale.ACTS[3][5]]; await _read()
	await wait(2.2); if g.boss(): g.boss().take(1e9, 1)
	var left := 9.; while not t.on and left > 0.: await get_tree().process_frame; left -= get_process_delta_time()
	await _read(); await wait(1.2)
