-- Money (client): cash box, short messages, and the Welcome Back popup
-- Throw Food For Dinosaurs
-- Put this file in: src/client/MoneyClient.client.lua
--
-- Cash box: bottom-left corner, big and cartoony, with a 3D stack of Dino Dollars as its icon. The number counts up smoothly and
-- pops (with a floating "+$X") when you earn a lot at once.
-- Welcome Back: cartoony card like the Bag. Cash bursts out, the amount counts up,
-- the card gives a little shake, then CLAIM sends the cash flying into your cash box.
-- The 2x (Robux) button is shown now; it gets wired to the real developer product on Dec 12.
-- The server already paid the offline cash on join; this script only shows it off.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local AnimalData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Animals"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local OfflineEarnings = remotes:WaitForChild("OfflineEarnings")
local PenMessage = remotes:WaitForChild("PenMessage")

-- ===== Look (matches the Bag) =====
local FONT = Enum.Font.FredokaOne
local INK = Color3.fromRGB(35, 30, 40)
local WHITE = Color3.new(1, 1, 1)
local GREEN = Color3.fromRGB(80, 205, 95)
local CASH_GREEN = Color3.fromRGB(95, 220, 95)
local YELLOW = Color3.fromRGB(255, 200, 60)
local PURPLE = Color3.fromRGB(150, 90, 235)

local function corner(parent, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
end
local function stroke(parent, thickness, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = color or INK
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end
local function textStroke(lbl, thickness)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = INK
	s.Parent = lbl
	return s
end
local function label(parent, props)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = FONT
	t.TextScaled = true
	t.TextColor3 = WHITE
	for k, v in pairs(props) do
		t[k] = v
	end
	t.Parent = parent
	return t
end
local function button(parent, props, color)
	local b = Instance.new("TextButton")
	b.Font = FONT
	b.TextScaled = true
	b.TextColor3 = WHITE
	b.BackgroundColor3 = color
	for k, v in pairs(props) do
		b[k] = v
	end
	corner(b, 16)
	stroke(b, 4)
	textStroke(b, 2.5)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = b
	b.Parent = parent
	return b
end

-- ===== Dino Dollars =====
-- size = the bill's height; bills are twice as wide as they are tall.
local BILL_DARK = Color3.fromRGB(70, 160, 75)
local BILL_LIGHT = Color3.fromRGB(135, 210, 120)
local CREAM = Color3.fromRGB(225, 255, 215)

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	for k, v in pairs(props) do
		f[k] = v
	end
	f.Parent = parent
	return f
end

-- T-Rex head (side view, facing right) inside a bill's round seal; positions are fractions of the seal
-- (user approved this look, Nov 22)
local CENTER = Vector2.new(0.5, 0.5)
local function rexHead(seal, size, z)
	local line = math.max(1, size / 30)
	local function part(x, y, w, h, rot, round, zz, color, noStroke)
		local f = frame(seal, { AnchorPoint = CENTER, Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), Rotation = rot or 0, BackgroundColor3 = color or CREAM, ZIndex = z + zz })
		corner(f, round)
		if not noStroke then
			stroke(f, line)
		end
		return f
	end
	part(0.3, 0.74, 0.26, 0.36, 18, size / 10, 0) -- neck
	part(0.56, 0.62, 0.5, 0.15, 6, size / 12, 1) -- lower jaw
	part(0.55, 0.38, 0.62, 0.36, -4, size / 6, 2) -- skull
	part(0.37, 0.58, 0.18, 0.18, 0, size / 20, 3, CREAM, true) -- hides the neck/skull seam
	frame(seal, { AnchorPoint = CENTER, Position = UDim2.fromScale(0.58, 0.565), Size = UDim2.new(0.44, 0, 0, line * 2.2), Rotation = 3, BackgroundColor3 = INK, ZIndex = z + 4 }) -- mouth
	for i = 0, 4 do -- teeth along the top jaw
		frame(seal, { AnchorPoint = CENTER, Position = UDim2.fromScale(0.44 + i * 0.075, 0.59), Size = UDim2.fromOffset(size * 0.05, size * 0.05), Rotation = 45, BackgroundColor3 = WHITE, ZIndex = z + 5 })
	end
	local eye = frame(seal, { AnchorPoint = CENTER, Position = UDim2.fromScale(0.45, 0.32), Size = UDim2.fromOffset(size * 0.13, size * 0.13), BackgroundColor3 = INK, ZIndex = z + 4 })
	corner(eye, size)
	local shine = frame(eye, { AnchorPoint = CENTER, Position = UDim2.fromScale(0.38, 0.32), Size = UDim2.fromScale(0.38, 0.38), BackgroundColor3 = WHITE, ZIndex = z + 5 })
	corner(shine, size)
	local brow = frame(seal, { AnchorPoint = CENTER, Position = UDim2.fromScale(0.46, 0.2), Size = UDim2.new(0.2, 0, 0, line * 2.5), Rotation = 14, BackgroundColor3 = INK, ZIndex = z + 4 }) -- angry brow
	corner(brow, size)
	local nose = frame(seal, { AnchorPoint = CENTER, Position = UDim2.fromScale(0.8, 0.29), Size = UDim2.fromOffset(size * 0.06, size * 0.04), BackgroundColor3 = INK, ZIndex = z + 4 })
	corner(nose, size)
end

-- one Dino Dollar: green bill with a cartoon T-Rex in the middle seal
local function dinoBill(parent, size, z)
	z = z or 1
	local b = frame(parent, { Size = UDim2.fromOffset(size * 2, size), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = BILL_DARK, ZIndex = z })
	corner(b, math.max(3, size / 7))
	stroke(b, math.max(2, size / 14))
	local inner = frame(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.74), BackgroundColor3 = BILL_LIGHT, ZIndex = z + 1 })
	corner(inner, math.max(2, size / 10))
	-- little "$" in two corners
	label(inner, { Position = UDim2.fromScale(0.03, 0.02), Size = UDim2.fromScale(0.16, 0.42), Text = "$", TextColor3 = Color3.fromRGB(46, 107, 51), ZIndex = z + 2 })
	label(inner, { Position = UDim2.fromScale(0.81, 0.56), Size = UDim2.fromScale(0.16, 0.42), Text = "$", TextColor3 = Color3.fromRGB(46, 107, 51), ZIndex = z + 2 })
	local seal = frame(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size * 0.95, size * 0.8), BackgroundColor3 = BILL_DARK, ZIndex = z + 2 })
	corner(seal, size)
	stroke(seal, math.max(1.5, size / 22))
	rexHead(seal, size, z + 3)
	return b
end

-- a 3D stack of Dino Dollars: plain bills peeking out underneath, the dino bill on top
local function cashStack(parent, size, z, layers)
	z = z or 1
	layers = layers or 4
	local step = math.max(3, size * 0.14) -- how much each bill below sticks out
	local holder = frame(parent, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(size * 2 + 6, size + step * (layers - 1)),
		BackgroundTransparency = 1,
		ZIndex = z,
	})
	for i = layers - 1, 1, -1 do -- bottom bills first
		local shade = 1 - i * 0.12
		local under = frame(holder, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, (i % 2 == 0) and 3 or -3, 0, step * i),
			Size = UDim2.fromOffset(size * 2, size),
			BackgroundColor3 = Color3.new(BILL_DARK.R * shade, BILL_DARK.G * shade, BILL_DARK.B * shade),
			ZIndex = z + (layers - 1 - i),
		})
		corner(under, math.max(3, size / 7))
		stroke(under, math.max(2, size / 14))
		local band = frame(under, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(0.86, 0, 0, math.max(2, step * 0.45)), BackgroundColor3 = BILL_LIGHT, BackgroundTransparency = 0.25, ZIndex = z + (layers - 1 - i) })
		corner(band, 2)
	end
	local top = dinoBill(holder, size, z + layers)
	top.AnchorPoint = Vector2.new(0.5, 0)
	top.Position = UDim2.fromScale(0.5, 0)
	return holder
end

local gui = Instance.new("ScreenGui")
gui.Name = "MoneyUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5
gui.Parent = player:WaitForChild("PlayerGui")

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

-- ===================== Stats (bottom-left) =====================
-- UI tweaks #1 (user, Nov 24): no box, like the reference games. Icons + big outlined numbers sit straight on the
-- screen: Throw Power on top, cash under it, income under that. The holder keeps the name "CashBox" for tests.
local BLUE_POWER = Color3.fromRGB(95, 185, 255)
local ORANGE_HINT = Color3.fromRGB(255, 165, 60)

local cashBox = Instance.new("Frame")
cashBox.Name = "CashBox"
cashBox.AnchorPoint = Vector2.new(0, 1)
cashBox.Position = UDim2.new(0, 16, 1, -12)
cashBox.Size = UDim2.fromOffset(380, 186)
cashBox.BackgroundTransparency = 1
cashBox.Parent = gui
local cashBoxScale = Instance.new("UIScale")
cashBoxScale.Parent = cashBox

-- Throw Power row
local powerIcon = label(cashBox, {
	Name = "PowerIcon",
	Position = UDim2.fromOffset(8, 0),
	Size = UDim2.fromOffset(56, 56),
	Text = "💪",
})
local powerLabel = label(cashBox, {
	Name = "Power",
	Position = UDim2.fromOffset(74, 2),
	Size = UDim2.new(1, -80, 0, 54),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = BLUE_POWER,
	Text = "0",
})
textStroke(powerLabel, 3.5)

-- Cash row: Dino Dollar stack + big green number
local cashIcon = cashStack(cashBox, 26, 2, 4)
cashIcon.Position = UDim2.fromOffset(38, 104)
cashIcon.Rotation = -6

local cashLabel = label(cashBox, {
	Name = "Cash",
	Position = UDim2.fromOffset(74, 62),
	Size = UDim2.new(1, -80, 0, 76),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = CASH_GREEN,
	Text = "$0",
})
textStroke(cashLabel, 4)

-- Income under the cash
local incomeLabel = label(cashBox, {
	Name = "Income",
	Position = UDim2.fromOffset(76, 142),
	Size = UDim2.new(1, -82, 0, 38),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = CASH_GREEN,
	Text = "+$0/s",
})
textStroke(incomeLabel, 3)

local stats = player:WaitForChild("leaderstats")
local cash = stats:WaitForChild("Cash")

task.spawn(function()
	local power = stats:WaitForChild("Throw Power", 30)
	if not power then
		return
	end
	local function showPower()
		powerLabel.Text = AnimalData.FormatMoney(power.Value):gsub("^%$", "")
	end
	power.Changed:Connect(showPower)
	showPower()
end)

local shown = cash.Value -- the number on screen; it chases the real cash
local heldBack = 0 -- offline earnings kept off the counter until CLAIM is pressed
local lastTarget = cash.Value

local function floatGain(amount)
	local t = label(gui, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 110, 1, -196),
		Size = UDim2.fromOffset(220, 40),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = CASH_GREEN,
		Text = "+" .. AnimalData.FormatMoney(amount),
	})
	local s = textStroke(t, 3)
	TweenService:Create(t, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0, 110, 1, -256), TextTransparency = 1 }):Play()
	TweenService:Create(s, TweenInfo.new(1.1), { Transparency = 1 }):Play()
	task.delay(1.2, function()
		t:Destroy()
	end)
end

local function pop(size)
	cashBoxScale.Scale = size
	TweenService:Create(cashBoxScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- react to cash changes: big gains pop and float a "+$X"
cash.Changed:Connect(function()
	local target = cash.Value - heldBack
	local gain = target - lastTarget
	local income = player:GetAttribute("IncomePerSec") or 0
	if gain > 0 and gain > math.max(income * 3, lastTarget * 0.05, 10) then
		pop(1.12)
		floatGain(gain)
	end
	lastTarget = target
end)

-- count the shown number toward the real one every frame
RunService.RenderStepped:Connect(function(dt)
	local target = cash.Value - heldBack
	local diff = target - shown
	if math.abs(diff) < 1 then
		shown = target
	else
		shown += diff * math.min(1, dt * 7)
	end
	cashLabel.Text = AnimalData.FormatMoney(math.floor(shown + 0.5))
end)

local function updateIncome()
	local income = player:GetAttribute("IncomePerSec") or 0
	if income > 0 then
		incomeLabel.Text = "+" .. AnimalData.FormatMoney(income) .. "/s"
		incomeLabel.TextColor3 = CASH_GREEN
	else
		incomeLabel.Text = "Place dinos in your pen!"
		incomeLabel.TextColor3 = ORANGE_HINT
	end
end
player:GetAttributeChangedSignal("IncomePerSec"):Connect(updateIncome)
updateIncome()

-- ===================== Short messages ("Your pen is full!") =====================
local toast = label(gui, {
	Name = "Toast",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 250), -- below the zone banner strip
	Size = UDim2.fromOffset(640, 46),
	Visible = false,
	ZIndex = 40,
	Text = "",
})
textStroke(toast, 3)
local toastToken = 0
local function showToast(text)
	toastToken += 1
	local my = toastToken
	toast.Text = text
	toast.Visible = true
	task.delay(2.5, function()
		if my == toastToken then
			toast.Visible = false
		end
	end)
end
PenMessage.OnClientEvent:Connect(showToast)

-- ===================== Welcome Back popup =====================
local dim = Instance.new("TextButton") -- dark cover that blocks clicks behind it
dim.Name = "WelcomeBack"
dim.Size = UDim2.fromScale(1, 1)
dim.BackgroundColor3 = Color3.new(0, 0, 0)
dim.BackgroundTransparency = 0.45
dim.Text = ""
dim.AutoButtonColor = false
dim.Visible = false
dim.ZIndex = 20
dim.Parent = gui

local CARD_POS = UDim2.fromScale(0.5, 0.52)
local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = CARD_POS
card.Size = UDim2.fromOffset(480, 380)
card.BackgroundColor3 = Color3.fromRGB(250, 248, 240)
card.ZIndex = 21
card.Parent = dim
corner(card, 26)
stroke(card, 6)
local cardScale = Instance.new("UIScale")
cardScale.Parent = card

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 74)
header.BackgroundColor3 = YELLOW
header.ZIndex = 22
header.Parent = card
corner(header, 26)
local headerFill = Instance.new("Frame")
headerFill.Position = UDim2.new(0, 0, 1, -26)
headerFill.Size = UDim2.new(1, 0, 0, 26)
headerFill.BackgroundColor3 = YELLOW
headerFill.BorderSizePixel = 0
headerFill.ZIndex = 22
headerFill.Parent = header
local headerLine = Instance.new("Frame")
headerLine.Position = UDim2.new(0, 0, 1, -2)
headerLine.Size = UDim2.new(1, 0, 0, 5)
headerLine.BackgroundColor3 = INK
headerLine.BorderSizePixel = 0
headerLine.ZIndex = 23
headerLine.Parent = header
textStroke(label(header, { Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -32, 0, 52), Text = "WELCOME BACK!", ZIndex = 24 }), 3.5)

local awayText = label(card, {
	Position = UDim2.fromOffset(24, 88),
	Size = UDim2.new(1, -48, 0, 30),
	Text = "While you were away, your dinos earned",
	TextColor3 = INK,
	ZIndex = 22,
})

local amountRow = Instance.new("Frame")
amountRow.Position = UDim2.fromOffset(24, 124)
amountRow.Size = UDim2.new(1, -48, 0, 86)
amountRow.BackgroundTransparency = 1
amountRow.ZIndex = 22
amountRow.Parent = card
local bigStack = cashStack(amountRow, 32, 23, 5)
bigStack.Position = UDim2.new(0, 40, 0.5, 0)
bigStack.Rotation = -6
local amountText = label(amountRow, {
	Position = UDim2.fromOffset(92, 0),
	Size = UDim2.new(1, -92, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "$0",
	TextColor3 = CASH_GREEN,
	ZIndex = 23,
})
textStroke(amountText, 4)
local amountScale = Instance.new("UIScale")
amountScale.Parent = amountText

local detailText = label(card, {
	Position = UDim2.fromOffset(24, 216),
	Size = UDim2.new(1, -48, 0, 24),
	Text = "",
	TextColor3 = Color3.fromRGB(120, 110, 100),
	ZIndex = 22,
})
local nannyHint = label(card, {
	Position = UDim2.fromOffset(24, 242),
	Size = UDim2.new(1, -48, 0, 22),
	Text = "Upgrade your Dino Nanny to earn for longer!",
	TextColor3 = Color3.fromRGB(230, 120, 40),
	Visible = false,
	ZIndex = 22,
})

local claim = button(card, { Name = "Claim", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 24, 1, -22), Size = UDim2.fromOffset(200, 72), Text = "CLAIM", ZIndex = 22 }, GREEN)
local claim2x = button(card, { Name = "Claim2x", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -22), Size = UDim2.fromOffset(212, 72), Text = "2X  ·  25 R$", ZIndex = 22 }, PURPLE)
for _, d in ipairs({ claim, claim2x }) do
	for _, c in ipairs(d:GetChildren()) do
		if c:IsA("GuiObject") then
			c.ZIndex = 23
		end
	end
end

-- screen pixels -> this GUI's (scaled) offset units
local function toLocal(v)
	return v / scale.Scale
end

local function fadeOutBill(c, t)
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("Frame") then
			TweenService:Create(d, TweenInfo.new(t), { BackgroundTransparency = 1 }):Play()
		elseif d:IsA("TextLabel") then
			TweenService:Create(d, TweenInfo.new(t), { TextTransparency = 1 }):Play()
		elseif d:IsA("UIStroke") then
			TweenService:Create(d, TweenInfo.new(t), { Transparency = 1 }):Play()
		end
	end
	TweenService:Create(c, TweenInfo.new(t), { BackgroundTransparency = 1 }):Play()
end

-- cash that bursts out of the card
local function cashBurst(count)
	local center = toLocal(card.AbsolutePosition + card.AbsoluteSize / 2)
	for _ = 1, count do
		local c = dinoBill(gui, math.random(18, 26), 30)
		local start = Vector2.new(center.X, center.Y - 30)
		c.Position = UDim2.fromOffset(start.X, start.Y)
		local angle = math.random() * math.pi * 2
		local dist = math.random(170, 330)
		local stop = start + Vector2.new(math.cos(angle) * dist, math.sin(angle) * dist * 0.7 + 60)
		TweenService:Create(c, TweenInfo.new(0.7 + math.random() * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(stop.X, stop.Y), Rotation = math.random(-200, 200) }):Play()
		task.delay(0.6, function()
			fadeOutBill(c, 0.5)
		end)
		task.delay(1.3, function()
			c:Destroy()
		end)
	end
end

-- cash that flies from the card into the cash box on CLAIM
local function cashToCashBox(count)
	local from = toLocal(card.AbsolutePosition + card.AbsoluteSize / 2)
	local to = toLocal(cashIcon.AbsolutePosition + cashIcon.AbsoluteSize / 2)
	for i = 1, count do
		local c = dinoBill(gui, 20, 30)
		c.Rotation = math.random(-25, 25)
		local jitter = Vector2.new(math.random(-90, 90), math.random(-60, 60))
		c.Position = UDim2.fromOffset(from.X + jitter.X, from.Y + jitter.Y)
		task.delay(i * 0.03, function()
			TweenService:Create(c, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(to.X, to.Y), Size = UDim2.fromOffset(24, 12), Rotation = -8 }):Play()
			task.delay(0.55, function()
				c:Destroy()
			end)
		end)
	end
end

local function shake(duration, strength)
	local start = os.clock()
	while os.clock() - start < duration do
		local k = 1 - (os.clock() - start) / duration
		card.Position = CARD_POS + UDim2.fromOffset(math.random(-strength, strength) * k, math.random(-strength, strength) * k)
		card.Rotation = math.random(-2, 2) * k
		task.wait()
	end
	card.Position = CARD_POS
	card.Rotation = 0
end

local function formatTime(seconds)
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	if h > 0 then
		return ("%dh %dm"):format(h, m)
	end
	return ("%dm"):format(math.max(m, 1))
end

local showToken = 0
local ready = false -- CLAIM only works once the count-up has finished

OfflineEarnings.OnClientEvent:Connect(function(info)
	showToken += 1
	local my = showToken
	ready = false
	-- keep the offline cash off the counter until CLAIM, so it lands with a bang
	heldBack = info.earned
	shown = math.min(shown, cash.Value - heldBack)
	lastTarget = cash.Value - heldBack

	awayText.Text = ("While you were away (%s), your dinos earned"):format(formatTime(info.seconds))
	detailText.Text = ("Offline rate %d%% · up to %dh"):format(info.rate * 100, info.hours)
	nannyHint.Visible = info.seconds > info.counted
	amountText.Text = "$0"

	dim.Visible = true
	cardScale.Scale = 0.3
	TweenService:Create(cardScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.wait(0.35)
	if my ~= showToken then
		return
	end
	cashBurst(18)

	-- count the amount up: fast at first, slowing at the end
	local t0 = os.clock()
	local DURATION = 1.2
	while os.clock() - t0 < DURATION do
		if my ~= showToken then
			return
		end
		local p = (os.clock() - t0) / DURATION
		p = 1 - (1 - p) ^ 3
		amountText.Text = AnimalData.FormatMoney(math.floor(info.earned * p))
		task.wait()
	end
	amountText.Text = AnimalData.FormatMoney(info.earned)
	amountScale.Scale = 1.25
	TweenService:Create(amountScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	cashBurst(10)
	shake(0.35, 10)
	ready = true
end)

local function close()
	if not ready then
		return
	end
	ready = false
	showToken += 1
	TweenService:Create(cardScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.2 }):Play()
	cashToCashBox(14)
	task.wait(0.2)
	dim.Visible = false
	task.wait(0.35)
	-- let the counter run up to the real cash now
	local gained = heldBack
	heldBack = 0
	lastTarget = cash.Value
	if gained > 0 then
		pop(1.2)
		floatGain(gained)
	end
end

claim.Activated:Connect(close)
claim2x.Activated:Connect(function()
	-- wired to the "2x Offline Claim" developer product on Dec 12
	showToast("2x claim is coming soon!")
end)
