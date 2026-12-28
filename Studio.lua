-- EMLONG 3.1 | Studio Edit only | generated from EMLONG.rbxm
local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Stop Play first. Use Studio Edit.")
local targets={
 Emlong=game:GetService("ReplicatedStorage"),
 EmlongServer=game:GetService("ServerScriptService"),
 EmlongClient=game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts",5)
}
assert(targets.EmlongClient,"Missing StarterPlayerScripts")
local folders={}
for name,parent in targets do

 local folder=Instance.new("Folder")
 folder.Name=name
 folders[name]=folder
end
local function add(group,class,name,source)
 local obj=Instance.new(class)
 obj.Name=name
 if class~="ModuleScript" then
  source='if not game:GetService("RunService"):IsStudio() then return end\n'..source
 end
 obj.Source=source
 obj.Parent=folders[group]
end
add("Emlong","ModuleScript","Rules",[====[
local R = {}
R.order = { "Z", "X", "C", "V", "F", "M1" }
local function shot(name, damage, cost, cooldown, speed, range, radius, color)
	return {
		name = name,
		damage = damage,
		cost = cost,
		cooldown = cooldown,
		speed = speed,
		range = range,
		radius = radius,
		color = color,
		lifetime = range / speed + 0.1,
		mode = "Straight",
	}
end
R.skills = {
	Z = shot("Xung lam", 20, 12, 1.2, 125, 180, 0.5, "43DFFF"),
	X = shot("Tia tím", 15, 9, 0.8, 235, 200, 0.32, "BC84FF"),
	C = shot("Cầu băng", 28, 18, 2.4, 90, 140, 1.15, "A8EFFF"),
	V = shot("Sao băng", 40, 26, 4, 110, 165, 1.4, "FF9A51"),
	F = shot("Chớp bạc", 18, 10, 1.5, 285, 240, 0.42, "FFFFFF"),
	M1 = shot("Đánh thường", 10, 0, 0.42, 150, 22, 0.65, "73FFC4"),
}
function R.canAim(skill)
	return type(skill) == "table"
		and type(skill.damage) == "number"
		and skill.damage > 0
		and skill.damage < math.huge
		and skill.mode == "Straight"
end
function R.findTarget(skill, target)
	if
		not R.canAim(skill)
		or not target
		or not target.alive
		or not target.visible
		or not target.allowed
		or target.ally
		or target.world > skill.range
	then
		return nil
	end
	return target.character, target.point
end
function R.check(s, now)
	local skill = R.skills[s.id]
	if not R.canAim(skill) then
		return false, "Kỹ năng không tồn tại"
	end
	if not s.allowed or not s.alive then
		return false, "Chưa thể sử dụng"
	end
	if s.ready > now then
		return false, "Đang hồi chiêu"
	end
	if s.energy < skill.cost then
		return false, "Thiếu năng lượng"
	end
	if not (s.length >= 0.999 and s.length <= 1.001) then
		return false, "Hướng không hợp lệ"
	end
	if not (s.distance > 0 and s.distance <= skill.range) or not s.clear then
		return false, "Ngoài tầm hoặc bị che"
	end
	return true
end
function R.advance(skill, age, distance, dt)
	return math.max(
		0,
		math.min(dt * skill.speed, (skill.lifetime - age) * skill.speed, skill.range - distance)
	)
end
function R.rate(bucket, t)
	if not bucket.start or t - bucket.start >= 1 then
		bucket.start = t
		bucket.count = 0
	end
	bucket.count += 1
	return bucket.count <= 8
end
return R
]====])
add("Emlong","ModuleScript","Schema",[====[
local S = {}
S.options = {
	style = {
		"Cyberpunk Glass",
		"Modern Glass",
		"Minimal Dark",
		"Futuristic Dashboard",
		"Premium Gaming",
		"Clean Compact",
	},
	bg = { "Gradient", "Tối", "Quầng sáng", "Ảnh", "Không ảnh" },
	motion = { "Smooth", "Fast", "Minimal", "Disabled" },
	point = { "HumanoidRootPart", "UpperTorso", "Head", "AimPoint" },
	mode = { "Gần tâm", "Gần nhất 3D" },
	anchor = { "Đáy", "Đỉnh" },
	font = { "Gotham", "Roboto", "Code" },
}
S.defaults = {
	version = 3,
	title = "EMLONG DANGCAP HIHI",
	primary = "429DFF",
	secondary = "AB77FF",
	style = "Cyberpunk Glass",
	bg = "Gradient",
	image = "",
	motion = "Smooth",
	tab = 1,
	scale = 100,
	opacity = 6,
	corner = 12,
	glow = true,
	gradient = true,
	font = "Gotham",
	textSize = 15,
	width = 740,
	height = 482,
	border = 1,
	showFov = true,
	filterFov = true,
	radius = 150,
	thickness = 2,
	alpha = 20,
	filled = false,
	dynamic = false,
	fovColor = "60DDFF",
	mode = "Gần tâm",
	point = "HumanoidRootPart",
	distance = 180,
	team = true,
	alive = true,
	visible = true,
	lock = false,
	tolerance = 0,
	esp = false,
	highlight = true,
	names = true,
	box = true,
	only = false,
	anchorLine = false,
	anchor = "Đáy",
	fill = 78,
	outline = 10,
	guide = true,
	line = true,
	trajectory = false,
	targetName = true,
	distLabel = true,
	focus = true,
	lineWidth = 2,
	lineAlpha = 15,
	lineColor = "FFD17B",
	previewLength = 90,
}
S.ranges = {
	tab = { 1, 7 },
	scale = { 75, 125 },
	opacity = { 0, 35 },
	corner = { 0, 24 },
	textSize = { 13, 19 },
	width = { 600, 960 },
	height = { 400, 650 },
	border = { 1, 4 },
	radius = { 30, 500 },
	thickness = { 1, 6 },
	alpha = { 0, 90 },
	distance = { 10, 300 },
	tolerance = { 0, 30 },
	fill = { 0, 100 },
	outline = { 0, 100 },
	lineWidth = { 1, 6 },
	lineAlpha = { 0, 90 },
	previewLength = { 10, 180 },
}
function S.clean(raw)
	if type(raw) ~= "table" then
		return nil, "Dữ liệu không hợp lệ"
	end
	if raw.version ~= 3 and raw.version ~= 2 then
		return nil, "Phiên bản không hỗ trợ"
	end
	if raw.version == 2 then
		raw = table.clone(raw)
		raw.title = raw.menuName or raw.title
		raw.version = 3
	end
	local c = table.clone(S.defaults)
	for k, d in pairs(c) do
		local v = raw[k]
		if type(v) ~= type(d) then
			continue
		end
		if S.ranges[k] then
			local r = S.ranges[k]
			if v == v and math.abs(v) < math.huge then
				c[k] = math.clamp(math.round(v), r[1], r[2])
			end
		elseif S.options[k] then
			if table.find(S.options[k], v) then
				c[k] = v
			end
		elseif k == "title" then
			v = v:match("^%s*(.-)%s*$")
			local n = utf8.len(v)
			if n and n >= 3 and n <= 32 and not v:find("%c") then
				c[k] = v
			end
		elseif k == "image" then
			if #v <= 18 and v:match("^%d*$") then
				c[k] = v
			end
		elseif type(d) == "string" then
			if #v == 6 and v:match("^%x+$") then
				c[k] = v:upper()
			end
		else
			c[k] = v
		end
	end
	return c
end
function S.radius(c, h)
	return if c.dynamic then c.radius * h / 720 else c.radius
end
return S
]====])
add("Emlong","ModuleScript","Scope",[====[
local Scope = {}
Scope.__index = Scope
function Scope.new()
	return setmetatable({ items = {}, status = "Ready" }, Scope)
end
function Scope:give(v)
	table.insert(self.items, v)
	return v
end
function Scope:start(fn)
	if self.status ~= "Ready" then
		return
	end
	self.status = "Active"
	fn(self)
end
function Scope:cleanup()
	if self.status == "Closed" then
		return
	end
	self.status = "Closing"
	for i = #self.items, 1, -1 do
		local v = self.items[i]
		local ok, err = pcall(function()
			if type(v) == "function" then
				v()
			elseif typeof(v) == "RBXScriptConnection" then
				v:Disconnect()
			else
				v:Destroy()
			end
		end)
		if not ok then
			warn("[Emlong/Scope] cleanup", err)
		end
	end
	table.clear(self.items)
	self.status = "Closed"
end
return Scope
]====])
add("Emlong","ModuleScript","Selection",[====[
local M = {}
function M.choose(list, old, c, r)
	local best, kept, count = nil, nil, 0
	for _, v in ipairs(list) do
		if
			not v.allowed
			or not v.onScreen
			or (c.alive and not v.alive)
			or (c.team and v.ally)
			or (c.visible and not v.visible)
			or v.world > c.distance
			or (c.filterFov and v.pixels > r)
		then
			continue
		end
		count += 1
		v.score = if c.mode == "Gần tâm" then v.pixels else v.world
		if not best or v.score < best.score or (v.score == best.score and v.id < best.id) then
			best = v
		end
		if old == v.character then
			kept = v
		end
	end
	if kept and (c.lock or kept.score <= best.score + c.tolerance) then
		return kept, count, if c.lock then "Khóa" else "Giữ ổn định"
	end
	return best, count, if best then c.mode else "Không có mục tiêu"
end
return M
]====])
add("EmlongClient","LocalScript","Main",[====[
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Emlong", 15)
if not shared then
	warn("[Emlong] Missing shared modules")
	return
end
local bus = shared:WaitForChild("Channel", 15)
if not bus then
	warn("[Emlong] Missing server")
	return
end
local Rules = require(shared.Rules)
local Schema = require(shared.Schema)
local Scope = require(shared.Scope)
local Visuals = require(script.Parent.Visuals)
local UI = require(script.Parent.UI)
local current = nil
local function close()
	local old = current
	current = nil
	if old then
		old:cleanup()
	end
end
local function open()
	if current or pg:FindFirstChild("EmlongDashboard") or player:GetAttribute("EmlongAllowed") ~= true then
		return
	end
	local scope = Scope.new()
	current = scope
	scope:start(function()
		local gui = scope:give(Instance.new("ScreenGui"))
		gui.Name = "EmlongDashboard"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 12
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.Parent = pg
		scope:give(gui.Destroying:Connect(function()
			if current == scope then
				close()
			end
		end))
		local ui, visual, session
		local nextCast, energy, at = {}, 100, os.clock()
		local latest = "Z"
		local last = -10
		local function notice(msg)
			if ui then
				ui.notice(msg)
			else
				warn("[Emlong] " .. msg)
			end
		end
		local function cast(id)
			local skill = Rules.skills[id]
			if
				not ui
				or ui.designing()
				or Input:GetFocusedTextBox()
				or not Rules.canAim(skill)
				or os.clock() - last < 0.12
			then
				return
			end
			if os.clock() < (nextCast[id] or 0) then
				notice(id .. " • Đang hồi chiêu")
				return
			end
			local model, part = visual.forSkill(skill)
			if not model or not part or not part:IsDescendantOf(model) then
				notice(id .. " • Không có mục tiêu trong " .. skill.range .. " stud")
				return
			end
			last = os.clock()
			bus:FireServer("Cast", id, model, part.Name)
		end
		local function load()
			bus:FireServer("Load")
			task.delay(10, function()
				if current == scope and not ui then
					warn("[Emlong] Profile timeout. Press M to retry.")
					close()
				end
			end)
		end
		scope:give(bus.OnClientEvent:Connect(function(kind, a, b, r)
			if kind == "Denied" then
				close()
				return
			end
			if kind == "Notice" then
				notice(a)
				return
			end
			if kind == "Cast" then
				energy = a
				at = os.clock()
				latest = r
				nextCast[r] = at + b
				if r ~= "M1" then
					notice(r .. " • " .. Rules.skills[r].name)
				end
				return
			end
			if kind ~= "Config" then
				return
			end
			if session then
				session:cleanup()
			end
			session = Scope.new()
			local c = Schema.clean(a) or table.clone(Schema.defaults)
			visual = Visuals(gui, session, function()
				return c
			end, b)
			ui = UI(gui, session, c, not a, visual, b, r, {
				close = close,
				cast = cast,
				load = load,
				save = function(data)
					bus:FireServer("Save", data)
				end,
				skill = function()
					return string.format(
						latest .. "  •  %d NL  •  %s",
						math.floor(math.min(100, energy + 7 * (os.clock() - at))),
						if (nextCast[latest] or 0) > os.clock()
							then string.format("%.1fs", nextCast[latest] - os.clock())
							else "Sẵn sàng"
					)
				end,
				connections = function()
					local n = 0
					for _, owner in { scope, session } do
						for _, obj in owner.items do
							if typeof(obj) == "RBXScriptConnection" then
								n += 1
							end
						end
					end
					return n
				end,
			})
			session:start(function() end)
			if not b and not shared:GetAttribute("ExternalControls") then
				local context = session:give(Instance.new("InputContext"))
				context.Name = "EmlongControls"
				context.Sink = false
				context.Enabled = true
				for i, id in Rules.order do
					if id ~= "M1" then
						local act = Instance.new("InputAction")
						act.Name = id
						act.Type = Enum.InputActionType.Bool
						act.Parent = context
						local bind = Instance.new("InputBinding")
						bind.KeyCode = Enum.KeyCode[id]
						bind.Parent = act
						session:give(act.Pressed:Connect(function()
							cast(id)
						end))
					end
					if Input.PreferredInput == Enum.PreferredInput.Touch then
						local key = session:give(Instance.new("TextButton"))
						key.Name = id
						key.Text = id
						key.TextSize = 17
						key.BackgroundColor3 = Color3.fromHex(Rules.skills[id].color)
						key.Size = UDim2.fromOffset(46, 46)
						key.Position =
							UDim2.new(1, -62 - ((i - 1) % 3) * 52, 0.52, -math.floor((i - 1) / 3) * 52)
						Instance.new("UICorner", key).CornerRadius = UDim.new(1, 0)
						key.Parent = gui
						key.Activated:Connect(function()
							cast(id)
						end)
					end
				end
				context.Parent = shared
				session:give(Input.InputBegan:Connect(function(i, processed)
					if
						processed
						or i.UserInputType ~= Enum.UserInputType.MouseButton1
						or Input:GetFocusedTextBox()
					then
						return
					end
					for _, obj in pg:GetGuiObjectsAtPosition(i.Position.X, i.Position.Y) do
						if obj:IsA("GuiButton") or obj:IsA("TextBox") or obj.Name == "Dashboard" then
							return
						end
					end
					cast("M1")
				end))
			end
			local adapter = session:give(Instance.new("BindableFunction"))
			adapter.Name = "AimForSkill"
			adapter.OnInvoke = function(skill)
				if
					ui
					and not ui.designing()
					and not b
					and Rules.canAim(skill)
					and type(skill.range) == "number"
					and skill.range > 0
					and skill.range < math.huge
				then
					return visual.forSkill(skill)
				end
				return nil
			end
			adapter.Parent = gui
		end))
		scope:give(function()
			if session then
				session:cleanup()
			end
		end)
		scope:give(function()
			ui = nil
			visual = nil
		end)
		scope.toggle = function()
			if ui then
				ui.toggle()
			end
		end
		task.spawn(function()
			while current == scope do
				if ui then
					ui.refresh()
				else
					bus:FireServer("Load")
				end
				task.wait(if ui then 0.3 else 1)
			end
		end)
		task.delay(12, function()
			if current == scope and not ui then
				close()
				warn("[Emlong] Timeout loading dashboard")
			end
		end)
	end)
end
local function sync()
	if player:GetAttribute("EmlongAllowed") then
		open()
	else
		close()
	end
end
local permission = player:GetAttributeChangedSignal("EmlongAllowed"):Connect(sync)
local hotkey = Input.InputBegan:Connect(function(i, processed)
	if processed or Input:GetFocusedTextBox() or i.KeyCode ~= Enum.KeyCode.M then
		return
	end
	if current then
		current.toggle()
	else
		open()
	end
end)
script.Destroying:Once(function()
	permission:Disconnect()
	hotkey:Disconnect()
	close()
end)
sync()
]====])
add("EmlongClient","ModuleScript","UI",[====[
local Input = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Http = game:GetService("HttpService")
local S = require(game.ReplicatedStorage.Emlong.Schema)
local Scope = require(game.ReplicatedStorage.Emlong.Scope)
local C = Color3.fromHex
local U = UDim2.fromOffset
local P = UDim2.new
local styles = {
	["Cyberpunk Glass"] = { "0A1022", "162443", 12, 8, Enum.Font.GothamBold, 1 },
	["Modern Glass"] = { "17213A", "293756", 20, 12, Enum.Font.GothamMedium, 1 },
	["Minimal Dark"] = { "14151B", "20222A", 4, 6, Enum.Font.SourceSans, 0 },
	["Futuristic Dashboard"] = { "061827", "103346", 1, 8, Enum.Font.Code, 2 },
	["Premium Gaming"] = { "190F29", "362245", 16, 11, Enum.Font.GothamBlack, 2 },
	["Clean Compact"] = { "121B28", "203040", 6, 4, Enum.Font.Roboto, 0 },
}
local palettes = {
	{ "Neon Blue", "238DFF", "51D0FF" },
	{ "Neon Purple", "BD71FF", "CB93FF" },
	{ "Cyan", "21E7ED", "85FFFF" },
	{ "Deep Navy", "26468B", "33488F" },
	{ "Electric Violet", "7730DC", "913FDE" },
	{ "Ice Blue", "A3EEFF", "D8F9FF" },
	{ "Blue–Purple", "429DFF", "AB77FF" },
}
local tabs = {
	"⌂  Tổng quan",
	"◇  Kỹ năng",
	"◎  Người chơi",
	"⊕  Mục tiêu",
	"✦  Hiển thị",
	"≡  Cấu hình",
	"ⓘ  Giới thiệu",
}
local function make(parent, kind, props)
	local x = Instance.new(kind)
	for k, v in props do
		x[k] = v
	end
	x.Parent = parent
	return x
end

local function ink(color)
	return if color.R * 0.299 + color.G * 0.587 + color.B * 0.114 > 0.56 then C("051225") else C("FFFFFF")
end
return function(gui, scope, initial, first, visual, debugMode, record, actions)
	local c = initial
	local draft = if first then table.clone(c) else nil
	local page = Scope.new()
	local win, launcher, content, scale, status, toast, textbox
	local minimized = false
	local offset = Vector2.zero
	local drag, slider
	local render
	local notices = {}
	local serial = 0
	local function notify(str)
		if not toast or notices[str] and os.clock() - notices[str] < 1 then
			return
		end
		notices[str] = os.clock()
		serial += 1
		local id = serial
		toast.Text = str
		toast.Visible = true
		task.delay(3, function()
			if scope.status == "Active" and serial == id and toast then
				toast.Visible = false
			end
		end)
	end
	local function size()
		if not win then
			return
		end
		local screen = gui.AbsoluteSize
		local d = draft or c
		local factor =
			math.max(0.1, math.min(d.scale / 100, (screen.X - 12) / d.width, (screen.Y - 16) / d.height))
		scale.Scale = factor
		local x = math.max(0, (screen.X - d.width * factor) / 2)
		local y = math.max(0, (screen.Y - d.height * factor) / 2)
		offset = Vector2.new(math.clamp(offset.X, -x, x), math.clamp(offset.Y, -y, y))
		win.Position = P(0.5, offset.X, 0.5, offset.Y)
	end
	local function dragUpdate(i)
		if
			i.UserInputType == Enum.UserInputType.MouseMovement
			or i.UserInputType == Enum.UserInputType.Touch
		then
			local p = Vector2.new(i.Position.X, i.Position.Y)
			if slider then
				slider(p.X)
			elseif drag then
				offset = drag.offset + p - drag.p
				size()
			end
		end
	end
	scope:give(Input.InputChanged:Connect(dragUpdate))
	scope:give(Input.InputEnded:Connect(function(i)
		if
			i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch
		then
			drag = nil
			slider = nil
		end
	end))
	scope:give(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size))
	scope:give(function()
		page:cleanup()
		win = nil
		toast = nil
		serial += 1
	end)
	local function switch(n)
		c.tab = n
		render()
	end
	local function minimize()
		minimized = not minimized
		win.Visible = not minimized
		launcher.Visible = minimized
		if not minimized then
			size()
		end
	end
	local function commit()
		if draft then
			local text = draft.title:match("^%s*(.-)%s*$")
			if (utf8.len(text) or 0) < 3 or (utf8.len(text) or 33) > 32 or text:find("%c") then
				notify("Tên cần 3–32 ký tự")
				return
			end
			local checked = S.clean(draft)
			for k, v in checked do
				c[k] = v
			end
			draft = nil
			render()
		end
		actions.save(c)
	end
	local function refresh()
		if not status or minimized then
			return
		end
		local v = visual.target
		local char = game.Players.LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local target = if v
			then v.name .. " • " .. math.round(v.world) .. " st"
			else "Không có mục tiêu"
		if draft then
			status.Text = "THIẾT KẾ    /    Bản xem trước • Chưa áp dụng"
		elseif c.tab == 1 then
			local me = game.Players.LocalPlayer
			status.Text = string.format(
				"%s   •   %s   •   %s   •   %d người\n%s   •   %s FPS   •   %d hiển thị   •   %d kết nối\nMục tiêu   %s   /   %s",
				me.DisplayName,
				if me.Team then me.Team.Name else "Tự do",
				if hum then math.ceil(hum.Health) .. " HP" else "Chờ nhân vật",
				#game.Players:GetPlayers(),
				record,
				if visual.fps > 0 then tostring(visual.fps) else "N/A",
				visual.visuals,
				actions.connections(),
				target,
				visual.reason
			)
		else
			status.Text = target .. "   •   " .. visual.count .. " hợp lệ   •   " .. actions.skill()
		end
	end
	local function rebuild(y)
		page:cleanup()
		page = Scope.new()
		slider = nil
		drag = nil
		serial += 1
		textbox = nil
		local d = draft or c
		local theme = styles[d.style]
		local primary = C(d.primary)
		local secondary = C(d.secondary)
		local card = C(theme[2])
		local white = C("F2F7FF")
		local font = if d.font == "Code"
			then Enum.Font.Code
			elseif d.font == "Roboto" then Enum.Font.Roboto
			else theme[5]
		local corner = math.floor(theme[3] * d.corner / 12)
		local function round(x)
			make(x, "UICorner", { CornerRadius = UDim.new(0, corner) })
		end
		local function label(parent, str, p, s, bg)
			local l = make(parent, "TextLabel", {
				Position = p,
				Size = s,
				Text = str,
				TextColor3 = white,
				BackgroundTransparency = if bg then 0 else 1,
				BackgroundColor3 = bg or card,
				Font = font,
				TextSize = d.textSize,
				TextWrapped = true,
				BorderSizePixel = 0,
			})
			if bg then
				round(l)
			end
			return l
		end
		local function button(parent, str, p, s, fn, color)
			local b = make(parent, "TextButton", {
				Text = str,
				Position = p,
				Size = s,
				Font = font,
				TextSize = d.textSize,
				TextColor3 = if color then ink(color) else white,
				BackgroundColor3 = color or card,
				BorderSizePixel = 0,
				AutoButtonColor = true,
				TextWrapped = true,
				Name = str,
			})
			round(b)
			b.Activated:Connect(fn)
			return b
		end
		win = page:give(make(gui, "Frame", {
			Name = "Dashboard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = U(d.width, d.height),
			BackgroundColor3 = C(theme[1]),
			BackgroundTransparency = d.opacity / 100,
			BorderSizePixel = 0,
			Visible = not minimized,
			Active = true,
		}))
		scale = make(win, "UIScale", {})
		size()
		round(win)
		local stroke = make(win, "UIStroke", {
			Color = primary,
			Thickness = math.max(1, d.border + theme[6] - 1),
			Transparency = if d.glow then 0.05 else 0.6,
		})
		if d.gradient then
			make(stroke, "UIGradient", { Color = ColorSequence.new(primary, secondary) })
			stroke.Color = Color3.new(1, 1, 1)
		end
		if d.bg == "Gradient" or d.bg == "Quầng sáng" then
			local layer = make(win, "Frame", {
				Size = P(1, 0, 1, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.81,
				BorderSizePixel = 0,
			})
			round(layer)
			make(layer, "UIGradient", {
				Rotation = if d.bg == "Gradient" then 30 else 100,
				Color = ColorSequence.new(primary, secondary),
				Transparency = if d.bg == "Gradient"
					then NumberSequence.new(0.5, 0)
					else NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.42, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
			})
		elseif d.bg == "Ảnh" and d.image ~= "" then
			local img = make(win, "ImageLabel", {
				Size = P(1, 0, 1, 0),
				Image = "rbxassetid://" .. d.image,
				BackgroundTransparency = 1,
				ImageTransparency = 0.76,
				ScaleType = Enum.ScaleType.Crop,
			})
			round(img)
			task.delay(5, function()
				if img.Parent and not img.IsLoaded then
					img:Destroy()
					notify("Không tải được ảnh, đã dùng nền tối")
				end
			end)
		end
		local header = label(win, "   ◈   " .. d.title .. "   /   3.1.0", U(8, 4), P(1, -135, 0, 48))
		header.Active = true
		header.TextSize = d.textSize + 4
		header.TextXAlignment = Enum.TextXAlignment.Left
		header.TextTruncate = Enum.TextTruncate.AtEnd
		header.InputBegan:Connect(function(i)
			if
				i.UserInputType == Enum.UserInputType.MouseButton1
				or i.UserInputType == Enum.UserInputType.Touch
			then
				drag = { p = Vector2.new(i.Position.X, i.Position.Y), offset = offset }
			end
		end)
		button(win, "−", P(1, -108, 0, 9), U(44, 36), minimize)
		button(win, "×", P(1, -56, 0, 9), U(44, 36), actions.close, C("FF94AB"))
		launcher =
			page:give(button(gui, "◈  Mở menu", P(0, 15, 0.45, 0), U(140, 46), minimize, primary))
		launcher.Visible = minimized
		local nav = make(win, "ScrollingFrame", {
			Size = P(0, 170, 1, -72),
			Position = U(10, 58),
			BackgroundTransparency = 1,
			CanvasSize = U(0, 385),
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
		})
		for i, t in tabs do
			local b = button(nav, t, U(2, (i - 1) * 47), U(160, 40), function()
				if draft then
					notify("Áp dụng hoặc hủy thiết kế trước")
					return
				end
				switch(i)
			end, if not draft and c.tab == i then primary else nil)
			if draft then
				b.TextTransparency = 0.38
			end
		end
		button(nav, "◇  Thiết kế", U(2, 331), U(160, 40), function()
			if not draft then
				draft = table.clone(c)
				render()
			end
		end, secondary)
		status =
			label(win, "", U(188, 57), P(1, -202, 0, if not draft and c.tab == 1 then 84 else 42), card)
		local top = if not draft and c.tab == 1 then 150 else 108
		content = make(win, "ScrollingFrame", {
			Size = P(1, -201, 1, -top - (if draft then 64 else 15)),
			Position = U(188, top),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = primary,
			CanvasSize = U(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
		})
		local n = 2
		local function row(h)
			h = h or 44
			local f = make(content, "Frame", {
				Size = P(1, -10, 0, h),
				Position = U(2, n),
				BackgroundColor3 = card,
				BackgroundTransparency = 0.18,
				BorderSizePixel = 0,
			})
			round(f)
			n += h + theme[4]
			return f
		end
		local function note(t, h)
			label(row(h or 52), t, U(8, 0), P(1, -16, 1, 0))
		end
		local function action(t, fn, paint)
			button(row(), t, U(0, 0), P(1, 0, 1, 0), fn, paint)
		end
		local function rerender()
			render(content.CanvasPosition.Y)
		end
		local function control(k, t)
			local f = row()
			local l = label(f, t, U(10, 0), P(0.51, -12, 1, 0))
			l.TextXAlignment = Enum.TextXAlignment.Left
			if type(d[k]) == "boolean" then
				local b
				b = button(
					f,
					if d[k] then "●  Bật" else "○  Tắt",
					P(0.55, 0, 0, 4),
					P(0.44, -5, 1, -8),
					function()
						d[k] = not d[k]
						if k == "glow" or k == "gradient" then
							rerender()
							return
						end
						b.Text = if d[k] then "●  Bật" else "○  Tắt"
						b.BackgroundColor3 = if d[k] then primary else C("283853")
						b.TextColor3 = if d[k] then ink(primary) else white
					end,
					if d[k] then primary else C("283853")
				)
			elseif S.options[k] then
				button(f, d[k] .. "  ›", P(0.49, 0, 0, 4), P(0.51, -5, 1, -8), function()
					local opts = S.options[k]
					d[k] = opts[table.find(opts, d[k]) % #opts + 1]
					rerender()
				end, secondary)
			elseif S.ranges[k] then
				local r = S.ranges[k]
				local rail = make(f, "TextButton", {
					Position = P(0.54, 0, 0, 6),
					Size = P(0.45, -8, 1, -12),
					Text = "",
					BackgroundColor3 = C("0B1328"),
					BorderSizePixel = 0,
					AutoButtonColor = false,
				})
				round(rail)
				local fill = make(
					rail,
					"Frame",
					{ BackgroundColor3 = primary, BorderSizePixel = 0, BackgroundTransparency = 0.38 }
				)
				round(fill)
				local number = label(rail, "", U(0, 0), P(1, 0, 1, 0))
				number.TextStrokeTransparency = 0.4
				local function change(x)
					if x then
						d[k] = math.round(
							r[1]
								+ math.clamp(
										(x - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X),
										0,
										1
									)
									* (r[2] - r[1])
						)
					end
					number.Text = tostring(d[k])
					fill.Size = P((d[k] - r[1]) / (r[2] - r[1]), 0, 1, 0)
					if k == "scale" or k == "width" or k == "height" then
						win.Size = U(d.width, d.height)
						size()
					end
					if k == "opacity" then
						win.BackgroundTransparency = d.opacity / 100
					end
				end
				change()
				rail.InputBegan:Connect(function(i)
					if
						i.UserInputType == Enum.UserInputType.MouseButton1
						or i.UserInputType == Enum.UserInputType.Touch
					then
						slider = change
						change(i.Position.X)
					end
				end)
			else
				local input = make(f, "TextBox", {
					Name = t,
					Position = P(0.45, 0, 0, 4),
					Size = P(0.55, -6, 1, -8),
					Text = d[k],
					ClearTextOnFocus = false,
					Font = font,
					TextSize = d.textSize,
					TextColor3 = white,
					BackgroundColor3 = C("0A1426"),
					ClipsDescendants = true,
				})
				round(input)
				input:GetPropertyChangedSignal("Text"):Connect(function()
					local v = input.Text
					if k == "title" then
						d.title = v
						header.Text = "   ◈   " .. v .. "   /   3.1.0"
					elseif k == "image" then
						if #v <= 18 and v:match("^%d*$") then
							d.image = v
						end
					elseif v:match("^#?%x%x%x%x%x%x$") then
						d[k] = v:gsub("#", ""):upper()
						stroke.Color = C(d[k])
					end
				end)
				input.FocusLost:Connect(function()
					if k == "title" then
						return
					end
					if input.Text:gsub("#", ""):upper() ~= d[k] then
						input.Text = d[k]
						notify("Giá trị không hợp lệ")
					end
				end)
			end
		end
		local function many(rows)
			for _, v in rows do
				control(v[1], v[2])
			end
		end
		if draft then
			control("title", "Tên menu")
			local swatches = row(48)
			for i, v in palettes do
				local active = d.primary == v[2] and d.secondary == v[3]
				local chip = button(
					swatches,
					if active then "✓" else "",
					P((i - 1) / 7, 3, 0, 3),
					P(1 / 7, -6, 1, -6),
					function()
						d.primary = v[2]
						d.secondary = v[3]
						rerender()
					end,
					C(v[2])
				)
				chip.Name = v[1]
				make(chip, "UIGradient", { Color = ColorSequence.new(C(v[2]), C(v[3])) })
				chip.BackgroundColor3 = Color3.new(1, 1, 1)
			end
			control("style", "Phong cách")
			control("motion", "Chuyển động")
			control("bg", "Nền")
			if d.bg == "Ảnh" then
				control("image", "ID ảnh Roblox")
				action("Xem ảnh", rerender)
			end
			for _, v in palettes do
				action(
					(if d.primary == v[2] and d.secondary == v[3] then "✓ " else "○ ")
						.. v[1]
						.. "   #"
						.. v[2],
					function()
						d.primary = v[2]
						d.secondary = v[3]
						rerender()
					end,
					C(v[2])
				)
			end
			control("primary", "Màu chính • HEX")
			control("secondary", "Màu phụ • HEX")
			action("Xem màu đã nhập", rerender)
			control("glow", "Viền sáng")
			control("opacity", "Độ trong suốt")
			for i, t in { "Áp dụng", "Mặc định", "Hủy" } do
				button(win, t, P((i - 1) / 3, (4 - i) * 63, 1, -52), P(1 / 3, -72, 0, 39), function()
					if i == 1 then
						commit()
					elseif i == 2 then
						draft = table.clone(S.defaults)
						render()
					else
						draft = nil
						render()
					end
				end, if i == 1 then primary else card)
			end
		elseif c.tab == 1 then
			note(
				"Giao diện sẵn sàng  •  ESP "
					.. (if c.esp then "bật" else "tắt")
					.. "  •  "
					.. actions.skill()
			)
			action("Kỹ năng", function()
				switch(2)
			end, primary)
			action("Thông tin người chơi", function()
				switch(3)
			end)
			action("Tắt hiển thị", function()
				c.esp = false
				c.guide = false
				c.showFov = false
				render()
			end)
			action("Đặt lại vị trí", function()
				offset = Vector2.zero
				size()
			end)
			action("Cấu hình", function()
				switch(6)
			end)
		elseif c.tab == 2 then
			note(
				"Z  X  C  V  F    •    Chuột trái đánh thường (22 stud)\nChọn mục tiêu gần tâm trong tầm chiêu.",
				62
			)
			local library = game.ReplicatedStorage.Emlong
			if not debugMode and not library:GetAttribute("ExternalControls") then
				local rules = require(library.Rules)
				for _, id in rules.order do
					local skill = rules.skills[id]
					if rules.canAim(skill) then
						action(
							string.format(
								"%s   %s   •   %d DMG   /   %d st",
								id,
								skill.name,
								skill.damage,
								skill.range
							),
							function()
								actions.cast(id)
							end,
							C(skill.color)
						)
					end
				end
			end
			many({
				{ "guide", "Chỉ hướng kỹ năng" },
				{ "line", "Đường từ tâm" },
				{ "trajectory", "Hướng từ nhân vật" },
				{ "focus", "Tô mục tiêu" },
				{ "targetName", "Tên mục tiêu" },
				{ "distLabel", "Khoảng cách" },
				{ "previewLength", "Độ dài hướng" },
				{ "lineWidth", "Độ dày đường" },
				{ "lineAlpha", "Độ trong (%)" },
				{ "lineColor", "Màu đường HEX" },
			})
		elseif c.tab == 3 then
			many({
				{ "esp", "Hiển thị người chơi" },
				{ "highlight", "Viền nhân vật" },
				{ "names", "Tên và đội" },
				{ "box", "Khung nhân vật" },
				{ "only", "Chỉ mục tiêu" },
				{ "fill", "Độ trong thân" },
				{ "outline", "Độ trong viền" },
			})
			if debugMode then
				control("anchorLine", "Đường quan sát")
				control("anchor", "Điểm neo")
			end
			note("Dùng chung bộ lọc đội, trạng thái và tầm nhìn tại Mục tiêu.")
		elseif c.tab == 4 then
			action("Bỏ khóa và chọn lại", function()
				c.lock = false
				visual.clear()
				rerender()
			end)
			many({
				{ "mode", "Cách chọn" },
				{ "point", "Điểm chọn" },
				{ "lock", "Khóa khi hợp lệ" },
				{ "team", "Loại đồng đội" },
				{ "alive", "Chỉ còn sống" },
				{ "distance", "Tầm xa (stud)" },
				{ "tolerance", "Sai số giữ điểm" },
				{ "filterFov", "Lọc theo vòng" },
				{ "showFov", "Vòng FOV" },
				{ "radius", "Bán kính (px)" },
				{ "dynamic", "Theo chiều cao" },
				{ "filled", "Tô vòng" },
				{ "thickness", "Độ dày" },
				{ "alpha", "Độ trong (%)" },
				{ "fovColor", "Màu vòng HEX" },
			})
			if debugMode then
				control("visible", "Chỉ khi nhìn thấy")
			else
				note("Tường luôn che mục tiêu trong chế độ chơi.")
			end
		elseif c.tab == 5 then
			many({
				{ "scale", "Tỉ lệ (%)" },
				{ "width", "Chiều rộng" },
				{ "height", "Chiều cao" },
				{ "opacity", "Độ trong (%)" },
				{ "corner", "Bo góc" },
				{ "border", "Độ dày viền" },
				{ "font", "Phông chữ" },
				{ "textSize", "Cỡ chữ" },
				{ "glow", "Viền sáng" },
				{ "gradient", "Chuyển màu" },
				{ "motion", "Chuyển động" },
			})
			action("Cập nhật giao diện", rerender, primary)
		elseif c.tab == 6 then
			action("Lưu toàn bộ cài đặt", commit, primary)
			action("Đọc lại bản đã lưu", actions.load)
			action("Xem trước mặc định", function()
				draft = table.clone(S.defaults)
				render()
			end)
			note(
				"JSON • Chỉ nhập dữ liệu cấu hình phiên bản 2 hoặc 3. Xem trước rồi bấm Áp dụng.",
				64
			)
			textbox = make(row(110), "TextBox", {
				Text = "",
				PlaceholderText = "Dán cấu hình vào đây",
				ClearTextOnFocus = false,
				MultiLine = true,
				TextWrapped = true,
				TextSize = 13,
				Font = Enum.Font.Code,
				Size = P(1, 0, 1, 0),
				TextColor3 = white,
				BackgroundColor3 = C("071326"),
				ClipsDescendants = true,
			})
			action("Xuất JSON", function()
				textbox.Text = Http:JSONEncode(c)
				textbox:CaptureFocus()
				textbox.CursorPosition = #textbox.Text + 1
				textbox.SelectionStart = 1
			end)
			action("Nhập để xem trước", function()
				if #textbox.Text > 8192 then
					notify("JSON tối đa 8 KiB")
					return
				end
				local ok, data = pcall(Http.JSONDecode, Http, textbox.Text)
				if not ok or not S.clean(data) then
					notify("Sai JSON hoặc phiên bản")
					return
				end
				draft = S.clean(data)
				render()
			end)
		else
			note(
				"EMLONG DANGCAP   /   3.1.0\nBộ hỗ trợ kỹ năng trong trải nghiệm đã tích hợp.",
				78
			)
			note(
				"Z X C V F và chuột trái • M thu gọn hoặc mở lại. Dấu × đóng và dọn hiệu ứng. Lưu tại Cấu hình trước khi đóng.",
				98
			)
			note(
				"Mục tiêu được xét 20 lần/giây. Vòng FOV đo bằng pixel, tầm xa đo bằng stud.",
				80
			)
		end
		content.CanvasSize = U(0, n + 10)
		content.CanvasPosition = Vector2.new(0, y or 0)
		toast = page:give(label(gui, "", P(0.5, -155, 0, 12), U(310, 42), C("164256")))
		toast.ZIndex = 20
		toast.Visible = false
		refresh()
		local duration = ({ Smooth = 0.18, Fast = 0.1, Minimal = 0.05, Disabled = 0 })[d.motion]
		if duration > 0 and not minimized then
			local alpha = win.BackgroundTransparency
			win.BackgroundTransparency = 0.8
			local tw = Tween:Create(win, TweenInfo.new(duration), { BackgroundTransparency = alpha })
			page:give(function()
				tw:Cancel()
				tw:Destroy()
			end)
			tw:Play()
		end
	end
	render = rebuild
	render()
	if first then
		notify("Tùy chỉnh thiết kế rồi nhấn Áp dụng")
	end
	return {
		toggle = minimize,
		notice = notify,
		refresh = refresh,
		designing = function()
			return draft ~= nil
		end,
	}
end
]====])
add("EmlongClient","ModuleScript","Visuals",[====[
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
]====])
add("EmlongServer","Script","Main",[====[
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
]====])
add("EmlongServer","ModuleScript","Policy",[====[
-- Default integration is opt-in. Set permissions from a trusted server script.
local Policy =
	{ pvp = game:GetService("RunService"):IsStudio() or workspace:GetAttribute("EmlongPvP") == true }
function Policy.allowed(p)
	return p:GetAttribute("EmlongAllowed") == true
end
function Policy.debug(p)
	return Policy.allowed(p) and p:GetAttribute("EmlongSpectator") == true
end
function Policy.hostile(p, q)
	return Policy.pvp and p ~= q and (not p.Team or p.Team ~= q.Team or p.Neutral or q.Neutral)
end
return Policy
]====])
add("EmlongServer","ModuleScript","Projectile",[====[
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
]====])
add("EmlongServer","ModuleScript","Target",[====[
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
]====])
local editor=game:GetService("ScriptEditorService")
local guard='if not game:GetService("RunService"):IsStudio() then return end\n'
local function quick(source)
 local result,n=source:gsub("session, c, not a, visual", 'session, c, not a and not game:GetService("RunService"):IsStudio(), visual',1)
 assert(n==1,"Unexpected client version")
 return result
end
local function fit(src)
 local s=assert(src:gsub("local screen = gui.AbsoluteSize",[[local inset = game:GetService("GuiService"):GetGuiInset()
		local topPad = math.max(62, inset.Y + 4)
		local screen = Vector2.new(gui.AbsoluteSize.X, math.max(1, gui.AbsoluteSize.Y - topPad))]],1))
 s=s:gsub("offset.X, 0.5, offset.Y%)","offset.X, 0.5, offset.Y + topPad / 2)",1)
 return s
end
local present=0
for name,parent in targets do
 if parent:FindFirstChild(name) then present+=1 end
end
if present>0 then
 assert(present==3,"Partial installation. No changes. Try a new Baseplate.")
 local client=targets.EmlongClient.EmlongClient
 for name,group in folders do
  for _,expected in group:GetChildren() do
   local actual=targets[name][name]:FindFirstChild(expected.Name)
   assert(actual and actual.ClassName==expected.ClassName,"Missing "..expected.Name..". No changes.")
   local src=editor:GetEditorSource(actual):gsub("\r","")
   local base=expected.Source:gsub("\r","")
   local plain=base:sub(1,#guard)==guard and base:sub(#guard+1) or base
   local match=src==base or src==plain
   if name=="EmlongClient" and actual.Name=="Main" then
    match=match or src==quick(base) or src==quick(plain)
   elseif name=="EmlongClient" and actual.Name=="UI" then
    match=match or src==fit(base)
   elseif name=="EmlongServer" and actual.Name=="Main" then
    match=match or src==plain:gsub('if shared:GetAttribute%("ExternalControls"%) then%s+return%s+end%s+','',1)
   end
   assert(match,"Custom version: "..actual:GetFullName()..". No changes. Try a new Baseplate.")
  end
 end
 local before=editor:GetEditorSource(client.UI)
 if not before:find("local topPad",1,true) then
  editor:UpdateSourceAsync(client.UI,function(src)
   assert(src==before,"UI changed. Retry.")
   return fit(src)
  end)
 end
 local old=editor:GetEditorSource(client.Main)
 if old:find("session, c, not a, visual",1,true) then
  editor:UpdateSourceAsync(client.Main,function(current)
   assert(current==old,"Client changed. Retry.")
   return quick(current)
  end)
 end
 for _,folder in folders do folder:Destroy() end
 print("EMLONG ready. Press Play. M opens or minimizes the menu.")
 return
end
folders.EmlongClient.UI.Source=fit(folders.EmlongClient.UI.Source)
folders.EmlongClient.Main.Source=quick(folders.EmlongClient.Main.Source)
local ok,err=pcall(function()
 for name,folder in folders do folder.Parent=targets[name] end
end)
if not ok then
 for _,folder in folders do folder:Destroy() end
 error(err)
end
print("EMLONG 3.1 installed for Studio testing. Press Play.")
