class_name Stall
extends Deacon.Machine
## What the machines of the Upper Room have in common (upper.gd). Each has a Sim, which is the rules and nothing else, so that a test can play it a thousand times without a picture, and a face, which is this.
## A machine nobody is at plays by itself, in the Sim's own by_itself(), so that whoever walks past has seen how it goes before they touch it.
## The house rules, with the reasons in UPPER-ROOM.md:
##   one thing to do with your hands; whatever is complicated happens on the machine's side
##   nothing is decided by chance that looks as if it were decided by you, and the other way round
##   the machine shows a trouble before it makes one
##   a bad start is never the end of it, and a good one isn't either

const LAMPS := ["CALLED", "CHOSEN", "KEPT"]
var up: Node3D               # the room it's in, which has the model
var id := ""                  # which row of the roll it is
var root := Node3D.new()      # right is x, up is y, and into the machine is -z
var demo := true
var word := ""; var worth := ""; var told := 9.; var loud := 1
var got := -1                 # the best lamp this game has earned so far
var _rest := 0.
var _best := false
var _said := ""
var _hush := 1.               # how loud it is: a machine that plays by itself keeps its voice down
var _parts := {}
var _say := []

static func v(x: float, y: float, z: float) -> Vector3: return Vector3(x, z, -y)
func place(f: Dictionary) -> void:
	var r := Arena.under_world(Vector2(-f.look[1], f.look[0]), 0.).normalized(); var l := Arena.under_world(Vector2(f.look[0], f.look[1]), 0.).normalized(); up.add_child(root); root.global_transform = Transform3D(Basis(r, Vector3.UP, -l), Deacon.at3(f.at[0], f.at[1], Deacon.D.floor)); root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
func at(x: float, y: float, z: float) -> Vector3: return root.global_transform * v(x, y, z)
## A piece of the model, moved into this machine's own frame; more than one of it if asked for.
func part(n: String, as_ := "") -> Node3D:
	var q: Node3D = up.model.find_child(n, true, false); if as_ != "": q = q.duplicate(); root.add_child(q); q.transform = Transform3D(root.global_basis.inverse(), Vector3.ZERO)
	else: q.reparent(root, true)
	q.set_meta("home", q.transform); _parts[as_ if as_ != "" else n] = q; return q
## Where a piece is, and how it's turned from the way it was made.
func put(q: Node3D, p: Vector3, turn := Basis(), big := 1.) -> void: q.transform = Transform3D(turn.scaled(Vector3.ONE * big) * (q.get_meta("home") as Transform3D).basis, p)
func shape(m: Mesh, k: String) -> MeshInstance3D: var q := MeshInstance3D.new(); q.mesh = m; q.material_override = Look.world(k); root.add_child(q); return q
static func ball(r: float, seg := 10) -> SphereMesh: var m := SphereMesh.new(); m.radius = r; m.height = r * 2.; m.radial_segments = seg; m.rings = seg / 2; return m
static func box(s: Vector3) -> BoxMesh: var m := BoxMesh.new(); m.size = s; return m
static func many(m: Mesh, n: int, k: String, to: Node3D) -> MultiMesh:
	var q := MultiMesh.new(); q.transform_format = MultiMesh.TRANSFORM_3D; q.mesh = m; q.instance_count = n; q.visible_instance_count = 0; var i := MultiMeshInstance3D.new(); i.multimesh = q; i.material_override = Look.world(k); to.add_child(i); return q
func hear(what: String, loud_ := .8, pitch := 1., p := Vector3.INF, tuned := false) -> void: if _hush > 0.: Sfx.play(what, at(0, 2., 1.4) if p == Vector3.INF else p, loud_ * _hush, pitch, tuned)
func say(what: String, much := "", big := 2) -> void: if not demo and not over: word = what; worth = much; told = 0.; loud = big
func shake(k: float) -> void: if not demo: d.game.shake(k)
func fizz(p: Vector3, c: String, n := 6, fast := 2.4, size := .05) -> void: if _hush > 0.: Fx.burst(d.game, p, c, n, fast, size)

# What each of them says for itself --------------------------------------------------------------------------------------
func goal() -> String: return ""          # one sentence, while the hands find the keys
func keys() -> String: return ""
func medals() -> Array: return [100, 200, 300]
func fresh() -> void: pass                # a new game
func play(_dt: float) -> void: pass       # one step of it, with whoever is at it
func show_(_dt: float) -> void: pass      # put everything where the rules say it is
func total() -> int: return 0
func left() -> String: return ""
func finished() -> bool: return false
func by_itself(_dt: float) -> void: pass
func last_words() -> String: return ""

# From one to the next ----------------------------------------------------------------------------------------------------
## The same for all of them: what a lamp is worth doesn't depend on which machine it's on.
static func pays_for(n: float, m: Array) -> int:
	if n <= 0.: return 0
	if n < m[0]: return ceili(15. * n / m[0])
	if n < m[1]: return int(lerpf(18., 40., (n - m[0]) / (m[1] - m[0])))
	return mini(90, int(lerpf(43., 80., (n - m[1]) / (m[2] - m[1]))))
## And a long game pays more than a short one, so that nobody has to pick a machine for its wages.
func weigh() -> float: return 1.
func pays() -> int: return roundi(pays_for(score, medals()) * weigh())
static func lamp_for(n: float, m: Array) -> int: return 2 if n >= m[2] else 1 if n >= m[1] else 0 if n >= m[0] else -1
func begin() -> void: demo = false; _hush = 1.; t = 0.; score = 0; over = false; ended = 0.; got = -1; told = 9.; word = ""; fresh(); show_(0.)
func step(dt: float) -> void:
	t += dt; told += dt; dt = minf(dt, .05); if d.has_meta("bot"): by_itself(dt)   # somebody else's hands, for the tests and the film
	else: play(dt)
	show_(dt); if not over: score = total()
	var k := lamp_for(score, medals()); if k > got: got = k; Sfx.play("amen", null, .7, 1. + .12 * k); Fx.papers(d.game, at(0, 1.6, 2.4), Vector3.UP * 3., 8 + k * 5, 4, ["pale:2", "teal:2", "gold:2"][k], 1.5); d.game.hud.call_out(LAMPS[k], ["pale", "teal", "gold"][k])
	if finished() and not over: over = true; _said = last_words(); Sfx.play("roo_clear", null, .6); _best = up.earned(id, score, got); d.win(pays())
	if over: ended += dt; if ended > 4.: d.leave.call_deferred()
func ends() -> void: demo = true; _rest = 3.5; told = 9.
## Nobody's at it: it shows what it does, more quietly.
func idle(dt: float, far: float) -> void:
	_hush = .22 if far < 5. else 0.; dt = minf(dt, .05); _rest -= dt; if finished() and _rest < -900.: _rest = 4.
	if _rest > 0.: show_(dt); return
	if _rest > -900.: _rest = -999.; fresh()
	by_itself(dt); show_(dt)
	if finished(): _rest = 4.
func held() -> bool: return Hands.held("hit") or Hands.held("jump") or d.get_meta("held", false)
## A place on the machine, by mouse, stick or keys: straight there with a mouse, and at a pace with the rest.
func steer(p: Vector2, reach: Vector2, fast: float, dt: float) -> Vector2:
	if d.by_mouse and d.move.length() < .2: return p.lerp(Vector2(d.point.x, -d.point.y) * reach, 1. - exp(-dt * 18.))
	return (p + Vector2(d.move.x, -d.move.y) * fast * dt).clamp(-reach, reach)

# What one reads -----------------------------------------------------------------------------------------------------------
func paint(on: CanvasItem, hud: Hud) -> void:
	var S: Vector2 = hud.view.size; var m := medals(); var next := mini(got + 1, 2)
	_head(on, hud, left(), "%d" % score if got == 2 else "%d of %d" % [score, m[next]], keys() if not over else "")
	for i in 3: var q := Vector2(S.x / 2. + 91 + i * 9, 39); on.draw_rect(Rect2(q - Vector2(1, 1), Vector2(8, 8)), Look.ink()); on.draw_rect(Rect2(q, Vector2(6, 6)), hud.c(["pale", "teal", "gold"][i], 2) if i <= got else hud.c("plum2", 0))
	if t < 4.5 and not over: Px.write(on, Vector2(S.x / 2., 58), goal(), hud.c("pale", 2), 1, 1, Look.ink())
	if told < 1.6: Px.write(on, Vector2(S.x / 2., 68), word, hud.c("gold", 2), loud, 1, Look.ink()); if worth != "": Px.write(on, Vector2(S.x / 2., 70 + 8 * loud - minf(told, .3) * 10.), worth, hud.c("pale", 2), 1, 1, Look.ink())
	more(on, hud, S)
	if over:   # how it went, and what comes next: said once, in one place
		var w := _said; var sum := "%d points, %d tickets%s" % [score, pays(), ". Your best yet" if _best else ""]; var wide_ := maxf(200., maxi(Px.wide(w), Px.wide(sum)) + 16.); var r := Rect2(S.x / 2. - wide_ / 2., S.y - 70, wide_, 46); Px.panel(on, r, Look.ink(), hud.c("gold", 2)); Px.write(on, Vector2(S.x / 2., S.y - 64), w, hud.c("pale", 2), 1, 1); Px.write(on, Vector2(S.x / 2., S.y - 50), sum, hud.c("gold", 2), 1, 1)
		if got < 2: Px.write(on, Vector2(S.x / 2., S.y - 36), "%s was %d away" % [LAMPS[got + 1], medals()[got + 1] - score], hud.c("teal", 2), 1, 1)
func more(_on: CanvasItem, _hud: Hud, _s: Vector2) -> void: pass
func bar(on: CanvasItem, hud: Hud, p: Vector2, wide: float, k: float, c: String) -> void: Px.panel(on, Rect2(p, Vector2(wide, 7)), Look.ink(), hud.c("gold", 2)); on.draw_rect(Rect2(p + Vector2(1, 1), Vector2((wide - 2.) * clampf(k, 0., 1.), 5)), hud.c(c, 1))
func cross(on: CanvasItem, p: Vector3, c: Color, r := 4.) -> void:
	var q: Vector2 = d.game.camera.unproject_position(p).round(); for a in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: on.draw_line(q + a * r, q + a * (r + 6.), Look.ink(), 4.); on.draw_line(q + a * r, q + a * (r + 6.), c, 2.)
