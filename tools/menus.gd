extends Node
## The menus, by key and by mouse:  -- --lab --menus [--dir=...]
var g: Node
var m: Menu
var bad := 0
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("MENUS ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func wait(t: float) -> void: await get_tree().create_timer(t, true, false, not Net.args.has("tour")).timeout
func key(k: Key, u := 0, ctrl := false) -> void:
	for down in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.unicode = u if down else 0; e.pressed = down; e.ctrl_pressed = ctrl; get_viewport().push_input(e)
	await get_tree().process_frame; await get_tree().process_frame
func text(s: String) -> void: for c in s: await key(OS.find_keycode_from_string(c.to_upper()) if c != " " else KEY_SPACE, c.unicode_at(0))
func mouse(at: Vector2, button := 0, down := false) -> void:
	var to := get_viewport().get_final_transform() * at; var e := InputEventMouseMotion.new(); e.position = to; e.global_position = to; get_viewport().push_input(e); await get_tree().process_frame
	if button: var b := InputEventMouseButton.new(); b.button_index = button; b.pressed = down; b.position = to; b.global_position = to; get_viewport().push_input(b); await get_tree().process_frame
func photo(n: String) -> void: if Net.args.has("dir"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/m_%s.png" % [Net.args.dir, n])
func on(id: String) -> bool: return m.items[m.at].id == id
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.hud == null: await get_tree().process_frame
	g = get_tree().current_scene; m = g.hud.menu
	if Net.args.has("tour"): await _tour(); return
	var name_was := Net.player; var flashes_was: bool = g.flashes; await wait(.35); await photo("0_landing"); await wait(1.6)
	check("it opens on the first choice, and every letter of the title was heard", m.page == "main" and on("host_page") and m._notes == 10, m._notes); await photo("1_main")
	await key(KEY_DOWN); check("down moves on", on("join_page")); await key(KEY_UP); await key(KEY_UP); check("and it goes round", on("quit")); await wait(.12); await photo("2_quit"); await key(KEY_DOWN); await key(KEY_DOWN); await key(KEY_DOWN); await key(KEY_DOWN); check("four steps play four notes further on", on("name") and m._hook >= 4, m._hook)
	await key(KEY_ENTER); for i in 20: await key(KEY_BACKSPACE)
	await text("Ada of Kent"); await photo("3_name"); check("a name can be typed, spaces and all", Net.player == "Ada of Kent" and m.typing, Net.player); await key(KEY_ENTER); check("and is kept", not m.typing and Net.player == "Ada of Kent")
	await key(KEY_ENTER); for i in 7: await key(KEY_LEFT)
	await text("X"); check("left goes back along the name, and typing goes in there", Net.player == "Ada Xof Kent", Net.player); await photo("3b_caret"); await key(KEY_BACKSPACE); await key(KEY_DELETE); check("Backspace takes the one before, Delete the one after", Net.player == "Ada f Kent", Net.player); await key(KEY_RIGHT); await key(KEY_RIGHT); await text("Z"); check("right goes on again", Net.player == "Ada f ZKent", Net.player)
	await key(KEY_HOME); await key(KEY_LEFT); await text("M"); await key(KEY_END); await key(KEY_RIGHT); await text("E"); check("Home and End, and no further", Net.player == "MAda f ZKentE" and m.typing, Net.player); await key(KEY_ENTER)
	Net.player = name_was; Net.keep_player()
	var r: Rect2 = m._hits[1]; await mouse(r.get_center()); check("the mouse picks", on("join_page")); await mouse(r.get_center(), MOUSE_BUTTON_LEFT, true); await mouse(r.get_center(), MOUSE_BUTTON_LEFT, false); await wait(.12); await photo("4_stamp"); await wait(.8); check("and a click goes there", m.page == "join" and on("code"), m.page)
	await text("pq7zk"); check("a code types itself in capitals", m._typed == "PQ7ZK", m._typed); await photo("5_join"); m._typed = ""; await key(KEY_ESCAPE); await key(KEY_ESCAPE); await wait(.6); check("escape goes back", m.page == "main")
	for i in 4: await key(KEY_DOWN)
	await key(KEY_ENTER); await wait(.9); check("options", m.page == "options" and on("audio")); await key(KEY_ENTER); await wait(.9); check("audio has a page of its own", m.page == "audio" and on("sound")); var s := Sfx.sound; await key(KEY_LEFT); check("a slider by key", Sfx.sound < s or s == 0., "%.2f, %.2f" % [s, Sfx.sound]); Sfx.sound = s; Sfx.keep()
	var q: Rect2 = m._hits[1]; var mu := Sfx.music; await mouse(q.position + Vector2(Menu.BAR + 2 + 46, 10), MOUSE_BUTTON_LEFT, true); check("and by mouse", absf(Sfx.music - .5) < .06, "%.2f" % Sfx.music); await mouse(q.position + Vector2(Menu.BAR + 2 + 92, 10)); check("dragged along", Sfx.music > .95, "%.2f" % Sfx.music); await mouse(q.position, MOUSE_BUTTON_LEFT, false); Sfx.music = mu; Sfx.keep(); await photo("6_options")
	await key(KEY_ESCAPE); await wait(.6); check("escape is back to where it was chosen", m.page == "options" and on("audio"))
	for q_ in ["video", "effects", "input"]:
		while not on(q_): await key(KEY_DOWN)
		await key(KEY_ENTER); await wait(.9); var over := []
		for n in m.items.size():
			await key(KEY_DOWN); await wait(.25); if n == 1: await photo("6_" + q_)
			for i in m._hits.size() - 1: for j in range(i + 1, m._hits.size()): if m._hits[i].grow(-3.).intersects(m._hits[j].grow(-3.)): over.append([m.items[i].id, m.items[j].id])
		check("%s: nothing lies on anything else" % q_, over.is_empty(), over); await key(KEY_ESCAPE); await wait(.6)
	while not on("effects"): await key(KEY_UP)
	await key(KEY_ENTER); await wait(.8); while not on("flash"): await key(KEY_DOWN)
	var f: bool = g.flashes; await key(KEY_ENTER); check("flashing can be turned off here", g.flashes == not f); g.flashes = flashes_was; g.hud._set_kept("flashes", flashes_was); await key(KEY_ESCAPE); await wait(.6); await key(KEY_ESCAPE); await wait(.7)
	while not on("solo"): await key(KEY_DOWN)
	await key(KEY_ENTER); await wait(.45); await photo("7_unzipping"); await wait(.6); check("playing alone starts", g.phase == g.PACK and not m.visible); await _boards(); await photo("8_board"); g.ready_up(true); await wait(1.6); check("a fight is on", g.phase == g.FIGHT)
	var h: Hero = g.me(); await key(KEY_ESCAPE); await wait(.5); var c := Net.now(); var p := h.position; var n: int = g.monsters.size(); await photo("9_pause"); check("escape pauses", g.paused and m.page == "pause"); check("and lets go of the mouse, though everything stands still", get_tree().paused and g.mouse_wants == Input.MOUSE_MODE_VISIBLE, g.mouse_wants); await mouse(m._hits[1].get_center()); check("which picks here too", on("options")); await wait(1.); check("and alone, everything really stops", Net.now() == c and h.position == p and g.monsters.size() == n and get_tree().paused, "%.3f" % (Net.now() - c)); check("the tape has run down", Sfx._speed < .05, "%.2f" % Sfx._speed)
	await key(KEY_ESCAPE); await wait(.8); check("and takes it back", g.mouse_wants == Input.MOUSE_MODE_CAPTURED); check("and it all goes on from there", not g.paused and not get_tree().paused and Net.now() - c < 1.4 and Net.now() > c and Sfx._speed > .9, "%.2f s later by the game" % (Net.now() - c))
	h._revived = true; g.lives = 1; h._safe = 0.; h._lose(9999.); await wait(1.3); check("the end has its page", m.page == "over", m.page); await photo("a_over"); g.won = true; g.lives = 2; m.open("over"); await wait(1.2); await photo("b_claimed"); g.won = false
	while not on("leave"): await key(KEY_DOWN)
	await key(KEY_ENTER); await wait(1.); check("and leads back to the start", m.page == "main" and Net.mode == "menu", m.page); print("MENUS ", "ALL GOOD" if bad == 0 else "%d FAILED" % bad); get_tree().quit(bad)

## A walk through all of it, to be filmed:  --write-movie x.png --fixed-fps 30 -- --lab --menus --tour
func _to(id: String, pause := .17) -> void: while not on(id): await key(KEY_DOWN); await wait(pause)
func _glide(to: Vector2, t := .3) -> void:
	var from: Vector2 = g.hud.table._mouse; var n := int(t * 30.); for i in n: await mouse(from.lerp(to, smoothstep(0., 1., (i + 1.) / n)))
func _drag(from: Vector2, to: Vector2) -> void: await _glide(from); await mouse(from, MOUSE_BUTTON_LEFT, true); await _glide(to, .4); await mouse(to, MOUSE_BUTTON_LEFT, false); await wait(.45)
func _tour() -> void:
	Sfx.sound = .9; Sfx.music = .45; Net.player = "Ada"; await wait(2.4); await _to("quit"); await key(KEY_DOWN); await wait(.4); await _to("name"); await key(KEY_ENTER); await wait(.2)
	for c in " Kent": await text(c); await wait(.09)
	await key(KEY_ENTER); await wait(.3); await _to("options"); await key(KEY_ENTER); await wait(1.); for i in 4: await key(KEY_LEFT); await wait(.07)
	for i in 4: await key(KEY_RIGHT); await wait(.07)
	await _to("flash"); await key(KEY_ENTER); await wait(.3); await key(KEY_ENTER); await wait(.4); await key(KEY_ESCAPE); await wait(.7); await _to("join_page"); await key(KEY_ENTER); await wait(.9)
	for c in "pq7zk": await text(c); await wait(.1)
	await wait(.4); m._typed = ""; await key(KEY_ESCAPE); await wait(.2); await key(KEY_ESCAPE); await wait(.6); await _to("solo"); await wait(.2); await key(KEY_ENTER); await wait(1.3)
	var t: PackTable = g.hud.table; var p: Pack = g.pack; p.gold = 14; p.stitches = 1; p.offers = ["dirk", "file", "apple", "ember", "splitter"].map(func(i): return {id = i, kept = false}); await wait(.2); var at := func(x: int, y: int) -> Vector2: return t._origin() + Vector2(x + .5, y + .5) * PackTable.C
	for i in 5: await _glide(t._spots["offer%d" % i].get_center(), .13)
	await _drag(t._spots["offer0"].get_center(), at.call(2, 1)); await _drag(t._spots["offer1"].get_center(), at.call(2, 3)); await _drag(t._spots["offer3"].get_center(), at.call(5, 2)); await _glide(t._spots["offer4"].get_center()); await click_(); await wait(.4); await _glide(at.call(1, 2)); await click_(); await wait(.5); await _glide(t._spots.ready.get_center()); await click_(); await wait(2.6)
	await key(KEY_ESCAPE); await wait(1.7); await _to("options"); await wait(.3); await key(KEY_ESCAPE); await wait(1.2); g.me()._revived = true; g.lives = 1; g.me()._safe = 0.; g.me()._lose(9999.); await wait(2.6); get_tree().quit()
func click_() -> void: var q: Vector2 = g.hud.table._mouse; await mouse(q, MOUSE_BUTTON_LEFT, true); await mouse(q, MOUSE_BUTTON_LEFT, false)
## The two boards by keys alone, and the window at other sizes.
func _boards() -> void:
	var t: PackTable = g.hud.table; g.hud.counter("pack"); await wait(.4); g.pack.gold = 40; g.pack.offers = ["porter", "apple", "tape", "lid", "tea"].map(func(i): return {id = i, kept = false}); await wait(.1); t._mouse = t._spots.offer0.get_center(); await key(KEY_DOWN); check("the arrows go from thing to thing on the counter", t._in("offer1") and t._keys, t._mouse)
	var n: int = g.pack.things.size(); await key(KEY_ENTER); check("Enter takes one", t.held != null and t.held.id == "apple"); await key(KEY_DOWN); await key(KEY_ENTER); check("and puts it down", t.held == null and g.pack.things.size() == n + 1); g.hud.counter(""); await wait(.4)
	var f: SkillTable = g.hud.file; g.hud.counter("file"); await wait(.4); f._mouse = Vector2(2, 2); await key(KEY_D); check("and on the files", f._find() == "wide", f._find()); await key(KEY_ENTER); check("Enter learns", g.pack.skills.has("wide")); await key(KEY_R); check("R takes back", not g.pack.skills.has("wide")); await key(KEY_ESCAPE); await wait(.4)
	var w := get_window(); var was := w.size
	for s in [Vector2i(960, 540), Vector2i(1250, 700), Vector2i(1300, 1000), Vector2i(1700, 800)]:
		w.size = s; await wait(.35); var v := w.get_visible_rect().size; var k_ := minf(floorf(s.x / 480.), floorf(s.y / 270.)); check("a window of %d by %d" % [s.x, s.y], v.x >= 480. and v.y >= 270. and absf(v.x - s.x / k_) < 2. and absf(v.y - s.y / k_) < 2., "%s drawn, %dx" % [v, k_]); await photo("w_%d" % s.x)
	g.hud.counter("pack"); await wait(.4); await photo("w_board"); g.hud.counter(""); w.size = was; await wait(.4)
