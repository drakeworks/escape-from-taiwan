cd /home/claude/ckpt/EscapeFromTaiwan; rm -f /tmp/impmain.done
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json XDG_DATA_HOME=/tmp/xdglook4 timeout 1500 bash /tmp/xi1.sh > /tmp/impmain.log 2>&1
python3 tools/assets/street/set_imports.py >> /tmp/impmain.log 2>&1
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json XDG_DATA_HOME=/tmp/xdglook4 timeout 1500 bash /tmp/xi1.sh >> /tmp/impmain.log 2>&1
echo done > /tmp/impmain.done
