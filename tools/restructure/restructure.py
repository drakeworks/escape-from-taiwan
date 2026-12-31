#!/usr/bin/env python3
"""One-off restructure of the original COGITO folder layout into
framework/ (core), modules/ (optional gameplay kits) and assets/.

Moves every tracked file with `git mv` and rewrites every res:// reference in
text resources (.tscn, .tres, .gd, .godot, .cfg, .import, .gdshader, .md) so
scenes keep working. Kept in the repo so the move is auditable and repeatable.

Usage:  python3 tools/restructure/restructure.py [--dry-run]
"""
import os
import re
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

# Most specific match wins (longest key). Keys ending in "/" are directories.
MAPPING = {
    # ---------------------------------------------------------------- shared assets
    "COGITO/Assets/": "assets/",
    "COGITO/COGITO_icon.png": "assets/branding/COGITO_icon.png",
    "COGITO/COGITO_Card.png": "assets/branding/COGITO_Card.png",
    "COGITO/COGITO_banner.png": "assets/branding/COGITO_banner.png",
    "COGITO/Assets/Animations/player_eyes.tres": "framework/animation/player_eyes.tres",
    "COGITO/Assets/Animations/anim_wieldable_pistol.es.tres": "modules/wieldables/animations/anim_wieldable_pistol.es.tres",
    "COGITO/Assets/Shader/ShaderPrecompiler.gd": "modules/wieldables/viewmodel/ShaderPrecompiler.gd",
    "COGITO/Assets/Shader/Material3DConversion.gd": "modules/wieldables/viewmodel/Material3DConversion.gd",
    "COGITO/Assets/Shader/ConvertedStandardMaterial3D.gd": "modules/wieldables/viewmodel/ConvertedStandardMaterial3D.gd",
    "COGITO/Assets/Shader/ShaderSpace.gd": "modules/wieldables/viewmodel/ShaderSpace.gd",
    "COGITO/Assets/Shader/ViewmodelSpace.gd": "modules/wieldables/viewmodel/ViewmodelSpace.gd",

    # ---------------------------------------------------------------- framework: player
    "COGITO/Scripts/player.gd": "framework/player/player_controller.gd",
    "COGITO/Scripts/ladder_area.gd": "framework/player/ladder_area.gd",

    # ---------------------------------------------------------------- framework: interaction
    "COGITO/Components/PlayerInteractionComponent.gd": "framework/interaction/player_interaction_component.gd",
    "COGITO/Components/PlayerInteractionComponent.tscn": "framework/interaction/player_interaction_component.tscn",
    "COGITO/Components/Interactions/": "framework/interaction/components/",

    # ---------------------------------------------------------------- framework: objects
    "COGITO/CogitoObjects/": "framework/objects/",
    "COGITO/Scripts/door_setter_zone.gd": "framework/objects/door_setter_zone.gd",
    "COGITO/PrefabScenes/carriable_box.tscn": "framework/objects/prefabs/carriable_box.tscn",
    "COGITO/PrefabScenes/door.tscn": "framework/objects/prefabs/door.tscn",
    "COGITO/PrefabScenes/lamp_standing.tscn": "framework/objects/prefabs/lamp_standing.tscn",
    "COGITO/PrefabScenes/press_and_hold_wheel.tscn": "framework/objects/prefabs/press_and_hold_wheel.tscn",
    "COGITO/PrefabScenes/test_object.tscn": "framework/objects/prefabs/test_object.tscn",
    "COGITO/PrefabScenes/ladder.tscn": "framework/objects/prefabs/ladder.tscn",
    "COGITO/PrefabScenes/simple_particle_puff.tscn": "framework/objects/prefabs/simple_particle_puff.tscn",
    "COGITO/DemoScenes/DemoPrefabs/door_basic.tscn": "framework/objects/prefabs/door_basic.tscn",
    "COGITO/DemoScenes/DemoPrefabs/sliding_door.tscn": "framework/objects/prefabs/sliding_door.tscn",
    "COGITO/DemoScenes/DemoPrefabs/generic_button.tscn": "framework/objects/prefabs/generic_button.tscn",
    "COGITO/DemoScenes/DemoPrefabs/generic_switch.tscn": "framework/objects/prefabs/generic_switch.tscn",

    # ---------------------------------------------------------------- framework: attributes
    "COGITO/Components/Attributes/CogitoAttribute.gd": "framework/attributes/CogitoAttribute.gd",
    "COGITO/Components/Attributes/CogitoHealthAttribute.gd": "framework/attributes/CogitoHealthAttribute.gd",
    "COGITO/Components/Attributes/CogitoStaminaAttribute.gd": "framework/attributes/CogitoStaminaAttribute.gd",
    "COGITO/Components/Attributes/HealthAttribute.tscn": "framework/attributes/HealthAttribute.tscn",
    "COGITO/Components/Attributes/StaminaAttribute.tscn": "framework/attributes/StaminaAttribute.tscn",
    "COGITO/Components/HitboxComponent.gd": "framework/attributes/HitboxComponent.gd",
    "COGITO/Components/HitboxComponent.tscn": "framework/attributes/HitboxComponent.tscn",
    "COGITO/Components/ImpactAttributeDamage.gd": "framework/attributes/ImpactAttributeDamage.gd",
    "COGITO/Components/ImpactAttributeDamage.tscn": "framework/attributes/ImpactAttributeDamage.tscn",
    "COGITO/Scripts/hazard_zone.gd": "framework/attributes/hazard_zone.gd",
    "COGITO/PrefabScenes/hazard_zone.tscn": "framework/attributes/prefabs/hazard_zone.tscn",
    "COGITO/PrefabScenes/heal_zone.tscn": "framework/attributes/prefabs/heal_zone.tscn",

    # ---------------------------------------------------------------- framework: physics / audio / input
    "COGITO/Components/ImpactSounds.gd": "framework/physics/ImpactSounds.gd",
    "COGITO/Components/ImpactSounds.tscn": "framework/physics/ImpactSounds.tscn",
    "COGITO/DynamicFootstepSystem/": "framework/audio/footsteps/",
    "COGITO/Components/DynamicInputIcon.gd": "framework/input/DynamicInputIcon.gd",
    "COGITO/Components/DynamicInputIcon.tscn": "framework/input/DynamicInputIcon.tscn",

    # ---------------------------------------------------------------- framework: ui
    "COGITO/EasyMenus/": "framework/ui/menus/",
    "COGITO/Theme/": "framework/ui/theme/",
    "COGITO/Components/UI/": "framework/ui/hud/components/",
    "COGITO/Scripts/Player_Hud_Manager.gd": "framework/ui/hud/player_hud_manager.gd",

    # ---------------------------------------------------------------- framework: scene management / save
    "COGITO/SceneManagement/": "framework/scene_management/",
    "COGITO/SceneManagement/CogitoPlayerState.gd": "framework/save/CogitoPlayerState.gd",
    "COGITO/SceneManagement/CogitoSceneState.gd": "framework/save/CogitoSceneState.gd",
    "COGITO/SceneManagement/SceneStateFiles/": "modules/cogito_kit/legacy_files/SceneStateFiles/",
    "COGITO/Scripts/scene_transition_zone.gd": "framework/scene_management/scene_transition_zone.gd",
    "COGITO/Scripts/menu_scene_switcher.gd": "framework/scene_management/menu_scene_switcher.gd",

    # ---------------------------------------------------------------- framework: world / utilities
    "COGITO/Scripts/Cogito_Spawnzone.gd": "framework/world/Cogito_Spawnzone.gd",
    "COGITO/Scripts/particle_controller.gd": "framework/utilities/particle_controller.gd",
    "COGITO/Scripts/Cogito_RotatorTool.gd": "framework/utilities/Cogito_RotatorTool.gd",

    # ---------------------------------------------------------------- module: inventory
    "COGITO/InventoryPD/": "modules/inventory/",
    "COGITO/InventoryPD/Inventories/": "modules/cogito_kit/inventories/",
    "COGITO/Components/Interactions/PickupComponent.gd": "modules/inventory/components/PickupComponent.gd",
    "COGITO/Components/Interactions/PickupComponent.tscn": "modules/inventory/components/PickupComponent.tscn",
    "COGITO/Components/InventoryChecker.gd": "modules/inventory/components/InventoryChecker.gd",
    "COGITO/CogitoObjects/Cogito_Container.gd": "modules/inventory/objects/Cogito_Container.gd",
    "COGITO/PrefabScenes/container.tscn": "modules/inventory/prefabs/container.tscn",
    "COGITO/PrefabScenes/Pickups/": "modules/inventory/pickups/",

    # ---------------------------------------------------------------- module: wieldables
    "COGITO/Wieldables/": "modules/wieldables/",
    "COGITO/Animations/Wieldables/": "modules/wieldables/animations/",
    "COGITO/Scripts/UI_WieldableHUD.gd": "modules/wieldables/ui/UI_WieldableHUD.gd",
    "COGITO/Scripts/projectile.gd": "modules/wieldables/projectile.gd",
    "COGITO/PrefabScenes/projectile_pistol.tscn": "modules/wieldables/prefabs/projectile_pistol.tscn",
    "COGITO/PrefabScenes/laser_ray.gd": "modules/wieldables/prefabs/laser_ray.gd",
    "COGITO/PrefabScenes/laser_ray.tscn": "modules/wieldables/prefabs/laser_ray.tscn",
    "COGITO/PrefabScenes/target_destructable.tscn": "modules/wieldables/prefabs/target_destructable.tscn",
    "COGITO/PrefabScenes/Pickups/pickup_pistol.tscn": "modules/wieldables/pickups/pickup_pistol.tscn",
    "COGITO/PrefabScenes/Pickups/pickup_laser_rifle.tscn": "modules/wieldables/pickups/pickup_laser_rifle.tscn",
    "COGITO/PrefabScenes/Pickups/pickup_laser_ammo.tscn": "modules/wieldables/pickups/pickup_laser_ammo.tscn",
    "COGITO/PrefabScenes/Pickups/pickup_pickaxe.tscn": "modules/wieldables/pickups/pickup_pickaxe.tscn",
    "COGITO/PrefabScenes/Pickups/pickup_flashlight.tscn": "modules/wieldables/pickups/pickup_flashlight.tscn",
    "COGITO/PrefabScenes/Pickups/pickup_battery.tscn": "modules/wieldables/pickups/pickup_battery.tscn",
    "COGITO/InventoryPD/Items/Cogito_Pistol.tres": "modules/wieldables/items/Cogito_Pistol.tres",
    "COGITO/InventoryPD/Items/Cogito_LaserRifle.tres": "modules/wieldables/items/Cogito_LaserRifle.tres",
    "COGITO/InventoryPD/Items/Cogito_Pickaxe.tres": "modules/wieldables/items/Cogito_Pickaxe.tres",
    "COGITO/InventoryPD/Items/Cogito_Flashlight.tres": "modules/wieldables/items/Cogito_Flashlight.tres",
    "COGITO/InventoryPD/Items/Cogito_FoamBullets.tres": "modules/wieldables/items/Cogito_FoamBullets.tres",
    "COGITO/InventoryPD/Items/Cogito_LaserAmmo.tres": "modules/wieldables/items/Cogito_LaserAmmo.tres",
    "COGITO/InventoryPD/Items/Cogito_Battery.tres": "modules/wieldables/items/Cogito_Battery.tres",

    # ---------------------------------------------------------------- module: quests
    "COGITO/QuestSystemPD/": "modules/quests/",

    # ---------------------------------------------------------------- module: immersive_sim
    "COGITO/Components/Attributes/CogitoSanityAttribute.gd": "modules/immersive_sim/attributes/CogitoSanityAttribute.gd",
    "COGITO/Components/Attributes/CogitoVisibilityAttribute.gd": "modules/immersive_sim/attributes/CogitoVisibilityAttribute.gd",
    "COGITO/Components/Attributes/SanityAttribute.tscn": "modules/immersive_sim/attributes/SanityAttribute.tscn",
    "COGITO/Components/Attributes/VisibilityAttribute.tscn": "modules/immersive_sim/attributes/VisibilityAttribute.tscn",
    "COGITO/Components/LightzoneComponent.gd": "modules/immersive_sim/components/LightzoneComponent.gd",
    "COGITO/Components/LightzoneComponent.tscn": "modules/immersive_sim/components/LightzoneComponent.tscn",
    "COGITO/Components/LightzoneSwitchComponent.gd": "modules/immersive_sim/components/LightzoneSwitchComponent.gd",
    "COGITO/Components/SafezoneComponent.gd": "modules/immersive_sim/components/SafezoneComponent.gd",
    "COGITO/Components/SafezoneComponent.tscn": "modules/immersive_sim/components/SafezoneComponent.tscn",
    "COGITO/CogitoObjects/Cogito_Keypad.gd": "modules/immersive_sim/objects/Cogito_Keypad.gd",
    "COGITO/PrefabScenes/keypad_prefab.tscn": "modules/immersive_sim/prefabs/keypad_prefab.tscn",
    "COGITO/PrefabScenes/lightzone_lamp.tscn": "modules/immersive_sim/prefabs/lightzone_lamp.tscn",
    "COGITO/PrefabScenes/ceiling_lamp.tscn": "modules/immersive_sim/prefabs/ceiling_lamp.tscn",

    # ---------------------------------------------------------------- module: cogito_kit (original demo + integration)
    "COGITO/PrefabScenes/player.tscn": "modules/cogito_kit/player/cogito_player.tscn",
    "COGITO/PrefabScenes/Player_HUD.tscn": "modules/cogito_kit/player/cogito_player_hud.tscn",
    "COGITO/PrefabScenes/Cabinet_prefab.tscn": "modules/cogito_kit/prefabs/Cabinet_prefab.tscn",
    "COGITO/PrefabScenes/Shelf.tscn": "modules/cogito_kit/prefabs/Shelf.tscn",
    "COGITO/PrefabScenes/Shelf_Drawer.tscn": "modules/cogito_kit/prefabs/Shelf_Drawer.tscn",
    "COGITO/DemoScenes/": "modules/cogito_kit/demo_scenes/",
    "docs/": "docs/cogito_original/",
}

TEXT_EXT = {".tscn", ".tres", ".gd", ".godot", ".cfg", ".import", ".gdshader", ".md", ".txt"}


def git(*args):
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout


def map_path(path):
    """Return new path for a tracked file, or None if it does not move."""
    base = path[:-7] if path.endswith(".import") else path
    best = None
    for key in MAPPING:
        if base == key or (key.endswith("/") and base.startswith(key)):
            if best is None or len(key) > len(best):
                best = key
    if best is None:
        return None
    new = MAPPING[best] + base[len(best):] if best.endswith("/") else MAPPING[best]
    return new + (".import" if path.endswith(".import") else "")


def main():
    dry = "--dry-run" in sys.argv
    files = git("ls-files").splitlines()

    # Editor temp files committed upstream by accident: remove.
    tmp_files = [f for f in files if f.endswith(".tmp")]
    moves = {}
    for f in files:
        if f in tmp_files:
            continue
        new = map_path(f)
        if new and new != f:
            moves[f] = new

    leftovers = [f for f in files if f.startswith("COGITO/") and f not in moves and f not in tmp_files]
    print(f"{len(moves)} moves, {len(tmp_files)} .tmp deletions, {len(leftovers)} unmapped COGITO files")
    for f in leftovers:
        print("  UNMAPPED:", f)
    if dry:
        for o, n in sorted(moves.items()):
            print(f"{o} -> {n}")
        return

    for f in tmp_files:
        git("rm", "-q", f)
    for old, new in moves.items():
        os.makedirs(os.path.join(ROOT, os.path.dirname(new)), exist_ok=True)
        git("mv", old, new)

    # Rewrite references: exact file paths first (longest first), then directory prefixes.
    file_map = {"res://" + o[:-7] if o.endswith(".import") else "res://" + o:
                "res://" + n[:-7] if n.endswith(".import") else "res://" + n
                for o, n in moves.items()}
    dir_map = {"res://" + k: "res://" + v for k, v in MAPPING.items() if k.endswith("/")}
    keys = sorted(file_map, key=len, reverse=True)
    pattern = re.compile("|".join(re.escape(k) for k in keys) + r'(?=["\'\)\s,]|$)')
    dir_keys = sorted(dir_map, key=len, reverse=True)
    dir_pattern = re.compile("|".join(re.escape(k) for k in dir_keys))

    changed = 0
    for f in git("ls-files").splitlines():
        if os.path.splitext(f)[1] not in TEXT_EXT:
            continue
        p = os.path.join(ROOT, f)
        with open(p, "r", encoding="utf-8", errors="surrogateescape") as fh:
            text = fh.read()
        new_text = pattern.sub(lambda m: file_map[m.group(0)], text)
        new_text = dir_pattern.sub(lambda m: dir_map[m.group(0)], new_text)
        if new_text != text:
            with open(p, "w", encoding="utf-8", errors="surrogateescape") as fh:
                fh.write(new_text)
            changed += 1
    print(f"rewrote references in {changed} files")


if __name__ == "__main__":
    main()
