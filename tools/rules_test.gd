extends SceneTree
## Small staged situations with a known right answer, for rules that are easy to break and hard to notice in a match.
## godot --headless --path . -s tools/rules_test.gd        Exit code: how many are wrong.
const Match := preload("res://tools/sim_match.gd")
var bad := 0

func ok(what: String, good: bool, extra := "") -> void:
	print("%s  %s  %s" % ["PASS" if good else "FAIL", what, extra])
	bad += 0 if good else 1

## A world with ten heroes and nobody at the controls.
func world(first := "") -> World:
	var w := World.new(7)
	for role: String in Heroes.ROLES:
		var two := Heroes.pair(role, w.rng, [first])
		for team in 2:
			w.add_hero(two[team], team)
	w.next_wave = INF
	return w

func _init() -> void:
	_tower()
	_mountain()
	_area()
	_crossing()
	_ferry()
	_branch()
	_puddle()
	_rumour()
	_parrot()
	_house()
	_captain()
	_motor()
	_likeness()
	_rain()
	_sunday()
	_three_colours()
	_caps()
	_in_time()
	_touches()
	_promises()
	_passives()
	_cards()
	_tricks()
	_calls()
	_moves()
	_great_moves()
	_great_team()
	_naps()
	_lent()
	_capitone()
	_wet_feet()
	_registered()
	_steps()
	_taxi()
	_wells()
	_flocks()
	_arrival()
	_laundry()
	_loud_gull()
	_uninvited()
	_bridges_wet()
	_watch()
	_wade()
	_hunt()
	_cook()
	_bargain()
	_toppings()
	_last_resort()
	for n in 3:                                      # the first, second and third hero of every place
		_dash(n)
	quit(bad)

## Levels 4, 8 and 12 bring a topping: three different ones to choose from, and each does what its card says.
func _toppings() -> void:
	var w := world("gennaro")
	var g: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.key == "gennaro")[0]
	var foe: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team != g.team)[0]
	var got := {}
	while g.level < World.MAX_LEVEL:
		w.gain_xp(g, 50.0)
		if g.picks > got.size() + 0 and not got.has(g.level):
			got[g.level] = g.offered.size()
	ok("a topping at levels 4, 8 and 12", got.keys() == Toppings.AT and g.picks == 3, str(got))
	var twice := 0
	for n in 60:
		var o := Toppings.offers(g, w.luck)
		if o.size() != 3 or o[0][0] == o[1][0] or o[1][0] == o[2][0] or o[0][0] == o[2][0] or (o[0][1] == o[1][1] and o[1][1] == o[2][1]):
			twice += 1
	ok("three different toppings, not all for one key", twice == 0)
	g.ranks = [5, 5, 5, 3]
	var before := g.ability(0)
	g.offered = [["basil", 0], ["truffle", 0], ["mozzarella", 0]]
	ok("choosing one puts it on", w.top(g, 0) and g.toppings[0] == ["basil"] and g.picks == 2)
	ok("basil: sooner again, and only that ability", is_equal_approx(Heroes.val(g.ability(0).cd, 5), Heroes.val(before.cd, 5) * 0.82) and g.ability(1) == Heroes.ability("gennaro", 1))
	ok("no card, no topping", not w.top(g, 9) and g.picks == 2)
	g.pos = Vector2(80, 50)
	foe.pos = g.pos + Vector2(1.5, 0)
	g.toppings[0] = ["mozzarella", "garlic", "chilli", "anchovy"]
	g.hp = 300.0
	w._top_hit(g, 0, foe, 100.0)
	w._update_hero(foe)
	ok("anchovies heal, mozzarella slows, garlic weakens", is_equal_approx(g.hp, 320.0) and foe.ms_now < foe.ms and foe.jinx_until > w.t, "%.0f" % g.hp)
	var one := _helping(false)
	var two := _helping(true)
	ok("a second helping: once more, with 40% of it", absf(two / one - 1.4) < 0.03, "%.2f times the damage" % (two / one))
	w.dispose()

## How much a blast does to somebody who stands still, without and with a second helping.
func _helping(again: bool) -> float:
	for k: String in Heroes.DB:
		for slot in 3:
			var a := Heroes.ability(k, slot)
			if k == "fiammetta" or a.kind != "blast" or not a.has("dmg") or a.has("stun"):      # her passive adds to every second hit
				continue
			var w := world(k)
			var u: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.key == k)[0]
			var v: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team != u.team)[0]
			for h in w.heroes:
				h.pos = w.map.fountain[h.team]
			u.pos = Vector2(78, 50)
			v.pos = Vector2(82, 50)
			v.max_hp = 9000.0
			v.hp = 9000.0
			v.hreg = 0.0
			u.mana = 999.0
			u.ranks[slot] = 1
			u.toppings[slot] = ["seconds"] if again else []
			for i in 15:
				w.step()
			v.hp = 9000.0
			w.cast(u, slot, v.pos)
			for i in 90:
				v.stun_until = w.t + 1.0
				u.stun_until = w.t + 1.0 if i > 40 else u.stun_until
				w.step()
			var hurt := 9000.0 - v.hp
			w.dispose()
			return maxf(hurt, 0.01)
	return 0.01

## The items that come to the rescue do it once, and garlic makes healing weaker.
func _last_resort() -> void:
	var w := world()
	var u: Unit = w.heroes[0]
	var foe: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team != u.team)[0]
	u.items.assign(["second_slice"])
	w.recalc(u)
	w.damage(foe, u, 99999.0, "true", {})
	var once := u.alive and u.hp > 0.0
	w.damage(foe, u, 99999.0, "true", {})
	ok("the second slice saves you once", once and not u.alive)
	foe.items.assign(["garlic"])
	w.recalc(foe)
	var v: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team == u.team and h.alive)[0]
	v.hp = 200.0
	w.heal(v, v, 100.0, true)
	var whole := v.hp - 200.0
	w.damage(foe, v, 10.0, "magic", {})
	v.hp = 200.0
	w.heal(v, v, 100.0, true)
	ok("garlic breath makes healing a third weaker", absf((v.hp - 200.0) / whole - 0.65) < 0.02, "%.0f instead of %.0f" % [v.hp - 200.0, whole])
	w.dispose()

## The slipper is for those who work the alleys, hits animals and never heroes, and an animal comes back stronger and pays guests less.
func _hunt() -> void:
	var w := world()
	var pro: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.role == "alleys" and h.team == 0)[0]
	var guest: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.role == "carry" and h.team == 0)[0]
	var foe: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team == 1)[0]
	ok("only the alleys get the slipper", pro.ability(5).kind == "smite" and guest.ability(5).kind == "mend")
	while w.t < World.CAMP_FIRST + 2.0:
		w.step()
	var first: Array[float] = []
	var got := {}
	for n in 3:
		var c := w.camps[0]
		while c.unit == null:
			w.step()
		var m: Unit = c.unit
		first.append(m.max_hp)
		var who: Unit = [pro, guest, pro][n]
		for h in w.heroes:
			h.pos = w.map.fountain[h.team]
		who.pos = m.pos + Vector2(2, 0)
		foe.pos = m.pos + Vector2(2.5, 0.5)
		for i in 15:                              # long enough to be seen
			w.step()
		var gold := who.gold
		var xp := who.xp
		var level := who.level
		if n == 0:
			var before := foe.hp
			who.cd[5] = 0.0
			var hp := m.hp
			ok("the slipper takes the animal, not the hero beside it", w.cast(who, 5, foe.pos) and foe.hp == before and absf(hp - m.hp - Heroes.slipper(who.level)) < 1.0, "%.0f off" % (hp - m.hp))
			who.cd[5] = 0.0
			w.monsters.map(func(o: Unit) -> void: if o != m: o.alive = false)
			ok("the slipper needs something to hit", not w.cast(guest, 5, m.pos) or guest.ability(5).kind == "mend")
		w.damage(who, m, 99999.0, "true", {})
		got[n] = [who.gold - gold, who.xp - xp if who.level == level else -1.0, m.bounty]
	ok("an animal comes back stronger each time", first[1] > first[0] * 1.08 and first[2] > first[1] * 1.05, "%.0f, %.0f, %.0f" % first)
	ok("those who work the alleys are paid more", absf(got[0][0] / got[0][2] - 1.0) < 0.02 and absf(got[1][0] / got[1][2] - World.GUEST) < 0.02, "%.0f and %.0f gold" % [got[0][0], got[1][0]])
	w.dispose()

## An animal's ingredient goes into the bag, helps a little, falls with its carrier, and three by the oven help everybody for a while.
func _cook() -> void:
	var w := world()
	var u: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team == 0)[0]
	var mate: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team == 0)[1]
	var foe: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team == 1)[0]
	while w.camps[0].unit == null:
		w.step()
	var m: Unit = w.camps[0].unit
	u.pos = m.pos + Vector2(2, 0)
	w.damage(u, m, 99999.0, "true", {})
	ok("a beaten animal gives its ingredient", u.bag.size() == 1 and u.bag[0] == World.FOOD[m.key], str(u.bag))
	u.bag.assign(["mozzarella", "anchovies", "clams"])
	w.recalc(u)
	var carrying := u.max_hp
	u.pos = w.map.clamp_walk(Vector2(60, 40))
	foe.pos = w.map.fountain[1]
	for h in w.heroes:
		if h != u:
			h.pos = w.map.fountain[h.team]
	w._kill(null, u)
	ok("who falls drops the ingredients", u.bag.is_empty() and w.food.size() == 3, "%d lying there" % w.food.size())
	w.recalc(u)
	ok("carrying mozzarella gives health", carrying > u.max_hp * 1.02, "%.0f to %.0f" % [u.max_hp, carrying])
	foe.pos = w.food[0].pos
	w._update_food()
	ok("a rival can pick them up", not foe.bag.is_empty() and w.food.size() < 3)
	w.food.clear()
	foe.bag.clear()
	var plain := [mate.max_hp, mate.haste]
	w.recalc(mate)
	mate.bag.assign(["mozzarella", "anchovies", "clams"])
	mate.pos = w.map.core[0] + Vector2(-4.5, 0)
	w._update_food()
	w.t += World.BAKING + 0.1
	w._update_food()
	var fed := [mate.max_hp, mate.haste]
	ok("three by the oven feed the whole team", mate.bag.is_empty() and w.kitchens[0].in.is_empty() and w.kitchens[0].until > w.t and fed[0] > plain[0] * 1.045 and fed[1] >= plain[1] + World.SLICE_HASTE - 0.1, "health %.0f to %.0f" % [plain[0], fed[0]])
	w.t = w.kitchens[0].until + 0.1
	w._update_food()
	ok("and then it is eaten up", absf(mate.max_hp - plain[0]) < 0.5, "%.0f, before %.0f" % [mate.max_hp, plain[0]])
	w.dispose()

## The man with the coat sells one thing under the price to whoever comes first, now and then it is a brick, and a brick stuns.
func _bargain() -> void:
	var w := world()
	var u: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team == 0)[0]
	var foe: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.team == 1)[0]
	var halves := []
	for h in w.heroes:
		h.gold = 5000.0
	for n in 2:
		w.t = w.coat.at + 0.1
		w._update_coat()
		halves.append(w.coat_pos().x < GameMap.W * 0.5)
		if n == 0:
			var id: String = w.coat.item
			var cost := w.coat_price(u)
			w.coat.trick = false
			ok("he is out of reach from home", not w.coat_buy(u) and u.items.is_empty())
			u.pos = w.coat_pos()
			ok("he sells for less than the shop", w.coat_buy(u) and u.items.has(id) and absf(5000.0 - u.gold - cost) < 0.5 and cost < Items.DB[id].cost * 0.71, "%s for %d, not %d" % [id, cost, Items.DB[id].cost])
			ok("whoever comes first", w.coat.spot < 0 and not w.coat_buy(u))
	ok("one time on each half", halves[0] != halves[1])
	u.pos = w.coat_pos()
	u.items.clear()
	u.gold = 5000.0
	w.coat.trick = true
	ok("a brick costs only his fee", w.coat_buy(u) and u.brick and u.items.is_empty() and absf(5000.0 - World.COAT_FEE - u.gold) < 0.5)
	u.pos = w.map.clamp_walk(Vector2(80, 50))
	foe.pos = u.pos + Vector2(4, 0)
	foe.prev = foe.pos
	var hp := foe.hp
	ok("one throw", w.throw_brick(u, foe.pos) and not w.throw_brick(u, foe.pos))
	for i in 12:
		w._update_shots()
	ok("a brick hurts and stuns", foe.hp < hp and foe.stunned(w.t), "%.0f off" % (hp - foe.hp))
	w.dispose()

## From the water beside each bridge a hero climbs straight onto it, wherever they stand.
func _steps() -> void:
	var w := world()
	var h := w.heroes[0]
	h.max_hp = 1e6
	var worst := 0.0
	for y: float in [50.0, 88.0, 12.0]:
		for from: Vector2 in [Vector2(77, 6), Vector2(80, 6), Vector2(83, 6), Vector2(77, -6), Vector2(80, -6), Vector2(83, -6)]:
			for to: Vector2 in [Vector2(76, 0), Vector2(80, 0), Vector2(84, 0)]:
				h.hp = h.max_hp
				h.pos = w.map.settle(Vector2(from.x, y + from.y))
				var a := h.pos
				w.cmd_move(h, Vector2(to.x, y + to.y))
				var went := 0.0
				for i in 300:
					var b := h.pos
					w.step()
					went += b.distance_to(h.pos)
					if h.pos.distance_to(h.goal) < 0.3:
						break
				worst = maxf(worst, went / a.distance_to(h.goal))
	ok("out of the water straight onto a bridge", worst < 1.35, "longest way %.2f of the shortest" % worst)

## Water slows a hero by a quarter, a bridge does not, and a way round it is taken when it is quicker.
func _wade() -> void:
	var w := world()
	var h := w.heroes[0]
	var took: Array[float] = []
	for y: float in [50.0, 63.0]:
		h.pos = w.map.settle(Vector2(78, y))
		w.cmd_move(h, Vector2(81.5, y))
		w.step()
		var a := h.pos
		for i in 15:
			w.step()
		took.append(a.distance_to(h.pos))
	for town in ["naples", "iquitos", "kinshasa"]:
		var m := GameMap.new(town)
		var was: Array = []
		for c in m.wet_cells: was.append(m.astar[1].get_point_weight_scale(c))
		m.set_danger(1, [])
		var lost := 0
		for k in m.wet_cells.size(): lost += int(m.astar[1].get_point_weight_scale(m.wet_cells[k]) != was[k] or was[k] <= 1.0)
		ok("routes know that water is slow, also once towers are marked, in " + town, m.wet_cells.size() > 100 and lost == 0, "%d of %d wet cells forgotten" % [lost, m.wet_cells.size()])
	ok("wading is slower than walking", absf(took[1] / took[0] - GameMap.WADE) < 0.03, "%.2f of the usual speed" % (took[1] / took[0]))
	var worst := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 300:
		var a := w.map.settle(Vector2(rng.randf_range(62, 98), rng.randf_range(8, 92)))
		var b := w.map.settle(Vector2(rng.randf_range(62, 98), rng.randf_range(8, 92)))
		var way := w.map.find_path(0, a, b)
		if w.map.walk_line(a, b):
			worst = maxf(worst, w.map.toil(a, way) - w.map.toil(a, PackedVector2Array([b])))
	ok("never a slower way than straight ahead", worst < 0.6, "worst %.2f" % worst)

## Down in one well, up in the other: unseen and out of reach on the way, not with a fresh wound, and then the pair rests.
func _wells() -> void:
	var w := world()
	w.brains.clear()
	var h := w.heroes[0]
	while w.t < World.WELL_FIRST: w.step()
	var e: Array = w.wells[0].ends
	h.pos = w.map.settle(e[0] + Vector2(2.0, 1.0)); h.prev = h.pos
	h.last_hurt = w.t
	w.cmd_well(h, 0)
	var t0 := w.t
	var down := -1.0
	var hit := 0.0
	var seen := false
	while w.t < t0 + 15.0 and (down < 0.0 or h.below):
		w.step()
		if h.below:
			if down < 0.0: down = w.t
			hit += w.damage(null, h, 50.0, "true", {})
			seen = seen or w.sees(1 - h.team, h)
	ok("a well: in at one end, out at the other", down > 0.0 and h.pos.distance_to(e[1]) < 1.0 and h.inside == null, "down after %.1f s, up after %.1f s" % [down - t0, w.t - t0])
	ok("not with a fresh wound", down - t0 >= World.WELL_CALM, "%.1f s" % (down - t0))
	ok("below nobody sees or hurts them", hit == 0.0 and not seen)
	w.cmd_well(h, 0)
	for i in 90: w.step()
	ok("and then the pair rests", not h.below and w.wells[0].ready > w.t)
	w.dispose()

## Whoever comes out of the alleys strikes when they are there, and those who hold the street notice: a computer player who comes, and a person too.
func _arrival() -> void:
	var struck := 0
	var said := ""
	for key: String in ["gennaro", "ciuccio", "nunzia", "carmela"]:
		var w := World.new(5, GameMap.new("naples"))
		w.brains.append(TeamBrain.new(w, 0))
		w.brains.append(TeamBrain.new(w, 1))
		var pro := w.add_hero(key, 0)
		var foe := w.add_hero("totonno", 1)
		pro.role = "alleys"
		var bot: Bot = w.brains[0].add_bot(pro, "master")
		for h in [pro, foe]:
			h.level = 6
			w.recalc(h)
			h.hp = h.max_hp
		foe.pos = w.map.lane_point(1, w.map.lane_len[1] * 0.5)
		foe.prev = foe.pos
		pro.pos = w.map.settle(foe.pos + Vector2(0, 3.0))
		pro.prev = pro.pos
		bot.gank = {"target": foe, "score": 0.68, "until": w.t + 20.0}
		var from := w.t
		while w.t < from + 2.0 and foe.hp >= foe.max_hp: w.step()
		struck += int(foe.hp < foe.max_hp)
		said += "%s %.1f s  " % [key, w.t - from]
	ok("whoever has arrived strikes instead of walking along", struck == 4, said)
	var w := World.new(5, GameMap.new("naples"))
	w.brains.append(TeamBrain.new(w, 0))
	w.brains.append(TeamBrain.new(w, 1))
	var me := w.add_hero("ciuccio", 0)
	var friend := w.add_hero("pasquale", 0)
	var foe := w.add_hero("totonno", 1)
	me.role = "alleys"
	me.is_player = true
	var bot: Bot = w.brains[0].add_bot(friend, "master")
	for h in w.heroes:
		h.level = 6
		w.recalc(h)
		h.hp = h.max_hp
	foe.pos = w.map.lane_point(1, w.map.lane_len[1] * 0.5)
	friend.pos = foe.pos + Vector2(-8, 0)
	me.pos = w.map.settle(foe.pos + Vector2(-2, 12))
	for h in w.heroes: h.prev = h.pos
	w.cmd_move(me, foe.pos)
	for i in 24: w.step()
	var brain: TeamBrain = w.brains[0]
	ok("a person who comes out of the alleys is noticed", brain.visits.has(foe) and brain.visits[foe].u == me, str(brain.visits.size()))
	ok("and the one in the street knows whom to go for", bot._help_for(foe).get("on") == foe)
	w.cmd_move(me, w.map.settle(foe.pos + Vector2(-2, 18)))
	for i in 60: w.step()
	ok("a person who turns round is no longer expected", not brain.visits.has(foe) or brain.visits[foe].u != me)

## Beside the bridges the channel comes through under the road, and slows whoever stands in it. The road and the steps stay dry.
func _bridges_wet() -> void:
	for town: String in Towns.DB:
		var map := GameMap.new(town)
		var wet := 0
		var dry := true
		for b: Array in map.bridges:
			var across: Vector2 = b[1].orthogonal()
			for side: float in [-1.0, 1.0]:
				dry = dry and not map.wading(b[0] + b[1] * side * 2.0 + across * 3.5) and not map.wading(b[0] + b[1] * side * 4.0)
				for hand: float in [-1.0, 1.0]:
					var p: Vector2 = b[0] + b[1] * side * 4.5 + across * hand * 3.8
					wet += int(map.wading(p) or not map.walkable(p))
		ok(town + ": water beside the bridges, dry road and steps", dry and wet == map.bridges.size() * 4, "%d of %d wet" % [wet, map.bridges.size() * 4])

## The gull leaves over the roofs and gives away who beat it, to those who are near enough; the others go quietly.
func _loud_gull() -> void:
	for key: String in ["gabbiano", "gatto"]:
		for far: bool in [false, true]:
			var w := World.new(5, GameMap.new("naples"))
			var me := w.add_hero("carmela", 0)
			var foe := w.add_hero("gennaro", 1)
			for c: Dictionary in w.camps: c.at = 0.0
			for i in 40: w.step()
			var beast: Unit = null
			for m in w.monsters:
				if m.key == key: beast = m
			me.pos = w.map.settle(beast.pos + Vector2(1.5, 0))
			foe.pos = w.map.fountain[1] if far and beast.pos.x < 80.0 else (w.map.fountain[0] if far else w.map.settle(beast.pos + Vector2(20, 0)))
			w.events.clear()
			w.damage(me, beast, 99999.0, "true", {})
			var told: bool = w.fled.told[1]
			ok("%s beaten, rival %s: %s" % [key, "far away" if far else "20 m away", "they see it leave" if key == "gabbiano" and not far else "nobody notices"], told == (key == "gabbiano" and not far) and not beast.alive)

## Out of the alleys, onto the street, and somebody goes home: that was a visit. For anybody else, or after a long walk down the street, it is not.
func _uninvited() -> void:
	for how: String in ["out of the alleys", "from a lane", "long on the street", "against the rival from the alleys"]:
		var w := World.new(5, GameMap.new("naples"))
		var me := w.add_hero("nunzia", 0)
		var foe := w.add_hero("gennaro", 1)
		me.role = "mid" if how == "from a lane" else "alleys"
		foe.role = "alleys" if how.begins_with("against") else "mid"
		me.pos = w.map.settle(w.map.camps_west[0]); me.prev = me.pos
		foe.pos = w.map.settle(Vector2(66, 50)); foe.prev = foe.pos
		for i in 12: w.step()
		me.pos = w.map.settle(Vector2(64, 50)); me.prev = me.pos
		for i in 12: w.step()
		if how.begins_with("long"):
			for i in int(World.VISIT / World.DT) + 6: w.step()
		w.events.clear()
		w.damage(me, foe, 99999.0, "true", {})
		var guest: Variant = null
		var said := false
		for e in w.events:
			if e.t == "kill": guest = e.guest
			if e.t == "trick" and e.word == "Uninvited": said = true
		ok("a kill on the street, %s: %s" % [how, "a visit" if how.begins_with("out") else "no visit"], not foe.alive and said == (how.begins_with("out")) and (guest == me) == said)

## The first blow out of the washing throws a sheet over them, once, and then the line hangs empty and hides nobody.
func _laundry() -> void:
	for town: String in Towns.DB:
		var w := World.new(5, GameMap.new(town))
		var me := w.add_hero("carmela", 0)
		var foe := w.add_hero("gennaro", 1)
		var at: Vector2 = w.map.reed_spots[4]
		var put := func(a: Vector2, b: Vector2) -> void:
			me.pos = w.map.settle(a); me.prev = me.pos
			foe.pos = w.map.settle(b); foe.prev = foe.pos
		put.call(at, at + Vector2(6, 0))
		w.step()
		w.damage(me, foe, 10.0, "phys", {"attack": true})
		ok(town + ": who only runs through the washing takes no sheet along", foe.sheeted < w.t and w.bare.is_empty())
		me.last_combat = -9.0
		foe.last_combat = -9.0
		for i in 60:
			put.call(at, at + Vector2(6, 0))
			w.step()
		var hidden := not w.sees(1, me)
		w.events.clear()
		w.damage(me, foe, 10.0, "phys", {"attack": true})
		ok(town + ": who has waited there does", hidden and foe.sheeted > w.t + 1.0 and foe.dim_until > w.t + 1.0 and w.events.any(func(e: Dictionary) -> bool: return e.t == "sheet"), str(hidden))
		foe.sheeted = -1.0
		w.damage(me, foe, 10.0, "phys", {"attack": true})
		ok(town + ": but only once", foe.sheeted < w.t)
		for i in 30:
			put.call(at, at + Vector2(6, 0))
			w.step()
		ok(town + ": the empty line hides nobody", w.hides(at) == 0 and w.sees(1, me))
		w.t += World.SHEET_BARE
		ok(town + ": and then there is washing again", w.hides(at) != 0)

## Birds in the alleys: whoever walks through them is given away, not who it is, and one can go round.
func _flocks() -> void:
	for town: String in Towns.DB:
		var map := GameMap.new(town)
		var w := World.new(5, map)
		var h := w.add_hero("carmela", 0)
		var foe := w.add_hero("gennaro", 1)
		var there := w.flocks.size() >= 8
		var room := 0
		for f in w.flocks:
			there = there and map.walkable(f.pos) and w._off_the_street(f.pos) and not map.wading(f.pos)
			for k in 24:                            # from one side to the other without touching them
				var a := map.settle(f.pos + Vector2.from_angle(k * TAU / 24.0) * 6.0)
				var b := map.settle(f.pos - Vector2.from_angle(k * TAU / 24.0) * 6.0)
				h.pos = a
				if w.quiet_way(h, b).way.size() > 0:
					room += 1
					break
		ok("%s: birds sit in the alleys" % town, there, "%d flocks" % w.flocks.size())
		ok("%s: and most of them can be walked round" % town, room >= w.flocks.size() * 0.7, "%d of %d" % [room, w.flocks.size()])
		var f: Dictionary = w.flocks[0]
		h.pos = map.settle(f.pos + Vector2(8, 0)); h.prev = h.pos
		foe.pos = map.fountain[1]; foe.prev = foe.pos
		w.events.clear()
		for i in 12: w.step()
		var calm: bool = not f.away
		h.pos = f.pos; h.prev = h.pos
		for i in 12: w.step()
		var e := w.events.filter(func(x: Dictionary) -> bool: return x.t == "flock")
		ok("%s: they fly from whoever walks through, once, and nobody far away notices" % town, calm and f.away and e.size() == 1 and f.told[0] and not f.told[1])
		h.pos = map.fountain[0]; h.prev = h.pos
		while w.t < f.up + World.FLOCK_BACK + 0.5: w.step()
		ok("%s: and come back when it is quiet" % town, not f.away)
		w.dispose()

## Whoever takes the basket has the grandmother on their side: she sees her corner for them and calls out who sneaks past, once.
func _watch() -> void:
	var w := world()
	w.brains.clear()
	var h := w.heroes[0]
	var foe: Unit = w.heroes.filter(func(u: Unit) -> bool: return u.team != h.team)[0]
	while w.baskets.pair < 0: w.step()
	w.baskets.pair = 1
	h.pos = w.basket_spot(1, 0); h.prev = h.pos
	for i in 3: w.step()
	var x: Dictionary = w.watch[2]
	ok("the basket wins her over", x.team == h.team and x.until > w.t + World.WATCH_FOR - 2.0)
	for u in w.heroes: u.pos = w.map.fountain[u.team]; u.prev = u.pos
	var spot := Vector2.ZERO
	for k in 200:
		var p := w.map.settle(x.pos + Vector2.from_angle(k * 0.4) * (3.0 + k * 0.03))
		if w._off_the_street(p) and w._watched(x, p) and w.map.reed_at(p) == 0: spot = p
	foe.pos = spot; foe.prev = spot
	w.events.clear()
	for i in 60: w.step()
	var calls := w.events.filter(func(e: Dictionary) -> bool: return e.t == "called_out").size()
	ok("she sees who sneaks past and calls once", w.sees(h.team, foe) and calls == 1, "%d calls" % calls)
	# the computer knows the towel too, and goes round when that is not much further
	var seen := 0
	var round_ := 0
	var bad := 0
	for k in 60:
		foe.pos = w.map.settle(x.pos + Vector2.from_angle(k * 0.7) * (20.0 + k % 9))
		var to := w.map.settle(x.pos - Vector2.from_angle(k * 0.7 + 0.3) * 24.0)
		var her := w.quiet_way(foe, to)
		seen += int(her.seen)
		if her.way.is_empty(): continue
		round_ += 1
		var at := foe.pos
		for c: Vector2 in her.way:                 # as the computer walks it: from corner to corner
			if w.overlooked(foe.team, at, w.map.find_path(foe.team, at, c, true)): bad += 1
			at = c
		if at.distance_to(to) > 1.0: bad += 1
	ok("there is often a way round her, and she does not see it", seen >= 10 and round_ >= seen / 8 and bad == 0, "%d ways past her, %d of them have another, %d wrong" % [seen, round_, bad])
	foe.pos = spot; foe.prev = spot
	x.until = w.t
	for i in 60: w.step()
	ok("and after a minute and a half she goes in", x.team == -1 and not w.sees(h.team, foe))
	w.dispose()

func _taxi() -> void:
	for line in 2:
		var w := world()
		var h := w.heroes[line]
		while w.t < World.TAXI_FIRST:
			w.step()
		h.pos = w.map.settle(Vector2(80, 50))
		w.cmd_board(h, line)
		var t0 := w.t
		var left := -1.0
		while w.t < t0 + 20.0 and not (left > 0.0 and h.boat < 0):
			w.step()
			if h.boat >= 0 and left < 0.0:
				left = w.t
		ok("water taxi to the %s lane" % ["top", "bottom"][line], left > 0.0 and absf(h.pos.y - [12.0, 88.0][line]) < 7.0, "aboard after %.1f s, there after %.1f s, at %s" % [left - t0, w.t - t0, h.pos])
		# the boat goes home by itself; a knock throws the passenger into the water
		while w.taxis[line].end != 0:
			w.step()
		h.pos = w.map.settle(Vector2(80, 50))
		w.cmd_board(h, line)
		while h.boat < 0 and w.t < t0 + 90.0:
			w.step()
		for i in 45:
			w.step()
		w.shove(h, Vector2(1.5, 0))
		for i in 15:
			w.step()
		ok("a knock ends the ride", h.boat < 0 and w.taxis[line].rider == null and w.map.walkable(h.pos), str(h.pos))

func _tower() -> void:
	var w := world()
	var h := w.heroes[0]
	var s: Unit = w.structures.filter(func(x: Unit) -> bool: return x.team != h.team and x.tier == 0 and x.lane == 1)[0]
	h.max_hp = 100000.0
	h.hp = h.max_hp
	h.hreg = 0.0
	h.pos = w.map.clamp_walk(s.pos + Vector2(-5, 0))
	var hits: Array[float] = []
	for i in 300:
		w.step()
		for e in w.events:
			if e.t == "dmg" and e.v == h and e.u == s:
				hits.append(e.amount)
		w.events.clear()
	var plain := s.ad * w.mitigation(s, h, "phys")
	var got := hits.slice(0, 5).map(func(x: float) -> float: return snappedf(x / plain, 0.01))
	ok("tower: first shot on a hero has no bonus", hits.size() > 0 and absf(hits[0] / plain - 1.0) < 0.02, "shots as multiples of the basic damage: %s" % str(got))
	w.dispose()

func _mountain() -> void:
	var w := world()
	var h := w.heroes[0]
	var before := h.ad
	w.mountain_until[h.team] = w.t + 2.0
	w.recalc(h)
	var during := h.ad
	for i in 120:
		w.step()
	ok("The Mountain's strength ends on time", during > before and is_equal_approx(h.ad, before), "attack %.1f before, %.1f during, %.1f two seconds after it should end" % [before, during, h.ad])
	w.dispose()

func _area() -> void:
	for key: String in Heroes.DB:
		for slot in 4:
			var a := Heroes.ability(key, slot)
			if a.kind != "zone":
				continue
			var w := world(key)
			var u: Unit = w.heroes.filter(func(x: Unit) -> bool: return x.key == key)[0]
			var v: Unit = w.heroes.filter(func(x: Unit) -> bool: return x.team != u.team)[0]
			u.ranks[slot] = 1
			u.mana = 9999.0
			u.pos = Vector2(80, 50)
			v.pos = Vector2(81, 50)
			for x: Unit in [u, v]:
				x.prev = x.pos
				x.goal = x.pos
			v.max_hp = 100000.0
			v.hp = v.max_hp
			w.cast(u, slot, v.pos)
			var sum := 0.0
			for i in 30 * 9:
				v.pos = u.pos + Vector2(1, 0)
				w.step()
				for e in w.events:
					if e.t == "dmg" and e.v == v and e.slot == slot:
						sum += e.amount / w.mitigation(u, v, a.get("type", "magic"))
				w.events.clear()
			var want: float = w._ability_power(u, slot, "dps") * a.dur
			ok("%s's area deals its damage per second for its whole time" % key, absf(sum / want - 1.0) < 0.05, "%.0f of %.0f" % [sum, want])
			w.dispose()

## Bufeo: a puddle under his feet makes the next ability free and stronger, whoever is charmed comes closer, and the wave takes him away for a second.
func _puddle() -> void:
	var w := World.new(7)
	var me := w.add_hero("bufeo", 0)
	var foe := w.add_hero("gennaro", 1)
	w.next_wave = INF
	w.t = 100.0
	var p := w.map.landing(Vector2(80, 50), Vector2.RIGHT, 0.5)
	me.pos = p
	foe.pos = p + Vector2(6, 0)
	for i in 4:
		me.ranks[i] = 1
	me.mana = me.max_mana
	w._status(me)
	var dry := w._ability_power(me, 1, "dmg")
	var full := me.mana_cost(1)
	w.cast(me, 0, foe.pos)
	w._status(me)
	var paid := me.max_mana - me.mana
	me.cast_slot = -1
	var free := me.mana_cost(1)
	w.cast(me, 1, foe.pos)
	ok("wet shoes: the next ability is free and hits 12% harder", absf(paid - 45.0) < 3.0 and full == 60.0 and free == 0.0 and absf(me.max_mana - me.mana - paid) < 3.0 and is_equal_approx(w._ability_power(me, 1, "dmg") / dry, 1.12), str([paid, full, free]))
	me.cast_slot = -1
	me.pos = p + Vector2(-3, 0)
	w._status(me)
	var left := me.wet
	me.pos = p
	w._status(me)
	var back := me.wet
	w.t += 4.1
	w._status(me)
	ok("only in the puddle, and only until it is dry", not left and back and not me.wet, str([left, back, me.wet]))
	for i in 40000:
		me.pos = Vector2(i % 200, i / 200) * 0.8
		if w.map.wading(me.pos) and w.map.walkable(me.pos):
			break
	w._status(me)
	ok("the river counts as a puddle", w.map.wading(me.pos) and me.wet, str(me.pos))
	me.pos = p
	w._fire(me, 2, foe.pos, null)
	for i in 50:
		w._update_shots()
		w._step_shoves()
		w.t += World.DT
	ok("asked to dance: comes closer, of his own accord as it were", foe.pos.x < p.x + 5.0 and foe.pos.x > p.x + 3.5, "%.2f m" % (foe.pos.x - p.x))
	foe.hp = foe.max_hp
	foe.pos = p + Vector2(3, 0)
	w._fire(me, 3, foe.pos, null)
	var hp := me.hp
	w.damage(foe, me, 300.0, "true", {})
	var since := w.t
	while me.inside != null and w.t < since + 5.0:
		w._update_mouths()
		w.t += World.DT
	ok("collected by the river: hits all round, untouchable for a second, back in the same place", foe.hp < foe.max_hp and me.hp == hp and absf(w.t - since - 1.0) < 0.1 and me.pos.distance_to(p) < 0.6, "%.2f s, %.2f m" % [w.t - since, me.pos.distance_to(p)])
	w.dispose()

## Pelejo: slows and the river do nothing to him, he is faster unseen, and between two branches nothing reaches him.
func _branch() -> void:
	var w := World.new(7)
	var me := w.add_hero("pelejo", 0)
	var foe := w.add_hero("gennaro", 1)
	w.next_wave = INF
	w.t = 100.0
	var p := w.map.landing(Vector2(80, 50), Vector2.RIGHT, 0.5)
	me.pos = p
	w.add_effect(me, Unit.Fx.SLOW, 2.0, 0.5, foe)
	me.vis_mask = 3
	w._status(me)
	var seen := me.ms_now / me.ms
	me.vis_mask = 1
	w._status(me)
	ok("slowed by half: seen, and unseen", is_equal_approx(seen, 1.0) and is_equal_approx(me.ms_now / me.ms, 1.2), str([seen, me.ms_now / me.ms]))
	foe.pos = p + Vector2(6, 0)
	me.ranks[0] = 1
	me.ranks[3] = 1
	me.mana = me.max_mana
	w._fire(me, 0, foe.pos, null)
	for i in 40:
		w._update_shots()
		w._step_shoves()
		w.t += World.DT
	ok("signed for: pulled close, not past him", foe.pos.distance_to(me.pos) < 2.4 and foe.pos.x > me.pos.x, "%.2f m" % foe.pos.distance_to(me.pos))
	foe.hp = foe.max_hp
	foe.pos = w.map.settle(p + Vector2(12, 2))
	var hp := me.hp
	w._fire(me, 3, foe.pos, null)
	w.damage(foe, me, 500.0, "true", {})
	w.add_effect(me, Unit.Fx.STUN, 2.0, 1.0, foe)
	me.is_player = true
	w.cmd_stop(me)
	me.vis_mask = 3
	ok("in the trees nothing reaches him", me.inside == me and me.hp == hp and not me.stunned(w.t) and not w.can_target(foe, me) and not w.sees(1, me) and not w.can_act(me), "")
	var since := w.t
	while me.inside != null and w.t < since + 5.0:
		w._update_zones()
		w._update_mouths()
		w.t += World.DT
	ok("down after a second, on top of them", absf(w.t - since - float(me.ability(3).delay)) < 0.1 and me.pos.distance_to(foe.pos) < 0.5 and foe.stunned(w.t) and foe.hp < foe.max_hp and w.map.walkable(me.pos), "after %.2f s, %.2f m away" % [w.t - since, me.pos.distance_to(foe.pos)])
	me.mana = me.max_mana
	w._fire(me, 3, Vector2(-40, 50), null)
	while me.inside != null:
		w._update_mouths()
		w.t += World.DT
	ok("aimed outside the city he still lands in it", w.map.walkable(me.pos), str(me.pos))
	w.dispose()

## Ngubu: the river does not slow him or friends beside him; and a friend in his mouth cannot be seen, hit, stunned or pushed.
func _ferry() -> void:
	var w := World.new(7)
	var me := w.add_hero("ngubu", 0)
	var friend := w.add_hero("carmela", 0)
	var foe := w.add_hero("gennaro", 1)
	w.next_wave = INF
	w.t = 100.0
	var wet := Vector2.INF
	for x in range(10, 150):
		for y in range(10, 90):
			if wet == Vector2.INF and w.map.wading(Vector2(x, y)):
				wet = Vector2(x, y)
	var pace := func(u: Unit, away: float) -> float:
		friend.pos = wet
		foe.pos = wet
		me.pos = wet + Vector2(away, 0)
		w._status(u)
		return u.ms_now / u.ms
	ok("the river: with him, without him, and a foe", [roundi(pace.call(friend, 2.0) * 100.0), roundi(pace.call(friend, 12.0) * 100.0), roundi(pace.call(foe, 2.0) * 100.0)] == [115, 75, 75], str([pace.call(friend, 2.0), pace.call(friend, 12.0), pace.call(foe, 2.0)]))
	var p := w.map.landing(Vector2(80, 50), Vector2.RIGHT, 0.5)
	me.pos = p
	friend.pos = p + Vector2(2, 0)
	foe.pos = p + Vector2(3, 0)
	me.ranks[1] = 1
	me.mana = me.max_mana
	foe.hp = foe.max_hp
	friend.hp = 200.0
	friend.vis_mask = 3
	ok("he does not swallow himself", w._passenger(me, me.pos, me, 3.5) == friend, "")
	ok("he takes a friend", w.cast(me, 1, friend.pos, friend), "")
	for i in 6:
		w._update_hero(me)
		w.t += World.DT
	w._update_mouths()
	ok("in the mouth", friend.inside == me and me.holds == friend and friend.pos == me.pos, "")
	w.damage(foe, friend, 5000.0, "true", {})
	w.add_effect(friend, Unit.Fx.STUN, 2.0, 1.0, foe)
	w.shove(friend, Vector2(5, 0))
	ok("nothing reaches them there", friend.hp == 200.0 and not friend.stunned(w.t) and not w.can_target(foe, friend) and not w._hittable(1, me.pos, 5.0).has(friend) and not w.shoved.has(friend), "health %.0f" % friend.hp)
	ok("and they can do nothing", not w.can_act(friend) and not w.cast(friend, 4, foe.pos), "")
	var since := w.t
	while friend.inside != null and w.t < since + 5.0:
		w._update_mouths()
		w.t += World.DT
	ok("out again after two seconds, with a shield", absf(w.t - since - float(me.ability(1).carry)) < 0.2 and friend.effects.any(func(x: Unit.Effect) -> bool: return x.kind == Unit.Fx.SHIELD) and me.holds == null and friend.pos.distance_to(me.pos) < 2.5, "after %.2f s" % (w.t - since))
	friend.is_player = true
	w._swallow(me, friend, 1)
	w.cmd_stop(friend)
	ok("S lets a player out at once", friend.inside == null and me.holds == null, "")
	w._swallow(me, friend, 1)
	w.damage(foe, me, 99999.0, "true", {})
	w._update_mouths()
	ok("when he falls, his guest is free", friend.inside == null and friend.alive, "")
	w.dispose()

## Signal: mana by day, by night and by the lamp of a coffee bar; and a crossing that stops everybody once and hurries friends along.
func _crossing() -> void:
	var w := World.new(7)
	var me := w.add_hero("signal", 0)
	var friend := w.add_hero("carmela", 0)
	var foe := w.add_hero("gennaro", 1)
	w.next_wave = INF
	var spot: Vector2 = w.cafes[0].pos
	var gain := func(at: float, team: int, away: float) -> float:
		w.t = at
		w.cafes[0].team = team
		me.pos = spot + Vector2(away, 0)
		return w._sunshine(me)
	ok("Signal's mana: twice by day, once by night, three times by the lamp", [gain.call(100.0, -1, 0.0), gain.call(900.0, -1, 2.0), gain.call(900.0, 1, 2.0), gain.call(900.0, 0, 2.0), gain.call(900.0, 0, 30.0)] == [2.0, 1.0, 1.0, 3.0, 1.0], "")
	w.t = 100.0
	var p := w.map.landing(Vector2(80, 50), Vector2.RIGHT, 0.5)
	for h: Unit in [me, friend, foe]:
		h.pos = p
		h.prev = p
		h.ranks[1] = 1
	foe.hp = foe.max_hp
	var a := me.ability(1)
	w._add_zone(me, 1, p, a.radius, w.t + float(a.dur), false, false).next_tick = w.t
	var held := 0.0
	var fast := 0.0
	for i in roundi((float(a.dur) + 0.5) / World.DT):
		w._update_zones()
		held += World.DT if foe.rooted(w.t) else 0.0
		fast += World.DT if friend.effects.any(func(x: Unit.Effect) -> bool: return x.kind == Unit.Fx.HASTE and x.until > w.t) else 0.0
		w.t += World.DT
	ok("the crossing stops a foe once", absf(held - float(a.root)) < 0.1, "held %.2f s" % held)
	ok("the crossing hurries a friend as long as it is there", fast > float(a.dur) - 0.2, "for %.2f s" % fast)
	ok("the crossing does not stop friends", not friend.rooted(w.t - 2.5), "")
	w.dispose()

func _dash(n: int) -> void:
	# A hero stunned halfway through a dash across a wall must not be left standing inside it.
	var stuck := 0
	var tried := 0
	var w := World.new(7)
	for role: String in Heroes.ROLES:
		w.add_hero(Heroes.for_role(role)[n], 0)
	w.next_wave = INF
	for h in w.heroes:
		for slot in 4:
			var a := h.ability(slot)
			if a.kind != "dash":
				continue
			for k in 400:
				var p := Vector2(20 + (k * 37) % 120, 10 + (k * 53) % 80)
				if not w.map.walkable(p):
					continue
				h.alive = true
				h.pos = p
				h.prev = p
				h.ranks[slot] = 1
				h.mana = 9999.0
				h.cd[slot] = 0.0
				h.stun_until = -1.0
				h.root_until = -1.0
				h.cast_slot = -1
				h.dash_left = 0.0
				if not w.cast(h, slot, p + Vector2.from_angle(k * 0.7) * 6.0):
					continue
				for i in 40:
					w._update_hero(h)
					w.t += World.DT
					if h.dash_left > 0.0 and not w.map.walkable(h.pos):
						tried += 1
						w.add_effect(h, Unit.Fx.STUN, 1.0, 1.0, null)
						w._update_hero(h)
						if not w.map.walkable(h.pos):
							stuck += 1
						break
	ok("a stun during a dash over a wall does not leave the hero in the wall", stuck == 0, "%d of %d" % [stuck, tried])
	w.dispose()

## Kapi: not to be seen when he stands still off the street, nobody can pick him out behind the paper, and the coat comes off.
func _rumour() -> void:
	var w := World.new(7)
	var me := w.add_hero("kapi", 0)
	var foe := w.add_hero("gennaro", 1)
	w.next_wave = INF
	w.t = 100.0
	var spot := Vector2.ZERO
	for i in 40000:
		var q := Vector2(i % 200, i / 200) * 0.8
		if q.x < w.map.W - 8 and q.y < w.map.H - 4 and w.map.room(q) > 0.8 and w._off_the_street(q) and w.map.reed_at(q) == 0 and w.map.reed_at(q + Vector2(4, 0)) == 0 and w.map.room(q + Vector2(4, 0)) > 0.8 and w.map.clear_line(q, q + Vector2(4, 0)):
			spot = q
			break
	me.pos = spot
	foe.pos = spot + Vector2(4, 0)
	for i in 4:
		me.ranks[i] = 1
	me.mana = me.max_mana
	var look := func(secs: float) -> bool:
		for i in int(secs / World.DT):
			w.t += World.DT
			w._status(me)
		w._update_vision(1)
		return w.sees(1, me)
	var first: bool = look.call(1.0)
	var later: bool = look.call(1.5)
	foe.pos = spot + Vector2(1.5, 0)
	var close: bool = look.call(0.1)
	foe.pos = spot + Vector2(4, 0)
	var street := w.map.lane_point(1, 30.0)
	me.pos = street
	foe.pos = w.map.settle(street + Vector2(4, 0))
	var open: bool = look.call(3.0)
	ok("stands still in the alleys: gone after 2s, unless somebody comes within 2m; never in the street", spot != Vector2.ZERO and first and not later and close and open, str([spot, first, later, close, open]))
	me.pos = spot
	foe.pos = spot + Vector2(4, 0)
	look.call(2.5)
	var a := w.damage(me, foe, 100.0, "true", {})
	var b := w.damage(me, foe, 100.0, "true", {})
	ok("the first hit out of nowhere is worth 20% more, the second is not", is_equal_approx(a / b, 1.2), str([a, b]))
	w._update_vision(1)
	look.call(0.1)
	var before := w.can_target(foe, me)
	w.cast(me, 2, foe.pos)
	var during := w.can_target(foe, me)
	var hp := me.hp + me.shield
	w.damage(foe, me, 50.0, "true", {})
	var hurt := me.hp + me.shield < hp
	w.t += 1.6
	var after := w.can_target(foe, me)
	me.paper = w.t + 1.0
	w._start_attack(me, foe)
	ok("behind the paper nobody can pick him out, until 1.5s are over or he strikes", before and not during and hurt and after and w.can_target(foe, me), str([before, during, hurt, after]))
	me.windup_target = null
	w._status(me)
	var slow := me.aspd_now
	w._fire(me, 3, foe.pos, null)
	w._status(me)
	var fast := me.aspd_now
	foe.stun_until = -1.0
	w._fire(me, 3, foe.pos, null)
	ok("coat off: everybody near is dizzy, and he strikes 30% faster for 5s", foe.stunned(w.t) and fast > slow * 1.2 and absf(me.bare - w.t - 5.0) < 0.01, "%.2f to %.2f" % [slow, fast])
	foe.pos = spot + Vector2(4, 0)
	foe.push = Vector2.ZERO
	w._fire(me, 1, foe.pos, null)
	for i in 40:
		w._update_shots()
		w._step_shoves()
		w.t += World.DT
	ok("the tongue brings them back to the hooves", foe.pos.distance_to(spot) < 2.6, "%.2f m" % foe.pos.distance_to(spot))
	w.dispose()

## Lorita: every fourth attack goes on to a neighbour, one ability is said back, once, and the flutter readies her voice.
func _parrot() -> void:
	var w := World.new(7)
	var me := w.add_hero("lorita", 0)
	var foe := w.add_hero("gennaro", 1)
	var by := w.add_hero("pasquale", 1)
	w.next_wave = INF
	w.t = 100.0
	var spot := w.map.lane_point(1, 40.0)
	me.pos = spot
	foe.pos = w.map.settle(spot + Vector2(4, 0))
	by.pos = w.map.settle(spot + Vector2(6, 0))
	for u: Unit in [me, foe, by]:
		for i in 4:
			u.ranks[i] = 1
		u.mana = u.max_mana
	var heard := []
	for i in 8:
		var hp := by.hp
		w._attack_hit(me, foe, 50.0, false, 0.0)
		heard.append(by.hp < hp)
		foe.hp = foe.max_hp
	ok("word gets round with every fourth attack, not before", heard == [false, false, false, true, false, false, false, true], str(heard))
	foe.hp = foe.max_hp
	by.hp = by.max_hp
	w._ability_hit(foe, 0, me, 100.0)
	var calm := foe.hp == foe.max_hp
	me.hp = me.max_hp
	w._fire(me, 1, foe.pos, null)
	w._ability_hit(foe, 0, me, 100.0)
	var lost := foe.max_hp - foe.hp
	var due := 60.0 * w.mitigation(me, foe, foe.ability(0).get("type", "magic"))
	foe.hp = foe.max_hp
	w._ability_hit(foe, 0, me, 100.0)
	ok("same to you: 60% of one ability goes back, the next one does not", calm and absf(lost - due) < due * 0.05 and foe.hp == foe.max_hp, "%.1f, due %.1f" % [lost, due])
	me.hp = me.max_hp
	w._fire(me, 1, foe.pos, null)
	w.t += 1.6
	w._ability_hit(foe, 0, me, 100.0)
	ok("after 1.5s she has stopped listening", foe.hp == foe.max_hp)
	me.atk_ready = w.t + 5.0
	w._fire(me, 2, spot - Vector2(3, 0), null)
	ok("up on the awning: the next attack is ready at once", me.atk_ready <= w.t and me.dash_left > 0.0)
	w.dispose()

## Don Eusebio: bolts that tighten, a door that shots stop at, a charge that takes somebody along, and a house to be a guest in.
func _house() -> void:
	var w := World.new(7)
	var me := w.add_hero("eusebio", 0)
	var pal := w.add_hero("mimi", 0)
	var foe := w.add_hero("gaetano", 1)
	w.next_wave = INF
	w.t = 100.0
	var spot := w.map.lane_point(1, 40.0)
	for u: Unit in [me, pal, foe]:
		for i in 4:
			u.ranks[i] = 1
		u.mana = u.max_mana
	me.pos = spot
	foe.pos = w.map.settle(spot + Vector2(6, 0))
	var bare := 100.0 / w.mitigation(foe, me, "phys") - 100.0
	for i in 8:
		w.damage(foe, me, 1.0, "phys", {})
	var tight := 100.0 / w.mitigation(foe, me, "phys") - 100.0
	w.t += 4.1
	var loose := 100.0 / w.mitigation(foe, me, "phys") - 100.0
	ok("every hit tightens a bolt, six at most, for 4s", absf(tight - bare - 24.0) < 0.1 and absf(loose - bare) < 0.1, "%.0f, %.0f, %.0f armor" % [bare, tight, loose])
	pal.pos = spot - Vector2(2, 0)
	var fly := func(slot: int) -> float:
		pal.hp = pal.max_hp
		me.pos = w.map.settle(spot + Vector2(0, 3))
		if slot >= 0:
			w._fire(foe, slot, pal.pos, null)
		else:
			w._start_attack(foe, pal)
			foe.windup_target = null
			var s := Shot.new()
			s.src = foe
			s.team = 1
			s.pos = foe.pos
			s.homing = pal
			s.damage = 40.0
			w.shots.append(s)
		for i in 60:
			w._update_shots()
			w.t += World.DT
		return pal.max_hp - pal.hp
	var open: Array = [fly.call(1), fly.call(-1)]
	me.pos = spot
	w._fire(me, 1, spot + Vector2(2, 0), null)
	var shut: Array = [fly.call(1)]
	w.doors.clear()
	me.pos = spot
	w._fire(me, 1, spot + Vector2(2, 0), null)
	shut.append(fly.call(-1))
	ok("shots stop at the front door, thrown and aimed ones", open[0] > 0.0 and open[1] > 0.0 and shut[0] == 0.0 and shut[1] == 0.0, str(open) + str(shut))
	w.t += 3.1
	ok("after 3s the door is gone", fly.call(-1) > 0.0)
	me.pos = spot
	foe.pos = w.map.settle(spot + Vector2(2.5, 0))
	pal.pos = w.map.settle(spot - Vector2(12, 0))
	w._fire(me, 2, spot + Vector2(5.5, 0), null)
	for i in 40:
		if me.dash_left > 0.0:
			w._step_dash(me)
		w._step_shoves()
		w.t += World.DT
	ok("mind your head: he carries them along", foe.pos.distance_to(spot) > 5.2 and foe.pos.x > me.pos.x, "%.1f m, he %.1f m" % [foe.pos.distance_to(spot), me.pos.distance_to(spot)])
	pal.pos = me.pos
	w.zones.clear()
	var out := w.damage(foe, pal, 100.0, "true", {})
	w._fire(me, 3, me.pos, null)
	var safe := w.damage(foe, pal, 100.0, "true", {})
	pal.pos = me.pos + Vector2(6, 0)
	var left := w.damage(foe, pal, 100.0, "true", {})
	ok("guests in the house take a quarter less, outside nobody does", is_equal_approx(safe, out * 0.75) and is_equal_approx(left, out), str([out, safe, left]))
	w.dispose()

## Captain Casimiro: sleeps through the first stun, an anchor that moves whoever is lighter, a hammock blows swing past, a boat that heals.
func _captain() -> void:
	var w := World.new(7)
	var me := w.add_hero("casimiro", 0)
	var pal := w.add_hero("mimi", 0)
	var foe := w.add_hero("gaetano", 1)
	w.next_wave = INF
	w.t = 100.0
	var spot := w.map.lane_point(1, 40.0)
	for u: Unit in [me, pal, foe]:
		for i in 4:
			u.ranks[i] = 1
		u.mana = u.max_mana
	me.pos = spot
	w.add_effect(me, Unit.Fx.STUN, 1.0, 1.0, foe)
	var first := me.stunned(w.t)
	w.add_effect(me, Unit.Fx.STUN, 1.0, 1.0, foe)
	var second := me.stunned(w.t)
	w.t += 20.1
	w.add_effect(me, Unit.Fx.ROOT, 1.0, 1.0, foe)
	ok("sound asleep: the first stun or hold every 20s does nothing", not first and second and not me.rooted(w.t))
	w.t += 5.0
	var pull := func() -> Array:
		me.pos = spot
		foe.pos = w.map.settle(spot + Vector2(6, 0))
		foe.hp = foe.max_hp
		w._throw(me, me.ability(0), foe)
		for i in 30:
			w._step_shoves()
			w.t += World.DT
		return [me.pos.distance_to(spot), foe.pos.distance_to(spot)]
	var light: Array = pull.call()
	foe.max_hp = me.max_hp + 500.0
	var heavy: Array = pull.call()
	ok("the anchor moves whoever is lighter", light[0] < 0.1 and light[1] < 3.2 and heavy[0] > 2.8 and heavy[1] > 5.5, str(light) + str(heavy))
	pal.pos = spot - Vector2(2, 0)
	pal.effects.clear()
	pal.shield = 0.0
	w._fire(me, 1, pal.pos, pal)
	pal.effects.clear()
	pal.shield = 0.0
	var past := w.damage(foe, pal, 50.0, "phys", {"attack": true})
	var lands := w.damage(foe, pal, 50.0, "phys", {"attack": true})
	ok("in the hammock the first attack swings past", past == 0.0 and lands > 0.0)
	pal.hp = pal.max_hp * 0.5
	foe.pos = w.map.settle(spot + Vector2(40, 0))
	pal.pos = spot - Vector2(2, 0)
	me.pos = spot
	var before := pal.hp
	w._fire(me, 3, me.pos, null)
	for i in int(5.0 / World.DT) + 2:
		w._update_zones()
		w.t += World.DT
	ok("allies on the night boat heal", pal.hp - before > 100.0, "%.0f in 5s" % (pal.hp - before))
	w.dispose()

## Every hero has to stand in all the lists. One who is missing from the computer players' list never learns a skill, and nobody notices.
func _registered() -> void:
	var gaps := []
	for k: String in Heroes.DB:
		if not Bot.SKILL_ORDER.has(k): gaps.append(k + ": skills")
		if not Items.OWN.has(k): gaps.append(k + ": shopping")
		if not Lines.SAY.has(k): gaps.append(k + ": lines")
		if not RigStyle.STYLE.has(k): gaps.append(k + ": pose")
	ok("every hero stands in every list", gaps.is_empty(), ", ".join(gaps))

## Zoraida: a motor that warms up on the way and then hits twice, and a dash that goes further over water.
func _motor() -> void:
	var w := World.new(7)
	var me := w.add_hero("zoraida", 0)
	var foe := w.add_hero("gaetano", 1)
	w.next_wave = INF
	w.t = 100.0
	var spot := w.map.lane_point(1, 40.0)
	for i in 4:
		me.ranks[i] = 1
	me.mana = me.max_mana
	me.pos = spot
	me.warm_at = spot
	foe.pos = w.map.settle(spot + Vector2(1.6, 0))
	var hit := func() -> float:
		foe.hp = foe.max_hp
		w._attack_hit(me, foe, 60.0, false, 0.0)
		return foe.max_hp - foe.hp
	var cold: float = hit.call()
	w._fire(me, 1, me.pos, null)
	var warm: float = hit.call()
	var again: float = hit.call()
	ok("a warm motor hits twice, once", is_equal_approx(warm, cold * 1.45) and is_equal_approx(again, cold), str([cold, warm, again]))
	foe.pos = w.map.settle(spot + Vector2(30, 0))
	me.revs = 0.0
	w.cmd_move(me, w.map.lane_point(1, 62.0))
	for i in int(6.5 / World.DT):
		w.step()
	ok("walking warms it", me.revs >= 1.0, "%.2f" % me.revs)
	var dry := 0.0
	var wet := 0.0
	for i in GameMap.W * GameMap.H:
		var p := w.map._middle(i)
		if not w.map.walkable(p):
			continue
		me.pos = p
		for d: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
			var r := w.dash_range(me, me.ability(2), d)
			if w.map.wet_way(p, p + d * 5.5) > 0.8:
				wet = maxf(wet, r)
			else:
				dry = maxf(dry, r)
	ok("the dash goes half as far again over water", is_equal_approx(dry, 5.5) and is_equal_approx(wet, 8.25), "%.2f, %.2f" % [dry, wet])
	w.dispose()

## Shapi: his next hit is worth more when they have just lost him, a likeness that draws blows, thorns that turn people round, the dark.
func _likeness() -> void:
	var w := World.new(7)
	var me := w.add_hero("shapi", 0)
	var foe := w.add_hero("gaetano", 1)
	w.next_wave = INF
	w.t = 100.0
	var spot := w.map.lane_point(1, 40.0)
	for i in 4:
		me.ranks[i] = 1
	me.mana = me.max_mana
	me.pos = spot
	foe.pos = w.map.settle(spot + Vector2(3.0, 0))
	me.vis_mask = 3
	foe.vis_mask = 3
	me.astray = -1.0
	var hit := func() -> float:
		foe.hp = foe.max_hp
		return w.damage(me, foe, 100.0, "phys", {})
	var plain: float = hit.call()
	w._fire(me, 1, foe.pos, null)
	var m: Unit = w.minions.back()
	ok("a likeness stands there and he is out of sight", m != null and m.like == me and not w.sees(1, me) and w.can_target(foe, m) and not w.can_target(foe, me))
	var more: float = hit.call()
	ok("lost and found: one hit does 12% more", is_equal_approx(more, plain * 1.12) and is_equal_approx(hit.call(), plain), str([plain, more]))
	var gold := foe.gold
	var xp := foe.xp
	w.damage(foe, m, 99999.0, "true", {})
	ok("nobody is paid for a likeness", not m.alive and foe.gold == gold and foe.xp == xp and me.alive and foe.kills == 0)
	w._fire(me, 1, foe.pos, null)
	m = w.minions.back()
	foe.pos = w.map.fountain[1]
	for i in int(3.2 / World.DT):
		w.step()
	ok("it is gone after three seconds", not m.alive and not w.minions.has(m) or not m.alive)
	foe.facing = Vector2.RIGHT
	foe.pos = w.map.settle(spot + Vector2(3.0, 0))
	me.pos = spot
	var was := foe.pos
	w._ability_hit(me, 0, foe, 1.0)
	ok("thorns turn them round", foe.push.x < -1.0 and foe.turned > w.t, str(foe.push))
	foe.pos = was
	w._ability_hit(me, 3, foe, 1.0)
	me.vis_mask = 3
	me.paper = -1.0
	me.pos = w.map.settle(foe.pos + Vector2(-6.0, 0))
	var far := w.can_target(foe, me)
	me.pos = w.map.settle(foe.pos + Vector2(-2.0, 0))
	ok("in the dark only a few steps", not far and w.can_target(foe, me))
	w.dispose()

## Aurelia: a second and a half in the rain, then the lightning stuns. Whoever steps out in time stays dry, and a gust pushes them away.
func _rain() -> void:
	var w := World.new(7)
	var me := w.add_hero("aurelia", 0)
	var foe := w.add_hero("gaetano", 1)
	w.next_wave = INF
	w.t = 100.0
	var spot := w.map.lane_point(1, 40.0)
	for i in 4:
		me.ranks[i] = 1
	me.pos = spot
	foe.pos = w.map.settle(spot + Vector2(3.0, 0))
	var a: Dictionary = me.ability(1)
	var rain := func(secs: float) -> void:
		w.zones.clear()
		w._add_zone(me, 1, foe.pos, a.radius, w.t + float(a.dur), false, false).next_tick = w.t
		for i in int(secs / World.DT):
			w._update_zones()
			w.t += World.DT
		w.zones.clear()
	foe.hp = 9999.0
	foe.max_hp = 9999.0
	w._ability_hit(me, 0, foe, 1.0)
	ok("lightning on somebody dry does not stun", foe.stun_until < w.t)
	rain.call(1.2)
	ok("a short shower soaks nobody", foe.drenched < w.t)
	w.t += 3.0
	rain.call(1.7)
	ok("a second and a half in the rain does", foe.drenched > w.t)
	w._ability_hit(me, 0, foe, 1.0)
	ok("then the lightning stuns, once", is_equal_approx(foe.stun_until, w.t + 0.75) and foe.drenched < w.t, str(foe.stun_until - w.t))
	var was := foe.pos.distance_to(me.pos)
	foe.push = Vector2.ZERO
	w._ability_hit(me, 2, foe, 1.0)
	ok("a gust pushes away from her", foe.push.dot(foe.pos - me.pos) > 0.0 and was > 0.0, str(foe.push))
	w.dispose()

## Me and a friend against two, in the middle of a street, nobody else near, everybody at level 11.
func _four(mine: String, theirs: String, id := "", on_foe := false) -> Dictionary:
	var w := World.new(7)
	var d := {"w": w, "me": w.add_hero(mine, 0), "pal": w.add_hero("gaetano", 0), "foe": w.add_hero(theirs, 1), "two": w.add_hero("gaetano", 1)}
	w.next_wave = INF
	w.t = 200.0
	var spot := w.map.lane_point(1, 60.0)
	for k: String in ["me", "pal", "foe", "two"]:
		var u: Unit = d[k]
		u.pos = spot + {"me": Vector2.ZERO, "pal": Vector2(-2, 0), "foe": Vector2(2, 0), "two": Vector2(3, 1)}[k]
		u.prev = u.pos
		u.level = 11
		u.ranks = [3, 3, 3, 2]
		u.items = []
		if id != "" and u == (d.foe if on_foe else d.me):
			u.items.append(id)
		w.recalc(u)
		u.hp = u.max_hp
		u.mana = u.max_mana
		u.last_combat = -99.0
	return d

## What the shop promises about an item, measured with it and without it. Each number stands in its description in data/items.gd.
func _promises() -> void:
	var seen := {}
	var near := func(a: float, b: float) -> bool: return absf(a - b) <= 0.02 * absf(b)
	var says := func(id: String, got: float, want: float) -> void:
		seen[Items.DB[id].unique] = true
		ok("%s does what it says" % Items.DB[id].name, near.call(got, want), "%.3f, should be %.3f" % [got, want])
	var scene := func(id: String, on_foe := false) -> Dictionary: return _four("carmela", "pasquale", id, on_foe)
	var step := func(d: Dictionary, secs: float) -> void:
		for i in roundi(secs / World.DT):
			d.w.step()
	var hit := func(d: Dictionary, crit := 0.0) -> float:          # one attack, and what it took off
		d.me.crit = crit
		d.me.windup_target = d.foe
		d.w._release_attack(d.me)
		var before: float = d.foe.hp
		for i in 40:
			d.w.step()
			if d.foe.hp < before:
				return before - d.foe.hp
		return 0.0
	var d: Dictionary
	# speed
	for t: Array in [["boots_haste", 1.10, 0.0], ["boots_haste", 1.0, 200.0]]:
		d = scene.call(t[0])
		d.me.last_combat = t[2]
		d.w.step()
		says.call(t[0], d.me.ms_now / d.me.ms, t[1])
	d = scene.call("boots_war"); hit.call(d); d.w.step()
	ok("Five-a-Side Boots: faster after an attack", d.me.effects.any(func(e: Unit.Effect) -> bool: return e.kind == Unit.Fx.HASTE and near.call(e.amount, 0.08))); seen.kickoff = true
	d = scene.call("coffee_tray"); step.call(d, 1.0)
	ok("Coffee Tray: friends walk faster", d.pal.effects.any(func(e: Unit.Effect) -> bool: return e.kind == Unit.Fx.HASTE and near.call(e.amount, 0.06))); seen.round = true
	# numbers that change a hit
	d = scene.call("boots_guard", true)
	var c: Dictionary = scene.call("", true)
	d.foe.armor = 50.0; c.foe.armor = 50.0
	says.call("boots_guard", d.w.damage(d.me, d.foe, 100.0, "phys", {"attack": true}) / c.w.damage(c.me, c.foe, 100.0, "phys", {"attack": true}), 0.92)
	d = scene.call("laundry_cape", true); d.foe.mr = 0.0
	var once: float = d.w.damage(d.me, d.foe, 100.0, "magic", {"slot": 0})
	says.call("laundry_cape", once / d.w.damage(d.me, d.foe, 100.0, "magic", {"slot": 0}), 0.5)
	var by := func(id: String, crit: float) -> float:
		var one: Dictionary = scene.call(id)
		one.foe.armor = 0.0; one.foe.hreg = 0.0; one.foe.max_hp = 2000.0; one.foe.hp = 2000.0; one.me.ad = 100.0
		return hit.call(one, crit)
	says.call("red_horn", by.call("red_horn", 1.0) / by.call("", 1.0), 2.05 / 1.75)
	var plain: float = by.call("", 0.0)
	var shaved: float = by.call("grater", 0.0)
	says.call("grater", (shaved - plain) / 2000.0, 0.04)
	d = scene.call("mandolin"); d.two.armor = 0.0; d.me.ad = 100.0
	for i in 3: hit.call(d)
	says.call("mandolin", d.two.max_hp - d.two.hp, 45.0)
	d = scene.call("opening_night"); says.call("opening_night", d.me.ap, 115.0 * 1.2)
	# slows
	d = scene.call("swordfish"); hit.call(d)
	ok("Frozen Swordfish: an attack slows", d.foe.effects.any(func(e: Unit.Effect) -> bool: return e.kind == Unit.Fx.SLOW and near.call(e.amount, 0.30))); seen.frozen = true
	d = scene.call("granita"); d.w._ability_hit(d.me, 0, d.foe, 50.0)
	ok("Lemon Granita: an ability slows", d.foe.effects.any(func(e: Unit.Effect) -> bool: return e.kind == Unit.Fx.SLOW and near.call(e.amount, 0.20))); seen.chill = true
	d = scene.call("boots_ward", true); d.w.add_effect(d.foe, Unit.Fx.SLOW, 2.0, 0.5, d.me); says.call("boots_ward", d.foe.effects.back().amount, 0.35)
	d = scene.call("drain_cover", true); d.foe.key = "gaetano"; d.w.add_effect(d.foe, Unit.Fx.STUN, 2.0, 1.0, d.me); says.call("drain_cover", d.foe.stun_until - d.w.t, 1.6)
	# healing, and what stops it
	for id: String in ["garlic", "burnt_moka"]:
		d = scene.call(id); d.foe.hp = 300.0; d.w.damage(d.me, d.foe, 10.0, "true", {}); var low: float = d.foe.hp
		d.w.heal(d.foe, d.foe, 100.0, true); says.call(id, d.foe.hp - low, 65.0)
	d = scene.call("parmigiana", true); d.foe.hp = d.foe.max_hp * 0.41; d.w.damage(d.me, d.foe, d.foe.max_hp * 0.02, "true", {}); says.call("parmigiana", d.foe.hp / d.foe.max_hp, 0.53)
	d = scene.call("second_slice", true); d.w.damage(d.me, d.foe, 99999.0, "true", {}); says.call("second_slice", d.foe.hp / d.foe.max_hp, 0.25)
	d.w.damage(d.me, d.foe, 99999.0, "true", {}); ok("The Second Slice: only once", not d.foe.alive)
	d = scene.call("sea_urchin", true); hit.call(d); ok("Sea Urchin Plate: the attacker is hurt", d.me.hp < d.me.max_hp); seen.thorns = true
	# the ultimate
	d = scene.call("limoncello"); d.me.mana = d.me.max_mana * 0.5; d.me.hp = d.me.max_hp * 0.5; var cost: float = d.me.mana_cost(3)
	ok("the ultimate goes off", d.w.cast(d.me, 3, d.foe.pos, d.foe)); says.call("limoncello", (d.me.mana + cost) / d.me.max_mana, 0.7); says.call("limoncello", d.me.hp / d.me.max_hp, 0.58)
	d = scene.call("drum"); d.w.cast(d.me, 3, d.foe.pos, d.foe)
	ok("Procession Drum: friends walk and hit faster", d.pal.effects.any(func(e: Unit.Effect) -> bool: return e.kind == Unit.Fx.HASTE and near.call(e.amount, 0.15)) and d.pal.effects.any(func(e: Unit.Effect) -> bool: return e.kind == Unit.Fx.ASPD and near.call(e.amount, 0.20))); seen.march = true
	d = scene.call("dream_book"); d.me.cd[3] = d.w.t + 80.0; d.w.damage(d.me, d.foe, 99999.0, "true", {}); says.call("dream_book", d.me.cd[3] - d.w.t, 60.0)
	# gifts to friends
	var gift := func(id: String) -> float:
		var one: Dictionary = scene.call(id)
		one.me.key = "rosaria"; one.me.ap = 0.0; one.pal.hp = 100.0; one.w._fire(one.me, 1, one.pal.pos, one.pal)
		return one.pal.hp - 100.0
	says.call("sfogliatella", gift.call("sfogliatella") / gift.call(""), 1.2)
	var never := []
	for id: String in Items.DB:
		if Items.DB[id].has("unique") and not seen.has(Items.DB[id].unique): never.append(id)
	ok("every promise in the shop is measured", never.is_empty(), str(never))

## What the passives of the heroes from Naples promise, and Signal's: those of the others are measured where their hero is tested.
func _passives() -> void:
	var near := func(what: String, got: float, want: float) -> void: ok(what, absf(got - want) <= 0.02 * absf(want), "%.3f, should be %.3f" % [got, want])
	var has := func(u: Unit, kind: int, amount: float) -> bool: return u.effects.any(func(e: Unit.Effect) -> bool: return e.kind == kind and absf(e.amount - amount) <= 0.02 * amount)
	# what the n-th attack in a row takes off somebody with 2000 health and no armor, by a hero with 100 attack damage and no luck
	var blows := func(key: String, n: int, dist := 2.0) -> Array:
		var d := _four(key, "pasquale")
		var out := []
		d.foe.pos = d.me.pos + Vector2(dist, 0)
		for i in n:
			d.foe.armor = 0.0; d.foe.mr = 0.0; d.foe.hreg = 0.0; d.foe.max_hp = 2000.0; d.foe.hp = 2000.0; d.me.ad = 100.0; d.me.ap = 0.0; d.me.crit = 0.0
			d.me.windup_target = d.foe
			d.w._release_attack(d.me)
			for k in 40:
				if d.foe.hp < 2000.0: break
				d.w.step()
			out.append(2000.0 - d.foe.hp)
		return out
	var d := _four("carmela", "gennaro"); d.foe.hp = d.foe.max_hp * 0.36; d.w.damage(d.me, d.foe, d.foe.max_hp * 0.02, "true", {})
	ok("Still Warm: a crust below 35%", has.call(d.foe, Unit.Fx.SHIELD, d.foe.max_hp * 0.22))
	var row: Array = blows.call("concetta", 3); near.call("Have You Eaten?: every third attack 4% of the health on top", row[2] - row[1], 80.0)
	d = _four("nunzia", "pasquale"); d.foe.hp = d.foe.max_hp * 0.44; var weak: float = d.w.damage(d.me, d.foe, 10.0, "true", {}); d.foe.hp = d.foe.max_hp; near.call("Last Slice: 14% more below 45%", weak / d.w.damage(d.me, d.foe, 10.0, "true", {}), 1.14)
	var rest := func(key: String) -> float:
		var one := _four(key, "pasquale")
		one.foe.pos += Vector2(30, 0); one.two.pos += Vector2(30, 0); one.me.hreg = 0.0; one.me.hp = 500.0
		for i in roundi(4.0 / World.DT): one.w.step()
		return (one.me.hp - 500.0) / one.me.max_hp
	near.call("Siesta: 2% a second out of combat", rest.call("ciuccio") / 4.0, 0.02)
	d = _four("fiammetta", "pasquale"); d.foe.mr = 0.0; d.foe.hp = 9000.0; d.foe.max_hp = 9000.0
	var took := []
	for i in 2:
		var b: float = d.foe.hp
		d.w._ability_hit(d.me, 0, d.foe, 100.0); took.append(b - d.foe.hp)
	near.call("Encore: the second ability 15% harder", took[1] / took[0], 1.15)
	d = _four("pasquale", "carmela"); d.me.ap = 0.0; d.w.cast(d.me, 0, d.foe.pos, d.foe)
	ok("As I Was Saying: an ability readies the weapon", d.me.spellblade and d.me.atk_ready <= d.w.t)
	near.call("As I Was Saying: 25 and 5 for each level", Heroes.duly_noted(11, 0.0), 80.0); near.call("As I Was Saying: a quarter of the ability power", Heroes.duly_noted(11, 100.0) - Heroes.duly_noted(11, 0.0), 25.0)
	near.call("From the Next Street: 15% more from far away", blows.call("carmela", 1, 6.0)[0] / 100.0, 1.15)
	d = _four("gaetano", "pasquale"); d.me.ad = 100.0; d.foe.pos = d.me.pos + Vector2(1.2, 0); d.me.windup_target = d.foe; d.w._release_attack(d.me)
	for i in 10: d.w.step()
	ok("Loud Fuse: 22 and 18% over 3s", has.call(d.foe, Unit.Fx.DOT, 40.0 / 3.0))
	d = _four("rosaria", "pasquale"); d.w._fire(d.me, 1, d.pal.pos, d.pal); ok("Caffeinated: who gets a coffee walks faster", has.call(d.pal, Unit.Fx.HASTE, 0.15))
	d = _four("carmela", "pulcinella"); d.two.armor = 91.0; d.two.mr = 91.0
	near.call("Good Company: 9 armor for friends", d.w.mitigation(null, d.two, "phys"), 0.5); near.call("Good Company: 9 magic resist", d.w.mitigation(null, d.two, "magic"), 0.5)
	d = _four("carmela", "totonno"); d.w.add_effect(d.foe, Unit.Fx.STUN, 2.0, 1.0, d.me); near.call("Fourth Floor: a stun lasts 35% less", d.foe.stun_until - d.w.t, 1.3)
	d = _four("munaciello", "pasquale"); d.foe.pos = d.me.pos + Vector2(1.2, 0); var purse: float = d.me.gold; d.me.windup_target = d.foe; d.w._release_attack(d.me); near.call("Loose Change: 6 gold from a pocket", d.me.gold - purse, 6.0)
	d = _four("assunta", "pasquale"); var free: float = d.w.damage(d.foe, d.me, 10.0, "true", {}); d.w._ability_hit(d.me, 0, d.foe, 10.0); near.call("I See It Clearly: 12% less from whom she has jinxed", d.w.damage(d.foe, d.me, 10.0, "true", {}) / free, 0.88)
	d = _four("mimi", "pasquale"); d.foe.hp = 9000.0; d.foe.max_hp = 9000.0; d.w.step(); var slow_: float = d.me.aspd_now
	for i in 7:
		d.foe.pos = d.me.pos + Vector2(1.2, 0); d.me.windup_target = d.foe; d.w._release_attack(d.me)
		for k in 8: d.w.step()
	near.call("And Again, Faster: 4%, five times", d.me.aspd_now / slow_, 1.20)
	d = _four("signal", "pasquale"); d.w.sunset = 9999.0; near.call("Runs on Sunshine: twice by day", d.w.mana_back(d.me) / d.me.mreg, 2.0); d.w.sunset = 0.0; near.call("Runs on Sunshine: as usual by night", d.w.mana_back(d.me) / d.me.mreg, 1.0)
	d.me.pos = d.w.cafes[0].pos; d.w.cafes[0].team = 0; near.call("Runs on Sunshine: three times beside a lit coffee bar", d.w.mana_back(d.me) / d.me.mreg, 3.0)
	d = _four("sasa", "pasquale"); d.w.add_effect(d.pal, Unit.Fx.SLOW, 5.0, 0.4, d.foe); d.w._fire(d.me, 1, d.pal.pos, d.pal); ok("That Wakes You Up: no slow is left", not d.pal.effects.any(func(e: Unit.Effect) -> bool: return e.kind == Unit.Fx.SLOW and e.until > d.w.t))

## What each topping's card says, measured. The second helping is measured in _toppings().
func _cards() -> void:
	var seen := {"seconds": true}
	var near := func(id: String, what: String, got: float, want: float) -> void:
		seen[id] = true
		ok("%s: %s" % [Toppings.DB[id].name, what], absf(got - want) <= 0.02 * absf(want), "%.3f, should be %.3f" % [got, want])
	var amounts := func(u: Unit, kind: int) -> Array: return u.effects.filter(func(e: Unit.Effect) -> bool: return e.kind == kind).map(func(e: Unit.Effect) -> float: return e.amount)
	var on := func(key: String, id: String) -> Dictionary:
		var one := _four(key, "pasquale")
		one.me.ad = 100.0; one.me.ap = 50.0; one.foe.mr = 0.0; one.foe.hreg = 0.0; one.foe.max_hp = 9000.0; one.foe.hp = 9000.0
		one.me.toppings[0] = [id] if id != "" else []
		return one
	var burn := 12.0 + 5.0 * 11 + 0.12 * 150.0
	var d: Dictionary = on.call("carmela", "chilli"); d.w._ability_hit(d.me, 0, d.foe, 10.0)
	near.call("chilli", "so much over three seconds", amounts.call(d.foe, Unit.Fx.DOT)[0] * 3.0, burn)
	for i in 5: d.w._ability_hit(d.me, 0, d.foe, 10.0)
	ok("Chilli: hit six times, it still burns once", amounts.call(d.foe, Unit.Fx.DOT).size() == 1)
	d = on.call("gaetano", "chilli"); d.foe.pos = d.me.pos + Vector2(1.2, 0); d.me.windup_target = d.foe; d.w._release_attack(d.me)
	for i in 10: d.w.step()
	d.me.ad = 100.0; d.me.ap = 50.0; d.w._ability_hit(d.me, 0, d.foe, 10.0); var both: Array = amounts.call(d.foe, Unit.Fx.DOT)
	near.call("chilli", "burns beside Gaetano's own fuse", (both.max() as float) * 3.0 if both.size() == 2 else 0.0, burn)
	d = on.call("carmela", "mozzarella"); d.foe.effects.clear(); d.w._top_hit(d.me, 0, d.foe, 10.0); near.call("mozzarella", "a quarter slower", amounts.call(d.foe, Unit.Fx.SLOW)[0], 0.25)
	near.call("mozzarella", "for 1.2 seconds", d.foe.effects.back().until - d.w.t, 1.2)
	d = on.call("carmela", "anchovy"); d.me.hp = 300.0; d.w._ability_hit(d.me, 0, d.foe, 100.0); near.call("anchovy", "20% of what a hero loses", (d.me.hp - 300.0) / (9000.0 - d.foe.hp), 0.20)
	d.me.hp = 300.0; d.w._top_hit(d.me, 0, d.w.structures[0], 100.0); near.call("anchovy", "8% of the rest", d.me.hp - 300.0, 8.0)
	d = on.call("carmela", "garlic"); var free: float = d.w.damage(d.foe, d.me, 10.0, "true", {}); d.w._ability_hit(d.me, 0, d.foe, 10.0); near.call("garlic", "12% less from whom it hit", d.w.damage(d.foe, d.me, 10.0, "true", {}) / free, 0.88)
	near.call("garlic", "for three seconds", d.foe.jinx_until - d.w.t, 3.0)
	d = on.call("carmela", "oil"); d.w._top_cast(d.me, 0); near.call("oil", "a quarter faster", amounts.call(d.me, Unit.Fx.HASTE)[0], 0.25); near.call("oil", "for 1.5 seconds", d.me.effects.back().until - d.w.t, 1.5)
	d = on.call("carmela", "crust"); d.w._top_cast(d.me, 0); near.call("crust", "a shield for 2.5 seconds", d.me.effects.back().until - d.w.t, 2.5); ok("Thick Crust: the shield is there", d.me.shield > 80.0, "%.0f" % d.me.shield)
	near.call("basil", "18% sooner", Heroes.val(Toppings.change({"cd": [10.0, 0.0]}, ["basil"]).cd, 1), 8.2)
	var wide := Toppings.change({"cd": 1.0, "range": 10.0, "radius": 2.0, "width": 1.0}, ["truffle"]); near.call("truffle", "15% more range", wide.range, 11.5)
	ok("Truffle: more ground too", wide.radius > 2.0 and wide.width > 1.0)
	var never := Toppings.DB.keys().filter(func(id: String) -> bool: return not seen.has(id))
	ok("every topping is measured", never.is_empty(), str(never))

## Computer players know two tricks: Kapi waits at a corner until nobody sees him, Dieudonné does not use one ability twice while his heel is ready.
func _tricks() -> void:
	var w := World.new(5)
	w.next_wave = INF
	for team in 2: w.brains.append(TeamBrain.new(w, team, {}))
	var kapi := w.add_hero("kapi", 0)
	var foe := w.add_hero("carmela", 1)
	w.brains[0].add_bot(kapi, "master")
	var bot: Bot = w.brains[0].bots[0]
	var from := w.map.lane_point(1, 60.0)
	var hide := Vector2.INF
	for i in 400:                       # the nearest place off the street to stand at
		var p := from + Vector2.from_angle(i * 0.7) * (6.0 + i * 0.01)
		if w.map.walkable(p) and w._off_the_street(p):
			hide = p
			break
	kapi.pos = hide; kapi.level = 11; kapi.ranks = [3, 3, 3, 2]; kapi.last_combat = -99.0; w.recalc(kapi); kapi.hp = kapi.max_hp; kapi.mana = 0.0
	foe.pos = from
	bot.next_think = INF
	bot._perceive()
	var waits := bot._lies_in_wait(foe.pos + (foe.pos - hide).normalized() * 2.0, foe)
	for i in roundi(2.5 / World.DT): w._rumour(kapi); w.t += World.DT
	ok("a computer Kapi waits at the corner until nobody sees him", hide != Vector2.INF and waits and kapi.unseen)
	foe.pos = hide + (from - hide).normalized() * 5.0
	ok("and comes out once somebody is close", not bot._lies_in_wait(foe.pos, foe), "%.1f m" % hide.distance_to(foe.pos))
	var die := w.add_hero("dieudonne", 0)
	w.brains[0].add_bot(die, "master")
	var two: Bot = w.brains[0].bots.back()
	die.ranks = [3, 3, 3, 2]; die.mana = 500.0; two.margin = 0.2; die.worn.assign([0])
	ok("a computer Dieudonné turns on his heel before the second glove", not two._worth_now(0, die.ability(0), foe, 5.0))
	die.cd[1] = w.t + 9.0
	ok("but does not wait for it", two._worth_now(0, die.ability(0), foe, 5.0))
	w.dispose()

## The animals announce a move of their own: it hits whoever stays, misses whoever leaves, and a miss costs the animal its balance.
func _moves() -> void:
	for key: String in ["gatto", "gabbiano", "granchio", "siren", "mountain"]:
		for leaves in 2:
			var w := World.new(3)
			w.next_wave = INF
			var u := w.add_hero("pasquale", 0)
			w.recalc(u); u.max_hp = 9000.0; u.hp = 9000.0; u.armor = 0.0; u.mr = 0.0; u.hreg = 0.0
			for c in w.camps: c.at = 0.0
			while w.tick < 31: w.step()
			var m: Unit = null
			for x in w.monsters:
				if x.key == key and m == null: m = x
			u.pos = w.map.settle(m.pos + Vector2(m.radius + 1.0, 0.4)); u.prev = u.pos
			m.target = u; m.strings = 2; m.atk_ready = 0.0; m.max_hp = 9000.0; m.hp = 9000.0
			w._update_monster(m)
			var th: Threat = w.threats[0] if not w.threats.is_empty() else null
			var warned := th != null and th.at - w.t > 0.8 and th.hits(u.pos, u.radius)
			var before := u.hp
			if leaves and th: w.cmd_move(u, u.pos + th.way_out(u.pos, u.radius).normalized() * (th.way_out(u.pos, u.radius).length() + 0.6))
			while w.threats.size() > 0: w.step()
			var lost := before - u.hp
			if not leaves:
				ok("%s: warns, then hits whoever stays" % key, warned and absf(lost - m.ad * float(Threat.MOVES[key].hit)) < 1.0, "%.0f" % lost)
			else:
				var boss := key in ["siren", "mountain"]
				var easy := w.damage(u, m, 100.0, "true", {})
				ok("%s: walking away is enough" % key, lost == 0.0, "%.0f" % lost)
				ok("%s: %s" % [key, "never dazed" if boss else "a miss makes it easier to hurt"], (m.dazed_until > w.t) != boss and (easy > 129.0) != boss, "%.0f" % easy)
			w.dispose()

## Wet prints: only after water, only for a while, and they show which way.
func _wet_feet() -> void:
	var w := World.new(3)
	w.next_wave = INF
	for c in w.camps: c.at = INF
	var u := w.add_hero("pasquale", 0)
	w.recalc(u)
	u.pos = Vector2(30, 50); u.prev = u.pos
	w.cmd_move(u, Vector2(40, 50))
	for i in 60: w.step()
	ok("dry feet leave no prints", w.prints.is_empty())
	var wet := Vector2.ZERO
	for x in range(700, 900):
		if w.map.wading(Vector2(x * 0.1, 44.0)) and w.map.walkable(Vector2(x * 0.1, 44.0)):
			wet = Vector2(x * 0.1, 44.0)
			break
	u.pos = wet; u.prev = wet; u.path.clear()
	w.step()
	w.cmd_move(u, wet + Vector2(-14, 2))
	for i in 90: w.step()
	var right := w.prints.filter(func(p: Dictionary) -> bool: return p.dir.dot((u.pos - wet).normalized()) > 0.3 and not w.map.wading(p.pos + p.dir * 0.3)).size()
	ok("out of the water they do, and the toes point the right way", w.prints.size() > 3 and right >= w.prints.size() - 1, "%d of %d" % [right, w.prints.size()])
	for i in int((World.DRIPS + World.PRINT_DRY + 1.0) / World.DT): w.step()
	ok("and they dry", w.prints.is_empty())
	w.dispose()

## The eel in the canal: flees along the boats' way, can be cornered, and makes the side that catches it quick in the water.
func _capitone() -> void:
	var w := World.new(3)
	w.next_wave = INF
	for c in w.camps: c.at = INF
	var u := w.add_hero("pasquale", 0)
	var foe := w.add_hero("carmela", 1)
	for h: Unit in [u, foe]: w.recalc(h)
	w.eel.at = 0.0
	while w.eel.unit == null: w.step()
	var m: Unit = w.eel.unit
	var c := w.map.taxi_ways[w.eel.line]
	var s := c.get_closest_offset(m.pos)
	u.pos = w.map.settle(c.sample_baked(s - 2.0)); u.prev = u.pos
	var far := 0.0
	for i in int(World.EEL_BURST / World.DT):
		w.step()
		far = maxf(far, c.get_closest_offset(m.pos) - s)
	ok("the eel flees from whoever comes near, faster than they wade", far > u.ms * GameMap.WADE * World.EEL_BURST, "%.1f m" % far)
	var off := 0.0
	for i in 60:
		u.pos = w.map.settle(m.pos + Vector2(1.0, 0)) if i % 20 == 0 else u.pos
		for k in 15: w.step()
		off = maxf(off, c.get_closest_point(m.pos).distance_to(m.pos))
	ok("the eel stays on the boats' way", off < 1.5, "%.1f m" % off)
	w.damage(u, m, 9999.0, "true", {})
	ok("the eel is caught and comes back later", not m.alive and w.eel.unit == null and w.eel.at > w.t + 60.0)
	var wet := c.sample_baked(1.0)
	for h: Unit in [u, foe]:
		h.pos = wet
		w._status(h)
	ok("water does not slow the side that caught it, the other it does", w.map.wading(wet) and u.ms_now > u.ms * 1.05 and foe.ms_now < foe.ms * 0.8, "%.2f %.2f" % [u.ms_now, foe.ms_now])
	w.dispose()
	var other := World.new(3, GameMap.new("iquitos"))
	ok("the eel lives in Naples only", other.eel.at == INF)
	other.dispose()

## The great moves of the two bosses: who has to stand where, and what it costs the boss to hit nobody.
func _great_moves() -> void:
	for key: String in Threat.GREAT:
		for clever in 2:
			var w := World.new(3)
			w.next_wave = INF
			var u := w.add_hero("pasquale", 0)
			w.recalc(u); u.max_hp = 9000.0; u.hp = 9000.0; u.armor = 0.0; u.mr = 0.0; u.hreg = 0.0
			for c in w.camps: c.at = 0.0
			while w.tick < 31: w.step()
			var m: Unit = w.monsters.filter(func(x: Unit) -> bool: return x.key == key)[0]
			u.pos = w.map.settle(m.pos + Vector2(6.2, 0.0)); u.prev = u.pos
			m.target = u; m.atk_ready = 0.0; m.hp = m.max_hp * 0.6
			w._update_monster(m)
			var first := w.threats.duplicate()
			ok("%s: a great move at two thirds, once" % key, m.great == 1 and first.size() == int(Threat.GREAT[key].get("rays", 1)) * (2 if Threat.GREAT[key].has("again") else 1))
			var before := u.hp
			while not w.threats.is_empty():
				var next: Array = w.threats.filter(func(x: Threat) -> bool: return w.t >= x.born)
				if clever:
					u.pos = w.map.settle(m.pos + (Vector2(3.4, 0) if key == "siren" else (u.pos - m.pos)))
					for th: Threat in next:
						if th.way_out(u.pos, u.radius) != Vector2.ZERO: u.pos += th.way_out(u.pos, u.radius) * 1.05
					u.prev = u.pos
				w.step()
			if clever:
				ok("%s: whoever stands in the right place is not hurt, and the boss is out of breath" % key, u.hp == before and m.dazed_until > w.t)
			else:
				ok("%s: whoever stays where they are is hit" % key, u.hp < before and m.dazed_until < w.t and (key != "siren" or u.stunned(w.t)), "%.0f" % (before - u.hp))
			w.dispose()

## One of four stays where the song is: the boss is out of breath all the same, for half as long.
func _great_team() -> void:
	var w := World.new(3)
	w.next_wave = INF
	for c in w.camps: c.at = 0.0
	var us: Array[Unit] = []
	for key in ["pasquale", "nunzia", "carmela", "gennaro"]:
		var u := w.add_hero(key, 0)
		w.recalc(u); u.max_hp = 9000.0; u.hp = 9000.0
		us.append(u)
	while w.tick < 31: w.step()
	var m: Unit = w.monsters.filter(func(x: Unit) -> bool: return x.key == "siren")[0]
	m.hp = m.max_hp * 0.6; m.target = us[0]; m.atk_ready = 0.0
	for i in 4: us[i].pos = w.map.settle(m.pos + Vector2(3.0, 0).rotated(i * 0.5)); us[i].prev = us[i].pos
	w._update_monster(m)
	while not w.threats.is_empty():
		for i in 4: us[i].pos = w.map.settle(m.pos + Vector2(6.4 if i == 0 else 3.0, 0).rotated(i * 0.5)); us[i].prev = us[i].pos
		w.step()
	ok("one of four hit by the song: out of breath for half as long", m.great_hits == 1 and absf(m.dazed_until - w.t - Threat.DAZED * 0.75) < 0.1, "%d hit, %.2f s" % [m.great_hits, m.dazed_until - w.t])
	w.dispose()

## Animals asleep at their hour: the first blow costs them more, the second does not, and the others are awake.
func _naps() -> void:
	for late: bool in [false, true]:
		for key: String in ["gatto", "gabbiano", "granchio"]:
			var d := _four("nunzia", "pasquale")
			var w: World = d.w
			w.sunset = 0.0 if late else 700.0
			var m := w._new_unit(Unit.Kind.MONSTER, 2, d.me.pos + Vector2(0, 4))
			m.key = key; m.max_hp = 1000.0; m.hp = 1000.0; m.camp = 0
			d.me.role = "carry"
			w.damage(d.me, m, 10.0, "true", {})
			var first := 1000.0 - m.hp
			w.damage(d.me, m, 10.0, "true", {})
			var more := first - (1000.0 - first - m.hp)
			var want := 1000.0 * World.NAP_BLOW if key == ("gabbiano" if late else "gatto") else 0.0
			ok("%s by %s: %s" % [key, "night" if late else "day", "asleep, the first blow counts" if want > 0.0 else "awake"], absf(more - want) < 0.5, "%.0f more" % more)
			w.dispose()

## What the last animal lends whoever works the alleys, and only them.
func _lent() -> void:
	for key: String in World.LENT:
		var d := _four("nunzia", "pasquale")
		var w: World = d.w
		for h: Unit in [d.me, d.pal]:
			var m := w._new_unit(Unit.Kind.MONSTER, 2, h.pos + Vector2(0, 4))
			m.key = key; m.max_hp = 10.0; m.hp = 10.0; m.camp = 0
			h.role = "alleys" if h == d.me else "carry"
			w.damage(h, m, 99.0, "true", {})
		ok("%s lends something to whoever works the alleys, not to others" % key, d.me.lent == key and d.me.lent_until > w.t and d.pal.lent_until < w.t)
		w.step()
		var pace: float = d.me.ms_now / d.me.ms
		d.foe.pos = d.me.pos + Vector2(1.2, 0)
		var took := []
		for i in 2:
			d.foe.armor = 0.0; d.foe.max_hp = 5000.0; d.foe.hp = 5000.0; d.me.crit = 0.0
			w._attack_hit(d.me, d.foe, 50.0, false, 0.0)
			took.append(5000.0 - d.foe.hp)
		var more: float = took[0] - took[1]
		ok("%s: what it is good for, and only once" % World.LENT[key], {"gatto": absf(more - 129.0) < 1.0, "gabbiano": absf(pace - 1.12) < 0.01 and absf(more) < 1.0, "granchio": d.foe.rooted(w.t) and absf(more) < 1.0}[key] and d.me.lent_until < w.t, "%.0f more, pace %.2f" % [more, pace])

## What only one hero's body does really happens: once an early way out in the rig left six of them without it, and no still picture showed it.
func _touches() -> void:
	var size := func(key: String, bone: String, flag: String) -> float:
		var r := Rig.make(key)
		root.add_child(r)
		r.set(flag, true)
		for i in 20:
			r.animate(0.05)
		var k: float = r.sk.get_bone_pose_scale(r.id[bone]).x
		r.free()
		return k
	for t: Array in [["aurelia", "lead2", "raining"], ["casimiro", "prop", "reaching"], ["eusebio", "prop_l", "doorless"], ["pelejo", "fore_l", "reaching"]]:
		var k: float = size.call(t[0], t[1], t[2])
		ok("what is somewhere else is not in the hand of " + t[0], k < 0.05, "%.2f" % k)
	var z := Rig.make("zoraida")
	root.add_child(z)
	z.animate(0.05)
	var was: Quaternion = z.sk.get_bone_pose_rotation(z.id.spin)
	z.revs = 1.0
	z.animate(0.05)
	ok("her propeller turns", was.angle_to(z.sk.get_bone_pose_rotation(z.id.spin)) > 0.2)
	z.free()
	var s := Rig.make("shapi")
	root.add_child(s)
	s.animate(0.05)
	ok("his lamp has its size", s.sk.get_bone_pose_scale(s.id.lamp).x > 1.4)
	s.free()
	# how far a bone of one hero turns when the match says so, both at the same moment, in degrees
	var moved := func(key: String, bone: String, flag: String) -> float:
		var at := []
		for on: bool in [false, true]:
			var r := Rig.make(key)
			root.add_child(r)
			r.clock = 1.0
			r.set(flag, on)
			for i in 40:
				r.animate(0.03)
			at.append(r._whole(bone))
			r.free()
		return rad_to_deg((at[0] as Quaternion).angle_to(at[1]))
	for key: String in Rig.CHIN:
		var up: float = moved.call(key, "head", "from_above")
		ok("in a match the chin is up: " + key, up > Rig.CHIN[key] * 0.6, "%.0f degrees" % up)
	ok("Lorita's crest goes up when she listens", moved.call("lorita", "hair", "listening") > 20.0)
	ok("Shapi lifts a hand to beckon", moved.call("shapi", "fore_r", "beckoning") > 20.0, "%.0f degrees" % moved.call("shapi", "fore_r", "beckoning"))

## Mama Béa: over the shoulder and down behind her, off a wall and back, and the more people watch, the harder she hits.
func _sunday() -> void:
	var w := World.new(7)
	var me := w.add_hero("bea", 0)
	var foe := w.add_hero("gaetano", 1)
	var pal := w.add_hero("rosaria", 0)
	w.next_wave = INF
	w.t = 100.0
	var spot := w.map.lane_point(1, 40.0)
	for i in 4:
		me.ranks[i] = 1
	foe.max_hp = 9999.0
	foe.hp = 9999.0
	me.pos = spot
	pal.pos = w.map.settle(spot + Vector2(30, 0))
	foe.pos = w.map.settle(spot + Vector2(1.6, 0))
	var one := w.damage(me, foe, 100.0, "true", {})
	pal.pos = w.map.settle(spot + Vector2(-3, 1))
	me.hp = me.max_hp * 0.5
	var was_hp := me.hp
	var two := w.damage(me, foe, 100.0, "true", {})
	ok("a bigger crowd, a harder blow, and it does her good", is_equal_approx(one, 103.0) and is_equal_approx(two, 106.0) and me.hp > was_hp, str([one, two, me.hp - was_hp]))
	var side := foe.pos - me.pos
	w._fire(me, 1, foe.pos, null)
	for i in int(0.5 / World.DT):
		w._step_shoves()
		w.t += World.DT
	ok("over her shoulder: down again on the other side", (foe.pos - me.pos).normalized().dot(side.normalized()) < -0.7 and foe.pos.distance_to(me.pos) > 1.2, str(foe.pos - me.pos))
	var turned_back := 0
	var tries := 0
	for k in 160:
		var p := w.map.settle(w.map.lane_point(k % 3, 12.0 + k * 0.6) + Vector2.from_angle(k * 2.4) * 5.0)
		for q in 4:
			var dir := Vector2.from_angle(q * PI * 0.5 + 0.4)
			var free := 0.0
			while free < 5.0 and w.map.walkable(p + dir * free):
				free += 0.1
			if free < 1.0 or free > 4.5:
				continue
			tries += 1
			me.pos = p
			foe.pos = w.map.settle(p + Vector2(40, 0))
			w._fire(me, 2, p + dir * 5.0, null)
			var n := 0
			while me.dash_left > 0.0 and n < 200:
				w._step_dash(me)
				n += 1
			turned_back += int(me.sprung and w.map.walkable(me.pos))
	ok("a wall sends her back", tries > 20 and turned_back >= tries * 0.7, "%d of %d" % [turned_back, tries])
	w.dispose()

## Dieudonné: three different abilities make three certain hits, the glove counts, the trousers stay clean, and behind the first stands the next.
func _three_colours() -> void:
	var w := World.new(7)
	var me := w.add_hero("dieudonne", 0)
	var foe := w.add_hero("gaetano", 1)
	var other := w.add_hero("concetta", 1)
	w.next_wave = INF
	w.t = 100.0
	var spot := w.map.lane_point(1, 40.0)
	var ahead := (w.map.lane_point(1, 44.0) - spot).normalized()
	for u: Unit in [me, foe, other]:
		u.max_hp = 9999.0
		u.hp = 9999.0
		u.max_mana = 9999.0
		u.mana = 9999.0
	for i in 4:
		me.ranks[i] = 1
	me.crit = 0.0
	me.pos = spot
	foe.pos = spot + ahead * 4.0
	other.pos = spot + ahead * 6.0
	for s: int in [0, 0, 2]:
		w._dressed(me, s)
	var early := me.sharp
	w._dressed(me, 3)
	ok("three different ones, never the same twice", early == 0 and me.sharp == 3 and me.worn.is_empty(), str([early, me.sharp]))
	var plain := w.damage(me, foe, 100.0, "true", {})
	w._ability_hit(me, 0, foe, 1.0)
	var dared := w.damage(me, foe, 100.0, "true", {})
	var not_mine := w.damage(me, other, 100.0, "true", {})
	ok("whoever has the glove takes a tenth more", is_equal_approx(dared, plain * 1.1) and is_equal_approx(not_mine, plain), str([plain, dared, not_mine]))
	var reach := w.attack_reach(me, foe)
	w._fire(me, 3, foe.pos, null)
	var had := other.hp
	var s := Shot.new()
	s.src = me
	s.team = 0
	s.homing = foe
	s.dir = ahead
	s.damage = 100.0
	w._and_the_next(s)
	ok("his entrance: further, and on to the next one", is_equal_approx(w.attack_reach(me, foe), reach + 1.0) and other.hp < had, str([reach, had - other.hp]))
	w._fire(me, 1, me.pos + Vector2(0, 3), null)
	ok("nobody touches the trousers while he turns", w.t < me.paper and me.paper < w.t + 0.4 and me.atk_ready <= w.t, str(me.paper - w.t))
	w.dispose()

## Merveille: every third shot leaves a cap, she picks up her own, and the jar lid comes back to wherever she is.
func _caps() -> void:
	var w := World.new(7)
	var me := w.add_hero("merveille", 0)
	var foe := w.add_hero("gaetano", 1)
	w.next_wave = INF
	w.t = 100.0
	var spot := w.map.lane_point(1, 40.0)
	var ahead := (w.map.lane_point(1, 44.0) - spot).normalized()
	for i in 4:
		me.ranks[i] = 1
	foe.max_hp = 9999.0
	foe.hp = 9999.0
	me.pos = spot
	foe.pos = w.map.settle(spot + ahead * 5.0)
	for i in 6:
		w._attack_hit(me, foe, 10.0, false, 0.0)
	var lying := w.caps.size()
	var gold := me.gold
	me.pos = w.caps[0].pos
	w._collect(me)
	ok("every third shot leaves a cap, and she wants it back", lying == 2 and w.caps.size() < 2 and me.found >= 1 and me.gold > gold, str([lying, w.caps.size(), me.found]))
	me.pos = spot
	w._fire(me, 1, foe.pos, null)
	var had := foe.hp
	var blows := 0
	var n := 0
	while not w.shots.is_empty() and n < 400:
		w._update_shots()
		if n == 25:
			me.pos = w.map.settle(spot - ahead * 2.0)
		if foe.hp < had:
			blows += 1
			had = foe.hp
		w.t += World.DT
		n += 1
	ok("the jar lid hits on the way there and on the way back", blows == 2 and n < 200, str([blows, n]))
	w._fire(me, 3, me.pos, null)
	ok("carnival leaves five of them within reach", w.caps.filter(func(c: Cap) -> bool: return c.pos.distance_to(me.pos) < 4.5).size() >= 4, str(w.caps.size()))
	w.dispose()

## Tonton: on the beat the whole team plays along, his tune goes on after the first bar, and he hands back three seconds.
func _in_time() -> void:
	var w := World.new(7)
	var me := w.add_hero("tonton", 0)
	var pal := w.add_hero("mimi", 0)
	w.next_wave = INF
	w.t = 100.0
	for i in 4:
		me.ranks[i] = 1
		pal.ranks[i] = 1
	me.pos = w.map.lane_point(1, 40.0)
	pal.pos = w.map.settle(me.pos + Vector2(2.0, 0.0))
	me.mana = 999.0
	var fast := func() -> bool: return pal.effects.any(func(e: Unit.Effect) -> bool: return e.kind == Unit.Fx.ASPD)
	pal.max_hp = 2000.0
	pal.hp = 500.0
	w.cast(me, 1, pal.pos, pal)
	var first := pal.hp
	var before: bool = fast.call()
	for i in 120:                                    # four seconds
		w.step()
	var later := pal.hp
	pal.last_slot = 0
	pal.cd[0] = w.t + 5.0
	me.mana = 999.0
	w.cast(me, 2, pal.pos, pal)
	ok("the tune goes on for three seconds after the first bar", first > 550.0 and later > first + (first - 500.0) * 0.35, "%.0f, %.0f" % [first, later])
	ok("four seconds later is on the beat, straight away is not", fast.call() and not before and me.beats == 1, str([before, fast.call(), me.beats]))
	ok("from the top: three seconds sooner", absf(pal.cd[0] - w.t - 2.0) < 0.05, str(pal.cd[0] - w.t))
	w.dispose()

## Key 4: the one who works the alleys comes, or says why not. And a person who works them is waved over by the streets.
func _calls() -> void:
	var w := world()
	for team in 2: w.brains.append(TeamBrain.new(w, team, {}))
	var by: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.role == "steps" and h.team == 0)[0]
	var pro: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.role == "alleys" and h.team == 0)[0]
	var foe: Unit = w.heroes.filter(func(h: Unit) -> bool: return h.role == "steps" and h.team == 1)[0]
	var bot: Bot = w.brains[0].add_bot(pro, "master")
	while w.t < 70.0:
		w.step()
	for h in w.heroes:
		h.level = 6
		h.pos = w.map.fountain[h.team]
		w.recalc(h)
		h.hp = h.max_hp
	by.pos = w.map.lane_point(0, w.map.lane_len[0] * 0.5)
	pro.pos = w.camps[0].pos
	pro.hp = pro.max_hp * 0.3
	ok("whoever is hurt says so", w.brains[0].call_for(by).get("why", "") == "Not now, I am hurt." and bot.called.is_empty())
	pro.hp = pro.max_hp
	var r: Dictionary = w.brains[0].call_for(by)
	var far := pro.pos.distance_to(by.pos)
	ok("otherwise they say how long it takes", r.get("u") == pro and r.get("secs", 0.0) > 2.0, str(r.get("secs")))
	var there := -1.0
	var from := w.t
	while w.t < from + 25.0 and there < 0.0:
		w.step()
		if pro.pos.distance_to(by.pos) < 7.0:
			there = w.t - from
	ok("and are there about then", there > 0.0 and there < r.get("secs", 0.0) + 3.0, "%.1f s for %.0f m, said %.1f" % [there, far, r.get("secs", 0.0)])
	while w.t < from + r.get("secs", 0.0) + 12.0:
		w.step()
	ok("then back to work", bot.called.is_empty() and bot.mode != "called", bot.mode)
	# the other way round
	w.brains[0].bots.clear()
	pro.is_player = true
	var friend: Bot = w.brains[0].add_bot(by, "master")
	friend.set_job({"type": "lane", "lane": 0, "push": false})
	var got: Array = []
	for i in 90:
		by.pos = w.map.lane_point(0, 40.0)
		foe.pos = w.map.lane_point(0, 47.0)
		foe.hp = foe.max_hp * 0.35
		by.hp = by.max_hp
		pro.pos = w.map.lane_point(0, 40.0) + Vector2(0, 22)
		pro.last_combat = -99.0
		w.events.clear()
		w.step()
		got.append_array(w.events.filter(func(e: Dictionary) -> bool: return e.t == "invite"))
	ok("a person who works the alleys is waved over, once", got.size() == 1 and got[0].u == by and got[0].on == foe, str(got.size()))
