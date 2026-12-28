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
		local nextCast, energy, at = 0, 100, os.clock()
		local last = -10
		local function notice(msg)
			if ui then
				ui.notice(msg)
			else
				warn("[Emlong] " .. msg)
			end
		end
		local function cast()
			if not ui or ui.designing() or os.clock() - last < 0.15 then
				return
			end
			if os.clock() < nextCast then
				notice("Đang hồi chiêu")
				return
			end
			local t = visual.target
			if
				not t
				or not t.character.Parent
				or not t.point:IsDescendantOf(t.character)
				or not t.visible
			then
				notice("Không có mục tiêu nhìn thấy")
				return
			end
			local h = t.character:FindFirstChildOfClass("Humanoid")
			if not h or h.Health <= 0 then
				notice("Mục tiêu đã bị hạ")
				return
			end
			last = os.clock()
			bus:FireServer("Cast", "Pulse", t.character, t.point.Name)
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
				nextCast = at + b
				notice("Đã phóng Xung lam")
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
						"Q  •  %d NL  •  %s",
						math.floor(math.min(100, energy + 7 * (os.clock() - at))),
						if nextCast > os.clock()
							then string.format("%.1fs", nextCast - os.clock())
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
			if Input.TouchEnabled and not b then
				local key = session:give(Instance.new("TextButton"))
				key.Name = "Pulse"
				key.Text = "Q"
				key.TextSize = 21
				key.BackgroundColor3 = Color3.fromHex(c.primary)
				key.Size = UDim2.fromOffset(54, 54)
				key.Position = UDim2.new(1, -78, 0.56, 0)
				Instance.new("UICorner", key).CornerRadius = UDim.new(1, 0)
				key.Parent = gui
				key.Activated:Connect(cast)
			end
		end))
		scope:give(function()
			if session then
				session:cleanup()
			end
		end)
		scope:give(Input.InputBegan:Connect(function(i, processed)
			if processed or Input:GetFocusedTextBox() or not ui then
				return
			end
			if i.KeyCode == Enum.KeyCode.Q then
				cast()
			end
		end))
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
