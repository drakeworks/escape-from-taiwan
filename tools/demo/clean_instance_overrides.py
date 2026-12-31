#!/usr/bin/env python3
"""Removes redundant property overrides from instanced nodes in generated demo scenes.

Godot writes every script variable as an override when a scene is packed at runtime (script default
values are only known to the editor). The generator only sets a few properties on purpose; everything
else on an instance must come from the prefab, so later prefab edits still propagate.

    python3 tools/demo/clean_instance_overrides.py
"""
import glob, os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "restructure"))
from tscn_tools import split_sections, join_sections

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
# Properties the generator sets on instances (see build_demo.gd).
KEEP = {
    "transform", "pause_menu", "player_hud", "movement_settings", "player",
    "main_menu_scene", "start_game_scene", "objects_call_interact", "usable_interaction_text",
    "settings", "input_map_action", "interaction_text", "readable_title", "readable_content",
    "connectors", "environment_controller", "position", "rotation",
    "layout_mode", "anchors_preset", "anchor_right", "anchor_bottom", "anchor_left", "anchor_top",
    "offset_left", "offset_top", "offset_right", "offset_bottom", "grow_horizontal", "grow_vertical",
}
PROP_RE = re.compile(r'^([A-Za-z_][A-Za-z0-9_/]*) = ')


def clean(path):
    text = open(path).read()
    sections = split_sections(text)
    removed = 0
    for sec in sections:
        h = sec[0]
        if not (h.startswith("[node") and "instance=" in h):
            continue
        body, skip = [], False
        for line in sec[1]:
            m = PROP_RE.match(line)
            if m:
                skip = m.group(1) not in KEEP
                if skip:
                    removed += 1
                    continue
            elif skip and line.strip() and not line.startswith("["):
                continue  # continuation of a multi-line value being removed
            else:
                skip = False
            body.append(line)
        # node_paths header attribute must only list kept NodePath properties
        sec[1] = body
    out = join_sections(sections)
    open(path, "w").write(out)
    return removed


if __name__ == "__main__":
    dirs = sys.argv[1:] or ["demo"]
    files = []
    for d in dirs:
        files += glob.glob(os.path.join(ROOT, d, "**", "*.tscn"), recursive=True)
    if dirs == ["demo"]:
        files.append(os.path.join(ROOT, "framework/ai/ai_agent.tscn"))
    for f in files:
        print("%s: removed %d overrides" % (os.path.relpath(f, ROOT), clean(f)))
