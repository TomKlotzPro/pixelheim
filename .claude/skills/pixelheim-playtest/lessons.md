# Lessons from each playtest

After each run, the orchestrator (Opus, the main session) adds what the run taught, newest first, and changes the rules it points at. **A lesson here overrules `SKILL.md` and the players' pages** until it is folded into them. Check every claim a lesson makes about the game against the code before you fold it in.

Each entry holds:
- the date, the game version, the players and their models;
- findings sent, confirmed, flaky, dropped; the issues filed;
- what each model did well or missed (for the comparison runs);
- the rule it changed, and where.
- for each item seen but not sent, an owner: a page line asking a player to send it (the pine block, PIX-636), the main session filing it from its cited look, or a ruling as a verdict for Tom. The next entry closes it or carries it. An owner line that asks a player to send an item is checked against the code first, like any lesson.

## Runs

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
