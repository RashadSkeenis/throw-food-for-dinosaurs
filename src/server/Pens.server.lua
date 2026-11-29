-- Script 4 (server): plots, pens, income, offline earnings, Dino Nanny
-- Throw Food For Dinosaurs
-- Put this file in: src/server/Pens.server.lua
--
-- How it works:
--   1. Each player gets one of the 8 plots when they join; their pen is built on it.
--   2. From the Bag, players PLACE a dino in the pen (6 dinos to start) or REMOVE it.
--      An animal in the pen is an Inventory entry with a "PenSlot" attribute (saved by DataSave).
--      Pen dinos stand at a random spot and wander around (PenClient.client.lua moves them).
--   2b. The Expand Pen sign by the gate adds +1 pen space per buy, up to 15.
--   3. Every second, each player earns the $/sec of every dino in their pen.
--   4. On join, they get offline earnings for the time they were away
--      (25% of pen income, up to 8 hours; better with the Dino Nanny upgrade).
--   5. The Dino Nanny sign on each plot upgrades offline earnings (costs cash).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AnimalData = require(Shared:WaitForChild("Animals"))
local PenStyles = require(Shared:WaitForChild("PenStyles"))

local map = workspace:WaitForChild("Map")
local plotsFolder = map:WaitForChild("Plots")

-- ===== Settings =====
local START_SLOTS = 6
local MAX_SLOTS = 15 -- the +4 Pen Slots pass will go past this later
local EXPAND_STEP = 1
-- 6→7→…→15; each jump much bigger than the last so the endgame is slow (user, Nov 22; tune Dec 17).
-- The last spot is about a full day of a maxed zone-10 pen's income.
local EXPAND_COSTS = { 1000, 8000, 78000, 1.3e6, 38e6, 12.5e9, 2.1e12, 210e15, 12.5e21 }
local NANNY = { -- level 0..4: offline rate, max hours, cost to reach this level
	[0] = { rate = 0.25, hours = 8, cost = 0 },
	[1] = { rate = 0.30, hours = 10, cost = 50e3 },
	[2] = { rate = 0.35, hours = 12, cost = 5e6 },
	[3] = { rate = 0.40, hours = 16, cost = 500e6 },
	[4] = { rate = 0.50, hours = 24, cost = 50e9 },
}
local MIN_OFFLINE_SECONDS = 60 -- don't pop up for a quick rejoin

-- ===== Remotes =====
local remotes = ReplicatedStorage:WaitForChild("Remotes", 10) or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage
local function remote(name)
	local r = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local PenAction = remote("PenAction") -- client -> server: { action = "place"/"remove", id = entry name }
local PenMessage = remote("PenMessage") -- server -> client: short message ("Pen full!")
local OfflineEarnings = remote("OfflineEarnings") -- server -> client: { earned, seconds, rate, hours }

local pensFolder = workspace:FindFirstChild("Pens") or Instance.new("Folder")
pensFolder.Name = "Pens"
pensFolder.Parent = workspace

-- ===== Plot assignment =====
local plotOf = {} -- player -> plot part
local penOf = {} -- player -> pen model
local blocks = {} -- player -> { [slot] = block }

local function freePlot()
	local plots = plotsFolder:GetChildren()
	table.sort(plots, function(a, b)
		return (a:GetAttribute("PlotId") or 0) < (b:GetAttribute("PlotId") or 0)
	end)
	for _, p in ipairs(plots) do
		if p:IsA("BasePart") and not p:GetAttribute("OwnerUserId") then
			return p
		end
	end
	return nil
end

-- ===== Building a pen (the look comes from PenStyles, so it can be swapped later) =====
-- UI tweaks #1 (Nov 24): thick cartoon outline on in-world text, matching the screen UI
local INK = Color3.fromRGB(35, 30, 40)
local function outline(label, thickness)
	label.TextStrokeTransparency = 1
	local st = Instance.new("UIStroke")
	st.Thickness = thickness
	st.Color = INK
	st.Parent = label
	return st
end

local function newPart(props, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = parent
	return p
end

local function buildPen(player, plot, style)
	style = style or PenStyles.Default
	local fence = PenStyles.Fences[style.fence] or PenStyles.Fences.Wood
	local floor = PenStyles.Floors[style.floor] or PenStyles.Floors.Grass

	local old = pensFolder:FindFirstChild("Pen_" .. player.UserId)
	if old then
		old:Destroy()
	end
	local pen = Instance.new("Model")
	pen.Name = "Pen_" .. player.UserId
	pen:SetAttribute("OwnerUserId", player.UserId)

	local top = plot.Position + Vector3.new(0, plot.Size.Y / 2, 0)
	local half = plot.Size.X / 2

	-- floor
	newPart({ Name = "Floor", Size = Vector3.new(plot.Size.X, 0.4, plot.Size.Z), CFrame = CFrame.new(top + Vector3.new(0, 0.2, 0)), Color = floor.color, Material = floor.material }, pen)

	-- fence: posts every ~10 studs and two rails, with a gate gap at the back (hub side, -Z)
	local h = fence.height
	local function post(x, z)
		newPart({ Name = "Post", Size = Vector3.new(fence.postSize, h + 0.6, fence.postSize), CFrame = CFrame.new(top + Vector3.new(x, (h + 0.6) / 2, z)), Color = fence.color, Material = fence.material }, pen)
	end
	local function rail(a, b, y)
		local mid = (a + b) / 2
		local len = (b - a).Magnitude
		newPart({ Name = "Rail", Size = Vector3.new(0.6, 0.8, len), CFrame = CFrame.lookAt(top + mid + Vector3.new(0, y, 0), top + b + Vector3.new(0, y, 0)), Color = fence.color, Material = fence.material }, pen)
	end
	local corners = {
		Vector3.new(-half, 0, -half), Vector3.new(half, 0, -half),
		Vector3.new(half, 0, half), Vector3.new(-half, 0, half),
	}
	for i = 1, 4 do
		local a, b = corners[i], corners[i % 4 + 1]
		local steps = 6
		for s = 0, steps - 1 do
			local p0 = a:Lerp(b, s / steps)
			local p1 = a:Lerp(b, (s + 1) / steps)
			post(p0.X, p0.Z)
			local isGate = i == 3 and (s == 2 or s == 3) -- front side middle (cliff side, +Z): gate
			if not isGate then
				rail(p0, p1, h * 0.45)
				rail(p0, p1, h * 0.85)
			end
		end
	end

	-- owner sign floating over the front of the pen (show-off)
	local signAnchor = newPart({ Name = "SignAnchor", Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(top + Vector3.new(0, 11, half)), Transparency = 1, CanCollide = false, CanQuery = false }, pen)
	local bb = Instance.new("BillboardGui")
	bb.Name = "OwnerSign"
	bb.Size = UDim2.fromOffset(300, 90)
	bb.MaxDistance = 250
	bb.Parent = signAnchor
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "Owner"
	nameLabel.Size = UDim2.fromScale(1, 0.6)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.FredokaOne
	nameLabel.TextScaled = true
	nameLabel.TextColor3 = style.trim
	nameLabel.Text = player.DisplayName .. "'s Pen"
	nameLabel.Parent = bb
	outline(nameLabel, 4)
	local incomeLabel = Instance.new("TextLabel")
	incomeLabel.Name = "Income"
	incomeLabel.Position = UDim2.fromScale(0, 0.6)
	incomeLabel.Size = UDim2.fromScale(1, 0.4)
	incomeLabel.BackgroundTransparency = 1
	incomeLabel.Font = Enum.Font.FredokaOne
	incomeLabel.TextScaled = true
	incomeLabel.TextColor3 = Color3.fromRGB(120, 255, 120)
	incomeLabel.Text = "$0/s"
	incomeLabel.Parent = bb
	outline(incomeLabel, 3)

	-- Dino Nanny sign by the gate
	local nanny = newPart({
		Name = "NannySign",
		Size = Vector3.new(6, 5, 0.6),
		CFrame = CFrame.new(top + Vector3.new(-(half - 6), 3.2, half + 3)) * CFrame.Angles(0, math.pi, 0), -- front faces the cliff
		Color = Color3.fromRGB(190, 135, 80), -- wooden board; white outlined text pops on it
	}, pen)
	newPart({ Name = "NannyPost", Size = Vector3.new(0.6, 3, 0.6), CFrame = CFrame.new(top + Vector3.new(-(half - 6), 0.5, half + 3)), Color = fence.color }, pen)
	local ngui = Instance.new("SurfaceGui")
	ngui.Name = "Info"
	ngui.Face = Enum.NormalId.Front
	ngui.PixelsPerStud = 40
	local nt = Instance.new("TextLabel")
	nt.Size = UDim2.fromScale(1, 1)
	nt.BackgroundTransparency = 1
	nt.Font = Enum.Font.FredokaOne
	nt.TextScaled = true
	nt.TextColor3 = Color3.new(1, 1, 1)
	nt.Text = "Dino Nanny"
	nt.Parent = ngui
	outline(nt, 3)
	local npad = Instance.new("UIPadding")
	npad.PaddingLeft, npad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	npad.PaddingTop, npad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	npad.Parent = nt
	ngui.Parent = nanny
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Upgrade"
	prompt.ActionText = "Upgrade"
	prompt.ObjectText = "Dino Nanny"
	prompt.HoldDuration = 0.3
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = nanny

	-- Expand Pen sign on the other side of the gate
	local expand = newPart({
		Name = "ExpandSign",
		Size = Vector3.new(6, 5, 0.6),
		CFrame = CFrame.new(top + Vector3.new(half - 6, 3.2, half + 3)) * CFrame.Angles(0, math.pi, 0), -- front faces the cliff
		Color = Color3.fromRGB(110, 170, 80), -- green board; white outlined text pops on it
	}, pen)
	newPart({ Name = "ExpandPost", Size = Vector3.new(0.6, 3, 0.6), CFrame = CFrame.new(top + Vector3.new(half - 6, 0.5, half + 3)), Color = fence.color }, pen)
	local egui = Instance.new("SurfaceGui")
	egui.Name = "Info"
	egui.Face = Enum.NormalId.Front
	egui.PixelsPerStud = 40
	local et = Instance.new("TextLabel")
	et.Size = UDim2.fromScale(1, 1)
	et.BackgroundTransparency = 1
	et.Font = Enum.Font.FredokaOne
	et.TextScaled = true
	et.TextColor3 = Color3.new(1, 1, 1)
	et.Text = "Expand Pen"
	et.Parent = egui
	outline(et, 3)
	local epad = Instance.new("UIPadding")
	epad.PaddingLeft, epad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	epad.PaddingTop, epad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	epad.Parent = et
	egui.Parent = expand
	local eprompt = Instance.new("ProximityPrompt")
	eprompt.Name = "Upgrade"
	eprompt.ActionText = "Expand"
	eprompt.ObjectText = "Expand Pen"
	eprompt.HoldDuration = 0.3
	eprompt.MaxActivationDistance = 12
	eprompt.RequiresLineOfSight = false
	eprompt.Parent = expand

	pen.Parent = pensFolder
	return pen
end

-- a random spot on the pen floor, away from the fence
local function randomSpot(player, blockSize)
	local pen = penOf[player]
	local floor = pen and pen:FindFirstChild("Floor")
	if not floor then
		return nil
	end
	local margin = math.max(blockSize.X, blockSize.Z) / 2 + 2
	local hx, hz = floor.Size.X / 2 - margin, floor.Size.Z / 2 - margin
	return Vector3.new(
		floor.Position.X + (math.random() * 2 - 1) * hx,
		floor.Position.Y + floor.Size.Y / 2 + blockSize.Y / 2,
		floor.Position.Z + (math.random() * 2 - 1) * hz
	)
end

-- ===== Dino blocks standing in the pen (grey placeholders until the models arrive) =====
local function makePenBlock(entry)
	local rarityName = entry:GetAttribute("Rarity") or "Common"
	local rarity = AnimalData.GetRarity(rarityName)
	local slotIndex = 5
	local start = AnimalData.ZoneStartTier[entry:GetAttribute("Zone") or 1] or 1
	local tier = AnimalData.RarityIndex[rarityName] or 1
	slotIndex = math.clamp(tier - start + 1, 1, 5)
	local size = Vector3.new(3, 3, 4) * (1 + 0.25 * (slotIndex - 1))

	local block = Instance.new("Part")
	block.Name = entry.Value
	block.Size = size
	block.Color = Color3.fromRGB(150, 150, 150)
	block.Material = Enum.Material.SmoothPlastic
	block.Anchored = true
	block.CanCollide = false
	block.CanQuery = false
	block.CanTouch = false

	local hl = Instance.new("Highlight")
	hl.FillTransparency = 1
	hl.OutlineColor = rarity.color
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Parent = block

	local face = Instance.new("Decal")
	face.Face = Enum.NormalId.Front
	face.Texture = "rbxasset://textures/face.png"
	face.Parent = block

	local tag = Instance.new("BillboardGui")
	tag.Name = "Tag"
	tag.Size = UDim2.fromOffset(180, 54)
	tag.StudsOffsetWorldSpace = Vector3.new(0, size.Y / 2 + 2.2, 0)
	tag.MaxDistance = 120
	tag.Parent = block
	local function line(text, y, h, color)
		local l = Instance.new("TextLabel")
		l.Position = UDim2.fromScale(0, y)
		l.Size = UDim2.fromScale(1, h)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.FredokaOne
		l.TextScaled = true
		l.TextColor3 = color
		l.Text = text
		l.Parent = tag
		outline(l, 2.5)
	end
	line(entry.Value, 0, 0.4, Color3.new(1, 1, 1))
	line(string.upper(rarityName), 0.4, 0.28, rarity.color)
	line(AnimalData.FormatMoney(AnimalData.Income(rarityName, entry:GetAttribute("Zone") or 1)) .. "/s", 0.68, 0.32, Color3.fromRGB(120, 255, 120))
	return block
end

local function showInSlot(player, entry, slot)
	blocks[player] = blocks[player] or {}
	if blocks[player][slot] then
		blocks[player][slot]:Destroy()
	end
	local block = makePenBlock(entry)
	local spot = randomSpot(player, block.Size)
	if not spot then
		block:Destroy()
		return
	end
	-- random facing; PenClient makes it wander from here
	block.CFrame = CFrame.new(spot) * CFrame.Angles(0, math.random() * 2 * math.pi, 0)
	block:SetAttribute("PenDino", true)
	block.Parent = penOf[player]
	blocks[player][slot] = block
end

local function clearSlot(player, slot)
	if blocks[player] and blocks[player][slot] then
		blocks[player][slot]:Destroy()
		blocks[player][slot] = nil
	end
end

-- ===== Pen contents =====
local function penEntries(player)
	local list = {}
	local inv = player:FindFirstChild("Inventory")
	if inv then
		for _, e in ipairs(inv:GetChildren()) do
			if e:GetAttribute("PenSlot") then
				table.insert(list, e)
			end
		end
	end
	return list
end

local function penIncome(player)
	local total = 0
	for _, e in ipairs(penEntries(player)) do
		total += AnimalData.Income(e:GetAttribute("Rarity") or "Common", e:GetAttribute("Zone") or 1)
	end
	return total
end

local function refreshIncome(player)
	local income = penIncome(player)
	player:SetAttribute("IncomePerSec", income)
	local pen = penOf[player]
	local label = pen and pen:FindFirstChild("SignAnchor") and pen.SignAnchor.OwnerSign.Income
	if label then
		label.Text = ("%s/s · %d/%d dinos"):format(
			AnimalData.FormatMoney(income),
			#penEntries(player),
			player:GetAttribute("PenSlots") or START_SLOTS
		)
	end
end

local function freeSlot(player)
	local used = {}
	for _, e in ipairs(penEntries(player)) do
		used[e:GetAttribute("PenSlot")] = true
	end
	for i = 1, player:GetAttribute("PenSlots") or START_SLOTS do
		if not used[i] then
			return i
		end
	end
	return nil
end

local SELL_MULT = 20 -- selling pays 20x the dino's $/s (cleanup, not income)

local function entryIncome(e)
	return AnimalData.Income(e:GetAttribute("Rarity") or "Common", e:GetAttribute("Zone") or 1)
end

local function sellEntries(player, list)
	local total = 0
	for _, e in ipairs(list) do
		total += entryIncome(e) * SELL_MULT
		e:Destroy()
	end
	if total > 0 then
		player.leaderstats.Cash.Value += total
	end
	return total
end

-- fill the pen with the highest-earning dinos (keeps the ones already there if they make the cut)
local function equipBest(player)
	local inv = player:FindFirstChild("Inventory")
	if not inv then
		return
	end
	local all = inv:GetChildren()
	table.sort(all, function(a, b)
		return entryIncome(a) > entryIncome(b)
	end)
	local want = {}
	for i = 1, math.min(#all, player:GetAttribute("PenSlots") or START_SLOTS) do
		want[all[i]] = true
	end
	for _, e in ipairs(penEntries(player)) do
		if not want[e] then
			clearSlot(player, e:GetAttribute("PenSlot"))
			e:SetAttribute("PenSlot", nil)
		end
	end
	for e in pairs(want) do
		if not e:GetAttribute("PenSlot") then
			local slot = freeSlot(player)
			if slot then
				e:SetAttribute("PenSlot", slot)
				showInSlot(player, e, slot)
			end
		end
	end
end

PenAction.OnServerEvent:Connect(function(player, data)
	if typeof(data) ~= "table" or not penOf[player] then
		return
	end
	local inv = player:FindFirstChild("Inventory")
	if not inv then
		return
	end
	if data.action == "equipBest" then
		equipBest(player)
		refreshIncome(player)
		PenMessage:FireClient(player, "Your best dinos are in the pen!")
		return
	elseif data.action == "sellCommons" then
		local list = {}
		for _, e in ipairs(inv:GetChildren()) do
			if (e:GetAttribute("Rarity") or "Common") == "Common" and not e:GetAttribute("PenSlot") then
				table.insert(list, e)
			end
		end
		if #list > 0 then
			local total = sellEntries(player, list)
			PenMessage:FireClient(player, ("Sold %d Commons for %s!"):format(#list, AnimalData.FormatMoney(total)))
		end
		return
	end
	if typeof(data.id) ~= "string" then
		return
	end
	local entry = inv:FindFirstChild(data.id)
	if not entry then
		return
	end
	if data.action == "sell" then
		if entry:GetAttribute("PenSlot") then
			PenMessage:FireClient(player, "Take it out of your pen first!")
			return
		end
		local name = entry.Value
		local total = sellEntries(player, { entry })
		PenMessage:FireClient(player, ("Sold %s for %s"):format(name, AnimalData.FormatMoney(total)))
		return
	elseif data.action == "place" then
		if entry:GetAttribute("PenSlot") then
			return
		end
		local slot = freeSlot(player)
		if not slot then
			PenMessage:FireClient(player, "Your pen is full! Remove a dino first.")
			return
		end
		entry:SetAttribute("PenSlot", slot)
		showInSlot(player, entry, slot)
	elseif data.action == "remove" then
		local slot = entry:GetAttribute("PenSlot")
		if not slot then
			return
		end
		entry:SetAttribute("PenSlot", nil)
		clearSlot(player, slot)
	end
	refreshIncome(player)
end)

-- ===== Dino Nanny =====
local function nannyInfo(player)
	local level = player:GetAttribute("NannyLevel") or 0
	return level, NANNY[level], NANNY[level + 1]
end

local function refreshNannySign(player)
	local pen = penOf[player]
	local sign = pen and pen:FindFirstChild("NannySign")
	if not sign then
		return
	end
	local level, now, nextLevel = nannyInfo(player)
	local text = ("Dino Nanny  Lv %d\nAway: %d%% for %dh"):format(level, now.rate * 100, now.hours)
	if nextLevel then
		text ..= ("\nNext: %d%% · %dh\n%s"):format(nextLevel.rate * 100, nextLevel.hours, AnimalData.FormatMoney(nextLevel.cost))
		sign.Upgrade.ActionText = "Upgrade " .. AnimalData.FormatMoney(nextLevel.cost)
		sign.Upgrade.Enabled = true
	else
		text ..= "\nMAX LEVEL"
		sign.Upgrade.Enabled = false
	end
	sign.Info.TextLabel.Text = text
end

local function hookNanny(player)
	local pen = penOf[player]
	local prompt = pen and pen:FindFirstChild("NannySign") and pen.NannySign:FindFirstChild("Upgrade")
	if not prompt then
		return
	end
	prompt.Triggered:Connect(function(who)
		if who ~= player then
			PenMessage:FireClient(who, "That's " .. player.DisplayName .. "'s Dino Nanny!")
			return
		end
		local level, _, nextLevel = nannyInfo(player)
		if not nextLevel then
			return
		end
		local cash = player.leaderstats.Cash
		if cash.Value < nextLevel.cost then
			PenMessage:FireClient(player, "Not enough cash! You need " .. AnimalData.FormatMoney(nextLevel.cost))
			return
		end
		cash.Value -= nextLevel.cost
		player:SetAttribute("NannyLevel", level + 1)
		refreshNannySign(player)
		PenMessage:FireClient(player, ("Dino Nanny upgraded! Offline: %d%% for %dh"):format(nextLevel.rate * 100, nextLevel.hours))
	end)
end

-- ===== Expand Pen =====
local function expandCost(player)
	local slots = player:GetAttribute("PenSlots") or START_SLOTS
	if slots >= MAX_SLOTS then
		return nil
	end
	local step = math.floor((slots - START_SLOTS) / EXPAND_STEP) + 1
	return EXPAND_COSTS[math.clamp(step, 1, #EXPAND_COSTS)]
end

local function refreshExpandSign(player)
	local pen = penOf[player]
	local sign = pen and pen:FindFirstChild("ExpandSign")
	if not sign then
		return
	end
	local slots = player:GetAttribute("PenSlots") or START_SLOTS
	local cost = expandCost(player)
	local text = ("Expand Pen\n%d/%d dinos"):format(slots, MAX_SLOTS)
	if cost then
		text ..= ("\n+%d space: %s"):format(EXPAND_STEP, AnimalData.FormatMoney(cost))
		sign.Upgrade.ActionText = "Expand " .. AnimalData.FormatMoney(cost)
		sign.Upgrade.Enabled = true
	else
		text ..= "\nMAX SIZE"
		sign.Upgrade.Enabled = false
	end
	sign.Info.TextLabel.Text = text
end

local function hookExpand(player)
	local pen = penOf[player]
	local prompt = pen and pen:FindFirstChild("ExpandSign") and pen.ExpandSign:FindFirstChild("Upgrade")
	if not prompt then
		return
	end
	prompt.Triggered:Connect(function(who)
		if who ~= player then
			PenMessage:FireClient(who, "That's " .. player.DisplayName .. "'s pen!")
			return
		end
		local cost = expandCost(player)
		if not cost then
			return
		end
		local cash = player.leaderstats.Cash
		if cash.Value < cost then
			PenMessage:FireClient(player, "Not enough cash! You need " .. AnimalData.FormatMoney(cost))
			return
		end
		cash.Value -= cost
		local slots = math.min((player:GetAttribute("PenSlots") or START_SLOTS) + EXPAND_STEP, MAX_SLOTS)
		player:SetAttribute("PenSlots", slots)
		refreshExpandSign(player)
		refreshIncome(player)
		PenMessage:FireClient(player, ("Pen expanded! Room for %d dinos"):format(slots))
	end)
end

-- ===== Offline earnings (worked out on the server only) =====
local function payOffline(player)
	local lastSeen = player:GetAttribute("LastSeen") or 0
	if lastSeen <= 0 then
		return
	end
	local _, nanny = nannyInfo(player)
	local away = os.time() - lastSeen
	if away < MIN_OFFLINE_SECONDS then
		return
	end
	local counted = math.min(away, nanny.hours * 3600)
	local earned = math.floor(penIncome(player) * nanny.rate * counted)
	if earned < 1 then
		return
	end
	-- paid right away so it can never be lost; the popup's CLAIM just shows it off
	player.leaderstats.Cash.Value += earned
	OfflineEarnings:FireClient(player, {
		earned = earned,
		seconds = away,
		counted = counted,
		rate = nanny.rate,
		hours = nanny.hours,
	})
end

-- ===== Join / leave =====
local function onJoin(player)
	-- wait for DataSave to load the save (Inventory folder appears when it has)
	local inv = player:WaitForChild("Inventory", 30)
	if not inv or not player.Parent then
		return
	end
	-- keep the saved size inside the allowed range
	local saved = player:GetAttribute("PenSlots") or START_SLOTS
	player:SetAttribute("PenSlots", math.clamp(saved, START_SLOTS, MAX_SLOTS))
	local plot = freePlot()
	if not plot then
		warn("No free plot for " .. player.Name)
		return
	end
	plot:SetAttribute("OwnerUserId", player.UserId)
	plotOf[player] = plot
	player:SetAttribute("PlotId", plot:GetAttribute("PlotId"))
	penOf[player] = buildPen(player, plot)
	hookNanny(player)
	refreshNannySign(player)
	hookExpand(player)
	refreshExpandSign(player)

	-- put saved pen dinos back in the pen (fix any doubled/out-of-range slot numbers)
	local taken = {}
	local maxSlots = player:GetAttribute("PenSlots")
	for _, e in ipairs(penEntries(player)) do
		local s = e:GetAttribute("PenSlot")
		if s > maxSlots or taken[s] then
			e:SetAttribute("PenSlot", nil)
		else
			taken[s] = true
			showInSlot(player, e, s)
		end
	end
	refreshIncome(player)
	payOffline(player)

	-- spawn at your own plot, in front of the pen gate (cliff side), facing the cliff
	local function toPlot(char)
		local hrp = char:WaitForChild("HumanoidRootPart", 5)
		if hrp and plotOf[player] then
			local p = plotOf[player].Position + Vector3.new(0, 5, plotOf[player].Size.Z / 2 + 10)
			char:PivotTo(CFrame.lookAt(p, p + Vector3.new(0, 0, 1)))
		end
	end
	player.CharacterAdded:Connect(toPlot)
	if player.Character then
		task.spawn(toPlot, player.Character)
	end
end

Players.PlayerAdded:Connect(onJoin)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onJoin, p)
end

Players.PlayerRemoving:Connect(function(player)
	if plotOf[player] then
		plotOf[player]:SetAttribute("OwnerUserId", nil)
	end
	if penOf[player] then
		penOf[player]:Destroy()
	end
	plotOf[player], penOf[player], blocks[player] = nil, nil, nil
end)

-- ===== Income tick =====
task.spawn(function()
	while true do
		task.wait(1)
		for player in pairs(penOf) do
			local income = player:GetAttribute("IncomePerSec") or 0
			local stats = player:FindFirstChild("leaderstats")
			if income > 0 and stats then
				stats.Cash.Value += income
			end
		end
	end
end)
