extends SceneTree
## What the networking works out without a network: codes in messages, and the way back after a crash.   godot --headless --path . -s tools/test_net.gd
var bad := 0
func check(what: String, ok: bool, more: Variant = "") -> void: print("TEST %s  %s  %s" % ["ok  " if ok else "FAIL", what, more]); bad += int(not ok)
func _init() -> void: _all.call_deferred()
func _all() -> void:
	var N: Node = root.get_node("Net"); var K := ConfigFile.new()
	for q in [["PX4T9", "PX4T9"], ["  PX4T9\n", "PX4T9"], ["come on in, it's PX4T9!", "PX4T9"], ["PLANET", ""], ["https://x.com/aPX4T9b", ""], ["P0OI1", ""], ["MX4T9", ""], ["", ""]]: check("a code in '%s'" % q[0].strip_edges(), N.code_in(q[0]) == q[1], N.code_in(q[0]))
	K.set_value("last", "code", "PX4T9"); K.set_value("last", "at", 1000.)
	check("after a crash the way back is offered", N.kept_code(K, 1300.) == "PX4T9"); check("but not an hour later", N.kept_code(K, 4600.) == ""); check("nor with a clock put back", N.kept_code(K, 10.) == ""); check("nor when there is none", N.kept_code(ConfigFile.new(), 10.) == "")
	N.last_code = "PX4T9"; N._not_there = false; N.stay_out(); check("no tries while the player does something else", N.coming_back == 0)
	print("TEST done, %d wrong" % bad); quit(mini(bad, 1))
