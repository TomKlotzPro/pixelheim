# The story: its words, its people, its scenes and its two nights

Read before writing or changing a line, its French, a quest's words, a letter, a chapter, a scene, a villager or their day, or either night of the story.

A quest's row, the gates, the village's ages and the Post are in `world.md`, the boxes that say a line in `ui.md`.

## What the story is

- **The village is the hero.** It burned, the courier stayed, and each age it grows back is a beat. What counts is who comes home, never how strong the courier gets.
- Fifty years ago five climbed the mountain. Tam, Oskar and Liane died there, Morvax never came down, and Maren came home and lied about why. The courier carries the five letters she never sent.
- Fafnyr, the dragon, is old, grumpy and was lied to. He is freed, never slain, and ends as a neighbour. Morvax is a proud old man who misses home, never a dark lord.
- **Warm and a little funny, never childish, never grim.** The joke is in how somebody says a true thing.
- People say little: half their lines are under 95 letters, nine in ten under 120.

## What may not be said yet

- **Why the climb went wrong is Maren's to tell**, in chapter 6 (`maren_confession`). Before it a letter or an answer gives away one piece, never the whole.
- Nobody knows the dragon is gentle until his collar comes off (`bells_collar`). Until then the `traces` of `story.json` and Bram's cheese (`bram_wheel`) hint at it, and a trace never names him.
- No line sends the hero through a gate still shut, or to the old mountain's floors, which are gone (`test_story_truth`, `test_fifth_letter`).
- A line or a person of the days after the fire waits for `Prologue.DONE`.
- On the Night of Bells the street lamps go out with the fifth lantern. Nothing said before it speaks of them as out.
- "Is the story over?" is `Homecoming.chosen`. A chapter follows the ending, so "no step left" is another question.

## The voice

`test_voice` holds these, for quests, objectives and what the game itself says:

- British spelling: armour, honour, traveller. Ids and file names keep the spelling they have.
- A key never opens a clause: "Press {key:inventory} to open your pack".
- An objective starts with a capital, takes no full stop, and joins its parts with a colon.
- The game never shouts in capitals, but for XP, HP, STR and their like. A person may: Snikt does.
- Gold is spelt out, "40 gold". A quest's message opens on its tag, "Quest accepted: ".
- A villager's own last line never has four words in a row of the ask that comes after it.

By ear:

- What somebody does stands in brackets inside their line: "(She reads it twice.)".
- A dash is a hyphen between two spaces. An ellipsis is three dots in English, one « … » in French.
- The hero is "you", "courier" or their name, never he or she: nobody ever chose one.
- Everybody has one thing they come back to. Read all their lines in `npcs.json` before adding one, and never open two lines running on the same words (`test_npcs`).

## Who is who

| Where | People |
|---|---|
| Pixelheim | Elder Maren, Mayor Aldric, Innkeeper Sela, Merchant Odo, Smith Hilda, Alchemist Vex, Old Hessa (the shrine, where skills are forgotten), Bram (leans, loves cheese), Ana, Mira the Weaver, Old Tomas, Serra, Fenn, the children Pip and Nell |
| Saltmere | Old Wenna (Tam's sister), Harbourmaster Brin, Ola the Fisher, Rook (a smuggler), Marta the Chandler, Hob |
| Blackiron | Old Pell and his canary, Foreman Garrick, Dagny, Quartermaster Brann, Snikt (a goblin) |
| Greyhold | Sergeant Ulla, Brother Teo, Fenwick, Mabel the Sutler, Captain Hale (the Hollow Captain) |
| The Frostgate | Aske the Hermit (kept Liane's door), Gunnar, Linnea |
| The Reach, the Deepwood, the Mirefen | Odile the Goose-girl, Bertil the Woodcutter, Old Pike the Ferryman |
| Settlers | Iva the Healer, Loras the Bard, Wren the Stablemaster, Mirelle the Banker. The story brings home Wenna, Pell, Ulla, Teo and Aske |

## Where each kind of word lives

All but the last are in `assets/data/`.

| File | Words |
|---|---|
| `npcs.json` | what villagers say, and the village's gossip (`reactions`) |
| `progression.json` | quests, chapters, letters, both nights, the ending |
| `story.json` | scenes, dreams, Maren's stories, what is read on a wall, the dragon's `traces` |
| `combat.json` | the named foes, with what one says as it stands down |
| `companion.json` | Bram on the road |
| `post.json`, `wayside.json`, `town.json` | the Post, people met by the road, the ages and the wishes |
| `assets/maps/interactables.json` | signs, and what a chest tells of who left it (`said`) |

## Writing a line, in English and in French

1. Write the English in its data file, or as `Text.t("...")` in a script.
2. Run `python3 godot/tools/i18n.py`. A line's key is its English, so a line you change loses its French: to keep it, change the `msgid` in `godot/locale/fr.po` first.
3. It ends on what waits for its French: give it with `--fr < lines.txt`, each English line with its French under it. It sets the spaces and hyphens, and alone writes `messages.pot` and `en.po`.
4. `python3 godot/tools/said.py` names the flows and tests that still wait for the old words.
5. `J=3 godot/tools/gut.sh test_voice test_i18n test_line_rules test_npcs`.

- The house's French is in `release.md`. Pip and Nell say « tu » to the hero, everybody else « vous », and nobody both (`test_i18n`).
- One English line has one French, wherever it shows. If two places need two words, word the English differently.
- A name filled into a sentence goes through `Text.mid`: "in the Sea Cave", « dans la Grotte marine ».
- In data, a value with a capital or a space is a word. A new key that holds ids goes in `NOT_WORDS` (`scripts/state/text.gd`), a short word that looks like an id in `SHOWN` (`i18n.py`).
- A new data file goes in `DATA` in `i18n.py`, and its cache in `Text.forget()`, or it stays in the old language when the player changes it.

## What a villager says first

- One word comes before their own lines (`Interaction`), the first that holds: whose the piece in the hero's pack was (`knows`), a thing said once for good (`once`), the hero's latest deed, then the rain or the night (`skyLines`).
- A deed is `GameState.last_deed`, set where it happens. A villager answers with `deedLines`, `"kind:of"` before `"kind"`, and may name any field of it, `{beast}`. The town's folk without a line gossip from `reactions`.
- Their own lines are one set alone: with `linesWhen`, its first entry whose `when` holds, else `lines`. A `linesByTier` beside a `linesWhen` is never said.
- A `when` is a condition of `MainQuest.holds`, as a step's is, or a place grown to a step (`hub`).
- A trader's E opens the counter, so their word is what stands in the bubble there. `test_faces` refuses one too long for it, in both languages.
- After the ending nearly everybody has a `once`. A flow that reads another line there adds `said:<id>` to `--seen`.

## A villager, and their day

1. A row in `npcs.json`: `id`, `name`, `mapId`, `x`, `y`, `sprite`, `wander`, `lines`. A `when` brings them only once it holds, as an answer can.
2. Their figure, by the name in `sprite`: `tools/hand/folk_looks.py`, drawn by `tools/hand/folk.py` (`hand.md`).
3. Their face: `tools/portraits/`, whose README says how. `test_faces` refuses a speaker without one, and two people alike on one map.

- `evening` is where somebody goes after dark, and what they say there. Ask `Evenings.at` where they are, never their row: the arrow, the map and the Post's leads do.
- Whoever the story or a letter waits for stays up (`Evenings.waited_on`), so nobody it needs is ever missing (`test_village_remembers`).
- Somebody the story brings home is a row in `recruits` with a `comesHome` (`Holdings.come_home`).
- Stand somebody on their cell before they enter the tree. Moved after it while a screen holds the world, their body stays at the map's corner.

## A quest's words

- The talk that gives one is `ask` in place of all they would say, or else their own lines, then `accepted`: the asking, not the thanks. The talk that takes it back is `completed` alone.
- **No two errands are the same outing.** Read who already sends the hero there. Give something to do rather than one more count: a find where the place is the puzzle, a wagon to walk, a question at the end.
- A giver offers their quests in the file's order, one at a time: an `opensAfter` not met yet holds back all that come after.
- A find kept for a quest is a chest with `quest`: it lies out once the quest is taken, and its `said` is the place for a twist. In a wood it says `clearing`, or a tree hides it.
- An answer (`choice`) leaves something in the world to come upon: a `mark`, a `bench`, a villager with a `when` (`test_choices`). A mark is drawn as its map is, so it shows at the next visit.
- A new quest goes in `STAGES` of `test_pacing`, which takes a hero through them all: about level 4 at Saltmere, 12 at the mountain's gate, 14 on the Night of Bells, 19 out of the Vault.
- A new way to spend goods asks `ask_before_dip` first, so nobody spends unwarned what the chapter still needs.

## A letter, a chapter

- Chapters 2 to 5 take a letter out and bring a keepsake home: Wenna and Tam's ladle, Pell and the black ingot, Captain Hale and Oskar's shield, Aske and Liane's lantern. The fifth letter is Morvax's.
- A letter is a `deliverTo` quest with its `addressed`, `letter` and `answer`. What the burnt farms kept is `deliverTo` too, so ask `Letters.is_letter`.
- An answer may wait where it was written (`reading`): shut until the letter is handed over, then read once, for a step that waits on it as `seen`.
- A chapter has a `title`, a `line`, a `place` for its postmark, and a plate (`tools/plates/`). The `line` is the courier's own note for the road: 10 to 59 letters in both languages, giving nothing away (`test_satchel`).
- A step has its `text`, the objective, and its `hint`, which the mayor and Maren say. One that names Maren needs an `elderHint` in her own words, or she says nothing.

## A scene

- A scene is a list of steps in `story.json`, each a kind of `Cutscene.KINDS`. `world.stage.play_story(id)` plays it, once a hero.
- It plays on the game's own maps: a `world` stage with its `map` and its `hour`. Only the opening is painted.
- **It is cut to its music.** `t` is the second of the theme a step runs at, `on` the phrase it lands on, measured in `paid_music.json`. A cut moves with its phrase (`test_story_scores`, `test_opening_score`).
- A new kind of step reads its movement off the scene's clock, so a slow frame never parts it from the music.
- A line stays for its `hold`, or until it is typed and read if that takes longer. A French line too long pushes what follows off its phrase.
- **Everyone on stage does something true**: a walk, a `give`, a look. The world's hero only stands, so an actor with `hero` acts in their place, and a named actor's next step is its next gesture. A cut in the same place is another `stage`: nothing is drawn again (but with `anew`), and its actors are stated again.
- With Reduce motion the camera stays where the stage put it and a `path` where it starts: both must be a picture already.
- E goes to the next line and Esc to the end, so what must happen after a scene is in `on_done`, never in a step.
- The opening's paintings are a script each in `tools/opening/`: `preview.py` shows one at a given second, `pack.py` makes them ready, 400 KB in all.

## The Night of Ash

Its rules are `Prologue`, its words `prologue` in `progression.json`.

- It is the tutorial: one thing learnt a beat, and doing it ends the beat. Keep it short: two fires teach what three do.
- Only the survivors are about, those with a `prologue` in `npcs.json`. Each plays their scene on their own step, else says `before` or `after`, which never names a place.
- No quest is offered, and every guide points where `Prologue.goal` says. A gate says `gate_line()`, a door or a board `later_line()`.
- A thing a beat waits for goes in `Prologue.keeps`: sold or dropped, the night would never end.

## The Night of Bells

Its rules are `Bells`, its words `bells` in `progression.json`, and `Night` plays it on the village's map.

- It begins when the hero is in the village with chapter 7 next. Its beats are that chapter's steps: the lanterns, the embers and the roofs, the hold until dawn.
- Each of its `jobs` is done only if its villager lives there by then. The night can be won with nobody home (`test_bells`).
- Until dawn every way out is barred, and nothing is asked or handed in. A fall or a load takes up the beat again.

## After the ending

- Morvax asks one question by the fountain. The answer, `ending_home` or `ending_stay`, is the story's last word, and `Homecoming.place` says where he stands from then on.
- The last chapter, the first lamp (`features/first_lamp/`), opens on that answer. What the hero did in the Vault before still counts.

## Bram beside the hero

- He offers to come for chapter 3 alone, and walks beside the hero only outside Pixelheim (`Company`, `companion.json`). At home he is at his wall, where a quest or a letter finds him.
- His lines are tried in order against `CompanionTalk.now()`, each said once a hero, never in a fight. One cut short is said again.

## A foe that stands down

- `yieldsAt` is the share of its health at which it does, and `yields` its `lines`, then the `card` and the `line` under it. No blow takes it further.
- `Foes.stood_down` pays it as a fall: the keepsake, the bounty, the family who comes home. Until then `Foes.yielding` keeps the way out shut.
- Nobody says it was killed. Without its own `hunt:<id>` in `reactions` (`settled:<id>` if it leaves a `seen`), the village will.

## Seeing it

A harness run plays none of this unless asked (`verify.md` has the rest):

| To see | Pass |
|---|---|
| a scene, or its credits | `--story <id>`, `credits` |
| the Night of Ash, its dawn | `--prologue <n>`, `--dawn-beat <n>` |
| the Night of Bells | `--bells <n>` |
| Morvax's question, the ending | `choice`, `ending` |
| the first lamp | `--firstlamp far`, `carried` or `home` |
| Bram on the road | `--companion with` |
| what somebody says | `--talk-to <id>`, after `--deed`, `--chose`, `--delivered` or `--taken` |
| the dragon's traces | `remembers` |
