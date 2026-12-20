--!strict
-- Arrestation, détention et sortie. Le temps restant est sauvegardé : quitter la partie ne l'annule pas.
-- Utilise le marqueur Spawn de type « prison_arrival » s'il existe, sinon une pièce provisoire.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Config.Police)
local GameEvents = require(script.Parent.GameEvents)
local InteractionService = require(script.Parent.InteractionService)
local PlayerService = require(script.Parent.PlayerService)
local TradeService = require(script.Parent.TradeService)
local WantedService = require(script.Parent.WantedService)
local findGround = require(script.Parent.findGround)
local Notify = ReplicatedStorage.Remotes.Notify

local TEMPORARY_POSITION = Vector3.new(-600, 20, 600)
local ROOM = Vector3.new(22, 12, 18)
local MAX_CELL_DISTANCE = 50 -- au-delà, le détenu est ramené en cellule
local RELEASE_TYPES = { initial = true, respawn = true, prison_release = true }
local RELEASE_NAMES: { [string]: string } = { prison_release = "Devant la prison" }

local JailService = {}
local jailed: { [Player]: boolean } = {}
local cell: CFrame
local exitMarker: BasePart

local function part(size: Vector3, position: Vector3, color: Color3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Size, p.Position, p.Color, p.Anchored = size, position, color, true
	p.Material = Enum.Material.Concrete
	p.Parent = parent
	return p
end

local function buildTemporaryCell(): CFrame
	local model = Instance.new("Model")
	model.Name = "TemporaryCell"
	local center, wall, floor = TEMPORARY_POSITION, Color3.fromRGB(150, 150, 145), Color3.fromRGB(95, 95, 95)
	for _, side in { -1, 1 } do
		part(Vector3.new(ROOM.X, 1, ROOM.Z), center + Vector3.new(0, side * ROOM.Y / 2, 0), floor, model)
		part(Vector3.new(1, ROOM.Y, ROOM.Z), center + Vector3.new(side * ROOM.X / 2, 0, 0), wall, model)
		part(Vector3.new(ROOM.X, ROOM.Y, 1), center + Vector3.new(0, 0, side * ROOM.Z / 2), wall, model)
	end
	local lamp = Instance.new("PointLight")
	lamp.Range = 30
	lamp.Parent = part(Vector3.new(2, 0.4, 2), center + Vector3.new(0, ROOM.Y / 2 - 0.8, 0), Color3.fromRGB(255, 244, 214), model)
	model.Parent = Workspace
	return CFrame.new(center - Vector3.new(0, ROOM.Y / 2 - 0.5, 0))
end

local function hasGround(position: Vector3): boolean
	return Workspace:Raycast(position + Vector3.yAxis, Vector3.new(0, -15, 0)) ~= nil
end

local function moveCharacter(player: Player, ground: CFrame)
	pcall(function()
		player:RequestStreamAroundAsync(ground.Position, 5)
	end)
	local character = player.Character
	if character then
		character:PivotTo(ground + Vector3.new(0, 3, 0))
	end
end

local function hold(player: Player)
	jailed[player] = true
	moveCharacter(player, cell)
	local finished = false
	while jailed[player] and player.Parent == Players do
		local character = player.Character
		if character and (character:GetPivot().Position - cell.Position).Magnitude > MAX_CELL_DISTANCE then
			moveCharacter(player, cell)
		end
		local remaining = PlayerService.getJailSeconds(player)
		player:SetAttribute("Jail", remaining)
		if remaining <= 0 and not finished then
			finished = true
			Notify:FireClient(player, "Peine terminée : choisis où sortir.")
			TradeService.open(player, exitMarker)
		end
		task.wait(1)
		if jailed[player] and remaining > 0 then
			PlayerService.setJailSeconds(player, remaining - 1)
		end
	end
end

function JailService.forget(player: Player)
	jailed[player] = nil
	player:SetAttribute("Jail", 0)
end

function JailService.isJailed(player: Player): boolean
	return jailed[player] == true
end

-- Applique l'arrestation une seule fois. Renvoie faux si le joueur est déjà détenu.
function JailService.arrest(player: Player): boolean
	if jailed[player] then
		return false
	end
	local ok, _, lost = PlayerService.arrest(player, Config.CashLossShare, Config.JailSeconds, PlayerService.newTransactionId())
	if not ok then
		return false
	end
	jailed[player] = true
	WantedService.clear(player)
	Notify:FireClient(player, `Arrêté ! Tu perds {lost} € et ton butin.`)
	GameEvents.fire("ArrestCompleted", player, { cashLost = lost })
	task.spawn(hold, player)
	return true
end

local function releasePoints(): { { name: string, marker: BasePart } }
	local stationNames: { [string]: string } = {}
	for _, station in CollectionService:GetTagged("MetroStation") do
		stationNames[station:GetAttribute("ArrivalSpawnId")] = station:GetAttribute("DisplayName")
	end
	local points = {}
	for _, marker in CollectionService:GetTagged("Spawn") do
		local kind = marker:GetAttribute("Type") :: string
		-- Sans sol dessous (rue pas encore posée), le joueur tomberait dans le vide.
		if RELEASE_TYPES[kind] and marker:IsDescendantOf(Workspace) and hasGround(marker.Position) then
			local id = marker:GetAttribute("Id") :: string
			table.insert(points, { name = marker:GetAttribute("DisplayName") or stationNames[id] or RELEASE_NAMES[kind] or id, marker = marker })
		end
	end
	table.sort(points, function(a, b)
		return a.name < b.name
	end)
	return points
end

local function buildMenu(_player: Player, _marker: BasePart): TradeService.Menu
	local rows = {}
	for _, point in releasePoints() do
		table.insert(rows, { text = point.name, button = "Sortir ici", argument = point.marker:GetAttribute("Id") })
	end
	return { title = "Sortie de prison", rows = rows, empty = "Aucun point de sortie." }
end

local function release(player: Player, _marker: BasePart, argument: unknown): (boolean, string)
	if not jailed[player] or PlayerService.getJailSeconds(player) > 0 then
		return false, "Ta peine n'est pas terminée."
	end
	for _, point in releasePoints() do
		if point.marker:GetAttribute("Id") == argument then
			jailed[player] = nil
			WantedService.clear(player)
			moveCharacter(player, CFrame.lookAlong(findGround(point.marker.Position), point.marker.CFrame.LookVector))
			return true, ""
		end
	end
	return false, "Sortie inconnue."
end

local function watchPlayer(player: Player)
	-- Mourir en cellule ne libère pas.
	player.CharacterAdded:Connect(function(character)
		if jailed[player] then
			character:WaitForChild("HumanoidRootPart", 10)
			task.wait()
			moveCharacter(player, cell)
		end
	end)
end

function JailService.start()
	for _, marker in CollectionService:GetTagged("Spawn") do
		if marker:GetAttribute("Type") == "prison_arrival" and hasGround(marker.Position) then
			cell = CFrame.lookAlong(findGround(marker.Position), marker.CFrame.LookVector)
		end
	end
	cell = cell or buildTemporaryCell()
	TradeService.registerMenu("prison_exit", buildMenu, release)
	InteractionService.registerHandler("prison_exit", function(player, marker)
		local remaining = PlayerService.getJailSeconds(player)
		if remaining > 0 then
			return `Encore {remaining} s.`
		end
		return TradeService.open(player, marker)
	end)
	exitMarker = part(Vector3.new(1, 1, 1), cell.Position + cell.LookVector * 5 + Vector3.new(0, 3, 0), Color3.new(), Workspace)
	exitMarker.Name = "PrisonExit"
	exitMarker.Transparency = 1
	exitMarker.CanCollide, exitMarker.CanQuery = false, false
	exitMarker:SetAttribute("Type", "prison_exit")
	InteractionService.addMarker(exitMarker)

	GameEvents.on("PlayerReady", function(player)
		if PlayerService.getJailSeconds(player) > 0 then
			task.spawn(function()
				local character = player.Character or player.CharacterAdded:Wait()
				character:WaitForChild("HumanoidRootPart", 10)
				hold(player)
			end)
		end
	end)
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		jailed[player] = nil
	end)
end

return JailService
