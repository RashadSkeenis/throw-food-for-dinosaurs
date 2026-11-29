-- Script 3 (client): TFFA-style catch reveal (letter-by-letter name)
-- Throw Food For Dinosaurs
-- Put this file in: src/client/CatchClient.client.lua
--
-- The Bag (inventory) moved to its own script on Nov 22: src/client/BagClient.client.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local AnimalData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Animals"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local AnimalIncoming = remotes:WaitForChild("AnimalIncoming")
local CatchContinue = remotes:WaitForChild("CatchContinue")

local FONT = Enum.Font.FredokaOne

local function corner(parent, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
end

local function stroke(parent, thickness, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = color or Color3.new(0, 0, 0)
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function textStroke(label, thickness)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = Color3.new(0, 0, 0)
	s.Parent = label
end

-- Rainbow color for PRIMAL text
local function rainbow(offset)
	return Color3.fromHSV(((os.clock() * 0.6) + (offset or 0)) % 1, 0.85, 1)
end

local gui = Instance.new("ScreenGui")
gui.Name = "CatchUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

-- keeps everything a sensible size on phones and big monitors
local scale = Instance.new("UIScale")
scale.Parent = gui
local function updateScale()
	local cam = workspace.CurrentCamera
	if cam then
		scale.Scale = math.clamp(cam.ViewportSize.Y / 800, 0.6, 1.4)
	end
end
updateScale()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

local rainbowLabels = {} -- labels that should cycle colors

RunService.RenderStepped:Connect(function()
	for label, offset in pairs(rainbowLabels) do
		if label.Parent then
			label.TextColor3 = rainbow(offset)
		else
			rainbowLabels[label] = nil
		end
	end
end)

local function paintRarity(label, rarityName, offset)
	local r = AnimalData.GetRarity(rarityName)
	if r.rainbow then
		rainbowLabels[label] = offset or 0
	else
		rainbowLabels[label] = nil
		label.TextColor3 = r.color
	end
	-- Secret text is black, so give it a white outline to stay readable
	local s = label:FindFirstChildOfClass("UIStroke")
	if s then
		s.Color = (rarityName == "Secret") and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
	end
end

-- ===================== Catch reveal (TFFA-style) =====================
-- While the food sits there wobbling, the name fills in letter by letter:
--   _ _ _ _ _  ->  _ O B _ _  ->  C O B _ _  ->  COBRA
-- then the animal pops out of nowhere and the full name shows in its rarity color with its income and a NEW! badge
-- (first time you've caught that kind). Tap / click anywhere to continue.
local reveal = Instance.new("Frame")
reveal.Name = "CatchReveal"
reveal.AnchorPoint = Vector2.new(0.5, 1)
reveal.Position = UDim2.new(0.5, 0, 0.87, 0) -- just above the bottom movie bar
reveal.Size = UDim2.fromOffset(560, 190)
reveal.BackgroundTransparency = 1
reveal.Visible = false
reveal.Parent = gui

local revealScale = Instance.new("UIScale")
revealScale.Parent = reveal

local slotsText = Instance.new("TextLabel") -- the "_ O B _ _" line
slotsText.AnchorPoint = Vector2.new(0.5, 0)
slotsText.Position = UDim2.new(0.5, 0, 0, 30)
slotsText.Size = UDim2.new(1, 0, 0, 70)
slotsText.BackgroundTransparency = 1
slotsText.Font = FONT
slotsText.TextScaled = true
slotsText.TextColor3 = Color3.new(1, 1, 1)
slotsText.Parent = reveal
textStroke(slotsText, 4)

local nameText = Instance.new("TextLabel") -- the finished name, big, in rarity color
nameText.AnchorPoint = Vector2.new(0.5, 0)
nameText.Position = UDim2.new(0.5, 0, 0, 18)
nameText.Size = UDim2.new(1, 0, 0, 84)
nameText.BackgroundTransparency = 1
nameText.Font = FONT
nameText.TextScaled = true
nameText.Visible = false
nameText.Parent = reveal
textStroke(nameText, 5)
local nameScale = Instance.new("UIScale")
nameScale.Parent = nameText

local infoText = Instance.new("TextLabel") -- "$3/s · RARE"
infoText.AnchorPoint = Vector2.new(0.5, 0)
infoText.Position = UDim2.new(0.5, 0, 0, 104)
infoText.Size = UDim2.new(1, 0, 0, 42)
infoText.BackgroundTransparency = 1
infoText.Font = FONT
infoText.TextScaled = true
infoText.RichText = true
infoText.TextColor3 = Color3.fromRGB(120, 255, 120)
infoText.Visible = false
infoText.Parent = reveal
textStroke(infoText, 3)

local newBadge = Instance.new("TextLabel")
newBadge.AnchorPoint = Vector2.new(0.5, 0.5)
newBadge.Position = UDim2.new(1, -20, 0, 70)
newBadge.Size = UDim2.fromOffset(120, 50)
newBadge.Rotation = -14
newBadge.BackgroundColor3 = Color3.fromRGB(255, 150, 30)
newBadge.Font = FONT
newBadge.TextScaled = true
newBadge.TextColor3 = Color3.new(1, 1, 1)
newBadge.Text = "NEW!"
newBadge.Visible = false
newBadge.Parent = reveal
corner(newBadge, 12)
stroke(newBadge, 4)
textStroke(newBadge, 2.5)
local badgeScale = Instance.new("UIScale")
badgeScale.Parent = newBadge

local continueText = Instance.new("TextLabel")
continueText.AnchorPoint = Vector2.new(0.5, 0)
continueText.Position = UDim2.new(0.5, 0, 0, 152)
continueText.Size = UDim2.new(1, 0, 0, 28)
continueText.BackgroundTransparency = 1
continueText.Font = FONT
continueText.TextScaled = true
continueText.TextColor3 = Color3.new(1, 1, 1)
continueText.Text = UserInputService.TouchEnabled and "tap to continue" or "click to continue"
continueText.Visible = false
continueText.Parent = reveal
textStroke(continueText, 2)

-- quick colored flash for Epic and up
local tint = Instance.new("Frame")
tint.Size = UDim2.fromScale(1, 1)
tint.BackgroundTransparency = 1
tint.BorderSizePixel = 0
tint.ZIndex = 0
tint.Parent = gui

local revealToken = 0
local canContinue = false

local function slotsFor(chars, shown)
	local parts = {}
	for i, c in ipairs(chars) do
		if c == " " then
			table.insert(parts, " ")
		elseif not c:match("%w") then
			table.insert(parts, c) -- keep "-" and the like
		elseif shown[i] then
			table.insert(parts, c:upper())
		else
			table.insert(parts, "_")
		end
	end
	return table.concat(parts, " ")
end

local function endReveal()
	if not reveal.Visible then
		return
	end
	revealToken += 1
	canContinue = false
	reveal.Visible = false
	rainbowLabels[nameText] = nil
	player:SetAttribute("CatchShowing", false)
	CatchContinue:FireServer()
end

local function startReveal(info)
	revealToken += 1
	local token = revealToken
	canContinue = false
	player:SetAttribute("CatchShowing", true)

	local r = AnimalData.GetRarity(info.rarity)
	local chars = {}
	for _, code in utf8.codes(info.name) do
		table.insert(chars, utf8.char(code))
	end
	local letterIdx = {}
	for i, c in ipairs(chars) do
		if c:match("%w") then
			table.insert(letterIdx, i)
		end
	end
	-- random order, like TFFA ("_OB__" then "COB__")
	for i = #letterIdx, 2, -1 do
		local j = math.random(1, i)
		letterIdx[i], letterIdx[j] = letterIdx[j], letterIdx[i]
	end

	local shown = {}
	slotsText.Text = slotsFor(chars, shown)
	slotsText.Visible = true
	nameText.Visible = false
	infoText.Visible = false
	newBadge.Visible = false
	continueText.Visible = false
	reveal.Visible = true
	revealScale.Scale = 0.6
	TweenService:Create(revealScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

	task.spawn(function()
		-- fill letters in during the suspense; the last one is saved for the moment the
		-- animal pops out (revealTime seconds after the food landed)
		local startTime = os.clock()
		local revealTime = info.revealTime or 1.8
		local step = (revealTime - 0.35) / math.max(#letterIdx, 1)
		task.wait(0.2)
		for k = 1, #letterIdx - 1 do
			if token ~= revealToken then
				return
			end
			shown[letterIdx[k]] = true
			slotsText.Text = slotsFor(chars, shown)
			task.wait(step)
		end
		local left = startTime + revealTime - os.clock()
		if left > 0 then
			task.wait(left)
		end
		if token ~= revealToken then
			return
		end

		-- the big reveal
		slotsText.Visible = false
		nameText.Text = string.upper(info.name)
		paintRarity(nameText, info.rarity)
		nameText.Visible = true
		nameScale.Scale = 1.6
		TweenService:Create(nameScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

		local function byte(x) return math.floor(x * 255 + 0.5) end
		local rarityHex = string.format("#%02X%02X%02X", byte(r.color.R), byte(r.color.G), byte(r.color.B))
		if info.inventoryFull then
			infoText.Text = "Bag full! Make room to keep more"
			infoText.TextColor3 = Color3.fromRGB(255, 110, 110)
		else
			infoText.Text = ('%s/s  ·  <font color="%s">%s</font>'):format(
				AnimalData.FormatMoney(info.income or 0),
				r.rainbow and "#FF4FD8" or rarityHex,
				string.upper(info.rarity)
			)
			infoText.TextColor3 = Color3.fromRGB(120, 255, 120)
		end
		infoText.Visible = true

		if info.isNew and not info.inventoryFull then
			newBadge.Visible = true
			badgeScale.Scale = 0.2
			TweenService:Create(badgeScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end

		if (AnimalData.RarityIndex[info.rarity] or 1) >= 4 then
			tint.BackgroundColor3 = r.color
			tint.BackgroundTransparency = 0.55
			TweenService:Create(tint, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
		end

		task.wait(0.5)
		if token ~= revealToken then
			return
		end
		continueText.Visible = true
		canContinue = true
	end)
end

AnimalIncoming.OnClientEvent:Connect(startReveal)

-- tap / click anywhere (or A / X / R2 on a controller, E on PC) to continue
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not canContinue then
		return
	end
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
		or input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonA
		or input.KeyCode == Enum.KeyCode.ButtonX or input.KeyCode == Enum.KeyCode.ButtonR2 then
		endReveal()
	end
end)

-- if you leave throw mode / respawn mid-reveal, don't leave it stuck on screen
player.CharacterAdded:Connect(function()
	if reveal.Visible then
		endReveal()
	end
end)
