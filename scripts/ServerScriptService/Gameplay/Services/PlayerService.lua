--!strict
-- Possède l'état des joueurs. Seul ce service modifie argent et sacoche, côté serveur.
-- La partie est chargée à l'arrivée, puis sauvegardée régulièrement et au départ.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Config.Balance)
local Items = require(ReplicatedStorage.Config.Items)
local PlayerState = require(script.Parent.Parent.Domain.PlayerState)
local SessionStore = require(script.Parent.Parent.Domain.SessionStore)
local GameEvents = require(script.Parent.GameEvents)
local RequestGuard = require(script.Parent.RequestGuard)
local LevelCurve = require(ReplicatedStorage.Shared.LevelCurve)
local SettingsRules = require(ReplicatedStorage.Shared.SettingsRules)
local Remotes = ReplicatedStorage.Remotes

local STORE_NAME = if RunService:IsStudio() then "PlayerData_Studio" else "PlayerData"
local AUTOSAVE_SECONDS = 60
-- Dans Studio, l'accès aux API peut être coupé : inutile d'insister.
local LOAD_ATTEMPTS = if RunService:IsStudio() then 1 else 4
local RETRY_SECONDS = 3

local PlayerService = {}
local states: { [Player]: PlayerState.PlayerState } = {}

local saveable: { [Player]: boolean } = {} -- faux si le chargement a échoué : ne jamais écraser
local savingUsers: { [number]: boolean } = {}
local session: SessionStore.SessionStore? = nil

local function getState(player: Player): PlayerState.PlayerState?
	return states[player]
end

local function keyOf(userId: number): string
	return `Player_{userId}`
end

-- Renvoie (chargé, données). Attend si un autre serveur termine sa sauvegarde.
local function loadData(player: Player): (boolean, any)
	local failures = 0
	while session and player.Parent == Players and failures < LOAD_ATTEMPTS do
		local ok, status, data = pcall(session.load, session, keyOf(player.UserId), player.UserId)
		if ok and status == "ok" then
			return true, data
		elseif not ok then
			failures += 1
			warn(`[Sauvegarde] lecture {player.UserId} : {status}`)
		end
		task.wait(RETRY_SECONDS)
	end
	return false, nil
end

local function saveData(player: Player, data: any, release: boolean)
	if not session or not saveable[player] then
		return
	end
	for _ = 1, LOAD_ATTEMPTS do
		local ok, result = pcall(session.save, session, keyOf(player.UserId), player.UserId, data, release)
		if ok then
			if not result then
				warn(`[Sauvegarde] {player.UserId} : partie reprise par un autre serveur`)
			end
			return
		end
		warn(`[Sauvegarde] écriture {player.UserId} : {result}`)
		task.wait(RETRY_SECONDS)
	end
end

-- Joueur parti pendant le chargement : sans cela, sa partie resterait verrouillée 3 minutes ailleurs.
local function releaseUnused(userId: number, data: any)
	if not session or Players:GetPlayerByUserId(userId) then
		return -- déjà revenu : il utilise ce verrou
	end
	savingUsers[userId] = true
	local ok, problem = pcall(session.save, session, keyOf(userId), userId, data, true)
	savingUsers[userId] = nil
	if not ok then
		warn(`[Sauvegarde] libération {userId} : {problem}`)
	end
end

local function onPlayerAdded(player: Player)
	while savingUsers[player.UserId] do
		task.wait() -- retour rapide sur le même serveur : attendre la fin de l'écriture
	end
	local state = PlayerState.new(Items, { capacity = Balance.SatchelCapacity, cash = Balance.StartingCash })
	local loaded, data = loadData(player)
	if player.Parent ~= Players then
		if loaded then
			releaseUnused(player.UserId, data)
		end
		return
	end
	if loaded and data then
		local ok, problem = pcall(state.restore, state, data)
		if not ok then
			warn(`[Sauvegarde] {player.UserId} : {problem}`)
			loaded = false
			state = PlayerState.new(Items, { capacity = Balance.SatchelCapacity, cash = Balance.StartingCash })
		end
	end
	saveable[player] = loaded
	states[player] = state
	if not loaded then
		Remotes.Notify:FireClient(player, "Sauvegarde indisponible : cette partie ne sera pas gardée.")
	end
	Remotes.StateChanged:FireClient(player, state:snapshot())
	GameEvents.fire("PlayerReady", player)
end

local function onPlayerRemoving(player: Player)
	local state = states[player]
	if not state then
		return
	end
	states[player] = nil
	savingUsers[player.UserId] = true
	saveData(player, state:export(), true)
	savingUsers[player.UserId] = nil
	saveable[player] = nil
end

local function apply(player: Player, change: (PlayerState.PlayerState) -> (boolean, string?)): (boolean, string?)
	local state = getState(player)
	if not state then
		return false, "no_state"
	end
	local ok, reason = change(state)
	if ok then
		Remotes.StateChanged:FireClient(player, state:snapshot())
		GameEvents.fire("StateChanged", player)
	end
	return ok, reason
end

-- Repart de zéro. Réservé à Studio : efface la sauvegarde de test du joueur.
function PlayerService.reset(player: Player)
	assert(RunService:IsStudio(), "réservé à Studio")
	if states[player] then
		local state = PlayerState.new(Items, { capacity = Balance.SatchelCapacity, cash = Balance.StartingCash })
		state:setSettings(states[player]:getSettings()) -- l'accessibilité ne se perd pas
		states[player] = state
		Remotes.StateChanged:FireClient(player, state:snapshot())
		GameEvents.fire("PlayerReady", player)
	end
end

function PlayerService.newTransactionId(): string
	return HttpService:GenerateGUID(false)
end

function PlayerService.addItem(player: Player, itemId: string, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:addItem(itemId, txId)
	end)
end

-- Renvoie l'identifiant de l'objet retiré, ou nil s'il n'est plus dans la sacoche.
function PlayerService.removeItem(player: Player, uid: number): string?
	local itemId: string?
	apply(player, function(state)
		itemId = state:removeItem(uid)
		return itemId ~= nil
	end)
	return itemId
end

function PlayerService.credit(player: Player, amount: number, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:credit(amount, txId)
	end)
end

function PlayerService.addXp(player: Player, amount: number, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:addXp(amount, txId)
	end)
end

function PlayerService.getLevel(player: Player): number
	local state = getState(player)
	return if state then (LevelCurve.fromXp(state:getXp())) else 1
end

function PlayerService.debit(player: Player, amount: number, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:debit(amount, txId)
	end)
end

function PlayerService.deposit(player: Player, amount: number, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:deposit(amount, txId)
	end)
end

function PlayerService.withdraw(player: Player, amount: number, txId: string): (boolean, string?)
	return apply(player, function(state)
		return state:withdraw(amount, txId)
	end)
end

function PlayerService.getBank(player: Player): number
	local state = getState(player)
	return if state then state:getBank() else 0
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

function PlayerService.arrest(player: Player, cashShare: number, jailSeconds: number, txId: string): (boolean, string?, number?)
	local lost: number?
	local ok, reason = apply(player, function(state)
		local done, why, amount = state:arrest(cashShare, jailSeconds, txId)
		lost = amount
		return done, why
	end)
	return ok, reason, lost
end

function PlayerService.confiscate(player: Player, fine: number): (number, number)
	local seized, paid = 0, 0
	apply(player, function(state)
		seized, paid = state:confiscate(fine)
		return seized > 0
	end)
	return seized, paid
end

function PlayerService.getJailSeconds(player: Player): number
	local state = getState(player)
	return if state then state:getJailSeconds() else 0
end

function PlayerService.setJailSeconds(player: Player, seconds: number)
	local state = getState(player)
	if state then
		state:setJailSeconds(seconds)
	end
end

function PlayerService.getLootValue(player: Player): number
	local state = getState(player)
	return if state then state:getLootValue() else 0
end

function PlayerService.isSatchelFull(player: Player): boolean
	local state = getState(player)
	return state ~= nil and state:isFull()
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

function PlayerService.isReady(player: Player): boolean
	return states[player] ~= nil
end

function PlayerService.getCash(player: Player): number
	local state = getState(player)
	return if state then state:getCash() else 0
end

function PlayerService.hasAssist(player: Player): boolean
	local state = getState(player)
	return state ~= nil and state:getSettings().assist == true
end

function PlayerService.getTutorialStep(player: Player): number?
	local state = getState(player)
	return if state then state:getTutorialStep() else nil
end

function PlayerService.setTutorialStep(player: Player, step: number)
	local state = getState(player)
	if state then
		state:setTutorialStep(step)
	end
end

-- À appeler après l'enregistrement des écouteurs de GameEvents.
function PlayerService.start()
	local ok, store = pcall(DataStoreService.GetDataStore, DataStoreService, STORE_NAME)
	if ok then
		session = SessionStore.new(store :: any, HttpService:GenerateGUID(false), os.time)
	else
		warn(`[Sauvegarde] indisponible : {store}`)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	task.spawn(function()
		while task.wait(AUTOSAVE_SECONDS) do
			for player, state in table.clone(states) do
				task.spawn(saveData, player, state:export(), false)
			end
		end
	end)
	game:BindToClose(function()
		for _, player in Players:GetPlayers() do
			task.spawn(onPlayerRemoving, player)
		end
		while next(savingUsers) do
			task.wait()
		end
	end)
	Remotes.SaveSettings.OnServerEvent:Connect(function(player: Player, raw: unknown)
		if not RequestGuard.allow(player, "SaveSettings") then
			return
		end
		apply(player, function(state)
			state:setSettings(SettingsRules.clean(raw))
			return true
		end)
	end)
	Remotes.GetState.OnServerInvoke = function(player)
		local state = getState(player)
		return if state and RequestGuard.allow(player, "GetState") then state:snapshot() else nil
	end
end

return PlayerService
