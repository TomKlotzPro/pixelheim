# The French reader

**Goal:** play the game in French and find every word that's wrong. Cut-off or overflowing text, English left untranslated, mistakes, and typography that breaks the game's rules.

**Start:** three sessions, each a fresh profile. Stop each before starting the next.
1. `start --lang fr`: the title, Options, the opening scene, then hero creation, up to the first fight on the road. The captions move on by themselves (`SKILL.md`): read them by polling `wait:0.6`, and press no E in the opening. The title keeps the row last chosen, so after Esc from Options press W to New Game before E.
2. `start --lang fr --map town --at 11,8 --flags "--prologue 5"`, then `keys "w, e"`: Maren and the dawn's boxes. For the night's earlier steps: the night runs 1, 2, 6, 3, 4, 7, 8, 9, 5 (prologue.gd:25), and `--prologue N` alone starts on the square, a long walk away, so add the `--at` the flows use (flows `ash-*`): 2 the gate, on the road: `--prologue 2 --map overworld --at 48,34` (on the town map the gate step passes at once and the hounds' line shows: world_stage.gd:146-148, questing.gd:615-617); 6 the hounds at 40,8; 3 Bram under the beam at 62,11 (the caller on Upper Street); 4 Sela (`--talk-to innkeeper`, flow cap-kept); 7 the cap; 8 the well from 34,32 with `d, e`, and a fire from 21,24 with `s, e`; 9 the embers at 38,23; 5 Maren at 11,8. Then `start --lang fr --role warrior --map town`: the village's people by day.
3. `start --lang fr --role warrior --map town_shop --flags shop`: a shop's goods.

Quote the words from `look`'s `text` and `hud` when they show them, so the quote is exact. A word fault read in `text` or `hud` with no look is still sent, with its state: triage takes its picture.

**Model:** Fable (`lessons.md`, 2026-11-13).

## Route

Start with what 2026-12-22 left:
1. **A legend's trophy on the shelf** (the third run): `players/menus.md`'s preset, the cottage after `topple`, with `--lang fr`. A legend's trophy comes from `topple` at its camp, never from `--legend`.
2. **Nell**: `--lang fr --role warrior --map town --at 46,32 --flags "--town-tier 2 --talk-to kid_nell"` (her home is town 46,31, from the Village: npcs.json `minTownTier` 2).
3. **What's new in full** (« Quoi de neuf », under « Options » on the title): `text` cuts at 2000 characters, so turn it a page at a time with D (changelog_screen.gd:6-7) and read each page.
4. **The quake's must-hear talk**: `players/fighter.md`'s preset, with `--lang fr`.

The 2026-12-22 run reached at last the Night of Ash in real play to its end, What's new below v0.441, the bank, Odile's question and the inn's dream. The turncoat bowman's Bestiary line is off the route after three runs: no preset fields a bowman among blades, and a pack of bowmen alone never rallies. The main session reads it in fr.po (11028-11029) instead.

Maren's tin talk comes before her other lines: add `--seen maren_tin` for any of them.

1. **The title and its menu**, then the options screen.
2. **The opening scene**: New Game plays it before hero creation. Read every caption.
3. **Making a hero**: choose each role in turn and read its description before you type the name. play.py can't type « é »: don't test an accented name.
4. **The Night of Ash and the dawn**: read every box.
5. **In the village**: talk to each person you meet, and open each screen at least once (I, M, Q, C, K, B, Esc). A shop's list of goods, the bank and the notice board. Then with « Texte de lecture agrandi » on: the ledger screens (the mayor's works, the bank) and each counter.
6. **One fight**, for the numbers and words it shows.

## Check

- **Floats and ranks.** « esquivé » floats only when a blow lands during the roll: roll into the foe or against a wall, since a roll away on open ground leaves the blow's reach and shows nothing. « Interrompu ! » floats when a stun takes hold during a foe's tell: `--role warrior --level 5 --flags "fight --foe orc"`, then « Coup de bouclier » (key 2) while `foes[].mode` reads `bite`; it stuns about one time in two. Each role's second rank bears the role's own name (« Guerrier », « Mage »), as in English. Villagers wander: walk to one with a loop that reads `npcs` and taps toward them before E.
- **Captions.** Time each one with 0.15 s polls (as french-opus/detect.py did on 2026-12-02). A caption that clears while `text` still ends in `[still typing]` is cut (PIX-594).
- **Words only.** Colours, greyed rows and the way through a map belong to the other players. Whether a line is true in play (a trick, a number) is the fighter's, unless a look shows it false.
- **Presets with gaps.** `--deed legend:<id>` and `--deed grudge` leave {name} unfilled (deed_talk/feature.gd:21-24): judge the voice, not the gap.
- **Text that doesn't fit**: cut off, running out of its frame or button, overlapping other text. French runs about a third longer than English.
- **English left over**: any English word on a French screen, apart from names.
- **Mistakes**: spelling, grammar, gender and number agreement, a word missing.
- **One voice**: the game's own words (menus, hints, items, quests) say « vous » to the player; a « tu » there is a finding. In a conversation the children (Pip, Nell) say « tu » and everyone else « vous » (release.md:7, PIX-655); one character keeping to both is a finding.
- **The game's names**: la Marche, Fernoir, la Porte-Givre, les Bois-Profonds. One place written two ways is a finding. A short form in a stats column (« o ») beside the full word in a sentence (« or ») is not a second spelling. An idiom (« en vitrine ») is not a second name for a place.
- **Right as they are.** A quest's or a chapter's title that opens on « La », « Le » or « Les » capitalises the noun after it (« La Course au fromage »). A place's case is Tom's call (fr.po has « La Galerie ouest » and « La crypte de la garnison »), and a finding only when one place is written two ways. Hero creation's bars read « PV », « PM » or « EN », « FOR », « INT », « DEX », « DEF » (`Skills.resource_label` and create_screen.gd `STAT_TAGS`).
- **The player is neutral** (no être plus a participle agreeing with « vous », release.md:7): « vous avez atteint », not « vous êtes arrivé ». A role's card describes the class, not the player.
- **Typography**, the game's French house style (`.claude/skills/pixelheim-godot/release.md`). Report typography only against these rules: a form they don't name is not a finding (two colons in one sentence, a capital after a colon, a missing full stop at a line's end).
  - a narrow no-break space before `: ; ! ?` and inside « » (U+202F; on screen it looks like a thin space, and the mark never starts a line);
  - « » for quotes, never " ";
  - the straight apostrophe ' only (fr.po has no curly one);
  - … for an ellipsis;
  - French numbers: « 0,5 % » (a decimal comma, U+202F before %);
  - a spaced hyphen ( - ) is the game's dash in both languages: report only one that starts a line.

  Check the marks with a script over each state's `text` and `hud` (as french-fable/typo.py did on 2026-11-13), and spend looks on line breaks and fit, which only the picture shows.

Quote the French exactly, and say what it should be. One finding per screen with several small mistakes is fine. List them in it.
