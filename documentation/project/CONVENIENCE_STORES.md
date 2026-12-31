# Convenience stores – design and brand plan

**Purpose:** how convenience stores work in Escape from Taiwan: the two fictional chains (7GO and FamiWay), what the player can do in a store, how stores change during the outbreak, the modular store kit, and the work packages that build it all.

**Source:** the user's concept document "7GO and FamiWay" (2026-12-05) and the direction that convenience stores play a large part in the game. In Taiwan you can do almost anything at a convenience store, and the game should play into that (WP-112, D-027).

**Labels:**
- **[DIRECTION]** – from the user.
- **[PROPOSED]** – a design proposal, to be confirmed through play-testing or by the user.
- **[OPEN]** – undecided.

---

## 1. Role in the game [DIRECTION]

Convenience stores are a core location type, found throughout every region, as they are in real Taiwan. They serve two purposes:

1. **Where you stock up:** food, drinks, medicine, household goods and parcels.
2. **Where you get things done:** the kiosk, parcels, ATM, coffee, microwave and seating.

The player should recognise each chain at a glance without the stores being copies of real ones.

**[PROPOSED] In the outbreak**, the everyday services become survival tools:
- The kiosk prints maps and emergency notices.
- The parcel counter becomes a storage network.
- A cleared and powered store becomes an outpost.
- The microwave's beep can bring the infected running.

## 2. The two chains

### 2.1 7GO [DIRECTION]

| | |
|---|---|
| Slogan | "Go Anytime. Go Anywhere." |
| Personality | Fast, modern, accessible, everywhere |
| Colours | Forest green, orange, red, white |
| Type | Urban convenience store |
| Locations | Taipei streets, residential neighbourhoods, metro areas, petrol stations |
| Exterior | Single-storey storefront, 8–12 m wide, 12–18 m deep, 3.5–4.5 m high. Full-width automatic sliding glass doors, floor-to-ceiling glass and an illuminated 7GO sign. Horizontal green/orange/red stripes on white or light-grey walls. Window posters, a red-and-green opening-hours sign, a rubbish and recycling station, 2–4 scooter spaces, AC units on the roof or rear wall, and a covered front area where people park, eat and wait |
| Interior | Entrance with baskets and promotions. Drinks fridges on the left wall; chilled and frozen food on the rear wall; snacks, noodles and household goods on the right wall. Checkout at the front, microwave and hot food in a rear corner, a coffee station, small window seating and a back room. Bright white ceiling panels, white tiles, dense shelving, hanging promo signs, digital adverts and self-service coffee |
| Stock | Green tea, milk tea, bottled coffee, fruit drinks, water; instant and cup noodles, soup packets, rice meals, snacks; bento, onigiri, sandwiches, tea eggs, salads; coffee, hot dogs, fish balls, roasted sweet potatoes, heated meals |

### 2.2 FamiWay [DIRECTION]

| | |
|---|---|
| Slogan | "Your Everyday Stop." |
| Personality | Friendly, comfortable, neighbourhood-focused; warmer and more relaxed than 7GO |
| Colours | Blue, green, white |
| Type | Neighbourhood convenience store |
| Locations | Residential streets, apartment districts, suburbs, smaller commercial areas |
| Exterior | Single-storey retail unit, 7–11 m wide, 10–16 m deep, 3.5–4 m high. Automatic sliding doors and a large glass storefront with visible shelves. A rectangular blue-and-green illuminated sign, blue/green bands on white walls and a blue/green awning. Seasonal posters, small sidewalk seating, blue bins and scooter parking |
| Interior | Promotions at the entrance. Drinks on the left wall; chilled food and desserts on the rear wall; snacks and household goods on the right. Checkout at the front with coffee and hot drinks beside the counter. Central aisle of seasonal shelves, a self-service kiosk in a rear corner, window seating and a staff room with storage. White tiles, a white ceiling with blue accent panels and blue/green shelf labels. Bright dessert fridges, friendly graphics, and softer lighting than 7GO |
| Stock | Puddings, cakes, jelly cups, ice cream, pastries; bento, onigiri, sandwiches, pasta, salads; fresh coffee, milk tea, fruit tea, bottled and seasonal drinks. Services: parcels, bills, tickets, ATM, digital kiosk |

### 2.3 How the chains differ

The table combines the user's comparison with the proposed gameplay effect of each difference.

| Feature | 7GO | FamiWay | Gameplay effect [PROPOSED] |
|---|---|---|---|
| Colours | Green/orange/red | Blue/green/white | Read at a glance from the street |
| Atmosphere | Fast-paced | Relaxed | – |
| Lighting | Bright white | Soft white | A powered 7GO is visible from further away (lights attract infected at night) |
| Shelving | Dense, compact | More open | 7GO: more loot spots but cramped fights; FamiWay: easier to move and fight |
| Food focus | Hot meals, noodles | Desserts, fresh meals | 7GO: more filling, long-lasting food; FamiWay: better fresh food that spoils sooner |
| Seating | Minimal | More | FamiWay makes a better outpost (rest bonus) |
| Signage | Bold, energetic | Friendly, clean | – |
| Kiosk | Basic services | Prominent kiosk | FamiWay kiosks offer more services (section 3) |
| Exterior | Bold stripes | Blue/green awning | – |

### 2.4 Brand rules [PROPOSED]

- **Original identity:** both chains are fictional (D-013). Their logos, wordmarks, door chimes, mascots and product names are original designs made for this game.
  - The 7GO logo is not a stylised "7-ELEVEn". FamiWay's bands and awning do not copy any real chain's stripe pattern.
  - Each chain gets its own original door-chime melody.
- **Legal check:** both names and colour schemes deliberately echo real Taiwanese chains. Before release, WP-100 (licence and legal audit) checks the final logos and names. If needed, it can change the names without touching gameplay: brands are data (`StoreBrand` resources, section 5).
- **Products:** invented brand names (for example "Jade Leaf green tea", "Formosa Milk Tea", "Uncle Lin's beef noodles"). No real product packaging.
- **Language:** signage is bilingual Chinese/English where text appears. Brand textures have the Chinese baked in (WP-113, D-035); dynamic in-game text still needs a CJK font (KI-028).

## 3. What the player can do in a store [PROPOSED]

| Real-world service | Outbreak version | System | WP | Milestone |
|---|---|---|---|---|
| Shelves, fridges, back room | Scavenging with chain-specific loot tables; the back room holds bulk stock but is often blocked | Loot (WP-015) | WP-033 | M1 |
| Taiwanese food and drinks | Consumables with distinct effects (section 6) | Items, survival | WP-033 data, WP-028 | M1 |
| Power | A breaker in the back room restores lights, fridges, doors and appliances. It may need fuel for a backup generator or a working district grid | Store power | WP-115 | M2 |
| Fridges | Without power, fresh food spoils over in-game days; with power, it stays fresh | Store power, survival | WP-115 | M2 |
| Microwave | Heats bento and frozen meals for better effects. The 30-second countdown ends with a loud beep (noise event) – a tense, risky choice | Appliances, noise | WP-115 | M2 |
| Coffee machine | Coffee reduces fatigue and boosts stamina for a while | Appliances, fatigue | WP-115 | M2 |
| Hot food station | Tea eggs, fish balls and sweet potatoes keep warm once powered; small, quick heals | Appliances | WP-115 | M2 |
| Hot-water dispenser | Instant noodles need hot water to give their full benefit (dry noodles give less) | Appliances, items | WP-115 | M2 |
| Automatic sliding doors | Unpowered, they are stuck: pry them open (slow) or smash the glass (loud). Powered, they open by themselves and play the chain's chime, which infected hear. The player can switch them to manual | Doors, noise | WP-115 | M2 |
| Kiosk (7GO "GO Station", FamiWay "FamiWay Hub") | Runs on an emergency network once powered. Prints district maps (reveals the map), emergency broadcasts and news (lore), and the survivor request board (side missions). It also prints transport passes and tickets – items needed for some escape routes | Kiosk | WP-116 | M2 |
| Parcel pickup | Parcel shelves hold random goods; tracking slips found in the world point to specific parcels (small quests) | Parcels | WP-117 | M3 |
| Parcel delivery | **Parcel network:** send items from one restored store to another – shared storage between outposts and regions | Parcels | WP-117 | M3 |
| Seating, meeting place | **Outposts:** clear a store, restore its power and secure its doors to make it an outpost with a save point, rest, parcel-network storage and fast travel between outposts | Outposts | WP-118 | M3 |
| ATM | Cash is worth something to survivor traders. Breaking into an ATM is very loud; with power and a bank card, it can be used quietly | Trading | WP-119 | M3 |
| Loyalty points and collectible campaigns | Receipts give points, redeemed at the kiosk for supplies. Collectible magnet/sticker sets (a famous Taiwanese convenience-store habit) unlock rewards | Collectibles | WP-119 | M3 |
| Cashier | Some stores are run by a surviving clerk: traders, quest givers, rumours | Survivors, trading | WP-120 | M3 |
| Bill payment | Not used in the outbreak, apart from lore (bills from the last days) | – | – | – |

**Rules:**
- Free roam (D-024) has no spawns.
- Store systems still work in free roam, for testing.

## 4. Stores during the outbreak [PROPOSED]

**Every store instance has a state:**
- **Loot level:** untouched, partly looted or stripped.
- **Damage:** intact, broken glass, barricaded or burnt out.
- **Power:** off, backup or on.
- **Occupants:** none, infected inside or a survivor clerk.
- **Outpost status:** not claimed or claimed.

**The state is saved per store.** Story beats can set it, for example the "last night shift" store in Act 1.

**Dangers:**
- Infected staff and customers trapped inside.
- Narrow aisles.
- Glass fronts that let infected see the player inside when the lights are on.
- Noisy appliances.

## 5. Modular store kit [DIRECTION: one kit for both chains; build two reference stores first, then variants]

The kit is procedural, like the Taipei 101 level: it uses generators with MeshKit-style code and real-world dimensions. Brand appearance comes from a `StoreBrand` resource covering colours, materials, sign, stripe or awning style, chime, shelf labels and loot-table weights. One layout generator then builds either chain.

**Suggested component sizes (the user's game-art measurements, not real store specifications):**

| Component | Size |
|---|---|
| Wall module | 2 m × 3.5 m |
| Glass window module | 2 m × 2.5 m |
| Entrance doors | 2 m × 2.4 m |
| Product shelf | 1 m × 0.4 m × 1.8 m |
| Refrigerated cabinet | 1.2 m × 0.75 m × 2 m |
| Checkout counter | 2.5 m × 0.8 m × 1 m |
| Dining table | 0.8 m × 0.8 m |
| Ceiling height | 3.2–3.5 m |

**Asset checklist (the user's list; P = procedural, C = CC0 model through the asset catalog, T = generated texture/label):**

- **Exterior:**
  - building shell P;
  - illuminated signs P+T;
  - glass storefront and automatic sliding doors P;
  - wall stripes and decals P+T;
  - poster boards T;
  - awning P;
  - scooter parking (scooters C);
  - rubbish bins C/P;
  - AC units P;
  - outdoor lights P;
  - store-hours sign T.
- **Interior:**
  - floor and ceiling modules and LED ceiling lights P;
  - checkout counter and cash register P/C;
  - shelving and drinks/frozen cabinets P;
  - microwave station, coffee machine, hot-food display, kiosk and ATM P/C;
  - tables and chairs C;
  - promo stands P+T;
  - storage room and staff door P.
- **Products:**
  - bottles and cans, noodle packs, snack bags, bento, onigiri, sandwiches, desserts, coffee cups, paper bags, baskets, cleaning and household products.
  - Shelf fill uses MultiMesh product blocks with label textures (performance). Lootable items are separate pickups.
- **Environment:**
  - customers and cashier (humanoids from WP-006, mostly as infected);
  - parcels, banners, price labels, ad screens and recycling bins.

**Variants (from the user's list):**

| Variant | Description | Where |
|---|---|---|
| Downtown | Large store with an extensive glass front | Xinyi, central Taipei |
| Residential | Small store with outdoor seating | Xinyi South, New Taipei lanes |
| Night market | Narrow store with heavy promotional signage | Night markets |
| Suburban | Larger store with more parking | New Taipei |
| Harbour | Compact store with fishing and travel goods, early opening | Keelung harbour front, north-coast ports (D-104 replaced the rural roadside store) |

**Reference stores:**
1. **FamiWay, residential** – in Xinyi South, the MVP store (WP-033).
2. **7GO, downtown** – on the Xinyi Rd street front of Xinyi South (WP-114, Vertical Slice).

Variants follow per region (WP-114 EPIC, M3).

## 6. Store items [PROPOSED; values are placeholders until play-tested]

| Item | Chain focus | Effect |
|---|---|---|
| Bottled water | Both | Thirst++ |
| Green tea / milk tea / fruit tea | Both (milk/fruit tea: FamiWay) | Thirst+, small mood/stamina; milk tea spoils |
| Bottled coffee / fresh coffee | 7GO / FamiWay | Thirst+, fatigue− |
| Instant / cup noodles | 7GO | Hunger++ with hot water; hunger+ dry; long shelf life |
| Soup packet | 7GO | Small hunger/thirst; needs hot water |
| Rice meal / bento | Both | Hunger+++; heated = bonus; spoils without power |
| Onigiri / sandwich | Both | Hunger+; quick to eat; spoils |
| Tea eggs | 7GO | Hunger+, small heal; from the hot station |
| Fish balls / hot dog / sweet potato | 7GO | Hunger+, small heal; powered hot station |
| Pudding / cake / jelly / ice cream | FamiWay | Small hunger; morale-style bonus (stamina regeneration); ice cream melts without power |
| Pasta / salad | FamiWay | Hunger++; spoils fast |
| Household: tape, batteries, lighter, butane canister, umbrella, cleaning products, first-aid plasters, painkillers | Both | Crafting materials, light (batteries), throwable (butane), basic medicine |
| Parcels | Both (more at FamiWay) | Random loot or quest items |
| Receipts / collectible magnets | Both | Points and collectibles (WP-119) |

The MVP store (WP-033) uses a subset: water, tea, noodles, bento, onigiri, tea eggs, pudding, plasters, painkillers, batteries, tape and butane.

## 7. Story hooks [OPEN – for the narrative bible, WP-069]

- **Prologue proposal:** the protagonist works the **night shift at the Xinyi South FamiWay**. This is a natural tutorial (stocking shelves, the kiosk, the microwave, a parcel pickup) on the last normal night. The outbreak then reaches the store, and the safehouse is the protagonist's apartment upstairs or nearby.
- **Lore:** kiosk news archives can tell the story of the outbreak and of Penglai Biomedical (D-025). They can also show evacuation notices for each region.

## 8. Work packages

| WP | Title | Milestone |
|---|---|---|
| WP-112 | This plan revision | M0 (complete) |
| WP-113 | Store brand kit: 7GO and FamiWay identity as data (`StoreBrand`), original logos and signage textures, colour and material sets, chimes | M1 |
| WP-033 | Modular convenience-store kit and the FamiWay Xinyi South store, with loot and store item data | M1 |
| WP-114 | 7GO downtown reference store and store variants (EPIC) | M2 / M3 |
| WP-115 | Store power and appliances (breaker, lights, fridges and spoilage, microwave, coffee, hot food, hot water, automatic doors with chimes) | M2 |
| WP-116 | Store kiosk services | M2 |
| WP-117 | Parcels and the parcel network | M3 |
| WP-118 | Store outposts | M3 |
| WP-119 | ATM, cash, loyalty points and collectible campaigns | M3 |
| WP-120 | Survivor clerks (store traders) | M3 |

Phase: **P30 Convenience stores**. WP-113 and WP-033 belong to the MVP path (P8).
