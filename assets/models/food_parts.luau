-- TFFD food builder v3 (Nov 27): BLOCKY studded bodies + NON-blocky small details.
-- User: "I like the blocky models, I'm just saying the smaller details shouldn't be blocky."
--   * Body = the cube block list from assets/models/food_voxels/<Food>.json (made in Blender with
--     food_builder.py). Detail colours in that list are removed or painted over (BODY_FIX below).
--   * Details = separate pieces in their own sizes/shapes (thin plates, wedges, balls, cylinders),
--     added by the DETAILS recipes below.
-- Run in Studio Edit mode with the Studio MCP execute_luau: paste the JSON array of all 10 food
-- files into JSON_TEXT. Units are studs BEFORE ScaleTo(0.55) (same as the Baby T-Rex).
-- Coordinates in DETAILS: x/z centred on the body, y = 0 at the body's bottom.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JSON_TEXT = [==[PASTE_JSON_HERE]==]
local ONLY = nil -- e.g. { "Golden Burger" }
local SCALE = 0.55

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- body colour fixes: key -> replacement key, or false to remove the block
local BODY_FIX = {
	["Orange"] = { nub = false },
	["Apple"] = { stem = false, leaf = false },
	["Baguette"] = { score = "crust" },
	["Watermelon"] = { seed = "flesh" },
	["Steak"] = { fat = "meat" },
	["Giant Drumstick"] = { bone = false, roast = "meat" },
	["Golden Burger"] = { patty = false, cheese = false, lettuce = false, seed = "bun" },
	["Rainbow Cake"] = { cherry = false },
	["Lava Pizza"] = { magma = "lava", hot = "lava" },
	["Cosmic Cookie"] = { yellow = "purple", pink = "purple", cyan = "purple" },
}
-- burger: top bun drops 1 layer (z >= 4 -> z - 1) so the new thinner fillings fit
local Z_SHIFT = { ["Golden Burger"] = function(z)
	return z >= 4 and z - 1 or z
end }

local model
local SIDES = { "Top", "Front", "Back", "Left", "Right", "Bottom" }
local function finish(p, color, surf)
	p.Material = Enum.Material.Plastic
	p.Color = color
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	surf = surf or "smooth"
	for _, s in ipairs(SIDES) do
		local t = Enum.SurfaceType.Smooth
		if surf == "std" then
			t = s == "Bottom" and Enum.SurfaceType.Inlet or Enum.SurfaceType.Studs
		elseif surf == "all" then
			t = Enum.SurfaceType.Studs
		end
		p[s .. "Surface"] = t
	end
	p.Parent = model
	return p
end

-- ===== detail helpers (smooth by default) =====
local function plate(sx, sy, sz, x, y, z, color, yaw, roll, surf) -- y = bottom
	local p = Instance.new("Part")
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = CFrame.new(x, y + sy / 2, z) * CFrame.Angles(0, math.rad(yaw or 0), math.rad(roll or 0))
	return finish(p, color, surf)
end
local function ball(dia, x, y, z, color, surf) -- y = centre
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(dia, dia, dia)
	p.CFrame = CFrame.new(x, y, z)
	return finish(p, color, surf)
end
local function cyl(dia, h, x, y, z, color, surf, tiltX, tiltZ) -- upright cylinder, y = bottom
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(h, dia, dia)
	p.CFrame = CFrame.new(x, y + h / 2, z)
		* CFrame.Angles(math.rad(tiltX or 0), 0, math.rad(tiltZ or 0))
		* CFrame.Angles(0, 0, math.pi / 2)
	return finish(p, color, surf)
end
local function rod(dia, len, from, dir, color, surf) -- cylinder from a point along a direction
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(len, dia, dia)
	local d = dir.Unit
	local mid = from + d * len / 2
	p.CFrame = CFrame.lookAt(mid, mid + d) * CFrame.Angles(0, math.pi / 2, 0)
	return finish(p, color, surf)
end
local function wedge(width, h, run, pos, out, color, upsideDown, surf, tilt)
	local p = Instance.new("WedgePart")
	p.Size = Vector3.new(width, h, run)
	local up = upsideDown and Vector3.new(0, -1, 0) or Vector3.new(0, 1, 0)
	p.CFrame = CFrame.lookAt(pos, pos + out, up) * CFrame.Angles(math.rad(tilt or 0), 0, 0)
	return finish(p, color, surf)
end

-- ===== details per food =====
local D = {}
D["Orange"] = function()
	rod(0.45, 0.9, Vector3.new(0, 3.9, 0), Vector3.new(0.15, 1, 0), rgb(110, 75, 35)) -- little stem
	wedge(1.0, 0.35, 1.6, Vector3.new(0.9, 4.5, 0), Vector3.new(1, 0, 0), rgb(60, 175, 55), false, nil, -15) -- leaf
end
D["Apple"] = function()
	rod(0.45, 1.5, Vector3.new(0, 3.9, 0), Vector3.new(-0.2, 1, 0), rgb(110, 70, 35)) -- stem, slight lean
	wedge(1.1, 0.35, 1.8, Vector3.new(0.95, 4.95, 0), Vector3.new(1, 0, 0), rgb(60, 170, 50), false, nil, -20) -- leaf
end
D["Baguette"] = function()
	for _, x in ipairs({ -1.8, 0, 1.8 }) do
		plate(0.5, 0.12, 2.3, x, 3, 0, rgb(160, 90, 35), 35) -- slanted score strips lying on top
	end
end
D["Watermelon"] = function()
	local seed = rgb(25, 25, 25)
	for _, s in ipairs({ { -1.4, 3.35, 15 }, { 0.3, 3.2, -10 }, { 1.35, 3.45, 20 }, { -0.5, 2.3, -15 }, { 0.6, 2.25, 10 } }) do
		plate(0.28, 0.5, 0.08, s[1], s[2], -1.04, seed, 0, s[3]) -- front seeds (thin teardrops)
		plate(0.28, 0.5, 0.08, -s[1] + 0.2, s[2] - 0.1, 1.04, seed, 0, -s[3]) -- back seeds
	end
end
D["Steak"] = function()
	-- T-bone: a T-shaped bone through the slab (big strip side + small fillet side) and a fat edge
	local bone, fat = rgb(245, 238, 215), rgb(245, 215, 170)
	plate(0.7, 2.1, 5.15, 0.9, 0, 0.1, bone) -- bone stem, front to back (shows on the sides too)
	plate(2.8, 2.1, 0.7, 0.6, 0, 1.9, bone) -- T crossbar at the back (reads as a T from the front)
	plate(0.12, 0.9, 3.0, -3.03, 1.05, 0, fat) -- fat edge along the big side
	plate(1.6, 0.9, 0.12, -1.0, 1.05, 2.53, fat, 0)
	plate(1.4, 0.12, 0.45, -1.4, 2, 0.6, fat, 30) -- a little marbling on top
end
D["Giant Drumstick"] = function()
	local bone = rgb(245, 235, 205)
	local from = Vector3.new(2.3, 2.0, 0)
	local dir = Vector3.new(math.cos(math.rad(15)), math.sin(math.rad(15)), 0)
	rod(0.8, 2.5, from, dir, bone) -- bone shaft, tilted up
	local tip = from + dir * 2.5
	ball(1.15, tip.X + 0.15, tip.Y, -0.45, bone) -- knobbly end
	ball(1.15, tip.X + 0.15, tip.Y, 0.45, bone)
end
D["Golden Burger"] = function()
	cyl(5.0, 1.0, 0, 1.0, 0, rgb(95, 55, 30), "all") -- patty, wider than the buns
	plate(4, 0.25, 4, 0, 2.0, 0, rgb(255, 210, 40), 45) -- cheese square, corners hang out
	wedge(0.6, 0.55, 0.3, Vector3.new(2.65, 1.85, 0), Vector3.new(1, 0, 0), rgb(255, 210, 40), true) -- cheese drips
	wedge(0.6, 0.55, 0.3, Vector3.new(0, 1.85, -2.65), Vector3.new(0, 0, -1), rgb(255, 210, 40), true)
	cyl(5.2, 0.4, 0, 2.25, 0, rgb(85, 185, 50)) -- lettuce
	for i = 0, 7 do -- frilly lettuce edge
		local a = i * math.pi / 4 + 0.2
		ball(0.7, math.cos(a) * 2.55, 2.45, math.sin(a) * 2.55, rgb(85, 185, 50))
	end
	cyl(4.3, 0.35, 0, 2.65, 0, rgb(225, 45, 40)) -- tomato
	local seed = rgb(255, 245, 205)
	for _, s in ipairs({ { -0.4, 5, 0.3 }, { 0.5, 5, -0.2 }, { 1.5, 4, 0.6 }, { -1.4, 4, -0.9 }, { 0.3, 4, 1.5 }, { -0.6, 4, -1.6 } }) do
		ball(0.35, s[1], s[2] + 0.08, s[3], seed) -- sesame seeds
	end
end
D["Rainbow Cake"] = function()
	ball(0.8, 1, 6.3, 0, rgb(250, 248, 240)) -- cream dollop
	ball(1.0, 1, 6.95, 0, rgb(230, 30, 60)) -- cherry
	rod(0.12, 0.6, Vector3.new(1, 7.35, 0), Vector3.new(0.3, 1, 0), rgb(70, 140, 40)) -- cherry stem
end
D["Lava Pizza"] = function()
	-- triangle slice (tip at the front, crust at the back): round lava toppings, bubbles, drips
	local o, y = rgb(255, 130, 0), rgb(255, 215, 40)
	for _, t in ipairs({ { -1.6, 1.8, o }, { 1.3, 1.6, y }, { 0, 0.5, o }, { -0.9, -0.6, y }, { 0.3, -1.8, o } }) do
		cyl(0.9, 0.2, t[1], 2, t[2], t[3])
	end
	ball(0.45, 1.6, 2.05, 0.2, y) -- lava bubbles
	ball(0.4, -0.1, 2.05, -2.7, o)
	ball(0.5, 3.5, 1.55, 2.0, o) -- lava dripping over the edges
	ball(0.45, -2.5, 1.5, 0.2, o)
end
D["Cosmic Cookie"] = function()
	local function star(x, z, s, color)
		plate(s, 0.12, s * 0.28, x, 2, z, color, 0)
		plate(s, 0.12, s * 0.28, x, 2, z, color, 90)
		plate(s * 0.7, 0.12, s * 0.22, x, 2.01, z, color, 45)
		plate(s * 0.7, 0.12, s * 0.22, x, 2.01, z, color, -45)
	end
	star(0, 0, 1.9, rgb(255, 220, 40))
	star(1.4, -1.0, 1.0, rgb(255, 80, 200))
	star(-1.3, 1.1, 1.0, rgb(40, 220, 255))
	for _, s in ipairs({ { 1.5, 1.2, rgb(255, 220, 40) }, { -1.5, -1.2, rgb(255, 80, 200) }, { 0.2, -1.9, rgb(40, 220, 255) }, { -0.4, 1.9, rgb(255, 255, 255) } }) do
		ball(0.4, s[1], 2.08, s[2], s[3]) -- round sprinkles
	end
end

local EFFECTS = {
	["Golden Burger"] = function(root)
		local s = Instance.new("Sparkles")
		s.SparkleColor = rgb(255, 215, 60)
		s.Parent = root
	end,
	["Lava Pizza"] = function(root)
		local l = Instance.new("PointLight")
		l.Color = rgb(255, 110, 20)
		l.Range = 8
		l.Brightness = 2
		l.Parent = root
	end,
	["Cosmic Cookie"] = function(root)
		local s = Instance.new("Sparkles")
		s.SparkleColor = rgb(190, 130, 255)
		s.Parent = root
	end,
}

-- ===== body: blocky studded cubes from the JSON, same-colour blocks merged into rectangles =====
local function buildBody(data)
	local fix = BODY_FIX[data.name] or {}
	local zs = Z_SHIFT[data.name]
	local colours = {}
	for key, c in pairs(data.colors) do
		colours[key] = rgb(c[1], c[2], c[3])
	end
	local grid = {}
	local minX, minY, minZ, maxX, maxY, maxZ = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	for _, b in ipairs(data.blocks) do
		local k = b[4]
		if fix[k] ~= nil then
			k = fix[k]
		end
		if k then
			local x, y, z = b[1], b[2], zs and zs(b[3]) or b[3]
			grid[x .. "," .. y .. "," .. z] = k
			minX, minY, minZ = math.min(minX, x), math.min(minY, y), math.min(minZ, z)
			maxX, maxY, maxZ = math.max(maxX, x), math.max(maxY, y), math.max(maxZ, z)
		end
	end
	local cx, cy = (minX + maxX) / 2, (minY + maxY) / 2
	local used = {}
	local function free(x, y, z, k)
		local id = x .. "," .. y .. "," .. z
		return grid[id] == k and not used[id]
	end
	for z = minZ, maxZ do
		for y = minY, maxY do
			for x = minX, maxX do
				local k = grid[x .. "," .. y .. "," .. z]
				if k and not used[x .. "," .. y .. "," .. z] then
					local x2 = x
					while free(x2 + 1, y, z, k) do
						x2 += 1
					end
					local y2 = y
					while true do
						local ok = true
						for i = x, x2 do
							if not free(i, y2 + 1, z, k) then
								ok = false
								break
							end
						end
						if not ok then
							break
						end
						y2 += 1
					end
					for i = x, x2 do
						for j = y, y2 do
							used[i .. "," .. j .. "," .. z] = true
						end
					end
					local p = Instance.new("Part")
					p.Name = k
					p.Size = Vector3.new(x2 - x + 1, 1, y2 - y + 1)
					-- Blender (x, y, z) -> Roblox (x, z, y); centred on X/Z, bottom at 0
					p.CFrame = CFrame.new((x + x2) / 2 - cx, (z - minZ) + 0.5, (y + y2) / 2 - cy)
					finish(p, colours[k], "std")
				end
			end
		end
	end
end

local folder = ReplicatedStorage:FindFirstChild("FoodModels") or Instance.new("Folder")
folder.Name = "FoodModels"
folder.Parent = ReplicatedStorage
local out = {}
for _, data in ipairs(HttpService:JSONDecode(JSON_TEXT)) do
	local name = data.name
	if ONLY == nil or table.find(ONLY, name) then
		local old = folder:FindFirstChild(name)
		if old then
			old:Destroy()
		end
		model = Instance.new("Model")
		model.Name = name
		local root = Instance.new("Part")
		root.Name = "Root"
		root.Size = Vector3.new(1, 1, 1)
		root.Transparency = 1
		root.Anchored = true
		root.CanCollide = false
		root.CanTouch = false
		root.CanQuery = false
		root.CFrame = CFrame.new(0, 0.5, 0)
		root.Parent = model
		model.PrimaryPart = root
		buildBody(data)
		if D[name] then
			D[name]()
		end
		local count = 0
		for _, p in ipairs(model:GetChildren()) do
			if p:IsA("BasePart") and p ~= root then
				local w = Instance.new("WeldConstraint")
				w.Part0 = root
				w.Part1 = p
				w.Parent = p
				count += 1
			end
		end
		if name == "Rainbow Cake" then
			model:PivotTo(CFrame.Angles(0, -math.pi / 2, 0)) -- white back to the back, rainbow sides + tip to the front
		end
		model:ScaleTo(SCALE)
		if EFFECTS[name] then
			EFFECTS[name](root)
		end
		model.Parent = folder
		local _, size = model:GetBoundingBox()
		table.insert(out, string.format("%s: %d parts, %.2f x %.2f x %.2f", name, count, size.X, size.Y, size.Z))
		task.wait()
	end
end
return table.concat(out, "\n")
