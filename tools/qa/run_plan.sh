#!/bin/bash
# WP-097 (D-170): runs the full-game test plan's groups (tools/qa/test_plan.json) through run_some.sh.
#   tools/qa/run_plan.sh act4            one group
#   tools/qa/run_plan.sh act1 act2 act3  several, in that order
#   tools/qa/run_plan.sh all             every group, in the plan's order (the release regression run)
#   tools/qa/run_plan.sh --list act4     print the group's tests and stop
#   tools/qa/run_plan.sh --groups        print the group names and stop
# Results: /tmp/some.log (summary, ending with DONE) and /tmp/t_<test>.log, as run_some.sh writes them.
# Godot: $GODOT, else `godot` on PATH. The full QA (qa_full.sh) adds the import, project and scene checks.
cd "$(dirname "$0")/../.."
LIST=0
if [ "$1" = "--groups" ]; then
  python3 -c 'import json; print("\n".join(g["name"] for g in json.load(open("tools/qa/test_plan.json"))["groups"]))'
  exit 0
fi
if [ "$1" = "--list" ]; then LIST=1; shift; fi
if [ $# -eq 0 ]; then
  echo "usage: $0 [--list] <group>... | all | --groups" >&2
  exit 2
fi
TESTS=$(python3 - "$@" <<'EOF'
import json, sys
plan = json.load(open("tools/qa/test_plan.json"))
groups = {g["name"]: g["tests"] for g in plan["groups"]}
want = [g["name"] for g in plan["groups"]] if sys.argv[1:] == ["all"] else sys.argv[1:]
bad = [w for w in want if w not in groups]
if bad:
    sys.stderr.write("unknown group(s): %s; groups: %s\n" % (", ".join(bad), ", ".join(groups)))
    sys.exit(2)
print(" ".join(t for w in want for t in groups[w]))
EOF
) || exit 2
if [ $LIST -eq 1 ]; then
  echo $TESTS | tr ' ' '\n'
  exit 0
fi
exec tools/qa/run_some.sh $TESTS
