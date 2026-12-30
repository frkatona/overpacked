class_name Hands
extends Node
## What the player has in their hands: keys and a mouse, or a controller, whichever was touched last. Everything on the screen that names a button asks here, so it
## changes over by itself. It has to be the last child of the game, because the last one hears of input first.

static var it: Hands
static var pad := false
static var brand := "xbox"      # or play, or switch: what is written on the buttons
static var dev := 0
signal swapped
## A step with the cross or the left stick, again and again while it's held.
signal nudged(way: Vector2i, stick: bool)

const LT := 100                 # the triggers, sent on as buttons once they're half down
const RT := 101
## What can be done: the keys, the mouse button, what the prompt says with a keyboard, and the buttons of a controller. The first button is the one shown.
const DO := {
	move = [[], 0, "WASD", ["LS"]], look = [[], 0, "mouse", ["RS"]], jump = [[KEY_SPACE], 0, "Space", [JOY_BUTTON_A]], dash = [[KEY_SHIFT], 0, "Shift", [JOY_BUTTON_B]], hit = [[], MOUSE_BUTTON_LEFT, "mouse1", [RT, JOY_BUTTON_X]], shield = [[], MOUSE_BUTTON_RIGHT, "mouse2", [LT]],
	plunge = [[KEY_CTRL, KEY_C], 0, "Ctrl", [JOY_BUTTON_Y]], sword = [[KEY_Q], 0, "Q", [JOY_BUTTON_RIGHT_SHOULDER]], guard = [[KEY_E], 0, "E", [JOY_BUTTON_LEFT_SHOULDER]], talk = [[KEY_V], 0, "V", [JOY_BUTTON_LEFT_STICK]], pause = [[KEY_ESCAPE], 0, "Esc", [JOY_BUTTON_START]],
	yes = [[KEY_ENTER, KEY_KP_ENTER, KEY_SPACE], 0, "Enter", [JOY_BUTTON_A]], no = [[KEY_ESCAPE], 0, "Esc", [JOY_BUTTON_B]], next = [[KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E], MOUSE_BUTTON_LEFT, "Space", [JOY_BUTTON_A]],
	take = [[], MOUSE_BUTTON_LEFT, "mouse1", [JOY_BUTTON_A]], turn = [[KEY_R], MOUSE_BUTTON_RIGHT, "R", [JOY_BUTTON_X]], back = [[], 0, "", [JOY_BUTTON_B]], roll = [[], 0, "", [JOY_BUTTON_Y]], go = [[], 0, "", [JOY_BUTTON_BACK]], cross = [[], 0, "", ["DP"]], use = [[KEY_F], 0, "F", [JOY_BUTTON_Y]], read = [[KEY_E], 0, "E", [JOY_BUTTON_LEFT_SHOULDER]], grip = [[KEY_R], 0, "R", [JOY_BUTTON_DPAD_UP]]}
const NAMES := {xbox = {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", LT: "LT", RT: "RT", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_START: "Menu", JOY_BUTTON_BACK: "View", JOY_BUTTON_DPAD_UP: "Up"}, play = {JOY_BUTTON_A: "Cross", JOY_BUTTON_B: "Circle", JOY_BUTTON_X: "Square", JOY_BUTTON_Y: "Triangle", JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1", LT: "L2", RT: "R2", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_START: "Options", JOY_BUTTON_BACK: "Share", JOY_BUTTON_DPAD_UP: "Up"},
	switch = {JOY_BUTTON_A: "B", JOY_BUTTON_B: "A", JOY_BUTTON_X: "Y", JOY_BUTTON_Y: "X", JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R", LT: "ZL", RT: "ZR", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_START: "+", JOY_BUTTON_BACK: "-", JOY_BUTTON_DPAD_UP: "Up"}}
const INKS := {xbox = {JOY_BUTTON_A: "3cb84c", JOY_BUTTON_B: "e8443c", JOY_BUTTON_X: "3c84f0", JOY_BUTTON_Y: "f4b41c"}, play = {JOY_BUTTON_A: "8cb4ff", JOY_BUTTON_B: "ff6470", JOY_BUTTON_X: "ff94d8", JOY_BUTTON_Y: "4ce0b0"}, switch = {}}
var _down := {}
var _way := Vector2i.ZERO
var _wait := 0.
var _wandered := 0.
var _deaf := 0.

func _enter_tree() -> void: it = self
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(func(d: int, on: bool):
		if on: _name(d)
		elif pad and d == dev: _now(false))
func _name(d: int) -> void: brand = brand_of(Input.get_joy_name(d))
static func brand_of(n: String) -> String:
	n = n.to_lower()
	for k in ["playstation", "ps3", "ps4", "ps5", "dualshock", "dualsense", "sony"]: if n.contains(k): return "play"
	for k in ["nintendo", "switch", "joy-con", "joycon", "pro controller"]: if n.contains(k): return "switch"
	return "xbox"
func _now(p: bool, d := 0) -> void:
	if p and (d != dev or not pad): dev = d; _name(d)
	if p == pad: return
	pad = p; _wandered = 0.; _deaf = .35; swapped.emit()
func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton:
		if e.pressed and e.button_index < LT: _now(true, e.device)
	elif e is InputEventJoypadMotion:
		if absf(e.axis_value) > .5: _now(true, e.device)
		for q in [[JOY_AXIS_TRIGGER_LEFT, LT], [JOY_AXIS_TRIGGER_RIGHT, RT]]:
			if e.axis != q[0]: continue
			var was: bool = _down.get(q[1], false); var on: bool = e.axis_value > (.3 if was else .5)
			if on != was: _down[q[1]] = on; var b := InputEventJoypadButton.new(); b.device = e.device; b.button_index = q[1]; b.pressed = on; get_viewport().push_input.call_deferred(b)
	elif e is InputEventKey or e is InputEventMouseButton:
		if e.pressed: _now(false)
	elif e is InputEventMouseMotion and pad and _deaf <= 0.: _wandered += e.screen_relative.length() if e.screen_relative != Vector2.ZERO else e.relative.length(); if _wandered > 24.: _now(false)   # a knock on the table is not a hand on the mouse
func _process(dt: float) -> void:
	_deaf -= dt; _wandered = maxf(0., _wandered - dt * 60.); var by := false
	var w := Vector2i(int(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_RIGHT)) - int(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_LEFT)), int(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_DOWN)) - int(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_UP)))
	if w == Vector2i.ZERO: var s := stick(true); if s.length() > .5: by = true; w = Vector2i(int(signf(s.x)), 0) if absf(s.x) > absf(s.y) else Vector2i(0, int(signf(s.y)))
	if w != _way:
		_way = w; _wait = .38; if w != Vector2i.ZERO: nudged.emit(w, by)
	elif w != Vector2i.ZERO:
		_wait -= dt; if _wait <= 0.: _wait = .1; nudged.emit(w, by)

## One of the sticks, without the wobble in the middle.
static func stick(left: bool) -> Vector2:
	var v := Vector2(Input.get_joy_axis(dev, JOY_AXIS_LEFT_X if left else JOY_AXIS_RIGHT_X), Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y if left else JOY_AXIS_RIGHT_Y)); var l := v.length()
	return Vector2.ZERO if l < .2 else v / l * minf(1., (l - .2) / .75)
## Whether this is the moment something is pressed.
static func hit(e: InputEvent, what: String) -> bool:
	var a: Array = DO[what]
	if e is InputEventKey: return e.pressed and not e.echo and e.physical_keycode in a[0]
	if e is InputEventMouseButton: return e.pressed and a[1] > 0 and e.button_index == a[1]
	return e is InputEventJoypadButton and e.pressed and int(e.button_index) in a[3]
# What a controller does to the hands: a jolt, or something that goes on for as long as it's said again.
static var shaking := true
static var _jolt := Vector3.ZERO  # how much, how much, and until when
static var _again := 0.
static var shaken := Vector2.ZERO # the last that was asked for, for the tests
static func buzz(weak: float, strong: float, long: float) -> void: _jolt = Vector3(weak, strong, Time.get_ticks_msec() / 1000. + long); _shake(weak, strong, long)
static func hum(weak: float, strong: float) -> void:
	var t := Time.get_ticks_msec() / 1000.; if t < _again: return
	_again = t + .06; if t < _jolt.z: weak = maxf(weak, _jolt.x); strong = maxf(strong, _jolt.y)
	_shake(weak, strong, .13)
static func _shake(weak: float, strong: float, long: float) -> void: if pad and shaking: shaken = Vector2(weak, strong); Input.start_joy_vibration(dev, clampf(weak, 0., 1.), clampf(strong, 0., 1.), long)
## Which way an arrow, or W, A, S or D, points; nowhere for any other key.
static func arrow(e: InputEventKey) -> Vector2i: return {KEY_UP: Vector2i.UP, KEY_W: Vector2i.UP, KEY_DOWN: Vector2i.DOWN, KEY_S: Vector2i.DOWN, KEY_LEFT: Vector2i.LEFT, KEY_A: Vector2i.LEFT, KEY_RIGHT: Vector2i.RIGHT, KEY_D: Vector2i.RIGHT}.get(e.physical_keycode, Vector2i.ZERO)
static func held(what: String) -> bool:
	var a: Array = DO[what]
	for k in a[0]: if Input.is_physical_key_pressed(k): return true
	if a[1] > 0 and Input.is_mouse_button_pressed(a[1]): return true
	for b in a[3]: if b is int and (Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_LEFT if b == LT else JOY_AXIS_TRIGGER_RIGHT) > .5 if b >= LT else Input.is_joy_button_pressed(dev, b)): return true
	return false

# The prompts ----------------------------------------------------------------------------------

## What it says on the button.
static func label(what: String) -> String: var a: Array = DO[what]; return ({mouse = "Mouse", mouse1 = "Left mouse", mouse2 = "Right mouse"}.get(a[2], a[2]) if not pad else a[3][0] if a[3][0] is String else NAMES[brand][a[3][0]])
static func wide(what: String) -> int:
	var a: Array = DO[what]
	if not pad: return 9 if a[2].begins_with("mouse") else Px.wide(a[2]) + 6
	return 11 if a[3][0] is String or a[3][0] in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_START, JOY_BUTTON_BACK] else Px.wide(NAMES[brand][a[3][0]]) + 6
static func _disc(on: CanvasItem, p: Vector2, fill: Color) -> void:
	for q in [[0., Look.ink()], [1., fill]]: var i: float = q[0]; on.draw_rect(Rect2(p + Vector2(2, i), Vector2(7, 11 - i * 2)), q[1]); on.draw_rect(Rect2(p + Vector2(1. + i * .0 + (0. if i == 0. else .5), 1. + i), Vector2(9. - (0. if i == 0. else 1.), 9. - i * 2.)), q[1]); on.draw_rect(Rect2(p + Vector2(i, 2), Vector2(11 - i * 2, 7)), q[1])
static func _cap(on: CanvasItem, p: Vector2, w: int, s: String, fill: Color, ink: Color) -> void: on.draw_rect(Rect2(p + Vector2(1, 0), Vector2(w - 2, 11)), Look.ink()); on.draw_rect(Rect2(p + Vector2(0, 1), Vector2(w, 9)), Look.ink()); on.draw_rect(Rect2(p + Vector2(1, 1), Vector2(w - 2, 9)), fill); on.draw_rect(Rect2(p + Vector2(1, 8), Vector2(w - 2, 2)), fill.darkened(.35)); Px.write(on, p + Vector2(3, 2), s, ink)
## Draws one at the height of a line of small letters, and says how much room it took.
static func draw(on: CanvasItem, at: Vector2, what: String) -> int:
	var a: Array = DO[what]; var p := (at - Vector2(0, 3)).round(); var w := wide(what); var pale := Color("fff6e0"); var dark := Color("2a2440"); var ink := Look.ink()
	if not pad:
		if not a[2].begins_with("mouse"): _cap(on, p, w, a[2], pale, ink); return w
		on.draw_rect(Rect2(p + Vector2(1, 0), Vector2(7, 11)), ink); on.draw_rect(Rect2(p + Vector2(0, 1), Vector2(9, 9)), ink); on.draw_rect(Rect2(p + Vector2(1, 1), Vector2(7, 9)), pale); on.draw_rect(Rect2(p + Vector2(4, 1), Vector2(1, 4)), ink); on.draw_rect(Rect2(p + Vector2(1, 5), Vector2(7, 1)), ink)
		if a[2] != "mouse": on.draw_rect(Rect2(p + Vector2(1 if a[2] == "mouse1" else 5, 1), Vector2(3, 4)), Color("ff2c5c"))
		else: on.draw_rect(Rect2(p + Vector2(4, 2), Vector2(1, 2)), Color("ff2c5c"))
		return w
	var b: Variant = a[3][0]
	if b is String:
		if b == "DP": on.draw_rect(Rect2(p + Vector2(3, 0), Vector2(5, 11)), ink); on.draw_rect(Rect2(p + Vector2(0, 3), Vector2(11, 5)), ink); on.draw_rect(Rect2(p + Vector2(4, 1), Vector2(3, 9)), pale); on.draw_rect(Rect2(p + Vector2(1, 4), Vector2(9, 3)), pale); return w
		_disc(on, p, dark); on.draw_rect(Rect2(p + Vector2(2, 2), Vector2(7, 7)), pale); Px.write(on, p + Vector2(3, 3), b[0], ink); return w
	var n: String = NAMES[brand][b]
	if b in [JOY_BUTTON_START, JOY_BUTTON_BACK]:
		_disc(on, p, dark)
		if brand == "switch": Px.write(on, p + Vector2(3, 3), n, pale)
		elif b == JOY_BUTTON_START: for i in 3: on.draw_rect(Rect2(p + Vector2(3, 3 + i * 2), Vector2(5, 1)), pale)
		else: on.draw_rect(Rect2(p + Vector2(3, 3), Vector2(4, 3)), pale, false, 1.); on.draw_rect(Rect2(p + Vector2(5, 5), Vector2(4, 3)), pale)
		return w
	if not b in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y]: _cap(on, p, w, n, dark, pale); return w
	var c: Color = Color(INKS[brand].get(b, "fff6e0"))
	if brand != "play": _disc(on, p, c if brand == "xbox" else dark); Px.write(on, p + Vector2(3, 3), n, Color.WHITE if brand == "xbox" and b != JOY_BUTTON_Y else ink if brand == "xbox" else pale); return w
	_disc(on, p, dark)
	match b:
		JOY_BUTTON_A: for i in 5: on.draw_rect(Rect2(p + Vector2(3 + i, 3 + i), Vector2.ONE), c); on.draw_rect(Rect2(p + Vector2(7 - i, 3 + i), Vector2.ONE), c)
		JOY_BUTTON_B: on.draw_rect(Rect2(p + Vector2(4, 3), Vector2(3, 5)), c); on.draw_rect(Rect2(p + Vector2(3, 4), Vector2(5, 3)), c); on.draw_rect(Rect2(p + Vector2(4, 4), Vector2(3, 3)), dark)
		JOY_BUTTON_X: on.draw_rect(Rect2(p + Vector2(3, 3), Vector2(5, 5)), c); on.draw_rect(Rect2(p + Vector2(4, 4), Vector2(3, 3)), dark)
		JOY_BUTTON_Y: for i in 5: on.draw_rect(Rect2(p + Vector2(5 - (i + 1) / 2, 3 + i), Vector2(1 + 2 * ((i + 1) / 2), 1)), c); on.draw_rect(Rect2(p + Vector2(5, 5), Vector2(1, 1)), dark); on.draw_rect(Rect2(p + Vector2(4, 6), Vector2(3, 1)), dark)
	return w
static func _bits(text: String) -> Array:
	var out := []
	for i in text.split("{").size():
		var s := text.split("{")[i]
		if i == 0: out.append([s, ""]); continue
		var q := s.split("}"); out.append(["", q[0]]); out.append([q[1], ""])
	return out.filter(func(b): return b[0] != "" or b[1] != "")
## A line of small letters with buttons in it: "{jump} Jump". align: 0 from the left, 1 round the middle, 2 to the right of a point.
static func line(on: CanvasItem, at: Vector2, text: String, c: Color, align := 0, edge: Variant = null) -> void:
	var x := at.x - long(text) * align / 2.
	for b in _bits(text):
		if b[1] != "": x += draw(on, Vector2(x, at.y), b[1])
		else: Px.write(on, Vector2(x, at.y), b[0], c, 1, 0, edge); x += b[0].length() * 6
static func long(text: String) -> int:
	var n := 0; for b in _bits(text): n += wide(b[1]) if b[1] != "" else b[0].length() * 6
	return n
## The same in plain words, for the tests.
static func plain(text: String) -> String:
	var s := ""; for b in _bits(text): s += "[%s]" % label(b[1]) if b[1] != "" else str(b[0])
	return s
