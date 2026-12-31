# Visual polish plan (before M3)

**Status:** COMPLETE (2026-12-10, D-091): WP-130 (0076), WP-131 (0077), WP-133 (0078), WP-132 (0079), WP-134 (0080) and WP-135 (0081). **Owner of taste:** the user. Every package ends with before/after screenshots from the same fixed views, and a short check by the user on their own PC (FPS on F3).

## Direction (the user, 2026-12-09)

**Almost normal, just after the outbreak.** The city has only just fallen: it should look lived-in and intact, not ruined. The horror is in the details:
- a scooter left running on its side;
- an open shop with nobody inside;
- a garbage truck still playing its tune on an empty street.

**Not hyper-realistic, but unmistakably Taiwanese.** Small, specific details catch the eye more than polygon counts.

**Night mood:** `documentation/design/references/night_mood/` (4 photos supplied by the user):
- a cold teal-cyan sky and haze, with white LED street lamps;
- against it, warm accents: red paper lanterns and lit shop interiors;
- pink, magenta and teal neon light boxes;
- wet asphalt that mirrors all of it;
- Taipei 101 lit above the alleys, fading into low cloud.

## What makes a Taipei street look like Taipei (research, 2026-12-09)

| Detail | What it is | Source |
|---|---|---|
| Iron window cages (鐵窗) | Barred cages over windows and balconies on almost every walk-up, painted in owners' colours, often full of plants. Older ones are decorative wrought iron; aluminium and stainless replaced them from the 1980s | NCCU Cultural Spotlight 2025; Taiwan Today 2020, 1987 |
| Arcades (騎樓) | Upper floors overhang the shopfronts, giving a covered pavement with columns every 3-4 m. In practice it is full of scooters, stalls and shop overflow, and pedestrians end up on the street | TaiwanPlus 2026; HRF report 1992; Taiwanese Tales |
| Rooftop additions (頂樓加蓋) | Corrugated-steel rooms on nearly every rooftop (mostly illegal) | The News Lens; Taiwan News |
| Rooftop water tanks | Stainless-steel tanks on the roofs, because buildings store their own water | Village Hiker; NTU study |
| Façade finishes | Tiled walls (二丁掛 brick-shaped tiles, small mosaic tiles), washed terrazzo (洗石子), patterned cement tiles; older tile patterns are now rare | Taiwan Panorama 2023 (tiles, lattices); Colossal 2024 (Pan Pan Hua) |
| Shop signs | Dense vertical signs (read top to bottom) and light boxes, many bright or flickering; Taipei has tried to regulate them since 1996 | Taiwan Panorama 2023; The City at Eye Level; Taiwan Review 1967 |
| Mailboxes | A pair of standing boxes: green for ordinary mail, red for express and airmail (colours fixed since 1973) | Taipei Times 2015 |
| Earth God shrines (土地公) | Tiny neighbourhood shrines, often doorless, at alley ends: incense, red lanterns, offerings | Taipei Times 2018, 2023; Taiwan News |
| Garbage trucks | Yellow trucks playing *Für Elise* or *A Maiden's Prayer*; neighbours gather with their bags in the late afternoon and evening | AFP / Malay Mail 2025; Taiwan Insight |
| Street lamps | Taipei replaced its sodium lamps with LEDs in 2017-2018: cool white light, not orange | LEDinside 2018 |
| Not in Xinyi | Neon betel-nut kiosks are a roadside sight outside the capital; they are banned within Taipei's city limits | Al Jazeera 2012; Taipei Times 2007 |

## Time of day (answer to "day, night or both?")

**Today:** the game has a full day/night system:
- dawn, day, dusk and night lighting;
- a moon and lit office windows;
- Taipei 101's weekday colours;
- infected that see less at night, and the flare gun.

But in story mode the sky is frozen at 11:00, while hunger, stores and sleep use their own 20-minute-day clock.

**Plan (WP-130):** one clock for everything, running in story mode.
- **Length:** a day lasts 48 real minutes (2 per in-game hour), so a 45-60 minute session sees a full cycle. Survival rates are rescaled, so hunger and thirst drain at about the same real-time pace as now.
- **Start:** a new story opens at 16:30, so the first session runs into dusk and the first night.
- **Sleep:** sleeping skips to morning, as now.
- **Night gameplay:** what already exists, plus darkness that matters (lamps, signs and shop lights are where you can see), and the risk of moving between them.
- **Power at night (proposed, the user to confirm):** the grid still works patchily, because the outbreak only just happened.
  - Street lamps and many signs are on, some flicker, and some blocks are dark.
  - The stores in the slice have lost power (a tripped feeder), which keeps the generator gameplay.

## Work packages (in order)

| WP | What | Needs from the user |
|---|---|---|
| **WP-130** Time of day and lighting | One clock in story mode (above). <br>**Bounce light:** SDFGI on High, SSIL on Medium, sky ambient on Low, so shadows are no longer black. <br>**Looks per time of day:** humid warm day, golden dusk, teal night with cool LED lamps, warm interiors and lanterns, lit neon signs. <br>**Atmosphere:** volumetric haze, exposure and colour grading. <br>**Settings:** a Graphics quality option (Low / Medium / High) | Check on their PC: looks and FPS |
| **WP-131** Wet streets and rain | Weather states (clear, overcast, rain): a wet-road look with lower roughness, puddles and reflections, rain and drips, darker wet walls | – |
| **WP-132** Taiwanese materials | Tileable textures generated by a script in the repo: 二丁掛 tiles, mosaic tiles, washed terrazzo, painted plaster, concrete, corrugated metal, patched asphalt, arcade floor tiles, stainless steel. Each has colour, normal and roughness maps, applied to the generated buildings by triplanar mapping, with water-streak grime | Optional: a CC0 texture pack from ambientCG (much better quality) |
| **WP-133** Street-detail kit | Iron window cages with potted plants; rooftop additions and water tanks; arcade columns and ceilings; dense vertical signs and light boxes; AC units with drip stains; red and green mailboxes; an Earth God shrine with lanterns; red lanterns at food stalls; laundry poles; blue street plates; traffic mirrors; green pedestrian lanes | – |
| **WP-134** "Just happened" dressing | Pull back the WP-037 outbreak dressing (fewer shutters, rubbish and warnings). Add fresh signs of panic: fallen scooters, open doors, a dropped bubble tea, a yellow garbage truck abandoned mid-route still playing *Für Elise* (our own recording of the public-domain piece; a noise source that draws infected) | – |
| **WP-135** Hero models | A real car, scooters and trees (the current ones are boxes); the infected | Models: CC0 found on GitHub, or supplied by the user |

## Limits
- **No real GPU here:** screenshots come from a software renderer (correct for composition, colour and lighting; nothing about speed). Every package needs the user's look and FPS check (KI-004).
- **Asset sites blocked:** Poly Haven and ambientCG cannot be reached from this machine. Textures are generated in the repo (WP-132) unless the user uploads a pack.
- **Performance:** the draw-call budget (2,000 per view) still applies. New detail uses merged meshes and MultiMesh, as WP-037 does.

## The approved look (Gate B, WP-167, D-277)

**Approved by the owner from pictures on 2026-12-24:** the people (D-267) and the streets (the sample lane, before and after: `documentation/progress/evidence/cp0249/streets_sample_lane_before_after.jpg`). The owner's eight photographs of real streets set the target; the owner's words: "take great care on the details".

**Streets**
- **Walls:** small tiles (grey, white, cream, brown, oxblood, pink, sand, green), plaster or bare concrete, at true size, with dark streaks under every ledge and at each storey. Corrugated sheet over wet gables. No wall is one flat colour, and no two neighbours are alike.
- **Fronts:** caged windows and balconies, washing, awnings, air conditioners with their pipes, sheet-metal sheds and tanks on the roofs, cables in bundles, meters, letter boxes, plants in pots.
- **Ground floors:** arcades 3 m deep with scooters in them, roller shutters (some rusty, some half up), glass shop fronts, red paper, notices.
- **Signs:** many, close together, upright ones out over the lane; every shop and brand is invented; brush, round and square typefaces. Real names only for places and roads.
- **Ground:** patched asphalt with worn paint, gratings, manholes, green pavements, red lines, scooter boxes at the lights.
- **Each district its own:** see the heads of the region scripts (Tamsui's brick arcades, Keelung's port and wooded hills, Songshan's airport, the new district north of the tower).

**Rooms:** lower walls painted green or with a dado, tiled floors with dirt in the joints, ceiling panels with some missing, furniture people used and left in a hurry.

**People:** adults of ordinary proportions, rounded, each with their own face, hair and clothes; the infected keep the silhouettes that tell them apart.

**Light:** humid and slightly hazy by day; teal night with cool lamps, a few lit windows and burning signs, long dark stretches between; rain darkens walls and puts water on the pavement.

**Rules for new work**
- Build from `StreetKit` and `RoomKit`; a new thing is a part in `tools/assets/street`, not a box in a region script.
- Look at it from the street, from the roof and from the road outside the district, by day, at night and in rain.
- A wall that looks on a road gets a front (`StreetKit.corner`), never bare concrete.
- After changing a row of `CityStamps`, photograph the rows again (`tools/assets/city`).
