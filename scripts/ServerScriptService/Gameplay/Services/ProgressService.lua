--!strict
-- Donne de l'expérience pour les actions réussies.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rewards = require(ReplicatedStorage.Config.Levels).Rewards
local GameEvents = require(script.Parent.GameEvents)
local PlayerService = require(script.Parent.PlayerService)

local ProgressService = {}

local function reward(player: Player, amount: number)
	PlayerService.addXp(player, amount, PlayerService.newTransactionId())
end

function ProgressService.start()
	for _, name in { "TheftSucceeded", "LootCollected", "StoreRobbed", "TutorialCompleted" } do
		GameEvents.on(name, function(player)
			reward(player, Rewards[name])
		end)
	end
	GameEvents.on("DoorUnlocked", function(player, data)
		if data.picked then -- sortir par une porte verrouillée ne rapporte rien
			reward(player, Rewards.DoorPicked)
		end
	end)
end

return ProgressService
