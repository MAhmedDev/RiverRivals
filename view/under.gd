class_name Under extends Control
## What one sees on the way from well to well: a little paper theatre above the panel, the tunnel in section and the hero walking through it with a
## lantern. The streets stay in view all round, because this is when one plans the visit.
const WIDE := 800.0
const METRE := WIDE / 16.0
const TALL := WIDE * 510.0 / 1536.0
const DOWN := 0.15              # this share of the trip is ladder, at either end
const EYES := [[-2.60, 0.30], [4.62, 1.02], [-7.0, 0.98]]      # somebody lives here
var game: MatchView
var card := ColorRect.new()
var stage := Control.new()
var shown := 0.0
var at := Vector2.ZERO          # feet, metres from the middle and above the floor
var way := 1.0
var gait := 0.0
var dressed := false
var look := 0.0                # until it asks again whether the pictures have come
var warm := 3                  # drawn unseen for a moment as the match begins: a browser builds the shader then, and not on the first way down
var pic: Texture2D             # the hero as on the loading screen, which has it in memory already

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var sm := ShaderMaterial.new()
	sm.shader = load("res://view/under.gdshader")
	sm.set_shader_parameter("noise_tex", Scenery.tex("noise"))
	card.material = sm
	stage.draw.connect(_play)
	stage.clip_contents = true
	stage.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for c: Control in [card, stage]:
		c.size = Vector2(WIDE, TALL)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)

## In a browser the pictures come with the second pack. Whoever goes down before that sees the street, as before.
func _painted() -> bool:
	if dressed or not ResourceLoader.exists("res://art/under_faces.webp"):
		return dressed
	for n: String in ["colour", "faces"]:
		(card.material as ShaderMaterial).set_shader_parameter(n, load("res://art/under_%s.webp" % n))
	dressed = true
	return true

func _process(dt: float) -> void:
	var u := game.me
	if not dressed:
		look -= dt
		if look > 0.0:
			return
		look = 0.5
		if not _painted():
			return
	if pic == null and u != null and u.is_player:
		pic = LoadingScreen.pics.get(u.key)
		if pic == null:
			pic = load("res://art/loading/%s.webp" % u.key)
	var on := u != null and u.is_player and u.below and u.alive
	shown = move_toward(shown, float(on), dt * (7.0 if on else 5.0))
	visible = shown > 0.0 or warm > 0
	if not visible:
		return
	warm -= 1
	if on:
		var now := game.world.t + game.acc
		var k := clampf((now - u.drop_since) / maxf(0.1, u.inside_until - u.drop_since), 0.0, 1.0)
		way = 1.0 if u.drop_to.y > u.drop_from.y else -1.0
		var x := clampf((k - DOWN) / (1.0 - 2.0 * DOWN), 0.0, 1.0)
		var up := maxf(1.0 - k / DOWN, 1.0 - (1.0 - k) / DOWN)
		at = Vector2((x * 2.0 - 1.0) * 5.95 * way, 4.4 * clampf(up, 0.0, 1.0))
		gait = x * 11.9 / 1.1
	scale = Vector2(1.0, 0.4 + 0.6 * smoothstep(0.0, 1.0, shown))
	pivot_offset = Vector2(WIDE * 0.5, TALL)
	modulate.a = maxf(shown, 0.004)
	size = Vector2(WIDE, TALL)
	position = Vector2((get_parent_control().size.x - WIDE) * 0.5, get_parent_control().size.y - 214.0 - TALL)
	var sm: ShaderMaterial = card.material
	sm.set_shader_parameter("lamp", _lantern())
	sm.set_shader_parameter("sky", Vector3(0.95, 0.90, 0.78).lerp(Vector3(0.10, 0.14, 0.28), smoothstep(0.3, 0.9, game.scenery.dusk)))
	stage.queue_redraw()

func _hop() -> float:
	return absf(sin(gait * PI)) * 0.09

func _lantern() -> Vector2:
	var reach := 0.72 - 0.42 * clampf(at.y / 1.5, 0.0, 1.0)      # close to the body on the ladder
	return at + Vector2(reach * way + 0.05 * sin(gait * PI), 1.02 + _hop())

func _px(m: Vector2) -> Vector2:
	return Vector2(WIDE * 0.5 + m.x * METRE, TALL - (m.y + 1.05) * METRE)

func _play() -> void:
	var lamp := _lantern()
	for e: Array in EYES:                           # they look, and blink when the light comes too close
		var p := Vector2(e[0], e[1])
		var far := p.distance_to(lamp)
		var a := smoothstep(5.0, 3.6, far) * smoothstep(1.2, 1.7, far) * float(fmod(game.world.t + p.x, 2.3) > 0.12)
		for s: float in [-0.075, 0.075]:
			stage.draw_circle(_px(p + Vector2(s, 0)), 1.7, Color(0.75, 1.0, 0.45, a))
	if pic != null:
		var h := (1.65 if game.me.key == "ciuccio" else 2.05) * METRE
		var box := Vector2(h * pic.get_width() / pic.get_height(), h)
		var lean := 0.07 * way + 0.05 * sin(gait * PI)
		for shade in 2:                             # first the shadow on the wall behind, thrown by the lantern
			var foot := _px(at + Vector2(0, _hop())) if shade == 1 else _px(at + Vector2(-0.55 * way, 0.10))
			stage.draw_set_transform(foot, lean, Vector2(way, 1.0) * (1.0 if shade == 1 else 1.22))
			stage.draw_texture_rect(pic, Rect2(Vector2(-box.x * 0.5, -box.y), box), false, Color(1.0, 0.88, 0.70) if shade == 1 else Color(0.03, 0.02, 0.03, 0.42))
		stage.draw_set_transform(Vector2.ZERO)
	var l := _px(lamp)
	for r: float in [17.0, 11.0, 7.0]:
		stage.draw_circle(l, r, Color(1.0, 0.62, 0.22, 0.13))
	stage.draw_arc(l - Vector2(0, 6), 3.6, PI, TAU, 9, Color(0.10, 0.07, 0.05), 1.3, true)
	stage.draw_rect(Rect2(l - Vector2(4.0, 6.0), Vector2(8.0, 2.4)), Color(0.12, 0.08, 0.06))
	stage.draw_rect(Rect2(l - Vector2(3.0, 4.0), Vector2(6.0, 8.0)), Color(1.0, 0.86, 0.48))
	stage.draw_rect(Rect2(l + Vector2(-4.0, 3.6), Vector2(8.0, 2.4)), Color(0.12, 0.08, 0.06))
