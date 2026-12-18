--!strict
-- Distributeurs (atm) : dépôt et retrait entre l'argent liquide et l'argent sécurisé.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config.Bank)
local InteractionService = require(script.Parent.InteractionService)
local PlayerService = require(script.Parent.PlayerService)
local TradeService = require(script.Parent.TradeService)

local BankService = {}

local function addRows(rows: { any }, verb: string, kind: string, balance: number)
	if balance == 0 then
		return
	end
	table.insert(rows, { text = `{verb} tout`, button = `{balance} €`, argument = `{kind}:all` })
	for _, amount in Config.Amounts do
		if amount < balance then
			table.insert(rows, { text = verb, button = `{amount} €`, argument = `{kind}:{amount}` })
		end
	end
end

local function buildMenu(player: Player, _marker: BasePart): TradeService.Menu
	local cash, bank = PlayerService.getCash(player), PlayerService.getBank(player)
	local rows = {}
	addRows(rows, "Déposer", "deposit", cash)
	addRows(rows, "Retirer", "withdraw", bank)
	return { title = `Liquide {cash} € · Banque {bank} €`, rows = rows, empty = "Tu n'as pas d'argent à déposer." }
end

local function act(player: Player, marker: BasePart, argument: unknown): (boolean, string, TradeService.Menu?)
	local kind, text = string.match(if type(argument) == "string" then argument else "", "^(%a+):(%w+)$")
	local deposit = kind == "deposit"
	if not deposit and kind ~= "withdraw" then
		return false, "Opération inconnue."
	end
	local balance = if deposit then PlayerService.getCash(player) else PlayerService.getBank(player)
	local amount = if text == "all" then balance else tonumber(text) or 0
	local txId = PlayerService.newTransactionId()
	local ok, reason
	if deposit then
		ok, reason = PlayerService.deposit(player, amount, txId)
	else
		ok, reason = PlayerService.withdraw(player, amount, txId)
	end
	local message = if ok then `{if deposit then "Déposé" else "Retiré"} : {amount} €`
		elseif reason == "insufficient_cash" or reason == "insufficient_bank" then "Solde insuffisant."
		else "Montant invalide."
	return ok, message, buildMenu(player, marker)
end

function BankService.start()
	TradeService.registerMenu("atm", buildMenu, act)
	InteractionService.registerHandler("atm", TradeService.open)
end

return BankService
