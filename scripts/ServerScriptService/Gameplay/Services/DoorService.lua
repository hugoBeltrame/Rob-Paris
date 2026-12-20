--!strict
-- Portes crochetables. La porte ne bouge que lorsque le serveur a confirmé la réussite.
-- État partagé entre les joueurs, en attendant la décision H5.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Balance = require(ReplicatedStorage.Config.Balance)
local InteractionConfig = require(ReplicatedStorage.Config.Interaction)
local Minigames = require(ReplicatedStorage.Config.Minigames)
local Shop = require(ReplicatedStorage.Config.Shop)
local Equipment = require(script.Parent.Parent.Domain.Equipment)
local InteractionService = require(script.Parent.InteractionService)
local MinigameService = require(script.Parent.MinigameService)
local GameEvents = require(script.Parent.GameEvents)
local PlayerService = require(script.Parent.PlayerService)

local OPEN_ANGLE = math.rad(95)
local TWEEN = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

type Door = { model: Model, marker: BasePart, locked: boolean, open: boolean, angle: NumberValue, unlockedAt: number }

local DoorService = {}
local doors: { [BasePart]: Door } = {}

local function setOpen(door: Door, open: boolean)
	door.open = open
	InteractionService.setActionText(door.marker, if open then "Fermer" else "Ouvrir")
	TweenService:Create(door.angle, TWEEN, { Value = if open then OPEN_ANGLE else 0 }):Play()
end

local function scheduleRelock(door: Door)
	local unlockedAt = os.clock()
	door.unlockedAt = unlockedAt
	task.delay(Balance.DoorRelockSeconds, function()
		if door.model.Parent and door.unlockedAt == unlockedAt then
			setOpen(door, false)
			door.locked = true
			InteractionService.setActionText(door.marker, "Crocheter")
		end
	end)
end

local function use(player: Player, marker: BasePart): string?
	local door = doors[marker]
	if not door.locked then
		setOpen(door, not door.open)
		return nil
	end
	-- Le marqueur regarde vers l'intérieur : on peut toujours sortir, même si c'est reverrouillé.
	local offset = (player.Character :: Model):GetPivot().Position - door.model:GetPivot().Position
	local isInside = offset:Dot(marker.CFrame.LookVector) > 0
	if not isInside then
		local lockWidth = Equipment.lockWidth(Shop, function(id)
			return PlayerService.owns(player, id)
		end)
		if not lockWidth then
			return "Il te faut un kit de crochetage."
		end
		local difficulty = table.clone(Minigames.Locks[(marker:GetAttribute("LockTier") :: number?) or 1])
		difficulty.width *= lockWidth
		local outcome = MinigameService.play(player, marker, difficulty, InteractionConfig.MaxDistance + InteractionConfig.DistanceTolerance, false)
		if outcome == "lost" then
			return "La serrure a résisté. Réessaie."
		elseif outcome == "cancelled" then
			return "Crochetage annulé."
		end
	end
	door.locked = false
	setOpen(door, true)
	scheduleRelock(door)
	GameEvents.fire("DoorUnlocked", player, { buildingId = marker:GetAttribute("BuildingId"), picked = not isInside })
	return "Porte ouverte."
end

local function addDoor(model: Model)
	local marker: BasePart?
	for _, candidate in CollectionService:GetTagged("Interaction") do
		if candidate:GetAttribute("Id") == model:GetAttribute("InteractionId") then
			marker = candidate
		end
	end
	if not marker or not model.PrimaryPart then
		warn(`[Portes] {model:GetFullName()} : InteractionId ou PrimaryPart manquant`)
		return
	end
	local side = if string.lower((model:GetAttribute("HingeSide") :: string?) or "left") == "right" then 1 else -1
	local closed = model.PrimaryPart.CFrame
	local hinge = closed * CFrame.new(side * model.PrimaryPart.Size.X / 2, 0, 0)
	local fromHinge = hinge:ToObjectSpace(model:GetPivot())
	local angle = Instance.new("NumberValue")
	angle.Changed:Connect(function(value)
		model:PivotTo(hinge * CFrame.Angles(0, -side * value, 0) * fromHinge)
	end)
	doors[marker] = { model = model, marker = marker, locked = true, open = false, angle = angle, unlockedAt = 0 }
end

function DoorService.start()
	for _, model in CollectionService:GetTagged("Door") do
		addDoor(model)
	end
	InteractionService.registerHandler("door", function(player, marker)
		assert(doors[marker], "aucune porte liée à ce marqueur")
		return use(player, marker)
	end)
end

return DoorService
