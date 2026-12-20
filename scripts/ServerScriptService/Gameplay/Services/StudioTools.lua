--!strict
-- Aides de test, actives uniquement dans Studio (décision D11).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local AiActivity = require(script.Parent.AiActivity)
local JailService = require(script.Parent.JailService)
local NpcService = require(script.Parent.NpcService)
local PlayerService = require(script.Parent.PlayerService)
local PoliceService = require(script.Parent.PoliceService)
local ResidentService = require(script.Parent.ResidentService)
local WantedService = require(script.Parent.WantedService)

local StudioTools = {}

-- Panneau de débogage : envoie chaque seconde l'état des personnages aux joueurs qui l'ont ouvert.
local function runDebugStats()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "DebugStats"
	local watchers: { [Player]: boolean } = {}
	remote.OnServerEvent:Connect(function(player, enabled)
		watchers[player] = if enabled == true then true else nil
	end)
	remote.Parent = ReplicatedStorage.Remotes
	local frames, paths, perception = 0, 0, 0
	RunService.Heartbeat:Connect(function()
		frames += 1
	end)
	while true do
		frames = 0
		local elapsed = task.wait(1)
		local npcs, police, residents = NpcService.getStats(), PoliceService.getStats(), ResidentService.getStats()
		local text = table.concat({
			string.format("Serveur : %.0f images/s · %.0f Mo", frames / elapsed, Stats:GetTotalMemoryUsageMb()),
			`Passants : {npcs.total} (marche {npcs.walk}, simplifiés {npcs.drift}, arrêtés {npcs.held + npcs.alert}, fuite {npcs.flee})`,
			`Police : {police.total} (patrouille {police.patrol}, enquête {police.investigate}, poursuite {police.chase}, recherche {police.search})`,
			`Habitants : {residents.total} (actifs {residents.active}, alertés {residents.alarmed})`,
			string.format("Chemins : %d suivis · %.1f calculs/s", police.paths, (AiActivity.paths - paths) / elapsed),
			string.format("Perception : %.2f ms/s", (AiActivity.perceptionSeconds - perception) * 1000 / elapsed),
			`Bloqués : {police.stuck} policiers · {AiActivity.recovered} personnages replacés`,
		}, "\n")
		paths, perception = AiActivity.paths, AiActivity.perceptionSeconds
		for player in watchers do
			if player.Parent then
				remote:FireClient(player, text)
			else
				watchers[player] = nil
			end
		end
	end
end

function StudioTools.start()
	if not RunService:IsStudio() then
		return
	end
	task.spawn(runDebugStats)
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
