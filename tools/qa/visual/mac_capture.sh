#!/bin/bash
# WP-193 stage 3: one-command GPU capture for the owner's Mac. Runs the look sweep, the shot grid (if this checkpoint
# has it, --quick) and the turntable on the Mac's real GPU at 1920x1080, then zips everything (with the logs and a
# note of the machine) to ~/Desktop/eft_gpu_capture_<date>.zip for upload. See mac_capture.md.
#   bash tools/qa/visual/mac_capture.sh [--with-clips] [--with-ui] [--res 1920x1080]
# Godot: $GODOT if set, else Godot.app in /Applications or ~/Applications, else `godot` on the PATH.
# Works with macOS's /bin/bash 3.2 and with zsh (no arrays, no bash 4 features).

RES="1920x1080"
WITH_CLIPS=0
WITH_UI=0
while [ $# -gt 0 ]; do
	case "$1" in
		--with-clips) WITH_CLIPS=1 ;;
		--with-ui) WITH_UI=1 ;;
		--res) shift; RES="$1" ;;
		-h|--help) sed -n '2,7p' "$0"; exit 0 ;;
		*) echo "unknown option: $1" >&2; exit 2 ;;
	esac
	shift
done

# The project folder: this script lives in <project>/tools/qa/visual.
HERE="$(cd "$(dirname "$0")" && pwd)"
PROJECT="$(cd "$HERE/../../.." && pwd)"
if [ ! -f "$PROJECT/project.godot" ]; then
	echo "Cannot find project.godot above $HERE. Run this from inside the unzipped checkpoint." >&2
	exit 1
fi

find_godot() {
	if [ -n "$GODOT" ] && [ -x "$GODOT" ]; then echo "$GODOT"; return 0; fi
	for app in "/Applications/Godot.app" "$HOME/Applications/Godot.app" /Applications/Godot*.app "$HOME"/Applications/Godot*.app "$HOME/Downloads/Godot.app"; do
		if [ -x "$app/Contents/MacOS/Godot" ]; then echo "$app/Contents/MacOS/Godot"; return 0; fi
	done
	if command -v godot >/dev/null 2>&1; then command -v godot; return 0; fi
	return 1
}
G="$(find_godot)"
if [ -z "$G" ]; then
	echo "Godot not found. Install Godot 4.2.2 as /Applications/Godot.app, or run: GODOT=/path/to/Godot bash $0" >&2
	exit 1
fi
VERSION="$("$G" --version 2>/dev/null | head -n 1)"
echo "Godot: $G ($VERSION)"
case "$VERSION" in
	4.2.2*) ;;
	*) echo "Warning: this project is made for Godot 4.2.2; found '$VERSION'. Continuing." ;;
esac

STAMP="$(date +%Y%m%d_%H%M)"
NAME="eft_gpu_capture_$STAMP"
WORK="$(mktemp -d /tmp/eft_capture.XXXXXX)"
OUT="$WORK/$NAME"
mkdir -p "$OUT/logs"
DESK="$HOME/Desktop"
[ -d "$DESK" ] || DESK="$HOME"
ZIP="$DESK/$NAME.zip"

# The machine, for the record (no personal data: model, chip, GPU, macOS version, screen).
{
	echo "captured: $(date)"
	echo "godot: $VERSION"
	echo "macos: $(sw_vers -productVersion 2>/dev/null) ($(sw_vers -buildVersion 2>/dev/null))"
	echo "model: $(sysctl -n hw.model 2>/dev/null)"
	echo "cpu: $(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
	echo "memory_bytes: $(sysctl -n hw.memsize 2>/dev/null)"
	system_profiler SPDisplaysDataType 2>/dev/null | grep -E "Chipset Model|Type:|VRAM|Metal|Resolution|Vendor" | sed 's/^ *//'
	echo "requested resolution: $RES"
} > "$OUT/machine.txt"

FAILED=""
run() {   # run <label> <scene> <args...>: one Godot run, its log kept
	label="$1"; shift
	scene="$1"; shift
	echo ""
	echo "== $label ($scene) =="
	start=$(date +%s)
	"$G" --path "$PROJECT" --resolution "$RES" "$scene" -- "$@" > "$OUT/logs/$label.log" 2>&1
	code=$?
	echo "   exit $code after $(( $(date +%s) - start )) s; log: logs/$label.log"
	grep -E "Vulkan API|Metal|Using Device|Using Vulkan Device" "$OUT/logs/$label.log" | head -n 2 | sed 's/^/   /'
	tail -n 2 "$OUT/logs/$label.log" | sed 's/^/   /'
	if [ $code -ne 0 ]; then FAILED="$FAILED $label"; fi
}

run look_sweep res://tools/qa/shots/look_sweep.tscn "$OUT/look_sweep"
if [ -f "$PROJECT/tools/qa/visual/shot_grid.tscn" ]; then
	run shot_grid res://tools/qa/visual/shot_grid.tscn "$OUT/shot_grid" --quick
else
	echo ""
	echo "== shot_grid: not in this checkpoint, skipped =="
fi
run turntable res://tools/qa/visual/turntable.tscn "$OUT/turntable" --tile 960
if [ $WITH_CLIPS -eq 1 ]; then
	# The clips need a fixed simulated step; 30 frames a second on a GPU.
	echo ""
	echo "== clips =="
	"$G" --path "$PROJECT" --resolution 1280x720 --fixed-fps 30 res://tools/qa/visual/clips.tscn -- "$OUT/clips" --fps 30 --size 1280x720 > "$OUT/logs/clips.log" 2>&1 || FAILED="$FAILED clips"
	tail -n 1 "$OUT/logs/clips.log" | sed 's/^/   /'
fi
if [ $WITH_UI -eq 1 ]; then
	run ui_sizes res://tools/qa/visual/ui_sizes.tscn "$OUT/ui_sizes"
fi

# What size the pictures really came out (a window larger than the screen is shrunk by macOS).
FIRST="$(ls "$OUT"/look_sweep/*.jpg 2>/dev/null | head -n 1)"
if [ -n "$FIRST" ]; then
	echo "look sweep picture size: $(sips -g pixelWidth -g pixelHeight "$FIRST" 2>/dev/null | awk '/pixel/ {printf "%s ", $2}')" | tee -a "$OUT/machine.txt"
fi

echo ""
echo "Zipping to $ZIP ..."
( cd "$WORK" && /usr/bin/zip -qr "$ZIP" "$NAME" ) || { echo "zip failed; the files are in $OUT" >&2; exit 1; }
rm -rf "$WORK"
echo "Done: $ZIP ($(du -h "$ZIP" | cut -f1))"
if [ -n "$FAILED" ]; then
	echo "Some runs did not finish cleanly:$FAILED (their logs are in the zip)."
	exit 1
fi
exit 0
