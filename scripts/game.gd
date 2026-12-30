extends Node3D
## The referee. The host runs the rounds and the luggage and tells everybody; each player runs their own traveller, pack and purse and tells the host.
## Messages from a guest go to the host, and the host passes on what the others need.

enum {MENU, PACK, FIGHT, PAY, OVER}
const LAST_ROUND := 10
const LIVES := 3
const MOST := 34            # monsters at once, so that a snapshot of them fits in one packet

var phase := MENU
var round_number := 1
var lives := LIVES
var won := false
var ends := 0.              # when this phase is over, by the host's clock; 0 for no limit
var heroes := {}            # peer -> Hero
var seats := {}             # peer -> {uid, name, seat, ready, kit, playing, dmg, slain, parries, downs}
var away := {}              # uid -> {seat, hero, until}: whoever has dropped out, on the host, in case they come back
var waiting := false        # the host is gone and everything stands still until there is one
var monsters := {}          # id -> Monster
var shots := {}             # id -> Shot
var waves := []             # rings running along the ground: {from, at, speed, far, dmg, done, node}
var coins := []
var left := 0               # monsters still to come or still up
var total := 1
var pack: Pack
var luck := RandomNumberGenerator.new()
var arena: Arena
var hud: Hud
var camera: Camera3D
var yaw := .6
var pitch := -.3
var sensitivity := 1.
var turning := 1.            # the same for the right stick
var paused := false
var rumbles := true          # whether the train is felt: in the picture, and in a controller
var shaking := 1.            # how much the camera shakes
var films := true           # whether the camera goes round for the end of a string
var _film := {}
var _bowed := 0.             # how far the camera has come up behind whoever kneels
var timing := true           # whether the ring shows when to press again
var flashes := true          # whether a parry may change all the colours for a moment
var dither_far := .6          # how much weaker they are on what is near
var dots := false            # whether the dots of the shading stay on things, or lie on the screen
var dither := .7             # how strong the ones on the screen are
var _flash_for := 0.
var _stop := 0.             # how much longer this copy holds its breath after a blow
var _drawing := false       # whether the drawing of an impact is up, and for how long it has been
var _drawn_for := 0.
var _impact_again := 0.
var _flash_again := 0.
var act := 1                # of the last fight: the Wardrobe, the fitting, your coat
var worn := 0               # the coat it has on in the second
var _next_act := 0.         # when the next act's figure steps out, on the host
var _stage := Vector3.ZERO
var _act_soonest := 0.
var _listening := []         # who hasn't finished with what it has to say between the acts
var _snow: CPUParticles3D
var wood := false            # this fight is on the other side of the small wardrobe
var wood_done := false       # and has been won, so that it's only a wardrobe now
var frosts := []             # ice about to come up out of the ground: {at, t, r, dmg, done, node, up}
var _split_at := 0.          # when the lion is two, and where
var earned := {}            # what the last round paid, for the banner
var candle := {}             # what the last one keeps: {run, round, act, wood_done, left, slot}, and nothing while none burns
var candles: int = Shrine.CANDLES   # still to be lit
var run := 0                 # this game's own number, so that everybody knows whether what they have kept belongs to it
var resume := {}             # what to go on from, chosen on the menu

var _next_id := 1
var _queue := []            # what is still to come in this round: {at, kind}
var _began := 0.
var _tick := 0
var _shake := 0.
var _attacks := []
var _later := []
var _reviving := {}
var _tag_at := 0.
var _snap_t := 0.
var _spectate := 0
var _expect := []           # who the new host is waiting for
var _expect_until := 0.
var _to_come := 0           # how much of the queue is left, as the host last said
var _pending_act := false
var _paid := ""             # the round that has been paid for, so that no round pays twice
var _want_ready := 0        # what was said about being ready while there was nobody to hear it

func _ready() -> void:
	luck.randomize(); if Net.args.has("seed"): luck.seed = int(Net.args.seed); seed(int(Net.args.seed))
	var kept := ConfigFile.new(); if kept.load(Net.cfg) == OK: sensitivity = kept.get_value("me", "mouse", 1.); turning = kept.get_value("me", "stick", 1.); flashes = kept.get_value("me", "flashes", true); rumbles = kept.get_value("me", "rumbles", true); Hands.shaking = rumbles; timing = kept.get_value("me", "timing", true); films = kept.get_value("me", "films", true); dots = kept.get_value("me", "dots", false); dither = kept.get_value("me", "dither", dither); dither_far = kept.get_value("me", "dither_far", dither_far); shaking = kept.get_value("me", "shaking", shaking)
	Display.start(get_window()); Look.setup(); Look.stick(dots); Look.dither(dither, dither_far); add_child(Studio.new()); arena = Arena.new(); add_child(arena)
	camera = Camera3D.new(); camera.fov = 62; camera.far = 400; camera.cull_mask = 0xFFFFF & ~Doors.HIDE; camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(camera); camera.make_current(); _light()
	hud = Hud.new(); hud.game = self; add_child(hud)
	Net.opened.connect(_opened); Net.closed.connect(func(_w): _close()); Net.lost.connect(_lost); Net.moved.connect(_moved); Net.goodbye = func(): _farewell.rpc()
	var hands := Hands.new(); add_child(hands); hands.swapped.connect(hud.swapped); hands.nudged.connect(hud.nudged)   # after everything else that listens to input
	multiplayer.peer_disconnected.connect(_gone); Sfx.tune("tune_menu")
	var a := Net.args
	if a.has("solo"): Net.solo.call_deferred()
	elif a.has("host"): resume = Shrine.read_back() if a.has("goon") else {}; Net.host.call_deferred()
	elif a.has("join"): Net.join.call_deferred(a.join)
func _light() -> void:
	# Red light is the sun and green light the lamps. Nobody sees them so: the last shader reads how much there is of each and picks from the palette.
	var sun := DirectionalLight3D.new(); sun.look_at_from_position(Vector3(-.62, .66, .42), Vector3.ZERO); sun.light_color = Color(1, 0, 0); sun.light_energy = .95; sun.shadow_enabled = true; sun.shadow_blur = 0.; sun.directional_shadow_max_distance = 70; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; add_child(sun)
	var w := WorldEnvironment.new(); var e := Environment.new(); w.environment = e; e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(1, 0, 0); e.ambient_light_energy = .16; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; add_child(w)
	var q := MeshInstance3D.new(); q.mesh = QuadMesh.new(); q.material_override = Look.picture; q.extra_cull_margin = 16384.; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.position.z = -1.; camera.add_child(q)
## The colours of now: the round's own, or for the blink of a parry the ones where everything is pink and white.
func recolour() -> void: Look.use("D" if _flash_for > 0. else "A" if phase == MENU or phase == OVER or hud.packing() else "W" if arena.wood.here else "J" if Deacon.wears() else "T" if Thursday.wears() else "N" if phase == PACK else "E" if act == 3 else ["C", "B", "A"][worn] if act == 2 else Clues.scheme(round_number))
## The last round of the ten has three acts, and so has every tenth after it.
func last_fight() -> bool: return round_number % 10 == 0
func _set_act(n: int) -> void:
	act = n; worn = 0
	if _snow: _snow.queue_free(); _snow = null
	if n == 3:   # tags, coming down like snow
		_snow = CPUParticles3D.new(); _snow.mesh = QuadMesh.new(); _snow.material_override = Fx._form(0); _snow.amount = 90; _snow.lifetime = 7.; _snow.preprocess = 5.; _snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; _snow.emission_box_extents = Vector3(24, 1, 24); _snow.position = Vector3(0, 13, 0); _snow.direction = Vector3(.4, -1, .1); _snow.spread = 14.; _snow.gravity = Vector3.ZERO; _snow.initial_velocity_min = 1.5; _snow.initial_velocity_max = 2.6; _snow.angle_max = 180.; _snow.angular_velocity_min = -70.; _snow.angular_velocity_max = 70.; _snow.scale_amount_min = .16; _snow.scale_amount_max = .3; _snow.color = Color("fffaf0").srgb_to_linear(); _snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_snow)
func _tune() -> void: Sfx.tune("tune_menu" if phase in [MENU, OVER] else "tune_pack" if phase == PAY or hud.open != "" else "tune_evening" if phase == PACK and not Deacon.wears() and arena.thursday.mood <= .5 else "tune_wood" if wood else "tune_roo" if arena.deacon.playing >= 0 and Deacon.D.cabs[arena.deacon.playing].id == "roo" else "" if Deacon.wears() and act == 1 and Loft.inside(me().position) else "tune_upper" if Deacon.wears() and act == 1 and Upper.inside(me().position) else "tune_jubilee" if Deacon.wears() and act == 1 else "tune_thursday" if act == 1 and arena.thursday.mood > .5 or phase == PACK or Town.turn(round_number) == 2 else "tune_town" if Town.turn(round_number) else ["tune_fight", "tune_fitting", "tune_coat"][act - 1])
## One act ends and the next begins: a moment to breathe, everybody up again, and somebody new steps out where the last one fell.
@rpc("authority", "call_local", "reliable")
func _new_act(n: int, at: Vector3) -> void:
	if phase != FIGHT: return
	_pending_act = true; _set_act(n); _stage = at; for s in shots.values(): s.queue_free()
	for w in waves: w.node.queue_free()
	shots.clear(); waves.clear(); _later.clear(); Sfx.tune(""); Sfx.play("roar" if n == 2 else "down", at); shake(.6); Fx.ring(self, at + Vector3.UP * .3, 9., "pale", .7); Fx.burst(self, at + Vector3.UP * 2., "wood", 22, 11., .5); Fx.burst(self, at + Vector3.UP * 2., "pale:2", 14, 8., .4); Fx.sparks(self, at + Vector3.UP * 2., Vector3.UP, "gold:2", 20, 18., .4, 100.); Fx.skirt(self, at, 16, 9., .6); impact(at + Vector3.UP * 2., 2)
	var h := me(); if h and in_fight() and not h.down: h.heal(h.top_hp * .4)
	h = me(); if h: h.move = Vector2.ZERO; h.block_down = false
	hud._bark = []; get_tree().create_timer(1.1).timeout.connect(func(): if phase == FIGHT and act == n and in_fight(): hud.talk.play(Tale.ACTS[n], _listened.bind(n)))
## The next act waits until everybody has heard it out, or given up on it.
func _listened(n: int) -> void:
	if Net.mode == "menu": return
	if Net.is_host(): _heard_out(1, n)
	elif Net.mode == "client": _heard.rpc_id(1, n)
@rpc("any_peer", "call_remote", "reliable")
func _heard(n: int) -> void: if Net.is_host(): _heard_out(multiplayer.get_remote_sender_id(), n)
func _heard_out(p: int, n: int) -> void:
	if n != act: return
	_listening.erase(p); if _next_act > 0. and _listening.is_empty(): _next_act = maxf(Net.now() + .7, _act_soonest)
@rpc("authority", "call_local", "reliable")
func _dressed(i: int, n: int) -> void:
	worn = n; var m: Monster = monsters.get(i)
	if m: m.dress(n); Fx.burst(self, m.chest(), ["teal", "coral", "gold"][n], 16, 8., .45); Fx.ring(self, m.position + Vector3.UP * .3, 5., "pale", .35); Sfx.play("dash", m.position, 1., .6); Sfx.play("creak", m.position)
	hud.say(["The porter's coat: it charges", "The conductor's coat: jump the whistle", "The traveller's coat: parry the umbrella"][n])
func dress(m: Monster, n: int) -> void: _dressed.rpc(m.id, n)
func boss() -> Monster:
	for m in monsters.values(): if m.boss(): return m
	return null

func stopped() -> bool: return _stop > 0.
## A blow that ought to be felt. 1 holds everything still for a moment; 2 also shows it as a drawing in ink, round the blow, which then dissolves: never more often than every
## second and a quarter, and not at all if the player doesn't want the picture to flash.
func impact(at: Vector3, power: int) -> void:
	_stop = maxf(_stop, .05 if power == 1 else .1); Studio.it.hurry()
	if power < 2 or not flashes or Net.clock() < _impact_again or _flash_for > 0. or camera.is_position_behind(at): return
	_impact_again = Net.clock() + 1.25; _drawing = true; _drawn_for = 0.; Look.impact(1., camera.unproject_position(at)); Sfx.play("impact", null, .9)
func _draw_impact(dt: float) -> void:
	_stop = maxf(0., _stop - dt)
	if not _drawing: return
	_drawn_for += dt; var much := 1. - smoothstep(.05, .2, _drawn_for); _drawing = much > 0.; Look.impact(much)
func clang() -> void:
	_stop = maxf(_stop, .07)
	if flashes and Net.clock() > _flash_again: _flash_for = .16; _flash_again = Net.clock() + .9; recolour()

## The camera goes round to the side and nearer while a string is ended, since it's worth seeing. How far round, how long, and whether there are bars above and below.
func cinema(round_: float, long: float, bars := false, goal := -1) -> void:
	if not films: return
	_film = {round = round_, long = long, t = 0., bars = bars, goal = goal, side = 1. if angle_difference(yaw, me().yaw if me() else yaw) <= 0. else -1.}; film_from([round_, .5])
## The first of these ways round, on either side, that has room for a camera and shows whoever does it and who it's done to; or else the best there is, all the way round.
func film_from(rounds: Array) -> void:
	var h := me(); if h == null or _film.is_empty(): return
	var most := 0.; var pick := [_film.round, _film.side]; var from := h.position + Vector3.UP * 1.05; var space := get_world_3d().direct_space_state
	for r in rounds + [.9, 1.3, .35, 1.7, 2.1, 2.5, 2.9]:
		for s in [_film.side, -_film.side]:
			var q := PhysicsShapeQueryParameters3D.new(); q.shape = SphereShape3D.new(); q.shape.radius = .55; q.transform = Transform3D(Basis(), from); q.motion = Basis(Vector3.UP, h.yaw + r * s) * Basis(Vector3.RIGHT, -.1) * Vector3(.2, .1, 5.); q.collision_mask = 5
			var room: float = space.cast_motion(q)[0]; var much := room + (1. if room > .5 and film_shows(from + q.motion * room, h.yaw + r * s) else 0.); if much > most + .02: most = much; pick = [r, s]
			if most > 1.85: _film.round = pick[0]; _film.side = pick[1]; return
	_film.round = pick[0]; _film.side = pick[1]
## Whether from there, turned that way, both can be seen.
func film_shows(eye: Vector3, turned: float) -> bool:
	var h := me(); var seen := [[h.position + Vector3.UP * 1.05, .3]]; var m: Monster = monsters.get(_film.get("goal", -1)); if m and m.alive() and m.position.distance_to(h.position) < 6.: seen.append([m.chest(), m.k.r + .45])
	for q in seen:
		var d: Vector3 = q[0] - eye; if Vector2(d.x, d.z).normalized().dot(Vector2(-sin(turned), -cos(turned))) < .76: return false
		if d.length() > q[1] + .2 and not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, q[0] - d.normalized() * q[1], 5)).is_empty(): return false
	return true
## How much of that there is just now.
func film() -> float: return smoothstep(0., .16, _film.t) * (1. - smoothstep(_film.long - .22, _film.long, _film.t)) if _film else 0.
func me() -> Hero: return heroes.get(Net.id())
func fighting() -> bool: return phase == FIGHT
## Near the dummy, of an evening: blows land and hurt as they would in a round.
func sparring() -> bool: var h := me(); return phase == PACK and h != null and not hud.packing() and is_instance_valid(arena.evening.dummy) and h.position.distance_to(arena.evening.dummy.position) < 7.5
func live() -> bool: return phase == FIGHT or sparring()
## Beaten between the rounds: up again at once by the shops, and nothing lost but face.
func flattened() -> void:
	var h := me(); Fx.papers(self, h.position + Vector3.UP, Vector3.UP * 5., 9, 5, "coral:2", 1.4); Fx.burst(self, h.position + Vector3.UP * .8, "pale:2", 16, 7., .3, 1., 1); Sfx.play("down", h.position); if h.fin: h.fin.end(); h.fin = null
	arena.deacon.leave(); h.whisk(_place(h.seat), Evening.towards()); pitch = -.12; h.hp = h.top_hp; h.stamina = 100.; h._stagger = 0.; h._knock = Vector3.ZERO; hud._hurt = 0.; Fx.ring(self, h.position + Vector3.UP * .1, 2.5, "gold:2", .5); Sfx.play("rise"); arena.evening.mock(seats[Net.id()].name if seats.has(Net.id()) else "you"); did("flat", 0, 0)
func free_to_move() -> bool: return not waiting and not paused and phase in [PACK, FIGHT, PAY] and not hud.packing() and not hud.talking()
func in_fight() -> bool: return seats.has(Net.id()) and seats[Net.id()].playing
func living() -> int: return monsters.size()

# Coming and going ---------------------------------------------------------------------------

func _opened() -> void:
	pack = Pack.new(); pack.roll(1, luck); seats.clear(); away.clear(); _paid = ""
	arena.train.reset()
	candle = {}; candles = Shrine.CANDLES; _mine = {}
	if Net.is_host(): lives = LIVES; round_number = 1; act = 1; run = randi(); if not resume.is_empty(): _from_file()
	resume = {}; if Net.is_host(): _seat(1, Net.player, Net.uid); _phase(PACK)
	else: _hello.rpc_id(1, Net.player, Net.BUCKET, Net.uid, false)
	if Net.copied and Net.mode == "host": hud.say("Code %s is copied. Send it to a friend" % Net.code)
func _close() -> void:
	for h in heroes.values(): h.queue_free()
	for a in away.values(): if a.hero != null and is_instance_valid(a.hero): a.hero.queue_free()
	waiting = false; away.clear(); _expect.clear(); heroes.clear(); seats.clear(); _clear(); phase = MENU; arena.train.reset(); paused = false; get_tree().paused = false; Net.hold(false); Sfx.hold(false); hud.changed(); Sfx.tune("tune_menu")
@rpc("any_peer", "call_remote", "reliable")
func _hello(who: String, version: String, says: String, back: bool) -> void:
	if not Net.is_host(): return
	var p := multiplayer.get_remote_sender_id(); var who_is := Net.sure_of(p, says)
	for q in seats.keys(): if seats[q].uid == who_is and q != p and q != 1: _gone(q)   # the line broke, and they're back before anybody noticed
	var no := "That is another version of the game" if version != Net.BUCKET else "The host doesn't want you back" if Net.banned.has(who_is) else "That game is full" if seats.size() + _expect.size() >= Net.SEATS and not away.has(who_is) else ""
	if no != "" or seats.has(p) or seats.values().any(func(s): return s.uid == who_is): _refused.rpc_id(p, no); get_tree().create_timer(.4).timeout.connect(func(): if p in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(p)); return
	var here := []; if phase != PACK: for m in monsters.values(): here.append_array([m.id, m.kind, m.position, m.level, m.top_hp])
	if away.has(who_is):   # the same place, the same tally; and the same bag, if they still have it
		var a: Dictionary = away[who_is]; away.erase(who_is); _expect.erase(who_is); seats[p] = a.seat; if not back: seats[p].playing = phase != FIGHT; seats[p].ready = false
		if a.hero != null and is_instance_valid(a.hero): heroes[p] = a.hero; a.hero.peer = p; a.hero._said.clear()
		_tell_seats(); hud.say("%s is back" % seats[p].name)
	else: _seat(p, who.strip_edges().left(16), who_is)
	if back: _welcome_back.rpc_id(p, {phase = phase, round = round_number, lives = lives, ends = ends, total = total, act = act, worn = worn, won = won, wood = wood, wood_done = wood_done, wardrobe = arena.wood.open, candle = candle, candles = candles, run = run, split = _split_at, stage = _stage, queue = _queue, began = _began, monsters = here, waiting = waiting}); _line.rpc_id(p, arena.train.all()); return
	_welcome.rpc_id(p, phase, round_number, lives, ends, total, act, worn); _candle_is.rpc_id(p, candle, candles, run); _came_in.rpc_id(p, here); _planned.rpc_id(p, _queue, _began); _line.rpc_id(p, arena.train.all())
@rpc("authority", "call_remote", "reliable")
func _refused(why: String) -> void: Net.leave(why if why != "" else "The host didn't let you in")
func _seat(p: int, who: String, who_is: String) -> void:
	var used := seats.values().map(func(s): return s.seat) + away.values().filter(func(a): return a.until > Net.real()).map(func(a): return a.seat.seat); var n := 0
	while n in used and n < Net.SEATS - 1: n += 1
	if n in seats.values().map(func(s): return s.seat): n = 0; while n in seats.values().map(func(s): return s.seat): n += 1
	seats[p] = {uid = who_is, name = who, seat = n, ready = false, kit = {swords = [""], shields = [], skill = {}}, playing = phase != FIGHT, dmg = 0., slain = 0, parries = 0, downs = 0}
	_tell_seats()
func _gone(p: int) -> void:
	if not Net.is_host() or Net._going or not seats.has(p): return
	var u: String = seats[p].uid; if not Net.banned.has(u): away[u] = {seat = seats[p], hero = null, until = Net.real() + 120.}
	hud.say("%s has left" % seats[p].name); seats.erase(p); _tell_seats(); _check_ready(); _heard_out(p, act)
func _tell_seats() -> void: _seats.rpc(seats)

# When the host is gone ---------------------------------------------------------------------------------
# Everything stands still, bags and all, while Net finds who goes on. Whoever takes over has what they need already: the luggage from the last snapshot, the rest of the round
# from _planned, and everybody's tally. The others come back with their own packs and purses.

@rpc("authority", "call_remote", "reliable")
func _farewell() -> void: Net.gone(true)
func _lost() -> void:
	waiting = true; Sfx.hold(true); Sfx.play("ring", null, .5); var h := me(); if h: h.move = Vector2.ZERO; h.block_down = false; h.velocity = Vector3.ZERO
	for s in shots.values(): s.queue_free()
	shots.clear(); hud.changed()
func _moved() -> void:
	if Net.is_host(): _take_over()
	else: _renumber(Net.was_id, Net.id()); _hello.rpc_id(1, Net.player, Net.BUCKET, Net.uid, true)
## This copy has another number now, and number one is somebody else.
func _renumber(from: int, to: int) -> void:
	if heroes.has(1) and from != 1: heroes[1].queue_free(); heroes.erase(1)
	if from != 1: seats.erase(1)
	if from == to: return
	for d in [heroes, seats]: if d.has(from): var x: Variant = d[from]; d.erase(from); d[to] = x
	if heroes.has(to): heroes[to].peer = to
func _take_over() -> void:
	var mine := Net.was_id; _expect.clear(); _expect_until = Net.real() + (15. if Net.here else Net.PATIENCE + 8.); away.clear()
	for p in seats.keys():
		if p == mine: continue
		away[seats[p].uid] = {seat = seats[p], hero = heroes.get(p) if p != 1 else null, until = Net.real() + 120.}
		if p != 1: _expect.append(seats[p].uid); heroes.erase(p); seats.erase(p)
	Train.driver = 0; Train.notch = 3; _renumber(mine, 1); _reviving.clear(); _listening.clear(); _attacks.clear()
	while _queue.size() > _to_come: _queue.pop_front()
	for m in monsters.values(): m.adopt()
	_began += clampf(Net.now() - _snap_t, 0., 15.)   # as if it had stopped the moment the old host was last heard, or everything due since then would come at once
	_next_id += 200; _tag_at = Net.now() + 12.; _next_act = Net.now() + 5. if phase == FIGHT and _pending_act else 0.; _act_soonest = 0.
	print("NET going on with round %d, phase %d, %d bags here and %d to come" % [round_number, phase, monsters.size(), _queue.size()]); _tell_seats(); Net.news(round_number, phase == FIGHT)
@rpc("authority", "call_remote", "reliable")
func _welcome_back(d: Dictionary) -> void:
	Net.welcome = true; lives = d.lives; total = d.total; won = d.won
	if act != d.act: _set_act(d.act)
	candle = d.candle; candles = d.candles; run = d.run; arena.shrine.show_candle(); worn = d.worn; wood_done = d.wood_done; if phase != d.phase or round_number != d.round: round_number = d.round; _enter(d.phase, d.ends)
	if d.wood and not wood: wood = true; arena.wood.show_in(true); _tune()
	arena.wood.set_open(d.wardrobe); _split_at = d.split; _stage = d.stage; ends = d.ends; _planned(d.queue, d.began); var ids := []; for i in range(0, d.monsters.size(), 5): ids.append(d.monsters[i]); if not monsters.has(d.monsters[i]): _spawned(d.monsters[i], d.monsters[i + 1], d.monsters[i + 2], d.monsters[i + 3], d.monsters[i + 4])
	for i in monsters.keys(): monsters[i]._said.clear(); if not i in ids: monsters[i].queue_free(); monsters.erase(i)
	if _want_ready: ready_up(_want_ready > 0); _want_ready = 0
	if not d.waiting: _go_on()
## There is a host, and everybody who is coming is here.
@rpc("authority", "call_local", "reliable")
func _go_on() -> void:
	if not waiting: return
	waiting = false; Net.hold(false); Sfx.hold(false); Net.status = ""; _expect.clear(); var h := me(); if h: h._safe = maxf(h._safe, 2.5)
	for a in away.values(): if a.hero != null and is_instance_valid(a.hero): a.hero.queue_free(); a.hero = null
	for p in heroes.keys(): if not seats.has(p): heroes[p].queue_free(); heroes.erase(p)
	hud.say("You're the host now" if Net.is_host() and Net.mode != "solo" else "%s is the host now" % seats[1].name if seats.has(1) else "On we go"); Sfx.play("horn", null, .6); hud.changed()
	if Net.is_host(): _want_ready = 0; _check_ready()
@rpc("authority", "call_remote", "reliable")
func _planned(q: Array, began: float) -> void: _queue = q.duplicate(true); _began = began; _to_come = _queue.size()
func show_out(p: int) -> void: if Net.is_host() and seats.has(p) and p != 1: _shown_out.rpc_id(p); Net.show_out(p, seats[p].uid)
@rpc("authority", "call_remote", "reliable")
func _shown_out() -> void: Net.leave("The host showed you the door"); Net.last_code = ""
@rpc("authority", "call_local", "reliable")
func _seats(all: Dictionary) -> void:
	for p in all: if not waiting and not seats.has(p) and p != Net.id() and phase != MENU: hud.say("%s has joined" % all[p].name); Sfx.play("tag")
	if not Net.is_host():
		for p in all:   # the same people may have other numbers under another host
			for q in heroes.keys(): if q != p and q != Net.id() and seats.has(q) and seats[q].uid == all[p].uid and not heroes.has(p): heroes[p] = heroes[q]; heroes.erase(q); heroes[p].peer = p; heroes[p]._said.clear()
		seats = all
	Net.heirs = seats.keys().filter(func(p): return p != 1).map(func(p): return {uid = seats[p].uid, seat = seats[p].seat, name = seats[p].name}); Net.heirs.sort_custom(func(a, b): return a.seat < b.seat)
	if seats.has(1): Net.host_uid = seats[1].uid; Net.host_seat = seats[1].seat
	if not waiting: for p in heroes.keys(): if not seats.has(p): heroes[p].queue_free(); heroes.erase(p)
	for p in seats:
		var h: Hero = heroes.get(p)
		if h == null:
			h = Hero.new(); h.game = self; h.peer = p; h.seat = seats[p].seat; h.title = seats[p].name; h.mine = p == Net.id(); h.name = "Hero%d" % p; add_child(h); heroes[p] = h
			h.equip(pack.stats() if h.mine else _kit_stats(seats[p].kit)); h.fresh(_place(h.seat))
		if not h.mine and (h.kit() != {swords = seats[p].kit.swords, shields = seats[p].kit.shields} or h.stats.get("skill", {}) != seats[p].kit.get("skill", {})): h.equip(_kit_stats(seats[p].kit))
		h.visible = seats[p].playing or phase != FIGHT
	hud.changed()
func _kit_stats(k: Dictionary) -> Dictionary: return {swords = k.swords.map(func(i): return Items.ALL[i].sword.merged({id = i}) if i != "" else {id = "", time = .36, reach = 1.7, arc = 100.}), shields = k.shields.map(func(i): return {id = i}), skill = k.get("skill", {})}
func _place(n: int) -> Vector3:
	if phase == PACK: return Evening.foot(n)
	if Town.turn(round_number): return Town.foot(n, Town.turn(round_number))
	if not candle.is_empty(): return Shrine.foot(n)
	var a := .4 + n * TAU / 4.; return Vector3(cos(a), 0, sin(a)) * 10. + Vector3.UP * .05
@rpc("authority", "call_remote", "reliable")
func _welcome(p: int, r: int, l: int, e: float, n: int, a: int, w: int) -> void:
	Net.welcome = true; round_number = r; lives = l; total = n; _set_act(a); worn = w
	# Whoever comes late gets what the others have earned so far.
	pack.gold = 12 + 11 * (r - 1); pack.stitches = 2 * (r - 1); pack.points = r; pack.offers.clear(); pack.roll(r, luck)
	_enter(p, e); hud.changed()
@rpc("authority", "call_remote", "reliable")
func _came_in(all: Array) -> void: for i in range(0, all.size(), 5): _spawned(all[i], all[i + 1], all[i + 2], all[i + 3], all[i + 4])

# The rounds, on the host -----------------------------------------------------------------------

func _phase(p: int, long := 0.) -> void:
	if p == PACK: for s in seats.values(): s.ready = false; s.playing = true
	if p == FIGHT: _plan()
	_enter_all.rpc(p, round_number, lives, Net.now() + long if long > 0. else 0., total, won, act)
	if p == FIGHT and Net.mode == "host": _planned.rpc(_queue, _began)
	if p in [PACK, FIGHT]: _tell_seats()
	if p != PAY: Net.news(round_number, p == FIGHT)
@rpc("authority", "call_local", "reliable")
func _enter_all(p: int, r: int, l: int, e: float, n: int, w: bool, a: int) -> void: _set_act(a); round_number = r; lives = l; total = n; left = n; won = w; _enter(p, e)
func _enter(p: int, e: float) -> void:
	var was := phase; phase = p; ends = e; var h := me()
	match p:
		PACK:
			_clear(); _out_of_wood()
			if was == OVER: _begin_again()
			elif was == PAY: pack.reroll = 1; pack.roll(round_number, luck); if won and round_number % 10 == 1 and round_number > 1: candles = Shrine.CANDLES; candle.erase("slot")   # new ones for the next ten
			arena.shrine.show_candle()
			for o in heroes.values(): o.visible = true; if o.mine: o.equip(pack.stats()); o.fresh(_place(o.seat)); yaw = Evening.towards(); pitch = -.12; o.yaw = yaw; o.look = yaw
			_tune()
		FIGHT:
			_clear(); _out_of_wood(); _tune(); Sfx.play("horn"); _began = Net.now()
			if h and in_fight(): h.equip(pack.stats()); h.fresh(_place(h.seat)); yaw = h.yaw
			if round_number == 3: get_tree().create_timer(12., false).timeout.connect(func(): if phase == FIGHT and round_number == 3 and not wood: hud.say("There's a stop after Tuesday. The street over the trestle goes there too"))
			if candle.is_empty() and round_number in [2, 6]: var r := round_number; get_tree().create_timer(9., false).timeout.connect(func(): if phase == FIGHT and round_number == r and candle.is_empty() and not wood: hud.say("There's a saint up the steps, for lost things. He has three candles"))
			hud.banner("ROUND %d" % round_number if round_number % 5 else ["THE WARDROBE", "THE FITTING", "YOUR COAT"][act - 1], ["", "Wednesday. The luggage has been sent on", "Thursday. They said they'd be back"][Town.turn(round_number)] if Town.turn(round_number) else "Lost luggage is coming up the chutes" if round_number % 5 else "It has come for your coat" if act == 1 else "It remembers where you were")
		PAY:
			Sfx.play("win" if won else "lose"); Sfx.tune("")
			for m in monsters.values(): m.queue_free()
			monsters.clear(); _vacuum()
			if h and h.down: h.rise(.5)
			var once := "%d %d %s" % [round_number, lives, won]; if once == _paid: hud.changed(); return
			_paid = once; var g := pack.income(round_number) if won else 5 + round_number / 2; var s: int = 2 + int(pack.stats().stitches); pack.gold += g; pack.stitches += s; pack.points += int(won); earned = {gold = g, stitches = s}
			if wood and won: wood_done = true; pack.gold += 20; pack.stitches += 2; earned.gold += 20; earned.stitches += 2; g += 20; s += 2
			hud.banner(("THE LION'S SHARE" if wood else "ROUND CLEARED") if won else "OVERRUN", "+%d gold   +%d stitches%s%s" % [g, s, "   +1 skill point" if won else "", "" if won else "   Lives left: %d" % lives])
		OVER: Sfx.tune("tune_menu"); _clear(); _out_of_wood(); if won and lives > 0: Shrine.snuff(run)   # nothing to go back for
	hud.changed()
func _clear() -> void:
	_pending_act = false; _split_at = 0.; for f in frosts: f.node.queue_free()
	frosts.clear()
	for m in monsters.values(): m.queue_free()
	for s in shots.values(): s.queue_free()
	for w in waves: w.node.queue_free()
	for c in coins: c.node.queue_free()
	monsters.clear(); shots.clear(); waves.clear(); coins.clear(); _later.clear(); _reviving.clear(); _attacks.clear()
## What comes in a round: a budget spent on what may come by now, more of it for more players.
func _plan() -> void:
	_queue.clear(); _next_act = 0.
	if last_fight() and act > 1: _queue.append({at = 1.8, kind = Monster.ACTS[act - 1]}); total = 1; left = 1; _tag_at = Net.now() + 20.; _began = Net.now(); return
	var n := seats.size(); var budget := (5. + 3.6 * round_number) * (.55 + .45 * n); var at := 1.2
	var may := ["snapcase"]
	for q in [[2, "hatbox"], [3, "duffel"], [4, "hamper"], [6, "trunk"]]: if round_number >= q[0]: may.append(q[1])
	if round_number % 5 == 0: _queue.append({at = 2.5, kind = "wardrobe"}); budget *= .45; at = 7.
	if round_number == 6: _queue.append({at = 2., kind = "trunk"})   # the first one is always met early on
	while budget > 0.:
		var what: String = may[luck.randi_range(0, may.size() - 1)] if luck.randf() < .72 else "snapcase"
		if Monster.KINDS[what].cost > budget + 1.: what = "snapcase"
		budget -= Monster.KINDS[what].cost; _queue.append({at = at, kind = what}); at += luck.randf_range(.5, 1.9) * (1.3 if n == 1 else 1.) * (1.6 if round_number < 3 else 1.)
	total = _queue.size(); left = total; _tag_at = Net.now() + 9.; _began = Net.now()
func _run_round(dt: float) -> void:
	var t := Net.now() - _began
	while not _queue.is_empty() and t >= _queue[0].at and monsters.size() < mini(MOST, 9 + round_number + 4 * seats.size()):
		var q: Dictionary = _queue.pop_front(); var side := luck.randi_range(0, 19); var a := (side % 4) * TAU / 4.; var where := _where(); call_up(q.kind, Town.mouth(side, where) if where and not wood and not q.kind in Monster.ACTS else Vector3(cos(a), .05, sin(a)) * (2.6 if not q.kind in Monster.ACTS else 9.) if not wood else Wood.middle() + Vector3(0, .05, -1.5), false)
	for w in _later.duplicate(): if Net.now() >= w[0]: _later.erase(w); if is_instance_valid(w[1]) and w[1].alive(): wave(w[1].position + w[1].forward() * 2.5, w[2], w[3])
	if _next_act > 0. and Net.now() >= _next_act: _next_act = 0.; call_up(Monster.ACTS[act - 1], _stage)
	if Net.mode != "solo" or not stopped(): for m in monsters.values(): m.live(dt)   # with friends the luggage can't wait for one player's blow
	if _split_at > 0. and Net.now() >= _split_at: _split_at = 0.; for q in [["heads", 1.], ["tails", -1.]]: call_up(q[0], Arena.nearest(Arena.WOOD, _stage + Vector3(q[1] * 1.6, 0, 0), 1.))
	if Net.now() > _tag_at and act == 1 and not wood: _tag_at = Net.now() + 15.; _tagged.rpc(luck.randi_range(1, Arena.data.plats.size() + 1) if not _where() else Town.perch(_where(), luck.randi_range(0, 99)))
	# Getting each other up: stand beside whoever is down.
	for h in heroes.values():
		if not h.down or not seats[h.peer].playing: _reviving.erase(h.peer); continue
		var helped := 0.
		for o in heroes.values(): if o != h and not o.down and seats[o.peer].playing and o.position.distance_to(h.position) < 2.: helped = maxf(helped, 2. if o.has("hands") else 1.)
		_reviving[h.peer] = clampf(_reviving.get(h.peer, 0.) + (dt / 2.4 * helped if helped > 0. else -dt), 0., 1.)
		if _reviving[h.peer] >= 1.: _reviving.erase(h.peer); _risen.rpc(h.peer, .5)
	var up := 0
	for p in seats: if seats[p].playing and heroes.has(p) and not heroes[p].down: up += 1
	if up == 0: _finish(false)
	elif _queue.is_empty() and monsters.is_empty() and _next_act <= 0. and _split_at <= 0.: _finish(true)
## Where most of those are who can still stand, which is where the luggage comes out then: 0 the yard, 1 Wednesday, 2 Thursday.
func _where() -> int:
	var n := [0, 0, 0]; for h in heroes.values(): if not h.down and seats.has(h.peer) and seats[h.peer].playing: n[1 if h.aboard and h.position.z > 40. and h.position.y < -3. else Town.side_at(h.position)] += 1
	var own := Town.turn(round_number); return own if n[own] == n.max() else n.find(n.max())
func _finish(ok: bool) -> void:
	won = ok
	if not ok: lives -= 1
	_queue.clear(); _tell_seats()
	if lives <= 0: _phase(OVER)
	elif ok and round_number == LAST_ROUND: _phase(OVER)
	else: _phase(PAY, 4.5)
func _after_pay() -> void:
	if won: round_number += 1; act = 1   # a lost life in the last fight goes back to the act it was lost in
	_phase(PACK)
func again() -> void:
	if not Net.is_host(): return
	if won and round_number >= LAST_ROUND and lives > 0: phase = PAY; _keep_on.rpc(); round_number += 1; act = 1; _phase(PACK); return   # on into the rounds after the last
	_no_candle.rpc(randi()); lives = LIVES; round_number = 1; act = 1
	for s in seats.values(): s.dmg = 0.; s.slain = 0; s.parries = 0; s.downs = 0
	_phase(PACK)
@rpc("authority", "call_remote", "reliable")
func _keep_on() -> void: phase = PAY

func ready_up(on: bool) -> void:
	if Net.mode == "between": _want_ready = 1 if on else -1; if seats.has(Net.id()): seats[Net.id()].ready = on; hud.changed()
	if Net.is_host(): _set_ready(1, on, _my_kit())
	elif Net.mode == "client": _ready_said.rpc_id(1, on, _my_kit())
## What I carry now, after a visit to the counter: on me, and on the others' copies of me.
func repack() -> void:
	var h := me(); if h == null or phase != PACK: return
	h.equip(pack.stats()); h.hp = h.top_hp
	if Net.is_host() and seats.has(1): seats[1].kit = _my_kit(); _tell_seats()
	elif Net.mode == "client": _kit_said.rpc_id(1, _my_kit())
@rpc("any_peer", "call_remote", "reliable")
func _kit_said(kit: Dictionary) -> void: var p := multiplayer.get_remote_sender_id(); if Net.is_host() and phase == PACK and seats.has(p): seats[p].kit = kit; _tell_seats()
func _my_kit() -> Dictionary: var s := pack.stats(); return {swords = s.swords.map(func(i): return i.id), shields = s.shields.map(func(i): return i.id), skill = pack.skills.duplicate()}
@rpc("any_peer", "call_remote", "reliable")
func _ready_said(on: bool, kit: Dictionary) -> void: if Net.is_host(): _set_ready(multiplayer.get_remote_sender_id(), on, kit)
func _set_ready(p: int, on: bool, kit: Dictionary) -> void:
	if not seats.has(p) or phase != PACK: return
	seats[p].ready = on; seats[p].kit = kit; _tell_seats()
	# Once somebody is ready, the others have three minutes, wherever they've got to.
	var any := seats.values().any(func(s): return s.ready); var e := (ends if ends > 0. else Net.now() + 180.) if any and seats.size() > 1 else 0.
	if e != ends: _ends.rpc(e)
	_check_ready()
func _check_ready() -> void: if not waiting and phase == PACK and not seats.is_empty() and seats.values().all(func(s): return s.ready): _phase(FIGHT)
@rpc("authority", "call_local", "reliable")
func _ends(e: float) -> void: ends = e; hud.changed()
## Time is up: everybody sends what they have.
@rpc("authority", "call_local", "reliable")
func _pens_down() -> void: if phase == PACK: hud.put_back(); ready_up(true)

# The candles ------------------------------------------------------------------------------------------
# Whoever kneels before the shrine long enough asks the host, and the host tells everybody that it burns. From then on each copy keeps its own pack as it was at that moment, here
# and in a file of its own, and the host decides whether to go back there.

var _mine := {}              # this copy's own pack, as the candle keeps it
var _back := false           # what begins next begins at the candle
func light_ask() -> void:
	if Net.is_host(): _candle_for(1)
	elif Net.mode == "client": _light_asked.rpc_id(1)
@rpc("any_peer", "call_remote", "reliable")
func _light_asked() -> void: if Net.is_host(): _candle_for(multiplayer.get_remote_sender_id())
func _candle_for(p: int) -> void:
	var h: Hero = heroes.get(p); if phase != FIGHT or wood or h == null or h.down or not seats[p].playing or arena.shrine.why_not() != "" or h.position.distance_to(Shrine.knees()) > 3.: return
	_lit.rpc(p, {run = run, round = round_number, act = act, wood_done = wood_done, left = candles - 1, slot = Shrine.CANDLES - candles})
	for o in heroes.values(): if o.down and seats[o.peer].playing: _reviving.erase(o.peer); _risen.rpc(o.peer, .5)
@rpc("authority", "call_local", "reliable")
func _lit(p: int, c: Dictionary) -> void:
	candle = c; candles = c.left; _mine = {run = c.run, pack = pack.keep()}; Shrine.write_down(c.merged({pack = pack.keep(), lone = Net.mode == "solo"})); arena.shrine.lit(c.slot)
	var h := me(); if h and in_fight() and not h.down: h.heal(h.top_hp * .35)
	var words := "If the bags win, you go on from here" if p == Net.id() or not seats.has(p) else "%s has lit a candle for everybody" % seats[p].name; get_tree().create_timer(1.5, false).timeout.connect(func(): if phase == FIGHT and candle.get("round", 0) == c.round: hud.banner("ROUND %d IS KEPT" % c.round, words); hud._clue_age = 99.)   # let them look at it first
	print("LAB CANDLE round %d act %d, %d left" % [c.round, c.act, c.left])
## Whoever comes in late hears about it, and gets their own bag back if they were there when it was lit and the game has only just been taken up again.
@rpc("authority", "call_remote", "reliable")
func _candle_is(c: Dictionary, n: int, r: int) -> void:
	candle = c; candles = n; run = r; arena.shrine.show_candle(); var d: Dictionary = Shrine.read_back()
	if not c.is_empty() and c.get("again", false) and d.get("run", -1) == r and d.round == round_number: pack = Pack.from_kept(d.pack); _mine = {run = r, pack = d.pack}; hud.changed()
@rpc("authority", "call_local", "reliable")
func _no_candle(r: int) -> void: candle = {}; candles = Shrine.CANDLES; run = r; _mine = {}; _back = false
@rpc("authority", "call_local", "reliable")
func _to_candle() -> void: _back = true
## The host goes back to the candle, and everybody with them: the same round, the bag they had, and three lives.
func back_to_candle() -> void:
	if not Net.is_host() or candle.is_empty(): return
	_to_candle.rpc(); lives = LIVES; round_number = candle.round; act = candle.act; candles = candle.left; _phase(PACK)
## The packing board after the end of a game, on every copy: from the beginning, or from the candle.
func _begin_again() -> void:
	_paid = ""; if not _back or candle.is_empty(): wood_done = false; pack = Pack.new(); pack.roll(1, luck); return
	_back = false; wood_done = candle.wood_done; candles = candle.left
	if _mine.get("run", -1) == candle.run: pack = Pack.from_kept(_mine.pack)
	else: _catch_up(candle.round)
	hud.say("It was still burning. Round %d, and the bag you had" % candle.round)
## What the others have earned by now, for whoever wasn't there.
func _catch_up(r: int) -> void: pack = Pack.new(); pack.points = r; pack.gold = 12 + 11 * (r - 1); pack.stitches = 2 * (r - 1); pack.roll(r, luck)
## A game taken up again on another day.
func _from_file() -> void:
	var d := resume; run = d.run; round_number = d.round; act = d.act; wood_done = d.get("wood_done", false); candles = d.left; candle = {run = run, round = d.round, act = d.act, wood_done = wood_done, left = d.left, slot = d.slot, again = true}; _set_act(act); pack = Pack.from_kept(d.pack); _mine = {run = run, pack = d.pack}; arena.shrine.show_candle()

# Luggage ----------------------------------------------------------------------------------------------

func call_up(what: String, at: Vector3, extra := true) -> void:
	if monsters.size() >= MOST: return
	if extra: total += 1
	var n := seats.size(); var hard: float = (1. + .15 * (round_number - 1) + .012 * pow(maxf(0., round_number - 4), 2.)) * (1. + .22 * (n - 1) if not what in Monster.ACTS + Monster.LIONS else (.45 + .55 * n) if what in Monster.LIONS else (.75 if round_number == 5 else {wardrobe = .6, fitting = .62, coat = .5}[what] if last_fight() else 1.1) * (.45 + .55 * n)); var i := _next_id; _next_id += 1
	_spawned.rpc(i, what, at, round_number, Monster.KINDS[what].hp * hard)
@rpc("authority", "call_local", "reliable")
func _spawned(i: int, what: String, at: Vector3, lvl: int, hp: float) -> void:
	if phase != FIGHT: return
	if what in Monster.ACTS: _pending_act = false
	if not Net.is_host(): _next_id = maxi(_next_id, i + 1)
	var m := Monster.make(self, i, what, at, lvl, hp / Monster.KINDS[what].hp); monsters[i] = m; add_child(m); if Town.here(at): arena.town.opens(at)
	Sfx.play("roar" if what in ["wardrobe", "fitting"] else "lion" if what in Monster.LIONS else "creak", at, 1., {heads = 1.7, tails = 1.45}.get(what, 1.))
	if what == "lion": arena.wood._post.visible = false; shake(.6); hud.act_card(1); Fx.burst(self, at + Vector3.UP, "pale:2", 26, 12., .5, 1., 1); Fx.skirt(self, at, 18, 10., .7); Fx.ring(self, at + Vector3.UP * .2, 7., "pale:2", .5)
	if what == "wardrobe": shake(.5)
	if what == "fitting": m.dress(worn)
	if what in ["fitting", "coat"] and Sfx._now == "": _tune(); hud.act_card(act)
func prey(from: Vector3, old: Hero) -> Hero:
	var best: Hero = null; var d := INF
	for h in heroes.values():
		if h.down or not seats.has(h.peer) or not seats[h.peer].playing: continue
		var l: float = h.position.distance_to(from) - (2.5 if h == old else 0.) + (40. if h.playing >= 0 else 0.)   # whoever plays is left alone for as long as there's anybody else
		if l < d: d = l; best = h
	return best
## Only so many may attack at once, so that a crowd is a danger and not a wall.
func may_attack(_m: Monster) -> bool:
	var t := Net.clock(); _attacks = _attacks.filter(func(a): return a > t - 1.1)
	if _attacks.size() >= 2 + seats.size() + round_number / 4: return false
	_attacks.append(t); return true
func slain(m: Monster, by: int) -> void:
	if m.state == Monster.DEAD: return
	m.state = Monster.DEAD
	if seats.has(by): seats[by].slain += 1
	if m.kind == "hamper" and not Arena.lost(m.position): for i in 3: call_up("purse", m.position + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * .7)
	_slain.rpc(m.id, m.position, by)
	if m.kind == "lion": _split_at = Net.now() + 3.; _halved.rpc(m.position); for h in heroes.values(): if h.down and seats[h.peer].playing: _risen.rpc(h.peer, .5)
	if m.kind in ["heads", "tails"]: for o in monsters.values(): if o != m and o.kind in Monster.LIONS and o.alive(): o.alone = true; hud.bark(o.kind, Tale.ALONE[o.kind], true)
	if m.boss() and last_fight() and m.kind != "coat":
		_queue.clear(); for o in monsters.values(): o.state = Monster.DEAD; _slain.rpc(o.id, o.position, 0)
		var n := Monster.ACTS.find(m.kind) + 2; _act_soonest = Net.now() + 3.4; _next_act = Net.now() + 75.; _listening = seats.keys().filter(func(p): return seats[p].playing); _new_act.rpc(n, Arena.nearest(Town.base(m.position), m.position, 2.) if m.position.y < 1. else m.position)
		for h in heroes.values(): if h.down and seats[h.peer].playing: _risen.rpc(h.peer, .5)
@rpc("authority", "call_local", "reliable")
func _slain(i: int, at: Vector3, by: int) -> void:
	var m: Monster = monsters.get(i)
	if m == null: return
	if by == Net.id() and me() and not Arena.lost(at): me().popped(at)
	monsters.erase(i); m.state = Monster.DEAD; var c: String = {snapcase = "coral", purse = "plum", hatbox = "pink", duffel = "teal", hamper = "wood", trunk = "navy", wardrobe = "plum", fitting = "plum", coat = "coral", lion = "gold", heads = "pale", tails = "plum"}[m.kind]
	if not Arena.lost(at):
		Fx.papers(self, m.chest(), Vector3.UP * 6.5, 2 + int(m.k.r * 5.), 5, ["coral", "teal", "pale:2", "pink"].pick_random(), 1.3)
		Sfx.play("pop", at, 1., .7 if m.k.mass > 3. else 1.); Fx.burst(self, m.chest(), c, 10 + int(m.k.r * 12), 6. + m.k.r * 2., .24 + m.k.r * .14); Fx.star(self, m.chest(), "pale:2", .9 + m.k.r * .5); Fx.burst(self, m.chest(), "gold", 6, 7., .22); Fx.burst(self, m.chest(), "pale:2", 6, 4., .3, 1., 1); Fx.sparks(self, m.chest(), Vector3.UP, "wood:2", 7 + int(m.k.r * 6), 11., .24, 80.); if m.k.mass > 3.: Fx.skirt(self, at, 12, 7., .5); impact(m.chest(), 2 if m.boss() and me() and me().position.distance_to(at) < 25. else 1)
		for n in m.k.worth: if randf() < 6. / maxf(6., total): _coin(at + Vector3.UP * .5, Vector3(randf_range(-2.5, 2.5), randf_range(4, 6.5), randf_range(-2.5, 2.5)), 1)
	m.queue_free()
func credit(by: int, dmg: float) -> void: if seats.has(by): seats[by].dmg += dmg
func wave(at: Vector3, far: float, dmg: float) -> void: _wave.rpc(Vector3(at.x, Arena.height(maxi(0, Arena.zone_under(at, .8)), at), at.z), Net.now(), far, dmg)
func wave_later(wait: float, m: Monster, far: float, dmg: float) -> void: _later.append([Net.now() + wait, m, far, dmg])
@rpc("authority", "call_local", "reliable")
func _wave(at: Vector3, t: float, far: float, dmg: float) -> void:
	if phase != FIGHT: return
	var m := Fx.band(self, at + Vector3.UP * .22, "warn", "warn:2", .16); m.scale = Vector3.ONE * .01
	waves.append({from = at, at = t, speed = 8.5, far = far, dmg = dmg, done = {}, node = m})
## Ice, where a ring shows, in a moment.
func frost(spots: PackedVector3Array, wait: float, r: float, dmg: float) -> void: _frost.rpc(spots, Net.now() + wait, r, dmg)
@rpc("authority", "call_local", "reliable")
func _frost(spots: PackedVector3Array, t: float, r: float, dmg: float) -> void:
	if phase != FIGHT: return
	for p in spots: var m := Fx.band(self, p + Vector3.UP * .06, "warn", "glow2:2", .12); m.scale = Vector3.ONE * r; frosts.append({at = p, t = t, r = r, dmg = dmg, done = {}, node = m, up = false}); Sfx.play("chill", p, .8)
func _ice() -> void:
	for f in frosts.duplicate():
		var t: float = (Net.now() if Net.is_host() else Net.shown() + .05) - f.t
		if t < 0.: f.node.scale = Vector3.ONE * f.r * (1. + .05 * sin(t * 40.)); continue
		if not f.up:
			f.up = true; f.node.queue_free(); var s: Node3D = arena.wood.spikes(); f.node = Node3D.new(); add_child(f.node); f.node.global_position = f.at; f.node.add_child(s); s.position = Vector3.ZERO; s.rotation.y = randf() * TAU; s.scale = Vector3(f.r * .8, .05, f.r * .8); var w := s.create_tween(); w.tween_property(s, "scale", Vector3(f.r * .8, 1.25, f.r * .8), .07); w.tween_interval(.25); w.tween_property(s, "scale", Vector3(f.r * .6, .02, f.r * .6), .3)
			Sfx.play("frost", f.at); Fx.sparks(self, f.at + Vector3.UP * .3, Vector3.UP, "glow2:2", 12, 13., .24, 40.); Fx.burst(self, f.at, "pale:2", 7, 5., .3, 1., 1); if me() and me().position.distance_to(f.at) < 7.: shake(.1)
		if t > .75: frosts.erase(f); f.node.queue_free()
func shoot(from: Vector3, v: Vector3, dmg: float) -> void: var i := _next_id; _next_id += 1; _shot.rpc(i, from, v, Net.now(), dmg, 0)
@rpc("authority", "call_local", "reliable")
func _shot(i: int, from: Vector3, v: Vector3, t: float, dmg: float, by: int) -> void:
	if phase != FIGHT: return
	var s := Shot.make(self, i, from, v, t, dmg, by); shots[i] = s; add_child(s); Sfx.play("spit", from)
func fx(what: String, a: int, b: int) -> void: _fx.rpc(what, a, b)
@rpc("authority", "call_local", "reliable")
func _fx(what: String, a: int, _b: int) -> void:
	var m: Monster = monsters.get(a)
	if what == "door": arena.doors.ripple(a); return
	if what == "blink" and m:
		Sfx.play("blink", m.position); Fx.burst(self, m.chest(), "glow2:2", 16, 7., .24, .2, 3); Fx.burst(self, m.chest(), "pale:2", 8, 4., .4, 1., 1); Fx.ring(self, m.position + Vector3.UP * .2, 1.8, "glow2:2", .25); return
	if what == "clasps" and m:
		Sfx.play("clasps", m.position, 1.); hud.pop(m.position + Vector3.UP * (m.k.h + .7), "Burst open", "gold:2", 2); Fx.ring(self, m.position + Vector3.UP * .2, m.k.r + 2., "gold:2", .3); Fx.sparks(self, m.chest(), Vector3.UP, "gold:2", 16, 14., .26, 80.); Fx.papers(self, m.chest(), Vector3.UP * 7., 7, 5, "coral:2")
		if me() and me().position.distance_to(m.position) < 9.: impact(m.chest(), 2); shake(.2)
		return
	if what == "train" and m: Sfx.play("slam", m.position, .8, 1.15); Fx.sparks(self, m.chest(), Arena.train_way() + Vector3.UP * .5, "gold:2", 14, 15., .24, 45.); Fx.papers(self, m.chest(), Arena.train_way() * 7. + Vector3.UP * 5., 5); return
	if what == "whistle" and m: Sfx.play("parry", m.position, 1., 1.7); Fx.star(self, m.position + Vector3.UP * 4.6, "warn:2", 1.6)
	if what == "slam" and m: Sfx.play("slam", m.position); Fx.skirt(self, m.position + m.forward() * m.k.r, 14, 8., .5); Fx.sparks(self, m.position + m.forward() * m.k.r + Vector3.UP * .2, Vector3.UP, "ground2:2", 10, 12., .26, 50.); Fx.burst(self, m.position + m.forward() * m.k.r + Vector3.UP * .1, "dust", 16, 7., .2); if me() and me().position.distance_to(m.position) < 14.: shake(.3)

# The small wardrobe: somebody opens it, somebody goes in, and everybody who is in the fight goes too.
func wood_ask(what: String) -> void:
	if Net.is_host(): _wood_said(1, what)
	elif Net.mode == "client": _wood_asked.rpc_id(1, what)
@rpc("any_peer", "call_remote", "reliable")
func _wood_asked(what: String) -> void: if Net.is_host(): _wood_said(multiplayer.get_remote_sender_id(), what)
func _wood_said(p: int, what: String) -> void:
	var h: Hero = heroes.get(p); if phase != FIGHT or wood or h == null or h.down or not seats[p].playing or arena.wood.why_not() != "" or h.position.distance_to(Wood.closet_at.origin) > 6.: return
	if what == "open" and not arena.wood.open: _wardrobe.rpc(true)
	elif what == "in" and arena.wood.open: _queue = [{at = Net.now() - _began + 3.4, kind = "lion"}]; total = 1; _into_wood.rpc(); if Net.mode == "host": _planned.rpc(_queue, _began)
@rpc("authority", "call_local", "reliable")
func _wardrobe(on: bool) -> void: arena.wood.set_open(on)
@rpc("authority", "call_local", "reliable")
func _into_wood() -> void:
	if phase != FIGHT or wood: return
	wood = true; _split_at = 0.; for m in monsters.values(): m.queue_free()
	for s in shots.values(): s.queue_free()
	for w in waves: w.node.queue_free()
	monsters.clear(); shots.clear(); waves.clear(); _later.clear(); _attacks.clear(); hud._bark = []; hud.coats(); Sfx.play("coats"); Sfx.tune("")
	get_tree().create_timer(.55, false).timeout.connect(func():
		if not wood or phase != FIGHT: return
		arena.wood.show_in(true); recolour(); var h := me()
		if h and in_fight(): h.whisk(Wood.spot(h.seat), 0.); pitch = -.12; if h.down: h.rise(.5)
		get_tree().create_timer(1.3, false).timeout.connect(func(): if wood and phase == FIGHT: _tune(); hud.banner("OUT IN THE COLD", "It goes on further than a wardrobe ought to"); hud._clue_age = 99.))
func _out_of_wood() -> void:
	arena.wood.set_open(false); if not wood and not arena.wood.here: return
	wood = false; arena.wood.show_in(false); hud.coats()
## One lion is no more, and two get up.
@rpc("authority", "call_local", "reliable")
func _halved(at: Vector3) -> void:
	_stage = at; _split_at = maxf(_split_at, Net.now() + 2.8); for s in shots.values(): s.queue_free()
	for w in waves: w.node.queue_free()
	shots.clear(); waves.clear(); _later.clear(); Sfx.play("lion", at, 1., .75); Sfx.play("clasps", at); shake(.6); impact(at + Vector3.UP * 1.6, 2); Fx.ring(self, at + Vector3.UP * .3, 8., "gold:2", .6); Fx.papers(self, at + Vector3.UP * 1.6, Vector3.UP * 9., 14, 5, "coral:2", 2.); Fx.papers(self, at + Vector3.UP * 1.6, Vector3.UP * 8., 12, 5, "plum:2", 2.); Fx.sparks(self, at + Vector3.UP * 1.5, Vector3.UP, "gold:2", 20, 18., .34, 90.); Fx.skirt(self, at, 16, 9., .6); hud.bark("lion", Tale.HALVED, true)
	var h := me(); if h and in_fight() and not h.down: h.heal(h.top_hp * .3)
	get_tree().create_timer(2.4, false).timeout.connect(func(): if wood and phase == FIGHT: hud.act_card(2))

# The line: levers thrown and the train's answer. Whoever pulls asks the host, and the host tells everybody.
@rpc("any_peer", "call_remote", "reliable")
func _work(what: String, to: int) -> void: if Net.is_host(): arena.train.worked(multiplayer.get_remote_sender_id(), what, to)
## The machines at Deacon Possum's: what somebody asks of the big one, what they push, the picture of it, and what it says to one of them.
func fun_ask(what: String, n: int) -> void:
	if Net.is_host(): arena.deacon.asked(Net.id(), what, n)
	elif Net.mode == "client": _fun_asked.rpc_id(1, what, n)
func fun_push(d: PackedByteArray) -> void:
	if Net.is_host(): arena.deacon.pushed(Net.id(), d)
	elif Net.mode == "client": _fun_pushed.rpc_id(1, d)
func fun_picture(p: int, d: PackedByteArray) -> void: _fun_pictured.rpc_id(p, d)
func fun_tell(p: int, what: String, n: int) -> void:
	if p == Net.id(): _fun_told(what, n)
	else: _fun_told.rpc_id(p, what, n)
@rpc("any_peer", "call_remote", "reliable")
func _fun_asked(what: String, n: int) -> void: if Net.is_host(): arena.deacon.asked(multiplayer.get_remote_sender_id(), what, n)
@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func _fun_pushed(d: PackedByteArray) -> void: if Net.is_host(): arena.deacon.pushed(multiplayer.get_remote_sender_id(), d)
@rpc("authority", "call_remote", "unreliable_ordered", 2)
func _fun_pictured(d: PackedByteArray) -> void: arena.deacon.pictured(d)
@rpc("authority", "call_remote", "reliable")
func _fun_told(what: String, n: int) -> void: if what == "won": arena.deacon.win(n)
@rpc("authority", "call_remote", "reliable")
func _line(d: Dictionary) -> void: arena.train.told(d)

# What your own traveller does -----------------------------------------------------------------------------

## beat: 0 for a blow like any other, 1 for one that was in time, 3 for the end of a string that was in time all through. streak is how long that has gone on.
func strike(hits: Array, sound: String, beat := 0, streak := 0) -> void:
	if hits.is_empty(): return
	var send := []
	for h in hits:
		var m: Monster = monsters.get(h.id)
		if m == null: continue
		m.flash(); Fx.number(self, m.position + Vector3.UP * (m.k.h + .3), "%d" % maxi(1, roundi(h.dmg)), "gold:2" if h.crit else "pale:2", 2 if h.crit else 1); Fx.star(self, m.chest() + (camera.position - m.chest()).normalized() * m.k.r, "gold:2" if h.crit else "pale:2", .95 if h.crit else .6)
		send.append([h.id, h.dmg, h.push, h.burn, h.slow, h.stun, h.get("nerve", .2)])
		var way: Vector3 = (m.position - me().position) if me() and h.push.length() < .1 else h.push; way = (Vector3(way.x, 0, way.z).normalized() + Vector3.UP * .45); var big: bool = h.crit or h.dmg > 30.
		Fx.sparks(self, m.chest() - way * m.k.r * .4, way, "gold:2" if h.crit else "pale:2", 12 if big else 6, 14. if big else 9., .26 if big else .18, 34.); Fx.burst(self, m.chest(), {snapcase = "coral", purse = "plum", hatbox = "pink", duffel = "teal", hamper = "pale", trunk = "navy"}.get(m.kind, "strap"), 5 if big else 2, 5., .16)
		if h.burn > 0.: Fx.burst(self, m.chest(), "glow", 5, 5., .16)
	if sound in ["hit", "hit_big", "block"] and me():   # the great ones: a blow on something stunned, a long plunge, anything that takes a third of what it hits
		var best := 0; var where := me().position
		for h in hits: var m: Monster = monsters.get(h.id); if m: var p := 2 if h.crit and m.state == Monster.STUN or h.dmg > m.top_hp * .34 and m.top_hp > 45. or h.dmg > 120. else 1 if sound != "hit" else 0; if p > best: best = p; where = m.chest()
		if best: impact(where, best)
	if beat and me(): _ring_out(monsters.get(hits[0].id), beat, streak)
	if sound != "" and me(): Sfx.play(sound, monsters[hits[0].id].position if monsters.has(hits[0].id) else me().position)
	if phase == PACK: for h in hits: var m: Monster = monsters.get(h.id); if m is Dummy: m.struck(h)
	if phase == PACK: return
	if Net.is_host(): _hit(1, send)
	elif Net.mode == "client": for i in range(0, send.size(), 12): _hits.rpc_id(1, send.slice(i, i + 12))
## Steel on brass, in time: what a parry feels like, only it's you who does it. It rings a note higher every time.
func _ring_out(m: Monster, beat: int, streak: int) -> void:
	var h := me(); var at: Vector3 = m.chest() + (h.position + Vector3.UP - m.chest()).normalized() * m.k.r * .8 if m else h.position + h.forward() * 1.4 + Vector3.UP; var way := h.forward() + Vector3.UP * .5; var n := mini(streak, 6)
	_stop = maxf(_stop, .05 + .004 * n if beat < 3 else .11); Studio.it.hurry(); Sfx.play("beat", null, .75, Hero.note(streak)); Fx.sparks(self, at, way, "gold:2", 10 + n * 2, 14. + n, .24, 75.); Fx.sparks(self, at, -way, "pale:2", 5, 11., .2, 60.); Fx.star(self, at, "glow:2", 1.1 + n * .1); Fx.burst(self, at, "gold:2", 5 + n, 6., .16); Hands.buzz(.35, .7, .09)
	if beat == 3: Sfx.play("beat_end", null, .9); Fx.ring(self, h.position + Vector3.UP * .5, 3.4, "gold:2", .32); Fx.papers(self, at, way * 7., 7); impact(at, 2); shake(.2)
@rpc("any_peer", "call_remote", "reliable")
func _hits(all: Array) -> void: if Net.is_host(): _hit(multiplayer.get_remote_sender_id(), all)
func _hit(by: int, all: Array) -> void:
	var h: Hero = heroes.get(by)
	if phase != FIGHT or h == null: return
	for a in all:
		var m: Monster = monsters.get(a[0])
		if m and m.position.distance_to(h.position) < 20.: m.blow(clampf(a[1], 0., 3000.), a[2].limit_length(60.), a[3], a[4], a[5], by, clampf(a[6], 0., 12.))
## What the Choir Loft is set to, and what the angel has written, for somebody who comes in later.
func loft_ask() -> void: if Net.mode == "client": _loft_asked.rpc_id(1)
@rpc("any_peer", "call_remote", "reliable")
func _loft_asked() -> void: if Net.is_host(): _loft_told.rpc_id(multiplayer.get_remote_sender_id(), arena.deacon.loft.whole())
@rpc("authority", "call_remote", "reliable")
func _loft_told(d: PackedByteArray) -> void: arena.deacon.loft.told(d)
## A little something for the others to see. It goes through the host.
func did(what: String, a: int, b: int) -> void:
	if Net.mode == "solo": return
	if Net.is_host(): _acts.rpc(1, what, a, b)
	elif Net.mode == "client": _did.rpc_id(1, what, a, b)
@rpc("any_peer", "call_remote", "reliable")
func _did(what: String, a: int, b: int) -> void: if Net.is_host(): var p := multiplayer.get_remote_sender_id(); _acts.rpc(p, what, a, b); _acts(p, what, a, b)
@rpc("authority", "call_remote", "reliable")
func _acts(p: int, what: String, a: int, b: int) -> void: if heroes.has(p) and p != Net.id(): heroes[p].act(what, a, b)
func cut(s: Shot) -> void:
	var i := s.id; s.land()
	if Net.is_host(): _end_shot(1, i, Vector3.ZERO, Vector3.ZERO, 0.)
	elif Net.mode == "client": _shot_ends.rpc_id(1, i, Vector3.ZERO, Vector3.ZERO, 0.)
## A parried shot goes where you look, or at whoever is nearest to that.
func send_back(s: Shot, times: float) -> void:
	var h := me(); var from := h.position + Vector3.UP * 1. + h.forward() * .6; var to := from + h.forward() * 14.; var best := .75
	for m in monsters.values(): var d: Vector3 = m.chest() - from; var c := h.forward().dot(Vector3(d.x, 0, d.z).normalized()); if m.alive() and d.length() < 20. and c > best: best = c; to = m.chest()
	var t := maxf(.2, from.distance_to(to) / 22.); var v := (to - from) / t + Vector3.UP * .5 * Shot.G * t; s.gone = true; s.queue_free(); shots.erase(s.id)
	if Net.is_host(): _end_shot(1, s.id, from, v, s.dmg * times)
	elif Net.mode == "client": _shot_ends.rpc_id(1, s.id, from, v, s.dmg * times)
@rpc("any_peer", "call_remote", "reliable")
func _shot_ends(i: int, from: Vector3, v: Vector3, dmg: float) -> void: if Net.is_host(): _end_shot(multiplayer.get_remote_sender_id(), i, from, v, dmg)
func _end_shot(by: int, i: int, from: Vector3, v: Vector3, dmg: float) -> void:
	if shots.has(i): shots[i].land()
	_shot_gone.rpc(i)
	if dmg > 0.: var n := _next_id; _next_id += 1; _shot.rpc(n, from, v, Net.now(), minf(dmg, 600.), by)
@rpc("authority", "call_remote", "reliable")
func _shot_gone(i: int) -> void: if shots.has(i): shots[i].land()
func parried() -> void:
	clang()
	if Net.is_host(): seats[1].parries += 1
	elif Net.mode == "client": _parried.rpc_id(1)
@rpc("any_peer", "call_remote", "reliable")
func _parried() -> void: if Net.is_host() and seats.has(multiplayer.get_remote_sender_id()): seats[multiplayer.get_remote_sender_id()].parries += 1
func went_down() -> void:
	hud.say("You're down!" + (" A friend can get you up." if seats.size() > 1 else ""))
	if Net.is_host(): seats[1].downs += 1
	elif Net.mode == "client": _downed.rpc_id(1)
@rpc("any_peer", "call_remote", "reliable")
func _downed() -> void: if Net.is_host() and seats.has(multiplayer.get_remote_sender_id()): seats[multiplayer.get_remote_sender_id()].downs += 1
@rpc("authority", "call_local", "reliable")
func _risen(p: int, share: float) -> void: if heroes.has(p): heroes[p]._said.clear(); heroes[p].rise(share)
func fell() -> void: hud.say("Mind the edge")
func told(text: String) -> void: hud.say(text)
func ouch(d: float) -> void: Fx.number(self, me().position + Vector3.UP * 1.7, "-%d" % maxi(1, roundi(d)), "coral:1", 2); hud.hurt()
func healed(d: float) -> void: Fx.number(self, me().position + Vector3.UP * 1.7, "+%d" % roundi(d), "teal:2")
func shake(n: float) -> void:
	_shake = minf(.7, _shake + n * shaking); Hands.buzz(n * .8, n * 1.6, .1 + n * .3)

# Coins: everybody has their own, so nobody has to race a friend for them. About six a round, however many bags there are, or the late rounds would pay double ----------------------------------------

func _coin(at: Vector3, v: Vector3, worth: int) -> void:
	var n := Fx.prop("Coin" if worth == 1 else "Tag"); n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; n.scale = Vector3.ONE * (1. if worth == 1 else 1.6); add_child(n); n.position = at; coins.append({node = n, vel = v, worth = worth, age = 0., still = worth > 1})
@rpc("authority", "call_local", "reliable")
func _tagged(zone: int) -> void: _coin(Arena.top_centre(zone) + Vector3.UP * .9, Vector3.ZERO, 3); hud.say("A gold tag has turned up on a platform" if zone < Arena.TOWN else "A gold tag has turned up on something high, out at %s" % ("Wednesday" if Arena.top_centre(zone).x > -2. else "Thursday")); Sfx.play("tag", null, .5)
func _coins(dt: float) -> void:
	var h := me()
	if h == null: return
	for c in coins.duplicate():
		var n: Node3D = c.node; c.age += dt; n.rotation.y += dt * 4.
		if not c.still:
			c.vel.y -= 18. * dt; n.position += c.vel * dt; var z := Arena.zone_under(n.position, .3)
			if z >= 0 and n.position.y < Arena.height(z, n.position) + .3 and c.vel.y < 0.: n.position.y = Arena.height(z, n.position) + .3; c.vel *= .4; c.vel.y = -c.vel.y; c.still = c.vel.length() < 1.
		var d: float = n.position.distance_to(h.position + Vector3.UP * .6); var pull: float = h.stats.pull if c.age > .5 else 0.
		if c.get("hoover", false): pull = 99.
		if d < pull and not h.down: n.position = n.position.move_toward(h.position + Vector3.UP * .6, dt * (9. + c.age * 2. if pull < 90. else 45.))
		n.visible = c.age < 11. or c.worth > 1 or fmod(c.age, .3) < .18
		if d < .7 and c.age > .25 and not h.down:
			pack.gold += c.worth; Sfx.play("coin" if c.worth == 1 else "tag", null, .8); Fx.burst(self, n.position, "gold:2", 7, 4., .3, 1., 2)
			if c.worth > 1: hud.say("+%d gold" % c.worth)
		elif n.position.y > -8. and c.age < (14. if c.worth == 1 else 13.): continue
		coins.erase(c); n.queue_free()
func _vacuum() -> void:
	for c in coins:
		if c.worth == 1: c.hoover = true; c.age = 1.
		else: c.age = 99.

# Every step --------------------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	_tick += 1
	if phase == MENU: return
	var h := me()
	if h: _read_keys(h)
	if waiting:
		if Net.is_host() and (_expect.is_empty() or Net.real() > _expect_until): _go_on.rpc()
	elif Net.is_host():
		if phase == FIGHT: _run_round(dt)
		elif phase == PAY and Net.now() > ends: _after_pay()
		elif phase == PACK and ends > 0. and Net.now() > ends: ends = Net.now() + 3.; _pens_down.rpc()
	else: for m in monsters.values(): m.follow(dt)
	if phase == FIGHT: _ice(); for w in waves.duplicate():
		var r: float = ((Net.now() if Net.is_host() else Net.shown() + .05) - w.at) * w.speed; w.node.scale = Vector3.ONE * maxf(.01, r)
		if r > w.far: waves.erase(w); w.node.queue_free()
	for s in shots.values():   # shots sent back are judged by whoever sent them
		if s.by != Net.id() or s.gone: continue
		for m in monsters.values(): if m.alive() and m.chest().distance_to(s.position) < m.k.r + .6: strike([{id = m.id, dmg = s.dmg, push = s.velocity_at(s.age()).normalized() * 7., burn = 0., slow = 0., stun = .5, crit = false}], "hit_big"); cut(s); break
	if not waiting: _coins(dt)
	if Net.is_host(): left = monsters.size() + _queue.size() + int(_next_act > 0. or _split_at > 0.)
	if Net.mode in ["solo", "between"] or multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED: return
	if _tick % 2 == 0 and h:   # thirty times a second
		var b := StreamPeerBuffer.new()
		if Net.is_host():
			if seats.size() > 1:
				for o in heroes.values():
					if o.mine: o.write(b)
					elif not o._said.is_empty(): _copy(b, o._said[-1][1])
				_crowd.rpc(b.data_array)
		else: h.write(b); _here.rpc_id(1, b.data_array)
	if Net.is_host() and seats.size() > 1 and _tick % 3 == 0:   # twenty times a second
		var b := StreamPeerBuffer.new(); b.put_double(Net.now()); b.put_u8(clampi(monsters.size() + _queue.size(), 0, 255))
		for p in seats: if _reviving.has(p): b.put_u8(1); b.put_u32(p); b.put_u8(int(_reviving[p] * 255.))
		b.put_u8(0); if phase != PACK: for m in monsters.values(): m.write(b)
		_snap.rpc(b.data_array)
	if not Net.is_host() and not waiting and _tick % 60 == 0: _ping.rpc_id(1, Net.clock())
func _copy(b: StreamPeerBuffer, a: Array) -> void: b.put_u32(a[0]); b.put_u8(a[1] + 1); b.put_float(a[2].x); b.put_float(a[2].y); b.put_float(a[2].z); b.put_u16(int(a[3] / TAU * 65535.)); b.put_u8(a[4]); b.put_u16(a[5]); b.put_u16(a[6]); b.put_u8(a[7]); b.put_u8(a[8]); b.put_u16(a[9])
@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func _here(d: PackedByteArray) -> void:
	var p := multiplayer.get_remote_sender_id()
	if not Net.is_host() or not heroes.has(p) or d.size() != Hero.BYTES: return
	var b := StreamPeerBuffer.new(); b.data_array = d; var a := Hero.read(b); a[0] = p; if a[2].is_finite() and a[1] <= arena.movers.size(): heroes[p].told(a)
@rpc("authority", "call_remote", "unreliable_ordered", 1)
func _crowd(d: PackedByteArray) -> void:
	var b := StreamPeerBuffer.new(); b.data_array = d
	while b.get_available_bytes() >= Hero.BYTES: var a := Hero.read(b); if heroes.has(a[0]) and not heroes[a[0]].mine: heroes[a[0]].told(a)
@rpc("authority", "call_remote", "unreliable_ordered", 2)
func _snap(d: PackedByteArray) -> void:
	var b := StreamPeerBuffer.new(); b.data_array = d; var t := b.get_double(); Net.heard(t); _snap_t = t; left = b.get_u8(); _reviving.clear()
	while b.get_u8() == 1: var p := b.get_u32(); _reviving[p] = b.get_u8() / 255.
	var n := 0
	while b.get_available_bytes() >= Monster.BYTES: n += 1; var a := Monster.read(b); if monsters.has(a[0]): monsters[a[0]].told(t, a)
	_to_come = maxi(0, left - n)
@rpc("any_peer", "call_remote", "unreliable")
func _ping(t: float) -> void: if Net.is_host(): _pong.rpc_id(multiplayer.get_remote_sender_id(), t)
@rpc("authority", "call_remote", "unreliable")
func _pong(t: float) -> void: var p := Net.clock() - t; Net.ping = p if Net.ping == 0. else lerpf(Net.ping, p, .3)
func reviving(p: int) -> float: return _reviving.get(p, 0.)

# Keys and the camera ----------------------------------------------------------------------------------------------------

func _read_keys(h: Hero) -> void:
	h.look = yaw
	if Net.has_node("Lab") and Net.get_node("Lab").drives(h): return
	if not free_to_move(): h.move = Vector2.ZERO; h.block_down = false; h.jump_down = false; return
	h.move = Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))); var s := Hands.stick(true); if s != Vector2.ZERO: h.move = s
	if arena.deacon.playing >= 0: arena.deacon.move = h.move; h.move = Vector2.ZERO; h.jump_down = false; h.block_down = false; return
	if h.driving(): arena.train.steer(-h.move.y, get_physics_process_delta_time()); h.move = Vector2.ZERO; h.jump_down = false; h.block_down = false; return
	h.jump_down = Hands.held("jump"); h.block_down = Hands.held("shield")
func _unhandled_input(e: InputEvent) -> void:
	if phase == MENU: return
	if arena.deacon.playing >= 0 and free_to_move(): arena.deacon.press(e); return
	if Hands.hit(e, "pause") and hud.open != "" and phase == PACK and not paused: Sfx.play("back"); hud.counter(""); return
	if Hands.hit(e, "pause"): pause(not paused); return
	var h := me()
	if h == null or not free_to_move(): return
	if Hands.hit(e, "read") and arena.signs.use(h): return
	if Hands.hit(e, "use") and (arena.evening.use(h) or arena.wood.use(h) or arena.shrine.use(h) or arena.town.use(h) or arena.deacon.use(h) or arena.thursday.use(h) or arena.line.use(h) or arena.train.use(h)): return
	if h.driving() and not e is InputEventMouseMotion:
		if Hands.hit(e, "hit"): arena.train.ask("horn", 0)
		elif Hands.hit(e, "jump") or Hands.hit(e, "dash"): arena.train.ask("let", 0); h.jump_now = Hands.hit(e, "jump")
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: yaw -= e.screen_relative.x * .0028 * sensitivity; pitch = clampf(pitch - e.screen_relative.y * .0024 * sensitivity, -1.25, .55)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: h.next_sword(1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
	elif Hands.hit(e, "hit"): h.attack_now = true; _spectate += int(h.down)
	elif Hands.hit(e, "jump"): h.jump_now = true
	elif Hands.hit(e, "dash"): h.dash_now = true
	elif Hands.hit(e, "plunge"): h.plunge_now = true
	elif Hands.hit(e, "sword"): h.next_sword()
	elif Hands.hit(e, "guard"): h.next_shield()
	elif Hands.hit(e, "grip"): h.next_grip()
## Seen to by hud.gd, which goes on while everything else stands still: otherwise the mouse would stay caught in the pause menu.
var mouse_wants := Input.MOUSE_MODE_VISIBLE
func mouse() -> void:
	mouse_wants = Input.MOUSE_MODE_CAPTURED if phase in [PACK, FIGHT, PAY] and not paused and not hud.packing() else Input.MOUSE_MODE_HIDDEN if Hands.pad else Input.MOUSE_MODE_VISIBLE
	var want := mouse_wants if not Net.args.has("lab") else Input.MOUSE_MODE_HIDDEN if Hands.pad else Input.MOUSE_MODE_VISIBLE   # a test doesn't take anybody's mouse away
	if Input.mouse_mode != want: Input.mouse_mode = want
func pause(on: bool) -> void:
	if on == paused or phase == MENU or phase == OVER: return
	paused = on; Sfx.hold(on); hud.changed()
	if Net.mode == "solo": Net.hold(on); get_tree().paused = on   # with friends it goes on without you
func _process(dt: float) -> void:
	Train.seen = Net.now(); for o in heroes.values(): o.carry()
	_shake = maxf(0., _shake - dt * 1.6); var h := me()
	if h and free_to_move() and arena.deacon.playing < 0: var s := Hands.stick(false); yaw -= s.x * absf(s.x) * 3.6 * dt * turning; pitch = clampf(pitch - s.y * absf(s.y) * 2.4 * dt * turning, -1.25, .55)
	_draw_impact(dt); if _flash_for > 0.: _flash_for -= dt
	recolour()
	if phase in [MENU, OVER] or h == null or hud.packing():
		camera.fov = 62.
		var a := Net.clock() * .05; camera.position = Vector3(cos(a) * 27., 13., sin(a) * 27.); var about := Vector3(0, 1.5, 0)
		if phase == PACK and Town.turn(round_number): var u := 29. if Town.turn(round_number) == 1 else -30.; about = Town.world(Vector2(u, 70.), -3.); camera.position = Town.world(Vector2(u + cos(a) * 25., 70. + sin(a) * 27.), 8.5)
		camera.look_at(about); return
	if arena.deacon.view(camera, dt): return
	var who := h
	if h.down: var up := heroes.values().filter(func(o): return not o.down and seats[o.peer].playing); if not up.is_empty(): who = up[_spectate % up.size()]
	if _film and _stop <= 0.: _film.t += dt; if _film.t >= _film.long: _film = {}
	if _film and _film.t > .12 and _film.t < _film.long - .35 and who == h and _film.t > _film.get("cut", -1.) + .25 and (camera.global_position.distance_to(h.body_at() + Vector3.UP) < 2.4 or not film_shows(camera.global_position, h.yaw + _film.round * _film.side)): _film.cut = _film.t; film_from([_film.round])   # they've gone behind something, or it has its back to the wall: from another side, then
	_bowed = lerpf(_bowed, 1. if h.kneel >= 0. else 0., 1. - exp(-dt * 3.5)); var k := film() if who == h else 0.; var aim := yaw; if k > 0.: aim = lerp_angle(yaw, h.yaw + _film.round * _film.side, k)
	var at := who.body_at(); var from := at + Vector3.UP * lerpf(1.45, 1.05, k); var turned := Basis(Vector3.UP, aim) * Basis(Vector3.RIGHT, lerpf(pitch, -.1, k)); var back := turned * Vector3(.55, .35, 5.6).lerp(Vector3(.2, .1, 5.), k) * lerpf(1., .8, _bowed)
	var q := PhysicsShapeQueryParameters3D.new(); q.shape = SphereShape3D.new(); q.shape.radius = lerpf(.22, .55, minf(1., k * 5.)); q.transform = Transform3D(Basis(), from); q.motion = back; q.collision_mask = 5 if k > 0. else 1
	if Town.here(at): for low in 3: if not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty(): from.y -= .28; q.transform.origin = from   # under eaves there's no room for it over the head, and it would go straight through them
	var hole := Doors.through(from, from + back)   # just come out of a trunk: the camera hasn't, and looks through it
	if not hole.is_empty() and not Doors.all[hole[0]].flat and not Doors.all[Doors.all[hole[0]].to].flat:
		var t := Doors.carry(hole[0]); var start: Vector3 = t * (from + back * hole[1]); var rest: Vector3 = t.basis * back * (1. - hole[1]); q.transform.origin = start + rest.normalized() * .25; q.motion = rest
		camera.global_position = start + rest * maxf(.12, get_world_3d().direct_space_state.cast_motion(q)[0]); camera.global_basis = t.basis * turned; return
	camera.global_position = from + back * get_world_3d().direct_space_state.cast_motion(q)[0]; camera.global_position = Train.over(camera.global_position) if who.aboard else Arena.clear_of_hall(Arena.clear_of_train(from, camera.global_position, Net.now())); var s := _shake * _shake * .5; camera.global_basis = turned * Basis.from_euler(Vector3(randf_range(-s, s), randf_range(-s, s), randf_range(-s, s)) * .25); arena.train.feel(camera, who, dt)
