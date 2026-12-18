---
name: pixelheim-playtest
description: Playtest Pixelheim as a player - the rules of a playtest (what a finding is, the proof it needs, how bad it is, what to ignore), the five players' briefs, how triage confirms and files findings, and the lessons kept from each run. Use when an agent plays the game through godot/tools/play.py, runs the pixelheim-playtest workflow, or triages its findings.
---

# Playtesting Pixelheim

Agents play the real game, the way a player does, and report what a player would hit: bugs, confusion and things that feel off. Pixelheim's scripted flows (`godot/tools/flows.txt`) already check what we know to look for. A playtest looks for what we don't know yet.

The game runs as the web build in a headless Chrome, driven by `godot/tools/play.py` (PIX-423). Its commands and options are in `.claude/skills/pixelheim-godot/playtest.md`. This page holds the rules of a playtest; the pages beside it hold the rest:

- `players/<id>.md`: each player's goal, where they start, their route and their checklist (`newcomer`, `fighter`, `explorer`, `french`, `menus`).
- `triage.md`: how the findings are merged, reproduced and filed in Linear.
- `lessons.md`: what each run taught, and the rule it changed. **Read it before you play**: its rules overrule this page where they disagree. Older runs are in lessons-archive.md: history, every rule in them folded in. Read it only to trace where a rule came from.

All five players run on Fable: fighter, french and menus since 2026-11-13, the newcomer and the explorer since 2026-11-23, after the newcomer's comparison. The orchestrator and the triage run on Opus: they set these rules, confirm every finding before it reaches Linear, and change the rules after each run. A run needs its model to itself: with a ticket workflow or a `claude -p` on the same model and account, the players hit the usage limit and stop, and a player that dies early leaves its pictures unread (2026-12-01). If the model is short, run fewer players. Opus is the stand-in when Fable is out (`model: "opus"`): on 2026-12-01 it played the newcomer, the explorer and the French reader, and 19 of its 33 findings held, 10 of 11 for the French reader. On 2026-12-02 Opus played all five: 23 of its 36 findings held and all 5 replays were confirmed, but it sent fewer findings than Fable (62 on 2026-11-27), and the menu tester fit least. Neither run was a controlled comparison, so Fable stays the default.

**A focus run** (`args.focus`) points the players at one change. The orchestrator writes the focus from the code as built. It checks every claim against the code and the config, not just one (for foes, combat.json's `tricks.about`). That covers what blocks and what doesn't, the exact moment a change shows ("from the dawn scene", never "the next day"), each trick's rest and when a screen shows it, and any list of exceptions, taken from the code's callers rather than the notes (the pixel face: `UiStyle.pixel_font`). Each point names a place to see it (map and cell, or a preset) and the setting it needs, if any. Each fight preset puts the hero within five levels of its foe: a foe six or more levels below the hero runs (combat.json `packs.fleeLevels` 6, an elite counting `fleeEliteLevels` 2 more), until it is cornered or struck as it runs: then it turns at bay (enemy.gd `at_bay`, PIX-251; how long it fights is under Don't report). A focus line about fleeing names this exception. Each `--at` is open on the map as drawn, its props included (carts, camp pieces), not only its tiles. Each float or effect it names says how to make it show (« esquivé »: a blow landing during the roll, so roll into the foe or against a wall; "Interrupted!": a stun taking hold during a foe's tell). A pair of looks at a motion starts once the camera has settled. For a subtle effect it says how to see it, or leaves it to Tom. It never asks for a fault to be judged in a crop: a crop shows whether a subtle effect is there, for a verdict, and a fault only a crop shows is Tom's. A look at the wind is spread across a gust, four looks 3 s apart (a gust rolls by about every 11 s, wind.gdshaderinc:20), or left to Tom. A point that changes one of two look-alike things names the one that stays (Begin's cap in capitals, the footer's « Entrée » as it was; a place's name card, not the chapter card), and a correction goes into every player's line that carries the point. Words a screen shows are read from the line that draws them (hero creation's bars: `Skills.resource_label`, so MP or EN, not Mana or Energy). It gives the cells to stand on, not hold times: a flow's `--walk` counts cells, a play.py hold counts time. A point that says when something opens traces its flag to every line that sets it, not only to the line that reads it (Odile opens after `relics_taken`, and Maren's tin gives the relics quest with the letters: questing.gd:245-247). A naming rule (file names, ids) is checked against every entry of the data it covers, and its exceptions are named (paid_music.json's `about`: a slot with only `tracks` plays the same file in both soundtracks). A preset for a quest state flags every quest that state needs first (`--delivered` for the giver's earlier quests: a giver's first quest not done decides, quests.gd:101), so that play can reach the state. A motion finer than a look's grain is Tom's, unless the focus gives its speed from the code and spaces the looks so that it moves 3 art pixels or more: puddle dashes drift 0.8 art px a second (puddles.gdshader:54), and a shove on a chasing foe adds to the foe's own walk (enemy.gd:413-414). A focus that follows a foe home says where its home is: a `fight` foe's home is the cell it was put on, beside the hero (harness_steps/combat.gd:103, :120; world_foes.gd:116), so its `homeward` walks it back to the hero. A check against a threshold names a preset that crosses it (the shake for a blow taken, 15% of max HP: a level 5 mage against the Seam Warden, `players/fighter.md`). An id a preset needs is named in every line that uses it, with an `--at` facing the teller for `--talk-to`. A line the focus quotes says where it shows: a talk, a question plate or the wake message. A number or bar the focus points at says what goes into it (the weight counts what is carried, not what is worn: inventory_state.gd:315-316). A marked move says when its blow lands (as the mark ends) and on what (the whole mark, not where the body lands). Each `--deed` id is traced to its teller's `deedLines` in npcs.json, and a list of ids names the teller of each (Bram has no outfit line; the dog and Nell tell sheep_loose). A walk across a map gives an open path's turns, from a flow or walked, not only its ends. A preset whose keys open a screen with E ends in `wait:0.5`, so the next E isn't hushed (screen.gd SETTLE). A point a flow covers gives that flow's preset, and every flow's for a point with several (flows.d). A screen a preset leads to is checked for the hero that preset builds, not a played one: the map has a page only for the maps the hero has found (atlas.gd:83-91), so a town preset that goes on to M adds `charted` (harness_steps/travel.gd:81-84). A field preset by a camp starts the hero more than 5 cells from its foes, or says the fight is on at hand-over: play runs while the maps beside are stitched (3.6 s at overworld 80,42), past the 1.5 s grace. A start cell is checked against the camps within 5 cells at the hero's level, as well as its tiles and props. A blink is named as a blink, with its rate, and one faster than a look's grain is Tom's (the golem's pile: brighter on every other beat, 8 to 20 beats a second, trick_brain.gd:542). A map that a quest opens carries that quest in every preset on it (`--hunted hollow_king` on every `vault_deep_*` preset, or the stair up lands on vault_5 with no stair there). A preset for an owner's line lays one wish: with `--wish a,b,c` only the last is the latest deed (town_wishes/feature.gd:26-33). It reads Linear's open Pixelheim issues on each point's ground (In Progress and Backlog too), and writes into the line what an open one covers, with its id, so no player sends it (2026-12-17: PIX-661 had the west wood's lime squares, and PIX-658 the grudge's plain Lair mark). Each point goes to the one or two players whose page it fits; their other looks stay on their routes. Questions of taste (fair, fun, too long) are asked as summary verdicts, not findings. The workflow's Focus step checks the focus against the code before the players get it.

## Safety, always

- **Play only through `play.py`.** Never run godot with a window, `godot/tools/shot.sh`, `flows.sh` without `--quiet`, `lookbook.sh`, or any harness `--slot` (it writes Tom's real saves).
- **Stop your session when you are done, even when something failed** (`play.py stop`), so no Chrome or server is left behind.
- **Screenshots show paid art.** They stay in your run folder and go to Linear only. Never `git add` them, never commit anything, never edit a file in the repo.
- **Never `open` a file on Tom's screen.** Name the absolute path in your report instead.
- **Don't read the game's code while you play.** Judge what you see, as a player would. Triage may read code to point a ticket at the right place.

## How to play

Each turn is one command: `look`, then think, then `keys`. The game runs only during a command, so take the time you need between them. Pass `--port` (your session's) to every command; your brief gives it, and the python to run play.py with.

```
<python> godot/tools/play.py start --port N --dir <your folder> [your brief's start options]
<python> godot/tools/play.py keys --port N "right:1.2, e, esc"
<python> godot/tools/play.py look --port N
<python> godot/tools/play.py stop --port N
```

- **`keys`**: keys separated by commas. A key alone is tapped; `right:1.2` holds it 1.2 s of game time; `up+left:0.5` holds both; `wait:2` presses nothing for 2 s. A one-letter key also types its letter (`R,o,b,i,n` types a name; `Robin` in one piece is no key and types nothing), and `backspace` deletes one. `keys` prints the state after its last key, but no picture.
- **`look`**: a screenshot (read it with the Read tool) and the state: `map`, `cell`, `hp`/`maxHp`, `mana`/`maxMana`, `level`, `gold`, `hour`, `night`, `paused`, `ailments` (the hero's: `poison`, `burn`, `stun`), `open` (the screens open), `text` (the words on the top screen, cut near 2000 characters with a line saying how many more; a caption still typing out ends in `[still typing]`), `focus` (the words of each chosen thing, one list apiece: in the pack and at a counter the lit tab, then the chosen row, the one E would take), `hud` (the HUD's words: messages, hints, a door's nameplate), `quest` (the "Next" line), `foes` (within 12 cells, with their hp, cell, `ailments` and `mode`: `chase`, `flee`... or the wind-up it is in by name, as `bite`, `aim`, `cleave`, `crouch`, `dart`, `guard`, `shimmer`, `faded`, `pile`; the whole list is in `playtest.md`), `npcs` (the villagers within 12 cells: name and cell), `doors` (the ways in and out within 12 cells: cell and the map they lead to), `seconds` (the game's clock, which runs on under a menu), `played` (seconds in play only: time a fight or a tell by it), `fading` (true when a fade outlasted `keys`' wait), `errors` (console errors since the last look) and `webgl` (a count of the headless Chrome's own WebGL warnings).
- **`keys` waits out a fade or a reload** (a door, Enter on Begin, Quit to title, the Language row, a paste), up to 5 s of the game. No `wait` is needed after those keys. If the state says `fading: true`, the fade outlasted that: send `wait:1` before you trust the state.
- **`look`'s state is the frame its picture shows.** When the two disagree, it is the game's doing, not the tool's. One exception, until play.py counts it: right after a door, `fading` misses the door's dissolve (a quarter second). So a picture of the old place with no hero, while the state names the new map, is the dissolve's first frame. Send `wait:1` and look again before reporting it.
- **Reading a talk with E in a loop**: stop once `open` no longer lists the talk. The next E acts on whatever opened next, and a shop's counter opens on Buy. After a talk closes, E, Enter and J do nothing for 0.4 s, and a press inside that wait starts it again (screen.gd `SETTLE` and `hushed`, PIX-486). play.py's taps come about a tenth of a second apart, so `i, e, e` never acts: send `wait:0.5` before the first E, Enter or J after a talk, in a screen or in the world. The wait counts play time, not commands, and the game stands still between commands. So after a talk, `keys "i"` followed by four `keys "e"` calls never acts: each E starts the wait again (screen.gd:118-123). I opens the pack without a wait of its own; only an E that opens a screen starts one (world.gd:259-263). An E on Sela, on her price question or on a bed can start a night and its dream (world_interaction.gd:125-128, :229-242, :372-378). Read `open` after each such E: in the dream an E shows a typing caption whole or jumps to the next one (below).
- **A caption moves on by itself** once its hold runs out (2.4 to 8.2 s from the moment it starts typing). Read the opening by polling `wait:0.6` and reading `text` in `keys`' state, and look at the captions whose fit you judge. Press no E in the opening: an E on a caption still typing shows it whole, and any other E jumps at once to the next caption, skipping the scenes between (cutscene.gd `_until`); Esc skips the whole opening. A `wait:3` can carry a short caption past unread. A caption that clears while `text` still ends in `[still typing]` is cut: that is a bug (PIX-594). To judge how long captions stay, poll at 0.15 s. Judge a caption against its whole scene, not one still: a scene's camera pans and its lights come on with later captions (story.json `dream_courier`: from 18.5,12.5 to 19.5,7.5, the lamp lit with the second caption).
- **Spend your looks.** Your brief gives a budget, about 60 to 80 looks. The budget already allows for the account's usage: spend it. Stopping early is the orchestrator's call, not a player's. `start`'s first picture counts as a look when you read it. Read it, unless your next step is a `wait:1` for the camera to settle: then leave it unread and don't count it. Look after every move that could change something: a door, a fight, a menu, a line of text. Between looks, `keys`' own state is often enough to know you moved. Read the `cell` in `keys`' state before you look. If it didn't change, the look will show nothing new. Don't stop before your budget while your route or checklist has items left: few findings mean keep looking, not stop. In a run with a focus, once the focus is covered, spend the looks left on your page's route, its unreached items first. When one step holds you more than six looks, report it and go past it the way your brief says, instead of trying it again.
- **The state says where you are, the picture says how it looks.** Trust the state for map, cell, health and quest, and quote `text` and `hud` for on-screen words. Trust the screenshot for what a player sees. When the two disagree, that is a finding.
- **Walk with short holds** (0.2 to 0.5 s) near things, and longer ones to travel: `right:1` walks one second of the game. If two holds don't change `cell`, you are blocked: look at why before you push again. A hold under 0.15 s may move no cell, and a one-tick hold (`up:0.02`) never reaches the hero. The hero walks about six cells a second (player.gd `SPEED` 95 px; a cell is 16 px): from a cell's middle, 0.1 s crosses one cell line, and 0.2 s can cross two. Before E, check that `keys`' `cell` is the one beside the thing: a tap turns the hero at once (player.gd:273), so an E that does nothing usually means you stand a cell short. To get away from a foe, walk in one hold of 0.5 s or more, with no `wait`: shorter holds, with play.py's tenth of a second between taps, walk at about a chasing foe's pace (the hero 95 px a second, player.gd:12; a chaser 55, enemy.gd:20).
- **Keep a log as you go**: the `start` line and each `keys` you sent, in order. A finding's steps come from it, and triage replays them as they are.
- **Anything in `errors` is worth a look**: an error a player never sees can still be a bug. Report it with what you were doing when it came. The headless Chrome's WebGL warnings (`WebGL: INVALID_OPERATION` on `bindBuffer` or `bufferSubData`, often dozens in the burning village) are not in `errors` but counted in `webgl`: don't report those.

### The keys

The play.py name of each key is in brackets.

| Action | Keys |
|---|---|
| Move | W A S D (`w` `a` `s` `d`), or the arrows (`up` `down` `left` `right`) |
| Attack | J (`j`) or Space (`space`) |
| Dodge roll | Shift (`shift`) or L (`l`) |
| Talk, interact, confirm | E (`e`) or Enter (`enter`) |
| Skills | 1 to 6 (`1`..`6`) |
| Inventory | I (`i`) |
| World map | M (`m`) or Tab (`tab`) |
| Journal | Q (`q`) |
| Stats | C (`c`) |
| Skills screen | K (`k`) |
| Codex | B (`b`) |
| Pause menu, back | Esc (`esc`) |
| Drop, drop all | X, Z (`x`, `z`) |

In menus, W/S or the arrows choose, E or Enter confirms, and Esc goes back. A rebound key replaces the letter key; the arrows, Enter, Space and Tab always keep working.

A text field (the hero's name) types every one-letter key, `e`, `w` and `s` too: `backspace` takes a letter out, and `enter` confirms it. After the last opening caption, read `open` before you type: an E sent as a caption fades lands in the name field, and an E between two captions jumps to the next one. To talk to someone, face them first: tap the arrow toward them (`left:0.1`), then `e`.

**Facing.** E acts on the one cell the hero faces, never a diagonal: step level with the person or thing first. A wild patch (herbs, reeds) is picked by walking onto it, or since v0.424 by E facing it, under its E cap (PIX-592, gathering.gd:4). So is a side story's find on the ground since v0.430: the thing itself (a letter, a comb, a jar) under a glint (PIX-604, world_interaction.gd:94-99). A sword, axe, hammer, dagger or fist lands on the cell in front and its two front corners (combat.json `reach`: a 90° arc, widened by the foe's body), never two cells off. So one swing can strike two foes, and a foe on a front diagonal can be struck without a step. A swing lasts about 0.3 s, and a turn tapped inside it is lost. After a command that ends in `j`, send `wait:0.3` before a turn tap. Before calling a miss or a dead E, check the facing in the picture: the face shows when the hero faces down, and the swing's arc is drawn on the facing side.

### Where a session starts

- **No option**: a plain launch from the title, as a new player sees it. `--lang fr` sets the browser to French.
- **`--role`, `--level`, `--map`, `--at x,y`**: a throwaway hero of that role and level, standing there. It skips the title and the Night of Ash, and starts in the Hamlet by day.
- **`--flags "..."`**: more harness presets. play.py hands these words to the game as they are (it refuses only `kill`). The game knows the flags listed in `godot/scripts/harness_flags.txt` and in each feature's `godot/scripts/features/*/harness_flags.txt` (`handlantern` is in hand_lantern's). A flag it doesn't know is skipped, with a warning in `errors`. A wrong `--map`, `--foe` or `--talk-to` id still boots and costs a look (a wrong foe id comes out as a nameless Lv 1 foe): use the ids your page or playtest.md gives. A flag given twice counts the first time (harness_flags.gd:39-62). `--taken`, `--follow`, `--ready` and `--talk-to` take one id each; `--delivered`, `--seen` and `--hunted` take a list of ids, and `--settlers` a list of short names (`iva,wren`), with a comma between. `--talk-to` opens the talk wherever the hero stands (harness_steps/story.gd:212-219), so give an `--at` facing the teller. The villagers' ids (npcs.json): reach_odile, saltmere_ola, mines_brann, deep_bertil, greyhold_mabel, frost_gunnar, mire_pike, villager_bram, settler_iva, settler_wren.
  - `night`: the night;
  - `handlantern`: the Tin Lantern in the hero's hand, lit at night and underground;
  - `--town-tier 0`: the village in its ashes;
  - `fight --foe orc`: a foe beside the hero. play.py makes it a real fight: the foe can hurt you;
  - `--foe-distance 3`: the foe that far off;
  - `pack`: its pack with it.

  Never pass `kill`, `slay` or `--keys`: they play the fight or the keys for you.

## What a finding is

Every finding has a **kind**:

- **bug**: the game does something wrong. A freeze, a crash, an error in `look`'s errors. A number on screen that disagrees with the state. A hero stuck on nothing, or walking through a wall, a house or water. A sprite drawn over or under the wrong thing. A seam, gap, flicker or black band in the world. Text cut off or spilling out of its frame: a line cut with no …, mid-word or mid-sentence, is a bug, but a list row that ends in … while its whole words show elsewhere on the same screen gives way by design (`ui.md`). A key that doesn't do what its footer says. A quest step that never completes.
- **confusing**: a player wouldn't know what to do or what just happened. You spent more than three looks unsure where to go. A message that doesn't say what it means. A foe's tell that is missing altogether: a big attack, a guard, a fade or a rise that gives no warning before it costs you (no glow, band, circle, drawn bow, raised claws or shimmer). How strong or how long a tell is, is Tom's call: a player that moves in steps of a few tenths of a second can't time a human's reaction. A tell that moves or sounds (a shake, a flash, a shimmer, a rattle) needs two or three looks across it before you call it missing; one still can't show it.
- **polish**: it works, but it feels off. Text too long to read in a box, a moment that drags, a screen that looks unlike the others, a reward that goes unnoticed.

And a **severity**:

| | Means | Example |
|---|---|---|
| S1 | blocks play | a freeze, a crash, a hero stuck for good, lost progress |
| S2 | wrong, and a player on the main path will see it | wrong damage, a quest step that won't complete, a glitch in the village |
| S3 | wrong but minor, or off the main path | a seam in a far corner, a typo |
| S4 | a nit | one pixel off, a word that could be better |

When unsure between two, pick the lower one. Triage re-rates anyway.

## The proof a finding needs

A finding without proof is not reported.

- **A screenshot** that shows it (the path `look` gave). For something that moves, two or three in a row. Stand still first (`wait:1`), so the camera has settled. Right after a walk it is still easing, and two looks then differ by the camera, not by the thing. Cite only screenshots you have read.
- **The state** at that moment (the JSON `look` printed, or the part that matters).
- **The steps**: the `start` options and every `keys` from the start to the moment you saw it, from your log. Triage replays exactly these.
- **Judge at the picture's own size.** Enlarge a crop only to check what you already see there (an overlap, a seam). A thing seen only enlarged is not a finding, even when a focus asks for a crop: give it in the summary's verdicts. Before calling a layering fault on the hero, turn them with a short tap and look again: their back at night is a dark shape that blends with dark things behind it. A lone E cap marks something to use: press E there before you report it.
- **For a bug, try it twice.** Say whether it happened again (`seen twice: yes/no`). If you could only guess at it, it is not a bug: report it as confusing or polish (S4 when unsure), with its screenshot. The summary is for your route, the tool and, in a run with a focus, the verdicts the focus asks for (fair, fun, readable, drags), with their numbers. Those verdicts are not findings, and they answer the focus's questions only: a fault you see on the way (a ruled edge, a caption its picture doesn't show) is a finding, even when it sits beside a verdict. A doubt you would call taste or Tom's call is a verdict, not a finding. In a run with a focus, what the focus states as built is not a finding either: a doubt about that design (a tent for a pack of beasts, how strong a froth is) goes in the summary's verdicts. Anything else you saw is a finding or nothing. A "seen but too weak" list in the summary is a list of findings you didn't send: send each one at S4 with its screenshot, and triage drops what's weak.

## Don't report

- **Sound and music.** You can't hear; sound is Tom's to judge.
- **Speed in the headless Chrome**: frame rate, stutter and load times. Its drawing isn't a player's machine, and the turn-by-turn pause is the tool's, not the game's.
- **What the game means to do:**
  - Gold and XP numbers floating up after a kill: Tom likes them.
  - A first-time hint is one short line at the bottom left, in the battle log's place, and stays until what it teaches is done (PIX-433). It gives way to a place's name card and shows again once the card is gone: that is one hint, not two.
  - How hard a fight is and what it pays: time to kill, health lost, the XP and gold, a foe above your level being hard. The `fight` preset's foe stands at its kind's level wherever it stands (the orc Lv 5, Old Greymaw Lv 5), not the hero's: the region sets only its xp and gold (`Bestiary.wild`). Give those numbers in the summary when your brief or the focus asks. Two numbers on screen that disagree (the Bestiary's xp against the float, PIX-494) are still a finding.
  - A sword, axe, hammer, dagger or fist reaches the cell in front and its two front corners, never two cells off; a bow or a staff reaches three cells, with its shot flying (v0.322).
  - The seven skills whose blow falls from the sky (thunder, a divine sword...) are ranged.
  - On the web, a door's fade starts about 0.17 s after the key.
  - The village starts as burnt ashes for a new hero (the Night of Ash) and rebuilds over the story.
  - The day clock turns only while the hero walks (PIX-246): standing still or `wait` leaves the hour as it was, so waiting never brings the dawn.
  - Through the dawn scene, the HUD clock shows the dawn's hour while the state's `hour` keeps the night's until the scene ends (dawn_screen.gd:161-163, :211).
  - A footer key that answers by saying where to do it tells the truth (Skills' F names Old Hessa's shrine). A choice that can be undone (a path) is design.
  - `--level` 5, 10 and 20 dress each role in its own stat's kit, by its starting weapon's stat (`harness_boot.gd` KITS, :15-19, worn at :295-306; game_state.gd:69): a sword or a hammer for the warrior and the paladin, a wand or a staff for the mage, the cleric and the necromancer, and a bow for the ranger and the rogue. Heroes of one stat look alike, and a harness rogue of level 5 or more shoots, since its dagger scales on dexterity. That is the preset, not the game: play the rogue's dagger at level 4 or less.
  - Large reading text enlarges what is read at length: dialogue, captions, hints, messages, descriptions and cards (`UiStyle.reading`). Menu rows, lists and hero creation keep their size.
  - The Next line fades out while any foe on the map hunts the hero, one off screen too, and comes back 3 s after the last one gives up (world_soundscape.gd:77-80, world_foes.gd:19, :637-638), except on the Night of Ash, where it stays (world_hud.gd:568). A door ends that count (world.gd:557-558), so a foe left behind hides nothing past it. Look again 3 s later before calling the line gone. It names the first step after the furthest one done, so a hero who runs ahead is never sent back for a step left behind (main_quest.gd:14).
  - A foe far below you that turns and chases had nowhere left to run, or was struck as it ran (at bay). A cornered one fights while you stand within 3 cells, and runs again, hunting no more, once you are past 3 (enemy.gd:568-593, combat.json `packs.bayTiles`, v0.426). One struck as it ran fights until you are 8 cells off (enemy.gd:875-880, :379; state/packs.gd:83-85). Poll `foes[].mode` every 0.3 to 0.5 s, and back off in one long hold, before you call it a foe that never took fright or never lets go.
  - The woods' ground is walkable, and the canopy turns see-through round the hero (world_tiles.gd:11, PIX-429).
  - A talk's answers open with none chosen: E waits until W or S has chosen one, or a number key gives it (dialogue_box.gd:181, PIX-215). A ledger screen's rows (Village projects, the bank, a home) open with none chosen too, and the first E, W or S only chooses a row (ledger_screen.gd:28, PIX-486). So does a counter, until a tab is switched: the new tab's first row is chosen at once (shop_screen.gd:337-341). Two screens open with a row chosen: the bounty board on its first notice (bounty_screen.gd:15), and Stats on the stat the weapon asks for (stats_screen.gd:118-124).
  - A killing blow's float shows the blow's whole strength, not the hp the foe had left (enemy.gd:1445-1447).
  - A marked move (a band, a circle, a checker) strikes whoever stands in its mark as the mark ends (telegraph.gd:13-17): the mark is the deadline and the reach. Where the body goes is not the blow: a charger bites as its run starts (trick_brain.gd:697-711), and a swooper or a leaper lands where it stops off the mark's middle (:742-746).
  - The words over a foe (its level, its name, its bar and its '!') fade while the hero stands under them (enemy_drawing.gd:232-249, PIX-469). In a fight, a pack shows one level tag, on its nearest foe, reading the pack's highest level (world_foes.gd:270-276, PIX-340). Stand level with a foe and look again before calling it nameless.
  - Villagers wander between commands: before calling a step blocked by nothing, read `npcs` for someone on that cell.
  - A greyed button or row, or a row whose card says what it needs first (Village projects' « Needed: »), is one you can't use yet (no name typed, no points to spend, not enough gold). Report it only when nothing on screen says why and a player would be stuck.
- **What is already ticketed.** Triage checks Linear; you don't need to.

Do report big message boxes with too much text: Tom dislikes them.

## The report

Return your findings in the workflow's schema. Write in English, in short sentences, and quote any on-screen text exactly (the French reader quotes the French). Give each finding:

- `title`: what a player sees, in a few words ("Hero walks through the mill's wall").
- `kind`, `severity`, `where` (map, cell, open screen).
- `happened`, `expected`.
- `steps`: the start options and the keys, in order.
- `screenshots`: absolute paths. `state`: the JSON that matters. `seenTwice` for a bug.

Then say in `summary` how the session went: how far you got, what you didn't reach, and anything about the tool that slowed you down. The orchestrator reads it to improve the rules.
