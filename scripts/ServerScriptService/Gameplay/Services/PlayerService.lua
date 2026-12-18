--!strict
-- Possède l'état des joueurs. Seul ce service modifie argent et sacoche, côté serveur.
-- Pas encore de sauvegarde : l'état est perdu à la déconnexion (phase 2).
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Config.Balance)
local Items = require(ReplicatedStorage.Config.Items)
local PlayerState = require(script.Parent.Parent.Domain.PlayerState)
local Remotes = ReplicatedStorage.Remotes

local PlayerService = {}
local states: { [Player]: PlayerState.PlayerState } = {}

local function getState(player: Player): PlayerState.PlayerState?
	if not states[player] and player.Parent == Players then
		states[player] = PlayerState.new(Items, { capacity = Balance.SatchelCapacity, cash = Balance.StartingCash })
	end
	return states[player]
end

local function apply(player: Player, change: (PlayerState.PlayerState) -> (boolean, string?)): (boolean, string?)
	local state = getState(player)
	if not state then
		return false, "no_state"
	end
	local ok, reason = change(state)
	if ok then
		Remotes.StateChanged:FireClient(player, state:snapshot())
	end
	return ok, reason
end

function PlayerService.newTransactionId(): string
	return HttpService:GenerateGUID(false)
end

function PlayerService.addItem(player: Player, itemId: string, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:addItem(itemId, txId)
	end)
end

function PlayerService.credit(player: Player, amount: number, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:credit(amount, txId)
	end)
end

function PlayerService.debit(player: Player, amount: number, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:debit(amount, txId)
	end)
end

function PlayerService.sell(player: Player, uids: { number }, txId: string): (boolean, string?, number?)
	local total: number?
	local ok, reason = apply(player, function(state)
		local sold, why, amount = state:sell(uids, txId)
		total = amount
		return sold, why
	end)
	return ok, reason, total
end

function PlayerService.buy(player: Player, product: { id: string, price: number, capacity: number? }, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:buy(product, txId)
	end)
end

function PlayerService.canHold(player: Player, itemId: string): boolean
	local state = getState(player)
	return state ~= nil and state:canHold(itemId)
end

function PlayerService.owns(player: Player, productId: string): boolean
	local state = getState(player)
	return state ~= nil and state:owns(productId)
end

function PlayerService.hasFlag(player: Player, flag: string): boolean
	local state = getState(player)
	return state ~= nil and state:hasFlag(flag)
end

function PlayerService.setFlag(player: Player, flag: string)
	local state = getState(player)
	if state then
		state:setFlag(flag)
	end
end

function PlayerService.start()
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
	Remotes.GetState.OnServerInvoke = function(player)
		local state = getState(player)
		return if state then state:snapshot() else nil
	end
end

return PlayerService
