extends Node
## The packing table, with a real mouse:  -- --lab --solo --table
var g: Node
var t: PackTable
var bad := 0
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("TABLE ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func mouse(at: Vector2, button := 0, down := false) -> void:
	var to := get_viewport().get_final_transform() * at
	var m := InputEventMouseMotion.new(); m.position = to; m.global_position = to; get_viewport().push_input(m); await get_tree().process_frame
	if button: var b := InputEventMouseButton.new(); b.button_index = button; b.pressed = down; b.position = to; b.global_position = to; get_viewport().push_input(b); await get_tree().process_frame
func click(at: Vector2, button := MOUSE_BUTTON_LEFT) -> void: await mouse(at, button, true); await mouse(at, button, false)
func drag(from: Vector2, to: Vector2, turns := 0) -> void:
	await mouse(from, MOUSE_BUTTON_LEFT, true)
	for i in turns: await click(from, MOUSE_BUTTON_RIGHT)
	await mouse(from.lerp(to, .5)); await mouse(to, MOUSE_BUTTON_LEFT, false); await get_tree().process_frame
func cell(x: int, y: int) -> Vector2: return t._origin() + Vector2(x + .5, y + .5) * PackTable.C
func spot(n: String) -> Vector2: return t._spots[n].get_center()
func stock(ids: Array) -> void: g.pack.offers = ids.map(func(i): return {id = i, kept = false}); await get_tree().process_frame; await get_tree().process_frame
func photo(n: String) -> void: if Net.args.has("dir"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(str(Net.args.dir) + "/" + n + ".png")
func _ready() -> void:
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.phase != 1: await get_tree().process_frame
	g = get_tree().current_scene; g.hud.counter("pack"); t = g.hud.table; var p: Pack = g.pack; for i in 5: await get_tree().process_frame
	p.gold = 60; await stock(["apple", "dirk", "porter", "tea", "queue"])
	await drag(spot("offer0"), cell(5, 1)); check("an apple from the shop into the pack", p.at(Vector2i(5, 1)) != null and p.at(Vector2i(5, 1)).id == "apple" and p.gold == 58 and p.offers[0] == null, p.gold)
	await drag(spot("offer1"), cell(2, 1)); check("a dirk onto its twin makes it better", p.at(Vector2i(2, 1)).level == 2 and p.gold == 55, p.at(Vector2i(2, 1)))
	await drag(spot("offer2"), cell(3, 4), 1); var w: Variant = p.at(Vector2i(3, 4)); check("a sword turned on its side", w != null and w.id == "porter" and w.turns == 1 and p.at(Vector2i(2, 4)) == w and p.at(Vector2i(4, 4)) == w and p.gold == 51, w)
	await drag(spot("offer3"), cell(3, 1)); check("not on top of something else", p.offers[3] != null and p.gold == 51 and t.held == null)
	await drag(spot("offer4"), spot("bench0")); check("a long sword onto the bench", p.bench[0] != null and p.bench[0].id == "queue" and p.gold == 44, p.bench[0])
	await drag(cell(5, 1), cell(5, 3)); check("moving something about", p.at(Vector2i(5, 1)) == null and p.at(Vector2i(5, 3)).id == "apple" and p.gold == 44)
	await drag(cell(5, 3), Vector2(240, 33)); check("dropped nowhere, it goes back", p.at(Vector2i(5, 3)) != null and t.held == null)
	await drag(cell(5, 3), spot("sell")); check("selling", p.at(Vector2i(5, 3)) == null and p.gold == 45, p.gold)
	# trading places
	p.things.clear(); for i in Pack.BENCH: p.bench[i] = null
	p.place({id = "porter", level = 1, turns = 0}, Vector2i(2, 1)); p.place({id = "apple", level = 1, turns = 0}, Vector2i(4, 2)); p.place({id = "file", level = 1, turns = 0}, Vector2i(5, 4)); await get_tree().process_frame
	await mouse(cell(4, 2), MOUSE_BUTTON_LEFT, true); await mouse(cell(5, 4)); await get_tree().process_frame; await photo("swap"); await mouse(cell(5, 4), MOUSE_BUTTON_LEFT, false); check("one thing onto another trades their places", p.at(Vector2i(5, 4)).id == "apple" and p.at(Vector2i(4, 2)).id == "file" and t.held == null and p.things.size() == 3, p.things)
	await drag(cell(5, 4), cell(2, 2)); check("a small one onto a large one: that goes where there's room round it", p.at(Vector2i(5, 4)) != null and p.at(Vector2i(5, 4)).id == "porter" and p.at(Vector2i(2, 2)) != null and p.at(Vector2i(2, 2)).id == "apple", p.things)
	p.things.clear(); p.place({id = "porter", level = 1, turns = 0}, Vector2i(2, 1)); p.place({id = "file", level = 1, turns = 0}, Vector2i(4, 2)); p.place({id = "apple", level = 1, turns = 0}, Vector2i(5, 4)); await get_tree().process_frame
	await drag(cell(2, 1), cell(4, 1)); check("a large one onto a small one takes its space", p.at(Vector2i(4, 1)).id == "porter" and p.at(Vector2i(4, 3)).id == "porter" and p.at(Vector2i(2, 2)) != null and p.at(Vector2i(2, 2)).id == "file", p.things)
	await drag(cell(5, 4), spot("bench9")); check("into the second row of what's set aside", p.bench[9] != null and p.bench[9].id == "apple"); await drag(spot("bench9"), cell(2, 2)); check("from there onto something trades as well", p.at(Vector2i(2, 2)).id == "apple" and p.bench[9].id == "file"); await drag(cell(2, 2), spot("bench9")); check("and the other way round", p.at(Vector2i(2, 2)).id == "file" and p.bench[9].id == "apple")
	await drag(spot("bench9"), spot("bench2")); check("setting aside somewhere else", p.bench[2].id == "apple" and p.bench[9] == null)
	# what does something for what
	p.gold = 60; await stock(["oil", "rivets", "apple", "tape", "tea"]); await mouse(cell(4, 2)); await get_tree().process_frame; await get_tree().process_frame; var who: Array = t._links.map(func(l): return [l.t.id, l.now]); check("pointing at a sword shows what would help it, in the shop as well", who.any(func(q): return q[0] == "oil") and who.any(func(q): return q[0] == "tape") and who.any(func(q): return q[0] == "file") and not who.any(func(q): return q[0] in ["rivets", "tea", "apple"]), who); await photo("links")
	await drag(cell(2, 2), cell(3, 2)); await mouse(cell(3, 2)); await get_tree().process_frame; await get_tree().process_frame; check("and once they touch it says so", t._links.any(func(l): return l.t.id == "porter" and l.now and l.out == "+25% damage"), t._links.map(func(l): return [l.t.id, l.out, l.now])); await photo("touch"); await mouse(spot("offer3"), MOUSE_BUTTON_LEFT, true); await mouse(cell(5, 2)); await get_tree().process_frame; await get_tree().process_frame; check("in the hand, too, before it's put down", t._links.any(func(l): return l.t.id == "porter" and l.now)); await photo("held"); await mouse(Vector2(240, 33), MOUSE_BUTTON_LEFT, false); p.gold = 45
	p.stitches = 1; await click(cell(1, 2)); check("sewing on a space", p.open.has(Vector2i(1, 2)) and p.stitches == 0)
	await click(spot("keep3")); check("keeping an offer", p.offers[3].kept)
	await click(spot("roll")); check("new stock, and what was kept stays", p.gold == 44 and p.offers[3].id == "tape" and p.offers[0] != null, p.gold)
	p.gold = 0; await stock(["cheese", "tea", "tea", "tea", "tea"]); await drag(spot("offer0"), cell(4, 2)); check("nothing without gold", p.gold == 0 and p.offers[0] != null and t.held == null)
	await click(spot("ready")); check("ready starts the round", g.phase == 2, g.phase)
	print("TABLE ", "ALL GOOD" if bad == 0 else "%d FAILED" % bad); get_tree().quit(bad)
