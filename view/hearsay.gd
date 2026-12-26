class_name Hearsay extends Node3D
## Words in the air. Lorita's fly from one listener to the next, back to whoever said them first, or all at once across the whole market.
const LOOKS := ["p_word", "p_word_y", "p_word_r"]
var thing: MeshInstance3D
var from := Vector3.ZERO
var to := Vector3.ZERO
var size := 1.0
var flight := 0.2
var wait := 0.0
var linger := 0.12
var age := 0.0

static func say(game: MatchView, a: Vector2, b: Vector2, big: float, secs: float, late := 0.0, look := 0) -> Hearsay:
	var h := Hearsay.new()
	h.from = Vector3(a.x, game.scenery.foot_y(a) + 1.25, a.y)
	h.to = Vector3(b.x, game.scenery.foot_y(b) + 1.25, b.y)
	h.size = big
	h.flight = secs
	h.wait = late
	h.thing = Creatures.spawn(LOOKS[look], true)
	h.add_child(h.thing)
	game.add_child(h)
	return h

## Thirty years of it in one breath: three rows, the far ones bigger, none in the same place.
static func uproar(game: MatchView, at: Vector2, dir: Vector2, reach: float, angle: float) -> void:
	var n := 0
	for row in 3:
		var many := 3 + row * 2
		for i in many:
			var off := deg_to_rad(angle) * 0.5 * (lerpf(-0.86, 0.86, float(i) / (many - 1)) + 0.05 * sin(n * 5.1))
			var far: float = reach * [0.42, 0.68, 0.94][row] * (1.0 + 0.05 * sin(n * 3.7))
			var h := say(game, at + dir * 0.7, at + dir.rotated(off) * far, 0.80 + 0.28 * row + 0.12 * sin(n * 2.3), 0.16 + 0.10 * row, 0.03 * row, n % 3)
			h.linger = 0.34
			h.to.y += 0.35 * sin(n * 1.9)
			n += 1

func _ready() -> void:
	rotation.y = PI * 0.5 + 0.22 * sin(to.x * 3.1 + to.z * 1.7)      # upright on the screen, like in a comic, wherever it flies
	_process(0.0)

func _process(dt: float) -> void:
	age += dt
	var u := clampf((age - wait) / flight, 0.0, 1.0)
	var out := clampf((age - wait - flight) / linger, 0.0, 1.0)
	visible = age >= wait
	position = from.lerp(to, 1.0 - (1.0 - u) * (1.0 - u)) + Vector3(0, 0.5 * sin(PI * u), 0)
	thing.scale = Vector3.ONE * size * maxf(0.01, lerpf(0.35, 1.0, u) * (1.0 + 0.25 * sin(PI * minf(1.0, out * 2.0))) * (1.0 - out * out))      # pops at the end
	if out >= 1.0:
		queue_free()
