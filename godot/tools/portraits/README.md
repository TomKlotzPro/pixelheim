# The faces of everyone who talks

`python3 godot/tools/portraits/draw.py` draws all 69 into `godot/assets/ui/faces/` (needs Pillow); names after it (`draw.py maren bram-2`) draw only those. The game shows them through `Faces` (`scripts/faces.gd`).

# Drawing one

`portraits.py` is the example, `kit.py` the tools. A portrait is a function that returns a `Pic`. Its name is the villager's `sprite`; add it to the `CAST` of the file it belongs in, and `draw.py` finds it. `<sprite>-2` is a second mood (`Faces.of` says when it shows).

## 1. One idea first
Grep the villager's lines in `npcs.json`. Find the one gesture or thing that says who they are, and is a little funny: Bram leans, on a cheese; Pell's canary nests in his hair and glares; Maren has a quill behind her ear and a letter in her hand. One idea, two props at most. Then hair, skin and clothes from `VILLAGERS` in `puny_art.gd`: the same person as in the world, at a glance.

## 2. The 64 grid (shown at 3x)
- Head with hair: about 40 rows high and 35 to 43 wide, spikes included. Crown on rows 2 to 5, eyes on rows 22 to 30, chin on rows 40 to 45, shoulders from there out to 2 or 3 columns from the sides at the foot.
- Something on the head: the head goes down, never smaller. Pell: bird on rows 1 to 17, eyes 37, chin 54, no neck. A thing beside the head (quill) may touch row 1.
- Rows and columns 0 and 63 stay free for the outline. The foot is cut straight at row 63, with no outline: the talk box's frame hides it.
- Tilt the head 3 to 6 degrees, 20 for a slouch. Never a mirror: one brow up, one eye tighter, a parting off centre. The words are on the right, so the eyes look right (`look=1`).

## 3. Light and tones
- Light from the upper left. Left shoulder, left lock, left cheek are light; the right side and under the jaw are shade.
- Five tones a material, light to dark: `[0]` a few pixels, `[1]` the lit plane, `[2]` the middle, `[3]` the shade, `[4]` only lines and the deepest shade. A plane gets two or three. 25 to 37 colours in a whole portrait.
- Outline `21051d`, one pixel, drawn by `image()`. Inside, a part's line is the `[4]` of what it lies on, never black.
- `SKIN` pale, plain, tan, brown and `HAIR` white, grey, black are in the kit; tan is new and unproven. For the rest, `ramp(SHADES[...])` with the game's own dye. White hair and cloth: use `HAIR['white']`, its shade is lilac, not grey.

## 4. The face
- `ball()` for the base, cuts near `(.965, .56, .02, -.45)`, pale skin `(.945, .3, -.1, -.6)`, then `tidy()`, then planes by hand: shade under the fringe, one warm patch on the lit cheek.
- **Eye**: a dark lid line on top only, 6 to 8 wide; cream white below it, 2 rows, or 3 when awake; iris 2 or 3 wide, touching the lid, one light pixel upper left; a thin `[3]` line under it all. No ring round it.
- **Brow**: 2 thick, tapered, a clear row of skin between it and the lid. It makes the expression: move it first.
- **Nose**: a light shape with its right and under side darker, two or three `[0]` pixels, two dark nostrils. Big is good.
- **Mouth**: one dark line, never flat, one corner higher. Open: the lip line stays, one band of teeth under it, dark behind.
- **Second expression**: the same function with another `face`; only eyes, brows and mouth change.
- **Dark skin**: no round white eyes, no wide white grin, no red mouth. That is an old racist caricature; my first `bram-2` leaned that way. Warm whites (`ead8ba`), lids on, brown irises, the lip line over the teeth.
- **Age**: brow lines, hollow cheeks, two folds from nose to mouth, cords in the neck, thin lips. Without them white hair looks 40.
- **Beard**: `stubble()` one flat tone, `bristles()` dots for white.

## 5. Hair, cloth, hands
- Hair is locks: a flat shape, one broad light `brush()`, thin dark ones from the tips up. Not a ball.
- Cloth: a light band on the left shoulder, a shade side, two or three folds, and one thing that is theirs (patch, strap, shawl).
- Hands are the hardest: type them as `rows()` (see `FIST`), or two fingers and a thumb. Look at them in black: my first thumb was a rude gesture. An arm grows from the shoulder: draw all of it, then lay things over it.

## 6. What looked wrong at first
| Wrong | Fixed by |
|---|---|
| Face half mud | `[4]` was the shade: lower the last two cuts |
| Frog eyes | no ring, smaller white, bigger pupil |
| A fist like pancakes, a cheese like a dice | bigger, uneven shapes, some cut by the edge |
| A blob in black | daylight between arm and neck (`p.px.pop`), a prop past the outline |
| The same boy four times | that is what the helpers give alone (`python kit.py out.png`). Draw every skull, jaw, nose and hair anew |

## 7. Check, every round
`check([pics], 'sheet.png', [pictures from the game])`: 3x on parchment, in black, on grass, beside the villager's own sprite, the hero and the icons.
1. In black: who is it?
2. At 3x: is it them, and what do they feel? This is the only size a player sees.
3. At 12x: clean the clusters (`tidy()`, `smooth()` take off lone pixels and nubs).

Name the weakest thing, fix that one, look again: five rounds at least.
