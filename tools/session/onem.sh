#!/bin/bash
# one2.sh test: one test in wt212
cd /home/claude/ckpt/EscapeFromTaiwan; a=$(grep -m1 -oE '^## QA_ARGS: --fixed-fps [0-9]+' tools/qa/tests/$1.gd | sed 's/^## QA_ARGS: //')
XDG_DATA_HOME=/tmp/xdg219 timeout ${T:-560} godot --headless $a --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/$1.gd > /tmp/t19_$1.log 2>&1
grep -E "  FAIL|SCRIPT ERROR|^TEST (PASS|FAIL)|Parse Error" -A1 /tmp/t19_$1.log | grep -v "^--" | cut -c1-${C:-300} | head -${N:-20}
