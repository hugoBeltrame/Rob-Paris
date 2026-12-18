--!strict
-- Suit le tutoriel de chaque joueur et envoie l'objectif en cours à son écran.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shop = require(ReplicatedStorage.Config.Shop)
local Steps = require(ReplicatedStorage.Config.Tutorial)
local TutorialProgress = require(script.Parent.Parent.Domain.TutorialProgress)
local GameEvents = require(script.Parent.GameEvents)
local PlayerService = require(script.Parent.PlayerService)
local Objective = ReplicatedStorage.Remotes.Objective

local KIT_ID = "lockpick_kit"
local END_TEXT = "Tutoriel terminé ! La ville est à toi : vole, cambriole et améliore ton matériel."

local TutorialService = {}
local kitPrice = 0

-- Les passants bougent : le client choisit lui-même le plus proche.
local function findTarget(player: Player, step: Steps.Step): Vector3?
	local character = player.Character
	local origin = if character then character:GetPivot().Position else Vector3.zero
	local best: Vector3?, bestDistance = nil, math.huge
	for _, marker in CollectionService:GetTagged("Interaction") do
		if marker:GetAttribute("Type") == step.target and (not step.inBuilding or marker:GetAttribute("BuildingId")) then
			local distance = (marker.Position - origin).Magnitude
			if distance < bestDistance then
				best, bestDistance = marker.Position, distance
			end
		end
	end
	return best
end

local function sendObjective(player: Player, index: number)
	local step = Steps[index]
	local text = step.text
	if step.goal == "kit_price" then
		text ..= ` ({PlayerService.getCash(player)}/{kitPrice} €)`
	end
	Objective:FireClient(player, { text = text, target = step.target, position = findTarget(player, step), number = index, total = #Steps })
end

local function update(player: Player, event: string?, data: { [string]: any })
	local before = PlayerService.getTutorialStep(player)
	if not before or before > #Steps then
		return
	end
	local after = TutorialProgress(Steps, before, {
		cash = PlayerService.getCash(player), kitPrice = kitPrice, ownsKit = PlayerService.owns(player, KIT_ID),
	}, event, data.buildingId ~= nil)
	if after ~= before then
		PlayerService.setTutorialStep(player, after)
	end
	if after > #Steps then
		Objective:FireClient(player, { text = END_TEXT, finished = true })
		GameEvents.fire("TutorialCompleted", player)
	elseif after ~= before or event == "PlayerReady" or Steps[after].goal == "kit_price" then
		sendObjective(player, after)
	end
end

function TutorialService.start()
	for _, product in Shop do
		if product.id == KIT_ID then
			kitPrice = product.price
		end
	end
	for _, name in { "PlayerReady", "TheftSucceeded", "SaleCompleted", "DoorUnlocked", "LootCollected" } do
		GameEvents.on(name, function(player, data)
			update(player, name, data)
		end)
	end
	GameEvents.on("StateChanged", function(player, data)
		update(player, nil, data)
	end)
end

return TutorialService
