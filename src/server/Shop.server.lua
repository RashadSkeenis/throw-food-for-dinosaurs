-- Script 5a (server): Food Shop — buy foods once, equip one, throw it forever
-- Throw Food For Dinosaurs
-- Put this file in: src/server/Shop.server.lua
--
-- How it works:
--   * 10 foods (src/shared/Animals.luau: FoodOrder, FoodPrices, FoodOdds). Orange is free.
--   * You buy them in order: a food can only be bought once you own the one before it.
--   * Buying takes the cash, adds the food to player.OwnedFoods (saved by DataSave) and equips it.
--   * Equipping sets the player's EquippedFood attribute, which Throw.server.lua reads.
--   * The shop opens from the Shop button (left edge) or the prompt at the Food Shop stand in the hub.
-- The server checks everything; the screen (ShopClient) only asks.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimalData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Animals"))

local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage
local function remote(name)
	local r = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local BuyFood = remote("BuyFood") -- client -> server: food name
local EquipFood = remote("EquipFood") -- client -> server: food name
local ShopResult = remote("ShopResult") -- server -> client: ok, message

local ORDER = AnimalData.FoodOrder
local PRICES = AnimalData.FoodPrices
local INDEX = {}
for i, name in ipairs(ORDER) do
	INDEX[name] = i
end

local COOLDOWN = 0.3
local lastAsk = {}

local function tooFast(player)
	local now = os.clock()
	if lastAsk[player] and now - lastAsk[player] < COOLDOWN then
		return true
	end
	lastAsk[player] = now
	return false
end

local function owns(player, name)
	local owned = player:FindFirstChild("OwnedFoods")
	return owned ~= nil and owned:FindFirstChild(name) ~= nil
end

BuyFood.OnServerEvent:Connect(function(player, name)
	if tooFast(player) then
		return
	end
	if type(name) ~= "string" or not INDEX[name] then
		return
	end
	local owned = player:FindFirstChild("OwnedFoods")
	local stats = player:FindFirstChild("leaderstats")
	local cash = stats and stats:FindFirstChild("Cash")
	if not owned or not cash then
		return -- save not loaded yet
	end
	if owns(player, name) then
		ShopResult:FireClient(player, false, "You already own " .. name .. "!")
		return
	end
	local i = INDEX[name]
	if i > 1 and not owns(player, ORDER[i - 1]) then
		ShopResult:FireClient(player, false, "Buy " .. ORDER[i - 1] .. " first!")
		return
	end
	local price = PRICES[name] or math.huge
	if cash.Value < price then
		ShopResult:FireClient(player, false, "Not enough cash!")
		return
	end
	cash.Value -= price
	local v = Instance.new("BoolValue")
	v.Name = name
	v.Value = true
	v.Parent = owned
	player:SetAttribute("EquippedFood", name)
	ShopResult:FireClient(player, true, "Bought " .. name .. "!")
end)

EquipFood.OnServerEvent:Connect(function(player, name)
	if tooFast(player) then
		return
	end
	if type(name) ~= "string" or not INDEX[name] or not owns(player, name) then
		return
	end
	player:SetAttribute("EquippedFood", name)
	ShopResult:FireClient(player, true, name .. " equipped!")
end)

Players.PlayerRemoving:Connect(function(player)
	lastAsk[player] = nil
end)

-- ===== Prompt at the Food Shop stand in the hub =====
-- Opening the shop is only a screen thing, so ShopClient listens for this prompt itself.
local map = workspace:WaitForChild("Map")
local sign = map:WaitForChild("FoodShopAreaSign", 10)
if sign and not sign:FindFirstChild("ShopPrompt") then
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ShopPrompt"
	prompt.ObjectText = "Food Shop"
	prompt.ActionText = "Open"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 16
	prompt.RequiresLineOfSight = false
	prompt.Parent = sign
end
