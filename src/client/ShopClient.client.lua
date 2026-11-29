-- Food Shop (client): the shop screen
-- Throw Food For Dinosaurs
-- Put this file in: src/client/ShopClient.client.lua
--
-- Opens from the Shop button (left edge, above Music) or the prompt at the Food Shop stand in the hub.
-- Look = a copy of the user's reference screenshot (Nov 27, vault: assets/references/ui/Food Shop reference.png):
--   * dark rounded window, magenta header with light diagonal stripes on the right, huge white "Food Shop"
--     title with a thick black outline, red square X with a dark border
--   * big cards that scroll sideways (~3 visible), coloured by the food's rarity with soft vertical stripes:
--     big outlined name, rarity word under it, the food in the middle, a dark "Tier N" pill (lime text)
--     and an orange price pill at the bottom
--   * Foods you own: EQUIP / EQUIPPED.   The next food: its price (tap to buy).   Later foods: "???".
-- The server (Shop.server.lua) does the real buying and equipping.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local AnimalData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Animals"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local BuyFood = remotes:WaitForChild("BuyFood")
local EquipFood = remotes:WaitForChild("EquipFood")
local ShopResult = remotes:WaitForChild("ShopResult")

local ORDER = AnimalData.FoodOrder
local PRICES = AnimalData.FoodPrices
local LOOKS = AnimalData.FoodLooks -- fallback blocks if a food model is missing
local FOOD_RARITY = AnimalData.FoodRarity
local FoodVisual = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FoodVisual"))
local SILHOUETTE = Color3.fromRGB(20, 20, 25)

-- ===== Look =====
local FONT = Enum.Font.FredokaOne
local BLACK = Color3.fromRGB(15, 12, 18)
local WHITE = Color3.new(1, 1, 1)
local FRAME_DARK = Color3.fromRGB(48, 48, 62)
local LIME = Color3.fromRGB(150, 245, 40)
local WIN_W, WIN_H = 1150, 750
local HEADER_H = 104
local CARD_W, CARD_H = 380, 590

local function corner(parent, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
end

local function border(parent, thickness, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = color or BLACK
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function label(parent, props, outline)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = FONT
	l.TextScaled = true
	l.TextColor3 = WHITE
	for k, v in pairs(props) do
		l[k] = v
	end
	local s = Instance.new("UIStroke")
	s.Name = "Outline"
	s.Thickness = outline or 3
	s.Color = BLACK
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = l
	l.Parent = parent
	return l
end

local function gradient(parent, top, bottom)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(top, bottom)
	g.Parent = parent
	return g
end

-- soft vertical stripes over a card (like the reference)
local function stripes(parent, zIndex)
	local holder = Instance.new("Frame")
	holder.Name = "Stripes"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	holder.ClipsDescendants = true
	holder.ZIndex = zIndex
	holder.Parent = parent
	for i = 0, 11 do
		local s = Instance.new("Frame")
		s.BorderSizePixel = 0
		s.BackgroundColor3 = WHITE
		s.BackgroundTransparency = 0.9
		s.Position = UDim2.new(0, 10 + i * 36, 0, 0)
		s.Size = UDim2.new(0, 16, 1, 0)
		s.ZIndex = zIndex
		s.Parent = holder
	end
	return holder
end

-- ===== Screen =====
local gui = Instance.new("ScreenGui")
gui.Name = "ShopUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

-- Shop button: dark-frame square on the left edge, above Music (same style as Music / Sounds)
local SIZE = 76
local shopButton = Instance.new("TextButton")
shopButton.Name = "ShopButton"
shopButton.AnchorPoint = Vector2.new(0, 0.5)
shopButton.Position = UDim2.new(0, 14, 0.5, -132)
shopButton.Size = UDim2.fromOffset(SIZE, SIZE)
shopButton.BackgroundColor3 = FRAME_DARK
shopButton.Text = ""
shopButton.Parent = gui
corner(shopButton, 16)
border(shopButton, 4, Color3.fromRGB(35, 30, 40))
do
	gradient(shopButton, Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 185))
	local rim = Instance.new("Frame")
	rim.AnchorPoint = Vector2.new(0.5, 0.5)
	rim.Position = UDim2.fromScale(0.5, 0.5)
	rim.Size = UDim2.new(1, -8, 1, -8)
	rim.BackgroundTransparency = 1
	rim.Parent = shopButton
	corner(rim, 12)
	border(rim, 2, Color3.fromRGB(110, 110, 130))
	local icon = Instance.new("TextLabel")
	icon.Name = "Icon"
	icon.BackgroundTransparency = 1
	icon.Position = UDim2.fromOffset(8, 6)
	icon.Size = UDim2.new(1, -16, 0.6, 0)
	icon.Font = FONT
	icon.TextScaled = true
	icon.Text = "🧺"
	icon.Parent = shopButton
	label(shopButton, {
		Name = "Label",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 6),
		Size = UDim2.new(1, 6, 0.36, 0),
		Text = "Shop",
	}, 2.5)
end

-- Window: dark rounded frame
local window = Instance.new("Frame")
window.Name = "Window"
window.AnchorPoint = Vector2.new(0.5, 0.5)
window.Position = UDim2.fromScale(0.5, 0.5)
window.Size = UDim2.fromOffset(WIN_W, WIN_H)
window.BackgroundColor3 = Color3.fromRGB(22, 20, 26)
window.Visible = false
window.Parent = gui
corner(window, 34)
border(window, 6, Color3.fromRGB(10, 8, 12))
local uiScale = Instance.new("UIScale")
uiScale.Parent = window
local function updateScale()
	local cam = workspace.CurrentCamera
	if cam then
		local s = math.min((cam.ViewportSize.Y - 110) / WIN_H, (cam.ViewportSize.X - 60) / WIN_W)
		uiScale.Scale = math.clamp(s, 0.3, 1.2)
	end
end
updateScale()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

-- Header: magenta, lighter at the top, with light diagonal stripes on the right
local header = Instance.new("Frame")
header.Name = "Header"
header.Position = UDim2.fromOffset(6, 6)
header.Size = UDim2.new(1, -12, 0, HEADER_H)
header.BackgroundColor3 = WHITE
header.ClipsDescendants = true
header.Parent = window
corner(header, 28)
gradient(header, Color3.fromRGB(232, 90, 225), Color3.fromRGB(205, 30, 195))
for i = 0, 6 do
	local stripe = Instance.new("Frame")
	stripe.AnchorPoint = Vector2.new(0.5, 0.5)
	stripe.Position = UDim2.new(0, 470 + i * 52, 0.5, 0)
	stripe.Size = UDim2.fromOffset(30, 260)
	stripe.Rotation = 22
	stripe.BackgroundColor3 = WHITE
	stripe.BackgroundTransparency = 0.84
	stripe.BorderSizePixel = 0
	stripe.Parent = header
end
-- thin dark line under the header (as in the reference)
local underline = Instance.new("Frame")
underline.Position = UDim2.fromOffset(6, HEADER_H + 6)
underline.Size = UDim2.new(1, -12, 0, 6)
underline.BackgroundColor3 = Color3.fromRGB(10, 8, 12)
underline.BorderSizePixel = 0
underline.Parent = window
label(header, {
	Name = "Title",
	Position = UDim2.fromOffset(26, 12),
	Size = UDim2.fromOffset(420, 80),
	Text = "Food Shop",
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 2,
}, 5)

local close = Instance.new("TextButton")
close.Name = "Close"
close.AnchorPoint = Vector2.new(1, 0.5)
close.Position = UDim2.new(1, -20, 0, 6 + HEADER_H / 2)
close.Size = UDim2.fromOffset(78, 78)
close.BackgroundColor3 = WHITE
close.Text = ""
close.ZIndex = 3
close.Parent = window
corner(close, 12)
border(close, 4, Color3.fromRGB(60, 8, 12))
gradient(close, Color3.fromRGB(240, 40, 40), Color3.fromRGB(190, 10, 20))
label(close, {
	Name = "X",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.62, 0.62),
	Text = "✕",
	ZIndex = 4,
}, 3)

-- Toast line for "Not enough cash!" etc. (sits on the header, right of the title)
local toast = label(header, {
	Name = "Toast",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -110, 0.5, 0),
	Size = UDim2.fromOffset(420, 34),
	Text = "",
	TextColor3 = LIME,
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 3,
}, 3)

-- Cards row (scrolls sideways, ~3 cards visible)
local cards = Instance.new("ScrollingFrame")
cards.Name = "Cards"
cards.Position = UDim2.fromOffset(6, HEADER_H + 12)
cards.Size = UDim2.new(1, -12, 1, -(HEADER_H + 24))
cards.BackgroundTransparency = 1
cards.BorderSizePixel = 0
cards.ScrollingDirection = Enum.ScrollingDirection.X
cards.ScrollBarThickness = 10
cards.ScrollBarImageColor3 = Color3.fromRGB(90, 88, 100)
cards.HorizontalScrollBarInset = Enum.ScrollBarInset.None
cards.AutomaticCanvasSize = Enum.AutomaticSize.X
cards.CanvasSize = UDim2.new()
cards.ElasticBehavior = Enum.ElasticBehavior.Never
cards.Parent = window
local list = Instance.new("UIListLayout")
list.FillDirection = Enum.FillDirection.Horizontal
list.Padding = UDim.new(0, 26)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = cards
local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 0)
pad.PaddingRight = UDim.new(0, 20)
pad.PaddingTop = UDim.new(0, 14)
pad.Parent = cards

local spinners = {} -- food models (or fallback blocks) that spin while the shop is open
local cardParts = {}

local function pill(parent, name, yFromBottom, height)
	local p = Instance.new("Frame")
	p.Name = name
	p.AnchorPoint = Vector2.new(0.5, 1)
	p.Position = UDim2.new(0.5, 0, 1, -yFromBottom)
	p.Size = UDim2.new(1, -36, 0, height)
	p.BackgroundColor3 = WHITE
	p.ZIndex = 3
	p.Parent = parent
	corner(p, 14)
	border(p, 4, BLACK)
	return p
end

for i, name in ipairs(ORDER) do
	local look = LOOKS[name]
	local card = Instance.new("Frame")
	card.Name = name
	card.LayoutOrder = i
	card.Size = UDim2.fromOffset(CARD_W, CARD_H)
	card.BackgroundColor3 = WHITE
	card.ClipsDescendants = false
	card.Parent = cards
	corner(card, 26)
	local grad = gradient(card, WHITE, WHITE)
	stripes(card, 1)

	local nameLabel = label(card, {
		Name = "FoodName",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 22),
		Size = UDim2.new(1, -30, 0, 66),
		Text = name,
		ZIndex = 3,
	}, 4)
	local rarityLabel = label(card, {
		Name = "Rarity",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 86),
		Size = UDim2.new(1, -60, 0, 38),
		Text = "",
		ZIndex = 3,
	}, 3)

	-- the food's model, spinning (a plain block if the model is missing)
	local vp = Instance.new("ViewportFrame")
	vp.Name = "View"
	vp.BackgroundTransparency = 1
	vp.AnchorPoint = Vector2.new(0.5, 0)
	vp.Position = UDim2.new(0.5, 0, 0, 130)
	vp.Size = UDim2.fromOffset(280, 270)
	vp.Ambient = Color3.fromRGB(190, 190, 190)
	vp.LightColor = WHITE
	vp.LightDirection = Vector3.new(-1, -1.5, -1)
	vp.ZIndex = 3
	vp.Parent = card
	local part = FoodVisual.Clone(name) -- a Model, or a Part below
	local size
	if part then
		size = FoodVisual.Place(part, CFrame.Angles(math.rad(-12), 0, 0)) -- centred on the origin, tipped forward
		for _, p in ipairs(part:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Anchored = true
				p:SetAttribute("TrueColor", p.Color) -- for switching the "???" silhouette back off
			end
		end
	else
		part = Instance.new("Part")
		part.Size = look.size
		part.Color = look.color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CFrame = CFrame.Angles(math.rad(-12), 0, 0)
		size = look.size
	end
	part.Parent = vp
	local cam = Instance.new("Camera")
	local reach = size.Magnitude
	cam.CFrame = CFrame.lookAt(Vector3.new(0, reach * 0.45, reach * 1.15), Vector3.zero)
	cam.FieldOfView = 40
	cam.Parent = vp
	vp.CurrentCamera = cam
	table.insert(spinners, part)

	local tier = pill(card, "Tier", 98, 68)
	local tierText = label(tier, {
		Name = "Text",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -30, 1, -14),
		Text = "Tier " .. i,
		TextColor3 = LIME,
		ZIndex = 4,
	}, 3.5)

	local priceFrame = pill(card, "Price", 18, 70)
	local priceGrad = gradient(priceFrame, Color3.fromRGB(255, 205, 60), Color3.fromRGB(255, 140, 20))
	local action = Instance.new("TextButton")
	action.Name = "Action"
	action.BackgroundTransparency = 1
	action.Size = UDim2.fromScale(1, 1)
	action.Text = ""
	action.ZIndex = 5
	action.Parent = priceFrame
	local actionText = label(priceFrame, {
		Name = "Text",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -30, 1, -14),
		Text = "",
		ZIndex = 4,
	}, 3.5)

	cardParts[name] = {
		index = i,
		grad = grad,
		name = nameLabel,
		rarity = rarityLabel,
		part = part,
		tier = tier,
		tierText = tierText,
		priceGrad = priceGrad,
		action = action,
		actionText = actionText,
	}

	action.MouseButton1Click:Connect(function()
		local owned = player:FindFirstChild("OwnedFoods")
		if owned and owned:FindFirstChild(name) then
			if player:GetAttribute("EquippedFood") ~= name then
				EquipFood:FireServer(name)
			end
		elseif action.Active then
			BuyFood:FireServer(name)
		end
	end)
end

-- ===== Refresh the cards from what you own =====
local function refresh()
	local owned = player:FindFirstChild("OwnedFoods")
	local equipped = player:GetAttribute("EquippedFood") or "Orange"
	local nextIndex = #ORDER + 1 -- first food you don't own yet
	for i, name in ipairs(ORDER) do
		if not (owned and owned:FindFirstChild(name)) then
			nextIndex = i
			break
		end
	end
	for name, c in pairs(cardParts) do
		local have = owned ~= nil and owned:FindFirstChild(name) ~= nil
		local hidden = c.index > nextIndex
		local rarity = AnimalData.GetRarity(FOOD_RARITY[name] or "Common")
		local base = hidden and Color3.fromRGB(80, 80, 95) or rarity.color
		-- card: lighter at the top, full rarity colour at the bottom (like the reference)
		c.grad.Color = ColorSequence.new(base:Lerp(WHITE, 0.3), base:Lerp(BLACK, 0.08))
		c.tier.BackgroundColor3 = base:Lerp(BLACK, 0.55)
		c.name.Text = hidden and "???" or name
		c.rarity.Text = hidden and "???" or rarity.name
		if c.part:IsA("Model") then
			for _, p in ipairs(c.part:GetDescendants()) do
				if p:IsA("BasePart") then
					p.Color = hidden and SILHOUETTE or (p:GetAttribute("TrueColor") or p.Color)
				end
			end
		else
			c.part.Color = hidden and SILHOUETTE or LOOKS[name].color
		end
		c.action.Active = not hidden
		if hidden then
			c.actionText.Text = "🔒"
			c.priceGrad.Color = ColorSequence.new(Color3.fromRGB(150, 150, 160), Color3.fromRGB(110, 110, 120))
		elseif have and equipped == name then
			c.actionText.Text = "EQUIPPED"
			c.priceGrad.Color = ColorSequence.new(Color3.fromRGB(170, 170, 180), Color3.fromRGB(125, 125, 140))
		elseif have then
			c.actionText.Text = "EQUIP"
			c.priceGrad.Color = ColorSequence.new(Color3.fromRGB(120, 235, 110), Color3.fromRGB(55, 185, 70))
		else
			local price = PRICES[name] or 0
			c.actionText.Text = price == 0 and "FREE" or AnimalData.FormatMoney(price)
			c.priceGrad.Color = ColorSequence.new(Color3.fromRGB(255, 205, 60), Color3.fromRGB(255, 140, 20))
		end
	end
end

local function hookOwned(owned)
	owned.ChildAdded:Connect(refresh)
	owned.ChildRemoved:Connect(refresh)
	refresh()
end
local ownedFolder = player:FindFirstChild("OwnedFoods")
if ownedFolder then
	hookOwned(ownedFolder)
end
player.ChildAdded:Connect(function(c)
	if c.Name == "OwnedFoods" then
		hookOwned(c)
	end
end)
player:GetAttributeChangedSignal("EquippedFood"):Connect(refresh)
refresh()

-- ===== Open / close =====
local function setOpen(open)
	window.Visible = open
	if open then
		toast.Text = ""
		refresh()
	end
end
shopButton.MouseButton1Click:Connect(function()
	setOpen(not window.Visible)
end)
close.MouseButton1Click:Connect(function()
	setOpen(false)
end)
ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "ShopPrompt" then
		setOpen(true)
	end
end)

local toastId = 0
ShopResult.OnClientEvent:Connect(function(ok, message)
	toastId += 1
	local id = toastId
	toast.TextColor3 = ok and LIME or Color3.fromRGB(255, 120, 110)
	toast.Text = tostring(message)
	task.delay(2.5, function()
		if toastId == id then
			toast.Text = ""
		end
	end)
end)

RunService.RenderStepped:Connect(function(dt)
	if not window.Visible then
		return
	end
	local turn = CFrame.Angles(0, dt * 1.2, 0)
	for _, p in ipairs(spinners) do
		if p:IsA("Model") then
			p:PivotTo(turn * p:GetPivot()) -- spins around the middle of the food
		else
			p.CFrame = turn * p.CFrame
		end
	end
end)
