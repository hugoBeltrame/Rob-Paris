--!strict
-- Policiers : patrouille, réponse à un signalement, poursuite, recherche, retour.
-- Un policier ne connaît que ce qu'il voit ou le lieu du dernier signalement.
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Config.Police)
local OfficerState = require(script.Parent.Parent.Domain.OfficerState)
local Perception = require(script.Parent.Parent.Domain.Perception)
local AiActivity = require(script.Parent.AiActivity)
local GameEvents = require(script.Parent.GameEvents)
local JailService = require(script.Parent.JailService)
local RigFactory = require(script.Parent.RigFactory)
local WantedService = require(script.Parent.WantedService)
local findGround = require(script.Parent.findGround)
local Notify = ReplicatedStorage.Remotes.Notify

local TICK = 0.15
local ARRIVE_DISTANCE = 4
local FALL_DISTANCE = 20 -- plus bas que son nœud, le policier est tombé hors de la carte
local REPATH_SECONDS = 0.5
local DIRECT_DISTANCE = 60
local SEARCH_RADIUS = 18
local CHASE_NOTICE_SECONDS = 8
local LABELS = { patrol = "", investigate = "…", chase = "Police ! Arrête-toi !", search = "?" }
local SPEEDS = { patrol = Config.PatrolSpeed, investigate = Config.InvestigateSpeed, chase = Config.ChaseSpeed, search = Config.PatrolSpeed }

type Node = { position: Vector3, links: { string } }
type Officer = {
	model: Model, root: BasePart, humanoid: Humanoid, label: TextLabel, tracks: { [string]: AnimationTrack },
	reinforcement: boolean, post: CFrame?, leaving: boolean, state: OfficerState.State, nodeId: string, target: Player?,
	goal: Vector3?, goalSince: number, searchUntil: number, searchCenter: Vector3, arrestTime: number,
	waypoints: { PathWaypoint }, index: number, pathGoal: Vector3?, pathAt: number,
	lastPosition: Vector3, stuckTime: number, avoidUntil: number,
}

local PoliceService = {}
local nodes: { [string]: Node } = {}
local officers: { Officer } = {}
local pendingSpawns = 0
local lastNotice: { [Player]: number } = {}
local random = Random.new()

local function flat(v: Vector3): number
	return Vector2.new(v.X, v.Z).Magnitude
end

local function positionOf(player: Player): Vector3?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if character and humanoid and humanoid.Health > 0 then character:GetPivot().Position else nil
end

local nearestPlayerDistance = AiActivity.nearestPlayerDistance

local function setGoal(officer: Officer, goal: Vector3)
	officer.goal = goal
	officer.goalSince = os.clock()
end

-- Ligne droite libre, en ignorant les personnages.
local function isClear(officer: Officer, goal: Vector3): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignored: { Instance } = { officer.model.Parent :: Instance }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignored, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignored
	return Workspace:Raycast(officer.root.Position, goal - officer.root.Position, params) == nil
end

local function repath(officer: Officer, goal: Vector3)
	officer.pathAt = os.clock()
	officer.pathGoal = goal
	AiActivity.paths += 1
	local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentCanJump = true })
	local ok = pcall(path.ComputeAsync, path, officer.root.Position, goal)
	officer.waypoints = if ok and path.Status == Enum.PathStatus.Success then path:GetWaypoints() else {}
	officer.index = 2
end

local function move(officer: Officer, goal: Vector3, dt: number)
	local now = os.clock()
	officer.humanoid.WalkSpeed = SPEEDS[officer.state]
	RigFactory.playOnly(officer.tracks, if officer.state == "chase" or officer.state == "investigate" then "run" else "walk")

	-- Bloqué contre un obstacle bas : passer par le calcul de chemin.
	officer.stuckTime = if flat(officer.root.Position - officer.lastPosition) < 0.2 then officer.stuckTime + dt else 0
	officer.lastPosition = officer.root.Position
	if officer.stuckTime > 0.8 then
		officer.stuckTime = 0
		officer.avoidUntil = now + 4
		officer.pathGoal = nil
		officer.humanoid.Jump = true
	end

	local level = Vector3.new(goal.X, officer.root.Position.Y, goal.Z)
	if now > officer.avoidUntil and flat(goal - officer.root.Position) < DIRECT_DISTANCE
		and math.abs(goal.Y - officer.root.Position.Y) < 4 and isClear(officer, level) then
		officer.pathGoal = nil
		officer.humanoid:MoveTo(level)
		return
	end
	if now - officer.pathAt > REPATH_SECONDS and (not officer.pathGoal or (officer.pathGoal - goal).Magnitude > 5 or #officer.waypoints == 0) then
		repath(officer, goal)
	end
	local waypoint = officer.waypoints[officer.index]
	while waypoint and flat(waypoint.Position - officer.root.Position) < 2.5 do
		officer.index += 1
		waypoint = officer.waypoints[officer.index]
	end
	if waypoint then
		if waypoint.Action == Enum.PathWaypointAction.Jump then
			officer.humanoid.Jump = true
		end
		officer.humanoid:MoveTo(waypoint.Position)
	else
		officer.humanoid:MoveTo(officer.root.Position)
	end
end

-- Joueur recherché le plus proche parmi ceux que le policier voit.
local function look(officer: Officer): (Player?, Vector3?)
	local best: Player?, bestPosition: Vector3?, bestDistance = nil, nil, math.huge
	for _, player in Players:GetPlayers() do
		local level = WantedService.getLevel(player)
		local position = positionOf(player)
		if level == 0 or not position or JailService.isJailed(player) then
			continue
		end
		local offset = position - officer.root.Position
		local view = table.clone(Config.View)
		if level == 1 then
			view.viewDistance *= Config.LowLevelViewFactor
		end
		if offset.Magnitude < bestDistance and offset.Magnitude <= view.viewDistance
			and Perception.notices(view, offset, officer.root.CFrame.LookVector, not isClear(officer, position)) then
			best, bestPosition, bestDistance = player, position, offset.Magnitude
		end
	end
	return best, bestPosition
end

local function nearestNode(position: Vector3, minPlayerDistance: number): string?
	local best: string?, bestDistance = nil, math.huge
	for id, node in nodes do
		local distance = (node.position - position).Magnitude
		if distance < bestDistance and (minPlayerDistance == 0 or nearestPlayerDistance(node.position) >= minPlayerDistance) then
			best, bestDistance = id, distance
		end
	end
	return best
end

-- Plus aucun policier ne poursuit ce joueur.
local function noticeLost(player: Player)
	if not PoliceService.isChased(player) then
		Notify:FireClient(player, "La police a perdu ta trace. Reste caché.")
	end
end

local function think(officer: Officer, dt: number)
	local started = os.clock()
	local seen, seenPosition = look(officer)
	AiActivity.perceptionSeconds += os.clock() - started
	if seen and seenPosition then
		officer.target = seen
		setGoal(officer, seenPosition)
		WantedService.refresh(seen)
		if officer.state ~= "chase" and os.clock() - (lastNotice[seen] or -math.huge) > CHASE_NOTICE_SECONDS then
			lastNotice[seen] = os.clock()
			Notify:FireClient(seen, "Un policier t'a vu : fuis !")
		end
	end

	local target = officer.target
	local goal = officer.goal
	local previous = officer.state
	officer.state = OfficerState(previous, {
		visible = seen ~= nil,
		wanted = target ~= nil and target.Parent == Players and WantedService.getLevel(target) > 0,
		arrived = goal == nil or flat(goal - officer.root.Position) < ARRIVE_DISTANCE or os.clock() - officer.goalSince > Config.GiveUpSeconds,
		searchDone = os.clock() > officer.searchUntil,
	})
	if officer.state ~= previous then
		officer.label.Text = LABELS[officer.state]
		if officer.state == "search" then
			officer.searchUntil = os.clock() + Config.SearchSeconds
			officer.searchCenter = goal or officer.root.Position -- dernier endroit connu
			if previous == "chase" and target then
				noticeLost(target)
			end
		elseif officer.state == "patrol" then
			officer.target = nil
			officer.nodeId = nearestNode(officer.root.Position, 0) or officer.nodeId
			setGoal(officer, if officer.post then officer.post.Position else nodes[officer.nodeId].position)
		end
	end

	-- Arrestation : rester assez longtemps au contact d'un joueur visible.
	if seen and seenPosition and (seenPosition - officer.root.Position).Magnitude < Config.ArrestDistance then
		officer.arrestTime += dt
		if officer.arrestTime >= Config.ArrestSeconds then
			officer.arrestTime = 0
			JailService.arrest(seen)
			return
		end
	else
		officer.arrestTime = 0
	end

	if officer.state == "patrol" and officer.post then
		officer.goal = officer.post.Position
		if flat(officer.post.Position - officer.root.Position) < ARRIVE_DISTANCE then
			officer.humanoid:MoveTo(officer.root.Position)
			RigFactory.playOnly(officer.tracks, "idle")
			return
		end
	elseif officer.state == "patrol" and (not officer.goal or flat(officer.goal - officer.root.Position) < ARRIVE_DISTANCE
		or os.clock() - officer.goalSince > 60) then
		local links = nodes[officer.nodeId].links
		officer.nodeId = links[random:NextInteger(1, #links)]
		setGoal(officer, nodes[officer.nodeId].position)
	elseif officer.state == "search" and (not officer.goal or flat(officer.goal - officer.root.Position) < ARRIVE_DISTANCE
		or os.clock() - officer.goalSince > 4) then
		local angle = random:NextNumber(0, 2 * math.pi)
		setGoal(officer, officer.searchCenter + Vector3.new(math.cos(angle), 0, math.sin(angle)) * random:NextNumber(6, SEARCH_RADIUS))
	end
	move(officer, officer.goal :: Vector3, dt)
end

local function live(officer: Officer)
	while officer.model.Parent do
		-- Une patrouille éloignée réfléchit moins souvent ; une poursuite garde toute sa précision.
		local calm = officer.state == "patrol" and AiActivity.level(officer.root.Position) ~= "near"
		local dt = task.wait(if calm then AiActivity.tick("mid") else TICK)
		if nodes[officer.nodeId].position.Y - officer.root.Position.Y > FALL_DISTANCE then
			officer.nodeId = nearestNode(officer.root.Position, 0) :: string
			officer.root.AssemblyLinearVelocity = Vector3.zero
			officer.model:PivotTo(CFrame.new(findGround(nodes[officer.nodeId].position) + Vector3.new(0, 3, 0)))
			AiActivity.recovered += 1
		end
		local distance = nearestPlayerDistance(officer.root.Position)
		if officer.state == "patrol" and (officer.leaving or officer.reinforcement and distance > Config.DespawnDistance) then
			break
		elseif officer.state == "patrol" and distance > Config.ActiveDistance then
			officer.humanoid:MoveTo(officer.root.Position)
			RigFactory.playOnly(officer.tracks, "idle")
			officer.goalSince = os.clock()
			task.wait(1)
		else
			think(officer, dt)
		end
	end
	table.remove(officers, table.find(officers, officer))
	officer.model:Destroy()
end

local function spawnOfficer(nodeId: string, reinforcement: boolean, post: CFrame?): Officer
	pendingSpawns += 1
	local model, root, humanoid = RigFactory.create("Officer", Color3.fromRGB(28, 42, 84), Color3.fromRGB(20, 24, 38), post or CFrame.new(findGround(nodes[nodeId].position)))
	pendingSpawns -= 1
	root:SetNetworkOwner(nil)
	local officer: Officer = {
		model = model, root = root, humanoid = humanoid, label = RigFactory.addLabel(root, ""),
		tracks = {
			idle = RigFactory.loadTrack(humanoid, RigFactory.Idle),
			walk = RigFactory.loadTrack(humanoid, RigFactory.Walk),
			run = RigFactory.loadTrack(humanoid, RigFactory.Run),
		},
		reinforcement = reinforcement, post = post, leaving = false, state = "patrol", nodeId = nodeId, target = nil,
		goal = nil, goalSince = os.clock(), searchUntil = 0, searchCenter = root.Position, arrestTime = 0,
		waypoints = {}, index = 1, pathGoal = nil, pathAt = 0,
		lastPosition = root.Position, stuckTime = 0, avoidUntil = 0,
	}
	table.insert(officers, officer)
	task.spawn(live, officer)
	return officer
end

local function send(officer: Officer, player: Player, position: Vector3)
	officer.target = player
	officer.state = "investigate"
	officer.label.Text = LABELS.investigate
	setGoal(officer, position)
end

-- Envoie les policiers libres les plus proches, puis des renforts venus de loin.
local function respond(player: Player, position: Vector3)
	task.wait(Config.ResponseDelaySeconds)
	local needed = Config.Responders[WantedService.getLevel(player)] or 0
	local free = {}
	for _, officer in officers do
		if officer.target == player then
			needed -= 1
			if officer.state ~= "chase" then
				send(officer, player, position)
			end
		elseif officer.state == "patrol" then
			table.insert(free, officer)
		end
	end
	table.sort(free, function(a, b)
		return (a.root.Position - position).Magnitude < (b.root.Position - position).Magnitude
	end)
	for index = 1, math.min(needed, #free) do
		send(free[index], player, position)
	end
	for _ = 1, needed - #free do
		local nodeId = nearestNode(position, Config.ReinforcementMinDistance)
		if not nodeId or #officers + pendingSpawns >= Config.MaxOfficers then
			return
		end
		send(spawnOfficer(nodeId, true), player, position)
	end
end

function PoliceService.getStats(): { [string]: number }
	local stats = { total = #officers, patrol = 0, investigate = 0, chase = 0, search = 0, paths = 0, stuck = 0 }
	for _, officer in officers do
		stats[officer.state] += 1
		if officer.waypoints[officer.index] then
			stats.paths += 1
		end
		if officer.stuckTime > 0.5 then
			stats.stuck += 1
		end
	end
	return stats
end

function PoliceService.isChased(player: Player): boolean
	for _, officer in officers do
		if officer.target == player and officer.state == "chase" then
			return true
		end
	end
	return false
end

-- Un policier posté à un portique voit-il le joueur ?
function PoliceService.hasGuard(player: Player): boolean
	local position = positionOf(player)
	for _, officer in officers do
		if position and officer.post and officer.state == "patrol"
			and (position - officer.root.Position).Magnitude <= Config.WitnessDistance and isClear(officer, position) then
			return true
		end
	end
	return false
end

-- Délit commis sous les yeux d'un policier : il poursuit aussitôt. Renvoie faux si personne n'a vu.
function PoliceService.witness(player: Player, kind: string): boolean
	local position = positionOf(player)
	local witnesses = {}
	for _, officer in officers do
		if position and (position - officer.root.Position).Magnitude <= Config.WitnessDistance and isClear(officer, position) then
			table.insert(witnesses, officer)
		end
	end
	if not position or #witnesses == 0 then
		return false
	end
	GameEvents.fire("CrimeReported", player, { kind = kind })
	for _, officer in witnesses do
		officer.target = player
		officer.state = "chase"
		officer.label.Text = LABELS.chase
		setGoal(officer, position)
	end
	return true
end

-- De temps en temps, un policier se tient près d'un portique de chaque station.
local function runControls(gates: { BasePart })
	local guard: Officer? = nil
	while true do
		local wanted = random:NextNumber() < Config.ControlChance
		if wanted ~= (guard ~= nil) then
			local gate = gates[random:NextInteger(1, #gates)]
			local post = CFrame.lookAlong(findGround(gate.Position + gate.CFrame.LookVector * Config.ControlOffset), -gate.CFrame.LookVector)
			local place = if guard then guard.root.Position else post.Position
			while nearestPlayerDistance(place) < Config.ControlMinDistance do
				task.wait(1)
			end
			if guard then
				guard.leaving = true
				guard = nil
			else
				guard = spawnOfficer(nearestNode(post.Position, 0) :: string, false, post)
			end
		end
		task.wait(Config.ControlPeriodSeconds)
	end
end

function PoliceService.start()
	local markers = CollectionService:GetTagged("PoliceNode")
	if #markers == 0 then
		-- En attendant des PoliceNode : les nœuds piétons de la carte.
		local world = Workspace:FindFirstChild("World")
		for _, marker in CollectionService:GetTagged("PedNode") do
			if not world or marker:IsDescendantOf(world) then
				table.insert(markers, marker)
			end
		end
	end
	for _, marker in markers do
		nodes[marker:GetAttribute("Id")] = { position = marker.Position, links = string.split(marker:GetAttribute("Links"), ",") }
	end
	local ids = {}
	for id in nodes do
		table.insert(ids, id)
	end
	if #ids == 0 then
		warn("[Police] aucun nœud de navigation")
		return
	end
	table.sort(ids)
	for index = 1, math.min(Config.PatrolCount, #ids) do
		task.spawn(spawnOfficer, ids[math.ceil(index * #ids / Config.PatrolCount)], false)
	end

	local gatesByStation: { [string]: { BasePart } } = {}
	for _, marker in CollectionService:GetTagged("Interaction") do
		if marker:GetAttribute("Type") == "metro_gate" and marker:IsDescendantOf(Workspace) then
			local id = marker:GetAttribute("StationId")
			gatesByStation[id] = gatesByStation[id] or {}
			table.insert(gatesByStation[id], marker)
		end
	end
	for _, gates in gatesByStation do
		task.spawn(runControls, gates)
	end

	GameEvents.on("CrimeReported", function(player)
		local position = positionOf(player)
		if position and not JailService.isJailed(player) then
			task.spawn(respond, player, position)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		lastNotice[player] = nil
	end)
end

return PoliceService
