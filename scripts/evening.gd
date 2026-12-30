class_name Evening
extends Node3D
## Between two rounds nothing is after anybody. The gates of the two shops go up and their signs come on: Items, where Mrs. Stamps is, in the stacked cars, and Skills, where Mr. Loomis is, in the shelter. Between the
## shelter and the crates stands somebody to practise on (dummy.gd), with screens behind him (score.gd). Everything else is open to whoever cares to walk about, and
## here and there lies something that somebody has lost. Whoever has seen enough rings the bell. When everybody has, the next round begins.
##
## What people have lost: every evening three of them, two near and one a good way off. Everybody finds their own, so nobody has to be first. What has been found is written down in the player's file and
## stays found, for the shelf under Mr. Loomis's forms. Where each lies is in _spots, and tools/evening.gd goes and stands at every one.

const ITEMS := [290., 13.4, 1.7]            # the stacked cars, the shelter and what stands between them and the crates: the angle, how far out, and half its depth. As in tools/make_evening.py
const SKILLS := [245., 13.8, 2.1]
const RING := [222., 11.3]                 # where the dummy stands: in front of the gap, or there'd be no room for a camera
const BELL := [270., 13.2]
const NEAR := 2.4
const GOLD := 4
static var it: Evening
## place: [shape, what it is, what's said about it, what Mr. Loomis lets fall]
const LOST := {
	"tank": [0, "One roller skate", "Its owner was last seen going downhill, in good spirits.", "There's something with wheels up on the water tank. I heard it think about it."],
	"behind_tank": [1, "The key to 214", "The hotel has only ever had two hundred rooms.", "Behind the water tank, something is waiting to be let in. Or out."],
	"cars": [4, "A cup, still warm", "It has been warm since 1961.", "Somebody left their coffee on top of the stacked cars. They'll be back. I've said that before."],
	"crates": [3, "A left glove", "She says it isn't hers. She said it very quickly.", "There's a glove behind the crates. Don't tell her I told you."],
	"shelter": [7, "A diary, one page used", "Dear diary. Well, that's enough of that.", "Behind the shelter somebody started to write something down."],
	"tower": [2, "Reading glasses", "Everything looks nearer through them, and sorrier.", "I can't find my spectacles. I had them on the tower, where I never go."],
	"saint": [6, "A music box", "It plays the first four notes of anything.", "Something by the saint keeps starting a tune and losing its nerve."],
	"platform": [5, "A photograph of a platform", "This one. There is somebody in it now.", "There's a picture down at Tuesday, at the end of the platform. I wouldn't look at it long."],
	"desk": [1, "A key marked NOT THIS ONE", "It fits.", "Somebody dropped a key at the other end of Tuesday. It isn't the one."],
	"signals": [7, "The signalman's rule book", "Rule 1: there is no Rule 2. Rule 2:", "The rule book is on the signal box. That's the first rule."],
	"closet": [3, "A child's mitten", "There's snow in it.", "Something small and cold is lying behind the little wardrobe."],
	"wagon": [4, "Half a tea service", "The other half left him.", "There's a cup on the roof of the old car. One of a pair. Weren't we all."],
	"monday": [7, "Somebody's resignation", "Dated every Monday.", "There's a letter at the far end of Monday. There always is."],
	"sunday": [2, "Opera glasses", "For the cheap seats. These are the cheap seats.", "You can see most things from Sunday, with the right glasses. I believe they're still up there."],
	"saturday": [0, "The other roller skate", "They don't match. They've been told.", "On Saturday there's a skate that has been looking for another one."],
	"trestle": [5, "A photograph, torn across", "You have the half with nobody in it.", "Halfway over the trestle somebody let go of a picture."],
	"barn": [1, "The key to the barn", "The barn has no door. He keeps it for the principle.", "Behind the barn at Wednesday there's a key to it. He'd want that back, if he were speaking to anybody."],
	"red_house": [3, "An oven glove", "It has seen things a glove should not.", "There's something behind Mrs. Stamps's boarding house. She calls it the garden."],
	"green_roof": [7, "A hymn book, much amended", "All the hymns are now about the neighbour.", "Mr. Loomis next door has a book on his roof. I'm a different Mr. Loomis. I've had to say so for years."],
	"bins": [6, "A music box full of oats", "It plays the same as before, only healthier.", "Between the grain bins and the track, something is humming with its mouth full."],
	"library": [2, "The librarian's third pair", "One for reading, one for looking over, and one for you.", "By the library steps there's a pair of spectacles that has been looking at you since round one."],
	"dead_end": [0, "A skate with no wheels", "She had taken them off so as to stay.", "In the dead end at Thursday somebody gave up skating."],
	"church": [5, "A picnic, 1960", "Everybody in it is looking at whoever holds the picture.", "Behind the church there was a picnic. There's a picture of it. I'm not in it. I was behind it."],
	"lot": [4, "A paper crown, folded into a cup", "It holds tea about as well as it held power.", "Somebody has left a birthday in the parking lot behind Thursday."]}
const CLOSE := ["tank", "behind_tank", "cars", "crates", "shelter", "tower", "saint", "platform", "desk", "signals", "closet", "wagon"]
const FAR := ["monday", "sunday", "saturday", "trestle", "barn", "red_house", "green_roof", "bins", "library", "dead_end", "church", "lot"]

var game: Node
var on := false
var stamps: Folk
var loomis: Folk
var _model: Node3D
var _parts := {}
var _walls: StaticBody3D
var _gate := 0.
var _hum := 0.
var _smoke: CPUParticles3D
var dummy: Dummy
var score: Score
var _glass: SubViewport
var _screen: MeshInstance3D
var _pity := 0
var _lights := []
var _springs := []
var _things := {}            # what lies about this evening: place -> {node, at, t}
var _which := ""
var _swing := 0.             # the bell
var _wheel := 0.             # the generator's
var _said := {}              # who has spoken to me this evening
var _chat := 0.
var _asked := 0              # so that he says where another one is the next time
var _t := 0.
var found := {}              # everything this player has ever found

func setup(arena: Node3D) -> void:
	it = self; game = arena.get_parent(); _model = load("res://models/evening.glb").instantiate(); var figure := _model.find_child("Dummy", true, false); figure.get_parent().remove_child(figure); figure.free(); Look.dress(_model, false); add_child(_model)
	for n in ["PlatF", "PlatG"]: arena.find_child(n, true, false).visible = false   # the same two, but with an opening
	for n in ["Post", "Bell", "Sit", "Lamps", "Machine", "GateF", "GateG", "NeonItemsOn", "NeonItemsOff", "NeonSkillsOn", "NeonSkillsOff", "OpenFOn", "OpenFOff", "OpenGOn", "OpenGOff", "Flywheel"]: _parts[n] = _model.find_child(n, true, false); _parts[n].physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in 8: _parts["Lost%d" % i] = _model.find_child("Lost%d" % i, true, false); _parts["Lost%d" % i].visible = false
	var chains := {}
	for n in _model.find_children("Sp*", "Node3D", true, false):
		var key := str(n.name).get_slice("_", 1); if not chains.has(key): chains[key] = []
		chains[key].append(n); n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for k in chains: _springs.append(Spring.of(_model, chains[k]))
	_walls = StaticBody3D.new(); _walls.collision_layer = 4; _walls.collision_mask = 0; add_child(_walls); var always := StaticBody3D.new(); always.collision_layer = 4; always.collision_mask = 0; add_child(always)   # the counters stick out whatever the hour
	for q in [[SKILLS, -2.05, 0., .7, 3.7, 1., always], [ITEMS, -1.65, 0., .7, 3.9, 1.2, always], [BELL, 0., 0., .3, .3, 2.2, _walls], [[270., 16.2], .6, 0., .5, .5, .6, _walls], [[225., 16.7], .1, 0., .9, 6., 4.4, _walls], [RING, 0., 0., .8, .8, 1.9, _walls]]: var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(q[3], q[5], q[4]); c.shape = b; c.position = place(q[0], q[1], q[2], q[5] / 2.); c.rotation.y = deg_to_rad(q[0][0]); q[6].add_child(c)
	for q in [[SKILLS, -.6, .4, 2.3, 2.6, 4.6], [ITEMS, -.3, .4, 2.2, 2.6, 4.4], [SKILLS, -3.2, 0., 2.9, 1.5, 4.4], [ITEMS, -2.8, 0., 2.9, 1.5, 4.4], [[224., 13.4], 0., 0., 3.4, 2.6, 6.6], [[270., 15.6], 0., 0., 2.2, 1.5, 4.6]]: var o := OmniLight3D.new(); o.position = place(q[0], q[1], q[2], q[3]); o.light_color = Color(0, 1, 0); o.light_energy = q[4]; o.omni_range = q[5]; o.omni_attenuation = 1.1; add_child(o); _lights.append([o, q[4]])
	stamps = Folk.make("Stamps", place(ITEMS, -.55, .15, .48), 1.); add_child(stamps); stamps.yaw = inward(ITEMS[0]); loomis = Folk.make("Loomis", place(SKILLS, -.95, .1, .1), 1.); add_child(loomis); loomis.yaw = inward(SKILLS[0])
	_glass = SubViewport.new(); _glass.size = Vector2i(260, 104); _glass.render_target_update_mode = SubViewport.UPDATE_DISABLED; _glass.disable_3d = true; _glass.msaa_2d = Viewport.MSAA_DISABLED; add_child(_glass); score = Score.new(); score.game = game; _glass.add_child(score)
	_screen = MeshInstance3D.new(); var quad := QuadMesh.new(); quad.size = Vector2(5.3, 2.14); _screen.mesh = quad; var glass := ShaderMaterial.new(); glass.shader = load("res://shaders/tv.gdshader"); glass.set_shader_parameter("view", _glass.get_texture()); glass.render_priority = -9; _screen.material_override = glass; _screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_screen); _screen.position = place([225., 16.7], -.16, 0., 2.05); _screen.rotation.y = inward(225.) + PI
	_smoke = Fx.lasting(self, place([229., 26.6], .7, 1.6, 4.8), "pale:2", 1, 6, 2.6, .5, Vector3.UP * 1.3, .15, .3)
	var f := ConfigFile.new(); if f.load(Net.cfg) == OK: for k in f.get_value("me", "found", []): if LOST.has(k): found[k] = true
	_open(false); _roll(0.)
static func tidy() -> void: it = null
## A place by its angle round the yard and how far out, then further out, to the left of whoever looks out, and up.
static func place(q: Array, x := 0., y := 0., h := 0.) -> Vector3: var a := deg_to_rad(q[0]); var o := Vector3(cos(a), 0, -sin(a)); return o * (float(q[1]) + x) + Vector3(-sin(a), 0, -cos(a)) * y + Vector3.UP * h
## How something there is turned that looks at the middle of the yard.
static func inward(a: float) -> float: var r := deg_to_rad(a); return atan2(cos(r), -sin(r))
static func foot(n: int) -> Vector3: return place([[266., 253., 279., 240.][n % 4], 8.35], 0., 0., .05)
static func towards() -> float: return inward(267.) + PI
func _open(yes: bool) -> void:
	on = yes; for c in _walls.get_children(): c.disabled = not yes
	for n in ["Post", "Bell", "Sit", "Lamps", "Machine"]: _parts[n].visible = yes
	_screen.visible = yes; _hum = 0.; Sfx.play("gate", place(SKILLS, -2.), .8, 1. if yes else .8); Sfx.play("gate", place(ITEMS, -1.6), .8, 1.1 if yes else .85)
	if not yes: _clear(); _said.clear(); score.all_.clear()
	if yes: dummy = null
## How far up the gates are, 0 to 1, and with them everything that says whether anybody is in.
func _roll(f: float) -> void:
	_gate = f; for n in ["GateF", "GateG"]: _parts[n].scale.y = maxf(.06, 1. - f); _parts[n].visible = f < .97
	for q in [stamps, loomis]: q.visible = f > .08
	if game.arena.deacon and game.arena.deacon.fourth and game.arena.deacon.fourth.at_work(): loomis.visible = false   # he can't be in two places
	var t := Net.real(); var lit := on and f > .55 and (f >= 1. and _hum > .7 or fmod(t * 13., 1.) < .55)   # tubes think about it before they light
	for n in ["NeonItems", "NeonSkills", "OpenF", "OpenG"]: _parts[n + "On"].visible = lit; _parts[n + "Off"].visible = not lit
	for i in _lights.size(): var l: Array = _lights[i]; l[0].visible = f > .02 and (i < 2 or on); l[0].light_energy = l[1] * (f if i < 2 else float(lit) if i < 4 else 1.)
func _clear() -> void:
	for q in _things.values(): q.node.queue_free()
	_things.clear(); _which = ""

# The dummy ---------------------------------------------------------------------------------------------------------------------

## It's put back whenever it's missing: after a round, or when another host's news has swept the yard.
func _keep_dummy() -> void:
	if is_instance_valid(dummy) and game.monsters.get(Dummy.ID) == dummy: return
	if is_instance_valid(dummy): dummy.queue_free()
	dummy = Dummy.stand(game, place(RING), inward(RING[0])); game.monsters[Dummy.ID] = dummy; game.add_child(dummy)
## What I've done to it. The others hear of it too, for their screens.
func scored(dmg: float, slow: bool) -> void: score.add(Net.id(), dmg, slow); game.did("spar", int(dmg * 10.), int(slow))
func heard_score(p: int, dmg: float, slow: bool) -> void: score.add(p, dmg, slow)
## Beaten, in the evening: nothing comes of it but remarks.
func mock(who: String) -> void:
	var n := randi(); says("dummy", (Tale.TAUNTS[n % Tale.TAUNTS.size()] as String).replace("NAME", who)); Sfx.play("giggle", dummy.position if is_instance_valid(dummy) else null, .9, 1.2); _pity += 1; var me_ := _pity
	get_tree().create_timer(3.4, false).timeout.connect(func(): if on and me_ == _pity and not game.hud.packing(): var by := "stamps" if n % 2 else "loomis"; says(by, Tale.PITY[by].pick_random()))

# Who is there --------------------------------------------------------------------------------------------------------------

## What I'm standing before: "stamps", "loomis", "bell" or nothing.
func before(h: Hero) -> String:
	if not on or h == null or h.down or h.aboard or h.playing >= 0: return ""
	if absf(h.position.y) > 1.2: return ""
	var best := ""; var far := NEAR; for q in [["stamps", place(ITEMS, -3.)], ["loomis", place(SKILLS, -3.4)], ["bell", place(BELL, -.7)]]:
		var d: float = Vector2(h.position.x - q[1].x, h.position.z - q[1].z).length() + (.7 if q[0] == "bell" else 0.); if d < far: far = d; best = q[0]
	return best
func use(h: Hero) -> bool:
	match before(h):
		"stamps": game.hud.counter("pack"); stamps.feel("sly")
		"loomis": game.hud.counter("file"); loomis.feel("mild")
		"bell": ring()
		_: return false
	return true
func ring() -> void:
	var r: bool = not game.seats[Net.id()].ready if game.seats.has(Net.id()) else true; _swing = 1.; Sfx.play("bell", _parts.Bell.global_position, 1., 1. if r else .8); Fx.ring(game, _parts.Bell.global_position, 1.2, "gold:2", .3); game.ready_up(r); game.did("bell", int(r), 0)
func heard_ring(r: bool) -> void: _swing = 1.; Sfx.play("bell", _parts.Bell.global_position, 1., 1. if r else .8)
## What one of them says as you come up, once an evening each; and Mr. Loomis, who hears things, says where to look.
func greeting(who: String) -> String:
	var lines: Array = Tale.EVENINGS[who]; var s: String = lines[(game.round_number * 5 + game.run % 7) % lines.size()]
	if who == "loomis": var left := _things.keys(); if not left.is_empty(): s = LOST[left[(game.round_number + _asked) % left.size()]][3]
	_asked += 1; return s
func says(who: String, text: String) -> void:
	game.hud._bark_again = 0.; game.hud.bark(who, text, true); if who in ["stamps", "loomis"]: (stamps if who == "stamps" else loomis).speak(text.length() / 30.)
func paint(on_: CanvasItem, hud: Hud, h: Hero) -> void:
	if not on or h == null: return
	var S: Vector2 = hud.view.size; var ink := Look.ink(); var r: int = game.round_number; var all_: int = _each().size(); var got := all_ - _things.size()
	Px.write(on_, Vector2(8, 8), "The evening before round %d" % r, hud.c("gold", 2), 1, 0, ink)
	if got > 0: Px.write(on_, Vector2(8, 18), "Found tonight  %d of %d" % [got, all_], hud.c("pale", 1), 1, 0, ink)
	Px.write(on_, Vector2(S.x - 8, 8), "%dG" % game.pack.gold, hud.c("gold", 2), 2, 2, ink); if game.pack.points > 0: Px.write(on_, Vector2(S.x - 8, 24), "%d skill point%s" % [game.pack.points, "" if game.pack.points == 1 else "s"], hud.c("pale", 2), 1, 2, ink)
	var rung: Array = game.seats.values().filter(func(s): return s.ready).map(func(s): return s.name); var mine: bool = game.seats.has(Net.id()) and game.seats[Net.id()].ready
	if not rung.is_empty(): Px.write(on_, Vector2(S.x / 2., 8), ("You've rung" if mine and rung.size() == 1 else "%s has rung" % rung[0] if rung.size() == 1 else "%d have rung" % rung.size()) + (".  The bags come in %d:%02d" % [int(maxf(0., game.ends - Net.now())) / 60, int(maxf(0., game.ends - Net.now())) % 60] if game.ends > 0. else ""), hud.c("gold", 2), 1, 1, ink)
	var b := before(h); if b == "": return
	_prompt(on_, hud, {stamps = "{use} Items: buy, sell, pack", loomis = "{use} Skills: learn, take back", bell = ("{use} Ring for round %d" % r) if not mine else "{use} Not yet"}[b])
static func _prompt(on_: CanvasItem, hud: Hud, words: String) -> void: var S: Vector2 = hud.view.size; var q := Vector2(S.x / 2., S.y - 62).round(); var w := Hands.long(words); Px.panel(on_, Rect2((q - Vector2(w / 2. + 6, 5)).round(), Vector2(w + 12, 16)), Look.ink(), hud.c("gold", 2)); Hands.line(on_, q, words, hud.c("pale", 2), 1)

# What people have lost ---------------------------------------------------------------------------------------------------------

## The three of this evening. The same for everybody in the game, and none again until all have had their turn.
func _each() -> Array:
	var r := RandomNumberGenerator.new(); r.seed = game.run; var a := CLOSE.duplicate(); var b := FAR.duplicate()
	for d in [a, b]: for i in range(d.size() - 1, 0, -1): var j := r.randi_range(0, i); var x: String = d[i]; d[i] = d[j]; d[j] = x
	var n: int = game.round_number - 1; return [a[(n * 2) % a.size()], a[(n * 2 + 1) % a.size()], b[n % b.size()]]
## Where each of them lies. The height is felt for from here, so it only has to be about right.
static func spot(k: String) -> Vector3:
	var out := func(z: String, r: float) -> Vector3: var c := Arena.top_centre(Arena.zone_named(z)); return Vector3(c.x, 0, c.z).normalized() * r
	var top := func(z: String, u: float, w: float) -> Vector3: return Arena._world(Arena.zone_named(z), Vector2(u, w))
	var below := func(u: float, w: float, y: float) -> Vector3: return Arena.under_world(Vector2(u, w), y)
	match k:
		"tank": return top.call("C", 1.5, 1.4)
		"behind_tank": return out.call("C", 17.6)
		"cars": return top.call("G", 1., 2.3)
		"crates": return out.call("E", 17.5)
		"shelter": return out.call("F", 17.6)
		"tower": return Vector3(1.7, Arena.data.tower.top, 1.2)
		"saint": return Arena.hill_world(Vector2(23.4, 3.25), Arena.hill_height(Vector2(23.4, 3.25)))
		"platform": return below.call(6.6, 7.3, Arena.u.floor)
		"desk": return below.call(2.2, -7.3, Arena.u.floor)
		"signals": return top.call("B", -1.5, 1.5)
		"closet": return Wood.closet_at * Vector3(0, 0, 1.15)
		"wagon": return top.call("D", .6, 2.4)
		"monday": return below.call(4.6, -57.5, -6.2)
		"sunday": return below.call(10.1, -4.9, 14.76)
		"saturday": return below.call(66.6, 55.4, 9.26)
		"trestle": var b: Dictionary = Town.data.boards; return below.call((b.a[0] + b.b[0]) / 2. + .8, (b.a[1] + b.b[1]) / 2., 0.)
		"barn": return Town.at(Vector2(3.4, 91.5))
		"red_house": return Town.at(Vector2(48.6, 51.5))
		"green_roof": return Town.centre(Town.zone("g1"))
		"bins": return Town.at(Vector2(5.2, 71.5))
		"library": return Town.at(Vector2(-26.4, 83.2))
		"dead_end": return Town.at(Vector2(-53.4, 71.6))
		"church": return Town.at(Vector2(-52., 52.6))
		_: return Town.at(Vector2(-59.4, 56.2))
func _lay() -> void:
	_clear(); _which = "%d %d" % [game.run, game.round_number]
	for k in _each():
		if "%d %s" % [game.round_number, k] in game.pack.picked: continue
		var n: Node3D = _parts["Lost%d" % LOST[k][0]].duplicate(); n.visible = true; n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; n.top_level = true; add_child(n); var p := _floor(spot(k)); n.global_position = p + Vector3.UP * .55; _things[k] = {node = n, at = p, t = randf() * 2.}
func _floor(p: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.2, p + Vector3.DOWN * 4., 1); var hit := get_world_3d().direct_space_state.intersect_ray(q); return hit.position if not hit.is_empty() else p
func _find(k: String) -> void:
	var q: Dictionary = _things[k]; var new := not found.has(k); _things.erase(k); q.node.queue_free(); game.pack.picked.append("%d %s" % [game.round_number, k]); found[k] = true; game.hud._set_kept("found", found.keys())
	var far := k in FAR; var got := "+%d gold" % GOLD
	if not far: game.pack.gold += GOLD
	elif game.round_number % 2: game.pack.points += 1; got = "+1 skill point"
	else: game.pack.stitches += 1; got = "+1 stitch"
	game.hud.keep(k, got, new); Sfx.play("joyful" if far else "tag", null, .8); Sfx.play("chime", null, .7, 1.2); Fx.burst(game, q.at + Vector3.UP * .5, "gold:2", 14, 5., .22, 1., 2); Fx.ring(game, q.at + Vector3.UP * .1, 1.8, "gold:2", .4)

func _process(dt: float) -> void:
	var want: bool = game.phase == game.PACK
	if want != on: _open(want)
	_hum += dt; var gate := move_toward(_gate, float(on), dt * 1.5); if gate != _gate or _hum < 2.4: _roll(gate)
	_wheel += dt * 2.6; _parts.Flywheel.rotation = Vector3(0, deg_to_rad(229.), 0); _parts.Flywheel.rotate_object_local(Vector3.RIGHT, _wheel); var there := place([229., 26.6], -1.3, 0., 1.); if game.camera.global_position.distance_to(there) < 30. and game.phase != game.MENU: Sfx.hum("loop_motor", there, .22, .42)
	if not on: return
	_t += dt; var h: Hero = game.me(); var busy: bool = game.hud.packing()
	if _which != "%d %d" % [game.run, game.round_number]: _lay()
	loomis.visible = _gate > .08 and not game.arena.deacon.fourth.at_work(); _keep_dummy(); _swing = maxf(0., _swing - dt * .5); _parts.Bell.rotation = Vector3(0, 0, sin(_t * 9.) * _swing * .6); var bell := place(BELL)
	var eye: Vector3 = game.camera.global_position; if eye.distance_squared_to(bell) < 900.: for s in _springs: s.step(dt, Transform3D(), Arena.wind(bell) * .5)
	_glass.render_target_update_mode = SubViewport.UPDATE_ALWAYS if eye.distance_to(_screen.position) < 34. and not busy else SubViewport.UPDATE_DISABLED; score.queue_redraw()
	for f in [stamps, loomis]: f.watch(h.body_at() if h and h.position.distance_to(f.global_position) < 7. else null)
	if h == null or busy: return
	if eye.distance_to(bell) < 26.: _chat -= dt
	for q in [["stamps", stamps], ["loomis", loomis]]: if not _said.has(q[0]) and _chat <= 0. and h.position.distance_to(q[1].global_position) < 4.6 and game.hud._bark.is_empty(): _said[q[0]] = true; _chat = 2.; says(q[0], greeting(q[0]))
	for k in _things.keys():
		var q: Dictionary = _things[k]; var d: float = h.position.distance_to(q.at); q.node.rotation.y += dt * 1.3; q.node.global_position.y = q.at.y + .55 + sin(_t * 2. + q.at.x) * .07; q.t -= dt
		if q.t <= 0.: q.t = lerpf(.7, 2.6, clampf(d / 16., 0., 1.)); if d < 60.: Fx.star(game, q.at + Vector3.UP * randf_range(.45, .8), "gold:2", .5 if d < 20. else .9, .3); if d < 17.: Sfx.play("chime", q.at + Vector3.UP * .5, .35, 1.5)
		if d < 1.15 and not h.down: _find(k)

## One of them, standing in the yard: a flat figure like everybody else's, that breathes, looks round, blinks, and moves its mouth.
class Folk extends Node3D:
	var yaw := 0.
	var _who := ""
	var _n := {}
	var _rest := {}
	var _springs: Spring
	var _t := randf() * 9.
	var _beat := 0.
	var _blink := 2.
	var _talk := 0.
	var _mood := "mild"
	var _back := 0.
	var _see: Variant = null
	static func make(who: String, at: Vector3, reach: float) -> Folk:
		var f := Folk.new(); f._who = who; f.position = at; f.set_meta("reach", reach); return f
	func _ready() -> void:
		var all_: Node3D = load("res://models/people.glb").instantiate(); var m: Node3D = all_.find_child(_who); m.get_parent().remove_child(m); m.owner = null; all_.free(); m.position = Vector3.ZERO; Look.dress(m, true); var own := m.find_child("Counter*", true, false); if own: own.visible = false   # he has a desk now
		for q in m.find_children("*", "Node3D", true, false):
			var k := str(q.name); if k.length() > 4 and k[-4] == "_" and k.right(3).is_valid_int(): k = k.left(-4)
			_n[k] = q; _rest[k] = [q.position, q.rotation]
		_springs = Spring.of(m); Studio.it.take(self, m, .85, float(get_meta("reach")) + .15, true)
	func _exit_tree() -> void: if Studio.it: Studio.it.leave(self)
	func feel(mood: String) -> void: _mood = mood; _back = 4.
	func speak(long: float) -> void: _talk = long; feel(["mild", "curious", "warm"].pick_random() if _who == "Loomis" else ["stern", "sly", "proud"].pick_random())
	func watch(p: Variant) -> void: _see = p
	func _to(k: String, r: Vector3, e: float) -> void: if _n.has(k): _n[k].rotation = _n[k].rotation.lerp(_rest[k][1] + r, e)
	func _process(dt: float) -> void:
		if not is_visible_in_tree(): return
		_t += dt; _talk -= dt; _back -= dt; _blink -= dt; _beat -= dt; Studio.it.rim(self, "", 1); if _blink < -.12: _blink = randf_range(1.6, 4.4)
		if _beat > 0.: return
		_beat = 1. / 14.; if _back <= 0.: _mood = "mild" if _who == "Loomis" else "stern"
		var m: Array = Actor.MOODS[_mood]; var q := sin(_t * 1.6); var e := .4; var says := _talk > 0. and fmod(_t, .22) < .12; var turn := .4 * sin(_t * .43) * float(fmod(_t, 9.) > 4.)
		if _see is Vector3: var d: Vector3 = _see - global_position; turn = clampf(angle_difference(yaw, atan2(-d.x, -d.z)), -1., 1.)
		_to("Body", Vector3(m[8] * .6, turn * .25, q * .03), e); _to("Head", (m[9] as Vector3) * Vector3(1, 0, 1) + Vector3(.1 * float(says), turn * .75, 0), e); _to("ArmR", m[4] + Vector3(q * .08, 0, 0), e); _to("ForeR", Vector3(m[5], 0, 0), e); _to("ArmL", m[6] - Vector3(q * .06, 0, 0), e); _to("ForeL", Vector3(m[7], 0, 0), e)
		if _n.has("Body"): _n.Body.position = _rest.Body[0] + Vector3.UP * q * .012
		for s in [["L", -1.], ["R", 1.]]: _n["Brow" + s[0]].rotation.z = m[0] * s[1]; _n["Eye" + s[0]].scale.y = .1 if _blink < 0. else m[2]
		for k in ["Flat", "Open", "Smile", "Frown"]: _n["Mouth" + k].visible = k == ("Open" if says else m[3] if m[3] != "Open" else "Flat")
		_springs.step(1. / 14., Transform3D(Basis(Vector3.UP, yaw), global_position), Arena.wind(global_position) * .6)
