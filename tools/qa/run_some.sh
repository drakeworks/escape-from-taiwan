#!/bin/bash
# Runs the named tests, one Godot process each (tools/qa/tests/<name>.gd):
#   tools/qa/run_some.sh test_eft_act2_daan test_eft_mrt_station
# Each test's full output goes to /tmp/t_<name>.log; a summary (FAIL lines, PASS/FAIL) is appended to
# /tmp/some.log, ending with DONE. Godot: $GODOT, else `godot` on PATH.
cd "$(dirname "$0")/../.."
G="${GODOT:-godot}"
. tools/qa/data_folder.sh
use_data_folder "${XDG_DATA_HOME:-.qa_logs/userdata}"
for t in "$@"; do
  limit=$(grep -m1 -oE '^## QA_TIMEOUT: [0-9]+' tools/qa/tests/$t.gd | grep -oE '[0-9]+$'); limit=${limit:-600}
  # WP-196: a test may ask for engine arguments with a "## QA_ARGS: ..." line (--fixed-fps 60 only).
  args=$(grep -m1 -oE '^## QA_ARGS: --fixed-fps [0-9]+' tools/qa/tests/$t.gd | sed 's/^## QA_ARGS: //')
  timeout "$limit" "$G" --headless $args --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/$t.gd > /tmp/t_$t.log 2>&1
  echo "== $t" >> /tmp/some.log
  grep -E '  FAIL|TEST (PASS|FAIL)|SCRIPT ERROR' /tmp/t_$t.log | cut -c1-200 >> /tmp/some.log
done
echo DONE >> /tmp/some.log
