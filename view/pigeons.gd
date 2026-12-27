class_name Pigeons extends Node3D
## The birds of the alleys, see World.flocks: pigeons in Naples, parakeets in Iquitos, pied crows in Kinshasa. They go up from whoever walks
## through them and drift back when it is quiet. A flock nobody of ours was near enough to notice still sits there, as far as we know.
const BIRDS := 13
const RISE := 2.4              # seconds of flight that are drawn, out and back
## Body, neck, head, beak, tail, wing, tip of the wing
const PLUMAGE := {
	"naples": [Color(0.36, 0.40, 0.47), Color(0.12, 0.34, 0.30), Color(0.30, 0.34, 0.42), Color(0.85, 0.50, 0.30), Color(0.20, 0.22, 0.28), Color(0.62, 0.65, 0.70), Color(0.18, 0.19, 0.24)],
	"iquitos": [Color(0.22, 0.52, 0.12), Color(0.26, 0.56, 0.14), Color(0.24, 0.54, 0.13), Color(0.85, 0.66, 0.40), Color(0.12, 0.36, 0.12), Color(0.92, 0.78, 0.22), Color(0.12, 0.38, 0.20)],
	"kinshasa": [Color(0.06, 0.06, 0.09), Color(0.90, 0.88, 0.83), Color(0.05, 0.05, 0.07), Color(0.06, 0.06, 0.07), Color(0.05, 0.05, 0.07), Color(0.07, 0.07, 0.10), Color(0.04, 0.04, 0.06)]}
var game: MatchView
var mms: Array[MultiMesh] = []          # one for each flock, so that those out of sight cost nothing
var flocks: Array[Dictionary] = []      # {pos, since: when they left or came back, by the match clock, t: seconds since then, away, from}
var birds: Array[Dictionary] = []       # {at, turn, seed, size}

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for f in game.world.flocks:
		flocks.append({"pos": f.pos, "t": 99.0, "since": -99.0, "away": false, "from": Vector2.RIGHT})
	var bird := _bird()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://view/pigeon.gdshader")
	for f in flocks:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true                   # all white: without them a browser paints the birds black
		mm.use_custom_data = true
		mm.mesh = bird
		mm.instance_count = BIRDS
		for j in BIRDS:
			mm.set_instance_color(j, Color.WHITE)
		mms.append(mm)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = sm
		mi.custom_aabb = AABB(Vector3(f.pos.x - 15, -1, f.pos.y - 15), Vector3(30, 14, 30))          # as far as they fly
		add_child(mi)
	for i in flocks.size() * BIRDS:
		@warning_ignore("integer_division")
		var f: Dictionary = flocks[i / BIRDS]
		birds.append({"at": f.pos + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * 1.7, "turn": rng.randf() * TAU, "seed": rng.randf(), "size": rng.randf_range(0.85, 1.1)})
	for i in flocks.size():
		_place(i)

func _process(_dt: float) -> void:
	for i in mini(flocks.size(), game.world.flocks.size()):
		var f := flocks[i]
		var true_: Dictionary = game.world.flocks[i]
		var flying: bool = f.t < RISE
		f.t = game.world.t - f.since
		if f.away != true_.away and (f.away or game.me == null or true_.team == game.my_team or true_.told[game.my_team] or game._seen(f.pos)):
			f.away = true_.away
			f.since = true_.up if f.away else game.world.t
			f.t = game.world.t - f.since         # come upon later, the place is simply empty
			f.from = true_.from
			_place(i)
		elif flying or f.t < RISE:
			_place(i)

## Somebody has put a flock up.
func news(e: Dictionary) -> void:
	var f: Dictionary = game.world.flocks[e.i]
	if game.me != null and e.team != game.my_team and not f.told[game.my_team]:
		return
	game.sfx.at("flutter", e.pos, 0.8)
	if game.me != null and e.team != game.my_team:
		game.hud.pings.append({"pos": e.pos, "t": 0.0, "birds": true})
		game.hud.hints.tell("birds")

func _place(i: int) -> void:
	var f := flocks[i]
	for j in BIRDS:
		var b := birds[i * BIRDS + j]
		var late: float = b.seed * 0.35
		var k := clampf((f.t - late) / (RISE - 0.35), 0.0, 1.0)
		if not f.away:
			k = 1.0 - k
		var dir: Vector2 = f.from.rotated((b.seed - 0.5) * 1.9)
		var far := k * k * 9.0 + k * 3.0 * float(k > 0.0)
		var p: Vector2 = b.at + dir * far
		var fly := float(k > 0.0 and k < 1.0)
		var turn: float = b.turn if k <= 0.0 else -dir.angle() + (0.0 if f.away else PI)
		var size: float = b.size * (1.0 + 0.7 * smoothstep(0.0, 0.25, k)) * (1.0 - smoothstep(0.80, 1.0, k))      # larger in the air: it is a signal
		var pose := Basis(Vector3.UP, turn).scaled(Vector3.ONE * maxf(size, 0.001))
		mms[i].set_instance_transform(j, Transform3D(pose, Vector3(p.x, game.scenery.foot_y(b.at) + 0.02 + sin(k * PI * 0.5) * 7.5, p.y)))
		mms[i].set_instance_custom_data(j, Color(fly, b.seed, 0, 0))

## About 0.45 long, larger than life like everything here, facing +X.
func _bird() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c: Array = PLUMAGE.get(game.world.map.town, PLUMAGE.naples)
	_ball(st, Vector3(0, 0.17, 0), Vector3(0.19, 0.105, 0.10), c[0], 0.0)
	_ball(st, Vector3(0.15, 0.25, 0), Vector3(0.065, 0.10, 0.062), c[1], 0.7)
	_ball(st, Vector3(0.18, 0.34, 0), Vector3(0.062, 0.055, 0.052), c[2], 1.0)
	_ball(st, Vector3(0.245, 0.33, 0), Vector3(0.035, 0.014, 0.014), c[3], 1.0)
	_ball(st, Vector3(-0.23, 0.18, 0), Vector3(0.11, 0.018, 0.055), c[4], 0.0)
	for s: float in [-1.0, 1.0]:
		var pts := [Vector3(0.12, 0.22, 0.05 * s), Vector3(-0.12, 0.21, 0.05 * s), Vector3(-0.17, 0.21, 0.24 * s), Vector3(0.0, 0.22, 0.40 * s), Vector3(0.10, 0.22, 0.26 * s)]
		for t: Array in [[0, 1, 2], [0, 2, 4], [4, 2, 3]]:
			for i: int in t:
				st.set_color(c[5] if i != 3 and i != 2 else c[6])
				st.set_uv(Vector2(1.0, 0.0))
				st.set_normal(Vector3.UP)
				st.add_vertex(pts[i])
		_ball(st, Vector3(0.02, 0.05, 0.035 * s), Vector3(0.012, 0.055, 0.012), Color(0.80, 0.36, 0.30), 0.0)
	return st.commit()

func _ball(st: SurfaceTool, c: Vector3, r: Vector3, col: Color, head: float) -> void:
	const U := 8
	const V := 5
	for j in V:
		for i in U:
			for k: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var a: float = TAU * (i + k[0]) / U
				var b: float = PI * (j + k[1]) / V
				var n := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a))
				st.set_color(col)
				st.set_uv(Vector2(0.0, head))
				st.set_normal((n / r).normalized())
				st.add_vertex(c + n * r)
