-- Script 4 (client): dinos wander around inside their pens
-- Throw Food For Dinosaurs
-- Put this file in: src/client/PenClient.client.lua
--
-- The server puts each pen dino (a part with the "PenDino" attribute) somewhere in its pen.
-- This script makes them walk to random spots, stop for a bit, look around and walk again.
-- It runs on each player's own screen, so it costs the server nothing.

local RunService = game:GetService("RunService")

local pens = workspace:WaitForChild("Pens")

-- ===== Feel settings =====
local SPEED_MIN, SPEED_MAX = 3, 6 -- studs per second
local PAUSE_MIN, PAUSE_MAX = 1, 3.5 -- seconds standing still between walks
local TURN_SPEED = 6 -- how fast they turn to face where they walk
local HOP = 0.45 -- little bounce while walking
local ANIMATE_WITHIN = 350 -- only animate pens near the camera

local dinos = {} -- part -> state

local function floorOf(part)
	local pen = part.Parent
	return pen and pen:FindFirstChild("Floor")
end

local function pickTarget(state)
	local floor = floorOf(state.part)
	if not floor then
		return state.pos
	end
	local size = state.part.Size
	local margin = math.max(size.X, size.Z) / 2 + 2
	local hx, hz = floor.Size.X / 2 - margin, floor.Size.Z / 2 - margin
	return Vector3.new(
		floor.Position.X + (math.random() * 2 - 1) * hx,
		state.baseY,
		floor.Position.Z + (math.random() * 2 - 1) * hz
	)
end

local function add(part)
	if not part:IsA("BasePart") or not part:GetAttribute("PenDino") or dinos[part] then
		return
	end
	local _, yaw = part.CFrame:ToOrientation()
	dinos[part] = {
		part = part,
		pos = part.Position,
		baseY = part.Position.Y,
		yaw = yaw,
		speed = SPEED_MIN + math.random() * (SPEED_MAX - SPEED_MIN),
		waitUntil = os.clock() + math.random() * PAUSE_MAX, -- start at different times
		target = nil,
		phase = math.random() * 10,
	}
end

for _, d in ipairs(pens:GetDescendants()) do
	add(d)
end
pens.DescendantAdded:Connect(function(d)
	-- the attribute is set before the part is parented, but wait a frame to be safe
	task.defer(add, d)
end)
pens.DescendantRemoving:Connect(function(d)
	dinos[d] = nil
end)

local function angleLerp(a, b, t)
	local diff = (b - a + math.pi) % (2 * math.pi) - math.pi
	return a + diff * t
end

RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	local camPos = cam and cam.CFrame.Position or Vector3.zero
	local now = os.clock()
	for part, st in pairs(dinos) do
		if not part.Parent then
			dinos[part] = nil
		elseif (st.pos - camPos).Magnitude < ANIMATE_WITHIN then
			local bob = 0
			if now < st.waitUntil then
				-- standing still: gentle breathing bob
				bob = math.abs(math.sin(now * 2 + st.phase)) * 0.15
			else
				if not st.target then
					st.target = pickTarget(st)
					st.speed = SPEED_MIN + math.random() * (SPEED_MAX - SPEED_MIN)
				end
				local to = st.target - st.pos
				to = Vector3.new(to.X, 0, to.Z)
				local dist = to.Magnitude
				if dist < 0.3 then
					st.target = nil
					st.waitUntil = now + PAUSE_MIN + math.random() * (PAUSE_MAX - PAUSE_MIN)
				else
					local step = math.min(st.speed * dt, dist)
					st.pos += to.Unit * step
					-- face where it's walking (the face decal is on the front, -Z)
					local wantYaw = math.atan2(-to.X, -to.Z)
					st.yaw = angleLerp(st.yaw, wantYaw, math.min(dt * TURN_SPEED, 1))
					bob = math.abs(math.sin(now * 9 + st.phase)) * HOP
				end
			end
			part.CFrame = CFrame.new(st.pos.X, st.baseY + bob, st.pos.Z) * CFrame.Angles(0, st.yaw, 0)
		end
	end
end)
