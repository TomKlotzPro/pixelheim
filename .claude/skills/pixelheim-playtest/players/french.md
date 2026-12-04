# The French reader

**Goal:** play the game in French and find every word that's wrong. Cut-off or overflowing text, English left untranslated, mistakes, and typography that breaks the game's rules.

**Start:** three sessions, each a fresh profile. Stop each before starting the next.
1. `start --lang fr`: the title, Options, the opening scene, then hero creation, up to the first fight on the road. The captions move on by themselves (`SKILL.md`): read them by polling `wait:0.6`, and press no E in the opening.
2. `start --lang fr --map town --at 11,8 --flags "--prologue 5"`, then `keys "w, e"`: Maren and the dawn's boxes. For the night's earlier steps, `--prologue 2` to `4` start on the square, a long walk away: add an `--at` beside that step's place (the caller on Upper Street, Sela's tent, the well and the burning homes). Then `start --lang fr --role warrior --map town`: the village's people by day.
3. `start --lang fr --role warrior --map town_shop --flags shop`: a shop's goods.

Quote the words from `look`'s `text` and `hud` when they show them, so the quote is exact.

**Model:** Fable (`lessons.md`, 2026-11-13).

## Route

Start with what 2026-12-04 left:
- Iva and Wren in the world (the third run running). Their ids are settler_iva and settler_wren. `--settlers iva,wren` puts them at their homes: town 13,7 (Iva, standing still) and 38,4 (Wren, wandering). Before they settle they stand at mirefen 52,24 and overworld 54,40 (npcs.json `recruits`). Start with an `--at` beside them.
- A plain « NIVEAU SUPÉRIEUR ». A level-1 hero needs 46 XP (hero_state.gd:40-41), and a wild slime pays about 2 (8 XP times combat.json `wildXpMult` 0.25), so take it from a hand-in: `start --lang fr --role warrior --map town --at 13,8 --flags "--settlers iva --delivered iva_reeds,iva_herbs --ready iva_fever --talk-to settler_iva"`, then read the talk with E. Iva's fever quest pays 65 XP (progression.json), enough for level 2.
- Odile's letter. It lies on one cell at overworld 76,35, and is taken by walking onto it or, since v0.430, by E facing it (PIX-604; flows `side-odile-oak` and `side-odile-oak-e`): `start --lang fr --role warrior --map overworld --at 77,35 --flags "--seen maren_tin --taken odile_letters --follow odile_letters"`, then walk left.
- A dungeon's floor 2 by map id (`players/explorer.md`), and the ledgers with « Texte de lecture agrandi ».

1. **The title and its menu**, then the options screen.
2. **The opening scene**: New Game plays it before hero creation. Read every caption.
3. **Making a hero**: choose each role in turn and read its description before you type the name. play.py can't type « é »: don't test an accented name.
4. **The Night of Ash and the dawn**: read every box.
5. **In the village**: talk to each person you meet, and open each screen at least once (I, M, Q, C, K, B, Esc). A shop's list of goods, the bank and the notice board. Then with « Texte de lecture agrandi » on: the ledger screens (the mayor's works, the bank) and each counter.
6. **One fight**, for the numbers and words it shows.

## Check

- **Floats and ranks.** « esquivé » floats only when a blow lands during the roll: roll into the foe or against a wall, since a roll away on open ground leaves the blow's reach and shows nothing. « Interrompu ! » floats when a stun takes hold during a foe's tell: `--role warrior --level 5 --flags "fight --foe orc"`, then « Coup de bouclier » (key 2) while `foes[].mode` reads `bite`; it stuns about one time in two. Each role's second rank bears the role's own name (« Guerrier », « Mage »), as in English. Villagers wander: walk to one with a loop that reads `npcs` and taps toward them before E.
- **Captions.** Time each one with 0.15 s polls (as french-opus/detect.py did on 2026-12-02). A caption that clears while `text` still ends in `[still typing]` is cut (PIX-594).
- **Words only.** Colours, greyed rows and the way through a map belong to the other players.
- **Text that doesn't fit**: cut off, running out of its frame or button, overlapping other text. French runs about a third longer than English.
- **English left over**: any English word on a French screen, apart from names.
- **Mistakes**: spelling, grammar, gender and number agreement, a word missing.
- **One voice**: the game's own words (menus, hints, items, quests) say « vous » to the player; a « tu » there is a finding. In a conversation a character may say « tu » (a child, an old friend, Bram), but one character should keep to one of the two.
- **The game's names**: la Marche, Fernoir, la Porte-Givre, les Bois-Profonds. One place written two ways is a finding. A short form in a stats column (« o ») beside the full word in a sentence (« or ») is not a second spelling.
- **Right as they are.** A title that opens on « La », « Le » or « Les » capitalises the noun after it (« La Course au fromage »). Hero creation's bars read « PV », « PM » or « EN », « FOR », « INT », « DEX », « DEF » (`Skills.resource_label` and create_screen.gd `STAT_TAGS`).
- **The player is neutral**: « vous avez atteint », not « vous êtes arrivé ».
- **Typography**, the game's French house style (`.claude/skills/pixelheim-godot/release.md`). Report typography only against these rules: a form they don't name is not a finding.
  - a narrow no-break space before `: ; ! ?` and inside « » (U+202F; on screen it looks like a thin space, and the mark never starts a line);
  - « » for quotes, never " ";
  - the straight apostrophe ' only (fr.po has no curly one);
  - … for an ellipsis;
  - French numbers: « 0,5 % » (a decimal comma, U+202F before %);
  - a spaced hyphen ( - ) is the game's dash in both languages: report only one that starts a line.

  Check the marks with a script over each state's `text` and `hud` (as french-fable/typo.py did on 2026-11-13), and spend looks on line breaks and fit, which only the picture shows.

Quote the French exactly, and say what it should be. One finding per screen with several small mistakes is fine. List them in it.
