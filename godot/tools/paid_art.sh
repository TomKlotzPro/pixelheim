#!/usr/bin/env bash
# The paid packs, here and never in git (PIX-558). The game requires
# Leohpaz's sounds and music, and the repository is public, so they live
# git-ignored in the folder below, installed by scripts/fetch-private-art.sh;
# older checkouts still hold the picture packs the game no longer draws (the
# four under assets/puny), never in git either.
# check.sh and flows.sh run this first:
#
# - it fails when anything under a paid folder is staged or tracked, when a
#   paid folder isn't ignored, or when a staged or tracked file anywhere is
#   a copy of a paid one (the same bytes under another name);
# - in a worktree without the packs, it links each missing folder to the main
#   checkout's (the first worktree), so a local check sees what CI sees; in
#   the main checkout it runs scripts/fetch-private-art.sh.
#
#   godot/tools/paid_art.sh            # both
#   godot/tools/paid_art.sh --check    # the git check only (links nothing)
#
# It prints "linked" lines when it brought art in: the caller imports then.
set -euo pipefail

cd "$(dirname "$0")/../.."

NEEDED=(godot/assets/audio/paid)
PAID=("${NEEDED[@]}" godot/assets/puny/{medieval,shade,gegx,animals})

failed=0
tracked=$(git ls-files -- "${PAID[@]}")
if [[ -n $tracked ]]; then
	echo "paid art is staged or tracked (git rm --cached it; it lives only in pixelheim-assets):" >&2
	echo "$tracked" | sed 's/^/  /' >&2
	failed=1
fi
for path in "${PAID[@]}"; do
	# A folder with tracked files never reads as ignored: the line above said why.
	if ! grep -q "^$path/" <<<"$tracked" && ! git check-ignore -q "$path"; then
		echo "$path isn't git-ignored: godot/.gitignore must name it" >&2
		failed=1
	fi
done
# A paid file's bytes under another name: its blob is in the index.
here=()
for path in "${PAID[@]}"; do
	[[ -e $path ]] && here+=("$path")
done
if [[ ${#here[@]} -gt 0 ]]; then
	copies=$(find -L "${here[@]}" -type f ! -name '*.import' | git hash-object --stdin-paths | sort -u |
		join -o 2.2 - <(git ls-files -s | awk '{ path = $0; sub(/^[^\t]*\t/, "", path); print $2, path }' | sort) || true)
	if [[ -n $copies ]]; then
		echo "a staged or tracked file is a copy of paid art:" >&2
		echo "$copies" | sed 's/^/  /' >&2
		failed=1
	fi
fi
[[ $failed == 1 ]] && exit 1
[[ ${1:-} == --check ]] && exit 0

main=$(git worktree list --porcelain | sed -n '1s/^worktree //p')
for path in "${NEEDED[@]}"; do
	[[ -e $path ]] && continue
	if [[ $main != "$PWD" && -e $main/$path ]]; then
		# A copy, not a link (PIX-558 review): a worktree's import rewrote the
		# main checkout's .import files through a link, and parallel agents
		# raced on them. cp -c clones on APFS, so it costs nothing.
		mkdir -p "$(dirname "$path")"
		cp -cR "$main/$path" "$path" 2>/dev/null || cp -R "$main/$path" "$path"
		echo "copied $path from $main"
	elif [[ $main == "$PWD" ]]; then
		echo "no $path: running scripts/fetch-private-art.sh" >&2
		bash scripts/fetch-private-art.sh
		echo "fetched $path"
	else
		echo "no $path here or in $main: run scripts/fetch-private-art.sh there (the game needs the paid packs)" >&2
		exit 1
	fi
done
