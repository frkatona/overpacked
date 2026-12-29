class_name Voice
extends Node
## Talking to each other, through Epic's voice rooms: every lobby has one. It stays when the host doesn't, because it belongs to the lobby. Nothing leaves the microphone
## unless the button is held, or the player has asked for it to be open always.

enum {OFF, HOLD, OPEN}
const HOWS := ["Off", "Hold", "Always"]
var how := HOLD
var loud := .5              # half is as loud as it was said
var mic := ""               # Epic's number for the microphone; nothing means the one Windows uses
var mics := []              # {id, name}
var hushed := {}            # whom this player doesn't want to hear
var live := false           # the microphone is open
var trouble := ""
var pretend := {}           # who is said to be talking, for tests without the service
var typing := func() -> bool: return false
var _lobby: HLobby
var _busy := false
var _tail := 0.
var _again := 0.
var _tone := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; var f := ConfigFile.new()
	if f.load(Net.cfg) == OK: how = clampi(f.get_value("me", "voice", HOLD), OFF, OPEN); loud = clampf(f.get_value("me", "voices", .5), 0., 1.); mic = str(f.get_value("me", "mic", ""))
func keep() -> void: var f := ConfigFile.new(); f.load(Net.cfg); f.set_value("me", "voice", how); f.set_value("me", "voices", loud); f.set_value("me", "mic", mic); f.save(Net.cfg)
func there() -> bool: return _lobby != null and _lobby.rtc_room_connected
func _options() -> Dictionary:   # tests send a tone of their own and never open the microphone
	var test := Net.args.has("tone"); return {flags = 1 if Net.args.has("echo") else 0, use_manual_audio_input = test, use_manual_audio_output = test or Net.args.has("quiet"), local_audio_device_input_starts_muted = true}
## Into the room of a lobby that has just been opened or joined.
func enter(l: HLobby) -> void:
	_lobby = l; live = false; trouble = ""; _busy = false; hushed.clear()
	if how != OFF: await _join()
func _join() -> void:
	var l := _lobby
	if l == null or not l.rtc_room_enabled or l.rtc_room_connected: return
	var o := EOS.Lobby.JoinRTCRoomOptions.new(); o.lobby_id = l.lobby_id; o.local_rtc_options = _options(); var r: Dictionary = await EOS.Lobby.LobbyInterface.join_rtc_room(o).completed
	if l != _lobby: return
	if not EOS.is_success(r): trouble = "Voice chat isn't working just now"; print("VOICE ", EOS.result_str(r)); return
	await look_for_mics(); if l == _lobby: _level(); _pick()
func leave_room() -> void:
	live = false
	if there(): var o := EOS.Lobby.LeaveRTCRoomOptions.new(); o.lobby_id = _lobby.lobby_id; await EOS.Lobby.LobbyInterface.leave_rtc_room(o).completed
func set_how(n: int) -> void:
	how = posmod(n, 3); keep()
	if how == OFF: leave_room()
	else: _join()
func set_loud(x: float) -> void: loud = x; keep(); _level()
func _level() -> void: if there(): var o := EOS.RTCAudio.UpdateReceivingVolumeOptions.new(); o.room_name = _lobby.rtc_room_name; o.volume = loud * 100.; EOS.RTCAudio.RTCAudioInterface.update_receiving_volume(o)
func look_for_mics() -> void:
	if not HPlatform.is_ready(): return
	var r: Dictionary = await EOS.RTCAudio.RTCAudioInterface.query_input_devices_information().completed; mics.clear()
	for d in r.get("input_devices", []): mics.append({id = str(d.get("device_id", "")), name = str(d.get("device_name", "?"))})
	if there() and mics.is_empty(): trouble = "No microphone found. You can still listen"
	elif trouble.begins_with("No micro"): trouble = ""
func mic_name() -> String:
	for m in mics: if m.id == mic: return m.name
	return "Default"
func next_mic(d: int) -> void: var ids := [""] + mics.map(func(m): return m.id); mic = ids[posmod(maxi(0, ids.find(mic)) + d, ids.size())]; keep(); _pick()
func _pick() -> void:
	if not HPlatform.is_ready() or HAuth.product_user_id == "": return
	if mic != "" and not mics.is_empty() and not mics.any(func(m): return m.id == mic): mic = ""   # it has been unplugged
	var o := EOS.RTCAudio.SetInputDeviceSettingsOptions.new(); o.real_device_id = mic; await EOS.RTCAudio.RTCAudioInterface.set_input_device_settings(o).completed
## Not to hear somebody. Only on this copy, and they aren't told.
func hush(who: String, on: bool) -> void:
	if on: hushed[who] = true
	else: hushed.erase(who)
	if _lobby: var m := _lobby.get_member_by_product_user_id(who); if m: m.set_muted_async(on)
func speaking(who: String) -> bool:
	if hushed.has(who): return false
	if pretend.has(who): return pretend[who]
	if not there(): return false
	var m := _lobby.get_member_by_product_user_id(who); return m != null and m.rtc_state.is_talking
func anyone() -> bool:
	for w in pretend: if speaking(w): return true
	if there(): for m in _lobby.members: if speaking(m.product_user_id): return true
	return false
func _process(dt: float) -> void:
	if _lobby != Net.lobby: _lobby = Net.lobby; live = false
	Sfx.duck = move_toward(Sfx.duck, .35 if anyone() else 1., dt * 3.)   # the music makes room for whoever is talking
	if not there(): live = false; return
	_tail = .3 if Hands.held("talk") and not typing.call() else _tail - dt; _again -= dt
	if not hushed.is_empty() and Engine.get_process_frames() % 90 == 0: for m in _lobby.members: if hushed.has(m.product_user_id) and m.rtc_state.is_in_rtc_room and not m.is_muted(): m.set_muted_async(true)   # whoever left and came back
	var want := how == OPEN or how == HOLD and _tail > 0.
	if Net.args.has("tone") and live: _hum()
	if want == live or _busy or _again > 0.: return
	_busy = true; var me := _lobby.get_current_member(); var ok: bool = me != null and await me.set_muted_async(not want); _busy = false; if ok: live = want
	else: _again = 2.
func _hum() -> void:
	while _tone < Time.get_ticks_msec() / 10:
		if _tone < Time.get_ticks_msec() / 10 - 10: _tone = Time.get_ticks_msec() / 10
		var b := EOS.RTCAudio.AudioBuffer.new(); var f := PackedInt32Array(); for q in 480: var s := (_tone * 480 + q) / 48000.; f.append(int((sin(s * TAU * 170.) + .6 * sin(s * TAU * 340.) + .5 * sin(s * TAU * 850.) + .3 * sin(s * TAU * 2400.)) * 7000. * absf(sin(s * 9.))))
		b.frames = f; var o := EOS.RTCAudio.SendAudioOptions.new(); o.room_name = _lobby.rtc_room_name; o.buffer = b; EOS.RTCAudio.RTCAudioInterface.send_audio(o); _tone += 1
