-- Bag (client): TFFA-style Animals menu
-- Throw Food For Dinosaurs
-- Put this file in: src/client/BagClient.client.lua
--
-- The Dinos button (dino footprint) on the right edge (or G on PC / Y on a controller) slides a panel in from the right.
--   * Big cards, 3 per row, each with a spinning 3D dino (grey block until the real models exist).
--   * Every dino has its own card. Sort by $/s (default), Rarity or Newest.
--   * EQUIP BEST fills your pen with your best earners. SELL COMMONS sells every Common not in the pen.
--   * Zone tabs and a search box to find dinos.
--   * Tap a card: PLACE / REMOVE and SELL buttons show up on it (sell asks you to tap twice).
-- The server (Pens.server.lua) does the real placing, selling and paying.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local AnimalData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Animals"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local PenAction -- found once the server makes it
task.spawn(function()
	PenAction = remotes:WaitForChild("PenAction", 30)
end)

-- ===== Look =====
local FONT = Enum.Font.FredokaOne
local INK = Color3.fromRGB(35, 30, 40) -- outlines
local WHITE = Color3.new(1, 1, 1)
local GREEN = Color3.fromRGB(80, 205, 95)
local RED = Color3.fromRGB(235, 75, 70)
local ORANGE = Color3.fromRGB(255, 150, 40)
local YELLOW = Color3.fromRGB(255, 200, 60)
local BLUE = Color3.fromRGB(70, 160, 255)
local SELL_MULT = 20 -- must match the server

local PANEL_W, PANEL_H = 520, 640
local CARD_W, CARD_H = 150, 204

local function corner(parent, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
	return c
end

local function stroke(parent, thickness, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = color or INK
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function textStroke(label, thickness, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = color or INK
	s.Parent = label
	return s
end

local function label(props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = FONT
	l.TextScaled = true
	l.TextColor3 = WHITE
	for k, v in pairs(props) do
		l[k] = v
	end
	return l
end

local function button(props, color)
	local b = Instance.new("TextButton")
	b.Font = FONT
	b.TextScaled = true
	b.TextColor3 = WHITE
	b.AutoButtonColor = true
	b.BackgroundColor3 = color
	for k, v in pairs(props) do
		b[k] = v
	end
	corner(b, 12)
	stroke(b, 3)
	textStroke(b, 2)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.Parent = b
	return b
end

local function rainbow(offset)
	return Color3.fromHSV(((os.clock() * 0.6) + (offset or 0)) % 1, 0.85, 1)
end

local function incomeOf(entry)
	return AnimalData.Income(entry:GetAttribute("Rarity") or "Common", entry:GetAttribute("Zone") or 1)
end

local function rarityIndex(entry)
	return AnimalData.RarityIndex[entry:GetAttribute("Rarity") or "Common"] or 1
end

local function inPen(entry)
	return entry:GetAttribute("PenSlot") ~= nil
end

-- ===== Screen =====
local gui = Instance.new("ScreenGui")
gui.Name = "BagUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true -- use the whole screen; the panel leaves room for Roblox's top bar itself
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local TOP_BAR = 64 -- room left at the top for Roblox's buttons
local uiScale = Instance.new("UIScale")
uiScale.Parent = gui
local function updateScale()
	local cam = workspace.CurrentCamera
	if cam then
		-- fit the whole panel between the top bar and the bottom of the screen
		uiScale.Scale = math.clamp((cam.ViewportSize.Y - TOP_BAR - 16) / PANEL_H, 0.45, 1.3)
	end
end
updateScale()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

-- ===== Dino footprint icon (user, Nov 24: replaces the 🎒) =====
-- A three-toed dino footprint built from GUI frames (no image uploads). Every shape gets a dark copy behind it
-- that's a few pixels bigger, so the whole footprint has one clean outline.
local FOOT_GREEN = Color3.fromRGB(125, 215, 85)
local function footprint(parent, zIndex)
	local holder = Instance.new("Frame")
	holder.Name = "Footprint"
	holder.BackgroundTransparency = 1
	holder.ZIndex = zIndex or 1
	holder.Parent = parent
	local shapes = {
		-- { position, size, rotation }
		{ UDim2.fromScale(0.5, 0.72), UDim2.fromScale(0.42, 0.34), 0 }, -- heel pad
		{ UDim2.fromScale(0.22, 0.4), UDim2.fromScale(0.2, 0.4), -35 }, -- left toe
		{ UDim2.fromScale(0.5, 0.33), UDim2.fromScale(0.21, 0.42), 0 }, -- middle toe
		{ UDim2.fromScale(0.78, 0.4), UDim2.fromScale(0.2, 0.4), 35 }, -- right toe
	}
	for layer = 1, 2 do
		for _, sh in ipairs(shapes) do
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = sh[1]
			f.Rotation = sh[3]
			f.BorderSizePixel = 0
			if layer == 1 then -- dark outline layer
				f.Size = sh[2] + UDim2.fromOffset(7, 7)
				f.BackgroundColor3 = INK
				f.ZIndex = holder.ZIndex
			else
				f.Size = sh[2]
				f.BackgroundColor3 = FOOT_GREEN
				f.ZIndex = holder.ZIndex + 1
			end
			corner(f, 999)
			f.Parent = holder
		end
	end
	-- little claw tips on the toes
	for _, c in ipairs({
		{ UDim2.fromScale(0.115, 0.25), -35 },
		{ UDim2.fromScale(0.5, 0.14), 0 },
		{ UDim2.fromScale(0.885, 0.25), 35 },
	}) do
		local claw = Instance.new("Frame")
		claw.AnchorPoint = Vector2.new(0.5, 0.5)
		claw.Position = c[1]
		claw.Size = UDim2.fromScale(0.11, 0.11)
		claw.Rotation = 45 + c[2]
		claw.BackgroundColor3 = Color3.fromRGB(250, 245, 225)
		claw.BorderSizePixel = 0
		claw.ZIndex = holder.ZIndex + 2
		claw.Parent = holder
		local cs = Instance.new("UIStroke")
		cs.Thickness = 2
		cs.Color = INK
		cs.Parent = claw
	end
	return holder
end

-- ===== Dinos button (right edge) =====
-- UI tweaks #1 (user, Nov 24): big dark-frame square on the right edge, like the "Animals" paw button in the
-- reference games: dark rounded frame, big icon, white outlined label across the bottom.
local FRAME_DARK = Color3.fromRGB(48, 48, 62)
local bagButton = Instance.new("TextButton")
bagButton.Name = "BagButton"
bagButton.AnchorPoint = Vector2.new(1, 0.5)
bagButton.Position = UDim2.new(1, -14, 0.5, 0)
bagButton.Size = UDim2.fromOffset(108, 108)
bagButton.BackgroundColor3 = FRAME_DARK
bagButton.AutoButtonColor = true
bagButton.Text = ""
bagButton.Parent = gui
corner(bagButton, 20)
stroke(bagButton, 4)
do
	local inner = Instance.new("Frame") -- lighter inner rim, like the reference buttons
	inner.Name = "Rim"
	inner.AnchorPoint = Vector2.new(0.5, 0.5)
	inner.Position = UDim2.fromScale(0.5, 0.5)
	inner.Size = UDim2.new(1, -10, 1, -10)
	inner.BackgroundTransparency = 1
	inner.Parent = bagButton
	corner(inner, 15)
	stroke(inner, 2.5, Color3.fromRGB(110, 110, 130))
	local shade = Instance.new("UIGradient")
	shade.Rotation = 90
	shade.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 185))
	shade.Parent = bagButton
end
local buttonFoot = footprint(bagButton, 2)
buttonFoot.Name = "Icon"
buttonFoot.AnchorPoint = Vector2.new(0.5, 0)
buttonFoot.Position = UDim2.new(0.5, 0, 0, 6)
buttonFoot.Size = UDim2.new(0.68, 0, 0.68, 0)
textStroke(label({ Name = "Label", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.new(1, 8, 0.36, 0), Position = UDim2.new(0.5, 0, 1, 8), Text = "Dinos", ZIndex = 5, Parent = bagButton }), 3)
local badge = label({
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.08, 0.08),
	Size = UDim2.fromOffset(40, 28),
	BackgroundTransparency = 0,
	BackgroundColor3 = RED,
	Text = "0",
	ZIndex = 6,
	Parent = bagButton,
})
corner(badge, 14)
stroke(badge, 2.5)
local bagButtonScale = Instance.new("UIScale")
bagButtonScale.Parent = bagButton

-- ===== Panel (slides in from the right) =====
-- centred in the space below the top bar (offsets are in screen pixels, UIScale doesn't touch them)
local OPEN_POS = UDim2.new(1, -14, 0.5, TOP_BAR / 2)
local CLOSED_POS = UDim2.new(1, PANEL_W * 1.4 + 40, 0.5, TOP_BAR / 2)

local panel = Instance.new("Frame")
panel.Name = "BagPanel"
panel.AnchorPoint = Vector2.new(1, 0.5)
panel.Position = CLOSED_POS
panel.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
panel.BackgroundColor3 = Color3.fromRGB(250, 248, 240)
panel.Visible = false
panel.Parent = gui
corner(panel, 24)
stroke(panel, 5)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 64)
header.BackgroundColor3 = YELLOW
header.Parent = panel
corner(header, 24)
local headerFill = Instance.new("Frame") -- squares off the header's bottom corners
headerFill.Position = UDim2.new(0, 0, 1, -24)
headerFill.Size = UDim2.new(1, 0, 0, 24)
headerFill.BackgroundColor3 = YELLOW
headerFill.BorderSizePixel = 0
headerFill.Parent = header
local headerLine = Instance.new("Frame")
headerLine.Position = UDim2.new(0, 0, 1, -2)
headerLine.Size = UDim2.new(1, 0, 0, 4)
headerLine.BackgroundColor3 = INK
headerLine.BorderSizePixel = 0
headerLine.Parent = header

local titleFoot = footprint(header, 3)
titleFoot.Position = UDim2.fromOffset(14, 9)
titleFoot.Size = UDim2.fromOffset(44, 44)
local title = label({
	Position = UDim2.fromOffset(62, 8),
	Size = UDim2.new(0, 108, 0, 46),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Dinos",
	Parent = header,
})
textStroke(title, 3)
local counts = label({
	Position = UDim2.fromOffset(170, 14),
	Size = UDim2.new(1, -250, 0, 34),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "",
	Parent = header,
})
textStroke(counts, 2.5)
local closeButton = button({
	Name = "Close",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0, 32),
	Size = UDim2.fromOffset(50, 50),
	Text = "X",
	Parent = header,
}, RED)

-- Row 1: sort, EQUIP BEST, SELL COMMONS
local SORTS = { "$/s", "Rarity", "Newest" }
local sortMode = 1
local sortButton = button({ Name = "Sort", Position = UDim2.fromOffset(14, 74), Size = UDim2.fromOffset(150, 42), Text = "Sort: $/s", Parent = panel }, BLUE)
local equipButton = button({ Name = "EquipBest", Position = UDim2.fromOffset(172, 74), Size = UDim2.fromOffset(164, 42), Text = "EQUIP BEST", Parent = panel }, GREEN)
local sellCommonsButton = button({ Name = "SellCommons", Position = UDim2.fromOffset(344, 74), Size = UDim2.fromOffset(162, 42), Text = "SELL COMMONS", Parent = panel }, ORANGE)

-- Row 2: zone tabs + search
local tabs = Instance.new("ScrollingFrame")
tabs.Name = "Tabs"
tabs.Position = UDim2.fromOffset(14, 124)
tabs.Size = UDim2.fromOffset(300, 40)
tabs.BackgroundTransparency = 1
tabs.BorderSizePixel = 0
tabs.ScrollBarThickness = 0
tabs.ScrollingDirection = Enum.ScrollingDirection.X
tabs.AutomaticCanvasSize = Enum.AutomaticSize.X
tabs.CanvasSize = UDim2.new()
tabs.Parent = panel
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabs

local search = Instance.new("TextBox")
search.Name = "Search"
search.Position = UDim2.fromOffset(322, 124)
search.Size = UDim2.fromOffset(184, 38)
search.BackgroundColor3 = WHITE
search.Font = FONT
search.TextScaled = true
search.TextColor3 = INK
search.PlaceholderText = "🔍 Search"
search.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
search.ClearTextOnFocus = false
search.Text = ""
search.Parent = panel
corner(search, 12)
stroke(search, 3)
local searchPad = Instance.new("UIPadding")
searchPad.PaddingLeft = UDim.new(0, 8)
searchPad.PaddingRight = UDim.new(0, 8)
searchPad.PaddingTop = UDim.new(0, 5)
searchPad.PaddingBottom = UDim.new(0, 5)
searchPad.Parent = search

-- Grid of cards
local grid = Instance.new("ScrollingFrame")
grid.Name = "Grid"
grid.Position = UDim2.fromOffset(14, 172)
grid.Size = UDim2.new(1, -24, 1, -184)
grid.BackgroundTransparency = 1
grid.BorderSizePixel = 0
grid.ScrollBarThickness = 8
grid.ScrollBarImageColor3 = INK
grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
grid.CanvasSize = UDim2.new()
grid.Parent = panel
local gridPad = Instance.new("UIPadding")
gridPad.PaddingTop = UDim.new(0, 4)
gridPad.PaddingLeft = UDim.new(0, 2)
gridPad.PaddingBottom = UDim.new(0, 8)
gridPad.Parent = grid
local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.fromOffset(CARD_W, CARD_H)
gridLayout.CellPadding = UDim2.fromOffset(9, 10)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = grid

local emptyText = label({
	Position = UDim2.fromOffset(14, 260),
	Size = UDim2.new(1, -28, 0, 60),
	TextColor3 = Color3.fromRGB(140, 120, 90),
	Text = "No dinos yet. Go throw some food!",
	Visible = false,
	Parent = panel,
})

-- Confirm box (for SELL COMMONS)
local confirm = Instance.new("TextButton") -- dark cover that blocks clicks behind it
confirm.Name = "Confirm"
confirm.Size = UDim2.fromScale(1, 1)
confirm.BackgroundColor3 = Color3.new(0, 0, 0)
confirm.BackgroundTransparency = 0.45
confirm.Text = ""
confirm.AutoButtonColor = false
confirm.Visible = false
confirm.ZIndex = 20
confirm.Parent = panel
corner(confirm, 24)
local confirmBox = Instance.new("Frame")
confirmBox.Name = "Box"
confirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
confirmBox.Position = UDim2.fromScale(0.5, 0.5)
confirmBox.Size = UDim2.fromOffset(380, 200)
confirmBox.BackgroundColor3 = WHITE
confirmBox.ZIndex = 21
confirmBox.Parent = confirm
corner(confirmBox, 20)
stroke(confirmBox, 5)
local confirmText = label({
	Position = UDim2.fromOffset(16, 16),
	Size = UDim2.new(1, -32, 0, 96),
	TextColor3 = INK,
	Text = "",
	ZIndex = 22,
	Parent = confirmBox,
})
local confirmYes = button({ Name = "Yes", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 24, 1, -18), Size = UDim2.fromOffset(150, 52), Text = "YES, SELL", ZIndex = 22, Parent = confirmBox }, GREEN)
local confirmNo = button({ Name = "No", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -18), Size = UDim2.fromOffset(150, 52), Text = "NO", ZIndex = 22, Parent = confirmBox }, RED)

-- ===== 3D previews =====
local modelsFolder = ReplicatedStorage:FindFirstChild("DinoModels") -- real models go here later, named like the dino

local function makePreview(entry)
	local name = entry.Value
	local real = modelsFolder and modelsFolder:FindFirstChild(name)
	if real then
		local m = real:Clone()
		local _, size = m:GetBoundingBox()
		return m, size
	end
	-- placeholder: the same grey block the pen shows, bigger for the rarer slots of its zone
	local start = AnimalData.ZoneStartTier[entry:GetAttribute("Zone") or 1] or 1
	local slot = math.clamp(rarityIndex(entry) - start + 1, 1, 5)
	local size = Vector3.new(3, 3, 4) * (1 + 0.25 * (slot - 1))
	local block = Instance.new("Part")
	block.Size = size
	block.Color = Color3.fromRGB(160, 160, 165)
	block.Material = Enum.Material.SmoothPlastic
	block.Anchored = true
	local face = Instance.new("Decal")
	face.Face = Enum.NormalId.Front
	face.Texture = "rbxasset://textures/face.png"
	face.Parent = block
	return block, size
end

-- ===== Cards =====
local cards = {} -- entry -> card table
local openCard = nil -- the card showing its buttons
local rainbowStrokes = {} -- stroke/label -> true, for PRIMAL

local function closeActions()
	if openCard then
		openCard.actions.Visible = false
		openCard.sellArmed = false
		openCard.sell.Text = "SELL " .. AnimalData.FormatMoney(incomeOf(openCard.entry) * SELL_MULT)
		openCard = nil
	end
end

local function makeCard(entry)
	local rarityName = entry:GetAttribute("Rarity") or "Common"
	local r = AnimalData.GetRarity(rarityName)
	local card = { entry = entry }

	local frame = Instance.new("TextButton")
	frame.Name = entry.Name
	frame.AutoButtonColor = false
	frame.Text = ""
	frame.BackgroundColor3 = WHITE
	corner(frame, 16)
	card.stroke = stroke(frame, 4)
	card.frame = frame

	-- picture area, tinted with the rarity color
	local pic = Instance.new("Frame")
	pic.Position = UDim2.fromOffset(6, 6)
	pic.Size = UDim2.new(1, -12, 0, 104)
	pic.BackgroundColor3 = r.color:Lerp(WHITE, 0.55)
	pic.Parent = frame
	corner(pic, 12)
	local picStroke = stroke(pic, 2.5, r.color)
	if r.rainbow then
		rainbowStrokes[picStroke] = true
	end

	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.fromScale(1, 1)
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(190, 190, 190)
	vp.LightColor = WHITE
	vp.LightDirection = Vector3.new(-1, -2, 1)
	vp.Parent = pic
	local cam = Instance.new("Camera")
	cam.FieldOfView = 40
	cam.Parent = vp
	vp.CurrentCamera = cam
	local obj, size = makePreview(entry)
	obj.Parent = vp
	local reach = math.max(size.X, size.Y, size.Z)
	cam.CFrame = CFrame.lookAt(Vector3.new(0, reach * 0.45, -reach * 2.1), Vector3.new(0, -reach * 0.05, 0))
	card.obj = obj
	card.spin = math.random() * math.pi * 2

	-- "in your pen" badge
	local penBadge = label({
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.fromOffset(56, 26),
		BackgroundTransparency = 0,
		BackgroundColor3 = GREEN,
		Text = "IN PEN",
		Visible = false,
		ZIndex = 3,
		Parent = pic,
	})
	corner(penBadge, 10)
	stroke(penBadge, 2.5)
	textStroke(penBadge, 1.5)
	local badgePad = Instance.new("UIPadding")
	badgePad.PaddingTop = UDim.new(0, 3)
	badgePad.PaddingBottom = UDim.new(0, 3)
	badgePad.PaddingLeft = UDim.new(0, 4)
	badgePad.PaddingRight = UDim.new(0, 4)
	badgePad.Parent = penBadge
	card.penBadge = penBadge

	local nameLabel = label({
		Position = UDim2.fromOffset(6, 112),
		Size = UDim2.new(1, -12, 0, 30),
		Text = entry.Value,
		Parent = frame,
	})
	textStroke(nameLabel, 2)
	local rarityLabel = label({
		Position = UDim2.fromOffset(6, 142),
		Size = UDim2.new(1, -12, 0, 20),
		Text = string.upper(rarityName),
		TextColor3 = r.color,
		Parent = frame,
	})
	textStroke(rarityLabel, 1.5, rarityName == "Secret" and WHITE or INK)
	if r.rainbow then
		rainbowStrokes[rarityLabel] = true
	else
		nameLabel.TextColor3 = r.color
	end
	local incomeLabel = label({
		Position = UDim2.fromOffset(6, 164),
		Size = UDim2.new(1, -12, 0, 30),
		Text = AnimalData.FormatMoney(incomeOf(entry)) .. "/s",
		TextColor3 = Color3.fromRGB(110, 230, 110),
		Parent = frame,
	})
	textStroke(incomeLabel, 2)

	-- buttons that show up when you tap the card
	local actions = Instance.new("Frame")
	actions.Name = "Actions"
	actions.Position = UDim2.fromOffset(0, 108)
	actions.Size = UDim2.new(1, 0, 1, -108)
	actions.BackgroundColor3 = WHITE
	actions.Visible = false
	actions.ZIndex = 5
	actions.Parent = frame
	corner(actions, 16)
	card.actions = actions
	card.place = button({ Name = "Place", Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 0, 42), Text = "PLACE", ZIndex = 6, Parent = actions }, GREEN)
	card.sell = button({ Name = "Sell", Position = UDim2.fromOffset(8, 52), Size = UDim2.new(1, -16, 0, 36), Text = "SELL", ZIndex = 6, Parent = actions }, ORANGE)

	frame.Activated:Connect(function()
		if openCard == card then
			closeActions()
			return
		end
		closeActions()
		openCard = card
		actions.Visible = true
	end)
	card.place.Activated:Connect(function()
		if PenAction then
			PenAction:FireServer({ action = inPen(entry) and "remove" or "place", id = entry.Name })
		end
		closeActions()
	end)
	card.sell.Activated:Connect(function()
		if inPen(entry) then
			return
		end
		if not card.sellArmed then
			card.sellArmed = true -- tap twice so nobody sells by accident
			card.sell.Text = "SURE?"
			return
		end
		if PenAction then
			PenAction:FireServer({ action = "sell", id = entry.Name })
		end
		closeActions()
	end)

	cards[entry] = card
	return card
end

local function updateCard(card)
	local e = card.entry
	local here = inPen(e)
	card.penBadge.Visible = here
	card.stroke.Color = here and GREEN or INK
	card.stroke.Thickness = here and 5 or 4
	card.frame.BackgroundColor3 = here and Color3.fromRGB(225, 255, 220) or WHITE
	card.place.Text = here and "REMOVE" or "PLACE"
	card.place.BackgroundColor3 = here and RED or GREEN
	card.sell.Visible = not here
	if not card.sellArmed then
		card.sell.Text = "SELL " .. AnimalData.FormatMoney(incomeOf(e) * SELL_MULT)
	end
end

-- ===== Filters + sorting =====
local inventory = player:WaitForChild("Inventory")
local zoneFilter = 0 -- 0 = all zones
local tabButtons = {}
local refresh -- defined below

local function addTab(id, text)
	local b = button({ Name = "Tab" .. id, Size = UDim2.fromOffset(id == 0 and 60 or 110, 38), Text = text, LayoutOrder = id, Parent = tabs }, WHITE)
	b.TextColor3 = INK
	b:FindFirstChildOfClass("UIStroke").Color = INK
	for _, s in ipairs(b:GetChildren()) do
		if s:IsA("UIStroke") and s.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual then
			s.Enabled = false -- dark text on white needs no outline
		end
	end
	tabButtons[id] = b
	b.Activated:Connect(function()
		zoneFilter = id
		for tid, tb in pairs(tabButtons) do
			tb.BackgroundColor3 = (tid == zoneFilter) and YELLOW or WHITE
		end
		closeActions()
		refresh()
	end)
end

addTab(0, "All")
local zoneIds = {}
for id in pairs(AnimalData.Zones) do
	table.insert(zoneIds, id)
end
table.sort(zoneIds)
for _, id in ipairs(zoneIds) do
	addTab(id, AnimalData.Zones[id].name)
end
tabButtons[0].BackgroundColor3 = YELLOW

local function sorted(entries)
	table.sort(entries, function(a, b)
		if sortMode == 1 then
			local ia, ib = incomeOf(a), incomeOf(b)
			if ia ~= ib then
				return ia > ib
			end
		elseif sortMode == 2 then
			local ra, rb = rarityIndex(a), rarityIndex(b)
			if ra ~= rb then
				return ra > rb
			end
			local ia, ib = incomeOf(a), incomeOf(b)
			if ia ~= ib then
				return ia > ib
			end
		end
		return (a:GetAttribute("CaughtAt") or 0) > (b:GetAttribute("CaughtAt") or 0)
	end)
	return entries
end

local function updateCounts()
	local n, penCount = 0, 0
	for _, e in ipairs(inventory:GetChildren()) do
		n += 1
		if inPen(e) then
			penCount += 1
		end
	end
	badge.Text = tostring(n)
	badge.Visible = n > 0
	counts.Text = ("%d/%d  ·  🦕 Pen %d/%d"):format(n, AnimalData.MaxInventory, penCount, player:GetAttribute("PenSlots") or 6)
end

refresh = function()
	updateCounts()
	if not panel.Visible then
		return
	end
	-- drop cards for dinos that are gone
	for entry, card in pairs(cards) do
		if entry.Parent ~= inventory then
			if openCard == card then
				openCard = nil
			end
			card.frame:Destroy()
			cards[entry] = nil
		end
	end
	local query = string.lower(search.Text)
	local shown = 0
	for i, entry in ipairs(sorted(inventory:GetChildren())) do
		local card = cards[entry] or makeCard(entry)
		updateCard(card)
		local zoneOk = zoneFilter == 0 or entry:GetAttribute("Zone") == zoneFilter
		local searchOk = query == "" or string.find(string.lower(entry.Value), query, 1, true) ~= nil
		card.frame.Visible = zoneOk and searchOk
		card.frame.LayoutOrder = i
		card.frame.Parent = grid
		if card.frame.Visible then
			shown += 1
		end
	end
	emptyText.Visible = shown == 0
	emptyText.Text = (#inventory:GetChildren() == 0) and "No dinos yet. Go throw some food!" or "No dinos match."
end

-- ===== Buttons =====
sortButton.Activated:Connect(function()
	sortMode = sortMode % #SORTS + 1
	sortButton.Text = "Sort: " .. SORTS[sortMode]
	closeActions()
	refresh()
end)

equipButton.Activated:Connect(function()
	closeActions()
	if PenAction then
		PenAction:FireServer({ action = "equipBest" })
	end
end)

local function commonsToSell()
	local n, total = 0, 0
	for _, e in ipairs(inventory:GetChildren()) do
		if (e:GetAttribute("Rarity") or "Common") == "Common" and not inPen(e) then
			n += 1
			total += incomeOf(e) * SELL_MULT
		end
	end
	return n, total
end

sellCommonsButton.Activated:Connect(function()
	closeActions()
	local n, total = commonsToSell()
	if n == 0 then
		confirmText.Text = "No Commons to sell!\n(Dinos in your pen are never sold.)"
		confirmYes.Visible = false
		confirmNo.Text = "OK"
	else
		confirmText.Text = ("Sell %d Common dino%s for %s?\nDinos in your pen are kept."):format(n, n == 1 and "" or "s", AnimalData.FormatMoney(total))
		confirmYes.Visible = true
		confirmNo.Text = "NO"
	end
	confirm.Visible = true
end)
confirmYes.Activated:Connect(function()
	confirm.Visible = false
	if PenAction then
		PenAction:FireServer({ action = "sellCommons" })
	end
end)
confirmNo.Activated:Connect(function()
	confirm.Visible = false
end)

search:GetPropertyChangedSignal("Text"):Connect(function()
	closeActions()
	refresh()
end)

-- ===== Open / close =====
local isOpen = false
local slideTween
local function setOpen(open)
	if open == isOpen then
		return
	end
	isOpen = open
	if slideTween then
		slideTween:Cancel()
	end
	if open then
		panel.Visible = true
		refresh()
		slideTween = TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = OPEN_POS })
		slideTween:Play()
	else
		closeActions()
		confirm.Visible = false
		slideTween = TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = CLOSED_POS })
		slideTween.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed and not isOpen then
				panel.Visible = false
			end
		end)
		slideTween:Play()
	end
end

bagButton.Activated:Connect(function()
	setOpen(not isOpen)
end)
closeButton.Activated:Connect(function()
	setOpen(false)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.G or input.KeyCode == Enum.KeyCode.ButtonY then
		setOpen(not isOpen)
	end
end)

-- ===== Keep it up to date =====
local function watch(entry)
	entry:GetAttributeChangedSignal("PenSlot"):Connect(refresh)
end
for _, e in ipairs(inventory:GetChildren()) do
	watch(e)
end
inventory.ChildAdded:Connect(function(entry)
	watch(entry)
	refresh()
	bagButtonScale.Scale = 1.25
	TweenService:Create(bagButtonScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end)
inventory.ChildRemoved:Connect(refresh)
player:GetAttributeChangedSignal("PenSlots"):Connect(refresh)
updateCounts()

-- spin the dinos you can see, and cycle PRIMAL colors
RunService.RenderStepped:Connect(function(dt)
	if not panel.Visible then
		return
	end
	local top = grid.AbsolutePosition.Y
	local bottom = top + grid.AbsoluteSize.Y
	for _, card in pairs(cards) do
		local f = card.frame
		if f.Visible and f.Parent then
			local y = f.AbsolutePosition.Y
			if y + f.AbsoluteSize.Y > top and y < bottom then
				card.spin += dt * 1.2
				card.obj:PivotTo(CFrame.Angles(0, card.spin, 0))
			end
		end
	end
	for thing in pairs(rainbowStrokes) do
		if thing.Parent then
			if thing:IsA("UIStroke") then
				thing.Color = rainbow()
			else
				thing.TextColor3 = rainbow()
			end
		else
			rainbowStrokes[thing] = nil
		end
	end
end)
