extends "res://tools/ride.gd"
## A film of what there is, with notes on it:  --write-movie x.png --fixed-fps 30 -- --lab --steady --reel=menus|pack|story|fight|ways|swing|train|boss --dir=...   (guest is filmed as it happens)
## The notes on the picture are drawn here and follow what they point at. The words below it go into pictures of their own, one for each of the film's, in --dir.
var notes: Notes
var band: SubViewport
var words: Band
var rolling := false
var from := 0

class Notes extends Control:
	var g: Node
	var all := []               # {text, at, off, age, long}
	func _process(dt: float) -> void:
		for n in all.duplicate(): n.age += dt; if n.age > n.long: all.erase(n)
		queue_redraw()
	func _draw() -> void:
		var paper := Color("fff6e0"); var ink := Color("17102a"); var red := Color("ff4c64")
		var cam := get_viewport().get_camera_3d()
		for n in all:
			var p: Variant = n.at.call() if n.at is Callable else n.at
			if p is Vector3:
				if cam.is_position_behind(p): continue
				p = cam.unproject_position(p)
			var pop := clampf(n.age / .16, 0., 1.); if n.long - n.age < .12: pop = (n.long - n.age) / .12
			var rows := Px.fold(n.text, 24); var w := 0; for r in rows: w = maxi(w, Px.wide(r))
			var size_ := Vector2(w + 11, rows.size() * 8 + 6); var c: Vector2 = (p + n.off * (.6 + .4 * pop)).clamp(size_ / 2. + Vector2(4, 4), size - size_ / 2. - Vector2(4, 4)); var box := Rect2((c - size_ / 2.).round(), size_)
			var near := Vector2(clampf(p.x, box.position.x + 4, box.end.x - 4), clampf(p.y, box.position.y, box.end.y)); draw_line(near, p, ink, 4.); draw_line(near, p, red, 2.)
			draw_rect(Rect2((p - Vector2(4, 4)).round(), Vector2(8, 8)), ink); draw_rect(Rect2((p - Vector2(3, 3)).round(), Vector2(6, 6)), red); draw_rect(Rect2((p - Vector2(1, 1)).round(), Vector2(2, 2)), paper)
			if pop < .35: continue
			draw_rect(box.grow(2), ink); draw_rect(box, paper); draw_rect(Rect2(box.position, Vector2(3, box.size.y)), red)
			for i in rows.size(): Px.write(self, box.position + Vector2(7, 4 + i * 8), rows[i], ink)
class Band extends Control:
	var title := ""
	var text := ""
	var age := 9.
	func _process(dt: float) -> void: age += dt; queue_redraw()
	func _draw() -> void:
		var paper := Color("fff6e0"); draw_rect(Rect2(Vector2.ZERO, size), Color("17102a")); draw_rect(Rect2(0, 0, size.x, 2), Color("ffc83c"))
		if title == "": return
		var w := Px.wide(title, 2) + 14.; var x := -w * (1. - minf(1., age / .18)); draw_colored_polygon(PackedVector2Array([Vector2(x, 2), Vector2(x + w, 2), Vector2(x + w - 6, size.y), Vector2(x, size.y)]), Color("ff4c64")); Px.write(self, Vector2(x + 6, 11), title, paper, 2)
		var rows := Px.fold(text, int((size.x - w - 14) / 6.)); var n := int(age * 70.); var y := roundf(size.y / 2. + 1. - rows.size() * 4.5)
		for r in rows: Px.write(self, Vector2(w + 6, y), r.left(maxi(0, n)), paper); n -= r.length(); y += 9.

func _init() -> void: key = "reel"
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.hud == null: await get_tree().process_frame
	g = get_tree().current_scene; var layer := CanvasLayer.new(); layer.layer = 90; add_child(layer); notes = Notes.new(); notes.g = g; notes.set_anchors_preset(Control.PRESET_FULL_RECT); notes.mouse_filter = Control.MOUSE_FILTER_IGNORE; notes.process_priority = 500; layer.add_child(notes)
	band = SubViewport.new(); band.size = Vector2i(480, 30); band.render_target_update_mode = SubViewport.UPDATE_ALWAYS; band.disable_3d = true; band.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST; add_child(band); words = Band.new(); words.size = Vector2(480, 30); band.add_child(words)
	Sfx.sound = .9; Sfx.music = .4; get_tree().create_timer(150., true, false, true).timeout.connect(func(): print("REEL FAIL took too long"); get_tree().quit(1))
	await call("_r_" + str(Net.args.reel)); stop(); print("REEL done"); get_tree().quit()
## Another camera than the player's, for a closer look. lens says where it goes.
var lens := Callable()
var eye: Camera3D
func look_from(f: Callable) -> void:
	lens = f; if eye == null: eye = Camera3D.new(); eye.far = 400.; eye.fov = 52.; eye.cull_mask = g.camera.cull_mask; eye.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; g.add_child(eye)
	lens.call(eye); eye.make_current()
## The yard's open side. Where the fights used to be staged there's an escalator now.
const T := -PI * .75
func o(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z).rotated(Vector3.UP, T)
func _process(_dt: float) -> void:
	if lens.is_valid(): lens.call(eye)
	if rolling: band.get_texture().get_image().save_png("%s/b%08d.png" % [Net.args.dir, Engine.get_frames_drawn()])
func roll() -> void: rolling = true; from = Engine.get_frames_drawn()
func stop() -> void: if rolling: rolling = false; notes.all.clear(); print("REEL cut %d %d" % [from, Engine.get_frames_drawn()])
func say(title: String, text: String) -> void:
	if title == words.title and text == words.text: return
	words.age = 0. if title != words.title else .18; words.title = title; words.text = text
func tip(text: String, where: Variant, off := Vector2(50, -34), long_ := 2.6) -> void: notes.all.append({text = text, at = where, off = off, age = 0., long = long_})
func tap(k: Key) -> void: for down in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = down; Input.parse_input_event(e); Input.flush_buffered_events()
func button(b: int) -> void: for down in [true, false]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = down; Input.parse_input_event(e); Input.flush_buffered_events()
func mouse(where: Vector2, b := 0, down := false) -> void:
	var to := get_viewport().get_final_transform() * where; var m := InputEventMouseMotion.new(); m.position = to; m.global_position = to; get_viewport().push_input(m); await get_tree().process_frame
	if b: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = down; e.position = to; e.global_position = to; get_viewport().push_input(e); await get_tree().process_frame
func glide(to: Vector2, t := .3) -> void: var a: Vector2 = g.hud.table._mouse; var n := int(t * 30.); for i in n: await mouse(a.lerp(to, smoothstep(0., 1., (i + 1.) / n)))
func drag(a: Vector2, b: Vector2) -> void: await glide(a); await mouse(a, MOUSE_BUTTON_LEFT, true); await glide(b, .45); await mouse(b, MOUSE_BUTTON_LEFT, false)
func click() -> void: var q: Vector2 = g.hud.table._mouse; await mouse(q, MOUSE_BUTTON_LEFT, true); await mouse(q, MOUSE_BUTTON_LEFT, false)
## Into a round with nothing in it, and something in the pack.
func fight(round_ := 1, kit := ["porter", "compass", "ember"]) -> void:
	while g.phase != g.PACK: await get_tree().process_frame
	await secs(.4); g.round_number = round_; for id in kit: var s: Array = get_parent()._spot(g.pack, id); if not s.is_empty(): g.pack.place({id = id, level = 1, turns = s[1]}, s[0])
	g.ready_up(true); while g.phase != g.FIGHT: await get_tree().process_frame
	await secs(.4); h = g.me(); tr = Train.it; g._queue = [{at = 1e9, kind = "snapcase"}]; g._tag_at = 1e12; g.hud._banner_age = 9.; g.hud._clue_age = 99.; clear(); g.monsters.clear()
func joint(kind: String, n := 1) -> Spring.Joint:
	for j in h._springs.joints: if str(j.n.name).begins_with("Sp" + kind): n -= 1; if n <= 0: return j
	return h._springs.joints[0]

# The scenes ------------------------------------------------------------------------------------------------

func _r_menus() -> void:
	var m: Menu = g.hud.menu; Net.player = "Ada"; Sfx.music = .5; await secs(.5); roll(); say("OVERPACKED", "You pack a bag, then fight feral lost luggage in a railway yard above the fog. One to four players."); await secs(2.9)
	say("MENUS", "Cut from paper. Every step along a menu plays the next note of a bass line."); tip("A new pose for every choice", Vector2(352, 120), Vector2(58, -62), 3.); for i in 5: tap(KEY_DOWN); await secs(.42)
	await secs(.5); say("PROMPTS", "Keyboard or controller: whatever you touched last is what the screen asks for."); await secs(.7); button(JOY_BUTTON_DPAD_UP); tip("Now it's a controller", Vector2(36, 232), Vector2(120, -26), 2.); await secs(1.7); tap(KEY_UP); tip("And now it's keys", Vector2(36, 232), Vector2(120, -26), 1.6); await secs(1.5)
	while m.items[m.at].id != "join_page": tap(KEY_UP); await secs(.1)
	tap(KEY_ENTER); say("ONLINE", "Public games, or a five-letter code. Peer to peer through Epic, with voice chat."); await secs(.5); m._games = [{code = "PXXXX", host = "Bo", players = 3, round = 4, busy = true}, {code = "PYYYY", host = "Mrs. Tate", players = 1, round = 1, busy = false}]; m.typing = false; m.again(); tip("A made-up list, for the film", Vector2(150, 158), Vector2(190, 34), 2.6); for i in 3: await secs(.45); tap(KEY_DOWN)
	await secs(1.2)
func _r_pack() -> void:
	while g.phase != g.PACK: await get_tree().process_frame
	g.hud.counter("pack"); await secs(1.6); var t: PackTable = g.hud.table; var p: Pack = g.pack; p.gold = 14; p.stitches = 1; p.offers = ["dirk", "file", "apple", "ember", "splitter"].map(func(i): return {id = i, kept = false}); await secs(.3); var cell := func(x: int, y: int) -> Vector2: return t._origin() + Vector2(x + .5, y + .5) * PackTable.C
	roll(); say("THE PACK", "What you carry is what you fight with. Buy, turn, and make it fit."); await secs(1.1); await drag(t._spots["offer0"].get_center(), cell.call(2, 1)); tip("Twin on twin makes a better one", cell.call(2, 1), Vector2(-20, -44) + Vector2(110, 0), 2.4); await secs(1.5)
	await drag(t._spots["offer1"].get_center(), cell.call(2, 3)); tip("Red string: it sharpens the sword it touches", cell.call(2, 2) + Vector2(0, 8), Vector2(116, 22), 2.6); await secs(1.8); await drag(t._spots["offer3"].get_center(), cell.call(5, 2)); await secs(.5)
	say("THE PACK", "Each round pays gold for things and stitches for room."); await glide(cell.call(1, 2)); await click(); tip("One more square, sewn on", cell.call(1, 2), Vector2(-84, 60), 1.9); await secs(1.7); await glide(t._spots.ready.get_center()); await click(); await secs(1.5)
func _r_story() -> void:
	while g.phase != g.PACK: await get_tree().process_frame
	await secs(.3); var t: Talk = g.hud.talk; t.stop(); await secs(.3); var R: Dictionary = Tale.ROUNDS; t.play([R[4][4], R[4][5], R[5][1], R[5][5], R[5][6]]); await secs(.15); roll(); say("THE STORY", "Hold for Owner: a clerk, a landlady, a runaway, and a wardrobe that has read too much."); tip("Typed letter by letter, each with a voice", Vector2(150, 196), Vector2(170, -58), 2.3)
	var was := -1; var n := 0
	while t.on:
		if t.at != was:
			was = t.at; n += 1; if n == 2: get_tree().create_timer(.5).timeout.connect(tip.bind("They act out the mood of the line", Vector2(350, 78), Vector2(-124, -20), 2.2))
			if n == 3: get_tree().create_timer(.6).timeout.connect(tip.bind("The boss takes itself seriously", Vector2(300, 100), Vector2(-120, -46), 2.4))
		if t.full() and t.deaf <= 0.: await secs(.62); if t.on: t.press()
		await get_tree().process_frame
	await secs(.2)
func _hunt(times: int, every := .1) -> void:
	for i in times:
		var m: Monster = h.near(30.); if m == null: return
		var want := atan2(h.position.x - m.position.x, h.position.z - m.position.z); h.look = want; for k in 10: g.yaw = lerp_angle(g.yaw, want, .14); h.move = Vector2(0, -1).rotated(angle_difference(want, g.yaw)) if is_instance_valid(m) and m.position.distance_to(h.position) > 2.1 else Vector2.ZERO; await get_tree().physics_frame
		h.attack_now = true; await secs(every)
	h.move = Vector2.ZERO
func _r_fight() -> void:
	await fight(2); g.hud._lines.clear(); put(o(11.7, .05, .9), 1.55 + T); g.pitch = -.14; safe(); h.held = 1; await secs(.5)
	for q in [[-3.4, -.6], [-5.2, 1.9], [-4.6, -2.6], [-7., .4], [-7.6, 2.4], [-8.2, -2.]]: var m := foe("snapcase", h.position + o(q[0], 0, q[1])); m.hp = 62.; m.top_hp = 62.; m.position.y = 0.
	roll(); say("THE FIGHT", "Swords and shields, three-hit strings, and swords in the bag that fight by themselves."); tip("The blade leaves a smear", func(): return h.position + Vector3.UP * 1.1 + h.forward() * 1.2, Vector2(96, -56), 2.4); await _hunt(17); stop()
	# just in time
	clear(); g.monsters.clear(); put(o(11.6, .05, .9), 1.7 + T); g.pitch = -.08; await secs(.6); safe(false); var m := foe("trunk", h.position + o(-2.2, 0, -.3)); m.position.y = 0.; m.attack = Monster.BITE; m.go(Monster.WINDUP); roll(); say("PARRY", "Raise the shield just before the blow lands. It leaves them open."); tip("A red line: about to strike", func(): return m.chest() if is_instance_valid(m) else h.position, Vector2(-90, -60), .9)
	await until(func(): h.look = atan2(h.position.x - m.position.x, h.position.z - m.position.z); return m.clock > m.wind() - .06, 2.); h.block_down = true; await secs(.3); h.block_down = false; safe(); tip("Gold: stunned", func(): return m.chest() if is_instance_valid(m) else h.position, Vector2(-90, -60), 1.5); m.hp = 60.; m.top_hp = 200.; await secs(.35); h.held = 1; await _hunt(4, .16); await secs(.7); stop()
	# from above
	clear(); g.monsters.clear(); for i in 6: var b := foe(["snapcase", "duffel"][i % 2], o(8.6 + cos(i * 1.05) * 1.7, 0, .9 + sin(i * 1.05) * 1.7)); b.hp = 30.; b.top_hp = 30.; b.stun_for = 99.; b.go(Monster.STUN)
	put(o(11.7, .05, .9), 1.55 + T); safe(); g.pitch = -.2; await secs(.5); roll(); say("PLUNGE", "Jump, jump again, and come down on them. The higher, the harder."); h.move = Vector2(0, -.62); h.jump_down = true; h.jump_now = true; await secs(.4); h.jump_now = true; await secs(.42); h.plunge_now = true; tip("Great blows stop the picture for a tenth of a second", Vector2(240, 150), Vector2(120, -80), 1.9); await secs(.3); h.move = Vector2.ZERO; h.jump_down = false; await secs(1.4)
func _r_ways() -> void:
	await fight(1, []); var u: Dictionary = Arena.u; var way := along(); var a: Dictionary = Doors.all[0]; var b: Dictionary = Doors.all[1]; var n := Arena.under_world(Vector2(-1, 0), 0.); var down := atan2(-n.x, -n.z); Train.piece = Train._away(Net.now() + 500.)
	put(at(Vector2(16.2, -.85), .05), down); safe(); g.pitch = -.16; h.move = Vector2(0, -1); await secs(.25); h.move = Vector2.ZERO; await secs(.5); roll(); say("UNDER THE YARD", "An escalator, a station, and trunks that share one inside."); tip("Keep right. It carries whoever stands on it", func(): return h.position + Vector3.UP * .3, Vector2(-110, 30), 2.2); await _pan(down, -.12, 2.4); stop()
	put(at(Vector2(4.6, -1.6), u.floor + .05), atan2(a.out.x, a.out.z)); safe(); g.pitch = -.04; await secs(.5); roll(); say("THE TRUNKS", "Two pairs. Go into one and you come out of the other, as fast as you went in."); tip("You see what is really on the other side", a.at.origin + Vector3.UP * .3, Vector2(-120, -46), 2.6); await _pan(atan2(a.out.x, a.out.z), -.03, 1.6); await _steer(a.foot + a.out * 1.6, .4, 1.6, -.03); g.yaw = atan2(a.out.x, a.out.z); h.move = Vector2(0, -1); await until(func(): return h.position.y > 5., 2.); await secs(.38); h.move = Vector2.ZERO; await secs(.4); g.yaw = atan2(-b.out.x, -b.out.z); await _pan(g.yaw, -.35, .4)
	await secs(.3); h.move = Vector2(0, -1); await until(func(): return h.position.y < 5.7, 2.); h.move = Vector2.ZERO; await until(func(): return h.position.distance_to(Doors.all[3].foot) < 3., 2.); g.pitch = -.12; tip("Fallen in there, thrown out here", func(): return h.position + Vector3.UP, Vector2(-110, 40), 1.7); await until(func(): return h._on_floor, 3.); await secs(.6)
func _r_swing() -> void:
	await fight(1, []); g.hud.view.modulate.a = 0.; var w := deg_to_rad(225.); put(Vector3(cos(w) * 17.3, .05, -sin(w) * 17.3)); safe(); var way := Vector3(sin(w - .12), 0, cos(w - .12)); var out := Vector3(cos(w - .12), 0, -sin(w - .12)); h.look = facing(way); g.yaw = h.look
	look_from(func(c: Camera3D):
		var p := h.body_at(); c.global_position = p - way * 3.3 - out * 4.1 + Vector3.UP * 1.5; c.look_at(p + Vector3.UP * 1.75 + way * 1.1))
	await secs(.6); h.move = Vector2(0, -.45); await secs(.75); roll(); say("SPRING BONES", "Plumes, scarves, straps, washing, lamps: whatever hangs is moved by running, blows and wind."); await secs(.2); tip("Plume", func(): return joint("Plume", 3).tip, Vector2(-60, -30), 2.2); tip("Scarf", func(): return joint("Scarf", 3).tip, Vector2(-80, 26), 2.2); await secs(.7); h.move = Vector2.ZERO; await secs(1.3)
	var c0: Dictionary = {}; for s in g.arena._springs: if str(s.spring.joints[0].n.name).begins_with("SpCloth") and (c0.is_empty() or s.at.distance_to(h.position) < c0.at.distance_to(h.position)): c0 = s
	tip("The washing, too", func(): return c0.spring.joints[0].tip, Vector2(80, -30), 2.); for i in 3: Arena.blast(h.position - way * 2.4 + Vector3.UP * 1.6, 9., 30.); h._springs.kick(way * 5. + Vector3.UP * 2.); await secs(.55)
	await secs(.5)
func _r_train() -> void:
	await fight(1, []); var way := along(); var u: Dictionary = Arena.u; var D: Dictionary = Arena.data.desk; tr.reset(); Train.piece = Train._away(Net.now() + 500.); put(at(Vector2(D.u + .8, 0.), u.floor + .05), across()); safe(); g.pitch = -.14; g.hud._lines.clear(); await secs(.6)
	roll(); say("THE LEVER", "Stop the train here, or let it through. The route and the speed are set in the cab."); await secs(.7); tr.use(h); tip("Everybody in the game sees it go over", func(): return tr._top("halt"), Vector2(-104, 62), 1.8); await secs(1.7); stop()
	put(at(Vector2(2.5, -2.4), u.floor + .05), way + PI + .34); safe(); g.pitch = -.08; await train(-88.); await until(func(): return now().x > -24., 9.); g.hud._lines.clear(); roll(); say("THE 11:40", "Real speed and real brakes: the cars bunch up, tip forward and rock back."); tip("Sparks off the brakes", func(): return Train.world(Vector3(1.5, .6, 4.), Train.seen), Vector2(-120, -20), 2.2)
	while now().y > .01: g.yaw = lerp_angle(g.yaw, way + PI + .42, .012); await get_tree().physics_frame
	await secs(.7); stop(); h.aboard = true; h.position = Train.world(Vector3(-.1, Train.FLOOR + .02, 1.5), Train.felt); h._local = Train.local(h.position, Train.felt); g.yaw = way; h.look = way; await secs(.3); tr.use(h); Train.sets.halt = 0; for i in 3: tr.steer(1., 1.); tr.steer(0., 1.)
	await _pan(way, -.1, .5); g.hud._lines.clear(); roll(); say("AT THE HANDLE", "Take the dead man's handle: seven notches, from all the power there is to the emergency brake."); tip("Everyone on board is thrown about by it", func(): return h.global_position + Vector3.UP * 1.2, Vector2(110, -50), 2.); await secs(2.6); stop()
	await until(func(): return now().x > -112. and now().x < -60., 12.); roll(); say("AT THE HANDLE", "Through the hill, and back over the valley."); tr.ask("horn", 0); await _pan(way + .85, -.1, 1.5); while now().x < -30. and now().y * now().y / 18. < 5.8 - now().x - now().y * .1: g.yaw = lerp_angle(g.yaw, way, .03); await get_tree().physics_frame
	for i in 6: tr.steer(-1., 1.); tr.steer(0., 1.); g.yaw = lerp_angle(g.yaw, way, .1); await get_tree().physics_frame
	tip("Emergency brake", Vector2(196, 238), Vector2(-90, -54), 2.); while now().y > .01: g.yaw = lerp_angle(g.yaw, way, .05); g.pitch = lerpf(g.pitch, -.14, .04); await get_tree().physics_frame
	await secs(.8); stop()
	tr.use(h); Train.sets.pace = 2; tr._shown(); Train.piece = Train._away(Net.now() + 500.); await secs(.1); put(at(Vector2(3.2, -2.6), u.floor + .05), way + PI + .4); g.pitch = -.12; safe(); for i in 4: var m := foe(["snapcase", "trunk", "snapcase", "duffel"][i], at(Vector2(-1.6 + .3 * (i % 2), -3. + i * 2.4), u.bed)); m.go(Monster.STUN); m.stun_for = 99.; m.hp = 90.; m.top_hp = 90.
	await train(-119., 36.); await until(func(): return now().x > -46., 6.); g.hud._lines.clear(); roll(); say("THE EXPRESS", "It doesn't mind who it hits. The faster, the worse."); await secs(2.7)
func _show(m: Monster, a: int, wait_: float) -> void: m._chain.clear(); m.attack = a; m.target = h; m.go(Monster.WINDUP); await until(func(): return m.state == Monster.STRIKE, 3.); await secs(wait_)
func _r_boss() -> void:
	await fight(10); put(o(11.7, .05, .9), 1.5 + T); g.pitch = -.03; safe(); g.call_up("wardrobe", o(6.4, .3, .2)); await secs(1.3); var m: Monster = g.boss(); m.position = o(6.6, .3, .2); g.hud._act_age = 9.; roll(); say("THE WARDROBE", "The boss of rounds 5 and 10. In round 10 it gets up again, twice."); tip("Jump the ring", func(): return h.position + Vector3.UP * .2, Vector2(100, 20), 2.3); await _show(m, Monster.SLAM, .42); h.jump_down = true; h.jump_now = true; await secs(1.3); h.jump_down = false; stop(); m.take(1e9, 1); await until(func(): return g.boss() != null and g.boss().kind == "fitting", 9.); m = g.boss(); await secs(1.2)
	var names := ["The porter charges", "The conductor throws fans of tickets", "The traveller is made to be parried"]
	for n in 3:
		g.dress(m, n); g.hud._act_age = 9.; g.hud._lines.clear(); m._chain.clear(); m.go(Monster.CHASE); h.position = o(11.7, .05, .9); safe(); g.yaw = 1.5 + T; h.look = 1.5 + T; m.position = o(6.6 if n < 2 else 8.9, .3 if n < 2 else 0., .2); m.stun_for = .3; m.go(Monster.STUN); await secs(.25)
		roll(); say("THE FITTING", "Second act: it tries on coats nobody collected, and the whole valley changes with each."); tip(names[n], func(): return m.position + Vector3.UP * 3.4 if is_instance_valid(m) else h.position, Vector2(110, -20), 2.); await _show(m, [Monster.CHARGE, Monster.FAN, Monster.CUT][n], 1.05); stop()
	m.take(1e9, 1); await until(func(): return g.boss() != null and g.boss().kind == "coat", 9.); m = g.boss(); await secs(1.1); m._chain.clear(); m.position = o(8.1, 0, .2); h.position = o(11.7, .05, .9); safe(); g.yaw = 1.5 + T; h.look = 1.5 + T; g.pitch = -.04; g.hud._act_age = 9.; g.hud._lines.clear()
	roll(); say("YOUR COAT", "Third act: no colour, no luggage, one voice of music. A quiet duel decided by parries."); await _show(m, Monster.LUNGE, .5); m._chain.clear(); m.position = h.position + o(-2.3, 0, -.2); m.position.y = 0.; safe(false); m.attack = Monster.CUT; m.go(Monster.WINDUP); await until(func(): h.look = atan2(h.position.x - m.position.x, h.position.z - m.position.z); return m.clock > m.wind() - .05, 2.); h.block_down = true; await secs(.3); h.block_down = false; safe(); tip("Parried", func(): return m.chest() if is_instance_valid(m) else h.position, Vector2(-90, -50), 1.6); await secs(1.9)
func _on_time(off := 0.) -> void: await until(func(): return h._since >= h._beat_at + off - .001, 2.); h.attack_now = true; await get_tree().physics_frame; await get_tree().physics_frame
func _still(kind: String, p: Vector3, hp := 1e6) -> Monster: var m := foe(kind, p); m.position = p; m.hp = hp; m.top_hp = hp; m.go(Monster.RECOVER); m.clock = -1e6; return m
func _r_blades() -> void:
	await fight(2, ["porter", "ember"]); g.hud._lines.clear(); var spot := o(11.7, .05, .9); put(spot, 1.55 + T); g.pitch = -.16; safe(); await secs(.4); var m := _still("trunk", Vector3(spot.x, 0, spot.z) + h.forward() * 2.5)
	h.grip = "shield"; roll(); say("IN TIME", "Every swing has a beat. Press again as the ring closes, and the blades ring."); tip("The ring closes on the beat", Vector2(262, 135), Vector2(112, -46), 1.3); h.attack_now = true; await secs(.05)
	for k in 9:
		await _on_time(); m.position = Vector3(spot.x, 0, spot.z) + h.forward() * 2.5 if m.state == Monster.RECOVER else m.position
		if k == 3: tip("Each in a row: harder, and a note higher", Vector2(278, 118), Vector2(110, -44), 2.4)
		if k == 5: tip("Its clasps are straining", func(): return m.position + Vector3.UP * (m.k.h + .35), Vector2(-120, -30), 1.8)
	await secs(.9); stop()
	for q in [["one", "One hand: quick, and ends in a long thrust.", 4], ["two", "Both hands: wide and slow. The third sends it up, the fourth comes down on it.", 4], ["pair", "Two swords: five moves with both at once.", 5]]:
		clear(); g.monsters.clear(); put(spot, 1.55 + T); safe(); h.grip = q[0]; h._picked = true; await secs(.5); m = _still("trunk", Vector3(spot.x, 0, spot.z) + h.forward() * 2.4); m.k = m.k.duplicate(); m.k.nerve = 99.; roll(); say("GRIPS", q[1]); h.attack_now = true; await secs(.05); for k in int(q[2]) - 1: await _on_time()
		await secs(.65); stop()
	h.grip = "shield"
	for q in [["fore", Vector2(0, -1), false, Vector2(0, 2.0), "Ahead: knocks it away"], ["back", Vector2(0, 1), false, Vector2(0, -2.2), "Back: throws furthest"], ["still", Vector2.ZERO, false, Vector2(1.5, 1.), "Nothing: a spin all round"], ["up", Vector2.ZERO, true, Vector2(0, .5), "Jump held: straight up"]]:
		clear(); g.monsters.clear(); put(spot, 1.55 + T); safe(); g.pitch = -.14; await secs(.35); var f := h.forward(); var r := f.cross(Vector3.UP); m = _still("snapcase", spot + f * q[3].y + r * q[3].x + Vector3.UP * (1. if q[0] != "up" else 2.6)); m.position = spot + f * q[3].y + r * q[3].x + Vector3.UP * (1.1 if q[0] != "up" else 3.2); m.stun_for = 9.; m.vel = Vector3.UP * 4.; m.go(Monster.FLUNG)
		roll(); say("IN THE AIR", "The way you push picks the attack, and each throws its own way."); h.jump_now = true; h.jump_down = true; await secs(.16); h.move = q[1]; h.jump_down = q[2]; tip(q[4], func(): return m.chest() if is_instance_valid(m) else h.position, Vector2(100, -44), 1.2); h.attack_now = true; await secs(.12); h.move = Vector2.ZERO; await secs(.75); h.jump_down = false; stop()
func _r_cold() -> void:
	await fight(1, ["porter", "ember"]); g.hud._lines.clear(); var c := Wood.closet_at; put(c * Vector3(-.4, .05, -5.), c.basis.get_euler().y + PI + .06); g.pitch = -.07; safe(); await secs(.5); roll(); say("A SMALL WARDROBE", "By the fence, between two stacks of cases. There is nothing about it."); await secs(.9); await _steer(c * Vector3(0, 0, -1.5), .2, 2., -.05); g.yaw = c.basis.get_euler().y + PI; await secs(.3); g.arena.wood.use(h); await secs(1.); h.move = Vector2(0, -1); await until(func(): return g.wood, 2.); h.move = Vector2.ZERO
	say("OUT IN THE COLD", "In among the coats, and everybody comes out in a winter where the trees are hat-stands."); await until(func(): return g.arena.wood.here, 2.); safe(); await secs(2.4); stop(); g.hud._banner_age = 9.; h.position = Wood.pol(270., 8.6, Wood.Y + .05); g.pitch = -.05; await until(func(): return g.boss() != null, 6.); g.hud._act_age = 9.; var m: Monster = g.boss(); m.hp = 1e5; m.top_hp = 1e5
	roll(); say("THE LION", "First half: a great lion that fights with a lamp-post in its jaws."); tip("A mane of lost scarves. 112 springs, with the tail", func(): return m.position + Vector3.UP * 2.8, Vector2(120, -40), 2.6); await secs(2.7); stop()
	for q in [Monster.CUT, Monster.BACK, Monster.SLAM, Monster.SPIN, Monster.LUNGE]:
		m._chain.clear(); m.position = Wood.middle() + Vector3(0, 0, 3.7 if q != Monster.LUNGE else -1.5); m.vel = Vector3.ZERO; h.position = Wood.pol(270., 8.6, Wood.Y + .05); h.velocity = Vector3.ZERO; g.yaw = 0.; h.look = 0.; g.pitch = -.06; safe(); m.target = h; m.yaw = PI; m.attack = q; m.go(Monster.WINDUP); m.clock = .3; g.hud._lines.clear()
		if q != Monster.BACK: roll(); say("THE LION", "It sweeps both ways, slams, spins, and leaps back to have room for a rush.")
		await until(func(): return m.state == Monster.STRIKE, 3.); await secs(.3)
		if q == Monster.SLAM: h.jump_now = true
		await secs(.3); if q != Monster.CUT: stop()
		if q == Monster.CUT: rolling = true
	m._chain.clear(); m.position = Wood.middle() + Vector3(0, 0, 3.); m.yaw = PI; m.go(Monster.RECOVER); m.clock = -2.; h.position = Wood.pol(270., 7.6, Wood.Y + .05); h.grip = "two"; await secs(.4); roll(); say("OF TWO MINDS", "Second half: it comes apart, and there are two."); h.attack_now = true; await secs(.05); await _on_time(); m.take(1e9, 1); await until(func(): return g.monsters.size() == 2, 6.); await secs(1.1); stop(); g.hud._act_age = 9.; h.grip = "shield"
	var heads: Monster; var tails: Monster; for q in g.monsters.values(): if q.kind == "heads": heads = q
	for q in g.monsters.values(): if q.kind == "tails": tails = q
	for q in [heads, tails]: q.hp = 1e5; q.top_hp = 1e5
	tails.position = Wood.pol(90., 15., Wood.Y); tails.go(Monster.RECOVER); tails.clock = -1e6; heads.position = Wood.middle() + Vector3(1., 0, -1.); heads._chain.clear(); h.position = Wood.pol(270., 7.8, Wood.Y + .05); g.yaw = 0.; h.look = 0.; safe(); heads.target = h; heads.attack = Monster.PILLARS; heads.go(Monster.WINDUP); roll(); say("HEADS", "Keeps away and does it with ice: icicles, and rings where more comes up."); tip("Heads", func(): return heads.chest(), Vector2(-70, -40), 2.4); await until(func(): return not g.frosts.is_empty(), 2.); await secs(.35); h.move = Vector2(1, 0); await secs(.55); h.move = Vector2.ZERO; await secs(.8); stop()
	heads.position = Wood.pol(90., 15., Wood.Y); heads.go(Monster.RECOVER); heads.clock = -1e6; h.position = Wood.pol(270., 8., Wood.Y + .05); g.yaw = 0.; h.look = 0.; h.yaw = 0.; tails.position = h.position + Vector3(-3.4, 0, -1.6); tails.go(Monster.CHASE); tails.target = h; safe(false); h.hp = h.top_hp; g.pitch = -.16; roll(); say("TAILS", "Wants to be behind you. A pounce in the back stuns."); tip("Tails", func(): return tails.chest(), Vector2(-70, -40), 2.); await until(func(): h._safe = minf(h._safe, 0.); return h._stagger > .8, 6.); safe(); await secs(1.1); stop()
	tails.position = Wood.pol(100., 15., Wood.Y); tails.go(Monster.RECOVER); tails.clock = -1e6; var b: Vector3 = g.arena.wood._boons[1].spot; g.arena.wood._boons[1].back = 0.; var way := (Vector3(b.x, 0, b.z).normalized()); h.position = b - Vector3.UP * 1.1 - way * 4.2; h.yaw = atan2(-way.x, -way.z); h.look = h.yaw; g.yaw = h.yaw; g.pitch = -.14; safe(); await secs(.3); roll(); say("THREE THINGS", "Skates, a metronome and a watch: faster feet, faster hands, less waiting. For a while."); tip("Runs out after eleven seconds", b, Vector2(100, -40), 1.4); await secs(.5); h.move = Vector2(0, -1); await secs(.6); h.move = Vector2.ZERO; await secs(.2); for k in 6: h.attack_now = true; await secs(.02); await _on_time()
	await secs(.6)
## The host is lost while this one looks on. It can't be filmed any faster or slower than it happens.
func _r_guest() -> void:
	while g.phase != g.FIGHT: await get_tree().process_frame
	var pics := []; var gone := -1.; var back := -1.; g.hud._clue_age = 99.; say("HOST GONE", "The host's game is shut down in the middle of a fight.")
	while back < 0. or Net.real() < back + 3.6:
		await RenderingServer.frame_post_draw; var t := Net.real(); if not pics.is_empty() and t - pics[-1][0] < 1. / 31.: continue
		pics.append([t, get_viewport().get_texture().get_image(), band.get_texture().get_image()])
		if gone < 0.: while pics[0][0] < t - 1.8: pics.pop_front()
		if g.waiting and gone < 0.: gone = t; say("HOST GONE", "Everything stands still while the players who are left find a new host."); tip("Nobody loses their bag", Vector2(240, 128), Vector2(120, 50), 2.6)
		if gone > 0. and not g.waiting and back < 0.: back = t; say("HOST GONE", "One of them goes on as host: the same round, the same luggage, the same lives."); tip("And on it goes", func(): return g.me().body_at() + Vector3.UP * 1.4, Vector2(100, -40), 2.4)
	var n := 0; var end: float = pics[-1][0]; var i := 0; var t: float = pics[0][0]
	while t < end:
		while i < pics.size() - 1 and pics[i + 1][0] <= t: i += 1
		pics[i][1].save_png("%s/f%08d.png" % [Net.args.dir, n]); pics[i][2].save_png("%s/b%08d.png" % [Net.args.dir, n]); n += 1; t += 1. / 30.
	print("REEL cut 0 %d gone at %d back at %d" % [n, int((gone - pics[0][0]) * 30.), int((back - pics[0][0]) * 30.)])
## Standing about, and getting about.
func _r_life() -> void:
	await fight(2, ["porter", "lid"]); g.hud._lines.clear(); g.hud.view.modulate.a = 0.; var spot := o(11.7, .05, .9); var face := 1.55 + T
	var kit := func(ids: Array, grip: String) -> void:
		g.pack.things.clear(); for id in ids: var s: Array = get_parent()._spot(g.pack, id); g.pack.place({id = id, level = 1, turns = s[1]}, s[0])
		h.held = 0; h.equip(g.pack.stats()); h.grip = grip; h._picked = true; put(spot, face); h.yaw = face; safe()
	for x in Pack.W: for y in Pack.H: g.pack.open[Vector2i(x, y)] = true
	look_from(func(c: Camera3D): var f := h.forward(); c.position = h.body_at() + f * 2.35 + f.cross(Vector3.UP) * -.8 + Vector3.UP * 1.2; c.look_at(h.body_at() + Vector3.UP * .85))
	for q in [[["porter", "lid"], "shield", "knock", 1.3], [["porter"], "one", "toss", 1.45], [["porter", "ember"], "pair", "cross", 1.5], [["splitter"], "two", "plant", 1.9], [[], "one", "box", 1.5]]:
		kit.call(q[0], q[1]); await secs(.4); roll(); say("STANDING ABOUT", "Left alone, the knight breathes, shifts, and does something with whatever is in hand."); await secs(.15); h.stance.fidget = q[2]; h.stance._f = 0.; await secs(q[3]); stop()
	kit.call(["porter", "lid"], "shield"); h.visible = false; var row := spot + h.forward() * 1.5; var all_ := []; var side := h.forward().cross(Vector3.UP); for i in 4: var m := _still(["snapcase", "purse", "hamper", "snapcase"][i], row + side * [-1.9, -.7, .8, 2.3][i]); all_.append(m); m.yaw = face
	look_from(func(c: Camera3D): c.position = row + h.forward() * 5.6 + Vector3.UP * 1.5; c.look_at(row + Vector3.UP * .6)); await secs(.9)
	var hold := func() -> void: for i in 4: var m: Monster = all_[i]; m.position = Vector3(row.x, 0, row.z) + side * [-1.9, -.7, .8, 2.3][i]; m.vel = Vector3.ZERO; m.yaw = face; m.state = Monster.CHASE; m.clock = 9.
	get_tree().process_frame.connect(hold); await secs(.2); roll(); say("LUGGAGE", "It's no better: it yawns, snaps at nothing, looks round and hops on the spot."); await secs(3.2); stop(); get_tree().process_frame.disconnect(hold)
	clear(); g.monsters.clear(); h.visible = true; put(spot - Vector3(sin(face), 0, cos(face)) * -4.2, face); safe(); h.yaw = face
	look_from(func(c: Camera3D): var f := Vector3(-sin(face), 0, -cos(face)); var p := h.body_at(); c.position = p + f * 3.3 + f.cross(Vector3.UP) * 1.5 + Vector3(0, .9, 0); c.look_at(p + Vector3.UP * .85)); await secs(.4)
	roll(); say("GETTING ABOUT", "Longer strides, a proper skid, a somersault for the second jump, and a landing."); h.move = Vector2(0, -1); await secs(.7); h.move = Vector2.ZERO; await secs(.55); g.yaw = face + PI; h.look = g.yaw; h.move = Vector2(0, -1); await secs(.45); h.jump_down = true; h.jump_now = true; await secs(.42); h.jump_now = true; await secs(.95); h.move = Vector2.ZERO; await secs(.5); stop()
	h.jump_down = false; g.yaw = face; h.look = face; put(spot, face); h.yaw = face; safe(); h.position.y = 8.5; h.velocity = Vector3.ZERO; await secs(.25); roll(); say("GETTING ABOUT", "From high enough, everybody lands like that."); await secs(1.5); stop(); lens = Callable(); g.camera.make_current(); g.hud.view.modulate.a = 1.
## What a string that was in time ends with.
func _r_ends() -> void:
	await fight(2, ["porter", "lid"]); g.hud._lines.clear(); for x in Pack.W: for y in Pack.H: g.pack.open[Vector2i(x, y)] = true
	var spot := o(11.7, .05, .9); var face := 1.55 + T; var f := Vector3(-sin(face), 0, -cos(face)); var r := f.cross(Vector3.UP); var n := 0
	for q in [["ricochet", ["porter", "lid"], "shield", "CLAIM CHECK", "Sword and shield: it goes round everybody, and it comes back."], ["draw", ["porter"], "one", "LAST CALL", "One hand: nothing falls until the sword is put away."], ["crescent", ["splitter"], "two", "DEAD WEIGHT", "Both hands: held up until it shines, and sent off along the ground."],
			["whirl", ["porter", "ember"], "pair", "ROUND TRIP", "Two swords: straight through them, spinning."], ["barrage", [], "one", "HANDLED WITH CARE", "No sword at all: a great many fists."], ["signature", ["hatpin"], "one", "SIGNED FOR", "A pointed one: D, for Dell, who signed for all of it."], ["kick", ["porter", "lid"], "shield", "LEFT LUGGAGE", "Three in time in the air: a kick, and a walk away from what comes next."]]:
		clear(); g.monsters.clear(); g.pack.things.clear(); for id in q[1]: var s: Array = get_parent()._spot(g.pack, id); g.pack.place({id = id, level = 1, turns = s[1]}, s[0])
		h.held = 0; h.equip(g.pack.stats()); h.grip = q[2]; h._picked = true; put(spot, face); h.yaw = face; g.yaw = face; g.pitch = -.16; safe(); h._fin_wait = 0.; h.streak = 0; g.hud._call[2] = 9.; await secs(.5)
		var m := _still("trunk" if q[0] in ["barrage", "signature", "ricochet"] else "snapcase", Vector3(spot.x, 0, spot.z) + f * 2.3); m.k = m.k.duplicate(); m.k.nerve = 99.; var more := [m]
		for w in [[1.7, 4.4], [-1.6, 4.9], [.2, 5.8]] if not q[0] in ["barrage", "signature"] else [[1.9, 4.6]]: more.append(_still("snapcase", Vector3(spot.x, 0, spot.z) + f * w[1] + r * w[0]))
		roll(); say(q[3], q[4]); safe(); if n == 0: tip("All of a string in time, and it ends like this", Vector2(262, 135), Vector2(110, -50), 1.7)
		if q[0] == "kick":
			for k in 3: more[0].go(Monster.RECOVER)
			h.jump_now = true; h.jump_down = true; await secs(.3); h.streak = 3; for b in more: b.hp = 70.; b.top_hp = 70.
			h._finish("kick")
		else:
			var steps := Moves.of(h.grip, h.sword().id).size() - 1; h.attack_now = true; await secs(.05)
			for k in steps:
				await until(func(): return h._landed_one, 1.); if m.alive(): m.position = Vector3(h.position.x, 0, h.position.z) + f * 2.2; m.vel = Vector3.ZERO; m.go(Monster.RECOVER); m.clock = -9.
				await _on_time()
			for b in more: b.hp = (60. if b.kind != "trunk" else 100.) if q[1] else 32.; b.top_hp = b.hp
		if h.fin == null: print("REEL FAIL no finisher: ", q[0])
		await until(func(): safe(); return h.fin == null, 5.); h.jump_down = false; await secs(.45); stop(); n += 1
