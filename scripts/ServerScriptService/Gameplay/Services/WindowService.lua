--!strict
-- Fenêtres à casser : sans outil et plus vite qu'une serrure, mais le bruit attire l'attention.
-- État partagé entre les joueurs. La vitre revient après un délai, jamais sur quelqu'un.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Config.Balance)
local GameEvents = require(script.Parent.GameEvents)
local InteractionService = require(script.Parent.InteractionService)

local CLEAR_DISTANCE = 5 -- studs : personne dans l'ouverture quand la vitre revient

type Window = { pane: BasePart, transparency: number, broken: boolean }

local WindowService = {}
local windows: { [BasePart]: Window } = {}

local function setBroken(marker: BasePart, window: Window, broken: boolean)
	window.broken = broken
	window.pane:SetAttribute("Broken", broken)
	window.pane.Transparency = if broken then 1 else window.transparency
	window.pane.CanCollide = not broken
	window.pane.CanQuery = not broken -- les habitants et la police voient à travers l'ouverture
	InteractionService.setEnabled(marker, not broken)
end

local function isClear(pane: BasePart): boolean
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character and (character:GetPivot().Position - pane.Position).Magnitude < CLEAR_DISTANCE then
			return false
		end
	end
	return true
end

local function smash(player: Player, marker: BasePart): string?
	local window = windows[marker]
	if not window or window.broken then
		return nil
	end
	setBroken(marker, window, true)
	task.delay(Balance.WindowRepairSeconds, function()
		while not isClear(window.pane) do
			task.wait(1)
		end
		if window.pane.Parent then
			setBroken(marker, window, false)
		end
	end)
	GameEvents.fire("CrimeReported", player, { kind = "window" })
	GameEvents.fire("WindowBroken", player, { position = marker.Position, buildingId = marker:GetAttribute("BuildingId") })
	return "Vitre cassée ! Tout le quartier a entendu."
end

function WindowService.start()
	local markers = {}
	for _, marker in CollectionService:GetTagged("Interaction") do
		markers[marker:GetAttribute("Id")] = marker
	end
	for _, pane in CollectionService:GetTagged("Window") do
		local marker = markers[pane:GetAttribute("InteractionId")]
		if marker and pane:IsA("BasePart") and pane:IsDescendantOf(Workspace) then
			windows[marker] = { pane = pane, transparency = pane.Transparency, broken = false }
		else
			warn(`[Fenêtres] {pane:GetFullName()} : InteractionId inconnu ou vitre qui n'est pas un BasePart`)
		end
	end
	InteractionService.registerHandler("window", smash)
end

return WindowService
