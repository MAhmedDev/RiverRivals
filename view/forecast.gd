class_name Forecast extends Node3D
## Aurelia's weather over one of her rings: a cloud (at three o'clock: three of them), rain, and lightning exactly where she said.
## The clouds hang over the far edge, never between the camera and the people.
var game: MatchView
var zone: Zone
var clouds: Array[MeshInstance3D] = []
var rain: CPUParticles3D
var bolt: MeshInstance3D
var struck := -1.0
var next := 0.0

static func fits(z: Zone) -> bool:
	return z.src.key == "aurelia" and z.slot in [0, 1, 3]

func _ready() -> void:
	bolt = Creatures.spawn("p_bolt")
	bolt.visible = false
	add_child(bolt)
	if not zone.burst:
		for i in (3 if zone.slot == 3 else 1):
			clouds.append(Creatures.spawn("p_cloud"))
			add_child(clouds[i])
		rain = _rain(zone.radius, zone.slot == 3)
		add_child(rain)
		next = zone.born + 0.5
	_process(0.0)

func _process(_dt: float) -> void:
	var now := game.world.t + game.acc
	var left := zone.at + 0.35 - now
	if left < 0.0 or (zone.dead and now < zone.at - 0.1):
		queue_free()
		return
	visible = zone.team == game.my_team or game.me == null or game.fog_at_point(zone.pos) > 0.3
	position = Vector3(zone.pos.x, game.scenery.foot_y(zone.pos), zone.pos.y)
	if zone.burst:
		if struck < 0.0 and now >= zone.at:
			_strike(zone.pos, zone.radius, 1.15, now)
	else:
		rain.emitting = left > 0.7
		var size := smoothstep(0.0, 0.35, now - zone.born) * clampf(left / 0.35, 0.0, 1.0)
		for i in clouds.size():
			var away := (i - (clouds.size() - 1) * 0.5) * 3.1
			clouds[i].position = Vector3(away + 0.14 * sin(now * 0.9 + i * 2.0), (2.7 if clouds.size() == 1 else 2.3) + 0.10 * sin(now * 1.7 + i), -zone.radius * 0.86 + absf(away) * 0.22)
			clouds[i].rotation.y = -PI * 0.5 + 0.10 * sin(now * 1.1 + i)
			clouds[i].scale = Vector3.ONE * maxf(0.01, size * (1.5 if clouds.size() == 1 else 2.1 - 0.35 * absf(i - 1.0)))
		if zone.slot == 3 and now >= next and left > 0.8:            # for show: the rain does the harm
			next += 0.5
			var a := zone.id * 2.4 + next * 4.9
			var r := zone.radius * (0.30 + 0.55 * fposmod(next * 1.37, 1.0))
			_strike(zone.pos + Vector2(cos(a), sin(a)) * r, 0.9, 0.95, now)
	if struck >= 0.0:
		var after := now - struck
		bolt.visible = after < 0.20
		bolt.scale = Vector3(1.0 - 0.6 * smoothstep(0.08, 0.20, after), 1.0, 1.0) * bolt.get_meta("size", 1.0)

func _strike(p: Vector2, r: float, size: float, now: float) -> void:
	struck = now
	bolt.position = Vector3(p.x - zone.pos.x, 0.0, p.y - zone.pos.y)
	bolt.rotation.y = fposmod(now * 7.0, 1.0) - 0.5
	bolt.set_meta("size", size)
	if not visible:
		return
	game.fx.glint(p, Color(0.80, 0.92, 1.0), 5.0, 6.0, 0.22)
	game.fx.ring(p, r, Color(1.0, 0.95, 0.60), 0.30)
	game.fx.scraps(p, "sea", 8 if zone.burst else 4, 4.0, 0.4)
	if not zone.burst:
		game.sfx.at("aurelia_q_hit", p, 0.5, 0.9 + 0.2 * fposmod(now, 1.0))

static func _rain(r: float, heavy: bool) -> CPUParticles3D:
	var e := CPUParticles3D.new()
	e.amount = 190 if heavy else 60
	e.lifetime = 0.34
	e.local_coords = true
	e.position.y = 3.3
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	e.emission_ring_axis = Vector3.UP
	e.emission_ring_radius = r * 0.95
	e.emission_ring_inner_radius = 0.0
	e.emission_ring_height = 0.6
	e.direction = Vector3(0.10, -1.0, 0.0)
	e.spread = 0.0
	e.gravity = Vector3.ZERO
	e.initial_velocity_min = 9.0
	e.initial_velocity_max = 10.5
	e.scale_amount_min = 0.7
	e.scale_amount_max = 1.2
	var q := QuadMesh.new()
	q.size = Vector2(0.034, 0.52)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.billboard_keep_scale = true
	m.albedo_color = Color(0.72, 0.90, 1.0, 0.62)
	q.material = m
	e.mesh = q
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return e
