# Pixelheim — Godot

Pixelheim in Godot 4.7 ([Godot Migration](https://linear.app/pixelheim/project/godot-migration-4ba6c77b3226) project). Its maps and data tables live here (`assets/maps/`, `assets/data/`) and are edited directly; see [Data](#data).

## Run

```sh
../scripts/fetch-private-art.sh  # once: the paid art (below)
godot --path godot            # play (or open godot/ in the Godot editor)
```

### Paid art

Everything in the world is drawn for this game and is in this repository
(`tools/hand/`, `assets/world/`). What was bought is the item, skill and
ailment icons, from Shade's paid Survival, Armor, Jewelry and Puny Skills
packs, a few cut from his **Puny World Medieval Age** and his free CC0 icon
sheets, mapped in `assets/puny/icons.json` (`scripts/item_icons.gd`,
PIX-138). Their licences forbid redistributing the packs, so they are not in
this repository: they live in the private `TomKlotzPro/pixelheim-assets` repo
under `retro-rpg/shade/`. `scripts/fetch-private-art.sh`
installs the atlas into `godot/assets/puny/medieval/` and every icon
`icons.json` names into `godot/assets/puny/shade/`, and Leohpaz's paid sound packs as the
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
changelog) are the source: edit them directly, keeping their shape. Every
map has a sketch in `maps-src/`, a character a cell, that `tools/mapgen.py`
writes it from (`--read` the other way), and a test keeps the two together.
The unit tests keep them whole:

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
godot/tools/gut.sh                                           # all of them, about a minute
godot/tools/gut.sh test_economy test_shop                    # a few
```

Config in `.gutconfig.json`; tests live in `test/unit/`.

## Agent verification harness

Headless Godot cannot render, so visual verification drives a real window
briefly, saves `screenshot.png` into `godot/` (or where `--shot <file>` says),
and quits. It lives in
`scripts/harness.gd`, which `world_boot.gd` adds only when `--screenshot` is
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
godot --path godot -- --screenshot title --title-clock 100   # its night (dusk at 40; `told` for the dawn after the story)
godot --path godot -- --screenshot title still        # with Reduce motion on (the painting still, no shine)
godot --path godot -- --screenshot title --keys enter --wait 6.5   # the opening (Pixelheim at nightfall); `--keys enter,esc` skips it
godot --path godot -- --screenshot --map vault_3 clear   # a floor of the Kings' Vault, every foe on it felled (its guardian too)
godot --path godot -- --screenshot --story ending_home --wait 20  # any story scene over the world (vault_door, ending_home: the credits roll)
godot --path godot -- --screenshot title --keys s,s,s # walk the title's menu with real keys (w, s, e, enter, esc, space)
godot --path godot -- --screenshot dockmenu           # the dock's menu of screens, open
godot --path godot -- --screenshot inventory --keys i # press keys at whatever screen the run opened (here: I closes the pack)
godot --path godot -- --screenshot --map town --look browser   # the desktop renderer in another of the app's looks (below)
```

The final `print` line reports the map id, hero cell, HP, gold, the save's place, draw calls, whether the world is held still (`paused=`) and which screens are open (`open=`), for assertions, then whatever else the run has, by name: after anything was won, what floated up from where it was won (`floats=+13 XP;+14 gold`) and how many lines the battle log showed (`logged=`); a gate's line (`gate=`), the packs on a wild map (`packs=`), and so on. Every field is a line of its subject's table in `scripts/harness_fields/` (`hero.txt`, `foes.txt`, `map.txt`, `screens.txt`...: `field | says`) with its own function in the script beside it (`hero.gd`), `field_<name>()`, which returns its text, or nothing when the run has none: a new field is a row in its place by name and its function in the same place. `scripts/harness_report.gd` finds them by name and joins them; a feature brings its own (`scripts/features/`). harness.gd never writes a field itself; a value it knows only part-way through (the clock as the hero wakes) it hands over with `report.note("clock", ...)`.

### Release flows

`godot/tools/flows.sh` runs the flows a release must not break (spawn,
portal, chest, shop, craft, quest, rank-up, fight, death and the inn, saves,
reading a conversation to its end, leaving one with Esc, and walking without
the camera shake)
through the harness. Each one checks the harness's report line and leaves its
picture in `godot/flows/<name>.png` (gitignored). `godot/tools/flows.sh fight die`
runs just those.

The flows are in `godot/tools/flows.d/`, a file a subject and a file a feature,
one a line under a comment saying what it walks through (`godot/tools/flows.txt`
says how one is written):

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
`tools/flows.d/` (town, rooms, travel, field, combat, dungeon, trade, story, quest,
screen, lang, save, gathering, title, rank, night). A script says which areas
it touches on an `## areas:` line under its `class_name`/`extends`, and
`tools/areas.txt` says it for every other file (PIX-353); a file neither
names runs every flow. `--plan` shows what it would run and why. `check.sh full` runs
everything CI runs. Neither opens the motion flows' window: `quick` says when
a change to the hero's sprite, walk, the camera or the hand-over at a line
between two maps calls for the windowed walk, which CI's jobs take on the PR.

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

While the game loads it shows the title's own first second: the courier on
the hill at the golden hour, the town below, the dragon asleep, and PIXELHEIM
where the title draws it. `tools/splash.py` lays that picture together from
the layers the game draws (`assets/title/`) and saves it as
`assets/splash.png`: the desktop app's boot splash (`boot_splash/image`,
unsmoothed, in black bars on a window of another shape like the game's
canvas) and the web page's picture (on a touch screen, whose shape the
game's canvas takes, the page draws the painting round it too). The web export
uses the game's own shell, `web/shell.html`, where the picture shows from the
first instant (PIX-517). The progress is told in it: the town's windows catch
the last of the sun, one by one, as the bytes arrive (what the engine's
`onProgress` counts). On a
paper label at the foot, a line of the world changes every few seconds over
the count ("38 / 64 MB"); a line that hasn't moved for four seconds says that
the first visit downloads the whole game; a failed load leaves a notice with
a "Try again" ribbon, and a second tab says the game is already open in
another, starting by itself once that one closes. The words are English or
French by the browser's language, from `splash.py`'s `WORDS`, in the page's
own cut of Alegreya Bold (the page loads nothing but itself and the picture);
nothing is in the markup, so nothing shows in the wrong language before the
title (PIX-295), and the tab and the window are titled just "Pixelheim".
Reduced motion keeps only the progress. The game tells the page when its
first screen is up (`window.pixelheimShown`, from `world_boot.gd`), and the page
fades off the title, which is the same picture come alive; titles after it
(back from the pause menu) rise out of the night's colour.
`python3 godot/tools/splash.py` lays the picture again and writes the page's
windows, words and paper into the shell; `--check` says when either is stale,
and `tools/test_splash.py` holds them (the French in the house style).

The painting itself is drawn by `tools/title/title.py` (Pillow; the layers and
their colours at the four hours) and packed for the game by
`tools/title/pack.py`.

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
- `assets/fonts/` — Alegreya (OFL, cut for the screen by `tools/type_cut.py`) for every word read, the words floating over the world too, Pixeloid (OFL) for the keycaps, Press Start 2P (OFL) for the logo (`FONTS.txt`)
- `assets/puny/` — art by Shade, CC0 (`LICENSE.txt`): the overworld from [Puny World](https://merchant-shade.itch.io/16x16-puny-world) and stone from [Puny Dungeon](https://merchant-shade.itch.io/16x16-puny-dungeon). `scripts/puny_terrain.gd` lays Puny World over the maps (wang corners on the dual grid, read from Shade's Tiled `.tsx`), raises ramparts and bridges, `scripts/skyline.gd` draws the village small in its block on the overworld, as the town stands (PIX-248), `scripts/rampart.gd` raises Pixelheim's own rampart, one wall in the Medieval Age's stone with its gatehouse where the road runs through (three wide between two towers, scorched until the Hamlet is built), in town and on the village far off alike, and `shaders/region_tint.gdshader` tones ash and mire
- `assets/ui/opening/` — the opening's paintings and the strip of paper under them, drawn by `tools/opening/`; `opening.json` says how each lies and plays
- `assets/map/ink.png` — the map screen's stamps (mountains, trees, landmarks, marks), drawn by `tools/map_ink.py`
- `assets/ui/book/` — the courier's book, the hero's pages: the open book, each class's tree, the climb, the medallions and marks, drawn by `tools/book_art.py`; `book.json` says where each lies. The bestiary's layers (`codex/`, `codex.json`) are `tools/codex_art.py`'s, the big beasts (`beasts/`) `tools/beasts/draw.py`'s
- `assets/maps/*.json` — all world maps (grid one row per line, spawn, portals), and `interactables.json` (chests, signs, waypoints); edit them directly
- `assets/data/catalog.json` — items, roles and skill data
- `assets/data/npcs.json` — villagers and recruits with their lines
- `assets/data/changelog.json` — every release, newest first: What's new, and the game's version
- `assets/data/economy.json` — shops and their stock per unlocked floor, recipes, stations, rarities
- `assets/data/town.json` — town tiers, deeds, rest and bank tuning; `assets/maps/town@N.json` / `town_house@N.json` are the tier redraws

- `scripts/`, `tools/` — each says what it is in its first lines: `python3 godot/tools/layout.py lamp night` lists those that speak of both words, `layout.py` alone all of them
