#!/bin/bash
# lanes3.sh <out>: two lanes on /tmp/lane_all.q in wt203; a lane rests between tests while /tmp/hold_<n> is there
O=$1
cd ${WT:-/home/claude/wt203}
lane(){ while true; do
  while [ -e /tmp/hold_$1 ]; do sleep 2; done
  t=$(flock /tmp/lane_lock -c 'head -1 /tmp/lane_all.q; sed -i 1d /tmp/lane_all.q'); [ -z "$t" ] && break
  limit=$(grep -m1 -oE '^## QA_TIMEOUT: [0-9]+' tools/qa/tests/$t.gd | grep -oE '[0-9]+$'); limit=${limit:-900}
  args=$(grep -m1 -oE '^## QA_ARGS: --fixed-fps [0-9]+' tools/qa/tests/$t.gd | sed 's/^## QA_ARGS: //'); s=$(date +%s)
  XDG_DATA_HOME=${XL:-/tmp/xdglane}$1 timeout $limit godot --headless $args --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/$t.gd > /tmp/w_$t.log 2>&1
  { echo "== $t $(( $(date +%s) - s ))s $(grep -hoE '^TEST (PASS|FAIL)' /tmp/w_$t.log | tail -1)"; grep -hE '  FAIL|SCRIPT ERROR' /tmp/w_$t.log | sort | uniq -c | cut -c1-330 | head -12; } | flock /tmp/lane_lock2 tee -a $O > /dev/null
done; }
lane 1 & lane 2 & wait; echo LISTDONE >> $O
