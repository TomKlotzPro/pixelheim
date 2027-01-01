# The hero's skills

Each class has a craft of six skills all its heroes share, then the twelve of the path chosen at level 5, and none of another's. A path climbs in three steps (levels 5, 10, 15), each with its own signature on the same key.

Tom's words behind it: a tree that fits the level, the class and the path; a fire mage is never offered ice; insane spells at the top; something that mends in every class.

| What | Its data | How it hangs together |
|---|---|---|
| A tree | `skillTrees` in `combat.json` | the craft is `branch` 1, a path's own (`path`) are 0 and 2, `tier` 0 to 5; the levels they open at are `skillTierLevels` |
| A path's steps | `pathNodes` | only the last step's `passive` counts, so each says all it gives |
| A skill taken out of the game | `goneSkills` | what an old save gets for it |
| Who a skill calls | `summons.json`, `Summoned` over `Pet` | kept in `PlayerLasting`, drawn by `tools/hand/summons.py`; never indoors |
| Its look | `skill_look.json`, by its English name | played by `SkillFx`, `SkillStay` as long as it lasts, `SkillArc` between foes |
| Its strips | `tools/hand/spells_*.py` | a sheet a family, only those on the dock loaded; `spells.py pack fire` packs one, `film` shows a strip moving |
| Its icon | `tools/hand/icons_skills_*.py` | an act at its best instant, a passive a thing at rest |

## What a row may hold

- `kind`: damage, heal or self. A strike names its `reach`: `storm` is all round the hero, `wave` a broad arc, `charge` and `step` move them. `area` strikes all it reaches, `chain` leaps on.
- `field` goes on striking each second, `follows` the hero or stays. `over` spreads a mending out, `ward` takes blows in the hero's place, `boon` lends a passive for a while. A skill whose boon still runs is not worth casting again.
- `inflicts` names an ailment, its odds, how long; a `chill` that isn't cold says what holds the feet (`by`: `brier`, `weight`) and shows a snail in place of the flake.
- `upgrade` is a `patch` over the skill it `requires`; `betters` names the passive it deepens. A `passive` is a key of `HeroRules.NO_PASSIVES`: a new one is added there, read where it acts, and named in `Skills`.
- Every number in a line is the data's. `blowPower` strengthens swings only.

## A new skill

1. Its row, its icon, its look, its French: `test_skills`, `test_item_icons`, `test_skill_fx`, `test_i18n` ask for each.
2. An area strikes as far as it is drawn (`test_reach`), its price fits the class's smallest pool (`test_weapon_craft`), its card holds its words and numbers (`test_skills_page`).
3. A path's leaves, fruits and colours are `PATHS` in `tools/book_art.py`; the summits are `CLIMBS`; the rank-up's boards are drawn by `tools/journal_art.py`.
4. The blow lands when the picture does. In a look: `fly`, `fall` or `wave` (one of them), `round`, `hit`, `self`, `stays` for what goes round the hero, `stands` for what is planted. A wave whose strip doesn't loop comes up row after row.
5. The last of a bough fills the ground, has a beat before and something left after, and still lets the hero, the foes and their tells be seen.

## Balance

`alone fight hurt kill --foe <id> --role <role> --path <step> --level <n> --roll 0.1 skilled --dock <names>`: say the six keys with `--dock`, or the strongest are left out. Two paths of a class stay within about 15 % of each other over one foe and a pack together; one may be better at the crowd, the other at the great foe. A mender who stands still loses.

Harness: `cast --skill ice_armour --crowd 5` casts any skill by its English name, `--behind <seconds>` waits behind those called. Report fields: `casts`, `skillfx`, `summoned`, `summonedhelped`.
- Mana by striking: `craft.rhythms.*.energy` in `combat.json`; a whole chain stays under the class's cheapest strike (`test_weapon_craft`).
