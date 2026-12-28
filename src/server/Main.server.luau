local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local shared = game.ReplicatedStorage:WaitForChild("Emlong")
local S = require(shared.Schema)
local Rules = require(shared.Rules)
local Policy = require(script.Parent.Policy)
local resolveTarget = require(script.Parent.Target)
local shoot = require(script.Parent.Projectile)
local store
if game.GameId ~= 0 and (not Run:IsStudio() or workspace:GetAttribute("EmlongTestStore")) then
	store = game:GetService("DataStoreService")
		:GetDataStore(if Run:IsStudio() then "EmlongStudio3" else "Emlong3")
end
if shared:FindFirstChild("Channel") then
	warn("[Emlong] Duplicate server")
	return
end
local bus = Instance.new("RemoteEvent")
bus.Name = "Channel"
local state = {}
local function add(p)
	if state[p] then
		return
	end
	local s = { bucket = {}, ready = {}, globalReady = 0, energy = 100, last = os.clock(), saved = -10 }
	state[p] = s
	if
		p:GetAttribute("EmlongAllowed") == nil
		and (Run:IsStudio() or (game.CreatorType == Enum.CreatorType.User and game.CreatorId == p.UserId))
	then
		p:SetAttribute("EmlongAllowed", true)
	end
	local data
	if store then
		local ok, result = pcall(function()
			return store:GetAsync("u" .. p.UserId)
		end)
		if ok then
			data = result
		else
			s.readFailed = true
			warn("[Emlong] Load failed", result)
		end
	end
	if data ~= nil then
		s.config = S.clean(data)
		if not s.config then
			s.readFailed = true
		end
	end
	s.loaded = true
end
Players.PlayerAdded:Connect(add)
Players.PlayerRemoving:Connect(function(p)
	state[p] = nil
end)
for _, p in Players:GetPlayers() do
	task.spawn(add, p)
end
local function reply(p, kind, ...)
	if p.Parent == Players then
		bus:FireClient(p, kind, ...)
	end
end
local function save(p, s)
	if not store or not s.dirty or s.writing or s.readFailed then
		return
	end
	s.writing = true
	local d = s.config
	local ok, err = pcall(function()
		store:UpdateAsync("u" .. p.UserId, function(old)
			if old ~= nil and not S.clean(old) then
				error("Unsupported saved schema")
			end
			return d
		end)
	end)
	s.writing = false
	if ok and s.config == d then
		s.dirty = false
	end
	if not ok then
		warn("[Emlong] Save failed", err)
	end
	reply(p, "Notice", if ok then "Đã lưu thiết kế" else "Lỗi lưu, hãy thử lại")
end
bus.OnServerEvent:Connect(function(p, cmd, a, b, point)
	local s = state[p]
	if not s or not Rules.rate(s.bucket, os.clock()) then
		return
	end
	if not Policy.allowed(p) then
		reply(p, "Denied")
		return
	end
	if not s.loaded then
		reply(p, "Notice", "Đang tải hồ sơ")
		return
	end
	if cmd == "Load" then
		reply(
			p,
			"Config",
			s.config or false,
			Policy.debug(p),
			if s.readFailed
				then "Lỗi đọc • chỉ phiên này"
				elseif store then "DataStore"
				else "Chỉ phiên này"
		)
	elseif cmd == "Save" then
		if os.clock() - s.saved < 2 or s.writing then
			reply(p, "Notice", "Hãy lưu lại sau vài giây")
			return
		end
		local c = S.clean(a)
		if not c then
			reply(p, "Notice", "Cấu hình không hợp lệ")
			return
		end
		s.config = c
		s.dirty = true
		s.saved = os.clock()
		if not store or s.readFailed then
			reply(p, "Notice", "Đã áp dụng cho phiên hiện tại")
		else
			save(p, s)
		end
	elseif cmd == "Cast" then
		if shared:GetAttribute("ExternalControls") then
			return
		end
		local char = p.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local h = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not h or type(a) ~= "string" or not Rules.canAim(Rules.skills[a]) then
			reply(p, "Notice", "Yêu cầu không hợp lệ")
			return
		end
		local now = os.clock()
		s.energy = math.min(100, s.energy + (now - s.last) * 7)
		s.last = now
		local skill = Rules.skills[a]
		local origin = root.Position + Vector3.new(0, 0.6, 0)
		local aim = resolveTarget(p, b, point)
		if not aim then
			reply(p, "Notice", "Mục tiêu không hợp lệ hoặc PvP đang tắt")
			return
		end
		local delta = aim - origin
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local valid = delta.Magnitude > 0 and delta.Magnitude <= skill.range
		local hit = valid and workspace:Raycast(origin, delta, params)
		local clear = valid
			and (not hit or hit.Instance:IsDescendantOf(b))
			and not workspace:Raycast(root.Position, origin - root.Position, params)
		local ok, msg = Rules.check({
			id = a,
			allowed = not Policy.debug(p),
			alive = h.Health > 0,
			ready = math.max(s.ready[a] or 0, s.globalReady),
			energy = s.energy,
			length = delta.Unit.Magnitude,
			distance = delta.Magnitude,
			clear = clear,
		}, now)
		if not ok then
			reply(p, "Notice", msg)
			return
		end
		s.energy -= skill.cost
		s.ready[a] = now + skill.cooldown
		s.globalReady = now + 0.12
		shoot(p, origin, delta.Unit, skill, params)
		reply(p, "Cast", s.energy, skill.cooldown, a)
	end
end)
shared:SetAttribute("PvP", Policy.pvp)
bus.Parent = shared
game:BindToClose(function()
	local untilTime = os.clock() + 8
	for p, s in state do
		if s.dirty and not s.writing then
			task.spawn(save, p, s)
		end
	end
	repeat
		local busy = false
		for _, s in state do
			if s.writing then
				busy = true
			end
		end
		if not busy then
			break
		end
		task.wait(0.1)
	until os.clock() > untilTime
end)
