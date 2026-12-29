class_name Spring
extends RefCounted
## Spring bones: plumes, scarves, straps, tags, ribbons, tongues, flags, lamps. Any part of a model whose name begins with Sp hangs on one and does as it likes behind
## what the pose does: it is pulled back to where it was modelled, falls, and is held up by the air it moves through. All of it is worked out in the yard and not in the studio,
## so running, falling, being struck and the wind reach it by themselves. The name says which kind it is: SpScarf_h_0 is the first piece of the scarf of h.

const H := 1. / 60.
const HOW := {   # how hard it goes back, how soon it stops shaking, how much the air takes hold of it, its weight, and how far it bends
	"Plume": [55., 7., 2.2, .2, 1.1], "Scarf": [5., 2., 1.6, .5, 2.3], "Tag": [1.5, 1.2, .8, 1., 2.], "Cup": [1., .8, .3, 1., 1.7], "Strap": [3., 1.5, .7, 1., 2.], "Ribbon": [4., 2., 1.5, .35, 2.2], "Tongue": [40., 7., .4, .5, .9], "Lock": [.5, .8, .15, 1., 1.8], "Ring": [.5, 1.5, .1, 1., 1.5],
	"Hem": [14., 3., 1.3, .8, 1.4], "Flag": [1.5, .8, 3., .55, 2.6], "Cloth": [1.5, .7, 1.4, 1., 1.9], "Lamp": [0., .15, .25, 1., 1.1], "Sign": [1., .2, .35, 1., .9], "Moust": [70., 8., 1., .1, .8], "Bird": [45., 2.5, .5, .1, 1.], "Feather": [50., 6., .5, 0., 1.], "Hair": [60., 7., 1.5, .1, 1.1], "Cord": [1.5, 1.5, .3, 1., 2.2], "Rider": [17., 1.7, 0., 0., .6], "Mane": [13., 1.9, 1.5, .5, 1.7], "Tail": [11., 1.8, .8, .35, 1.5]}
class Joint:
	var n: Node3D
	var up: Node3D            # what it is fastened to, when that isn't another joint
	var over: Joint
	var place: Vector3
	var rest: Basis
	var axis: Vector3
	var long := .1
	var s: float
	var d: float
	var c: float
	var g: float
	var most: float
	var tip := Vector3.ZERO
	var vel := Vector3.ZERO
	var was := Vector3.ZERO   # where its end would be by the pose alone
	var xf := Transform3D()
	var base := Basis()
	var i := 0
	var phase := 0.
var joints: Array[Joint] = []
var root: Node3D
var _at := Transform3D()
var _fresh := true
var _left := 0.
var _t := 0.

## Every joint below a node, or only those of one chain.
static func of(model: Node3D, only: Array = []) -> Spring:
	var s := Spring.new(); s.root = model; var by := {}
	for n: Node3D in (only if not only.is_empty() else model.find_children("Sp*", "Node3D", true, false)):
		var kind := str(n.name).substr(2).get_slice("_", 0)
		if not HOW.has(kind): continue
		var j := Joint.new(); var h: Array = HOW[kind]; j.n = n; j.s = h[0]; j.d = h[1]; j.c = h[2]; j.g = h[3]; j.most = h[4]; j.over = by.get(n.get_parent()); j.up = n.get_parent(); j.place = n.position; j.rest = n.basis.orthonormalized(); j.i = j.over.i + 1 if j.over else 0; j.phase = randf() * TAU if j.over == null else j.over.phase
		var end := Vector3.ZERO; for q in n.get_children(): if str(q.name).begins_with("Sp") and end == Vector3.ZERO: end = q.position
		if end == Vector3.ZERO and n is MeshInstance3D: end = n.mesh.get_aabb().get_center() * 2.
		if end.length() < .02: end = Vector3.DOWN * .1
		j.axis = end.normalized(); j.long = end.length(); by[n] = j; s.joints.append(j)
	return s
func _rel(n: Node3D) -> Transform3D:
	var t := Transform3D()
	while n != null and n != root: t = n.transform * t; n = n.get_parent() as Node3D
	return Transform3D(t.basis.orthonormalized(), t.origin)
## Something has knocked it.
func kick(v: Vector3) -> void: for j in joints: j.vel += v * (.6 + .4 * randf())
## at is where the figure is in the yard and which way it is turned, air how the wind blows there.
## pull is what whoever goes along feels when what carries them changes its mind.
func step(dt: float, at: Transform3D, air := Vector3.ZERO, pull := Vector3.ZERO) -> void:
	if joints.is_empty(): return
	_left = minf(_left + dt, .1); var n := int(_left / H + .001)
	if n == 0 and not _fresh: return
	_left -= n * H; n = maxi(1, n)
	if _fresh: _at = at
	elif at.origin.distance_to(_at.origin) > 2.5:   # through a trunk, or put somewhere else: everything goes along as it is
		var m := at * _at.affine_inverse(); for j in joints: j.tip = m * j.tip; j.was = m * j.was; j.vel = m.basis * j.vel
		_at = at
	var rel := {}; for j in joints: if j.over == null and not rel.has(j.up): rel[j.up] = _rel(j.up)
	var side := air.cross(Vector3.UP) * .4
	for k in n:
		_t += H; var x := Transform3D(at.basis, _at.origin.lerp(at.origin, (k + 1.) / n))
		for j in joints:
			var p: Transform3D = j.over.xf if j.over else x * (rel[j.up] as Transform3D); var o := p * j.place; var b := p.basis * j.rest; var rd := (b * j.axis).normalized(); var rt := o + rd * j.long
			if _fresh: j.tip = rt; j.was = rt; j.vel = Vector3.ZERO
			var rv := (rt - j.was) / H; j.was = rt
			var wind := air * (1. + .5 * sin(_t * 9. + j.phase)) + side * sin(_t * 7.5 - j.i * 1.2 + j.phase)
			j.vel = (j.vel + ((rt - j.tip) * (j.s / j.long) + (rv - j.vel) * j.d + (wind - j.vel) * j.c + Vector3.DOWN * (9.8 * j.g) + pull) * H).limit_length(30.)
			var w := j.tip + j.vel * H - o; var l := w.length(); var dir := w / l if l > .0001 else rd; var a := rd.angle_to(dir)
			if a > j.most: var ax := rd.cross(dir); dir = rd.rotated(ax.normalized(), j.most) if ax.length() > .001 else rd
			var t := o + dir * j.long; j.vel = (t - j.tip) / H; j.tip = t
			var turned := rd.cross(dir); var by := Basis(turned.normalized(), rd.angle_to(dir)) if turned.length() > .0005 else Basis()
			j.base = p.basis; j.xf = Transform3D((by * b).orthonormalized(), o)
		_fresh = false
	_at = at; for j in joints: j.n.basis = j.base.inverse() * j.xf.basis
