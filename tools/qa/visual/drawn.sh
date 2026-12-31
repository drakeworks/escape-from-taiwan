#!/bin/bash
# Runs a Godot that has to draw: on a Mac in a small window out of the way (quietly.sh), on a Linux machine without a screen on a virtual one with the software driver.
#   tools/qa/visual/drawn.sh <width>x<height> <godot> <arguments...>       DRAW_TIMEOUT=<seconds>
size="$1"; shift; limit="${DRAW_TIMEOUT:-2400}"; g="$1"; shift
if [ "$(uname)" = Darwin ]; then
	EFT_HANDS_OFF="$size" exec timeout "$limit" bash "$(dirname "$0")/quietly.sh" "$g" --audio-driver Dummy --resolution "$size" "$@"
elif [ -n "$DISPLAY" ]; then
	exec timeout "$limit" "$g" --resolution "$size" "$@"
elif command -v xvfb-run >/dev/null 2>&1; then
	export VK_ICD_FILENAMES="${VK_ICD_FILENAMES:-/usr/share/vulkan/icd.d/lvp_icd.json}"
	exec timeout "$limit" xvfb-run -a -s "-screen 0 ${size}x24" "$g" --resolution "$size" "$@"
fi
echo "drawn.sh: no screen to draw on (Linux: install xvfb)" >&2; exit 3
