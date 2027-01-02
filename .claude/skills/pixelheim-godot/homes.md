# The homes: every front door opens

Forty-two doors, in the village and in the towns beyond it, each with a room of its own behind. They are data: a home is a row and its pictures, no code.

| What | Where it lives | What to know |
|---|---|---|
| A home | a row of `homes_<group>.json`, its group in `Homes.GROUPS` | `mapId`, `door`, `out`, `houseTier`; its plate is `name`. `enter`: a landmark's door, gone in by E. `Homes` is pure, its feature is the door |
| Its room | in the row, laid as in interiors.json: `size`, `way`, `shell`, `pieces`, `yard` | besides: `corners` rounds the floor, `tucked` allows a pair to overlap, `bare` marks a provisional room the tests let be |
| Its pictures | `tools/hand/indoors_<group>.py`: `LOOKS`, `SHELLS`, the pieces; one sheet a group | a name is looked for there first, then among furniture, rooms and things |
| Who is in | `folk`: a known villager by `who`, with `hours` and a `bed`; the others by a `sprite` | a villager with a bed goes home after dark (`Folk`), not on a night the village keeps them out nor from a banquet. Whoever serves by night has none |
| Somebody drawn for a home | `tools/hand/folk_home_<group>.py`: `HOMES` | `folk.py` takes them all in, and draws the sleeping head of anybody who can `sit` |
| What E reads there | `reads`: a piece, its line | a line is about the people, never about the furniture |

- Somebody is there at every half hour of the day (`test_homes`): one nameless person or beast by day, one more for the evenings the owner is out.
- What a piece's facts may say: `burns` (`hearth`, `fire`, `brew`, `ice`: its light, day and night), `steam`, `fps` for its frames, `flame`, `panes`, `far`.
- A room looks like no other: its own size, wall and floor, the hearth elsewhere, one lit centre, half its floor walkable. The front outside already says who lives there: the inside carries it on.
- An evening out ends at eleven (`Evenings.TILL`). In bed, a look's `abed` patches take spectacles off, its `nightcap` stands for a hat (`folk.py`).
- A `reads` on a bench wins over whoever stands behind it: give their row `counter` instead.
- More doors cost nothing in the street: a room is built during its door's fade (`MapAhead`).
- To look: `--map town_maren --at 8,7 --town-tier 4 --house-tier 4 --hour 20:30`; the word `rooms` enters every one of them; report field `household`. Flows: `homes.txt` and one file a group.
- Somebody seated: `x`, `y` is a cell to walk to beside the seat, `seat` the foot on the bench's own foot line, with `rise`. A round room: `round_room()` in `indoors_maren.py`. `pose: "sleep"` for a beast said to be asleep.
- What stands on a floor is drawn in the order of `RoomsLayer.row_of`, its own foot's row.
- The hero's first morning at home, bread on the table: `features/home_rolls`, `--rolls`, its day kept in `house["rolls"]`.
