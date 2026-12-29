extends "res://tools/under.gd"
## The knight standing about, running, falling and ending strings, one picture after another:  -- --lab --solo --show=idle|move|ends|foes --dir=... [--only=draw]
var A := Vector3(-9.3, .05, 9.1)
var n := 0
var through := false
func _init() -> void: key = "show"
func step(k := 1) -> void: for i in k: await get_tree().physics_frame
func shot(name_ := "") -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [Net.args.dir, name_ if name_ else Net.args.show, n]); n += 1
func pack(kit: Array, grip := "") -> void:
	Arena.data.pads = []; clear(); g.monsters.clear(); g.pack.things.clear(); for x in Pack.W: for y in Pack.H: g.pack.open[Vector2i(x, y)] = true
	for id in kit: var s: Array = get_parent()._spot(g.pack, id); g.pack.place({id = id, level = 1, turns = s[1]}, s[0])
	h.held = 0; h.guard_held = 0; h._picked = false; h.equip(g.pack.stats()); if grip != "": h.grip = grip; h._picked = true
	h.fresh(A); g.pitch = -.12; h.move = Vector2.ZERO; h.look = 0.; h.yaw = 0.; g.yaw = 2.5; await step(10); h._safe = 1e9; g.hud._banner_age = 99.; g.hud._clue_age = 99.
func _idle() -> void:
	for q in [["shield", ["porter", "lid"], ["knock", "scan", "shoulder"]], ["one", ["porter"], ["toss", "twirl"]], ["two", ["splitter"], ["plant", "stretch"]], ["pair", ["porter", "ember"], ["cross"]], ["one", [], ["box", "hitch"]]]:
		await pack(q[1], q[0])
		for f in q[2]:
			h.stance.fidget = f; h.stance._f = 0.
			for i in 6: await secs(Stance.LONG[f] / 7.); await shot("idle")
	through = true
func _move() -> void:
	await pack(["porter", "lid"]); g.yaw = -PI * .5
	h.look = 0.; h.move = Vector2(0, -1); for i in 8: await step(4); await shot("move")
	h.move = Vector2.ZERO; for i in 4: await step(4); await shot("move")
	h.jump_now = true; h.jump_down = true; for i in 5: await step(5); await shot("move")
	h.jump_now = true; for i in 7: await step(6); await shot("move")
	h.position = A + Vector3.UP * 9.; h.velocity = Vector3.ZERO; h._safe = 1e9; for i in 12: await step(7); await shot("move")
	h.dash_now = true; for i in 4: await step(3); await shot("move")
	through = true
func _ends() -> void:
	for q in [["ricochet", "shield", ["porter", "lid"]], ["draw", "one", ["porter"]], ["crescent", "two", ["splitter"]], ["whirl", "pair", ["porter", "ember"]], ["barrage", "one", []], ["signature", "one", ["hatpin"]], ["kick", "shield", ["porter", "lid"]]]:
		if Net.args.has("only") and Net.args.only != q[0]: continue
		await pack(q[2], q[1]); n = 0; g.yaw = 0.; h.fresh(A); h.look = 0.; h.yaw = 0.; g.yaw = 0.; await step(4)
		for at_ in [Vector3(0, 0, -3.2), Vector3(1.6, 0, -4.6), Vector3(-1.7, 0, -5.)]: var m := foe(["snapcase", "trunk", "duffel"][int(absf(at_.x))], A + at_); m.position.y = 0.; m.hp = 1e5; m.top_hp = 1e5; m.go(Monster.RECOVER); m.clock = -1e6
		await secs(.5)
		if q[0] == "kick": h.jump_now = true; await secs(.25)
		h._fin_wait = 0.; h.streak = 3; check(q[0] + " begins", h._finish(q[0])); var k := 0
		while h.fin and k < 40: await secs(Finish.LONG[q[0]] / 12.); await shot(q[0]); k += 1
		check(q[0] + " ends", h.fin == null); await secs(.4)
	through = true
func _foes() -> void:
	await pack(["porter", "lid"]); h.fresh(A + Vector3(0, 0, 3.)); h.visible = false; var all_ := []; var row := A + Vector3(0, 0, -1.6)
	for k in ["snapcase", "purse", "hatbox", "duffel", "hamper", "trunk"]: var m := foe(k, row); all_.append(m); m.yaw = PI
	for part in 3:   # standing, going, and about to
		for j in 8:
			for s_ in 7:
				h._safe = 1e9; g.yaw = 0.; g.pitch = -.05; g.hud._lines.clear(); for i in 6: var m: Monster = all_[i]; m.position = row + Vector3([-2.5, -1.4, -.3, .8, 2.1, 3.9][i], 0. if i != 2 else 1.1, 0); m.yaw = PI + .5; m.vel = Vector3(0, 0, 3.) if part == 1 else Vector3.ZERO; m.state = Monster.CHASE if part < 2 else Monster.WINDUP; m.attack = Monster.BITE; m.clock = 5. if part < 2 else j / 8. * m.wind()
				await get_tree().process_frame
			await shot("foes")
	through = true
## The knight on the menus.
func _menu() -> void:
	var p := Poser.new(); g.hud.add_child(p); p.position = Vector2(90, 0)
	for q in Poser.P: p.strike_pose(q); await secs(.45); await shot("menu"); await secs(.4); await shot("menu")
	through = true
## The cover for the shop's page, 315 by 250 in the corner of the picture.
class Cover extends Control:
	func _draw() -> void:
		var ink := Look.ink(); draw_rect(Rect2(0, 0, 315, 250), Cut.c("gold")); for y in 32: for x in 40: var r := clampf((x * 8. - 60. - y * 3.) / 90., 0., 1.) * 3.4; if r > .5: draw_circle(Vector2(x * 8 + (4 if y % 2 else 0), y * 8), r, Color(ink, .55))
		draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(150, 0), Vector2(62, 250), Vector2(0, 250)]), Cut.c("coral")); draw_line(Vector2(151, -2), Vector2(62, 252), ink, 9.); draw_line(Vector2(151, -2), Vector2(62, 252), Cut.c("pale"), 5.)
class Name extends Control:
	func _draw() -> void: Cut.word(self, Vector2(9, 32), "Overpacked", 5, 17., 1., 0., -.045); draw_rect(Rect2(0, 226, 315, 24), Look.ink()); draw_rect(Rect2(0, 225, 315, 2), Cut.c("gold")); Px.write(self, Vector2(157, 234), "Lost luggage. One to four players.", Cut.c("pale"), 1, 1)
func _cover() -> void:
	var l := CanvasLayer.new(); l.layer = 95; add_child(l); var c := Cover.new(); l.add_child(c); var p := Poser.new(); l.add_child(p); p.position = Vector2(38, -9); p.strike_pose("welcome"); var t := Name.new(); l.add_child(t); await secs(1.); await shot("cover"); through = true
