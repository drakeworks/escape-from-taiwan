#!/usr/bin/env python3
"""Derives the genre-neutral core player and HUD scenes from COGITO's originals (kept in modules/cogito_kit).

    python3 tools/restructure/derive_core_scenes.py

framework/player/player.tscn   = cogito_player.tscn  - attributes - wieldables - inventory
                                 + body capsule + third-person spring arm/camera + camera controller
framework/ui/hud/player_hud.tscn = cogito_player_hud.tscn - inventory UI - wieldable HUD - quest HUD
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
from tscn_tools import (remove_nodes, remove_property, prune_resources, add_ext_resource,
                        insert_before_first_node)

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


def strip_uid(t):
    return re.sub(r'^(\[gd_scene[^\n]*?) uid="[^"]*"', r'\1', t, count=1)


def derive_player():
    t = open(os.path.join(ROOT, "modules/cogito_kit/player/cogito_player.tscn")).read()
    t, _ = remove_nodes(t, ["VisibilityAttribute", "SanityAttribute", "StaminaAttribute", "HealthAttribute",
                            "Neck/Head/Wieldables"])
    for prop in ("inventory_data", "fall_damage"):
        t = remove_property(t, ".", prop)
    t = remove_property(t, "PlayerInteractionComponent", "wieldable_nodes")
    t = t.replace('node_paths=PackedStringArray("interaction_raycast", "carryable_position", "wieldable_nodes")',
                  'node_paths=PackedStringArray("interaction_raycast", "carryable_position")')
    t = re.sub(r'path="res://modules/inventory/player/inventory_player.gd"',
               'path="res://framework/player/player_controller.gd"', t)
    t = re.sub(r'\[ext_resource type="PackedScene"[^\n]*wieldable_player_interaction_component.tscn" id="([^"]+)"\]',
               r'[ext_resource type="PackedScene" uid="uid://dy3tudla5p2nc" path="res://framework/interaction/player_interaction_component.tscn" id="\1"]', t)
    t = strip_uid(t)
    t = add_ext_resource(t, "Script", "res://framework/camera/player_camera_controller.gd", "fw_camctl")
    t = add_ext_resource(t, "Material", "res://framework/player/player_body_material.tres", "fw_bodymat")
    t = insert_before_first_node(t, '''[sub_resource type="CapsuleMesh" id="CapsuleMesh_body"]
material = ExtResource("fw_bodymat")
radius = 0.35
height = 1.6

[sub_resource type="BoxMesh" id="BoxMesh_visor"]
material = ExtResource("fw_bodymat")
size = Vector3(0.4, 0.12, 0.2)
''')
    nodes = '''[node name="Body" type="MeshInstance3D" parent="."]
layers = 2
mesh = SubResource("CapsuleMesh_body")

[node name="Visor" type="MeshInstance3D" parent="Body"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.55, -0.28)
layers = 2
mesh = SubResource("BoxMesh_visor")

[node name="ThirdPersonArm" type="SpringArm3D" parent="Neck/Head"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0.45, 0.15, 0)
collision_mask = 1
spring_length = 3.0
margin = 0.2

[node name="ThirdPersonCamera" type="Camera3D" parent="Neck/Head/ThirdPersonArm"]
fov = 70.0

[node name="CameraController" type="Node" parent="." node_paths=PackedStringArray("first_person_camera", "third_person_camera", "third_person_arm", "body_visual")]
script = ExtResource("fw_camctl")
first_person_camera = NodePath("../Neck/Head/Eyes/Camera")
third_person_camera = NodePath("../Neck/Head/ThirdPersonArm/ThirdPersonCamera")
third_person_arm = NodePath("../Neck/Head/ThirdPersonArm")
body_visual = NodePath("../Body")
'''
    idx = t.find("\n[connection")
    t = t[:idx + 1] + nodes + "\n" + t[idx + 1:]
    t = prune_resources(t)
    open(os.path.join(ROOT, "framework/player/player.tscn"), "w").write(t)


def derive_hud():
    t = open(os.path.join(ROOT, "modules/cogito_kit/player/cogito_player_hud.tscn")).read()
    t, _ = remove_nodes(t, ["MarginContainer_BottomUI/WieldableHud", "InventoryInterface", "QuestHUD"])
    t = t.replace('path="res://modules/inventory/ui/inventory_player_hud.gd"',
                  'path="res://framework/ui/hud/player_hud_manager.gd"')
    t = "\n".join(l for l in t.split("\n") if 'method="_on_hint_timer_timeout"' not in l)
    t = remove_property(t, ".", "item_drop_distance_offset")
    t = prune_resources(strip_uid(t))
    open(os.path.join(ROOT, "framework/ui/hud/player_hud.tscn"), "w").write(t)


if __name__ == "__main__":
    derive_player()
    derive_hud()
    print("derived framework/player/player.tscn and framework/ui/hud/player_hud.tscn")
