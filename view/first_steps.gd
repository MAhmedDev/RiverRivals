class_name FirstSteps extends RefCounted
## The first match of a new player: five small things to do, one card at a time. A card goes when the thing has been DONE, not when it has been
## read, and whoever already knows it never sees the card. Looks at the match, changes nothing in it. Remembered in the settings ("taught").
const LAST := 240.0      # after four minutes the game stops teaching

var game: MatchView
var at := 0              # which card, 5: all done
var age := 0.0           # how long this one has been up
var done := -1.0         # seconds since it was done: the tick stays for a moment
var place := Vector2.INF    # where the arrow points, in the world
var _learnt := -1        # the ability they can use

func on() -> bool:
	return at < 5 and game.me != null and game.me.is_player and game.world.yard == null and game.hud.result < 0 and game.intro <= 0.0 \
		and game.settings.get("hints", true) and not game.settings.get("taught", int(game.settings.get("played", 0)) > 0)

func stop() -> void:
	at = 5
	place = Vector2.INF
	game.settings["taught"] = true

func again() -> void:
	at = 0
	age = 0.0
	done = -1.0
	game.settings["taught"] = false

func lane() -> int:
	return maxi(1, Heroes.ROLE_LANE[Heroes.DB[game.me.key].role]) if Heroes.DB[game.me.key].role == "alleys" else Heroes.ROLE_LANE[Heroes.DB[game.me.key].role]

func _has_done() -> bool:
	var u := game.me
	match at:
		0: return not u.items.is_empty()
		1: return u.ranks.max() > 0
		2: return u.cs > 0 or place == Vector2.INF or u.pos.distance_to(place) < 9.0
		3: return u.cs >= 2
	for i in 4:
		if u.cd[i] > game.world.t:
			return true
	return false

func tick(dt: float) -> void:
	if not on():
		return
	var u := game.me
	if game.world.t > LAST:
		stop()
		return
	if done >= 0.0:
		done += dt
		if done > 0.9:
			done = -1.0
			age = 0.0
			at += 1
			place = Vector2.INF
			if at == 5:
				stop()
		return
	_look(u)
	if _has_done():
		if age < 0.3:           # they knew: straight on to the next one
			at += 1
			age = 0.0
			place = Vector2.INF
			if at == 5:
				stop()
			return
		done = 0.0
		game.sfx.play("click")
		return
	age += dt

## Where the arrow points: the oven of their own street, then the kitchen hand that is nearly finished.
func _look(u: Unit) -> void:
	place = Vector2.INF
	if at == 2:
		var o := game.world.lane_front_tower(u.team, lane())
		if o:
			place = o.pos
	elif at == 3:
		var least := INF
		for m in game.world.minions:
			if m.alive and m.team != u.team and m.hp < u.ad * 1.6 and m.pos.distance_to(u.pos) < 14.0 and game.shown(m) and m.hp < least:
				least = m.hp
				place = m.pos
	for i in 4:
		if u.ranks[i] > 0:
			_learnt = i
			break

## [headline, what to do]
func text() -> Array:
	match at:
		0: return ["Buy something first", "A good first thing is already picked out: press the orange button. P opens and closes the shop." if game.hud.shop_open else "Press P for the shop, then the orange button: a good first thing is already picked out."]
		1: return ["Learn an ability", "Press the orange + above Q, W or E, or hold Ctrl and press the letter. Each new level gives you another one."]
		2: return ["Walk to your street", ("Close the shop with P, then right-click" if game.hud.shop_open else "Right-click") + " the ground to walk. The arrow and the ring on the small map show your oven: your friends expect you there."]
		3: return ["The last blow pays", "Right-click a kitchen hand of the other side to hit it. Whoever strikes the LAST blow gets the gold: wait until it is nearly finished."]
	var k: String = ["Q", "W", "E", "R"][maxi(_learnt, 0)]
	return ["Now show them", "Point with the mouse and press %s: %s. Best with an enemy near." % [k, game.me.ability(maxi(_learnt, 0)).name]]
