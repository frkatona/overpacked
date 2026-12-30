class_name Menu
extends Control
## The menus: at the start, in the middle of things, and at the end. Mouse, arrows or WASD; Enter, Escape. Whatever is pointed at plays the next note of a tune.

const BAR := 178.            # where the bar of a slider begins, after the longest of their names
const HOOK := [0, 3, 5, 6, 7, 10, 7, 12, 10, 7, 6, 3]
const MENU_FEED := "LOST PROPERTY OFFICE   +++   OPEN ALL NIGHT   +++   NOTHING IS EVER THROWN AWAY   +++   IF IT HAS TEETH IT IS NOT YOUR BAG   +++   PLEASE KEEP YOUR COAT WITH YOU AT ALL TIMES   +++   "
var game: Node
var page := ""
var items := []             # {id, text, kind: go field slider check, note, pose, get, put, from, till}
var at := 0
var typing := false
var _t := 0.
var _age := 0.
var _kick := []             # how far each choice still sticks out
var _hook := 0
var _hook_at := -9.
var _hits := []             # where each choice is, for the mouse
var _drag := -1
var _busy := 0.             # after a choice, while it is being stamped
var _then: Callable
var _stamp := 9.
var _stamp_at := Vector2.ZERO
var _jolt := 0.
var _notes := 0             # letters of the title that have been heard
var _rope := []
var _back: ColorRect
var _knight: Poser
var _front: Control
var _scraps := Cut.Scraps.new()
var _games := []
var _yes := 0
var _title := ""
var _said := ""
var _greeted := false       # the long jingle and the title letter by letter are for coming in, not for every step back

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_ALWAYS
	_back = ColorRect.new(); _back.set_anchors_preset(Control.PRESET_FULL_RECT); _back.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/backdrop.gdshader"); _back.material = m; add_child(_back)
	_knight = Poser.new(); add_child(_knight); _front = Control.new(); _front.set_anchors_preset(Control.PRESET_FULL_RECT); _front.mouse_filter = Control.MOUSE_FILTER_IGNORE; _front.draw.connect(_draw_front); add_child(_front); for i in 11: _rope.append([Vector2(-10, 60 + i * 4), Vector2(-10, 60 + i * 4)])
func _go(id: String, text: String, pose := "stand", note := "") -> Dictionary: return {id = id, text = text, kind = "go", pose = pose, note = note}
func _slider(id: String, text: String, get_: Callable, put: Callable, note := "", from := 0., till := 1.) -> Dictionary: return {id = id, text = text, kind = "slider", pose = "think", note = note, get = get_, put = put, from = from, till = till}
func _check(id: String, text: String, get_: Callable, put: Callable, note := "") -> Dictionary: return {id = id, text = text, kind = "check", pose = "strike", note = note, get = get_, put = put}
func _out(note := "") -> Dictionary: return _go("back", "Back", "leave", note)
func _pages(p: String) -> Array:
	match p:
		"main":
			var a := [_go("host_page", "Host game", "welcome", "Open to anybody, or only to friends"), _go("join_page", "Join game", "reach", "By code, or off the list"), _go("solo", "Play solo", "alone", "Just you and the luggage"), {id = "name", text = "Name", kind = "field", pose = "think", note = "What the tags say. %s to change it" % Hands.label("yes"), get = func(): return Net.player, put = func(s): Net.player = s, most = 16}, _go("options", "Options", "think", "Sound, voices, and what the buttons do"), _go("quit", "Quit", "leave", "The bags will still be here")]
			var d: Dictionary = Shrine.read_back(); if not d.is_empty(): a.push_front(_go("candle_page", "Continue: round %d" % d.round, "cheer", "A candle is still burning for you"))
			if Net.last_code != "": a.push_front(_go("rejoin", "Rejoin %s" % Net.last_code, "reach", "They may still be at it"))
			return a
		"candle": return [_go("on_alone", "Solo", "alone", "With the bag you had"), _go("on_open", "Public lobby", "welcome", "Whoever was there gets their own bag back"), _go("on_shut", "Private lobby", "think", "Whoever was there gets their own bag back"), _out()]
		"host": return [_go("open", "Public lobby", "welcome", "On the list, for anybody with room in their evening"), _go("shut", "Private lobby", "think", "Five letters, copied for you to send to friends"), _out()]
		"join":
			var a := [{id = "code", text = "Code", kind = "field", pose = "reach", note = "Five letters, beginning with P" + ("" if Hands.pad else ". Ctrl V works"), get = func(): return _typed, put = func(s): var found := Net.code_in(s.to_upper()); _typed = found if found != "" else s.to_upper().left(5), most = 5}, _go("join", "Join", "strike", "In you go"), _go("quick", "Quick join", "cheer", "The fullest with room, or a new one for the next who asks")]
			for g in _games.slice(0, 5): a.append(_go("game:" + g.code, "%s  %d/%d" % [g.host, g.players, Net.SEATS], "reach", "Round %d, %s" % [g.round, "in a fight. You pack while they finish" if g.busy else "packing"]))
			a.append(_out()); return a
		"options": return [_go("audio", "Audio", "cheer", "Volumes and voice chat"), _go("video", "Video", "think", "Window, resolution and dithering"), _go("effects", "Effects", "strike", "Impact frames, camera shake and the camera"), _go("input", "Controls", "reach", "Sensitivity, vibration and key bindings"), _out()]
		"audio": return [_slider("sound", "SFX volume", func(): return Sfx.sound, func(x): Sfx.sound = x; Sfx.keep(), "Footsteps, swords, luggage"), _slider("music", "Music volume", func(): return Sfx.music, func(x): Sfx.music = x; Sfx.keep(), "The gramophone, and everything else that hums"), _go("voice", "Voice chat", "cheer", "Who hears you, and how loud they are"), _out()]
		"video":
			var w := get_window(); return [_check("full", "Fullscreen", func(): return Display.is_full(w), func(on): Display.full(w, on), "The whole screen, or a window you can resize by its edges"), {id = "window", text = "Resolution", kind = "cycle", pose = "reach", note = Display.drawn(w), get = func(): return Display.says(w), step = func(d): Display.step(w, d)}, _check("vsync", "V-Sync", Display.has_vsync, func(on): Display.vsync(on); game.hud._set_kept("vsync", on), "Waits for the monitor, so the picture never tears"),
				_slider("dither", "Dithering", func(): return game.dither, func(x): game.dither = x; Look.dither(x, game.dither_far); game.hud._set_kept("dither", x), "Dithering strength. The dots between one shade and the next"), _slider("dither_far", "Distance fade", func(): return game.dither_far, func(x): game.dither_far = x; Look.dither(game.dither, x); game.hud._set_kept("dither_far", x), "Less dithering up close, so enemies and text are clear. At 0% it is the same at any distance"), _check("dots", "Surface-stable", func(): return game.dots, func(on): game.dots = on; Look.stick(on); game.hud._set_kept("dots", on), "World-space dithering: the dots stay on things, and not on the screen"), _out()]
		"effects": return [_check("flash", "Impact frames", func(): return game.flashes, func(on): game.flashes = on; game.hud._set_kept("flashes", on), "Flashes on heavy hits and parries, and shaking letters"), _slider("shaking", "Camera shake", func(): return game.shaking, func(x): game.shaking = x; game.hud._set_kept("shaking", x), "Blows, landings and the train. All the way down is none"), _check("films", "Cinematics", func(): return game.films, func(on): game.films = on; game.hud._set_kept("films", on), "The camera goes round to the side for a finisher"), _check("timing", "Timing ring", func(): return game.timing, func(on): game.timing = on; game.hud._set_kept("timing", on), "Closes on the crosshair as it's time to swing again"), _out()]
		"input":
			var a := []; if not Hands.pad: a.append(_slider("mouse", "Mouse sens.", func(): return game.sensitivity, func(x): game.sensitivity = x; game.hud._set_kept("mouse", x), "Mouse sensitivity", .2, 3.))
			a.append(_slider("stick", "Stick sens.", func(): return game.turning, func(x): game.turning = x; game.hud._set_kept("stick", x), "Controller look sensitivity", .2, 3.)); a.append(_check("rumble", "Vibration", func(): return game.rumbles, func(on): game.rumbles = on; Hands.shaking = on; game.hud._set_kept("rumbles", on), "Controller vibration")); a.append(_go("controls", "Key bindings", "strike", "What every button does")); a.append(_out()); return a
		"voice":
			var v := Net.voice; var note: String = v.trouble if v.trouble != "" else ["Nobody hears you, and you hear nobody", "They hear you while you hold %s" % Hands.label("talk"), "They hear you all the time"][v.how]
			return [{id = "how", text = "Voice", kind = "cycle", pose = "cheer", note = note, get = func(): return Voice.HOWS[Net.voice.how], step = func(d): Net.voice.set_how(Net.voice.how + d)}, _slider("voices", "Voice volume", func(): return Net.voice.loud, func(x): Net.voice.set_loud(x), "The others. The music makes room for them by itself"), {id = "mic", text = "Input", kind = "cycle", pose = "reach", note = "Input device. Default is whichever one Windows uses" if not v.mics.is_empty() else "Input device. The list comes once you're online", get = func(): return Net.voice.mic_name(), step = func(d): Net.voice.next_mic(d)}, _out("Voices go through Epic's servers. Nothing is kept by this game")]
		"controls": return [_out()]
		"pause": return [_go("resume", "Resume", "strike", "" if Net.mode == "solo" else "The others haven't stopped")] + ([_go("players", "Players", "welcome", "Who is here, and who you'd rather not hear")] if Net.mode in ["host", "client"] else []) + [_go("options", "Options", "think"), _go("leave", "Quit to menu", "leave", "This run ends here" if game.seats.size() < 2 else "The others go on without you")]
		"players":
			var a := []; var ids: Array = game.seats.keys(); ids.sort()
			for q in ids: if q != Net.id(): var s: Dictionary = game.seats[q]; a.append({id = "hear:%s" % s.uid, text = "Voice: " + s.name.left(8), kind = "check", pose = "think", note = "Off, and you won't hear them. Their line is %s%s" % [["silent", "poor", "fair", "good"][Net.bars(game.heroes[q].line) if game.heroes.has(q) else 3], ", %d ms there and back" % roundi(Net.ping * 1000.) if q == 1 and Net.ping > 0. else ""], get = func(): return not Net.voice.hushed.has(s.uid), put = func(on): Net.voice.hush(s.uid, not on)}); if Net.is_host(): a.append(_go("out:%d" % q, "Kick " + s.name.left(10), "strike", "They can't come back to this game"))
			if Net.mode == "host" and not Net.here: a.append({id = "public", text = "Public lobby", kind = "check", pose = "welcome", note = "Whether strangers find this game on the list", get = func(): return Net.public, put = func(on): Net.set_public(on)})
			a.append(_out("Nobody else is here" if game.seats.size() < 2 else "")); return a
		"over" when Net.is_host() and not game.candle.is_empty() and not (game.won and game.lives > 0): return [_go("to_candle", "Checkpoint", "cheer", "Back to round %d, with the bag you had there" % game.candle.round), _go("again", "Restart", "strike", "The bags have been put back"), _go("leave", "Quit to menu", "leave", "It goes on burning. You'll find it on the menu")]
		"over": return ([_go("again", "Continue" if game.won and game.lives > 0 else "Restart", "strike", "Past round ten" if game.won and game.lives > 0 else "The bags have been put back")] if Net.is_host() else []) + [_go("leave", "Quit to menu", "leave", "" if Net.is_host() or Net.mode == "menu" else "Or wait: the host may want another go")]
	return []
var _typed := ""
var _caret := 0               # which letter of the field one is at
var _ask_in := 0.
## The same page again, because something on it has changed: who is here, what is in the player's hands, or the list of games.
func again() -> void:
	if page == "" or _busy > 0.: return
	var was: String = items[at].id if at < items.size() else ""; items = _pages(page); while _kick.size() < items.size(): _kick.append(1.)
	_kick.resize(items.size()); at = mini(at, items.size() - 1); for i in items.size(): if items[i].id == was: at = i
## Who has left a door open. It keeps looking for as long as somebody reads the list.
func _look() -> void:
	_ask_in = 8.; if Net.here or Net.args.has("lab") and not Net.args.has("online"): return
	var g := await Net.find()
	if page != "join" or str(g) == str(_games): return
	Sfx.play("merged" if g.size() > _games.size() else "tick", null, .5); _games = g; again()
func open(p: String) -> void:
	visible = true; page = p; items = _pages(p); at = 0; typing = false; _age = 0.; _busy = 0.; _notes = 0; _jolt = 1.; _drag = -1; _kick.clear(); for i in items: _kick.append(0.)
	_title = {main = "Overpacked", candle = "Go on", host = "Host", join = "Join", options = "Options", audio = "Audio", video = "Video", effects = "Effects", input = "Controls", voice = "Voice", controls = "Keys", players = "Players", pause = "Paused", over = "Claimed" if p == "over" and game.won and game.lives > 0 else "Unclaimed"}[p]; _knight.take(["porter", "queue", "ember", "splitter", "corkscrew"].pick_random()); _pose()
	if p == "main" and _greeted: _notes = 99; _age = .5
	if p == "join": _look(); if not Net.args.has("lab"): var found := Net.code_in(DisplayServer.clipboard_get()); if found != "": _typed = found; items = _pages(p); at = 1; _jolt = 1.   # somebody sent it: only Join is left to press
	if p == "host": Net.warm()
	if p == "voice": _mics()
	Sfx.play({main = "hello" if not _greeted else "zip", over = "sting_win" if game.won and game.lives > 0 else "sting_lose"}.get(p, "zip")); _greeted = _greeted or p == "main"; game.hud.zip()
func shut() -> void: _greeted = page != "over" and _greeted and page != "main"; visible = false; page = ""; typing = false
func _pose(hard := false) -> void: if at < items.size(): _knight.strike_pose("slump" if page == "over" and not (game.won and game.lives > 0) else "cheer" if page == "over" else items[at].pose, hard)
## The next note of the tune, as long as whoever is choosing keeps moving.
func _note(vol := 1.) -> void:
	var t := Time.get_ticks_msec() / 1000.; _hook = 0 if t - _hook_at > 1.6 else (_hook + 1) % HOOK.size(); _hook_at = t; Sfx.play("cut", null, vol, pow(2., HOOK[_hook] / 12.))
func pick(i: int) -> void:
	i = posmod(i, items.size()); if i == at and _kick[i] > .1: return
	if typing: typing = false; Net.keep_player()
	if i != at: _note()
	at = i; _kick[i] = 1.; _jolt = maxf(_jolt, .35); _pose(); if i < _hits.size(): _scraps.burst(_hits[i].position + Vector2(8, 8), 4, 90., ["gold", "scarf", "pale"], 2)
func press() -> void:
	if _busy > 0. or items.is_empty(): return
	var it: Dictionary = items[at]; var mid: Vector2 = _hits[at].get_center() if at < _hits.size() else size / 2.
	match it.kind:
		"check": it.put.call(not it.get.call()); Sfx.play("toggle", null, 1., 1.2 if it.get.call() else .8); _kick[at] = 1.; _scraps.burst(mid, 10, 150., ["teal", "pale"]); return
		"slider": _slide(.1); return
		"cycle": _turn(1); return
		"field": typing = not typing; _caret = str(it.get.call()).length(); Net.keep_player(); Sfx.play("type" if typing else "toggle"); _kick[at] = 1.; return
	if it.id in ["back", "resume"]: Sfx.play("back"); _act(it.id); return
	_yes = (_yes + 1) % 3; Sfx.play(["yes", "yes2", "yes3"][_yes]); Sfx.play("stamp", null, .6); _kick[at] = 1.8; _jolt = 1.; _stamp = 0.; _stamp_at = mid + Vector2(34, -4); _knight.strike_pose("strike" if it.pose != "leave" else "leave", true); _scraps.burst(mid, 34, 260., ["gold", "scarf", "pale", "teal"]); _busy = .34; _then = _act.bind(it.id)
func _act(id: String) -> void:
	if id.begins_with("game:"): Net.join(id.substr(5)); return
	if id.begins_with("out:"): game.show_out(int(id.substr(4))); return
	match id:
		"host_page": open("host")
		"candle_page": open("candle")
		"on_alone": game.resume = Shrine.read_back(); Net.solo()
		"on_open", "on_shut": game.resume = Shrine.read_back(); Net.host(id == "on_open")
		"to_candle": game.back_to_candle()
		"open": game.resume = {}; Net.host(true)
		"shut": game.resume = {}; Net.host(false)
		"quick": game.resume = {}; Net.quick()
		"rejoin": Net.join(Net.last_code)
		"back": back()
		"solo": game.resume = {}; Net.solo()
		"join_page": _games = []; open("join")
		"join": Net.join(_typed)
		"options", "main", "audio", "video", "effects", "input", "voice", "controls", "players": open(id)
		"quit": Net.quit()
		"resume": game.pause(false)
		"leave": Net.leave("")
		"again": game.again()
func _mics() -> void:
	await Net.voice.look_for_mics(); if page == "voice": again()
func _turn(d: int) -> void: var it: Dictionary = items[at]; it.step.call(d); Sfx.play("toggle", null, 1., 1.1); _kick[at] = 1.; _scraps.burst(_hits[at].get_center() if at < _hits.size() else size / 2., 6, 120., ["teal", "pale"]); again()
func _slide(d: float) -> void:
	var it: Dictionary = items[at]; if it.kind == "cycle": _turn(1 if d > 0. else -1)
	if it.kind != "slider": return
	var f := clampf(inverse_lerp(it.from, it.till, it.get.call()) + d, 0., 1.); _set_slider(at, f)
func _set_slider(i: int, f: float) -> void:
	var it: Dictionary = items[i]; var was: float = it.get.call(); it.put.call(lerpf(it.from, it.till, f)); if absf(was - it.get.call()) > .012 * (it.till - it.from): Sfx.play("tick", null, 1., pow(2., floorf(f * 14.) / 12.)); _kick[i] = maxf(_kick[i], .5)
## Back on the page one came from, on the choice that led away from it.
func _find(id: String) -> void: for i in items.size(): if items[i].id == id: at = i; _pose()
func back() -> void:
	if typing: typing = false; Net.keep_player(); Sfx.play("toggle"); return
	match page:
		"join", "host", "candle":
			Sfx.play("back"); if Net.busy: Net.leave("")
			open("main")
		"options": Sfx.play("back"); open("pause" if game.paused else "main"); _find("options"); return
		"audio", "video", "effects", "input": var was := page; Sfx.play("back"); open("options"); _find(was); return
		"voice", "controls": var was := page; Sfx.play("back"); open("audio" if was == "voice" else "input"); _find(was); return
		"players": Sfx.play("back"); open("pause"); return
		"pause": Sfx.play("back"); game.pause(false)
## The cross or the stick. In a field it turns the letters like a lock: up and down for the letter, left and right along them, and right past the last for one more.
func nudge(way: Vector2i) -> void:
	if not visible or _busy > 0. or items.is_empty(): return
	if not typing:
		if way.y: pick(at + way.y)
		else: _slide(.1 * way.x)
		return
	var it: Dictionary = items[at]; var s: String = str(it.get.call()).to_upper(); var set_ := Net.LETTERS if it.id == "code" else "ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789-.'"
	_caret = clampi(_caret, 0, s.length())
	if way.x < 0: _step(-1, s); return
	if way.x > 0 and _caret < s.length() - 1: _step(1, s); return
	if way.x > 0 or s == "": if s.length() < it.most: _caret = s.length(); s += "P" if it.id == "code" and s == "" else "A"
	if way.y and s != "": _caret = mini(_caret, s.length() - 1); s[_caret] = set_[posmod(set_.find(s[_caret]) + way.y, set_.length())]
	it.put.call(s); Sfx.play("type", null, 1., pow(2., (s.length() * 2 % 12) / 12.)); _kick[at] = maxf(_kick[at], .6)
## Along the letters, without changing them.
func _step(n: int, s: String) -> void:
	var was := _caret; _caret = clampi(_caret + n, 0, s.length()); _t = 0.; Sfx.play("tick" if was != _caret else "bad", null, .5 if was != _caret else .3)
## The letter the caret is on goes, for whoever has no Backspace.
func _rub() -> void: var it: Dictionary = items[at]; var s: String = it.get.call(); if s != "": _caret = clampi(_caret, 0, s.length() - 1); it.put.call(s.erase(_caret)); _caret = mini(_caret, maxi(0, s.length() - 2)); Sfx.play("type")
func bad() -> void: Sfx.play("bad"); _jolt = 1.; if at < _kick.size(): _kick[at] = -1.

func _input(e: InputEvent) -> void:
	if not visible or _busy > 0.: return
	if e is InputEventMouseMotion:
		if _drag >= 0: _set_slider(_drag, clampf((e.position.x - _hits[_drag].position.x - BAR - 2.) / 92., 0., 1.))
		else: for i in _hits.size(): if _hits[i].has_point(e.position) and i != at and i < items.size(): pick(i)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if not e.pressed: _drag = -1; return
		for i in mini(_hits.size(), items.size()):
			if not _hits[i].has_point(e.position): continue
			if i != at: pick(i)
			if typing and items[i].kind == "field": _caret = clampi(roundi((e.position.x - _hits[i].position.x - 71.) / 12.), 0, str(items[i].get.call()).length()); _t = 0.; get_viewport().set_input_as_handled(); return
			if items[i].kind == "slider": _drag = i; _set_slider(i, clampf((e.position.x - _hits[i].position.x - BAR - 2.) / 92., 0., 1.))
			else: press()
			get_viewport().set_input_as_handled(); return
	elif e is InputEventJoypadButton and e.pressed:
		get_viewport().set_input_as_handled()
		if Hands.hit(e, "yes"):
			if not typing: press(); return
			press(); if page == "join" and items[at].id == "code" and _typed.length() == 5: at = 1; press()
		elif typing and Hands.hit(e, "turn"): _rub()
		elif Hands.hit(e, "no") or Hands.hit(e, "pause") and page == "pause": back()
	elif e is InputEventKey and e.pressed:
		get_viewport().set_input_as_handled()
		if typing and items[at].kind == "field": _type(e); return
		match e.physical_keycode:
			KEY_UP, KEY_W: pick(at - 1)
			KEY_DOWN, KEY_S, KEY_TAB: pick(at + 1)
			KEY_LEFT, KEY_A: _slide(-.1)
			KEY_RIGHT, KEY_D: _slide(.1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: if not e.echo: press()
			KEY_ESCAPE: if not e.echo: back()
			_: if items[at].kind == "field" and e.unicode > 32: typing = true; _caret = str(items[at].get.call()).length(); _type(e)
func _type(e: InputEventKey) -> void:
	var it: Dictionary = items[at]; var s: String = it.get.call(); _caret = clampi(_caret, 0, s.length())
	if e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_TAB, KEY_UP, KEY_DOWN]:
		typing = false; Net.keep_player(); Sfx.play("toggle")
		if page == "join" and it.id == "code" and s.length() == 5 and e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]: at = 1; press()
		return
	if e.ctrl_pressed and e.physical_keycode == KEY_V: var pasted := DisplayServer.clipboard_get().strip_edges(); var found := Net.code_in(pasted) if it.id == "code" else ""; var room: int = it.most - s.length(); pasted = pasted.left(room); s = found if found != "" else s.insert(_caret, pasted); _caret = s.length() if found != "" else _caret + pasted.length()
	elif e.physical_keycode == KEY_LEFT: _step(-1, s); return
	elif e.physical_keycode == KEY_RIGHT: _step(1, s); return
	elif e.physical_keycode == KEY_HOME: _step(-99, s); return
	elif e.physical_keycode == KEY_END: _step(99, s); return
	elif e.physical_keycode == KEY_BACKSPACE:
		if _caret > 0: _caret -= 1; s = s.erase(_caret)
	elif e.physical_keycode == KEY_DELETE:
		if _caret < s.length(): s = s.erase(_caret)
	elif e.unicode >= 32 and s.length() < it.most: s = s.insert(_caret, char(e.unicode)); _caret += 1
	else: Sfx.play("bad", null, .5); return
	it.put.call(s)
	Sfx.play("type", null, 1., pow(2., (s.length() * 2 % 12) / 12.)); _kick[at] = maxf(_kick[at], .6); if at < _hits.size(): _scraps.burst(Vector2(_hits[at].position.x + 60 + _caret * 12, _hits[at].get_center().y), 3, 110., ["gold", "pale"])

func _process(dt: float) -> void:
	if not visible: return
	_t += dt; _age += dt; _stamp += dt; _jolt = maxf(0., _jolt - dt * 4.5); _scraps.step(dt); var S := size
	for i in _kick.size(): _kick[i] = move_toward(_kick[i], .55 if i == at else 0., dt * 5.)
	if _busy > 0.:
		_busy -= dt
		if _busy <= 0. and _then.is_valid(): var f := _then; _then = Callable(); f.call()
		if not visible: return
	var land := int(_age * 15.) ; if page == "main" and _notes < _title.length() and land > _notes: _notes += 1; Sfx.play("cut", null, .8, pow(2., [0, 3, 7, 10, 12, 10, 7, 15, 14, 19][(_notes - 1) % 10] / 12.)); _jolt = maxf(_jolt, .3)
	if page == "join": _ask_in -= dt; if _ask_in <= 0.: _look()
	if Net.notice != _said: _said = Net.notice; if _said != "" and not Net.busy and Net.coming_back == 0: bad()
	var col: Array = {main = ["scarf", "plum2", "gold"], host = ["coral", "plum2", "teal"], candle = ["gold", "navy", "scarf"], voice = ["teal", "plum2", "gold"], audio = ["teal", "navy", "gold"], video = ["coral", "plum2", "gold"], effects = ["scarf", "navy", "gold"], input = ["plum", "navy", "teal"], controls = ["plum", "navy", "gold"], players = ["teal", "plum2", "scarf"], join = ["teal", "navy", "scarf"], options = ["gold", "coral", "plum"], pause = ["plum", "plum2", "gold"], over = ["gold", "scarf", "teal"] if game.won and game.lives > 0 else ["plum2", "navy", "scarf"]}[page]; var m: ShaderMaterial = _back.material
	m.set_shader_parameter("one", Look.steady(col[0], 1)); m.set_shader_parameter("two", Look.steady(col[1], 0 if col[1] in ["plum2", "navy"] else 1)); m.set_shader_parameter("three", Look.steady(col[2], 1)); m.set_shader_parameter("ink", Look.ink()); m.set_shader_parameter("size", S); m.set_shader_parameter("t", _t); m.set_shader_parameter("jolt", _jolt); m.set_shader_parameter("see", 1. if game.phase != game.MENU else 0.)
	var slam := maxf(0., 1. - _age * 5.); _knight.position = Vector2(S.x - 262. + slam * slam * 260. + _jolt * 4., S.y - 262.).round(); _front.queue_redraw()
	# The string that points
	if at < _hits.size():
		var end: Vector2 = _hits[at].position + Vector2(5, _hits[at].size.y / 2.); _rope[0][0] = Vector2(-6, 30); _rope[-1][0] = _rope[-1][0].lerp(end, 1. - exp(-dt * 26.))
		for i in range(1, _rope.size() - 1): var v: Vector2 = (_rope[i][0] - _rope[i][1]) * .93; _rope[i][1] = _rope[i][0]; _rope[i][0] += v + Vector2.DOWN * 420. * dt * dt
		var each := maxf(5., _rope[0][0].distance_to(end) * 1.12 / (_rope.size() - 1))
		for k in 6:
			for i in _rope.size() - 1:
				var d: Vector2 = _rope[i + 1][0] - _rope[i][0]; var o := d * (1. - each / maxf(.1, d.length())) * .5
				if i > 0: _rope[i][0] += o
				if i < _rope.size() - 2: _rope[i + 1][0] -= o
func _draw_front() -> void:
	var S := size; var ink := Look.ink(); var on := _front; var boil := _t if game.flashes else 0.; _hits.resize(items.size())
	var k := 5 if page == "main" else 4; var many := items.size() > 9; var y0 := (88. if items.size() < 7 else 77.) if page == "main" else 61. if many else 74.; Cut.word(on, Vector2(14 + _jolt * 3., 30 if page == "main" else 28), _title, k, 7. + _title.length(), clampf(_age * 15. / (_title.length() + 3), 0., 1.) if page == "main" else clampf(_age * 5., 0., 1.), floorf(_t * 3.) * .1 if game.flashes else 0., -.05)
	var step := minf(29., (S.y - y0 - (34. if many else 40.)) / maxf(1., items.size())); var small := step < 27.
	for i in items.size():
		var it: Dictionary = items[i]; var mine := i == at; var kk: float = _kick[i]; var come := clampf(_age * 6. - i * .35, 0., 1.); come = 1. - pow(1. - come, 3.); var p := Vector2(24 + (i * 5 if it.kind in ["go", "field"] and page in ["main", "pause", "options", "host", "join", "candle", "over"] else 4) + kk * (17. if it.kind != "slider" else 0.) - (1. - come) * 260. + (randf_range(-3, 3) if kk < 0. else 0.), y0 + i * step); var turn := (-.045 + (.035 if i % 2 else -.02) if step >= 27. and it.kind in ["go", "field"] else -.02) + (.012 * sin(_t * 9.) * float(mine and game.flashes)); var size_ := 3 if mine and not small else 2; var words: String = it.text; if it.kind != "go": size_ = 2
		var w := words.length() * (5. * size_ + 4.) + 26.; var tall := 23. if mine and not small and it.kind == "go" else 17.
		if it.kind == "slider": w = BAR + 106.
		elif it.kind == "check": w = BAR + 58.; tall = 17.
		elif it.kind == "cycle": w = maxf(BAR + 106., BAR + 10. + (str(it.get.call()).length() * 12. if str(it.get.call()).length() < 9 else minf(30., str(it.get.call()).length()) * 6. + 6.))
		elif it.kind == "field": w = maxf(174., 68. + (str(it.get.call()).length() + 2) * 13.)
		Cut.tag(on, p, w, tall, turn, Cut.c("pale") if mine else ink, ink if mine else Cut.c("pale"), Cut.c("gold" if not mine else "teal") if mine else Color(ink, .35), Vector2(4, 4) if mine else Vector2(2, 2)); _hits[i] = Rect2(p + Vector2(-2, -tall / 2. - 3), Vector2(w + 8, tall + 6))
		if it.kind == "go" and mine: Cut.word(on, p + Vector2(17, 0), words, size_, i * 13. + page.length(), 1., boil + .01 if game.flashes else 0., turn)
		else: on.draw_set_transform(p.round(), turn); Px.write(on, Vector2(17, -5), words, ink if mine else Cut.c("pale"), 2); on.draw_set_transform(Vector2.ZERO)
		match it.kind:
			"slider":
				var f := inverse_lerp(it.from, it.till, it.get.call()); on.draw_set_transform(p.round(), turn); for j in 14: var full := j / 14. < f; var hh := 4. + j * .75; on.draw_rect(Rect2(BAR + 4. + j * 6.6, 6 - hh, 5, hh), (Cut.c("scarf") if mine else Cut.c("gold")) if full else Color(ink if mine else Cut.c("pale"), .25))
				on.draw_set_transform(Vector2.ZERO)
			"cycle":
				var v := str(it.get.call()); var short := v.length() < 9; on.draw_set_transform(p.round(), turn); on.draw_rect(Rect2(BAR + 10., -7, w - BAR - 18., 14), Color(ink if mine else Cut.c("pale"), .16)); Px.write(on, Vector2(BAR + 16., -5 if short else -2), v.left(30), ink if mine else Cut.c("pale"), 2 if short else 1)
				if mine: for q in [[BAR + 7., -4.], [w - 5., 4.]]: on.draw_colored_polygon(PackedVector2Array([Vector2(q[0], -5), Vector2(q[0], 5), Vector2(q[0] + q[1], 0)]), Cut.c("scarf"))
				on.draw_set_transform(Vector2.ZERO)
			"check": Cut.word(on, p + Vector2(w - 42, -w * .02), "On" if it.get.call() else "Off", 2, 3. if it.get.call() else 9.)
			"field":
				var v: String = it.get.call(); on.draw_set_transform(p.round(), turn); on.draw_rect(Rect2(69, -7, w - 77, 14), Cut.c("gold") if mine and typing else Color(ink if mine else Cut.c("pale"), .16)); Px.write(on, Vector2(73, -5), v if v != "" or typing else "-----", ink if mine else Cut.c("pale"), 2)
				if mine and typing and fmod(_t, .5) < .3:   # a block after the last letter, a line before any other; with a controller it lies under the letter that turns
					var c := clampi(_caret, 0, v.length())
					if Hands.pad and c < v.length(): on.draw_rect(Rect2(73 + c * 12, 6, 10, 2), Cut.c("scarf"))
					else: on.draw_rect(Rect2(73 + c * 12, -6, 6, 12) if c == v.length() else Rect2(71 + c * 12, -7, 2, 14), ink if c == v.length() else Cut.c("scarf"))
				on.draw_set_transform(Vector2.ZERO)
	# String, note and stamp
	var line := PackedVector2Array(); for q in _rope: line.append(q[0].round())
	on.draw_polyline(line, ink, 4.); on.draw_polyline(line, Cut.c("scarf"), 2.)
	if at < items.size() and items[at].note != "" and _age > .4: var n: String = items[at].note; var p := Vector2(S.x - 14, S.y - 44); on.draw_colored_polygon(PackedVector2Array([Vector2(p.x - Px.wide(n) - 12, p.y - 4), Vector2(p.x + 20, p.y - 8), Vector2(p.x + 20, p.y + 10), Vector2(p.x - Px.wide(n) - 8, p.y + 10)]), ink); Px.write(on, p, n, Cut.c("gold"), 1, 2)
	if page == "over": _tell_over(on, S)
	if page == "controls":
		var y := 100.
		for q in game.hud.EVERYTHING: Hands.line(on, Vector2(96, y), "{%s}" % q[0], Cut.c("pale"), 2); Px.write(on, Vector2(104, y), q[1], Cut.c("pale"), 1, 0, ink); y += 10.
	if _age > .4 and page != "over": Hands.line(on, Vector2(12, S.y - 32), ("{cross} Letters   {turn} Rub out   {yes} Done" if Hands.pad else "{yes} Done") if typing else "{yes} Choose" + ("" if page == "main" else "   {no} Back"), Cut.c("pale"), 0, ink)
	if _stamp < .5: var z := 1. + maxf(0., 1. - _stamp * 12.) * 2.; on.draw_set_transform(_stamp_at, -.22, Vector2.ONE * z); on.draw_rect(Rect2(-30, -12, 60, 24), Cut.c("scarf"), false, 3.); Px.write(on, Vector2(0, -7), "Going" if items.size() > at and items[at].id in ["leave", "quit"] else "Claim", Cut.c("scarf"), 2, 1); on.draw_set_transform(Vector2.ZERO)
	_scraps.draw(on)
	# The board along the bottom: what the network has to say, or what the station has
	on.draw_colored_polygon(PackedVector2Array([Vector2(-4, S.y - 17), Vector2(S.x + 4, S.y - 24), Vector2(S.x + 4, S.y + 2), Vector2(-4, S.y + 2)]), ink); on.draw_line(Vector2(-4, S.y - 18), Vector2(S.x + 4, S.y - 25), Cut.c("gold"), 2.); var feed := MENU_FEED if Net.notice == "" else Net.notice + "   +++   "; if game.phase != game.MENU: feed = Clues.line(game.round_number) + "   +++   "
	var lw := feed.length() * 6.; var x0 := -fmod(_t * 34., lw)
	while x0 < S.x:
		for i in feed.length(): var gx := x0 + i * 6.; if gx > -6. and gx < S.x and feed[i] != " ": Px.glyph(on, feed[i].to_upper(), Vector2(gx, S.y - 11 - gx * .012), 1, Cut.c("gold") if Net.notice == "" or game.phase != game.MENU else Cut.c("pale"))
		x0 += lw
func _tell_over(on: CanvasItem, S: Vector2) -> void:
	var win: bool = game.won and game.lives > 0; var y := 140.; var lines := Px.fair(Clues.WON if win else Clues.LOST + " You got to round %d." % game.round_number, 40); for l in lines: Px.write(on, Vector2(22, y), l, Cut.c("pale"), 1, 0, Look.ink()); y += 9.
	y += 6.; var best := 0.; for s in game.seats.values(): best = maxf(best, s.dmg)
	for s in game.seats.values(): var row := "%s   %d bags   %d dmg   %d parries   %d falls" % [s.name, s.slain, roundi(s.dmg), s.parries, s.downs]; on.draw_colored_polygon(PackedVector2Array([Vector2(18, y - 3), Vector2(30 + Px.wide(row), y - 5), Vector2(26 + Px.wide(row), y + 8), Vector2(20, y + 9)]), Look.ink()); Px.write(on, Vector2(24, y), row, Cut.c("gold") if s.dmg == best and game.seats.size() > 1 else Cut.c("pale")); y += 14.
