# Lessons from each playtest

After each run, the orchestrator (Opus, the main session) adds what the run taught, newest first, and changes the rules it points at. **A lesson here overrules `SKILL.md` and the players' pages** until it is folded into them. Check every claim a lesson makes about the game against the code before you fold it in.

Each entry holds:
- the date, the game version, the players and their models;
- findings sent, confirmed, flaky, dropped; the issues filed;
- what each model did well or missed (for the comparison runs);
- the rule it changed, and where.
- for each item seen but not sent, an owner: a page line asking a player to send it (the pine block, PIX-636), the main session filing it from its cited look, or a ruling as a verdict for Tom. The next entry closes it or carries it.

## Runs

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
