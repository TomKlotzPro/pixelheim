# Releases: cutting one, and French that passes

Read to cut a release, which only the main session does, or before writing any French.

## Cutting a release

1. **Gather three to five finished branches** in a worktree of their own: one version, one pull request, one round of checks. A branch that isn't ready is left out, never waited for.
2. **After each merge, look for what git left behind**: `git diff --check origin/main...HEAD` names a conflict marker. Where two branches meet in `fr.po` or the README's features, keep both sides, then run `i18n.py`.
3. Run `gut.sh` on `test_everything_loads` and on the branches' own test files. A tree CI has already passed needs nothing more here.
4. Write the spec, outside the repo:

```json
{"version": "0.204.0",
 "codename": ["Open Country", "Rase campagne"],
 "notes": [["The roads run out through the ridge", "Les routes sortent par la crête"]],
 "extra": {"A string left without its French": "Sa traduction"}}
```

5. `python3 godot/tools/release.py <spec.json>`, from that worktree. It writes the changelog, the README's version and the French. A refused spec changes nothing: mend it and run again.
6. Commit as `release: vX.Y.Z Codename - what is in it; EN and FR`. The pull request says what each piece is, and what you changed on top.
7. **Once merged, watch `deploy.yml`.** The unit tests run once more before the site changes. Red, and players keep the old version.
8. `release.py --linear` prints the section for the « Changelog » document in Linear.

- The version is the next patch, minor or major. It stays under 1.0, which has to be earned.
- **A note says what a player sees**, in the game's own voice. One about the workings starts with `Behind the scenes: `, and What's new leaves it out.
- The newest entry of `changelog.json` is the game's version: the title reads it.

## French that passes

- **« vous » to the player, everywhere.** The children, Pip and Nell, say « tu » to the hero, everyone else « vous ». `test_i18n` refuses a villager who says both.
- **The player has no gender.** No « être » with a participle that would agree: « vous avez atteint le col », never « vous êtes arrivé ».
- **A narrow no-break space (U+202F)** goes before `: ; ! ? %` and inside « ». `release.py` sets it in a spec. In `fr.po` you do: `--check` refuses a plain space, but sees a missing one only before a `%`.
- **Marks**: straight apostrophes, « 0,5 % », and « … » as one glyph. One that opens a sentence holds to its first word: « …Quarante ans ».
- **People**: « le Roi Creux » and « le Capitaine Creux » take both capitals, « un garde creux » none. Brann is « l'intendant ».
- **A name filled in inside a sentence goes through `Text.mid`**, or its article keeps its capital: « allez voir Le vieux Tomas ».
- **Places are called what the French game calls them.** Look one up before you write it: `grep -A1 'msgid "The Mirefen"' godot/locale/fr.po`.

| English | French |
|---|---|
| Blackiron | Fernoir |
| the Mirefen | les Marais de Fange |
| the Deepwood | les Bois-Profonds |
| the Ashenreach | la Marche des Cendres |
| the Frostgate | la Porte-Givre |
| the Kings' Deep | les Profondeurs des rois |
| Greyhold, Saltmere | the same |

The English is British: armour, honour, a traveller (`test_voice`). Ids, keys and file names keep the spelling they have.
