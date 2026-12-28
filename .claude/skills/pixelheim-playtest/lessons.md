# Lessons from each playtest

After each run, the orchestrator (Opus, the main session) adds what the run taught, newest first, and changes the rules it points at. **A lesson here overrules `SKILL.md` and the players' pages** until it is folded into them. Check every claim a lesson makes about the game against the code before you fold it in.

Each entry holds:
- the date, the game version, the players and their models;
- findings sent, confirmed, flaky, dropped; the issues filed;
- what each model did well or missed (for the comparison runs);
- the rule it changed, and where.
- for each item seen but not sent, an owner: a page line asking a player to send it (the pine block, PIX-636), the main session filing it from its cited look, or a ruling as a verdict for Tom. The next entry closes it or carries it. An owner line that asks a player to send an item is checked against the code first, like any lesson.

## Runs

### 2026-12-28, v0.495.0 and its v0.496 build (is it ready for strangers? nine players, then five)

**Players:** nine agents on v0.495.0 in the morning, one leg of the game each, then five on the build that held their fixes: a first hour, the same in French, the sea, the Ice Cave and the Hollow King. No workflow and nothing filed (Linear is at its free issue limit): the main session triaged each report against the code and fixed what held in v0.496.

**What held:** all five of the second round said the game is ready for strangers. The first nine's worst findings came from walking on: past a region's line the numbers over the blows, the wins and the sight of the hero behind trees were lost for the rest of the session. The five's worst was a bone knight that stood beside the hero for ever, a pixel short of where it tells its blow.

**What it taught:**
- **Walk from one region into the next before judging a fight.** A preset sets the hero down on one map and never sees what the crossing breaks. Owner: every field and fight leg.
- **Read the players' notes while they play, and fix as they go.** Each leg wrote to a file of its own. Half of the fixes stood before the last report was in, and the second round tried them.
- **End on a save.** Each of the five copied their hero (`copied.txt` in the session's folder), and those five files are now `test/fixtures/alpha`: every later version must open them.
- **A foe that does nothing is measured with `hurt`** (`alone fight hurt --foe-left 1 --wait 9`, then read `hp=`). Without it the hero loses nothing and the flow proves nothing.
- **Give a hero set down deep in the story every scene they would have seen** (`vault_door` before the Vault), or the Next line leads them somewhere a real one never goes, and the player reports that.
- Told and left: 49 pieces of Sea Glass sell for 392 gold (the general economy), two golems that read as one lump in the shafts' gallery, the reed patch that looks like a nest, Right at the end of a shop's shelf turning to the next tab.

### 2026-12-26, v0.483.0 and its v0.484 build (the whole game in eight legs, no workflow)

**Players:** eight agents, one leg each, 50 minutes and about 90 looks. Mine, fort, snow and nights played v0.483.0 in the morning, the day the whole world was redrawn. Vault, french, book and deep played in the afternoon, on a build that already held the morning's fixes. Nobody hit a limit, but the four afternoon legs waited for one to pass. Nothing was filed (Linear is at its free issue limit): the main session triaged each report against the code and the pictures, and fixed what held in one bundle, v0.484.

**What held:** no crash and nobody stuck for good. The story's end, the fights and the pages were praised in every report that reached them. The worst findings were things the redraw had moved: a hut on Blackiron's road over the quest giver, a copse on Greyhold's road, a hero lost under a great foe, beasts turned the wrong way, the collar still on Fafnyr's neck after the scene that takes it off, the last scene cutting its lamp in half. The mouse gave the rest: a first click sold, drank, and took a class path for good.

**What it taught:**
- **After a redraw, look at every story scene and every great foe's entrance again** (`--story <id> --wait N`, `--at` by the lair) before the players do. They are framed for the old sizes, and no flow sees it. Owner: the main session.
- **`play.py` has no mouse and no finger.** The book's player made itself a copy with both, and found five things no key can find. Give the next menus player a way to click, tap and swipe. Owner: the main session, in the clean-up release.
- **A test for each kind of finding, not for the one found:** every villager in plain sight, every road walkable, no shop's good worth more than it costs. Each of those tests found more than the players had.
- **"Too easy" is measured before it is believed.** The deep player felled the Hollow King without dodging. Six classes standing still were timed against him: all fall but a warrior built to stand. Left as it is.
- **A key's letter depends on the board.** On a French Mac the map's key is the comma, and its cap read as a full stop. Look at the footers once with an AZERTY board.
- Told and left: Ironheart's bands over the walls, floors of the Vault that share a hall, « Large » shortening the rank-up's gains, the thumb buttons over the book on a 16:9 phone (no phone work for now).

### 2026-12-22, v0.466.0 (the fifteenth run: a focus on v0.455 to v0.466, five players on Fable)

**Players:** all five, on Fable (claude-fable-5-2 in each transcript), with 70 looks each and no comparison. The focus covered v0.455 to v0.466:
- all: talks as built since v0.456 and v0.459 (PIX-671, PIX-676: Tom ruled that Esc or a step on a talk's last line counts as heard), Godot 4.7.2 (v0.463, PIX-675), and an empty Linear;
- newcomer: real play past chapter 2, with the talks on the way;
- fighter: the legend's gold outline, an overloaded hero in a fight, packs spreading round the hero, the Frost Wolf's coat;
- explorer: rims, the snow, stumps and Barker Jory's cry;
- french: « Trop lourd », the trophy wall, the Bestiary's places, Jory's cries and the map's names;
- menus: the larger map page and its key, the weight line, every screen's way out, the trophy wall, the Bestiary and the ending's closing captions.

The Focus step made 28 corrections, each with a file:line. Claims wrong as given:
- "Esc on a talk's last line counts as heard": not at a question (Esc is « not yet », a step chooses an answer) and not in a must-hear talk (E alone);
- "a story talk left early never moves the story": a ready hand-in, the Night of Bells' heal, Iva's and Loras's services and a deed word still come on any close;
- "the key's two places": there are three;
- "The Whispering Forest named on the charted Reach": only from the village;
- "stumps are stepped round": only when walking up into one;
- "trophies hang on the wall": the shelf stands only in the tier 2 and 3 houses.

It missed four things:
- the trophy's name. `home` gives `gem`, which is « Flawless Emerald » / « Émeraude parfaite » (catalog.json:490), not « Gem » / « Gemme ». Both trophy readers noted it;
- a preset for the two must-hear talks (all five players were told of them) and for a lightning flash over dead trees (`storm --strike held`, features/storm/harness_flags.txt:4-5). Only the fighter reached one, the Hollow Captain, with a preset of its own. Nobody reached the quake's talk (flow `morvax`);
- the map's « left off from the Ashenreach » rule in the fighter's line. Its point (a) sent it to the map, and the rule sat only in menus (a) and french (e). One drop;
- a way to the chest's shut line: `inventory heavy chest` faces the nook chest, whose find is gold, and a gold find is never too heavy (spoils.gd:313-314).

The run played v0.466.0 (afe18c26, merged at 11:22 CET, built at 11:22). Nothing merged from the build to this step. Phases (UTC): Focus 10:23-10:44, Play 10:44-11:14, Triage 11:14-11:29, 7 replays 11:29-11:36, Filing 11:35-11:41. All five played at once, 20 to 29 minutes each, and none hit a limit. The Focus step, triage, the replays and this step ran on claude-opus-5-5. Build and filing ran on Sonnet.

**Findings:** 51 sent. 33 held, in 32 items (one merge: the loot column, fighter and french). Triage also took 2 items from the French reader's summary: the inn bed, and the dawn card, which the newcomer had sent too. That makes 33 items in all. 18 were dropped, all at the merge. Triage replayed 7, and all 7 were confirmed, 2 of them with no picture from the player (the dawn card, the inn bed). Filed:
- S3, confirmed by replay:
  - PIX-682: orcs pile on one side of the hero at the Ash Fields tent (fighter). Packs.spread at ash_1, a pocket of the north rim with the tent east;
  - PIX-683: with Large text, the French Next line runs off both edges (french). world_hud.gd:137-153 has no width cap;
  - PIX-684: the builders' shared line « on l'aura monté » doesn't agree with the project (french). town.gd:422 puts it on all four builders;
  - PIX-685: a snowy wood west of Greyhold cut off in a ruled rectangle, with a straight seam below it (explorer). Likely the far ridge showing where no pad covers it (seam.gd:369-378);
  - PIX-686: a block of one small pine in rows at the Reach's north-east rim (explorer). This is the `ash` region's free look meeting the green wood on the region's straight edge (woods.gd:181-182). test_woods skips free trees on purpose;
  - PIX-687: an inn bed takes 10 gold on one E with no price asked (french's summary). **newcomer.md:28 gives this as built.** See the false alarms;
  - PIX-688: the dawn's « Pixelheim / Day one » card says « E next », but E does nothing (newcomer; the French reader in text). dawn_screen.gd:392-393 answers E only in the talk phase.
- S4: PIX-689 gathers 26 nits (newcomer 3, fighter 2, explorer 7, french 8, menus 7, with one merged).

| session | looks | sent | held | dropped |
|---|---|---|---|---|
| newcomer (fable) | 69 (74 taken, 5 unread) | 11 | 4 (688 confirmed; 3 nits) | 7 |
| fighter (fable) | 62 | 6 | 3 (682 confirmed; 2 nits) | 3 |
| explorer (fable) | 68 | 11 | 9 (685, 686 confirmed; 7 nits) | 2 |
| french (fable) | 67 | 13 | 10 (683, 684 confirmed; 8 nits), plus 2 from its summary (687; 688 with the newcomer) | 3 |
| menus (fable) | 69 | 10 | 7 (7 nits) | 3 |

33 of 51 held (65%, against 53% and 79% in the last two runs). Of the 18 drops, 13 trace to a page gap, a focus line or a rule the player broke (below). No drop was a misread picture.

**False alarms, and the rule that stops each:**
- Five drops were by design with no page line:
  - "Sela's plate still says « Wear it. » after the cap is on" (newcomer). A plate holds its reading time, 22 letters a second, 2 to 4.5 s (world_messages.gd:48-54). The French reader's tent line, an *instruction* left up past a door, held as kin of PIX-656. Rule: SKILL.md's Don't report says a plate outlives its moment by its reading time. Only an instruction that no longer holds past a door or a screen is a finding.
  - "A pack of Lv 3 skeletons fights a level 10 hero" (fighter). `fight pack` sets every member hunting (harness_steps/combat.gd:124-130), and fright is weighed only from idle (enemy.gd:405-410). Rule: fighter.md:12 says `fight pack` never shows a pack taking fright, so judge that at a camp in play.
  - "Felled by the legend: the gold is just gone" (fighter). Nobody keeps the toll after a fall to a legend, a boss, a deep floor's foe or a harness `fight` foe (world_foes.gd:688: spawn_id "", fights_like_boss, Depths.below, `legend`). fighter.md:49 says only "the wild pack's foe keeps the toll". Rule: fighter.md:49 names the exceptions.
  - "The stair up on the Deep's floor 6 leaves the Deep" (explorer). Floor 6 starts a tier, and its stair up leads to the bottom floor, vault_5 (depths.gd:291-306, :330-334). Rule: explorer.md's Deep line says so. Whether the stair should name where it goes is Tom's.
  - "Hilda's Salvage breaks an item on one E" (menus). A counter's single-row actions act on one E. Only Sell all junk asks (SellTab.asking_junk). Rule: menus.md's Check says so.
- One drop came from the focus: "The board says « Last seen: the Whispering Forest », a name the map doesn't show" (fighter).
  - The fighter's point (a) sent it to the map to match the outline's gold. The rule that the forest is left off from the Ashenreach (map_screen.gd:1017-1019) was only in menus (a) and french (e).
  - Rule: SKILL.md:18 and the Focus prompt. A line that sends a player to a screen carries that screen's as-built facts from the other lines.
- Four drops were design doubts or taste that the player sent as findings:
  - the newcomer's "a giver's talk is two chatter lines, then the ask" and "the mayor says the same three lines on every visit";
  - the explorer's "the City's lamps light no ground". explorer.md:49 says "a lamp with no light", which reads as if it covered how far the light falls;
  - the menu tester's "the Flawless Emerald is a blue-teal stone".
  - Rules: SKILL.md's Don't report says how a talk is written, and that it repeats on a later visit, is Tom's. A line that repeats the line before it, or that the game contradicts, is still a finding (PIX-672's giver and Jory items). explorer.md:49: a lamp lit with no glow at all is a finding, and how far its light falls is Tom's.
- Two drops broke a rule the player already had:
  - "The Letters header says 0 of 5 when Maren hands over four" (newcomer). The same look showed the fifth row, « Maren keeps this one » (PIX-614). Rule: newcomer.md's Check says the header counts five.
  - "Village projects: no full stop, two colons in one sentence" (french). french.md:40 already says a form the house style doesn't name is not a finding. Rule: french.md:40 names these forms as examples.
- One drop came from a claim checked by `foes` after the moment: "the Bestiary says the slime splits, but none did" (french).
  - The line shows only once the split was seen (codex_screen.gd:139-142, trick_brain.gd:345-346), and the halves fell before `foes` was read.
  - Rule: SKILL.md:118. Something that "never happened" needs looks across the moment, not a state read after it.
- One drop was taste in French: « (en vitrine) » beside « l'étagère ». Rule: french.md:37's "one place written two ways" covers the game's place names, not an idiom.
- One drop came from a scene the player never looked at: "the opening shows no caption for 23 s" (newcomer).
  - The climb is staged with no words, story.json opening 24.7 to 48.8 s: the third caption, at 16.5 s, holds 8.2 s over the cuts (cutscene.gd:100-102, PIX-575).
  - Rule: newcomer.md says so, and how long it runs is Tom's.
- Three were weak or unproven: the chest in the sea cave (no look of the E, with no looks left), the card touching a loot float, and the hint plate over the gate. No rule beyond the newcomer's looks kept back (below).
- **A triage ruling against a page:** PIX-687 (the inn bed takes its price on one E) was filed as an S3 bug. newcomer.md:28 has said since 2026-12-04 that this is as built (world_interaction.gd:125-128, PIX-246). Sela's tent asks only because its E may be the one that closed her talk (:220-231, PIX-486). The French reader's page doesn't carry the line, and triage read only the finder's page.
  - Rules:
    - triage.md step 1 checks a finding against SKILL.md's Don't report and every player's page, not only its finder's;
    - the bed's line moves to SKILL.md's Don't report.
  - Settled since: under Tom's go-ahead the bed asks its price first (PIX-687, built in its own PR). SKILL.md's Don't report gives the one E as fixed in PIX-687.

**Stuck or wasted looks:**
- The newcomer ran out of looks on the sea cave's floor 2. Floor 3, the Tidecaller and the wake were read from state only.
  - Four of its findings had no picture, and the chest's drop came from that.
  - It took 74 looks and read 69, so five pictures were never read.
  - Rule: newcomer.md says to keep 5 looks back for a fall's wake and the last finding's picture, and to read every look it takes.
- A blind Esc after a missed E opened the pause menu (newcomer). menus.md:5 has the line, newcomer.md doesn't. Rule: SKILL.md:43 says to read `open` before an Esc sent after a talk or screen may have closed.
- `i, s, s` in one command landed one row short (newcomer). SKILL.md:43 says I opens the pack with no wait of its own. Owner: the main session checks inventory_screen.gd and world.gd:259-263, then either adds the wait to SKILL.md:43 or makes it a tool line.
- The must-hear talks: four players had no preset. The fighter found the Captain's with `--role warrior --level 10 --map cellars_hall --at 28,8 --flags "fight --foe hollow_captain --foe-left 0.33"`. The quake's talk is flow `morvax`: `--map morvax_forge --flags "--ready letter_morvax --talk-to mountain_morvax"`, then `e, e, e, wait:1.6`. Rule: SKILL.md:18 and the Focus prompt give a preset for every case in a point's as-built list, its exceptions too, or say it is left out.
- `start` with `fight --foe duchess --foe-left 0.05` (a name, not a foe id) never returned, and `stop` hung too. The fighter killed its own daemon, Chrome and clients by pid (s15-duchess-try). SKILL.md:81 says a wrong foe id boots as a nameless Lv 1 foe. Rule: SKILL.md:81 adds that with `--foe-left` it hung, and to check a foe id against combat.json before `start`. Tool line.
- A 0.05 s tap doesn't always turn the hero; 0.1 s does (fighter). Rule: SKILL.md:47.
- Blackiron 48,30 (explorer.md:22) handed a level 10 hero over 10 cells from the goblin spears' camp (mines_3 at 38,30, Lv 6), and they hunted it. Rule: explorer.md:22 uses level 12 there.
- The explorer found the avalanche open after starting in the Frostgate, and took it for the harness. It is the game: a gate stands open once the ground past it was seen (gates.gd:15-19). Rule: explorer.md's Check says so.
- The menu tester found that `--at` moves the clock on (06:00 to 06:08 at overworld 40,35, replayed twice).
  - The harness counts the walk from the spawn to `--at` as minutes, unless `--hour` is given (harness_steps/world.gd:50-53).
  - This closes Rook's clock from 2026-12-17.
  - Rule: SKILL.md's Don't report. Tool line: `--at` should reset the walk as `--hour` does.
- The French reader's walk helper failed on Nell. Villagers wander, and Fenwick's `--talk-to` opened from two cells off. Tool line: a "walk to a villager" command.
- The French reader didn't send five word faults it read only in `text`. Triage took two of them from its summary and confirmed both (the inn bed, the dawn card). Rule: french.md and SKILL.md:118. A word fault read from `text` or `hud` with no look is sent with its state and steps, and triage takes its picture (triage.md step 2).
- Budget:
  - All five spent their budget or near it: 69, 62, 68, 67, 69. The French reader spent it for the first time in three runs.
  - Context peaked at 266K (explorer) to 366K (fighter).
  - With all five at once in a fresh window, play took 20 to 29 minutes and no player hit a limit. SKILL.md:16's rule held.
- Good habits:
  - The fighter's st.py, until.py, brawl.py and duel.py timed modes and paces without looks, over 47 sessions.
  - The explorer took four mid-walk looks for rows popping in, and cropped only to check what it already saw.
  - The French reader logged every state to states.jsonl.
  - The menu tester polled the ending's captions every 0.15 s.
  - Every player stopped every session. No line showed in `errors` in any look or state.

**Checklist items nobody reached:**
- newcomer:
  - not reached:
    - chapter 3. It fell to the Tidecaller as a Lv 4 warrior, and read floor 3 and the wake from state only;
    - the wayside moment (the fourth run);
    - a wish heard twice;
    - Hilda's buckler, Wren's pelts and Bram's second quest;
    - the must-hear talks;
  - reached at last:
    - the furthest real play yet, chapter 2's last step;
    - Odile with her question (asked since 2026-12-15);
    - the third reed, the inn funded and Vex's first brew;
    - all three floors of the sea cave;
    - the Post opening in real play, about 1.5 minutes after Wenna's letter.
- fighter:
  - not reached: the legend's outline during the dissolve itself, a step on a talk's earlier line, and the quake's talk;
  - reached at last, all asked since 2026-12-17:
    - the mage's and the rogue's own runs (the dagger at Lv 4);
    - a volley lane against a wall;
    - a pack of shades;
    - Reduce motion on the King's tiles and rain;
    - also the paladin, cleric and necromancer.
- explorer:
  - not reached:
    - a lightning flash over dead trees (no preset given);
    - Fenwick's Keep his secret;
    - the Mirefen's and Saltmere's other rims;
    - the shafts' and cellars' stairs;
    - the inn's, smithy's and hall's doors;
  - reached at last:
    - Fenwick's Tell Ulla;
    - the shove, twice (held);
    - the Deep's floor 5 to its end, and floor 6.
- french:
  - not reached:
    - a legend's trophy on the shelf (the third run);
    - Nell's talk;
    - What's new in full (`text` cuts at 2000 characters);
    - the must-hear talks;
  - reached at last:
    - the Night of Ash in real play to its end;
    - What's new below v0.441;
    - the bank;
    - the Night of Bells' first beat;
    - Odile's question;
    - a fall and the inn's dream;
    - seven far villagers.
- menus:
  - not reached:
    - the must-hear talks;
    - the chest's shut line and its tooltip (no preset reaches it);
    - the key under the waypoints (nothing reaches it);
    - Reduce motion and the Display rows;
    - the Night of Ash past the well;
    - the other Town wishes by picture;
    - an owner's line other than the mayor's;
  - reached at last:
    - the saves screen's duplicate, copy, paste, delete and bring back;
    - the Language reload from a plain launch;
    - a rebind;
    - the mayor's wish line;
    - three Town wishes;
    - the home's workbench and nook;
    - the Night of Ash to the cap.

**Fable on every page (no comparison):**

| player | Fable, last run | Fable, 2026-12-22 (v0.466) |
|---|---|---|
| newcomer | 2026-12-18: 70 looks, 7 sent, 4 held | 69, 11, 4 (688 confirmed). Its drops are design doubts that belong in the verdicts, plus two guesses made after its looks ran out |
| fighter | 2026-12-17: 65, 8, 7 | 62, 6, 3 (682 confirmed). One drop each from the preset, a page line and a focus line |
| explorer | 2026-12-17: 59, 10, 7 | 68, 11, 9 (685, 686 confirmed). Its best run, and its two drops were taste and a design |
| french | 2026-12-17: 44, 10, 8 | 67, 13, 10, plus 2 from its summary (683, 684, 687, 688 confirmed) |
| menus | 2026-12-18: 66, 10, 5 | 69, 10, 7 |

- **Verdict:** all five stay on Fable, and Opus stays the stand-in. 7 of 7 replays were confirmed, and no drop was a misread picture. Triage on Opus held one finding against a page line (PIX-687), so its rule changes. Its model stays.

**Verdicts for Tom (from the summaries, not findings):**
- Talks:
  - Every player found the new rules as built: Esc or a step on the last line hears the talk out, Esc on an earlier line moves nothing on, Esc at a question is « not yet », and a ready hand-in still goes in.
  - The Hollow Captain's stand-down takes E alone (fighter).
  - Does a new player know that Esc on the last line takes the quest? Yes (newcomer). The « Quest accepted » plate shows at once, and Esc does what « E close » does.
- Godot 4.7.2: no `errors` line in about 335 looks across five players. Nothing in play looked changed.
- The legend's outline: clear by day and at 23:00. At night it is what makes Duchess readable from 6 cells. Under the hit flash only a sliver shows. Duchess has 687 HP at Lv 6, and her prize for a warrior was an INT staff.
- Overload:
  - Fair: 12 cells light against 9 overloaded, the roll unchanged, and one 1.5 s hold left a Lv 5 orc behind.
  - Worn rows still print their weight, so the rows add up to 145 against 127 on the bar (menus).
- The ring:
  - In the open it reads well: three foes about 120° apart, one biting.
  - At the tent it fails (PIX-682).
  - A sword can't reach a waiter at 28 px, so shushing a loud one takes a step, which reshuffles the ring.
  - A bowman stands 3 cells out and roars from there.
- The Frost Wolf: icy blue-grey, apart from the Dire Wolf, and readable on snow.
- Rims and snow:
  - Mixed woods on all nine maps, with no pop-in.
  - The Reach's north-rim snow edge reads natural, and both verges take it alike.
  - The Mountain Road's ash-brown wood is very dense and even and reads as a carpet. It is staggered pines with a few round crowns, not in rows (judged here from explorer-fable/s17/look-002).
- Stumps work as built. Jory's cry stays clear of his neighbours (explorer, french).
- The map:
  - From the Ashenreach with the Gate chosen, « Pixelheim » is dropped too, and the chosen ring, the goal diamond and the tag cover the village (menus, s17-map-reach/look-002).
  - The board names « the Whispering Forest » (fighter) and « the Sunken Marsh » (menus, s22-bounty/look-003) where the map leaves them off.
- The ending's closing captions: Come home stays whole 3.0, 2.8 and 3.0 s. Stay with them stays about 2.2 s each.
- Newcomer, the route:
  - The reed errand still leads between camps (the fifth run): patch 2 at 15,58 lies 5 cells from the wolves' fire.
  - The wolves chase on the road at 16,57. In Saltmere, two gunners (Lv 5) and a crab chase a Lv 3 hero to the cave mouth.
  - A Lv 4 warrior took the Tidecaller from 1577 to 640 HP on 2 potions, then fell.
  - The three bucket trips, about 20 cells each way, drag a little.
  - First fights are fair, and wins are noticed. Map travel to the Gate is free from anywhere.
  - Design doubts it sent as findings:
    - the opening's climb with no words (about 24 s);
    - the Letters header « 0 of 5 » with four in the satchel;
    - a giver's two chatter lines before the ask;
    - the mayor's three lines before every ledger.
- Fighter:
  - A Lv 20 warrior beat the Hollow King alone in 35 s, standing still.
  - A Lv 4 dagger rogue lost 48 of 55 HP in 10 s to three Lv 4 wolves.
  - A Lv 10 paladin is empty after four skills, with no MP coming back.
- Explorer:
  - Fenwick's Tell Ulla pays 180 gold before Ulla is told anything.
  - The Deep's floor 6 stair up names no place.
  - The City's lamps light no ground.
- Menus: Salvage on one E (should an epic piece ask?), and the Flawless Emerald's colour.
- The inn bed: one E sleeps and pays, as built. Should it show its price first? (PIX-687, above.) Settled: it asks first.

**Seen but not sent:**
- Carried from 2026-12-18:
  - The E cap over Pip while E opens the board. This is its third carry, and PIX-672 (Done) doesn't hold it. Owner: the main session replays it while folding this entry, or closes it. No further carry.
  - The « it's raining gold! » line after the King's fall (third carry). Owner: fighter.md's route, with `--role warrior --level 20 --map vault_5 --at 44,9 --flags "fight --foe hollow_king --foe-left 0.03"`, then `hud` read every 0.5 s for 4 s after his fall.
  - Rook's clock: closed. It was the `--at` walk (harness_steps/world.gd:50-53).
  - Fenwick's shove: closed, held in PIX-689.
  - Iva's tall reeds. Owner: the main session judges them from 2026-12-18 newcomer-fable/s09/look-002 while folding, or closes them. No further carry.
  - The reed errand as a proposal for Tom. The 2026-12-18 owner line wasn't acted on, and Linear holds no such issue. Owner: the main session files it now (the fifth run to say so).
- New:
  - The avalanche open from the Frostgate side (explorer): closed by the code (gates.gd:15-19).
  - The Mountain Road's wood (explorer): a verdict, above.
  - The Greyhold north-west lawn's steps (explorer, crop): as built, judged by the replay.
  - The Skills card's « 1,1x FOR en dégâts » (french, text only; fr.po:23148-23149). The triage note named it, but PIX-689's nook item leaves it out. Owner: the main session adds it there.
  - « Terminée : 1 quête : La Course au fromage. » has two colons (french): closed, a form the house style doesn't name (french.md:40).
  - « La remettre à Sela l'aubergiste » has no noun (french): closed. English « Hand it in to %s. » has the same pronoun (bearing.gd:183), so it is the line's writing, Tom's.
  - The weight rows against the bar, « Pixelheim » dropped from the Ashenreach, and the board's places the map leaves off (menus): verdicts, above.
  - « Saved just now » over three empty slots in a harness session (menus): a tool line.

**Tool (lines for one play.py and harness ticket):**
- A wrong `--foe` id with `--foe-left` hung `start` and `stop`.
- `--at` without `--hour` counts the walk from the spawn as minutes (harness_steps/world.gd:50-53).
- `inventory heavy chest` opens the nook chest (+60 gold): a gold find is never too heavy (spoils.gd:313-314), so no preset reaches the shut chest's line.
- A harness session's pause menu says « Saved just now » over three empty slots.
- `text` cuts at 2000 characters, so What's new can't be read whole.
- `fight pack` can't show a pack taking fright (every member hunts).
- `fight` in town puts Bram inside the ring.
- A "walk to a villager" command (french, newcomer).
- Maybe: `i, s, s` lands a row short (above).
- Still open:
  - a key that reads a talk to its end;
  - `start` writes into a folder that already holds a session;
  - `look --out` advances the counter;
  - `--deed legend:<id>`, `--deed grudge` and `--deed house:improved` leave their fields unfilled;
  - `--legend` grants no trophy;
  - `--foe-distance` leaves the hero facing up;
  - Quit to title in a `--story` session;
  - `keys` carries no `errors` and can't type « é »;
  - `start` has no deadline and doesn't name the port's holder;
  - an unknown id still boots, and a one-id flag given twice is dropped without a word;
  - no preset fields a mixed pack.

**Rules to change** (the main session checks each against the code at its head as it folds it in):
- SKILL.md:
  - Tom's ruling on a talk's last line (:73, :147);
  - three Focus checks (:18);
  - read `open` before a blind Esc (:43);
  - a 0.05 s tap (:47);
  - a wrong foe id with `--foe-left` (:81);
  - looks across a moment, and word faults with no look (:118);
  - Don't report:
    - a plate's reading time;
    - a talk's writing;
    - a talk left early;
    - the inn bed, fixed in PIX-687;
    - `--at` and the clock.
- triage.md: check a finding against every page and Don't report.
- lessons.md: this entry and its Lessons in force. 2026-12-17 moves to lessons-archive.md.
- players/*.md: the lines and routes below.
- .claude/workflows/pixelheim-playtest.js:
  - the Focus prompt's three checks;
  - the Triage prompt's page check.
  - Models unchanged.
- Linear:
  - PIX-687: settled, the bed asks its price first;
  - the reed errand is filed as a proposal;
  - PIX-689's nook item gains the Skills card.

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
- Inside a talk, send E alone. How long a caption stays whole is Tom's call. A place's card comes back after a fight. Esc on a talk's last line was Tom's to rule on (2026-12-18), and he ruled (v0.456, v0.459): folded into `SKILL.md`.
- The newcomer looks right after a fall, walks to a place before calling a line wrong, and has the wayside, wish and Ashes-mayor presets. The menu tester has the trophy preset and the map's key and page turns, and reads `open` before Esc (2026-12-18): folded into `players/newcomer.md` and `players/menus.md`.
- Both stay on Fable (2026-12-18).
- Tom ruled on a talk's last line (v0.456, v0.459): Esc or a step there counts as heard, a question's Esc is « not yet », and a must-hear talk takes E alone (2026-12-22): folded into `SKILL.md`.
- A focus carries a screen's as-built facts to every player it sends there, gives a preset for every case of a point, and names items by their catalog name (2026-12-22): folded into `SKILL.md` and `.claude/workflows/pixelheim-playtest.js`.
- A plate holds its reading time, a talk's writing is Tom's, an inn bed's one E is fixed in PIX-687, `--at` moves the clock, read `open` before a blind Esc, a legend is never a `--foe`, and look across a moment that "never happened" (2026-12-22): folded into `SKILL.md`.
- Triage checks a finding against every page and Don't report (2026-12-22): folded into `triage.md` and `.claude/workflows/pixelheim-playtest.js`.
- The players' lines and routes, the newcomer's chapter 3 preset among them (2026-12-22): folded into `players/*.md`.
- All five stay on Fable (2026-12-22).
