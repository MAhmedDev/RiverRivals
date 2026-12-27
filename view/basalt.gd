class_name Basalt
## The Mountain of Naples sleeps on what it once spat out: lava that cooled slowly and split into six-sided columns. They stand shoulder to
## shoulder round its island and go down into the water like steps, so that nobody wonders where one may climb out. Only to look at: the ground
## below has the same height, and that is what people walk on.
const PITCH := 0.60          # from the middle of one column to the next
const FROM := 4.95
const TO := 6.75
const STEP := 0.085          # columns break off at the same few heights

## How high the island is that far from its middle.
static func slope(far: float) -> float:
	return lerpf(0.14, -0.58, smoothstep(5.05, 6.65, far))

## And the ground under the columns: a little lower, so that they stand out of it.
static func ground(far: float) -> float:
	return slope(far) - 0.12 * smoothstep(4.9, 5.3, far)

## Above every column: whatever is painted on the ground, above all a red warning, has to lie over them.
static func over(far: float) -> float:
	return minf(slope(far) + 0.23, 0.29)

static func ring(scn: Scenery, at: Vector2) -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 79
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := int(TO / PITCH) + 2
	for row in range(-n * 2, n * 2 + 1):
		for col in range(-n, n + 1):
			var p := Vector2((col + 0.5 * (row & 1)) * PITCH, row * PITCH * 0.866)
			var far := p.length()
			var rough := maxf(-0.15, 0.42 * sin(p.angle() * 3.0 + 0.6) + 0.26 * sin(p.angle() * 7.0 + 2.0))      # here two deep, there four
			if far + rough < FROM or far > TO: continue
			var top := maxf(snappedf(slope(far) + rng.randf_range(0.0, 0.10) + 0.10 * maxf(rough, 0.0), STEP), slope(far) + 0.01) + rng.randf_range(-0.012, 0.012)
			_column(st, p, minf(top, 0.25), rng)
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "Basalt"
	mi.mesh = st.commit()
	mi.material_override = Scenery.stone_mat("rock", 2.2, 0.0)
	mi.position = Vector3(at.x, 0, at.y)
	scn.add_child(mi)
	return mi

static func _column(st: SurfaceTool, p: Vector2, top: float, rng: RandomNumberGenerator) -> void:
	var shade := rng.randf_range(0.66, 1.20)
	var stone := Color(0.27, 0.37, 0.60) * shade
	var worn := Color(0.47, 0.62, 0.95) * shade            # rubbed pale along the edges of the top
	var lean := Vector2(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.05, 0.05))
	var out: Array[Vector2] = []
	for k in 6:                          # never quite touching: two walls in one place flicker
		out.append(Vector2.from_angle(k * TAU / 6.0 + PI / 6.0) * PITCH * (0.560 + rng.randf_range(-0.020, 0.004)))
	var at := func(q: Vector2, y: float) -> Vector3: return Vector3(p.x + q.x, y + q.dot(lean), p.y + q.y)
	for k in 6:
		var a := out[k]
		var b := out[(k + 1) % 6]
		var side := Vector3((a + b).x, 0, (a + b).y).normalized()
		var rim := (side + Vector3.UP).normalized()
		_tri(st, [at.call(Vector2.ZERO, top - 0.012), at.call(a * 0.84, top), at.call(b * 0.84, top)], Vector3.UP, [stone, stone, stone])
		_tri(st, [at.call(a * 0.84, top), at.call(a, top - 0.045), at.call(b * 0.84, top)], rim, [worn, worn, worn])
		_tri(st, [at.call(b * 0.84, top), at.call(a, top - 0.045), at.call(b, top - 0.045)], rim, [worn, worn, worn])
		_tri(st, [at.call(a, top - 0.045), at.call(a, top - 0.75), at.call(b, top - 0.045)], side, [stone * 0.8, stone * 0.45, stone * 0.8])
		_tri(st, [at.call(b, top - 0.045), at.call(a, top - 0.75), at.call(b, top - 0.75)], side, [stone * 0.8, stone * 0.45, stone * 0.45])

static func _tri(st: SurfaceTool, v: Array, n: Vector3, c: Array) -> void:
	var turned: bool = (v[1] - v[0]).cross(v[2] - v[0]).dot(n) > 0.0        # Godot wants them clockwise
	for i: int in [0, 2, 1] if turned else [0, 1, 2]:
		st.set_normal(n)
		st.set_uv(Vector2(v[i].x, v[i].z))
		st.set_color(c[i])
		st.add_vertex(v[i])
