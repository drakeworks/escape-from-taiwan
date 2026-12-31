# parse check of a region script: anything but the autoload names
cd /home/claude/wt219; for f in "$@"; do godot --headless --path . --check-only -s $f 2>&1 | grep -A1 "Parse Error" | grep -v "^--" | head -20; done
