#!/usr/bin/env bash
# Headless QA for the framework.
#   tools/qa/run_checks.sh [godot_binary]
# 1. Imports the project (twice on a cold cache so the class cache exists).
# 2. Parses every GDScript file (tools/qa/check_scripts.gd).
# 3. Loads every .tscn/.tres and reports broken references (tools/qa/check_resources.gd).
# 4. Runs listed scenes for N frames and reports SCRIPT ERROR / ERROR lines.
# 5. Runs the scripted functional tests (tools/qa/tests/*.gd via tools/qa/test_runner.gd).
set -u
GODOT="${1:-${GODOT:-godot}}"
cd "$(dirname "$0")/../.."
LOG=.qa_logs
mkdir -p "$LOG"
fail=0
# Never the player's own saves: everything here runs in a data folder of its own (the lanes below have one each).
. tools/qa/data_folder.sh
use_data_folder "${XDG_DATA_HOME:-$LOG/userdata}"

# Errors that are artefacts of the headless dummy renderer or engine shutdown, not project bugs.
# The RID, PagedAllocator and "shaders ... were never freed" lines are the details of "Resources still in use at exit", printed on macOS (KI-085).
IGNORE='Resources still in use at exit|shaders of type .* were never freed|RID allocations of type .* were leaked at exit|Pages in use exist at exit in PagedAllocator|ObjectDB instances leaked|mesh_get_surface_count|Parameter "m" is null|Custom cursor shape not supported|Blend file import is enabled|at: |^\s*$'

if [ ! -f .godot/global_script_class_cache.cfg ]; then
  echo "== cold import"
  timeout 1800 bash tools/build/import_project.sh "$GODOT" > "$LOG/import_cold.log" 2>&1
fi
echo "== import"
timeout 1800 bash tools/build/import_project.sh "$GODOT" > "$LOG/import.log" 2>&1
n=$(grep -E 'ERROR' "$LOG/import.log" | grep -vE "$IGNORE" | wc -l)
echo "   import errors: $n"; [ "$n" -gt 0 ] && { grep -E 'ERROR' "$LOG/import.log" | grep -vE "$IGNORE" | sort | uniq -c | head -30; fail=1; }

echo "== script parse + resource load check"
timeout 600 "$GODOT" --headless --path . res://tools/qa/check_project.tscn > "$LOG/check.log" 2>&1
grep -E '^(CHECK|FAIL)' "$LOG/check.log" | tail -40
grep -q '^CHECK OK' "$LOG/check.log" || fail=1

# WP-188 (D-256): every sound inside its category's loudness range, no peak above -1 dBFS (needs ffmpeg).
echo "== loudness"
if command -v ffmpeg >/dev/null 2>&1; then
  python3 tools/audio/loudness.py check > "$LOG/loudness.log" 2>&1 || fail=1
  grep -E '^LOUDNESS|^  ' "$LOG/loudness.log" | head -20
else
  echo "   skipped: no ffmpeg"
fi

run_scene () {
  local scene="$1" frames="${2:-600}"
  local name; name=$(basename "$scene" .tscn)
  timeout 180 "$GODOT" --headless --path . "$scene" --quit-after "$frames" > "$LOG/run_$name.log" 2>&1
  local errs; errs=$(grep -E 'ERROR' "$LOG/run_$name.log" | grep -vE "$IGNORE" | wc -l)
  printf '   %-60s errors=%s\n' "$scene" "$errs"
  if [ "$errs" -gt 0 ]; then grep -E 'ERROR' "$LOG/run_$name.log" | grep -vE "$IGNORE" | sort | uniq -c | head -10; fail=1; fi
}

echo "== run scenes"
while read -r scene; do
  [ -z "$scene" ] && continue
  case "$scene" in \#*) continue;; esac
  [ -f "${scene#res://}" ] && run_scene "$scene"
done < tools/qa/scenes_to_run.txt

if [ -d tools/qa/tests ]; then
  echo "== functional tests"
  # WP-199: in LANES lanes at once (default: one a processor core, two at most), each with its own user:// so that
  # they do not share save slots. TESTS="a b c": only these (qa.sh quick). A test that fails is run once more, alone: what
  # passes then met the load, not a bug, and is listed as such.
  LANES="${LANES:-$(n=$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 1); [ "$n" -gt 2 ] && n=2; echo "$n")}"
  run_test () {   # <name> <user data folder or "">
    local t="tools/qa/tests/$1.gd" limit args
    # WP-190: a test may ask for more than 300 s with a "## QA_TIMEOUT: <s>" line (the snag sweep walks five regions).
    limit=$(grep -m1 -oE '^## QA_TIMEOUT: [0-9]+' "$t" | grep -oE '[0-9]+$'); limit=${limit:-300}
    # WP-196: or engine arguments ("## QA_ARGS: --fixed-fps 60": a constant step, faster than the clock).
    args=$(grep -m1 -oE '^## QA_ARGS: --fixed-fps [0-9]+' "$t" | sed 's/^## QA_ARGS: //')
    [ -n "$2" ] && use_data_folder "$2"
    timeout "$limit" "$GODOT" --headless $args --path . res://tools/qa/test_runner.tscn -- "res://$t" > "$LOG/$1.log" 2>&1
  }
  passed () { grep -q '^TEST PASS' "$LOG/$1.log" && ! grep -E 'SCRIPT ERROR' "$LOG/$1.log" | grep -qvE "$IGNORE"; }
  LIST="${TESTS:-$(for t in tools/qa/tests/test_*.gd; do basename "$t" .gd; done)}"
  # A test that reads what another wrote before a restart (..._1_write, ..._2_read) goes with it, in one lane and its data folder (WP-199).
  QUEUE=$(mktemp)
  for t in $LIST; do
    case "$t" in
      *_2_read) case " $(echo $LIST) " in *" ${t%_2_read}_1_write "*) continue;; esac;;
      *_1_write) case " $(echo $LIST) " in *" ${t%_1_write}_2_read "*) t="$t ${t%_1_write}_2_read";; esac;;
    esac
    printf '%s\n' "$t" >> "$QUEUE"
  done
  # Takes the next line off the queue. mkdir is the lock and tail the cut: macOS has no flock, and its sed -i differs.
  take () {
    until mkdir "$QUEUE.lock" 2>/dev/null; do sleep 0.1; done
    head -n 1 "$QUEUE"; tail -n +2 "$QUEUE" > "$QUEUE.rest"; mv "$QUEUE.rest" "$QUEUE"
    rmdir "$QUEUE.lock"
  }
  lane () {
    local name one bad
    while true; do
      name=$(take)
      [ -z "$name" ] && break
      bad=""
      for one in $name; do
        [ -f "tools/qa/tests/$one.gd" ] || { echo "   FAIL $one (no such test)"; continue; }
        run_test "$one" "$1"; echo "$one" >> "$QUEUE.ran"
        if passed "$one"; then echo "   PASS $one ($(grep -c '^  ok ' "$LOG/$one.log") checks)"; else echo "   AGAIN $one"; bad=1; fi
      done
      [ -n "$bad" ] && echo "$name" >> "$QUEUE.again"
    done
  }
  : > "$QUEUE.again"; : > "$QUEUE.ran"
  if [ "$LANES" -le 1 ]; then lane ""; else for l in $(seq 1 "$LANES"); do ( lane "${TMPDIR:-/tmp}/eft_lane_$l" ) & done; wait; fi
  while read -r pair; do
    for name in $pair; do
      run_test "$name" ""
      if passed "$name"; then echo "   PASS $name (alone, the second time)"; else
        echo "   FAIL $name"; grep -E '^  (ok|FAIL)|SCRIPT ERROR|^TEST' "$LOG/$name.log" | grep -v '^  ok' | head -20; fail=1
      fi
    done
  done < "$QUEUE.again"
  # A test that was asked for and never ran is a failure, whatever the reason; so is an empty list.
  for t in $LIST; do grep -qxF "$t" "$QUEUE.ran" || { echo "   FAIL $t (never ran)"; fail=1; }; done
  echo "   tests run: $(sort -u "$QUEUE.ran" | grep -c .) of $(echo $LIST | wc -w | tr -d ' ')"
  [ -s "$QUEUE.ran" ] || { echo "   FAIL no test ran"; fail=1; }
  rm -f "$QUEUE" "$QUEUE.again" "$QUEUE.ran"
  # WP-178 (KI-041): the headless renderer's null-mesh errors are kept out of test logs (HeadlessMeshKeeper);
  # any that remain are counted here so new ones are seen.
  nm=$(cat "$LOG"/test_*.log 2>/dev/null | grep -c 'Parameter "m" is null')
  echo "   headless null-mesh errors (KI-041): $nm"
  [ "$nm" -gt 50 ] && echo "   WARNING: more than 50 null-mesh errors (WP-184, D-251): free off-tree builds with HeadlessMeshKeeper.free_offtree"
  [ "$nm" -gt 0 ] && grep -c 'Parameter "m" is null' "$LOG"/test_*.log | grep -v ':0$' | head -10
fi

[ $fail -eq 0 ] && echo "ALL CHECKS PASSED" || echo "SOME CHECKS FAILED"
exit $fail
