# Module: inventory

COGITO's resource-based inventory: `InventoryPD`, item types (`InventoryItemPD`, consumable, key, combinable),
slots, inventory/hotbar UI, pickups, containers (`external_inventory.gd`, `Cogito_Container.gd`),
`InventoryChecker`, `PickupComponent`.

Integration with the core:
* `player/inventory_player.gd` — `InventoryPlayer extends PlayerController`: `inventory_data`, the `inventory`
  action, `try_use_required_item()` for keys/required items, save provider key `"inventory"`.
* `ui/inventory_player_hud.gd` — `InventoryPlayerHud extends PlayerHudManager`: inventory UI, external inventories,
  item drop, optional wieldable HUD panel. Use with a HUD scene containing the inventory nodes
  (see `modules/cogito_kit/player/cogito_player_hud.tscn`).
