# The last night: its three ways, and what follows

Read before touching the Night of Bells, the crown's march, the quiet evening, Fafnyr's collar or anything said once it is off. **He dies in none of them, and until the collar comes off nothing says he is gentle** (`story.md`): notes of a release, titles and hints included.

`Finale` knows which way was lived (`way`: a march or a quiet evening wrote it down, else it was the hold) and whether he is free (`is_free`, never `bells_collar` by itself). All three end in the same place: the chapter's last step met, `morvax_choice` next.

| The way | Who is offered it | Where it lives |
|---|---|---|
| The hold: the Night of Bells | everybody | `Bells`, `bells` in `progression.json`; `Night` plays it on the village's map |
| with an army | whoever `Army.groups` brings: the guard, the recruits, the places that joined | `LastNight`, `last_night.json` over `army.json`; `features/last_night/`: `Muster` on the square, `MusterOrders` what each banner does, `MusterScene` their coming and the dawn, `Kin` the hero's dragonet before him |
| The crown's march | a crown, the fifth letter in the satchel (`Ascent.may_order`), at the great map | `Ascent`, `march.json`; `features/march/`: the column, the road, `SummitFight`, the summit's painting |
| The evening nobody strikes | whoever has read and seen all there is (`Sit.left`) | `Sit`, `sit.json`; `features/sit/`, a stage a part |

## The hold

- It begins when the hero is in the village with chapter 7 next. Its beats are that chapter's steps: the lanterns, the embers and the roofs, the hold until dawn.
- Each of its `jobs` is done only if its villager lives there by then. It can be won with nobody home (`test_bells`), and nobody sleeps through it (`Folk.up_tonight`).
- Until dawn every way out is barred, and nothing is asked or handed in. A fall or a load takes up the beat again.
- With an army the clock goes by the collar's rivets, not by the seconds: a banner glows for what he is about to do, its people hold him, the hero strikes one rivet. `asks` calls everybody once; a banner called for nothing costs its own turn.

## The two others

- They hold the clock, the folk and the doors by a beat of their own (`Bells.MARCH`, `Bells.SIT`), higher than the night's: wherever a beat is compared, leave them out, and ask `Ascent.running` or `Sit.on` before anything the night does.
- Where one is in them is the story ledger's (`march:`, `sit:`), swept out at the end: a save made on the way finds the column, or the lamp, where it was.
- A sprite added once a map is built needs `Relief.material`, or the lamps turn it near black.
- The summit is a painting (`MapView.SUMMIT`, `summit.json`): its own layer, what blocks a step, and the view that stands back for good.

## After the ending

- Morvax asks one question by the fountain. The answer, `ending_home` or `ending_stay`, is the story's last word, and `Homecoming.place` where he stands after.
- The last chapter, the first lamp (`features/first_lamp/`), opens on that answer.

## Seeing it

| To see | Pass |
|---|---|
| the night, at a beat | `--bells <n>`; who came: `--joined saltmere,frostgate`, `--seen crowned,guard:captain` |
| the army coming, an order, rivets off | `--coming <s>`, `--order nets:told`, `--rivets <n>`, `conduct` (played by itself) |
| the march | `--march order`, `town`, `road`, `gate`, `ledge`, `letter`, `summit`, `rivets` or `won` |
| the quiet evening | `--sit asked`, `lamps`, `last`, `given`, `climb`, `summit`, `rivets`, `flight` or `home`, with `--hands` |
| Morvax's question, the ending | `choice`, `ending` |
| the first lamp | `--firstlamp far`, `carried` or `home` |

Flows: `last_night.txt`, `march.txt`, `sit.txt`. Report fields `bells`, `muster`.
