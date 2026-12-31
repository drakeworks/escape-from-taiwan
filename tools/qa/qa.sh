#!/bin/bash
# The check schedule (WP-199): three tiers, cheap checks in every one, pictures and bots only in the later ones.
#   tools/qa/qa.sh quick [test...]                     every checkpoint, about 15 to 30 minutes: the import, every script
#                                                      and scene, the listed scenes, the rules (ALWAYS below) and the tests named:
#                                                      those of what changed.
#   tools/qa/qa.sh periodic <checkpoint> <test>        every fifth package or after a wide change, about 2.5 hours: the
#                                                      full QA (qa_full.sh): every test, one of them under load, the
#                                                      look sweep, Taipei's performance, the scene audit, the coverage
#                                                      map and the sweeps' self-checks.
#   tools/qa/qa.sh release <checkpoint> <test>         before a release, about 7 hours: periodic, then the mission bots by
#                                                      all five ways out, every place pictured (shot_grid --places) with
#                                                      the picture checks, and every region's performance.
# GODOT=/path/to/godot. Results: quick to the screen and .qa_logs/; the others as qa_full.sh, and /tmp/release_<cp>/.
cd "$(dirname "$0")/../.."
export GODOT="${GODOT:-godot}"
# Rules that hold whatever changed: the records and the plan, licences and wording, the first launch, the look's rules, the
# people, every story flag set somewhere, frozen saves.
ALWAYS="test_eft_records test_eft_test_plan test_eft_story_graph test_eft_wording test_eft_licensing test_eft_open_assets test_eft_first_launch test_eft_look_rules test_eft_people test_eft_story_flags test_eft_save_fixtures test_eft_act1_prologue"
case "$1" in
quick)
  shift; T=""; for t in $ALWAYS "$@"; do [ -f "tools/qa/tests/$t.gd" ] && case " $T " in *" $t "*) ;; *) T="$T $t";; esac; done
  TESTS="$T" exec tools/qa/run_checks.sh "$GODOT";;
periodic)
  exec tools/qa/qa_full.sh "$2" "$3";;
release)
  cp="$2"; tools/qa/qa_full.sh "$cp" "$3"; O=/tmp/release_$cp; mkdir -p "$O"
  tools/qa/bots/campaign.sh "$O/bots" > "$O/campaign.txt" 2>&1; tail -1 "$O/campaign.txt"
  for r in songshan tamsui keelung new_taipei taipei; do
    DRAW_TIMEOUT=9000 tools/qa/visual/drawn.sh 1280x720 "$GODOT" --path . res://tools/qa/visual/shot_grid.tscn -- "$O/places" --only $r --only-places > "$O/places_$r.log" 2>&1
  done
  python3 tools/qa/visual/image_checks.py "$O/places" > "$O/image_checks.txt" 2>&1; tail -1 "$O/image_checks.txt"
  DRAW_TIMEOUT=7200 tools/qa/visual/drawn.sh 640x360 "$GODOT" --path . res://tools/qa/perf/perf_regions.tscn -- "$O/perf" > "$O/perf.log" 2>&1
  grep -E "^PERF: (PASS|FAIL)" "$O/perf.log"; echo "RELEASE TIER FINISHED: $O";;
*) sed -n 2,16p "$0"; exit 2;;
esac
