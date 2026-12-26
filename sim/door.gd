class_name Door extends RefCounted
## The front of Don Eusebio's house, set down in the street: enemy shots stop at it, people walk through.
var src: Unit
var team := 0
var pos := Vector2.ZERO
var way := Vector2.RIGHT          # where it looks
var half := 2.25
var born := 0.0
var until := 0.0
var knocks := 0

func ends(more := 0.0) -> Array:
	var side := way.orthogonal() * (half + more)
	return [pos - side, pos + side]
