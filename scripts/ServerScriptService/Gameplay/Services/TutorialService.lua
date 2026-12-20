--!strict
-- Suit le tutoriel de chaque joueur et envoie l'objectif en cours à son écran.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shop = require(ReplicatedStorage.Config.Shop)
local Tutorial = require(ReplicatedStorage.Config.Tutorial)
local TutorialObjective = require(script.Parent.Parent.Domain.TutorialObjective)
local TutorialProgress = require(script.Parent.Parent.Domain.TutorialProgress)
local Equipment = require(script.Parent.Parent.Domain.Equipment)
local GameEvents = require(script.Parent.GameEvents)
local JailService = require(script.Parent.JailService)
local PlayerService = require(script.Parent.PlayerService)
local Objective = ReplicatedStorage.Remotes.Objective

local KIT_ID = "lockpick_kit" -- le moins cher : c'est lui que le tutoriel fait acheter
local REFRESH_SECONDS = 2 -- le lieu le plus proche change après une prison, un métro ou une réapparition
local Steps = Tutorial.Steps

local TutorialService = {}
local kitPrice = 0
local earnStep = Steps[1]
local lastText: { [Player]: string } = {}
local lastStep: { [Player]: number } = {}
local lastPosition: { [Player]: Vector3? } = {}
local lastTip: { [Player]: number } = {} -- dernière étape dont le conseil a été montré
local pending: { [Player]: boolean } = {}

-- Les passants bougent : le client choisit lui-même le plus proche.
local function findTarget(player: Player, objective: TutorialObjective.Objective): Vector3?
	local character = player.Character
	if not character then
		return nil -- la cible sera envoyée au prochain rafraîchissement
	end
	local origin = character:GetPivot().Position
	local best: Vector3?, bestDistance = nil, math.huge
	for _, marker in CollectionService:GetTagged("Interaction") do
		if marker:GetAttribute("Type") == objective.target and marker:IsDescendantOf(Workspace)
			and (not objective.inBuilding or marker:GetAttribute("BuildingId")) then
			local distance = (marker.Position - origin).Magnitude
			if distance < bestDistance then
				best, bestDistance = marker.Position, distance
			end
		end
	end
	return best
end

-- N'envoie que ce qui change. Une action produit plusieurs événements : on attend le dernier.
local function sendSoon(player: Player)
	if pending[player] then
		return
	end
	pending[player] = true
	task.defer(function()
		pending[player] = nil
		local index = PlayerService.getTutorialStep(player)
		if not index or index > #Steps or player.Parent ~= Players then
			return
		end
		local jailed = JailService.isJailed(player) or PlayerService.getJailSeconds(player) > 0
		local objective = TutorialObjective(Steps[index], earnStep, Tutorial, {
			cash = PlayerService.getCash(player), kitPrice = kitPrice,
			lootValue = PlayerService.getLootValue(player), satchelFull = PlayerService.isSatchelFull(player),
			jailed = jailed,
		})
		local isNewStep = lastStep[player] ~= index
		local position = findTarget(player, objective)
		if not isNewStep and lastText[player] == objective.text and lastPosition[player] == position then
			return
		end
		lastStep[player], lastText[player], lastPosition[player] = index, objective.text, position
		-- En prison, le conseil attend la sortie.
		local tip = if not jailed and lastTip[player] ~= index then Steps[index].tip else nil
		if not jailed then
			lastTip[player] = index
		end
		Objective:FireClient(player, {
			text = objective.text, target = objective.target, position = position,
			number = index, total = #Steps, tips = if tip then { tip } else nil,
		})
	end)
end

local function update(player: Player, event: string?, data: { [string]: any })
	local before = PlayerService.getTutorialStep(player)
	if not before or before > #Steps then
		return
	end
	local after = TutorialProgress(Steps, before, {
		cash = PlayerService.getCash(player), kitPrice = kitPrice, ownsKit = Equipment.lockWidth(Shop, function(id)
			return PlayerService.owns(player, id)
		end) ~= nil,
	}, event, data.buildingId ~= nil)
	if after ~= before then
		PlayerService.setTutorialStep(player, after)
	end
	if after > #Steps then
		Objective:FireClient(player, { text = Tutorial.EndText, finished = true, tips = Tutorial.EndTips })
		GameEvents.fire("TutorialCompleted", player)
	else
		sendSoon(player)
	end
end

function TutorialService.start()
	for _, product in Shop do
		if product.id == KIT_ID then
			kitPrice = product.price
		end
	end
	for _, step in Steps do
		if step.goal == "kit_price" then
			earnStep = step
		end
	end
	GameEvents.on("PlayerReady", function(player, data)
		lastStep[player], lastText[player], lastTip[player] = nil, nil, nil -- arrivée ou nouvelle partie : tout renvoyer
		update(player, nil, data)
	end)
	for _, name in { "TheftSucceeded", "SaleCompleted", "DoorUnlocked", "LootCollected" } do
		GameEvents.on(name, function(player, data)
			update(player, name, data)
		end)
	end
	GameEvents.on("StateChanged", function(player, data)
		update(player, nil, data)
	end)
	Players.PlayerRemoving:Connect(function(player)
		lastStep[player], lastText[player], lastPosition[player], lastTip[player] = nil, nil, nil, nil
	end)
	task.spawn(function()
		while task.wait(REFRESH_SECONDS) do
			for _, player in Players:GetPlayers() do
				sendSoon(player)
			end
		end
	end)
end

return TutorialService
