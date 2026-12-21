extends RefCounted

const Room = preload("res://assets/challenges/sunset_sprint.gd")
# Preserve exact simulation positions until the final render interpolation.
# Two floats, a ten-bit input in a u16 and a pose byte with a facing bit.
const STRIDE = 11
enum Pose { IDLE, RUN_A, RUN_B, JUMP, FALL, DASH, SLIDE, CLING, FLOP }
const LEFT = 128
var limit = Room.LIMIT
var data = PackedByteArray()


static func pose(p):
	if p.flop > 0:
		return Pose.FLOP
	if p.slide > 0:
		return Pose.SLIDE
	if p.dash > 0:
		return Pose.DASH
	if p.clinging:
		return Pose.CLING
	if not p.ground:
		return Pose.JUMP if p.v.y < 0 else Pose.FALL
	if absf(p.v.x) > 45:
		return Pose.RUN_A if int(p.stride * 2) % 12 < 6 else Pose.RUN_B
	return Pose.IDLE


func append_tick(p, mask):
	var at = data.size()
	if at >= limit * STRIDE:
		return
	data.resize(at + STRIDE)
	data.encode_float(at, p.pos.x)
	data.encode_float(at + 4, p.pos.y)
	data.encode_u16(at + 8, mask)
	data[at + 10] = pose(p) | (LEFT if p.face < 0 else 0)


static func position(track, tick, room = Room):
	if tick == 0:
		return room.SPAWN * 4
	var at = (tick - 1) * STRIDE
	return Vector2(track.decode_float(at), track.decode_float(at + 4))


static func sample(track, tick, alpha, room = Room):
	if tick <= 0 or tick * STRIDE > track.size():
		return {}
	var pos = position(track, tick - 1, room).lerp(position(track, tick), alpha)
	var code = track[tick * STRIDE - 1]
	return {pos = (pos * 0.25).round(), face = -1 if code & LEFT else 1, pose = code & 127}


static func valid(track, ticks, room = Room):
	if ticks <= 0 or ticks > room.LIMIT or track.size() != ticks * STRIDE:
		return false
	var bounds = preload("res://assets/maps/arenas.gd").SIZES[room.ARENA]
	for i in ticks:
		var pos = position(track, i + 1)
		if not pos.is_finite() or pos.x < 0 or pos.x > bounds.x or absf(pos.y) > bounds.y:
			return false
		if track.decode_u16(i * STRIDE + 8) > 1023 or (track[i * STRIDE + 10] & 127) >= Pose.size():
			return false
	return true
