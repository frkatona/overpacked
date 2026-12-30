extends Node
## Whether the feet walk as fast as the ground goes by, whatever the hands are doing:  -- --lab --solo --feet [--dir=...]
## For every way of moving: how far the knight went, how far the foot that was down slid along the ground meanwhile (the legs are stiff, so that's the one that goes back as the knight goes on), and how much the legs moved at all.
var g: Node
var h: Hero
var bad := 0
var fair := .7             # the share that slides in an ordinary run, which nobody has minded: nothing else may be worse
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("UNDER ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func secs(s: float) -> void: await get_tree().create_timer(s, false).timeout
func _ready() -> void:
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.phase == 0: await get_tree().process_frame
	g = get_tree().current_scene; await secs(.3); g.pack.things.clear(); g.pack.place({id = "porter", level = 1, turns = 0}, Vector2i(2, 1)); g.pack.place({id = "lid", level = 1, turns = 0}, Vector2i(3, 1)); g.ready_up(true); await secs(.4); h = g.me(); g._queue = [{at = 1e9, kind = "snapcase"}]; h._safe = 1e9
	var A := Vector3(0, .05, 16.); var B := Vector3(1, 0, 0)
	for q in [["running", Vector2(0, -1), "", "shield"], ["ahead behind the shield", Vector2(0, -1), "block", "shield"], ["back behind the shield", Vector2(0, 1), "block", "shield"], ["aside behind the shield", Vector2(1, 0), "block", "shield"], ["ahead behind the blade", Vector2(0, -1), "block", "two"], ["swinging, with a shield", Vector2(0, -1), "swing", "shield"], ["swinging, with one hand", Vector2(0, -1), "swing", "one"], ["swinging, with both", Vector2(0, -1), "swing", "two"], ["standing behind the shield", Vector2.ZERO, "block", "shield"], ["swinging on the spot", Vector2.ZERO, "swing", "shield"]]:
		h.grip = q[3]; h._picked = true; var look: float = atan2(-B.x, -B.z); var way: Vector3 = Vector3(q[1].x, 0, q[1].y).rotated(Vector3.UP, look); h.fresh(A - way * 3.5); h._safe = 1e9; g.yaw = look; h.look = look; h.yaw = look; h.block_down = q[2] == "block"; h.move = q[1]; await secs(.7)
		var gone := 0.; var slid := 0.; var ways := []; var was := h.position; var feet := _feet(); var t := 0.
		while t < 1.1:
			if q[2] == "swing" and not h.swinging(): h.attack_now = true
			await get_tree().process_frame; await get_tree().process_frame; t += get_process_delta_time() * 2.; var now := _feet(); var d := h.body_at() - was; d.y = 0.; gone += d.length(); was = h.body_at()
			var by := []; for i in 2: var s: Vector3 = now[i] - feet[i]; s.y = 0.; by.append(s.length())
			slid += by.min(); feet = now; ways.append(h._n.LegL.rotation.x if absf(q[1].x) < .5 else h._n.LegL.rotation.z)
		if Net.args.has("dir"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [Net.args.dir, q[0].replace(" ", "_").replace(",", "")])
		h.block_down = false; h.move = Vector2.ZERO; var swing: float = ways.max() - ways.min()
		if q[0] == "running": fair = slid / gone
		if q[1] != Vector2.ZERO: check(q[0], swing > .5 and slid < gone * (fair + .06), "went %.1f m, the foot that was down slid %.1f, the legs swung %.2f" % [gone, slid, swing])
		elif q[2] == "block": check(q[0], swing < .1, "the legs swung %.2f" % swing)
		else: check(q[0], swing > .3 and h.stance.going < 2., "the legs swung %.2f, walking %.1f" % [swing, h.stance.going])
		await secs(.4)
	print("UNDER ", "ALL GOOD" if bad == 0 else "%d FAILED" % bad); get_tree().quit(bad)
## Where the soles are in the yard, worked out from the figure in the studio.
func _feet() -> Array:
	var turn := Basis(Vector3.UP, h.yaw); var out := []
	for n in ["LegL", "LegR"]: var leg: Node3D = h._n[n]; var p: Vector3 = h._model.get_parent().global_transform.affine_inverse() * (leg.global_transform * Vector3(0, -.5, 0)); out.append(h.body_at() + turn * p)
	return out
