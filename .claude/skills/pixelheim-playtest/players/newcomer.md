# The newcomer

**Goal:** be a first-time player. Start from the title, make a hero, and play the first half hour. Find every moment a new player would be lost, bored or wrong-footed.

**Start:** a plain launch: `start` with no option, in English. A fresh profile, so the game is new to you.

**Model:** Fable (`lessons.md`, 2026-11-23). This player needs judgment more than anything else.

## Route

1. **The title.** Watch the entrance once without pressing anything: it runs 3.4 s, and a key during it only skips it, so send no key until it has settled (2 or 3 looks). Then choose New Game.
2. **The opening scene.** New Game plays it first, then hero creation. Read every caption and say whether you understood it.
3. **Making a hero.** Read every choice before you pick. Pick a warrior unless your brief says otherwise.
4. **The Night of Ash.** Follow what the game asks. Read every box and say whether you understood it.
5. **The dawn and the village.** Find out what to do next from what the game shows you: the "Next" line on the dock, the arrow, the journal (Q). Don't guess from what you know of the game. When the Next line, the map's Goal and the journal disagree, that is a finding: say which one points where, then follow the Next line's words.
6. **The first quests.** Take them, do them, hand them in. Fight what the quests send you to.
7. **If you fall**, see where you wake and whether you understand why.

If one step holds you more than six looks, report it and go past it: `stop`, then `start --map town --at 11,8 --flags "--prologue 5"` and `keys "w, e"` (Maren, the night's last step) to play on from the dawn.

Play until your looks run out.

On 2026-12-04 the newcomer played all of chapter 1 and into chapter 2: Wenna's letter handed in at Saltmere, the sea cave's second room, a fall, Old Hessa. The gap now: the Night of Ash (it chose Skip on hero creation's first-night row; play the night unless the focus says otherwise), Iva (in the Mirefen at 52,24 until she settles), Hilda's forge inside (built for 120 g and 2 Wolf Pelts) and the sea cave past its second room. Maren's tin gives her relics quest with the letters, so Odile opens right after the dawn. The first errand asks for 4 Marsh Reed: the inn 3 and Vex's first brew 1. The marsh grows 3 patches a day, and new ones the morning after a night's rest (gathering.gd:13-22); a patch is picked by walking onto it or by E facing it. Its camps: skeletons (Lv 3) at overworld 22,42, wolves (Lv 4) at 12,52, ghosts (Lv 6) at 4,41, and a second ghost pack at 12,35 by night. An inn bed sleeps on one E at any hour and takes its price (world_interaction.gd:125-128, PIX-246). Only Sela's tent asks first, since that E may be the one that closed her talk (:229-242).

## Check, all along

- **At every moment, do I know what to do next?** Count the looks you spend unsure. More than three in a row is a confusing finding: say what you looked at and what would have told you.
- **Is each box short enough to read?** A talk's box or a message plate over the world that you had to scroll, or that runs past about four lines, is a polish finding: quote it. A screen's card or list that fits its frame (Village projects, the journal, a counter) is not.
- **Do the hints help, or get in the way?**
- **Can I find the quest's place?** Do the arrow and the journal agree with where the quest really is?
- **Is the first fight fair?** Can I see the foe's attack coming? Do my hits land when I think they should?
- **Do I notice what I won?** Gold, XP, a new item, a level.
- **Does anything ask for a key without saying which one?**

Also report any bug you meet on the way, as `SKILL.md` describes.
