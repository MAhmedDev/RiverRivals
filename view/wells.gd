class_name Wells extends Node3D
## The ways down into the city under the city: the lids in the alleys, and what one sees and hears of whoever is on the way below.
var game: MatchView
var list: Array[Dictionary] = []

func _ready() -> void:
	var pl := PlaneMesh.new()
	pl.size = Vector2(4.8, 4.8)
	pl.subdivide_width = 15
	pl.subdivide_depth = 15
	pl.custom_aabb = AABB(Vector3(-2.4, -1, -2.4), Vector3(4.8, 3, 4.8))
	var sm := ShaderMaterial.new()
	sm.shader = load("res://view/well.gdshader")
	sm.set_shader_parameter("noise_tex", Scenery.tex("noise"))
	for i in game.world.wells.size():
		for end in 2:
			var m := MeshInstance3D.new()
			m.mesh = pl
			m.material_override = sm
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var p: Vector2 = game.world.wells[i].ends[end]
			m.position = Vector3(p.x, 0, p.y)
			add_child(m)
			list.append({"i": i, "end": end, "at": p, "mesh": m, "open": 0.0, "next": 0.0})

## The pair whose lid is under the pointer, or -1.
func under(p: Vector2) -> int:
	for d in list:
		if d.at.distance_to(p) < 1.35:
			return d.i
	return -1

func _process(dt: float) -> void:
	var w := game.world
	if w.wells.is_empty():
		return
	for d in list:
		var x: Dictionary = w.wells[d.i]
		var near: bool = d.at.distance_to(game.focus) < game.zoom * 1.6 + 6.0
		d.mesh.visible = near
		var seen: bool = game._seen(d.at)
		var coming: bool = x.who != null and x.to == d.end
		var left: float = x.until - w.t if x.who != null else INF
		var open: bool = (coming and left < 0.45 or x.who != null and x.to != d.end and World.WELL_DOWN - left < 0.6 or w.t - x.out < 0.5 and x.to == d.end or x.board > 0.0 and x.at == d.end) and seen
		d.open = move_toward(d.open, float(open), dt * 5.0)
		if not near:
			continue
		var echo := coming and seen
		d.mesh.set_instance_shader_parameter("open_", smoothstep(0.0, 1.0, d.open))
		d.mesh.set_instance_shader_parameter("echo_", float(echo))
		d.mesh.set_instance_shader_parameter("ready_", clampf(1.0 - (x.ready - w.t) / World.WELL_REST, 0.0, 1.0) if x.who == null else 0.0)
		if echo and w.t > d.next:                # dust from under the rim: somebody is coming up
			d.next = w.t + 0.55
			game.fx.dust(d.at, 1.3)
			game.fx.ring(d.at, 2.1, Color(1.0, 0.66, 0.30), 0.5)

func news(e: Dictionary) -> void:
	if game._seen(e.pos) or e.u == game.me:
		game.sfx.at("slam_wall", e.pos, 0.55)
		game.fx.dust(e.pos, 1.4)
	if e.t == "well" and game._seen(e.to):       # and at the other end one hears it as well
		game.sfx.at("break_", e.to, 0.5)
