class_name Hammock extends Node3D
## Number six: Captain Casimiro's hammock round an ally. It swings while it lasts, and further when a blow has just gone past.
var game: MatchView
var who: Unit
var until := 0.0
var cloth: MeshInstance3D
var age := 0.0
var swing := 1.0
var swayed := false

func _ready() -> void:
	cloth = Creatures.spawn("p_hammock")
	add_child(cloth)
	_process(0.0)

func _process(dt: float) -> void:
	var v: UnitView = game.views.get(who.id)
	var left := until - game.world.t
	if v == null or not who.alive or left <= 0.0:
		queue_free()
		return
	if who.sway_until < 0.0 and not swayed:
		swayed = true
		swing = 3.2
	age += dt
	swing = lerpf(swing, 1.0, 1.0 - exp(-dt * 3.0))
	visible = v.visible
	position = v.position
	rotation.y = v.rotation.y
	var up := minf(1.0, age / 0.16)
	cloth.scale = Vector3.ONE * up * minf(1.0, left / 0.2) * (1.0 + 0.16 * (1.0 - up))
	cloth.position.y = 0.10
	cloth.rotation = Vector3(deg_to_rad(7.0) * swing * sin(age * 5.2), 0.0, 0.0)
