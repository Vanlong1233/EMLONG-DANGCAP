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
