-- TFFD food rebuild (run in Studio Edit mode via the Studio MCP execute_luau).
-- Turns assets/models/food_voxels/<Food>.json files (made by food_builder.py in Blender) into
-- studded food models in ReplicatedStorage.FoodModels, the same way as the Baby T-Rex:
--   * 1-stud Plastic Parts, Studs on Top/Front/Back/Left/Right, Inlet on Bottom
--   * same-colour blocks in one layer are merged into rectangles (fewer parts, same look)
--   * Blender (x, y, z) -> Roblox (x, z, y)
--   * invisible Root (PrimaryPart) at the bottom centre, WeldConstraints, anchored,
--     CanCollide/CanTouch/CanQuery off, then Model:ScaleTo(0.55)
--   * simple effects: Golden Burger sparkles, Lava Pizza glow, Cosmic Cookie shimmer
-- Usage: paste a JSON array of food files (or one food object) into JSON_TEXT below and run.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JSON_TEXT = [==[PASTE_JSON_HERE]==]
local SCALE = 0.55

local folder = ReplicatedStorage:FindFirstChild("FoodModels") or Instance.new("Folder")
folder.Name = "FoodModels"
folder.Parent = ReplicatedStorage

local function addEffects(name, root)
	if name == "Golden Burger" then
		local s = Instance.new("Sparkles")
		s.SparkleColor = Color3.fromRGB(255, 215, 60)
		s.Parent = root
	elseif name == "Lava Pizza" then
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 110, 20)
		l.Range = 8
		l.Brightness = 2
		l.Parent = root
	elseif name == "Cosmic Cookie" then
		local s = Instance.new("Sparkles")
		s.SparkleColor = Color3.fromRGB(190, 130, 255)
		s.Parent = root
	end
end

local function rebuild(data)
	local old = folder:FindFirstChild(data.name)
	if old then
		old:Destroy()
	end
	local colours = {}
	for key, rgb in pairs(data.colors) do
		colours[key] = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
	end
	local grid = {}
	local minX, minY, minZ, maxX, maxY, maxZ = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	for _, b in ipairs(data.blocks) do
		local x, y, z, k = b[1], b[2], b[3], b[4]
		grid[x .. "," .. y .. "," .. z] = k
		minX, minY, minZ = math.min(minX, x), math.min(minY, y), math.min(minZ, z)
		maxX, maxY, maxZ = math.max(maxX, x), math.max(maxY, y), math.max(maxZ, z)
	end
	local cx, cy = (minX + maxX) / 2, (minY + maxY) / 2

	local model = Instance.new("Model")
	model.Name = data.name
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.CFrame = CFrame.new(0, 0.5, 0)
	root.Parent = model
	model.PrimaryPart = root

	local used, count = {}, 0
	local function free(x, y, z, k)
		local id = x .. "," .. y .. "," .. z
		return grid[id] == k and not used[id]
	end
	for z = minZ, maxZ do
		for y = minY, maxY do
			for x = minX, maxX do
				local k = grid[x .. "," .. y .. "," .. z]
				if k and not used[x .. "," .. y .. "," .. z] then
					-- grow along X, then along Y while the whole row matches
					local x2 = x
					while free(x2 + 1, y, z, k) do
						x2 += 1
					end
					local y2 = y
					while true do
						local ok = true
						for i = x, x2 do
							if not free(i, y2 + 1, z, k) then
								ok = false
								break
							end
						end
						if not ok then
							break
						end
						y2 += 1
					end
					for i = x, x2 do
						for j = y, y2 do
							used[i .. "," .. j .. "," .. z] = true
						end
					end
					local p = Instance.new("Part")
					p.Name = k
					p.Material = Enum.Material.Plastic
					p.Color = colours[k]
					p.Size = Vector3.new(x2 - x + 1, 1, y2 - y + 1)
					p.CFrame = CFrame.new((x + x2) / 2 - cx, (z - minZ) + 0.5, (y + y2) / 2 - cy)
					p.TopSurface = Enum.SurfaceType.Studs
					p.FrontSurface = Enum.SurfaceType.Studs
					p.BackSurface = Enum.SurfaceType.Studs
					p.LeftSurface = Enum.SurfaceType.Studs
					p.RightSurface = Enum.SurfaceType.Studs
					p.BottomSurface = Enum.SurfaceType.Inlet
					p.Parent = model
					count += 1
				end
			end
		end
	end

	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			if p ~= root then
				local w = Instance.new("WeldConstraint")
				w.Part0 = root
				w.Part1 = p
				w.Parent = p
			end
		end
	end
	model:ScaleTo(SCALE)
	addEffects(data.name, root)
	model.Parent = folder
	local _, size = model:GetBoundingBox()
	return string.format("%s: %d parts, %.2f x %.2f x %.2f", data.name, count, size.X, size.Y, size.Z)
end

local decoded = HttpService:JSONDecode(JSON_TEXT)
local list = decoded.name and { decoded } or decoded
local out = {}
for _, d in ipairs(list) do
	table.insert(out, rebuild(d))
	task.wait()
end
return table.concat(out, "\n")
