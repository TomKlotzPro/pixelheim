# The main quest's own set pieces

Read before touching the mine's Warden, Greyhold's cellars, the climb to the Frostgate, the sledge, the evening of the four gifts or what Maren's keepsakes do at home.

Each chapter plays once in its own way: none is a walk to a great foe any more, but Saltmere's. What a chapter says is in `story.md`. Its rules are a pure class, its look a folder of `scripts/features/`, its numbers data or constants at the head of the class.

| What | Where it lives | What to know |
|---|---|---|
| The Seam Warden, made to run (chapter 3) | `features/warden_runs/`; `runs` in `combat.json`, `walls` in `depths.json` | No blow counts on it (`WardenBrain.ring`). It charges, and its hall's three cracked walls give way, the way out last. A wall's `mouth` must leave the next crack within one straight run; `WardenRun.NEAR` is how far beside a crack a run still opens it. After two charges for nothing its `lead` tells what to do. Gone, it sleeps on Blackiron's hill by day (`WardenOutside`) |
| Greyhold's garrison (chapter 4) | `features/garrison/`, `garrison.json`, `Garrison`, `RegisterScreen` | Seven soldiers, each told by his own name that his watch is over. Relieve one only through `GameState.questing.relieve`. The register is found in the keep, and its key works wherever it does. A portcullis over each stair. Drawings: `tools/hand/garrison.py`, then `tools/register_art.py` |
| The climb (chapter 5) | `Climb`, `features/climb/` | The Frostgate in a storm, once: a flame carried over six `CAIRNS`, `BANKS` of snow between them. After changing `BANKS` run `tools/hand/climb.py`. A cairn stands clear of the stone gate (`Landmarks.PLACES`) and of Rimefang's place by the lake (`SledgeFire.NEST`): both are there at the same time as it |
| The sledge (chapter 5) | `features/sledge/`: `SledgeHall`, `SledgeRun`, `SledgeSlope`, `SledgeFire` | Its hall hears a hero who walks, a few steps then a stop let them by. The lantern taken, the way out is the sledge: `SledgeRun` holds the run's numbers, `SledgeSlope` its picture, on `glass_slope`. A named foe with `unfought` never stands in its lair. Later runs are for the time, with medals |
| The evening of the four gifts (chapter 9) | `FourGifts`, `features/four_gifts/`, `gifts` in `progression.json` | One ceremony in the castle's hall, in the Town Hall without a castle, in place of four errands. The rooms keep what was given, by the same names in `interiors.json` |
| Maren's keepsakes at home | `Keepsakes`, `features/keepsakes/`, `tools/hand/keepsakes.py` | The ladle's pot (a bowl a night), the ingot in Hilda's forge, the shield over the north gate, the lantern on the shrine: each has one use, told from the story ledger alone |

- A feature's own objective is its `lead(world)`: a `Bearing.at_place` merged with `progress` ("1/3"), `fight` (it stays up in danger) and `over` (pixels: the arrow stands over the thing). When it changes, call `world.hud.next.look_again()`.
- What answers the player's own act at once goes through `world.messages.flash`. In a fight a line of the moment is `log_now`.
- Somebody whose gesture matters must be seen past a hero standing just below them: have the hero step back first.
- A story place laid on a map others use is looked at with what comes before and after it there: `overview` in the storm, then with `--hunted rimefang`.

## Looking at it

| What | Harness | Field |
|---|---|---|
| The Warden | `--map shafts_blackseam --at 28,14 --level 9 --warden 3`, or `stand`, `ring` | `warden` |
| The roll call | `--map cellars --at 3,24 --walk u --call right`, or `wrong`; the page `--seen hale_order_book register` | `garrison` |
| The climb | `--map frostgate --climb 3 --flame 0.6 --at 21,29`, with `--chill`, `--gust west` | `climb` |
| Its hall and run | `--map icecave_glass --at 26,16 --sledge taken`; `--map glass_slope --sledge 320`, or `end`, with `--sledge-with race`: driven, then held still | `sledge` |
| By the lake | `--map frostgate --at 36,18 --sledge home`, or `lit` | `sledge` |
| The evening | `--gifts found`, `tonight`, `old`, `held` or `late`, without `--at` | `gifts` |
| The keepsakes | `--seen maren_tam,maren_ingot,maren_oskar,maren_liane`, `--putup maren_tam`, `bowl` | `athome` |

Their flows have the features' names in `tools/flows.d/`.
- The sledge: `SledgeRun.gap` is how far behind Rimefang is; `GALLOPS`, `FINDS` and `TIRES` set the chase, and `test_sledge` holds who is caught.

The Frostgate under its lights is `features/frostvale/` (`STANDS`: what it stands on, `CLEAR`: where nothing grows), painted by `tools/hand/frostvale.py`: its snow is `carved_at` (meadow), its lake `deep_ice` (frozen), the lights on everything `shed` (atmosphere).

One elite to a pack at most (`Foes._spawn_pack`); an errand opens no sooner than its road; a fall in the dark wakes at dawn (`Upkeep.wake_at_inn`).
