#!/bin/bash
# Opens a report from the test menu (WP-233: EFT-report-….zip): what it says, its picture, and the same view drawn from the same save here.
#   tools/qa/open_report.sh <EFT-report-….zip> [out dir]       NO_DRAW=1: only unpack and tell
set -e
Z=$(readlink -f "$1"); O=${2:-/tmp/eft_report_$(basename "$Z" .zip)}; cd "$(dirname "$0")/../.."
mkdir -p "$O"
python3 -I - "$Z" "$O" <<'P'
import json, os, sys, zipfile
z = zipfile.ZipFile(sys.argv[1]); out = sys.argv[2]
for n in z.namelist():                       # (only the names a report has, whatever else is in it)
    if n in ("report.txt", "report.json", "picture.jpg", "log.txt", "playlog.jsonl") or (n.startswith("save/") and n.endswith(".res") and "/" not in n[5:] and ".." not in n):
        p = os.path.join(out, n); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "wb").write(z.read(n))
print(open(os.path.join(out, "report.txt"), encoding="utf-8").read())
d = json.load(open(os.path.join(out, "report.json"), encoding="utf-8"))
open(os.path.join(out, "look_at"), "w").write(str(d.get("look_at", "")))
P
grep -E "SCRIPT ERROR|^ERROR" "$O/log.txt" 2>/dev/null | sort | uniq -c | sort -rn | head -8
[ -n "$NO_DRAW" ] && exit 0
export XDG_DATA_HOME="$O/data" VK_ICD_FILENAMES=${VK_ICD_FILENAMES:-/usr/share/vulkan/icd.d/lvp_icd.json}; mkdir -p "$XDG_DATA_HOME"
DRAW_TIMEOUT=900 tools/qa/visual/drawn.sh 1280x720 "${GODOT:-godot}" --path . res://tools/qa/test_runner.tscn -- res://tools/qa/shots/report_view.gd "$O" > "$O/draw.log" 2>&1 || true
ls "$O"
