--!strict
-- Distance aux joueurs et compteurs communs à tous les personnages.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config.Ai)
local AiLevel = require(script.Parent.Parent.Domain.AiLevel)

local AiActivity = {
	paths = 0, -- calculs de chemin depuis le démarrage
	perceptionSeconds = 0, -- temps passé à regarder autour de soi
	recovered = 0, -- passants bloqués, replacés sur leur trajet
}

function AiActivity.nearestPlayerDistance(position: Vector3): number
	local best = math.huge
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			best = math.min(best, (character:GetPivot().Position - position).Magnitude)
		end
	end
	return best
end

function AiActivity.level(position: Vector3): AiLevel.Level
	return AiLevel(AiActivity.nearestPlayerDistance(position), Config)
end

function AiActivity.tick(level: AiLevel.Level): number
	return if level == "near" then Config.NearTick elseif level == "mid" then Config.MidTick else Config.FarTick
end

return AiActivity
