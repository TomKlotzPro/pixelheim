# The crown and the realm

What the hero becomes once the village is a City: ranks, a castle, a crown, a court, a guard, great works, a realm, a country. Nothing is placed by the player: they sign, send or answer, and the game places it well. Its tone is warm and dry; nobody of ours dies, foes are driven off, and every step is seen in the world.

| What | Its data | How it hangs together |
|---|---|---|
| The courier's rise and their crown (`Standing`, `Crowning`, `CrownScene`) | `standings`, `crowning` in `town.json` | told on the square, and before the castle for the crown, by `play_reveals`, kept in the story ledger alone (`standing:N`, `castle_night`, `crowned`, `crown:queen`). A new thing for the head is drawn by five tools: `hero.py`, `icons_caps.py`, `doll_art.py`, `first_art.py`, `hud_art.py` |
| The crown's morning court (`Court`) | `court.hearings` in `town.json` | heard from the throne (`features/throne`), one a morning. An answer gives its friend a `post` in the hall, or lays pieces out by its key in `Yards.RULINGS`; one of the two, always (test_court), and villagers speak of it (`deedLines`, `court:<hearing>:<answer>`) |
| The crown's guard (`Guard`) | `guard.hires` in `town.json`; each is a villager in `npcs.json`, there `when` `guard:<id>` is seen (Fenwick by his `hired`) | signed for at the council table (`CouncilScreen`), the captain first, the squads once the yard stands (`after`): he tells each morning what the round found (`features/guard`). Their cloth is `tools/hand/folk_guard.py`, their faces `tools/portraits/guard.py` |
| The crown's great works (`Royal`) | `royal.works` in `town.json`, stamps `tools/ledgers/works.py` | ordered at the council table, kept in `settlement.projects`; each read where it shows: `Streets.areas` (`work`), `MarketDay.on_day`, `Rampart.plan` (`dressed`) |
| The realm (`Realm`) | `realm.json`: `camps` on real packs' spawns, `places` | the save's `settlement.realm`; conditions `freed`, `joined`; harness `--freed`, `--sent`, `--joined` |
| What waits for the crown | `CrownDay.waiting`, `CrownDay.lead` | a row each in the journal, the first due on the Next line once the story is told: the camp to send the company to, a word owed, the country's morning. Anything new the crown has waiting gets its row there |
| Answers and works laid in the village | `Yards.RULINGS`, `Yards.WORKS`, `Yards.GARDENS`, `Yards.COUNTRY` | a piece takes the place of what stood on its cell; one whose spot is taken is left out without a word, so look at it. A `hedge` asks no open ground round it. A keeper whose counter is outdoors goes in `Court.KEPT` |
| The muster yard, the royal gardens | `Royal.YARD`, `Royal.GARDENS` | recruits in `npcs.json` (`when` the project), cloth `folk_guard.py`, pieces `things_crown.py` and `things_gardens.py`; who strolls there: `strolls` in `npcs.json`, `needs` in `crowd.json`; the bench's rest: `rest_in_gardens` |
| The great map in the hall | `realm_screen.gd`, `features/realm_map/` | painted by `tools/ledgers/realm.py`, then `facts.py`; the company goes to one camp at a time |
| A camp the crown freed | `realm.json`: `away`, `post` (the standard first), `keepers` (the first keeps the fire) | where a pack lives now: `Depths.spawns_by`, `Bestiary.home_of`, `Grudge.home`; `Bestiary.spawns_on` stays the data's |
| The four great camps' fights (`Battles`) | `battles.json`: where the company waits, its words, three waves, the gold | `features/realm_battle/`: `RealmBattle` the fight, `Soldier` each of ours. Won in three waves; what is won is saved, and the camp laid, when it is won, the show comes after |
| The five small camps' fights | the same file: `captain`, `met`, `takes`, `hail`, `more`, `won`, `share` | the same `RealmBattle`, already under way when the hero comes the day the company is sent (`Realm.fighting`): one blow and they have `joined`. Nobody comes: it is settled in the night |
| A place that joins | `places` in `realm.json` (`standards`, `promise`), its hearing in `town.json` under the same id | conditions `joined`, `owed` (with `days`), `kept`; what it hangs out: `Realm.dressing` |
| The country | `Country` (rules), `country_scene.gd` (its morning) | name, cloth and device in `settlement.realm`; every banner asks `Realm.flag` |
| What wears the flag's cloth | `<piece>_<cloth>`, `DYES` in `kit.py` | drawn once a cloth, picked by `Realm.clothed`; a map changed out of sight is drawn again with `Arrival.draw_again` |
| What people call the ruler (`Epithet`) | `leans` on an answer, `epithets`, both in `town.json` | greetings and bows: `features/regard/` |
| The crown's mantle | the hearing `robe` in `town.json` | an answer's `gives` is an item worn at once (`Crowning.put_on`). A new thing for the body: `hero.py`, `icons_coats.py`, `doll_art.py`, then `hud_art.py`, `first_art.py`, a row in `catalog.json` and in `HeroDoll.BODIES` |
| The council table, in the war room (`castle_war`) | `council_screen.gd`, `tools/ledgers/council.py` then `facts.py` | four ribbons (`GoodsPage.show_ribbons`), the banquets first: a coin on one with something to pay for now, a tick once all is done |
| Safe roads | `roads.json` (`RoadFolk`), `features/safe_roads/` | a freed camp's road has its patrol and travellers; the places' stalls on market days: `market.guests` in `town.json` |
| The castle's banquets (`Banquet`, `BanquetDay`) | `banquet.json`: menus, the kitchen's `hands`, the village's `talk` | signed for on the council table, laid at 17:00, open from 19:00 to 23:00, three days between two. Pictures: `tools/ledgers/banquet.py` then `facts.py`, `tools/hand/kitchen_day.py` |
| A banquet's evening | `features/banquet/`: `BanquetHall` seats them, `FeastTable` lays the tables, `BanquetScene` plays it; words in `banquet_evening.json` | drawn by `furniture_banquet.py` and `folk_feast.py`; who is at table isn't at home nor on the square |
| The realm on the map and in the journal | `MapCountry`, `JournalReign.entries` | a new kind of line in the Reign needs its `reign_<id>` stamp in `tools/journal_art.py` |
| The ruler's afternoons | `assets/data/afternoons.json`, `scripts/state/afternoons.gd`, `scripts/features/afternoon/` | a play is a file of `plays/`; `--afternoon hearing:answer[,play|bot|told]` |

Balance of a great camp: `--sent <camp> battle hurt kill skilled --roll 0.12 --reads 0.5 --drink key --potions greater_potion:3 --dice n` prints `[battle]`: aim at 8 or 9 wins in 10, 45 to 90 s, soldiers near a quarter. A small one, `--sent <id>:today battle`: 9 in 10, 30 to 60 s.

A scene on the square needs `MarketDay.open` to give way to it, and gathers only villagers who pass `RevealScreen.comes`: a town redrawn that frame still holds the old ones.

Harness: `--freed`, `--sent`, `--joined`, `battle`, `country`, `--country name:cloth:device`, `--epithet`, `--purse`, all with `--town-tier 4 --house-tier 4 --seen crowned,crown:king`. `--road <id>` brings a patrol, `--banquet <menu>:due` an evening at table. Report fields: `realm`, `posts`, `epithet`, `regard`, `road`.
- A commission seen in the village is a row of `Yards.WORKS` by its id.
