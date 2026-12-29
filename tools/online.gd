extends Node
## The real service, as far as one PC can go. It opens a lobby, looks for it as a stranger would, goes into its voice room and sends a tone there; the microphone stays shut.
##   -- --lab --online=open --tone --echo     -- --lab --online=shut --tone     -- --lab --online=logic   (who gets the lobby when a host is lost, without the service)
var bad := 0
func check(what: String, ok: bool, saw: Variant = "") -> void:
	if not ok: bad += 1
	print("ONLINE ", "ok    " if ok else "FAIL  ", what, "" if str(saw) == "" else "   (%s)" % str(saw))
func wait(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func _ready() -> void:
	while get_tree().current_scene == null or not "phase" in get_tree().current_scene or get_tree().current_scene.hud == null: await get_tree().process_frame
	get_tree().create_timer(60., true, false, true).timeout.connect(func(): print("ONLINE FAIL  took too long"); get_tree().quit(1)); await wait(.5)
	if Net.args.online == "logic": await _logic()
	else: await _real(Net.args.online == "open")
	print("ONLINE %s " % Net.args.online, "ALL GOOD" if bad == 0 else "%d FAILED" % bad); if Net.mode != "menu": await Net.leave("")
	await wait(.5); Net.quit()
func _real(open: bool) -> void:
	var g := get_tree().current_scene; Net.voice.how = Voice.HOLD; await Net.host(open); check("a game is open", Net.mode == "host" and Net.lobby != null and g.phase == g.PACK, Net.notice); if Net.lobby == null: return
	check("it can outlive its host", Net.lobby.allow_host_migration); var all := []; var mine := []; var t := Net.real()
	while mine.is_empty() and Net.real() - t < (14. if open else 9.): await wait(1.); all = await HLobbies.search_by_bucket_id_async(Net.BUCKET); mine = all.filter(func(l): return l.lobby_id == Net.code)   # Epic takes a few seconds to put it there
	check("strangers find it on the list" if open else "it isn't on the list", mine.size() == int(open), "%d on it after %.0f s" % [all.size(), Net.real() - t]); var by_code := await HLobbies.search_by_lobby_id_async(Net.code); check("the code finds it", by_code.size() == 1)
	if open and not mine.is_empty(): var l: HLobby = mine[0]; check("the list says who, which round, and where", l.get_attribute_value("host") == Net.player and int(l.get_attribute_value("round")) == 1 and l.get_attribute_value("at") == Net.uid, "%s, round %s" % [l.get_attribute_value("host"), l.get_attribute_value("round")]); Net.news(4, true); await wait(2.5); l = (await HLobbies.search_by_lobby_id_async(Net.code))[0]; check("and keeps up", int(l.get_attribute_value("round")) == 4 and int(l.get_attribute_value("busy")) == 1)
	Net.set_public(not open); t = Net.real(); var there := open
	while there == open and Net.real() - t < 14.: await wait(1.); there = (await HLobbies.search_by_bucket_id_async(Net.BUCKET)).any(func(l): return l.lobby_id == Net.code)
	check("the door can be shut" if open else "the door can be opened", there != open, "after %.0f s" % (Net.real() - t)); Net.set_public(open)
	var v := Net.voice; check("the voice room is there", v.there(), v.trouble); check("with every microphone to choose from", not v.mics.is_empty(), "%d" % v.mics.size()); check("and mine is shut", not v.live and Net.lobby.get_current_member().is_muted())
	if v.mics.size() > 1: v.next_mic(1); await wait(.3); check("another can be picked", v.mic == v.mics[0].id and v.mic_name() == v.mics[0].name); v.next_mic(-1); check("and the usual one again", v.mic == "")
	var heard := [0, 0]
	if Net.args.has("echo"):
		var o := EOS.RTCAudio.AddNotifyAudioBeforeRenderOptions.new(); o.room_name = Net.lobby.rtc_room_name; o.unmixed_audio = false; EOS.RTCAudio.RTCAudioInterface.add_notify_audio_before_render(o)
		IEOS.rtc_audio_interface_audio_before_render.connect(func(d):
			var b: Variant = d.get("buffer"); var f: Variant = b.get("frames") if b else null
			if f != null: for i in range(0, f.size(), 16): heard[0] = maxi(heard[0], absi(f[i])); heard[1] += 1)
	await wait(.5); var before: int = heard[0]; var e := InputEventKey.new(); e.physical_keycode = KEY_V; e.keycode = KEY_V; e.pressed = true; Input.parse_input_event(e); await wait(.6); check("holding V opens it", v.live, v.trouble); await wait(3.); e = e.duplicate(); e.pressed = false; Input.parse_input_event(e); await wait(1.); check("letting go shuts it", not v.live and Net.lobby.get_current_member().is_muted())
	if Net.args.has("echo"): check("Epic's voice server sends back what was said", heard[0] > before + 300, "quiet %d, talking %d, %d pieces" % [before, heard[0], heard[1]])
	v.set_how(Voice.OFF); await wait(1.5); check("switched off, it leaves the room", not v.there()); v.set_how(Voice.OPEN); await wait(3.); check("always on, it's back and open", v.there() and v.live); v.set_how(Voice.HOLD); await wait(.8); check("and shut again", not v.live)
	Net._relays(true); var way: int = HP2P.get_relay_control(); Net._relays(false); check("the way round through Epic can be switched on and off", way == EOS.P2P.RelayControl.ForceRelays and HP2P.get_relay_control() == EOS.P2P.RelayControl.AllowRelays, "%d, %d" % [way, HP2P.get_relay_control()])
	var code := Net.code; await Net.leave(""); await wait(1.5); check("leaving closes it", Net.mode == "menu" and (await HLobbies.search_by_lobby_id_async(code)).is_empty())
## Lobbies that aren't there, to see who does what when they change hands.
class Somebody extends HLobbyMember:
	var log_: Array
	func promote_async() -> bool:
		log_.append("promote " + product_user_id)
		return true
class Nowhere extends HLobby:
	var log_ := []; var mine := false
	func is_owner(_p := "") -> bool: return mine
	func update_async() -> bool:
		log_.append("update")
		return true
	func leave_async() -> bool:
		log_.append("leave")
		return true
	func set_attribute(k: String, v: Variant, _x := EOS.Lobby.LobbyAttributeVisibility.Public) -> bool:
		log_.append("%s=%s" % [k, v])
		return true
	func set_current_member_attribute(k: String, v: Variant, _x := EOS.Lobby.LobbyAttributeVisibility.Public) -> bool:
		log_.append("me %s=%s" % [k, v])
		return true
	func who(id: String, took := 0) -> void: var m := Somebody.new(self); m.product_user_id = id; m.log_ = log_; members.append(m); if took: m.attributes.append({key = "took", value = took})
func _lobby(mine: bool) -> Nowhere: var l := Nowhere.new(); l.lobby_id = "PTEST"; l.mine = mine; l.who("ada"); l.who("bo"); l.who("cy"); return l
func _logic() -> void:
	var l := _lobby(true); Net.uid = "bo"; Net.lobby = l; Net.mode = "host"; Net.heirs = [{uid = "cy", seat = 2, name = "Cy"}]; await Net._keep_lobby(); check("a new host who has the lobby puts their name on it", "at=bo" in l.log_ and "update" in l.log_, l.log_)
	l = _lobby(true); Net.uid = "cy"; Net.lobby = l; Net.mode = "client"; Net.host_uid = "bo"; await Net._keep_lobby(); check("a guest who is given it hands it to the host", l.log_ == ["promote bo"], l.log_)
	l = _lobby(false); Net.lobby = l; await Net._keep_lobby(); check("a guest who isn't does nothing", l.log_.is_empty(), l.log_)
	l = _lobby(false); Net.uid = "bo"; Net.lobby = l; Net.mode = "host"; Net._took_at = Net.real(); Net._keep_lobby(); check("a new host who hasn't got it yet waits", l.log_.is_empty() and Net.mode == "host", l.log_); await wait(5.4); check("and after five seconds says so", "me took=1" in l.log_, l.log_)
	l = _lobby(true); l.members.clear(); l.who("ada"); l.who("bo", 1); Net.uid = "ada"; Net.lobby = l; Net.mode = "host"; Net.heirs = []; Net._took_at = -1.; Net.code = "PTEST"; await Net._others_went_on(); await wait(.1); check("an old host left alone, whose friends went on, lets go of it", "promote bo" in l.log_ and "leave" in l.log_ and Net.mode == "menu", l.log_)
	l = _lobby(true); l.members.clear(); l.who("ada"); l.who("bo", 1); Net.lobby = l; Net.mode = "host"; Net.heirs = [{uid = "bo", seat = 1, name = "Bo"}]; await Net._others_went_on(); check("but not while somebody is still there", l.log_.is_empty() and Net.mode == "host", l.log_)
	l = _lobby(false); Net.lobby = l; Net.mode = "client"; Net.welcome = true; Net.code = "PTEST"; Net._out_of_lobby(HLobby.LeaveReason.KICKED, l); await wait(.1); check("whoever is shown the door is told", Net.mode == "menu" and Net.notice.contains("door"), Net.notice); Net.lobby = null; Net.mode = "menu"
