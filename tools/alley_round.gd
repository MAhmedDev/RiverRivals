extends SceneTree
## The first rounds through the alleys, hero by hero: when each animal is beaten, how much health is left, and how far the others are by then.
## godot --headless --path . -s tools/alley_round.gd -- hero=nunzia [town=naples] [from=1] [n=4] [until=360] [clumsy=1: never steps out of an animal's move]
func _init() -> void:
	var o := {"hero": "nunzia", "town": "naples", "from": "1", "n": "4", "until": "360", "clumsy": "0"}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		if kv.size() == 2: o[kv[0]] = kv[1]
	var sim: Script = load("res://tools/sim_match.gd")
	sim.wanted = o.hero
	var map := GameMap.new(o.town)
	var times: Array[Array] = []         # for the n-th animal: when
	var left: Array[Array] = []          # and how much health
	var lowest: Array[float] = []
	var at := {120: [], 240: [], 360: []}
	var lanes := {120: [], 240: [], 360: []}
	var gold := {120: [], 240: [], 360: []}
	var fell := 0
	var by_beast := 0
	var home: Array[float] = []
	for s in int(o.n):
		var w: World = sim.setup(map, int(o.from) + s, ["hard", "hard"])
		var me: Unit = null
		for h in w.heroes:
			if h.key == o.hero: me = h
		if me == null: continue
		if o.clumsy == "1":
			for b in w.brains:
				for bot: Bot in b.bots:
					if bot.me != me: continue
					bot.skill = bot.skill.duplicate()
					bot.skill.react = 99.0
		var n := 0
		var low := 1.0
		var done := {}
		while w.t < float(o.until):
			w.step()
			if me.alive and n < 3 and w.t < 110.0 and w.monsters.any(func(m: Unit) -> bool: return m.alive and m.target == me): low = minf(low, me.hp / me.max_hp)
			for e in w.events:
				if e.t == "lent" and e.u == me:
					if times.size() <= n:
						times.append([])
						left.append([])
					times[n].append(w.t)
					left[n].append(me.hp / me.max_hp)
					n += 1
				elif e.t == "kill" and e.v == me:
					fell += 1
					by_beast += int(e.by != null and e.by.kind == Unit.Kind.MONSTER)
				elif e.t == "recalled" and e.u == me and not done.has("home"):
					done["home"] = true
					home.append(w.t)
			w.events.clear()
			for m: int in at:
				if w.t >= m and not done.has(m):
					done[m] = true
					at[m].append(me.level)
					gold[m].append(me.earned if "earned" in me else me.gold)
					for h in w.heroes:
						if h.team == me.team and h.role != "alleys" and h.role != "support": lanes[m].append(h.level)
		lowest.append(low)
	var avg := func(a: Array) -> float: return a.reduce(func(x: float, y: float) -> float: return x + y, 0.0) / maxf(1.0, a.size())
	var row := "%-11s " % o.hero
	for i in mini(7, times.size()): row += " %3.0fs/%2.0f%%" % [avg.call(times[i]), avg.call(left[i]) * 100.0]
	row += "  lowest beside the first three %2.0f%% (worst %2.0f%%)  first home %3.0fs  fell %.1f, to an animal %d  level" % [avg.call(lowest) * 100.0, (lowest.min() if lowest else 0.0) * 100.0, avg.call(home), fell / float(o.n), by_beast]
	for m: int in at: row += " %.1f/%.1f" % [avg.call(at[m]), avg.call(lanes[m])]
	print("ROUND ", row)
	quit()
