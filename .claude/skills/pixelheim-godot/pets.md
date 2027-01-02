# The hero's animals

One walks beside the hero, learns from their fights and changes form every five levels; the others wait at home and learn half as fast. None ever dies: it lies down, and gets up after the fight. They are a find, never a duty: no arrow, no mark on the map, the journal only once something is found.

| What | Its data | How it hangs together |
|---|---|---|
| Whose they are, their age, what they know (`Pets`) | `pets.json`, the save's `settlement.pets` | pure rules; a kind comes with the village's `tier`, its coat is chosen when it is little and kept for life |
| The animal in the world (`Pet`, extends `Companion`) | `fights` in `pets.json`: health and blow as shares of the hero's, a figure for all or one an age | kept by `Pet.keep`. Ask who walks with the hero by `world.friends()`, never by `world.companion` alone |
| Its tricks, one an age | `tricks` in `pets.json`; asked by `Pets.knows` | a kind's own are in its script, `kinds/dog.gd`, by the hooks at the end of `Pet` (`_leaves_on`, `_errand`, `_nose_about`, `steps_in`, `struck_by`, `hushes`, `carries_off`…) and of `Companion` (`backs`: the hero's blow counts more; `awes`: a beast lets them by). What a rule must know, the rule asks (`Pets.bags`, `Upkeep`). One done once a fight sets `_spent` |
| Hortense's meadow | `scripts/features/drill/` (`Exercise`; `StickThrow`, `StrawMan`, `RopePull`), rules `state/drill.gd`, pictures `tools/hand/drill.py` | an animal taught without a fight, never past the hero's level; `--drill stick:catch` |
| A grown one in the way | `Pet._hides` | it stands where it hides nobody: any new place for it goes through there |
| How it fights | `kind` in `fights`, one or one an age: `guards` (dog, bear), `pounces` (cat, fox), `hunts` (lion), `charges` (goat), `dives` (owl, griffin), `afar` (dragonet) | the first three are `Pet`'s. One that flies has a `fly` act (`MORE` in its painter) and extends `Winged`: out of reach in the air; how high it is, `_climb` alone says |
| Its growth (`GrowthScreen`) | `ages` in `pets.json` | played out of a fight only, over a village's or a wild's ground |
| Its page (`AnimalScreen`, V or its medallion by the hero's), from where it is sent home | its words for its qualities, `qualities` in `pets.json`; what it was given and is asked, in `settlement.pets` | `Pets.fed` is how it fights with what it was given (a treat a level), `Pets.asked` what is asked of it: close, back, or as it likes. Its ground and bowls: `tools/animal_art.py` |
| Its pictures | `tools/hand/pet_dog.py`, `pet_cat.py`: `CELLS`, `COATS`, `STRIDES`, `draw`; at an age where smoke, flames or boughs go further, `BODY` (what is solid of it), `FACE` (where its head's window begins) and `YEAR` (the seasons it has a look for) | `pets.py dog` packs a kind, a sheet an age and a coat, read by `Pets.sheet`; `pets.py _` writes the measures alone. No stride under 4.75, or its feet slide at the hero's pace. What lives about it beyond its strips (loose flames, nine lights): `Pet.adorn`, called wherever one is seen alive |
| Hortense's shop (`PetsScreen`) | the work `pet_shop` in `town.json`, her words in `story.json` | a work with a `house` raises one: its picture by its door in `HouseArt.STANDS`, its yard's pieces in `Yards` `by` that door. `houses_pets.py` packs both, `tools/ledgers/pets.py` paints her page |
| Their room at the castle (`PetHome`, `Lodger`) | `pet_room` in `interiors.json`: whose place is which piece | the same `Pet`, led about by its `Lodger` until it is asked along. A piece says where one lies in it (`lies`), the widest it takes (`takes`), that nobody sits up there (`low`): `furniture_pets.py` |
| How one finds her (`Tracks`) | `hortense` in `story.json` | prints in the morning, a sausage, a cart on the Reach; an `npcs.json` row may have an `until` beside its `when` |
| The dragon's egg (`Brood`, `EggScene`, `Hatching`) | `egg` in `town.json` | laid at the crowning, by the castle's hearth, hatched after three nights slept there. A sprite added later under a scene's own node needs `Relief.dress`, or a lamp turns it near black |

Riding the grown dragon is `features/ride`: where it may go and land is `Flight`, read from `Gates` and `ReachPlane`. Harness: `--map overworld --at 60,36 --pet dragonet:4:ember:Braise charted ride --fly r:8,fire,hover:6,land`; report field `ride`.

Tomorrow, the courier's horse, is `features/horse/tomorrow.gd`, his rules `state/horseback.gd`, his painter `tools/hand/tomorrow.py`: `whistle` (F) calls him, gets on and off; out of doors alone, and a blow throws. Harness: `--horse lent|by|ridden|owed|x,y`, field `horse=`. The rider is columns 48 to 55 of every hero sheet: a change to the rig runs `hero_beard.py` too.

A trick's reach is counted from the foe struck, never from the animal's middle: a grown one strikes from 45 px off. To call others to its side (the fox's tails), `Summoned.come` takes a `row` of its own.

A new kind: its row in `pets.json`, its `pet_<kind>.py`, its script in `scripts/features/pet/kinds/` with the tricks, its test on `test/pet_case.gd`, her words for it (`each` in `story.json`), its place in the castle's room, the French of all that. `test_pets.gd` holds the row to its shape.

Balance: `alone fight hurt kill --foe <id> --role <role> --level <n> --pet kind:age:coat` prints `pethelped=`: a fifth of the fight or so, a third at the most, and a hero who only stands there still falls to a great foe.

Harness: `--pet kind:age:coat[:name]` (several, the last beside the hero), `petgrows`, `petstroke`, `petdown`, `--egg <nights>`, `brought`. Report fields: `pet`, `pethelped`, `tracks`, `egg`.
- `Pet._bides`: a cell where an animal waits by itself in a room. From the half-width `Pet.LARGE` a beast looks for a spot where it hides nobody; a person or a thing at hand goes before a pat.
