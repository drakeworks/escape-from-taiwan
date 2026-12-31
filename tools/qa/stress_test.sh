#!/bin/bash
# Runs one functional test many times, several instances in parallel to load the CPU, and reports the
# pass rate. Used to prove a test is not flaky (WP-102).
#   tools/qa/stress_test.sh <godot> <test_name> [runs_per_instance=10] [parallel=4]
# Example: tools/qa/stress_test.sh ~/godot test_ai 10 4   -> 40 runs, 4 at a time
set -u
GODOT="$1"; TEST="$2"; RUNS="${3:-10}"; PAR="${4:-4}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/.qa_logs/stress_$TEST"
. "$ROOT/tools/qa/data_folder.sh"
mkdir -p "$OUT"; rm -f "$OUT"/*.log; rm -rf "$OUT"/userdata_*
# Each parallel lane has its own user:// (Godot puts it under $XDG_DATA_HOME on Linux): the instances
# otherwise share the save slots, including the temp slot a scene transition writes and reads back, and a
# travel test could pick up another instance's state (found at 0115, WP-063).
worker() {
  use_data_folder "$OUT/userdata_$1"
  for i in $(seq 1 "$RUNS"); do
    timeout 300 "$GODOT" --headless --path "$ROOT" res://tools/qa/test_runner.tscn -- "res://tools/qa/tests/$TEST.gd" > "$OUT/${1}_$i.log" 2>&1
  done
}
for w in $(seq 1 "$PAR"); do worker "$w" & done
wait
TOTAL=$(ls "$OUT"/*.log | wc -l)
# A run passes only with TEST PASS and no SCRIPT ERROR (a script error aborts a test silently).
PASS=0
for f in "$OUT"/*.log; do
  if grep -q "^TEST PASS" "$f" && ! grep -q "SCRIPT ERROR" "$f"; then PASS=$((PASS+1)); else echo "  $(basename "$f"): $(grep -m1 "SCRIPT ERROR" "$f")"; fi
done
echo "$TEST: $PASS/$TOTAL passed under $PAR-way load"
grep -h "  FAIL" "$OUT"/*.log | sort | uniq -c
[ "$PASS" -eq "$TOTAL" ]
