--!strict
-- Niveau de recherche de chaque joueur, publié dans l'attribut Wanted du joueur.
-- La police s'en servira ; pour l'instant il est seulement affiché.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config.Wanted)
local WantedLevel = require(script.Parent.Parent.Domain.WantedLevel)
local GameEvents = require(script.Parent.GameEvents)

local WantedService = {}
local levels: { [Player]: WantedLevel.WantedLevel } = {}

function WantedService.start()
	GameEvents.on("CrimeReported", function(player, data)
		if player.Parent ~= Players then
			return
		end
		local level = levels[player] or WantedLevel.new(#Config.Names, Config.DecaySeconds)
		levels[player] = level
		level:report(Config.Crimes[data.kind] or 1, os.clock())
		player:SetAttribute("Wanted", level.level)
	end)
	Players.PlayerRemoving:Connect(function(player)
		levels[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			for player, level in levels do
				level:update(os.clock())
				player:SetAttribute("Wanted", level.level)
			end
		end
	end)
end

return WantedService
