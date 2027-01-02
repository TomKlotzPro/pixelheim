# The village and the castle

The village is one map, `town`: 156 cells by 44, the old village west of the river, the farm on its east bank, the new quarter past the east gate, then the esplanade and the castle. It grows by ages (`town.json`); `world.md` says how a work or an age is bought.

| What | Where it lives | What to know |
|---|---|---|
| The ground of each age | `land` in `town.json` (`Town.land`) | laid under everything else; a house with a `plot` is staked out while the age before it stands (`Town.plots`). Give an age no new project: a save already there would drop back |
| Whose door is where | `Yards.CASTLE` (131,17), `Yards.HOME` (15,25) | for the hero's own door ask `Household.door()`: the hut until the castle is signed for, then the castle, and the old house is the `School` |
| Yard pieces | `Yards` (`PIECES`, `QUARTER`, `MARKET`, `STREET`, `GREEN`) | `by` a door, from an `age`, `until` another, `needs` or `till` a tale; `shift` nudges a piece off an eave, `clearing` keeps the field off it; one that would shut a pocket of ground is left out by `Hamlet.plan`; nothing stands in the middle of a street (`test_footing`): what lacks room goes over the south bridge (53,36), to the far meadow, as the muster yard did |
| The square | `Yards`, `MarketDay`, festival's spots in `town.json` | nothing but the fountain within three cells of it, and a free cell round each thing (`test_square`). Pitches marked `lent` go to market visitors or to a festival's tents; no market on a festival's day (`MarketDay.open`) |
| The quarter's eight houses | `houses_quarter.py`; about them `quarter_yard.py`, `neighbours.py` | `gathers: false` in `npcs.json` keeps a wanderer in their own streets at dusk; Tilly lights her bank's lamps one by one, and a lamp's `lit` in `view.lamps` overrides its hour |
| A business's wing | `house` and `wing` under `properties` in `town.json`; `Town.wing`, `Town.raised`; `houses_grown.py` | load the village with `Town.raised`, never `done_projects` alone. Seen going up once: `wing:<map>` in `story_seen` |
| A grown shop's room | `town_<shop>@2` in `interiors.json`: `grown_from`, then the wing's pieces alone; `tools/hand/wings.py` | its customers are `crowd.json` rows with `needs: <map id>`; `--expanded town_shop` |
| The corner by the river | `features/practice` (`Practice`, `practice.json`, `--practice`), the guardhouse (`Yards`, `homes_greyhold.json`) | the herd keeps off `PracticeGround.cells()`; the cheese's `COURSE` runs up the bank between them and the water |
| Mirelle's bank | `Town.BANK`, `Holdings.raise_bank`, `homeBuilt`, `Yards.BANK`; a piece's `before` and `unless` | tall: nothing may stand in the two rows behind it (`test_bank`). A house's `court` is paved before its door |
| Who is called to the square | `Npc.head_back(last_look)` | sends them home; one not in the group `npcs` is freed on arrival |
| Before the castle | `features/esplanade`, the family `royal` (`royal.py look OUT.png`) | statues, fountain, flags, park, in pairs mirrored on x 131. Whoever stands people there keeps off `Esplanade.blocks` for each of `Esplanade.laid` |
| The castle outside | `houses_castle.py`: `castle_ruin`, `raised_castle`, `castle_great`, `castle_crowned` (bare: the country's flag hangs over it, `castle_flags`) | its shadow is in `roofs.py`. Nothing over 288 px high shows: the map ends there. Seen from far as one comes near (`CameraRig.VISTA`), close again for a talk (`come_down`) |
| Its rising, its crowning | `RebuildRise`, `CrownScene`, `EggScene` (both a `TourScene`) | a tour's stop may be `first`, `kept`, `low` or `far`; whoever came from afar walks home (`head_back`). `test_crowning` says who would stand on a piece of the esplanade |

## Its rooms

The castle is its hall (`Bearing.CASTLE`, the house's map at its fourth tier) and the rooms round it, `RoomArt.WINGS`: chamber, library, winter garden, kitchen, armoury, and the animals'. `RoomArt.at_home` covers them all.

- A side door is a line in `SIDE` and the cloth over it one in `SIGNS`, both in `rooms.py`.
- Each room has its painter: `furniture_hall.py`, `furniture_chamber.py`, `furniture_garden.py`, `furniture_kitchen.py` with `rooms_kitchen.py`, `furniture_armoury.py`, `furniture_pets.py`. `furniture.py` packs them all.
- Whoever sits on a room's piece or stands by it is sorted by the piece's `foot` (`RoomArt.standing`), never by its cell.
- A room is laid in `interiors.json`, a piece a row: name, cell, then a nudge in pixels. Nothing covers anything but a seat its table: `test_interiors` lists the pairs allowed (`TUCKED`), and the one behind keeps two thirds in sight.
- A shelf behind a counter stands 9 px up its wall. The inn's seats are also `seat` in `crowd.json`: move both.
- A window may say `reach`, `shafts` (a beam for each light of a bay) and `moon`. The hall's sun and moon are `NaveLight`, the light through the garden's glass `Glasshouse`. A hearth with a `steam` fact smokes.
- The hall is at its limit of lights: a new candle there needs a short `reach` in its piece.
- What an improvement brings home (`homeImprovements` in `town.json`) shows at once in its own room, never placed by hand.

## Gear kept at home

The barrel holds `house.gear`, the stands `house.stands`, a list by stand. Only `Household` moves them: `store_gear`, `take_gear`, `hang`, `unhang` (one piece, where `hangs_at` says), `hang_outfit`, `swap_outfit`, `take_down`. The stand's page is `StandScreen`: pieces are dragged to it from the pack.

- A stand wears what the hero would, with nobody in it (`HeroArt.on_stand`): after a new outfit, hat, weapon or shield in `hero.py` or `arms.py`, run `stands.py`.
- The jewel case: `Household.jewels` (`lay_jewel`, `take_jewel`, `wear_jewel`), its beds in `jewels.json` (`Jewels`), its page `JewelScreen`, what shines in the room `features/jewels`. Pictures: `jewels.py` (room), `jewel_page.py`, `icons_jewel_case.py`. Harness: `--jewels <ids|all>`.
- The big one of the page is `doll_stand.py`, written by `doll_art.py`: a new weapon needs its line in `LEANS`, a helm one sees into its place in `HOLLOW` and in `BEFORE`.

## Looking at it

- The whole of it: `--map town --at 131,21 --town-tier 4 --house-tier 4 --seen crowned,crown:king overview`; `--zoom 1` for a wide view. A room: `--map castle_library --at 8,8` with the same two tiers and `--improved all`.
- The castle going up: `--map town --at 30,12 --town-tier 4 --house-tier 4 --rise house --wait 7.4`. Its crowning: `--at 131,18 crowning`.
- Flows: `up_the_hill.txt`, `castle_hall.txt`, `town.txt`, `crown.txt`. Report fields: `yards`, `esplanade`, `lamplighter`, `glass`, `home`.
