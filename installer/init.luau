local targets = {
	Emlong = game:GetService("ReplicatedStorage"),
	EmlongServer = game:GetService("ServerScriptService"),
	EmlongClient = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"),
}
return {
	Install = function()
		assert(
			game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),
			"Run in Studio Edit mode"
		)
		for name, parent in targets do
			assert(not parent:FindFirstChild(name), "Installation stopped: " .. name .. " already exists")
			assert(script:FindFirstChild(name), "Missing " .. name)
		end
		for name, parent in targets do
			script[name]:Clone().Parent = parent
		end
		local module = script
		module.Parent = game:GetService("ServerStorage")
		return "EMLONG DANGCAP HIHI installed"
	end,
}
