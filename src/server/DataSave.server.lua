-- Script 1: Data saving + leaderstats (Cash, Throw Power, LastSeen) + Inventory and Dino Index (Script 3) + pen slots and Dino Nanny (Script 4) + owned/equipped food (Script 5a)
-- Throw Food For Dinosaurs

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Studio playtests use a separate TEST save, so the real save is never changed by testing.
-- The first time, the test save starts as a copy of the real save (the real one is only read).
local REAL_STORE_NAME = "PlayerData_v1"
local IS_STUDIO = RunService:IsStudio()
local realStore = DataStoreService:GetDataStore(REAL_STORE_NAME)
local store = IS_STUDIO and DataStoreService:GetDataStore(REAL_STORE_NAME .. "_StudioTest") or realStore

local DEFAULTS = {
	Cash = 0,
	ThrowPower = 10,
}

local AUTOSAVE_SECONDS = 60
local loaded = {}

-- Try a DataStore call up to 3 times before giving up
local function retry(fn)
	for attempt = 1, 3 do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn("DataStore attempt " .. attempt .. " failed: " .. tostring(result))
		if attempt < 3 then
			task.wait(2 ^ attempt)
		end
	end
	return false
end

local function keyFor(player)
	return "u_" .. player.UserId
end

local function onJoin(player)
	local ok, data = retry(function()
		local saved = store:GetAsync(keyFor(player))
		if saved == nil and IS_STUDIO then
			saved = realStore:GetAsync(keyFor(player)) -- read only: copy of the real save
		end
		return saved
	end)
	if not ok then
		-- Never let a player play on a blank save, or we'd overwrite their real one
		player:Kick("Couldn't load your save. Please rejoin!")
		return
	end
	data = data or {}

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"

	local cash = Instance.new("NumberValue")
	cash.Name = "Cash"
	cash.Value = data.Cash or DEFAULTS.Cash
	cash.Parent = stats

	local power = Instance.new("NumberValue")
	power.Name = "Throw Power"
	power.Value = data.ThrowPower or DEFAULTS.ThrowPower
	power.Parent = stats

	stats.Parent = player

	-- When this player was last online (0 = first time playing).
	-- Script 4 uses this for offline earnings.
	player:SetAttribute("LastSeen", data.LastSeen or 0)
	-- Script 4: pen size and Dino Nanny level
	player:SetAttribute("PenSlots", data.PenSlots or 6)
	player:SetAttribute("NannyLevel", data.NannyLevel or 0)
	-- Sound buttons (SoundClient): music and sound effects start on
	player:SetAttribute("MusicOn", data.MusicOn ~= false)
	player:SetAttribute("SfxOn", data.SfxOn ~= false)

	-- Inventory: every caught animal (Script 3). Each one is a StringValue:
	--   Name = its id, Value = animal name, attributes Rarity / Zone / CaughtAt
	local inv = Instance.new("Folder")
	inv.Name = "Inventory"
	for _, a in ipairs(data.Inventory or {}) do
		local entry = Instance.new("StringValue")
		entry.Name = a.id
		entry.Value = a.n
		entry:SetAttribute("Rarity", a.r)
		entry:SetAttribute("Zone", a.z)
		entry:SetAttribute("CaughtAt", a.t)
		entry:SetAttribute("PenSlot", a.p) -- set when the dino is in the pen (Script 4)
		entry.Parent = inv
	end
	inv.Parent = player

	-- Dino Index: every kind of animal this player has ever caught (BoolValue per name)
	local index = Instance.new("Folder")
	index.Name = "Index"
	for _, name in ipairs(data.Index or {}) do
		local v = Instance.new("BoolValue")
		v.Name = name
		v.Value = true
		v.Parent = index
	end
	index.Parent = player

	-- Food shop (Script 5a): every food you own (BoolValue per name) + the one you throw.
	-- Orange is free and always owned. Old names from before Nov 27 are renamed (Leaf -> Orange, Bread -> Baguette).
	local RENAMED = { Leaf = "Orange", Bread = "Baguette" }
	local owned = Instance.new("Folder")
	owned.Name = "OwnedFoods"
	local ownedList = data.OwnedFoods or {}
	table.insert(ownedList, "Orange")
	for _, name in ipairs(ownedList) do
		name = RENAMED[name] or name
		if not owned:FindFirstChild(name) then
			local v = Instance.new("BoolValue")
			v.Name = name
			v.Value = true
			v.Parent = owned
		end
	end
	owned.Parent = player
	local equipped = RENAMED[data.EquippedFood] or data.EquippedFood
	player:SetAttribute("EquippedFood", (equipped and owned:FindFirstChild(equipped)) and equipped or "Orange")

	loaded[player] = true
end

local function save(player)
	if not loaded[player] then
		return
	end
	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		return
	end
	local inventory = {}
	local inv = player:FindFirstChild("Inventory")
	if inv then
		for _, entry in ipairs(inv:GetChildren()) do
			table.insert(inventory, {
				id = entry.Name,
				n = entry.Value,
				r = entry:GetAttribute("Rarity"),
				z = entry:GetAttribute("Zone"),
				t = entry:GetAttribute("CaughtAt"),
				p = entry:GetAttribute("PenSlot"),
			})
		end
	end
	local indexList = {}
	local index = player:FindFirstChild("Index")
	if index then
		for _, v in ipairs(index:GetChildren()) do
			table.insert(indexList, v.Name)
		end
	end
	local ownedFoods = {}
	local owned = player:FindFirstChild("OwnedFoods")
	if owned then
		for _, v in ipairs(owned:GetChildren()) do
			table.insert(ownedFoods, v.Name)
		end
	end
	local payload = {
		OwnedFoods = ownedFoods,
		EquippedFood = player:GetAttribute("EquippedFood") or "Orange",
		Cash = stats.Cash.Value,
		ThrowPower = stats["Throw Power"].Value,
		LastSeen = os.time(),
		Inventory = inventory,
		Index = indexList,
		PenSlots = player:GetAttribute("PenSlots"),
		NannyLevel = player:GetAttribute("NannyLevel"),
		MusicOn = player:GetAttribute("MusicOn") ~= false,
		SfxOn = player:GetAttribute("SfxOn") ~= false,
	}
	retry(function()
		store:SetAsync(keyFor(player), payload)
	end)
end

-- The MUSIC / SFX buttons send their on/off choice here so it's saved with the rest of the data
local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage
local SoundSettings = remotes:FindFirstChild("SoundSettings") or Instance.new("RemoteEvent")
SoundSettings.Name = "SoundSettings"
SoundSettings.Parent = remotes
SoundSettings.OnServerEvent:Connect(function(player, musicOn, sfxOn)
	if type(musicOn) == "boolean" then
		player:SetAttribute("MusicOn", musicOn)
	end
	if type(sfxOn) == "boolean" then
		player:SetAttribute("SfxOn", sfxOn)
	end
end)

Players.PlayerAdded:Connect(onJoin)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onJoin, player)
end

Players.PlayerRemoving:Connect(function(player)
	save(player)
	loaded[player] = nil
end)

-- Save everyone when the server shuts down
game:BindToClose(function()
	if RunService:IsStudio() then
		task.wait(1)
	end
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(save, player)
	end
	task.wait(3)
end)

-- Autosave in case the server crashes
task.spawn(function()
	while true do
		task.wait(AUTOSAVE_SECONDS)
		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(save, player)
		end
	end
end)
