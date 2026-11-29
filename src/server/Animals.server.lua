-- Script 3 (server): animals come to your food, eat it, and poof into your inventory
-- Throw Food For Dinosaurs
-- Put this file in: src/server/Animals.server.lua
--
-- How it works:
--   1. Script 2 fires FoodLanded when your food hits the ground in a zone.
--   2. We roll which animal you get (zone + your food's odds, see src/shared/Animals.luau).
--   3. Suspense: the food wobbles while your screen fills in the name letter by letter (AnimalIncoming).
--   4. POP! The animal (a grey placeholder block for now) appears out of nowhere on the food.
--   5. Two happy hops and hearts, and it goes into your Inventory (saved by DataSave).
--   6. It waits, bouncing happily, until you tap to continue (CatchContinue), then poofs.
-- Real models replace the grey blocks later (Dec 3).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local AnimalData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Animals"))

local map = workspace:WaitForChild("Map")
local zonesFolder = map:WaitForChild("Zones")
local events = ServerStorage:WaitForChild("Events")
local FoodLanded = events:WaitForChild("FoodLanded")

-- ===== Feel settings =====
-- The thrower's camera stays on the food until they tap to continue.
local SETTINGS = {
	SUSPENSE = 2.6, -- seconds of suspense (zoom in, screen darkens, name fills in) before the animal pops out
	EAT_HOPS = 2,
	HOP_TIME = 0.28, -- seconds per eating hop
	BASE_SIZE = Vector3.new(3, 3, 4), -- slot 1 size; rarer = bigger
	SIZE_PER_SLOT = 0.25,
}

-- ===== Remotes =====
local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage
local function remote(name)
	local r = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local AnimalIncoming = remote("AnimalIncoming") -- server -> thrower: what's coming + how long until it eats
local CatchContinue = remote("CatchContinue") -- thrower -> server: tapped to continue

local MAX_WAIT = 30 -- seconds the animal waits for a tap before poofing anyway
local waitingTap = {} -- player -> true while their animal waits for a tap
CatchContinue.OnServerEvent:Connect(function(player)
	waitingTap[player] = nil
end)
Players.PlayerRemoving:Connect(function(player)
	waitingTap[player] = nil
end)

local animalsFolder = workspace:FindFirstChild("Animals") or Instance.new("Folder")
animalsFolder.Name = "Animals"
animalsFolder.Parent = workspace

-- ===== The grey placeholder block =====
local function makeBlock(catch)
	local rarity = AnimalData.GetRarity(catch.rarity)
	local scale = 1 + SETTINGS.SIZE_PER_SLOT * (math.min(catch.slot, 5) - 1)
	local size = SETTINGS.BASE_SIZE * scale

	local block = Instance.new("Part")
	block.Name = catch.name
	block.Size = size
	block.Color = Color3.fromRGB(150, 150, 150)
	block.Material = Enum.Material.SmoothPlastic
	block.Anchored = true
	block.CanCollide = false
	block.CanQuery = false
	block.CanTouch = false
	block.TopSurface = Enum.SurfaceType.Studs

	-- outline in the rarity color so you can tell what's coming
	local hl = Instance.new("Highlight")
	hl.FillTransparency = 1
	hl.OutlineColor = rarity.color
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Parent = block

	-- face so you can tell which way it's running
	local face = Instance.new("Decal")
	face.Face = Enum.NormalId.Front
	face.Texture = "rbxasset://textures/face.png"
	face.Parent = block

	local tag = Instance.new("BillboardGui")
	tag.Name = "Tag"
	tag.Size = UDim2.fromOffset(220, 60)
	tag.StudsOffsetWorldSpace = Vector3.new(0, size.Y / 2 + 3, 0)
	tag.MaxDistance = 3000
	tag.AlwaysOnTop = true
	tag.Parent = block

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.fromScale(1, 0.6)
	nameLabel.BackgroundTransparency = 1
	nameLabel.TextScaled = true
	nameLabel.Font = Enum.Font.FredokaOne
	nameLabel.TextColor3 = Color3.new(1, 1, 1)
	nameLabel.TextStrokeTransparency = 0
	nameLabel.Text = catch.name
	nameLabel.Parent = tag

	local rarityLabel = Instance.new("TextLabel")
	rarityLabel.Position = UDim2.fromScale(0, 0.6)
	rarityLabel.Size = UDim2.fromScale(1, 0.4)
	rarityLabel.BackgroundTransparency = 1
	rarityLabel.TextScaled = true
	rarityLabel.Font = Enum.Font.FredokaOne
	rarityLabel.TextColor3 = rarity.color
	rarityLabel.TextStrokeTransparency = 0
	rarityLabel.Text = catch.rarity
	rarityLabel.Parent = tag

	return block
end

-- ===== Little effects =====
local function hearts(block)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(120, 120)
	gui.StudsOffsetWorldSpace = Vector3.new(0, block.Size.Y / 2 + 1, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 3000
	gui.Parent = block
	for i = 1, 3 do
		local h = Instance.new("TextLabel")
		h.BackgroundTransparency = 1
		h.Size = UDim2.fromOffset(34, 34)
		h.Position = UDim2.new(0.5, (i - 2) * 30 - 17, 1, -34)
		h.Text = "❤️"
		h.TextScaled = true
		h.Parent = gui
		TweenService:Create(h, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, (i - 2) * 30 - 17, 0, -10 - i * 6),
			TextTransparency = 1,
		}):Play()
	end
end

local function poof(position, color)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	p.Position = position
	p.Parent = animalsFolder

	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Color = ColorSequence.new(Color3.new(1, 1, 1))
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 7) })
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	smoke.Lifetime = NumberRange.new(0.5, 0.8)
	smoke.Speed = NumberRange.new(10, 18)
	smoke.SpreadAngle = Vector2.new(180, 180)
	smoke.Enabled = false
	smoke.Parent = p

	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkle.Color = ColorSequence.new(color)
	sparkle.Size = NumberSequence.new(1.2)
	sparkle.Lifetime = NumberRange.new(0.6, 1)
	sparkle.Speed = NumberRange.new(14, 24)
	sparkle.SpreadAngle = Vector2.new(180, 180)
	sparkle.LightEmission = 1
	sparkle.Enabled = false
	sparkle.Parent = p

	smoke:Emit(25)
	sparkle:Emit(20)
	Debris:AddItem(p, 2)
end

-- Move a block along a path over `duration` seconds. path(t) returns a position, t = 0..1
local function animate(block, duration, path, facing)
	local start = os.clock()
	while true do
		local t = math.min((os.clock() - start) / duration, 1)
		local pos = path(t)
		block.CFrame = CFrame.lookAt(pos, pos + facing)
		if t >= 1 then
			break
		end
		RunService.Heartbeat:Wait()
	end
end

-- ===== Inventory =====
local function hasRoom(player)
	local inv = player:FindFirstChild("Inventory")
	return inv ~= nil and #inv:GetChildren() < AnimalData.MaxInventory
end

-- Dino Index: every kind of animal you've ever caught (for the NEW! badge)
local function isNewKind(player, name)
	local index = player:FindFirstChild("Index")
	return index ~= nil and index:FindFirstChild(name) == nil
end

local function addToIndex(player, name)
	local index = player:FindFirstChild("Index")
	if index and not index:FindFirstChild(name) then
		local v = Instance.new("BoolValue")
		v.Name = name
		v.Value = true
		v.Parent = index
	end
end

local function addToInventory(player, catch)
	local inv = player:FindFirstChild("Inventory")
	if not inv or not hasRoom(player) then
		return false
	end
	local entry = Instance.new("StringValue")
	entry.Name = HttpService:GenerateGUID(false)
	entry.Value = catch.name
	entry:SetAttribute("Rarity", catch.rarity)
	entry:SetAttribute("Zone", catch.zoneId)
	entry:SetAttribute("CaughtAt", os.time())
	entry.Parent = inv
	return true
end

-- ===== One catch, start to finish =====
local function runCatch(player, food, zoneId, foodName, depth)
	local catch = AnimalData.Roll(zoneId, foodName, depth)
	local rarity = AnimalData.GetRarity(catch.rarity)
	local block = makeBlock(catch)
	local half = block.Size.Y / 2

	local foodPos = food.Position
	local foodGround = foodPos.Y - food.Size.Y / 2
	local spot = Vector3.new(foodPos.X, foodGround + half, foodPos.Z)
	local facing = Vector3.new(0, 0, -1) -- face back toward the cliff, so the thrower sees its face

	-- tell the thrower's screen what's coming; the name fills in during the suspense
	waitingTap[player] = true -- cleared when they tap to continue (even if they tap early)
	local room = hasRoom(player)
	AnimalIncoming:FireClient(player, {
		name = catch.name,
		rarity = catch.rarity,
		zoneName = catch.zoneName,
		income = AnimalData.Income(catch.rarity, zoneId),
		isNew = isNewKind(player, catch.name),
		inventoryFull = not room,
		revealTime = SETTINGS.SUSPENSE, -- the animal pops out exactly when the name finishes
	})

	-- suspense: the food sits there and wobbles harder and harder...
	local baseCF = food.CFrame
	local t0 = os.clock()
	while os.clock() - t0 < SETTINGS.SUSPENSE and food.Parent do
		local t = (os.clock() - t0) / SETTINGS.SUSPENSE
		local amount = 0.05 + 0.3 * t * t
		food.CFrame = baseCF * CFrame.Angles(0, 0, math.sin(os.clock() * (18 + 20 * t)) * amount)
		RunService.Heartbeat:Wait()
	end

	-- POP! out of nowhere, right on the food (it gobbles it up)
	if food.Parent then
		food:Destroy()
	end
	poof(spot, rarity.color)
	local fullSize = block.Size
	block.Size = fullSize * 0.1
	block.CFrame = CFrame.lookAt(spot, spot + facing)
	block.Parent = animalsFolder
	local grow = TweenService:Create(block, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = fullSize })
	grow:Play()
	grow.Completed:Wait()

	-- happy hops and hearts
	hearts(block)
	for _ = 1, SETTINGS.EAT_HOPS do
		animate(block, SETTINGS.HOP_TIME, function(t)
			return spot + Vector3.new(0, math.sin(t * math.pi) * 2.5, 0)
		end, facing)
	end
	local eatPos, dir = spot, facing

	-- it's yours now (saved right away, even if you leave before tapping)
	if player.Parent then
		addToIndex(player, catch.name)
		addToInventory(player, catch)
	end

	-- wait happily for the tap: slow bounce, hearts every so often
	local waitStart = os.clock()
	local nextHearts = waitStart + 1.6
	while waitingTap[player] and player.Parent and os.clock() - waitStart < MAX_WAIT do
		local t = os.clock() - waitStart
		block.CFrame = CFrame.lookAt(eatPos, eatPos + dir) * CFrame.new(0, math.abs(math.sin(t * 3)) * 0.8, 0)
		if os.clock() > nextHearts then
			hearts(block)
			nextHearts = os.clock() + 1.6
		end
		RunService.Heartbeat:Wait()
	end
	waitingTap[player] = nil

	-- poof into the bag
	poof(block.Position, rarity.color)
	block:Destroy()
end

FoodLanded.Event:Connect(function(player, food, zoneId, foodName, depth)
	if not food or not food.Parent then
		return
	end
	-- wait until the player's save has loaded (it always has by the time they can throw)
	if not player:FindFirstChild("Inventory") then
		return
	end
	task.spawn(runCatch, player, food, zoneId, foodName, depth)
end)
