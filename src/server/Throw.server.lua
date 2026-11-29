-- Script 2 (server): throwing from the cliff edge
-- Throw Food For Dinosaurs
-- Put this file in: src/server/Throw.server.lua
--
-- How it works:
--   1. Walk up to the cliff edge anywhere -> your screen asks to enter throw mode (EnterThrow).
--      The server locks you in place at the edge, facing the zones.
--   2. Stop the vertical meter -> ThrowFood with a number from 1 to 20.
--      distance = Throw Power x number / 20   (20 = your full Throw Power)
--   3. The server picks the zone + landing spot, tells every screen to draw the big lobbed
--      flight (FoodThrown), and drops the real food when it lands.
--   4. Script 3 listens for FoodLanded to send an animal to eat it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Debris = game:GetService("Debris")
local PhysicsService = game:GetService("PhysicsService")

local map = workspace:WaitForChild("Map")
local zonesFolder = map:WaitForChild("Zones")
local throwArea = map:WaitForChild("ThrowingArea") -- the strip along the cliff edge

-- ===== Settings (tweak to balance / change the feel) =====
local SETTINGS = {
	EDGE_RANGE = 10, -- how close to the cliff edge counts as "at the edge"
	STAND_BACK = 4, -- where you get locked: this many studs back from the edge
	COOLDOWN = 1.5, -- minimum seconds between throws
	FOOD_LIFETIME = 30, -- seconds a landed food stays if nothing eats it
	MIN_FLIGHT = 3, -- seconds for the shortest throw
	MAX_FLIGHT = 7, -- seconds for the longest throw
	ARC_BASE = 60, -- studs the shortest throw goes up
	ARC_PER_STUD = 0.3, -- extra height per stud of distance (big lob)
	ARC_MAX = 450,
	LAND_HALF_WIDTH = 110, -- food lands at most this far from the middle (details sit near the walls)
}

-- Food looks: the real models in ReplicatedStorage.FoodModels (Nov 27); the coloured blocks in
-- src/shared/Animals.luau (FoodLooks) are only a fallback if a model is missing
local FOODS = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Animals")).FoodLooks
local FoodVisual = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FoodVisual"))

-- ===== Collision groups: food passes through the edge barrier =====
pcall(function()
	PhysicsService:RegisterCollisionGroup("Food")
end)
pcall(function()
	PhysicsService:RegisterCollisionGroup("EdgeBarrier")
end)
PhysicsService:CollisionGroupSetCollidable("EdgeBarrier", "Food", false)

-- ===== Remotes and events =====
local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage
local function remote(name)
	local r = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local EnterThrow = remote("EnterThrow") -- client -> server: I'm at the edge
local LeaveThrow = remote("LeaveThrow") -- client -> server: step back
local ThrowState = remote("ThrowState") -- server -> client: in / out of throw mode
local ThrowFood = remote("ThrowFood") -- client -> server: number 1..20
local ThrowResult = remote("ThrowResult") -- server -> thrower: distance, zone, flight time
local FoodThrown = remote("FoodThrown") -- server -> everyone: draw this flight

local events = ServerStorage:FindFirstChild("Events") or Instance.new("Folder")
events.Name = "Events"
events.Parent = ServerStorage
local FoodLanded = events:FindFirstChild("FoodLanded") or Instance.new("BindableEvent")
FoodLanded.Name = "FoodLanded"
FoodLanded.Parent = events

local foodFolder = workspace:FindFirstChild("Food") or Instance.new("Folder")
foodFolder.Name = "Food"
foodFolder.Parent = workspace

-- ===== Zones (from the map's invisible zone markers) =====
local zones = {}
for _, z in ipairs(zonesFolder:GetChildren()) do
	local id = z:GetAttribute("ZoneId")
	if id and z:IsA("BasePart") then
		table.insert(zones, {
			id = id,
			name = z:GetAttribute("ZoneName"),
			minD = z:GetAttribute("MinDistance"),
			maxD = z:GetAttribute("MaxDistance"),
			startZ = z.Position.Z - z.Size.Z / 2,
			endZ = z.Position.Z + z.Size.Z / 2,
		})
	end
end
table.sort(zones, function(a, b)
	return a.id < b.id
end)
assert(#zones > 0, "Throw script: no zones found in workspace.Map.Zones")

-- returns where the food lands, the zone, and how far into that zone (0 = front edge, 1 = back edge)
local function distanceToZ(d)
	for _, z in ipairs(zones) do
		if d < z.maxD then
			local f = math.clamp((d - z.minD) / (z.maxD - z.minD), 0, 1)
			return z.startZ + f * (z.endZ - z.startZ), z, f
		end
	end
	local last = zones[#zones]
	return last.endZ - 5, last, 1
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function groundY(x, z)
	local ignore = { zonesFolder, foodFolder }
	for _, name in ipairs({ "Scenery", "Walls", "HubWalls" }) do
		local f = map:FindFirstChild(name)
		if f then
			table.insert(ignore, f)
		end
	end
	rayParams.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(Vector3.new(x, 600, z), Vector3.new(0, -1200, 0), rayParams)
	return hit and hit.Position.Y or 1
end

-- The cliff edge is the front of the throwing strip
local edgeZ = throwArea.Position.Z + throwArea.Size.Z / 2
local floorY = throwArea.Position.Y + throwArea.Size.Y / 2
local halfWidth = throwArea.Size.X / 2

-- ===== Throw mode at the edge =====
local throwing = {} -- player -> stand CFrame

local function standCFrame(x, character)
	local hum = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local height = (hum and hum.HipHeight or 2) + (hrp and hrp.Size.Y / 2 or 1)
	local pos = Vector3.new(math.clamp(x, -halfWidth + 6, halfWidth - 6), floorY + height, edgeZ - SETTINGS.STAND_BACK)
	return CFrame.lookAt(pos, pos + Vector3.new(0, 0, 1)) -- face out over the zones
end

local function leave(player, stepBack)
	local cf = throwing[player]
	if not cf then
		return
	end
	throwing[player] = nil
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.Anchored = false
		if stepBack then
			char:PivotTo(cf * CFrame.new(0, 0, 12)) -- step back from the edge
		end
	end
	if player.Parent then
		ThrowState:FireClient(player, { active = false })
	end
end

EnterThrow.OnServerEvent:Connect(function(player)
	if throwing[player] then
		return
	end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	local p = hrp.Position
	if math.abs(p.X) > halfWidth or p.Z < edgeZ - SETTINGS.EDGE_RANGE or p.Z > edgeZ + 2 then
		return
	end
	if math.abs(p.Y - floorY) > 10 then
		return
	end

	local cf = standCFrame(p.X, char)
	throwing[player] = cf
	hrp.Anchored = true
	char:PivotTo(cf)
	ThrowState:FireClient(player, { active = true, stand = cf })
end)

LeaveThrow.OnServerEvent:Connect(function(player)
	leave(player, true)
end)

-- ===== Throwing =====
-- The landed food is an invisible box (what the dinos eat) with the food's model stuck to it.
local function makeFood(player, foodName, look, size)
	local food = Instance.new("Part")
	food.Name = player.Name .. "_" .. foodName
	food.Size = size
	food.Color = look.color
	food.Material = Enum.Material.SmoothPlastic
	food.Anchored = true
	food.CanCollide = false
	food.CanTouch = false
	food.CollisionGroup = "Food"
	food.Transparency = 1 -- hidden until the flight on everyone's screen arrives
	food:SetAttribute("OwnerUserId", player.UserId)
	food:SetAttribute("FoodName", foodName)

	local tag = Instance.new("BillboardGui")
	tag.Name = "Tag"
	tag.Enabled = false
	tag.Size = UDim2.fromOffset(160, 40)
	tag.StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
	tag.MaxDistance = 3000
	tag.AlwaysOnTop = true
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.TextScaled = true
	text.Font = Enum.Font.FredokaOne
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextStrokeTransparency = 0
	text.Text = player.DisplayName .. "'s " .. foodName
	text.Parent = tag
	tag.Parent = food
	return food
end

local busyUntil = {} -- player -> time they can throw again

ThrowFood.OnServerEvent:Connect(function(player, number)
	-- never trust the client: must be a whole number 1..20
	if typeof(number) ~= "number" or number ~= number then
		return
	end
	number = math.clamp(math.floor(number), 1, 20)

	local stand = throwing[player]
	if not stand then
		return
	end
	local now = os.clock()
	if busyUntil[player] and now < busyUntil[player] then
		return
	end
	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		return
	end

	local power = stats["Throw Power"].Value
	local distance = math.floor(power * number / 20 * 10 + 0.5) / 10

	local landZ, zone, depth = distanceToZ(distance)
	-- straight out from where you stand, kept out of the scenery along the walls (Nov 25 map: field is 320 wide)
	local landX = math.clamp(stand.Position.X, -SETTINGS.LAND_HALF_WIDTH, SETTINGS.LAND_HALF_WIDTH)
	local foodName = player:GetAttribute("EquippedFood") or "Orange"
	local look = FOODS[foodName] or FOODS.Orange
	local model = FoodVisual.Clone(foodName)
	local size = model and FoodVisual.Size(model) or look.size
	local target = Vector3.new(landX, groundY(landX, landZ) + size.Y / 2, landZ)
	local from = (stand * CFrame.new(1.5, 2.5, -1.5)).Position -- about where the throwing hand is

	local flatDist = ((target - from) * Vector3.new(1, 0, 1)).Magnitude
	local duration = math.clamp(SETTINGS.MIN_FLIGHT + flatDist / 400, SETTINGS.MIN_FLIGHT, SETTINGS.MAX_FLIGHT)
	local arcHeight = math.min(SETTINGS.ARC_BASE + flatDist * SETTINGS.ARC_PER_STUD, SETTINGS.ARC_MAX)
	busyUntil[player] = now + math.max(SETTINGS.COOLDOWN, duration)

	if distance > (player:GetAttribute("BestThrow") or 0) then
		player:SetAttribute("BestThrow", distance)
	end

	local food = makeFood(player, foodName, look, size)
	food.CFrame = CFrame.new(target)
	food.Parent = foodFolder

	FoodThrown:FireAllClients({
		ownerUserId = player.UserId,
		from = from,
		to = target,
		duration = duration,
		arcHeight = arcHeight,
		color = look.color,
		size = size,
		name = foodName, -- each screen draws this food's model in the air
	})
	ThrowResult:FireClient(player, {
		number = number,
		distance = distance,
		zoneId = zone.id,
		zoneName = zone.name,
		zoneDepth = depth, -- 0..1: the back third (over 2/3) can roll a zone's top dinos
		flightTime = duration,
	})

	task.delay(duration, function()
		if not food.Parent then
			return
		end
		if model then
			-- the box stays invisible; the model appears on it and moves with it (the wobble too)
			FoodVisual.Place(model, food.CFrame)
			FoodVisual.MakeLoose(model)
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") then
					p.CollisionGroup = "Food"
				end
			end
			FoodVisual.WeldTo(model, food)
			model.Parent = food
		else
			food.Transparency = 0
		end
		food.Tag.Enabled = true
		food:SetAttribute("Landed", true)
		food:SetAttribute("ZoneId", zone.id)
		food:SetAttribute("ZoneDepth", depth)
		FoodLanded:Fire(player, food, zone.id, foodName, depth)
		Debris:AddItem(food, SETTINGS.FOOD_LIFETIME)
	end)
end)

-- ===== Cleanup =====
local function watch(player)
	player.CharacterRemoving:Connect(function()
		leave(player, false)
	end)
end
Players.PlayerAdded:Connect(watch)
for _, player in ipairs(Players:GetPlayers()) do
	watch(player)
end
Players.PlayerRemoving:Connect(function(player)
	leave(player, false)
	busyUntil[player] = nil
end)
