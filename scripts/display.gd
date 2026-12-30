class_name Display
## The window. The picture is drawn in whole points of the screen, as many times enlarged as still leaves 480 by 270 of them, so a larger or wider window shows more and never a blurred or uneven one.
## Here is that sum, done again whenever the window changes, and what the player can choose, and what is remembered.

const LEAST := Vector2i(480, 270)
const SIZES := [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]
static func start(w: Window) -> void:
	w.min_size = LEAST; fit(w); w.size_changed.connect(fit.bind(w)); if Net.args.has("lab"): return
	var f := ConfigFile.new(); f.load(Net.cfg); vsync(f.get_value("me", "vsync", true)); if f.get_value("me", "full", false): full(w, true); return
	var s: Variant = f.get_value("me", "window", null); if s is Vector2i: put(w, s)
	w.size_changed.connect(func(): if w.mode == Window.MODE_WINDOWED: _keep("window", w.size))
static func times(w: Window) -> int: return maxi(1, mini(w.size.x / LEAST.x, w.size.y / LEAST.y))
static func fit(w: Window) -> void: var s := (w.size / times(w)).max(LEAST); if w.content_scale_size != s: w.content_scale_size = s
static func _keep(k: String, v: Variant) -> void: var f := ConfigFile.new(); f.load(Net.cfg); f.set_value("me", k, v); f.save(Net.cfg)
static func is_full(w: Window) -> bool: return w.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
static func full(w: Window, on: bool) -> void: w.mode = Window.MODE_FULLSCREEN if on else Window.MODE_WINDOWED; if not Net.args.has("lab"): _keep("full", on)
static func vsync(on: bool) -> void: DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if on else DisplayServer.VSYNC_DISABLED)
static func has_vsync() -> bool: return DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
static func room(w: Window) -> Rect2i: return DisplayServer.screen_get_usable_rect(w.current_screen)
static func put(w: Window, s: Vector2i) -> void: var r := room(w); s = s.clamp(LEAST, r.size); w.size = s; w.position = r.position + (r.size - s) / 2
static func step(w: Window, d: int) -> void:
	if is_full(w): full(w, false)
	var fit := SIZES.filter(func(s): return s.x <= room(w).size.x and s.y <= room(w).size.y); if fit.is_empty(): return
	var at := 0; for i in fit.size(): if fit[i].x <= w.size.x: at = i
	put(w, fit[posmod(at + d, fit.size())])
static func says(w: Window) -> String: return "%dx%d" % [w.size.x, w.size.y]
static func drawn(w: Window) -> String: var v := w.get_visible_rect().size; return "Rendered at %d x %d, scaled %dx" % [v.x, v.y, times(w)]
