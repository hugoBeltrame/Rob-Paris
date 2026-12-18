--!strict
-- Conteneurs à fouiller. Butin partagé avec réapparition en attendant la décision H5.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Config.Balance)
local Items = require(ReplicatedStorage.Config.Items)
local LootTables = require(ReplicatedStorage.Config.LootTables)
local LootRoller = require(script.Parent.Parent.Domain.LootRoller)
local GameEvents = require(script.Parent.GameEvents)
local PlayerService = require(script.Parent.PlayerService)

local LootService = {}
local random = Random.new()
local emptyUntil: { [BasePart]: number } = {}
-- Le tirage est gardé si la sacoche est pleine, pour ne pas pouvoir relancer le hasard.
local pending: { [BasePart]: string } = {}

function LootService.search(player: Player, marker: BasePart): string?
	if emptyUntil[marker] and os.clock() < emptyUntil[marker] then
		return "C'est vide. Reviens plus tard."
	end
	local tableId = marker:GetAttribute("LootTable") :: string
	local entries = LootTables[tableId]
	assert(entries, `table de butin inconnue : {tableId}`)

	local itemId = pending[marker] or LootRoller(entries, random:NextNumber())
	local ok, reason = PlayerService.addItem(player, itemId, PlayerService.newTransactionId())
	if ok then
		pending[marker] = nil
		emptyUntil[marker] = os.clock() + Balance.LootContainerRefillSeconds
		GameEvents.fire("LootCollected", player, { itemId = itemId, buildingId = marker:GetAttribute("BuildingId") })
		return `+ {Items[itemId].name}`
	end
	pending[marker] = itemId
	if reason == "full" then
		return `Pas assez de place pour : {Items[itemId].name}`
	end
	error(`ajout refusé : {reason}`)
end

return LootService
