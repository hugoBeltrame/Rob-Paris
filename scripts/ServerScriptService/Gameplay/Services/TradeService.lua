--!strict
-- Vente au receleur et achats en boutique. Le joueur doit rester près du vendeur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InteractionConfig = require(ReplicatedStorage.Config.Interaction)
local Shop = require(ReplicatedStorage.Config.Shop)
local GameEvents = require(script.Parent.GameEvents)
local PlayerService = require(script.Parent.PlayerService)
local Remotes = ReplicatedStorage.Remotes

local MAX_DISTANCE = InteractionConfig.MaxDistance + InteractionConfig.DistanceTolerance
local MAX_UIDS = 100
local MESSAGES: { [string]: string } = {
	insufficient_cash = "Pas assez d'argent.",
	already_owned = "Tu possèdes déjà cet article.",
	missing_item = "Cet objet n'est plus dans ta sacoche.",
}

local TradeService = {}
local current: { [Player]: BasePart } = {}

local function readUids(value: unknown): { number }?
	if type(value) ~= "table" or #value == 0 or #value > MAX_UIDS then
		return nil
	end
	local uids = {}
	for _, uid in value :: { unknown } do
		if type(uid) ~= "number" then
			return nil
		end
		table.insert(uids, uid)
	end
	return uids
end

local function trade(player: Player, argument: unknown): (boolean, string)
	local marker = current[player]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not marker or not character or not humanoid or humanoid.Health <= 0
		or (character:GetPivot().Position - marker.Position).Magnitude > MAX_DISTANCE then
		return false, "Tu es trop loin du vendeur."
	end
	local txId = PlayerService.newTransactionId()
	if marker:GetAttribute("Type") == "fence" then
		local uids = readUids(argument)
		if not uids then
			return false, "Rien à vendre."
		end
		local ok, reason, total = PlayerService.sell(player, uids, txId)
		if ok then
			GameEvents.fire("SaleCompleted", player, { total = total })
		end
		return ok, if ok then `+ {total} €` else MESSAGES[reason or ""] or "Vente impossible."
	end
	for _, product in Shop do
		if product.id == argument then
			local ok, reason = PlayerService.buy(player, product, txId)
			return ok, if ok then `Acheté : {product.name}` else MESSAGES[reason or ""] or "Achat impossible."
		end
	end
	return false, "Article inconnu."
end

function TradeService.open(player: Player, marker: BasePart): string?
	current[player] = marker
	Remotes.OpenTrade:FireClient(player, marker:GetAttribute("Type"), marker.Position, MAX_DISTANCE)
	return nil
end

function TradeService.start()
	Remotes.Trade.OnServerInvoke = trade
	Players.PlayerRemoving:Connect(function(player)
		current[player] = nil
	end)
end

return TradeService
