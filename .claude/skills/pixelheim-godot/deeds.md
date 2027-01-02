# Kind or hard

What people say of the hero: one pebble a deed, white or black, in the jar on Sela's counter. The jar is the whole measure, and the player never sees a figure of it.

| What | Where it lives | What to know |
|---|---|---|
| A choice that is kind or hard | a row in `pebbles.json`, `Pebbles.did(id, GameState)` | Answers of side stories, the court, the desk and the tales are laid by themselves (the file's `about` says by which id); a wayside answer is one once its row is there (`wayside:<moment>:<option>`). `--pebbles`, `--lay`, `pebbles=` |
| Its side | `Pebbles.side`, -2 to 2, `side_row` | What it changes: prices, greetings, the doorstep, the bird. Its words stand on the hero's page, in the journal under the Ladder's ribbon, and on the jar |
| Putting it right | `right` in its row, `RightScene` (`features/putting_right/`) | The pebble goes grey and stays; done again, it is black again. People led through a scene: `LedScene`; let go with `gather_at = NOWHERE`, then `head_back()` |
| A foe that gives up | `Mercy`, `mercy.json`, `features/mercy/` | The last of a band, struck low: `Feature.gave_up(world, foe)`. Let go, they are met again; robbed, they come back with two. `--begs`, `--mercy` |
| Purses, parcels kept | `Purses` (`--lost-purse`), `Loads.sell` | Kept, they are talked of; Rook buys the parcels |
| A name on the road | `Renown`, `renown.json` | The feared are run from, the loved are helped with a stone: `--nerve`, `--stone` |
| In town | `KeepIt` (the `keep:` rows), `Leaning` (`leaning.json`, one counter each), `Share.answers` | The bad mood of who was leaned on is their line, their face and a note, never a door shut for good |
| What only one side has | `OneSide`, `one_side.json` | Loved: the key and the goose behind the door. Feared: Rook's back room and his crate. Neither: Nell's notebook. `--one-side` |
| Something for one shop's eyes | `secret` on a shop in `economy.json` | Nobody tells where its goods are |

- Each side is as well served as the other, and as funny: hard is never cruel, nobody of ours dies of it, and nothing nags.
- A label says what the answer does, its price too: « Keep it (130 gold) ». Nobody is told it is good or bad before.
- A life has one answer to each question: the jar must hold them all (`test_pebble_heap.gd`, `tools/plates/jar.py`).
- Painters: `tools/hand/roadside.py`, `tools/portraits/spared.py`.
