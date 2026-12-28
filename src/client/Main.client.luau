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
