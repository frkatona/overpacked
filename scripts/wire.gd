class_name Wire
extends MultiplayerPeerExtension
## A connection that can be made worse on purpose, for testing with --lag=80 --loss=3. What goes out waits here first, on both ends. It also says when a message
## wouldn't fit in one of Epic's packets.

var inner: MultiplayerPeer
var ms := 0
var loss := 0
var _late := []
var _there := {}
var _last := {}
var _target := 0
var _mode := MultiplayerPeer.TRANSFER_MODE_RELIABLE
var _channel := 0
static var biggest := 0
static var sent := 0

func _init(peer: MultiplayerPeer = null, delay := 0, lost := 0) -> void:
	inner = peer; ms = delay; loss = lost
	if inner == null: return
	inner.peer_connected.connect(func(id): _there[id] = true; peer_connected.emit(id))
	inner.peer_disconnected.connect(func(id): _there.erase(id); peer_disconnected.emit(id))
func _put_packet_script(data: PackedByteArray) -> Error:
	biggest = maxi(biggest, data.size()); sent += data.size()
	if data.size() > 1150: print("WIRE a message of %d bytes" % data.size())
	var due := Time.get_ticks_usec() / 1e6 + ms * randf_range(.9, 1.3) / 1000.
	if randf() * 100. < loss:
		if _mode != MultiplayerPeer.TRANSFER_MODE_RELIABLE: return OK
		due += ms * 2.5 / 1000.
	if _mode != MultiplayerPeer.TRANSFER_MODE_UNRELIABLE: var k := _mode * 100 + _channel; due = maxf(due, _last.get(k, 0.)); _last[k] = due
	_late.append([due, data, _target, _mode, _channel])
	return OK
func _poll() -> void:
	inner.poll()
	var now := Time.get_ticks_usec() / 1e6
	var i := 0
	while i < _late.size():
		if _late[i][0] > now: i += 1; continue
		var p: Array = _late[i]; _late.remove_at(i)
		if inner.get_connection_status() != CONNECTION_CONNECTED or p[2] > 0 and not _there.has(p[2]): continue
		inner.set_target_peer(p[2]); inner.transfer_mode = p[3]; inner.transfer_channel = p[4]; inner.put_packet(p[1])
func _get_packet_script() -> PackedByteArray: return inner.get_packet()
func _get_available_packet_count() -> int: return inner.get_available_packet_count()
func _get_packet_peer() -> int: return inner.get_packet_peer()
func _get_packet_mode() -> MultiplayerPeer.TransferMode: return inner.get_packet_mode()
func _get_packet_channel() -> int: return inner.get_packet_channel()
func _get_max_packet_size() -> int: return 1 << 24
func _set_target_peer(id: int) -> void: _target = id
func _set_transfer_mode(mode: MultiplayerPeer.TransferMode) -> void: _mode = mode
func _get_transfer_mode() -> MultiplayerPeer.TransferMode: return _mode
func _set_transfer_channel(channel: int) -> void: _channel = channel
func _get_transfer_channel() -> int: return _channel
func _get_connection_status() -> MultiplayerPeer.ConnectionStatus: return inner.get_connection_status() if inner else CONNECTION_DISCONNECTED
func _get_unique_id() -> int: return inner.get_unique_id()
func _is_server() -> bool: return inner.get_unique_id() == 1
func _is_server_relay_supported() -> bool: return inner.is_server_relay_supported()
func _is_refusing_new_connections() -> bool: return inner.refuse_new_connections
func _set_refuse_new_connections(on: bool) -> void: inner.refuse_new_connections = on
func _disconnect_peer(id: int, force: bool) -> void: inner.disconnect_peer(id, force)
func _close() -> void: _late.clear(); inner.close()
