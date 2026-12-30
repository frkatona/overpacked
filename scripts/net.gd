extends Node
## Finding each other through Epic Online Services, peer to peer. The host opens a lobby whose ID is a short code; the others come in by that code, or off the list if the
## host leaves the door open, and connect straight to the host. With --here there is no service: several copies on one PC.
##
## A game outlives its host. When the host leaves, or falls silent, the others first try to reach them again, and then the one with the lowest seat opens the game
## in their place and everybody else goes there. Epic picks a new owner for the lobby by itself, and whoever that is hands it on to the real host.

signal opened
signal closed(why: String)
signal lost                  # the host is gone and the game stands still
signal moved                 # it has a host again: this copy, or one it is connected to
const LETTERS := "ABCDEFGHJKMNPQRSTVWXYZ23456789"
const BUCKET := "Overpacked 19"   # only copies with the same bucket see each other, so change it whenever the messages between players change
const SOCKET := "Overpacked"
const PORT := 7799
const SEATS := 4
const PATIENCE := 24.       # how long the next host is given to answer, since two routers may have to be talked round first
const SILENCE := 6.          # seconds without a word from the host before they're taken for gone

## Where settings are kept. Tests have a file of their own, so that they never touch the player's.
var cfg := "user://me.cfg"
var mode := "menu"   # menu, solo, host, client, and between: the host is gone and there isn't another yet
var here := false
var code := ""
var last_code := ""  # the game this player fell out of, to go back to
var notice := ""
var busy := false
var looking := false
var player := ""
var uid := ""        # who this copy is, whichever number it has just now
var args := {}
var lobby: HLobby
var public := true
var banned := {}
var ping := 0.       # there and back, in seconds
var voice: Voice
var welcome := false  # the host has let us in
var heirs := []      # everybody but the host, by seat: {uid, seat, name}
var host_uid := ""
var host_seat := 0
var status := ""     # what is being done about a missing host
var was_id := 1      # the number this copy has or had, for when the host is lost and it can no longer be asked for
var goodbye := Callable()
var _going := false
var _run := 0
var _dialled := false
var _heard_at := 0.
var _took_at := -1.
var _started := false
var _ahead := 0.     # how far the host's clock is ahead of this one
var _shift := 0.     # a new host goes on by the old one's clock
var _samples := []
var coming_back := 0      # which try it is, while this copy is getting itself back into a game it fell out of
var copied := false       # the code of the game just opened is on the clipboard
var _back_run := 0
var _signing := false
var _quiet := false       # signing in ahead of time says nothing
var _roundabout := false  # the straight way failed, so everything goes through Epic for now
var _not_there := false   # the last code led nowhere
var _kept_at := 0.
var _cushion := .1        # how far behind the host's luggage is shown
var _lates: Array[float] = []
var _shaky_until := 0.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args(): var p := a.trim_prefix("--").split("=", true, 1); args[p[0]] = p[1] if p.size() > 1 else "1"
	if args.has("lab"): cfg = "user://lab.cfg"
	var kept := ConfigFile.new(); kept.load(cfg)
	player = args.get("name", kept.get_value("me", "name", "Traveller %d" % randi_range(100, 999)))
	if args.has("steady"): _steady = 0.
	if not args.has("lab") and not args.has("here"): last_code = kept_code(kept, Time.get_unix_time_from_system())
	here = args.has("here"); uid = "%08x%08x" % [randi(), randi()]; voice = Voice.new(); add_child(voice)
	multiplayer.connected_to_server.connect(func(): _dialled = true)
	multiplayer.server_disconnected.connect(func(): if mode == "client": gone(false))
	get_tree().auto_accept_quit = false
	if ResourceLoader.exists("res://tools/lab.gd") and args.has("lab"): add_child(load("res://tools/lab.gd").new())
## What the scripts keep for everybody has to be gone before the graphics are, or the game crashes as it closes.
func _exit_tree() -> void: Fx.tidy(); Hero.tidy(); Monster.tidy(); Studio.tidy(); Doors.tidy(); Train.tidy(); Wood.tidy(); Shrine.tidy(); Town.tidy(); Thursday.tidy(); Line.tidy(); Deacon.tidy(); Evening.tidy(); Tube.tidy(); Arena.tidy(); Px.tidy(); Look.tidy()
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST: quit()
func quit() -> void:
	if _going: return
	await _farewell(); var l := lobby; lobby = null; mode = "menu"; busy = false; multiplayer.multiplayer_peer.close()
	if l: l.leave_async(); await _wait(.4)
	get_tree().quit()
func _process(_d: float) -> void:
	if mode == "client" and welcome and real() - _heard_at > SILENCE: gone(false)
	if lobby and code != "" and mode in ["host", "client"] and real() - _kept_at > 45.: remember()
	_ease(_d)
	if _took_at > 0. and real() - _took_at > 5.: _took_at = -1.; _claim()
## Writes the name down once whoever is typing it has finished.
func keep_player() -> void:
	player = player.strip_edges().left(16); if player.is_empty(): player = "Traveller"
	var kept := ConfigFile.new(); kept.load(cfg); kept.set_value("me", "name", player); kept.save(cfg)
func say(text: String) -> void:
	if _quiet and not busy: return
	notice = text
	if text != "": print("NET ", text)
func _fail(text: String) -> void:
	if _quiet: return
	busy = false; say(text)
func is_host() -> bool: return mode == "solo" or mode == "host"
## The number this copy goes by. Between two hosts there isn't one, so it is still the old one.
func id() -> int: return was_id if mode == "between" else multiplayer.get_unique_id()
func real() -> float: return Time.get_ticks_msec() / 1000.
func _wait(t: float) -> void: await get_tree().create_timer(t, true, false, true).timeout

# Signing in --------------------------------------------------------------------------

## The itch.io account when the itch app started the game, otherwise a nameless ID kept on this PC.
func _sign_in() -> bool:
	while _signing: await get_tree().process_frame     # one at a time: the list, a code and the page being opened may all want it at once
	if HAuth.product_user_id != "": uid = HAuth.product_user_id; return true
	_signing = true; var ok := await _really_sign_in(); _signing = false; return ok
## Signs in while the player is still reading the page, so that nobody waits for it afterwards.
func warm() -> void:
	if here or busy or looking or _signing or args.has("lab") or HAuth.product_user_id != "": return
	_quiet = true; await _sign_in(); _quiet = false
func _really_sign_in() -> bool:
	if HAuth.product_user_id != "": uid = HAuth.product_user_id; return true
	say("Connecting to Epic Online Services...")
	if not _started:
		var c := HCredentials.new()
		c.product_name = "Overpacked"; c.product_version = "1.0"; c.product_id = "7c08407918bc44d9a813f7998ba50424"; c.sandbox_id = "1cfeb8963867460b977f41682de9ebf7"
		c.deployment_id = "e263fcd4af304640a26ac8aab8aa4e9c"; c.client_id = "xyza7891vQybtTfzAE8Z1LXQC7MvOMRu"; c.client_secret = FileAccess.get_file_as_string("res://client.local").strip_edges()
		if c.client_secret == "": _fail("This copy has no client.local, so it can only be played alone"); return false
		if not await HPlatform.setup_eos_async(c): _fail("Epic Online Services didn't start"); return false
		_started = true
	var token := OS.get_environment("ITCHIO_API_KEY")
	if token != "":
		for type in [EOS.ExternalCredentialType.ItchioJwt, EOS.ExternalCredentialType.ItchioKey]:
			var o := EOS.Connect.LoginOptions.new(); o.credentials = EOS.Connect.Credentials.new(); o.credentials.token = token; o.credentials.type = type
			if await HAuth.login_game_services_async(o): uid = HAuth.product_user_id; return true
	if await HAuth.login_anonymous_async(player): uid = HAuth.product_user_id; return true
	_fail("Couldn't sign in: " + EOS.result_str(HAuth.last_result)); return false

# Opening, finding and joining ------------------------------------------------------------

func solo() -> void:
	if busy: return
	stay_out(); _fresh(); multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new(); mode = "solo"; say(""); opened.emit()
func _fresh() -> void: _relays(false); _lates.clear(); heirs.clear(); banned.clear(); host_seat = 0; _shift = 0.; _going = false; welcome = false; last_code = ""; status = ""; _took_at = -1.
## A game whose host is this copy, for whoever comes. On one PC every seat has a port of its own, so that a new host doesn't need the old one's.
func _serve(seat: int) -> bool:
	if here:
		var e := ENetMultiplayerPeer.new()
		if e.create_server(int(args.get("port", PORT)) + seat, SEATS - 1) != OK: return false
		_use(e); return true
	var p := EOSGMultiplayerPeer.new()
	if p.create_server(SOCKET) != OK: return false
	_use(p); return true
## Towards somebody else's game. True once connected.
## The straight way first. If that doesn't answer in a few seconds, the way round through Epic, without waiting for two routers to agree.
func _dial(who: String, seat: int, most: float) -> bool:
	var run := _run; var until := real() + most; var tries := 0
	while run == _run and real() < until:
		_dialled = false; var p: MultiplayerPeer
		if here: p = ENetMultiplayerPeer.new(); if p.create_client(args.get("at", "127.0.0.1"), int(args.get("port", PORT)) + seat) != OK: p = null
		if not here: p = EOSGMultiplayerPeer.new(); if p.create_client(SOCKET, who) != OK: p = null
		tries += 1
		if p:
			_use(p); var tried := real()
			while run == _run and not _dialled and real() < until and real() - tried < (1.5 if here else 5. if tries == 1 else 9.) and p.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED: await get_tree().process_frame
			if _dialled and run == _run: return true
			if run == _run: _unplug(); if tries == 1 and not here: _relays(true); if busy: say("No straight way there. Going round through Epic...")
		await _wait(.25)
	return false
func _relays(only: bool) -> void:
	if only == _roundabout or not _started: return
	var o := EOS.P2P.SetRelayControlOptions.new(); o.relay_control = EOS.P2P.RelayControl.ForceRelays if only else EOS.P2P.RelayControl.AllowRelays
	if EOS.is_success(EOS.P2P.P2PInterface.set_relay_control(o)): _roundabout = only
func _unplug() -> void: multiplayer.multiplayer_peer.close(); multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
func _use(p: MultiplayerPeer) -> void: multiplayer.multiplayer_peer = Wire.new(p, int(args.get("lag", 0)), int(args.get("loss", 0))) if args.has("lag") else p

func host(anybody := true) -> void:
	if busy or mode != "menu": return
	stay_out(); _fresh(); public = anybody; copied = false
	if here:
		if not _serve(0): say("Couldn't open a game on this PC"); return
		mode = "host"; host_uid = uid; code = "HERE"; say(""); opened.emit(); return
	busy = true
	if not await _sign_in(): return
	say("Opening a game...")
	for i in 3:
		var o := EOS.Lobby.CreateLobbyOptions.new()
		o.max_lobby_members = SEATS; o.permission_level = EOS.Lobby.LobbyPermissionLevel.PublicAdvertised if public else EOS.Lobby.LobbyPermissionLevel.InviteOnly; o.bucket_id = BUCKET; o.disable_host_migration = false; o.enable_join_by_id = true
		o.rejoin_after_kick_requires_invite = true; o.enable_rtc_room = true; o.rtc_room_join_action_type = EOS.Lobby.LobbyRTCRoomJoinActionType.ManualJoin; o.local_rtc_options = voice._options(); o.lobby_id = "P"
		for k in 4: o.lobby_id += LETTERS[randi() % LETTERS.length()]
		lobby = await HLobbies.create_lobby_async(o)
		if lobby: break
	if lobby == null: _fail("Couldn't open a lobby: " + EOS.result_str(HLobbies.last_result)); return
	if not _serve(0): lobby.leave_async(); lobby = null; _fail("Couldn't open a game"); return
	_watch(lobby); host_uid = uid; busy = false; mode = "host"; code = lobby.lobby_id; say(""); print("NET open as ", code, "" if public else ", by code only"); voice.enter(lobby); remember()
	if not public and not args.has("lab"): DisplayServer.clipboard_set(code); copied = true
	opened.emit(); news(1, false)

func join(what: String) -> void: stay_out(); await _join(what)
## A code that didn't work this once is still worth offering again, unless there is nobody there any more.
func _join(what: String, most := 25.) -> bool:
	var was := last_code; _not_there = false; var ok := await _really_join(what, most)
	if not ok and mode == "menu" and was != "":
		if not _not_there: last_code = was
		elif was == what.strip_edges().to_upper(): last_code = ""; forget()
	return ok
func _really_join(what: String, most: float) -> bool:
	if busy or mode != "menu": return false
	what = what.strip_edges().to_upper()
	if not here and what.length() != 5: say("A code has five letters, beginning with P"); return false
	_fresh(); busy = true; _run += 1; var seat := 0
	if here: say("Joining the copy on this PC..."); seat = int(args.get("seat", _back_seat))
	else:
		if not await _sign_in(): return false
		say("Joining %s..." % what); var said: int = await _enter_lobby(what)
		_not_there = said == EOS.Result.NotFound
		if lobby == null: _fail({EOS.Result.NotFound: "Nobody has a game open with that code", EOS.Result.LobbyTooManyPlayers: "That game is full", EOS.Result.LobbyNotAllowed: "That game isn't open to you"}.get(said, "Couldn't join: " + EOS.result_str(said))); return false
		host_uid = str(lobby.get_attribute_value("at", lobby.owner_product_user_id)); if lobby.get_member_by_product_user_id(host_uid) == null: host_uid = lobby.owner_product_user_id
		if host_uid == uid: lobby = null; _fail("That game was opened on this same PC. To try it alone, start two copies with -- --here"); return false
		_watch(lobby)
	# Getting through two routers can take a while, but not for ever.
	var run := _run; var ok := await _dial(host_uid, seat, 6. if here else most)
	if run != _run: return false   # thought better of it meanwhile
	busy = false
	if not ok:
		var l := lobby; lobby = null; if l: l.leave_async()
		say("The host didn't answer"); return false
	mode = "client"; was_id = multiplayer.get_unique_id(); code = lobby.lobby_id if lobby else "HERE"; host_seat = seat; _heard_at = real(); _samples.clear(); _ahead = 0.; ping = 0.; say(""); if lobby: voice.enter(lobby); remember()
	opened.emit(); return true

## The plugin's own way of joining goes into the voice room at once, with the microphone open. Here that is up to the player.
func _enter_lobby(what: String) -> int:
	var o := EOS.Lobby.JoinLobbyByIdOptions.new(); o.lobby_id = what; o.presence_enabled = false; o.local_rtc_options = voice._options(); o.rtc_room_join_action_type = EOS.Lobby.LobbyRTCRoomJoinActionType.ManualJoin
	var r: Dictionary = await EOS.Lobby.LobbyInterface.join_lobby_by_id(o).completed
	if EOS.is_success(r): lobby = HLobby.new(); lobby._init_from_id(what); lobby._apply_local_rtc_options(o.local_rtc_options); HLobbies._track(lobby)
	return r.result_code
## Games anybody can join, as {code, host, players, round, busy}, the fullest first.
func find() -> Array:
	if here or busy or looking: return []
	looking = true
	if not await _sign_in(): looking = false; return []
	var out := []
	for l in await HLobbies.search_by_bucket_id_async(BUCKET):
		if l.owner_product_user_id != uid and l.available_slots > 0: out.append({code = l.lobby_id, host = str(l.get_attribute_value("host", "Somebody")).left(16), players = l.max_members - l.available_slots, round = int(l.get_attribute_value("round", 1)), busy = int(l.get_attribute_value("busy", 0)) > 0})
	out.sort_custom(func(a, b): return a.players > b.players); looking = false
	if not busy and mode == "menu": say("" if out else "No open games just now")
	return out
## Any open game, or a new one for the next who asks.
func quick() -> void:
	if busy or mode != "menu": return
	stay_out(); say("Looking for an open game..."); while looking: await get_tree().process_frame
	for g in (await find()).slice(0, 3): if await _join(g.code, 14.): return
	if mode == "menu" and not busy: host(true)

func leave(why := "", want_back := false) -> void:
	stay_out()
	if _going or mode == "menu" and not busy: return
	await _farewell(); var was := mode; var l := lobby; if why != "" and was in ["client", "between"] and l: last_code = code   # it wasn't their wish, so they may want back in
	lobby = null; mode = "menu"; busy = false; _run += 1; welcome = false; _took_at = -1.; heirs.clear()
	_back_seat = host_seat; var to := code
	if l: l.leave_async()
	if why == "" or was != "menu" and not want_back: forget()
	_unplug(); hold(false); code = ""; status = ""; say(why); closed.emit(why)
	if want_back and to != "" and (not here or args.has("comeback")): last_code = to; _come_back(to)

# Back in after a mishap ---------------------------------------------------------------------------

var _back_seat := 0
## Falling out of a game that is still going on is nobody's wish, so this copy goes back by itself: three tries, unless the player starts something else.
func _come_back(to: String) -> void:
	var run := _back_run
	for i in 3:
		coming_back = i + 1; say("Getting you back in to %s. Try %d of 3" % [to, i + 1]); await _wait([2.5, 6., 12.][i])
		if run != _back_run or mode != "menu" or busy: return
		if await _join(to): coming_back = 0; return
		if run != _back_run: return
		if _not_there: break
	coming_back = 0; if mode == "menu" and not busy: say("That game is over" if _not_there else "Couldn't get back in. %s is still in the menu" % to)
func stay_out() -> void: _back_run += 1; coming_back = 0
## The game this copy is in is written down now and then, so that even after a crash the menu can offer the way back.
func remember() -> void:
	if here or code.length() != 5 or args.has("lab"): return
	_kept_at = real(); var k := ConfigFile.new(); k.load(cfg); k.set_value("last", "code", code); k.set_value("last", "at", Time.get_unix_time_from_system()); k.save(cfg)
func forget() -> void:
	if args.has("lab"): return
	var k := ConfigFile.new(); k.load(cfg); if k.has_section("last"): k.erase_section("last"); k.save(cfg)
static func kept_code(k: ConfigFile, now_: float) -> String:
	var c := str(k.get_value("last", "code", "")); var ago := now_ - float(k.get_value("last", "at", 0.)); return c if c.length() == 5 and ago >= 0. and ago < 900. else ""
## The code in whatever somebody has copied: "PX4T9", or "come on in, it's PX4T9!". Nothing if there isn't one.
static func code_in(text: String) -> String:
	var r := RegEx.create_from_string("(?<![A-Za-z0-9])P[%s]{4}(?![A-Za-z0-9])" % LETTERS); var m := r.search(text.left(400)); return m.get_string() if m else ""

# How good the lines are -------------------------------------------------------------------------------

## 3 good, 2 fair, 1 poor, 0 nothing for a while. For a guest the way to the host counts too, since everything comes through there.
func bars(line: Track) -> int: var b := line.bars(clock()); return b if mode != "client" else mini(b, 1 if ping > .32 else 2 if ping > .17 else 3)
## A word of warning before anything has to stop. It stays long enough to be read.
func shaky() -> String:
	if mode != "client" or not welcome: _shaky_until = 0.; return ""
	var quiet := real() - _heard_at; if quiet > 1.3: _shaky_until = real() + 1.5
	return "" if real() >= _shaky_until else "The host has gone quiet. Holding on" if quiet > 1.3 else "The host is back"
## The host tells the others before leaving, and hands the lobby on, so that they can go on at once.
func _farewell() -> void:
	if mode != "host" or heirs.is_empty(): return
	_going = true; if goodbye.is_valid(): goodbye.call()
	await _wait(.25)
	if lobby and lobby.is_owner(): var m := lobby.get_member_by_product_user_id(heirs[0].uid); if m: m.promote_async(); await _wait(.5)
	_going = false

# When the host is gone ------------------------------------------------------------------------

## They said goodbye, or they have just gone quiet.
func gone(said: bool) -> void:
	if mode != "client": return
	if not welcome: leave("The host didn't let you in"); return
	mode = "between"; welcome = false; _run += 1; hold(true); print("NET the host is gone%s; next are %s" % [", and said so" if said else "", heirs.map(func(h): return h.name)]); lost.emit(); _search(said)
func _search(said: bool) -> void:
	var run := _run; _unplug()
	if not said:
		status = "Trying to reach them again"
		if await _dial(host_uid, host_seat, 4. if here else 7.): _found(host_uid, host_seat); return
	for h in heirs.duplicate():
		if run != _run or mode != "between": return
		if h.uid == uid:
			for i in 8:
				if _serve(h.seat): _take(h.seat); return
				await _wait(.4); if run != _run: return
			continue
		status = "%s is taking over" % h.name
		if await _dial(h.uid, h.seat, PATIENCE if not here else 12.): _found(h.uid, h.seat); return
	if run == _run and mode == "between": leave("The host has left, and nobody could take over", true)
func _found(who: String, seat: int) -> void: mode = "client"; host_uid = who; host_seat = seat; _heard_at = real(); _samples.clear(); moved.emit(); was_id = multiplayer.get_unique_id(); _keep_lobby()
func _take(seat: int) -> void:
	_shift = _ahead + ping * .5; mode = "host"; host_uid = uid; host_seat = seat; status = "You're the host now"; print("NET taking over"); _took_at = real() if lobby else -1.; moved.emit(); _keep_lobby()
func _watch(l: HLobby) -> void: l.lobby_owner_changed.connect(_keep_lobby); l.lobby_updated.connect(_others_went_on); l.left.connect(_out_of_lobby.bind(l))
## The lobby ought to belong to whoever has the game.
func _keep_lobby() -> void:
	if lobby == null: return
	if lobby.is_owner():
		if mode == "host": lobby.set_attribute("host", player); lobby.set_attribute("at", uid); await lobby.update_async()
		elif mode == "client" and host_uid != uid: var m := lobby.get_member_by_product_user_id(host_uid); if m: await m.promote_async()
	elif mode == "host" and heirs.is_empty() and _took_at < 0.: leave("The others went on without you", true)
## A new host who still doesn't own the lobby says so in it. The old one, if they only had a hiccup, sees that and gives it up.
func _claim() -> void: if mode == "host" and lobby and not lobby.is_owner(): lobby.set_current_member_attribute("took", 1); lobby.update_async()
func _others_went_on() -> void:
	if mode != "host" or lobby == null or not lobby.is_owner() or not heirs.is_empty(): return
	for m in lobby.members: if m.product_user_id != uid and int(m.get_attribute_value("took", 0)) > 0: _run += 1; await m.promote_async(); leave("The others went on without you", true); return
func _out_of_lobby(why: int, l: HLobby) -> void:
	if l != lobby: return
	lobby = null
	if why == HLobby.LeaveReason.KICKED: leave("The host showed you the door")
	elif mode == "host": code = ""; say("The line to Epic is down. Nobody new can join")
## What the list says about this game.
func news(round_: int, fighting: bool) -> void:
	if mode != "host" or lobby == null or not lobby.is_owner(): return
	for q in [["host", player], ["at", uid], ["round", round_], ["busy", int(fighting)]]: lobby.set_attribute(q[0], q[1])
	lobby.update_async()
func set_public(on: bool) -> void:
	public = on
	if lobby and lobby.is_owner(): lobby.permission_level = EOS.Lobby.LobbyPermissionLevel.PublicAdvertised if on else EOS.Lobby.LobbyPermissionLevel.InviteOnly; lobby.update_async()
## Shows somebody the door, for as long as this game lasts.
func show_out(peer: int, who: String) -> void:
	banned[who] = true; if lobby: var m := lobby.get_member_by_product_user_id(who); if m: m.kick_async()
	await _wait(.3); if mode == "host" and peer in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(peer)
## Who a number really is, if Epic can tell; nobody can pass for somebody else then.
func sure_of(peer: int, says: String) -> String: var p := multiplayer.multiplayer_peer; var e: Variant = p.inner if p is Wire else p; return e.get_peer_user_id(peer) if e is EOSGMultiplayerPeer and e.get_peer_user_id(peer) != "" else says

# One clock for everybody -------------------------------------------------------------------

var _held := -1.
var _missed := 0.
var _steady := -1.          # with --steady the clock goes by the steps, not by the time they take: for filming
func _physics_process(d: float) -> void: if _steady >= 0. and _held < 0.: _steady += d
## Playing alone, a pause stops the clock itself: rounds, rings and lifts all go by it. So does a missing host.
func hold(on: bool) -> void:
	var t := Time.get_ticks_usec() / 1e6 * Engine.time_scale
	if on and _held < 0.: _held = t - _missed
	elif not on and _held >= 0.: _missed = t - _held; _held = -1.
func clock() -> float: return _held if _held >= 0. else _steady if _steady >= 0. else Time.get_ticks_usec() / 1e6 * Engine.time_scale - _missed   # tests run faster than life
## The host's clock, as near as can be told. Lifts and the carousel run on it.
func now() -> float: return clock() + (_ahead + ping * .5 if mode in ["client", "between"] else _shift)
## What a message from the host that just arrived says of its clock. The one that took the least time to get here is the one to believe.
func heard(host_time: float) -> void:
	_heard_at = real(); _samples.append([clock(), host_time - clock()])
	while _samples[0][0] < clock() - 4. or _samples.size() > 120: _samples.pop_front()
	var best := -INF
	for s in _samples: best = maxf(best, s[1])
	_ahead = best if absf(best - _ahead) > .25 else lerpf(_ahead, best, .1)
	_lates.append(best - (host_time - clock())); if _lates.size() > 90: _lates.pop_front()
## The moment to show everybody else at: a little in the past, so that there is always a later message to glide to.
## How little that can be depends on the line, and it only ever drifts from one to the other.
func shown() -> float: return clock() + _ahead - _cushion
func _ease(d: float) -> void:
	if _lates.is_empty(): _cushion = .1; return
	var s := _lates.duplicate(); s.sort(); var want := clampf(.065 + s[mini(s.size() - 1, int(s.size() * .97))], .1, .3)
	_cushion = move_toward(_cushion, want, d * (.2 if want > _cushion else .03))
