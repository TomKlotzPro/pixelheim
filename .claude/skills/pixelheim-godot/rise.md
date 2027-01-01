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
| A hand lent | `Hands`, `features/hands/`, `hands.json` | One file a job (`jobs/<id>.gd extends HandJob`); paid by its grade (`Afternoons`), once a day each; `--hand forge:bot`, `hand=` |
