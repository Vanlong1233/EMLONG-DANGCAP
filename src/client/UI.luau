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
