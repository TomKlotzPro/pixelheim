#!/usr/bin/env bash
# A harness picture that stays out of Tom's way (PIX-407): one --screenshot
# run, muted, that on macOS has no window at all (windowless.py). The report
# line prints as a plain godot run's would. Elsewhere (CI's Linux) it runs
# godot as is.
#
#   godot/tools/shot.sh [--res WxH] <harness args...> --shot <file>
#   godot/tools/shot.sh --res 1280x720 --lang fr --map town night --shot /tmp/town.png
#
# A relative --shot is taken from where it's run, as godot's own would be.
# WEB=1 before it draws with the browser's renderer.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
pre=()
if [[ "${1:-}" == "--res" ]]; then
	pre=(--resolution "$2")
	shift 2
fi
if [[ -n "${WEB:-}" ]]; then
	pre+=(--rendering-method gl_compatibility)
fi
args=()
while (($#)); do
	if [[ "$1" == "--shot" && $# -gt 1 && "$2" != /* ]]; then
		args+=("$1" "$PWD/$2")
		shift 2
		continue
	fi
	args+=("$1")
	shift
done
if [[ "$(uname)" != Darwin ]]; then
	exec godot "${pre[@]+"${pre[@]}"}" --audio-driver Dummy --path "$here" -- --screenshot "${args[@]+"${args[@]}"}"
fi
exec python3 "$here/tools/windowless.py" "${pre[@]+"${pre[@]}"}" --path "$here" -- --screenshot "${args[@]+"${args[@]}"}"
