extends "res://tools/under.gd"
## The levers, the 11:40, and whoever rides on it:  -- --lab --solo --ride=levers|cab|feel|bags|look|tour [--dir=...] [--speed=3]
var tr: Train
var through := false          # a mistake in the middle of a test ends it without a word
func _init() -> void: key = "ride"
func now() -> Vector3: return Train.state(Net.now())
func facing(d: Vector3) -> float: return atan2(-d.x, -d.z)
func across() -> float: return facing(Arena.under_world(Vector2(-1, 0), 0.))
func along() -> float: return facing(Arena.train_way())
func lever(i: int) -> void: put(at(Vector2(Arena.data.desk.u + .75, Arena.data.desk.levers[i].w), Arena.u.floor + .05), across()); await secs(.2)
## In the cab, before the levers along its side.
func cab(z: float) -> void: h.velocity = Vector3.ZERO; h.move = Vector2.ZERO; h.aboard = true; h.position = Train.world(Vector3(-.55, Train.FLOOR + .02, z), Train.felt); h._local = Train.local(h.position, Train.felt); await get_tree().physics_frame; await get_tree().physics_frame; g.yaw = facing(-Train.rightward(h.position, Net.now())); await get_tree().process_frame
func press() -> void: var e := InputEventKey.new(); e.physical_keycode = KEY_F; e.pressed = true; Input.parse_input_event(e); await get_tree().physics_frame; await get_tree().physics_frame
## A train about to come in, at a place and a speed, so that nobody has to wait for the timetable.
func train(x: float, v := 25.) -> void: Train.before = {}; Train.piece = {gone = false, t = Net.now(), x = x, v = v, to = v, a = 0., why = "sent"}; await get_tree().physics_frame
func safe(on := true) -> void: h._safe = 1e9 if on else 0.
func _levers() -> void:
	tr = Train.it; tr.reset(); var T: Dictionary = Arena.data.train
	var first := ceilf(Net.now() / 29.) * 29.; var t := 0.
	await until(func(): return now().x != INF and now().x > 0., 40.); check("left alone, it keeps to the timetable", absf(now().x - Train.START - fposmod(Net.now() * 25., Train.LOOP + Line.LONG)) < 1.5, now().x); check("at the speed it always had", absf(now().y - 25.) < .01, now().y)
	await lever(0); check("in front of the red one, that's the one", tr.near(h).get("id", "") == "halt", tr.near(h)); var ids := []; for i in 40: put(at(Vector2(Arena.data.desk.u + .75 + i % 3, -5. + i * .25), Arena.u.floor + .05), across()); var c_ := tr.near(h); if c_ and not c_.id in ids: ids.append(c_.id)
	check("and it's the only one down here", ids == ["halt"], ids); put(at(Vector2(5., 0.), Arena.u.floor + .05), across()); await secs(.1); check("not from the middle of the platform", tr.near(h).is_empty())
	# stop it
	await until(func(): return now().x > 45., 20.); await lever(0); var was: float = tr._swing.halt.at; Sfx.tally.clear(); await press(); check("the key throws it", Train.sets.halt == 1); await secs(.8); check("the lever has gone over", absf(tr._swing.halt.at - was) > .8, "%.2f to %.2f" % [was, tr._swing.halt.at]); check("and the arm has gone up", tr._swing.arm.at < .12 and tr._parts.SigStop.visible, "%.2f" % tr._swing.arm.at); check("it was heard: a lever, a relay, the arm", Sfx.tally.get("lever", 0) == 1 and Sfx.tally.get("relay", 0) == 1 and Sfx.tally.get("couple", 0) >= 1, Sfx.tally)
	safe(); await train(-100.); t = await until(func(): return now().y < .01, 20.); check("the next one stops", now().y < .01, "after %.1f s" % t); check("on the mark", absf(now().x - T.mark) < .03, "%.3f of %.1f" % [now().x, T.mark]); await secs(1.); check("its gate opens", tr._open > .95 and tr._gate_shape.disabled, tr._open); check("and it waits", now().y == 0.)
	await secs(4.); check("still", now().y == 0.); await lever(0); await press(); check("let through again", Train.sets.halt == 0); t = await until(func(): return now().x > 30., 14.); check("away it goes, and picks up", now().y > 8., "%.1f m/s after %.1f s" % [now().y, t]); check("with the gate shut", tr._open < .05 and not tr._gate_shape.disabled)
	await until(func(): return now().x > 74., 20.); await secs(.3); check("and goes on", now().x > 78. and tr.cars[0].visible, now()); await secs(2.); check("up the high line", now().x > 110. and tr.cars[0].visible and tr.cars[0].position.y > -7., now())
	# too late to stop
	await train(-12.); await lever(0); Train.sets.halt = 1; await until(func(): return now().x == INF or now().x > 40., 8.); check("too late is too late", now().y > 20. or now().x == INF, now()); Train.sets.halt = 0
	# the points: from the cab, and not from the platform
	await lever(0); tr.worked(Net.id(), "points", 1); tr.worked(Net.id(), "pace", 2); check("nobody on the platform can send it round or hurry it", Train.sets.points == 0 and Train.sets.pace == 1, Train.sets)
	safe(); await train(-119., 11.); Train.sets.pace = 0; await cab(2.); check("in the cab, the blue one is for the route", tr.near(h).get("id", "") == "points", tr.near(h)); await cab(2.8); check("and the yellow for how fast", tr.near(h).get("id", "") == "pace", tr.near(h)); await cab(2.); Sfx.tally.clear(); await press(); check("the points go over", Train.sets.points == 1); await secs(.8); check("the tongues have moved", tr._tongue == 1. and tr._parts.Tongues.position.distance_to(tr._parts.Tongues0) > .1); check("with a noise like it", Sfx.tally.get("points", 0) == 1 and Sfx.tally.get("lever", 0) == 1, Sfx.tally); check("and the lever with them", absf(tr._swing.points.at - .44) < .15, tr._swing.points.at)
	put(at(Vector2(6., 5.), Arena.u.floor + .05)); safe(); await train(-20.); await until(func(): return now().x > 30., 10.); var off := []; for c in tr.cars: off.append(snappedf(Arena.under_local(c.position).x - T.u, .01))
	check("the train takes the branch", off[0] < -.4 and off[1] < -.4, off)
	t = await until(func(): return now().x < 0., 12.); check("and comes straight round again", now().x < 0. and now().x != INF, "%.1f s later" % t); Train.sets.pace = 0; await until(func(): return now().x > 5., 20.); await cab(2.); await press(); await secs(.3); check("on the points it's for the next time round, and they don't move from under it", Train.sets.points == 0 and tr._tongue == 1. and Train.side == 1., [Train.sets.points, tr._tongue, Train.side])
	put(at(Vector2(6., 5.), Arena.u.floor + .05)); Train.piece = Train._away(Net.now() + 500.); await secs(.9); check("but after it they do", tr._tongue == 0., tr._tongue)
	# how fast
	safe(); Train.sets.pace = 1; await train(100.); Train.side = 0.; await cab(2.8); await press(); check("express", Train.sets.pace == 2); t = await until(func(): return now().y > 27., 8.); check("it speeds up", now().y > 27., "%.1f m/s after %.1f s" % [now().y, t]); await cab(2.8); await press(); check("slow", Train.sets.pace == 0); await until(func(): return now().y < 11.1, 12.); check("it slows down", now().y < 11.1, now().y); await cab(2.8); await press(); check("as usual", Train.sets.pace == 1); put(at(Vector2(6., 5.), Arena.u.floor + .05))
	# nobody can keep it for ever
	Train.sets.halt = 1; await train(-60.); await until(func(): return now().y < .01, 14.); t = await until(func(): return now().y > 1., 60.); check("it waits three quarters of a minute and no longer", t > 40. and t < 50. and Train.sets.halt == 0, "%.0f s" % t)
	through = true
## Getting on, driving, falling about, and getting off.
func _cab() -> void:
	tr = Train.it; tr.reset(); Train.sets.halt = 1; await train(-30.); await until(func(): return now().y < .01, 14.); await secs(.8)
	put(at(Vector2(1.3, -(Arena.data.train.mark - 2.1)), Arena.u.floor + .05), across()); await secs(.2); h.move = Vector2(0, -1); var t := await until(func(): return Train.local(h.position, Net.now()).x < .1, 2.); h.move = Vector2.ZERO; await secs(.3); var q := Train.local(h.position, Net.now()); check("you walk on over the step", h.aboard and absf(q.y - Train.FLOOR) < .06, "%s after %.1f s" % [q.snapped(Vector3.ONE * .01), t])
	h.move = Vector2(0, -1); await secs(.5); q = Train.local(h.position, Net.now()); check("but not out through the other side", h.aboard and q.x > -1.3, q.x); h.move = Vector2.ZERO
	h.look = along(); g.yaw = along(); await secs(.1); h.position = Train.world(Vector3(-.1, Train.FLOOR + .02, 1.5), Net.now()); h._local = Train.local(h.position, Net.now()); await secs(.2); check("the handle is there to be taken", tr.near(h).get("id", "") == "handle", tr.near(h)); await press(); check("and you take it", h.driving())
	for i in 3: tr.steer(1., 1.); tr.steer(0., 1.); await secs(.1)
	check("all of it", Train.notch == 6, Train.notch); t = await until(func(): return now().y > 20., 12.); check("away, faster and faster", now().y > 20., "%.1f m/s after %.1f s" % [now().y, t]); var least := Vector3.ONE * 99.; var most := -least; var n := 0; var seen := 0.
	while n < 400:
		await get_tree().create_timer(0.).timeout; n += 1;   # when everything has been moved for this picture
		q = Train.local(h.global_position, Train.seen); least = least.min(q); most = most.max(q); var c: Vector3 = Train.local(g.camera.global_position, Train.seen); seen = maxf(seen, float(absf(c.x) < 1.2 and c.y < Train.ground(c) and c.y > .3 and c.z > .4 and c.z < 29.))
	check("whoever drives stands where they stand, all the way round", (most - least).length() < .12 and h.aboard, "within %.3f m, at %.0f m/s" % [(most - least).length(), now().y]); check("the camera is never in the carriage", seen == 0.)
	Train.side = 1.; Train.sets.points = 1; await until(func(): return now().x > 74. or now().x < -110., 12.); await until(func(): return now().x > -98. and now().x < 0., 8.); Train.sets.points = 0;   # the short way, through the dark
	check("and it has come round with you on it", h.aboard and now().x < 0. and h.driving(), now().x); check("out in the daylight", Train.dark == 0., Train.dark)
	tr.steer(0., 1.); for i in 6: tr.steer(-1., 1.); tr.steer(0., 1.)
	await secs(.1); check("emergency", Train.notch == 0 and now().z < -8., now()); await until(func(): return now().y < .01, 8.); check("stands still, over the valley", now().y < .01 and h.aboard, now().x)
	await press(); check("you let go", not h.driving() and Train.driver == 0); t = await until(func(): return now().y > 1., 6.); check("and it goes on by itself", now().y > 1., "after %.1f s" % t); t = await until(func(): return now().y < .01, 40.); check("and stops at Tuesday, because somebody's on it", absf(now().x - Arena.data.train.mark) < .05 and h.aboard, "%.2f after %.0f s" % [now().x, t])
	# a stop that's three metres short is good enough to get off
	h.position = Train.world(Vector3(-.02, Train.FLOOR + .02, 1.42), Net.now()); h._local = Train.local(h.position, Net.now()); Train.piece = {gone = false, t = Net.now(), x = 3.4, v = 0., to = 0., a = 0., why = "sent"}; await secs(2.5); check("short of the mark it stands too, with the gate open", now().y < .01 and tr._open > .9, now()); g.yaw = along() - PI / 2.; await secs(.1); h.move = Vector2(0, -1); await secs(.8); h.move = Vector2.ZERO; check("and lets you off", not h.aboard and h.position.y > Arena.u.floor - .1, Train.local(h.position, Net.now())); g.yaw = along()
	# somebody who doesn't hold on
	Train.sets.halt = 1; await train(-60.); await get_tree().physics_frame; h.aboard = true; h.position = Train.world(Vector3(.2, Train.FLOOR + .02, 2.4), Net.now()); h._local = Train.local(h.position, Net.now()); h.velocity = Vector3.ZERO; await secs(.4); check("put on a running train, you run with it", h.aboard, Train.local(h.position, Net.now())); var z := Train.local(h.position, Net.now()).z; await until(func(): return now().z < -3., 5.); await secs(1.); var z2 := Train.local(h.position, Net.now()).z; check("when it brakes you're carried forward", z2 < z - .25, "%.2f m" % (z - z2)); check("but not through the front", h.aboard and z2 > .5, z2); await until(func(): return now().y < .01, 10.); Train.sets.halt = 0; await until(func(): return now().z > 1., 10.); z = Train.local(h.position, Net.now()).z; await secs(1.); check("and back when it pulls away", Train.local(h.position, Net.now()).z > z + .1, "%.2f m" % (Train.local(h.position, Net.now()).z - z))
	await until(func(): return now().x < -30. and now().x > -100., 40.); h.jump_now = true; h.jump_down = true; await secs(.35); check("a jump on board comes down on board", h.aboard, h.position.y - Arena.u.floor); await secs(.6); check("yes", h.aboard and h._on_floor)
	# the roof
	h.position = Train.world(Vector3(0, Train.ROOF + .1, 14.), Net.now()); h._local = Train.local(h.position, Net.now()); await secs(.6); check("you can ride on the roof", h.aboard and h._on_floor and absf(Train.local(h.position, Net.now()).y - Train.ROOF) < .06, Train.local(h.position, Net.now()))
	# off again while it's going
	await train(-50.); h.aboard = true; h.position = Train.world(Vector3(0, Train.ROOF + .1, 14.), Net.now()); h._local = Train.local(h.position, Net.now()); await secs(.1); var fast := now().y; h.position += Vector3.UP * 4.; h._local += Vector3.UP * 4.; await get_tree().physics_frame; await get_tree().physics_frame; check("who gets off keeps its speed", not h.aboard and h.velocity.dot(Arena.train_way()) > fast * .7, "%.0f of %.0f m/s" % [h.velocity.dot(Arena.train_way()), fast])
	# the dead man's handle
	put(at(Vector2(4., 4.), Arena.u.floor + .05)); Train.sets.halt = 1; await train(-30.); await until(func(): return now().y < .01, 12.); h.aboard = true; h.position = Train.world(Vector3(-.1, Train.FLOOR + .02, 1.5), Net.now()); h._local = Train.local(h.position, Net.now()); await secs(.2); tr.use(h); check("the handle again", h.driving()); h._safe = 0.; h.hurt(5., h.position + Vector3.RIGHT, null, null); await secs(.1); check("a blow knocks your hand off it", not h.driving())
	# on foot
	put(at(Vector2(-1.4, 60.), Arena.u.bed + .1)); await secs(.3); check("the viaduct holds", absf(h.position.y - Arena.u.bed) < .08, h.position.y); put(at(Vector2(-1.4, -40.), Arena.u.bed + .1)); await secs(.3); check("and so does the way under the office", absf(h.position.y - Arena.u.bed) < .08, h.position.y)
	put(at(Vector2(-1.4, 4.), Arena.u.bed + .1)); h._safe = 0.; var hp := h.hp; Train.sets.halt = 0; Train.sets.pace = 0; await train(-20., 11.); await until(func(): return h.hp < hp, 4.); check("a slow one hurts less", h.hp < hp and hp - h.hp < 16., "%.0f" % (hp - h.hp)); Train.sets.pace = 1
	through = true
## What there is to feel: numbers for everything that ought to move, and when.
func _feel() -> void:
	tr = Train.it; tr.reset(); Train.sets.halt = 1; put(at(Vector2(2.6, -4.), Arena.u.floor + .05), across()); safe(); Hands.pad = true; await train(-100.); Sfx.tally.clear()
	var top := 0.; var up := 0.; var when := [0., 0., 0.]; var lean := 0.; var quiet := Train.rumble(h.position); var loud := 0.; var roll := 0.; var shaken := 0.; var brake := 0.; var stood := 0.; var after := 0.; var rider: Spring.Joint = null
	for j in tr._springs[1].joints: if str(j.n.name).begins_with("SpRider") and rider == null: rider = j
	while now().y > .01 or after < 1.2:
		await get_tree().process_frame; var s := now(); loud = maxf(loud, Train.rumble(h.position)); top = minf(top, tr._pit[0]); roll = maxf(roll, absf(tr._rol[0])); shaken = maxf(shaken, Hands.shaken.length()); lean = maxf(lean, rad_to_deg(rider.n.basis.get_euler().length()) if rider else 0.)
		if s.z < -1. and brake == 0.: brake = Net.now()
		for i in [1, 2]: if when[i] == 0. and tr._taut[i] == 1 and brake > 0.: when[i] = Net.now() - brake
		if s.y < .01: after += get_process_delta_time(); up = maxf(up, tr._pit[0]); if stood == 0.: stood = Net.now()
	check("it noses down when it brakes", top < -.018, "%.1f degrees" % rad_to_deg(top)); check("and rocks back as it stops", up > .008, "%.1f degrees" % rad_to_deg(up)); check("the carriages run up on one another, the last one last", when[1] > 0. and when[2] > when[1], "%.2f s, %.2f s" % [when[1], when[2]]); check("with a clank for each", Sfx.tally.get("couple", 0) >= 2, Sfx.tally.get("couple", 0)); check("the people in the windows lean", lean > 5., "%.0f degrees" % lean)
	check("the platform shakes", quiet < .05 and loud > .35, "%.2f, then %.2f" % [quiet, loud]); check("so does a controller", shaken > .3, "%.2f" % shaken); check("wheels over joints", Sfx.tally.get("clack", 0) > 12, Sfx.tally.get("clack", 0)); check("air as it stands", Sfx.tally.get("hiss", 0) >= 1 and Sfx.tally.get("gate", 0) >= 1)
	var most := 0.; Train.sets.halt = 0; Sfx.tally.clear(); await until(func(): return now().z > 1., 6.); var x := 0.; while x < 1.6: await get_tree().process_frame; x += get_process_delta_time(); most = maxf(most, tr._pit[0])
	check("it sits back when it pulls", most > .006, "%.1f degrees" % rad_to_deg(most)); check("and takes them up one by one", Sfx.tally.get("couple", 0) >= 2, Sfx.tally.get("couple", 0))
	Train.sets.points = 1; Train.side = 1.; Train.sets.pace = 1; tr._shown(); await train(-40.); roll = 0.; Sfx.tally.clear(); while now().x < 40.: await get_tree().process_frame; roll = maxf(roll, absf(tr._rol[0]))
	check("the points throw it aside", roll > .035, "%.1f degrees" % rad_to_deg(roll)); Train.sets.points = 0; tr._shown(); put(at(Vector2(18.5, 3.), .1)); safe(); await train(-20.); await secs(.6); check("up in the yard it's only a tremble", Train.rumble(h.position) < .35 and Train.rumble(h.position) > .02, "%.2f" % Train.rumble(h.position))
	g.rumbles = false; Hands.shaking = false; Hands.shaken = Vector2.ZERO; put(at(Vector2(2.6, -4.), Arena.u.floor + .05)); safe(); await train(-30.); await secs(1.2); check("with Rumble off, hands and picture are left in peace", Hands.shaken == Vector2.ZERO); Hands.pad = false
	var arcs := 0; Sfx.tally.clear(); await train(-119.); await until(func(): return now().x == INF or now().x > 74., 12.); check("now and then the live rail spits", Sfx.tally.get("zap", 0) > 0, Sfx.tally.get("zap", 0)); check("nothing has come apart", tr._springs.all(func(s): return s.joints.all(func(j): return j.tip.is_finite())))
	through = true
## The luggage, which doesn't have a ticket.
func _bags() -> void:
	tr = Train.it; tr.reset(); Train.sets.halt = 1; await train(-30.); await until(func(): return now().y < .01, 12.); h.aboard = true; h.position = Train.world(Vector3(1.05, Train.FLOOR + .02, 2.2), Net.now()); h._local = Train.local(h.position, Net.now()); safe()
	var m := foe("snapcase", at(Vector2(6., 5.), Arena.u.floor)); var t := await until(func(): safe(); return m.position.distance_to(h.position) < 2.6, 12.); check("it comes to the edge after you", m.position.distance_to(h.position) < 3., "%.1f m after %.0f s" % [m.position.distance_to(h.position), t]); safe(false); var hp := h.hp; t = await until(func(): return h.hp < hp, 14.); check("and can reach whoever stands in the door", h.hp < hp, "after %.0f s" % t); safe()
	Train.sets.halt = 0; await until(func(): return now().x > 40., 20.); await secs(1.); check("when it leaves, the bag stays on the platform", Arena.zone_under(m.position + Vector3.UP * .2) == Arena.STATION, Arena.under_local(m.position)); m.queue_free(); g.monsters.clear()
	put(at(Vector2(4., 0.), Arena.u.floor + .05)); safe(); Train.sets.halt = 1; await train(-30.); await until(func(): return now().y < .01, 12.); var k := foe("snapcase", at(Vector2(-1.4, 0.), Arena.u.bed)); t = await until(func(): safe(); return k.position.y > Arena.u.floor - .1, 6.); check("one that's in its way gets up on the platform", k.position.y > Arena.u.floor - .1, "%s after %.1f s" % [k.position, t]); k.queue_free(); g.monsters.clear()
	Train.sets.halt = 0; for v in [11., 36.]: var b := foe("trunk", at(Vector2(-1.4, 0), Arena.u.bed)); b.state = Monster.STUN; b.stun_for = 99.; Train.sets.pace = 0 if v < 20. else 2; await train(-20., v); await until(func(): safe(); return b.hp < 1e6 - 5., 6.); print("RIDE        at %.0f m/s it does %.0f" % [v, 1e6 - b.hp]); check("faster is worse" if v > 20. else "slow is bad enough", 1e6 - b.hp > (100. if v > 20. else 30.) and 1e6 - b.hp < (150. if v > 20. else 60.)); b.queue_free(); g.monsters.clear(); await get_tree().physics_frame
	Train.sets.pace = 1; var d := foe("snapcase", at(Vector2(5., 0.), Arena.u.floor)); put(at(Vector2(.9, 0.), Arena.u.floor + .05)); t = await until(func(): safe(); return d.position.distance_to(h.position) < 1.9, 8.); check("it finds its way round the levers", d.position.distance_to(h.position) < 2.1, "%.1f s" % t)
	through = true
## Pictures of all of it, for looking at.
func _look() -> void:
	tr = Train.it; tr.reset(); g.hud._lines.clear(); safe(); var u: Dictionary = Arena.u; var way := along()
	put(at(Vector2(4.6, 2.2), u.floor + .05), across() - .5); g.pitch = -.12; await train(-119.); Train.piece = Train._away(Net.now() + 500.); await secs(.6); await photo("0_desk")
	await lever(1); g.pitch = -.2; await secs(.4); await photo("1_points"); await lever(0); g.pitch = -.05; await secs(.2); await press(); await secs(.12); await photo("2_thrown"); await secs(.6)
	put(at(Vector2(2.9, -6.6), u.floor + .05), way + PI - .28); g.pitch = -.02; safe(); await train(-70.); await until(func(): return now().x > -15., 10.); await photo("3_braking"); await until(func(): return now().x > -2., 10.); await photo("4_braking"); await until(func(): return now().y < .01, 12.); await secs(1.); await photo("5_stands")
	put(at(Vector2(2.6, -4.5), u.floor + .05), across()); g.pitch = -.12; safe(); await secs(.4); await photo("6_gate"); h.move = Vector2(0, -1); await secs(.45); h.move = Vector2.ZERO; h.look = way; g.yaw = way; g.pitch = -.2; await secs(.8); await photo("7_aboard"); g.pitch = -.12
	h.position = Train.world(Vector3(-.1, Train.FLOOR + .02, 1.5), Net.now()); h._local = Train.local(h.position, Net.now()); await secs(.1); tr.use(h); Train.sets.halt = 0; for i in 3: tr.steer(1., 1.); tr.steer(0., 1.); await secs(.1)
	await secs(1.); await photo("8_away"); await until(func(): return now().x > 34., 12.); await photo("9_tube"); await until(func(): return now().x > 64., 12.); await photo("a_dark"); await until(func(): return now().x > -100. and now().x < 0., 12.); g.pitch = -.1; await photo("b_valley"); await until(func(): return now().x > -62., 12.); g.yaw = way + .7; await secs(.05); await photo("c_yard"); g.yaw = way; await until(func(): return now().x > -34., 12.); await photo("d_mouth"); for i in 6: tr.steer(-1., 1.); tr.steer(0., 1.)
	await secs(.25); await photo("e_emergency"); await secs(.6); await photo("f_emergency"); print("RIDE        %.0f frames a second" % Engine.get_frames_per_second())
## Frames a second where most goes on; with --disable-vsync --max-fps 0.
func _speed() -> void:
	tr = Train.it; tr.reset(); safe(); Train.sets.points = 1; Train.sets.pace = 2; put(at(Vector2(4., 6.5), Arena.u.floor + .05), along()); g.pitch = .05
	for i in 10: foe(["snapcase", "trunk", "duffel", "hatbox"][i % 4], at(Vector2(3. + i % 4, -4. + i), Arena.u.floor))
	for q in [["on the platform, with ten bags and the express coming round", false], ["driving", true]]:
		if q[1]: await train(-40.); h.aboard = true; h.position = Train.world(Vector3(-.1, Train.FLOOR + .02, 1.5), Net.now()); h._local = Train.local(h.position, Net.now()); h.look = along(); g.yaw = along(); await secs(.1); tr.use(h)
		await secs(.5); var n := Engine.get_frames_drawn(); var t := Time.get_ticks_msec(); var worst := 0.; while Time.get_ticks_msec() - t < 9000: await get_tree().process_frame; safe(); worst = maxf(worst, get_process_delta_time())
		print("RIDE        %.0f frames a second, the longest one %.0f ms: %s" % [(Engine.get_frames_drawn() - n) * 1000. / (Time.get_ticks_msec() - t), worst * 1000., q[0]])
## Eight pictures of each thing that lasts only a moment.
func _strips() -> void:
	tr = Train.it; tr.reset(); safe(); Train.sets.halt = 1; put(at(Vector2(2.4, -4.2), Arena.u.floor + .05), along() + PI + .32); g.pitch = -.08; g.hud._lines.clear(); await train(-52.); await until(func(): return now().x > -9., 9.)
	for i in 8: g.hud._lines.clear(); await photo("s1_%d" % i); await secs(.22)
	await until(func(): return now().y < .01, 9.); await secs(1.5); Train.sets.halt = 0; await until(func(): return now().y > .3, 9.); for i in 4: g.hud._lines.clear(); await photo("s2_%d" % i); await secs(.3)
	await train(-119.); Train.piece = Train._away(Net.now() + 500.); put(at(Vector2(1.2, -.2), Arena.u.floor + .05), along() - .12); g.pitch = -.42; await secs(.4); Train.sets.points = 1; h.position = at(Vector2(2.4, 0.), Arena.u.floor); for i in 4: g.hud._lines.clear(); await secs(.17); await photo("s3_%d" % i)
	put(at(Vector2(2.6, 3.4), Arena.u.floor + .05), along() - .1); g.pitch = -.05; safe(); Train.sets.pace = 2; await train(-60., 36.); await until(func(): return now().x > -6., 9.); for i in 8: g.hud._lines.clear(); await photo("s4_%d" % i); await secs(.1)
## All of it in one go, to be filmed:  --write-movie x.png --fixed-fps 30 -- --lab --solo --ride=tour --steady
func _tour() -> void:
	tr = Train.it; tr.reset(); Sfx.sound = .9; Sfx.music = .22; safe(); var way := along(); var u: Dictionary = Arena.u; var D: Dictionary = Arena.data.desk; g.hud._lines.clear()
	Train.piece = Train._away(Net.now() + 500.); put(at(Vector2(5.6, 1.7), u.floor + .05), across()); safe(); g.pitch = -.12; await secs(.4); print("TOUR from picture %d" % Engine.get_frames_drawn())
	await _steer(at(Vector2(D.u + .8, 0.), 0.), .15, 2.5, -.14); await _pan(across(), -.14, .45); tr.use(h); await secs(.9); await train(-88.); await _pan(way + PI + .3, -.1, .5)
	var go := at(Vector2(2.5, -2.4), 0.); var n := 0; while n < 110 and Vector2(go.x - h.position.x, go.z - h.position.z).length() > .3: n += 1; g.yaw = lerp_angle(g.yaw, way + PI + .3, .07); g.pitch = lerpf(g.pitch, -.08, .05); var w := facing(go - h.position); h.move = Vector2(0, -1).rotated(angle_difference(w, g.yaw)); await get_tree().physics_frame
	h.move = Vector2.ZERO; while now().y > .01: g.yaw = lerp_angle(g.yaw, way + PI + .42, .012); await get_tree().physics_frame
	await secs(.55); await _pan(across(), -.12, .5); await _steer(at(Vector2(2.3, -4.5), 0.), .25, 1.5, -.12); Train.sets.halt = 0; tr._shown(); h.move = Vector2(0, -1); g.yaw = across(); await until(func(): return Train.local(h.position, Train.felt).x < .2, 2.); h.move = Vector2.ZERO; await _pan(way, -.12, .6); tr.use(h)
	if not h.driving(): h.position = Train.world(Vector3(-.1, Train.FLOOR + .02, 1.5), Train.felt); h._local = Train.local(h.position, Train.felt); await secs(.1); tr.use(h)
	for i in 3: await _pan(way, -.1, .3); tr.steer(1., 1.); tr.steer(0., 1.)
	await _pan(way, -.09, 1.6); tr.ask("horn", 0); await until(func(): g.yaw = lerp_angle(g.yaw, way, .1); return now().x < -80., 8.); await _pan(way + .85, -.1, 1.2); tr.ask("horn", 0); var from := Net.now(); while now().x < -30. and now().y * now().y / 18. < 5.8 - now().x - now().y * .1: g.yaw = lerp_angle(g.yaw, way, .02); await get_tree().physics_frame
	for i in 6: tr.steer(-1., 1.); tr.steer(0., 1.); g.yaw = lerp_angle(g.yaw, way, .1); await get_tree().physics_frame
	while now().y > .01: g.yaw = lerp_angle(g.yaw, way, .05); g.pitch = lerpf(g.pitch, -.14, .04); await get_tree().physics_frame
	await secs(.7); tr.use(h); await _pan(way - PI / 2., -.12, .5); h.move = Vector2(0, -1); await until(func(): return Arena.under_local(h.position).x > 2.4, 2.); h.move = Vector2.ZERO; Train.sets.halt = 0; tr._free_at = -9.; await _steer(at(Vector2(D.u + .85, -.05), 0.), .15, 2.5, -.3)
	h.move = Vector2.ZERO; await until(func(): g.yaw = lerp_angle(g.yaw, way + PI / 2., .06); return now().x > 40. or now().x == INF, 9.); Train.piece = Train._away(Net.now() + 500.); await _pan(across() - .5, -.34, .6); Train.sets.points = 1; await secs(1.6)
	for i in 4: var m := foe(["snapcase", "trunk", "snapcase", "duffel"][i], at(Vector2(-1.6 + .3 * (i % 2), -3. + i * 2.4), u.bed)); m.state = Monster.STUN; m.stun_for = 99.; m.hp = 90.; m.top_hp = 90.
	await train(-119., 36.); h.move = Vector2.ZERO; go = at(Vector2(3.2, -2.6), 0.); await _steer(go, .5, 1.6, -.1); var k := 0; while k < 150: k += 1; g.yaw = lerp_angle(g.yaw, way + PI + .4, .07); g.pitch = lerpf(g.pitch, -.12, .06); await get_tree().physics_frame
	await secs(2.4)
func _idle() -> void: await secs(.3)
## Several copies, one of whom drives:  --here --host --ride=watch   and   --here --join=x --ride=guest.   Each writes down where the train and everybody on it is, by the one clock.
var _told := 0.
func _say() -> void:
	while true:
		await get_tree().create_timer(0.).timeout; if Train.seen < _told + .2: continue
		_told = snappedf(Train.seen, .2); var s := Train.state(_told); var who := ""; for o in g.heroes.values(): who += " %s=%s" % [o.title, "%.2f,%.2f,%.2f" % [o._local.x, o._local.y, o._local.z] if o.aboard else "off"]
		print("LINE %.1f x %.2f v %.2f why %s driver %s notch %d sets %d%d%d%s" % [_told, s.x if s.x != INF else 999., s.y, Train.piece.why, g.seats[Train.driver].name if g.seats.has(Train.driver) else "-", Train.notch, Train.sets.halt, Train.sets.points, Train.sets.pace, who])
func _watch() -> void:
	safe(); _say(); put(at(Vector2(5., 5.), Arena.u.floor + .05)); safe()
	if Net.is_host(): await secs(5.5); Train.it._put({gone = false, t = Net.now(), x = -119., v = 25., to = 25., a = 0., why = "sent"})
	await secs(float(Net.args.get("long", 30)))
func _guest() -> void:
	tr = Train.it; _say(); safe(); await secs(1.); await lever(0); safe(); await press(); await secs(.6); check("the host has heard of the lever", Train.sets.halt == 1); await lever(1); safe(); await press(); await secs(.9); check("and of the points", Train.sets.points == 1 or Train.busy(Net.now()), Train.sets)
	put(at(Vector2(2.6, -4.5), Arena.u.floor + .05), across()); safe(); var t := await until(func(): safe(); return now().y < .01 and now().x != INF and absf(now().x - 6.6) < .1, 34.); check("it stops for the guest too", now().y < .01, "after %.0f s" % t); await secs(1.); h.move = Vector2(0, -1); await secs(.42); h.move = Vector2.ZERO; await secs(.3); check("on board", h.aboard)
	h.look = along(); g.yaw = along(); h.position = Train.world(Vector3(-.1, Train.FLOOR + .02, 1.5), Train.felt); h._local = Train.local(h.position, Train.felt); await secs(.4); await press(); await secs(.5); check("the host gives the handle", h.driving(), Train.driver)
	for i in 3: tr.steer(1., 1.); tr.steer(0., 1.); await secs(.3)
	check("and hears the notches", Train.notch == 6 and Train.piece.why == "n6", Train.piece); await secs(float(Net.args.get("ride_on", 9.))); check("still on it", h.aboard and h.driving(), now())
	for i in 6: tr.steer(-1., 1.); tr.steer(0., 1.); await secs(.1)
	await until(func(): return now().y < .01, 12.); check("and it stops again", now().y < .01); tr.use(h); await secs(.6); check("let go", Train.driver == 0); await secs(1.)
## The one lever on the platform, and the two in the cab.
func _cabin() -> void:
	tr = Train.it; tr.reset(); safe(); g.hud._lines.clear(); Train.piece = Train._away(Net.now() + 500.); put(at(Vector2(4.4, .9), Arena.u.floor + .05), across() - .25); g.pitch = -.14; await secs(.6); await photo("k_far"); await lever(0); g.pitch = -.2; await secs(.4); await photo("k_desk")
	Train.sets.pace = 0; await train(90., 11.); Train.side = 0.
	for q in [["k_front", 1.6, 0.], ["k_route", 2., 1.3], ["k_speed", 2.8, 1.3], ["k_back", 2.6, .5]]:
		h.aboard = true; h.position = Train.world(Vector3(-.25, Train.FLOOR + .02, q[1]), Train.felt); h._local = Train.local(h.position, Train.felt); h.velocity = Vector3.ZERO
		for i in 24: g.yaw = facing(Train.heading(h.position, Net.now())) + q[2]; h.look = g.yaw; g.pitch = -.3; safe(); await get_tree().process_frame
		g.hud._lines.clear(); await photo(q[0])
	through = true
