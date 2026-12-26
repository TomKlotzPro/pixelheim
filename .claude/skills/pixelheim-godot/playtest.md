# Playtest: driving the real game with `play.py`

Read before playing the game from a shell, and before changing `tools/play.py` or `scripts/play_bridge.gd`. What a finding is, and how to report one, is the `pixelheim-playtest` skill's.

`play.py` is a pair of hands on the web build, in a headless Chrome: nothing shows, nothing sounds. Each session has a browser profile of its own that `stop` deletes, so no real save is ever near.

## Set-up, once per worktree

```sh
bash godot/tools/paid_art.sh                              # the bought icons and sounds, linked in, never committed
godot --headless --audio-driver Dummy --path godot --import
mkdir -p godot/export/web                                 # the export won't make it
godot --headless --path godot --export-release Web export/web/index.html
godot --headless --audio-driver Dummy --path godot -s tools/audio_packs.gd   # or the page plays without the bought sounds
python3 -m venv /tmp/pw && /tmp/pw/bin/pip install playwright==1.56.0
```

- Run `play.py` with that Python. It drives the Chrome already installed.
- **Export again after every change to the game.** The page plays the last export, not your scripts.
- The export and the pictures show bought art: neither is ever committed.

## The commands

```sh
play.py start --dir /tmp/play                      # a new player, from the title
play.py start --role mage --level 10 --map overworld --at 93,33 --flags "night fight --foe orc"
play.py keys "right:1.2, e, up+left:0.5, wait:2"   # held 1.2 s, tapped, two together, nothing for 2 s
play.py point "click 640,360; wheel 900,400 300; wait .4"   # the mouse
play.py look                                       # a picture, and what the game knows, as JSON
play.py stop
```

- **Always `stop`**, after a failure too. A session left alone closes itself after 30 minutes. A `start` that fails says why in the folder's `daemon.log`.
- **Two sessions: each its own `--port`**, on every command. Two that start at once find the same free one.
- **A start with no preset is a new player**: the title, the hero's creation, the Night of Ash. Any of `--role`, `--level`, `--map`, `--at` or `--flags` starts a harness hero instead, in the Hamlet by day.
- `--flags` takes any harness flag (`verify.md`). With `fight` the foe stands whole and can hurt you. `kill` is refused: it swings by itself, through your keys.
- `--lang fr` for the game in French. `--export <folder>` plays another build, main's beside yours. `--kbps N` slows the downloads, so the sounds land mid-play.

## Turn by turn

- **The game runs only during a command.** Between two nothing moves, not even the clock: think as long as you like.
- **Seconds are the game's.** `right:1` walks one second, however slowly Chrome draws it.
- **A word is typed a letter at a time**: `R,o,b,i,n`. `Robin` is the name of no key: nothing is played, and `error` says so.
- **`keys` waits out a fade or a reload**, for 5 s of the game at most. If `fading` is still true, send `wait:1` before you trust the rest.
- **Time a fight by `played`.** `seconds` runs on behind an open screen.
- **`point` is the mouse**: `move`, `click`, `right`, `drag`, `wheel`, a `;` between two. After a start with `--touch` it is a finger too: `tap`, `hold`, `swipe`.
- **A phone** is `--view 844x390 --scale 3 --touch`. `point` counts in the page's pixels, so divide by the scale what you measure on the picture.

## What the answer says

`keys`, `point` and `look` all print the state. Picture and state are of one frame, so when they disagree the game is wrong, but for the quarter second a door takes to dissolve.

| Field | What it holds |
|---|---|
| `open` | the screens open, in the order they opened |
| `text` | the words of the one on top, cut near 2,000 characters. `[still typing]` ends a line not whole yet |
| `focus` | the words of each thing drawn as chosen: a lit tab first, then the row E would take |
| `hud`, `quest` | the words of the HUD, and the line after « Next » |
| `foes`, `npcs`, `doors` | who and what stands within 12 cells, with its cell |
| `foes[].mode` | what a foe is doing, or the blow it is drawing back for, by name (below) |
| `played`, `seconds` | time in play, and the game's own clock |
| `sound` | the track asked for, the file that plays, how many of the bought sounds have landed |

`look` adds:

- `shot`, the picture's path. Read it: words alone don't show a hero behind a roof.
- `errors`, the page's errors since the last look, each once with its count. An error the player never sees is still a bug.
- `webgl`, a count of headless Chrome's own complaints. They are not the game's.

`keys` and `point` add how their frames went:

- `frames`, how many they ran, and `worst`, the longest in ms.
- `long`, each frame over 20 ms, with what the browser did in it: shaders compiled, sounds decoded, pictures read back, saves written. `perf.md` says what each one means.

A foe's `mode`, as `PlayBridge.mode_of` names it:

- Out of a fight: `idle`, `alert`, `attention` (a bell was rung), `homeward`, `flee` (a goblin off with your gold, too).
- In one: `chase`, `bite` as a bite comes, `aim` as an archer draws, `guard` behind a raised guard, `cast` for a move without a name.
- A great foe's move, by its name in `combat.json`: `cleave`, `lunge`, `leap`, `firefan` and the like.
- A trick: a wolf's `crouch` and `dart`, a ghost's `shimmer` and `faded`, a skeleton's `pile`, a digger's `dig` and `under`, a yeti's `stamp` and `winded`, a wyvern's `lift` and `aloft`, a troll's `mend`, a gunner's `reload` and `volley`, an orc's `roar`. `away`, `landed`, `spent` and `loud` come after.

## It looks wrong, and isn't

- The skills and potions of the dock fade away in calm play, and come back with a fight (`HudSlots.rests`).
- Near an edge with no map past it, the camera stays inside and the hero stands off the middle.
- A preset's hero is not a new player: no hints, no chapter cards, no entrance for a named foe, unless `--flags` asks (`verify.md`).

## Changing the tool

- `play.py` holds the page's frames back until a command. `PlayBridge` plays the keys, waits until the frame is drawn, writes the state, and the page freezes again. Answer any earlier and picture and state disagree.
- Its keys come from the keyboard's own device: a text field's Backspace listens to no other.
- **Never close through Playwright** (`context.close()`): it waits for Chrome's helpers and hung `stop` for half a minute. Chrome is closed by its process, then its profile deleted.
- A new field goes in `PlayBridge.state`, and in the table above. `test_play_bridge.gd` and `tools/test_play.py` hold the rest.
