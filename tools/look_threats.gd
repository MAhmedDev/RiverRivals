extends SceneTree
## The animals' own moves from the match camera, one picture each: announced, and just after a miss.
## tools/screen.sh godot --path . --resolution 1600x900 --audio-driver Dummy -s tools/look_threats.gd -- out=/dir [keys=gatto,gabbiano,granchio,siren,mountain] [town=naples] [bars=granchio: with the interface, and lent by that animal] [rest=15: at rest instead, from that far] [dusk=0 to 1] [when=0.75: how far into the warning] [great=1: the bosses' great moves]
func _initialize() -> void:
	var o := {"out": "", "keys": "gatto,gabbiano,granchio,siren,mountain", "when": "0.75"}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		if kv.size() == 2:
			o[kv[0]] = kv[1]
	var main: Node = load("res://view/main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	while main.match_view == null or main.match_view.me == null:
		await process_frame
	var g: MatchView = main.match_view
	var w := g.world
	while g.intro > 0.0:
		await process_frame
	g.hud.visible = o.has("bars")          # bars=1: with health bars, and with what the last animal lent
	if o.has("bars"):
		g.me.lent = o.bars
		g.me.lent_until = 99.0
	g.hud.shop_open = false
	if o.has("dusk"):
		g.scenery.hour_override = float(o.dusk)
	for b: Object in w.brains: b.bots.clear()
	for c: Dictionary in w.camps: c.at = 0.0
	while w.tick < 40:
		await process_frame
	var u := g.me
	for key: String in o.keys.split(","):
		var m: Unit = null
		for x in w.monsters:
			if x.key == key and m == null: m = x
		if m == null and key == "capitone":
			w.eel.at = 0.0
			while w.eel.unit == null: await process_frame
			m = w.eel.unit
		u.max_hp = 9000.0
		u.hp = 9000.0
		u.pos = w.map.settle(m.home + Vector2(m.radius + (3.2 if key in ["gatto", "gabbiano"] else 1.2), 1.2))
		u.prev = u.pos
		w.cmd_stop(u)
		if o.has("rest"):
			u.pos = w.map.settle(m.home + Vector2(-6.5, 1.5))          # near enough to see it, too far to be bitten
			u.prev = u.pos
			g.locked = false
			if key == "capitone":
				w.eel.rest = INF                                     # it swims past in peace
				u.pos = w.map.settle(m.pos + Vector2(0.4, 3.4))
				u.prev = u.pos
			g.focus = m.home
			g.zoom = float(o.rest)
			var till := w.tick + 24                  # in steps of the match: frames may be far shorter
			while w.tick < till: await process_frame
			g.focus = m.pos
			await process_frame
			await _shot(g, "%s/rest_%s%s.png" % [o.out, key, o.get("dusk", "")])
			continue
		m.target = u
		m.strings = 2
		if o.has("great"):                # the great move of a boss instead
			m.hp = m.max_hp * 0.6
			u.pos = w.map.settle(m.home + Vector2(-6.0, 3.0))
			u.prev = u.pos
		m.atk_ready = 0.0
		g.locked = false
		g.focus = m.home
		g.zoom = 26.0 if o.has("great") else 20.0
		while w.threats.is_empty():
			await process_frame
		var th := w.threats[0]
		while w.t < lerpf(th.born, th.at, float(o.when)):
			await process_frame
		await _shot(g, "%s/%s_%s%s.png" % [o.out, "great" if o.has("great") else "threat", key, o.get("dusk", "")])
		u.pos = w.map.settle(u.pos + th.way_out(u.pos, u.radius) * 1.4)
		u.prev = u.pos
		while not w.threats.is_empty():
			await process_frame
		for i in 12: await process_frame
		if key in ["gatto"]: await _shot(g, "%s/threat_%s_missed.png" % [o.out, key])
		m.target = null
		u.pos = w.map.fountain[u.team]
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
