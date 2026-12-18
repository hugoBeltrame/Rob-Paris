--!strict
-- Habitants : ils se promènent dans leur ResidentZone, repèrent les intrus et donnent l'alerte.
-- Être dans la zone suffit pour être un intrus.
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Config.Balance)
local Profiles = require(ReplicatedStorage.Config.Residents)
local Perception = require(script.Parent.Parent.Domain.Perception)
local AiActivity = require(script.Parent.AiActivity)
local GameEvents = require(script.Parent.GameEvents)
local RigFactory = require(script.Parent.RigFactory)
local Notify = ReplicatedStorage.Remotes.Notify

local TICK = 0.15
local ACTIVE_DISTANCE = 120 -- au-delà, l'habitant ne calcule rien
local FLEE_SPEED = 14
local CALM_SECONDS = 20 -- sans intrus, avant de reprendre sa routine
local WAYPOINT_TIMEOUT = 3
local PAUSE = NumberRange.new(1.5, 4)

type Resident = {
	zone: BasePart, root: BasePart, humanoid: Humanoid, model: Model, profile: Profiles.Profile,
	tracks: { [string]: AnimationTrack }, label: TextLabel,
	suspicion: { [Player]: number }, reported: { [Player]: boolean }, alarmed: boolean, heardAt: number, threat: Vector3,
}

local ResidentService = {}
local random = Random.new()
local residents: { Resident } = {}

local function isInside(zone: BasePart, position: Vector3): boolean
	local offset = zone.CFrame:PointToObjectSpace(position)
	local half = zone.Size / 2
	return math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z
end

local function randomPoint(zone: BasePart): Vector3
	local half = zone.Size / 2
	return zone.CFrame * Vector3.new(random:NextNumber(-half.X, half.X), -half.Y, random:NextNumber(-half.Z, half.Z))
end

-- Le plus loin du danger parmi quelques points de la zone.
local function safePoint(resident: Resident): Vector3
	local best = randomPoint(resident.zone)
	for _ = 1, 6 do
		local candidate = randomPoint(resident.zone)
		if (candidate - resident.threat).Magnitude > (best - resident.threat).Magnitude then
			best = candidate
		end
	end
	return best
end

local function hasPlayerNearby(zone: BasePart): boolean
	return AiActivity.nearestPlayerDistance(zone.Position) < ACTIVE_DISTANCE
end

-- Suit un chemin ; s'arrête si l'état d'alerte change.
local function walkTo(resident: Resident, destination: Vector3)
	local alarmed = resident.alarmed
	local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentCanJump = false })
	AiActivity.paths += 1
	local ok = pcall(path.ComputeAsync, path, resident.root.Position, destination)
	if not ok or path.Status ~= Enum.PathStatus.Success then
		return
	end
	resident.humanoid.WalkSpeed = if alarmed then FLEE_SPEED else resident.profile.walkSpeed
	RigFactory.playOnly(resident.tracks, if alarmed then "run" else "walk")
	for _, waypoint in path:GetWaypoints() do
		resident.humanoid:MoveTo(waypoint.Position)
		local started = os.clock()
		while os.clock() - started < WAYPOINT_TIMEOUT do
			if resident.alarmed ~= alarmed or not resident.model.Parent then
				return
			end
			local offset = waypoint.Position - resident.root.Position
			if Vector2.new(offset.X, offset.Z).Magnitude < 1.5 then
				break
			end
			task.wait()
		end
	end
	resident.humanoid:MoveTo(resident.root.Position)
	RigFactory.playOnly(resident.tracks, "idle")
end

local function wander(resident: Resident)
	while resident.model.Parent do
		if not hasPlayerNearby(resident.zone) then
			task.wait(1)
		elseif resident.alarmed then
			walkTo(resident, safePoint(resident))
			task.wait(0.5)
		else
			walkTo(resident, randomPoint(resident.zone))
			local pauseEnd = os.clock() + random:NextNumber(PAUSE.Min, PAUSE.Max)
			while os.clock() < pauseEnd and not resident.alarmed do
				task.wait(TICK)
			end
		end
	end
end

local function raiseAlarm(resident: Resident, player: Player, position: Vector3)
	resident.alarmed = true
	resident.threat = position
	resident.suspicion[player] = nil
	resident.reported[player] = true
	resident.label.Text = "Au voleur !"
	GameEvents.fire("CrimeReported", player, { kind = "burglary" })
	Notify:FireClient(player, "Repéré ! L'habitant appelle la police.")
end

local function watch(resident: Resident)
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local lastIntruder = 0
	while resident.model.Parent do
		if not resident.alarmed and not hasPlayerNearby(resident.zone) then
			table.clear(resident.suspicion)
			resident.label.Text = ""
			task.wait(1)
			continue
		end
		local dt = task.wait(TICK)
		local started = os.clock()
		local highest = 0
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local position = character and character:GetPivot().Position
			if not character or not humanoid or humanoid.Health <= 0 or not position or not isInside(resident.zone, position) then
				resident.suspicion[player] = nil
				continue
			end
			lastIntruder = os.clock()
			if resident.alarmed then
				resident.threat = position
			end
			-- Chaque intrus est signalé une seule fois par alerte.
			if resident.reported[player] then
				continue
			end
			local offset = position - resident.root.Position
			rayParams.FilterDescendantsInstances = { resident.model, character }
			local blocked = Workspace:Raycast(resident.root.Position, offset, rayParams) ~= nil
			local noticed = Perception.notices(resident.profile, offset, resident.root.CFrame.LookVector, blocked)
			local value = Perception.suspicion(resident.profile, resident.suspicion[player] or 0, noticed, dt)
			resident.suspicion[player] = value
			highest = math.max(highest, value)
			if value >= 1 then
				raiseAlarm(resident, player, position)
			end
		end
		AiActivity.perceptionSeconds += os.clock() - started
		if resident.alarmed then
			if os.clock() - math.max(lastIntruder, resident.heardAt) > CALM_SECONDS then
				resident.alarmed = false
				table.clear(resident.reported)
				resident.label.Text = ""
			end
		else
			resident.label.Text = if highest > 0 then "?" else ""
		end
	end
end

local function spawnResident(zone: BasePart)
	local profile = Profiles[zone:GetAttribute("Profile") :: string]
	if not profile then
		warn(`[Habitants] {zone:GetFullName()} : Profile inconnu`)
		return
	end
	local ground = zone.Position - Vector3.new(0, zone.Size.Y / 2, 0)
	local model, root, humanoid = RigFactory.create("Resident", profile.shirt, profile.trousers, CFrame.new(ground))
	root:SetNetworkOwner(nil)
	local resident: Resident = {
		zone = zone, root = root, humanoid = humanoid, model = model, profile = profile,
		tracks = {
			idle = RigFactory.loadTrack(humanoid, RigFactory.Idle),
			walk = RigFactory.loadTrack(humanoid, RigFactory.Walk),
			run = RigFactory.loadTrack(humanoid, RigFactory.Run),
		},
		label = RigFactory.addLabel(root, ""), suspicion = {}, reported = {}, alarmed = false, heardAt = -math.huge, threat = root.Position,
	}
	RigFactory.playOnly(resident.tracks, "idle")
	table.insert(residents, resident)
	task.spawn(wander, resident)
	task.spawn(watch, resident)
end

function ResidentService.getStats(): { [string]: number }
	local stats = { total = #residents, active = 0, alarmed = 0 }
	for _, resident in residents do
		stats.active += if hasPlayerNearby(resident.zone) then 1 else 0
		stats.alarmed += if resident.alarmed then 1 else 0
	end
	return stats
end

function ResidentService.start()
	-- Vitre cassée : les habitants de la maison peuvent l'entendre, même sans voir le joueur.
	GameEvents.on("WindowBroken", function(player, data)
		for _, resident in residents do
			if data.buildingId and resident.zone:GetAttribute("BuildingId") == data.buildingId
				and not resident.reported[player] and random:NextNumber() < Balance.WindowHeardChance then
				resident.heardAt = os.clock()
				raiseAlarm(resident, player, data.position)
			end
		end
	end)
	for _, zone in CollectionService:GetTagged("ResidentZone") do
		task.spawn(spawnResident, zone)
	end
end

return ResidentService
