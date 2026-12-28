#!/usr/bin/env bash
# The look book (PIX-220): the same scenes staged the same way every time,
# saved one by one and on a contact sheet, so a change to how the game looks
# is judged before and after. It renders with the browser's renderer
# (Compatibility, what players see) unless --desktop asks for the desktop
# app's (Forward+, wearing the app's look: PIX-227, scripts/desktop_look.gd).
# Quiet: no sound, and on a Mac no window (windowless.py).
#
#   tools/lookbook.sh                 # lookbook/*.png and lookbook/sheet.png
#   tools/lookbook.sh --perf          # and what each scene's frames cost
#   tools/lookbook.sh --motion        # and each scene filmed: lookbook/motion/
#   tools/lookbook.sh --desktop       # the desktop app's look, into lookbook-desktop/
#   tools/lookbook.sh --desktop --look hdr          # another of its looks
#   tools/lookbook.sh --desktop --looks browser,app  # several, a folder each
#   tools/lookbook.sh --out DIR       # somewhere else (a "before" folder)
#   tools/lookbook.sh --only NAMES    # just those shots, by name (strike,notice)
#   tools/lookbook.sh --half 1        # the first half of them (2: the second)
#   tools/lookbook.sh --compare       # no window: lookbook/ and lookbook-desktop/
#                                     # side by side into lookbook-compare/
set -euo pipefail
cd "$(dirname "$0")/.."
method="gl_compatibility"
out="lookbook"
extra=()
while [ $# -gt 0 ]; do
  case "$1" in
    --desktop) method="forward_plus"; out="lookbook-desktop" ;;
    --perf) extra+=("perf") ;;
    --motion) extra+=("film") ;;
    --look) extra+=("--look" "$2"); shift ;;
    --looks) extra+=("--looks" "$2"); shift ;;
    --out) out="$2"; shift ;;
    --only) extra+=("--only" "$2"); shift ;;
    --half) extra+=("--half" "$2"); shift ;;
    --compare) exec python3 tools/lookbook_compare.py lookbook lookbook-desktop lookbook-compare ;;
  esac
  shift
done
# -NSAppSleepDisabled: macOS mustn't nap the run while its window is hidden.
# A crash keeps its backtrace in the log (PIX-445: CI's look book once died
# of a segfault mid-run with nothing to say where).
run=(godot --audio-driver Dummy)
if [[ "$(uname)" == Darwin ]]; then
  run=(python3 tools/windowless.py)
fi
"${run[@]}" --rendering-method "$method" --path . -- --screenshot lookbook --out "res://$out" "${extra[@]+"${extra[@]}"}" -NSAppSleepDisabled YES 2>&1 | grep -E "^LOOK|SCRIPT ERROR|SHADER ERROR|Parse Error|handle_crash|^Engine version|^\[[0-9]+\] |END OF BACKTRACE"
