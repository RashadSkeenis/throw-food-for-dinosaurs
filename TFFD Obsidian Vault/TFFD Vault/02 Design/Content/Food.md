---
tags: [design, content, economy]
---
# Food (bought once, equipped, unlimited throws)
Columns = the zone's 5 rarity slots ([[Rarity Ladder]]). Prices (Nov 22): each jump bigger than the last. In `Animals.FoodPrices`; tune Dec 17. Shop = Script 5a, Fri Nov 27. Food is mainly a luck factor for catching better rarities

| # | Food | Price | S1 | S2 | S3 | S4 | S5 |
|---|---|---|---|---|---|---|---|
| 1 | Orange (was "Leaf", changed Nov 27) | Free | 80% | 18% | 2% | 0% | 0% |
| 2 | Apple | $50 | 70% | 24% | 5% | 1% | 0% |
| 3 | Baguette (was "Bread", renamed Nov 27) | $750 | 60% | 28% | 9% | 2.5% | 0.5% |
| 4 | Watermelon | $15K | 50% | 30% | 14% | 5% | 1% |
| 5 | Steak | $450K | 40% | 32% | 18% | 8% | 2% |
| 6 | Giant Drumstick 🍗 | $20M | 30% | 32% | 24% | 11% | 3% |
| 7 | Golden Burger | $1.5B | 20% | 30% | 30% | 15% | 5% |
| 8 | Rainbow Cake | $200B | 12% | 28% | 34% | 19% | 7% |
| 9 | Lava Pizza | $45T | 6% | 24% | 36% | 24% | 10% |
| 10 | Cosmic Cookie | $15Qd | 2% | 18% | 36% | 30% | 14% |

Secrets roll separately (~0.01%, boosted by Lucky Throw). Capped by [[Zone Thirds]].
Compare: [[TFFA Numbers#Food prices]]

## Food Shop — built Nov 27 (Script 5a)
- **Server** `src/server/Shop.server.lua`: remotes `BuyFood(name)`, `EquipFood(name)`, `ShopResult(ok, msg)`. Foods are bought **in order** (must own the one before), server checks cash, adds to `player.OwnedFoods` (BoolValues), auto-equips. Rate limit 0.3 s. Adds a `ShopPrompt` (ProximityPrompt) to `Map.FoodShopAreaSign`.
- **Saving** `DataSave.server.lua`: `OwnedFoods` list + `EquippedFood`; Orange always owned; old names Leaf→Orange, Bread→Baguette.
- **Screen** `src/client/ShopClient.client.lua` (`ShopUI`): 🧺 **Shop** dark-frame button on the left above Music (`ShopUI.ShopButton`); window copies the user's reference — magenta striped header, "Food Shop" title, red X (`Window.Close`), sideways-scrolling cards (`Window.Cards.<Food>`): name, "Big dino chance: X%" (slots 3–5), spinning placeholder food, "Tier N" pill, button (`Action`) = price / EQUIP / EQUIPPED. Foods after the next one show **"???"** with a black silhouette.
- **v2 (user: "copy this exact style"):** restyled 1:1 after the reference — dark window, magenta header with diagonal stripes on the right + dark line under it, huge white title with thick black outline, red gradient square ✕, big cards (380×590, ~3 visible) coloured by **food rarity** with soft vertical stripes, big outlined name + rarity word, dark "Tier N" pill (lime text), orange gradient price pill (EQUIP green / EQUIPPED grey / 🔒 locked). Food rarity is a draft in `Animals.FoodRarity` (Orange/Apple Common, Baguette/Watermelon Uncommon, Steak/Drumstick Rare, Golden Burger Epic, Rainbow Cake Legendary, Lava Pizza Mythic, Cosmic Cookie Godly).
- **Looks:** ✅ **real models swapped in (Nov 27)** via `src/shared/FoodVisual.luau` (Clone / MakeLoose / Place / WeldTo):
  - **Thrown + landed food** (`Throw.server.lua`): the landed food is an invisible box sized to the model (what the dinos eat / wobble) with the model welded on; it appears when the flight arrives. `FoodThrown` now also sends `name`.
  - **Flying food** (`ThrowClient`): each screen flies the food's model on an invisible box.
  - **Food in hand** (`ThrowClient`): the model shrunk so its longest side is `HAND_FOOD_SIZE` = 1.3 studs; hidden mid-swing with `setHandVisible`.
  - **Shop cards** (`ShopClient`): the model spins in the card; locked "???" foods turn into a black silhouette (`TrueColor` attribute restores colours).
  - `Animals.FoodLooks` blocks are now only a **fallback** if a model is missing.
  - Playtested Nov 27: shop, hand, flight, landing wobble and catch all work, no errors. (Test catches undone.)

## Food models (user's picks, Nov 27)
Built **one at a time, models first**, then the shop. The user answers each food's look questions before it is built and sees a picture after.
- **Style:** blocky Parts with real studs, like the dinos ([[Dino Model Style]]). Shop look reference: [[TFFA Screens and Menus#Food Shop]].
- **Effects:** simple ones now on the fancy foods (e.g. sparkles on Golden Burger, glow on Lava Pizza, shimmer on Cosmic Cookie).
- **Thrown size:** same as now (about a dino's head).
- Reference pictures: only the models that went well are kept in `assets/references/food/` (approved Orange + Baby T-Rex, Apple, in-game shots) plus the TFFA style sheets and the Food Shop UI reference. The old concept pictures (01 Leaf … 10 Cosmic Cookie), the Baguette tests and the v3 test sheets were deleted Nov 27.

### ⭐ Food concept sheet (user: "I like this", Nov 27) — main look reference for all 10
The user pasted a sheet of all 10 foods as chunky studded blocks (save it as `assets/references/food/00 Food Concept Sheet (LIKED).png` and embed here). It sets each food's **shape, colours and layout**; the studs/scale still follow the approved Orange + Baby T-Rex style (1-stud blocks, `SurfaceType.Studs`, `ScaleTo(0.55)`). What the sheet shows:
1. **Orange** — round stepped orange ball, small green nub on top. (The sheet has a light shine patch; **the user removed it Nov 27 — no shine on the Orange.**)
2. **Apple** — red ball, wider top with dip, brown stem, green leaf stepping up and out to the side, small lighter-red shine.
3. **Baguette** — long golden loaf, rounded ends a bit darker, **3 slanted darker-brown score marks** across the top.
4. **Watermelon** — standing half-slice: red flesh with **black seeds scattered** on the face, pale green band, dark green rind round the curved edge.
5. **Steak** — wide flat dark-red slab, darker brown edges, a **cream fat strip** curving across the top.
6. **Giant Drumstick** — big rounded orange-brown meat end, **cream bone** sticking up diagonally with a knobbly tip.
7. **Golden Burger** — tall: golden top bun with a couple of light seeds, green lettuce, yellow cheese, dark-brown patty, red tomato, golden bottom bun.
8. **Rainbow Cake** — triangular wedge standing up: layers top-down **red, orange, yellow, green, blue, purple**, white frosting on top and on the back, **pink cube** on top.
9. **Lava Pizza** — round and flat, raised **brown crust rim**, chunky red/orange/yellow topping blocks inside.
10. **Cosmic Cookie** — round flat cookie in purple/dark-blue, **plus-shaped decorations** in yellow, pink and cyan on top.

### 🔁 NEW APPROACH (user, Nov 27 — overrides the cube-grid method below)
User was unhappy with the cube versions: **"why are we just using the same blocks and meshing them together? WHY CAN'T WE USE DIFFERENT SIZES? AND WHY ARE THEY ALL CUBES"** and **"why is the burger just one layer with different colours???"** → **"rebuild everything with what I've said"**.
- Foods are now built **straight in Studio from Parts of different sizes + WedgeParts / CornerWedgeParts** (like TFFA's Cheese wedge), not from a grid of same-size cubes. The Blender → JSON cube step is **dropped for foods** (user's instruction overrides the old "Blender first" rule for food).
- Every piece is its own part with its own size/thickness: e.g. burger = big domed top bun, patty sticking out past the buns, thin cheese with corners hanging down, lettuce poking out, short bottom bun.
- Sizes in whole studs where possible (studs tile cleanly); thin pieces (cheese etc.) may be thinner with plain sides if half-studs show.
- Still: real `SurfaceType.Studs`, Plastic, `ScaleTo(0.55)` like the Baby T-Rex, Root + welds, `ReplicatedStorage.FoodModels`.
- Builder script: `assets/models/food_parts.luau` (one recipe per food).
- **CLARIFIED by the user right after (Nov 27): "no I like the blocky models, I'm just saying the smaller details shouldn't be blocky."** → Keep the **blocky studded bodies** (the cube TFFA-style versions: orange ball, apple, loaf, slice, slab, meat, buns, cake layers, pizza/cookie discs). Only the **small details** change: stems, leaves, nubs, seeds, score marks, fat strips, sprinkles/stars, cherry, bone end, sesame seeds, cheese, lettuce, patty → made as **separate pieces in their own sizes/shapes** (thin plates, wedges, small balls, cylinders, slanted pieces), not 1-stud cubes painted into the body. The burger's fillings must be their own thinner/wider layers (patty sticking out, cheese drooping, lettuce poking out), not same-size coloured slices.
- The all-parts versions (ball Orange, bevelled Apple, etc.) built just before this message are **not wanted** for the bodies.

### ✅ CURRENT (v3, Nov 27): blocky bodies + shaped details — all 10 in `ReplicatedStorage.FoodModels`
✅ **ALL 10 APPROVED (Nov 27)** — user said "Both good" to the T-bone Steak + triangle Pizza after OK'ing the other 8. Next: hook them into throw / hand / shop.
**User (Nov 27): "ok they're fine, just fix the steak to make it like a T-bone steak and make the pizza actually a triangle."** → the other 8 are accepted. Steak → T-bone (T-shaped bone through the slab + fat edge); Pizza → a triangle slice (crust at the back, tip at the front).
Built by `assets/models/food_parts.luau` (body = cube list from `food_voxels/<Food>.json`, detail colours removed/painted over by `BODY_FIX`; details = separate smooth pieces from the `D` recipes). User said "Yes, do that" to this plan. Pictures: `assets/references/food/v3 blocky + shaped details - foods 1-6.jpg` and `... foods 5-10.jpg`. **Waiting for the user's accept/change per food.**

| Food | Blocky body (studded) | Shaped details (smooth, own sizes) | Parts · size (studs) |
|---|---|---|---|
| Orange | 4-wide stepped ball | thin brown cylinder stem, slanted green wedge leaf (enlarged so it shows) | 10 · 2.2 × 2.7 × 2.2 |
| Apple | 4-wide, wider flat top | thin leaning stem, bigger slanted wedge leaf | 10 · 2.2 × 3.0 × 2.2 |
| Baguette | closed 8×3×3 loaf, plain crust | 3 thin dark slanted score strips lying on top | 10 · 4.4 × 1.7 × 1.65 |
| Watermelon | standing slice (rind, pale band, red flesh) | small thin black teardrop seeds, tilted, front + back | 22 · 3.85 × 2.2 × 1.2 |
| Steak (**T-bone**, Nov 27) | seared base + red top slab | **T-shaped cream bone** through the slab (stem front-to-back, crossbar at the back so it reads as a T from the front; shows on the sides too), thin fat edge along the big side, a little marbling | 11 · 3.35 × 1.17 × 2.85 |
| Giant Drumstick | rounded meat block (roast underside) | thin cylinder bone tilted up 15° + two round knobs | 11 · 4.4 × 2.2 × 2.2 |
| Golden Burger | blocky bottom bun (1 tall) + blocky top bun (ring + cap), dropped 1 layer | **patty** = wide 5-dia cylinder sticking out, **cheese** = thin square turned 45° with 2 drips hanging, **lettuce** = thin disc + 8 frilly balls round the edge, **tomato** thin red disc, 6 tiny round sesame seeds. Gold sparkles | 27 · 3.1 × 2.9 × 3.1 |
| Rainbow Cake | triangle slice, 5 rainbow layers, white frosting + back. **Turned so the rainbow + tip face the front** (white back behind) | round cream dollop + round cherry + thin stem | 26 · 2.75 × 4.4 × 2.75 |
| Lava Pizza (**triangle slice**, Nov 27) | stepped triangle slice 7 wide × 7 deep: tip at the front, dough layer + red lava sauce, raised crust row along the back (new block list in `food_voxels/Lava Pizza.json` + `Foods.blend`) | 5 thin round orange/yellow toppings, 2 lava bubbles, 2 lava drips over the edges. Orange glow | 25 · 4.0 × 1.65 × 3.85 |
| Cosmic Cookie | 6-wide round purple cookie with blue patches | thin 8-point star (yellow, big) + small pink and cyan stars + 4 round sprinkles. Purple shimmer | 28 · 3.3 × 1.25 × 3.3 |

### (superseded) all 10 foods redesigned in TFFA style with cubes (Nov 27)
User showed a TFFA Food Shop screenshot (Cheese = one chunky wedge, Bread Loaf = a few big blocks, Watermelon slab) and said: **"every food we have redesign it in a TFFA style"**, then **"do all of them on the list, take your time and put effort"** (so this batch was done all at once, not one at a time). TFFA style = **few big blocks, simple chunky silhouette, 1–3 flat colours, details flush in colour**. Built to the HARD RULES below (no holes, flush details, ~20–30 parts). All in `Foods.blend` (one collection each, laid out 12 m apart on X), `food_voxels/<Food>.json`, and `ReplicatedStorage.FoodModels`. Parts = after the new rectangle merge.

| # | Food | Design (blocks, Blender x × y × z) | Colours | Parts / size (studs) |
|---|---|---|---|---|
| 1 | Orange | 4-wide stepped ball: 2×2 → 4×4 round ×2 → 2×2, green nub on top | orange (255,140,20), nub (40,160,50) | 9 · 2.2 × 2.75 × 2.2 |
| 2 | Apple | 2×2 → 4×4 round → **4×4 full (wider top)** → 4×4 round (flat top), stem 2 tall + leaf | red (220,30,35), stem (110,70,35), leaf (60,170,50) | 11 · 2.2 × 3.3 × 2.2 |
| 3 | Baguette | closed loaf 8 × 3 × 3, plus-shaped rounded ends, **3 slanted darker score marks flush** in the top (no grooves) | crust (215,145,55), marks (160,90,35) | 18 · 4.4 × 1.65 × 1.65 |
| 4 | Watermelon | standing half-slice 7 wide × 2 deep × 4 tall: rind round the curve, pale band, red flesh on top, 2 black seeds each side, flush, not a face | flesh (230,35,45), pale (190,230,130), rind (40,125,45), seed (25,25,25) | 20 · 3.85 × 2.2 × 1.1 |
| 5 | Steak | 6 × 5 rounded slab, 2 thick: seared bottom, red top with a **cream fat strip** stepping across | meat (180,45,40), sear (120,50,30), fat (245,215,170) | 13 · 3.3 × 1.1 × 2.75 |
| 6 | Giant Drumstick | rounded meat 5 × 4 × 4 (darker roast underside + 3 flush roast patches), bone shaft 2 long + cross-shaped knob | meat (205,115,45), roast (160,80,35), bone (245,235,205) | 18 · 4.4 × 2.2 × 2.2 |
| 7 | Golden Burger | 4×4: bun → patty (full) → cheese (2 corners drip) → lettuce (full) → bun → 2×2 bun top, 3 flush sesame seeds. **Gold Sparkles** | bun (245,180,35), patty (95,55,30), cheese (255,215,40), lettuce (85,185,50), seed (255,245,200) | 17 · 2.2 × 3.3 × 2.2 |
| 8 | Rainbow Cake | triangle slice (tip 1 → 3 → 5 wide) with white back wall, 5 layers bottom→top **blue, green, yellow, orange, red**, white frosting top, pink cherry cube | + frost (250,248,240), cherry (255,80,150) | 24 · 2.75 × 3.85 × 2.75 |
| 9 | Lava Pizza | 6-wide round (octagon) 2 thick, crust rim, red lava sauce with flush orange/yellow chunks. **Orange PointLight glow** | crust (190,110,45), lava (230,45,20), magma (255,130,0), hot (255,215,40) | 23 · 3.3 × 1.1 × 3.3 |
| 10 | Cosmic Cookie | 6-wide round 2 thick, dark-purple base, purple top with blue patches, **yellow plus-star** + pink/cyan sprinkles, all flush. **Purple Sparkles shimmer** | dark (60,30,110), purple (120,60,190), blue (55,80,210), yellow, pink, cyan | 23 · 3.3 × 1.1 × 3.3 |

- Drafts that were fixed before showing: Baguette with raised bumps / grooves (broke "no gaps"), Pizza & Cookie with raised single topping blocks (broke "no stray blocks"), Watermelon 46 parts, Cake 66 parts, 7-wide Pizza/Cookie (too big), Baguette marks that looked like a pie lattice.
- Purple layer dropped from the cake (keeps it under ~4 studs tall); orange/yellow/green/blue/red kept.
- Pictures: `assets/references/food/TFFA style - foods 1-7 next to Baby T-Rex.jpg`, `TFFA style - foods 3-10.jpg`. **Waiting for the user's accept/change per food.**
- The game still throws the placeholder blocks (`FoodLooks`) — hooking the models into throw/hand/shop is a separate step, not done yet.

> 🗑️ **Nov 27, 5:02 UTC: user scrapped ALL food models** (Orange, Apple, Baguette, Watermelon deleted from `ReplicatedStorage.FoodModels` and `Foods.blend`). The table below is history only. Food names (Orange #1, Baguette #3) and the Blender → Studio rule still stand.
>
> ✅ **Nov 27, later session: food models restarted, Orange first** (user gave a full food prompt + "Yes, Orange first"). **Orange rebuilt** exactly like the approved v3: Blender collection `Orange` in `Foods.blend` (82 blocks: 5×5 rounded ball + shine block at (3,0,3) + green nub (40,160,50) on top) → `food_voxels/Orange.json` → Studio `ReplicatedStorage.FoodModels.Orange`, **23 studded parts, 2.75 × 3.3 × 2.75**. User: "take off that light orange speck" → **shine removed**, Orange is now **22 parts**, only orange + green nub. **Apple built** (same session, from the old approved Apple picks + reference): 5-wide cross bottom → 3 wide rounded layers (**flat top — user: "the dent is too much"**, so the dip ring was filled in) → brown stem (110,70,35) 3 tall → green leaf (60,170,50) 2 long; red (220,30,35); **23 parts, 2.75 × 3.3 × 2.75**. Pictures: `assets/references/food/02 Apple and Orange next to Baby T-Rex.jpg`, `02 Apple flat top (close).jpg`; **Apple approved** ("Apple OK"). **Baguette built** from the concept sheet. v1 (11×3×3, single-cube dents cutting through the sides) — user: "indents too cubey, they should rise back up at the edges". **v2:** 14 long × 4 wide × 3 tall blocks, rounded underside, golden crust (215,145,55), darker plus-shaped end caps (180,105,40); **3 slanted grooves**, each 2 blocks + 2 blocks offset, only in the middle two top rows so the **outer rows stay up as a rim**, dark brown (125,70,25) at the bottom, 2 crust blocks between grooves; **42 parts, 7.7 × 1.65 × 2.2** (long — can shorten if the user wants). Pictures: `03 Baguette with Apple, Orange, Baby T-Rex.jpg`, `03 Baguette grooves (close).jpg`; waiting for the user's OK. Next: Watermelon. The game still throws the placeholder blocks (`FoodLooks`) — hooking the models into throw/hand/shop is a separate step, not done yet.

| Food | Look decided (history) |
|---|---|
| ~~Leaf~~ | **Scrapped Nov 27** (user didn't like it) → food #1 is now **Orange** (free starter). Renamed in the code too (Nov 27). |
| Orange | user picks: round chunky stepped ball, bright orange (255,140,20) + lighter shine patch (255,190,95) on the upper-left front, small green nub on top, ~2×2 studs. v3 (Nov 27): 5-block ball on the 1-stud grid, 23 studded parts, `ScaleTo(0.55)` like the dino ≈ 2.75 × 3.3 × 2.75. **APPROVED Nov 27 — the style reference for every food.** |
| Apple | user picks: wider at the top with a dip around the stem, plain bright red (220,30,35), brown stem + one green leaf, same size as Orange. 5-wide grid: small cross bottom → 2 rounded layers → top ring (the dip), stem 3 tall, leaf 2 long. 25 parts, `ScaleTo(0.55)` ≈ 2.75 × 3.3 × 2.75. **Approved Nov 27.** |
| Baguette | (from now on Claude builds from the picture, user just accepts/changes) long loaf 9 long × 3 wide × 3 tall, golden crust (200,125,45), darker tips. v2: **no white** — score lines are **indents** (3 gaps across the top layer, user Nov 27). 15 parts, `ScaleTo(0.55)` ≈ 4.95 × 1.65 × 1.65. Kept (user: "leave those"). |
| Watermelon | **First food made in Blender** (rule from Nov 27). Standing half-slice, 9 wide × 2 deep × 6 tall blocks: dark green rind (40,120,45) on the curved bottom/sides, pale green band (185,225,130), **more red** flesh (225,25,40) flat on top, **black seeds** (20,20,20) scattered on front and back (user Nov 27; first layout looked like a face — avoid symmetric seed patterns). 62 studded parts in Studio ≈ 4.95 × 3.3 × 1.1. Shown Nov 27, awaiting OK. |

### Blender → Studio food pipeline (user's rule, Nov 27)
"Make the model in Blender but add the studs in Studio." Real Roblox studs only exist on Parts, so:
1. **Shape in Blender** with `assets/models/food_builder.py` (`build_food(name, voxels, colours, stud_h=0)`): 1-unit blocks, one object per colour, in `assets/models/Foods.blend` (one collection per food). Also writes the block list to `assets/models/food_voxels/<Food>.json` (the `save_voxels` step was missing and was added Nov 27).
2. **Rebuild in Studio** with `assets/models/food_rebuild.luau` (saved Nov 27; paste one food JSON or a JSON array of several in, run with Studio MCP `execute_luau`): each block → Plastic Part with `SurfaceType.Studs` (Inlet bottom), **same-colour blocks in a layer merged into rectangles** (fewer parts, same look — added Nov 27), Root + welds, Blender (x, y, z) → Roblox (x, z, y), then `ScaleTo(0.55)` like the Baby T-Rex, then the simple effects (Golden Burger sparkles, Lava Pizza glow, Cosmic Cookie shimmer). Saved in `ReplicatedStorage.FoodModels`.
3. No Open Cloud upload needed (no permanent assets).

### 🚫 HARD RULES for every food model (user, Nov 26 late — read before building)
**"Studs, but no holes. Chunky and smooth."**
1. **Studs:** yes — real `SurfaceType.Studs`, 1-stud grid, `ScaleTo(0.55)`, exactly like the Baby T-Rex.
2. **No holes, gaps, dents, grooves or cut-outs. Ever.** The outside must be a closed, solid shape. Details (score marks, seeds, fat strips, sprinkles, layers) are made with **colour only** — a differently coloured block sitting **flush** in the surface, never by removing or indenting blocks.
3. **Chunky and smooth:** a simple, rounded **stepped silhouette** that reads in one glance from the cliff. Each layer changes by at most 1 block from the next, so edges step evenly. **No stray single blocks sticking out**, no spikes, no jagged edges (one-block nubs like a stem or leaf are the only exception).
4. **Size:** match the Orange/Apple — about **2.5–3 studs** across after scaling; long foods (Baguette, Drumstick) **at most ~4.5 studs** long. Always check next to the Orange and the Baby T-Rex.
5. **Few blocks:** aim for **20–30 parts** (the Orange is 22). Over ~35 means too much detail.
6. **Colours:** 2–3 main colours per food (+ tiny details). Flat bright plastic colours, no shine specks unless the user asks.
7. **Before showing the user:** screenshot it next to the Orange + Baby T-Rex, check rules 1–6 yourself, then ask "accept or change?". Build **one food at a time**.
8. **Main reference = the Food Concept Sheet (LIKED).** ⚠️ The image was never saved — ask the user to re-send it and save it as `assets/references/food/00 Food Concept Sheet (LIKED).png` **before building the next food**. Don't build from the written description alone.

**Baguette v2 breaks rules 2, 4 and 5** (grooves cut in, 7.7 long, 42 parts) → **rebuild**: closed loaf ~4.5 × 1.65 × 1.65, rounded ends, 3 slanted score marks in a **darker colour, flush** (no grooves). ✅ Done in the TFFA-style batch (4.4 long, 18 parts, flush marks).
Note on rule 7: for the TFFA-style batch the user said "do all of them", so all 10 were built at once. Rule 8: the concept sheet was pasted in chat and used directly; the image file still needs saving into the vault by the user.

### ⭐ Food model style (APPROVED Nov 27) — every food must match
![[00 Food Style - Orange next to Baby T-Rex (APPROVED).jpg]]
Reference: the approved **Orange** (`ReplicatedStorage.FoodModels.Orange`) next to the **Baby T-Rex**. Every food uses this exact style:
- Plastic Parts on a **1-stud grid**, `SurfaceType.Studs` on Top/Front/Back/Left/Right, `Inlet` bottom — same as [[Dino Model Style]].
- Whole model `ScaleTo(0.55)` → each block 0.55 studs with one clear square stud. Food ≈ 2.5–3 studs across.
- Chunky stepped shape, few blocks (Orange = 22 parts), bright base colour + small details (nub, stem, leaf) as single blocks. **No holes or grooves — see HARD RULES above.**
- Setup like the dinos: Model named exactly like the food, invisible `Root` (PrimaryPart), WeldConstraints, anchored, CanCollide/Touch/Query off. Saved in `ReplicatedStorage.FoodModels`.

### Studs on food = exactly like the Baby T-Rex (Nov 27)
The user wants **Roblox's own studs (`SurfaceType.Studs`) exactly as on the Baby T-Rex**: build on a 1-stud grid, then `ScaleTo(0.55)` (same as the dino), so each block is 0.55 studs and shows one clear square stud. **Do NOT** use tiny voxels (e.g. ScaleTo 2/9, the studs turn into slits) or a custom stud texture (tried and rejected: round circles, not Roblox studs; image `rbxassetid://109728138767534` is unused). Fewer, bigger blocks per food → food ends up ~2.75 studs across.
