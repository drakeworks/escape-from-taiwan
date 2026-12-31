#!/bin/bash
# shotw.sh <res://script> <log name> [res] : a picture script in the worktree
cd ${WT:-/home/claude/wt219}
XDG_DATA_HOME=/tmp/sweep/xdg_$2 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json timeout ${T:-580} xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --resolution ${3:-640x360} res://tools/qa/test_runner.tscn -- $1 > /tmp/sweep/logs/$2.log 2>&1
