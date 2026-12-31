#!/bin/bash
# The full QA (D-096; every fifth package, D-198): tools/qa/run_checks.sh (import, project check, scenes, every test), then the
# package's own test 6 times under 3-way load:
#   GODOT=/path/to/godot tools/qa/qa_full.sh <checkpoint> <test name>
# Writes /tmp/qa_<checkpoint>.log, /tmp/stress_<checkpoint>.log (ends with FINISHED) and the look sweep's contact
# sheet /tmp/look_<checkpoint>/look_sweep.jpg (WP-182, D-253; FULL_GAME_TEST_PLAN 5f), and Taipei's performance capture
# /tmp/perf_<checkpoint>/perf.md (WP-190), the log tally /tmp/tally_<checkpoint>.txt (D-260) and the scene audit /tmp/scene_audit_<checkpoint>/ (WP-193). About 160 minutes
# on 2 cores with software rendering: run it in the background and poll. If the session is cut off part
# way, run the tests the log has not reached with tools/qa/run_some.sh.
cd "$(dirname "$0")/../.."
G="${GODOT:-godot}"
tools/qa/run_checks.sh "$G" > /tmp/qa_$1.log 2>&1
tools/qa/stress_test.sh "$G" $2 6 3 > /tmp/stress_$1.log 2>&1
# What has to draw goes through drawn.sh: a window out of the way on a Mac, a virtual display with the software Vulkan driver on Linux; without either it is skipped, not failed.
DRAW=tools/qa/visual/drawn.sh
can_draw () { [ "$(uname)" = Darwin ] || [ -n "$DISPLAY" ] || command -v xvfb-run >/dev/null 2>&1; }
if can_draw; then
  $DRAW 1280x720 "$G" --path . res://tools/qa/shots/look_sweep.tscn -- /tmp/look_$1 > /tmp/look_$1.log 2>&1
  if [ -f /tmp/look_$1/look_sweep.jpg ]; then echo "LOOK SWEEP written: /tmp/look_$1/look_sweep.jpg" >> /tmp/stress_$1.log
  else echo "LOOK SWEEP FAILED (see /tmp/look_$1.log)" >> /tmp/stress_$1.log; fi
else
  echo "LOOK SWEEP skipped: nothing to draw on" >> /tmp/stress_$1.log
fi
# WP-190 (D-258, KI-054): the real performance capture of Taipei, the heaviest region (draw calls, primitives,
# objects, nodes, memory against tools/qa/perf/budgets.json); the other regions at release (WP-101). The
# synthetic budgets test alone let Taipei's draw calls pass 2000 unnoticed.
if can_draw; then
  $DRAW 640x360 "$G" --path . res://tools/qa/perf/perf_regions.tscn -- /tmp/perf_$1 --only taipei > /tmp/perf_$1.log 2>&1
  grep -E "^PERF: (PASS|FAIL)" /tmp/perf_$1.log | sed 's/^/TAIPEI /' >> /tmp/stress_$1.log || echo "TAIPEI PERF did not finish (see /tmp/perf_$1.log)" >> /tmp/stress_$1.log
fi
# WP-193 (D-261): the scene audit (props floating, buried or inside each other, faces drawn inside out, surfaces
# with no material, flicker-prone overlaps; about 3 minutes). Its counts go to the stress log; the checker
# compares them with the last checkpoint's (a rise is a finding).
if can_draw; then
  rm -rf /tmp/scene_audit_$1
  for r in taipei songshan keelung tamsui new_taipei; do
    DRAW_TIMEOUT=1500 $DRAW 320x240 "$G" --path . res://tools/qa/visual/scene_audit.tscn -- /tmp/scene_audit_$1 --only $r > /tmp/scene_audit_$1_$r.log 2>&1
  done
  python3 - "$1" >> /tmp/stress_$1.log <<'PY'
import json, sys, glob
tot = {}
for f in glob.glob('/tmp/scene_audit_%s/region_*.json' % sys.argv[1]):
    for k, v in json.load(open(f)).get('per_category', {}).items():
        tot[k] = tot.get(k, 0) + v.get('findings', 0)
print('SCENE AUDIT: ' + ', '.join('%s %d' % kv for kv in sorted(tot.items())))
PY
fi
# WP-194 (D-262): the coverage map: the census of every region (about 40 s) and its cross-reference with the tests
# and the last visual runs, written to documentation/development/COVERAGE_MAP.md for the checker to diff.
rm -rf /tmp/census_$1
for r in taipei songshan keelung tamsui new_taipei; do
  timeout 900 "$G" --headless --path . res://tools/qa/coverage/census.tscn -- /tmp/census_$1 --only $r > /tmp/census_$1_$r.log 2>&1
done
python3 tools/qa/coverage/coverage_map.py /tmp/census_$1 --out /tmp/census_$1 | tail -1 >> /tmp/stress_$1.log
# WP-195 (D-263): the interaction sweep's self-check: three faults planted in Songshan must be its only failures.
SWEEP_REGIONS=songshan SWEEP_PLANT=1 timeout 900 "$G" --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/test_eft_interaction_sweep.gd > /tmp/sweep_plant_$1.log 2>&1
grep -m1 "SWEEP PLANT caught" /tmp/sweep_plant_$1.log >> /tmp/stress_$1.log || echo "SWEEP PLANT: no result (see /tmp/sweep_plant_$1.log)" >> /tmp/stress_$1.log
# WP-196 (D-268): the movement and world sweeps' self-checks: their planted faults must be found.
MOVE_PLANT=1 MOVE_SECONDS=80 timeout 600 "$G" --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/test_eft_movement_sweep.gd > /tmp/move_plant_$1.log 2>&1
grep -m1 "MOVE PLANT" /tmp/move_plant_$1.log >> /tmp/stress_$1.log || echo "MOVE PLANT: no result (see /tmp/move_plant_$1.log)" >> /tmp/stress_$1.log
WORLD_PLANT=1 timeout 600 "$G" --headless --fixed-fps 60 --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/test_eft_world_sweep.gd > /tmp/world_plant_$1.log 2>&1
grep -m1 "the sweep finds the boxed-in" /tmp/world_plant_$1.log >> /tmp/stress_$1.log || echo "WORLD PLANT: no result (see /tmp/world_plant_$1.log)" >> /tmp/stress_$1.log
# D-260: the log tally (engine errors in passing tests' logs), for the checker to compare with the last one.
python3 tools/qa/log_tally.py .qa_logs > /tmp/tally_$1.txt 2>&1 && tail -1 /tmp/tally_$1.txt >> /tmp/stress_$1.log
echo FINISHED >> /tmp/stress_$1.log
