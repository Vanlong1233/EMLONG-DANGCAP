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
