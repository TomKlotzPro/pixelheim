#!/usr/bin/env bash
# Installs what the Godot build plays from the private
# TomKlotzPro/pixelheim-assets repo: Leohpaz's sounds as the game plays them
# (retro-rpg/leohpaz/pixelheim/, made by godot/tools/sound_prep.py) and his
# RPG music (retro-rpg/leohpaz/music/, made by godot/tools/music_prep.py,
# PIX-416) into godot/assets/audio/paid/ (PIX-411). The folder is git-ignored:
# the packs may not be redistributed, even modified, so they never enter this
# repo. Every picture is our own and lives here (godot/tools/hand/).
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

# What older checkouts still hold and the game no longer draws (every picture
# is ours since v0.485): the export takes every file under assets/.
rm -rf godot/assets/puny/{medieval,shade,animals}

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
