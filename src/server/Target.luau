local Players = game:GetService("Players")
local Tags = game:GetService("CollectionService")
local Policy = require(script.Parent.Policy)
return function(p, m, key)
	if
		typeof(m) ~= "Instance"
		or not m:IsA("Model")
		or not m:IsDescendantOf(workspace)
		or m == p.Character
	then
		return nil
	end
	local other = Players:GetPlayerFromCharacter(m)
	if other then
		if not Policy.hostile(p, other) then
			return nil
		end
	elseif not Tags:HasTag(m, "EmlongDummy") then
		return nil
	end
	local h = m:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then
		return nil
	end
	if key ~= "Head" and key ~= "UpperTorso" and key ~= "AimPoint" then
		key = "HumanoidRootPart"
	end
	local part = m:FindFirstChild(key, true)
	if not part and key == "UpperTorso" then
		part = m:FindFirstChild("Torso")
	end
	if part and part:IsA("Attachment") then
		return part.WorldPosition
	end
	if part and part:IsA("BasePart") then
		return part.Position
	end
	return nil
end
