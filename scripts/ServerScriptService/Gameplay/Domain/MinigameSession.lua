--!strict
-- Juge un mini-jeu de timing. Logique pure : elapsed est le temps affiché au joueur.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimingGame = require(ReplicatedStorage.Shared.TimingGame)

local MIN_PRESS_GAP = 0.15 -- un double appui ne compte pas comme une erreur
local EDGE_TOLERANCE = 0.01

export type Options = {
	kind: string, speed: number, zones: { TimingGame.Zone }, maxMisses: number, guaranteed: boolean,
}
export type Result = "hit" | "miss" | "won" | "lost" | "ignored"

local MinigameSession = {}
MinigameSession.__index = MinigameSession

type Fields = { options: Options, index: number, misses: number, _last: number, _done: boolean }
export type MinigameSession = typeof(setmetatable({} :: Fields, MinigameSession))

-- nextNumber renvoie un nombre dans [0, 1[. Les zones évitent le point de départ du curseur.
function MinigameSession.makeZones(count: number, width: number, nextNumber: () -> number): { TimingGame.Zone }
	local zones = {}
	for _ = 1, count do
		table.insert(zones, { start = 0.25 + nextNumber() * (0.7 - width), width = width })
	end
	return zones
end

function MinigameSession.new(options: Options): MinigameSession
	return setmetatable({ options = options, index = 1, misses = 0, _last = -math.huge, _done = false } :: Fields, MinigameSession)
end

function MinigameSession.press(self: MinigameSession, elapsed: number): Result
	if self._done or not (elapsed - self._last >= MIN_PRESS_GAP) then
		return "ignored"
	end
	self._last = elapsed
	local options = self.options
	local zone = options.zones[self.index]
	local padded = { start = zone.start - EDGE_TOLERANCE, width = zone.width + 2 * EDGE_TOLERANCE }
	if options.guaranteed or TimingGame.isInside(padded, TimingGame.position(options.kind, options.speed, elapsed)) then
		self.index += 1
		if self.index > #options.zones then
			self._done = true
			return "won"
		end
		return "hit"
	end
	self.misses += 1
	if self.misses > options.maxMisses then
		self._done = true
		return "lost"
	end
	return "miss"
end

return MinigameSession
