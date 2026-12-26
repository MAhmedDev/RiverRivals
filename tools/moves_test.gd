extends SceneTree
## Every hero uses everything they have in a match that is really drawn (without a screen), between a friend and a foe. tools/test.sh runs it.
##   godot --headless --path . --audio-driver Dummy --fixed-fps 30 -s tools/moves_test.gd [-- keys=casimiro,lorita] [part=0|1: every other one]
## Matches between computer players only ever show ten heroes. Casimiro's healing spell stopped the whole picture and nobody had seen it.
## Script errors in between count as well: tools/test.sh looks for them in the log.
var bad := 0

func _initialize() -> void:
	var keys: Array = Heroes.DB.keys()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("keys="):
			keys = Array(a.trim_prefix("keys=").split(","))
		if a.begins_with("part="):
			keys = keys.filter(func(k: String) -> bool: return Heroes.DB.keys().find(k) % 2 == int(a.trim_prefix("part=")))
	var main: Node = load("res://view/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	main.opts = {"seed": "3", "auto": "1"}
	main.start(false)
	var g: MatchView = main.match_view
	var w: World = g.world
	g.speed = 6.0
	w.next_wave = INF
	var spot := w.map.lane_point(1, 60.0)
	for key: String in keys:
		var u := w.add_hero(key, 0)
		var pal := w.add_hero("gennaro" if key != "gennaro" else "rosaria", 0)
		var foe := w.add_hero("pasquale" if key != "pasquale" else "gaetano", 1)
		var three := [u, pal, foe]
		for h: Unit in three:
			h.level = 11
			h.ranks = [3, 3, 3, 2]
			h.max_hp = 9999.0
		var not_done := PackedStringArray()
		for turn in 11:          # 0-3 abilities, 4 and 5 the spells, 6 an attack, 7-10 the abilities again with every topping that fits
			var slot := turn if turn < 7 else turn - 7
			if turn >= 7:
				u.toppings[slot] = Toppings.DB.keys().filter(func(id: String) -> bool: return Toppings.fits(id, Heroes.ability(key, slot)))
				u.topped[slot] = Toppings.change(Heroes.ability(key, slot), u.toppings[slot])
			u.pos = spot
			pal.pos = spot + Vector2(-1.5, 1.0)
			foe.pos = spot + Vector2(2.2, 0.0)
			for h: Unit in three:
				h.prev = h.pos
				h.alive = true
				h.hp = 5000.0
				h.effects.clear()
				h.dash_left = 0.0
			u.mana = u.max_mana
			u.order = Unit.Order.IDLE
			u.target = null
			w._cancel_windup(u)              # nobody breaks off a blow that is about to land, so the last one is over first
			for i in u.cd.size():
				u.cd[i] = 0.0
			if turn == 6:
				u.order = Unit.Order.ATTACK
				u.target = foe
			else:
				var tgt: Unit = pal if u.ability(slot).kind == "ally" else foe
				if not w.cast(u, slot, tgt.pos, tgt) and not (slot == 5 and u.ability(5).kind == "smite"):      # the slipper wants an animal or a kitchen hand
					not_done.append(str(slot) + (" with toppings" if turn >= 7 else ""))
			var until := w.t + 1.6
			while w.t < until:   # the match runs by itself: only then does the picture hear what happens
				await process_frame
		if g.world.events.size() > 40:
			not_done.append("the picture no longer listens")
		bad += int(not not_done.is_empty())
		print("%s  %s%s" % ["PASS" if not_done.is_empty() else "FAIL", key, "" if not_done.is_empty() else "  did not happen: " + ", ".join(not_done)])
		for h: Unit in three:
			w.heroes.erase(h)
	print("DONE %d heroes, %d bad" % [keys.size(), bad])
	quit(int(bad > 0))
