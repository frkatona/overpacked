class_name Pack
extends RefCounted
## One player's backpack, bench, purse and shop. Nothing here draws or talks to the network, so it can be tested by itself.

const W := 8
const H := 6
const BENCH := 14          # places to set things aside: not worn, but kept
const OFFERS := 5
## How likely each rarity is in the shop, by round.
const ODDS := [[80, 20, 0, 0], [70, 27, 3, 0], [58, 33, 9, 0], [47, 36, 16, 1], [38, 37, 22, 3], [32, 36, 26, 6], [27, 34, 29, 10], [23, 32, 31, 14], [20, 30, 32, 18], [18, 28, 32, 22]]

var open := {}           # the cells sewn on so far, as Vector2i -> true
var things: Array = []   # {id, level, x, y, turns}
var bench: Array = []    # {id, level, turns} or null
var gold := 12
var stitches := 0
var offers: Array = []   # {id, kept} or null once sold
var reroll := 1
var skills := {}         # what Mr. Loomis has on file for this one: name -> true (skills.gd)
var points := 1          # to spend on more
var picked := []         # which of the things people have lost are found already: "round place"

func _init() -> void:
	for x in range(2, 6):
		for y in range(1, 5): open[Vector2i(x, y)] = true
	bench.resize(BENCH)
	place({id = "dirk", level = 1, turns = 0}, Vector2i(2, 1))
	place({id = "lid", level = 1, turns = 0}, Vector2i(3, 1))

# The grid ------------------------------------------------------------------------

func cells_of(t: Dictionary) -> Array[Vector2i]:
	var out := Items.cells(t.id, t.turns)
	for i in out.size(): out[i] += Vector2i(t.x, t.y)
	return out
func at(cell: Vector2i) -> Variant:
	for t in things: if cell in cells_of(t): return t
	return null
## Fits when every cell is sewn on and nothing else is there.
func fits(t: Dictionary, where: Vector2i) -> bool:
	for c in Items.cells(t.id, t.turns):
		if not open.has(c + where) or at(c + where) != null: return false
	return true
func place(t: Dictionary, where: Vector2i) -> bool:
	if not fits(t, where): return false
	var kept := t.duplicate(); kept.x = where.x; kept.y = where.y; things.append(kept)
	return true
func remove(t: Dictionary) -> void: things.erase(t)
## What is in the way of this one there, or null if it can't go there whatever is moved.
func in_the_way(t: Dictionary, where: Vector2i) -> Variant:
	var out := []
	for c in Items.cells(t.id, t.turns):
		if not open.has(c + where): return null
		var o: Variant = at(c + where)
		if o != null and not out.any(func(q): return is_same(q, o)): out.append(o)
	return out
## Trading places: where everything in the way of t would go if t went there. from is where t was taken: {kind = "pack", x, y, turns} or {kind = "bench", i}; t itself is in the hand.
## Each moves into the space t has left, as it lies if it can and turned if it can't. What it says is [{t, x, y, turns}] or [{t, i}], and [] if it can't be done.
func swap_plan(t: Dictionary, where: Vector2i, from: Dictionary) -> Array:
	var others: Variant = in_the_way(t, where); if others == null or others.is_empty(): return []
	if from.get("kind") == "bench": return [{t = others[0], i = from.i}] if others.size() == 1 and bench[from.i] == null else []
	if from.get("kind") != "pack": return []
	var free := {}; for c in open: free[c] = true
	for o in things: if not others.any(func(q): return is_same(q, o)): for c in cells_of(o): free.erase(c)
	for c in Items.cells(t.id, t.turns): free.erase(c + where)
	var left := {}; for c in Items.cells(t.id, from.turns): left[c + Vector2i(from.x, from.y)] = true
	others = others.duplicate(); others.sort_custom(func(a, b): return Items.cells(a.id, 0).size() > Items.cells(b.id, 0).size()); return _settle(others, free, left, Vector2i(from.x, from.y) - where)
func _settle(others: Array, free: Dictionary, left: Dictionary, shift: Vector2i) -> Array:
	if others.is_empty(): return []
	var o: Dictionary = others[0]; var tries := []
	for n in 4:
		var turns: int = (int(o.turns) + n) % 4; var cells := Items.cells(o.id, turns)
		for y in H: for x in W:
			var w := Vector2i(x, y); var all_ := true; var in_left := 0
			for c in cells: all_ = all_ and free.has(c + w); in_left += int(left.has(c + w))
			if all_ and in_left > 0: tries.append([n * 100 - in_left * 20 + (w - Vector2i(o.x, o.y) - shift).length(), w, turns])   # as it lies, in as much of the space as it can, and in the same corner
	tries.sort_custom(func(a, b): return a[0] < b[0])
	for q in tries:
		var rest := free.duplicate(); for c in Items.cells(o.id, q[2]): rest.erase(c + q[1])
		var more := _settle(others.slice(1), rest, left, shift)
		if others.size() == 1 or not more.is_empty(): return [{t = o, x = q[1].x, y = q[1].y, turns = q[2]}] + more
	return []
func swap(t: Dictionary, where: Vector2i, from: Dictionary) -> bool:
	var plan := swap_plan(t, where, from); if plan.is_empty(): return false
	for q in plan:
		things = things.filter(func(o): return not is_same(o, q.t))
		if q.has("i"): bench[q.i] = {id = q.t.id, level = q.t.level, turns = q.t.turns}
	for q in plan: if q.has("x"): q.t.x = q.x; q.t.y = q.y; q.t.turns = q.turns; things.append(q.t)
	return place(t, where)
## The same item at the same level under the pointer, which this one can be pressed onto.
func twin(t: Dictionary, cell: Vector2i) -> Variant:
	var o: Variant = at(cell)
	return o if o != null and o.id == t.id and o.level == t.level and t.level < Items.TOP_LEVEL else null
func can_sew(cell: Vector2i) -> bool:
	if stitches < 1 or open.has(cell) or cell.x < 0 or cell.y < 0 or cell.x >= W or cell.y >= H: return false
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]: if open.has(cell + d): return true
	return false
func sew(cell: Vector2i) -> bool:
	if not can_sew(cell): return false
	stitches -= 1; open[cell] = true
	return true
## Items that share an edge with this one.
func touching(t: Dictionary) -> Array:
	var mine := cells_of(t)
	var out := []
	for o in things:
		if o == t: continue
		var theirs := cells_of(o)
		var near := false
		for a in mine:
			for b in theirs: if absi(a.x - b.x) + absi(a.y - b.y) == 1: near = true
		if near: out.append(o)
	return out
func empty_cells() -> int:
	var used := 0
	for t in things: used += Items.cells(t.id, t.turns).size()
	return open.size() - used

# Skills -------------------------------------------------------------------------

func can_learn(id: String) -> bool: return points > 0 and not skills.has(id) and Skills.opens(id, skills)
func learn(id: String) -> bool:
	if not can_learn(id): return false
	points -= 1; skills[id] = true; return true
func forget(id: String) -> bool:
	if not skills.has(id) or not Skills.loose(id, skills): return false
	skills.erase(id); points += 1; return true

# What does something for what ---------------------------------------------------------

const DOES := {dmg = "damage", burn = "burn", crit = "crits", block = "block", ring = "ring", power = "power", time = "quicker", tire = "less tiring", every = "sooner"}
## What a does for b while they touch, in few words, or "" for nothing.
static func helps(a: Dictionary, b: Dictionary) -> String:
	var A: Dictionary = Items.ALL[a.id]; var B: Dictionary = Items.ALL[b.id]; var out := PackedStringArray()
	for g in A.get("gives", []):
		if not g.to in B.tags or not ["sword", "shield", "timer"].any(func(k): return B.has(k)): continue
		var n: float = (g.add if g.has("add") else g.mul) * Items.power(a.get("level", 1)); out.append(("%d%% %s" if n < 0. else "+%d%% %s") % [absi(roundi(n * 100.)), DOES[g.key]] if g.has("mul") or g.key in ["crit", "block"] else "Rings" if g.key == "ring" else "+%d %s" % [roundi(n), DOES[g.key]])
	for g in B.get("per", []): if g.from in A.tags: out.append("+%d %s" % [roundi(g.add * Items.power(b.get("level", 1))), DOES[g.key]])
	return ", ".join(out)

# What it all adds up to ----------------------------------------------------------

## Pairs of items where the first does something for the second, to draw the threads between them.
func threads() -> Array:
	var out := []
	for t in things:
		var it: Dictionary = Items.ALL[t.id]
		for o in touching(t):
			var does := false
			for g in it.get("gives", []): if g.to in Items.ALL[o.id].tags: does = true
			if does: out.append([t, o])
			for g in it.get("per", []): if g.from in Items.ALL[o.id].tags: out.append([o, t])
	return out

func stats() -> Dictionary:
	var better := 1.5 if skills.has("hands") else 1.   # food, for whoever knows how to pack it
	var s := {hp = 100., regen = 0., speed = 1., jump = 1., jumps = 1, plunge = 1., glide = false, pull = 1.6, gold = 0, interest = 0, stitches = 0, revive = 0., all = 1., swords = [], shields = [], timers = []}
	for t in things:
		var it: Dictionary = Items.ALL[t.id]
		var up := Items.power(t.level)
		var has: Dictionary = it.get("has", {})
		var good := better if "food" in it.tags else 1.; s.hp += has.get("hp", 0.) * up * good; s.regen += has.get("regen", 0.) * up * good
		s.speed += has.get("speed", 0.) * (up if has.get("speed", 0.) > 0. else 1.)
		s.jump += has.get("jump", 0.) * up; s.plunge += has.get("plunge", 0.) * up
		s.jumps += has.get("jumps", 0) * t.level
		if has.has("glide"): s.glide = true
		s.pull += has.get("pull", 0.) * up; s.gold += has.get("gold", 0) * t.level
		s.interest += 3 * t.level * has.get("interest", 0); s.stitches += has.get("stitches", 0) * t.level
		if has.has("revive"): s.revive = maxf(s.revive, .4 * up)
		s.all += has.get("light", 0.) * up * empty_cells()
		for kind in ["sword", "shield", "timer"]:
			if not it.has(kind): continue
			var made := {id = t.id, level = t.level, crit = 0., burn = 0., slow = 0., leech = 0., thorns = 0., bash = 1., window = 0., mirror = 1., ring = 0.}
			made.merge(it[kind], true)
			for key in ["dmg", "burn", "leech", "thorns", "power"]: if made.has(key): made[key] *= up
			if kind == "shield": made.block += .06 * (t.level - 1)
			var share := {}
			for o in touching(t):
				var other: Dictionary = Items.ALL[o.id]
				for g in other.get("gives", []):
					if not g.to in it.tags or not made.has(g.key): continue
					if g.has("add"): made[g.key] += g.add * Items.power(o.level)
					else: share[g.key] = share.get(g.key, 0.) + g.mul * Items.power(o.level)
				for g in it.get("per", []): if g.from in other.tags: made[g.key] += g.add * up
			# Shares are added together first, so three nail files are three quarters more and not nearly double.
			for key in share: made[key] *= maxf(.35, 1. + share[key])
			if made.has("block"): made.block = minf(1., made.block)
			s[kind + "s"].append(made)
	for w in s.swords: w.dmg *= s.all
	if s.swords.is_empty(): s.swords.append({id = "", level = 1, dmg = 4., time = .36, reach = 1.7, arc = 100., push = 3., crit = 0., burn = 0., slow = 0., leech = 0.})
	s.skill = skills.duplicate()
	if skills.has("wide"): for w in s.swords: w.reach += .35; w.arc += 30.
	if skills.has("fuse"): for t in s.timers: t.every *= .75; t.power *= 1.3
	if skills.has("coat"): s.hp += 30.
	if skills.has("feet"): s.speed += .1
	if skills.has("second"): s.jumps += 1
	if skills.has("hang"): s.jump += .15
	for g in s.shields: _guarded(g)
	return s

## What the skills do for whatever is held up between you and a blow, a shield or a blade.
func _guarded(g: Dictionary) -> void:
	if skills.has("arm"): g.tire *= .65
	if skills.has("eye"): g.window += .06
	if skills.has("bristle"): g.thorns += 14.

# The purse and the shop -----------------------------------------------------------

func income(round_number: int) -> int:
	var s := stats()
	return 7 + mini(round_number, 8) + s.gold + mini(s.interest, gold / 5)
func price(id: String) -> int: return Items.ALL[id].cost
func roll(round_number: int, luck: RandomNumberGenerator) -> void:
	var was := offers.duplicate()
	offers.clear()
	for i in OFFERS:
		if i < was.size() and was[i] != null and was[i].kept: offers.append(was[i]); continue
		var odds: Array = ODDS[clampi(round_number - 1, 0, ODDS.size() - 1)]
		var n := luck.randi_range(1, 100)
		var rare := 0
		while n > odds[rare]: n -= odds[rare]; rare += 1
		var pool := Items.ALL.keys().filter(func(k): return Items.ALL[k].rare == rare)
		offers.append({id = pool[luck.randi_range(0, pool.size() - 1)], kept = false})
func pay_for_roll(round_number: int, luck: RandomNumberGenerator) -> bool:
	if gold < reroll: return false
	gold -= reroll; reroll += 1; roll(round_number, luck)
	return true
func sell(t: Dictionary) -> int:
	var n := Items.worth(t.id, t.level); gold += n
	return n

# Over the wire, and into a new game --------------------------------------------------

## Everything, for a candle to keep, and back again. What a later version has never heard of is left out.
func keep() -> Dictionary: return {open = open.keys(), things = things.duplicate(true), bench = bench.duplicate(true), gold = gold, stitches = stitches, offers = offers.duplicate(true), reroll = reroll, skills = skills.duplicate(), points = points, picked = picked.duplicate()}
static func from_kept(d: Dictionary) -> Pack:
	var p := Pack.new(); var known := func(t: Variant) -> bool: return t is Dictionary and Items.ALL.has(t.get("id", ""))
	p.open.clear(); for c in d.get("open", []): p.open[Vector2i(c)] = true
	p.things.clear(); for t in d.get("things", []): if known.call(t): p.place(t, Vector2i(t.x, t.y))
	var b: Array = d.get("bench", []); for i in BENCH: p.bench[i] = b[i].duplicate() if i < b.size() and known.call(b[i]) else null
	p.gold = d.get("gold", 12); p.stitches = d.get("stitches", 0); p.reroll = d.get("reroll", 1); p.points = d.get("points", 1); p.picked = d.get("picked", []).duplicate(); for k in d.get("skills", {}): if Skills.ALL.has(k): p.skills[k] = true
	p.offers = d.get("offers", []).map(func(o): return o.duplicate() if known.call(o) else null); return p

func to_wire() -> Array:
	var out := []
	for t in things: out.append_array([t.id, t.level, t.x, t.y, t.turns])
	return out
