-- Sounds (client): music playlist, cartoony sound effects, and the MUSIC / SFX buttons
-- Throw Food For Dinosaurs
-- Put this file in: src/client/SoundClient.client.lua
--
-- Everything here only plays sounds on YOUR screen. It listens to things the game already does
-- (throws, catches, toasts, buttons) so the other scripts don't need to know about sounds.
--   * Music: a playful, upbeat piano playlist that loops forever. The main theme always plays first.
--   * Throw = whoosh, landing = soft pop, suspense = heartbeat + riser,
--     reveal = pop + a roar that gets deeper and louder the rarer the dino (Common is a tiny squeak),
--     Epic gets a small sting and Legendary or better gets a big one.
--   * Every button clicks. Selling and claiming jingle coins. "Not enough cash!" style toasts buzz.
--   * Two buttons under the Bag turn music and sound effects on/off. The server saves your choice.
-- All the sounds are licensed from the Creator Store (Roblox, APM, ProSoundEffects or verified sellers).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local AnimalData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Animals"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")

-- ===== The sounds (change ids / volumes here) =====
local MUSIC = { -- the first one is the game's main theme: it always plays first when you join
	{ id = 94559165899826, name = "Playful Morning Piano (Upbeat Swing)" },
	{ id = 100433154259430, name = "Bright Day Stride (Upbeat Piano Rhythm)" },
	{ id = 120244567964516, name = "Creative Spark: Upbeat Piano" },
}
local MUSIC_VOLUME = 0.4

local SFX = {
	Whoosh = { id = 80984744279155, volume = 0.6 },
	Pop = { id = 106984966606682, volume = 0.7 },
	Heartbeat = { id = 132163421525060, volume = 0.6 },
	Riser = { id = 94077390731779, volume = 0.35 },
	Roar = { id = 9113985445, volume = 0.8 },
	RoarAlt = { id = 9113985604, volume = 0.8 },
	StingSmall = { id = 1840076509, volume = 0.5 },
	StingBig = { id = 1839881844, volume = 0.6 },
	Coin = { id = 130378474223829, volume = 0.5 },
	RetroCoin = { id = 138309872562566, volume = 0.4 },
	Click = { id = 15675059323, volume = 0.5 },
	Error = { id = 91501650514390, volume = 0.45 },
}

-- how the reveal roar sounds for each rarity: speed (higher = squeakier and shorter), volume, which sting
local ROAR_BY_RARITY = {
	Common = { speed = 1.9, volume = 0.25 },
	Uncommon = { speed = 1.6, volume = 0.35 },
	Rare = { speed = 1.35, volume = 0.45 },
	Epic = { speed = 1.15, volume = 0.6, sting = "StingSmall" },
	Legendary = { speed = 1.0, volume = 0.75, sting = "StingBig" },
	Mythic = { speed = 0.9, volume = 0.9, sting = "StingBig" },
	Godly = { speed = 0.82, volume = 1.0, sting = "StingBig", layer = true },
	PRIMAL = { speed = 0.75, volume = 1.0, sting = "StingBig", layer = true },
	Secret = { speed = 0.7, volume = 1.0, sting = "StingBig", layer = true },
}

-- ===== Sound groups (the buttons turn these up and down) =====
local function group(name, volume)
	local g = SoundService:FindFirstChild(name)
	if not g then
		g = Instance.new("SoundGroup")
		g.Name = name
		g.Parent = SoundService
	end
	g.Volume = volume
	return g
end
local musicGroup = group("Music", 1)
local sfxGroup = group("SFX", 1)

local templates = {}
local preload = {}
for name, info in pairs(SFX) do
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = "rbxassetid://" .. info.id
	s.Volume = info.volume
	s.SoundGroup = sfxGroup
	templates[name] = s
	table.insert(preload, s)
end

-- play a sound effect once; opts: speed, volume (multiplier), delay
local function play(name, opts)
	opts = opts or {}
	local t = templates[name]
	if not t or sfxGroup.Volume <= 0 then
		return
	end
	local function go()
		local s = t:Clone()
		s.PlaybackSpeed = opts.speed or 1
		s.Volume = t.Volume * (opts.volume or 1)
		s.Parent = SoundService
		s:Play()
		s.Ended:Connect(function()
			s:Destroy()
		end)
		task.delay(12, function()
			if s.Parent then
				s:Destroy()
			end
		end)
	end
	if opts.delay and opts.delay > 0 then
		task.delay(opts.delay, go)
	else
		go()
	end
end

-- ===== Music playlist =====
local songs = {}
for i, m in ipairs(MUSIC) do
	local s = Instance.new("Sound")
	s.Name = "Music" .. i
	s.SoundId = "rbxassetid://" .. m.id
	s.Volume = MUSIC_VOLUME
	s.SoundGroup = musicGroup
	s.Parent = SoundService
	songs[i] = s
	table.insert(preload, s)
end

local musicOn = true
local current = 1 -- start with the main theme
local function playSong(i)
	current = i
	local s = songs[i]
	s.TimePosition = 0
	s.Volume = 0
	s:Play()
	TweenService:Create(s, TweenInfo.new(2), { Volume = MUSIC_VOLUME }):Play()
end
for i, s in ipairs(songs) do
	s.Ended:Connect(function()
		if musicOn and current == i then
			task.wait(1.5) -- a short breath between songs
			if musicOn and current == i then
				playSong(i % #songs + 1)
			end
		end
	end)
end

local function setMusic(on)
	musicOn = on
	if on then
		local s = songs[current]
		if s.IsPaused and s.TimePosition > 0 then
			s:Resume()
			TweenService:Create(s, TweenInfo.new(1), { Volume = MUSIC_VOLUME }):Play()
		elseif not s.IsPlaying then
			playSong(current)
		end
	else
		for _, s in ipairs(songs) do
			if s.IsPlaying then
				s:Pause()
			end
		end
	end
end

local function setSfx(on)
	sfxGroup.Volume = on and 1 or 0
end

task.spawn(function()
	pcall(function()
		ContentProvider:PreloadAsync(preload)
	end)
end)

-- ===== MUSIC / SFX buttons (left edge) =====
-- UI tweaks #1 (user, Nov 24): dark-frame squares like the reference games (dark rounded frame, big icon,
-- white outlined label across the bottom). Off = icon greyed out + red slash.
local FONT = Enum.Font.FredokaOne
local INK = Color3.fromRGB(35, 30, 40)
local FRAME_DARK = Color3.fromRGB(48, 48, 62)
local RED = Color3.fromRGB(235, 75, 70)
local SIZE = 76

local gui = Instance.new("ScreenGui")
gui.Name = "SoundUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function toggleButton(name, icon, text, y)
	local b = Instance.new("TextButton")
	b.Name = name
	b.AnchorPoint = Vector2.new(0, 0.5)
	b.Position = UDim2.new(0, 14, 0.5, y)
	b.Size = UDim2.fromOffset(SIZE, SIZE)
	b.BackgroundColor3 = FRAME_DARK
	b.Text = ""
	b.AutoButtonColor = true
	b.Parent = gui
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 16)
	c.Parent = b
	local st = Instance.new("UIStroke")
	st.Thickness = 4
	st.Color = INK
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = b
	local shade = Instance.new("UIGradient")
	shade.Rotation = 90
	shade.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 185))
	shade.Parent = b
	local rim = Instance.new("Frame") -- lighter inner rim
	rim.Name = "Rim"
	rim.AnchorPoint = Vector2.new(0.5, 0.5)
	rim.Position = UDim2.fromScale(0.5, 0.5)
	rim.Size = UDim2.new(1, -8, 1, -8)
	rim.BackgroundTransparency = 1
	rim.Parent = b
	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0, 12)
	rc.Parent = rim
	local rs = Instance.new("UIStroke")
	rs.Thickness = 2
	rs.Color = Color3.fromRGB(110, 110, 130)
	rs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rs.Parent = rim

	local iconLabel = Instance.new("TextLabel")
	iconLabel.Name = "Icon"
	iconLabel.BackgroundTransparency = 1
	iconLabel.Position = UDim2.new(0, 8, 0, 6)
	iconLabel.Size = UDim2.new(1, -16, 0.6, 0)
	iconLabel.Font = FONT
	iconLabel.TextScaled = true
	iconLabel.Text = icon
	iconLabel.Parent = b

	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Label"
	textLabel.BackgroundTransparency = 1
	textLabel.AnchorPoint = Vector2.new(0.5, 1)
	textLabel.Position = UDim2.new(0.5, 0, 1, 6)
	textLabel.Size = UDim2.new(1, 6, 0.36, 0)
	textLabel.Font = FONT
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Text = text
	textLabel.Parent = b
	local ts = Instance.new("UIStroke")
	ts.Thickness = 2.5
	ts.Color = INK
	ts.Parent = textLabel

	-- a red slash across the icon when it's off
	local slash = Instance.new("Frame")
	slash.Name = "Off"
	slash.AnchorPoint = Vector2.new(0.5, 0.5)
	slash.Position = UDim2.fromScale(0.5, 0.36)
	slash.Size = UDim2.new(0.8, 0, 0, 6)
	slash.Rotation = -45
	slash.BackgroundColor3 = RED
	slash.BorderSizePixel = 0
	slash.Visible = false
	slash.ZIndex = 3
	slash.Parent = b
	local ss = Instance.new("UIStroke")
	ss.Thickness = 2
	ss.Color = INK
	ss.Parent = slash
	local scale = Instance.new("UIScale")
	scale.Parent = b
	return b, slash, scale, iconLabel
end

-- stacked on the middle-left, where the Bag button used to be
local musicButton, musicSlash, musicScale, musicIcon = toggleButton("MusicButton", "🎵", "Music", -44)
local sfxButton, sfxSlash, sfxScale, sfxIcon = toggleButton("SfxButton", "🔊", "Sounds", 44)

local function paint()
	local m = player:GetAttribute("MusicOn") ~= false
	local s = player:GetAttribute("SfxOn") ~= false
	musicIcon.TextTransparency = m and 0 or 0.55
	musicSlash.Visible = not m
	sfxIcon.Text = s and "🔊" or "🔈"
	sfxIcon.TextTransparency = s and 0 or 0.55
	sfxSlash.Visible = not s
end

local function apply()
	setMusic(player:GetAttribute("MusicOn") ~= false)
	setSfx(player:GetAttribute("SfxOn") ~= false)
	paint()
end

local SoundSettings -- the server makes it (DataSave) and saves what we send
task.spawn(function()
	SoundSettings = remotes:WaitForChild("SoundSettings", 30)
end)

local function bounce(scale)
	scale.Scale = 0.85
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function send()
	if SoundSettings then
		SoundSettings:FireServer(player:GetAttribute("MusicOn") ~= false, player:GetAttribute("SfxOn") ~= false)
	end
end

musicButton.Activated:Connect(function()
	player:SetAttribute("MusicOn", not (player:GetAttribute("MusicOn") ~= false))
	bounce(musicScale)
	send()
end)
sfxButton.Activated:Connect(function()
	player:SetAttribute("SfxOn", not (player:GetAttribute("SfxOn") ~= false))
	bounce(sfxScale)
	send()
	play("Click") -- you hear it when it turns back on
end)
player:GetAttributeChangedSignal("MusicOn"):Connect(apply)
player:GetAttributeChangedSignal("SfxOn"):Connect(apply)

-- wait a moment for the saved choice to arrive from the server, then start
task.spawn(function()
	local t0 = os.clock()
	while player:GetAttribute("MusicOn") == nil and os.clock() - t0 < 8 do
		task.wait(0.2)
	end
	apply()
end)

-- ===== Every button clicks =====
local NO_CLICK = { ThrowButton = true, MusicButton = true, SfxButton = true } -- these make their own sounds
local hooked = setmetatable({}, { __mode = "k" })
local function hook(obj)
	if not obj:IsA("GuiButton") or hooked[obj] or NO_CLICK[obj.Name] then
		return
	end
	hooked[obj] = true
	obj.Activated:Connect(function()
		if obj.Name == "Claim" then
			-- Welcome Back CLAIM: a shower of coins
			for i = 0, 6 do
				play(i % 2 == 0 and "Coin" or "RetroCoin", { delay = 0.25 + i * 0.08, speed = 1 + i * 0.05, volume = 0.8 })
			end
		end
		play("Click")
	end)
end
for _, d in ipairs(playerGui:GetDescendants()) do
	hook(d)
end
playerGui.DescendantAdded:Connect(hook)

-- Bag panel sliding in: a soft whoosh
task.spawn(function()
	local bag = playerGui:WaitForChild("BagUI", 30)
	local panel = bag and bag:WaitForChild("BagPanel", 10)
	if panel then
		panel:GetPropertyChangedSignal("Visible"):Connect(function()
			if panel.Visible then
				play("Whoosh", { speed = 1.5, volume = 0.5 })
			end
		end)
	end
end)

-- ===== Throwing =====
local FoodThrown = remotes:WaitForChild("FoodThrown")
FoodThrown.OnClientEvent:Connect(function(d)
	if d.ownerUserId ~= player.UserId then
		return
	end
	play("Whoosh", { speed = 0.9 + math.random() * 0.2 })
	-- a soft bonk when it lands
	play("Pop", { delay = d.duration or 2, speed = 0.55, volume = 0.9 })
end)

-- ===== Catch: suspense, then the reveal =====
local AnimalIncoming = remotes:WaitForChild("AnimalIncoming")
AnimalIncoming.OnClientEvent:Connect(function(info)
	local revealTime = (info and info.revealTime) or 2.6
	-- same suspense for every rarity, so it never gives the result away
	play("Heartbeat", { speed = 2.5 / revealTime })
	play("Riser", { speed = 3.1 / revealTime })
	local rarity = (info and info.rarity) or "Common"
	local r = ROAR_BY_RARITY[rarity] or ROAR_BY_RARITY.Common
	task.delay(revealTime, function()
		play("Pop", { speed = 1.1 })
		play("Roar", { speed = r.speed, volume = r.volume })
		if r.layer then
			play("RoarAlt", { speed = r.speed * 0.9, volume = r.volume * 0.7, delay = 0.1 })
		end
		if r.sting then
			play(r.sting, { delay = 0.15 })
		end
		if info and info.isNew then
			play("RetroCoin", { delay = 0.5, speed = 1.3, volume = 0.6 }) -- the NEW! badge
		end
	end)
end)

-- ===== Toasts from the server: coins for good news, a buzz for "can't do that" =====
local PenMessage = remotes:WaitForChild("PenMessage", 30)
if PenMessage then
	PenMessage.OnClientEvent:Connect(function(text)
		text = tostring(text)
		if text:find("Not enough") or text:find("full") or text:find("first") or text:find("^That's ") then
			play("Error")
		elseif text:find("^Sold") then
			play("Coin")
			play("RetroCoin", { delay = 0.1, speed = 1.2 })
		elseif text:find("upgraded") or text:find("expanded") then
			play("Pop", { speed = 1.3 })
			play("StingSmall", { volume = 0.7 })
		elseif text:find("best dinos") then
			play("Pop", { speed = 1.2 })
		end
	end)
end

-- ===== Welcome Back popup: coins as the number lands =====
local OfflineEarnings = remotes:WaitForChild("OfflineEarnings", 30)
if OfflineEarnings then
	OfflineEarnings.OnClientEvent:Connect(function()
		for i = 0, 4 do
			play("RetroCoin", { delay = 0.4 + i * 0.18, speed = 0.9 + i * 0.08, volume = 0.6 })
		end
		play("Coin", { delay = 1.25, speed = 1.1 }) -- matches the count-up finishing (MoneyClient, 1.2s)
	end)
end
