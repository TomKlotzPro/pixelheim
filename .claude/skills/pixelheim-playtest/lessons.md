# Lessons from each playtest

After each run, the orchestrator (Opus, the main session) adds what the run taught, newest first, and changes the rules it points at. **A lesson here overrules `SKILL.md` and the players' pages** until it is folded into them. Check every claim a lesson makes about the game against the code before you fold it in.

Each entry holds:
- the date, the game version, the players and their models;
- findings sent, confirmed, flaky, dropped; the issues filed;
- what each model did well or missed (for the comparison runs);
- the rule it changed, and where.
- for each item seen but not sent, an owner: a page line asking a player to send it (the pine block, PIX-636), the main session filing it from its cited look, or a ruling as a verdict for Tom. The next entry closes it or carries it. An owner line that asks a player to send an item is checked against the code first, like any lesson.

## Runs

### 2026-12-18, v0.454.0 (the fourteenth run: a focus on v0.451 to v0.454, two players on Fable)

**Players:** the newcomer and the menu tester, on Fable (claude-fable-5-2 in each transcript), with 70 looks each and no comparison. The fighter, the explorer and the French reader sat out, so their pages carry unchanged. The focus covered v0.451 to v0.454:
- newcomer: leaving a talk early (PIX-665), the grudge's lair on the map (PIX-658), and the tells beside a foe's head (PIX-666, PIX-667) as end sessions;
- menus: the map with its frames in EN and FR, the Ring Toss, the projects ledger, Morvax's throne and the journal, each with its way out.

The Focus step made 23 corrections, each with a file:line. Claims that were wrong as given:
- "the Reach's woods were reworked": only v0.452 (PIX-661) is new, by the burnt farmstead. Nobody was sent there;
- "its own row in the map's key": it is one entry in a key that wraps;
- "a red frame": it is the waypoints' own red (UiStyle.LAMP);
- "the waypoint's name keeps off framed lairs": it keeps off those and the hero's mark only;
- "Esc or a step leaves early": that holds on any line, the last one too, and the last line's footer reads only « E close »;
- "its way out: Esc, a step away": a step leaves only a talk;
- "a foe's tell steps beside its head": only the rally's arm and the gunner's clock do. The "!" and the fright's cue still fade;
- "the pack's level tag gives way": every tag hides. It doesn't move.

It missed five things:
- the Night of Ash's talks (PIX-671, below);
- the mayor's third line, so its preset was one E short;
- "the last line too" in the menu tester's lines;
- PIX-662's English side;
- a preset for the mayor in the Ashes.

The run played v0.454.0 (8a8fc880, exported at 12:41). The main session merged PIX-662 and PIX-669 at 12:42, a minute after the build, and released v0.455.0 at 13:00, while the players played. PIX-670 was filed at 13:00, also during play.

The PIX-663 ticket workflow ran on Opus from 11:04 to 13:15, beside the run. Before it, the morning's PIX-662 and PIX-669 workflows had run from 11:03 to 12:32. At 13:15 the account's 5-hour limit stopped the menu tester, 20 minutes and 29 sessions into play, and PIX-663's fixer too (« You've hit your 5-hour limit · resets 4pm »). The newcomer had returned at 13:12. The workflow resumed at 16:00 and played the menu tester again from the start. The PIX-663 and PIX-670 workflows ran again from 16:01 to 17:05, with no limit hit that time.

The Focus step, triage, its 2 replays and this step ran on claude-opus-5-5. Build and filing ran on Sonnet.

**Findings:** 17 sent. 9 held, with no merges. 8 dropped, all at the merge. Triage replayed 2 findings, and both were confirmed: the S3, and one S4 that had no picture. Filed:
- S3, confirmed by replay: PIX-671. Esc on Maren's first line at the shrine ends the Night of Ash unheard, and Sela's tent talk does the same (newcomer, in real play). finish_dialogue sends every talk on the Night to _prologue_talk, which never looks at `heard` (questing.gd:106-109).
- S4: PIX-672 gathers 8 nits (newcomer 4, menus 5, merged into 8 items):
  - the giver's last line that repeats the line before it (confirmed by replay);
  - the sea cave's wade, which came back after PIX-614;
  - the block at town 10,17;
  - Jory's « three pegs »;
  - the Ring Toss with Large text;
  - the Bestiary's lower-case places;
  - the trophy wall;
  - the inn's three-line wake plate, which came back after PIX-614.

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (fable) | 70 | 7 | 4 (671 confirmed; 3 nits, one confirmed by replay) | 3 |
| menus (fable) | 66 | 10 | 5 (5 nits) | 5 |

9 of 17 held (53%, against 79% and 73% in the last two runs). Of the 8 drops, 5 trace to a rule gap or a focus line (below). No drop was a misread picture.

**False alarms, and the rule that stops each:**
- One drop came from the focus: "On a talk's last line the footer shows only « E close », but Esc still leaves and nothing opens" (menus).
  - The newcomer's line (a) gave as built that Esc or a step leaves unheard on any line, the last one too, and asked it as a verdict. The menu tester's lines (b) to (d) said only "Esc on line 1".
  - SKILL.md:18 and the Focus prompt put an *exception* into every line that points at the same thing. An as-built fact is not named there.
  - Rule: the Focus step puts a point's whole as-built list into every line that carries it.
- One drop was a ticket's ground written too narrowly: "In English too, region names sit on the wrong ground" (menus).
  - The focus wrote PIX-662 as French only. Its fix places the names in both languages (v0.455.0, merged a minute after the build). PIX-670, filed during play, covers the names it leaves off.
  - The player was right about its build.
  - Rule: the Focus step writes an open ticket's ground by its fault, in every language and case the code covers, not only the case in its title.
- Two drops were map behaviour that menus.md doesn't state:
  - "The key lists « Waypoint » on pages with none". The key lists Waypoint on every page. It lists You, Not yet open and the lairs only where they show (map_screen.gd:455-470).
  - "The map forgets the chosen waypoint when a page is turned and back". A turn chooses that page's first open waypoint, or none (map_screen.gd:269-275). menus.md:34's "a list that changes under the choice keeps the thing chosen" reads as if it covered the map's pages.
  - Rule: menus.md's Check says both.
- One drop was a caption rule SKILL.md leaves open: "The ending's closing captions stay about 1 s once typed" (menus).
  - A caption stays its `hold`, or its typing time plus WHOLE_S (1.2 s), whichever is longer (cutscene.gd:29, :441-442, PIX-594). SKILL.md:44 says only that a caption cleared while still typing is a bug.
  - Rule: SKILL.md:44 says how long a caption stays whole is a verdict for Tom.
- One drop was by design, with no page line: "The « Pixelheim » name card shows a second time" (newcomer).
  - A fight that starts under a place's card takes the card down without noting it, so the first step after the fight names the place again (world_hud.gd:367-373, PIX-601).
  - Rule: SKILL.md's Don't report says so.
- One drop was a guess: "Wren says the wolves den east of him" (newcomer).
  - The player wrote that it hadn't walked east. The wolves do den east of Wren (55,41), at overworld 72,52 and 72,40.
  - Rule: newcomer.md's Check says a line that says where something is becomes a finding only after you have walked there and not found it.
- One drop was too weak: the dust motes outside the town hall (newcomer). The S4 rule sends such things, and triage drops the weak ones. No rule.

**The focus's miss that held:** the focus said Esc or a step leaves any talk unheard. It took the exceptions from _once_heard's callers, and missed finish_dialogue's own early returns:
- the Night of Ash's talks go to _prologue_talk (questing.gd:106-109);
- the Night of Bells also returns early (:112-117).

The newcomer saw it anyway: the dawn speaks of a letter the hero never handed over. Rule: the Focus step traces a claim through the function's own early returns as well as its callers.

**Stuck or wasted looks:**
- The 5-hour limit (above) threw away the menu tester's first 20 minutes. That attempt reported nothing. Its pictures and log stay in menus-fable/s01-s29 and log.txt.
  - The second attempt found the old folder. Its first `start` overwrote s01-plain/look-001.png and p.sh, and only then did it move to r2/.
  - SKILL.md:16 says a run needs "its model" to itself. The 5-hour limit counts every model, and a release in flight changes the ground under the run.
  - Rules:
    - SKILL.md:16 and the workflow's whenToUse: the run needs the account to itself, from the build to the lessons, in a fresh 5-hour window, with no release in flight;
    - the Play prompt: a folder that already holds files belongs to an attempt that was cut off, so play in a new subfolder.
- The mayor's preset was one E short (both players).
  - `w, e, e, e` stops on line 3 of 3. The flow `mayor` is `talk --keys e,e,e`, and its `talk` step opens the talk itself (harness_steps/story.gd:420-421), so the flow's keys come after line 1.
  - Rule: the Focus step adds `w, e` before a `talk` flow's keys, and counts the lines in the state the preset builds.
- The newcomer left Maren's talk four times by accident. Its E loop sent `up:0.03, e`, and a step leaves a talk on any line (dialogue_box.gd:185-190).
  - Its E loops also ran past the end of three talks: Maren's second talk, Sela's (one E paid for a night it hadn't planned) and Iva's preset. SKILL.md:43 already says to stop once `open` no longer lists the talk.
  - Rule: SKILL.md:73 says to send E alone inside a talk.
  - Tool line: a key that reads a talk to its end.
- The newcomer's look at its wake line came 4 to 8 s after the fall, and the line was gone.
  - The plate holds a message at 22 letters a second, for 2 to 4.5 s (world_messages.gd:52-54, :470-471).
  - Rule: newcomer.md step 7.
- The newcomer couldn't take a picture of the mayor's Ashes lines: the preset boots the Hamlet. The replay used `--town-tier 0 --delivered slime_trouble`. Rule: newcomer.md gives it.
- The menu tester spent 7 sessions and about 13 looks on the trophy shelf (s13, s14, s31 to s34, s39).
  - menus.md:17 said "`topple` at overworld 80,42, then home". But `--house-tier 2` alone leaves the house for sale, and only `--improved` owns it (home_improvements/feature.gd:21-24).
  - Rule: menus.md gives the preset that worked.
- An `esc` sent blind after a screen had closed opened the pause menu on Resume. W wraps from there to Quit to title (pause_screen.gd:60-65, :95), and the next E reran the presets. That lost three sessions' state. Rule: menus.md says to read `open` before each Esc.
- Budget: the newcomer used 70 looks, the menu tester 66. The Play prompt's line on the coding persona held: neither stopped early. Context peaked at 264K (newcomer) and 336K (menus).
- Good habits:
  - The newcomer played the whole route in 54 looks and ten preset sessions in 16, and read the captions from the state with poll.sh.
  - The menu tester's toss.py found the ring and won the Ring Toss 3 of 3. Its poll2.py timed the ending's captions every 0.15 s.
  - Both stopped every session. No console error showed in any look.

**Checklist items nobody reached:**
- newcomer:
  - not reached:
    - a wayside moment (the third run). The Post opens too late for half an hour of real play;
    - a wish's news heard twice (its page gives no wish id);
    - Odile;
    - Vex's first brew;
    - Hilda's and Bram's quests;
    - the third reed and the inn project (8 gold left);
    - floors 1 and 3 of the sea cave;
  - reached at last:
    - Iva, walked in from overworld 3,32 (asked since 2026-12-15);
    - floor 2 of the sea cave, three rooms;
    - the mayor in the Ashes;
    - a real fall with the grudge's wake line, the board and the map.
- menus:
  - not reached:
    - the saves screen's copy, paste, duplicate and delete;
    - the Language reload (reached on 2026-12-15, not this run);
    - the home's workbench and nook;
    - a wish owner's line;
    - the Town's wishes found in town (only the bell);
    - the Night of Ash past its first step;
  - reached at last:
    - Reduce motion judged in play (asked for the third time);
    - a legend's trophy on the shelf (the third run);
    - an armour step down;
    - the Village's wishes standing;
    - the bank, market day, Odile's answers, and both endings with the credits.
- fighter, explorer and french: did not play. Their 2026-12-17 lists carry.

**Fable on every page (no comparison):**

| player | Fable, 2026-12-15 (v0.443) | Fable, 2026-12-18 (v0.454) |
|---|---|---|
| newcomer | 65 looks, 17 sent, 13 held | 70, 7, 4 (671 confirmed). Its S3 came from judgment: the dawn spoke of a letter never handed over |
| menus | 69, 10, 7 | 66, 10, 5. Four of its five drops trace to a focus line or a page gap |

- **Verdict:** both stay on Fable, and Opus stays the stand-in. The low hold rate comes from rule gaps, not from the model.

**Verdicts for Tom (from the summaries, not findings):**
- Leaving a talk (both players): a new player doesn't know that Esc on the last line takes no quest.
  - The footer reads only « E close » (dialogue_box.gd:285), and nothing says the quest wasn't taken.
  - A step leaves too, and is easy to do by accident.
  - Odile's last line, which has answers, does show « Esc not yet ».
- PIX-671's fix is one of two:
  - the Night's talks must be heard out. The flows ash-beam-left, fit-dawn and fit-dawn-en change with it (flows.txt:522, :1675-1676);
  - or the Night keeps moving on, and its talks drop « Esc leave ».
- The grudge's frame:
  - On a new player's page, with two marks, it reads apart.
  - On the charted Reach there are 11 red waypoint squares. There the thin red frame alone reads as one more waypoint, and only the purple centre and the key entry tell it apart (newcomer).
  - The frame's red is also the chosen tag's red, and stands 30 px from the tag in s02 look-002. The chosen ring's gold is Old Biscuit's gold, 40 px apart in look-003 (menus).
- The chosen waypoint's tag covers a plain purple lair, both under its ring and over it (menus). As built: it keeps off only the hero's mark and framed lairs.
- The grudge foe: Reginald stood Lv 5 with 208 HP, beside Lv 3 skeletons with 72. A grudge stands a level or two above its kind (grudge.gd:5, :29). A Lv 2 hero hitting for about 16 can't answer the notice for a long while.
- The tells:
  - The arm reads: left of the head, level with it, and back on the head once the hero steps off.
  - The clock showed whole with no « Lv 5 » on it, but the three gunners stood in one pile (PIX-669, shipped in v0.455.0).
- The Ring Toss is fair:
  - A helper won 3 of 3 (+60 gold, 3 Festival Pie).
  - The peg moves after each throw.
  - A second win says « The prize is already yours this festival. »
- The ending:
  - Both answers play, and Esc skips the credits back to the world.
  - Each closing caption stays whole about 1 s. Their holds are 4.4, 4.0 and 4.0 s, against about 3 s of typing at 28 letters a second (cutscene.gd:27).
- Reduce motion works. Two looks 1 s apart differ by 1,315 pixels with it on (one corner, by a fire) and by 12,870 with it off.
- The reed errand still leads between camps. The second patch at overworld 21,49 lies 5 cells from Reginald's camp and 8 from the wolves. This is the fourth run to say so.
  - Iva, the inn, Odo's store and Vex's brew ask for 9 Marsh Reed in all, against 3 patches a day.
- The newcomer funded Vex's brewery before the inn. With 8 gold left after the fall, the third reed and the inn project were out of reach.
- The first fight is fair, and the Night's arrow and Next line always pointed the way. « Vex's brewery: built. », which shows on stepping out of the hall, felt right.

**Seen but not sent:**
- Carried from 2026-12-17. Nobody handled these: PIX-669 (Done) holds neither of the first two.
  - The E cap over Pip while E opens the board. Owner: the main session, one replay, then into PIX-672.
  - The « it's raining gold! » line after the King's death. Owner: the main session replays `--level 20 --map vault_5 --at 44,9 --flags "fight --foe hollow_king --foe-left 0.03"` and reads `hud` for 4 s.
  - Rook's clock, 06:00 to 06:18 over one talk. Owner: the main session.
  - Fenwick stepping onto the hero's cell. It stays on explorer.md, since the explorer sat out.
- Closed as stale: the five items from 2026-12-04 (the pond, the crab's claws, the Next line in the sea cave's first room, « Petite Gelée », and Bram's « ! » after Quest markers are turned off). The 2026-12-17 entry barred a fourth carry, and no ruling was recorded.
- New:
  - « The Whispering Forest » is missing from the charted Reach while the board names it (newcomer). PIX-670 (In Progress) covers it. Closed.
  - Iva stands among tall reeds that look pickable, but the Mirefen's tall reeds are scenery (newcomer, no look cited). Owner: the main session judges it from newcomer-fable/s09/look-002, then adds it to PIX-672 or drops it.
  - The wake line was gone before the look. Closed by the code: the plate holds a message 2 to 4.5 s.
  - After the board's « where », the first M opens on the Reach, and later ones on the town page (menus). Closed: as built, once (map_screen.gd:50-56).
  - The reed errand (above). Owner: the main session files it as a proposal for Tom. This is its fourth run, and the 2026-12-15 entry's "ask Tom, or file it" had no owner.

**Tool (lines for one play.py and harness ticket):**
- A key that reads a talk to its end: E while `open` lists the talk, then stop. E loops ran past the end of three talks and paid for a night.
- `start` writes into a folder that already holds a session, without a word. A resumed player overwrote a cut-off attempt's look-001.png.
- `look --out` advances the session's look counter, so a helper's looks leave gaps in the numbering.
- Closed: "no preset deals a wayside moment". `--post open --day N` deals the day's moment: Gil at overworld 28,34 on day 9, the lost courier at saltmere 38,16 on day 26 (flows.d/wayside_moments.txt).
- Still open:
  - `--deed legend:<id>`, `--deed grudge` and `--deed house:improved` leave their fields unfilled;
  - `--legend` grants no trophy;
  - `inventory heavy chest` shows the old gold;
  - `--foe-distance` leaves the hero facing up;
  - Quit to title in a `--story` session;
  - `keys` carries no `errors` and can't type « é »;
  - `start` has no deadline and doesn't name the port's holder;
  - an unknown id still boots, and a one-id flag given twice is dropped without a word;
  - no preset fields a mixed pack (the turncoat bowman's line).

**Rules to change** (the main session checks each against the code at its head as it folds it in):
- SKILL.md:
  - the run needs the account to itself (:16);
  - four Focus checks (:18);
  - a caption's whole hold is Tom's (:44);
  - send E alone inside a talk (:73);
  - Don't report: the name card after a fight, and Esc on a talk's last line until Tom rules.
- triage.md: unchanged.
- lessons.md: this entry and its Lessons in force. 2026-12-15 moves to lessons-archive.md.
- players/newcomer.md and menus.md: the routes and lines below. fighter.md, explorer.md and french.md are unchanged.
- .claude/workflows/pixelheim-playtest.js:
  - whenToUse;
  - the Focus prompt's checks;
  - the Play prompt's resumed-folder line.
  - Models unchanged.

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
- A run needs the account to itself, from the build to the lessons, in a fresh 5-hour window with no release in flight. A player that is resumed plays in a new subfolder (2026-12-18): folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- A focus traces a claim through the function's own early returns, puts `w, e` before a `talk` flow's keys, puts a point's whole as-built list into every line that carries it, and writes a ticket's ground by its fault (2026-12-18): folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- Inside a talk, send E alone. How long a caption stays whole is Tom's call. A place's card comes back after a fight. Esc on a talk's last line is Tom's to rule on (2026-12-18): folded into `SKILL.md`.
- The newcomer looks right after a fall, walks to a place before calling a line wrong, and has the wayside, wish and Ashes-mayor presets. The menu tester has the trophy preset and the map's key and page turns, and reads `open` before Esc (2026-12-18): folded into `players/newcomer.md` and `players/menus.md`.
- Both stay on Fable (2026-12-18).
