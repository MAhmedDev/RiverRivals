extends SceneTree
## Beaten animals run for it: four moments each from the match camera.
## tools/screen.sh godot --path . --resolution 900x506 --audio-driver Dummy -s tools/look_flee.gd -- hero=mimi town=naples out=/dir [keys=gatto,gabbiano,granchio] [zoom=16] [when=0.16,0.45] [rival=1: beaten by somebody else, as you see it from 20 m away]
func _initialize() -> void:
	var o := {"out": "", "keys": "gatto,gabbiano,granchio", "zoom": "16", "when": "0.16,0.45,0.75,1.05"}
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
	g.hud.visible = o.has("rival")
	g.hud.shop_open = false
	for b: Object in w.brains: b.bots.clear()
	for c: Dictionary in w.camps: c.at = 0.0
	while w.tick < 40: await process_frame
	var u := g.me
	for key: String in o.keys.split(","):
		var m: Unit = null
		for x in w.monsters:
			if x.key == key and m == null: m = x
		u.pos = w.map.settle(m.home + Vector2(-1.9, 1.0))
		u.prev = u.pos
		u.facing = Vector2(0.9, -0.4)
		w.cmd_stop(u)
		g.locked = false
		g.focus = m.home + Vector2(1.5, -0.6)
		g.zoom = float(o.zoom)
		m.target = u
		m.facing = (u.pos - m.pos).normalized()
		var till := w.t + 0.3
		while w.t < till: await process_frame
		var by := u
		if o.has("rival"):
			for h in w.heroes:
				if h.team != u.team: by = h
			by.pos = u.pos
			by.prev = by.pos
			u.pos = w.map.settle(m.home + Vector2(-8.0, 13.0))
			u.prev = u.pos
			g.focus = m.home + Vector2(-1.0, 3.0)
			var then := w.t + 0.4
			while w.t < then: await process_frame
		w.damage(by, m, 99999.0, "true", {})
		var view: UnitView = g.views[m.id]
		for t: String in o.when.split(","):
			while is_instance_valid(view) and view.dying < float(t): await process_frame
			await _shot(g, "%s/%s_%s.png" % [o.out, key, t.replace(".", "")])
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
