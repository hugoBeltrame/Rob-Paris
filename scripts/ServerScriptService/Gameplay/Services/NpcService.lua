--!strict
-- Passants qui suivent les nœuds PedNode, vol à la tire, et vendeurs immobiles.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Config.Balance)
local InteractionConfig = require(ReplicatedStorage.Config.Interaction)
local Items = require(ReplicatedStorage.Config.Items)
local LootTables = require(ReplicatedStorage.Config.LootTables)
local Minigames = require(ReplicatedStorage.Config.Minigames)
local Npcs = require(ReplicatedStorage.Config.Npcs)
local Vendors = require(ReplicatedStorage.Config.Vendors)
local LootRoller = require(script.Parent.Parent.Domain.LootRoller)
local AiActivity = require(script.Parent.AiActivity)
local PasserbyPlanner = require(script.Parent.Parent.Domain.PasserbyPlanner)
local InteractionService = require(script.Parent.InteractionService)
local MinigameService = require(script.Parent.MinigameService)
local GameEvents = require(script.Parent.GameEvents)
local PlayerService = require(script.Parent.PlayerService)
local RigFactory = require(script.Parent.RigFactory)
local findGround = require(script.Parent.findGround)

local FLEE_SPEED = 18
local ALERT_SECONDS = 1.2
local ARRIVE_DISTANCE = 3
local FALL_DISTANCE = 20 -- plus bas que son nœud, le passant est tombé hors de la carte
local MIN_WALK_TIMEOUT = 20
local VENDOR_SEARCH_DISTANCE = 20 -- un vendeur placé par la carte sert le marqueur voisin
local BEHIND_LIMIT = 0.2 -- produit scalaire maximal avec le regard du passant
local GUARANTEED_FLAG = "first_theft_done"

type Node = { position: Vector3, links: { string } }
type Npc = {
	model: Model, root: BasePart, humanoid: Humanoid, profile: Npcs.Profile,
	mode: "walk" | "held" | "flee" | "alert", nodeId: string, loot: string?, threat: Vector3,
	fleeUntil: number, drifting: boolean, tracks: { [string]: AnimationTrack },
}

local NpcService = {}
local nodes: { [string]: Node } = {}
local npcs: { [BasePart]: Npc } = {}
local random = Random.new()

local function playOnly(npc: Npc, name: string)
	RigFactory.playOnly(npc.tracks, name)
end

local function say(npc: Npc, text: string, seconds: number)
	local billboard = RigFactory.addLabel(npc.root, text).Parent :: Instance
	task.delay(seconds, billboard.Destroy, billboard)
end

local function nextNode(npc: Npc): string
	local links = nodes[npc.nodeId].links
	if npc.mode ~= "flee" then
		return links[random:NextInteger(1, #links)]
	end
	local best, bestDistance = links[1], -1
	for _, id in links do
		local distance = (nodes[id].position - npc.threat).Magnitude
		if distance > bestDistance then
			best, bestDistance = id, distance
		end
	end
	return best
end

local function isFar(a: Vector3, b: Vector3): boolean
	return AiActivity.level(a) == "far" and AiActivity.level(b) == "far"
end

local function placeAt(npc: Npc, nodeId: string)
	npc.root.AssemblyLinearVelocity = Vector3.zero
	npc.model:PivotTo(CFrame.new(findGround(nodes[nodeId].position) + Vector3.new(0, 3, 0)))
	npc.nodeId = nodeId
end

-- Marche vers un nœud. S'arrête si le mode change ou si le passant reste bloqué.
local function walkTo(npc: Npc, nodeId: string)
	local mode = npc.mode
	local destination = nodes[nodeId].position
	if npc.drifting then
		npc.drifting = false
		npc.root.Anchored = false
		npc.root:SetNetworkOwner(nil)
	end
	npc.humanoid.WalkSpeed = if mode == "flee" then FLEE_SPEED else npc.profile.walkSpeed
	playOnly(npc, if mode == "flee" then "run" else "walk")
	local timeout = math.max(MIN_WALK_TIMEOUT, 2 * (destination - npc.root.Position).Magnitude / npc.humanoid.WalkSpeed)
	local started, lastOrder = os.clock(), -math.huge
	while npc.mode == mode and npc.model.Parent and os.clock() - started < timeout do
		local offset = destination - npc.root.Position
		if Vector2.new(offset.X, offset.Z).Magnitude < ARRIVE_DISTANCE then
			npc.nodeId = nodeId
			return
		end
		if offset.Y > FALL_DISTANCE then
			break
		end
		if os.clock() - lastOrder > 4 then -- MoveTo abandonne après 8 s
			lastOrder = os.clock()
			npc.humanoid:MoveTo(destination)
		end
		if mode == "walk" and isFar(npc.root.Position, destination) then
			return
		end
		task.wait(AiActivity.tick(AiActivity.level(npc.root.Position)))
	end
	if npc.model.Parent and (os.clock() - started >= timeout or destination.Y - npc.root.Position.Y > FALL_DISTANCE) then
		AiActivity.recovered += 1
		placeAt(npc, nodeId)
	end
end

-- Loin de tous les joueurs : immobile, puis déplacé au nœud quand il aurait dû y arriver.
local function drift(npc: Npc, nodeId: string)
	if not npc.drifting then
		npc.drifting = true
		npc.humanoid:MoveTo(npc.root.Position)
		npc.root.Anchored = true
		playOnly(npc, "none")
	end
	local destination = nodes[nodeId].position
	local arrival = os.clock() + (destination - npc.root.Position).Magnitude / npc.profile.walkSpeed
	repeat
		task.wait(AiActivity.tick("far"))
		-- Ne jamais apparaître ni disparaître sous les yeux d'un joueur.
		if not npc.model.Parent or not isFar(npc.root.Position, destination) then
			return
		end
	until os.clock() >= arrival
	placeAt(npc, nodeId)
end

-- Petit arrêt sur le trottoir, interrompu si quelque chose arrive.
local function pause(npc: Npc)
	local range = Balance.PasserbyPauseSeconds
	local finish = os.clock() + random:NextNumber(range.Min, range.Max)
	npc.humanoid:MoveTo(npc.root.Position)
	playOnly(npc, "idle")
	local floor = nodes[npc.nodeId].position.Y - FALL_DISTANCE
	while npc.mode == "walk" and npc.model.Parent and os.clock() < finish and npc.root.Position.Y > floor do
		task.wait(0.1)
	end
end

local function live(npc: Npc)
	while npc.model.Parent do
		if npc.mode == "held" or npc.mode == "alert" then
			task.wait(0.1)
			continue
		elseif npc.mode == "flee" and os.clock() >= npc.fleeUntil then
			npc.mode = "walk"
		end
		local nodeId = nextNode(npc)
		if npc.mode == "walk" and isFar(npc.root.Position, nodes[nodeId].position) then
			drift(npc, nodeId)
		else
			walkTo(npc, nodeId)
			if npc.mode == "walk" and npc.nodeId == nodeId and random:NextNumber() < Balance.PasserbyPauseChance then
				pause(npc)
			end
		end
	end
end

local function lookAt(npc: Npc, position: Vector3)
	npc.model:PivotTo(CFrame.lookAt(npc.root.Position, Vector3.new(position.X, npc.root.Position.Y, position.Z)))
end

-- Les passants proches d'un vol raté ou d'une vitre cassée se retournent ; les plus proches s'enfuient.
local function alertWitnesses(victim: Npc?, position: Vector3)
	for _, npc in npcs do
		local distance = (npc.root.Position - position).Magnitude
		if npc == victim or npc.mode ~= "walk" or npc.drifting or distance > Balance.TheftWitnessDistance then
			continue
		end
		npc.mode = "alert"
		npc.humanoid:MoveTo(npc.root.Position)
		playOnly(npc, "idle")
		lookAt(npc, position)
		say(npc, "!", ALERT_SECONDS)
		task.delay(ALERT_SECONDS, function()
			if npc.mode == "alert" then -- sinon, un vol a commencé entre-temps
				npc.threat = position
				npc.fleeUntil = os.clock() + Balance.FleeSeconds
				npc.mode = if distance <= Balance.TheftWitnessFleeDistance then "flee" else "walk"
			end
		end)
	end
end

local function pausePickpocket(npc: Npc)
	InteractionService.setEnabled(npc.root, false)
	task.delay(npc.profile.cooldownSeconds, function()
		if npc.model.Parent then
			InteractionService.setEnabled(npc.root, true)
		end
	end)
end

local function pickpocket(player: Player, marker: BasePart): string?
	local npc = npcs[marker]
	local character = player.Character :: Model
	local toPlayer = (character:GetPivot().Position - npc.root.Position) * Vector3.new(1, 0, 1)
	if toPlayer.Magnitude > 0 and toPlayer.Unit:Dot(npc.root.CFrame.LookVector) > BEHIND_LIMIT then
		return "Approche-toi par-derrière."
	end
	-- Le butin est tiré une fois et gardé tant qu'il n'est pas volé.
	local itemId = npc.loot or LootRoller(LootTables[npc.profile.lootTable], random:NextNumber())
	npc.loot = itemId
	if not PlayerService.canHold(player, itemId) then
		return "Ta sacoche est trop pleine."
	end

	npc.mode = "held"
	npc.humanoid:MoveTo(npc.root.Position)
	playOnly(npc, "idle")
	local guaranteed = not PlayerService.hasFlag(player, GUARANTEED_FLAG)
	local difficulty = (Minigames :: any)[npc.profile.difficulty]
	local outcome = MinigameService.play(player, marker, difficulty, InteractionConfig.MaxDistance + InteractionConfig.DistanceTolerance, guaranteed)

	if outcome == "won" then
		npc.mode = "walk"
		local ok, reason = PlayerService.addItem(player, itemId, PlayerService.newTransactionId())
		if not ok then
			error(`butin refusé : {reason}`)
		end
		npc.loot = nil
		PlayerService.setFlag(player, GUARANTEED_FLAG)
		pausePickpocket(npc)
		GameEvents.fire("TheftSucceeded", player, { itemId = itemId })
		return `+ {Items[itemId].name}`
	elseif outcome == "lost" then
		local position = if player.Character then player.Character:GetPivot().Position else npc.root.Position
		lookAt(npc, position)
		say(npc, "Hé ! Au voleur !", 2)
		alertWitnesses(npc, position)
		pausePickpocket(npc)
		task.delay(0.8, function()
			npc.threat = position
			npc.fleeUntil = os.clock() + Balance.FleeSeconds
			npc.mode = "flee"
		end)
		if random:NextNumber() < npc.profile.reportChance then
			GameEvents.fire("CrimeReported", player, { kind = "pickpocket" })
			return "Raté ! Le passant appelle la police."
		end
		return "Raté ! Le passant t'a remarqué."
	end
	npc.mode = "walk"
	return "Vol annulé."
end

-- Nuance une couleur pour éviter les clones, en gardant la teinte du profil.
local function vary(color: Color3): Color3
	local hue, saturation, value = color:ToHSV()
	return Color3.fromHSV(
		(hue + random:NextNumber(-0.04, 0.04)) % 1,
		math.clamp(saturation + random:NextNumber(-0.12, 0.12), 0, 1),
		math.clamp(value + random:NextNumber(-0.12, 0.12), 0, 1)
	)
end

local function spawnPasserby(profileName: string, nodeId: string, position: Vector3)
	local profile = Npcs[profileName]
	local model, root, humanoid = RigFactory.create("Passerby", vary(profile.shirt), vary(profile.trousers), CFrame.new(findGround(position)))
	root:SetNetworkOwner(nil)
	local npc: Npc = {
		model = model, root = root, humanoid = humanoid, profile = profile,
		mode = "walk", nodeId = nodeId, loot = nil, threat = root.Position, fleeUntil = 0, drifting = false,
		tracks = {
			idle = RigFactory.loadTrack(humanoid, RigFactory.Idle),
			walk = RigFactory.loadTrack(humanoid, RigFactory.Walk),
			run = RigFactory.loadTrack(humanoid, RigFactory.Run),
		},
	}
	npcs[root] = npc
	root:SetAttribute("Type", "pickpocket")
	root:SetAttribute("IgnoreLineOfSight", true)
	root:SetAttribute("ObjectText", profile.name)
	InteractionService.addMarker(root)
	task.spawn(live, npc)
end

-- look : direction du regard du vendeur, vers le joueur.
local function spawnVendor(profileName: string, position: Vector3, look: Vector3)
	local profile = Vendors[profileName]
	local _, root, humanoid = RigFactory.create("Vendor", profile.shirt, profile.trousers, CFrame.lookAlong(findGround(position), look))
	root.Anchored = true
	RigFactory.loadTrack(humanoid, RigFactory.Idle):Play()
end

local function hasVendorNearby(position: Vector3, vendorSpawns: { BasePart }): boolean
	for _, marker in vendorSpawns do
		if (marker.Position - position).Magnitude < VENDOR_SEARCH_DISTANCE then
			return true
		end
	end
	return false
end

function NpcService.getStats(): { [string]: number }
	local stats = { total = 0, walk = 0, held = 0, flee = 0, drift = 0, alert = 0 }
	for _, npc in npcs do
		stats.total += 1
		local key = if npc.drifting then "drift" else npc.mode
		stats[key] += 1
	end
	return stats
end

function NpcService.start()
	GameEvents.on("WindowBroken", function(_, data)
		alertWitnesses(nil, data.position)
	end)
	InteractionService.registerHandler("pickpocket", pickpocket)
	for _, marker in CollectionService:GetTagged("PedNode") do
		nodes[marker:GetAttribute("Id")] = { position = marker.Position, links = string.split(marker:GetAttribute("Links"), ",") }
	end

	local usedNodes: { string }, vendorSpawns: { BasePart } = {}, {}
	for _, marker in CollectionService:GetTagged("NpcSpawn") do
		local profileName, nodeId = marker:GetAttribute("Profile") :: string, marker:GetAttribute("NodeId") :: string?
		if profileName == "cashier" then
			continue -- placé par StoreService
		elseif Vendors[profileName] then
			table.insert(vendorSpawns, marker)
			task.spawn(spawnVendor, profileName, marker.Position, marker.CFrame.LookVector)
		elseif Npcs[profileName] and nodeId and nodes[nodeId] then
			table.insert(usedNodes, nodeId)
			task.spawn(spawnPasserby, profileName, nodeId, marker.Position)
		else
			warn(`[Passants] {marker:GetFullName()} : Profile ou NodeId inconnu`)
		end
	end
	for index, nodeId in PasserbyPlanner(nodes, usedNodes, Balance.AutoPasserbyEveryNodes) do
		local profiles = Balance.AutoPasserbyProfiles
		task.spawn(spawnPasserby, profiles[(index - 1) % #profiles + 1], nodeId, nodes[nodeId].position)
	end

	-- Sans NpcSpawn, le vendeur se tient 3 studs devant le marqueur et regarde le joueur.
	for _, marker in CollectionService:GetTagged("Interaction") do
		local interactionType = marker:GetAttribute("Type")
		if (interactionType == "fence" or interactionType == "vendor") and not hasVendorNearby(marker.Position, vendorSpawns) then
			local look = marker.CFrame.LookVector
			task.spawn(spawnVendor, if interactionType == "fence" then "fence" else "vendor_tools", marker.Position + look * 3, -look)
		end
	end
end

return NpcService
