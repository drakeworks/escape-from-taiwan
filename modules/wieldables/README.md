# Module: wieldables (requires inventory)

COGITO's equippable items: flashlight, toy pistol, laser rifle, pickaxe; projectiles, laser ray, destructible
target; `WieldableItemPD` / `AmmoItemPD` item types; viewmodel shader helpers; wieldable HUD panel.

Integration: `wieldable_player_interaction_component.tscn` replaces the player's `PlayerInteractionComponent`
(equip/unequip, primary/secondary actions, reload, blocks carrying while wielding, save provider key
`"wieldables"`). Wieldable scenes go under the player's `Neck/Head/Wieldables` and are listed in `wieldable_nodes`.
