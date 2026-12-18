--!strict
-- Fait jouer un mini-jeu de timing. Le client envoie seulement « appui à tel moment » ;
-- le serveur vérifie que ce moment est plausible et décide du résultat.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MinigameSession = require(script.Parent.Parent.Domain.MinigameSession)
local PlayerService = require(script.Parent.PlayerService)
local RequestGuard = require(script.Parent.RequestGuard)
local LevelCurve = require(ReplicatedStorage.Shared.LevelCurve)
local SettingsConfig = require(ReplicatedStorage.Config.Settings)
local Remote = ReplicatedStorage.Remotes.Minigame

local MAX_LAG = 1.5 -- secondes de retard acceptées entre l'écran du joueur et le serveur
local MAX_LEAD = 0.1
local POLL = 0.1

export type Outcome = "won" | "lost" | "cancelled"
type Difficulty = {
	kind: string, label: string, speed: number, width: number,
	segments: number, maxMisses: number, seconds: number,
}
type Running = { id: string, session: MinigameSession.MinigameSession, startedAt: number, outcome: Outcome? }

local MinigameService = {}
local running: { [Player]: Running } = {}
local random = Random.new()

local function canContinue(player: Player, target: BasePart, maxDistance: number): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return player.Parent == Players
		and target.Parent ~= nil
		and character ~= nil
		and humanoid ~= nil
		and humanoid.Health > 0
		and (character:GetPivot().Position - target.Position).Magnitude <= maxDistance
end

-- Attend la fin du mini-jeu. Temps écoulé = perdu, sauf si la réussite est garantie.
function MinigameService.play(player: Player, target: BasePart, difficulty: Difficulty, maxDistance: number, guaranteed: boolean): Outcome
	assert(not running[player], "mini-jeu déjà actif")
	local assist = PlayerService.hasAssist(player)
	local speed = difficulty.speed * (if assist then SettingsConfig.AssistSpeed else 1)
	local width = difficulty.width * LevelCurve.zoneScale(PlayerService.getLevel(player))
	if assist then
		width = math.min(width * SettingsConfig.AssistWidth, SettingsConfig.AssistMaxWidth)
	end
	local zones = MinigameSession.makeZones(difficulty.segments, width, function()
		return random:NextNumber()
	end)
	local game_: Running = {
		id = HttpService:GenerateGUID(false),
		session = MinigameSession.new({
			kind = difficulty.kind, speed = speed, zones = zones,
			maxMisses = difficulty.maxMisses, guaranteed = guaranteed,
		}),
		startedAt = os.clock(),
		outcome = nil,
	}
	running[player] = game_
	Remote:FireClient(player, "start", {
		id = game_.id, kind = difficulty.kind, label = difficulty.label, speed = speed, assist = assist,
		zones = zones, maxMisses = difficulty.maxMisses, seconds = difficulty.seconds,
	})

	while not game_.outcome do
		task.wait(POLL)
		if game_.outcome then
			break
		elseif not canContinue(player, target, maxDistance) then
			game_.outcome = "cancelled"
		elseif os.clock() - game_.startedAt > difficulty.seconds + MAX_LAG then
			game_.outcome = if guaranteed then "cancelled" else "lost"
		end
	end
	running[player] = nil
	if player.Parent == Players then
		Remote:FireClient(player, "end", { id = game_.id, outcome = game_.outcome })
	end
	return game_.outcome :: Outcome
end

function MinigameService.start()
	Remote.OnServerEvent:Connect(function(player: Player, id: unknown, action: unknown, elapsed: unknown)
		local game_ = running[player]
		if not game_ or game_.id ~= id or game_.outcome or not RequestGuard.allow(player, "Minigame") then
			return
		elseif action == "cancel" then
			game_.outcome = "cancelled"
			return
		elseif action ~= "press" or type(elapsed) ~= "number" then
			return
		end
		local serverElapsed = os.clock() - game_.startedAt
		if not (elapsed <= serverElapsed + MAX_LEAD and elapsed >= serverElapsed - MAX_LAG) then
			return
		end
		local result = game_.session:press(elapsed)
		if result == "won" or result == "lost" then
			game_.outcome = result
		end
		Remote:FireClient(player, "step", {
			id = game_.id, result = result, index = game_.session.index, misses = game_.session.misses,
		})
	end)
end

return MinigameService
