# The tales: a story with one villager

A few beats over a few days, each something else to do, and something in the village changed for good. Data first: a tale is one file; only a beat the game has never seen needs code.

| What | Where it lives | What to know |
|---|---|---|
| A tale | `assets/data/tale_<id>.json`, its id in `Tales.IDS` (sorted) | `tale_last_bucket.json`'s `about` says how to read one. Never rename a beat: a save stands on it |
| The rules | `Tales` (`scripts/state/tales.gd`), pure | `due`, `at`, `go_on`, `choose`, `keep`/`kept` (a number comes back from a save as a float: `int()`), `word`, `lead`. Saved in `settlement.tales` |
| What moves by itself | `features/tales/`: a place reached, a thing looked at, mornings gone by, a scene | asked each second and each step |
| A beat played in code | `do: own`, in `features/tale_<id>/` | begin only while `Tales.at(id, beat, GameState)`, end with `Tales.go_on` or `choose`: a game loaded in the middle starts that beat again |
| Who says what | `Talks._tale_talk`: the beat comes before their own lines, never before an errand they take back | `talk`: meanwhile, in place of their lines; `after`: the first word of a day |
| The mark, the journal | an errand's mark, where no errand has more to say; the group Stories, `tracked` = `tale:<id>` | once told, its `kept` line closes the page |

- One is offered a morning: the lowest `order` whose `when` holds. "Not now" (`to: ""`) puts it behind the others until another day.
- The ledger gets `tale:<id>:begun`, `tale:<id>:<answer>`, `tale:<id>`. Any `when` of kind `seen` waits on them; a crowd row and a piece of `Yards.PIECES` take one in `needs` or `till`. Both are laid as the map is next entered, not under the hero's eyes.
- `when` must bring its own people and open its own roads: `test_tales` makes it so, and nothing else, then looks for both.
- A tale with `trade` is a lesson (`trades.md`): it waits for no morning, only for its teacher to have nothing else due.
- A `look` comes before what its cell does on other days. A `reach` is on foot, not riding in the air.
- A piece for the yards that doesn't fit is left out without a word: `test_yards` lays every tale told, and names it.
- A beat with night `hours`: followed, whoever it is with waits up; else they keep their own evening (`homes.md`).
- A harness run offers none unless asked: `--tale <id>`, `<id>:<beat>`, `<id>:ask=yes,<beat>`, `<id>:told` (nothing paid). Report field `tale`. A mark takes a second to show: `--wait 2`. Flows: `tales.txt`, one file more a tale.
- A tale moves, hides or dresses villagers by `placed(folk, map_id)` in its feature. A home only its tale opens says `secret`, one below something `under`: neither is a door to knock at (`Homes.fronts`).
- A scene at a table builds on `BanquetScene` (the dinner, the play); a scene takes its own `steps` (the breakfast). One with its keys uses `UiStyle.plated_footer`: a `Screen` hides the world's message plate.
- Nothing in a tale is failed: the wrong answer is the droll one. Each leaves something seen from the street and something to do again another day.
- A `give` beat's `made` is its objective once the piece is in hand. What a beat stages in a ruin with no doorway says `over`; a scene before a talk is `play_story(id, talk.bind(npc))`.
- `when: {kind: feast}` waits for a season's feast. Under `--tale` conditions count as met, so it reads `due`. The autumn feast: `--season autumn --day 18`; `--season summer` is the plain season and has none, use `--calendar`.
- `left: true` on a beat: the journal also says what is still to be handed over (Seven Envelopes). A scene that walks an `Npc` while the world is held sets `sync_to_physics = false`, or physics puts them back.
- Told so far: bucket, geraniums, bakery, dinner, hessa, den, cheese, lamp and dog, play, duet, dance, back pay, the boat and the isles (`sea.md`); each one's flag and report field is in its flows file, `tools/flows.d/tale_<id>.txt`.
- A beat whose end is played in code says it with `Tales.tells[<id>]`; `Tales.wanted(state)` is the tale the morning offers. In the evening's tour a stop may `close` a shutter; an afternoon's watchers speak with `cheers`; the play's nights: `PlayNight.goes(state)`.
