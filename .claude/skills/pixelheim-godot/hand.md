# Our hand: how anything in the world is drawn

Read before drawing, redrawing or adding a picture of the world (`godot/tools/hand/`, `assets/world/`). What each family of pictures is and how the game stands it is in `art.md`; this page is the hand itself. A player must believe one person drew it all.

**The look to hold is `target/day.png` and `target/night.png`**: look at them at 3x before starting, and set your piece beside them after. For anything drawn large (a portrait, a plate, a loading picture) the reference is the paintings of `tools/plates/` and `tools/opening/`.

## The look

- **One paintbox**: `tools/hand/kit.py`. A pixel is a matter and a tone, `C('thatch', 4)`, never a loose colour. A matter it lacks: a ramp of 5 or 6 tones at the end of `PAINTBOX`, lights warmer, shades cooler (blue or plum), its darkest near `4a3350` or `182c42`. Run it with a Python that has numpy and Pillow.
- **Light from the upper left**, every form says so in big flat tones first. Texture lives only where two tones meet; the middles stay quiet. No lone pixel (`tidy`), no gradient, no checkerboard, no noise, never one stamp repeated.
- **Outline** `2e2036`, one pixel, outside the shape, last (`outline()`); lines inside are the thing's own darker tone. A thing reads as a flat silhouette: at night one line of light describes it.
- Pixels that matter (a face, a hand, a lock) are placed by hand, in string maps (`Cel.map`).
- One idea to each thing. The village is warm, stubborn, a little crooked; a dragon burnt it and it was rebuilt.

## Grown-up, and refined to the corners (Tom, 2026-12-26)

- A building, a beast, a prop reads first as the real thing: its material, its weight, its wear, the light on it. The wink is found at the second look, never the first. No face on an object, no googly eyes, no grin on a foe that is to be feared.
- Colours of stone, wood, cloth, hide, rust: no candy. A saturated colour is small and earned (a flame, a banner, a jewel).
- Shapes with bones: angles, breaks, sag, chipped edges; not balloons.
- No ruled line where a thing meets the ground, no box round it, no pattern repeating side by side, nothing doubled or mirrored.
- A dark skin gets the same eyes, lips and teeth as every other: never a caricature.

## The scale, all to one

- Tiles are 16 x 16; the screen shows 427 x 240 art pixels, each 3 x 3 on the screen. Seen from the front and a little above, no perspective.
- A grown person is 24 to 26 px tall with the outline, 14 to 17 wide, the head a good third of it; a child 19 to 21. A doorway is at least 27 high and 17 wide, a window about 15 x 12, a street lamp 42, a fence 13, a barrel 17, a table 14, an oak 72.
- Everything stands on whole cells: its picture's last row but one is its foot on the ground line; it blocks the cells of its base and may rise over the cells behind it (a hero who walks behind is shown through it).

## What the game does itself: never paint it

Shadows on the ground (thrown from your silhouette), pools of light, the rim (gold on the lamp's side, silver under the moon), night's blue, rain, wind (it bends the top of what sways, or a named box of it), smoke, sparks, water's reflections.

## What a picture must be

- Alpha 0 or 255. One empty pixel all round, inside the canvas.
- `x.png` its day; `x_lit.png`, the same size, only what shines by itself at night (panes, flames, a lantern's glass): `kit.save(cel, path)` writes both.
- Drawn by a script in `tools/hand/`, its measures (foot, door, flame, chimney) in the json beside the pictures, so nobody types a coordinate twice. Many small things: one sheet and its json rather than a hundred files.
- Never copied, cut, traced or recoloured from a bought pack.

## How to work

Look after every step: at 1x, at 3x among its neighbours, at 6x on a crop. Ask what is the weakest thing there now, redo that, come back to the whole. Then in the game, day and night (`tools/shot.sh --map M --at x,y [night] --shot X.png`): the real picture is the only judge. What moves is looked at moving.
