#!/bin/bash
# WP-222: imports the project on a machine without a screen: tools/build/import_project.sh [godot]
# Godot 4.2's --headless import silently drops the levels of detail and the bones' boxes of every model (its stand-in for a graphics driver does not keep them): everything is then drawn
# in full however far away. With a virtual screen and a software Vulkan driver the import is whole. On a computer with a screen the editor does it right by itself.
cd "$(dirname "$0")/../.." || exit 1; G=${1:-${GODOT:-godot}}
if [ -z "$DISPLAY" ] && [ "$(uname)" = Linux ]; then
  command -v xvfb-run > /dev/null || { echo "xvfb-run is needed (a headless import loses the levels of detail)"; exit 1; }
  I=/usr/share/vulkan/icd.d/lvp_icd.json; [ -f $I ] && export VK_ICD_FILENAMES=${VK_ICD_FILENAMES:-$I}
  xvfb-run -a -s "-screen 0 640x480x24" "$G" --path . --import
elif [ "$(uname)" = Darwin ]; then
  bash tools/qa/visual/quietly.sh "$G" --path . --import
else
  "$G" --path . --import
fi
