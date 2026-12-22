# Older playtest runs

The runs before 2026-12-18, moved here from `lessons.md` as newer runs came (on 2026-12-14, 2026-12-15, 2026-12-17, 2026-12-18 and 2026-12-22), newest first and unchanged. Every rule in them is folded into `SKILL.md`, the players' pages, `triage.md` or the workflow, and listed in `lessons.md`'s Lessons in force. This page is history: read it only to trace where a rule came from.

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

### 2026-12-14, v0.436.0 (the eleventh run: a focus on v0.433 to v0.435, all five on Fable)

**Players:** all five ran on Fable, with 70 looks each and no comparison. The focus covered v0.433 to v0.435:
- all: wayside moments, the pack's stats block and Odo's Home tab;
- newcomer: three questions (the stats block, a wayside moment, the Home tab), with two end sessions by preset, and the fall's wake line;
- fighter: the three new tricks (charge, swoop, mend), the named monsters' second act and the grudge;
- explorer: wayside moments by day preset, the square at dusk and on a festival, and the side stories' marks;
- french: the words of all of it;
- menus: the stats block, the Stats card, the Home tab, the bounty board with a grudge, and a wayside question's rows.

The Focus step made 24 corrections, each with a file:line. Claims wrong as given:
- "every region's foes have a trick": every region has a kind with one. Orcs, golems, mimics, smugglers and their gunner, goblin spearmen, turncoats and bowmen had none (combat.json:1598-1617; every one has a trick since PIX-644 and PIX-646);
- "the foe keeps your gold": it keeps the fall's toll, a tenth, at least 10 g (spoils.gd:425-429);
- "let a foe fell you": only a wild pack's foe takes the grudge, never the `fight` preset's (world_foes.gd:628-642);
- "named bosses": the fourteen named monsters, not Fafnyr. The Bone Abbot's act raises skeletons and has no mark;
- "on most days": 60 mornings in 100, once the Post has opened, never the day one was done nor the morning after;
- the square's groups gather at dusk and on a festival, not by day on a market day;
- SKILL.md:139 and menus.md:34 list Stats among the ledgers that open with none chosen. It opens on the weapon's stat (stats_screen.gd:118-124).

The roar's shake and the tooltips (mouse only) were left out of reach. Triage and its 9 replays ran on the workflow's default model (the parent's), and filing ran on Sonnet.

**Findings:** 51 sent. 40 held, merged into 34; 11 dropped (9 at the merge, 2 at a replay). Triage replayed 9 bugs: 7 were confirmed. The other 2 were seen again but dropped: one by design, one from a harness preset. Filed:
- S3, confirmed by replay:
  - PIX-632: on the Stats card, « Now: ATK » is one less than the block's ATK when a ring gives STR (menus). Skills.readout adds the bare stat (skills.gd:316, :320, :335), while StatBlock adds what is worn.
  - PIX-633: a boss's roar line shows seconds after the move it announces (fighter, french). elite_brain.gd:89-91 queues it in a one-line log behind the floor's card and the seen line.
  - PIX-634: a fight's lines show after the hero falls: the Hollow King's intro on the village square, and a grudge's gold-back line under the next wake line (fighter). Neither carries a map tag, so _drop_past keeps them (world_messages.gd:545-556).
  - PIX-635: the hero stops dead walking east past a person who stands one row up (explorer: Wat, then Rook). A villager's body reaches 6 px into the row below, and _past_body steps round 3 px at most (player.gd:285-299). Same kind as PIX-610.
  - PIX-636: the pine wood behind the mountain gate is a straight-sided block in the ash (explorer). It was last run's "seen but not sent", and was sent this time because explorer.md asked for it.
  - PIX-637: a ruled line runs the screen's whole width above the wood on the Saltmere road (explorer). It is the cliff's lip along overworld row 62.
  - PIX-638: the hint « Ignite: press 2 to use it. » names the wrong key once the skill is moved (menus).
- S3, judged:
  - PIX-629: Stats shows DEF twice, with two numbers (newcomer and menus, independently; new with PIX-626).
  - PIX-630: the workbench never says what a recipe needs (menus, two findings merged).
  - PIX-631: a « Beyond the tree » row says nothing until a point is spent (menus).
- S4: PIX-639 gathers 24 nits.
  - Three came back after done tickets: Hilda's portrait, a helmet with no face (PIX-405); the Alchemy nook's lone panel (PIX-614); the Journal's Feats page running past its end (PIX-614).
  - Three are kin of done ones: Odile's letter drawn as a tan sack (PIX-604), a place's card over a wayside person's « ! » (PIX-602), and the sea cave's floor 2 named floor 1 (PIX-608).

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (fable) | 65 | 10 | 7 (629; 6 nits) | 3 |
| fighter (fable) | 68 | 9 | 4 (633, 634 confirmed; 2 nits) | 4 |
| explorer (fable) | 69 | 12 | 12 (635, 636, 637 confirmed; 9 nits) | 0 |
| french (fable) | 67 | 6 | 5 (633 confirmed; 4 nits) | 2 |
| menus (fable) | 68 | 14 | 12 (632, 638 confirmed; 629, 630, 631; 7 nits) | 2 |

A merged finding counts for each player in it, so held plus dropped need not equal sent.

**False alarms, and the rule that stops each:**
- Four drops came from focus lines, against two last run. The Focus step checked claims but not these details.
  - "A charge bites the moment the stamp ends, before the beast has moved" (fighter).
    - The line: "Then it rushes the band in 0.22 s, biting whoever still stands in it".
    - Every mark strikes as its tell ends (telegraph.gd:13-17), and _rush strikes as the run starts (trick_brain.gd:697-711). The mark is the deadline.
  - "The wyvern comes down on the circle's rim, not in it" (fighter).
    - The line: "It drops, biting whoever is still in the circle".
    - It lands where it stops off the ring's middle, as a leap does (trick_brain.gd:742-746). The bite covers the whole ring.
    - Rule for both: SKILL.md says a marked move strikes its whole mark as the mark ends, and the body's path is not the blow. The Focus step says when and where each marked move's blow lands.
  - "Bram says nothing about the oilskin with --deed outfit:oilskin" (french).
    - The line: french "Bram with `--deed house`, `--deed rank`, `--deed outfit:oilskin` or `--deed catch:town_bridge`".
    - Bram has no outfit line; Harbourmaster Brin has one (npcs.json deedLines).
    - The same focus listed eight wayside news ids and named the tellers of only four. Six looks went on Bram for news he doesn't tell. The tellers: the dog and Nell tell sheep_loose, Mira bard_rhyme, Old Tomas stuck_cow, Ana granny_wolves.
    - Rule: the Focus step traces every `--deed` id to its teller's `deedLines`, and names the teller of each id it lists.
  - "Putting an item on takes its weight off the bar, while its row still says « 2 wt »" (newcomer).
    - The `all` line described the bar but never said what it counts. What you wear doesn't weigh (inventory_state.gd:315-316).
    - Rule: a focus that points at a number says what goes into it. Whether to say so without a mouse is Tom's call.
- Two drops came from harness presets, not the game:
  - "Dock shows 30 gold while the hero has 500" (newcomer). step_shop sets the gold without emitting gold_changed (harness_steps/screens.gd:182). The ledger presets do the same (:278).
  - "Workbench: the lit row « Craft Greater Health Potion » does nothing on E" (menus, dropped at the replay).
    - step_home owns the house but never fits the workbench (screens.gd:191-198), so trade.craft refuses without a word. menus.md's route sends the tester there.
    - The menu tester replayed it itself (s23) before sending it. Every workbench look under this preset is unreliable.
  - Rule: fix both presets (Tool). Until then, menus.md says so.
- One drop came from a page line: "Skills: the choice stops at the grid's edges while every list wraps" (menus).
  - menus.md:34 calls a list that doesn't wrap a finding. The Skills screen is a grid, and it stops at its edges (skills_screen.gd:406-424).
  - Rule: menus.md says a grid stops at its edges.
- One drop was a design rule that no page states: "The grudge foe in your face has no name and no level over it" (fighter, dropped at the replay).
  - The words over a foe fade while the hero stands under them (enemy_drawing.gd:232-249, PIX-469).
  - In a fight, a pack shows one level tag, on its nearest foe (world_foes.gd:270-276, PIX-340).
  - In every look the fighter cited, the hero stood above Barnaby or diagonally above him.
  - Rule: SKILL.md's Don't report says both. The pack-tag case is also a design question for Tom (Verdicts).
- One drop came from last run's "Seen but not sent" list: "An orc stands idle while a ranger's arrows fall short of it" (fighter).
  - 2026-12-04 left it as "a look next run" with no ruling, so the fighter sent it. This triage judged it a design verdict.
  - A foe notices the hero within 5 cells, on screen and in sight, from 1.5 s after an arrival (combat.json packs.noticeTiles, graceSeconds; world_foes.gd:548-560). A miss wakes nothing.
  - Rule: fighter.md says how a foe notices. Each "seen but not sent" item now gets an owner (this page's header).
- Two were judged:
  - "Village projects lists rows with prices that can't be funded, not greyed" (newcomer). The chosen row's card says what it needs. SKILL.md:142 covers greyed rows only. Rule: widen it to a row whose card says what it needs.
  - "Wording nits: the bounty card's last line and a role card's gender" (french). The present tense states the board's rule. The neutral rule (release.md:7) is for the player addressed as « vous », not for a class's card. Rule: french.md says so.

**Stuck or wasted looks:**
- Unread `start` pictures cost about 37 of 337 looks (11%): the fighter's about 20 sessions, the menu tester's 10 and the explorer's 7.
  - The focus's own presets asked for `wait:1` before each look, so a start picture there was useless and each session cost two looks.
  - The tool line "`start` without its picture" has been open since 2026-11-23. This was the run's largest waste.
  - Rule: SKILL.md:45 counts start's picture only when it is read.
- The E that opens a screen hushes the next E for 0.4 s. The newcomer and the menu tester each lost the board's "where" E.
  - SKILL.md:43 says so, but the presets' `keys "w, e"` didn't.
  - Rule: a preset that opens a screen with E ends in `wait:0.5`, menus.md:17's board preset too.
- The town walk from the inn to the board and the gate cost the fighter about 25 blind commands and two looks: the hall's door stands on the straight line.
  - The path it walked (a harness hero's Hamlet): from the inn's door at 50,12, down to 50,22, then left to 43,22 for the board. Then to 32,20, up to 32,11, right to 40,11, and up to the gate at 40,2.
  - Rule: a focus that sends a player across a map gives an open path's turns, not only its ends. fighter.md's fall check carries this path.
- The French reader also met Maren's tin talk before her deed lines (`--seen maren_tin` skips it). An E after Esc on the title reopened Options, since the menu keeps its choice.
- The newcomer spent three looks on days 11 to 13 at 28,35, hoping for a moment not dealt there. The focus's day 9 preset showed Gil at once.
- lessons.md is 139 KB. The menu tester read only its last run, its own lines and the Lessons in force. Every older run is folded. Rule: move the older runs to lessons-archive.md.
- The explorer read tools/flows.d/wayside_moments.txt for two more day presets: day 12 with `--wayside pedlar_hat:9`, and day 1 at `--town-tier 2`. The focus could list every flow a point has.
- The fighter's own poller hid idle foes and twice matched the wrong foe's bite, which cost two looks. A wrong direction key cost its second fall.
- Good habits:
  - The fighter timed every tell with `played` and `foes[].mode` (until.py): stamp 0.8 s, winded about 1.1 s, rest 5.0 s; lift 0.35 s, aloft 0.75 s.
  - The French reader's typo.py ran over 550 strings and flagged only the version number. It rebuilt the captions' times from states.jsonl when `text` put the footer first.
  - The explorer gave the City's door cells and ran 35 short sessions.
  - The menu tester replayed two of its own findings before sending them (s20, s23).
  - Every player stopped every session. No console error showed in any look.

**Checklist items nobody reached:**
- newcomer:
  - not reached: the reed errand and Vex, Iva, the sea cave, and a wayside moment in real play;
  - reached at last: the whole Night of Ash, Hilda's forge inside (from the shop preset), the post box and a delivery, and a fall in play with its WANTED notice.
- fighter:
  - not reached: the imp; the v0.433 kinds that share an old trick (frost_wolf, goblin_digger, cutthroat, hollow_guard, boneknight, shade; the wendigo only against one skill); the Bone Abbot's act; mage and rogue pack fights; a shooter against a melee role; the gold-back line in the field; and the board empty after a grudge kill;
  - reached at last: the elite's cleave measured and rolled through, the cleric, the necromancer against a bone pile, a skill against a faded foe, and the ranger at four cells.
- explorer:
  - not reached: the cow's and the crate's cells; the regions' wayside spots (no preset); Saltmere across the line; a river's whole bank; and Rook's and Fenwick's other answers;
  - the cliff road's rockfall opens at Maren's tin (gates.json cliff, step `tin`), so `--seen maren_tin` would have crossed into Saltmere;
  - reached at last: the inn's, the smithy's and the alchemist's doors, the sea cave's stairs both ways, the village in its ashes, the Deepwood line, and the pine block.
- french:
  - not reached: the Night of Ash and the dawn; a dungeon's floor 2; the mayor's ledger with Large text; « esquivé » and « Interrompu ! » (the third run running); and Bram's and Pip's grudge lines;
  - reached at last: Iva and Wren in the world (after three runs), the plain level-up from Iva's hand-in, Odile's letter taken with E, and the bank with Large text.
- menus:
  - not reached: the Language reload, Quit to title and back, Reduce motion judged in play, a chest while overloaded, the codex and the map with Large text by picture, and the Forge beyond one temper;
  - reached at last: the skills preset, the workbench, trophies and nook, Odile's answers, the bounty board with notices, and Hilda's Forge.

**Fable on every page (no comparison):**

| player | Fable, 2026-12-04 (v0.428) | Fable, 2026-12-14 (v0.436) |
|---|---|---|
| newcomer | 68 looks, 14 sent, 11 held | 65, 10, 7 (629). It played the night and into chapter 2 |
| fighter | 70, 10, 6 | 68, 9, 4 (633 and 634 confirmed). Drops: two focus lines, one unwritten design rule, one judged |
| explorer | 70, 8, 6 | 69, 12, 12 (635, 636 and 637 confirmed). No drop, the first time |
| french | 69, 8, 7 | 67, 6, 5 (633). One drop from the focus, one taste |
| menus | 69, 14, 11 | 68, 14, 12 (632 and 638 confirmed). One drop from its page, one from the preset |

- 40 of 51 held (78%, against 74% last run). 7 of the 9 replays were confirmed, and neither drop was a misread picture.
- The fighter's low share comes from the rules, not the model: both of its bugs were confirmed.
- **Verdict:** all five stay on Fable, and Opus stays the stand-in.

**Verdicts for Tom (from the summaries, not findings):**
- The stats block (newcomer, menus, french):
  - It reads at a glance. No word was cut in 7 looks, or with Large text, and the French fits.
  - « 9 +1 » shows the base and the gear's share. Both players were unsure whether it means 9 or 10.
  - The weight bar has no word, only a bag and « 13/87 ». The newcomer understood it.
  - Should worn gear's weight leaving the bar be said without a mouse (the drop above)?
- Wayside moments:
  - Noticed and understood at once (newcomer): Gil shows from 8 cells with his « ! » and cart, and about 10 s pass from E to the plate.
  - All six read well, at about 4 E presses each (explorer). Every French row fits (french).
  - None met the newcomer in real play: two mornings after the Post opened (the first night was Morvax's dream). It walked the Reach's west and east roads, the path to Saltmere, Saltmere and the square.
  - Rewards: Gil's hat is a 2 g thing that can't be worn, and the answer that gives nothing pays more XP, 8 against 5 (newcomer). The others are small for a level 10 hero, fine as flavour (explorer).
  - A row like « Prendre la carte au trésor (3 or) » reads as a price until the reply (french).
  - Grizzle waits about 10 cells from two orc camps. An Lv 5 orc stood beside the hero 6 s after it stepped aside (explorer).
  - Gil still waits with his « ! » at 23:09 in full dark, with no light on him, and the world map shows no marker for a moment (explorer).
  - Any move key closes a talk on a plain line, with no footer hint (explorer, judged designed).
- Odo's Home tab makes sense the first time (newcomer, menus): every card has the same four parts, greyed rows say « Cottage first », and bought steps go last as « done ».
  - « well rested for 5 fights more » uses a term a new owner hasn't met (newcomer).
  - Nothing on the tab names the house owned (newcomer).
- The fall and the grudge:
  - The newcomer understood the fall. The board says who Barnaby is, where he is and what he pays. Neither wake line says what kind of foe he is (newcomer, fighter).
  - Fun end to end (fighter). But Barnaby, a Lv 3 slime with 94 HP against a slime's 21, split into two Lv 3 Small Slimes, which with the pack felled the level 1 hero again.
  - A level 20 hero's grudge went to « Percival », a Bone Knight on the Vault's floor 5, for 15 g: not worth the trip.
- Tricks (fighter, timed by `played`):
  - Charge: fair. A step off the band's side or a roll was clean, and a yeti's charge took 14 of 144. The mammoth's band is wider and its charge took 16, but it is drawn no bigger than the hero.
  - Swoop: a fair tell, and standing in the ring cost 10 of 92. The wyvern is harsh for a ranger: bites of 14 to 19 plus poison, and a ranger who stood and shot fell in 11 s.
  - Mend: clear (green numbers, a white ring, a glow). It began 1.5 s in, with the hero beside the troll and not striking. One blow ended it.
- Second acts (fighter):
  - No move struck unmarked, and every boss bar is notched at half.
  - Greymaw's leap needs 2 to 6.5 cells, and his lunge and bites keep him on the hero. In three sessions past half it came once, only when kiting. A melee hero reads « now it springs! » and sees nothing new.
  - The Seam Warden's roof (14 of 106) and the Tidecaller's rain (4 of 82, nearly harmless) are fair.
  - The Hollow King's tiles (24 of 244) and gold rain are fair, but his room with two Bone Knights is brutal: a level 20 rogue fell in 7.6 s.
  - A roar's shake can't be judged in stills.
- The square (explorer): nothing wrong in four states. The festival reads as one (confetti, two tents, bunting, stalls cleared), but no words say it is a festival. « dusk » at 18:02 is lit like full day.
- Marks (explorer): all four answer E with a funny line. The spared oak's « little door » is a brown rectangle about 14 px across, and the oak looks like its neighbours.
- Captions (french): the first opening caption stays whole about 2.0 s and the next three 3.0 to 4.0 s. None was cut.
- A design question from a replay: when a pack's tag sits on the foe under the hero, no level shows anywhere in the pack, even on a grudge foe beside the hero. Passing the tag to the next foe would fix that.

**Seen but not sent (a look next run):**
- Morvax's first dream says "You dream of the mountain in the dark, and high on it a single lamp" over a forest camp (2026-12-04 newcomer s1 look-039; story.json:973 unchanged). The newcomer played the night this run, but no page asked for it: the second run unsent. Owner: newcomer.md.
- The newcomer's gold read 161 before the gunner's fight and 161 after « 17 gold lighter ».
  - The code takes the toll (upkeep.gd:260-265), and the fighter's fall took 10 of 30, so a kill likely paid in between.
  - Owner: newcomer.md reads `gold` right before and right after a fall.
- PIX-637's lip on the Reach's other straight rims (columns 0-1 and 94-95): the replay didn't look. Owner: explorer.md.
- An E cap stood over the hero beside the Tidecaller (PIX-633's replay, tide1/look-003), unchecked. Owner: fighter.md's route.
- From 2026-12-04, still unreached: the pond vivid blue under the storm, the crab's claws a dark blob without a lantern, the Next line gone in the sea cave's first room, « Petite Gelée »'s capital G, and Bram's « ! » on the first frame after Quest markers are turned off.
- Closed: the pine block (PIX-636) and the idle orc (a design verdict, above).

**Tool (lines for one play.py and harness ticket):**
- harness_steps/screens.gd:
  - `shop` and the ledger presets set the gold without emitting gold_changed (:182, :278), so the dock shows the old sum until a purchase;
  - `home --mode workbench` never fits the workbench (:191-198), so crafting there is refused without a word;
  - together they caused two drops and one replay.
- `start` without its picture (open since 2026-11-23): this run's largest waste.
- No preset or flow deals a wayside moment at a region's spot (deepwood 23,23, greyhold 13,29, frostgate 11,39 and 31,42).
- `--deed grudge` and `--deed house:improved` leave {name} and {improvement} unfilled (the Focus step steered round them).
- home_screen.gd:68-69: a refused workbench row returns "" instead of Economy.craft_refusal, so it says nothing. Play can't reach it today.
- Still open: `--foe-distance` leaves the hero facing up; Quit to title in a `--story` session; `keys` carries no `errors`; `keys` can't type « é »; `start` doesn't name the port's holder; `start` has no deadline; an unknown id still boots; a one-id flag given twice is dropped without a word.

**Rules to change** (the main session checks each against the code at bd529a87, v0.436.0, as it folds it in):
- SKILL.md:
  - Stats opens with a row chosen, and a counter's tab switch chooses its first row (:139);
  - a marked move strikes its whole mark as the mark ends, and the words over a foe make way (Don't report);
  - a row whose card says what it needs counts as one you can't use yet (:142);
  - `start`'s picture counts only when read (:45);
  - six more checks for a focus (:18);
  - lessons-archive.md (:14).
- lessons.md: older runs go to lessons-archive.md, and each "seen but not sent" item gets an owner.
- players/menus.md: Stats and the grid (:34); the board preset waits out the E hush; the workbench preset's limit; the route.
- players/fighter.md: the new tricks' ids, how a foe notices, the grudge and the town's path, and the route.
- players/explorer.md: `--seen maren_tin` for Saltmere, the City's doors, the rims, the route.
- players/french.md: `--seen maren_tin` for Maren, the title's remembered row, the neutral rule, the route.
- players/newcomer.md: the gap, Morvax's dream, gold around a fall.
- godot/scripts/harness_steps/screens.gd: the gold signal and the fitted workbench.
- .claude/workflows/pixelheim-playtest.js: the Focus prompt names the new checks. Models unchanged.

### 2026-12-04, v0.428.0 (the tenth run: a focus on v0.424 to v0.428, all five on Fable)

**Players:** all five ran on Fable, with 70 looks each and no comparison. The focus covered v0.424 to v0.428:
- newcomer: the first errand's reeds and Odile;
- fighter: the hit-stop, the shake, the killing blow, the roll through foes, the fleeing and cornered foe, the crowns, and the place card in a fight;
- explorer: the side stories' finds, rooms by night, Greyhold's yard, the storm, the jetty and the region lines;
- french: the side stories, the story captions and the new lines;
- menus: the Soundtrack row, the journal's Done line, the map markers and the deeds' rows.

The Focus step made 30 corrections, each with a file:line. Three claims were wrong as given:
- "hit-stop on crits and kills": every blow that lands stops, three frames, four for a crit, six for a kill (juice.gd:47-60);
- "captions stay until read": they move on 1.2 s after typing, or at their hold if that is later (cutscene.gd:434-435);
- "the camera shakes only on heavy blows": true only of blows the hero takes.

It left the sound and the feel of the hit-stop and the shake to Tom. Triage and the 7 replays ran on Opus, and filing ran on Sonnet.

**Findings:** 54 sent. They merged into 35 held and 13 dropped (12 at the merge, 1 at a replay). Triage replayed 7 bugs: 6 were confirmed and 1 was not seen again. Filed:
- S3, confirmed by replay:
  - PIX-608: messages show after their moment: « Quest accepted » after a night's sleep, a hand-in hint after the hand-in, a Mastery line 41 s after the kill (newcomer, french). world_messages.gd ask() puts the plate on show back at the head of the queue (PIX-486), so it comes back up across the night.
  - PIX-609: the Tidecaller's call says "the forest answers!" (fighter). elite_brain.gd:234-237 has one howl line for every elite that howls, so the Bone Abbot says it too.
  - PIX-610: a hero pressed against Sela's tent from the south can't step east along it (newcomer). Sela's body and the tent's hem make an inside corner. One step down frees the hero.
  - PIX-611: the Frostgate meets the Reach on a ruled line: snow stops dead on ash, and the cobbled road ends on a black dashed edge (explorer). Likely the "white dashed line across the Frostgate's snow" that 2026-12-02's triage saw and didn't send.
  - PIX-612: a sword drops with no question: X's "Press X again" is answered by Z, even after moving off the row and back (menus). The question is kept by row for 3 s, not by the key that asked nor by whether it still shows (inventory_screen.gd:746-772).
  - PIX-613: with Large reading text, the journal's Done line is below the fold and no key reaches it (menus). The list scrolls only to the chosen card (journal_screen.gd:416-422).
- S3, judged:
  - PIX-604: a side story's find is a small brown pouch on the ground: no oak, no glint, and E facing it does nothing (newcomer, explorer, french). A `glint` find is taken only by stepping on its cell (world_interaction.gd:90-91). The French reader pressed E about 60 times along the wood and never found Odile's letter.
  - PIX-605: a fight under the Deepwood's crowns can't be read (fighter). It came back after PIX-601.
  - PIX-606: Old Greymaw seen from behind is a featureless grey block, and the Seam Warden a dark smear (fighter).
  - PIX-607: the Vault's title card is drawn across the dragon while his punchline types (french).
- S4: PIX-614 gathers the nits (25 held findings, 26 lines in the issue). Three came back after done tickets:
  - the 200-character plate on the first night in Sela's tent (PIX-471);
  - the Furnish footer (PIX-571);
  - the dead E cap at the jetty's head (PIX-590, fixed before the head was two planks wide).

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (fable) | 68 | 14 | 11 (608, 610 confirmed; 604; 8 nits) | 4 |
| fighter (fable) | 70 | 10 | 6 (609 confirmed; 605, 606; 3 nits) | 3 |
| explorer (fable) | 70 | 8 | 6 (611 confirmed; 604; 4 nits) | 3 |
| french (fable) | 69 | 8 | 7 (608 confirmed; 604, 607; 4 nits) | 1 |
| menus (fable) | 69 | 14 | 11 (612, 613 confirmed; 9 nits) | 3 |

The cornered foe's drop counts for both the fighter and the explorer.

**False alarms, and the rule that stops each:**
- Two drops came from focus lines, against four on each of the last two runs. Both lines are about fleeing foes.
  - "A frightened orc walks back to the hero, runs, and walks back again, without end" (fighter).
    - The line: "A FLEEING WEAK FOE ... Start `--role warrior --level 11 --flags "fight --foe orc"` ... You should see `flee` on sight, then `homeward` once it is 8 cells off."
    - A `fight` foe's home is the cell it was put on, beside the hero (harness_steps/combat.gd:103, :120; world_foes.gd:116). So `homeward` walks it back to the hero, where it takes fright again. In play, a foe's home is its camp.
    - Rule: a focus that follows a foe home says where its home is. fighter.md says it too, and sends a fleeing check to a camp in play.
  - "A cornered weak foe follows a walking hero off the jetty and across the village, biting" (fighter and explorer; dropped at the replay).
    - The fighter's and the explorer's lines: a cornered foe "fights while the hero stands within 3 cells, and runs again, no longer hunting, once they back off past 3". That is true as built (enemy.gd:570-593), but neither line said how to back off.
    - Both players walked away in holds of 0.17 to 0.3 s, with waits between. play.py leaves about a tenth of a second between taps, so that pace is about a chasing foe's: the hero walks 95 px/s (player.gd:12), a chaser 55 (enemy.gd:20).
    - The replay's hero held `up:0.5` six times and was free within one command, with no hp lost.
    - The explorer wrote that the smuggler "walks about as fast as the hero". It walks at 58% of the hero's pace.
    - Rule: SKILL.md says to back off in one hold of 0.5 s or more, with no `wait`, before calling a foe one that never lets go. Whether a cornered foe should run again once it is out of its corner, instead of fighting on in the open, is a verdict for Tom.
- Three drops came from page lines that say too little:
  - "Village projects card runs to 14 lines" (newcomer).
    - newcomer.md:28 calls any box of more than about four lines a polish finding.
    - Tom dislikes message boxes over the world (SKILL.md:145), not a screen's card that fits its frame.
    - Rule: newcomer.md:28 names talk boxes and message plates.
  - "Storage barrel: when a row runs out, the focus lands on another item's row" and "Pack: R sorts the list but the focus stays on the row number" (menus).
    - menus.md's goal asks for screens that lose their focus, and no line says how a list keeps it when the list changes.
    - A list keeps the thing chosen, and falls to the row in its place once that row is gone (PIX-572, ledger_screen.gd:23-27). R sorts and chooses the first row (inventory_screen.gd:469-475).
    - Rule: menus.md says so, and says to read `focus` before the next E or X.
- One drop was a game rule that no page states: "E on the inn's bed takes 10 gold at once, with no question, even at 06:01" (newcomer).
  - A bed sleeps on one E (world_interaction.gd:119-121, PIX-246).
  - Sela's tent asks first only because an E on her may be the one that closed her talk (:226-235, PIX-486).
  - Rule: newcomer.md says so. Whether a bed should ask, or refuse by day, is Tom's call.
- One drop's reason doesn't hold: "No Next line in the sea cave's first room while every foe is idle" (newcomer).
  - Triage cited the 3 s fade after anything hunts (world_foes.gd:19, :621-622) and the crab camp outside the cave. A door ends that count (world.gd:557-558), so the crab camp can't explain it.
  - A foe hunting off screen in the room can: world_soundscape.gd:78-80 counts every foe on the map.
  - This is the second run in a row: 2026-12-02's explorer lost the line in s3 with no fight on screen.
  - Rule: SKILL.md:136 says the line fades while any foe on the map hunts, off screen too, and to look again 3 s later. The case itself goes under "a look next run".
- One drop broke a rule already written: "Craft: a recipe greyed for its skill level shows every need alike" (menus). SKILL.md:142 already covers it, and the card said "Smithing level 2".
- Five were judged weak or taste:
  - Vex's Craft tab opening on Antidote (newcomer). Its red-row part was kept.
  - The hero lost for a moment in the dark caves (fighter). Each picture caught one frame of the hit flash or the roll's trail. Rule: fighter.md says to look again 0.3 s later.
  - A biting smuggler drawn over the hero's head on the dark jetty (explorer). A foe a cell north overlaps the hero by its height, with the hero in front. Rule: explorer.md says that is the right order.
  - Camp fires burning in a downpour (explorer). The explorer called it "Tom's call" and sent it anyway. Rule: SKILL.md:118 says a doubt you would call taste or Tom's call is a verdict.
  - « rapporter » used for both the goal and the reward (french).

**Stuck or wasted looks:**
- Wrong or missing ids cost 5 looks and about 35 commands.
  - The explorer's line said "`--talk-to <giver id>`" and named no id; the French reader's line named all seven. The explorer and the menu tester each lost a look on `--talk-to odile` (the id is reach_odile).
  - The French reader lost 3 looks on wrong settler ids, plus about 35 blind walking commands looking for Iva and Wren on the square. `--settlers` puts them at their homes, town 13,7 and 38,4 (npcs.json). french.md gives neither those cells nor the ids (settler_iva, settler_wren).
  - `--talk-to` opens the talk wherever the hero stands (harness_flags.txt:109). Pike's talk opened 21 cells from him and Ola's at saltmere 16,2, so those pictures show no teller.
  - Rule: SKILL.md lists the villager ids and says to give `--talk-to` an `--at` facing the teller. The Focus step names an id in every line that uses it.
- Flags that take one id cost the explorer 3 looks.
  - "--taken maren_relics --taken odile_letters" kept only the first: a flag given twice counts the first time (harness_flags.gd:40-62).
  - The French reader's `--taken a,b` took neither quest: `--taken` takes one quest (features/side_stories/feature.gd:23-24).
  - Rule: SKILL.md says which flags take one id and which take a list.
- The newcomer's E loop after Sela's talk carried two E's into Morvax's dream. Rule: SKILL.md:43 says an E on Sela, on her price or on a bed can start a night and its dream, so read `open` after each one.
- No preset in the fighter's line gave a blow of 15% of max HP for the shake (juice.gd:57, player.gd:538-539), the second run in a row.
  - The fighter made one: a level 5 mage against the Seam Warden, 15 of 56 HP (26.8%).
  - Rule: fighter.md names it, and the Focus step gives a preset that crosses each threshold it asks about.
- `foes[].mode` reads `flee` for the goblin's run with the gold, where fighter.md:39 and playtest.md say `run`.
  - play_bridge.gd:168-172 names a foe's state before its trick when the foe isn't chasing or casting, and run_off() puts the goblin in FLEE (enemy.gd:854-857).
  - Rule: fix both pages.
- The skills preset failed the menu tester for the second run in a row.
  - A `--level 10` mage has already bought its tree up to tier IV (harness_boot.gd:280-290), and the next tier opens at level 11 (combat.json skillTierLevels). Its 3 points had nothing to buy.
  - A level 1 mage holds one of its first tier's three skills (hero_state.gd:61).
  - Rule: menus.md drops `--level 10`.
- The French reader's plain level-up never came: a level-1 warrior killed six slimes and about twelve small ones and stayed level 1.
  - That is as built: level 2 takes 46 XP (hero_state.gd:40-41), and a wild slime pays about 2 (8 XP times combat.json wildXpMult 0.25).
  - Rule: french.md takes the level-up from a hand-in worth 46 XP or more.
- The newcomer skipped the Night of Ash on hero creation's first-night row, to keep looks for chapter 1. A fair call for this focus, but no newcomer played the night this run. Rule: newcomer.md plays it unless the focus says otherwise.
- `start` costs a look: the menu tester's 18 sessions spent 18 looks on first pictures, and about 8 showed nothing new.
- The newcomer read "her line now names the tent" as Sela's talk, which still says "Ten gold for a bed and no questions". The Focus step meant the wake message (upkeep.gd:210-212). Rule: a focus says where a line it quotes shows (a talk, a question, the wake message).
- Good habits:
  - The fighter's scripts (fight.py, poll.py, until.py, hit.py, shift.py, crop.py) measured:
    - the hp lost per blow;
    - the cells a roll covers;
    - the shake's offset, against a look with `still`;
    - how far the body is thrown, against lamp posts.
  - The French reader ran its typography script over 443 strings, which flagged none. It timed every caption with 0.15 s polls. Its fixed detect.py, which handles a card joining `text` ahead of a caption, is in french-fable.
  - The explorer timed Pike's jar (13.4 s of 20) and compared its wind looks with a pixel script.
  - The newcomer played all of chapter 1 and into chapter 2, and logged every command with a timestamp.
  - Every player stopped every session.

**Checklist items nobody reached:**
- newcomer:
  - not reached: the Night of Ash (skipped by choice), Iva (in the Mirefen at 52,24 until she settles, npcs.json), Hilda's forge inside (not built yet: 120 g and 2 Wolf Pelts), and the sea cave past its second room;
  - reached at last: Wenna's letter handed in at Saltmere, the sea cave's second room, a fall, Old Hessa, all of chapter 1 and the Chapter 2 card.
- fighter:
  - not reached: an elite's cleave, the cleric and the necromancer, a shooter, a skill used against a trick, and a picture of the bone pile;
  - reached at last: the crab's guard, the skeleton's rise, the slime's split and the sea cave's pool at 15,25. It played six roles.
- explorer:
  - not reached: the inn's, the smithy's and the alchemist's doors, a dungeon's stairs, the village in its ashes, and Saltmere's and the Deepwood's map lines;
  - reached at last: the flame-barred doorway (on the fourth run), Greyhold's banners from the south and both steads (on the third run), floor 3 of the cellars, the sea cave and the ice cave, and the river's north bank from column 60 to 15.
- french:
  - not reached: Odile's find at the oak (PIX-604), a plain « NIVEAU SUPÉRIEUR » (the second run in a row), a dungeon's floor 2, and the ledgers with Large reading text;
  - Iva and Wren were reached only as talks opened by id. It is the third run in a row without seeing them in the world;
  - reached at last: hero creation with all seven roles, and floor 3 of the ice cave and of the sea cave (floor plates only).
- menus:
  - not reached: spending skill points (the preset problem above), hints, flashes and Clear warnings judged in play, the home's workbench, trophies and nook, a bounty board with a notice, a talk with answers to choose, and Hilda's Forge tab by picture;
  - reached at last: Vex, Salvage and Craft, and the whole route.

**Fable on every page (no comparison):**

| player | Opus, 2026-12-02 (v0.423) | Fable, 2026-12-04 (v0.428) |
|---|---|---|
| newcomer | 65 looks, 6 sent, 3 held | 68, 14, 11 (608, 610 confirmed). The furthest a newcomer has got |
| fighter | 64, 5, 3 | 70, 10, 6 (609). Drops: one from the preset, one from play.py's pace, one judged |
| explorer | 67, 10, 8 | 70, 8, 6 (611). It left two faults in its verdicts |
| french | 65, 6, 4 | 69, 8, 7 (608). One drop, judged taste |
| menus | 64, 9, 5, with 6 looks unused | 69, 14, 11 (612, 613). Its whole route reached |

- This is not a controlled comparison: another version and another focus.
- Fable sent half again as many findings (54 against 36), and a larger share of them held (about 74% against 64%).
- 6 of Fable's 7 replays were confirmed. The one that failed came from play.py's pace, not from a misreading.
- The menu tester was the comparison 2026-12-02 asked for. Back to back, Fable sent 14 and held 11, against Opus's 9 and 5, used its whole budget and reached its whole route. That answers the question well enough, and no extra run is needed.
- The explorer is the one page where Opus did as well. Fable left two faults it saw in its verdicts (see "Seen but not sent").
- **Verdict:** all five stay on Fable, and Opus stays the stand-in.

**Verdicts for Tom (from the summaries, not findings):**
- The reed errand (newcomer):
  - Fair in danger by day, tight in gold.
  - At level 1 the first trip took 27 s from gate to gate. Two patches gave 3 reeds. One Lv 3 skeleton cost 16 of 42 HP.
  - Gold: 130 after Slime Trouble and Odile. The newcomer sold 7 Forest Herbs to reach the inn's 150, and had 1 gold left, so no bed (10 g) until Vex paid 70.
  - The second trip, for Vex's 4th reed, found the day's third patch west of the Lv 4 wolves' camp. Two skeletons and a wolf chased a level 1 hero: not fair to a hero who stops to fight.
  - The first hour asks for 9 reeds (the inn 3, Vex 1, Hilda's "A Shield of Reeds" 3, Odo's store 2), against 3 patches a day.
  - The patches are small yellow tufts, easy to take for grass. The E cap shows only when the hero stands level with the patch and faces it (look-060).
- Odile is fun (newcomer).
  - Three short lines, a funny reply, about 35 s from her ask to the plate.
  - The cheese clue lands only if you have met Bram (the second run saying so).
  - She says "I'm going to go and see him" and stays put.
- Morvax's first dream runs about 17 s, with four captions, each whole for 1.2 to 1.9 s. None was cut.
- Sela's talk still says "Ten gold for a bed and no questions" while her bed is the tent. The price question and the wake message name the tent. The tent itself answers no E.
- An inn bed takes 10 gold on one E at any hour, 06:01 too. That is by design.
- The opening still has about 24 s without words between "Fifty years ago..." and "Tonight, the dragon woke up." (the third run measuring it).
- Combat (fighter):
  - HP lost per blow:
    - warrior 5 against an orc: 6 to 7 of 74;
    - warrior 8 against an orc pack: 5 to 6 of 98;
    - mage 5 against goblins: 2 to 3 of 56, plus poison and 2 gold a snatch;
    - warrior 10 against a troll: 6 to 9 of 144;
    - warrior 5 against Greymaw: 4 to 7 of 74;
    - mage 20 against Greymaw: 3 of 181;
    - rogue 6 against the Tidecaller: 7 of 69;
    - ranger 6 against the Tidecaller: 9 of 71;
    - paladin 9 against the Seam Warden: 9 to 12 of 108 (12 for the firebolt);
    - warrior 11 against an orc at bay: 3 to 5 of 152.
  - The shake for a blow taken fired only for a level 5 mage against the Seam Warden (26.8% of max HP). The view stood 4 px off its twin look with `still`. At-level bosses never cross 15% (the second run saying so). Tom may want a lower bar.
  - At their own level the bosses are long. A warrior 5 took Greymaw from 900 to 800 HP before falling at 13.9 s. A paladin 9 took the Warden from 2223 to 2128 before falling at 14.9 s. The Tidecaller has 1577 HP.
  - The roll passes through foes, bosses too, and the foe stays on its cell.
  - The killing blow carries the body about 40 px. With Reduce motion it falls where it stood.
  - The place card came back about 1 s and 5 cells after the first step, not on it. That is as built: a fight lasts 3 s past the last hunter (world_foes.gd:19, world_hud.gd:338-342).
  - Greymaw's Victory card sits just under the hero while the wolves from its howl still bite.
  - A cornered foe is released only by distance, so it fights on in the open while the hero stays close (fighter and explorer; the ground of PIX-597).
- Rooms by night (explorer):
  - The inn and the town hall read warm.
  - The keep reads dim and grey: the desk candle's pool is about one cell. That suits an abandoned hall.
  - Morvax's forge is the least warm: murky, with pale pools and no fire glow for a forge.
- The jetty by night is very dark, with no lamp (the second run saying so). Only the east boat's rope is plain at picture size.
- Side stories:
  - All seven asks are short and funny (explorer). In French they read well, in one voice, and the jokes land (french).
  - The French reader's doubts:
    - Gunnar's twist names Bergit, whom his ask never mentions.
    - Brann and Wren state a problem and never ask for anything.
    - Bertil's lines 2 and 3 both put the trolls on the oak's roots.
    - Mabel says « mort », and her journal says « creux ».
    - The one-item Next line reads as a result (« Lettre rapportée … (0/1) »), not an order.
    - « Rapporte selon votre choix » still doesn't say what either answer pays (the second run saying so).
    - Ola's and Gunnar's asks come after two lines of small talk (the second run saying so).
  - Rewards per answer, unchanged:
    - Odile: 25 g and 10 XP, or 60 g and 5 XP;
    - Brann: 40 g and 12 XP, or 120 g and 5 XP;
    - Bertil: 40 g and 15 XP, or 160 g and 8 XP.
  - Bertil has "felled every tree in this wood but one" in the middle of a dense forest, and his oak can't be told from the others (the second run saying so).
  - Pike's 20 s is fair: a clumsy walk used 13.4 s.
  - Bram asks for his quest in one cryptic line, after three lines of small talk (menus).
- Captions (french): none has been cut since v0.426.
  - Each stayed whole 1.05 to 1.35 s after typing, longer for short ones.
  - The bells_collar's 160-character line is the tightest: 4.95 s of typing, then 1.05 s whole.
- The explorer's other verdicts:
  - Greyhold's yard reads well.
  - Storm puddles are pale chips by day, as built.
  - The wind shows across a gust.
- The Soundtrack row, the journal's Done line and the map markers work as built (menus, french). '0/1' beside "Wisp brought" still reads half done (menus).

**Seen but not sent (a look next run):**
- The pine wood behind the mountain gate is a straight-sided block in the ash, its left edge ruled (explorer s25 look-001). The orchestrator read it, and the edge shows at picture size. It is the same kind of fault as PIX-611.
- Morvax's first dream says "You dream of the mountain in the dark, and high on it a single lamp" over a forest camp with tents and a telescope, with no mountain or lamp in view (newcomer s1 look-039). The orchestrator read it too, and it shows.
- The village pond stays vivid blue under the storm (explorer s20 look-001).
- The crab's raised claws are a dark blob in the sea cave without a lantern (newcomer look-053).
- A Lv 5 orc stood idle for 6 s with a level 5 ranger 4 to 5 cells off, after a missed arrow (fighter).
- « Petite Gelée » has a capital G, where other foes read « Gelée royale » (french, seen in the state only).
- The Next line was gone in the sea cave's first room (newcomer). Next run: after the door, take two looks 3 s apart and read `foes` for a hunter.
- Bram's '!' was still drawn on the first frame after Quest markers were turned off, and gone 1.5 s later (menus s2 look-010, look-011).
- Closed from 2026-12-02's list:
  - Sela's first-night line didn't repeat on a second paid night (newcomer, french).
  - The Frostgate's dashed line is PIX-611.
- Checked, not a fault: in PIX-609's replay the hero sat at 0/69 HP with no fall yet. The fall holds 1.2 s before the wake (world.gd:361-362).

**Tool (lines for one play.py ticket):**
- `foes[].mode` reads `flee` for the goblin's run with the gold (play_bridge.gd:168-172). Either report the trick's `run` there, or keep the pages as fixed.
- A one-id flag given twice, or given a comma list (`--taken a,b`), is dropped with no word in `errors`, unlike an unknown flag (harness_flags.gd:40-62). Warn about it, or let `--taken` take a list as `--delivered` does.
- `--talk-to` opens the talk wherever the hero stands. Bring the hero beside the villager, or say in the state that they are far.
- The run's venv has no Pillow. The Build step should install it with Playwright.
- The Saltmere start handed over at `played` 10.42, with the orc already fleeing (stitching, the second run in a row).
- Still open:
  - keep the Mac awake (`caffeinate`);
  - `start` without its picture;
  - an unknown id still boots;
  - `--foe-distance` leaves the hero facing up;
  - Quit to title in a `--story` session;
  - `keys` carries no `errors`;
  - `keys` can't type « é »;
  - `start` doesn't name the port's holder;
  - `start` has no deadline.

**Rules changed** (each claim checked against the code at efd0c691, v0.428.0, and again at 3136cf58, v0.430.0, as it was folded in; the pages cite v0.430's lines):
- SKILL.md:
  - the Focus checks: a `fight` foe's home, a preset that crosses each threshold, ids in every line, an `--at` with `--talk-to`, and where a quoted line shows;
  - an E on Sela or on a bed can start a dream;
  - back off from a foe in one hold of 0.5 s or more;
  - a flag given twice counts once; which flags take one id; the villager ids (`--settlers` takes short names, `iva,wren`, not the ids: the lesson as written listed it with them);
  - a fault seen on the way is a finding, and taste is a verdict;
  - the Next line fades while any foe on the map hunts, and a door ends the count (the lesson as written said a door starts it again);
  - a side story's find answers E since v0.430 (PIX-604);
  - stale lines fixed: player.gd:273, enemy.gd:413-414 and :1445-1447, world_hud.gd:568, and the at-bay sentence in the Focus checks (v0.426).
  - a cornered foe's 3 cells, and a struck one's 8.
- players/newcomer.md: play until the looks run out and play the night; the gap; the reed errand's numbers; the inn bed; talk boxes and plates only.
- players/fighter.md: the pack at level 5; a `fight` foe's home, and the jetty's smugglers by night for fleeing in play; the shake preset; look again after a flash or a roll; the goblin's `flee`; a route starting with what this run left; the shooter's and the killing blow's lines fixed (enemy.gd:733, :643-647, :1445-1447).
- players/explorer.md: a route starting with what this run left, and the pine block; straight-sided blocks are seams; a foe a cell north overlaps the hero by design.
- players/french.md: Iva's and Wren's ids and cells; a level-up from Iva's hand-in (run once headless at v0.429: 13,8 is open, and the hand-in leaves a level 2 hero under « Niveau supérieur »); Odile's find stepped on, or taken with E since v0.430; a route starting with what this run left.
- players/menus.md: the skills preset at level 1; lists keep their choice; a route with presets for the home, the bounty board and a talk with answers (Odile's at the hand-in, flow `side-odile-ask`: the lesson as written gave her offer, which has no answers).
- triage.md: a summary fault with a cited look is judged as an S4 finding.
- pixelheim-godot/playtest.md: the goblin's run shows as `flee`.
- pixelheim-playtest.js:
  - OTHER maps fable to opus;
  - the Build step installs Pillow, keeps the Mac awake (`caffeinate`) and stops any session left on the run's ports;
  - the Focus step applies SKILL.md's checks, this run's among them, and no longer offers a crop;
  - the Triage step judges a summary fault with a cited look, and gets each session's folder with its summary.

### 2026-12-02-opus, v0.423.0 (the ninth run: a focus on v0.422 and v0.423, all five on Opus)

**Players:** all five ran on Opus (`model: "opus"`), with 70 looks each and no comparison. It was the first Opus run for the fighter and the menu tester. The focus covered:
- v0.422's Soundtrack option;
- v0.423's side stories, the scenes staged in the world, the heavier blows, rooms lit by night, storm puddles, the jetty, the camps and the line between the Reach and the Mirefen.

The Focus step made 26 corrections, each with a file:line. It moved every point out of `all` to one or two players. It left the music, the new sounds and the feel of the hit-stop and the shake to Tom. Triage and the 5 replays ran on Opus, and filing ran on Sonnet. v0.424.0 shipped at 14:11, after the build (PIX-592: the first errand, and E on a wild patch).

**Findings:** 36 sent. They merged into 21 held and 11 dropped. Triage also counted 2 summary lines as drops. It replayed 5 bugs, and all 5 were confirmed. Filed:
- S2, confirmed by replay: PIX-594. French story captions clear before they finish typing (french).
  - story.json's holds are fixed seconds written for the English lines. Nothing sizes a hold from the line being shown (cutscene.gd `_line`, `_line_until`).
  - Four French captions never finish. One English caption doesn't finish either: dream_corners' waking line.
- S3, confirmed by replay:
  - PIX-595: resting in Sela's tent says "You sleep at the inn" (newcomer). The wording is in upkeep.gd rest_at_inn.
  - PIX-596: a roll into a foe carries it ahead instead of passing through (fighter). It depends on the setup, not on the role. The push comes from the foe's side: its move_and_slide, or enemy.gd _hold_off.
  - PIX-597: a Lv 4 smuggler on the jetty keeps chasing and biting a Lv 10 hero, though it has an open way off (explorer). `at_bay` never lets go once Packs.flight_step finds no step. 2026-12-01's verdict about a foe at bay asked the same question.
  - PIX-598: green pines meet snowy pines on a ruled line at the Reach's north rim (explorer; puny_terrain.gd snows_on). It shows plainly from the road at the mountain gate's foot (overworld 48,7).
- S3, judged:
  - PIX-599: a one-item goal reads as done as soon as the quest is taken: "Proof found", "Letter fetched", "Wisp brought" (explorer, menus). It covers every one-item deliver goal.
  - PIX-600: a side story's answer shows only in a Quest complete plate of three to five lines (french, explorer). It came back after PIX-571 and PIX-471.
- S4: PIX-601 lists 14 nits. Four came back after done tickets:
  - the place card over a boss's label (PIX-571);
  - the empty board's footer (PIX-571);
  - region names written over the Ashenreach's drawn maps (PIX-403);
  - the edges between the Reach and the Mirefen (PIX-587, v0.423).

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (opus) | 65 | 6 | 3 (595 confirmed; 2 nits) | 3, plus 1 summary line |
| fighter (opus) | 64 | 5 | 3 (596 confirmed; 2 nits) | 2 |
| explorer (opus) | 67 | 10 | 8 (597, 598 confirmed; 599, 600; 4 nits from 5 findings) | 1, plus 1 summary line |
| french (opus) | 65 | 6 | 4 (594 confirmed; 600; 2 nits) | 2 |
| menus (opus) | 64 | 9 | 5 (599; 4 nits from 5 findings) | 3 |

**False alarms, and the rule that stops each:**
- Four drops came from three focus lines, all three written by the Focus step itself. On 2026-12-01, four drops came from four lines.
  - "Odile offers her side story right after the dawn" (newcomer).
    - The newcomer's focus said she opens "only from the talk in which you take Maren's relics quest". It also listed "Ask Maren about the barred mountain gate" among the optional steps.
    - The Focus step checked the gate that reads the flag (progression.json:1299, opensAfter relics_taken). It did not check where the flag is set. Maren's tin hands over the relics quest together with the letters (questing.gd:245-247, since PIX-253).
    - Rule: a focus that says when something opens traces the flag to every line that sets it, not only to the line that reads it.
  - "Story cues and the opening play the Retro file under Orchestral" (french, menus).
    - The menus line said "orch_<slot>.ogg for Orchestral and music_<slot>.ogg for Retro", taken from tools/music_prep.py:66.
    - The opening's score and the story's cues are one file for both soundtracks. paid_music.json's `about` says so: a slot with only `tracks` plays the same in both, and each theme_* is written as music_theme_*.ogg.
    - Rule: a naming rule that a focus states is checked against every entry of the data it covers, and its exceptions are named.
  - "Ola's READY mermaid can't be handed in while First Catch is open" (menus).
    - The menus preset `--taken odile_letters --ready ola_mermaid` had no `--delivered ola_catch`.
    - The Focus step's own correction (a giver offers their first quest not done, quests.gd:31) went into the explorer's and the French reader's Ola presets, but not into the menu tester's. SKILL.md:18 already says a correction goes into every line that carries the point. The Focus step broke that rule itself.
    - Rule: a preset for a quest state flags every quest that state needs before it, so that play can reach the state.
- Three drops came from lines in the players' own pages:
  - "A killing blow's number shows more damage than the foe had left" (fighter). fighter.md:37 asks "Does the damage that floats up match the foe's health in the state?". The float shows the blow's strength (enemy.gd:1405-1407).
  - "The Turncoat Bowman stays in melee once you're close" (fighter). fighter.md:29 asks "Does it keep its distance?". A shooter closes in and bites once it is within reach (enemy.gd:695), and no foe backs off (enemy.gd:621, PIX-451).
  - "A talk's choice starts with nothing chosen, and E does nothing" (menus). menus.md:34 says "Something is always chosen". Two kinds of screen open with nothing chosen:
    - a talk's answers, where E waits until W or S has chosen one (dialogue_box.gd:181, PIX-215);
    - a ledger screen's rows, where the first E, W or S only chooses a row (ledger_screen.gd:28-31 and :147-151, PIX-486). The bounty board is the exception: its first notice is chosen as it opens (bounty_screen.gd:15).
- Two drops were game rules that no page states (newcomer):
  - Forest ground is walkable (world_tiles.gd:11). The hero walks under a canopy that clears round them (PIX-429).
  - Village projects opens with no row chosen. That is the ledger rule above.
- One drop was judged: a cell blocked by Rook standing on it (explorer). The newcomer's and the menu tester's summaries say the same: villagers wander between commands, so a blocked step beside one is often that villager. Rule: read `npcs` before calling a step blocked by nothing.
- One drop was already ticketed (PIX-590, the stun line's missing article). Players don't check Linear, so no rule changes.
- Two summary lines were counted as drops again: the newcomer's E lost after I, and the explorer's Next line fading in fights. triage.md:9 keeps verdicts out of the drops, but these two are observations that cost nothing, and the rule doesn't name those. Rule: triage.md names them too.
- The players caught these themselves and sent nothing:
  - the newcomer's two dead E's (it stood one cell short; see below);
  - the `--foe-left` preset's damage stacking into the first float (fighter);
  - the Next line fading in a fight (explorer, SKILL.md:136).

**Stuck or wasted looks:**
- The machine slept from 12:45 to 14:08. Every player's log stops at 12:45 and starts again at 14:08:
  - fighter s23's daemon.log shows `ERR_NETWORK_IO_SUSPENDED`;
  - the explorer's `keys` on the ice cave's stairs took 83 minutes to return.
  - 2026-12-01's three-hour `start` was likely the same thing.
  - Rule: the workflow keeps the Mac awake for the whole run.
- The newcomer lost four E's on the Rusty Sword (s2).
  - It sent them in four separate `keys` calls, right after Odile's talk. The game stands still between commands, so each E landed inside the talk's 0.4 s wait and started it again (screen.gd:118-123), as SKILL.md:43 describes.
  - I starts no wait of its own: world.gd:259-263 starts one only after an E that opens a screen.
  - 2026-11-27's drop "the first E on the Leather Cap didn't equip it" was likely the same.
  - Rule: SKILL.md:43 says the wait counts play time, not commands.
- The newcomer blamed two dead E's on short taps that didn't turn the hero, and proposed "hold 0.3 into a thing before E". The code doesn't support that, so the hold rule is not folded:
  - The code turns the hero on the first tick of input (player.gd:265).
  - In s7 the hero started at town 43,23, one cell short of the cell that faces the board (flows.txt:579 uses 43,22). `up:0.3` walked it there.
  - The hero walks about six cells a second (player.gd SPEED 95 px; cells are 16 px). From a cell's middle, 0.1 s crosses one cell line, and 0.2 s can cross two.
  - Rule: SKILL.md:47 gives the pace, and E waits until `cell` is the one beside the thing.
- The explorer's two north-rim `--at` cells (overworld 50,2 and 57,4) were ridge cells, and the harness shoved the hero off them. The replay found that the road at the mountain gate's foot (overworld 48,7) shows the rim. The Mirefen's blocked cells cost the explorer about 8 blind `keys` calls.
- At the jetty by night, `start` handed over at `played` 10.63, and a smuggler had already struck the hero (explorer, triage). Wild foes act while `start` waits for the maps beside to be stitched.
- The menu tester left 6 looks unused while the skills preset, Vex, Salvage and Craft were still unreached, against SKILL.md:45. About 8 of its looks went on `start`'s first pictures, and talking to wandering villagers needed a chase helper.
- The newcomer's caption filter hid the dream's first caption. The French reader's 0.15 s polls caught every cut caption.
- Good habits:
  - The fighter's scripts (fight.py, dmg.py, until.py, crop.py) read `keys`' state, so timings and hp cost no looks. It gave the hp before and after every blow that cost 15% or more.
  - The French reader timed each caption with 0.15 s polls (detect.py), which found the run's S2. Its typography check ran over 512 strings and flagged none.
  - The menu tester measured Reduce motion in changed pixels: 558 px with it off, 0 with it on.
  - The explorer measured luminance (lum.py), and timed Pike's jar: 9.2 s of its 20.
  - Every player kept a logging wrapper and stopped every session.

**Checklist items nobody reached:**
- newcomer:
  - not reached: the sea cave past its first room, Hilda's forge inside, Iva, Old Hessa, Wenna's letter hand-in, and a fall;
  - the third optional step can never show (see Tom's verdicts below);
  - reached at last, on the fourth run: two quests outside the village handed in (Slime Trouble, and Letters in the Old Oak).
- fighter:
  - not reached: the crab's guard, the skeleton's bone pile, the slime's split, and the sea cave's pool at 15,25;
  - reached: all seven roles, the ghost's fade with a skill on it, the wolves' and the goblin's tricks at level 5, the paladin against the bowman, a level 20 mage's keys 5 and 6, a pack escape, and the fall.
- explorer:
  - not reached: a flame-barred doorway (the third run running), Greyhold's banners from the south and the steads at 32,24 and 71,23 (both the second run running), a dungeon's floor 3, and a whole river bank;
  - reached at last: a dungeon's floor 2 (the ice cave's Frozen Lake) and the Reach's north rim.
- french:
  - not reached: Iva and Wren (the second run running), a dungeon's floors 2 and 3, hero creation, and a plain « NIVEAU SUPÉRIEUR »;
  - reached: the bounty board, the sea cave's floor card, « Interrompu ! », the Soundtrack row, all seven side stories (with both branches of the three choices) and all seven story moments.
- menus:
  - not reached: the skills preset, Vex, Salvage and Craft;
  - reached: Reduce motion judged in play (its page's first item), the Soundtrack kept across a Language reload, and a rebind used in play.

**Opus on every page (no comparison):**

| player | Fable, 2026-11-27 (v0.408) | Opus, 2026-12-02 (v0.423) |
|---|---|---|
| newcomer | 70 looks, 16 sent, 14 held | 65, 6, 3 (595 confirmed). Drops: 1 from a focus line, 2 from rules no page stated |
| fighter | 68, 10, 5 | 64, 5, 3 (596 confirmed). Both drops came from fighter.md lines |
| explorer | 70, 11, 9 | 67, 10, 8 (597 and 598 confirmed). Its best held share on record |
| french | 69, 9, 8 | 65, 6, 4 (594, the run's S2, confirmed). One drop from a focus line, one already ticketed |
| menus | 70, 16, 15 | 64, 9, 5. Two drops from focus lines and one from menus.md; 6 looks unused |

- This is not a fair comparison: it was another version, with a heavier focus and other rules.
- Opus sends fewer findings than Fable (36 against 62) and fewer nits, and a smaller share of them holds (64% against 71%).
- What Opus sends is solid. All 5 replays were confirmed, and 9 of its 11 drops trace to a focus line, a page line or a rule no page stated, not to its own judgment.
- Opus measures well: hp per blow, caption timings, changed pixels, luminance.
- The menu tester fits least. It sent the fewest findings against what was Fable's best page, and left looks unused.
- **Verdict:** the players stay on Fable, the tested default, and Opus can stand in on any page. The comparison worth running next is the menu tester on Fable against Opus, where the gap is widest. That needs the workflow's OTHER to map fable to opus.

**Verdicts for Tom (from the summaries, not findings):**
- The first chapter:
  - The relics quest comes with Maren's tin (questing.gd:245-247). So the optional step "Ask Maren about the barred mountain gate" (relics_taken, PIX-170) is always met: it never shows, and its elderHint is never said.
  - Odile opens right after the dawn.
- Odile is fair, short and charming (newcomer, menus).
  - The cheese clue doesn't point to Bram from anything the players saw, but the answer button names him.
  - The oak's glint can't be seen from one cell away at the picture's size (newcomer s1 look-029). The newcomer found the oak from her line and the journal's.
- The opening has about 23 to 25 s without words between "Fifty years ago..." and "Tonight, the dragon woke up." (newcomer, menus; it was 24 s on 2026-12-01). "E next" shows during that stretch, and the menu tester's E there skipped the dragon line.
- Morvax's first dream runs about 14 s with three captions, and reads well (newcomer). Every new scene's captions stay whole only 0.15 to 1.2 s, against the opening's 1.8 to 3.6 s (french). PIX-594 covers the cut ones.
- The first errand:
  - The inn takes all 3 reeds, then Vex at once asks for a 4th from the same marsh.
  - The arrow led a level 2 hero past the Lv 6 ghosts' camp twice (newcomer, the third run running).
  - v0.424 (PIX-592) moved the ghosts deep into the marsh's west after this build. The next newcomer judges the errand afresh.
- Combat (fighter):
  - Numbers in a crowd stand beside their own foe, and the hero's own numbers beside the hero (PIX-586 holds).
  - The shove didn't show on a chasing orc at +0.15 s: 1 to 2 px, against 18 expected. The shove adds to the foe's own walk (enemy.gd:410-411), so its feel is Tom's.
  - The killing blow reads well, with the body about 38 px along the blow. With Reduce motion it falls where it stood.
  - The swing arc is visible but close to the body. With a staff under Reduce motion it is only a faint curve on sand.
  - The shake for a blow taken fired only for a level 5 mage bitten by a Lv 6 ghost (16 to 20% of max HP a bite). Every other blow cost under 9%. Tom may want a lower bar.
  - Greymaw's fall shows the white flash, the card, "+40 XP", gold going 30 to 160, and "Boss slayer +10%".
  - Every tell read at a glance: the cleave's band, the bowman's glow and arrow, the wolf's crouch, Greymaw's howl and the goblin's coin sack.
- Side stories:
  - Ola is short and funny, and her twist lands (explorer, menus).
  - Bertil is long for a side errand. Two Lv 8 trolls took about 30 swings and 97 of 180 HP at level 12. Neither answer says what it pays ("Pays as you choose"), and "the old oak" can't be told from the other trees.
  - Pike's 20 s is fair: the explorer used 9.2 s.
  - In French all seven keep one voice (« vous »), with three questions and four twists. Ola's and Gunnar's asks come after two lines of unrelated small talk.
  - Rewards per answer:
    - Odile: 25 g and 10 XP, or 60 g and 5 XP;
    - Brann: 40 g and 12 XP, or 120 g and 5 XP;
    - Bertil: 160 g and 8 XP, or 40 g and 15 XP.
- The Soundtrack works from the title and from the pause menu, and is kept across a Language reload and Quit to title. In play, the first switch took 1 to 4 s of play before `music` changed (menus), as built.
- Night and weather (explorer):
  - The jetty reads as two planks, with piles on both sides and three boats. It has no lamp.
  - The inn by night is warm, with three candlesticks and darker corners. In the keep, the desk candle's pool is small.
  - Storm puddles are pale slate on dark wet ground. Their dashes' drift can't be seen in two looks a second apart: they move 0.8 art px a second (puddles.gdshader:54). Drying puddles read a bit like grey chips on sand.
  - The Vault's suits of armour look much like the Bone Knights.
- Regressions checked by the menu tester: Hilda's tab strip is one row (PIX-565), and the Stats header counts down as points are spent (PIX-542).

**Seen but not sent (a look next run):**
- Sela's first-night line ("You're paying now... Half.") showed again on a second paid night (triage, in a preset session; not checked in the code).
- A white dashed horizontal line across the Frostgate's snow above the rim (triage, in PIX-598's second try).
- The Next line was gone in the explorer's s3 with no fight on screen. A foe alerted off screen may explain it.

**Tool (lines for one play.py ticket):**
- Keep the Mac awake for the run with `caffeinate` (a workflow change).
- `start` lets play run while the maps beside are stitched (`played` read 10.63 at the jetty), and wild foes act in that time. Hold them until the handover, as `fight` does (PIX-435), or say in the first state how much play passed.
- With `--foe-distance`, the fighter's hero faced up at the first look, though harness_steps/combat.gd:122 faces it right. Find what turns it.
- In a `--story` session, Quit to title lands in town with no title screen, and the scene doesn't play again (french).
- `keys` carries no `errors` (the fighter's first script crashed on that).
- Still open from earlier runs: `start` without its picture, `keys` typing « é », an unknown id booting anyway, `start` naming the port's holder, and a deadline for `start`.

**Rules changed** (each claim checked against the code at bdece7ce, v0.424.0, and again at v0.425 as it was folded in):
- SKILL.md:
  - a `fight` foe stands at its kind's level, not its region's;
  - a wild patch also answers E since v0.424;
  - the 0.4 s E wait counts play time, not commands;
  - the hero walks about six cells a second, and E waits until `cell` is beside the thing;
  - a caption that clears while still typing is a bug;
  - the don't-report list gains forest ground, screens that open with nothing chosen (the bounty board is not one: the lesson as written listed it), the killing blow's float, and villagers in the way;
  - the Focus checks gain flag setters, naming rules checked against the data, reachable quest presets, and motions finer than a look's grain;
  - the models line records Opus on all five pages.
- players/fighter.md: the foe's level, the shooter's line, the killing blow's float, and a route starting with the crab, the skeleton and the slime.
- players/menus.md: screens that open with nothing chosen, and a route starting with the skills preset, Vex, Salvage and Craft.
- players/newcomer.md: the gap after two outside quests, patches picked with E, and the marsh's camps since v0.424.
- players/explorer.md: the route's leftovers and a rim cell that works, forest ground, and reading `hp` and `foes` at the first look.
- players/french.md: the route's leftovers, and captions timed with 0.15 s polls.
- triage.md: a summary observation that costs nothing is neither held nor dropped.
- Not changed yet:
  - pixelheim-playtest.js: the Build step keeps the Mac awake (`caffeinate`) and frees the run's ports (carried over from 2026-12-01); the Focus step gets the new checks, and loses "a crop" at line 105 (carried over from 2026-12-01); OTHER maps fable to opus.

### 2026-12-01-opus, v0.421.0 (the eighth run: a focus on v0.417 to v0.421, three players on Opus)

**Players:** the newcomer, the explorer and the French reader ran on Opus, with 70 looks each and no comparison. The Fable run of all five players, earlier the same evening, was lost to the usage limit in its first minute (the entry below). Opus stood in through the workflow's `model` option. The focus covered v0.417 to v0.421, split by player, and the players also judged v0.409 to v0.416's fixes when they met them on their routes. The Focus step made 33 corrections, each with a file:line. Two points belonged to Tom, not to any player:
- the key-art loading picture, which play.py's local build doesn't carry (tools/keyart.sh makes it only in CI);
- v0.421's silent passed lines, a sound change.

Triage and the 6 replays ran on Opus, and filing ran on Sonnet.

**Findings:** 33 sent. They merged into 18 held and 14 dropped. Of the drops, 10 were on judgment, 2 came from replays, and 2 were summary verdicts that triage counted as drops. Triage replayed 6 bugs. 4 were confirmed, none was flaky, and 2 were not seen again: in both, the game worked as built. Filed:
- S3, confirmed by replay (all four fixed in v0.423, so their file:lines are v0.421's):
  - PIX-586: in a file of orcs, a damage number stands on the orc above, and the hero's red number lands on a foe's body (newcomer). It came back after PIX-571. world_fx.gd step_aside has no fallback when another foe blocks the spot, and the hero's numbers never go through it.
  - PIX-587: ruled straight edges where the Reach meets the Mirefen, and the river's west end is cut square (explorer). PIX-571 fixed only the east head, and its test (test_map_files.gd:168) checks from column 80 only.
  - PIX-588: a small sea-cave pool is filled with a checkerboard (explorer). dungeon.gdshader's Bayer threshold dithers a pool that never gets past the 0.66..0.84 band.
  - PIX-589: Saltmere's crabs pile up on their camp fire (newcomer). It came back after PIX-566 in a new form, with the foes beside the fire instead of in it. The fire is kept off the pack's cells but not off the cells beside them, and packmates can share a cell.
- S4: PIX-590 lists 14 nits.
  - 10 are the French reader's: « PgUp » and « PgDn » left in English, « Ensuite » against « À suivre », two missing articles, « messager », « Ancrez- / vous » split over two lines, the map's list ending on a half row, Vex's shop named two ways, Joss reading out the cost column, and an E cap over the hero after Bram.
  - The fishing cap hidden behind the Next plate (newcomer, explorer).
  - Wren's line said twice (newcomer).
  - A ruled square of dark grass by the river's east head, and dead trees across the mountain gate's torch (explorer).

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (opus) | 69 | 13 | 4 (586, 589 confirmed; 2 nits) | 10 (8 findings, 2 summary verdicts) |
| explorer (opus) | 68 | 9 | 5 (587, 588 confirmed; 3 nits) | 3 |
| french (opus) | 64 | 11 | 10 (10 nits) | 1 |

**False alarms, and the rule that stops each:**
- Four drops came from focus lines. On 2026-11-27, none did.
  - "Frostgate's road edge carries a dotted checker row" (explorer). It showed only in a crop. The focus said "no checker: judge it in a crop of the road's edge", which goes against SKILL.md:117. Rule: a focus never asks for a fault to be judged in a crop. A crop can show whether a subtle effect is there, for a verdict. A fault that only a crop shows is Tom's.
  - "The Mirefen's reed bed doesn't sway" (explorer). The focus said "compare a pair of looks about a second apart". But the wind comes in gusts that roll across the land about every 11 s (wind.gdshaderinc:20: sin(time × 0.55), cubed), and a reed bed moves 2 px at most (SWAY_REEDS). So a pair of looks during a lull shows nothing. Rule: looks at the wind are spread across a gust (four looks 3 s apart), or the wind is left to Tom.
  - "Foes far below a level-10 hero chase and bite" (explorer). Triage replayed it five times. The focus said "the night's pirates (Lv 4) and skeletons run from a level-10 hero", and SKILL.md:18 says the same. In the code, a fleeing foe that has no step left, or is struck as it runs, turns at bay and chases until it gives up (enemy.gd at_bay, :566 and :841; PIX-251). The player's looks, seconds apart, caught only `chase` and `bite`. Rule: SKILL.md names the at-bay exception, and a player polls `foes[].mode` in short steps before saying a foe never took fright.
  - "The Enter cap is spelt two ways on hero creation" (newcomer). The newcomer's line said "Begin's key cap reads ENTER in capitals" and stopped there. The Focus step's correction that footer caps keep their case went into the French line only, and the French reader judged the same pair correctly. Rule: a point that changes one of two look-alike things names the one that stays the same, and a correction goes into every player's line that carries the point.
- Four drops were game rules that no page states (newcomer). Rule: SKILL.md gets all four.
  - "The Next line drops Maren's dig before it is done." The Next line names the first unmet step after the furthest one met, so a hero who runs ahead is never sent back (main_quest.gd:14). Taking Sela's quest met a later step.
  - "The Next line is gone while foes are near." It fades out during a fight, except on the Night of Ash (world_hud.gd:531, PIX-507).
  - "The marsh reed the arrow points at can't be gathered." A wild patch is picked by walking over it, and it has no E cap (gathering.gd:4). The newcomer spent 6 looks pressing E beside one (look-051 to look-056). That cost it the second quest outside the village, for the third run running.
  - "E does nothing in the pack right after a talk." Triage replayed it three times. After a talk closes, E, Enter and J do nothing for 0.4 s, and each press inside that wait starts it again (screen.gd:40, hushed at :118, PIX-486). play.py's taps come about a tenth of a second apart (play_bridge.gd TAP_TICKS), so `i, e, e, e` never acts.
- Two drops were judged too weak. Both stretched the focus's name-card line: the chapter card over the hero (a full-screen title, not a place's card), and the forest's card over half a slime's level tag (newcomer). The look-alike rule above covers both: a point says what it doesn't cover.
- One drop was by design: Sela's tent offering "a bed" in the Ashes is her tent's 10-gold rest (newcomer).
- One drop was correct French: in « La Course au fromage », a title that opens on a definite article capitalises the noun after it (french). Rule: french.md says so.
- Two summary lines were counted as drops: the Lv 6 ghosts on Marsh Reed's way (a fairness verdict, below), and the dawn clock with the Shift hint (no picture; the clock has been a tool line since 2026-11-23). So the newcomer's 10 drops are really 8. Rule: triage.md keeps summary verdicts out of the drop count.
- Three more focus claims were wrong. The players saw through all three and sent none of them:
  - The bars' short names. The focus said "Mana or Energy" (« Mana ou Énergie »). On screen the bars read MP or EN (« PM », « EN »): create_screen.gd:358 takes them from Skills.resource_label, not from the STAT names in the table beside it. The 2026-11-23 rule (take words from the code's callers) slipped again.
  - The lighthouse. The focus said that without the routes "it stands dark". Without them there is no lighthouse at all, only sand (explorer s03, look-001).
  - The stump. The focus said "up:0.2, left:1.2 passes clear above it". In play.py, up:0.2 moved the hero a whole row, onto the stump's own row, and the hero stopped there twice (explorer). A flow's `--walk` counts cells, while a play.py hold counts time. Rule: a focus gives the cells to stand on, not hold times.
- Greyhold's banners had no cell in the focus. From the north they hang behind the Next plate, so the explorer could not judge them. The existing rule that each point names a cell already covers this.

**Stuck or wasted looks:**
- Ports. The stopped Fable run's play.py sessions held ports 8710 to 8750 until their 30-minute idle stop at 20:25. The workflow gives ports by player index (`8710 + i * 10`), so the three Opus players got 8710, 8720 and 8730, which the stopped run's newcomer, fighter and explorer still held. Each player waited 4 to 5 minutes without touching them, which was right (newcomer log: start refused at 20:21:17, answered at 20:25:55). Rule: the Build step stops any session left on the run's ports before Play.
- One `start` never answered (newcomer s5, Saltmere), from 20:57 to 23:51. The same start answered in 12 s on retry. `start` asks for the game's hello up to 300 times, each with `call`'s 600 s timeout (play.py:200-206), so it has no deadline of its own. The machine may have slept.
- Marsh Reed held the newcomer for 6 looks (above). No other step held it for more than six looks. It read every caption by polling `wait:0.6` and lost none to an E.
- Unread start pictures: the explorer's starts for cell tests (the stump), and five of the French reader's (s9, s10, s11, s15, s16). The tool line from 2026-11-27 is still open.
- The explorer saw floor 1 of three dungeons, with no stairs in reach. In the ice cave, Lv 10 Yetis stood on both ways on, and in the cellars a mob closed in. Its page gives no floor ids or stair cells. Its sense that the three floor 1s share one layout doesn't hold in the maps: the cellars and the shafts share 2 of 32 rows. The Mirefen's pools blocked its walk west to the rim. In the maps, open ground near the rim is rare: Saltmere's jetty head (saltmere 31,31, two rows from the edge) and Blackiron's ash at column 2 (blackiron 2,11).
- The French reader used 64 of its 70 looks while Iva, Wren, the bounty board and a dungeon's lower floors were still unreached. Its walker got stuck on tents and stalls.
- Good habits:
  - Every player kept a logging wrapper.
  - The French reader's show.py checked 705 strings over 855 states, with no console error.
  - The explorer measured the sway in changed pixels (108, 486 and 270 px in 0.8 s, and 0 with `still`) and the beam's angle at five moments.
  - The newcomer timed every caption and message.

**Checklist items nobody reached:**
- newcomer:
  - a second quest outside the village handed in (the third run running; this time the walk-over rule stopped it);
  - the sea cave past its first room;
  - Hilda's forge inside;
  - Iva;
  - of the older fixes, floats behind an open screen.
  - Reached at last: Old Hessa, Saltmere (by preset), Wren's quest in the Ashes, and a fall again.
- explorer:
  - floors 2 and 3 of any dungeon (the third run running);
  - the Reach's rim (the third run running);
  - a flame-barred doorway (the second run running);
  - Greyhold's banners;
  - the steads at 32,24 and 71,23.
  - Reached at last: the ice cave's floor 1, the hall and shop doors, and a whole river bank (the south bank from column 89 to 0, then over the line into the Mirefen).
- french:
  - a dungeon's floors 2 and 3;
  - the bounty board (empty until a relic comes home);
  - Iva and Wren.
  - Reached at last, every item 2026-11-27 left: Joss, « NIVEAU SUPÉRIEUR », « Interrompu ! », « esquivé », Maren and the dawn, and Odo's counter and the works board. It also reached the bank with Large reading text, the Codex and Old Hessa.

**Opus, standing in for Fable (no comparison):**

| player | Fable, 2026-11-27 | Opus, 2026-12-01 |
|---|---|---|
| newcomer | 70 looks, 16 sent, 14 held | 69, 13, 4 (586 and 589 confirmed). 8 findings dropped: 4 game rules no page stated, 1 focus line, 2 weak, 1 by design |
| explorer | 70, 11, 9 | 68, 9, 5 (587 and 588 confirmed). All 3 of its drops came from focus lines |
| french | 69, 9, 8 | 64, 11, 10. One drop (correct French), and every item the last run left was reached |

- This is not a fair comparison: it was another version, with another focus and other rules.
- Opus did the focus's measuring well: captions timed to the tenth of a second, the sway in pixels, and the beam's angle over time. Together the two Opus players confirmed all 4 of the run's S3s.
- Most of the Opus newcomer's drops trace to rules that no page stated. They are added now.
- **Verdict:** the players stay on Fable, the tested default. Opus is a sound stand-in when Fable is out (`model: "opus"`). Its French run is the best on record: 10 of 11 held and every gap closed. Sonnet's comparisons are settled, so the next comparison worth running is Fable against Opus: the workflow's OTHER should map fable to opus.

**Verdicts for Tom (from the summaries, not findings):**
- The title: the newcomer called it "lovely". Windows were lit by 29.7 s (19:02), the lamps by 44.7 s, and the folk were home by 52.7 s, as built. For the first 50 s or so, every villager stands on the same cell in the same pose across five looks (newcomer).
- The opening: every caption came on time (newcomer: 1.5, 8.1, 16.4 and 49.0 s; french: 1.3, 7.5, 16.3 and 48.4 s from New Game's answer), with no dark wait. Questions of taste:
  - Caption 2 ("a dragon sleeps on a chain") plays over a forest camp with tents and a telescope, with no summit or dragon in view (newcomer).
  - The summit's flare reads as the gatehouse's warm glow.
  - The dragon's shadow moves and reads as a dragon, but it is blocky, with coarse stair-steps.
  - There are about 24 s without words between captions 3 and 4 (french).
  - The City reads as a prosperous town, not as the village the hero wakes in (newcomer).
- Hero creation: the French reader asks whether Stats' END, shown beside the same lightning icon as creation's EN bar, reads as the same stat.
- The first fights are fair: a slime falls in 3 hits, Power Strike lands for 16, and the hounds' bite is told. What isn't fair: Marsh Reed's Next line sends a Lv 2 hero into Lv 6 ghosts. Two of them took 49 HP in about 20 s, with a stun. This is the second run running in which the newcomer falls there.
- Messages stand on their plate, never in the Next line's place, for 2.3 to 2.9 s. A level's message goes as soon as C opens.
- A foe at bay can turn 5 to 6 cells from a hero who never moved, then walk over and bite while the hint reads "Monsters far below your level run from you" (triage, Saltmere by night). Tom may want such a foe to fight only when the hero is close, or to stop chasing once it is free to run.
- The 0.4 s E guard after a talk: a fast player who presses I and then E within 0.4 s loses the E.
- The explorer's places:
  - The beam turns once in 14 s and lights the jetty's planks. With `still` it is a steady glow.
  - The jetty's shade is a faint darker band by day.
  - The wash, the nets and the tent flap move in the wind, and move 0 px with `still`.
  - The mountain gate stands among green pines rather than in a rock face.
  - The steads' night cinder is a dim 2×2 dot with no pool of light, and it is hard to notice.
  - The street lamps light at their own minutes: the west lamp (34,19) by 19:27 and the east lamp by 20:02. By then the "Dark out? Odo sells lanterns" hint covered the west lamp.
- French: the hand-in plate's « Quête terminée » stands as a label with no colon, as « À suivre » does.

**Seen but not sent (a look next run):**
- A narrow no-break space after a colon as well as before it: « Tri : type » and « Une fois bâti : Hilda » (french). The run counted 26 places in fr.po with U+202F after `:` or `;`; on 2026-12-02 (v0.423) six strings have it (for example "Tri\u202f:\u202f%s" and "Rapporte\u202f:\u202f%s"), so the mark sticks to the next word. french.md's rules don't mention the space after a mark, so the French reader didn't send it. It belongs in PIX-590 or an S4 of its own. Whether it joins the rules is Tom's call: release.md's house style names only the space before a mark, and `release.py --check` doesn't look after one, so french.md doesn't carry it yet.
- In a file of foes one cell apart, each danger mark lands on the helmet of the foe above it, and the top mark floats alone (newcomer; triage's side check, from enemy_drawing.gd mark_foot). It was not filed.
- Greyhold's banners: come at them from the south, where the Next plate doesn't hide them.
- The pack's weight went from 9/87 to 17/87 when the Rusty Sword came off (triage). Worn gear seems to weigh nothing.
- The Shift hint showed again after the roll was learned (newcomer, no picture).

**Tool (lines for one play.py ticket):**
- When a port is taken, `start` should name the session holding it: its --dir and how many minutes it has been idle.
- `start` needs a deadline of its own. Its hello loop can wait up to 300 × 600 s (play.py:200-206). One start hung for almost 3 hours.
- Still open: `start` without its picture (2026-11-27), `keys` carrying `errors`, `keys` typing « é », an unknown id booting anyway, and the dawn's clock against `hour`.

**Rules changed** (each claim checked against v0.423's code first):
- SKILL.md:
  - a fleeing foe turns at bay when it has nowhere left to run or is struck as it runs, so a focus names the exception, and a player polls `foes[].mode` in short steps before calling it a foe that never took fright;
  - the Focus checks: no fault judged in a crop, wind looks spread across a gust, the look-alike that stays named, corrections in every player's line that carries the point, words from the line that draws them, and cells rather than hold times;
  - after a talk closes, E, Enter and J wait 0.4 s, so send `wait:0.5` first;
  - in the opening, an E jumps straight to the next caption and skips the scenes between, so the old "an E on an empty card skips the next caption" goes;
  - a wild patch is picked by walking onto it;
  - the Next line fades during a fight and never sends a hero back (don't-report);
  - a crop never makes a finding, even when a focus asks for one;
  - Opus is the stand-in model.
- players/newcomer.md: the gap moves to a second outside quest, the sea cave's second room, Hilda's forge and Iva; patches are walked over, and the marsh has a preset. (The opening before hero creation, and the Marsh Reed workaround's end, came with the entry below.)
- players/explorer.md: floor 1's stairs, floors 2 and 3 by map id, level 20 for the ice cave, the rim's open ground, a burning home's door as the flame-barred doorway, Greyhold's banners from the south, and two steads.
- players/french.md: title capitals, and « PM » or « EN » at hero creation (the run's « DÉF » was wrong: fr.po has « DEF »); the route starts with Iva and Wren (`--settlers`), the bounty board (`--hunted`) and a dungeon's floors by map id.
- triage.md: summary verdicts are passed on as verdicts, not counted as drops.
- Not changed yet:
  - pixelheim-playtest.js: the Build step frees the run's ports; the Focus step gets the new checks (its prompt still offers "a crop" for a subtle effect); OTHER maps fable to opus;
  - players/french.md: the space after `: ; ! ?`, until Tom confirms the house rule.

### 2026-12-01, v0.421.0 (the seventh run, lost to the usage limit)

**Players:** all five on Fable, 70 looks each (wf_38e962a4-cb8), with other work on the same model and account at the same time.

**What happened:**
- Every player stopped within a minute of its start, at 19:55, with four pictures each, `start`'s among them (the fighter's over two sessions). None returned a report.
- The workflow gave each its fallback ("the agent returned nothing") and went on to triage and lessons over no findings. Nothing was filed, and nothing in the run says why it was empty: that took reading the players' transcripts.
- The pages were behind the new title (PIX-574, PIX-575): the menu tester's said the intro runs about 8 s (it is 3.4 s, and a key during it only skips it), and the newcomer's and the French reader's had hero creation before the opening (New Game plays the opening first). The newcomer spent its first three looks waiting on the title.

**Rules changed:**
- pixelheim-playtest.js:
  - right after the Play phase, a run where no player returned stops with an error ("no player returned: check their transcripts for a usage limit"), before triage and lessons (`godot/tools/test_playtest_workflow.py`);
  - the fallback's summary says to check the transcript for a usage limit;
  - `whenToUse`: run it alone on its model, with no ticket workflow and no `claude -p` on the same model and account; if the model is short, pass fewer `players`.
- SKILL.md: a run needs its model to itself, and a player that dies early leaves its pictures unread.
- players/menus.md: the entrance runs 3.4 s, so `wait:4` before the first look.
- players/newcomer.md: the opening before hero creation, and no key during the entrance; the way past Marsh Reed goes with PIX-560.
- players/french.md: the title, Options, the opening scene, then hero creation.

### 2026-11-27, v0.408.0 (the sixth run: a focus on v0.399 to v0.408)

**Players:** all five on Fable, 70 looks each, with no comparison. The focus covered v0.399 to v0.408, with each point given to the one or two players whose page it fits. The Focus step checked it against the code first and made 20 corrections, each with a file:line. Two of its points were Tom's and were not findings: the title's orchestral theme, and whether the lantern hitches as it lights. Triage and the 7 replays ran on Opus, and filing ran on Sonnet.

**Findings:** 62 sent. They merged into 44 held and 12 dropped (14 drops counted per session), all dropped on judgment. Triage replayed 7 bugs (5 at S3 and 2 at S4), and all 7 were confirmed: none was flaky and none was lost. Two were re-rated to S4: the dungeon's floor plate "shows for a moment after you leave", and the 'p_elem->_root' error, which so far only a harness preset brings on. Filed:
- S2, judged: PIX-560. Nothing on the main path says where Marsh Reed grows, and the card's places aren't on the map (newcomer, french). The main story's next step needs 4 reeds.
- S3, confirmed by replay:
  - PIX-566: camp foes stand in the campfire, and one stays stuck there chasing (newcomer, explorer, fighter). These are two faults. plan_camps puts the fire straight behind a pack's cell. And a foe pushed into a HAMLET_FOOT blocker from the north never gets out (enemy.gd _way, Packs.walks_straight). That second fault is not limited to camps.
  - PIX-567: Bram says "Have you seen the hilda's forge?" (holdings.gd:79 lower-cases the name and cuts the article).
  - PIX-568: the hero stops dead in the sea cave's first passage. A gunner's knockback leaves the hero's feet box on a wall corner, and move_and_slide doesn't slip past corners.
  - PIX-569: Talk / interact can be bound to R, and then the pack's sort key is lost (controls.gd fixed_use; inventory_screen.gd:651).
  - PIX-570: after a sale, the Buy tab's chosen row moves by itself, and the next E buys another item (shop_screen.gd switch() restores an index).
- S3, judged:
  - PIX-561: Iva asks for reeds under a "!", then gives no quest.
  - PIX-562: loot floats freeze behind an open screen. It is the same family as PIX-536.
  - PIX-563: the mountain road camp's fire and log lie across the road. New with PIX-554.
  - PIX-564: a language change from the pause menu flashes daylight at night.
  - PIX-565: Hilda's tab strip breaks in two. It came back after PIX-543.
- S4: PIX-571 lists 33 nits. Two of them were confirmed by replay: the floor plate, and the 'p_elem->_root' error. Three came back after older tickets: the marsh patches after PIX-555, the Night of Ash block at 63,11 (a second run), and the hand-in talk.

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (fable) | 70 | 16 | 14 (560, 561, 562; 566, 567 confirmed; 9 nits) | 3 |
| fighter (fable) | 68 | 10 | 5 (566, 568 confirmed; 3 nits) | 6 |
| explorer (fable) | 70 | 11 | 9 (563; 566 confirmed; 7 nits, 1 confirmed) | 3 |
| french (fable) | 69 | 9 | 8 (560; 7 nits, 1 confirmed) | 1 |
| menus (fable) | 70 | 16 | 15 (564, 565; 569, 570 confirmed; 11 nits, 1 confirmed) | 1 |

**False alarms, and the rule that stops each:**
- Two drops came from our own rules, which are wrong against the code. "One paladin swing hits two orcs" and "foes bite from a diagonal the hero's blow can't reach" (fighter) both believed SKILL.md:75 ("never a diagonal"), SKILL.md:127 ("reaches only the cell in front") and fighter.md:34. In the code, melee is "the cell in front and its corners" (combat.json `reach`): Reach.lands takes a 90° arc and widens it by the foe's body. The 2026-11-23 lesson turned two E drops into "E and a melee blow act on the one cell the hero faces", and nobody checked the melee half against the code. Rule: E acts on the faced cell, and a blade lands on the cell in front and its two front corners. A lesson's claim about the game is checked against the code before it is folded into a page.
- Three drops were game rules that no page states (fighter):
  - "A skill pressed soon after Berserk does nothing" is PIX-484's 1 s skills' turn: a press with more than 0.5 s of it left is refused, and its slot flashes (player.gd SKILL_TURN, _not_ready).
  - "At the fall, skill 3 goes dim with full energy" is Berserk's 8 HP cost (combat.json hpCost).
  - "The lantern hint shows twice" is one hint: it gives way to a place's name card, then comes back.
  - The newcomer's "hints sit in a plate at the far left" is PIX-433's design.
  - Rule: fighter.md gets the skills' turn and the HP costs, and SKILL.md's don't-report list gets the hint's place and how it gives way.
- Two drops were design doubts sent as findings. The focus had stated both correctly:
  - "Crabs, slimes, wolves and ghosts keep a tent" (explorer).
  - "The east bridge's froth is only a few pixels" (explorer).
  - The newcomer answered the same camp question the right way, as a verdict ("read as a traveller's camp the slimes had overrun").
  - Rule: what a focus states as built is not a finding. A doubt about that design goes in the summary's verdicts.
- One drop by design: « Guerrier » as the warrior's second rank (french). Every role's rank 2 is the role's own name (progression.json rankTitles). Rule: french.md says so.
- One drop was too weak: a skeleton standing in a cave pool for six seconds (fighter), seen once. PIX-566's replay then proved that a foe can stick on a blocker's foot strip, and the fault is not limited to camps. So look at seacave 15,25 again next run.
- The newcomer stood diagonal to Sela and pressed E, which the E rule already covers.
- Summary lines not kept:
  - The hay cart at greyhold 27,13 (explorer): the Focus step gave that cell in its camp list, and it is blocked.
  - The 15 g bought on a language reload (menus): the `shop` preset ran again.
  - The newcomer's own double E, which used two potions.
- The Focus step worked: no drop came from a wrong claim in the focus, against 5 drops on 2026-11-23. Its gaps cost looks instead:
  - The sea-cave lantern line put a level-10 rogue against the Lv 3 crab, which ran (combat.json fleeLevels 6).
  - One of its `--at` cells was blocked by a prop (the hay cart).
  - It named floats with no way to make them show: « NIVEAU SUPÉRIEUR » and « Interrompu ! » never came, and « esquivé » took the French reader 4 looks.
  - Its pair of looks at the signs' sway came while the camera was still easing.
  - Rule: the Focus step checks a fight preset's levels against fleeLevels, checks each `--at` against the props as well as the tiles, gives a trigger for every float or effect it names, and says to let the camera settle before a pair of looks.

**Stuck or wasted looks:**
- No step held anyone more than six looks.
  - Marsh Reed held the newcomer for 4 looks, unsolved. That is PIX-560 itself. The newcomer was never unsure for more than two looks before it.
- Captions:
  - The newcomer pressed E on an empty card between two opening captions and may have skipped one. That makes three runs with a caption lost to an E (french 2026-11-13, newcomer 2026-11-23, now).
  - Cause: a caption moves on by itself once its hold runs out (story.json `hold`, 2.4 to 8.2 s from the moment it starts typing; cutscene.gd _caption, _linger). So an E after a look can land on the next caption, and a `wait:3` can carry a short caption past unread.
  - The French reader found that polling `wait:0.6` reads every caption.
  - Rule: SKILL.md:44 and french.md.
- Short holds of 0.12 s sometimes moved no cell (newcomer), and a one-tick hold never reaches the hero (triage).
- The fighter:
  - Level-10 presets made the wolves (Lv 4), the slimes, the cave's skeletons and the crab run away. It moved to level 5 for the cave.
  - Its page names no id for the ghost, the wolf or the skeleton, so it left the ghost alone rather than risk a nameless foe. The ids are the kinds' own names (combat.json tricks).
  - A start at 93,33 with `night fight pack` answered before the Deepwood beside it was stitched.
  - `pack` put an orc on the camp fire's cell (63,36).
- The explorer:
  - It played 30 short sessions for seven focus points and its route.
  - It guessed `--map shafts`. The shafts' way in is at blackiron 26,4.
  - Its hero took damage with no `fight`. That is right (harness_steps/combat.gd:92 and story.gd:35 make the hero untouchable only under `fight` or `--bells` without `hurt`), but playtest.md:20 says the harness hero is "untouchable otherwise".
  - It could not judge the signs' sway, because the camera was still easing between the paired looks.
- The French reader:
  - Ana and Bram wander off between two commands, so talking to them took a chase loop.
  - Its greedy walker stuck on houses four times.
  - It never found Joss. While the thatched cottage is the building age's unbuilt project, which it is in the harness's Hamlet, he stands at town 11,33 (town.gd sites, site_workers; test_sites.gd).
  - The fall's message was gone by the time `keys` answered.
- The menu tester:
  - It miscounted A/D on Options twice and rebound keys by accident. Its page already says to read `focus` before each E.
  - In a preset session, a language reload or Quit to title runs the preset again.
  - `keys` carries no `errors`.
- About 22 looks went on start pictures nobody read: fighter 7, french 6, menus 6, explorer 3. None is cited, but those looks bought nothing.
- Good habits:
  - Every player kept a logging wrapper.
  - The French reader's script checked 637 strings.
  - The fighter measured the lantern's pool and the dusk fade with luminance scripts (lum.py, diff.py) over three looks.
  - The explorer reached all ten camps.

**Checklist items nobody reached:**
- newcomer:
  - a second quest outside the village handed in (Marsh Reed blocked it);
  - Saltmere, the sea cave and any dungeon;
  - Old Hessa, and Hilda's forge inside.
  - Reached at last: a quest outside the gate handed in (Slime Trouble, at the camp) and a fall (at the ghosts' camp, waking beside Sela's tent, 10 gold lighter). No newcomer run had reached either before.
- fighter:
  - a ghost that fades, and a skill on it;
  - the wolves' and the goblins' tricks (at level 10 they run);
  - the paladin against a shooter;
  - a role at level 20.
  - Reached at last: the paladin and the necromancer (unreached in all five earlier fighter runs), and the mage and the rogue against a pack and a shooter.
- explorer:
  - the ice cave, and floors 2 and 3 of any dungeon;
  - the hall and shop doors;
  - a whole river bank;
  - the Reach's rim where no map lies beyond;
  - a flame-barred doorway.
  - Reached at last: stairs down and back up (the cellars, the shafts, the sea cave) and the inn, smithy and alchemist doors, all unreached since 2026-11-07.
- french:
  - Joss and a plain level-up;
  - the notice board and Odo's counter (session 3);
  - Maren and the dawn (session 2);
  - a dungeon;
  - « NIVEAU SUPÉRIEUR » and « Interrompu ! ».
  - Reached: Ana, the dog, the cat, buckets 2 and 3, hero creation with large text, the first caption read whole, and Hilda's and Vex's tabs.
- menus:
  - Reduce motion, toggled but never judged in play.
  - Everything else on its page was reached: Clear warnings, the Saves keys D, X, C, V and R, Language, Salvage and Vex's Craft.

**Fable, against its last run (no comparison this run):**

| player | 2026-11-23 | 2026-11-27 |
|---|---|---|
| newcomer | 69 looks, 17 sent, 14 held | 70 looks, 16 sent, 14 held (alone on the S2, PIX-560) |
| fighter | 70, 11, 9 | 68, 10, 5 (6 dropped: 2 from our wrong reach lines, 3 from game rules not on its page, 1 weak) |
| explorer | on Sonnet: 63, 5, 2 | 70, 11, 9 (alone on PIX-563 and on the floor plate's red card) |
| french | 70, 16, 15 | 69, 9, 8 |
| menus | 70, 18, 13 | 70, 16, 15 (alone on PIX-569 and PIX-570, both confirmed) |

- The explorer's first run on Fable confirms the 2026-11-23 move: 9 of 11 held, against Sonnet's 2 of 5.
- The fighter's lower hold rate traces to the rules, not the model. Its measured verdicts (the lantern's pool in luminance numbers, the fade over three looks, the crits and Ghostwalk) were exactly what the focus asked for.
- Filing on Sonnet filed all 12 issues.
- **Verdict:** all five players stay on Fable. The Focus, merge, replay and lessons steps stay on the main session's model, and filing stays on Sonnet.

**Verdicts for Tom (the summaries', not findings):**
- Title theme: `sound` read track "title", music "music_title.ogg" at `start`'s first look and again after `wait:8` (paidEvents 228, paidTracks 23). It went to "music_ashnight.ogg" as the night began.
- Floats: every one was Nunito with its outline. The numbers matched `foes[].hp`. The rogue at level 10 crit "65!" and "59!" in gold with a spark, and the strike after a roll was a crit both times (Ghostwalk). There was no crit in about 40 blows at level 5.
- Camps:
  - The newcomer noticed the slimes' camp at once, but read it as a traveller's camp the slimes had overrun, not their home.
  - The skeletons' camp read better: two sat by the fire, and its chest held "The skeletons' rota".
  - The explorer found every tent's colour as the brief says. Dens or nests for beasts are Tom's call.
  - The fire's pool reaches four to five cells at night.
- The rim: seen only in a crop. It is a tan edge on the hero's, the orc's, a slime's, the bedroll's and the log's side facing the fire, and never on the feet. There was none with `--rim off`, none by day and none in the inn by day. It can't be made out at the picture's size.
- The sea-cave lantern: +20 of 255 at the hero, +13 at 144 px and +5 at 240 px. It is a soft lift, not a pool a player notices. On the surface the pool is about three cells.
- Dusk: the fade is there (+8.4 after 0.42 s, +10.5 after 1.42 s), and the glass brightens with it. With Reduce motion it lights at once. At dawn it is still fading at 03:41, and it goes out in the frame the hero falls.
- The world:
  - The rockfall and the avalanche read well and block.
  - Saltmere's wandering edges read well.
  - The Mirefen's shallows wade, though no foe was seen wading.
  - The east bridge's froth is present but faint.
  - All six signs show by day, and the town tiers light the right ones.
- French: 637 strings came out clean on typography. Every What's new note and every Options line is in French. « paré », « esquivé », « -2 or » and the loot row read well.
- Options: built as the focus says, in English and French, from the title and from the pause menu.

**Seen but not sent (a look next run):**
- A skeleton standing in the sea cave's pool at 15,25 (fighter). It may be PIX-566's second fault.
- The hero stopped at the Ash Fields ruin, overworld 31,22, on what looked like the fallen log's cell (explorer, with no look left).
- A chapter card opened behind the journal and took two C presses (menus s1, never pictured).
- The mountain road's Ash Hound through 25,9 (not replayed for PIX-566).

**Tool (lines for one play.py ticket):**
- `keys` should carry `errors`. This is the third run to ask (fighter 2026-11-23; newcomer and menus now).
- `start` should be able to skip its picture for a scripted session: about 22 start pictures went unread.
- A start at overworld 93,33 with `night fight pack` answered before the map beside it was stitched, against playtest.md's promise.
- The harness's `pack` can put a foe on a blocked cell (an orc on the camp fire, 63,36).
- A language reload or Quit to title runs the start's presets again (the counter reopens, the gold back to 500).
- A one-tick hold never reaches the hero, and 0.12 s sometimes moves no cell.
- After a fall, the wake's message can be gone by the time `keys` answers the fade.
- Still open from 2026-11-23: an unknown id boots anyway, and `keys` can't type « é ».

**Rules changed:**
- SKILL.md:
  - E acts on the faced cell, and a blade lands on the cell in front and its two front corners (:75, :127);
  - captions move on by themselves: poll them, and press no E on an empty card (:44);
  - a hold under 0.15 s may move nothing (:47);
  - let the camera settle before a pair of looks at something that moves (:114);
  - hints: where they show, and how one gives way to a name card (don't-report);
  - what a focus states as built is a verdict, not a finding (:118);
  - the focus checks levels against fleeLevels, `--at` cells against the props, a trigger for every float, and a settled camera (:18).
- players/fighter.md:
  - the reach fixed;
  - the trick foes' ids;
  - foes six or more levels below the hero run, so fight them at level 5;
  - the skills' turn, HP costs and "Interrupted!";
  - the route starts with the ghost, the tricks at level 5, the paladin against a shooter and level 20.
- players/explorer.md:
  - dungeon ids and cells;
  - the harness hero can be hurt;
  - the route starts with the ice cave, floors 2 and 3, the hall and shop doors, a river bank, the rim and a flame-barred door.
- players/french.md:
  - captions polled, with no E;
  - Joss's cell;
  - how « NIVEAU SUPÉRIEUR », « Interrompu ! » and « esquivé » show;
  - rank 2 is the role's name;
  - a chase loop for wandering villagers;
  - the route updated.
- players/menus.md:
  - presets run again on a reload or Quit to title;
  - the route starts with Reduce motion judged in play.
- players/newcomer.md: the gap moves to a second outside quest, Saltmere, the sea cave and Old Hessa, with a way past Marsh Reed until PIX-560 is fixed.
- triage.md: a long plain-launch log drifts on random loot, so reach the place by a preset.
- pixelheim-godot/playtest.md:20: the hero is untouchable only under `fight` or `--bells` without `hurt`.
- pixelheim-playtest.js:
  - the Focus step's new checks;
  - the lessons step gets the filed issues.

### 2026-11-23, v0.398.0 (the fifth run: a focus on v0.373 to v0.398, the newcomer compared)

**Players:** all five, 70 looks each. Fighter, french and menus ran on Fable and the explorer on Sonnet. The newcomer ran on both models, the comparison owed since 2026-11-13. The run used the shipped workflow with `args.focus`. The main session wrote the focus from the release notes and checked only the lantern against the code. It had seven points: Nunito type, night light and the Tin Lantern, golden hours, the Night of Ash, foam, the Mirefen boardwalks and house fronts. Every player got all seven. Triage and the 11 replays ran on Opus, and filing ran on Sonnet.

**Findings:** 73 sent. They merged into 27 held and 19 dropped: 16 on judgment and 3 by replay. Triage replayed 11 bugs. 8 were confirmed (2 of those re-rated to S4 polish), none was flaky, and 3 were not seen again. Filed:
- S2, confirmed: PIX-536. The rank-up opens over a frozen, dimmed "LEVEL UP" float behind the hero. spoils.gd sends leveled_up and ranked_up in one tick, so every hero sees it at level 5.
- S3, confirmed by replay:
  - PIX-538: a console error ('meta' key 'light') as the Night of Ash begins. All five players saw it. The likely source is camps_layer.gd:145.
  - PIX-539: at the sea cave's south edge, the hero hides behind the Next plate and the dock. In caves the camera stops at the map's edge (world.gd:552).
  - PIX-540: Village projects writes Odo, Hilda and Vex in lowercase (the to_lower in town_hall_screen.gd:57).
  - PIX-541: the Night of Bells' Next line reads "Next Next:" (bells.gd:255).
  - PIX-542: the Stats header keeps saying "5 stat points to spend" while points are spent. LedgerScreen._refresh never redraws the intro.
- S3, judged: PIX-537. On the Night of Ash, a message plate stands where the Next line goes. It came back after PIX-507.
- S4: PIX-543 lists 20 nits. Two of them were confirmed by replay and are Tom's call: the Tin Lantern is too faint to notice underground, and the Mirefen shallows read as water a hero shouldn't cross.

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (sonnet) | 63 | 6 | 2 (538 confirmed; 1 nit) | 4 |
| newcomer (fable) | 69 | 17 | 14 (537; 538, 539, 540 confirmed; 10 nits) | 3 |
| fighter (fable) | 70 | 11 | 9 (538, 541 confirmed; 7 nits) | 2 |
| explorer (sonnet) | 63 | 5 | 2 (2 nits) | 3 |
| french (fable) | 70 | 16 | 15 (537; 536, 538, 541 confirmed; 11 nits) | 5 |
| menus (fable) | 70 | 18 | 13 (537; 538, 542 confirmed; 10 nits) | 4 |

**False alarms, and the rule that stops each:**
- Five drops came from the focus text, and two held findings are design questions it caused. The main session wrote that text and checked it against the code only for the lantern.
  - "Light relief is off by default; no edge light on the hero" (newcomer fable, french). The rim light (PIX-531) never reads that setting (light_rig.gd rim_strength), and no player could see it at screenshot size. The focus said neither. Rule: a focus says which setting an effect needs, if any. For a subtle effect it says how to see it (a crop, or a pair of looks with and without the light), or leaves it to Tom.
  - "No foam at the burnt bridge's piles" (newcomer fable). The gate bridge is burnt for a new hero, and the focus named no whole bridge. Rule: a focus gives each claim a place to see it (map and cell, or a preset).
  - "The hall is whole at 05:35" (newcomer sonnet). The focus said "whole again from the next day", and two points earlier "a day runs from 06:00 to 06:00". In fact the hall is whole from the dawn scene on. Rule: a focus names the moment, never "the next day".
  - "The inventory tabs' count badges look like pixel digits" (newcomer sonnet). Three players also sent "floating words (LEVEL UP, an item's name, 'blocked') are in pixel letters", which triage held for Tom. The focus took the pixel face's places from the notes: the logo, the number floats and the key caps. In the code, every world float and the footer's key buttons use UiStyle.pixel_font (world_fx.gd, screen.gd:252). Rule: a list of exceptions comes from the code's callers, not from the notes. The French reader's look at that same point still found the S2 (PIX-536).
  - "Large reading text changes nothing on Options and Create" (newcomer sonnet). It enlarges what is read at length (UiStyle.reading: dialogue, captions, hints, messages, descriptions, cards), not menu rows. The focus asked for "Large text on as well as off" without saying what it enlarges. Rule: SKILL.md's don't-report list says it.
  - Held, but by design: "the hero walks over the sides of a Mirefen walk" (four players, one replay). The focus said "the water beside them stops you". Since PIX-519's review (84e48e70, mire_dressing.gd), the one-cell shallows beside each walk can be waded. Kept as a nit for how they read.
  - SKILL.md has said since 2026-11-15 that the orchestrator checks a focus against the code. That rule was broken a second time. Rule: the workflow checks the focus in a step of its own before the players get it.
- Three replay drops trace to the tool or to the hero's facing:
  - "Entering the town hall on the Night of Ash shows the town outside, with no hero" (explorer sonnet). The tool's `fading` doesn't count a door's dissolve (play_bridge.gd fading()), so `keys` answered on the dissolve's first frame. SKILL.md told the explorer that when the picture and the state disagree, "it is the game's doing, not the tool's". The Fable newcomer met the same frame and sent `wait:2` instead. Rule: that line gets an exception for doors until the tool counts the dissolve.
  - "Swings at an Ash Hound north of the hero do no damage" (fighter fable, explorer sonnet). The hero still faced down. A command that ends in `j` makes the next one start mid-swing (about 0.29 s), and a turn tapped inside a swing is thrown away (player.gd returns before `_face()`). Rule: wait 0.3 s after a swing before a turn tap, and check the facing in the picture before calling a miss.
  - "The burnt bridge's beam is drawn over the hero's head" (french). It is the hero's back at night: dark hair in front of a dark log. Rule: turn the hero and look again before calling a layering fault on them.
- The rest were judgment calls:
  - "E does nothing beside pinned Bram" (menus), and the "E does nothing" part of the Sela's tent finding (fighter). Both times the hero stood diagonal to the person. Rule: E and a melee blow act on the one cell the hero faces, never a diagonal.
  - "An E cap floats over open sea" (menus). It marks a fishing spot. Rule: press E on a lone cap before reporting it.
  - "The Ash hall's hearth glows" (menus) shows only at 4x zoom. "The gate's name plate sits on the hero's head" (menus) turns out not to, once enlarged. Rule: judge at the picture's own size, and enlarge only to check what you already see there.
  - "Dusk looks like full night at 20:05" (newcomer sonnet). A focus question of taste was sent as a finding. SKILL.md already says not to.
  - "The first E on the Leather Cap didn't equip it" (newcomer fable). It happened once in four tries, and the try-it-twice rule covers that.
  - Four more were by design or a matter of taste:
    - Bram pinned while the talk says the beam rolled away (fighter): it matches PIX-515's design.
    - The scorched hall's chimney smokes (french): it reads as the fire's smoke.
    - The Tin Lantern's pun (explorer) is wanted.
    - « or » in a sentence and « o » in a column (french) are each consistent in their place.
  - "The 'p_elem->_root' console error after Vex's quest" (french) was dropped: seen once, with nothing on screen. Both Stats replays then logged the same error on their first close and reopen of C. That makes three sightings on two screens, so it should not have been dropped. Rule: a console error is replayed whatever its severity, and its proof is `errors`, not the picture.

**Stuck or wasted looks:**
- Every session used 63 to 70 of its 70 looks. No step held anyone more than six looks, and the Fable newcomer was never unsure for more than two.
- Every player covered all seven focus points. Six sessions each judged the golden hours and the night light, and five walked the Mirefen boardwalk. Meanwhile each page's route lost those looks (below). Rule: a focus gives each point to the one or two players whose page it fits.
- Wrong ids boot anyway and cost a look. `--foe dire_wolf` spawned a nameless Lv 1 foe at 0/0 hp (fighter). `--map cave` and `--talk-to vex` cost the French reader 2 looks.
- `handlantern` is listed in godot/scripts/features/hand_lantern/harness_flags.txt, not in scripts/harness_flags.txt, the only file SKILL.md names (newcomer fable, french). Seven features keep their own flags file this way.
- The menu tester lost 3 looks by looking before checking whether `keys` had moved the hero. It also typed an E into the name field as the last caption faded, as the newcomer did on 2026-11-07. The Fable newcomer's E loop skipped the third opening caption.
- `keys` doesn't carry `errors`, so rechecking an error costs a look (fighter). `--at` with `fight` on Saltmere moved the hero a cell and ran 3.5 s before the first look (fighter).
- The explorer needed about 20 `keys` calls to reach the hounds, Bram and Sela, so it saw the burning homes only from the street.
- Process: two replay agents wrote a helper named p.sh in the same scratchpad, and one overwrote the other. Four `keys` from one went into the other's session on port 8800, so the swing replay may have been disturbed.
- Good habits, again: every player wrote a logging wrapper, the French reader's typo.py checked 460 strings, and the fighter timed the cleave with until.py.

**Checklist items nobody reached:**
- newcomer (both models): a quest outside the village, and a fall. No newcomer run on record has reached either.
- explorer: stairs in a dungeon and the inn, smithy and alchemist doors (all unreached since 2026-11-07), the Reach's rim, the map edges, and a flame-barred doorway seen up close.
- fighter: the paladin and the necromancer (unreached in all four fighter runs), the mage and the rogue, the shooters, and packs by day. Reached at last: the level-20 elite's cleave measured, keys 5 and 6, the cleric, the ranger at 3 and 4 cells, and the fall.
- french: Ana, Joss, the dog and the cat (a second run), buckets 2 and 3 and the caller's later lines, the Sell and Craft tabs, a level-up, hero creation with Large text, and the first caption read whole. A name with « é » can't be tested, because play.py can't type it.
- menus: Clear warnings and the Saves keys D, X, C and V (the V paste is unreached since 2026-11-13), Language, Reduce motion, Salvage, and Vex's Craft tab.
- In the focus: foam on rocks, and at a whole bridge's piles. Nobody could judge the rim light at screenshot size.

**The newcomer, Sonnet against Fable:**

| | Sonnet | Fable |
|---|---|---|
| looks | 63 of 70 | 69 of 70 |
| sent | 6 | 17 |
| held | 2, each also found by three or more others | 14: alone on PIX-539 and PIX-540, first on PIX-537 |
| false alarms | 4: two by design (half caused by the focus), one taste verdict sent as a finding, one too weak to tell | 3: one mix-up of the rim with Light relief (caused by the focus), one weak, one seen once in four tries |
| reached | the Night of Ash by play up to Sela, the rest by presets; no quest handed in | the whole Night of Ash to its dawn, Odo, Maren's quest handed in; no quest outside the village |

- Fable met the door's dissolve, saw it for the tool's frame and waited it out. On Sonnet, the explorer sent the same frame as a bug.
- Sonnet added nothing alone: each of its two held findings was also found by three or more others.
- The Sonnet explorer has the same profile: 5 sent and 2 held (the Deepwood pond found alone). Its 2 replay drops came from the tool and from the swing timing.
- **Verdict:** the newcomer moves to Fable, and the explorer moves with it, so all five players run on Fable. The comparison is settled. The default `compare` becomes none, which saves a sixth 70-look session per run. If Tom wants the explorer proven, `compare: "explorer"` plays it on Sonnet as well.

**Verdicts for Tom (the summaries', not findings):**
- Night without a lantern: no player found the ground too dark to play. What goes dark is people and foes:
  - Dire Wolves are black on dark, and only their "!" shows until they are adjacent (fighter).
  - The hero's back, Bram between the lamps, and the villager south of the burnt bridge go near-black (newcomer fable, french).
  - The open overworld off the road is the darkest place (newcomer sonnet, menus).
- With the Tin Lantern: a warm pool about 3 cells wide (2 to 5, by player). It is enough to fight by, but not to see a pack coming. It shows little under the marsh mist and underground (PIX-543). Whether 40 gold should buy more light is Tom's call.
- The rim light: one player saw it faintly on Sela and a stall, and five could not make it out at screenshot size. Light relief is off by default, and its comment keeps it off "until PIX-529", which shipped in v0.395.
- Golden hours: good. Dawn is pale gold with mist, dusk goes peach, rose, then violet, and the windows light before the lamps (newcomer fable, french). Two Sonnet players found 19:30 to 20:15 short, which is taste.
- The Night of Ash plays cleanly from end to end (newcomer fable).
- Fighter numbers:
  - The level-20 elite orc's cleave band shows for about 0.55 s, every 4.5 s or so. It hit for 11 one cell off and missed at two cells. Two rolls through it were both clean.
  - Skill 5 did 112 for 10 EN, and skill 6 healed 47 for 10. Skills 1, 2 and 4 cost 4, 6 and 12, as the dock says.
  - The ranger misses at 4 cells and hits for 21 at 3.
  - The cleric's skill 2 on a guarding crab's front floats "blocked" and does 9. A struck bone pile did not rise.
  - The fall: the hero wakes in the inn's bed, and gold goes from 30 to 20.
- Two questions from the drops:
  - A turn tapped inside a swing is lost, while J, roll and skill presses are kept for 0.15 s. That is input feel, S4 or S3.
  - The Ash hall's oven still shows a few ember pixels. It is a small follow-up to PIX-535, if Tom wants the oven cold too.

**Seen but not sent (a look next run):**
- The 'p_elem->_root' error (self_list.h:46). It showed after Vex's quest (french) and on the first close and reopen of Stats after spending (both Stats replays). Add it to PIX-542's notes, or file it as S3.
- The Sonnet newcomer was blocked at town 63,11 by the beam's flame until it came from above. It also found people and shops hard to find, because the town's layout moves with the tier.

**Tool (lines for one play.py ticket):**
- `fading` misses a door's dissolve (play_bridge.gd fading()). `keys` then answers on the dissolve's first frame, which shows the old map with no hero.
- An unknown `--foe`, `--map` or `--talk-to` id boots anyway (a nameless Lv 1 foe at 0/0 hp). play.py should refuse it, as it refuses `kill`.
- `keys`' output should carry `errors`.
- `--at` with `fight` on Saltmere moved the hero a cell and ran 3.5 s before the first look.
- `keys` can't type « é », or any key outside ASCII.
- At the dawn scene, the state's `hour` (23:16) disagrees with the clock on screen (04:48).

**Rules changed:**
- SKILL.md:
  - all five players on Fable;
  - a focus checked claim by claim (what blocks, the exact moment, exception lists from the code), with a place for each point, and each point given to one or two players;
  - the door's dissolve is an exception to "the state is the picture's frame";
  - facing: E and melee act on the faced cell, a turn tap inside a swing is lost;
  - presets live in two kinds of flags file, and a wrong id boots anyway;
  - judge at the picture's size, turn the hero before calling a layering fault, press E on a lone cap;
  - read `open` before typing after the captions;
  - Large reading text enlarges reading text, not menu rows.
- players/newcomer.md: Fable; a quest outside the village and a fall are its gap.
- players/explorer.md: Fable; begin with stairs and the inn, smithy and alchemist doors.
- players/fighter.md: what 2026-11-23 measured; start with the paladin and the necromancer, then the mage and the rogue.
- players/french.md: start with what two runs left; a short form in a column is not a second spelling; no accented names.
- players/menus.md: start with Clear warnings, the Saves keys, Language, Reduce motion, Salvage and Vex's Craft tab.
- triage.md:
  - a console error is replayed whatever its severity;
  - replay helpers stay in the replay's own folder;
  - the code, not the focus, decides what is by design.
- pixelheim-playtest.js:
  - all five players on Fable, and `compare` off by default;
  - `focus` may be split per player;
  - a Focus step on the main session's model checks the focus against the code;
  - the focus goes to the merge, replay and lessons agents;
  - console errors are always replayed;
  - replay helpers stay in each replay's own folder.

### 2026-11-15, v0.369.0 (the fourth run: a focus on the tricks)

**Players:** the fighter alone, on Fable, with 90 looks and a focus: the six foe tricks of PIX-489 (v0.368), with the night shadows of PIX-490 (v0.369) on the side. There was no comparison (`compare: "none"`). It ran through a copy of the workflow that adds `args.focus` to the brief (scratchpad/playtest-focus.js). Triage and the replay ran on Opus.

**Findings:** 14 sent. 6 held and 8 dropped. Triage dropped one more line from the summary. Triage replayed 1 bug and confirmed it in 2 of 2 tries. Filed, all at Low:
- S3, confirmed by replay:
  - PIX-496: a console error from light_rig.gd on every map change at night. A freed lamp fails `_cast_shadows`' typed filter.
- S3, judged from screenshots:
  - PIX-493: roll away twice and the wolves walk home and heal to full. PIX-489's run back out carries a wolf past the 8-cell leash (giveUpTiles), and a common foe is made whole at home. The fix is Tom's call: a longer leash mid-fight, or wounds kept for a while.
  - PIX-494: the Bestiary says 23 xp, but the kill floats +7 XP. The wild share and the level gap are applied but not explained.
  - PIX-495: the camp torch throws a hard-edged wedge of light at night. It is new with PIX-490.
- S4: PIX-497 lists 2 nits:
  - the split slimes' marks float far above them, and one stands on the hero;
  - the biting wolf and its spark cover the hero.

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| fighter (fable) | 75 of 90 (25 of them `start`'s first picture) | 14 | 6 (PIX-493, 494, 495; 496 confirmed; 2 nits) | 8, and 1 from the summary |

**False alarms, and the rule that stops each:**
- Three came from the focus text itself, which the orchestrator wrote:
  - "A level-1 hero barely survives one Dire Wolf, for +7 XP". The focus asked: "a level-1 hero takes about 14 s for a lone wolf: too long?". The `fight` preset's foe takes the level of its region, so this wolf is level 4. How hard a fight is, is Tom's call. Rule: a focus's questions of taste get answered in the summary's verdict, never as findings.
  - "The Bestiary names the trick only after a kill". The focus said it "names a trick once seen". In fact the row appears with the first kill (spoils.gd), and the trick's line comes with it. Rule: the orchestrator checks every design claim in a focus against the code before the run.
  - "The ghost fades after two strikes once, then takes nine in a row". The focus left out the ghost's 5 s rest (combat.json tricks.ghost `every`). Rule: same as above, and a focus gives each trick's rest.
- Three stretched rules that SKILL.md already has, because the focus asked "is each tell readable" and "does the bone pile read":
  - "The crab's raised claws are hard to see". How strong a warning is, is Tom's call. But the rule says "a foe's big attack", and a guard is not an attack. Rule: the rule covers every tell (an attack, a guard, a fade, a rise).
  - "The bone pile looks like a dead skeleton". In its last 1.8 s the pile shakes, flashes and rattles, and one still picture can't show that. Rule: before calling a tell missing, take two or three looks across it.
  - "'10 gold lighter' while the gold goes up by one". It was seen once: a wolf's gold landed in the same moment, and the second fall matched its message. The try-it-twice rule already covers this.
- Two were already ticketed and open:
  - the goblin's "-N gold" float on the sand road belongs with PIX-484's float nit (to add there);
  - the slain goblin's coins are part of PIX-492.
  - Players don't check Linear, so no rule changes.
- From the summary: `seconds` moved about 2 s with the codex open. GameClock counts physics frames while a screen pauses the tree. This is a tool line for PIX-485.

**Stuck or wasted looks:**
- No step held it more than six looks. The first wolf (s1, level 1) took the most: 10 looks, while it learned the hit-and-run.
- It played 25 short sessions, mostly through its own scripts (brawl.py, until.py, mode.py, rollfight.py). They sent 1,053 `keys` commands in 23 minutes and read `foes[].mode` (`pile`, `cast`, `flee`, `homeward`) and the cells without a look. That is how every verdict came with seconds and health lost. Worth keeping, like the French reader's typo.py. Its times are a script's, sharper than a player's: the level-1 wolf took 10 s with clean timing and 20 s with swings at empty cells.
- It stopped at 75 of its 90 looks with its page's items left. The focus said "the fights are the focus", and nothing said what to do once the focus was covered.
- 25 of the 75 looks were `start`'s first picture. Nothing says whether that picture counts as a look.
- It never opened three of its screenshots (s11 look-004, s13 look-005, s22 look-002). One finding cited s13 look-005 on its state alone.
- Six play.py daemons from another agent (ports 8901 to 8906) ran at the same time. Its own port kept them apart, and none is left running.

**Checklist items nobody reached:**
- In the focus:
  - skills against the tricks: a skill on a faded ghost, on a guarding crab's front, on a bone pile;
  - an elite's own move beside its trick (an elite wolf's `cast` was seen, not measured);
  - any role but the warrior beyond one or three fights (a ranger once, a rogue once, a mage three times).
- On the fighter's page:
  - the elite's cleave measured: unreached for the third fighter run;
  - the cleric, the paladin and the necromancer: also the third run;
  - keys 5 and 6 at level 20: the second run;
  - the ranged shot at four cells and the shooters' glow (outside this focus).

**Fable, against its last run (no comparison this run):**

| player | 2026-11-13 | 2026-11-15, focus |
|---|---|---|
| fighter (fable) | 69 of 70 looks, 8 sent, 8 held, 2 bugs confirmed | 75 of 90 looks, 14 sent, 6 held, 1 bug confirmed, 8 dropped |

- What it did well:
  - It gave a measured verdict for each trick.
  - It found PIX-493: PIX-489's dart running into the old leash, a clash no scripted flow tests.
  - It caught the night-shadow seam (PIX-495) and the light_rig error (PIX-496), though the fights were the focus.
  - Every held finding's picture showed what it said.
- Where it fell short:
  - It stopped 15 looks early with items left.
  - It left three pictures unread.
  - It left two observations in its summary: the wolves are black on dark at night, and a roll into the river bank goes nowhere.
- The drops trace to the focus text (3), to the focus's questions of taste (3) and to Linear (2), not to misread pictures.
- **Verdict:** the fighter stays on Fable. No other player moves. The newcomer comparison (Fable against Sonnet) planned on 2026-11-13 is still owed, so the next full run keeps the default `compare`.

**Verdicts for Tom (the summary's, not findings):**
- The goblin is the best of the six.
- The ghost drags most: 10.4 s and 52 of 74 hp lost at one level under.
- The crab's tell is the weakest. Its claws stay up about 2 s every 4.4 s, and walking round takes about 1 s of that.
- The wolf is fair at its own level and harsh below it. At night the wolves are black on dark, and their crouch can't be read.
- Rolling into the river bank goes nowhere and the bite lands: a wall, by design.

**Tool (lines for PIX-485):**
- `foes[].mode` shows nothing for the wolf's crouch. The ghost's fade, the crab's guard and an elite's move all show as `cast`.
- `seconds` keeps running while a screen pauses the tree (about 2 s with the codex open), so it does not measure time in play.

**Rules changed:**
- SKILL.md:
  - the confusing rule covers every tell, and a moving tell needs two or three looks;
  - how hard a fight is and what it pays is a verdict, not a finding;
  - the summary holds a focus's verdicts;
  - cite only screenshots you read;
  - `start`'s picture counts as a look;
  - once a focus is covered, the looks left go to the page's route;
  - the orchestrator checks a focus against the code.
- players/fighter.md:
  - the tricks as built (rests, Bestiary on the first kill, `foes[].mode`);
  - the `fight` foe takes its region's level;
  - start with the gaps: level 20 elite, then the cleric, paladin or necromancer;
  - skills against the tricks;
  - scripts to time, pictures to judge.
- triage.md: a drop made by design names the brief or focus line that misled the player.
- pixelheim-playtest.js:
  - `args.focus` folded in, with the "once covered" line;
  - `compare: "none"` means no comparison;
  - models unchanged.

### 2026-11-13, v0.360.0 (the third run: Fable players)

**Players:** fighter, french and menus, all three on Fable. Tom said on 2026-11-13: « utilise fable autant que tu veux ». They ran through a copy of the workflow with `args.model` (scratchpad/playtest-fable.js). There was no comparison run. Triage and replays ran on Opus. The second run (2026-11-12: newcomer and explorer on Sonnet) is the entry below.

**Findings:** 42 sent. They merged into 32 held and 4 dropped, all 4 dropped on judgment. Triage replayed 9 bugs: all 9 confirmed, none flaky, none lost. One replay found the steps one E short (Bram's hand-in) and added it. Filed:
- S3, confirmed by replay:
  - PIX-475: goblins stand 20-30 s against the village well before they come round.
  - PIX-476: HUD lines show after their moment (a burn after the foe died, "Quest accepted" after the hand-in).
  - PIX-477: with large text, the village works card runs off the screen.
  - PIX-478: Maren's « ? » sits alone on a line. The word wrap breaks at U+202F, so any French mark can be split this way.
  - PIX-479: Sela gives a « casque », and the Next line asks for a « bonnet ».
  - PIX-480: the Options footer keeps the old key after a rebind.
  - PIX-481: sixteen W push hero creation's panels off the screen.
  - PIX-482: the Skills path line is clipped mid-sentence.
  - PIX-483: with large text, a recipe card is cut and no key scrolls it.
- S3, judged from screenshots:
  - PIX-469: a foe's "Lv N" plate covers the damage floats and the hero. It came back after PIX-340.
  - PIX-470: the gunner's bullet is one pale pixel.
  - PIX-471: the message plate holds whole paragraphs. It came back after PIX-343.
  - PIX-472: a potion is used up at full health for nothing.
  - PIX-473: hero creation frames a locked skill like a choice.
  - PIX-474: Sela's slime quest says the forest, its goal says the fields.
- S4: PIX-484 lists the 17 nits.

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| fighter (fable) | 69 | 8 | 8 (PIX-469, 470; 475, 476 confirmed; 4 nits) | 0 |
| french (fable) | 67 | 15 | 13 (PIX-471, 474; 477, 478, 479, 483 confirmed; 7 nits) | 2 |
| menus (fable) | 64 | 19 | 15 (PIX-471, 472, 473; 476, 480, 481, 482, 483 confirmed; 7 nits) | 2 |

**False alarms, and the rule that stops each:**
- "The dock's Menu is drawn lit after a second New Game" (menus). It was seen once: one label's colour, on a button play.py can't press. Rule: the dock is out of the menu tester's route, how it looks included.
- "Skills' F forget only says where to go, and a path is walked on one E" (menus). F names Old Hessa's shrine, and a path can be undone there. Rule: a footer key that answers by saying where to do it tells the truth. A choice that can be undone is design.
- "« x2 » beside « 2 × »" (french). A stack count and a cost line are two different things, and no house rule covers them. Rule: French typography is judged only against french.md's list and release.md's house style.
- "The journal's « À suivre » row cuts the goal" (french). A row gives way with … by design (ui.md), and the whole goal shows two rows below. Rule: a row ending in … is by design when its whole words show elsewhere on the screen. A line cut with no … (PIX-482) is a bug.
- Triage also narrowed three French findings down to their defect:
  - the spaced hyphen used as a dash is the house style in both languages (about 827 lines);
  - the codex's generic masculine is correct French;
  - two wording items are Tom's call.

**Stuck or wasted looks:**
- Every player used 64 to 69 of its 70 looks, against 26 to 52 last time, so the budget rule works. Each wrote a small wrapper that logs every command, and all 9 replays started from those logs.
- The fighter:
  - Spent about 6 looks per shooter learning its cadence (bowman about 3.15 s, gunner about 3.6 s), stepping 0.1 s at a time, because `foes[].mode` stays "chase" through a wind-up.
  - Read the hero's poison from hp ticks, since the state shows no ailments.
  - Once found the state a frame behind the picture (s1-warrior-orc look-008: the picture shows the orc dead and gold 44, the state says hp 11 and gold 30).
- The French reader:
  - Pressed E between two opening captions twice (they type for over 9 s), so the 4th caption went by unread.
  - Pressed E in a loop through Odo's talk, landed on Buy and bought things.
  - Found that `--prologue 2` to `4` start on the square, a long walk from the caller and the fires.
  - Spent 4 moves on Ana's fenced garden, then gave up.
- The menu tester lost 2 looks because `keys` answers before a fade ends (Enter on Begin, Quit to title, the language reload, a paste). A D on Language was also swallowed by the reload. `wait:0.5` after such a key fixed both.
- The French reader's script (french-fable/typo.py) checked the marks in every state's `text` and `hud` without spending looks. Worth keeping.

**Checklist items nobody reached:**
- fighter:
  - the cleave's reach, measured;
  - the ranger and the rogue against an elite;
  - skill keys 5 and 6: they hold the skills of levels 11 and 14 (combat.json skillTierLevels), so a level 5 or 10 hero has nothing there;
  - a ranged basic attack at four cells (the bowman keeps to three).
  - Covered after all: two rolls into the cleave were both clean, and loot goes into the pack when walked over.
- french: the 4th opening caption, the Night of Ash caller and the burning homes, Ana, Joss, the dog and the cat, the notice board, the bank, a level-up, a dungeon.
- menus:
  - spending stat and skill points: the `--level` hero has none left, and `--flags stats` or `skills` gives 5 and 3;
  - Hilda's Craft tab (`--map town_smith --flags shop`; triage reached it);
  - Clear warnings in a fight;
  - V paste on an empty clipboard.
  - Out by design: Fullscreen and the dock are outside the brief, and Reduce motion can't be judged from a still picture.
- newcomer and explorer didn't play this run.

**Fable against the first run's models:**

| player | 2026-11-07 | 2026-11-13, Fable |
|---|---|---|
| fighter | Sonnet: 35 looks, 2 sent, 1 held | 69 looks, 8 sent, 8 held, 2 bugs confirmed |
| french | Haiku: 40 looks, 6 sent, 3 held | 67 looks, 15 sent, 13 held, 4 bugs confirmed |
| menus | Haiku: 26 looks, 5 sent, 4 held | 64 looks, 19 sent, 15 held, 5 bugs confirmed |

- What Fable did well:
  - It used the whole budget and made its own tools.
  - Its steps were exact enough that 9 of 9 replays confirmed (one was one E short).
  - It reached what the first run never did: large text, French line breaks, footers after a rebind.
  - It was right to hold back the look-alike heroes at `--level 10`: the preset's kit (harness_boot.gd KITS) dresses every role alike.
- Where it fell short:
  - It still left observations in its summaries. The menu tester listed six as "too weak for a finding", and two of them may cost a player (see below).
  - Its French findings bundle several nits each, which triage had to split and narrow.
- **Verdict:** fighter, french and menus stay on Fable. The newcomer and the explorer have only played on Sonnet, so the next run compares the newcomer on Fable and on Sonnet.

**Seen but not sent (a look next run):**
- The E that ends Odo's talk opens his counter on Buy, and the next E buys a Bread Loaf (menus). The French reader's E loop bought things the same way. Two players saw a player's gold spent without asking.
- Vex's quest is accepted even when her talk is left with Esc on line 1 of 3 (menus).
- Odo's list doesn't wrap at the bottom, while every other list does (menus).
- What's new's date sits flush against the scrollbar. The map legend's "Forgetting" is unexplained for a new hero. "Junk: 4 past what crafting keeps." reads awkwardly (all menus).
- The first run's look-next items:
  - the hero over the river is now PIX-467;
  - "skill 2 showed no cost and no effect" is likely this run's lost skill press (PIX-484);
  - the two stacked boxes came back as the journal hint behind the talk (PIX-484).

**Tool (one play.py ticket):**
- `foes[].mode` should name a wind-up (a shooter's glow, the elite's cleave band).
- The state should list ailments (poison, burn, stun) on the hero and on each foe.
- `look`'s state can be one frame behind its picture.
- `keys` answers before a fade or a reload ends. It should wait for the screen to settle, or say that one is running.

**Rules changed:**
- SKILL.md:
  - the players run on Fable;
  - `wait:0.5` after a key that starts a fade;
  - stop an E loop once the talk has closed;
  - wait out a typing caption before pressing E;
  - a row's … is by design, a line cut with no … is a bug;
  - not findings: a footer key that says where to go, a choice that can be undone, heroes dressed alike by the `--level` kit;
  - the summary holds no observations.
- players/fighter.md:
  - Fable;
  - one role at level 20, for keys 5 and 6;
  - an elite for a ranged role too;
  - the cleave measured;
  - a ranged shot at four cells;
  - the shooters' cadence;
  - loot goes in when walked over.
- players/french.md:
  - Fable;
  - release.md's house style is the rule set: straight apostrophe, « 0,5 % », the spaced hyphen as the dash, a neutral player;
  - typography by script, looks spent on line breaks;
  - `--at` beside the night's steps;
  - captions waited out;
  - the bank and the ledgers with large text.
- players/menus.md:
  - Fable;
  - `--flags stats` and `--flags skills`;
  - Hilda's and Vex's counters;
  - the dock out of the route;
  - Large reading text on every screen;
  - a list whose focus doesn't wrap is a finding.
- triage.md: triage reads each player's summary too. An observation left there that can cost gold, progress or a choice gets one replay.
- pixelheim-playtest.js:
  - fighter, french and menus on Fable;
  - `args.model` folded in;
  - the comparison moves to the newcomer (Fable against Sonnet);
  - the merge agent gets the players' summaries.

### 2026-11-12, v0.352.0 (the second run)

**Players:** newcomer and explorer on Sonnet. This entry was written on 2026-11-13, from that run's workflow result.

**Filed:**
- S2: PIX-458, three yetis pin the hero in the ice cave's corner.
- S3: PIX-459, spearmen are drawn over the hero by a wall.
- S3: PIX-460, no E prompt at the well and the fires on the Night of Ash.
- S3: PIX-461, the arrow ignores a full bucket.
- S4: PIX-462 lists the nits.

### 2026-11-07, v0.325.0 (PIX-424, the first run)

**Players:** newcomer, fighter and explorer on Sonnet, french on Haiku, and menus on both Haiku and Sonnet (the comparison). Triage on Opus.

**Findings:** 24 sent and 17 held, which merged into 13. Triage replayed 4 bugs and confirmed all 4, with none flaky. 7 were dropped, all on judgment, and no replay failed. Filed:
- S2: PIX-426, the map, the journal and Maren's "!" send the player to Maren instead of the caller on Upper Street.
- S3: PIX-427, Esc on Saves from the pause menu also closes the pause menu.
- S3: PIX-428, E on the Language row closes Options.
- S3: PIX-429, the hero is hidden under the well's roof.
- S3: PIX-430, the hero is hidden under the west garden's canopy.
- S3: PIX-431, the ash and grass meet on a ruler-straight line. It came back after PIX-397.
- S3: PIX-432, the message reads "I opens your pack."
- S3: PIX-433, the big tip box.
- S4: PIX-434 lists the 5 nits.

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (sonnet) | 34 | 5 | 4 (PIX-426, 430, 432, 433) | 1 |
| fighter (sonnet) | 35 | 2 | 1 (PIX-429, confirmed) | 1 |
| explorer (sonnet) | 52 | 4 | 3 (PIX-431, 2 nits) | 1 |
| french (haiku) | 40 | 6 | 3 (PIX-432, 433, 1 nit) | 3 |
| menus (haiku) | 26 | 5 | 4 (PIX-427, 428, 433, 1 nit) | 1 |
| menus (sonnet) | 40 | 2 | 2 (PIX-427, 1 nit) | 0 |

**False alarms, and the rule that stops each:**
- "The day clock doesn't move while the hero stands still" (newcomer, explorer). It is by design (PIX-246). Rule: SKILL's don't-report list.
- "Gunner and bowman shots give no time to react" (fighter). Every shot showed a warning first. A player that moves in steps of a few tenths of a second can't time a human's reaction. Rule: a confusing finding means no warning at all, not a warning judged too short.
- "WebGL INVALID_OPERATION warnings" (french). They come from the headless Chrome. Rule: SKILL's errors line.
- "Stats rows grey on beige" (french) and "'Begin the adventure' greyed with no name" (menus haiku). Rule: a greyed entry is one you can't use yet.
- "The quest NPC in the Grand-Rue can't be reached" (french). The player took a wrong turn into a burning yard. Rule: the French reader reports words only, and starts its village session from a preset instead of walking through the Night of Ash.

**Stuck or wasted looks:**
- The newcomer spent about 20 looks on one step. That step was the real S2, PIX-426. It had no way past it, so it never reached the dawn. The "more than three looks" rule made it a finding, but nothing said to move on.
- The newcomer's `e` from the cutscene went into the name field, and the hero became "eTom". `backspace` didn't remove it.
- The French reader lost about 10 looks in the burning Grand-Rue.
- Menus (haiku) counted key presses without seeing which row was chosen. It turned Glow, Language and Sound by accident, and took about 40 calls to find a villager.
- Menus (sonnet) spent its first 2 looks on the title's 8-second intro. It also found that E worked only after a tap toward the NPC.
- The explorer split its looks into 12 sessions of about 4 looks each. A `--at` on a solid cell left the hero stuck.
- The fighter's `fight` preset strikes one swing before the first look. So foes start hurt, a goblin can already be dead, and `--foe-distance 3` has already closed.
- No player used its budget: they stopped between 26 and 52 of 70 looks, with route items left.

**Checklist items nobody reached:**
- newcomer: the dawn, the first quests, a quest outside the village, a fall.
- fighter: an elite's cleave, a roll through an attack, the cleric, the paladin, the necromancer.
- explorer: stairs in any dungeon, the shop, hall and alchemist doors, the Reach's rim, the sea cave.
- french: every role's description, the dawn, the village's people, a shop's goods.
- menus: the dock's Menu (it opens only with the mouse or a pad, so play.py can't reach it; the step is dropped), Fullscreen, Sell and Craft by picture, Reduce motion in play.

**Menus, Haiku against Sonnet:**
- Haiku used 26 looks and 4 of its 5 findings held. It confirmed 2 bugs, and one of them only it found: PIX-428, because it tried the Language row. It had 1 false alarm (the greyed button). It sent one finding without a screenshot (the rebind swap). Its slips came from the tool, which doesn't show which row is chosen, more than from its judgment.
- Sonnet used 40 looks and both its findings held, with no false alarm. It skipped the Language row, which its route covers, so it missed PIX-428. It saw two things and didn't send them: the rebind swap, and two message boxes stacked at once.
- **Verdict:** menus stays on Haiku. It held more findings in fewer looks, on the cheaper model.
- **The other players:**
  - french stays on Haiku but can't be judged yet. It sent no finding about the French itself, and it never reached most of the text. So the next run compares french on both models.
  - fighter stays on Sonnet, since its one held finding came from reading a picture.
  - newcomer and explorer stay on Sonnet.

**Seen but not sent (a look next run):**
- The hero's sprite half over the river near town (24,35), in menus-haiku look-021.
- Skill 2 on the warrior, ranger and rogue showed no cost and no effect.
- The "Quest accepted" plate and the "Your journal" tip shown together as two boxes.

**Tool (one play.py ticket):**
- the state shows no chosen row (`focus`);
- the state lists no people nearby (`npcs`), and no door's cell;
- the first `stop` waits 30 s and kills the session (4 times);
- `keys` printed about 340 KB with What's new open;
- the errors list carries WebGL warnings;
- `fight` swings before handing over;
- check `backspace` in the name field, and whether `text` cuts lines at about 60 characters or the text was still typing.

**Rules changed:**
- SKILL.md: don't report the clock, WebGL warnings or greyed entries; confusing means no warning at all; use the whole budget, and after six looks stuck, report and move on; text fields and talking to people; send what you saw instead of leaving it in the summary.
- players/*.md: newcomer (going past a stuck step), fighter (the swing before the first look, the elite, the roll), explorer (`--at` on open ground, the last run's gaps first), french (three sessions from presets, words only, both models), menus (no dock step, Fullscreen skipped, an 8 s wait at the title, look before you confirm, a shop session from a preset).
- triage.md: get a screenshot for a finding that has none.
- pixelheim-playtest.js: the comparison moves to french.
