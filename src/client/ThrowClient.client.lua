-- Script 2 (client): cliff-edge throw mode, the 1-20 meter, wind-up pose, chase camera,
-- PERFECT/GREAT text and the zone banner.
-- Nov 21: TFFA-style feel: movie bars on release, close-up of the throw, low chase camera
-- with a white trail on the ground, and a ground-level close-up at the landing that waits
-- for the catch reveal (CatchClient) and your tap to continue.
-- Throw Food For Dinosaurs
-- Put this file in: src/client/ThrowClient.client.lua
--
-- Walk up to the cliff edge anywhere -> throw mode starts by itself.
-- The arrow on the chunky bar next to you slides up and down. Stop it to throw:
--   PC: click (or E)   Phone: tap THROW   Controller: R2 or X
-- 20 = strongest, 1 = weakest. Walk backwards, press Jump, or press EXIT to leave.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local EnterThrow = remotes:WaitForChild("EnterThrow")
local LeaveThrow = remotes:WaitForChild("LeaveThrow")
local ThrowState = remotes:WaitForChild("ThrowState")
local ThrowFood = remotes:WaitForChild("ThrowFood")
local ThrowResult = remotes:WaitForChild("ThrowResult")
local FoodThrown = remotes:WaitForChild("FoodThrown")
local AnimalIncoming = remotes:WaitForChild("AnimalIncoming")

local map = workspace:WaitForChild("Map")
local throwArea = map:WaitForChild("ThrowingArea")
local zonesFolder = map:WaitForChild("Zones")

-- ===== Feel settings =====
local SWEEP_TIME = 0.85 -- seconds for the marker to go from 1 to 20
local ENTER_RANGE = 8 -- how close to the edge before throw mode starts
local CHASE_DISTANCE = 14 -- how far behind the food the camera rides
local CHASE_HEIGHT = 5 -- low over the food, like TFFA
local RELEASE_CAM_TIME = 0.55 -- seconds of the close-up behind your head as you throw
local LAND_CAM_OFFSET = Vector3.new(0, 4, -11) -- ground-level close-up: just above, cliff side of the food
local LAND_CAM_TRIES = { -- tried in order until one can see the food
	LAND_CAM_OFFSET,
	Vector3.new(0, 8, -13),
	Vector3.new(0, 14, -16),
	Vector3.new(0, 22, -18),
	Vector3.new(0, 35, -22),
}
local NO_ANIMAL_WAIT = 4 -- if no animal shows up this long after landing, go back
local BASE_FOV = 70
local SUSPENSE_ZOOM = 24 -- how many degrees the camera zooms in during the suspense
local CATCH_FAILSAFE = 40 -- never stay on the landing longer than this (normally you tap to continue)

-- Throw animations (published to the Steenis Studios group)
local WINDUP_ANIM_ID = "rbxassetid://81044818542041" -- loops while the meter moves
local RELEASE_ANIM_ID = "rbxassetid://140039909297450" -- plays once when you throw

-- the food models live in ReplicatedStorage.FoodModels (Nov 27); the coloured blocks in
-- src/shared/Animals.luau (FoodLooks) are only a fallback if a model is missing
local FOODS = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Animals")).FoodLooks
local FoodVisual = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FoodVisual"))
local HAND_FOOD_SIZE = 1.3 -- studs: the longest side of the food in your hand

local ZONE_EMOJI = {
	["Plains"] = "🌿",
	["Jagged Cliffs"] = "⛰️",
	["Forest"] = "🌲",
	["Jungle"] = "🌴",
	["Desert"] = "🏜️",
	["Rainforest"] = "🌧️",
	["Swamp"] = "🐊",
	["Tundra"] = "🍂",
	["Prehistoric Ocean"] = "🌊",
	["Glaciers"] = "🧊",
	["Crystal Caves"] = "💎",
	["Volcano"] = "🌋",
	["Dino Galaxy"] = "🌌",
}

local RATINGS = { -- checked top to bottom
	{ min = 20, text = "PERFECT!", color = Color3.fromRGB(255, 215, 0), flash = true },
	{ min = 16, text = "GREAT!", color = Color3.fromRGB(90, 230, 90) },
	{ min = 11, text = "GOOD", color = Color3.fromRGB(100, 200, 255) },
	{ min = 6, text = "OK", color = Color3.fromRGB(255, 255, 255) },
	{ min = 1, text = "WEAK...", color = Color3.fromRGB(190, 190, 190) },
}

-- ===== Map info =====
local edgeZ = throwArea.Position.Z + throwArea.Size.Z / 2
local floorY = throwArea.Position.Y + throwArea.Size.Y / 2
local halfWidth = throwArea.Size.X / 2

local zones = {}
for _, z in ipairs(zonesFolder:GetChildren()) do
	if z:IsA("BasePart") and z:GetAttribute("ZoneId") then
		table.insert(zones, {
			name = z:GetAttribute("ZoneName"),
			startZ = z.Position.Z - z.Size.Z / 2,
			endZ = z.Position.Z + z.Size.Z / 2,
		})
	end
end
local function zoneAt(zPos)
	for _, z in ipairs(zones) do
		if zPos >= z.startZ and zPos <= z.endZ then
			return z.name
		end
	end
	return nil
end
local function zoneText(name)
	local e = ZONE_EMOJI[name] or "🦖"
	return e .. " " .. name .. " " .. e
end

-- ===== UI =====
local gui = Instance.new("ScreenGui")
gui.Name = "ThrowGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = parent
end
local function stroke(parent, thickness, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 3
	s.Color = color or Color3.new(0, 0, 0)
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end
-- UI tweaks #1 (Nov 24): every label gets the thick cartoon outline (UIStroke) like the Bag and the cash
local INK = Color3.fromRGB(35, 30, 40)
local function textStroke(t, thickness)
	local s = Instance.new("UIStroke")
	s.Name = "TextOutline"
	s.Thickness = thickness or 3
	s.Color = INK
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Parent = t
	return s
end
local function label(parent, props)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 1
	local outline = props.Outline
	props.Outline = nil
	for k, v in pairs(props) do
		t[k] = v
	end
	if outline ~= false then
		textStroke(t, outline or 3)
	end
	t.Parent = parent
	return t
end
local function button(parent, props)
	local b = Instance.new("TextButton")
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.AutoButtonColor = false
	for k, v in pairs(props) do
		b[k] = v
	end
	b.Parent = parent
	corner(b, 16)
	stroke(b, 4, INK)
	textStroke(b, 2.5)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = b
	return b
end

-- Vertical meter (option A: chunky tube + arrow), floats right next to your character
local meter = Instance.new("Frame")
meter.Name = "Meter"
meter.AnchorPoint = Vector2.new(0, 0.5)
meter.Position = UDim2.new(0.5, 0, 0.5, 0)
meter.Size = UDim2.new(0, 150, 0.42, 0)
meter.BackgroundTransparency = 1
meter.Visible = false
meter.Parent = gui
local meterLimit = Instance.new("UISizeConstraint")
meterLimit.MinSize = Vector2.new(150, 200)
meterLimit.MaxSize = Vector2.new(150, 330)
meterLimit.Parent = meter
local meterScale = Instance.new("UIScale") -- little pop when it shows up
meterScale.Parent = meter

local GOLD = Color3.fromRGB(255, 200, 40)
local bar = Instance.new("Frame")
bar.Name = "Bar"
bar.Position = UDim2.new(0, 34, 0, 0)
bar.Size = UDim2.new(0, 46, 1, 0)
bar.BackgroundColor3 = GOLD -- the gold PERFECT cap is the bar itself; the bands cover the rest
bar.Parent = meter
corner(bar, 18)
stroke(bar, 5, INK)

-- color bands, bottom to top; they match the rating you get (gold cap on top = 20 PERFECT)
local bands = {
	{ from = 0.00, to = 0.32, color = Color3.fromRGB(235, 70, 60), round = true }, -- 1-5 WEAK
	{ from = 0.25, to = 0.50, color = Color3.fromRGB(245, 150, 40) }, -- 6-10 OK
	{ from = 0.50, to = 0.75, color = Color3.fromRGB(160, 215, 70) }, -- 11-15 GOOD
	{ from = 0.75, to = 0.95, color = Color3.fromRGB(80, 175, 50) }, -- 16-19 GREAT
}
for i, b in ipairs(bands) do
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0, 1)
	f.Position = UDim2.new(0, 0, 1 - b.from, 0)
	f.Size = UDim2.new(1, 0, b.to - b.from, 0)
	f.BackgroundColor3 = b.color
	f.ZIndex = 1 + i
	f.Parent = bar
	if b.round then
		corner(f, 18)
	end
end
local goldLine = Instance.new("Frame") -- black line under the gold cap
goldLine.BorderSizePixel = 0
goldLine.AnchorPoint = Vector2.new(0, 0.5)
goldLine.Position = UDim2.new(0, 0, 0.05, 0)
goldLine.Size = UDim2.new(1, 0, 0, 4)
goldLine.BackgroundColor3 = INK
goldLine.ZIndex = 6
goldLine.Parent = bar
local shine = Instance.new("Frame") -- cartoon highlight stripe
shine.BorderSizePixel = 0
shine.Position = UDim2.new(0, 7, 0.08, 0)
shine.Size = UDim2.new(0, 7, 0.82, 0)
shine.BackgroundColor3 = Color3.new(1, 1, 1)
shine.BackgroundTransparency = 0.55
shine.ZIndex = 7
shine.Parent = bar
corner(shine, 4)

label(meter, { Text = "⭐", Position = UDim2.new(0, 78, 0, -14), Size = UDim2.new(0, 30, 0, 30), Outline = false })

-- white arrow on the left that slides up and down
local marker = label(meter, {
	Name = "Marker",
	Text = "▶",
	Font = Enum.Font.GothamBlack,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 2, 1, 0),
	Size = UDim2.new(0, 34, 0, 34),
	TextColor3 = Color3.new(1, 1, 1),
	Outline = 3,
	ZIndex = 8,
})
-- big number on the right that rides with the arrow
local liveNumber = label(meter, {
	Name = "LiveNumber",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 88, 1, 0),
	Size = UDim2.new(0, 62, 0, 50),
	Text = "1",
	Outline = 4, -- thick cartoon outline on the number
	ZIndex = 8,
})
local numberScale = Instance.new("UIScale")
numberScale.Parent = liveNumber

local throwButton = button(gui, {
	Name = "ThrowButton",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -30),
	Size = UDim2.new(0, 260, 0, 78),
	BackgroundColor3 = Color3.fromRGB(255, 140, 0),
	Text = UserInputService.TouchEnabled and "TAP TO THROW" or "CLICK TO THROW",
	Visible = false,
})
local exitButton = button(gui, {
	Name = "ExitButton",
	Position = UDim2.new(0, 20, 0, 80),
	Size = UDim2.new(0, 130, 0, 56),
	BackgroundColor3 = Color3.fromRGB(235, 75, 70),
	Text = "EXIT",
	Visible = false,
})
local hint = label(gui, {
	Name = "Hint",
	Text = "Walk to the cliff edge to throw!",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -40),
	Size = UDim2.new(0, 460, 0, 40),
	Outline = 3,
	Visible = false,
})

-- Zone banner across the top while your food flies
-- (UI tweaks #1, user's pick: "Steal an Egg!" style: big white outlined text on a faded dark strip)
local BANNER_SIZE = UDim2.new(0, 760, 0, 86)
local banner = Instance.new("Frame")
banner.Name = "ZoneBanner"
banner.AnchorPoint = Vector2.new(0.5, 0)
banner.Position = UDim2.new(0.5, 0, 0, 72)
banner.Size = BANNER_SIZE
banner.BackgroundColor3 = Color3.new(0, 0, 0)
banner.BackgroundTransparency = 0.45
banner.BorderSizePixel = 0
banner.Visible = false
banner.Parent = gui
local bannerFade = Instance.new("UIGradient") -- strip fades out at both ends
bannerFade.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.22, 0),
	NumberSequenceKeypoint.new(0.78, 0),
	NumberSequenceKeypoint.new(1, 1),
})
bannerFade.Parent = banner
local bannerText = label(banner, {
	Name = "Text",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0.86, 0, 1, -8),
	Text = "",
	Outline = 5,
})
local landText = label(gui, {
	Name = "LandText",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 166),
	Size = UDim2.new(0, 460, 0, 38),
	Text = "",
	Visible = false,
})

-- Rating pop-up (PERFECT! / GREAT! ...)
local ratingHolder = Instance.new("Frame")
ratingHolder.AnchorPoint = Vector2.new(0.5, 0.5)
ratingHolder.Position = UDim2.new(0.5, 0, 0.38, 0)
ratingHolder.Size = UDim2.new(0, 300, 0, 112)
ratingHolder.BackgroundTransparency = 1
ratingHolder.Visible = false
ratingHolder.Parent = gui
local ratingScale = Instance.new("UIScale")
ratingScale.Parent = ratingHolder
local ratingText = label(ratingHolder, { Size = UDim2.new(1, 0, 0, 64), Text = "", Outline = 5 })
local ratingNumber =
	label(ratingHolder, { Position = UDim2.new(0, 0, 0, 66), Size = UDim2.new(1, 0, 0, 42), Text = "", Outline = 4 })

-- Movie bars (top + bottom) while the throw plays out
local letterbox = {}
for i, side in ipairs({ 0, 1 }) do
	local f = Instance.new("Frame")
	f.Name = i == 1 and "LetterboxTop" or "LetterboxBottom"
	f.AnchorPoint = Vector2.new(0, side)
	f.Position = UDim2.new(0, 0, side, 0)
	f.Size = UDim2.new(1, 0, 0, 0)
	f.BackgroundColor3 = Color3.new(0, 0, 0)
	f.BorderSizePixel = 0
	f.ZIndex = 0
	f.Parent = gui
	letterbox[i] = f
end
local function setLetterbox(on)
	for _, f in ipairs(letterbox) do
		TweenService
			:Create(f, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { Size = UDim2.new(1, 0, on and 0.11 or 0, 0) })
			:Play()
	end
end

-- Dark edges around the screen during the landing close-up
local vignette = Instance.new("Frame")
vignette.Name = "Vignette"
vignette.Size = UDim2.fromScale(1, 1)
vignette.BackgroundTransparency = 1
vignette.Visible = false
vignette.ZIndex = 0
vignette.Parent = gui
local vignetteEdges = {}
for _, e in ipairs({
	{ pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(1, 0.28), rot = 90 }, -- top: dark at the top edge
	{ pos = UDim2.fromScale(0, 0.72), size = UDim2.fromScale(1, 0.28), rot = -90 }, -- bottom
	{ pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(0.22, 1), rot = 0 }, -- left
	{ pos = UDim2.fromScale(0.78, 0), size = UDim2.fromScale(0.22, 1), rot = 180 }, -- right
}) do
	local f = Instance.new("Frame")
	f.Position = e.pos
	f.Size = e.size
	f.BackgroundColor3 = Color3.new(0, 0, 0)
	f.BorderSizePixel = 0
	f.BackgroundTransparency = 1
	f.ZIndex = 0
	f.Parent = vignette
	local g = Instance.new("UIGradient")
	g.Rotation = e.rot
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	g.Parent = f
	table.insert(vignetteEdges, f)
end
-- whole-screen dimming that builds up during the suspense
local dim = Instance.new("Frame")
dim.Name = "SuspenseDim"
dim.Size = UDim2.fromScale(1, 1)
dim.BackgroundColor3 = Color3.new(0, 0, 0)
dim.BackgroundTransparency = 1
dim.BorderSizePixel = 0
dim.ZIndex = 0
dim.Parent = vignette

-- darkness 0..1: how dark the edges (and the whole screen) are right now
local function setDarkness(darkness)
	vignette.Visible = darkness > 0.01
	for _, f in ipairs(vignetteEdges) do
		f.BackgroundTransparency = 1 - darkness
	end
	dim.BackgroundTransparency = 1 - 0.5 * math.max(darkness - 0.4, 0) / 0.6
end

local function setVignette(on)
	if on then
		vignette.Visible = true
	end
	if not on then
		dim.BackgroundTransparency = 1
	end
	for _, f in ipairs(vignetteEdges) do
		TweenService:Create(f, TweenInfo.new(0.4), { BackgroundTransparency = on and 0 or 1 }):Play()
	end
	if not on then
		task.delay(0.4, function()
			if vignetteEdges[1].BackgroundTransparency >= 0.99 then
				vignette.Visible = false
			end
		end)
	end
end

local flash = Instance.new("Frame")
flash.Name = "Flash"
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = Color3.new(1, 1, 1)
flash.BackgroundTransparency = 1
flash.ZIndex = 10
flash.Parent = gui

local ratingToken = 0
local function showRating(n)
	local r = RATINGS[#RATINGS]
	for _, candidate in ipairs(RATINGS) do
		if n >= candidate.min then
			r = candidate
			break
		end
	end
	ratingToken += 1
	local my = ratingToken
	ratingText.Text = r.text
	ratingText.TextColor3 = r.color
	ratingText.TextTransparency, ratingText.TextOutline.Transparency = 0, 0
	ratingNumber.Text = tostring(n)
	ratingNumber.TextColor3 = r.color
	ratingNumber.TextTransparency, ratingNumber.TextOutline.Transparency = 0, 0
	ratingHolder.Position = UDim2.new(0.5, 0, 0.32, 0) -- upper middle, clear of the meter and buttons
	ratingHolder.Visible = true
	ratingHolder.Rotation = math.random(-8, 8)
	ratingScale.Scale = 0.3
	TweenService:Create(
		ratingScale,
		TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Scale = r.flash and 1.25 or 1 }
	):Play()
	TweenService:Create(ratingHolder, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Rotation = 0 }):Play()
	if r.flash then
		flash.BackgroundTransparency = 0.3
		TweenService:Create(flash, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	end
	task.delay(1.4, function()
		if my ~= ratingToken then
			return
		end
		local fade = TweenInfo.new(0.4)
		TweenService:Create(ratingText, fade, { TextTransparency = 1 }):Play()
		TweenService:Create(ratingNumber, fade, { TextTransparency = 1 }):Play()
		TweenService:Create(ratingText.TextOutline, fade, { Transparency = 1 }):Play()
		TweenService:Create(ratingNumber.TextOutline, fade, { Transparency = 1 }):Play()
	end)
end

-- ===== State =====
local active = false
local standCF, throwCamCF = nil, nil
local markerStart = 0
local busyUntil = 0 -- can't throw again until the camera is back
local waiting = false -- threw, waiting for the server's answer
local followUntil = 0
local trackedFood, chaseDir = nil, Vector3.new(0, 0, 1)
local landedAt, holdUntil = nil, 0
local currentZone = nil
local enterCooldown = 0
local leaveCooldown = 0
local windTrack, releaseTrack = nil, nil
local handFood = nil -- the food model (or fallback block) welded to your hand
local handVisible = true
local setHandVisible -- defined after setupStance
local releaseCamUntil = 0
local catchPending = false -- food has landed, waiting for the catch reveal + tap
local sawCatch = false -- CatchClient started a reveal for this throw
local landedTime = 0
local landCamPos = nil -- where the landing close-up camera sits (moved in if a cliff is in the way)
local trailFolder = workspace:FindFirstChild("ThrowTrails") or Instance.new("Folder")
trailFolder.Name = "ThrowTrails"
trailFolder.Parent = workspace
local myTrail = {} -- ground trail segments of my current throw

local function clearTrail()
	local parts = myTrail
	myTrail = {}
	for _, seg in ipairs(parts) do
		TweenService:Create(seg, TweenInfo.new(0.5), { Transparency = 1 }):Play()
		task.delay(0.5, function()
			seg:Destroy()
		end)
	end
end

-- Back to the meter after a catch (tap to continue), or if nothing came
local function finishCatch()
	if not catchPending then
		return
	end
	catchPending = false
	sawCatch = false
	landedAt = nil
	holdUntil = 0
	busyUntil = os.clock() + 0.5
	markerStart = os.clock() + 0.5 -- meter restarts from the bottom
	revealAt = nil
	setVignette(false)
	setLetterbox(false)
	clearTrail()
	workspace.CurrentCamera.FieldOfView = BASE_FOV
end

-- An animal is on its way for my food. The suspense (zoom + darkening) runs until revealAt,
-- when it pops out: flash, zoom back out, screen brightens.
local revealStart, revealAt, revealFlashed = 0, nil, false
AnimalIncoming.OnClientEvent:Connect(function(info)
	sawCatch = true
	revealStart = os.clock()
	revealAt = os.clock() + (info and info.revealTime or 2)
	revealFlashed = false
end)
-- CatchClient sets CatchShowing = false after you tap to continue
player:GetAttributeChangedSignal("CatchShowing"):Connect(function()
	if player:GetAttribute("CatchShowing") == false and catchPending then
		finishCatch()
	end
end)

local function lerp(a, b, t)
	return a + (b - a) * t
end
local function markerValue(t)
	local m = (t / SWEEP_TIME) % 2
	return m <= 1 and m or 2 - m -- 0 -> 1 -> 0 ...
end
local function markerNumber(m)
	return math.clamp(math.floor(m * 20) + 1, 1, 20)
end

local function setupStance(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if animator then
		local wind = Instance.new("Animation")
		wind.AnimationId = WINDUP_ANIM_ID
		windTrack = animator:LoadAnimation(wind)
		windTrack.Looped = true
		windTrack.Priority = Enum.AnimationPriority.Action
		local throw = Instance.new("Animation")
		throw.AnimationId = RELEASE_ANIM_ID
		releaseTrack = animator:LoadAnimation(throw)
		releaseTrack.Looped = false
		releaseTrack.Priority = Enum.AnimationPriority.Action2
		windTrack:Play(0.2)
	end
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	if hand then
		local foodName = player:GetAttribute("EquippedFood") or "Orange"
		local model = FoodVisual.Clone(foodName)
		if model then
			-- the real food model, shrunk to fit in the hand
			local size = FoodVisual.Size(model)
			local longest = math.max(size.X, size.Y, size.Z)
			model:ScaleTo(model:GetScale() * HAND_FOOD_SIZE / longest)
			model.Name = "HandFood"
			FoodVisual.MakeLoose(model)
			FoodVisual.Place(model, hand.CFrame * CFrame.new(0, -0.6, -0.3))
			FoodVisual.WeldTo(model, hand)
			model.Parent = char
			handFood = model
		else
			local look = FOODS[foodName] or FOODS.Orange
			local block = Instance.new("Part")
			block.Name = "HandFood"
			block.Size = look.size * 0.55
			block.Color = look.color
			block.Material = Enum.Material.SmoothPlastic
			block.CanCollide = false
			block.CanQuery = false
			block.CanTouch = false
			block.Massless = true
			block.CFrame = hand.CFrame * CFrame.new(0, -0.6, -0.3)
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = block
			weld.Parent = block
			block.Parent = char
			handFood = block
		end
		handVisible = true
	end
end

-- show/hide the food in the hand (works for the model and the fallback block)
function setHandVisible(visible)
	if not handFood or handVisible == visible then
		return
	end
	handVisible = visible
	local parts = handFood:IsA("BasePart") and { handFood } or handFood:GetDescendants()
	for _, p in ipairs(parts) do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = visible and 0 or 1
		end
	end
end

local function clearStance()
	if windTrack then
		windTrack:Stop(0.2)
	end
	if releaseTrack then
		releaseTrack:Stop(0.2)
	end
	windTrack, releaseTrack = nil, nil
	if handFood then
		handFood:Destroy()
	end
	handFood = nil
end

local function enterMode(stand)
	local char = player.Character
	if not char then
		return
	end
	active = true
	standCF = stand
	-- camera between behind and beside you, looking out over the zones
	-- close over-the-shoulder: you on the left, the zones ahead on the right
	local camPos = (stand * CFrame.new(4.5, 2.2, 7.5)).Position
	local lookAt = (stand * CFrame.new(2, 0.5, -30)).Position
	throwCamCF = CFrame.lookAt(camPos, lookAt)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	markerStart = os.clock()
	meter.Visible = false
	throwButton.Visible = true
	exitButton.Visible = true
	hint.Visible = false
	setupStance(char)
end

local function exitMode()
	if not active then
		return
	end
	active = false
	enterCooldown = os.clock() + 1.5
	clearStance()
	meter.Visible = false
	throwButton.Visible = false
	exitButton.Visible = false
	banner.Visible = false
	landText.Visible = false
	currentZone = nil
	if catchPending then
		finishCatch()
	end
	setLetterbox(false)
	setVignette(false)
	workspace.CurrentCamera.FieldOfView = BASE_FOV
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		cam.CameraSubject = hum
	end
end

ThrowState.OnClientEvent:Connect(function(state)
	if state.active then
		enterMode(state.stand)
	else
		exitMode()
	end
end)

player.CharacterAdded:Connect(function()
	active = false
	clearStance()
	meter.Visible, throwButton.Visible, exitButton.Visible = false, false, false
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
end)

local function tryLeave()
	if not active or os.clock() < leaveCooldown then
		return
	end
	leaveCooldown = os.clock() + 1
	LeaveThrow:FireServer()
end

-- ===== Throwing =====
local function tryThrow()
	if not active or waiting or os.clock() < busyUntil then
		return
	end
	if catchPending or player:GetAttribute("CatchShowing") then
		return
	end -- that tap is for "continue"
	local m = markerValue(os.clock() - markerStart)
	local n = markerNumber(m)
	marker.Position = UDim2.new(0, 2, 1 - m, 0)
	liveNumber.Position = UDim2.new(0, 88, 1 - m, 0)
	liveNumber.Text = tostring(n)
	waiting = true
	busyUntil = os.clock() + 10 -- until the server answers
	followUntil = os.clock() + 0.6
	releaseCamUntil = os.clock() + RELEASE_CAM_TIME
	sawCatch = false
	setLetterbox(true)
	if windTrack then
		windTrack:Stop(0.05)
	end
	if releaseTrack then
		releaseTrack:Play(0.05)
	end
	task.delay(0.15, function()
		setHandVisible(false) -- food leaves the hand mid-swing
	end)
	showRating(n)
	ThrowFood:FireServer(n)
end

throwButton.Activated:Connect(tryThrow)
exitButton.Activated:Connect(tryLeave)
UserInputService.JumpRequest:Connect(tryLeave)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if
		input.UserInputType == Enum.UserInputType.MouseButton1
		or input.KeyCode == Enum.KeyCode.E
		or input.KeyCode == Enum.KeyCode.ButtonR2
		or input.KeyCode == Enum.KeyCode.ButtonX
	then
		tryThrow()
	end
end)

-- ===== Every frame: entering, leaving, meter, pose =====
RunService.RenderStepped:Connect(function()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then
		return
	end
	local now = os.clock()
	local p = hrp.Position

	if not active then
		local onStrip = math.abs(p.X) < halfWidth
			and p.Z > throwArea.Position.Z - throwArea.Size.Z / 2 - 10
			and p.Z < edgeZ + 2
			and math.abs(p.Y - floorY) < 10
		hint.Visible = onStrip
		if onStrip and p.Z > edgeZ - ENTER_RANGE and now > enterCooldown then
			enterCooldown = now + 1
			EnterThrow:FireServer()
		end
		return
	end

	-- walking backwards leaves throw mode
	if standCF and hum.MoveDirection:Dot(standCF.LookVector) < -0.6 then
		tryLeave()
	end

	if waiting and now > busyUntil then -- server never answered
		waiting = false
		setLetterbox(false)
	end
	-- landed but no animal came (or the reveal never ended): go back to the meter
	if catchPending then
		local noAnimal = not sawCatch and now > landedTime + NO_ANIMAL_WAIT
		if noAnimal or now > landedTime + CATCH_FAILSAFE then
			player:SetAttribute("CatchShowing", nil)
			finishCatch()
		end
	end
	local ready = not waiting and now >= busyUntil
	if ready then
		local m = markerValue(now - markerStart)
		local n = markerNumber(m)
		marker.Position = UDim2.new(0, 2, 1 - m, 0)
		liveNumber.Position = UDim2.new(0, 88, 1 - m, 0)
		liveNumber.Text = tostring(n)
		local perfect = n == 20
		liveNumber.TextColor3 = perfect and GOLD or Color3.new(1, 1, 1)
		marker.TextColor3 = perfect and GOLD or Color3.new(1, 1, 1)
		numberScale.Scale = perfect and 1.3 or 1
		setHandVisible(true)
		if windTrack and not windTrack.IsPlaying then
			windTrack:Play(0.3)
		end -- back into the wind-up
	end
	throwButton.BackgroundColor3 = ready and Color3.fromRGB(255, 140, 0) or Color3.fromRGB(150, 150, 150)
	throwButton.Visible = ready -- hidden during the flight and the catch

	-- keep the meter floating just to the right of your character
	local cam = workspace.CurrentCamera
	local showMeter = ready and not trackedFood and os.clock() >= holdUntil
	if showMeter and standCF then
		local spot = (standCF * CFrame.new(2.2, 1.5, 0)).Position
		local screen, onScreen = cam:WorldToViewportPoint(spot)
		local vp = cam.ViewportSize
		if onScreen then
			local x = math.clamp(screen.X, 20, vp.X - 170)
			local y = math.clamp(screen.Y, 180, vp.Y - 180)
			meter.Position = UDim2.new(0, x, 0, y)
		end
		if not meter.Visible then
			meter.Visible = true
			meterScale.Scale = 0.6
			TweenService
				:Create(meterScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
				:Play()
		end
	elseif not ready and meter.Visible and os.clock() > followUntil then
		meter.Visible = false -- hide while the camera chases the food
	end
end)

-- ===== Camera =====
RunService:BindToRenderStep("ThrowCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not active or not throwCamCF then
		return
	end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local goal, speed
	if os.clock() < releaseCamUntil and standCF then
		-- close-up right behind your head as your arm whips forward
		local camPos = (standCF * CFrame.new(1.1, 2.9, 3.6)).Position
		goal = CFrame.lookAt(camPos, (standCF * CFrame.new(0.4, 1.2, -25)).Position)
		speed = 18
	elseif trackedFood and trackedFood.Parent then
		-- ride behind the food, looking where it's going
		local pos = trackedFood.Position
		local flatDir = Vector3.new(chaseDir.X, 0, chaseDir.Z)
		flatDir = flatDir.Magnitude > 0.01 and flatDir.Unit or Vector3.new(0, 0, 1)
		-- ride behind and above the food, looking ahead and down so you see the zones go by
		goal = CFrame.lookAt(
			pos - flatDir * CHASE_DISTANCE + Vector3.new(0, CHASE_HEIGHT, 0),
			pos + flatDir * 40 - Vector3.new(0, 8, 0)
		)
		speed = 9
	elseif landedAt and os.clock() < holdUntil then
		-- ground-level close-up of the food
		local now = os.clock()
		local base = landCamPos or (landedAt + LAND_CAM_OFFSET)
		local focus = landedAt + Vector3.new(0, 1.5, 0)
		local fov = BASE_FOV
		local darkness = 0.3
		if revealAt and now < revealAt then
			-- SUSPENSE: zoom in, pulsing in and out like a heartbeat, edges closing in
			local p = math.clamp((now - revealStart) / math.max(revealAt - revealStart, 0.1), 0, 1)
			local pulse = math.sin((now - revealStart) * (6 + 10 * p)) * 3 * p
			fov = BASE_FOV - SUSPENSE_ZOOM * p ^ 1.4 + pulse
			base = base:Lerp(focus, 0.2 * p) -- creep closer
			local shake = 0.12 * p * p
			base += Vector3.new((math.random() - 0.5) * shake, (math.random() - 0.5) * shake, 0)
			darkness = 0.3 + 0.7 * p
		elseif revealAt then
			-- REVEAL: white flash, quick zoom back out, screen brightens
			local t = now - revealAt
			if not revealFlashed then
				revealFlashed = true
				flash.BackgroundTransparency = 0.15
				TweenService:Create(
					flash,
					TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 1 }
				):Play()
			end
			fov = BASE_FOV + 12 * math.exp(-5 * t) - 4 * math.exp(-1.5 * t)
			darkness = 0.3 * math.clamp(t / 0.6, 0, 1) -- brightens, then the light edges come back
		end
		cam.FieldOfView = cam.FieldOfView + (fov - cam.FieldOfView) * math.min(dt * 14, 1)
		setDarkness(darkness)
		goal = CFrame.lookAt(base, focus)
		speed = 12
	else
		goal = throwCamCF
		speed = 3
	end
	cam.CFrame = cam.CFrame:Lerp(goal, 1 - math.exp(-dt * speed))

	-- zone banner while your food is out there
	local watchPos = trackedFood and trackedFood.Parent and trackedFood.Position or nil
	if watchPos then
		local z = zoneAt(watchPos.Z)
		if z and z ~= currentZone then
			currentZone = z
			bannerText.Text = zoneText(z)
			banner.Visible = true
			banner.Size = UDim2.new(0, 640, 0, 70)
			TweenService:Create(banner, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = BANNER_SIZE }):Play()
		end
	else
		if currentZone then
			currentZone = nil
			banner.Visible = false
			landText.Visible = false
		end
	end
end)

-- ===== Food flights (drawn on every player's screen) =====
local flying = workspace:FindFirstChild("FlyingFood") or Instance.new("Folder")
flying.Name = "FlyingFood"
flying.Parent = workspace

FoodThrown.OnClientEvent:Connect(function(d)
	-- p = the flying box (moved every frame); the food's model rides on it, the box stays invisible
	local p = Instance.new("Part")
	p.Size = d.size
	p.Color = d.color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CFrame = CFrame.new(d.from)
	local model = d.name and FoodVisual.Clone(d.name)
	if model then
		p.Transparency = 1
		FoodVisual.MakeLoose(model)
		FoodVisual.Place(model, p.CFrame)
		FoodVisual.WeldTo(model, p)
		model.Parent = p
	end
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.6, 0)
	a0.Parent = p
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -0.6, 0)
	a1.Parent = p
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Lifetime = 1.2
	trail.Color = ColorSequence.new(d.color)
	trail.Transparency = NumberSequence.new(0, 1)
	trail.Parent = p
	p.Parent = flying

	local mine = d.ownerUserId == player.UserId
	if mine then
		trackedFood = p
		chaseDir = Vector3.new(0, 0.6, 1).Unit
		clearTrail()
	end

	-- white trail on the ground under my food (TFFA-style), laid in short pieces
	local trailParams = RaycastParams.new()
	trailParams.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { flying, trailFolder, zonesFolder }
	for _, name in ipairs({ "Food", "Animals" }) do
		local f = workspace:FindFirstChild(name)
		if f then
			table.insert(ignore, f)
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			table.insert(ignore, plr.Character)
		end
	end
	trailParams.FilterDescendantsInstances = ignore
	local lastGround = nil
	local function groundBelow(pos)
		local hit = workspace:Raycast(pos + Vector3.new(0, 5, 0), Vector3.new(0, -3000, 0), trailParams)
		return hit and hit.Position or nil
	end
	local function laySegment(a, b)
		local length = (b - a).Magnitude
		if length < 0.5 then
			return
		end
		local seg = Instance.new("Part")
		seg.Anchored = true
		seg.CanCollide = false
		seg.CanQuery = false
		seg.CanTouch = false
		seg.CastShadow = false
		seg.Material = Enum.Material.Neon
		seg.Color = Color3.new(1, 1, 1)
		seg.Transparency = 0.35
		seg.Size = Vector3.new(1.4, 0.15, length + 0.4)
		seg.CFrame = CFrame.lookAt((a + b) / 2, b) + Vector3.new(0, 0.1, 0)
		seg.Parent = trailFolder
		table.insert(myTrail, seg)
	end

	local t0 = os.clock()
	local last = d.from
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local a = math.min((os.clock() - t0) / d.duration, 1)
		local e = 1 - (1 - a) ^ 1.3 -- across: eases off a little toward the end
		local flat = d.from:Lerp(d.to, e)
		local y = lerp(d.from.Y, d.to.Y, a) + 4 * d.arcHeight * a * (1 - a) -- big lob up and down
		local pos = Vector3.new(flat.X, y, flat.Z)
		p.CFrame = CFrame.new(pos) * CFrame.Angles(a * 10, a * 6, 0)
		if mine then
			local vel = pos - last
			if vel.Magnitude > 0.01 then
				chaseDir = chaseDir:Lerp(vel.Unit, 0.15).Unit
			end
			-- lay the ground trail once the food is out over the field
			if pos.Z > edgeZ + 2 then
				local ground = groundBelow(pos)
				if ground then
					if not lastGround then
						lastGround = ground
					elseif ((ground - lastGround) * Vector3.new(1, 0, 1)).Magnitude > 6 then
						laySegment(lastGround, ground)
						lastGround = ground
					end
				end
			end
		end
		last = pos
		if a >= 1 then
			conn:Disconnect()
			if mine and trackedFood == p then
				local ground = groundBelow(d.to)
				if ground and lastGround then
					laySegment(lastGround, ground)
				end
				trackedFood = nil
				landedAt = d.to
				landedTime = os.clock()
				-- landing close-up: try a low spot just above the food on the cliff side first
				-- (TFFA-style); if that spot is inside a rock/step or can't see the food, try
				-- higher and further back until one works
				local target = d.to + Vector3.new(0, 1.5, 0)
				local overlap = OverlapParams.new()
				overlap.FilterType = Enum.RaycastFilterType.Exclude
				overlap.FilterDescendantsInstances = trailParams.FilterDescendantsInstances
				landCamPos = nil
				for _, offset in ipairs(LAND_CAM_TRIES) do
					local spot = d.to + offset
					local blocked = workspace:Raycast(target, spot - target, trailParams)
					local inside = #workspace:GetPartBoundsInRadius(spot, 1.5, overlap) > 0
					if not blocked and not inside then
						landCamPos = spot
						break
					end
				end
				landCamPos = landCamPos or (d.to + LAND_CAM_TRIES[#LAND_CAM_TRIES])
				-- hide "<name>'s Orange" over my own food on my screen, so it doesn't cover the name reveal
				local function hideMyFoodTag()
					local foodFolder = workspace:FindFirstChild("Food")
					if not foodFolder then
						return
					end
					for _, f in ipairs(foodFolder:GetChildren()) do
						local tag = f:FindFirstChild("Tag")
						if tag and f:GetAttribute("OwnerUserId") == player.UserId then
							tag.Enabled = false
						end
					end
				end
				hideMyFoodTag()
				task.delay(0.4, hideMyFoodTag)
				holdUntil = os.clock() + CATCH_FAILSAFE
				catchPending = true
				-- the reveal may already be over if this screen was slow
				if sawCatch and player:GetAttribute("CatchShowing") == false then
					finishCatch()
				end
			end
			p:Destroy()
		end
	end)
end)

ThrowResult.OnClientEvent:Connect(function(result)
	waiting = false
	local flight = result.flightTime or 3
	-- can't throw again until the catch is done (finishCatch shortens this)
	busyUntil = os.clock() + flight + CATCH_FAILSAFE
end)
