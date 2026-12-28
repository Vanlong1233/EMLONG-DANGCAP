local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local model = roblox.deserializeModel(fs.readFile("build/EMLONG.rbxm"))[1]
local game = roblox.deserializePlace(fs.readFile("build/EMLONG-DANGCAP.rbxlx"))
assert(model.Name == "EMLONG" and model.ClassName == "ModuleScript")
local count = 0
for _, v in { game, model } do
	for _, i in v:GetDescendants() do
		if i:IsA("LuaSourceContainer") then
			assert(#luau.compile(i.Source) > 0)
			count += 1
		end
	end
end
for name, place in
	{
		Emlong = game.ReplicatedStorage,
		EmlongClient = game.StarterPlayer.StarterPlayerScripts,
		EmlongServer = game.ServerScriptService,
	}
do
	local bundle = model:FindFirstChild(name)
	assert(bundle and place:FindFirstChild(name), name)
	for _, m in bundle:GetChildren() do
		assert(m.Source == place[name][m.Name].Source, m.Name)
	end
end
assert(game.Workspace.Spawn:IsA("SpawnLocation"))
assert(game.ServerScriptService.Range:IsA("Script"))
print("PASS install module, place parity, demo, compiled scripts", count)
