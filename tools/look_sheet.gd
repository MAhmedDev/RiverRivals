extends SceneTree
## The washing over somebody's head, from the match camera: a line before, the blow, the empty line, the sheet sliding off.
## tools/screen.sh godot --path . --resolution 1200x675 --audio-driver Dummy -s tools/look_sheet.gd -- hero=mimi out=/dir [town=naples] [place=5] [zoom=17] [hud=1] [dusk=1]
func _initialize() -> void:
	var o := {"out": "", "place": "5", "zoom": "17"}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		if kv.size() == 2: o[kv[0]] = kv[1]
	var main: Node = load("res://view/main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	while main.match_view == null or main.match_view.me == null: await process_frame
	var g: MatchView = main.match_view
	var w := g.world
	g.intro = 0.0
	print("match after %d s" % (Time.get_ticks_msec() / 1000))
	g.hud.visible = o.has("hud")
	g.hud.shop_open = false
	if o.has("dusk"): g.scenery.hour_override = float(o.dusk)
	for b: Object in w.brains: b.bots.clear()
	var u := g.me
	var foe: Unit = null
	for h in w.heroes:
		if h.team != u.team and foe == null: foe = h
	var at := w.map.reed_spots[int(o.place) - 1]
	var put := func() -> void:
		u.pos = w.map.settle(at + Vector2(0.4, 0.5)); u.prev = u.pos
		foe.pos = w.map.settle(at + Vector2(3.9, 0.9)); foe.prev = foe.pos
		foe.facing = Vector2(0.7, 0.7); u.facing = Vector2.RIGHT
	g.locked = false
	g.focus = at + Vector2(1.8, 0.4)
	g.zoom = float(o.zoom)
	var wait := func(sec: float) -> void:
		var till := w.t + sec
		while w.t < till:
			put.call()
			await process_frame
	await wait.call(1.6)
	await _shot(g, "%s/a_before.png" % o.out)
	w.damage(u, foe, 20.0, "phys", {"attack": true})
	for s: Array in [["b_hit", 0.12], ["c_under", 0.5], ["d_off", 0.86], ["e_after", 1.2]]:
		await wait.call(s[1])
		await _shot(g, "%s/%s.png" % [o.out, s[0]])
	print("done after %d s" % (Time.get_ticks_msec() / 1000))
	quit()

func _shot(g: MatchView, path: String) -> void:
	var was := g.speed
	g.speed = 0.0
	RenderingServer.render_loop_enabled = true
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	RenderingServer.render_loop_enabled = false
	g.speed = was
