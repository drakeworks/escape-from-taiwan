#!/bin/bash
# Runs a Godot that needs a window without getting in the way of whoever is at this Mac: whatever was in front is in front again at once.
#   bash tools/qa/visual/quietly.sh <godot> <arguments...>       (with hands_off.gd in the scene that is run)
if [ "$(uname)" = Darwin ]; then
	front="$(lsappinfo info -only bundleid "$(lsappinfo front)" 2>/dev/null | sed -n 's/.*="\(.*\)"$/\1/p')"
	g="$1"; shift
	"$g" --position 20,2000 "$@" &
	run=$!
	for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
		sleep 0.25
		now="$(lsappinfo info -only bundleid "$(lsappinfo front)" 2>/dev/null | sed -n 's/.*="\(.*\)"$/\1/p')"
		case "$now" in org.godotengine*) [ -n "$front" ] && [ "$now" != "$front" ] && open -b "$front" ;; esac
	done
	wait $run
else
	"$@"
fi
