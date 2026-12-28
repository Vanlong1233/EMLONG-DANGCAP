local Players = game:GetService("Players")
local Tags = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Rule = require(game.ReplicatedStorage.Emlong.Rules)
local Policy = require(script.Parent.Policy)
return function(player, origin, dir, skill, params)
	local bullet = Instance.new("Part")
	bullet.Name = skill.name
	bullet.Shape = Enum.PartType.Ball
	bullet.Size = Vector3.one * skill.radius * 2
	bullet.Color = Color3.fromHex(skill.color)
	bullet.Material = Enum.Material.Neon
	bullet.CanQuery = false
	bullet.CanTouch = false
	bullet.CanCollide = false
	bullet.Anchored = true
	bullet.Position = origin
	bullet.Parent = workspace
	Debris:AddItem(bullet, skill.lifetime + 0.1)
	local age, dist = 0, 0
	local conn
	conn = Run.Heartbeat:Connect(function(dt)
		local step = Rule.advance(skill, age, dist, dt)
		if step <= 0 or not bullet.Parent or not player.Parent or not Policy.allowed(player) then
			conn:Disconnect()
			bullet:Destroy()
			return
		end
		local hit = workspace:Spherecast(bullet.Position, skill.radius, dir * step, params)
		if hit then
			conn:Disconnect()
			bullet:Destroy()
			local model = hit.Instance:FindFirstAncestorOfClass("Model")
			local h = model and model:FindFirstChildOfClass("Humanoid")
			local victim = model and Players:GetPlayerFromCharacter(model)
			if
				h
				and h.Health > 0
				and (
					(victim and Policy.hostile(player, victim))
					or (not victim and Tags:HasTag(model, "EmlongDummy"))
				)
			then
				h:TakeDamage(skill.damage)
			end
			return
		end
		age += dt
		dist += step
		bullet.Position = origin + dir * dist
	end)
end
