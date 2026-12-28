local Players = game:GetService("Players")
local Tags = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local player = Players.LocalPlayer
local shared = game.ReplicatedStorage.Emlong
local S = require(shared.Schema)
local Rules = require(shared.Rules)
local Choice = require(shared.Selection)
local function new(parent, class, props)
	local x = Instance.new(class)
	for k, v in props do
		x[k] = v
	end
	x.Parent = parent
	return x
end
local U = UDim2.fromOffset
local function rect(p)
	return new(p, "Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false })
end
local function border(p)
	return new(p, "UIStroke", { Thickness = 2 })
end
local function line(f, a, b, color, w, alpha)
	local d = b - a
	f.Visible = d.Magnitude > 1
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = U((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	f.Size = U(d.Magnitude, w)
	f.Rotation = math.deg(math.atan2(d.Y, d.X))
	f.BackgroundColor3 = color
	f.BackgroundTransparency = alpha
end
local function label(p)
	return new(p, "TextLabel", {
		Visible = false,
		Size = U(210, 23),
		BackgroundColor3 = Color3.fromRGB(8, 15, 33),
		BackgroundTransparency = 0.18,
		AnchorPoint = Vector2.new(0.5, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
end
local function bounds(camera, model)
	local cf, size = model:GetBoundingBox()
	local lo, hi = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			for z = -1, 1, 2 do
				local v = camera:WorldToViewportPoint(cf * (size * Vector3.new(x, y, z) * 0.5))
				if v.Z <= 0 then
					return nil
				end
				local pt = Vector2.new(v.X, v.Y)
				lo = lo:Min(pt)
				hi = hi:Max(pt)
			end
		end
	end
	return lo, hi
end
local function point(m, key)
	local part = m:FindFirstChild(key, true)
	if not part and key == "UpperTorso" then
		part = m:FindFirstChild("Torso")
	end
	if part and part:IsA("Attachment") then
		return part, part.WorldPosition
	end
	if part and part:IsA("BasePart") then
		return part, part.Position
	end
	return nil, nil
end
return function(parent, scope, get, debugMode)
	local group = new(parent, "Frame", {
		Name = "Visuals",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = 0,
	})
	local ring = rect(group)
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	new(ring, "UICorner", { CornerRadius = UDim.new(1, 0) })
	local rim = border(ring)
	local path = rect(group)
	local guide = rect(group)
	local mark = label(group)
	local center = rect(group)
	local map = {}
	local state = { count = 0, visuals = 0, reason = "Đang chờ", fps = 0 }
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local function renderSet(m)
		if map[m] then
			return map[m]
		end
		local box = rect(group)
		local t = {
			box = box,
			edge = border(box),
			label = label(group),
			line = rect(group),
			hl = new(
				group,
				"Highlight",
				{ Adornee = m, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false }
			),
		}
		map[m] = t
		return t
	end
	local last, elapsed, frames = 0, 0, 0
	function state.clear()
		state.target = nil
		last = 0
		state.suppress = true
	end
	local function update(dt, skill)
		elapsed += dt
		frames += 1
		if elapsed >= 0.5 then
			state.fps = math.round(frames / elapsed)
			frames = 0
			elapsed = 0
		end
		local c = get()
		if skill then
			c = table.clone(c)
			c.distance = math.min(c.distance, skill.range)
			c.alive = true
			c.visible = true
			c.team = true
		end
		local cam = workspace.CurrentCamera
		local me = player.Character
		local root = me and me:FindFirstChild("HumanoidRootPart")
		local hum = me and me:FindFirstChildOfClass("Humanoid")
		local live = cam
			and root
			and hum
			and hum.Health > 0
			and player:GetAttribute("EmlongAllowed") == true
		local screen = if cam then cam.ViewportSize else Vector2.zero
		local mid = screen / 2
		local radius = S.radius(c, screen.Y)
		ring.Visible = live == true and c.showFov
		if ring.Visible then
			ring.Position = U(mid.X, mid.Y)
			ring.Size = U(radius * 2, radius * 2)
			rim.Color = Color3.fromHex(c.fovColor)
			rim.Thickness = c.thickness
			rim.Transparency = c.alpha / 100
			ring.BackgroundColor3 = rim.Color
			ring.BackgroundTransparency = if c.filled then 0.9 else 1
		end
		if not skill and os.clock() - last < 0.05 and live then
			return
		end
		last = os.clock()
		local list = {}
		if live then
			params.FilterDescendantsInstances = { me }
			local function consider(m, p, id)
				if not m or m == me or not m:IsDescendantOf(workspace) or #list >= 64 then
					return
				end
				local part, pos = point(m, c.point)
				local h = m:FindFirstChildOfClass("Humanoid")
				if not part or not h then
					return
				end
				local d = (pos - root.Position).Magnitude
				if d > c.distance then
					return
				end
				local v, on = cam:WorldToViewportPoint(pos)
				if not on or v.Z <= 0 then
					return
				end
				local pt = Vector2.new(v.X, v.Y)
				local hit = workspace:Raycast(cam.CFrame.Position, pos - cam.CFrame.Position, params)
				local visible = not hit or hit.Instance:IsDescendantOf(m)
				local ally = p
					and player.Team ~= nil
					and p.Team == player.Team
					and not p.Neutral
					and not player.Neutral
				local spectator = debugMode and player:GetAttribute("EmlongSpectator") == true
				if not visible and not spectator then
					return
				end
				table.insert(list, {
					character = m,
					player = p,
					id = id,
					world = d,
					pixels = (pt - mid).Magnitude,
					point = part,
					pos = pos,
					pt = pt,
					allowed = not p or spectator or (shared:GetAttribute("PvP") == true and not ally),
					onScreen = true,
					alive = h.Health > 0,
					ally = ally,
					visible = visible,
					name = if p then p.DisplayName .. " @" .. p.Name else m.Name,
				})
			end
			for _, p in Players:GetPlayers() do
				if p ~= player then
					consider(p.Character, p, tostring(p.UserId))
				end
			end
			for _, m in Tags:GetTagged("EmlongDummy") do
				if m:IsA("Model") then
					consider(m, nil, m.Name)
				end
			end
		end
		local old = state.target
		local target, count, reason = Choice.choose(list, old and old.character, c, radius)
		if state.suppress then
			target = nil
			reason = "Đã bỏ chọn"
			state.suppress = false
		end
		state.target = target
		state.count = count
		state.reason = reason
		state.visuals = 0
		local seen = {}
		for _, v in list do
			local selected = v == target
			local enabled = c.esp
				and (not c.only or selected)
				and (not c.alive or v.alive)
				and (not c.team or not v.ally)
				and (v.visible or not c.visible)
			if not enabled and not (selected and c.focus and c.guide) then
				continue
			end
			local m = v.character
			seen[m] = true
			local t = renderSet(m)
			state.visuals += 1
			local color = if selected
				then Color3.fromHex(c.lineColor)
				elseif v.player and v.player.Team then v.player.TeamColor.Color
				else Color3.fromHex(c.primary)
			t.hl.Enabled = (enabled and c.highlight) or (selected and c.focus and c.guide)
			t.hl.FillTransparency = c.fill / 100
			t.hl.OutlineTransparency = c.outline / 100
			t.hl.FillColor = color
			t.hl.OutlineColor = color
			t.box.Visible = false
			t.label.Visible = false
			t.line.Visible = false
			if enabled and (c.box or c.names) then
				local lo, hi = bounds(cam, m)
				if lo and hi then
					if c.box then
						t.box.Position = U(lo.X, lo.Y)
						t.box.Size = U(hi.X - lo.X, hi.Y - lo.Y)
						t.edge.Color = color
						t.box.Visible = true
					end
					if c.names then
						local str = string.format(
							"%s • %d st • %s",
							v.name,
							math.round(v.world),
							if v.alive
								then (if v.player and v.player.Team then v.player.Team.Name else "Sống")
								else "Đã hạ"
						)
						if t.label.Text ~= str then
							t.label.Text = str
						end
						t.label.TextColor3 = color
						t.label.Position = U((lo.X + hi.X) / 2, math.max(24, lo.Y - 4))
						t.label.Visible = true
					end
				end
			end
			if
				enabled
				and c.anchorLine
				and debugMode
				and player:GetAttribute("EmlongSpectator") == true
			then
				line(
					t.line,
					Vector2.new(mid.X, if c.anchor == "Đáy" then screen.Y else 0),
					v.pt,
					color,
					1,
					0.4
				)
			end
		end
		for m, t in map do
			if not seen[m] then
				t.hl:Destroy()
				t.label:Destroy()
				t.box:Destroy()
				t.line:Destroy()
				map[m] = nil
			end
		end
		path.Visible = false
		guide.Visible = false
		mark.Visible = false
		center.Visible = false
		if c.guide and live then
			center.Visible = true
			center.Size = U(6, 6)
			center.Position = U(mid.X - 3, mid.Y - 3)
			center.BackgroundTransparency = 0
			center.BackgroundColor3 = Color3.new(1, 1, 1)
			if target then
				local col = if not target.visible
					then Color3.fromHex("FF8577")
					else Color3.fromHex(c.lineColor)
				if c.line then
					line(path, mid, target.pt, col, c.lineWidth, c.lineAlpha / 100)
				end
				local overlay = map[target.character]
				mark.Visible = (c.targetName or c.distLabel) and not (overlay and overlay.label.Visible)
				mark.TextColor3 = col
				mark.Position = U(target.pt.X, target.pt.Y + 33)
				mark.Text = "◇ "
					.. (if c.targetName then target.name else "")
					.. (if c.distLabel then " " .. math.round(target.world) .. " st" else "")
				local origin = root.Position + Vector3.new(0, 0.6, 0)
				local d = target.pos - origin
				if c.trajectory and d.Magnitude > 0.01 then
					local a = cam:WorldToViewportPoint(origin)
					local b =
						cam:WorldToViewportPoint(origin + d.Unit * math.min(c.previewLength, d.Magnitude))
					if a.Z > 0 and b.Z > 0 then
						line(guide, Vector2.new(a.X, a.Y), Vector2.new(b.X, b.Y), col, 2, 0.35)
					end
				end
			end
		end
	end
	function state.forSkill(skill)
		if not Rules.canAim(skill) then
			return nil
		end
		update(0, skill)
		return Rules.findTarget(skill, state.target)
	end
	scope:give(Run.RenderStepped:Connect(update))
	scope:give(function()
		table.clear(map)
		group:Destroy()
	end)
	return state
end
