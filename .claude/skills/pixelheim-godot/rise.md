# Rising, freedom and money

How the hero comes to be somebody in the village, in any order, and lives without fighting.

| What | Where it lives | What to know |
|---|---|---|
| Thanks | `Thanks` (`scripts/state/thanks.gd`), `thanks.json` | Counted from what the save already holds (letters, quarrels, tales, camps, places...); only `load`, `want`, `hand` are kept. `Thanks.give(kind, GameState)` for a new one of those |
| An age | `town.json`'s blockers of kind `thanks` (20, 45, 70) | Opens on the spot: people gather round the board, once, by day |
| What a name gives | `Standing.may(power, progression, settlement)`, `standings.powers` in `town.json` | A power is asked for by its name, never by an age or a rank |
| Any order | a line that speaks of the dragon free, Morvax, a keepsake, somebody come home, the fountain or the crown needs its `when` | `test_any_order.gd` reads every data file for it. `anyOrder` marks chapters told in any order; gates and the post box open by `named.rank` too, a favour by `orRank`; the condition kind `road`: a gate is open |
| The giving of a name | `NameScene`, `Standing.stops`; `tools/hand/named.py` | Said on the square, then handed over (page, key, whistle, ledger); what it adds to a room: `Standing.laid`, `named:N`, `desk:1`, `council:1` in `interiors.json`. `Standing.addressed` drops Majesty before the crown |
| The small desk, the share | `features/desk/` (`Desk`, `desk.json`), `features/share/` (`Share`, `town.json`'s `share`) | Six quarrels, each answer leaves a piece in the yards (`Yards.RULINGS`); a purse on the doormat, three days at most; `--share 2` |
| What a place lacks | `Wants`, `wants.json`, `features/wants/`, `tools/hand/slates.py` | Chalked by each counter, heard, then kept on the map; `--wants <place>`, `--goods item:n`, `wants=` |
| What people lack | `Feature.needs(state)`, gathered by `Needs` | `{id, kind, who, says, pays, worth, taken}`; followed as `need:<id>` |
| Loads | `Loads`, `features/loads/`, `loads.json`, `tools/hand/loads.py` | Three by the post box each morning; on the hero's back (`OnBack.hang` for anything new they ride), by the road and never by the map; `--loads cake:carried`, `loads=` |
| What a good turn teaches | `Thanks.teach(kind, state)`, `teaches` in `thanks.json` | for one that pays no XP of its own |
| Prudence's round | rules `state/takings.gd`, scene `features/takings/clerk_round.gd`, words `takings` in `town.json` | shares the mat's purse with `Share`; `--takings n[:gold]`, `takings=`. Without a window nothing is in view: see her with `shots.py` |
| A hand lent | `Hands`, `features/hands/`, `hands.json` | One file a job (`jobs/<id>.gd extends HandJob`); paid by its grade (`Afternoons`), once a day each; `--hand forge:bot`, `hand=` |
| The hands there are | forge (`forge_screen.gd`, `tools/hand/hands_forge.py`), inn (`jobs/inn.gd`, `hands_inn.py`), post (`sorting_screen.gd`, `state/sorting.gd`, `hands_post.py`), flock (`state/flock.gd`, its rules without a picture; `hands_flock.py`), quay (`quay_screen.gd`, `state/unloading.gd`, `QuayPile`: the engine's own bodies; `hands_quay.py`), ovens (the tale's own screen by daylight: `OvenScreen.by_day`), hat (`state/busking.gd`; `stands` puts its owner by the thing on a `Duet.quiet` day; `hands_street.py`) | `<job>:bot` plays one through and ends it. A flock on a busy machine: `FLOWS_WATCHDOG=120` |
| The journal's People and Ladder | `JournalPeople` (`Needs.ranked`), `JournalLadder` (`Standing.names/asks/kept`, `Thanks.note/last`) | each a `JournalPage`; a page more: its id in `TABS`, itself in `made`, its word in `TAB_NAMES`; eight ribbons are the most French leaves room for: another goes under one of theirs (`OVER`, `TURNS_TO`) |

- A sprite set out in a room or on a map already built is black near a lamp until `Relief.dress(node, false)`.
- A purse or thanks paid anywhere: `world.fx.show_gains({"gold": n, "thanks": n}, at)`. From a screen's `tree_exited`, only while `world.is_inside_tree()`: the player may be leaving the game.
- A load never stands on a doorstep, nor where one of a tale does: `spots` in `loads.json`, seen at every age. E minds what it takes, so the hero stops before it.
- Gold changed outside the pack calls `state.pack_changed()`.
- `given:<n>` in the story ledger is what a name hands over, once (`Standing.owed`): a flow with `--seen standing:N` needs `given:N` too.
- The letters' chapters are told in any order and numbered as they are begun: `MainQuest.told_as(number, ...)` for every number shown, the chapter's own number for everything else.
