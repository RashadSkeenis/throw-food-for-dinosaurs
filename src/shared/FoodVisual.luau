-- Food models helper (Nov 27): copies the real food models from ReplicatedStorage.FoodModels
-- (built by assets/models/food_parts.luau) for the thrown food, the food in your hand and the shop.
-- If a model is missing, callers fall back to the old coloured block from Animals.FoodLooks.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FoodVisual = {}

-- a fresh copy of the food's model, or nil if there is none
function FoodVisual.Clone(name)
	local folder = ReplicatedStorage:FindFirstChild("FoodModels") or ReplicatedStorage:WaitForChild("FoodModels", 5)
	local template = folder and folder:FindFirstChild(name)
	if not (template and template:IsA("Model") and template.PrimaryPart) then
		return nil
	end
	return template:Clone()
end

-- make every part follow whatever the model is welded to (unanchored, weightless, no collisions)
function FoodVisual.MakeLoose(model)
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Anchored = false
			p.Massless = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
		end
	end
end

-- move the model so the middle of its bounding box sits at cf; returns the box size
function FoodVisual.Place(model, cf)
	local boxCF, size = model:GetBoundingBox()
	local offset = boxCF:Inverse() * model:GetPivot()
	model:PivotTo(cf * offset)
	return size
end

-- size of the model's bounding box
function FoodVisual.Size(model)
	local _, size = model:GetBoundingBox()
	return size
end

-- stick the model to a part (the model must be loose first)
function FoodVisual.WeldTo(model, part)
	local w = Instance.new("WeldConstraint")
	w.Part0 = part
	w.Part1 = model.PrimaryPart
	w.Parent = model.PrimaryPart
	return w
end

return FoodVisual
