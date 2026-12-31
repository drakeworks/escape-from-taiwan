#!/usr/bin/env bash
# Proves the framework does not depend on the optional modules:
# copies the project, deletes modules/ (and the quest autoload), then runs the full QA suite
# except the COGITO-kit regression test.
#   tools/qa/check_core_only.sh [godot_binary]
set -u
GODOT="${1:-${GODOT:-godot}}"
SRC="$(cd "$(dirname "$0")/../.." && pwd)"
DST="${TMPDIR:-/tmp}/framework_core_only"
rm -rf "$DST"
mkdir -p "$DST"
(cd "$SRC" && tar --exclude=.git --exclude=.godot --exclude=.qa_logs -cf - .) | (cd "$DST" && tar -xf -)
cd "$DST"
rm -rf modules
rm -f tools/qa/tests/test_cogito_kit.gd
sed -i '/^CogitoQuestManager=/d' project.godot
echo "== references to res://modules left in the core:"
refs=$(grep -rn 'res://modules' --include=*.gd --include=*.tscn --include=*.tres --include=*.godot . | grep -v '^./tools/' | grep -v '"res://modules/": "blue"' || true)
if [ -n "$refs" ]; then echo "$refs"; echo "CORE-ONLY CHECK FAILED"; exit 1; else echo "   none"; fi
tools/qa/run_checks.sh "$GODOT"
status=$?
[ $status -eq 0 ] && echo "CORE-ONLY CHECK PASSED" || echo "CORE-ONLY CHECK FAILED"
exit $status
