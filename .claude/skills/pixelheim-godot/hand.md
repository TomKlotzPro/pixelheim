# Our hand: how anything in the world is drawn

Read this before drawing, redrawing or adding a picture of the world. `art.md` says which script paints what and how the game stands it, `land.md` how it is lit; this page is the hand itself. A player must believe one person drew it all.

**The look to hold is `target/day.png` and `target/night.png`**, in this folder: look at them at 3x before starting, and set your piece beside them after.

For anything drawn large (a portrait, a plate, a loading picture) the reference is the paintings of `tools/plates/` and `tools/opening/`.

## The look

- **One paintbox**, `PAINTBOX` in `tools/hand/kit.py`. A pixel is a matter and a tone, `C('thatch', 4)`, never a loose colour.
- A matter it lacks is a new ramp of 5 or 6 tones at its end: lights warmer, shades cooler (blue or plum), the darkest near `4a3350` or `182c42`.
- **Light from the upper left.** Every form says so first, in big flat tones. Texture lives only where two tones meet; the middles stay quiet.
- No lone pixel (`tidy`), no gradient, no chequer, no noise, never one stamp repeated.
- **Outline** `2e2036`, one pixel, outside the shape, last (`outline()`). Lines inside are the thing's own darker tone. A thing reads as a flat silhouette: at night one line of light describes it.
- Pixels that matter (a face, a hand, a lock) are placed by hand, in string maps (`Cel.map`).
- One idea to each thing. The village is warm, stubborn, a little crooked; a dragon burnt it and it was rebuilt.

## Grown-up, and refined to the corners

- A building, a beast, a prop reads first as the real thing: its material, its weight, its wear, the light on it. The wink is found at the second look, never the first.
- No face on an object, no googly eyes, no grin on a foe that is to be feared.
- Colours of stone, wood, cloth, hide, rust: no candy. A saturated colour is small and earned (a flame, a banner, a jewel).
- A house's paint has seen ten winters: doors, shutters, boards and painted roofs take `madder`, `woad` or `wine`. `red` and `blue` are for a flag, a flower, a seal.
- What is used shows it: wood split along its grain, rust at the rivets, one thing leaning or mended.
- Shapes with bones: angles, breaks, sag, chipped edges; not balloons.
- No ruled line where a thing meets the ground, no box round it, no pattern repeating side by side, nothing doubled or mirrored.
- A house's last stones sit uneven and weeds lean on them (`masonry.rooted`), but never before its step.
- A dark skin gets the same eyes, lips and teeth as every other: never a caricature.
- A person's face, the same quiet one for all: eyes one wide and two high (`^` the lash's dark over `e` the iris), low, three pixels apart (columns 4 and 8 of a 13-wide head, its middle on 6); no mouth, no brows but the bushy white ones of the old; one `p` of cheek under each eye; a chin five wide. In profile the eye is a column behind the face's edge and the nose one pixel on the eye's lower row. The hair in few large locks with one gleam (`*`) up-left, no thin strand on the nape; skin (an ear, a cheek) between hair and beard, or it reads as a hood.
- The chin is the last row of a head in all three facings; rows that hang lower (a beard, a plait) are counted in the look's `drop`, or in bed the covers come up over the eyes. `tools/hand/folk.py` makes the glad face (with the hero, at a festival: a small smile of shade) and the grave one (the Night of Ash) from it, and `sit` in `folk_looks.py` adds the seated frames; `alike` and `capped` lend one head to another.

## The scale, all to one

- Tiles are 16 x 16. The screen shows 427 x 240 art pixels, each 3 x 3 on a 1280 x 720 screen. Seen from the front and a little above, no perspective.
- A grown person is 24 to 27 px tall with the outline, up to 30 for a giant or under a tall hat, the head a good third of it; a child 20 or 21.
- A doorway is about 18 wide and 28 high, a window 16 x 13. A crate or a fence is 16 tall, a barrel 21, a signpost 37, a street lamp 41, an oak 71.
- Everything stands on whole cells. The last row but one of its picture is its foot, on the ground line.
- It blocks the cells of its base and may rise over the cells behind it: a hero who walks there is shown through it.

## What the game does itself: never paint it

- Shadows on the ground (worked out from the picture's foot and size), pools of light, night's blue, the rim (gold on the lamp's side, silver under the moon).
- Rain, smoke, sparks, water's reflections, and the wind, which bends the top of what sways or a named box of it.

## What a picture must be

- Alpha 0 or 255. One empty pixel all round, inside the canvas.
- `x.png` is its day. `x_lit.png`, the same size, is only what shines by itself at night: panes, flames, a lantern's glass. `kit.save(cel, path)` writes both.
- Many small things are one sheet, not a hundred files (`art.md`).
- Never copied, cut, traced or recoloured from a bought pack.

## How to work

1. Look after every step: at 1x, at 3x among its neighbours, at 6x on a corner of it (`python3 look.py day.png x y w h 6` writes `look.png` where you stand: never commit it).
2. Ask what is the weakest thing there now, redo that, and come back to the whole.
3. Then in the game, day and night: `godot/tools/shot.sh --map M --at x,y [night] --shot X.png`. The real picture is the only judge. What moves is looked at moving.
