extends Node
## Playing with a controller, and the prompts that follow what's in the player's hands:  -- --lab --pads [--dir=...]
var g: Node
var m: Menu
var t: PackTable
var bad := 0
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("PADS ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func wait(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func send(e: InputEvent) -> void: e.device = 0; Input.parse_input_event(e); Input.flush_buffered_events()
func button(b: int, down: bool) -> void: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = down; send(e)
func tap(b: int, long := .03) -> void: button(b, true); await wait(long); button(b, false); await get_tree().process_frame; await get_tree().process_frame
func axis(a: int, v: float) -> void: var e := InputEventJoypadMotion.new(); e.axis = a; e.axis_value = v; send(e)
func key(k: Key) -> void: for down in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = down; send(e)
func slide_mouse(d: float) -> void: var e := InputEventMouseMotion.new(); e.relative = Vector2(d, 0); e.screen_relative = Vector2(d, 0); e.position = Vector2(700, 400); Input.parse_input_event(e); Input.flush_buffered_events()
func photo(n: String) -> void: if Net.args.has("dir"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/c_%s.png" % [Net.args.dir, n])
func on(id: String) -> bool: return m.items[m.at].id == id
func to(id: String) -> void: var n := 0; while not on(id) and n < 14: await tap(JOY_BUTTON_DPAD_DOWN); n += 1
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.hud == null: await get_tree().process_frame
	g = get_tree().current_scene; m = g.hud.menu; t = g.hud.table; get_tree().create_timer(70., true, false, true).timeout.connect(func(): print("PADS FAIL  took too long"); get_tree().quit(1)); await wait(1.4)
	var A := JOY_BUTTON_A; var B := JOY_BUTTON_B; var name_was := Net.player; var swaps := [0]; Hands.it.swapped.connect(func(): swaps[0] += 1)
	check("it starts with the keyboard's prompts", not Hands.pad and Hands.plain("{jump} {hit} {no}") == "[Space] [Left mouse] [Esc]", Hands.plain("{jump} {hit} {no}"))
	await tap(JOY_BUTTON_DPAD_DOWN); check("a touch of a controller and it asks for that", Hands.pad and Hands.plain("{jump} {hit} {no}") == "[A] [RT] [B]" and swaps[0] == 1, Hands.plain("{jump} {hit} {no}")); check("and the cross moves on", on("join_page"), m.items[m.at].id); await photo("1_main")
	key(KEY_UP); await get_tree().process_frame; check("a key, and it's the keyboard's again", not Hands.pad and on("host_page")); axis(JOY_AXIS_LEFT_X, .3); check("a stick that leans a little doesn't count", not Hands.pad); axis(JOY_AXIS_LEFT_X, 0.)
	axis(JOY_AXIS_LEFT_Y, 1.); await wait(.06); axis(JOY_AXIS_LEFT_Y, 0.); await wait(.05); check("the stick steps through a menu too, once a push", Hands.pad and on("join_page"), m.items[m.at].id); await wait(.4)
	slide_mouse(6.); check("a mouse that's nudged doesn't take over", Hands.pad); await wait(.1); slide_mouse(20.); slide_mouse(20.); check("one that's moved does", not Hands.pad)
	check("PlayStation, Nintendo and Xbox are told apart", Hands.brand_of("PS5 Controller") == "play" and Hands.brand_of("Sony DualSense") == "play" and Hands.brand_of("Nintendo Switch Pro Controller") == "switch" and Hands.brand_of("Xbox Series X Controller") == "xbox" and Hands.brand_of("Generic USB Gamepad") == "xbox")
	await to("name"); await tap(A); check("A opens a field", m.typing); while Net.player.length() > 0: await tap(JOY_BUTTON_X, .02)
	for n in 2: await tap(JOY_BUTTON_DPAD_DOWN)
	await tap(JOY_BUTTON_DPAD_RIGHT); await tap(JOY_BUTTON_DPAD_UP); await photo("2_name"); check("and the cross spells", Net.player == "B'" or Net.player.length() == 2, Net.player); await tap(A); check("A is done with it", not m.typing); Net.player = name_was; Net.keep_player()
	await to("options"); await tap(A); await wait(.8); check("options", m.page == "options"); await tap(A); await wait(.8); check("audio", m.page == "audio"); var s := Sfx.sound; await tap(JOY_BUTTON_DPAD_LEFT); check("left turns it down", Sfx.sound < s or s == 0.); Sfx.sound = s; Sfx.keep(); await tap(B); await wait(.5); await to("input"); await tap(A); await wait(.8); check("its own speed for the stick, and none for a mouse", m.items[0].id == "stick")
	await to("controls"); await tap(A); await wait(.9); check("a page with every button", m.page == "controls")
	for b in ["xbox", "play", "switch"]: Hands.brand = b; await wait(.05); await photo("3_controls_" + b)
	Hands.brand = "xbox"; key(KEY_SHIFT); await wait(.05); await photo("3_controls_keys"); await tap(B); await wait(.5); check("B goes back a page", m.page == "input", m.page); await tap(B); await wait(.5); await to("audio"); await tap(A); await wait(.8); await to("voice"); await tap(A); await wait(.8); var how := Net.voice.how; await tap(JOY_BUTTON_DPAD_RIGHT); check("voice chat can be turned over", Net.voice.how != how, Voice.HOWS[Net.voice.how]); await photo("4_voice"); Net.voice.set_how(how); for n in 3: await tap(B); await wait(.5)
	check("and back to the start", m.page == "main")
	await to("join_page"); await tap(A); await wait(.8); await tap(A); for n in 5: await tap(JOY_BUTTON_DPAD_RIGHT)
	await tap(JOY_BUTTON_DPAD_DOWN); check("a code can be dialled", m._typed == "PAAAB", m._typed); m._games = [{code = "PXXXX", host = "Bo", players = 3, round = 4, busy = true}, {code = "PYYYY", host = "Mrs. Tate", players = 1, round = 1, busy = false}]; m.typing = false; m._typed = ""; m.again(); await to("game:PXXXX"); await wait(.3); await photo("5_list"); check("open games are on the list", m.items.size() == 6 and m.items[m.at].note.contains("Round 4"), m.items[m.at].note); m._games = []
	await tap(B); await wait(.5); await to("host_page"); await tap(A); await wait(.8); check("hosting asks who may come", m.page == "host" and m.items.size() == 3); await photo("6_host"); await tap(B); await wait(.5); await to("solo"); await tap(A); await wait(1.2); check("playing alone starts", g.phase == g.PACK)
	# somebody talks
	g.hud.talk.play(Tale.ROUNDS[1]) if Net.args.has("tale") else null; await wait(.4)
	if g.hud.talk.on: await tap(A); check("A fills a line in", g.hud.talk.full() and g.hud.talk.at == 0); await wait(.5); await photo("7_talk"); await tap(A); check("and brings the next", g.hud.talk.at == 1); await tap(B); check("B is enough talk", not g.hud.talk.on); await wait(.3)
	# the board
	var f: SkillTable = g.hud.file; g.pack.points = 2; g.hud.counter("file"); await wait(.3); f._mouse = f._spots.wide.get_center(); await get_tree().process_frame; await get_tree().process_frame
	await tap(JOY_BUTTON_DPAD_RIGHT); check("the cross goes from drawer to drawer", f._find() == "coat", f._find()); await tap(A); check("A learns", g.pack.skills.has("coat") and g.pack.points == 1); await tap(JOY_BUTTON_DPAD_DOWN); check("and down a drawer", f._find() in ["arm", "eye"], f._find()); await tap(JOY_BUTTON_DPAD_UP); await photo("8_file"); await tap(JOY_BUTTON_X); check("X takes it back", not g.pack.skills.has("coat") and g.pack.points == 2); await tap(B); await wait(.3); check("B is back in the yard", g.hud.open == "" and g.free_to_move()); g.pack.points = 1
	g.hud.counter("pack"); await wait(.1); var p: Pack = g.pack; p.gold = 40; p.stitches = 1; p.offers = ["dirk", "file", "apple", "ember", "splitter"].map(func(i): return {id = i, kept = false}); await wait(.2); t._mouse = t._spots["offer1"].get_center(); await get_tree().process_frame; await get_tree().process_frame
	await tap(JOY_BUTTON_DPAD_DOWN); check("the cross goes from thing to thing", t._in("offer2"), t._mouse); await tap(JOY_BUTTON_DPAD_UP); var n0 := p.things.size(); await tap(A); check("A takes one, and holds it where there's room", t.held != null and p.fits(t.held, t._where()), t._mouse); await photo("8_board"); var turns: int = t.held.turns; await tap(JOY_BUTTON_X); check("X turns it", t.held.turns != turns); await tap(JOY_BUTTON_X); await tap(JOY_BUTTON_X); await tap(JOY_BUTTON_X); await tap(A); check("A puts it down, and it's paid for", t.held == null and p.things.size() == n0 + 1 and p.gold < 40, p.gold)
	t._mouse = t._spots["offer3"].get_center(); await wait(.05); await tap(A); var w: Vector2i = t._where(); await tap(JOY_BUTTON_DPAD_RIGHT); check("what's held goes a cell at a time", t._where() == w + Vector2i(1, 0) or w.x + Items.box(t.held.id, t.held.turns).x >= Pack.W, "%s to %s" % [w, t._where()]); await tap(A); check("where it won't go, it stays in the hand", t.held != null or p.things.size() == n0 + 2); var gold: int = p.gold; if t.held != null: await tap(B); check("and B puts it back", t.held == null and p.gold == gold)
	for n in 9: if not (t._mouse.y > t._origin().y + Pack.H * PackTable.C): await tap(JOY_BUTTON_DPAD_DOWN)
	gold = p.gold; var before: Array = p.offers.map(func(o): return o.id if o else ""); await tap(JOY_BUTTON_Y); check("Y is new stock", p.gold < gold and p.offers.map(func(o): return o.id if o else "") != before)
	axis(JOY_AXIS_LEFT_X, 1.); var at := t._mouse; await wait(.2); axis(JOY_AXIS_LEFT_X, 0.); check("the stick goes anywhere", t._mouse.x > at.x + 15. or t._mouse.x > 470., "%.0f to %.0f" % [at.x, t._mouse.x]); Net.voice.pretend[Net.uid] = true; await wait(.1); await photo("9_board"); await tap(JOY_BUTTON_BACK); await wait(1.2); check("and View goes out", g.phase == g.FIGHT)
	# a fight
	var h: Hero = g.me(); g._queue = [{at = 1e9, kind = "snapcase"}]; h._safe = 1e9; g.hud._clue_age = 9.; h.fresh(Vector3(-9.58, .05, 8.78)); g.yaw = -.83; await wait(.4); await photo("a_fight"); var from := h.position; axis(JOY_AXIS_LEFT_Y, -1.); await wait(.5); axis(JOY_AXIS_LEFT_Y, 0.); var way := h.position - from; way.y = 0.; check("the left stick runs where you look", way.length() > 1.5 and way.normalized().dot(Vector3(-sin(g.yaw), 0, -cos(g.yaw))) > .9, "%.1f m" % way.length())
	var yaw: float = g.yaw; axis(JOY_AXIS_RIGHT_X, 1.); await wait(.25); axis(JOY_AXIS_RIGHT_X, 0.); check("the right one looks round", g.yaw < yaw - .3, "%.2f" % (g.yaw - yaw)); axis(JOY_AXIS_TRIGGER_RIGHT, .4); await wait(.05); check("a trigger half pulled is nothing yet", not h.swinging()); axis(JOY_AXIS_TRIGGER_RIGHT, 1.); await wait(.08); check("pulled, it swings", h.swinging()); axis(JOY_AXIS_TRIGGER_RIGHT, 0.); await wait(.8); check("once", not h.swinging())
	axis(JOY_AXIS_TRIGGER_LEFT, 1.); await wait(.15); check("the other raises the shield", h.blocking); axis(JOY_AXIS_TRIGGER_LEFT, 0.); await wait(.1); check("and lowers it", not h.blocking); await tap(A); await wait(.15); check("A jumps", h.position.y > from.y + .3, h.position.y); await wait(.12); await tap(JOY_BUTTON_Y); check("Y plunges", h.plunging or h._stagger > 0., h.position.y); await wait(.8); await tap(B); await wait(.03); check("B dashes", h._dash > 0. or h._dash_wait > .5)
	button(JOY_BUTTON_LEFT_STICK, true); await get_tree().process_frame; check("L3 is held to talk", Hands.held("talk")); button(JOY_BUTTON_LEFT_STICK, false); await tap(JOY_BUTTON_START); await wait(.8); check("Menu pauses", g.paused and m.page == "pause"); await photo("b_pause"); await tap(JOY_BUTTON_START); await wait(.4); check("and goes on", not g.paused)
	Hands.it._now(true); Input.joy_connection_changed.emit(0, false); check("a controller that's unplugged is forgotten", not Hands.pad); key(KEY_SPACE); await wait(.2); g.hud._clue_age = 9.; await wait(.05); await photo("c_fight_keys")
	Net.voice.pretend.clear(); g.pause(false); print("PADS ", "ALL GOOD" if bad == 0 else "%d FAILED" % bad); get_tree().quit(bad)
