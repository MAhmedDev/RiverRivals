class_name NightBoat extends Node3D
## The night boat goes round the edge of Captain Casimiro's ring, with its lamps lit, for as long as the ring lasts.
var game: MatchView
var zone: Zone
var boats: Array[MeshInstance3D] = []

func _ready() -> void:
	for i in 2:
		boats.append(Creatures.spawn("p_nightboat"))
		add_child(boats[i])
	_process(0.0)

func _process(_dt: float) -> void:
	var now := game.world.t + game.acc
	if zone.dead or now > zone.at + 0.3:
		queue_free()
		return
	visible = zone.team == game.my_team or game.me == null or game.fog_at_point(zone.pos) > 0.3
	var at := game.drawn_at(zone.src)
	position = Vector3(at.x, game.scenery.foot_y(at), at.y)
	var size := minf(1.0, (now - zone.born) / 0.25) * clampf((zone.at + 0.3 - now) / 0.3, 0.0, 1.0)
	for i in 2:
		var a := now * 1.15 + PI * i
		boats[i].position = Vector3(cos(a), 0.0, -sin(a)) * (zone.radius - 0.55) + Vector3(0, 0.03 * sin(now * 4.0 + i), 0)
		boats[i].rotation = Vector3(0.05 * sin(now * 2.6 + i), a + PI * 0.5, 0.04 * sin(now * 3.3))
		boats[i].scale = Vector3.ONE * maxf(0.01, size)
