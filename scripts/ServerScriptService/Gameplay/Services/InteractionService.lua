--!strict
-- Crée une invite sur chaque marqueur « Interaction » et exécute l'action côté serveur.
-- Un joueur ne fait qu'une interaction à la fois, et une cible ne sert qu'un joueur à la fois.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config.Interaction)
local InteractionRules = require(script.Parent.Parent.Domain.InteractionRules)
local PlayerService = require(script.Parent.PlayerService)
local Notify = ReplicatedStorage.Remotes.Notify

-- Renvoie un message à afficher au joueur, ou nil.
export type Handler = (player: Player, marker: BasePart) -> string?

-- Le marqueur est dans l'objet lui-même : la vue serait toujours bloquée.
local NO_LINE_OF_SIGHT: { [string]: boolean } = { door = true, window = true, metro_gate = true }

local InteractionService = {}
local handlers: { [string]: Handler } = {}
local busyPlayers: { [Player]: boolean } = {}
local busyTargets: { [BasePart]: boolean } = {}
local lastUse: { [Player]: number } = {}
local prompts: { [BasePart]: ProximityPrompt } = {}
local holds: { [Player]: { prompt: ProximityPrompt, at: number } } = {}
local HOLD_TOLERANCE = 0.4 -- écart accepté sur la durée, à cause du réseau

local function onTriggered(player: Player, marker: BasePart, handler: Handler)
	local now = os.clock()
	if lastUse[player] and now - lastUse[player] < Config.PlayerCooldown then
		return
	end
	lastUse[player] = now
	if not PlayerService.isReady(player) then
		Notify:FireClient(player, "Chargement de ta partie…")
		return
	end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local alive = humanoid ~= nil and humanoid.Health > 0
	local refusal = InteractionRules({
		alive = alive,
		playerBusy = busyPlayers[player] == true,
		targetBusy = busyTargets[marker] == true,
		distance = if character then (character:GetPivot().Position - marker.Position).Magnitude else math.huge,
		maxDistance = Config.MaxDistance + Config.DistanceTolerance,
	})
	if refusal then
		Notify:FireClient(player, refusal)
		return
	end

	busyPlayers[player] = true
	busyTargets[marker] = true
	local ok, result = pcall(handler, player, marker)
	busyPlayers[player] = nil
	busyTargets[marker] = nil

	if not ok then
		warn(`[Interaction] {marker:GetFullName()} : {result}`)
		result = "Cette action n'a pas fonctionné."
	end
	if result and player.Parent == Players then
		Notify:FireClient(player, result)
	end
end

function InteractionService.registerHandler(interactionType: string, handler: Handler)
	assert(not handlers[interactionType], `type "{interactionType}" déjà enregistré`)
	handlers[interactionType] = handler
end

function InteractionService.addMarker(marker: BasePart)
	local interactionType = marker:GetAttribute("Type") :: string
	local handler = handlers[interactionType]
	if not handler then
		warn(`[Interaction] {marker:GetFullName()} : aucun système pour le type "{interactionType}"`)
		return
	end
	local texts = Config.Types[interactionType] or { action = "Interagir", object = "" }
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = (marker:GetAttribute("ActionText") :: string?) or texts.action
	prompt.ObjectText = (marker:GetAttribute("ObjectText") :: string?) or texts.object
	prompt.HoldDuration = texts.hold or 0
	prompt.KeyboardKeyCode = Config.KeyboardKey
	prompt.GamepadKeyCode = Config.GamepadKey
	prompt.MaxActivationDistance = Config.MaxDistance
	prompt.Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally
	prompt.RequiresLineOfSight = not NO_LINE_OF_SIGHT[interactionType] and marker:GetAttribute("IgnoreLineOfSight") ~= true
	prompt.PromptButtonHoldBegan:Connect(function(player)
		holds[player] = { prompt = prompt, at = os.clock() }
	end)
	prompt.Triggered:Connect(function(player)
		if prompt.HoldDuration > 0 then
			local hold = holds[player]
			holds[player] = nil
			if not hold or hold.prompt ~= prompt or os.clock() - hold.at < prompt.HoldDuration - HOLD_TOLERANCE then
				return
			end
		end
		onTriggered(player, marker, handler)
	end)
	prompt.Parent = marker
	prompts[marker] = prompt
	marker.Destroying:Once(function()
		prompts[marker] = nil
	end)
end

function InteractionService.setEnabled(marker: BasePart, enabled: boolean)
	prompts[marker].Enabled = enabled
end

function InteractionService.setActionText(marker: BasePart, text: string)
	prompts[marker].ActionText = text
end

function InteractionService.start()
	Players.PlayerRemoving:Connect(function(player)
		busyPlayers[player] = nil
		lastUse[player] = nil
		holds[player] = nil
	end)
end

return InteractionService
