--!strict
-- Trajets en métro entre les stations (MetroStation) depuis les portiques (metro_gate).
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config.Metro)
local NetworkConfig = require(ReplicatedStorage.Config.MetroLines)
local MetroNetwork = require(script.Parent.Parent.Domain.MetroNetwork)
local StationCheck = require(script.Parent.Parent.Domain.StationCheck)
local GameEvents = require(script.Parent.GameEvents)
local InteractionService = require(script.Parent.InteractionService)
local PlayerService = require(script.Parent.PlayerService)
local PoliceService = require(script.Parent.PoliceService)
local TradeService = require(script.Parent.TradeService)
local WantedService = require(script.Parent.WantedService)
local findGround = require(script.Parent.findGround)
local Notify = ReplicatedStorage.Remotes.Notify

type Station = { id: string, name: string, arrivalSpawnId: string }

local MetroService = {}
local stations: { [string]: Station } = {} -- ouvertes : marqueur posé et point d'arrivée connu
local lines: { MetroNetwork.Line } = NetworkConfig.Lines
local arrivals: { [string]: BasePart } = {}
local travelling: { [Player]: boolean } = {}
local lastTravel: { [Player]: number } = {}
local lastCheck: { [Player]: number } = {}
local checks: { [Player]: BasePart } = {} -- contrôle en attente d'une réponse, et son portique
local random = Random.new()

local function refusal(player: Player): string?
	if PoliceService.isChased(player) then
		return "Un policier te poursuit : sème-le d'abord."
	elseif WantedService.getLevel(player) > Config.MaxWantedLevel then
		return "Trop de police : sème-la avant de prendre le métro."
	end
	return nil
end

function MetroService.isChecked(player: Player): boolean
	return checks[player] ~= nil
end

local function refuseCheck(player: Player)
	checks[player] = nil
	if not PoliceService.witness(player, "check_refused") then
		GameEvents.fire("CrimeReported", player, { kind = "check_refused" }) -- déjà hors de vue
	end
	Notify:FireClient(player, "Tu fuis le contrôle : la police te poursuit !")
end

-- S'éloigner ou ne pas répondre revient à refuser. Mort, départ et arrestation annulent le contrôle.
local function watchCheck(player: Player, gate: BasePart)
	local character, started = player.Character, os.clock()
	while checks[player] == gate do
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if player.Parent ~= Players or player.Character ~= character or not humanoid or humanoid.Health <= 0
			or PlayerService.getJailSeconds(player) > 0 then
			checks[player] = nil
			return
		elseif not TradeService.isNear(player, gate) or os.clock() - started > Config.CheckSeconds then
			refuseCheck(player)
			return
		end
		task.wait(0.2)
	end
end

local function open(player: Player, gate: BasePart): string?
	local refused = refusal(player)
	if refused then
		return refused
	end
	if not checks[player] and StationCheck({
		hasGuard = PoliceService.hasGuard(player), wanted = WantedService.getLevel(player) > 0,
		now = os.clock(), lastCheck = lastCheck[player], roll = random:NextNumber(),
	}, Config) then
		lastCheck[player] = os.clock()
		checks[player] = gate
		task.spawn(watchCheck, player, gate)
	end
	return TradeService.open(player, gate)
end

local function describeRoute(legs: { MetroNetwork.Leg }): string
	local text = `Ligne {legs[1].line}`
	for index = 2, #legs do
		text ..= `, puis {legs[index].line} à {NetworkConfig.Stations[legs[index - 1].to]}`
	end
	return text
end

local function stationRow(fromId: string, id: string, lineId: string): TradeService.Row
	local others = {}
	for _, other in MetroNetwork.linesAt(lines, id) do
		if other ~= lineId then
			table.insert(others, other)
		end
	end
	local change = if #others > 0 then ` · Correspondance {table.concat(others, ", ")}` else ""
	local name = NetworkConfig.Stations[id]
	if id == fromId then
		return { text = name, detail = "Tu es ici" .. change, focus = true }
	end
	local legs = MetroNetwork.route(lines, fromId, id)
	if not stations[id] or not legs then
		return { text = name, detail = "Bientôt disponible" .. change, muted = true }
	end
	return {
		text = name, detail = describeRoute(legs) .. change,
		button = `Payer {Config.Fare} €`, argument = `pay:{id}`, other = { button = "Frauder", argument = `fraud:{id}` },
	}
end

local function buildMenu(player: Player, gate: BasePart): TradeService.Menu
	if checks[player] then
		return {
			title = "Contrôle de police",
			rows = {
				{ text = `Accepter : ton butin est saisi, avec {Config.CheckFine} € d'amende au plus. Sans butin, tu passes.`, button = "Accepter", argument = "check:accept" },
				{ text = "Courir, ou t'éloigner : la police te poursuit.", button = "Courir", argument = "check:run" },
			},
			empty = "",
		}
	end
	local stationId = gate:GetAttribute("StationId") :: string
	local here = stations[stationId]
	if not here then
		return { title = "Métro", rows = {}, empty = "Cette station est fermée pour l'instant." }
	end
	local tabs = {}
	-- Les lignes de cette station d'abord, puis les autres.
	for _, atStation in { true, false } do
		for _, line in lines do
			if (table.find(line.stations, stationId) ~= nil) == atStation then
				local rows = {}
				for _, id in line.stations do
					table.insert(rows, stationRow(stationId, id, line.id))
				end
				table.insert(tabs, { text = line.id, color = line.color, rows = rows })
			end
		end
	end
	return { title = here.name, rows = {}, empty = "", tabs = tabs, note = `Ticket : {Config.Fare} €, correspondances comprises.` }
end

local function answerCheck(player: Player, gate: BasePart, argument: unknown): (boolean, string, TradeService.Menu?)
	if argument == "check:run" then
		refuseCheck(player)
		return false, "Cours !"
	elseif argument ~= "check:accept" then
		return false, "Réponds d'abord au contrôle."
	end
	checks[player] = nil
	local seized, paid = PlayerService.confiscate(player, Config.CheckFine)
	local text = if seized > 0 then `Butin saisi, amende de {paid} €.` else "Rien à signaler. Bon voyage !"
	return true, text, buildMenu(player, gate)
end

local function travel(player: Player, gate: BasePart, argument: unknown): (boolean, string, TradeService.Menu?)
	if checks[player] then
		return answerCheck(player, gate, argument)
	end
	local mode, stationId = string.match(if type(argument) == "string" then argument else "", "^(%a+):(.+)$")
	if mode ~= "pay" and mode ~= "fraud" then
		return false, "Choix inconnu."
	end
	local fromId = gate:GetAttribute("StationId") :: string
	local destination = if stations[fromId] and MetroNetwork.route(lines, fromId, stationId) then stations[stationId] else nil
	local refused = refusal(player)
	if not destination then
		return false, "Station inconnue."
	elseif refused then
		return false, refused
	elseif travelling[player] or (lastTravel[player] and os.clock() - lastTravel[player] < Config.CooldownSeconds) then
		return false, "Attends un instant."
	elseif mode == "pay" and PlayerService.getCash(player) < Config.Fare then
		return false, "Pas assez d'argent liquide."
	elseif mode == "fraud" and PoliceService.witness(player, "metro_fraud") then
		return false, "Un policier t'a vu frauder : fuis !"
	end

	travelling[player] = true
	local character = player.Character :: Model
	local arrival = arrivals[destination.arrivalSpawnId]
	local ground = findGround(arrival.Position)
	pcall(function()
		player:RequestStreamAroundAsync(ground, Config.StreamTimeoutSeconds)
	end)
	travelling[player] = nil
	-- Le joueur a pu mourir, partir ou s'éloigner pendant l'attente.
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if player.Character ~= character or not humanoid or humanoid.Health <= 0 or not TradeService.isNear(player, gate) then
		return false, "Trajet annulé."
	end
	refused = refusal(player) -- une poursuite a pu commencer entre-temps
	if refused then
		return false, refused
	end
	-- Le ticket n'est débité qu'au moment du départ.
	if mode == "pay" and not PlayerService.debit(player, Config.Fare, PlayerService.newTransactionId()) then
		return false, "Pas assez d'argent liquide."
	end
	lastTravel[player] = os.clock()
	character:PivotTo(CFrame.lookAlong(ground + Vector3.new(0, 3, 0), arrival.CFrame.LookVector))
	GameEvents.fire("MetroTravelCompleted", player, { stationId = destination.id })
	Notify:FireClient(player, `Arrivée : {destination.name}`)
	return true, ""
end

function MetroService.start()
	for _, marker in CollectionService:GetTagged("Spawn") do
		arrivals[marker:GetAttribute("Id")] = marker
	end
	for _, marker in CollectionService:GetTagged("MetroStation") do
		local id, arrivalSpawnId = marker:GetAttribute("Id") :: string, marker:GetAttribute("ArrivalSpawnId") :: string
		local expected = table.concat(MetroNetwork.linesAt(lines, id), ",")
		if not NetworkConfig.Stations[id] then
			warn(`[Métro] {marker:GetFullName()} : "{id}" absent de Config.MetroLines`)
		elseif not arrivals[arrivalSpawnId] then
			warn(`[Métro] {marker:GetFullName()} : ArrivalSpawnId inconnu`)
		else
			if marker:GetAttribute("Lines") ~= expected then
				warn(`[Métro] {marker:GetFullName()} : Lines devrait être "{expected}"`)
			end
			stations[id] = { id = id, name = NetworkConfig.Stations[id], arrivalSpawnId = arrivalSpawnId }
		end
	end
	TradeService.registerMenu("metro_gate", buildMenu, travel)
	InteractionService.registerHandler("metro_gate", open)
	Players.PlayerRemoving:Connect(function(player)
		travelling[player] = nil
		lastTravel[player] = nil
		lastCheck[player] = nil
		checks[player] = nil
	end)
end

return MetroService
