#!/usr/bin/env bash
# The loading picture (PIX-574): the title's own first second (the City's
# square at the golden hour, the name over it), drawn by the game with the
# paid art (`--screenshot title keyart`), in software under a virtual
# display. It is made of the paid art, so made in CI and never committed:
# the deploy and the desktop app's build put it over the repo's drawn
# stand-in (--install), and a pull request's windowed job draws it and
# throws it away, so a break shows before a deploy does. For CI's Linux only
# (xvfb-run, coreutils' timeout); on the laptop see ui.md's loading screen.
#
#   bash godot/tools/keyart.sh [--install] [godot's flags]
#
# With --install the picture goes over godot/assets/splash.png and the
# project is imported again. Godot's flags choose the renderer: the web
# build's is `--rendering-method gl_compatibility`, none is the desktop's.
# Fails unless a 1280x720 PNG came out, the stand-in left as it was.
set -euo pipefail
cd "$(dirname "$0")/../.."

install=false
if [ "${1:-}" = "--install" ]; then
	install=true
	shift
fi
out="$PWD/keyart.png"
rm -f "$out"
# Mesa's JIT kept off AVX-512, as godot.yml's windowed job keeps it
# (PIX-452): its code for the ground's shader segfaults on the Intel hosts.
export GALLIUM_OVERRIDE_CPU_CAPS="${GALLIUM_OVERRIDE_CPU_CAPS:-avx}"
# A run that never quits (a GL or harness hang) stops here, not at the
# job's six hours.
if ! timeout 300 xvfb-run -a -s "-screen 0 1280x720x24" godot "$@" --audio-driver Dummy --fixed-fps 60 --path godot -- --screenshot title keyart --wait 2 --shot "$out"; then
	rm -f "$out"
	echo "keyart: the game drew no picture (or ran past 300 s)" >&2
	exit 1
fi
if ! python3 -c "import struct, sys; head = open(sys.argv[1], 'rb').read(24); sys.exit(0 if head[:8] == b'\x89PNG\r\n\x1a\n' and struct.unpack('>II', head[16:24]) == (1280, 720) else 1)" "$out"; then
	rm -f "$out"
	echo "keyart: not a 1280x720 PNG" >&2
	exit 1
fi
if $install; then
	mv "$out" godot/assets/splash.png
	godot --headless --path godot --import
	echo "keyart: 1280x720, over godot/assets/splash.png"
else
	rm -f "$out"
	echo "keyart: 1280x720"
fi
