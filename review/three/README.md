# To look through and veto

Everything on the branch `three-rivers` that was decided without you, 26 December 2026. The reasons are in `docs/PLAN.md`. Nothing is pushed.
If something has to go, name it by its number, for example "4: Grandfather Island out".

Try it on the desktop: `godot --path .`, pick a city at the bottom left. In a browser: `tools/build_web.sh --serve`, then http://localhost:8060; the next time `tools/build_web.sh --serve-only` is enough.

## 1. Logo

Drawn by us, no font. The same file on the title and the loading screen.

![Title before and after](title.jpg)

## 2. The display during a match

![Before and after](hud.jpg)

## 3. Faces, hands, stances

Thirteen heroes. Ciuccio and Munaciello are the same files to the byte.

![Faces](faces.jpg)
![Stances](stances.jpg)

## 4. Fifteen new heroes, all of them playable

People and animals sculpted by script in Blender, Signal built in code. The drawings they began as: [docs/cast/README.md](../../docs/cast/README.md).
What is weak about each stands beside the name. Their prices, strengths and jokes are my guesses: every one can go or change.

### Iquitos

**Don Eusebio**: his roof hides most of his face; the rivets are ragged close up

![Don Eusebio](eusebio.jpg)

**Zoraida**

![Zoraida](zoraida.jpg)

**Pelejo**: the long arm is smooth like a pole; as a computer player often out of mana

![Pelejo](pelejo.jpg)

**Shapi**: more a small bush than a face

![Shapi](shapi.jpg)

**Bufeo**: computer players do not know his puddles

![Bufeo](bufeo.jpg)

**Aurelia**: the umbrella often hides her face

![Aurelia](aurelia.jpg)

**Lorita**

![Lorita](lorita.jpg)

**Casimiro**: from above the cap still hides his eyes

![Casimiro](casimiro.jpg)

### Kinshasa

**Mama Béa**: computer players do not use walls

![Mama Béa](bea.jpg)

**Monsieur Kapi**: computer players do not lie in wait with him

![Monsieur Kapi](kapi.jpg)

**Signal**: a bit grey; on the loading screen one sees the white underside of his panel; his light can hardly be seen from behind

![Signal](signal.jpg)

**Dieudonné**: from far above still a lot of hat; computer players do not save up the third ability

![Dieudonné](dieudonne.jpg)

**Merveille**: from far off a heap of colours; the rubber of her slingshot does not stretch

![Merveille](merveille.jpg)

**Tonton**: from behind the bass hides behind him

![Tonton](tonton.jpg)

**Ngubu**: a computer player cannot let a guest out early

![Ngubu](ngubu.jpg)

### Their abilities

Four each, in the order Eusebio, Zoraida, Pelejo, Shapi, Bufeo, Aurelia, Lorita, Casimiro, Béa, Kapi, Signal, Dieudonné, Merveille, Tonton, Ngubu:

![Abilities](abilities_to_come.jpg)

## 5. Icons, toppings, items

At levels 4, 8 and 12 a hero chooses a topping for one ability. Items that were only numbers have a rule of their own now.

![Icons before and after](icons.jpg)
![Toppings](toppings.jpg)

## 6. Movement

Strikes before, strikes after, ultimates after. This has to be felt, not seen: press **Practice** beside PLAY, hit somebody, and go through the heroes with the arrows on the left (Carmela and Totonno first).

![Practice](practice.jpg)

![Strikes](strikes.jpg)

Warnings on the ground are drawn in chalk now (left before, right after):

![Chalk](chalk.jpg)

And impacts are a drawn bang instead of a soft ring:

![Impacts](bang.jpg)

Cuts are one swing of a brush instead of a smooth wedge (above before, below after):

![Cuts](swing.jpg)

Shields (cream arcs), a heavier next blow (orange thorns) and dashes (a brush stroke) can be seen, above before, below after:

![Shield, heavier blow, dash](state.jpg)

Names and health bars stay free in a crowd (left before, right after):

![Bars](plates.jpg)

Team timers on small cards, gold no longer on top of the damage (left before, right after):

![Timers](timers.jpg)

Whoever falls sees who and what it was (above before, below after):

![Fallen](fallen.jpg)

Pause menu, "You, friend, foe": colours that colour-blind players can tell apart (right), each picture with how such a player sees it:

![Friend and foe](apart.jpg)

Who felled whom, left before, right after:

![Who felled whom](feed.png)

Lamps and parasols thin out over heroes (left before, right after):

![In the way](in_the_way.jpg)

**A new player's first match**: five things to do, one card at a time, with an arrow to where. "I know this" ends it; it never comes back after the first match.

![First steps](first_steps.jpg)

**Faces from the camera of a match.** Top before, bottom now, same moment. The heroes from Iquitos and Kinshasa were meant to lift their chins in a match, but it never reached their bones. Nor did Lorita's crest and tail, Shapi's ears and beckoning hand, Aurelia's curls, Merveille's rattle and Casimiro's breathing. Now all of it does. Signal also got a shorter peak and a panel further back (already so in the top row). Left as they are on purpose: Casimiro asleep under his cap, Don Eusebio under his roof.

![Raised chins before and after](chins.jpg)

**Only in the browser: legs and fire.** Most kitchen hands slid along like figurines and most ovens were cold. Left before, right after, same moment. What it costs in speed on a real graphics card is not measured.

![Kitchen hands in the browser before and after](browser_legs.jpg)

## 7. Iquitos

The river parts round an island in the middle. Bosses: Yacumama, a river snake, and Grandfather Island, a caiman with a house on his back.

![Iquitos](iquitos.jpg)
![Where Grandfather Island sleeps, before and after](island.jpg)

## 8. Kinshasa

The river runs along the lanes. Bosses: Mokele, who stops the river, and Old Number Seven, a steam engine.

![Kinshasa](kinshasa.jpg)
![The rapids, before and after](rapids.jpg)

## 9. Choosing the city, the view behind the menu, the loading screen

![Choosing](cities.jpg)
![Behind the menu](titles.jpg)
![Loading screen](walls.jpg)

## Please look or listen here first

- **Music and sounds of Iquitos and Kinshasa: nobody has heard them.** They were only measured. To go back: delete `audio/*_iquitos.ogg` and `audio/*_kinshasa.ogg`.
- **People and folklore of two real cities**, made without anybody from there: names, clothes, jokes, Yacumama and Mokele. Somebody who knows Iquitos or Kinshasa should look at them before this is published.
- **Ngubu** (`ngubu.jpg`), the hippo ferry, the first hero sculpted in Blender: his sheet (`review/reference/ngubu/sheet.jpg`), his look, his jokes, and whether being carried in his mouth is fun or annoying (S gets you out).
- **Tonton** (`tonton.jpg`), self-taught, self-built, the last one: his sheet (`review/reference/tonton/`), the bass on its wheel, and his jokes.
- **Merveille** (`merveille.jpg`), ten thousand bottle caps: her sheet (`review/reference/merveille/`), her face, her jokes, and whether you can still tell in a crowd who is who.
- **Dieudonné** (`dieudonne.jpg`), three colours, never four: his sheet (`review/reference/dieudonne/`), his face, his jokes, and whether you notice in a fight that the next three hits are certain.
- **Mama Béa** (`bea.jpg`), undefeated since Sunday: her sheet (`review/reference/bea/`), her face, her jokes, and whether being thrown behind her is funny or a nuisance when it happens to you.
- **Aurelia** (`aurelia.jpg`), who reads the weather: her sheet (`review/reference/aurelia/sheet.jpg`), her face, whether the umbrella reads as an umbrella from above, her jokes, and whether the lightning is fair once you are SOAKED.
- **Shapi** (`shapi.jpg`), who knows a shorter way: his sheet (`review/reference/shapi/sheet.jpg`), his look (is the grin funny or frightening?), his jokes, the likeness, and whether three seconds in the dark are fun for whoever is in it. He comes from a real story told in the Amazon; somebody from there should say whether he is treated well.
- **Zoraida** (`zoraida.jpg`), who kept the motor: her sheet (`review/reference/zoraida/sheet.jpg`), her look, her jokes, and whether you notice in a fight that the motor is warm.
- **Captain Casimiro** (`casimiro.jpg`), asleep: his sheet (`review/reference/casimiro/sheet.jpg`), his look, his lines (every one begins with Zzz), and the two small night boats round his ring.
- **Don Eusebio** (`eusebio.jpg`), who wears his house: his sheet (`review/reference/eusebio/sheet.jpg`), his look, his jokes, and whether a door that stops every shot for three seconds is too much.
- **Lorita** (`lorita.jpg`), who only repeats what she hears: her sheet (`review/reference/lorita/sheet.jpg`), her look, her jokes, and whether an ability said back to you is funny or only annoying.
- **Monsieur Kapi** (`kapi.jpg`), who does not exist: his sheet (`review/reference/kapi/sheet.jpg`), his look, his jokes, the tongue, and whether it is fair that nobody sees him when he stands still in the alleys.
- **Señor Bufeo** (`bufeo.jpg`), who is certainly not a dolphin: his sheet (`review/reference/bufeo/sheet.jpg`), his look, his jokes, the puddle that makes the next ability free, and whether "CHARMED" is the right word over whoever he asks to dance.
- **Pelejo** (`pelejo.jpg`), the sloth who delivers, the first hero from Iquitos: his sheet (`review/reference/pelejo/sheet.jpg`), his look, his jokes, and whether the very long arm is funny or odd.
- **Signal** (`signal.jpg`), the first of the fifteen new heroes: look, abilities, jokes. His sounds were only measured, nobody has heard them. 57% won in 63 matches between computer players.
- The strengths of all fifteen new heroes are guesses, tested only by computer players against each other (21 matches for most).
- Speed on a real graphics card in the new cities. Here it could only be measured without one.

## Known to be weaker

- Rosaria's closed smile looks a little pursed.
- Mokele is hard to read from straight above.
- Kinshasa's river is slightly browner in the browser than on the desktop, and by night both new cities are a little brighter there (`browser_water.jpg`).
- Picking a new city for the first time in a browser: the loading screen may stand still for a few seconds.
- A real press of Ctrl + W during a match in the browser was never tested, only imitated.
- Flicker by night was measured at only three places in each new city and one in Naples, in small pictures: 0.16% and 0.24% of a picture (median), Naples 0.25%.

## Naples, 27 December

**The ground**: left before, right after. The canal, Parthenope's cove, the alleys

![Naples](naples_ground.jpg)

**Where they live**: the cat, the gull (twice), the crab

![Dens](naples_dens.jpg)

**Parthenope**: left before, right after

![Parthenope](parthenope.jpg)

**The Mountain**: left before, right after

![Mountain](mountain.jpg)

**The middle street and the roofs**: left before, right after

![Street](naples_street.jpg)

**The bosses' great moves**: the Mountain cracks open (stand between the rays), the siren sings (stand close to her), the second by night

![Great moves](great_moves.jpg)

**Candles round the Mountain's island** (`isle_candles.jpg`): top left before; then after, by night, closer, and at dusk.

**The middle bridge** (`lemon_bridge.jpg`): top left before; then after, by day, with ten heroes on it, and by night.

**The seafront** (`seafront_tiles.jpg`): top left before; the others after, by day and by night.

**The alleys have an edge** (`alley_edges.jpg`): slabs of lava stone along the houses, left before, right after.

**Hats pushed back** (`hats_back.jpg`): Gennaro and Gaetano from above, top before, bottom after.

**Off they go** (`off_they_go.jpg`): how the cat, the gull, the crab, Parthenope and the Mountain leave when they are beaten.

**Landmarks from above** (`funicular_lava.jpg`, `vine_oil.jpg`): before left, after right.

**Fire** (`oven_fire.jpg`): an oven's fire before (left) and after (right), from the match camera, enlarged.

**The Mountain's fire** (`mountain_fire.jpg`): about to strike, and its great move.

**A cloth for each city** (`washing_day_cities.jpg`): Iquitos above, Kinshasa below.

**Washing day** (`washing_day.jpg`): Mimì waits behind the washing, his first blow throws a sheet over Zoraida's head, the line hangs empty, the sheet slides off.

**Faces from above**: Concetta, Totonno and Sasà before (top) and after (below), as the match camera sees them.

![Faces](naples_faces.jpg)

**Mimì**: before (left) and after (right), from the match camera and near; last the back.

![Mimì](mimi.jpg)

**The Mountain's island** (`isle.jpg`): left before, right after, from the match camera, close up, and the bank opposite; below, its great move lies on top of the columns.

![The island](isle.jpg)

**Pasquale**: before (left) and after (right), by day, by night and near

![Pasquale](pasquale.jpg)

**The gull and the crab of the alleys**: before and after from the match camera, near, and at night (the gull asleep)

![Gull and crab](gull_crab.jpg)

**Birds that give you away**: sitting, and put up by a rival nobody sees (the mark on the map as well); Naples, Iquitos, Kinshasa

![Birds](birds.jpg)

**The cat of the alleys**: before and after from the match camera; before, asleep, awake; and the others that now stand at an angle

![The cat](cat.jpg)

**The home squares**, before and after: green in Naples, red in Naples, Iquitos, Kinshasa

![Home squares](home_squares.jpg)

Their wells, which were plain discs in the pictures above: close up, and from the match camera by night and by day

![Wells](home_wells.jpg)

**The way below, from well to well**: down, across, up; and two others coming back

![Under the city](under.jpg)

**A floor of its own for every animal**: first row before, the others after; Naples, Iquitos and Kinshasa, and the scooter's warning (bottom right)

![Floors](den_floors.jpg)

**Clean banks**: Iquitos twice, Kinshasa, before on the left, after on the right

![Banks](banks.jpg)

**Tiled roofs with an age**: before on the left, after on the right

![Old roofs](old_roofs.jpg)

**Asleep with their eyes shut**: cat, tigrillo, goat; gull, river wolf, shoebill

![Eyes shut](eyes_shut.jpg)

**The grandmother keeps watch**: on our side, with a green towel, she shows us Zoraida, and one of ours comes up out of the lid; on theirs, with an orange one, she calls us out and the eye beside our bar opens (this one still without the paper bubble)

![On watch](watch.jpg)

**Kerbs of cut stone**: three places in the alleys, before on the left, after on the right

![Kerbs](kerbs.jpg)

**The city under the city**: just gone down, the lid closed again; at the far end the lid glows; coming up; and then the pair rests

![Wells](wells.jpg)

**Animals keep hours**: the cat awake at night, the cat asleep by day, the gull asleep at night; below the tigrillo, the river wolf and the goat asleep

![Asleep](asleep.jpg)

**The canal of Naples**: before, after, and by night. The "before" row also has a fault of the test computer in it: at the highest quality it showed all water without depth.

![Canal](canal.jpg)

**The eye beside your own bar**: nobody in view sees you, somebody does, and on the street

![Eye](eye.jpg)

**The crab's floor and its warning**: before, after, and by night

![Crab](crab_floor.jpg)

**Rosaria**: from the match camera before and after, from another side, from the front

![Rosaria](rosaria.jpg)

**The quay of the canal**: top row before and after, below at the Mountain's island and by night

![Quay](quay.jpg)

**The Hundred Steps**: top row before and after, below at the canal and by night

![Steps](hundred_steps.jpg)

**The Mountain's floor** before and after: only the warning is red now

![Floor](mountain_floor.jpg)

**Wet footprints** of somebody who has just come out of the canal, by day and by night

![Prints](wet_prints.jpg)

**The capitone**: the Christmas eel that got away, by day and by night. Whoever catches it is not slowed by water for a minute

![Capitone](capitone.jpg)

**The animals' own moves**: the cat jumps, the gull dives, the crab snaps, the mountain throws stones. Whoever leaves the chalk marks is not hurt

![Animals](animal_moves.jpg)
