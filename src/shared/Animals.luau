-- Shared animal data (ModuleScript): rarities, zones, animals and food odds
-- Throw Food For Dinosaurs
-- Put this file in: src/shared/Animals.luau  (shows up as ReplicatedStorage.Shared.Animals)
--
-- Both the server (Script 3) and your screen (inventory, popups) read from this file,
-- so names, colors and odds only live in one place. Edit numbers here to balance.

local Animals = {}

-- ===== Rarity ladder (8 tiers + Secret) =====
-- income = starting $/sec before the zone multiplier (Script 4 uses this)
Animals.Rarities = {
	{ name = "Common",    color = Color3.fromRGB(205, 205, 205), income = 1 },
	{ name = "Uncommon",  color = Color3.fromRGB(85, 210, 85),   income = 3 },
	{ name = "Rare",      color = Color3.fromRGB(60, 145, 255),  income = 10 },
	{ name = "Epic",      color = Color3.fromRGB(175, 85, 255),  income = 40 },
	{ name = "Legendary", color = Color3.fromRGB(255, 190, 40),  income = 150 },
	{ name = "Mythic",    color = Color3.fromRGB(255, 70, 140),  income = 600 },
	{ name = "Godly",     color = Color3.fromRGB(0, 255, 230),   income = 2500 },
	{ name = "PRIMAL",    color = Color3.fromRGB(255, 60, 60),   income = 10000, rainbow = true },
}
Animals.Secret = { name = "Secret", color = Color3.fromRGB(25, 25, 25), income = 5000 }

Animals.RarityIndex = {}
for i, r in ipairs(Animals.Rarities) do
	Animals.RarityIndex[r.name] = i
end
Animals.RarityIndex.Secret = 99 -- sorts above everything

function Animals.GetRarity(name)
	if name == "Secret" then
		return Animals.Secret
	end
	return Animals.Rarities[Animals.RarityIndex[name] or 1]
end

-- ===== Which rarities each zone has =====
-- A zone has 5 slots (lowest -> highest). StartTier is the rarity of slot 1.
--   zones 1-3: Common -> Legendary   zones 4-6: Uncommon -> Mythic
--   zones 7-9: Rare -> Godly         zone 10+:  Epic -> PRIMAL
-- Nov 25: 11 launch zones (zone 11 = Crystal Caves). Zone 11 is Epic -> PRIMAL like zone 10 for now; re-check on balance day (Dec 17).
Animals.ZoneStartTier = { 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 4 }

-- Zone names in map order (Nov 25 order: Desert 5th, new Tundra 8th, Ice Age Tundra renamed Glaciers)
Animals.ZoneNames = {
	"Plains", "Jagged Cliffs", "Forest", "Jungle", "Desert", "Rainforest", "Swamp",
	"Tundra", "Prehistoric Ocean", "Glaciers", "Crystal Caves",
	"Volcano", "Dino Galaxy", -- held back for the first big update
}

-- ===== Animals in each zone =====
-- slots[1] = 2 animals, slots[2] = 2, slots[3] = 2, slots[4] = 1, slots[5] = 1
-- fly = true -> swoops down to the food instead of walking
Animals.Zones = {
	[1] = {
		name = "Plains",
		slots = {
			{ { name = "Compy" }, { name = "Baby Stego" } },
			{ { name = "Gallimimus" }, { name = "Protoceratops" } },
			{ { name = "Stegosaurus" }, { name = "Parasaurolophus" } },
			{ { name = "Triceratops" } },
			{ { name = "Baby T-Rex" } },
		},
	},
	[2] = {
		name = "Jagged Cliffs",
		slots = {
			{ { name = "Archaeopteryx", fly = true }, { name = "Dimorphodon", fly = true } },
			{ { name = "Pachycephalosaurus" }, { name = "Dilophosaurus" } },
			{ { name = "Pteranodon", fly = true }, { name = "Carnotaurus" } },
			{ { name = "Argentavis", fly = true } },
			{ { name = "Quetzalcoatlus", fly = true } },
		},
	},
	[3] = {
		name = "Forest",
		slots = {
			{ { name = "Coelophysis" }, { name = "Baby Raptor" } },
			{ { name = "Iguanodon" }, { name = "Microraptor", fly = true } },
			{ { name = "Velociraptor" }, { name = "Ankylosaurus" } },
			{ { name = "Styracosaurus" } },
			{ { name = "Allosaurus" } },
		},
	},
}

-- Secret animals: can show up in any zone, rolled separately from the food odds
Animals.SecretChance = 0.0001 -- 0.01% per catch
Animals.SecretAnimals = { "Chicken", "Dodo", "Pet Rock", "Noob-osaurus" }

-- ===== Food odds =====
-- Chance (%) for each of the zone's 5 slots, lowest -> highest.
-- In zone 1 that's Common -> Legendary; in zone 10 it's Epic -> PRIMAL.
Animals.FoodOrder = {
	"Orange", "Apple", "Baguette", "Watermelon", "Steak",
	"Giant Drumstick", "Golden Burger", "Rainbow Cake", "Lava Pizza", "Cosmic Cookie",
}
Animals.FoodOdds = {
	["Orange"]          = { 80, 18, 2, 0, 0 },
	["Apple"]           = { 70, 24, 5, 1, 0 },
	["Baguette"]        = { 60, 28, 9, 2.5, 0.5 },
	["Watermelon"]      = { 50, 30, 14, 5, 1 },
	["Steak"]           = { 40, 32, 18, 8, 2 },
	["Giant Drumstick"] = { 30, 32, 24, 11, 3 },
	["Golden Burger"]   = { 20, 30, 30, 15, 5 },
	["Rainbow Cake"]    = { 12, 28, 34, 19, 7 },
	["Lava Pizza"]      = { 6, 24, 36, 24, 10 },
	["Cosmic Cookie"]   = { 2, 18, 36, 30, 14 },
}

-- ===== Food prices (Nov 22) =====
-- Bought once in the Food Shop (Script 5a). Each jump is bigger than the last so the endgame is slow.
Animals.FoodPrices = {
	["Orange"] = 0,
	["Apple"] = 50,
	["Baguette"] = 750,
	["Watermelon"] = 15e3,
	["Steak"] = 450e3,
	["Giant Drumstick"] = 20e6,
	["Golden Burger"] = 1.5e9,
	["Rainbow Cake"] = 200e9,
	["Lava Pizza"] = 45e12,
	["Cosmic Cookie"] = 15e15,
}

-- ===== Food rarity (shop card colour + word, Nov 27 — draft, like the user's Food Shop reference) =====
Animals.FoodRarity = {
	["Orange"] = "Common", ["Apple"] = "Common", ["Baguette"] = "Uncommon", ["Watermelon"] = "Uncommon",
	["Steak"] = "Rare", ["Giant Drumstick"] = "Rare", ["Golden Burger"] = "Epic", ["Rainbow Cake"] = "Legendary",
	["Lava Pizza"] = "Mythic", ["Cosmic Cookie"] = "Godly",
}

-- ===== Food looks (placeholder blocks, Nov 27) =====
-- Plain coloured blocks until the real food models are made (pushed to another day).
-- Used for the thrown food, the food in your hand and the shop cards.
Animals.FoodLooks = {
	["Orange"]          = { color = Color3.fromRGB(255, 150, 30), size = Vector3.new(2, 2, 2) },
	["Apple"]           = { color = Color3.fromRGB(225, 35, 40), size = Vector3.new(2, 2, 2) },
	["Baguette"]        = { color = Color3.fromRGB(205, 135, 55), size = Vector3.new(3.6, 1.2, 1.2) },
	["Watermelon"]      = { color = Color3.fromRGB(60, 150, 60), size = Vector3.new(3, 1.6, 1.2) },
	["Steak"]           = { color = Color3.fromRGB(190, 60, 50), size = Vector3.new(2.6, 0.9, 2) },
	["Giant Drumstick"] = { color = Color3.fromRGB(200, 120, 50), size = Vector3.new(3.2, 1.6, 1.6) },
	["Golden Burger"]   = { color = Color3.fromRGB(255, 205, 50), size = Vector3.new(2.6, 2, 2.6) },
	["Rainbow Cake"]    = { color = Color3.fromRGB(255, 120, 200), size = Vector3.new(2.4, 2, 2.4) },
	["Lava Pizza"]      = { color = Color3.fromRGB(255, 90, 20), size = Vector3.new(2.8, 0.6, 2.8) },
	["Cosmic Cookie"]   = { color = Color3.fromRGB(110, 60, 160), size = Vector3.new(2.6, 0.8, 2.6) },
}

-- ===== Training + zone pacing (Nov 22, from the pacing simulation) =====
-- Targets the user picked: zone 2 in ~3 min, zone 3 in ~20 min, zone 10 in ~2-3 weeks of play (~36 h).
-- ZoneEdges: where each zone starts, in studs (zones 1-3 are built; 4-10 are the plan for the map builds).
-- Throw Power needed to reach a zone with a PERFECT throw = its start distance.
Animals.ZoneEdges = { 0, 100, 300, 700, 1200, 1800, 2500, 3300, 4200, 5200, 6300 } -- zone 11 ends at 7500 (Nov 25: 11 zones)
-- Training (Script 5b): each lift gives (station strength / XpPerPower[band]) Throw Power,
-- where band = the furthest zone your Throw Power can reach. Bigger number = slower training.
Animals.XpPerPower = { 0.4, 6.5, 8, 40, 65, 230, 360, 480, 575, 2950, 3500 } -- 11th band added Nov 25 (placeholder, tune Dec 17)
Animals.TrainingStations = { -- strength = Throw Power XP per lift (about one lift per second)
	{ name = "Rock", strength = 1, cost = 0 },
	{ name = "Boulder", strength = 3, cost = 2000 },
	{ name = "Dino Skull", strength = 9, cost = 850e6 },
	{ name = "Meteor", strength = 27, cost = 2.8e12 },
}

function Animals.PowerBand(power)
	local band = 1
	for i, edge in ipairs(Animals.ZoneEdges) do
		if power >= edge then
			band = i
		end
	end
	return band
end

-- Throw Power gained from one lift at a station of this strength
function Animals.PowerPerLift(power, strength)
	return strength / Animals.XpPerPower[Animals.PowerBand(power)]
end

-- ===== The roll =====
local rng = Random.new()

local function rollSlot(odds)
	local total = 0
	for _, w in ipairs(odds) do
		total += w
	end
	local pick = rng:NextNumber() * total
	for slot, w in ipairs(odds) do
		pick -= w
		if pick < 0 then
			return slot
		end
	end
	return 1
end

-- Returns { name, rarity, zoneId, zoneName, slot, fly } for one catch
-- Zone thirds (Nov 22, from TFFA): how far into the zone the food landed decides the best slot that can roll.
--   front third -> slots 1-3, middle third -> slots 1-4, back third -> all 5 slots
function Animals.MaxSlotForDepth(depth)
	if depth == nil then
		return 5
	elseif depth < 1 / 3 then
		return 3
	elseif depth < 2 / 3 then
		return 4
	end
	return 5
end

-- depth: 0..1, how far into the zone the food landed (nil = no limit)
function Animals.Roll(zoneId, foodName, depth)
	local zone = Animals.Zones[zoneId]
	local zoneName = zone and zone.name or Animals.ZoneNames[zoneId] or ("Zone " .. tostring(zoneId))

	if rng:NextNumber() < Animals.SecretChance then
		local list = Animals.SecretAnimals
		return {
			name = list[rng:NextInteger(1, #list)],
			rarity = "Secret",
			zoneId = zoneId,
			zoneName = zoneName,
			slot = 6,
		}
	end

	local odds = Animals.FoodOdds[foodName] or Animals.FoodOdds.Orange
	local slot = math.min(rollSlot(odds), Animals.MaxSlotForDepth(depth)) -- locked slots fall to the best open one
	local startTier = Animals.ZoneStartTier[zoneId] or Animals.ZoneStartTier[#Animals.ZoneStartTier]
	local rarity = Animals.Rarities[math.min(startTier + slot - 1, #Animals.Rarities)].name

	local pick
	if zone then
		local choices = zone.slots[slot]
		pick = choices[rng:NextInteger(1, #choices)]
	else
		-- zone has no animal list yet (zones 4-10 are still to be designed)
		pick = { name = "Mystery Dino" }
	end

	return {
		name = pick.name,
		rarity = rarity,
		zoneId = zoneId,
		zoneName = zoneName,
		slot = slot,
		fly = pick.fly == true,
	}
end

Animals.MaxInventory = 300 -- Script 4 adds selling so players can make room

-- ===== Income =====
-- Each zone pays 20x the one before it (Nov 22; was 5x). Fast start, WAY slower endgame
-- comes from costs (food, pen, training) growing faster than income.
Animals.ZoneMultiplier = 20

function Animals.Income(rarityName, zoneId)
	local r = Animals.GetRarity(rarityName)
	return r.income * Animals.ZoneMultiplier ^ ((zoneId or 1) - 1)
end

-- 1234567 -> "1.23M"
local SUFFIXES = { "", "K", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "Oc", "No", "Dc" }
function Animals.FormatMoney(n)
	n = math.floor(n + 0.5)
	local i = 1
	while n >= 1000 and i < #SUFFIXES do
		n /= 1000
		i += 1
	end
	if i == 1 then
		return "$" .. tostring(n)
	end
	local text = n >= 100 and string.format("%.0f", n) or n >= 10 and string.format("%.1f", n) or string.format("%.2f", n)
	if text:find("%.") then
		text = text:gsub("0+$", "")
		text = text:gsub("%.$", "")
	end
	return "$" .. text .. SUFFIXES[i]
end

return Animals
