extends SceneTree
## A new player's first match, card by card: a picture of each, and then the thing is done as a player would do it.
## godot --headless --path . -s tools/look_steps.gd -- hero=carmela seed=3 [town=kinshasa]      only the rules, quick
## tools/screen.sh godot --path . --resolution 1600x900 -s tools/look_steps.gd -- hero=carmela seed=3 out=/dir card=2      a picture of one card (3 and 4 with skip=55; 5 and 6: the way to the shop)
var g: MatchView
var fails := 0
var card := -1

func _initialize() -> void:
	var o := {"out": "", "card": "-1"}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		if kv.size() == 2:
			o[kv[0]] = kv[1]
	card = int(o.card)
	var main: Node = load("res://view/main.tscn").instantiate()
	root.add_child(main)
	while main.match_view == null:
		await process_frame
	g = main.match_view
	RenderingServer.render_loop_enabled = false
	g.settings["hints"] = true
	g.settings["seen"] = []
	g.hud.steps.again()
	var w := g.world
	var u := g.me
	var s := g.hud.steps
	while g.intro > 0.0:
		await process_frame
	if card > 4:
		w.buy(u, "slingshot")
		g.hud.shop_open = false
		s.stop()
		await _errand(o.out)
		quit(fails)
		return
	if card > 2:      # for a picture straight to where it happens: beside a kitchen hand of theirs, nearly finished
		w.buy(u, "slingshot")
		w.rank_up(u, 0)
		g.hud.shop_open = false
		s.at = card
		for m in w.minions:
			if m.team != u.team and m.lane == s.lane():
				m.hp = u.ad
				u.pos = w.map.settle(m.pos - Vector2(4, 0))
				u.prev = u.pos
				g.focus = u.pos
				break
	for i in range(card if card > 2 else 0, 5):
		var stop := w.t + 60.0
		while (s.at < i or s.done >= 0.0) and w.t < stop:
			await process_frame
		if i == 3:      # wait for something worth pointing at
			while s.place == Vector2.INF and w.t < 90.0:
				u.hp = u.max_hp
				await process_frame
		print("%s  card %d is up at %.0f s: %s" % ["PASS" if s.at == i else "FAIL", i, w.t, s.text()[0]])
		fails += int(s.at != i)
		if i == card:
			while s.age < 0.3:
				await process_frame
			await _shot("%s/step%d.png" % [o.out, i])
			quit(fails)
			return
		match i:
			0: _buy()
			1:
				w.rank_up(u, 0)
				g.hud.shop_open = false
				await process_frame
				while s.at < 2: await process_frame
			2:
				Engine.time_scale = 3.0
				while s.at == 2 and s.done < 0.0 and w.t < 80.0:
					if s.place != Vector2.INF: w.cmd_move(u, s.place)
					await process_frame
				Engine.time_scale = 1.0
			3: u.cs += 2
			4: w.cmd_cast(u, 0, u.pos + Vector2(3, 0), null)
	while s.at < 5 and w.t < 200.0:
		await process_frame
	print("%s  all five done, never again: %s" % ["PASS" if s.at == 5 and not s.on() and g.settings.taught else "FAIL", g.settings.taught])
	await _errand(o.out)
	quit(fails)

## Later: money for something good. Home, buy, never again. card=5 and card=6 take their pictures.
func _errand(out: String) -> void:
	var w := g.world
	var u := g.me
	var s := g.hud.steps
	var good := func(what: String, yes: bool) -> void:
		print("%s  %s" % ["PASS" if yes else "FAIL", what])
		fails += int(not yes)
	u.gold = 1500.0
	u.pos = w.map.lane_point(1, 22.0) if u.team == 0 else w.map.lane_point(1, w.map.lane_len[1] - 22.0)
	u.prev = u.pos
	u.last_combat = -99.0
	u.hp = u.max_hp
	w.cmd_stop(u)
	await _until(func() -> bool: return s.errand == 1, 5.0)
	good.call("with money for something good: %s" % (s.text()[0] if s.on() else "no card"), s.on() and s.errand == 1)
	if card == 5:
		g.focus = u.pos
		await _until(func() -> bool: return s.age > 0.4, 3.0)
		await _shot("%s/step5.png" % out)
	Engine.time_scale = 3.0
	await _until(func() -> bool: return w.can_act(u), 3.0)
	w.cmd_recall(u)
	await _until(func() -> bool: return s.errand == 2, World.RECALL_TIME + 6.0)
	Engine.time_scale = 1.0
	good.call("at home: %s" % s.text()[0], s.errand == 2 and s.on())
	if card == 6:
		g.hud.shop_open = true
		await _until(func() -> bool: return s.age > 0.4, 3.0)
		await _shot("%s/step6.png" % out)
	w.buy(u, g.hud._good_buy(u))
	await _until(func() -> bool: return not s.on(), 4.0)
	good.call("bought, and never again", not s.on() and g.settings.shopped)

func _until(what: Callable, secs: float) -> void:
	var stop := g.world.t + secs
	while not what.call() and g.world.t < stop:
		await process_frame

func _buy() -> void:
	for b: Dictionary in g.hud.buttons:
		if b.rect.size.x > 180.0 and b.rect.position.y > 380.0 and b.rect.position.y < 560.0 and b.rect.position.x > 600.0 and b.rect.end.x < 976.0:
			b.cb.call()
			return
	print("FAIL  no button to buy with")

func _shot(path: String) -> void:
	var was := Engine.time_scale
	Engine.time_scale = 0.0001
	RenderingServer.render_loop_enabled = true
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	RenderingServer.render_loop_enabled = false
	Engine.time_scale = was
