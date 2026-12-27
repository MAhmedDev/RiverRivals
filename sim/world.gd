class_name World extends RefCounted
## The complete game simulation. Has no dependency on rendering, so matches can run headless.
## Both the player and the bots act only through the cmd_* / cast / buy functions.

const DT := 1.0 / 30.0
const FIRST_WAVE := 20.0
const WAVE_EVERY := 30.0
static var minion_pace := 1.0   # damage minions deal to each other; lower leaves more time to finish them
const MAX_LEVEL := 18
const XP_RANGE := 15.0
const FOUNTAIN_R := 7.0
const TOWER_RANGE := 7.8
const RECALL_TIME := 7.0
const CAFE_TIME := 2.0
const CAFE_BODY := 0.85
const CAFE_BURN := 110.0
const CAFE_SIGHT := 11.0
const CAFE_CUPS := 3            # what an open bar keeps ready
const CAFE_BREW := 20.0         # seconds per cup
const PAID_PRICE := 15.0        # a coffee left for a stranger: what it costs, what the thanks are worth, how much better it is
const PAID_THANKS := 35.0
const PAID_BETTER := 1.6
const COFFEE_WAIT := 12.0       # nobody should drink them faster than this
const TRAFFIC_FIRST := 90.0
const TRAFFIC_EVERY := 50.0
const TRAFFIC_WARN := 3.0       # the horn comes this long before the scooters
const SCOOTER_PACE := 12.5
const SCOOTER_R := 0.75
const LOTTO_FIRST := 210.0
const LOTTO_EVERY := 150.0
const LOTTO_WARN := 12.0        # the crier is heard this long before the table is up
const LOTTO_STAYS := 45.0
const LOTTO_TIME := 2.5         # how long to stand there, with no rival near
const LOTTO_TABLE := Vector2(0, -2.1)      # where the table stands, from the middle of the ring
const LOTTO_BODY := 0.75
const LOTTO_R := 2.6
const LOTTO_NUMBERS := [22, 46, 52, 90]     # as in the dream book: the madman, the money, the mother, the fear
const LOTTO_GOLD := 75.0
const LOTTO_MAD := 30.0
const LOTTO_FEAR := 60.0
## Baskets: one comes down from a balcony on each half.
const BASKET_FIRST := 75.0
const BASKET_EVERY := 70.0
const BASKET_STAYS := 45.0
const BASKET_R := 1.9
const BASKET_GOLD := 30.0
const WATCH_FOR := 90.0          # so long the grandmother keeps an eye on her corner for whoever took her basket
const SHEET_WAIT := 0.6           # so long unseen behind the washing, then the first blow on a hero throws a sheet over them
const SHEET_LEAD := 1.5           # it still counts so long after coming out
const SHEET_FOR := 1.25           # under it they see a few steps and are slower
const SHEET_BARE := 40.0          # and the line hangs empty so long and hides nobody
const WATCH_SIGHT := 12.0
const WATCH_OVER := 4.0          # from up there she looks over pavement, stalls and the corner of a house, but not over a whole block
const WATCH_AGAIN := 10.0        # and calls the same one out again after so long out of her sight
## The man with the coat: every few minutes in one of the alleys, one thing cheaper than in the shop, and gone when it is sold.
const COAT_FIRST := 165.0
const COAT_EVERY := 160.0
const COAT_STAYS := 50.0
const COAT_R := 2.6
const COAT_OFF := 0.30
const COAT_TRICK := 0.25         # how often the parcel holds a brick
const COAT_FEE := 60.0           # and what he keeps of the money then
const ORDER_FIRST := 285.0       # halfway between two draws of the lottery
const ORDER_EVERY := 150.0
const ORDER_STAYS := 75.0        # as long as a hungry man can wait
const ORDER_R := 2.8
const KITCHEN_R := 11.0          # this close to your own Great Oven there is always a box ready
const ORDER_TIP := 110.0
const ORDER_SHARE := 30.0
const WELL_FIRST := 60.0         # the wells: down in one, up in the other, unseen; but there one hears it
const WELL_R := 1.3              # how near the lid to stand
const WELL_BOARD := 0.8          # and for how long,
const WELL_CALM := 2.5           # not within this long of a wound
const WELL_DOWN := 2.5           # the way below
const WELL_REST := 30.0          # until the pair can be used again, by anybody
const WELL_HAIL := 100           # `hail` from here on means a well, below it a boat
const TAXI_FIRST := 45.0         # the water taxis: one from the middle bridge to the top lane, one to the bottom lane
const TAXI_PACE := 10.0          # three times as fast as walking
const TAXI_R := 1.6              # how near the boat to stand
const TAXI_BOARD := 0.6          # and for how long, without being hurt
const TAXI_CALM := 1.0           # not within this long of a wound
const TAXI_REST := 3.0           # the boatman gets his breath back
const TAXI_BACK := 12.0          # with nobody aboard he goes back to the middle after this long
const SIREN_FIRST := 300.0
const SIREN_RESPAWN := 270.0
const MOUNTAIN_FIRST := 780.0
const MOUNTAIN_RESPAWN := 330.0
const MOUNTAIN_BUFF := 150.0
const CAMP_FIRST := 35.0
const CAMP_RESPAWN := 95.0
const GUEST := 0.55             # those who do not work the alleys get this much of what an animal is worth
const TOUGHER := 0.11           # an animal comes back this much stronger every time it has been beaten
const RICHER := 0.04            # and is worth this much more
const TOUGHEST := 10
## What each animal has stolen. Three of them make a pizza in the team's own oven; what is on it decides what it does.
const FOOD := {"gatto": "mozzarella", "gabbiano": "anchovies", "granchio": "clams"}
const BAG := 3
const FOOD_LIES := 25.0          # a dropped ingredient is good for this long
const FOOD_R := 1.4
const PIZZA_TIME := 100.0
const BAKING := 5.0             # from the third ingredient until it is on the table
const SLICE := {"mozzarella": 0.05, "anchovies": 0.05, "clams": 0.02}       # per ingredient on the pizza: health, damage, pace
const SLICE_HASTE := 6.0         # and what clams do for the wait between abilities
const TASTE := 0.5               # what one in the bag gives the one who carries it, compared with one on the pizza
## Whoever works the alleys takes a little of the last animal they beat along to the next street: how they arrive depends on where they come from.
const LENT := {"gatto": "Hard blow", "gabbiano": "Quick feet", "granchio": "Firm grip"}
const LENT_FOR := 45.0
const LENT_BLOW := [30.0, 9.0]   # and for each level: on top of the next attack on a hero
const LENT_PACE := 1.12          # until they hit a hero
const LENT_HOLD := 0.7           # the next attack on a hero holds them so long
## An eel in the canal that got away from the kitchen table. It hurts nobody and flees along the boats' way, in bursts, faster than anyone wades: somebody
## has to stand where it is going. The side that catches it is as slippery as it was.
const EEL_FIRST := 150.0
const EEL_AGAIN := 160.0
const EEL_PACE := 1.1
const EEL_FLEES := 4.3
const EEL_BURST := 1.5           # seconds it can keep that up
const EEL_BREATH := 3.2          # and then needs to get its breath back; hurt, it tires sooner
const SLIPPERY := 60.0
const SLIPPERY_PACE := 1.08      # in the water, where others are slowed
const BOUNTY := {"gatto": 92.0, "gabbiano": 80.0, "granchio": 86.0}
## Timing rules, the same for the player and the bots.
const EARLY := 0.30            # a key pressed this much too early still counts
const SWING_GRACE := 0.07      # an order this close to the end of a wind-up lets the blow land first
const BROKEN_SWING := 0.25     # share of the attack interval lost by breaking off a wind-up
const STEP_WINDOW := 0.20      # a move ordered this soon after a swing lands is a quickstep: a short burst of speed
const STEP_SPEED := 0.35
const STEP_TIME := 0.60
const CATCH := 0.40            # a shield that soaks a hero's hit this soon after it appears was timed perfectly
const TOWER_NAMES := ["corner oven", "piazza oven", "gate oven", "kitchen oven"]

var map: GameMap
var rng := RandomNumberGenerator.new()
var t := 0.0
var tick := 0
var winner := -1
var next_id := 1
var heroes: Array[Unit] = []
var minions: Array[Unit] = []
var structures: Array[Unit] = []
var monsters: Array[Unit] = []
var shots: Array[Shot] = []
var zones: Array[Zone] = []
var doors: Array[Door] = []
var caps: Array[Cap] = []        # Merveille's, in the street
var threats: Array[Threat] = []  # what the animals are about to do
var cores: Array[Unit] = [null, null]
var by_id: Dictionary = {}
var lane_minions: Array = [[[], []], [[], []], [[], []]]   # [lane][team]
var next_wave := FIRST_WAVE
var wave_no := 0
var camps: Array[Dictionary] = []
var eel := {"unit": null, "at": INF, "line": 0, "way": 1.0, "burst": -1.0, "rest": -1.0, "caught": 0, "since": 0.0}
var slippery: Array[float] = [-1.0, -1.0]      # until when, for each side
var cafes: Array[Dictionary] = []
var table: Unit                  # the lottery table while it is up, one of the bars below
var bars: Array[Unit] = []       # the same as bodies: nobody owns, sees or hits them, people only walk round them
var scooters: Array[Dictionary] = []      # {id, side, s: how far along, pos, dir, hit: ids already bumped}
var traffic_at := TRAFFIC_FIRST
var horned := false
var lotto := {"at": LOTTO_FIRST, "lane": -1, "n": 0, "open": false, "by": -1, "progress": 0.0}   # lane and n are known once the crier calls
var bare := {}                     # hiding place -> until when its line is empty
var watch: Array = []             # one for each balcony, pair * 2 + side: {"pos", "team": -1 for nobody, "until", "told": {hero id: when last seen}}
var baskets := {"at": BASKET_FIRST, "pair": -1, "left": [false, false], "until": 0.0}     # one on each half; left: still hanging there
var coat := {"at": COAT_FIRST, "spot": -1, "east": false, "until": 0.0, "item": "", "trick": false, "met": false}      # spot: -1 while he is not there; trick is not known to anybody
var order := {"at": ORDER_FIRST, "spot": -1, "until": 0.0}     # spot is known while somebody waits for a pizza
var wells: Array = []             # {"ends", "who", "at", "to", "until", "out", "ready", "board", "next"}
var taxis: Array = []             # {"line", "s": metres from end 0, "end": 0 or 1, -1 under way, "to", "rider", "ready", "board", "caller"}
var mad_until := [-1.0, -1.0]      # by team: quick hands and feet
var fear_until := [-1.0, -1.0]     # by team: its kitchen hands are too frightened to hit properly
var siren_stacks := [0, 0]
var food: Array[Dictionary] = []                  # lying in the street: {kind, pos, until}
var kitchens := [{"in": [], "on": [], "until": -1.0, "done": -1.0}, {"in": [], "on": [], "until": -1.0, "done": -1.0}]      # by the oven, on the pizza, eaten up at, out of the oven at
var mountain_until := [-1.0, -1.0]
var team_kills := [0, 0]
var towers_down := [0, 0]      # towers lost by each team
var gate_open := [[false, false, false], [false, false, false]]
var first_blood := false
var brains: Array = []
var yard: Yard = null          # practice, see there
## Things that happened this step, for effects, sound and the kill feed. Consumer clears it.
var events: Array[Dictionary] = []
var record_events := true

var luck := RandomNumberGenerator.new()      # for toppings alone, so that choosing one changes nothing else

func _init(seed_value: int = 1, shared_map: GameMap = null) -> void:
	rng.seed = seed_value
	luck.seed = hash([seed_value, "toppings"])
	map = shared_map if shared_map else GameMap.new()
	_build_structures()
	for i in 6:
		for side in 2:
			var p: Vector2 = map.camps_west[i]
			camps.append({"pos": p if side == 0 else GameMap.mirror(p), "type": ["gatto", "gabbiano", "granchio"][i % 3], "at": CAMP_FIRST, "side": side, "unit": null, "idx": i, "beaten": 0})
	camps.append({"pos": map.siren_pit, "type": "siren", "at": SIREN_FIRST, "side": 2, "unit": null, "idx": 6, "beaten": 0})
	camps.append({"pos": map.mountain_pit, "type": "mountain", "at": MOUNTAIN_FIRST, "side": 2, "unit": null, "idx": 7, "beaten": 0})
	if Towns.DB[map.town].get("eel", false):
		eel.at = EEL_FIRST
	for p: Vector2 in map.cafes:
		cafes.append({"pos": p, "team": -1, "until": 0.0, "progress": 0.0, "by": -1, "cups": 0, "brewed": 0.0, "paid": -1})
		bars.append(_body(p, CAFE_BODY))
	for pair in map.basket_houses.size():
		for side in 2:
			watch.append({"pos": basket_spot(pair, side), "team": -1, "until": 0.0, "told": {}})
	for p: Vector2 in Towns.DB[map.town].get("flocks", []):
		for side in 2:
			flocks.append({"pos": map.settle(p if side == 0 else GameMap.mirror(p)), "away": false, "up": -99.0, "team": -1, "told": [false, false], "from": Vector2.RIGHT})
	for pair: Array in map.wells:
		wells.append({"ends": [map.settle(pair[0]), map.settle(pair[1])], "who": null, "at": 0, "to": 0, "until": 0.0, "out": -9.0, "ready": WELL_FIRST, "board": 0.0, "next": null})
	for line in map.taxi_ways.size():
		taxis.append({"line": line, "s": 0.0, "end": 0, "to": 0, "rider": null, "ready": TAXI_FIRST, "board": 0.0, "since": 0.0})

## A short match: money and experience come faster, heroes are back sooner, the ovens are weaker and everything turns up earlier.
## Call it before the first step.
const QUICK_GAIN := 1.6
var quick := false
var gain := 1.0

func hurry() -> void:
	quick = true
	gain = QUICK_GAIN
	for s in structures:
		s.max_hp = roundf(s.max_hp * 0.62)
		s.hp = s.max_hp
	for c in camps:
		if c.type in ["siren", "mountain"]:
			c.at *= 0.55
	eel.at *= 0.6
	lotto.at = 120.0
	order.at = 172.0
	baskets.at = 45.0
	coat.at = 100.0

func dispose() -> void:
	for l: Array in [heroes, minions, structures, monsters]:
		for u: Unit in l:
			u.clear_refs()
	for b: Object in brains:
		b.dispose()
	brains.clear()
	if yard:
		yard.dispose()
		yard = null
	shots.clear()
	_fresh.clear()
	shoved.clear()
	zones.clear()
	doors.clear()
	caps.clear()
	threats.clear()
	camps.clear()
	by_id.clear()

func emit(e: Dictionary) -> void:
	if record_events:
		events.append(e)

# ---------------------------------------------------------------- setup

## Something to walk round that is nobody's: as firm as an oven, but never seen, aimed at or hit.
func _body(p: Vector2, r: float) -> Unit:
	var b := Unit.new()
	b.kind = Unit.Kind.TOWER
	b.team = 2
	b.pos = p
	b.radius = r
	return b

func _new_unit(kind: int, team: int, pos: Vector2) -> Unit:
	var u := Unit.new()
	u.id = next_id
	next_id += 1
	u.kind = kind as Unit.Kind
	u.team = team
	u.pos = pos
	u.prev = pos
	u.goal = pos
	by_id[u.id] = u
	return u

func _build_structures() -> void:
	var town: Dictionary = Towns.DB[map.town]
	for team in 2:
		for lane in 3:
			var length := map.lane_len[lane]
			var fr: Array = town.towers[lane]
			for tier in 3:
				var s: float = length * fr[tier]
				var a := map.lane_point(lane, s)
				var b := map.lane_point(lane, s + 0.5)
				var side: Vector2 = (b - a).normalized().orthogonal() * 3.0 * float(town.tower_side[lane])
				var p := a + side
				if team == 1:
					p = GameMap.mirror(p)
				_add_tower(team, lane, tier, p)
		for q: Vector2 in town.gates:
			_add_tower(team, -1, 3, q if team == 0 else GameMap.mirror(q))
		var core := _new_unit(Unit.Kind.CORE, team, map.core[team])
		core.max_hp = 5200
		core.hp = core.max_hp
		core.hreg = 6
		core.armor = 30
		core.mr = 30
		core.radius = 2.0
		core.key = "core"
		core.sight = 12
		core.name = Game.CORE
		structures.append(core)
		cores[team] = core
	_refresh_danger()

func _add_tower(team: int, lane: int, tier: int, p: Vector2) -> void:
	var u := _new_unit(Unit.Kind.TOWER, team, map.clamp_walk(p))
	u.lane = lane
	u.tier = tier
	u.key = "tower"
	u.name = TOWER_NAMES[tier]
	u.max_hp = [3000.0, 3300.0, 3500.0, 3000.0][tier]
	u.hp = u.max_hp
	u.ad = [165.0, 185.0, 205.0, 205.0][tier]
	u.armor = 45
	u.mr = 45
	u.aspd = 0.83
	u.aspd_now = u.aspd
	u.atk_range = TOWER_RANGE - 0.5
	u.radius = 1.1
	u.sight = 12.5
	u.bounty = [130.0, 150.0, 170.0, 120.0][tier]
	structures.append(u)

func _refresh_danger() -> void:
	for team in 2:
		var list: Array = []
		for s in structures:
			if s.alive and s.team != team and s.kind == Unit.Kind.TOWER:
				list.append([s.pos, TOWER_RANGE + 1.0])
		list.append([map.fountain[1 - team], FOUNTAIN_R + 3.0])
		map.set_danger(team, list)

func add_hero(key: String, team: int, player := false) -> Unit:
	var u := _new_unit(Unit.Kind.HERO, team, map.fountain[team])
	var d: Dictionary = Heroes.DB[key]
	u.key = key
	u.name = d.name
	u.role = d.role
	u.atk_range = d.range
	u.is_player = player
	u.gold = 550
	u.radius = 0.55
	u.sight = 12.5
	u.items = []
	var n := 0
	for h in heroes:
		if h.team == team:
			n += 1
	u.pos = map.clamp_walk(map.fountain[team] + Vector2(1.5, 0).rotated(n * TAU / 5.0))
	u.prev = u.pos
	u.facing = Vector2.RIGHT if team == 0 else Vector2.LEFT
	recalc(u)
	u.hp = u.max_hp
	u.mana = u.max_mana
	heroes.append(u)
	return u

func recalc(u: Unit) -> void:
	var d: Dictionary = Heroes.DB[u.key]
	var l := u.level - 1
	var old_hp := u.max_hp
	var old_mana := u.max_mana
	var st := {"ad": 0.0, "ap": 0.0, "hp": 0.0, "mana": 0.0, "armor": 0.0, "mr": 0.0, "aspd": 0.0, "ms": 0.0, "crit": 0.0, "ls": 0.0, "haste": 0.0, "apen": 0.0, "mpen": 0.0, "hreg": 0.0, "mreg": 0.0}
	u.uniques = []
	var best_boots := 0.0
	for it in u.items:
		var item: Dictionary = Items.DB[it]
		for k: String in item.stats:
			if k == "ms" and it.begins_with("boots"):
				best_boots = maxf(best_boots, item.stats[k])
			else:
				st[k] += item.stats[k]
		if item.has("unique") and not u.uniques.has(item.unique):
			u.uniques.append(item.unique)
	var stacks: int = siren_stacks[u.team]
	var power := 1.0 + 0.05 * stacks + (0.15 if t < mountain_until[u.team] else 0.0)
	var bite := {}
	for k: String in SLICE:
		bite[k] = u.bag.count(k) * TASTE + (kitchens[u.team].on.count(k) if t < kitchens[u.team].until else 0)
	power += SLICE.anchovies * bite.anchovies
	u.max_hp = (d.hp[0] + d.hp[1] * l + st.hp) * (1.0 + 0.03 * stacks + SLICE.mozzarella * bite.mozzarella)
	u.max_mana = d.mana[0] + d.mana[1] * l + st.mana
	u.ad = (d.ad[0] + d.ad[1] * l + st.ad) * power
	u.ap = st.ap * power * (1.2 if u.has_unique("amp") else 1.0)
	u.armor = d.armor[0] + d.armor[1] * l + st.armor
	u.mr = d.mr[0] + d.mr[1] * l + st.mr
	u.aspd = minf(2.5, d.aspd[0] * (1.0 + d.aspd[1] * l + st.aspd))
	u.ms = (d.ms + st.ms + best_boots) * (1.0 + SLICE.clams * bite.clams)
	u.crit = minf(1.0, st.crit)
	u.lifesteal = st.ls
	u.haste = st.haste + SLICE_HASTE * bite.clams
	u.apen = st.apen
	u.mpen = st.mpen
	u.hreg = d.hreg * (1.0 + 0.09 * l) + st.hreg
	u.mreg = d.mreg * (1.0 + 0.06 * l) + st.mreg
	if u.max_hp > old_hp and u.alive:
		u.hp += u.max_hp - old_hp
	if u.max_mana > old_mana and u.alive:
		u.mana += u.max_mana - old_mana
	u.hp = minf(u.hp, u.max_hp)
	u.mana = minf(u.mana, u.max_mana)

# ---------------------------------------------------------------- queries

func sees(team: int, u: Unit) -> bool:
	return u.team == team or (u.inside == null and (u.vis_mask >> team) & 1 == 1)

func hostile(a: Unit, b: Unit) -> bool:
	return a.team != b.team

func can_target(u: Unit, v: Unit) -> bool:
	return v != null and v.alive and v.team != u.team and (u.team == 2 or sees(u.team, v)) and t >= v.paper and not protected(v) and not (t < u.dim_until and u.pos.distance_to(v.pos) > DIM + v.radius)

const DIM := 3.6                  # how far whoever Shapi has left in the dark can see

## Towers fall outside-in: an inner structure is immune until the one before it is gone.
func protected(s: Unit) -> bool:
	if s.kind == Unit.Kind.TOWER:
		if s.tier == 0:
			return false
		if s.tier == 3:
			return not (gate_open[s.team][0] or gate_open[s.team][1] or gate_open[s.team][2])
		for o in structures:
			if o.alive and o.team == s.team and o.lane == s.lane and o.tier == s.tier - 1 and o.kind == Unit.Kind.TOWER:
				return true
		return false
	if s.kind == Unit.Kind.CORE:
		for o in structures:
			if o.alive and o.team == s.team and o.tier == 3 and o.kind == Unit.Kind.TOWER:
				return true
	return false

func attack_reach(u: Unit, v: Unit) -> float:
	return u.atk_range + (GRAND if t < u.grand else 0.0) + u.radius + v.radius - 0.5

func in_fountain(u: Unit) -> bool:
	return u.pos.distance_to(map.fountain[u.team]) < FOUNTAIN_R

func lane_front_tower(team: int, lane: int) -> Unit:
	for tier in 3:
		for s in structures:
			if s.alive and s.team == team and s.lane == lane and s.tier == tier and s.kind == Unit.Kind.TOWER:
				return s
	return null

func next_structure(team: int, lane: int) -> Unit:
	var s := lane_front_tower(team, lane)
	if s:
		return s
	var best: Unit = null
	for o in structures:
		if o.alive and o.team == team and o.tier == 3 and o.kind == Unit.Kind.TOWER:
			if best == null or o.hp < best.hp:
				best = o
	return best if best else cores[team]

func enemies_of(team: int, pos: Vector2, r: float, visible_only := true) -> Array[Unit]:
	var out: Array[Unit] = []
	for h in heroes:
		if h.alive and h.team != team and h.pos.distance_to(pos) < r and (not visible_only or sees(team, h)):
			out.append(h)
	return out

func allies_of(team: int, pos: Vector2, r: float) -> Array[Unit]:
	var out: Array[Unit] = []
	for h in heroes:
		if h.alive and h.team == team and h.pos.distance_to(pos) < r:
			out.append(h)
	return out

func xp_needed(level: int) -> float:
	return 180.0 + 100.0 * level

# ---------------------------------------------------------------- commands

func can_act(u: Unit) -> bool:
	return u.alive and not u.stunned(t) and not u.casting() and u.dash_left <= 0.0 and u.inside == null

func cmd_move(u: Unit, p: Vector2, avoid := false) -> void:
	if not u.alive:
		return
	u.hail = -1
	u.recall_end = -1.0
	u.order = Unit.Order.MOVE
	u.order_at = t
	u.target = null
	if not _swing_lands(u):
		_cancel_windup(u)
		_quickstep(u)
	_path_to(u, p, avoid)

func cmd_attack(u: Unit, v: Unit) -> void:
	if not u.alive or not can_target(u, v):
		return
	if u.order == Unit.Order.ATTACK and u.target == v:
		return
	u.hail = -1
	u.recall_end = -1.0
	if u.windup_target != v and not _swing_lands(u):
		_cancel_windup(u)
	u.order = Unit.Order.ATTACK
	u.order_at = t
	u.target = v
	u.repath_at = 0.0

## Walk to a water taxi and get in. If it is at the other end, the boatman comes over.
func cmd_board(u: Unit, line: int) -> void:
	var c := map.taxi_ways[line]
	cmd_move(u, map.taxi_stop(line, 0 if u.pos.distance_to(c.sample_baked(0.0)) < u.pos.distance_to(c.sample_baked(c.get_baked_length())) else 1))
	u.hail = line

## Walk to the nearer well of a pair and climb down.
func cmd_well(u: Unit, i: int) -> void:
	var e: Array = wells[i].ends
	cmd_move(u, e[0] if u.pos.distance_to(e[0]) < u.pos.distance_to(e[1]) else e[1])
	u.hail = WELL_HAIL + i

func cmd_attack_move(u: Unit, p: Vector2) -> void:
	if not u.alive:
		return
	u.hail = -1
	u.recall_end = -1.0
	u.order = Unit.Order.AMOVE
	u.order_at = t
	u.target = null
	_path_to(u, p, false)

func cmd_stop(u: Unit) -> void:
	u.hail = -1
	if u.boat >= 0:
		_leave_taxi(taxis[u.boat], true)      # over the side
	if u.inside != null and u.inside != u and u.is_player:
		_let_out(u)                           # nobody is kept in there against their will
	u.recall_end = -1.0
	u.next_slot = -1
	u.order = Unit.Order.IDLE
	u.target = null
	u.path.clear()
	_cancel_windup(u)

func cmd_recall(u: Unit) -> void:
	if not can_act(u) or u.recall_end > 0.0 or u.boat >= 0:
		return
	cmd_stop(u)
	u.recall_end = t + RECALL_TIME
	emit({"t": "recall", "u": u})

func rank_up(u: Unit, slot: int) -> bool:
	if not u.can_rank(slot):
		return false
	u.ranks[slot] += 1
	u.points -= 1
	return true

## Puts one of the three toppings on offer on its ability.
func top(u: Unit, i: int) -> bool:
	if u.picks <= 0 or i < 0 or i >= u.offered.size():
		return false
	var id: String = u.offered[i][0]
	var slot: int = u.offered[i][1]
	u.toppings[slot].append(id)
	u.topped[slot] = Toppings.change(Heroes.ability(u.key, slot), u.toppings[slot])
	u.picks -= 1
	u.offered = Toppings.offers(u, luck) if u.picks > 0 else []
	emit({"t": "topping", "u": u, "id": id, "slot": slot})
	return true

## What toppings do when the ability is used, whether it hits or not.
func _top_cast(u: Unit, slot: int) -> void:
	for id: String in u.toppings[slot]:
		match id:
			"oil": add_effect(u, Unit.Fx.HASTE, 1.5, 0.25, u)
			"crust": add_effect(u, Unit.Fx.SHIELD, 2.5, 20.0 + 6.0 * u.level + 0.05 * u.max_hp, u)

## And what they do to whoever it hits.
func _top_hit(u: Unit, slot: int, v: Unit, dealt: float) -> void:
	for id: String in u.toppings[slot]:
		if id == "anchovy":
			heal(u, u, dealt * (0.20 if v.kind == Unit.Kind.HERO else 0.08), true)
		if v.kind != Unit.Kind.HERO or not v.alive:
			continue
		match id:
			"chilli": add_effect(v, Unit.Fx.DOT, 3.0, (12.0 + 5.0 * u.level + 0.12 * (u.ad + u.ap)) / 3.0, u, id)
			"mozzarella": add_effect(v, Unit.Fx.SLOW, 1.2, 0.25, u)
			"garlic": v.jinx_until = maxf(v.jinx_until, t + 3.0)

func can_shop(u: Unit) -> bool:
	return not u.alive or in_fountain(u) or yard != null

func buy(u: Unit, id: String) -> bool:
	return can_shop(u) and _take(u, id, Items.price(id, u.items))

func _take(u: Unit, id: String, price: float) -> bool:
	if u.gold < price:
		return false
	var kept := u.items.duplicate()
	for c: String in Items.uses(id, u.items):
		kept.erase(c)
	if kept.size() >= 6:
		return false
	kept.append(id)
	u.items = kept
	u.gold -= price
	recalc(u)
	emit({"t": "buy", "u": u, "item": id})
	return true

func sell(u: Unit, index: int) -> bool:
	if not can_shop(u) or index < 0 or index >= u.items.size():
		return false
	u.gold += floorf(Items.DB[u.items[index]].cost * 0.7)
	u.items.remove_at(index)
	recalc(u)
	return true

## Casts now if possible. If the key came slightly early (still casting, dashing, stunned, swinging
## or on cooldown for a moment), remembers it and casts at the first chance.
func cmd_cast(u: Unit, slot: int, aim: Vector2, tgt: Unit = null) -> bool:
	if cast(u, slot, aim, tgt):
		u.next_slot = -1
		return true
	if not u.alive or u.rank(slot) == 0 or u.mana < u.mana_cost(slot):
		return false
	var busy := 0.0
	if u.casting():
		busy = u.cast_end - t
	if u.dash_left > 0.0:
		busy = maxf(busy, u.dash_left / float(u.ability(u.dash_slot).speed))
	var wait := maxf(u.cd[slot], u.stun_until) - t
	if u.ability(slot).kind in ["dash", "blink"]:
		wait = maxf(wait, u.root_until - t)
	if wait > EARLY + busy:
		return false
	u.next_slot = slot
	u.next_aim = aim
	u.next_target = tgt
	u.next_until = t + EARLY + busy + DT
	return true

func _run_buffer(u: Unit) -> void:
	if u.next_slot < 0:
		return
	if u.windup_target != null:
		u.next_until = maxf(u.next_until, u.windup_end + DT * 2.0)   # the swing under way lands first
	elif t > u.next_until or cast(u, u.next_slot, u.next_aim, u.next_target):
		u.next_slot = -1

## Most abilities need the hero to be free. A wind-up may start during a dash, so that it is over sooner
## after landing. Abilities marked "anytime" work in the middle of another cast and carry it along.
func _can_start(u: Unit, a: Dictionary) -> bool:
	if can_act(u):
		return true
	if not u.alive or u.stunned(t) or u.inside != null:
		return false
	if a.get("anytime", false):
		return u.dash_left <= 0.0
	return u.dash_left > 0.0 and not u.casting() and a.kind != "dash"

func cast(u: Unit, slot: int, aim: Vector2, tgt: Unit = null) -> bool:
	if not u.ready(slot, t):
		return false
	var a := u.ability(slot)
	var kind: String = a.kind
	var ct: float = a.get("cast", 0.0)
	var breaks: bool = ct > 0.0 or a.has("reset") or not kind in ["buff", "ally", "mend", "smite"]   # instant blessings do not interrupt a swing
	if not _can_start(u, a) or (breaks and _swing_lands(u)):
		return false
	if (kind == "dash" or kind == "blink") and u.rooted(t):
		return false
	if kind == "ally":
		if tgt == null or not tgt.alive or tgt.team != u.team or tgt.pos.distance_to(u.pos) > a.range + 0.5:
			tgt = _pick_ally(u, aim, a.range)
		if a.has("carry"):
			tgt = _passenger(u, aim, tgt, a.range)
			if tgt == null:
				return false
	if kind == "smite":
		tgt = smite_target(u, aim, tgt)
		if tgt == null:
			return false
		aim = tgt.pos
	u.recall_end = -1.0
	if breaks:
		_cancel_windup(u)
		u.paper = -1.0
	u.mana -= u.mana_cost(slot)
	if slot < 4 and u.passive() == "wet":
		u.soaked[slot] = u.wet
		_drip(u)
	var cool: float = Heroes.val(a.cd, u.rank(slot))
	if slot < 4:
		cool *= 100.0 / (100.0 + u.haste)
	u.cd[slot] = t + cool
	u.cd_max[slot] = cool
	if aim.distance_to(u.pos) > 0.05:
		u.facing = (aim - u.pos).normalized()
	if slot < 4 and u.passive() == "spellblade":
		u.spellblade = true
		u.atk_ready = minf(u.atk_ready, t)
	emit({"t": "cast", "u": u, "slot": slot, "aim": aim, "target": tgt})
	if slot < 4:
		if not a.has("again"):
			u.last_slot = slot
		if u.passive() == "beat":
			_beat(u)
	if slot < 4 and u.passive() == "outfit":
		_dressed(u, slot)
	if slot < 4:
		_top_cast(u, slot)
	if slot == 3:
		if u.has_unique("toast"):
			u.mana = minf(u.max_mana, u.mana + u.max_mana * 0.20)
			heal(u, u, u.max_hp * 0.08, false)
		if u.has_unique("march"):
			for h in allies_of(u.team, u.pos, 9.0):
				add_effect(h, Unit.Fx.HASTE, 4.0, 0.15, u)
				add_effect(h, Unit.Fx.ASPD, 4.0, 0.20, u)
	for b: Object in brains:
		if b.team != u.team and sees(b.team, u):
			b.note_cast(u, slot)
	if ct <= 0.0:
		_fire(u, slot, aim, tgt)
	else:
		u.cast_dash = u.dash_left > 0.0
		u.cast_slot = slot
		u.cast_end = t + ct
		u.cast_aim = aim
		u.cast_target = tgt
	return true

## Whom the slipper would hit: the one pointed at, or else the biggest near the pointer. Never a hero, never an oven.
func smite_target(u: Unit, aim: Vector2, want: Unit = null) -> Unit:
	var a: Dictionary = Heroes.SLIPPER
	var best: Unit = null
	var bs := 0.0
	for l: Array in [monsters, minions]:
		for v: Unit in l:
			if not v.alive or v.team == u.team or v.pos.distance_to(u.pos) > a.range + v.radius or not sees(u.team, v):
				continue
			var s := v.max_hp / (1.0 + v.pos.distance_to(aim)) if v != want else INF
			if s > bs:
				bs = s
				best = v
	return best

## Whom a mouth would take: the friend pointed at, or else the one nearest to the pointer. Never himself, and only one at a time.
func _passenger(u: Unit, aim: Vector2, want: Unit, r: float) -> Unit:
	if u.holds != null or u.inside != null:
		return null
	var best: Unit = null
	for h in allies_of(u.team, u.pos, r + 0.5):
		if h == u or h.inside != null or h.holds != null:
			continue
		if h == want:
			return h
		if best == null or h.pos.distance_to(aim) < best.pos.distance_to(aim):
			best = h
	return best

func _swallow(u: Unit, v: Unit, slot: int) -> void:
	if v.boat >= 0:
		_leave_taxi(taxis[v.boat], true)
	_cancel_windup(v, false)
	v.cast_slot = -1
	v.cast_target = null
	v.next_slot = -1
	v.dash_left = 0.0
	v.recall_end = -1.0
	v.hail = -1
	v.push_until = -1.0
	shoved.erase(v)
	v.inside = u
	v.inside_until = t + float(u.ability(slot).carry)
	v.inside_slot = slot
	u.holds = v
	emit({"t": "swallow", "u": u, "v": v})

## Out again, in front of him, with the shield that was promised.
func _let_out(v: Unit) -> void:
	var u := v.inside
	v.inside = null
	if u == v:                                # down from the branch, or up from the well
		v.below = false
		v.pos = v.drop_to
		v.prev = v.pos
		v.path.clear()
		if v.order in [Unit.Order.MOVE, Unit.Order.AMOVE] and v.goal.distance_to(v.pos) > 0.5:
			_path_to(v, v.goal, false)
		return
	u.holds = null
	if not v.alive:
		return
	v.pos = map.settle(u.pos + u.facing * (u.radius + v.radius + 0.25))
	v.prev = v.pos
	v.path.clear()
	if v.order in [Unit.Order.MOVE, Unit.Order.AMOVE] and v.goal.distance_to(v.pos) > 0.5:
		_path_to(v, v.goal, false)          # an order given in there is carried out now
	var a := u.ability(v.inside_slot)
	add_effect(v, Unit.Fx.SHIELD, a.dur, _ability_power(u, v.inside_slot, "shield") * (1.2 if u.has_unique("healpower") else 1.0), u)
	emit({"t": "spat", "u": u, "v": v})

## Up into the branches and down again somewhere else: until then nobody sees him, nothing reaches him, and he can do nothing.
func _climb(u: Unit, to: Vector2, dur: float) -> void:
	u.drop_from = u.pos
	u.drop_to = to
	u.drop_since = t
	u.inside = u
	u.inside_until = t + dur
	u.push = Vector2.ZERO
	shoved.erase(u)
	emit({"t": "climb", "u": u, "to": to})

func _update_mouths() -> void:
	for v in heroes:
		if v.inside == v:                     # through the treetops, from one branch to the other
			v.prev = v.pos
			v.pos = v.drop_from.lerp(v.drop_to, smoothstep(0.22, 0.70, (t - v.drop_since) / (v.inside_until - v.drop_since)))
			if t >= v.inside_until:           # the same instant his blow lands (_update_zones comes first)
				_let_out(v)
		elif v.inside != null:
			v.pos = v.inside.pos
			v.prev = v.inside.prev
			if t >= v.inside_until or not v.inside.alive or not v.alive:
				_let_out(v)

func _pick_ally(u: Unit, aim: Vector2, r: float) -> Unit:
	var best := u
	var bd := 2.5
	for h in heroes:
		if h.alive and h.team == u.team and h != u and h.pos.distance_to(u.pos) <= r + 0.5:
			var d := h.pos.distance_to(aim)
			if d < bd:
				bd = d
				best = h
	return best

# ---------------------------------------------------------------- main step

func step() -> void:
	if winner >= 0:
		return
	tick += 1
	t += DT
	if t >= next_wave:
		_spawn_wave()
		next_wave += WAVE_EVERY
	_update_camps()
	if tick % 6 == 0:
		_update_vision(0)
	elif tick % 6 == 3:
		_update_vision(1)
		for h in heroes:
			if h.role == "alleys" and h.alive and _off_the_street(h.pos):
				h.alley_t = t
	if tick % 3 == 0:
		_update_cafes(DT * 3.0)
		_update_lotto(DT * 3.0)
		_update_order()
		_update_baskets()
		_update_watch()
		_update_flocks()
		_update_eel()
		_update_food()
		_update_coat()
	for team in 2:
		if mountain_until[team] > 0.0 and t >= mountain_until[team]:      # the strength it lent goes away again
			mountain_until[team] = -1.0
			for h in heroes:
				if h.team == team:
					recalc(h)
	for b: Object in brains:
		b.think()
	if yard:
		yard.think()
	for h in heroes:
		_update_hero(h)
	for m in minions:
		if m.like != null:
			_update_likeness(m)
		elif m.alive:
			_update_minion(m)
	for m in monsters:
		if m.alive:
			_update_monster(m)
	if not threats.is_empty():
		_update_threats()
	for s in structures:
		if s.alive:
			_update_structure(s)
	_update_shots()
	_update_zones()
	_update_traffic()
	_update_taxis()
	_update_wells()
	_update_mouths()
	if not shoved.is_empty():
		_step_shoves()
	if not puddles.is_empty() and t >= puddles[0].until:
		puddles = puddles.filter(func(d: Dictionary) -> bool: return t < d.until)
	_separate()
	if tick % 15 == 0:
		_sweep()
		if not prints.is_empty() and t - prints[0].born > PRINT_DRY:
			prints = prints.filter(func(p: Dictionary) -> bool: return t - p.born < PRINT_DRY)

func _sweep() -> void:
	minions = minions.filter(func(m: Unit) -> bool: return m.alive)
	monsters = monsters.filter(func(m: Unit) -> bool: return m.alive)
	for l in 3:
		for team in 2:
			lane_minions[l][team] = lane_minions[l][team].filter(func(m: Unit) -> bool: return m.alive)

func _status(u: Unit) -> void:
	# Movement tracking for prediction
	u.vel = (u.pos - u.prev) / DT
	u.prev = u.pos
	var slow := 0.0
	var haste := 0.0
	var asp := 0.0
	if not u.effects.is_empty():
		var sh := 0.0
		var i := u.effects.size() - 1
		while i >= 0:
			var e := u.effects[i]
			if t >= e.until:
				u.effects.remove_at(i)
			else:
				match e.kind:
					Unit.Fx.SLOW: slow = maxf(slow, e.amount)
					Unit.Fx.HASTE: haste = maxf(haste, e.amount)
					Unit.Fx.ASPD: asp += e.amount
					Unit.Fx.SHIELD: sh += e.amount
					Unit.Fx.DOT:
						if tick % 15 == 0:
							damage(e.src, u, e.amount * 0.5, "magic", {"dot": true})
							if not u.alive:
								return
			i -= 1
		u.shield = sh
	else:
		u.shield = 0.0
	if t < u.tempo_until:
		asp += 0.04 * u.tempo
	if t < u.found_until:
		asp += 0.05 * u.found
	var calm := u.kind == Unit.Kind.HERO and u.passive() == "unhurried"
	if calm:
		slow = 0.0                            # he had not noticed
		if (u.vis_mask >> (1 - u.team)) & 1 == 0:
			haste += UNSEEN
	if u.kind == Unit.Kind.HERO and u.passive() == "revs" and u.alive and t >= u.push_until:
		u.revs = minf(1.0, u.revs + minf(u.pos.distance_to(u.warm_at), 1.0) / REVS)
		u.warm_at = u.pos
	if not caps.is_empty() and u.kind == Unit.Kind.HERO and u.passive() == "collector" and u.like == null:
		_collect(u)
	if u.kind == Unit.Kind.HERO and u.passive() == "wet":
		u.wet = _is_wet(u)
	if u.kind == Unit.Kind.HERO and u.passive() == "rumour":
		_rumour(u)
	if u.kind == Unit.Kind.HERO and u.alive:
		_leave_prints(u)
		_lurk(u)
	u.ms_now = u.ms * (1.0 + haste) * (1.0 - slow)
	if u.kind == Unit.Kind.HERO and map.wading(u.pos) and (not calm or _ferried(u)):
		u.ms_now *= 1.15 if _ferried(u) else (SLIPPERY_PACE if t < slippery[u.team] else GameMap.WADE)
	if t < u.lent_until and u.lent == "gabbiano":
		u.ms_now *= LENT_PACE
	if u.kind == Unit.Kind.HERO and not u.uniques.is_empty():
		if u.has_unique("doorstep") and t - u.last_combat > 5.0:
			u.ms_now *= 1.10
		if tick % 15 == 0 and u.has_unique("round"):
			for h in allies_of(u.team, u.pos, 8.0):
				if h != u:
					add_effect(h, Unit.Fx.HASTE, 0.6, 0.06, u)
	u.aspd_now = minf(2.5, u.aspd * (1.0 + asp))
	u.dmg_rate *= 0.965
	if tick % 15 == 0:
		if u.hp < u.max_hp and u.hreg > 0.0:
			u.hp = minf(u.max_hp, u.hp + u.hreg * 0.5)
		if u.mana < u.max_mana:
			u.mana = minf(u.max_mana, u.mana + mana_back(u) * 0.5)

## The sun is down from here on (view/scenery.gd dims the light round the same time; on the last night of the year main.gd sets it to 0).
var sunset := 700.0
## Animals keep hours: those of the orange floor doze in the sun, those of the blue one sleep once it is down. Whoever finds one asleep has the first blow free.
const NAPS := {"gatto": false, "gabbiano": true}      # true: at night
const NAP_BLOW := 0.12             # of its health, on top of that blow
const NAP_AFTER := 5.0             # seconds without harm until it lies down again

func naps(key: String) -> bool:
	return NAPS.has(key) and NAPS[key] == (t >= sunset)

func asleep(m: Unit) -> bool:
	return m.kind == Unit.Kind.MONSTER and m.alive and m.target == null and naps(m.key) and t - m.last_hurt > NAP_AFTER

const LAMPLIGHT := 7.0             # how near a coffee bar has to be to charge somebody who runs on light

const UNSEEN := 0.20              # how much faster a sloth is while nobody is looking

## The river does not slow a hippo, nor whoever wades beside him.
const FERRY := 6.0
func _ferried(u: Unit) -> bool:
	for h in heroes:
		if h.team == u.team and h.alive and h.passive() == "ferry" and h.pos.distance_to(u.pos) < FERRY:
			return true
	return false

## Whoever comes out of the water leaves wet prints on the stones for a while, and anybody who sees the place sees them: somebody came through here, and which way.
const DRIPS := 5.0                 # seconds one goes on leaving them
const PRINT_DRY := 7.0             # and until each has dried
const STEP := 0.80
var prints: Array[Dictionary] = []

func _leave_prints(u: Unit) -> void:
	if map.wading(u.pos):
		u.drips = t + DRIPS
		u.step_at = u.pos
		return
	if t > u.drips or u.dash_left > 0.0 or u.inside != null:
		return
	var way := u.pos - u.step_at
	if way.length() < STEP:
		return
	way = way.normalized()
	u.step_at = u.pos
	u.left_foot = not u.left_foot
	prints.append({"u": u, "pos": u.pos + way.orthogonal() * (0.24 if u.left_foot else -0.24), "dir": way, "born": t, "wet": clampf((u.drips - t) / DRIPS, 0.25, 1.0), "left": u.left_foot})

## Señor Bufeo drips. Whoever watches where he stood knows where he will stand again.
const PUDDLE_R := 1.5
const PUDDLE_DRY := 4.0
const SOAKED := 1.12
var puddles: Array[Dictionary] = []

func _drip(u: Unit) -> void:
	for d in puddles:
		if d.u == u and d.pos.distance_to(u.pos) < PUDDLE_R * 0.5:
			d.until = t + PUDDLE_DRY
			return
	puddles.append({"u": u, "pos": u.pos, "born": t, "until": t + PUDDLE_DRY, "id": next_id})
	next_id += 1

func _is_wet(u: Unit) -> bool:
	if map.wading(u.pos):
		return true
	for d in puddles:
		if d.u == u and t < d.until and d.pos.distance_to(u.pos) < PUDDLE_R:
			return true
	return false

## Monsieur Kapi stands still, and people stop believing in him. In the street there are too many witnesses.
const RUMOUR := 2.0
const RUMOUR_NEAR := 2.0           # whoever comes this close cannot deny him any longer
const HEARSAY := 1.20
const AMBUSH := 1.5                # how long after leaving his place he still surprises somebody

func _rumour(u: Unit) -> void:
	if u.pos.distance_to(u.still_at) > 0.12 or u.windup_target != null or u.casting() or u.dash_left > 0.0 or u.last_combat > u.still_since:
		u.still_at = u.pos
		u.still_since = t
	u.unseen = t - u.still_since >= RUMOUR and _off_the_street(u.pos)
	if u.unseen:
		u.ambush = t + AMBUSH

## The hiding place at p, 0 for none or while its line is empty.
func hides(p: Vector2) -> int:
	var patch := map.reed_at(p)
	return 0 if patch != 0 and t < float(bare.get(patch, -1.0)) else patch

func _lurk(u: Unit) -> void:
	var patch := 0 if u.below or u.like != null else hides(u.pos)
	if patch != u.lurk:
		u.lurk = patch
		u.lurk_from = t
	if patch != 0 and t - u.lurk_from >= SHEET_WAIT and not sees(1 - u.team, u) and t - u.last_combat > 1.0:
		u.sheet_until = t + SHEET_LEAD
		u.sheet_from = patch

## The first blow out of the washing takes a wet sheet along.
func _sheet(u: Unit, v: Unit) -> void:
	u.sheet_until = -1.0
	if t < float(bare.get(u.sheet_from, -1.0)):
		return
	bare[u.sheet_from] = t + SHEET_BARE
	v.sheeted = t + SHEET_FOR
	v.dim_until = maxf(v.dim_until, t + SHEET_FOR)
	add_effect(v, Unit.Fx.SLOW, SHEET_FOR, 0.30, u)
	emit({"t": "sheet", "u": u, "v": v, "i": u.sheet_from, "pos": map.reed_spots[u.sheet_from - 1]})
	_trick(u, v, "Washing day")

## Whoever works the alleys and was still in them this many seconds ago has come for a visit.
const VISIT := 10.0

func _off_the_street(p: Vector2) -> bool:
	if hides(p) != 0:
		return true
	return not map.wading(p) and map.lane_dist(0, p) > 6.0 and map.lane_dist(1, p) > 6.0 and map.lane_dist(2, p) > 6.0

## Mana a second, as things stand.
func mana_back(u: Unit) -> float:
	return u.mreg * (_sunshine(u) if u.passive() == "solar" else 1.0)

func _sunshine(u: Unit) -> float:
	if t < sunset:
		return 2.0
	for l in cafes:
		if l.team == u.team and u.pos.distance_to(l.pos) < LAMPLIGHT:
			return 3.0
	return 1.0

func _update_hero(u: Unit) -> void:
	if t > 30.0:
		_gain_gold(u, 2.4 * DT)
	if not u.alive:
		if t >= u.respawn_at:
			_respawn(u)
		return
	_status(u)
	if not u.alive:
		return
	if tick % 15 == 0 and t < u.tune_until + 0.05:
		heal(u.tune_by, u, u.tune_rate * 0.5, true)
	if tick % 30 == 0:
		if u.passive() == "regen" and t - u.last_combat > 5.0:
			heal(u, u, u.max_hp * 0.02, true)
		if in_fountain(u):
			u.hp = minf(u.max_hp, u.hp + u.max_hp * 0.16)
			u.mana = minf(u.max_mana, u.mana + u.max_mana * 0.16)
		if u.pos.distance_to(map.fountain[1 - u.team]) < FOUNTAIN_R:
			damage(null, u, u.max_hp * 0.3, "true", {})
			if not u.alive:
				return
	if u.inside != null:
		return
	if u.stunned(t):
		_cancel_windup(u, false)
		u.recall_end = -1.0
		if u.casting():
			u.cast_slot = -1
		if u.dash_left > 0.0:
			u.pos = map.settle(u.pos)      # knocked out of the air: come down on open ground
		u.dash_left = 0.0
		return
	if u.dash_left > 0.0:
		_step_dash(u)
		return
	if u.casting():
		if t >= u.cast_end:
			var s := u.cast_slot
			u.cast_slot = -1
			_fire(u, s, u.cast_aim, u.cast_target)
			u.cast_target = null
		return
	_run_buffer(u)
	if u.casting() or u.dash_left > 0.0:
		return
	if u.recall_end > 0.0:
		if t >= u.recall_end:
			u.recall_end = -1.0
			u.pos = map.clamp_walk(map.fountain[u.team])
			u.prev = u.pos
			u.goal = u.pos
			emit({"t": "recalled", "u": u})
		return
	if u.boat >= 0:
		return                             # sitting down; the arms are free for abilities
	_combat_step(u)

## Shared attack/move logic for heroes.
func _combat_step(u: Unit) -> void:
	if u.windup_target != null:
		if t >= u.windup_end:
			_release_attack(u)
		elif not u.windup_target.alive:
			_cancel_windup(u, false)
		return
	match u.order:
		Unit.Order.MOVE:
			if not _step_path(u):
				u.order = Unit.Order.IDLE
		Unit.Order.ATTACK:
			if not can_target(u, u.target):
				u.order = Unit.Order.IDLE
				u.target = null
				u.path.clear()
			else:
				_chase(u, u.target)
		Unit.Order.AMOVE:
			if u.target != null and (not can_target(u, u.target) or u.pos.distance_to(u.target.pos) > attack_reach(u, u.target) + 4.0):
				u.target = null
				_path_to(u, u.goal, false)
			if u.target == null and t >= u.next_scan:
				u.next_scan = t + 0.12
				u.target = _scan_target(u, attack_reach(u, u) + 1.5)
			if u.target != null:
				_chase(u, u.target)
			elif not _step_path(u):
				u.order = Unit.Order.IDLE
		Unit.Order.IDLE:
			if u.is_player and t >= u.next_scan:
				u.next_scan = t + 0.25
				var v := _scan_target(u, attack_reach(u, u))
				if v != null and v.kind != Unit.Kind.MONSTER:
					u.order = Unit.Order.AMOVE
					u.goal = u.pos
					u.path.clear()
					u.target = v

func _scan_target(u: Unit, r: float) -> Unit:
	var best: Unit = null
	var bs := INF
	for l: Array in [heroes, minions, monsters, structures]:
		for v: Unit in l:
			if not v.alive or v.team == u.team:
				continue
			var d := u.pos.distance_to(v.pos) - v.radius
			if d > r or not can_target(u, v):
				continue
			var s := d - (3.0 if v.kind == Unit.Kind.HERO else 0.0) + (4.0 if v.kind == Unit.Kind.MONSTER else 0.0)
			if s < bs:
				bs = s
				best = v
	return best

func _chase(u: Unit, v: Unit) -> void:
	var d := u.pos.distance_to(v.pos)
	if d <= attack_reach(u, v):
		u.path.clear()
		if t >= u.atk_ready:
			_start_attack(u, v)
		elif d > 0.05:
			u.facing = (v.pos - u.pos) / d
		return
	if t >= u.repath_at or u.path_i >= u.path.size():
		u.repath_at = t + (0.12 if d < 8.0 else 0.4)
		u.path = _route(u, v.pos)
		u.path_i = 0
	_step_path(u)

func _path_to(u: Unit, p: Vector2, avoid: bool) -> void:
	p = map.clamp_walk(p)
	u.path = _route(u, p, avoid)
	u.goal = u.path[u.path.size() - 1]
	u.path_i = 0

## A path whose corners and end keep clear of towers. A click on a tower means the foot of it.
func _route(u: Unit, p: Vector2, avoid := false) -> PackedVector2Array:
	var path := map.find_path(u.team, u.pos, p, avoid)
	for s: Unit in structures + bars:
		if not s.alive or s == u.target:
			continue
		var need := s.radius + u.radius + 0.1
		for i in path.size():
			if path[i].distance_squared_to(s.pos) < need * need:
				path[i] = map.settle(s.pos + (path[i] - s.pos if path[i] != s.pos else u.pos - s.pos).normalized() * need)
	for s: Unit in structures + bars:
		if s.alive and s != u.target:
			_open_side(u, path, s, s.radius + u.radius)
	return path

## Some towers stand so close to a house that nobody fits between the two. A way that leads through there goes round the other side instead.
func _open_side(u: Unit, path: PackedVector2Array, s: Unit, need: float) -> void:
	var a := u.pos
	for i in path.size():
		var b := path[i]
		var near := Geometry2D.get_closest_point_to_segment(s.pos, a, b)
		if near.distance_squared_to(s.pos) < need * need and near != a and near != b:
			var across := (b - a).normalized().orthogonal()
			if (near - s.pos).dot(across) < 0.0:
				across = -across
			if _shut(s.pos, across, need) and not _shut(s.pos, -across, need):
				path.insert(i, map.settle(s.pos - across * (need + 0.12)))
				return
		a = b

func _shut(at: Vector2, side: Vector2, need: float) -> bool:
	for turn: float in [-0.7, -0.35, 0.0, 0.35, 0.7]:
		if map.room(at + side.rotated(turn) * need) < 0.2:
			return true
	return false

func _step_path(u: Unit) -> bool:
	if u.path_i >= u.path.size():
		return false
	if u.rooted(t):
		return true
	var step := u.ms_now * DT
	while step > 0.0 and u.path_i < u.path.size():
		var d := u.path[u.path_i] - u.pos
		var l := d.length()
		if l <= step:
			u.pos = u.path[u.path_i]
			step -= l
			u.path_i += 1
			continue
		d /= l
		var way := _around(u, d, l) if t >= u.squeeze_until else d
		if way == d:
			u.pos += d * step
			if map.room(u.pos) < 0.1:      # nudged off the path earlier, and now cutting a corner: slide round it
				u.pos = u.pos.move_toward(map.settle(u.pos), step)
			u.jam = 0.0
			u.way = Vector2.ZERO
		else:
			u.way = way
			var from := u.pos
			u.pos = map.settle(u.pos + way * step)
			# Sent wide around someone: go on to the next corner as soon as it is in sight.
			if u.path_i < u.path.size() - 1 and l < 2.0 and map.walk_line(u.pos, u.path[u.path_i + 1]):
				u.path_i += 1
			# Boxed in for a moment: push through instead of standing there.
			u.jam = u.jam + DT if (u.pos - from).dot(d) < step * 0.25 else maxf(0.0, u.jam - DT)
			if u.jam > 0.4:
				u.jam = 0.0
				u.squeeze_until = t + 0.5
				u.path = _route(u, u.path[u.path.size() - 1])
				u.path_i = 0
		u.facing = way.normalized()
		break
	return true

func _start_attack(u: Unit, v: Unit) -> void:
	u.windup_target = v
	u.paper = -1.0
	u.windup_end = t + u.windup()
	u.atk_ready = t + 1.0 / u.aspd_now
	u.facing = (v.pos - u.pos).normalized()
	emit({"t": "attack", "u": u, "v": v})

## Breaking off your own swing costs the attack and a little time. A stun or a dead target only costs the attack.
func _cancel_windup(u: Unit, own_choice := true) -> void:
	if u.windup_target != null:
		u.windup_target = null
		u.atk_ready = t + (BROKEN_SWING / u.aspd_now if own_choice else 0.0)
		if own_choice and u.kind == Unit.Kind.HERO:
			emit({"t": "broke", "u": u})

## Moving off right after a swing gives a short burst of speed. Whoever stands and swings never gets it, and
## neither does whoever moves too early (the swing is lost) or too late.
func _quickstep(u: Unit) -> void:
	if t - u.swung_at <= STEP_WINDOW:
		u.swung_at = -9.0
		add_effect(u, Unit.Fx.HASTE, STEP_TIME, STEP_SPEED, u)
		emit({"t": "step", "u": u})

## True in the last instant of a wind-up, when a new order waits for the blow instead of cancelling it.
func _swing_lands(u: Unit) -> bool:
	return u.windup_target != null and u.windup_end - t <= minf(SWING_GRACE, 0.35 * u.windup())

func _release_attack(u: Unit) -> void:
	var v := u.windup_target
	u.windup_target = null
	if not v.alive:
		return
	if u.kind == Unit.Kind.HERO:
		u.swung_at = t
		if u.order == Unit.Order.MOVE:      # ordered in the last instant of the wind-up
			_quickstep(u)
	var crit := u.crit > 0.0 and v.kind != Unit.Kind.TOWER and v.kind != Unit.Kind.CORE and rng.randf() < u.crit
	if u.sharp > 0 and v.kind != Unit.Kind.TOWER and v.kind != Unit.Kind.CORE:
		u.sharp -= 1
		crit = true
	var dmg := u.ad * ((2.05 if u.has_unique("critdmg") else 1.75) if crit else 1.0)
	var extra := 0.0
	var i := u.effects.size() - 1
	while i >= 0:
		if u.effects[i].kind == Unit.Fx.EMPOWER:
			extra += u.effects[i].amount
			u.effects.remove_at(i)
		i -= 1
	if u.atk_range > 3.0:
		var s := Shot.new()
		s.id = next_id
		next_id += 1
		s.src = u
		s.team = u.team
		s.pos = u.pos
		s.homing = v
		s.speed = 22.0 if u.kind == Unit.Kind.HERO else (16.0 if u.kind == Unit.Kind.TOWER else 13.0)
		s.damage = dmg
		s.crit = crit
		s.empowered = extra
		s.born = t
		shots.append(s)
	else:
		_attack_hit(u, v, dmg, crit, extra)

func _attack_hit(u: Unit, v: Unit, dmg: float, crit: bool, extra: float) -> void:
	if not v.alive:
		return
	dmg += extra
	var magic := 0.0
	var twice := false
	if t < u.lent_until and v.kind == Unit.Kind.HERO and u.lent != "gabbiano":
		u.lent_until = -1.0
		_trick(u, v, LENT[u.lent])
		if u.lent == "gatto":
			dmg += LENT_BLOW[0] + LENT_BLOW[1] * u.level
		else:
			add_effect(v, Unit.Fx.ROOT, LENT_HOLD, 1.0, u)
	if u.kind == Unit.Kind.HERO:
		match u.passive():
			"third_hit":
				u.hit_count += 1
				if u.hit_count % 3 == 0 and v.kind != Unit.Kind.TOWER and v.kind != Unit.Kind.CORE:
					dmg += minf(v.max_hp * 0.04, 200.0)
			"gossip":
				u.hit_count += 1
				if u.hit_count % 4 == 0:
					_word_gets_round(u, v, dmg)
			"pickpocket":
				if v.kind == Unit.Kind.HERO:
					_gain_gold(u, 6.0)
			"collector":
				u.hit_count += 1
				if u.hit_count % 3 == 0:
					_drop_cap(u, v.pos + (u.pos - v.pos).normalized().rotated(rng.randf_range(-0.7, 0.7)) * 1.3)
			"tempo":
				u.tempo = mini(5, u.tempo + 1) if t < u.tempo_until else 1
				u.tempo_until = t + 3.0
			"longshot":
				dmg *= 1.0 + 0.15 * clampf(u.pos.distance_to(v.pos) / 6.0, 0.0, 1.0)
			"burn":
				if v.kind == Unit.Kind.HERO:
					add_effect(v, Unit.Fx.DOT, 3.0, (22.0 + 0.18 * u.ad) / 3.0, u)
			"revs":
				twice = u.revs >= 1.0
				if twice:
					u.revs = 0.0
			"spellblade":
				if u.spellblade:
					u.spellblade = false
					magic += Heroes.duly_noted(u.level, u.ap)
		if v.kind == Unit.Kind.HERO:
			if u.has_unique("frozen") and t >= u.frost_ready:
				u.frost_ready = t + 6.0
				add_effect(v, Unit.Fx.SLOW, 1.5, 0.30, u)
			if u.has_unique("kickoff"):
				add_effect(u, Unit.Fx.HASTE, 1.0, 0.08, u)
		if u.has_unique("encore"):
			u.strings += 1
			if u.strings % 3 == 0:
				var more := 0
				for x in _hittable(u.team, v.pos, 3.5):
					if x != v and more < 2:
						more += 1
						damage(u, x, u.ad * 0.45, "phys", {})
		if u.has_unique("giant") and v.kind != Unit.Kind.TOWER and v.kind != Unit.Kind.CORE:
			dmg += minf(v.hp * 0.04, 120.0)
		if v.kind == Unit.Kind.TOWER or v.kind == Unit.Kind.CORE:
			dmg = maxf(dmg, u.ad * 0.5 + u.ap * 0.5 + 30.0)
	var dealt := damage(u, v, dmg, "phys", {"attack": true, "crit": crit})
	if magic > 0.0:
		damage(u, v, magic, "magic", {})
	if twice and v.alive:
		dealt += damage(u, v, dmg * 0.45, "phys", {"attack": true, "crit": crit})
		emit({"t": "twice", "u": u, "v": v})
	if u.lifesteal > 0.0 and dealt > 0.0 and v.kind != Unit.Kind.TOWER:
		heal(u, u, dealt * u.lifesteal, true)
	if v.alive and v.kind == Unit.Kind.HERO and v.has_unique("thorns"):
		damage(v, u, 20.0 + v.armor * 0.12, "magic", {"dot": true})

# ---------------------------------------------------------------- abilities

func _ability_power(u: Unit, slot: int, field: String) -> float:
	var a := u.ability(slot)
	return (Heroes.val(a[field], u.rank(slot)) + u.ad * a.get("ad", 0.0) + u.ap * a.get("ap", 0.0) + (u.max_hp * a.get("hp", 0.0) if field == "dmg" or field == "dps" else 0.0)) * (SOAKED if slot < 4 and u.soaked[slot] else 1.0)

func _fire(u: Unit, slot: int, aim: Vector2, tgt: Unit) -> void:
	var a := u.ability(slot)
	var dir := (aim - u.pos).normalized() if aim.distance_to(u.pos) > 0.05 else u.facing
	var rk := u.rank(slot)
	if a.has("caps"):
		for i in int(a.caps):
			_drop_cap(u, u.pos + Vector2.from_angle(TAU * (i + 0.3) / float(a.caps)) * 3.2)
	match a.kind:
		"line":
			var n: int = a.get("count", 1)
			var spread := deg_to_rad(a.get("spread", 0.0))
			for i in n:
				var s := Shot.new()
				s.id = next_id
				next_id += 1
				s.src = u
				s.team = u.team
				s.pos = u.pos
				s.dir = dir.rotated((i / float(n - 1) - 0.5) * spread) if n > 1 else dir
				s.speed = a.speed
				s.width = a.width
				s.left = a.range
				s.slot = slot
				s.pierce = a.get("pierce", false)
				s.damage = _ability_power(u, slot, "dmg")
				if a.has("from_dash") and u.cast_dash:
					s.damage *= a.from_dash
					s.word = "Running throw"
				s.born = t
				if i > 0:
					s.hit = shots[shots.size() - 1].hit   # fans share a hit list: one hit per target
				shots.append(s)
		"blast":
			var p := aim
			if p.distance_to(u.pos) > a.range:
				p = u.pos + dir * float(a.range)
			if a.get("drop", false):
				p = map.settle(p)
				_climb(u, p, float(a.delay))
			_add_zone(u, slot, p, a.radius, t + float(a.delay), true, false)
			if u.toppings[slot].has("seconds"):
				_add_zone(u, slot, p, a.radius, t + float(a.delay) + 0.7, true, false).share = 0.4
		"nova":
			if a.get("delay", 0.0) > 0.0:
				_add_zone(u, slot, u.pos, a.radius, t + float(a.delay), true, true)
			else:
				_burst(u, slot, u.pos, a.radius)
			if a.has("bare"):                     # the coat is off, and he moves like it
				u.bare = t + float(a.bare)
				add_effect(u, Unit.Fx.ASPD, a.bare, Heroes.val(a.aspd, rk), u)
			if a.has("haste"):                    # quick in the dark
				add_effect(u, Unit.Fx.HASTE, a.haste[1], a.haste[0], u)
			if a.has("gone"):                     # the river has collected him; it brings him back
				_climb(u, u.pos, float(a.gone))
			if u.toppings[slot].has("seconds"):
				_add_zone(u, slot, u.pos, a.radius, t + a.get("delay", 0.0) + 0.7, true, true).share = 0.4
		"cone":
			var half := deg_to_rad(a.angle) * 0.5 + 0.12      # the edge counts when it clips a body
			emit({"t": "cone", "u": u, "slot": slot, "dir": dir})
			for v in _hittable(u.team, u.pos, float(a.range)) if not a.has("over") else _to_lift(u, a, dir, half):
				if absf(dir.angle_to(v.pos - u.pos)) <= half or v.pos.distance_to(u.pos) < 1.0:
					var mult := 1.0
					if a.has("tip") and v.pos.distance_to(u.pos) >= a.range * a.tip[0]:
						mult = a.tip[1]
						_trick(u, v, "Tip")
					if a.has("from_dash") and u.cast_dash:
						mult *= a.from_dash
						_trick(u, v, "Running swing")
					_ability_hit(u, slot, v, _ability_power(u, slot, "dmg") * mult)
					if a.has("over") and v.alive and v.inside == null:
						_put_behind(u, a, v)
					if a.has("far_slow") and v.alive and v.pos.distance_to(u.pos) >= a.range * a.far_slow[0]:
						add_effect(v, Unit.Fx.SLOW, a.slow[1], a.far_slow[1], u)
						_trick(u, v, "The long end")
		"dash":
			if u.rooted(t):
				return       # caught during the wind-up
			u.dash_dir = dir
			var most := dash_range(u, a, dir)
			u.dash_left = minf(most, maxf(1.5, aim.distance_to(u.pos)))
			if a.get("stop", false):
				u.dash_left = most
			var whole := u.dash_left
			_begin_dash(u)
			u.sprung = false
			if a.has("bounce"):                   # no way over a wall, but one back
				u.dash_over = false
				u.dash_left = whole
			if a.has("roots") or a.has("clean"):  # down there nobody can pick him out
				u.paper = t + u.dash_left / float(a.speed)
			u.dash_slot = slot
			u.dash_at = t
			u.order_at = -1.0
			u.dash_hit.clear()
			u.path.clear()
			if a.has("empower"):
				add_effect(u, Unit.Fx.EMPOWER, a.dur, Heroes.val(a.empower, rk) + u.ad * float(a.empower_ad), u)
			emit({"t": "dash", "u": u, "slot": slot})
		"buff":
			var dur: float = a.dur
			if a.has("shield"):
				add_effect(u, Unit.Fx.SHIELD, dur, Heroes.val(a.shield, rk) + u.max_hp * a.get("shield_hp", 0.0), u)
			if a.has("grand"):
				u.grand = t + dur
			if a.has("warm"):
				u.revs = 1.0
			if a.has("likeness"):
				_leave_likeness(u, dir, float(a.likeness))
			if a.has("veil"):
				u.paper = t + dur
			if a.has("echo"):
				u.parrot = t + dur
			if a.has("haste"):
				add_effect(u, Unit.Fx.HASTE, a.haste[1], a.haste[0], u)
			if a.has("aspd"):
				add_effect(u, Unit.Fx.ASPD, dur, Heroes.val(a.aspd, rk), u)
			if a.has("empower"):
				add_effect(u, Unit.Fx.EMPOWER, dur, Heroes.val(a.empower, rk) + u.ad * float(a.empower_ad), u)
			if a.has("heal"):
				heal(u, u, Heroes.val(a.heal, rk), false)
		"ally" when a.has("carry"):
			if tgt != null and tgt.alive and _passenger(u, aim, tgt, a.range + 1.5) == tgt:
				_swallow(u, tgt, slot)
				_credit_help(u, tgt)
			else:                              # gone before the mouth was open: nothing is lost but the breath
				u.cd[slot] = t + 1.0
				u.mana = minf(u.max_mana, u.mana + u.mana_cost(slot))
		"ally":
			var ally := tgt if tgt and tgt.alive and not tgt.kind in [Unit.Kind.TOWER, Unit.Kind.CORE] else u      # an oven cannot be shielded
			var mult := 1.2 if u.has_unique("healpower") else 1.0
			if a.has("heal"):
				heal(u, ally, _ability_power(u, slot, "heal") * mult, false)
				if a.has("after"):                # the same tune, more quietly
					ally.tune_by = u
					ally.tune_until = t + 3.0
					ally.tune_rate = _ability_power(u, slot, "heal") * mult * float(a.after) / 3.0
			if a.has("again"):                    # once more, from the beginning
				if ally.last_slot >= 0:
					ally.cd[ally.last_slot] = maxf(t, ally.cd[ally.last_slot] - float(a.again))
				add_effect(ally, Unit.Fx.HASTE, a.haste[1], a.haste[0], u)
			if a.has("shield"):
				add_effect(ally, Unit.Fx.SHIELD, a.dur, (_ability_power(u, slot, "shield") + u.max_hp * a.get("shield_hp", 0.0)) * mult, u)
				if a.get("sway", false) and ally.kind == Unit.Kind.HERO:
					ally.sway_until = t + float(a.dur)
					ally.sway_by = u
				if a.get("catch", false):
					ally.effects.back().catch_slot = slot
			if u.passive() == "kindle":
				add_effect(ally, Unit.Fx.HASTE, 2.0, 0.15, u)
			elif u.passive() == "refresh":
				_shake_off(ally)
			_credit_help(u, ally)
			emit({"t": "ally", "u": u, "v": ally, "slot": slot})
		"zone":
			var zp := u.pos if a.get("self", false) else aim
			var z := _add_zone(u, slot, zp, a.radius, t + float(a.dur), false, a.get("follow", false))
			z.next_tick = t
		"wall":
			var d := Door.new()
			d.src = u
			d.team = u.team
			d.way = dir
			d.pos = u.pos + dir * clampf(aim.distance_to(u.pos), 1.3, float(a.range))
			d.half = float(a.width) * 0.5
			d.born = t
			d.until = t + float(a.dur)
			doors.append(d)
			emit({"t": "door", "u": u, "door": d})
		"blink":
			var from := u.pos
			u.pos = map.landing(u.pos, dir, minf(a.range, aim.distance_to(u.pos)))
			u.prev = u.pos
			u.path.clear()
			u.repath_at = 0.0
			if u.order != Unit.Order.ATTACK:
				u.order = Unit.Order.IDLE
			emit({"t": "blink", "u": u, "from": from, "to": u.pos})
		"smite":
			if tgt and tgt.alive:
				emit({"t": "smite", "u": u, "v": tgt})
				heal(u, u, u.max_hp * 0.10, false)
				damage(u, tgt, Heroes.slipper(u.level), "true", {"slot": slot, "smite": true})
		"mend":
			var low: Unit = null
			for h in allies_of(u.team, u.pos, a.range):
				if h != u and (low == null or h.hp_frac() < low.hp_frac()):
					low = h
			for h: Unit in [u, low]:
				if h:
					heal(u, h, 80.0 + 15.0 * u.level, false)
					add_effect(h, Unit.Fx.HASTE, 1.5, 0.3, u)
			emit({"t": "ally", "u": u, "v": u, "slot": 5})
	if a.has("reset"):
		u.atk_ready = t       # attack, ability, attack: the ability readies the weapon at once

## Tells the view that a skilful detail came off, so that it can be shown.
func _trick(u: Unit, v: Unit, word: String) -> void:
	if v.kind == Unit.Kind.HERO:
		emit({"t": "trick", "u": u, "v": v, "word": word})

func _credit_help(u: Unit, ally: Unit) -> void:
	# Helping someone who is fighting counts toward assists on whoever they are hitting.
	if ally != u and t - ally.last_hero_hit < 4.0:
		for h in heroes:
			if h.team != u.team and h.hurt_by.has(ally.id) and t - float(h.hurt_by[ally.id]) < 4.0:
				h.hurt_by[u.id] = t

func _add_zone(u: Unit, slot: int, p: Vector2, r: float, at: float, burst: bool, follow: bool) -> Zone:
	var z := Zone.new()
	z.id = next_id
	next_id += 1
	z.src = u
	z.team = u.team
	z.pos = p
	z.radius = r
	z.slot = slot
	z.born = t
	z.at = at
	z.burst = burst
	z.follow = follow
	zones.append(z)
	return z

func _hittable(team: int, p: Vector2, r: float) -> Array[Unit]:
	var out: Array[Unit] = []
	for l: Array in [heroes, minions, monsters]:
		for v: Unit in l:
			if v.alive and v.team != team and v.inside == null and v.pos.distance_to(p) < r + v.radius:
				out.append(v)
	return out

func _burst(u: Unit, slot: int, p: Vector2, r: float, share := 1.0) -> void:
	_burst_at = p
	var a := u.ability(slot)
	emit({"t": "burst", "u": u, "slot": slot, "pos": p, "r": r})
	var dmg := _ability_power(u, slot, "dmg") * share if a.has("dmg") else 0.0
	var landed := false
	for v in _hittable(u.team, p, r):
		var mult := 1.0
		if a.has("core") and v.pos.distance_to(p) <= r * a.core[0]:
			mult = a.core[1]
			_trick(u, v, "Direct hit")
		if a.has("extend") and v.stunned(t) and share == 1.0:
			v.stun_until += a.extend
			mult = 1.4
			_trick(u, v, "Ringing")
		landed = landed or v.kind == Unit.Kind.HERO
		_ability_hit(u, slot, v, dmg * mult, share < 1.0)
		if a.has("heal_per") and v.kind == Unit.Kind.HERO:
			heal(u, u, Heroes.val(a.heal_per, u.rank(slot)) * share, false)
	if landed and a.has("grinds") and u.hit_count % 3 < 2:
		u.hit_count += 1      # brings the every-third-attack bonus closer without wasting it
	if a.has("ally_heal"):
		var mult := 1.2 if u.has_unique("healpower") else 1.0
		for h in allies_of(u.team, p, r):
			heal(u, h, (Heroes.val(a.ally_heal, u.rank(slot)) + 0.4 * u.ap) * mult * share, false)
			add_effect(h, Unit.Fx.HASTE, 2.0, 0.15, u)
			if u.passive() == "refresh":
				_shake_off(h)
			_credit_help(u, h)

## Ends every slow on a hero.
func _shake_off(v: Unit) -> void:
	for e in v.effects:
		if e.kind == Unit.Fx.SLOW:
			e.until = t

## Lorita's fourth attack: whoever stands nearest to the first one hears it too.
const EARSHOT := 4.5
const GOSSIP := 0.60

func _word_gets_round(u: Unit, v: Unit, dmg: float) -> void:
	var next: Unit = null
	for x in _hittable(u.team, v.pos, EARSHOT):
		if x != v and (next == null or x.pos.distance_to(v.pos) < next.pos.distance_to(v.pos)):
			next = x
	if next:
		emit({"t": "gossip", "u": u, "from": v, "v": next})
		damage(u, next, dmg * GOSSIP, "phys", {})

## Same to you: Lorita sends part of an ability back to whoever used it, with what else it does. An echo has no echo.
func _same_to_you(u: Unit, slot: int, v: Unit, dmg: float) -> void:
	var a := u.ability(slot)
	var part := 0.6
	for i in 4:
		part = v.ability(i).get("echo", part)
	v.parrot = -1.0
	emit({"t": "echo", "u": v, "v": u})
	_trick(v, u, "Same to you!")
	damage(v, u, dmg * part * (2.0 if a.kind == "zone" else 1.0), a.get("type", "magic"), {"slot": 1})      # of rain, a whole second
	if not u.alive:
		return
	if a.has("slow"):
		add_effect(u, Unit.Fx.SLOW, a.slow[1] * part, a.slow[0], v)
	if a.has("stun"):
		add_effect(u, Unit.Fx.STUN, a.stun * part, 1.0, v)
	if a.has("root"):
		add_effect(u, Unit.Fx.ROOT, a.root * part, 1.0, v)

func _ability_hit(u: Unit, slot: int, v: Unit, dmg: float, light := false) -> void:
	var a := u.ability(slot)
	if t < v.parrot and v.kind == Unit.Kind.HERO and u.kind == Unit.Kind.HERO and u != v and slot < 4 and not light:
		_same_to_you(u, slot, v, dmg)
	if v.kind == Unit.Kind.HERO and u.passive() == "combo":
		if float(u.combo_until.get(v.id, -1.0)) > t:
			dmg *= 1.15
			u.combo_until.erase(v.id)
		else:
			u.combo_until[v.id] = t + 4.0
	if v.kind == Unit.Kind.HERO and u.passive() == "jinx":
		v.jinx_until = t + 3.0
	if v.kind == Unit.Kind.MINION:
		dmg *= 0.85
	if dmg > 0.0:
		var dealt := damage(u, v, dmg, a.get("type", "magic"), {"slot": slot})
		if slot < 4 and not u.toppings[slot].is_empty():
			_top_hit(u, slot, v, dealt)
	if not v.alive or light:
		return
	if a.has("slow"):
		add_effect(v, Unit.Fx.SLOW, a.slow[1], a.slow[0], u)
	if a.has("stun"):
		add_effect(v, Unit.Fx.STUN, a.stun, 1.0, u)
	if a.has("root") and a.kind != "zone":      # a field stops everybody once: see _update_zones
		add_effect(v, Unit.Fx.ROOT, a.root, 1.0, u)
	if a.has("dare") and v.alive and v.kind == Unit.Kind.HERO and v.like == null:
		v.dared_by = u.id
		v.dared = t + float(a.dare[1])
		_trick(u, v, "Challenged")
	if slot == 0 and u.passive() == "forecast" and v.kind == Unit.Kind.HERO and t < v.drenched:
		v.drenched = -1.0
		v.rain_from = t
		add_effect(v, Unit.Fx.STUN, 0.75, 1.0, u)
		_trick(u, v, "As forecast")
	if a.has("turn") and v.kind == Unit.Kind.HERO and v.like == null:
		v.turned = t + float(a.turn[1])
		shove(v, v.facing * -float(a.turn[0]), a.turn[1])
	if a.has("dim") and v.kind == Unit.Kind.HERO:
		v.dim_until = t + float(a.dim)
	if a.has("push"):
		_throw(u, a, v)
		if u.passive() == "wet" and slot == 2:
			v.charmed = v.stun_until
	if u.has_unique("chill") and v.kind == Unit.Kind.HERO:
		add_effect(v, Unit.Fx.SLOW, 1.0, 0.2, u)

func add_effect(v: Unit, kind: int, dur: float, amount: float, src: Unit, why := "") -> void:
	if v.kind == Unit.Kind.TOWER or v.kind == Unit.Kind.CORE or (v.inside != null and (src == null or src.team != v.team)):
		return
	if v.kind == Unit.Kind.MONSTER and (v.key == "siren" or v.key == "mountain") and kind in [Unit.Fx.STUN, Unit.Fx.ROOT, Unit.Fx.SLOW]:
		return
	if v.kind == Unit.Kind.HERO and kind in [Unit.Fx.STUN, Unit.Fx.ROOT, Unit.Fx.SLOW] and v.passive() == "sturdy":
		dur *= 0.65
	if v.kind == Unit.Kind.HERO and kind in [Unit.Fx.STUN, Unit.Fx.ROOT, Unit.Fx.SLOW] and v.has_unique("heavy"):
		dur *= 0.80
	if kind == Unit.Fx.SLOW and v.kind == Unit.Kind.HERO and v.has_unique("waders"):
		amount *= 0.70
	if v.passive() == "asleep" and v.kind == Unit.Kind.HERO and kind in [Unit.Fx.STUN, Unit.Fx.ROOT] and t >= v.wake_ready and v.alive:
		v.wake_ready = t + 20.0
		emit({"t": "slept", "u": v})
		if src != null and src.kind == Unit.Kind.HERO:
			_trick(v, src, "Did not wake")
		return
	match kind:
		Unit.Fx.STUN:
			v.stun_until = maxf(v.stun_until, t + dur)
			emit({"t": "stun", "u": v, "dur": dur})
		Unit.Fx.ROOT:
			v.root_until = maxf(v.root_until, t + dur)
			emit({"t": "root", "u": v, "dur": dur})
		_:
			if kind == Unit.Fx.DOT:
				for e in v.effects:
					if e.kind == Unit.Fx.DOT and e.src == src and e.why == why:
						e.until = t + dur
						e.amount = amount
						return
			var e2 := Unit.Effect.new()
			e2.kind = kind
			e2.until = t + dur
			e2.amount = amount
			e2.src = src
			e2.born = t
			e2.why = why
			v.effects.append(e2)
			if kind == Unit.Fx.SHIELD:
				v.shield += amount

var _burst_at := Vector2.ZERO
var shoved: Array[Unit] = []      # units being thrown at the moment

## Abilities with "push": [distance, seconds] throw what they hit. Bursts throw outward, hardest near the middle;
## charges knock aside, shots carry along. A negative distance pulls toward the caster, but never past them.
func _throw(u: Unit, a: Dictionary, v: Unit) -> void:
	var from := _burst_at if a.kind in ["blast", "nova"] else u.pos
	var o := v.pos - from
	var gap := o.length()
	var out := o / gap if gap > 0.05 else u.facing
	var far: float = a.push[0]
	if far < 0.0:
		far = -minf(-far, maxf(0.0, gap - u.radius - v.radius - 0.3))
	elif a.kind in ["blast", "nova"]:
		far *= 1.0 - 0.5 * clampf(gap / float(a.radius), 0.0, 1.0)
	elif a.kind == "dash":
		out = (u.dash_dir.orthogonal() * (1.0 if u.dash_dir.orthogonal().dot(o) >= 0.0 else -1.0) + u.dash_dir * 0.5).normalized()
	if v.kind == Unit.Kind.HERO and v.passive() == "sturdy":
		far *= 0.5
	if a.get("lighter", false) and v.kind == Unit.Kind.HERO and v.max_hp > u.max_hp:      # the anchor holds, and the captain travels
		if not u.rooted(t):
			shove(u, out * -far, a.push[1])
		return
	shove(v, out * far, a.push[1])

## Throws a unit by `way` over `dur` seconds: fast at first, then easing off. Walls stop it. It cannot walk meanwhile.
func shove(v: Unit, way: Vector2, dur := 0.3) -> void:
	if not v.alive or v.inside != null or v.kind == Unit.Kind.TOWER or v.kind == Unit.Kind.CORE or v.key in ["siren", "mountain"]:
		return
	if v.dash_left > 0.0:
		v.dash_left = 0.0
		v.pos = map.settle(v.pos)
	_cancel_windup(v, false)
	v.push = way
	v.push_until = t + dur
	v.root_until = maxf(v.root_until, v.push_until)
	if not shoved.has(v):
		shoved.append(v)
	emit({"t": "shove", "u": v, "way": way, "dur": dur})

func _step_shoves() -> void:
	for v in shoved:
		var left := v.push_until - t + DT
		var part := v.push * minf(1.0, 2.0 * DT / maxf(DT, left))
		var from := v.pos
		v.push -= part
		if v.alive:
			v.pos = map.settle(from + part)
			if v.pos.distance_to(from) < part.length() * 0.4:
				emit({"t": "bump", "u": v, "dir": part.normalized()})
				v.push = Vector2.ZERO          # thrown against a wall
		if t >= v.push_until or not v.alive or v.push.length_squared() < 0.0004:
			v.push = Vector2.ZERO
	shoved = shoved.filter(func(v: Unit) -> bool: return v.push != Vector2.ZERO)

## Decides at the start whether this dash clears the walls in its way (see GameMap.hop) or keeps to the ground.
const REVS := 18.0                 # Zoraida: metres that warm the motor

## How far a charge can go that way. A boat motor likes water.
func dash_range(u: Unit, a: Dictionary, dir: Vector2) -> float:
	var r: float = a.range
	if a.has("water") and map.wet_way(u.pos, u.pos + dir * r) > 0.8:
		r *= float(a.water)
	if a.has("roots") and map.hop(u.pos, dir, r * float(a.roots)) >= 0.0:
		r *= float(a.roots)
	return r

func _begin_dash(u: Unit) -> void:
	var over := map.hop(u.pos, u.dash_dir, u.dash_left)
	u.dash_over = over >= 0.0
	if u.dash_over:
		u.dash_left = over

func _step_dash(u: Unit) -> void:
	var a := u.ability(u.dash_slot)
	var step := minf(u.dash_left, float(a.speed) * DT)
	var from := u.pos
	u.dash_left -= step
	u.pos += u.dash_dir * step
	if not u.dash_over:
		u.pos = map.settle(u.pos)      # slides along walls, and ends when a wall stops it
		if a.has("bounce") and not u.sprung and u.pos.distance_to(from + u.dash_dir * step) > step * 0.35:
			_off_the_ropes(u, a, from + u.dash_dir * step)
		elif u.pos.distance_to(from) < step * 0.3:
			u.dash_left = 0.0
			emit({"t": "bump", "u": u, "dir": u.dash_dir})
	u.facing = u.dash_dir
	var w: float = a.get("width", 0.0)
	if w > 0.0 and a.has("dmg"):
		# Everything touched on the way counts, nearest first.
		var line := u.pos - from
		var struck := _hittable(u.team, from + line * 0.5, w + line.length() * 0.5)
		struck.sort_custom(func(x: Unit, y: Unit) -> bool: return (x.pos - from).dot(u.dash_dir) < (y.pos - from).dot(u.dash_dir))
		for v in struck:
			if u.dash_hit.has(v.id) or v.pos.distance_to(Geometry2D.get_closest_point_to_segment(v.pos, from, u.pos)) >= w + v.radius:
				continue
			var met := a.has("carry") and v.kind == Unit.Kind.HERO and not u.dash_hit.any(func(id: int) -> bool: return id < 0)
			u.dash_hit.append(v.id)
			_ability_hit(u, u.dash_slot, v, _ability_power(u, u.dash_slot, "dmg") * (float(a.get("bounce", 1.0)) if u.sprung else 1.0))
			if met and v.alive:                   # the first one comes along on the roof; -1 says that it is taken
				u.dash_hit.append(-1)
				shove(v, u.dash_dir * (u.dash_left + float(a.carry)) * (0.5 if v.passive() == "sturdy" else 1.0), u.dash_left / float(a.speed) + 0.18)
			if a.get("stop", false) and v.kind == Unit.Kind.HERO:
				u.dash_left = 0.0
				break
	if u.dash_left <= 0.001:
		u.dash_left = 0.0
		u.pos = map.clamp_walk(u.pos)
		_after_dash(u)

## A wall is a rope: whoever runs into it comes back the way a ball would, and can hit everybody once more.
func _off_the_ropes(u: Unit, a: Dictionary, wanted: Vector2) -> void:
	var out := (u.pos - wanted).normalized()
	u.dash_dir = u.dash_dir.bounce(out).normalized() if out != Vector2.ZERO else -u.dash_dir
	u.dash_left = float(a.range) * 0.9
	u.dash_hit.clear()
	u.sprung = true
	emit({"t": "ropes", "u": u, "dir": u.dash_dir})

## Whom Mama Béa picks up: one only, the nearest hero, or else the nearest of the others.
func _to_lift(u: Unit, a: Dictionary, dir: Vector2, half: float) -> Array[Unit]:
	var best: Unit = null
	for v in _hittable(u.team, u.pos, float(a.range)):
		if absf(dir.angle_to(v.pos - u.pos)) > half and v.pos.distance_to(u.pos) >= 1.0 or v.key in ["siren", "mountain"]:
			continue
		var hero := v.kind == Unit.Kind.HERO
		if best == null or hero and best.kind != Unit.Kind.HERO or hero == (best.kind == Unit.Kind.HERO) and v.pos.distance_to(u.pos) < best.pos.distance_to(u.pos):
			best = v
	var out: Array[Unit] = []
	if best != null:
		out.append(best)
	return out

func _put_behind(u: Unit, a: Dictionary, v: Unit) -> void:
	var way := (v.pos - u.pos).normalized()
	v.toss_at = t
	v.toss_until = t + float(a.over[1])
	shove(v, u.pos - way * float(a.over[0]) - v.pos, a.over[1])

const GRAND := 1.0      # how much further he reaches once everybody is looking

## Three to five seconds after the last one: on the beat, and everybody near him plays along.
const BEAT := Vector2(3.0, 5.0)
func _beat(u: Unit) -> void:
	var since := t - u.played_at
	u.played_at = t
	if since < BEAT.x or since > BEAT.y:
		u.beats = 0
		return
	u.beats += 1
	for h in allies_of(u.team, u.pos, 9.0):
		add_effect(h, Unit.Fx.ASPD, 4.0, 0.12, u)
	emit({"t": "beat", "u": u})

## Three colours, never four, and never the same one twice: then the cane does not miss a thing.
func _dressed(u: Unit, slot: int) -> void:
	if u.worn.has(slot):
		u.worn.clear()
	u.worn.append(slot)
	if u.worn.size() >= 3:
		u.worn.clear()
		u.sharp = 3
		emit({"t": "dressed", "u": u})

## During his entrance an attack goes on to whoever stands behind the first.
func _and_the_next(s: Shot) -> void:
	var from := s.homing.pos
	var to := from + s.dir * 3.0
	for v in _hittable(s.team, from + s.dir * 1.5, 2.1):
		if v != s.homing and (v.pos - from).dot(s.dir) > 0.0 and v.pos.distance_to(Geometry2D.get_closest_point_to_segment(v.pos, from, to)) < 0.5 + v.radius:
			damage(s.src, v, s.damage * 0.7, "phys", {"attack": true, "crit": s.crit})

## What she shot stays in the street for a while.
func _drop_cap(u: Unit, p: Vector2) -> void:
	if u.like != null or caps.size() > 40:
		return
	var c := Cap.new()
	c.id = next_id
	next_id += 1
	c.src = u
	c.pos = map.settle(p)
	c.until = t + 9.0
	caps.append(c)

func _collect(u: Unit) -> void:
	if not u.alive or u.inside != null:
		return
	for i in range(caps.size() - 1, -1, -1):
		var c := caps[i]
		if c.src == u and c.pos.distance_to(u.pos) < 1.15:
			u.found = mini(6, u.found + 1) if t < u.found_until else 1
			u.found_until = t + 6.0
			_gain_gold(u, 4.0)
			caps.remove_at(i)
			emit({"t": "found", "u": u, "pos": c.pos})

## Everybody else who is watching, friend or rival.
func crowd(u: Unit) -> int:
	var n := 0
	for h in heroes:
		if h != u and h.alive and h.pos.distance_to(u.pos) < 8.0:
			n += 1
	return n

## Orders given during a dash start when it ends; a walk from before it is forgotten.
func _after_dash(u: Unit) -> void:
	if u.order_at >= u.dash_at and u.order in [Unit.Order.MOVE, Unit.Order.AMOVE]:
		_path_to(u, u.goal, false)
	else:
		u.goal = u.pos

var _fresh: Array[Shot] = []      # shots created while the list is being walked; they join on the next step

## A shot that passes through the heart of its owner's growing crystal fans out and flies on.
func _refract(s: Shot, a: Vector2, b: Vector2) -> void:
	var ab := s.src.ability(s.slot)
	if s.split or not ab.has("prism"):
		return
	for z in zones:
		if z.src == s.src and z.slot == ab.prism and z.burst and z.pos.distance_to(Geometry2D.get_closest_point_to_segment(z.pos, a, b)) < 1.4:
			s.split = true
			s.left += 3.0
			s.damage *= 1.25
			for turn: float in [-0.24, 0.24]:
				var c := Shot.new()
				c.id = next_id
				next_id += 1
				c.src = s.src
				c.team = s.team
				c.pos = b
				c.dir = s.dir.rotated(turn)
				c.speed = s.speed
				c.width = s.width
				c.left = s.left
				c.slot = s.slot
				c.damage = s.damage
				c.born = t
				c.split = true
				c.hit = s.hit         # one hit per target, however many shards reach it
				_fresh.append(c)
			emit({"t": "refract", "u": s.src, "pos": z.pos, "slot": s.slot})
			return

func _update_shots() -> void:
	var any_dead := false
	if not _fresh.is_empty():
		shots.append_array(_fresh)
		_fresh.clear()
	if not caps.is_empty():
		caps = caps.filter(func(x: Cap) -> bool: return t < x.until)
	if not doors.is_empty():
		doors = doors.filter(func(x: Door) -> bool: return t < x.until)
	for s in shots:
		var step := s.speed * DT
		if s.homing != null:
			if not s.homing.alive:
				s.dead = true
				any_dead = true
				continue
			var d := s.homing.pos - s.pos
			if not doors.is_empty() and _at_the_door(s, s.pos, s.pos + d.limit_length(step + maxf(0.2, s.homing.radius * 0.6))):
				any_dead = true
				continue
			if d.length() <= step + maxf(0.2, s.homing.radius * 0.6):      # bursts on the surface, not in the middle
				s.dead = true
				any_dead = true
				if t < s.src.grand:
					_and_the_next(s)
				_attack_hit(s.src, s.homing, s.damage, s.crit, s.empowered)
			else:
				s.dir = d.normalized()
				s.pos += s.dir * step
			continue
		if s.homeward:                 # wherever she is by now
			s.dir = (s.src.pos - s.pos).normalized()
			if not s.src.alive or s.src.inside != null or s.src.pos.distance_to(s.pos) < 0.9:
				s.dead = true
				any_dead = true
				continue
		step = minf(step, s.left)      # stops exactly at its range
		var a := s.pos
		var b := s.pos + s.dir * step
		if not doors.is_empty() and _at_the_door(s, a, b):
			any_dead = true
			continue
		s.pos = b
		s.left -= step
		_refract(s, a, b)
		var first: Unit = null         # a shot that stops does so at whoever it reaches first
		var first_at := 2.0
		for l: Array in [heroes, minions, monsters]:
			for v: Unit in l:
				if not v.alive or v.team == s.team or v.inside != null:
					continue
				var r := s.width + v.radius
				if absf(v.pos.x - b.x) > r + step + 1.0 or absf(v.pos.y - b.y) > r + step + 1.0 or s.hit.has(v.id):
					continue
				var when := _contact(v.prev - a, v.pos - b, r)
				if when > 1.0 or (a.distance_squared_to(s.src.pos) < 0.5 and (v.pos - a).dot(s.dir) < -0.5 * v.radius):
					continue            # no contact in this step, or standing behind the one who fired
				if s.pierce:
					_shot_hit(s, v)
				elif when < first_at:
					first_at = when
					first = v
		if first != null:
			s.pos = a.lerp(b, first_at)
			s.dead = true
			_shot_hit(s, first)
		if s.left <= 0.0:
			if not s.homeward and s.slot >= 0 and s.slot < 4 and s.src.alive and s.src.ability(s.slot).has("back"):
				s.homeward = true
				s.left = 30.0
				s.hit.clear()
			else:
				s.dead = true
		any_dead = any_dead or s.dead
	if any_dead:
		shots = shots.filter(func(x: Shot) -> bool: return not x.dead)

## Does this step of a shot end at somebody's front door? The ovens throw too hard for it.
func _at_the_door(s: Shot, a: Vector2, b: Vector2) -> bool:
	if s.src.kind == Unit.Kind.TOWER or s.src.kind == Unit.Kind.CORE:
		return false
	for d in doors:
		if d.team == s.team or t >= d.until:
			continue
		var e := d.ends(s.width * 0.5 if s.homing == null else 0.0)
		var at: Variant = Geometry2D.segment_intersects_segment(a, b, e[0], e[1])
		if at != null:
			s.pos = at
			s.dead = true
			d.knocks += 1
			emit({"t": "knock", "pos": at, "u": d.src, "door": d})
			if s.src.kind == Unit.Kind.HERO and s.slot >= 0:
				_trick(d.src, s.src, "Nobody home")
			return true
	return false

func _shot_hit(s: Shot, v: Unit) -> void:
	s.hit.append(v.id)
	if s.word != "":
		_trick(s.src, v, s.word)
	_ability_hit(s.src, s.slot, v, s.damage)
	emit({"t": "impact", "pos": v.pos, "u": s.src, "slot": s.slot})

## When, within one step (0 to 1), something that moves from offset p to offset q first comes within r. 2 if never.
static func _contact(p: Vector2, q: Vector2, r: float) -> float:
	var c := p.length_squared() - r * r
	if c < 0.0:
		return 0.0
	var d := q - p
	var a := d.length_squared()
	var b := p.dot(d)
	var root := b * b - a * c
	if b >= 0.0 or root < 0.0:
		return 2.0
	return (-b - sqrt(root)) / a

func _update_zones() -> void:
	var any_dead := false
	for z in zones:
		if z.follow:
			if not z.src.alive:
				z.dead = true
				any_dead = true
				continue
			z.pos = z.src.pos
		if z.burst:
			if t >= z.at:
				z.dead = true
				any_dead = true
				_burst(z.src, z.slot, z.pos, z.radius, z.share)
		else:
			if t >= z.next_tick and t < z.at - DT * 0.5:      # not once more at the very end
				z.next_tick += 0.5
				var dps := _ability_power(z.src, z.slot, "dps")
				for v in _hittable(z.team, z.pos, z.radius):
					_ability_hit(z.src, z.slot, v, dps * 0.5)
					if z.src.passive() == "forecast" and v.kind == Unit.Kind.HERO and v.like == null:
						_rained_on(v)
					var stop: float = z.src.ability(z.slot).get("root", 0.0)
					if stop > 0.0 and v.alive and not z.caught.has(v.id):
						z.caught[v.id] = true
						add_effect(v, Unit.Fx.ROOT, stop, 1.0, z.src)
				if z.src.ability(z.slot).has("ally_hps"):
					var well := _ability_power(z.src, z.slot, "ally_hps") * 0.5 * (1.2 if z.src.has_unique("healpower") else 1.0)
					for h in allies_of(z.team, z.pos, z.radius):
						heal(z.src, h, well, false)
						if h != z.src and not z.caught.has(h.id):
							z.caught[h.id] = true
							_credit_help(z.src, h)
				var go: float = z.src.ability(z.slot).get("ally_haste", 0.0)
				if go > 0.0:
					for h in allies_of(z.team, z.pos, z.radius):
						add_effect(h, Unit.Fx.HASTE, 0.7, go, z.src)
						if h != z.src and not z.caught.has(h.id):
							z.caught[h.id] = true
							_credit_help(z.src, h)
			if t >= z.at:
				z.dead = true
				any_dead = true
	if any_dead:
		zones = zones.filter(func(x: Zone) -> bool: return not x.dead)

# ---------------------------------------------------------------- damage, death, rewards

const BOLT := 4.0                  # Don Eusebio: armor and magic resist for each bolt
const BOLTS := 6

## Every hit makes the iron house sit tighter.
func _tighten(v: Unit) -> void:
	v.bolts = mini(BOLTS, v.bolts + 1) if t < v.bolt_until else 1
	v.bolt_until = t + 4.0

## Who is a guest in the iron house, and how much less it hurts there.
func _sheltered(v: Unit) -> float:
	for z in zones:
		if z.team == v.team and not z.burst and not z.dead and z.pos.distance_to(v.pos) < z.radius:
			var less: float = z.src.ability(z.slot).get("shelter", 0.0)
			if less > 0.0:
				return 1.0 - less
	return 1.0

func mitigation(src: Unit, dst: Unit, type: String) -> float:
	if type == "true":
		return 1.0
	var r := dst.armor if type == "phys" else dst.mr
	if dst.kind == Unit.Kind.HERO:
		for h in heroes:
			if h.alive and h.team == dst.team and h.passive() == "aura" and h.pos.distance_to(dst.pos) < 7.0:
				r += 9.0
				break
	if dst.kind == Unit.Kind.HERO and t < dst.bolt_until:
		r += BOLT * dst.bolts
	if src != null:
		r *= 1.0 - (src.apen if type == "phys" else src.mpen)
	return 100.0 / (100.0 + maxf(0.0, r))

func damage(src: Unit, dst: Unit, amount: float, type: String, info: Dictionary) -> float:
	if not dst.alive or amount <= 0.0 or dst.inside != null or protected(dst):
		return 0.0
	if t < dst.sway_until and info.has("attack") and src != null and src.kind == Unit.Kind.HERO:      # the hammock swings, the blow goes past
		dst.sway_until = -1.0
		emit({"t": "swung", "u": dst.sway_by, "v": dst})
		_trick(dst, src, "Swung past")
		return 0.0
	amount *= mitigation(src, dst, type)
	var structure := dst.kind == Unit.Kind.TOWER or dst.kind == Unit.Kind.CORE
	if src != null:
		if src.kind == Unit.Kind.HERO:
			if t < src.jinx_until:
				amount *= 0.88
			if dst.kind == Unit.Kind.HERO and t < src.ambush:
				src.ambush = -1.0
				src.still_since = t
				amount *= HEARSAY
				_trick(src, dst, "Who was that?")
			if dst.kind == Unit.Kind.HERO and dst.like == null and t < src.sheet_until and not info.has("dot"):
				_sheet(src, dst)
			if dst.kind == Unit.Kind.HERO and dst.like == null and t < src.astray:
				src.astray = -1.0
				amount *= 1.12
				_trick(src, dst, "Behind you")
			if t < dst.dared and dst.dared_by == src.id:
				amount *= 1.1
			if src.passive() == "crowd":
				amount *= 1.0 + 0.03 * crowd(src)
			if src.passive() == "execute" and dst.hp_frac() < 0.45:
				amount *= 1.14
			if dst.kind == Unit.Kind.MONSTER and src.role == "alleys" and not info.has("smite"):
				amount *= 1.7 if src.passive() == "regen" else 1.35      # animals listen to a donkey
			if t < dst.dazed_until and not info.has("smite"):
				amount *= Threat.EASY
			if structure and not _minions_near(src.team, dst.pos, TOWER_RANGE + 1.0):
				amount *= 0.35
		elif src.kind == Unit.Kind.MINION:
			if t < fear_until[src.team]:
				amount *= 0.55
			if dst.kind == Unit.Kind.HERO:
				amount *= 0.65
			elif dst.kind == Unit.Kind.MINION:
				amount *= minion_pace
			elif structure:
				amount *= 1.0 if not src.empowered else 1.7
		elif src.kind == Unit.Kind.TOWER:
			if dst.kind == Unit.Kind.MINION:
				amount = dst.max_hp * {"melee": 0.45, "ranged": 0.7, "siege": 0.14}[dst.key]
			elif dst.kind == Unit.Kind.HERO:
				amount *= 1.0 + 0.4 * clampf(src.heat - 1, 0, 3)      # the shot landing now has already been counted
	if dst.kind == Unit.Kind.HERO and not zones.is_empty():
		amount *= _sheltered(dst)
	if dst.kind == Unit.Kind.HERO and src != null and src.kind == Unit.Kind.HERO:
		if dst.passive() == "bolted" and not info.has("dot"):
			_tighten(dst)
		if info.get("slot", -1) >= 0 and dst.has_unique("sheet") and t >= dst.sheet_ready:
			dst.sheet_ready = t + 20.0
			amount *= 0.5
			_trick(src, dst, "Sheet")
		if info.has("attack") and dst.has_unique("clogs"):
			amount *= 0.92
		if src.has_unique("breath"):
			dst.breath_until = t + 3.0
	if src != null and src.kind == Unit.Kind.HERO and dst.kind == Unit.Kind.MONSTER and not info.has("smite") and asleep(dst):      # the slipper stays exactly what the mark on the bar says
		amount += dst.max_hp * NAP_BLOW
		emit({"t": "woken", "u": src, "v": dst})
	# Shields soak first
	var left := amount
	if dst.shield > 0.0:
		for e in dst.effects:
			if e.kind == Unit.Fx.SHIELD and left > 0.0:
				var soak := minf(e.amount, left)
				e.amount -= soak
				left -= soak
				dst.shield -= soak
				if e.catch_slot >= 0 and src != null and src.kind == Unit.Kind.HERO and not info.has("dot"):
					if t - e.born <= CATCH:
						_caught(e, src)
					e.catch_slot = -1
	dst.hp -= left
	dst.last_hurt = t
	dst.dmg_rate += left * 1.05
	if dst.recall_end > 0.0:
		dst.recall_end = -1.0
	if src != null:
		if dst.kind == Unit.Kind.HERO:
			dst.last_combat = t
			if src.kind == Unit.Kind.HERO:
				dst.hurt_by[src.id] = t
				src.last_combat = t
				src.last_hero_hit = t
				if src.lent == "gabbiano":
					src.lent_until = -1.0
				src.dmg_heroes += amount
				_call_for_help(src, dst)
			if dst.has_unique("leftovers") and t >= dst.leftovers_ready and dst.hp < dst.max_hp * 0.40 and dst.hp > 0.0:
				dst.leftovers_ready = t + 60.0
				heal(dst, dst, dst.max_hp * 0.14, false)
			if dst.has_unique("again") and t >= dst.again_ready and dst.hp <= 0.0:
				dst.again_ready = t + 180.0
				dst.hp = dst.max_hp * 0.25
				_trick(src, dst, "Second slice")
			if dst.passive() == "laststand" and t >= dst.passive_ready and dst.hp < dst.max_hp * 0.35 and dst.hp > 0.0:
				dst.passive_ready = t + 70.0
				add_effect(dst, Unit.Fx.SHIELD, 4.0, dst.max_hp * 0.22, dst)
		elif dst.kind == Unit.Kind.MONSTER:
			if dst.target == null or not dst.target.alive:
				dst.target = src
			if src.kind == Unit.Kind.HERO:
				src.last_combat = t
				if src.role == "alleys" and not info.has("dot"):
					heal(src, src, amount * 0.09, true)
		if src.kind == Unit.Kind.HERO and src.passive() == "crowd" and dst.kind != Unit.Kind.TOWER and dst.kind != Unit.Kind.CORE:
			heal(src, src, amount * 0.01 * crowd(src), true)
		if src.kind == Unit.Kind.HERO:
			src.reveal_until = maxf(src.reveal_until, t + 0.8)
	emit({"t": "dmg", "v": dst, "u": src, "amount": amount, "type": type, "crit": info.get("crit", false), "slot": info.get("slot", -1), "threat": info.has("threat")})
	if dst.hp <= 0.0:
		_kill(src, dst)
	return amount

## A perfectly timed shield dazzles the attacker and gives back half of the ability's remaining cooldown.
func _caught(e: Unit.Effect, attacker: Unit) -> void:
	var u := e.src
	add_effect(attacker, Unit.Fx.SLOW, 1.25, 0.35, u)
	u.cd[e.catch_slot] = t + maxf(0.0, u.cd[e.catch_slot] - t) * 0.5
	_trick(u, attacker, "Caught")

func _minions_near(team: int, p: Vector2, r: float) -> bool:
	for m in minions:
		if m.alive and m.like == null and m.team == team and m.pos.distance_to(p) < r:
			return true
	return false

## Hitting an enemy hero makes nearby enemy towers and minions turn on the attacker.
func _call_for_help(attacker: Unit, victim: Unit) -> void:
	for s in structures:
		if s.alive and s.team == victim.team and s.kind == Unit.Kind.TOWER and s.pos.distance_to(attacker.pos) < TOWER_RANGE and s.pos.distance_to(victim.pos) < TOWER_RANGE + 2.0:
			if s.target == null or s.target.kind != Unit.Kind.HERO:
				s.target = attacker
				s.heat = 0
	for l in 3:
		for m: Unit in lane_minions[l][victim.team]:
			if m.alive and m.pos.distance_to(attacker.pos) < 6.0 and m.pos.distance_to(victim.pos) < 8.0:
				if m.target == null or m.target.kind != Unit.Kind.HERO:
					m.target = attacker
					m.next_scan = t + 1.6

func heal(src: Unit, dst: Unit, amount: float, quiet: bool) -> void:
	if not dst.alive or amount <= 0.0:
		return
	if t < dst.breath_until:
		amount *= 0.65
	var before := dst.hp
	dst.hp = minf(dst.max_hp, dst.hp + amount)
	if not quiet and dst.hp - before > 1.0:
		emit({"t": "heal", "v": dst, "u": src, "amount": dst.hp - before})

func _gain_gold(u: Unit, g: float) -> void:
	g *= gain
	u.gold += g
	u.gold_earned += g

func gain_xp(u: Unit, x: float) -> void:
	if u.level >= MAX_LEVEL:
		return
	u.xp += x * gain
	while u.level < MAX_LEVEL and u.xp >= xp_needed(u.level):
		u.xp -= xp_needed(u.level)
		u.level += 1
		u.points += 1
		if Toppings.AT.has(u.level):
			u.picks += 1
			if u.offered.is_empty():
				u.offered = Toppings.offers(u, luck)
		recalc(u)
		emit({"t": "level", "u": u})

func _share_xp(team: int, p: Vector2, amount: float, include_dead_range := XP_RANGE) -> void:
	var near := allies_of(team, p, include_dead_range)
	if near.is_empty():
		return
	var split: float = [1.0, 1.0, 0.68, 0.49, 0.38, 0.31][near.size()]
	var each := amount * split
	for h in near:
		gain_xp(h, each)

func _kill(killer: Unit, v: Unit) -> void:
	v.hp = 0.0
	v.alive = false
	v.effects.clear()
	v.shield = 0.0
	v.target = null
	v.windup_target = null
	v.cast_slot = -1
	v.next_slot = -1
	v.dash_left = 0.0
	v.near.clear()
	v.touch.clear()
	v.recall_end = -1.0
	if v.like != null:
		by_id.erase(v.id)
		emit({"t": "not_him", "v": v, "u": killer})
		return
	match v.kind:
		Unit.Kind.MINION:
			by_id.erase(v.id)
			_share_xp(1 - v.team, v.pos, v.xp_value)
			if killer and killer.kind == Unit.Kind.HERO:
				killer.cs += 1
				_gain_gold(killer, v.bounty)
				emit({"t": "gold", "u": killer, "amount": v.bounty * gain, "pos": v.pos})
			emit({"t": "die", "v": v})
		Unit.Kind.MONSTER:
			by_id.erase(v.id)
			_monster_down(killer, v)
			emit({"t": "die", "v": v})
		Unit.Kind.HERO:
			_hero_down(killer, v)
		Unit.Kind.TOWER:
			towers_down[v.team] += 1
			if v.tier == 2:
				gate_open[v.team][v.lane] = true
			for h in heroes:
				if h.team != v.team:
					_gain_gold(h, v.bounty)
			if killer and killer.kind == Unit.Kind.HERO:
				_gain_gold(killer, 150)
			_refresh_danger()
			emit({"t": "tower", "v": v, "u": killer})
		Unit.Kind.CORE:
			winner = 1 - v.team
			emit({"t": "win", "team": winner})

func coat_pos() -> Vector2:
	var p: Vector2 = map.coat_spots[maxi(0, coat.spot)]
	return GameMap.mirror(p) if coat.east else p

func coat_price(u: Unit) -> int:
	return ceili(Items.price(coat.item, u.items) * (1.0 - COAT_OFF))

## Why this hero cannot buy from him now, or "" if they can.
func coat_no(u: Unit) -> String:
	if coat.spot < 0 or not u.alive or u.pos.distance_to(coat_pos()) > COAT_R + 0.4:
		return "far"
	if u.items.has(coat.item):
		return "have"
	if u.gold < coat_price(u):
		return "gold"
	if u.items.size() - Items.uses(coat.item, u.items).size() >= 6:
		return "room"
	return ""

func coat_buy(u: Unit) -> bool:
	if coat_no(u) != "":
		return false
	var id: String = coat.item
	if coat.trick:
		u.gold -= COAT_FEE
		u.brick = true
	else:
		_take(u, id, coat_price(u))
	emit({"t": "coat_sold", "u": u, "item": id, "trick": coat.trick, "pos": coat_pos()})
	_coat_off()
	return true

func throw_brick(u: Unit, aim: Vector2) -> bool:
	if not u.brick or not can_act(u):
		return false
	u.brick = false
	u.recall_end = -1.0
	_cancel_windup(u)
	if aim.distance_to(u.pos) > 0.05:
		u.facing = (aim - u.pos).normalized()
	_fire(u, 6, aim, null)
	emit({"t": "brick", "u": u})
	return true

func _coat_off() -> void:
	coat.spot = -1
	coat.east = not coat.east                 # the other half next time
	coat.at += COAT_EVERY * (0.7 if quick else 1.0)

func _update_coat() -> void:
	if coat.spot >= 0:
		if t >= coat.until:
			emit({"t": "coat_gone", "pos": coat_pos()})
			_coat_off()
		return
	if t < coat.at:
		return
	var id := _bargain()
	if id == "":
		coat.at = t + 15.0                    # nobody could pay for anything yet
		return
	if not coat.met:                          # which half he starts in
		coat.met = true
		coat.east = rng.randf() < 0.5
	coat.spot = rng.randi_range(0, map.coat_spots.size() - 1)
	coat.until = t + COAT_STAYS
	coat.item = id
	coat.trick = rng.randf() < COAT_TRICK
	emit({"t": "coat", "item": id, "pos": coat_pos()})

## Something worth walking for: wanted by heroes who can pay for it about now, best of all on both sides. One of the three most wanted.
func _bargain() -> String:
	var count := {}
	for id: String in Items.DB:
		if Items.DB[id].cost < 600 or id.begins_with("boots") or Items.DB[id].has("starter"):
			continue
		var n := [0, 0]
		for h in heroes:
			if h.team < 2 and Items.wants(h, id, Items.build_of(h)) and h.gold + 100.0 >= Items.price(id, h.items) * (1.0 - COAT_OFF):
				n[h.team] += 1
		if n[0] + n[1] > 0:
			count[id] = n[0] + n[1] + 3 * mini(n[0], n[1]) + rng.randf()
	if count.is_empty():
		return ""
	var ids: Array = count.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return count[a] > count[b])
	return ids[rng.randi_range(0, mini(3, ids.size()) - 1)]

## Puts an ingredient into somebody's bag; false if it is full.
func _pocket(u: Unit, kind: String, from: Vector2) -> bool:
	if not u.alive or u.bag.size() >= BAG:
		return false
	u.bag.append(kind)
	recalc(u)
	emit({"t": "food", "u": u, "kind": kind, "pos": from})
	return true

func _update_food() -> void:
	for f in food.duplicate():
		var first: Unit = null
		var d := FOOD_R
		for h in heroes:
			var far := h.pos.distance_to(f.pos)
			if h.alive and h.bag.size() < BAG and far < d:
				d = far
				first = h
		if first:
			food.erase(f)
			_pocket(first, f.kind, f.pos)
		elif t >= f.until:
			food.erase(f)
	for team in 2:
		var k: Dictionary = kitchens[team]
		for h in heroes:
			if h.team != team or not h.alive or h.bag.is_empty():
				continue
			if h.pos.distance_to(map.core[team]) > 6.0 and h.pos.distance_to(map.fountain[team]) > 5.0:
				continue
			var gave := 0
			while not h.bag.is_empty() and k.in.size() < BAG:
				k.in.append(h.bag.pop_front())
				gave += 1
			if gave > 0:
				recalc(h)
				emit({"t": "food_in", "u": h, "n": gave, "team": team})
		var over: bool = k.until > 0.0 and t >= k.until
		if over:
			k.until = -1.0
			k.on = []
		if k.done < 0.0 and k.until < 0.0 and k.in.size() >= BAG and cores[team].alive:
			k.done = t + BAKING
			emit({"t": "baking", "team": team})
		var baked: bool = k.done > 0.0 and t >= k.done
		if baked:
			k.on = k.in
			k.in = []
			k.done = -1.0
			k.until = t + PIZZA_TIME
		if over or baked:
			for h in heroes:
				if h.team == team:
					recalc(h)
			emit({"t": "pizza" if baked else "pizza_gone", "team": team, "on": k.on})

func _hero_down(killer: Unit, v: Unit) -> void:
	for i in v.bag.size():             # whoever comes by may have it
		food.append({"kind": v.bag[i], "pos": map.clamp_walk(v.pos + Vector2.from_angle(i * TAU / 3.0 + 0.5) * 1.0), "until": t + FOOD_LIES})
	if not v.bag.is_empty():
		emit({"t": "food_lost", "u": v, "n": v.bag.size()})
	v.bag.clear()
	v.deaths += 1
	v.respawn_at = t + (6.0 + v.level * 1.9 + maxf(0.0, (t - 900.0) / 60.0)) * (0.7 if quick else 1.0)
	v.path.clear()
	v.order = Unit.Order.IDLE
	var scorer: Unit = killer if killer and killer.kind == Unit.Kind.HERO else null
	var helpers: Array[Unit] = []
	var latest := -1.0
	for id: int in v.hurt_by:
		var when: float = v.hurt_by[id]
		if t - when < 10.0:
			helpers.append(by_id[id])
			if scorer == null or ((killer == null or killer.kind != Unit.Kind.HERO) and when > latest):
				scorer = by_id[id]
				latest = when
	v.hurt_by.clear()
	for h: Unit in helpers + ([scorer] if scorer and not helpers.has(scorer) else []):
		if h.has_unique("omen") and h.cd[3] > t:
			h.cd[3] = t + (h.cd[3] - t) * 0.75
	var enemy := 1 - v.team
	if scorer:
		team_kills[enemy] += 1
		scorer.kills += 1
		scorer.streak += 1
		var worth := 300.0 + (minf(v.streak, 7) * 90.0 if v.streak >= 2 else 0.0)
		# Repeatedly dying without kills makes a hero worth less, which softens snowballs.
		if v.streak == 0:
			worth *= maxf(0.45, 1.0 - 0.09 * maxf(0.0, v.deaths - v.kills - 2.0))
		if not first_blood:
			first_blood = true
			worth += 100.0
		_gain_gold(scorer, worth)
		helpers.erase(scorer)
		for h in helpers:
			h.assists += 1
			_gain_gold(h, 160.0 / helpers.size() + 40.0)
		emit({"t": "gold", "u": scorer, "amount": worth * gain, "pos": v.pos})
	_share_xp(enemy, v.pos, 110.0 + 42.0 * v.level, 18.0)
	if v.pizza:                                        # it would be a sin to let it go cold
		v.pizza = false
		if scorer and scorer.alive:
			heal(scorer, scorer, scorer.max_hp * 0.12, false)
		emit({"t": "order_lost", "u": v, "by": scorer})
	var guest: Unit = null
	if v.role != "alleys" and not _off_the_street(v.pos):
		for h: Unit in helpers + ([scorer] if scorer else []):
			if h.alive and h.role == "alleys" and t - h.alley_t < VISIT:
				guest = h
	if guest:
		_trick(guest, v, "Uninvited")
	emit({"t": "kill", "u": scorer, "v": v, "assists": helpers, "by": killer, "shutdown": v.streak >= 3, "guest": guest})
	v.streak = 0

func _monster_down(killer: Unit, v: Unit) -> void:
	if v == eel.unit:
		_eel_caught(killer, v)
		return
	var c := camps[v.camp]
	c.unit = null
	c.beaten += 1
	var team := killer.team if killer and killer.team < 2 else -1
	if v.key == "siren":
		c.at = t + SIREN_RESPAWN * (0.6 if quick else 1.0)
	elif v.key == "mountain":
		c.at = t + MOUNTAIN_RESPAWN * (0.6 if quick else 1.0)
	else:
		c.at = t + CAMP_RESPAWN
	if team < 0:
		return
	if v.key == "siren" or v.key == "mountain":
		if v.key == "siren":
			siren_stacks[team] += 1
		else:
			mountain_until[team] = t + MOUNTAIN_BUFF
		for h in heroes:
			if h.team == team:
				_gain_gold(h, 100.0 if v.key == "siren" else 250.0)
				gain_xp(h, 120.0 if v.key == "siren" else 300.0)
				recalc(h)
		emit({"t": "objective", "key": v.key, "team": team, "u": killer})
	else:
		if v.key == "gabbiano":
			_over_the_roofs(v, killer)
		if killer.kind == Unit.Kind.HERO:
			if killer.role == "alleys":
				killer.lent = v.key
				killer.lent_until = t + LENT_FOR
				emit({"t": "lent", "u": killer, "key": v.key})
			var pay := v.bounty * (1.0 if killer.role == "alleys" else GUEST)
			killer.cs += 3
			_gain_gold(killer, pay)
			emit({"t": "gold", "u": killer, "amount": pay * gain, "pos": v.pos})
			if not _pocket(killer, FOOD[v.key], v.pos):
				food.append({"kind": FOOD[v.key], "pos": v.pos, "until": t + FOOD_LIES})
		_share_xp(team, v.pos, v.xp_value * (1.0 if killer.role == "alleys" else GUEST))

func _respawn(u: Unit) -> void:
	u.alive = true
	u.pos = map.clamp_walk(map.fountain[u.team])
	u.prev = u.pos
	u.goal = u.pos
	u.stun_until = -1.0
	u.root_until = -1.0
	recalc(u)
	u.hp = u.max_hp
	u.mana = u.max_mana
	emit({"t": "respawn", "u": u})

# ---------------------------------------------------------------- minions, monsters, towers

func _spawn_wave() -> void:
	wave_no += 1
	var age := t / 90.0
	for team in 2:
		for lane in 3:
			var types := ["melee", "melee", "melee", "ranged", "ranged", "ranged"]
			if wave_no % 3 == 0 or t > 1200.0:
				types.insert(3, "siege")
			var strong: bool = gate_open[1 - team][lane]
			var king: bool = t < mountain_until[team]
			var wave := Unit.Wave.new()
			for i in types.size():
				var ty: String = types[i]
				var file := (i % 3 - 1) * FILE if ty == "melee" else ((types.size() - 1 - i) % 3 - 1) * FILE * 0.9
				var row: float = {"melee": 0.0, "siege": 1.7, "ranged": 2.0 if types.size() < 7 else 3.4}[ty]
				if ty == "siege":
					file = 0.0
				var length := map.lane_len[lane]
				var s := 6.6 - row
				var p := map.lane_point(lane, s if team == 0 else length - s)
				var ahead := (map.lane_point(lane, s + 1.0 if team == 0 else length - s - 1.0) - p).normalized()
				var m := _new_unit(Unit.Kind.MINION, team, map.settle(p + ahead.orthogonal() * file + Vector2(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.12, 0.12))))
				m.key = ty
				m.lane = lane
				m.wave = wave
				m.file = file
				m.row = row
				m.facing = ahead
				m.max_hp = {"melee": 460.0 + 24.0 * age, "ranged": 290.0 + 13.0 * age, "siege": 880.0 + 55.0 * age}[ty]
				m.ad = {"melee": 12.0 + 0.9 * age, "ranged": 22.0 + 1.6 * age, "siege": 38.0 + 2.2 * age}[ty]
				m.atk_range = {"melee": 1.3, "ranged": 5.2, "siege": 5.8}[ty]
				m.aspd = {"melee": 1.0, "ranged": 0.67, "siege": 0.8}[ty]
				m.bounty = {"melee": 23.0, "ranged": 17.0, "siege": 62.0}[ty] + age * 0.35
				m.xp_value = {"melee": 62.0, "ranged": 32.0, "siege": 92.0}[ty]
				m.radius = 0.6 if ty == "siege" else 0.4
				m.sight = 9.5
				m.ms = 3.2
				if strong or king:
					m.empowered = true
					var k := 1.45 if (strong and king) else 1.25
					m.max_hp *= k
					m.ad *= k
				m.hp = m.max_hp
				m.aspd_now = m.aspd
				m.next_scan = t + rng.randf() * 0.3
				m.vis_mask = 1 << team
				minions.append(m)
				lane_minions[lane][team].append(m)

## Shapi leaves somebody like him behind: it stands there and waves people over. Attacks and shots land on it, ovens fall for it.
func _leave_likeness(u: Unit, dir: Vector2, dur: float) -> void:
	var m := _new_unit(Unit.Kind.HERO, u.team, u.pos)
	m.key = u.key
	m.name = u.name
	m.like = u
	m.like_from = t
	m.like_until = t + dur
	m.level = u.level
	m.lane = u.lane
	m.facing = dir
	m.radius = u.radius
	for f: String in ["hp", "max_hp", "mana", "max_mana", "ad", "armor", "mr", "ms", "atk_range", "aspd", "aspd_now", "ms_now", "ranks"]:
		var x: Variant = u.get(f)
		m.set(f, x.duplicate() if x is Array else x)
	minions.append(m)
	u.slip_until = t + SLIP
	u.reveal_until = -1.0
	_lose_sight(u, 1 - u.team)
	emit({"t": "likeness", "u": u, "v": m})

func _update_likeness(m: Unit) -> void:
	if not m.alive:
		return
	_status(m)
	if m.alive and (t >= m.like_until or not m.like.alive):
		_kill(null, m)

func _lose_sight(v: Unit, team: int) -> void:
	var bit := 1 << team
	if v.vis_mask & bit and v.kind == Unit.Kind.HERO and v.like == null and v.passive() == "astray":
		v.astray = t + ASTRAY
	v.vis_mask &= ~bit

const ASTRAY := 4.0

## Aurelia's rain: whoever stays in it is soaked, and wet things and lightning do not go together.
func _rained_on(v: Unit) -> void:
	if t - v.rain_last > 0.75:
		v.rain_from = t
	v.rain_last = t
	if v.alive and t - v.rain_from >= 1.5 - DT:
		if t >= v.drenched:
			emit({"t": "soaked", "u": v})
		v.drenched = t + 4.0

const SLIP := 1.2

func _update_minion(m: Unit) -> void:
	_status(m)
	if not m.alive or m.stunned(t):
		m.windup_target = null
		return
	if m.windup_target != null:
		if t >= m.windup_end:
			_release_attack(m)
		return
	if m.target != null and (not m.target.alive or not sees(m.team, m.target) or t < m.target.paper or m.pos.distance_to(m.target.pos) > 8.5):
		m.target = null
	if t >= m.next_scan:
		m.next_scan = t + 0.3
		if m.target == null or m.target.kind != Unit.Kind.MINION:
			m.target = _minion_target(m)
	if m.target != null:
		m.wave.loose = true                # contact: from here on everyone fights for themselves
		var d := m.target.pos - m.pos
		var l := d.length()
		if l <= attack_reach(m, m.target):
			if t >= m.atk_ready:
				_start_attack(m, m.target)
			return
		if not m.rooted(t):
			_minion_walk(m, d / l)
		return
	if m.rooted(t) or (m.path_i < m.path.size() and _step_path(m)):
		return
	if t >= m.march_at:
		m.march_at = t + 0.25
		var s := map.lane_s(m.lane, m.pos)
		m.lane_pos = s
		var ahead := map.lane_point(m.lane, s + (3.4 if m.team == 0 else -3.4))
		m.goal = ahead + (ahead - map.lane_point(m.lane, s)).normalized().orthogonal() * m.file
		m.pace = m.wave.dress((s if m.team == 0 else map.lane_len[m.lane] - s) + m.row - m.ms * t)
	var dir := m.goal - m.pos
	if dir.length_squared() > 1.0:         # shorter only in front of the enemy Great Oven
		_minion_walk(m, dir.normalized(), m.pace)

const FILE := 1.15         # a wave marches three abreast, this far apart, melee in front and ranged behind

func _minion_walk(m: Unit, dir: Vector2, pace := 1.0) -> void:
	var way := dir
	if t >= m.look_at and t >= m.squeeze_until:
		way = _around(m, dir, 9.0)
		if way == dir:
			m.look_at = t + 0.08      # the way ahead is clear for now
	var from := m.pos
	var step := m.ms_now * DT * pace
	m.pos = map.settle(from + way * step)
	m.facing = way
	if m.pos.distance_squared_to(from) < step * step * 0.1:
		m.jam += DT
		var open := map.room(m.pos) > 0.6
		if m.jam > 0.25:
			m.jam = 0.0
			if open:
				m.squeeze_until = t + 1.0      # held up by a crowd: push through
			else:
				# Lured off the road and stuck behind a wall: give up the chase and find the way back.
				m.target = null
				m.next_scan = t + 1.0
				m.path = map.find_path(m.team, m.pos, map.lane_point(m.lane, m.lane_pos))
				m.path_i = 0
	else:
		m.jam = maxf(0.0, m.jam - DT)

func _minion_target(m: Unit) -> Unit:
	var best: Unit = null
	var bd := 6.5
	for v: Unit in lane_minions[m.lane][1 - m.team]:
		if v.alive:
			var d := m.pos.distance_to(v.pos)
			if d < bd:
				bd = d
				best = v
	if best:
		return best
	for s in structures:
		if s.alive and s.team != m.team and m.pos.distance_to(s.pos) < 7.5 and not protected(s):
			return s
	bd = 5.5
	for h in heroes:
		if h.alive and h.team != m.team and sees(m.team, h) and t >= h.paper:
			var d := m.pos.distance_to(h.pos)
			if d < bd:
				bd = d
				best = h
	return best

const LOOK := 1.3          # how far ahead a walker notices someone in the way
const ROOM := 1.6          # allied heroes who stand and fight keep this much between them, so each can be made out

## Keeps short lists of who is close, so that the checks made every step stay cheap.
func _notice(u: Unit) -> void:
	u.near.clear()
	u.touch.clear()
	var at := u.pos
	var hero := u.kind == Unit.Kind.HERO
	var lists: Array = [heroes, monsters, structures, bars, minions] if hero else [heroes, lane_minions[u.lane][0], lane_minions[u.lane][1]]
	if not hero and (u.target != null or absf(at.x - GameMap.CENTER_X) > 55.0):
		lists.append(structures)      # on the march, only the ones in the base stand near the road
	if not hero and table != null and absf(at.x - GameMap.CENTER_X) < 6.0:
		lists.append(bars)
	for l: Array in lists:
		for v: Unit in l:
			var p := v.pos
			var dx := p.x - at.x
			if dx > 4.2 or dx < -4.2 or not v.alive or v == u or v.inside != null:
				continue
			var d := at.distance_to(p) - v.radius
			if d < 2.4:
				u.near.append(v)
				if d < u.radius + (0.3 if v.kind != Unit.Kind.HERO else 1.7) and not (hero and v.kind == Unit.Kind.MINION):
					u.touch.append(v)      # minions make room for heroes, not the other way round

## Bends a walk around bodies in the way, along the edge of their circle, so nobody walks through anybody.
## `reach` is the distance left to walk. Shorter than 1 when squeezing through a gap that is too small.
func _around(u: Unit, dir: Vector2, reach: float) -> Vector2:
	var first := _in_way(u, dir, reach)
	if first == null:
		if t > u.side_until:
			u.side = 0.0
		return dir
	var best := Vector2.ZERO
	var best_turn := 9.0
	for side: float in [-1.0, 1.0]:
		# Follow the edge of the first body; if that runs into another one, follow that one's edge instead.
		var v := first
		var way := dir
		var turn := 0.0
		for k in 4:
			var to := v.pos - u.pos
			var d := maxf(0.01, to.length())
			var open := asin(minf(1.0, (u.radius + v.radius + 0.04) / d))
			way = (to / d).rotated(open * side)
			turn = dir.angle_to(way) * side
			if turn < -0.05:
				turn += TAU
			v = _in_way(u, way, reach)
			if v == null or turn > 1.75:
				break
		if v != null or turn > 1.75 or map.room(u.pos + way * 0.7) < 0.1:
			continue
		if side == u.side:
			turn -= 1.0            # stay with the side already chosen
		if turn < best_turn:
			best_turn = turn
			best = way
			u.side = side
	if best_turn > 8.0:
		u.jam += DT * 0.5
		return dir * 0.55
	u.side_until = t + 0.4
	if u.kind == Unit.Kind.MINION and first.kind == Unit.Kind.HERO and u.pos.distance_to(first.pos) < u.radius + first.radius + 0.12:
		return best * 0.65         # shouldering past a hero is slow, so one who keeps in front can hold a wave back
	return best

## The closest body that a straight walk would bump into.
func _in_way(u: Unit, dir: Vector2, reach: float) -> Unit:
	var best: Unit = null
	var bd := LOOK
	var prey := u.target
	var at := u.pos
	for v in u.near:
		var o := v.pos - at
		var ahead := o.dot(dir)
		if ahead <= 0.0:
			continue
		var need := u.radius + v.radius
		if ahead - need > bd:
			continue
		var side := o.cross(dir)
		if side >= need or side <= -need or not v.alive or v == prey or v.dash_left > 0.0:
			continue
		# Not in the way: someone walking off just as fast, or standing past or on the spot we are heading for.
		if v.vel.dot(dir) > u.ms_now * 0.7 or ahead > reach or (reach < 2.0 and (o - dir * reach).length_squared() < need * need):
			continue
		var gap := o.length() - need
		if gap < bd:
			bd = gap
			best = v
	return best

## Eases overlapping bodies apart, a little every step. Nobody is pushed off an order: a walking hero is left to
## walk, a hero who is attacking or casting stands firm, and one between attacks only slips sideways.
func _separate() -> void:
	for h in heroes:
		if not h.alive or h.boat >= 0 or h.inside != null:
			continue
		if (tick + h.id) % 8 == 0:
			_notice(h)
		if h.dash_left > 0.0 or h.touch.is_empty():
			continue
		var firm := h.windup_target != null or h.casting() or h.recall_end > 0.0
		_ease_apart(h, 0.0 if firm else 1.2)
		if not firm:
			_make_room(h)
	for m in minions:                  # minions take turns: half of them each step
		var turn := tick + m.id
		if turn % 2 == 0 and m.alive:
			if turn % 12 == 0:
				_notice(m)
			if not m.touch.is_empty():
				_ease_apart(m, 0.8 if m.windup_target != null else 3.4)

## Allies who fight side by side drift apart until their rings no longer cover each other. Slow and only sideways, so it
## costs nobody a step or a swing. Whoever just walks past is ignored, and the player's hero is never moved by it.
func _make_room(u: Unit) -> void:
	if u.is_player or t < u.squeeze_until:
		return
	var drift := Vector2.ZERO
	for v in u.touch:
		if v.kind != Unit.Kind.HERO or v.team != u.team or not v.alive or v.dash_left > 0.0 or v.vel.distance_squared_to(u.vel) > 6.0:
			continue
		var o := (u.pos - v.pos) * Vector2(1.0, 0.7)      # whoever stands behind is hidden from farther away than whoever stands beside
		var d := o.length()
		if d < ROOM:
			drift += (o / d if d > 0.01 else Vector2.RIGHT.rotated(u.id * 2.4)) * (ROOM - d) * (2.0 if v.is_player else 1.0)
	if drift == Vector2.ZERO:
		return
	var aim := _heading_to(u)
	if aim != Vector2.ZERO:
		drift = aim.orthogonal() * (drift.dot(aim.orthogonal()) if absf(drift.dot(aim.orthogonal())) > 0.05 else 0.3 * (1.0 if u.id % 2 == 0 else -1.0))
	u.pos = map.settle(u.pos + drift.limit_length(1.0) * 1.6 * DT)

## Where a hero with an order is walking or aiming, or zero.
func _heading_to(u: Unit) -> Vector2:
	if u.order == Unit.Order.IDLE:
		return Vector2.ZERO
	var on := u.path[u.path_i] - u.pos if u.path_i < u.path.size() else (u.target.pos - u.pos if u.target != null else Vector2.ZERO)
	return on.normalized() if on.length_squared() > 0.01 else Vector2.ZERO

func _ease_apart(u: Unit, pace: float) -> void:
	var push := Vector2.ZERO
	for v in u.touch:
		var o := u.pos - v.pos
		var need := u.radius + v.radius
		var d := o.length()
		if d >= need or not v.alive:
			continue
		if v.kind == Unit.Kind.TOWER or v.kind == Unit.Kind.CORE:
			# Stone does not give way.
			u.pos = map.settle(v.pos + (o / d if d > 0.01 else Vector2.DOWN) * need)
			continue
		need *= 0.94            # bodies may touch; pushing starts a little inside
		if d >= need or pace <= 0.0 or v.dash_left > 0.0 or t < u.squeeze_until:
			continue
		push += (o / d if d > 0.01 else Vector2.RIGHT.rotated(u.id * 2.4)) * (need - d)
	if push == Vector2.ZERO:
		return
	if u.kind == Unit.Kind.HERO:
		var aim := _heading_to(u)
		if aim != Vector2.ZERO:
			push = push.slide(aim)         # only ever sideways to where this hero is walking or aiming
	u.pos = map.settle(u.pos + (push * 0.3).limit_length(pace * DT))

func _update_camps() -> void:
	if tick % 30 != 0:
		return
	for i in camps.size():
		var c := camps[i]
		if c.unit == null and t >= c.at:
			var m := _new_unit(Unit.Kind.MONSTER, 2, map.clamp_walk(c.pos))
			var age := t / 60.0
			m.key = c.type
			m.camp = i
			m.home = m.pos
			match m.key:
				"siren":
					m.name = TownWords.say(map.town, "siren")
					m.max_hp = 3600 + 210 * age
					m.ad = 95 + 5 * age
					m.radius = 1.6
					m.armor = 25
					m.mr = 25
					m.atk_range = 2.6
				"mountain":
					m.name = TownWords.say(map.town, "mountain")
					m.max_hp = 5600 + 210 * age
					m.ad = 190 + 7 * age
					m.radius = 1.9
					m.armor = 60
					m.mr = 50
					m.atk_range = 3.0
				"gatto":
					m.max_hp = 1050 + 35 * age
					m.ad = 58 + 1.6 * age
					m.bounty = BOUNTY.gatto + age
					m.xp_value = 235 + 7 * age
					m.radius = 0.9
				"gabbiano":
					m.max_hp = 900 + 30 * age
					m.ad = 50 + 1.4 * age
					m.bounty = BOUNTY.gabbiano + age
					m.xp_value = 205 + 7 * age
					m.radius = 0.8
				"granchio":
					m.max_hp = 1150 + 37 * age
					m.ad = 42 + 1.25 * age
					m.armor = 30
					m.bounty = BOUNTY.granchio + age
					m.xp_value = 220 + 7 * age
					m.radius = 0.9
			var times := mini(c.beaten, TOUGHEST)
			m.level = 1 + times
			if c.side != 2:
				m.max_hp *= 1.0 + TOUGHER * times
				m.ad *= 1.0 + TOUGHER * times
				m.bounty *= 1.0 + RICHER * times
				m.xp_value *= 1.0 + RICHER * times
			else:                                    # the bosses have their own growth; each defeat adds a little
				m.max_hp *= 1.0 + 0.08 * times
				m.ad *= 1.0 + 0.05 * times
			m.hp = m.max_hp
			m.aspd = 0.65
			m.aspd_now = 0.65
			m.ms = 3.6
			m.sight = 0
			m.vis_mask = 0
			m.strings = 1                            # the second strike is already its own move
			c.unit = m
			monsters.append(m)
			if m.key == "siren" or m.key == "mountain":
				emit({"t": "spawn", "key": m.key})

func _update_monster(m: Unit) -> void:
	_status(m)
	if not m.alive or m.stunned(t):
		m.windup_target = null
		m.busy_until = -1.0             # a stun ends its move as well
		return
	if m == eel.unit:
		_swim(m)
		return
	if t < m.busy_until or t < m.dazed_until:
		return
	if m.windup_target != null:
		if t >= m.windup_end:
			_release_attack(m)
			if m.key == "mountain":
				for h in heroes:
					if h.alive and h.pos.distance_to(m.pos) < 5.0:
						damage(m, h, m.ad * 0.25, "magic", {})
		return
	var leash := 9.0
	if m.target != null and (not m.target.alive or m.target.inside != null or m.target.pos.distance_to(m.home) > leash):
		m.target = null
		for h in heroes:
			if h.alive and h.inside == null and h.pos.distance_to(m.pos) < 5.0 and h.last_combat > t - 2.0 and h.pos.distance_to(m.home) < leash:
				m.target = h
	if m.target == null:
		var d := m.home - m.pos
		if d.length() > 0.3:
			m.pos = map.settle(m.pos + d.normalized() * m.ms_now * DT)
			m.facing = d.normalized()
		if m.hp < m.max_hp and t - m.last_hurt > 2.0:
			m.hp = minf(m.max_hp, m.hp + m.max_hp * 0.12 * DT)
			if m.hp >= m.max_hp:
				m.great = 0
		return
	var to := m.target.pos - m.pos
	var l := to.length()
	if m.great < Threat.GREAT_AT.size() and Threat.GREAT.has(m.key) and m.hp_frac() < Threat.GREAT_AT[m.great] and t >= m.atk_ready - 0.3:
		m.great += 1
		_great(m, to / maxf(l, 0.01))
	elif m.strings >= Threat.EVERY - 1 and t >= m.atk_ready and l <= Threat.MOVES[m.key].from + m.target.radius:
		m.strings = 0
		_threaten(m, to / maxf(l, 0.01))
	elif l <= attack_reach(m, m.target):
		if t >= m.atk_ready:
			m.strings += 1
			_start_attack(m, m.target)
	elif not m.rooted(t):
		m.pos = map.settle(m.pos + to / l * m.ms_now * DT)
		m.facing = to / l

func _update_eel() -> void:
	if eel.unit != null or t < eel.at:
		return
	eel.line = rng.randi_range(0, map.taxi_ways.size() - 1)
	var c := map.taxi_ways[eel.line]
	var home := c.sample_baked(c.get_baked_length() * 0.5)
	if heroes.any(func(h: Unit) -> bool: return h.alive and h.pos.distance_to(home) < 9.0):      # not between somebody's feet
		eel.at = t + 2.0
		return
	var m := _new_unit(Unit.Kind.MONSTER, 2, home)
	m.key = "capitone"
	m.name = TownWords.say(map.town, "capitone")
	m.home = m.pos
	m.max_hp = 760.0 + 60.0 * t / 60.0             # more than one slipper
	m.hp = m.max_hp
	m.radius = 0.7
	m.bounty = 60.0 + t / 60.0
	m.xp_value = 130.0 + 6.0 * t / 60.0
	m.ms = EEL_FLEES
	m.vis_mask = 0
	eel.since = t
	eel.unit = m
	eel.way = 1.0 if rng.randf() < 0.5 else -1.0
	eel.burst = -1.0
	eel.rest = -1.0
	monsters.append(m)
	emit({"t": "eel_up", "u": m})

func _swim(m: Unit) -> void:
	m.target = null              # it bites nobody back
	if t - m.last_hurt > 9.0:
		m.hp = minf(m.max_hp, m.hp + m.max_hp * 0.04 * DT)
	if m.rooted(t):
		return
	var c := map.taxi_ways[eel.line]
	var s := c.get_closest_offset(m.pos)
	var near: Unit = null
	for h in heroes:
		if h.alive and h.inside == null and h.pos.distance_to(m.pos) < (near.pos.distance_to(m.pos) if near else 8.0):
			near = h
	if near and t >= eel.rest and (t - m.last_hurt < 2.0 or near.pos.distance_to(m.pos) < 3.2):
		eel.burst = t + EEL_BURST * lerpf(0.4, 1.0, m.hp_frac())
		eel.rest = eel.burst + EEL_BREATH
		var off := s - c.get_closest_offset(near.pos)
		eel.way = signf(off) if absf(off) > 0.1 else eel.way
		emit({"t": "eel_flees", "u": m})
	var fleeing: bool = t < eel.burst
	var long := c.get_baked_length()
	if not fleeing and (s > long - 1.0 and eel.way > 0.0 or s < 1.0 and eel.way < 0.0):
		eel.way = -eel.way
	var ahead := c.sample_baked(clampf(s + eel.way * 0.8, 0.0, long))
	var to := ahead - m.pos
	if to.length() < 0.05:
		return                  # the end of its water: here it can be had
	m.facing = to.normalized()
	m.pos = map.settle(m.pos + m.facing * minf(to.length(), (EEL_FLEES if fleeing else EEL_PACE) * m.ms_now / m.ms * DT))

func _eel_caught(killer: Unit, v: Unit) -> void:
	eel.unit = null
	eel.caught += 1
	eel.at = t + EEL_AGAIN * (0.6 if quick else 1.0)
	if killer == null or killer.team > 1:
		return
	slippery[killer.team] = t + SLIPPERY
	if killer.kind == Unit.Kind.HERO:
		_gain_gold(killer, v.bounty)
		emit({"t": "gold", "u": killer, "amount": v.bounty * gain, "pos": v.pos})
	_share_xp(killer.team, v.pos, v.xp_value)
	emit({"t": "eel", "u": killer, "team": killer.team})

## An animal announces its own move.
func _threaten(m: Unit, dir: Vector2) -> void:
	var a: Dictionary = Threat.MOVES[m.key]
	var who: Array[Unit] = [m.target]
	if a.has("many"):
		var near := heroes.filter(func(h: Unit) -> bool: return h.alive and h.inside == null and h != m.target and h.pos.distance_to(m.pos) < a.from + 1.0)
		near.sort_custom(func(x: Unit, y: Unit) -> bool: return x.pos.distance_squared_to(m.pos) < y.pos.distance_squared_to(m.pos))
		for h: Unit in near.slice(0, int(a.many) - 1):
			who.append(h)
	for v in who:
		var th := Threat.new()
		th.id = next_id
		next_id += 1
		th.src = m
		th.move = a
		th.shape = a.shape
		th.dir = dir
		th.r = a.r
		th.wide = a.get("wide", 0.0)
		th.pos = v.pos if a.shape == Threat.Shape.RING else m.pos
		th.born = t
		th.at = t + a.wind
		th.from = m.pos
		th.to = m.pos
		if m.key == "gatto":
			th.to = _open_way(m.pos, map.settle(th.pos))
		elif m.key == "gabbiano":
			th.to = _open_way(m.pos, m.pos + dir * th.r)
		threats.append(th)
	m.facing = dir
	m.busy_until = t + a.wind + DT * 0.5
	m.atk_ready = t + a.wind + 0.55
	emit({"t": "threat", "u": m, "wind": a.wind})

func _great(m: Unit, dir: Vector2) -> void:
	var a: Dictionary = Threat.GREAT[m.key]
	var rays: int = a.get("rays", 1)
	var rounds := 2 if a.has("again") else 1
	for k in rounds:
		for i in rays:
			var th := Threat.new()
			th.id = next_id
			next_id += 1
			th.src = m
			th.move = a
			th.great = true
			th.last = k == rounds - 1 and i == rays - 1
			th.shape = a.shape
			th.dir = dir.rotated(TAU * (i + 0.5 * k) / rays)
			th.r = a.r
			th.wide = a.get("wide", 0.0)
			th.inner = a.get("inner", 0.0)
			th.pos = m.pos
			th.born = t + k * float(a.get("again", 0.0))
			th.at = th.born + a.wind
			th.from = m.pos
			th.to = m.pos
			threats.append(th)
	m.great_hits = 0
	m.facing = dir
	m.strings = 0
	m.busy_until = threats[-1].at + DT * 0.5
	m.atk_ready = m.busy_until + 0.55
	emit({"t": "threat", "u": m, "wind": a.wind, "great": true})

## As far from here to there as there is open ground.
func _open_way(from: Vector2, to: Vector2) -> Vector2:
	var out := from
	var n := maxi(1, ceili(from.distance_to(to) / 0.4))
	for i in range(1, n + 1):
		var p := from.lerp(to, float(i) / n)
		if map.room(p) < 0.4:
			break
		out = p
	return out

func _update_threats() -> void:
	var over := false
	for th in threats:
		var m := th.src
		if not m.alive or m.busy_until < 0.0:         # beaten or stunned before it came to that
			th.at = -1.0
			over = true
			continue
		if th.to != th.from and t > th.at - Threat.LEAP:
			m.pos = th.from.lerp(th.to, clampf(1.0 - (th.at - t) / Threat.LEAP, 0.0, 1.0))
		if t < th.at:
			continue
		over = true
		var a := th.move
		var hurt := 0
		for h in heroes:
			if h.alive and h.inside == null and th.hits(h.pos, h.radius) and damage(m, h, m.ad * a.hit, a.get("type", "phys"), {"threat": true}) > 0.0:
				hurt += 1
				if a.has("root") and h.alive:
					add_effect(h, Unit.Fx.ROOT, a.root, 1.0, m)
				if a.has("stun") and h.alive:
					add_effect(h, Unit.Fx.STUN, a.stun, 1.0, m)
		if th.great:
			m.great_hits += hurt
			if th.last:          # the more of them it has missed, the longer it is out of breath; half of them hit, and it is not at all
				var near := heroes.filter(func(h: Unit) -> bool: return h.alive and h.inside == null and h.pos.distance_to(m.pos) < th.r + h.radius).size()
				var chances := maxi(maxi(near, 1) * (2 if a.has("again") else 1), m.great_hits)
				var missed := 1.0 - float(m.great_hits) / chances
				if missed > 0.5:
					m.dazed_until = t + Threat.DAZED * 1.5 * (missed * 2.0 - 1.0)
		elif hurt == 0 and not a.has("many"):
			m.dazed_until = t + Threat.DAZED
		th.at = -1.0
		emit({"t": "landed", "u": m, "pos": th.pos if a.shape == Threat.Shape.RING else m.pos, "r": th.r, "hurt": hurt, "great": th.great, "last": th.last})
	if over:
		threats = threats.filter(func(x: Threat) -> bool: return x.at > 0.0)

func _update_structure(s: Unit) -> void:
	if tick % 30 == 0 and s.kind == Unit.Kind.CORE and t - s.last_hurt > 8.0:
		s.hp = minf(s.max_hp, s.hp + s.hreg)
	s.dmg_rate *= 0.965
	if s.kind == Unit.Kind.CORE:
		return
	if s.windup_target != null:
		if t >= s.windup_end:
			if s.windup_target.kind == Unit.Kind.HERO:
				_release_attack(s)
				s.heat += 1
			else:
				_release_attack(s)
		return
	if s.target != null and (not s.target.alive or s.target.pos.distance_to(s.pos) > TOWER_RANGE + s.target.radius or not sees(s.team, s.target) or t < s.target.paper):
		s.target = null
		s.heat = 0
	if s.target == null and t >= s.next_scan:
		s.next_scan = t + 0.2
		var bd := TOWER_RANGE
		for m in minions:
			if m.alive and m.team != s.team:
				var d := m.pos.distance_to(s.pos)
				if d < bd:
					bd = d
					s.target = m
		if s.target == null:
			for h in heroes:
				if h.alive and h.team != s.team and h.inside == null and t >= h.paper:
					var d := h.pos.distance_to(s.pos)
					if d < bd:
						bd = d
						s.target = h
	if s.target != null and t >= s.atk_ready:
		_start_attack(s, s.target)

# ---------------------------------------------------------------- vision

## Scooters take the short cut across all three lanes. They stop for nobody; anyone in the way is sent spinning.
func _update_traffic() -> void:
	if t >= traffic_at - TRAFFIC_WARN and not horned:
		horned = true
		emit({"t": "horn"})
	if t >= traffic_at:
		traffic_at += TRAFFIC_EVERY
		horned = false
		for side in 2:
			for i in 3:
				scooters.append({"id": next_id, "side": side, "s": -7.0 * i, "pos": map.shortcuts[side].sample_baked(0.0), "dir": Vector2.DOWN, "hit": []})
				next_id += 1
	if scooters.is_empty():
		return
	for sc in scooters:
		sc.s += SCOOTER_PACE * DT
		if sc.s < 0.0:
			continue
		var p := map.shortcuts[sc.side].sample_baked(sc.s)
		if sc.s > 0.5:
			sc.dir = (p - sc.pos).normalized()
		sc.pos = p
		for u in heroes:
			_bump(sc, u)
		for u in minions:
			_bump(sc, u)
	scooters = scooters.filter(func(sc: Dictionary) -> bool: return sc.s < map.shortcuts[sc.side].get_baked_length())

func _bump(sc: Dictionary, u: Unit) -> void:
	if not u.alive or u.dash_left > 0.0:
		return
	var o: Vector2 = u.pos - sc.pos
	var r := SCOOTER_R + u.radius
	if o.length_squared() > r * r or sc.hit.has(u.id):
		return
	sc.hit.append(u.id)
	if u.key == "nunzia":                 # one of their own: they give her a tow
		add_effect(u, Unit.Fx.HASTE, 2.5, 0.3, u)
		emit({"t": "tow", "u": u})
		return
	var side: Vector2 = sc.dir.orthogonal()
	if side.dot(o) < 0.0:
		side = -side
	var hurt := 30.0 + u.max_hp * (0.04 if u.kind == Unit.Kind.HERO else 0.15)
	damage(null, u, minf(hurt, u.hp - 1.0), "true", {})      # it never finishes anyone off
	shove(u, side * 1.9 + sc.dir * 0.8, 0.35)
	emit({"t": "bonk", "u": u, "pos": sc.pos})

func _brew(l: Dictionary, dt: float) -> void:
	if l.team < 0:
		l.cups = 0
		return
	var fast := false
	for h in heroes:
		if not h.alive or h.team != l.team:
			continue
		var d := h.pos.distance_to(l.pos)
		fast = fast or h.passive() == "kindle" and d < 6.0
		if d < 2.4 and l.cups > 0 and t >= h.coffee_at and (h.hp < h.max_hp * 0.75 or h.mana < h.max_mana * 0.4):
			l.cups -= 1
			h.coffee_at = t + COFFEE_WAIT
			var good := 1.0
			if l.paid >= 0 and l.paid != h.id:             # somebody has paid for this one, no matter for which side
				good = PAID_BETTER
				for o in heroes:
					if o.id == l.paid:
						_gain_gold(o, PAID_THANKS)
						emit({"t": "paid_drunk", "u": h, "by": o, "pos": l.pos})
				l.paid = -1
			heal(h, h, (40.0 + h.max_hp * 0.08) * good, false)
			h.mana = minf(h.max_mana, h.mana + h.max_mana * 0.10 * good)
			add_effect(h, Unit.Fx.HASTE, 3.0, 0.2, h)
			emit({"t": "coffee", "u": h, "pos": l.pos})
			if l.paid < 0 and h.gold >= PAID_PRICE:        # and leaves one for whoever comes next
				h.gold -= PAID_PRICE
				l.paid = h.id
				emit({"t": "paid_left", "u": h, "pos": l.pos})
	if l.cups < CAFE_CUPS:
		l.brewed += dt * (2.0 if fast else 1.0)
		if l.brewed >= CAFE_BREW:
			l.brewed = 0.0
			l.cups += 1
	else:
		l.brewed = 0.0

func _update_cafes(dt: float) -> void:
	for i in cafes.size():
		var l := cafes[i]
		if l.team >= 0 and t >= l.until:
			l.team = -1
			emit({"t": "cafe_out", "i": i})
		_brew(l, dt)
		var near := [null, null]
		for h in heroes:
			if h.alive and h.pos.distance_to(l.pos) < 2.4:
				near[h.team] = h
		var who := -1
		if near[0] and not near[1]:
			who = 0
		elif near[1] and not near[0]:
			who = 1
		if who >= 0 and (l.team != who or l.until - t < CAFE_BURN * 0.5):
			if l.by != who:
				l.by = who
				l.progress = 0.0
			l.progress += dt
			if l.progress >= CAFE_TIME:
				if l.team != who:
					l.cups = 1
					l.brewed = 0.0
				l.team = who
				l.until = t + CAFE_BURN
				l.progress = 0.0
				_gain_gold(near[who], 20.0)
				gain_xp(near[who], 25.0)
				emit({"t": "cafe", "i": i, "team": who, "u": near[who]})
		else:
			l.progress = maxf(0.0, float(l.progress) - dt)

## The neighbourhood lottery: a crier calls a number and a place, and the side that holds the table wins what the number means.
func _update_lotto(dt: float) -> void:
	if lotto.lane < 0:
		if t >= lotto.at - LOTTO_WARN:
			lotto.lane = rng.randi_range(0, 2)
			lotto.n = LOTTO_NUMBERS[rng.randi_range(0, LOTTO_NUMBERS.size() - 1)]
			lotto.by = -1
			lotto.progress = 0.0
			emit({"t": "lotto_call", "n": lotto.n, "lane": lotto.lane})
		return
	if not lotto.open:
		if t >= lotto.at:
			lotto.open = true
			table = _body(map.lotto_spots[lotto.lane] + LOTTO_TABLE, LOTTO_BODY)
			bars.append(table)
			emit({"t": "lotto_open", "n": lotto.n, "lane": lotto.lane})
		return
	var near := [null, null]
	for h in heroes:
		if h.alive and h.pos.distance_to(map.lotto_spots[lotto.lane]) < LOTTO_R:
			near[h.team] = h
	if near[0] and near[1]:
		return                                     # nobody gives way, nothing is drawn
	var who := 0 if near[0] else (1 if near[1] else -1)
	if who < 0:
		lotto.progress = maxf(0.0, float(lotto.progress) - dt)
	else:
		if lotto.by != who:
			lotto.by = who
			lotto.progress = 0.0
		lotto.progress += dt
		if lotto.progress >= LOTTO_TIME:
			_lotto_prize(who, lotto.n)
			emit({"t": "lotto_won", "n": lotto.n, "lane": lotto.lane, "team": who, "u": near[who]})
			_lotto_over()
			return
	if t >= lotto.at + LOTTO_STAYS and lotto.progress <= 0.0:
		emit({"t": "lotto_gone", "n": lotto.n, "lane": lotto.lane})
		_lotto_over()

func _lotto_over() -> void:
	if table != null:
		table.alive = false
		bars.erase(table)
		table = null
	lotto.lane = -1
	lotto.open = false
	lotto.at += LOTTO_EVERY * (0.7 if quick else 1.0)

func _lotto_prize(team: int, n: int) -> void:
	match n:
		46:
			for h in heroes:
				if h.team == team:
					_gain_gold(h, LOTTO_GOLD)
					emit({"t": "gold", "u": h, "amount": LOTTO_GOLD * gain, "pos": h.pos})
		52:
			for h in heroes:
				if h.team == team and h.alive:
					heal(h, h, h.max_hp * 0.30, false)
					h.mana = minf(h.max_mana, h.mana + h.max_mana * 0.30)
		22:
			mad_until[team] = t + LOTTO_MAD
			for h in heroes:
				if h.team == team and h.alive:
					add_effect(h, Unit.Fx.HASTE, LOTTO_MAD, 0.12, h)
					add_effect(h, Unit.Fx.ASPD, LOTTO_MAD, 0.20, h)
		90:
			fear_until[1 - team] = t + LOTTO_FEAR

## Somebody on the channel wants a pizza. Whoever passes their own kitchen meanwhile carries a hot one; the first at the boat gets the tip.
func basket_spot(pair: int, side: int) -> Vector2:
	return map.basket_houses[pair][side] + Vector2(0, 1.45)

## Something warm in a basket on a rope, one on each half of the city. Whoever comes first takes it, from either side.
func _update_baskets() -> void:
	if baskets.pair < 0:
		if t >= baskets.at and not map.basket_houses.is_empty():
			baskets.pair = rng.randi_range(0, map.basket_houses.size() - 1)
			baskets.left = [true, true]
			baskets.until = t + BASKET_STAYS
			emit({"t": "basket_down", "pair": baskets.pair})
		return
	for side in 2:
		if not baskets.left[side]:
			continue
		var first: Unit = null
		var d := BASKET_R
		for h in heroes:
			var far := h.pos.distance_to(basket_spot(baskets.pair, side))
			if h.alive and far < d:
				d = far
				first = h
		if first:
			baskets.left[side] = false
			heal(first, first, 50.0 + first.max_hp * 0.10, false)
			first.mana = minf(first.max_mana, first.mana + first.max_mana * 0.12)
			_gain_gold(first, BASKET_GOLD)
			watch[baskets.pair * 2 + side].merge({"team": first.team, "until": t + WATCH_FOR, "told": {}}, true)
			emit({"t": "basket_taken", "pair": baskets.pair, "side": side, "u": first})
	if t >= baskets.until or not baskets.left[0] and not baskets.left[1]:
		baskets.pair = -1
		baskets.at += BASKET_EVERY * (0.7 if quick else 1.0)

## Whoever sneaks past below is called out, once. In the streets everybody can see for themselves.
func _update_watch() -> void:
	for i in watch.size():
		var x: Dictionary = watch[i]
		if x.team < 0:
			continue
		if t >= x.until:
			x.team = -1
			continue
		for h in heroes:
			if h.team == x.team or not h.alive or h.inside != null or (h.vis_mask >> int(x.team)) & 1 == 0 or not _watched(x, h.pos) or not _off_the_street(h.pos):
				continue
			if t - x.told.get(h.id, -99.0) > WATCH_AGAIN:
				emit({"t": "called_out", "i": i, "u": h, "team": x.team, "pos": h.pos})
			x.told[h.id] = t

## Birds in the alleys. Whoever walks through them puts them up, and both sides see them over the roofs, though not who it was. So does
## whatever is thrown among them. One can walk round them, or pass underneath.
const FLOCK_R := 2.3
const FLOCK_BACK := 20.0
const FLOCK_CALM := 6.0
const FLOCK_TOLD := 30.0           # somebody of that side has to be this near, or nobody looks up
var flocks: Array[Dictionary] = []      # {pos, away, up: when they last flew, team: who did it, told: which side noticed, from: the way they go}

## The animal of the blue floors leaves over the roofs, and that is seen just the same: quick feet, but not in secret.
var fled := {"pos": Vector2.ZERO, "up": -99.0, "team": -1, "told": [false, false]}

func _over_the_roofs(v: Unit, by: Unit) -> void:
	fled = {"pos": v.pos, "up": t, "team": by.team, "told": [false, false]}
	for side in 2:
		fled.told[side] = heroes.any(func(h: Unit) -> bool: return h.team == side and h.alive and h.pos.distance_to(v.pos) < FLOCK_TOLD)
	v.seen_off = int(fled.told[0]) + 2 * int(fled.told[1])
	emit({"t": "fled", "pos": v.pos, "team": by.team, "u": by, "v": v, "told": fled.told})

func _update_flocks() -> void:
	for i in flocks.size():
		var f: Dictionary = flocks[i]
		if f.away:
			if t - f.up > FLOCK_BACK and not _stirs(f.pos, FLOCK_CALM).has("team"):
				f.away = false
			continue
		var who := _stirs(f.pos, FLOCK_R)
		if who.has("team"):
			f.merge({"away": true, "up": t, "team": who.team, "from": (f.pos - who.pos).normalized() if f.pos.distance_to(who.pos) > 0.1 else Vector2.RIGHT}, true)
			for side in 2:
				f.told[side] = heroes.any(func(h: Unit) -> bool: return h.team == side and h.alive and h.pos.distance_to(f.pos) < FLOCK_TOLD)
			emit({"t": "flock", "i": i, "pos": f.pos, "team": f.team, "u": who.u})

## The first hero, or thing thrown by one, this close to p: {team, pos, u}.
func _stirs(p: Vector2, r: float) -> Dictionary:
	for h in heroes:
		if h.alive and h.inside == null and h.pos.distance_to(p) < r:
			return {"team": h.team, "pos": h.pos, "u": h}
	for s in shots:
		if not s.dead and s.homing == null and s.pos.distance_to(p) < 1.5:
			return {"team": s.team, "pos": s.pos, "u": null}
	for z in zones:
		if not z.dead and z.pos.distance_to(p) < z.radius:
			return {"team": z.team, "pos": z.pos, "u": null}
	return {}

func _watched(x: Dictionary, p: Vector2) -> bool:
	return p.distance_to(x.pos) < WATCH_SIGHT and map.built_over(x.pos, p) < WATCH_OVER

## What she sees off the streets, by the metre: it never changes.
func _in_her_view(i: int) -> Dictionary:
	if not _views.has(i):
		var cells := {}
		var c: Vector2 = watch[i].pos
		for y in range(maxi(0, int(c.y - WATCH_SIGHT)), mini(GameMap.H, int(c.y + WATCH_SIGHT) + 1)):
			for x in range(maxi(0, int(c.x - WATCH_SIGHT)), mini(GameMap.W, int(c.x + WATCH_SIGHT) + 1)):
				var p := Vector2(x + 0.5, y + 0.5)
				if map.walkable(p) and _off_the_street(p) and _watched(watch[i], p):
					cells[Vector2i(x, y)] = true
		for one: Vector2i in cells.keys():             # and a metre more, for whoever wants to be sure
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if map.walkable(Vector2(one + d) + Vector2(0.5, 0.5)):
					cells[one + d] = true
		_views[i] = cells
	return _views[i]
var _views := {}

## Whether a rival grandmother would call out whoever walks from a along this way. Her towel hangs there for all to see.
func overlooked(team: int, a: Vector2, way: PackedVector2Array) -> bool:
	return _crosses(a, way, _shy(team))

## The square metres a visitor of this side does better without: what rival grandmothers see, and birds that sit near where they are going.
func _shy(team: int, near := Vector2.INF) -> Dictionary:
	var out := {}
	for k in watch.size():
		if watch[k].team == 1 - team:
			out.merge(_in_her_view(k))
	for f in flocks:
		if not f.away and near != Vector2.INF and f.pos.distance_to(near) < FLOCK_TOLD:
			for y in range(-3, 4):
				for x in range(-3, 4):
					var c := Vector2i(f.pos) + Vector2i(x, y)
					if (Vector2(c) + Vector2(0.5, 0.5)).distance_to(f.pos) < FLOCK_R + 0.6:
						out[c] = true
	return out

func _crosses(a: Vector2, way: PackedVector2Array, shy: Dictionary) -> bool:
	var from := a
	for to in way:
		var n := maxi(1, ceili(from.distance_to(to) * 1.5))
		for i in range(1, n + 1):
			if shy.has(Vector2i(from.lerp(to, float(i) / n))):
				return true
		from = to
	return false

## Whether u would be called out, or put up birds, on the way to p, and the way round, corner by corner, if there is one less than `extra` metres longer.
func quiet_way(u: Unit, p: Vector2, extra := 14.0) -> Dictionary:
	var shy := _shy(u.team, p)
	if shy.is_empty():
		return {"seen": false, "way": PackedVector2Array()}
	var plain := map.find_path(u.team, u.pos, p, true)
	if not _crosses(u.pos, plain, shy):
		return {"seen": false, "way": PackedVector2Array()}
	var raw := map.path_around(u.team, u.pos, p, shy)
	var out := PackedVector2Array()
	var from := u.pos
	var i := 0
	while i < raw.size():
		var j := mini(i + 24, raw.size() - 1)
		while j > i and not (map.open_way(u.team, from, raw[j]) and not _crosses(from, [raw[j]], shy)):
			j = maxi(i, j - 3)
		out.append(raw[j])
		from = raw[j]
		i = j + 1
	if out.is_empty() or _crosses(u.pos, out, shy) or GameMap.way_long(u.pos, out) > GameMap.way_long(u.pos, plain) + extra:
		return {"seen": true, "way": PackedVector2Array()}
	return {"seen": true, "way": out}

## Where the boat is now.
func taxi_at(x: Dictionary) -> Vector2:
	return map.taxi_ways[x.line].sample_baked(x.s)

## Which water taxi would get someone there sooner than their own feet, or -1.
func taxi_for(u: Unit, p: Vector2) -> int:
	var walk := (u.pos.distance_to(p) * 1.15 + map.wet_way(u.pos, p) * (1.0 / GameMap.WADE - 1.0)) / maxf(1.0, u.ms)
	for x: Dictionary in taxis:
		if x.end < 0 or t < x.ready - 1.0 or x.rider != null:
			continue
		var c := map.taxi_ways[x.line]
		var far := c.get_baked_length()
		var here := u.pos.distance_to(map.taxi_stop(x.line, x.end))
		var there := map.taxi_stop(x.line, 1 - x.end).distance_to(p)
		if here < 16.0 and there < 30.0 and (here + there) * 1.1 / maxf(1.0, u.ms) + far / TAXI_PACE + TAXI_BOARD + 3.0 < walk:
			return x.line
	return -1

## Which pair of wells would get someone there sooner than their own feet, or -1.
func well_for(u: Unit, p: Vector2) -> int:
	var pace := 1.1 / maxf(1.0, u.ms)
	for i in wells.size():
		var x: Dictionary = wells[i]
		var near := 0 if u.pos.distance_to(x.ends[0]) < u.pos.distance_to(x.ends[1]) else 1
		var here := u.pos.distance_to(x.ends[near]) * pace
		if x.who == null and t + here > x.ready and t - u.last_hurt > WELL_CALM and here + WELL_BOARD + WELL_DOWN + x.ends[1 - near].distance_to(p) * pace + 1.5 < u.pos.distance_to(p) * pace:
			return i
	return -1

## How many seconds it is to there, through the wells if that is quicker.
func trip(u: Unit, p: Vector2) -> float:
	var i := well_for(u, p)
	if i < 0:
		return u.pos.distance_to(p) / maxf(1.0, u.ms_now)
	var e: Array = wells[i].ends
	var near := 0 if u.pos.distance_to(e[0]) < u.pos.distance_to(e[1]) else 1
	return (u.pos.distance_to(e[near]) + e[1 - near].distance_to(p)) / maxf(1.0, u.ms_now) + WELL_BOARD + WELL_DOWN

func _update_wells() -> void:
	for i in wells.size():
		var x: Dictionary = wells[i]
		if x.who != null:
			if t >= x.until or x.who.inside != x.who:
				x.out = t
				x.ready = t + WELL_REST
				emit({"t": "well_out", "u": x.who, "pos": x.ends[x.to]})
				x.who = null
			continue
		if t < x.ready:
			continue
		var first: Unit = null
		for h in heroes:
			if h.hail == WELL_HAIL + i and h.alive and minf(h.pos.distance_to(x.ends[0]), h.pos.distance_to(x.ends[1])) < WELL_R and (first == null or h == x.next) and can_act(h) and t - h.last_hurt > WELL_CALM and h.push_until < t:
				first = h
		x.board = x.board + DT if first != null and x.next == first else 0.0
		x.next = first
		if first == null:
			continue
		x.at = 0 if first.pos.distance_to(x.ends[0]) < WELL_R else 1
		if x.board < WELL_BOARD:
			continue
		x.board = 0.0
		x.next = null
		x.who = first
		x.to = 1 - x.at
		x.until = t + WELL_DOWN
		first.hail = -1
		first.path.clear()
		first.order = Unit.Order.IDLE
		first.order_at = t
		first.target = null
		_cancel_windup(first)
		first.below = true
		first.inside = first
		first.inside_until = x.until
		first.drop_from = first.pos
		first.drop_to = x.ends[x.to]
		first.drop_since = t
		first.push = Vector2.ZERO
		shoved.erase(first)
		emit({"t": "well", "u": first, "pos": x.ends[x.at], "to": x.ends[x.to]})

func _update_taxis() -> void:
	for x: Dictionary in taxis:
		var far := map.taxi_ways[x.line].get_baked_length()
		var u: Unit = x.rider
		if u != null and (not u.alive or u.stunned(t) or u.push_until > t or u.dash_left > 0.0 or u.pos.distance_to(taxi_at(x)) > 0.6):
			_leave_taxi(x, true)
			u = null
		if x.end < 0:
			var goal := far if x.to == 1 else 0.0
			var left := absf(goal - x.s)
			var from_shore := minf(minf(x.s, far - x.s), left)
			x.s = move_toward(x.s, goal, TAXI_PACE * clampf(0.35 + from_shore * 0.35, 0.35, 1.0) * DT)
			if u != null:
				u.pos = taxi_at(x)
			if is_equal_approx(x.s, goal):
				x.end = x.to
				x.ready = t + TAXI_REST
				x.since = t
				if u != null:
					_leave_taxi(x, false)
			continue
		if t < x.ready:
			continue
		var first: Unit = null
		var called := false
		for h in heroes:
			if h.hail != x.line or not h.alive:
				continue
			if h.pos.distance_to(map.taxi_stop(x.line, x.end)) < TAXI_R:
				if (first == null or h == x.get("next")) and can_act(h) and t - h.last_hurt > TAXI_CALM and h.push_until < t:
					first = h
			elif h.pos.distance_to(map.taxi_stop(x.line, 1 - x.end)) < TAXI_R + 4.0:
				called = true
		if first != null:
			x.board = x.board + DT if x.get("next") == first else 0.0
			x["next"] = first
			if x.board >= TAXI_BOARD:
				x.rider = first
				x.board = 0.0
				first.boat = x.line
				first.hail = -1
				first.path.clear()
				first.order = Unit.Order.IDLE
				first.order_at = t
				first.target = null
				_cancel_windup(first)
				first.pos = taxi_at(x)
				_send_taxi(x)
			continue
		x.board = 0.0
		x["next"] = null
		if called or x.end == 1 and t - x.since > TAXI_BACK:
			_send_taxi(x)

func _send_taxi(x: Dictionary) -> void:
	x.to = 1 - x.end
	x.end = -1
	emit({"t": "taxi", "line": x.line, "u": x.rider, "to": x.to, "pos": taxi_at(x)})

## Out of the boat: onto the steps at the end of the ride, or into the water on the way.
func _leave_taxi(x: Dictionary, wet: bool) -> void:
	var u: Unit = x.rider
	x.rider = null
	if u == null:
		return
	u.boat = -1
	if not u.alive:
		return
	if wet:
		if u.dash_left <= 0.0:
			u.pos = map.settle(u.pos)
	else:
		u.pos = map.settle(map.taxi_stop(x.line, x.end))
		if u.order in [Unit.Order.MOVE, Unit.Order.AMOVE] and u.goal.distance_to(u.pos) > 0.5:
			_path_to(u, u.goal, false)       # an order given on board is carried out on land
	emit({"t": "taxi_off", "u": u, "wet": wet, "pos": u.pos, "line": x.line})

func _update_order() -> void:
	if order.spot < 0:
		if t >= order.at:
			order.spot = rng.randi_range(0, map.order_spots.size() - 1)
			order.until = t + ORDER_STAYS
			emit({"t": "order", "spot": order.spot})
		return
	var first: Unit = null
	var bd := ORDER_R
	for h in heroes:
		if not h.alive:
			continue
		if not h.pizza and h.pos.distance_to(map.core[h.team]) < KITCHEN_R:
			h.pizza = true
			emit({"t": "order_box", "u": h, "spot": order.spot})
		elif h.pizza:
			var d := h.pos.distance_to(map.order_spots[order.spot])
			if d < bd:
				bd = d
				first = h
	if first:
		for h in heroes:
			if h.team == first.team:
				var tip := ORDER_TIP if h == first else ORDER_SHARE
				_gain_gold(h, tip)
				emit({"t": "gold", "u": h, "amount": tip * gain, "pos": h.pos})
		gain_xp(first, 60.0)
		emit({"t": "order_done", "u": first, "team": first.team, "spot": order.spot})
	elif t >= order.until:
		emit({"t": "order_gone", "spot": order.spot})
	else:
		return
	order.spot = -1
	order.at += ORDER_EVERY * (0.7 if quick else 1.0)
	for h in heroes:
		h.pizza = false

func _update_vision(team: int) -> void:
	var bit := 1 << team
	var eyes: Array[Unit] = []
	for h in heroes:
		if h.team == team and h.alive and not h.below:
			eyes.append(h)
	for s in structures:
		if s.team == team and s.alive:
			eyes.append(s)
	# One or two minions per clump are enough to light up a wave.
	for l in 3:
		var arr: Array = lane_minions[l][team]
		var last := Vector2(-99, -99)
		for m: Unit in arr:
			if m.alive and m.pos.distance_squared_to(last) > 4.0:
				eyes.append(m)
				last = m.pos
	for lst: Array in [heroes, minions, monsters]:
		for v: Unit in lst:
			if not v.alive or v.team == team:
				continue
			var seen := t < v.reveal_until and _near_any(eyes, v.pos, 14.0)
			if not seen and (v.unseen or t < v.slip_until):
				seen = _near_any(eyes, v.pos, RUMOUR_NEAR)
			elif not seen:
				seen = point_visible(team, v.pos, eyes)
			if seen:
				v.vis_mask |= bit
			else:
				_lose_sight(v, team)

func _near_any(eyes: Array[Unit], p: Vector2, r: float) -> bool:
	for e in eyes:
		if e.pos.distance_to(p) < r:
			return true
	return false

func point_visible(team: int, p: Vector2, eyes: Array[Unit]) -> bool:
	var patch := hides(p)
	for e in eyes:
		var d := e.pos.distance_squared_to(p)
		if d > e.sight * e.sight:
			continue
		if patch != 0 and map.reed_at(e.pos) != patch and d > 2.0:
			continue
		if d < 4.0 or map.clear_line(e.pos, p):
			return true
	if patch == 0:
		for l in cafes:
			if l.team == team and p.distance_to(l.pos) < CAFE_SIGHT and map.clear_line(l.pos, p):
				return true
		for x in watch:
			if x.team == team and _watched(x, p):
				return true
	return false
