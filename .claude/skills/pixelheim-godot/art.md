# Art: how a picture gets into the game, and how it is lit

Read this to redraw or add anything seen in the world, to light it, shade it or move it, and to know which script packs which sheet. `hand.md` says how a drawing must look; menus are in `ui.md`.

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
- A png or a json is exported by itself. Any other kind of file needs `include_filter` in export_presets.cfg (`test_export.py`).
- A colour is changed in `kit.py` and nowhere else, then every script that uses it is run again. The shaders' colours come from it too, by `water.py` (`test_paintbox`).

## Who draws what, and who stands it

Scripts are in `godot/tools/hand/` unless a folder is named, sheets in `godot/assets/world/` unless `ui/`, `title/` or `fire/` is.

| Pictures | Script | Sheets | Stood by |
|---|---|---|---|
| lamps, stalls, carts, fences, finds | `things.py`, which packs every `things_*.py` | `things` | `HamletArt`, `PropsLayer`, `MapProps` |
| decks of piers and bridges | `things_harbour.py`, run by itself | `decks.png` | `PunyTerrain.deck` |
| walls, gates, cave mouths, ship | `places.py`, which packs every `places_*.py` | `places` | `Rampart`, `GateArt`, `EntranceArt`, `HouseArt` |
| houses | `houses_town.py`, `homes.py` (with `ruins.py`), `houses_hubs.py`, `houses_sites.py`, `houses_far.py` | `houses_*` | `HouseArt` |
| the burnt farms, burnt and come back | `steads.py` (with `ruins.py`, `trees.py`) | `steads` | `AshRuins` |
| tents, fire rings, bedrolls | `tents.py` | `tents` | `TentArt`, `CampsLayer` |
| what a story scene lays down | `story.py` | `story` | `Cutscene` (a `prop` step) |
| rooms | `rooms.py`, `furniture.py` | `shells`, `rooms`, `furniture` | `RoomArt`, `RoomsLayer` |
| dungeons | `dungeons.py [look]`, `dungeon_more.py` | `dungeon_*` | `DungeonLook`, `DungeonArt`, `DungeonLayer` |
| trees, bushes, reeds, crops, rocks | `nature.py` (with `trees.py`, `fields.py`) | `nature` | `Woods`, `Scatter`, `GroundDetail` |
| shop boards | `signs.py` | `signs` | `ShopSign` |
| grass, roads, paving, soil | `ground.py` | `land_*.png` | `meadow.gdshaderinc` |
| the square's floor | `square.py` | `square_2..4.png` | `Streets.floor_of` |
| water, banks, sand, rock | `water.py` | `shaders/paintbox.gdshaderinc` | the ground's shaders |
| the hero in all they wear | `hero.py` (`rig.py`, `arms.py`) | `hero/` | `HeroArt` |
| villagers | `folk.py [names]` (`folk_looks.py`) | `folk/` | `Figures.villager` |
| beasts, foes on two legs, great beasts | `beasts.py` (`farm.py`), `foes.py` (`foes_who.py`), `great.py`, each `[names]` | `beasts/`, `foes/`, `great/` | `Figures.MONSTERS`, `Figures.PETS` |
| named foes | `bosses.py [names]`, or the foe's own `bosses_*.py` | `bosses/` | `Figures.fighter` |
| talkers' faces | `tools/portraits/draw.py [names]` | `ui/faces/` | `Faces` |
| the hero, large | `tools/doll_art.py`, then `hud_art.py`, `first_art.py` | `ui/book/doll/` | `HeroDoll` |
| bestiary plates | `tools/beasts/draw.py [names]` | `ui/book/beasts/` | `CodexScreen` |
| chapter plates | `tools/plates/ash.py`, `iron.py`, `sea.py` | `ui/book/plates/` | `ChapterScreen` |
| ledgers' pictures | `tools/ledgers/*.py` | `ui/book/ledger/` | `LedgerScreen` |
| the opening | all eight scripts of `tools/opening/` (below), then `pack.py` | `ui/opening/` | `StoryPicture` |
| the title | `tools/title/title.py`, then its `pack.py`, then `tools/splash.py` | `title/` | `TitlePicture` |
| flames | `tools/fire.py` | `fire/` | `FireArt` |

The menus' own pictures (`book_art.py` and its like) are in `ui.md`.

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
4. In town, draw its `far_` twin too (`houses_far.py`), for the Reach.

- Each blot of its `_lit` sheet is one window, lit at its own minute; those near the ground throw their light on it. What hangs on a house (its lantern, a window box) is in the house's picture.
- A burnt house and a frame going up are found by their plot: `burnt_` or `raised_`, then its cells as 5x4 (`ruins.py`, `houses_sites.py`). A plot of a new size needs both.
- A shop's board is a line in `ShopSign.BOARDS`, hung where the house's `sign` says.
- What stands as a house without being one (a hut, a ship): `HouseArt.stand_on_row`, its width from `places.json` or a line in `HouseArt.HUBS`.
- A house a town's age adds is a line in town.json's `houses`: `Town.age_houses`, held by `test_village`.
- A wall is cells of `wall`, its picture chosen by its neighbours (`Rampart`); its gatehouse stands where a road runs through. A map with a new wall needs its stone in `Rampart.STONE`.
- A gate the story shuts is `GateArt`, a dungeon's way in `EntranceArt.LOOKS`: keep the cells before it bare (`clear`).

## A room

1. Its shell (walls, floor, windows in one picture, as large as the map's grid) is a function of `rooms.py`; what stands in it is in `furniture.py`.
2. Lay it out in `assets/data/interiors.json`, by map id: `shell`, then `pieces` as `[name, x, y, dx, dy]`. A name is looked up in the furniture, the rooms and the things.
3. Name the map in `RoomArt.ROOMS`, and in `STONE_ROOMS` for a floor of flags or `WINDOWLESS` when no day comes in.
4. `test_interiors` holds the sizes, the places, the windows, and every way open.

- The json of a piece says how it stands: `hung`, `flat`, `flame`, `panes`, `cells`. A piece laid over a fixture of the grid (a bed, a counter) is that fixture.
- What a corner bought at Odo's changes is a variant under `improved`, `"<id>:<step>"`.
- Past its walls lies its yard (`RoomYard`), never black: `yard` in interiors.json holds the `land` (grass, snow, rock), the `paving` by the town's age, the `court`, and `things` by their feet, clear of the shell and of the door's way (`test_room_yard`).
- A yard takes the hour and the weather through a blue dusk that keeps the room the brightest thing. What stands there is lit by `Lights.YARD` alone, so no candle shines through a wall.

## A dungeon's look

1. A look is a sheet: a painter in `dungeons.py`, run as `dungeons.py ice`. What no look has is `dungeon_more.py`, as `piece` or `piece_<look>`.
2. In `DungeonLook`: its dungeon in `LOOKS`, then `STANDS` (what each blocking cell is drawn as) and `LITTER`.
3. A colour for its stairs in `DungeonLayer.STAIR_HUE`: a look without one stops the drawing.
4. Its way in: `EntranceArt.LOOKS`. Then `test_dungeon_look`, which fails for a piece nobody drew and for what blocks unseen.
5. The rock it was cut in, half seen past its walls: a seamless sheet in `dungeon_deep.py`, and what lies caught in it in `dungeon_caught.py`, the first of each look's `CAUGHT` its one great thing, on `DungeonArt.GREAT_ON`'s floor.

- The plan only reads the map, and never changes it.
- What is caught in the rock is seen at the second look: low, broken, never like a floor one could walk. Redraw whatever looks back (an eye, a mask, a grin).
- An `ice` tile is drawn frozen wherever it lies, by `frozen.gdshaderinc`.
- A new planned floor that opens in the same room as another fails that test: change `DungeonFloor.ENTRANCE_SALT`, which moves the entrances alone.

## A tent and its camp

- `TentArt.SLEEPERS` says which species sleeps in which tent; the others take the `traveller`'s. A tent stands on two cells, its measures from `tents.json`: `flaps`, `lamp`, `smoke`, `door`.
- `TentArt.pitch` stands one with its shadow and its smoke. The glow before its door is a picture: a tent adds no light to a map.
- `CampsLayer.plan_camps` places a pack's tent, fire, bedroll and log. None of them may close a way (`test_ways`).

## A person, and what the hero wears

1. A villager is a look in `folk_looks.py`; run `folk.py <sprite>`. **An unknown sprite is drawn as `wat`**, so a typing mistake shows somebody else.
2. Whoever talks needs a face of the same name (below): `test_faces`.
3. Draw their clothes in the plain paintbox: `folk.py` tones them down itself (`kit.worn`).

- One rig for all: cells of 48, the ground line at 40, rows for front, right side and back. The left is the right mirrored: no letter, no scar on one side only.
- The hero is layers on that rig: `body_<item id>`, `head_<item id>`, `weapon_<sprite>`, `shield_<shape>`, `hand`. A new item that shows needs its layer in `hero.py` (`test_outfit`).
- In a walk, the foot that stands goes back by the sheet's `stride` a frame (the hero's run 6 px, a villager 4, the others' in their json): change the two together, or the feet slide. A scene's walkers step by it too (`Cutscene._stand`). The farm's animals walk by the clock: `Herd.SPEED` is that step times their frames a second.
- The game dyes weapons, gloves and boots by the exact tones of the steel, wood, gem, skin and boot matters: draw them in no other (`test_outfit`).

## A beast, a foe, a great foe

1. Draw it in its script, and run that with its name. A foe on two legs has a person's three rows. A beast, a great foe and a named one have two, towards us and away, both going right.
2. A line in `Figures.MONSTERS`. A named foe needs none: `bosses/<name>` is worn as soon as `bosses.json` has it.
3. How near it stands and bites is `reach.stands` in `combat.json`, a rule and not a measure of its picture: `test_combat_feel` holds that a bigger drawing changes no fight.
4. Its plate for the bestiary (`tools/beasts/`), then `hud_art.py`, where `FACES` says where its face is. A trick's callout is in `PARTS` of `codex_art.py`.

- The rules' times win over the painter's (`FigureArt.SECONDS`). `windup` is held on its last frame while the blow is told, and `attack` plays as it lands: draw its reach out on the first frame.
- Its `body` is the box a blade hits, and sizes its shadow and a boss's glow. It is mostly typed beside its painter: correct it when the figure changes size (`test_boss_scale`).
- What shines on it is its `_lit` sheet. The lamp a named foe holds is `lamp` in the json, a place a frame, and lights what stands by it.
- In the world, walk frames follow the ground covered (`Gait`), the sprite's own clock paused. Any other animation goes through `Enemy.play` or the hero's `_play`, which stop the gait first.
- What splits needs its `_small` sheet. A line of colour round a figure is the second argument of `Juice.fighter_material`.

## A face, a plate, a painting

- A face is 64x64, a function in a `CAST` of `tools/portraits/`, named after the villager's `sprite`, or the `id` of a talker with no small figure. `<sprite>-2` is a second mood. The README there says how to draw one.
- `doll_art.py` is the hero's face everywhere: after it, run `hud_art.py` and `first_art.py`.
- A chapter's plate is 184x136.
- A painting of the opening is 480x270. A 16:9 screen shows its middle 427 columns and last 240 rows, and the strip of words covers the last 38. `pack.py` refuses more than 400 KB in all.
- The opening is eight scripts (`rooftops`, `summit`, `road`, `maren`, `supper`, `climb`, `chain`, `eye`), each painting into folders of `tools/opening/` that git ignores.
- **Run all eight before `pack.py`** (90 seconds): it takes out of the game every picture whose folder isn't there.
- Once painted, `preview.py` lays a picture together without the game: `preview.py 4 3 OUT.png` is the fourth at its third second, the title's `preview.py night OUT.png` its night.

## The ground, a road, a paving

- A map's tile says which ground a cell is (`WorldTiles.GROUND_TILES`, `PunyTerrain.GROUND`: a new tile goes in both). The shader paints it from `ground.py`'s sheets and masks a cell a texel (`KeptGround`): to change grass or paving, change `ground.py`.
- **A paved street** is an area in `assets/data/streets.json`: `rect`, `ground`, `from` (the look by the town's age). Its looks are `Streets.LOOKS`, in the order of `LOOKS` in `ground.py`: `test_meadow` and `test_streets` hold both.
- Keep a row of grass between a street and the water: paving fills its whole cell and would lie on it (`test_streets`).
- The tint mask's alpha is a kind (`KIND_TONE`, `KIND_MIRE`, `KIND_FRINGE`), never a strength: no filter, no blend.
- A shader reads eight pictures of ours at most, or the browser draws no ground at all (`test_everything_loads`). So the ground's plans share one sheet (`GroundPlans`): add to it rather than bring a ninth.
- A new flat layer beside the ground's takes `light_mask |= Lights.FLOOR`, or shadows and a boss's glow skip it. Its shader includes `light_pool.gdshaderinc` before the relief, so a lamp pools on it as on the land.
- What stops the hero is the water's cells, so a bank bends inside them, never out over the land. Burnt land and snow never end on a straight line of more than three cells (`test_ash_land`, `test_woods`).
- Trails worn in the grass are laid by hand in `Meadow.TRAILS`; how tall the grass stands beside a tile is in `Meadow.PUSH`.
- Which rock is burnt is `AshLand.burnt`'s to work out, never painted in the map.
- A map that lies under snow is in `PunyTerrain.SNOWFIELDS`.
- The snow's drifts are the alpha of `land_shapes` (`snowdrifts` in `ground.py`), never under 1/8: Godot's import repaints the colours under a fainter alpha. Who crossed it is `crossed`, straw and twigs are `wintered` in `nature.py`.
- A road in the snow is trodden (`snow_road_at`), its stones come up where the wind has blown (`snowed`), and a low sun is rose, not gold (`Lights.frosted`).
- Inland water is three cells thick at least, and more than two cells from the sea (`test_inland_water`).
- What a feature draws a cell as, without changing the map, goes in `MapView.drawn_as` while planning.

## Woods and what grows

- `Woods.LOOKS` lists the trees of each kind of wood, `Woods.REGIONS` which grow where. `Scatter.SCATTER` is the field's decor, `Scatter.DETAIL` the small things in the grass.
- To add a tree: draw it in `trees.py`, run `nature.py`, name it in a look. Its json says `sway`, `lies` or `wade`.
- Everything is dealt by a hash of its cell, never by the game's dice, so a map is the same at each visit and beside its neighbour.
- Forests are walked through. Nothing grows over what must be seen: a new kind of thing standing in the open adds its cells to `MapView.bare`.

## Light at night

- The dark and every light are the `LightRig`'s. A light is `Lights.make(at, radius, color, energy, flicker)`, added to the view's `props`: it burns as the dark comes, by itself.
- The colour of an hour or a place is in `Lights` (`DAY_LIGHT`, `NIGHT`, `INDOOR_NIGHT`, `UNDERGROUND`): change it there, never in a shader.
- Its size is `Lights.reach`, never `texture_scale`: the ground's shader reads the reach from it.
- **Fifteen lights at most on one canvas item** (`Lights.PER_ITEM`); one more stops in a straight edge on the ground. Tiles are drawn in blocks of 8x8 cells for that, and `test_night_light` counts every map, the town at every age.
- So prefer, in this order: a flame with a halo and no light (`PropsLayer.burn`), a glow that is only a picture (`Lights.glow_texture`, as before a tent), one light for close lamps (`Lamps.lit_among`), a light of its own.
- What shines wears `Lights.unshaded()` or `Lights.glow()`, on a `_lit` picture over the day's.
- To be lit at dusk, add it to a list of the `MapView`: `night_glows` at nightfall, `hut_glows` at its own minute (give it a `cell` meta). Its light goes with it: `set_meta("light", light)`.
- A street lamp's look is in `LampArt.LOOKS`, chosen by `PropsLayer.look_of`.
- The hero has a light only while carrying a lantern (`Lights.LANTERNS`).
- After a change to the ground, the night or `fighter.gdshader`, compare a foe and its tell before and after, by day and by night: they must read at least as well.

## Shadows

- By day, what the map's plan stands casts by itself (`ShadowsLayer`). What your code stands calls `MapLayer.cast(view, foot, wide, tall)`.
- A lamp or a sign on a post needs its foot's width in `ShadowsLayer.POSTS`, or it casts a block.
- By night the three lamps nearest the hero cast (`NightShadows`, off by default in Options), on the floor alone. Occluders come from what stands: place none by hand.
- A flame less than a cell from something's foot casts nothing (`NightShadows.AGAINST`): the shadow would be a hard wedge.
- A `DirectionalLight2D` that casts darkens what stands too, whatever its masks. The lightning casts from a far `PointLight2D`.
- Every figure has its oval under the feet (`EnemyDrawing.ground_shadow`).

## Rim light and relief

- `Relief.dress` gives every plain standing `Sprite2D` its rounded light and its rim, at the drawing's end and for what comes later. It skips an `AnimatedSprite2D` and whatever has a material.
- What holds a light wears `Relief.lamp_post()`, so its own flame draws no line on it.
- The rim is a crescent on the side that faces a light: the lamp's gold, the moon's silver, the sun thinning the outline to the thing's own tone at noon and gilding it when low. It turns with the outline (`rim_bend`, the air three texels round) and lights a texel or two inside it. A side flush with the picture's border gets none: leave the empty pixel.
- To rim in a new shader: `#define RELIEF_RIM` before including `relief.gdshaderinc`, say `RIM_FIND(0)`, then `MOONLIT_SKY`, as `see_through.gdshader` does.
- A shader that writes `NORMAL_MAP` turns normal mapping on for good: include `relief.gdshaderinc` and write `RELIEF_FLAT` when relief is off (`test_relief`).

## A shader

- The desktop's canvas is linear, the browser's is not. Colour maths over the world goes through `linear.gdshaderinc`: `to_display` to read, `to_canvas` to write (`test_desktop_look`).
- `COLOR` already holds the texel times its modulate. `TEXTURE` is read inline in `fragment()` alone, never in a function of yours nor handed to one: the browser then draws as if there were no shader.
- Never name a global uniform like a local of any shader (`rim` broke the web's). Globals are declared in project.godot's `[shader_globals]`.
- Move by `world_time` and `world_wind`, never `TIME`: they stop on pause and with Reduce motion.
- Think in whole art pixels: no `fwidth` (it lights only their seams), and never fade by a chequer, which reads as a pattern. Noise, wind, colours and the moon's blue are shared in `noise`, `wind`, `paintbox` and `moonlit.gdshaderinc`.
- `ShaderWarm` compiles every file of `shaders/` before it is seen, as a sprite. One drawn on a polygon or particles, or a new `CanvasItemMaterial` blend, must be added there, or it stutters at first sight.
- A veil or shade over the world is `unshaded`, or the night darkens it twice.
- No alpha looks right on both canvases: a black veil takes `DesktopLook.veil`, a coloured one is mixed in the screen's colours, as in `hurt_edge.gdshader`.
- Take a picture with `DesktopLook.snapshot`, never the viewport's raw image. No `WorldEnvironment` glow: it lifts the HUD too.
- A shader over the screen needs its own `BackBufferCopy` to see the pass before it (`LightRig`).
- A shader the browser refuses says so nowhere else: after a change, read the `errors` of `play.py` (`playtest.md`).

## What stands, hides and moves

- What stands is sorted by its root's y, the foot of its row (`MapLayer.stand_on`). `z_index` is for what floats over everybody: a halo, embers, a mark over a head.
- Whoever stands behind something tall is seen in it, in its shade, pixel for pixel (`SeenThrough` lays the hero and the fight on a small picture; the piece's shader says `SEE_THROUGH`): `MapLayer.see_through(sprite)` moves the sprite's origin to its foot, which is compared with their feet. `test_hero_seen` stands the hero on every cell.
- `MapLayer.sway(sprite, look)` bends cloth and reeds; a thing's `sway` boxes in its json do it by themselves.
- **Make a tween on the node it moves** (`node.create_tween()`), above all one with `set_loops`. A parent's goes on once its target is freed, and freezes the web's release build; a debug build stops it, so the desktop shows nothing.

## Smoke, fire, particles

- **A `CPUParticles2D` draws from the game's dice when it is made**, and shifts every seeded fight and flow after it. Use a shader on a quad, or your own seeded dice as `Atmosphere` does for the mist.
- Chimney and camp smoke is `SettlementsLayer.add_smoke_thread(view, at, look)`, its looks in `SMOKE`.
- Flames are `FireArt.frames`. The small life of the air (embers, fireflies, dust, splashes) is `Motes`.
- To add one: a function beside `Motes.make_embers`, kept over the view by `Atmosphere`, among its `particles` if it goes on, its `makers` if it is a burst.
- Particles that glow take no light (`light_mask` 0), or the browser compiles them again as the first lamp reaches them.
- With Reduce motion nothing falls, rises or blows.

## Weather and water

- A region's air is `Weather.AIRS`, its colours `Weather.MOODS`, what falls is in `Atmosphere`. To add an air: a kind in `KINDS` (in `DRAWN` too if the pass over the screen draws it), its mood, its particles, then `test_weather`.
- Showers and storms come from the world's clock: nothing is saved and nothing rolls dice.
- The rain's drops and colour are the air's pass (`atmosphere.gdshader`), its light `Weather.RAIN_LIGHT` and `STORM_LIGHT`. It darkens to teal and keeps its colours: a grey veil turns every green to mud.
- The moon, its shadows and its drifting clouds are `DayNight.moon_cast`, `moonlit.gdshaderinc` and `cloud_shape.gdshaderinc`. Ground lit past 0.45 blooms (`glow_mask`): a pale road by night stays under it.
- **Three flashes in five seconds at most, whatever asks** (`Weather.may_flash`), for players' safety; one slow swell with Flashes off or Reduce motion.
- Where rain gathers is `PuddlesLayer`, what may be waded is `MapData.shallows`, drawn by `Wading`.
- Saltmere's sea is `sea.gdshaderinc`. Its bed is the map's own `shore`, `sea` and `deep_sea` cells, eased into one slope (`KeptGround.bed_image`): to run a bar of sand out or sink a hole, draw it in `maps-src/saltmere.txt`, three cells wide at least. The swell, the moon and the lamps on it share one `lift`.
- What floats says so with `MapLayer.float_on` and its waterline: the sea holds its picture (`reflections.gdshader`, eight on a map at most) and it casts no shadow. The sea mirrors no bank, its surf breaks there.
- A pier's posts are told twice, in `Jetty` and in `reflections.gdshader` (`PILE_FOOT`, `LEG_FOOT`): change both.

## Collision, the camera, a blow

- The hero's body is their feet, 10x8. What blocks a cell covers its x 4 to 12 and y 7 to 15 at least (`test_map_props`), or the hero ends up inside it.
- Every blocker the map's tiles don't show goes in `MapData.covered`: spawns, pacing and arrivals read it.
- Only the `actors` layer is interpolated between physics ticks. Move an actor by tween with `TWEEN_PROCESS_PHYSICS`, and switch interpolation off inside a `SubViewport`.
- When the hero is put somewhere rather than walked there, call `world.camera_rig.cut()`.
- Never turn on the project's snapping of transforms to pixels, nor hang the camera on the hero: every step would shake.
- A hero who catches a corner by a hair is stepped round it by `Ways.past_corner` and `PlayerMoves._past_body`: no need to widen a way for that.
- The weight of a blow (stop, shove, shake, flash, squash) is `Juice`, in one place, and nothing with Reduce motion (`test_blow_weight`).

## Icons

`tools/hand/icons.py` packs every icon: a thing small (16 px, `ItemIcons.texture`) and large (28 px, `ItemIcons.large`), a skill, a small mark. A new item or skill needs its drawing in an `icons_*.py` family, then `icons.py pack` (`test_item_icons`). A fight's strips are `tools/hand/spells.py`'s, laid by `SkillFx` as `skill_look.json` says.
