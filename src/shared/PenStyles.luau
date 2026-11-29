-- Pen looks (ModuleScript, shared)
-- Throw Food For Dinosaurs
-- Put this file in: src/shared/PenStyles.luau  (ReplicatedStorage.Shared.PenStyles)
--
-- Every pen is built from these settings, so pen customization (Dec 4-5) only has to
-- add more entries here and let players pick them. Script 4 uses the defaults.

local PenStyles = {}

PenStyles.Fences = {
	Wood = { color = Color3.fromRGB(150, 100, 55), material = Enum.Material.Plastic, postSize = 1.6, height = 4.5 },
	-- coming with customization: Stone, Bamboo, Bone, Crystal, Golden (premium)...
}

PenStyles.Floors = {
	Grass = { color = Color3.fromRGB(110, 190, 75), material = Enum.Material.Plastic },
	-- coming with customization: Sand, Dirt, Snow, Lava Rock, Galaxy (premium)...
}

PenStyles.Default = {
	fence = "Wood",
	floor = "Grass",
	trim = Color3.fromRGB(255, 205, 70), -- slot borders and sign
}

return PenStyles
