class_name Bench extends CanvasLayer
## Measures the frame rate in a real match, in each graphics preset, and writes the result on the screen and in the console.
##   in a browser: http://localhost:8060/?bench=1        on the computer: ./play.sh -- bench=1
## Afterwards the camera flies once across the city, in High, and every hitch is counted: a standing camera never shows those. &town=kinshasa for another city.
## bench=8 measures 8 seconds in each preset (12 if not given). Screens usually stop at 60 a second, so 60 means "at least 60".
const NAMES := ["Low", "High", "Ultra"]
const SETTLE := 3.0                   # seconds after a change of preset that do not count
const HITCH := 0.034                  # seconds: a picture that stays twice as long as it should at 60 a second
const PACE := 45.0                    # metres a second, about as fast as the camera moves at the edge of the screen
## Along every street and over the river. tools/stroll.gd flies the same way.
const ROUTE := [Vector2(8, 50), Vector2(20, 14), Vector2(80, 8), Vector2(140, 14), Vector2(152, 50), Vector2(80, 50), Vector2(80, 30), Vector2(80, 72),
	Vector2(40, 50), Vector2(20, 86), Vector2(80, 92), Vector2(140, 86), Vector2(110, 50), Vector2(50, 30), Vector2(110, 70), Vector2(80, 50)]
var main: Node
var leg := 0                          # part of the flight, 0 = not in the air
var along := 0.0
var hitches := 0
var worst := 0.0
var worst_at := Vector2.ZERO
var label := Label.new()
var lines := PackedStringArray()
var frames := PackedFloat32Array()    # seconds each frame took
var settle := 12.0                    # longer before the first preset: a browser is still busy with the start of the match, and Low looked slowest
var quality := 0
var clock := 0.0
var last := 0
var length := 12.0

func _init(main_: Node) -> void:
	main = main_
	layer = 100
	length = float(main.opts.bench) if float(main.opts.bench) > 1.0 else 12.0

func _ready() -> void:
	var back := ColorRect.new()
	back.color = Color(0, 0, 0, 0.72)
	back.position = Vector2(40, 120)
	back.size = Vector2(980, 290)
	add_child(back)
	label.position = Vector2(60, 134)
	label.add_theme_font_size_override("font_size", 24)
	add_child(label)
	var size := get_viewport().get_visible_rect().size * get_viewport().get_screen_transform().get_scale()
	var card := RenderingServer.get_video_adapter_name()
	if OS.has_feature("web"):      # the engine only gets to hear "WebGL". SwiftShader or llvmpipe here means the browser draws without the graphics card
		card = str(JavaScriptBridge.eval("(() => { const g = document.createElement('canvas').getContext('webgl2'), e = g.getExtension('WEBGL_debug_renderer_info'); return g.getParameter(e ? e.UNMASKED_RENDERER_WEBGL : g.RENDERER); })()"))
	lines.append("%s, %d x %d" % [card, size.x, size.y])
	print("BENCH ", lines[0], ", ", RenderingServer.get_current_rendering_method())
	_begin()

func _begin() -> void:
	main.match_view.scenery.restyle(quality)
	frames.clear()
	clock = 0.0
	last = Time.get_ticks_usec()
	label.text = "\n".join(lines) + "\nMeasuring %s ..." % NAMES[quality]

func _process(_dt: float) -> void:
	var now := Time.get_ticks_usec()      # the engine smooths the time it hands out
	var dt := (now - last) / 1e6
	last = now
	if leg > 0:
		_fly(dt)
		return
	clock += dt
	if clock > settle:
		frames.append(dt)
	if clock < settle + length:
		return
	settle = SETTLE
	frames.sort()
	var total := 0.0
	for f in frames:
		total += f
	var slow := frames[mini(frames.size() - 1, int(frames.size() * 0.99))]
	lines.append("%s: %.0f frames a second, slowest moments %.0f" % [NAMES[quality], frames.size() / total, 1.0 / slow])
	print("BENCH ", lines[-1])
	quality += 1
	if quality < NAMES.size():
		_begin()
		return
	main.match_view.scenery.restyle(1)
	main.match_view.locked = false
	frames.clear()
	leg = 1
	clock = -SETTLE
	label.text = "\n".join(lines) + "\nFlying across the city ..."

func _fly(dt: float) -> void:
	var g: MatchView = main.match_view
	clock += dt
	if clock < 0.0:
		g.focus = ROUTE[0]
		return
	frames.append(dt)
	if dt > HITCH:
		hitches += 1
	if dt > worst:
		worst = dt
		worst_at = g.focus
	along += minf(dt, 0.1) * PACE         # after a long hitch it goes on from where it was, nothing is skipped
	while leg < ROUTE.size() and along > ROUTE[leg - 1].distance_to(ROUTE[leg]):
		along -= ROUTE[leg - 1].distance_to(ROUTE[leg])
		leg += 1
	if leg < ROUTE.size():
		g.focus = ROUTE[leg - 1].move_toward(ROUTE[leg], along)
		return
	var total := 0.0
	for f in frames:
		total += f
	lines.append("Across the city: %.0f frames a second, %d hitches in %.0f s, longest %.0f ms at %.0f,%.0f" % [frames.size() / total, hitches, total, worst * 1000.0, worst_at.x, worst_at.y])
	print("BENCH ", lines[-1])
	label.text = "\n".join(lines) + "\nDone."
	print("BENCH done")
	set_process(false)
