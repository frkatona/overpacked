class_name Shot
extends Node3D
## A ball of socks. Everybody works out its flight for themselves from where and when it left, and each hero's own copy decides whether it hit them.

const G := 15.
var id := 0
var from := Vector3.ZERO
var out := Vector3.ZERO
var left_at := 0.     # by the host's clock
var dmg := 10.
var by := 0           # whoever sent it back, or 0 while it is the luggage's
var game: Node
var gone := false

static func make(g: Node, i: int, p: Vector3, v: Vector3, t: float, d: float, who: int) -> Shot:
	var s := Shot.new(); s.game = g; s.id = i; s.from = p; s.out = v; s.left_at = t; s.dmg = d; s.by = who; s.position = p; return s
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if game.wood: var ice: Node3D = game.arena.wood.icicle(); add_child(ice); look_at_from_position(from, from - out, Vector3.UP); return
	var n: Node3D = Fx.prop("Sock" if game.act == 1 else "Tag"); n.scale = Vector3.ONE * (1.25 if by else 1.) * (1. if game.act == 1 else .8); add_child(n)
func at(t: float) -> Vector3: return from + out * t + Vector3.DOWN * .5 * G * t * t
func velocity_at(t: float) -> Vector3: return out + Vector3.DOWN * G * t
func age() -> float: return (Net.now() if Net.is_host() or by == Net.id() else Net.shown() + .05) - left_at
func _process(dt: float) -> void:
	var t := maxf(0., age()); position = at(t)
	if game.wood:
		var v := velocity_at(t)
		if v.length() > .1 and absf(v.normalized().y) < .98: basis = Basis.looking_at(-v, Vector3.UP).scaled(Vector3.ONE * (1.4 if by else 1.1))
	else: rotation += Vector3(7, 4, 0) * dt
	if t > .1 and not gone:
		var z := Arena.zone_under(position + Vector3.UP * .5, .1)
		if z >= 0 and position.y < Arena.height(z, position) + .12 or position.y < -10. or t > 5. or position.y < 5. and Arena.push_out(position, 0.).distance_to(position) > .05: land()
func land() -> void:
	if gone: return
	gone = true; Fx.burst(game, position, "glow2:2" if game.wood else "pale:2", 7, 3.); queue_free(); game.shots.erase(id)
