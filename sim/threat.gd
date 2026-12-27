class_name Threat extends RefCounted
## A move of one of the animals, announced on the ground before it lands. Whoever has left the marks by then is not hurt,
## and an animal that hits nobody has lost its balance: for a moment it does nothing and is easier to hurt.
enum Shape {RING, LANE, WEDGE, HOLE}
const DAZED := 1.6            # how long
const EASY := 1.3             # and how much more it takes meanwhile
const EVERY := 3              # every third time an animal strikes it is its own move
## wind: seconds of warning. r: size of a ring, length of a lane, depth of a wedge. wide: half of a lane, or half the angle of a wedge.
## hit: share of the animal's attack damage. from: how far off it starts one. many: how many heroes at once.
const MOVES := {
	"gatto": {"shape": Shape.RING, "wind": 0.95, "r": 1.5, "hit": 1.8, "from": 6.5},                                   # jumps to where you stood
	"gabbiano": {"shape": Shape.LANE, "wind": 0.85, "r": 7.0, "wide": 0.8, "hit": 1.8, "from": 6.5},                    # straight through you
	"granchio": {"shape": Shape.WEDGE, "wind": 0.95, "r": 3.4, "wide": 0.90, "hit": 1.4, "root": 0.8, "from": 2.6},     # snaps at whoever is in front
	"siren": {"shape": Shape.RING, "wind": 1.4, "r": 2.3, "hit": 1.2, "from": 9.0, "many": 3, "type": "magic"},         # a wave under the nearest three
	"mountain": {"shape": Shape.RING, "wind": 1.4, "r": 2.4, "hit": 0.9, "from": 9.0, "many": 5, "type": "magic"}}      # stones on everybody
## The great move of each boss, at two thirds and at one third of its health. Whoever is near enough to her hears nothing of the song: go to her, not
## away. The Mountain cracks open in rays, and once more between them. If nobody is hit, the boss has lost its breath, like any animal that misses.
const GREAT_AT := [0.66, 0.33]
const GREAT := {
	"siren": {"shape": Shape.HOLE, "wind": 2.1, "r": 9.5, "inner": 4.6, "hit": 0.5, "stun": 1.2, "type": "magic"},
	"mountain": {"shape": Shape.LANE, "wind": 1.4, "r": 9.5, "wide": 0.95, "hit": 0.9, "rays": 5, "again": 1.4, "type": "magic"}}
const LEAP := 0.24            # the last part of the warning is spent in the air

var id := 0
var move: Dictionary
var great := false
var last := false             # of a great move: now it is settled whether it hit anybody
var inner := 0.0              # inside of this nothing happens
var src: Unit
var shape := Shape.RING
var pos := Vector2.ZERO       # the middle of a ring, else where the animal stands
var dir := Vector2.RIGHT
var r := 1.0
var wide := 0.0
var born := 0.0
var at := 0.0
var from := Vector2.ZERO
var to := Vector2.ZERO        # where the animal is afterwards

## How far somebody at p with this radius still has to go to be out of it, and which way: zero if they are out.
func way_out(p: Vector2, body: float) -> Vector2:
	var v := p - pos
	var d := v.length()
	match shape:
		Shape.HOLE:
			if d < inner - body or d > r + body:
				return Vector2.ZERO
			var way := v / d if d > 0.05 else dir
			return -way * (d - inner + body) if d - inner < r - d else way * (r + body - d)
		Shape.RING:
			var need := r + body - d
			return (v / d if d > 0.05 else dir.orthogonal()) * need if need > 0.0 else Vector2.ZERO
		Shape.LANE:
			var along := v.dot(dir)
			var off := v.dot(dir.orthogonal())
			var need := wide + body - absf(off)
			return dir.orthogonal() * (need if off >= 0.0 else -need) if need > 0.0 and along > -body and along < r + body else Vector2.ZERO
	var need := r + body - d
	var angle := dir.angle_to(v) if d > 0.05 else 0.0
	if need <= 0.0 or absf(angle) > wide:
		return Vector2.ZERO
	var round := pos + dir.rotated((wide + 0.25) * (1.0 if angle >= 0.0 else -1.0)) * maxf(d, 1.4) - p
	return round if round.length() < need else (v / d if d > 0.05 else -dir) * need

func hits(p: Vector2, body: float) -> bool:
	return way_out(p, body * 0.5) != Vector2.ZERO
