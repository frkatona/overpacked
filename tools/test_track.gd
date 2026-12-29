extends SceneTree
## Track against the old way (filed as it came, shown a fixed moment behind), over made-up lines.   godot --headless --path . -s tools/test_track.gd
var T: GDScript = load("res://scripts/track.gd")
var bad := 0
func _init() -> void:
	for q in [["good line", .03, .004, 0., 0.], ["wifi", .05, .03, .01, 0.], ["bad wifi", .08, .07, .04, 0.], ["bursts", .06, .02, .02, .12]]:
		for every in [1 / 30., .05]:
			var a := run(q, every, -1.); var o := run(q, every, .085 if every < .04 else .1)
			print("TEST %-9s %2d a second: uneven %.2f, was %.2f | stands still %.1f%%, was %.1f%% | %3.0f ms behind, was %3.0f" % [q[0], roundi(1 / every), a[0], o[0], a[1] * 100., o[1] * 100., a[2] * 1000., o[2] * 1000.])
			if a[1] > o[1] + .004 or a[0] > o[0]: bad += 1; print("TEST FAIL")
	var t: RefCounted = T.new(.05); for i in 40: t.note(i * .05)
	for w in [["good at first", t.bars(2.0), 3], ["poor after half a second", t.bars(2.6), 1], ["gone after more", t.bars(3.4), 0]]: print("TEST %s  %s" % ["ok  " if w[1] == w[2] else "FAIL", w[0]]); bad += int(w[1] != w[2])
	print("TEST done, %d wrong" % bad); quit(mini(bad, 1))
## Somebody runs at an even pace. How even do they look?
func run(q: Array, every: float, fixed: float) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = 7; var mail := []; var latest := 0.; var burst := 0.
	for i in int(40. / every):
		if r.randf() < q[3]: continue
		if q[4] > 0. and r.randf() < .01: burst = i * every + q[4] + q[1]
		var at: float = maxf(i * every + q[1] + absf(r.randfn(0., q[2])), burst if i * every + q[1] < burst else 0.)
		if at < latest: continue           # overtaken: ordered, so it is dropped
		latest = at; mail.append([at, i * every])
	var t: RefCounted = T.new(every); var said := []; var was := NAN; var speeds := []; var still := 0; var behind := 0.; var k := 0; var n := 0
	for f in range(int(40. * 120.)):
		var now := f / 120.
		while k < mail.size() and mail[k][0] <= now: said.append([t.note(mail[k][0]) if fixed < 0. else mail[k][0], mail[k][1]]); k += 1
		if said.size() < 2: continue
		var at: float = t.shown(now) if fixed < 0. else now - fixed
		while said.size() > 2 and said[1][0] <= at: said.pop_front()
		var u := clampf((at - said[0][0]) / maxf(.001, said[1][0] - said[0][0]), 0., 1.); var x := lerpf(said[0][1], said[1][1], u)
		if now > 6.: speeds.append((x - was) * 120.); still += int(absf(x - was) < 1e-6); behind += now - x; n += 1
		was = x
	var sum := 0.
	for v in speeds: sum += (v - 1.) * (v - 1.)
	return [sqrt(sum / n), float(still) / n, behind / n]
