# The four seasons

Read before drawing anything that stands outdoors, changing what grows, the ground, the crowd or a feast.

The year has four seasons of seven days (`Seasons`): day 1 is spring's first. A season comes in over its first day, place by place, never at a stroke. A harness run and a test keep the plain summer unless they ask (`Seasons.held`), so an older flow is the run it was.

| What | Where it lives | What to know |
|---|---|---|
| Which day is which season, and where | `Seasons`: `LANDS`, `on`, `share`, `now` | Not under a roof, not underground, not the Frostgate. Shaders read the same as their `season` global: `season.gdshaderinc` picks a drawing's season |
| What stands outdoors | `tools/hand/snow.py`, `seasons.py`, `bare.py` | A sheet holds its year side by side: summer, autumn, winter, and spring for `nature`. In a painter say what looks up: `Cel.roofed`, `Cel.up`, `leafy`. A new outdoor sheet is named in `OUTDOORS`, or it stays in summer. Preview: `snow.py <family>` |
| The ground | `meadow.gdshaderinc` (`year_at`, `snow_deep`, `fallen_at`), `GroundDetail.YEAR`, `GroundLayer.turn_year` | Snow has edges and lies thinner by roads, walls and trunks. `year_life` says which maps follow |
| What people live of it | `Almanac`, `almanac.json`; `seasonLines` in `npcs.json` | A first morning (`SeasonLook`), the date, a feast on each season's fourth evening, what grows twice as much or half |
| What it sets out | `YearSquare`, drawn by `things_year.py`; `seasons` and `feast` on a row of `crowd.json` | A piece is laid as `Yards` lays its own, and left out where it does not fit |

- A feast gives way to the story's nights and to the realm's days (`Almanac.feast`).
- Winter light is bright on white ground: look at a new thing at 11:00, at 19:30 and at 23:00 before it is done.
- A sheet 3072 or 4096 px wide is read as a year's, unless its material says `yearless`.
- Ice on the banks is a look alone: nobody walks on the river.

Look: the word `year` makes a picture of each season at three hours of the same place. `--season winter:0.4` shows one coming in, `--calendar` lets the year go by as a player has it: first mornings on days 8, 15, 22 and 29, feasts on days 4, 11, 18 and 25. Report fields: `season`, `date`, `year`.

The real new year: `NewYear.now()` (`state/new_year.gd`) reads the computer's own 31 December and 1 January; rockets over the title (`TitleRockets`) and the village (`FireworkNight.due`), wishes in `npcs.json` (`newYear`). See it: `--new-year`.
