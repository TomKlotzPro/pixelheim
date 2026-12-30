#!/usr/bin/env bash
# The flows a release must not break (PIX-129), each driven through the
# screenshot harness on a throwaway hero. The flows themselves are in
# tools/flows.d/, a file a subject and a file a feature (as tools/flows.py
# lists them), one a line under its own comment (PIX-273): its name, the
# harness's arguments, the report fields it expects and its tags. Every flow
# leaves its picture in godot/flows/<name>.png for a human to look at, and
# the harness's report line must show the fields the flow expects
# (tools/flows.py matches them by name) or the run fails.
#
#   godot/tools/flows.sh            # all of them, several at a time
#   godot/tools/flows.sh fight die  # just these
#   godot/tools/flows.sh --quiet    # no window, no sound, no pictures
#   godot/tools/flows.sh -j 1       # one at a time
#   godot/tools/flows.sh --shard 2/3   # every third flow from the second (CI's shares)
#   godot/tools/flows.sh --boot     # every map booted headless, by day and at night
#   godot/tools/flows.sh --list     # every flow, a line each (--boot --list: the boots)
#   FLOWS_EXTRA="--lang fr" godot/tools/flows.sh --quiet   # every flow in French (PIX-196)
#
# Each flow ends on its tags (PIX-272): the areas of the game it walks
# through, which godot/tools/check.sh quick matches against the files a
# branch changed (flows.txt says what each area is).
#
# --quiet runs every flow headless with the audio off: nothing opens on the
# screen or plays out loud, the report lines are still checked. The motion
# flow measures pixels, so it needs a window and is skipped. A windowed run
# is muted too: its window shows, nothing plays. The flows that time the
# CPU (the harness's cpu) run headless only, each alone after the rest.
#
# The flows run side by side (PIX-270), -j at a time (the machine's cores
# less two by default); each prints, in the flows' order, as the ones before
# it are done, with its time, and the five slowest close the run. A flow is
# one Godot that boots and quits, so most of a lone run's time was the
# machine waiting on a single core. Each run keeps its picture, its output
# and its log in its own folder (godot/flows/runs/<name>/), so no two share a
# file: the harness saves its picture where `--shot` says, and Godot logs
# where `--log-file` says. A harness run reads the player's settings but
# never writes them (GameSettings.read_only) nor a save (slot 0), and only a
# windowed run uses Godot's shader cache, which once warm it only reads:
# there's nothing else they could race on. In a window, each window stands
# a little apart from the others: macOS stops drawing a window that another
# one covers.
#
# Every run is stepped (PIX-276): Godot's --fixed-fps 60 makes each frame a
# sixtieth of a second of the game's time however long the machine took to
# draw it, so a flow lives the same seconds headless on a fast core, in a
# slow software-rendered window, or beside twenty others; the game reads
# that time (GameClock, never the machine's clock) and the harness throws
# the same dice every run (GameState.HARNESS_SEED). A flow is the same run
# every time, and its report the same, window or not (but draws= and cpu=). A flow
# may ask for another pace with the harness's --fps N (the motion flow: a
# fast screen's frames between the physics ticks). A window draws a frame
# every four seconds of the game's time (--draw-every 240) and every frame
# the run reads the screen in: nothing the game decides reads what was drawn,
# and software rendering takes one to three seconds a frame (at a frame a
# second, a long fight took five minutes). So no flow gets a second try: the motion
# flow (timed frame by frame), the festival's and the board's (timed by the
# clock) had one, and a second try only hid what made the first fail. The
# flake hunt (.github/workflows/flakes.yml, nightly) runs every flow round
# after round under load to keep it so.
#
# A quiet run (--boot's too) runs the look-only flows (tools/flows.py: their
# arguments only set the scene up and look) in batches of FLOWS_BATCH (10),
# one Godot for each batch, launched first (PIX-360): a boot was most of a
# flow's time. The harness's --batch runs them one after another, each from
# a boot's state (HarnessBoot.next_flow), so each reports what it does
# alone; its share of the output and the log goes to its own folder, and
# the batch's whole ones stay in batch-<its first flow>/. FLOWS_BATCH=1
# runs every flow alone.
#
# --boot boots every map the game can stand in (PIX-270): each map in
# assets/maps, the village at each of its ages, the house at each of its
# tiers and every dungeon's planned floors (the Kings' Vault's among them),
# each by day and at night, headless. GUT never loads
# the world's scripts, so a script that breaks only there fails here. Any
# run fails on a SCRIPT ERROR, a Parse Error or a SHADER ERROR in its output
# (headless Godot still compiles every shader it loads), and on a crash, even
# one at the quit after its report (a batch's crash fails its last flow).
#
# Under GitHub Actions the results also go to the job's summary as a table,
# and each failure as an error on the run (PIX-271).
set -uo pipefail

cd "$(dirname "$0")/.."
mkdir -p flows

quiet=0
boot=0
list=0
jobs=""
only=""
shard=1/1
while [[ $# -gt 0 ]]; do
	case $1 in
		--quiet) quiet=1 ;;
		--boot) boot=1 quiet=1 ;;
		--list) list=1 ;;
		--shard) shard=${2:-} && shift ;;
		-j) jobs=${2:-} && shift ;;
		-j*) jobs=${1#-j} ;;
		*) only+=" $1" ;;
	esac
	shift
done
# --shard K/N: every Nth flow from the Kth, for N machines to share them.
if [[ ! $shard =~ ^([1-9][0-9]*)/([1-9][0-9]*)$ ]] || ((BASH_REMATCH[1] > BASH_REMATCH[2])); then
	echo "flows.sh: --shard takes K/N, the Kth of N shares (1/2)" >&2
	exit 2
fi
shard_k=${BASH_REMATCH[1]}
shard_n=${BASH_REMATCH[2]}
if [[ -z $jobs ]]; then
	cores=$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 3)
	# The cores other worktrees' runs leave free, three at the least: eight
	# agents each taking twelve had the laptop at load 130.
	free=$((cores - 2 - $(pgrep -xi godot | wc -l)))
	jobs=$((free > 3 ? free : cores > 3 ? 3 : 1))
fi
case $jobs in
	"" | *[!0-9]* | 0)
		echo "flows.sh: -j takes a number of flows to run at once" >&2
		exit 2
		;;
esac
# The paid packs, which the game requires: never staged, and
# linked from the main checkout into a worktree without them, then imported.
if [[ $list == 0 ]]; then
	linked=$(bash tools/paid_art.sh) || exit 1
	if [[ -n $linked ]]; then
		echo "$linked"
		godot --headless --audio-driver Dummy --path . --import >/dev/null 2>&1
	fi
fi
# A run that never quits is killed after this many seconds (a watchdog;
# a batch's, as many for each of its flows).
watchdog=${FLOWS_WATCHDOG:-60}
batch=${FLOWS_BATCH:-10}
case $batch in
	"" | *[!0-9]* | 0)
		echo "flows.sh: FLOWS_BATCH takes the look-only flows a Godot runs (1: each alone)" >&2
		exit 2
		;;
esac

# name|harness arguments|expected report fields|tags, a line each, from
# flows.txt (or, with --boot, every map the game can stand in: flows.py
# reads them from the game's own data, so a new map is checked without a
# line anywhere).
FLOWS=()
listed=$(python3 tools/flows.py list $([[ $boot == 1 ]] && echo --boot)) || exit 2
while IFS= read -r flow; do
	FLOWS+=("$flow")
done <<<"$listed"
if [[ $boot == 1 && ${#FLOWS[@]} -lt 40 ]]; then
	echo "flows.sh: the maps weren't found in the data" >&2
	exit 2
fi
# --list: the flows as they are written, for check.sh to choose from.
if [[ $list == 1 ]]; then
	printf "%s\n" "${FLOWS[@]}"
	exit 0
fi

# The motion flows (motion, and line-motion's walk over a line between two
# maps) measure pixels: a quiet run has none to measure, and skips them.
# In a window each walks alone after the rest: it draws every frame of its
# walk, which the others don't (--draw-every), and alone it draws them
# several times faster.
windowed=" motion line-motion "

# Each run's own folder: its picture, its output, its log and its result
# (the boot check's apart: its maps share names with flows).
runs="$PWD/flows/$([[ $boot == 1 ]] && echo boot || echo runs)"

# The time, and the seconds since one (to a tenth): bash 3.2 has no clock
# finer than a second.
now() { perl -MTime::HiRes=time -e 'printf "%.2f", time'; }
since() { perl -MTime::HiRes=time -e 'printf "%.1f", time - $ARGV[0]' "$1"; }

# What the engine says at its quit of a run that left something behind
# (PIX-504): a node never put in the tree nor freed, a sound still held.
leaked='ObjectDB instances? (was |were )?leaked|resources? still in use at exit|RIDs? of type .* (was|were) leaked|RID allocations? of type .* (was|were) leaked'

# One Godot run of a flow (or a batch), in job slot $3, its output in its
# folder's output.txt. A watchdog, after $4 seconds (the watchdog's): a run
# that never quits fails instead of stalling the rest.
run_godot() {
	local dir=$1 args=$2 slot=$3 alarm=${4:-$watchdog} godot watcher ran fps=60 pace=' --fps ([0-9]+) '
	local window=(--headless) drawing=()
	if [[ $quiet == 0 ]]; then
		# Each slot's window a little down and right of the one before:
		# all of them on top, none of them covered whole.
		window=(--position "$((40 + slot * 48)),$((60 + slot * 36))")
		# A frame every four seconds of the game's time drawn, and every
		# frame the run reads the screen in: stepped, the game is the same
		# drawn or not, and software rendering (CI's windows) takes one to
		# three seconds a frame.
		drawing=(--draw-every 240)
	fi
	# Stepped: 60 frames a second of the game's time, or the flow's --fps.
	[[ " $args " =~ $pace ]] && fps=${BASH_REMATCH[1]}
	# shellcheck disable=SC2086 # the arguments are meant to split
	perl -e "alarm $alarm; exec @ARGV" godot "${window[@]}" --fixed-fps "$fps" --audio-driver Dummy --log-file "$dir/godot.log" --path . -- --screenshot $args ${drawing[@]+"${drawing[@]}"} --shot "$dir/shot.png" ${FLOWS_EXTRA:-} >"$dir/output.txt" 2>&1 &
	godot=$!
	# A script that doesn't parse leaves Godot on an empty scene until the
	# watchdog: every run would wait out its minute. It has failed, so it
	# stops as soon as it says so.
	while sleep 0.5; do
		grep -q "Parse Error" "$dir/output.txt" && kill -9 "$godot"
	done >/dev/null 2>&1 &
	watcher=$!
	wait "$godot" 2>/dev/null
	ran=$?
	kill "$watcher" 2>/dev/null
	wait "$watcher" 2>/dev/null
	return $ran
}

# Whether report line $2 shows the fields flow expectation $1 asks for
# (tools/flows.py matches them by name); why not, in $why.
shows() {
	why=$(python3 tools/flows.py match "$1" "$2")
}

# Runs flow $1 (its index in FLOWS) in job slot $2 and judges it.
run_flow() {
	local name args expect tags dir start ran
	IFS="|" read -r name args expect tags <<<"${FLOWS[$1]}"
	dir="$runs/$name"
	mkdir -p "$dir"
	start=$(now)
	run_godot "$dir" "$args" "$2"
	ran=$?
	# A time over its budget is taken once more before it is called slow: a
	# CI runner loses half its speed for some seconds, now and then.
	if [[ " $args " == *" cpu "* ]] && ! shows "$expect" "$(grep "screenshot saved" "$dir/output.txt")"; then
		run_godot "$dir" "$args" "$2"
		ran=$?
	fi
	judge "$1" "$ran" "$(since "$start")"
}

# Runs the look-only flows $2... (their indexes in FLOWS) one after another
# in one Godot, in job slot $1 (the harness's --batch, PIX-360), then puts
# each one's share of the output and the log in its own folder (from its
# BATCH line to the next) and judges it as if it had run alone, its time
# the batch's shared out.
run_batch() {
	local slot=$1 dir i name args rest start ran took file alone=0 rans=()
	shift
	dir="$runs/batch-${FLOWS[$1]%%|*}"
	mkdir -p "$dir"
	for i in "$@"; do
		IFS="|" read -r name args rest <<<"${FLOWS[i]}"
		mkdir -p "$runs/$name"
		echo "$name|$args"
	done >"$dir/flows.txt"
	start=$(now)
	run_godot "$dir" "--batch $dir/flows.txt" "$slot" $((watchdog * $#))
	ran=$?
	took=$(perl -e 'printf "%.1f", $ARGV[0] / $ARGV[1]' "$(since "$start")" $#)
	for file in output.txt godot.log; do
		awk -v runs="$runs" -v file="$file" -v first="${FLOWS[$1]%%|*}" '
			BEGIN { to = runs "/" first "/" file }
			/^BATCH [a-z0-9_-]+$/ { close(to); to = runs "/" $2 "/" file; next }
			{ print > to }' "$dir/$file"
	done
	# What a Godot leaves behind it says once, at its quit: in a batch that
	# is in its last flow's share, whichever flow left it. So each flow of a
	# batch that leaked runs again alone, and the one that leaks is the one
	# that fails; when none does alone, the batch's last flow, saying so.
	if grep -qE "$leaked" "$dir/output.txt"; then
		for i in "$@"; do
			IFS="|" read -r name args rest <<<"${FLOWS[i]}"
			run_godot "$runs/$name" "$args" "$slot"
			rans[i]=$?
			grep -qE "$leaked" "$runs/$name/output.txt" && alone=1
		done
		if [[ $alone == 0 ]]; then
			grep -E "$leaked" "$dir/output.txt" | sed "s|\$| (its batch, ${dir#"$PWD"/}: none of its flows does alone)|" >>"$runs/$name/output.txt"
		fi
		for i in "$@"; do
			judge "$i" "${rans[i]}" "$took"
		done
		return
	fi
	for i in "$@"; do
		judge "$i" "$ran" "$took"
	done
}

# Judges flow $1 (its index in FLOWS) by the output in its folder, from a
# Godot that ended with $2 after $3 seconds, and leaves its result there:
# status|name|seconds|line, written whole as its last act.
judge() {
	local name args expect tags
	IFS="|" read -r name args expect tags <<<"${FLOWS[$1]}"
	local dir="$runs/$name" status=ok line ran=$2 output report errors why=""
	output=$(cat "$dir/output.txt" 2>/dev/null)
	report=$(grep "screenshot saved" <<<"$output")
	# 128 + SIGALRM: the watchdog's.
	if [[ $ran == 142 && -z $report ]]; then
		report="none: the watchdog stopped it (or its batch)"
	fi
	if [[ ! -f $dir/output.txt ]]; then
		report="none: its batch stopped at a flow before it"
	fi
	# A script error fails the flow even when the report looks right: a broken
	# map build once logged errors on every map but the town while the report
	# line stayed clean. So does a shader that doesn't compile: the run goes
	# on without it. So does a crash, at the quit too: a GDScript Translation
	# left in the TranslationServer crashed every run after its report, and
	# each crash put up a macOS crash dialog. So does a run that left
	# something behind at its quit: two sprites made and never drawn passed
	# every flow for weeks.
	errors=$(grep -m1 -E "Program crashed|SCRIPT ERROR|Parse Error|SHADER ERROR|$leaked" <<<"$output")
	if [[ -n $errors ]]; then
		status=FAIL
		line=$errors
	elif shows "$expect" "$report" && [[ ($quiet == 1 || -f $dir/shot.png) ]]; then
		[[ -f $dir/shot.png ]] && mv "$dir/shot.png" "flows/$name.png"
		line=${report#screenshot saved; }
	else
		status=FAIL
		line="expected $expect (${why:-but no picture}), got: ${report:-no report}"
	fi
	printf "%s|%s|%s|%s\n" "$status" "$name" "$3" "$line" >"$dir/result.part"
	mv "$dir/result.part" "$dir/result"
}

# The flows asked for, by index (all of them when none is named).
picked=()
for word in $only; do
	known=0
	for flow in "${FLOWS[@]}"; do
		[[ ${flow%%|*} == "$word" ]] && known=1
	done
	if [[ $known == 0 ]]; then
		echo "flows.sh: no flow is called $word" >&2
		exit 2
	fi
done
for i in "${!FLOWS[@]}"; do
	if [[ -z $only || "$only " == *" ${FLOWS[i]%%|*} "* ]] && ((i % shard_n == shard_k - 1)); then
		picked+=("$i")
	fi
done
count=${#picked[@]}
# The last run's results go first: a result in a flow's folder is this run's.
for i in ${picked[@]+"${picked[@]}"}; do
	rm -rf "${runs:?}/${FLOWS[i]%%|*}" "${runs:?}/batch-${FLOWS[i]%%|*}"
done

failed=0
printed=0
times=()
started=$(now)
rows=""
pid_of=()
slot_pid=()
# What each slot runs and since when, for `still`.
slot_what=()
slot_at=()
heard=$SECONDS

# Prints the results that are in, in the flows' order: each waits for the
# ones before it.
flush() {
	local k name dir status took line
	while [[ $printed -lt $count ]]; do
		k=$printed
		name=${FLOWS[${picked[k]}]%%|*}
		dir="$runs/$name"
		if [[ ! -f $dir/result ]]; then
			# Still running, or never got to say: a run killed outright.
			if [[ -z ${pid_of[k]:-} ]] || kill -0 "${pid_of[k]}" 2>/dev/null || [[ -f $dir/result ]]; then
				return
			fi
			mkdir -p "$dir"
			printf "FAIL|%s|0|the run ended without a result\n" "$name" >"$dir/result"
		fi
		IFS="|" read -r status name took line <"$dir/result"
		printed=$((printed + 1))
		heard=$SECONDS
		if [[ $status == skip ]]; then
			printf "skip  %-7s %s\n" "$name" "$line"
			continue
		fi
		printf "%-5s %-7s %5ss  %s\n" "$status" "$name" "$took" "$line"
		times+=("$took $name")
		rows+="| $status | $name | $took s | \`${line//|/\\|}\` |"$'\n'
		if [[ $status == FAIL ]]; then
			failed=1
			if [[ -n ${GITHUB_ACTIONS:-} ]]; then
				echo "::error title=flow $name failed::$line"
			fi
		fi
	done
}

# A line after a minute with none printed (PIX-445): what each slot runs,
# for how long, and how loaded the machine is. The results print in the
# flows' order, so one slow flow held back every line after it, and a run
# that stalled past its job's limit left no word of where (#504's windowed
# share 3, its log lost).
still() {
	local s running=""
	((SECONDS - heard < 60)) && return
	heard=$SECONDS
	for ((s = 0; s < jobs; s++)); do
		if [[ -n ${slot_pid[s]:-} ]] && kill -0 "${slot_pid[s]}" 2>/dev/null; then
			running+=" ${slot_what[s]} $((SECONDS - slot_at[s]))s,"
		fi
	done
	echo "... still running:${running%,}; load$(uptime | sed 's/.*load average[s]*://')$(command -v free >/dev/null && free -m | awk '/^Mem:/ {printf "; %d MB free", $7}')"
}

# The first free job slot, in $slot, printing what finished while it waits.
free_slot() {
	local s
	while :; do
		for ((s = 0; s < jobs; s++)); do
			if [[ -z ${slot_pid[s]:-} ]] || ! kill -0 "${slot_pid[s]}" 2>/dev/null; then
				slot=$s
				return
			fi
		done
		flush
		still
		sleep 0.1
	done
}

# Waits for every flow running, printing them as they finish.
drain() {
	local s busy=1
	while [[ $busy == 1 ]]; do
		flush
		still
		busy=0
		for ((s = 0; s < jobs; s++)); do
			if [[ -n ${slot_pid[s]:-} ]] && kill -0 "${slot_pid[s]}" 2>/dev/null; then
				busy=1
			fi
		done
		[[ $busy == 1 ]] && sleep 0.1
	done
	wait
	flush
}

# Starts the flow at position $1 of the picked ones in a free slot.
launch() {
	local slot
	free_slot
	run_flow "${picked[$1]}" "$slot" &
	slot_pid[slot]=$!
	pid_of[$1]=$!
	slot_what[slot]=${FLOWS[${picked[$1]}]%%|*}
	slot_at[slot]=$SECONDS
}

# Starts the flows at positions $@ of the picked ones as a batch in a free slot.
launch_batch() {
	local slot k flows=()
	free_slot
	for k in "$@"; do
		flows+=("${picked[k]}")
	done
	run_batch "$slot" "${flows[@]}" &
	slot_pid[slot]=$!
	for k in "$@"; do
		pid_of[k]=$!
	done
	slot_what[slot]="batch-${FLOWS[${picked[$1]}]%%|*}"
	slot_at[slot]=$SECONDS
}

# The look-only flows, headless, in batches (PIX-360), started first: each
# batch is a longer run than a flow.
batched=" "
if [[ $quiet == 1 && $batch -gt 1 ]]; then
	look=" $(python3 tools/flows.py look-only $([[ $boot == 1 ]] && echo --boot) | tr '\n' ' ') "
	together=()
	for ((k = 0; k < count; k++)); do
		[[ $look == *" ${FLOWS[${picked[k]}]%%|*} "* ]] && together+=("$k") && batched+="$k "
	done
	for ((at = 0; at < ${#together[@]}; at += batch)); do
		launch_batch "${together[@]:at:batch}"
	done
fi

later=()
for ((k = 0; k < count; k++)); do
	[[ $batched == *" $k "* ]] && continue
	name=${FLOWS[${picked[k]}]%%|*}
	if [[ $windowed == *" $name "* ]]; then
		if [[ $quiet == 1 ]]; then
			mkdir -p "$runs/$name"
			printf "skip|%s|0|needs a window\n" "$name" >"$runs/$name/result"
		else
			later+=("$k")
		fi
		continue
	fi
	# A flow timing the CPU (the harness's cpu) runs headless, alone after
	# the rest: beside other runs the machine's time is theirs too (on a
	# loaded CI runner a frame read four to seven times its cost), and in a
	# window the drawing's, software rendering (CI's windows) most of it.
	args=${FLOWS[${picked[k]}]#*|}
	if [[ " ${args%%|*} " == *" cpu "* ]]; then
		if [[ $quiet == 1 ]]; then
			later+=("$k")
		else
			mkdir -p "$runs/$name"
			printf "skip|%s|0|times the CPU headless\n" "$name" >"$runs/$name/result"
		fi
		continue
	fi
	launch "$k"
done
drain
for k in ${later[@]+"${later[@]}"}; do
	launch "$k"
	drain
done

took=$(since "$started")
title=$([[ $boot == 1 ]] && echo "Boot check" || echo "Release flows")
verdict=$([[ $failed == 1 ]] && echo "FAILED" || echo "all ok")
echo "$title: ${#times[@]} in ${took}s, $jobs at a time: $verdict"
if [[ ${#times[@]} -gt 0 ]]; then
	echo "slowest:"
	printf "%s\n" "${times[@]}" | LC_ALL=C sort -rn | head -5 | while read -r seconds name; do
		printf "  %6ss  %s\n" "$seconds" "$name"
	done
fi
if [[ -n ${GITHUB_STEP_SUMMARY:-} ]]; then
	{
		echo "### $title: $verdict"
		echo
		echo "${#times[@]} runs in ${took} s, $jobs at a time."
		echo
		failures=$(grep "^| FAIL " <<<"$rows")
		if [[ -n $failures ]]; then
			echo "| | Failed | Time | Why |"
			echo "|---|---|---|---|"
			echo "$failures"
			echo
		fi
		echo "<details><summary>Every run</summary>"
		echo
		echo "| | Run | Time | Report |"
		echo "|---|---|---|---|"
		printf "%s" "$rows"
		echo
		echo "</details>"
		echo
	} >>"$GITHUB_STEP_SUMMARY"
fi
exit $failed
