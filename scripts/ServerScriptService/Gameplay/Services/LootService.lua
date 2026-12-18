--!strict
-- Conteneurs à fouiller. Butin partagé avec réapparition en attendant la décision H5.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Config.Balance)
local Items = require(ReplicatedStorage.Config.Items)
local LootTables = require(ReplicatedStorage.Config.LootTables)
local LootRoller = require(script.Parent.Parent.Domain.LootRoller)
local GameEvents = require(script.Parent.GameEvents)
local InteractionService = require(script.Parent.InteractionService)
local PlayerService = require(script.Parent.PlayerService)
local findGround = require(script.Parent.findGround)

local LootService = {}
local random = Random.new()
local emptyUntil: { [BasePart]: number } = {}
-- Le tirage est gardé si la sacoche est pleine, pour ne pas pouvoir relancer le hasard.
local pending: { [BasePart]: string } = {}

local function search(player: Player, marker: BasePart): string?
	if emptyUntil[marker] and os.clock() < emptyUntil[marker] then
		return `C'est vide. Reviens dans {math.ceil(emptyUntil[marker] - os.clock())} s.`
	end
	local tableId = (marker:GetAttribute("LootTable") :: string?) or "default_container"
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

-- Objet posé : il disparaît une fois pris, puis revient.
local function take(player: Player, item: BasePart): string?
	local message = search(player, item)
	if emptyUntil[item] and os.clock() < emptyUntil[item] then
		item.Transparency = 1
		InteractionService.setEnabled(item, false)
		task.delay(Balance.LootContainerRefillSeconds, function()
			item.Transparency = 0
			InteractionService.setEnabled(item, true)
		end)
	end
	return message
end

-- Forme provisoire, en attendant les vrais objets.
local function createItem(marker: BasePart, folder: Folder)
	local item = Instance.new("Part")
	item.Name = marker.Name
	item.Size = Vector3.new(1, 0.7, 1)
	item.Color = Color3.fromRGB(225, 180, 70)
	item.Anchored = true
	item.CanCollide = false
	item.CFrame = marker.CFrame.Rotation + findGround(marker.Position) + Vector3.new(0, 0.35, 0)
	for name, value in marker:GetAttributes() do
		item:SetAttribute(name, value)
	end
	item:SetAttribute("Type", "loot_item")
	item.Parent = folder
	InteractionService.addMarker(item)
end

function LootService.start()
	InteractionService.registerHandler("loot_container", search)
	InteractionService.registerHandler("loot_item", take)
	local folder = Instance.new("Folder")
	folder.Name = "LootItems"
	folder.Parent = Workspace
	for _, marker in CollectionService:GetTagged("LootSpawn") do
		if LootTables[marker:GetAttribute("LootTable")] then
			createItem(marker, folder)
		else
			warn(`[Butin] {marker:GetFullName()} : LootTable inconnue`)
		end
	end
end

return LootService
