# UI sizes

Sizes: 1280x720, 1920x1080, 1680x1050, 2560x1080, 1280x800, 1280x720_gui1.5, 1280x800_gui1.5
Screens: selftest_plants, inventory, map, journal_standing, journal_routes, journal_notes
Self-test (planted faults found, clean control quiet): PASS

6 issue(s) in 4 place(s). Screenshots: shots/<screen>__<size>.jpg (red: text cut; orange: lines cut; magenta: outside the window; yellow: out of its panel; cyan: overlap); sheets/<screen>.jpg.

## outside_window
- `/root/TaipeiRegion/Player_HUD/QuestHUD/QuestDisplay` "": past the window by left 0, top 0, right 130, bottom 0 px. Sizes: 1280x720_gui1.5, 1280x800_gui1.5. Screens: inventory.
- `/root/TaipeiRegion/Player_HUD/QuestHUD/QuestDisplay/VBoxContainer/Label` "Quests": past the window by left 0, top 0, right 130, bottom 0 px. Sizes: 1280x720_gui1.5, 1280x800_gui1.5. Screens: inventory.
## overlap
- `/root/TaipeiRegion/Player_HUD/InventoryInterface/EFTInventoryScreen/@MarginContainer@5256/Columns/Left/CarryPanel/@MarginContainer@5258/@VBoxContainer@5259/@Label@5260` "Carrying": overlaps /root/TaipeiRegion/Player_HUD/HintArea/HintPrompt/HBoxContainer/MarginContainer/HBoxContainer/HintText (425 px²). Sizes: 1280x720_gui1.5. Screens: inventory.
- `/root/TaipeiRegion/Player_HUD/InventoryInterface/EFTInventoryScreen/@MarginContainer@5256/Columns/Middle/InventoryUI/MarginContainer/VBoxContainer/Label` "Player Inventory": overlaps /root/TaipeiRegion/Player_HUD/HintArea/HintPrompt/HBoxContainer/MarginContainer/HBoxContainer/HintText (808 px²). Sizes: 1280x720_gui1.5. Screens: inventory.
