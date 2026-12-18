--!strict
-- Passants qui suivent les nœuds PedNode, vol à la tire, et vendeurs immobiles.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Config.Balance)
local InteractionConfig = require(ReplicatedStorage.Config.Interaction)
local Items = require(ReplicatedStorage.Config.Items)
local LootTables = require(ReplicatedStorage.Config.LootTables)
local Minigames = require(ReplicatedStorage.Config.Minigames)
local Npcs = require(ReplicatedStorage.Config.Npcs)
local LootRoller = require(script.Parent.Parent.Domain.LootRoller)
local InteractionService = require(script.Parent.InteractionService)
local MinigameService = require(script.Parent.MinigameService)
local GameEvents = require(script.Parent.GameEvents)
local PlayerService = require(script.Parent.PlayerService)

-- Animations standard de Roblox, en attendant les nôtres.
local IDLE_ANIMATION = "rbxassetid://507766388"
local WALK_ANIMATION = "rbxassetid://507777826"
local RUN_ANIMATION = "rbxassetid://507767714"
local SKIN_TONES = { Color3.fromRGB(241, 206, 176), Color3.fromRGB(198, 145, 105), Color3.fromRGB(112, 74, 52) }
local FLEE_SPEED = 18
local ARRIVE_DISTANCE = 3
local WALK_TIMEOUT = 20
local BEHIND_LIMIT = 0.2 -- produit scalaire maximal avec le regard du passant
local GUARANTEED_FLAG = "first_theft_done"

type Node = { position: Vector3, links: { string } }
type Npc = {
	model: Model, root: BasePart, humanoid: Humanoid, profile: typeof(Npcs.passerby_modest),
	mode: "walk" | "held" | "flee", nodeId: string, loot: string?, threat: Vector3,
	fleeUntil: number, tracks: { [string]: AnimationTrack },
}

local NpcService = {}
local nodes: { [string]: Node } = {}
local npcs: { [BasePart]: Npc } = {}
local random = Random.new()
local folder: Folder

local function createRig(name: string, shirt: Color3, trousers: Color3, pivot: CFrame): Model
	local skin = SKIN_TONES[random:NextInteger(1, #SKIN_TONES)]
	local description = Instance.new("HumanoidDescription")
	description.HeadColor = skin
	description.LeftArmColor = shirt
	description.RightArmColor = shirt
	description.TorsoColor = shirt
	description.LeftLegColor = trousers
	description.RightLegColor = trousers
	local model = Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
	model.Name = name
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	model:PivotTo(pivot + Vector3.new(0, 3, 0))
	model.Parent = folder
	return model
end

local function loadTrack(humanoid: Humanoid, id: string): AnimationTrack
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	local track = (humanoid:FindFirstChildOfClass("Animator") :: Animator):LoadAnimation(animation)
	track.Looped = true
	return track
end

local function playOnly(npc: Npc, name: string)
	for key, track in npc.tracks do
		if key == name and not track.IsPlaying then
			track:Play()
		elseif key ~= name and track.IsPlaying then
			track:Stop()
		end
	end
end

local function say(npc: Npc, text: string, seconds: number)
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(140, 36)
	billboard.StudsOffset = Vector3.new(0, 3.5, 0)
	billboard.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 22
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Text = text
	label.Parent = billboard
	billboard.Parent = npc.root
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

-- Marche vers un nœud. S'arrête si le mode change ou si le passant reste bloqué.
local function walkTo(npc: Npc, nodeId: string)
	local mode = npc.mode
	local destination = nodes[nodeId].position
	npc.humanoid.WalkSpeed = if mode == "flee" then FLEE_SPEED else npc.profile.walkSpeed
	playOnly(npc, if mode == "flee" then "run" else "walk")
	local started, lastOrder = os.clock(), -math.huge
	while npc.mode == mode and npc.model.Parent and os.clock() - started < WALK_TIMEOUT do
		local offset = destination - npc.root.Position
		if Vector2.new(offset.X, offset.Z).Magnitude < ARRIVE_DISTANCE then
			npc.nodeId = nodeId
			return
		end
		if os.clock() - lastOrder > 4 then -- MoveTo abandonne après 8 s
			lastOrder = os.clock()
			npc.humanoid:MoveTo(destination)
		end
		task.wait(0.1)
	end
	if os.clock() - started >= WALK_TIMEOUT then
		npc.model:PivotTo(CFrame.new(destination + Vector3.new(0, 3, 0)))
		npc.nodeId = nodeId
	end
end

local function live(npc: Npc)
	while npc.model.Parent do
		if npc.mode == "held" then
			task.wait(0.1)
		else
			if npc.mode == "flee" and os.clock() >= npc.fleeUntil then
				npc.mode = "walk"
			end
			walkTo(npc, nextNode(npc))
		end
	end
end

local function pausePickpocket(npc: Npc)
	InteractionService.setEnabled(npc.root, false)
	task.delay(Balance.PickpocketCooldownSeconds, function()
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
		npc.model:PivotTo(CFrame.lookAt(npc.root.Position, Vector3.new(position.X, npc.root.Position.Y, position.Z)))
		say(npc, "Hé ! Au voleur !", 2)
		pausePickpocket(npc)
		task.delay(0.8, function()
			npc.threat = position
			npc.fleeUntil = os.clock() + Balance.FleeSeconds
			npc.mode = "flee"
		end)
		return "Raté ! Le passant t'a remarqué."
	end
	npc.mode = "walk"
	return "Vol annulé."
end

local function spawnPasserby(marker: BasePart)
	local profile = Npcs[marker:GetAttribute("Profile") :: string]
	local nodeId = marker:GetAttribute("NodeId") :: string
	if not profile or not nodes[nodeId] then
		warn(`[Passants] {marker:GetFullName()} : Profile ou NodeId inconnu`)
		return
	end
	local model = createRig("Passerby", profile.shirt, profile.trousers, marker.CFrame)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	root:SetNetworkOwner(nil)
	local npc: Npc = {
		model = model, root = root, humanoid = humanoid, profile = profile,
		mode = "walk", nodeId = nodeId, loot = nil, threat = root.Position, fleeUntil = 0,
		tracks = {
			idle = loadTrack(humanoid, IDLE_ANIMATION),
			walk = loadTrack(humanoid, WALK_ANIMATION),
			run = loadTrack(humanoid, RUN_ANIMATION),
		},
	}
	npcs[root] = npc
	root:SetAttribute("Type", "pickpocket")
	root:SetAttribute("IgnoreLineOfSight", true)
	InteractionService.addMarker(root)
	task.spawn(live, npc)
end

-- Le vendeur se tient devant le marqueur et regarde le joueur.
local function spawnVendor(marker: BasePart)
	local position = marker.Position + marker.CFrame.LookVector * 3
	local ground = Vector3.new(position.X, marker.Position.Y - marker.Size.Y / 2, position.Z)
	local model = createRig("Vendor", Color3.fromRGB(95, 80, 60), Color3.fromRGB(45, 45, 45),
		CFrame.lookAlong(ground, -marker.CFrame.LookVector))
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	root.Anchored = true
	loadTrack(model:FindFirstChildOfClass("Humanoid") :: Humanoid, IDLE_ANIMATION):Play()
end

function NpcService.start()
	folder = Instance.new("Folder")
	folder.Name = "Npcs"
	folder.Parent = Workspace
	InteractionService.registerHandler("pickpocket", pickpocket)
	for _, marker in CollectionService:GetTagged("PedNode") do
		nodes[marker:GetAttribute("Id")] = { position = marker.Position, links = string.split(marker:GetAttribute("Links"), ",") }
	end
	for _, marker in CollectionService:GetTagged("NpcSpawn") do
		task.spawn(spawnPasserby, marker)
	end
	for _, marker in CollectionService:GetTagged("Interaction") do
		local interactionType = marker:GetAttribute("Type")
		if interactionType == "fence" or interactionType == "vendor" then
			task.spawn(spawnVendor, marker)
		end
	end
end

return NpcService
