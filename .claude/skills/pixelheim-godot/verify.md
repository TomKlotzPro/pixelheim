# Verify: which check to run, and what a red one means

Read before running anything, before adding a test, a flow, a harness flag or a report field, and when CI is red.

Several agents share this laptop. Run what your change touches while you work, `check.sh quick` once before you push, and leave the rest to CI.

## Which check for which change

| You changed | Run | Why this one |
|---|---|---|
| a rule, data, a screen | `gut.sh`, with its test files | seconds, and it says which line |
| what happens in play | `flows.sh --quiet <names>` | the real world, driven key by key |
| a map, or what draws maps | `flows.sh --boot town town-night <map>` | the unit tests never start the world |
| how something looks | `shot.sh`, by day and at night | nothing else judges a picture |
| words | `i18n.py`, then `said.py` | it names the flows and tests that still expect the old words |
| nothing, you merged main | `gut.sh test_everything_loads` | a function renamed on one side, called by its old name on the other |
| work every frame, a shader, a light | `perf.md` | |
| what only a browser does | `playtest.md` | sound, stutter, saves in the page |

## The commands

```sh
godot --headless --audio-driver Dummy --path godot --import   # after new files, before anything below
godot/tools/gut.sh test_economy test_quests        # some unit tests; no name: all, in about a minute
godot/tools/flows.sh --quiet journal-new fight     # some flows; --list | grep finds them
godot/tools/flows.sh --boot town town-night        # maps stood up, by day and at night
godot/tools/check.sh quick                         # what the branch's diff could break; --plan only says
godot --headless --audio-driver Dummy --path godot -- --help         # every harness flag
godot --headless --audio-driver Dummy --path godot -- --screenshot --map town fight kill   # one run, its report printed
godot/tools/shot.sh --lang fr --map town night --shot /tmp/town.png  # a picture
```

- **Leave the others some room**: `J=3` before `gut.sh`, `-j 3` after `flows.sh`.
- **Trust `gut.sh`, not a bare GUT**: GUT skips a file that doesn't parse and still exits 0. `gut.sh` fails on it.
- **A picture goes through `shot.sh` alone** (or `shots.py`, many at once). On a Mac it has no window at all and no sound (`windowless.py`: the game run as the editor holds one). Any other windowed run comes up over the person's work, and a hook refuses it.
- **Where the output is kept**: `godot/flows/gut/<n>.txt` for the unit tests, `godot/flows/runs/<name>/` for a flow, `godot/flows/boot/<name>/` for a boot, `godot/flows/check/` for each step of `check.sh`.
- **After setting anything down on a map**: `python3 tools/footing.py OUT <map>` says what it stands on, hides or crowds (every scene: eight minutes). `test_footing` refuses two things on one ground, and a chest, slate or notice more than half hidden. A piece that finds no room (`Hamlet.fits`) is left out without a word: look for it in the picture.
- `check.sh full` is all that CI runs without a window. It is for the day CI is down.

## How `quick` picks its flows

Each flow ends on the areas it walks through, each script names those it touches, and `quick` runs the flows they share.

- **A new script carries an `## areas:` line** right under its `class_name` or `extends`. Any other file has its line in `tools/areas.txt`. `test_areas.py` holds both.
- **A file with no area runs every flow.** When `quick` plans hundreds, look there first.
- `CHECK_FILES="godot/scripts/enemy.gd" check.sh quick --plan` says what a change to a file would run.

## What a harness run is

`--screenshot` starts the game on a throwaway hero, sets it up from the flags, plays the steps, prints one report line and quits. It is not a player's game:

- **Off unless asked for**: the fade of a door and the map drawn behind it (`fades`, `ahead`), the first-time hints (`hints`), chapter cards (`chapter`), a named foe's entrance (`meeting`), shadows (`shadows`), the Night of Ash (`--prologue`).
- **The hero can't be hurt in `fight`** without `hurt`. The village is the Hamlet by day, unless `--town-tier`, `night` or `--hour` says otherwise. Rain: the word `storm`, or `--day 1 --hour 15:00`. A share's gift shows the morning after: put another pebble after it.
- **Steps run by the order number in the flags' table**, not in the order you typed them.
- **After a talk, E does nothing for a moment.** `--keys e,wait,e` waits it out.
- **It reads this machine's settings** (language, text size, reduced motion) and never writes them. A run judged on its words says `--lang en`. `FLOWS_EXTRA="--lang fr"` plays any flow in French.
- A save to start from is a fixture: `--slots` or `--load` (`saves.md`).
- **Flags without `--screenshot` are refused** (`HarnessFlags.astray`): that opened the real game on the player's own saves, and wrote over one. To try a real launch, give it a home of its own: `HOME=<a scratch folder> godot …`.

## Adding a flow

1. Try the run by hand and read its report line.
2. Add one line beside its kind to its subject's file in `tools/flows.d/` (`town.txt`, `combat.txt`, `hud.txt`), or to the feature's own there: `name | harness arguments | expected | tags`, under a comment that says what it walks through.
3. Expect only the fields the flow is about, as `field=pattern`. The pattern is a regular expression for the whole value, so `map=town` is not `town_shop`. `card=` alone expects no card.
4. Run it alone, then with its neighbours. If it only sets a scene up and looks, it will share a Godot with nine others.
5. Break what it guards, and see it fail.

Don't edit `flows.sh` while it runs: bash reads it as it goes.

## Adding a flag, a report field, a shot

Each is one line in a table and one function. In a feature's folder the files have the same names and the function goes in `feature.gd`.

| What | The line | The function |
|---|---|---|
| a flag that sets the scene | `scripts/harness_flags.txt` | read in `HarnessBoot.before_first_map` |
| a flag that is a step | the same, with its step and order | `step_<step>()` in `scripts/harness_steps/` |
| a report field | its subject's table in `scripts/harness_fields/` (`hero.txt`, `hud.txt`), by name | `field_<name>()` in the script beside it, in the same place |
| a look book shot | `scripts/lookbook_shots.jsonl` | none |

- Read a flag through `HarnessFlags.given()`. `test_harness_flags`, `test_harness_report` and `test_registries` name what is missing or there twice.
- **These files merge by union, and the flows' and the areas' with them**: two branches that add at one place both keep their line. A line both changed comes out twice: keep one.

## Adding a unit test

- **It passes alone, and after any other.** Put back every static, setting and pause you change, and what you change in `GameState`. `test/hooks/pre_run.gd` sets English and the keys for every file.
- **Never wait real seconds.** Step the clock, or call the function a tick calls.
- A stand-in for the world or the hero extends `test/bare_world.gd` or `test/bare_hero.gd`. A save is a file in `test/fixtures`.
- **For a fault found by eye, test its whole kind**: every villager in plain sight, every road walkable. Such a test finds more than the one that was reported.

## The same run, every time

A flow gives the same report on any machine, alone or in a crowd, in a window or not. When it doesn't, the game has a bug.

- Nothing the game decides may read what was drawn, nor the machine's time. The rule for clocks and dice is in `SKILL.md`.
- `--tale id:beat` records no answer: write `id:beat=answer` where what follows asks for one.
- `i18n.py --help` runs for real and rewrites the locale.
- `play.py` takes harness flags as one word: `"--flags=--town-tier 2 --day 3"`.
- **Somebody who presses everything**: `python3 -B tools/monkey.py OUT [start or save] --seeds 9 --seconds 60 --fps 8` plays at random from 76 starts and sums what broke by cause, each with the line that plays it again. It sees no looks, sound nor feel.
- Work cut over frames is counted in units in a harness run, never timed (`Slicer.counted`).
- **Look-only flows run ten to a Godot.** A new static that holds a run's state has to be put back in `HarnessBoot._reboot`. A flow that fails only among others: run them with `FLOWS_BATCH=1` and compare.
- **A run that leaks at quit fails.** A node that is made goes in the tree or is freed: decide to draw nothing before `Sprite2D.new()`, not after.
- **A flow never gets a second try.** Find what differs.

## Green here, broken on the web

- A debug run complains and goes on where a release build stops, the page saying « function signature mismatch ». A freed node bound to a typed loop does it: `for node: Node in kept`. Loop untyped, and ask `is_instance_valid`.
- A file the scripts read as text (`.txt`, `.jsonl`) reaches an export only through the presets' `include_filter`. `test_export.py` holds them.

## Reading a red run

**Here.**

- Read `output.txt` in the flow's folder, its last lines first. An `ERROR` in it is a real one.
- `python3 godot/tools/flows.py match "<expected>" "<report line>"` says which field is wrong.
- A flow stopped by its watchdog (60 s) on a busy laptop proves nothing: run it alone.

**On a pull request.**

1. `godot` red says nothing by itself. It only gathers `checks` and the `headless` shares: open the red one of those.
2. `gh run view <run> --log-failed`, and look for `FAIL`, `SCRIPT ERROR`, `Parse Error`, `SHADER ERROR`.
3. `gh run download <run> -n flows-output-<share>` brings each run's output, `flows-output-boot` the boots'.
4. The flow passes here? Run it many times on CI's machines: `gh workflow run flakes.yml --ref <branch> -f flows="<name>"`.
5. A share stopped by its time limit: the `still running` lines name the flow that hung. The limits are there to stop a hang, no flow is judged on speed but the `cpu-` ones (`perf.md`).

**At night**, on main: `Steady flows` runs every flow over and over under load, `Tests alone` the unit tests all in one Godot, then each file by itself. Red there means a flow that isn't steady, or a test that leans on another.

## CI's jobs

- `checks`: the tools' own tests, the release and the words, the import, the unit tests, the web export, every map booted.
- `headless`: every flow, in shares.
- `windowed`: the flows that only look, the two that measure motion, and the look book, drawn by a software renderer. `pictures` links them all in a comment on the pull request: look at them.
- `desktop`: the Mac and Windows apps, exported.
- `godot`: the name main requires. Keep its name and its `if: always()`: a skipped job passes a required check.

To add a share, add its number to the matrix in `.github/workflows/godot.yml` (a windowed one's total is in its command too), and one to `CHECKS` in `.claude/mods/pixelheim/hooks/register.js`.

GitHub runs twenty of the account's jobs at once. One pull request takes nearly all of them, so a second one waits.
