local R = {}
R.skills = {
	Pulse = {
		name = "Xung lam",
		cooldown = 1.2,
		speed = 125,
		range = 180,
		lifetime = 1.6,
		radius = 0.5,
		damage = 20,
		cost = 12,
		castTime = 0,
		moving = true,
		sight = true,
		mode = "Straight",
		color = "43DFFF",
	},
}
function R.check(s, now)
	local skill = R.skills[s.id]
	if not skill then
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
