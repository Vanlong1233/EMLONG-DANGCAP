local S = require("../src/shared/Schema")
local R = require("../src/shared/Rules")
local choose = require("../src/shared/Selection").choose
local Scope = require("../src/shared/Scope")
local n = 0
local function check(name, ok)
	assert(ok, name)
	n += 1
	print("PASS", name)
end
local c = table.clone(S.defaults)
local a = {
	character = "A",
	id = "1",
	onScreen = true,
	allowed = true,
	world = 120,
	pixels = 8,
	alive = true,
	visible = true,
}
local b = table.clone(a)
b.character = "B"
b.id = "2"
b.world = 20
b.pixels = 50
check("no candidate", choose({}, nil, c, 150) == nil)
check("closest to center wins over nearest world", choose({ b, a }, nil, c, 150) == a)
check("FOV cutoff", choose({ a }, nil, c, 7) == nil)
check("inclusive boundary", choose({ a }, nil, c, 8) == a)
for _, key in { "alive", "visible", "allowed", "onScreen" } do
	local x = table.clone(a)
	x[key] = false
	check("filter " .. key, choose({ x }, nil, c, 150) == nil)
end
local x = table.clone(a)
x.ally = true
check("team", choose({ x }, nil, c, 150) == nil)
x.ally = false
x.world = 301
check("range", choose({ x }, nil, c, 150) == nil)
c.lock = true
check("lock", choose({ a, b }, "B", c, 150) == b)
check("lost", choose({ a }, "B", c, 150) == a)
check("release outside FOV", choose({ a, b }, "B", c, 20) == a)
c.lock = false
b.pixels = 10
check("strict default nearest", choose({ a, b }, "B", c, 150) == a)
c.tolerance = 5
check("stable near tie", choose({ a, b }, "B", c, 150) == b)
b.pixels = 8
check("stable exact tie", choose({ b, a }, nil, c, 150) == a)
check("fixed radius", S.radius(c, 360) == 150)
c.dynamic = true
check("dynamic radius", S.radius(c, 360) == 75)
check("reject unknown", not S.clean({ version = 12 }))
check("reject string", not S.clean("bad"))
check("migration", S.clean({ version = 2, menuName = "  Demo  " }).title == "Demo")
check("fallback", S.clean({ version = 3, guide = "true", primary = "Z", radius = 0 / 0 }).radius == 150)
check("clamp", S.clean({ version = 3, radius = 1e6 }).radius == 500)
check("no extras", S.clean({ version = 3, damage = 999 }).damage == nil)
local cast = {
	id = "Z",
	alive = true,
	allowed = true,
	ready = 0,
	energy = 99,
	length = 1,
	distance = 100,
	clear = true,
}
check("valid", R.check(cast, 1))
for k, v in
	{
		id = "bogus",
		allowed = false,
		alive = false,
		ready = 4,
		energy = 1,
		length = 0 / 0,
		distance = 181,
		clear = false,
	}
do
	local s = table.clone(cast)
	s[k] = v
	check("reject " .. k, not R.check(s, 1))
end
local bucket = {}
for _ = 1, 8 do
	R.rate(bucket, 1)
end
check("spam", not R.rate(bucket, 1.1))
check("rate recovery", R.rate(bucket, 2.1))
check("range clamp", R.advance(R.skills.Z, 1, 179, 0.1) == 1)
check("lifetime", R.advance(R.skills.Z, 2, 0, 0.1) == 0)
local scope = Scope.new()
local active = 0
local function init(owner)
	active += 1
	owner:give(function()
		active -= 1
	end)
end
scope:start(init)
scope:start(init)
check("single start", active == 1)
scope:cleanup()
scope:cleanup()
check("cleanup", active == 0 and #scope.items == 0)
local fresh = Scope.new()
fresh:start(init)
check("reopen", active == 1)
fresh:cleanup()
for _, id in R.order do
	local skill = R.skills[id]
	check("damaging " .. id, R.canAim(skill))
	local t = table.clone(a)
	t.world = skill.range
	check("target " .. id, R.findTarget(skill, t) == "A")
	t.world += 1
	check("range " .. id, R.findTarget(skill, t) == nil)
end
for _, damage in { 0, -1, math.huge, 0 / 0, "20" } do
	check("no damage " .. tostring(damage), not R.canAim({ mode = "Straight", damage = damage }))
end
check("ignore unknown and Q", not R.canAim(R.skills.Q) and not R.canAim({}))
check("skip support skill", not R.canAim({ damage = 2, mode = "Heal" }))
print("TOTAL", n)
