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
