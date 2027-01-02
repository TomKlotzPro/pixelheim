# The sea, the boat and the isles

Read before touching the Offing, the courier's boat, an isle or whoever lives on one.

`offing` lies under Saltmere on the one plane (`plane.json`) and is only ever sailed. The boat comes of a tale (`tale_boat`), which opens once the Tidecaller is beaten; from then on each isle is its own reason to go.

| Isle (`Offing.ISLES`) | What one does there | Rules, flag, flows |
|---|---|---|
| `letters`, lost letters | carry in what the waves bring, before the next wave; deliver a few of them on land | `LostLetters`, `Tideline`; `--lost`; `isle_letters` |
| `pirates`, Port Slippers | bowls against six retired pirates | `Bowls`, `BowlsGame`; `--bowls`; `isle_pirates` |
| `drowned`, Undertow | the sea goes out of a village twice a day: read its sills, shut its windows, be gone in time | `Undertow`, `UndertowTide`; `--undertow`; `isle_drowned` |
| `gulls`, Puffin Stacks | on a dark evening, catch the young ones the lamps mislead, and throw them off the cliff at dawn | `Pufflings`; `--gulls`; `isle_gulls` |
| `smoke`, the glass island | blow glass, hang it at home, in the village or at the mast | `Glass`; `--blown`; `isle_smoke` |
| `lanterns`, the night market | from eight to midnight, pay with stories | `NightMarket`; `--lanterns`; `isle_lanterns` |
| `far`, the Far Isle | nobody: a post box, and the letters of whoever empties it from the other side of the haze | `FarBox`; `--far`; `isle_far` |
| Patience, a turtle | scratch her, free her, ride her | `Turtle`, `IsleTurtle`; `--turtle`; `isle_turtle` |

## The boat

- `scripts/features/boat/`: `boat.gd` steers and draws, `wake.gd`, `haze_layer.gd`. The rules without a picture are `Offing`. `Boat.owned(state)` is the one condition for having her: her tale told, or any isle seen. `Boat.under_way()` says she is sailing.
- Aboard, the hero is `aloft`, as on a mount: nothing touches them and the save stays at the last shore. The view stands back: what is written over the sea is scaled by `camera_rig.grown()`. `settlement.boat` keeps where she is moored (`{}`: Saltmere's jetty).
- What she wears (`Boat.dress`, once a second) is laid over her sheet by `Boat.lay_over`, one picture as large as hers for each thing: a dyed sail, a patch, the postmark, a figurehead. Moored, her sail is rolled up (`furled.png`); what changes it there has it down a while to be seen. Draw them all again with `boat.py`, never one alone.
- Her tick runs sixty times a second in a browser: ask for a picture only when what it shows has changed.
- What comes to lie on the water while one plays (the market's boats) then calls `Boat.here.make_way()`; what moves her by itself, the tide, goes through `drift`.
- Beside her, E is hers last: who or what the hero faces on an isle goes first (`_gets_in`). So an isle's `prompt_at` answers for the cell it is asked about.

## An isle

- **It is a sketch of its own**, `maps-src/isle_<id>.txt`, 34 by 26 cells: `key` lines, then `map`. `_` leaves the sea as it is. `mapgen.py` lays it at the `isle <id> x y` line of `offing.txt`, which says the same as `Offing.ISLES[id].at`.
- Change the sketch, then `python3 tools/mapgen.py offing`. Never edit `offing.json`: on a conflict take either side and run it again.
- In the sketch, a `portal` line is in the isle's own cells. Everywhere else (`landings`, `npcs.json`, `--at`) they are the Offing's: the isle's `at` plus its own.
- **Landings** are cells one stands on beside water, all walkable to one another (`test_offing`). A beach does as well as a pier.
- **The first landing** marks `isle:<id>` seen, which `{"kind": "seen", "sceneId": "isle:<id>"}` waits on. The chart shows an isle once sailed near (`Offing.charted`).
- **The haze** lies `EDGE` cells in from every side but the bay's mouth, and turns her about. Keep isles 22 cells apart and out of it.
- **Undertow's cells are in three places** that change together: its sketch, `isle_drowned.py`, `undertow.gd`.
- **Patience moves.** She is not in `ISLES` nor in `offing.txt`: `Turtle.lay` puts her in `MapData.afoot`, the cells one stands on over water, and `settlement.turtle` keeps where she is.

## Traps

- **A key of a data file named in `Text.NOT_WORDS`** (`drop`, `look`, `to`, `kind`) is never translated: its line stays in English without a word of warning.
- **What floats says so with `MapLayer.float_on`.** The shader holds `LightRig.HULLS` of them: `hulls_in` gives it those in view.
- Moored, her yard lies along her (`LAID` in `boat.py`). The market's boats stop her by `MarketBoats.against`.
- **A light's colour and strength are its metas `tint` and `energy`.** `LightRig` writes over `color` and `energy` each frame. Green glass lies green on the water by `relief.gdshaderinc`, which reads red over green for gold.
- **Two maps of sea meet on a line.** What a map gives up to its neighbour goes in `GroundLayer.set_corner`, the water's layer too.
- **The market is a place of its own to the ear** (`Soundscape.heard`) while it is tied up, and a story told there is a card: a new isle or tale is one by itself (`NightMarket.lived`).

## See it, prove it

- `--map offing --at x,y` stands on an isle. `--map offing --at 98,26 --boat at:86,8,sail:d:1.5,rest:3,land` sails and lands. The report says `boat=map:x,y:moored|sails:heading (0 to 15):speed:pace`.
- Open water for a picture of the boat: 100,89. Flows: `boat.txt`, `tale_boat.txt` and the isles' own in `tools/flows.d/`.
