--!strict
-- Niveau de recherche de chaque joueur, publié dans l'attribut Wanted du joueur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config.Wanted)
local WantedLevel = require(script.Parent.Parent.Domain.WantedLevel)
local GameEvents = require(script.Parent.GameEvents)

local WantedService = {}
local levels: { [Player]: WantedLevel.WantedLevel } = {}

function WantedService.getLevel(player: Player): number
	local level = levels[player]
	return if level then level.level else 0
end

function WantedService.refresh(player: Player)
	local level = levels[player]
	if level then
		level:refresh(os.clock())
	end
end

function WantedService.clear(player: Player)
	local level = levels[player]
	if level then
		level:clear()
		player:SetAttribute("Wanted", 0)
	end
end

function WantedService.start()
	GameEvents.on("CrimeReported", function(player, data)
		if player.Parent ~= Players then
			return
		end
		local level = levels[player] or WantedLevel.new(#Config.Names, Config.DecaySeconds)
		levels[player] = level
		local steps = Config.Steps[data.kind]
		if steps then
			level:raise(steps, os.clock())
		else
			level:report(Config.Crimes[data.kind] or 1, os.clock())
		end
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
