--!strict
-- Panel admin, côté serveur : vérifie que le joueur est admin, puis le téléporte.
-- Le client n'envoie qu'un nom de lieu, jamais une position.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Config.Admin)
local Services = ServerScriptService.Gameplay.Services
local JailService = require(Services.JailService)
local VehicleService = require(Services.VehicleService)
local findGround = require(Services.findGround)

local busy: { [Player]: boolean } = {}
local lastTeleport: { [Player]: number } = {}

local function destinationOf(id: unknown): (CFrame?, string)
	if id == Config.Start then
		local spawn = Workspace:FindFirstChild("InitialSpawn") or Workspace:FindFirstChildWhichIsA("SpawnLocation")
		if spawn and spawn:IsA("BasePart") then
			return CFrame.lookAlong(spawn.Position + Vector3.new(0, spawn.Size.Y / 2, 0), spawn.CFrame.LookVector), "Départ"
		end
		return nil, ""
	end
	for _, place in Config.Places do
		if place.id == id then
			local flat = (place.lookAt - place.position) * Vector3.new(1, 0, 1)
			return CFrame.lookAlong(findGround(place.position), flat), place.name
		end
	end
	return nil, ""
end

local function refusal(player: Player): string?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return "Attends de réapparaître."
	elseif JailService.isJailed(player) or player:GetAttribute("Custody") then
		return "Impossible pendant une arrestation."
	end
	return nil
end

local function teleport(player: Player, id: unknown): (boolean, string)
	local place, name = destinationOf(id)
	if not place then
		return false, "Lieu inconnu."
	end
	local refused = refusal(player)
	if refused then
		return false, refused
	end
	VehicleService.eject(player)
	pcall(function()
		player:RequestStreamAroundAsync(place.Position, Config.StreamTimeoutSeconds)
	end)
	refused = refusal(player) -- l'état a pu changer pendant le chargement
	if refused then
		return false, refused
	end
	local character = player.Character :: Model
	character:PivotTo(place + Vector3.new(0, 3, 0))
	local root = character.PrimaryPart
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
	end
	return true, name
end

local remote = Instance.new("RemoteFunction")
remote.Name = "AdminTeleport"
remote.OnServerInvoke = function(player: Player, id: unknown): (boolean, string)
	if not table.find(Config.UserIds, player.UserId) then
		return false, "Réservé aux admins."
	elseif busy[player] or os.clock() - (lastTeleport[player] or -math.huge) < Config.CooldownSeconds then
		return false, "Attends un instant."
	end
	busy[player] = true
	local ran, ok, message = pcall(teleport, player, id)
	busy[player] = nil
	if player.Parent == Players then
		lastTeleport[player] = os.clock()
	end
	if not ran then
		warn(`[Admin] {ok}`)
		return false, "Erreur : regarde la console."
	end
	return ok :: boolean, message
end
remote.Parent = ReplicatedStorage.Remotes

Players.PlayerRemoving:Connect(function(player)
	busy[player] = nil
	lastTeleport[player] = nil
end)
