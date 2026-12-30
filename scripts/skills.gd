class_name Skills
## What Mr. Loomis has on file: four ways of going about things, six forms in each. Only data and the rules for filling them in, like items.gd; what each does is in hero.gd, pack.gd (stats) and game.gd, under its name here.
##
## at     its place in the branch: -1 left, 0 middle, 1 right; and how far down
## from   any one of these has to be filled in first; the last of a branch also wants four of the others
## text   what it does        lore   what is said about it

const WAYS := [{id = "many", name = "Crowds", says = "Hits many at once", ink = "coral"}, {id = "firm", name = "Standing firm", says = "Guards and parries", ink = "teal"}, {id = "quick", name = "Getting about", says = "Moves and leaps", ink = "gold"}, {id = "kind", name = "Good company", says = "Helps the others", ink = "pink"}]
const LAST := 4   # how many of a branch before its last one
const ALL := {
	"wide": {name = "Elbow room", way = "many", at = [0, 0], from = [], text = "Your swings reach further and round more of you.", lore = "He asked for the armrest. He took the row.", art = "...###.../.##...##./#.......#/.....#..#/....##..#/...##...#/..##...#./.##...#../##......."},
	"ring": {name = "Ring out", way = "many", at = [-1, 1], from = ["wide"], text = "The end of a string in time sends a ring through everything near.", lore = "Struck once for porters, twice for regret.", art = "..#####../.#.....#./#..###..#/#.#...#.#/#.#.#.#.#/#.#...#.#/#..###..#/.#.....#./..#####.."},
	"pop": {name = "Chain reaction", way = "many", at = [1, 1], from = ["wide"], text = "Luggage you burst hurts whatever stands beside it.", lore = "Contents may have shifted. So may the neighbours.", art = "#...#...#/.#..#..#./..#...#../....#..../##.###.##/....#..../..#...#../.#..#..#./#...#...#"},
	"quake": {name = "Heavy landing", way = "many", at = [-1, 2], from = ["ring"], text = "Plunges hit harder, and much further round.", lore = "The platform has asked him to use the stairs.", art = "....#..../....#..../..#.#.#../...###.../....#..../........./.#.....#./#.#####.#/........."},
	"fuse": {name = "Short fuses", way = "many", at = [1, 2], from = ["pop"], text = "Whatever goes off by itself does so sooner, and harder.", lore = "Do not check fireworks. Do not ask how we know.", art = "......#.#/.....#.../....#..#./..###..../.#####.../#######../#######../.#####.../..###...."},
	"thunder": {name = "All stations", way = "many", at = [0, 3], from = ["quake", "fuse"], text = "Every fifth blow in time brings thunder down on everything near you.", lore = "Calling at everywhere, whether it likes it or not.", art = ".....##../....##.../...##..../..#####../....##.../...##..../..##...../.##....../.#......."},
	"coat": {name = "A thicker coat", way = "firm", at = [0, 0], from = [], text = "+30 health.", lore = "It was her mother's. It has been in worse than this.", art = ".##...##./####.####/#########/#.#####.#/#.#####.#/..#####../..#####../..#####../..##.##.."},
	"arm": {name = "Firm arm", way = "firm", at = [-1, 1], from = ["coat"], text = "Blocking tires you a third less, and you walk faster behind it.", lore = "She held a door shut for eleven years once.", art = "#########/#...#...#/#...#...#/#########/#...#...#/#...#...#/.#..#..#./..#.#.#../....#...."},
	"eye": {name = "A good eye", way = "firm", at = [1, 1], from = ["coat"], text = "More time to parry.", lore = "He can tell a hatbox's mood by its hinges.", art = "........./..#####../.#.....#./#..###..#/#..###..#/#..###..#/.#.....#./..#####../........."},
	"bristle": {name = "Bristles", way = "firm", at = [-1, 2], from = ["arm"], text = "Whatever bites your guard is hurt by it.", lore = "Handle with care, it says, and doesn't say whose.", art = "#...#...#/.#..#..#./..#####../..#####../#########/..#####../..#####../.#..#..#./#...#...#"},
	"answer": {name = "A short answer", way = "firm", at = [1, 2], from = ["eye"], text = "For three seconds after a parry you hit half as hard again.", lore = "No.", art = "#########/#.......#/#.##.##.#/#.......#/#.#####.#/#.......#/#########/..##...../.#......."},
	"still": {name = "Still here", way = "firm", at = [0, 3], from = ["bristle", "answer"], text = "Once a round, the blow that would have put you down doesn't.", lore = "Returned to sender. The sender had moved.", art = "...###.../...###.../...###.../#########/#########/...###.../...###.../...###.../...###..."},
	"feet": {name = "Light feet", way = "quick", at = [0, 0], from = [], text = "You run a tenth faster.", lore = "She left at thirteen, and at some speed.", art = "...##..../...##..../...##..../...##..../...####../...######/#..######/.#......./#.#######"},
	"again": {name = "Off again", way = "quick", at = [-1, 1], from = ["feet"], text = "You can dash again a third sooner.", lore = "It's only running away if you stop.", art = "#...#..../##..##.../###.###../#########/#########/###.###../##..##.../#...#..../........."},
	"second": {name = "Second wind", way = "quick", at = [1, 1], from = ["feet"], text = "One more jump in the air.", lore = "Gravity was informed in writing.", art = "....#..../...###.../..#####../.##.#.##./....#..../...###.../..#####../.##.#.##./....#...."},
	"start": {name = "Running start", way = "quick", at = [-1, 2], from = ["again"], text = "The first blow after a dash hits two thirds harder.", lore = "Mind the gap. Then use it.", art = ".......##/......##./#....##../.#..##.../###.#..../.###...../..###..../.#..#..../#........"},
	"hang": {name = "Hang time", way = "quick", at = [1, 2], from = ["second"], text = "You jump higher, and hit a third harder in the air.", lore = "Birds have complained.", art = "#.......#/##.....##/###...###/.###.###./..#####../...###.../....#..../........./..#####.."},
	"slip": {name = "Slipstream", way = "quick", at = [0, 3], from = ["start", "hang"], text = "Dashing goes through luggage, hurts it, and is ready again at once.", lore = "The 11:40 does the same, and nobody gave it a form.", art = "........./######.../......#../.########/........#/#########/......#../.######../........."},
	"lunch": {name = "Shared lunch", way = "kind", at = [0, 0], from = [], text = "What heals you heals more, and half of it friends nearby as well.", lore = "She cut it in two, and took the larger half, and said so.", art = "........./..#####../.#######./#########/........./#########/.#######./#########/........."},
	"hands": {name = "Good hands", way = "kind", at = [-1, 1], from = ["lunch"], text = "Friends get up twice as fast beside you. Food in your pack is worth half as much again.", lore = "One glove. It has always been enough.", art = "..#.#.#../..#.#.#../..#.#.#.#/..#####.#/#.#######/#########/.########/..######./...####.."},
	"cheer": {name = "Well done", way = "kind", at = [1, 1], from = ["lunch"], text = "A parry heals you, and everybody near you.", lore = "He has said it aloud twice. Both times to a filing cabinet.", art = "........./.##...##./####.####/#########/#########/.#######./..#####../...###.../....#...."},
	"march": {name = "In step", way = "kind", at = [-1, 2], from = ["hands"], text = "You and everybody near you hit an eighth harder.", lore = "Left, left, and nobody was left.", art = "....#####/....#...#/....#...#/....#...#/....#...#/.####.###/#####.###/#####.##./.###....."},
	"lee": {name = "In your lee", way = "kind", at = [1, 2], from = ["cheer"], text = "Blows do an eighth less to you and everybody near you.", lore = "Stand behind her. Everybody does.", art = "....#..../..#####../.#######./#########/#...#...#/....#..../....#..../....#.#../....##..."},
	"encore": {name = "Once more", way = "kind", at = [0, 3], from = ["march", "lee"], text = "The end of a string in time gives everybody near quick hands and feet, and heals them.", lore = "Everybody up. It isn't as if there's another train.", art = "....#..../....#..../...###.../#########/.#######./..#####../..#####../.##...##./#.......#"},
}

static func of(way: String) -> Array: return ALL.keys().filter(func(k): return ALL[k].way == way)
static func opens(id: String, has: Dictionary) -> bool:
	var q: Dictionary = ALL[id]; if not q.from.is_empty() and not q.from.any(func(f): return has.has(f)): return false
	return q.at[1] < 3 or of(q.way).filter(func(k): return k != id and has.has(k)).size() >= LAST
static func why_not(id: String, has: Dictionary) -> String:
	if opens(id, has): return ""
	var q: Dictionary = ALL[id]; if q.at[1] == 3: return "Wants four others from %s first" % WAYS.filter(func(w): return w.id == q.way)[0].name
	return "Comes after %s" % " or ".join(q.from.map(func(f): return ALL[f].name))
## Whether it can be taken back without leaving something up in the air.
static func loose(id: String, has: Dictionary) -> bool:
	var rest := has.duplicate(); rest.erase(id); return rest.keys().all(func(k): return ALL[k].way != ALL[id].way or opens(k, rest))
