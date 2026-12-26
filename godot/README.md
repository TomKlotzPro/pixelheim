# Pixelheim — Godot

Pixelheim in Godot 4.7 ([Godot Migration](https://linear.app/pixelheim/project/godot-migration-4ba6c77b3226) project). Its maps and data tables live here (`assets/maps/`, `assets/data/`) and are edited directly; see [Data](#data).

## Run

```sh
../scripts/fetch-private-art.sh  # once: the paid art (below)
godot --path godot            # play (or open godot/ in the Godot editor)
```

### Paid art

The town's houses, the rooms behind their doors and the props outdoors
(wells, the fountain, torches, fences, stalls, chests) come from Shade's paid
**Puny World Medieval Age** pack (`scripts/puny_town.gd`, `puny_interior.gd`,
`puny_props.gd`; PIX-133, PIX-137). Item, skill and ailment icons come from
his paid Survival, Armor, Jewelry and Puny Skills packs and his free CC0 icon
sheets, mapped in `assets/puny/icons.json` (`scripts/item_icons.gd`,
PIX-138). Their licences forbid redistributing the packs, so they are not in
this repository: they live in the private `TomKlotzPro/pixelheim-assets` repo
under `retro-rpg/shade/`. `scripts/fetch-private-art.sh`
installs the atlas into `godot/assets/puny/medieval/` and every icon
`icons.json` names into `godot/assets/puny/shade/`, and
ninth-jedi's paid Farm Animals (the town's
hens, sheep, pigs and cattle, `retro-rpg/ninth-jedi/farm-animals/`, PIX-387)
into `godot/assets/puny/animals/`, and Leohpaz's paid sound packs as the
game plays them (`retro-rpg/leohpaz/pixelheim/`, PIX-411) and his RPG music
(`retro-rpg/leohpaz/music/`, PIX-416) into
`godot/assets/audio/paid/` (all git-ignored) with your GitHub login; the deploy and the Godot CI run the same script on a checkout
made with a read-only deploy key (secret `PIXELHEIM_ASSETS_KEY`). The game
requires them (PIX-558): without them it stops at boot and names the script
(`scripts/paid_art.gd`); `tools/paid_art.sh`, which `check.sh` and `flows.sh`
run first, links them into a worktree from the main checkout and fails when
any paid art is staged or tracked.
The web build starts without that audio (PIX-518): its preset leaves it out
of `index.pck`, `tools/audio_packs.gd` writes it into `export/web/sfx.pck`
and, for each soundtrack, `title_<soundtrack>.pck` and
`music_<soundtrack>.pck` after the export, and the game fetches the chosen
soundtrack's title, the takes and its music in that order once it runs
(the other soundtrack's only when it is chosen), playing its own sounds until
they land; a track landing for the music playing crossfades in over the
game's own (PIX-552).

Every sound is a moment's event in `assets/data/audio.json` ("events": its
family and its own takes, a rendered stinger or a blip `sound.gd` makes).
`assets/audio/paid.json` names, for an event, takes inside Leohpaz's zips;
`tools/sound_prep.py` reads them out, cuts them (a tail faded, a bed
looped) and brings each to its family's loudness, and writes them to the
private repo, where they stand in for the event's own takes once installed
(PIX-413: foes' voices, skills' impacts, each place's own bed):

```sh
python3 -I godot/tools/sound_prep.py ~/playground/leohpaz-sfx <pixelheim-assets>/retro-rpg/leohpaz/pixelheim
```

The music is a track per place, fight and story theme in `audio.json`'s
"tracks" and "themes", the game's own chiptune WAVs in `assets/audio/music/`.
`assets/audio/paid_music.json` names, for each, the retro track it plays from
Leohpaz's RPG music bundle ("tracks") and its orchestral twin ("orchestral"),
each with its runner-up and why: the two soundtracks of Options' Soundtrack,
Orchestral by default (`GameSettings.soundtrack`, `Sound.set_soundtrack`);
`tools/music_prep.py`
reads them out, levels them to the music's loudness and writes them as Ogg
Vorbis to the private repo, where they stand in for the game's own once
installed (PIX-416). A place with no WAV of its own (the inn, the coast, the
crypts...) plays its "fallback"'s without them:

```sh
python3 -I godot/tools/music_prep.py ~/playground/leohpaz-music/zips <pixelheim-assets>/retro-rpg/leohpaz/music
```

Combat runs on the game's numbers since its first edition: the hero's real HP
and stats, each species' stats per region, elites, ailments (a turn of the
first edition = 1 s), drops, xp and level-ups; defeat wakes you at the inn.
Monsters stand in packs at their spawn points and stay cleared until you leave
the map.

Controls: WASD/arrows or left stick to move, Space/J or gamepad A to attack,
H (gamepad right stick click) to drink a potion, E to talk or open chests, M/Tab for the map, Esc (gamepad Start) for saves.
The map has a page for every map you've found, turned with A/D, each naming
its regions and its roads out; beside it every waypoint, by place, and fast
travel to those you've found (`scripts/map_screen.gd`, `scripts/atlas.gd`).

## Saves

The game resumes the last slot played (`--slot 1..3` picks one); an empty
slot starts a new hero in the village square. State lives in the `GameState`
autoload (`scripts/state/`) and autosaves within 3 s of any change, at once on
map changes and loot, and when the window closes or loses focus.

Slot files (`user://saves/slot_<n>.save`; IndexedDB on the web export) are
Pixelheim's own save format, v5 (`save_codec.gd`): the format's version and
the game's, when it was saved and the time played, a card the Saves screen
reads alone (name, class, what they wear, level, place, chapter, time
played), then a section for each part of the game (hero, pack, home, town,
story, quests, world, the Post, buffs), the fog of war a bitmap per map. A
fully explored hero's save is 9 KB (298 KB in the first edition's format). Until the beta
there is no backward compatibility: nothing reads what only an old save
held (the old mountain's floors, the Deep Hunt, the old throne's endings),
and a change old saves can't take bumps the version with no migration: a
slot holding a save from before v5 (the first edition's `slot_<n>.json`)
shows as an older version's, never free and never written. Device settings
live apart in `user://settings.cfg`.

No hero is lost to a file (`save_slots.gd`): a save is written to a temp
file, read back and decoded, then the slot's file becomes `slot_<n>.save.bak`
(the save before) and the temp file takes its place. When a slot's file
can't be read, the game plays the save before and says so (a line on the
card, a word on the title or the plate). A file it can't read at all, or one
a newer version wrote, is never an empty slot: it gets its own card, New
Game, Duplicate and Paste pass it by, nothing is written over it, and
clearing it asks twice.

The Saves screen (`scripts/saves_screen.gd`, its cards' lines in
`scripts/state/slot_card.gd`) is one column of the three slots: each hero's
card shows them as they left, dressed, with their class and level, where
they are and the chapter, how long they've played and when they were last
saved. On the chosen slot `E` continues the hero, `D` copies them into the
first empty slot, `X` asks with their name, level and hours and a second
`X` deletes them (their file waits beside the empty slot,
`slot_<n>.save.deleted`, and `R` brings them back until another hero takes
the slot), `C` copies their save code (`PXH2.`: the save deflated behind a
checksum, so a code cut short or changed is caught) and `V` pastes one from
the clipboard (raw save JSON works too; an older version's says so), asking
first before it replaces a hero. A new hero starts from the title's New
Game alone, in the first free slot, and with none free New Game says so
rather than writing over anyone.

## Data

Maps (`assets/maps/<id>.json`, one row of tiles per line) and the data
tables (`assets/data/*.json`: items, monsters and their packs, quests,
villagers, the town, the economy, audio, the story, the dungeons' floors, the
changelog) are the source: edit them directly, keeping their shape. A region
map can be drawn as a sketch in `maps-src/` and written by `tools/mapgen.py`.
Nothing regenerates them, so the unit tests keep them whole:

- `test_map_files.gd` reads every file in `assets/maps/`: a rectangle of
  known tiles (`WorldTiles.TILE_INFO`), its id its file's name, its spawn on
  open ground, its regions the map's size and known to `combat.json`; every
  way between maps (the planned dungeon floors' too) leads to a map that
  exists and lands on open ground; every pack stands on open ground in an
  encounter region, off the ways out.
- `test_interactables.gd`: every chest has its own id and known loot, stands
  on open ground off any way out and clear of the packs; a mimic stands in
  an encounter region.
- `test_ways.gd`, `test_reach_plane.gd`, `test_waypoints.gd`, `test_depths.gd`,
  `test_item_icons.gd` and the regions' own tests hold the rest: a road up to
  every way, the Reach's seams, the waypoints, the floors, an icon for every
  item.

## Tests

Unit tests use [GUT](https://github.com/bitwes/Gut) (vendored in `addons/gut`):

```sh
godot --headless --path godot --import                       # first run only
godot --headless --path godot -s res://addons/gut/gut_cmdln.gd
```

Config in `.gutconfig.json`; tests live in `test/unit/`.

## Agent verification harness

Headless Godot cannot render, so visual verification drives a real window
briefly, saves `screenshot.png` into `godot/` (or where `--shot <file>` says),
and quits. It lives in
`scripts/harness.gd`, which `world.gd` adds only when `--screenshot` is
passed. Harness runs play a fresh throwaway hero and never touch save slots
unless `--slot N` is passed. Every flag is declared once, with its argument
and what it does, a line each in `scripts/harness_flags.txt` (`flag | takes |
does`, read by `HarnessFlags`, PIX-356; a step adds `| step | order`, its
`step_<step>()` in `scripts/harness_steps/`, PIX-357): the command line is parsed once
against it, so a flag's argument never reads as
another flag, and `test_harness_flags` fails on a name declared twice or a
flag read or passed that the table doesn't know. `-- --help` prints it:

```sh
godot --headless --path godot -- --help               # every flag, its argument and what it does
godot --path godot -- --screenshot                    # new hero in the village
godot --path godot -- --screenshot --slot 1           # resume (and write) slot 1
godot --path godot -- --screenshot --map town         # boot into another map
godot --path godot -- --screenshot --walk l,d,d,d     # scripted steps first
godot --path godot -- --screenshot --at 40,27 --walk u,u,u  # stand on a cell, then walk: what stops you
godot --path godot -- --screenshot fight              # orc fight, mid-swing
godot --path godot -- --screenshot fight kill         # swing until it dies (its XP, gold and drops float up over it: floats=, logged=)
godot --path godot -- --screenshot fight kill hurt --foe wyvern   # another foe, and let it bite back
godot --path godot -- --screenshot talk --map town_shop   # talk to the map's first villager
godot --path godot -- --screenshot near --map town_hall   # stand beside them (the "!" prompt)
godot --path godot -- --screenshot shop --map town_smith --tab 2   # a keeper's counter (500g, a pack to sell), tab by index
godot --path godot -- --screenshot station --map town_alchemist   # E at the room's first cauldron or forge (report: tab=Craft)
godot --path godot -- --screenshot hall --map town_hall   # the town ledger (20000g); `bank` for Mirelle's
godot --path godot -- --screenshot --map town --town-tier 4  # preview the village at another age
godot --path godot -- --screenshot home --map town_house --house-tier 3 --mode nook  # a house fixture (storage|workbench|trophies|nook)
godot --path godot -- --screenshot lineup             # every hero role, villager and monster sheet, walking down and right
godot --path godot -- --screenshot saves              # the saves screen
godot --path godot -- --screenshot saves --slots res://test/fixtures/slots
                                                      # every slot full (the longest lines a card shows); nothing written
godot --path godot -- --screenshot --map town portal  # walk into the nearest doorway
godot --path godot -- --screenshot die                # fall, then wake at the inn
godot --path godot -- --screenshot title options     # options over the title, before any hero
godot --path godot -- --screenshot title --wait 8      # hold the shot (the dragon crosses the moon about 8 s in)
godot --path godot -- --screenshot title still        # with Reduce motion on (no sway, drift, dragon or shine)
godot --path godot -- --screenshot title --keys enter --wait 6.5   # the opening, mid-way (Fafnyr wakes); `--keys enter,esc` skips it
godot --path godot -- --screenshot --map vault_3 clear   # a floor of the Kings' Vault, every foe on it felled (its guardian too)
godot --path godot -- --screenshot --story ending_home --wait 20  # any story scene over the world (vault_door, ending_home: the credits roll)
godot --path godot -- --screenshot title --keys s,s,s # walk the title's menu with real keys (w, s, e, enter, esc, space)
godot --path godot -- --screenshot dockmenu           # the dock's menu of screens, open
godot --path godot -- --screenshot inventory --keys i # press keys at whatever screen the run opened (here: I closes the pack)
godot --path godot -- --screenshot --map town --look browser   # the desktop renderer in another of the app's looks (below)
```

The final `print` line reports the map id, hero cell, HP, gold, the save's place, draw calls, whether the world is held still (`paused=`) and which screens are open (`open=`), for assertions, then whatever else the run has, by name: after anything was won, what floated up from where it was won (`floats=+13 XP;+14 gold`) and how many lines the battle log showed (`logged=`); a gate's line (`gate=`), the packs on a wild map (`packs=`), and so on. Every field is a line of `scripts/harness_report.txt` (`field | says`, PIX-273, PIX-356) with its own function in `scripts/harness_report.gd`, `field_<name>()`, which returns its text, or nothing when the run has none: a new field is a row in its place by name (after the head) and its function in the same place. harness.gd never writes a field itself; a value it knows only part-way through (the clock as the hero wakes) it hands over with `report.note("clock", ...)`.

### Release flows

`godot/tools/flows.sh` runs the flows a release must not break (spawn,
portal, chest, shop, craft, quest, rank-up, fight, death and the inn, saves,
reading a conversation to its end, leaving one with Esc, and walking without
the camera shake)
through the harness. Each one checks the harness's report line and leaves its
picture in `godot/flows/<name>.png` (gitignored). `godot/tools/flows.sh fight die`
runs just those.

The flows are `godot/tools/flows.txt`, one a line under a comment saying
what it walks through (PIX-273):

```
# A named boss falls as a boss does, and holds the way out while it hunts (PIX-232).
bossfell | --map icecave fight slay --foe rimefang --wait 0.3 | map=icecave fell=1 | combat dungeon
```

its name, the harness's arguments, the report fields it expects and its
tags. A field is `name=pattern`, matched by name wherever it stands on the
line: the pattern is a regular expression the field's whole value must match
(`map=town` is the town, `map=town_.*` any of its rooms), spaces allowed, and
a field the report doesn't show fails the flow. A new flow is a new line
beside its kind and nothing else: two branches adding flows no longer
conflict (`.gitattributes` merges the file by union, and a flow both
branches changed comes out twice, which `tools/flows.py` refuses).

The flows run side by side, `-j N` at a time (the machine's cores less two
by default; `-j 1` runs them one after another). Each run keeps its picture
(`--shot`), output and log in its own folder under `godot/flows/runs/`, and
the lines still come out in the flows' order, each with its time, the five
slowest at the end. `--quiet` runs them headless with nothing on the screen
(the motion flow, which needs a window, is skipped), the `cpu-*` flows
each alone after the rest, and a windowed run skips those (they time the
CPU, which other runs and a window's drawing would share, PIX-355); it draws
a frame every four seconds of the game's time and the frames of its picture
(`--draw-every 240`: stepped, the game is the same drawn or not) and walks
the motion flow alone after the rest, every frame of its walk drawn. `--shard K/N` runs every Nth flow from the Kth. `godot/tools/flows.sh --boot` boots every
map the data lists (each map file, the village's ages, the house's tiers,
every dungeon's floors, the Kings' Vault's among them), by day and at night,
headless, and fails on any script error: GUT never loads the world's scripts.

The Godot CI runs both on every pull request, after GUT, headless, with as
many flows at once as the runner has cores, and puts each result in the
job's summary. A fork's pull request gets no key to the paid art, which the
game requires (PIX-558): its jobs stop at the fetch.

A flow is the same run every time (PIX-276). `flows.sh` steps Godot
(`--fixed-fps 60`): each frame is a sixtieth of a second of the game's time
however long the machine takes to draw it, so a flow headless on a fast
core, beside twenty others on a loaded runner, or in a window that software
draws at a few frames a second lives the same seconds, and its timers,
`--wait` and keys with it. The game reads that time, `GameClock` (the
world's physics ticks), wherever it asks how long since (a foe's grace on
arrival, the place's card, a message, a second press to confirm), never the
machine's clock, which only measuring the machine reads (`test_game_clock`
keeps it so); and a harness run throws the same dice
(`GameState.HARNESS_SEED`: the same loot, crits and wanderings). So a report
is the same on every run, window or not (but `draws=`, and `cpu=`, the
machine's time), and no flow gets a
second try: the motion flow and the festival's and the board's had one, and
it only hid what made the first fail. A flow can ask for another pace with
`--fps N` (the motion flow walks at 144, a fast screen's frames between the
ticks).

The `Steady flows` workflow (`.github/workflows/flakes.yml`) keeps it so:
every night on main, and on demand on any branch (`gh workflow run
flakes.yml --ref <branch> -f runners=10`), it runs every flow five times
headless with twice as many flows at once as the runner has cores, and once
in a window, and its summary (`tools/flakes.py`) names every flow that failed
even once, why and the end of its output, and every flow whose report
changed between runs (headless, or in a window: Godot's particles draw from
the game's dice, so a window's can change what a kill drops between the two), and
it fails on either.

On the laptop, `godot/tools/check.sh quick` runs only what a branch's diff
against `origin/main` could break, in under a minute and with nothing on the
screen: the release, catalogue and layout checks, the import when art or scripts
changed, GUT beside a boot of the town and of the maps the diff touches, and
the flows tagged with the areas it touches. Each flow ends on its tags in
`flows.txt` (town, rooms, travel, field, combat, dungeon, trade, story, quest,
screen, lang, save, gathering, title, rank, night). A script says which areas
it touches on an `## areas:` line under its `class_name`/`extends`, and
`tools/areas.txt` says it for every other file (PIX-353); a file neither
names runs every flow. `--plan` shows what it would run and why. `check.sh full` runs
everything CI runs. Neither opens the motion flows' window: `quick` says when
a change to the hero's sprite, walk, the camera or the hand-over at a line
between two maps calls for `godot/tools/flows.sh motion line-motion`.

What needs a window runs in CI too (PIX-275), beside the checks: a virtual
display (xvfb) with Mesa's software rendering (the flows on the desktop
renderer as on the Mac, Forward+ on lavapipe; the look book on the
browser's, as `lookbook.sh` shoots it): the flows that only look (`flows.py
look-only`) and the two motion flows in three shares side by side (the
`windowed` jobs, `flows.sh --shard`, PIX-350), the look book on a fourth, and
the `pictures` job, which puts their pictures on one contact sheet
(`tools/flows_sheet.py`) and passes when every share did. Every flow is drawn
too, but each night on main (the `Steady flows` workflow), not on every pull
request: headless they had said the same thing in half the time.
Stepped, a window drawn by software at a few frames a second lives the same
seconds as a headless run, so each windowed report must show what its flow
expects too, the motion flow's steps back among them: that is the motion
flow `check.sh quick` calls for, run on every pull request. The pictures are
the run's artifacts, and a comment on the pull request links them (the two
sheets open in the browser). Since PIX-558 they show the paid art, as the
game and the README's pictures do: the packs' files themselves are never an
artifact of these jobs (the web build's, which holds them, is the godot
job's, as before).

The motion check walks the hero's first three quarters of a second at the
run's pace (`--fps 144`: two or three frames between the physics ticks,
where the camera rides the hero as the interpolation draws them), keeps the
sky clear while it walks (a cloud's shadow over the shirt changes the reds
it finds the hero by), counts frames only while the hero walks (where the
river stops the walk, the camera catching up would read as a step back),
and looks closely only at pure reds (turning every pixel into its hex took
most of a slow frame).

### Loading

While the game loads it shows the title's own first second (PIX-574): the
City's square at the golden hour, the town gathered round the fountain, and
PIXELHEIM where the title draws it. The game draws that picture itself, with
the paid art (`tools/keyart.sh`), as CI builds the web page and the desktop
app, and saves it over `assets/splash.png` before the export; it is never
committed. In the repo `assets/splash.png` is a stand-in drawn pixel by pixel
by `tools/splash.py` (PIX-296: a night under the Ashen Mountain, no pack
art), and a title launched over it rises out of the night's colour instead.
Either is the desktop app's boot splash (`boot_splash/image`, unsmoothed, in
black bars on a window of another shape like the game's canvas) and the web
page's picture: the web export uses the game's own shell, `web/shell.html`,
where the picture shows from the first instant (PIX-517). The progress is
the courier, drawn by `splash.py`, walking the road along the picture's foot
with a lantern as far as the bytes have arrived (what the engine's
`onProgress` counts) and lighting the road's ember lamps on the way, the
count over their head ("38 / 64 MB"). Under the name a line of the world
changes every few seconds; a line that hasn't moved for four seconds says
that the first visit downloads the whole game; a failed load leaves a notice
with a "Try again" link, and a second tab says the game is already open in
another, starting by itself once that one closes. The words are English or French by the browser's
language, from `splash.py`'s `WORDS`, written in the game's body font cut
into pixels (the page loads nothing but itself and the picture); nothing is
in the markup, so nothing shows in the wrong language before the title
(PIX-295), and the tab and the window are titled just "Pixelheim". Over the
stand-in the page also draws the stand-in's life (stars twinkling, the lake
shimmering, windows and torches flickering, smoke, the mountain's embers);
over the key art, only a band of dusk under the courier's road. Reduced
motion keeps only the progress. The game tells the page when its first
screen is up (`window.pixelheimShown`, from `world.gd`): the page fades over
the title, whose own veil is the same picture lifting off the living scene
(a launch's entrance, PIX-392); titles after it (back from the pause menu)
rise out of the night's colour.
`python3 godot/tools/splash.py` redraws the stand-in and writes its live
points (the twinkling stars, the windows, the chimneys, the road, the
courier, the words and their letters) into the shell; `--check` says when
either is stale, and `tools/test_splash.py` holds the points and the words
(each line fits, the French in the house style).

### Icon

`assets/icon.png` is the game's icon: the web build's favicon and home-screen
icon, and the desktop window's (`config/icon`). It is the title's gold P on the
title's night, drawn pixel by pixel on a 32x32 grid by `godot/tools/favicon.py`
(Pillow) and saved at 16x so every size Godot makes from it stays crisp.

## Web export

```sh
mkdir -p godot/export/web
godot --headless --path godot --export-release Web export/web/index.html
python3 -m http.server -d godot/export/web            # play in a browser
```

Single-threaded preset (`export_presets.cfg`): no cross-origin-isolation
headers needed, so any static host works — GitHub Pages included (~17.3 MB
gzipped over the wire: the engine's wasm 10.3 MB, the game's pack 7 MB).
Every preset's `exclude_filter` leaves `test/` and `addons/gut` out of the
game (PIX-351, `tools/test_export.py`). The deploy puts it at the root of
the Pages site, and nothing else: the web edition's old `/classic/`,
`/godot/` and pull request preview pages are gone (PIX-301).

## Desktop app

The browser build stays the main one; the same project also exports as an
app for macOS (universal, ad-hoc signed, not notarized) and Windows (x86_64,
one `.exe` with the game inside). `.github/workflows/desktop.yml` builds both
on every pull request and push to `main` and uploads them as the
`pixelheim-macos` and `pixelheim-windows` artifacts (the Mac app stays in
Godot's own zip, which keeps its binary executable: unzip twice). Locally,
with the macOS and Windows export templates installed:

```sh
godot --headless --path godot --export-release macOS export/macos/Pixelheim.zip
godot --headless --path godot --export-release Windows export/windows/Pixelheim.exe
```

The app runs the desktop renderer (Forward+), and where it runs in a window
it wears the app's look (`scripts/desktop_look.gd`, PIX-227); the browser, a
headless run or a desktop that fell back to the Compatibility renderer keep
the browser's:

- **An HDR canvas**: the 2D world drawn in linear light, sixteen bits a
  channel, debanded, so lamps and the glow fall off into the night without
  bands. Every pass over the world reads and writes through
  `shaders/linear.gdshaderinc`, which compiles away in the browser, so its
  thresholds and tints hold on both canvases; light colours are made linear
  to keep their hue (`DesktopLook.canvas_color`).
- **A wider glow at night**, on top of the browser's own: what's brighter
  than a threshold is marked in the screen's alpha (`glow_mask.gdshader`,
  last on the LightRig's layer) before the blur, and `glow_wide.gdshader`,
  alone on a canvas layer of its own under the HUD, spreads it soft and far,
  so a small flame glows as far as it is bright. The renderer's own glow (a
  WorldEnvironment) was tried and dropped: everything drawn after its pass,
  the HUD included, came out lifted, and lamplit rooms washed out.

Saves are the browser's format: the app keeps its slots in
`user://saves/slot_<n>.save` under the pinned user dir
(`~/Library/Application Support/pixelheim/`, `%APPDATA%\pixelheim\`), the
same files every desktop run uses; save codes carry a hero between the app
and the browser. Screenshots of a linear canvas go through
`DesktopLook.snapshot`, which turns its light into the screen's colours.

`--look NAME` wears another of the app's looks for a run (`browser`, `hdr`,
`app`, `app_bright`; `DesktopLook.LOOKS`). The look book shows the difference:

```sh
godot/tools/lookbook.sh                              # the browser's renderer: lookbook/
godot/tools/lookbook.sh --desktop                    # the app's look: lookbook-desktop/
godot/tools/lookbook.sh --desktop --looks browser,app  # both on the desktop renderer, a folder each
godot/tools/lookbook.sh --compare                    # no window: lookbook/ | lookbook-desktop/ side by side in lookbook-compare/
godot/tools/lookbook.sh --only strike                # one shot, by its name (or a few: bosses,boss_lair)
python3 godot/tools/lookbook_compare.py godot/lookbook-desktop/browser godot/lookbook-desktop/app godot/lookbook-compare
```

A shot is a line of `scripts/lookbook_shots.jsonl` (PIX-356), a JSON object:
its `shot`, the name (the picture's file, never a number: every branch adding
a shot took the same next one, PIX-273), and its `area`, one of `AREAS`, which orders the sheet (the village,
its rooms, the Reach, the regions, the ways between, underground, a fight,
the game's pages). Each folder gets `shots.txt`, the sheet's order, which
`lookbook_compare.py` follows.

## Releasing

Every change a player can see ships as a release (PIX-274): an entry at the
top of `assets/data/changelog.json` (its version is the game's, its notes
What's new), the root README's "Currently vX.Y" line, the catalogue
regenerated and the French filled in `locale/fr.po`. `tools/release.py` makes
the four edits together from a spec, a JSON file kept outside the repo:

```json
{
  "version": "0.204.0",
  "codename": ["Open Country", "Rase campagne"],
  "notes": [["The roads run out through the ridge", "Les routes sortent par la crête"]],
  "extra": {"A string the change added": "Sa traduction"}
}
```

```sh
python3 godot/tools/release.py ~/release.json   # cut the release, print what changed
python3 godot/tools/release.py --linear         # its section for Linear's Changelog
python3 godot/tools/release.py --check          # what CI checks
python3 -m unittest discover -s godot/tools -p 'test_*.py'   # the script's tests
```

- The version is the next patch, minor or major after the newest entry
  (0.203.1, 0.204.0 or 1.0.0 after 0.203.0), never a repeat or a jump.
- Type the French plainly: it's written with straight apostrophes and a
  narrow no-break space (U+202F) before `: ; ! ?` and inside « », except in
  clocks, links and placeholders. Address the player as « vous », and keep
  them gender-neutral: no être + past participle agreeing with « vous ».
- Every string the change added needs its French in `extra`: the script
  refuses to leave a string untranslated in fr.po. A refused release changes
  nothing.
- Its paths are its own checkout's: run it from the worktree being released.
- A string added between releases: `python3 godot/tools/i18n.py` puts it in
  `locale/messages.pot` and `fr.po`. Their `#:` references name the file a
  string is in, never its line (PIX-273), and entries sort by file, then
  text, so editing a script changes the catalogue only when one of its
  strings changes; `i18n.py --check` refuses a reference with a line.

The Godot CI runs `release.py --check` on every pull request: the README's
version is the newest release's, every codename and note has its French in
fr.po, and no msgstr has a plain or no-break space where U+202F belongs.

## Layout

- `scenes/main.tscn` — entry scene; all other nodes are built in code
- `assets/fonts/` — Nunito (OFL) for every word read, the words floating over the world too, Pixeloid (OFL) for the keycaps, Press Start 2P (OFL) for the logo (`FONTS.txt`)
- `assets/puny/` — art by Shade, CC0 (`LICENSE.txt`): characters (hero, villagers, bestiary) from [Puny Characters + PunyMonsters](https://merchant-shade.itch.io/16x16-puny-characters) and [Mini World Sprites](https://merchant-shade.itch.io/16x16-mini-world-sprites), the overworld from [Puny World](https://merchant-shade.itch.io/16x16-puny-world) and stone from [Puny Dungeon](https://merchant-shade.itch.io/16x16-puny-dungeon). `scripts/puny_art.gd` assigns who wears which sheet; `scripts/puny_terrain.gd` lays Puny World over the maps (wang corners on the dual grid, read from Shade's Tiled `.tsx`), raises ramparts and bridges, `scripts/skyline.gd` draws the village small in its block on the overworld, as the town stands (PIX-248), `scripts/rampart.gd` raises Pixelheim's own rampart, one wall in the Medieval Age's stone with its gatehouse where the road runs through (three wide between two towers, scorched until the Hamlet is built), in town and on the village far off alike, and `shaders/region_tint.gdshader` tones ash and mire
- `assets/map/ink.png` — the map screen's stamps (mountains, trees, landmarks, marks), drawn by `tools/map_ink.py`
- `assets/ui/book/` — the courier's book, the hero's pages: the open book, each class's tree, the climb, the medallions and marks, drawn by `tools/book_art.py`; `book.json` says where each lies. The bestiary's layers (`codex/`, `codex.json`) are `tools/codex_art.py`'s, the big beasts (`beasts/`) `tools/beasts/draw.py`'s
- `assets/maps/*.json` — all world maps (grid one row per line, spawn, portals), and `interactables.json` (chests, signs, waypoints); edit them directly
- `assets/data/catalog.json` — items, roles and skill data
- `assets/data/npcs.json` — villagers and recruits with their lines
- `assets/data/changelog.json` — every release, newest first: What's new, and the game's version
- `assets/data/economy.json` — shops and their stock per unlocked floor, recipes, stations, rarities
- `assets/data/town.json` — town tiers, deeds, rest and bank tuning; `assets/maps/town@N.json` / `town_house@N.json` are the tier redraws

Every script, with the first sentence of its own `##` doc comment. The list
is written by `tools/layout.py` from the scripts themselves: change a
script's doc there, then run `python3 godot/tools/layout.py`; CI and
`check.sh` fail on a stale list (`layout.py --check`).

<!-- layout.py: from here -->
- `scripts/ash_art.gd` — What burnt land and a mine stand in that Shade's sheets don't draw (PIX-308)
- `scripts/ash_land.gd` — The Ash and Blackiron as burnt land (PIX-308, the audit's "flat and empty": the whole north of the Reach, all of Blackiron and the mountain road's flats were Shade's dirt toned one grey-brown, their outcrops green grass mesas with green pines, and Blackiron a mining country with no mining in it).
- `scripts/atlas.gd` — The map screen's pages (PIX-266: "the map grew a lot").
- `scripts/atmosphere.gd` — Each region's air and the weather, frame by frame (PIX-224)
- `scripts/bank_screen.gd` — Mirelle's bank (Bank.tsx), open once she has settled in town
- `scripts/book.gd` — The courier's field book, which the hero's own screens are pages of (BookPage)
- `scripts/book_page.gd` — A screen that is a page of the courier's field book (Book): the desk, the open book on it, the page's title in ink and its keys along the desk.
- `scripts/book_sheet.gd` — The layers of the book's pages drawn after its first ones (Book)
- `scripts/boss_bar.gd` — The boss bar (PIX-210): across the top of the screen while a boss - or a named monster - hunts the hero.
- `scripts/boss_brain.gd` — A boss that fights back (PIX-150): between bites, Fafnyr casts his own attacks, each told first by a red mark on the ground so a hero who reads it can step out
- `scripts/boss_entrance.gd` — A named foe's entrance, the first time a hero meets it
- `scripts/bounty_screen.gd` — The bounty board on the square (PIX-156): the named monsters posted so far, the wanted first, then the slain.
- `scripts/changelog_screen.gd` — What's new (the web's Changelog page): every release, newest first, its version, codename and date over its notes, in one scrolling window.
- `scripts/chapter_screen.gd` — A chapter of the main story opens (PIX-253 step 2) on a double page of the courier's book
- `scripts/codex_screen.gd` — The bestiary, a spread of the courier's book
- `scripts/companion.gd` — Bram beside the hero, for his one chapter (Company says when).
- `scripts/companion_plate.gd` — The companion's line over the hero's tubes (HudDock.company): his name and a small tube, red as the hero's own is; grey and filling while he sits a knock out.
- `scripts/controls.gd` — The keys (src/app/settings.ts bindings, grown for real-time play)
- `scripts/create_screen.gd` — Hero creation, where the courier's book begins: « This book belongs to… » (FirstPage).
- `scripts/cutscene.gd` — A story moment (PIX-31): a scene from assets/data/story.json played as ordered steps over a letterboxed stage, so writing one is editing data.
- `scripts/dawn_screen.gd` — The dawn after the Night of Ash (PIX-197), played on the town itself rather than told over it.
- `scripts/day_night.gd` — The day/night wheel: one deterministic clock turned by steps walked, its hours, when night falls and where the sun stands.
- `scripts/desktop_look.gd` — The desktop app's extras (PIX-227).
- `scripts/dialogue_box.gd` — A conversation: the speaker's face (Faces) in the window's left and a gold name tab on its edge, one line at a time in the body type, and the keys that move it on (ADVANCE_DIALOGUE).
- `scripts/discovery.gd` — Fog-of-war bookkeeping, ported from src/world/discover.ts: the hero sees SIGHT_RADIUS tiles around themselves (Chebyshev), and what was seen stays seen.
- `scripts/dissolve.gd` — A door's dissolve (One Reach, PIX-269; Tom: "crossing is a cut").
- `scripts/dungeon_art.gd` — The small things a dungeon is dressed in that Shade's sheets don't draw (PIX-310)
- `scripts/dungeon_floor.gd` — A dungeon floor laid out from a seed (PIX-126, PIX-255)
- `scripts/dungeon_look.gd` — Each dungeon dressed as its place (PIX-310, the audit's "five dungeons, one brick look": the sea cave, the shafts, the cellars, the ice cave and the Kings' Vault were the same cut-brick halls in a different tint, on one floor tile).
- `scripts/elite_brain.gd` — An elite's one trick (PIX-155), by its family, told before it lands
- `scripts/enemy.gd` — A monster in the field: wanders near its home, notices a hero it can see (a "!" and a hop first), chases, bites after a tell, and gives up a chase that strays too far, walking home to heal (PIX-142).
- `scripts/enemy_drawing.gd` — What is drawn of a foe besides its body (PIX-501, out of enemy.gd)
- `scripts/entrance_art.gd` — What a dungeon's way in looks like (PIX-290, Tom: « Pas super beau les entrées de donjon, porte du Fernoir et le premier »).
- `scripts/escort.gd` — An escort (PIX-192): a wagon walked down a road, Gunnar's last one down the Frostgate or Mirelle's through the Deepwood - an old mammoth hauling its crates.
- `scripts/faces.gd` — The cast's faces, drawn by hand for the talk box
- `scripts/features/ash_fields/ash_ruins.gd` — The Ash Fields' burnt farmsteads (PIX-397, step 2; the v0.307 world audit: « a flat grey plain with blobs, in a rectangle »).
- `scripts/features/ash_fields/feature.gd` — The Ash Fields' burnt farmsteads in the harness (PIX-397, step 2)
- `scripts/features/beacon/beacon.gd` — The lighthouse's beam (PIX-521: Saltmere's lighthouse, lit once the post road has carried its seven pieces, threw none).
- `scripts/features/beacon/feature.gd` — The lighthouse's beam in the harness (PIX-521, Beacon): the report's beacon=, its row beside this script and its flows in tools/flows.d/beacon.txt.
- `scripts/features/black_ice/black_ice.gd` — Black ice (the ice cave's idea to play with): on a `glaze` cell nobody walks.
- `scripts/features/black_ice/feature.gd` — Black ice in the harness: `--throw`, `--stand-still` and the report's slid=, thrown=, struck= and glasshall=, their rows beside this script and their flows in tools/flows.d/black_ice.txt.
- `scripts/features/black_ice/glass_hall.gd` — Rimefang's hall in the second half of its fight, and its bed ever after.
- `scripts/features/boss_rooms/boss_room_art.gd` — What the bosses' rooms (BossRooms) hold that Shade's packs have no piece for
- `scripts/features/boss_rooms/boss_rooms.gd` — Each story boss's room says whose it is: one centrepiece from Shade's packs (BossRoomArt, what he has no piece for) and a light of its own.
- `scripts/features/boss_rooms/feature.gd` — The story bosses' own rooms (BossRooms): their layer, and the lantern Rimefang sleeps round, gone from its nest once the hero has it.
- `scripts/features/boss_rooms/second_half.gd` — What a story boss's roar does to its room (GlassHall, Flood)
- `scripts/features/camp_stashes/camp_stashes.gd` — A stash by a camp's tent once its pack is cleared (PIX-453).
- `scripts/features/camp_stashes/feature.gd` — The camps' stashes in the harness (PIX-453)
- `scripts/features/companion/companion_rail.gd` — The rail Bram leaves by the road at Blackiron as he goes home.
- `scripts/features/companion/companion_talk.gd` — What Bram says on the way: a line at a time on a small plate over his head, each once a hero (Company.line), never in a fight or while a mark is told, and quiet a good while between two.
- `scripts/features/companion/feature.gd` — Bram's chapter beside the hero, plugged in
- `scripts/features/deed_talk/feature.gd` — The village's talk about the hero's deeds in the harness (PIX-618)
- `scripts/features/farm_animals/farm_animals.gd` — Pixelheim's farm animals by its age (PIX-387, the village's step 2)
- `scripts/features/farm_animals/feature.gd` — The town's farm animals in the harness (PIX-387)
- `scripts/features/farm_animals/herd.gd` — The town's farm animals as they live (PIX-387)
- `scripts/features/farmland/farmland.gd` — The farmland round Pixelheim's walls on the Reach, by the town's age (PIX-397, step 1).
- `scripts/features/farmland/feature.gd` — The farmland round the town on the Reach in the harness (PIX-397)
- `scripts/features/feature.gd` — A feature that plugs itself in from a folder of its own (PIX-361): its harness flags, presets, report fields, look book shots and map layers, beside the core's.
- `scripts/features/features.gd` — Every feature under scripts/features/ (PIX-361), found once: each folder there is one, its feature.gd a Feature, in the folders' name order.
- `scripts/features/first_lamp/feature.gd` — The First Lamp, in the world: Fafnyr's words and the lamp found, then the night it is hung back on the gate (the rules and the lamp are FirstLamp's)
- `scripts/features/first_lamp/first_lamp.gd` — The First Lamp, the main story's last chapter, once Morvax has his answer
- `scripts/features/fishing/feature.gd` — A bite on the line (PIX-620): E on a fishing spot casts a FishingLine and E again pulls it, on the float's dip or not
- `scripts/features/fishing/fishing_line.gd` — A line out on the water (PIX-620): the float sits, then dips, and E on the dip lands the catch.
- `scripts/features/grudge/feature.gd` — The one that got away in the harness (PIX-622)
- `scripts/features/hand_lantern/feature.gd` — The hero's hand lantern in the harness (PIX-530)
- `scripts/features/home_improvements/feature.gd` — The house's improvements in the harness (PIX-628)
- `scripts/features/jetty/feature.gd` — A pier standing in the sea in the harness (PIX-521)
- `scripts/features/jetty/jetty.gd` — A pier standing in the sea (PIX-521, the audit of the world's small art: Saltmere's jetty was Shade's bridge planks laid flat on open sea, « no piles, no shadow on the water, no head at the end and no mooring posts, and the moored boats tied to nothing »).
- `scripts/features/kings_count/feature.gd` — The Hollow King's count in the game: its map layer (KingsCountLayer), E and its cap
- `scripts/features/kings_count/kings_count.gd` — The Hollow King's count (the Kings' Vault's idea to play with)
- `scripts/features/kings_count/kings_count_layer.gd` — The Hollow King's things and his pile (KingsCount) laid in his hall, under everyone who walks there, while he keeps it, and once he has it all back.
- `scripts/features/lamps/feature.gd` — The lamps in the harness (PIX-323, PIX-324; PIX-361's first feature)
- `scripts/features/landmarks/feature.gd` — The open country's landmarks in the harness
- `scripts/features/landmarks/landmarks.gd` — The open country's landmarks: something worth stopping for on every screen of it.
- `scripts/features/lantern_night/feature.gd` — Lantern Night in the harness (PIX-362): `--lantern` and its preset, and the report's lantern=, their rows beside this script and their flows in tools/flows.d/lantern_night.txt
- `scripts/features/lantern_night/lantern_layer.gd` — The Reach's lamps on Lantern Night (PIX-362)
- `scripts/features/lantern_night/lantern_night.gd` — Lantern Night's rules (PIX-362, the Post's step 7b)
- `scripts/features/lantern_night/lantern_pass.gd` — Fafnyr's pass on Lantern Night (PIX-362)
- `scripts/features/legends/feature.gd` — The bounty board's local legends in the harness (PIX-641)
- `scripts/features/lookout/feature.gd` — The lookout on the mountain road in the harness (PIX-363)
- `scripts/features/lookout/lookout.gd` — The lookout on the mountain road (PIX-363, the Post's step 6b): a brass spyglass on a tripod beside the road where it turns under Morvax's forge, over the drop.
- `scripts/features/lookout/lookout_screen.gd` — The view from the lookout on the mountain road at night (PIX-363)
- `scripts/features/loot_pop/feature.gd` — Loot that pops, in the harness (PIX-492): `--loot` and the report's loot=, their rows beside this script and their flows in tools/flows.d/loot_pop.txt.
- `scripts/features/market_day/feature.gd` — Market day in the world (PIX-619): the square drawn again when the day that brings the stalls or takes them begins with the hero in town, Barker Jory's cries by him, E at a stall's counter, and the report's market=.
- `scripts/features/market_day/market_day.gd` — Market day's rules (PIX-619): every seventh day, from the Hamlet age on, visiting keepers set their stalls out on Pixelheim's square.
- `scripts/features/mine_carts/feature.gd` — The mine's carts in the game and its harness
- `scripts/features/mine_carts/mine_carts.gd` — The mine's carts (the Blackiron Shafts' idea to play with): an ore cart stands at the end of its rail (a map's `track` cells, its own the `cart` one).
- `scripts/features/mine_carts/mine_carts_layer.gd` — The mine's carts laid on a floor that has any (MineCarts), their rails under everyone who walks there.
- `scripts/features/mirefen/feature.gd` — The Mirefen alive in the harness (PIX-401)
- `scripts/features/mirefen/mire_art.gd` — What the Mirefen stands in that Shade's sheets don't draw (PIX-401)
- `scripts/features/mirefen/mire_dressing.gd` — The Mirefen alive (PIX-401, the v0.307 world audit: « a uniform fen of puddles and a few shrubs, one ruin and two camps »)
- `scripts/features/near_sounds/feature.gd` — The pieces heard where they stand (PIX-585: v0.420's jetty at Saltmere, its cloth in the wind and the burnt steads were silent)
- `scripts/features/night_shadows/feature.gd` — The lamps' shadows in the harness (PIX-490)
- `scripts/features/night_shadows/night_shadows_layer.gd` — What blocks the lamps' light on a map (PIX-490), once everything stands
- `scripts/features/relief/feature.gd` — Light relief in the harness (PIX-528): `--relief` and the report's relief=, and the lights' rim's `--rim` and rim= (PIX-531), their rows beside this script and their flows in tools/flows.d/relief.txt.
- `scripts/features/side_stories/choice_marks.gd` — What a side story's answer left standing in the world, drawn (PIX-623)
- `scripts/features/side_stories/feature.gd` — The regions' side stories in the harness (PIX-584): one quest in each of the seven regions, told by one of its people, with a twist or a choice.
- `scripts/features/storm/feature.gd` — Thunderstorms in the harness (PIX-491): `storm`, `drying` and `--strike`, the puddles' layer (PuddlesLayer) and the report's storm=, their rows beside this script and their flows in tools/flows.d/storm.txt.
- `scripts/features/storm/puddles_layer.gd` — What the rain leaves on a map under the sky (PIX-491)
- `scripts/features/sway/feature.gd` — The wind in cloth and reeds in the harness (PIX-521, MapLayer.sway, shaders/sway.gdshader)
- `scripts/features/tide/feature.gd` — The sea cave's tide in the harness: its map layer (TideLayer), `--tide` and the report's tide= and flood=, their rows beside this script and their flows in tools/flows.d/tide.txt.
- `scripts/features/tide/flood.gd` — The Tidecaller's sea in the second half of its fight.
- `scripts/features/tide/tide.gd` — The tide in the sea cave (its idea to play with): the sea breathes in and out on a clock of its own.
- `scripts/features/tide/tide_layer.gd` — The tide laid on a floor that has its channels or its rafts (Tide), under everyone who walks there.
- `scripts/features/town_wishes/feature.gd` — The townsfolk's small wishes in the world (PIX-642)
- `scripts/features/village_remembers/evenings.gd` — Where a few villagers spend their evenings (npcs.json `evening`: a map, a cell, the way they face and what they say there), each for a reason that says who they are
- `scripts/features/village_remembers/feature.gd` — The village remembers, in the world: Fafnyr's traces as the hero comes on them, his answer to Maren for the roofs and the wood by her wall, his mornings on Hilda's chimney
- `scripts/features/village_remembers/remembers.gd` — What the valley keeps of Fafnyr, before the collar comes off and after.
- `scripts/features/watch_bells/bells_layer.gd` — The watch bells hung on a floor that has any (WatchBells).
- `scripts/features/watch_bells/feature.gd` — The Greyhold cellars' watch bells in the harness and at the hero's hand
- `scripts/features/watch_bells/watch_bells.gd` — The watch bells of the Greyhold cellars (their idea to play with)
- `scripts/features/wayside_moments/feature.gd` — Wayside moments in the world and the harness (PIX-625).
- `scripts/features/wayside_moments/wayside_moments.gd` — Someone by the road (PIX-625, After an hour's proposal 11): at most one small scene a day, so a road walked ten times can still say "what's this?".
- `scripts/features/waysides/feature.gd` — The Reach's wayside lanterns in the harness (PIX-397, step 4)
- `scripts/features/waysides/waysides.gd` — Wayside lanterns on the Reach's main roads (PIX-397, step 4; the v0.307 world audit: « at night the Reach is unlit beyond the town »)
- `scripts/fire_art.gd` — The fires of a burning house (PIX-327): the Night of Ash's ruins and the Night of Bells' roofs.
- `scripts/firebolt.gd` — A foe's shot in flight: a fireborn elite's firebolt (PIX-155), or a shooter's arrow, ball or flame (PIX-410, Reach.shot).
- `scripts/first_page.gd` — The first page of the courier's book, « This book belongs to… », which hero creation and the saves both are
- `scripts/fought.gd` — Whoever a foe can fight, the hero and the companion walking with them, and the one way a foe's blow lands on them.
- `scripts/gait.gd` — How the cast walks (PIX-243): the hero, the villagers, the monsters and the wagon all step through their sheet's walk (PunyArt.WALKS) by the ground they cover, not by the clock, so their feet keep pace with the ground at any speed
- `scripts/game_clock.gd` — The game's own clock (PIX-276): the time the world has lived, counted in its physics ticks, sixty a second.
- `scripts/gate_art.gd` — What a shut gate looks like (PIX-254, Gates): the road still there and the land past it in sight, something drawn across it that blocks like any prop.
- `scripts/goods_page.gd` — What the pack and a counter are both made of, as tools/pack_art.py draws them
- `scripts/ground_detail.gd` — The small things in the grass (PIX-305): tufts, clover, flowers, pebbles, twigs, and the mire's reeds and sedge, which Scatter.detail picks a cell at a time.
- `scripts/grown_art.gd` — The foes drawn bigger than their kind (Enemy.growth: the fourteen named ones, Fafnyr on the Night of Bells), drawn anew at that size on the world's own pixels.
- `scripts/grown_looks.gd` — How each grown foe is drawn (GrownArt): its own stuff in place of its kind's colours, and what the story puts on it.
- `scripts/grown_pen.gd` — What draws on one frame of a grown foe (GrownArt)
- `scripts/hamlet.gd` — Each settlement beyond Pixelheim its own (PIX-313, the audit's « bare and all alike »: Saltmere's long thatch slabs on an empty lawn, the same slate cottage at Greyhold, the Frostgate, Blackiron and the mountain, no fence, garden, net or boat, no smoke by day, and barrels as tall as the villagers beside them), and Morvax's smithy at the top of the mountain road (PIX-312: the stock cottage, no chimney, no fire).
- `scripts/hamlet_art.gd` — What the settlements beyond Pixelheim are dressed in that Shade's sheets don't draw (PIX-313), and the story's last set pieces (PIX-312)
- `scripts/harness.gd` — The agent verification harness, loaded only for `--screenshot` runs (world.gd adds it; it never ships in play)
- `scripts/harness_boot.gd` — The screenshot harness's boot (PIX-357): a `--screenshot` run's throwaway hero and settings, and the presets its flows ask for before the first map is drawn (`--town-tier`, `--built`, `--bells`...).
- `scripts/harness_flags.gd` — The screenshot harness's flags (PIX-262), every one in a single table: its name, what it takes and what it does.
- `scripts/harness_report.gd` — The screenshot harness's report line (PIX-273)
- `scripts/harness_steps/combat.gd` — The harness's fighting steps (PIX-357): the hero's level, gear and wounds, a foe fought, cast at or felled, the fall, the mimic, a flight.
- `scripts/harness_steps/measure.gd` — The harness's measuring steps (PIX-357): what entering maps and rooms costs, the CPU's frames, the walking and turning checks, the look book, perf and what overflows.
- `scripts/harness_steps/screens.gd` — The harness's screens (PIX-357): the sheets, the title and its menus, the pack, the codex, the journal, the counters and ledgers, the saves, and keys pressed at whatever opened.
- `scripts/harness_steps/story.gd` — The harness's story steps (PIX-357): story scenes, the Night of Bells, quests, the Post, conversations, the town's tours, the ending.
- `scripts/harness_steps/travel.gd` — The harness's steps that move the hero or the camera (PIX-357)
- `scripts/harness_steps/world.gd` — The harness's steps in the world itself (PIX-357): the hour, the festival, the cast's lineup, a chest, a station or a bed used, and the shot held.
- `scripts/hero_doll.gd` — The hero big, in the gear they wear: drawn layers (assets/ui/book/doll/, by tools/doll_art.py) laid from back to front on the book's grid, chosen as the small hero of the world is dressed (PunyArt.dressed)
- `scripts/home_screen.gd` — The house's fixtures, one screen per `mode` (HouseStorage, Trophies, Nook and the pack's Craft in the web game)
- `scripts/house_art.gd` — The houses of the world, each one picture of our own standing on its foot: which picture stands at which door, and how it stands there.
- `scripts/hub_art.gd` — What the hubs grow as their post roads fill (PIX-324, Hubs)
- `scripts/hud_art.gd` — What stands over the world as it is played, drawn by the hand that drew the courier's book (assets/ui/hud/, by tools/hud_art.py)
- `scripts/hud_dock.gd` — The hero's own HUD, the courier's small things (HudArt) in the screen's bottom corners, so the world is what is seen first.
- `scripts/hurt_edge.gd` — The faint red at the screen's edges when the hero is hurt (PIX-447)
- `scripts/ink.gd` — Where the pixels are (PIX-268): the ink a word draws in a pixel font and the head a figure's frame draws, measured on the pixels themselves, so a mark over a head is centred on the one by the other.
- `scripts/interactables.gd` — Treasure chests, door signs and waypoints (assets/maps/interactables.json, edited by hand).
- `scripts/inventory_screen.gd` — The pack, a page of the courier's book (GoodsPage)
- `scripts/item_icons.gd` — Every item's icon, the ailment marks and the stats', all Shade's (PIX-138), as mapped in assets/puny/icons.json
- `scripts/journal_screen.gd` — The journal (PIX-239, after Tom's playtest: « le journal c'est pas clair »), five pages of the courier's book, a ribbon each
- `scripts/juice.gd` — How a fight feels (PIX-226): a pure-white flash when a blow lands, a death that dissolves pixel by pixel into embers, a squash and stretch on the hero, and a slash's arc trailing every swing in the weapon's colour.
- `scripts/kept_ground.gd` — A map's ground as its first visit this session worked it out (One Reach, PIX-269, step 4)
- `scripts/keycap.gd` — A key the player can press, drawn as one (PIX-193)
- `scripts/lamp_art.gd` — Lamps and lit windows (PIX-311).
- `scripts/layout.gd` — Where a screen's pieces may go (Solid Ground, PIX-229/230): inside the canvas the player sees.
- `scripts/ledger_screen.gd` — Shared frame for the town's ledgers (town hall, bank)
- `scripts/light_rig.gd` — The world's light, frame by frame (PIX-221)
- `scripts/lights.gd` — Light and darkness (PIX-221).
- `scripts/loading.gd` — The loading touch (PIX-616): the Tin Lantern swinging at the foot of the screen while a map is drawn ahead and takes longer than a door's fade (the Reach's first visit: `touch`), and the dark a world started over is built under, the lantern in it (a hero begun, a slot played, a language chosen: `cover`).
- `scripts/lookbook.gd` — The look book (PIX-220): the same scenes, staged the same way every time
- `scripts/loot_pop.gd` — A kill's win on its way to the hero (PIX-492)
- `scripts/map_ahead.gd` — The next map drawn ahead of a door (PIX-616)
- `scripts/map_data.gd` — A world map loaded from its JSON (assets/maps/<id>.json, edited by hand or drawn as a sketch in maps-src and run through tools/mapgen.py)
- `scripts/map_ground.gd` — The map screen's page as a chart drawn by hand: what its paper is washed with, and every thing drawn on it and where.
- `scripts/map_layers/camps_layer.gd` — The packs' camps, the town's boards, stalls, tents and post box, and the houses on fire (PIX-142, PIX-145, PIX-197, PIX-327)
- `scripts/map_layers/dungeon_layer.gd` — A dungeon floor in Shade's Puny Dungeon (PunyDungeon, DungeonLook, PIX-255, PIX-291, PIX-292, PIX-310)
- `scripts/map_layers/gates_layer.gd` — The gates the story still keeps shut, each dungeon's way in drawn in its setting, and a mining country's workings (PIX-254, PIX-290, PIX-308)
- `scripts/map_layers/ground_layer.gd` — The open air's ground (PunyTerrain, KeptGround, PIX-269, PIX-305, PIX-307)
- `scripts/map_layers/map_layer.gd` — One kind of what MapView draws, in a script of its own (PIX-359)
- `scripts/map_layers/patches_layer.gd` — What lies on the ground to be picked, and the post boxes as they stand (PIX-143, PIX-250, PIX-286, PIX-320)
- `scripts/map_layers/props_layer.gd` — Shade's props standing outdoors, the street lamps among them (PunyProps, LampArt, PIX-163, PIX-311)
- `scripts/map_layers/rooms_layer.gd` — Inside, Shade's rooms from the Medieval Age pack (PunyInterior, PIX-133, PIX-163)
- `scripts/map_layers/ruins_layer.gd` — The old stone ruins in the open (Ruins, RuinArt, PIX-381) and the walls still standing there (StoneWalls, PIX-386)
- `scripts/map_layers/settlements_layer.gd` — Each settlement's set dressing, what the Post's routes put up, chimney smoke and the village seen far off (Hamlet, Routes, PIX-248, PIX-313, PIX-322)
- `scripts/map_layers/shadows_layer.gd` — The scenery's shadows on the ground (PIX-449)
- `scripts/map_screen.gd` — The map screen (M/Tab): a chart of the land drawn by hand on parchment (MapGround), inked in where the hero has been and bare where they haven't, the hero, the waypoints and the lairs the bounty board has posted (PIX-156) marked
- `scripts/map_view.gd` — One visit to a map, as drawn (PIX-136): Shade's ground, houses, rooms and dungeons, the props, field scatter, chests and door signs, and the invisible boxes on what the hero can't walk into.
- `scripts/marks.gd` — The marks over the world (PIX-284, PIX-289), one family in the UI's palette
- `scripts/meadow.gd` — The open country's grass: how tall it stands and where its tufts grow (shaders/meadow.gdshaderinc draws it).
- `scripts/motes.gd` — The small life of the world (PIX-225): fireflies at dusk and night over the grass and in the woods, dawn's mist over the river and the grass (PIX-526), leaves falling in the forests, dust floating in a room's light, embers off forges, hearths and camp fires, dust and splashes under the hero's feet, sparks where steel meets armour.
- `scripts/npc.gd` — A villager: their Puny sheet (PunyArt, PIX-130), a body the hero bumps into, and — for wanderers — an amble around the pacing loop, walking the way they step.
- `scripts/npcs.gd` — Villagers (assets/data/npcs.json): the fixed townsfolk, tier-gated settlers included, and the recruits who wait in the wilds until they move to town.
- `scripts/open_ground.gd` — The Medieval Age's snow laid as patches over the snowfields (PIX-305), so the drifts have edges of their own, tufted the way the pack's sample maps lay them
- `scripts/options_screen.gd` — Options (Options.tsx), in tabs (PIX-546): Sound (music, effects and ambience, PIX-411), Display, Access and Controls, the journal's tabs on the page's top edge.
- `scripts/paid_art.gd` — The paid packs the game requires, and what it says at boot without them (PIX-558).
- `scripts/passage.gd` — How the hero comes to a place (PIX-500): the five ways `world.go` takes and what each one does where it arrives.
- `scripts/pause_screen.gd` — The Escape menu (PauseMenu.tsx): resume, the saves (slots and codes), options, or back to the title.
- `scripts/perf_probe.gd` — The perf guard (PIX-220): how long each stage of a frame takes, from the engine's own signals
- `scripts/place_title.gd` — The card that names where the hero has come to (PIX-269, after Tom's "I still don't like the door between maps").
- `scripts/play_bridge.gd` — The bridge tools/play.py plays the web build through (PIX-423): an agent's keys in, what the game knows out, one command at a time.
- `scripts/player.gd` — The action hero, drawn from Shade's Puny sheet for the hero's role (PunyArt, PIX-130)
- `scripts/postmark.gd` — The courier's book's postmarks (PIX-321)
- `scripts/puny_art.gd` — Who wears which of Shade's CC0 sheets (assets/puny, PIX-130), and how each sheet family is laid out.
- `scripts/puny_dungeon.gd` — Shade's Puny Dungeon (assets/puny/dungeon, CC0, PIX-130)
- `scripts/puny_interior.gd` — The rooms behind the town's doors in Shade's Puny World Medieval Age (PIX-133), the way his sample cottages and smithy are furnished
- `scripts/puny_props.gd` — What stands on the outdoor ground, in Shade's Puny World Medieval Age (PIX-137)
- `scripts/puny_sheet.gd` — One of Shade's 16px tilesets with its Tiled tileset (.tsx)
- `scripts/puny_terrain.gd` — Shade's Puny World overworld (assets/puny/world, CC0, PIX-130) drawn over the web game's maps.
- `scripts/puny_town.gd` — The houses of a map, read off its cells (`houses`: a cluster of roof, its doors and its signs on the bottom row; HouseArt stands a picture on each), and Shade's Puny World Medieval Age as a tile set (PIX-133), which the rampart, the streets' paving, the open ground and the flowers are cut from.
- `scripts/rampart.gd` — Pixelheim's rampart and its gate (PIX-248, Tom: "double rempart ça fait bizarre à l'intérieur du village et l'entrée est pas claire ni la sortie").
- `scripts/rankup_screen.gd` — The rise in rank (RankUpOverlay.tsx, useRankUp; PIX-244 made it a moment: Tom asked for « une meilleure animation quand on passe d'une classe au-dessus »), a page of the courier's book that lights up
- `scripts/reach_plane.gd` — The Reach as one plane (One Reach, PIX-269, step 3).
- `scripts/rebuild_rise.gd` — A building rising on the town's tour (PIX-264).
- `scripts/relief.gd` — Light relief's materials and the stone it carves (PIX-528, PIX-529)
- `scripts/reveal_screen.gd` — The town risen (PIX-147): after a project is funded, the camera walks the town to what was built
- `scripts/rim_woods.gd` — The rims' woods of one drawing in rows, each hidden while it lies off the screen (PIX-673).
- `scripts/ring_toss_screen.gd` — The festival's ring toss (PIX-159): a ring slides along the rail, back and forth, quicker each throw; E throws it, and it lands if it's over the peg.
- `scripts/road_shape.gd` — The shape of a country road's ends and turns (PIX-404), as a mask the ground's shader reads (shaders/road_shape.gdshaderinc).
- `scripts/road_wear.gd` — The wear of wheels and feet on the dirt roads (PIX-307).
- `scripts/room_art.gd` — A keeper's room its own (PIX-315): Liane keeps the stars in her observatory, and nothing in Shade's packs is a telescope, a star chart or a globe of the sky.
- `scripts/route_art.gd` — What the Post's routes put up beside the road (PIX-322)
- `scripts/ruin_art.gd` — The ruins' pieces (Ruins, PIX-381), drawn once a session into one atlas
- `scripts/ruins.gd` — The old stone ruins standing in the open (PIX-381, Tom: « can you revamp this, there are many across the full map, it's super ugly »)
- `scripts/sand_shape.gd` — Where Saltmere's sand meets its grass and its road (PIX-551), as a mask the ground's shader reads (shaders/sand_shape.gdshaderinc).
- `scripts/saves_screen.gd` — The saves screen (Esc, and Saves on the title): the first page of each courier's book (FirstPage).
- `scripts/scatter.gd` — Puny World objects scattered on terrain (PIX-130), and which of them stand in the way (PIX-137).
- `scripts/screen.gd` — What every screen shares (PIX-136): the menus, pages and conversations that open over the world.
- `scripts/seam.gd` — The lines between the Reach's maps (One Reach, PIX-269, steps 5 and 6).
- `scripts/shader_warm.gd` — Every shader compiled before it is first seen
- `scripts/shop_screen.gd` — A keeper's counter, a page of the courier's book (GoodsPage), for anyone who sells
- `scripts/shop_sign.gd` — The town's shop signs (PIX-134, PIX-553)
- `scripts/skill_fx.gd` — Each skill's own look and the weapons' (PIX-396), from Shade's Puny Skills strips as icons.json's skill_fx maps them
- `scripts/skills_screen.gd` — The hero's skills, a page of the courier's book
- `scripts/skyline.gd` — The village seen from outside (PIX-248).
- `scripts/slicer.gd` — Work cut into slices a frame (One Reach, PIX-269, step 5)
- `scripts/sound.gd` — The game's ears (PIX-128).
- `scripts/stair_rise.gd` — A way out opening where a dungeon's boss fell (PIX-339, Tom: « ça fait bizarre de tuer un boss et qu'un escalier pop »).
- `scripts/stat_block.gd` — The gear's share of a stat, as a ledger's rows say it (PIX-626).
- `scripts/state/ailments.gd` — Status effects on one combatant (combat.ts), in real time: a web turn lasts TURN_SECONDS.
- `scripts/state/bearing.gd` — Where the hero is headed, their bearing (PIX-239, PIX-240)
- `scripts/state/bells.gd` — The Night of Bells (PIX-253 step 9, chapter 7): the dragon comes back to the square, and this time the village is ready.
- `scripts/state/bestiary.gd` — The monsters and what fighting them pays, ported from src/game/combat (monsters, encounters, drops, combat formulas) and hero/mastery.ts.
- `scripts/state/catalog.gd` — Game data (assets/data/catalog.json, edited by hand)
- `scripts/state/choices.gd` — What a side story's answer puts in the world (PIX-623).
- `scripts/state/company.gd` — Who walks with the hero, for one chapter: Bram, from the word he gives in Pixelheim to the rail he leaves at Blackiron (assets/data/companion.json).
- `scripts/state/deeds.gd` — Deeds (PIX-219): long goals for a hero who has done the rest, read off what the save already knows
- `scripts/state/depths.gd` — A region's dungeon in floors (PIX-255, after Tom: « Les donjons, ça serait bien sur plusieurs étages, c'est un peu simple »).
- `scripts/state/economy.gd` — The town economy's rules, ported from src/game/economy/{shop,jobs,recipes, rarity}.ts
- `scripts/state/enemy_state.gd` — What a foe is doing, one state at a time, and which state may follow which (PIX-501).
- `scripts/state/gains.gd` — What the hero wins, as things the world shows rather than words in the log (PIX-245: Tom found it "beaucoup d'écrit")
- `scripts/state/game_settings.gd` — Device preferences (src/app/settings.ts), deliberately NOT part of the save so they never travel inside a save code
- `scripts/state/game_state.gd` — The one game state (autoload `GameState`): typed sections for the hero, the pack, the settlement, progression and the explored world.
- `scripts/state/gates.gd` — The gates (PIX-254, the main story v2's step 3; Tom: « bloquer des passages dans une autre zone tant qu'on n'a pas fait certaines choses »).
- `scripts/state/gathering.gd` — Gathering spots (PIX-143): patches of each wild region's material that the hero picks by walking over, or with E facing one (PIX-592).
- `scripts/state/grudge.gd` — The one that got away (PIX-622): the foe that fells the hero keeps the gold the fall costs, and becomes somebody.
- `scripts/state/hero_rules.gd` — What the hero's numbers add up to, ported from src/game/hero/{character, skillTree,paths,ranks}.ts
- `scripts/state/hero_state.gd` — The hero record, field for field the web `Hero` (src/game/types.ts).
- `scripts/state/holdings.gd` — The hero's stake in Pixelheim (PIX-261, out of game_state.gd)
- `scripts/state/homecoming.gd` — Coming Home (PIX-253 step 10, chapter 8): Morvax's choice and the endings.
- `scripts/state/household.gd` — The hero's house (PIX-261, out of game_state.gd)
- `scripts/state/hubs.gd` — The hubs grow (PIX-324, Something to Come Back To's step 5)
- `scripts/state/hunts.gd` — The named monsters (PIX-156): one notorious creature per wild region, each bigger and meaner than its kind, with a lair it keeps to and one move of its own.
- `scripts/state/inventory_state.gd` — Gold and everything carried (web GameState: gold, inventory, gear, equipped).
- `scripts/state/journal.gd` — The journal's quest page as rows (PIX-239, after Tom's playtest: "le journal c'est pas clair")
- `scripts/state/lamps.gd` — The land heals round the lamps (PIX-323, Something to Come Back To's step 4)
- `scripts/state/legends.gd` — Local legends on the bounty board (PIX-641).
- `scripts/state/letters.gd` — Maren's five letters (PIX-253, the main story's new beginning).
- `scripts/state/loot_burst.gd` — What a kill's win looks like on its way to the hero (PIX-492)
- `scripts/state/main_quest.gd` — The main quest (PIX-144): chapters of steps read from the save, so the game can always say what comes next
- `scripts/state/night_shadows.gd` — The rules of the shadows the lamps cast in the dark (PIX-490): what blocks their light, from what footprint, and which few lights cast.
- `scripts/state/packs.gd` — Wild packs with homes (PIX-142): each pack lives at its spawn's home, wanders a few tiles from it, notices a hero it can see, gives up a chase that strays too far and walks home healed
- `scripts/state/post.gd` — The Pixelheim Post (PIX-320, Something to Come Back To's first step)
- `scripts/state/post_state.gd` — The Pixelheim Post as the hero has kept it (PIX-320): only what they did.
- `scripts/state/posting.gd` — The Pixelheim Post in play (PIX-320): the day's post taken from the box on the square, a piece handed over to its addressee (their line, the tip, a reply to carry back).
- `scripts/state/progression_state.gd` — The quest ledger, the story's, the hunts and deeds (the save's story and quests sections).
- `scripts/state/prologue.gd` — The Night of Ash (PIX-152): the courier's first night, played.
- `scripts/state/questing.gd` — Quests, conversations and the Night of Ash (PIX-261, out of game_state.gd)
- `scripts/state/quests.gd` — The villagers' quests (src/game/quests.ts): talking to a giver accepts their quest, talking again with the objective met turns it in.
- `scripts/state/ranks.gd` — Rank evolution (src/game/hero/ranks.ts): every 5 levels the hero ascends to a new title and banks a bonus skill point (HeroRules.apply_level_ups).
- `scripts/state/reach.gd` — How far every blow reaches (PIX-410, Tom: « je peux toucher les ennemis de loin mais ça fait pas sens si je suis un guerrier »)
- `scripts/state/relics.gd` — The five relics (PIX-170): what the five climbers left in the Reach
- `scripts/state/routes.gd` — The Post's routes (PIX-322, Something to Come Back To's step 3): the roads the courier carries the post along, and what they grow.
- `scripts/state/save_codec.gd` — Pixelheim's own save format, v5 (PIX-302)
- `scripts/state/save_slots.gd` — Save slots on disk: <dir>/slot_<n>.save, each a v5 save file (SaveCodec, PIX-302).
- `scripts/state/settlement_state.gd` — The hero's stake in Pixelheim village (web GameState: house, properties, townTier, settlers, bardSong, investments).
- `scripts/state/skills.gd` — The skill trees (hero/skillTree.ts) and the stat sheet (hero/statInfo.ts, applyStatPoint)
- `scripts/state/slot_card.gd` — What a hero's card on the Saves screen says (PIX-302), from the slot's summary (`SaveSlots.summary`, read off the save's card)
- `scripts/state/spoils.gd` — What the hero wins (PIX-261, out of game_state.gd)
- `scripts/state/story.gd` — The Ember Seal told through play (PIX-153)
- `scripts/state/text.gd` — The game in more than one language (PIX-195).
- `scripts/state/text_budget.gd` — One rule for the words on the screen (PIX-334: Tom, after a fight with a pack, « y'a aussi trop d'infos qui pop d'un coup sur l'écran en texte »).
- `scripts/state/title_stage.gd` — The title's scene (PIX-574): which Pixelheim stands behind the logo, the clock its evening runs on and the path its camera drifts along.
- `scripts/state/town.gd` — Pixelheim's growth and money that works, ported from src/game/economy/ {town,bank}.ts and settlers.ts
- `scripts/state/trade.gd` — The hero at the counter (PIX-261, out of game_state.gd)
- `scripts/state/training.gd` — The hero's skills and stats (PIX-261, out of game_state.gd)
- `scripts/state/tricks.gd` — A common foe's one trick (PIX-489), by its kind, so every fight reads differently
- `scripts/state/upkeep.gd` — The hero's body and kit (PIX-261, out of game_state.gd)
- `scripts/state/vault.gd` — The Kings' Vault (PIX-257, the main story's step 11): what comes after the story.
- `scripts/state/weapon_craft.gd` — What a hero's own way with their weapon asks of the player (PIX-693)
- `scripts/state/world_state.gd` — Where the hero stands and what they have explored (web WorldState plus the top-level worldSteps).
- `scripts/stats_screen.gd` — The hero's own page of the courier's book
- `scripts/stone_walls.gd` — The walls standing in the open that are neither a ruin nor Pixelheim's rampart (PIX-386, Tom on PIX-381's ruins: the other walls built from the same pale pieces)
- `scripts/storm.gd` — A thunderstorm over the hero, frame by frame (PIX-491)
- `scripts/streets.gd` — Paving in the Medieval Age's stone (PIX-307).
- `scripts/telegraph.gd` — A danger marked on the ground before it lands (PIX-150, shared by the bosses and, PIX-155, the elites)
- `scripts/tent_art.gd` — The tents people and packs sleep in, one to each folk, pitched in the world.
- `scripts/throne_screen.gd` — Morvax's choice (PIX-253 step 10; the old throne's choice, PIX-157, re-aimed): the courier's last word.
- `scripts/title_entrance.gd` — The title's entrance on a launch (PIX-392, PIX-574): the loading picture comes alive.
- `scripts/title_screen.gd` — The title (PIX-139): PIXELHEIM cut in gold over the game itself (PIX-574), and the menu: Continue, New Game (hero creation), the saves, options, or What's new.
- `scripts/touch.gd` — The phone version (PIX-162): whether to play by touch, and how the game's 1280x720 canvas sits on a screen of another shape.
- `scripts/touch_controls.gd` — On-screen controls for a phone (PIX-162)
- `scripts/town_hall_screen.gd` — The village's projects (PIX-145), across the mayor's counter or at the board on the square
- `scripts/trick_brain.gd` — A common foe's own trick as it plays (PIX-489), riding on the enemy (its parent) as an elite's brain does
- `scripts/ui_style.gd` — The game's one look (PIX-138): the courier's papers, by the hand that drew the field book.
- `scripts/wading.gd` — Wading through shallow water (PIX-548: the Mirefen's strips beside its boardwalks looked like water that should stop the hero, who walked through them dry)
- `scripts/waypoints.gd` — Fast travel's choice on the map screen (PIX-241: "on a waypoint, show where it takes you")
- `scripts/ways.gd` — The ways between maps (PIX-269: "it isn't clear where to walk to go on").
- `scripts/weather.gd` — Each region's air and the sky's weather (PIX-224).
- `scripts/woods.gd` — The woods as they stand (PIX-309).
- `scripts/world.gd` — World orchestration: loads the maps (assets/maps), builds their TileMapLayer, moves the hero through portals and doors, and runs the frame.
- `scripts/world_art.gd` — What stands in the world, drawn by our own hand in one paintbox (tools/hand/kit.py)
- `scripts/world_bells.gd` — The Night of Bells on the town map (PIX-253 step 9): Bells holds its rules, this plays them.
- `scripts/world_camera.gd` — The world's camera (Solid Ground, PIX-260: moved out of world.gd as it was).
- `scripts/world_delve.gd` — The dungeons' floors as the hero walks them (Solid Ground, PIX-260: moved out of world.gd as they were)
- `scripts/world_foes.gd` — The world's foes (Solid Ground, PIX-260: moved out of world.gd as they were)
- `scripts/world_folk.gd` — The villagers (Solid Ground, PIX-260: moved out of world.gd as it was)
- `scripts/world_fx.gd` — What flashes and floats over the world (Solid Ground, PIX-260: moved out of world.gd as it was)
- `scripts/world_hud.gd` — The HUD over the world (Solid Ground, PIX-260: moved out of world.gd as it was)
- `scripts/world_interaction.gd` — What E does in the world (Solid Ground, PIX-260: moved out of world.gd as it was), in the web's INTERACT order
- `scripts/world_messages.gd` — What the world tells the hero in words (Solid Ground, PIX-260: moved out of world.gd as it was)
- `scripts/world_neighbours.gd` — The maps drawn beside the hero's (One Reach, PIX-269, steps 5 and 6).
- `scripts/world_soundscape.gd` — What the hero hears (Solid Ground, PIX-260: moved out of world.gd as it was)
- `scripts/world_stage.gd` — The story played over the world (Solid Ground, PIX-260: moved out of world.gd as it was)
- `scripts/world_tiles.gd` — Tile tables: the tile ids a map file may use (test_map_files refuses any other) and which the hero walks on.
- `scripts/yards.gd` — What Pixelheim's households keep about their houses, and the square's dress, by the town's age (PIX-382).
<!-- layout.py: to here -->
