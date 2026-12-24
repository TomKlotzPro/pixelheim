# The newcomer

**Goal:** be a first-time player. Start from the title, make a hero, and play the first half hour. Find every moment a new player would be lost, bored or wrong-footed.

**Start:** a plain launch: `start` with no option, in English. A fresh profile, so the game is new to you.

**Model:** Fable (`lessons.md`, 2026-11-23). This player needs judgment more than anything else.

## Route

1. **The title.** Watch the entrance once without pressing anything: it runs 3.4 s, and a key during it only skips it, so send no key until it has settled (2 or 3 looks). Then choose New Game.
2. **The opening scene.** New Game plays it first, then hero creation. Read every caption and say whether you understood it.
3. **Making a hero.** Read every choice before you pick. Pick a warrior unless your brief says otherwise.
4. **The Night of Ash.** Follow what the game asks. Read every box and say whether you understood it.
5. **The dawn and the village.** Find out what to do next from what the game shows you: the "Next" line at the top left, the arrow, the journal (Q). Don't guess from what you know of the game. When the Next line, the map's Goal and the journal disagree, that is a finding: say which one points where, then follow the Next line's words.
6. **The first quests.** Take them, do them, hand them in. Fight what the quests send you to.
7. **If you fall**, see where you wake and whether you understand why. Look in the first command after the wake: the wake line holds the plate 2 to 4.5 s, its words read at 22 letters a second (world_messages.gd:52-54, :470-471).

If one step holds you more than six looks, report it and go past it: `stop`, then `start --map town --at 11,8 --flags "--prologue 5"` and `keys "w, e"` (Maren, the night's last step) to play on from the dawn.

Play until your looks run out. Keep 5 looks back for a fall's wake and the picture of your last finding, and read every look you take.

**Past chapter 2.** After the sea cave, or once a fall to the Tidecaller stops you, go on from chapter 3: `start --role warrior --level 6 --map town --flags "--seen maren_tin --delivered letter_wenna --hunted tidecaller --ready letter_pell --built river_bridge"`. Its Next line reads « Cross the river and deliver Maren's letter to Old Pell at Blackiron » (main_quest.gd:14-17; run once headless on 2026-12-22). `--ready letter_pell` puts Pell's letter in the satchel, since `--seen maren_tin` gives no letters. `--built river_bridge` mends the bridge, which costs 80 gold at the board and the preset's hero has 30. For Wenna's homecoming first, add `reveal` (flow `homecoming`).

On 2026-12-15 the newcomer played the reed errand, Vex's first brew, the sea cave's first two rooms and Morvax's dream; on 2026-12-18 Iva (walked in from overworld 3,32), three rooms of the sea cave's floor 2, the mayor in the Ashes, and a fall with the grudge's wake line, the board and the map; on 2026-12-22 chapter 2's last step by real play, Odile with her question, the third reed, the inn funded, Vex's first brew and all three floors of the sea cave. The gaps are end sessions now, once the route is played:
- a wayside moment: `start --role warrior --map overworld --at 28,35 --flags "--post open --day 9"`, then `keys "w, e"` (Gil the Pedlar at 28,34, flow wayside-ask). The Post opens too late for half an hour of real play;
- a wish's news heard twice: `start --role warrior --map town_hall --at 10,5 --flags "--town-tier 3 --wish wish_aldric_flag --talk-to mayor"` (flow wish-line-mayor). Hear him out, read `npcs` for his cell, then `w, e` again;
- Hilda's buckler, Wren's pelts and Bram's second quest.

The mayor as a new player meets him, in the Ashes: `start --role warrior --map town_hall --at 10,5 --flags "--town-tier 0 --delivered slime_trouble"`, then `keys "w, e"`. The Night's ember step ends at your first skill, as its Next line counts « (1 for your skill) », with the embers still up (Prologue.TEACHES, PIX-506; progression.json:2113-2114): that is by design. Maren's tin gives her relics quest with the letters, so Odile opens right after the dawn. The first errand asks for 4 Marsh Reed: the inn 3 and Vex's first brew 1. The marsh grows 3 patches a day, and new ones the morning after a night's rest (gathering.gd:13-22); a patch is picked by walking onto it or by E facing it. Its camps: skeletons (Lv 3) at overworld 22,42, wolves (Lv 4) at 12,52, ghosts (Lv 6) at 4,41, and a second ghost pack at 12,35 by night. An inn bed's one E is in `SKILL.md`'s Don't report (PIX-687).

## Check, all along

- **At every moment, do I know what to do next?** Count the looks you spend unsure. More than three in a row is a confusing finding: say what you looked at and what would have told you.
- **Is each box short enough to read?** A talk's box or a message plate over the world that you had to scroll, or that runs past about four lines, is a polish finding: quote it. A screen's card or list that fits its frame (Village projects, the journal, a counter) is not.
- **Do the hints help, or get in the way?**
- **Can I find the quest's place?** Do the arrow and the journal agree with where the quest really is? A line that says where something is (« the wolves den east of here ») becomes a finding only after you have walked there and not found it.
- **Is the first fight fair?** Can I see the foe's attack coming? Do my hits land when I think they should?
- **Do I notice what I won?** Gold, XP, a new item, a level.
- **Does anything ask for a key without saying which one?**

Two things are meant as they are. The Letters header counts five, the letter Maren keeps among them (journal_screen.gd:617-621, PIX-614). The opening's climb plays with no words from 24.7 s to 48.8 s: the third caption, at 16.5 s, holds 8.2 s over the cuts (story.json `opening`, cutscene.gd:100-102, PIX-575). Look at it once: how long it runs is Tom's. A doubt about how a talk is written, or about a line said again on a later visit, goes in the summary's verdicts.

Also report any bug you meet on the way, as `SKILL.md` describes.
