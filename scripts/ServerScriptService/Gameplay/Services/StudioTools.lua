--!strict
-- Aides de test, actives uniquement dans Studio (décision D11).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local JailService = require(script.Parent.JailService)
local PlayerService = require(script.Parent.PlayerService)
local WantedService = require(script.Parent.WantedService)

local StudioTools = {}

function StudioTools.start()
	if not RunService:IsStudio() then
		return
	end
	-- Le RemoteEvent n'existe que dans Studio : rien à appeler sur un vrai serveur.
	local remote = Instance.new("RemoteEvent")
	remote.Name = "NewGame"
	remote.OnServerEvent:Connect(function(player)
		JailService.forget(player)
		WantedService.clear(player)
		player:LoadCharacterAsync()
		PlayerService.reset(player)
	end)
	remote.Parent = ReplicatedStorage.Remotes
end

return StudioTools
