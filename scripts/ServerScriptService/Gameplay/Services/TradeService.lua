--!strict
-- Vente au receleur, achats en boutique et menus simples (métro…).
-- Le joueur doit rester près du marqueur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InteractionConfig = require(ReplicatedStorage.Config.Interaction)
local Shop = require(ReplicatedStorage.Config.Shop)
local GameEvents = require(script.Parent.GameEvents)
local PlayerService = require(script.Parent.PlayerService)
local RequestGuard = require(script.Parent.RequestGuard)
local Remotes = ReplicatedStorage.Remotes

local MAX_DISTANCE = InteractionConfig.MaxDistance + InteractionConfig.DistanceTolerance
local MAX_UIDS = 100
local MESSAGES: { [string]: string } = {
	insufficient_cash = "Pas assez d'argent.",
	already_owned = "Tu possèdes déjà cet article.",
	no_gain = "Ta sacoche est déjà plus grande.",
	missing_item = "Cet objet n'est plus dans ta sacoche.",
}

-- detail : deuxième ligne plus petite. other : second bouton. muted : ligne grisée.
-- focus : la liste s'ouvre à cette hauteur.
export type Row = { text: string, detail: string?, button: string?, argument: any, other: { button: string, argument: any }?, muted: boolean?, focus: boolean? }
-- Avec tabs, chaque onglet a ses propres lignes et rows reste vide.
export type Menu = { title: string, rows: { Row }, empty: string, tabs: { { text: string, color: Color3, rows: { Row } } }?, note: string? }
type Build = (player: Player, marker: BasePart) -> Menu
-- Peut renvoyer un menu à jour, affiché à la place de l'ancien.
type Act = (player: Player, marker: BasePart, argument: unknown) -> (boolean, string, Menu?)

local TradeService = {}
local menus: { [string]: { build: Build, act: Act } } = {}
local current: { [Player]: BasePart } = {}

local function readUids(value: unknown): { number }?
	if type(value) ~= "table" or #value == 0 or #value > MAX_UIDS then
		return nil
	end
	local uids = {}
	for _, uid in value :: { unknown } do
		if type(uid) ~= "number" or uid ~= uid then
			return nil
		end
		table.insert(uids, uid)
	end
	return uids
end

function TradeService.isNear(player: Player, marker: BasePart): boolean
	local character = player.Character
	return character ~= nil and (character:GetPivot().Position - marker.Position).Magnitude <= MAX_DISTANCE
end

local function trade(player: Player, argument: unknown): (boolean, string, Menu?)
	if not RequestGuard.allow(player, "Trade") then
		return false, "Attends un instant."
	end
	local marker = current[player]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not marker or not humanoid or humanoid.Health <= 0 or not TradeService.isNear(player, marker) then
		return false, "Tu es trop loin."
	end
	local menu = menus[marker:GetAttribute("Type") :: string]
	if menu then
		return menu.act(player, marker, argument)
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
			if product.minLevel and PlayerService.getLevel(player) < product.minLevel then
				return false, `Niveau {product.minLevel} requis.`
			end
			local ok, reason = PlayerService.buy(player, product, txId)
			return ok, if ok then `Acheté : {product.name}` else MESSAGES[reason or ""] or "Achat impossible."
		end
	end
	return false, "Article inconnu."
end

function TradeService.open(player: Player, marker: BasePart): string?
	current[player] = marker
	local interactionType = marker:GetAttribute("Type") :: string
	local menu = menus[interactionType]
	Remotes.OpenTrade:FireClient(player, interactionType, marker.Position, MAX_DISTANCE, if menu then menu.build(player, marker) else nil)
	return nil
end

function TradeService.registerMenu(interactionType: string, build: Build, act: Act)
	assert(not menus[interactionType], `menu "{interactionType}" déjà enregistré`)
	menus[interactionType] = { build = build, act = act }
end

function TradeService.start()
	Remotes.Trade.OnServerInvoke = trade
	Players.PlayerRemoving:Connect(function(player)
		current[player] = nil
	end)
end

return TradeService
