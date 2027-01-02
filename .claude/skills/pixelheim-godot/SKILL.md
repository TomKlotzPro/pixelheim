---
name: pixelheim-godot
description: Pixelheim, a Godot 4.7 game (godot/) - the rules every change needs (authorship, paid art, quiet runs, saves, how to check and ship), the ten scripts everything hangs from, how a feature plugs in, and topic pages read on demand (saves, verify, UI, hand, art, world, story, perf, release). Use whenever editing anything under godot/ or scripts/fetch-private-art.sh, cutting a release, or verifying Godot work.
---

# Pixelheim in Godot

Read this page before any change, then only the pages your change touches: the last section says which.

Pixelheim is a pixel-art action RPG in Godot 4.7 (`godot/`), played in the browser and as a desktop app. It belongs to Tom, who plays it and judges it. Agents write it.

- When a page and the code disagree, the code wins. Mend the page in the same branch.
- When the skill you loaded differs from your worktree's copy, the worktree's wins.
- The general game skills beside this one (`game-feel`, `rpg`, `game-ai`) are background. This one wins.

Paths below start from `godot/`.

## Rules no change may break

- **Tom is the only author.** No `Co-Authored-By`, no "Generated with" line, in a commit or a pull request, even when your harness asks for one.
- **What was bought never enters git**, the repository is public: Leohpaz's sounds and music, in `assets/audio/paid/`, and nothing cut from them. No picture is bought any more: never bring a pack's back.
- **The game always has those packs.** No fallback and no "if the pack is there": without them it stops at boot. `tools/paid_art.sh` puts them in a worktree and refuses any found staged.
- **Everything drawn is ours**, by our own tools (`hand.md`): the world, the pages, every icon, every spell. Only the sounds and music are bought.
- **Quiet runs.** Tom works on this laptop. Every Godot run takes `--headless --audio-driver Dummy`, and a picture comes from `tools/shot.sh` alone. No window, no sound, no image opened.
- **Never pass `--slot`.** It writes the player's real saves. Tests load fixtures (`saves.md`).
- **What a hero keeps lives in `GameState`** and changes through its methods. Written from elsewhere, it is neither saved nor shown.
- **An older save always loads.** Strangers play since the alpha (v0.496): no update takes their hero (`saves.md`).
- **Other agents share this machine.** Never `git stash`, whose stack every worktree shares, and stop only what you started. macOS has no `timeout`.

## What a player must feel

Code can be right and the game wrong. Before calling a change done, ask whether:

- the fight is fair: every blow is told before it lands, and reading the foe matters more than gear;
- nothing holds the hero up: no stutter, no still picture, no box to dismiss (`perf.md`);
- nobody is lectured: few words, each said once (`ui.md`);
- it is warm and funny, never childish: the wink comes at the second look (`story.md`, `hand.md`);
- it works by keys, pad, mouse and touch, in English and French, with Reduce motion and with larger text.

## The ten scripts everything hangs from

1. `GameState` (`scripts/state/game_state.gd`, an autoload): the hero's whole game. Sections that are saved, modules that change them (`trade`, `questing`, `spoils`), signals that say what changed.
2. `World` (`scripts/world.gd`): builds the pieces below, wires the signals, runs the frame. Only its `go` changes place.
3. `MapData`: one map's grid, regions, ways out, and what blocks.
4. `MapView`, with its layers in `scripts/map_layers/`: draws a `MapData`, a few milliseconds at a time.
5. `Player`, whose pieces walk and roll (`PlayerMoves`), strike (`PlayerSwing`), cast (`PlayerSkills`), are hurt and drink (`PlayerHealth`), and draw it (`PlayerDrawing`).
6. `Enemy`: one foe's body and state. `Foes` places them, and `TrickBrain`, `EliteBrain` and `BossBrain` choose their moves.
7. `Interaction`: what E does on the cell the hero faces, and the prompt over it.
8. `Stage`: the story's scenes, played by `Cutscene`.
9. `Hud`, with `Messages`: what stands over the world.
10. `Screen`: the base of every menu, page and conversation, dressed by `UiStyle`.

How they turn: a key reaches `Player`, `Interaction` or a `Screen`, which calls a method of `GameState`. That changes a section, marks the save and emits a signal. The world's pieces hear it and draw, sound or tell it.

For any other script or tool, ask by what it does: `python3 godot/tools/layout.py <words>`. No list of them is kept anywhere.

## Code that fits in

- Typed GDScript, tabs. Give a reference its type (`var world: World`, never `Node`) and add no `unsafe_` warning. A test's stand-in extends `test/bare_world.gd` or `test/bare_hero.gd`.
- A script opens with `class_name`, then its `## areas:` line, then a `##` sentence saying what it is. `layout.py` finds it by that sentence, `check.sh` picks the flows to run by those areas.
- `game_state.gd` and `sound.gd` are autoloads and take no `class_name`.
- Never name a static function after one of GDScript's own (`floor`, `round`): inside its class a call reaches GDScript's, without a word.
- Nodes are built in code, and `scenes/main.tscn` is the only scene. Signals go up, calls go down.
- A rule is a static function of a pure class in `scripts/state/`. Its numbers are in `assets/data/`, its test in `test/unit/`.
- Time play by `GameClock`, never by the machine's clock. What a fight waits on reads `GameClock.played()` (`since` too) and `create_timer(s, false)`: both stop under a screen.
- Throw dice with the global `randf()` and `randi()`, or a seeded generator. A flow must say the same thing at every run.
- Bind a tween to the node it moves (`node.create_tween()`). A looping one left on a freed node freezes the web build.
- A door or a reload frees every foe at once. A lambda that may outlive its node keeps `get_instance_id()` and asks `instance_from_id()`: a freed capture is an error at each call.
- Every menu extends `Screen`. Take a key as an event, never by polling `Input`: the screen and the hero would both act on it (`ui.md`).
- Every word a player reads goes through `Text.t` or a data file, then `python3 godot/tools/i18n.py`, then its French in `locale/fr.po`.
- Written once, use it: a data table is `Text.doc(name)`, its row `Catalog.one(rows, id, by)`, a piece of a picture `Ink.part(of, box)`, a click `UiStyle.clicks(thing, does)`, a page's layer `sheet(name)`, time since `GameClock.since(at)`.

## How a feature plugs in

A feature lives in `scripts/features/<name>/` and no shared file changes. `features/lamps/` is the worked example.

1. Write `feature.gd`, which extends `Feature`. That class documents each hook: presets, map layers, a call every second, E and its prompt, where the Next line leads, the hero's blow, a great foe's second act. Write only those you use.
2. Put its rules in `scripts/state/<name>.gd` with a test, and its table in `assets/data/`.
3. Stand a prop with `MapLayer.stand_on` and make it block with `MapLayer.block`.
4. Beside `feature.gd`, add only what it needs, in the core's own formats: `harness_flags.txt`, `harness_report.txt`, `lookbook_shots.jsonl`.
5. Write its flows in `tools/flows.d/<name>.txt` (`verify.md`).

When no hook fits, wire it into the piece of the world it belongs to (`scripts/world_*.gd`), or add a hook every feature gets.

Any change a player sees also needs:

- a saved field only for what can't be worked out from the rest (`saves.md`);
- a flow that would fail without it;
- its French;
- a line in the root `README.md`'s features when it is new;
- the page of this guide whose rule it changed.

## Checking and shipping

1. In a fresh worktree run `bash godot/tools/paid_art.sh`, then `godot --headless --audio-driver Dummy --path godot --import`. Import again after adding a picture or a `class_name`: until then Godot doesn't know it.
2. While you work, run what you touch: `bash godot/tools/gut.sh test_economy test_loot` for unit tests, `bash godot/tools/flows.sh --quiet <names>` for flows. With no names, `gut.sh` runs every test in about a minute.
3. A flow that times out on a busy laptop: run it alone before you believe it.
4. Merge `origin/main`. The line-by-line files (flows, areas, harness rows) merge by union, so a row both sides changed comes out twice: keep one. For the catalogues take both sides and rerun `i18n.py`.
5. Run `bash godot/tools/check.sh quick`: it reads your diff and runs what it could break. CI runs the rest.
6. Commit in the repository's style: `feat:`, `fix:`, `chore:`, `docs:`, `test:` or `ci:`, lower case, what changed and why.
7. Push your `tomklotz/<slug>` branch and report. The main session bundles branches, opens the pull request and releases. Never bump the version or run `release.py` yourself.

## Which page to open

- `saves.md`: adding a field, when the game saves, slots, testing a save.
- `verify.md`: checks, CI, the harness and its flags, flows, report fields, the look book.
- `ui.md`: any menu, the HUD, type, lists, input, sound.
- `hand.md`: before drawing or redrawing any picture.
- `art.md`: icons, houses, rooms, props, people, beasts, faces, walks, the camera.
- `land.md`: the ground, roads, woods, water, weather, light, shadows, particles, shaders.
- `world.md`: maps, doors, foes and their brains, great foes, balance, loot, shops, quests, night, weather, dungeons, the village's growth, the Post.
- `town.md`: the village's map, its yards and square, the castle and its rooms, gear kept at home.
- `realm.md`: the crown, its court, guard and works, the camps, the places that join, the country.
- `skills.md`: the hero's skills, their paths, how they look, how they are balanced.
- `pets.md`: the hero's animals, their growth and tricks, Hortense's shop, the dragon's egg.
- `story.md`: scenes, letters, the two story nights, the regions' chapters.
- `tales.md`: the villagers' tales, their beats, where they show, how one is written.
- `rise.md`: thanks, names and their powers, any order, what people need, money without fighting.
- `deeds.md`: kind or hard, the jar.
- `chapters.md`: the main quest's set pieces: the Warden, the garrison, the climb, the sledge, the four gifts, the keepsakes.
- `year.md`: the four seasons, on what is drawn, what grows and what is held.
- `sea.md`: the sea, the boat, an isle.
- `homes.md`: the forty-two homes one can walk into, their rooms and who is in them.
- `perf.md`: what a frame, a door, a save and a boot may cost, and how to measure it.
- `release.md`: cutting a release, French house style, the changelog.
- `playtest.md`: playing the web build unseen with `tools/play.py`.
