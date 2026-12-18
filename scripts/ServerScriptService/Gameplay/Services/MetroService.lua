--!strict
-- Trajets en métro entre les stations (MetroStation) depuis les portiques (metro_gate).
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config.Metro)
local MetroNetwork = require(script.Parent.Parent.Domain.MetroNetwork)
local GameEvents = require(script.Parent.GameEvents)
local InteractionService = require(script.Parent.InteractionService)
local TradeService = require(script.Parent.TradeService)
local findGround = require(script.Parent.findGround)
local Notify = ReplicatedStorage.Remotes.Notify

local MetroService = {}
local stations: { [string]: MetroNetwork.Station } = {}
local arrivals: { [string]: BasePart } = {}
local travelling: { [Player]: boolean } = {}
local lastTravel: { [Player]: number } = {}

local function open(player: Player, gate: BasePart): string?
	if ((player:GetAttribute("Wanted") :: number?) or 0) > Config.MaxWantedLevel then
		return "Trop de police : sème-la avant de prendre le métro."
	end
	return TradeService.open(player, gate)
end

local function buildMenu(_player: Player, gate: BasePart): TradeService.Menu
	local stationId = gate:GetAttribute("StationId") :: string
	local rows = {}
	for _, destination in MetroNetwork.destinations(stations, stationId) do
		local route = if destination.directLine then `ligne {destination.directLine}` else "correspondance"
		table.insert(rows, { text = `{destination.station.name} ({route})`, button = "Y aller", argument = destination.station.id })
	end
	return { title = stations[stationId].name, rows = rows, empty = "Aucune autre station ouverte." }
end

local function travel(player: Player, gate: BasePart, argument: unknown): (boolean, string)
	local destination: MetroNetwork.Station?
	for _, candidate in MetroNetwork.destinations(stations, gate:GetAttribute("StationId") :: string) do
		if candidate.station.id == argument then
			destination = candidate.station
		end
	end
	if not destination then
		return false, "Station inconnue."
	elseif ((player:GetAttribute("Wanted") :: number?) or 0) > Config.MaxWantedLevel then
		return false, "Trop de police : sème-la d'abord."
	elseif travelling[player] or (lastTravel[player] and os.clock() - lastTravel[player] < Config.CooldownSeconds) then
		return false, "Attends un instant."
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
		if arrivals[arrivalSpawnId] then
			stations[id] = {
				id = id, name = marker:GetAttribute("DisplayName") :: string,
				lines = string.split(marker:GetAttribute("Lines") :: string, ","), arrivalSpawnId = arrivalSpawnId,
			}
		else
			warn(`[Métro] {marker:GetFullName()} : ArrivalSpawnId inconnu`)
		end
	end
	TradeService.registerMenu("metro_gate", buildMenu, travel)
	InteractionService.registerHandler("metro_gate", open)
	Players.PlayerRemoving:Connect(function(player)
		travelling[player] = nil
		lastTravel[player] = nil
	end)
end

return MetroService
