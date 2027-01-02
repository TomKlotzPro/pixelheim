# Performance: what a frame may cost, and how to know

Read before adding work every frame, nodes to a map, a light, a shader, a viewport or a sound, and when a `cpu-` flow is red.

A frame at 60 Hz is 16.7 ms. The browser is the slowest place the game runs: one thread for everything, scripts about three times the desktop's price. A steady frame there takes about a quarter of it, so there is room for light, shaders, particles and animation.

What a player feels is never the mean. It is the one long frame.

## The limits, and what holds them

| What | Limit | Held by |
|---|---|---|
| The scripts of a steady frame, in eight busy places | `paced=`, a number each | the `cpu-` flows and `loot-five` |
| One frame while playing, in the browser | 20 ms | nobody: `play.py keys` lists every longer one |
| A map drawn beside the hero | 3 ms a frame | `Neighbours.BUDGET_MS` |
| A map drawn behind a door's fade | 10 ms a frame | `MapAhead.BUDGET_MS` |
| Lights reaching one canvas item | 15, four of them kept for what moves | `test_night_light` |
| Lamps casting shadows at once | 3 | `NightShadows.LAMPS` |
| Pictures of ours one shader reads | 8 | `test_everything_loads` |
| A picture's width or height | 4096 px | `test_everything_loads` |
| The Reach's ground kept in memory | 3 MB | `test_kept_ground` |

## Measuring

| Question | Run | Read |
|---|---|---|
| Did the scripts get dearer? | `flows.sh --quiet cpu-night cpu-town` | `paced=`, and `cpu=` in ms, median/95th |
| What does a frame cost in the browser, drawing included? | `web_perf.py --only night,town` | frame, physics, process, render, draws, nodes |
| What does the picture cost the graphics card? | the same `--screenshot … cpu --wait 4` at 1280x720 and at 2560x1440: `windowless.py --rendering-method gl_compatibility --disable-vsync --resolution …` | what `cpu=` grows by: `web_perf.py` never sees it |
| Where does play stutter, and on what? | `play.py keys` (`playtest.md`) | `long`: each frame over 20 ms, and what the browser did in it |
| What does walking over a line cost? | `web_perf.py --only line,reach,shore --out out.json` | the `CROSSING` lines: the busy frames, the units over 3 ms |
| What does coming into a map cost? | a headless harness run with `reentry` | `REENTRY` and `BESIDE` lines, part by part |

- **A harness run draws a new map whole, in one frame**, unless it is given `ahead`: without it a door shows a freeze nobody meets. As a player lives it: `crossing fades ahead --walk u,u`.
- **Headless draws nothing.** Sprites, shaders, lights and shadows never show in `cpu=`: ask the browser. For the same reason `perf` answers `-` and `crossing` counts no frame headless.
- **`web_perf.py` runs without a window**, on the export and the Playwright of `playtest.md`'s set-up. A folder as its argument measures another export: keep main's beside yours. Run it here: CI has no graphics card.
- **`paced=` compares machines, `cpu=` only a machine with itself.** The pace is a fixed piece of work timed between the frames, and CI's runners are up to twice apart.
- **Main and the branch take turns**, three rounds at least, nothing else running. Two rounds of one build differ by 0.3 to 1 ms in the browser: a smaller difference is no difference.
- **On a loaded laptop, count instructions, not time.** `/usr/bin/time -l` on the same stepped run at `--wait 5` and at `--wait 25`: the difference in « instructions retired », divided by 1200, is one frame.
- **To price one effect, take it out** in a scratch copy and measure both, on the page that shows most of it.
- **A median hides a hitch.** After touching a door, a line, a first sight or a sound, read the longest frames as well.
- **A session's first seconds are its shaders compiling** (`ShaderWarm`), behind the loading picture: a version's first launch waits for the last, the next ones for the slow few (`ShaderWarm.SLOW`). Do the thing twice before you read a stutter: a first time and a return are two different costs.

## A `cpu-` flow is red

1. Read `paced=` against its line in `tools/flows.d/` (`cost.txt`, or the feature's own). The `cpu=` beside it is a loose ceiling, for what slows the pace as well, such as a new Godot.
2. Run it on the branch and on main, with no other Godot at work: beside others it reads several times too high.
3. Dearer than main: look for the work that runs every frame (next section).
4. The same as main: the budget has crept up on a slow runner. Set it again at one and a half times the median of main's last twenty CI runs.
5. Dearer on purpose: raise the number in the flow's line and say so in the commit. A budget catches a doubling by mistake. It never refuses an effect.

Touch `PerfProbe`'s `Pace` and every budget has to be measured again.

## Work that runs every frame

- **Look less often than you draw.** What E would take is asked every `LOOK_TICKS` ticks while the hero stands still: asked every tick, it was a quarter of the frame. A player can't see a tenth of a second. While they walk it is asked each tick, of every feature: `prompt_at` answers from a set worked out once (`Felling.about`).
- **Keep what a frame asks after in a list of its own**, as `Quests.timed()` and `Quests.escorts()` do, and skip what can't matter: a lamp out by day, a foe at peace far off the screen (`Enemy.REST_MARGIN`).
- **A list from the engine is built anew at each call** (`get_nodes_in_group`, a layer's `get_used_cells`). Ask once, before the loop, and keep it.
- **Lay out a piece of the HUD only when what it shows has changed.** `companion_plate.gd` keeps what it last showed, `hud_dock.gd` a hash of what the skills on its keys come from.
- **Set a font once** (`UiStyle`). Giving a face its fallbacks or its settings again shapes every label in it anew, in that frame and most of the next.

## What stands on a map

- **Every shown node is sorted and culled each frame**, off the screen too. Hide what lies off it by the row, as `RimWoods` does, rather than tree by tree.
- **Draw many small things from one node.** `LootPop` draws every coin and spark, `ShadowsLayer` lays a map's shadows as one mesh a kind. A node each costs more than what it shows.
- **Share the material** between things of one kind, or they can't be drawn together. A value that differs from one to the next goes in the vertices, as each shadow's height does in `ShadowsLayer`, not in a copy of the material.
- **A `CanvasGroup` is a picture of its own, drawn and laid each frame.** One a map for all its shadows, never one a thing.
- **A pass that reads the screen needs a copy of it.** `LightRig` shows each `BackBufferCopy` only with its pass: do the same with a new one.
- **What lies under everyone (`MapView.under`) is drawn once a pixel of the art, not once a point of the screen** (`GroundPicture`): a costly shader belongs there. What hangs from there over the actors, as a lamp's halo, says so by a `z_index` above 0.
- **A `SubViewport` draws its whole scene again.** `UPDATE_ONCE` for a still (`MapGround`, `DesktopLook`), `UPDATE_WHEN_PARENT_VISIBLE` for one that moves, and at the art's own pixels: drawn so, the title costs a ninth of what the screen would.

## Drawing a map without a long frame

- **Everything a map draws is a unit on the `Slicer`** (`add`, `add_each`), as many a frame as fit. A unit larger than the budget runs alone and makes the frame that long: cut it, by rows or by a share of the list.
- **Read each cell once**, into bytes, then work on the bytes. `sand_shape.gd` read each cell again for every neighbour, and one mask was 37 ms.
- **Roll the dice before looking round a cell**, not after. Most cells grow nothing, and `Hamlet.fits` looks at a whole ring.
- **Work a ground out once a session** and keep it in `KeptGround`. A first visit costs far more than a return: measure both.
- **Read a picture back from the graphics card once, ahead of its use**: `get_image()` on a sheet is about 10 ms in the browser. `Arrival.draw_ahead` cuts the next map's foes and folk.
- **Over a line, folk come a few a frame** (`Folk.COME_A_FRAME`) and foes a pack a frame, after them (`Foes.COME_AFTER`): each new face is dyed as it is made.
- **A story scene that changes place builds it in one frame** (`Arrival.set_scene`), about 100 ms: change it where the screen is dark.

## Shaders

- **A shader reads 8 pictures of ours at most.** The engine binds its own from the ninth on: in a browser a ninth reads as the lights, while every desktop is right. Lay small plans on one sheet (`GroundPlans`).
- **A function called twice is all its code twice.** Keep the answer in a variable: one second call to the water's bank was 2 ms of the frame.
- **Read a picture or a noise only inside the branch that draws with it.**
- **The browser refuses what the desktop accepts.** After touching a shader, run `gut.sh test_everything_loads`, then one `web_perf.py` run on a map that shows it.
- **On Windows a browser gives each shader to Direct3D's compiler, whose time grows about with the cube of its length**: the ground in one piece froze a first launch for up to a minute. Cut a long shader by `#define`s that say what it never draws, as `region_tint.gdshaderinc` is into five (`ground`, `ground_waters`, `planks`, `canopy`, `region_tint`), rather than give it one more switch.
- **A first launch's shaders are made by the page, in the background, while the game arrives** (`web/shell.html`), from the list `tools/web_shaders.py` reads off each export. Only with the engine's own extensions on: with one more, Windows takes each for another shader and makes them all twice. To try a page on GitHub's Windows machines: branch `tomklotz/windows-look`.
- **A first draw compiles, 5 to 18 ms in the browser.** `ShaderWarm` does it ahead for every file in `godot/shaders/` and four ways of drawing: sprite, nine-patch, polygon, particles. Add a fifth, or a shader written in a script, yourself.
- **Lit and unlit are two compilations.** `LightRig.warm()` draws a map under a light for its first frames. Set `light_mask = 0` on what no light should reach, and it never needs the second.

## Lights

- **An item takes the first 15 lights that reach it and drops the rest**, and a pool then stops along a straight edge. Tile layers are cut in blocks of `MapView.LIGHT_BLOCK` cells so that fewer reach each.
- **One light for a cluster**: five candles on a plaque share one, `CampsLayer.fire_pools` gives a camp one for its fires. A light for one thing alone takes a bit of its own (`Lights.SIGN`, `Lights.OWN`).
- **A light that casts shadows draws all that blocks it in its reach, each frame.** Only the lamps nearest the hero cast, never the lantern they carry. A wide light, such as a lightning bolt, casts for a few frames only.

## Sound in the browser

- **One thread also mixes the music, about 50 ms ahead.** A longer frame stops it mid-note. Before building a map outside a door, `await world.hushed_build()`. To start the world over, call `reload_world()` on a screen. Doors hush by themselves.
- **A sound is decoded whole the first time it plays**, about 0.25 ms for each second of it. A long loop has to be readied ahead: name it in `audio.json`'s `places` or `near` and `Sound.warm_soon` and `Sound.warm_place` find it.
- **The engine copies it whole again at each start**, some 10 ms for a bed of 44 s. Don't start and stop a long one as the hero steps in and out of its reach.
- **Music is streamed, never played as a sample**: a track decoded whole stopped the game for 135 ms and more, and stayed in memory for good.

## The wait before the title

- **The browser downloads the whole pack before the title shows**: nearly two seconds a megabyte on a slow line. What can wait goes in a pack of its own, fetched while the game runs, as the bought sounds do (`tools/audio_packs.gd`).

## Known, and left alone

- What a page is drawn with is made ready one thing a frame from the title on (`BookAhead`): a new folder of the book goes in its list; somebody's picture on a page is `Figures.still`, never `Figures.frames` (a whole sheet cut is 9 ms). The great map, the codex and the pack still open in one frame of 40 to 50 ms, the rest in 15 to 30.
- A first visit to a map has one frame of 35 to 50 ms, under its fade.
- Saves, a sound pack landing, the lamps lighting at dusk and garbage collection have each been suspected and measured: they are not the hitch you are looking for.

The browser's memory (`heapMB` in `play.py look`; it never shrinks), 2027-01-02: 412 MB at the title, 591 in the City, 688 after fifteen minutes of `--monkey` everywhere. Doors, maps and pages taken eighty times over leave nothing behind: what grows is kept pictures, each once.
