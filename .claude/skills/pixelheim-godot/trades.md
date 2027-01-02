# The trades: four one learns by the hand

Mining, smithing, woodcutting and joinery each have somebody who teaches them, a gesture of a minute, and three pieces made for somebody. No list, no count, no timer on screen, no chore, no dice: a piece is as good as the hand was. The six others still learn by XP (`Economy`) until they open the same way.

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
| The notebook | `TradesScreen`, `notebook.py` | seals, ribbons and tools are drawn for all ten; `finds` and `pieces` come from the trade's row |

- **What was made is seen where it went.** A row of `Yards.PIECES` with `needs` or `till` a tale, its picture a `trade_` one of `wood_things.py`; a home's own piece by `improved` with `"tale:joinery_1:1"`; worn by somebody, `placed()` in `features/trades/` and `folk_home_worn.py`. Report field `traded`.
- **A first piece is good enough to give.** Play it by hand before you settle a grade: one knot torn in each pass, the line missed by a hair and a wrong tenon is still good. Only a poor one is made again, and nothing was spent.
- A rock, a tree or a piece stands clear of what the map had: patches, market pitches, guests, roads (`test_gathering`, `test_market_day`, the flows `patches` and `market-`). Every cell of a face is the rock's for good: what grows and who walks goes round it.
- `prompt_at` is asked each tick while the hero walks, of every feature: answer from a set worked out once (`Felling.about`, `Mining.has_rock`), never by walking a table.
- A word said over a gesture keeps clear of the keys' plate, bottom right: `_lay(size, said)`. Look at it in French, three lines long.
- A run stopped in the middle: `--bench smithing:6:warden_longsword:bot@12`, `--mine blackiron:bot:superb:9`, `--fell deep_west_oak:e:bot@10`; with `superb` alone the bench holds the piece up. `--fell grove:20`, `--notebook smithing:10,mining:7`. A save's own pages: `inventory --tab trades --load <file>`, for `--notebook` gives fresh ones.
- Flows: `trades.txt`, `trade_mine.txt`, `trade_wood.txt`, `trade_joinery.txt`. Report fields `bench`, `notebook`, `mine`, `felled`.

To open another one: its three tales and the people they are for, its teacher's three lines, its gesture, its recipes' `job`, `from` for the saves that knew it by another name, then `open`. Each of its three pieces has its flow, and its place in the world.
