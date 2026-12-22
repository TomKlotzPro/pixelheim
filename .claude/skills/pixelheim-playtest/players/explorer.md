# The explorer

**Goal:** walk where few players look closely and find what's broken in the world itself. Seams, holes, wrong layering, places the hero walks through or gets stuck on. The bridge-foot glitch in front of the village (fixed in v0.319) is the kind of thing to find.

**Start:** one session per place, each with a level 10 hero standing there, so the wild doesn't kill you while you look. For example `--role warrior --level 10 --map overworld --at 93,33`, or `--map town --at 40,4` for the village gate. Add `--flags night` for the night, or `--flags "--town-tier 0"` for the village in its ashes. The City's doors (`--flags "--town-tier 4"`, as the 2026-12-14 explorer walked them): the alchemist's at town 23,19, the shop's at 30,10, the inn's at 50,10 and the smithy's at 55,18. Stop each session before starting the next. Read `hp` and `foes` in `start`'s state: play runs while the maps beside are stitched (10.6 s at the jetty by night), and a foe may already have struck you.

Dungeons by id, at floor 1's way in: `--map cellars --at 4,27` (reached from the Greyhold keep), `--map shafts --at 4,28` (its way in is at blackiron 26,4), `--map seacave --at 5,25`, `--map icecave --at 4,25` (reached from the Frostgate's observatory). Floor 1's stairs down stand at cellars 40,2, shafts 38,3, icecave 38,2 and seacave 35,3: start one cell below (`--at 40,3`) and walk up. Floors 2 and 3 by map id (depths.json): `cellars_crypt` and `cellars_hall`, `shafts_gallery` and `shafts_blackseam`, `seacave_galleries` and `seacave_grotto`, `icecave_lake` and `icecave_glass`. A drawn floor boots at its own spawn with no `--at`; a planned one (crypt, gallery, galleries) takes `--at 3,9`, where its stair up leaves you (flows `cellars-down`, `shafts-down`, `cave-down`). Use level 20 in the ice cave: its Yetis are Lv 10 and hunt a level-10 hero. A harness hero with no `fight` can be hurt by wild foes, so a level 10 hero is what keeps you standing.

Give `--at` an open cell. On a solid one (overworld 2,2), the harness shoves the hero about and leaves it stuck: start again elsewhere, and don't report it.

**Model:** Fable (`lessons.md`, 2026-11-23). A seam or a layering fault takes a careful eye on the picture.

## Route

Begin with what 2026-12-22 left:
1. **A lightning flash over dead trees**: `--role warrior --level 10 --map overworld --at 60,8 --flags "storm --strike held"`. The hero stands on ash under the rim, and burnt rock grows dead trees in place of pines (ash_land.gd:10-20).
2. **Fenwick's other answer**, Keep his secret (1): `--role warrior --level 20 --map greyhold --at 18,25 --flags "--delivered ulla_turncoats --ready fenwick_locket --talk-to greyhold_fenwick"`, E through his question, then 1 (progression.json:1066-1110).
3. **The Mirefen's and Saltmere's other rims.**
4. **The shafts' and the cellars' stairs.**
5. **The inn's, the smithy's and the hall's doors.**

The Kings' Deep: every `vault_deep_*` preset carries `--hunted hollow_king` (without it the stair up lands on vault_5 with no stair there), and `--level 31`, so its Lv 20 to 23 foes run, an elite counting 2 more (combat.json `packs.fleeLevels` 6, `fleeEliteLevels` 2; every foe fled on 2026-12-17): `--role warrior --level 31 --map vault_deep_40_5 --at 3,9 --flags "--hunted hollow_king --day 40"`. Floor 6 starts a new tier: its stair up leads to vault_5, the dungeon's bottom floor, not floor 5 (depths.gd:291-306, :330-334). Whether it names where it goes is Tom's.

Where to stand:
- Greyhold's barricade (overworld 94,14-16) stays shut until the story's `ingot` step (gates.json `barricade`), so start inside with `--map greyhold`.
- Inside Blackiron, rock and dead trees box in rows 32-33 west of x 46 (45,33 and 44,32 on 2026-12-17): look at the ridge from 48,30 at level 12: the goblin spears' camp at 38,30 (mines_3, Lv 6) hunts a level 10 hero.
- The camera looks past a map's south edge only as far as the dock covers (world_camera.gd:100, :125-131): look at a south rim from the map below it.

The 2026-12-22 run reached at last Fenwick's Tell Ulla, the shove (held in PIX-689) and the Deep's floor 5 to its end, and floor 6. The 2026-12-17 run reached Lantern Night, the Village's festival square by day, the Mirefen's west rim from inside, a river's whole bank, Rook's other answer, floor 1 of the Deep and the clock on a Deep floor. Then a map's edges, and any other place the last entry in `lessons.md` says nobody reached. After that, pick until you have five or six places, about 12 looks each, rather than many short visits:

- **The village and its gate**: the bridge, the river banks, the walls, the gate out to the overworld.
- **The lines between maps**, which you walk over with no door:
  - overworld (93,33), walking right into the Deepwood;
  - overworld (16,58), walking down to the cliff gate and Saltmere;
  - Blackiron (48,29), walking right into the Ash Fields.
  Walk over each line slowly, then back.
- **The Ash Fields' burnt farmsteads**, around overworld (30,20): fences, carts, dead orchards.
- **A river or a lake's whole bank**: walk along it.
- **Doors**: go into each of the village's houses and come back out (the inn, the shop, the smithy, the hall, the alchemist).
- **Stairs down and back up** in a dungeon: the Blackiron shafts, the Greyhold cellars, the ice cave, the sea cave.
- **The edges of a map**: walk to each one.
- **Night**: one place at night (`--flags night`), with its lights.
- **The village in its ashes** (`--map town --flags "--town-tier 0"`), as a new hero first sees it.

## Check

- **Walking.** Does the hero walk through a wall, a house, a tree, a fence or water? (The woods' ground is walked under its canopy: world_tiles.gd:11.) Get stuck on nothing? Can they reach a place that looks open, and are they stopped where it looks closed? A gate stands open for a hero who has seen the ground past it (gates.gd:15-19): a hero started past it, in the Frostgate say, finds the avalanche gone.
- **Layering.** Is the hero drawn in front of something they should stand behind, such as a roof, a treetop or an arch? Or behind something they should be in front of? A foe or villager a cell north of the hero rises behind the hero's head, the two overlapping by its height, with the hero drawn in front: that is the right order.
- **Seams.** At a line between maps, or where a road, a river or a bank meets grass: a hard line, a jump in colour, a gap, a black band, a tile that repeats in a grid. A straight-sided block of one ground or wood inside another is a seam too. A repeat is a seam when it shows inside one screen (a tile in a grid, a block). The same hand-laid pieces in a layout of their own each time, like the Ash's five burnt steads (AshRuins.STEADS, ash_ruins.gd:44-65), are variety: a verdict for Tom, even where two of them show on one screen. A river that ends under a rim's rock at a map's line is PIX-587's design, and where a river comes from is Tom's.
- **Doors.** You should arrive facing out, on open ground, not inside a wall. The room should fit the house you went into.
- **The camera.** Does it ever show the void past a map's edge?
- **Decor.** Anything floating, cut in half, popping in late, or standing on a road or in water.
- **Night.** Lights that sit where nothing lights them, or a lamp lit with no glow at all. How far a lamp's light falls on the ground is Tom's.

For a seam or a layering fault, take the screenshot from as close as you can, and give the cell.
