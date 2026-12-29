extends SceneTree
## godot --headless --path . -s tools/test_pack.gd
var bad := 0
func check(what: String, ok: bool) -> void:
	if not ok: bad += 1
	print("  ok    " if ok else "  FAIL  ", what)
func near(a: float, b: float) -> bool: return absf(a - b) < .001
func fresh() -> Pack: var p := Pack.new(); p.things.clear(); return p
func _init() -> void:
	var p := Pack.new()
	check("starts with 16 cells, a sword and a shield", p.open.size() == 16 and p.things.size() == 2 and p.empty_cells() == 10)
	check("can't overlap", not p.place({id = "apple", level = 1, turns = 0}, Vector2i(2, 1)))
	check("can't hang over the edge", not p.place({id = "queue", level = 1, turns = 1}, Vector2i(3, 4)))
	check("a sword fits once turned", p.place({id = "queue", level = 1, turns = 1}, Vector2i(2, 4)))
	for id in Items.ALL:
		for t in 5:
			var c := Items.cells(id, t); var lo := Vector2i(9, 9); var hi := Vector2i(-9, -9)
			for k in c: lo = lo.min(k); hi = hi.max(k)
			if lo != Vector2i.ZERO or hi + Vector2i.ONE != Items.box(id, t): check("%s turned %d stays in its box" % [id, t], false)
		if Items.cells(id, 4) != Items.cells(id, 0): check(id + " turned four times is itself", false)
		if Items.describe(id, 1).is_empty() or Items.describe(id, 3).is_empty(): check(id + " has a description", false)
	check("every item turns and describes itself", true)
	p = fresh()
	p.place({id = "porter", level = 1, turns = 0}, Vector2i(3, 1)); p.place({id = "file", level = 1, turns = 0}, Vector2i(2, 1)); p.place({id = "file", level = 1, turns = 0}, Vector2i(5, 1))
	check("only the file that touches helps", near(p.stats().swords[0].dmg, 14. * 1.25))
	p.things[2].x = 4
	check("two files add up", near(p.stats().swords[0].dmg, 14. * 1.5))
	check("and are drawn as two threads", p.threads().size() == 2)
	p.things[2].y = 0
	check("corners don't touch", near(p.stats().swords[0].dmg, 14. * 1.25))
	p = fresh(); p.place({id = "tea", level = 1, turns = 0}, Vector2i(2, 1)); p.place({id = "apple", level = 1, turns = 0}, Vector2i(3, 1)); p.place({id = "metronome", level = 1, turns = 0}, Vector2i(2, 3))
	check("tea likes food and a metronome", near(p.stats().timers[0].power, 8.) and near(p.stats().timers[0].every, 6.4))
	p = fresh(); p.place({id = "light", level = 1, turns = 0}, Vector2i(2, 1)); p.place({id = "dirk", level = 1, turns = 0}, Vector2i(3, 1))
	check("travelling light", near(p.stats().swords[0].dmg, 9. * (1. + .02 * 13)))
	check("no sword means fists", fresh().stats().swords[0].id == "")
	p = fresh(); p.place({id = "dirk", level = 2, turns = 0}, Vector2i(2, 1))
	check("level two is half as good again", near(p.stats().swords[0].dmg, 13.5))
	check("twins press together", p.twin({id = "dirk", level = 2, turns = 0}, Vector2i(2, 2)) != null and p.twin({id = "dirk", level = 1, turns = 0}, Vector2i(2, 2)) == null)
	p.stitches = 1
	check("sewing only next to the pack", not p.can_sew(Vector2i(0, 0)) and p.sew(Vector2i(1, 1)) and not p.can_sew(Vector2i(0, 1)))
	var luck := RandomNumberGenerator.new(); luck.seed = 4
	var seen := {}
	for i in 4000: p.offers.clear(); p.roll(10, luck); for o in p.offers: seen[o.id] = true
	check("the shop can offer everything", seen.size() == Items.ALL.size())
	p.offers[2].kept = true; var held: String = p.offers[2].id; p.roll(3, luck)
	check("a kept offer stays", p.offers[2].id == held)
	p.gold = 3; check("rolling costs more each time", p.pay_for_roll(1, luck) and p.pay_for_roll(1, luck) and p.gold == 0 and not p.pay_for_roll(1, luck))
	# trading places, with bags nobody would pack: nothing is lost, nothing overlaps, and what can't be done changes nothing
	var rng := RandomNumberGenerator.new(); rng.seed = 5; var done := 0; var broken := 0; var ids := Items.ALL.keys()
	for n in 3000:
		p = fresh(); for x in Pack.W: for y in Pack.H: if rng.randf() < .8: p.open[Vector2i(x, y)] = true
		for i in 14: p.place({id = ids[rng.randi() % ids.size()], level = 1, turns = rng.randi() % 4}, Vector2i(rng.randi() % 8, rng.randi() % 6))
		if p.things.size() < 2: continue
		var t: Dictionary = p.things[rng.randi() % p.things.size()]; var from := {kind = "pack", x = t.x, y = t.y, turns = t.turns}; var before := p.things.map(func(o): return o.id); before.sort(); p.remove(t); var hand := {id = t.id, level = 1, turns = rng.randi() % 4}; var was := var_to_str(p.things); var ok := p.swap(hand, Vector2i(rng.randi() % 8, rng.randi() % 6), from)
		if not ok: broken += int(var_to_str(p.things) != was); continue
		done += 1; var after := p.things.map(func(o): return o.id); after.sort(); var taken := {}; for o in p.things: for c in p.cells_of(o): broken += int(taken.has(c) or not p.open.has(c)); taken[c] = true
		broken += int(after != before)
	check("3000 bags, %d trades, and nothing lost or on top of anything" % done, done > 150 and broken == 0)
	var A := {id = "file", level = 1}; check("what helps what is what the sums say", Pack.helps(A, {id = "porter", level = 1}) == "+25% damage" and Pack.helps(A, {id = "lid", level = 1}) == "" and Pack.helps({id = "apple", level = 1}, {id = "tea", level = 1}) == "+2 power" and Pack.helps({id = "tape", level = 1}, {id = "dirk", level = 1}) == "12% quicker")
	print("PACK ", "all good" if bad == 0 else "%d failed" % bad); quit(bad)
