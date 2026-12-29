class_name Pack
extends RefCounted
## One player's backpack, bench, purse and shop. Nothing here draws or talks to the network, so it can be tested by itself.

const W := 8
const H := 6
const BENCH := 8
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
	var s := {hp = 100., regen = 0., speed = 1., jump = 1., jumps = 1, plunge = 1., glide = false, pull = 1.6, gold = 0, interest = 0, stitches = 0, revive = 0., all = 1., swords = [], shields = [], timers = []}
	for t in things:
		var it: Dictionary = Items.ALL[t.id]
		var up := Items.power(t.level)
		var has: Dictionary = it.get("has", {})
		s.hp += has.get("hp", 0.) * up; s.regen += has.get("regen", 0.) * up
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
	return s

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
func keep() -> Dictionary: return {open = open.keys(), things = things.duplicate(true), bench = bench.duplicate(true), gold = gold, stitches = stitches, offers = offers.duplicate(true), reroll = reroll}
static func from_kept(d: Dictionary) -> Pack:
	var p := Pack.new(); var known := func(t: Variant) -> bool: return t is Dictionary and Items.ALL.has(t.get("id", ""))
	p.open.clear(); for c in d.get("open", []): p.open[Vector2i(c)] = true
	p.things.clear(); for t in d.get("things", []): if known.call(t): p.place(t, Vector2i(t.x, t.y))
	var b: Array = d.get("bench", []); for i in BENCH: p.bench[i] = b[i].duplicate() if i < b.size() and known.call(b[i]) else null
	p.gold = d.get("gold", 12); p.stitches = d.get("stitches", 0); p.reroll = d.get("reroll", 1); p.offers = d.get("offers", []).map(func(o): return o.duplicate() if known.call(o) else null); return p

func to_wire() -> Array:
	var out := []
	for t in things: out.append_array([t.id, t.level, t.x, t.y, t.turns])
	return out
