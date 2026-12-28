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
