# The world: maps, doors, foes, loot, quests, time and dungeons

Read before touching a map, a data table, a way between places, a foe, loot, a shop, a quest, the night, the weather, a dungeon, the village's growth or the Post.

How things are drawn is `art.md`, `land.md` and `hand.md`. Scenes and letters are `story.md`, the last night `endings.md`. What a frame or a door may cost is `perf.md`.

## The tables

- Maps are `assets/maps/*.json`, one row of tiles a line. Tables are `assets/data/*.json`, where an `about` says how its rows read. Both are the source.
- After changing a table, by hand or by a script, run `python3 godot/tools/data_form.py`: a test refuses any other form.
- **Read and draw a map in its sketch**, `maps-src/<name>.txt`: a character a cell, the whole Reach in 7 KB. `python3 tools/mapgen.py <name>` writes the map from it; `--read <name>` brings the sketch up to a map edited as JSON. A test refuses the two apart.
- One class reads each table and answers questions about it (`Bestiary.region(id)`, `Economy.shop_at(map_id)`). Ask it, or give it a new question. Never read another class's `_data()`: `test_codegraph.py` keeps such calls under a ceiling.
- Read a new table with `SaveCodec.parse_json`, then `Text.localize`, and tell the translations which of its keys are words (`story.md`).
- A rule the data must keep becomes a test. `test_map_files` and `test_interactables` read every row there is, so a new map or chest is held the day it is added.
- Tests named after the web (`test_drops_match_the_web`) hold the rules of today: no other edition is left to match. When a rule changes, change their numbers with it.

## Changing a map

- In play, take a map from `world.load_map`, never `MapData.load_by_id`. Only the first knows the houses rebuilt, the hero's bigger home and a dungeon's opened way out.
- Three things stop a walker, and `MapData.is_walkable` reads them all: the tile (`WorldTiles.TILE_INFO`), `covered` (something drawn stands there) and `shut` (something that opens and closes in play).
- After changing `shut`, call `ground_changed()` for every foe and for the `Companion`. Otherwise they keep walking their old route.
- Before a prop blocks a cell, ask `Ways.kept_open`. A camp once walled off the forge for good.
- **A large thing set down on a wild map has its ground to itself**: give its cells to `CampsLayer.dressed`, or a camp pitches under it. A pack with a `nest` keeps no camp: its stash lies there.
- An edge of rock, marsh or water steps in and out by a cell or two, never more than three cells in a ruled line where the player sees it. `test_map_files` holds the Reach's edges.
- The outdoor maps lie on one plane, `plane.json`. Move a road out or resize a region, and its origin, its arrivals, the packs and the waypoint near it move too (`test_reach_plane`, `test_waypoints`).

## Adding a map

1. Write `assets/maps/<id>.json`: tiles, regions, spawn, and `portals` both ways, each landing on open ground.
2. Name it in `places` of `catalog.json`. A place that isn't a room gets its page in `Atlas.ORDER`.
3. Give it its music in `Sound.PLACE_TRACKS` and its background in `Sound.ambience_for`. Without them it sounds like a room.
4. Outdoors, give it an origin in `plane.json`. In a dungeon, a floor in `depths.json`.
5. A region that is new needs its row in `regions` of `combat.json` with a foe that has a trick, its air in `Weather.AIRS`, and how far into the game it lies in `Economy.REGION_STAGE` and `MAP_STAGE`.
6. Put its chests, signs and waypoint in `interactables.json`.
7. Boot it by day and at night: `bash godot/tools/flows.sh --boot <id> <id>-night`.

## A house, a door, a room

- A house on a map is a cluster of `roof` cells with its `door` on the bottom row. Its picture is found by that door's cell, so a house moved in the map is moved in `HouseArt.STANDS` too (`art.md`).
- What stands about the houses is laid by code, never by the map (`art.md`).
- A room is a small map, furnished as `art.md` says. Name it in the list at the top of `test_interiors` too, or no test looks at it.
- A door opens onto a room, never straight onto a cave. The cave is down a `stairwell` in the room's floor (`test_cellar_stairs`). Every stair is walked onto, nothing asked; the way out where a boss fell waits for E, or it takes the hero past the chest.
- A way the story keeps shut says `barred` in its portal, and `Ways.barred_line` says why.

## Going from one place to another

- Only `world.go(place, arrival, how)` changes place. `how` is a way of `Passage`: `DOOR`, `DARK` (going underground, which `Passage.through` picks), `CUT` (a story's place), `SEAMLESS` (over a road's line), `GATE` (through the village's gate, walked without a cut: the place past it is drawn as the hero comes up to it, `Arrival.look_ahead`) or `REDRAW` (the hero's own map drawn again round them).
- What each way does on arriving (sound, foes made anew, save, name) is a row of `Passage.DOES`. A new thing a door does goes there, in `Arrival` and in `test_passage`.
- Await `go` and read its answer: false means another change of place was under way and yours was dropped.
- Crossing a road's line moves the whole world back under the hero. Remember a spot as a node in the world, or as a cell and its map: a point kept in pixels is wrong after the line.
- Off a door, write `if await world.hushed_build():` before a `CUT` or a `REDRAW`, or the web's music breaks as the map builds. A story passes `true`, so its scene is never dropped.
- The map behind a door is drawn while the old one still lives, as are the Reach's neighbours. So what draws a map works in small units (`perf.md`), stays under its `MapView` and never touches the world or the hero.
- A tile the open air has never drawn joins those made ahead (`test_streaming`). Made late, it redraws every layer in the hero's frame.

## What can be reached, and being shown the way

- `Ways` knows every way on. Nothing may stand on one, and all can be walked to from the map's spawn (`test_ways`).
- The story's four gates are `gates.json`: their cells, what opens them, what they say. A lead past a shut gate must point at what opens it, so pass `GameState.world.discovered` to `Bearing.active` and `Journal.rows`.
- Whatever asks for something gathered leads to where it grows today (`test_leads`). Say a region's name with `Lamps.said`: ash that has healed goes by another.
- A harness run walks through a gate its story has opened: `--seen maren_tin`, or `--hunted` with the great foe before it.

## Adding a common foe

1. In `combat.json`: its row in `monsters`, its family in `families` (which gives its elites their move), its trick in `tricks`, its weight in a region's `monsters`.
2. Its packs in `spawns`: a home on open ground. `hours` is `night` or `day` when it isn't always out, `sleeps` is `night` for a camp that goes to bed.
3. Its picture, its tent if it camps, its plate in the bestiary and its face: `art.md`.
4. Its voice in `voices` of `audio.json`.
5. `gut.sh test_figures test_tricks test_codex_page test_combat_feel test_loot` says what is missing. Then fight it (below).

## How a foe behaves

- `enemy.gd` says what a foe is. How it walks, flees, stops, bites and is hurt is beside it, in `scripts/enemy_*.gd`.
- `EnemyState` holds what a foe is doing and what may follow. Only `Enemy.enter` changes it. Never rename a state: the harness's report and `play.py` read the names.
- `TrickBrain`, `EliteBrain` and `BossBrain` ride on an `Enemy` and ask it by name (`begin_cast`, `end_cast`, `vanish`, `fall_to_pile`). They write none of its fields. A new move that needs more is a new method there.
- A pack at its camp lives there (`CampLife`, given by `Foes._settle` where nobody looks): one sits by the fire, one keeps watch, one goes about, beasts rest and drift. Asleep, they lie round the fire. A kind whose sheet has `sit` and `lie` is drawn so, any other stands.
- They stand cells apart there, so one that notices, is struck or takes fright calls the rest (`Foes.call_pack`). Their dice are their own, and the world's are still thrown, so a fight's luck never shifts.
- Hunters stand in a ring round the hero: one presses in and bites, the rest wait further out (`Packs.ring`). Ask `Foes.ring_place` which it is, never the distance, for a wall can squeeze a waiting foe close.
- The goal's arrow goes round foes at the hero's level or above (`Foes.to_go_round`, `HudArrow.go_round`); after moving a pack near a road, walk it with the harness's `led`.
- A charge, a swoop or a dart starts only from the pressing place, and only on `Foes.take_turn`. Without both, a pack strikes twice at once and nobody could read it.
- **Every blow, mark, shot and trap asks `Fought.caught` who stands in it, and hurts them with `Fought.hurt`.** There a last-instant roll is judged and the companion is struck. A foe aims at its `target()`, never at the hero directly.
- A stun breaks a move being told. A blow doesn't, unless that is the trick's answer.
- A leap, a rush or a burst ends where the foe's `stop()` allows: beside the hero, never on them.
- How far each swing, skill, bite and shot reaches is `reach` in `combat.json`, asked of `Reach`.

## A trick, or an elite's move

- A common foe's trick is its row in `tricks`, its rules in `Tricks` (pure), its play in `TrickBrain`. An elite's comes from its family in `eliteMoves`. First see whether an existing one fits with other numbers.
- Tell it before it lands. `Telegraph.mark` draws it on the ground, sounds it, and stripes it under Clear warnings; one that starts under a great foe goes through `Telegraph.over` too, which draws its edge over the body. A tell on the foe's own body must read at night.
- Give it an answer (step out, roll, strike, turn round) and a moment after it when the foe stands open.
- Reduce motion keeps the mark and the timing, and drops the movement.
- Great foes, whoever they call and the Night of Ash's foes have no trick.
- A trick makes a foe different, not dearer: at the hero's level a fight costs about the health it did without it.

## A great foe

- Its row in `named` holds all of it: `lair`, `level`, its moves (`move`, `also`, `act`), `entrance`, `drop`, and what is said of it. A new kind of move goes in `EliteBrain`.
- Its bite is off (`bites` false): every blow it has is told, and most leave it open for `spent` seconds when they miss (`test_boss_acts`).
- At half its health it roars and adds the move of its `act`.
- Its room may join in then with its dungeon's idea (`Feature.act_began`, `features/boss_rooms/`): told on the ground more than a second ahead, never shutting a way. A hero who ignores it can still win.
- What stands in its room has its foot on cells the map itself blocks. All the rest lies flat, under the marks.
- `BossEntrance` plays once, at the first meeting. A harness run shows it only with `meeting`.
- The companion joins in only once the foe has missed the hero (`Enemy.lets_in`). Otherwise a hero who reads nothing wins from behind him.
- One that lays down its arms has `yieldsAt` and `yields` (`story.md`).

## Balance: measure it

- A row's `maxHp` isn't what a player meets: `Bestiary.spawn` multiplies it by `health_scale` for the level, then by an elite's or a night pack's share. Great foes take `boss_health_scale` and `BOSS_ATTACK_SCALE`. Tune the feel there, not in the row.
- Play a fight headless with `alone fight hurt kill --foe <id> --role <role> --level <n>`. The report's `fought=` gives its seconds and what it cost.
- `--roll 0.1` is a hero who reads every blow, `--reads 0.5` one who reads half of them, `skilled` one who casts too. Without `alone`, the foe's neighbours are in the measure.
- Measure at the foe's own level, with several `--role` and `--dice 0` to `--dice 15`. A single run once hid a foe that lost half its fights.
- A wild foe of the hero's level falls in 3 to 5 seconds, a pack of three in 8 to 15.
- A great foe beats a hero who stands still, every time, and falls to one with `--roll 0.1`. An early one falls to `--reads 0.5` as well.
- With the companion along (`--companion with`), the report's `helped=` stays near a fifth to a quarter, and a hero who stands still loses as they do alone.
- A hero's fall is `Fall` over the world, run by `Departure.on_player_died`: each way out of it must `open()` it again; at the inn the hero gets up (`PlayerDrawing.rise`).
- When a change should leave fights alone, prove it: the same command and dice give the same report before and after.
- Each class's rhythm with its weapon is `craft` in `combat.json` (`WeaponCraft`). Used without thought it deals what plain swings do.
- In a fight, whatever mends waits its turn like the heal key (`drink`). The pack must never be quicker.

## Loot, shops and gathering

- A quest thing is of the `category` `quest`, weighs 0 and has the pack's tab of that name; one left in the barrel comes back as a save loads (`game_state.gd`).
- An item is a row in `items` of `catalog.json`, an icon small and large (`tools/hand/icons.py`), and somewhere to come from: a pool, a foe's `drops`, a chest, a shelf or a recipe.
- What falls comes from `dropPools`, a region's `dropFloor`, `dropChance` and `gearShare`. `test_loot` refuses loot above its region's foes, `test_dressing` a chapter where a class finds nothing new to buy.
- A chest is a row of `interactables.json`. The best pieces lie off the road and are found nowhere else (`test_worth_finding`).
- A shop is a row in `shops` of `economy.json`. An item's number in `stock` is the stage that brings it, by relics won (`stockByRelics`), and in `ageStock` the village's age.
- `test_economy` keeps a shop to its trade, and whatever it sells from being sold back at a gain.
- What grows is `gathering` in `combat.json`. `Gathering` deals each morning's patches from the day. A reed in a camp's sight is never dealt: a new hero is sent there first.
- A new outfit: five pieces, a row in `sets`, its painter in `hero_wilds.py` and `icons_wilds.py`. What glows on it is a `_lit` sheet (`HeroArt.shining`). A new kind of weapon: `BLOWS` and its painter in `arms.py`, `WEAPONS` in `doll_art.py`; `test_weapon_shapes` names what is missing.
- What a piece of gear changes in play is a quirk (`quirks` in `economy.json`), added up with the skills in `HeroRules`.
- One of a kind has a `riddle`: a bare name, its numbers all in its own row. `Uniques.from` reads where it is found, and the journal's Finds page keeps the riddle till then.

## A quest

1. Write its row in `quests` of `progression.json`: who gives it, `objective`, `reward`, and its words (`ask`, `accepted`, `completed`).
2. `opensAfter` names the main step or the quest it waits for. A side quest waits until the hero can finish it.
3. Its objective's kind (`kill`, `deliver`, `deliverTo`, `craft`, `hunt`, `relics`, `escort`) tells `Bearing` where the arrow, the map and the journal lead. A new kind needs its lead there.
4. What a taken delivery still lacks drops for sure (`Questing.still_asked`); a counter tags it and asks once before buying it (`SellTab._wanted`); a ware whose better twin waits in the pack goes on with E (`Trade.waiting`).
5. What it asks for must lie this side of the gates then open. What is handed over as it's taken is its `gives`.

- The main story is `mainQuest`: chapters of steps, each met by what the save holds (`MainQuest`). A hero who ran ahead is never sent back. An errand among them is `optional`.
- How its words are written, what its find says and what the village answers are in `story.md`.

## The clock, the night and the weather

- The world's time is steps walked: one step is a minute, a day 1,440 (`DayNight`). It stands still when the hero does. `Gathering.day_of(steps)` is the number of the day.
- What comes round by the day is dealt from the day and a seed. Only what the hero did about it is saved.
- Never use `hash("name:%d" % day)` as the throw: from one day to the next it moves by one, and deals the same for weeks. Hash an array, `hash([SEED, day])`, or seed a `RandomNumberGenerator`.
- A pack of the night is a `spawns` row with `"hours": "night"`. It is stronger and pays better (`packs.night`), and never rises inside a lit lamp's ring (`Lamps.keeps_off`). Its home keeps 6.5 cells from folk (`test_night_packs`).
- An event is a feature whose `every_second` watches the day or the hour: `features/lantern_night/` and `features/market_day/` show how. If it begins with the hero in the village, draw it again with `Passage.REDRAW`. None falls on the story's two nights.
- The showers and the storms are worked out from the steps as well (`Weather`). Adding an air, and the limit on lightning, are in `land.md`.
- Lamps, windows, sparrows and the herd follow `Weather.lamps_lit`: the night, or a storm where it rains.
- To see an hour: `--day 3`, `--hour 21:30`, `dusk`, `night`, `storm`. A shower: `--day 4 --hour 09:25`.

## Dungeons

- A dungeon is a list of floors in `depths.json`, drawn by hand or laid from a seed (`plan`, `DungeonFloor`). `Depths` puts in the stairs, the dark, the find, and how much higher each floor's foes stand.
- Each has one idea to play with, its `idea`: the tide, the mine's carts, the watch's bells, black ice, the king's gold. Its code is in `features/`, its numbers in `depths.json`, its place on the map's own tiles.
- A room or an idea is done when its test walks every state a hero can be in to every way out, chests opened or not (`test_tide`, `test_mine_carts`, `test_black_ice`, `test_watch_bells`).
- What looks like a way across must be one, and no stair, arrival or pack's home stands on the idea's cells.
- Nothing of an idea is saved: a save wakes at the top of its floor.
- A table keyed by map id asks `Depths.root` for the dungeon a floor belongs to.
- A great foe's fall opens a way out beside it, there by its lair on every later visit, or the dungeon's own `shortcut` when that is near.
- `test_depths` pins the eight floors that have a `plan`, and a great foe's room is set on one of them by hand. Move one on purpose, look at it, then pin it anew.
- A chest on such a floor has -1, -1 for its cell: the plan places it.
- A cave drawn by hand has round halls and bent ways, its water and ice worn at the edges, each lamp on three cells of straight wall. The rock's drawn line hides no cell one can walk on: close the one that `test_dungeon_shape` names.
- Under the Kings' Vault, `Depths.deep_id` lays new floors each day from the day and the depth. They have no end, so nothing may list them.

## The village

- It grows by ages, each a set of projects in `ages` of `town.json`: a cost, the tiles it changes, the ruins it clears, a perk.
- In a villager's row (`story.md`), `minTownTier` is the age that brings them. Only Pixelheim's people wait for one: everywhere else they are home from the start.
- Nobody stands within a cell of anyone else or of anything set out, whatever the day and the age (`test_square`). Where they gather at dusk is `gathering` in `town.json`.
- What is set out never stands on a road or across its mouth. On the square (x 31-49, y 20-32, the fountain in its middle) a seller stands on the row above their stall's two cells, and x 38-42 stays open below the fountain.
- A work bought shows itself: `RevealScreen` keeps the old village on the screen and raises what is new a place at a time (`RebuildRise`). Who comes to look is stood by `OpenGround`, never on fixed cells.
- At most three marks over heads show at once, the story's first (`Folk`).
- Its nameless folk are `crowd.json` (`Crowd`): where, at which ages, on which days and between which hours, and the one line E gets. A row can keep a stall (`keeps`), sit (`seat`, the foot of the seat) or dance (`ring`).
- A stall whose picture has a `_shut` twin is under its sheet while nobody keeps it (`Crowd.sheet`).

## The Post and its roads

- `Post` deals the day's bag from the day, a seed and how far each thread has come. A piece is offered only when the hero can reach both its ends. Nothing expires.
- A thread is a row in `threads` of `post.json`, four to six pieces. Every place is in two of them at least (`test_post`).
- Each piece carried counts for its road (`Routes`): signposts, then a waystation offered on the village's board. The place at its end grows with it (`Hubs`).
- The waystation's lamp heals the ash round it, a cell a morning (`Lamps`). Only the day it was lit is saved.

## What else comes round

| What | Its table | What to mind |
|---|---|---|
| Market day (`features/market_day/`) | `market` in `town.json` | each stall sells one thing found nowhere else |
| Wishes (`features/town_wishes/`) | `works` with a `wish` in `town.json` | three an age, up the morning after they are paid for, placed by us and never by the player |
| Someone by the road (`features/wayside_moments/`) | `wayside.json` | one a day at most, and never twice |
| Camp stashes (`features/camp_stashes/`) | `camp_stashes.json` | one for every camp out by day, a small find |
| The foe that got away (`Grudge`) | `grudge` in `economy.json` | it keeps the gold of the hero's last fall |
| The week's legend (`Legends`) | `legends` in `economy.json` | only of ground already beaten, and it waits until it falls |
| The deer, the evening's fox (`features/deer/`) | `PLACES` in `deer_grounds.gd` | no rule knows of them, nothing is saved; each way into the wood ends where nobody can see them vanish |
| Fishing (`features/fishing/`) | `fishing` in `combat.json` | one press on the bite: no reel, no rods |
| The old whale off Saltmere (`features/whale/`) | none: `WhalePass` | saved nowhere, told by nobody, far out until the lighthouse burns. Under the sea she is a sprite on `view.ground` that darkens it (`whale.gdshader`), never a shape in the ground's shader. After moving the ship, the jetty or the deep, look at `--whale 14` |
| Blackiron's great wheel, its shift and its ore (`features/great_wheel/`) | none: `PitShift` | they stand still until the Seam Warden is in `hunted`; saved nowhere, told by nobody. The tower is the title's (`tools/title/far.py`): change one, look at the other. The miners' way is `PitCrew.HOME`: after moving the gate, the road or the bunkhouse, run `test_great_wheel` and look at `--hour 18:50 --hunted seam_warden`; the bunkhouse's windows are theirs to light, out of `view.panes`. The furnace, its castings and slag: `features/ironworks/`, painter `ironworks.py`, `--tapped S`, reports `casting=`, `slag=` |
| The fireflies that light together over the Mirefen (`features/fireflies/`) | none: `FireflyNights` | some nights, by the clock; saved nowhere, told by nobody. `FireflySwarm` starts a wave every 5 s round what the player sees, `fireflies.gdshader` works out each one's light. Its two faint lights go out over water, which would show each as a lamp's pillar of fire. In step after `--wait 16` |
| The foxfire in the Deepwood's moss (`features/foxfire/`) | none: `FoxfireFloor` | every night, by the clock; saved nowhere but its one line. Whoever treads near it leaves a mark (`_tread`: the hero, the companion, every foe in sight) and `foxfire.gdshader` lights the clumps round the last 28; a hero standing still sets the light running (`_run_on`), and three seconds after all is lit (`whole()`) `Owl.over` crosses it: always the first time, then four in ten |
| The fire asleep under the ash (`features/ember_breath/`) | none: `EmberBed` | after dark, on the ash no lamp has healed (`MapView.healed`); saved nowhere but its one line. The gust is `wind.gdshaderinc`'s own, so the embers and the trees feel one wind: `ember_bed.gdshader` reads it a pixel at a time, `EmberBed.crest` says where it stands for the one light that goes with it |
| The starlings over Greyhold (`features/starlings/`) | none: `StarlingDusk` | one flight an evening, some evenings, begun while somebody is out there. The whole flight is worked out in `starlings.gdshader` from its second: after moving the keep, look at `--at 28,10 --starlings 54` |
| The lanterns on the village's river (`features/river_lanterns/`) | `festival.handcart` in `town.json` | a festival's evening alone; saved: `laid` in the festival, that the hero's is down. Their light on the water is drawn (`tools/hand/river_lanterns.py`): none is a real light but the handcart's. After moving the river or the pond, run `test_river_lanterns` and look at `--at 41,34 --hour 21:30 festival` |
| The stars that fall in the water (`features/falling_stars/`) | none | every 30 to 80 s of a dry night with open water in sight; saved nowhere, told by nobody. What the water shows needs no mask: a node of `view.ground` right after `view.water_layer` is under the land. `--falling-star 0.4` holds one |
| The fireworks (`features/fireworks/`) | none: `FireworkNight` says when and which, `Firework.KINDS` and `TONES` are the bursts | a festival's evening and the country's night; `--fireworks`, report `fireworks=` |
| A dungeon's one great sight (`features/deep_halls/`) | `depths.json`: `fall` (FrozenFall) or `chasm` (tile `o`) | painter `dungeon_halls.py`, report `sight=` |
| What a great foe kept (`LootPop.keepsake`) | `depths.json` | it rises where the foe fell, and the stair waits for it. A floor's `lamps` there is what its wall lamps burn: give each floor its own light |
| The great landmarks (`Landmarks`) | their sets in `landmarks.gd` | painted by `places_sights.py`, packed by `places.py`; `,` in a set keeps ground clear, `lamps` in a piece's facts gives a halo. Stand one on the row above the road, under about 105 px, or the screen cuts its top |
