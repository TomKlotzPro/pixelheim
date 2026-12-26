---
name: pixelheim-godot
description: Pixelheim, a Godot 4.7 game (godot/) - the rules every change needs (authorship, paid art, quiet runs, saves, how to verify and finish), how a feature plugs in, and topic pages read on demand (saves, verify, UI, art, world, story, perf, release). Use whenever editing anything under godot/ or scripts/fetch-private-art.sh, cutting a release, or verifying Godot work.
---

# Pixelheim in Godot

Pixelheim is a Godot 4.7 game (`godot/`), live at the GitHub Pages root and as a desktop app. It began as a React/Pixi web game, removed in v0.75; its code is only in git history, and nothing talks to it, exports from it or checks against it.

**This page holds what every change needs. The topic pages beside it (`.claude/skills/pixelheim-godot/<topic>.md`) hold the rest: read the ones your change touches before you edit.** If the skill you loaded disagrees with your worktree's copy, the worktree's wins (`check.sh quick` warns when the main checkout's is stale). When a page and the code disagree, the code wins: fix the page in your PR.

## Rules every change needs

- **Tom is the sole author**: no `Co-Authored-By` trailer and no "Generated with" footer, in commits or PR descriptions.
- **Never commit paid art**: Shade's Medieval Age pack and his paid icon packs live only in the private `TomKlotzPro/pixelheim-assets` repo, installed git-ignored into `godot/assets/puny/medieval/` and `godot/assets/puny/shade/` by `scripts/fetch-private-art.sh`, as are Leohpaz's sounds and music (`godot/assets/audio/paid/`, PIX-411, PIX-416). No PNG, WAV, sample map or anything cut from them goes in git (`godot/tools/paid_art.sh`, which `check.sh` and `flows.sh` run first, fails on any staged or tracked). **The game requires the paid packs (PIX-558)**: every build players get has them, so there is no fallback, no `available()` branch and no second answer in a flow; without them the game stops at boot and names the script (`PaidArt`). A worktree without them gets them linked from the main checkout by `paid_art.sh`. A brief asks for Shade's pieces first, paid ones included, never "the same with or without the pack". See `art.md` and `ui.md`'s Sound.
- **Quiet runs**: everything headless with `--audio-driver Dummy` (`check.sh` and `flows.sh --quiet` do it); a window only when the thing measured needs one (`perf.md`), and screenshots rare. **Never pass `--slot`**: it writes real saves. Use fixture slots (`--slots`, `--load`).
- **Saves**: everything that persists lives in `GameState` and changes through its methods. A field with an empty default for every save needs no version change; anything else bumps `SaveCodec.VERSION` with **no migration until the beta** (old heroes may stop loading: say so in the release note). See `saves.md`.
- **Data and rules**: maps and tables in `godot/assets/` are the source, edited where they live; rules are pure static classes tested by GUT; a new rule for the data goes in a test. See `world.md`.
- **Code**: typed GDScript, tabs, `##` doc comments that explain *why*. A script's first `##` paragraph starts with one sentence saying what it is: that sentence is its line in godot/README.md's Layout (`python3 godot/tools/layout.py`). Pure modules get `class_name`, and so do the scripts passed around (`World`, `Player`, `Npc`, every screen: PIX-499); the autoload script (`scripts/state/game_state.gd`, autoload `GameState`) must not. A reference to the world, the hero or a screen says its type (`var world: World`, never `Node`), and new code adds no unsafe-access warning (`unsafe_property_access`, `unsafe_method_access`, `unsafe_call_argument` and `untyped_declaration` are on as warnings in project.godot). A test's stand-in for the world or the hero extends `res://test/bare_world.gd` / `res://test/bare_hero.gd`. Nodes are built in code (`scenes/main.tscn` is the only scene). Signals up, calls down.
- **Time and dice**: time anything in play by `GameClock`, never `Time.get_ticks_msec()`; **what a fight waits on (a cooldown, a window, a foe's turn) reads `GameClock.played()` and starts its timers with `create_timer(s, false)`**, both held while a screen holds the world (PIX-694: the pack opened mid-fight readied the roll; `test_game_clock` refuses a new one that runs on); draw from the global `randf()`/`randi()` or a seeded `RandomNumberGenerator`. Flows are stepped and must give the same report every run (`verify.md`).
- **Screens and keys**: every menu, page and conversation extends `Screen`; take keys in `_unhandled_input`/`_command`, never by polling `Input` for a key a screen can take; the look is `UiStyle`'s alone (Alegreya for words at `TEXT`/`BIG` only and title cards at `TITLE`/`TITLE_SMALL`, pixel type for the PIXELHEIM logo and the keycaps; the words floating over the world are Alegreya Bold at `WorldFx.FLOAT_PX`). See `ui.md`.
- **Tweens** are bound to the node they animate (`node.create_tween()`): a looping one left on a freed node freezes the web build.
- **What may outlive a node keeps it by id** (PIX-503): a door, a fall or a reload frees every foe without its dying. A lambda or a bound Callable that can run after that takes `get_instance_id()` and resolves it with `instance_from_id()`: a freed capture is an engine error at every call, a freed node bound to a typed parameter stops the call before its body, and a freed node's own lambda can't even be asked `is_valid()`.
- **The desktop canvas is linear light**: a shader doing colour maths over the world includes `shaders/linear.gdshaderinc` (`art.md`).
- **No backward compatibility until the beta**: legacy paths can go; don't add migrations.
- macOS has no `timeout`; don't wrap commands in it.
- **General game-making skills** (game-feel, game-ai, hud-system, rpg… in `.claude/skills/`, and the godot-* ones installed globally) are background: where one disagrees with this skill or its topic pages (tests are GUT and flows, perf budgets, art, how to verify), this skill wins.

## How a feature plugs in

**A feature lives in one folder (PIX-361)**: `godot/scripts/features/<name>/`, with its flows in `godot/tools/flows.d/<name>.txt`. `features/lamps/` is the worked example. `Features.all()` finds the folder, so no shared file changes:

- `feature.gd`: `extends Feature`, its `## areas:` line right under that, then only what it needs: `flags_after()` (the flag its flags follow in `--help`; "" puts them at the end), `before_first_map(flags)` (its presets, run after the core's), `layers()` (its `MapLayer`s by name, planned and drawn after the core's, set for the hour after them and the night's glows, so one may keep a glow dark: PIX-362), one `field_<name>(report: HarnessReport) -> String` per report field, in its rows' order, and one `step_<step>(h: Harness)` per flag of its own that is a step (`| step | order` on its row; `h` is the harness, `h.world` the `World`; `features/lantern_night/`'s `step_lantern`).
- Hooks the core calls for every feature, in the features' order, after its own (PIX-369): `every_second(world: World)` (world.gd's once-a-second watch: Lantern Night's festival and pass), `prompt_at(world, cell)` (the rect E's prompt stands over, or null: `_prompt_target`, once the core has nothing there) and `interact(world, cell) -> bool` (E: after the core's things on a cell, its signposts and gates, before the folk beside the hero, as the lookout's spyglass always took E over a villager by). `features/lookout/` uses the last two. `act_began(world, foe)`: a named foe has roared at half its health (`EliteBrain._check_act`; the mine carts' roof).
- A prop of its own stands with `MapLayer.stand_on(view, sprite, cell, at)` and blocks its cell with `MapLayer.block(view, cell)`, as the core's dressing does.
- Beside it, only the files it needs, each in the core's format: `harness_flags.txt` (`flag | takes | does`), `harness_report.txt` (`field | says`, joined to the core's after the head, by name) and `lookbook_shots.jsonl` (after the core's shots in their area). `scripts/*.txt`/`*.jsonl` are already in the export filters (`test_export.py`).
- `tools/flows.d/<name>.txt`: its flows, written as `tools/flows.txt` says.
- `test_registries` refuses a name the core or another feature already has; run `layout.py` for the new script.
- Rules, save, strings and docs stay where they are (below); wiring beyond the hooks still goes in the core.

A feature without a folder of its own touches, besides its own files:

1. **Rules**: a pure class in `scripts/state/<name>.gd` and `test/unit/test_<name>.gd`; data in `assets/data/*.json` with a test keeping it whole.
2. **Save**: a field in its state section and `SaveCodec.to_file`/`from_file` only if it can't be worked out from what's saved (`saves.md`).
3. **Drawing**: a layer under `scripts/map_layers/` (`MapLayer`: `plan`, `build`, `set_night`; PIX-359) whose units `MapView` calls where its kind stands in `planning`/`building`, its pieces in its own `*_art.gd`; its blockers in `MapData.covered` (`art.md`, `world.md`).
4. **Wiring**: `world.gd` or the `world_*.gd` piece it belongs to (E in `world_interaction.gd`, foes in `world_foes.gd`, the story in `world_stage.gd`).
5. **Harness flag**: a line in `scripts/harness_flags.txt` (`flag | takes | does`), read through `HarnessFlags.given()`: a preset before the first map in `HarnessBoot.before_first_map` (`harness_boot.gd`), or a step: `| step | order` on its line and its `step_<step>()` in `scripts/harness_steps/<area>.gd` (PIX-357).
6. **Report field**: a line in its subject's table, `scripts/harness_fields/<subject>.txt` (hero, foes, map, dungeon, hud, screens, story, night, village, post, run), and its `field_<name>()` in the script beside it, in place by name.
7. **Flow**: lines in its subject's file, `godot/tools/flows.d/<subject>.txt` (town, combat, hud, screens, saves...; a feature's in its own), under a comment, ending on their tags. `tools/flows.txt` says how one is written.
8. **Look book shot**: a line in `scripts/lookbook_shots.jsonl`, by name, with its area.
9. **Areas**: an `## areas: …` line right under the new script's `class_name`/`extends` (PIX-353; other files: a line in `godot/tools/areas.txt`), so `quick` picks its flows; `test_areas.py` checks it.
10. **Strings**: `python3 godot/tools/i18n.py`, then their French in `godot/locale/fr.po`.
11. **Docs**: the root README's feature list when a player sees it; `python3 godot/tools/layout.py` for a new script; this skill's topic page when a rule changed.
12. **Release note**: the main session's (`release.md`).

Steps 3 and 5-8 can go in the feature's folder instead (above). In the shared registries, add your rows beside their kind, never edit another's (`verify.md`).

## How to verify

`godot/tools/check.sh quick` before every PR (under a minute, headless: the checks, GUT, the boots and the flows the diff could break; `--plan` shows what it would run). CI runs the rest on the PR: GUT, the export, every map booted, every flow headless in three shares and windowed in seven, the look book. A flow that timed out under load: run it alone (`godot/tools/flows.sh --quiet <name>`) before believing it. Details in `verify.md`.

## How to finish

1. `godot --headless --audio-driver Dummy --path godot --import`, then `bash godot/tools/check.sh quick`.
2. Merge `origin/main`. In a conflict: the flows' files, `areas.txt` and the harness's and look book's line files merge by union (a row both sides changed comes out twice: keep one); the catalogue: take both sides, rerun `i18n.py`; godot/README.md's Layout: rerun `layout.py`.
3. Commit on a `tomklotz/pix-NNN-<slug>` branch in the repo's style: `feat:`, `fix:`, `chore:`, `docs:`, `test:` or `ci:`, a lower-case summary, `(PIX-NNN)`, then ` - ` and what changed and why.
4. Push, open a PR against `main` (what changed, why, what was tested), and watch CI to green.
5. Never bump the version or run `release.py` in a feature branch: the main session cuts releases and merges.

## Topics

- `saves.md`: GameState's sections, the v5 format, codes, slots and backups, the quill, the Saves screen, fixture slots, where a save wakes.
- `verify.md`: check.sh and its areas, CI's jobs, the harness and its flags, flows, report fields, look book shots, strings, determinism.
- `ui.md`: Screen (and the HUD put aside), UiStyle, type, lists that fit, the HUD and marks, TextBudget, the loading screen, input, sound.
- `hand.md`: how anything in the world is drawn (the look, the scale, the paintbox, grown-up first): before drawing or redrawing a picture.
- `art.md`: paid art and icons, houses, rooms, props, settlements, dungeon looks, characters and walks, the ground, linear light, shaders, fire, collision, the camera.
- `world.md`: data and its tests, world.gd's pieces, the Reach's plane and streaming, scene changes, gates, dungeon floors and ways out, the Kings' Vault, the Post, routes, lamps, hubs and the post house.
- `story.md`: cutscenes, the Night of Ash, the letters, the Night of Bells, Coming Home, settlers home, the regions' chapters, foes that stand down, pacing.
- `perf.md`: frame, map entry, save, boot, GUT and CI numbers, and which tools need a window.
- `release.md`: `release.py`, French house style, the changelog.
- `playtest.md`: `tools/play.py`, how an agent plays the real web build unseen, one command at a time: setup, commands, keys, what `look` says, safety.
