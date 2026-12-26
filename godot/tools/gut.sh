#!/usr/bin/env bash
# The unit tests (GUT) side by side: the files a dozen at a time, in the order
# of their names, each dozen in a Godot of its own with a user:// of its own.
# The dozens are the same on every machine, so a test that leans on one before
# it fails the same way everywhere; nightly, `Tests alone` runs each by itself
# and all of them in one Godot.
#
#   godot/tools/gut.sh                                every test file
#   godot/tools/gut.sh test_economy test_map_screen   those
#   J=2 godot/tools/gut.sh                            two Godots at a time
#   AT_ONCE=1 godot/tools/gut.sh                      a Godot for each file
#
# Prints each failed test with why, then the totals. Exits 1 on a failure, on a
# script that didn't load (GUT skips it and still exits 0) and on a Godot that
# stopped before its totals. Each dozen's own words: godot/flows/gut/<n>.txt.
set -uo pipefail
cd "$(dirname "$0")/.."

export OUT="$PWD/flows/gut"
cores=$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 4)
J=${J:-$((cores > 8 ? cores / 2 : cores))}

names=()
if [[ $# -gt 0 ]]; then
	for name in "$@"; do
		name=$(basename "$name" .gd)
		[[ -f test/unit/$name.gd ]] || { echo "gut.sh: no test/unit/$name.gd" >&2; exit 2; }
		names+=("$name")
	done
else
	for file in test/unit/test_*.gd; do names+=("$(basename "$file" .gd)"); done
fi

dozen() {
	local n=$1 home list
	shift
	home=$(mktemp -d)
	list=$(printf 'res://test/unit/%s.gd,' "$@")
	HOME=$home godot --headless --audio-driver Dummy --path . -s res://addons/gut/gut_cmdln.gd \
		-gconfig= -gpre_run_script=res://test/hooks/pre_run.gd -glog=1 -gtest="${list%,}" -gexit >"$OUT/$n.txt" 2>&1
	rm -rf "$home"
}
export -f dozen

rm -rf "$OUT"
mkdir -p "$OUT"
SECONDS=0
printf '%s\n' "${names[@]}" | xargs -n "${AT_ONCE:-12}" | awk '{print NR, $0}' | xargs -P "$J" -L 1 bash -c 'dozen "$@"' _

python3 - "$OUT" "${#names[@]}" "$SECONDS" <<'PY'
import glob, os, re, sys

out, files, took = sys.argv[1], int(sys.argv[2]), sys.argv[3]
total = {"Tests": 0, "Passing Tests": 0, "Failing Tests": 0}
bad = 0
for path in sorted(glob.glob(os.path.join(out, "*.txt")), key=lambda p: int(os.path.basename(p)[:-4])):
    text = re.sub(r"\x1b\[[0-9;]*m", "", open(path, encoding="utf-8", errors="replace").read())
    name = "flows/gut/" + os.path.basename(path)
    broken = re.findall(r".*(?:Parse Error|Failed to load script).*", text)
    if broken:
        bad += 1
        print("a script didn't load (%s):" % name, *broken[:3], sep="\n    ")
    summary, _, totals = text.rpartition("\nTotals")
    if not totals:
        bad += 1
        print("Godot stopped before its totals (%s):" % name, *text.strip().split("\n")[-6:], sep="\n    ")
        continue
    for key in total:
        found = re.search(r"^%s\s+(\d+)" % key, totals, re.M)
        total[key] += int(found.group(1)) if found else 0
    if re.search(r"^Failing Tests\s+[1-9]", totals, re.M):
        told = summary.rpartition("= Run Summary")[2].split("\n")[1:]
        print("%s:" % name, *[line for line in told if line.strip(" =")][:40], sep="\n    ")
print("GUT: %d files, %d tests, %d failing, %d not run whole, in %s s" % (files, total["Tests"], total["Failing Tests"], bad, took))
sys.exit(1 if bad or total["Failing Tests"] or not total["Tests"] else 0)
PY
