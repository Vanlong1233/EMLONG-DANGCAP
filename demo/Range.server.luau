local tags = game:GetService("CollectionService")
local world = Instance.new("Folder")
world.Name = "EmlongRange"
world.Parent = workspace
local function part(parent, name, size, p, color, neon)
	local b = Instance.new("Part")
	b.Name = name
	b.Anchored = true
	b.Size = size
	b.Position = p
	b.Color = Color3.fromHex(color)
	b.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	b.Parent = parent
	return b
end
local V = Vector3.new
part(world, "Sân tập", V(160, 2, 200), V(0, -1, -60), "19283F")
for i = -6, 6 do
	part(world, "Kẻ sân", V(0.07, 0.03, 184), V(i * 12, 0.01, -60), "375776")
	part(world, "Kẻ sân", V(150, 0.03, 0.07), V(0, 0.01, i * 12 - 60), "375776")
end
for _, side in ipairs({ -1, 1 }) do
	for i = 0, 9 do
		part(world, "Cột", V(3, 14, 4), V(side * 41, 7, -i * 14), "263552")
		part(
			world,
			"Đèn",
			V(0.3, 11, 2),
			V(side * 39.4, 7, -i * 14),
			if side == 1 then "AD78FF" else "38CBFF",
			true
		)
	end
end
part(world, "Vật chắn", V(10, 8, 3), V(20, 4, -32), "40517A")
local function dummy(i, x, z)
	local m = Instance.new("Model")
	m.Name = "Bia " .. i
	local center = V(x, 3, z)
	local root = part(m, "HumanoidRootPart", V(3, 4, 2), center, "324A77")
	m.PrimaryPart = root
	local head = part(m, "Head", V(2, 2, 2), center + V(0, 3, 0), "C8E9FF")
	local marker = Instance.new("Attachment")
	marker.Name = "AimPoint"
	marker.Parent = head
	part(m, "Lõi", V(1, 1, 0.15), center + V(0, 0, 1), "00D9FF", true)
	for _, k in ipairs({ -1, 1 }) do
		part(m, "Cánh", V(0.5, 3, 1), center + V(2 * k, 0, 0), "AA89FF", true)
	end
	local h = Instance.new("Humanoid")
	h.RequiresNeck = false
	h.BreakJointsOnDeath = false
	h.Parent = m
	m.Parent = world
	tags:AddTag(m, "EmlongDummy")
	h.Died:Once(function()
		m:Destroy()
		task.delay(3, dummy, i, x, z)
	end)
end
for i, p in ipairs({ { 0, -26 }, { -12, -40 }, { 20, -55 }, { -7, -78 }, { 7, -100 } }) do
	dummy(i, p[1], p[2])
end
local function grant(p)
	p:SetAttribute("EmlongAllowed", true)
end
game.Players.PlayerAdded:Connect(grant)
for _, p in game.Players:GetPlayers() do
	grant(p)
end
