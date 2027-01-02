# The land, its light and its weather

Read this to touch the ground, a road, the woods, the water, the snow, a light, a shadow, the weather, a particle or any shader. What stands on the land is in `art.md`, how a drawing must look in `hand.md`, what a frame may cost in `perf.md`.

## The ground, a road, a paving

- A map's tile says which ground a cell is (`WorldTiles.GROUND_TILES`, `PunyTerrain.GROUND`: a new tile goes in both). The shader paints it from `ground.py`'s sheets and masks a cell a texel (`KeptGround`): to change grass or paving, change `ground.py`.
- The plan those shaders read is ours too: `PLAN` and `PAIRS` in `ground.py` make `assets/world/ground.png` and `ground.json`, read by `PunySheet`; `water.py` writes its codes as `PLAN_*` in `paintbox.gdshaderinc`.
- Cliffs and river banks: `crags.py` paints a corner of `land_sheet.png`, `cliffs.gdshaderinc` lays it by the rock mask of `KeptGround`. After a merge that touched that sheet, run `ground.py` again.
- **A paved street** is an area in `assets/data/streets.json`: `rect`, `ground`, `from` (the look by the town's age). Its looks are `Streets.LOOKS`, in the order of `LOOKS` in `ground.py`: `test_meadow` and `test_streets` hold both.
- Keep a row of grass between a street and the water: paving fills its whole cell and would lie on it (`test_streets`).
- Along open land (`Streets.FRAYED_BY`) a paving is lost stone by stone, the last joints grown over, great flags from the second row too (`stone_gone`); by a house's foot its stones are cut to fit.
- Two lands meet on the line `tone_bent` draws: slow bends, then bays a cell long (`EDGE_BAYS`). A road out of the snow thaws in tongues (`road_frayed`).
- The tint mask's alpha is a kind (`KIND_TONE`, `KIND_MIRE`, `KIND_FRINGE`), never a strength: no filter, no blend.
- A shader reads eight pictures of ours at most, or the browser draws no ground at all (`test_everything_loads`). So the ground's plans share one sheet (`GroundPlans`): add to it rather than bring a ninth.
- A new flat layer beside the ground's takes `light_mask |= Lights.FLOOR`, or shadows and a boss's glow skip it. Its shader includes `light_pool.gdshaderinc` before the relief, so a lamp pools on it as on the land.
- What stops the hero is the water's cells, so a bank bends inside them, never out over the land. Burnt land and snow never end on a straight line of more than three cells (`test_ash_land`, `test_woods`).
- Trails worn in the grass are laid by hand in `Meadow.TRAILS`; how tall the grass stands beside a tile is in `Meadow.PUSH`.
- Which rock is burnt is `AshLand.burnt`'s to work out, never painted in the map.
- The ash lies in the snow's own drifts, smaller (`ash_at`), quiet between them. What is drawn on it is dealt in squares from `ground.py`: long cracks (`cracks`), what the fire left, in groups (`left`). West of the Reach's line (`ash_of`) it is Blackiron's: its own inks, and what miners left (`worked`). Lit from the upper left, so never mirrored.
- A map that lies under snow is in `PunyTerrain.SNOWFIELDS`.
- The snow's drifts are the alpha of `land_shapes` (`snowdrifts` in `ground.py`), never under 1/8: Godot's import repaints the colours under a fainter alpha. Who crossed it is `crossed`, straw and twigs are `wintered` in `nature.py`.
- A road is `road_at` in `road_shape.gdshaderinc`. How each cell of it is worn is in its mask (`RoadShape._tread`): trodden pale, ruts where carts pass, grass between the wheels in open country. It is worn along itself (`RUNS_DOWN`), or the land's level strokes lie across it in ruled bands.
- The steps, clods and stones on it are `strewn` in `ground.py`. The flat stones before a door are a `doorstep_` piece, which `HouseArt` lays on bare ground alone (`Streets.BARE`).
- By a pool or a boardwalk a road lies on over the land (`RoadShape.WATERS`).
- Nothing of the land shows its cells. A road bends off them (`ROAD_BEND`, `ROAD_SWING`) but by rock and walls (`road_free`); where it ends in the open it narrows (`RoadShape.TAPER`) and the grass comes back over it, and where it leads to a bridge or a door it stays whole. A stream's two banks swing together (`BANK_SWING`), and its reeds grow in stands (`Scatter.STAND`).
- What changes the grass itself is told to the ground's shader, as the village's burnt lawns are (`ScorchedLawns`, `land_burnt`). Never lay a picture over it: only that shader knows where a road's edge runs.
- A road in the snow is trodden (`snow_road_at`), its stones come up where the wind has blown (`snowed`), and a low sun is rose, not gold (`Lights.frosted`).
- Inland water is three cells thick at least, and more than two cells from the sea (`test_inland_water`).
- `WaterMirror` hangs who and what stands on a north bank under its own foot, in inland water alone; `bank_in_water` says where the water is, for it as for the ground. `PolishedFloor` does it underground, walls and flames too: the Vault's stone, the Cellars' puddles.
- What a feature draws a cell as, without changing the map, goes in `MapView.drawn_as` while planning.

## Woods and what grows

- `Woods.LOOKS` lists the trees of each kind of wood, `Woods.REGIONS` which grow where. `Scatter.SCATTER` is the field's decor, `Scatter.DETAIL` the small things in the grass.
- Only what stands in the water is drawn wet: a reed has a `_wet` picture for a bank's spots (`GroundDetail.in_water`), and a tree has no waterline of its own.
- To add a tree: draw it in `trees.py`, run `nature.py`, name it in a look. Its json says `sway`, `lies` or `wade`.
- Everything is dealt by a hash of its cell, never by the game's dice, so a map is the same at each visit and beside its neighbour.
- Under a ridge's woods the crown layer is only the dark floor. Its edge is the shader's, not its tiles': `wood_edge` says how far in a pixel is and how it looks at the light, `wood_leaf` lays whole leaves along it, `wood_floor` inks it (the `underwood` ramp).
- Forests are walked through. Nothing grows over what must be seen: a new kind of thing standing in the open adds its cells to `MapView.bare`.

## Weather and water

- A region's air is `Weather.AIRS`, its colours `Weather.MOODS`, what falls is in `Atmosphere`. To add an air: a kind in `KINDS` (in `DRAWN` too if the pass over the screen draws it), its mood, its particles, then `test_weather`.
- In the woods the sun or the moon comes down in shafts (`shafts` in `atmosphere.gdshader`, its light `LightRig.shaft_light`): fixed to the ground, always at one slant (a turning one swept the ground as the hero walked), in whole tones.
- Showers, storms and the Frostgate's northern lights (`NorthernLights`) come from the world's clock: nothing is saved and nothing rolls dice.
- The rain's drops and colour are the air's pass (`atmosphere.gdshader`), its light `Weather.RAIN_LIGHT` and `STORM_LIGHT`. It darkens to teal and keeps its colours: a grey veil turns every green to mud.
- The clouds are one drawn sheet (`clouds.py`). By day it is their shadows, by night, wider, what the moon doesn't light (`NIGHT_WIDER`). Keep them broad: a small one reads as a see-through disc on a roof.
- The moon and its shadows are `DayNight.moon_cast` and `moonlit.gdshaderinc`. Ground lit past 0.45 blooms (`glow_mask`): a pale road by night stays under it.
- **Three flashes in five seconds at most, whatever asks** (`Weather.may_flash`), for players' safety; one slow swell with Flashes off or Reduce motion.
- Where rain wets the ground and gathers is `PuddlesLayer`: behind a house too, whose lawn shows past the slope of its roof. What may be waded is `MapData.shallows`, drawn by `Wading`.
- In the sea cave what is waded is clear, its bed seen from bank to bank, and what bars the way is dark, with foam along its banks (`sea_over` in `dungeon.gdshader`; the tide says which, `barred`). Nothing else tells a player: keep the two apart.
- Saltmere's sea is `sea.gdshaderinc`. Its bed is the map's own `shore`, `sea` and `deep_sea` cells, eased into one slope (`KeptGround.bed_image`): to run a bar of sand out or sink a hole, draw it in `maps-src/saltmere.txt`, three cells wide at least, ending before the last row (it runs on past the map). The swell, the moon and the lamps on it share one `lift`.
- What floats says so with `MapLayer.float_on` and its waterline: the sea holds its picture (`reflections.gdshader`, eight on a map at most) and it casts no shadow. The sea mirrors no bank, its surf breaks there.
- A pier's posts are told twice, in `Jetty` and in `reflections.gdshader` (`PILE_FOOT`, `LEG_FOOT`): change both.

## Light at night

- The dark and every light are the `LightRig`'s. A light is `Lights.make(at, radius, color, energy, flicker)`, added to the view's `props`: it burns as the dark comes, by itself.
- The colour of an hour or a place is in `Lights` (`DAY_LIGHT`, `NIGHT`, `INDOOR_NIGHT`, `UNDERGROUND`): change it there, never in a shader.
- **A lamp shows a thing's own colour**: every light mixes (`Lights.make`), and `LAMP_SHOWS` says how two meet: in a room, a cave, by day they add up, to a point (`LAMP_ROOM`); under the night's sky they don't. So every shader of the world ends its `light()` in it; one with no form to round includes `plain_light.gdshaderinc` (`test_relief`).
- **A figure never burns out** (`FIGURE`, `fighter.gdshader`): by any number of lamps, anywhere, it comes as near its own day as they are, as warm as the flame, and every tone it is drawn in stays. Its outline is kept for the rims.
- On snow a lamp lies gold (`LAMP_ON_SNOW`): what is white takes the flame's colour, having none to give back. A room's open door throws the same pool on its yard (`SPILL_DOOR`), and the dusk over the yard gives way in it.
- Warm light is amber, never pink: `Lights.AMBER` by dusk, and a glow that keeps its hue as it clears the screen (`bloom.gdshader`).
- Its size is `Lights.reach`, never `texture_scale`: the ground's shader reads the reach from it.
- **Fifteen lights at most on one canvas item** (`Lights.PER_ITEM`); one more stops in a straight edge on the ground. Tiles are drawn in blocks of 8x8 cells for that, and `test_night_light` counts every map, the town at every age.
- So prefer, in this order: a flame with a halo and no light (`PropsLayer.burn`), a glow that is only a picture (`Lights.glow_texture`, as before a tent), one light for close lamps (`Lamps.lit_among`), a light of its own.
- What shines wears `Lights.unshaded()` or `Lights.glow()`, on a `_lit` picture over the day's.
- To be lit at dusk, add it to a list of the `MapView`: `night_glows` at nightfall, `hut_glows` at its own minute (give it a `cell` meta). Its light goes with it: `set_meta("light", light)`.
- A street lamp's look is in `LampArt.LOOKS`, chosen by `PropsLayer.look_of`; what it hangs from, by map and row, in `LampArt.ARMS`.
- The hero has a light only while carrying a lantern (`Lights.LANTERNS`).
- After a change to the ground, the night or `fighter.gdshader`, compare a foe and its tell before and after, by day and by night: they must read at least as well.

## Shadows

- By day, what the map's plan stands casts by itself (`ShadowsLayer`). What your code stands calls `MapLayer.cast(view, foot, wide, tall)`.
- A house casts its roofs, not a box: the `roofs` of its json, measured on its picture by `roofs.py` whenever `kit.py` packs it. See each fit with `python -B tools/hand/roofs.py OUT.png`; a shape it can't read goes in its `HAND`.
- They turn with the hours, east at sunrise, south-east at sunset (`DayNight.SHADOW_TURNS`), never west or north: our art is lit from the upper left.
- What darkens the open land takes its colour from `sky_shade`, which spares it the hour's gold: any other blue turns warm earth grey or green. Bare earth and straw are spared some of it too (`earth_lit`), or a low sun turns them neon orange.
- A lamp or a sign on a post needs its foot's width in `ShadowsLayer.POSTS`, or it casts a block.
- By night the three lamps nearest the hero cast (`NightShadows`, off by default in Options), on the floor alone. Occluders come from what stands: place none by hand.
- A flame less than a cell from something's foot casts nothing (`NightShadows.AGAINST`): the shadow would be a hard wedge.
- A `DirectionalLight2D` that casts darkens what stands too, whatever its masks. The lightning casts from a far `PointLight2D`.
- Every figure has its oval under the feet (`EnemyDrawing.ground_shadow`), in the land's one shade (`SHADE` in `sky_shade.gdshaderinc`).

## Rim light and relief

- `Relief.dress` gives every plain standing `Sprite2D` its rounded light and its rim, at the drawing's end and for what comes later. It skips an `AnimatedSprite2D` and whatever has a material.
- What holds a light wears `Relief.lamp_post()`, so its own flame draws no line on it.
- The rim is one line on the side that faces a light, in that light's colour: a flame's amber, a spell's own, the moon's silver or the northern lights' own (`sky_glow`), a low sun's gold, the burning village's ember (`ash_rim`). At noon it is only the thing's own tone. The sky's side turns with the shadows. A side flush with the picture's border gets none: leave the empty pixel.
- A figure (`FIGURE`) is lit as a whole from one side, worked out from its feet to the lamp: its far side darker, its front dimmer with the lamp behind it.
- To rim in a new shader: `#define RELIEF_RIM` before including `relief.gdshaderinc`, say `RIM_FIND(0)`, then `MOONLIT_SKY`, as `see_through.gdshader` does.
- A shader that writes `NORMAL_MAP` turns normal mapping on for good: include `relief.gdshaderinc` and write `RELIEF_FLAT` when relief is off (`test_relief`).

## A shader

- The desktop's canvas is linear, the browser's is not. Colour maths over the world goes through `linear.gdshaderinc`: `to_display` to read, `to_canvas` to write (`test_desktop_look`). It bends a vertex's colour too: never hand numbers over in one.
- `COLOR` already holds the texel times its modulate. `TEXTURE` is read inline in `fragment()` alone, never in a function of yours nor handed to one: the browser then draws as if there were no shader.
- Never name a global uniform like a local of any shader (`rim` broke the web's). Globals are declared in project.godot's `[shader_globals]`.
- Move by `world_time` and `world_wind`, never `TIME`: they stop on pause and with Reduce motion.
- Think in whole art pixels: no `fwidth` (it lights only their seams), and never fade by a chequer, which reads as a pattern. Noise, wind, colours and the moon's blue are shared in `noise`, `wind`, `paintbox` and `moonlit.gdshaderinc`.
- `ShaderWarm` compiles every file of `shaders/` before it is seen, as a sprite. One drawn on a mesh (`ON_MESHES`), a polygon or particles, or a new `CanvasItemMaterial` blend, must be added there, or it stutters at first sight.
- A veil or shade over the world is `unshaded`, or the night darkens it twice.
- No alpha looks right on both canvases: a black veil takes `DesktopLook.veil`, a coloured one is mixed in the screen's colours, as in `hurt_edge.gdshader`.
- Take a picture with `DesktopLook.snapshot`, never the viewport's raw image. No `WorldEnvironment` glow: it lifts the HUD too.
- A shader over the screen needs its own `BackBufferCopy` to see the pass before it (`LightRig`).
- A shader the browser refuses says so nowhere else: after a change, read the `errors` of `play.py` (`playtest.md`).

## Smoke, fire, particles

- **A `CPUParticles2D` draws from the game's dice when it is made**, and shifts every seeded fight and flow after it. Use a shader on a quad, or your own seeded dice as `Atmosphere` does for the mist.
- Chimney and camp smoke is `SettlementsLayer.add_smoke_thread(view, at, look)`, its looks in `SMOKE`.
- Flames are `FireArt.frames`; a burning house's fires are `FireArt.ruin` or `FireArt.roof`, its smoke `fire_plume.gdshader`. Their light is `Lights.BLAZE`: a stronger or yellower one washes the ground of its colours. The small life of the air (embers, fireflies, dust, splashes) is `Motes`.
- To add one: a function beside `Motes.make_embers`, kept over the view by `Atmosphere`, among its `particles` if it goes on, its `makers` if it is a burst.
- Particles that glow take no light (`light_mask` 0), or the browser compiles them again as the first lamp reaches them.
- With Reduce motion nothing falls, rises or blows.
