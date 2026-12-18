# Lessons from each playtest

After each run, the orchestrator (Opus, the main session) adds what the run taught, newest first, and changes the rules it points at. **A lesson here overrules `SKILL.md` and the players' pages** until it is folded into them. Check every claim a lesson makes about the game against the code before you fold it in.

Each entry holds:
- the date, the game version, the players and their models;
- findings sent, confirmed, flaky, dropped; the issues filed;
- what each model did well or missed (for the comparison runs);
- the rule it changed, and where.
- for each item seen but not sent, an owner: a page line asking a player to send it (the pine block, PIX-636), the main session filing it from its cited look, or a ruling as a verdict for Tom. The next entry closes it or carries it. An owner line that asks a player to send an item is checked against the code first, like any lesson.

## Runs

### 2026-12-17, v0.450.0 (the thirteenth run: a focus on v0.444 to v0.450, three players on Fable)

**Players:** the fighter, the explorer and the French reader, on Fable (claude-fable-5-2 in each transcript), with 70 looks each and no comparison. The newcomer and the menu tester sat out, so their pages carry unchanged. The focus covered v0.444 to v0.450:
- fighter: PIX-646's three fights (the golem's rise, the gunner's volley, the Hollow King and his guards);
- explorer: the Reach's woods (PIX-659, PIX-660), the City square's paving (v0.448) and the festival;
- french: the villagers' voices (PIX-655), the projects board's « CETTE NUIT » (PIX-657), the legend's lair on the map (PIX-647) and the new notes.

The Focus step made 29 corrections, each with a file:line. Claims wrong as given:
- the festival's tents moved off the streets in v0.443, which the last run played and judged clean;
- "only a golem pack's last golem rises": a slain golem stays down while any other foe hunting the hero (not a shooter or a boss) stands within 5 cells. A lone golem rises. Skeletons, hollow guards and bone knights still rise every time;
- the gunner volleys from 1.5 to 4 cells, not "from two cells or more" (fighter.md:12);
- the King's guards wait under his throne only while the stair is shut. `fight --foe hollow_king` moves him beside the hero, so only `--at 44,9` keeps him with his guards;
- overworld 92,25 lies 3 cells from the wyvern camp ash_4. Overworld 3,26 is a fence post. Mirefen 52,3 is a marsh cell with trees placed by dice. Town 40,24 is the fountain (art.md says to look from there);
- Pip and Nell need `--town-tier 2`. Bram's later quests need their openers.

It missed three things:
- the open tickets on its own points: PIX-661 and PIX-658 (below);
- the rain's start is the earliest time, not an exact one;
- the moment the golem's Bestiary line shows (the first rubble).

The run played v0.450.0. PIX-658's fix (0b910b52, 15:24) and PIX-591 were merged while the players played, and shipped as v0.451.0 at 16:04. No player hit a limit. The Focus step, triage, its 6 replays and this step ran on the parent's model (claude-opus-5-5). Filing ran on Sonnet.

**Findings:** 28 sent. 22 held, merged into 19 items. 6 dropped, all at the merge. Triage replayed 6 bugs, and all 6 were confirmed. One of them (PIX-667) was confirmed with a different cause than the player gave. Filed:
- S3, confirmed by replay:
  - PIX-663: rims, and the ground past a map's edge, are a ruled grid of one pine (explorer). Rock woods stand only within RIDGE_WOODS = 4 cells of a ridge (map_view.gd:316-319). All other walled rock keeps the crown tiles (kept_ground.gd:354-368).
  - PIX-664: snow, ash and grass meet in straight-sided squares at the Frostgate and on the Reach's north rim (explorer). snows_on and snow_image return early for a SNOWFIELDS map (puny_terrain.gd:689-742).
  - PIX-665: Esc « leave » on Barker Jory's first line opens the Ring Toss anyway (explorer). The hook never reads questing.heard_out (world_interaction.gd:564-567). The mayor's ledger hook (:573-576) is built the same way.
  - PIX-666: a pack's level tag covers the gunner's reload clock and the orc's roar arm (fighter). The pack pass keeps its tag apart only from other tags (world_foes.gd:330-336, :385).
  - PIX-667: the loud orc's flexing arm hides while it stands just under the hero, so nothing marks which orc to shush (fighter). The arm is not dropped when the roar ends: PIX-515's make-way rule hides it (trick_brain.gd:164-167).
  - PIX-668: What's new v0.450.0 says « Blackiron » in French, where the place is « Fernoir » (french; fr.po:4395-4396).
- S3, judged: PIX-662: on the world map, « Le Marais englouti » is written east of the village (french; atlas.gd:378-438).
- S4: PIX-669 gathers 12 nits (explorer 1, fighter 5, french 6).

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| explorer (fable) | 59 | 10 | 4 (663, 664, 665 confirmed; 1 nit), from 7 findings | 3 |
| fighter (fable) | 65 | 8 | 7 (666, 667 confirmed; 5 nits) | 1 |
| french (fable) | 44 | 10 | 8 (668 confirmed; 662; 6 nits) | 2 |

A merged finding counts for each player in it, so held plus dropped need not equal sent.

**False alarms, and the rule that stops each:**
- Two drops were open tickets that the focus pointed the players at. The Focus step never reads Linear.
  - "Ridge wood between Blackiron and the Mirefen: lime squares behind pines stacked in columns" (explorer).
    - PIX-661 was created at 12:27 UTC that day and In Progress from 13:18, before the run. It covers the lime rock squares, the short pine columns seen from Blackiron, and the burn line from mirefen 52,3.
    - Explorer lines (2) and (3) sent the player to all three, and named 52,3 as "the original cell". About 6 looks (s03 to s05) restated the ticket.
  - "The grudge's notice says its lair is marked on your map, but the map does not say which mark" (french).
    - PIX-658 had been in the Backlog since 2026-12-15 and was being fixed during the run.
    - French line (3) was about the legend's lair, beside the grudge's.
  - Rule: the Focus step searches Linear's open Pixelheim issues on each point (In Progress and Backlog too), and writes into the line what an open one covers, with its id (SKILL.md:18 and the Focus prompt).
- One drop was a page gap: "Orcs ignore a hero standing three cells away, behind their bedroll" (fighter).
  - fighter.md:49 says "in sight" but not what blocks sight.
  - Packs.blocks_sight counts a covered cell (a bedroll, a crate), a mountain, a wall or a roof (packs.gd:422-426).
  - Rule: fighter.md:49 says so.
- One drop was taste: "The three burnt farmsteads are the same ruin, fence and cart" (explorer).
  - AshRuins.STEADS lays five steads by hand from one set of pieces, each in a layout of its own (ash_ruins.gd:44-65). Two of them (31,22 and 33,13) fit on one screen.
  - Rule: explorer.md's Check says hand-laid pieces in a layout of their own each time are variety, a verdict for Tom, even on one screen. A tile or block repeated in a grid inside one screen is still a seam.
- Two were judged:
  - "Rivers stop at a blunt end" (explorer). The Ash river's ends tuck under the rim's rock as PIX-587 left them. Where the town river comes from is a design wish. Rule: explorer.md says so.
  - "Pike's nameplate has a comma" (french). french.md:39 already says a form the house style doesn't name is not a finding. No new rule.
- One ruling by triage was wrong, though it caused no drop. It called "two gunners on one cell" the `fight pack` preset's doing (a tool line, and in PIX-666's note).
  - The preset spawns each packmate on its own cell (harness_steps/combat.gd:124-127, world_foes.gd:120). That is 43,29, 43,30 and 43,31, and 43,31 is open grass.
  - So the gunner walked there itself, which is the held S4 "a pack's foes stand on top of each other".
  - Rule: triage.md checks a tool line against the preset's code before blaming the preset. Owner: the main session corrects PIX-666's note.

**Stuck or wasted looks:**
- The explorer spent about 6 looks on PIX-661's ground (above). Three of its own cells boxed it in after one step: overworld 3,27, and blackiron 45,33 and 44,32, among dead trees. Rule: explorer.md says to look at the ridge from blackiron 48,30.
- Greyhold's barricade (overworld 94,14-16) stays shut until the story's `ingot` step (gates.json `barricade`), so a harness hero can't walk in. Rule: explorer.md says to start with `--map greyhold`.
- The dock hides what lies past a map's south edge. The camera looks past a south edge only as far as the dock covers (world_camera.gd:100, :125-131), by design. That is also where PIX-663's Greyhold grid shows. Rule: explorer.md says to look at a south rim from the map below it.
- The explorer had no id for Fenwick. His quest is fenwick_locket (opensAfter ulla_turncoats), with the answers `spare` and `turn_in` (progression.json:1066-1110). Rule: explorer.md gives the preset.
- `--prologue 2` showed the hounds' Next line, not the gate's (french).
  - On the town map the gate step passes at once (world_stage.gd:146-148, questing.gd:615-617).
  - The gate's line « the gate is just south » is read on the road: `--prologue 2 --map overworld --at 48,34`.
  - Rule: french.md:7.
- The harness rogue of level 8 fought with a bow (fighter).
  - KITS dresses each role by its starting weapon's stat (harness_boot.gd:295-306; game_state.gd:69). The worn dagger scales on dexterity, so from level 5 a rogue carries the ranger's bow.
  - SKILL.md:135 says every role wears the same kit.
  - Rule: SKILL.md:135 and fighter.md:30. The rogue's dagger is only at level 4 or less.
- The jetty preset (fighter.md:16) handed over at played 10.6 s with 2 g snatched and 5 HP lost. The fighter used level 8, where the Lv 4 smugglers hunt, and play runs while the maps are stitched. Rule: fighter.md:16 says so.
- Budget:
  - The fighter spent 65 of 70 looks; last run's spend-it line worked.
  - The explorer stopped at 59 with floor 5 of the Deep left. The French reader stopped at 44 again, with three route items left. Its looks aren't its measure: about 150 sessions read from the state.
  - Each player read about 45K tokens of rules before its first look (lessons.md alone is 58 KB). The players ended at 235K to 295K tokens of context. Moving 2026-12-14 to the archive cuts lessons.md by 40%.
  - Every player also got the ponytail plugin's SubagentStart hook ("a lazy senior developer... the least new code"), a coding persona. Whether it shortened any run can't be told: thinking is redacted. Rule: the Play prompt says the persona is for code, not play.
- Good habits:
  - The fighter's duel.py played the King's long fights by keys, without looks, and timed every step with `played` and `foes[].mode`.
  - The French reader wrote states to a file after zsh's echo mangled the JSON.
  - Both helper logs keep the quotes round `--flags` now.
  - Every player stopped every session. No console error showed in any look.

**Checklist items nobody reached:**
- fighter:
  - not reached: the mage's and the rogue's own runs (the rogue's kit is a bow), a lane stopping short of a wall, a camp with shades, and Reduce motion on the King;
  - reached at last: the ranger's own fights, frost_wolf and cutthroat, the board empty after a grudge kill and the Bone Abbot's raise (all after three runs), and a wild orc rally (after two).
- explorer:
  - not reached: Fenwick's other answer (no id), floor 5 of the Deep past two rooms;
  - reached at last: Lantern Night, the Village's festival square by day, the Mirefen's west rim from inside, a river's whole bank (asked for the third time), Rook's other answer, floor 1 of the Deep (four rooms), and the clock on a Deep floor.
- french:
  - not reached: the turncoat bowman's Bestiary line (three runs; no preset fields a bowman among blades), a legend's trophy on the shelf (two runs), the Night of Ash in real play past the first bucket, and What's new below v0.441;
  - reached at last: the Night's other steps (by preset), all ten legend notices, a trophy in the pack, and the Deep's stair question.
- newcomer and menus: did not play. Their 2026-12-15 lists carry.

**Fable on every page (no comparison):**

| player | Fable, 2026-12-15 (v0.443) | Fable, 2026-12-17 (v0.450) |
|---|---|---|
| fighter | 45 looks, 6 sent, 5 held | 65, 8, 7 (666, 667 confirmed). It spent its budget. The arm's cause was the make-way rule, not the roar's end |
| explorer | 62, 11, 7 | 59, 10, 7 findings in 4 items (663, 664, 665 confirmed). Its one focus drop was an open ticket |
| french | 45, 11, 8 | 44, 10, 8 (668 confirmed; 662). Its one ticket drop was an open ticket too |

- 22 of 28 held (79%, against 73% last run), and 6 of 6 replays were confirmed. No drop was a misread picture.
- **Verdict:** all five stay on Fable, and Opus stays the stand-in.

**Verdicts for Tom (from the summaries, not findings):**
- Golem (fighter): works as built and fair.
  - The heap is clear and one blow on it is enough. A mage's bolt from 3 cells also ends it.
  - Nothing on screen says "hit it": only the Bestiary line, which shows from the first rubble (trick_brain.gd:335).
  - In a wild pack, a wounded golem backed off 9 s and went home: hard to finish with a melee hero.
- Gunner (fighter): readable and fair, but nearly harmless.
  - The volley (0.6 of a bite) took 4 HP where a plain shot takes 6, and the pack holds fire for 1.7 s. Standing in the lane costs less than the plain shots. Is that wanted?
  - The lane looks the same through the aim.
  - In a pack, a ranger's arrow can't pick the gunner that is reloading.
  - The Bestiary line says nothing about the reload.
- Hollow King (fighter): his moves are fair and told, but the room's difficulty swings with level.
  - At level 20 with the guards (1365 HP each), a hero standing still fell in 9 s. At level 23 the room was won at full health. Alone at level 20, the King fell in 67 s.
  - On the red carpet, the red tiles show only by their orange rim.
  - His intro is a two-line box that stays about 9 s.
  - PIX-650 looks fixed.
- Voices (french): one voice per villager holds. Pip's « T'as une MAISON ? » and Nell's « J'ai vérifié. » sound like children. The other 24 villagers say « vous ».
- « CETTE NUIT » (french): clear, and it fits with Large text.
- The legend's lair (french): it reads at once.
  - The chosen relay wears a larger gold frame on the same page.
  - The mark leaves the place's name off. That is by design: a name with no room is dropped (atlas.gd:380), and v0.451 keeps the chosen waypoint's name off framed lairs.
- The notes (french): they read naturally. « Ne faites pas la queue ! » is a good pun.
- The woods and the square (explorer):
  - east of the Ash's rim: clean;
  - west wood: better, not clean (PIX-661);
  - the Mirefen's north edge: clean;
  - the City's paving by day and night: clean;
  - the festival tents: on grass.
  - The stand-in pop stays Tom's.
- The route (explorer):
  - Rook's other answer pays 60 g and the Pearl, and his next line fits.
  - Lantern Night shows one teal lamp and fireflies, and nothing else marks the night.
  - At level 31 every shade, knight and mimic in the Deep fled.
  - Floor 5's first room is laid out like floor 1's, and both floors are named « Eldritch finds ».

**Seen but not sent:**
- Closed from 2026-12-15:
  - the clock on a Deep floor: it turns, 05:57 to 06:22 over 25 cells (explorer). The menu tester's five short holds walked too little;
  - level 31 in the Deep, checked in play: every foe fled and hp never dropped.
- Carried from 2026-12-15:
  - The E cap over Pip while E opens the board: it is not among PIX-657's items, and PIX-657 is Done. Owner: the main session, one replay, into PIX-669.
  - The « it's raining gold! » line staying about 4 s after the King's death. PIX-650 is Done, and nobody read the line this run. Owner: the main session replays `--level 20 --map vault_5 --at 44,9 --flags "fight --foe hollow_king --foe-left 0.03"` and reads `hud` for 4 s after the fall.
  - From 2026-12-04, carried a third time: the pond, the crab's claws, the Next line in the sea cave's first room, « Petite Gelée », and Bram's « ! » after Quest markers are turned off. Owner: the main session judges each from its look this time, or closes it as stale. No fourth carry.
- New:
  - Rook's talk: the clock read 06:00 while it was open and 06:18 the frame it closed, with the hero standing still (explorer, no picture; it suspects the `--talk-to` preset). Owner: the main session replays s15's steps and reads `hour`, with no look.
  - Fenwick walked onto the hero's cell as his talk closed, and the hero ended at 18,24, from 19,25 (explorer, no picture).
    - Fenwick's home is 19,25 and he wanders (npcs.json:559-565). A villager is an AnimatableBody2D (npc.gd:2), which moves a body in its way.
    - Owner: explorer.md, with two looks and two tries.
  - The King's roar line at played 38.1 and his first rain at about 44.4 in a solo duel (fighter, no picture). Closed by the code:
    - the act's move joins the queue last, after a 1 s breather (elite_brain.gd:88-95), behind the guard and the tiles;
    - each move makes the others wait 1 s (:72-80).
    - The focus's "1 s later" was the earliest time.
  - The golem's line showed after a kill where it never rose (french). Closed by the code: the trick counts as seen at the first rubble (trick_brain.gd:335, world_foes.gd:151-154).

**Tool (lines for one play.py and harness ticket):**
- No preset fields a mixed pack (a turncoat bowman among blades), so the bowman's line can't be reached: the third run.
- Triage's replay left one session open on 8805. The next `start` was refused, and its keys went to the old session. Add this to "`start` doesn't name the port's holder".
- The ponytail hook reaches every workflow agent. Whether workflow players should run without it is Tom's call.
- Still open:
  - `--deed legend:<id>`, `--deed grudge` and `--deed house:improved` leave their fields unfilled;
  - `--legend` grants no trophy;
  - `inventory heavy chest` shows the old gold;
  - `--foe-distance` leaves the hero facing up;
  - Quit to title in a `--story` session;
  - `keys` carries no `errors` and can't type « é »;
  - `start` has no deadline;
  - an unknown id still boots, and a one-id flag given twice is dropped without a word;
  - no preset deals a wayside moment at a region's spot.

**Rules to change** (the main session checks each against the code at b3dad868, v0.451.0, as it folds it in):
- SKILL.md:
  - the Focus step reads Linear's open issues (:18);
  - the harness kit follows the role's stat (:135).
- triage.md: check a tool line against the preset's code.
- lessons.md: this entry. 2026-12-14 moves to lessons-archive.md.
- players/fighter.md, explorer.md and french.md: the lines and routes below. newcomer.md and menus.md are unchanged.
- pixelheim-godot/art.md: look at the square from 39,24, not the fountain's 40,24.
- .claude/workflows/pixelheim-playtest.js:
  - the Focus prompt reads Linear;
  - the Play prompt's line on the coding persona.
  - Models unchanged.

### 2026-12-15, v0.443.0 (the twelfth run: a focus on v0.436 to v0.443, all five on Fable)

**Players:** all five ran on Fable, with 70 looks each and no comparison. The focus covered v0.436 to v0.443:
- all: local legends (PIX-641), the townsfolk's small wishes (PIX-642) and the Kings' Deep (PIX-643);
- newcomer: whether the wishes read and a built one can be found, and whether a legend's notice makes you want to go, in two end sessions after its route;
- fighter: PIX-644's five tricks, a legend, a few floors of the Deep, and a fight's lines (PIX-633, PIX-634);
- explorer: the festival's tents and the wishes at every age, the Reach's notched rims (PIX-640) and the Deep's floors;
- french: the words of all of it, « Armure » among them;
- menus: the bounty board with a legend and a grudge, the projects board with wishes, Stats with Large text, the workbench's card and the counters' armour line.

The Focus step made 27 corrections, each with a file:line. Claims wrong as given:
- "each week the board posts one legend": the first goes up as soon as its ground is beaten, and the next at the week's turn after the week of the last one's fall (legends.gd:33-35, :48-59, :71-76);
- "lifted to the hero's level": never below its kind's level, and its pack keeps their kinds' levels, so they may run (bestiary.gd:266-267, world_foes.gd:487-519);
- "three wishes per town age": the Hamlet, the Village and the Town have three each, the Ashes and the City none;
- "built overnight": it stands from 06:00 the morning after, drawn in within a second unless a screen is open;
- "a new floor each day": a floor is laid by day and depth, and worked out as the stair is taken;
- `--hunted greymaw` alone is a board that play can't reach: Greymaw's notice comes with Maren's relics (`--delivered maren_relics`);
- the 2026-12-14 lessons' warning about the workbench preset no longer held (the preset fits the bench since v0.439).

It missed six things the players then paid for (below):
- the map that a board preset's hero sees;
- the legend's camp two cells from its start;
- a start cell inside a camp;
- the Deep's floors without the King slain;
- the golem's "brightening", which is a blink;
- the bowmen's exception in the French line.

The run played v0.443.0, built at 13:45. PIX-645 (v0.444) and PIX-646 (v0.445) were worked on another model and merged while it played, and no player hit a limit. The Focus step, triage and its replays ran on the parent's model, and filing on Sonnet.

**Findings:** 55 sent. 40 held, merged into 32 items. 14 dropped, all at the merge. Triage replayed 5 bugs, and all 5 were confirmed. Half of PIX-652 was by design: the stump at 51,35 shuts row 35. Filed:
- S3, confirmed by replay:
  - PIX-652: the hero wedges between Mirelle and a stump hidden under them, at overworld 51,35 (newcomer). A solid prop shuts PIX-635's step back to the row's middle (player.gd:296-311).
  - PIX-653: « Interrupted! » floats over another foe of the pack (fighter). keep_clear lifts the big word up to 36 px (world_fx.gd:85), so it lands over the next foe in a column.
  - PIX-654: the cliff band above Saltmere ends in a ruled line across the screen (explorer). PIX-637 notched only its top. The south face is in saltmere.json's row 1.
  - PIX-655: in French, Bram says « vous » in his new lines and « tu » in his quest line (french). His only « tu » lines are the Cheese Run's and the Night of Ash's.
  - PIX-656: a chest opens under a stale « Too heavy to carry » line (menus). flash("") returns early (world_messages.gd:375-377), so the refusal keeps its time.
- S3, judged:
  - PIX-647: the map's Lair marks all look the same (newcomer, explorer and menus, each on their own);
  - PIX-648: the rally's flexing arm floats beside the hero (fighter; trick_brain.gd:1029-1045);
  - PIX-649: at Duchess's camp her level never shows, and her pack's tags cover her (fighter);
  - PIX-650: the line that opens the Kings' Deep shows 22 s after the King falls (fighter, french). Same family as PIX-608 and PIX-633;
  - PIX-651: « Deeper power » leaves Stats' skill power unchanged (menus; skills.gd:297-298, :321-326).
- S4: PIX-657 gathers 22 nits.
  - One came back after a done ticket: with Large text, the status line under the boards stays small (PIX-639).
  - Two are kin of done ones: the Next line's hand-in under « Quest complete » (PIX-608), and two straight-sided pine woods by the Ash rim (PIX-636).

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (fable) | 65 | 17 | 13 (647; 652 confirmed; 11 nits) | 4 |
| fighter (fable) | 45 | 6 | 5 (648, 649, 650; 653 confirmed; 1 nit) | 1 |
| explorer (fable) | 62 | 11 | 7 (647; 654 confirmed; 5 nits) | 4 |
| french (fable) | 45 | 11 | 8 (655 confirmed; 7 nits) | 3 |
| menus (fable) | 69 | 10 | 7 (647, 651; 656 confirmed; 4 nits) | 2 |

A merged finding counts for each player in it, so held plus dropped need not equal sent.

**False alarms, and the rule that stops each:**
- Two drops came from focus lines, against four last run.
  - "The golem's rubble doesn't brighten" (fighter).
    - The line: "Slain, it lies as rubble (`pile`) for 3 s, brightening from 1.2 s in".
    - It blinks: brighter on every other beat, at 8 to 20 beats a second (trick_brain.gd:538). So any still can land on a dark beat.
    - Rule: the Focus step names a blink as a blink, with its rate, and leaves one faster than a look's grain to Tom.
  - "The board says the lair is marked on your map, but M in town shows only the village" (french). The newcomer, the explorer and the menu tester lost 1, 3 and 4 looks to the same thing.
    - The lines: `all`'s "E says where its lair is, then Esc and M open the map on the lair's page", and menus' "Then Esc, and M opens the world map on that lair's page".
    - The map has a page only for the maps the hero has found (atlas.gd:83-91). The board preset's hero has found only the town. The `charted` flag finds them all (harness_steps/travel.gd:80-83).
    - Rule: the Focus step checks a screen that a preset leads to against the hero that preset builds, not a played one.
- One drop came from a page line: "Morvax's first dream: the caption's mountain and lamp are not in the picture" (newcomer).
  - newcomer.md asked for it, from 2026-12-14's "seen but not sent", and nobody checked the claim against story.json.
  - dream_courier's camera starts at 18.5,12.5 and pans to 19.5,7.5. The lamp's glow starts at energy 0 and comes on with the second caption. The look was taken while the first caption was still typing.
  - Rule: an item seen but not sent gets its owner line only once its claim is checked against the code, like any lesson (this page's header). And SKILL.md: a caption is judged against its whole scene, not one still.
- One drop was a rule no page states: "In the dawn scene the state's hour reads 23:16 while the clock reads 04:48" (french).
  - SKILL.md calls a number on screen that disagrees with the state a bug.
  - Through the dawn scene the HUD clock shows the dawn's hour, while the world keeps the night's until the scene ends (dawn_screen.gd:161-163, :211).
  - Rule: SKILL.md's Don't report says so.
- One drop was a fix merged after the build: "The far side of the Reach's rims is still a straight line" (explorer).
  - PIX-645 (v0.444) fixed it 23 minutes after this run's export. The player was right about its build, and triage's check of Linear caught it.
  - No rule.
- One drop overruled a page line: "Floor 2's name « La crypte de la garnison » has no capital" (french).
  - french.md:37 says a title that opens on « La » capitalises the noun after it. Triage judged that a noun before its complement stays lower case.
  - fr.po does both for places: « La Galerie ouest », « Le Lac gelé » and « Les Galeries noyées », beside « La crypte de la garnison », « La forge de Morvax » and « La chambre de Liane ».
  - The line came from a quest's title, « La Course au fromage » (2026-11-13).
  - Rule: french.md says the line covers quest and chapter titles. A place's case is Tom's call, and a finding only when one place is written two ways.
- Eight were judged:
  - Sela's plate stays after you walk off;
  - Vex's list doesn't mark the quest's potion;
  - the hero over the fallen log;
  - the board hidden behind the hero;
  - the Deep's shades as dark shapes (taste);
  - the counter card's « Worn: » line;
  - the Bounties' subtitle and its casing;
  - the ember step, done at the first skill.

  Two of them teach something:
  - The ember step's Next line says « (1 for your skill) ». The step ends on the hero's first skill with the embers still up, by design (Prologue.TEACHES, PIX-506; progression.json:2113-2114). Rule: newcomer.md says so.
  - "The projects board vanishes behind the hero" (explorer) was half wrong to drop.
    - The hero drawn over a one-cell board is right.
    - But the drop called the E cap over Pip designed, and the cap and E disagree. update_prompt gives the cap to a villager beside the hero first (world_interaction.gd:833-840). E opens the faced board before any villager (:138, against :195).
    - Rule: triage.md: when a finding shows two things that disagree, read the code of both before calling it designed.
    - Owner: the main session replays it once and adds it to PIX-657.

**Stuck or wasted looks:**
- The fighter stopped at 45 of its 70 looks "to run lean", with five route items left (below).
  - The players load the memory index, whose usage-cap note says "run lean". The French reader also stopped at 45, but its route was done.
  - Rule: SKILL.md and the Play prompt say the budget already allows for the account's usage. Spend it: stopping early is the orchestrator's call.
- The legend-field preset (`--at 80,42`, with the camp at 82,42) handed the fight over at played 3.6 s, with Old Biscuit mid-cleave and 2 g already snatched (newcomer, fighter, explorer).
  - Play runs while the maps beside are stitched (explorer.md says so). That outlasts the 1.5 s grace, and the hero stands inside the camp's 5 cells of notice.
  - Rule: the Focus step starts a field preset more than 5 cells from a camp's foes, or says the fight is on at hand-over.
- `--at 92,20` (the Ash rim) put the explorer inside a camp of a Lv 9 wyvern and two Lv 5 orcs: poisoned within two commands. The focus had checked its start cells against the tiles only.
  - Rule: the Focus step checks a start cell against the camps within 5 cells, at the hero's level.
- The Deep's "any floor by id" and floor 5 presets lacked `--hunted hollow_king`, so the stair up landed on vault_5 with no stair there (explorer, menus).
  - SKILL.md:18 already asks for presets that play can reach. The Focus step applied it to floor 1's preset only.
  - Rule: the Focus prompt names this case.
- A level 20 explorer can't walk a Deep floor: two shades took 88 of its 244 HP in 4 s.
  - Floors 1 to 5 field Lv 20 to 23, and an elite counts 2 more. A level 31 hero should make them all run (combat.json packs.fleeLevels 6, fleeEliteLevels 2). Not yet checked in play.
  - Rule: explorer.md gives `--level 31` for the Deep, once the fold checks that it boots.
- The French reader fought `fight pack --foe turncoat_bowman` twice for the bowman's Bestiary line: about 25 s and one fall.
  - A pack of bowmen never rallies. The fighter's line said so; the French line, "presets on the fighter's terms", didn't.
  - SKILL.md:18 puts a correction into every line that carries the point, but the Focus prompt's own list leaves that check out.
  - Rule: the Focus prompt names it.
- The explorer couldn't judge the dog's kennel line.
  - With `--wish a,b,c`, only the last wish's news is the latest deed (town_wishes/feature.gd:26-33), so the dog said its plain line.
  - Rule: the Focus step lays one wish per preset for an owner's line.
- The French reader had no cells for the Night of Ash's caller and well.
  - french.md:7 says `--prologue 2` to `4`, but the night runs 1, 2, 6, 3, 4, 7, 8, 9, 5 (prologue.gd:26). The flows give the cells: ash-beam at 62,11, ash-roll at 40,8, ash-well-beside at 34,32, ash-fire-beside at 21,24 and ash-skill at 38,23.
  - Rule: french.md lists them.
- The newcomer had no map id for Iva. It is `mirefen`, with Iva at 52,24. The way in is from overworld 2,32, walking left (flow mirepass). Rule: newcomer.md says so.
- The menu tester's first Esc after Begin went to the Chapter 1 card: E or Esc lets the card go (chapter_screen.gd:9). Rule: menus.md says so.
- Villagers drifted a cell between `keys` and E (the explorer, with Bram and the dog), which lost two E presses. french.md already has the loop that handles it, so no new rule.
- Good habits:
  - The French reader's typo.py ran over 632 strings and flagged nothing. `--talk-to` and the state's text made most looks unnecessary: 104 sessions, 45 looks.
  - The fighter timed every trick with `played` and `foes[].mode`. It used `topple` only once, after three real losses.
  - The menu tester checked the fence's dawn with the pack opened 0.4 s after the turn.
  - Every player stopped every session. No console error showed in any look.

**Checklist items nobody reached:**
- newcomer:
  - not reached: Iva (no map id), the sea cave past room 2, a wayside moment in real play (the second run), a reed pick-up in a picture, and a second talk to see that the news shows only once;
  - reached at last: the reed errand, Vex's first brew, the sea cave's first two rooms and Morvax's dream.
- fighter:
  - not reached: the ranger beyond the Tidecaller; frost_wolf and cutthroat (the second run); the board empty after a grudge kill (the second run);
  - not reached either: the Bone Abbot's raise (the second run). It roared and nothing rose in 8 s, but brawl.py casts Shield Slam, and a stunned elite tries no move (elite_brain.gd:68);
  - not reached either: a rally at a wild orc camp. The camp at overworld 58,25 lies across the river (rows 28-31), and its bridge at 48-49,29-30 is burnt until the river_bridge project (gates.json);
  - reached at last: the imp's swoop, the wendigo, the hollow guard, a shooter against a warrior, the mage's and the rogue's pack fights, and the gold-back line.
- explorer:
  - not reached: Lantern Night, the Village's festival square by day, the west rim from inside the marsh, a river's whole bank (the third run), Rook's and Fenwick's other answers (the second run), the Deep's floor 1 past its first two rooms, and floor 5's rooms;
  - reached at last: Saltmere across the line, the cow's and the crate's cells, and the Reach's rims.
- french:
  - not reached: the turncoat bowman's Bestiary line. No preset is sure to show it: Greyhold's packs draw turncoat 4, bowman 2, cutthroat 1 (combat.json regions.castle);
  - not reached either: the legends' other trophies, and one on the shelf (`--legend` grants none, `topple` does), and the Night's other steps;
  - reached at last: the Sela talk and the dawn's boxes, floor 2 of all four dungeons, the projects ledger and the board with Large text, and « esquivé » and « Interrompu ! » (after three runs).
- menus:
  - not reached: Reduce motion judged in play (the second run), the Night of Ash, a legend's trophy on the shelf, an armour step down at a counter (no weaker armour in stock), and the Village's and the Town's wishes standing in town;
  - reached at last: the Language reload, Quit to title, a chest while overloaded, the codex and the map with Large text, and the Forge to its max temper.

**Fable on every page (no comparison):**

| player | Fable, 2026-12-14 (v0.436) | Fable, 2026-12-15 (v0.443) |
|---|---|---|
| newcomer | 65 looks, 10 sent, 7 held | 65, 17, 13 (652 confirmed). Its best run: the route, then 19 preset sessions |
| fighter | 68, 9, 4 | 45, 6, 5 (653 confirmed; 648, 649, 650). It stopped early, but its precision was high |
| explorer | 69, 12, 12 | 62, 11, 7 (654 confirmed). One drop was a fix merged after the build |
| french | 67, 6, 5 | 45, 11, 8 (655 confirmed). Each of its three drops came from the focus, a rule gap, or a page line overruled |
| menus | 68, 14, 12 | 69, 10, 7 (656 confirmed; 651) |

- 40 of 55 held (73%, against 78% last run). All 5 replays were confirmed, against 7 of 9 last run.
- The fighter sent fewer findings because it stopped early, not because of the model.
- **Verdict:** all five stay on Fable, and Opus stays the stand-in.

**Verdicts for Tom (from the summaries, not findings):**
- The wishes (newcomer, explorer, french, menus):
  - Each reads clearly: two or three funny lines, whose wish it is, and roughly where it goes.
  - Nothing sets them apart from the age's projects: there is no heading, and at the Town age they are rows 3 to 11 of 11.
  - The fence and the kennel were each found in one look. The cat's box was not (PIX-657).
  - The news lines are "the best part" (newcomer), and the funded status lines "the best new writing" (french).
  - Nothing says a wish went up at dawn: the owner's « ! » talk is the only news.
  - There is only one gossip line, and it says « marteler » for the dye tubs and the window box too (french).
- The legends:
  - The notice makes you want to go (newcomer), but it doesn't say how strong the legend is.
  - At level 6, Old Biscuit can't be beaten with the harness kit: 775 HP, and both players fell in 6 to 9.5 s.
  - At level 10, the newcomer won in 40 s with two potions, at 14 of 144 HP. The fighter lost twice. 27 XP felt small for the longest fight.
  - Duchess is the better fight: hard, but won at 6 HP (fighter).
  - No HUD line says a new legend is up (newcomer, explorer, french).
- A bite that whiffs comes straight back. Old Biscuit bit again 0.77 s after a miss, against 1.5 s after a bite that landed, so stepping out of his reach leaves no opening (fighter).
  - A bite out of reach sets no rest (enemy.gd:835-839). One that lands waits CONTACT_COOLDOWN, 0.9 s (:33).
  - Is that wanted?
- Rally (fighter): readable and fair. But another orc may roar as soon as a rally ends, and one roared 0.35 s after the first was interrupted. Against three orcs, the answer buys almost nothing.
- Burrow, charge, rise and snatch are fair (fighter, with numbers). The golem's pile is a sandy heap with a bone, cut from the golem's own frame. The bowman's aim shows only a faint tint and a « ! » for 0.5 s.
- The Kings' Deep:
  - Too hard for the harness kit at level 20 (fighter, explorer). A Lv 21 shade has 1346 HP. An elite shade has 3027 and took 140 HP in 3.5 s.
  - Fafnyr's lines are funny.
  - « Eldritch finds » means nothing to a player who hasn't met the forging tiers (newcomer).
- The tents are clean at every age with no overlap, and unlit at night (explorer).
- A fight's lines (PIX-633, PIX-634) look fixed, as far as the fighter saw.
- The reed errand's third patch led past the Lv 3 skeletons' and the Lv 4 wolves' elite camps. This is the third run saying so (2026-12-04, and the ghosts before it). Ask Tom, or file it as a proposal.
- Gold: 112 after Slime Trouble, while the Next line points at the inn's 150 (newcomer; 130 on 2026-12-04).

**Seen but not sent:**
- Closed from 2026-12-14:
  - Morvax's dream: by design (above);
  - the gold around a fall: 26 to 16, « 10 gold lighter »;
  - the Reach's other rims: fixed by PIX-640 and PIX-645, and the Saltmere face is PIX-654;
  - the E cap by the Tidecaller: none at seacave_grotto 23,12.
- The E cap over Pip while E opens the board (above). Owner: the main session.
- The Hollow King's « it's raining gold! » line stays about 4 s after his death (fighter, no picture). Owner: the main session adds it to PIX-650.
- The clock stood at 05:57 while the menu tester walked a Deep floor.
  - GameState.walk turns it on any map outside the Night of Bells and the prologue (game_state.gd:552-559). That walk was five short holds beside the stair.
  - Owner: explorer.md: walk ten open cells on a Deep floor with `--hour 05:57`, and read `hour`.
- Closed by the code:
  - the dog's kennel line (above);
  - the French legend lines for a feminine legend: « Il va me falloir » is impersonal, and « le » is neutral in « Il le sent » and « Je le savais » (fr.po:13077, :13457, :13729);
  - the "broken" bridge to the orc camp: a story gate.
- From 2026-12-04, carried a second time with no owner: the pond, the crab's claws, the Next line in the sea cave's first room, « Petite Gelée », and Bram's « ! » after Quest markers are turned off. Owner: the main session judges each from its 2026-12-04 look, and files or closes it.

**Tool (lines for one play.py and harness ticket):**
- `--deed legend:<id>` leaves {name} unfilled, except in Bram's Old Biscuit line. `--legend` grants no trophy; only `topple` does.
- `inventory heavy chest`: the pack's header kept 30 g while the state said 90.
- The legend-field preset hands over at played 3.6 s, while the maps are stitched.
- The explorer's helper log drops the quotes round `--flags`. zsh doesn't split `set -- $var`.
- Still open:
  - `--foe-distance` leaves the hero facing up;
  - Quit to title in a `--story` session;
  - `keys` carries no `errors`, and can't type « é »;
  - `start` doesn't name the port's holder, and has no deadline;
  - an unknown id still boots, and a one-id flag given twice is dropped without a word;
  - no preset deals a wayside moment at a region's spot;
  - `--deed grudge` and `--deed house:improved` leave their fields unfilled.

**Rules to change** (the main session checks each against the code at 019f683e, v0.445.0, as it folds it in):
- SKILL.md:
  - spend the budget (:45);
  - a caption is judged against its scene (:44);
  - the dawn scene's clock (Don't report);
  - six more Focus checks (:18).
- triage.md: read both sides of a disagreement before calling it designed, and name the page line a ruling overrules.
- lessons.md:
  - the owner rule's code check;
  - this entry;
  - 2026-12-04 moves to lessons-archive.md.
- players/newcomer.md, fighter.md, explorer.md, french.md and menus.md: the routes and lines below.
- .claude/workflows/pixelheim-playtest.js: the Focus prompt's new checks, and the Play prompt's budget line. Models unchanged.

## Lessons in force

- Don't report the day clock standing still while the hero does (PIX-246): folded into `SKILL.md`.
- A greyed button or row is one you can't use yet, not a finding: folded into `SKILL.md`.
- Don't report the headless Chrome's WebGL warnings in `errors`: folded into `SKILL.md`.
- Confusing means a tell (an attack, a guard, a fade, a rise) with no warning at all, not a warning judged too short: folded into `SKILL.md` (widened from attacks on 2026-11-15).
- Use the whole budget, and after six looks stuck on one step, report it and go past it: folded into `SKILL.md`.
- A text field types every one-letter key; face someone before you press E: folded into `SKILL.md`.
- Send what you saw as a finding (S4 when unsure) instead of leaving it in the summary: folded into `SKILL.md`.
- The newcomer reports a Next line, Goal and journal that disagree, and goes past a stuck step from a preset at Maren: folded into `players/newcomer.md`.
- The fighter knows the `fight` preset's first swing, fights an elite, rolls through a warning and reports a skill that shows nothing: folded into `players/fighter.md`.
- The explorer starts on open cells and begins with the places the last run didn't reach: folded into `players/explorer.md`.
- The French reader plays three sessions from presets and reports words only: folded into `players/french.md`.
- The menu tester has no dock step, skips Fullscreen, waits 8 s at the title, looks before each E and checks the shop from a preset: folded into `players/menus.md`.
- A finding with no screenshot gets one replay for its picture, else it is dropped: folded into `triage.md`.
- All five players run on Fable since the newcomer's comparison (2026-11-23), and there is no comparison by default: folded into `SKILL.md`, the players' pages and `.claude/workflows/pixelheim-playtest.js`.
- `wait:0.5` after a key that starts a fade, stop an E loop once the talk has closed, and wait out a typing caption: folded into `SKILL.md`.
- A row's … with its words elsewhere, a footer key that says where, an undoable choice and the `--level` kit's look are not findings: folded into `SKILL.md`.
- The summary holds no observations (a focus run's verdicts are the one exception, since 2026-11-15), and triage replays any left there that can cost the player: folded into `SKILL.md` and `triage.md`.
- The fighter plays one role at level 20, an elite with a ranged role, a measured cleave and a shot at four cells: folded into `players/fighter.md`.
- The French reader judges typography against release.md's house style only, and starts the night's steps beside their place: folded into `players/french.md`.
- The menu tester spends points from `--flags stats` and `--flags skills`, visits every counter, and leaves the dock alone: folded into `players/menus.md`.
- A focus states the design as built (each trick's rest, when a screen shows it) and asks its questions of taste as summary verdicts: folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- The confusing rule covers every tell; a moving tell needs two or three looks: folded into `SKILL.md`.
- How hard a fight is and what it pays is a verdict, not a finding: folded into `SKILL.md`.
- `start`'s picture counts as a look; a covered focus leaves its looks to the page's route: folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- The fighter knows the tricks as built and starts with its page's gaps (since 2026-11-23: the paladin and the necromancer, then the mage and the rogue): folded into `players/fighter.md`.
- A focus is checked claim by claim, in a workflow step of its own before the players get it: what blocks, the exact moment, lists of exceptions from the code's callers. Each point has a place, the setting it needs, and one or two players: folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- Right after a door, `fading` misses the door's dissolve: wait it out before you report the picture: folded into `SKILL.md`.
- E acts on the faced cell; a blade lands on the cell in front and its front corners; a turn tapped inside a swing is lost, so wait 0.3 s after a swing (2026-11-27): folded into `SKILL.md`.
- Presets live in the core's flags file and in each feature's, and a wrong id boots anyway: folded into `SKILL.md`.
- Judge at the picture's own size, turn the hero before calling a layering fault on them, and press E on a lone cap: folded into `SKILL.md`.
- Read `open` before typing after the captions, and `keys`' `cell` before a look: folded into `SKILL.md`.
- Large reading text enlarges reading text, not menu rows: folded into `SKILL.md`.
- A console error is always replayed, with `errors` as its proof, and replay helpers stay in each replay's own folder: folded into `triage.md` and `.claude/workflows/pixelheim-playtest.js`.
- The code, not the focus, decides what is by design: folded into `triage.md` and `.claude/workflows/pixelheim-playtest.js`.
- Each player starts with what the last runs left unreached: folded into `players/*.md`.
- Captions move on by themselves: poll them, press no E: folded into `SKILL.md` and `players/french.md`.
- A foe six or more levels below the hero runs: fight presets keep within five levels: folded into `SKILL.md` and `players/fighter.md`.
- What a focus states as built is a verdict, not a finding: folded into `SKILL.md`.
- The Focus step checks levels, `--at` props, float triggers and a settled camera: folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- A lesson's claim about the game is checked against the code before it is folded into a page: folded into this page's intro.
- A run needs its model to itself (no ticket workflow and no `claude -p` on the same model and account; fewer players when the model is short), and stops when no player returned (2026-12-01): folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- After a talk, wait 0.5 s before E; a wild patch is walked over or picked with E (v0.424); the Next line fades in a fight and never sends a hero back; a foe at bay chases (2026-12-01): folded into `SKILL.md`.
- A focus judges no fault in a crop, spreads wind looks across a gust, names the look-alike that stays, puts each correction in every line that carries the point, takes words from the line that draws them, and gives cells rather than hold times: folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js` (its Focus step applies SKILL.md's checks since 2026-12-04).
- E in the opening jumps to the next caption: folded into `SKILL.md`.
- Summary verdicts are not drops: folded into `triage.md`.
- Opus stands in for Fable when Fable is out: folded into `SKILL.md`.
- The explorer and the French reader reach a dungeon's lower floors by map id: folded into `players/explorer.md` and `players/french.md`.
- The workflow frees its ports before Play, and a comparison sets Fable against Opus: folded into `.claude/workflows/pixelheim-playtest.js` (2026-12-04).
- The `fight` foe stands at its kind's level; a killing blow's float shows the blow's strength; a shooter closes in and bites (2026-12-02): folded into `SKILL.md` and `players/fighter.md`.
- The E wait counts play time, not commands; the hero walks six cells a second, so E waits until `cell` is beside the thing: folded into `SKILL.md`.
- Forest ground is walked; a talk's answers and a ledger's rows open with nothing chosen (the bounty board opens on its first notice); a blocked step beside a villager is the villager: folded into `SKILL.md` and `players/menus.md`.
- A caption that clears while still typing is cut (PIX-594): folded into `SKILL.md` and `players/french.md`.
- A focus traces a flag to its setters, checks a naming rule against its data, gives quest presets that play can reach, and leaves a motion finer than a look's grain to Tom: folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js` (2026-12-04).
- A summary observation that costs nothing is neither held nor dropped: folded into `triage.md`.
- The workflow keeps the Mac awake for the run and installs Pillow for the players' scripts: folded into `.claude/workflows/pixelheim-playtest.js` (2026-12-04).
- Back off from a foe in one hold of 0.5 s or more. A cornered foe fights within 3 cells and runs again past 3; one struck as it ran fights until 8 (v0.426). The Next line fades while any foe on the map hunts, for 3 s after, and a door ends the count (2026-12-04): folded into `SKILL.md`.
- A flag given twice counts once. `--taken`, `--follow`, `--ready` and `--talk-to` take one id; `--delivered`, `--seen`, `--hunted` and `--settlers` take a list. `--talk-to` needs an `--at` facing the teller. The villager ids are listed. An E on Sela or a bed can start a dream. A side story's find answers E since v0.430 (2026-12-04): folded into `SKILL.md`.
- A fault seen on the way is a finding even beside a verdict, and taste is a verdict. Triage judges a summary fault with a cited look as an S4 finding (2026-12-04): folded into `SKILL.md`, `triage.md` and `.claude/workflows/pixelheim-playtest.js`.
- A focus says where a `fight` foe's home is, gives a preset that crosses each threshold, names ids in every line, and says where a quoted line shows (2026-12-04): folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- The newcomer plays the night and plays until its looks run out, and judges talk boxes and plates only. The fighter fights packs within five levels, knows the preset's home, has a shake preset and reads the goblin's `flee`. The menu tester's skills preset runs at level 1, and lists keep their choice. The French reader has Iva's and Wren's ids and cells and a level-up from a hand-in. The explorer sends straight-sided blocks as seams (2026-12-04): folded into `players/*.md`.
- All five stay on Fable. The menu tester's comparison is answered without a run (2026-12-04).
- A marked move strikes its whole mark as the mark ends, and the body's path is not the blow. The words over a foe make way for the hero, and a pack shows one level tag. A row whose card says what it needs is one you can't use yet. Stats opens on the weapon's stat, and a tab switch chooses its first row. `start`'s picture counts only when read (2026-12-14): folded into `SKILL.md`.
- A focus says what a number counts, when and where a marked move's blow lands, each deed line's teller, an open path's turns, `wait:0.5` after an E that opens a screen, and each flow's preset (2026-12-14): folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- The Skills grid stops at its edges. The fighter knows how a foe notices, the new tricks' ids and the town's path. The explorer crosses into Saltmere with `--seen maren_tin` and has the City's doors. The French reader skips Maren's tin. The newcomer checks Morvax's dream line and the gold around a fall (2026-12-14): folded into `players/*.md`.
- Older runs live in lessons-archive.md, and each item seen but not sent gets an owner (2026-12-14): folded into this page and `SKILL.md`.
- All five stay on Fable (2026-12-14).
- A focus checks the screen a preset leads to against the preset's own hero, starts a field preset more than 5 cells from a camp, checks a start cell against camps, names a blink with its rate, carries a map's opening quest (`--hunted hollow_king` in the Deep), lays one wish for an owner's line, and puts an exception in every line that points at it (2026-12-15): folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- The budget allows for usage, so spend it; a caption is judged against its scene; the dawn scene's clock isn't the state's (2026-12-15): folded into `SKILL.md`.
- Triage reads both sides of a disagreement before calling it designed (2026-12-15): folded into `triage.md`.
- Owner lines are checked against the code (2026-12-15): folded into this page.
- All five stay on Fable (2026-12-15).
- A focus reads Linear's open issues on its points and names what each already covers (2026-12-17): folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- The harness kit follows the role's own stat: a rogue from level 5 shoots (2026-12-17): folded into `SKILL.md` and `players/fighter.md`.
- A tool line that blames a preset is checked against the preset's code (2026-12-17): folded into `triage.md`.
- The fighter steps clear of a foe's head before calling a mark missing, and knows what blocks sight, the gunner's range and the golem's reach. The explorer has Fenwick's ids, Greyhold's barricade, the south edge under the dock, and knows that hand-laid repeats are verdicts. The French reader reads the gate's line on the road (2026-12-17): folded into `players/*.md`.
- All five stay on Fable (2026-12-17).
