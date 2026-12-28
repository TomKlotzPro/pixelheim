# State and saves

Read before adding anything a hero keeps, or touching `GameState`, `SaveCodec`, `SaveSlots` or the Saves screen.

## What is kept, and where

- `GameState` holds it in six sections, each a class in `scripts/state/*_state.gd`: `hero`, `pack`, `settlement`, `progression`, `world`, `post`.
- Its modules change them (`trade`, `holdings`, `household`, `questing`, `spoils`, `upkeep`, `training`, `posting`) and keep the rules between fields. Call one, or give it a method.
- A method that changes a section ends on `mark_dirty()`, or on `save_now()` for a moment worth keeping at once. With neither, quitting loses the change.
- A module reaches the state through its `owner`, never through the autoload: tests build states of their own.
- Before saving a thing, work it out from what is saved. The day comes from `world.steps`, and from the day come the herbs grown back, the land healed round a lamp, the week's market.
- Sound, language, keys and the like are the device's: `GameSettings`, in `user://settings.cfg`, never in a save or a code.

## Adding a field

1. Put it in its section's class: read in `from_dict` with a default, written in `write_into` only once it holds something.
2. Give it its place in both `SaveCodec.to_file` and `SaveCodec.from_file`. The file has its own sections and names, so a field left out is lost without a word. Only `post` and the house's record pass whole.
3. Give its type in `SaveCodec.SHAPE`. Without it, a file holding another type stops a load half-way instead of reading as damaged.
4. Set it on the hero of `test_every_field_a_hero_can_have_finds_its_place_and_comes_back`. Nothing else notices a field that `to_file` forgot.
5. An empty default that suits every hero needs no more. Otherwise see the next part.

## An older save always loads

Strangers play since the alpha, so no update may take their hero: a file or a code written by v0.496 or later loads in every later version.

- `test/fixtures/alpha` holds real heroes' saves, from the first night to after the story. Never write them again; add some with each release that adds to the save.
- `test_save_codec` loads each, saves it, and looks up every item, skill, quest, letter and map it names. To take one of these out of the game, first say in `from_file` what it becomes.
- A field renamed, moved or given a new meaning is read under both forms in `from_file`. `SaveCodec.VERSION` stays 5: raising it shuts every older save out.
- A new step in the story asks what a hero past it needs: nobody may wait on a scene they can no longer have.
- On the web a hero lives in the browser, under the page's address: moving the page loses everyone who has not copied their code.

Read JSON with `SaveCodec.parse_json`, since Godot's own turns every integer into a float. Write it with `SaveCodec.serialize`, since Godot's own sorts the keys.

## When the game saves

- By itself: three seconds after a change, on entering a map, when the last screen closes on a change, and when the window closes, loses focus or its tab is hidden. There is no save button.
- `save_now()` is a moment the player should see, the quill by the clock. `save_now(GameState.QUIET)` shows nothing, `GameState.SLEPT` is for a night's sleep.
- Say "saved" only on the signal `saved`. A write that fails (a full disk) emits none, stays dirty, tries again, and tells the player once.
- At the title the hero in hand may be a stand-in (`standing_in`), never written.
- New Game's opening plays in a village that takes the hero's place in the sections (`staged()`). Whatever shows the hero's level, health or gold reads `hero_in_hand()` and `pack_in_hand()`.

## Slots, and files that can't be read

- A slot is one JSON file, `user://saves/slot_<n>.save`, written through `SaveSlots.write` alone. It reads the new file back before it replaces the old one, which it keeps as a backup.
- Ask `SaveSlots.look(slot)["kind"]`, never whether a summary is empty. Of `empty`, `hero`, `damaged`, `newer` and `older`, only `empty` is free to take.
- An erased hero is kept aside until another takes the slot, so the Saves screen can bring them back. `SaveSlots.room()` gives that slot last, and whoever writes there (New Game, Duplicate, Paste) asks first.
- The hero in hand deleted, the title takes up the one saved last (`GameState.take_up()`), so there is a Continue while anyone is left; a slot this version can't read keeps the bookmark.
- New heroes start from the title's New Game alone, in a free slot. The Saves screen makes none.
- A code to copy starts with `PXH2.`. `SaveCodec.pasted(text)` reads it, or says why it can't.
- Never change `config/custom_user_dir_name` in `project.godot`: every player would lose their heroes.
- On the web one tab plays at a time (`alone()` in `web/shell.html`). Two would write their old copies over each other.
- Changing slot reloads the scene, not the autoload nor any static. What belonged to the last hero is cleared in `GameState.apply`.

## Where a save wakes

- On a dungeon's floor: at the top of that floor (`Depths.waking`).
- Where the map has since changed: on the nearest open ground a walk from the map's spawn can reach (`Ways.standing`), so a map may be redrawn freely.
- With no health left, from a quit in the second of a fall: as the fall would have woken them (`Upkeep.waking`).
- During the Night of Bells: in the beat they had reached, the lanterns they lit still burning.

## Testing a save

- In a unit test, `SaveCodec.reread(state)` is a save and a load without a disk.
- A harness run never writes. `--load res://test/fixtures/<file>` plays a save as its slot would, and takes a `PXH2.` code too.
- `--slots res://test/fixtures/<folder>` reads a folder of slots: heroes (`slots`), room for one more (`slots_room`), or files gone wrong (`slots_unread`, `slots_backup`, `slots_older`). With `launch` the first one boots as a real launch would.
- `--map` starts at that map's spawn, not where the save stood.
