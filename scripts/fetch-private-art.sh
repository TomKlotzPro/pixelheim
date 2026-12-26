#!/usr/bin/env bash
# Installs the paid art the Godot build draws from the private
# TomKlotzPro/pixelheim-assets repo (retro-rpg/shade/): the Medieval Age atlas
# some icons are cut from into godot/assets/puny/medieval/ (PIX-133), every
# icon godot/assets/puny/icons.json names into godot/assets/puny/shade/
# (PIX-138), and Leohpaz's sounds as the game
# plays them (retro-rpg/leohpaz/pixelheim/, made by godot/tools/sound_prep.py)
# and his RPG music (retro-rpg/leohpaz/music/, made by
# godot/tools/music_prep.py, PIX-416) into godot/assets/audio/paid/ (PIX-411).
# All three folders are git-ignored: the packs may not be redistributed, even
# modified, so they never enter this repo.
#
#   scripts/fetch-private-art.sh            clones the repo (your GitHub login)
#   scripts/fetch-private-art.sh <checkout> uses a checkout already made (CI)
#
# The game requires them (PIX-558): without them it stops at boot and names
# this script (godot/scripts/paid_art.gd). godot/tools/paid_art.sh links
# them into an agent's worktree from the main checkout.
set -euo pipefail

cd "$(dirname "$0")/.."
if [ $# -ge 1 ]; then
  src="$1"
else
  src="$(mktemp -d)"
  trap 'rm -rf "$src"' EXIT
  git clone --quiet --depth 1 https://github.com/TomKlotzPro/pixelheim-assets.git "$src"
fi
shade="$src/retro-rpg/shade"

mkdir -p godot/assets/puny/medieval
cp "$shade/puny-world-medieval/punyworld-atlas.png" godot/assets/puny/medieval/
echo "Installed godot/assets/puny/medieval/punyworld-atlas.png"

# What older checkouts still hold and the game no longer draws (every figure
# is ours since v0.483): the export takes every file under assets/.
rm -rf godot/assets/puny/medieval/characters godot/assets/puny/animals

# The paid icons icons.json maps (not "free/...", "medieval@..." or "drawn@..."), one file
# per line, sheets once however many cells they give.
count=0
while IFS= read -r file; do
  mkdir -p "godot/assets/puny/shade/$(dirname "$file")"
  cp "$shade/$file" "godot/assets/puny/shade/$file"
  count=$((count + 1))
done < <(python3 - godot/assets/puny/icons.json <<'PY'
import json, sys
doc = json.load(open(sys.argv[1]))
seen = []
for group in ("items", "ailments", "effects", "hoard", "screens", "stats"):
    for src in doc.get(group, {}).values():
        if src.startswith(("free/", "medieval@", "drawn@")):
            continue
        path = src.split("@")[0]
        if path not in seen:
            seen.append(path)
# Skills are "<theme>/<n>" in the Puny Skills pack, or a file of another pack
# (ItemIcons.skill_file).
for code in doc["skills"].values():
    path = code.split("@")[0]
    if ".png" not in path:
        theme, n = code.split("/")
        prefix = "Buff" if theme == "Buffs&Debuffs" else theme
        path = "puny-skills/Icons/Transparent Background/%s/%s-Icon-%03d.png" % (theme, prefix, int(n))
    if path not in seen:
        seen.append(path)
print("\n".join(seen))
PY
)
echo "Installed $count icons into godot/assets/puny/shade/"

# Leohpaz's sounds, prepared (PIX-411): each event's takes and the list the
# game reads them by (godot/assets/audio/paid.json names where each is from).
sounds="$src/retro-rpg/leohpaz/pixelheim"
rm -rf godot/assets/audio/paid
mkdir -p godot/assets/audio/paid
cp "$sounds"/*.wav "$sounds"/takes.json godot/assets/audio/paid/
echo "Installed $(ls "$sounds"/*.wav | wc -l | tr -d ' ') sound takes into godot/assets/audio/paid/"

# Leohpaz's RPG music, prepared (PIX-416): each track's and story theme's
# music and the list the game reads them by (godot/assets/audio/paid_music.json
# names where each is from), beside the sounds. A checkout from before it has none.
music="$src/retro-rpg/leohpaz/music"
if [ -d "$music" ]; then
  cp "$music"/*.ogg "$music"/music.json godot/assets/audio/paid/
  echo "Installed $(ls "$music"/*.ogg | wc -l | tr -d ' ') music tracks into godot/assets/audio/paid/"
fi
