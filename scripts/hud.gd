class_name Hud
extends CanvasLayer
## Everything flat: the menu, what you see in a fight, the evidence board, the pause menu and the results. All of it on a picture 270 high.

var game: Node
var view: Control
var table: PackTable
var file: SkillTable
var open := ""              # which of the two in the yard I'm at: "pack", "file" or neither
var _kept := []             # what I've just found: which, what it was worth, whether it's new, how long ago
var menu: Menu
var talk: Talk
var _told := {}             # conversations had since the game was started
var _falls := 0
var _lives_were := 0
var _bark := []             # who, what, how long ago, letters heard
var _bark_again := 0.
var _wipe: Control
var _zip := 1.
var _was := -1
var quiet := false          # something is being read: nobody talks over it
var _lines := []            # {text, age}
var _pops := []             # numbers over heads: {at, text, kind, big, age}
var _banner := ""
var _under := ""
var _banner_age := 99.
var _clue_age := 99.
var _act_age := 99.
var _hurt := 0.
var _call := ["", "gold", 9.]   # a word for what was just done
var _rays := []
const HINTS := ["{move} Run   {jump} Jump, twice   {dash} Dash", "{hit} Swing, again as the ring closes   {shield} Shield", "{shield} just before a blow: parry", "{plunge} in the air: plunge", "{dash} behind the shield: bash", "{sword} Next sword   {guard} Next shield   {grip} Grip"]
const EVERYTHING := [["move", "Run"], ["look", "Look round"], ["jump", "Jump, and again in the air"], ["dash", "Dash, or bash behind the shield"], ["hit", "Swing. Again on the beat: harder"], ["shield", "Shield. Just in time, it parries"], ["plunge", "Plunge, in the air"], ["sword", "Next sword"], ["guard", "Next shield"], ["grip", "One hand, both, two swords"], ["use", "Shop, knock, pull a lever"], ["read", "Read a sign"], ["talk", "Talk to the others, held down"], ["pause", "Pause"]]
var _air: Control           # over everything: that the host is gone, and who is talking
var _band_age := 99.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	view = Control.new(); view.set_anchors_preset(Control.PRESET_FULL_RECT); view.mouse_filter = Control.MOUSE_FILTER_IGNORE; view.draw.connect(_draw_fight); root.add_child(view)
	table = PackTable.new(); table.game = game; table.set_anchors_preset(Control.PRESET_FULL_RECT); table.visible = false; root.add_child(table)
	file = SkillTable.new(); file.game = game; file.set_anchors_preset(Control.PRESET_FULL_RECT); file.visible = false; root.add_child(file)
	talk = Talk.new(); talk.game = game; root.add_child(talk); talk.done.connect(changed)
	menu = Menu.new(); menu.game = game; root.add_child(menu); _wipe = Control.new(); _wipe.set_anchors_preset(Control.PRESET_FULL_RECT); _wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE; _wipe.draw.connect(func(): Cut.zip(_wipe, _wipe.size, _zip)); root.add_child(_wipe); _air = Control.new(); _air.set_anchors_preset(Control.PRESET_FULL_RECT); _air.mouse_filter = Control.MOUSE_FILTER_IGNORE; _air.draw.connect(_draw_air); root.add_child(_air); Net.voice.typing = func(): return menu.visible and menu.typing
	root.resized.connect(_middle); _middle.call_deferred(); changed()
## The two boards are laid out for 480 by 270, and stand in the middle of anything larger.
func _middle() -> void: for q in [table, file]: q.set_anchors_preset(Control.PRESET_TOP_LEFT); q.size = Vector2(480, 270); q.position = ((view.size - q.size) / 2.).floor().max(Vector2.ZERO)
func _set_kept(k: String, v: Variant) -> void: var f := ConfigFile.new(); f.load(Net.cfg); f.set_value("me", k, v); f.save(Net.cfg)
## Shuts the screen and unzips it on whatever comes next.
func zip() -> void: _zip = 0.; Sfx.play("zip", null, .8)

func packing() -> bool: return table.visible or file.visible or talk.on and game.phase == game.PACK
func talking() -> bool: return talk.on
## Something the big one remarks in the middle of a fight. It doesn't wait for anybody, so it doesn't need a button.
func bark(who: String, text: String, matters := false) -> void:
	if not matters and _bark_again > 0. or talk.on: return
	_bark = [who, text, 0., 0]; _bark_again = 9.
func put_back() -> void: table.put_back()
## Up to one of the two in the yard, or away from them again.
func counter(which: String) -> void:
	if which == open: return
	var was := open; open = which; _bark = []; changed(); zip()
	if which == "file": file.hello()
	if which == "": game.repack(); if was == "file" and not game.arena.evening._things.is_empty(): game.arena.evening.says("loomis", game.arena.evening.greeting("loomis"))
func keep(id: String, got: String, new: bool) -> void: _kept = [id, got, new, 0.]
func changed() -> void:
	if menu == null: return
	var p: int = game.phase; if _was != p: open = ""; _begin_talk(p)
	if talk.on and not game.paused and p != game.MENU: _was = p; table.visible = false; file.visible = false; if menu.page != "": menu.shut()
	if talk.on and not game.paused and p != game.MENU: return
	var want := "main" if p == game.MENU else "over" if p == game.OVER else "pause" if game.paused else ""
	if want != "" and not menu.page in {main = ["main", "candle", "host", "join", "options", "voice", "controls"], pause = ["pause", "options", "voice", "controls", "players"], over = ["over"]}[want]: menu.open(want)
	elif want != "": menu.again()
	elif want == "" and menu.page != "": menu.shut(); zip()
	elif p != _was and p in [game.PACK, game.FIGHT]: zip()
	_was = p
	# Whoever came in the middle of a round packs while they wait.
	table.visible = (p == game.PACK and open == "pack" or p == game.FIGHT and not game.in_fight()); table.sync(); file.visible = p == game.PACK and open == "file"; file.sync()
	if p == game.PACK: game._tune()
## What there is to say as a part of the game begins.
func _begin_talk(p: int) -> void:
	if talk.on and (p != game.OVER): talk.stop()
	if p == game.PACK:
		if game.lives < _lives_were: talk.play(Tale.FALLS[_falls % Tale.FALLS.size()]); _falls += 1
		elif Tale.ROUNDS.has(game.round_number) and not _told.has(game.round_number): _told[game.round_number] = true; talk.play(Tale.ROUNDS[game.round_number] + (Tale.CROWD if game.round_number == 9 and game.seats.size() > 1 else []))
		_lives_were = game.lives
	elif p == game.OVER and game.won and game.lives > 0: talk.play(Tale.ENDING)
	elif p == game.MENU: _lives_were = 0; _told.clear()
## Something else is in the player's hands: every prompt is drawn anew each frame, and the pages with words about buttons are made again.
func swapped() -> void:
	menu.again(); if Hands.pad and table._mouse == Vector2.ZERO: table._mouse = view.size / 2.
func nudged(way: Vector2i, stick: bool) -> void:
	if menu.visible: menu.nudge(way)
	elif table.visible and not talk.on and not stick: table.nudge(way)
	elif file.visible and not talk.on and not stick: file.nudge(way)
## A little loudspeaker, for whoever is talking.
func waves(on: CanvasItem, at: Vector2, col: Color) -> void:
	var p := at.round(); var n := 1 + int(Net.real() * 7.) % 3; on.draw_rect(Rect2(p + Vector2(-1, 0), Vector2(6, 7)), Look.ink()); on.draw_rect(Rect2(p + Vector2(0, 2), Vector2(2, 3)), col); on.draw_rect(Rect2(p + Vector2(2, 1), Vector2(2, 5)), col); for i in n: on.draw_rect(Rect2(p + Vector2(6 + i * 2, 2 - i), Vector2(1, 3 + i * 2)), col)
## How well somebody's news comes in, as three little bars.
func bars(on: CanvasItem, at: Vector2, n: int) -> void:
	var p := at.round(); var col: Color = [c("scarf", 1), c("scarf", 1), c("gold", 2), c("teal", 2)][n]
	on.draw_rect(Rect2(p + Vector2(-1, -1), Vector2(10, 9)), Look.ink())
	for i in 3: var h := 3 + i * 2; on.draw_rect(Rect2(p + Vector2(i * 3, 7 - h), Vector2(2, h)), col if i < n else Color(col, .25))
	if n == 0 and int(Net.real() * 3.) % 2: on.draw_line(p + Vector2(1, 1), p + Vector2(7, 7), col, 1.)
func _draw_air() -> void:
	_draw_coats()
	var S := _air.size; var ink := Look.ink(); var y := S.y * .3; var word := Net.shaky()
	if word != "" and not game.waiting: Px.write(_air, Vector2(S.x / 2., 20), word + (".".repeat(1 + int(Net.real() * 3.) % 3) if word.ends_with("on") else ""), c("gold", 2), 1, 1, ink); bars(_air, Vector2(S.x / 2. - Px.wide(word) / 2. - 16., 20), 0 if word.ends_with("on") else 3)
	if game.waiting:
		var names: Array = game.away.values().filter(func(a): return a.seat.uid in game._expect).map(func(a): return a.seat.name)
		_air.draw_colored_polygon(PackedVector2Array([Vector2(-4, y - 8), Vector2(S.x + 4, y - 14), Vector2(S.x + 4, y + 50), Vector2(-4, y + 56)]), c("scarf", 1)); _air.draw_colored_polygon(PackedVector2Array([Vector2(-4, y - 3), Vector2(S.x + 4, y - 9), Vector2(S.x + 4, y + 45), Vector2(-4, y + 51)]), ink)
		Px.write(_air, Vector2(S.x / 2., y + 3), "The host went quiet" if Net.status.begins_with("Trying") else "The host is gone" if not Net.is_host() else "You're the host now", c("gold", 2), 3, 1); Px.write(_air, Vector2(S.x / 2., y + 24), (Net.status if not Net.is_host() else "Waiting for " + " and ".join(names)) + ".".repeat(1 + int(Net.real() * 3.) % 3), c("pale", 2), 1, 1); Hands.line(_air, Vector2(S.x / 2., y + 37), "Your bag is safe   {pause} Leave", c("pale", 1), 1)
	if (talk.on or menu.visible) and Net.mode != "menu":
		var x := 8.; for s in game.seats.values(): if Net.voice.speaking(s.uid): waves(_air, Vector2(x, 5), c(Look.seat(s.seat), 2)); Px.write(_air, Vector2(x + 14, 6), s.name, c(Look.seat(s.seat), 2), 1, 0, ink); x += 24. + Px.wide(s.name)
func say(text: String) -> void: _lines.append({text = text, age = 0.}); if _lines.size() > 4: _lines.pop_front()
func pop(at: Vector3, text: String, kind: String, big := 1) -> void: _pops.append({at = at, text = text, kind = kind, big = big, age = 0.}); if _pops.size() > 40: _pops.pop_front()
func banner(big: String, small: String) -> void: _banner = big; _under = small; _banner_age = 0.; if game.phase == game.FIGHT: _clue_age = 0.
var _card := 1
var _coats := 9.
## Coats, pushed aside.
func coats() -> void: _coats = 0.
func _draw_coats() -> void:
	if _coats > 1.7: return
	var S := _air.size; var n := 13; for i in n:
		var side := -1. if i < n / 2 else 1.; var come := clampf(_coats * 3.2 - absf(i - n / 2) * .06, 0., 1.); var go := smoothstep(.75, 1.6, _coats + absf(i - n / 2) * .03); var x := S.x * (i + .5) / n + side * (S.x * .62 * go) + sin(_coats * 9. + i) * 5. * (1. - go); var y := -S.y * 1.15 * (1. - come); var w := S.x / n * .78; var k: String = ["coral", "plum", "navy", "teal", "strap", "scarf", "bag"][(i * 3) % 7]
		for q in [[3., Look.ink()], [0., c(k, 1)]]: var o: float = q[0]; _air.draw_colored_polygon(PackedVector2Array([Vector2(x - w * .55 - o, y + 26 - o), Vector2(x - w * .2, y + 12 - o), Vector2(x + w * .2, y + 12 - o), Vector2(x + w * .55 + o, y + 26 - o), Vector2(x + w * .85 + o, y + S.y + 30), Vector2(x - w * .85 - o, y + S.y + 30)]), q[1])
		_air.draw_rect(Rect2(x - 1, y + 20, 3, S.y), c(k, 0)); for b in 4: _air.draw_rect(Rect2(x + 5, y + 60 + b * 46, 4, 4), c("gold", 2))
		_air.draw_line(Vector2(x, y + 12), Vector2(x, y - 30), Look.ink(), 3.)
## What I've picked up, on a card for a moment: what it is, what it was worth, and what's said about it.
func _draw_kept(S: Vector2, ink: Color) -> void:
	_kept[3] += view.get_process_delta_time(); var q: Array = Evening.LOST[_kept[0]]; if _kept[3] > 5.2: _kept = []; return
	var lore := Px.fair(q[2], 40); var w := maxi(Px.wide(q[1]) + Px.wide(_kept[1]) + 26, 12); for l in lore: w = maxi(w, Px.wide(l) + 16)
	var up := 1. - pow(1. - clampf(_kept[3] * 4., 0., 1.), 3.) - smoothstep(4.8, 5.2, _kept[3]); var r := Rect2(roundf((S.x - w) / 2.), roundf(S.y - (0. if game.arena.evening.before(game.me()) == "" else 40.) - 40. * up - lore.size() * 8. * up), w, 24 + lore.size() * 8); Px.panel(view, r, ink, c("gold", 2)); Px.write(view, r.position + Vector2(8, 6), q[1], c("gold", 2)); Px.write(view, r.position + Vector2(w - 8, 6), _kept[1], c("pale", 2), 1, 2)
	for i in lore.size(): Px.lean(view, r.position + Vector2(8, 17 + i * 8), lore[i], c("pale", 1))
	if _kept[2]: Px.panel(view, Rect2(r.position + Vector2(6, -7), Vector2(23, 9)), c("coral", 1), ink); Px.write(view, r.position + Vector2(9, -5), "New", c("pale", 2))
func act_card(n: int) -> void: _card = n; _act_age = 0.; _clue_age = 99.; _banner_age = 99.
func hurt() -> void: _hurt = 1.
func call_out(text: String, kind := "gold") -> void: _call = [text, kind, 0.]
func _process(dt: float) -> void:
	if _zip < 1.: _zip = minf(1., _zip + dt * 2.4); _wipe.queue_redraw()
	_call[2] += dt; _coats += dt; _banner_age += dt; _clue_age += dt; _act_age += dt; _bark_again -= dt; _hear_bark(dt); _hurt = maxf(0., _hurt - dt * 2.5)
	for l in _lines.duplicate(): l.age += dt; if l.age > 4.: _lines.erase(l)
	for l in _pops.duplicate(): l.age += dt; if l.age > .75: _pops.erase(l)
	game.mouse(); view.visible = game.phase != game.MENU and game.phase != game.OVER and not talk.on; view.queue_redraw(); _air.queue_redraw()

func _hear_bark(dt: float) -> void:
	if _bark.is_empty(): return
	_bark[2] += dt; var n := mini(int(_bark[2] * 30.), _bark[1].length()); if n > _bark[3]: _bark[3] = n; if n % 2 and _bark[1][n - 1] != " ": Sfx.play(Talk.VOICE[_bark[0]], null, .7, pow(2., (_bark[1].unicode_at(n - 1) % 7 - 3) / 26.))
	if _bark[2] > 2.6 + _bark[1].length() / 30.: _bark = []
func c(k: String, tone := 1) -> Color: return Look.steady(k, tone) if k in ["coral", "teal", "gold", "bad", "pale", "dark"] else Look.colour(k, tone)
func bar(r: Rect2, f: float, k: String) -> void: view.draw_rect(r.grow(1), Look.ink()); view.draw_rect(r, c("dark", 1)); var w := roundf(r.size.x * clampf(f, 0., 1.)); view.draw_rect(Rect2(r.position, Vector2(w, r.size.y)), c(k, 1)); if r.size.y > 3: view.draw_rect(Rect2(r.position, Vector2(w, 1)), c(k, 2))
func _tags(at: Vector2, f: float, n: int, k: String) -> void:
	for i in n: var on := f * n > i + .02; var p := at + Vector2(i * 11, 0); view.draw_rect(Rect2(p + Vector2(0, 2), Vector2(10, 12)), Look.ink()); view.draw_rect(Rect2(p + Vector2(3, 0), Vector2(4, 3)), Look.ink()); view.draw_rect(Rect2(p + Vector2(1, 3), Vector2(8, 10)), c(k if on else "dark", 1)); view.draw_rect(Rect2(p + Vector2(1, 3), Vector2(8, 3)), c(k if on else "dark", 2)); view.draw_rect(Rect2(p + Vector2(4, 1), Vector2(2, 2)), c("gold", 2 if on else 0))
func _slot(id: String, x: float, low: float, on: bool, ready := 1.) -> float:
	if id == "": return x
	var t := Look.icon(id, 10); var s := t.get_size(); var r := Rect2(x - s.x - 2, low - s.y - 2, s.x + 2, s.y + 2); Px.panel(view, r, c("dark", 1), c("gold", 1) if on else c("dark", 2)); view.draw_texture(t, r.position + Vector2(1, 1), Color.WHITE if ready >= 1. else Color(1, 1, 1, .35)); if ready < 1.: view.draw_rect(Rect2(r.position.x, r.end.y - 2, r.size.x * ready, 2), c("teal", 2))
	return r.position.x - 5
func _say(lines: PackedStringArray, who: String, age: float) -> void:
	var S := view.size; var w := 0; for l in lines: w = maxi(w, Px.wide(l))
	var r := Rect2(roundf((S.x - w - 18) / 2.), 41, w + 18, 9 + lines.size() * 9); Px.panel(view, r, Look.ink(), c("gold", 2)); var n := int(age * 38.); if who != "": Px.panel(view, Rect2(r.position + Vector2(6, -7), Vector2(Px.wide(who) + 8, 9)), c("coral", 1), Look.ink()); Px.write(view, r.position + Vector2(10, -5), who, c("pale", 2))
	for i in lines.size(): Px.write(view, r.position + Vector2(9, 7 + i * 9), lines[i].left(maxi(0, n)), c("pale", 2)); n -= lines[i].length()
func _circle(at: Vector2, r: float, col: Color, wide := 1.) -> void: view.draw_arc(at, r, 0., TAU, 40, col, wide)
## When to press again. A ring closes on another; as they meet, that's the beat.
func _draw_beat(S: Vector2, h: Hero) -> void:
	var m := (S / 2.).floor() + Vector2(.5, .5); var ink := Look.ink(); var b := h.beat(); var k: Dictionary = h.marks; var fresh: bool = k.age < .3
	if game.timing and b >= 0. and h.game.free_to_move():
		var now := h.on_beat(); var gone := h._early; var r := 9. + 21. * maxf(0., 1. - b); _circle(m, 9., ink, 3.); _circle(m, 9., c("gold", 2) if now else c("dark", 2) if gone else c("pale", 2), 2. if now else 1.)
		if not gone and b < 1.: _circle(m, r, ink, 3.); _circle(m, r, c("gold", 2) if now else c("coral", 1), 1.)
	if fresh and game.timing:
		var f: float = k.age / .3
		if k.what in ["time", "parry"]: for i in 8: var a := Vector2.from_angle(i * TAU / 8. + .39); view.draw_line(m + a * (11. + 14. * f), m + a * (15. + 20. * f), ink, 4.); view.draw_line(m + a * (11. + 14. * f), m + a * (15. + 20. * f), c("gold", 2), 2.)
		elif k.what in ["early", "late"]: Px.write(view, m + Vector2(0, 14), k.what, c("dark", 2), 1, 1, ink)
	if h.streak > 1 and h.fin == null: Px.write(view, m + Vector2(17, -14 - (2 if fresh and k.what == "time" and k.age < .08 else 0)), "x%d" % h.streak, c("gold", 2), 2, 0, ink)
	var film: float = game.film(); if film > 0. and game._film.bars: var deep := roundf(24. * film); view.draw_rect(Rect2(0, 0, S.x, deep), ink); view.draw_rect(Rect2(0, S.y - deep, S.x, deep), ink); view.draw_rect(Rect2(0, deep, S.x, 1), c("gold", 2)); view.draw_rect(Rect2(0, S.y - 1 - deep, S.x, 1), c("gold", 2))
	if _call[2] < .85: Px.write(view, m + Vector2(0, -47), _call[0], c(_call[1], 2 if _call[1] != "teal" else 1), 3 if _call[2] < .06 else 2, 1, ink)
## How near its clasps are to bursting, from the middle outwards.
func _strain(at: Vector2, w: float, f: float) -> void:
	if f <= .02: return
	var n := roundf(w * clampf(f, 0., 1.) / 2.); view.draw_rect(Rect2(at - Vector2(w / 2. + 1, 1), Vector2(w + 2, 4)), Look.ink()); view.draw_rect(Rect2(at - Vector2(n, 0), Vector2(n * 2., 2)), c("gold", 2) if f < .7 or fmod(Net.clock(), .16) < .08 else c("coral", 1)); view.draw_rect(Rect2(at - Vector2(0, 1), Vector2(1, 4)), c("pale", 2))
func _draw_fight() -> void:
	var S := view.size; var h: Hero = game.me(); var ink := Look.ink()
	if game._flash_for > 0.:   # ink running in from the edges for the blink of a parry
		if _rays.is_empty(): for i in 54: _rays.append([randf() * TAU, randf_range(.3, .5), randf_range(.02, .06)])
		var m: Vector2 = S / 2.; for r in _rays: var a := Vector2.from_angle(r[0]); var b := a.orthogonal(); view.draw_colored_polygon(PackedVector2Array([m + a * S.x * r[1], m + a * S.x * .75 + b * S.x * r[2], m + a * S.x * .75 - b * S.x * r[2]]), ink)
		Px.write(view, Vector2(S.x / 2. + 3, 41), "CLANG", c("tank", 1), 6, 1, ink); Px.write(view, Vector2(S.x / 2., 38), "CLANG", Color("ff2c84"), 6, 1, Color.WHITE)
	else: _rays.clear()
	if packing(): return
	var plays: bool = game.arena.deacon.playing >= 0
	if game.arena.deacon.full():   # the big machine has the whole picture, but for whoever needs you
		game.arena.deacon.paint(view, self, h); var n_ := 0; for o in game.heroes.values(): if o != h and o.down: Px.write(view, Vector2(S.x / 2., 4 + n_ * 9), "%s is down" % o.title, c("bad", 1), 1, 1, ink); n_ += 1
		return
	game.arena.train.paint(view, self, h); game.arena.wood.paint(view, self, h); game.arena.shrine.paint(view, self, h); game.arena.town.paint(view, self, h); game.arena.thursday.paint(view, self, h); game.arena.line.paint(view, self, h); game.arena.deacon.paint(view, self, h); game.arena.evening.paint(view, self, h); quiet = false; game.arena.signs.paint(view, self, h)
	if _hurt > 0.: for i in 4: view.draw_rect(Rect2(Vector2.ZERO, S).grow(-1 - i * 3), Color(c("coral", 1), 1. if _hurt > i * .25 else 0.), false, 2)
	for l in _pops: if not game.camera.is_position_behind(l.at): var p: Vector2 = game.camera.unproject_position(l.at + Vector3.UP * l.age * 1.1); var a: PackedStringArray = l.kind.split(":"); Px.write(view, p, l.text, c(a[0], int(a[1]) if a.size() > 1 else 1), l.big + (1 if l.age < .07 else 0), 1, ink)
	var spar: bool = (game.sparring() or game.phase == game.PACK and h != null and not packing() and h.hp < h.top_hp - .5) and game.arena.evening.before(h) == ""
	if h and (game.phase in [game.FIGHT, game.PAY] or spar) and not h.stats.is_empty():
		if not h.driving(): _draw_beat(S, h)
		for q in game.monsters.values():
			if q.boss() or q.strain <= 0. or q.position.distance_to(h.position) > 14.: continue
			var o: Vector3 = q.position + Vector3.UP * (q.k.h + .35); if not game.camera.is_position_behind(o): _strain(game.camera.unproject_position(o).round(), 22., q.strain / q.toughness())
		if not plays: view.draw_rect(Rect2((S / 2.).floor() - Vector2(1, 1), Vector2(3, 3)), ink); view.draw_rect(Rect2((S / 2.).floor(), Vector2(1, 1)), Color.WHITE)
		var up_ := 24. if spar else 0.; _tags(Vector2(7, 6 + up_), h.hp / h.top_hp, 8, "coral"); Px.write(view, Vector2(99, 12 + up_), "%d" % ceili(maxf(0., h.hp)), c("pale", 2), 1, 0, ink); bar(Rect2(8, 23 + up_, 86, 3), h.stamina / 100., "teal" if h._tired <= 0. or h.stamina > 25. else "bad"); bar(Rect2(98, 23 + up_, 12, 3), h.dash_ready(), "gold")
		if Net.voice.live: waves(view, Vector2(122, 11), c("gold", 2))
		var x := S.x - 8
		if not plays: for i in range(h.stats.swords.size() - 1, -1, -1): x = _slot(h.stats.swords[i].id, x, S.y - 8, i == h.held or i == h.other())
		x -= 4; if not plays: for i in range(h.stats.shields.size() - 1, -1, -1): x = _slot(h.stats.shields[i].id, x, S.y - 8, i == h.guard_held and h.grip == "shield", 1. if i == h.guard_held and h.grip == "shield" else h.spare_ready(i))
		if h.grips().size() > 1 and not h.driving() and not plays: Hands.line(view, Vector2(S.x - 8, S.y - (56 if h.stats.swords.size() < 2 and h.stats.shields.size() < 2 else 69)), "{grip} " + Moves.NAMES[h.grip], c("pale", 2), 2, ink)
		if _clue_age > 4. and not h.driving() and not plays: Hands.line(view, Vector2(S.x - 8, S.y - 56), ("{guard} Shield   " if h.stats.shields.size() > 1 else "") + ("{sword} Sword" if h.stats.swords.size() > 1 else ""), c("pale", 2), 2, ink)
		var boss: Monster = game.boss()
		if not spar: Px.write(view, Vector2(S.x / 2., 7), "Round %d" % game.round_number, c("gold", 2), 2, 1, ink); bar(Rect2(roundf(S.x / 2.) - 45, 22, 90, 3), float(game.left) / maxf(1., game.total), "gold")
		if game.wood:   # one of them, or two
			var up := 0; for q in game.monsters.values():
				if not q.boss(): continue
				var at := Vector2(9, S.y - 13 - up * 24); Px.write(view, at - Vector2(1, 12), Clues.WHO.get(q.kind, ""), c("pale", 2), 1, 0, ink); bar(Rect2(at, Vector2(180 if q.kind == "lion" else 120, 4)), q.hp / q.top_hp, "bad"); _strain(at + Vector2(90 if q.kind == "lion" else 60, 6), 180. if q.kind == "lion" else 120., q.strain / q.toughness()); up += 1
		elif boss: Px.write(view, Vector2(8, S.y - 28), Clues.NAMES[game.act], c("pale", 2), 2, 0, ink); bar(Rect2(9, S.y - 13, 180, 5), boss.hp / boss.top_hp, "bad"); _strain(Vector2(99, S.y - 6), 180., boss.strain / boss.toughness())
		if boss and game.last_fight(): for i in 3: view.draw_rect(Rect2(194 + i * 8, S.y - 14, 7, 7), ink); view.draw_rect(Rect2(195 + i * 8, S.y - 13, 5, 5), c("bad" if i >= game.act - 1 else "dark", 1))
		if not spar: Px.write(view, Vector2(S.x - 8, 8), "%dG" % game.pack.gold, c("gold", 2), 2, 2, ink); for i in game.LIVES: view.draw_rect(Rect2(S.x - 17 - i * 12, 22, 10, 6), ink); view.draw_rect(Rect2(S.x - 16 - i * 12, 23, 8, 4), c("coral" if i < game.lives else "dark", 1)); view.draw_rect(Rect2(S.x - 14 - i * 12, 24, 1, 2), ink)
		var y := 36. + up_
		for o in game.heroes.values():
			if o == h or not game.seats.has(o.peer) or not game.seats[o.peer].playing: continue
			Px.write(view, Vector2(8, y), o.title, c(Look.seat(o.seat), 2), 1, 0, ink); if Net.voice.speaking(game.seats[o.peer].uid): waves(view, Vector2(12 + Px.wide(o.title) + 14, y - 1), c(Look.seat(o.seat), 2))
			if Net.mode in ["host", "client"]: bars(view, Vector2(12 + Px.wide(o.title), y), Net.bars(o.line))
			bar(Rect2(9, y + 9, 60, 3), o.hp / maxf(1., o.top_hp), Look.seat(o.seat)); if o.down: Px.write(view, Vector2(74, y + 7), "Down", c("bad", 1), 1, 0, ink)
			y += 19.; var p: Vector3 = o.global_position + Vector3.UP * 2.1
			if game.camera.is_position_behind(p): continue
			var q: Vector2 = game.camera.unproject_position(p); Px.write(view, q, o.title if not o.down else "Get them up", c(Look.seat(o.seat), 2) if not o.down else c("gold", 2), 1, 1, ink); if Net.voice.speaking(game.seats[o.peer].uid): waves(view, q + Vector2(-5, -10), c(Look.seat(o.seat), 2))
			if game.reviving(o.peer) > 0.: bar(Rect2(q + Vector2(-20, 9), Vector2(40, 3)), game.reviving(o.peer), "gold")
		if h.down: Px.write(view, Vector2(S.x / 2., S.y * .36), "You're down", c("bad", 1), 3, 1, ink); if game.reviving(h.peer) > 0.: bar(Rect2(S.x / 2. - 40, S.y * .36 + 24, 80, 4), game.reviving(h.peer), "gold")
	var t := Clues.line(game.round_number); var who := "It" if game.round_number == 5 else "Clue %d" % game.round_number
	if not quiet and not _bark.is_empty() and game.phase in [game.FIGHT, game.PACK]: _say(Px.fair(_bark[1], 44), Clues.WHO.get(_bark[0], Clues.NAMES[game.act]), _bark[2] * 30. / 38.)
	if game.phase == game.FIGHT and _act_age < 2.6: Px.write(view, Vector2(S.x / 2., S.y * .36), Clues.NAMES[game.act] if not game.wood else "The Lion" if _card < 2 else "Heads and Tails", c("gold", 2), 4, 1, ink)
	if game.phase == game.FIGHT and _bark.is_empty() and _clue_age < 2.5 + t.length() / 20. and _clue_age > .8: _say(Px.fair(t, 44), who, _clue_age - .8)
	elif game.phase == game.FIGHT and game.round_number == 1 and _clue_age < 26.: var k := HINTS + (["{talk} Hold to talk"] if Net.voice.there() and Net.voice.how == Voice.HOLD else []); for i in k.size(): Hands.line(view, Vector2(8, S.y - 6 - (k.size() - i) * 13), k[i], c("pale", 2), 0, ink)
	if _banner_age < 2.6: Px.write(view, Vector2(S.x / 2., S.y * .3), _banner, c("gold", 2), 5 if _banner_age < .08 else 4, 1, ink); if _banner_age > .15: Px.write(view, Vector2(S.x / 2., S.y * .3 + 31), _under, c("pale", 2), 1, 1, ink)
	if not _kept.is_empty(): _draw_kept(S, ink)
	var j := 0; for l in _lines if not quiet else []: Px.write(view, Vector2(S.x / 2., 84 + j * 10), l.text, c("pale", 2), 1, 1, ink); j += 1
