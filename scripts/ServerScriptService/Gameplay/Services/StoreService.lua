--!strict
-- Supérettes : le caissier panique quand un joueur le vise, puis donne l'argent de la caisse par tranches.
-- Un seul joueur braque une caisse à la fois. Les règles sont dans Domain.StoreRobbery.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Config.Stores)
local Look = require(ReplicatedStorage.Config.Vendors).cashier
local StoreRobbery = require(script.Parent.Parent.Domain.StoreRobbery)
local GameEvents = require(script.Parent.GameEvents)
local InteractionService = require(script.Parent.InteractionService)
local PlayerService = require(script.Parent.PlayerService)
local RigFactory = require(script.Parent.RigFactory)
local WeaponService = require(script.Parent.WeaponService)
local findGround = require(script.Parent.findGround)
local Notify = ReplicatedStorage.Remotes.Notify

-- Animation standard de Roblox : acclamation, figée bras levés.
local HANDS_UP, HANDS_UP_TIME = "rbxassetid://507770677", 0.5
local CASHIER_SEARCH_DISTANCE = 20 -- un NpcSpawn « cashier » placé par la carte sert la caisse voisine
local TICK = 0.1

type Store = {
	model: Model, root: BasePart, tracks: { [string]: AnimationTrack }, label: TextLabel,
	readyAt: number, scaredId: number, robber: Player?, robbery: StoreRobbery.StoreRobbery?,
}

local StoreService = {}
local stores: { [BasePart]: Store } = {}
local random = Random.new()

local function setScared(store: Store, scared: boolean)
	store.scaredId += 1
	if scared then
		RigFactory.playOnly(store.tracks, "handsUp")
		store.tracks.handsUp.TimePosition = HANDS_UP_TIME
		store.tracks.handsUp:AdjustSpeed(0)
	else
		RigFactory.playOnly(store.tracks, "idle")
		store.label.Text = ""
	end
end

local function isAimedBy(store: Store, player: Player): boolean
	local look = WeaponService.getAim(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head") :: BasePart?
	if not look or not character or not head then
		return false
	end
	if not StoreRobbery.isAimedAt(look, store.root.Position - character:GetPivot().Position, Config.AimDistance, Config.AimAngle) then
		return false
	end
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	params.FilterDescendantsInstances = { character, store.model }
	local target = store.root.Position + Vector3.new(0, 1.5, 0) -- la tête, au-dessus du comptoir
	return Workspace:Raycast(head.Position, target - head.Position, params) == nil
end

local function finish(store: Store, player: Player, robbery: StoreRobbery.StoreRobbery)
	store.robber, store.robbery = nil, nil
	store.readyAt = os.clock() + (if robbery.total > 0 then Config.CooldownSeconds else Config.FailedCooldownSeconds)
	store.label.Text = "Au secours !"
	local id = store.scaredId
	task.delay(Config.CalmSeconds, function()
		if store.scaredId == id then
			setScared(store, false)
		end
	end)
	if player.Parent ~= Players then
		return
	end
	local kind = robbery:lastReport()
	if kind and WeaponService.canUse(player) then
		GameEvents.fire("CrimeReported", player, { kind = kind })
	end
	if robbery.state == "emptied" then
		GameEvents.fire("StoreRobbed", player, { amount = robbery.total })
		Notify:FireClient(player, `Caisse vide : + {robbery.total} €. Fuis !`)
	else
		Notify:FireClient(player, if robbery.total > 0 then `Braquage terminé : + {robbery.total} €.` else "Braquage abandonné.")
	end
end

local function advance(store: Store, player: Player, robbery: StoreRobbery.StoreRobbery, dt: number)
	if not WeaponService.canUse(player) then
		robbery:stop() -- mort, arrestation ou départ
	end
	local tranches, crimes = robbery:update(dt, isAimedBy(store, player))
	for _, kind in crimes do
		GameEvents.fire("CrimeReported", player, { kind = kind })
	end
	for _ = 1, tranches do
		local amount = robbery:take(random:NextInteger(Config.TrancheAmount.Min, Config.TrancheAmount.Max))
		if amount > 0 then
			PlayerService.credit(player, amount, PlayerService.newTransactionId())
			store.label.Text = `+ {amount} €`
		end
	end
	if not robbery:isActive() then
		finish(store, player, robbery)
	end
end

local function tick(dt: number)
	local aimers = WeaponService.getAimers()
	for _, store in stores do
		if store.robber and store.robbery then
			advance(store, store.robber, store.robbery, dt)
		elseif os.clock() >= store.readyAt then
			for _, player in aimers do
				if isAimedBy(store, player) then
					store.robber, store.robbery = player, StoreRobbery.new(Config)
					setScared(store, true)
					store.label.Text = "Pitié !"
					Notify:FireClient(player, "Continue de viser : il va te donner l'argent.")
					break
				end
			end
		end
	end
end

-- L'invite « Parler » explique quoi faire.
local function talk(player: Player, marker: BasePart): string?
	local store = stores[marker]
	if not store then
		return "Le caissier n'est pas encore là."
	elseif store.robber then
		return "Un braquage est en cours."
	elseif not PlayerService.owns(player, Config.RequiredItem) then
		return "« Bonjour ! » Il te faut un pistolet factice (boutique, niveau 3)."
	elseif os.clock() < store.readyAt then
		return `La caisse est vide. Reviens dans {math.ceil(store.readyAt - os.clock())} s.`
	end
	return "Vise le caissier sans t'arrêter pour vider la caisse."
end

-- Sans NpcSpawn « cashier » proche, le caissier se tient 3 studs devant le marqueur, face au joueur.
local function spawnCashier(marker: BasePart)
	local place = CFrame.lookAlong(marker.Position + marker.CFrame.LookVector * 3, -marker.CFrame.LookVector)
	for _, spawnMarker in CollectionService:GetTagged("NpcSpawn") do
		if spawnMarker:GetAttribute("Profile") == "cashier" and (spawnMarker.Position - marker.Position).Magnitude < CASHIER_SEARCH_DISTANCE then
			place = spawnMarker.CFrame
		end
	end
	local model, root, humanoid = RigFactory.create("Cashier", Look.shirt, Look.trousers, CFrame.lookAlong(findGround(place.Position), place.LookVector))
	root.Anchored = true
	local store: Store = {
		model = model, root = root,
		tracks = { idle = RigFactory.loadTrack(humanoid, RigFactory.Idle), handsUp = RigFactory.loadTrack(humanoid, HANDS_UP) },
		label = RigFactory.addLabel(root, ""), readyAt = 0, scaredId = 0, robber = nil, robbery = nil,
	}
	store.tracks.handsUp.Priority = Enum.AnimationPriority.Action
	setScared(store, false)
	stores[marker] = store
end

function StoreService.start()
	InteractionService.registerHandler("cash_register", talk)
	for _, marker in CollectionService:GetTagged("Interaction") do
		if marker:GetAttribute("Type") == "cash_register" and marker:IsDescendantOf(Workspace) then
			task.spawn(spawnCashier, marker)
		end
	end
	WeaponService.onShot(function(player)
		for _, store in stores do
			if store.robber == player and store.robbery then
				store.robbery:shoot()
			end
		end
	end)
	task.spawn(function()
		while true do
			tick(task.wait(TICK))
		end
	end)
end

return StoreService
