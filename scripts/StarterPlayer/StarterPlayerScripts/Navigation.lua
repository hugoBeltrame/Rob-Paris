--!strict
-- Destination du GPS et trajet en cours, partagés par la mini-carte et l'objectif (client).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RouteGraph = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RouteGraph"))

local REFRESH_SECONDS = 0.5
local REFRESH_DISTANCE = 4
local REACHED_DISTANCE = 15 -- point du trajet considéré comme atteint

local Navigation = {
	graph = nil :: RouteGraph.Graph?,
	target = nil :: Vector2?, -- destination choisie, sinon objectif
	destinationName = nil :: string?,
	route = {} :: { Vector2 },
	version = 0, -- change à chaque nouveau trajet
}
local computedFrom: Vector2? = nil
local objective: Vector2?, destination: Vector2? = nil, nil

function Navigation.getPosition(): Vector2?
	local character = Players.LocalPlayer.Character
	local position = character and character:GetPivot().Position
	return if position then Vector2.new(position.X, position.Z) else nil
end

local function refresh(force: boolean)
	local target, from = Navigation.target, Navigation.getPosition()
	if not target then
		if #Navigation.route > 0 then
			Navigation.route = {}
			Navigation.version += 1
		end
		return
	elseif not from or (not force and computedFrom and (computedFrom - from).Magnitude < REFRESH_DISTANCE) then
		return
	end
	computedFrom = from
	Navigation.route = if Navigation.graph then RouteGraph.route(Navigation.graph, from, target) else { from, target }
	Navigation.version += 1
end

function Navigation.setGraph(graph: RouteGraph.Graph)
	Navigation.graph = graph
	refresh(true)
end

function Navigation.setObjective(position: Vector3?)
	objective = if position then Vector2.new(position.X, position.Z) else nil
	Navigation.target = destination or objective
	refresh(true)
end

-- Choix du joueur sur la carte : passe avant l'objectif, jusqu'à l'arrivée.
function Navigation.setDestination(position: Vector2?, name: string?)
	destination, Navigation.destinationName = position, name
	Navigation.target = destination or objective
	refresh(true)
end

-- Prochain point à rejoindre et distance restante en suivant le trajet.
function Navigation.getNext(): (Vector2?, number)
	local route, from = Navigation.route, Navigation.getPosition()
	if not from or #route < 2 then
		return nil, 0
	end
	local index = 2
	while index < #route and (route[index] - from).Magnitude < REACHED_DISTANCE do
		index += 1
	end
	local distance = (route[index] - from).Magnitude
	for i = index, #route - 1 do
		distance += (route[i + 1] - route[i]).Magnitude
	end
	return route[index], distance
end

task.spawn(function()
	while true do
		task.wait(REFRESH_SECONDS)
		local from = Navigation.getPosition()
		if destination and from and (destination - from).Magnitude < REACHED_DISTANCE then
			Navigation.setDestination(nil, nil)
		end
		refresh(false)
	end
end)

return Navigation
