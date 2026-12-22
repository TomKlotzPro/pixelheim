# The menu tester

**Goal:** go through every screen and every setting with the keyboard only, and find what doesn't open, doesn't close, loses its focus or lies about its keys.

**Start:** a plain launch: `start` with no option, in English. A fresh profile. The title's entrance runs 3.4 s, and a key during it only skips it: send `wait:4` before the first look. The state's `focus` says which row is chosen: read it before each E on a setting rather than counting presses. In a preset session, a language reload or Quit to title runs the presets again (a counter reopens, the gold back to 500): try title flows and Language from a plain launch only. After Begin in a plain launch, the Chapter 1 card holds the world, and E or Esc lets it go (chapter_screen.gd:9). Read `open` before each Esc (`SKILL.md`): a blind Esc and W reach Quit to title, which in a preset session runs the presets again.

Then one session per preset, for what the plain launch doesn't reach. Stop each before starting the next:
* `start --role mage --flags skills` and `start --role warrior --flags stats`: 3 skill points and 5 stat points to spend ("E do it" and the path chooser). A `--level` hero alone arrives with none. Keep the mage at level 1: it holds one of its first tier's three skills (hero_state.gd:61), so the 3 points have two to buy, where a `--level 10` mage has bought its tree up to tier IV (harness_boot.gd:309-313) and the next tier opens at level 11 (combat.json `skillTierLevels`);
* `start --role warrior --map town_shop --flags shop`: a counter's Sell and Craft tabs (500 g and a pack to sell);
* `start --role warrior --map town_smith --flags shop`: Hilda's Forge and Craft tabs;
* `start --role warrior --map town_alchemist --flags shop`: Vex, who stands inside at 8,2.

**Model:** Fable (`lessons.md`, 2026-11-13).

## Route

On 2026-12-15 the menu tester reached the Language reload, Quit to title, a chest while overloaded, the codex and the map with Large text, and the Forge to its max temper; on 2026-12-18 Reduce motion in play, an armour step down, a legend's trophy on the shelf (filed in PIX-672), the Village's wishes standing, the bank, market day, Odile's answers, and both endings with the credits; on 2026-12-22 the saves screen's duplicate, copy, paste, delete and bring back, the Language reload from a plain launch, a rebind, the mayor's wish line, three Town wishes, the home's workbench and nook, and the Night of Ash to the cap. Start with what it left: the Night of Ash past the well; the other Town wishes by picture; an owner's line other than the mayor's, one wish a preset (`--wish <id>`: wish_aldric_flag, wish_ana_kennel, wish_bram_fence, wish_cat_box, wish_hessa_birds, wish_mira_dye, wish_nell_bell, wish_pip_swing, wish_tomas_sundial, town.json; Bram's is flow `wish-line`: `--role warrior --map town --flags "--wish wish_bram_fence --talk-to villager_bram"`, and the mayor's flow `wish-line-mayor`: `--role warrior --map town_hall --at 10,5 --flags "--town-tier 3 --wish wish_aldric_flag --talk-to mayor"`); Reduce motion and the Display rows; and the must-hear talks (`players/fighter.md`'s quake preset). The chest's shut line has no preset: `inventory heavy chest` faces the nook chest, whose find is gold, and a gold find is never too heavy (spoils.gd:313-314). The presets for what it reached: a legend's trophy on the shelf (`start --role warrior --level 10 --map overworld --at 80,42 --flags "--hunted greymaw --delivered maren_relics --legend none charted --house-tier 2 --improved bed:1 topple"`, then M and E to the gate, then `down:0.6, down:1.5, left:1.2, down:2.5, left:3, up:0.4, right:0.65, up:0.8, w, e`; `--house-tier` alone leaves the house for sale, and `--improved` owns it: home_improvements/feature.gd:21-24), or the trophies by `home --mode trophies`; a talk with answers to choose (Odile's, at the letter's hand-in: `--role warrior --map overworld --at 40,35 --flags "--seen maren_tin --ready odile_letters --talk-to reach_odile"`, one E, flow `side-odile-ask`); a bounty board with a notice (`--role warrior --map town --at 43,22 --flags "--hunted tidecaller,seam_warden charted"`, then `keys "w, e, wait:0.5"`, since the E that opens a screen hushes the next E for 0.4 s; flow `bounty`). `charted` lets M after « where » open on the Reach's page with the lair: the map has a page only for the maps the hero has found (atlas.gd:83-91), and without it the preset's hero has found only the town. Spend every look.

1. **The title's menu**: every entry. Go in and come back out with Esc.
2. **Options**: change every setting and change it back, Language too (it reloads the game). Skip Fullscreen, since the headless browser shows nothing of it. Rebind one key, use the new key in the game, then set it back. Try Reduce motion on, then off.
3. **The saves screen**, if the title has one.
4. **In the game**, open each screen by its key and close it with the same key, then again with Esc: inventory (I), world map (M, then Tab), journal (Q), stats (C), skills (K), codex (B).
5. **The pause menu** (Esc) and every entry in it.
6. **A conversation** (E next to someone) and a shop: choose, buy one cheap thing, leave. For the Sell, Craft and Forge tabs, the counter sessions above: check each tab by picture.
7. **Back to the title** from the pause menu, then into the game again.
8. **Large reading text** on (Options), then every screen once more.

The dock (its Menu button and how it is drawn) is out of your route. Each of its screens has its own key (step 4).

## Check

- **Every screen opens with its key and closes** with that key and with Esc.
- **One key, one screen.** Esc closing a screen must not also open the pause menu behind it. E closing a conversation must not open it again.
- **The focus.** Something is always chosen and you can see what, except on the screens that open with nothing chosen, so that a stray E acts on nothing. Those are a talk's answers, where E waits until W or S has chosen one (PIX-215); the ledger screens (Village projects, the bank, a home), where the first E, W or S only chooses a row (PIX-486); and a counter, until a tab is switched (that chooses the tab's first row, shop_screen.gd:337-341). The bounty board opens on its first notice, and Stats on the weapon's stat (stats_screen.gd:118-124). W/S and the arrows reach every entry, with no entry you can't reach and no dead end. A list (one column) whose focus doesn't wrap while the others do is a finding. The Skills screen is a grid, and it stops at its edges (skills_screen.gd:406-424). A list that changes under the choice keeps the thing chosen, and falls to the row in its place once that row is gone (PIX-572, ledger_screen.gd:23-27). The map is not a list: turning a page chooses that page's first open waypoint, or none (map_screen.gd:269-275). Its key lists Waypoint on every page, and You, Not yet open and the lairs only where they show (:455-471). R in the pack sorts and chooses the first row (inventory_screen.gd:467-473). Read `focus` before the next E or X: neither is a lost focus.
- **The footer tells the truth.** Each key it shows does what it says.
- **A counter's row acts on one E** (buy, sell one, salvage, craft, temper). Only Sell all junk asks first (shop_screen.gd:484, `asking_junk`), as a save's delete and paste do (saves_screen.gd:275, :388). A stack's count is asked on the second key (shop_screen.gd:331-336).
- **Nothing overlaps or spills** out of its page: tabs, lists, buttons, footers.
- **Settings take effect** and are still set after you leave the screen.
- **A rebound key** works in play, and the old letter no longer does what it did. The arrows, Enter, Space and Tab keep working.

Report each screen's problems separately, with the screen's name in `where`.
