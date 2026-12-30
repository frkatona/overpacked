class_name Items
## Everything that can go in a backpack. Only data, so that balancing the game means changing this file.
##
## size   the cells it takes up, as rows of text: # is a cell, . is not
## tags   what other items look for when they touch it
## has    what it does by being packed
## gives  what it does to each item of a tag that touches it: add is added, mul is a share more (or less)
## per    what it gets itself for each item of a tag that touches it
## text   a rule that the numbers don't say
## lore   something said about it, which does nothing: it stands at the very bottom of the card, leaning
## sword, shield, timer   what makes it a sword, a shield, or something that goes off by itself every few seconds

const RARITY := ["Common", "Fine", "Rare", "Heirloom"]
const RARITY_COLOR := [Color("b9b3a6"), Color("6fb7a8"), Color("8f8be0"), Color("f0b24a")]
const TOP_LEVEL := 3

const ALL := {
	# Swords: time is seconds per swing, reach in metres, arc in degrees, push in metres a second.
	"dirk": {name = "Travel Dirk", size = ["#", "#"], cost = 3, rare = 0, tags = ["sword"], sword = {dmg = 9., time = .30, reach = 2.3, arc = 110., push = 3.}, lore = "Small, quick, easy to pack."},
	"porter": {name = "Porter's Sword", size = ["#", "#", "#"], cost = 4, rare = 0, tags = ["sword"], sword = {dmg = 14., time = .40, reach = 2.7, arc = 120., push = 4.}, lore = "Dependable, and used to luggage."},
	"brolly": {name = "Brolly Blade", size = ["#", "#", "#", "#"], cost = 6, rare = 1, tags = ["sword"], sword = {dmg = 14., time = .42, reach = 2.9, arc = 110., push = 5.}, has = {glide = 1}, text = "Hold jump in the air to glide."},
	"ember": {name = "Ember Brand", size = ["#", "#", "#"], cost = 6, rare = 1, tags = ["sword"], sword = {dmg = 13., time = .42, reach = 2.7, arc = 120., push = 4., burn = 5.}, lore = "Sets luggage alight."},
	"hatpin": {name = "The Hatpin", size = ["#", "#", "#", "#"], cost = 6, rare = 1, tags = ["sword"], sword = {dmg = 11., time = .26, reach = 3.3, arc = 55., push = 2., slow = .4}, lore = "Long and narrow. Pinned monsters are slow."},
	"spear": {name = "The Boathook", size = ["#", "#", "#", "#", "#"], cost = 8, rare = 2, tags = ["sword"], sword = {dmg = 16., time = .48, reach = 4.1, arc = 42., push = 5.}, text = "Reaches further than any other. Thrusts in every grip but two swords.", lore = "There is no boat. He would rather you didn't ask."},
	"queue": {name = "Queue Cutter", size = ["#", "#", "#", "#"], cost = 7, rare = 2, tags = ["sword"], sword = {dmg = 25., time = .55, reach = 3.2, arc = 160., push = 6.}, lore = "One wide swing for the whole line."},
	"corkscrew": {name = "Corkscrew", size = [".#.", ".#.", "###", ".#."], cost = 9, rare = 2, tags = ["sword"], sword = {dmg = 20., time = .46, reach = 2.9, arc = 120., push = 4., leech = 2.}, lore = "A twist of it does you good."},
	"splitter": {name = "Trunk Splitter", size = ["##", "##", "##", "##"], cost = 10, rare = 3, tags = ["sword"], sword = {dmg = 50., time = .82, reach = 3.4, arc = 150., push = 11.}, lore = "Slow. It only needs to land once."},

	# Shields: block is the share of damage stopped, tire how fast blocking wears you out.
	"lid": {name = "Pan Lid", size = ["##", "##"], cost = 3, rare = 0, tags = ["shield"], shield = {block = .7, tire = 1.}, lore = "It was this or the pan."},
	"compass": {name = "Compass Shield", size = ["##", "##"], cost = 5, rare = 1, tags = ["shield"], shield = {block = .85, tire = .75}, lore = "Always points at trouble."},
	"thistle": {name = "Thistle Buckler", size = ["##", "##"], cost = 6, rare = 1, tags = ["shield"], shield = {block = .75, tire = .9, thorns = 14.}, lore = "Whatever bites it is sorry."},
	"spring": {name = "Sprung Shield", size = ["##", "##"], cost = 7, rare = 2, tags = ["shield"], shield = {block = .8, tire = .85, bash = 1.4}, text = "Dash with it raised to send luggage flying."},
	"mirror": {name = "Vanity Mirror", size = ["##", "##", "##"], cost = 8, rare = 2, tags = ["shield"], shield = {block = .85, tire = .8, window = .12, mirror = 2.}, text = "Parrying is easier, and shots go back three times as hard."},
	"door": {name = "Cabin Door", size = ["##", "##", "##"], cost = 8, rare = 2, tags = ["shield"], shield = {block = 1., tire = .5}, lore = "Nothing gets through a shut door."},

	# What makes swords and shields better.
	"file": {name = "Nail File", size = ["#"], cost = 3, rare = 0, tags = ["tool"], gives = [{to = "sword", key = "dmg", mul = .25}]},
	"tape": {name = "Grip Tape", size = ["#"], cost = 3, rare = 0, tags = ["tool"], gives = [{to = "sword", key = "time", mul = -.12}]},
	"oil": {name = "Lamp Oil", size = ["#", "#"], cost = 4, rare = 0, tags = ["tool"], gives = [{to = "sword", key = "burn", add = 4.}]},
	"clover": {name = "Lucky Tag", size = ["#"], cost = 4, rare = 1, tags = ["charm"], gives = [{to = "sword", key = "crit", add = .12}]},
	"rivets": {name = "Tin of Rivets", size = ["#"], cost = 3, rare = 0, tags = ["tool"], gives = [{to = "shield", key = "block", add = .08}, {to = "shield", key = "tire", mul = -.2}]},
	"bell": {name = "Desk Bell", size = ["#"], cost = 5, rare = 1, tags = ["charm"], gives = [{to = "shield", key = "ring", add = 1.}], text = "A parry rings out and stuns everything near you."},

	# Food.
	"apple": {name = "Apple", size = ["#"], cost = 2, rare = 0, tags = ["food"], has = {hp = 10., regen = .3}},
	"lunch": {name = "Packed Lunch", size = ["##"], cost = 4, rare = 0, tags = ["food"], has = {hp = 25.}},
	"cheese": {name = "Cheese Wheel", size = ["##", "##"], cost = 7, rare = 1, tags = ["food"], has = {hp = 60., speed = -.04}, lore = "A meal, and a burden."},
	"tea": {name = "Tea Flask", size = ["#", "#"], cost = 5, rare = 0, tags = ["food", "timer"], timer = {kind = "heal", every = 8., power = 6.}, per = [{from = "food", key = "power", add = 2.}]},
	"mustard": {name = "Mustard Pot", size = ["#"], cost = 4, rare = 1, tags = ["food", "timer"], timer = {kind = "flame", every = 4., power = 10.}, per = [{from = "food", key = "power", add = 6.}]},

	# Things that go off by themselves, and things for the journey.
	"rockets": {name = "Fireworks", size = ["#", "#"], cost = 6, rare = 1, tags = ["timer"], timer = {kind = "rocket", every = 6., power = 26.}},
	"metronome": {name = "Metronome", size = ["#", "#"], cost = 6, rare = 2, tags = ["charm"], gives = [{to = "timer", key = "every", mul = -.2}]},
	"boots": {name = "Spring Boots", size = ["##", "##"], cost = 7, rare = 1, tags = ["wear"], has = {jumps = 1}},
	"laces": {name = "Quick Laces", size = ["#"], cost = 3, rare = 0, tags = ["wear"], has = {speed = .07}},
	"feather": {name = "Feather", size = ["#"], cost = 3, rare = 0, tags = ["charm"], has = {jump = .08, plunge = .3}},
	"magnet": {name = "Coin Magnet", size = ["#", "#"], cost = 4, rare = 0, tags = ["tool"], has = {pull = 5., gold = 1}},
	"belt": {name = "Money Belt", size = ["###"], cost = 6, rare = 1, tags = ["charm"], has = {interest = 1}},
	"sewing": {name = "Sewing Kit", size = ["##"], cost = 4, rare = 1, tags = ["tool"], has = {stitches = 1}},
	"aid": {name = "First-Aid Tin", size = ["##"], cost = 7, rare = 2, tags = ["tool"], has = {revive = 1}},
	"light": {name = "Light Traveller", size = ["#"], cost = 5, rare = 2, tags = ["charm"], has = {light = .02}},
}

## The cells an item takes up when turned a number of quarter turns, with the top left one at 0, 0.
static func cells(id: String, turns: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var rows: Array = ALL[id].size
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "#": out.append(Vector2i(x, y))
	var box := Vector2i(rows[0].length(), rows.size())
	for i in posmod(turns, 4):
		for k in out.size(): out[k] = Vector2i(box.y - 1 - out[k].y, out[k].x)
		box = Vector2i(box.y, box.x)
	return out

static func box(id: String, turns := 0) -> Vector2i:
	var b := Vector2i(ALL[id].size[0].length(), ALL[id].size.size())
	return Vector2i(b.y, b.x) if turns % 2 else b

## A second copy pressed onto the first makes everything about it half as good again.
static func power(level: int) -> float: return 1. + .5 * (level - 1)
static func worth(id: String, level: int) -> int: return maxi(1, ALL[id].cost * int(pow(2, level - 1)) / 2)

## What an item does, in words, for the card beside the pointer.
static func describe(id: String, level: int) -> PackedStringArray:
	var it: Dictionary = ALL[id]
	var up := power(level)
	var out := PackedStringArray()
	if it.has("sword"):
		var s: Dictionary = it.sword
		out.append("%d damage, %.1f swings a second" % [roundi(s.dmg * up), 1. / s.time])
		if s.has("burn"): out.append("Burns for %d a second" % roundi(s.burn * up))
		if s.has("slow"): out.append("Slows by %d%%" % roundi(s.slow * 100))
		if s.has("leech"): out.append("Heals %d on every hit" % roundi(s.leech * up))
	if it.has("shield"):
		var s: Dictionary = it.shield
		out.append("Stops %d%% of a blow" % roundi(minf(1., s.block + .06 * (level - 1)) * 100))
		if s.has("thorns"): out.append("Pricks biters for %d" % roundi(s.thorns * up))
	if it.has("timer"):
		var t: Dictionary = it.timer
		out.append({heal = "Heals %d every %.0f s", flame = "A ring of fire for %d every %.0f s", rocket = "A rocket for %d every %.0f s"}[t.kind] % [roundi(t.power * up), t.every])
	var has: Dictionary = it.get("has", {})
	if has.has("hp"): out.append("+%d health" % roundi(has.hp * up))
	if has.has("regen"): out.append("Heals %.1f a second" % (has.regen * up))
	if has.has("speed"): out.append("%+d%% running speed" % roundi(has.speed * (up if has.speed > 0 else 1.) * 100))
	if has.has("jump"): out.append("+%d%% jump, +%d%% plunge damage" % [roundi(has.jump * up * 100), roundi(has.plunge * up * 100)])
	if has.has("jumps"): out.append("+%d jump in the air" % (has.jumps * level))
	if has.has("pull"): out.append("Pulls in coins; +%d gold a round" % (has.gold * level))
	if has.has("interest"): out.append("+1 gold a round for every 5 saved, up to %d" % (3 * level))
	if has.has("stitches"): out.append("+%d stitch a round" % (has.stitches * level))
	if has.has("revive"): out.append("Gets you up again once a round with %d%% health" % roundi(40 * up))
	if has.has("light"): out.append("+%d%% damage for every empty space in your pack" % roundi(has.light * up * 100))
	for g in it.get("gives", []):
		var n: float = g.get("mul", g.get("add", 0.)) * up
		var what: String = {dmg = "%+d%% damage", time = "%d%% faster swings", burn = "burns for %d more", crit = "+%d%% chance to hit twice as hard", block = "stops %d%% more", tire = "%d%% less tiring", ring = "", every = "goes off %d%% sooner"}[g.key]
		if what != "": out.append("Touching %s: %s" % [plural(g.to), what % roundi(absf(n) * (1. if g.key == "burn" else 100.))])
	for g in it.get("per", []): out.append("+%d for each food touching it" % roundi(g.add * up))
	if it.has("text"): out.append(it.text)
	return out

static func lore(id: String) -> String: return ALL[id].get("lore", "")
static func plural(tag: String) -> String: return {sword = "swords", shield = "shields", timer = "items on a timer", food = "food"}.get(tag, tag)
static func colour(id: String) -> Color: return RARITY_COLOR[ALL[id].rare]
