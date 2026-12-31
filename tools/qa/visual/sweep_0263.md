# The sweep of checkpoint 0263: what still looks blocky (WP-224)

Looked at: every daytime picture of places.json and of the grid in all five regions, all 650 street and room parts one by one
(parts_catalog.gd), the vehicles and weapons (turntable.gd), the store goods, the menus. Night and rain: only some of the pictures. Measured:
shape_dump.gd with shape_report.py (regions), parts_measure.py (model files). Pictures at 640x360 make shutters look wavy and seams dashed: judge such
lines at 1920x1080 only.
Not looked at: movement (nothing was filmed), most of Taipei 101's floors, the people and powers anew (they are WP-222's and WP-223's).

## Measured
- Corners over 3 pixels at the nearest a person stands: 292 of 650 street and room parts (over 6 pixels: 141), 1 of 143 items (the crowbar),
  all 25 vehicle files (24 over 6 pixels).
- All parts share one material (assets/street/part.gdshader): one grime picture, one roughness a vertex, no grain, weave or label.

## To do, in this order
1. Faults: 29 blocks of the painted skyline (taipei101/site/backdrop_builder.gd, _far_city) stand inside Taipei's map (x and z within 698 m),
   through roads and houses, e.g. at (-526, 503), (-512, -521); the roof plant of a neighbour stands in the clinic on the ground floor
   (-104, 123) and its store room; a window cage, a drainpipe and pots show in the back room of the harbour 7GO in Keelung; vines come through
   the walls of kl_hill_kitchen and kl_step_house; a striped power pole stands in the classroom of the school in Zhonghe South; the hatchback's rear corner is torn (paint over the lamp and the window).
2. Trees, hedges, bushes, pot plants, vines, weeds, grass, hillsides.
3. Shops: shelf_goods (369 copies of one shelf, eight-sided bottles without labels), counter_glass, shelf_tools; other goods for each trade.
4. Materials for the parts (wood, bamboo, steel, enamel, plastic, cloth, china, paper) and rounder round things.
5. Vehicles: glass one sees into, straight seams, lorry bodies, the red container of Zhonghe.
6. Rooms too big for their furniture (lab, hospital, shelter, port hall), bare plazas and quays, road paint in Taipei's main roads and car parks,
   manhole covers on pale plates.
7. Menus: small type, plain lists; "Pre-alpha v0.1.0" under the title.

## Good as they are
Items in the hand, convenience stores' goods, the lanes' fronts, the metro.
