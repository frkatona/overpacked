class_name Loft
extends Node3D
## THE CHOIR LOFT at Deacon Possum's, beside the Upper Room: instruments. Twenty-five hens in tune, a possum's tail with no notes on it at all, eight pieces of luggage, a washing line, a hotel where every guest knows
## one note, and an angel who writes down what is played and plays it again.
## Everybody in the game hears it. A note goes to the others with the moment it was struck, by the clock they all share, and sounds there a little later, always by the same little: so what they hear has the player's time in
## it and not the network's. What goes round (the hotel, and what the angel kept) is worked out on every copy from that clock and sounds at the same moment for all, which is what one should play along with.
## Where everything is comes from loft.json, by tools/make_loft.py; the sounds are from tools/make_loft_sounds.py, and are in tune.

static var D: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://loft.json"))
const NAMES := {hens = "Play the Henarmonium", tail = "Play the Possum's Tail", drums = "Play the Baggage Claim", line = "Play the Washing Line", hotel = "Wake the Grand Hotel", angel = "See the Recording Angel"}
enum {HENS, TAIL, DRUMS, LINE, HOTEL}
const VOICES := {HENS: ["hen", [48, 60, 72, 84], .3], TAIL: ["tail", [48, 60, 72, 84], .5], DRUMS: ["drum", [], .8], LINE: ["line", [36, 48, 60, 72, 84], .62], HOTEL: ["guest", [60, 72, 84], .42]}
const NOTES := ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
const SCALES := [["Major", [0, 2, 4, 5, 7, 9, 11]], ["Minor", [0, 2, 3, 5, 7, 8, 10]], ["Dorian", [0, 2, 3, 5, 7, 9, 10]], ["Mixolydian", [0, 2, 4, 5, 7, 9, 10]], ["Harmonic", [0, 2, 3, 5, 7, 8, 11]], ["Pentatonic", [0, 2, 4, 7, 9]], ["Blues", [0, 3, 5, 6, 7, 10]]]
const SPEEDS := [72, 84, 96, 108, 120, 138, 160]
const TAPE := 16.            # beats the angel writes down at a time
const TAPES := 4
const STEPS := 16; const ROWS := 8
const VIBRATO := .38         # how far the possum goes either way, in semitones

var deacon: Deacon
var game: Node
var model: Node3D
var stalls := {}
# What the room is set to, the same for everybody
var scale_ := 0; var root := 0; var speed := 3; var t0 := 0.; var straight := true
var pegs := PackedByteArray()
var tapes := []              # {start, who, events: [{b, inst, on, pitch, vel, key}]}, once each is whole
var taking := {}             # the one being written: {start, who, events}
var tickets_for := {}        # round -> whether the company's been paid for
# What sounds
var voices := []             # {p, key, inst, pitch, level, want, age, held}
var due := []                # notes of the others, waiting for their moment: [when, from, inst, on, pitch, vel, t]
var lag := {}                # peer -> how much later I hear them than they played
var log_ := []               # what has sounded here, for the tests: [when, from, inst, pitch, on]
var last_by := {}            # peer -> beat they last played on
var _was_beat := 0.
var _step := -1
var _here := false
var _asked := false
var _jam := 0.
var _rng := RandomNumberGenerator.new()

static func inside(p: Vector3) -> bool: return Deacon.room_of(p) == 3
func setup(d: Deacon) -> void:
	deacon = d; game = d.game; model = load("res://models/loft.glb").instantiate(); Look.dress(model, false); add_child(model); _rng.randomize(); _fresh_room()
	for c in D.cabs: stalls[c.id] = {hens = Hens, tail = Tail, drums = Drums, line = Lines, hotel = Hotel, angel = Angel}[c.id].new(d, c, self)
	for n in ["hen", "tail"]: for s in VOICES[HENS][1]: var w: AudioStreamWAV = Sfx._all["%s_%d" % [n, s]]; w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_begin = 0; w.loop_end = int(roundf(w.get_length() * w.mix_rate))
	for i in 44: var p := AudioStreamPlayer3D.new(); p.unit_size = 9.; p.max_distance = 60.; p.attenuation_filter_cutoff_hz = 20500; add_child(p); voices.append({p = p, key = "", inst = 0, pitch = 0., level = 0., want = 0., age = 0., held = false, gain = 1.})
func _fresh_room() -> void:
	scale_ = 0; root = 0; speed = 3; t0 = 0.; straight = true; tapes.clear(); taking = {}; pegs.resize(STEPS * ROWS); pegs.fill(0); _asked = false; tickets_for.clear()
	for q in [[0, 0], [4, 2], [6, 4], [8, 5], [12, 4], [14, 2]]: pegs[q[1] * STEPS + q[0]] = 1   # somebody left a few lights on

# Time and pitch ------------------------------------------------------------------------------------------------------

func bpm() -> float: return SPEEDS[speed]
func beat(t := -1.) -> float: return ((Net.now() if t < 0. else t) - t0) * bpm() / 60.
func when(b: float) -> float: return t0 + b * 60. / bpm()
## The n-th step of the room's scale, counted from the C or whatever it is below middle C.
func degree(n: int, from := 60) -> int: var s: Array = SCALES[scale_][1]; return from + root + int(s[posmod(n, s.size())]) + 12 * floori(float(n) / s.size())
func in_scale(p: int) -> bool: return posmod(p - root, 12) in SCALES[scale_][1]
static func name_of(p: float) -> String: var n := roundi(p); return "%s%d" % [NOTES[posmod(n, 12)], floori(n / 12.) - 1]
func key_name() -> String: return "%s %s" % [NOTES[root], SCALES[scale_][0]]

# Sounding ----------------------------------------------------------------------------------------------------------------

func place_of(inst: int, pitch: float) -> Vector3:
	match inst:
		HENS: return stalls.hens.at(clampf((pitch - 66.) * .16, -2.2, 2.2), 2., 1.2)
		TAIL: return stalls.tail.at(0, 1.8, 2.)
		DRUMS: var q: Array = D.drums[clampi(int(pitch), 0, 7)]; return stalls.drums.at(q[0], q[1], q[2])
		LINE: return stalls.line.at(clampf((pitch - 57.) * .06, -1.2, 1.2), 1.7, 1.6)
		_: return stalls.hotel.at(0, 2.9, 1.9)
func _start(key: String, inst: int, pitch: float, vel: float) -> void:
	var set_: Array = VOICES[inst]; var hold := inst in [HENS, TAIL]; var best: Dictionary = {}
	for v in voices: if v.key == key and v.held: v.held = false; v.want = 0.
	for v in voices: if not v.p.playing: best = v; break
	if best.is_empty(): for v in voices: if best.is_empty() or int(v.held) * 100. + v.level - v.age * .1 < int(best.held) * 100. + best.level - best.age * .1: best = v
	var near := 0; if inst != DRUMS: near = set_[1].reduce(func(a, b): return a if absf(a - pitch) <= absf(b - pitch) else b)
	var p: AudioStreamPlayer3D = best.p; p.stream = Sfx._all["%s_%d" % [set_[0], int(pitch) if inst == DRUMS else near]]; p.pitch_scale = 1. if inst == DRUMS else pow(2., (pitch - near) / 12.); p.global_position = place_of(inst, pitch); best.merge({key = key, inst = inst, pitch = pitch, base = near, want = vel, level = 0. if hold else vel, age = 0., held = hold, gain = set_[2], rest = pitch, still = 0., vib = 0., turn = 0.}, true)
	p.volume_db = linear_to_db(maxf(.0001, best.level * best.gain * Sfx.sound)); p.play()
	if inst == HENS: Sfx.play("peck", p.global_position, .25 * vel, pow(2., (pitch - 66.) / 24.))
func _stop(key: String) -> void: for v in voices: if v.key == key and v.held: v.held = false; v.want = 0.
func sounding(inst: int) -> Array: return voices.filter(func(v): return v.inst == inst and v.p.playing and (v.held if inst in [HENS, TAIL] else v.age < .25)).map(func(v): return v.pitch)
func _tend(dt: float) -> void:
	for v in voices:
		if not v.p.playing: continue
		v.age += dt
		if not v.inst in [HENS, TAIL]: continue
		v.level = move_toward(v.level, v.want, dt * (1. / .018 if v.want > v.level else 1. / .11)); var wob := .16 * smoothstep(.3, .9, v.age) * sin(v.age * 34.) if v.inst == HENS else 0.
		if v.inst == TAIL and v.has("to"): v.pitch = lerpf(v.pitch, v.to, 1. - exp(-dt * 45.)); wob = _vibrato(v, dt)
		v.p.pitch_scale = pow(2., (v.pitch + wob - v.base) / 12.); v.p.volume_db = linear_to_db(maxf(.0001, v.level * v.gain * (1. + .3 * wob if v.inst == TAIL else 1.) * Sfx.sound)); if not v.held and v.level <= .001: v.p.stop()
## A note that stays where it is begins to tremble, as a singer's does: not at once, wider and a little quicker the longer it's held, and no more as soon as the glove goes on to another. In semitones; v.vib is how much of it
## there is and v.turn where in its swing it is, by which the jaw goes too (Tail.show_).
func _vibrato(v: Dictionary, dt: float) -> float:
	var rest: float = lerpf(v.get("rest", v.to), v.to, 1. - exp(-dt * 7.)); v.rest = rest; v.still = v.get("still", 0.) + dt if absf(v.to - rest) < .3 else 0.
	var want := smoothstep(.28, 1.1, v.still); v.vib = move_toward(v.get("vib", 0.), want, dt * (9. if want < v.get("vib", 0.) else 3.)); v.turn = v.get("turn", 0.) + dt * TAU * lerpf(4.9, 5.7, v.vib) if v.vib > 0. else 0.
	return VIBRATO * v.vib * sin(v.turn)
## One thing somebody has done on an instrument. on: 1 struck, 0 let go. Whatever goes on and on (the tail) says 1 again and again.
func _do(from: String, inst: int, on: bool, pitch: float, vel: float) -> void:
	var key := "%s:%d:%d" % [from, inst, 0 if inst == TAIL else roundi(pitch)]; log_.append([Net.now(), from, inst, pitch, on]); if log_.size() > 600: log_ = log_.slice(300)
	if inst == TAIL and on:
		for v in voices: if v.key == key and v.held: v.to = pitch; v.want = vel; return
	if on:
		if inst == DRUMS and int(pitch) == 2: for v in voices: if v.inst == DRUMS and int(v.pitch) == 3: v.p.stop()   # the lid shuts the birdcage
		_start(key, inst, pitch, vel); if inst == TAIL: for v in voices: if v.key == key and v.held: v.to = pitch
		for s in stalls.values(): s.struck(inst, pitch)
	else: _stop(key)
## By whoever stands at it here: it sounds at once, and the others are told when.
func play(inst: int, on: bool, pitch: float, vel := .8) -> void:
	var t := Net.now(); _do("me", inst, on, pitch, vel); _note_down("me", inst, on, pitch, vel, t); if on: last_by[Net.id()] = beat(t)
	game.did("note", inst | int(on) << 3 | clampi(roundi(vel * 31.), 0, 31) << 4 | clampi(roundi(pitch * 16.), 0, 2047) << 9, roundi(t * 1000.))
func heard(peer: int, what: String, a: int, b: int) -> void:
	if what == "loft": _become(a & 15, a >> 4, b / 1000., str(peer)); return
	var t := b / 1000.; var now := Net.now(); var late := clampf(now - t, 0., 1.); var l: float = lag.get(peer, .1); lag[peer] = clampf(maxf(l, late + .035), .06, .5)
	due.append([t + lag[peer], str(peer), a & 7, bool(a >> 3 & 1), (a >> 9 & 2047) / 16., (a >> 4 & 31) / 31.]); _note_down(str(peer), a & 7, bool(a >> 3 & 1), (a >> 9 & 2047) / 16., (a >> 4 & 31) / 31., t); if a >> 3 & 1: last_by[peer] = beat(t)

# The angel's cylinders ------------------------------------------------------------------------------------------------------

func _note_down(from: String, inst: int, on: bool, pitch: float, vel: float, t: float) -> void:
	for q in [taking] + tapes.slice(-1):   # one that has just been finished may still get what was on its way
		if q.is_empty(): continue
		var b: float = beat(t) - q.start; if b < -.2 or b >= TAPE - .05: continue
		if q.has("done"): q.raw.append({b = b, inst = inst, on = on, pitch = pitch, vel = vel, from = from}); q.events = _smooth(q.raw)
		else: q.raw.append({b = b, inst = inst, on = on, pitch = pitch, vel = vel, from = from})
		return
## What was played, as the angel would have it: put on the nearest sixteenth if asked, everything as long as it was, and nothing left hanging.
func _smooth(raw: Array) -> Array:
	var out := []; var open := {}; var all_ := raw.duplicate(true); all_.sort_custom(func(a, b): return a.b < b.b)
	for e in all_:
		var k := "%s:%d:%d" % [e.from, e.inst, 0 if e.inst == TAIL else roundi(e.pitch)]; e.key = k; var going: bool = open.has(k)
		if e.on:
			if not (e.inst == TAIL and going): var to: float = maxf(0., roundf(e.b * 4.) / 4. if straight and e.inst != TAIL else e.b); open[k] = to - e.b
			e.b = clampf(e.b + open[k], 0., TAPE - .02)
		elif going: e.b = clampf(e.b + open[k] + .001, 0., TAPE - .01); open.erase(k)
		else: continue
		if e.on or e.inst in [HENS, TAIL]: out.append(e)
	for k in open: var q: PackedStringArray = k.split(":"); if int(q[1]) in [HENS, TAIL]: out.append({b = TAPE - .005, inst = int(q[1]), on = false, pitch = float(q[2]), vel = 0., from = q[0], key = k})
	out.sort_custom(func(a, b): return a.b < b.b); return out
func _run_tapes(from: float, to: float) -> void:
	if not taking.is_empty() and to >= taking.start + TAPE:
		taking.done = true; taking.events = _smooth(taking.raw); tapes.append(taking); taking = {}
		if not tapes[-1].raw.is_empty(): Sfx.play("ski_ring", stalls.angel.at(0, 1.7, 2.), .4)
		else: tapes.pop_back()
	for i in tapes.size():
		var q: Dictionary = tapes[i]; var a := fposmod(from - q.start, TAPE); var n := to - from; if to < q.start + TAPE: continue
		for e in q.events: if (e.b >= a and e.b < a + n) or (e.b + TAPE >= a and e.b + TAPE < a + n): _do("tape%d%s" % [i, e.from], e.inst, e.on, e.pitch, e.vel)

# What the room is set to ------------------------------------------------------------------------------------------------------

## Something for everybody: 0 a window of the hotel, 1 the scale, 2 its first note, 3 the speed, 4 begin to write, 5 take the last back, 6 wipe all, 7 all lights out, 8 straighten or not
func set_(what: int, value: int, t := -1.) -> void:
	if t < 0.: t = Net.now()
	_become(what, value, t, "me"); game.did("loft", what | value << 4, roundi(t * 1000.))
func _become(what: int, value: int, t: float, who: String) -> void:
	match what:
		0: pegs[(value & 7) * STEPS + (value >> 3 & 15)] = value >> 7 & 1
		1: scale_ = value % SCALES.size()
		2: root = value % 12
		3: var b := beat(t); speed = value % SPEEDS.size(); t0 = t - b * 60. / bpm()
		4:
			if taking.is_empty(): if tapes.size() >= TAPES: tapes.pop_front(); _hush("tape")
			if taking.is_empty(): taking = {start = float(value), who = who, raw = [], events = []}
		5:
			if not taking.is_empty(): taking = {}
			else: tapes.pop_back(); _hush("tape")
		6: taking = {}; tapes.clear(); _hush("tape")
		7: pegs.fill(0)
		8: straight = value == 1; for q in tapes: q.events = _smooth(q.raw)
func _hush(from: String) -> void: for v in voices: if v.key.begins_with(from): v.held = false; v.want = 0.
## All of it, for somebody who has just come in.
func whole() -> PackedByteArray: return var_to_bytes({scale_ = scale_, root = root, speed = speed, t0 = t0, straight = straight, pegs = pegs, tapes = tapes, taking = taking})
func told(d: PackedByteArray) -> void:
	var q: Variant = bytes_to_var(d); if not q is Dictionary or not q.get("pegs") is PackedByteArray or q.pegs.size() != STEPS * ROWS: return
	scale_ = clampi(int(q.scale_), 0, SCALES.size() - 1); root = clampi(int(q.root), 0, 11); speed = clampi(int(q.speed), 0, SPEEDS.size() - 1); t0 = float(q.t0); straight = bool(q.straight); pegs = q.pegs; tapes = q.tapes; taking = q.taking

func _process(dt: float) -> void:
	if game.phase == game.MENU: if _asked or not tapes.is_empty(): _fresh_room()
	var eye: Vector3 = game.camera.global_position; var h: Hero = game.me(); var near_: bool = Deacon.inside(eye, 40.) and not deacon.arena.wood.here; model.visible = near_ and Deacon.inside(eye, 14.)
	for s in stalls.values(): s.root.visible = model.visible
	_tend(dt); var now := Net.now(); var b := beat(now)
	if h and inside(h.position) != _here:
		_here = not _here; game._tune(); if _here: deacon._once("loft", "Six instruments. All of them have been tuned, which is the odd thing about them")
	if _here and not _asked: _asked = true; game.loft_ask()
	var i := 0; while i < due.size():
		if due[i][0] <= now:
			var q: Array = due[i]; due.remove_at(i); if near_: _do(q[1], q[2], q[3], q[4], q[5])
		else: i += 1
	if near_ and b > _was_beat and b - _was_beat < 2.:
		_run_tapes(_was_beat, b); var s := floori(b * 2.)
		if s != _step:
			_step = s; for r in ROWS: if pegs[r * STEPS + posmod(s, STEPS)]: _do("hotel", HOTEL, true, degree(r), .8 if posmod(s, 4) == 0 else .62)
			if posmod(s, 2) == 0 and _ticking(): Sfx.play("click_hi" if posmod(s, 8) == 0 else "click_lo", null, .45, 1., true)
	elif not taking.is_empty() and b >= taking.start + TAPE: taking = {}
	_was_beat = b; _company(dt * bpm() / 60., b)
	if model.visible and h: for s in stalls.values(): if s != deacon.on: s.idle(dt, 0.)
func _ticking() -> bool: return not taking.is_empty() and _here or deacon.on is Instrument and deacon.on.lesson >= 0.
## Two or more who keep playing together for eight bars get something for it, once a round.
func _company(beats: float, b: float) -> void:
	var me_: bool = deacon.on is Instrument and b - last_by.get(Net.id(), -99.) < 4.; var others: bool = last_by.keys().any(func(p): return p != Net.id() and b - last_by[p] < 4.); _jam = _jam + beats if me_ and others else 0.
	if _jam > 32. and not tickets_for.has(game.round_number): tickets_for[game.round_number] = true; deacon.win(25, "The band next door has stopped to listen")

# What they have in common ----------------------------------------------------------------------------------------------------

class Instrument extends Stall:
	const PADS := [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_X, JOY_BUTTON_A, JOY_BUTTON_Y, JOY_BUTTON_B]   # eight notes for a controller, from low to high
	var loft: Loft; var held_ := {}; var lesson := -1.; var sheet := []; var hits := 0.; var most := 0.; var verdict := ""; var verdict_age := 9.; var done := ""
	func _init(d_: Deacon, c_: Dictionary, l: Loft) -> void: super(d_, c_); up = l; loft = l; id = c_.id; place(Loft.D.frames[id]); made()
	func made() -> void: pass
	func begin() -> void: demo = false; t = 0.; over = false; lesson = -1.; done = ""; held_.clear(); verdict_age = 9.
	func step(dt: float) -> void:
		t += dt; verdict_age += dt; if Hands.pad: d.point = (d.point + Hands.stick(true) * dt * 1.7).clamp(Vector2(-1, -1), Vector2(1, 1))
		play(dt); _teach(); show_(dt)
	func idle(dt: float, _far: float) -> void: show_(dt)
	func ends() -> void:
		demo = true; lesson = -1.; for k in held_.keys(): if held_[k] is Array: loft.play(held_[k][0], false, held_[k][1])
		held_.clear()
	func struck(_inst: int, _pitch: float) -> void: pass
	## Everything that's pressed or let go, but for the way out.
	func key(e: InputEvent) -> void:
		if e is InputEventKey and e.echo: return
		if e.is_pressed() and (e is InputEventKey and e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER] or e is InputEventJoypadButton and e.button_index == JOY_BUTTON_BACK) and not tune().is_empty(): _begin_lesson(); return
		press(e, e.is_pressed(), PADS.find(e.button_index) if e is InputEventJoypadButton else -1)
	func press(_e: InputEvent, _down: bool, _pad: int) -> void: pass
	func down(name_: Variant, inst: int, pitch: float, vel := .8) -> void:
		if held_.has(name_): return
		held_[name_] = [inst, pitch]; loft.play(inst, true, pitch, vel); if inst != Loft.TAIL: _judge(pitch)
	func up_(name_: Variant) -> void: if held_.has(name_): var q: Array = held_[name_]; held_.erase(name_); loft.play(q[0], false, q[1])
	func moused(e: InputEvent) -> bool: return e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT
	# The hymn sheet: what to play comes down on to where it's played
	func tune() -> Array: return []          # [beat, pitch, how long]
	func sheet_opens() -> void: pass
	func _begin_lesson() -> void:
		if lesson >= 0.: lesson = -1.; return
		sheet_opens(); lesson = ceilf(loft.beat() / 4.) * 4. + 4.; sheet = tune().map(func(n): return {b = float(n[0]), pitch = float(n[1]), long = float(n[2]), got = 0., over = false}); hits = 0.; most = 0.; done = ""; Sfx.play("turn", null, .6)
	func _say_so(w: String) -> void: verdict = w; verdict_age = 0.
	func _judge(pitch: float) -> void:
		if lesson < 0.: return
		var now := loft.beat() - lesson; var best: Dictionary = {}
		for n in sheet: if not n.over and is_equal_approx(n.pitch, pitch) and absf(n.b - now) < .5 and (best.is_empty() or absf(n.b - now) < absf(best.b - now)): best = n
		if best.is_empty(): return
		var off: float = absf(best.b - now) * 60. / loft.bpm(); if off > .2: return
		best.got = 1. if off < .06 else .8 if off < .11 else .5; best.over = true; hits += best.got; _say_so("Amen" if off < .06 else "Yes" if off < .11 else "Early" if now < best.b else "Late")
	func _teach() -> void:
		if lesson < 0.: return
		var now := loft.beat() - lesson; for n in sheet: if not n.over and now > n.b + .45 and id != "tail": n.over = true; _say_so("Missed")
		if now < sheet[-1].b + sheet[-1].long + .5: return
		var share := hits / maxf(1., most if id == "tail" else float(sheet.size())); lesson = -1.; var k := 2 if share > .92 else 1 if share > .75 else 0 if share > .5 else -1; done = "%d%%. %s" % [roundi(share * 100.), ["Every hen turned round" if id == "hens" else "It could be sung to", "It was recognized", "A joyful noise", "The Lord loves a trier"][2 - k]]; verdict_age = 9.
		if share > .3: d.win(roundi(share * 30.))
		if k >= 0: Sfx.play("amen", null, .5, 1. + .12 * k)
	func lane(_pitch: float, _S: Vector2) -> float: return -1.      # where on the screen that's played, across
	func floor_(S: Vector2) -> float: return S.y - 66.
	## What the keys do, for the row of pictures along the bottom.
	func hints() -> Array: return []
	const LAST := [[["Enter"], "sheet"], [["Esc"], "exit"]]
	const LAST_PAD := [[["{go}"], "sheet"], [["{pause}"], "exit"]]
	func title() -> String: return ""
	func paint(on: CanvasItem, hud: Hud) -> void:
		var S: Vector2 = hud.view.size; _head(on, hud, title(), "%s  %d" % [loft.key_name(), int(loft.bpm())], ""); var y0 := floor_(S); draw_keys(on, hud, S); Icons.row(on, Vector2(S.x / 2., S.y - 17), hints(), hud.c("pale", 2))
		var b := loft.beat(); for i in 4: on.draw_rect(Rect2(S.x / 2. - 11 + i * 6, 54, 4, 3), hud.c("gold", 2) if i == posmod(floori(b), 4) else hud.c("plum2", 1))
		if not loft.taking.is_empty(): var left_ := loft.taking.start - b as float; Px.write(on, Vector2(S.x / 2., 62), "The angel writes in %d" % ceili(left_) if left_ > 0. else "The angel is writing  %d" % ceili(left_ + Loft.TAPE), hud.c("bad", 2 if left_ > 0. or fmod(b, 1.) < .5 else 1), 1, 1, Look.ink())
		if lesson >= 0.:
			var now := b - lesson
			for n in sheet:
				var y: float = y0 - (n.b - now) * 26.; var tall: float = maxf(4., n.long * 26. - 3.); if y < 60. or y - tall > y0 + 10.: continue
				if n.over and id != "tail": continue
				var x := lane(n.pitch, S); var r := Rect2(x - 6, maxf(60., y - tall), 12, minf(y, y0 + 4.) - maxf(60., y - tall)); if r.size.y > 0.: on.draw_rect(r.grow(1), Look.ink()); on.draw_rect(r, hud.c("gold" if n.got < .5 or id != "tail" else "teal", 2 if absf(n.b - now) < .15 else 1))
			if now < 0.: Px.write(on, Vector2(S.x / 2., 84), str(ceili(-now)), hud.c("gold", 2), 4, 1, Look.ink())
			if verdict_age < .5: Px.write(on, Vector2(S.x / 2., 70), verdict, hud.c("teal" if verdict in ["Amen", "Yes"] else "pale", 2), 2, 1, Look.ink())
		elif done != "": Px.write(on, Vector2(S.x / 2., 72), done, hud.c("gold", 2), 1, 1, Look.ink())
	func draw_keys(_on: CanvasItem, _hud: Hud, _S: Vector2) -> void: pass

const JOYFUL := [[0, 60, 1], [1, 64, .5], [1.5, 67, 1], [2.5, 69, .5], [3, 67, 1], [4, 64, .5], [4.5, 65, .5], [5, 64, .5], [5.5, 62, .5], [6, 60, 2], [8, 62, 1], [9, 65, .5], [9.5, 69, 1], [10.5, 71, .5], [11, 69, 1], [12, 67, .5], [12.5, 66, .5], [13, 67, .5], [13.5, 64, .5], [14, 62, 2], [16, 60, 1], [17, 64, .5], [17.5, 67, 1], [18.5, 69, .5], [19, 67, 1], [20, 65, 1], [21, 62, 1], [22, 60, 2]]
## Two octaves and a note, black hens and white. The letters are laid out as on every computer's piano.
class Hens extends Instrument:
	const KEYS := [KEY_A, KEY_W, KEY_S, KEY_E, KEY_D, KEY_F, KEY_T, KEY_G, KEY_Y, KEY_H, KEY_U, KEY_J, KEY_K, KEY_O, KEY_L, KEY_P, KEY_SEMICOLON, KEY_APOSTROPHE]
	const LETTERS := "AWSEDFTGYHUJKOLP:'"
	const BLACK := [1, 3, 6, 8, 10]
	var oct := 1; var pedal := false; var late := []; var birds := []
	func base() -> int: return 48 + 12 * oct
	static func spot(i: int) -> Vector3: var w := i / 12 * 7 + [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6][i % 12] as int; return Vector3((w - 7) * .315, 1.93, .9) if not i % 12 in BLACK else Vector3((w - 6.5) * .315, 2.48, 1.42)
	func made() -> void:
		for i in 25: var n := "Crow" if i % 12 in BLACK else "Hen"; birds.append({b = part(n + "Body", "b%d" % i), h = part(n + "Head", "h%d" % i), j = part(n + "Jaw", "j%d" % i), open = 0., s = i * 1.7})
		for n in ["HenBody", "HenHead", "HenJaw", "CrowBody", "CrowHead", "CrowJaw"]: up.model.find_child(n, true, false).visible = false
	func press(e: InputEvent, on: bool, pad: int) -> void:
		if pad >= 0:
			if on: down("p%d" % pad, Loft.HENS, loft.degree(pad, base()) + float(Hands.held("hit") and not e.button_index == JOY_BUTTON_X))
			else: let("p%d" % pad)
		elif e is InputEventJoypadButton:
			if on and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]: oct = clampi(oct + (1 if e.button_index == JOY_BUTTON_RIGHT_SHOULDER else -1), 0, 2)
			elif e.button_index == Hands.LT: _foot(on)
		elif moused(e):
			if on: down("m", Loft.HENS, base() + _under())
			else: let("m")
		elif e is InputEventKey:
			var i := KEYS.find(e.physical_keycode)
			if i >= 0:
				if on: down(i, Loft.HENS, base() + i)
				else: let(i)
			elif e.physical_keycode == KEY_SPACE: _foot(on)
			elif on and e.physical_keycode in [KEY_Z, KEY_X, KEY_LEFT, KEY_RIGHT]: oct = clampi(oct + (1 if e.physical_keycode in [KEY_X, KEY_RIGHT] else -1), 0, 2); Sfx.play("tick", null, .5)
	func let(k: Variant) -> void:
		if pedal and held_.has(k): late.append(held_[k]); held_.erase(k)
		else: up_(k)
	func _foot(on: bool) -> void:
		pedal = on; if not on:
			for q in late: if not held_.values().any(func(o): return o == q): loft.play(q[0], false, q[1])
			late.clear()
	func ends() -> void: _foot(false); super()
	func _point() -> Vector2: return Vector2(d.point.x * 2.35, 1.35 - d.point.y * .62)
	func _under() -> int:
		var p := _point(); var best := 0; var far := INF
		for i in 25: var s := spot(i); var q := Vector2(s.x - p.x, (s.z + .1 - p.y) * .8).length(); if q < far: far = q; best = i
		return best
	func show_(dt: float) -> void:
		var now := loft.sounding(Loft.HENS); var lit := {}
		for p in now: lit[clampi(posmod(roundi(p) - base(), 12) + (12 if p >= base() + 11.5 else 0) + (12 if roundi(p) == base() + 24 else 0), 0, 24)] = true
		for i in 25:
			var q: Dictionary = birds[i]; q.open = move_toward(q.open, 1. if lit.has(i) else 0., dt * 14.); var s := spot(i); var o: float = q.open; var T := Net.now(); var turn := Basis(Vector3.UP, .25 * sin(T * .7 + q.s) * (1. - o)); put(q.b, v(s.x, s.y, s.z - .03 + .02 * o), turn, 1. + .06 * o); var head := v(s.x, s.y, s.z + .17 + .05 * o) + turn * Vector3(0, 0, .1); var nod := turn * Basis(Vector3.RIGHT, -.55 * o + .12 * sin(T * 2.3 + q.s * 2.) * (1. - o)); put(q.h, head, nod); put(q.j, head + nod * Vector3(0, .1, .085), nod * Basis(Vector3.RIGHT, .7 * o))
	func struck(inst: int, pitch: float) -> void: if inst == Loft.HENS and up.model.visible: var i := posmod(roundi(pitch) - base(), 12) + (12 if pitch >= base() + 12 else 0); var s := spot(clampi(i, 0, 24)); Fx.burst(d.game, at(s.x, s.y - .15, s.z + .45), "pale:2", 1, 1.6, .07)
	func tune() -> Array: return Loft.JOYFUL
	func sheet_opens() -> void: oct = 1
	func title() -> String: return "Henarmonium  %s" % Loft.name_of(base())
	func hints() -> Array: return [[["A", "W", "S"], "note"], [["Space"], "pedal"], [["Z", "X"], "octave"]] + LAST if not Hands.pad else [[["{cross}", "{yes}"], "note"], [["{shield}"], "pedal"], [["{guard}", "{sword}"], "octave"]] + LAST_PAD
	func eye() -> Transform3D: return _look(at(d.point.x * .15, -.75, 2.5), at(d.point.x * .1, 2.3, 1.5))
	func wide() -> float: return 60.
	func lane(p: float, S: Vector2) -> float: var i := roundi(p) - base(); var w := i / 12 * 7 + [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6][posmod(i, 12)] as int; return S.x / 2. + (w - 7.5) * 14. + (14. if posmod(i, 12) in BLACK else 7.)
	func floor_(S: Vector2) -> float: return S.y - 62.
	func draw_keys(on: CanvasItem, hud: Hud, S: Vector2) -> void:
		var now := loft.sounding(Loft.HENS).map(func(p): return roundi(p)); var y := S.y - 60.; on.draw_rect(Rect2(S.x / 2. - 107, y - 2, 214, 34), Look.ink())
		for black in [false, true]:
			for i in 25:
				if (i % 12 in BLACK) != black: continue
				var x := lane(base() + i, S); var r := Rect2(x - (4 if black else 6), y, 9 if black else 13, 17 if black else 30); var lit: bool = (base() + i) in now; if black: on.draw_rect(r.grow(1), Look.ink())
				on.draw_rect(r, hud.c("gold", 2) if lit else hud.c("dark", 1) if black else hud.c("pale", 2 if loft.in_scale(base() + i) else 1)); if i < 18: Px.write(on, Vector2(x + .5, y + (9 if black else 21)), LETTERS[i], hud.c("pale", 2) if black and not lit else Look.ink(), 1, 1)
		if d.by_mouse: cross(on, at(_point().x, 1.8, _point().y), hud.c("gold", 2), 3.)

## No keys and no frets: where the glove is is what it sings. The right button lends it some.
class Tail extends Instrument:
	const WAYS := [.2, .3, .45, .65, 1., 1.4, 2., 2.8]; var reach := 4; var turned := 9.   # how far the glove goes for as much of the mouse: the wheel changes it, here and nowhere else
	var frets := false; var now_ := 60.; var loud_ := 0.; var _told := 0.; var glove := Vector2(0, 1.3); var jaw := 0.
	func made() -> void: for n in ["Jaw_", "Glove"]: part(n)
	func pitch() -> float:
		var p := 66. + d.point.x * 18.; if not frets: return p
		var best := p; var far := 99.; for n in range(46, 87): if loft.in_scale(n) and absf(n - p) < far: far = absf(n - p); best = n
		return best
	func begin() -> void: super(); var f := ConfigFile.new(); f.load(Net.cfg); reach = clampi(int(f.get_value("me", "tail", 4)), 0, WAYS.size() - 1); d.slow = WAYS[reach]; turned = 9.
	func ends() -> void: super(); d.slow = 1.
	func press(e: InputEvent, on: bool, _pad: int) -> void:
		if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if on: reach = clampi(reach + (1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1), 0, WAYS.size() - 1); d.slow = WAYS[reach]; turned = 0.; d.game.hud._set_kept("tail", reach); Sfx.play("tick", null, .5, 1. + reach * .08)
		elif moused(e) or e is InputEventKey and e.physical_keycode == KEY_SPACE or e is InputEventJoypadButton and e.button_index in [JOY_BUTTON_A, Hands.RT]:
			if on: down("t", Loft.TAIL, pitch(), _loud())
			elif held_.has("t"): held_.erase("t"); loft.play(Loft.TAIL, false, now_)
		elif on and (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT or e is InputEventKey and e.physical_keycode == KEY_F or e is InputEventJoypadButton and e.button_index == JOY_BUTTON_X): frets = not frets; Sfx.play("toggle", null, .5)
	func _loud() -> float: return clampf(.62 - d.point.y * .38, .2, 1.)
	func play(dt: float) -> void:
		var p := pitch(); if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_D): d.point.x = clampf(d.point.x + d.move.x * dt * .8, -1., 1.)
		turned += dt; _told += dt; if held_.has("t") and (_told > .06 or absf(p - now_) > .4 and _told > .03): _told = 0.; loft.play(Loft.TAIL, true, p, _loud())
		now_ = p
		if lesson < 0.: return
		var b := loft.beat() - lesson
		for n in sheet:
			if b < n.b or b >= n.b + n.long: continue
			var there: bool = held_.has("t") and absf(p - n.pitch) < .45; most += dt; n.got = float(there); if there: hits += dt * 1.12
		hits = minf(hits, most)
	func show_(dt: float) -> void:
		var s := loft.voices.filter(func(q): return q.inst == Loft.TAIL and q.held); var on := not s.is_empty(); loud_ = move_toward(loud_, (s[0].want if on else 0.), dt * 9.); var x: float = d.point.x * 1.8 if not demo else ((s[0].pitch - 66.) / 18. * 1.8 if on else 1.2 * sin(Net.now() * .3)); glove = glove.lerp(Vector2(x, 1.34 + (.16 * _loud() if not demo else .1)), 1. - exp(-dt * 20.))
		var wag: float = s[0].vib * sin(s[0].turn) if on else 0.; jaw = clampf(loud_ * (1. + .75 * wag), 0., 1.6)   # wider as the note goes up, and nearly shut as it comes down, with what one hears
		put(_parts.Glove, v(glove.x + .03 * wag, 1.7, glove.y), Basis(Vector3.BACK, .12 * sin(Net.now() * 9.) * loud_)); put(_parts.Jaw_, v(0, 1.95, 1.84 - .2 * jaw), Basis(Vector3.RIGHT, .4 * jaw))
	func tune() -> Array: return [[0, 60, 2], [2, 64, 2], [4, 67, 2], [6, 65, 1], [7, 64, 1], [8, 62, 2], [10, 65, 2], [12, 64, 1], [13, 62, 1], [14, 60, 2]]
	func title() -> String: var p := pitch(); var c := roundi((p - roundf(p)) * 100.); return "%s %s" % [Loft.name_of(p), "" if absi(c) < 4 else "%+d" % c]
	func hints() -> Array: return [[["mouse1"], "note"], [["updown"], "loud"], [["mouse2"], "smooth" if frets else "frets"], [["wheel"], "speed"]] + LAST if not Hands.pad else [[["{yes}"], "note"], [["{move}"], "loud"], [["{turn}"], "smooth" if frets else "frets"]] + LAST_PAD
	func eye() -> Transform3D: return _look(at(0, -.6, 2.1), at(0, 2.2, 1.95))
	func wide() -> float: return 62.
	func lane(p: float, S: Vector2) -> float: return S.x / 2. + (p - 66.) / 18. * 200.
	func floor_(S: Vector2) -> float: return S.y - 48.
	func draw_keys(on: CanvasItem, hud: Hud, S: Vector2) -> void:
		var y := S.y - 46.; on.draw_rect(Rect2(S.x / 2. - 206, y, 412, 14), Look.ink())
		for n in range(48, 85): var x := lane(n, S); var c := posmod(n - loft.root, 12) == 0; on.draw_rect(Rect2(x - (1 if c else 0), y + (2 if loft.in_scale(n) else 7), 2 if c else 1, 10 if loft.in_scale(n) else 4), hud.c("gold" if c else "pale", 2 if c else 1)); if c: Px.write(on, Vector2(x + 4, y + 7), Loft.NOTES[posmod(n, 12)], hud.c("gold", 2), 1)
		var x := lane(pitch(), S); on.draw_colored_polygon(PackedVector2Array([Vector2(x - 4, y - 6), Vector2(x + 4, y - 6), Vector2(x, y + 2)]), hud.c("bad" if held_.has("t") else "pale", 2)); on.draw_rect(Rect2(x, y, 1, 14), hud.c("bad", 2))
		if turned < 1.6: Icons.draw(on, Vector2(S.x / 2. - 42, y - 20), "speed", hud.c("gold", 2)); for i in WAYS.size(): on.draw_rect(Rect2(S.x / 2. - 28 + i * 9, y - 12 - i, 7, 2 + i), hud.c("gold" if i <= reach else "plum2", 2 if i <= reach else 1))

class Drums extends Instrument:
	const KEYS := [KEY_A, KEY_S, KEY_D, KEY_F, KEY_G, KEY_H, KEY_J, KEY_K]
	const ICONS := ["trunk", "hatbox", "lid", "cage", "case", "purse", "tray", "cow"]
	var hit_ := []
	func made() -> void: for i in 8: part("Bag_%d" % i); hit_.append(9.)
	func strike(i: int, vel := .85) -> void: loft.play(Loft.DRUMS, true, i, vel); _judge(i)
	func _point() -> Vector2: return Vector2(d.point.x * 1.7, 1.05 - d.point.y * .6)
	func press(e: InputEvent, on: bool, pad: int) -> void:
		if not on: return
		if pad >= 0: strike(pad)
		elif moused(e):
			var best := 0; var far := INF; for i in 8: var q: Array = Loft.D.drums[i]; var l := Vector2(q[0], q[2] + .1).distance_to(_point()); if l < far: far = l; best = i
			strike(best)
		elif e is InputEventKey:
			var i := KEYS.find(e.physical_keycode); if e.physical_keycode == KEY_SPACE: i = 0
			if i >= 0: strike(i, .65 if e.shift_pressed else .9)
	func struck(inst: int, p: float) -> void: if inst == Loft.DRUMS: hit_[clampi(int(p), 0, 7)] = 0.; if up.model.visible: var q: Array = Loft.D.drums[clampi(int(p), 0, 7)]; Fx.burst(d.game, at(q[0], q[1], q[2] + .3), "gold:2", 3, 2., .05)
	func show_(dt: float) -> void: for i in 8: hit_[i] += dt; var q: Array = Loft.D.drums[i]; var k: float = exp(-hit_[i] * 9.); put(_parts["Bag_%d" % i], v(q[0], q[1], q[2] + .1 * k * absf(sin(hit_[i] * 24.))), Basis(Vector3.BACK, .25 * k * sin(hit_[i] * 30.)), 1. + .15 * k)
	func tune() -> Array:
		var out := []; for bar_ in 4: out.append_array([[0, 0], [.5, 2], [1, 1], [1.5, 2], [2, 0], [2.5, 0 if bar_ % 2 else 2], [3, 1], [3.5, 2 if bar_ < 3 else 6]].map(func(q): return [q[0] + bar_ * 4, q[1], .3]))
		return out
	func title() -> String: return "Baggage Claim"
	func hints() -> Array: return [[["mouse1"], "drum"], [["Shift"], "quiet"]] + LAST if not Hands.pad else [[["{cross}", "{yes}"], "drum"]] + LAST_PAD
	func eye() -> Transform3D: return _look(at(d.point.x * .12, -.55, 2.25), at(d.point.x * .1, 1.7, 1.1))
	func wide() -> float: return 60.
	func lane(p: float, S: Vector2) -> float: return S.x / 2. + (p - 3.5) * 38.
	func floor_(S: Vector2) -> float: return S.y - 50.
	func draw_keys(on: CanvasItem, hud: Hud, S: Vector2) -> void:
		for i in 8: var x := lane(i, S); var r := Rect2(x - 17, S.y - 48, 34, 17); Px.panel(on, r, hud.c("gold", 1) if hit_[i] < .12 else Look.ink(), hud.c("gold" if hit_[i] < .12 else "plum2", 2)); Px.write(on, Vector2(x - 8, S.y - 42), "ASDFGHJK"[i], hud.c("gold", 2) if hit_[i] >= .12 else Look.ink(), 1, 1); Icons.draw(on, Vector2(x + 1, S.y - 44), ICONS[i], hud.c("pale", 2) if hit_[i] >= .12 else Look.ink())
		if d.by_mouse: cross(on, at(_point().x, 1.2, _point().y), hud.c("gold", 2), 3.)

## Twelve strings, which are always the notes of one chord. The numbers, or the row of A, say which of the scale's own seven; the row above them, on Q, has seven borrowed from the scale's other moods: the minor
## ones for a major scale, and the other way round. Shift, Alt and Ctrl, held as one is chosen or while its key is down, put something on top. Drawing the hand across is what sounds them.
class Lines extends Instrument:
	const N := 12
	const HOME := [KEY_A, KEY_S, KEY_D, KEY_F, KEY_G, KEY_H, KEY_J]
	const ABOVE := [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_T, KEY_Y, KEY_U]
	const FLATS := ["C", "D♭", "D", "E♭", "E", "F", "G♭", "G", "A♭", "A", "B♭", "B"]
	## Where each borrowed one stands over the key, what kind it is, and its seventh.
	const BORROWED := {major = [[0, "m", 10], [1, "", 11], [3, "", 11], [5, "m", 10], [7, "m", 10], [8, "", 11], [10, "", 10]], minor = [[0, "", 11], [1, "", 11], [4, "m", 10], [5, "", 10], [7, "", 10], [9, "m", 10], [11, "°", 9]]}
	## By what is held, Shift 1, Alt 2, Ctrl 4: what it's called, and what is put on, in half notes over the first. 7 stands for the seventh that belongs there, -7 for the other one, 11 for the eleventh that suits.
	const TOPS := [["", []], ["7", [7]], ["9", [7, 14]], ["7♭9", [7, 13]], ["6", [9]], ["7*", [-7]], ["11", [7, 14, 11]], ["13", [7, 14, 21]]]
	var chord := 0; var top := 0; var key_ := -1; var strings := []; var shake_ := []; var was := 0.; var touching_ := false; var roll := []; var cloth := []
	func made() -> void:
		for i in N: strings.append(shape(Stall.box(Vector3.ONE), "pale")); shake_.append(9.)
		for i in 9: cloth.append(part("Cloth_%d" % (i % 3), "c%d" % i)); part("Peg", "g%d" % i)
		for n in ["Cloth_0", "Cloth_1", "Cloth_2", "Peg"]: up.model.find_child(n, true, false).visible = false
	static func x_(i: int) -> float: return (i - 5.5) * .2
	## The room's scale, or the whole one that a five- or six-note scale was cut out of.
	func _scale() -> Array: var s: Array = Loft.SCALES[loft.scale_][1]; return s if s.size() == 7 else Loft.SCALES[0 if 4 in s else 1][1]
	## What a chord stands on over the key, its third and fifth, its seventh, and what kind that makes it. 0 to 6 are the scale's own, thirds on top of one another; 7 to 13 the borrowed ones above them.
	func kind(c: int) -> Dictionary:
		var s := _scale()
		if c < 7:
			var up_by := [2, 4, 6].map(func(k): return int(s[(c + k) % 7]) + 12 * ((c + k) / 7) - int(s[c]))
			return {on = int(s[c]), third = up_by[0], fifth = up_by[1], seventh = up_by[2], name = "m" if up_by[0] == 3 and up_by[1] == 7 else "°" if up_by[0] == 3 else "+" if up_by[1] == 8 else ""}
		var q: Array = BORROWED.major if 4 in s else BORROWED.minor; var b: Array = q[c - 7]; var own := kind(c - 7); if own.on == b[0] and own.name == b[1]: b = [b[0], "m" if b[1] == "" else "", 10]   # the scale has it already, so it's the other kind
		return {on = b[0], third = 4 if b[1] == "" else 3, fifth = 6 if b[1] == "°" else 7, seventh = b[2], name = b[1]}
	func tones() -> Array:
		var q := kind(chord); var out := [0, q.third, q.fifth]
		for t_ in TOPS[top][1]: out.append(q.seventh if t_ == 7 else (21 - q.seventh if q.seventh in [10, 11] else 10) if t_ == -7 else (18 if q.third == 4 else 17) if t_ == 11 else t_)
		return out
	func notes() -> Array:
		var q := kind(chord); var low: int = 36 + (loft.root + int(q.on)) % 12; var t_ := tones(); var out := []
		if t_.all(func(n): return n < 12): t_.sort(); for i in N: out.append(low + t_[i % t_.size()] + 12 * (i / t_.size()))
		else:   # what goes beyond the octave stays out of the lowest one, where it would only growl
			out = [low, low + int(q.fifth)]; var over := []; for n in t_: if not n % 12 in over: over.append(n % 12)
			over.sort(); var i := 0
			while out.size() < N: out.append(low + 12 + int(over[i % over.size()]) + 12 * (i / over.size())); i += 1
		return out
	func short(c: int) -> String: var q := kind(c); return (FLATS if c > 6 or loft.root in [1, 3, 5, 8, 10] else Loft.NOTES)[posmod(loft.root + q.on, 12)] + q.name
	func called() -> String: var t_: String = TOPS[top][0]; var q := kind(chord); return short(chord) + ("" if t_ == "" else ("maj" if (q.seventh == 11) != (top == 5) and q.seventh != 9 and top != 4 else "") + t_.trim_suffix("*"))
	func _tops(e: InputEvent) -> int: return int(e.shift_pressed) | int(e.alt_pressed) << 1 | int(e.ctrl_pressed) << 2 if e is InputEventKey else 0
	func _choose(c: int, t_: int) -> void: chord = c; top = t_
	func pluck(i: int, vel: float) -> void: loft.play(Loft.LINE, true, notes()[i], vel); if roll.is_empty() or i == 0: _judge(chord)
	func press(e: InputEvent, on: bool, pad: int) -> void:
		if pad >= 0:
			if on: _choose(pad % 7 + (7 if Hands.held("shield") else 0), int(Hands.held("sword")))
		elif e is InputEventKey and e.physical_keycode in [KEY_SHIFT, KEY_ALT, KEY_CTRL]:   # pressed or let go while a chord's own key is down
			if key_ >= 0: var bit: int = {KEY_SHIFT: 1, KEY_ALT: 2, KEY_CTRL: 4}[e.physical_keycode]; top = top | bit if on else top & ~bit
		elif e is InputEventKey and not on: key_ = -1 if e.physical_keycode == key_ else key_
		elif moused(e) or e is InputEventJoypadButton and e.button_index == JOY_BUTTON_LEFT_SHOULDER: touching_ = on; was = d.point.x
		elif not on: return
		elif e is InputEventKey and e.physical_keycode == KEY_SPACE or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT or e is InputEventJoypadButton and e.button_index == Hands.RT: roll = range(N).map(func(i): return [i * .022, i]); _judge(chord)
		elif e is InputEventKey:
			var i: int = e.physical_keycode - KEY_1; if i < 0 or i > 6: i = HOME.find(e.physical_keycode)
			if i < 0: i = ABOVE.find(e.physical_keycode); if i >= 0: i += 7
			if i >= 0: _choose(i, _tops(e)); key_ = e.physical_keycode
	func play(dt: float) -> void:
		for q in roll: q[0] -= dt
		while not roll.is_empty() and roll[0][0] <= 0.: loft.play(Loft.LINE, true, notes()[roll[0][1]], .7); roll.pop_front()
		var now := d.point.x; if touching_ and now != was:
			var vel := clampf(absf(now - was) / maxf(dt, .004) * .12 + .45, .4, 1.); var all_ := range(N) if now > was else range(N - 1, -1, -1)
			for i in all_: var x := x_(i) / 1.3; if (x > was and x <= now) or (x < was and x >= now): pluck(i, vel)
		was = now
	func struck(inst: int, p: float) -> void: if inst == Loft.LINE: var a: Array = notes(); var i := a.find(roundi(p)); shake_[i if i >= 0 else clampi(roundi((p - 36.) / 4.), 0, N - 1)] = 0.
	func show_(dt: float) -> void:
		for i in N: shake_[i] += dt; var k: float = .035 * exp(-shake_[i] * 3.) * sin(shake_[i] * 90.); var m: MeshInstance3D = strings[i]; m.transform = Transform3D(Basis().scaled(Vector3(.014 + absf(k) * .5, 1.98, .014)), v(x_(i) + k, 1.75, 1.61)); m.material_override = Look.world("glow2" if shake_[i] < .3 else "pale")
		for i in 9: var s := i * 1.35; var n := int(s) % N; var k: float = exp(-shake_[n] * 2.) * sin(shake_[n] * 14.) * .5 + .06 * sin(Net.now() * 1.3 + i); put(cloth[i], v(lerpf(-1.2, 1.2, i / 8.), 1.74, 2.56), Basis(Vector3.RIGHT, k)); put(_parts["g%d" % i], v(lerpf(-1.2, 1.2, i / 8.), 1.74, 2.6))
	func tune() -> Array: return [0, 3, 4, 0, 5, 3, 4, 0].reduce(func(o, c_): return o + [[o.size() * 2., c_, 1.6]], [])
	func title() -> String: return called()
	func begin() -> void: super(); key_ = -1
	func hints() -> Array: return [[["1", "7"], "chord"], [["mouse1"], "strum"], [["Space"], "hand"]] + LAST if not Hands.pad else [[["{cross}", "{yes}"], "chord"], [["{shield}"], "♭"], [["{sword}"], "7"], [["{guard}", "{move}"], "strum"], [["{hit}"], "hand"]] + LAST_PAD
	func eye() -> Transform3D: return _look(at(0, -.55, 1.9), at(0, 1.75, 1.62))
	func wide() -> float: return 58.
	func lane(p: float, S: Vector2) -> float: return S.x / 2. + (p - 3.) * 40.
	func floor_(S: Vector2) -> float: return S.y - 92.
	func draw_keys(on: CanvasItem, hud: Hud, S: Vector2) -> void:
		for c in 14:   # the borrowed ones above, the scale's own below, each with its key
			var x := lane(c % 7, S); var y := S.y - (75. if c < 7 else 91.); var r := Rect2(x - 18, y, 36, 13); var mine := c == chord; var col := "teal" if c < 7 else "plum"; Px.panel(on, r, hud.c("gold", 1) if mine else hud.c(col, 0), hud.c("gold" if mine else col, 2)); on.draw_rect(Rect2(x - 17, y + 1, 9, 11), Look.ink())
			Px.write(on, Vector2(x - 12.5, y + 4), "ASDFGHJQWERTYU"[c], hud.c("gold", 2), 1, 1); Px.write(on, Vector2(x + 5, y + 4), short(c), Look.ink() if mine else hud.c("pale", 2), 1, 1)
		if not Hands.pad: Icons.row(on, Vector2(S.x / 2., S.y - 56), [[["Shift"], "7"], [["Alt"], "9"], [["Shift", "Alt"], "7♭9"], [["Ctrl"], "6"]], hud.c("gold", 2)); Icons.row(on, Vector2(S.x / 2., S.y - 38), [[["Ctrl", "Shift"], "maj7 / 7"], [["Ctrl", "Alt"], "11"], [["Ctrl", "Shift", "Alt"], "13"]], hud.c("gold", 2))
		cross(on, at(d.point.x * 1.3, 1.7, 1.6), hud.c("bad" if touching_ else "gold", 2), 3.)

## Sixteen half-beats across, eight steps of the scale up. A light left on sings every time the porter goes by, for everybody, whether anyone's at it or not.
class Hotel extends Instrument:
	var at_ := Vector2i(0, 0); var paint_ := -1; var lights: MultiMesh; var blaze: MultiMesh; var _keys := false
	func made() -> void: part("Porter"); var m := Stall.box(Vector3(.155, .2, .03)); lights = Stall.many(m, 128, "glow", root); blaze = Stall.many(m, 8, "bad", root)
	func cell(c_: int, r: int) -> Vector3: var h: Array = Loft.D.hotel; return v((c_ - 7.5) * h[0], h[3] + .02, h[2] + r * h[1])
	func press(e: InputEvent, on: bool, pad: int) -> void:
		var way := Vector2i.ZERO
		if e is InputEventKey: way = {KEY_LEFT: Vector2i(-1, 0), KEY_A: Vector2i(-1, 0), KEY_RIGHT: Vector2i(1, 0), KEY_D: Vector2i(1, 0), KEY_UP: Vector2i(0, 1), KEY_W: Vector2i(0, 1), KEY_DOWN: Vector2i(0, -1), KEY_S: Vector2i(0, -1)}.get(e.physical_keycode, Vector2i.ZERO)
		elif pad >= 0 and pad < 4: way = [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 0)][pad]
		if way != Vector2i.ZERO:
			if on: at_ = Vector2i(posmod(at_.x + way.x, Loft.STEPS), posmod(at_.y + way.y, Loft.ROWS)); _keys = true; d.by_mouse = false
		elif moused(e) or e is InputEventKey and e.physical_keycode == KEY_SPACE or e is InputEventJoypadButton and e.button_index == JOY_BUTTON_A:
			if on: paint_ = 1 - loft.pegs[at_.y * Loft.STEPS + at_.x]; _switch()
			else: paint_ = -1
		elif on and (e is InputEventKey and e.physical_keycode == KEY_BACKSPACE or e is InputEventJoypadButton and e.button_index == JOY_BUTTON_Y): loft.set_(7, 0); Sfx.play("shutter", null, .6)
	func _switch() -> void: if paint_ >= 0 and loft.pegs[at_.y * Loft.STEPS + at_.x] != paint_: loft.set_(0, at_.y | at_.x << 3 | paint_ << 7); Sfx.play("click", null, .5); if paint_: loft._do("me", Loft.HOTEL, true, loft.degree(at_.y), .5)
	func play(_dt: float) -> void:
		if d.by_mouse: at_ = Vector2i(clampi(roundi(d.point.x * 8.6 + 7.5), 0, 15), clampi(roundi(3.5 - d.point.y * 4.6), 0, 7)); _switch()
	func show_(_dt: float) -> void:
		var n := 0; var m := 0; var b := loft.beat() * 2.; var now := posmod(floori(b), Loft.STEPS); var fresh_ := fposmod(b, 1.) < .7
		for k in loft.pegs.size():
			if not loft.pegs[k]: continue
			var r := k / Loft.STEPS; var c_ := k % Loft.STEPS
			if c_ == now and fresh_: blaze.set_instance_transform(m, Transform3D(Basis().scaled(Vector3.ONE * 1.25), cell(c_, r))); m += 1
			else: lights.set_instance_transform(n, Transform3D(Basis(), cell(c_, r))); n += 1
		lights.visible_instance_count = n; blaze.visible_instance_count = m; var x := (fposmod(b, Loft.STEPS) - 7.5) * Loft.D.hotel[0] as float; put(_parts.Porter, v(x, 2.8, .32 + .05 * absf(sin(b * PI))), Basis(Vector3.UP, .5))
	func title() -> String: return "%s  %s" % [Loft.name_of(loft.degree(at_.y)), "%d and" % (at_.x / 2 % 4 + 1) if at_.x % 2 else str(at_.x / 2 % 4 + 1)]
	func hints() -> Array: return [[["mouse1"], "bulb"], [["Space"], "bulb"], [["Backspace"], "dark"], [["Esc"], "exit"]] if not Hands.pad else [[["{cross}"], "move"], [["{yes}"], "bulb"], [["{roll}"], "dark"], [["{pause}"], "exit"]]
	func eye() -> Transform3D: return _look(at(0, -.75, 1.95), at(0, 3., 1.9))
	func wide() -> float: return 58.
	func draw_keys(on: CanvasItem, hud: Hud, _S: Vector2) -> void: cross(on, root.global_transform * cell(at_.x, at_.y), hud.c("teal", 2), 5.)

## What is played while the angel writes comes round again, for everybody, until it's taken back. Four cylinders, sixteen beats each.
class Angel extends Instrument:
	const WHAT := ["Record", "Undo", "Clear", "Key", "Scale", "Tempo", "Quantize"]
	const ICONS := ["record", "undo", "trash", "key", "scale", "metro", "magnet"]
	var pick := 0
	func made() -> void:
		for i in Loft.TAPES: part("Wax", "w%d" % i)
		up.model.find_child("Wax", true, false).visible = false
	func press(e: InputEvent, on: bool, pad: int) -> void:
		if not on: return
		var k: int = e.physical_keycode if e is InputEventKey else -1
		if k in [KEY_LEFT, KEY_A] or pad == 0: pick = posmod(pick - 1, WHAT.size()); Sfx.play("tick", null, .5)
		elif k in [KEY_RIGHT, KEY_D] or pad == 3: pick = posmod(pick + 1, WHAT.size()); Sfx.play("tick", null, .5)
		elif k in [KEY_UP, KEY_W] or pad == 2: change(1)
		elif k in [KEY_DOWN, KEY_S] or pad == 1: change(-1)
		elif k == KEY_SPACE or moused(e) or pad == 5: change(1)
		elif k == KEY_R: loft.set_(4, first_bar())
		elif k == KEY_BACKSPACE: loft.set_(5, 0)
	## The next bar there's time to get to another instrument for.
	func first_bar() -> int: return ceili((loft.beat() + 6.) / 4.) * 4
	func change(n: int) -> void:
		Sfx.play("toggle", null, .5)
		match pick:
			0:
				if loft.taking.is_empty(): loft.set_(4, first_bar())
				else: loft.set_(5, 0)
			1: loft.set_(5, 0)
			2: loft.set_(6, 0)
			3: loft.set_(2, posmod(loft.root + n, 12))
			4: loft.set_(1, posmod(loft.scale_ + n, Loft.SCALES.size()))
			5: loft.set_(3, clampi(loft.speed + n, 0, Loft.SPEEDS.size() - 1))
			6: loft.set_(8, int(not loft.straight))
	func value(i: int) -> String: return ["%d/%d" % [loft.tapes.size(), Loft.TAPES], "", "", Loft.NOTES[loft.root], Loft.SCALES[loft.scale_][0], str(int(loft.bpm())), "On" if loft.straight else "Off"][i]
	func show_(_dt: float) -> void:
		var b := loft.beat(); for i in Loft.TAPES: var on: bool = i < loft.tapes.size(); var q: Node3D = _parts["w%d" % i]; var writing: bool = i == loft.tapes.size() and not loft.taking.is_empty() and b >= loft.taking.start; q.visible = on or writing or i == 0 or not demo; put(q, v((i - 1.5) * .46, 1.5, 1.18 + (.03 * absf(sin(b * PI)) if writing else 0.)), Basis(Vector3.RIGHT, b * .8 if on or writing else 0.), 1. if on or writing else .7)
	func title() -> String: return WHAT[pick]
	func hints() -> Array: return [[["A", "D"], "choose"], [["W", "S"], "change"], [["R"], "record"], [["Backspace"], "undo"], [["Esc"], "exit"]] if not Hands.pad else [[["{cross}"], "move"], [["{yes}"], "change"], [["{pause}"], "exit"]]
	func eye() -> Transform3D: return _look(at(1.25, -.45, 2.35), at(-.05, 1.9, 1.72))
	func wide() -> float: return 56.
	func draw_keys(on: CanvasItem, hud: Hud, S: Vector2) -> void:
		for i in WHAT.size():
			var x := S.x / 2. + (i - 3) * 62.; var r := Rect2(x - 29, S.y - 58, 58, 24); Px.panel(on, r, hud.c("plum2", 1) if i == pick else Look.ink(), hud.c("gold" if i == pick else "plum2", 2)); Icons.draw(on, Vector2(x - 4, S.y - 56), ("stop" if i == 0 and not loft.taking.is_empty() else ICONS[i]), hud.c("bad" if i == 0 else "pale", 2)); if value(i) != "": Px.write(on, Vector2(x, S.y - 43), value(i), hud.c("gold", 2), 1, 1)
		var b := loft.beat(); for i in Loft.TAPES:
			var r := Rect2(S.x / 2. - 98 + i * 50, S.y - 76, 46, 9); on.draw_rect(r.grow(1), Look.ink()); on.draw_rect(r, hud.c("plum2", 0)); if i >= loft.tapes.size(): continue
			for e in loft.tapes[i].events: if e.on: on.draw_rect(Rect2(r.position + Vector2(e.b / Loft.TAPE * 45., 1 + fposmod(e.pitch, 8.)), Vector2(1, 1)), hud.c("gold", 2))
			on.draw_rect(Rect2(r.position + Vector2(fposmod(b - loft.tapes[i].start, Loft.TAPE) / Loft.TAPE * 45., 0), Vector2(1, 9)), hud.c("bad", 2))
