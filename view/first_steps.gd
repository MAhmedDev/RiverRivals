class_name FirstSteps extends RefCounted
## The first match of a new player: five small things to do, one card at a time. A card goes when the thing has been DONE, not when it has been
## read, and whoever already knows it never sees the card. Later in the same match a sixth: going home to spend what was earned ("shopped"). Looks at the match, changes nothing in it. Remembered in the settings ("taught").
const LAST := 240.0      # after four minutes the game stops teaching
const WORTH := 900.0     # so much gold is worth the way home
const PATIENCE := 25.0   # whoever does not go home now is left alone for a minute

var game: MatchView
var at := 0              # which card, 5: all done
var age := 0.0           # how long this one has been up
var done := -1.0         # seconds since it was done: the tick stays for a moment
var place := Vector2.INF    # where the arrow points, in the world
var _learnt := -1        # the ability they can use
var errand := 0          # the way to the shop. 0: no money yet, 1: go home, 2: buy
var _quiet := 0.0        # not before this moment of the match
var _had: Array = []     # what they carried before

func on() -> bool:
	return _first() or (errand > 0 and _errand())

func _live() -> bool:
	return game.me != null and game.me.is_player and game.world.yard == null and game.hud.result < 0 and game.intro <= 0.0 and game.settings.get("hints", true)

func _first() -> bool:
	return at < 5 and _live() and not game.settings.get("taught", int(game.settings.get("played", 0)) > 0)

## Whether going home to spend is still to be learned.
func _errand() -> bool:
	return _live() and not _first() and not game.settings.get("shopped", int(game.settings.get("played", 0)) > 0)

## "I know this", for the cards that are up now.
func know() -> void:
	if _first():
		stop()
	else:
		_spent()

func stop() -> void:
	at = 5
	place = Vector2.INF
	game.settings["taught"] = true

func again() -> void:
	at = 0
	age = 0.0
	done = -1.0
	game.settings["taught"] = false
	errand = 0
	_had = []
	_quiet = 0.0
	game.settings["shopped"] = false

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

func _spent() -> void:
	errand = 0
	done = -1.0
	game.settings["shopped"] = true

func _go_shopping(dt: float) -> void:
	var u := game.me
	var w := game.world
	var home := w.can_shop(u)
	place = Vector2.INF
	age += dt
	if done >= 0.0:
		done += dt
		if done > 0.9:
			_spent()
		return
	if _had.is_empty():
		_had = u.items.duplicate()
	if u.items != _had:
		if home and errand == 0:        # they went by themselves
			_spent()
		elif home:
			done = 0.0
			game.sfx.play("click")
		_had = u.items.duplicate()      # from the man with the coat: that does not count
		return
	var pays := u.gold >= WORTH and game.hud._good_buy(u) != ""
	var was := errand
	if errand == 0:
		if pays and w.t > _quiet and (home or w.t - u.last_combat > 4.0):
			errand = 2 if home else 1
	elif home:
		errand = 2
	elif errand == 2 or not pays:
		errand = 1 if pays else 0
	elif age > PATIENCE and u.recall_end <= 0.0:
		errand = 0
		_quiet = w.t + 60.0
	if errand != was:
		age = 0.0

func tick(dt: float) -> void:
	if _errand():
		_go_shopping(dt)
		return
	if not _first():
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
	if errand == 1:
		return ["Go home and spend it", "%d gold makes nobody stronger in an apron. Step back to where no rival is near, press B and stand still: in %d seconds you are home." % [int(game.me.gold), int(World.RECALL_TIME)]]
	if errand == 2:
		return ["Buy while you wait" if not game.me.alive else "You are home: buy", "Press the orange button. What you buy makes you stronger at once." if game.hud.shop_open else "Press P for the shop, then the orange button."]
	match at:
		0: return ["Buy something first", "A good first thing is already picked out: press the orange button. P opens and closes the shop." if game.hud.shop_open else "Press P for the shop, then the orange button: a good first thing is already picked out."]
		1: return ["Learn an ability", "Press the orange + above Q, W or E, or hold Ctrl and press the letter. Each new level gives you another one."]
		2: return ["Walk to your street", ("Close the shop with P, then right-click" if game.hud.shop_open else "Right-click") + " the ground to walk. The arrow and the ring on the small map show your oven: your friends expect you there."]
		3: return ["The last blow pays", "Right-click a kitchen hand of the other side to hit it. Whoever strikes the LAST blow gets the gold: wait until it is nearly finished."]
	var k: String = ["Q", "W", "E", "R"][maxi(_learnt, 0)]
	return ["Now show them", "Point with the mouse and press %s: %s. Best with an enemy near." % [k, game.me.ability(maxi(_learnt, 0)).name]]
