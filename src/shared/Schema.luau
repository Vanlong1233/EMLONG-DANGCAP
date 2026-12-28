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
