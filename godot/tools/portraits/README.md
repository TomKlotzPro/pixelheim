# The faces of everyone who talks

`python3 godot/tools/portraits/draw.py` draws them all into `godot/assets/ui/faces/` (needs Pillow); names after it (`draw.py maren bram-2`) draw only those. The game shows them through `Faces` (`scripts/faces.gd`): 3x in the talk box, 2x behind a counter and in the journal.

They are drawn in the hand of the hero's large portrait (`tools/doll_art.py`) and of the loading paintings: grown people of natural proportions, small eyes in the brow's shadow, flat tones on planes, long tapered folds, cloth in plant and earth dyes, one light from the upper left. The first set (2026-12-25) had heads forty rows high, wide grins and pink cheeks: the player found it childish.

# Drawing one

`portraits.py` is the example, `sitter.py` the hand, `kit.py` the strokes under it. A portrait is a function that returns a `Sitter`; its name is the villager's `sprite`. Add it to the `CAST` of its file and `draw.py` finds it. `<sprite>-2` is a second mood (`Faces.of` says when it shows).

## 1. One idea, told with a straight face
Grep their lines in `npcs.json`, look at their sheet in `assets/world/folk` at 6x: same hair, skin, clothes, dyes. Find the one thing they hold or do that says who they are. Bram leans, on a cheese; Hilda fries an egg on her hammer; the captain holds Oskar's shield. The face stays calm: the thing is read first as itself, the smile comes at the second look. No grin, no tongue, no sweat, no pink cheek, no staring eye.

## 2. The 64 grid
- The bridge of the nose (`at`) near (29, 25). Crown on rows 5 to 9, chin near row 41, a neck, shoulders out to columns 2 and 61 at the foot. A hat: `at` goes down to row 30 or so, the head stays its size. A child is `k=.88` with a short chin, never a big head.
- The words are on the right: they look right (`profile(-1)` for the one who will not). The right third is for what they hold.
- Rows and columns 0 and 63 stay free for the outline; the foot is cut straight at row 63, the box's frame hides it.

## 3. The order
`bust`, `neck`, collar, back hair, `ear`, `face(age)`, `eyes`, `nose`, `brows`, `mouth`, hair in front, then the thing held and its hand.
- `Sitter(skin, at, tilt, size, jaw=, chin=, cheek=, ridge=, top=)`: a pixel or two makes another skull. `face(0)` a child, 1 grown, 2 lined, 3 old: the crease by the mouth comes at 2, a young face with one looks sad.
- `cel(shape, matter, shade, lit, lines)` is everything else; `on(...)` is the same round the head, and shades the skin under it. `lines` are (tone, width, points): long, thin at both ends.
- Matters are four tones, lit to deep, the shades going to plum. A new one belongs in the list, not in a portrait, unless it is one thing (a canary).
- Eyes and mouths are typed pixels (`EYES`, `MOUTHS`) and the same for every skin. On dark skin no round white eye, no wide grin, no red mouth: that is an old racist caricature.
- Hair is locks with uneven tips, a parting, a hairline that is not straight. One smooth shape reads as a cap.
- Hands: `HANDS`, or `spread` for an open one. No lone raised finger.
- Steam and smoke go in `air`: no line round them.

## 4. Check, every round
`python3 sitter.py sheet.png bram bram-2` (5x, as the talk box shows them, and at 1x). Without a name: the bare heads.
1. As the box shows it: who is it, what are they holding, what do they feel? The only size a player sees. What else could it be? Ilka's nail between her lips was a cigarette, Marta's fish tail a neckerchief.
2. Beside the others: is it the same skull again?
3. At 5x: background showing between hair and cheek, a prop that floats, a fist that touches nothing.

Name the weakest thing, fix that one, look again.
