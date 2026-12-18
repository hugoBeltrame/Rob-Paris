--!strict
-- Pistolet factice : qui vise, dans quelle direction, et les tirs à blanc. Aucun dégât.
-- Le client envoie sa direction de visée plusieurs fois par seconde ; sans nouvelle, il ne vise plus.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config.Stores)
local GameEvents = require(script.Parent.GameEvents)
local JailService = require(script.Parent.JailService)
local PlayerService = require(script.Parent.PlayerService)
local RequestGuard = require(script.Parent.RequestGuard)
local RigFactory = require(script.Parent.RigFactory)
local Remote = ReplicatedStorage.Remotes.Weapon

local HOLD = "rbxassetid://507768375" -- animation standard de Roblox : tenir un objet
local AIM_TIMEOUT = 0.8
local FLASH_SECONDS = 0.35

type Aim = { look: Vector3, at: number, item: BasePart?, track: AnimationTrack? }

local WeaponService = {}
local aims: { [Player]: Aim } = {}
local lastShot: { [Player]: number } = {}
local shotListeners: { (Player) -> () } = {}

-- Vivant, présent, libre et équipé.
function WeaponService.canUse(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return player.Parent == Players and humanoid ~= nil and humanoid.Health > 0
		and not JailService.isJailed(player) and PlayerService.owns(player, Config.RequiredItem)
end

-- Forme simple, couleur de jouet, en attendant un vrai modèle.
local function showItem(player: Player): (BasePart?, AnimationTrack?)
	local character = player.Character
	local hand = character and character:FindFirstChild("RightHand") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not hand or not humanoid then
		return nil, nil
	end
	local item = Instance.new("Part")
	item.Name = "FakePistol"
	item.Size = Vector3.new(0.25, 0.5, 1)
	item.Color = Color3.fromRGB(235, 120, 40)
	item.Material = Enum.Material.SmoothPlastic
	item.Massless, item.CanCollide, item.CanQuery, item.CanTouch = true, false, false, false
	item.CFrame = hand.CFrame * CFrame.new(0, -0.3, -0.4) * CFrame.Angles(math.rad(-90), 0, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = hand, item
	weld.Parent = item
	item.Parent = character
	local track = RigFactory.loadTrack(humanoid, HOLD)
	track.Priority = Enum.AnimationPriority.Action
	track:Play()
	return item, track
end

local function lower(player: Player)
	local aim = aims[player]
	if aim then
		aims[player] = nil
		if aim.track then
			aim.track:Stop()
		end
		if aim.item then
			aim.item:Destroy()
		end
	end
end

local function raise(player: Player, look: Vector3)
	local aim = aims[player]
	if aim then
		aim.look, aim.at = look, os.clock()
	elseif WeaponService.canUse(player) then
		local item, track = showItem(player)
		aims[player] = { look = look, at = os.clock(), item = item, track = track }
	end
end

local function shoot(player: Player)
	local aim, now = aims[player], os.clock()
	if not aim or not WeaponService.canUse(player) or now - (lastShot[player] or -math.huge) < Config.ShotCooldown then
		return
	end
	lastShot[player] = now
	if aim.item then
		local label = RigFactory.addLabel(aim.item, "PAN !")
		label.TextColor3 = Color3.fromRGB(255, 200, 70)
		task.delay(FLASH_SECONDS, function()
			local sign = label.Parent -- déjà retiré si le joueur a baissé l'arme
			if sign then
				sign:Destroy()
			end
		end)
	end
	GameEvents.fire("CrimeReported", player, { kind = "shot" })
	for _, listener in shotListeners do
		listener(player)
	end
end

-- Direction visée, ou nil si le joueur ne vise pas.
function WeaponService.getAim(player: Player): Vector3?
	local aim = aims[player]
	return if aim then aim.look else nil
end

function WeaponService.getAimers(): { Player }
	local players = {}
	for player in aims do
		table.insert(players, player)
	end
	return players
end

function WeaponService.onShot(listener: (Player) -> ())
	table.insert(shotListeners, listener)
end

function WeaponService.start()
	Remote.OnServerEvent:Connect(function(player: Player, action: unknown, look: unknown)
		if not RequestGuard.allow(player, "Weapon") then
			return
		elseif action == "aim" and typeof(look) == "Vector3" then
			local length = look.Magnitude
			if length > 0.5 and length < 2 then -- écarte aussi les valeurs non numériques
				raise(player, look)
			end
		elseif action == "stop" then
			lower(player)
		elseif action == "fire" then
			shoot(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		lower(player)
		lastShot[player] = nil
	end)
	task.spawn(function()
		while task.wait(0.2) do
			for player, aim in table.clone(aims) do
				if os.clock() - aim.at > AIM_TIMEOUT or not WeaponService.canUse(player) then
					lower(player)
				end
			end
		end
	end)
end

return WeaponService
