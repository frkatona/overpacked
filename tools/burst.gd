extends Node
## Looks at effects one at a time:  -- --lab --solo --burst --dir=...
func _ready() -> void:
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.phase == 0: await get_tree().process_frame
	var g := get_tree().current_scene; await get_tree().create_timer(.5).timeout; g.ready_up(true); await get_tree().create_timer(.5).timeout; g._queue = [{at = 1e9, kind = "snapcase"}]; g.hud._banner_age = 9.; g.hud._clue_age = 99.; var h: Hero = g.me(); h.fresh(Vector3(12.6, .05, 1.6)); g.yaw = 1.55; g.pitch = -.06; await get_tree().create_timer(.4).timeout
	var at := Vector3(10., 1., 1.); var tries := {plain = func(p): pass, soft = func(p): p.explosiveness = .9, late = func(p): p.emitting = false; p.restart(), aabb = func(p): p.visibility_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18)), local = func(p): p.local_coords = true}
	for n in tries:
		Fx.burst(g, at, "gold", 12, 5., .35); var p: CPUParticles3D = g.get_child(g.get_child_count() - 1); tries[n].call(p); var seen := []
		for i in 10: await get_tree().process_frame; if i in [1, 4, 9]: seen.append("%s emitting %s" % [p.get_instance_id() != 0, p.emitting])
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/b_%s.png" % [Net.args.dir, n]); print("BURST ", n, " ", seen, " class ", p.get_class(), " mesh ", p.mesh, " amount ", p.amount, " curve ", p.scale_amount_curve, " min ", p.scale_amount_min, " at ", p.global_position); await get_tree().create_timer(.9).timeout
	get_tree().quit()
