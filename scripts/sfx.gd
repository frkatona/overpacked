extends Node
## Sounds by the name of their file, and the two tunes.

var sound := .8
var music := .5
var duck := 1.             # how much of the music is left while somebody talks
var _all := {}
var _flat: Array[AudioStreamPlayer] = []
var _placed: Array[AudioStreamPlayer3D] = []
var _tunes := {}
var _now := ""
var _last := {}
var tally := {}            # how often each has been asked for, for the tests

var _hums := {}            # what goes on for as long as something says so: name -> {p, want, age}

var _speed := 1.
var _want := 1.
## A hand on the tape: the music drags to a stop, or picks up again.
func hold(on: bool) -> void: _want = 0. if on else 1.; if not on: _speed = maxf(_speed, .25)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var top := AudioEffectHardLimiter.new(); top.ceiling_db = -1.; top.pre_gain_db = -2.; AudioServer.add_bus_effect(0, top)   # jingles pile up; the dirt in them is meant, any more isn't
	var kept := ConfigFile.new()
	if kept.load(Net.cfg) == OK: sound = kept.get_value("me", "sound", sound); music = kept.get_value("me", "music", music)
	if Net.args.has("quiet"): sound = 0.; music = 0.
	for f in ResourceLoader.list_directory("res://audio"):
		if f.get_extension() == "wav": _all[f.get_basename()] = load("res://audio/" + f)
	for i in 12: var p := AudioStreamPlayer.new(); add_child(p); _flat.append(p)
	for i in 28: var p := AudioStreamPlayer3D.new(); p.unit_size = 9.; p.max_distance = 70.; p.attenuation_filter_cutoff_hz = 20500; add_child(p); _placed.append(p)
	for n in ["tune_pack", "tune_fight", "tune_fitting", "tune_coat", "tune_menu", "tune_wood", "tune_town", "tune_thursday", "tune_jubilee", "tune_roo", "tune_upper", "tune_evening"]:
		var s: AudioStreamWAV = _all[n]; s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate)
		var p := AudioStreamPlayer.new(); p.stream = s; p.volume_db = -80; add_child(p); _tunes[n] = p
func play(what: String, at: Variant = null, volume := 1., pitch := 1., in_tune := false) -> void:
	# The same sound twenty times in one moment is only loud.
	tally[what] = tally.get(what, 0) + 1; var t := Time.get_ticks_msec()
	if t - _last.get(what, -99) < 35 or sound <= 0.: return
	_last[what] = t
	var pool: Array = _flat if at == null else _placed
	for p in pool:
		if p.playing: continue
		p.stream = _all[what]; p.volume_db = linear_to_db(volume * sound); p.pitch_scale = pitch * randf_range(.95, 1.05) if at != null and not in_tune else pitch
		if at != null: p.global_position = at
		p.play(); return
## A sound that goes on. Whoever makes it has to say so again every frame, or it dies away.
func hum(what: String, at: Vector3, volume: float, pitch := 1.) -> void:
	if not _hums.has(what):
		var s: AudioStreamWAV = _all[what]; s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate)
		var p := AudioStreamPlayer3D.new(); p.stream = s; p.unit_size = 9.; p.max_distance = 70.; p.attenuation_filter_cutoff_hz = 20500; p.volume_db = -80.; add_child(p); _hums[what] = {p = p, want = 0., age = 0.}
	var h: Dictionary = _hums[what]; h.want = volume; h.age = 0.; h.p.global_position = at; h.p.pitch_scale = clampf(pitch, .05, 4.)
func tune(n: String) -> void:
	if n == _now: return
	_now = n
	if n != "" and music > 0.: _tunes[n].play()
func _process(d: float) -> void:
	for h in _hums.values():
		h.age += d; var v := move_toward(db_to_linear(h.p.volume_db), h.want * sound if h.age < .12 else 0., d * 3.); h.p.volume_db = linear_to_db(maxf(v, .0001))
		if v > .002 and not h.p.playing: h.p.play(randf() * 1.5)
		elif v <= .002 and h.p.playing: h.p.stop()
	_speed = move_toward(_speed, _want, d * (2.4 if _want < 1. else 3.2)); for n in _tunes: _tunes[n].pitch_scale = maxf(.02, _speed); _tunes[n].stream_paused = _speed <= .03
	for n in _tunes:
		var p: AudioStreamPlayer = _tunes[n]
		var v := move_toward(db_to_linear(p.volume_db), music * .55 * duck if n == _now else 0., d * .6)
		p.volume_db = linear_to_db(maxf(v, .0001))
		if p.playing and v <= .001 and n != _now: p.stop()
		elif not p.playing and n == _now and music > 0.: p.play()
func keep() -> void: var k := ConfigFile.new(); k.load(Net.cfg); k.set_value("me", "sound", sound); k.set_value("me", "music", music); k.save(Net.cfg)
