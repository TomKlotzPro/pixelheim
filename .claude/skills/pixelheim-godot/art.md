# Art: how a picture gets into the game

Read this to redraw or add anything that stands or lives in the world. The ground, the light, the weather and the shaders are in `land.md`; how a drawing must look, in `hand.md`; menus, in `ui.md`.

## From the script to the screen

Every picture of the world is ours, in git, painted by a Python script. Never edit a sheet by hand: the next run would lose it.

1. Find its script in the table below, then the function named after the piece.
2. Draw it by `hand.md`. Beside it, say its measures: `foot` always, then what its reader asks for (`door`, `flame`, `lamp`, `sign`, `sway`, `panes`).
3. Run the script. Those of `tools/hand/` need numpy, which the laptop's `python3` lacks: `uv run --no-project --with numpy --with pillow python -B things.py`. The others need only Pillow, and the head of each says how to run it.
4. Look at it closely with `look.py`, day and lit.
5. Import (`godot --headless --audio-driver Dummy --path godot --import`), then commit the sheet, its json and its `.png.import`.
6. See it in the game, day and night (`hand.md` has the command).

- `kit.pack` writes a family: `x.png`, `x_lit.png` (what shines at night) and `x.json`. `WorldArt` reads it: `sprite` (standing on its foot), `texture`, `frames`, `size`, `foot`, `about` (its json line).
- Read a measure from there, never type it in GDScript.
- Imports keep the defaults: lossless, no mipmaps, nearest filter. A soft picture (a noise, a light) sets `texture_filter` on its own node.
- Figures go through `kit.grid`: a row a facing, a column a frame. A sheet wider than 4,096 px folds by itself, and its json says `line`.
- `test_world_art` holds every family to `hand.md`: hard alpha, an empty border, the foot on the picture, no glow outside it. `kit.py`, run by itself, checks the kit.
- A script run again gives the same pixels, not always the same bytes: commit only the sheets you changed.
- A png or a json is exported by itself. Any other file needs `include_filter` in export_presets.cfg (`test_export.py`).
- A colour is changed in `kit.py` alone, then every script that uses it is run again. The shaders' colours come from it too, by `water.py` (`test_paintbox`).

## Who draws what, and who stands it

Scripts are in `godot/tools/hand/` unless a folder is named, sheets in `godot/assets/world/` unless `ui/`, `title/` or `fire/` is.

| Pictures | Script | Sheets | Stood by |
|---|---|---|---|
| lamps, stalls, carts, fences, finds | `things.py`, which packs every `things_*.py` | `things` | `HamletArt`, `PropsLayer`, `MapProps` |
| decks of piers and bridges | `things_harbour.py`, run by itself | `decks.png` | `PunyTerrain.deck` |
| walls, gates, cave mouths, ship | `places.py`, which packs every `places_*.py` | `places` | `Rampart`, `GateArt`, `EntranceArt`, `HouseArt` |
| houses | `houses_town.py`, `homes.py` (with `ruins.py`), `houses_hero.py`, `houses_hubs.py`, `houses_sites.py` | `houses_*` | `HouseArt` |
| the burnt farms, burnt and come back | `steads.py` (with `ruins.py`, `trees.py`) | `steads` | `AshRuins` |
| tents, fire rings, bedrolls | `tents.py` | `tents` | `TentArt`, `CampsLayer` |
| a story scene's props, the five keepsakes, Bram's beam | `story.py` | `story` | `Cutscene` (a `prop` step), `LampArt.five`, `Npc._pin` |
| rooms | `rooms.py`, `furniture*.py` | `shells`, `rooms`, `furniture` | `RoomArt`, `RoomsLayer` |
| dungeons | `dungeons.py [look]`, `dungeon_more.py` | `dungeon_*` | `DungeonLook`, `DungeonArt`, `DungeonLayer` |
| trees, bushes, reeds, crops, rocks | `nature.py` (with `trees.py`, `fields.py`) | `nature` | `Woods`, `Scatter`, `GroundDetail` |
| shop boards | `signs.py` | `signs` | `ShopSign` |
| courier's hill, Blackiron's wheel | `hill.py`, `headframe.py` | `hill`, `headframe` | `Hill`, `GreatWheel` |
| grass, roads, paving, soil | `ground.py` | `land_*.png` | `meadow.gdshaderinc`, `road_shape.gdshaderinc` |
| the clouds, seen by their shadows | `clouds.py` | `cloud_shapes.png` | `cloud_shape.gdshaderinc` |
| the square's floor | `square.py` | `square_0..4.png` | `Streets.floor_of` |
| water, banks, sand, rock | `water.py` | `shaders/paintbox.gdshaderinc` | the ground's shaders |
| the hero in all they wear, and the pail | `hero.py` (`rig.py`, run first; `arms.py`, `pail.py`) | `hero/` | `HeroArt` |
| villagers | `folk.py [names]` (`folk_looks.py`) | `folk/` | `Figures.villager` |
| beasts, foes on two legs, great beasts | `beasts.py` (`farm.py`, `fowl.py`, `deer.py`, `fox.py`), `foes.py` (`foes_who.py`), `great.py`, each `[names]` | `beasts/`, `foes/`, `great/` | `Figures.MONSTERS`, `Figures.PETS` |
| named foes | `bosses.py [names]`, or the foe's own `bosses_*.py` | `bosses/` | `Figures.fighter` |
| talkers' faces | `tools/portraits/draw.py [names]` | `ui/faces/` | `Faces` |
| the hero, large | `tools/doll_art.py`, then `hud_art.py`, `first_art.py` | `ui/book/doll/` | `HeroDoll` |
| bestiary plates | `tools/beasts/draw.py [names]` | `ui/book/beasts/` | `CodexScreen` |
| chapter plates | `tools/plates/ash.py`, `iron.py`, `sea.py` | `ui/book/plates/` | `ChapterScreen` |
| ledgers' pictures | `tools/ledgers/*.py` | `ui/book/ledger/` | `LedgerScreen` |
| the opening | all ten scripts of `tools/opening/` (below), then `pack.py` | `ui/opening/` | `StoryPicture` |
| the title | `tools/title/title.py`, then its `pack.py`, then `tools/splash.py`; the name, `name.py` | `title/` | `TitlePicture`, `TitleScreen` |
| flames | `tools/fire.py` | `fire/` | `FireArt` |

The menus' pictures (`book_art.py`) are in `ui.md`.

## A thing: a barrel, a stall, a lamp

1. Draw it in the `things_*.py` it belongs to and run `things.py`. A line in its `WINTER` makes the twin under snow, which is worn by itself where snow lies.
2. Wider than a cell: a line in `HamletArt.WIDE`.
3. Place it: a settlement's in `Hamlet.DRESSING`, the town's in `Yards` with the age it comes at, what the post brings to a road's end in its route's `grows` (`post.json`), a feature's own with `MapLayer.stand_on` and `MapLayer.block`.
4. Run `test_hamlet` or `test_yards`.

- **A standing piece that doesn't fit is left out without a word** (`Hamlet.fits`): it wants open ground off roads, docks, doors' steps, ways out and kept cells (`Hamlet.kept_on`), and never closes a way. The two tests above say which.
- An entry says how its piece lies (`flat`, `wall`, `hung`, `moored`, `on` another): the comment over `DRESSING` tells each.
- By night `candle` burns its small flame, `lit` its `_lit` picture with a light of its own, `fire` is a camp fire at that point, and `lamp` stands the town's street lamp there.
- The rest of the land is dressed by hand too, each with a test of its name: `Farmland` round the town, `FarmAnimals`, `Landmarks` in the open country, `Waysides` by the roads, `Ruins`, `MireDressing`, `AshRuins`, `Jetty`.
- A fence's picture comes from its neighbours: ask `MapProps.fence`, never type it.
- Things that move say their `frames` or their `sway` boxes in the json. Leave a pixel or two of air on each side inside a box: as it bends, its last column is drawn on.
- What lies to be picked up is its icon at half size (`PatchesLayer.pickup`). A quest's find has a drawing of its own, `find_<item>` (`PatchesLayer.find`).

## A house, a wall, a gate, a ruin

1. On the map a house is a cluster of `roof*` cells and its `door`. It blocks whole, but for the door.
2. Draw a picture that many cells wide with `masonry.py`. Its json says `cells`, `door`, `lamp`, `sign`, `chimneys`, `sway`, `flame`.
3. Give its door a line in `HouseArt.STANDS`: without one nothing is drawn. `test_house_art` walks every map at every age.
4. In town, look at it from the Reach's road too when it stands by the north gate: `Skyline` shows the same picture there.

- Each blot of its `_lit` sheet is one window, lit at its own minute; those near the ground throw their light on it. What hangs on a house (its lantern, a window box) is in the house's picture.
- A burnt house and a frame going up are found by their plot: `burnt_` or `raised_`, then its cells as 5x4 (`ruins.py`, `houses_sites.py`). A plot of a new size needs both.
- What a burnt house does to its ground is read from `Town.ruins`, never saved: its lawn (`ScorchedLawns`), its embers and smoke (`CampsLayer`) go the day its project is done. Its picture says where a pail of water lies (`pool`) and what burns in it (`fire`: x, y, and a flame of `FireArt.KINDS`): a few fires, never on a bare floor.
- A shop's board is a line in `ShopSign.BOARDS`, hung where the house's `sign` says.
- An old stone court is `Ruins`: its walls stand west of its arch and lie low east of it, and every cell that blocks is under a piece of `places.py`.
- What stands as a house without being one (a hut, a ship): `HouseArt.stand_on_row`, its width from `places.json` or a line in `HouseArt.HUBS`.
- A house a town's age adds is a line in town.json's `houses`: `Town.age_houses`, held by `test_village`.
- A wall is cells of `wall`, its picture chosen by its neighbours (`Rampart`); its gatehouse stands where a road runs through, and what one sees under the arch is a picture of its own a cell behind it (`Rampart.WAYS`): the hero walks between the two. A map with a new wall needs its stone in `Rampart.STONE`.
- What is built both ways is drawn for each, never turned. A wall up the screen is its walk between two rows of merlons and its deep side in the shade. A deck across it lies on the piles `BridgeRopes.carried` puts over water; one down the screen through shallows stands between piles (`BridgeRopes.flanked`).
- A wall up the screen is laid so that no picture follows itself (`Rampart.RUN_DOWN`). It stands before `Rampart.HIDES` cells: past a way through it, it is drawn from so many cells down, or it covers the way.
- A gate the story shuts is `GateArt`, a dungeon's way in `EntranceArt.LOOKS`: keep the cells before it bare (`clear`).

## A room

1. Its shell (walls, floor, windows in one picture, as large as the map's grid) is a function of `rooms.py`; what stands in it is in `furniture.py`, who lives there in `furniture_lived.py`, the castle in `furniture_royal.py`, the animals' in `furniture_pets.py`. A door through a side wall is a row in `SIDE`; a yard's `door` far off the plan says there is none in front.
2. Lay it out in `assets/data/interiors.json`, by map id: `shell`, then `pieces` as `[name, x, y, dx, dy]`. Names are looked up in the furniture, rooms and things.
3. Name the map in `RoomArt.ROOMS`, and in `STONE_ROOMS` for a floor of flags or `WINDOWLESS` when no day comes in.
4. `test_interiors` holds the sizes, the places, the windows, and every way open.

- The json of a piece says how it stands: `hung`, `flat`, `flame`, `panes`, `cells`. A piece laid over a fixture of the grid (a bed, a counter) is that fixture.
- What a corner bought at Odo's changes is a variant under `improved`, `"<id>:<step>"`. It takes the place of the room's own piece where it stands, hangs or lies, and a case up the wall takes what hung behind it.
- Compose round one lit centre: a fire, a table or a counter with its candle, its seats and its rug touching it. A wide room gets `post_lamp`s, at row 6 or lower: higher, their beams hide the wall.
- Past its walls lies its yard (`RoomYard`), never black: `yard` in interiors.json holds the `land` (grass, snow, rock), the `paving` by the town's age, the `court`, and `things` by their feet, clear of the shell and of the door's way (`test_room_yard`).
- A yard takes the hour and the weather through a blue dusk that keeps the room the brightest thing. What stands there is lit by `Lights.YARD` alone, so no candle shines through a wall.

## A dungeon's look

1. A look is a sheet: a painter in `dungeons.py`, run as `dungeons.py ice`. What no look has is `dungeon_more.py`, as `piece` or `piece_<look>`.
2. In `DungeonLook`: its dungeon in `LOOKS`, then `STANDS` (what each blocking cell is drawn as) and `LITTER`.
3. A colour for its stairs in `DungeonLayer.STAIR_HUE`: a look without one stops the drawing.
4. Its way in: `EntranceArt.LOOKS`. Then `test_dungeon_look`, which fails for a piece nobody drew and for what blocks unseen.
5. The rock it was cut in, seen past its walls: `<look>_rock.png` (`dungeon_deep.py`), larger than a screen, its alpha how much the dark takes; `DungeonArt.ROCK_FROM`: where in it a floor begins. What lies in it: `dungeon_caught.py`, each look's great thing first, on `DungeonArt.GREAT_ON`'s floor.
6. The Kings' Vault, a king a floor: `reign`, `light`, `lamps`, `sights` in `depths.json`, painters in `dungeon_reigns.py`, built by `features/reigns`. A light added there goes through `ReignsLayer.strong`, or it burns white in a browser.

- Its walls are strips of that sheet (`dungeon_rock.py`) laid by `DungeonWalls` along the line `DungeonShape` works out from the cells: worn and broken for the looks in `BROKEN`, corners and slants for the built ones.
- `BlockersLayer.slants` cuts and fills the cells' corners where that line slants, so one walks along it; never by water or black ice.
- The plan only reads the map.
- What is caught in the rock is low, broken, never like a floor.
- An `ice` tile is drawn frozen by `frozen.gdshaderinc`. Black ice (`glaze`) is `glaze_over` in `frozen.gdshader`, and `IceMirror` hangs whoever stands on it under their feet.
- A new planned floor that opens in the same room as another fails that test: change `DungeonFloor.ENTRANCE_SALT`, which moves the entrances alone.

## A tent and its camp

- `TentArt.SLEEPERS` says which species sleeps in which tent; the others take the `traveller`'s. A tent stands on two cells, its measures from `tents.json`: `flaps`, `lamp`, `smoke`, `door`.
- `TentArt.pitch` stands one with its shadow and its smoke. The glow before its door is a picture: a tent adds no light to a map.
- `CampsLayer.plan_camps` places a pack's tent, fire (`COOKS`: what hangs over it), bedroll and log. None may close a way (`test_ways`).

## A person, and what the hero wears

1. A villager is a look in `folk_looks.py`; run `folk.py <sprite>`. **An unknown sprite is drawn as `wat`**, so a typing mistake shows somebody else.
2. Whoever talks needs a face of the same name (below): `test_faces`.
3. Draw their clothes in the plain paintbox: `folk.py` tones them down itself (`kit.worn`).

- One rig for all: cells of 48, the ground line at 40, rows for front, right side and back. The left is the right mirrored: no letter, no scar on one side only.
- The hero is layers on that rig: `body_<item id>`, `head_<item id>`, `weapon_<sprite>`, `shield_<shape>`, `hand`. A new item that shows needs its layer in `hero.py` (`test_outfit`).
- The hero alone has two more rows, `quarter` (down and right) and `away` (up and right), standing and walking. A chest turns for both by itself (`TURN` in `hero.py`); a hat, a haircut, a shield's face or anything wider than the chest needs a map of its own for each. Take the way from `Gait.heading`.
- How the hero looks (chosen at creation, `HeroArt.CHOICES`, `--hero-look braid,jet,umber`): a cut of the hair is a drawing of its own under each hat that lets it show (`head_<hat>_<cut>`), its colour and the skin's a swap of exact tones (`swap` in hero.json, `dyes` in doll.json): in a head, those tones are the hair's and the skin's alone, the tools stop on a clash.
- What is worn is one design in three drawings: its icon (`icons_*.py`), the book's figure (`doll_art.py`) and the map (`hero.py`). Change one, bring the other two; a stranger must match them (`test_worn_colours` holds the hue). An item's `tint` dyes its steel, and the whole of a bow.
- Horns, plumes and brims are drawn to the cell's edge: `hero.py` stops at a frame that touches it.
- In a walk, the foot that stands goes back by the sheet's `stride` a frame (the hero's run 6 px, a villager 4, the others' in their json): change the two together, or the feet slide. A scene's walkers step by it too (`Cutscene._stand`). The farm's animals walk by the clock: `Herd.SPEED` is that step times their frames a second.
- The game dyes weapons, gloves and boots by the exact tones of the steel, wood, gem, skin and boot matters: draw them in no other (`test_outfit`).

## A beast, a foe, a great foe

1. Draw it in its script, and run that with its name. A foe on two legs has a person's three rows. A beast, a great foe and a named one have two, towards us and away, both going right. One that camps has `sit` and `lie` after all the rest (`test_those_that_camp_sit_and_lie`).
2. A line in `Figures.MONSTERS`. A named foe needs none: `bosses/<name>` is worn as soon as `bosses.json` has it. Nor do a pack's other looks, once drawn: `<sheet>_second` is worn by every other one of the kind, `<sheet>_leader` by an elite (`Figures.coats`).
3. How near it stands and bites is `reach.stands` in `combat.json`: a bigger drawing changes no fight (`test_combat_feel`).
4. Its plate for the bestiary (`tools/beasts/`), then `hud_art.py`, where `FACES` says where its face is. A trick's callout is in `PARTS` of `codex_art.py`.

- The rules' times win over the painter's (`FigureArt.SECONDS`). `windup` is held on its last frame while the blow is told, and `attack` plays as it lands: draw its reach out on the first frame. A named one's four show the sweep, the landing, its weight held there (`FALLS`), and it rises.
- The hero stands before a great foe, never in it: its `foot` is drawn left of its cell's middle, a giant's a step, a beast's by half its body, so that its head and paws land on them. Its shadow and glow turn with it (`EnemyDrawing.turned`). What lies where it sleeps moves too (`SledgeHall.LANTERN_AT`).
- Its `body` is the box a blade hits, and sizes its shadow and a boss's glow. It is mostly typed beside its painter: correct it when the figure changes size (`test_boss_scale`).
- What shines on it is its `_lit` sheet. The lamp a named foe holds is `lamp` in the json, a place a frame, and lights what stands by it.
- In the world, walk frames follow the ground covered (`Gait`), the sprite's own clock paused. Any other animation goes through `Enemy.play` or the hero's `_play`, which stop the gait first.
- What splits needs its `_small` sheet. A line of colour round a figure is the second argument of `Juice.fighter_material`.

## A face, a plate, a painting

- A face is 64x64, a function in a `CAST` of `tools/portraits/`, named after the villager's `sprite`, or the `id` of a talker with no small figure. `<sprite>-2` is a second mood. The README there says how to draw one.
- `doll_art.py` is the hero's face everywhere: after it, run `hud_art.py` and `first_art.py`.
- A new shield: its `shape` in `catalog.json`, then `arms.py`, `doll_art.py`, `stands.py`, `facts()` in `hero.py`, `first_art.py`.
- A chapter's plate is 184x136.
- A painting of the opening is 480x270. A 16:9 screen shows its middle 427 columns and last 240 rows, and the strip of words covers the last 38. The opening's keep under 400 KB, the endings' two under 100 (`test_opening_score`).
- The opening is eight scripts (`rooftops`, `summit`, `road`, `maren`, `supper`, `climb`, `chain`, `eye`) and the endings two (`home`, `dawn`), each painting into folders of `tools/opening/` that git ignores.
- **Run all ten before `pack.py`** (two minutes): it takes out of the game every picture whose folder isn't there.
- Once painted, `preview.py` lays a picture together without the game: `preview.py 4 3 OUT.png` is the fourth at its third second, the title's `preview.py night OUT.png` its night.

## What stands, hides and moves

- What stands is sorted by its root's y, the foot of its row (`MapLayer.stand_on`). `z_index` is for what floats over everybody: a halo, embers, a mark over a head.
- Whoever stands behind something tall is hidden by it, a thin line of light round their shape (`SeenThrough`; its shader says `SEE_THROUGH`), but for a gate or a narrow figure (`MapLayer.hides_material`). `MapLayer.see_through(sprite)` moves the sprite's origin to its foot. `test_hero_seen` tries every cell.
- A great foe shows them the same way (`EnemyDrawing.show_hero`), from the row it stands on.
- `MapLayer.sway(sprite, look)` bends cloth and reeds; a thing's `sway` boxes in its json do it by themselves.
- **Make a tween on the node it moves** (`node.create_tween()`), above all one with `set_loops`. A parent's goes on once its target is freed, and freezes the web's release build; a debug build stops it, so the desktop shows nothing.

## Collision, the camera, a blow

- The hero's body is their feet, 10x8. What blocks a cell covers its x 4 to 12 and y 7 to 15 at least (`test_map_props`), or the hero ends up inside it.
- Every blocker the map's tiles don't show goes in `MapData.covered`: spawns, pacing and arrivals read it.
- Only the `actors` layer is interpolated between physics ticks. Move an actor by tween with `TWEEN_PROCESS_PHYSICS`, and switch interpolation off inside a `SubViewport`.
- When the hero is put somewhere rather than walked there, call `world.camera_rig.cut()`.
- Never turn on the project's snapping of transforms to pixels, nor hang the camera on the hero: every step would shake.
- A hero stopped by a corner or a small thing steps round it (`PlayerMoves._aside`). The harness's `strolls` counts what still stops them.
- The weight of a blow (stop, shove, shake, flash, squash) is `Juice`, in one place, and nothing with Reduce motion (`test_blow_weight`).

## Icons

`tools/hand/icons.py` packs every icon: a thing small (16 px, `ItemIcons.texture`) and large (28 px, `ItemIcons.large`), a skill, a small mark. A new item or skill needs its drawing in an `icons_*.py` family, then `icons.py pack` (`test_item_icons`). A fight's strips are `tools/hand/spells.py`'s, laid by `SkillFx` as `skill_look.json` says.
