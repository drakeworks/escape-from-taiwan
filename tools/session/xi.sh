# import with a (virtual) screen and a real renderer: the headless one drops levels of detail and bone boxes
cd ${1:-/home/claude/wt219}; XDG_DATA_HOME=${2:-/tmp/xdg219} VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json timeout 590 xvfb-run -a -s "-screen 0 640x480x24" godot --import --path . 
