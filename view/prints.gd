class_name Prints extends MultiMeshInstance3D
## Wet prints of whoever has come out of the water. Shows World.prints, changes nothing: the fog hides those nobody of ours can see.
const MOST := 220
var game: MatchView

func _ready() -> void:
	var pl := PlaneMesh.new()
	pl.size = Vector2(0.92, 0.50)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = pl
	multimesh.instance_count = MOST
	multimesh.visible_instance_count = 0
	material_override = Fx.shader_mat("print")
	material_override.render_priority = 2
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 200.0

func _process(_dt: float) -> void:
	var w := game.world
	var t := w.t + game.acc
	var n := 0
	for i in range(maxi(0, w.prints.size() - MOST), w.prints.size()):
		var p: Dictionary = w.prints[i]
		var at: Vector2 = p.pos
		if at.distance_squared_to(game.focus) > 900.0:
			continue
		multimesh.set_instance_transform(n, Transform3D(Basis(Vector3.UP, -p.dir.angle()), Vector3(at.x, game.scenery.foot_y(at) + 0.045, at.y)))
		multimesh.set_instance_custom_data(n, Color(p.wet, clampf((t - p.born) / World.PRINT_DRY, 0.0, 1.0), 1.0 if p.left else 0.0, fposmod(p.born * 3.7, 1.0)))
		n += 1
	multimesh.visible_instance_count = n
