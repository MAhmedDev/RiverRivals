class_name HouseFront extends Node3D
## Don Eusebio puts something up: the front of his house across the street, or all of it round himself, plate after plate. When the time is over it folds down again.
const SIDES := 13
var game: MatchView
var door: Door
var zone: Zone
var parts: Array[MeshInstance3D] = []
var shake := 0.0
var knocks := 0

func _ready() -> void:
	if door:
		position = Vector3(door.pos.x, game.scenery.foot_y(door.pos), door.pos.y)
		rotation.y = atan2(-door.way.y, door.way.x)
		parts.append(Creatures.spawn("p_front"))
	else:
		position = Vector3(zone.pos.x, game.scenery.foot_y(zone.pos), zone.pos.y)
		for i in SIDES:                       # one length is missing: that is the way out
			if i != 3:
				parts.append(Creatures.spawn("p_wall_w" if i % 3 == 0 else "p_wall"))
				parts[-1].set_meta("turn", TAU * i / SIDES)
	for p in parts:
		add_child(p)
	_process(0.0)

func _process(dt: float) -> void:
	var now := game.world.t + game.acc
	var born := door.born if door else zone.born
	var end := door.until if door else zone.at
	visible = game.me == null or (door.team if door else zone.team) == game.my_team or game.fog_at_point(door.pos if door else zone.pos) > 0.3
	if now > end + 0.35 or (door and not game.world.doors.has(door) and now < end):
		queue_free()
		return
	if door and door.knocks != knocks:
		knocks = door.knocks
		shake = 1.0
	shake = maxf(0.0, shake - dt * 4.0)
	var down := smoothstep(end, end + 0.30, now)
	for i in parts.size():
		var p := parts[i]
		var up := clampf((now - born - 0.018 * i) / 0.17, 0.0, 1.0)
		up = up * (1.0 + 0.35 * sin(PI * up))      # overshoots a little and settles
		if door:
			p.scale = Vector3(1.0, maxf(0.01, up), 1.0)
			p.rotation.z = -1.45 * down * down + 0.05 * shake * sin(now * 48.0)
		else:
			var turn: float = p.get_meta("turn")
			p.position = Vector3(cos(turn), 0.0, -sin(turn)) * (zone.radius - 0.06)
			p.rotation = Vector3(0.0, turn, -1.5 * down * down)
			p.scale = Vector3(1.0, maxf(0.01, up), 1.12)
