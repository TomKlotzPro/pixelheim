# Screens, the courier's book, words in play, keys and sound

Read before adding or changing a screen, a page, a list, a button, words over the world, a key or a sound.

**Every menu is a page of one drawn book, every small panel a paper from the same desk, both in our own hand** (`hand.md`).

Flags, flows and pictures are in `verify.md`, the words themselves and their French in `story.md`.

## Which class to extend

| Extend | For | Read beside it |
|---|---|---|
| `LedgerScreen` | rows to choose, a card, one thing E does: the bank, a board, the chest at home. An empty one calls `show_nothing`, never a row that says so | `bounty_screen.gd`, `bank_screen.gd` |
| `GoodsPage` | a long list under ribbons, with its own rows and card: the pack, a shop's counter | `inventory_screen.gd` |
| `BookPage` | any other page of the book | `stats_screen.gd` |
| `FirstPage` | the pages before a game begins | `saves_screen.gd` |
| `Screen` | a conversation, a scene, the map, a small box over the world | `pause_screen.gd` |
| `SumSlider` | a sum, on a ruled line | `bank_screen.gd` |

- Build in `_open()`, never `_ready()`: `Screen` has its own, which holds the world, puts the screen on top and eases it in.
- Answer a key in `_command(event)`: return the call to make, or an empty `Callable()` to let it go on to closing (Esc, the menu key, the right button, `closing_actions`).
- Never write `get_tree().paused`. Open screens hold the world and are counted; when the last one lets go the world runs at the next frame, so a test awaits a frame before it measures.
- A box over a page is `open_over(box)`: it stands a layer up and Esc goes back one level.
- A page nobody asked for sets `Screen.unasked`: a key pressed as it comes doesn't close it. A flow that meets one puts `wait,wait` before its key.
- A talk has the view make room above it (`CameraRig.make_room`), and the cards step aside (`HudCards.give_way`).
- `dim()` lays the courier's table and puts the HUD and the floating words away; `dim(0.6)` darkens the world round a small box. A screen that shows the world (a talk, a scene) never calls it.
- What starts the world over (a language, a slot, a new hero) calls `reload_world()`: it hushes the music, covers the build and takes no second press.

## Adding a screen

1. `scripts/<name>_screen.gd`: its `class_name`, its `## areas:` line, `_open()` and `_command()`.
2. Its way in: `world.screens.open_screen("<name>")` loads it by that name. A key: the list in `World._unhandled_input` and `Controls.BINDABLE`. A line in the menu: `HudMenu.SCREENS`.
3. A drawn page: its tool and its marks (next section).
4. A harness step that opens it: `step_<name>()` in `scripts/harness_steps/screens.gd`, its row in `harness_flags.txt`.
5. Its name in both lists of `test_fit`: it lays every screen out in five shapes of window, in both languages and in Large text. A full page also goes in `FULL_SCREENS` of `test_ui_language`.
6. Flows beside `fit-stats` in `flows.d/screens.txt`: French, `--lang en`, `large`, and `--pseudo` (every word a third longer). A look book shot, area `screens`.

An option is no screen: its value goes in `GameSettings`, its row in `OptionsScreen._build()` with its `tab` and its `help` (what it changes, what Off gives). A tab has room for seven rows (`test_menus_keys` measures the help).

## Drawing a page of the book

A page is 427 x 240 art pixels, three canvas pixels to one (`Book.PX`). A tool paints its layers into `assets/ui/book/` and writes its marks, where each thing and each word goes, in a json beside them.

| `godot/tools/` | Draws |
|---|---|
| `book_art.py` | Stats, Skills, a chapter's page |
| `pack_art.py` | the pack, the shop, what the goods pages share |
| `ledgers/` | the ledgers' pictures, Options, the story's last choice |
| `journal_art.py` | the journal, the letters, the rank-up |
| `codex_art.py`, `beasts/draw.py` | the bestiary, its beasts |
| `doll_art.py`, then `first_art.py` | the big hero, then creation and the saves; the scene behind (`first_scene.py`) is the title's own town and sky: change `tools/title`, run this again; its trees are `first_leaves.py` |
| `desk_art.py` | windows, buttons, ribbons, tags, plates (`assets/ui/desk/`) |
| `hud_art.py` | what stands over the world in play, two canvas pixels to one |
| `map_ink.py` | the map's stamps |
| `plates/`, `portraits/draw.py` | the chapters' plates, everyone's face |

- **Move a thing in its tool, never by a number in the script**: the script reads `Book.marks`, and the test of the page reads the same json.
- `Book.piece` stands a layer at its own place, `Book.stamp` on a mark, `Book.stretched` between two ends that keep their size, `Book.write(label, mark)` puts words in a box. On a `GoodsPage` the same are `sheet`, `piece`, `stamp`, `word`.
- A json with `"on"` lies over another page's marks. Marks that move in Large text go under its `large`.
- Everything stands on `book`, the node that rises as the page opens. A test that measures places turns Reduce motion on first, or it reads them on the way up.
- `show_rows` builds only the rows the page shows, whatever the list's length: fill one in `_fill_row`, and never count the list by its nodes.
- A ledger overrides `_title`, `_intro`, `_view`, `_rows`, `_card`, `_verb` and `_footer`. A row is a dictionary: `label`, `picture` or `icon`, `note` or `cost`, `enabled`, `why` when it isn't, and `action`, which returns the line to show after.
- A new work or wish of the town needs its picture there too, `ledger/<id>.png`.
- `Book`'s pieces let the mouse through. Whatever else you lay over a page must too (`MOUSE_FILTER_IGNORE`), or a click stops on it.
- Whatever moves asks `GameState.settings.reduce_motion` first and, with it on, stands at once where it would have come to rest.
- **A texture asked for only inside `_draw` is freed before the frame ends and draws white.** Keep it in a member, or take it from `UiStyle.desk`, `HudArt.texture` or `GoodsPage.art`, which keep theirs.
- Redrawing a piece of the desk, keep its `margins` and `content` in `desk.json`: the words of every button sit by them (`test_ui_kit`).
- A new beast in the bestiary: its drawing in `tools/beasts/` (in that file's `CAST`), and its red thread in `PARTS` of `codex_art.py` when it has a trick to tell (`test_codex_page`).
- A new shape of weapon, shield, hat or armour: its drawing in `doll_art.py` too, for the big hero (`test_hero_doll`).

## Windows, buttons and tabs

- Off the book, everything is built by `UiStyle`: `window`, `box`, `button`, `tab`, `tag`, `slot`, `purse`, `coin`, `hints`. A look it hasn't is a new piece in `desk_art.py`, not a style made in a screen.
- A state shows in a shape, never in a tone alone. `box(fill, rim, padding)` knows them: a `LAMP` rim is the choice, `Color(CARD, 0.5)` a row of a list, any other share of `CARD` an empty or unusable place.
- No words straight on the table but titles and keys: the rest lies on `UiStyle.page(rect)`, between x 80 and 1200, its words `INSET` (24) in, two pages `GAP` (16) apart.
- What the keys are on wears `UiStyle.focus(button, on)` or, on a page, `draw_choice`: the red ribbon or the red loop. The playtest's `focus` reads it from there.
- A button's key stands on a cap, `UiStyle.button(text, action, "{key:interact}")`, never in its words.
- Gold is `UiStyle.purse` in a screen, `Text.coins` in a row or on a tag, « gold » spelt out in a message.
- What owns a tooltip needs `texture_filter = TEXTURE_FILTER_NEAREST`, or its paper blurs.
- A thing's numbers come from one place: better or worse is `Trade.gains` and `Trade.verdict`, what a blow hits for `HeroRules.attack`. The pack, the counter and the Stats page disagreed when each worked them out.

## Which type, size and colour a word takes

| Where | Type and size | Colour |
|---|---|---|
| a page of the book | `Book.ink(text, px, colour)`: 16 at least, 18 for what is read | `INK`, second rank `FADED` |
| a window, a tag, a toast | `UiStyle.label` at `TEXT` (20), `UiStyle.heading` at `BIG` (30) | the same |
| a button or a tab | what `UiStyle.button` gives | `UiStyle.plank_ink(lit)` |
| on the dark table | `UiStyle.TEXT` | `CREAM`, second rank `DUSK`, `GOLD` |
| a title card | `TITLE` (60), `TITLE_SMALL` (44) | |
| floating over the world | `WorldFx.FLOAT_PX` (24), outlined | |

- `LAMP`, the red ink, is what's chosen or can't be paid, `GAIN` what gets better, `FINE` and `EPIC` a thing's rarity.
- `test_ui_kit` holds the contrast at 4.5 on the paper and the ribbon: a new pair of colours goes in it.
- The pixel face is for the letters on keycaps. PIXELHEIM is a drawing (`TitleScreen.lettering`, `tools/title/name.py`, then `splash.py` and `favicon.py`). Everything read is Alegreya, cut by `tools/type_cut.py`: never edit a font file. `test_type` names a letter the face lacks.
- Type straight quotes: the face prints them as a printer's.
- A stat is its icon, its whole word and its value, never a line of « DEF 46 ». Total defence is « Armour » with the `armor` icon, not the defence stat's shield: they are two numbers.

## Words that fit, in French and in Large text

- French runs about a third longer, and Large text (Options, the `large` flag) grows what is read. Look at both before English.
- What is read a sentence at a time takes `UiStyle.reading(size)`, which Large text makes `BIG`, and stays up `UiStyle.reading_seconds(text)`.
- A paragraph: `Layout.wrapped(label, width)`. A list with an indent: `Layout.hanging`. Pieces that may go on to a second row: `Layout.flow()`. A name in a row: `Layout.ellipsis`.
- On a page, `Book.fitted(label, text, room, sizes)` takes the largest of `sizes` that keeps to its room, and answers whether even the last did.
- Words measure right only once their node is in the tree: before that they measure in another type.
- Empty a list with `Layout.clear(container)`: `queue_free` leaves the old rows there to be measured beside the new for a frame.
- What crosses the canvas's edge on purpose carries the meta `Layout.DECOR`. What nothing may stand on carries `Layout.CLEAR`, and `test_fit` then watches it.
- A sentence is `Text.t("%d wolves left") % n`, translated before its values go in. A fixed string on a `Label` or a `Button` translates itself; `Book.ink` doesn't. Lists, dates, percents, decimals, thousands: `Text`'s own helpers.

## A list that scrolls, a card that pages

- A `GoodsPage` and a ledger do both by themselves.
- What is dragged on a page of the book is a `Carry`: `_lifts` says what a row gives, `_worn_at` what a place on the figure takes. Every drag has a button or a key that does the same.
- Elsewhere: `Layout.reader(label, width)` makes the window and `Layout.read` fills it, `Layout.lined(scroll)` ends it on a whole line, `Layout.paging(scroll, event)` comes first in `_command` (the page keys, a pad's right stick, the wheel), and `Layout.footer_for` names the key only when there is more to read.
- Page Up, Page Down and the right stick page (`Controls.paged`). The shoulder buttons are the fight's.
- Up from the first row is the last, down from the last the first.
- After a list changes (a sale, a tab, a quest handed in), the choice stays on the same thing, found by what it is and not by its row: the next E once bought another.
- What was said of a row (a refusal, « Bought ») goes when another is chosen.

## Keys, mouse, pad and touch

- `Controls` alone fills the `InputMap`. An action the player may rebind goes in its `BINDABLE`, with its pad button in `PAD_BUTTONS`.
- A letter that is one screen's alone goes in `Controls.OWN`, read with `Controls.own_pressed(event, name)`: it moves aside when a rebind takes its key.
- In words a key is `{key:interact}`, never its letter: `Controls.say` puts in the player's own key, or the pad's button while a pad is in hand. Esc is `Esc` in code and in footers, « Échap » in French prose.
- When the hands change, `_hands_changed()` writes the keys again.
- The mouse reaches all that the keys reach: the first click on a thing chooses it, the second acts (`clicked_again(what)`), the right button is Esc but in a scene (`_is_scene()`), and a footer's words press their key.
- What only a letter does needs `_tap_actions()` on a phone. The arrows, OK and Back are there already.

### The line of keys at the foot

- `say_keys(line)` on a page of the book (laid at the frame's end, or when `footer` is read), `UiStyle.screen_footer(line)` elsewhere: `"{key:interact}  buy    {key:sort}  sort    Esc  close"`. Two spaces between a key and its word, four between commands, leaving last and always « close » (`test_ui_language`).
- Name only the keys that do something on what is chosen now (`test_menus_keys`).
- A line in pieces is joined with `+`, never filled into a format: the catalogue finds each piece as it is written.

## E never acts by accident

- What E does before a cell is one ordered list, `Things.rows`, and the tag over the thing reads it too. A new thing to use goes there, or in a feature's `prompt_at` and `interact`. What the hand takes (`TAKEN_BY_HAND`) is taken from any side.
- E's tag (`PromptTag`) has one place, over what it is for (`Prompt.spot_over`): never at a side, never under.
- Written apart, the cap stands over one thing while E takes another (`test_no_accident`).
- What closes, or opens under a pressed key, calls `Screen.hush()`: E does nothing for 0.4 s, so the press that ended a talk never buys a loaf.
- What a talk's E opens (a counter, a ledger) opens `resting`, with no row chosen: the first E only chooses one, the next acts. A question goes further: E does nothing before an arrow has chosen an answer.
- So in a flow's `--keys` a purchase is two `e`, and the E after a talk is `wait,e`.
- What can't be taken back (a drop or a salvage of more than junk, a path walked, a slot cleared) and a big buy ask for the same key again, the loss or the price in the question.
- A talk is a `DialogueBox`: its `npc` (`id`, `name`, `lines`), then for a question its `choices`, `on_choice` and what the speaker answers to each, `replies`, said in the same box.
- A talk gives, takes or leads on only once it is heard to its end. One that can't be told again sets `must_hear`, and Esc doesn't leave it.
- Every card (a chapter, a dawn, a reveal) goes on with E, as with Esc.

## The HUD

- `HudDock` (`world.hud.dock`) holds the health, the mana, the potions, the skills and the menu's book. Call its `refresh()` after a change to anything the hero shows.
- In calm play the skills and the potions fade. Something new that needs them goes in `busy()` (keeps them up as long as it lasts) or calls `wake()` (brings them back once). `test_quiet_hud`.
- What's placed by where a thing stands in the world goes through `Hud.to_screen(rect)`: on a phone or a tablet the canvas is offset, and a sum done by hand lands beside it.
- The three pockets of potions: `Upkeep.quick(slot)` says what each holds, `put_quick` keeps the player's choice (`pack.quick`), `PlayerHealth.press_quick(slot)` drinks it (`test_quick_slots`).
- Words over the world stand on paper (`UiStyle.plate`, `told`, `paper_tag`), never on a see-through box, or they are outlined floats.
- The keys of a scene over the world are `UiStyle.plated_footer`. What hangs at the top right begins at `Hud.UNDER_CLOCK`; what comes at the top left keeps off `Hud.next_rect()`, the line that says where to go next.
- A picture of the screen is as large as `get_visible_rect() * get_final_transform()`, never its texture: on a dense screen a frozen road covered the square.
- A new piece of the HUD joins the rects the words keep off (`Hud.shown`). A flow's report says `hudclash=` when two overlap: it must stay empty.

## Saying something in play

| What is said | Call |
|---|---|
| what the hero won | `world.fx.show_gains(gains, at)`: it floats up from where it was won |
| a thing that happened, read when there's room | `world.messages.log_lines([line])` |
| a word over somebody's head, as the hero goes by | `world.fx.say(text, at)`: it breaks its own lines and keeps on the screen |
| a foe's or a fight's word | `log_fight(line)`: ahead of the rest |
| true for this moment only | `log_now(line, holds)`: up within two seconds, while `holds` says so, or never |
| true on this map only | `log_here(line)` |
| a quest taken or done, a level, a refusal | `flash(text, holds)`: the plate |
| « press E again » | `ask(text)` |
| how to do a thing, the first time | `world.hud.hint(id)` |
| a great moment's name (a victory, a foe that stands down) | `world.hud.cards.title_card(title, line)`; a place says its own |

- **Prefer the smallest one that does.** A gain floats and is never a plate; a big box in the way of play is the complaint this game has had most. Longer news is a letter, a talk or a page.
- The log shows one line at a time and the plate two lines for 4.5 s at most; `TextBudget` queues the rest and folds the same line said twice.
- A hint is a row of `hints.json` (`text`, and `touch` for a phone), one short line in both languages, true only while its case in `HudHints.hint_there` says so, and gone for good at `hint_learnt(id)` (`test_hint_turns`).
- `WorldFx` finds each floating word a free place. Measure one with `WorldFx.ink_of(text)`, not with the label's box.
- The marks over heads are `Marks`: rows of letters, a pixel each. Never scale or turn one: draw another. The arrow at the edge is drawn from its shape for each of `ARROW_WAYS`; `HudArrow` turns it on a spring, toward where the walk leaves the view.

## The map

- The map is a double page of the book: its places are `book/map.json` (`tools/map_page_art.py`), its land is painted on the book's own paper (`MapPainting.in_book`). The lookout alone keeps its parchment.
- `MapGround` works a map's page out from its own tiles, so a changed map is a changed chart.
- A new kind of tile is drawn as grass there until it has its rows: `WASHES` for its colour, `SCATTER` and `PROPS` for what stands on it.
- A new cave's floor goes in `FLOORS`, a door told from afar in `LANDMARKS`, a shop in `SIGNS`.
- A new stamp: draw it in `tools/map_ink.py`, run it, paste the `STAMPS` it prints (`test_map_ground`).
- The pages, the names of regions and the ways out are `Atlas`'s. A place is spelt everywhere as the map spells it (`test_a_place_is_spelt_as_the_map_spells_it`).

## The postcards

P in play: `PhotoScreen` frames the world with the real camera (`CameraRig.frame`), `PostcardScreen` is the card on the table (its border, its line, the picture saved), `PostcardsScreen` the board of the last twelve. The card itself is `Postcard`, its rules `Postcards`, its art `tools/postcard/draw.py`. In a harness run always give `--postcards <scratch folder>`: without it nothing is written.

## The title and the loading picture

- The title is a painting in layers (`TitlePicture`), and the loading picture is its first second. Repaint in this order: `tools/title/title.py`, `tools/title/pack.py`, `tools/splash.py` (`test_loading`).
- The same painting opens from a place, the courier's hill (`features/hill/`): `HillPicture` tells it the clock, the village's age, the lighthouse, the dragon, a festival's lanterns and the weather (`HillWeather`; `overcast` greys the colours). The last row of `hours.png` (day) and `valley_0.png` to `valley_3.png` are for it alone, so a repaint is looked at from there too: `--map overworld --at 65,61 --walk u --hour 11:00 --keys e`.
- **No world stands behind the title**: `world.map`, `world.view` and `world.hud` are null there. The hero to show is `GameState.hero_in_hand()`, their pack `pack_in_hand()`: under New Game's opening the sections hold a stand-in.
- The web page's own words while it loads are `WORDS` in `splash.py`, English and French, written into `web/shell.html`, which stays under 200 KB (`test_splash.py`).
- A wait longer than a door's fade shows `Loading.touch`; a world started over is built under `Loading.cover`.

## Looking at a screen and checking it

- See it: `godot/tools/shot.sh --lang fr --map town <step> --shot /tmp/x.png`. French first, then `large`, then a phone's shape (`--res 844x390`).
- Count it: the `overflow` step must report `overflow=0`, and `reading=` is empty when a card holds all it says.
- `test_fit` finds what leaves the canvas, `test_goods_page` and `test_codex_page` words on other words, `test_menus_keys` what each key does on each page, `test_map_screen` the map's names and choices.

## Sound

- **The game plays moments, not files**: `Sound.play("coin_gain")`. `assets/data/audio.json` gives the event its family (bus, voices, loudness) and its takes; one with no takes is silent. Outside `Sound`, only `features/near_sounds/` makes a player.
- A new moment is an event of its own, never another's that sounds right today. `tools/test_audio.py` fails on an event nobody asks for: one whose name is built by a format goes in its `chosen`.
- What a thing sounds like comes from what it is: `voices` (a foe's kind), `swings` and `blows` (a weapon), `casts`, `steps` (a tile), `gathers`, `near` (a piece heard where it stands). A new foe, weapon or tile gets its row.
- A place's bed, birds and music are `places` and `tracks`, chosen by `Sound.ambience_for` and `Sound.track_for`. A looping take is named in `places` or `near`, so that `Sound.loops()` readies it: decoded at its first play it costs the web a frame.
- Our own files come from `tools/synth.py`, each with a level in `levels`. A bought take is a row in `paid.json` (`paid_music.json` for a track), cut and levelled by `tools/sound_prep.py` or `tools/music_prep.py` into the private repo, never into this one.
- No take that may hold words: a crier, a song, a voice.
- A track has a retro and an orchestral recording, unless the manifest plays one in both. It is Ogg Vorbis: an MP3 taken up part-way costs 15 to 70 ms.
- The web starts without the bought sound and fetches it (`tools/audio_packs.gd`). Until it lands an event plays our own take or nothing, a track our own tune or its `fallback`'s.
- The web plays every sound but the music as a sample, past the buses' effects: a filter or a limiter is heard on the desktop only.
- On the web a long frame cuts the music. Before building a map where no door is, `await world.hushed_build()` and go on only if it answers true.
- You can't hear it. Measure with `ffmpeg -af ebur128=peak=true` against its family's `loudness` and `peak` (our mono files are heard 3 LU louder than they read), and say in the report that Tom should listen.
