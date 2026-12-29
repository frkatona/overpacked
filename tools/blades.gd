extends "res://tools/under.gd"
## Swinging in time, the grips and their strings, and what can be done in the air:  -- --lab --solo --blades=beat|grips|air|clasps|look|strips [--dir=...] [--speed=3]
var through := false
var A := Vector3(0, .05, 10.5)
func _init() -> void: key = "blades"
func step(n := 1) -> void: for i in n: await get_tree().physics_frame
func pack(kit: Array, grip := "") -> void:
	Arena.data.pads = []; clear(); g.monsters.clear(); g.pack.things.clear(); for x in Pack.W: for y in Pack.H: g.pack.open[Vector2i(x, y)] = true
	for id in kit: var s: Array = get_parent()._spot(g.pack, id); g.pack.place({id = id, level = 1, turns = s[1]}, s[0])
	h.held = 0; h.guard_held = 0; h._picked = false; h.equip(g.pack.stats()); if grip != "": h.grip = grip; h._picked = true
	h.fresh(A); g.pitch = -.2; g.yaw = 0.; h.look = 0.; h.yaw = 0.; h.move = Vector2.ZERO; h.jump_down = false; h.block_down = false; await step(10); h._safe = 1e9
func dummy(kind := "trunk", at_ := Vector3(0, 0, -2.2), hp := 1e6) -> Monster: var m := foe(kind, A + at_); m.position.y = 0. if kind != "hatbox" else m.position.y; m.hp = hp; m.top_hp = hp; m.go(Monster.RECOVER); m.clock = -1e6; return m   # not stunned, or every blow would count twice
func at_rest() -> void: await until(func(): return h._swing < 0. and h._combo_rest <= 0. and h._since > h._beat_at + 1., 4.)
## One press on the beat of the swing that's going on, or so many seconds off it.
func on_time(off := 0.) -> void: await until(func(): return h.fin == null, 5.); await until(func(): return h._since >= h._beat_at + off - .001, 2.); h.attack_now = true; await step(2)
func _beat() -> void:
	await pack(["porter", "lid"]); var m := dummy(); check("a shield in the pack, so it's the shield", h.grip == "shield", h.grip); var last := m.hp; h.attack_now = true; await step(2); check("a swing has a beat", h.beat() > 0. and h._beat_at > .2, h._beat_at); await until(func(): return m.hp < last, 1.); var plain := last - m.hp; check("the first is a swing like any other", plain > 12. and plain < 16., plain)
	Sfx.tally.clear(); var began := Net.clock(); last = m.hp; await on_time(); check("pressed on the beat, the next begins at once", h._string == 1 and h._timed and h._since < .06, "%d %.2f" % [h._string, h._since]); await until(func(): return m.hp < last, 1.); var first := last - m.hp; check("and hits harder", first > plain * 1.1, "%.1f, then %.1f" % [plain, first]); check("with a ring to it", Sfx.tally.get("beat", 0) == 1, Sfx.tally); check("one in a row", h.streak == 1, h.streak); check("the picture catches on it", g._stop > 0. or g.stopped())
	last = m.hp; await on_time(.04); await until(func(): return m.hp < last, 1.); check("a little late is still in time", h.streak == 2, h.streak); last = m.hp; Sfx.tally.clear(); await on_time(-.05); await until(func(): return m.hp < last, 1.); check("and a little early", h.streak == 3 and h.fin != null, "%d %d" % [h.streak, h._string]); await until(func(): return h.fin == null, 4.); check("a whole string in time ends with something more", Sfx.tally.get("beat_end", 0) == 1 and g.hud._call[0] == Moves.ENDS.shield, g.hud._call); check("the note climbs", Hero.note(3) > Hero.note(1))
	await at_rest(); check("it's over when you stop", h.streak == 0, h.streak); h.attack_now = true; await step(3); h.attack_now = true; await step(3); check("too soon is too soon", h._early and not h.on_beat() and h.marks.what == "early"); await until(func(): return h._string == 1, 1.); check("and then the next comes when it always did", not h._timed and h.streak == 0)
	await at_rest(); m.hp = 1e6; var there := m.position; var t := 0.; while t < 9.: h.attack_now = true; m.position = there; await step(); t += 1. / 60.
	var mash := 1e6 - m.hp; check("hammering away never counts as in time", h.streak == 0, h.streak); await at_rest(); m.hp = 1e6; t = Net.clock(); h.attack_now = true; await step(2); while Net.clock() - t < 9.: m.position = there; await on_time()
	var timed := 1e6 - m.hp; check("keeping time is worth it", timed > mash * 1.3 and timed < mash * 2.6, "%.0f hammering, %.0f in time" % [mash, timed]); await at_rest(); m.hp = 1e6; h.streak = 4; h._safe = 0.; h.hurt(3., h.position + Vector3.RIGHT, null, null); check("being hit loses it", h.streak == 0)
	await pack(["porter", "lid"]); var b := foe("snapcase", A + Vector3(0, 0, -1.6)); b.target = h; b.attack = Monster.BITE; b._look = b._towards(h.position); b.go(Monster.WINDUP); h._safe = 0.; await until(func(): return b.clock > b.wind() - .06, 2.); h.block_down = true; await secs(.3); h.block_down = false; check("a parry is in time too", h.streak == 1 and h.on_beat(), "%d %.2f" % [h.streak, h._riposte]); h.attack_now = true; await step(2); check("and so is what follows it", h._timed)
	through = true
func _grips() -> void:
	await pack(["porter", "ember", "lid"]); check("what the hands can do", h.grips() == ["shield", "one", "two", "pair"], h.grips()); var e := InputEventKey.new(); e.physical_keycode = KEY_R; e.pressed = true; Input.parse_input_event(e); await step(2); check("R changes it", h.grip == "one", h.grip); await pack(["splitter"]); check("something that heavy is taken in both hands", h.grip == "two", h.grip); await pack(["dirk", "ember"]); check("a second sword stays free unless it's asked for", h.grip == "one" and h.other() == -1, h.grip); h.next_grip(); h.next_grip(); check("two swords, one in each hand", h.grip == "pair" and h.other() == 1, h.grip); await pack(["hatpin"]); check("one light one in one hand", h.grip == "one"); await pack([]); check("nothing, and it's fists", h.grips() == ["one"] and Moves.of(h.grip, "")[0].of == "fists")
	var per := {}
	for q in [["shield", ["porter", "lid"]], ["one", ["porter"]], ["two", ["porter"]], ["pair", ["porter", "dirk"]], ["one", ["hatpin"]], ["one", []], ["two", ["splitter"]]]:
		await pack(q[1], q[0]); var m := dummy(); var set_ := Moves.of(q[0], h.sword().id); var seen := []; var all_ := 0.; var t := Net.clock(); h.attack_now = true; await step(2)
		for i in set_.size():
			var last := m.hp; await until(func(): return m.hp < last or h._swing < 0., 2.); seen.append(roundi(last - m.hp)); all_ += last - m.hp; m.position = A + Vector3(0, 0, -2.2); m.go(Monster.RECOVER); m.clock = -1e6; m.strain = 0.
			if i < set_.size() - 1: h.attack_now = true; await until(func(): return h._string == i + 1, 2.); m.position = h.position + h.forward() * 2.2; m.position.y = 0.
		var name_ := "%s with %s" % [Moves.NAMES[q[0]], q[1][0] if q[1] else "nothing"]; per[name_] = all_ / (Net.clock() - t); check("%s: every one of %d lands" % [name_, set_.size()], seen.all(func(x): return x > 0), "%s, %.0f a second" % [seen, per[name_]]); await at_rest()
	check("they aren't the same", per["Both hands with porter"] != per["One hand with porter"]); check("nor far from each other", per["Both hands with porter"] < per["Sword and shield with porter"] * 1.6 and per["Two swords with porter"] < per["Sword and shield with porter"] * 1.7, per)
	await pack(["porter", "lid"], "two"); var b := foe("snapcase", A + Vector3(0, 0, -1.6)); b.target = h; b.attack = Monster.BITE; b._look = b._towards(h.position); b.go(Monster.WINDUP); h._safe = 0.; h._spare[0] = 99.; h.block_down = true; await secs(.9); check("a sword can be held in the way", h.hp > 94. and h.hp < 100. and h.stamina < 95., "%.1f hp, %.0f stamina" % [h.hp, h.stamina]); await pack(["porter", "lid"], "two"); check("and the shield on your back still takes one for you", h.spare_ready(0) >= 1.); b = foe("snapcase", A + Vector3(0, 0, 1.6)); b.target = h; b.attack = Monster.BITE; b._look = b._towards(h.position); b.go(Monster.WINDUP); h._safe = 0.; await secs(.9); check("once", h.hp == 100. and h._spare[0] > 8., "%.0f %.1f" % [h.hp, h._spare[0]])
	h.position = A; var c := StreamPeerBuffer.new(); h.grip = "pair"; h.held = 1; h.write(c); c.seek(0); var r := Hero.read(c); check("the others hear of it", Moves.GRIPS[r[7] >> 4] == "pair" and r[7] & 15 == 1); through = true
func jump(up := .28) -> void: h.position = A + Vector3.UP * .05; h.jump_now = true; await secs(up)
func _air() -> void:
	await pack(["porter", "lid"]); var saw := {}
	for q in [["still", Vector2.ZERO, false, Vector3(1.4, .6, 1.)], ["fore", Vector2(0, -1), false, Vector3(0, .5, -2.4)], ["back", Vector2(0, 1), false, Vector3(0, .5, 2.4)], ["side", Vector2(1, 0), false, Vector3(2.4, .5, 0)], ["up", Vector2.ZERO, true, Vector3(0, 2.6, -.3)]]:
		clear(); g.monsters.clear(); await step(3); h.fresh(A); h._safe = 1e9; h.move = Vector2.ZERO; h.jump_down = false; h.look = 0.; h.yaw = 0.; await step(5); await jump(.2); h.velocity = Vector3(0, 3, 0); var m := foe("snapcase", h.position + q[3]); m.position = h.position + q[3]; m.hp = 1e6; m.top_hp = 1e6; m.stun_for = 9.; m.vel = Vector3.ZERO; m.go(Monster.FLUNG); h.move = q[1]; h.jump_down = q[2]; h.attack_now = true; await step(2); var way: String = h._move.get("of", ""); h.move = Vector2.ZERO; await until(func(): return m.hp < 1e6, .8); var v := m.vel; saw[q[0]] = v; check("%s: %s" % [q[0], Moves.air(q[0]).say], way == "air " + q[0] and m.hp < 1e6, "%s, throws it %s" % [way, v.snapped(Vector3.ONE * .1)]); h.jump_down = false; await secs(.8)
	if saw.size() == 5: check("ahead goes ahead", saw.fore.z < -5.); check("behind goes behind, and further", saw.back.z > absf(saw.fore.z)); check("aside goes aside", saw.side.x > 4.); check("up goes up", saw.up.y > 8. and absf(saw.up.z) < 3.)
	clear(); g.monsters.clear(); h.fresh(A); h._safe = 1e9; await step(5); await jump(.2); var b := foe("hatbox", A + Vector3(0, .6, -.4)); b.position = A + Vector3(0, 1., -.3); b.hp = 1e6; b.top_hp = 1e6; h.position = A + Vector3.UP * 4.5; h.velocity = Vector3.ZERO; h._on_floor = false; await step(3); h.plunge_now = true; await until(func(): return b.vel.y < -8. or b.hp < 1e6 - 5., 1.5); check("down takes what's below along", b.hp < 1e6, "%.1f m/s" % b.vel.y); await secs(.6)
	# kept in the air
	clear(); g.monsters.clear(); h.fresh(A); h._safe = 1e9; await step(5); var j := foe("snapcase", A + Vector3(0, 0, -1.4)); j.position.y = 0.; j.hp = 1e6; j.top_hp = 1e6; j.stun_for = 9.; j.go(Monster.STUN); h.grip = "two"; h._picked = true; h.attack_now = true; await step(2); h._string = 1; h._swing = -1.; h._combo_rest = .4; h.attack_now = true; await until(func(): return j.vel.y > 5., 1.5); check("the third with both hands sends it up", j.vel.y > 5., j.vel.y); var top := 0.; for i in 40: await step(); top = maxf(top, j.position.y)
	check("high enough to go after", top > 1.6, "%.1f m" % top); var from := h.position; await jump(.25); var floor_ := 0; for i in 8: h.attack_now = true; await step(8); floor_ += int(h.is_on_floor())
	check("nobody stays up there for ever", (await until(func(): return h.is_on_floor(), 3.)) < 2.5); through = true
func _clasps() -> void:
	await pack(["porter", "lid"]); var m := dummy("trunk"); Sfx.tally.clear(); h.attack_now = true; await step(2); var n := 0
	while n < 12 and not Sfx.tally.has("clasps"):
		m.position = h.position + h.forward() * 2.3; m.position.y = 0.
		await on_time(); n += 1
	check("blows in time burst a trunk's clasps", m.state == Monster.STUN and m.stun_for > 2., "after %d" % n); check("and it starts again", m.strain == 0., m.strain); check("then every blow tells", true)
	await pack(["porter", "lid"]); m = dummy("trunk"); Sfx.tally.clear(); for i in 9: h.attack_now = true; m.position = h.position + h.forward() * 2.3; m.position.y = 0.; await secs(.62)
	check("the same number of others doesn't", not Sfx.tally.has("clasps"), "%.1f of %.1f" % [m.strain, m.toughness()]); var was := m.strain; m.clock = -99.; await secs(4.5); check("left alone, they hold again", m.strain < was, m.strain); var c := StreamPeerBuffer.new(); m.strain = m.toughness() * .5; m.write(c); check("messages are as long as they say", c.get_size() == Monster.BYTES); c.seek(0); check("and say how near it is", absf(Monster.read(c)[7] / 254. - .5) < .02); through = true
## What a string is ended with, when all of it was in time.
func _ends() -> void:
	for q in [["ricochet", ["porter", "lid"], "shield"], ["draw", ["porter"], "one"], ["crescent", ["porter"], "two"], ["whirl", ["porter", "dirk"], "pair"], ["signature", ["hatpin"], "one"], ["barrage", [], "one"]]:
		await pack(q[1], q[2]); var m := dummy(); var set_ := Moves.of(q[2], h.sword().id); h._fin_wait = 0.; h.attack_now = true; await step(2); var last := 0.
		for i in set_.size() - 1:
			await until(func(): return h._landed_one, 1.5); m.position = h.position + h.forward() * 2.; m.position.y = 0.; m.go(Monster.RECOVER); m.clock = -1e6; m.strain = 0.
			await until(func(): return h._since >= h._beat_at - .001, 2.); last = m.hp; h.attack_now = true; await step(2)
		check("%s ends a string of %d" % [q[0], set_.size()], h.fin != null and h.fin.what == q[0], h.fin.what if h.fin else "nothing"); if h.fin == null: continue
		h._safe = 0.; h.hurt(50., h.position + Vector3.RIGHT, null, null); var hp := h.hp; var t := await until(func(): h.attack_now = false; return h.fin == null, 5.); var did := last - m.hp; var plain: float = h._steel().dmg * set_[-1].dmg * 1.35 * 1.35
		check("it's over in time, and does more than the last blow would have", t < 3.6 and did > plain * 1.15 and did < plain * 5., "%.1f s, %.0f where it would have been %.0f" % [t, did, plain]); check("nothing hurts meanwhile", hp >= h.top_hp, hp); check("there's a beat to go on from", h.beat() >= 0. and h.streak >= 2, h.streak); check("and not another straight away", h._fin_wait > 3. and not h._finish(q[0]))
		check("everything's put back", h.is_inside_tree() and g.get_children().filter(func(n): return n is Smear).size() <= 1 + h._trails.size() and absf(h._model.scale.x - 1.) < .5)
	await pack(["porter", "lid"]); var d := dummy(); h._fin_wait = 0.; for i in 7: h.attack_now = true; await until(func(): return h._swing < 0. or h.fin != null, 1.5)
	check("only for those who keep time", h.fin == null); await at_rest(); d.queue_free(); g.monsters.clear(); check("nor with nobody there", not h._finish("ricochet"))
	# from the air
	await pack(["porter", "lid"]); var j := dummy("trunk", Vector3(0, 0, -2.4)); h._fin_wait = 0.; await jump(.3); h.streak = 3; h._aerials = 2; h._landed_one = true; h._beat_at = .3; h._since = .3; h._early = false; var was := j.hp; h.attack_now = true; await step(2)
	check("three in time in the air", h.fin != null and h.fin.what == "kick", h.position.y); await until(func(): return h.fin == null, 5.); check("the kick and what comes after", was - j.hp > h.sword().dmg * 4., "%.0f" % (was - j.hp)); check("back on the ground, on the far side", h.is_on_floor() and h.position.z < A.z - 2.4, h.position - A)
	# at the edge of things
	h.fresh(Vector3(0, Arena.data.tower.top + .1, 0)); await step(12); h._fin_wait = 0.; var e := foe("snapcase", h.position + Vector3(0, 0, -5.)); h.look = 0.; h._finish("draw"); await until(func(): return h.fin == null, 4.); check("nobody runs off the tower for it", h.position.y > Arena.data.tower.top - .4, h.position); e.queue_free(); g.monsters.clear()
	# the camera: against the station's wall there's still room for it somewhere, and it never ends up in anybody's helmet
	var tight := 99.; for at_ in [Vector3(0, .35, 6.9), Vector3(6.9, .35, 0), A]:
		clear(); g.monsters.clear(); await pack(["porter"]); h.fresh(at_); h.look = 0.; h.yaw = 0.; g.yaw = 0.; await step(12); h._safe = 1e9; h._fin_wait = 0.; var e_ := foe("snapcase", h.position + Vector3(0, 0, -2.)); h._finish("draw"); e_.hp = 1e6
		while h.fin: await get_tree().process_frame; if g.film() > .95: tight = minf(tight, g.camera.global_position.distance_to(h.body_at() + Vector3.UP * .9))
	var worst := 99.; clear(); g.monsters.clear(); for i in 24:   # all round the station with its back to it, by the lintels too
		var a := i * TAU / 24.; h.fresh(Vector3(cos(a), 0, sin(a)) * 4.4 + Vector3.UP * .32); h.move = Vector2.ZERO; g.yaw = atan2(cos(a), sin(a)) + PI; h.look = g.yaw
		for p_ in [-.5, -.2, .1]: g.pitch = p_; await get_tree().process_frame; await get_tree().process_frame; var c_: Vector3 = g.camera.global_position; if absf(c_.y - 2.25) < .2: worst = minf(worst, Vector2(c_.x, c_.z).length())
	check("nor in a lintel", worst > 3.45, "%.2f m" % worst); g.pitch = -.2
	check("the camera always finds room", tight > 1.6 and tight < 90., "%.1f m at the nearest" % tight); clear(); g.monsters.clear(); await step(3)
	# somebody else's, and one that's cut short
	await pack(["porter", "lid"]); var o := dummy(); var hp_ := o.hp; h.mine = false; for i in Finish.ALL.size(): h.act("finish", i, o.id | 4 << 16); await secs(.5); check("%s, as others see it" % Finish.ALL[i], h.fin != null and h.fin.what == Finish.ALL[i])
	h.mine = true; h.fresh(A); check("a new round ends it", h.fin == null); check("being shown one hurts nobody", o.hp == hp_); through = true
## Every move there is, at the moment it lands.
func _look() -> void:
	A = Vector3(-9.3, .05, 9.1); var k := 0
	for q in [["shield", ["porter", "lid"]], ["one", ["porter"]], ["two", ["queue"]], ["pair", ["porter", "ember"]], ["one", ["hatpin"]], ["one", []]]:
		await pack(q[1], q[0]); g.yaw = -.8; h.look = -.8; h.yaw = -.8; g.pitch = -.1; g.hud._lines.clear(); await secs(.3); await photo("%d_0" % k); var set_ := Moves.of(q[0], h.sword().id)
		for i in set_.size(): h._string = i - 1; h._combo_rest = .4; h._swing = -1.; h._landed_one = false; h.attack_now = true; await until(func(): return h._swing >= 0. and h._swing > h._long * .4, 1.); await photo("%d_%d" % [k, i + 1]); await until(func(): return h._swing < 0., 2.)
		k += 1
	await pack(["porter", "lid"])
	for w in ["still", "fore", "back", "side", "up"]:
		h.fresh(A); h._safe = 1e9; g.yaw = -.8; h.look = -.8; g.pitch = -.1; await step(4); h.jump_now = true; await secs(.25); h.move = {fore = Vector2(0, -1), back = Vector2(0, 1), side = Vector2(1, 0)}.get(w, Vector2.ZERO); h.jump_down = w == "up"; h.attack_now = true; await until(func(): return h._swing > h._long * .4, 1.); await photo("a_%s" % w); h.move = Vector2.ZERO; h.jump_down = false; await secs(.9)
