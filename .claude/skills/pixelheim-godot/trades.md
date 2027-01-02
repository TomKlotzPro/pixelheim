# The trades: ten one learns by the hand

Each has somebody who teaches it, a gesture of a minute, and three pieces made for somebody. No list, no count, no timer on screen, no chore, no dice: a piece is as good as the hand was.

| What | Where it lives | What to know |
|---|---|---|
| A trade | its row in `trades.json`, `Trades` | `open` makes it one of these; the file's `about` says every key |
| A step | `Trades.step`, `lift`, `settle` | kept as the level in the hero's `jobs` (1, 3, 6, 10), which recipes and perks read as before. `settle` turns an old save's levels into steps, and a trade it never had starts from those it came out of (`from`) |
| Its three pieces | `tale_<trade>_1.json` to `_3`, with `trade`: the trade, the step; the piece is a recipe with `lesson` in `economy.json` and an item with `quest` | offered by its teacher when they have nothing else due with the hero (`Tales.lesson`). The seal comes down by itself (`Trades.fresh`) |
| The bench | `BenchScreen`, `BenchWall`, `bench.py` | every counter, anvil and trestle of the trade, and the workbench at home: `world.screens.open_bench(["joinery"], "item_id")`. It plays the trade's `gesture`; one left with Esc spends nothing. Of a trade that is `only_there`, home makes again what was made well, without one |
| A gesture | `GestureScreen`: `entry` and `picks` in, `on_done` told its grade | drawn on `stage`, its own pixels; `say`, `_keys_now`, `_touched`, `bot`. Keys, pad and finger all play it, a picture says what each sound says, Reduce motion takes no sign away |
| The iron | `Forging`, `ForgeScreen`, `hands_forge.py` | the hand lent and the smith's gesture are one screen; `ForgeScreen.stands` chooses between the room and the ruin it is in the Ashes |
| The rock | `Mining`, `mining.json`, `features/trade_mine/` (`MineScreen`, `MineFaces`, `MineHeart`) | painters `mine_faces.py`, `mine_things.py`, `mine_places.py`, `mine_heart.py`; lit by `rock.gdshader`. A face keeps its count in `jobs` |
| The tree | `Felling`, `felling.json`, `features/trade_wood/` (`FellingPlay`, `FelledLayer`) | painters `felled.py`, `wood_things.py`. What fell is the world's (`WorldState`'s `timber`): a trunk over a stream is a bridge for good |
| The plank | `Joinery`, `joinery.json`, `features/trade_joinery/` | painter `joinery.py`. A piece has its line, knots and joint there, or its slot's (`other`) |
| The cauldron | `Brewing`, `brewing.json`, `features/trade_alchemy/` (`BrewScreen`, `OddBrews`) | painters `brewery.py`, `brew_things.py`. Three things, a spoon, a flame: what comes of them is found, never listed. The funny ones are seen on the hero |
| The herbs | `Herbs`, `herbs.json`, `features/trade_herbs/` (`HerbPlant`, `HerbSheet`) | painter `herbs.py`. Ten plants with manners, each with its place, hour and way of being picked; one riddle at a time; Hessa's garden grows with the days |
| The line | `Angling`, `great_fish.json`, `features/trade_fishing/` (`LineScreen`) | painters `great_fish.py`, `great_waters.py`. Eight fish with a name, each in its own water |
| The pan | `Pan`, `Cooking`, `cooking.json`, `features/trade_cooking/` (`PanScreen`, `CarriedPlate`, `FaceScreen`) | painter `pan.py`. The dish is carried to somebody, and their face is the grade |
| The fields | `Reaping`, `fields.json`, `features/trade_fields/` (`ReapingScreen`, `ShearingScreen`, `Ewe`) | painters `reaping.py`, `shearing.py`, `fields.py`. What is cut stands in the village's own field for days |
| The cloth | `Tailoring`, `tailoring.json`, `features/trade_sewing/` (`SewingScreen`) | painter `sewing.py`. The hero's own cloak is `HeroArt.CLOTHS` |
| Who asks for what | `HandOrders` | a piece asked for by name, one at a time in a trade |
| The notebook | `TradesScreen`, `notebook.py` | seals, ribbons and tools are drawn for all ten; `finds` and `pieces` come from the trade's row |

- **What was made is seen where it went.** A row of `Yards.PIECES` with `needs` or `till` a tale, its picture a `trade_` one of `wood_things.py`; a home's own piece by `improved` with `"tale:joinery_1:1"`; worn by somebody, `placed()` in `features/trades/` and `folk_home_worn.py`. Report field `traded`.
- **A first piece is good enough to give.** Play it by hand before you settle a grade: one knot torn in each pass, the line missed by a hair and a wrong tenon is still good. Only a poor one is made again, and nothing was spent.
- A rock, a tree or a piece stands clear of what the map had: patches, market pitches, guests, roads (`test_gathering`, `test_market_day`, the flows `patches` and `market-`). Every cell of a face is the rock's for good: what grows and who walks goes round it.
- `prompt_at` is asked each tick while the hero walks, of every feature: answer from a set worked out once (`Felling.about`, `Mining.has_rock`), never by walking a table.
- **The hands seen close by are the hero's**, in what they wear: draw them with `sleeve()` and `glove()` of `mine_things.py` (or `arm()` and `hand()` of `reaping.py`), in tones nothing else is painted in, and give the part that shows them `GestureScreen.arms()`, darker where there is little light.
- A thing that a work moves (the ewe, for the crown's gardens) says where it goes in its beat's `once`, or the objective points at the grass it left.
- A word said over a gesture keeps clear of the keys' plate, bottom right: `_lay(size, said)`. Look at it in French, three lines long.
- A run stopped in the middle: `--bench smithing:6:warden_longsword:bot@12`, `--mine blackiron:bot:superb:9`, `--fell deep_west_oak:e:bot@10`; with `superb` alone the bench holds the piece up. `--fell grove:20`, `--notebook smithing:10,mining:7`. A save's own pages: `inventory --tab trades --load <file>`, for `--notebook` gives fresh ones.
- The others stop the same way: `--cauldron brew_borrowed_beard:bot:4`, `--great button:bot:9` or `:held`, `--pan hearth:bot:9`, `--reap bot@20`, `--shear bot@9`, `--bench sewing:3:oilskin_coat:bot@12`, `--herb nettle:bot`.
- Flows: `trades.txt` and one `trade_` file for each. Report fields `bench`, `notebook`, `mine`, `felled`, `dish`, `sheet`, `ewe`, `sown`.

Another piece or another trade: its tales and the people they are for, its teacher's lines, its gesture, its recipes' `job`, `from` for the saves that knew it by another name. Each piece has its flow, and its place in the world.
- Makings are counted and used by `household.stock()` and `use_up()`: the pack's first, then what is put away at home. An errand still asks for the pack.
- A counter opens on its bench while a lesson or a quest waits there (`CraftTab.open_awaited`). A brew is listed only once found.
