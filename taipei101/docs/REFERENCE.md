# Taipei 101 – reference data: verified vs estimated

Every dimension in the scene comes from `taipei101/core/t101_spec.gd`, `t101_site_layout.gd` and
`elevators/t101_lift_plan.gd`. In those files each constant carries a tag:

- **V (verified)**: taken from a published source (listed at the end).
- **E (estimated)**: not published, or only roughly. These values were chosen to agree with the
  verified ones and with photographs, and are documented so they can be corrected later.

Coordinates: the origin is the tower centre at 1F floor level. +X is east and −Z is north; 1 unit is 1 m.

## Tower form

| Item | Value | Status |
|---|---|---|
| Height to spire tip | 509.2 m | V |
| Architectural height | 508 m | V |
| Roof | 449.2 m | V |
| Highest occupied floor (101F) | 438 m | V |
| Storeys | 101 above ground, 5 below | V |
| Typical storey height | 4.2 m | V |
| Retail storey height (B1–5F, podium) | 6.3 m | V |
| Base section | 25–26 storeys, faces lean inward about 5° | V |
| Modules | 8 modules of 8 storeys; faces flare outward 7°; up to level 90 | V |
| Module footprint at its base | 45.9 × 45.9 m | V |
| Corner notches (double-notched square plan) | 7.5 % of half-width | E |
| Mechanical floor at the top of each module | +1.9 m extra height, placed so that 89F lands at 382 m | E (height V) |
| 89F indoor observatory level | 382 m | V |
| 91F outdoor observatory level | 391.8 m | V |
| Top section half-width (91F–95F) | 12.6 m; setback to 11.7 m at 96F; 11.0 m at 101F | E |
| Skyline 460 terrace | 451 m (the name refers to height above sea level) | E (name V) |
| Ruyi ornaments | about 8 m tall, on each module | V (size), E (placement) |
| Coins at the base, one per face | 9.2 m diameter | E (motif V) |
| Dragon-head fins at the module corners | stylised | E |
| Curtain-wall glass | blue-green, double-glazed | V (colour), E (shader values) |

## Structure and core

| Item | Value | Status |
|---|---|---|
| Central core | 22.5 m square | V |
| Megacolumns | 2 per face, 22.5 m apart | V |
| Megacolumn size and setback | 2.6 m tapering to 1.4 m | E |
| Core layout (shaft bands, stairs, services) | 3 m shaft band inside each face, 6 slots per face | E |

## Uses by floor

| Floors | Use | Status |
|---|---|---|
| B2–B5 | Parking (about 1,839 spaces in the real building) | V |
| B1–5F | Taipei 101 Mall (food court on B1) | V |
| 1F | Office lobby | V |
| 5F | Observatory entrance and tickets | V |
| 6F–33F, 37F–57F, 61F–84F | Offices (low, mid and high zones) | V (zones) |
| 35F (and 36F) | Sky lobby for the mid zone; 36F conference centre | V (layout E) |
| 59F–60F | Sky lobby for the high zone | V |
| 34, 42, 50, 58, 66, 74, 82 | Mechanical (top of each module), not public | V/E |
| 85F–86F | Restaurants (invented names) | V (use) |
| 87F–92F | Tuned mass damper | V |
| 88F | Damper viewing, shops, exit lifts | V (layout E) |
| 89F | Indoor observatory | V |
| 91F | Outdoor observatory | V |
| 92F–100F | Communications and plant, not public | V/E |
| 101F / 101RF | VIP level; Skyline 460 roof terrace | V (use), E (layout) |

## Lifts (`elevators/t101_lift_plan.gd`)

| Item | Value | Status |
|---|---|---|
| Observatory lifts, 5F → 89F | 1,010 m/min (16.83 m/s), about 37 s | V |
| Ride time in the game | 36.5 s (acceleration 1.1 m/s², chosen to match) | E |
| Exit from 88F back to 5F | separate lift (O2) | V |
| Number of lifts in the tower | 61, some double-deck | V |
| Lifts modelled | 20 public lifts plus one service lift, one shaft per bank | E |
| Shuttles 1F → 35F, 1F → 59F | single-deck, 10 m/s (real ones are double-deck) | E |
| Local lifts | 6 m/s; low zone 6–33F, mid 35–57F, high 59–84F; banks stacked in the same shafts | E |
| Restaurant lift R1 (1F, 85F, 86F), upper lift U1 (89F, 91F, 101F), mall/parking lifts P1–P2 (B5–5F) | | E |

## Tuned mass damper (`interiors/t101_damper.gd`)

| Item | Value | Status |
|---|---|---|
| Mass | 660 t | V |
| Diameter | 5.5 m | V |
| Plates | 41, about 12.5 cm each | V |
| Cables | 92 (drawn as 8 groups of 3 strands) | V (count), E (grouping) |
| Suspended | from 92F down to 87F | V |
| Maximum swing | 1.5 m | V |
| Viscous dampers, bumper ring, top frame | 8 dampers, ring at r 2.4 m | E |
| Sway period | 7 s; amplitude by wind setting (calm 2 cm … typhoon 1.2 m) | E |

## Lighting

| Item | Value | Status |
|---|---|---|
| Colour of the day (shown on the crown and spire) | Mon red, Tue orange, Wed yellow, Thu green, Fri blue, Sat indigo, Sun violet | V |
| Warm floodlighting of the modules | gold-white wash from each module deck | E |
| Time-of-day presets | dawn 06:06, day 11:00, dusk 17:54, night 21:30 | E |

## Surroundings (`core/t101_site_layout.gd`)

| Item | Value | Status |
|---|---|---|
| Taipei 101 position | 25.0336417 N, 121.5648861 E | V |
| Block | north of Xinyi Rd Sec. 5, between Shifu Rd (west) and Songzhi Rd (east), Songshou Rd to the north | V |
| Road centrelines, widths, lane counts | | E |
| Taipei Nan Shan Plaza | 272 m, 48 floors, north-east | V (position, height), E (massing) |
| TWTC Exhibition Hall 1 and its 2F skybridge to the mall | | V (position, link), E (form) |
| TWTC International Trade Building | 142.9 m, 34 floors | V (position, height) |
| Grand Hyatt Taipei | 104 m, 27 floors | V (position, height) |
| Taipei International Convention Center | | V (position), E (form) |
| Elephant Mountain to the east-south-east; surrounding hills | | V (direction), E (shape) |
| Generic city blocks, far city, trees, lamps, traffic | procedural | E |
| Shop, restaurant and tenant names | invented; no real brands | (deliberate) |

## Sources

- Wikipedia, "Taipei 101" – heights, storeys, structure (core, megacolumns), modules, damper,
  lifts, uses by floor, coordinates: https://en.wikipedia.org/wiki/Taipei_101
- CTBUH Skyscraper Center, "Taipei 101" – heights and floor data: https://www.skyscrapercenter.com/building/taipei-101/117
- Taipei 101 Observatory (official) – observatory levels, lift speed and time, damper, 91F, Skyline 460:
  https://www.taipei-101.com.tw/en/observatory
- Taiwan News, 2021 – the colour of the day on the tower's spire (Monday red … Sunday violet):
  https://www.taiwannews.com.tw/en/news/4277789
- Taipei Travel audio guide – nightly rainbow colours by weekday: https://travel.taipei/en/media/audio-guide/details/62
- Wikipedia articles on Taipei Nan Shan Plaza, Taipei World Trade Center, Grand Hyatt Taipei and the
  Taipei International Convention Center – positions and heights of the neighbours.
